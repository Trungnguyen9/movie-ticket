import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../data/models/showtime_model.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminShowtimeDetailScreen extends ConsumerStatefulWidget {
  final int movieId;

  const AdminShowtimeDetailScreen({super.key, required this.movieId});

  @override
  ConsumerState<AdminShowtimeDetailScreen> createState() =>
      _AdminShowtimeDetailScreenState();
}

class _AdminShowtimeDetailScreenState
    extends ConsumerState<AdminShowtimeDetailScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final dateStr = _fmtDate(_selectedDate);
    final showtimesAsync = ref.watch(
      adminShowtimesProvider((movieId: widget.movieId, date: dateStr)),
    );
    final today = DateTime.now();

    return AdminScaffold(
      title: 'Chi Tiết Suất Chiếu',
      showBack: true,
      actions: [
        IconButton(
          tooltip: 'Thêm lịch chiếu cho phim',
          icon: const Icon(Icons.add, color: Colors.white),
          onPressed: () =>
              context.push('/admin/create-showtime/${widget.movieId}'),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Chọn ngày:',
              style: CinemaTypography.condensed(
                color: CinemaColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 4,
              itemBuilder: (ctx, i) {
                final d = today.add(Duration(days: i));
                final dStr = _fmtDate(d);
                final isSelected = dStr == dateStr;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(dStr),
                    selected: isSelected,
                    selectedColor: CinemaColors.primary,
                    onSelected: (_) => setState(() => _selectedDate = d),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: showtimesAsync.when(
              loading: () =>
                  const CinemaLoadingView(message: 'Đang tải suất chiếu...'),
              error: (err, _) => CinemaErrorView(
                failure: ApiFailure.from(
                  err,
                  fallback: 'Không thể tải suất chiếu.',
                ),
                onRetry: () => ref.invalidate(
                  adminShowtimesProvider(
                      (movieId: widget.movieId, date: dateStr)),
                ),
              ),
              data: (showtimes) {
                if (showtimes.isEmpty) {
                  return const CinemaEmptyView(
                      message: 'Không có suất chiếu nào');
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: showtimes.length,
                  separatorBuilder: (_, __) => const Divider(
                    color: CinemaColors.border,
                    height: 16,
                  ),
                  itemBuilder: (ctx, idx) =>
                      _ShowtimeAdminItem(showtime: showtimes[idx]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShowtimeAdminItem extends ConsumerWidget {
  final ShowtimeModel showtime;

  const _ShowtimeAdminItem({required this.showtime});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${showtime.formattedStartTime}  |  ${showtime.formattedEndTime}',
                style: CinemaTypography.condensed(
                  color: CinemaColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (showtime.auditorium != null)
                Text(
                  showtime.auditorium!.name,
                  style: CinemaTypography.condensed(
                    color: CinemaColors.textMuted,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: CinemaColors.primary,
            shape: RoundedRectangleBorder(borderRadius: CinemaRadius.smAll),
          ),
          onPressed: () async {
            ref.invalidate(adminCountSeatProvider(showtime.id));
            final count =
                await ref.read(adminCountSeatProvider(showtime.id).future);
            if (!context.mounted) return;
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: CinemaColors.surface,
                title: const Text('Trạng thái ghế đã đặt'),
                content: Text('Số ghế đã được đặt: $count'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            );
          },
          child: const Text('Trạng thái'),
        ),
      ],
    );
  }
}

