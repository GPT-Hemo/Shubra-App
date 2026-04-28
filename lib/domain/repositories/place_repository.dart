import '../entities/place.dart';
import '../entities/review.dart';

abstract class PlaceRepository {
  Future<List<Place>> getPlaces({
    String? categoryId,
    String? district,
    String? query,
    double? minRating,
    bool featuredOnly = false,
    int limit = 20,
    int offset = 0,
  });

  Future<Place?> getPlaceById(String id);
  Future<List<Place>> getFeaturedPlaces();
  Future<List<Place>> getPopularPlaces();
  Future<List<Place>> getNearbyPlaces(double lat, double lng, {double radiusKm = 5});
  Future<String> addPlace(Place place);
  Future<void> updatePlace(String id, Map<String, dynamic> updates);
  Future<void> deletePlace(String id);
  Future<List<Review>> getReviews(String placeId);
  Future<void> addReview(Review review);
  Future<List<String>> getFavoriteIds(String userId);
  Future<void> toggleFavorite(String userId, String placeId);
  Future<List<Place>> getFavoritePlaces(String userId);
  Future<List<Place>> getPendingPlaces();
}
