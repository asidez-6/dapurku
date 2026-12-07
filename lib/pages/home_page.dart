import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/meal_summary.dart';
import '../services/api_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/area_info.dart';
import '../widgets/category_card.dart';
import '../widgets/meal_card.dart';
import '../widgets/net_image.dart';
import '../widgets/section_title.dart';
import '../widgets/state_views.dart';
import 'meal_detail_page.dart';
import 'meal_list_page.dart';

/// Tab Beranda: kolom pencarian, rekomendasi acak, masakan di sekitar
/// pengguna (baru di UAS), dan kategori.
///
/// Tiga permintaan API berjalan bersamaan dan masing-masing punya
/// FutureBuilder sendiri, sehingga kondisi loading/error tiap bagian
/// tidak saling menunggu.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Future disimpan di State supaya permintaan tidak dikirim ulang
  // setiap kali build() dipanggil.
  late Future<Meal> _futureRandom;
  late Future<List<MealCategory>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _futureRandom = ApiService.getRandomMeal();
    _futureCategories = ApiService.getCategories();

    // BARU (UAS): deteksi lokasi sekali saat aplikasi dibuka.
    // Dijalankan setelah frame pertama karena refreshLocation() memanggil
    // notifyListeners() dan tidak boleh terjadi di tengah proses build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (SettingsService.instance.useGps) {
        SettingsService.instance.refreshLocation();
      }
    });
  }

  void _reloadRandom() {
    setState(() => _futureRandom = ApiService.getRandomMeal());
  }

  void _reloadCategories() {
    setState(() => _futureCategories = ApiService.getCategories());
  }

  /// Tarik-untuk-refresh: muat ulang semua bagian, termasuk lokasi.
  Future<void> _refreshAll() async {
    _reloadRandom();
    _reloadCategories();
    if (SettingsService.instance.useGps) {
      SettingsService.instance.refreshLocation();
    }
    try {
      await Future.wait([_futureRandom, _futureCategories]);
    } catch (_) {
      // Error sudah ditampilkan oleh masing-masing FutureBuilder.
    }
  }

  void _search(String keyword, bool byIngredient) {
    Navigator.pushNamed(
      context,
      MealListPage.routeName,
      arguments: byIngredient
          ? MealListArgs.ingredient(keyword)
          : MealListArgs.search(keyword),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshAll,
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _Header(onSearch: _search),

          // ---------- Rekomendasi (random.php) ----------
          SectionTitle(
            title: 'Rekomendasi Hari Ini',
            actionLabel: 'Acak',
            actionIcon: Icons.shuffle,
            onAction: _reloadRandom,
          ),
          FutureBuilder<Meal>(
            future: _futureRandom,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 220,
                  child: LoadingView(message: 'Mencari resep untukmu...'),
                );
              }
              if (snapshot.hasError) {
                return ErrorView(
                  message: snapshot.error.toString(),
                  onRetry: _reloadRandom,
                );
              }
              return _RecommendationCard(meal: snapshot.data!);
            },
          ),

          // ---------- BARU: Masakan di sekitarmu (filter.php?a=) ----------
          const _NearbySection(),

          // ---------- Kategori (categories.php) ----------
          const SectionTitle(title: 'Kategori Masakan'),
          FutureBuilder<List<MealCategory>>(
            future: _futureCategories,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 200,
                  child: LoadingView(message: 'Memuat kategori...'),
                );
              }
              if (snapshot.hasError) {
                return ErrorView(
                  message: snapshot.error.toString(),
                  onRetry: _reloadCategories,
                );
              }
              final categories = snapshot.data ?? [];
              if (categories.isEmpty) {
                return const EmptyView(message: 'Kategori belum tersedia.');
              }
              return _CategoryGrid(categories: categories);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Bagian atas: sapaan, kolom pencarian, dan pilihan mode cari
/// (nama resep atau bahan).
class _Header extends StatefulWidget {
  final void Function(String keyword, bool byIngredient) onSearch;

