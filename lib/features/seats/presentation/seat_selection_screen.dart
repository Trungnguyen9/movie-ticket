import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/seat_model.dart';
import '../providers/seat_provider.dart';

class SeatSelectionScreen extends ConsumerWidget {
  final int showtimeId;

  const SeatSelectionScreen({super.key, required this.showtimeId});

  bool _isCoupleSeat(SeatModel seat) {
    final name = seat.type.name.toUpperCase();
    return name.contains('COUPLE') ||
        name.contains('DOUBLE') ||
        name.contains('DOI') ||
        name.contains('ĐÔI');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(seatProvider(showtimeId));

    if (state.isLoading && state.seats.isEmpty) {
      return const Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: CinemaAppBar(title: 'Chọn Ghế Ngồi'),
        body: CinemaLoadingView(message: 'Đang tải sơ đồ ghế phòng chiếu...'),
      );
    }

    if (state.error != null &&
        (state.seats.isEmpty || state.error!.requiresLogin)) {
      return Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: const CinemaAppBar(title: 'Chọn Ghế Ngồi'),
        body: CinemaErrorView(
          failure: state.error!,
          onRetry: () =>
              ref.read(seatProvider(showtimeId).notifier).loadSeats(),
        ),
      );
    }

    final rowsMap = <String, List<SeatModel>>{};
    for (var seat in state.seats) {
      rowsMap.putIfAbsent(seat.row, () => []).add(seat);
    }
    final sortedRows = rowsMap.keys.toList()..sort();
    final hasCoupleSeats = state.seats.any(_isCoupleSeat);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final current = ref.read(seatProvider(showtimeId));
          if (current.isBooking || current.isUpdatingSeat) return;
          await ref.read(seatProvider(showtimeId).notifier).releaseHeldSeats();
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: CinemaAppBar(
          title: state.showtime?.auditorium?.name ?? 'Chọn Ghế Ngồi',
          onBackClick: () => Navigator.of(context).maybePop(),
        ),
        body: Column(
          children: [
            // Navy Dark Movie & Showtime Strip
            if (state.showtime != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: const BoxDecoration(
                  color: CinemaColors.surfaceElevated,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.showtime!.movie?.title ?? 'Phim đang chiếu',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CinemaTypography.condensed(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.showtime!.auditorium?.name ?? 'Phòng chiếu',
                            style: CinemaTypography.condensed(
                              color: CinemaColors.navyPale,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: CinemaColors.primary,
                        borderRadius: CinemaRadius.smAll,
                      ),
                      child: Text(
                        'Suất ${state.showtime!.formattedStartTime}',
                        style: CinemaTypography.condensed(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Main Seat Map Canvas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Column(
                  children: [
                    const CurvedScreenWidget(),
                    const SizedBox(height: 24),

                    if (state.error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: CinemaColors.errorPale,
                          borderRadius: CinemaRadius.smAll,
                          border: Border.all(
                            color: CinemaColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: CinemaColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.error!.message,
                                style: CinemaTypography.condensed(
                                  color: CinemaColors.error,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Seat Grid Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 16),
                      decoration: BoxDecoration(
                        color: CinemaColors.surface,
                        borderRadius: CinemaRadius.lgAll,
                        border: Border.all(color: CinemaColors.border),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          children: sortedRows.map((rowLetter) {
                            final seatsInRow = rowsMap[rowLetter]!
                              ..sort((a, b) => a.col.compareTo(b.col));

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    child: Text(
                                      rowLetter,
                                      style: CinemaTypography.condensed(
                                        color: CinemaColors.textMuted,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ...seatsInRow.map((seat) {
                                    final isSelected = state.selectedSeats
                                        .any((s) => s.id == seat.id);
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: _buildSeatItem(
                                        seat: seat,
                                        isSelected: isSelected,
                                        isCouple: _isCoupleSeat(seat),
                                        onTap: () {
                                          ref
                                              .read(seatProvider(showtimeId)
                                                  .notifier)
                                              .toggleSeat(seat);
                                        },
                                      ),
                                    );
                                  }),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 22,
                                    child: Text(
                                      rowLetter,
                                      style: CinemaTypography.condensed(
                                        color: CinemaColors.textMuted,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Legend Card
                    _buildLegend(hasCoupleSeats),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Booking Summary & CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration: BoxDecoration(
                color: CinemaColors.surface,
                border:
                    const Border(top: BorderSide(color: CinemaColors.border)),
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
                            state.selectedSeats.isNotEmpty
                                ? '${state.selectedSeats.length} ghế: ${state.selectedSeats.map((s) => s.seatCode).join(', ')}'
                                : 'Chưa chọn ghế nào',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Formatters.formatCurrency(state.totalPrice),
                            style: CinemaTypography.condensed(
                              color: CinemaColors.primary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    CinemaButton(
                      text: 'TIẾP TỤC',
                      isFullWidth: false,
                      isLoading: state.isBooking,
                      onPressed:
                          state.selectedSeats.isNotEmpty &&
                                  !state.isBooking && !state.isUpdatingSeat
                              ? () async {
                                  final response = await ref
                                      .read(seatProvider(showtimeId).notifier)
                                      .createBooking();
                                  if (response != null && context.mounted) {
                                    final encodedQr =
                                        Uri.encodeComponent(response.qrUrl);
                                    context.push(
                                        '/payment/${response.bookingId}?qrUrl=$encodedQr&showtimeId=$showtimeId');
                                  }
                                }
                              : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatItem({
    required SeatModel seat,
    required bool isSelected,
    required bool isCouple,
    required VoidCallback onTap,
  }) {
    Color seatBg;
    Color borderColor;
    Color textColor = CinemaColors.textPrimary;

    if (seat.isHeldByOther) {
      seatBg = CinemaColors.warningPale;
      borderColor = CinemaColors.warning;
    } else if (seat.isSold) {
      seatBg = CinemaColors.seatBooked;
      borderColor = CinemaColors.seatBookedBorder;
      textColor = CinemaColors.disabledText;
    } else if (isSelected) {
      seatBg = CinemaColors.seatSelected;
      borderColor = CinemaColors.primaryDark;
      textColor = Colors.white;
    } else if (isCouple) {
      seatBg = CinemaColors.seatCouple;
      borderColor = CinemaColors.seatCoupleBorder;
      textColor = CinemaColors.error;
    } else if (seat.isVip) {
      seatBg = CinemaColors.seatVip;
      borderColor = CinemaColors.seatVipBorder;
      textColor = CinemaColors.background;
    } else {
      seatBg = CinemaColors.seatAvailable;
      borderColor = CinemaColors.seatAvailableBorder;
    }

    return GestureDetector(
      onTap: seat.isBooked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: isCouple ? 44 : 32,
        height: 32,
        decoration: BoxDecoration(
          color: seatBg,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: borderColor, width: isSelected ? 1.6 : 1.2),
        ),
        child: Center(
          child: seat.isSold
              ? const Icon(Icons.close,
                  size: 14, color: CinemaColors.disabledText)
              : Text(
                  '${seat.col}',
                  style: CinemaTypography.condensed(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildLegend(bool hasCoupleSeats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: CinemaRadius.mdAll,
        border: Border.all(color: CinemaColors.border),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 14,
        runSpacing: 8,
        children: [
          _buildLegendItem('Thường', CinemaColors.seatAvailable,
              CinemaColors.seatAvailableBorder),
          _buildLegendItem(
              'VIP', CinemaColors.seatVip, CinemaColors.seatVipBorder),
          if (hasCoupleSeats)
            _buildLegendItem('Ghế đôi', CinemaColors.seatCouple,
                CinemaColors.seatCoupleBorder),
          _buildLegendItem(
              'Đang chọn', CinemaColors.seatSelected, CinemaColors.primaryDark),
          _buildLegendItem(
              'Đang được giữ', CinemaColors.warningPale, CinemaColors.warning),
          _buildLegendItem(
              'Đã đặt', CinemaColors.seatBooked, CinemaColors.seatBookedBorder),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, Color border) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border, width: 1.2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: CinemaTypography.condensed(
            color: CinemaColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class CurvedScreenWidget extends StatelessWidget {
  const CurvedScreenWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPaint(
          size: const Size(double.infinity, 24),
          painter: CurvedScreenPainter(),
        ),
        const SizedBox(height: 6),
        Text(
          'MÀN HÌNH CHIẾU',
          style: CinemaTypography.condensed(
            color: CinemaColors.navyMid,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.2,
          ),
        ),
      ],
    );
  }
}

class CurvedScreenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = CinemaColors.primary.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final paint = Paint()
      ..color = CinemaColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(24, size.height)
      ..quadraticBezierTo(size.width / 2, 2, size.width - 24, size.height);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
