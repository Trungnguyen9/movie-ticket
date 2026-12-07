import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      final showtime = await _showtimeRepo.getShowtimeDetail(showtimeId);
      final seats = await _seatRepo.getSeats(showtimeId, userId);

      state = state.copyWith(
        isLoading: false,
        showtime: showtime,
        seats: seats,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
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

      // Hold each selected seat individually as required by HoldSeatReq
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

      // Book ticket with full BookingRequest payload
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
