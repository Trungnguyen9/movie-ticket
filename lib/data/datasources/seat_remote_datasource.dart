import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/seat_model.dart';

class SeatRemoteDataSource {
  final DioClient _client;

  SeatRemoteDataSource(this._client);

  Future<List<SeatModel>> getSeats(int auditoriumId, int showtimeId) async {
    final response = await _client.dio.get(
      ApiConstants.seats,
      queryParameters: {
        'auditoriumId': auditoriumId,
        'showtimeId': showtimeId,
      },
    );

    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => SeatModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<bool> holdSeat(int showtimeId, List<int> seatIds) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.holdSeat,
        data: {
          'showtimeId': showtimeId,
          'seatIds': seatIds,
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelHoldSeat(int showtimeId, List<int> seatIds) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.cancelHoldSeat,
        data: {
          'showtimeId': showtimeId,
          'seatIds': seatIds,
        },
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

