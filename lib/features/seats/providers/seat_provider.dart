import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/network/api_failure.dart';
import '../../../data/datasources/booking_remote_datasource.dart';
import '../../../data/datasources/seat_realtime_data_source.dart';
import '../../../data/datasources/seat_remote_datasource.dart';
import '../../../data/models/seat_model.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/models/ticket_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/seat_repository.dart';
import '../../../data/repositories/showtime_repository.dart';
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
  final bool isUpdatingSeat;
  final ShowtimeModel? showtime;
  final List<SeatModel> seats;
  final List<SeatModel> selectedSeats;
  final BookingResponseModel? bookingResponse;
  final ApiFailure? error;

  const SeatState({
    this.isLoading = false,
    this.isBooking = false,
    this.isUpdatingSeat = false,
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
    bool? isUpdatingSeat,
    ShowtimeModel? showtime,
    List<SeatModel>? seats,
    List<SeatModel>? selectedSeats,
    BookingResponseModel? bookingResponse,
    ApiFailure? error,
  }) {
    return SeatState(
      isLoading: isLoading ?? this.isLoading,
      isBooking: isBooking ?? this.isBooking,
      isUpdatingSeat: isUpdatingSeat ?? this.isUpdatingSeat,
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
  final SecureStorageService _storage;
  final SeatRealtimeDataSource _realtime;
  StompClient? _seatConnection;
  Timer? _refreshTimer;
  Timer? _expiryRefresh;
  bool _refreshingSeats = false;
  int _seatRevision = 0;

  StompClient? _stompClient;
  int? _currentUserId;

  SeatNotifier(
    this.showtimeId,
    this._seatRepo,
    this._showtimeRepo,
    this._bookingRepo,
    this._storage,
    this._realtime,
  ) : super(const SeatState()) {
    loadSeats();
  }

  Future<void> loadSeats() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final showtime = await _showtimeRepo.getShowtimeDetail(showtimeId);
      final seats = await _seatRepo.getSeats(showtimeId);
      if (!mounted) return;

      state = state.copyWith(
        isLoading: false,
        showtime: showtime,
        seats: seats,
        selectedSeats: seats.where((seat) => seat.isHeldByMe).toList(),
      );
      if (_expiryRefresh == null) {
        _expiryRefresh = Timer.periodic(
          const Duration(seconds: 30),
          (_) => _scheduleSeatRefresh(),
        );
        unawaited(_connectSeatUpdates());
      }
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e, fallback: 'Không thể tải danh sách ghế.'),
      );
    }
  }

  Future<void> _connectSeatUpdates() async {
    try {
      final connection = await _realtime.connect(showtimeId, _scheduleSeatRefresh);
      if (!mounted || connection == null) return;
      _seatConnection = connection;
      connection.activate();
    } catch (_) {
      if (kDebugMode) debugPrint('Không thể mở kênh cập nhật sơ đồ ghế.');
    }
  }

  void _scheduleSeatRefresh() {
    if (!mounted || _refreshTimer?.isActive == true) return;
    _refreshTimer = Timer(const Duration(milliseconds: 250), _refreshSeats);
  }

  Future<void> _refreshSeats() async {
    if (!mounted || state.error?.requiresLogin == true) return;
    if (_refreshingSeats || state.isLoading || state.isUpdatingSeat || state.isBooking) {
      _scheduleSeatRefresh();
      return;
    }

    final revision = _seatRevision;
    _refreshingSeats = true;
    try {
      final seats = await _seatRepo.getSeats(showtimeId);
      if (!mounted) return;
      if (revision != _seatRevision) {
        _scheduleSeatRefresh();
        return;
      }
      state = state.copyWith(
        seats: seats,
        selectedSeats: seats.where((seat) => seat.isHeldByMe).toList(),
        error: state.error,
      );
    } catch (error) {
      if (!mounted || revision != _seatRevision) return;
      final failure = ApiFailure.from(error);
      if (failure.requiresLogin) state = state.copyWith(error: failure);
    } finally {
      _refreshingSeats = false;
    }
  }

  Future<void> toggleSeat(SeatModel seat) async {
    if (state.isBooking || state.isUpdatingSeat || seat.isBooked) return;

    final isSelected = state.selectedSeats.any((s) => s.id == seat.id);
    if (!isSelected && state.selectedSeats.length >= 8) {
      state = state.copyWith(
        error: const ApiFailure('Bạn chỉ có thể chọn tối đa 8 ghế/lần'),
      );
      return;
    }

    final fallback = isSelected
        ? 'Không thể bỏ giữ ghế. Vui lòng thử lại.'
        : 'Không thể giữ ghế. Vui lòng thử lại.';
    _seatRevision++;
    state = state.copyWith(isUpdatingSeat: true);
    try {
      final userId = await _storage.getUserIdFromToken();
      if (userId == null) throw const ApiFailure.signIn();
      if (isSelected) {
        final released = await _seatRepo.cancelHoldSeat(showtimeId, seat.id, userId);
        if (!released) throw ApiFailure(fallback);
      } else {
        final held = await _seatRepo.holdSeat(showtimeId, seat.id, userId);
        if (!held) {
          throw const ApiFailure('Ghế đã có người khác giữ hoặc đặt. Vui lòng chọn lại.');
        }
        if (!mounted) {
          await _seatRepo.cancelHoldSeat(showtimeId, seat.id, userId);
          return;
        }
      }
      if (!mounted) return;
      final updated = isSelected
          ? state.selectedSeats.where((s) => s.id != seat.id).toList()
          : [...state.selectedSeats, seat];
      state = state.copyWith(isUpdatingSeat: false, selectedSeats: updated);
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isUpdatingSeat: false,
          error: ApiFailure.from(error, fallback: fallback),
        );
      }
    }
  }

  Future<BookingResponseModel?> createBooking() async {
    if (state.isBooking || state.isUpdatingSeat) return null;
    if (state.selectedSeats.isEmpty) {
      state = state.copyWith(
        error: const ApiFailure('Vui lòng chọn ít nhất 1 ghế'),
      );
      return null;
    }

    final seatIds = state.selectedSeats.map((seat) => seat.id).toList();
    final total = state.totalPrice;
    _seatRevision++;
    state = state.copyWith(isBooking: true, error: null);
    var fallback = 'Không thể giữ ghế. Vui lòng thử lại.';
    try {
      final userId = await _storage.getUserIdFromToken();
      if (userId == null) throw const ApiFailure.signIn();

      // Recheck holds because they can expire before checkout.
      for (final seatId in seatIds) {
        final held = await _seatRepo.holdSeat(showtimeId, seatId, userId);
        if (!held) {
          if (mounted) {
            state = state.copyWith(
              selectedSeats: state.selectedSeats.where((seat) => seat.id != seatId).toList(),
            );
          }
          throw const ApiFailure('Ghế đã có người khác giữ hoặc đặt. Vui lòng chọn lại.');
        }
      }

      fallback = 'Không thể đặt vé. Vui lòng thử lại.';
      final response = await _bookingRepo.bookTicket(
        userId: userId,
        showtimeId: showtimeId,
        seatIds: seatIds,
        total: total,
      );

      if (mounted) {
        state = state.copyWith(
          isBooking: false,
          bookingResponse: response,
          selectedSeats: const [],
        );
      }
      return response;
    } catch (e) {
      if (kDebugMode && e is DioException) {
        final request = e.requestOptions;
        debugPrint('${request.method} ${request.uri.path}: '
            '${e.response?.statusCode ?? e.type.name}');
      }
      if (mounted) {
        state = state.copyWith(
          isBooking: false,
          error: ApiFailure.from(e, fallback: fallback),
        );
      }
      return null;
    }
  }

  Future<void> releaseHeldSeats() async {
    if (state.selectedSeats.isEmpty) return;
    try {
      final userId = await _storage.getUserIdFromToken();
      if (userId == null) return;
      for (final seat in state.selectedSeats) {
        await _seatRepo.cancelHoldSeat(showtimeId, seat.id, userId);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _expiryRefresh?.cancel();
    _seatConnection?.deactivate();
    super.dispose();
  }
}

final seatProvider = StateNotifierProvider.autoDispose
    .family<SeatNotifier, SeatState, int>((ref, showtimeId) {
  final seatRepo = ref.watch(seatRepositoryProvider);
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  final bookingRepo = ref.watch(bookingRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  final client = ref.watch(dioClientProvider);
  return SeatNotifier(
    showtimeId,
    seatRepo,
    showtimeRepo,
    bookingRepo,
    storage,
    SeatRealtimeDataSource(client),
  );
});
