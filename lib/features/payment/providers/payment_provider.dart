import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/showtime_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../movies/providers/movie_detail_provider.dart';
import '../../seats/providers/seat_provider.dart';

class PaymentState {
  final int bookingId;
  final String qrUrl;
  final int showtimeId;
  final ShowtimeModel? showtime;
  final int remainingSeconds;
  final bool isPolling;
  final bool isPaid;
  final bool isExpired;
  final ApiFailure? error;

  const PaymentState({
    required this.bookingId,
    required this.qrUrl,
    required this.showtimeId,
    this.showtime,
    this.remainingSeconds = 600, // 10 minutes
    this.isPolling = false,
    this.isPaid = false,
    this.isExpired = false,
    this.error,
  });

  String get formattedTime {
    final m = remainingSeconds ~/ 60;
    final s = remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  PaymentState copyWith({
    ShowtimeModel? showtime,
    int? remainingSeconds,
    bool? isPolling,
    bool? isPaid,
    bool? isExpired,
    ApiFailure? error,
  }) {
    return PaymentState(
      bookingId: bookingId,
      qrUrl: qrUrl,
      showtimeId: showtimeId,
      showtime: showtime ?? this.showtime,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isPolling: isPolling ?? this.isPolling,
      isPaid: isPaid ?? this.isPaid,
      isExpired: isExpired ?? this.isExpired,
      error: error ?? this.error,
    );
  }
}

class PaymentNotifier extends StateNotifier<PaymentState> {
  final BookingRepository _bookingRepo;
  final ShowtimeRepository _showtimeRepo;
  final SecureStorageService _storage;
  Timer? _countdownTimer;
  Timer? _pollingTimer;

  PaymentNotifier({
    required int bookingId,
    required String qrUrl,
    required int showtimeId,
    required BookingRepository bookingRepo,
    required ShowtimeRepository showtimeRepo,
    required SecureStorageService storage,
  })  : _bookingRepo = bookingRepo,
        _showtimeRepo = showtimeRepo,
        _storage = storage,
        super(PaymentState(
          bookingId: bookingId,
          qrUrl: qrUrl,
          showtimeId: showtimeId,
        )) {
    _init();
  }

  Future<void> _init() async {
    try {
      final st = await _showtimeRepo.getShowtimeDetail(state.showtimeId);
      state = state.copyWith(showtime: st);
    } catch (_) {}

    _startCountdown();
    _startPolling();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        timer.cancel();
        _pollingTimer?.cancel();
        state = state.copyWith(isExpired: true);
        cancelBooking();
      }
    });
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final bookingState = await _bookingRepo.getBookingState(state.bookingId);
        if (!mounted || !timer.isActive) return;
        if (bookingState == 1) {
          timer.cancel();
          _countdownTimer?.cancel();
          final showtime = state.showtime;
          final startsAt = showtime?.startsAt;
          if (startsAt != null && startsAt.isAfter(DateTime.now())) {
            try {
              await _storage.saveShowtimeReminder(state.bookingId, {
                'startsAt': startsAt.toIso8601String(),
                'title': showtime?.movie?.title ?? '',
                'room': showtime?.auditorium?.name ?? '',
              });
            } catch (_) {
              // The confirmed payment can still open its ticket.
            }
          }
          if (!mounted) return;
          state = state.copyWith(isPaid: true);
        } else if (bookingState == 2) {
          timer.cancel();
          _countdownTimer?.cancel();
          state = state.copyWith(isExpired: true);
        }
      } catch (_) {}
    });
  }

  Future<bool> cancelBooking() async {
    try {
      final userId = await _storage.getUserIdFromToken();
      if (userId == null) throw const ApiFailure.signIn();
      final cancelled = await _bookingRepo.cancelBooking(state.bookingId, userId);
      if (!cancelled) throw const ApiFailure('Không thể hủy lượt đặt vé. Vui lòng thử lại.');
      _pollingTimer?.cancel();
      _countdownTimer?.cancel();
      return true;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          error: ApiFailure.from(error, fallback: 'Không thể hủy lượt đặt vé. Vui lòng thử lại.'),
        );
      }
      return false;
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }
}

typedef PaymentArgs = ({int bookingId, String qrUrl, int showtimeId});

final paymentProvider = StateNotifierProvider.autoDispose
    .family<PaymentNotifier, PaymentState, PaymentArgs>((ref, args) {
  final bookingRepo = ref.watch(bookingRepositoryProvider);
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);

  return PaymentNotifier(
    bookingId: args.bookingId,
    qrUrl: args.qrUrl,
    showtimeId: args.showtimeId,
    bookingRepo: bookingRepo,
    showtimeRepo: showtimeRepo,
    storage: storage,
  );
});
