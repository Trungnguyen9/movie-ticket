import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/cinema_dialog.dart';
import '../../../../core/widgets/server_config_dialog.dart';
import '../../../auth/providers/auth_provider.dart';

class AdminScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBack;

  const AdminScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showBack = false,
  });

  Future<void> _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await CinemaConfirmDialog.show(
      context,
      title: 'Đăng xuất Admin',
      message: 'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản quản trị?',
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: AppBar(
        backgroundColor: CinemaColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                tooltip: 'Quay lại',
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: CinemaTypography.condensed(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          ...?actions,
          IconButton(
            tooltip: 'Cấu hình server',
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => showServerConfigDialog(context, ref),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout, color: CinemaColors.primaryLight),
            onPressed: () => _onLogout(context, ref),
          ),
        ],
      ),
      drawer: showBack
          ? null
          : Drawer(
              backgroundColor: CinemaColors.surface,
              surfaceTintColor: Colors.transparent,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      color: CinemaColors.surfaceElevated,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: CinemaColors.secondary,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'CINEMA ADMIN',
                            style: CinemaTypography.condensed(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            'Quản trị hệ thống rạp chiếu phim',
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.bar_chart_rounded,
                          color: CinemaColors.secondary),
                      title: Text(
                        'Doanh thu (Trang chủ)',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/admin');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.movie_creation_outlined,
                          color: CinemaColors.primaryLight),
                      title: Text(
                        'Quản lý phim',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/admin/movies');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.calendar_month_outlined,
                          color: CinemaColors.info),
                      title: Text(
                        'Quản lý suất chiếu',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/admin/schedule');
                      },
                    ),
                    const Divider(color: CinemaColors.border),
                    ListTile(
                      leading: const Icon(Icons.logout,
                          color: CinemaColors.error),
                      title: Text(
                        'Đăng xuất',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.error,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _onLogout(context, ref);
                      },
                    ),
                  ],
                ),
              ),
            ),
      body: body,
    );
  }
}

