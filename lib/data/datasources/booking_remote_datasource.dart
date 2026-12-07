import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/ticket_model.dart';

class BookingRemoteDataSource {
  final DioClient _client;

  BookingRemoteDataSource(this._client);

  Future<BookingResponseModel> bookTicket({
    required int userId,
    required int showtimeId,
    required List<int> seatIds,
    required double total,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.bookTicket,
      data: {
        'userId': userId,
        'showtimeId': showtimeId,
        'seatIds': seatIds.map((e) => e.toString()).toList(),
        'total': total,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      return BookingResponseModel.fromJson(
          response.data as Map<String, dynamic>);
    }
    throw Exception('Đặt vé không thành công, vui lòng thử lại');
  }

  Future<int> getBookingState(int bookingId) async {
    final response =
        await _client.dio.get('${ApiConstants.bookingState}/$bookingId/state');
    if (response.statusCode == 200) {
      return (response.data as num?)?.toInt() ?? 0;
    }
    return 0;
  }

  Future<bool> cancelBooking(int bookingId, int userId) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.cancelBooking,
        data: {
          'bookingId': bookingId,
          'userId': userId,
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
