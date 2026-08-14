import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/food_fab_icon.dart';
import '../add_taste/add_taste_screen.dart';
import '../collection/collection_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../profile/my_page_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _destinations = [
    NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: '홈'),
    NavigationDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore_rounded),
        label: '탐색'),
    NavigationDestination(
        icon: Icon(Icons.bookmarks_outlined),
        selectedIcon: Icon(Icons.bookmarks_rounded),
        label: '저장'),
    NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: '마이페이지'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          ExploreScreen(),
          CollectionScreen(),
          MyPageScreen(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Semantics(
        button: true,
        label: '맛 기록하기',
        child: FloatingActionButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTasteScreen()),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          child: const FoodFabIcon(size: 31),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index >= 2 ? _index + 1 : _index,
        height: 72,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFF1D8D3),
        destinations: [
          _destinations[0],
          _destinations[1],
          const NavigationDestination(icon: SizedBox(width: 54), label: ''),
          _destinations[2],
          _destinations[3],
        ],
        onDestinationSelected: (value) {
          if (value == 2) {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddTasteScreen()));
            return;
          }
          setState(() => _index = value > 2 ? value - 1 : value);
        },
      ),
    );
  }
}
