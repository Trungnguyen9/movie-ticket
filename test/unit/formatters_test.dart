import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/utils/formatters.dart';

void main() {
  group('Formatters Tests', () {
    test('formatCurrency formats VND correctly', () {
      final formatted = Formatters.formatCurrency(100000);
      expect(formatted.contains('100.000'), isTrue);
      expect(formatted.contains('đ'), isTrue);
    });

    test('formatDate formats DateTime to dd/MM/yyyy', () {
      final date = DateTime(2026, 11, 24);
      expect(Formatters.formatDate(date), '24/11/2026');
    });

    test('formatShortDayOfWeek returns T2..CN', () {
      final monday = DateTime(2026, 11, 23);
      final sunday = DateTime(2026, 11, 29);
      expect(Formatters.formatShortDayOfWeek(monday), 'T2');
      expect(Formatters.formatShortDayOfWeek(sunday), 'CN');
    });
  });
}
