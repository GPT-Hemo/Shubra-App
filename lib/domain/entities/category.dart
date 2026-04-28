import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class Category {
  final String id;
  final String name;
  final String nameEn;
  final String icon;
  final Color color;
  final int placeCount;
  final List<String> subcategories;
  final int sortOrder;

  const Category({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.placeCount,
    required this.subcategories,
    required this.sortOrder,
  });
}

// Default categories with icons and colors
class DefaultCategories {
  static const List<Map<String, dynamic>> data = [
    {
      'id': 'restaurants',
      'name': 'مطاعم وأكل',
      'nameEn': 'Restaurants',
      'icon': '🍽️',
      'colorHex': 0xFFFF6B6B,
      'subcategories': ['مطعم شعبي', 'وجبات سريعة', 'مشويات', 'بيتزا', 'مأكولات بحرية', 'حلويات'],
    },
    {
      'id': 'cafes',
      'name': 'كافيهات',
      'nameEn': 'Cafes',
      'icon': '☕',
      'colorHex': 0xFF8B5CF6,
      'subcategories': ['كافيه', 'عصائر', 'بوظة', 'شيشة'],
    },
    {
      'id': 'clothes',
      'name': 'ملابس ومحلات',
      'nameEn': 'Clothing & Shops',
      'icon': '👗',
      'colorHex': 0xFFEC4899,
      'subcategories': ['ملابس رجالي', 'ملابس حريمي', 'ملابس أطفال', 'أحذية', 'إكسسوارات'],
    },
    {
      'id': 'medical',
      'name': 'خدمات طبية',
      'nameEn': 'Medical Services',
      'icon': '🏥',
      'colorHex': 0xFF10B981,
      'subcategories': ['عيادات', 'مستشفيات', 'صيدليات', 'مختبرات', 'أشعة'],
    },
    {
      'id': 'education',
      'name': 'تعليم',
      'nameEn': 'Education',
      'icon': '📚',
      'colorHex': 0xFF3B82F6,
      'subcategories': ['مدارس', 'حضانات', 'كورسات', 'مراكز تعليمية'],
    },
    {
      'id': 'maintenance',
      'name': 'صيانة',
      'nameEn': 'Maintenance',
      'icon': '🔧',
      'colorHex': 0xFFF59E0B,
      'subcategories': ['موبايل', 'كمبيوتر', 'أجهزة منزلية', 'سيارات', 'موتوسيكلات'],
    },
    {
      'id': 'entertainment',
      'name': 'ترفيه',
      'nameEn': 'Entertainment',
      'icon': '🎮',
      'colorHex': 0xFF6366F1,
      'subcategories': ['بلايستيشن', 'كافيه نت', 'بلياردو', 'جيم', 'سينما'],
    },
    {
      'id': 'cars',
      'name': 'خدمات سيارات',
      'nameEn': 'Car Services',
      'icon': '🚗',
      'colorHex': 0xFF14B8A6,
      'subcategories': ['غسيل سيارات', 'ميكانيك', 'كهرباء سيارات', 'إطارات', 'قطع غيار'],
    },
    {
      'id': 'home_services',
      'name': 'خدمات منزلية',
      'nameEn': 'Home Services',
      'icon': '🏠',
      'colorHex': 0xFFF97316,
      'subcategories': ['سباك', 'كهربائي', 'نجار', 'دهان', 'تكييف'],
    },
  ];
}
