import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import 'showtime_reminder_provider.dart';

class ShowtimeSystemNotifications {
  static const _payloadPrefix = 'showtime-reminder:';
  static const _leadTime = Duration(minutes: 30);
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _queue = Future.value();
  bool _initialized = false;
  bool _requestedPermission = false;
  bool _requestedExactAlarm = false;

  bool get _supported => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
       defaultTargetPlatform == TargetPlatform.iOS);

  void sync(List<ShowtimeReminder> reminders) {
    if (!_supported || reminders.isEmpty) return;
    _enqueue(() => _schedule(reminders));
  }

  void cancelPending() {
    if (!_supported) return;
    _enqueue(() async {
      for (final notification in await _plugin.pendingNotificationRequests()) {
        if (notification.payload?.startsWith(_payloadPrefix) == true) {
          await _plugin.cancel(notification.id);
        }
      }
    });
  }

  void _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) async {
      try {
        if (!_initialized) {
          await _plugin.initialize(const InitializationSettings(
            android: AndroidInitializationSettings('ic_showtime_notification'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ));
          _initialized = true;
        }
        await action();
      } catch (error) {
        if (kDebugMode) debugPrint('Lỗi thông báo suất chiếu: ${error.runtimeType}');
      }
    });
  }

  Future<void> _schedule(List<ShowtimeReminder> reminders) async {
    final now = DateTime.now();
    final upcoming = reminders.where((r) => r.startsAt.subtract(_leadTime).isAfter(now));
    if (upcoming.isEmpty) return;

    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (!_requestedPermission) {
      _requestedPermission = true;
      await android?.requestNotificationsPermission();
      await ios?.requestPermissions(alert: true, sound: true);
    }
    if (android != null && await android.areNotificationsEnabled() != true) return;
    if (ios != null && (await ios.checkPermissions())?.isEnabled != true) return;

    final exact = await android?.canScheduleExactNotifications() ?? false;
    final payload = '$_payloadPrefix${exact ? 'exact' : 'standard'}';
    final pending = {
      for (final notification in await _plugin.pendingNotificationRequests())
        notification.id: notification.payload,
    };
    for (final reminder in upcoming.take(64)) {
      final id = _id(reminder);
      if (pending[id] == payload) continue;
      final notifyAt = reminder.startsAt.subtract(_leadTime);
      if (!notifyAt.isAfter(DateTime.now())) continue;
      final movie = reminder.title.isEmpty ? 'Suất chiếu của bạn' : reminder.title;
      final time = DateFormat('HH:mm').format(reminder.startsAt);
      final room = reminder.room.isEmpty ? '' : ' · ${reminder.room}';
      await _plugin.zonedSchedule(
        id,
        'Sắp đến giờ chiếu',
        '$movie bắt đầu lúc $time$room',
        tz.TZDateTime.from(notifyAt, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'showtime_reminders',
            'Nhắc giờ chiếu',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    }
    if (android != null && !exact && !_requestedExactAlarm) {
      _requestedExactAlarm = true;
      await android.requestExactAlarmsPermission();
      if (await android.canScheduleExactNotifications() == true) {
        await _schedule(reminders);
      }
    }
  }

  int _id(ShowtimeReminder reminder) {
    final key = '${reminder.startsAt.millisecondsSinceEpoch}|${reminder.title}|${reminder.room}';
    var hash = 1;
    for (final code in key.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return hash;
  }
}
