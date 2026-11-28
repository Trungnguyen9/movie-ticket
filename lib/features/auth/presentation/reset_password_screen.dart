import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/cinema_text_field.dart';
import '../providers/auth_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  int _currentStep = 1; // 1: Send OTP, 2: Reset with OTP

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập địa chỉ email hợp lệ')),
      );
      return;
    }

    final success =
        await ref.read(authStateProvider.notifier).forgotPassword(email);

    if (success && mounted) {
      setState(() {
        _currentStep = 2;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã OTP đã được gửi đến email của bạn!'),
          backgroundColor: CinemaColors.success,
        ),
      );
    }
  }

  void _onResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authStateProvider.notifier).resetPassword(
          _emailController.text.trim(),
          _otpController.text.trim(),
          _newPasswordController.text,
        );

    if (success && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: CinemaColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: CinemaColors.success),
              SizedBox(width: 10),
              Text('Thành công', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: const Text(
            'Mật khẩu của bạn đã được cập nhật thành công. Vui lòng đăng nhập bằng mật khẩu mới.',
            style: TextStyle(color: CinemaColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/login');
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: CinemaColors.primary),
              child: const Text('ĐĂNG NHẬP NGAY',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: CinemaColors.background,
      appBar: const CinemaAppBar(title: 'Đặt Lại Mật Khẩu'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Step Indicator
                Row(
                  children: [
                    _buildStepIndicator(1, 'Gửi OTP', _currentStep >= 1),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: _currentStep >= 2
                            ? CinemaColors.primary
                            : CinemaColors.border,
                      ),
                    ),
                    _buildStepIndicator(2, 'Đổi mật khẩu', _currentStep >= 2),
                  ],
                ),
                const SizedBox(height: 28),

                if (authState.error != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: CinemaColors.error.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: CinemaColors.error.withOpacity(0.4)),
                    ),
                    child: Text(
                      authState.error!,
                      style: const TextStyle(
                          color: CinemaColors.error, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_currentStep == 1) ...[
                  const Text(
                    'Nhập email đã đăng ký để nhận mã OTP khôi phục mật khẩu:',
                    style: TextStyle(
                      color: CinemaColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CinemaTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'Nhập email của bạn',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 24),
                  CinemaButton(
                    text: 'TIẾP TỤC',
                    isLoading: authState.isLoading,
                    onPressed: _onSendOtp,
                  ),
                ] else ...[
                  Text(
                    'Mã OTP đã gửi tới ${_emailController.text}. Vui lòng nhập OTP và mật khẩu mới:',
                    style: const TextStyle(
                      color: CinemaColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CinemaTextField(
                    controller: _otpController,
                    label: 'Mã xác nhận (OTP)',
                    hint: 'Nhập mã OTP 6 số',
                    prefixIcon: Icons.pin_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập OTP' : null,
                  ),
                  const SizedBox(height: 16),
                  CinemaTextField(
                    controller: _newPasswordController,
                    label: 'Mật khẩu mới',
                    hint: 'Nhập mật khẩu mới (ít nhất 6 ký tự)',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
                      if (v.length < 6) return 'Tối thiểu 6 ký tự';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CinemaTextField(
                    controller: _confirmPasswordController,
                    label: 'Xác nhận mật khẩu mới',
                    hint: 'Nhập lại mật khẩu mới',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (v) {
                      if (v != _newPasswordController.text) {
                        return 'Mật khẩu không khớp';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  CinemaButton(
                    text: 'CẬP NHẬT MẬT KHẨU',
                    isLoading: authState.isLoading,
                    onPressed: _onResetPassword,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _currentStep = 1;
                      });
                    },
                    child: const Text(
                      'Gửi lại mã OTP khác',
                      style: TextStyle(color: CinemaColors.secondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? CinemaColors.primary : CinemaColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? CinemaColors.primary : CinemaColors.border,
            ),
          ),
          child: Center(
            child: Text(
              '$step',
              style: TextStyle(
                color: isActive ? Colors.white : CinemaColors.textMuted,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : CinemaColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

