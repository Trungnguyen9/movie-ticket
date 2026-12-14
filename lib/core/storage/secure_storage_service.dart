import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _tokenKey = 'jwt_token';
  static const _userIdKey = 'user_id';
  static const _userEmailKey = 'user_email';
  static const _userRoleKey = 'user_role';
  static const _baseUrlKey = 'backend_base_url';

  final FlutterSecureStorage _storage;

  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
            );

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<int?> getUserIdFromToken() async {
    final token = await getToken();
    final claims = token == null ? null : _readClaims(token);
    if (claims == null) return null;

    for (final key in ['userId', 'user_id', 'id', 'sub']) {
      final value = claims[key];
      final id = value is String ? int.tryParse(value, radix: 10) : value;
      if (id is int && id > 0 && id <= 2147483647) return id;
    }
    return null;
  }

  bool isTokenExpired(String token) {
    final expiry = _readClaims(token)?['exp'];
    return expiry is num &&
        expiry <= DateTime.now().millisecondsSinceEpoch / 1000;
  }

  Map<String, dynamic>? _readClaims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map<String, dynamic> ? claims : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> saveUserEmail(String email) async {
    await _storage.write(key: _userEmailKey, value: email);
  }

  Future<String?> getUserEmail() async {
    return await _storage.read(key: _userEmailKey);
  }

  Future<void> saveUserRole(String role) async {
    await _storage.write(key: _userRoleKey, value: role);
  }

  Future<String?> getUserRole() async {
    return await _storage.read(key: _userRoleKey);
  }

  Future<void> saveBaseUrl(String url) async {
    await _storage.write(key: _baseUrlKey, value: url);
  }

  Future<String?> getBaseUrl() async {
    return await _storage.read(key: _baseUrlKey);
  }

  Future<void> saveShowtimeReminder(
    int bookingId,
    Map<String, String> reminder,
  ) async {
    final prefix = await _showtimeReminderPrefix();
    if (prefix == null) return;
    await _storage.write(key: '$prefix$bookingId', value: jsonEncode(reminder));
  }

  Future<List<Map<String, dynamic>>> readShowtimeReminders() async {
    final prefix = await _showtimeReminderPrefix();
    if (prefix == null) return [];
    final entries = await _storage.readAll();
    final reminders = <Map<String, dynamic>>[];
    for (final entry in entries.entries) {
      if (!entry.key.startsWith(prefix)) continue;
      try {
        final data = jsonDecode(entry.value);
        if (data is! Map<String, dynamic>) continue;
        final startsAt = DateTime.tryParse(data['startsAt']?.toString() ?? '');
        if (startsAt != null && startsAt.isAfter(DateTime.now())) {
          reminders.add(data);
        } else {
          await _storage.delete(key: entry.key);
        }
      } on FormatException {
        await _storage.delete(key: entry.key);
      }
    }
    return reminders;
  }

  Future<String?> _showtimeReminderPrefix() async {
    final userId = await getUserIdFromToken();
    if (userId == null) return null;
    final server = Uri.encodeComponent((await getBaseUrl()) ?? '');
    return 'showtime_reminder:$server:$userId:';
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userEmailKey);
    await _storage.delete(key: _userRoleKey);
  }
}

