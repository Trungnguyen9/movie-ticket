import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/network/api_failure.dart';
import '../../../data/datasources/showtime_remote_datasource.dart';
import '../../../data/datasources/ticket_remote_datasource.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/showtime_model.dart';
import '../../../data/models/ticket_model.dart';
import '../../../data/repositories/movie_repository.dart';
import '../../../data/repositories/showtime_repository.dart';
import '../../../data/repositories/ticket_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

final showtimeRepositoryProvider = Provider<ShowtimeRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return ShowtimeRepository(ShowtimeRemoteDataSource(client));
});

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return TicketRepository(
    TicketRemoteDataSource(client),
    UserRemoteDataSource(client),
  );
});

class MovieDetailState {
  final bool isLoading;
  final MovieModel? movie;
  final List<DateTime> availableDates;
  final DateTime selectedDate;
  final List<ShowtimeModel> showtimes;
  final ShowtimeModel? selectedShowtime;
  final List<RatingModel> ratings;
  final bool isSubmittingRating;
  final ApiFailure? error;

  MovieDetailState({
    this.isLoading = false,
    this.movie,
    List<DateTime>? availableDates,
    DateTime? selectedDate,
    this.showtimes = const [],
    this.selectedShowtime,
    this.ratings = const [],
    this.isSubmittingRating = false,
    this.error,
  })  : availableDates = availableDates ??
            List.generate(
              7,
              (i) => DateTime.now().add(Duration(days: i)),
            ),
        selectedDate = selectedDate ?? DateTime.now();

  MovieDetailState copyWith({
    bool? isLoading,
    MovieModel? movie,
    List<DateTime>? availableDates,
    DateTime? selectedDate,
    List<ShowtimeModel>? showtimes,
    ShowtimeModel? selectedShowtime,
    bool clearSelectedShowtime = false,
    List<RatingModel>? ratings,
    bool? isSubmittingRating,
    ApiFailure? error,
  }) {
    return MovieDetailState(
      isLoading: isLoading ?? this.isLoading,
      movie: movie ?? this.movie,
      availableDates: availableDates ?? this.availableDates,
      selectedDate: selectedDate ?? this.selectedDate,
      showtimes: showtimes ?? this.showtimes,
      selectedShowtime: clearSelectedShowtime
          ? null
          : (selectedShowtime ?? this.selectedShowtime),
      ratings: ratings ?? this.ratings,
      isSubmittingRating: isSubmittingRating ?? this.isSubmittingRating,
      error: error,
    );
  }
}

class MovieDetailNotifier extends StateNotifier<MovieDetailState> {
  final int movieId;
  final MovieRepository _movieRepo;
  final ShowtimeRepository _showtimeRepo;
  final TicketRepository _ticketRepo;
  final SecureStorageService _storage;

  MovieDetailNotifier(
    this.movieId,
    this._movieRepo,
    this._showtimeRepo,
    this._ticketRepo,
    this._storage,
  ) : super(MovieDetailState()) {
    loadDetails();
  }

  Future<void> loadDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final movie = await _movieRepo.getMovieDetail(movieId);
      final ratings = await _ticketRepo.getMovieRatings(movieId);

      state = state.copyWith(
        movie: movie,
        ratings: ratings,
      );

      await loadShowtimes(state.selectedDate);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e),
      );
    }
  }

  Future<void> loadShowtimes(DateTime date) async {
    state = state.copyWith(
      selectedDate: date,
      clearSelectedShowtime: true,
      isLoading: true,
    );

    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    try {
      final showtimes =
          await _showtimeRepo.getShowtimesByMovieAndDate(movieId, dateStr);

      state = state.copyWith(
        isLoading: false,
        showtimes: showtimes,
        selectedShowtime: showtimes.isNotEmpty ? showtimes.first : null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        showtimes: [],
        clearSelectedShowtime: true,
        error: ApiFailure.from(e),
      );
    }
  }

  void selectShowtime(ShowtimeModel showtime) {
    state = state.copyWith(selectedShowtime: showtime);
  }

  Future<bool> submitRating(double score, String comment) async {
    if (state.isSubmittingRating) return false;
    state = state.copyWith(isSubmittingRating: true);
    try {
      final userId = await _storage.getUserIdFromToken();
      if (userId == null) return false;
      final roundedScore = score.round();
      final text = comment.trim();
      final saved = await _ticketRepo.rateMovie(userId, movieId, roundedScore, text);
      if (!saved || !mounted) return saved;

      final newRating = RatingModel(
        id: userId,
        userName: 'Bạn',
        score: roundedScore.toDouble(),
        comment: text,
      );
      bool matchesSubmission(RatingModel rating) =>
          rating.id == userId &&
          rating.score == roundedScore &&
          rating.comment.trim() == text;
      final previousMatches = state.ratings.where(matchesSubmission).length;
      state = state.copyWith(ratings: [newRating, ...state.ratings], error: state.error);

      final ratings = await _ticketRepo.getMovieRatings(movieId);
      if (mounted && ratings.where(matchesSubmission).length > previousMatches) {
        final index = ratings.indexWhere(matchesSubmission);
        state = state.copyWith(
          ratings: [ratings[index], ...ratings.take(index), ...ratings.skip(index + 1)],
          error: state.error,
        );
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) {
        state = state.copyWith(isSubmittingRating: false, error: state.error);
      }
    }
  }
}

final movieDetailProvider = StateNotifierProvider.autoDispose
    .family<MovieDetailNotifier, MovieDetailState, int>((ref, movieId) {
  final movieRepo = ref.watch(movieRepositoryProvider);
  final showtimeRepo = ref.watch(showtimeRepositoryProvider);
  final ticketRepo = ref.watch(ticketRepositoryProvider);
  final storage = ref.watch(secureStorageProvider);
  return MovieDetailNotifier(
      movieId, movieRepo, showtimeRepo, ticketRepo, storage);
});
