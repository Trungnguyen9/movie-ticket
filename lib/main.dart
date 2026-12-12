import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/constants/api_constants.dart';
import 'core/storage/secure_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore persisted Backend Base URL if previously configured
  final storage = SecureStorageService();
  final savedUrl = await storage.getBaseUrl();
  if (savedUrl != null && savedUrl.trim().isNotEmpty) {
    ApiConstants.baseUrl = savedUrl.trim();
  }

  // Dark navigation bar & status bar overlay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF121212),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: MovieTicketApp(),
    ),
  );
}
