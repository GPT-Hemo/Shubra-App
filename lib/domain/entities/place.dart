class Place {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String categoryName;
  final String address;
  final String district;
  final double lat;
  final double lng;
  final String phone;
  final String? whatsapp;
  final String? website;
  final List<String> images;
  final Map<String, String> workingHours;
  final double rating;
  final int reviewCount;
  final bool isVerified;
  final bool isFeatured;
  final bool isPremium;
  final String status; // pending, approved, rejected
  final String? addedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  double? distanceKm;

  Place({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.address,
    required this.district,
    required this.lat,
    required this.lng,
    required this.phone,
    this.whatsapp,
    this.website,
    required this.images,
    required this.workingHours,
    required this.rating,
    required this.reviewCount,
    required this.isVerified,
    required this.isFeatured,
    required this.isPremium,
    required this.status,
    this.addedBy,
    required this.createdAt,
    required this.updatedAt,
    this.distanceKm,
  });

  String get mainImage => images.isNotEmpty ? images.first : '';

  bool get isOpen {
    final now = DateTime.now();
    final dayNames = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    final todayKey = dayNames[now.weekday - 1];
    final hours = workingHours[todayKey];
    if (hours == null || hours == 'closed') return false;
    return true;
  }

  Place copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryId,
    String? categoryName,
    String? address,
    String? district,
    double? lat,
    double? lng,
    String? phone,
    String? whatsapp,
    String? website,
    List<String>? images,
    Map<String, String>? workingHours,
    double? rating,
    int? reviewCount,
    bool? isVerified,
    bool? isFeatured,
    bool? isPremium,
    String? status,
    String? addedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? distanceKm,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      address: address ?? this.address,
      district: district ?? this.district,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      website: website ?? this.website,
      images: images ?? this.images,
      workingHours: workingHours ?? this.workingHours,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isVerified: isVerified ?? this.isVerified,
      isFeatured: isFeatured ?? this.isFeatured,
      isPremium: isPremium ?? this.isPremium,
      status: status ?? this.status,
      addedBy: addedBy ?? this.addedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}
