import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_badge.dart';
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
    final isUrgent = state.remainingSeconds <= 120;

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
            shape: RoundedRectangleBorder(borderRadius: CinemaRadius.lgAll),
            title: Row(
              children: [
                const Icon(Icons.timer_off_outlined, color: CinemaColors.error),
                const SizedBox(width: 8),
                Text(
                  'Hết hạn thanh toán',
                  style: CinemaTypography.condensed(
                    color: CinemaColors.error,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            content: Text(
              'Thời gian giữ chỗ 10 phút đã kết thúc. Ghế đã được giải phóng.',
              style: CinemaTypography.condensed(
                color: CinemaColors.textSecondary,
                fontSize: 14,
              ),
            ),
            actions: [
              CinemaButton(
                text: 'QUAY VỀ TRANG CHỦ',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/home');
                },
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
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 10-Minute Countdown Timer Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isUrgent ? CinemaColors.errorPale : CinemaColors.warningPale,
                    borderRadius: CinemaRadius.mdAll,
                    border: Border.all(
                      color: isUrgent
                          ? CinemaColors.error.withValues(alpha: 0.45)
                          : CinemaColors.warning.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        color: isUrgent ? CinemaColors.error : CinemaColors.secondaryDark,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Thời gian giữ chỗ: ',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        state.formattedTime,
                        style: CinemaTypography.condensed(
                          color: isUrgent ? CinemaColors.error : CinemaColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // VietQR Code Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: CinemaRadius.lgAll,
                    border: Border.all(color: CinemaColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: CinemaColors.navyDark.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Đơn hàng #$bookingId',
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const CinemaBadge(
                            label: 'CHỜ THANH TOÁN',
                            variant: CinemaBadgeVariant.warning,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      Text(
                        'QUÉT MÃ VIETQR ĐỂ THANH TOÁN',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mở ứng dụng Ngân hàng hoặc Ví điện tử để quét',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 220,
                        height: 220,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: CinemaRadius.mdAll,
                          border: Border.all(color: CinemaColors.border, width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CachedNetworkImage(
                          imageUrl: qrUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(color: CinemaColors.primary),
                          ),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(Icons.qr_code_2, size: 84, color: CinemaColors.navyMid),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: CinemaColors.primaryPale,
                          borderRadius: CinemaRadius.smAll,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
                              style: CinemaTypography.condensed(
                                color: CinemaColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Bank Transfer Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: CinemaColors.surface,
                    borderRadius: CinemaRadius.lgAll,
                    border: Border.all(color: CinemaColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thông tin chuyển khoản thủ công',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildInfoRow('Ngân hàng', 'MBBank (Quân Đội)', null, null),
                      _buildInfoRow(
                        'Số tài khoản',
                        '0368153443',
                        Icons.copy_rounded,
                        () => _copyToClipboard(context, '0368153443', 'Số tài khoản'),
                      ),
                      _buildInfoRow('Chủ tài khoản', 'NGUYEN PHUC THI', null, null),
                      _buildInfoRow(
                        'Nội dung CK',
                        'VEMOVIE $bookingId',
                        Icons.copy_rounded,
                        () => _copyToClipboard(context, 'VEMOVIE $bookingId', 'Nội dung chuyển khoản'),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Cancel button
                CinemaButton(
                  text: 'HỦY GIAO DỊCH',
                  icon: Icons.close,
                  variant: CinemaButtonVariant.outlined,
                  onPressed: () => _onCancel(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData? icon,
    VoidCallback? onTap, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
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
          Row(
            children: [
              Text(
                value,
                style: CinemaTypography.condensed(
                  color: CinemaColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (icon != null && onTap != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: CinemaColors.primaryPale,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, size: 15, color: CinemaColors.primary),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
