# CekGizi — Spesifikasi Visual (v4.1, editorial hangat v4)

Dokumen ini adalah **kontrak visual** untuk seluruh layar. PRD v2.0 tetap
sumber kebenaran fitur; dokumen ini hanya mengatur bagaimana fitur tampil.
Semua angka di sini sudah berupa token di `lib/core/theme/` — jangan
menulis angka/warna baru di widget.

## 1. Prinsip

1. **Tenang, bukan ramai.** Satu layar = satu titik fokus. Permukaan datar
   dengan lapisan tone, bukan bayangan tebal.
2. **Jelas tanpa menebak.** Setiap ikon punya label atau `Semantics`.
   Status tidak pernah dikodekan warna saja.
3. **Hangat & tidak menghakimi.** Kalimat menyebut apa yang belum ada,
   bukan menilai anak. Contoh: "Belum ada protein hewani hari ini".
4. **Bisa dipakai dengan satu tangan.** Aksi utama di jangkauan ibu jari,
   target sentuh ≥ 48dp, aman di 360dp pada text scale 1,3.
5. **Jujur.** Tidak ada contoh data gizi/resep karangan. Fitur yang belum
   siap tampil sebagai empty state yang menjelaskan alasannya.

### Yang dilarang

- Gradien (`LinearGradient`, `RadialGradient`, `SweepGradient`) — 0 file.
- Literal `Colors.*` di `lib/features` & `lib/shared` (kecuali
  `Colors.transparent`) — pakai `AppColors`/`ColorScheme`.
- Bayangan tebal sebagai satu-satunya pembeda kedalaman.
- Glassmorphism, blob, ikon tanpa label, emoji sebagai ikon UI.
- Klaim klinis ("mencegah stunting", "mendiagnosis", "bebas stunting").

### Tema

- **Default aplikasi = terang** (`ThemeMode.light`), bukan mengikuti sistem.
- Tab Akun → **Tampilan** menyediakan tiga **kartu pilihan** (Terang /
  Gelap / Sistem) dengan mini-preview warna datar tanpa gradien, ikon, judul,
  deskripsi, dan indikator ceklis. Target sentuh ≥ 48dp, `Semantics`
  `button`/`selected`; tumpuk vertikal agar aman di 360dp @1,3. Nilai
  tersimpan di `LocalPrefs` dan dibaca `themeModeProvider` →
  `MaterialApp.themeMode`; tidak bergantung Supabase.
- Nilai tersimpan tak dikenal selalu jatuh ke terang.
- Kartu Privasi & data menyertakan catatan jujur bahwa akun masih anonim:
  menghapus aplikasi / mengganti perangkat membuat data server tidak bisa
  diakses kembali.

## 2. Warna

Sumber: `AppColors` (`ThemeExtension`) — light & dark, masing-masing 22
token. `AppColors.copyWith` dan `lerp` wajib diperbarui bila menambah field.

| Peran | Token | Light | Dark |
| --- | --- | --- | --- |
| Latar layar | `background` | `#FBF7F0` | `#101713` |
| Kartu/sheet/nav | `surface` | `#FFFFFF` | `#151F19` |
| Blok halus / track | `surfaceVariant` | `#F1EBDD` | `#1B2720` |
| Hairline | `outline` | `#E6DDCB` | `#2A3A31` |
| Teks utama | `textPrimary` | `#1E2A25` | `#E8F1EB` |
| Teks sekunder | `textSecondary` | `#5F6B64` | `#A8B8AE` |
| Aksi utama | `primary` / `onPrimary` | `#1F6F54` / putih | `#3FA87B` / `#04150E` |
| Tonal lembut | `primaryContainer` | `#D8EBDD` | `#0F2E22` |
| Sorotan hangat | `accent` | `#E9893B` | `#E9893B` |
| Pita hangat | `accentContainer` / `onAccentContainer` | `#FBE8D6` / `#7A4318` | `#3A2415` / `#F6C69C` |
| Status normal | `statusGood` | `#2E7D32` | `#58C97D` |
| Perlu perhatian (isi/teks) | `statusWatch` / `statusWatchText` | `#F2B84B` / `#8A5A12` | `#D9A33F` / `#E0B25A` |
| Perlu diperiksa | `statusAlert` | `#C0392B` | `#F08A80` |
| Permukaan hero | `heroSurface` | `#1F6F54` | `#16402F` |
| Teks di hero | `onHeroSurface` | putih | `#ECF7F1` |
| Teks sekunder hero | `onHeroSurfaceMuted` | `#D8E9DF` | `#B7D6C5` |
| Sorotan di hero | `onHeroAccent` | `#FFE0C2` | `#F2B27A` |
| Track ring hero | `heroTrack` | `#3C8069` | `#245B43` |
| Garis tepi hero | `heroEdge` | transparan | `#2F6A52` |

Aturan:

- **Satu hero per layar.** Permukaan solid berwarna dominan; sisanya
  `surface`/`surfaceVariant`. Di light hero = `primary`; di dark hijau tua
  pekat + hairline agar tidak melebur dengan `#101713` dan tidak menyilaukan.
- Semua teks di atas hero wajib `onHeroSurface*` (kontras ≥ 4,5:1, diuji
  di `test/core/theme/app_theme_test.dart`).
- Status selalu **ikon + teks + warna**; warna tidak pernah sendirian.
- Kontrol nonaktif: latar `surfaceVariant` + teks `textSecondary` (bukan
  hijau pudar), dan border checkbox memakai `textSecondary` agar tetap
  terlihat di dark mode.
- `accent` dipakai untuk isian, busur, dan ikon pendamping. Di light tema
  kontrasnya terhadap latar hanya 2,43:1, jadi jangan jadikan satu-satunya
  penanda teks kecil; teks di atas permukaan hangat memakai
  `onAccentContainer` (6,66:1). Matriks kontras dikunci di
  `test/core/theme/app_theme_test.dart`.

## 3. Tipografi (Plus Jakarta Sans, bundled)

