import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/cinema_button.dart';
import '../../../../core/widgets/cinema_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/admin_provider.dart';
import 'widgets/admin_scaffold.dart';

class AdminMovieManageScreen extends ConsumerStatefulWidget {
  const AdminMovieManageScreen({super.key});

  @override
  ConsumerState<AdminMovieManageScreen> createState() =>
      _AdminMovieManageScreenState();
}

class _AdminMovieManageScreenState
    extends ConsumerState<AdminMovieManageScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminMovieProvider);

    return AdminScaffold(
      title: 'Quản Lý Phim',
      body: Column(
        children: [
          Container(
            color: CinemaColors.surface,
            child: TabBar(
              controller: _tabController,
              indicatorColor: CinemaColors.primary,
              labelColor: CinemaColors.primaryLight,
              unselectedLabelColor: CinemaColors.textMuted,
              tabs: const [
                Tab(text: 'Danh sách phim'),
                Tab(text: 'Thêm phim'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Column(
                  children: [
                    if (state.categories.isNotEmpty)
                      SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          children: [
                            ChoiceChip(
                              label: const Text('Tất cả'),
                              selected: state.selectedCategoryId == null,
                              onSelected: (_) => ref
                                  .read(adminMovieProvider.notifier)
                                  .filterByCategory(null),
                            ),
                            const SizedBox(width: 8),
                            ...state.categories.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(c.name),
                                  selected: state.selectedCategoryId == c.id,
                                  onSelected: (_) => ref
                                      .read(adminMovieProvider.notifier)
                                      .filterByCategory(c.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: CinemaTextField(
                        controller: _searchController,
                        label: 'Tìm kiếm phim',
                        hint: 'Nhập tên phim...',
                        prefixIcon: Icons.search,
                        onChanged: (q) =>
                            ref.read(adminMovieProvider.notifier).search(q),
                      ),
                    ),
                    Expanded(
                      child: state.isLoading && state.movies.isEmpty
                          ? const CinemaLoadingView(
                              message: 'Đang tải danh sách phim...')
                          : state.movies.isEmpty
                              ? const CinemaEmptyView(
                                  message: 'Không có phim nào')
                              : RefreshIndicator(
                                  onRefresh: () => ref
                                      .read(adminMovieProvider.notifier)
                                      .loadAll(),
                                  child: ListView.builder(
                                    padding: const EdgeInsets.all(12),
                                    itemCount: state.movies.length,
                                    itemBuilder: (ctx, idx) {
                                      final movie = state.movies[idx];
                                      return Card(
                                        color: CinemaColors.surface,
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: CinemaRadius.mdAll,
                                          side: const BorderSide(
                                              color: CinemaColors.border),
                                        ),
                                        child: ListTile(
                                          onTap: () {
                                            if (movie.id != null) {
                                              context.push(
                                                  '/admin/movie/${movie.id}');
                                            }
                                          },
                                          leading: ClipRRect(
                                            borderRadius: CinemaRadius.smAll,
                                            child: CachedNetworkImage(
                                              imageUrl: movie.poster,
                                              width: 48,
                                              height: 68,
                                              fit: BoxFit.cover,
                                              errorWidget: (_, __, ___) =>
                                                  const Icon(Icons.movie,
                                                      color: CinemaColors
                                                          .textMuted),
                                            ),
                                          ),
                                          title: Text(
                                            movie.title,
                                            style: CinemaTypography.condensed(
                                              color: CinemaColors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '${movie.duration} phút • ${movie.director}',
                                            style: CinemaTypography.condensed(
                                              color: CinemaColors.textMuted,
                                              fontSize: 12,
                                            ),
                                          ),
                                          trailing: const Icon(
                                            Icons.chevron_right,
                                            color: CinemaColors.textMuted,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                    ),
                  ],
                ),
                _NewMovieForm(
                  onCreated: () {
                    _tabController.animateTo(0);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewMovieForm extends ConsumerStatefulWidget {
  final VoidCallback onCreated;

  const _NewMovieForm({required this.onCreated});

  @override
  ConsumerState<_NewMovieForm> createState() => _NewMovieFormState();
}

class _NewMovieFormState extends ConsumerState<_NewMovieForm> {
  final _titleCtrl = TextEditingController();
  final _desCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _posterCtrl = TextEditingController();
  final _castCtrl = TextEditingController();
  final _directorCtrl = TextEditingController();
  final _trailerCtrl = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  int _selectedCateId = 1;
  int _selectedGenreId = 1;
  bool _submitting = false;

  static const _genres = [
    {'id': 1, 'name': 'Hành động'},
    {'id': 2, 'name': 'Kinh dị'},
    {'id': 3, 'name': 'Hài hước'},
    {'id': 4, 'name': 'Tình cảm'},
    {'id': 5, 'name': 'Gia đình'},
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _desCtrl.dispose();
    _durationCtrl.dispose();
    _posterCtrl.dispose();
    _castCtrl.dispose();
    _directorCtrl.dispose();
    _trailerCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    final dur = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    final poster = _posterCtrl.text.trim();
    if (_titleCtrl.text.trim().isEmpty || dur <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tên phim và thời lượng hợp lệ'),
          backgroundColor: CinemaColors.error,
        ),
      );
      return;
    }
    if (poster.isNotEmpty &&
        !(poster.startsWith('http://') || poster.startsWith('https://'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL ảnh poster phải bắt đầu bằng http:// hoặc https://'),
          backgroundColor: CinemaColors.error,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final categories = ref.read(adminMovieProvider).categories;
    final cateObj = categories.where((c) => c.id == _selectedCateId).firstOrNull;
    final genreObj = _genres.firstWhere((g) => g['id'] == _selectedGenreId);

    final dto = {
      'id': 0,
      'title': _titleCtrl.text.trim(),
      'des': _desCtrl.text.trim(),
      'duration': dur,
      'poster': poster,
      'cast': _castCtrl.text.trim(),
      'director': _directorCtrl.text.trim(),
      'trailer': _trailerCtrl.text.trim(),
      'rating': 0.0,
      'startDate': _fmt(_startDate),
      'endDate': _fmt(_endDate),
      'category': {'id': _selectedCateId, 'name': cateObj?.name ?? 'Đang chiếu'},
      'genre': {'id': genreObj['id'], 'name': genreObj['name']},
    };

    final ok = await ref.read(adminMovieProvider.notifier).addMovie(dto);
    if (mounted) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Thêm phim thành công' : 'Thêm phim thất bại'),
          backgroundColor: ok ? CinemaColors.success : CinemaColors.error,
        ),
      );
      if (ok) {
        _titleCtrl.clear();
        _desCtrl.clear();
        _durationCtrl.clear();
        _posterCtrl.clear();
        _castCtrl.clear();
        _directorCtrl.clear();
        _trailerCtrl.clear();
        widget.onCreated();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminMovieProvider).categories;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CinemaTextField(
          controller: _titleCtrl,
          label: 'Tên phim',
          prefixIcon: Icons.video_library_outlined,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _desCtrl,
          label: 'Mô tả',
          prefixIcon: Icons.description_outlined,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _durationCtrl,
          label: 'Thời lượng (phút)',
          keyboardType: TextInputType.number,
          prefixIcon: Icons.timer_outlined,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _posterCtrl,
          label: 'URL ảnh poster (https://...)',
          prefixIcon: Icons.image_outlined,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _castCtrl,
          label: 'Diễn viên',
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _directorCtrl,
          label: 'Đạo diễn',
          prefixIcon: Icons.person_pin_outlined,
        ),
        const SizedBox(height: 12),
        CinemaTextField(
          controller: _trailerCtrl,
          label: 'Trailer URL',
          prefixIcon: Icons.play_circle_outline,
        ),
        const SizedBox(height: 12),
        if (categories.isNotEmpty)
          DropdownButtonFormField<int>(
            initialValue: categories.any((c) => c.id == _selectedCateId)
                ? _selectedCateId
                : categories.first.id,
            dropdownColor: CinemaColors.surface,
            decoration: const InputDecoration(labelText: 'Danh mục'),
            items: categories
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedCateId = val);
            },
          ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _selectedGenreId,
          dropdownColor: CinemaColors.surface,
          decoration: const InputDecoration(labelText: 'Thể loại'),
          items: _genres
              .map((g) => DropdownMenuItem(
                    value: g['id'] as int,
                    child: Text(g['name'] as String),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedGenreId = val);
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text('Từ: ${_fmt(_startDate)}'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _startDate = picked);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text('Đến: ${_fmt(_endDate)}'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _endDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _endDate = picked);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        CinemaButton(
          text: 'THÊM PHIM',
          isLoading: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}

