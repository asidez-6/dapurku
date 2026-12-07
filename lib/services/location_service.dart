import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Kesalahan saat mengambil lokasi. [message] sudah berbahasa Indonesia
/// dan langsung bisa ditampilkan ke pengguna.
class LocationException implements Exception {
  final String message;

  const LocationException(this.message);

  @override
  String toString() => message;
}

/// Hasil deteksi lokasi: kota dan negara tempat pengguna berada.
class DetectedLocation {
  final String? city;
  final String country;
  final String? countryCode; // kode ISO 2 huruf, contoh: ID

  const DetectedLocation({
    required this.country,
    this.city,
    this.countryCode,
  });

  String get label => city == null || city!.isEmpty ? country : '$city, $country';
}

/// BARU (UAS): mendeteksi lokasi pengguna secara dinamis.
///
/// Alurnya sama dengan Modul 12: cek GPS aktif -> minta izin -> ambil posisi
/// (latitude/longitude) -> reverse geocoding menjadi nama kota dan negara.
class LocationService {
  static Future<DetectedLocation> detect() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationException(
          'Layanan lokasi (GPS) belum aktif. Aktifkan dulu di pengaturan HP.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('Izin lokasi ditolak.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
          'Izin lokasi ditolak permanen. Ubah lewat pengaturan aplikasi di HP.');
    }

    try {
      // Akurasi rendah sudah cukup karena yang dicari hanya negara/kota,
      // dan lebih cepat serta hemat baterai.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) {
        throw const LocationException('Nama lokasi tidak ditemukan.');
      }

      final p = placemarks.first;
      final city = _firstNotEmpty([p.locality, p.subAdministrativeArea]);
      final country = _firstNotEmpty([p.country]) ?? 'Tidak diketahui';
      return DetectedLocation(
        city: city,
        country: country,
        countryCode: p.isoCountryCode,
      );
    } on LocationException {
      rethrow;
    } catch (_) {
      // Termasuk TimeoutException dan kegagalan reverse geocoding.
      throw const LocationException(
          'Gagal membaca lokasi. Pastikan GPS aktif dan ada koneksi internet.');
    }
  }

  static String? _firstNotEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
