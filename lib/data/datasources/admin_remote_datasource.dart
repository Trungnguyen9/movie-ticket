import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/revenue_model.dart';

class AdminRemoteDataSource {
  final DioClient _client;

  AdminRemoteDataSource(this._client);

  Future<List<RevenueModel>> getDailyRevenue(String from, String to) async {
    final response = await _client.dio.get(
      '${ApiConstants.adminRevenueDaily}/$from/$to',
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => RevenueModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<String> addMovie(Map<String, dynamic> movieDto) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.adminAddMovie,
        data: movieDto,
      );
      return response.data?.toString() ?? 'Thêm phim mới thành công';
    } on DioException catch (e) {
      throw Exception(e.response?.data?.toString() ?? 'Thêm phim mới thất bại');
    }
  }

  Future<String> updateMovie(int movieId, Map<String, dynamic> updateDto) async {
    try {
      final response = await _client.dio.put(
        '${ApiConstants.adminUpdateMovie}/$movieId',
        data: updateDto,
      );
      return response.data?.toString() ?? 'Cập nhật thành công';
    } on DioException catch (e) {
      throw Exception(e.response?.data?.toString() ?? 'Cập nhật phim thất bại');
    }
  }

  Future<String> deleteMovie(int movieId) async {
    try {
      final response = await _client.dio.post(
        '${ApiConstants.adminDeleteMovie}/$movieId',
      );
      return response.data?.toString() ?? 'Xóa phim thành công';
    } on DioException catch (e) {
      throw Exception(e.response?.data?.toString() ?? 'Xóa phim thất bại');
    }
  }

  Future<String> scheduleShowtimes({
    required String fromDate,
    required String toDate,
    required String dailyStart,
    required String dailyEnd,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.adminSchedule,
        data: {
          'fromDate': fromDate,
          'toDate': toDate,
          'dailyStart': dailyStart,
          'dailyEnd': dailyEnd,
        },
      );
      return response.data?.toString() ?? 'Lên lịch chiếu thành công';
    } on DioException catch (e) {
      throw Exception(e.response?.data?.toString() ?? 'Lên lịch chiếu thất bại');
    }
  }

  Future<String> scheduleByMovie({
    required int movieId,
    required String fromDate,
    required String toDate,
    required String dailyStart,
    required String dailyEnd,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.adminScheduleMovie,
        data: {
          'movieId': movieId,
          'fromDate': fromDate,
          'toDate': toDate,
          'dailyStart': dailyStart,
          'dailyEnd': dailyEnd,
        },
      );
      return response.data?.toString() ?? 'Lên lịch chiếu thành công';
    } on DioException catch (e) {
      throw Exception(e.response?.data?.toString() ?? 'Lên lịch chiếu thất bại');
    }
  }

  // Future<int> countPaidSeats(int showtimeId) async {
  //   try {
  //     final response = await _client.dio.get(
  //       '${ApiConstants.adminCountSeat}/$showtimeId',
  //     );
  //     if (response.statusCode == 200) {
  //       return (response.data as num?)?.toInt() ?? 0;
  //     }
  //   } catch (_) {}
  //   return 0;
  // }
  Future<int> countPaidSeats(int showtimeId) async {
  final response = await _client.dio.get(
    '${ApiConstants.adminCountSeat}/$showtimeId',
  );

  if (response.statusCode == 200) {
    return (response.data as num).toInt();
  }

  throw Exception('Không thể tải số ghế đã thanh toán');
}
}

