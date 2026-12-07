# Panduan setup Dapurku (UAS)

Folder ini hanya berisi `lib/`, `test/`, dan `pubspec.yaml`. Folder `android/` dibuat Flutter.

## 1. Buat project, lalu salin kode

```bash
flutter create --org com.ihsan --project-name dapurku uas_dapurku_app
```

Salin isi folder ini (`lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`) ke dalam
`uas_dapurku_app`, timpa file yang ada. Lalu:

```bash
flutter pub get
```

> Paket notifikasi yang dipakai (`flutter_local_notifications ^20`) butuh **Flutter 3.32 atau lebih baru**.
> Cek dengan `flutter --version`. Kalau lebih lama: `flutter upgrade`.

## 2. android/app/build.gradle.kts (Flutter terbaru, Kotlin DSL)

```kotlin
android {
    // ... isi bawaan tetap

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true      // BARU
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }
    defaultConfig {
        // ... isi bawaan tetap
        multiDexEnabled = true                      // BARU
    }
}

dependencies {                                      // BARU (blok ini mungkin belum ada)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

Kalau file-nya `build.gradle` (Groovy), ubah menjadi:

```groovy
compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
    coreLibraryDesugaringEnabled true
}
defaultConfig { multiDexEnabled true }
dependencies { coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4' }
```

## 3. android/app/src/main/AndroidManifest.xml

Di dalam `<manifest>` (sebelum `<application>`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>

<queries>
    <intent>
        <action android:name="android.intent.action.VIEW"/>
        <data android:scheme="https"/>
    </intent>
</queries>
```

Di dalam `<application>` (setelah `</activity>`):

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

## 4. Jalankan

```bash
flutter clean
flutter run
```

Kalau build gagal dengan galat Kotlin/Gradle, jalankan `cd android && ./gradlew --stop` lalu `flutter clean`
dan ulangi (sama seperti di Modul 12).

## 5. Mencoba tiap fitur di emulator

| Fitur | Cara mencoba |
| --- | --- |
| Masakan di sekitarmu | Emulator: titik **...** > **Location**, isi koordinat, **Set Location**. Beranda: ketuk ikon target untuk deteksi ulang. Contoh: Tokyo (35.68, 139.69) menghasilkan masakan Jepang. |
| Favorit | Buka resep, ketuk ikon hati, lihat tab **Favorit**. Tutup aplikasi, buka lagi: tetap ada. |
| Cari dari bahan | Beranda: pilih chip **Dari bahan**, ketik `chicken`, Enter. |
| Video | Detail resep paling bawah: **Tonton di YouTube**. |
| Mode gelap | **Pengaturan** > **Tampilan** > **Gelap**. |
| Pengingat | **Pengaturan** > **Coba tampilkan notifikasi** (muncul langsung). Lalu aktifkan pengingat dan atur waktunya beberapa menit ke depan. |