  const _Header({required this.onSearch});

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  bool _byIngredient = false; // BARU (UAS): cari dari bahan

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 20, // jarak dari status bar
        16,
        20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.primary, c.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.soup_kitchen, color: Colors.white, size: 30),
              SizedBox(width: 8),
              Text(
                'Dapurku',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Mau masak apa hari ini?',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 16),
          TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                widget.onSearch(value.trim(), _byIngredient);
              }
            },
            decoration: InputDecoration(
              hintText: _byIngredient
                  ? 'Bahan yang ada, contoh: chicken, garlic'
                  : 'Cari resep, contoh: chicken, soup, cake',
              hintStyle: TextStyle(color: c.textMuted),
              prefixIcon: Icon(
                _byIngredient ? Icons.egg_alt_outlined : Icons.search,
                color: c.textMuted,
              ),
              filled: true,
              fillColor: c.field,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ModeChip(
                label: 'Nama resep',
                selected: !_byIngredient,
                onTap: () => setState(() => _byIngredient = false),
              ),
              const SizedBox(width: 8),
              _ModeChip(
                label: 'Dari bahan',
                selected: _byIngredient,
                onTap: () => setState(() => _byIngredient = true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: Colors.white,
      backgroundColor: Colors.white24,
      side: BorderSide.none,
      labelStyle: TextStyle(
        color: selected ? c.primary : Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Kartu besar untuk resep acak dari random.php.
class _RecommendationCard extends StatelessWidget {
  final Meal meal;

  const _RecommendationCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final width = MediaQuery.of(context).size.width;
    // Tinggi kartu mengikuti lebar layar, dibatasi agar pas di tablet.
    final height = (width * 0.55).clamp(180.0, 320.0).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(
          context,
          MealDetailPage.routeName,
          arguments: meal.toSummary(),
        ),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: NetImage(url: meal.thumbnail, radius: 18)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.overlay,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${meal.category} • ${meal.area} • ${meal.ingredients.length} bahan',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// BARU (UAS): daftar resep khas negara tempat pengguna berada.
///
/// Alurnya: lokasi (GPS atau pilihan manual) -> nilai `strArea` TheMealDB
/// -> `filter.php?a=` -> daftar horizontal. Bagian ini mendengarkan
/// SettingsService, jadi langsung berganti begitu lokasi terbaca atau
/// pengguna memilih negara lain di halaman Pengaturan.
class _NearbySection extends StatefulWidget {
  const _NearbySection();

  @override
  State<_NearbySection> createState() => _NearbySectionState();
}

class _NearbySectionState extends State<_NearbySection> {
  String? _area;
  Future<List<MealSummary>>? _future;

  void _load(String area) {
    _area = area;
    _future = ApiService.getMealsByArea(area);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final settings = SettingsService.instance;
        final area = settings.effectiveArea;
        // Permintaan baru dikirim hanya kalau negaranya berubah.
        if (area != _area || _future == null) _load(area);
        final info = AreaInfo.of(area);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: 'Masakan di Sekitarmu',
              actionLabel: 'Semua',
              onAction: () => Navigator.pushNamed(
                context,
                MealListPage.routeName,
                arguments: MealListArgs.area(area),
              ),
            ),
            _LocationBar(settings: settings, info: info),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<MealSummary>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingView(message: 'Memuat masakan...');
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: snapshot.error.toString(),
                      onRetry: () => setState(() => _load(area)),
                    );
                  }
                  final meals = (snapshot.data ?? []).take(12).toList();
                  if (meals.isEmpty) {
                    return EmptyView(
                      message: 'Belum ada resep untuk masakan ${info.name}.',
                    );
                  }
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    itemCount: meals.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => SizedBox(
                      width: 150,
                      child: MealCard(
                        meal: meals[index],
                        onTap: () => Navigator.pushNamed(
                          context,
                          MealDetailPage.routeName,
                          arguments: meals[index],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Baris status lokasi di atas daftar "Masakan di Sekitarmu".
class _LocationBar extends StatelessWidget {
  final SettingsService settings;
  final AreaInfo info;

  const _LocationBar({required this.settings, required this.info});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final loading =
        settings.useGps && settings.locationStatus == LocationStatus.loading;

    String text;
    IconData icon = Icons.location_on;
    if (!settings.useGps) {
      text = 'Negara pilihan manual: ${info.flag} ${info.name}';
      icon = Icons.edit_location_alt_outlined;
    } else if (loading) {
      text = 'Membaca lokasi...';
    } else if (settings.locationStatus == LocationStatus.error) {
      text = '${settings.locationMessage}\n'
          'Menampilkan masakan ${info.flag} ${info.name}.';
      icon = Icons.location_off;
    } else if (settings.detectedLabel != null) {
      text = '${settings.detectedLabel} → masakan ${info.flag} ${info.name}';
    } else {
      text = 'Lokasi belum terdeteksi. Menampilkan masakan ${info.flag} ${info.name}.';
      icon = Icons.location_searching;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Row(
        children: [
          loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(icon, size: 18, color: c.highlight),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.textMuted, fontSize: 13),
            ),
          ),
          if (settings.useGps && !loading)
            IconButton(
              tooltip: 'Deteksi ulang lokasi',
              icon: Icon(Icons.my_location, size: 20, color: c.highlight),
              onPressed: settings.refreshLocation,
            ),
        ],
      ),
    );
  }
}

/// Grid kategori. Jumlah kolom menyesuaikan lebar layar (responsif).
class _CategoryGrid extends StatelessWidget {
  final List<MealCategory> categories;

  const _CategoryGrid({required this.categories});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 130).floor().clamp(3, 6).toInt();
        return GridView.builder(
          // GridView di dalam ListView: tinggi mengikuti isi, scroll ikut induk.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return CategoryCard(
              category: category,
              onTap: () => Navigator.pushNamed(
                context,
                MealListPage.routeName,
                arguments: MealListArgs.category(category),
              ),
            );
          },
        );
      },
    );
  }
}
