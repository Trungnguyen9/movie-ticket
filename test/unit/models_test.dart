import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/data/models/movie_model.dart';
import 'package:movie_ticket_flutter/data/models/showtime_model.dart';
import 'package:movie_ticket_flutter/data/models/seat_model.dart';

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
  });
}
