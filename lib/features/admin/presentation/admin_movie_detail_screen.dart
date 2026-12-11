import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/cinema_button.dart';
import '../../../../core/widgets/cinema_dialog.dart';
import '../../../../core/widgets/cinema_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../home/providers/home_provider.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminMovieDetailScreen extends ConsumerStatefulWidget {
  final int movieId;

  const AdminMovieDetailScreen({super.key, required this.movieId});

  @override
  ConsumerState<AdminMovieDetailScreen> createState() =>
      _AdminMovieDetailScreenState();
}

class _AdminMovieDetailScreenState
    extends ConsumerState<AdminMovieDetailScreen> {
  final _desCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _directorCtrl = TextEditingController();
  String _title = 'Chi tiết phim';
  bool _loading = true;
  bool _saving = false;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    _loadMovie();
  }

  Future<void> _loadMovie() async {
    try {
      final movie =
          await ref.read(movieRepositoryProvider).getMovieDetail(widget.movieId);
      if (mounted) {
        setState(() {
          _title = movie.title;
          _desCtrl.text = movie.des;
          _durationCtrl.text = movie.duration.toString();
          _directorCtrl.text = movie.director;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _notFound = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _desCtrl.dispose();
    _durationCtrl.dispose();
    _directorCtrl.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    setState(() => _saving = true);
    final ok = await ref.read(adminMovieProvider.notifier).updateMovie(
      widget.movieId,
      {
        'des': _desCtrl.text.trim(),
        'duration': int.tryParse(_durationCtrl.text.trim()),
        'director': _directorCtrl.text.trim(),
      },
    );
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Cập nhật thành công' : 'Cập nhật thất bại'),
          backgroundColor: ok ? CinemaColors.success : CinemaColors.error,
        ),
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await CinemaConfirmDialog.show(
      context,
      title: 'Xóa phim',
      message: 'Bạn có chắc chắn muốn xóa "$_title"?',
      confirmText: 'XÓA',
      cancelText: 'HỦY',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;

    final ok =
        await ref.read(adminMovieProvider.notifier).deleteMovie(widget.movieId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Xóa thành công' : 'Xóa thất bại'),
          backgroundColor: ok ? CinemaColors.success : CinemaColors.error,
        ),
      );
      if (ok) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: _title,
      showBack: true,
      body: _loading
          ? const CinemaLoadingView(message: 'Đang tải thông tin phim...')
          : _notFound
              ? const CinemaEmptyView(message: 'Không tìm thấy phim')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    CinemaTextField(
                      controller: _desCtrl,
                      label: 'Mô tả',
                      prefixIcon: Icons.edit_outlined,
                    ),
                    const SizedBox(height: 14),
                    CinemaTextField(
                      controller: _durationCtrl,
                      label: 'Thời lượng (phút)',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.timer_outlined,
                    ),
                    const SizedBox(height: 14),
                    CinemaTextField(
                      controller: _directorCtrl,
                      label: 'Đạo diễn',
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: 22),
                    CinemaButton(
                      text: 'CẬP NHẬT',
                      isLoading: _saving,
                      onPressed: _update,
                    ),
                    const SizedBox(height: 14),
                    CinemaButton(
                      text: 'XÓA PHIM',
                      icon: Icons.delete_forever,
                      variant: CinemaButtonVariant.danger,
                      onPressed: _delete,
                    ),
                  ],
                ),
    );
  }
}

