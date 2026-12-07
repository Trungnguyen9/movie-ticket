import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/showtime_model.dart';

class ShowtimeRemoteDataSource {
  final DioClient _client;

  ShowtimeRemoteDataSource(this._client);

  Future<List<String>> getShowtimeDates(int movieId) async {
    final response = await _client.dio.get(
      ApiConstants.showtimeDates,
      queryParameters: {'movieId': movieId},
    );
    if (response.statusCode == 200 && response.data is Map) {
      final dates = response.data['availDate'];
      if (dates is List) {
        return dates.map((e) => e.toString()).toList();
      }
    }
    return [];
  }

  Future<List<ShowtimeModel>> getShowtimesByMovieAndDate(
      int movieId, String date) async {
    final response = await _client.dio.get(
      '${ApiConstants.showtimesByMovieAndDate}/$movieId/$date',
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => ShowtimeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<ShowtimeModel> getShowtimeDetail(int showtimeId) async {
    final response = await _client.dio.get(
      '${ApiConstants.showtimeDetail}/$showtimeId',
    );
    if (response.statusCode == 200 && response.data != null) {
      return ShowtimeModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Không tìm thấy suất chiếu');
  }
}
