import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../movies/providers/movie_detail_provider.dart';

typedef ShowtimeReminder = ({DateTime startsAt, String title, String room});

final showtimeRemindersProvider = FutureProvider<List<ShowtimeReminder>>((ref) async {
  final auth = ref.watch(authStateProvider.select(
    (state) => (signedIn: state.isAuthenticated, admin: state.isAdmin),
  ));
  if (!auth.signedIn || auth.admin) return [];

  final storage = ref.watch(secureStorageProvider);
  final tickets = ref.watch(ticketRepositoryProvider);
  final saved = <ShowtimeReminder>{};
  final now = DateTime.now();

  try {
    for (final reminder in await storage.readShowtimeReminders()) {
      final startsAt = DateTime.tryParse(reminder['startsAt']?.toString() ?? '');
      if (startsAt != null && startsAt.isAfter(now)) {
        saved.add((
          startsAt: startsAt.toLocal(),
          title: reminder['title']?.toString() ?? '',
          room: reminder['room']?.toString() ?? '',
        ));
      }
    }
  } catch (_) {
    // Ticket history can supply the showtime when local storage is unavailable.
  }

  try {
    for (final ticket in await tickets.getUserTickets()) {
      final startsAt = ticket.showtimeStartsAt;
      if (startsAt != null && startsAt.isAfter(now)) {
        saved.add((startsAt: startsAt.toLocal(), title: ticket.movieTitle, room: ticket.auditoriumName));
      }
    }
  } catch (_) {
    // Keep reminders saved from confirmed payments if history is unavailable.
  }

  return saved.toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
});
