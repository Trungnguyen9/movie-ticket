import '../datasources/seat_remote_datasource.dart';
import '../models/seat_model.dart';

class SeatRepository {
  final SeatRemoteDataSource _remoteDataSource;

  SeatRepository(this._remoteDataSource);

  Future<List<SeatModel>> getSeats(int auditoriumId, int showtimeId) =>
      _remoteDataSource.getSeats(auditoriumId, showtimeId);

  Future<bool> holdSeat(int showtimeId, List<int> seatIds) =>
      _remoteDataSource.holdSeat(showtimeId, seatIds);

  Future<bool> cancelHoldSeat(int showtimeId, List<int> seatIds) =>
      _remoteDataSource.cancelHoldSeat(showtimeId, seatIds);
}

