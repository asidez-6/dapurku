import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/area_info.dart';
import 'location_service.dart';
import 'notification_service.dart';

enum LocationStatus { idle, loading, success, error }

/// BARU (UAS): semua pengaturan aplikasi dalam satu tempat.
///
/// - Mode tampilan (terang / gelap / ikuti sistem)
/// - Lokasi: otomatis lewat GPS atau negara yang dipilih manual
/// - Pengingat masak: aktif/nonaktif dan jamnya
///
/// Semuanya disimpan di shared_preferences. Kelas ini [ChangeNotifier],
/// jadi MaterialApp (tema) dan Beranda (bagian "Masakan di Sekitarmu")
/// otomatis berubah begitu pengaturan diubah.
class SettingsService extends ChangeNotifier {
  SettingsService._();

  static final SettingsService instance = SettingsService._();

  static const String defaultArea = 'Indonesian';

  late SharedPreferences _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  bool _useGps = true;
  String _manualArea = defaultArea;
  bool _reminderOn = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 16, minute: 0);

  // Hasil deteksi lokasi terakhir.
  LocationStatus _locationStatus = LocationStatus.idle;
  String _locationMessage = '';
  String? _detectedArea;
  String? _detectedLabel;

  ThemeMode get themeMode => _themeMode;
  bool get useGps => _useGps;
  String get manualArea => _manualArea;
  bool get reminderOn => _reminderOn;
  TimeOfDay get reminderTime => _reminderTime;
  LocationStatus get locationStatus => _locationStatus;
  String get locationMessage => _locationMessage;
  String? get detectedLabel => _detectedLabel;

  /// Negara masakan yang dipakai di Beranda. GPS dipakai kalau aktif dan
  /// negaranya dikenali TheMealDB, kalau tidak dipakai pilihan manual.
  String get effectiveArea =>
      (_useGps && _detectedArea != null) ? _detectedArea! : _manualArea;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _themeMode = ThemeMode.values[
        (_prefs.getInt('theme_mode') ?? ThemeMode.system.index)
            .clamp(0, ThemeMode.values.length - 1)
            .toInt()];
    _useGps = _prefs.getBool('use_gps') ?? true;
    _manualArea = _prefs.getString('manual_area') ?? defaultArea;
    _reminderOn = _prefs.getBool('reminder_on') ?? false;
    _reminderTime = TimeOfDay(
      hour: _prefs.getInt('reminder_hour') ?? 16,
      minute: _prefs.getInt('reminder_minute') ?? 0,
    );
    // Lokasi terakhir dipakai dulu, supaya Beranda langsung terisi
    // sebelum GPS selesai membaca posisi.
    _detectedArea = _prefs.getString('detected_area');
    _detectedLabel = _prefs.getString('detected_label');
    notifyListeners();
  }

  // ---------------- Tampilan ----------------

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setInt('theme_mode', mode.index);
  }

  // ---------------- Lokasi ----------------

  Future<void> setUseGps(bool value) async {
    _useGps = value;
    notifyListeners();
    await _prefs.setBool('use_gps', value);
    if (value) await refreshLocation();
  }

  Future<void> setManualArea(String area) async {
    _manualArea = area;
    notifyListeners();
    await _prefs.setString('manual_area', area);
  }

  /// Membaca lokasi lewat GPS, lalu mencocokkan negaranya dengan area
  /// TheMealDB. Status loading/error disimpan supaya bisa ditampilkan.
  Future<void> refreshLocation() async {
    if (_locationStatus == LocationStatus.loading) return;
    _locationStatus = LocationStatus.loading;
    _locationMessage = 'Membaca lokasi...';
    notifyListeners();

    try {
      final place = await LocationService.detect();
      final area = AreaInfo.areaFromCountryCode(place.countryCode);

      _detectedLabel = place.label;
      _detectedArea = area;
      _locationStatus = LocationStatus.success;
      _locationMessage = area == null
          ? 'Belum ada resep khas ${place.country} di TheMealDB. '
              'Dipakai negara pilihan manual.'
          : 'Lokasi terdeteksi: ${place.label}';

      await _prefs.setString('detected_label', place.label);
      if (area == null) {
        await _prefs.remove('detected_area');
      } else {
        await _prefs.setString('detected_area', area);
      }
    } on LocationException catch (e) {
      _locationStatus = LocationStatus.error;
      _locationMessage = e.message;
    } catch (_) {
      _locationStatus = LocationStatus.error;
      _locationMessage = 'Lokasi tidak bisa dibaca.';
    }
    notifyListeners();
  }

  // ---------------- Pengingat masak ----------------

  /// Mengembalikan false kalau pengguna menolak izin notifikasi.
  Future<bool> setReminderOn(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted) return false;
      _reminderOn = true;
      await NotificationService.scheduleDaily(
          _reminderTime.hour, _reminderTime.minute);
    } else {
      _reminderOn = false;
      await NotificationService.cancelDaily();
    }
    await _prefs.setBool('reminder_on', _reminderOn);
    notifyListeners();
    return true;
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTime = time;
    await _prefs.setInt('reminder_hour', time.hour);
    await _prefs.setInt('reminder_minute', time.minute);
    if (_reminderOn) {
      await NotificationService.scheduleDaily(time.hour, time.minute);
    }
    notifyListeners();
  }

  /// Dipanggil saat aplikasi dibuka: jadwal diperbarui supaya isi
  /// notifikasi berikutnya memakai resep acak yang baru.
  Future<void> restoreReminder() async {
    if (_reminderOn) {
      await NotificationService.scheduleDaily(
          _reminderTime.hour, _reminderTime.minute);
    }
  }
}
