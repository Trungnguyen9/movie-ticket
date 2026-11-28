import '../datasources/ticket_remote_datasource.dart';
import '../models/ticket_model.dart';
import '../models/user_model.dart';

class TicketRepository {
  final TicketRemoteDataSource _remoteDataSource;
  final UserRemoteDataSource _userRemoteDataSource;

  TicketRepository(this._remoteDataSource, this._userRemoteDataSource);

  Future<List<TicketModel>> getUserTickets() =>
      _remoteDataSource.getUserTickets();

  Future<TicketModel> getTicketDetail(int id) =>
      _remoteDataSource.getTicketDetail(id);

  Future<UserModel> getUserInfo() => _userRemoteDataSource.getUserInfo();

  Future<bool> rateMovie(int movieId, double score, String comment) =>
      _userRemoteDataSource.rateMovie(movieId, score, comment);

  Future<List<RatingModel>> getMovieRatings(int movieId) =>
      _userRemoteDataSource.getMovieRatings(movieId);
}

