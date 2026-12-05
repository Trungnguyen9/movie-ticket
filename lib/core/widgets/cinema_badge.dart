import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum CinemaBadgeVariant {
  success,
  error,
  warning,
  neutral,
  primary,
}

class CinemaBadge extends StatelessWidget {
  final String label;
  final CinemaBadgeVariant variant;
  final IconData? icon;

  const CinemaBadge({
    super.key,
    required this.label,
    this.variant = CinemaBadgeVariant.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    IconData defaultIcon;

    switch (variant) {
      case CinemaBadgeVariant.success:
        bg = CinemaColors.successPale;
        fg = CinemaColors.success;
        border = CinemaColors.success.withValues(alpha: 0.35);
        defaultIcon = Icons.check_circle_outline;
        break;
      case CinemaBadgeVariant.error:
        bg = CinemaColors.errorPale;
        fg = CinemaColors.error;
        border = CinemaColors.error.withValues(alpha: 0.35);
        defaultIcon = Icons.cancel_outlined;
        break;
      case CinemaBadgeVariant.warning:
        bg = CinemaColors.warningPale;
        fg = CinemaColors.secondaryDark;
        border = CinemaColors.warning.withValues(alpha: 0.45);
        defaultIcon = Icons.schedule;
        break;
      case CinemaBadgeVariant.primary:
        bg = CinemaColors.primaryPale;
        fg = CinemaColors.primary;
        border = CinemaColors.primary.withValues(alpha: 0.3);
        defaultIcon = Icons.local_activity_outlined;
        break;
      case CinemaBadgeVariant.neutral:
        bg = CinemaColors.navyFaint;
        fg = CinemaColors.navyMid;
        border = CinemaColors.navyPale;
        defaultIcon = Icons.info_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: CinemaRadius.pillAll,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? defaultIcon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: CinemaTypography.condensed(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

