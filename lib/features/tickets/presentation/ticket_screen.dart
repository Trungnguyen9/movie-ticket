import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/state_views.dart';
import '../providers/ticket_provider.dart';

class TicketScreen extends ConsumerWidget {
  final int ticketId;

  const TicketScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketAsync = ref.watch(ticketDetailProvider(ticketId));

    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: CinemaAppBar(
        title: 'Vé Điện Tử (E-Ticket)',
        showBack: true,
        onBackClick: () => context.go('/home'),
      ),
      body: ticketAsync.when(
        loading: () => const CinemaLoadingView(message: 'Đang tải thông tin vé...'),
        error: (err, _) => CinemaErrorView(
          message: 'Không thể tải thông tin vé: $err',
          onRetry: () => ref.refresh(ticketDetailProvider(ticketId)),
        ),
        data: (ticket) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            child: Column(
              children: [
                // Cinema Ticket Card with Perforated Notches
                Container(
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: CinemaColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Upper Part: Movie & Room Info
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: CinemaColors.primary.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: CinemaColors.primary.withOpacity(0.5)),
                                  ),
                                  child: const Text(
                                    'VÉ HỢP LỆ',
                                    style: TextStyle(
                                      color: CinemaColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Mã vé: #${ticket.id}',
                                  style: const TextStyle(
                                    color: CinemaColors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              ticket.movieTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildTicketDetailRow('Rạp & Phòng', ticket.auditoriumName),
                            _buildTicketDetailRow(
                              'Ghế ngồi',
                              ticket.seatNumbers.join(', '),
                              isHighlighted: true,
                            ),
                            _buildTicketDetailRow(
                              'Thời gian đặt',
                              Formatters.formatPayTime(ticket.payTime),
                            ),
                            _buildTicketDetailRow(
                              'Tổng tiền',
                              Formatters.formatCurrency(ticket.totalPrice),
                              valueColor: CinemaColors.secondary,
                            ),
                          ],
                        ),
                      ),

                      // Perforated Divider with Circular Cutouts
                      const PerforatedDivider(),

                      // Lower Part: QR Code for Scanner
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: ticket.qrCodeUrl,
                                width: 170,
                                height: 170,
                                fit: BoxFit.contain,
                                placeholder: (_, __) => const SizedBox(
                                  width: 170,
                                  height: 170,
                                  child: Center(
                                    child: CircularProgressIndicator(color: CinemaColors.primary),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => const SizedBox(
                                  width: 170,
                                  height: 170,
                                  child: Center(
                                    child: Icon(Icons.qr_code_2, size: 80, color: Colors.black54),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Xuất trình mã QR tại cửa phòng chiếu để nhân viên soát vé quét',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: CinemaColors.textMuted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Button back to Home
                CinemaButton(
                  text: 'VỀ TRANG CHỦ',
                  icon: Icons.home_outlined,
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTicketDetailRow(String label, String value, {bool isHighlighted = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? (isHighlighted ? CinemaColors.primary : Colors.white),
              fontSize: 13,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PerforatedDivider extends StatelessWidget {
  const PerforatedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left notch
        Container(
          width: 14,
          height: 28,
          decoration: const BoxDecoration(
            color: CinemaColors.background,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
        ),
        // Dashed Line
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = (constraints.maxWidth / 10).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(count, (_) {
                  return Container(
                    width: 5,
                    height: 1.5,
                    color: CinemaColors.border,
                  );
                }),
              );
            },
          ),
        ),
        // Right notch
        Container(
          width: 14,
          height: 28,
          decoration: const BoxDecoration(
            color: CinemaColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}