| Token | Ukuran/tinggi | Berat | Pemakaian |
| --- | --- | --- | --- |
| `displayMetric` | 40/44 | 700 | Angka dominan di ring hero |
| `heroNumber` | 28/34 | 700 | Angka besar lain |
| `metricNumber` | 26/32 | 700 | Angka metrik kartu (tabular) |
| `titleLarge` | 22/28 | 700 | Judul layar/sapaan |
| `screenTitle` | 26/32 | 700 | Judul editorial Beranda/Makan |
| `titleMedium` | 16/22 | 700 | Judul kartu/section |
| `body` | 15/22 | 400 | Teks isi |
| `bodyTabular` | 15/22 | 400 | Teks isi berangka (tabular) |
| `bodySmall` | 13/18 | 400 | Penjelas, subtitle |
| `label` | 13/16 | 500 | Label tombol, eyebrow |
| `navLabel` | 11,5/14 | 500 | Label tab (5 tab di 360dp @1,3) |

Semua style **tanpa warna**; warna diambil di call site dari `AppColors`.

## 4. Ruang, radius, gerak

- Spasial 4pt: `AppSpacing.xs 4`, `sm 8`, `md 12`, `lg 16`, `xl 20`,
  `xxl 24`, `xxxl 32`; `screenPadding 20`, `sectionGap 28`.
- Radius: `control 12` (tombol/input/chip), `card 20` (kartu/sheet/hero),
  `pill 999`.
- Gerak: `AppMotion.fast 200ms`, `normal 250ms`, `ring 400ms`,
  kurva `easeOutCubic`. Durasi tidak melampaui batas PRD 200–250ms untuk
  transisi/masuk; ring tetap 400ms. Selalu lewat `AppMotion.of(context,
  durasi)` agar menghormati "kurangi animasi".
- Masuk bertingkat memakai `AppMotion.staggerStep 40ms`, dibatasi enam item
  (`maxStaggerItems`); tidak menunda daftar panjang tanpa batas. Jeda nol saat
  "kurangi animasi" aktif. `FadeSlideIn`/`StaggeredReveal` hanya mengubah
  opacity dan transform sementara, bukan ukuran akhir atau semantics.
- `AnimatedCount` hanya mempresentasikan angka deterministik yang sudah
  dihitung domain; semantics selalu mengumumkan nilai akhir. `PulseOnce`
  hanya satu pulsa saat trigger berubah, bukan animasi ambient/berulang.
- Grafik Tumbuh: `LineChart` memakai animasi implisit `AppMotion.normal`
  (reduce-motion → durasi nol), kartu grafik masuk lewat `FadeSlideIn`, pil
  nilai terakhir dan bacaan indeks bertukar lewat `AnimatedSwitcher`, dan
  baris riwayat memakai `StaggeredReveal` + chevron `AnimatedRotation`.
  Kartu pengukuran terakhir memakai `PulseOnce` saat data ukur terbaru
  berubah; ubin indeks z-score memakai `AnimatedContainer` saat dipilih.
- Rekap Riwayat makan: angka rekap 7/30 hari memakai `AnimatedCount`
  (teks lengkap tetap dari `AppStrings`, semantics menyebut nilai akhir).
  Jalur "Catat satu kali makan" di Makan memakai `PressScale`.
- Navigasi: `appMotionPage` memakai fade-through untuk perpindahan akar,
  slide pendek untuk halaman push, dan fade-scale untuk pemindai. Pergantian
  tab memakai `MotionBranchContainer`; branch nonaktif tetap menjaga state
  tetapi `TickerMode` menghentikan animasinya. Semua transisi menjadi keadaan
  akhir langsung saat "kurangi animasi" aktif.
- `PressScale` boleh memakai haptic selection ringan hanya pada aksi utama;
  efek tekan tidak mengambil alih gesture tombol, dan tetap menghormati
  "kurangi animasi".
- Tablet/landscape: konten dibatasi `AppLayout.contentMaxWidth` (720dp) lewat
  `ContentFrame`; formulir dan layar pra-aplikasi 560dp. Kamera dan splash
  tetap full-bleed. Grafik Tumbuh full-bleed terhadap tepi frame konten.

## 5. Lapisan permukaan (`AppSurfaces`)

| Lapisan | Light | Dark | Dipakai |
| --- | --- | --- | --- |
| `card` | `surface` + hairline `outline` | `surfaceVariant` tanpa garis | Kartu, panel, sheet |
| `sunken` | `surfaceVariant` | lebih gelap dari kartu | Blok di dalam kartu, empty state kecil |
| `hero` | `heroSurface` + teks `onHeroSurface*` | `heroSurface` + `heroEdge` | Satu blok dominan per layar |

Kedalaman berasal dari perbedaan tone 1 langkah + hairline, bukan shadow.

## 6. Navigasi (v2.1)

- 5 destinasi tetap: **Beranda · Makan · Resep · Tumbuh · Akun**
  (`AppDestination`, urutannya harus sama dengan `StatefulShellBranch`).
- `AppNavBar` kustom: permukaan `surface`, tanpa garis atas, pil tonal
  (`primaryContainer`) di destinasi aktif, ikon 19dp, label selalu tampil.
- Tanya Gizi **bukan tab**. Pintunya `TanyaBubble` - **FAB bulat berisi
  logo AI saja** (tanpa teks) **di kanan bawah tiap tab** (`floatingActionButton`
  di Scaffold tiap tab, bukan di shell) - sehingga semua modal bottom sheet
  otomatis menutupinya. Tooltip/Semantics "Buka Tanya Gizi" menjaga
  keterbacaan. Tanya adalah route penuh dengan tombol tutup eksplisit.
- Kamera **bukan FAB global**. Pintunya `CapturePanel` di tab Makan (usia
  ≥ 6 bulan), membuka `/scan`.

## 7. Komponen bersama (`lib/shared/widgets/`)

