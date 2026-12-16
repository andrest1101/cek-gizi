# Checklist deploy & operasional (manual oleh pemilik)

Dokumen ini berisi langkah yang **tidak bisa dilakukan dari kode Flutter**. Semua
perintah di bawah dijalankan oleh pemilik proyek. Jangan menyimpan kunci/service
role di repo atau di berkas apa pun yang ikut ter-commit.

## 1. Pastikan skema & RLS terpasang

1. Di Supabase SQL Editor, jalankan migrasi sesuai urutan:
   - `supabase/migrations/20261111000001_schema.sql`
   - `20261111000002_rls.sql`
   - `20261111000003_quota.sql`
   - `20261111000004_grants.sql`
   - `20261110000005_delete_account.sql`
2. Pastikan **Anonymous Sign-Ins = ON** (Authentication → Providers).
3. Jalankan `supabase/tests/test_rls.sql`. Skrip ini ber-transaksi dan di-rollback;
   hasil lulus = semua notice `PASS`, tidak ada `ERROR`. Uji ulang setelah
   perubahan skema/RLS apa pun.

## 2. Deploy Edge Functions

Deploy lewat Dashboard (Windows tanpa CLI/Docker):
**Edge Functions → New function → nama persis → tempel isi `index.ts` → atur
Verify JWT → Deploy.**

| Fungsi | File | Verify JWT | Catatan |
|---|---|---|---|
| `analyze-meal` | `supabase/functions/analyze-meal/index.ts` | **ON** | Harus di-deploy ulang setelah refactor factory (Batch 10A) |
| `ask-nutrition` | `supabase/functions/ask-nutrition/index.ts` | **ON** | Sama, deploy ulang setelah Batch 10A |
| `delete-account` | `supabase/functions/delete-account/index.ts` | **ON** | Butuh migrasi `delete_account.sql` |
| `health` | `supabase/functions/health/index.ts` | **OFF** | Dipakai workflow keep-alive |

Variabel `SUPABASE_URL` dan `SERVICE_ROLE_KEY` disuntikkan otomatis oleh Supabase
ke Edge Function. Rahasia yang wajib diset lewat `supabase secrets set`:
`GEMINI_API_KEY` dan `GEMINI_MODEL`.

Uji cepat:

```powershell
curl.exe https://hvjqjjqgwpmpqnchnxts.supabase.co/functions/v1/health
```

Harus balas `{"status":"ok"}`.

## 3. Workflow GitHub Actions

- `.github/workflows/ci.yml`: analyze, test Flutter, test Deno — sudah aktif.
- `.github/workflows/keep-alive.yml`: cron tiap 3 hari memanggil `health`.
- `.github/workflows/backup.yml`: cron mingguan `supabase db dump` → storage privat.

Untuk backup, isi Repository Secrets: `DATABASE_URL`, `BACKUP_S3_URI`,
`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`. Bila belum lengkap,
job backup **skip dengan peringatan** dan tidak menggagalkan CI. Jangan pernah
memasukkan dump `.sql` ke repo.

## 4. Gerbang rilis (belum dipenuhi — status demo/portofolio)

Item ini sengaja diterima sebagai keterbatasan sadar untuk demo/portofolio dan
**wajib ditutup sebelum rilis publik / uji ke orang tua di luar tim**:

1. `assets/data/foods_id.json` (123 pangan) sudah tersedia dan terintegrasi
   (pencarian pangan mengisi nama + kelompok). `reviewed_by`/`reviewed_on`
   masih null, jadi UI menampilkan penanda belum ditinjau dan tinjauan ahli
   gizi/bidan tetap wajib sebelum rilis publik.
2. `reviewed_by` / `reviewed_on` di `nutrition_rules.json` dan `recipes.json`
   masih `null`. UI menampilkan penanda "belum ditinjau ahli gizi".
3. Cloud Billing Gemini belum diaktifkan (PRD §8.2). Uji hanya dengan foto
   makanan non-sensitif oleh tim sendiri.
4. APK rilis masih memakai **debug signing** (`android/app/build.gradle.kts`).
   Buat keystore rilis sebelum distribusi.
5. Evaluasi PRD §9.3 belum dijalankan: 60 foto berlabel 2 orang, SUS 5–8 orang
   tua, p50/p95 scan, 30 prompt red-flag + 20 prompt di luar topik.
6. Verifikasi perangkat tersisa: notifikasi setelah reboot / Android 13,
   share sheet ekspor, splash light/dark, mode pesawat, dark @1.3.
