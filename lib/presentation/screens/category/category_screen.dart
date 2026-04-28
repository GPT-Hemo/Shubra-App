import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/place_card.dart';
import '../../../core/widgets/shimmer_widget.dart';
import '../../../domain/entities/category.dart';
import '../../providers/app_providers.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  const CategoryScreen({super.key, this.categoryId});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedDistrict;
  bool _listView = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categoryId;
    if (_selectedCategory != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(placesFilterProvider.notifier).state =
            ref.read(placesFilterProvider).copyWith(categoryId: _selectedCategory);
      });
    }
  }

  Map<String, dynamic>? get _currentCategory => DefaultCategories.data.firstWhere(
        (c) => c['id'] == _selectedCategory,
        orElse: () => <String, dynamic>{},
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _selectedCategory != null ? (_currentCategory?['name'] ?? 'الأقسام') : 'الأقسام',
          style: AppTextStyles.titleLarge,
        ),
        actions: [
          IconButton(
            icon: Icon(_listView ? Icons.grid_view : Icons.list, color: AppColors.textPrimary),
            onPressed: () => setState(() => _listView = !_listView),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),
          if (_selectedCategory != null) _buildSubcategories(),
          _buildDistrictFilter(),
          const Divider(height: 1, color: AppColors.border),
          Expanded(child: _buildPlacesList()),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: DefaultCategories.data.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return _catTab(null, '🏠', 'الكل');
          }
          final c = DefaultCategories.data[i - 1];
          return _catTab(c['id'] as String, c['icon'] as String, c['name'] as String);
        },
      ),
    );
  }

  Widget _catTab(String? id, String icon, String name) {
    final selected = _selectedCategory == id;
    final color = id != null
        ? Color(DefaultCategories.data.firstWhere((c) => c['id'] == id, orElse: () => {'colorHex': 0xFFFF6B00})['colorHex'] as int)
        : AppColors.orange;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = id;
          _selectedSubcategory = null;
        });
        ref.read(placesFilterProvider.notifier).state =
            ref.read(placesFilterProvider).copyWith(categoryId: id);
      },
      child: Container(
        margin: const EdgeInsets.only(left: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              name,
              style: TextStyle(
                fontSize: 10,
                fontFamily: 'Cairo',
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubcategories() {
    final subs = _currentCategory?['subcategories'] as List<dynamic>? ?? [];
    if (subs.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _subChip(null, 'الكل'),
          ...subs.map((s) => _subChip(s as String, s as String)),
        ],
      ),
    );
  }

  Widget _subChip(String? value, String label) {
    final selected = _selectedSubcategory == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedSubcategory = value),
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.orange.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.orange : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Cairo',
            color: selected ? AppColors.orange : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildDistrictFilter() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _districtChip(null, 'كل المناطق'),
          ...AppShobra.districts.take(8).map((d) => _districtChip(d, d)),
        ],
      ),
    );
  }

  Widget _districtChip(String? value, String label) {
    final selected = _selectedDistrict == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedDistrict = value);
        ref.read(placesFilterProvider.notifier).state =
            ref.read(placesFilterProvider).copyWith(district: value);
      },
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.blue : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Cairo',
            color: selected ? AppColors.blue : AppColors.textHint,
          ),
        ),
      ),
    );
  }

  Widget _buildPlacesList() {
    final places = ref.watch(filteredPlacesProvider);
    final favIds = ref.watch(favoriteIdsProvider).value ?? [];

    return places.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🏪', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text('لا توجد أماكن في هذا القسم', style: AppTextStyles.titleSmall),
                const SizedBox(height: 4),
                Text('كن أول من يضيف مكاناً!', style: AppTextStyles.bodySmall),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.push(AppRoutes.addPlace),
                  child: const Text('أضف مكاناً'),
                ),
              ],
            ),
          );
        }
        if (_listView) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              return PlaceCardHorizontal(
                place: p,
                isFavorite: favIds.contains(p.id),
                onTap: () => context.push('${AppRoutes.placeDetail}/${p.id}'),
                onFavorite: () => _toggleFav(ref, p.id),
              );
            },
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final p = list[i];
            return PlaceCard(
              place: p,
              isFavorite: favIds.contains(p.id),
              onTap: () => context.push('${AppRoutes.placeDetail}/${p.id}'),
              onFavorite: () => _toggleFav(ref, p.id),
            );
          },
        );
      },
      loading: () => _listView
          ? ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 5,
              itemBuilder: (_, __) => const HorizontalCardShimmer(),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: 6,
              itemBuilder: (_, __) => const PlaceCardShimmer(),
            ),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }

  void _toggleFav(WidgetRef ref, String id) {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    ref.read(placeRepositoryProvider).toggleFavorite(user.id, id).then((_) {
      ref.invalidate(favoriteIdsProvider);
    });
  }
}
