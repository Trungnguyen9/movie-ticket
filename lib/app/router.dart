import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/models/ticket_model.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/conditions/presentation/conditions_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/movies/presentation/movie_detail_screen.dart';
import '../features/payment/presentation/payment_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/seats/presentation/seat_selection_screen.dart';
import '../features/tickets/presentation/ticket_history_screen.dart';
import '../features/tickets/presentation/ticket_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authentication = ValueNotifier(ref.read(authStateProvider).isAuthenticated);
  ref.listen(authStateProvider.select((state) => state.isAuthenticated),
      (_, isAuthenticated) => authentication.value = isAuthenticated);

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: authentication,
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/conditions',
        builder: (context, state) => const ConditionsScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/movie/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return MovieDetailScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/seat-selection/:showtimeId',
        builder: (context, state) {
          final showtimeId =
              int.tryParse(state.pathParameters['showtimeId'] ?? '') ?? 0;
          return SeatSelectionScreen(showtimeId: showtimeId);
        },
      ),
      GoRoute(
        path: '/payment/:bookingId',
        builder: (context, state) {
          final bookingId =
              int.tryParse(state.pathParameters['bookingId'] ?? '') ?? 0;
          final qrUrl = state.uri.queryParameters['qrUrl'] ?? '';
          final showtimeId =
              int.tryParse(state.uri.queryParameters['showtimeId'] ?? '') ?? 0;

          return PaymentScreen(
            bookingId: bookingId,
            qrUrl: qrUrl,
            showtimeId: showtimeId,
          );
        },
      ),
      GoRoute(
        path: '/ticket/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final ticket = state.extra is TicketModel ? state.extra as TicketModel : null;
          return TicketScreen(ticketId: id, initialTicket: ticket);
        },
      ),
      GoRoute(
        path: '/tickets',
        builder: (context, state) => const TicketHistoryScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    redirect: (context, state) {
      final isAuth = authentication.value;
      // If user is not authenticated and trying to access protected booking routes
      final isProtected = state.matchedLocation.startsWith('/seat-selection') ||
          state.matchedLocation.startsWith('/payment') ||
          state.matchedLocation.startsWith('/ticket/') ||
          state.matchedLocation == '/tickets' ||
          state.matchedLocation == '/profile';

      if (!isAuth && isProtected) {
        return '/login';
      }

      if (isAuth && (state.matchedLocation == '/login' || state.matchedLocation == '/signup')) {
        return '/home';
      }

      return null;
    },
  );
  ref.onDispose(() {
    router.dispose();
    authentication.dispose();
  });
  return router;
});
