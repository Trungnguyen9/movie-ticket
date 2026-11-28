import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/showtime_model.dart';
import '../providers/movie_detail_provider.dart';

class MovieDetailScreen extends ConsumerWidget {
  final int movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  void _launchTrailer(BuildContext context, String trailerUrl) async {
    if (trailerUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có liên kết trailer cho phim này')),
      );
      return;
    }
    final uri = Uri.tryParse(trailerUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở liên kết trailer')),
      );
    }
  }

  void _showRatingDialog(BuildContext context, WidgetRef ref) {
    double selectedScore = 9.0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: CinemaColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Đánh giá phim', style: TextStyle(color: Colors.white, fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Điểm đánh giá:', style: TextStyle(color: CinemaColors.textSecondary)),
                  Row(
                    children: [
                      const Icon(Icons.star, color: CinemaColors.secondary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        selectedScore.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
              Slider(
                value: selectedScore,
                min: 1.0,
                max: 10.0,
                divisions: 9,
                activeColor: CinemaColors.primary,
                inactiveColor: CinemaColors.border,
                onChanged: (val) => setState(() => selectedScore = val),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Nhận xét của bạn về bộ phim...',
                  hintStyle: const TextStyle(color: CinemaColors.textMuted, fontSize: 13),
                  filled: true,
                  fillColor: CinemaColors.surfaceElevated,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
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
              onPressed: () async {
                final comment = commentController.text.trim();
                Navigator.of(ctx).pop();
                final success = await ref
                    .read(movieDetailProvider(movieId).notifier)
                    .submitRating(selectedScore, comment);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã gửi đánh giá thành công!'), backgroundColor: CinemaColors.success),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: CinemaColors.primary),
              child: const Text('GỬI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(movieDetailProvider(movieId));

    if (state.isLoading && state.movie == null) {
      return const Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: CinemaAppBar(title: 'Chi Tiết Phim'),
        body: CinemaLoadingView(message: 'Đang tải thông tin phim...'),
      );
    }

    if (state.error != null && state.movie == null) {
      return Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: const CinemaAppBar(title: 'Chi Tiết Phim'),
        body: CinemaErrorView(
          message: state.error!,
          onRetry: () => ref.read(movieDetailProvider(movieId).notifier).loadDetails(),
        ),
      );
    }

    final movie = state.movie!;

    return Scaffold(
      backgroundColor: CinemaColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero Header with Poster & Backdrop
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    // Backdrop Image
                    AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: movie.poster,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  CinemaColors.background,
                                  CinemaColors.background.withOpacity(0.5),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Top App Bar Icons
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                                onPressed: () => Navigator.of(context).maybePop(),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Movie Info on top of Backdrop
                    Positioned(
                      bottom: 0,
                      left: 20,
                      right: 20,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Poster Card
                          Container(
                            width: 110,
                            height: 160,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: CinemaColors.border, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.6),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CachedNetworkImage(
                              imageUrl: movie.poster,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Title & Meta
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: CinemaColors.secondary, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      (movie.avg > 0 ? movie.avg : 8.5).toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.schedule, color: CinemaColors.textMuted, size: 15),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${movie.duration} phút',
                                      style: const TextStyle(
                                        color: CinemaColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (movie.category != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: CinemaColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      movie.category!.name,
                                      style: const TextStyle(color: CinemaColors.secondary, fontSize: 11, fontWeight: FontWeight.bold),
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

              // Action Buttons: Trailer
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: CinemaOutlinedButton(
                          text: 'Xem Trailer',
                          icon: Icons.play_circle_outline,
                          borderColor: CinemaColors.primary,
                          textColor: CinemaColors.primary,
                          onPressed: () => _launchTrailer(context, movie.trailer),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: CinemaColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: CinemaColors.border),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.rate_review_outlined, color: CinemaColors.secondary),
                          onPressed: () => _showRatingDialog(context, ref),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Overview Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nội dung phim',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.des.isNotEmpty ? movie.des : 'Đang cập nhật nội dung cho bộ phim này...',
                        style: const TextStyle(
                          color: CinemaColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Director & Cast
                      if (movie.director.isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Đạo diễn: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                            Expanded(child: Text(movie.director, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13))),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      if (movie.cast.isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Diễn viên: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                            Expanded(child: Text(movie.cast, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13))),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      if (movie.startDate.isNotEmpty) ...[
                        Row(
                          children: [
                            const Text('Khởi chiếu: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                            Text(movie.startDate, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Showtime Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lịch chiếu & Suất chiếu',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      // 7-day horizontal date selector
                      SliverDateSelector(
                        availableDates: state.availableDates,
                        selectedDate: state.selectedDate,
                        onDateSelected: (date) {
                          ref.read(movieDetailProvider(movieId).notifier).loadShowtimes(date);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Showtimes Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: _buildShowtimeSection(context, ref, state),
                ),
              ),

              // Reviews Section
              if (state.ratings.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Đánh giá từ khán giả (${state.ratings.length})',
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            TextButton(
                              onPressed: () => _showRatingDialog(context, ref),
                              child: const Text('Viết đánh giá', style: TextStyle(color: CinemaColors.secondary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...state.ratings.map((r) => _buildReviewItem(r)),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ],
          ),

          // Sticky Bottom Bar: "ĐẶT VÉ NGAY"
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: CinemaColors.surface,
                border: Border(top: BorderSide(color: CinemaColors.border.withOpacity(0.8))),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, -3)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.selectedShowtime != null
                              ? 'Suất: ${state.selectedShowtime!.formattedStartTime}'
                              : 'Chưa chọn suất',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          state.selectedShowtime?.auditorium?.name ?? 'Vui lòng chọn suất chiếu',
                          style: const TextStyle(color: CinemaColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: state.selectedShowtime != null
                        ? () {
                            context.push('/seat-selection/${state.selectedShowtime!.id}');
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CinemaColors.primary,
                      disabledBackgroundColor: CinemaColors.surfaceElevated,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'ĐẶT VÉ NGAY',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShowtimeSection(BuildContext context, WidgetRef ref, MovieDetailState state) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: CinemaColors.primary, strokeWidth: 2),
        ),
      );
    }

    if (state.showtimes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CinemaColors.border),
        ),
        child: const Center(
          child: Text(
            'Không có suất chiếu nào trong ngày đã chọn.',
            style: TextStyle(color: CinemaColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    // Group showtimes by auditorium
    final grouped = <String, List<ShowtimeModel>>{};
    for (var st in state.showtimes) {
      final audName = st.auditorium?.name ?? 'Phòng chiếu chuẩn';
      grouped.putIfAbsent(audName, () => []).add(st);
    }

    return Column(
      children: grouped.entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CinemaColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CinemaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.meeting_room_outlined, color: CinemaColors.secondary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    entry.key,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: CinemaColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('2D Digital', style: TextStyle(color: CinemaColors.textMuted, fontSize: 10)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: entry.value.map((st) {
                  final isSelected = state.selectedShowtime?.id == st.id;
                  return GestureDetector(
                    onTap: () {
                      ref.read(movieDetailProvider(movieId).notifier).selectShowtime(st);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? CinemaColors.primary : CinemaColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? CinemaColors.primary : CinemaColors.border,
                        ),
                      ),
                      child: Text(
                        st.formattedStartTime,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReviewItem(dynamic r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CinemaColors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(r.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              Row(
                children: [
                  const Icon(Icons.star, color: CinemaColors.secondary, size: 14),
                  const SizedBox(width: 4),
                  Text(r.score.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(r.comment, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

class SliverDateSelector extends StatelessWidget {
  final List<DateTime> availableDates;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const SliverDateSelector({
    super.key,
    required this.availableDates,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: availableDates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final date = availableDates[index];
          final isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 58,
              decoration: BoxDecoration(
                color: isSelected ? CinemaColors.primary : CinemaColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? CinemaColors.primary : CinemaColors.border,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Formatters.formatShortDayOfWeek(date),
                    style: TextStyle(
                      color: isSelected ? Colors.white : CinemaColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
