import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/user_session_helper.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/showtime_repository.dart';
import '../../../data/repositories/ticket_repository.dart';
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
  final String? error;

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
    String? error,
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
      error: error,
    );
  }
}

class PaymentNotifier extends StateNotifier<PaymentState> {
  final BookingRepository _bookingRepo;
  final ShowtimeRepository _showtimeRepo;
  final TicketRepository _ticketRepo;
  final SecureStorageService _storage;
  Timer? _countdownTimer;
  Timer? _pollingTimer;

  PaymentNotifier({
    required int bookingId,
    required String qrUrl,
    required int showtimeId,
    required BookingRepository bookingRepo,
    required ShowtimeRepository showtimeRepo,
    required TicketRepository ticketRepo,
    required SecureStorageService storage,
  })  : _bookingRepo = bookingRepo,
        _showtimeRepo = showtimeRepo,
        _ticketRepo = ticketRepo,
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
        if (bookingState == 1) {
          timer.cancel();
          _countdownTimer?.cancel();
          state = state.copyWith(isPaid: true);
        } else if (bookingState == 2) {
          timer.cancel();
          _countdownTimer?.cancel();
          state = state.copyWith(isExpired: true);
        }
      } catch (_) {}
    });
  }

  Future<void> cancelBooking() async {
    _pollingTimer?.cancel();
    _countdownTimer?.cancel();
    try {
      final userId = await resolveUserId(_storage, _ticketRepo);
      await _bookingRepo.cancelBooking(state.bookingId, userId);
    } catch (_) {}
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }
}

final paymentProvider = StateNotifierProvider.autoDispose
    .family<PaymentNotifier, PaymentState, Map<String, dynamic>>((ref, args) {
  final bookingId = args['bookingId'] as int;
  final qrUrl = args['qrUrl'] as String;
  final showtimeId = args['showtimeId'] as int;

  final bookingRepo = ref.watch(bookingRepositoryProvider);
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);

  return PaymentNotifier(
    bookingId: bookingId,
    qrUrl: qrUrl,
    showtimeId: showtimeId,
    bookingRepo: bookingRepo,
    showtimeRepo: showtimeRepo,
    ticketRepo: ticketRepo,
    storage: storage,
  );
});
