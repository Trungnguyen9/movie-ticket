import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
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
      appBar: AppBar(
        title: const Text('Vé Của Tôi'),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: CinemaBottomBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) context.go('/home');
          if (index == 2) context.go('/profile');
        },
      ),
      body: ticketsAsync.when(
        loading: () => const CinemaLoadingView(message: 'Đang tải lịch sử vé...'),
        error: (err, _) => CinemaErrorView(
          message: 'Không thể tải lịch sử vé: $err',
          onRetry: () => ref.refresh(userTicketsProvider),
        ),
        data: (tickets) {
          if (tickets.isEmpty) {
            return CinemaEmptyView(
              message: 'Bạn chưa có vé xem phim nào.\nHãy đặt vé để thưởng thức các siêu phẩm rạp chiếu!',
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
    return GestureDetector(
      onTap: () => context.push('/ticket/${ticket.id}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CinemaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // QR Thumbnail
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(4),
              child: CachedNetworkImage(
                imageUrl: ticket.qrCodeUrl,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => const Icon(Icons.qr_code, color: Colors.black54),
              ),
            ),
            const SizedBox(width: 14),

            // Ticket Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.movieTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticket.auditoriumName,
                    style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.chair_outlined, size: 14, color: CinemaColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Ghế: ${ticket.seatNumbers.join(", ")}',
                        style: const TextStyle(
                          color: CinemaColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatCurrency(ticket.totalPrice),
                    style: const TextStyle(
                      color: CinemaColors.secondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right, color: CinemaColors.textMuted),
          ],
        ),
      ),
    );
  }
}

