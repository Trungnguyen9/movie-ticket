import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/theme/colors.dart';
import 'package:movie_ticket_flutter/core/theme/theme.dart';

void main() {
  testWidgets('CinemaTheme dark theme smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CinemaTheme.darkTheme,
        home: const Scaffold(
          body: Center(
            child: Text(
              'CINEMA VÉ PHIM',
              style: TextStyle(color: CinemaColors.textPrimary),
            ),
          ),
        ),
      ),
    );

    expect(find.text('CINEMA VÉ PHIM'), findsOneWidget);
  });
}
