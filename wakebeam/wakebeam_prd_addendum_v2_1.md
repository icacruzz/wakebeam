# Product Requirements Document (PRD Addendum v2.1) — WakeBeam Mobile App

## 1. Ringkasan Pembaruan
Dokumen ini memperbarui spesifikasi integrasi aplikasi companion Flutter **WakeBeam** setelah migrasi arsitektur dari BLE ke **Wi-Fi Local REST API** (`http://wakebeam.local` dan IP lokal dinamis seperti `http://172.22.2.44`). 

Fitur utama yang dikontrol aplikasi meliputi:
1. **Sinkronisasi Jam & Kalender Otomatis/Manual** (terintegrasi penuh dengan kalender dinamis dan rollover hari/bulan/tahun di firmware).
2. **Pengaturan Jadwal Alarm & Kecepatan Kedip Bohlam / RPM** (`30 – 300 RPM`).
3. **Pemilihan Preset Nada Buzzer** (`4 preset` + fitur *preview*).
4. **Manajemen Wallpaper OLED** (6 ekspresi bawaan ESP32 + unggah gambar/GIF kustom `128x64` piksel ke penyimpanan internal LittleFS).

---

## 2. Arsitektur Koneksi & Provisioning
* **Wi-Fi Provisioning (`WakeBeam-Setup`):**
  * Perangkat ESP32 menggunakan *WiFiManager*. Jika belum terhubung ke jaringan sekitar, perangkat memancarkan hotspot terbuka **`WakeBeam-Setup`** (`192.168.4.1`) agar pengguna dapat memilih SSID router dan memasukkan password melalui ponsel.
  * Kredensial Wi-Fi tersimpan permanen di memori flash NVS perangkat.
* **Alamat Server API:**
  * **Primary URL:** `http://wakebeam.local` (mDNS).
  * **Fallback URL (Wajib di UI):** Kolom input IP Address manual di halaman pengaturan koneksi (contoh: `http://172.22.2.44`) karena beberapa jaringan kampus/publik memblokir trafik multicast mDNS.
* **Sinkronisasi State (`GET /api/status`):**
  * Dipanggil setiap kali aplikasi dibuka atau di-*refresh* untuk menyelaraskan UI Flutter dengan status aktual perangkat (waktu, tanggal, jadwal alarm, RPM aktif, preset nada buzzer, serta ketersediaan wallpaper kustom).

---

## 3. Spesifikasi Fungsional Fitur

### F1. Kalibrasi Jam & Kalender (`POST /api/time`)
* **Perilaku Firmware:**
  * Saat terhubung ke Wi-Fi berinternet, perangkat otomatis melakukan sinkronisasi waktu dan tanggal via **NTP (`UTC+7` WIB)**.
  * Jam dan kalender berjalan mandiri dengan *rollover* otomatis (termasuk tahun kabisat) dan tampil di layar utama OLED dalam format **`YYYY.MM.DD`** (saat alarm dalam kondisi *OFF*).
* **Kebutuhan UI Flutter:**
  * Menampilkan `date` dan `time` terkini dari `/api/status`.
  * **Tombol "Sync dengan Waktu HP":** Mengambil `DateTime.now()` dari HP dan langsung mengirim payload ke `POST /api/time` (berguna saat perangkat dipakai di ruangan tanpa koneksi internet).
  * **Date & Time Picker Manual:** Memungkinkan pengguna mengubah tahun, bulan, tanggal, jam, menit, dan detik secara manual.

### F2. Kontrol Alarm & Kecepatan Kedip Bohlam / RPM (`POST /api/alarm`)
* **Kebutuhan UI Flutter:**
  * Time Picker untuk mengatur jam & menit alarm serta *Switch* aktif/nonaktif (`enabled`).
  * **Slider Kecepatan Kedip (RPM):** Rentang **`30` hingga `300` RPM** (kelipatan `15`, default `120` RPM) dengan indikator visual kecepatan (*Pelan*, *Normal*, *Cepat*).
  * **Tombol Kontrol Cepat (`POST /api/control`):**
    * **"Tes Beam"** (`{"action": "TEST_BEAM"}`): Memicu kedipan bohlam AC dan bunyi buzzer sesuai pengaturan RPM & nada yang dipilih.
    * **"Matikan Alarm / Stop"** (`{"action": "STOP"}`): Menghentikan bunyi alarm atau mode tes seketika (ditampilkan menonjol saat `alarm.ringing == true`).