| Komponen | Catatan |
| --- | --- |
| ScreenHeader | eyebrow + judul + subtitle + trailing opsional |
| SectionHeading | judul seksi + aksi opsional (mis. Kelola anak) |
| SettingsTile | baris pengaturan berikon tonal 40dp + trailing switch/chevron |
| `SectionHeader` | judul bagian di dalam daftar |
| `EmptyState` | ikon/ilustrasi tonal + satu kalimat + satu aksi |
| `ErrorCard` | pesan ramah + "Coba lagi" |
| `Skeleton` | statis (tanpa animasi berulang), warna bisa di-override |
| `MetricTile` | angka metrik + label + status |
| `StatusPill` | pita status: ikon + teks + warna |
| `SegmentControl` | pemilih 2 bagian (Hari ini/Riwayat) |
| `TonalIconCircle` | ikon di lingkaran tonal, bukan emoji |
| `ChildAvatar` / `ChildSwitcher` | identitas anak; avatar default 2 bentuk (siluet laki/perempuan, otomatis ikut jenis kelamin) atau foto profil **lokal** (opsional, tidak pernah diunggah) |
| `ChildGate` | gerbang layar yang butuh profil anak: **memuat** → skeleton, **gagal** → `ErrorCard` + Coba lagi, **kosong** → `EmptyState` + CTA, **ada data** → konten. Dilarang memakai `.value` saja dan menampilkan "belum ada anak" untuk keadaan memuat/gagal |
| `ChildPhotoAvatar` (features) | avatar yang memuat foto lokal (`ChildPhotoStore`) dengan fallback ilustrasi |
| `ZScoreTable` | tabel z-score aksesibel |
| `ContentFrame` | batas lebar konten 720dp (formulir 560dp), dipusatkan; tanpa efek di ponsel |

| `SectionReveal` | masuk 250 ms (opacity + 8dp), ikut `AppMotion.of` |
| `FadeSlideIn` / `StaggeredReveal` | masuk opacity + offset kecil, 250 ms maksimum; jeda 40 ms, maksimal 6 item |
| `AnimatedCount` / `PulseOnce` | angka hanya presentasi nilai domain; pulsa satu kali saat trigger berubah |
| `PressScale` | tekan 200 ms; haptic selection hanya untuk CTA yang dipilih |
| `appMotionPage` / `MotionBranchContainer` | transisi push/tab singkat dengan reduce-motion dan state tab terjaga |
| `AppLogoMark` | ikon merek 40dp (sudut `control`, hairline `outline`), dari `logo_cek-gizi_mark.png`; dekoratif (`ExcludeSemantics`) karena nama app selalu ada di sebelahnya |

Ilustrasi bergaya garis (`ChatIllustration`, `EmptyPlateIllustration`,
`SeedlingIllustration`, `PlateViewfinderIllustration`,
`OnboardingGrowthIllustration`, `OnboardingGuidanceIllustration`) memakai
token warna, bukan file gambar raster. `PlateViewfinderIllustration` dipakai
di onboarding (mode `onHero` tetap tersedia). Overlay kamera pemindai memakai
`PlateScanGuide`: lingkaran piring bersih, sudut bingkai kamera, dan garis
pindai halus yang ikut `AppMotion.of` (berhenti di tengah saat kurangi
animasi), tanpa bentuk makanan clip-art agar menyatu dengan preview kamera.
`OnboardingGrowthIllustration` **tanpa angka/label** — pita SD + garis tren
saja; `OnboardingGuidanceIllustration` = gelembung tanya + lencana perisai.

### Merek

- `assets/logo/logo_cek-gizi.png` (1024×1024) = **master** untuk ikon launcher
  Android (`flutter_launcher_icons`). Jangan diubah di widget.
- `assets/logo/logo_cek-gizi_mark.png` (256×256) = potongan rapat dari master
  (padding ±16% di sekitar huruf C–G) khusus untuk `AppLogoMark` di dalam app,
  agar terbaca pada 40dp dan tidak mendekode 1024px ke memori.
- Ikon launcher memakai **adaptive icon** (Android 8+): latar solid `#145C45`,
  foreground `logo_cek-gizi_foreground.png` (huruf C–G dengan alfa, inset 0
  karena sudah di dalam safe zone 72dp). API < 26 memakai `image_path` apa
  adanya. Hanya `logo_cek-gizi_mark.png` yang dibundel ke APK; master dan
  foreground hanya dipakai saat generate ikon.

## 8. Pola per layar

- **Beranda** (Editorial Hangat v4.1): `EditorialHeader` + `ChildIdentityPill`
  (foto profil lokal bila tersedia; tidak pernah diunggah; lebar pill dibatasi
  60% layar agar tidak menabrak cutout) dengan `BotanicalBackdrop` datar
  berlapis (ranting daun di dua sisi + doodle hati). Cutout hero memakai
  aset statis per jenis kelamin (`foto_anak_laki_laki.png` /
  `foto_anak_perempuan.png`, PNG asli tanpa kompresi ulang), lepas total dari
  foto profil anak; foto profil lokal tetap dipakai di pill identitas, daftar
  anak, dan Akun. Cutout menempel tepi kanan layar, kepalanya sejajar bagian
  atas pill, dan tubuh bagian bawahnya masuk ke belakang `PiringHeroCard` yang
  menutup di depannya; blob mint besar + oval tipis di belakang cutout menjaga
  area tengah tetap berisi. **Tanpa titik aksen kecil**: hero digambar setelah
  header, sehingga ornamen yang naik melewati tepi atas hero akan menimpa pill
  identitas dan membuat nama anak terlihat tertutup/pudar. Karena itu
  `_accentTop = 0` dan tidak ada `_AccentDot`. Tidak ada strip atau tips
  cadangan di Beranda; pengelolaan data tetap di Akun. Hero memakai ring dua
  tone, legenda 8 kelompok pangan (dua kolom) versi ringkas: satu kunci
  ikon + teks `Tercatat`/`Belum tercatat`, tiap ubin hanya logo + nama + ikon
  status (ubin tercatat berlatar lebih terang, nama tebal; belum tercatat
  redup berikon lingkaran). Semua ubin memakai tinggi minimum seragam 52dp
  dengan konten rata tengah vertikal, jadi ASI yang namanya satu baris tetap
  setinggi ubin lain; label vitamin A ditulis `Buah/sayur vit A` agar tidak
  ambigu dengan `Buah/sayur lain`. Kartu tidak mengulang strip protein hewani
  di Beranda (status itu tetap ada di strip Makan), sehingga tidak memanjang
  ke bawah; CTA ≥52dp. Strip 7 hari → kartu pertumbuhan beserta tautan
  “Lihat perkembangan” → tips. Dekorasi tidak interaktif dan dikecualikan
  dari semantik. Saat masuk, hero, strip minggu, dan ringkasan tumbuh
  menggunakan stagger bertahap yang dibatasi; ring menghitung angka
  `n/total` sementara label pembaca layar langsung menyebut jumlah akhir.
  Perubahan jumlah kelompok atau tercapainya target hanya memberi satu pulsa
  singkat, bukan animasi berulang.
