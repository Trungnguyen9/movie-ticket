import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/ticket_model.dart';
import '../../movies/providers/movie_detail_provider.dart';

final userTicketsProvider = FutureProvider.autoDispose<List<TicketModel>>((ref) async {
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  return await ticketRepo.getUserTickets();
});

final ticketDetailProvider = FutureProvider.autoDispose.family<TicketModel, int>((ref, ticketId) async {
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  return await ticketRepo.getTicketDetail(ticketId);
});
