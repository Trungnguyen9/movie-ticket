import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/network/api_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_badge.dart';
import '../../../core/widgets/cinema_bottom_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/ticket_model.dart';
import '../providers/ticket_provider.dart';

class TicketHistoryScreen extends ConsumerWidget {
  const TicketHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(userTicketsProvider);

    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: const CinemaAppBar(
        title: 'Vé Của Tôi',
        showBack: false,
      ),
      bottomNavigationBar: CinemaBottomBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) context.go('/home');
          if (index == 2) context.go('/profile');
        },
      ),
      body: ticketsAsync.when(
        loading: () => const CinemaListSkeleton(itemCount: 4),
        error: (err, _) => CinemaErrorView(
          failure: ApiFailure.from(err, fallback: 'Không thể tải lịch sử vé.'),
          onRetry: () => ref.refresh(userTicketsProvider),
        ),
        data: (tickets) {
          if (tickets.isEmpty) {
            return CinemaEmptyView(
              message:
                  'Bạn chưa có vé xem phim nào.\nHãy đặt vé để thưởng thức các siêu phẩm rạp chiếu!',
              icon: Icons.confirmation_number_outlined,
              actionText: 'KHÁM PHÁ PHIM NGAY',
              onAction: () => context.go('/home'),
            );
          }

          return RefreshIndicator(
            color: CinemaColors.primary,
            backgroundColor: CinemaColors.surface,
            onRefresh: () async => ref.refresh(userTicketsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: tickets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                return _buildTicketCard(context, ticket);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, TicketModel ticket) {
    return Material(
      color: CinemaColors.surface,
      borderRadius: CinemaRadius.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/ticket/${ticket.id}', extra: ticket),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: CinemaRadius.lgAll,
            border: Border.all(color: CinemaColors.border),
            boxShadow: [
              BoxShadow(
                color: CinemaColors.navyDark.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // QR Thumbnail
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: CinemaColors.navyFaint,
                  borderRadius: CinemaRadius.mdAll,
                  border: Border.all(color: CinemaColors.border),
                ),
                padding: const EdgeInsets.all(6),
                child: CachedNetworkImage(
                  imageUrl: ticket.qrCodeUrl,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) =>
                      const Icon(Icons.qr_code_2, color: CinemaColors.navyMid, size: 36),
                ),
              ),
              const SizedBox(width: 14),

              // Ticket Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${ticket.id}',
                          style: CinemaTypography.condensed(
                            color: CinemaColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const CinemaBadge(
                          label: 'Hợp lệ',
                          variant: CinemaBadgeVariant.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.movieTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ticket.auditoriumName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaTypography.condensed(
                        color: CinemaColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.chair_outlined,
                                  size: 14, color: CinemaColors.primary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Ghế: ${ticket.seatNumbers.join(", ")}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CinemaTypography.condensed(
                                    color: CinemaColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.formatCurrency(ticket.totalPrice),
                          style: CinemaTypography.condensed(
                            color: CinemaColors.navyDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: CinemaColors.navyLight),
            ],
          ),
        ),
      ),
    );
  }
}
