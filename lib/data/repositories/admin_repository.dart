import '../datasources/admin_remote_datasource.dart';
import '../models/revenue_model.dart';

class AdminRepository {
  final AdminRemoteDataSource _remoteDataSource;

  AdminRepository(this._remoteDataSource);

  Future<List<RevenueModel>> getDailyRevenue(String from, String to) =>
      _remoteDataSource.getDailyRevenue(from, to);

  Future<String> addMovie(Map<String, dynamic> movieDto) =>
      _remoteDataSource.addMovie(movieDto);

  Future<String> updateMovie(int movieId, Map<String, dynamic> updateDto) =>
      _remoteDataSource.updateMovie(movieId, updateDto);

  Future<String> deleteMovie(int movieId) =>
      _remoteDataSource.deleteMovie(movieId);

  Future<String> scheduleShowtimes({
    required String fromDate,
    required String toDate,
    required String dailyStart,
    required String dailyEnd,
  }) =>
      _remoteDataSource.scheduleShowtimes(
        fromDate: fromDate,
        toDate: toDate,
        dailyStart: dailyStart,
        dailyEnd: dailyEnd,
      );

  Future<String> scheduleByMovie({
    required int movieId,
    required String fromDate,
    required String toDate,
    required String dailyStart,
    required String dailyEnd,
  }) =>
      _remoteDataSource.scheduleByMovie(
        movieId: movieId,
        fromDate: fromDate,
        toDate: toDate,
        dailyStart: dailyStart,
        dailyEnd: dailyEnd,
      );

  Future<int> countPaidSeats(int showtimeId) =>
      _remoteDataSource.countPaidSeats(showtimeId);
}

