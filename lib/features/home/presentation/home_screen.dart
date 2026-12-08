import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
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
      body: RefreshIndicator(
        color: CinemaColors.primary,
        backgroundColor: CinemaColors.surface,
        onRefresh: () => ref.read(homeStateProvider.notifier).loadInitialData(),
        child: CustomScrollView(
          slivers: [
            // Navy Dark Brand Header + Search Bar
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  color: CinemaColors.navyDark,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: CinemaColors.primary,
                                    borderRadius: CinemaRadius.smAll,
                                  ),
                                  child: const Icon(
                                    Icons.movie_filter_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CINEMA TICKET',
                                      style: CinemaTypography.condensed(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    Text(
                                      'Đặt vé nhanh • Trải nghiệm rạp chuẩn',
                                      style: CinemaTypography.condensed(
                                        color: CinemaColors.navyPale,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: 'Vé của tôi',
                              style: IconButton.styleFrom(
                                backgroundColor: CinemaColors.navyMid,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 20),
                              onPressed: () => context.go('/tickets'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Search Bar
                        Container(
                          decoration: BoxDecoration(
                            color: CinemaColors.surface,
                            borderRadius: CinemaRadius.mdAll,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            style: CinemaTypography.condensed(
                              color: CinemaColors.textPrimary,
                              fontSize: 15,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Tìm kiếm phim, thể loại, diễn viên...',
                              hintStyle: CinemaTypography.condensed(
                                color: CinemaColors.textMuted,
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: CinemaColors.navyLight,
                                size: 22,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: CinemaColors.navyLight,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        ref
                                            .read(homeStateProvider.notifier)
                                            .search('');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
// Carousel Banner
            if (_searchController.text.isEmpty && state.movies.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: _buildBannerCarousel(state.movies),
                ),
              ),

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
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: CinemaColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _searchController.text.isNotEmpty
                              ? 'Kết quả tìm kiếm (${state.movies.length})'
                              : (state.selectedCategoryId == null
                                  ? 'Phim Đang Chiếu'
                                  : 'Theo Thể Loại'),
                          style: CinemaTypography.condensed(
                            color: CinemaColors.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (state.selectedCategoryId != null ||
                        _searchController.text.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(homeStateProvider.notifier)
                              .selectCategory(null);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Xem tất cả',
                          style: CinemaTypography.condensed(
                            color: CinemaColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
                  failure: state.error!,
                  onRetry: () =>
                      ref.read(homeStateProvider.notifier).loadInitialData(),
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
            // Main Grid / States
            if (state.isLoading)
              const SliverToBoxAdapter(
                child: CinemaMovieGridSkeleton(),
              )
            else if (state.error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: CinemaErrorView(
                  failure: state.error!,
                  onRetry: () {
                    ref.read(homeStateProvider.notifier).loadInitialData();
                  },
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
                    childAspectRatio: 0.60,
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
    );
  }

  Widget _buildBannerCarousel(List<MovieModel> movies) {
    final bannerMovies = movies.take(5).toList();

    return Column(
      children: [
        SizedBox(
          height: 196,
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
                    borderRadius: CinemaRadius.lgAll,
                    boxShadow: [
                      BoxShadow(
                        color: CinemaColors.navyDark.withValues(alpha: 0.14),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: movie.poster,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: CinemaColors.navyDark),
                        errorWidget: (_, __, ___) => Container(
                          color: CinemaColors.navyDark,
                          child: const Icon(Icons.movie_outlined,
                              color: Colors.white54, size: 40),
                        ),
                      ),
                      // Navy gradient overlay for crisp text contrast
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            stops: const [0.0, 0.55, 1.0],
                            colors: [
                              CinemaColors.navyDark.withValues(alpha: 0.94),
                              CinemaColors.navyDark.withValues(alpha: 0.45),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Featured pill top-left
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: CinemaColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'NỔI BẬT',
                            style: CinemaTypography.condensed(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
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
                                    style: CinemaTypography.condensed(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: CinemaColors.warning,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        (movie.avg > 0 ? movie.avg : 8.5)
                                            .toStringAsFixed(1),
                                        style: CinemaTypography.condensed(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${movie.duration} phút',
                                        style: CinemaTypography.condensed(
                                          color: CinemaColors.navyPale,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: CinemaColors.primary,
                                borderRadius: CinemaRadius.smAll,
                              ),
                              child: Text(
                                'ĐẶT VÉ',
                                style: CinemaTypography.condensed(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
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
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isSelected ? 22 : 7,
              height: 6,
              decoration: BoxDecoration(
                color:
                    isSelected ? CinemaColors.primary : CinemaColors.navyPale,
                borderRadius: CinemaRadius.pillAll,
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
              onTap: () =>
                  ref.read(homeStateProvider.notifier).selectCategory(null),
            );
          }
          final cate = state.categories[index - 1];
          final isSelected = state.selectedCategoryId == cate.id;
          return _buildChip(
            label: cate.name,
            isSelected: isSelected,
            onTap: () =>
                ref.read(homeStateProvider.notifier).selectCategory(cate.id),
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
          borderRadius: CinemaRadius.pillAll,
          border: Border.all(
            color: isSelected ? CinemaColors.primary : CinemaColors.border,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.condensed(
            color: isSelected ? Colors.white : CinemaColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
