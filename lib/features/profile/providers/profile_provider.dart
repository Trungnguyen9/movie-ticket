import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/user_model.dart';
import '../../movies/providers/movie_detail_provider.dart';

final userInfoProvider = FutureProvider.autoDispose<UserModel>((ref) async {
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  return await ticketRepo.getUserInfo();
});

