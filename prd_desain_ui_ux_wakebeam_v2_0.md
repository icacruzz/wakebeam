# Product Requirement Document (PRD) — Desain UI/UX Wakebeam v2.0

* **Nama Produk:** Wakebeam
* **Konsep Desain:** *Solaris Chronos* (Luminous Dark UI & Horological Precision)
* **Platform:** Mobile Application (Android & iOS — Flutter)
* **Tujuan Pembaruan:** Mentransformasi antarmuka aplikasi Wakebeam dari tampilan utilitas standar menjadi antarmuka premium yang merepresentasikan **simulasi cahaya fajar (*sunrise luminescence*)** dan **presisi waktu atomik**, tanpa merusak arsitektur sistem maupun *hardware bridge* yang sudah dibangun.

---

## 1. Filosofi Visual & Identitas

Wakebeam dirancang untuk digunakan di ruangan gelap (kamar tidur) dan diintegrasikan dengan perangkat lampu *smart wake-up light*. Oleh karena itu, antarmuka harus menghindari elemen Material Design datar yang kaku dan beralih ke prinsip berikut:

1. **Luminescence over Flat Color:** Cahaya tidak hanya diwakili oleh warna kuning/amber, tetapi oleh gradasi radial (*ambient glow*), pendaran lembut (*soft shadows*), dan pantulan cahaya pada tepi komponen.
2. **Horological Precision:** Menampilkan waktu layaknya instrumen kronometer presisi tinggi dengan garis skala halus (*tick marks*) dan tipografi angka monospaced yang stabil (*zero jitter*).
3. **Tactile & Calm Interaction:** Setiap interaksi (menggeser waktu, menyalakan alarm, melakukan sinkronisasi) harus terasa fisik melalui animasi berbasis fisika dan umpan balik getaran halus (*haptic feedback*).

---

## 2. Rekomendasi Skills & Rules untuk AI Coding Agent

Sebelum mengeksekusi kode UI, instruksikan *AI Coding Agent* (Cursor, Windsurf, Cline, Claude Code, dll.) untuk menerapkan aturan dan keahlian teknis berikut:

* **Custom Painting & Gradient Mastery (`CustomPainter`):** Wajib menggunakan `CustomPainter`, `SweepGradient`, dan `RadialGradient` untuk merender dial jam, skala detik melingkar, dan efek *ambient halo*, alih-alih menggunakan gambar statis atau widget bawaan yang kaku.
* **Glassmorphism & Layering Composition:** Menerapkan teknik komposisi `Stack`, `ClipRRect`, dan `BackdropFilter` (`ImageFilter.blur`) dengan border gradasi tipis untuk menciptakan kedalaman kaca gelap (*frosted dark glass*).
* **Physics-Based Animation & Motion:** Menggunakan `AnimationController`, `TweenAnimationBuilder`, dan kurva animasi non-linear (`Curves.easeInOutSine`, `Curves.easeOutExpo`) untuk efek denyut cahaya (*breathing animation*) dan transisi layar.
* **Haptic UX Engineering:** Menyematkan `HapticFeedback.selectionClick()` atau `HapticFeedback.lightImpact()` pada setiap interaksi geser (*wheel/dial picker*), tombol *toggle*, dan aksi sinkronisasi.
* **Strict Design Token Enforcement:** Dilarang keras menulis kode warna atau ukuran font secara *hardcoded* di dalam widget (seperti `Colors.amber` atau `Colors.black`). Seluruh komponen wajib memanggil konstanta dari `app_colors.dart` dan `app_typography.dart`.

---

## 3. Design System Tokens

### 3.1 Color & Luminescence System (`lib/app/theme/app_colors.dart`)