- **Makan** (v4.1): header editorial + segmen Hari ini/Riwayat tetap ikut
  menggulir; **tanpa** pil identitas anak (ganti anak hanya di Beranda, lihat
  §8a). Ringkasan hari ini sengaja **tidak** menduplikasi hero Beranda: tanpa
  ring, legenda kelompok, atau catatan target. Yang tampil hanya ringkasan
  progres ringkas `n dari m kelompok` (angka `AnimatedCount` + bar tipis
  determinate) dengan semantics kalimat lengkap, lalu **satu** peringatan
  protein hewani ringkas (ikon + teks) hanya saat kelompok protein hewani
  belum tercatat — tidak ada strip besar bertumpuk dan tidak diulang saat
  sudah ada. Semua aman di 360dp @1,3. Strip ASI terpisah sudah dihapus; ASI
  tetap tercatat di checklist/penjelasan usia 6–23 bulan. Checklist kelompok
  di bawahnya adalah satu-satunya daftar 8/7 kelompok yang bisa
  dicatat/dihapus.
  `CapturePanel` mempertahankan privasi dan alur, tetapi CTA “Foto makanan”
  menjadi dominan dengan jalur manual sekunder. Sheet **Catat manual** punya
  kolom pencarian daftar pangan lokal (`foods_id.json`): memilih hasil mengisi
  nama dan kelompok (tetap bisa diubah), pangan tanpa kelompok meminta pilihan
  manual, dan penanda "belum ditinjau" tampil selama `reviewed_by` null.
  Peringatan keamanan dari `assets/rules/food_safety_rules.json` dievaluasi
  untuk nama yang sedang diketik atau dipilih (langsung ke `food_ids` aturan
  sebagai frasa kata utuh + kecocokan nama/alias katalog via
  `FoodSafetyMatcher`; termasuk pemicu generik di `food_ids` seperti `sambal`,
  `cabai`, `cabe`, `ayam-goreng`, dan `ayam-geprek`; teks bebas tanpa
  kecocokan tidak diberi peringatan).
  Tampilan ringkas memakai `short_message` per aturan + penanda "Belum
  ditinjau"; ketuk untuk membuka sheet rincian berisi pesan lengkap, sumber,
  dan catatan belum ditinjau sekali saja. Aturan yang gagal dimuat menampilkan
  pesan + tombol Coba lagi. Peringatan tidak memblokir pencatatan. Diary
  memakai thumbnail logo kelompok lokal dan label jenis makan. Data/domain
  tidak berubah.
- **Riwayat makan** (v3.5): **satu kartu ringkasan** dengan pemilih rentang
  `7 hari` / `30 hari` (`SegmentControl`, default 7 hari) → strip 7 hari →
  kalender bulanan → detail hari terpilih. Tidak ada lagi kartu "Rekap 7 hari"
  terpisah yang mengulang metrik.
  - Kartu ringkasan dihitung ulang dari `WeekRecapEvaluator.build(summary,
    windowDays: rentang)`: hari tercatat, hari target tercapai (hanya hari
    berprofil usia), hari protein hewani, dan kelompok paling sering belum
    terisi (ASI diabaikan). Rentang 30 hari memakai ringkasan 30 hari yang
    sama; metrik bulanan tidak ditampilkan dua kali. Angka rekap menghitung
    naik lewat `AnimatedCount`; teks kalimat tetap utuh di `AppStrings`.
  - Kalender: sel **56 dp**, lingkaran 36 dp, angka `labelLarge` dengan
    `tabularFigures`. Status menempati **jalur sendiri 12 dp** di bawah
    lingkaran (titik 6 dp = ada catatan, centang 12 dp = target tercapai) —
    dilarang menaruh indikator di dalam lingkaran angka. Status **tetap
    tampil** saat tanggal dipilih; ripple/latar memakai `Ink` agar selalu di
    bawah teks.
  - Legenda memakai `Wrap` per item (ikon/titik + teks utuh), bukan `Row`
    dengan teks yang boleh terpotong di tengah kata.
  - Tanggal di luar jendela 30 hari atau masa depan tidak bisa dipilih;
    opacity tetap ≥ 0,55 agar masih terbaca.
- **Sheet hasil scan** (v3.0): review editorial "Periksa isi piring" — item
  tanpa kotak bertumpuk (logo kelompok, nama inline, badge "Perlu dicek",
  pill kelompok, porsi), `showScanGroupPicker` grid 2 kolom maks. 3
  kelompok, tile "+ Tambah makanan", `SegmentControl` jenis makan, dan
  footer sticky dengan pratinjau Piring Hari Ini berbasis aturan (bukan AI).
  Peringatan keamanan pangan dicocokkan untuk setiap item (hasil scan maupun
  item tambahan/edit pengguna) lewat `FoodSafetyMatcher`: aturan cocok
  langsung ke `food_ids` sebagai frasa kata utuh (termasuk pemicu generik
  seperti `sambal`/`cabai`/`cabe` serta `ayam-goreng`/`ayam-geprek`) dan/atau
  nama/alias katalog.
  Tiap item menampilkan `FoodSafetyNotice` ringkas (ikon + `short_message` +
  penanda "Belum ditinjau" bila perlu; target sentuh ≥48 dp) dan ketuk membuka
  `FoodSafetyDetailSheet` (pesan lengkap, sumber, catatan belum ditinjau sekali
  saja; scrollable, aman di 360dp @1,3). Galat memuat aturan menampilkan
  pesan + Coba lagi. Porsi memakai `Wrap` selebar konten — dilarang `Wrap`
  di dalam `Row` (penyebab overflow 7,2 px).
