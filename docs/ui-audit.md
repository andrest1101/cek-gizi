# Audit UI/UX - Desain, Aksesibilitas, State, Responsif

**Tanggal:** 2026-12-15
**Baseline:** `flutter analyze` bersih, 469 tes lulus (sebelum batch ini).
**Hasil akhir:** `flutter analyze` bersih, **480 tes lulus**.

## Lingkup & metode

Audit menyeluruh pada lapisan presentasi (bukan domain/data):

1. Kontrak visual dan cakupan tes per layar.
2. Kontras warna token (WCAG 2.1 AA) dan aksesibilitas (Semantics, target sentuh).
3. Kelengkapan keadaan memuat / gagal / kosong.
4. Perilaku tablet dan landscape.
5. Sinkronisasi dokumen.

Tidak ada perangkat fisik pada mesin ini, jadi semua temuan berasal dari
pembacaan kode dan widget test. Verifikasi visual di perangkat tetap tugas
pemilik (lihat bagian akhir).

## Ringkasan

| Area | Temuan | Tindakan |
|---|---|---|
| Kontras | Semua pasangan teks memenuhi AA; 2 keterbatasan non-teks | Matriks kontras dikunci tes |
| State | 10 celah (galat disamakan dengan kosong, aksi tanpa umpan balik) | Semua diperbaiki atau sengaja diterima |
| A11y | 16 kontrol kehilangan aksi ketuk untuk pembaca layar | Diperbaiki + tes regresi |
| Responsif | Hanya Tanya yang dibatasi 720dp; 3 layar berisiko overflow di landscape | Frame konten bersama + perbaikan landscape |
| Visual | Tidak ada golden test | Keputusan sadar: tes kontrak struktural |

## 1. Kontrak visual

Inventaris layar utama dan cakupan tes yang sudah ada sebelum batch ini:
Beranda, Makan (Hari ini + Riwayat), Resep (katalog + detail), Tumbuh, Akun,
Tanya, Onboarding, Consent, Kelola anak, Formulir anak, Scan, Crop foto.
Tes layout 360x640 @ skala teks 1,3 light/dark sudah mencakup hampir semua,
kecuali detail resep dan layar scan.

**Keputusan: tanpa golden test piksel.** `matchesGoldenFile` bergantung pada
renderer dan fontantis sistem; golden yang dibuat di Windows (mesin dev) akan
gagal di CI `ubuntu-latest`. Memaksakannya hanya menambah kerapuhan. Sebagai
gantinya kontrak visual dikunci dengan tes struktural yang sudah menjadi pola
proyek (key, urutan widget, geometri hero, warna token, tanpa overflow), dan
cakupan diperluas ke tablet/landscape serta aksi semantik.

## 2. Kontras token

Matriks lengkap kini menjadi tes di `test/core/theme/app_theme_test.dart`
(pasangan teks minimal 4,5:1, ikon/komponen 3:1, splash konstan).

Nilai terendah yang lulus (light / dark):

| Pasangan | Light | Dark |
|---|---|---|
| `textSecondary` / `surfaceVariant` | 4,68 | 6,51 |
| `statusGood` / `background` | 4,80 | 10,45 |
| `onHeroSurfaceMuted` / `heroSurface` | 4,81 | 6,45 |
| `onHeroAccent` / `heroSurface` | 4,82 | 5,75 |
| `statusAlert` / `background` | 5,09 | 8,17 |
| `primary` / `primaryContainer` | 4,87 | 5,56 |
| `onPrimary` / `primary` | 6,07 | 9,00 |

Keterbatasan yang dicatat, bukan dilanggar diam-diam:

