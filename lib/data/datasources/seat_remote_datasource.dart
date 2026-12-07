import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/seat_model.dart';

class SeatRemoteDataSource {
  final DioClient _client;

  SeatRemoteDataSource(this._client);

  Future<List<SeatModel>> getSeats(int showtimeId, int userId) async {
    final response = await _client.dio.get(
      ApiConstants.seats,
      queryParameters: {
        'showtimeId': showtimeId,
        'userId': userId,
      },
    );

    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => SeatModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<bool> holdSeat(int showtimeId, int seatId, int userId) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.holdSeat,
        data: {
          'seatId': seatId,
          'userId': userId,
          'showtimeId': showtimeId,
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelHoldSeat(int showtimeId, int seatId, int userId) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.cancelHoldSeat,
        data: {
          'seatId': seatId,
          'userId': userId,
          'showtimeId': showtimeId,
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
