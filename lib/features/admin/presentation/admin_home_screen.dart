import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../data/models/revenue_model.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenuesAsync = ref.watch(adminRevenueProvider);

    return AdminScaffold(
      title: 'Doanh Thu & Quản Trị',
      actions: [
        IconButton(
          tooltip: 'Làm mới',
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => ref.invalidate(adminRevenueProvider),
        ),
      ],
      body: revenuesAsync.when(
        loading: () =>
            const CinemaLoadingView(message: 'Đang tải thống kê doanh thu...'),
        error: (err, _) => CinemaErrorView(
          failure: ApiFailure.from(
            err,
            fallback: 'Không thể tải doanh thu.',
          ),
          onRetry: () => ref.invalidate(adminRevenueProvider),
        ),
        data: (revenues) {
          final totalRevenue =
              revenues.fold(0.0, (sum, r) => sum + r.total);

          return RefreshIndicator(
            color: CinemaColors.primary,
            onRefresh: () async => ref.invalidate(adminRevenueProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _QuickNavCard(
                        icon: Icons.movie_creation_outlined,
                        label: 'Quản lý phim',
                        color: CinemaColors.primary,
                        onTap: () => context.go('/admin/movies'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickNavCard(
                        icon: Icons.calendar_month_outlined,
                        label: 'Suất chiếu',
                        color: CinemaColors.secondary,
                        onTap: () => context.go('/admin/schedule'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: CinemaRadius.lgAll,
                    border: Border.all(color: CinemaColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TỔNG DOANH THU 7 NGÀY GẦN NHẤT',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.formatCurrency(totalRevenue),
                        style: CinemaTypography.condensed(
                          color: CinemaColors.secondary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'BIỂU ĐỒ DOANH THU THEO NGÀY',
                  style: CinemaTypography.condensed(
                    color: CinemaColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (revenues.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: CinemaColors.surface,
                      borderRadius: CinemaRadius.mdAll,
                      border: Border.all(color: CinemaColors.border),
                    ),
                    child: Text(
                      'Chưa có dữ liệu.',
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  )
                else ...[
                  _RevenueBarChart(revenues: revenues),
                  const SizedBox(height: 16),
                  ...revenues.map(
                    (rev) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: CinemaColors.surface,
                        borderRadius: CinemaRadius.mdAll,
                        border: Border.all(color: CinemaColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            rev.date,
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            Formatters.formatCurrency(rev.total),
                            style: CinemaTypography.condensed(
                              color: CinemaColors.secondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickNavCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickNavCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: CinemaRadius.mdAll,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: CinemaRadius.mdAll,
          border: Border.all(color: CinemaColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: CinemaTypography.condensed(
                color: CinemaColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final List<RevenueModel> revenues;

  const _RevenueBarChart({required this.revenues});

  @override
  Widget build(BuildContext context) {
    final maxVal = revenues.fold<double>(
      1.0,
      (prev, e) => math.max(prev, e.total),
    );

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: CinemaRadius.lgAll,
        border: Border.all(color: CinemaColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: revenues.map((r) {
          final ratio = (r.total / maxVal).clamp(0.05, 1.0);
          final shortDate =
              r.date.length >= 10 ? r.date.substring(5, 10) : r.date;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: ratio,
                        child: Container(
                          width: 22,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                CinemaColors.primary,
                                CinemaColors.secondary,
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    shortDate,
                    style: CinemaTypography.condensed(
                      color: CinemaColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

