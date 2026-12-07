import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_page.dart';

/// BARU (UAS): tab Favorit. Menampilkan resep yang ditandai dengan ikon hati.
/// Datanya tersimpan di perangkat (shared_preferences), jadi tidak hilang
/// walaupun aplikasi ditutup dan tetap tampil tanpa internet.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        content: const Text('Semua resep di daftar favorit akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await FavoritesService.instance.clear();
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder membangun ulang halaman setiap kali daftar favorit
    // berubah (notifyListeners dari FavoritesService).
    return ListenableBuilder(
      listenable: FavoritesService.instance,
      builder: (context, _) {
        final items = FavoritesService.instance.items;

        return Scaffold(
          appBar: AppBar(
            title: Text(items.isEmpty ? 'Favorit' : 'Favorit (${items.length})'),
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus semua',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClear(context),
                ),
            ],
          ),
          body: items.isEmpty
              ? const EmptyView(
                  icon: Icons.favorite_border,
                  message: 'Belum ada resep favorit.\n'
                      'Ketuk ikon hati di halaman resep untuk menyimpannya.',
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        (constraints.maxWidth / 200).floor().clamp(2, 5).toInt();
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) => MealCard(
                        meal: items[index],
                        onTap: () => Navigator.pushNamed(
                          context,
                          MealDetailPage.routeName,
                          arguments: items[index],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
