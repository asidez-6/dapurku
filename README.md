# Dapurku 🍲 (versi UAS)

Aplikasi resep masakan dunia berbasis **Flutter** yang mengambil data dari **[TheMealDB API](https://www.themealdb.com/api.php)**.
Ini kelanjutan project UTS (`uts_dapurku`) untuk Ujian Akhir Semester (UAS) Praktikum Pemrograman Mobile, kelas M.

> Repositori: [github.com/asidez-6/dapurku](https://github.com/asidez-6/dapurku)
> Versi UTS: tag [`uts-v1.0`](https://github.com/asidez-6/dapurku/releases/tag/uts-v1.0) · Versi UAS: cabang `main`

> Muhammad Ihsan Anshorudin · 240605110199
> Teknik Informatika, Fakultas Sains dan Teknologi, UIN Maulana Malik Ibrahim Malang

## Perubahan dari UTS ke UAS

| Aspek | UTS | UAS |
| --- | --- | --- |
| Jumlah tab | 3 (Beranda, Negara, Tentang) | 4 (Beranda, Negara, **Favorit**, **Pengaturan**); Tentang pindah ke Pengaturan |
| Halaman baru | - | **Favorit**, **Pengaturan** |
| Lokasi dinamis | - | **Masakan di Sekitarmu**: GPS -> negara -> resep khas negara itu |
| Pencarian | Nama resep | Nama resep **dan bahan** (`filter.php?i=`) |
| Video resep | Salin link | **Tonton di YouTube** (url_launcher) |
| Notifikasi | - | **Pengingat masak harian** (jam bisa diatur) |
| Tampilan | Terang | **Terang / Gelap / Ikuti sistem** |
| Penyimpanan lokal | - | Favorit dan pengaturan (shared_preferences) |

## Fitur Baru

- **Favorit**: tombol hati di halaman detail. Daftar tersimpan di perangkat, tetap ada setelah aplikasi ditutup.
- **Masakan di Sekitarmu**: di Beranda. Posisi GPS diubah menjadi nama negara (reverse geocoding), dicocokkan dengan daftar asal masakan TheMealDB, lalu resepnya ditampilkan. Jika GPS mati, izin ditolak, atau negaranya belum ada di API, dipakai negara pilihan manual dan pesan yang jelas.
- **Cari dari bahan**: pilih chip *Dari bahan* di kolom pencarian, contoh `chicken`.
- **Tonton di YouTube**: membuka video tutorial langsung dari halaman detail.
- **Pengingat masak**: notifikasi harian dengan ide resep acak. Jam diatur di Pengaturan, ada tombol uji notifikasi.
- **Pengaturan**: mode tampilan, deteksi lokasi (GPS/manual), dan pengingat.

## Endpoint API

| Fitur | Endpoint |
| --- | --- |
| Rekomendasi resep acak, isi notifikasi | `random.php` |
| Daftar kategori | `categories.php` |
| Resep per kategori | `filter.php?c={kategori}` |
| Daftar asal negara | `list.php?a=list` |
| Resep per negara, Masakan di Sekitarmu | `filter.php?a={negara}` |
| **Resep per bahan (baru)** | `filter.php?i={bahan}` |
| Cari resep berdasarkan nama | `search.php?s={kata}` |
| Detail resep | `lookup.php?i={id}` |

## Package

| Package | Fungsi |
| --- | --- |
| `http` | permintaan HTTP ke API (dari UTS) |
| `shared_preferences` | menyimpan favorit dan pengaturan |
| `geolocator` | mengambil koordinat GPS dan izin lokasi |
| `geocoding` | koordinat -> nama kota dan negara |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | jadwal notifikasi harian |
| `url_launcher` | membuka video YouTube |

## Struktur Folder

```
lib/
├─ main.dart                      # inisialisasi + MaterialApp (tema dinamis)
├─ models/                        # meal_category, meal_summary (+toJson), meal
├─ services/
│  ├─ api_service.dart            # semua request HTTP (+getMealsByIngredient)
│  ├─ favorites_service.dart      # BARU: favorit (ChangeNotifier + shared_preferences)
│  ├─ settings_service.dart       # BARU: tema, lokasi, pengingat
│  ├─ location_service.dart       # BARU: GPS + reverse geocoding
│  └─ notification_service.dart   # BARU: notifikasi terjadwal
├─ pages/
│  ├─ main_page.dart              # NavigationBar 4 tab
│  ├─ home_page.dart              # + Masakan di Sekitarmu, cari dari bahan
│  ├─ area_page.dart, meal_list_page.dart
│  ├─ meal_detail_page.dart       # + tombol favorit, tonton YouTube
│  ├─ favorites_page.dart         # BARU
│  ├─ settings_page.dart          # BARU
│  └─ about_page.dart
├─ widgets/                       # komponen yang dipakai ulang
└─ theme/app_theme.dart           # palet terang + gelap
test/
└─ dapurku_test.dart              # tes UTS + tes baru (favorit, toJson, kode negara)
```

## Cara Menjalankan

Baca **[PANDUAN_SETUP_ANDROID.md](PANDUAN_SETUP_ANDROID.md)**: ada pengaturan Gradle dan
`AndroidManifest.xml` yang wajib untuk GPS dan notifikasi. Singkatnya:

```bash
git clone https://github.com/asidez-6/dapurku.git
cd dapurku
flutter pub get
flutter run
flutter test
```

Prasyarat: Flutter 3.32 atau lebih baru, emulator/HP Android dengan internet.

## Sumber Data

[TheMealDB](https://www.themealdb.com/). Aplikasi memakai test key `1` untuk keperluan pengembangan dan edukasi.
