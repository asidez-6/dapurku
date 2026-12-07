import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

/// Halaman Tentang: penjelasan singkat aplikasi, sumber data, dan pembuat.
/// UTS: tab ketiga di NavigationBar. UAS: dibuka dari halaman Pengaturan,
/// karena tab diganti Favorit dan Pengaturan.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const routeName = '/about';

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: c.primary,
              child: const Icon(Icons.soup_kitchen, size: 42, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Dapurku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: c.textMain,
              ),
            ),
          ),
          Center(
            child: Text('Versi 2.0.0 (UAS)', style: TextStyle(color: c.textMuted)),
          ),
          const SizedBox(height: 20),
          Card(
            color: c.card,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Dapurku membantu kamu mencari ide masakan dari berbagai '
                'negara. Cari resep berdasarkan nama atau bahan yang ada di '
                'rumah, jelajahi per kategori atau asal negara, simpan resep '
                'favorit, dan lihat masakan khas negara tempatmu berada. '
                'Pengingat harian membantu kamu rutin mencoba resep baru.',
                textAlign: TextAlign.justify,
                style: TextStyle(height: 1.5, color: c.textMain),
              ),
            ),
          ),
          Card(
            color: c.card,
            child: ListTile(
              leading: Icon(Icons.new_releases_outlined, color: c.highlight),
              title: Text('Yang baru di UAS', style: TextStyle(color: c.textMain)),
              subtitle: Text(
                'Favorit, masakan di sekitarmu (GPS), cari dari bahan, '
                'buka video YouTube, pengingat masak, dan mode gelap.',
                style: TextStyle(color: c.textMuted),
              ),
              isThreeLine: true,
            ),
          ),
          Card(
            color: c.card,
            child: ListTile(
              leading: Icon(Icons.cloud_outlined, color: c.highlight),
              title: Text('Sumber data', style: TextStyle(color: c.textMain)),
              subtitle: Text('TheMealDB API\n${ApiService.baseUrl}',
                  style: TextStyle(color: c.textMuted)),
              isThreeLine: true,
            ),
          ),
          Card(
            color: c.card,
            child: ListTile(
              leading: Icon(Icons.person_outline, color: c.highlight),
              title: Text('Dibuat oleh', style: TextStyle(color: c.textMain)),
              subtitle: Text('Muhammad Ihsan Anshorudin\n240605110199',
                  style: TextStyle(color: c.textMuted)),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}
