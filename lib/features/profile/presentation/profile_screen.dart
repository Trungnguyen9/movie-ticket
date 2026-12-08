import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_badge.dart';
import '../../../core/widgets/cinema_bottom_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/cinema_dialog.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await CinemaConfirmDialog.show(
      context,
      title: 'Đăng xuất tài khoản',
      message: 'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không?',
      confirmText: 'ĐĂNG XUẤT',
      cancelText: 'HỦY',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authStateProvider.notifier).logout();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }

  void _showChangeServerDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: ApiConstants.baseUrl);

    showDialog(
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
              'Máy ảo: http://10.0.2.2:8080\nWindows/Local: http://127.0.0.1:8080\nMáy thật: http://IP_LAN:8080',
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
            onPressed: () {
              final newUrl = controller.text.trim();
              if (newUrl.isNotEmpty) {
                ref.read(dioClientProvider).updateBaseUrl(newUrl);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã cập nhật Base URL: $newUrl')),
                );
              }
            },
            child: const Text('LƯU'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userInfoProvider);

    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: CinemaAppBar(
        title: 'Tài Khoản',
        showBack: false,
        actions: [
          IconButton(
            tooltip: 'Cấu hình server',
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => _showChangeServerDialog(context, ref),
          ),
        ],
      ),
      bottomNavigationBar: CinemaBottomBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) context.go('/home');
          if (index == 1) context.go('/tickets');
        },
      ),
      body: userAsync.when(
        loading: () => const CinemaLoadingView(message: 'Đang tải thông tin cá nhân...'),
        error: (err, _) => CinemaErrorView(
          failure: ApiFailure.from(err, fallback: 'Không thể tải thông tin cá nhân.'),
          onRetry: () => ref.refresh(userInfoProvider),
        ),
        data: (user) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Column(
              children: [
                // Navy Dark User Hero Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CinemaColors.navyDark,
                    borderRadius: CinemaRadius.lgAll,
                    boxShadow: [
                      BoxShadow(
                        color: CinemaColors.navyDark.withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CinemaColors.navyMid,
                          border: Border.all(color: CinemaColors.primary, width: 2.2),
                        ),
                        child: Center(
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: CinemaTypography.condensed(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CinemaTypography.condensed(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CinemaTypography.condensed(
                                color: CinemaColors.navyPale,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CinemaBadge(
                              label: user.isAdmin ? 'ADMINISTRATOR' : 'VIP MEMBER',
                              icon: Icons.star_rounded,
                              variant: CinemaBadgeVariant.warning,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Account Details List
                Container(
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: CinemaRadius.lgAll,
                    border: Border.all(color: CinemaColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        icon: Icons.phone_outlined,
                        title: 'Số điện thoại',
                        subtitle: user.phone ?? 'Chưa cập nhật',
                      ),
                      const Divider(),
                      _buildSettingsTile(
                        icon: Icons.badge_outlined,
                        title: 'Vai trò tài khoản',
                        subtitle: user.role,
                      ),
                      const Divider(),
                      _buildSettingsTile(
                        icon: Icons.lock_reset_outlined,
                        title: 'Đổi mật khẩu',
                        subtitle: 'Cập nhật mật khẩu bảo mật',
                        showChevron: true,
                        onTap: () => context.push('/reset-password'),
                      ),
                      const Divider(),
                      _buildSettingsTile(
                        icon: Icons.description_outlined,
                        title: 'Điều khoản sử dụng',
                        subtitle: 'Quy định đặt vé rạp chiếu',
                        showChevron: true,
                        onTap: () => context.push('/conditions'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Logout Button
                CinemaButton(
                  text: 'ĐĂNG XUẤT',
                  icon: Icons.logout,
                  variant: CinemaButtonVariant.outlined,
                  onPressed: () => _onLogout(context, ref),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showChevron = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: CinemaColors.navyFaint,
          borderRadius: CinemaRadius.smAll,
        ),
        child: Icon(icon, color: CinemaColors.navyDark, size: 20),
      ),
      title: Text(
        title,
        style: CinemaTypography.condensed(
          color: CinemaColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: CinemaTypography.condensed(
          color: CinemaColors.textMuted,
          fontSize: 12,
        ),
      ),
      trailing: showChevron
          ? const Icon(Icons.chevron_right, color: CinemaColors.navyLight, size: 20)
          : null,
      onTap: onTap,
    );
  }
}
