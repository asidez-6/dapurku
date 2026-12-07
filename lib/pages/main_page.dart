import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'area_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'settings_page.dart';

/// Halaman induk berisi NavigationBar dengan empat tab.
/// UTS: Beranda, Negara, Tentang.
/// UAS: Beranda, Negara, Favorit, Pengaturan (Tentang pindah ke Pengaturan).
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  static const routeName = '/';

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  // IndexedStack menyimpan semua tab, jadi data dan posisi scroll
  // tidak hilang saat berpindah tab.
  final List<Widget> _tabs = const [
    HomePage(),
    AreaPage(),
    FavoritesPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: c.card,
        indicatorColor: c.chip,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: c.highlight),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: const Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public, color: c.highlight),
            label: 'Negara',
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: c.highlight),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: c.highlight),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
