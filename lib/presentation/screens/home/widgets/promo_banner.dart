import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final _controller = PageController();
  int _current = 0;

  final _banners = [
    _BannerData(
      title: 'أضف مكانك مجاناً',
      subtitle: 'شارك نشاطك التجاري مع آلاف المستخدمين',
      icon: '🏪',
      gradient: [AppColors.orange, AppColors.orangeDark],
    ),
    _BannerData(
      title: 'عروض اليوم 🔥',
      subtitle: 'اكتشف أفضل العروض في شبرا الخيمة',
      icon: '🎯',
      gradient: [AppColors.blue, const Color(0xFF1565C0)],
    ),
    _BannerData(
      title: 'ترقية مميزة',
      subtitle: 'اعرض مكانك في الصفحة الرئيسية',
      icon: '⭐',
      gradient: [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 110,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _buildBanner(_banners[i]),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _current == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _current == i ? AppColors.orange : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBanner(_BannerData data) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: data.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(data.title, style: AppTextStyles.titleSmall.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(data.subtitle, style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'اعرف أكثر',
                    style: TextStyle(fontSize: 11, fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Text(data.icon, style: const TextStyle(fontSize: 48)),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final String icon;
  final List<Color> gradient;

  _BannerData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}
