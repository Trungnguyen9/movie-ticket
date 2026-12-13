import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class CinemaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBackClick;
  final List<Widget>? actions;

  const CinemaAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBackClick,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: CinemaColors.background,
      foregroundColor: CinemaColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              color: CinemaColors.textPrimary,
              tooltip: 'Quay lại',
              onPressed: onBackClick ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: CinemaTypography.condensed(
          color: CinemaColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
