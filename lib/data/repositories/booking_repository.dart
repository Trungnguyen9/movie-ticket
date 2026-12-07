import '../datasources/booking_remote_datasource.dart';
import '../models/ticket_model.dart';

class BookingRepository {
  final BookingRemoteDataSource _remoteDataSource;

  BookingRepository(this._remoteDataSource);

  Future<BookingResponseModel> bookTicket({
    required int userId,
    required int showtimeId,
    required List<int> seatIds,
    required double total,
  }) =>
      _remoteDataSource.bookTicket(
        userId: userId,
        showtimeId: showtimeId,
        seatIds: seatIds,
        total: total,
      );

  Future<int> getBookingState(int bookingId) =>
      _remoteDataSource.getBookingState(bookingId);

  Future<bool> cancelBooking(int bookingId, int userId) =>
      _remoteDataSource.cancelBooking(bookingId, userId);
}
