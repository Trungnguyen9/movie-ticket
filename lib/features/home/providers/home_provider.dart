import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_failure.dart';
import '../../../data/datasources/movie_remote_datasource.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/repositories/movie_repository.dart';
import '../../auth/providers/auth_provider.dart';

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return MovieRepository(MovieRemoteDataSource(client));
});

class HomeState {
  final bool isLoading;
  final List<MovieModel> movies;
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final String searchQuery;
  final ApiFailure? error;

  const HomeState({
    this.isLoading = false,
    this.movies = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.searchQuery = '',
    this.error,
  });

  HomeState copyWith({
    bool? isLoading,
    List<MovieModel>? movies,
    List<CategoryModel>? categories,
    int? selectedCategoryId,
    bool clearCategory = false,
    String? searchQuery,
    ApiFailure? error,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      movies: movies ?? this.movies,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final MovieRepository _repository;

  HomeNotifier(this._repository) : super(const HomeState()) {
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _repository.getMovies(),
        _repository.getCategories(),
      ]);

      state = state.copyWith(
        isLoading: false,
        movies: results[0] as List<MovieModel>,
        categories: results[1] as List<CategoryModel>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e),
      );
    }
  }

  Future<void> selectCategory(int? categoryId) async {
    if (categoryId == state.selectedCategoryId) return;

    if (categoryId == null) {
      state = state.copyWith(clearCategory: true, isLoading: true, error: null);
      try {
        final movies = await _repository.getMovies();
        state = state.copyWith(isLoading: false, movies: movies);
      } catch (e) {
        state = state.copyWith(isLoading: false, error: ApiFailure.from(e));
      }
    } else {
      state = state.copyWith(
        selectedCategoryId: categoryId,
        isLoading: true,
        error: null,
      );
      try {
        final movies = await _repository.getMoviesByCategory(categoryId);
        state = state.copyWith(isLoading: false, movies: movies);
      } catch (e) {
        state = state.copyWith(isLoading: false, error: ApiFailure.from(e));
      }
    }
  }

  Future<void> search(String query) async {
    state = state.copyWith(
      searchQuery: query,
      isLoading: true,
      error: null,
      clearCategory: true,
    );
    try {
      final movies = query.trim().isEmpty
          ? await _repository.getMovies()
          : await _repository.searchMovies(query);
      state = state.copyWith(isLoading: false, movies: movies);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiFailure.from(e));
    }
  }
}

final homeStateProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final repo = ref.watch(movieRepositoryProvider);
  return HomeNotifier(repo);
});

