import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/theme.dart';
import '../features/tickets/presentation/showtime_reminder_alert.dart';
import '../features/chat/widgets/ai_chat_host.dart';
import 'router.dart';

class MovieTicketApp extends ConsumerWidget {
  const MovieTicketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Cinema Ticket',
      debugShowCheckedModeBanner: false,
      theme: CinemaTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      builder: (context, child) => ShowtimeReminderAlert(
        navigatorKey: router.routerDelegate.navigatorKey,
        child: AiChatHost(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
