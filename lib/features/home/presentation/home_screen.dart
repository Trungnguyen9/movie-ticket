import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/cinema_bottom_bar.dart';
import '../../../core/widgets/cinema_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/movie_model.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _pageController = PageController();
  Timer? _carouselTimer;
  int _currentBannerPage = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _startBannerAutoSlide();
  }

  void _startBannerAutoSlide() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        final movies = ref.read(homeStateProvider).movies;
        if (movies.isNotEmpty) {
          final bannerCount = movies.length > 5 ? 5 : movies.length;
          final nextPage = (_currentBannerPage + 1) % bannerCount;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _debounceTimer?.cancel();
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      ref.read(homeStateProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeStateProvider);

    return Scaffold(
      backgroundColor: CinemaColors.background,
      bottomNavigationBar: CinemaBottomBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) context.go('/tickets');
          if (index == 2) context.go('/profile');
        },
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: CinemaColors.primary,
          backgroundColor: CinemaColors.surface,
          onRefresh: () => ref.read(homeStateProvider.notifier).loadInitialData(),
          child: CustomScrollView(
            slivers: [
              // Brand App Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: CinemaColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.movie, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CINEMA TICKET',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                'Khám phá phim rạp đỉnh cao',
                                style: TextStyle(
                                  color: CinemaColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.confirmation_number_outlined, color: Colors.white),
                        onPressed: () => context.go('/tickets'),
                      ),
                    ],
                  ),
                ),
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: CinemaColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CinemaColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm phim, diễn viên...',
                        hintStyle: const TextStyle(color: CinemaColors.textMuted, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: CinemaColors.textMuted, size: 22),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: CinemaColors.textMuted, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(homeStateProvider.notifier).search('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ),
              ),

              // Carousel Banner (shown when not searching)
              if (_searchController.text.isEmpty && state.movies.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: _buildBannerCarousel(state.movies),
                  ),
                ),
              ],

              // Category Filter Chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: _buildCategoryList(state),
                ),
              ),

              // Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _searchController.text.isNotEmpty
                            ? 'Kết quả tìm kiếm (${state.movies.length})'
                            : (state.selectedCategoryId == null
                                ? 'Phim Đang Chiếu'
                                : 'Danh Mục Đã Chọn'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (state.selectedCategoryId != null || _searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            ref.read(homeStateProvider.notifier).selectCategory(null);
                          },
                          child: const Text(
                            'Xem tất cả',
                            style: TextStyle(
                              color: CinemaColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Main Grid / States
              if (state.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: CinemaLoadingView(message: 'Đang tải danh sách phim...'),
                )
              else if (state.error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: CinemaErrorView(
                    message: state.error!,
                    onRetry: () => ref.read(homeStateProvider.notifier).loadInitialData(),
                  ),
                )
              else if (state.movies.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: CinemaEmptyView(
                    message: 'Không tìm thấy phim nào phù hợp.',
                    icon: Icons.movie_outlined,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final movie = state.movies[index];
                        return CinemaMovieCard(
                          movie: movie,
                          onTap: () {
                            if (movie.id != null) {
                              context.push('/movie/${movie.id}');
                            }
                          },
                        );
                      },
                      childCount: state.movies.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCarousel(List<MovieModel> movies) {
    final bannerMovies = movies.take(5).toList();

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _pageController,
            itemCount: bannerMovies.length,
            onPageChanged: (page) {
              setState(() {
                _currentBannerPage = page;
              });
            },
            itemBuilder: (context, index) {
              final movie = bannerMovies[index];
              return GestureDetector(
                onTap: () {
                  if (movie.id != null) {
                    context.push('/movie/${movie.id}');
                  }
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CinemaColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: movie.poster,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: CinemaColors.surface),
                      ),
                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.9),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Banner Details
                      Positioned(
                        bottom: 14,
                        left: 14,
                        right: 14,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    movie.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: CinemaColors.secondary, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        (movie.avg > 0 ? movie.avg : 8.5).toStringAsFixed(1),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${movie.duration} phút',
                                        style: const TextStyle(
                                          color: CinemaColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: CinemaColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'XEM NGAY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(bannerMovies.length, (index) {
            final isSelected = _currentBannerPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isSelected ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isSelected ? CinemaColors.primary : CinemaColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCategoryList(HomeState state) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: state.categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = state.selectedCategoryId == null;
            return _buildChip(
              label: 'Tất cả',
              isSelected: isSelected,
              onTap: () => ref.read(homeStateProvider.notifier).selectCategory(null),
            );
          }
          final cate = state.categories[index - 1];
          final isSelected = state.selectedCategoryId == cate.id;
          return _buildChip(
            label: cate.name,
            isSelected: isSelected,
            onTap: () => ref.read(homeStateProvider.notifier).selectCategory(cate.id),
          );
        },
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? CinemaColors.primary : CinemaColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? CinemaColors.primary : CinemaColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : CinemaColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

