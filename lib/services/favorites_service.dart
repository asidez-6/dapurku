import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_summary.dart';

/// BARU (UAS): daftar resep favorit yang disimpan di perangkat.
///
/// Data disimpan sebagai List<String> berisi JSON di shared_preferences,
/// jadi tetap ada setelah aplikasi ditutup. Kelas ini memakai
/// [ChangeNotifier]: setiap perubahan memanggil notifyListeners(), sehingga
/// halaman Favorit dan tombol hati di halaman detail ikut diperbarui.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  /// Satu objek dipakai bersama oleh seluruh aplikasi.
  static final FavoritesService instance = FavoritesService._();

  static const _key = 'favorites';

  final List<MealSummary> _items = [];

  List<MealSummary> get items => List.unmodifiable(_items);

  bool isFavorite(String id) => _items.any((m) => m.id == id);

  /// Dipanggil sekali di main() sebelum aplikasi tampil.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    _items.clear();
    for (final text in raw) {
      try {
        final json = jsonDecode(text);
        if (json is Map<String, dynamic>) {
          _items.add(MealSummary.fromJson(json));
        }
      } catch (_) {
        // Data rusak dilewati supaya aplikasi tetap bisa jalan.
      }
    }
    notifyListeners();
  }

  /// Tambah ke favorit kalau belum ada, hapus kalau sudah ada.
  /// Mengembalikan true bila resep sekarang menjadi favorit.
  Future<bool> toggle(MealSummary meal) async {
    final index = _items.indexWhere((m) => m.id == meal.id);
    final nowFavorite = index < 0;
    if (nowFavorite) {
      _items.insert(0, meal); // yang terbaru di paling atas
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
    await _save();
    return nowFavorite;
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _items.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
