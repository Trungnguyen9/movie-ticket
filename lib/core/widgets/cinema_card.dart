import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../data/models/movie_model.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

class CinemaMovieCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;

  const CinemaMovieCard({
    super.key,
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CinemaColors.surface,
      borderRadius: CinemaRadius.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: CinemaRadius.lgAll,
            border: Border.all(color: CinemaColors.border),
            boxShadow: [
              BoxShadow(
                color: CinemaColors.navyDark.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Movie Poster
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: movie.poster,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: CinemaColors.navyFaint,
                        child: const Center(
                          child: Icon(
                            Icons.movie_outlined,
                            color: CinemaColors.navyLight,
                            size: 32,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: CinemaColors.navyFaint,
                        child: const Icon(
                          Icons.movie_outlined,
                          color: CinemaColors.navyLight,
                          size: 36,
                        ),
                      ),
                    ),

                    // Rating Badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: CinemaColors.navyDark.withValues(alpha: 0.88),
                          borderRadius: CinemaRadius.smAll,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: CinemaColors.warning,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              (movie.avg > 0 ? movie.avg : 8.5).toStringAsFixed(1),
                              style: CinemaTypography.condensed(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Duration Pill
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: CinemaColors.navyDark.withValues(alpha: 0.82),
                          borderRadius: CinemaRadius.xs == 4
                              ? BorderRadius.circular(6)
                              : CinemaRadius.smAll,
                        ),
                        child: Text(
                          '${movie.duration} phút',
                          style: CinemaTypography.condensed(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Movie Info
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (movie.category != null) ...[
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: CinemaColors.primaryPale,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                movie.category!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CinemaTypography.condensed(
                                  color: CinemaColors.primaryLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ] else
                          Text(
                            'Đang chiếu',
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textMuted,
                              fontSize: 11,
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
      ),
    );
  }
}