- **Resep** (v4.1): katalog terkurasi dari `assets/recipes/recipes.json`
  (offline, tanpa jaringan). `EditorialHeader` (“RESEP” + judul + subtitle)
  → penanda jujur **belum ditinjau
  ahli gizi/bidan** bila `reviewed_by` null
  (PRD §9.1, tidak bisa ditutup) → pencarian (judul/bahan) → chip usia
  horizontal (Semua · 6–8 · 9–11 · 12–23 · 24+ bln, target 48dp; terpilih =
  `primary` solid + `onPrimary`; default mengikuti usia anak) → saring
  **Protein hewani** (aksen tonal) + jumlah hasil.
  - Kartu unggulan “Ide hari ini”: foto besar **4/3** selebar layar,
    padding teks `xl`, judul `titleLarge` (maks. 3 baris), meta, dan chip.
    Resep yang sama tidak digandakan di daftar di bawahnya.
  - Kartu resep biasa: sampul **kolase logo kelompok pangan** (aset yang
    sudah ada, bukan foto karangan), judul 2 baris, meta jam + pil usia +
    pil protein hewani (ikon + teks), lalu chip kelompok. Seluruh kartu =
    satu tombol.
  - Detail (`/recipes/:id`, layar penuh tanpa nav bawah): blok hero tonal
    (sampul + judul + meta) → **Bahan** (kartu berhairline, takaran rata
    kanan) → **Langkah memasak** (lingkaran nomor tonal) → **Catatan keamanan**
    (tekstur + alergen, selalu ikon + teks) → status tinjauan → disclaimer.
    Footer sticky **Catat sebagai makan** → sheet pilih jenis makan →
    satu `food_logs` `source=recipe` (union kelompok masuk Piring Hari Ini)
    + snackbar Urungkan. Tanpa anak: CTA nonaktif + ajakan tambah profil.
  - Anak < 6 bulan: catatan ASI eksklusif; katalog tetap bisa dijelajahi.
    Empty state filter punya tombol "Atur ulang filter"; galat memuat punya
    kartu Coba lagi.
- **Tumbuh** (v4.1): `EditorialHeader` (“TUMBUH” + “Tumbuh Kembang” +
  subtitle Permenkes) → banner `primaryContainer`
  berilustrasi skematik (tanpa angka) berisi ajakan memantau, **tanggal
  ukur terakhir**, dan arah tren (ikon + teks; semantik satu kalimat) →
  kartu **Kesimpulan tumbuh** deterministik dari data & aturan Permenkes
  (`GrowthConclusion`: belum cukup data / tumbuh baik / perlu perhatian /
  perlu diperiksa; bukan AI, bukan diagnosis; ikon + teks + 2–3 fakta ringkas)
  → kartu **Pengukuran terakhir** (dua `MetricTile` berat/tinggi + CTA
  “Tambah ukuran” **56dp**) → `ZScoreSummaryStrip` sebagai **pil
  tersegmen kompak**: ubin minimal **64dp** (bukan 84dp), label 10px, angka z
  20px, ikon status 12px, padding 4/6dp; ubin terpilih `primary` solid +
  `onPrimary`, ubin lain di atas `sunken`; status tetap ikon + teks → grafik
  pita SD **full-bleed
  terhadap frame konten** dengan judul sumbu + satuan
  (X: usia/panjang-tinggi, Y: tinggi/berat) + pil nilai terakhir untuk
  indeks aktif, legenda eksplisit (pita hijau = rentang normal, pita kuning =
  perlu perhatian, garis putus-putus = ambang -2/+2 SD, garis penuh = median,
  titik = ukuran anak), **bacaan singkat indeks aktif** di bawah grafik
  (ikon + kategori resmi + ringkasan status), **tap titik** → kartu detail
  (tanggal, usia, nilai, z-score, kategori + ikon, selisih ke median)
  muncul halus lewat `AnimatedSize` + fade/slide `AppMotion` (reduce-motion
  → durasi 0), hint ketuk → riwayat berbentuk
  accordion (ringkasan selalu tampil, z-score & aksi dibuka saat diketuk;
  semantics tutup/buka detail eksplisit; pil kategori riwayat memakai status
  terburuk HAZ/WAZ/WHZ, bukan HAZ saja; kegagalan tabel rujukan/grafik memakai
  satu `ChartErrorCard` bersama dengan target coba lagi 48dp).
  Belum ada pengukuran: satu kartu kosong dengan ilustrasi bibit + CTA
  “Tambah ukuran pertama” (tanpa blok grafik/riwayat kosong).
