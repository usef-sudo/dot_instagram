import 'package:dot_instagram/screens/profile_screen.dart';
import 'package:dot_instagram/features/theme/settings_screen.dart';
import 'package:flutter/material.dart';

import 'home_main_screen.dart';

class HomeWithCreateNavigationScreen extends StatefulWidget {
  final String currentUserId;

  const HomeWithCreateNavigationScreen(this.currentUserId, {super.key});

  @override
  State<HomeWithCreateNavigationScreen> createState() =>
      _HomeWithCreateNavigationScreenState();
}

class _HomeWithCreateNavigationScreenState
    extends State<HomeWithCreateNavigationScreen> {
  int currentIndex = 1; // 👈 default = Home (center)

  late final List<Widget> pages = [
    ProfileScreen(userId: widget.currentUserId),
    HomePage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(icon: Icons.person, index: 0),
          _navItem(icon: Icons.home, index: 1, isCenter: true),
          _navItem(icon: Icons.settings, index: 2),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required int index,
    bool isCenter = false,
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => currentIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(isCenter ? 12 : 8),
        decoration: isCenter
            ? BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? Colors.black : Colors.grey[300],
              )
            : null,
        child: Icon(
          icon,
          size: isCenter ? 30 : 26,
          color: isCenter
              ? (isSelected ? Colors.white : Colors.black)
              : (isSelected ? Colors.black : Colors.grey),
        ),
      ),
    );
  }
}
