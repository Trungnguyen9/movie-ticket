import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/seat_model.dart';
import '../providers/seat_provider.dart';

class SeatSelectionScreen extends ConsumerWidget {
  final int showtimeId;

  const SeatSelectionScreen({super.key, required this.showtimeId});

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

    if (state.error != null && state.seats.isEmpty) {
      return Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: const CinemaAppBar(title: 'Chọn Ghế Ngồi'),
        body: CinemaErrorView(
          message: state.error!,
          onRetry: () => ref.read(seatProvider(showtimeId).notifier).loadSeats(),
        ),
      );
    }

    // Group seats by Row (A, B, C...)
    final rowsMap = <String, List<SeatModel>>{};
    for (var seat in state.seats) {
      rowsMap.putIfAbsent(seat.row, () => []).add(seat);
    }
    final sortedRows = rowsMap.keys.toList()..sort();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await ref.read(seatProvider(showtimeId).notifier).releaseHeldSeats();
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: CinemaAppBar(
          title: state.showtime?.auditorium?.name ?? 'Phòng Chiếu',
          onBackClick: () async {
            await ref.read(seatProvider(showtimeId).notifier).releaseHeldSeats();
            if (context.mounted) Navigator.of(context).maybePop();
          },
        ),
        body: Column(
          children: [
            // Subtitle: Movie Title & Showtime
            if (state.showtime != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                color: CinemaColors.surface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        state.showtime!.movie?.title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    Text(
                      'Suất: ${state.showtime!.formattedStartTime}',
                      style: const TextStyle(color: CinemaColors.secondary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],

            // Main Seat Map Canvas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Column(
                  children: [
                    // Curved Screen Banner
                    const CurvedScreenWidget(),
                    const SizedBox(height: 30),

                    // Error banner if any
                    if (state.error != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: CinemaColors.error.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: CinemaColors.error.withOpacity(0.4)),
                        ),
                        child: Text(
                          state.error!,
                          style: const TextStyle(color: CinemaColors.error, fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Seat Grid with lettered rows
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Column(
                        children: sortedRows.map((rowLetter) {
                          final seatsInRow = rowsMap[rowLetter]!
                            ..sort((a, b) => a.col.compareTo(b.col));

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                // Row Letter on Left
                                SizedBox(
                                  width: 20,
                                  child: Text(
                                    rowLetter,
                                    style: const TextStyle(
                                      color: CinemaColors.textMuted,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Seats
                                ...seatsInRow.map((seat) {
                                  final isSelected = state.selectedSeats.any((s) => s.id == seat.id);

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: _buildSeatItem(
                                      seat: seat,
                                      isSelected: isSelected,
                                      onTap: () {
                                        ref.read(seatProvider(showtimeId).notifier).toggleSeat(seat);
                                      },
                                    ),
                                  );
                                }),

                                const SizedBox(width: 8),
                                // Row Letter on Right
                                SizedBox(
                                  width: 20,
                                  child: Text(
                                    rowLetter,
                                    style: const TextStyle(
                                      color: CinemaColors.textMuted,
                                      fontWeight: FontWeight.bold,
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

                    const SizedBox(height: 28),

                    // Legend Bar
                    _buildLegend(),
                  ],
                ),
              ),
            ),

            // Bottom Booking Summary & CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: CinemaColors.surface,
                border: Border(top: BorderSide(color: CinemaColors.border.withOpacity(0.8))),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 12, offset: const Offset(0, -3)),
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
                                ? 'Ghế: ${state.selectedSeats.map((s) => s.seatCode).join(', ')}'
                                : 'Chưa chọn ghế',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.formatCurrency(state.totalPrice),
                            style: const TextStyle(
                              color: CinemaColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: state.selectedSeats.isNotEmpty && !state.isBooking
                          ? () async {
                              final response = await ref.read(seatProvider(showtimeId).notifier).createBooking();
                              if (response != null && context.mounted) {
                                final encodedQr = Uri.encodeComponent(response.qrUrl);
                                context.push('/payment/${response.bookingId}?qrUrl=$encodedQr&showtimeId=$showtimeId');
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CinemaColors.primary,
                        disabledBackgroundColor: CinemaColors.surfaceElevated,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: state.isBooking
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'TIẾP TỤC',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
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
    required VoidCallback onTap,
  }) {
    Color seatBg;
    Color borderColor;
    Color textColor = Colors.white;

    if (seat.isBooked) {
      seatBg = CinemaColors.seatBooked;
      borderColor = CinemaColors.seatBookedBorder;
      textColor = CinemaColors.textMuted;
    } else if (isSelected) {
      seatBg = CinemaColors.seatSelected;
      borderColor = CinemaColors.primary;
    } else if (seat.isVip) {
      seatBg = CinemaColors.seatVip.withOpacity(0.85);
      borderColor = CinemaColors.seatVip;
      textColor = Colors.black;
    } else {
      seatBg = CinemaColors.seatAvailable;
      borderColor = CinemaColors.seatAvailableBorder;
    }

    return GestureDetector(
      onTap: seat.isBooked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: seatBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Center(
          child: seat.isBooked
              ? const Icon(Icons.close, size: 14, color: CinemaColors.textMuted)
              : Text(
                  '${seat.col}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CinemaColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem('Thường', CinemaColors.seatAvailable, CinemaColors.seatAvailableBorder),
          _buildLegendItem('VIP', CinemaColors.seatVip, CinemaColors.seatVip),
          _buildLegendItem('Đang chọn', CinemaColors.seatSelected, CinemaColors.primary),
          _buildLegendItem('Đã bán', CinemaColors.seatBooked, CinemaColors.seatBookedBorder),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, Color border) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 11),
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
        const Text(
          'MÀN HÌNH CHIẾU',
          style: TextStyle(
            color: CinemaColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class CurvedScreenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CinemaColors.primary.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final path = Path()
      ..moveTo(20, size.height)
      ..quadraticBezierTo(size.width / 2, 2, size.width - 20, size.height);

    canvas.drawPath(path, paint);

    // Glowing shadow
    final glowPaint = Paint()
      ..color = CinemaColors.primary.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
