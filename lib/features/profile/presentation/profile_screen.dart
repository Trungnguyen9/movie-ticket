import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/cinema_bottom_bar.dart';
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
        title: const Text('Cấu hình Backend URL', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Máy ảo: http://10.0.2.2:8080\nWindows/Local: http://127.0.0.1:8080\nMáy thật: http://IP_LAN:8080',
              style: TextStyle(color: CinemaColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: CinemaColors.surfaceElevated,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('HỦY', style: TextStyle(color: CinemaColors.textMuted)),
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
            style: ElevatedButton.styleFrom(backgroundColor: CinemaColors.primary),
            child: const Text('LƯU', style: TextStyle(color: Colors.white)),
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
      appBar: AppBar(
        title: const Text('Tài Khoản'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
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
          message: 'Không thể tải thông tin: $err',
          onRetry: () => ref.refresh(userInfoProvider),
        ),
        data: (user) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(
              children: [
                // User Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CinemaColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CinemaColors.surfaceElevated,
                          border: Border.all(color: CinemaColors.primary, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // User Info & Badge
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              style: const TextStyle(
                                color: CinemaColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: CinemaColors.secondary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: CinemaColors.secondary.withOpacity(0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star, color: CinemaColors.secondary, size: 13),
                                  const SizedBox(width: 4),
                                  Text(
                                    user.isAdmin ? 'ADMINISTRATOR' : 'VIP MEMBER',
                                    style: const TextStyle(
                                      color: CinemaColors.secondary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Account Details List
                Container(
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CinemaColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        icon: Icons.phone_outlined,
                        title: 'Số điện thoại',
                        subtitle: user.phone ?? 'Chưa cập nhật',
                      ),
                      const Divider(height: 1, color: CinemaColors.border),
                      _buildSettingsTile(
                        icon: Icons.badge_outlined,
                        title: 'Vai trò tài khoản',
                        subtitle: user.role,
                      ),
                      const Divider(height: 1, color: CinemaColors.border),
                      _buildSettingsTile(
                        icon: Icons.lock_reset_outlined,
                        title: 'Đổi mật khẩu',
                        subtitle: 'Cập nhật mật khẩu bảo mật',
                        showChevron: true,
                        onTap: () => context.push('/reset-password'),
                      ),
                      const Divider(height: 1, color: CinemaColors.border),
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
                const SizedBox(height: 24),

                // Logout Button
                Container(
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CinemaColors.border),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: CinemaColors.error),
                    title: const Text(
                      'Đăng xuất',
                      style: TextStyle(
                        color: CinemaColors.error,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: CinemaColors.textMuted),
                    onTap: () => _onLogout(context, ref),
                  ),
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
      leading: Icon(icon, color: CinemaColors.secondary, size: 22),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: CinemaColors.textMuted, fontSize: 12)),
      trailing: showChevron ? const Icon(Icons.chevron_right, color: CinemaColors.textMuted, size: 20) : null,
      onTap: onTap,
    );
  }
}

