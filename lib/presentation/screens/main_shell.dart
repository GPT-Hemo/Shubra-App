import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _tabs = [
    _Tab(AppRoutes.home, Icons.home_rounded, Icons.home_outlined, 'الرئيسية'),
    _Tab(AppRoutes.search, Icons.search_rounded, Icons.search, 'بحث'),
    _Tab(AppRoutes.addPlace, Icons.add_circle_rounded, Icons.add_circle_outline, 'إضافة'),
    _Tab(AppRoutes.favorites, Icons.favorite_rounded, Icons.favorite_border, 'المفضلة'),
    _Tab(AppRoutes.profile, Icons.person_rounded, Icons.person_outline, 'حسابي'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _tabs.asMap().entries.map((e) {
                final i = e.key;
                final tab = e.value;
                final selected = _currentIndex == i;
                return GestureDetector(
                  onTap: () {
                    setState(() => _currentIndex = i);
                    if (tab.route == AppRoutes.addPlace) {
                      context.push(tab.route);
                    } else {
                      context.go(tab.route);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.orange.withOpacity(0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected ? tab.activeIcon : tab.icon,
                          color: selected ? AppColors.orange : AppColors.textHint,
                          size: 24,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'Cairo',
                            color: selected ? AppColors.orange : AppColors.textHint,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ).animate(target: selected ? 1 : 0).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  final String route;
  final IconData activeIcon;
  final IconData icon;
  final String label;
  const _Tab(this.route, this.activeIcon, this.icon, this.label);
}
