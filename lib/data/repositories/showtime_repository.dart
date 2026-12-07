import '../datasources/showtime_remote_datasource.dart';
import '../models/showtime_model.dart';

class ShowtimeRepository {
  final ShowtimeRemoteDataSource _remoteDataSource;

  ShowtimeRepository(this._remoteDataSource);

  Future<List<String>> getShowtimeDates(int movieId) =>
      _remoteDataSource.getShowtimeDates(movieId);

  Future<List<ShowtimeModel>> getShowtimesByMovieAndDate(
          int movieId, String date) =>
      _remoteDataSource.getShowtimesByMovieAndDate(movieId, date);

  Future<ShowtimeModel> getShowtimeDetail(int showtimeId) =>
      _remoteDataSource.getShowtimeDetail(showtimeId);
}
