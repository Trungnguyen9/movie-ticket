import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

class CinemaBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CinemaBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        border: const Border(
          top: BorderSide(
            color: CinemaColors.border,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(index: 0, icon: Icons.movie_outlined, activeIcon: Icons.movie_rounded, label: 'Trang chủ'),
              _buildNavItem(index: 1, icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number_rounded, label: 'Vé của tôi'),
              _buildNavItem(index: 2, icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Cá nhân'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required int index, required IconData icon, required IconData activeIcon, required String label}) {
    final isSelected = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: CinemaRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected ? CinemaColors.primaryPale : Colors.transparent,
                  borderRadius: CinemaRadius.pillAll,
                ),
                child: Icon(isSelected ? activeIcon : icon, color: isSelected ? CinemaColors.primary : CinemaColors.textSecondary, size: 23),
              ),
              const SizedBox(height: 3),
              Text(label, style: CinemaTypography.condensed(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400, color: isSelected ? CinemaColors.primary : CinemaColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
