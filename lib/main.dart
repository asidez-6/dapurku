import 'package:flutter/material.dart';

import 'pages/about_page.dart';
import 'pages/main_page.dart';
import 'pages/meal_detail_page.dart';
import 'pages/meal_list_page.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib dipanggil dulu karena ada kode async (plugin) sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Data tersimpan dibaca sebelum aplikasi tampil, supaya tema dan
  // favorit sudah benar sejak frame pertama.
  await SettingsService.instance.load();
  await FavoritesService.instance.load();

  try {
    await NotificationService.init();
    // Tidak di-await: isi notifikasi diambil dari internet dan tidak boleh
    // menahan aplikasi tampil.
    SettingsService.instance.restoreReminder().catchError((_) {});
  } catch (_) {
    // Kalau notifikasi gagal disiapkan, fitur lain tetap berjalan.
  }

  runApp(const DapurkuApp());
}

class DapurkuApp extends StatelessWidget {
  const DapurkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Mendengarkan SettingsService: mode terang/gelap langsung berganti
    // begitu pengguna memilihnya di halaman Pengaturan.
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Dapurku',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: SettingsService.instance.themeMode,
          initialRoute: MainPage.routeName,
          routes: {
            MainPage.routeName: (context) => const MainPage(),
            MealListPage.routeName: (context) => const MealListPage(),
            MealDetailPage.routeName: (context) => const MealDetailPage(),
            AboutPage.routeName: (context) => const AboutPage(),
          },
        );
      },
    );
  }
}
