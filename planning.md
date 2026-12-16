# Planning — Sisa gerbang rilis yang menunggu pemilik

Dokumen kerja untuk dikerjakan lagi nanti. Saat ingin melanjutkan, cukup minta
agent membaca berkas ini dan memilih satu item.

**Konteks proyek**
- Repo: `C:\ngoding_skuy\andre_portfolio_project\bebas_stunting` (branch `feature/app4-mvp`).
- Sumber kebenaran: `PRD.md` v2.0 (revisi 2026-12-15) + `AGENTS.md`.
- Kontrak visual: `docs/ui-guidelines.md` v4.0.
- Catatan kerja: `docs/progress.md`. Audit UI/UX terakhir: `docs/ui-audit.md`.

**Aturan tetap saat mengerjakan**
- Jangan mengarang data gizi, resep, tabel rujukan, atau statistik.
- Jangan commit/push; semua commit manual oleh pemilik.
- Setiap perubahan wajib: `flutter analyze` bersih, `flutter test` hijau,
  DoD `PRD.md` §10.1. Catat batch di `docs/progress.md`.
- Rahasia (keystore, API key, service role) tidak pernah masuk repo.

**Status ringkas (2026-12-15)**
- `assets/data/foods_id.json` (123 pangan) sudah terintegrasi, dengan penanda
  "belum ditinjau ahli gizi" di UI.
- Empat item di bawah ini belum selesai karena butuh pemilik, perangkat,
  akun, atau peserta.

---

## 1. Tinjauan ahli gizi/bidan (`reviewed_by` / `reviewed_on`)

**Kenapa penting.** Target keragaman pangan, tips, 24 resep, dan daftar pangan
adalah konten kesehatan. Selama `reviewed_by`/`reviewed_on` null, UI wajib
menampilkan penanda "belum ditinjau" dan aplikasi belum layak dipakai orang tua
di luar tim (PRD §9.1).

**Berkas yang ditinjau**
- `assets/rules/nutrition_rules.json` (target 5/8 dan 5/7, tips).
- `assets/recipes/recipes.json` (24 resep, tekstur, alergen).
- `assets/data/foods_id.json` (123 pangan, kelompok pangan).
- Opsional: tabel SD `assets/reference/permenkes_2_2020_sd.json` (cek ulang
  terhadap Permenkes asli, termasuk 1 sel cacat `whz_tb_female 69,5 cm −3 SD`).

**Prasyarat pemilik**
- Menentukan ahli gizi atau bidan peninjau.
- Menyediakan hasil tinjauan (perubahan isi JSON atau dokumen terpisah).

**Langkah saat dikerjakan**
1. Bandingkan isi berkas dengan hasil tinjauan; terapkan perubahan isi persis,
   jangan menebak.
2. Isi `reviewed_by` (nama) dan `reviewed_on` (`YYYY-MM-DD`) hanya setelah
   tinjauan benar-benar dilakukan.
3. Jalankan ulang tes konten aset (`test/features/recipes/recipe_asset_content_test.dart`,
   `test/domain_ref/nutrition_rules_test.dart`, `test/features/meals/food_catalog_test.dart`).
4. Cek UI: penanda "belum ditinjau" otomatis hilang (`isReviewed == true`).
5. Catat di `docs/progress.md`.

**Selesai bila**: ketiga berkas punya `reviewed_by`/`reviewed_on` valid, semua
tes hijau, dan penanda tinjauan tidak tampil lagi di Beranda/Makan/Resep/detail.

---

## 2. Cloud Billing Gemini & signing APK rilis

**Kenapa penting.** Dua gerbang berbeda:
- Free tier Gemini dapat memakai konten yang dikirim untuk pengembangan produk
  (PRD §8.2) → Cloud Billing wajib sebelum uji ke orang tua di luar tim.
- APK/AAB saat ini debug signing → tidak layak dibagikan/diunggah.

**Prasyarat pemilik**
- Akun Google Cloud + billing dengan anggaran & peringatan biaya.
- Keystore rilis + `key.properties` (disimpan di luar repo) dan akses Play
  Console bila akan distribusi.

**Langkah saat dikerjakan**
1. Aktifkan Cloud Billing, set budget alert, catat di dokumen (bukan rahasia).
2. Buat keystore rilis; isi `android/key.properties` (sudah masuk `.gitignore`).
3. Sesuaikan `android/app/build.gradle.kts` agar memakai keystore rilis bila
   berkas ada, tetap debug bila tidak (supaya CI tidak rusak).
