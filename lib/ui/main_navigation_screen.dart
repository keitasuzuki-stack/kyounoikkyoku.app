import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'browse_screen.dart';
import 'profile_screen.dart';
import 'timeline_screen.dart';
import 'today_song_screen.dart';
import 'widgets/ad_bottom_banner.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const TimelineScreen(), // ブログ
    const TodaySongScreen(), // 今日の一曲
    const BrowseScreen(),
    const HomeScreen(),
    const ProfileScreen(), // マイページ
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBottomBanner(),
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _currentIndex,
            backgroundColor: Colors.black,
            selectedItemColor: Colors.deepPurple,
            unselectedItemColor: Colors.grey,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.article),
                label: 'ブログ',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.music_note),
                label: '今日の一曲',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore),
                label: '探す',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.label_outline),
                label: 'タグ付け',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'マイページ',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
