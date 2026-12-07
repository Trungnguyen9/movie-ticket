import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/data/models/movie_model.dart';
import 'package:movie_ticket_flutter/data/models/showtime_model.dart';
import 'package:movie_ticket_flutter/data/models/seat_model.dart';
import 'package:movie_ticket_flutter/data/models/ticket_model.dart';

void main() {
  group('Model Deserialization Tests', () {
    test('MovieModel parses standard JSON correctly', () {
      final json = {
        'id': 1,
        'title': 'Dune: Part Two',
        'des': 'Paul Atreides unites with Chani...',
        'poster': 'https://image.tmdb.org/t/p/w500/dune2.jpg',
        'trailer': 'https://youtube.com/watch?v=123',
        'duration': 166,
        'cast': 'Timothée Chalamet, Zendaya',
        'avg': 8.8,
        'director': 'Denis Villeneuve',
        'startDate': '2024-03-01',
        'endDate': '2024-04-30',
        'category': {
          'id': 1,
          'name': 'Khoa học viễn tưởng'
        }
      };

      final movie = MovieModel.fromJson(json);
      expect(movie.id, 1);
      expect(movie.title, 'Dune: Part Two');
      expect(movie.duration, 166);
      expect(movie.avg, 8.8);
      expect(movie.director, 'Denis Villeneuve');
      expect(movie.category?.name, 'Khoa học viễn tưởng');
    });

    test('ShowtimeModel handles Spring Boot array datetime [year, month, day, hour, minute]', () {
      final json = {
        'id': 10,
        'startTime': [2026, 11, 24, 19, 30],
        'endTime': [2026, 11, 24, 21, 45],
        'auditorium': {
          'id': 1,
          'name': 'Rạp 1 - IMAX',
          'totalSeats': 120
        }
      };

      final showtime = ShowtimeModel.fromJson(json);
      expect(showtime.id, 10);
      expect(showtime.formattedStartTime, '19:30');
      expect(showtime.formattedEndTime, '21:45');
      expect(showtime.auditorium?.name, 'Rạp 1 - IMAX');
    });

    test('SeatModel parses seat types and status correctly', () {
      final json = {
        'id': 50,
        'row': 'E',
        'col': 7,
        'state': 0,
        'price': 90000.0,
        'type': {
          'id': 1,
          'name': 'VIP',
          'price': 90000.0
        }
      };

      final seat = SeatModel.fromJson(json);
      expect(seat.id, 50);
      expect(seat.seatCode, 'E7');
      expect(seat.isAvailable, true);
      expect(seat.isVip, true);
    });

    test('TicketModel parses Backend TicketDTO JSON correctly', () {
      final json = {
        'movieName': 'Dune: Part Two',
        'audName': 'Rạp 1 - IMAX',
        'ticketId': 42,
        'payTime': '2026-12-07T20:00:00',
        'total': 180000.0,
        'qr': 'https://res.cloudinary.com/demo/image/upload/qr.png',
        'seat': [
          {'row': 'E', 'col': 7},
          {'row': 'E', 'col': 8},
        ]
      };

      final ticket = TicketModel.fromJson(json);
      expect(ticket.id, 42);
      expect(ticket.movieTitle, 'Dune: Part Two');
      expect(ticket.auditoriumName, 'Rạp 1 - IMAX');
      expect(ticket.totalPrice, 180000.0);
      expect(ticket.qrCodeUrl, 'https://res.cloudinary.com/demo/image/upload/qr.png');
      expect(ticket.seatNumbers, ['E7', 'E8']);
    });

    test('RatingModel parses Backend RatingResponseDTO JSON correctly', () {
      final json = {
        'userId': 5,
        'username': 'Nguyen Van A',
        'score': 5,
        'comment': 'Phim rất hay!',
        'ratedAt': '2026-12-07T19:30:00'
      };

      final rating = RatingModel.fromJson(json);
      expect(rating.id, 5);
      expect(rating.userName, 'Nguyen Van A');
      expect(rating.score, 5.0);
      expect(rating.comment, 'Phim rất hay!');
      expect(rating.createdAt, '2026-12-07T19:30:00');
    });
  });
}
