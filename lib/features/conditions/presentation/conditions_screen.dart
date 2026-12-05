import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';

class ConditionsScreen extends StatelessWidget {
  const ConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: const CinemaAppBar(title: 'Điều Khoản Sử Dụng'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSection(
                '1. Quy định đặt vé và giữ chỗ',
                'Khi thực hiện đặt vé qua ứng dụng, ghế của quý khách sẽ được giữ tạm thời trong vòng 10 phút để hoàn tất quy trình thanh toán. Sau 10 phút nếu đơn hàng chưa được thanh toán thành công, hệ thống sẽ tự động hủy giữ chỗ để nhường cho khách hàng khác.',
              ),
              const SizedBox(height: 14),
              _buildSection(
                '2. Chính sách thanh toán',
                'Ứng dụng hỗ trợ hình thức thanh toán chuyển khoản nhanh qua mã VietQR. Quý khách vui lòng chuyển đúng số tiền và nội dung chuyển khoản được hiển thị trên màn hình thanh toán để hệ thống tự động xác thực và xuất vé tức thì.',
              ),
              const SizedBox(height: 14),
              _buildSection(
                '3. Chính sách hoàn hủy vé',
                'Vé xem phim đã thanh toán thành công và được xuất mã QR hợp lệ sẽ không được hoàn trả, đổi suất chiếu hoặc hủy tiền theo quy định chung của hệ thống rạp. Quý khách vui lòng kiểm tra kỹ thông tin suất chiếu, tên phim và số ghế trước khi bấm xác nhận đặt vé.',
              ),
              const SizedBox(height: 14),
              _buildSection(
                '4. Quy định độ tuổi xem phim',
                'Quý khách có trách nhiệm tuân thủ phân loại độ tuổi của phim (P: Mọi lứa tuổi, K: Dưới 13 tuổi có người bảo hộ, T13: Từ 13 tuổi trở lên, T16: Từ 16 tuổi trở lên, T18: Từ 18 tuổi trở lên). Nhân viên soát vé có quyền từ chối khách hàng không đủ tuổi và không hoàn tiền.',
              ),
              const SizedBox(height: 14),
              _buildSection(
                '5. Quy định tại phòng chiếu',
                'Vui lòng đến trước giờ chiếu ít nhất 15 phút. Xuất trình mã QR trong mục "Vé của tôi" cho nhân viên soát vé. Nghiêm cấm mang đồ ăn, thức uống từ bên ngoài vào rạp. Tắt chuông điện thoại và không quay phim, chụp ảnh trong suốt thời gian chiếu phim.',
              ),
              const SizedBox(height: 22),
              CinemaButton(
                text: 'TÔI ĐÃ HIỂU VÀ ĐỒNG Ý',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CinemaColors.surface,
        borderRadius: CinemaRadius.mdAll,
        border: Border.all(color: CinemaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: CinemaTypography.condensed(
              color: CinemaColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: CinemaTypography.condensed(
              color: CinemaColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
