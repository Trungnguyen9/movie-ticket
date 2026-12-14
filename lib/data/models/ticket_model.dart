import 'showtime_model.dart';

class BookingResponseModel {
  final int bookingId;
  final String qrUrl;

  const BookingResponseModel({
    required this.bookingId,
    required this.qrUrl,
  });

  factory BookingResponseModel.fromJson(Map<String, dynamic> json) {
    return BookingResponseModel(
      bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
      qrUrl: json['qrUrl'] as String? ?? '',
    );
  }
}

class TicketModel {
  final int id;
  final String movieTitle;
  final String auditoriumName;
  final List<String> seatNumbers;
  final String qrCodeUrl;
  final double totalPrice;
  final String payTime;
  final DateTime? showtimeStartsAt;

  const TicketModel({
    required this.id,
    required this.movieTitle,
    required this.auditoriumName,
    required this.seatNumbers,
    required this.qrCodeUrl,
    required this.totalPrice,
    required this.payTime,
    this.showtimeStartsAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final List<String> parsedSeats = [];
    final rawSeat = json['seat'];
    if (rawSeat is List) {
      for (final item in rawSeat) {
        if (item is Map) {
          final row = item['row']?.toString() ?? '';
          final col = item['col']?.toString() ?? '';
          parsedSeats.add('$row$col');
        } else {
          parsedSeats.add(item.toString());
        }
      }
    } else if (json['seatNumbers'] is List) {
      parsedSeats.addAll(
        (json['seatNumbers'] as List).map((e) => e.toString()),
      );
    }

    final showtime = json['showtime'];
    return TicketModel(
      id: (json['ticketId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      movieTitle:
          json['movieName'] as String? ?? json['movieTitle'] as String? ?? '',
      auditoriumName: json['audName'] as String? ??
          json['auditoriumName'] as String? ??
          '',
      seatNumbers: parsedSeats,
      qrCodeUrl:
          json['qr'] as String? ?? json['qrCodeUrl'] as String? ?? '',
      totalPrice: (json['total'] as num?)?.toDouble() ??
          (json['totalPrice'] as num?)?.toDouble() ??
          0.0,
      payTime: json['payTime'] as String? ?? '',
      showtimeStartsAt: ShowtimeModel.parseStartTime(
        json['showtimeStartTime'] ?? json['startTime'] ??
            (showtime is Map ? showtime['startTime'] : null),
      ),
    );
  }
}

class RatingModel {
  final int id;
  final String userName;
  final double score;
  final String comment;
  final String? createdAt;

  const RatingModel({
    required this.id,
    required this.userName,
    required this.score,
    required this.comment,
    this.createdAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: (json['userId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      userName: json['username'] as String? ??
          json['userName'] as String? ??
          'Khách xem phim',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      createdAt:
          json['ratedAt'] as String? ?? json['createdAt'] as String?,
    );
  }
}
