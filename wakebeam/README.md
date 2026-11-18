# Wakebeam

Wakebeam adalah aplikasi Flutter untuk membantu mengatur waktu bangun. Aplikasi ini menyediakan sinkronisasi waktu melalui NTP, alarm, pemilihan nada dering, serta pengaturan wallpaper. Integrasi dengan lampu pintar Wakebeam disiapkan melalui `HardwareBridgeService`.

## Fitur

- Menampilkan jam analog dan digital serta status sinkronisasi NTP.
- Membuat, mengubah, menghapus, dan mengatur alarm berulang.
- Memilih nada dering alarm dari perangkat.
- Memilih wallpaper dan menerapkannya pada Android.
- Menyimpan alarm dan status onboarding secara lokal menggunakan Hive.
- Menyediakan antarmuka integrasi perangkat lampu pintar. Implementasi saat ini masih berupa stub dan belum terhubung ke perangkat.

## Teknologi

- Flutter dan Dart
- Riverpod untuk state management
- Hive untuk penyimpanan lokal
- NTP untuk sinkronisasi waktu
- Flutter Local Notifications untuk notifikasi alarm

## Menjalankan aplikasi

Pastikan Flutter SDK dan perangkat atau emulator telah tersedia.

```bash
flutter pub get
flutter run
```

Untuk membuat APK Android:

```bash
flutter build apk
```

Pengaturan wallpaper hanya tersedia pada aplikasi Android. Pada platform lain, aplikasi akan menampilkan informasi bahwa fitur tersebut tidak tersedia.

## Struktur proyek

```text
lib/
  app/          # Konfigurasi aplikasi dan tema
  core/         # Layanan dan konstanta bersama
  features/     # Fitur alarm, onboarding, ringtone, waktu, dan wallpaper
  shared/       # Widget bersama
assets/images/  # Aset ilustrasi aplikasi
```

## Catatan integrasi perangkat

`lib/core/services/hardware_bridge_service.dart` mendefinisikan kontrak untuk mencari perangkat, menghubungkan perangkat, memicu lampu alarm, dan menyinkronkan jam perangkat. `HardwareBridgeStub` saat ini adalah implementasi kosong. Integrasi BLE, MQTT, atau protokol lain perlu ditambahkan sebelum kontrol perangkat dapat digunakan.
