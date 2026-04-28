import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/place_card.dart';
import '../../../core/widgets/category_card.dart';
import '../../../core/widgets/shimmer_widget.dart';
import '../../../domain/entities/category.dart';
import '../../providers/app_providers.dart';
import 'widgets/home_header.dart';
import 'widgets/section_header.dart';
import 'widgets/promo_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _getLocation());
  }

  Future<void> _getLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      ref.read(userLocationProvider.notifier).state = UserLocation(pos.latitude, pos.longitude);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.orange,
        backgroundColor: AppColors.card,
        onRefresh: () async {
          ref.invalidate(featuredPlacesProvider);
          ref.invalidate(popularPlacesProvider);
          ref.invalidate(nearbyPlacesProvider);
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            const HomeHeader(),
            const _SearchBar(),
            const _CategoriesSection(),
            const _PromoBannerSection(),
            const _FeaturedSection(),
            const _PopularSection(),
            const _NearbySection(),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: GestureDetector(
          onTap: () => context.push(AppRoutes.search),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.textHint, size: 20),
                const SizedBox(width: 12),
                Text(
                  'ابحث عن مطعم، كافيه، عيادة...',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.tune, color: AppColors.orange, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              title: 'الأقسام',
              onSeeAll: () => context.push(AppRoutes.category),
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: DefaultCategories.data.length,
            itemBuilder: (_, i) {
              final cat = DefaultCategories.data[i];
              return CategoryCard(
                category: cat,
                onTap: () => context.push('${AppRoutes.category}/${cat['id']}'),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PromoBannerSection extends StatelessWidget {
  const _PromoBannerSection();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: PromoBanner(),
      ),
    );
  }
}

class _FeaturedSection extends ConsumerWidget {
  const _FeaturedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredPlacesProvider);
    final favIds = ref.watch(favoriteIdsProvider).value ?? [];

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              title: '⭐ أماكن مميزة',
              onSeeAll: () => context.push('${AppRoutes.category}?featured=true'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 230,
            child: featured.when(
              data: (places) => places.isEmpty
                  ? _emptyState('لا توجد أماكن مميزة')
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: places.length,
                      itemBuilder: (_, i) {
                        final p = places[i];
                        return SizedBox(
                          width: 200,
                          child: Padding(
                            padding: EdgeInsets.only(right: i < places.length - 1 ? 12 : 0),
                            child: PlaceCard(
                              place: p,
                              isFavorite: favIds.contains(p.id),
                              onTap: () => context.push('${AppRoutes.placeDetail}/${p.id}'),
                              onFavorite: () => _toggleFav(ref, p.id),
                            ),
                          ),
                        );
                      },
                    ),
              loading: () => _shimmerList(),
              error: (e, _) => _errorState(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _toggleFav(WidgetRef ref, String id) {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    ref.read(placeRepositoryProvider).toggleFavorite(user.id, id).then((_) {
      ref.invalidate(favoriteIdsProvider);
    });
  }

  Widget _shimmerList() => ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 4,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(right: 12),
          child: SizedBox(width: 200, child: PlaceCardShimmer()),
        ),
      );

  Widget _emptyState(String msg) => Center(child: Text(msg, style: AppTextStyles.bodyMedium));
  Widget _errorState() => const Center(child: Icon(Icons.error_outline, color: AppColors.error));
}

class _PopularSection extends ConsumerWidget {
  const _PopularSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popular = ref.watch(popularPlacesProvider);
    final favIds = ref.watch(favoriteIdsProvider).value ?? [];

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: '🔥 الأكثر شهرة في شبرا'),
          ),
          const SizedBox(height: 12),
          popular.when(
            data: (places) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: places.take(5).map((p) => PlaceCardHorizontal(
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
                    )).toList(),
              ),
            ),
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: List.generate(3, (_) => const HorizontalCardShimmer())),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NearbySection extends ConsumerWidget {
  const _NearbySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nearby = ref.watch(nearbyPlacesProvider);
    final location = ref.watch(userLocationProvider);

    if (location == null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GestureDetector(
            onTap: () async {
              final perm = await Geolocator.requestPermission();
              if (perm != LocationPermission.denied) {
                final pos = await Geolocator.getCurrentPosition();
                ref.read(userLocationProvider.notifier).state = UserLocation(pos.latitude, pos.longitude);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.orange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.location_on, color: AppColors.orange),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('اكتشف الأماكن القريبة منك', style: AppTextStyles.titleSmall),
                        Text('اسمح بالوصول للموقع لرؤية الأماكن القريبة', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.orange),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: '📍 قريب منك'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 230,
            child: nearby.when(
              data: (places) => places.isEmpty
                  ? Center(child: Text('لا توجد أماكن قريبة', style: AppTextStyles.bodyMedium))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: places.length,
                      itemBuilder: (_, i) {
                        final p = places[i];
                        return SizedBox(
                          width: 200,
                          child: Padding(
                            padding: EdgeInsets.only(right: i < places.length - 1 ? 12 : 0),
                            child: PlaceCard(
                              place: p,
                              onTap: () => context.push('${AppRoutes.placeDetail}/${p.id}'),
                            ),
                          ),
                        );
                      },
                    ),
              loading: () => ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                itemBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: SizedBox(width: 200, child: PlaceCardShimmer()),
                ),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