| Token Name | Hex / Value | Peran & Implementasi Visual |
| :--- | :--- | :--- |
| `canvasBase` | `#08090C` | *Deep Obsidian* — Latar belakang dasar paling bawah (ramah layar OLED). |
| `ambientHorizon` | `#2A1D0B` (45% opacity) | *Warm Horizon Glow* — Pusat gradasi radial di belakang jam utama. |
| `glassSurface` | `#161920` (75% opacity) | *Frosted Charcoal* — Latar belakang *card* & *modal* dengan efek blur `sigma: 16`. |
| `specularBorderTop` | `#FFFFFF` (15% opacity) | Pantulan cahaya tipis pada sisi atas *glass card*. |
| `specularBorderBottom` | `#FFFFFF` (3% opacity) | Bayangan tipis pada sisi bawah *glass card*. |
| `solarAmberStart` | `#FFB300` | Warna awal gradasi utama untuk elemen aktif & indikator cahaya. |
| `solarAmberEnd` | `#FF8F00` | Warna akhir gradasi utama untuk tombol aksi & aksen matahari. |
| `haloGlow` | `#F59E0B` (25% opacity) | Warna *BoxShadow* (`blurRadius: 32`, `spreadRadius: -4`) pada komponen aktif. |
| `textPrimary` | `#F8FAFC` | *Crisp White* — Angka jam utama, judul layar, dan teks aktif. |
| `textSecondary` | `#94A3B8` | *Slate Muted* — Label sekunder, sub-teks, dan indikator non-aktif. |
| `syncEmerald` | `#10B981` | *Emerald Pulse* — Indikator status sinkronisasi NTP berhasil. |

### 3.2 Tipografi & Skala (`lib/app/theme/app_typography.dart`)

* **Display Clock (Jam Utama):** *JetBrains Mono* atau *Space Mono*, `FontWeight.w300` / `w600`, ukuran `56sp`–`64sp`. Wajib menggunakan `fontFeatures: [FontFeature.tabularFigures()]` agar lebar angka seragam dan tidak bergoyang saat detik berjalan.
* **Section Headings:** *Plus Jakarta Sans*, `FontWeight.w600`, `letterSpacing: -0.5`.
* **Body & Micro-Labels:** *Inter*, `FontWeight.w400` / `w500`.

---

## 4. Spesifikasi Desain per Layar & Komponen

### 4.1 Navigasi Utama: Floating Glass Pill Bar
* Ganti `BottomNavigationBar` bawaan Material dengan **Floating Glass Navigation Bar** berbentuk kapsul (*stadium border*) yang melayang di bagian bawah layar (`margin: EdgeInsets.fromLTRB(24, 0, 24, 20)`).
* Menggunakan latar `glassSurface` dengan `BackdropFilter` blur dan *specular border*.
* Terdiri dari 3 menu utama dengan ikon minimalis dan titik cahaya (*glowing amber dot*) di bawah ikon yang sedang aktif:
  1. **Chronos** (Sinkronisasi Waktu NTP)
  2. **Alarms** (Manajemen Alarm & Simulasi Cahaya)
  3. **Ambience** (Nada Dering & Wallpaper)

### 4.2 Layar 1: Time Sync (`time_sync_screen.dart`)
* **Ambient Background:** Latar `canvasBase` dengan pancaran `RadialGradient` (`ambientHorizon`) tepat di tengah layar yang berdenyut lembut (*breathing animation* siklus 4 detik).
* **Hero Chronometer Widget (`CustomPainter`):**
  * Lingkaran jam hibrida berdiameter proporsional (`70%` lebar layar).
  * Perimeter lingkaran terdiri dari 60 garis skala (*tick marks*) yang menyala progresif berwarna `solarAmberStart` mengikuti detak detik waktu NTP.
  * Bagian tengah lingkaran menampilkan jam digital berukuran besar (`HH:mm`), diikuti indikator detik (`ss`) dan tanggal di bawahnya.
* **Live NTP Offset Pill:**
  * Kapsul transparan di bawah kronometer yang menampilkan selisih waktu atomik (contoh: `NTP SYNCED • +0.12s`) dengan titik indikator `syncEmerald` yang berkedip halus.
  * Tombol *Re-sync* terintegrasi di sisi kanan kapsul dengan animasi rotasi $360^\circ$ dan `HapticFeedback` saat ditekan.

