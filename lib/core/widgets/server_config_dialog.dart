import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../constants/api_constants.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

Future<void> showServerConfigDialog(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController(text: ApiConstants.baseUrl);

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: CinemaColors.surface,
      shape: RoundedRectangleBorder(borderRadius: CinemaRadius.lgAll),
      title: Text(
        'Cấu hình Backend URL',
        style: CinemaTypography.condensed(
          color: CinemaColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Android Emulator: http://10.0.2.2:8080\niOS Simulator / Local: http://127.0.0.1:8080\nThiết bị thật: http://<IP_LAN>:8080',
            style: CinemaTypography.condensed(
              color: CinemaColors.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            style: CinemaTypography.condensed(
              color: CinemaColors.textPrimary,
              fontSize: 14,
            ),
            decoration: const InputDecoration(
              hintText: 'http://10.0.2.2:8080',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            'HỦY',
            style: CinemaTypography.condensed(
              color: CinemaColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            final newUrl = controller.text.trim();
            if (newUrl.isNotEmpty) {
              await ref.read(dioClientProvider).updateBaseUrl(newUrl);
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã lưu Base URL: $newUrl')),
                );
              }
            }
          },
          child: const Text('LƯU'),
        ),
      ],
    ),
  );
}

