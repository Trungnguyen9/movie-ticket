import '../datasources/booking_remote_datasource.dart';
import '../models/ticket_model.dart';

class BookingRepository {
  final BookingRemoteDataSource _remoteDataSource;

  BookingRepository(this._remoteDataSource);

  Future<BookingResponseModel> bookTicket(
          int showtimeId, List<int> seatIds) =>
      _remoteDataSource.bookTicket(showtimeId, seatIds);

  Future<int> getBookingState(int bookingId) =>
      _remoteDataSource.getBookingState(bookingId);

  Future<bool> cancelBooking(int bookingId) =>
      _remoteDataSource.cancelBooking(bookingId);
}

