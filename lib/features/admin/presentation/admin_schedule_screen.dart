import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/cinema_button.dart';
import '../../../../core/widgets/cinema_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminScheduleScreen extends ConsumerStatefulWidget {
  const AdminScheduleScreen({super.key});

  @override
  ConsumerState<AdminScheduleScreen> createState() =>
      _AdminScheduleScreenState();
}

class _AdminScheduleScreenState extends ConsumerState<AdminScheduleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();

  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _dailyStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _dailyEnd = const TimeOfDay(hour: 22, minute: 0);
  bool _submitting = false;
  String? _note;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _scheduleAll() async {
    setState(() {
      _submitting = true;
      _note = null;
    });
    try {
      await ref.read(adminRepositoryProvider).scheduleShowtimes(
            fromDate: _fmtDate(_fromDate),
            toDate: _fmtDate(_toDate),
            dailyStart: _fmtTime(_dailyStart),
            dailyEnd: _fmtTime(_dailyEnd),
          );
      if (mounted) {
        setState(() {
          _submitting = false;
          _note = 'Lên lịch thành công, vui lòng kiểm tra lại!';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lập lịch thành công'),
            backgroundColor: CinemaColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _note =
              'Lên lịch thất bại: ${e.toString().replaceAll('Exception: ', '')}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieState = ref.watch(adminMovieProvider);

    return AdminScaffold(
      title: 'Quản Lý Suất Chiếu',
      body: Column(
        children: [
          Container(
            color: CinemaColors.surface,
            child: TabBar(
              controller: _tabController,
              indicatorColor: CinemaColors.primary,
              labelColor: CinemaColors.primaryLight,
              unselectedLabelColor: CinemaColors.textMuted,
              tabs: const [
                Tab(text: 'Lập lịch'),
                Tab(text: 'Theo dõi ghế'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Tạo lịch chiếu',
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(label: 'Từ ngày:', value: _fmtDate(_fromDate)),
                    _InfoRow(label: 'Đến ngày:', value: _fmtDate(_toDate)),
                    const SizedBox(height: 8),
                    CinemaButton(
                      text: 'CHỌN NGÀY',
                      variant: CinemaButtonVariant.secondary,
                      onPressed: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 90)),
                          initialDateRange:
                              DateTimeRange(start: _fromDate, end: _toDate),
                        );
                        if (range != null) {
                          setState(() {
                            _fromDate = range.start;
                            _toDate = range.end;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                        label: 'Giờ bắt đầu mỗi ngày:',
                        value: _fmtTime(_dailyStart)),
                    const SizedBox(height: 6),
                    CinemaButton(
                      text: 'CHỌN GIỜ BẮT ĐẦU',
                      variant: CinemaButtonVariant.secondary,
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _dailyStart,
                        );
                        if (t != null) setState(() => _dailyStart = t);
                      },
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                        label: 'Giờ kết thúc mỗi ngày:',
                        value: _fmtTime(_dailyEnd)),
                    const SizedBox(height: 6),
                    CinemaButton(
                      text: 'CHỌN GIỜ KẾT THÚC',
                      variant: CinemaButtonVariant.secondary,
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _dailyEnd,
                        );
                        if (t != null) setState(() => _dailyEnd = t);
                      },
                    ),
                    const SizedBox(height: 20),
                    CinemaButton(
                      text: 'LẬP LỊCH',
                      isLoading: _submitting,
                      onPressed: _scheduleAll,
                    ),
                    if (_note != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _note!,
                        textAlign: TextAlign.center,
                        style: CinemaTypography.condensed(
                          color: _note!.contains('thất bại')
                              ? CinemaColors.error
                              : CinemaColors.success,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                Column(
                  children: [
                    if (movieState.categories.isNotEmpty)
                      SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          children: [
                            ChoiceChip(
                              label: const Text('Tất cả'),
                              selected: movieState.selectedCategoryId == null,
                              onSelected: (_) => ref
                                  .read(adminMovieProvider.notifier)
                                  .filterByCategory(null),
                            ),
                            const SizedBox(width: 8),
                            ...movieState.categories.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(c.name),
                                  selected:
                                      movieState.selectedCategoryId == c.id,
                                  onSelected: (_) => ref
                                      .read(adminMovieProvider.notifier)
                                      .filterByCategory(c.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: CinemaTextField(
                        controller: _searchCtrl,
                        label: 'Tìm kiếm phim',
                        prefixIcon: Icons.search,
                        onChanged: (q) =>
                            ref.read(adminMovieProvider.notifier).search(q),
                      ),
                    ),
                    Expanded(
                      child: movieState.isLoading && movieState.movies.isEmpty
                          ? const CinemaLoadingView(
                              message: 'Đang tải danh sách phim...')
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: movieState.movies.length,
                              itemBuilder: (ctx, idx) {
                                final movie = movieState.movies[idx];
                                return Card(
                                  color: CinemaColors.surface,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: CinemaRadius.mdAll,
                                    side: const BorderSide(
                                        color: CinemaColors.border),
                                  ),
                                  child: ListTile(
                                    onTap: () {
                                      if (movie.id != null) {
                                        context.push(
                                            '/admin/showtime-detail/${movie.id}');
                                      }
                                    },
                                    leading: ClipRRect(
                                      borderRadius: CinemaRadius.smAll,
                                      child: CachedNetworkImage(
                                        imageUrl: movie.poster,
                                        width: 48,
                                        height: 68,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) =>
                                            const Icon(Icons.movie,
                                                color: CinemaColors.textMuted),
                                      ),
                                    ),
                                    title: Text(
                                      movie.title,
                                      style: CinemaTypography.condensed(
                                        color: CinemaColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Xem suất chiếu & trạng thái ghế',
                                      style: CinemaTypography.condensed(
                                        color: CinemaColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                      color: CinemaColors.textMuted,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: CinemaTypography.condensed(
              color: CinemaColors.textSecondary,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: CinemaTypography.condensed(
              color: CinemaColors.secondary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

