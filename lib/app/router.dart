import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/models/ticket_model.dart';
import '../features/admin/presentation/admin_create_schedule_screen.dart';
import '../features/admin/presentation/admin_home_screen.dart';
import '../features/admin/presentation/admin_movie_detail_screen.dart';
import '../features/admin/presentation/admin_movie_manage_screen.dart';
import '../features/admin/presentation/admin_schedule_screen.dart';
import '../features/admin/presentation/admin_showtime_detail_screen.dart';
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
    initialLocation: '/login',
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
      // Ported Admin Routes from movie-ticket NavGraph.kt
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/movies',
        builder: (context, state) => const AdminMovieManageScreen(),
      ),
      GoRoute(
        path: '/admin/movie/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return AdminMovieDetailScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/admin/schedule',
        builder: (context, state) => const AdminScheduleScreen(),
      ),
      GoRoute(
        path: '/admin/showtime-detail/:movieId',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['movieId'] ?? '') ?? 0;
          return AdminShowtimeDetailScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/admin/create-showtime/:movieId',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['movieId'] ?? '') ?? 0;
          return AdminCreateScheduleScreen(movieId: id);
        },
      ),
      // User Routes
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
          final ticket =
              state.extra is TicketModel ? state.extra as TicketModel : null;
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
      final authState = ref.read(authStateProvider);
      final isAuth = authState.isAuthenticated;
      final isAdmin = authState.isAdmin;
      final loc = state.matchedLocation;

      if (!authState.isInitialized) return null;

      final isProtected = loc.startsWith('/seat-selection') ||
          loc.startsWith('/payment') ||
          loc.startsWith('/ticket/') ||
          loc == '/tickets' ||
          loc == '/profile';
      final isAdminRoute = loc == '/admin' || loc.startsWith('/admin/');

      if (!isAuth) {
        if (loc == '/login' ||
            loc == '/signup' ||
            loc == '/reset-password' ||
            loc == '/conditions') {
          return null;
        }
        if (isProtected || isAdminRoute) return '/login';
        return null;
      }

      if (loc == '/login' || loc == '/signup') {
        return isAdmin ? '/admin' : '/home';
      }

      if (isAdminRoute && !isAdmin) {
        return '/home';
      }

      if (loc == '/home' && isAdmin) {
        return '/admin';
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
