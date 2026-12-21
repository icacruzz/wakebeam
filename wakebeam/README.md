# Wakebeam

Wakebeam adalah aplikasi pendamping jam alarm dan lampu bangun pintar. Aplikasi Android ini membantu mengatur alarm, melihat waktu di tiga zona Indonesia, dan mengendalikan perangkat Wakebeam melalui Wi-Fi.

## Fitur

- Alarm dengan jadwal berulang dan pilihan nada dering.
- Sinkronisasi waktu menggunakan NTP.
- Jam dunia Indonesia untuk WIB (UTC+7), WITA (UTC+8), dan WIT (UTC+9), dengan informasi cuaca kota.
- Timer dan stopwatch.
- Pilihan wallpaper, termasuk menerapkan wallpaper pada Android.
- Koneksi ke perangkat Wakebeam melalui Wi-Fi REST API untuk melihat status, mengatur waktu dan alarm, memilih nada buzzer dan tampilan, menguji atau menghentikan beam, serta mengunggah wallpaper.
- Penyimpanan data alarm secara lokal menggunakan Hive.

## Teknologi

- Flutter dan Dart
- Riverpod untuk state management
- Hive untuk penyimpanan lokal
- NTP (`ntp`) untuk sinkronisasi waktu
- Flutter Local Notifications untuk notifikasi alarm
- HTTP untuk komunikasi REST API dengan perangkat
- Open-Meteo untuk data cuaca pada jam dunia

## Persyaratan

- Flutter SDK yang memenuhi batas versi di `pubspec.yaml` (Dart 3.3 atau lebih baru)
- Android Studio atau Android SDK untuk menjalankan aplikasi Android
- Perangkat Wakebeam yang menyediakan REST API melalui Wi-Fi untuk fitur hardware

## Menjalankan aplikasi

```bash
flutter pub get
flutter run
```

Untuk membuat APK Android:

```bash
flutter build apk
```

Fitur menerapkan wallpaper menggunakan kemampuan Android. Fitur hardware memerlukan perangkat Wakebeam yang dapat dijangkau melalui jaringan Wi-Fi; alamat awalnya ditentukan di `lib/core/constants/api_constants.dart` dan dapat disesuaikan dari layar Hardware.

## Struktur proyek

```text
lib/
  app/          # Konfigurasi aplikasi dan tema
  core/         # Layanan dan konstanta bersama
  features/     # Alarm, hardware, jam dunia, timer, stopwatch, dan wallpaper
  shared/       # Widget bersama
assets/
  audio/        # Nada alarm bawaan
  images/       # Ilustrasi aplikasi
```

## Integrasi perangkat

Komunikasi hardware menggunakan REST API melalui Wi-Fi di `lib/features/hardware/data/services/wakebeam_api_service.dart`. Perangkat harus menyediakan endpoint yang digunakan aplikasi, seperti status, waktu, alarm, buzzer, kontrol beam, dan unggahan wallpaper. BLE tercantum sebagai dependency, tetapi alur integrasi hardware saat ini menggunakan REST API.
