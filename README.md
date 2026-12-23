<div align="center">

# CekGizi

**Aplikasi pendamping edukasi dan pemantauan gizi balita usia 6-59 bulan untuk orang tua Indonesia.**

[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](#platform-dan-kompatibilitas)
[![Flutter](https://img.shields.io/badge/Flutter-3.32.8-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%2B%20Edge%20Functions-3FCF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![AI](https://img.shields.io/badge/AI-Gemini%20via%20Edge%20Function-4285F4?logo=google&logoColor=white)](#aturan-domain-dan-keselamatan-ai)

</div>

> **CekGizi adalah alat bantu edukasi dan pemantauan gizi balita (6-59 bulan), bukan alat diagnosis.** Aplikasi ini membantu orang tua mencatat keragaman pangan harian lewat Piring Hari Ini, memahami pertumbuhan anak berdasarkan standar antropometri Permenkes 2/2020 lewat layar Tumbuh, dan mendapatkan jawaban gizi umum yang aman lewat Tanya Gizi.
>
> **Purpose:** membuat pemantauan gizi harian terasa sederhana, hangat, dan tidak menghakimi. Perhitungan inti sepenuhnya deterministik dan berjalan offline dari aset lokal, sementara AI hanya dipakai untuk mengenali makanan dari foto dan menjawab pertanyaan gizi umum melalui Edge Function dengan batas keamanan yang ketat.

<p align="center">
  <img src="assets/images/cek-gizi.presentation.jpg" alt="Cuplikan aplikasi CekGizi: Beranda, Makan (Hari ini), dan Tanya Gizi" width="100%">
</p>
<p align="center"><sub>Cuplikan aplikasi: Beranda, Makan (Hari ini), dan Tanya Gizi.</sub></p>

## Daftar Isi

- [Platform dan Kompatibilitas](#platform-dan-kompatibilitas)
- [Download APK (Menyusul)](#download-apk-menyusul)
- [Tentang CekGizi](#tentang-cekgizi)
- [Fitur Utama](#fitur-utama)
- [Teknologi](#teknologi)
- [Arsitektur dan Struktur Proyek](#arsitektur-dan-struktur-proyek)
- [Prasyarat](#prasyarat)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Konfigurasi Supabase dan Edge Functions](#konfigurasi-supabase-dan-edge-functions)
- [Aturan Domain dan Keselamatan AI](#aturan-domain-dan-keselamatan-ai)
- [Testing dan Quality Check](#testing-dan-quality-check)
- [Build dan Distribusi](#build-dan-distribusi)
- [Keamanan dan Privasi Data](#keamanan-dan-privasi-data)
- [Dokumentasi](#dokumentasi)
- [Kontributor](#kontributor)
- [Lisensi](#lisensi)

## Platform dan Kompatibilitas

| Platform | Status | Catatan |
| -------- | ------ | ------- |
| Android | Platform utama | `minSdk` 23 (Android 6.0+); target build dan distribusi utama; tata letak diuji pada lebar 360dp dengan skala teks 1,3 |
| Windows | Lingkungan pengembangan | Dipakai untuk pengembangan dan analisis statis; target distribusi tetap Android |
| iOS | Kode kompatibel | Konfigurasi Xcode, kamera, notifikasi, dan ikon iOS belum diverifikasi karena memerlukan macOS |
| Web | Belum dikonfigurasi | Aplikasi dirancang untuk kamera dan penyimpanan lokal Android; build web belum diuji |

## Download APK (Menyusul)

APK belum dipublikasikan. Tautan unduhan, versi, ukuran, dan checksum akan ditambahkan di sini setelah rilis. Sampai saat itu, jalankan dari source dengan langkah di [Menjalankan Aplikasi](#menjalankan-aplikasi).

## Tentang CekGizi

CekGizi menyasar dua kesulitan yang bisa dibantu perangkat lunak:

1. Orang tua sulit menilai apakah makan anak sudah beragam, terutama apakah sudah ada protein hewani hari ini.
2. Pemantauan tumbuh kembang bergantung pada kunjungan Posyandu dan hasil pengukurannya sering tidak mudah dipahami.

CekGizi menjawab keduanya lewat tiga jalur utama: **Piring Hari Ini** (kelompok pangan yang sudah dan belum tercapai hari ini), **Tumbuh dalam konteks** (z-score dan grafik pita SD resmi dengan bahasa yang tenang), dan **Tanya Gizi** (jawaban edukatif singkat dengan batas aman yang tegas).

### Untuk siapa

- **Orang tua dan pengasuh balita 6-59 bulan** yang ingin memantau ragam makan dan pertumbuhan anak di rumah, termasuk pengguna HP Android menengah dengan kuota terbatas.
- **Peninjau teknis dan desain** yang ingin melihat penerapan Clean Architecture, pengujian domain deterministik, serta integrasi AI yang dibatasi di sisi server.

### Cara kerja singkat

```text
Orang tua
   |
   |- Catat makan / foto piring ---> Edge Function analyze-meal ---> Gemini
   |                                   | cek kuota atomik di server   (hanya kenali item)
   |                                   v
   |                         hasil item + kelompok pangan (divalidasi di aplikasi)
   |
   |- Ukur berat / tinggi -------- > z-score lokal dari tabel Permenkes 2/2020 (offline)
   |
   |- Tanya gizi ----------------- > Edge Function ask-nutrition
   |                                   |- cek red flag sebelum LLM
   |                                   |- kuota chat 30 per hari
   |                                   v
   |                                Gemini (edukasi umum, tanpa data pribadi anak)
   |
   v
Supabase Postgres + RLS (data pengguna, sesi anonim privat per instalasi)

Aset lokal offline: tabel Permenkes 2/2020, nutrition_rules.json,
foods_id.json (123 pangan), recipes.json (24 resep)
```

Prinsip utama: **deterministik di domain, AI hanya pengenal dan edukasi**. Seluruh perhitungan z-score, tren, dan keragaman pangan berasal dari aturan dan tabel lokal yang diuji unit, tidak pernah dihitung atau dikarang oleh LLM. Aplikasi dipakai tanpa akun; sesi anonim privat dibuat otomatis di latar untuk RLS, kuota AI, dan penyimpanan data.

## Fitur Utama

| Fitur | Ringkasan |
| ----- | --------- |
| Onboarding dan persetujuan | Layar pembuka animasi, onboarding tiga halaman, dan Consent versi 3 yang wajib disetujui sebelum masuk Beranda |
| Tanpa akun (guest-only) | Tidak ada menu masuk, daftar, OTP, atau Google. Satu sesi anonim privat per instalasi dipakai untuk RLS dan kuota AI |
| Profil anak | Maksimal 5 anak per instalasi: nama panggilan, tanggal lahir, jenis kelamin, avatar, dan foto profil lokal opsional |
| Piring Hari Ini | Ring dua tone berisi kelompok pangan yang tercapai hari ini (8 kelompok untuk 6-23 bulan, 7 tanpa ASI untuk 24-59 bulan), status protein hewani, dan CTA mencatat makan |
| Makan (Hari ini dan Riwayat) | Ringkasan target, checklist kelompok pangan, diary per hari, riwayat 30 hari, kalender bulan, dan rekap mingguan. Semua item mendukung undo lewat snackbar |
| Scanner foto makanan | Viewfinder berbentuk piring, kompresi sisi terpanjang 1024px, JPEG q75, target <= 300 KB, EXIF/GPS dibuang sebelum dikirim. Hasil scan tampil di bottom sheet yang bisa diedit pengguna sebelum disimpan |
| Catat manual dan pangan lokal | Pencarian dari 123 pangan lokal (`foods_id.json`) yang mengisi nama dan kelompok pangan, atau ketuk kelompok pangan langsung. Jalur manual tetap berfungsi penuh saat kuota habis atau offline |
| Tumbuh | Pengukuran berat dan panjang/tinggi dengan validasi, z-score PB/U-TB/U, BB/U, BB/PB-BB/TB dari tabel Permenkes 2/2020, koreksi cara ukur 0,7 cm, grafik pita SD, riwayat, dan z-score di luar rentang wajar tidak diklasifikasikan |
| Resep | 24 resep terkurasi dengan filter usia (6-8, 9-11, 12-23, 24+ bulan), chip kelompok pangan, penanda protein hewani, catatan keamanan tekstur dan alergen, serta tombol "Catat sebagai makan" |
| Tanya Gizi | Layar penuh dari pil "Tanya gizi" di setiap tab: jawaban dirender lokal, banner tetap "Informasi umum, bukan pengganti tenaga kesehatan", sisa kuota tampil, red flag ditangani di server, tombol 112 untuk keadaan darurat |
| Pengingat lokal | Pengingat ukur bulanan dan catat makan harian lewat `flutter_local_notifications`; default mati dan tanpa push server |
| Ekspor dan hapus data | Ekspor data JSON, CSV, atau Excel (`.xlsx`) satu berkas multi-sheet dengan lebar kolom menyesuaikan isi lewat share sheet, hapus seluruh data di perangkat dan server, serta hapus akun lewat Edge Function |
| Pengaturan | Tema Terang/Gelap/Sistem (default Terang), tampilan consent, hapus riwayat chat, informasi versi, disclaimer, dan sumber rujukan |
| Aksesibilitas dan motion | Target ketuk minimal 48dp, aman pada lebar 360dp dengan skala teks 1,3, label `Semantics` pada ikon dan grafik, status tidak pernah bergantung pada warna saja, menghormati reduce motion, tanpa gradien |
| Offline-first untuk domain | Tabel Permenkes, aturan keragaman pangan, daftar pangan, dan resep bekerja tanpa internet. Simpan data, scan, dan chat membutuhkan internet dengan pesan ramah dan tombol coba lagi |

## Teknologi

| Komponen | Teknologi | Peran |
| -------- | --------- | ----- |
| Framework | Flutter 3.32.8 | Aplikasi Android dari satu codebase; versi dipin di CI |
| Bahasa | Dart 3.8+ (`sdk: ^3.8.1`) | UI, domain, dan data layer |
| State management | Riverpod 3 (`flutter_riverpod ^3.3.2`) | `Notifier`, `AsyncNotifier`, `Provider`, `ConsumerWidget`, dependency injection |
| Navigasi | go_router 17 (`^17.0.0`) | Shell lima tab, redirect onboarding/consent, dan route layar penuh |
| Backend dan auth | Supabase (`supabase_flutter ^2.15.4`) | Postgres + RLS, Auth anonim, dan Edge Functions |
| AI | Gemini melalui Supabase Edge Functions (Deno + TypeScript, validasi zod) | Pengenalan makanan dari foto dan tanya jawab gizi umum; kunci hanya di Supabase Secrets |
| Grafik | fl_chart 0.71.0 | Grafik pertumbuhan dengan pita SD dan animasi |
| Kamera dan galeri | camera `^0.11.2+1`, image_picker `^1.2.1` | Viewfinder piring dan pemilih foto |
| Kompresi gambar | flutter_image_compress `^2.5.1` | Sisi terpanjang 1024px, JPEG q75, target <= 300 KB, EXIF/GPS dibuang |
| Notifikasi lokal | flutter_local_notifications `^20.1.0`, timezone `^0.10.1` | Pengingat lokal terjadwal tanpa server push |
| Media dan ekspor | lottie `^3.3.1`, audioplayers `^6.6.0`, share_plus `^11.1.0`, archive `^4.7.1` | Animasi pembuka, audio, share sheet ekspor, dan penulisan workbook Excel multi-sheet |
| Penyimpanan lokal | shared_preferences `^2.5.3`, path_provider `^2.1.5` | Preferensi, status consent/onboarding, dan folder privat foto anak |
| HTTP dan tautan | http `^1.6.0`, url_launcher `^6.3.2` | Klien timeout untuk Supabase dan aksi tautan/telepon |
| Font | Plus Jakarta Sans (di-bundle) | Tipografi aplikasi; lisensi font di `assets/fonts/OFL.txt` |
| Data lokal | JSON di `assets/` | Tabel SD Permenkes 2/2020, aturan gizi, aturan keamanan pangan, 123 pangan, 24 resep beserta foto |
| CI dan operasional | GitHub Actions | `ci.yml` (analyze + test Flutter + test Deno), `keep-alive.yml`, `backup.yml` |
| Lint dan test | flutter_lints, flutter_test, Deno test, SQL RLS test | Analisis statis, 615 tes Flutter, tes Edge Function dengan Gemini di-mock, uji RLS dua pengguna |

## Arsitektur dan Struktur Proyek

```text
bebas_stunting/
├── android/  ios/  linux/  macos/  windows/  web/   # Konfigurasi platform (Android utama)
├── assets/
│   ├── data/foods_id.json                # 123 pangan lokal (offline)
│   ├── reference/permenkes_2_2020_sd.json # Tabel SD hasil ekstraksi PDF resmi
│   ├── rules/nutrition_rules.json        # Aturan keragaman pangan, target, tips
│   ├── rules/food_safety_rules.json      # Aturan keamanan pangan
│   ├── recipes/recipes.json + images/    # 24 resep terkurasi + foto
│   ├── fonts/  animations/  audio/  logo/  images/  avatars/  logo_kelompok_norm/
├── lib/
│   ├── main.dart                         # Bootstrap preferensi lokal dan backend
│   ├── app.dart                          # MaterialApp.router dan tema
│   ├── core/                             # config, constants (AppStrings), errors, navigation,
│   │                                     #   notifications, storage, supabase, theme, time, utils, router
│   ├── domain_ref/                       # Loader dan validasi tabel Permenkes, aturan gizi, pangan, resep
│   ├── features/                         # account, chat, children, consent, growth, home,
│   │                                     #   meals, onboarding, recipes, settings, splash
│   └── shared/                           # Widget lintas fitur, ilustrasi, motion, dev gallery
├── supabase/
│   ├── migrations/                       # schema, rls, quota, grants, delete_account
│   ├── functions/                        # analyze-meal, ask-nutrition, delete-account, health
│   └── tests/test_rls.sql                # Uji RLS dua pengguna (transaksi + rollback)
├── test/                                 # Unit, widget, layout 360dp, regresi alur
├── docs/                                 # Panduan UI, audit, catatan referensi, progres, deployment
├── scripts/  tool/                       # Ekstraksi tabel Permenkes dan optimasi gambar
├── .github/workflows/                    # CI, keep-alive, backup
├── PRD.md  AGENTS.md  pubspec.yaml
```

### Pola layer setiap fitur

```text
lib/features/<fitur>/
├── domain/        # Entity, kontrak repository, use case, aturan murni Dart
├── data/          # Model JSON, data source Supabase/lokal, implementasi repository
└── presentation/  # Screen, widget, provider Riverpod
```

Prinsip:

- **Domain** tidak mengimpor Flutter. Semua perhitungan z-score, tren, dan keragaman pangan berada di sini dan diuji unit.
- **Data** menerjemahkan respons Supabase/JSON menjadi entity domain dan menjadi satu-satunya akses jaringan.
- **Presentation** membaca provider Riverpod dan meneruskan aksi ke use case; widget tidak berisi logika bisnis.
- Dependency rule: `presentation -> domain <- data`.
- Seluruh teks UI terpusat di `lib/core/constants/app_strings.dart` dan nama aplikasi dibaca dari `AppConfig.appName`.
- Kontrak visual: tanpa gradient, tanpa `Colors.*` mentah di `features/` dan `shared/` (kecuali `Colors.transparent`), status selalu ikon + teks, dan tema terang/gelap diuji.

## Prasyarat

- Flutter SDK stabil 3.32.8 dengan Dart 3.8+.
- Android SDK dan emulator atau perangkat Android untuk target utama.
- Deno 2.x untuk menjalankan tes Edge Functions secara lokal.
- Akun/proyek Supabase dengan akses SQL Editor dan Dashboard untuk menjalankan migrasi serta deploy Edge Functions. Tanpa backend aktif, fitur domain lokal tetap dapat dijelajahi, sedangkan simpan data, scan, dan chat membutuhkan Supabase.
- Python 3.13 (opsional) hanya bila ingin menjalankan ulang `scripts/extract_permenkes.py` atau skrip optimasi gambar.

## Menjalankan Aplikasi

### 1. Ambil source

```bash
git clone https://github.com/andrest1101/bebas-stunting.git
cd bebas-stunting
```

### 2. Pasang dependency

```bash
flutter pub get
```

### 3. Jalankan

```bash
flutter run
```

Pilih perangkat tertentu bila perlu:

```bash
flutter devices
flutter run -d <device_id>
```

### Opsi konfigurasi saat build

Nilai default sudah tersedia di `lib/core/config/app_config.dart`. Nilai dapat dioverride lewat `--dart-define`:

| Variabel | Default | Keterangan |
| -------- | ------- | ---------- |
| `APP_NAME` | `CekGizi` | Nama tampilan aplikasi; tidak di-hardcode di UI |
| `SUPABASE_URL` | URL proyek di `AppConfig` | URL proyek Supabase (bukan rahasia) |
| `SUPABASE_PUBLISHABLE_KEY` | Publishable key di `AppConfig` | Dirancang publik untuk klien mobile dan dilindungi RLS; kunci `service_role` tidak pernah ada di aplikasi |
| `AUTH_REDIRECT_URL` | `com.example.cekgizi://login-callback` | Deep link callback autentikasi; sesuaikan bila skema server berbeda |

Contoh:

```bash
flutter run --dart-define=APP_NAME=CekGizi --dart-define=SUPABASE_URL=https://<project>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

### Perilaku offline

- **Tanpa internet:** tabel Permenkes, perhitungan z-score, aturan keragaman pangan, daftar pangan, dan resep tetap berjalan dari aset lokal.
- **Butuh internet:** menyimpan data ke Supabase, scan foto, dan Tanya Gizi. Saat gagal, aplikasi menampilkan kartu error ramah dengan tombol coba lagi.
- **Sesi anonim:** dibuat otomatis di latar saat aplikasi mulai. Pengguna tidak perlu login atau mendaftar.

## Konfigurasi Supabase dan Edge Functions

Proyek memakai Supabase untuk Postgres + RLS, Auth anonim, dan Edge Functions. Langkah lengkap yang dijalankan manual oleh pemilik ada di [`docs/deployment-checklist.md`](docs/deployment-checklist.md).

### 1. Skema dan RLS

Jalankan migrasi di Supabase SQL Editor sesuai urutan:

1. `supabase/migrations/20261111000001_schema.sql`
2. `supabase/migrations/20261111000002_rls.sql`
3. `supabase/migrations/20261111000003_quota.sql`
4. `supabase/migrations/20261111000004_grants.sql`
5. `supabase/migrations/20261110000005_delete_account.sql`

Lalu:

- Aktifkan **Anonymous Sign-Ins** di Authentication > Providers.
- Jalankan `supabase/tests/test_rls.sql`. Skrip ini berjalan dalam transaksi dan di-rollback; hasil lulus berarti semua notice `PASS` dan tidak ada `ERROR`. Uji ulang setiap kali skema atau RLS berubah.

Tabel yang dilindungi RLS: `children`, `growth_measurements`, `food_logs`, `chat_messages`, `user_consents`, dan `ai_usage`. Setiap pengguna hanya dapat membaca dan mengubah barisnya sendiri; `ai_usage` hanya boleh dibaca pemiliknya, sedangkan kenaikan kuota dilakukan oleh fungsi `consume_ai_quota` yang hanya dapat dieksekusi `service_role`.

### 2. Edge Functions

Deploy melalui Dashboard Supabase (tanpa CLI/Docker): **Edge Functions > New function > nama persis > tempel isi `index.ts` > atur Verify JWT > Deploy.**

| Fungsi | Verify JWT | Peran |
| ------ | ---------- | ----- |
| `analyze-meal` | ON | Memvalidasi input dengan zod, mengecek kuota scan harian secara atomik sebelum memanggil Gemini, dan mengembalikan item makanan beserta kelompok pangan. Tidak pernah meminta estimasi kalori atau makro |
| `ask-nutrition` | ON | Mengecek red flag sebelum memanggil LLM, menegakkan kuota chat harian, dan hanya mengirim `age_months` (serta `sex` bila relevan) ke Gemini tanpa nama atau tanggal lahir anak |
| `delete-account` | ON | Menghapus data pengguna dan akun auth terkait |
| `health` | OFF | Ping keep-alive; membalas `{"status":"ok"}` |

Rahasia yang wajib diset di Supabase Secrets:

```text
GEMINI_API_KEY
GEMINI_MODEL
```

`SUPABASE_URL` dan `SUPABASE_SERVICE_ROLE_KEY` disuntikkan otomatis oleh Supabase ke Edge Function. Batas kuota dapat diatur lewat `SCAN_DAILY_LIMIT` (default 15 per hari) dan `CHAT_DAILY_LIMIT` (default 30 per hari), dihitung dengan zona waktu `Asia/Jakarta`. Jangan pernah menaruh kunci rahasia di repo, aplikasi, atau log.

### 3. Workflow operasional

- `.github/workflows/ci.yml`: `flutter analyze`, `flutter test`, dan tes Deno untuk `ask-nutrition` serta `analyze-meal` dengan Gemini di-mock.
- `.github/workflows/keep-alive.yml`: memanggil fungsi `health` setiap 3 hari agar proyek Supabase paket gratis tidak di-pause.
- `.github/workflows/backup.yml`: dump database mingguan ke penyimpanan privat; job dilewati dengan peringatan bila secrets belum lengkap, dan dump tidak pernah disimpan di repo.

## Aturan Domain dan Keselamatan AI

### Z-score pertumbuhan (Permenkes 2/2020)

- Indeks yang dihitung: **PB/U-TB/U**, **BB/U**, dan **BB/PB-BB/TB** untuk usia 0-60 bulan.
- Tabel referensi diekstrak secara terprogram dari PDF resmi Permenkes No. 2 Tahun 2020 (`scripts/extract_permenkes.py`) ke `assets/reference/permenkes_2_2020_sd.json`; seluruh 689 baris diverifikasi cocok verbatim dengan teks PDF. Detail dan catatan satu sel cacat sumber ada di [`docs/reference-notes.md`](docs/reference-notes.md).
- Koreksi cara ukur 0,7 cm diterapkan saat evaluasi: usia di bawah 24 bulan yang diukur berdiri ditambah 0,7 cm, usia 24 bulan ke atas yang diukur terlentang dikurangi 0,7 cm.
- Rumus z memakai median dan simpangan baku tabel Permenkes. Nilai di luar rentang wajar (PB/U +-6, BB/U -6 sampai +5, BB/PB -5 sampai +5) tidak diklasifikasikan dan UI menampilkan pesan "Angka ini tampak tidak biasa. Periksa kembali berat dan panjang/tinggi yang kamu masukkan."
- Kategori status mengikuti Permenkes 2/2020 dan disajikan dengan bahasa yang tenang; status resmi selalu disertai ikon dan teks.

### Keragaman pangan (Piring Hari Ini)

- Delapan kelompok pangan: `breast_milk`, `grains_tubers`, `legumes_nuts`, `dairy`, `flesh`, `eggs`, `vit_a_fruit_veg`, dan `other_fruit_veg`.
- Target dari `nutrition_rules.json`: usia 6-23 bulan minimal 5 dari 8 kelompok; usia 24-59 bulan minimal 5 dari 7 kelompok tanpa ASI.
- Protein hewani (`flesh`, `eggs`, `dairy`) dilacak sebagai pemeriksaan harian terpisah.
- Jumlah kelompok adalah gabungan kelompok dari seluruh catatan makan hari itu menurut zona waktu perangkat. Target, tips, dan nama kelompok bersumber dari JSON, tidak pernah dari output LLM.
- Konten `nutrition_rules.json` dan `recipes.json` saat ini berstatus `reviewed_by: null`; UI menampilkan penanda bahwa konten belum ditinjau ahli gizi sampai tinjauan dilakukan.

### Batasan AI

- Gemini **hanya** untuk mengenali makanan pada foto dan menjawab pertanyaan gizi umum. Gemini tidak pernah menghitung z-score, keragaman pangan, kalori, atau makro.
- Gemini **tidak boleh** memberi diagnosis, menyarankan obat, suplemen, atau dosis.
- **Red flag** (misalnya kejang, sesak, tersedak, biru, lemas, tidak mau minum, muntah terus, diare berdarah, bengkak setelah makan, alergi, demam) diperiksa di Edge Function **sebelum** memanggil LLM dan dibalas pesan rujukan tetap. Kejang, sesak, tersedak, dan biru ditandai `emergency` dan diarahkan ke IGD atau 112.
- **Data ke Gemini minimal:** hanya `age_months` (dan `sex` untuk chat). Nama anak dan tanggal lahir tidak pernah keluar dari perangkat.
- **Foto makanan** dikompres, EXIF/GPS dibuang sebelum dikirim, dibuang setelah analisis, dan tidak pernah dicatat di log.
- **Anak di bawah 6 bulan:** scanner dinonaktifkan dan tampil kartu "Bayi di bawah 6 bulan" dengan penjelasan ASI eksklusif.
- **Kuota harian:** 15 scan dan 30 chat per hari per sesi, ditegakkan atomik di server (`consume_ai_quota`). Bila habis, server membalas `429 quota_daily` dan aplikasi menawarkan jalur manual.

## Testing dan Quality Check

Analisis statis:

```bash
flutter analyze
```

Test suite Flutter:

```bash
flutter test --concurrency=1
```

Tes Edge Functions (Deno, Gemini di-mock):

```bash
deno test --allow-read --allow-env --allow-net supabase/functions/ask-nutrition/index_test.ts supabase/functions/analyze-meal/index_test.ts
```

Uji RLS dua pengguna: jalankan [`supabase/tests/test_rls.sql`](supabase/tests/test_rls.sql) di Supabase SQL Editor. Skrip ber-transaksi dan di-rollback, sehingga aman diulang.

Status per 23 Desember 2026:

```text
flutter analyze              -> No issues found
flutter test --concurrency=1 -> 615/615 lulus
DoD grep                     -> tanpa gradient, tanpa Colors.* mentah, tanpa kunci Gemini literal
```

Cakupan tes mencakup aturan domain (z-score, koreksi 0,7 cm, validasi z ekstrem, keragaman pangan, loader JSON), data layer, provider Riverpod, widget layar utama, regresi alur (guest-only, ekspor data JSON/CSV/Excel multi-sheet, makan, tumbuh, Tanya Gizi), motion dan reduce motion, layout 360dp pada skala teks 1,3 untuk tema terang dan gelap, Edge Functions dengan Gemini di-mock, serta uji RLS dua pengguna.

Quality check desain dan keamanan yang dijalankan sebelum setiap batch:

```bash
rg -n "LinearGradient|RadialGradient|SweepGradient" lib/
rg -P -n "Colors\.(?!transparent)" lib/features lib/shared
rg -n "GEMINI_API_KEY\s*=\s*[\"']" . --glob '!.git'
```

Ketiga perintah harus menghasilkan output kosong. CI di GitHub Actions menjalankan analyze, test Flutter, dan tes Deno pada setiap push/PR ke `main` dan `feature/app4-mvp`.

## Build dan Distribusi

Build debug untuk pengujian:

```bash
flutter build apk --debug
```

Output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Build release:

```bash
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Catatan distribusi:

- `applicationId` saat ini `com.example.cekgizi` dengan `minSdk` 23.
- Build release masih memakai **debug signing** (`android/app/build.gradle.kts`). Sebelum distribusi publik, buat release keystore dan ganti signing config.
- APK hasil build belum dipublikasikan. Tautan unduh akan ditambahkan ke [Download APK](#download-apk-menyusul) setelah rilis.
- Gerbang rilis yang belum ditutup (tinjauan ahli gizi untuk `reviewed_by`, Cloud Billing Gemini, evaluasi PRD §9.3, dan verifikasi perangkat tersisa) tercatat jujur di [`docs/deployment-checklist.md`](docs/deployment-checklist.md).

## Keamanan dan Privasi Data

| Data | Lokasi | Catatan |
| ---- | ------ | ------- |
| Profil anak (nama panggilan, tanggal lahir, jenis kelamin, avatar) | Supabase Postgres | Dilindungi RLS; hanya pemilik sesi yang dapat mengakses |
| Foto profil anak | Perangkat saja | Disimpan di folder privat aplikasi (`child_photos/`), dikecualikan dari backup Android, dihapus bersama profil anak, tidak pernah diunggah |
| Pengukuran dan z-score | Supabase Postgres | Dilindungi RLS; perhitungan deterministik dari tabel lokal |
| Catatan makan | Supabase Postgres | Dilindungi RLS; foto makanan tidak ikut disimpan |
| Riwayat Tanya Gizi | Supabase Postgres | Dilindungi RLS; pengguna dapat menghapus riwayat chat |
| Foto makanan saat scan | Dikirim ke Edge Function, lalu dibuang | Dikompres, EXIF/GPS dibuang sebelum dikirim, tidak dicatat di log |
| Data ke Gemini | Hanya `age_months` (dan `sex` untuk chat) | Nama anak dan tanggal lahir tidak pernah dikirim ke LLM |
| Sesi pengguna | Supabase Auth anonim | Satu sesi privat per instalasi; tanpa email/kata sandi |
| Preferensi, consent, status onboarding | Penyimpanan lokal (`shared_preferences`) | Tetap di perangkat |
| Kunci Gemini dan `service_role` | Supabase Secrets | Tidak pernah ada di kode aplikasi, repo, atau log |

- **Tanpa akun:** tidak ada menu masuk/daftar, OTP, atau OAuth. Data terikat ke sesi anonim privat per instalasi. Menghapus aplikasi berarti kehilangan akses ke data lama karena tidak ada pemulihan lintas perangkat, sehingga ekspor data ditonjolkan di tab Akun.
- **Hapus data dan hapus akun:** hapus data mereset preferensi lokal dan membuat sesi anonim baru; hapus akun memanggil Edge Function `delete-account` untuk menghapus data dan akun auth terkait.
- **RLS di semua tabel:** setiap tabel memakai kebijakan deny-by-default yang dibatasi `auth.uid()` dan diuji dengan dua pengguna (pengguna B tidak dapat membaca, mengubah, atau menghapus baris pengguna A).
- **Tanpa SDK analitik pihak ketiga** dan tanpa pencatatan konten foto atau pesan ke log.
- **Kunci publik Supabase** (`SUPABASE_PUBLISHABLE_KEY`) memang dirancang publik untuk klien mobile dan dilindungi RLS; `service_role` hanya hidup di Edge Function.

## Dokumentasi

| Dokumen | Isi |
| ------- | ---- |
| [`PRD.md`](PRD.md) | Product Requirements Document v2.0: masalah, aturan domain, arsitektur, skema, layar, testing, gerbang rilis |
| [`AGENTS.md`](AGENTS.md) | Aturan kerja kontributor dan agen AI: Clean Architecture, DoD, workflow batch, kebijakan git |
| [`docs/progress.md`](docs/progress.md) | Jurnal pekerjaan per batch, alasan dependency, dan hasil verifikasi tiap perubahan |
| [`docs/ui-guidelines.md`](docs/ui-guidelines.md) | Kontrak visual v4.x per layar: warna, tipografi, komponen, motion, aksesibilitas |
| [`docs/ui-audit.md`](docs/ui-audit.md) | Audit UI/UX: kontras, aksesibilitas, state memuat/gagal/kosong, responsif |
| [`docs/reference-notes.md`](docs/reference-notes.md) | Catatan ekstraksi dan verifikasi tabel Permenkes 2/2020 serta validasi `nutrition_rules.json` |
| [`docs/deployment-checklist.md`](docs/deployment-checklist.md) | Langkah manual Supabase, deploy Edge Functions, workflow, dan gerbang rilis |
| [`docs/commit-plan.md`](docs/commit-plan.md) | Rencana commit per tema |

## Kontributor

- Owner dan pengembang: **Andre**
- Proyek portofolio untuk **Apple Developer Academy 2026**

## Lisensi

Proyek ini **proprietary (All Rights Reserved)**. Kode, aset, data, dan dokumentasi di repositori ini tidak boleh disalin, diubah, didistribusikan, dipublikasikan, atau dipakai untuk keperluan komersial tanpa izin tertulis dari pemilik proyek. Ketentuan lengkap ada di [`LICENSE`](LICENSE).

Komponen pihak ketiga tetap mengikuti lisensi masing-masing, termasuk font Plus Jakarta Sans di bawah SIL Open Font License (`assets/fonts/OFL.txt`) dan paket open source Flutter/Deno yang dipakai.
