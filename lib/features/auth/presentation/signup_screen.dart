import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/cinema_app_bar.dart';
import '../../../core/widgets/cinema_button.dart';
import '../../../core/widgets/cinema_text_field.dart';
import '../providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _agreedToTerms = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đồng ý với Điều khoản sử dụng')),
      );
      return;
    }

    final success = await ref.read(authStateProvider.notifier).signup(
          _nameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text,
          _phoneController.text.trim(),
        );

    if (success && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: CinemaColors.surface,
          shape: RoundedRectangleBorder(borderRadius: CinemaRadius.lgAll),
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: CinemaColors.success),
              const SizedBox(width: 10),
              Text(
                'Đăng ký thành công',
                style: CinemaTypography.condensed(
                  color: CinemaColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          content: Text(
            'Hệ thống đã gửi mã kích hoạt đến email của bạn. Vui lòng kiểm tra email và đăng nhập để bắt đầu trải nghiệm!',
            style: CinemaTypography.condensed(
              color: CinemaColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            CinemaButton(
              text: 'ĐĂNG NHẬP NGAY',
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/login');
              },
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
      appBar: const CinemaAppBar(title: 'Đăng Ký Tài Khoản'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CinemaColors.surface,
                borderRadius: CinemaRadius.lgAll,
                border: Border.all(color: CinemaColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (authState.error != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: CinemaColors.errorPale,
                        borderRadius: CinemaRadius.smAll,
                        border: Border.all(
                            color: CinemaColors.error.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        authState.error!,
                        style: CinemaTypography.condensed(
                          color: CinemaColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  CinemaTextField(
                    controller: _nameController,
                    label: 'Họ và tên',
                    hint: 'Nhập họ và tên đầy đủ',
                    prefixIcon: Icons.person_outline,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
                  ),
                  const SizedBox(height: 14),

                  CinemaTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'Nhập địa chỉ email',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Vui lòng nhập email';
                      }
                      if (!v.contains('@')) return 'Email không hợp lệ';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  CinemaTextField(
                    controller: _phoneController,
                    label: 'Số điện thoại',
                    hint: 'Nhập số điện thoại',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập SĐT' : null,
                  ),
                  const SizedBox(height: 14),

                  CinemaTextField(
                    controller: _passwordController,
                    label: 'Mật khẩu',
                    hint: 'Nhập mật khẩu (ít nhất 6 ký tự)',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
                      if (v.length < 6) {
                        return 'Mật khẩu phải từ 6 ký tự trở lên';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  CinemaTextField(
                    controller: _confirmPasswordController,
                    label: 'Xác nhận mật khẩu',
                    hint: 'Nhập lại mật khẩu',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (v) {
                      if (v != _passwordController.text) {
                        return 'Mật khẩu không khớp';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Checkbox(
                        value: _agreedToTerms,
                        activeColor: CinemaColors.primary,
                        onChanged: (val) {
                          setState(() {
                            _agreedToTerms = val ?? true;
                          });
                        },
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/conditions'),
                          child: Text.rich(
                            TextSpan(
                              text: 'Tôi đồng ý với ',
                              style: CinemaTypography.condensed(
                                color: CinemaColors.textSecondary,
                                fontSize: 13,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Điều khoản sử dụng',
                                  style: CinemaTypography.condensed(
                                    color: CinemaColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(decoration: TextDecoration.underline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  CinemaButton(
                    text: 'ĐĂNG KÝ',
                    isLoading: authState.isLoading,
                    onPressed: _onSignup,
                  ),
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Đã có tài khoản? ',
                        style: CinemaTypography.condensed(
                          color: CinemaColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Text(
                          'Đăng nhập',
                          style: CinemaTypography.condensed(
                            color: CinemaColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
