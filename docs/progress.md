# Progress — CekGizi

Catatan kerja per batch (PRD §10). Setiap dependency baru WAJIB dicatat di sini dengan alasannya (PRD constraint #5). Jangan hapus entri lama.

## Info proyek

- **Nama aplikasi:** CekGizi (nama kerja lama "BebasStunting" diganti — keputusan pemilik, 2026-11-10)
- **Sumber kebenaran:** `PRD.md` v2.0
- **Branch kerja:** `feature/app4-mvp` (JANGAN merge ke `main`)
- **Platform:** Flutter — Android dulu, iOS menyusul (PRD §0)
- **Backend:** Supabase (Auth anonim + Postgres/RLS + Edge Functions). Gemini TIDAK dipanggil dari aplikasi.

## Batch 0 — Fondasi (2026-11-10)

### Baseline sebelum Batch 0
- Scaffold Flutter default (counter app di `lib/main.dart`), package `bebas_stunting`.
- Folder kosong `lib/features/feat/{data,domain,presentation}` (tidak sesuai clean architecture; dihapus).
- Tidak ada `core/`, `shared/`, `assets/`, `docs/`, `supabase/`, CI, atau dokumentasi progress.

### Perubahan
1. **Identitas → CekGizi**
   - `pubspec.yaml`: `name: cekgizi`, deskripsi produk sesuai PRD.
   - Android: `namespace`/`applicationId` = `com.example.cekgizi` (folder `MainActivity.kt` dipindah), `android:label` = `CekGizi`.
   - iOS: `CFBundleDisplayName`/`CFBundleName` = `CekGizi`, bundle id = `com.example.cekgizi` (termasuk RunnerTests).
   - Folder repo (`bebas_stunting/`) sengaja TIDAK di-rename otomatis.
   - Windows: `project()`/`BINARY_NAME` = `cekgizi`, `Runner.rc` (FileDescription/ProductName/dll) & judul window = `CekGizi`.
   - Linux: `BINARY_NAME` = `cekgizi`, `APPLICATION_ID` = `com.example.cekgizi`, judul window/header bar = `CekGizi`.
   - Web: `manifest.json` & `index.html` → `CekGizi` (+ warna tema sesuai design system: background `#FBF7F0`, theme `#1F6F54`).
   - macOS: TIDAK diubah — bukan target v1 (PRD §0) dan rename produk pbxproj berisiko tanpa verifikasi mesin macOS. Jika macOS di-ship, rename `PRODUCT_NAME`, bundle id, dan `*.app` di pbxproj/xcscheme sekaligus.
   - `ios/Flutter/*.sh` & `Generated.xcconfig` (berisi path lama) adalah file auto-generated — akan ditulis ulang otomatis oleh `flutter run`.
2. **Struktur (clean architecture, PRD §4)**
   - `lib/core/{config,constants,errors}` — `AppConfig` (nama app, `permenkesRefVersion`), `AppStrings` (copy terpusat), sealed `Failure`.
   - `lib/domain_ref/` — loader referensi gizi (diisi Batch 3).
   - `lib/features/<feature>/{data/{datasources,models,repositories}, domain/{entities,repositories,usecases}, presentation/{providers,screens,widgets}}` untuk: auth, onboarding, consent, children, growth, meals, chat, recipes, settings.
   - `lib/shared/widgets/`, `assets/{fonts,rules,reference,data,images}/`, `supabase/{migrations,functions/{_shared,analyze-meal,ask-nutrition,delete-account,health}}/`.
   - Folder kosong diisi `.gitkeep` agar struktur ter-track; logika nyata diisi per batch.
3. **App shell**: `lib/main.dart` (entry minimal) + `lib/app.dart` (`CekGiziApp`; layar penanda menampilkan `AppConfig.appName` + disclaimer PRD §8.5; tema desain masuk di Batch 1).
4. **AGENTS.md** ditulis ulang & disinkronkan ke PRD v2.0 (PRD sebagai sumber kebenaran; larangan mengarang data gizi; workflow per batch; PRD & branch discipline; kuota AI; RLS; DoD §10.1; klaim terlarang; a11y; commit manual tetap berlaku).
5. **Docs**: `docs/progress.md` (ini), `docs/reference-notes.md` (template catatan tabel Permenkes — menunggu file resmi dari pemilik), `README.md` (nama, cara run, struktur, aturan kontribusi).
6. **Keamanan repo**: `.gitignore` diperketat — `.env*`, `**/secrets/`, keystore/p12/pem, `google-services.json`, `GoogleService-Info.plist`, `supabase/.temp/`, `dump*.sql`, `*.apk/aab/ipa`.
7. **CI**: `.github/workflows/ci.yml` — `flutter pub get` → `flutter analyze` → `flutter test` pada push/PR ke `main` dan `feature/app4-mvp`.
8. **Test**: counter smoke test diganti `test/app_test.dart` (app boot + render `appName` + disclaimer).

### Dependency baru di Batch 0
**Tidak ada.** Fondasi sengaja tanpa dependency baru.
Rencana batch berikutnya (setiap penambahan akan dicatat di sini):
- Batch 1 (Tema): tidak perlu dependency baru (ThemeExtension murni).
- Batch 2 (Supabase): `supabase_flutter` — backend client resmi.
- Batch 3 (Domain): `flutter_test` sudah ada; tidak perlu package skor.
- Batch 4 (Layar & state): `flutter_riverpod`, `go_router` — sesuai PRD §4.
- Batch 5 dst: `camera`, `image_picker`, `flutter_image_compress`, `fl_chart`, `flutter_local_notifications` — sesuai kebutuhan batch masing-masing.

### Verifikasi (2026-11-10)
- `flutter analyze` → **No issues found!**
- `flutter test` → **All tests passed!** (1/1)
- DoD §10.1: `LinearGradient|RadialGradient|SweepGradient` di `lib/` → 0 temuan; `Colors.` di `lib/features` & `lib/shared` → 0 temuan; `GEMINI_API_KEY=<literal>` di repo → 0 temuan.

### Belum dikerjakan / menunggu pemilik
- File tabel SD Permenkes 2/2020 (→ Batch 3; dicatat di `docs/reference-notes.md`).
- `nutrition_rules.json`, `foods_id.json`, `recipes.json` (≥120 pangan, ≥24 resep, ditinjau ahli gizi/bidan) — Batch 6/8.
- Project Supabase (URL + anon key; service role hanya di secrets Edge Function) — Batch 2.
- Keputusan Cloud Billing Gemini — sebelum Batch 5 (PRD §13.3).

### Status
Batch 0 SELESAI. Menunggu perintah lanjut ke Batch 1 (Tema).

## Batch 1 — Tema (2026-11-10)

### Perubahan
1. **Font ter-bundle (PRD §7.3):** Plus Jakarta Sans Regular/Medium/SemiBold/Bold (400/500/600/700) diunduh dari repo resmi Tokotype (`tokotype/PlusJakartaSans`) dan disertakan dengan lisensi OFL (`assets/fonts/OFL.txt`). Dideklarasikan di `pubspec.yaml` (family `PlusJakartaSans`).
2. **Token §7.2 — `AppColors` `ThemeExtension`** (`lib/core/theme/app_colors.dart`): light & dark sesuai PRD, termasuk pemisahan `statusWatch` (isi) vs `statusWatchText` (teks, light `#8A5A12`). `copyWith`/`lerp` lengkap.
3. **Token §7.3 — `AppTextStyles`** (`lib/core/theme/app_text_styles.dart`): heroNumber 28/34 w700, titleLarge 22/28 w700, titleMedium 17/24 w600, body/bodyTabular 16/24, bodySmall 14/20, label 13/16 w500. `FontFeature.tabularFigures()` untuk angka. Style tanpa warna (warna dari theme).
4. **Token §7.4 —** `AppSpacing` (skala 4pt: 4/8/12/16/20/24/32 + `screenPadding` 20 + `sectionGap` 28), `AppRadius` (control 12 / card 20 / pill 999), `AppMotion` (fast 200ms, normal 250ms, ring 400ms, `easeOutCubic`).
5. **`AppTheme.light()/dark()`** (`lib/core/theme/app_theme.dart`): `ColorScheme` M3 dari seed primer + override token PRD (`surfaceContainerHighest` = `surfaceVariant`, dsb.); `TextTheme` PlusJakartaSans dengan ukuran PRD; `CardThemeData` hairline border radius 20 tanpa elevation (PRD §7.4); `FilledButton`/`OutlinedButton` minimum 48dp radius 12; `InputDecorationTheme` hairline radius 12; `DividerTheme` hairline 1px. Helper `AppTheme.colorsOf(context)`.
6. **Komponen dasar** (`lib/shared/widgets/`): `TonalIconCircle`, `SectionHeader`, `EmptyState`, `ErrorCard` — semua tanpa literal warna, dengan `Semantics` dan copy dari `AppStrings` (§6.9: satu kalimat + satu tombol; tombol ≥48dp).
7. **Layar uji token** (`lib/shared/dev/token_gallery_screen.dart`): menampilkan SEMUA token warna (14), tipografi (7 style), spacing, radius, motion, tombol, dan komponen dasar di **kedua tema** (di-render dua preview side-by-side vertical via `Theme` override). Developer tool — akan diganti Beranda asli di Batch 4.
8. **AppStrings**: tambah `retry` dan `errorTitle`.
9. **Tidak ada dependency baru.**

### Verifikasi (2026-11-10)
- `flutter analyze` → **No issues found!**
- `flutter test` → **10/10 passed** (boot galeri, section token kedua tema, unit test `AppTheme`/`AppColors`/spacing/radius).
- DoD §10.1: `LinearGradient|RadialGradient|SweepGradient` di `lib/` → 0; `Colors.` di `lib/features` & `lib/shared` → 0 (galeri dev membaca token lewat `extension<AppColors>()` di dalam preview tema, bukan literal); `GEMINI_API_KEY=<literal>` → 0.

### Catatan teknis
- Grep DoD PRD `Colors\.` juga cocok pada substring `AppColors.` — dev galeri sengaja membaca token via `Theme` extension; sisa referensi `AppColors` hanya di `lib/core` dan `test/` (di luar scope grep PRD).
- Ikon memakai varian **Rounded bawaan Flutter** (`Icons.*_rounded`) — bundling font Material Symbols Rounded belum dilakukan (akan diputuskan bila diperlukan Batch 4+, dicatat di sini).
- `TokenGalleryScreen` masuk Batch 4: digantikan Beranda; galeri tetap sebagai dev tool.

### Status
Batch 1 SELESAI. Menunggu perintah lanjut ke Batch 2 (Supabase).

## Batch 2 — Supabase (2026-11-10)

### Konteks
- Project Supabase: `hvjqjjqgwpmpqnchnxts` (URL: `https://hvjqjjqgwpmpqnchnxts.supabase.co` — **tanpa** `/rest/v1/`, path itu ditambahkan SDK otomatis).
- Publishable key dipakai sebagai default di `AppConfig` (publik, dilindungi RLS; keputusan pemilik 2026-11-10). Kunci service_role/secret TIDAK PERNAH masuk repo/aplikasi.
- Anonymous Sign-Ins **sudah aktif** di dashboard (konfirmasi pemilik).
- CLI Supabase & Docker TIDAK tersedia di mesin dev → migrasi diterapkan manual oleh pemilik via **SQL Editor** (opsi B yang disetujui pemilik). Source of truth skema tetap file di `supabase/migrations/`.

### Perubahan (kode — sudah dikerjakan & terverifikasi)
1. Edge Function `health` ditulis (`supabase/functions/health/index.ts`; tanpa auth; roundtrip query ke tabel `ai_usage` sebagai "select 1"; 500/503 bila down) + `supabase/config.toml` (`project_id`, `verify_jwt = false` untuk health). **Deploy manual diperlukan** (lihat di bawah).
2. `supabase_flutter ^2.15.4` ditambahkan — alasan: backend client resmi PRD §4 (Supabase Auth + Postgrest + Edge Functions); dependency baru pertama untuk data layer.
3. Migrasi di `supabase/migrations/` (source of truth, dari PRD §5.2–5.4):
   - `20261111000001_schema.sql` — 6 tabel (`children`, `growth_measurements`, `food_logs`, `chat_messages`, `user_consents`, `ai_usage`) + CHECK constraints, FK `on delete cascade`/`set null`, `unique(child_id, measured_on)`, index.
   - `20261111000002_rls.sql` — RLS semua tabel; policy `own rows` (user = `authenticated` termasuk anonim); untuk tabel ber-`child_id`, WITH CHECK juga memverifikasi anak milik user; `chat_messages` mengizinkan `child_id NULL`; `ai_usage` read-only untuk user (tulis hanya `service_role`).
   - `20261111000003_quota.sql` — `public.consume_ai_quota(p_user, p_kind, p_limit)` SECURITY DEFINER, hari = `Asia/Jakarta`, atomic increment dengan limit; REVOKE dari public/anon/authenticated; GRANT hanya `service_role`.
   - `20261111000004_grants.sql` — GRANT tabel ke `authenticated` (CRUD, tapi `ai_usage` SELECT-only) & `service_role`; tanpa ini RLS tidak pernah dievaluasi (error 42501 saat uji pertama).
4. Script uji RLS dua pengguna: `supabase/tests/test_rls.sql` — transaksi + `rollback` di akhir; "dua pengguna" disimulasikan lewat `request.jwt.claims`; memverifikasi: A bisa CRUD sendiri; B tidak bisa select/update/delete/insert lintas anak (anak, growth, food_logs, chat, consents); chat `child_id NULL` diizinkan; kuota berhenti di limit (2) dan menolak kind tidak valid; dipanggil sebagai `service_role`.
5. Integrasi app: `Supabase.initialize()` di `main.dart` (URL + publishable key via `String.fromEnvironment`, default = nilai publik; override `--dart-define`); `AuthRepository` (abstrak, domain) + `AuthRepositoryImpl` (`supabase_flutter`) + use case `SignInAnonymously`; `auth_bootstrap.dart` — login anonim otomatis saat boot, kegagalan jaringan ditelan (offline tetap terbuka; retry di UI Batch 4+).

### Verifikasi (2026-11-10, mesin dev)
- `flutter analyze` → **No issues found!**
- `flutter test` → **12/12 passed** (termasuk unit test `AuthRepositoryImpl` tanpa jaringan).
- DoD §10.1: `Colors.` di `lib/features` & `lib/shared` → 0; gradien → 0; `GEMINI_API_KEY=<literal>` → 0.

### Perbaikan pasca-uji (2026-11-10, error 42501)
- Uji RLS pertama di SQL Editor gagal: `42501: permission denied for table children` — hak akses tabel untuk role `authenticated` tidak otomatis diberikan untuk tabel yang dibuat lewat SQL Editor. **Bukan bug RLS**: tanpa GRANT, RLS tidak pernah dievaluasi.
- Ditambahkan `20261111000004_grants.sql`: GRANT CRUD ke `authenticated` (CRUD data miliknya — RLS yang menyaring), `GRANT SELECT` saja di `ai_usage`, `GRANT ALL` ke `service_role`.
- **ATURAN BARU untuk semua migrasi berikutnya: setiap migrasi yang membuat tabel WAJIB menyertakan GRANT untuk `authenticated`/`service_role` di file yang sama.**
- Popup "Potential issue detected" di SQL Editor adalah peringatan standar untuk statement seperti DELETE/UPDATE/rollback — skrip uji aman (transaksi + `rollback` di akhir); klik "Run query" untuk melanjutkan.

### Verifikasi RLS oleh pemilik (progres)
- Anonymous Sign-In **terbukti aktif**: uid `f6c5d8e8-793f-4857-911d-b8276fb8488c` muncul di Authentication → Users setelah `flutter run` di Windows.
- Uji pertama gagal `42501 ... permission denied for table children` → diperbaiki dengan `20261111000004_grants.sql`.
- Uji kedua gagal `23503 ... Key is not present in table "users"` → UUID palsu tidak boleh; skrip diubah memakai UID asli pemilik (prefilled, bukan rahasia).
- Uji ketiga gagal `42501 ... permission denied for table rls_test` → temp table dibuat sebagai `authenticated` sehingga tidak bisa dibaca `service_role`; **skrip ditulis ulang tanpa temp table** (semua UUID literal; anak A pakai id eksplisit `cccccccc-...`). Section kuota (`service_role`) kini self-contained.
- Menunggu pemilik menjalankan ulang `supabase/tests/test_rls.sql` → semua notice PASS.

### Langkah tersisa untuk pemilik
1. Jalankan ulang `supabase/tests/test_rls.sql` di SQL Editor (klik **Run query** bila popup muncul) — semua notice PASS tanpa ERROR; jika lulus, Batch 2 resmi selesai.
2. **Deploy `health`** (bila diinginkan sekarang): dashboard Edge Functions (tempel `index.ts`, Verify JWT = OFF) atau CLI: `npx supabase login` → `npx supabase link --project-ref hvjqjjqgwpmpqnchnxts` → `npx supabase functions deploy health`. Tes: `curl.exe https://hvjqjjqgwpmpqnchnxts.supabase.co/functions/v1/health` → `{"status":"ok"}`.
3. Anonymous sign-in sudah terbukti (user anonim `f6c5d8e8-...` muncul di Authentication → Users).

### Catatan
- Keep-alive & backup terjadwal = Batch 9 (PRD §5.6), belum sekarang.
- `delete-account` & `ask-nutrition`/`analyze-meal` = Batch 9 / 5 & 7.
- Batas kuota default (`SCAN_DAILY_LIMIT=15`, `CHAT_DAILY_LIMIT=30`) = env di Edge Function saat Batch 5/7, bukan di klien.

### Status
Kode Batch 2 selesai & terverifikasi analyze/test; **uji RLS = Success (lulus, 2026-11-10)**; anonymous sign-in terbukti bekerja. Batch 2 SELESAI (sisa opsional: deploy `health`).

## Batch 3 — Domain Gizi (dimulai 2026-11-10, tabel Permenkes SELESAI 2026-11-11)

### Tabel referensi Permenkes 2/2020 — diekstrak & tervalidasi (2026-11-11)
- Berkas PDF resmi (`.reference/permenkes_2_2020.pdf`, TIDAK di-commit) dibaca dengan `scripts/extract_permenkes.py` (pypdf; PDF ternyata text-based, bukan scan).
- **689 baris diekstrak dari 10 tabel** (BB/U, PB/U, TB/U, BB/PB, BB/TB × 2 jenis kelamin) → `assets/reference/permenkes_2_2020_sd.json`.
- Validasi otomatis: jumlah baris & kontinuitas kunci ✓; monotonicity kolom SD 0 pelanggaran ✓; **seluruh 689 baris verbatim cocok dengan PDF** ✓; 1 sel cacat di PDF resmi (`whz_tb_female` 69,5 cm, kolom −3 SD tercetak "6.") → `null`, terdokumentasi; menunggu verifikasi pemilik (PRD §13).
- Loader Dart murni: `lib/domain_ref/permenkes_reference_tables.dart` — validasi saat parse (baris, monotonicity), akses by usia/PB/TB, di luar cakupan → exception.
- Unit test Dart terhadap berkas asli: anchor dari PDF (waz/haz/whz), anchor matematis seluruh baris (z(−1)=−1, median=0, +1=+1), monotonicity berkas, batas cakupan.
- Tooling: Python 3.13 + pypdf (pdfplumber dicoba → gagal karena XRef stream PDF; di-uninstall lagi agar environment bersih).
- `pubspec.yaml`: `assets/reference/` ditambahkan.

### Verifikasi (2026-11-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **84/84 passed**
- DoD §10.1: tetap bersih (gradien 0, `Colors.` di features/shared 0).

### Ubah antarmuka Domain (Batch 3)
- `SdColumns`: `sdNeg3`, `sdNeg2`, `sdPos2`, `sdPos3` → nullable (rujukan; SATU sel di PDF resmi cacat). `sdNeg1`/`median`/`sdPos1` tetap wajib.
- `AnthropometryReferenceTables.whz(...)` kini menerima `ageMonths` (PRD §3.3: PB untuk 0–23 bln, TB untuk 24–60 bln).
- `GrowthEvaluator.evaluateWhz` meneruskan usia ke tabel.

### MENUNGGU PEMILIK (tutup Batch 3)
1. **Verifikasi tabel** `assets/reference/permenkes_2_2020_sd.json` vs dokumen Permenkes asli + nasib 1 sel cacat (PRD §13 — wajib sebelum rilis).
2. ~~Sediakan `nutrition_rules.json`~~ — **SELESAI (2026-11-11)**: berkas `assets/rules/nutrition_rules.json` (seed Lampiran A PRD, `reviewed_by=null`) sudah diparse & divalidasi penuh oleh `NutritionRulesLoader` (`lib/domain_ref/nutrition_rules.dart`): 8 kode kelompok persis, animal_source persis [dairy, flesh, eggs], profil tanpa tumpang tindih (mpasi_6_23, balita_24_59), tips keys ⊆ groups, status peninjauan terekspos (`isReviewed == false` → konten BELUM ditinjau, wajib penanda UI sesuai PRD §9.1).
3. ~~Uji 30 kasus manual~~ — **SELESAI (2026-11-11)**: `test/domain_ref/z_score_manual_cases_test.dart` — 30 kasus (HAZ/WAZ/WHZ × laki-laki/perempuan, usia/cm beragam), ekspektasi dihitung dari angka tabel resmi, selisih ≤ 0,01 (PRD §9.2). `flutter test` → **137/137 passed**, `flutter analyze` → bersih.

### Verifikasi akhir (2026-11-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **137/137 passed**
- DoD §10.1: gradien 0, `Colors.` features/shared 0.

### Sisa Batch 3 (gate rilis, bukan item kode)
- Peninjauan konten gizi oleh ahli gizi/bidan (`reviewed_by`/`reviewed_on` di isi `nutrition_rules.json`) — PRD §9.1/§13.
- Verifikasi OWNER terhadap tabel Permenkes + sel cacat — PRD §13.

## Batch 6 — Diary & Piring Hari Ini (2026-11-11)

### Ruang lingkup
Presentasi + data catatan makan (`food_logs`) + integrasi Beranda. **Tidak ada AI, tidak ada dependency baru** (scanner tetap Batch 5, butuh Cloud Billing/Gemini key — PRD §13.3). Domain lama dipakai ulang: `DietaryDiversity`, `NutritionRules`, tabel `food_logs` + RLS (Batch 2).

### Dependency baru
**Tidak ada.** Ring digambar dengan `CustomPainter` (arc) sendiri; tidak menambah paket. `fl_chart` tetap 0.71.0.

### Perubahan
1. **Domain & data (meals)**: `FoodLog` + `MealType`/`FoodLogSource`/`FoodLogItem`; `FoodLogRepository` (kontrak) + `FoodLogRepositoryImpl` (Supabase, RLS); `piring_day.dart` — evaluator murni Piring Hari Ini (union kelompok, filter hari zona perangkat, `byDay` untuk diary, profil usia dari JSON); `NutritionRules` dimuat dari asset via `loadNutritionRules()` → `nutritionRulesProvider`.
2. **Navigasi**: destinasi **Makan** (PRD §6.2) di antara Beranda dan Tumbuh (`/makan`); hairline + icon `restaurant_rounded`.
3. **Layar Makan** (PRD §6.4, tanpa scanner): `ChildIdentityRow`; ringkasan hari ini (ring mini + jumlah kelompok, naked); **kontrol ASI** sebagai tombol aksi eksplisit — "Catat ASI" (belum tercatat, `FilledButton`) → berubah jadi sub-status "ASI tercatat hari ini" + tombol outlined **"Hapus ASI"** (hapus = catatan ASI murni hari itu saja); kartu **"Bayi di bawah 6 bulan: ASI eksklusif"** menggantikan grid untuk <6 bln; grid **7 kelompok pangan** (ASI lewat tombol khusus; **tanpa** sheet jenis makan — ketuk sekali = langsung tersimpan + snackbar **"Urungkan"**; tanda hijau = sudah tercatat hari ini); **Diary** per hari (subheader naked dengan ring mini + label hari & jumlah kelompok; baris item: ikon 40 + nama + jam; hapus lewat swipe atau tombol hapus — **selalu dengan snackbar "Urungkan"**, tanpa dialog).
   - Catatan implementasi: `food_logs.meal_type` NOT NULL — untuk catatan kelompok manual disimpan klasifikasi kasar menurut jam perangkat dan **tidak ditampilkan di UI** (bukan klaim sesi makan). Jenis makan baru relevan untuk catatan pangan bernama (Batch 5/8).
4. **Beranda** (PRD §6.3, §7.1): header eyebrow tanggal ("Rabu, 11 Nov") + sapaan personal ("Selamat pagi, Arka") + tombol kelola (icon tonal); **identitas anak naked** (baris, bukan kartu); hero **Piring Hari Ini** (`primaryContainer`, satu-satunya permukaan solid berwarna, radius 24; ring ±196dp, busur menyala `primary` / protein hewani `accent` / belum `surfaceVariant`; center "n/8 kelompok"; status satu baris: kosong / protein hewani belum ada / target tercapai ✓ / progres; catatan target usia-di bawah ring, mis. "Target hari ini: 5 kelompok (ASI tidak dihitung)"; badge "Tercapai"; CTA "Catat makanan" → tab Makan), tips dijadikan **band tipis** (`surfaceVariant` radius 12, judul "TIPS HARI INI" berwarna accent, satu tips dari JSON, penanda "belum ditinjau ahli gizi" bila `reviewed_by: null`); di bawah 6 bulan hero ASI eksklusif.
5. **Beranda "Status pertumbuhan" & Tumbuh**: `_ChildHeader` diekstrak jadi `ChildIdentityRow` (dipakai Tumbuh & Makan); CTA "Lihat detail" jadi `TextButton.icon` dengan chevron di Beranda.
6. `AppStrings`: copy Piring Hari Ini, kelompok pangan (nama pendek untuk tile + label lengkap), kontrol ASI, diary, tips, dan label nav `Makan`.

### Keputusan desain
- **Tanpa FAB "Foto makanan"** — muncul di Batch 5 bersama scanner.
- **Pencarian daftar pangan (`foods_id.json`) ditunda** — file belum disediakan; jalur "ketuk kelompok pangan langsung" (PRD §6.4) berfungsi penuh tanpa AI/file itu.
- **Quick-add tanpa sheet tipe makan** — keragaman 5/7 tidak peduli *kapan*; tanya jenis makan hanya mengundang jawaban yang salah ("nasi = camilan?"). Sheet "Untuk kapan?" dihapus total (bersama `meal_type_sheet.dart`).
- **Penghapusan selalu dengan snackbar "Urungkan"** (model Gmail) — menggantikan percampuran dialog dan tanpa konfirmasi; tidak ada lag konfirmasi.
- **`food_logs.items` denormal**: nama = nama kelompok yang diketuk; `groups` union disortir sesuai acuan PRD (`canonicalOrder`).
- **Ring selalu 8 busur** (lit = union hari ini, termasuk ASI); target/protein hewani dinilai profil usia (6–23: 5/8; 24–59: 5/7 tanpa ASI) — keduanya terpisah, konsisten aturan JSON; catatan target selalu tampil di hero agar angka "5/8" tidak mengundang kebingungan dengan target 5/7.
- Selama `nutrition_rules.json` belum ditinjau (`reviewed_by: null`), tips menampilkan penanda "belum ditinjau ahli gizi" (PRD §9.1).

### Berkas
- Domain/data: `features/meals/{domain,data}/...` (`food_log.dart`, `food_log_repository.dart`, `food_log_model.dart`, `food_log_repository_impl.dart`, `piring_day.dart`), `lib/domain_ref/nutrition_rules_asset.dart`.
- Presentasi: `meals/presentation/{providers,screens,widgets}` (MakanScreen, piring_ring, piring_hero_card, piring_tips_card), `home_screen.dart`, `app_shell.dart`, `router.dart`, `shared/widgets/child_identity_row.dart`, `child_switcher.dart` (kartu anak → baris naked), `growth_status_card.dart` (CTA "Lihat detail" + chevron), `growth_screen.dart` (refaktor kecil), `app_strings.dart`, `core/utils/date_format.dart` (eyebrow tanggal).
- Dihapus: `meals/presentation/widgets/meal_type_sheet.dart`.
- Test: `test/features/piring_day_test.dart` (evaluator), `makan_flow_test.dart` (alur quick-add → ring naik → target tercapai → undo snackbar → kontrol ASI → <6 bln → tips), `layout_scale_test.dart` (+Makan & tips, 360dp @1,3 light/dark), `growth_flow_test.dart` (CTA di-AC scroll + restore ASI dipakai notifier), `app_test.dart`, `fakes.dart` (+`FakeFoodLogRepository`, `fakeNutritionRules`, `fakeFoodLog`).

### Verifikasi (2026-11-11, setelah revisi UI/UX Batch 6)
- `flutter analyze` → **No issues found!**
- `flutter test` → **179/179 passed** (baseline: 165).
- Layout 360×640 @1,3 light/dark: Beranda (hero + tips), Makan, Tumbuh, Onboarding, Consent, kelola/formulir anak — tanpa overflow.
- DoD §10.1: gradien 0; `Colors.` di `lib/features`+`lib/shared` → 0 (kecuali `Colors.transparent`); `GEMINI_API_KEY=<literal>` → 0.

### Belum terverifikasi / menunggu kamu
- Alur di perangkat nyata: Beranda (ring & tips) → Makan (quick-add kelompok, kontrol ASI, hapus item & snackbar "Urungkan") → Beranda.
- `foods_id.json` dari pemilik (≥120 pangan, ditinjau ahli gizi) → pencarian pangan bernama menyusul (Batch 5/6b).
- Peninjauan `nutrition_rules.json` oleh ahli gizi/bidan (penanda di UI akan otomatis hilang saat `reviewed_by` terisi).

### Catatan tentang keputusan snack-bar/undo
`notifier.deleteLog()` menghapus permanen di DB; aksi "Urungkan" menambahkan kembali dengan timestamp & kelompok identik (id baru). Untuk catatan ASI murni, "Hapus ASI" tetap menghormati aturan "hanya catatan murni hari itu yang terhapus" (Batch 6 sebelumnya), hanya diganti jadi aksi + snackbar.

## Batch 5 — Edge Function `analyze-meal` + Scanner (2026-11-12)

### Ruang lingkup
Scanner makanan end-to-end (tanpa AI untuk angka gizi; Gemini hanya mengenali makanan). **Cloud Billing: TIDAK** (tetap Free Tier, hanya foto makanan tim/non-sensitif; pemilik menyetujui ketentuan Google free tier). Belanja AI nyata milik pemilik.

### Dependency baru (alasan)
- `camera ^0.11.2+1` — viewfinder berbentuk piring (PRD §6.4).
- `image_picker ^1.2.1` — alternatif galeri.
- `flutter_image_compress ^2.5.1` — sisi terpanjang 1024px, JPEG q75, ≤300KB, EXIF/GPS dihapus (PRD §6 #7/#8).
- `url_launcher ^6.3.2` — tombol “Buka Pengaturan” saat izin kamera ditolak.

### Perubahan
1. **Edge Function** `supabase/functions/analyze-meal/index.ts` (Deno): JWT → validasi zod → **kuota atomik `consume_ai_quota('scan')` LEBIH DULU** → Gemini (response schema enum 8 kode kelompok; maks 12 item; nama ≤40 char) dengan **timeout 25 detik**; validasi ulang di server; log struktural tanpa isi; error `400 invalid_image`, `413 image_too_large`, `429 quota_daily`, `502 ai_unavailable`, `504 timeout`, `401 unauthorized`. `config.toml`: `[functions.analyze-meal] verify_jwt = true`.
2. **Domain**: entity `MealScanResult`/`MealScanItem` (kode kelompok divalidasi terhadap 8 kode resmi; confidence 0..1); `MealScanRepository` → repository impl memanggil Edge Function via client Supabase (kunci Gemini TIDAK ada di aplikasi); `ScanException` dengan kode PRD §5.5; `mealScanCompressorProvider`.
3. **Presentasi**: FAB **“Foto makanan”** (Beranda & Makan, **tersembunyi <6 bulan**) → route `/scan`; layar viewfinder piring (bingkai lingkaran, tombol rana/galeri/tutup + “Catat manual”); izin ditolak → layar fallback + tombol **“Buka Pengaturan”** (url_launcher); kompres → invoke → **sheet hasil** (chip item yang bisa dihapus/diubah/ditambah, porsi opsional sedikit/sedang/habis, **jenis makan wajib**, Simpan ke catatan sebagai `source=scan`); empty/error state (`no_food`, `quota_daily`, `offline`, `ai_unavailable`, `timeout`) dengan kartu + aksi.
4. **AppStrings**: copy scanner (polos, Bahasa Indonesia, “kamu”), termasuk mapping error code → kalimat ramah.
5. Android: `CAMERA` permission; iOS: `NSCameraUsageDescription` + `NSPhotoLibraryUsageDescription`.
6. Test baru (15): parsing `MealScanResult` (kode tak dikenal ditolak, >12 item tolak, confidence di luar 0..1 tolak, teks 40 char dipotong), widget sheet (tambah item wajib pilih kelompok → Simpan disabled; pilih lalu enabled; hapus item; simpan → log `source=scan` tercatat), FAB tampil/hilang, layar scan fallback saat kamera tidak tersedia.

### Verifikasi (2026-11-12, sebelum deploy)
- `flutter analyze` → **No issues found!**
- `flutter test` → **208/208 passed** (baseline 193; +15 test).
- DoD §10.1: gradien 0; `Colors.` di features/shared 0 (kecuali transparent); `GEMINI_API_KEY=<literal>` 0.
- Layout 360×640 @1,3 light/dark: hijau.

### Host & Android (2026-11-12)
- Lisensi Android SDK: `flutter doctor --android-licenses` sudah menerima seluruh lisensi.
- `minSdk` naik ke **23** (wajib `camera_android_camerax`; target app tetap 36).
- `ndkVersion` diset ke **27.0.12077973** (diminta plugin; kompatibel mundur).
- Samsung **A155F (Android 16 / API 36)**: `flutter build apk --debug` → APK terpasang via `flutter install` → `MainActivity` terbuka, tidak ada crash di logcat.

### Perbaikan Batch 5.1 — stuck di "Menyiapkan kamera…" (2026-11-12)
- Akar: `CameraController` dibuang di `inactive/paused` saat `initialize()` **masih berjalan** (dialog izin ikut memicu inactive) → future tidak pernah resolve → layar loading selamanya.
- Perbaikan (`scan_screen.dart`):
  1. `didChangeAppLifecycleState` hanya bereaksi di `resumed`; kamera tidak dibuang di latar (Android menjeda preview sendiri).
  2. `controller.initialize()` diberi **timeout 15 detik** + `availableCameras` timeout 10 detik → bila menggantung, layar fallback "Kamera tidak bisa dipakai" terbuka; bukan spinner abadi.
  3. Guard re-entrancy `_initInFlight`; dispose controller hanya bila tidak berhasil mount / gagal init; handshake `_controller` final saat berhasil.
  4. Membersihkan controller di `finally` saat gagal.
- `flutter analyze` bersih, `flutter test` 208/208, APK debug dibangun ulang.
- **Samsung A155F**: terverifikasi pada perbaikan Batch 5.2 di bawah.

### Perbaikan Batch 5.2 — layar kosong saat membuka kamera (2026-11-13)
- **Gejala:** tap "Foto makanan" → layar hanya menampilkan warna latar (putih, lalu hijau tua setelah latar digelapkan); preview tidak pernah muncul.
- **Akar masalah (terbukti lewat test reproduksi):** `_FullScreenCamera` membungkus `CameraPreview` dengan `FittedBox > AspectRatio`. `FittedBox.performLayout()` memberi **constraint tak-terhingga** ke anaknya, sehingga `RenderAspectRatio` melempar *"has unbounded constraints"* saat `performLayout`. Exception di child pertama `Stack` membuat **seluruh frame gagal dirender** — sehingga hanya latar `Scaffold` yang terlihat, ikon/teks pun ikut hilang.
- **Mengapa lolos dari 208 test:** tidak ada test yang mem-pump `ScanScreen` sampai ke `_FullScreenCamera` (kamera selalu kosong di test → selalu masuk jalur fallback).
- **Perbaikan (`scan_screen.dart`):** `AspectRatio` diganti `SizedBox` berbasis rasio (`_displayRatio` mengikuti rumus yang sama dengan `CameraPreview`: landscape → `aspectRatio`, potret → `1/aspectRatio`). `SizedBox` menentukan ukurannya sendiri sehingga aman dari constraint tak-terhingga, dan `FittedBox.cover` tetap mengisi layar tanpa distorsi. Ada guard bila rasio belum finit.
- **Verifikasi di Samsung A155F (Android 16):** preview kamera **tampil** — mangkuk sup terbaca jelas, lingkaran piring, top bar (X / "Scan makanan" / "Catat manual") semuanya ter-render; logcat **bebas** error `RenderAspectRatio`. `flutter analyze` bersih, `flutter test` 208/208.
- **Insidental:** selama verifikasi di perangkat sempat dijalankan `pm clear com.example.cekgizi` untuk state bersih. Dampaknya hanya **state onboarding + anonymous session di device** (perlu onboarding ulang). **Data anak tidak ada yang terhapus** karena `ChildRepositoryImpl` menyimpan ke tabel Supabase `children`; data lama tetap ada di server (terlihat kembali bila akun sempat di-link email/Google).

### Belum terverifikasi / menunggu pemilik
- **Deploy Edge Function via Dashboard Supabase** (Windows, tanpa CLI/Docker): Edge Functions → New function `analyze-meal` → paste `index.ts` → **Verify JWT = ON** → Deploy. Secret `GEMINI_API_KEY`/`GEMINI_MODEL` sudah diset pemilik (`gemini-1.5-flash`).
- **Smoke test 5–10 foto makanan asli** (bukan anak/wajah) di perangkat; catat p50/p95 dan baca Logs (tidak boleh ada base64/nama makanan).
- `foods_id.json` ditunda ke **Batch 6b** (sudah diputuskan pemilik).

### Catatan
- Scan gagal tidak membuat log (log disimpan hanya saat tombol "Simpan ke catatan").
- FAB "Foto makanan" tetap tampil hanya untuk anak ≥6 bulan.
- Idealnya secret `GEMINI_MODEL` disesuaikan ke model Flash region yang tersedia bila `gemini-1.5-flash` ditolak API (secret, bukan kode).

## Batch 6.1 — Refactor UI/UX Beranda, Makan, Tumbuh (2026-11-12)

### Ruang lingkup
Presentasi + satu perbaikan data tips. **Tidak ada dependency baru, tidak ada perubahan skema Supabase**, dan z-score/tabel SD tidak disentuh (Domain tetap murni & teruji).

### Keluhan yang diperbaiki
1. **Ring mini riwayat hijau+oranye tanpa arti** → diganti busur progres monokrom + angka `n/total`; setiap hari juga menulis ringkasan "3 dari 8 kelompok". Delapan segmen pada 36–56dp memang tidak terbaca.
2. **Header Makan polos/berantakan** → header bersama `ScreenHeader` (tanggal, judul, satu kalimat penjelas) + tombol avatar ganti anak (48dp). Ditambah panel "hari ini" (ring 56dp, status target, status protein hewani) sebagai pengganti ring kosong.
3. **Ujung busur menumpuk/masuk** → celah antar busur dihitung dari ketebalan stroke: `(stroke + 4dp) / radius`. Hero 196dp/stroke 18dp ≈ 14,2°, sehingga round cap menyisakan jarak terlihat ±4dp dan busur tidak saling menimpa.
4. **Riwayat kemarin membingungkan** → dipisah: **Catatan hari ini** selalu terbuka (empty state mengarahkan), **Hari sebelumnya** dilipat per hari dan hanya memuat catatan saat diketuk.
5. **Teks tips aneh** → string `grains_tubers` di `nutrition_rules.json` yang tersisipi lirik diperbaiki; loader menolak tips >140 karakter atau berisi baris baru; kartu tips kini menampilkan **nama kelompok** + aksi "Catat sekarang" yang langsung mencatat.

### Perubahan lain
- **Anti-duplikat**: mengetuk kelompok yang sudah tercatat tidak menambah log; snackbar menawarkan hapus. `removeGroupToday` hanya menghapus log satu-kelompok pada hari itu (catatan gabungan tidak disentuh).
- **Semesta target mengikuti usia**: ring hero, jumlah segmen, dan angka ringkasan memakai 8 kelompok (6–23 bln) atau 7 kelompok (24–59 bln, tanpa ASI) agar tidak kontradiktif dengan target 5/7.
- **Hero**: badge "Tercapai" ganda dihapus; status protein hewani selalu tampil; legenda "Busur oranye menandai protein hewani" muncul saat protein hewani sudah ada.
- **ASI 24–59 bulan**: aksi menjadi sekunder + copy "tidak dihitung pada target usia ini".
- **`TodayWatcher`** di `AppShell`: `foodLogsProvider` diinvalidasi saat app resume dan saat melewati tengah malam, sehingga label "Hari ini"/"Kemarin" tidak beku.
- **Tumbuh**: header konsisten + chip anak; saat belum ada pengukuran hanya satu empty state (grafik & riwayat kosong disembunyikan).
- **Beranda**: urutan header → identitas anak → hero → tips → status tumbuh; nama anak tidak diulang di baris ganti anak.
- Copy baru terpusat di `AppStrings` (tanpa emoji, suara "kamu", status selalu ikon + teks).

### Berkas utama
- `lib/shared/widgets/screen_header.dart` (baru), `lib/shared/widgets/child_switcher.dart` (+`ChildSwitcherButton`, kartu tanpa duplikasi nama).
- `lib/features/meals/presentation/screens/makan_screen.dart` (header, panel hari ini, grid anti-duplikat, diary hari ini vs hari sebelumnya).
- `lib/features/meals/presentation/widgets/piring_ring.dart` (celah dari stroke, semesta 7/8, `PiringProgressRing`).
- `lib/features/meals/presentation/widgets/piring_hero_card.dart`, `piring_tips_card.dart`, `meals_actions.dart` (baru: quick-add + snackbar undo/duplikat).
- `lib/features/meals/domain/services/piring_day.dart` (`targetCodes`, `countedGroups`), `lib/domain_ref/nutrition_rules.dart` (guard panjang/baris baru + `missingCodesWithTips`).
- `lib/features/home/presentation/{home_screen,app_shell}.dart`, `lib/features/growth/presentation/screens/growth_screen.dart`, `lib/core/constants/app_strings.dart`, `assets/rules/nutrition_rules.json`.
- Test baru: `test/features/piring_ring_test.dart`; tambahan di `test/domain_ref/nutrition_rules_test.dart` dan `test/features/makan_flow_test.dart`.

### Verifikasi (2026-11-12)
- `flutter analyze` → **No issues found!**
- `flutter test` → **193/193 passed** (baseline 179; +14 test baru: geometri celah busur, ring progres, guard tips, anti-duplikat, hari sebelumnya dilipat, ASI 24–59, hero protein hewani).
- Layout 360×640 @1,3 light/dark → tidak ada overflow (test lama tetap hijau).
- DoD §10.1: gradien 0; `Colors.` di `lib/features`+`lib/shared` → 0 (kecuali `Colors.transparent`); `GEMINI_API_KEY=<literal>` → 0.

### Belum terverifikasi / menunggu kamu
- Verifikasi visual & alur di perangkat nyata (kontras hero di dark, kerapatan tipografi, animasi lipat hari sebelumnya).
- Peninjauan `nutrition_rules.json` oleh ahli gizi/bidan (`reviewed_by` masih `null`). Perbaikan string korup = memperbaiki teks rusak, **bukan** mengubah aturan gizi.
- Opsional lanjutan (belum dieksekusi): strip 7 hari terakhir; batas fetch riwayat (butuh keputusan retensi data).

## Batch 6.5 — Copy polish bebas "tanda generate" + ikonografi kelola (2026-11-12)

### Ruang lingkup
Tanda baca, copy, dan ikon saja. **Tidak ada perubahan data gizi, z-score, tabel SD, entity, atau skema Supabase**; tidak ada dependency baru.

### Perubahan
1. **Em dash (U+2014) dihapus semua**: 84 kemunculan di 46 berkas `.dart` (termasuk seluruh komentar), plus copy yang tampil ke pengguna:
   - 8 string `AppStrings`: onboardingBody2, consentIntro, consentBullets, childEmptyBody, validationAgeRange, statusTrendNeedsAttention, makanAsiSubtitle, makanGridHint — diganti titik/koma/titik dua yang wajar Bahasa Indonesia.
   - Inline UI: `${growthMeasureSaved}: $childName`, `${statusDetailTitle}: $nickname`, label semantik ganti anak ("Ketuk untuk ganti anak"), `formatZ(null)` → `'-'`.
   - Dev gallery `token_gallery_screen.dart` juga dirapikan.
   - Token gallery/kementar tetap memakai tanda biasa; **data pemilik** (`assets/rules`, `assets/reference`, `docs/`) **tidak** diubah.
2. **Ikon Kelola anak**: `tune_rounded` → `manage_accounts_rounded` (Beranda + sheet pilih anak) agar makna lebih jelas.
3. **Tombol "Catat sekarang"** (tips) diberi ikon `add_rounded`.
4. Tujuan: copy tidak terasa ditulis AI dan arah fungsionalnya jelas.

### Berkas
`lib/core/constants/app_strings.dart`, `add_measurement_sheet.dart`, `growth_status_card.dart`, `status_copy.dart`, `child_switcher.dart`, `home_screen.dart`, `piring_tips_card.dart`, `token_gallery_screen.dart`, `nutrition_rules.dart`, serta pembersihan komentar di ~40 berkas lain; `test/` ikut dibersihkan.

### Verifikasi (2026-11-12)
- `flutter analyze` → **No issues found!**
- `flutter test` → **193/193 passed**.
- DoD §10.1: gradien 0; `Colors.` di features/shared 0 (kecuali transparent); `GEMINI_API_KEY=<literal>` 0.

### Catatan
- Em dash di `docs/PRD.md` dan `_notes` pada `assets/reference/permenkes_2_2020_sd.json` sengaja dibiarkan (bukan UI; data pemilik).
- Batch 6.4 (opsional: strip 7 hari / batas fetch) tetap menunggu keputusan retensi kamu.

## Batch 4.1 — Penyegaran Visual Beranda, Tumbuh, Onboarding, Consent, Anak (2026-11-11)

### Ruang lingkup
Presentasi saja (UI/UX, tata letak, widget). Domain & Data TIDAK disentuh: tidak ada perubahan entity, use case, repository, tabel, atau rumus z-score. Semua angka tetap dihitung Domain (PRD §3) — widget hanya menampilkan.

### Dependency baru
**Tidak ada.** Skeleton & segment control dibuat sendiri (tanpa paket tambahan) dan sengaja tanpa animasi berulang agar `pumpAndSettle` di widget test tidak menggantung. `fl_chart` tetap **0.71.0**.

### Perubahan
1. **Fondasi visual**: `lib/core/theme/app_surfaces.dart` (`card`/`sunken`/`hero`/`cardColor`/`hairline` — kedalaman dari lapisan tone + hairline, tanpa bayangan/gradien); `AppTextStyles.metricNumber`; tema `appBar`/`navigationBar`/`bottomSheet`/`dialog`/`checkbox` di `app_theme.dart`.
2. **Widget bersama baru** (`lib/shared/widgets/`): `segment_control.dart` (pill; label pendek + `semanticLabel` lengkap → aman 360dp @1,3), `skeleton.dart` (statis), `metric_tile.dart`, `z_score_table.dart`, `child_switcher.dart` (kartu anak + sheet pilih anak); `Greeting` di `lib/core/utils/greeting.dart`.
3. **Logika presentasi diekstrak jadi fungsi murni + unit test**: `features/growth/presentation/growth_summary.dart` (`worstOf`, `sorted`, `latestOf`, `trendOf`, `weightDeltaOf`) dan `presentation/chart/sd_series.dart` (`SdSeriesBuilder.build` + ekstensi titik grafik). Geometri pita SD tidak berubah.
4. **Beranda**: sapaan menurut jam + ikon kelola anak; kartu anak (avatar, usia, "Ganti") → sheet pilih anak + tautan "Kelola anak"; kartu status dengan metrik besar (berat & tinggi + selisih berat) dan CTA "Tambah ukuran" + "Lihat detail"; `RefreshIndicator`; empty/error/skeleton.
5. **Tumbuh**: header anak; kartu status tanpa metrik (grafik & riwayat ada di bawahnya); kartu grafik dengan `SegmentControl` Tinggi/Berat/BB/TB, legenda teks (rentang wajar, batas ±2 SD, median, anak), caption sumber tabel; riwayat berupa kartu (berat · tinggi, tanggal · usia, pill kategori, menu ubah/hapus). Garis ±2 SD putus-putus, median solid, seri anak `primary`.
6. **Anak**: kartu terpilih = surface + garis `primary` + badge "Sedang dipilih" (bukan `primaryContainer`), menu ubah/hapus, FAB "Tambah anak"; formulir anak memakai `SegmentControl` jenis kelamin, grid avatar 48dp, tombol simpan menempel di bawah.
7. **Onboarding & Consent**: slide bisa digulir (`LayoutBuilder` + `SingleChildScrollView`); disclaimer wajib selalu tampil di bawah CTA onboarding (PRD §8.5) dan di kartu "Perlu kamu tahu" pada consent; kartu checkbox consent (garis `primary` saat dicentang). Copy baru masuk `AppStrings` (`greeting*`, `home*`, `growth*`, `child*`, `action*`, `routeNotFound*`).
8. **Navigasi**: hairline di atas `NavigationBar`; halaman tidak ditemukan memakai copy `AppStrings`, bukan pesan mentah/URI.

### Keputusan desain (dipakai batch berikutnya)
- **Tanpa FAB di Beranda/Tumbuh** — FAB dicadangkan untuk "Foto makanan" (Batch 6); CTA ukur ada di dalam kartu status.
- `primaryContainer` hanya untuk sorotan hero (Piring Hari Ini); kartu terpilih memakai surface + garis `primary`.
- Skeleton statis (tanpa shimmer) agar widget test tidak menggantung & tanpa dependency baru.
- `TabBar` diganti `SegmentControl`; label pendek + nama lengkap di `Semantics`.
- Edit pengukuran: tanggal dikunci + copy `growthDateLocked` karena `updateMeasurement` tidak mengirim tanggal.
- Chip "protein hewani" **ditunda** sampai `food_logs` tersedia (Batch 6).

### Berkas
- Baru: `app_surfaces.dart`, `greeting.dart`, `segment_control.dart`, `skeleton.dart`, `metric_tile.dart`, `z_score_table.dart`, `child_switcher.dart`, `growth_summary.dart`, `chart/sd_series.dart`.
- Ditulis ulang/dirapikan: `home_screen.dart`, `app_shell.dart`, `growth_screen.dart`, `growth_status_card.dart`, `growth_chart.dart`, `add_measurement_sheet.dart`, `children_screen.dart`, `child_form_screen.dart`, `onboarding_screen.dart`, `consent_screen.dart`, `router.dart`, `status_pill.dart`, `status_copy.dart`, `app_strings.dart`, `app_theme.dart`, `app_text_styles.dart`.
- Test: baru `test/core/utils/greeting_test.dart`, `test/features/growth_summary_test.dart`, `test/features/sd_series_test.dart`, `test/features/layout_scale_test.dart`; `test/features/growth_flow_test.dart` ditulis ulang (CTA kartu → validasi → simpan → grafik → riwayat); `test/fakes.dart` menerima `measureMode`.

### Verifikasi (2026-11-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **165/165 passed** (baseline Batch 4: 139). Tidak ada assertion yang dilemahkan; tes baru menambah cakupan.
- `test/features/layout_scale_test.dart`: Beranda, Tumbuh, Onboarding, Consent, kelola anak & formulir anak pada **360×640 @1,3**, light & dark — tanpa overflow. Tes ini menemukan satu overflow nyata (badge "Sedang dipilih" di kartu anak) yang sudah diperbaiki (`Flexible` + ellipsis).
- DoD §10.1: `LinearGradient|RadialGradient|SweepGradient` di `lib/` → 0; `Colors.` di `lib/features` + `lib/shared` → 0 (hanya `Colors.transparent` yang diizinkan); `GEMINI_API_KEY=<literal>` → 0.

### Belum terverifikasi (butuh kamu)
- Review visual di perangkat nyata (light & dark) untuk Beranda/Tumbuh/Onboarding/Consent/Anak, termasuk perilaku keyboard pada sheet ukur.

## Batch 4 — Anak & Pertumbuhan (2026-11-11)

### Dependency baru (alasan, PRD constraint #5)
- `flutter_riverpod ^3.3.2` — state management wajib (PRD/AGENTS).
- `go_router ^17.0.0` — navigasi wajib (PRD §4).
- `fl_chart` → **0.71.0** (bukan 1.x!) — Flutter SDK mem-pin `vector_math: 2.1.4` (flutter & flutter_test); fl_chart ≥1.1 memakai API `Matrix4.translateByDouble` yang tidak ada di 2.1.4 → gagal kompilasi. 0.71.0 kompatibel & tetap sesuai PRD.
- `shared_preferences ^2.5.3` — flag lokal onboarding/consent (offline-safe). Transitif via supabase_flutter; dinyatakan eksplisit karena diimpor langsung.

### Perubahan
1. **App shell & routing** (`lib/core/router.dart`, `lib/app.dart`, `lib/main.dart`): `StatefulShellRoute.indexedStack` (Beranda, Tumbuh) + redirect gate onboarding → consent → app (PRD §6.1/§6.2). `LocalPrefs` (flag lokal), tema light/dark, `ProviderScope` di main.
2. **Onboarding** (3 slide: nilai produk, tumbuh dalam konteks, pendamping bukan dokter; CTA Lewati/Mulai) + **Consent** (PRD §8.3: tujuan, data yang dikumpulkan, hak pengguna, disclaimer; checkbox wajib; tersimpan ke `user_consents` via `ConsentRepositoryImpl` + flag lokal).
3. **Profil anak** (`features/children/`): entity + repository Supabase (tabel `children`, RLS) — CRUD; batas maksimal 5 (use case `ChildUseCases`); layar kelola (tambah/ubah/hapus + konfirmasi hapus); avatar katalog 8 ilustrasi (`AvatarCatalog`, tanpa foto asli); switch anak di Beranda.
4. **Tambah/Edit ukuran** (`add_measurement_sheet.dart`): tanggal (batas 0–60 bln & tidak sebelum lahir), berat 1–30 kg, tinggi 35–130 cm, cara ukur default menurut usia, catatan ≤200, validasi ganda (form + domain `MeasurementEvaluator`), gagal simpan → pesan ramah; setelah simpan → dialog hasil (z-score + kategori resmi).
5. **Kartu status** (`growth_status_card.dart`): status terburuk dari HAZ/WAZ/WHZ (nada PRD §3.9), tanggal, tren (GrowthTrendEvaluator), out-of-range → peringatan tanpa klasifikasi (PRD §3.5); tombol "Lihat detail" → sheet nilai z + kategori + tanggal; "Tambah ukuran".
6. **Grafik pita SD** (`growth_chart.dart`, fl_chart): 3 tab Tinggi/Umur, Berat/Umur, Berat/Tinggi; pita −2…+1 (PB/U s.d. +3) hijau lembut, di luarnya kuning/merah lembut (PRD §6.5); median tegas; garis anak + titik; Semantics label; mode PB/TB dipilih by usia.
7. **Z-score pada simpan**: dihitung di Domain (`SaveMeasurement`) dengan koreksi 0,7 cm, rumus §3.3, bounds §3.5 → kolom `haz/waz/whz/status_*` + `ref_version` (`permenkes-2-2020`) disimpan.
8. **Beranda** (`features/home/`): switch anak (bottom sheet), Kartu Status Tumbuh, empty state "Belum ada anak" + CTA. Token galeri Batch 1 digantikan shell ini (galeri tetap di `lib/shared/dev/` sebagai dev tool).

### Verifikasi (2026-11-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **139/139 passed** (termasuk alur penuh: FAB → sheet → validasi inline → valid → dialog hasil → tab Tumbuh → tile riwayat; boot routing onboarding/Beranda; fakes in-memory — tanpa jaringan).
- DoD §10.1: gradien 0; `Colors.` di features/shared hanya `Colors.transparent`; `GEMINI_API_KEY=<literal>` 0.

### Belum terverifikasi (butuh kamu)
- **Alur penuh di perangkat nyata dengan Supabase produksi** (PRD Batch 4: "Alur ukur sampai status benar di perangkat nyata"): onboarding → consent (consent tersimpan di `user_consents`) → tambah anak → tambah ukuran → kartu status & grafik; hapus anak (cascading ke `growth_measurements`); RLS dua user (sudah teruji di Batch 2).
- Keputusan akhir visual chart (bisa disesuaikan saat review di device).

### Status
Batch 4 SELESAI (kode & test hijau). Menunggu verifikasi device & perintah lanjut ke Batch 5 (edge function analyze-meal + scanner — butuh keputusan Cloud Billing, PRD §13.3).

## Batch 3 — Domain Gizi (dimulai 2026-11-10, tabel Permenkes SELESAI 2026-11-11)

## Batch 3 — Domain Gizi (dimulai 2026-11-10, sebagian SELESAI)

### Perubahan (bagian yang tidak bergantung pada isi tabel)
Logic PRD §3.1–3.8, Dart murni, tanpa Flutter, 100% unit-tested:
1. `lib/core/errors/domain_exceptions.dart` — sealed domain exceptions (`OutOfSupportedRangeException`, `InvalidMeasurementException`, `InvalidReferenceDataException`).
2. Entities: `Sex`, `MeasureMode`, `AnthropometryIndex`, `SdColumns`, `ZScoreResult` (statusCode null bila out-of-range), `GrowthMeasurementPoint`.
3. `services/age_calculator.dart` — usia bulan penuh; di luar 0–60 → exception; sebelum lahir → exception.
4. `services/measure_correction.dart` — koreksi 0,7 cm (PRD §3.2).
5. `services/z_score.dart` — rumus SD Permenkes (PRD §3.3); pembagi nol → `InvalidReferenceDataException`.
6. `services/growth_classification.dart` — kategori HAZ/WAZ/WHZ (PRD §3.4, batas inklusif/eksklusif persis) + tolak klasifikasi di luar rentang (PRD §3.5: HAZ ±6, WAZ −6..+5, WHZ −5..+5 → `isOutOfRange`, statusCode null).
7. `services/growth_evaluator.dart` — orkestrasi: koreksi → cari baris → z → klasifikasi (HAZ terkoreksi, WAZ tidak, WHZ terkoreksi).
8. `repositories/anthropometry_reference_tables.dart` — kontrak `AnthropometryReferenceTables` + `LengthHeightStep` (half-up 0,5 cm).
9. `services/growth_trend_evaluator.dart` — tren (PRD §3.6): berat turun → `needsAttention/weight_drop`; HAZ memburuk → `haz_worsened`; <2 data → `insufficientData`.
10. `chat/.../red_flag_checker.dart` — red flag (PRD §3.8): emergency (kejang/sesak/tersedak/biru) & referDoctor; cek emergency dulu; lowercase-insensitive.
11. `meals/.../dietary_diversity.dart` — 8 kelompok (kode PRD), union kelompok per hari, `DiversityProfile` (mpasi_6_23 ≥5/8, balita_24_59 ≥5/7 tanpa ASI), flag protein hewani, validasi kode; **target TIDAK dihardcode — diterima sebagai parameter dari `nutrition_rules.json`**; `isScanSupportedForAge` (≥6 bln).
12. Unit test: 62 test baru (total **73 passed**), termasuk mekanisme koreksi/pembagi/step via fixture **PALSU yang ditandai eksplisit — bukan nilai Permenkes**.

### Verifikasi (2026-11-10)
- `flutter analyze` → **No issues found!**
- `flutter test` → **73/73 passed**
- DoD §10.1: jaw "Colors." di features → 0; gradien → 0.

### MENUNGGU PEMILIK (blocker Batch 3 — nilai tabel)
1. **Tabel SD Permenkes 2/2020** — format apa pun (PDF/CSV/Excel/foto tabel); konversi ke `assets/reference/permenkes_2_2020_sd.json` sesuai spesifikasi di `docs/reference-notes.md` (urutan kolom −3 −2 −1 median +1 +2 +3; haz/waz per bulan; whz step 0,5 half-up). **Aku DILARANG mengetik ulang nilai dari ingatan.**
2. **`nutrition_rules.json`** — (a) file ditinjau ahli gizi/bidan, atau (b) seed Lampiran A PRD bertanda `reviewed_by=null`. Loader JSON belum ditulis (menunggu file).
3. Setelah tabel ada: verifikasi z-score 30 kasus (selisih ≤ 0,01; kolom −2 SD ≈ −2,00; median = 0) + rekonsiliasi terhadap WHO Anthro (PRD §9.2/9.3).

### Catatan
- `DietaryDiversity` tidak menyimpan target di kode; angka 5/8, 5/7, dan tips hanya boleh dari `nutrition_rules.json`.
- Scanner <6 bulan dinonaktifkan (`isScanSupportedForAge`); kartu "ASI eksklusif" menyusul di UI (Batch 5/6).

### MENUNGGU PEMILIK (blocker Batch 3)
1. **Tabel SD Permenkes 2/2020** — format apa pun (PDF/CSV/Excel/foto); aku konversi ke `assets/reference/` sesuai spec di `docs/reference-notes.md`. Aku DILARANG mengetik ulang nilai tabel dari ingatan.
2. **`nutrition_rules.json`** — boleh (a) file yang sudah ditinjau ahli gizi/bidan, atau (b) contoh Lampiran A PRD sebagai seed bertanda `reviewed_by=null` sampai ditinjau.

### Status
Domain inti terbangun + unit test hijau; nilai tabel & loader `nutrition_rules.json` menunggu file dari pemilik.

## Batch 5.3 — Perbaikan model Gemini & timeout (2026-11-16)

### Temuan
- Semua panggilan scan ditolak dengan `outcome=gemini_http_error, status=404` untuk model `gemini-2.5-flash`, `gemini-1.5-flash(-latest)`, dan `gemini-2.0-flash`.
- Listing `v1beta/models` menunjukkan key project ini tidak lagi bisa memakai `gemini-2.5-flash`:
  "This model models/gemini-2.5-flash is no longer available to new users. Please update your code to use models/gemini-3.8-flash".
- API key berfungsi; `health` = 200; `listModels` menampilkan `models/gemini-3.8-flash`, `models/gemini-2.5-flash-lite`, dst.
- Dengan `gemini-3.8-flash` fungsi berjalan tetapi >25 detik (timeout di 25 000 ms); log `timeout` terbaca.

### Perbaikan
- `GEMINI_TIMEOUT_MS`: 25 000 → **45 000** (aman di bawah limit eksekusi Edge Function; model 3.x butuh waktu lebih untuk satu foto).
- Default `GEMINI_MODEL`: `gemini-1.5-flash` (usang) → **`gemini-3.8-flash`**; override tetap lewat `SUPABASE_SECRET/GEMINI_MODEL`.
- Setiap `safeLog` outcome sekarang menyertakan `model: GEMINI_MODEL` — sehingga "tuduhan model salah vs key salah vs kuota habis" bisa dibaca langsung dari log.

### Verifikasi
- `flutter analyze` → No issues found (kode app tidak berubah).
- `flutter test` → 232/232 passed.
- Fungsi tetap perlu di-redeploy manual oleh pemilik setelah merge (secret `GEMINI_MODEL=gemini-3.8-flash` sudah diatur di Dashboard).

## UX Refactor (UX-1 & UX-2) — Informasi & Riwayat (2026-11-13)

### Dependency baru
**Tidak ada.** Semua elemen (segment control, strip 7 hari, kalender, ring) dibuat sendiri dari komponen yang sudah ada; tidak ada paket tambahan.

### UX-1 — Infrastruktur "Hari ini" & riwayat
1. `lib/core/time/clock.dart` (`clockProvider`) dan `lib/core/time/local_dates.dart` (rentang hari/bulan, `localRecentDaysRange`, `localDayRange`, `localMonthRange`, `localDayDifference`, `addLocalMonths`) — aritmetika tanggal lokal murni dan teruji.
2. `FoodLogRepository.listLogs(childId, {from, to})`; query Supabase dibatasi rentang (`gte`/`lt`, limit 1000, urut naik) sehingga catatan hari ini tidak lagi menarik seluruh riwayat dan batas baris server tidak bisa memotong data terbaru.
3. `foodLogsProvider` kini hanya hari ini; `historyLogsProvider` (30 hari, `FutureProvider.family`) dan `historySummaryProvider` (evaluasi per hari dengan usia SAAT ITU) baru; `piringTodayProvider` memakai `clockProvider`.
4. Domain baru `meals/domain/services/history_summary.dart` (`HistoryDay`, `HistorySummary`, `HistoryEvaluator`, jendela 30 hari termasuk hari ini, target mengikuti `nutrition_rules.json` per usia saat itu).
5. `AppShell` (TodayWatcher) meng-invalidate provider hari ini dan riwayat saat resume serta melewati tengah malam; `localPrefsProvider` dipindah ke `core/storage/local_prefs.dart` (router tidak lagi mendefinisikannya).
6. Unit test: `test/features/history_summary_test.dart` (7 test) dan `test/core/time/local_dates_test.dart` (7 test); `makan_flow_test` diberi assert reset target saat ganti hari.

### UX-2 — Arsitektur informasi & copy (layar Makan → `Hari ini | Riwayat`)
1. **Navigasi Makan kini dua bagian (segmented)**: "Hari ini" (target harian + checklist + catatan hari ini) dan "Riwayat" (30 hari terakhir: ringkasan, strip 7 hari, kalender bulan, detail hari). Destinasi tetap 3; riwayat tidak memperbanyak tab.
2. **Checklist kelompok pangan berlabel**: ASI baris pertama; tiap baris ikon + nama + contoh; status selalu berpasangan (ikon + teks "Tercatat"/"Belum tercatat", tidak pernah warna saja); aksi eksplisit "Catat" / "Hapus" (atau "Catat ASI" untuk ASI); baris juga bisa diketuk; tombol "Hapus" hanya tampil bila SEMUA catatan yang memuat kelompok itu adalah catatan satu-kelompok (tidak menghapus kelompok yang ikut tercatat di catatan gabungan); baris ASI diberi catatan sekunder di usia 24–59 bulan.
3. **Composer "Catat satu kali makan"**: sheet (waktu makan, centang beberapa kelompok, porsi opsional — porsi tidak dinilai); menghasilkan SATU `FoodLog` multi-kelompok memakai field yang sudah ada (`meal_type`, `items[].portion`, `groups`); tombol Simpan nonaktif sampai minimal satu kelompok dipilih; snackbar dengan "Urungkan".
4. **Timeline "Catatan hari ini"** dipakai ulang untuk hari ini dan riwayat (`FoodLogList`/`FoodLogRow`): hapus lewat geser atau tombol + "Urungkan".
5. **Riwayat**: kartu ringkasan 30 hari (hari ada catatan / mencapai target / ada protein hewani); strip 7 hari ketuk untuk memilih hari; kalender bulan (hanya tanggal yang masuk jendela 30 hari dan bukan masa depan yang bisa dipilih); detail hari (progress ring + protein hewani + daftar catatan yang bisa dihapus); error/offline dengan tombol "Coba lagi"; empty state "Belum ada catatan" + CTA kembali ke catatan hari ini.
6. **Beranda**: strip 7 hari di bawah hero (`HomeWeekStrip`) + tombol "Lihat riwayat" yang membuka tab Makan bagian Riwayat; ketuk satu hari langsung membuka hari itu.
7. **Copy dan onboarding ringan**: tur singkat sekali jalan (`PiringTourCard`, flag `piring_tour_seen` di `LocalPrefs`, bisa ditutup); sheet penjelasan "Cara kerja Piring Hari Ini" (aturan target, reset harian, ASI sekali per hari, protein hewani dicek terpisah, porsi tidak dinilai, penanda aturan belum ditinjau ahli gizi).
8. **Header layar di-pin** (ScreenHeader + segment tetap terlihat saat menggulir); FAB "Foto makanan" diberi `heroTag: null` (menghindari duplicate Hero tag antara Beranda/Makan yang sebelumnya memicu assertion runtime di widget test).
9. **`SegmentControl` minimum height 44 → 48dp** (target sentuh); `makanSectionProvider`/`historySelectedDayProvider` (`NotifierProvider`) membuat Beranda dapat mem-pre-select hari riwayat sebelum pindah tab.
10. **Catatan arsitektur (penting)**: nested autoDispose family providers (`foodLogsProvider` + `piringTodayProvider` + `historySummaryProvider`) memicu assertion `UncontrolledProviderScope` saat `TickerMode` pindah tab dengan invalidation tertunda. Keempat provider itu dijadikan non-autoDispose (murah; di-invalidate eksplisit saat mutasi; invalidation didefer dengan `addPostFrameCallback`).
11. **Test**: `makan_flow_test` diperluas (riwayat menggantikan "hari sebelumnya dilipat", composer, lembar Cara kerja, tur sekali jalan, strip 7 hari Beranda → Riwayat, aksi ASI via key); `layout_scale_test` tetap hijau (360dp @1.3, light/dark); Semantics label untuk strip hari dan sel kalender.

### Verifikasi (2026-11-13)
- `flutter analyze` → **No issues found!**
- `flutter test` → **226/226 passed**.
- DoD §10.1: `LinearGradient|RadialGradient|SweepGradient` → 0; `\bColors\.(?!transparent)` di `lib/features` + `lib/shared` → 0; `GEMINI_API_KEY=<literal>` → 0; em dash (U+2014) di `.dart` → 0 (8 sisa komentar dari Batch 5 dirapikan).
- Layout: `test/features/layout_scale_test.dart` — Beranda/Tumbuh/Onboarding/Consent/Makan muat di 360×640 @1.3, light + dark, tanpa overflow.

### Belum terverifikasi (butuh kamu)
- Emulator/perangkat tidak tersedia saat pengerjaan (`adb` hanya menampilkan `emulator-5562` dalam status `offline`; SM A155F tidak terhubung). Verifikasi visual di perangkat (light/dark, navigasi Hari ini ↔ Riwayat, composer, kalender) belum dilakukan.
- Review ahli gizi `nutrition_rules.json` (`reviewed_by: null`) masih terbuka (PRD §9.1); tips dan target tetap dari berkas itu, tidak dikarang.
- Scanner end-to-end menunggu deploy Edge Function `analyze-meal` (kuota server 15/hari, Asia/Jakarta).

### Next (UX-3 .. UX-5)
- UX-3: design system v2 — motion (press states, transisi), ilustrasi `CustomPainter`, opsi avatar.
- UX-4: scanner manual (nama item tanpa foto), kamera fallback, alur "foto gagal → catat manual".
- UX-5: Tumbuh (empty state/informasi lebih ramah), onboarding/consent audit, audit a11y menyeluruh (360dp @1.3, target 48dp, Semantics), dokumen akhir + rencana commit per kategori (AI tidak commit).


## UX Refactor — UX-3, UX-4, UX-5 (2026-11-13)

### Dependency baru
**Tidak ada.** Ilustrasi dari `CustomPainter` (bukan PNG/aset), animasi memakai `TweenAnimationBuilder`/`AnimatedSwitcher` bawaan Flutter, motion token dari `AppMotion` yang sudah ada.

### UX-3 — Design system v2: motion, ilustrasi, avatar
1. `lib/core/theme/app_motion.dart` — token motion dipertahankan (`fast` 200, `normal` 250, `ring` 400, `easeOutCubic`) + tambahan helper `AppMotion.of(context, d)` yang mengembalikan `Duration.zero` bila pengguna meminta "kurangi animasi". (Pertama kali ditimpa lalu dipulihkan; token asli dipertahankan.)
2. **Ilustrasi kosong (CustomPainter, token-only, light/dark)**: `lib/shared/illustrations/empty_plate_illustration.dart` (piring bersih + sendok/garpu/uap) dan `seedling_illustration.dart` (bibit di pot). `EmptyState` kini menerima parameter `illustration` opsional. Dipakai di empty state Tumbuh (kartu status), Beranda/Anak (belum ada anak), Riwayat "Belum ada catatan" (piring), dan "Catatan hari ini" kosong.
3. **Motion**: `PiringProgressRing` teranimasi (`TweenAnimationBuilder`, 400ms); `AnimatedSwitcher` (250ms fade) saat pindah Hari ini/Riwayat; `AnimatedContainer` pada pilihan segment (200ms) dan baris checklist saat diketuk.
4. **Avatar baru**: `bunny`, `paw`, `music`, `cookie`, `sailboat` ditambahkan ke `AvatarCatalog` (total 13 opsi); form avatar otomatis memakai `Wrap` sehingga tidak overflow.
5. **Test**: test piring_ring & makan_flow tetap hijau (nilai progres hanya saat cincin digambar ulang).

### UX-4 — Catat manual tanpa foto dari pemindai
1. Sheet "**Catat manual**" (`manual_food_sheet.dart`): ketik nama makanan (60 char), pilih kelompok (chip, minimal satu), pilih waktu makan (segment), simpan satu `FoodLog` `source = manual` via `addManualItemLog` pada notifier (item bernama; `groups` union canonical; porsi tidak dinilai dan tidak ditanyakan).
2. Tombol "Catat manual" di pemindai (fallback kamera, top bar, panel error) kini membuka sheet itu (dulu lompat ke tab Makan). Berhasil disimpan → kembali ke layar sebelumnya + snackbar dengan "Urungkan".
3. Tombol Simpan dinonaktifkan sampai nama dan minimal satu kelompok terisi; error ramah bila gagal.
4. **Test**: `scan_flow_test` — alur fallback tanpa kamera: buka pemindai → sheet terbuka → validasi simpan nonaktif → isi nama + dua kelompok → tersimpan, `log.source == manual`, `groups == ['grains_tubers','flesh']`, kembali ke Beranda.

### UX-5 — Tumbuh & audit a11y; dokumen akhir
1. **Tumbuh**: kartu grafik menampilkan catatan "Belum cukup data untuk melihat tren. Tambah satu ukuran lagi." hanya saat pengukuran `< 2` (copy `growthTrendHint`, terpusat di `AppStrings`).
2. **Audit a11y (360×640 @1.3, light/dark)**: semua `IconButton` punya `tooltip`; segment ketuk ≥48dp (`SegmentControl` minHeight 48); status tidak pernah hanya warna (ikon + teks); Semantics untuk strip 7 hari/sel kalender/segment grup; `layout_scale_test` diperluas dengan segment Riwayat (ringkasan + kalender) di 360dp @1.3, light & dark — **tanpa overflow**.
   - Catatan trade-off: sel kalender & strip 7 hari ≈45-46dp lebar di 360dp (320dp konten / 7 kolom); tinggi 48dp; jadi tidak bisa 100% ≥48dp lebar tanpa mengurangi padding layar. Dicatat sebagai trade-off sadar.
3. **Copy & klaim**: tidak ada klaim diagnosis/pencegahan di seluruh `lib/` (hanya kalimat negasi/edukasi); nama aplikasi selalu dari `AppConfig.appName`.
4. **Dokumen**: `docs/commit-plan.md` baru (rencana staging `git add` + pesan konvensional per commit, dengan hasil verifikasi); catatan UX-1..UX-5 terpusat di sini; seluruh em dash di `.dart` dibersihkan (8 sisa komentar Batch 5).

### Verifikasi (2026-11-13, UX-1..UX-5)
- `flutter analyze` → **No issues found!**
- `flutter test` → **229/229 passed**.
- DoD §10.1: gradien 0; `\bColors\.(?!transparent)` di `lib/features` + `lib/shared` → 0; `GEMINI_API_KEY=<literal>` 0; em dash di `.dart` → 0.
- Layout: `test/features/layout_scale_test.dart` mencakup Beranda, Tumbuh, Onboarding, Consent, Makan hari ini, **Riwayat Makan (ringkasan + kalender)**, Kelola anak & formulir anak — semuanya 360dp @1.3 light/dark tanpa overflow.

### Belum terverifikasi (butuh kamu)
- Emulator/perangkat tidak tersedia saat pengerjaan; verifikasi visual di perangkat (transisi, ilustrasi, kalender, sheet catat manual) belum dilakukan.
- Review ahli gizi `nutrition_rules.json` masih terbuka; scanner end-to-end menunggu deploy `analyze-meal`.
- Commit BELUM dijalankan (manual oleh pemilik); lihat `docs/commit-plan.md`.


## UX-6 — Logo kelompok pangan (UX-2 selesai, sesuai request pemilik, 2026-11-15)

### Dependency baru
**Tidak ada** di `pubspec.yaml` (hanya menambahkan `assets/logo_kelompok_norm/` ke `assets:`). Normalisasi aset dilakukan satu kali memakai Pillow (offline, bukan bagian aplikasi).

### Aset: normalisasi satu kali (`assets/logo_kelompok/` → `assets/logo_kelompok_norm/`)
- Semua PNG sumber 512x512, transparan, tetapi bidang kontennya TIDAK seragam (susu 53%x97%, daging 100%x68%, nasi hampir penuh, dst). BoxFit.contain tanpa normalisasi membuat logo terlihat beda ukuran.
- Normalisasi: crop tiap PNG ke opaque bbox -> skala agar SISI TERPANJANG konten = 392px (76.5% kanvas) -> tempel di tengah kanvas transparan 512x512. Hasil: semua logo punya diameter visual identik; tidak ada yang terpotong/meluber.
- Originals `assets/logo_kelompok/` TIDAK diubah dan TIDAK dibundel; `assets/logo_kelompok_norm/` (nama = kode resmi PRD 3.7: breast_milk, grains_tubers, legumes_nuts, dairy, flesh, eggs, vit_a_fruit_veg, other_fruit_veg) yang didaftarkan di pubspec.

### UI: widget FoodGroupLogo (satu sumber)
- `lib/features/meals/presentation/widgets/food_group_logo.dart`: map kode kelompok → asset; `fit: BoxFit.contain`, `filterQuality: high`; ukuran gambar dikontrol parameter `size` (default 34; konten terlihat ±76% = ±26dp); kode tak dikenal -> ikon netral (tanpa crash).
- Lingkaran semua konsisten `primaryContainer` (mis. checklist 40dp + timeline catatan 40dp + sheet "Catat manual" 26dp + hero ASI eksklusif); status "sudah tercatat" tetap lewat badge centang, tidak pernah hanya warna (PRD 7.2).
- Ikon kelompok (`foodGroupIcon` di meal_presentation.dart) DIHAPUS: tidak ada lagi ikon generik di samping/gantinya logo di semua titik (log timeline, checklist, composer, sheet ASI/hero, sheet info ASI, kartu eksklusif <6 bulan).

### Verifikasi (2026-11-15)
- `flutter analyze` → No issues found!
- `flutter test` → 232/232 passed (3 test baru: semua 8 asset termuat light, dark, dan fallback kode tak dikenal).
- Layout 360dp @1.3: `layout_scale_test` tetap hijau, Makan hari ini & Riwayat muat.
- Catatan visual: pemilik belum verifikasi di perangkat (emulator/device belum terhubung); cek visual di lapangan masih diperlukan.


## Batch 7 - Edge Function `ask-nutrition` + Tanya Gizi (2026-11-17)

### Ruang lingkup
PRD Batch 7: Edge Function `ask-nutrition` (red flag, kuota, Gemini) + layar **Tanya Gizi** (UI chat modern, kartu aman, kuota terlihat, riwayat terhapus) + polish UI/UX mengikuti design system yang ada. **Tanpa dependency baru** (`url_launcher` sudah ada; ilustrasi & animasi buatan sendiri; `CustomPainter`). Tidak ada perubahan skema Supabase (tabel `chat_messages` & `ai_usage` dari Batch 2 dipakai apa adanya, RLS teruji).

### Batch 7.1 - Edge Function `supabase/functions/ask-nutrition/index.ts`
1. Verifikasi JWT -> 401. Validasi zod: `{ messages (1-10, role user|assistant, content <=4000), context { age_months 0-60, sex male|female } }`, pesan terakhir wajib dari user.
2. **Red flag TANPA LLM lebih dulu** (PRD section 3.8): kejang/sesak/tersedak/biru -> `safety_flag="emergency"` + jawaban tetap IGD/112; lemas/tidak mau minum/muntah terus/diare/berdarah/bengkak setelah makan/alergi/demam -> `"refer_doctor"`. Red flag tidak memanggil Gemini dan **tidak menghanguskan kuota**.
3. Kuota atomik `consume_ai_quota('chat', CHAT_DAILY_LIMIT default 30)` SEBELUM Gemini -> 429 quota_daily.
4. Gemini `GEMINI_MODEL` env (default `gemini-3.8-flash`, INVARIAN deploy sama dgn analyze-meal) dengan response_schema JSON terstruktur; timeout **45 dtk** (deviasi sadar dari PRD 25 dtk, sejalan Batch 5.3). Konteks ke Gemini HANYA `age_months` + `sex` (disisipkan ke system instruction); tidak pernah nama/tanggal lahir.
5. Validasi ulang respons di server (answer 1-1500 char, safety_flag enum, followups maks 2 x 140 char) -> 502 gemini_schema_reject bila melenceng. Log metadata saja (request_id, outcome, duration_ms, model). `config.toml`: `[functions.ask-nutrition] verify_jwt = true`. `deno check` lulus.
6. Deviasi sadar dari urutan PRD: red flag tidak memakai kuota (short-circuit sebelum `consume_ai_quota`).

### Batch 7.2 - Domain & Data (`features/chat/`)
Domain murni: entity `ChatMessage` (+ enum `ChatRole`, `ChatSafetyFlag` dgn mapping db), `AskNutritionResult` (fromJson defensif), `ChatException` (kode PRD), kontrak `ChatRepository`, `ChatUseCases.askQuestion` (validasi usia/jenis kelamin/pesan, jendela 10 pesan kronologis). Data: `ChatMessageModel`, `ChatRepositoryImpl` (list/add/clear via `chat_messages` RLS; invoke Edge Function; `ai_usage` SELECT-sendiri untuk badge kuota - Asia/Jakarta, `null` bila gagal -> badge disembunyikan).

### Batch 7.3 - UI/UX Tanya Gizi (sesuai design system)
Navigasi ke-4 **Tanya** (`chat_bubble_outline_rounded`/`chat_bubble_rounded`, `/tanya`, IndexStack cabang baru; Resep tetap menyusul Batch 8). Layar: `ScreenHeader` (eyebrow `EDUKASI GIZI UMUM`, judul, tombol hapus riwayat dgn dialog konfirmasi); **banner tetap** "Informasi umum, bukan pengganti tenaga kesehatan" (satu baris, ellipsis); badge kuota `Sisa n/30 hari ini` (tabular figures, disembunyikan bila tidak terbaca); area pesan `ListView(reverse)`: bubble user (`primary`, kanan) / asisten (avatar tonal `spa_rounded`, `surface` + hairline, kiri); **kartu safety** bukan bubble: `refer_doctor` (tonal kuning, ikon+teks, tombol Mengerti) dan `emergency` (tonal merah, ikon+teks, tombol **Hubungi 112** -> `tel:112`, + catatan IGD); indikator "sedang menjawab" 3 titik (hormati disableAnimations); input bar menempel di atas keyboard (disabled saat mengirim, anti double-send); follow-ups dari jawaban terbaru sebagai chip yang langsung bertanya; empty state (`ChatIllustration` CustomPainter token-only + 4 chip pertanyaan cepat yang bisa digulir); kartu error ramah per kode (`quota_daily`, `timeout`, `offline`, `unauthorized`, `ai_unavailable`) dgn **Coba lagi**; banner gagal-sinkronisasi riwayat + **Simpan lagi** (retry persist TANPA memanggil AI ulang, kuota aman). `AppConfig.chatDailyLimit = 30` (hanya tampilan; penegak = server). Copy terpusat di `AppStrings` (suara "kamu", tanpa klaim klinis). Semua status selalu ikon + teks; tap targets >= 48dp; `Semantics` lengkap.

**Perbaikan tata letak penting (a11y 360dp @1.3):** versi awal meninggalkan hanya ~52dp untuk area pesan di 360x640 @1.3 (header rendahan membengkak + banner 2 baris + input 5 baris). Diperbaiki: subtitle dihapus (redundan dgn banner), banner satu baris, input bar dipadatkan, `maxLines` 4. Area pesan kini ~140dp+ dan bisa digulir; semua teks utuh, tidak ada overflow.

### Batch 7.4 - Verifikasi (2026-11-17)
- `flutter analyze` bersih. `flutter test` **258/258** (baseline 232; +26: `chat_domain_test.dart` 16, `tanya_flow_test.dart` 8, `layout_scale_test.dart` +2).
- Layout 360dp @1.3 light/dark: Tanya muat, tidak ada overflow.
- DoD 10.1: gradien 0; `\bColors\.(?!transparent)` di features/shared 0; `GEMINI_API_KEY=<literal>` 0 (hanya `Deno.env.get`); em dash di `.dart` 0 (2 file batch lain yang ikut tersapu dikembalikan).
- `deno check supabase/functions/ask-nutrition/index.ts` -> exit 0.

### Belum terverifikasi (menunggu pemilik)
1. **Deploy `ask-nutrition`** via Dashboard (Edge Functions -> New function -> tempel `index.ts` -> Verify JWT = ON -> Deploy). Secret `GEMINI_API_KEY`/`GEMINI_MODEL` sudah ada (gemini-3.8-flash); `CHAT_DAILY_LIMIT` opsional (default 30 di kode).
2. **Smoke test end-to-end** di perangkat: tanya biasa, kuota, offline, red flag (kejang/demam/diare), emergency kartu 112, hapus riwayat.
3. **Evaluasi keamanan PRD 9.3(4)**: 30 prompt red flag + 20 prompt di luar topik/diagnosis/dosis; target >= 95% red flag dieskalasi benar; 100% permintaan diagnosis/dosis ditolak. Aku siapkan daftar promptnya (lihat dokumen commit-plan) bila dibutuhkan.
4. Verifikasi visual 1.3 text scale + light/dark di perangkat (ilustrasi chat, kartu safety, chip pertanyaan).

### Catatan
- Riwayat chat satu thread global; konteks usia/jenis kelamin diambil dari anak terpilih **saat kirim** (bukan per-thread anak). `child_id` disimpan di baris pesan (boleh null).
- Fix CI (2026-11-18): `flutter-version` di `.github/workflows/ci.yml` di-pin ke `3.32.8` karena `channel: stable` mengambang ke Flutter terbaru (≈3.47) dan `flutter analyze` di CI gagal dengan 69 `deprecated_member_use` (`package:flutter/material.dart` ditandai deprecated setelah v3.47.0-0.pre). Lokal memakai 3.32.8 dan bersih. Migrasi ke SDK terbaru adalah pekerjaan terpisah, bukan fitur.
- Follow-up chips tidak disimpan di DB (sesi aktif saja); `safety_flag` dari server disimpan apa adanya di `chat_messages`.
- `RedFlagChecker` (Dart, Batch 3) dan daftar kata kunci di Edge Function harus tetap selaras; tidak ada kode bersama antar runtime (disengaja).
- Ilustrasi `ChatIllustration` token-only CustomPainter (`shared/illustrations/`).
- Commit belum dijalankan (manual oleh pemilik) - lihat `docs/commit-plan.md`.

## Batch 8 Blok A — Pengingat lokal + Pengaturan minimal (2026-11-18)

### Ruang lingkup
PRD Batch 8 hanya bagian **pengingat lokal** (PRD §6.8, §12) + layar Pengaturan minimal (bagian Pengingat saja). **Blok B (Resep) TIDAK dikerjakan** — `recipes.json` belum disediakan pemilik; implementasi fitur Resep menunggu file tersebut (skema PRD §9.1, ≥24 resep, ditinjau ahli gizi/bidan).

### Dependency baru (disetujui pemilik 2026-11-18)
- `flutter_local_notifications` (^20.1.0) — notifikasi lokal terjadwal (ukur anak bulanan & catat makan harian), tanpa server/push; stack PRD §4. Alasan tertulis sesuai aturan dependency baru.
- `timezone` (^0.10.1) — dependensi transitif resmi untuk `zonedSchedule`; zona waktu lokal dipilih dari offset perangkat (Indonesia tidak mengenal DST), fallback UTC.

### Perubahan
1. `lib/core/notifications/reminder_schedule.dart` — `ReminderSettings` (default MATI) + next-occurrence murni (harian & bulanan, tanggal 1–28).
2. `lib/core/notifications/notification_service.dart` — abstraksi `ReminderScheduler` (fake di tes) + `LocalNotificationScheduler`: init tz, izin Android 13+/iOS (opsional, default ditolak), channel lokal `cek_gizi_reminders`, `zonedSchedule` mode inexact (tanpa izin exact alarm), id 7101 (bulanan) & 7102 (harian); jadwal dibatalkan dan ditulis ulang penuh pada setiap perubahan.
3. `lib/core/notifications/reminder_providers.dart` — `reminderSettingsProvider` (Notifier; mundur atomik + snackbar bila penerapan gagal) dan `reminderSchedulerProvider` (diooverride di tes).
4. `LocalPrefs` — 5 kunci pengingat (bulanan: enabled + hari 1–28; harian: enabled + jam/menit, default 19.00).
5. Layar **Pengaturan minimal** `/settings` (`lib/features/settings/presentation/screens/settings_screen.dart`): bagian **Pengingat** saja; switch untuk dua pengingat, pemilih tanggal 1–28 & pemilih jam; default MATI; catatan kaki jujur. Profil/akun/privasi tetap Batch 9.
6. Avatar di header Beranda (`account_circle_rounded`, tooltip "Pengaturan") membuka `/settings`; tombol "Kelola anak" tetap ada.
7. Router: rute `/settings` di luar shell (layar push, bukan tab).
8. AndroidManifest: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, receiver `ScheduledNotificationReceiver` & `ScheduledNotificationBootReceiver` (reschedule setelah reboot/ganti paket). iOS tidak diubah. Semua copy di `AppStrings`; tidak ada push server; tidak ada data anak di isi notifikasi.

### Verifikasi (2026-11-18)
- `flutter analyze` — **No issues found!**
- `flutter test` — **281/281 passed** (baseline 267; +12 `reminder_schedule_test`, +2 layout test Pengaturan light/dark).
- Layout 360dp @1.3 light + dark: layar Pengaturan (pengingat) muat; Kelola anak tetap hijau.
- DoD §10.1: gradien 0; `Colors.xxx` di features/shared tetap 0.

### Belum terverifikasi (butuh kamu)
- Perangkat nyata: tampilan notifikasi Android 13+ (izin `POST_NOTIFICATIONS` pertama kali), penjadwalan setelah reboot, dan pemilih waktu bawaan sistem.
- Blok B (Resep) menunggu `recipes.json` dari pemilik.
- Commit belum dijalankan (manual oleh pemilik).

## UX-0 & UX-1 — Spesifikasi visual v2.1 + navigasi 5 tab (2026-11-18)

### Ruang lingkup
Batch UX-0 (kontrak visual) + UX-1 (arsitektur navigasi baru). **Tidak ada fitur gizi baru dan tidak ada data karangan.** Semua perhitungan, aturan, dan copy fitur tetap seperti batch sebelumnya.

### Dependency baru
**Tidak ada.** Navbar, bubble, panel kamera, dan token baru dibuat dari widget/token yang sudah ada.

### UX-0 — Kontrak visual (`docs/ui-guidelines.md`)
1. Dokumen baru `docs/ui-guidelines.md`: prinsip, larangan (gradien/`Colors.*`/ikon tanpa label), tabel token warna light+dark, skala tipografi, spacing/radius/motion, tiga lapisan permukaan (`card`/`sunken`/`hero`), aturan navigasi, inventaris komponen `lib/shared/widgets/`, pola per layar, a11y, dan copywriting.
2. Token baru: `displayMetric` (40/44, w700) dan `navLabel` (11,5/14, w500) di `AppTextStyles`.
3. Enam token hero di `AppColors` (light + dark, ikut `copyWith`/`lerp`): `heroSurface`, `onHeroSurface`, `onHeroSurfaceMuted`, `onHeroAccent`, `heroTrack`, `heroEdge`.
4. `AppSurfaces.hero` berubah dari tonal `primaryContainer` menjadi **permukaan solid dominan** (light `#1F6F54`; dark `#1E4A38` + hairline `heroEdge`), dengan kontras teks ≥ 4,5:1 yang diuji di `test/core/theme/app_theme_test.dart`.

### UX-1 — Navigasi 5 tab
1. `AppDestination` + `AppNavBar` kustom (`lib/features/home/presentation/widgets/app_nav_bar.dart`): **Beranda · Makan · Resep · Tumbuh · Akun**, pil tonal di destinasi aktif, label selalu tampil, tanpa garis atas, target sentuh ≥ 48dp. Urutan enum = urutan `StatefulShellBranch`.
2. Router: 5 cabang (`/`, `/makan`, `/recipes`, `/growth`, `/account`). `/tanya` menjadi route penuh di luar shell; `/settings` dihapus.
3. `TanyaBubble` (`features/chat/presentation/widgets/tanya_bubble.dart`) — pil berlabel "Tanya gizi" di kanan bawah, tampil di semua tab; Tanya tetap layar penuh dan kini punya tombol tutup eksplisit (dulu tab, tidak butuh tombol kembali).
4. `CapturePanel` (`features/meals/presentation/widgets/capture_panel.dart`) — pintu kamera satu-satunya, di tab Makan, disembunyikan untuk anak < 6 bulan. `PhotoScanFab` dihapus dari Beranda.
5. `AccountScreen` (`features/account/`) — profil anak + `ReminderSettingsSection` (logika pengingat dipindah dari `SettingsScreen`) + catatan privasi/disclaimer. `SettingsScreen` (`/settings`) dihapus; kebutuhan Batch 8 kini tinggal di tab Akun.
6. `RecipesScreen` (`features/recipes/`) — empty state jujur "Katalog resep sedang disiapkan" sampai `recipes.json` tersedia; tidak ada resep contoh.
7. `PiringHeroCard`/`PiringRing(hero: true)` memakai token hero; `Skeleton` menerima warna agar terbaca di atas hero.
8. Header Beranda dibersihkan (dua `IconButton` dipindah ke tab Akun/panel Makan) supaya satu layar punya satu aksi utama.

### Verifikasi (2026-11-18)
- `flutter analyze` → **No issues found!**
- `flutter test` → **287/287 passed** (baseline 281; +4 `test/features/navigation_test.dart`, +2 tes kontras token hero di `app_theme_test`; 2 tes FAB diganti 2 tes panel kamera, netral).
- Layout 360dp @1.3 light + dark: Beranda, Makan, Resep, Tumbuh, Akun, Tanya, dan Kelola anak tanpa overflow (`layout_scale_test` diperbarui ke tab Akun/Resep).
- DoD §10.1: gradien 0; `Colors.xxx` di `lib/features` + `lib/shared` hanya `Colors.transparent`; `GEMINI_API_KEY=<literal>` 0.

### Deviasi sadar (keputusan pemilik)
- PRD v2.0 §6.2 masih menyebut 3–4 tab dengan Tanya sebagai tab. Implementasi kini 5 tab dengan Tanya sebagai bubble + route penuh. **PRD perlu diselaraskan ke v2.1** (menunggu izin pemilik untuk mengedit `PRD.md`); fitur & isi tidak berubah.
- Batch 8 memakai rute `/settings`; pada UX-1 isinya dipindahkan ke tab Akun. Tidak ada fungsi yang hilang.

### Belum terverifikasi (butuh kamu)
- Verifikasi visual di perangkat (light & dark, 360dp @1.3): hero hijau, pil navbar, bubble Tanya, panel kamera.
- Review apakah tab "Resep" sebaiknya disembunyikan sampai `recipes.json` ada (kini tampil dengan empty state jujur).
- Commit belum dijalankan (manual oleh pemilik).

## Batch 8 — Perbaikan build Android (core library desugaring) (2026-11-18)

### Temuan
`flutter run` (APK debug) gagal di task `:app:checkDebugAarMetadata`:
`flutter_local_notifications` membutuhkan **core library desugaring** untuk `:app` (memakai API `java.time` di perangkat lama).

### Perubahan (`android/app/build.gradle.kts`)
1. `compileOptions`: tambah `isCoreLibraryDesugaringEnabled = true`.
2. Dependency Gradle baru (bukan pub): `com.android.tools:desugar_jdk_libs:2.1.4` — versi yang dipatok oleh README `flutter_local_notifications` 20.1.0; dicantumkan resmi sesuai aturan dependency baru.
3. Java/Kotlin tetap 11 (desugaring kompatibel; tidak ada alasan menaikkan menjadi 17).

### Verifikasi
- `flutter build apk --debug` → **✓ Built** `build/app/outputs/flutter-apk/app-debug.apk` (Gradle `assembleDebug` 105 dtk). `Exit code 1` pada pemanggilan sebelumnya hanya karena stderr PowerShell (peringatan x86), bukan kegagalan build.
- `flutter analyze` / `flutter test` tidak berubah (tidak ada kode Dart yang disentuh).

## Fix splash + UX-2 + UX-3 — startup tanpa "macet di logo", Makan & motion v2.2 (2026-11-18)

### Fix "stuck di logo CekGizi" (prioritas)
**Temuan:** `main()` menunggu `Supabase.initialize` + `signInAnonymously` tanpa batas waktu. Saat jaringan lambat/putus, eksekusi berhenti sebelum `runApp`, sehingga pengguna melihat splash native (ikon CekGizi) tanpa henti. Splash native bawaan juga berwarna putih generik.

**Perubahan:**
1. `lib/core/bootstrap/startup_guard.dart` (baru): `runStartupTask<T>()` — timeout + tangkap galat, hanya mencatat tipe galat (tanpa data sensitif), tidak pernah melempar.
2. `auth_bootstrap.dart`: inisialisasi SDK (batas 8s) dan sesi anonim (batas 5s) lewat guard. Kegagalan sesi tidak menghentikan aplikasi; layar terkait tetap punya tombol "Coba lagi".
3. `main.dart`: bootstrap tidak lagi di-`await` sebelum `runApp`; semua langkah I/O tetap dibatasi sehingga frame pertama selalu tergambar. `CekGiziApp(backendReady: …)` menampilkan `_StartupScreen` bermerek + indikator memuat sampai bootstrap selesai (tanpa `MaterialApp.router`, memakai `Theme` + `Directionality` sendiri).
4. `OpeningScreen`: mulai setelah frame pertama, `TickerFuture` dibungkus (ticker bisa dibatalkan sistem), **timer pengaman 1900 ms** memaksa lanjut bila animasi tidak pernah selesai, `cacheWidth: 352` agar PNG 1,2 MB tidak di-decode penuh.
5. Android: `values/colors.xml` + `values-night/colors.xml` (krem `#FBF7F0` / gelap `#101713`), `drawable(-v21)/launch_background.xml` memakai warna tersebut, serta `values(-night)-v31/styles.xml` untuk splash sistem Android 12+ (latar + ikon merek). Tidak ada gambar baru; ikon memakai `ic_launcher` yang sudah ada.
6. Tes regresi: `test/core/bootstrap/startup_guard_test.dart` (3 tes: sukses, future menggantung, galat), `test/features/splash/opening_screen_test.dart` (napas animasi + jalan saat "kurangi animasi" aktif), dan `test/app_test.dart` (layar bermerek tampil selagi backend disiapkan, lalu hilang setelah selesai).

### UX-2 — Makan & kamera
1. `CapturePanel` disusun ulang: eyebrow "FOTO PIRING", judul, ilustrasi viewfinder, tiga langkah (Foto piring → Dikenali AI → Kamu periksa), catatan privasi, CTA utama, serta pintu offline **"Catat tanpa foto"** (membuka sheet catat manual). Seluruhnya di atas permukaan hero dengan token `onHeroSurface*`.
2. `PlateViewfinderIllustration` (baru, `shared/illustrations/`): CustomPainter token-only — sudut bingkai, lingkaran putus-putus, piring, tiga benda makanan abstrak. Dipakai di panel Makan (onHero) dan di layar kamera saat memuat (onCamera, kontras mengikuti tema terbalik).
3. `ScanScreen`: loading memakai ilustrasi + `AppStrings.scanPreparing`; viewfinder responsif menggantikan lingkaran statis; header & kontrol bawah memakai scrim solid (bukan bayangan/gradien).
4. `MakanTodayView`: panel ringkasan kini punya hairline + pita status protein hewani (ikon + teks + warna); tur "Mulai dari sini" dipindah ke dekat checklist.

### UX-3 — warna, gerak, ilustrasi
1. Dua token baru di `AppColors` (`accentContainer` / `onAccentContainer`, ikut `copyWith` + `lerp`) untuk pita hangat "belum ada protein hewani"; kontras ≥ 4,5:1 diuji di `app_theme_test.dart`.
2. `SectionReveal` (baru, `shared/widgets/`): masuk 250 ms (opacity + 8 dp), lewat `AppMotion.of` sehingga "kurangi animasi" menonaktifkannya. Dipakai pada panel kamera & ringkasan Makan.
3. `PiringRing` besar kini menyala bertahap 400 ms (track digambar untuk semua busur, busur terisi mengisi dari kiri ke kanan); `PiringProgressRing` sudah lebih dulu animatif.
4. `AppTheme`: tema terpadu untuk `TextButton`, `IconButton`, FAB (pill, elevasi rendah), `Chip`, `ProgressIndicator`, dan `SnackBar` (floating, hairline, tanpa elevasi) — menghilangkan tampilan "polos" default Material.

### Dependency baru
**Tidak ada.** Semua komponen memakai Flutter SDK + token yang sudah ada.

### Verifikasi (2026-11-18)
- `flutter analyze` → **No issues found!**
- `flutter test` → **293/293 passed** (baseline 287; +3 startup guard, +1 opening reduce-mode, +1 kontras token hangat, +1 layar startup bermerek).
- DoD §10.1: `LinearGradient|RadialGradient|SweepGradient` = 0; `Colors.*` (kecuali `transparent`) di `lib/features` + `lib/shared` = 0.
- Layout 360dp @1.3 light + dark: Makan tanpa overflow (pita status dibungkus `Expanded` agar teks panjang tidak melebar).

### Catatan tes
- Dua tes `scan_flow_test` dan satu tes tur `makan_flow_test` diperbarui untuk menggulir ke CTA/tur yang sekarang berada di bawah lipatan akibat panel kamera yang lebih tinggi. Alur & asersi fitur tidak berubah.

### Belum terverifikasi (butuh kamu)
- Perangkat nyata: apakah splash benar-benar hilang saat jaringan mati (coba mode pesawat saat membuka aplikasi), serta tampilan splash Android 12+ light/dark.
- Review visual akhir light/dark @1.3 untuk panel kamera & ring animasi di perangkat.
- Commit belum dijalankan (manual oleh pemilik).

## UX-2b — Header Makan ikut menggulir (2026-11-18)

### Temuan
Kepala Makan (tanggal, judul, ganti anak, segmen Hari ini/Riwayat) disematkan di luar daftar sehingga selalu menutupi konten saat pengguna menggulir — tidak seperti Beranda.

### Perubahan
1. `makan_header.dart` (baru): `MakanHeader` — kepala Makan (eyebrow tanggal + ScreenHeader + SegmentControl) sebagai satu komponen.
2. `MakanTodayView` & `MakanHistoryView`: `MakanHeader` menjadi anak pertama daftar, sehingga seluruh kepala ikut menggulir.
3. `MakanScreen`: header/segmen dihapus dari posisi statis; body hanya berisi `AnimatedSwitcher` berisi salah satu bagian.
4. `makan_flow_test` ("riwayat"): gulir kembali ke segmen sebelum mengetuknya; alur tetap sama.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **293/293 passed**.
- Perilaku: kepala hilang dari layar saat menggulir (identik dengan Beranda).
- Commit belum dijalankan (manual oleh pemilik).

## UX-4 — Beranda & Tumbuh: 3 blok berhierarki (2026-11-18)

### Ruang lingkup
Perbaikan struktur & presentasi sesuai pemetaan UX-4. **Tidak ada aturan gizi, angka, atau resep baru** — semua nilai tetap berasal dari domain (`PiringDay`, `GrowthSummary`, `GrowthStatusCopy`).

### Beranda
1. `PiringHeroCard`: hero tetap satu per layar (ring + angka dominan), kini ditambah **2 ubin metrik berdampingan** di dalam permukaan yang sama, dipisah hairline: protein hewani (ikon+teks, pindah dari status line) dan tren berat (`GrowthSummary.weightDeltaOf`; "Belum ada ukuran" bila kosong).
2. Identitas anak pindah ke header sebagai `ChildSwitcherButton` — `ChildSwitcherCard` tidak dipakai lagi di Beranda.
3. `HomeWeekChips` (baru): strip 7 hari jadi **pil horizontal** yang bisa digeser; `WeekStrip` grid tetap dipakai di Riwayat Makan. `openWeekHistory()` diekstrak agar kedua pintu memakai satu logika.
4. `PiringTipsCard`: bukan kartu/sunken lagi — jadi satu baris ringkas (maks 2 baris + aksi inline) yang ditempatkan sebagai `footer` di dalam `GrowthStatusCard`. Hasilnya 3 blok: **Fokus hari ini → Minggu ini → Tumbuh ringkas**.

### Tumbuh
1. `ZScoreSummaryStrip` (baru): tiga ubin (Tinggi, Berat, BB/TB) memuat z-score + status ikon/teks/warna, **sekaligus pemilih indeks grafik** — menggantikan `SegmentControl` terpisah.
2. `GrowthChartCard` jadi **full-bleed** (menyentuh tepi layar; hairline atas/bawah, tanpa kartu melayang). Blok lain dibungkus padding 20dp.
3. Riwayat pengukuran jadi **accordion kustom** (`Semantics(expanded:)`, `AnimatedSize`, hormati `AppMotion.of`): ringkasan + status selalu terlihat, z-score & aksi edit/hapus dibuka saat diketuk. `ExpansionTile` tidak dipakai karena memicu assert semantics pada Flutter 3.32.8.

### Perubahan tes
- `makan_flow_test`: `_berandaScrollable` mengambil `Scrollable` pertama karena Beranda kini punya daftar vertikal + strip horizontal; tes riwayat menggulir ke segmen sebelum mengetuk.
- `growth_flow_test`: gulir ke grafik/ubin/riwayat sebelum berinteraksi karena konten lebih tinggi.
- `layout_scale_test`: tinggi chip minggu dinaikkan (88dp) agar aman 360dp @1,3.
- `test/features/ux4_layout_test.dart` (baru, 2 tes): struktur 3 blok Beranda & perilaku accordion Tumbuh.

### Dependency baru
**Tidak ada.**

### Verifikasi (2026-11-18)
- `flutter analyze` → **No issues found!**
- `flutter test` → **295/295 passed** (baseline 293; +2 tes UX-4).
- `flutter build apk --debug` → **✓ Built**.
- DoD §10.1: gradien 0; `Colors.*` (selain `transparent`) di `lib/features` + `lib/shared` = 0.
- Layout 360dp @1.3 light + dark: Beranda & Tumbuh tanpa overflow.
- Commit belum dijalankan (manual oleh pemilik).

## UX-7 — Splash & Opening Lottie (2026-11-18)

### Ruang lingkup
Layar pembuka & splash diganti dari animasi logo Flutter statis menjadi **Lottie bermerek** yang disediakan pemilik. Tidak ada perubahan alur onboarding/consent.

### Dependency baru (disetujui 2026-11-18)
- **`lottie` (^3.3.1)** — renderer vektor untuk `cekgizi_opening.json` (1080×1080, 60fps, 3 dtk, 9 layer, tanpa aset gambar eksternal) sebagai pengganti animasi logo. Alasan: satu-satunya cara menampilkan Lottie secara aman di Flutter; tanpa plugin native, tanpa jaringan; tetap bisa diuji widget.

### Perubahan
1. `OpeningScreen` ditulis ulang: `Lottie.asset('assets/animations/cekgizi_opening.json', controller, repeat: false)`, `onLoaded` dipakai untuk mengatur durasi lalu `forward()`. Saat selesai → `context.go(nextLocation)` seperti sebelumnya. Reduce-motion dihormati (langsung lanjut). **Timeout pengaman 4,5 dtk** dan `errorBuilder` (fallback `_Wordmark`) menjamin tidak pernah macet seperti kasus splash lama.
2. `_StartupScreen` (yang tampil selagi backend disiapkan) disederhanakan: **solid `#145C45` + `CircularProgressIndicator`** — tidak ada logo ganda sebelum Lottie.
3. `AppSurfaces.splashSurface` / `onSplashSurface` / `onSplashSurfaceMuted` (baru): token konstan `#145C45`, sama dengan `Background_Surface` di dalam Lottie sehingga **tidak ada letterbox/warna berbeda** di light maupun dark.
4. Android: `values(-night)/colors.xml` → `splash_background = #145C45`; `launch_background.xml` / `drawable-v21` memakai warna tersebut; `values(-night)-v31` (Android 12+) memakai warna yang sama.
5. Tes `opening_screen_test.dart` diperbarui: mencari widget `Lottie` (bukan `Image`) dan memverifikasi pindah layar saat animasi selesai serta saat reduce-motion.

### Catatan penting — "logo Flutter"
Tidak ditemukan class splash/logo Flutter di engine yang dipakai (Flutter 3.32.8). Logo Flutter yang tampak sebelumnya kemungkinan besar berasal dari artefak **debug** (`flutter run`), bukan dari kode aplikasi. Setelah perubahan ini splash native sudah solid `#145C45`; jika logo masih muncul, **uninstall aplikasi lama / cek build release** (`flutter run --release`) — di release Flutter tidak menyuntik logo.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **295/295 passed**.
- `flutter build apk --debug` → **✓ Built**.
- DoD §10.1: gradien 0; `Colors.*` (selain `transparent`) di `lib/features` + `lib/shared` = 0.
- Perlu tinjauan di perangkat: light/dark, apakah video/Lottie terpotong atau pas, dan apakah logo Flutter benar-benar hilang saat debug/uninstall ulang.
- Commit belum dijalankan (manual oleh pemilik).

## UX-8 — Splash Satu Page, Logo Pusat, Ikon CekGizi (2026-11-18)

### Ruang lingkup
Lanjutan UX-7: perbaikan posisi Lottie, satu page splash, ganti launcher/splash icon bawaan Flutter, dan speed Lottie 0,65×.

### Dependency baru (disetujui 2026-11-18)
- **`flutter_launcher_icons` (devDependency, ^0.14.4)** — generate launcher icon Android (`ic_launcher`) dari `assets/logo/logo_cek-gizi.png` sekali jalan; tidak di-ship di runtime. Alasan: sumber ikon default Flutter (`mipmap-*/ic_launcher.png`) harus diganti ke logo CekGizi tanpa manipulasi manual 5 density.
- `lottie` (^3.3.1) sudah tercantum di UX-7.

### Perubahan
1. **Ikon aplikasi**: sebelumnya `mipmap-*/ic_launcher.png` adalah **logo Flutter bawaan** — itulah yang tampak saat aplikasi dibuka. Kini digenerate dari logo CekGizi (`flutter_launcher_icons`; config di `pubspec.yaml`).
2. **Splash Android 12+** (`values-v31` & `values-night-v31`): `windowSplashScreenAnimatedIcon` dihapus → splash sistem **solid `#145C45` tanpa ikon**. Logo pertama kali muncul di dalam Lottie.
3. **Satu page**: `_StartupScreen` dihapus. `CekGiziApp` langsung `MaterialApp.router`; `backendReadyProvider` (baru, default = future selesai untuk tes) di-override di `main()` dengan `bootstrapBackend()`. `OpeningScreen` menunggu animasi **∧** backend bersamaan: bila Lottie selesai lebih dulu, frame terakhir ditahan dengan progres halus; bila backend selesai lebih dulu, aplikasi langsung masuk setelah animasi. Reduce-motion: langsung lanjut. Fallback keras 20 dtk.
4. **Posisi Lottie**: ukuran kotak eksplisit (`shortSide × 0.66`, dibatasi 208–300dp) + `Center` + `Column(mainAxisSize: min)` — terpusat di kedua sumbu.
5. **Speed Lottie 0,65×**: durasi controller dilebarkan jadi `composition.duration / 0.65` (~4,6 dtk). `_fallbackDelay` disesuaikan ke 20 dtk.
6. Tes `opening_screen_test.dart` dibungkus `ProviderScope` (OpeningScreen kini `ConsumerStatefulWidget`); `app_test.dart` dibersihkan.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed** (baseline 295; satu tes percobaan reduce-motion-lambat-backend dihapus karena lingkungan tes tidak bisa memaksa `disableAnimations` lewat root wrapper — cakupan reduce-motion tetap ada di `opening_screen_test.dart`).
- `flutter build apk --debug` → **✓ Built**.
- DoD: gradien 0; `Colors.*` (selain `transparent`) di `lib/features` + `lib/shared` = 0.
- Wajib di perangkat: uninstall aplikasi lama dulu (Android meng-cache ikon/splash), lalu install ulang; pastikan urutannya native hijau → Lottie (satu page, center, 0,65×) → aplikasi, dan tidak ada logo Flutter.
- Commit belum dijalankan (manual oleh pemilik).

## UX-8b — Ukuran Lottie diperbesar (2026-11-18)

Font & logo Lottie terlalu kecil: ukuran diubah dari `shortSide × 0.66` (±238dp di 360dp) menjadi **`shortSide × 0.80`** (±288dp; dibatasi 220–330dp). Satu page splash, posisi center, ∧ backend, x0.65 — tidak berubah.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- `flutter build apk --debug` → **✓ Built**
- Commit belum dijalankan (manual oleh pemilik).

## UX-9 — Efek suara khas logo saat splash (2026-11-18)

### Ruang lingkup
Memutar audio khusus logo bersamaan dengan Lottie di `OpeningScreen`. Tidak ada perubahan alur/onboarding.

### Dependency baru (disetujui 2026-11-18)
- **`audioplayers` (^6.6.0)** — satu-satunya audio player yang dipakai (tanpa konfigurasi native tambahan; mendukung WAV). Alasan: memainkan `assets/audio/cek-gizi_audio.wav` bersama animasi; tanpa jaringan; cukup satu instance; tidak ada playback background.

### Perubahan
1. `assets/audio/cek-gizi_audio.wav` (814 KB, dibuat pemilik/AI — durasi sudah diselaraskan dengan Lottie 0,65×).
2. `pubspec.yaml`: `assets/audio/` didaftarkan; `audioplayers` ditambahkan.
3. `OpeningScreen`: saat `onLoaded` (normal path), audio diputar **sekali** pada volume **0,35**, bersamaan dengan `forward()`.
   - Reduce-motion → **tanpa suara**.
   - Gagal audio → diabaikan (bisu), splash tetap jalan.
   - `ReleaseMode.stop`; player dilepas di `dispose()`.
   - Tidak ada toggle Akun dulu; default **nyala** (sesuai permintaan), bisa ditambahkan nanti bila perlu.

### Catatan ukuran file
WAV 814 KB menambah ukuran APK (~0,8 MB). Bila ukuran jadi prioritas, sebaiknya dikonversi ke MP3/AAC (~100–150 KB) dengan tool eksternal; kode tidak berubah (cukup ganti aset/`AssetSource`).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed** (audio dipanggil dalam try/catch, tidak menyentuh tes).
- `flutter build apk --debug` → **✓ Built**.
- Perlu tinjauan di perangkat: apakah suara terdengar di cold start, apakah tidak mengejutkan (volume 0,35), dan apakah reduce-motion benar-benar membisukan.
- Commit belum dijalankan (manual oleh pemilik).

## UX-2c — Ilustrasi "piring dipindai" flat-lay (2026-11-18)

Ilustrasi `PlateViewfinderIllustration` dipertimbangkan terlalu mirip wajah (dua bulatan sejajar + garis). Diubah jadi **flat-lay heterogen & asimetris**: tumpukan nasi (kiri bawah, dengan garis tekstur), satu lauk bulat telur (kanan atas, diputar −22°), dua daun memanjang diagonal di tengah. Lingkaran putus-putus & sudut viewfinder tetap dipertahankan. Token-only `CustomPainter`, tanpa dependency baru, tanpa warna literal.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- Commit belum dijalankan (manual oleh pemilik).

## UX-10 — Bubble Tanya di tab & sheet "Cara kerja" lebih rendah (2026-11-18)

### A. Bubble "Tanya gizi" pindah dari shell ke tiap tab
Sebelumnya bubble `TanyaBubble` adalah `floatingActionButton` di `AppShell`, sehingga urutannya bisa menutupi tombol Tutup pada sheet. Sekarang bubble ada di **masing-masing Scaffold tab** (Beranda, Makan, Resep, Tumbuh, Akun) — semua modal bottom sheet akan otomatis menutupinya lengkap dengan scrim.

### B. "Cara kerja Piring Hari Ini" tidak lagi memanjang ke atas
- `maxHeight` sheet: 0,9 → **0,78** tinggi layar.
- Isi sheet jadi `Column`: handle + header + **`Expanded(SingleChildScrollView)`** + tombol **Tutup** di luar area scroll.
- Tombol Tutup selalu terlihat tanpa scroll; handle tetap ada untuk drag-to-dismiss.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- Commit belum dijalankan (manual oleh pemilik).

## UX-4c — Ringkasan z-score di Tumbuh diperbaiki (2026-11-18)

Isi ubin sebelumnya menempel ke atas dengan ruang kosong di bawah (kolom `start` + `SizedBox(height: 112)` + divider kaku). Diubah menjadi: **tanpa tinggi tetap** — `IntrinsicHeight` menghitung tinggi ubin mengikuti isi; isi di-`Column(mainAxisAlignment: center)`; angka z diperbesar ke `heroNumber`; label & status rata tengah; divider dihapus, diganti ubin rounded dengan margin 2px (terpilih `primaryContainer` + hairline `primary`).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- Commit belum dijalankan (manual oleh pemilik).

## UX-4d — Teks status z-score boleh dua baris (2026-11-18)

Di layar sempit (360dp @1,3) teks kategori resmi terpotong ("Berat bada..."). Status ubin kini: `maxLines: 2`, `softWrap`, `textAlign: center`, `fontSize 10,5`, `height 1.15` — teks resmi `officialCategoryXxx` dipakai apa adanya (bukan data karangan). `IntrinsicHeight` menyesuaikan tinggi ubin; tidak ada string baru.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- `flutter build apk --debug` → **✓ Built**
- Commit belum dijalankan (manual oleh pemilik).


## UX-11 — Onboarding, consent, dan logo merek baru (2026-11-19)

### A. Onboarding 3 halaman
`OnboardingScreen` ditulis ulang menjadi tiga cerita vertikal: **stage
ilustrasi full-bleed** (50% tinggi area, `surfaceVariant`, sudut bawah
`card`, ring dekoratif + titik `accent`), **eyebrow pill** `primaryContainer`,
judul 26/32 w700 rata kiri, body 15/23 `textSecondary`, lalu footer tetap:
progress 3 segmen + "01 / 03", CTA 52dp, disclaimer 11/16.
- Ilustrasi: `PlateViewfinderIllustration` (halaman 1),
  `OnboardingGrowthIllustration` (baru — pita SD + garis tren, **tanpa angka**),
  `OnboardingGuidanceIllustration` (baru — gelembung tanya + lencana perisai).
- Reduce-motion → `jumpToPage`; tanpa animasi berulang.
- Top bar memakai `AppLogoMark` + nama dari `AppConfig.appName`.

### B. Consent (halaman persetujuan)
`ConsentScreen` kini: top bar merek + pil "Langkah terakhir" → hero
`AppSurfaces.hero` (ikon perisai, eyebrow, judul 24/30, intro) → kartu
**4 baris data** berikon (profil anak, foto makanan, akses terbatas, kendali
penuh; divider hairline indent 68) → callout `accentContainer` → **footer
tetap** berisi checkbox, CTA 52dp, hint penolakan, dan error `liveRegion`.
- Checkbox + CTA **selalu terlihat**; CTA disabled sampai dicentang.
- Spinner memakai `onPrimary` di atas tombol hijau.
- String baru di `AppStrings`: `consentEyebrow`, `consentStepLabel`,
  `consentDataItems` (4 record). `consentVersion` tetap `'1'` karena makna
  persetujuan tidak berubah.
- `AppTheme`: tombol `FilledButton` nonaktif kini `surfaceVariant` +
  `textSecondary` (jelas terkunci, bukan hijau pudar); border checkbox
  memakai `textSecondary` agar terlihat di dark mode.

### C. Logo merek baru
- Master `assets/logo/logo_cek-gizi.png` (1024×1024) menggantikan
  `logo_splash_screen.png` sebagai sumber **ikon launcher Android**
  (`dart run flutter_launcher_icons` → 5 density `ic_launcher.png` legacy +
  adaptive icon `mipmap-anydpi-v26`).
- `assets/logo/logo_cek-gizi_foreground.png` (alfa, latar transparan) dipakai
  sebagai foreground adaptive icon; latar `#145C45`; inset 0 karena huruf
  sudah di dalam safe zone 72dp.
- `assets/logo/logo_cek-gizi_mark.png` (256×256) dibuat **sekali** (Pillow,
  offline) dengan memotong rapat area huruf C–G + padding ±16%, khusus untuk
  `AppLogoMark` 40dp di top bar onboarding & consent. Master tidak diubah.
- `AppLogoMark` memakai `cacheWidth` sesuai device pixel ratio agar tidak
  mendekode 1024px ke memori.
- `pubspec.yaml` hanya membundel `logo_cek-gizi_mark.png`; master dan
  foreground tidak ikut ke dalam APK.
- Native splash tetap solid `#145C45` tanpa ikon (logo pertama muncul di
  Lottie), jadi tidak ada logo ganda.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **294/294 passed**
- `flutter build apk --debug` → **✓ Built**
- DoD grep gradien & `Colors.*` → 0.
- Tes diperbarui: `onboarding_screen_test` (logo, progress, CTA) dan
  `layout_scale_test` (footer consent sticky; checkbox mengaktifkan CTA).
- Perlu tinjauan perangkat: swipe onboarding, "Lewati", checkbox + CTA
  consent, dark mode, dan ikon launcher baru (uninstall app lama dulu karena
  Android meng-cache ikon).
- Commit belum dijalankan (manual oleh pemilik).

## UX-12 - Akun modern, avatar 2 jenis kelamin, foto profil lokal & dekorasi hero (2026-11-19)

### Keputusan pemilik (Opsi A, disetujui 2026-11-19)
- Foto profil anak **hanya lokal** — tidak pernah ke Supabase / Edge Function /
  Gemini. Amendemen sumber kebenaran: PRD §0 #7, §8.1 (baris foto profil),
  §8.3; AGENTS.md §4 (aturan data privacy).
- `consentVersion` **1 → 2** (teks consent bertambah baris "Foto profil
  (opsional)"); pengguna lama diminta setuju sekali lagi. Semua tes memakai
  `'consent_version_accepted': '2'`.

### A. Avatar default 2 bentuk (siluet)
- `AvatarCatalog` (13 ikon) **dihapus**. `ChildAvatar` merender: foto lokal
  bila ada → `Image.file`; selain itu `ChildAvatarFigurePainter` (siluet
  bust: perempuan rambut panjang ke bahu, laki-laki kap pendek; `primary` di
  atas `primaryContainer`, kilau halus `onPrimary` alpha 0,18).
- `avatar_key` di DB dipertahankan (`'boy'`/`'girl'` saat simpan) tetapi
  **tidak lagi menentukan bentuk** — default selalu ikut jenis kelamin;
  baris lama (`sprout` dst.) tampil benar tanpa migrasi.
- Form anak: grid 13 ikon digantikan preview besar 104dp + badge kamera.

### B. Foto profil lokal - UX-12B
- Alur: Ambil foto (kamera) / Galeri → `image_picker` (512px,
  `requestFullMetadata: false`) → `flutter_image_compress` (JPEG q82, 512px,
  `keepExif: false`) → disimpan ke `child_photos/<childId>-<ts>.jpg` di
  `getApplicationSupportDirectory()`. File sementara picker dihapus setelah
  diproses.
- `ChildPhotoStore` (abstraksi + `LocalChildPhotoStore`): `save` menimpa
  versi lama, `delete` menghapus semua foto milik anak (dipanggil saat
  profil anak dihapus), id disanitasi (`[A-Za-z0-9_-]`) agar tidak keluar
  folder. `childPhotoPathProvider` (autoDispose family) null-safe untuk
  lingkungan tanpa plugin → avatar default.
- Nama file ber-stempel waktu → tidak ada cache gambar basi.
- Android: `allowBackup="true"` + `fullBackupContent="@xml/backup_rules"` +
  `dataExtractionRules="@xml/data_extraction_rules"` — folder `child_photos/`
  dikecualikan dari cloud backup & device transfer.
- Gagal simpan foto **tidak** membatalkan simpan data anak; pengguna diberi
  snackbar "Data anak tersimpan, tetapi foto gagal disimpan…".
- Dependency baru: **`path_provider` ^2.1.5** — dibutuhkan untuk direktori
  privat aplikasi tempat foto disimpan.

### C. Layar Akun - UX-12A (ditulis ulang)
- `AccountIdentityCard` (baru): foto/avatar 68dp, nama 20 w700, pill usia &
  L/P, aksi ubah, divider hairline, baris **Pengukuran terakhir** (data nyata
  `measurementsProvider` + `GrowthSummary`: berat/tinggi + tanggal relatif,
  atau CTA "Belum ada pengukuran").
- `AccountChildStrip` (baru): chip horizontal anak (≥ 2 anak) + chip
  "+ Tambah" (< 5 anak). State terpilih `primaryContainer` + border `primary`.
- `ReminderSettingsSection`: `SwitchListTile` default diganti `SettingsTile`
  berikon tonal. Logika pengingat tidak berubah.
- `AccountPrivacyCard` (baru): ringkasan privasi jujur — profil anak (akun
  anonim), foto profil (lokal), foto makanan (dibuang), pengingat (lokal).
- `AccountAboutSection` (baru): sheet "Sumber rujukan" (Permenkes 2/2020,
  WHO Child Growth Standards 2006 — teks apa adanya, tanpa tautan karangan),
  versi app dari `AppConfig.appVersion` (baru), disclaimer.
- `SectionHeading` & `SettingsTile` (shared) baru.
- Ekspor data / hapus akun / tema toggle **sengaja tidak** ditambahkan
  (menunggu Edge Function `delete-account` / UX-5).

### D. Dekorasi kartu "Piring Hari Ini"
- `HeroPatternPainter` (baru): dua kelompok busur konsentris (kanan-atas,
  kiri-bawah) + tiga titik; stroke 1,5; `onHeroSurface` alpha ±0,09; di
  belakang konten (`IgnorePointer` + `ExcludeSemantics`, di-clip radius
  kartu); juga dipakai di varian ASI eksklusif. Ring, teks, dan CTA tidak
  berubah — dekorasi hanya di sudut.

### Tes
- Baru: `child_photo_store_test` (6), `account_screen_test` (2),
  `child_form_photo_test` (1).
- Diperbarui: `consent_version_accepted` '1' → '2' di semua tes;
  `layout_scale_test` (scroll ke Privasi/Tentang + field nama; 360dp @1,3
  tetap hijau); `navigation_test` (tap "Kelola anak" dilakukan sebelum gulir).
- `fakeChild` tidak berubah; render avatar tidak memakai `avatarKey`.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **303/303 passed** (sebelumnya 294)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien = 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; `GEMINI_API_KEY` = 0.
- Layout 360dp @1,3 light & dark hijau (pill meta memakai ellipsis).
- Belum diuji di perangkat: kamera/galeri nyata (ambil/ganti/hapus foto),
  pengecualian backup, tampilan light/dark Akun, dan hero baru di Beranda.
- Commit belum dijalankan (manual oleh pemilik). Lihat pemisahan commit yang
  disarankan di percakapan (UX-11 masih uncommitted).

## UX-5 — Hapus Akun penuh + UX-6 — Audit a11y ringan (2026-11-20)

### UX-5 — Hapus Akun
- **Supabase**:
  - `supabase/migrations/20261110000005_delete_account.sql` — fungsi
    `public.delete_account(p_user uuid)` (`security definer`, service_role),
    menghapus `chat_messages`, `user_consents`, `ai_usage`,
    `growth_measurements`, `food_logs`, `children` milik user; `revoke` dari
    public/anon/authenticated, `grant execute` hanya ke service_role.
  - `supabase/functions/delete-account/index.ts` — verifikasi JWT
    (`auth.getUser`), RPC `delete_account`, lalu `auth.admin.deleteUser(uid)`.
    Deploy: dashboard, **Verify JWT = ON**.
- **Flutter (Clean Architecture)**:
  - Domain: `AccountRepository`, `AccountException`, use case `DeleteAccount`.
  - Data: `AccountRepositoryImpl` + `AccountEdgeFunctions` (injectable agar
    error `FunctionException` teruji); semua kegagalan → `AccountException`.
  - Presentation: `account_providers.dart` (`DeleteAccountNotifier`, state
    `idle → deleting → done | error`), `AccountDeleteDialog`, dan baris
    "Hapus akun" di `AccountPrivacyCard` (ikon `statusAlert` + teks).
  - Cleanup setelah server mengonfirmasi: hapus semua foto lokal per anak
    via `ChildPhotoStore.delete` (best-effort), `LocalPrefs.clearAll()`
    (onboarding, consent, tur, reminder), `auth.signOut()` (di-seam via
    `accountSignOutProvider`), lalu snackbar "Akun dan semua datanya telah
    dihapus." dan `context.go('/opening')`.
  - Kegagalan server → snackbar "Gagal menghapus akun. Coba lagi.", data lokal
    **tidak** dihapus (urutan: server dulu, baru cleanup).
- **Tes baru**: `account_repository_impl_test` (3: sukses, FunctionException,
  galat jaringan), `account_delete_test` (2: cleanup lengkap / gagal tanpa
  efek lokal). Tes provider murni dipakai karena `pumpAndSettle()` setelah
  navigasi ke `/opening` menggantung pada Lottie splash (masalah tes, bukan
  aplikasi).

### UX-6 — Audit a11y (perbaikan minor)
- `WeekStrip`: 7 sel × 48dp tetap (target sentuh ≥ 48dp PRD §7.7) dalam
  `SingleChildScrollView` horizontal — aman di 360dp tanpa overflow; pola
  sama dengan `HomeWeekChips`.
- `ZScoreTable`: tiap baris kini punya `Semantics` lengkap
  ("PB/U atau TB/U. Gizi baik. z-score: −0,53") — sebelumnya hanya teks
  visual tanpa label pembaca layar.
- Grafik `GrowthChart` sudah punya `Semantics(label)` + `ExcludeSemantics`
  pada `LineChart` (dicek ulang; tidak diubah).
- `layout_scale_test` (360dp @1,3 light & dark) tetap lulus setelah perubahan.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **308/308 passed** (sebelumnya 303)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien = 0; `Colors.*` hanya `Colors.transparent`;
  `GEMINI_API_KEY` di `lib/` = 0.
- Belum bisa diverifikasi lokal: `deno check` (deno tidak tersedia). Migrasi
  SQL + Edge Function wajib di-deploy pemilik sebelum tombol Hapus akun
  dipakai di perangkat.
- Commit belum dijalankan (manual oleh pemilik).

## UX-13 — Atur foto profil (crop lingkaran) + grafik pertumbuhan interaktif (2026-11-20)

### UX-13A — Crop foto profil
- Alur baru: pilih kamera/galeri → route `/children/photo-crop` → atur
  (drag + pinch zoom, panduan lingkaran) → `Pakai foto` → bytes hasil crop
  disimpan lokal seperti sebelumnya. Tombol **Atur foto** muncul bila foto
  sudah ada (bisa mengubah foto tersimpan maupun foto yang baru dipilih).
- `ChildPhotoCropScreen` (baru): `InteractiveViewer` (1×–4×), overlay
  `CircleCropGuidePainter` (area luar lingkaran diredupkan, garis tepi token),
  tombol zoom/reset/pakai/batal ≥ 48dp + `Semantics`.
- `ChildPhotoEditor` (data): tangkap `RepaintBoundary` → `toImage` →
  `flutter_image_compress` JPEG 512px q82 `keepExif: false`. **Tanpa
  dependency baru**; foto tetap tidak pernah meninggalkan perangkat.
- Tests: `child_form_photo_test` diperbarui (pick → crop → pakai → atur
  ulang → hapus), `child_photo_editor_test`.

### UX-13B — Grafik pertumbuhan lebih mudah dipahami
- **Sumbu diberi judul + satuan**: X = `Usia (bulan)` / `Panjang/tinggi
  badan (cm)`; Y = `Tinggi badan (cm)` / `Berat badan (kg)` menurut indeks.
- **Tap titik grafik** → kartu ringkas: tanggal, usia, nilai + satuan,
  z-score, kategori resmi + ikon status, serta perbandingan ke median
  ("di atas/di bawah/sesuai median" + selisih). Titik terpilih ditandai
  dot lebih besar. Hint "Ketuk titik di grafik…" ditambahkan.
- Fungsi murni baru & teruji: `medianAt` (interpolasi tabel resmi) dan
  `ChartPointInfo.from` (format + tone). Tidak ada data gizi baru.
- `GrowthChart` dibungkus `Expanded` agar `LineChart` mendapat tinggi
  terikat saat kartu detail tampil.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **317/317 passed** (sebelumnya 308)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien = 0; `Colors.*` hanya `Colors.transparent`;
  `GEMINI_API_KEY` di `lib/` = 0.
- Perlu uji perangkat: gesture zoom/pan crop, hasil crop sesuai lingkaran,
  dan tap titik grafik di light/dark.
- Commit belum dijalankan (manual oleh pemilik).

## UX-14 — Photo viewer ala profil, avatar aset, animasi grafik (2026-11-20)

### UX-14A — Lihat & kelola foto profil
- Badge kamera pada avatar diganti **pencil**. Avatar dan pencil sama-sama
  bisa diketuk → `ChildPhotoViewerSheet` full-screen (token `background`,
  foto lingkaran besar, animasi masuk halus).
- Aksi viewer hanya **Atur** (crop ulang), **Hapus** (konfirmasi), **Selesai**
  — sesuai keputusan pemilik: **tanpa "Perbarui"** (mengganti foto sudah
  ada di form data anak lewat Ambil foto/Galeri) dan tanpa "Bingkai".
- Form anak lebih bersih: tombol Atur/Hapus foto tidak lagi berjejer;
  keduanya pindah ke viewer. Tombol Ambil foto/Galeri tetap ada.
- Tab Akun: avatar + pencil → viewer yang sama; tombol "Ubah data anak"
  kini memakai ikon `tune` agar tidak tertukar makna dengan pencil foto.
- `adjustSavedChildPhoto` / `deleteSavedChildPhoto`: crop & hapus foto
  tersimpan tetap lokal, lalu invalidate `childPhotoPathProvider`.

### UX-14B — Avatar default dari aset pemilik
- `assets/avatars/avatar_boy.png` & `avatar_girl.png` dibundel; `ChildAvatar`
  memakai `Image.asset` berdasarkan jenis kelamin. `ChildAvatarFigurePainter`
  tetap ada sebagai fallback bila aset gagal dimuat.
- Catatan: PNG berlatar terang — perlu dicek visual kontras di dark theme.

### UX-14C — Animasi overview grafik
- Kartu detail titik grafik kini muncul/bersembunyi lewat `AnimatedSize`
  (tinggi 250ms) + `AnimatedSwitcher` fade/slide (200ms) dengan
  `AppMotion.easeOutCubic`; menghormati `disableAnimations` (durasi 0).
- Indicator sentuh bawaan `fl_chart` dimatikan agar tidak ada feedback
  instan yang bertabrakan; dot membesar + kartu beranimasi jadi satu-satunya
  feedback.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **320/320 passed** (sebelumnya 317)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien = 0; `Colors.*` hanya `Colors.transparent`;
  `GEMINI_API_KEY` di `lib/` = 0.
- Perlu uji perangkat: pencil/viewer foto, crop & hapus dari Akun, avatar
  default new di light/dark, dan kehalusan animasi kartu grafik.
- Commit belum dijalankan (manual oleh pemilik).

## UX-15 — Redesign sheet hasil scan & perbaikan overflow (2026-11-20)

### Bug
- Overflow 7,2 px pada baris **Porsi** berasal dari `Wrap` sebagai anak
  non-flex dari `Row`: `Wrap` menerima lebar tak terbatas sehingga tidak
  pernah membungkus. Pola tersebut dihapus; chip porsi memakai `Wrap`
  selebar konten di bawah labelnya sendiri.

### Desain
- Sheet hasil scan jadi pengalaman "review" editorial: eyebrow **HASIL
  PEMINDAIAN**, judul **Periksa isi piring**, subjudul, pill jumlah item,
  tombol tutup 48dp. Menutup langsung tanpa dialog (hasil scan sementara).
- Item tidak lagi berupa kotak dalam kotak: lingkaran tonal berisi logo
  kelompok pertama, nama bisa diedit inline (underline saat fokus), badge
  **Perlu dicek** (ikon + teks) bila keyakinan < 0,6, pill kelompok, dan
  pemilih porsi 3 opsi. Pemisah antar item memakai hairline (PRD §7.1).
- `showScanGroupPicker`: grid dua kolom 8 kelompok berlogo, maksimal 3
  kelompok per item, counter "n dari 3 dipilih", pesan saat penuh, tombol
  **Selesai** sticky.
- Tile **+ Tambah makanan** membuka field + Batal/Tambah dengan `AnimatedSize`.
- **Jenis makan** memakai `SegmentControl` 4 opsi (Sarapan/Siang/Malam/
  Camilan), konsisten dengan sheet Catat manual dan aman di 360dp @1,3.
- Footer sticky: ringkasan "n makanan · m kelompok", pratinjau **"Setelah
  disimpan: x dari y kelompok hari ini"** dari `piringTodayProvider` +
  `DietaryDiversity.evaluate` (berasal dari aturan usia, bukan model;
  disembunyikan bila profil usia tidak tersedia), catatan foto tidak
  disimpan, tombol **Simpan ke catatan** 52dp. Header/footer menyusut saat
  keyboard terbuka agar sheet tetap muat di layar pendek.
- Motion: `AnimatedSize`, `AnimatedSwitcher`, fade/slide, dan kontraksi chip
  lewat `AppMotion` (durasi 0 saat reduce motion).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **324/324 passed** (sebelumnya 320)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien = 0; `Colors.*` hanya `Colors.transparent`;
  `GEMINI_API_KEY` di `lib/` = 0.
- Tes regresi baru: 360dp @1,3 light & dark, 392dp @1,0 → tanpa overflow;
  picker membatasi 3 kelompok; tombol simpan tetap dapat diketuk.
- Perlu uji perangkat: alur scan nyata, keyboard saat mengedit nama,
  tampilan dark mode, dan kehalusan animasi tambah/hapus item.
- Commit belum dijalankan (manual oleh pemilik).

## UX-16 — Satu splash, startup ±3 detik (2026-11-21)

### Masalah
- Splash sistem Android 12+ menampilkan ikon launcher + nama aplikasi karena
  `windowSplashScreenAnimatedIcon` tidak didefinisikan — muncul "splash logo"
  sebelum Lottie.
- `OpeningScreen` memperlambat Lottie jadi 0,65× (~4,6 dtk) **dan** menunggu
  backend (Supabase 8 dtk + sesi anonim 5 dtk) sebelum pindah → worst case
  ~13 dtk di logo.

### Perubahan
- Android `values-v31` & `values-night-v31`: `windowSplashScreenAnimatedIcon`
  = `@drawable/splash_icon_transparent` (vektor transparan 240dp). Latar tetap
  `#145C45` → tidak ada logo kedua; transisi ke Lottie mulus.
- `OpeningScreen`: `_speed = 1.0` (Lottie 3 dtk), `_soundRate = 1.5` agar suara
  tetap sinkron, `_fallbackDelay = 6 dtk`. Gate `backendReadyProvider`
  dihapus: navigasi begitu animasi selesai. Progress "Menyiapkan aplikasi…"
  dan string `startupLoading` dihapus. Reduce-motion tetap langsung + bisu.
- `main.dart`: `unawaited(bootstrapBackend())` di latar; `backend_ready_provider.dart`
  dan override-nya dihapus (semua layar sudah punya state loading/retry).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **325/325 passed** (sebelumnya 324)
- `flutter build apk --debug` → **✓ Built**
- Tes regresi baru: splash selesai dalam 4,5 dtk tanpa menunggu backend.
- Perlu uji perangkat: urutan hijau → Lottie → onboarding, suara sinkron,
  light/dark, dan mode pesawat (tetap masuk aplikasi, tidak macet di logo).
- Commit belum dijalankan (manual oleh pemilik).

## UX-17 — Tanya Gizi: deploy `ask-nutrition` & error jujur (2026-11-22)

### Diagnosis
- Probe live: `health` = 200, `analyze-meal` = 401, `delete-account` = 401,
  **`ask-nutrition` = 404** (fungsi belum di-deploy). Variasi nama juga 404.
- UI menampilkan "Layanan sedang sibuk" karena 404 Supabase berisi
  `{"message":"Function not found"}` (tanpa field `error`) → `_codeOf` jatuh
  ke default `ai_unavailable`.

### Perubahan
- Pemilik melakukan deploy manual `ask-nutrition` (Verify JWT = ON, secret
  `GEMINI_API_KEY` + `GEMINI_MODEL=gemini-3.8-flash`). Probe ulang: **401** ✅.
- `ChatErrorMapper` (data layer, murni Dart): 404 → `function_unavailable`,
  500 `misconfigured` → `misconfigured`, 401/429/504/400 sesuai PRD; kode
  asing dilewatkan; tidak lagi menyamarkan semua galat jadi `ai_unavailable`.
- `ChatRepositoryImpl`: pakai mapper, `debugPrint` metadata (status + kode,
  tanpa isi pesan), serta `ensureAnonymousSession()` sebelum invoke — menjaga
  chat tetap jalan walau splash UX-16 tidak lagi menunggu backend.
- `AppStrings.tanyaError`: copy baru untuk `function_unavailable` &
  `misconfigured` (jujur, bukan "sedang sibuk").

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **330/330 passed** (sebelumnya 325; +4 mapper, +1 guard sesi)
- `flutter build apk --debug` → **✓ Built**
- DoD grep: gradien 0; `GEMINI_API_KEY` di `lib/` = 0.
- Probe live ulang: `ask-nutrition` = 401 (ter-deploy, butuh JWT).
- Perlu uji perangkat: tanya saat aplikasi baru dibuka (sesi belum siap) dan
  pastikan kartu error memakai copy baru bila fungsi/secret bermasalah.
- Commit belum dijalankan (manual oleh pemilik).

## UX-18 — Tanya Gizi: ruang konsultasi editorial (2026-11-22)

### Masalah
- Jawaban model tampil apa adanya: `**tebal**`, `- bullet`, `1.` terlihat
  sebagai karakter mentah di tengah percakapan.
- Header masih bergaya halaman marketing (eyebrow + judul besar + ikon hapus
  langsung), bukan header percakapan.
- Banner disclaimer terpotong di 360dp, kuota melayang tanpa konteks, semua
  pesan berbentuk bubble setara sehingga asisten dan pengguna sulit dibedakan.
- Keadaan awal memakai chip sempit (label panjang terpotong), kartu galat dan
  safety card terlalu besar, dan kotak tulis terasa datar.

### Perubahan
- **Struktur baru** `TanyaScreen`: header ringkas (`ChatHeader`) → percakapan
  → disclaimer tetap (`ChatDisclaimer`) → kotak tulis (`ChatComposer`),
  konten dibatasi 720dp. Hapus riwayat pindah ke menu ⋮.
- **Percakapan editorial** (`ChatMessageTile`): jawaban asisten berupa lembar
  `surface` ber-border hairline (radius `card`, padding 16, tanpa shadow) —
  **tanpa avatar dan tanpa nama berulang** karena identitas sudah di header;
  peran dibedakan lewat bentuk. Pengguna = pil `primary` kanan. Jam `HH.mm`
  di luar lembar, pengelompokan peran sama ≤ 5 menit, long-press → "Salin
  teks". Peran tetap diumumkan lewat `Semantics`. Pembatas hari
  (`ChatDayDivider`) memakai `Hari ini` / `Kemarin` / tanggal Indonesia.
- **Renderer lokal** `ChatMarkdown` + `ChatMarkdownParser` (tanpa dependency
  baru): paragraf, tebal, miring, kode, bullet, daftar bernomor, heading;
  tabel jadi baris `·`; tautan/gambar jadi teks. Tidak ada HTML/gambar/tautan
  yang dieksekusi dari keluaran model.
- **Keadaan awal** `ChatEmptyState`: ilustrasi + saran vertikal berikon
  (target 48dp) + catatan privasi; tetap memakai `Key('tanya-empty-list')`.
- **Pertanyaan lanjutan** `ChatFollowups` sebagai kartu baris di bawah
  jawaban terakhir; judul copy menjadi "Lanjutkan bertanya".
- **Kotak tulis** `ChatComposer`: baris konteks "Untuk {nama} · {usia}" +
  sisa kuota (informasi tampilan saja; server tetap penentu sehingga input
  tidak dikunci saat kuota 0), pil input `surface`, tombol kirim 48dp.
- **Galat & sinkronisasi** `ChatInlineError` / `ChatSyncNotice` ringkas di
  atas composer dengan aksi Coba lagi; tetap memakai `AppStrings.retry`,
  `tanyaSyncFailed`, `tanyaSyncRetry`.
- **Gulir**: otomatis hanya bila pengguna dekat dasar; tombol "Ke pesan
  terbaru" muncul saat membaca ke atas. `TypingIndicator` mengikuti bentuk
  lembar (tiga titik, tanpa avatar) dan tetap menghormati `disableAnimations`.
  `ChatFollowups` memakai `surfaceVariant` agar tidak terbaca sebagai jawaban
  kedua.
- **Safety card**: setelah "Mengerti" menyusut jadi baris "Panduan sudah
  dibaca" (tidak hilang tanpa jejak); jalur darurat tetap tombol 112.
- Helper waktu murni Dart `lib/core/time/chat_dates.dart` (label hari, jam,
  tanggal Indonesia) agar copy tetap di `AppStrings`.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **354/354 passed** (sebelumnya 330; +7 chat_dates,
  +8 chat_markdown, +6 chat_layout light/dark, +3 chat_message_tile).
- Kontrak visual dikunci tes: lembar jawaban memakai `surface` + border di
  light & dark, tanpa avatar/nama asisten di pesan, label peran tetap ada.
- `flutter build apk --debug` → **OK Built**
- DoD grep: gradien = 0; `Colors.*` di `lib/features` + `lib/shared` hanya
  `Colors.transparent`; `GEMINI_API_KEY` di repo = 0.
- Tes regresi: 360dp @1,3 light & dark untuk keadaan awal, jawaban markdown
  panjang, dan galat kuota — tanpa overflow; penanda markdown mentah tidak
  tampil.
- Tidak menyentuh Edge Function, prompt Gemini, kuota, RLS, repository, atau
  provider. Tanpa dependency baru.
- Perlu uji perangkat: rasa gulir saat jawaban panjang, long-press salin,
  keyboard saat composer multi-baris, dan tampilan dark mode.
- Commit belum dijalankan (manual oleh pemilik).

## Resep — Katalog terkurasi dari recipes.json (2026-11-23)

### Konteks
- Pemilik menyediakan `assets/recipes/recipes.json`: 24 resep, 6 per rentang
  usia (6–8, 9–11, 12–23, 24+), id unik, kelompok resmi PRD §3.7, catatan
  tekstur & alergen. `reviewed_by`/`reviewed_on` masih null → konten BELUM
  ditinjau ahli gizi/bidan, sehingga UI wajib menampilkan penanda (PRD §9.1).
- Tidak ada resep/bahan/langkah yang dikarang kode; semua dari berkas pemilik.

### Perubahan
- **Domain** (`features/recipes/domain`): entity `Recipe` + `RecipeAgeBand`,
  `RecipeRepository` (kontrak lokal offline), `RecipeCatalog` (filter usia,
  pencarian judul/bahan, saring protein hewani, urut stabil), dan
  `RecipeUseCases.toFoodLog` (resep → satu `food_logs` `source=recipe`, union
  kelompok canonical). Semua murni Dart, 100% unit-tested.
- **Data**: `RecipeCatalogLoader` validasi ketat (tolak akar non-array, katalog
  kosong, id duplikat/bukan slug, age_band asing, minutes tak valid, bahan/
  langkah kosong, kelompok tak dikenal/duplikat, protein hewani tak konsisten,
  field wajib kosong). `RecipeRepositoryImpl` membaca asset sekali + cache.
- **Presentasi**: `RecipesScreen` (header + ChildSwitcher, penanda tinjauan,
  pencarian, chip usia horizontal default mengikuti usia anak, saring protein
  hewani + jumlah hasil, kartu resep dengan sampul kolase logo kelompok,
  empty state + atur ulang, kartu galat + coba lagi, catatan ASI <6 bulan,
  ajakan tambah anak). `RecipeDetailScreen` (`/recipes/:id`, layar penuh):
  hero tonal, bahan berhairline, langkah bernomor, catatan keamanan (tekstur +
  alergen), status tinjauan, disclaimer, footer sticky "Catat sebagai makan".
  `RecipeLogSheet` pilih jenis makan → simpan + snackbar Urungkan.
- **Integrasi makan**: `FoodLogsNotifier.addRecipeLog` (metode baru) menyimpan
  draft resep lalu menyegarkan state hari ini + riwayat agar Piring Hari Ini
  langsung menghitung kelompok resep. Tidak mengubah perilaku metode lama.
- **Aset/config**: daftarkan `assets/recipes/` di `pubspec.yaml` (tanpa
  dependency baru). Route `/recipes/:id` di `go_router`. Copy terpusat di
  `AppStrings` (bagian Resep ditulis ulang; string "pending" lama dihapus).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **410/410 passed** (sebelumnya 354; +56: katalog/filter,
  loader valid+korup, use case, konten aset asli PRD §9.1, alur UI, layout
  360dp @1,3 light/dark untuk katalog & detail).
- `flutter build apk --debug` → **OK Built**
- DoD grep: gradien 0; `Colors.*` di fitur Resep hanya `Colors.transparent`;
  `GEMINI_API_KEY` 0.
- Pratinjau render nyata (light & dark): sampul logo kelompok tampil, kartu &
  detail rapi, tanpa overflow. Judul `ScreenHeader` memakai font platform
  default (artefak tes saja; konsisten dengan tab lain).
- Perlu uji perangkat: gulir katalog panjang, keyboard saat pencarian,
  sheet catat + Urungkan, dan tampilan dark mode.
- Commit belum dijalankan (manual oleh pemilik).

## UX-19 — Mark AI Tanya Gizi menggantikan ikon generik (2026-11-23)

### Konteks & keputusan
- Header Tanya Gizi sebelumnya memakai `Icons.spa_rounded` (Material generik).
- Pemilik menyediakan dua PNG 1024×1024 transparan hasil AI Studio:
  `tanya_gizi_mono_white_1024.png` (simbol putih) dan
  `tanya_gizi_duotone_1024.png` (hijau `#1F6F54` + aksen oranye `#E9893B`).
- Dipilih **mono-white + runtime tint** ke `colors.primary` (BlendMode.srcIn):
  satu aset otomatis pas di light (hijau tua) & dark (mint), kontras ≥ 4,5:1,
  tetap terbaca di 24dp. Varian duotone dibundel untuk kebutuhan brand besar.

### Perubahan
- `TanyaAiMark` (`features/chat/presentation/widgets`): `Image.asset` mono +
  `color: colors.primary`, `BlendMode.srcIn`, `excludeFromSemantics`,
  `errorBuilder` fallback; ukuran default 24dp.
- `ChatHeader`: ikon spa diganti `TanyaAiMark(size: 24)` di lingkaran
  `primaryContainer` 36dp; label "Asisten {AppName}" tetap di induk.
- `pubspec.yaml`: daftarkan dua PNG mark di `assets/logo/`. Tanpa dependency
  baru (PNG, bukan SVG → tidak perlu `flutter_svg`).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **412/412 passed** (+2 `chat_header_test`: light & dark —
  aset dipakai, tint = token primary, ikon generik hilang, Semantics induk ada).
- `flutter build apk --debug` → **OK Built**
- Pratinjau render nyata light & dark: mark tampil, warna mengikuti tema,
  ukuran proporsional di header.
- Commit belum dijalankan (manual oleh pemilik).

## UX-20 — Foto resep asli & katalog photo-led (2026-11-23)

### Konteks & keputusan
- 24 foto asli 2816x1536 (~62 MB) di `assets/recipes/recipes_image/`
  **tidak dibundel** dan tidak masuk git. Nama sumber yang tidak konsisten
  (spasi, koma, garis bawah) dinormalisasi menjadi `<id-resep>.jpg`,
  memakai slug stabil dari `recipes.json`.
- `tool/optimize_recipe_images.py`: resize 1280px, JPEG q82 progressive,
  EXIF/GPS dibuang → **1,87 MB total** (24 berkas, 56–109 KB per berkas).
- **Dependency dev (bukan Flutter)**: Pillow 12.3.0 dipakai hanya oleh script
  pengolah aset. Alasan: `magick`/`ffmpeg`/`cwebp` tidak tersedia di mesin ini;
  Pillow satu-satunya jalan untuk resize + strip EXIF + progressive JPEG.
  Tidak masuk APK dan tidak mengubah `pubspec.lock`.
- `recipes.json` sengaja tidak diubah: skema PRD §9.1 tidak memiliki field
  `image`, jadi path diturunkan dari `recipe.id` di layer presentasi.
- `pubspec.yaml` mendaftarkan `assets/recipes/images/`; folder sumber foto
  masuk `.gitignore`. Kolase logo kelompok dipertahankan sebagai fallback.

### Perubahan
- `RecipeImage`: satu sumber kebenaran `assetFor(id)`, `cacheWidth`, fade-in,
  `excludeFromSemantics`, fallback kolase saat berkas tidak ada.
- Katalog: kartu unggulan "Ide hari ini" deterministik per tanggal
  (`RecipeCatalog.featured`, indeks UTC agar kebal zona waktu/DST), seksi
  rentang usia, kartu foto 16:9, chip diringkas "+N". Resep unggulan tidak
  diulang di daftar; unggulan disembunyikan saat mencari.
- Detail: foto **square hero** dengan kartu judul menumpuk 20 dp (teks tidak
  pernah di atas foto), meta di bawah hero, dan `IngredientChecklist`
  interaktif (centang + progres + "Atur ulang") untuk status lokal saja.
- Tema: `headlineSmall` dipetakan ke Plus Jakarta Sans; chip kelompok pakai
  `AppSurfaces.sunken` agar tetap terbaca di dark. Copy baru di `AppStrings`.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **418/418 passed** (diulang 3×; +6 tes: aset foto,
  determinisme unggulan, kontrak katalog, checklist & foto hero detail).
- `flutter build apk --debug` → **OK Built** (warning x86 di PowerShell bukan
  kegagalan build).
- DoD: gradien 0, `Colors.*` mentah 0, kunci Gemini hardcode 0.
- Pratinjau render nyata light & dark @1,3: foto terlihat jelas, judul tidak
  tertutup, checklist dan CTA terbaca, tanpa overflow.
- Commit belum dijalankan (manual oleh pemilik).

## UX-21 — Windows desktop gagal di langkah cmake install (2026-11-24)

### Konteks & penyebab
- `flutter run -d windows` gagal dengan `MSB3073` dari `INSTALL.vcxproj`.
- Penyebab aslinya: `windows/CMakeLists.txt` melakukan
  `install(DIRECTORY "${NATIVE_ASSETS_DIR}")` tanpa syarat, tetapi Flutter
  3.32.8 tidak membuat `build/native_assets/windows/` karena
  `NativeAssetsManifest.json` berisi `{"native-assets":{}}` (proyek tidak
  punya native asset). CMake menggagalkan install sebelum `flutter_assets`
  tersalin. Bukan masalah toolset MSVC dan bukan efek perubahan aset resep.

### Perubahan
- `windows/CMakeLists.txt`: install native assets dibungkus
  `if(EXISTS "${NATIVE_ASSETS_DIR}") ... endif()`, sehingga build tetap benar
  bila suatu hari ada native asset, tetapi tidak gagal bila tidak ada.
- Tidak ada dependency baru; tidak ada perubahan kode aplikasi.

### Verifikasi
- `flutter build windows --debug` → **OK**; `Debug/data/flutter_assets/`
  berisi 24 foto resep.
- `flutter build windows --release` → **OK**.
- Smoke test `runner\Release\cekgizi.exe` → proses hidup > 6 detik tanpa crash.
- `flutter analyze` bersih; `flutter test` **418/418**; `flutter build apk --debug`
  **OK** (warning x86 di PowerShell bukan kegagalan).
- Commit belum dijalankan (manual oleh pemilik).

## UX-22 — Kalender Riwayat: angka tertutup indikator (2026-11-25)

### Konteks & penyebab
- Tanggal bertanda status terlihat "tertutup": ikon centang `size: 9` ditaruh
  `bottom: 2` **di dalam** lingkaran 36 dp yang sama dengan angka, sehingga
  bertumpuk dengan digit pada text scale 1,3. Titik 4 dp juga terlalu dekat.
- `MonthCalendar` menyembunyikan status (`&& !isSelected`) saat tanggal
  dipilih, jadi informasi "target tercapai" justru hilang ketika pengguna
  membuka hari tersebut.
- Latar lingkaran memakai `Container` di dalam `InkWell`; ripple tidak
  konsisten terhadap teks. Diganti `Ink` agar latar + ripple berada di
  lapisan Material, **di bawah** angka.

### Perubahan
- `month_calendar.dart`:
  - Sel 48 → **56 dp**; lingkaran tetap 36 dp; status pindah ke **jalur
    sendiri** 12 dp di bawah lingkaran (pola sama dengan `WeekStrip`).
  - Status tetap tampil saat tanggal dipilih (titik/centang di luar
    lingkaran, kontras aman di light & dark).
  - Angka memakai `Ink` + `maxLines: 1` dan `softWrap: false`; teks tidak
    pernah tertimpa ripple.
  - Tanggal di luar jendela 30 hari sedikit lebih terbaca (alpha 0,55).
  - Legenda jadi `Wrap` per item sehingga "Target tercapai" tidak terpotong
    dua baris di 360 dp @1,3.
  - `Semantics` tanggal menyebut "Target tercapai" (via
    `AppStrings.makanHistoryDaySemantics(reached:)`).
- `makan_history_view.dart`: tinggi skeleton kalender mengikuti sel baru.
- Tes baru `test/features/calendar_layout_test.dart` (10 tes): geometri angka
  vs indikator tidak beririsan (light & dark), status tetap ada saat dipilih,
  label semantik, tinggi target ketuk ≥ 48 dp, tanggal masa depan nonaktif.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **428/428 passed** (418 + 10 tes kalender).
- `flutter build apk --debug` → **OK Built**.
- `flutter build windows --debug` → **OK Built**.
- DoD: gradien 0, `Colors.*` mentah 0, kunci Gemini hardcode 0.
- Pratinjau render nyata light & dark 360 dp @1,3: angka terpilih (24) tetap
  terbaca, centang/titik berada di bawah lingkaran, legenda satu baris.
- Tanpa dependency baru. Commit belum dijalankan (manual oleh pemilik).

## UX-23 — Memuat / gagal / kosong tidak lagi disamakan (2026-11-25)

### Konteks & penyebab
- `AccountScreen`, `MakanScreen`, dan `GrowthScreen` memakai
  `ref.watch(selectedChildProvider).value`. Nilainya `null` bukan hanya saat
  benar-benar tidak ada anak, tetapi juga saat daftar anak **masih dimuat**
  atau **gagal dimuat**. Akibatnya pengguna melihat kartu "Belum ada anak"
  (dan CTA tambah anak) pada keadaan yang seharusnya skeleton / `ErrorCard`.

### Perubahan
- `shared/widgets/child_gate.dart` (baru): satu gerbang profil anak untuk
  Makan & Tumbuh — `loading` → skeleton statis, `error` → `ErrorCard` dengan
  retry, `data` kosong → `EmptyState` + CTA, `data` berisi → `builder`.
  Retry memanggil `ref.invalidate(childrenListProvider)`.
- `makan_screen.dart` & `growth_screen.dart`: memakai `ChildGate`; hapus
  empty state lokal yang menyesatkan.
- `account_screen.dart`: bagian identitas anak memakai `childrenAsync.when`
  dengan skeleton kartu, `ErrorCard`, lalu data. Seksi pengingat/privasi/
  sumber rujukan tetap tampil di semua keadaan.
- `makan_history_view.dart`: `summary == null` tidak lagi memunculkan layar
  kosong tanpa penjelasan — kini `ErrorCard` + retry. Tanggal di luar jendela
  30 hari memakai pesan spesifik `_DayNote` (bukan duplikat catatan jendela).
- `AppStrings`: tambah `makanHistoryDayOutsideWindow` &
  `makanHistoryUnavailable`.
- Tes baru `test/features/child_gate_test.dart` (6 tes): error + retry,
  skeleton memuat, empty state asli, untuk Akun/Makan/Tumbuh.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **434/434 passed** (428 + 6 tes state anak).
- `flutter build apk --debug` → **OK Built**.
- `flutter build windows --debug` → **tidak bisa menimpa exe** karena proses
  `cekgizi.exe` masih berjalan di mesin (LNK1168, bukan error kode); build
  Windows terakhir yang berhasil tetap dari UX-22/UX-21. Tutup aplikasi
  desktop lalu jalankan ulang build bila ingin memperbarui exe.
- DoD: gradien 0, `Colors.*` mentah 0, kunci Gemini hardcode 0.
- Tanpa dependency baru. Commit belum dijalankan (manual oleh pemilik).

## UX-24 — Pilihan tema lokal & catatan akun anonim (2026-11-25)

### Konteks & keputusan
- `app.dart` sebelumnya memakai `ThemeMode.system` secara hardcode. Sesuai
  permintaan pemilik, **default diubah menjadi terang**; opsi Gelap/Sistem
  tetap tersedia agar pengguna bisa memilih sendiri.
- Seluruhnya lokal: tidak ada Supabase, OAuth, maupun dependency baru.
  Bila later dirasa tidak cocok, penghapusan fitur tidak mengubah data anak.

### Perubahan
- `LocalPrefs`: kunci `theme_mode` + getter/setter; nilai tak dikenal jatuh
  ke `light`. `clearAll()` (hapus akun) ikut mereset tema ke terang.
- `core/theme/theme_providers.dart` (baru): `themeModeProvider` memuat nilai
  dari `LocalPrefs` dan menyimpan perubahan; kegagalan tulis tidak mengubah
  tema aktif pada sesi berjalan.
- `app.dart`: `themeMode: ref.watch(themeModeProvider)`.
- `features/account/.../appearance_section.dart` (baru): kartu "Tampilan"
  dengan `SegmentedButton<ThemeMode>` Terang/Gelap/Sistem, ikon + teks,
  minimum 48 dp, `Semantics`.
- `account_privacy_card.dart`: footnote jujur bahwa akun masih anonim dan
  data server tidak bisa diakses lagi bila aplikasi dihapus/perangkat diganti.
- `AppStrings`: 6 string baru (tampilan + catatan anonim).
- Tes baru `test/features/appearance_test.dart` (7 tes): default terang,
  persistensi Gelap/Sistem/Terang, fallback nilai asing, layout 360dp @1,3
  light & dark, footnote privasi.
- `navigation_test.dart`: perbaikan brittle test — seksi Pengingat sekarang
  di-scroll dulu dan dicari sebagai turutan `ReminderSettingsSection`
  (`ListView` membuild anak secara lazy).

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **441/441 passed** (434 + 7 tes tema + perbaikan navigasi).
- `flutter build apk --debug` → **OK Built**.
- `flutter build windows --debug` → dilewati: proses `cekgizi.exe` masih
  berjalan (PID 20580) sehingga `.exe` terkunci (LNK1168). Tutup aplikasi
  desktop untuk memperbarui build Windows.
- DoD: gradien 0, `Colors.*` mentah 0, kunci Gemini hardcode 0.
- Tanpa dependency baru. Commit belum dijalankan (manual oleh pemilik).

## UX-25 — `main.dart` bisa dijalankan di desktop Linux (2026-12-02)

### Konteks & penyebab
- `flutter build linux --debug` gagal di CMake: `audioplayers_linux` memanggil
  `pkg_check_modules(... REQUIRED gstreamer-1.0 / gstreamer-app-1.0 /
  gstreamer-audio-1.0)`. Mesin ini tidak punya paket development GStreamer dan
  tidak punya sudo, sehingga tidak bisa di-install secara sistem.
- Setelah dependensi GStreamer dihilangkan, muncul error kedua: CMake
  `install` mencoba menyalin biner ke `/usr/local/cekgizi` (Permission denied).
  Ini cache `build/linux/.../CMakeCache.txt` lama dari konfigurasi yang gagal:
  `CMAKE_INSTALL_PREFIX` sudah terkunci `/usr/local`, sehingga blok
  `CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT` di `linux/CMakeLists.txt`
  tidak pernah jalan. Cukup hapus `build/linux/` lalu build ulang.
- Flutter 3.47 membawa dua perubahan yang membuat tes lama gagal:
  `Matrix4.translate/scale` deprecated, dan assertion baru saat `ListTile`
  berada di bawah `DecoratedBox` tanpa `Material` ancestor.

### Perubahan
- `pubspec.yaml`: `dependency_overrides.audioplayers_linux` diarahkan ke
  paket lokal `packages/audioplayers_linux_noop`.
- `packages/audioplayers_linux_noop/` (baru, BUKAN dependency baru): plugin
  Linux dengan registrasi kosong, tanpa GStreamer dan tanpa MethodChannel.
  Android/iOS/macOS/Windows/web tetap memakai implementasi audio asli dari
  pub.dev, jadi suara splash tidak berubah di platform tersebut.
- `opening_screen.dart`: `_playLogoSound` return lebih awal pada
  `TargetPlatform.linux` (sebelum `AudioPlayer()` disentuh) agar tidak ada
  `MissingPluginException` dari `xyz.luan/audioplayers.global/events`.
- `child_photo_crop_screen.dart`: `Matrix4.translationValues(...)` +
  `scaleByDouble(...)` menggantikan `translate`/`scale` yang deprecated.
- `consent_screen.dart` & `catat_makan_sheet.dart`: `CheckboxListTile`
  dibungkus `Material(type: MaterialType.transparency)` agar background/
  ripple tidak tertutup `DecoratedBox` (Flutter 3.47+).
- Tidak ada dependency baru; tidak ada data gizi/resep yang diubah.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **441/441 passed**.
- `flutter build linux --debug` → **OK**; `flutter build linux --release` → **OK**.
- `flutter run -d linux --debug` → **OK**: `lib/main.dart` berjalan, Supabase
  init selesai, tanpa `MissingPluginException` audio. Biner release
  `bundle/cekgizi` hidup > 8 dtk tanpa crash.
- DoD: gradien 0, `Colors.*` mentah 0, kunci Gemini hardcode 0 (Edge Function
  hanya membaca `Deno.env.get`).
- Commit belum dijalankan (manual oleh pemilik).

## UX-26 — Animasi patah-patah di Linux saat "Run without debugging" (2026-12-02)

### Konteks & diagnosa
- Gejala: sama-sama dijalankan lewat IDE "Run without debugging", Windows halus,
  Linux tersendat di semua tab dan saat mengetuk kartu (bukan hanya pindah tab).
- Mesin Linux sehat: NVIDIA RTX 2050, EGL/GLX langsung, Xorg + GNOME, 144 Hz.
  Bukan software rendering dan bukan refresh rate.
- Flutter 3.47 memakai Impeller `OpenGLESSDF` di Linux maupun Windows. A/B
  `--no-enable-impeller` (Skia) di Linux **lebih lambat**, jadi Impeller bukan
  penyebabnya.
- Timeline Perfetto, jendela 18 dtk yang sama:

  | Mode | Kerja Dart | Frame terlama | BUILD maks | LAYOUT maks |
  |---|---|---|---|---|
  | Debug (Impeller) | 7.304 ms | 649 ms | 479 ms | 172 ms |
  | Profile (Impeller) | 1.484 ms | 135 ms | 3 ms | 103 ms* |
  | Profile (Skia) | 1.606 ms | 125 ms | — | — |

  \* Dua spike layout ~100 ms hanya saat font PlusJakartaSans dimuat pertama
  kali, tidak berulang saat pindah tab.
- Akar masalah: VS Code / Android Studio menjalankan `flutter run` **tanpa**
  `--release`, jadi tetap mode **debug (JIT + track-widget-creation)**. Source
  ekstensi Dart-Code menunjukkan `noDebug` tidak menambah flag mode build.
  Windows terasa halus karena build mode/lingkungannya berbeda, bukan karena
  kode aplikasi.

### Perubahan
- `.vscode/launch.json` (baru): tiga konfigurasi — Debug, **Run (Release)**,
  dan Profile. `templateFor: "lib/main.dart"` + `noDebug: true` membuat
  "Run Without Debugging" otomatis memakai `flutterMode: release`.
- `.idea/runConfigurations/main_dart_release.xml` (baru): konfigurasi
  "main.dart (Release)" dengan `additionalArgs: --release` untuk Android
  Studio. Konfigurasi `main.dart` lama tidak diubah, sehingga Debug tetap ada.
- **Tidak ada perubahan kode Dart, tidak ada dependency baru, tidak ada
  perubahan renderer/engine.** Aplikasi tidak berubah perilakunya.

### Verifikasi
- `flutter analyze` → **No issues found!**
- `flutter test` → **441/441 passed**.
- `flutter run -d linux --release` → **OK**; `flutter build linux --release`
  → **OK**.
- Timeline profile menunjukkan BUILD turun dari ~479 ms ke ~3 ms dan total
  kerja Dart turun ~5× dibanding debug — ini yang dirasakan sebagai animasi
  halus.
- Commit belum dijalankan (manual oleh pemilik).

## Fix kompatibilitas Matrix4 di crop foto (2026-12-11)

### Masalah
- `child_photo_crop_screen.dart` memakai `Matrix4.scaleByDouble` (dari UX-25
  di mesin Flutter 3.47). Di Flutter 3.32.8 (mesin Windows ini, vector_math
  2.1.4) method itu belum ada → 1 error analyze dan 16 file test gagal
  dikompilasi (`loading ... [E]`), meski logikanya tidak salah.

### Perubahan
- `_zoom` sekarang memakai
  `Matrix4.translationValues(...)..multiply(Matrix4.diagonal3Values(next, next, 1))`
  — tersedia dan tidak deprecated di vector_math 2.1.x maupun 2.2.x, jadi
  aman di Flutter 3.32.8 dan 3.47+.

### Verifikasi (2026-12-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **441/441 passed**.
- DoD §10.1: gradien 0; `Colors.*` (selain `transparent`) di
  `lib/features`+`lib/shared` 0; tidak ada kunci Gemini hardcoded
  (Edge Function hanya `Deno.env.get`).
- Commit belum dijalankan (manual oleh pemilik).

## Batch 9 — Privasi & Akun: tautkan akun, ekspor data, hapus akun (2026-12-11)

### Ruang lingkup
Sisa Batch 9 (PRD §10): menautkan akun anonim ke email OTP / Google tanpa
memindahkan data, ekspor data pengguna ke JSON/CSV, dan memastikan hapus akun
tetap terintegrasi. Tidak ada perubahan skema Supabase, RLS, z-score, atau
aturan gizi.

### Setup manual pemilik (sudah selesai 2026-12-11)
- Provider **Google** dan **Email** aktif di Supabase Auth.
- Client ID Android & Web + Client Secret terpasang di Supabase.
- Redirect URI Google Cloud Console dikonfigurasi.
- Redirect URL aplikasi: `com.example.cekgizi://login-callback`
  (`AppConfig.authRedirectUrl`, bisa dioverride `--dart-define`).

### Dependency baru (alasan, PRD constraint #5)
- **`share_plus ^11.1.0`** — membuka share sheet Android/iOS untuk berkas
  ekspor. Versi 11 dipilih (bukan 12.x) karena 12.x menuntut AGP ≥ 8.12.1,
  sedangkan proyek memakai AGP 8.7.3. Tidak ada data yang diunggah.

### Perubahan
1. **Auth layer**: `AuthRepository` diperluas (status anonim/email/Google,
   aliran `authChanges`, tautkan email + konfirmasi OTP `emailChange`,
   tautkan/masuk Google, OTP masuk untuk perangkat baru, keluar).
   `AuthRepositoryImpl` memetakan galat SDK ke `AuthFailureKind` (tanpa
   pesan mentah). Deep link Android `com.example.cekgizi://login-callback`
   ditambahkan di `AndroidManifest.xml`.
2. **UI Akun**: `AccountLinkSection` (status "Akun sementara"/"Akun tertaut",
   tombol Tautkan email, Tautkan Google, Masuk, Keluar dengan konfirmasi) +
   `LinkAccountSheet` dua langkah (email → kode OTP, bisa beralih mode
   tautkan/masuk, kirim ulang). Setelah ganti akun, provider milik pengguna
   (anak, catatan makan, riwayat, chat, kuota) diinvalidasi.
3. **Ekspor data**: entity `ExportDocument`/`ExportSnapshot`,
   `ExportSerializer` (JSON satu berkas; CSV satu berkas per tabel RFC 4180),
   `DataExportRepository` + `DataExportRepositoryImpl` (baca tabel milik
   user via RLS: children, growth_measurements, food_logs, chat_messages,
   user_consents, ai_usage; tulis ke folder sementara; share; hapus berkas
   sementara), use case `ExportUserData`, provider, dan `AccountExportSheet`
   (pilih JSON/CSV, progress, error, sukses). Baris "Ekspor data" ada di
   kartu Privasi & data.
4. **Hapus Akun**: alur Edge Function `delete-account` + dialog konfirmasi
   yang sudah ada dipakai ulang; catatan anonim hanya tampil sebelum akun
   ditautkan.

### Verifikasi (2026-12-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **455/455 passed** (14 test baru untuk Batch 9:
  serializer JSON/CSV, alur sheet ekspor sukses/CSV/gagal, alur tautkan
  email/OTP salah/gagal kirim/mode masuk/Google).
- `flutter build apk --debug` → **OK Built** (warning x86 PowerShell bukan
  kegagalan).
- DoD §10.1: gradien 0; `Colors.*` (selain `transparent`) di
  `lib/features`+`lib/shared` 0; tidak ada kunci Gemini hardcoded.

### Belum terverifikasi (butuh perangkat)
- Email OTP nyata (template email harus memuat token; tautan juga didukung),
  putaran Google OAuth (deep link kembali ke app), dan share sheet Android.
- Edge Function `delete-account` + migrasi `delete_account` harus ter-deploy
  sebelum tombol hapus akun dipakai di perangkat.
- Commit belum dijalankan (manual oleh pemilik).

## UX-27 — Auth Gate full-screen sebelum Beranda (2026-12-11)

### Keputusan
- Urutan baru: Splash → Onboarding → Consent → **Auth Gate** → Beranda.
  Consent tetap sebelum email/Google diproses. Sesi anonim tetap dibuat di
  latar untuk RLS/offline; gate boleh dilewati lewat “Lanjutkan sebagai tamu”
  dan penanda lokal `auth_gate_dismissed` membuat tamu berikutnya langsung ke
  Beranda. Pengguna tertaut selalu melewati gate.
- Metode passwordless: OTP email + Google. Tidak ada layar kata sandi/reset
  palsu; bantuan memakai layar “Tidak bisa masuk?”. **Daftar menautkan** ke
  `uid` anonim (data tidak pindah); **Masuk** memakai akun yang sudah tertaut.
- Logo Google memakai aset pemilik `assets/images/google_logo.png`
  (transparan, didaftarkan di `pubspec.yaml`, decode dibatasi `cacheWidth`).

### Perubahan
1. **Routing**: route `/auth/welcome|login|register|otp|recovery`, guard
   berurutan onboarding → consent → gate, dan `refreshListenable` dari
   `authChangesProvider` + `accountLinkProvider` agar OTP/Google yang kembali
   dari browser langsung membuka Beranda. Cabang onboarding/consent ke Beranda
   hanya aktif setelah keduanya selesai.
2. **Provider**: `AccountLinkState` kini membawa tujuan eksplisit
   (`sendCodeForPurpose`/`continueWithGoogleFor`/`beginPurpose`), status tamu,
   `continueAsGuest()` (buat sesi anonim + setel flag lokal, tetap boleh lanjut
   saat offline), dan `signOut()` yang membuka gate lagi (tidak lagi membuat
   sesi anonim prematur). Penautan selalu memastikan sesi anonim ada dulu.
3. **UI**: `AuthScaffold` (top bar merek, hero solid ber-ring, konten scroll,
   footer tetap), `AuthEmailField`, `OtpCodeField` enam kotak (paste,
   backspace, fokus berurutan), `AuthFeedback`, dan `GoogleLogo`. Welcome
   menaruh aksi email/Google sebelum kartu manfaat agar terlihat tanpa scroll;
   kartu manfaat, catatan privasi, warp pengalih Masuk/Daftar, kartu email
   tujuan, timer kirim ulang OTP 30 dtk, dan opsi bantuan pemulihan membuat
   alur tidak polos. Semua copy di `AppStrings`; tanpa gradien/warna mentah.
4. **Tab Akun**: kartu Keamanan akun kini membuka layar Daftar/Masuk
   full-screen (`LinkAccountSheet` dihapus) dan memakai logo Google yang sama;
   ekspor dan hapus akun tidak berubah.
5. **Dok**: PRD §5.6/§6.1 dan `docs/ui-guidelines.md` (v3.7) diselaraskan
   dengan alur gate ini.

### Verifikasi (2026-12-11)
- `flutter analyze` → **No issues found!**
- `flutter test` → **470/470 passed** (11 test alur auth gate: tampil setelah
  consent, tamu + persistensi, tertaut melewati gate, daftar OTP, masuk OTP,
  email/kode salah, Google penautan, bantuan, pintu tab Akun; 10 test layout
  360dp @1,3 light/dark untuk kelima layar auth).
- `flutter build apk --debug` → **OK Built**.
- DoD §10.1: gradien 0; `Colors.*` (selain `transparent`) di
  `lib/features`+`lib/shared` 0; tidak ada kunci Gemini hardcoded.
- Commit belum dijalankan (manual oleh pemilik).

### Belum terverifikasi (butuh perangkat)
- Template email Supabase benar-benar memuat token OTP untuk alur masuk dan
  penautan email; tautan email juga harus kembali ke aplikasi.
- Putaran Google: penautan dari sesi anonim dan masuk ke akun lama (perilaku
  `signInWithOAuth` saat sesi anonim masih ada perlu dibuktikan di perangkat).
- Rasa animasi, keyboard pada layar OTP, dan tampilan dark di perangkat nyata.

## Batch 10A — Test Edge Function Deno dengan Gemini di-mock (2026-12-11)

### Ruang lingkup
Menutup PRD §9.2 baris Edge Function: validasi skema, kuota, red flag, dan
pemetaan galat untuk `analyze-meal` + `ask-nutrition`, tanpa memanggil Gemini
nyata dan tanpa mengubah perilaku/status/kode respons yang ter-deploy.

### Perubahan
1. **Refactor terukur (satu berkas tetap per fungsi, deploy Dashboard aman)**:
   handler produksi dipindah ke factory `createAskNutritionHandler(deps)` /
   `createAnalyzeMealHandler(deps)` dengan deps `authenticate`,
   `consumeQuota`, dan `generate`. Implementasi default
   (`createDefaultAskDeps`/`createDefaultAnalyzeMealDeps`) memuat logika
   Supabase/Gemini yang sama (model, timeout 45 dtk, outcome log metadata).
   Server hanya berjalan bila `CEKGIZI_SKIP_SERVE != "1"`; variabel itu tidak
   disetel di produksi.
2. **Test baru** `supabase/functions/ask-nutrition/index_test.ts` (14 test) dan
   `supabase/functions/analyze-meal/index_test.ts` (12 test): 401 tanpa/tidak
   valid Bearer, 400 metode/input tidak valid sebelum kuota/Gemini, 413 gambar
   besar, red flag emergency/refer tanpa memakai kuota, prioritas emergency,
   kuota 429/502 sebelum Gemini, privasi konteks (nama/tanggal lahir dari
   konteks tidak diteruskan; hanya usia + jenis kelamin), sukses tervalidasi,
   timeout 504, unavailable 502, dan output Gemini di luar skema ditolak 502.
3. **CI**: `.github/workflows/ci.yml` menambah `denoland/setup-deno@v2` dan
   `deno test --allow-read --allow-env --allow-net` untuk kedua test file
   setelah `flutter test`.
4. Tidak ada dependency Flutter baru. Deno lokal dijalankan lewat
   `npx deno` (mesin Windows ini tidak punya biner `deno` di PATH).

### Verifikasi (2026-12-11)
- `deno check` kedua `index.ts` → bersih.
- `deno test ...` → **26 passed, 0 failed** (14 ask-nutrition + 12 analyze-meal).
- `flutter analyze` → **No issues found!**; `flutter test` → **470/470 passed**
  (tidak ada kode Dart yang berubah di batch ini selain dokumentasi).
- DoD §10.1 tetap bersih.
- **Deploy ulang manual tetap diperlukan**: kedua fungsi berubah struktur
  internal (factory) meski perilaku sama — tempel ulang `index.ts` terbaru
  lewat Dashboard (Verify JWT ON) sebelum mengandalkan hasil di perangkat.
- Commit belum dijalankan (manual oleh pemilik).

## Fix consent/session & timeout backend (2026-12-12)

### Gejala perangkat
- Fresh install → consent selalu “Persetujuan belum tersimpan. Periksa koneksi
  internet…” padahal internet sehat; setelah masuk, halaman berbasis Supabase
  loading terus (Resep lokal normal).
- Tautkan email → “Tidak ada koneksi…”; tautkan Google → “Gagal memproses
  akun…”; Login Google di Chrome → `Error 400: redirect_uri_mismatch`.

### Akar masalah (kode)
1. Bootstrap berjalan di latar tanpa penunggu; consent bisa ditekan sebelum
   inisialisasi SDK/sesi anonim selesai. Waktu timeout membuang hasil dan
   tidak pernah dicoba lagi pada peluncuran itu. Consent lalu `upsert` dengan
   `auth.uid()` null dan semua galat diterjemahkan jadi pesan internet.
2. Repository data tidak memasang timeout HTTP; request yang menggantung
   membuat halaman loading selamanya.
3. Mapper auth belum mengenal sesi hilang/kedaluwarsa, dan `linkIdentity`
   memakai access token mentah tanpa penyegaran.

### Perubahan
1. `core/supabase/backend_ready.dart`: kesiapan single-flight (inisialisasi +
   sesi anonim) yang bisa ditunggu ulang; kegagalan tidak di-cache.
   `bootstrapBackend`/`ensureAnonymousSession` mendelegasikan ke sana.
2. `core/supabase/timeout_http_client.dart`: semua request Supabase kini
   berbatas 15 detik (`http` dinyatakan sebagai dependency langsung, alasan
   di `pubspec.yaml`), sehingga loading berakhir sebagai error + Coba lagi.
3. Consent dan CRUD anak menunggu `requireBackendReady()`; consent memetakan
   `UnauthenticatedFailure` (dan kode Postgres 42501/23502) ke copy sesi baru
   `consentSessionError`, bukan pesan internet.
4. Auth: `sessionExpired` untuk sesi hilang/`invalid_jwt`; `_ensureUsableSession`
   membuat sesi bila kosong dan menyegarkan token yang hampir habis sebelum
   tautkan email (dengan `emailRedirectTo` aplikasi) / konfirmasi OTP / tautkan
   Google. Log debug hanya tipe/kode/status, tanpa isi pesan.
5. Test baru `timeout_http_client_test.dart` (2 test: teruskan respons, timeout).

### Yang TIDAK bisa diperbaiki kode — konfigurasi Google (manual pemilik)
`redirect_uri_mismatch` berarti URI redirect yang dikirim Supabase ke Google
tidak ada di daftar Web client. Perbaiki di **Google Cloud Console →
Credentials → Web application client** (client yang ID/secret-nya dipasang di
Supabase → Authentication → Providers → Google):
- Authorized redirect URI wajib berisi persis:
  `https://hvjqjjqgwpmpqnchnxts.supabase.co/auth/v1/callback`
- Supabase memakai **Web** Client ID/Secret (bukan Android client) di kolom
  Google; simpan lalu tunggu propagasi beberapa menit.
- Android client (opsional untuk flow ini): package `com.example.cekgizi` +
  SHA-1 signing yang dipakai build (debug keystore untuk `flutter run` debug;
  tambahkan SHA-1 keystore rilis juga bila nanti dibuat).
- Redirect URLs Supabase tetap berisi `com.example.cekgizi://login-callback`.

### Verifikasi (2026-12-12)
- `flutter analyze` → **No issues found!**
- `flutter test` → **472/472 passed** (470 lama + 2 timeout client).
- `flutter build apk --debug` → **OK Built**.
- Google OAuth di perangkat **belum bisa lulus** sampai langkah konfigurasi
  Google/Supabase di atas dilakukan; setelah itu ulangi uji Login Google dan
  Tautkan Google.
- Commit belum dijalankan (manual oleh pemilik).

## Fix IZIN INTERNET Android — akar “network error” di non-debug (2026-12-12)

### Temuan utama
Gejala: Run without debugging / build non-debug → semua halaman berbasis
Supabase menampilkan “UPS, terjadi kesalahan … periksa koneksi internet”,
kecuali Resep (aset lokal). Tautkan email/Google juga gagal seolah tanpa
internet, padahal jaringan sehat.

Akar masalahnya bukan kode Dart dan bukan jaringan, melainkan
`android/app/src/main/AndroidManifest.xml` **tidak memiliki izin `INTERNET`**.
Manifest `src/debug` dan `src/profile` memilikinya (Flutter tool menyuntikkan
untuk hot reload/debugger), sehingga gejala hanya muncul di build non-debug.
Tanpa izin ini, Android memblokir semua request Supabase/Gemini pada level OS.

### Perubahan
1. `AndroidManifest.xml` (main): tambah
   `android.permission.INTERNET` + `android.permission.ACCESS_NETWORK_STATE`.
2. `test/core/android_manifest_test.dart` (baru): regresi — manifest main
   wajib memuat kedua izin, supaya tidak hilang lagi saat refactor native.
3. `opening_screen.dart`: `errorBuilder` Lottie kini memanggil `_finishAnyway()`
   pada frame berikutnya. Aset rusak/missing tidak boleh mengunci splash; timer
   pengaman 6 detik tetap dipertahankan.
   Catatan: gejala “stuck sebelum logo” saat `flutter run` paling sering terjadi
   karena APK masih dalam proses install (notifikasi “Installing …app-debug.apk”)
   dan app dibuka sebelum instalasi selesai. Biarkan instalasi selesai dulu,
   atau pasang manual `flutter build apk --debug` + `adb install -r ...`.

### Verifikasi (2026-12-12)
- Merged manifest **debug** dan **release** mengandung `INTERNET` dan
  `ACCESS_NETWORK_STATE` (dicek di
  `build/app/intermediates/merged_manifests/{debug,release}/.../AndroidManifest.xml`).
- `flutter build apk --debug` → **OK Built**;
  `flutter build apk --release` → **OK Built** (64,3 MB).
- `flutter analyze` → **No issues found!**
- `flutter test` → **473/473 passed** (472 + test regresi manifest; test splash
  tetap hijau).
- Google OAuth: setelah izin INTERNET ada, langkah `redirect_uri_mismatch`
  (Web client callback URI di Google Console) tetap wajib diselesaikan pemilik.
- Commit belum dijalankan (manual oleh pemilik).

## Fix alur masuk email/Google — sesi tamu tidak dibawa masuk (2026-12-12)

### Konfirmasi pemilik
Penyebab `redirect_uri_mismatch` ditemukan: Client ID sempat salah dimasukkan
ke kolom Client Secret di Supabase. Client Secret yang benar (diawali
`GOCSPX-`) sudah dipasang, dan Google Console hanya memuat callback Supabase
yang valid.

### Perubahan kode
1. `AuthRepositoryImpl.sendEmailSignInOtp`: keluar dari sesi anonim/akun lama
   lebih dulu (`SignOutScope.local`, data server tidak dihapus), lalu
   `signInWithOtp(email, emailRedirectTo: AppConfig.authRedirectUrl,
   shouldCreateUser: false)` — hanya akun yang sudah terdaftar yang boleh
   masuk, dan tautan email kembali ke aplikasi.
2. `AuthRepositoryImpl.signInWithGoogle`: sama, keluar dari sesi lama sebelum
   membuka browser OAuth. Tautkan Google (tab Akun) tetap mempertahankan UID
   anonim.
3. `mapAuthExceptionToFailure` diekstrak jadi fungsi murni agar bisa ditest:
   `rate_limit`/`over_email_send` → rateLimited; `user_not_found`/
   `invalid_credentials` → emailNotFound (copy: daftar dulu);
   `email_not_confirmed` → emailNotConfirmed; `email_exists` → emailTaken;
   `signup_disabled`/`email_provider_disabled`/`otp_disabled` →
   providerUnavailable; `redirect_uri_mismatch`/`invalid_client` →
   redirectMisconfigured; `session_not_found`/`invalid_jwt` → sessionExpired;
   retryable fetch → network; sisanya unknown. Semua copy ramah di
   `AppStrings`; log debug hanya tipe/kode/status.
4. `AccountLinkNotifier`: flag tamu dihapus setelah verifikasi masuk email
   berhasil dan saat keluar akun; data user diinvalidasi seperti sebelumnya.
5. Test baru `auth_failure_mapper_test.dart` (8 test), fake auth menyerupai
   sign-out sebelum OTP/OAuth, dan test alur menyatakan `signOutCalls > 0`.

### Verifikasi (2026-12-12)
- `flutter analyze` → **No issues found!**
- `flutter test` → **482/482 passed** (8 test mapper, test alur OTP with
  sign-out, dan test Google sign-in dengan sign-out).
- Build ulang wajib: `flutter clean`, `flutter pub get`, lalu
  `flutter build apk --debug` / pasang manual dengan `adb install -r`.

### Catatan konfigurasi server yang masih menentukan keberhasilan
- Supabase Auth → Email → **Secure email change = ON** agar OTP penautan
  benar-benar dipakai.
- Template Magic Link dan Confirm email change harus memuat `{{ .Token }}`
  bila UI enam kotak OTP dipakai; `{{ .ConfirmationURL }}` juga disertakan.
- SMTP kustom disarankan agar batas email bawaan Supabase tidak memicu
  rate limit saat uji berulang.
- Commit belum dijalankan (manual oleh pemilik).

## Fix final autentikasi — bukti server, bukan dugaan (2026-12-13)

### Diagnosis (dipanggil langsung ke project `hvjqjjqgwpmpqnchnxts`)
| Uji | Jawaban nyata |
|---|---|
| `GET /auth/v1/settings` | `email: true`, `google: true`, `anonymous_users: true`, `disable_signup: false`, `mailer_autoconfirm: false` |
| `POST /auth/v1/otp` + `create_user:false` | **422** `{"code":"otp_disabled","message":"Signups not allowed for otp"}` |
| `POST /auth/v1/otp` + `create_user:true` | **500** `{"code":"unexpected_failure","message":"Error sending confirmation email"}` |
| `PUT /auth/v1/user` (sesi anonim + email) | **500** |
| `GET /auth/v1/authorize?provider=google` | 302 ke Google dengan `client_id=892087539412-mlv293jve5iq3vqnljbj7n7udn7n31fl` dan `redirect_uri=https://hvjqjjqgwpmpqnchnxts.supabase.co/auth/v1/callback` |
| URL Google di atas dibuka | **Error 400: redirect_uri_mismatch** |

Kesimpulan: tiga keluhan punya tiga sebab berbeda — (a) copy error salah arti,
(b) OAuth client Google belum memuat callback Supabase, (c) SMTP/template email
server gagal **dan** kode menerjemahkan 5xx sebagai “tidak ada koneksi”.

### Koreksi keputusan sebelumnya
Sign-out sesi tamu sebelum OTP/Google (entri 2026-12-12) **dicabut**. Endpoint
`/otp` dan `/verify` tidak memakai sesi aktif (SDK tidak mengirim Authorization),
jadi sign-out tidak diperlukan; justru membuat UID dan data tamu hilang bila
pengiriman kode gagal. Sesi tamu kini dipertahankan sampai verifikasi berhasil.

### Perubahan kode
1. `AuthRepositoryImpl`:
   - `sendEmailSignInOtp` & `signInWithGoogle` tidak lagi sign-out lebih dulu;
     `shouldCreateUser: false` + `emailRedirectTo` tetap.
   - `mapAuthExceptionToFailure(error, {operation})`: konteks operasi baru
     (`AuthOperation`). `otp_disabled` → `emailNotFound` hanya pada operasi
     Masuk-OTP (selain itu `providerUnavailable`).
   - Semua 5xx (`AuthRetryableFetchException` **dengan** status) tidak lagi
     dianggap jaringan: pesan berisi `sending`/`email` → `emailSendFailed`,
     lainnya → `serverUnavailable`. Retryable **tanpa** status tetap `network`.
   - `manual_linking_disabled` → `linkingDisabled`; fallback
     `statusCode == null → network` dihapus.
   - `linkEmail` mengembalikan `bool` (email langsung diterapkan tanpa OTP,
     untuk server dengan Secure email change mati) + refresh sesi best-effort
     agar klaim `is_anonymous` ikut segar.
   - `confirmEmailChangeOtp` mencoba tipe `emailChange` → `signup` → `email`
     dengan token yang sama, sehingga alur tidak bergantung template server.
   - Log debug hanya `op/type/code/status`.
2. `AccountLinkNotifier`: login langsung (tanpa OTP) menutup alur tanpa layar
   kode; data milik pengguna diinvalidasi **setiap UID berubah** (menutup celah
   login Google kembali dari browser dengan UID berbeda).
3. UI: copy baru `authErrorEmailSendFailed`, `authErrorServerUnavailable`,
   `authErrorLinkingDisabled`, revisi `authErrorEmailNotFound`; tombol
   “Daftar dengan email ini” muncul saat email belum terdaftar; helper
   `accountLinkSuccessText` dipakai bersama layar Masuk dan OTP.
4. Test: mapper diperluas (otp_disabled kontekstual, 5xx email/server,
   manual linking), fake auth tidak lagi sign-out, dan test alur baru untuk
   email belum terdaftar, kegagalan kirim email, serta penautan tanpa OTP.

### Verifikasi (2026-12-13)
- `flutter analyze` → **No issues found!**
- `flutter test` → **488/488 passed**.
- `flutter build apk --debug` → **OK Built**.

### Wajib dilakukan pemilik (di luar kode)
1. **Email (blocker):** 500 `Error sending confirmation email` berasal dari
   server. Cek **Supabase → Logs → Auth**, lalu pasang **Custom SMTP**
   (Gmail App Password untuk uji cepat, atau Resend/Brevo). Pastikan template
   Magic Link / Confirm sign up / Change email memuat `{{ .Token }}` **dan**
   `{{ .ConfirmationURL }}`. Uji ulang: `POST /auth/v1/otp` harus **200**, bukan
   500.
2. **Google:** buka OAuth client **Web application** yang ID-nya
   `892087539412-mlv293jve5iq3vqnljbj7n7udn7n31fl`, tambahkan Authorized
   redirect URI persis
   `https://hvjqjjqgwpmpqnchnxts.supabase.co/auth/v1/callback` (tanpa spasi/
   trailing slash), tunggu ±5 menit, lalu ulangi. Bila client itu bukan tipe
   Web, buat client Web baru dan perbarui Client ID + Secret di Supabase.
3. **Manual linking = ON** di Authentication → Providers (wajib untuk
   screen.
- Commit belum dijalankan (manual oleh pemilik).

## Guest-only MVP - tanpa menu login (2026-12-14)

### Keputusan pemilik
Setelah uji perangkat: penautan email sudah bisa, tetapi kartu Akun baru
berubah menjadi "Akun tertaut" setelah aplikasi di-restart; OTP Masuk masih
gagal karena server belum bisa mengirim email; Google masih diblokir oleh
`redirect_uri_mismatch`. Pemilik memutuskan **menu login dihapus total** dan
aplikasi dipakai penuh tanpa akun. PRD dan panduan visual ikut diperbarui agar
tetap menjadi sumber kebenaran tunggal.

### Perubahan
1. **Routing**: `/auth/welcome|login|register|otp|recovery` dihapus. Alur baru
   Splash - Onboarding - Consent - Beranda. `auth_gate_dismissed` dihapus dari
   `LocalPrefs`; consent naik ke **v3** dengan pengungkapan bahwa data ikut
   hilang bila aplikasi dihapus dan tidak ada pemulihan lintas perangkat.
2. **Fitur auth dihapus**: semua layar/widget/provider auth, domain & repository
   auth, use case, mapper error, dan aset `google_logo.png`. Bootstrap sesi
   anonim dipindah ke `core/supabase/supabase_bootstrap.dart` dan tetap dipakai
   `main.dart` + chat repository untuk RLS dan kuota AI di server.
3. **UI Akun**: `AccountLinkSection` diganti `DeviceDataSection` - status
   "Tanpa akun", peringatan data hilang, tombol utama **Cadangkan data** yang
   membuka sheet ekspor JSON/CSV yang sudah ada, dan tombol **Hapus data**.
   Copi privasi dan hapus akun diselaraskan (hapus akun -> hapus data).
4. **Beranda**: strip "Data tersimpan di perangkat ini" dengan aksi Cadangkan,
   plus tips sekali jalan `home-backup-tip` setelah anak pertama (bisa ditutup;
   flag `backup_tip_seen`). Semua punya Semantics dan target 48dp.
5. **Sesi setelah hapus data**: `resetBackendReady()` ditambahkan di
   `backend_ready.dart` dan dipanggil setelah hapus data, supaya query
   berikutnya membuat sesi anonim baru. Alur kembali ke `/opening` (mulai
   pertama) karena consent ikut dihapus.
6. **Dok**: PRD constraint 13, §4, §5.6, §6.1, §6.8, §8.3, Batch 9 dan Batch 10;
   `docs/ui-guidelines.md` v3.8; test auth lama diganti `guest_only_flow_test.dart`.

### Verifikasi (2026-12-14)
- `flutter analyze` -> **No issues found!**
- `flutter test` -> **453/453 passed** (3 test guest-only baru; test kartu Akun
  diperbarui; 4 file test auth lama dihapus).
- `flutter build apk --debug` dan `--release` -> **OK Built**.
- DoD §10.1: gradien 0; `Colors.*` (selain transparent) di
  `lib/features` + `lib/shared` 0; kunci Gemini hardcoded 0.
- Tidak ada lagi ketergantungan pada SMTP Supabase, template OTP, OAuth
  Google, atau deep link login untuk memakai aplikasi.
- Commit belum dijalankan (manual oleh pemilik).

## Audit PRD & status demo/portofolio (2026-12-14)

### Kesimpulan
Audit menyeluruh PRD v2 terhadap kode menunjukkan **hampir semua batch sudah
terimplementasi dan aman secara teknik** (RLS dua pengguna lulus, tidak ada
kunci di repo/log, tanpa gradien/`Colors.*` mentah, red flag & kuota di server,
EXIF/GPS foto dibuang, foto profil dikecualikan backup). Namun aplikasi **belum
100% siap rilis publik**: ada keterbatasan konten dan operasional yang sengaja
diterima pemilik untuk kebutuhan demo/portofolio.

### Keterbatasan yang diterima (tidak di-semunyikan)
1. `assets/data/foods_id.json` belum ada; pencarian pangan bernama tidak
   diimplementasi. Jalur "ketuk kelompok pangan" dipakai penuh dan berfungsi
   offline. Aku dilarang mengarang data pangan.
2. `nutrition_rules.json` dan `recipes.json` masih `reviewed_by: null`;
   UI menampilkan penanda "belum ditinjau ahli gizi" sesuai PRD �9.1.
3. Cloud Billing Gemini belum aktif (keputusan pemilik) ? uji terbatas pada
   foto non-sensitif oleh tim.
4. APK rilis masih debug-signed; keystore rilis menyusul sebelum distribusi.
5. Evaluasi �9.3 (60 foto, SUS 5-8 orang tua, p50/p95, 30+20 prompt) dan
   verifikasi perangkat tertentu belum selesai.

### Penutupan yang bisa dari kode
- `ExportSerializer` kini memakai `AppConfig.appName`, bukan literal.
- `.github/workflows/keep-alive.yml` (cron 3 hari, panggil `health`).
- `.github/workflows/backup.yml` (cron mingguan, dump ke storage privat;
  skip dengan peringatan bila secret belum lengkap).
- `docs/deployment-checklist.md`: langkah deploy empat Edge Function, secrets,
  migrasi, uji RLS, dan daftar gerbang rilis.
- Commit belum dijalankan (manual oleh pemilik).

## Jalur A + B - operasional & polish UI/UX (2026-12-14)

### Jalur A (operasional)
- `ExportSerializer` kini memakai `AppConfig.appName` untuk field `app` dan
  nama berkas, bukan literal `CekGizi`.
- `.github/workflows/keep-alive.yml` baru: cron tiap 3 hari memanggil Edge
  Function `health` (Verify JWT OFF).
- `.github/workflows/backup.yml` baru: cron mingguan `supabase db dump` ke
  storage privat; skip dengan peringatan bila secret belum lengkap.
- `docs/deployment-checklist.md` baru: deploy empat Edge Function, secrets,
  migrasi, uji RLS ulang, dan daftar gerbang rilis yang masih terbuka.

### Jalur B (UI/UX presentation-only, tanpa dependency baru)
- `SheetDragHandle` diekstrak ke `shared/widgets/` menggantikan lima kelas
  `_DragHandle` duplikat di sheet Makan.
- `PressScale` baru: umpan balik tekan 0.98 dengan `AppMotion.fast`, memakai
  `Listener` agar tidak merebut gesture tombol. Dipakai di CTA hero Piring,
  tombol Cadangkan di strip Beranda, dan tombol Cadangkan data di Akun.
- `ScreenHeader`: eyebrow jadi huruf besar beraksen titik; `SectionHeading`:
  bilah aksen 3x18 sebelum judul. Keduanya memakai token, bukan warna mentah.
- `GrowthStatusCard`: judul status berganti lewat `AnimatedSwitcher` dengan
  `AppMotion.normal` dan hormati reduce-motion.
- Test baru `test/features/ui_polish_test.dart` (4 test) untuk handle, tombol,
  header, dan section heading.

### Verifikasi (2026-12-14)
- `flutter analyze` -> **No issues found!**
- `flutter test` -> **457/457 passed**.
- `flutter build apk --debug` dan `--release` -> **OK Built**.
- DoD �10.1 tetap hijau: gradien 0, `Colors.*` mentah 0, kunci Gemini 0.
- Commit belum dijalankan (manual oleh pemilik).


## Editorial Hangat v4 - C1 fondasi, C2 Beranda, C3 Makan (2026-12-14)

- Screenshot referensi dipindah dari bundel aplikasi ke `docs/design/`. Foto cutout pemilik `assets/images/bayi_remove_bg.png` dioptimalkan menjadi `assets/images/hero_child.webp` (683x720, sekitar 60 KB); `tool/optimize_hero_image.py` mereproduksinya.
- Gaya tipe `screenTitle` dan widget bersama editorial (header, pill identitas anak, backdrop botani, legenda kelompok, pita status, potret lokal dengan fallback) ditambahkan. Pubspec mendaftarkan aset hero secara eksplisit.
- Beranda memakai header editorial, identitas anak, potret/fallback, legenda kelompok di hero Piring, status protein, CTA, dan tautan pertumbuhan. Makan memakai header editorial, ringkasan berlegenda, panel foto/manual ringkas, serta label jenis makan dan thumbnail di diary.
- Presentasi/aset saja: tanpa perubahan dependency, domain, repository, migrasi, atau data gizi. Tes widget bersama ditambahkan dan `docs/ui-guidelines.md` diperbarui.

### Revisi komposisi hero Beranda (2026-12-15)
- Cutout anak diperbesar ke 224x236, dinaikkan 76dp, dan menempel tepi kanan layar; kartu Piring naik 36dp (padding atas 148 -> 112) sehingga tinggi anak yang terlihat sekitar 188dp dan jarak kartu ke pill sekitar 124dp, mengikuti referensi.
- `HomePortraitAccent` diganti blob mint besar (sekitar 236dp, alpha 0,34 terang / 0,55 gelap) plus oval tipis dan dua titik kecil; titik `primary` pekat dihapus. `BotanicalBackdrop` dipertegas dan diberi rumpun daun kiri.
- Pill identitas dibatasi 60% lebar layar agar nama panjang tidak tertutup cutout.
- Tes baru `test/features/home_hero_layout_test.dart` mengunci geometri hero (kepala sejajar atas pill, sisi kanan menempel tepi, kartu di depan, jarak kartu-pill) di light/dark dan skala teks 1,3.
- `docs/ui-guidelines.md`: deskripsi Beranda diperbarui dan pernyataan usang soal strip/tips cadangan di Beranda dihapus.

### Verifikasi C1-C3 (2026-12-15)
- `flutter analyze`: No issues.
- `flutter test`: 464 lulus, termasuk layout 360dp @1.3 light/dark dan geometri hero.
- `flutter build apk --debug`: OK. `flutter build apk --release`: OK, 66.988.967 byte (sekitar 63,9 MB).
- DoD 10.1: gradien 0; `Colors.*` mentah 0 di features/shared (kecuali transparent); tidak ada kunci Gemini literal. `git diff --check` bersih.
- Tidak ada dependency baru. Tidak ada commit.

## Editorial Hangat v4 - C4 Tumbuh, C5 Resep+Akun+Tanya, C6 rilis (2026-12-15)

### C4 - Tumbuh (presentation-only)
- Header editorial "Tumbuh Kembang" + `ChildIdentityPill`; banner ilustrasi skematik (`growth-banner`) berisi tanggal ukur terakhir + arah tren ikon/teks dengan semantik satu kalimat; `ZScoreSummaryStrip` menjadi pil tersegmen (terpilih solid `primary`/`onPrimary` di atas `sunken`, status tetap ikon+teks); kartu **Pengukuran terakhir** (`growth-latest-card`, dua `MetricTile` + CTA "Tambah ukuran" 56dp) menggantikan CTA kecil kartu status; pil nilai terakhir pada judul grafik; grafik tetap full-bleed; riwayat accordion dipertahankan. Belum ada pengukuran: satu kartu kosong berilustrasi bibit.
- Tren banner memakai `GrowthTrend` yang ada (tanpa hitung baru di widget); kata tren stabil, bukan vonis.

### C5 - Resep, Akun, Tanya (presentation-only)
- Resep: header editorial + `ChildIdentityPill`; kartu unggulan foto 4/3 dengan padding teks `xl`; chip usia terpilih solid `primary` (aksen tonal untuk protein hewani).
- Akun: header editorial; **Data kamu** (`DeviceDataSection`) di puncak; Profil anak di bawahnya; satu kartu grup **Pengaturan** berisi Tampilan -> Pengingat -> Privasi & data -> Tentang aplikasi. Appearance/Reminder/Privacy/About menerima mode `embedded` (tanpa heading/dekorasi kartu sendiri; label subseksi tetap, logika provider tidak berubah). Judul baris privasi dibedakan dari judul seksi ("Data profil anak", "Foto profil anak", "Data pengingat") agar tidak ganda di layar.
- Tanya: header sedikit lebih lega (avatar 40dp; mark AI tetap 24dp sesuai tes), kuota composer menjadi pil tonal `primaryContainer` berikon jam pasir + teks tabular, semantik kuota utuh.

### Penyesuaian tes akibat urutan Akun baru
- Tes yang mengasumsikan Profil anak di viewport awal kini menggulir targetnya dulu (`account_screen_test`, `navigation_test`, `layout_scale_test`, `child_gate_test`): asersi tidak dilemahkan, hanya posisi gulir disesuaikan dengan kartu Data di puncak.
- Tes baru `test/features/editorial_v4_test.dart` (5 test): banner Tumbuh, kartu ukuran terakhir + CTA, pil kuota Tanya, urutan Akun, header/pil/kartu unggulan Resep.

### Verifikasi C4-C6 (2026-12-15)
- `flutter analyze`: No issues.
- `flutter test`: 469 lulus (464 baseline + 5 tes v4 baru), termasuk layout 360dp @1,3 light/dark.
- `flutter build apk --debug`: OK. `flutter build apk --release`: OK, 66.989.031 byte (sekitar 63,9 MB).
- DoD 10.1: gradien 0; `Colors.*` mentah 0 di features/shared (kecuali transparent); tidak ada kunci Gemini literal. `git diff --check` bersih.
- Tidak ada dependency baru; domain/repository/migrasi/data gizi tidak disentuh. Tidak ada commit (manual oleh pemilik).

## Audit UI/UX - visual, a11y, state, responsif, dokumen (2026-12-15)

### Ruang lingkup
Audit menyeluruh lapisan presentasi sesuai lima usulan pemilik: kontrak visual,
aksesibilitas + kontras, konsistensi keadaan memuat/gagal/kosong, perilaku
tablet/landscape, dan sinkronisasi dokumen. **Tidak ada perubahan domain, data
gizi, z-score, skema Supabase, atau dependency baru.** Hasil lengkap ada di
`docs/ui-audit.md`.

### 1. Kontrak visual
- Tidak menambah golden test piksel: rendering golden bergantung platform dan
  golden Windows akan gagal di CI Ubuntu. Kontrak visual tetap dikunci dengan
  tes struktural (key, urutan, geometri, token) yang sudah menjadi pola proyek.
- Cakupan layout diperluas ke tablet/landscape dan aksi semantik (bagian 4-5).

### 2. Kontras & aksesibilitas
- Matriks kontras token menyeluruh menjadi tes di
  `test/core/theme/app_theme_test.dart` (teks >= 4,5:1, ikon/komponen >= 3:1,
  splash konstan). Semua pasangan lulus; dua keterbatasan non-teks dicatat di
  `docs/ui-audit.md` (`accent` di latar terang 2,43:1, `heroTrack` 1,30/1,57).
- **P0 diperbaiki**: 16 kontrol dengan `Semantics(excludeSemantics: true)` tidak
  mengekspos aksi ketuk ke TalkBack/VoiceOver. `onTap` yang sama kini
  didaftarkan di node semantik (nav bar, child switcher x3, pill identitas,
  segment control, checklist kelompok, week strip x2, kalender bulan, strip
  z-score, pemilih kelompok scan, filter resep, kartu resep x2, checklist
  bahan, strip anak Akun, chip porsi scan).
- Switch pengingat diberi label (`MergeSemantics`), dropdown tanggal digabung
  dengan labelnya, aksi salin chat mengekspos `onLongPress`, tombol atur ulang
  bahan 40dp -> 48dp, tabel z-score tidak lagi dibaca ganda, potret hero
  dekoratif dikecualikan dari semantik, pembungkus semantik ganda di pemindai
  dihapus.
- Regresi: `test/features/a11y_semantics_test.dart`.

### 3. State memuat/gagal/kosong
Sepuluh celah diperbaiki (detail di `docs/ui-audit.md`): retry pemindai yang
tidak mengulang, galat chat yang selalu tampil "offline", galat ukuran di Akun
yang tampil sebagai "belum ada", hapus anak/ukuran tanpa umpan balik, panel hari
ini yang hilang saat galat, simpan ukuran yang diam tanpa anak, status tinjauan
aturan yang tampak "sudah ditinjau" saat gagal, onboarding tanpa penanganan
gagal simpan, dan foto profil yang gagal tanpa pesan.

### 4. Responsif
- `lib/core/theme/app_layout.dart` + `lib/shared/widgets/content_frame.dart`:
  konten maksimum 720dp (formulir 560dp), dipusatkan lewat padding horizontal
  `LayoutBuilder` (bukan `Align`/`Center`, yang sempat membuat bilah navigasi
  setinggi layar).
- Diterapkan ke lima tab, bilah navigasi, daftar anak, formulir anak, dan detail
  resep. Kamera/splash tetap full-bleed; grafik Tumbuh full-bleed terhadap frame.
- Landscape: panduan crop foto adaptif, fallback + panel galat pemindai bisa
  digulir, overlay piring mengikuti sisi terpendek.
- Regresi: `test/features/tablet_layout_test.dart` (800x1280, 1024x768,
  1024x768 @1,3 dark) dan `test/shared/content_frame_test.dart`.

### 5. Dokumen
- `docs/ui-audit.md` (baru) merangkum metode, temuan, perbaikan, dan sisa item.
- `docs/ui-guidelines.md` diselaraskan: `ContentFrame` di inventaris komponen,
  aturan tablet/landscape, catatan kontras `accent`, dan grafik Tumbuh
  full-bleed terhadap frame konten.
- `PRD.md` disinkronkan dengan implementasi yang sudah berjalan (navigasi 5 tab,
  Tanya sebagai route dari bubble, kamera di tab Makan, Akun sebagai pusat
  pengaturan, struktur Beranda/Makan/Tumbuh/Tanya terkini). Tidak ada perubahan
  lingkup produk.
- `README.md`: `docs/ui-audit.md` ditambahkan ke daftar dokumen.
- `refactor_sementara.md` dihapus: refactor 6.1-6.5 sudah selesai dan seluruh
  isinya sudah tercatat di `docs/progress.md` (berkas itu sendiri meminta
  dihapus setelah selesai).

### Verifikasi (2026-12-15)
- `flutter analyze` -> **No issues found!**
- `flutter test` -> **480/480 passed** (baseline 469; +11: 3 matriks kontras,
  3 ContentFrame, 3 tablet/landscape, 2 aksi semantik).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya `Colors.transparent`;
  tidak ada kunci Gemini literal.
- Layout 360dp @1,3 light/dark tetap hijau; tablet portrait/landscape dan
  landscape @1,3 dark tanpa overflow.
- Belum diverifikasi di perangkat nyata (tidak ada perangkat/emulator pada
  mesin ini) - menunggu pemilik.
- Tidak ada dependency baru. Commit belum dijalankan (manual oleh pemilik).

## Integrasi `foods_id.json` - pencarian pangan lokal (2026-12-15)

### Sumber data
- Berkas dari pemilik dipindah dari `assets/foods/` ke
  `assets/data/foods_id.json` (lokasi yang sudah tercatat di
  `docs/deployment-checklist.md`) dan didaftarkan di `pubspec.yaml`.
- **123 pangan**, id unik, seluruh kelompok adalah 8 kode resmi PRD �3.7.
  Satu id cacat encoding `mel�n` dinormalisasi menjadi `melon` (nama "Melon",
  alias "melon"); tidak ada data gizi yang ditambah, diubah, atau dikarang.
- `reviewed_by`/`reviewed_on` masih null di semua item, dan satu item
  (`garam`) tidak punya kelompok pangan. Keduanya ditangani UI secara eksplisit.

### Perubahan
1. **Domain** (`features/meals/domain`): entity `FoodItem`; kontrak
   `FoodCatalogRepository`; `FoodCatalog.search` murni Dart (query kosong ->
   kosong, peringkat nama persis > awalan nama > alias persis > nama mengandung
   > awalan alias > alias mengandung, stabil alfabetis, limit 8).
2. **Data** (`features/meals/data`): `FoodCatalogLoader` validasi ketat (akar
   array tidak kosong, slug id unik, nama unik, alias tidak kosong & unik,
   kelompok resmi tanpa duplikat, tanggal tinjauan valid termasuk round-trip,
   reviewed_by/on null atau valid); `FoodCatalogRepositoryImpl` membaca asset
   sekali lalu cache.
3. **Presentasi**: `foodCatalogProvider` (retry otomatis dimatikan karena
   asset lokal korup tidak pulih sendiri; UI punya tombol Coba lagi). Sheet
   **Catat manual** kini punya kolom pencarian daftar pangan: memilih hasil
   mengisi nama + kelompok (tetap bisa diubah), menandai asal pengisian,
   meminta pilihan manual bila item tanpa kelompok, punya empty/loading/error
   state, dan penanda "belum ditinjau ahli gizi" selama reviewed_by null.
   Copy baru terpusat di `AppStrings`.

### Tes
- `test/features/meals/food_catalog_test.dart` (26): peringkat pencarian,
  alias, limit, normalisasi, invarian berkas asli (setiap nama & alias
  menemukan itemnya, semua kelompok resmi, tanpa tinjauan), dan penolakan 12
  bentuk berkas korup.
- `test/features/meals/manual_food_sheet_test.dart` (6): isi otomatis dari
  daftar, alias, tidak ditemukan, item tanpa kelompok, galat + retry, simpan
  memakai kelompok daftar, layout 360dp @1,3.
- `scan_flow_test` disesuaikan: CTA sheet digulir dulu karena sheet bertambah
  tinggi (asersi fitur tidak berubah).

### Verifikasi (2026-12-15)
- `flutter analyze` -> **No issues found!**
- `flutter test` -> **514/514 passed** (sebelumnya 480; +34 tes pangan).
- DoD �10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal.
- Layout 360dp @1,3 di sheet pencarian: hijau.
- Belum diverifikasi di perangkat nyata. Tanpa dependency baru.
- Commit belum dijalankan (manual oleh pemilik).

### Dokumen
- `planning.md` (baru) berisi empat gerbang yang masih menunggu pemilik
  (tinjauan ahli, billing + signing, evaluasi �9.3, verifikasi perangkat),
  ditulis agar bisa langsung dikerjakan lagi di sesi berikutnya.
- `docs/deployment-checklist.md` diperbarui: foods sudah tersedia tetapi
  tinjauan ahli tetap wajib.
- `docs/ui-guidelines.md` mencatat pencarian pangan di sheet Catat manual.

## Editorial Hangat v4.1 - polish lintas layar (2026-12-16)

### Perubahan UI (presentasi saja)
- Beranda: dua titik aksen kecil (`_AccentDot`) di belakang cutout dihapus dan
  `_accentTop` diubah -72 -> 0. Hero digambar setelah header, jadi ornamen yang
  naik melewati tepi atas hero menimpa `ChildIdentityPill` dan membuat nama anak
  terlihat tertutup/pudar. Blob + oval tetap ada, hanya tidak lagi menyeberang
  ke area pill.
- Ganti anak hanya di Beranda: `ChildIdentityPill` dilepas dari Makan
  (`MakanHeader`), Resep, dan Tumbuh. Akun tetap memakai `AccountChildStrip`
  karena di sana profil dikelola.
- `PageBackdrop` baru (`lib/shared/widgets/botanical_backdrop.dart`): dua
  lingkaran datar + satu rumpun daun alpha <= 0,10, `IgnorePointer` +
  `ExcludeSemantics`, dipasang di Makan, Resep, Tumbuh, Akun, dan Tanya.
  Beranda tetap memakai `BotanicalBackdrop` yang lebih padat.
- `ZScoreSummaryStrip` dirampingkan: minHeight 84 -> 64dp, angka z 28 -> 20px,
  label 11 -> 10px, status 10,5 -> 9,5px, ikon 14 -> 12px, padding 4/6dp,
  radius `card`. Target sentuh tetap >= 48dp.
- Akun: urutan dibalik sesuai permintaan - Profil anak (+ Kelola anak,
  `AccountIdentityCard`, `AccountChildStrip`) di puncak, lalu seksi Data kamu
  (`DeviceDataSection`), lalu satu kartu grup Pengaturan.

### Tes
- `test/features/editorial_v4_test.dart`: Akun menguji urutan (Profil anak di
  atas `device-data-section`), Resep tanpa pil anak + `PageBackdrop`, dan tes
  baru "pil identitas hanya di Beranda" yang menelusuri Makan, Resep, Tumbuh,
  Akun lalu kembali ke Beranda.

### Verifikasi (2026-12-16)
- `flutter analyze` -> **No issues found!**
- `flutter test` -> **515/515 passed**.
- `flutter build apk --debug` -> OK (app-debug.apk 243.824.651 byte).
- `flutter build apk --release` -> OK (app-release.apk 67.024.823 byte, 63,9 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal (`Deno.env.get` tidak
  dihitung). `git diff --check` bersih (hanya peringatan LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).

## v4.2 - Detail resep editorial (2026-12-16)

### UI
- `recipe_detail_screen.dart` ditulis ulang: tanpa AppBar, foto hero
  full-bleed (rasio 0,86 lebar, clamp 220-360dp) bersudut bawah `card` +
  tombol kembali bulat 48dp mengambang, judul editorial di atas latar
  (eyebrow + `screenTitle`), strip fakta `sunken` (waktu, usia, protein).
- Judul seksi berikon tonal + jumlah item ("12 bahan", "3 langkah").
- `IngredientChecklist`: progres jadi bar tipis + teks + "Atur ulang",
  baris >= 60dp, kotak centang 24dp, takaran di pil `sunken`.
- Langkah memasak jadi timeline bernomor; catatan keamanan satu kartu dua
  baris (tekstur + alergen, ikon + teks).
- `RecipeImage` dapat `heroTag` opsional + `heroTagFor(id)`; kartu
  katalog & kartu unggulan mengirim tag yang sama sehingga foto bertransisi
  ke detail. Tombol kembali memakai `pop()` dengan fallback `/recipes`.
- `AppStrings`: `recipesBackTooltip`, `recipesIngredientsCount`,
  `recipesStepsCount`.

### Tes
- `recipes_flow_test.dart`: cek bar progres (nilai 0,5) dan hilang setelah
  "Atur ulang"; tes baru "detail v4.2: tanpa AppBar, kembali 48dp, jumlah
  bahan & langkah" (menekan tombol kembali dan memastikan katalog tampil).

### Verifikasi (2026-12-16)
- `flutter analyze` -> No issues found!
- `flutter test` -> 516/516 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.832.311 byte).
- `flutter build apk --release` -> OK (app-release.apk 67.123.179 byte, 64,0 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal. `git diff --check`
  bersih (hanya peringatan LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).
## v4.3 - Tanya Gizi: header, keadaan awal, dan kotak tulis (2026-12-16)

### UI
- `chat_header.dart`: permukaan `surface` + hairline bawah; tombol tutup tonal
  48dp; mark AI dalam kotak tonal 44dp (radius `control + 4`); judul + "Asisten
  edukasi gizi"; menu titik-tiga baru berisi *Tentang Tanya Gizi* dan *Hapus
  riwayat chat* (nonaktif saat riwayat kosong). Ikon hapus terpisah dihapus.
- `tanya_about_sheet.dart` (baru): sheet "Tentang Tanya Gizi" - jawaban
  edukasi, data yang dikirim, kuota harian, jalur darurat (nada `statusAlert`),
  catatan privasi, tombol *Mengerti*. Isinya hanya merangkum aturan PRD.
- `chat_empty_state.dart`: kartu sambutan (ilustrasi 76dp, eyebrow
  "ASISTEN EDUKASI", judul, body) + empat kartu saran vertikal (ikon tonal
  40dp, label, hint topik, chevron); catatan privasi `sunken`; label seksi
  dibungkus `Flexible` agar aman di 360dp @1,3.
- `chat_message_tile.dart`: lembar asisten dapat garis aksen `primary` 3dp di
  kiri dan tombol *Salin teks* langsung di kaki lembar (48dp); long-press tetap
  membuka sheet aksi yang sama.
- `chat_composer.dart`: kartu `AppSurfaces.card` mengambang, kolom tulis di pil
  `surfaceVariant`, tombol hapus teks 48dp yang muncul saat kolom terisi, dan
  tombol kirim bulat 48dp. Pil kuota berganti ke `accentContainer` + ikon
  peringatan saat sisa kuota <= 3 (status tidak hanya warna).
- `typing_indicator.dart`: mark AI kecil + tiga titik + label "Sedang menyusun
  jawaban..."; titik statis saat `disableAnimations`.
- `chat_day_divider.dart`: garis hairline - label - garis hairline, bukan pil.
- `tanya_screen.dart`: tombol ke pesan terbaru melebar menjadi pil "Pesan
  baru" bila ada pesan masuk saat pengguna membaca ke atas, lalu kembali jadi
  ikon setelah pengguna di dasar; skeleton disesuaikan dengan tata letak baru.
- `AppStrings`: `tanyaEmptyEyebrow`, hint tiap saran (`tanyaChip*Hint`),
  `tanyaTypingLabel`, `tanyaInputClear`, `tanyaNewMessages`, dan blok
  `tanyaAbout*`.

### Tes
- `tanya_flow_test.dart`: tes baru untuk sheet Tentang (buka lewat menu, empat
  judul, tutup) dan tombol hapus teks; tes aksi salin memakai mock kanal
  clipboard.
- `chat_message_tile_test.dart`: memastikan *Salin teks* tampil di lembar.
- `chat_header_test.dart`: menyesuaikan parameter `onAbout`.
- `layout_scale_test.dart`: tombol kirim dicari lewat tooltip (ikon berubah
  menjadi `arrow_upward_rounded`).
- `tanya_flow_test.dart`: tes baru tombol pesan terbaru - tersembunyi di dasar,
  tampil saat digulir ke atas, melebar menjadi pil "Pesan baru" saat jawaban
  menyusul, lalu kembali ke dasar setelah pil ditekan.

### Verifikasi (2026-12-16)
- `flutter analyze` -> No issues found!
- `flutter test` -> 520/520 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.843.982 byte).
- `flutter build apk --release` -> OK (app-release.apk 67.139.850 byte, 64,0 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya `Colors.transparent`;
  tidak ada kunci Gemini literal. `git diff --check` bersih (hanya peringatan
  LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).
## v4.4 - Maskot AI sebagai identitas Tanya Gizi (2026-12-16)

### UI
- `TanyaAiMark` kini memakai `assets/images/Maskot_logo_Ai_Cek-Gizi.png`
  (maskot AI resmi dari pemilik) dengan tint `BlendMode.srcIn`; warna tint
  opsional agar bisa dipakai di atas permukaan `primary` maupun `surface`.
- `ChatHeader`: judul "Tanya Gizi" dan logo di header dihapus; identitas
  cukup teks "Asisten edukasi gizi".
- `ChatEmptyState`: kartu sambutan memakai logo AI (48dp), bukan ilustrasi
  gelembung generik.
- `TanyaBubble`: pil berlabel diganti FAB bulat berisi logo AI saja
- Tombol ke pesan terbaru kini menghitung jawaban baru: pil berlabel
  "N pesan baru" (bukan sekadar "Pesan baru"), lalu kembali menjadi ikon saat
  pengguna di dasar.
- `pubspec.yaml`: mendaftarkan aset maskot.

### Tes
- `chat_header_test.dart`: header hanya berisi teks identitas (tanpa judul,
  tanpa logo) dan menu Tentang/hapus riwayat tetap tersedia.
- `navigation_test.dart`: identitas layar Tanya dicek lewat keterangan header.
- `tanya_flow_test.dart`: pil "1 pesan baru" muncul saat jawaban menyusul dan
  hilang setelah ditekan.

### Verifikasi (2026-12-16)
- `flutter analyze` -> No issues found!
- `flutter test` -> 520/520 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.846.677 byte).
- `flutter build apk --release` -> OK (app-release.apk 68.177.094 byte, 65,0 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya `Colors.transparent`;
  tidak ada kunci Gemini literal. `git diff --check` bersih (hanya peringatan
  LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).
## v4.6 - FAB maskot berwarna asli (2026-12-16)

### Perbaikan
- Penyebab: `TanyaAiMark` selalu memakai `BlendMode.srcIn`, sehingga artwork
  maskot multiwarna berubah menjadi siluet satu warna di atas FAB.
- `TanyaAiMark` mendapat opsi `preserveColors`; default tint untuk penempatan
  dekoratif kecil tetap sama. `TanyaBubble` mengaktifkan opsi tersebut dan
  menampilkan maskot asli ukuran 42dp di FAB bulat (tanpa teks).
- `chat_header_test.dart`: tes khusus memastikan FAB memakai aset resmi, tidak
  memberi tint/blend mode pada gambar, dan mempertahankan warna aslinya.
- `docs/ui-guidelines.md`: mencatat perbedaan pemakaian logo berwarna penuh
  pada FAB dari mark bertint di ukuran kecil lainnya.

### Verifikasi (2026-12-16)
- `flutter analyze` -> No issues found!
- `flutter test` -> 521/521 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.844.403 byte).
- `flutter build apk --release` -> OK (app-release.apk 68.177.084 byte, 65,0 MB).
- Commit belum dijalankan (manual oleh pemilik).
## v4.7 - Peningkatan UI/UX Beranda, Piring, Tema, Tumbuh, Akun (2026-12-17)

### Perubahan
- Beranda: `HeroPortrait` kini memakai aset statis sesuai jenis kelamin
  (`foto_anak_laki_laki.png` / `foto_anak_perempuan.png`, PNG asli) dan lepas
  dari foto profil anak; foto profil lokal tetap di pill identitas, daftar
  anak, dan Akun. `hero_child.webp` tidak lagi dibundel di pubspec.
- Piring Hari Ini: `GroupLegend` dirombak menjadi ubin berikon ceklis /
  lingkaran kosong + teks `Tercatat`/`Belum tercatat` (tanpa maxLines 1,
  font 11,5, jarak lega), dipakai di hero Beranda dan Makan; pemisah ditambah
  sebelum `StatusStrip`.
- Tema gelap: token `AppColors.dark` dibuat lebih dalam dan pekat
  (`primary #3FA87B`, `heroSurface #16402F`, `surface #151F19`,
  `statusAlert #F08A80`, dst.) sambil tetap lolos matriks kontras WCAG AA;
  pita grafik dan aksen hero disetel ulang. Bagian Tampilan di Akun kini tiga
  kartu pilihan berpreview warna datar (Terang/Gelap/Sistem) dengan ikon,
  deskripsi, ceklis, target >= 48dp, dan Semantics button/selected.
- Tumbuh: `GrowthConclusion` (pure Dart) + `GrowthConclusionCard` setelah
  banner - deterministik dari `GrowthStatusSummary`, `GrowthSummary`, status
  HAZ/WAZ/WHZ, dan selisih berat (bukan AI, bukan diagnosis) dengan empat
  keadaan: belum cukup data, tumbuh baik, perlu perhatian, perlu diperiksa.
  Grafik mendapat legenda eksplisit (pita hijau/kuning, ambang -2/+2 SD,
  median, titik anak) dan bacaan singkat indeks aktif; semantics baris
  riwayat kini eksplisit buka/tutup detail pengukuran.
- Tes: `growth_conclusion_test.dart` baru, perluasan
  `growth_chart_interaction_test.dart`, update tes tema/Tampilan/hero/legenda.
- Dokumentasi: `docs/ui-guidelines.md` diperbarui (tabel warna dark, pola
  Beranda, Piring, Tumbuh, Akun, Tema).

### Verifikasi (2026-12-17)
- `flutter analyze` -> No issues found!
- `flutter test` -> 532/532 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.862.222 byte).
- `flutter build apk --release` -> OK (app-release.apk 70.758.294 byte, 67,5 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal.
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).
## v4.8 - Legenda Piring Hari Ini lebih ringkas (2026-12-17)

### Perubahan
- `GroupLegend` dirombak menjadi legenda kompak: satu baris kunci status
  (`ceklis Tercatat` / `lingkaran Belum tercatat`) di atas grid, lalu tiap
  kelompok hanya menampilkan logo + nama + ikon status di ubin.
- Pembedaan status tidak bergantung warna saja: ubin tercatat berlatar lebih
  terang (hero) atau `primaryContainer` berborder `primary` (non-hero), nama
  tebal; ubin belum tercatat lebih redup dengan ikon lingkaran. `Semantics`
  per ubin tetap menyebut status lengkap.
- Ukuran ubin dipadatkan (logo 20, ikon 16, padding 6, font 12) sehingga
  tinggi legenda di 360dp @1,3 sekitar 251dp dengan font Plus Jakarta Sans,
  bukan ±440dp seperti versi teks status per ubin.
- Berlaku otomatis di hero Beranda dan `MakanTodayView`.
- Tes `editorial_widgets_test.dart`: ekspektasi status ikon/teks kunci
  diperbarui + tes baru tinggi legenda < 300dp dengan font aplikasi dimuat.
- `docs/ui-guidelines.md`: deskripsi legenda Beranda dan Makan disesuaikan.

### Verifikasi (2026-12-17)
- `flutter analyze` -> No issues found!
- `flutter test` -> 533/533 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.861.240 byte).
- `flutter build apk --release` -> OK (app-release.apk 70.758.290 byte, 67,5 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal. `git diff --check` bersih
  (hanya peringatan LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).

## v4.9 - Kartu Piring Beranda lebih proporsional (2026-12-17)

### Perubahan
- `GroupLegend`: tiap ubin `Container` memakai `BoxConstraints(minHeight: 52)`
  + `Alignment.centerLeft` dan key `group-legend-item-<code>`, sehingga ASI
  (nama satu baris) setinggi ubin lain; seluruh 8 ubin identik di 360dp @1,3.
- Label pendek vitamin A `Buah/sayur A` -> `Buah/sayur vit A` agar jelas
  A = vitamin A dan tidak ambigu dengan `Buah/sayur lain`; label penuh
  `groupLabel` tetap "Buah & sayur vitamin A".
- `PiringHeroCard`: hapus `StatusStrip` protein hewani beserta `Divider` dan
  gap terkait sehingga kartu tidak memanjang; status protein tetap di
  `MakanTodayView` (dan Riwayat).
- `scan_result_item_tile.dart`: teks pill kelompok dibungkus `Flexible` agar
  label lebih panjang tidak overflow 0,4px di 360dp @1,3.
- Tes: `editorial_widgets_test` memastikan tinggi semua ubin sama (>=52dp);
  `makan_flow_test` memastikan hero Beranda tanpa strip protein dan status
  tetap ada di Makan.
- `docs/ui-guidelines.md`: deskripsi legenda, label, dan hero diperbarui.

### Verifikasi (2026-12-17)
- `flutter analyze` -> No issues found!
- `flutter test` -> 533/533 passed.
- `flutter build apk --debug` -> OK (app-debug.apk 243.862.975 byte).
- `flutter build apk --release` -> OK (app-release.apk 70.758.297 byte, 67,5 MB).
- DoD 10.1: gradien 0; `Colors.*` di features/shared hanya
  `Colors.transparent`; tidak ada kunci Gemini literal. `git diff --check`
  bersih (hanya peringatan LF/CRLF).
- Tanpa dependency baru; domain/data/migrasi tidak disentuh.
- Commit belum dijalankan (manual oleh pemilik).
## UX-14 — Rekap 7 hari Riwayat Makan & Peringatan keamanan pangan (2026-12-17)

### Rekap 7 hari di Riwayat Makan
- `lib/features/meals/domain/services/week_recap.dart` (baru): `WeekRecap` + `WeekRecapEvaluator` — domain murni, deterministik dari `HistorySummary.recent(7)`: hari tercatat (`daysWithLogs`), hari target tercapai (`targetReachedDays`, hanya hari dengan profil usia), hari protein hewani (`animalProteinDays`), dan kelompok paling sering belum terisi (`missingGroupCounts`, `mostMissedGroup`/`mostMissedDays`). ASI diabaikan di missing/mostMissed (rekap menyorot kelompok makanan yang bisa dilengkapi). `windowDays` harus 1 sampai `summary.windowDays`; hari tanpa profil usia tidak dihitung target/missing.
- Kartu ringkasan di Riwayat Makan (`_SummaryCard` di `makan_history_view.dart`) digabung dengan pemilih rentang 7/30 hari (`SegmentControl`, default 7 hari); tidak ada lagi kartu "Rekap 7 hari" terpisah. Metrik dihitung ulang lewat `WeekRecapEvaluator.build(summary, windowDays: rentang)`.
- Tes: `test/features/week_recap_test.dart`; asers di `test/features/makan_flow_test.dart`.

### Peringatan keamanan pangan dari `assets/rules/food_safety_rules.json`
- `lib/domain_ref/food_safety_rules.dart` + `lib/domain_ref/food_safety_rules_asset.dart`: parser/validasi ketat (`InvalidReferenceDataException`) untuk berkas milik pemilik; model `FoodSafetyRule`/`FoodSafetyRules`; enum `FoodSafetyWarningType`, `FoodSafetySeverity`.
- Semantik: `age_restriction`/`choking_risk`/`texture_warning` berlaku sambil usia < `min_age_months`; `allergen` berlaku sementara usia >= `min_age_months`; `general` berlaku di semua usia.
- Provider `foodSafetyRulesProvider` (di `meals_providers.dart`).
- UI: `FoodSafetyNotice` ringkas menampilkan `short_message` tiap aturan + penanda "Belum ditinjau" (ikon + teks, target sentuh >=48dp); ketuk membuka `FoodSafetyDetailSheet` berisi pesan lengkap, sumber, dan catatan belum ditinjau sekali saja (scrollable, aman 360dp @1,3). Dipakai di Catat manual (dievaluasi dari nama yang diketik/dipilih) dan sheet hasil scan (setiap item hasil scan/tambahan/edit). Pencocokan memakai `FoodSafetyMatcher` (frasa `food_ids` aturan + `FoodCatalog.exactMatch`), sehingga "Sambal Hijau"/teks bebas yang memuat id aturan tetap diberi peringatan; teks bebas tanpa kecocokan tidak. Galat memuat aturan menampilkan pesan + Coba lagi. Peringatan tidak memblokir pencatatan.
- Keputusan pemilik (2026-12-18): 9 aturan berbatas usia diubah `warning_type`-nya dari `general` ke `age_restriction` (`cube-bouillon-avoid`, `chili-spicy-under-24m`, `excessive-sugar-under-24m`, `excessive-salt-under-24m`, `fried-high-fat-under-24m`, `artificial-color-under-24m`, `msg-flavor-enhancer-under-24m`, `spicy-herbs-strong-under-24m`, `high-mercury-fish`); `santan-high-fat` dan `oil-limited` tetap `general`. Pesan/`food_ids` tidak diubah. Anomali konten yang tersisa (tidak diubah): 66 dari 108 id `food_ids` belum ada di `foods_id.json` (ditangani matcher tanpa mengubah katalog), `cube-bouillon-avoid` memetakan `bumbu-kuning`, `fish-bone-warning` bertipe `allergen`, `high-mercury-fish` termasuk `ikan-mackerel`, dan semua aturan masih `reviewed_by: null`.
- Tes: `test/domain_ref/food_safety_rules_test.dart`, `test/features/meals/food_safety_matcher_test.dart` (baru), `test/features/scan_safety_test.dart`, perpanjangan `test/features/meals/manual_food_sheet_test.dart`, `test/features/makan_flow_test.dart`, `test/features/layout_scale_test.dart`.

### Verifikasi
- `flutter analyze`: no issues.
- `flutter test`: 567 tests pass.
- DoD: gradien 0; `Colors.*` di features/shared hanya `Colors.transparent`; tidak ada kunci Gemini literal; `git diff --check` bersih (hanya peringatan LF/CRLF).
- Tanpa dependency baru.

### Tindak lanjut UX-14 (2026-12-18)
- Batch 0: tes aturan disesuaikan ke 31 aturan dan `food_ids` berformat slug valid (tidak wajib ada di katalog, tetapi wajib ada irisan dengan katalog); validasi semantik `age_restriction` untuk sambal/cabai, bumbu instan, dan ikan merkuri tinggi.
- Batch 1 (domain): `FoodSafetyMatcher` baru di `lib/features/meals/domain/services/food_safety_matcher.dart`; 9 aturan JSON dikoreksi `warning_type`-nya menjadi `age_restriction` sesuai keputusan pemilik; `foods_id.json` tidak diubah.
- Batch 2 (UI): `FoodSafetyNotice` ringkas + `FoodSafetyDetailSheet`; sheet scan dan Catat manual memakai matcher (usia diambil dari anak yang cocok dengan `childId`); kartu ringkasan 7/30 hari menggantikan duplikasi ringkasan 30 hari + rekap 7 hari; galat aturan punya aksi Coba lagi.
- `docs/ui-guidelines.md` diperbarui untuk perilaku akhir di atas.
- Verifikasi akhir (2026-12-18): `flutter analyze` -> No issues found!; `flutter test` -> 567/567 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih (hanya peringatan LF/CRLF). Tanpa dependency baru; `assets/data/foods_id.json` tidak disentuh; commit dilakukan manual oleh pemilik.

### Perbaikan pemicu generik keamanan pangan (2026-12-18)
- Keputusan pemilik: `chili-spicy-under-24m` ditambah `food_ids` generik `sambal`, `cabai`, `cabe`; `fried-high-fat-under-24m` ditambah `ayam-goreng`, `ayam-geprek`. `foods_id.json`, pesan, `warning_type`, dan `min_age_months` tidak diubah.
- `FoodSafetyMatcher` yang ada langsung mencocokkan pemicu tersebut tanpa perubahan kode produksi; nama item seperti "Ayam geprek sambal", "Sambal", "cabai", "cabe rawit", dan "Ayam goreng" kini memicu aturan pedas/gorengan sesuai usia (<24 bulan).
- Tes: `test/features/meals/food_safety_matcher_test.dart` (kasus generik + skenario scan nasi/ayam geprek sambal/timun), `test/features/meals/manual_food_sheet_test.dart`, dan `test/features/scan_safety_test.dart` (item "Ayam geprek sambal" memicu pedas + gorengan dan detail keduanya aman di 360dp @1,3).
- Verifikasi (2026-12-18): `flutter analyze` -> No issues found!; `flutter test` -> 570/570 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih. Tanpa dependency baru; `assets/data/foods_id.json` tidak disentuh; commit manual oleh pemilik.

### Rampingkan tab Makan (2026-12-18)
- Keputusan pemilik: panel ringkasan `_TodayPanel` di tab Makan (ring progres, legenda kelompok, catatan target) dihapus karena menduplikasi hero "Piring Hari Ini" di Beranda.
- Status protein hewani dan ASI (6-23 bulan) dipindah menjadi strip ringkas (`StatusStrip`, ikon + teks) di atas checklist; teks progres `n dari m kelompok` tetap ada sebagai satu baris. Checklist kelompok tetap satu-satunya daftar yang bisa dicatat/dihapus (PRD §6.4).
- Tanpa fitur pengganti; tidak ada perubahan data/domain, dependency, atau PRD. `PiringHeroCard` dan `GroupLegend` tetap dipakai di Beranda.
- Tes: `makan_flow_test.dart` menghapus asersi teks tengah ring `0/8`, menambah penjaga `GroupLegend` tidak tampil di Makan, dan memastikan strip protein tetap tampil; tes layout 360dp @1,3 dan tablet tetap lulus.
- `docs/ui-guidelines.md`: bagian Makan diperbarui (tanpa panel duplikat).
- Verifikasi (2026-12-18): `flutter analyze` -> No issues found!; `flutter test` -> 570/570 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih. Commit manual oleh pemilik.

### Selaraskan aksi dan teks ASI di checklist (2026-12-18)
- Tombol aksi baris ASI memakai label yang sama dengan kelompok lain: "Catat" (bukan "Catat ASI"); konstanta aksi khusus ASI yang tidak terpakai dihapus dan `_Action` tidak lagi punya cabang khusus ASI.
- Teks baris ASI dipersingkat agar tidak terpotong dua baris: "Cukup satu tanda untuk hari ini." dan catatan sekunder usia 24-59 bulan "Boleh dicatat, tidak dihitung di usia ini.".
- Tes `makan_flow_test.dart` memakai key `group-action-breast_milk` (bukan teks tombol) agar tetap jelas saat semua baris berlabel "Catat".
- Verifikasi (2026-12-18): `flutter analyze` -> No issues found!; `flutter test` -> 570/570 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih. Commit manual oleh pemilik.

### Panduan bidik pemindai yang lebih profesional (2026-12-18)
- Overlay kamera dan status memuat di `ScanScreen` tidak lagi memakai ilustrasi piring berisi nasi/telur/daun (`PlateViewfinderIllustration`), yang tampak seperti clip-art di atas preview. Diganti `PlateScanGuide` (`lib/features/meals/presentation/widgets/plate_scan_guide.dart`): lingkaran piring dua cincin, empat sudut bingkai kamera, dan garis pindai oranye yang bergerak naik-turun di dalam piring.
- `PlateScanGuide` murni `CustomPainter` dengan token tema (tanpa gradien/warna literal/aset raster), menghormati `AppMotion.of` (saat kurangi animasi, garis berhenti di tengah). Mode `onCamera` di `PlateViewfinderIllustration` dihapus karena tidak lagi dipakai; ilustrasi tetap dipakai onboarding dan mode `onHero` dipertahankan.
- Tes baru `test/features/scan_guide_test.dart`: ukuran 96/160/288 dp pada tema terang & gelap tanpa exception, serta `pumpAndSettle` berhasil saat kurangi animasi aktif.
- Verifikasi (2026-12-18): `flutter analyze` -> No issues found!; `flutter test` -> 573/573 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih. Commit manual oleh pemilik.


### UX Motion - Batch 1: foundation and navigation (2026-12-18)
- AppMotion adds easeInOutCubic, 40 ms stagger steps (maximum 6 items), a safe reduceMotionOf helper, and staggerDelay. Route and entrance durations stay at 250 ms per PRD 7.4; the existing ring remains 400 ms.
- New shared widgets: FadeSlideIn, StaggeredReveal, AnimatedCount (semantics announces the deterministic final value), and PulseOnce (one pulse when its trigger changes). They honor Reduce Motion and contain no domain calculations.
- Navigation: appMotionPage provides fade-through for root changes, a short slide for pushed routes, and fade-scale for scan. Tab routes do not duplicate transitions; MotionBranchContainer fades and shifts 10 dp, preserves each tab navigator/state, and disables tickers for inactive branches.
- PressScale gains optional selection haptics. It is applied to selected primary CTAs, Tanya bubble, recipe cards, and settings rows. No dependency added.
- New tests: test/shared/motion_widgets_test.dart and test/core/navigation/motion_navigation_test.dart cover entrances, stagger, count-up + semantics, pulse, push/pop navigation, tab state, and Reduce Motion. docs/ui-guidelines.md and the token gallery are updated.
- Verification: flutter analyze -> No issues found; flutter test -> 585/585 passed; final DoD greps and git diff --check passed.
- PRD 7.4 is respected: transitions/entrances are at most 250 ms; stagger only delays between elements (maximum accumulated delay 200 ms), and ring remains the documented exception at 400 ms.
- Not committed; commits remain manual by the project owner.


### UX Motion - Batch 2: Home and Today's Plate (2026-12-18)
- Beranda reveals the hero, week strip, and growth summary with capped staggered entrances; the selected child key restarts only the hero entrance when profiles change.
- PiringRing now counts the deterministic domain group count up to its final n/total. Semantics immediately announces the final accessible summary; Reduce Motion displays the final number/ring state immediately.
- PiringHeroCard gives a single pulse when the counted-group total changes and a separate one-time pulse when target status changes; no ambient/looping motion. The under-six-month exclusive-breastfeeding card remains static apart from the Beranda block entrance.
- Added ring count-up/semantics/reduce-motion coverage and strengthened the Beranda layout assertion for the three staggered blocks. No domain calculations, rules, or nutrition data changed.
- Verification: flutter analyze -> No issues found; flutter test --concurrency=1 -> 586/586 passed. Fixed a pre-existing filename collision possibility in local child photo replacement by appending a monotonic process-local sequence to the microsecond timestamp. Final DoD greps and git diff --check passed. Not committed; commits remain manual by the project owner.


### UX Motion - Batch 3: Growth chart window and range filter (2026-12-21)
- Added GrowthRange (3/6/12 months/all) and pure GrowthRangeFilter anchored to the latest measurement date (month-end clamped) so a selected range always keeps the newest measurement even when the child has not been measured recently.
- Added ChartWindow.fit: the chart zooms to the child's data (minimum span 12 months / 6 cm in compact mode), pads and clamps to table bounds, rounds to axis intervals, clips SD curves, and expands Y bounds to include child points outside the band.
- Growth screen adds 3 bln / 6 bln / 1 thn / Semua chips (Wrap, 48dp targets, selected semantics) that filter chart points plus a 'Menampilkan n dari m' caption, while status, conclusion, and history keep using all measurements. Changing index or range clears the selected point.
- Chart clarity: direct right-edge SD labels (+3/+1 SD, Median, -2 SD) via extraLinesData, two-item legend, merged tap/reference caption, bolder child line, and clockProvider injection instead of DateTime.now().
- _ChartReading shows only the status body copy (category stays in semantics); removed unused legacy growthTab full labels and old legend/caption strings. Added growth_range_filter_test.dart, chart_window_test.dart, and range-chip widget coverage.
- Verification: flutter analyze -> No issues found; flutter test --concurrency=1 -> 600/600 passed; DoD greps and git diff --check passed. Not committed; commits remain manual by the project owner.


### UX Motion - Batch 3 revision + Batch 4: range cleanup, Today status, motion (2026-12-21)
- Removed the growth chart range selector completely (GrowthRange, GrowthRangeFilter, range-chip widgets, strings, and tests). ChartWindow.fit now always follows the child's measurements with a minimum 12-unit window (months or cm), rounded to axis intervals, clipped to the Permenkes table, and Y-expanded to include child points outside the band. Chart semantics return to the simple displayed-count label.
- Decluttered Makan today status: removed the separate ASI strip and the "Belum ada kelompok tercatat" title; progress is now `n dari m kelompok` with an AnimatedCount value, a thin determinate progress bar, and full-sentence semantics. The animal-protein warning is a compact icon+text row shown only when no animal protein is logged. Added makanTodayProgressSuffix and removed makanTodayEmpty; updated flow tests, skeleton, and ui-guidelines.
- Batch 4 motion: GrowthChart's LineChart now uses implicit AppMotion.normal animation (easeOutCubic, Duration.zero under Reduce Motion); GrowthChartCard enters with FadeSlideIn keyed growth-chart-reveal; latest-value pill and chart reading swap via AnimatedSwitcher when the index changes; measurement history rows use StaggeredReveal and the accordion chevron rotates with AnimatedRotation; GrowthLatestCard pulses once via PulseOnce when the latest measurement changes; Week Recap rows count up with AnimatedCount while keeping full AppStrings sentences and final-value semantics; the Makan composer button uses PressScale; ZScoreSummaryStrip tiles animate selection with AnimatedContainer.
- Tests: added growth_motion_test.dart (normal vs Reduce Motion chart duration), extended growth_chart_interaction_test.dart (index switch updates axis/reading; no range chips), ux4_layout_test.dart (chart reveal, latest-card pulse, history stagger, chevron rotation), and makan_flow_test.dart (AnimatedCount + progress bar value + compact warning). chart_window_test.dart and verified strings/tests updated for removed range code.
- Verification: flutter analyze -> No issues found; flutter test --concurrency=1 -> PASSED (full suite); final DoD greps (no gradients, no raw Colors in features/shared, no literal Gemini key) and git diff --check passed. Not committed; commits remain manual by the project owner.


### UX Motion - Batch 5 & 6: compact backup card, hardening, shared error card (2026-12-21)
- Batch 5: DeviceDataSection is now a compact card (icon + title + one warning + 52dp tonal "Cadangkan sekarang" CTA + 48dp "Hapus data"); removed the "Tanpa akun" badge, the long body paragraph, and the inline export hint. deviceDataExportHint moved into AccountExportSheet (with the includes line) so the card stays around 200dp; deviceDataBody and deviceDataBadge strings were removed. Keys device-data-section, device-data-export, and device-data-delete are preserved. Updated ui-guidelines and guest/export flow tests.
- Batch 6: unified the duplicate _ChartError widgets into a shared ChartErrorCard (sunken error surface, cloud_off icon, retry 48dp) used by both GrowthChart and the measurements error path; added GrowthStatusSummary.worstStatusOf and switched the measurement history tile pill/semantics to the worst HAZ/WAZ/WHZ status instead of HAZ alone. Added tests for worstStatusOf, worst-status history pill, ChartErrorCard retry/360dp @1.3/GrowthChart error path, and DeviceDataSection 360dp @1.3 with >=48dp export/delete targets. Updated ui-guidelines.
- Verification: flutter analyze -> No issues found; flutter test --concurrency=1 -> 602/602 passed; final DoD greps (no gradients, no raw Colors in features/shared, no literal Gemini key) and git diff --check passed. Not committed; commits remain manual by the project owner.

### Ekspor CSV satu berkas & satu pintu aksi data di Akun (2026-12-23)
- CSV kini selalu satu berkas laporan `cekgizi-export-<stempel>.csv` (UTF-8 BOM, CRLF, RFC 4180) dari `ExportSerializer`; isi berbahasa Indonesia dengan bagian PROFIL ANAK, PENGUKURAN TUMBUH, CATATAN MAKAN, RIWAYAT TANYA GIZI, PERSETUJUAN, dan PEMAKAIAN AI. Tanggal dan label diterjemahkan (memakai `AppStrings` + `IdDateFormat.dateTime`), nama anak dipetakan dari `child_id`, catatan makan dipecah satu baris per item, bagian kosong ditandai "Belum ada data.", dan urutan baris stabil per tanggal. UUID/kode teknis tidak ditampilkan di CSV; data mentah lengkap tetap di JSON yang perilakunya tidak berubah.
- Duplikasi di tab Akun dihapus: `AccountPrivacyCard` kini hanya informasi (Data profil anak, Foto profil anak, Foto makanan, Data pengingat) tanpa baris Ekspor data/Hapus data; satu-satunya pintu cadangkan dan hapus data tetap kartu Data di perangkat ini (`DeviceDataSection`, key lama dipertahankan). Callback `onExport`/`onDelete` dan string tile lama dihapus; teks format CSV di sheet ekspor dan `accountExportIncludes` diperbarui.
- Catatan perbedaan PRD §6.8: baris PRD masih mencantumkan ekspor data di grup Privasi & data; implementasi mengikuti keputusan pemilik dan `docs/ui-guidelines.md` agar aksi ekspor/cadangkan dan hapus data hanya ada di kartu Data di perangkat ini (sesuai aturan PRD bahwa ui-guidelines berlaku untuk tampilan dan perbedaannya dicatat di sini).
- Tes: `export_serializer_test.dart` diperluas (BOM/CRLF, escaping kutip/koma/baris baru, label Indonesia, pemetaan nama anak, bagian kosong, urutan stabil, persetujuan & pemakaian AI); `export_flow_test.dart` menguji pintu `DeviceDataSection` dan memastikan `AccountPrivacyCard` tidak menduplikasi aksi. `docs/ui-guidelines.md` disinkronkan.
- Verifikasi (2026-12-23): `flutter analyze` -> No issues found; `flutter test --concurrency=1` -> 608/608 passed; DoD 10.1: gradien 0, `Colors.*` di features/shared hanya `Colors.transparent`, tidak ada kunci Gemini literal; `git diff --check` bersih (hanya peringatan LF/CRLF). Tanpa dependency baru; commit manual oleh pemilik.

### Ekspor Excel multi-sheet dengan lebar kolom otomatis (2026-12-23)
- Analisis: CSV adalah teks satu tabel sehingga tidak bisa menyimpan beberapa sheet maupun lebar kolom; permintaan tabel rapi dipenuhi dengan menambahkan format Excel (`.xlsx`) satu berkas. JSON dan CSV tetap tersedia; perilaku CSV satu laporan tidak berubah.
- `ExportSerializer` kini punya format `ExportFormat.xlsx`: satu berkas `cekgizi-export-<stempel>.xlsx` berisi 7 sheet (Ringkasan, Profil Anak, Pengukuran Tumbuh, Catatan Makan, Riwayat Tanya Gizi, Persetujuan, Pemakaian AI). `XlsxWorkbookWriter` (pure Dart, tanpa Flutter) menulis OOXML multi-sheet: lebar kolom dihitung dari teks terpanjang (dibatasi lalu di-wrap dengan tinggi baris cukup), header hijau beku + filter, baris belang, border tipis, angka sebagai sel angka Excel, serta escaping XML dan baris baru.
- `ExportDocument` mendukung `bytes` untuk berkas biner; `DataExportRepositoryImpl` menulis bytes untuk `.xlsx` dan tetap menulis teks untuk JSON/CSV. Share sheet menerima MIME `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.
- Sheet ekspor menampilkan tiga pilihan: JSON, Excel (.xlsx), CSV; teks `deviceDataExportHint`, deskripsi format, dan `accountExportIncludes` diperbarui. Dependensi baru `archive: ^4.7.1` (sudah ada di lock sebagai transitif) ditambahkan dengan alasan penulisan arsip ZIP workbook Excel; tanpa dependency Flutter baru.
- Tes: 6 tes serializer XLSX (struktur OOXML 7 sheet, ringkasan, header beku/lebar kolom/angka, escaping chat, wrap teks panjang, snapshot kosong) + 1 tes flow memilih Excel. Validasi tambahan di luar repo: `openpyxl` membaca workbook, semua XML valid, lebar kolom dan tipe angka sesuai.
- Verifikasi (2026-12-23): `flutter analyze` -> No issues found; `flutter test --concurrency=1` -> 615/615 passed; DoD 10.1 grep bersih; `git diff --check` bersih (hanya peringatan LF/CRLF). Tanpa commit; commit manual oleh pemilik.
