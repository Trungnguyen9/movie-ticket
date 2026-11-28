class BookingResponseModel {
  final int bookingId;
  final String qrUrl;

  const BookingResponseModel({
    required this.bookingId,
    required this.qrUrl,
  });

  factory BookingResponseModel.fromJson(Map<String, dynamic> json) {
    return BookingResponseModel(
      bookingId: json['bookingId'] as int? ?? 0,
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

  const TicketModel({
    required this.id,
    required this.movieTitle,
    required this.auditoriumName,
    required this.seatNumbers,
    required this.qrCodeUrl,
    required this.totalPrice,
    required this.payTime,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    var rawSeats = json['seatNumbers'];
    List<String> parsedSeats = [];
    if (rawSeats is List) {
      parsedSeats = rawSeats.map((e) => e.toString()).toList();
    }

    return TicketModel(
      id: json['id'] as int? ?? 0,
      movieTitle: json['movieTitle'] as String? ?? '',
      auditoriumName: json['auditoriumName'] as String? ?? '',
      seatNumbers: parsedSeats,
      qrCodeUrl: json['qrCodeUrl'] as String? ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      payTime: json['payTime'] as String? ?? '',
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
      id: json['id'] as int? ?? 0,
      userName: json['userName'] as String? ?? 'Khách xem phim',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      createdAt: json['createdAt'] as String?,
    );
  }
}