### 4.3 Layar 2: Alarm Dashboard (`alarm_list_screen.dart`)
* **Dynamic "Next Wakeup" Header:**
  * Bagian atas layar menampilkan ringkasan hitung mundur menuju alarm aktif terdekat (contoh: *"Cahaya fajar menyala dalam 6 jam 24 menit"*) dilengkapi ikon matahari terbit minimalis.
* **Luminous Alarm Cards (`alarm_card_widget.dart`):**
  * **State Aktif:** Menggunakan `glassSurface` dengan *specular border* atas yang sedikit berpendar amber, angka jam menyala terang (`textPrimary`), dan pendaran cahaya hangat halus (`haloGlow`) di sisi kanan card.
  * **State Non-aktif:** Opasitas konten meredup menjadi `50%`, efek *glow* dimatikan, menciptakan kontras visual yang jelas antara alarm aktif dan mati.
  * **Custom Sun-Toggle Switch:** Mengganti widget `Switch` standar dengan toggle kapsul kustom. Saat aktif, bulatan di dalamnya berubah menjadi gradasi matahari (`solarAmberStart` ke `solarAmberEnd`) lengkap dengan *shadow glow*.
  * **Day Pills:** Indikator hari (`S S R K J S M`) berbentuk lingkaran kecil; hari yang dipilih memiliki latar amber transparan (`15% opacity`) dan teks amber terang.

### 4.4 Layar 3: Set Alarm Modal (`set_alarm_screen.dart`)
* Ditampilkan sebagai *Bottom Sheet* melayang dengan sudut atas membulat (`BorderRadius.vertical(top: Radius.circular(32))`) dan efek *frosted glass*.
* **Tactile Time Drum Picker:** Pemilih jam dan menit berukuran besar dengan efek magnifikasi (angka terpilih di tengah membesar dan menyala amber, angka di atas/bawah mengecil dan memudar) disertai `HapticFeedback.selectionClick()` setiap kali angka bergulir.
* **Sunrise Duration Slider (Kesiapan Hardware):** Kontrol geser visual untuk mengatur durasi transisi cahaya lampu sebelum alarm berbunyi (misal: *15 menit sebelum alarm*), menampilkan ilustrasi gradien perubahan cahaya dari merah redup ke kuning fajar hangat.

### 4.5 Layar 4: Ringtone & Wallpaper (`ringtone_picker_screen.dart` & `wallpaper_screen.dart`)
* **Ringtone Equalizer Visualizer:** Pada daftar pilihan nada dering bawaan aplikasi, saat audio di-*preview*, tampilkan animasi batang *equalizer* (5 bar vertikal) berwarna amber yang bergerak dinamis di samping judul nada dering.
* **Wallpaper Mockup Showcase:** Tampilan pilihan wallpaper disajikan dalam bentuk *carousel* kartu dengan bingkai menyerupai layar ponsel (*device frame*), lengkap dengan simulasi tampilan jam Wakebeam di atasnya agar pengguna dapat melihat pratinjau hasil akhir sebelum menekan tombol *Apply*.

---

## 5. Aturan Animasi & Transisi (Motion Guidelines)

1. **Staggered List Entrance:** Saat layar daftar alarm dibuka, setiap *alarm card* masuk secara berurutan dari bawah ke atas dengan jeda `50ms` menggunakan kombinasi `FadeTransition` dan `SlideTransition`.
2. **Ambient Breathing Cycle:** Pendaran cahaya latar di layar utama memiliki durasi siklus `4000ms` (membesar/menerang perlahan lalu meredup) dengan kurva `Curves.easeInOutSine`.
3. **Interactive Press State:** Seluruh tombol aksi utama menggunakan efek skala mikro (`scale: 0.96` saat ditekan) untuk memberikan kesan tombol fisik yang responsif.