- **Akun** (v4.1): `EditorialHeader` → seksi **Profil anak** (`SectionHeading` +
  aksi "Kelola anak") → `AccountIdentityCard` (foto/avatar 68dp, nama 20 w700,
  pill usia & jenis kelamin, aksi ubah, divider hairline, baris **Pengukuran
  terakhir** — berat/tinggi + tanggal relatif, atau CTA "Belum ada
  pengukuran") → chip anak horizontal `AccountChildStrip` (hanya bila ≥ 2
  anak; state terpilih `primaryContainer` + border `primary`, plus chip
  "+ Tambah") → seksi **Data kamu**
  (`DeviceDataSection` ringkas ±190–210dp: ikon + “Data di perangkat ini” +
  satu peringatan hapus-ikut-hilang + CTA tonal “Cadangkan sekarang” 52dp +
  "Hapus data" 48dp; tanpa badge "Tanpa akun"/paragraf panjang; detail format
  JSON/Excel/CSV pindah ke sheet ekspor) →
  **satu kartu grup Pengaturan** berhairline berisi
  subseksi **Tampilan** (tiga kartu pilihan berpreview warna datar: Terang /
  Gelap / Sistem) → **Pengingat**
  (`SettingsTile` dua pengingat + footnote) → **Privasi & data**
  (`AccountPrivacyCard` embedded: Data profil anak, Foto profil anak,
  Foto makanan, Data pengingat — jujur, tanpa klaim berlebihan; hanya
  informasi, tanpa baris ekspor/hapus data agar tidak menduplikasi kartu
  **Data kamu** yang memegang aksi cadangkan dan hapus data) → **Tentang aplikasi** (`AccountAboutSection`
  embedded: sumber rujukan dalam sheet — Permenkes 2/2020 & WHO — versi app,
  disclaimer). Judul baris privasi sengaja dibedakan dari judul seksi
  (mis. “Data profil anak”, bukan “Profil anak”) agar tidak ganda.
  Seksi-seksi grup mempertahankan widget & perilakunya lewat mode
  `embedded` (tanpa heading/dekorasi kartu sendiri).
- **Formatir anak** (v2.5–v2.8): preview besar 104dp + badge **pencil**;
  avatar/pencil → `ChildPhotoViewerSheet` full-screen (Atur · Hapus ·
  Selesai; tanpa Perbarui/Bingkai). Photo picker → `ChildPhotoCropScreen`
  (drag/pinch zoom, panduan lingkaran, tombol ≥48dp) sebelum disimpan;
  tombol Ambil foto/Galeri tetap di form. Avatar default memakai aset
  `assets/avatars` sesuai jenis kelamin; error izin/kompresi tampil inline.
- **Tanya / ruang konsultasi** (v4.4, identitas maskot + header/empty/
  composer disegarkan):
  bukan bubble-bubble setara. Susunan tetap: **header ringkas** → **percakapan
  editorial** → **disclaimer tetap** → **kotak tulis mengambang**. Latar
  memakai `PageBackdrop` lembut (alpha ≤ 0,10) agar tidak berbeda nada dengan
  tab lain.
  - **Header** = permukaan `surface` dengan hairline bawah: tombol tutup tonal
    48dp, **teks "Asisten edukasi gizi" saja** (tanpa judul "Tanya Gizi" dan
    tanpa logo di sampingnya), dan menu ⋮ berisi *Tentang Tanya Gizi* + *Hapus
    riwayat chat* (nonaktif saat riwayat kosong). Tidak ada aksi hapus terpisah
    supaya header tetap satu baris.
  - **Sheet "Tentang Tanya Gizi"** (`showTanyaAboutSheet`) merangkum empat hal
    yang sudah berlaku di PRD — jawaban edukasi, data yang dikirim, kuota
    harian, dan jalur darurat (nada `statusAlert` + ikon) — lalu menutup dengan
    tombol *Mengerti*. Tidak ada klaim kemampuan baru.
  - **Logo AI** = `assets/images/Maskot_logo_Ai_Cek-Gizi.png` (maskot resmi,
    aset transparan). Secara default mark di-tint ke `colors.primary` untuk
    ukuran kecil; FAB `TanyaBubble` memakai artwork maskot berwarna asli
    (`preserveColors`, artwork 56dp di-zoom 1,2x lalu di-clip ke lingkaran
    tombol) agar robot memenuhi logo dengan hanya sedikit bidang hijau di tepi,
    tanpa mengubah warna artwork menjadi siluet. Dipakai juga di kartu sambutan empty state
    (48dp), indikator mengetik (16dp), dan sheet Tentang (26dp).
  - Jawaban asisten berupa **lembar `surface` ber-border hairline dengan garis
    aksen `primary` 3dp di kiri** (radius `card` 20, padding 16, tanpa shadow),
    **tanpa avatar dan tanpa nama**: identitas cukup di header, peran
    dibedakan lewat bentuk — lembar penuh di kiri vs pil `primary` di kanan.
    Jam `HH.mm` diletakkan **di luar** lembar. Pembaca layar tetap tahu
    perannya lewat `Semantics` (`tanyaAnswerSemantics` /
    `tanyaUserMessageSemantics`).
  - Aksi **"Salin teks" terlihat langsung** di kaki lembar asisten (target
    48dp), bukan hanya lewat long-press; long-press tetap membuka sheet aksi
    yang sama.
  - Pengelompokan: pesan berurutan dari peran sama dalam ≤ 5 menit berbagi
    jarak rapat dan satu label jam.
  - Pembatas hari (`Hari ini` / `Kemarin` / `16 Nov 2026`) memakai **garis
    hairline – label – garis hairline**, bukan pil, agar tidak menambah warna
    di antara lembar jawaban.
  - Indikator mengetik = lembar `surface` ber-border berisi mark AI kecil,
    tiga titik yang bergantian menyala, dan label "Sedang menyusun
    jawaban..."; tetap berlabel `tanyaAssistantTyping` dan titik menjadi statis
    saat `disableAnimations`.
  - Jawaban dirender `ChatMarkdown`: tebal, miring, bullet, daftar bernomor,
    heading. Tabel jadi baris `·`; tautan/gambar jadi teks; tidak ada HTML,
    gambar, atau tautan yang dieksekusi dari keluaran model.
  - Keadaan awal: **kartu sambutan** (ilustrasi 76dp, eyebrow
    "ASISTEN EDUKASI", judul, body) → **kartu saran vertikal** (ikon tonal
    40dp, label + hint topik, chevron) → catatan privasi `sunken`. Tetap
    memakai `Key('tanya-empty-list')` agar tes bisa menggulir.
  - Pertanyaan lanjutan (`ChatFollowups`) tampil sebagai kartu baris di bawah
    jawaban terakhir, bukan chip.
  - Disclaimer **selalu terlihat** tepat di atas kotak tulis, teks utuh tanpa
    ellipsis; tidak bisa ditutup. Galat kirim tampil ringkas di atas composer
    dengan tombol Coba lagi; peringatan sinkronisasi memakai baris `cloud_off`.
  - Kotak tulis: **kartu `AppSurfaces.card` mengambang** dengan padding 12,
    `TextField` di dalam pil `surfaceVariant` (1–5 baris), tombol hapus teks
    48dp yang hanya muncul saat kolom terisi, dan tombol kirim bulat 48dp.
    Baris konteks di atasnya: "Untuk {nama} · {usia}" dan sisa kuota sebagai
    **pil tonal** berikon jam pasir + teks tabular; saat sisa kuota ≤ 3 pil
    berganti ke nada `accentContainer` + ikon peringatan (status tidak pernah
    hanya warna). Kuota hanya informasi tampilan; server tetap penentu dan
    input tidak dikunci saat kuota 0.
  - Safety card tetap kartu status (ikon + teks + warna). Setelah "Mengerti"
    kartu menyusut jadi baris "Panduan sudah dibaca", tidak hilang tanpa jejak.
  - Long-press pesan → sheet "Salin teks". Gulir otomatis hanya saat pengguna
    dekat dasar; tombol ke pesan terbaru muncul saat membaca ke atas dan
    **melebar menjadi pil berlabel "N pesan baru"** (hanya menghitung jawaban
    asisten yang belum terbaca) bila ada pesan masuk sementara pengguna masih
    di atas. Pil kembali menjadi ikon setelah pengguna di dasar. Konten
    dibatasi 720dp pada tablet.