1. **`accent` (#E9893B) di atas latar terang = 2,43:1.** Token ini dipakai
   untuk isian, busur, titik dekoratif, dan ikon pendamping (bukan teks satu-
   satunya). Teks di atas permukaan hangat sudah memakai
   `onAccentContainer` (6,66:1). Bila ikon aksen kecil perlu lebih tegas,
   pemilik dapat memutuskan token turunan `accentStrong` yang lebih gelap.
2. **`heroTrack` / `heroSurface` = 1,30 (light) dan 1,57 (dark).** Busur yang
   belum menyala memang sengaja redup; angka di tengah ring dan legenda tetap
   membawa informasi yang sama. Bila busur dianggap komponen wajib, token
   perlu dinaikkan ke kontras 3:1.

## 3. Keadaan memuat / gagal / kosong

Temuan dan tindak lanjut:

| # | Lokasi | Masalah | Tindakan |
|---|---|---|---|
| 1 | `scan_screen.dart` | "Coba lagi" pada galat analisis tidak mengulang apa pun (kamera sudah siap) | `_retry()` baru: galat kamera mengulang init, galat analisis menutup panel ke viewfinder |
| 2 | `tanya_screen.dart` | Semua galat tampil sebagai "offline" | Kode `ChatException` dipakai; galat tak dikenal tetap offline |
| 3 | `account_identity_card.dart` | Galat ukuran tampil sebagai "belum ada ukuran" + CTA (risiko ukur ganda) | Baris galat khusus + "Coba lagi"; tidak pernah tampil sebagai kosong |
| 4 | `children_screen.dart` | Hapus anak tanpa busy/error | try/catch + snackbar sukses/gagal |
| 5 | `growth_screen.dart` | Hapus ukuran tanpa try/catch | try/catch + snackbar sukses/gagal |
| 6 | `makan_today_view.dart` | `_TodayPanel` menghilang saat galat | Satu `ErrorCard` + retry untuk panel dan checklist |
| 7 | `add_measurement_sheet.dart` | Simpan diam saat anak null; pesan galat hardcoded | Pesan terpusat `AppStrings`, tidak diam |
| 8 | `piring_info_sheet.dart` | Aturan gagal dimuat tampak seperti "sudah ditinjau" | Penanda status tidak diketahui, bukan klaim palsu |
| 9 | `onboarding_screen.dart` | Gagal menyimpan prefs tanpa umpan balik | Guard, try/catch, snackbar |
| 10 | `child_photo_actions.dart` | Gagal baca file foto diam | Galat diteruskan ke pemanggil yang sudah punya snackbar |

Sengaja diterima oleh desain: kartu tips dan badge kuota menyembunyikan diri
saat sumbernya gagal dimuat, karena keduanya pelengkap dan sudah ada
`ErrorCard` di blok utama.

## 4. Aksesibilitas

### Diperbaiki

- **P0, 16 kontrol**: `Semantics(excludeSemantics: true)` membuang aksi ketuk
  milik `InkWell` di dalamnya. Node semantik kini mendaftarkan `onTap` yang
  sama: nav bar, child switcher (3), pill identitas, segment control,
  checklist kelompok, week strip (2), kalender bulan, strip z-score, pemilih
  kelompok scan, filter resep, kartu resep (2), checklist bahan, strip anak
  Akun, chip porsi scan.
- **Switch pengingat** diberi label lewat `MergeSemantics`; dropdown tanggal
  digabung dengan labelnya.
- **Aksi salin chat**: `onLongPress` didaftarkan di node semantik, bukan
  hanya di `GestureDetector`.
- **Tombol "Atur ulang" bahan** dinaikkan dari 40dp ke 48dp.
- **Tabel z-score**: `excludeSemantics` agar tiap baris dibaca sekali.
- **Potret anak dekoratif** dikecualikan dari semantik.
- **Pembungkus semantik ganda** di sekitar `IconButton` pemindai dihapus;
  tombol rana kini mengekspos aksi ketuk.
- Regresi dikunci `test/features/a11y_semantics_test.dart`.

### Masih terbuka (P2)

- Sel kalender ±42,3dp lebar di 360dp (tinggi 56dp). Sudah menjadi trade-off
  sadar sejak UX-5; memenuhi 48dp penuh butuh mengurangi padding layar.
- `liveRegion` untuk jawaban chat baru dan panel galat sheet belum
  ditambahkan (perlu keputusan UX, bukan sekadar kode).
- Urutan fokus keyboard belum diuji otomatis.

## 5. Responsif

- `lib/core/theme/app_layout.dart` + `lib/shared/widgets/content_frame.dart`
  (720dp konten, 560dp formulir). Diterapkan ke lima tab, bilah navigasi,
  daftar anak, formulir anak, dan detail resep.
- `ContentFrame` memakai padding horizontal dari `LayoutBuilder`, bukan
  `Align`/`Center`: versi pertama membuat bilah navigasi setinggi layar
  (ditemukan oleh tes, bukan oleh mata).
- Kamera, splash, dan layar penuh lain tetap full-bleed. Grafik Tumbuh
  full-bleed terhadap tepi frame konten (720dp), bukan tepi layar.
- Perbaikan landscape: panduan crop foto mengecil mengikuti ruang, fallback
  dan panel galat pemindai bisa digulir, overlay piring mengikuti sisi
  terpendek.
- Regresi: `test/features/tablet_layout_test.dart` (800x1280, 1024x768,
  1024x768 @1,3 dark) memastikan lima tab tidak overflow, konten ≤720dp, dan
  nav bar tidak setinggi layar; `test/shared/content_frame_test.dart` mengunci
  perilaku frame.

## 6. Yang masih menunggu pemilik

1. Verifikasi visual di perangkat nyata (light/dark, 360dp @1,3 dan tablet).
2. Keputusan token `accentStrong` dan kontras `heroTrack` bila dianggap perlu.
3. Review ahli gizi untuk `nutrition_rules.json` dan `recipes.json`
   (`reviewed_by` masih null).
4. `foods_id.json`, Cloud Billing Gemini, keystore rilis, dan evaluasi PRD
   §9.3 (lihat `docs/deployment-checklist.md`).
