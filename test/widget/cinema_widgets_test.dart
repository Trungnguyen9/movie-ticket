import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/theme/theme.dart';
import 'package:movie_ticket_flutter/core/widgets/cinema_button.dart';
import 'package:movie_ticket_flutter/core/widgets/cinema_text_field.dart';

void main() {
  group('Cinema Core UI Widgets Tests', () {
    testWidgets('CinemaButton renders label and responds to tap', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: CinemaTheme.darkTheme,
          home: Scaffold(
            body: CinemaButton(
              text: 'ĐẶT VÉ NGAY',
              onPressed: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('ĐẶT VÉ NGAY'), findsOneWidget);
      await tester.tap(find.text('ĐẶT VÉ NGAY'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('CinemaButton shows loading indicator when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CinemaTheme.darkTheme,
          home: Scaffold(
            body: CinemaButton(
              text: 'ĐẶT VÉ',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('ĐẶT VÉ'), findsNothing);
    });

    testWidgets('CinemaTextField accepts text input', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          theme: CinemaTheme.darkTheme,
          home: Scaffold(
            body: CinemaTextField(
              controller: controller,
              label: 'Email',
              hint: 'user@example.com',
            ),
          ),
        ),
      );

      expect(find.text('Email'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'test@gmail.com');
      expect(controller.text, 'test@gmail.com');
    });
  });
}
