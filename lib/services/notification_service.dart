import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'api_service.dart';

/// BARU (UAS): notifikasi pengingat masak harian.
///
/// Memakai flutter_local_notifications. Notifikasi dijadwalkan lewat
/// `zonedSchedule` dengan `matchDateTimeComponents: DateTimeComponents.time`
/// sehingga berulang setiap hari pada jam yang dipilih pengguna.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _dailyId = 1;
  static const int _testId = 2;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'cooking_reminder',
      'Pengingat Masak',
      channelDescription: 'Pengingat harian untuk mencoba resep baru',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Dipanggil sekali di main().
  static Future<void> init() async {
    // 1. Database zona waktu, lalu zona waktu HP dipakai sebagai zona lokal.
    tz_data.initializeTimeZones();
    try {
      final dynamic info = await FlutterTimezone.getLocalTimezone();
      // Versi lama paket ini mengembalikan String, versi baru TimezoneInfo.
      final String name = info is String ? info : info.identifier as String;
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

    // 2. Inisialisasi plugin (ikon kecil notifikasi memakai ikon aplikasi).
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );
  }

  /// Android 13 ke atas wajib meminta izin POST_NOTIFICATIONS saat berjalan.
  /// Mengembalikan true kalau izin diberikan.
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// Menjadwalkan pengingat setiap hari pada [hour]:[minute].
  /// Teks notifikasi berisi nama resep acak dari API kalau internet tersedia.
  static Future<void> scheduleDaily(int hour, int minute) async {
    await _plugin.cancel(id: _dailyId);

    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (when.isBefore(now)) {
      when = when.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _dailyId,
      title: 'Waktunya masak! 🍲',
      body: await _buildBody(),
      scheduledDate: when,
      notificationDetails: _details,
      // inexact: tidak butuh izin alarm tepat, selisih paling lama beberapa menit.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelDaily() => _plugin.cancel(id: _dailyId);

  /// Menampilkan notifikasi saat itu juga, untuk mencoba tampilannya.
  static Future<void> showNow() async {
    await _plugin.show(
      id: _testId,
      title: 'Waktunya masak! 🍲',
      body: await _buildBody(),
      notificationDetails: _details,
    );
  }

  /// Isi notifikasi: nama resep acak dari random.php. Kalau gagal (misalnya
  /// tidak ada internet), dipakai kalimat umum.
  static Future<String> _buildBody() async {
    try {
      final meal = await ApiService.getRandomMeal();
      return 'Coba masak ${meal.name} (${meal.area}) hari ini. Buka Dapurku untuk resepnya.';
    } catch (_) {
      return 'Mau masak apa hari ini? Buka Dapurku untuk cari ide resep.';
    }
  }
}
