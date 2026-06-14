import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = [
    '/home',
    '/conditions',
    '/advisor',
    '/history',
    '/map',
    '/profile',
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index    = _tabs.indexOf(location);
    return index == -1 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex(context),
          onTap: (i) => context.go(_tabs[i]),
          items: const [
            BottomNavigationBarItem(
              icon:       Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label:      AppStrings.navDashboard,
            ),
            BottomNavigationBarItem(
              icon:       Icon(Icons.air_outlined),
              activeIcon: Icon(Icons.air),
              label:      AppStrings.navConditions,
            ),
            BottomNavigationBarItem(
              icon:       Icon(Icons.auto_awesome_outlined),
              activeIcon: Icon(Icons.auto_awesome),
              label:      AppStrings.navAdvisor,
            ),
            BottomNavigationBarItem(
              icon:       Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label:      AppStrings.navHistory,
            ),
            BottomNavigationBarItem(
              icon:       Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map),
              label:      'Map',
            ),
            BottomNavigationBarItem(
              icon:       Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label:      AppStrings.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}