- **Onboarding** (v2.4): 3 halaman geser. Top bar merek (`AppLogoMark` 40dp
  + nama app + "Lewati" target 48dp) → **stage ilustrasi full-bleed**
  (tinggi 50% area, `surfaceVariant`, sudut bawah `card`, ring + titik
  `accent`) → eyebrow pill `primaryContainer` → judul 26/32 w700 rata kiri →
  body 15/23 `textSecondary` → footer tetap: progress 3 segmen + "01 / 03",
  CTA 52dp, disclaimer 11/16. Satu halaman = satu cerita; teks tidak
  di tengah agar hierarki terbaca. Reduce-motion = lompat halaman.
- **Consent / persetujuan** (v2.4–v2.5): tanpa AppBar/back. Top bar merek + pil
  "Persetujuan" → **hero hijau** (`AppSurfaces.hero`) berisi ikon perisai,
  eyebrow, judul 24/30, intro → kartu **6 baris data** berikon (profil anak,
  foto profil (opsional), foto makanan, akses terbatas, kendali penuh, tanpa
  akun; divider hairline indent 68) → callout disclaimer `accentContainer` → **footer tetap** berisi
  checkbox (state terpilih `primaryContainer` + border `primary`), CTA 52dp
  (disabled sampai dicentang), dan hint penolakan. Checkbox + CTA tidak pernah
  butuh scroll. Error tampil di atas checkbox dengan `liveRegion`.
- **Guest-only, tanpa Auth Gate** (v3.8): setelah consent langsung Beranda.
  Tidak ada layar Masuk/Daftar/OTP/Google, tidak ada tombol "Lanjut sebagai
  tamu", dan tidak ada logo Google. Sesi anonim tetap ada di belakang layar
  untuk RLS/kuota AI, tetapi tidak pernah ditampilkan sebagai "akun".
  Data diberi tempat yang jelas: kartu `device-data-section` ringkas di tab
  Akun (ikon + judul + satu peringatan data hilang + tombol tonal
  **Cadangkan sekarang** + tombol "Hapus data"; badge "Tanpa akun" dan
  paragraf panjang dihapus, detail format JSON/Excel/CSV pindah ke sheet ekspor).
  Ekspor tabel tersedia sebagai Excel (`.xlsx`) satu berkas berisi beberapa
  sheet (Ringkasan, Profil Anak, Pengukuran Tumbuh, Catatan Makan, Riwayat
  Tanya Gizi, Persetujuan, Pemakaian AI) dengan lebar kolom menyesuaikan isi,
  header dibekukan, dan teks panjang dibungkus. CSV tetap tersedia sebagai
  satu berkas laporan teks; JSON tetap menyimpan data mentah lengkap.
  Beranda tidak lagi memuat
  strip `home-backup-strip` maupun tips `home-backup-tip`; semua aksi
  cadangan/hapus data hanya ada di kartu **Data kamu** pada tab Akun,
  tanpa duplikasi di **Privasi & data**.
  Semua ikon/chart punya `Semantics`; status tidak hanya mengandalkan warna;
  target sentuh ≥ 48dp; muat di 360dp @1.3 light/dark. Tidak ada gradien dan
  tidak ada `Colors.*` mentah.
- **Splash / opening** (v3.0): **satu layar bermerek** — splash sistem Android
  solid `#145C45` dengan ikon transparan (`splash_icon_transparent.xml`),
  lalu `OpeningScreen` memutar Lottie `assets/animations/cekgizi_opening.json`
  (1080×1080, 3 detik, latar konstan, **1× speed**, terpusat eksplisit)
  **+ suara khas `assets/audio/cek-gizi_audio.wav`** (volume 0,35, sekali,
  laju 1,5× agar sinkron; reduce-motion = bisu). Animasi selesai → langsung
  lanjut; backend berjalan di latar dan tidak menghalangi navigasi. Reduce
  motion dihormati; timeout pengaman 6 dtk; tidak ada logo ganda. Launcher
  icon Android dibuat dari `logo_cek-gizi.png`; logo di dalam app memakai
  `AppLogoMark`.

## 8a. Ganti anak & latar dekoratif halaman (v4.1)