### F3. Pemilihan Preset Nada Buzzer (`POST /api/buzzer`)
* **Kebutuhan UI Flutter:**
  * Pilihan 4 preset nada alarm:
    * `0` — Sirine Klasik
    * `1` — Beep Cepat
    * `2` — Chime Lembut
    * `3` — Melodi WakeUp
  * **Tombol "Preview Bunyi":** Mengirim `{"tone_id": <id>, "preview": true}` sehingga perangkat langsung membunyikan sampel nada konfirmasi.

### F4. Galeri Ekspresi & Upload Wallpaper Kustom (`POST /api/face` & `POST /api/wallpaper/upload`)
* **Perilaku Firmware:**
  * Koleksi 6 ekspresi bawaan (`face_id: 0..5`) tersimpan aman di memori program (`PROGMEM`).
  * Wallpaper unggahan pengguna disimpan terpisah di partisi **LittleFS** (`/custom_wp.bin`) dengan **`face_id: 99`** dan dapat diakses baik melalui aplikasi maupun tombol fisik `FACE` di perangkat.
* **Kebutuhan UI Flutter:**
  * **Bagian Wajah Bawaan (`face_id: 0..5`):** Grid 6 kartu ekspresi (`0: Normal`, `1: Happy`, `2: Cool`, `3: Sleepy`, `4: Love`, `5: Focus`). Ketuk kartu untuk langsung mengirim `POST /api/face`.
  * **Bagian Wallpaper Kustom (`face_id: 99`):**
    * Kartu **"Custom Wallpaper"** (aktif dipilih jika `has_custom_wp == true` pada `/api/status`).
    * **Tombol "Upload Gambar / GIF":** Memilih media dari galeri HP, menampilkan **preview monokrom `128x64` piksel**, slider **Threshold Hitam-Putih (`0–255`)**, dan *toggle* **Invert Warna** sebelum diunggah.
* **Aturan Pengolahan Gambar di Sisi Flutter (Wajib):**
  * Aplikasi Flutter wajib mengubah gambar/GIF menjadi resolusi **`128x64` piksel** dan mengemasnya ke dalam format **raw binary monochrome `1024 byte/frame`** (horizontal MSB-first) sebelum dikirim.
  * Jumlah frame dibatasi maksimal **16 frame** (`16 KB`) agar memori Flash LittleFS ESP32 tetap optimal.

---

## 4. Kontrak Endpoint REST API (v2.1)

| Fitur | Method & Endpoint | Payload / Parameter | Respons Sukses |
| :--- | :--- | :--- | :--- |
| **Status Perangkat** | `GET /api/status` | *(Tidak ada body)* | JSON berisi `device`, `ip`, `wifi_rssi`, `date`, `time`, `alarm`, `beam_rpm`, `buzzer_tone`, `face_id`, `builtin_faces`, `has_custom_wp` |
| **Kalibrasi Waktu** | `POST /api/time` | `{"year":2026,"month":12,"day":10,"hour":17,"minute":38,"second":0}` | `{"status":"ok"}` |
| **Alarm & RPM** | `POST /api/alarm` | `{"hour":6,"minute":30,"enabled":true,"rpm":120}` | `{"status":"ok"}` |
| **Nada Buzzer** | `POST /api/buzzer` | `{"tone_id":0,"preview":true}` | `{"status":"ok"}` |
| **Pilih Wajah** | `POST /api/face` | `{"face_id":0}` *(0–5 bawaan, 99 custom)* | `{"status":"ok"}` |
| **Upload Wallpaper** | `POST /api/wallpaper/upload?frames=12&delay=125` | `multipart/form-data` field `file` (`frames * 1024` bytes) | `{"status":"ok","face_id":99}` |
| **Kontrol Cepat** | `POST /api/control` | `{"action":"STOP"}` atau `{"action":"TEST_BEAM"}` | `{"status":"ok"}` |

---

## 5. Penanganan Error & Edge Cases
* **Timeout Koneksi:** Gunakan batas waktu HTTP **3–5 detik**. Jika `http://wakebeam.local` gagal dijangkau (misalnya pada jaringan kampus yang memblokir mDNS), arahkan pengguna untuk memasukkan IP lokal perangkat secara manual.
* **Pemotongan Frame GIF:** Jika pengguna memilih file GIF dengan lebih dari 16 frame, aplikasi otomatis memotong (*clamp*) menjadi **16 frame pertama** dan menampilkan pemberitahuan singkat sebelum unggahan dimulai.