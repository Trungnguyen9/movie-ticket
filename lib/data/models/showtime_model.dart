import 'auditorium_model.dart';
import 'movie_model.dart';

class ShowtimeModel {
  final int id;
  final dynamic startTimeRaw;
  final dynamic endTimeRaw;
  final MovieModel? movie;
  final AuditoriumModel? auditorium;
  final dynamic showDateRaw;

  const ShowtimeModel({
    required this.id,
    required this.startTimeRaw,
    required this.endTimeRaw,
    this.movie,
    this.auditorium,
    this.showDateRaw,
  });

  DateTime? get startsAt => parseStartTime(startTimeRaw);

  static DateTime? parseStartTime(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    if (value is List && value.length >= 5 && value.take(5).every((part) => part is int)) {
      return DateTime(value[0], value[1], value[2], value[3], value[4],
          value.length > 5 && value[5] is int ? value[5] : 0);
    }
    return null;
  }

  /// Formatted time string like "14:30"
  String get formattedStartTime {
    if (startTimeRaw is List && (startTimeRaw as List).length >= 5) {
      final hour = (startTimeRaw[3] as int).toString().padLeft(2, '0');
      final minute = (startTimeRaw[4] as int).toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (startTimeRaw is String) {
      try {
        final parsed = DateTime.parse(startTimeRaw as String);
        return '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
      } catch (_) {
        return startTimeRaw.toString();
      }
    }
    return '00:00';
  }

  /// Formatted time string like "16:45"
  String get formattedEndTime {
    if (endTimeRaw is List && (endTimeRaw as List).length >= 5) {
      final hour = (endTimeRaw[3] as int).toString().padLeft(2, '0');
      final minute = (endTimeRaw[4] as int).toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (endTimeRaw is String) {
      try {
        final parsed = DateTime.parse(endTimeRaw as String);
        return '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
      } catch (_) {
        return endTimeRaw.toString();
      }
    }
    return '';
  }

  factory ShowtimeModel.fromJson(Map<String, dynamic> json) {
    return ShowtimeModel(
      id: json['id'] as int? ?? 0,
      startTimeRaw: json['startTime'],
      endTimeRaw: json['endTime'],
      movie: json['movie'] != null
          ? MovieModel.fromJson(json['movie'] as Map<String, dynamic>)
          : null,
      auditorium: json['auditorium'] != null
          ? AuditoriumModel.fromJson(json['auditorium'] as Map<String, dynamic>)
          : null,
      showDateRaw: json['showDate'],
    );
  }
}

