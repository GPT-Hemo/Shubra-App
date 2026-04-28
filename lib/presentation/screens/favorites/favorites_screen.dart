import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/place_card.dart';
import '../../../core/widgets/shimmer_widget.dart';
import '../../providers/app_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('المفضلة')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('❤️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text('سجل الدخول لحفظ أماكنك المفضلة', style: AppTextStyles.titleSmall),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.push(AppRoutes.login),
                child: const Text('تسجيل الدخول'),
              ),
            ],
          ),
        ),
      );
    }

    final favorites = ref.watch(favoritePlacesProvider);
    final favIds = ref.watch(favoriteIdsProvider).value ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المفضلة')),
      body: favorites.when(
        data: (places) {
          if (places.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('لا توجد أماكن مفضلة', style: AppTextStyles.titleSmall),
                  const SizedBox(height: 4),
                  Text('ابدأ باستكشاف الأماكن وأضفها لمفضلتك', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.push(AppRoutes.search),
                    child: const Text('استكشف الأماكن'),
                  ),
                ],
              ),
            );
          }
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
                  ref.read(placeRepositoryProvider).toggleFavorite(user.id, p.id).then((_) {
                    ref.invalidate(favoriteIdsProvider);
                    ref.invalidate(favoritePlacesProvider);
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
      ),
    );
  }
}
