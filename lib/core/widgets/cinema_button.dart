import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum CinemaButtonVariant {
  primary,
  secondary,
  inverted,
  outlined,
  danger,
}

class CinemaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final CinemaButtonVariant variant;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;

  const CinemaButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.variant = CinemaButtonVariant.primary,
    this.backgroundColor,
    this.textColor,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    Color bg;
    Color fg;
    BorderSide? border;

    switch (variant) {
      case CinemaButtonVariant.primary:
        bg = backgroundColor ?? CinemaColors.primary;
        fg = textColor ?? Colors.white;
        break;
      case CinemaButtonVariant.secondary:
        bg = backgroundColor ?? CinemaColors.surfaceElevated;
        fg = textColor ?? CinemaColors.textPrimary;
        border = const BorderSide(color: CinemaColors.border, width: 1.2);
        break;
      case CinemaButtonVariant.inverted:
        bg = backgroundColor ?? CinemaColors.textPrimary;
        fg = textColor ?? CinemaColors.background;
        break;
      case CinemaButtonVariant.outlined:
        bg = backgroundColor ?? Colors.transparent;
        fg = textColor ?? CinemaColors.primary;
        border = BorderSide(
          color: isDisabled ? CinemaColors.disabled : CinemaColors.primary,
          width: 1.4,
        );
        break;
      case CinemaButtonVariant.danger:
        bg = backgroundColor ?? CinemaColors.error;
        fg = textColor ?? Colors.white;
        break;
    }

    return SizedBox(
      height: height,
      width: isFullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor:
              variant == CinemaButtonVariant.outlined ? Colors.transparent : CinemaColors.disabled,
          disabledForegroundColor: CinemaColors.disabledText,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: CinemaRadius.mdAll,
            side: border ?? BorderSide.none,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    variant == CinemaButtonVariant.outlined ? CinemaColors.primary : Colors.white,
                  ),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: isDisabled ? CinemaColors.disabledText : fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaTypography.condensed(
                        color: isDisabled ? CinemaColors.disabledText : fg,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class CinemaOutlinedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color borderColor;
  final Color textColor;
  final double height;
  final bool isFullWidth;

  const CinemaOutlinedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.borderColor = CinemaColors.primary,
    this.textColor = CinemaColors.primary,
    this.height = 48,
    this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: isFullWidth ? double.infinity : null,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: CinemaRadius.mdAll,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: textColor),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CinemaTypography.condensed(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
