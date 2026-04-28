import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/place_model.dart';
import '../models/review_model.dart';

class SupabaseDataSource {
  final SupabaseClient _client;

  SupabaseDataSource(this._client);

  SupabaseClient get client => _client;

  // ─── Places ────────────────────────────────────────────────────────────────

  Future<List<PlaceModel>> getPlaces({
    String? categoryId,
    String? district,
    String? query,
    double? minRating,
    bool featuredOnly = false,
    String status = 'approved',
    int limit = 20,
    int offset = 0,
  }) async {
    var req = _client
        .from(AppConstants.placesTable)
        .select()
        .eq('status', status);

    if (categoryId != null) req = req.eq('category_id', categoryId);
    if (district != null) req = req.eq('district', district);
    if (featuredOnly) req = req.eq('is_featured', true);
    if (minRating != null) req = req.gte('rating', minRating);
    if (query != null && query.isNotEmpty) {
      req = req.or('name.ilike.%$query%,description.ilike.%$query%,address.ilike.%$query%');
    }

    final data = await req
        .order('is_premium', ascending: false)
        .order('rating', ascending: false)
        .range(offset, offset + limit - 1);

    return (data as List).map((e) => PlaceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PlaceModel?> getPlaceById(String id) async {
    final data = await _client
        .from(AppConstants.placesTable)
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return PlaceModel.fromJson(data);
  }

  Future<List<PlaceModel>> getFeaturedPlaces() async {
    final data = await _client
        .from(AppConstants.placesTable)
        .select()
        .eq('status', 'approved')
        .eq('is_featured', true)
        .order('rating', ascending: false)
        .limit(10);
    return (data as List).map((e) => PlaceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<PlaceModel>> getPopularPlaces() async {
    final data = await _client
        .from(AppConstants.placesTable)
        .select()
        .eq('status', 'approved')
        .order('review_count', ascending: false)
        .order('rating', ascending: false)
        .limit(10);
    return (data as List).map((e) => PlaceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<String> addPlace(PlaceModel place) async {
    final data = await _client
        .from(AppConstants.placesTable)
        .insert(place.toJson())
        .select('id')
        .single();
    return data['id'] as String;
  }

  Future<void> updatePlace(String id, Map<String, dynamic> updates) async {
    await _client
        .from(AppConstants.placesTable)
        .update(updates)
        .eq('id', id);
  }

  Future<void> deletePlace(String id) async {
    await _client.from(AppConstants.placesTable).delete().eq('id', id);
  }

  // ─── Reviews ───────────────────────────────────────────────────────────────

  Future<List<ReviewModel>> getReviews(String placeId) async {
    final data = await _client
        .from(AppConstants.reviewsTable)
        .select()
        .eq('place_id', placeId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    await _client.from(AppConstants.reviewsTable).insert(review.toJson());
    // Recalculate rating
    final reviews = await getReviews(review.placeId);
    if (reviews.isNotEmpty) {
      final avg = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
      await updatePlace(review.placeId, {
        'rating': avg,
        'review_count': reviews.length,
      });
    }
  }

  // ─── Favorites ─────────────────────────────────────────────────────────────

  Future<List<String>> getFavoriteIds(String userId) async {
    final data = await _client
        .from(AppConstants.favoritesTable)
        .select('place_id')
        .eq('user_id', userId);
    return (data as List).map((e) => e['place_id'] as String).toList();
  }

  Future<void> toggleFavorite(String userId, String placeId) async {
    final existing = await _client
        .from(AppConstants.favoritesTable)
        .select()
        .eq('user_id', userId)
        .eq('place_id', placeId)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from(AppConstants.favoritesTable)
          .delete()
          .eq('user_id', userId)
          .eq('place_id', placeId);
    } else {
      await _client.from(AppConstants.favoritesTable).insert({
        'user_id': userId,
        'place_id': placeId,
      });
    }
  }

  Future<List<PlaceModel>> getFavoritePlaces(String userId) async {
    final ids = await getFavoriteIds(userId);
    if (ids.isEmpty) return [];
    final data = await _client
        .from(AppConstants.placesTable)
        .select()
        .inFilter('id', ids);
    return (data as List).map((e) => PlaceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ─── Images ────────────────────────────────────────────────────────────────

  Future<String> uploadImage(String bucket, String path, List<int> bytes) async {
    await _client.storage.from(bucket).uploadBinary(path, bytes as Uint8List);
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────

  User? get currentUser => _client.auth.currentUser;

  Future<void> signInWithGoogle() async {
    await _client.auth.signInWithOAuth(OAuthProvider.google);
  }

  Future<AuthResponse> signInWithPhone(String phone) async {
    return await _client.auth.signInWithOtp(phone: phone);
  }

  Future<AuthResponse> verifyOtp(String phone, String token) async {
    return await _client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<AppUserModel?> getUserProfile(String userId) async {
    final data = await _client
        .from(AppConstants.usersTable)
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return AppUserModel.fromJson(data);
  }

  Future<void> upsertUserProfile(Map<String, dynamic> profile) async {
    await _client.from(AppConstants.usersTable).upsert(profile);
  }
}

// ignore: avoid_classes_with_only_static_members
typedef Uint8List = List<int>;
