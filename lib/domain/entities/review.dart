class Review {
  final String id;
  final String placeId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.placeId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

class AppUser {
  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final String? avatar;
  final bool isAdmin;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.avatar,
    required this.isAdmin,
    required this.createdAt,
  });

  bool get isGuest => name == null && email == null;
}
