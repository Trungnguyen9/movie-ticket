import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/movie_model.dart';

class MovieRemoteDataSource {
  final DioClient _client;

  MovieRemoteDataSource(this._client);

  Future<List<MovieModel>> getMovies() async {
    final response = await _client.dio.get(ApiConstants.publicMovies);
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<MovieModel> getMovieDetail(int id) async {
    final response =
        await _client.dio.get('${ApiConstants.publicMovieDetail}/$id');
    if (response.statusCode == 200 && response.data != null) {
      return MovieModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Không tìm thấy thông tin phim');
  }

  Future<List<MovieModel>> getMoviesByCategory(int categoryId) async {
    try {
      final response =
          await _client.dio.get('${ApiConstants.moviesByCategory}/$categoryId');
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      rethrow;
    }
  }

  Future<List<MovieModel>> searchMovies(String query) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.searchMovies,
        queryParameters: {'query': query},
      );
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        return [];
      }
      rethrow;
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.dio.get(ApiConstants.categories);
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