- **Ganti anak hanya di Beranda.** `ChildIdentityPill` (dan `ChildSwitcherButton`)
  tidak dipasang di Makan, Resep, atau Tumbuh; tab-tab itu selalu memakai anak
  terpilih. Akun tetap punya chip anak sendiri (`AccountChildStrip`) karena di
  sanalah profil dikelola — itu bukan pemilih global. Alasan: satu tab satu
  tugas, dan header tab lain jadi lebih ringkas.
- **Latar dekoratif tipis** untuk semua halaman selain Beranda lewat
  `PageBackdrop` (`lib/shared/widgets/botanical_backdrop.dart`): dua bidang
  lingkaran datar (`primary` 0,05–0,08; `accent` 0,05–0,07) di sudut atas-kanan
  dan bawah-kiri, ditambah satu rumpun daun `_BotanicalPainter` alpha 0,07–0,10
  di kanan bawah. Beranda tetap memakai `BotanicalBackdrop` (lebih padat) karena
  ornamennya bagian dari hero.
  - Tanpa gradien, tanpa bayangan; semua ornamen `IgnorePointer` +
    `ExcludeSemantics`.
  - Ringkasan: Makan, Resep, Tumbuh, Akun, dan Tanya. Halaman pendek (mis.
    detail resep, form) tidak wajib — kontennya sudah padat.
  - Ornamen tidak boleh menutupi teks atau kontrol: alpha dijaga ≤ 0,10 dan
    hanya di area kosong pinggir.

## 9. Aksesibilitas (PRD §7.7)

- Tidak overflow di lebar 360dp pada text scale 1,3, light & dark
  (`test/features/layout_scale_test.dart`).
- Target sentuh ≥ 48dp; teks kontras ≥ 4,5:1. `WeekStrip` memakai sel 48dp
  dalam scroll horizontal (7 hari tidak muat di 360dp tanpa digeser).
- Setiap grafik/ikon punya `Semantics` (mis. ring: "3 dari 8 kelompok");
  `ZScoreTable` memberi label pembaca layar per baris (indeks + kategori +
  z-score).
- Status tidak pernah hanya warna.
- Hormati `MediaQuery.disableAnimations`.

## 10. Copywriting

- Semua teks di `AppStrings`; suara "kamu", hangat, tanpa menghakimi.
- Angka & tanggal memakai format Indonesia (`IdDateFormat`, koma desimal).
- Nama aplikasi selalu dari `AppConfig.appName`.

## 11. Resep photo-led (v3.3, detail v4.2)

- **Aset**: `assets/recipes/images/<id-resep>.jpg` (1280px, q82 progressive,
  EXIF/GPS dibuang, total 1,87 MB untuk 24 foto). Nama berkas = `id` di
  `recipes.json`. Sumber resolusi penuh tidak dibundel. Bila foto gagal dimuat,
  tampil fallback kolase logo kelompok — bukan kotak rusak.
- **Katalog**:
  - Kartu unggulan "Ide hari ini" di puncak, dipilih deterministik dari
    tanggal perangkat. Foto 16:10 di atas, lalu eyebrow hijau, judul
    `titleLarge` (maks. 3 baris), meta, dan chip. Resep yang sama tidak
    diulang di daftar bawah; unggulan tidak tampil saat mencari.
  - Kartu biasa memakai foto 16:9 penuh lebar di atas judul. Judul tidak
    dipaksa jadi satu baris. Meta `menit · jumlah kelompok` memakai `Wrap`.
  - Hasil dari beberapa rentang usia dikelompokkan; judul seksi memakai
    `titleMedium` + garis rambut. Bila hanya satu rentang, judul seksi
    dihilangkan karena chip filter di atas sudah menjelaskan.
  - Chip kelompok (maks. 3) memakai `AppSurfaces.sunken`; sisanya "+N".
    Pil usia memakai `primaryContainer`, protein hewani `accentContainer`.
- **Detail (v4.2, editorial hangat)**:
  - Layar penuh tanpa `AppBar`. Foto hero full-bleed (tinggi 0,86 × lebar,
    dijepit 220–360 dp) dengan sudut bawah `AppRadius.card` + tombol kembali
    bulat 48 dp mengambang (`recipe-detail-back`) berikon + tooltip
    "Kembali". **Teks tidak pernah ditaruh di atas foto** — kontras aman di
    light & dark tanpa scrim/gradien.
  - Di bawah foto, **judul editorial di atas latar** (bukan kartu putih yang
    menumpuk foto): eyebrow aksen + "Detail resep", judul `screenTitle`
    (maks. 4 baris), lalu satu strip fakta `AppSurfaces.sunken` berisi waktu,
    pil usia, dan pil protein hewani dalam `Wrap`.
  - Judul seksi berikon tonal 32 dp + jumlah item di kanan ("12 bahan",
    "3 langkah"). **Bahan**: hint, progres "$done dari $total bahan
    disiapkan" sebagai bar tipis + "Atur ulang" (muncul setelah ada centang),
    lalu satu kartu berisi baris ≥ 60 dp; kotak centang 24 dp berikon
    `check`, nama dicoret saat selesai, takaran di pil `sunken` rata kanan.
    Status hanya lokal, tidak disimpan/dikirim.
  - **Langkah memasak**: timeline bernomor (lingkaran tonal 28 dp + konektor
    hairline `outline`). **Catatan keamanan**: satu kartu dua baris (tekstur
    `primaryContainer`, alergen `accentContainer` saat ada peringatan, selain
    itu netral), selalu ikon + teks. Setelah itu status tinjauan lalu
    disclaimer.
  - Foto memakai `Hero` bertag `RecipeImage.heroTagFor(id)` dari kartu
    katalog → detail; `_goBack` memakai `pop()` dan jatuh ke `/recipes` bila
    tidak ada halaman sebelumnya.
- **Aksesibilitas**: foto bertanda `excludeFromSemantics`; kartu & checklist
  memiliki `Semantics` (button/checkbox + label lengkap). Semua penanda
  memakai ikon + teks, bukan warna saja.
