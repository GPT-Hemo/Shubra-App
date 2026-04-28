# 🗺️ دليل شبرا - Shobra Guide

تطبيق موبايل احترافي يعمل كدليل شامل لجميع الخدمات في مدينة شبرا الخيمة.

## 🚀 كيفية تشغيل المشروع

### 1. متطلبات النظام
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android Studio / VS Code
- حساب Supabase

### 2. إعداد Supabase

**أ. إنشاء مشروع Supabase جديد:**
1. اذهب إلى [supabase.com](https://supabase.com)
2. أنشئ مشروعاً جديداً
3. انسخ `Project URL` و `anon key`

**ب. تشغيل ملفات Migration:**
```sql
-- في Supabase SQL Editor، شغّل:
-- 1. supabase/migrations/001_initial_schema.sql
-- 2. supabase/migrations/002_seed_data.sql
```

**ج. إعداد المشروع:**
افتح الملف `lib/core/constants/app_constants.dart` وعدّل:
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 3. إعداد تسجيل الدخول بـ Google

في Supabase Dashboard:
1. Authentication → Providers → Google
2. أضف Client ID و Client Secret من Google Cloud Console
3. Redirect URL: `io.supabase.shobraguide://login-callback`

### 4. تشغيل التطبيق

```bash
flutter pub get
flutter run
```

### 5. بناء APK للنشر

```bash
flutter build apk --release --split-per-abi
```

---

## 📁 هيكل المشروع

```
lib/
├── core/
│   ├── constants/    # ثوابت التطبيق والمسارات
│   ├── theme/        # الألوان والخطوط والثيم
│   ├── router/       # نظام التنقل GoRouter
│   └── widgets/      # الويدجت المشتركة
├── data/
│   ├── datasources/  # Supabase API calls
│   ├── models/       # نماذج البيانات (JSON Serialization)
│   └── repositories/ # تنفيذ الـ repositories
├── domain/
│   ├── entities/     # كيانات الأعمال
│   ├── repositories/ # interfaces
│   └── usecases/     # منطق الأعمال
└── presentation/
    ├── providers/    # Riverpod state management
    └── screens/      # شاشات التطبيق
        ├── home/
        ├── search/
        ├── category/
        ├── place_detail/
        ├── auth/
        ├── add_place/
        ├── admin/
        ├── favorites/
        └── profile/
```

---

## ✨ المميزات

| الميزة | الحالة |
|--------|--------|
| الصفحة الرئيسية مع بانر | ✅ |
| 9 أقسام كاملة | ✅ |
| صفحة تفاصيل المكان | ✅ |
| البحث والفلاتر | ✅ |
| إضافة مكان جديد | ✅ |
| تسجيل دخول Google + هاتف | ✅ |
| لوحة تحكم الأدمن | ✅ |
| المفضلة | ✅ |
| الموقع الجغرافي (GPS) | ✅ |
| Dark Mode أولاً | ✅ |
| دعم RTL عربي | ✅ |
| أنيميشن سلس | ✅ |
| Lazy Loading للصور | ✅ |
| تقييمات ومراجعات | ✅ |
| واتساب + اتصال مباشر | ✅ |
| Google Maps | ✅ |
| مشاركة المكان | ✅ |

---

## 🔧 التقنيات المستخدمة

- **Flutter** - إطار العمل
- **Supabase** - Backend (Auth + DB + Storage)
- **Riverpod** - State Management
- **GoRouter** - Navigation
- **Cairo Font** - الخط العربي
- **flutter_animate** - الأنيميشن
- **cached_network_image** - تحميل الصور
- **geolocator** - GPS
- **map_launcher** - فتح الخرائط
- **flutter_rating_bar** - التقييمات

---

## 💰 طرق الربح

1. **AdMob** - إعلانات banner + interstitial
2. **Premium Listings** - ظهور مميز في الصفحة الرئيسية
3. **Subscription** - اشتراكات مدفوعة لأصحاب المحلات

---

## 📱 متطلبات التشغيل

- **Android**: 5.0 (API 21) وأحدث
- **iOS**: 12.0 وأحدث

---

## 👨‍💻 للتواصل والدعم

- إضافة مكان: داخل التطبيق
- تقرير مشكلة: من صفحة الملف الشخصي
