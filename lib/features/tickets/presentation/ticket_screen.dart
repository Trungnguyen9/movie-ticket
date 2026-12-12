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
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/ticket_model.dart';
import '../providers/ticket_provider.dart';

class TicketScreen extends ConsumerWidget {
  final int ticketId;
  final TicketModel? initialTicket;

  const TicketScreen({
    super.key,
    required this.ticketId,
    this.initialTicket,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<TicketModel> ticketAsync = initialTicket != null
        ? AsyncValue.data(initialTicket!)
        : ref.watch(ticketDetailProvider(ticketId));

    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: CinemaAppBar(
        title: 'Vé Điện Tử (E-Ticket)',
        showBack: true,
        onBackClick: () => context.go('/home'),
      ),
      body: SafeArea(
        top: false,
        child: ticketAsync.when(
          loading: () =>
              const CinemaLoadingView(message: 'Đang tải thông tin vé...'),
          error: (err, _) => CinemaErrorView(
            failure: ApiFailure.from(
              err,
              fallback: 'Không thể tải thông tin vé.',
            ),
            onRetry: () => ref.refresh(ticketDetailProvider(ticketId)),
          ),
          data: (ticket) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
              child: Column(
                children: [
                  // Cinema Ticket Card with Navy Header + Perforated Notches
                  Container(
                    decoration: BoxDecoration(
                      color: CinemaColors.surface,
                      borderRadius: CinemaRadius.xlAll,
                      border: Border.all(color: CinemaColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: CinemaColors.navyDark.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        // Navy Dark Header Strip
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          color: CinemaColors.surfaceElevated,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.confirmation_number_outlined,
                                      color: CinemaColors.primaryLight,
                                      size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    'E-TICKET #${ticket.id}',
                                    style: CinemaTypography.condensed(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                              const CinemaBadge(
                                label: 'VÉ HỢP LỆ',
                                variant: CinemaBadgeVariant.success,
                              ),
                            ],
                          ),
                        ),

                        // Upper Part: Movie & Room Info
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ticket.movieTitle,
                                style: CinemaTypography.condensed(
                                  color: CinemaColors.textPrimary,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _buildTicketDetailRow(
                                  'Rạp & Phòng', ticket.auditoriumName),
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
                                'Tổng thanh toán',
                                Formatters.formatCurrency(ticket.totalPrice),
                                valueColor: CinemaColors.primary,
                                isLast: true,
                              ),
                            ],
                          ),
                        ),

                        // Perforated Divider with Circular Cutouts
                        const PerforatedDivider(),

                        // Lower Part: QR Code for Scanner
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: CinemaRadius.mdAll,
                                  border:
                                      Border.all(color: CinemaColors.border),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: ticket.qrCodeUrl,
                                  width: 175,
                                  height: 175,
                                  fit: BoxFit.contain,
                                  placeholder: (_, __) => const SizedBox(
                                    width: 175,
                                    height: 175,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: CinemaColors.primary),
                                    ),
                                  ),
                                  errorWidget: (_, __, ___) => const SizedBox(
                                    width: 175,
                                    height: 175,
                                    child: Center(
                                      child: Icon(Icons.qr_code_2,
                                          size: 84,
                                          color: CinemaColors.navyMid),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Xuất trình mã QR tại cửa phòng chiếu để nhân viên soát vé quét',
                                textAlign: TextAlign.center,
                                style: CinemaTypography.condensed(
                                  color: CinemaColors.textMuted,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  CinemaButton(
                    text: 'VỀ TRANG CHỦ',
                    icon: Icons.home_outlined,
                    onPressed: () => context.go('/home'),
                  ),
                  const SizedBox(height: 10),
                  CinemaButton(
                    text: 'XEM LỊCH SỬ VÉ',
                    variant: CinemaButtonVariant.secondary,
                    icon: Icons.receipt_long_outlined,
                    onPressed: () => context.go('/tickets'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTicketDetailRow(
    String label,
    String value, {
    bool isHighlighted = false,
    Color? valueColor,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: CinemaTypography.condensed(
              color: CinemaColors.textMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: CinemaTypography.condensed(
                color: valueColor ??
                    (isHighlighted
                        ? CinemaColors.primary
                        : CinemaColors.textPrimary),
                fontSize: 14,
                fontWeight: isHighlighted || valueColor != null
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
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
