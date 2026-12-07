import 'package:flutter/material.dart';

/// Palet warna aplikasi. Sejak UAS ada dua palet (terang dan gelap), jadi
/// warna tidak lagi `static const` tunggal. Setiap widget mengambil palet
/// yang sedang aktif lewat `AppColors.of(context)`.
///
/// Karena `of(context)` membaca Theme, widget otomatis dibangun ulang saat
/// pengguna mengganti mode terang/gelap di halaman Pengaturan.
class AppColors {
  final Color primary; // header, tombol, AppBar
  final Color primaryDark; // ujung gradasi header
  final Color highlight; // ikon/teks penting di atas kartu
  final Color background;
  final Color card;
  final Color field; // latar kolom input
  final Color accent;
  final Color textMain;
  final Color textMuted;
  final Color chip;
  final Color onChip;
  final Color placeholder;
  final Color overlay;

  const AppColors({
    required this.primary,
    required this.primaryDark,
    required this.highlight,
    required this.background,
    required this.card,
    required this.field,
    required this.accent,
    required this.textMain,
    required this.textMuted,
    required this.chip,
    required this.onChip,
    required this.placeholder,
    required this.overlay,
  });

  /// Tema hangat ala dapur: oranye labu, krem, dan cokelat (sama seperti UTS).
  static const AppColors light = AppColors(
    primary: Color(0xFFD35400),
    primaryDark: Color(0xFFA04000),
    highlight: Color(0xFFD35400),
    background: Color(0xFFFFF8F0),
    card: Colors.white,
    field: Colors.white,
    accent: Color(0xFF2E7D32),
    textMain: Color(0xFF3E2723),
    textMuted: Color(0xFF8D6E63),
    chip: Color(0xFFFFE0CC),
    onChip: Color(0xFFA04000),
    placeholder: Color(0xFFF3E5DA),
    overlay: Color(0x99000000),
  );

  /// Versi gelap: latar cokelat sangat tua, teks krem.
  static const AppColors dark = AppColors(
    primary: Color(0xFFB84A00),
    primaryDark: Color(0xFF7A3000),
    highlight: Color(0xFFFF9A5C),
    background: Color(0xFF1E1713),
    card: Color(0xFF2B211C),
    field: Color(0xFF33271F),
    accent: Color(0xFF81C784),
    textMain: Color(0xFFF5E6DA),
    textMuted: Color(0xFFBCA494),
    chip: Color(0xFF4A2E1D),
    onChip: Color(0xFFFFB98A),
    placeholder: Color(0xFF3A2D26),
    overlay: Color(0xA6000000),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);

  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.light.primary,
        brightness: brightness,
        primary: c.primary,
        surface: c.background,
      ),
      scaffoldBackgroundColor: c.background,
      appBarTheme: AppBarTheme(
        backgroundColor: c.primary,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        indicatorColor: c.chip,
      ),
      dividerColor: c.placeholder,
    );
  }
}
