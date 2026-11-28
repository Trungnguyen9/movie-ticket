import '../datasources/movie_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/movie_model.dart';

class MovieRepository {
  final MovieRemoteDataSource _remoteDataSource;

  MovieRepository(this._remoteDataSource);

  Future<List<MovieModel>> getMovies() => _remoteDataSource.getMovies();

  Future<MovieModel> getMovieDetail(int id) =>
      _remoteDataSource.getMovieDetail(id);

  Future<List<MovieModel>> getMoviesByCategory(int categoryId) =>
      _remoteDataSource.getMoviesByCategory(categoryId);

  Future<List<MovieModel>> searchMovies(String query) =>
      _remoteDataSource.searchMovies(query);

  Future<List<CategoryModel>> getCategories() =>
      _remoteDataSource.getCategories();
}

