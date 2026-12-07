import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';
import 'net_image.dart';

/// Kartu resep untuk grid: foto di atas, nama resep di bawah.
/// Sejak UAS, resep yang sudah difavoritkan diberi ikon hati kecil.
class MealCard extends StatelessWidget {
  final MealSummary meal;
  final VoidCallback onTap;

  const MealCard({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final subtitle = [meal.category, meal.area]
        .whereType<String>()
        .where((t) => t.isNotEmpty)
        .join(' • ');

    return Card(
      color: c.card,
      elevation: 1.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'meal-${meal.id}',
                    child: NetImage(url: meal.thumbnail, radius: 0),
                  ),
                  // Ikon hati ikut berubah saat favorit ditambah/dihapus.
                  ListenableBuilder(
                    listenable: FavoritesService.instance,
                    builder: (context, _) {
                      if (!FavoritesService.instance.isFavorite(meal.id)) {
                        return const SizedBox.shrink();
                      }
                      return const Positioned(
                        top: 6,
                        right: 6,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.favorite, size: 16, color: Colors.red),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: c.textMain,
                      height: 1.2,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
