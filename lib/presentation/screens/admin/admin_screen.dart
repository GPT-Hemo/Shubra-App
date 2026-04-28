import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/place.dart';
import '../../providers/app_providers.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('لوحة الإدارة')),
      body: isAdmin.when(
        data: (admin) => admin ? _buildAdminContent(context, ref) : _buildUnauthorized(),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
        error: (_, __) => _buildUnauthorized(),
      ),
    );
  }

  Widget _buildUnauthorized() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔒', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('غير مصرح لك بالدخول', style: AppTextStyles.titleSmall),
        ],
      ),
    );
  }

  Widget _buildAdminContent(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: const TabBar(
              tabs: [
                Tab(text: 'طلبات مراجعة'),
                Tab(text: 'الأماكن'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _PendingPlacesTab(),
                _AllPlacesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPlacesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingPlacesProvider);
    return pending.when(
      data: (places) {
        if (places.isEmpty) {
          return Center(child: Text('لا توجد طلبات مراجعة', style: AppTextStyles.bodyMedium));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: places.length,
          itemBuilder: (_, i) => _AdminPlaceCard(place: places[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }
}

class _AllPlacesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(filteredPlacesProvider);
    return places.when(
      data: (list) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) => _AdminPlaceCard(place: list[i], showActions: true),
      ),
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
      error: (e, _) => Center(child: Text('خطأ: $e')),
    );
  }
}

class _AdminPlaceCard extends ConsumerWidget {
  final Place place;
  final bool showActions;

  const _AdminPlaceCard({required this.place, this.showActions = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: place.status == 'pending'
              ? AppColors.warning.withOpacity(0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(place.name, style: AppTextStyles.titleSmall)),
              _statusBadge(place.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${place.categoryName} • ${place.district}', style: AppTextStyles.bodySmall),
          Text(place.address, style: AppTextStyles.bodySmall),
          const SizedBox(height: 10),
          if (place.status == 'pending')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reject(ref, place.id),
                    icon: const Icon(Icons.close, size: 14, color: AppColors.error),
                    label: const Text('رفض', style: TextStyle(color: AppColors.error, fontFamily: 'Cairo', fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _approve(ref, place.id),
                    icon: const Icon(Icons.check, size: 14),
                    label: const Text('موافقة', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
              ],
            ),
          if (showActions && place.status == 'approved')
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _toggleFeatured(ref, place),
                  icon: Icon(
                    place.isFeatured ? Icons.star : Icons.star_border,
                    size: 14,
                    color: AppColors.warning,
                  ),
                  label: Text(
                    place.isFeatured ? 'إزالة التميز' : 'تمييز',
                    style: const TextStyle(color: AppColors.warning, fontFamily: 'Cairo', fontSize: 12),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _delete(ref, context, place.id),
                  icon: const Icon(Icons.delete_outline, size: 14, color: AppColors.error),
                  label: const Text('حذف', style: TextStyle(color: AppColors.error, fontFamily: 'Cairo', fontSize: 12)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final colors = {
      'pending': AppColors.warning,
      'approved': AppColors.green,
      'rejected': AppColors.error,
    };
    final labels = {
      'pending': 'قيد المراجعة',
      'approved': 'منشور',
      'rejected': 'مرفوض',
    };
    final color = colors[status] ?? AppColors.textHint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        labels[status] ?? status,
        style: TextStyle(fontSize: 10, fontFamily: 'Cairo', color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _approve(WidgetRef ref, String id) async {
    await ref.read(placeRepositoryProvider).updatePlace(id, {'status': 'approved', 'is_verified': true});
    ref.invalidate(pendingPlacesProvider);
    ref.invalidate(filteredPlacesProvider);
  }

  Future<void> _reject(WidgetRef ref, String id) async {
    await ref.read(placeRepositoryProvider).updatePlace(id, {'status': 'rejected'});
    ref.invalidate(pendingPlacesProvider);
  }

  Future<void> _toggleFeatured(WidgetRef ref, Place place) async {
    await ref.read(placeRepositoryProvider).updatePlace(place.id, {'is_featured': !place.isFeatured});
    ref.invalidate(filteredPlacesProvider);
    ref.invalidate(featuredPlacesProvider);
  }

  Future<void> _delete(WidgetRef ref, BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('حذف المكان؟', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textPrimary)),
        content: const Text('لا يمكن التراجع عن هذا الإجراء', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(placeRepositoryProvider).deletePlace(id);
      ref.invalidate(filteredPlacesProvider);
    }
  }
}
