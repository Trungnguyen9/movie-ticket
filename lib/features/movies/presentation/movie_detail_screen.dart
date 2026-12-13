import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/models/ticket_model.dart';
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
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở liên kết trailer')),
      );
    }
  }

  void _showRatingDialog(BuildContext context, WidgetRef ref) {
    final pageContext = context;
    double selectedScore = 9.0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: CinemaColors.surface,
          shape: RoundedRectangleBorder(borderRadius: CinemaRadius.lgAll),
          title: Text(
            'Đánh giá phim',
            style: CinemaTypography.condensed(
              color: CinemaColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Điểm đánh giá:',
                    style: CinemaTypography.condensed(
                      color: CinemaColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: CinemaColors.warning, size: 22),
                      const SizedBox(width: 4),
                      Text(
                        selectedScore.toStringAsFixed(1),
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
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
                inactiveColor: CinemaColors.navyPale,
                onChanged: (val) => setState(() => selectedScore = val),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: CinemaTypography.condensed(
                  color: CinemaColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Nhận xét của bạn về bộ phim...',
                  hintStyle: CinemaTypography.condensed(
                    color: CinemaColors.textMuted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: CinemaColors.navyFaint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'HỦY',
                style: CinemaTypography.condensed(
                  color: CinemaColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final comment = commentController.text.trim();
                Navigator.of(ctx).pop();
                final success = await ref
                    .read(movieDetailProvider(movieId).notifier)
                    .submitRating(selectedScore, comment);
                if (pageContext.mounted) {
                  ScaffoldMessenger.of(pageContext).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'Đã gửi đánh giá thành công!'
                          : 'Không thể gửi đánh giá. Vui lòng thử lại.'),
                      backgroundColor: success ? CinemaColors.success : CinemaColors.error,
                    ),
                  );
                }
              },
              child: const Text('GỬI'),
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
          failure: state.error!,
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
              // Navy Dark Hero Header with Backdrop + Poster
              SliverToBoxAdapter(
                child: Container(
                  color: CinemaColors.navyDark,
                  child: Stack(
                    children: [
                      // Backdrop Image
                      Positioned.fill(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: movie.poster,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(color: CinemaColors.navyMid),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    CinemaColors.navyDark,
                                    CinemaColors.navyDark.withValues(alpha: 0.65),
                                    CinemaColors.navyDark.withValues(alpha: 0.25),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.sizeOf(context).width * 10 / 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: CinemaColors.navyDark.withValues(alpha: 0.72),
                                      radius: 24,
                                      child: IconButton(
                                        icon: const Icon(Icons.arrow_back_ios_new,
                                            color: Colors.white, size: 18),
                                        tooltip: 'Quay lại',
                                        onPressed: () => Navigator.of(context).maybePop(),
                                      ),
                                    ),
                                    CircleAvatar(
                                      backgroundColor: CinemaColors.navyDark.withValues(alpha: 0.72),
                                      radius: 24,
                                      child: IconButton(
                                        icon: const Icon(Icons.rate_review_outlined,
                                            color: Colors.white, size: 20),
                                        tooltip: 'Đánh giá phim',
                                        onPressed: state.isSubmittingRating
                                            ? null
                                            : () => _showRatingDialog(context, ref),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 108,
                                      height: 156,
                                      decoration: BoxDecoration(
                                        borderRadius: CinemaRadius.mdAll,
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.45),
                                            blurRadius: 14,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: CachedNetworkImage(
                                        imageUrl: movie.poster,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Container(
                                          color: CinemaColors.navyMid,
                                          child: const Icon(Icons.movie, color: Colors.white54),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (movie.category != null) ...[
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: CinemaColors.primary,
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                movie.category!.name.toUpperCase(),
                                                style: CinemaTypography.condensed(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                          Text(
                                            movie.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: CinemaTypography.condensed(
                                              color: Colors.white,
                                              fontSize: 21,
                                              fontWeight: FontWeight.w700,
                                              height: 1.15,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(Icons.star_rounded,
                                                  color: CinemaColors.warning, size: 17),
                                              const SizedBox(width: 4),
                                              Text(
                                                (movie.avg > 0 ? movie.avg : 8.5).toStringAsFixed(1),
                                                style: CinemaTypography.condensed(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              const Icon(Icons.schedule,
                                                  color: CinemaColors.navyPale, size: 15),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${movie.duration} phút',
                                                style: CinemaTypography.condensed(
                                                  color: CinemaColors.navyPale,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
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
                    ],
                  ),
                ),
              ),

              // Action Buttons: Trailer & Rate
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: CinemaButton(
                          text: 'XEM TRAILER',
                          icon: Icons.play_circle_outline,
                          variant: CinemaButtonVariant.outlined,
                          onPressed: () => _launchTrailer(context, movie.trailer),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CinemaButton(
                          text: 'ĐÁNH GIÁ',
                          icon: Icons.star_outline_rounded,
                          variant: CinemaButtonVariant.secondary,
                          onPressed: state.isSubmittingRating
                              ? null
                              : () => _showRatingDialog(context, ref),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Overview Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: CinemaSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: CinemaColors.surface,
                      borderRadius: CinemaRadius.lgAll,
                      border: Border.all(color: CinemaColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nội dung phim',
                          style: CinemaTypography.condensed(
                            color: CinemaColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.des.isNotEmpty
                              ? movie.des
                              : 'Đang cập nhật nội dung cho bộ phim này...',
                          style: CinemaTypography.condensed(
                            color: CinemaColors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        if (movie.director.isNotEmpty ||
                            movie.cast.isNotEmpty ||
                            movie.startDate.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(),
                          ),
                          if (movie.director.isNotEmpty)
                            _buildMetaRow('Đạo diễn', movie.director),
                          if (movie.cast.isNotEmpty)
                            _buildMetaRow('Diễn viên', movie.cast),
                          if (movie.startDate.isNotEmpty)
                            _buildMetaRow('Khởi chiếu', movie.startDate),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Showtime Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lịch chiếu & Suất chiếu',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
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
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Đánh giá từ khán giả (${state.ratings.length})',
                              style: CinemaTypography.condensed(
                                color: CinemaColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextButton(
                              onPressed: state.isSubmittingRating
                                  ? null
                                  : () => _showRatingDialog(context, ref),
                              child: Text(
                                'Viết đánh giá',
                                style: CinemaTypography.condensed(
                                  color: CinemaColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...state.ratings.map((r) => _buildReviewItem(r)),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                const SliverToBoxAdapter(
                  child: SizedBox(height: 110),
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: CinemaColors.surface,
                border: const Border(top: BorderSide(color: CinemaColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: CinemaColors.navyDark.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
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
                                : 'Chưa chọn suất chiếu',
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.selectedShowtime?.auditorium?.name ??
                                'Chọn ngày và giờ chiếu phía trên',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    CinemaButton(
                      text: 'ĐẶT VÉ NGAY',
                      isFullWidth: false,
                      onPressed: state.selectedShowtime != null
                          ? () => context.push('/seat-selection/${state.selectedShowtime!.id}')
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: CinemaTypography.condensed(
                color: CinemaColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: CinemaTypography.condensed(
                color: CinemaColors.textPrimary,
                fontSize: 13,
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
          child: CircularProgressIndicator(color: CinemaColors.primary, strokeWidth: 2.5),
        ),
      );
    }

    if (state.error != null) {
      return CinemaErrorView(
        failure: state.error!,
        onRetry: () => ref
            .read(movieDetailProvider(movieId).notifier)
            .loadShowtimes(state.selectedDate),
      );
    }

    if (state.showtimes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: CinemaRadius.mdAll,
          border: Border.all(color: CinemaColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy_outlined, color: CinemaColors.navyLight, size: 20),
            const SizedBox(width: 10),
            Text(
              'Không có suất chiếu nào trong ngày đã chọn.',
              style: CinemaTypography.condensed(
                color: CinemaColors.textMuted,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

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
            borderRadius: CinemaRadius.mdAll,
            border: Border.all(color: CinemaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.meeting_room_outlined,
                      color: CinemaColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    entry.key,
                    style: CinemaTypography.condensed(
                      color: CinemaColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: CinemaColors.navyFaint,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '2D Digital',
                      style: CinemaTypography.condensed(
                        color: CinemaColors.navyMid,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? CinemaColors.primary : CinemaColors.surfaceElevated,
                        borderRadius: CinemaRadius.smAll,
                        border: Border.all(
                          color: isSelected ? CinemaColors.primary : CinemaColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        st.formattedStartTime,
                        style: CinemaTypography.condensed(
                          color: isSelected ? Colors.white : CinemaColors.textPrimary,
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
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

  Widget _buildReviewItem(RatingModel rating) {
    final name = rating.userName.trim();
    final displayName = name.isEmpty ? 'Khách xem phim' : name;
    final comment = rating.comment.trim();
    final date = DateTime.tryParse(rating.createdAt ?? '')?.toLocal();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: CinemaRadius.lgAll,
        border: Border.all(color: CinemaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: CinemaColors.primaryPale,
                  child: Text(
                    displayName.characters.first.toUpperCase(),
                    style: CinemaTypography.condensed(
                      color: CinemaColors.primaryLight,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    if (date != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        Formatters.formatDate(date),
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: CinemaColors.warningPale,
                  borderRadius: CinemaRadius.pillAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: CinemaColors.warning, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${rating.score.toStringAsFixed(1)}/10',
                      style: CinemaTypography.condensed(
                        color: CinemaColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              comment,
              style: CinemaTypography.condensed(
                color: CinemaColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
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
      height: 72,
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
              width: 60,
              decoration: BoxDecoration(
                color: isSelected ? CinemaColors.primary : CinemaColors.surface,
                borderRadius: CinemaRadius.mdAll,
                border: Border.all(
                  color: isSelected ? CinemaColors.primary : CinemaColors.border,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Formatters.formatShortDayOfWeek(date),
                    style: CinemaTypography.condensed(
                      color: isSelected ? Colors.white.withValues(alpha: 0.9) : CinemaColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: CinemaTypography.condensed(
                      color: isSelected ? Colors.white : CinemaColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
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
