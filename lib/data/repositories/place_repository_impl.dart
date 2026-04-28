import 'dart:math';
import '../../domain/entities/place.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/place_repository.dart';
import '../datasources/supabase_datasource.dart';
import '../models/place_model.dart';
import '../models/review_model.dart';

class PlaceRepositoryImpl implements PlaceRepository {
  final SupabaseDataSource _ds;

  PlaceRepositoryImpl(this._ds);

  @override
  Future<List<Place>> getPlaces({
    String? categoryId,
    String? district,
    String? query,
    double? minRating,
    bool featuredOnly = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return _ds.getPlaces(
      categoryId: categoryId,
      district: district,
      query: query,
      minRating: minRating,
      featuredOnly: featuredOnly,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<Place?> getPlaceById(String id) => _ds.getPlaceById(id);

  @override
  Future<List<Place>> getFeaturedPlaces() => _ds.getFeaturedPlaces();

  @override
  Future<List<Place>> getPopularPlaces() => _ds.getPopularPlaces();

  @override
  Future<List<Place>> getNearbyPlaces(double userLat, double userLng, {double radiusKm = 5}) async {
    final places = await _ds.getPlaces(limit: 100);
    final nearby = places
        .map((p) {
          final d = _distance(userLat, userLng, p.lat, p.lng);
          return p.copyWith(distanceKm: d);
        })
        .where((p) => p.distanceKm! <= radiusKm)
        .toList()
      ..sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    return nearby.take(20).toList();
  }

  @override
  Future<String> addPlace(Place place) async {
    final model = PlaceModel(
      id: '',
      name: place.name,
      description: place.description,
      categoryId: place.categoryId,
      categoryName: place.categoryName,
      address: place.address,
      district: place.district,
      lat: place.lat,
      lng: place.lng,
      phone: place.phone,
      whatsapp: place.whatsapp,
      website: place.website,
      images: place.images,
      workingHours: place.workingHours,
      rating: 0,
      reviewCount: 0,
      isVerified: false,
      isFeatured: false,
      isPremium: false,
      status: 'pending',
      addedBy: place.addedBy,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return _ds.addPlace(model);
  }

  @override
  Future<void> updatePlace(String id, Map<String, dynamic> updates) =>
      _ds.updatePlace(id, updates);

  @override
  Future<void> deletePlace(String id) => _ds.deletePlace(id);

  @override
  Future<List<Review>> getReviews(String placeId) => _ds.getReviews(placeId);

  @override
  Future<void> addReview(Review review) async {
    final model = ReviewModel(
      id: '',
      placeId: review.placeId,
      userId: review.userId,
      userName: review.userName,
      userAvatar: review.userAvatar,
      rating: review.rating,
      comment: review.comment,
      createdAt: DateTime.now(),
    );
    await _ds.addReview(model);
  }

  @override
  Future<List<String>> getFavoriteIds(String userId) => _ds.getFavoriteIds(userId);

  @override
  Future<void> toggleFavorite(String userId, String placeId) =>
      _ds.toggleFavorite(userId, placeId);

  @override
  Future<List<Place>> getFavoritePlaces(String userId) =>
      _ds.getFavoritePlaces(userId);

  @override
  Future<List<Place>> getPendingPlaces() async {
    return _ds.getPlaces(status: 'pending', limit: 50);
  }

  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;
}
