import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../providers/showtime_reminder_provider.dart';
import '../providers/showtime_system_notifications.dart';

class ShowtimeReminderAlert extends ConsumerStatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const ShowtimeReminderAlert({super.key, required this.navigatorKey, required this.child});

  @override
  ConsumerState<ShowtimeReminderAlert> createState() => _ShowtimeReminderAlertState();
}

class _ShowtimeReminderAlertState extends ConsumerState<ShowtimeReminderAlert>
    with WidgetsBindingObserver {
  static const _leadTime = Duration(minutes: 15);
  final _shown = <ShowtimeReminder>{};
  final _systemNotifications = ShowtimeSystemNotifications();
  Timer? _timer;
  bool _displaying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(authStateProvider.select((state) => state.isAuthenticated),
        (_, signedIn) {
      if (!signedIn) {
        _timer?.cancel();
        _shown.clear();
        _systemNotifications.cancelPending();
      }
    });
    ref.listenManual(showtimeRemindersProvider, (_, __) {
      _schedule();
      _syncSystemNotifications();
    }, fireImmediately: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _schedule();
      _syncSystemNotifications();
    } else {
      _timer?.cancel();
    }
  }

  void _syncSystemNotifications() {
    if (!ref.read(authStateProvider).isAuthenticated) return;
    final reminders = ref.read(showtimeRemindersProvider).asData?.value;
    if (reminders != null) _systemNotifications.sync(reminders);
  }

  void _schedule() {
    _timer?.cancel();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (_displaying || (lifecycle != null && lifecycle != AppLifecycleState.resumed)) return;
    final reminders = ref.read(showtimeRemindersProvider).asData?.value;
    if (reminders == null) return;
    final now = DateTime.now();
    for (final reminder in reminders) {
      if (_shown.contains(reminder) || !reminder.startsAt.isAfter(now)) continue;
      final delay = reminder.startsAt.subtract(_leadTime).difference(now);
      _timer = Timer(delay.isNegative ? Duration.zero : delay, () => _show(reminder));
      break;
    }
  }

  Future<void> _show(ShowtimeReminder reminder) async {
    if (!mounted) return;
    final overlay = widget.navigatorKey.currentState?.overlay;
    if (overlay == null) {
      _timer = Timer(const Duration(seconds: 1), _schedule);
      return;
    }
    if (!reminder.startsAt.isAfter(DateTime.now())) {
      _schedule();
      return;
    }

    _shown.add(reminder);
    _displaying = true;
    final time = MaterialLocalizations.of(overlay.context).formatTimeOfDay(
      TimeOfDay.fromDateTime(reminder.startsAt),
      alwaysUse24HourFormat: true,
    );
    final movie = reminder.title.isEmpty ? 'Suất chiếu của bạn' : reminder.title;
    final room = reminder.room.isEmpty ? '' : '\nPhòng chiếu: ${reminder.room}';
    await showDialog<void>(
      context: overlay.context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: const Text('Sắp đến giờ chiếu'),
        content: Text('$movie bắt đầu lúc $time.$room'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Đã hiểu')),
        ],
      ),
    );
    _displaying = false;
    if (mounted) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
