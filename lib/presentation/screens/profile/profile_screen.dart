import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final isDark = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: ListView(
        children: [
          // User header
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.orange.withOpacity(0.2),
                  backgroundImage: user?.userMetadata?['avatar_url'] != null
                      ? NetworkImage(user!.userMetadata!['avatar_url'] as String)
                      : null,
                  child: user?.userMetadata?['avatar_url'] == null
                      ? const Icon(Icons.person, size: 40, color: AppColors.orange)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.userMetadata?['full_name'] as String? ?? 'زائر',
                  style: AppTextStyles.titleLarge,
                ),
                if (user?.email != null)
                  Text(user!.email!, style: AppTextStyles.bodySmall),
                if (isAdmin) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('مشرف', style: TextStyle(color: AppColors.orange, fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),

          const Divider(color: AppColors.border, height: 1),

          // Menu items
          if (user != null) ...[
            _menuItem(Icons.favorite_border, 'المفضلة', () => context.push(AppRoutes.favorites)),
            _menuItem(Icons.add_business, 'إضافة مكان', () => context.push(AppRoutes.addPlace)),
            if (isAdmin)
              _menuItem(Icons.admin_panel_settings, 'لوحة الإدارة', () => context.push(AppRoutes.admin), color: AppColors.orange),
            const Divider(color: AppColors.border, height: 1),
          ] else ...[
            _menuItem(Icons.login, 'تسجيل الدخول', () => context.push(AppRoutes.login), color: AppColors.orange),
            const Divider(color: AppColors.border, height: 1),
          ],

          // Settings
          _menuItem(Icons.dark_mode, 'الوضع الليلي', null,
              trailing: Switch(
                value: isDark,
                activeColor: AppColors.orange,
                onChanged: (v) => ref.read(themeModeProvider.notifier).state = v,
              )),
          _menuItem(Icons.info_outline, 'عن التطبيق', () => _showAbout(context)),
          _menuItem(Icons.share, 'شارك التطبيق', () {}),

          if (user != null) ...[
            const Divider(color: AppColors.border, height: 1),
            _menuItem(Icons.logout, 'تسجيل الخروج', () => _signOut(ref, context), color: AppColors.error),
          ],

          const SizedBox(height: 20),
          Text(
            'دليل شبرا v${AppConstants.appVersion}',
            style: AppTextStyles.labelSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback? onTap, {Color? color, Widget? trailing}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.textSecondary, size: 22),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(color: color ?? AppColors.textPrimary),
      ),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: AppColors.textHint, size: 18) : null),
      onTap: onTap,
    );
  }

  Future<void> _signOut(WidgetRef ref, BuildContext context) async {
    await ref.read(supabaseDataSourceProvider).signOut();
    if (context.mounted) context.go(AppRoutes.home);
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('دليل شبرا', style: TextStyle(fontFamily: 'Cairo', color: AppColors.orange)),
        content: const Text(
          'تطبيق دليل شبرا هو دليل شامل لجميع الخدمات في مدينة شبرا الخيمة.\n\nالإصدار 1.0.0',
          style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً')),
        ],
      ),
    );
  }
}
