import '../../data/repositories/ticket_repository.dart';
import '../storage/secure_storage_service.dart';

/// Resolves the logged-in user's ID from secure storage, falling back to
/// fetching `/user/info` if the ID was not yet cached locally.
Future<int> resolveUserId(
  SecureStorageService storage,
  TicketRepository ticketRepo,
) async {
  final cachedId = await storage.getUserId();
  if (cachedId != null && cachedId > 0) {
    return cachedId;
  }

  final user = await ticketRepo.getUserInfo();
  final fetchedId = user.id;
  if (fetchedId == null || fetchedId <= 0) {
    throw Exception('Không thể xác định tài khoản người dùng');
  }
  await storage.saveUserId(fetchedId);
  return fetchedId;
}

