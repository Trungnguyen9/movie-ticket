import '../datasources/seat_remote_datasource.dart';
import '../models/seat_model.dart';

class SeatRepository {
  final SeatRemoteDataSource _remoteDataSource;

  SeatRepository(this._remoteDataSource);

  Future<List<SeatModel>> getSeats(int showtimeId, int userId) =>
      _remoteDataSource.getSeats(showtimeId, userId);

  Future<bool> holdSeat(int showtimeId, int seatId, int userId) =>
      _remoteDataSource.holdSeat(showtimeId, seatId, userId);

  Future<bool> cancelHoldSeat(int showtimeId, int seatId, int userId) =>
      _remoteDataSource.cancelHoldSeat(showtimeId, seatId, userId);
}
