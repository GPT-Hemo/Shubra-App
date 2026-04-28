import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../data/datasources/supabase_datasource.dart';
import '../../data/repositories/place_repository_impl.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/place_repository.dart';

// ─── Core ──────────────────────────────────────────────────────────────────

final supabaseClientProvider = Provider<SupabaseClient>(
  (_) => Supabase.instance.client,
);

final supabaseDataSourceProvider = Provider<SupabaseDataSource>(
  (ref) => SupabaseDataSource(ref.watch(supabaseClientProvider)),
);

final placeRepositoryProvider = Provider<PlaceRepository>(
  (ref) => PlaceRepositoryImpl(ref.watch(supabaseDataSourceProvider)),
);

// ─── Auth ──────────────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<AuthState>(
  (ref) => Supabase.instance.client.auth.onAuthStateChange,
);

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) => state.session?.user,
    loading: () => Supabase.instance.client.auth.currentUser,
    error: (_, __) => null,
  );
});

final isAdminProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return false;
  final ds = ref.watch(supabaseDataSourceProvider);
  final profile = await ds.getUserProfile(user.id);
  return profile?.isAdmin ?? false;
});

// ─── Theme ─────────────────────────────────────────────────────────────────

final themeModeProvider = StateProvider<bool>((ref) => true); // true = dark

// ─── Location ──────────────────────────────────────────────────────────────

class UserLocation {
  final double lat;
  final double lng;
  const UserLocation(this.lat, this.lng);
}

final userLocationProvider = StateProvider<UserLocation?>((ref) => null);

// ─── Places ────────────────────────────────────────────────────────────────

final featuredPlacesProvider = FutureProvider<List<Place>>((ref) {
  return ref.watch(placeRepositoryProvider).getFeaturedPlaces();
});

final popularPlacesProvider = FutureProvider<List<Place>>((ref) {
  return ref.watch(placeRepositoryProvider).getPopularPlaces();
});

final nearbyPlacesProvider = FutureProvider<List<Place>>((ref) {
  final location = ref.watch(userLocationProvider);
  if (location == null) return Future.value([]);
  return ref.watch(placeRepositoryProvider).getNearbyPlaces(location.lat, location.lng);
});

class PlacesFilter {
  final String? categoryId;
  final String? district;
  final String? query;
  final double? minRating;
  final bool featuredOnly;
  final int page;

  const PlacesFilter({
    this.categoryId,
    this.district,
    this.query,
    this.minRating,
    this.featuredOnly = false,
    this.page = 0,
  });

  PlacesFilter copyWith({
    String? categoryId,
    String? district,
    String? query,
    double? minRating,
    bool? featuredOnly,
    int? page,
  }) {
    return PlacesFilter(
      categoryId: categoryId ?? this.categoryId,
      district: district ?? this.district,
      query: query ?? this.query,
      minRating: minRating ?? this.minRating,
      featuredOnly: featuredOnly ?? this.featuredOnly,
      page: page ?? this.page,
    );
  }
}

final placesFilterProvider = StateProvider<PlacesFilter>((_) => const PlacesFilter());

final filteredPlacesProvider = FutureProvider<List<Place>>((ref) {
  final filter = ref.watch(placesFilterProvider);
  return ref.watch(placeRepositoryProvider).getPlaces(
        categoryId: filter.categoryId,
        district: filter.district,
        query: filter.query,
        minRating: filter.minRating,
        featuredOnly: filter.featuredOnly,
        offset: filter.page * AppConstants.pageSize,
      );
});

final placeDetailProvider = FutureProvider.family<Place?, String>((ref, id) {
  return ref.watch(placeRepositoryProvider).getPlaceById(id);
});

final reviewsProvider = FutureProvider.family<List<Review>, String>((ref, placeId) {
  return ref.watch(placeRepositoryProvider).getReviews(placeId);
});

// ─── Favorites ─────────────────────────────────────────────────────────────

final favoriteIdsProvider = FutureProvider<List<String>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(placeRepositoryProvider).getFavoriteIds(user.id);
});

final favoritePlacesProvider = FutureProvider<List<Place>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(placeRepositoryProvider).getFavoritePlaces(user.id);
});

// ─── Admin ─────────────────────────────────────────────────────────────────

final pendingPlacesProvider = FutureProvider<List<Place>>((ref) {
  return ref.watch(placeRepositoryProvider).getPendingPlaces();
});

// ─── Search ────────────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((_) => '');

final searchResultsProvider = FutureProvider<List<Place>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.length < 2) return Future.value([]);
  return ref.watch(placeRepositoryProvider).getPlaces(query: query);
});
