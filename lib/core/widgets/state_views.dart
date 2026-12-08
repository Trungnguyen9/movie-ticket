import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../network/api_failure.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'cinema_button.dart';

class CinemaLoadingView extends StatelessWidget {
  final String message;

  const CinemaLoadingView({
    super.key,
    this.message = 'Đang tải dữ liệu...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(CinemaColors.primary),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              style: CinemaTypography.condensed(
                color: CinemaColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated skeleton placeholder box for loading states.
class CinemaSkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const CinemaSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  State<CinemaSkeletonBox> createState() => _CinemaSkeletonBoxState();
}

class _CinemaSkeletonBoxState extends State<CinemaSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          CinemaColors.navyPale.withValues(alpha: 0.45),
          CinemaColors.navyPale.withValues(alpha: 0.85),
          _controller.value,
        );
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: widget.borderRadius ?? CinemaRadius.mdAll,
          ),
        );
      },
    );
  }
}

class CinemaMovieGridSkeleton extends StatelessWidget {
  const CinemaMovieGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 14,
        mainAxisSpacing: 16,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: CinemaRadius.lgAll,
          border: Border.all(color: CinemaColors.border),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CinemaSkeletonBox(
                width: double.infinity,
                height: double.infinity,
                borderRadius: CinemaRadius.mdAll,
              ),
            ),
            const SizedBox(height: 10),
            const CinemaSkeletonBox(width: 110, height: 14),
            const SizedBox(height: 6),
            const CinemaSkeletonBox(width: 70, height: 11),
          ],
        ),
      ),
    );
  }
}

class CinemaListSkeleton extends StatelessWidget {
  final int itemCount;
  const CinemaListSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: CinemaRadius.lgAll,
          border: Border.all(color: CinemaColors.border),
        ),
        child: const Row(
          children: [
            CinemaSkeletonBox(width: 72, height: 72),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CinemaSkeletonBox(width: 160, height: 16),
                  SizedBox(height: 8),
                  CinemaSkeletonBox(width: 110, height: 12),
                  SizedBox(height: 8),
                  CinemaSkeletonBox(width: 90, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CinemaEmptyView extends StatelessWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionText;

  const CinemaEmptyView({
    super.key,
    this.message = 'Không có dữ liệu',
    this.icon = Icons.inbox_outlined,
    this.onAction,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: CinemaColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: CinemaColors.navyLight),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: CinemaTypography.condensed(
                color: CinemaColors.textSecondary,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            if (onAction != null && actionText != null) ...[
              const SizedBox(height: 20),
              CinemaButton(
                text: actionText!,
                isFullWidth: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CinemaErrorView extends ConsumerWidget {
  final ApiFailure failure;
  final VoidCallback onRetry;

  const CinemaErrorView({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: CinemaColors.errorPale,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 44,
                color: CinemaColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: CinemaTypography.condensed(
                color: CinemaColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            CinemaButton(
              text: failure.requiresLogin ? 'Đăng nhập' : 'Thử lại',
              icon: failure.requiresLogin ? Icons.login : Icons.refresh,
              isFullWidth: false,
              onPressed: failure.requiresLogin
                  ? () async {
                      await ref.read(authStateProvider.notifier).logout();
                      if (context.mounted) context.go('/login');
                    }
                  : onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
