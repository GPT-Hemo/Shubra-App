import '../../domain/entities/place.dart';

class PlaceModel extends Place {
  PlaceModel({
    required super.id,
    required super.name,
    required super.description,
    required super.categoryId,
    required super.categoryName,
    required super.address,
    required super.district,
    required super.lat,
    required super.lng,
    required super.phone,
    super.whatsapp,
    super.website,
    required super.images,
    required super.workingHours,
    required super.rating,
    required super.reviewCount,
    required super.isVerified,
    required super.isFeatured,
    required super.isPremium,
    required super.status,
    super.addedBy,
    required super.createdAt,
    required super.updatedAt,
    super.distanceKm,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    return PlaceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      district: json['district'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 30.1286,
      lng: (json['lng'] as num?)?.toDouble() ?? 31.2422,
      phone: json['phone'] as String? ?? '',
      whatsapp: json['whatsapp'] as String?,
      website: json['website'] as String?,
      images: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : [],
      workingHours: json['working_hours'] != null
          ? Map<String, String>.from(json['working_hours'] as Map)
          : {},
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
      isFeatured: json['is_featured'] as bool? ?? false,
      isPremium: json['is_premium'] as bool? ?? false,
      status: json['status'] as String? ?? 'pending',
      addedBy: json['added_by'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category_id': categoryId,
      'category_name': categoryName,
      'address': address,
      'district': district,
      'lat': lat,
      'lng': lng,
      'phone': phone,
      'whatsapp': whatsapp,
      'website': website,
      'images': images,
      'working_hours': workingHours,
      'is_verified': isVerified,
      'is_featured': isFeatured,
      'is_premium': isPremium,
      'status': status,
      'added_by': addedBy,
    };
  }
}
