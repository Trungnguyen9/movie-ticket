import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/cinema_button.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminCreateScheduleScreen extends ConsumerStatefulWidget {
  final int movieId;

  const AdminCreateScheduleScreen({super.key, required this.movieId});

  @override
  ConsumerState<AdminCreateScheduleScreen> createState() =>
      _AdminCreateScheduleScreenState();
}

class _AdminCreateScheduleScreenState
    extends ConsumerState<AdminCreateScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _dailyStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _dailyEnd = const TimeOfDay(hour: 22, minute: 0);
  bool _submitting = false;
  String? _note;

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _note = null;
    });
    try {
      await ref.read(adminRepositoryProvider).scheduleByMovie(
            movieId: widget.movieId,
            fromDate: _fmtDate(_selectedDate),
            toDate: _fmtDate(_selectedDate),
            dailyStart: _fmtTime(_dailyStart),
            dailyEnd: _fmtTime(_dailyEnd),
          );
      if (mounted) {
        setState(() {
          _submitting = false;
          _note = 'Lên lịch thành công, vui lòng kiểm tra lại!';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lập lịch thành công'),
            backgroundColor: CinemaColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _note =
              'Lên lịch thất bại: ${e.toString().replaceAll('Exception: ', '')}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Tạo Lịch Chiếu Phim',
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tạo lịch chiếu',
            style: CinemaTypography.condensed(
              color: CinemaColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _row('Ngày chiếu:', _fmtDate(_selectedDate)),
          const SizedBox(height: 8),
          CinemaButton(
            text: 'CHỌN NGÀY',
            variant: CinemaButtonVariant.secondary,
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 90)),
              );

              if (date != null) {
                setState(() => _selectedDate = date);
              }
            },
          ),
          const SizedBox(height: 16),
          _row('Giờ bắt đầu mỗi ngày:', _fmtTime(_dailyStart)),
          const SizedBox(height: 6),
          CinemaButton(
            text: 'CHỌN GIỜ BẮT ĐẦU',
            variant: CinemaButtonVariant.secondary,
            onPressed: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: _dailyStart,
              );
              if (t != null) setState(() => _dailyStart = t);
            },
          ),
          const SizedBox(height: 16),
          _row('Giờ kết thúc mỗi ngày:', _fmtTime(_dailyEnd)),
          const SizedBox(height: 6),
          CinemaButton(
            text: 'CHỌN GIỜ KẾT THÚC',
            variant: CinemaButtonVariant.secondary,
            onPressed: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: _dailyEnd,
              );
              if (t != null) setState(() => _dailyEnd = t);
            },
          ),
          const SizedBox(height: 20),
          CinemaButton(
            text: 'LẬP LỊCH',
            isLoading: _submitting,
            onPressed: _submit,
          ),
          if (_note != null) ...[
            const SizedBox(height: 12),
            Text(
              _note!,
              textAlign: TextAlign.center,
              style: CinemaTypography.condensed(
                color: _note!.contains('thất bại')
                    ? CinemaColors.error
                    : CinemaColors.success,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: CinemaTypography.condensed(
              color: CinemaColors.textSecondary,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: CinemaTypography.condensed(
              color: CinemaColors.secondary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

