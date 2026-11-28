import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/cinema_dialog.dart';
import '../providers/payment_provider.dart';

class PaymentScreen extends ConsumerWidget {
  final int bookingId;
  final String qrUrl;
  final int showtimeId;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.qrUrl,
    required this.showtimeId,
  });

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép $label'),
        backgroundColor: CinemaColors.success,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _onCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await CinemaConfirmDialog.show(
      context,
      title: 'Hủy đơn đặt vé',
      message: 'Bạn có chắc chắn muốn hủy đơn hàng này và giải phóng ghế ngồi?',
      confirmText: 'HỦY ĐƠN',
      cancelText: 'QUAY LẠI',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      await ref.read(paymentProvider({
        'bookingId': bookingId,
        'qrUrl': qrUrl,
        'showtimeId': showtimeId,
      }).notifier).cancelBooking();

      if (context.mounted) {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = {
      'bookingId': bookingId,
      'qrUrl': qrUrl,
      'showtimeId': showtimeId,
    };
    final state = ref.watch(paymentProvider(args));

    // Handle Paid -> Navigate to Ticket Screen
    ref.listen<PaymentState>(paymentProvider(args), (previous, next) {
      if (next.isPaid && !(previous?.isPaid ?? false)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanh toán thành công!'),
            backgroundColor: CinemaColors.success,
          ),
        );
        context.go('/ticket/$bookingId');
      } else if (next.isExpired && !(previous?.isExpired ?? false)) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: CinemaColors.surface,
            title: const Text('Hết hạn thanh toán', style: TextStyle(color: CinemaColors.error)),
            content: const Text(
              'Thời gian giữ chỗ 10 phút đã kết thúc. Ghế đã được giải phóng.',
              style: TextStyle(color: CinemaColors.textSecondary),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/home');
                },
                style: ElevatedButton.styleFrom(backgroundColor: CinemaColors.primary),
                child: const Text('QUAY VỀ TRANG CHỦ', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _onCancel(context, ref);
        }
      },
      child: Scaffold(
        backgroundColor: CinemaColors.background,
        appBar: CinemaAppBar(
          title: 'Thanh Toán VietQR',
          onBackClick: () => _onCancel(context, ref),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 10-Minute Countdown Timer Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: CinemaColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: CinemaColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer_outlined, color: CinemaColors.secondary, size: 22),
                    const SizedBox(width: 10),
                    const Text(
                      'Thời gian giữ chỗ: ',
                      style: TextStyle(color: CinemaColors.textSecondary, fontSize: 14),
                    ),
                    Text(
                      state.formattedTime,
                      style: const TextStyle(
                        color: CinemaColors.secondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // VietQR Code Box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: CinemaColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CinemaColors.border),
                ),
                child: Column(
                  children: [
                    const Text(
                      'QUÉT MÃ VIETQR ĐỂ THANH TOÁN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Mở ứng dụng Ngân hàng hoặc Ví điện tử để quét',
                      style: TextStyle(color: CinemaColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 16),

                    // QR Image
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CachedNetworkImage(
                        imageUrl: qrUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(color: CinemaColors.primary),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(Icons.qr_code, size: 80, color: Colors.black54),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: CinemaColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Đang tự động kiểm tra giao dịch...',
                          style: TextStyle(color: CinemaColors.primary.withOpacity(0.9), fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Bank Transfer Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CinemaColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: CinemaColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin chuyển khoản thủ công',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    _buildInfoRow('Ngân hàng', 'MBBank (Quân Đội)', null, null),
                    _buildInfoRow(
                      'Số tài khoản',
                      '0368153443',
                      Icons.copy,
                      () => _copyToClipboard(context, '0368153443', 'Số tài khoản'),
                    ),
                    _buildInfoRow('Chủ tài khoản', 'NGUYEN PHUC THI', null, null),
                    _buildInfoRow(
                      'Nội dung CK',
                      'VEMOVIE $bookingId',
                      Icons.copy,
                      () => _copyToClipboard(context, 'VEMOVIE $bookingId', 'Nội dung chuyển khoản'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Cancel button
              CinemaOutlinedButton(
                text: 'HỦY GIAO DỊCH',
                borderColor: CinemaColors.error.withOpacity(0.7),
                textColor: CinemaColors.error,
                onPressed: () => _onCancel(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData? icon, VoidCallback? onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 13)),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              if (icon != null && onTap != null) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onTap,
                  child: Icon(icon, size: 16, color: CinemaColors.secondary),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
