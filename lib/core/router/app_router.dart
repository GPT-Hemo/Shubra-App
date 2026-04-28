import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../presentation/screens/main_shell.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/category/category_screen.dart';
import '../../presentation/screens/place_detail/place_detail_screen.dart';
import '../../presentation/screens/auth/auth_screen.dart';
import '../../presentation/screens/add_place/add_place_screen.dart';
import '../../presentation/screens/admin/admin_screen.dart';
import '../../presentation/screens/favorites/favorites_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (_, __) => _page(const HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.favorites,
            pageBuilder: (_, __) => _page(const FavoritesScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (_, __) => _page(const ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (_, __) => _slide(const SearchScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, __) => _slide(const AuthScreen()),
      ),
      GoRoute(
        path: AppRoutes.addPlace,
        pageBuilder: (_, __) => _slideUp(const AddPlaceScreen()),
      ),
      GoRoute(
        path: AppRoutes.admin,
        pageBuilder: (_, __) => _slide(const AdminScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.category}/:id',
        pageBuilder: (_, state) => _slide(
          CategoryScreen(categoryId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        path: AppRoutes.category,
        pageBuilder: (_, __) => _slide(const CategoryScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.placeDetail}/:id',
        pageBuilder: (_, state) => _slide(
          PlaceDetailScreen(placeId: state.pathParameters['id']!),
        ),
      ),
    ],
  );
});

Page<void> _page(Widget child) => NoTransitionPage(child: child);

Page<void> _slide(Widget child) => CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, anim, __, c) =>
          SlideTransition(position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(anim), child: c),
    );

Page<void> _slideUp(Widget child) => CustomTransitionPage(
      child: child,
      transitionsBuilder: (_, anim, __, c) =>
          SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(anim), child: c),
    );
