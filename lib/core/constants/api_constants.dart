import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Base URL configuration:
  // For Android Emulator: http://10.0.2.2:8080
  // For iOS Simulator / macOS / Web: http://127.0.0.1:8080
  // For Physical Device: configure LAN IP via Server Settings (persisted locally)
  static String get defaultBaseUrl {
    if (!kIsWeb && Platform.isIOS) {
      return 'http://127.0.0.1:8080';
    }
    return 'http://10.0.2.2:8080';
  }

  static String baseUrl = defaultBaseUrl;

  /// WebSocket STOMP endpoint compatible with Spring Boot SockJS (`/ws/websocket`)
  static String get wsUrl {
    final normalized =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    if (normalized.startsWith('https://')) {
      return '${normalized.replaceFirst('https://', 'wss://')}/ws/websocket';
    }
    return '${normalized.replaceFirst('http://', 'ws://')}/ws/websocket';
  }

  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Authentication endpoints
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // User endpoints
  static const String userInfo = '/user/info';

  // Movies & Categories (Public)
  static const String publicMovies = '/public/movies';
  static const String publicMovieDetail = '/public/movie'; // /public/movie/{id}
  static const String moviesByCategory = '/public/movies/withCate'; // /public/movies/withCate/{id}
  static const String searchMovies = '/public/movies/search'; // ?name={name}
  static const String categories = '/public/cate';

  // Showtimes
  static const String showtimeDates = '/user/showtime/dates';
  static const String showtimesByMovieAndDate = '/user/showtime'; // /user/showtime/{movieId}/{date}
  static const String showtimeDetail = '/user/showtime'; // /user/showtime/{showtimeId}

  // Seats & Booking
  static const String seats = '/user/seat/get'; // ?auditoriumId={}&showtimeId={}
  static const String holdSeat = '/user/seat/hold';
  static const String cancelHoldSeat = '/user/seat/cancel-hold';
  static const String bookTicket = '/user/book';
  static const String bookingState = '/user/booking'; // /user/booking/{id}/state
  static const String cancelBooking = '/user/cancel-book';

  // Tickets
  static const String userTickets = '/user/tickets';
  static const String ticketDetail = '/user/ticket'; // /user/ticket/{id}

  // Ratings
  static const String rateMovie = '/user/rating';
  static const String movieRatings = '/user/rate'; // /user/rate/{movieId}

  // Admin endpoints (Requires ROLE_ADMIN)
  static const String adminRevenueDaily = '/admin/revenue/daily'; // /{from}/{to}
  static const String adminAddMovie = '/admin/movie/add';
  static const String adminUpdateMovie = '/admin/movie/update'; // /{id}
  static const String adminDeleteMovie = '/admin/movie/delete'; // /{id}
  static const String adminSchedule = '/admin/schedule';
  static const String adminScheduleMovie = '/admin/schedule-movie';
  static const String adminCountSeat = '/admin/count-seat'; // /{showtimeId}
}

