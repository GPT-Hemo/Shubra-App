class AppConstants {
  AppConstants._();

  static const String appName = 'دليل شبرا';
  static const String appNameEn = 'Shobra Guide';
  static const String appVersion = '1.0.0';

  // Supabase
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Tables
  static const String placesTable = 'places';
  static const String categoriesTable = 'categories';
  static const String reviewsTable = 'reviews';
  static const String favoritesTable = 'favorites';
  static const String usersTable = 'users';

  // Storage buckets
  static const String placeImagesBucket = 'place-images';
  static const String avatarsBucket = 'avatars';

  // Pagination
  static const int pageSize = 20;

  // Map
  static const double shobraLat = 30.1286;
  static const double shobraLng = 31.2422;
  static const double defaultRadius = 5.0; // km

  // Cache
  static const Duration cacheExpiry = Duration(hours: 2);

  // AdMob
  static const String bannerAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String interstitialAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
}

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String search = '/search';
  static const String category = '/category';
  static const String placeDetail = '/place';
  static const String addPlace = '/add-place';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String login = '/login';
  static const String admin = '/admin';
  static const String adminPlaces = '/admin/places';
  static const String adminReviews = '/admin/reviews';
}

class AppShobra {
  AppShobra._();

  static const List<String> districts = [
    'شبرا الخيمة',
    'أول شبرا الخيمة',
    'ثاني شبرا الخيمة',
    'ثالث شبرا الخيمة',
    'رابع شبرا الخيمة',
    'المنطقة الصناعية',
    'كفر طهرمس',
    'السواح',
    'الشيخ زايد',
    'عزبة النخل',
    'المرج',
    'بهتيم',
    'القباري',
    'المنتزه',
    'حدائق الأهرام',
    'الزاوية الحمراء',
  ];
}
