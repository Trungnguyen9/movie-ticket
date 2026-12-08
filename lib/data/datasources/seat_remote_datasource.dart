import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_failure.dart';
import '../../core/network/dio_client.dart';
import '../models/seat_model.dart';

class SeatRemoteDataSource {
  final DioClient _client;

  SeatRemoteDataSource(this._client);

  Future<List<SeatModel>> getSeats(int showtimeId) async {
    final userId = await _client.storageService.getUserIdFromToken();
    if (userId == null) {
      throw const ApiFailure.signIn();
    }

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
      final response = await _client.dio.post<String>(
        ApiConstants.holdSeat,
        options: Options(responseType: ResponseType.plain),
        data: {
          'seatId': seatId,
          'userId': userId,
          'showtimeId': showtimeId,
        },
      );
      return response.statusCode == 200;
    } on DioException catch (error) {
      const conflictMessage = 'ghe dang duoc giu boi nguoi khac';
      final body = error.response?.data;
      if (error.response?.statusCode == 400 &&
          (body == conflictMessage || body == '"$conflictMessage"')) {
        return false;
      }
      rethrow;
    }
  }

  Future<bool> cancelHoldSeat(int showtimeId, int seatId, int userId) async {
    try {
      final response = await _client.dio.post<String>(
        ApiConstants.cancelHoldSeat,
        options: Options(responseType: ResponseType.plain),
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
