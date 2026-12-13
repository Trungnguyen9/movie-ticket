import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_failure.dart';
import '../../core/network/dio_client.dart';
import '../models/ticket_model.dart';
import '../models/user_model.dart';

class TicketRemoteDataSource {
  final DioClient _client;

  TicketRemoteDataSource(this._client);

  Future<List<TicketModel>> getUserTickets() async {
  final userId = await _client.storageService.getUserIdFromToken();

  if (userId == null) {
    throw const ApiFailure.signIn();
  }

  final response = await _client.dio.get(
    ApiConstants.userTickets,
    queryParameters: {
      'id': userId,
    },
  );

  if (response.statusCode == 200 && response.data is List) {
    return (response.data as List)
        .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  return [];
}

  Future<TicketModel> getTicketDetail(int bookingId) async {
    final response =
        await _client.dio.get('${ApiConstants.ticketDetail}/$bookingId');
    if (response.statusCode == 200 && response.data != null) {
      return TicketModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Không tìm thấy thông tin vé');
  }
}

class UserRemoteDataSource {
  final DioClient _client;

  UserRemoteDataSource(this._client);

  Future<UserModel> getUserInfo() async {
    final userId = await _client.storageService.getUserIdFromToken();
    if (userId == null) {
      throw const ApiFailure.signIn();
    }
    final response = await _client.dio.get('${ApiConstants.users}/$userId');
    if (response.statusCode == 200 && response.data != null) {
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Không thể lấy thông tin người dùng');
  }

  Future<bool> rateMovie(
      int userId, int movieId, int score, String comment) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.rateMovie,
        options: Options(responseType: ResponseType.plain),
        data: {
          'userId': userId,
          'movieId': movieId,
          'score': score,
          'comment': comment,
        },
      );
      final status = response.statusCode;
      return status != null && status >= 200 && status < 300;
    } catch (_) {
      return false;
    }
  }

  Future<List<RatingModel>> getMovieRatings(int movieId) async {
    try {
      final response =
          await _client.dio.get('${ApiConstants.movieRatings}/$movieId');
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => RatingModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
