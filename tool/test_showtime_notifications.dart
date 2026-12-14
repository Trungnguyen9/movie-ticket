import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:movie_ticket_flutter/features/tickets/providers/showtime_system_notifications.dart';

void main() {
  if (!kDebugMode) return;
  final notifications = ShowtimeSystemNotifications();
  runApp(MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Kiểm thử nhắc giờ chiếu')),
      body: Center(
        child: FilledButton(
          onPressed: () {
            final now = DateTime.now();
            // Keep the real 30-minute lead time and use synthetic showtimes.
            notifications.sync([
              (
                startsAt: now.add(const Duration(minutes: 30, seconds: 25)),
                title: 'Phim thử nghiệm (chạy nền)',
                room: 'Phòng thử nghiệm',
              ),
              (
                startsAt: now.add(const Duration(minutes: 30, seconds: 55)),
                title: 'Phim thử nghiệm (đã đóng)',
                room: 'Phòng thử nghiệm',
              ),
            ]);
          },
          child: const Text('Đặt hai thông báo sau 25 và 55 giây'),
        ),
      ),
    ),
  ));
}
