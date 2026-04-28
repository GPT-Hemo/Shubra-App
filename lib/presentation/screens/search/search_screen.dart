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

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String? _selectedDistrict;
  double? _minRating;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: _buildSearchField(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _showFilters,
            child: const Text('فلتر', style: TextStyle(color: AppColors.orange, fontFamily: 'Cairo')),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          _buildActiveFilters(),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        hintText: 'ابحث عن أي خدمة...',
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
        border: InputBorder.none,
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18, color: AppColors.textHint),
                onPressed: () {
                  _searchController.clear();
                  ref.read(searchQueryProvider.notifier).state = '';
                },
              )
            : null,
      ),
      onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 44,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('الكل', null),
          ...DefaultCategories.data.map(
            (c) => _filterChip(
              '${c['icon']} ${c['name']}',
              c['id'] as String,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? id) {
    final selected = _selectedCategory == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = id);
        ref.read(placesFilterProvider.notifier).state =
            ref.read(placesFilterProvider).copyWith(categoryId: id);
      },
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.orange : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.orange : AppColors.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    final filters = <Widget>[];
    if (_selectedDistrict != null) {
      filters.add(_activeFilter('📍 $_selectedDistrict', () {
        setState(() => _selectedDistrict = null);
      }));
    }
    if (_minRating != null) {
      filters.add(_activeFilter('⭐ ${_minRating!.toStringAsFixed(0)}+', () {
        setState(() => _minRating = null);
      }));
    }
    if (filters.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(spacing: 8, children: filters),
    );
  }

  Widget _activeFilter(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.orange.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.orange)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 12, color: AppColors.orange),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final query = ref.watch(searchQueryProvider);
    if (query.length < 2) {
      return _buildSuggestions();
    }
    final results = ref.watch(searchResultsProvider);
    return results.when(
      data: (places) {
        if (places.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔍', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text('لا توجد نتائج لـ "$query"', style: AppTextStyles.titleSmall),
                const SizedBox(height: 4),
                Text('جرب كلمات أخرى', style: AppTextStyles.bodySmall),
              ],
            ),
          );
        }
        final favIds = ref.watch(favoriteIdsProvider).value ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: places.length,
          itemBuilder: (_, i) {
            final p = places[i];
            return PlaceCardHorizontal(
              place: p,
              isFavorite: favIds.contains(p.id),
              onTap: () => context.push('${AppRoutes.placeDetail}/${p.id}'),
              onFavorite: () {
                final user = ref.read(currentUserProvider);
                if (user == null) return;
                ref.read(placeRepositoryProvider).toggleFavorite(user.id, p.id).then((_) {
                  ref.invalidate(favoriteIdsProvider);
                });
              },
            );
          },
        );
      },
      loading: () => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, __) => const HorizontalCardShimmer(),
      ),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('بحث سريع', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'مطعم',
              'صيدلية',
              'كافيه',
              'جيم',
              'سيارات',
              'بلايستيشن',
              'عيادة',
              'مدرسة',
            ].map((s) => GestureDetector(
                  onTap: () {
                    _searchController.text = s;
                    ref.read(searchQueryProvider.notifier).state = s;
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(s, style: AppTextStyles.labelMedium),
                  ),
                )).toList(),
          ),
        ],
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FiltersSheet(
        selectedDistrict: _selectedDistrict,
        minRating: _minRating,
        onApply: (district, rating) {
          setState(() {
            _selectedDistrict = district;
            _minRating = rating;
          });
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _FiltersSheet extends StatefulWidget {
  final String? selectedDistrict;
  final double? minRating;
  final void Function(String? district, double? rating) onApply;

  const _FiltersSheet({this.selectedDistrict, this.minRating, required this.onApply});

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  String? _district;
  double? _rating;

  @override
  void initState() {
    super.initState();
    _district = widget.selectedDistrict;
    _rating = widget.minRating;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('فلترة النتائج', style: AppTextStyles.titleLarge),
          const SizedBox(height: 20),
          Text('المنطقة', style: AppTextStyles.titleSmall),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _district,
            decoration: const InputDecoration(hintText: 'اختر المنطقة'),
            dropdownColor: AppColors.card,
            items: [
              const DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
              ...AppShobra.districts.map(
                (d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontFamily: 'Cairo'))),
              ),
            ],
            onChanged: (v) => setState(() => _district = v),
          ),
          const SizedBox(height: 16),
          Text('الحد الأدنى للتقييم', style: AppTextStyles.titleSmall),
          const SizedBox(height: 10),
          Row(
            children: [null, 3.0, 4.0, 4.5].map((r) {
              final selected = _rating == r;
              return GestureDetector(
                onTap: () => setState(() => _rating = r),
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.orange : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: selected ? AppColors.orange : AppColors.border),
                  ),
                  child: Text(
                    r == null ? 'الكل' : '⭐ ${r.toStringAsFixed(1)}+',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Cairo',
                      color: selected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onApply(_district, _rating),
              child: const Text('تطبيق الفلتر'),
            ),
          ),
        ],
      ),
    );
  }
}
