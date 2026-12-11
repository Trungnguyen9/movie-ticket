import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/admin_remote_datasource.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/revenue_model.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/movie_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../../movies/providers/movie_detail_provider.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return AdminRepository(AdminRemoteDataSource(client));
});

// 1. Revenue Provider (Admin HomeScreen)
final adminRevenueProvider =
    FutureProvider.autoDispose<List<RevenueModel>>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  final now = DateTime.now();
  final from = _fmtDate(now.subtract(const Duration(days: 7)));
  final to = _fmtDate(now);
  return await repo.getDailyRevenue(from, to);
});

String _fmtDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// 2. Admin Movie Manage State & Notifier
class AdminMovieState {
  final bool isLoading;
  final List<MovieModel> movies;
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final String? error;

  const AdminMovieState({
    this.isLoading = false,
    this.movies = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.error,
  });

  AdminMovieState copyWith({
    bool? isLoading,
    List<MovieModel>? movies,
    List<CategoryModel>? categories,
    int? selectedCategoryId,
    bool clearCategory = false,
    String? error,
  }) {
    return AdminMovieState(
      isLoading: isLoading ?? this.isLoading,
      movies: movies ?? this.movies,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      error: error,
    );
  }
}

class AdminMovieNotifier extends StateNotifier<AdminMovieState> {
  final MovieRepository _movieRepo;
  final AdminRepository _adminRepo;

  AdminMovieNotifier(this._movieRepo, this._adminRepo)
      : super(const AdminMovieState()) {
    loadAll();
  }

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, error: null, clearCategory: true);
    try {
      final results = await Future.wait([
        _movieRepo.getMovies(),
        _movieRepo.getCategories(),
      ]);
      state = state.copyWith(
        isLoading: false,
        movies: results[0] as List<MovieModel>,
        categories: results[1] as List<CategoryModel>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> filterByCategory(int? cateId) async {
    if (cateId == null || cateId == state.selectedCategoryId) {
      await loadAll();
      return;
    }
    state = state.copyWith(selectedCategoryId: cateId, isLoading: true);
    try {
      final list = await _movieRepo.getMoviesByCategory(cateId);
      state = state.copyWith(isLoading: false, movies: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      await loadAll();
      return;
    }
    state = state.copyWith(isLoading: true, clearCategory: true);
    try {
      final list = await _movieRepo.searchMovies(query.trim());
      state = state.copyWith(isLoading: false, movies: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addMovie(Map<String, dynamic> dto) async {
    try {
      await _adminRepo.addMovie(dto);
      await loadAll();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> updateMovie(int id, Map<String, dynamic> dto) async {
    try {
      await _adminRepo.updateMovie(id, dto);
      await loadAll();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> deleteMovie(int id) async {
    try {
      await _adminRepo.deleteMovie(id);
      state = state.copyWith(
        movies: state.movies.where((m) => m.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }
}

final adminMovieProvider =
    StateNotifierProvider.autoDispose<AdminMovieNotifier, AdminMovieState>(
        (ref) {
  final movieRepo = ref.watch(movieRepositoryProvider);
  final adminRepo = ref.watch(adminRepositoryProvider);
  return AdminMovieNotifier(movieRepo, adminRepo);
});

// 3. Admin Showtimes & Seat Count Providers
final adminShowtimesProvider = FutureProvider.autoDispose
    .family<List<ShowtimeModel>, ({int movieId, String date})>((ref, args) async {
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  return await showtimeRepo.getShowtimesByMovieAndDate(args.movieId, args.date);
});

final adminCountSeatProvider =
    FutureProvider.autoDispose.family<int, int>((ref, showtimeId) async {
  final adminRepo = ref.watch(adminRepositoryProvider);
  return await adminRepo.countPaidSeats(showtimeId);
});

