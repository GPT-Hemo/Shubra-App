import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/shimmer_widget.dart';
import '../../../domain/entities/place.dart';
import '../../../domain/entities/review.dart';
import '../../providers/app_providers.dart';

class PlaceDetailScreen extends ConsumerStatefulWidget {
  final String placeId;
  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  ConsumerState<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends ConsumerState<PlaceDetailScreen> {
  final _reviewController = TextEditingController();
  double _myRating = 5.0;
  bool _submittingReview = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeAsync = ref.watch(placeDetailProvider(widget.placeId));
    final favIds = ref.watch(favoriteIdsProvider).value ?? [];

    return placeAsync.when(
      data: (place) {
        if (place == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(),
            body: const Center(child: Text('المكان غير موجود')),
          );
        }
        final isFav = favIds.contains(place.id);
        return _buildScaffold(place, isFav);
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: Center(child: Text('خطأ: $e')),
      ),
    );
  }

  Widget _buildScaffold(Place place, bool isFav) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(place, isFav),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfo(place),
                const Divider(color: AppColors.border, height: 1),
                _buildContactSection(place),
                const Divider(color: AppColors.border, height: 1),
                _buildWorkingHours(place),
                const Divider(color: AppColors.border, height: 1),
                _buildDescription(place),
                const Divider(color: AppColors.border, height: 1),
                _buildReviews(place),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(place),
    );
  }

  Widget _buildAppBar(Place place, bool isFav) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.background,
      leading: _circleButton(Icons.arrow_back_ios, () => Navigator.pop(context)),
      actions: [
        _circleButton(
          isFav ? Icons.favorite : Icons.favorite_border,
          () => _toggleFav(place.id),
          color: isFav ? AppColors.error : null,
        ),
        const SizedBox(width: 4),
        _circleButton(Icons.share, () => _share(place)),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _buildImageGallery(place),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.card.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color ?? AppColors.textPrimary),
      ),
    );
  }

  Widget _buildImageGallery(Place place) {
    if (place.images.isEmpty) {
      return Container(
        color: AppColors.surface,
        child: const Center(child: Icon(Icons.store, size: 80, color: AppColors.textHint)),
      );
    }
    return GestureDetector(
      onTap: () => _openGallery(place.images, 0),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: place.images.first,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(color: AppColors.surface),
          ),
          // Gradient overlay
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppColors.background],
                stops: [0.6, 1.0],
              ),
            ),
          ),
          // Image count
          if (place.images.length > 1)
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.card.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.photo_library, size: 14, color: AppColors.orange),
                    const SizedBox(width: 4),
                    Text(
                      '${place.images.length} صور',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo(Place place) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(place.name, style: AppTextStyles.displayMedium.copyWith(fontSize: 22))),
              if (place.isVerified)
                const Icon(Icons.verified, color: AppColors.blue, size: 22),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _tag(place.categoryName, AppColors.orange),
              const SizedBox(width: 8),
              _tag(place.district, AppColors.blue),
              const SizedBox(width: 8),
              _tag(
                place.isOpen ? 'مفتوح الآن' : 'مغلق',
                place.isOpen ? AppColors.green : AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              RatingBarIndicator(
                rating: place.rating,
                itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.warning),
                itemCount: 5,
                itemSize: 18,
              ),
              const SizedBox(width: 8),
              Text(
                '${place.rating.toStringAsFixed(1)} (${place.reviewCount} تقييم)',
                style: AppTextStyles.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.orange),
              const SizedBox(width: 6),
              Expanded(child: Text(place.address, style: AppTextStyles.bodyMedium)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: color, fontFamily: 'Cairo', fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildContactSection(Place place) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تواصل معنا', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _contactButton(
                icon: Icons.phone,
                label: 'اتصل الآن',
                color: AppColors.green,
                onTap: () => _launchUrl('tel:${place.phone}'),
              ),
              if (place.whatsapp != null)
                _contactButton(
                  icon: Icons.chat,
                  label: 'واتساب',
                  color: const Color(0xFF25D366),
                  onTap: () => _launchUrl('https://wa.me/${place.whatsapp}'),
                ),
              _contactButton(
                icon: Icons.map,
                label: 'خريطة',
                color: AppColors.blue,
                onTap: () => _openMaps(place),
              ),
              if (place.website != null)
                _contactButton(
                  icon: Icons.language,
                  label: 'الموقع',
                  color: AppColors.textSecondary,
                  onTap: () => _launchUrl(place.website!),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, color: color, fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkingHours(Place place) {
    if (place.workingHours.isEmpty) return const SizedBox.shrink();
    final days = {
      'monday': 'الاثنين',
      'tuesday': 'الثلاثاء',
      'wednesday': 'الأربعاء',
      'thursday': 'الخميس',
      'friday': 'الجمعة',
      'saturday': 'السبت',
      'sunday': 'الأحد',
    };
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('مواعيد العمل', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),
          ...days.entries.map((e) {
            final hours = place.workingHours[e.key] ?? 'مغلق';
            final isToday = _todayKey() == e.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday ? AppColors.orange : AppColors.border,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 90,
                    child: Text(
                      e.value,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isToday ? AppColors.orange : AppColors.textSecondary,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    hours == 'closed' ? 'مغلق' : hours,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: hours == 'closed' ? AppColors.error : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDescription(Place place) {
    if (place.description.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('عن المكان', style: AppTextStyles.titleSmall),
          const SizedBox(height: 8),
          Text(place.description, style: AppTextStyles.bodyMedium.copyWith(height: 1.8)),
        ],
      ),
    );
  }

  Widget _buildReviews(Place place) {
    final reviewsAsync = ref.watch(reviewsProvider(place.id));
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('التقييمات والآراء', style: AppTextStyles.titleSmall),
              Text('${place.reviewCount} تقييم', style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 16),
          // Add review
          _buildAddReview(place.id),
          const SizedBox(height: 16),
          reviewsAsync.when(
            data: (reviews) => Column(
              children: reviews.map((r) => _reviewItem(r)).toList(),
            ),
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddReview(String placeId) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text('سجل الدخول لإضافة تقييم', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('أضف تقييمك', style: AppTextStyles.titleSmall),
          const SizedBox(height: 10),
          RatingBar.builder(
            initialRating: _myRating,
            minRating: 1,
            direction: Axis.horizontal,
            allowHalfRating: true,
            itemCount: 5,
            itemSize: 28,
            itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.warning),
            onRatingUpdate: (r) => setState(() => _myRating = r),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _reviewController,
            style: AppTextStyles.bodyMedium,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'شاركنا رأيك...'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submittingReview ? null : () => _submitReview(placeId, user.id),
              child: _submittingReview
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('إرسال التقييم'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewItem(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.card,
                backgroundImage: review.userAvatar != null ? NetworkImage(review.userAvatar!) : null,
                child: review.userAvatar == null
                    ? Text(review.userName.isNotEmpty ? review.userName[0] : '؟',
                        style: const TextStyle(color: AppColors.orange, fontFamily: 'Cairo'))
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.userName, style: AppTextStyles.titleSmall),
                    Text(timeago.format(review.createdAt, locale: 'ar'), style: AppTextStyles.labelSmall),
                  ],
                ),
              ),
              RatingBarIndicator(
                rating: review.rating,
                itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.warning),
                itemCount: 5,
                itemSize: 14,
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(review.comment, style: AppTextStyles.bodyMedium),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar(Place place) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _openMaps(place),
              icon: const Icon(Icons.directions, color: AppColors.orange),
              label: const Text('الاتجاهات', style: TextStyle(color: AppColors.orange, fontFamily: 'Cairo')),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.orange),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _launchUrl('tel:${place.phone}'),
              icon: const Icon(Icons.phone),
              label: const Text('اتصل الآن'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  void _toggleFav(String placeId) {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سجل الدخول أولاً لإضافة للمفضلة')),
      );
      return;
    }
    ref.read(placeRepositoryProvider).toggleFavorite(user.id, placeId).then((_) {
      ref.invalidate(favoriteIdsProvider);
    });
  }

  void _share(Place place) {
    Share.share('اكتشف ${place.name} في شبرا الخيمة!\n📍 ${place.address}\n📞 ${place.phone}');
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _openMaps(Place place) async {
    final maps = await MapLauncher.installedMaps;
    if (maps.isNotEmpty) {
      await maps.first.showMarker(
        coords: Coords(place.lat, place.lng),
        title: place.name,
      );
    }
  }

  void _openGallery(List<String> images, int initial) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _GalleryView(images: images, initialIndex: initial),
      ),
    );
  }

  Future<void> _submitReview(String placeId, String userId) async {
    if (_reviewController.text.trim().isEmpty) return;
    setState(() => _submittingReview = true);
    try {
      final user = ref.read(currentUserProvider)!;
      final review = Review(
        id: '',
        placeId: placeId,
        userId: userId,
        userName: user.userMetadata?['full_name'] as String? ?? 'مستخدم',
        rating: _myRating,
        comment: _reviewController.text.trim(),
        createdAt: DateTime.now(),
      );
      await ref.read(placeRepositoryProvider).addReview(review);
      _reviewController.clear();
      ref.invalidate(reviewsProvider(placeId));
      ref.invalidate(placeDetailProvider(placeId));
    } finally {
      if (mounted) setState(() => _submittingReview = false);
    }
  }

  String _todayKey() {
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    return days[DateTime.now().weekday - 1];
  }
}

class _GalleryView extends StatelessWidget {
  final List<String> images;
  final int initialIndex;

  const _GalleryView({required this.images, required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PhotoViewGallery.builder(
        itemCount: images.length,
        pageController: PageController(initialPage: initialIndex),
        builder: (_, i) => PhotoViewGalleryPageOptions(
          imageProvider: CachedNetworkImageProvider(images[i]),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 3,
        ),
      ),
    );
  }
}