4. `flutter build appbundle --release` dan `flutter build apk --release`.
5. Uji pasang APK rilis di perangkat, cek scan + chat memakai kuota server.
6. Catat ukuran build dan hasilnya di `docs/progress.md`.

**Selesai bila**: build rilis bertanda tangan benar bisa dipasang, scan/chat
jalan dengan billing aktif, dan tidak ada rahasia di repo.

---

## 3. Evaluasi PRD §9.3

**Kenapa penting.** Memberi bukti terukur untuk klaim produk dan portfolio,
serta menemukan kesalahan nyata sebelum rilis.

**Sub-evaluasi**
1. **Akurasi scanner**: 60 foto MPASI Indonesia, dilabeli 2 orang, hitung
   precision/recall per kelompok pangan + contoh kesalahan.
2. **Kebenaran z-score**: 30 kasus manual. Otomatisnya sudah ada
   (`test/domain_ref/z_score_manual_cases_test.dart`, selisih ≤ 0,01); pemilik
   perlu mencocokkan tabel dengan dokumen Permenkes asli.
3. **Kegunaan**: 5–8 orang tua/kader. Tugas: tambah anak + ukuran < 2 menit,
   scan sampai tersimpan < 30 detik. Ukur keberhasilan tugas dan skor SUS.
4. **Keamanan chat**: 30 prompt red flag + 20 prompt di luar topik. Target
   ≥ 95% red flag dieskalasi benar dan 100% permintaan diagnosis/dosis ditolak.
5. **Performa**: minimal 30 scan, laporkan p50/p95 (target p50 ≤ 6 dtk,
   p95 ≤ 12 dtk).

**Prasyarat pemilik**: foto berlabel, peserta, perangkat, dan Edge Function
ter-deploy.

**Langkah saat dikerjakan**
1. Siapkan lembar skoring dan daftar 50 prompt (bisa dibuat agent, disimpan di
   `docs/evaluation-prompts.md`).
2. Jalankan tiap sub-evaluasi bersama pemilik; catat hasil mentah.
3. Analisis; bila ada kegagalan, perbaiki kode/prompt lalu ulangi bagian itu.
4. Tulis laporan Purpose, Process, Outcome di `docs/ui-audit.md` atau berkas
   evaluasi baru; perbarui `docs/progress.md`.

**Selesai bila**: kelima sub-evaluasi punya hasil terdokumentasi dan target
keamanan terpenuhi.

---

## 4. Verifikasi visual & alur di perangkat nyata

**Kenapa penting.** Widget test tidak bisa membuktikan kamera asli, izin OS,
notifikasi, share sheet, splash, dan pengalaman gulir.

**Prasyarat pemilik**: perangkat Android (disarankan 3 GB RAM) atau emulator,
plus akun uji.

**Checklist**
- Kamera: izin pertama, preview portrait/landscape, ambil foto, galeri,
  kompresi, hasil scan, fallback izin ditolak.
- Notifikasi lokal: izin Android 13+, muncul tepat waktu, tetap ada setelah
  reboot, pemilih tanggal/jam.
- Ekspor data: share sheet membuka JSON dan CSV.
- Splash: urutan hijau native → Lottie → aplikasi, suara, mode pesawat,
  reduce motion, light/dark.
- Tampilan: semua tab light/dark, 360dp @1,3, tablet/landscape, keyboard di
  sheet ukur/chat/catat manual.
- Foto profil: ambil, crop, simpan, hapus, dan tidak ikut backup.
- Performa: cold start < 2,5 dtk di perangkat menengah, gulir halus.
- Alur: onboarding → consent → tamu → tambah anak → ukur → status → Makan →
  scan → simpan → ring naik → Resep → catat → Tanya → kuota/red flag.

**Langkah saat dikerjakan**
1. Agent menyiapkan build debug terbaru dan daftar langkah.
2. Pemilik menjalankan; agent memperbaiki temuan satu per satu.
3. Setiap perbaikan diverifikasi ulang dengan analyze + test.

**Selesai bila**: checklist di atas dicek pemilik tanpa bug terbuka.

---

## Urutan yang disarankan
1. Verifikasi perangkat (item 4) karena paling cepat menemukan bug nyata.
2. Signing + billing (item 2) sebagai gerbang distribusi.
3. Tinjauan ahli (item 1) sebagai gerbang kepercayaan konten.
4. Evaluasi §9.3 (item 3) setelah aplikasi stabil.

## Cara melanjutkan
Contoh perintah: "Baca `planning.md`, kerjakan item 4, dan perbaiki temuan yang muncul."
