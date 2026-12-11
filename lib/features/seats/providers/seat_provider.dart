import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/user_session_helper.dart';
import '../../../data/datasources/booking_remote_datasource.dart';
import '../../../data/datasources/seat_remote_datasource.dart';
import '../../../data/models/seat_model.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/models/ticket_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/seat_repository.dart';
import '../../../data/repositories/showtime_repository.dart';
import '../../../data/repositories/ticket_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../movies/providers/movie_detail_provider.dart';

final seatRepositoryProvider = Provider<SeatRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return SeatRepository(SeatRemoteDataSource(client));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return BookingRepository(BookingRemoteDataSource(client));
});

class SeatState {
  final bool isLoading;
  final bool isBooking;
  final ShowtimeModel? showtime;
  final List<SeatModel> seats;
  final List<SeatModel> selectedSeats;
  final BookingResponseModel? bookingResponse;
  final String? error;

  const SeatState({
    this.isLoading = false,
    this.isBooking = false,
    this.showtime,
    this.seats = const [],
    this.selectedSeats = const [],
    this.bookingResponse,
    this.error,
  });

  double get totalPrice =>
      selectedSeats.fold(0.0, (sum, seat) => sum + seat.price);

  SeatState copyWith({
    bool? isLoading,
    bool? isBooking,
    ShowtimeModel? showtime,
    List<SeatModel>? seats,
    List<SeatModel>? selectedSeats,
    BookingResponseModel? bookingResponse,
    String? error,
  }) {
    return SeatState(
      isLoading: isLoading ?? this.isLoading,
      isBooking: isBooking ?? this.isBooking,
      showtime: showtime ?? this.showtime,
      seats: seats ?? this.seats,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      bookingResponse: bookingResponse ?? this.bookingResponse,
      error: error,
    );
  }
}

class SeatNotifier extends StateNotifier<SeatState> {
  final int showtimeId;
  final SeatRepository _seatRepo;
  final ShowtimeRepository _showtimeRepo;
  final BookingRepository _bookingRepo;
  final TicketRepository _ticketRepo;
  final SecureStorageService _storage;

  StompClient? _stompClient;
  int? _currentUserId;

  SeatNotifier(
    this.showtimeId,
    this._seatRepo,
    this._showtimeRepo,
    this._bookingRepo,
    this._ticketRepo,
    this._storage,
  ) : super(const SeatState()) {
    loadSeats();
  }

  Future<void> loadSeats() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userId = await resolveUserId(_storage, _ticketRepo);
      _currentUserId = userId;
      final showtime = await _showtimeRepo.getShowtimeDetail(showtimeId);
      final seats = await _seatRepo.getSeats(showtimeId, userId);

      state = state.copyWith(
        isLoading: false,
        showtime: showtime,
        seats: seats,
      );

      _connectStomp();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void _connectStomp() {
    if (_stompClient != null) return;
    try {
      _stompClient = StompClient(
        config: StompConfig(
          url: ApiConstants.wsUrl,
          onConnect: (StompFrame frame) {
            _stompClient?.subscribe(
              destination: '/topic/seats$showtimeId',
              callback: _onSeatStatusMessage,
            );
          },
          onWebSocketError: (_) {},
          onStompError: (_) {},
        ),
      );
      _stompClient?.activate();
    } catch (_) {}
  }

  void _onSeatStatusMessage(StompFrame frame) {
    final body = frame.body;
    if (body == null || body.isEmpty) return;
    try {
      final data = jsonDecode(body);
      if (data is! Map) return;
      final seatId = (data['seatId'] as num?)?.toInt();
      final newState = (data['state'] as num?)?.toInt();
      final eventUserId = (data['userId'] as num?)?.toInt();
      if (seatId == null || newState == null) return;

      // Map HELD(2) from another user to state 1 (held by someone else)
      final effectiveState =
          (newState == 2 && eventUserId != _currentUserId) ? 1 : newState;

      final updatedSeats = state.seats
          .map((s) => s.id == seatId ? s.copyWith(state: effectiveState) : s)
          .toList();

      var updatedSelected = state.selectedSeats;
      String? msg = state.error;
      if (effectiveState == 1 || effectiveState == 3) {
        if (updatedSelected.any((s) => s.id == seatId)) {
          updatedSelected =
              updatedSelected.where((s) => s.id != seatId).toList();
          msg = 'Một ghế bạn đang chọn vừa được người khác giữ hoặc đặt';
        }
      }

      state = state.copyWith(
        seats: updatedSeats,
        selectedSeats: updatedSelected,
        error: msg,
      );
    } catch (_) {}
  }

  void toggleSeat(SeatModel seat) {
    if (seat.isBooked) return;

    final isSelected = state.selectedSeats.any((s) => s.id == seat.id);
    List<SeatModel> updated;

    if (isSelected) {
      updated = state.selectedSeats.where((s) => s.id != seat.id).toList();
    } else {
      if (state.selectedSeats.length >= 8) {
        state = state.copyWith(error: 'Bạn chỉ có thể chọn tối đa 8 ghế/lần');
        return;
      }
      updated = [...state.selectedSeats, seat];
    }

    state = state.copyWith(selectedSeats: updated, error: null);
  }

  Future<BookingResponseModel?> createBooking() async {
    if (state.selectedSeats.isEmpty) {
      state = state.copyWith(error: 'Vui lòng chọn ít nhất 1 ghế');
      return null;
    }

    state = state.copyWith(isBooking: true, error: null);
    final List<int> heldSeatIds = [];
    try {
      final userId = await resolveUserId(_storage, _ticketRepo);
      final seatIds = state.selectedSeats.map((s) => s.id).toList();

      for (final seatId in seatIds) {
        final held = await _seatRepo.holdSeat(showtimeId, seatId, userId);
        if (!held) {
          for (final prevId in heldSeatIds) {
            await _seatRepo.cancelHoldSeat(showtimeId, prevId, userId);
          }
          throw Exception('Ghế đã có người khác giữ hoặc đặt, vui lòng chọn lại');
        }
        heldSeatIds.add(seatId);
      }

      final response = await _bookingRepo.bookTicket(
        userId: userId,
        showtimeId: showtimeId,
        seatIds: seatIds,
        total: state.totalPrice,
      );

      state = state.copyWith(isBooking: false, bookingResponse: response);
      return response;
    } catch (e) {
      state = state.copyWith(
        isBooking: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  Future<void> releaseHeldSeats() async {
    if (state.selectedSeats.isEmpty) return;
    try {
      final userId = await resolveUserId(_storage, _ticketRepo);
      for (final seat in state.selectedSeats) {
        await _seatRepo.cancelHoldSeat(showtimeId, seat.id, userId);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stompClient?.deactivate();
    super.dispose();
  }
}

final seatProvider = StateNotifierProvider.autoDispose
    .family<SeatNotifier, SeatState, int>((ref, showtimeId) {
  final seatRepo = ref.watch(seatRepositoryProvider);
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  final bookingRepo = ref.watch(bookingRepositoryProvider);
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  return SeatNotifier(
    showtimeId,
    seatRepo,
    showtimeRepo,
    bookingRepo,
    ticketRepo,
    storage,
  );
});
