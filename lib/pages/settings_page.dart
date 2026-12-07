import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/area_info.dart';
import 'about_page.dart';

/// BARU (UAS): halaman Pengaturan yang mengatur perilaku aplikasi secara
/// dinamis: tampilan (terang/gelap), lokasi (GPS atau manual), dan
/// pengingat masak harian. Semua pilihan tersimpan dan langsung berlaku.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: SettingsService.instance,
        builder: (context, _) {
          final s = SettingsService.instance;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---------------- Tampilan ----------------
              _GroupTitle(icon: Icons.palette_outlined, title: 'Tampilan'),
              Card(
                color: c.card,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Terang'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Gelap'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined),
                          label: Text('Sistem'),
                        ),
                      ],
                      selected: {s.themeMode},
                      onSelectionChanged: (value) => s.setThemeMode(value.first),
                    ),
                  ),
                ),
              ),

              // ---------------- Lokasi ----------------
              _GroupTitle(icon: Icons.location_on_outlined, title: 'Lokasi'),
              Card(
                color: c.card,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text('Deteksi lokasi otomatis',
                          style: TextStyle(color: c.textMain)),
                      subtitle: Text(
                        'Memakai GPS untuk menampilkan masakan khas negara tempatmu berada.',
                        style: TextStyle(color: c.textMuted),
                      ),
                      value: s.useGps,
                      onChanged: s.setUseGps,
                    ),
                    if (s.useGps) _LocationStatusTile(settings: s),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Negara pilihan manual',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textMain,
                            ),
                          ),
                          Text(
                            'Dipakai kalau GPS dimatikan atau negaramu belum ada di TheMealDB.',
                            style: TextStyle(color: c.textMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: AreaInfo.knownAreas.contains(s.manualArea)
                                ? s.manualArea
                                : SettingsService.defaultArea,
                            items: [
                              for (final area in AreaInfo.knownAreas)
                                DropdownMenuItem(
                                  value: area,
                                  child: Text(
                                    '${AreaInfo.of(area).flag}  ${AreaInfo.of(area).name}',
                                  ),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) s.setManualArea(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---------------- Pengingat ----------------
              _GroupTitle(
                  icon: Icons.notifications_active_outlined, title: 'Pengingat Masak'),
              Card(
                color: c.card,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text('Ingatkan saya setiap hari',
                          style: TextStyle(color: c.textMain)),
                      subtitle: Text(
                        'Notifikasi berisi ide resep acak dari TheMealDB.',
                        style: TextStyle(color: c.textMuted),
                      ),
                      value: s.reminderOn,
                      onChanged: (value) async {
                        final messenger = ScaffoldMessenger.of(context);
                        final ok = await s.setReminderOn(value);
                        if (!ok) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Izin notifikasi ditolak. Aktifkan lewat pengaturan HP.'),
                            ),
                          );
                        }
                      },
                    ),
                    ListTile(
                      enabled: s.reminderOn,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Waktu pengingat'),
                      subtitle: Text(s.reminderTime.format(context)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: !s.reminderOn
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: s.reminderTime,
                              );
                              if (picked != null) await s.setReminderTime(picked);
                            },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.notifications_outlined, color: c.highlight),
                      title: const Text('Coba tampilkan notifikasi'),
                      subtitle: const Text('Untuk memastikan notifikasi berfungsi.'),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final granted = await NotificationService.requestPermission();
                        if (!granted) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Izin notifikasi belum diberikan.'),
                            ),
                          );
                          return;
                        }
                        await NotificationService.showNow();
                      },
                    ),
                  ],
                ),
              ),

              // ---------------- Lainnya ----------------
              _GroupTitle(icon: Icons.info_outline, title: 'Lainnya'),
              Card(
                color: c.card,
                child: ListTile(
                  leading: Icon(Icons.soup_kitchen, color: c.highlight),
                  title: const Text('Tentang Dapurku'),
                  subtitle: const Text('Versi, sumber data, dan pembuat'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AboutPage.routeName),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _GroupTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.highlight),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: c.textMain,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status deteksi lokasi + tombol untuk mendeteksi ulang.
class _LocationStatusTile extends StatelessWidget {
  final SettingsService settings;

  const _LocationStatusTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final loading = settings.locationStatus == LocationStatus.loading;
    final error = settings.locationStatus == LocationStatus.error;

    String text;
    if (loading) {
      text = 'Membaca lokasi...';
    } else if (settings.locationStatus == LocationStatus.idle) {
      text = settings.detectedLabel == null
          ? 'Belum terdeteksi.'
          : 'Terakhir: ${settings.detectedLabel}';
    } else {
      text = settings.locationMessage;
    }

    return ListTile(
      leading: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              error ? Icons.location_off : Icons.my_location,
              color: error ? Colors.redAccent : c.highlight,
            ),
      title: Text(text, style: TextStyle(color: c.textMain, fontSize: 14)),
      trailing: TextButton(
        onPressed: loading ? null : settings.refreshLocation,
        child: const Text('Deteksi'),
      ),
    );
  }
}
