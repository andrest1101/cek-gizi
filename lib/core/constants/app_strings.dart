import 'package:cekgizi/core/config/app_config.dart';

/// Semua copy UI terpusat di sini (Bahasa Indonesia, nada hangat dan
/// tidak menghakimi - PRD Â§7.6). Widget tidak boleh menulis string bebas.
abstract final class AppStrings {
  const AppStrings._();

  /// Disclaimer tetap (PRD Â§8.5) - wajib tampil di Tentang & onboarding.
  static const String disclaimer =
      '${AppConfig.appName} adalah alat bantu edukasi dan pemantauan. '
      'Hasilnya bukan diagnosis dan tidak menggantikan pemeriksaan tenaga '
      'kesehatan. Jika anak sakit atau kamu khawatir, hubungi Posyandu, '
      'puskesmas, atau dokter.';

  /// Label tombol coba lagi (PRD Â§6.9).
  static const String retry = 'Coba lagi';

  /// Judul umum kartu galat (PRD Â§6.9).
  static const String errorTitle = 'Ups, terjadi kesalahan';

  // â”€â”€ Umum â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const String actionEdit = 'Ubah';
  static const String actionDelete = 'Hapus';
  static const String actionCancel = 'Batal';
  static const String actionClose = 'Tutup';
  static const String skeletonLoading = 'Sedang memuat';
  static const String openingTagline = 'Temani tumbuh kembang si kecil';

  // â”€â”€ Onboarding â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const onboardingSkip = 'Lewati';
  static const onboardingError = 'Gagal menyimpan pilihanmu. Coba lagi.';
  static const onboardingNext = 'Selanjutnya';
  static const onboardingStart = 'Mulai';
  static const onboardingTitle1 = 'Foto piring, lihat isinya';
  static const onboardingBody1 =
      'Ambil foto makanan anak, lalu lihat kelompok pangan mana yang sudah dan '
      'belum tercapai hari ini.';
  static const onboardingTitle2 = 'Tumbuh dalam konteks';
  static const onboardingBody2 =
      'Pantau tinggi, berat, dan status pertumbuhan menurut Permenkes 2/2020, '
      'dengan bahasa yang tenang dan jelas.';
  static const onboardingTitle3 = 'Pendamping, bukan dokter';
  static const onboardingEyebrow1 = 'KENALI MAKAN HARIAN';
  static const onboardingEyebrow2 = 'PANTAU PERTUMBUHAN';
  static const onboardingEyebrow3 = 'EDUKASI YANG AMAN';
  static String onboardingStep(int page, int total) =>
      '${page.toString().padLeft(2, '0')} / ${total.toString().padLeft(2, '0')}';
  static const onboardingBody3 =
      '${AppConfig.appName} memberi edukasi, bukan diagnosis. Untuk kekhawatiran '
      'kesehatan, hubungi Posyandu, puskesmas, atau dokter.';
  static String onboardingPageSemantics(int page, int total) =>
      'Halaman $page dari $total';

  // â”€â”€ Consent (PRD Â§8.3) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const consentTitle = 'Sebelum mulai, baca ini dulu';
  static const consentIntro =
      '${AppConfig.appName} membantu memantau tumbuh kembang dan gizi balita '
      'kamu. Kami hanya menyimpan yang kamu izinkan, tidak lebih.';
  static const consentBullets = <String>[
    'Data yang tersimpan: nama panggilan, tanggal lahir, jenis kelamin, berat, tinggi, dan catatan perkembangannya.',
    'Foto makanan dikirim hanya untuk dikenali oleh AI dan dihapus setelah dianalisis. Foto tidak disimpan.',
    'Data ini tersimpan di perangkat kamu dan diakses dengan sesi privat '
        '(pengamanan tingkat baris di server). Tidak perlu akun atau email.',
    'Kamu bisa mengekspor data sebagai cadangan, menghapus riwayat chat, '
        'atau menghapus seluruh data kapan pun di Pengaturan.',
    'Bila aplikasi dihapus dari perangkat, data yang tersimpan ikut hilang '
        'dan tidak bisa dipulihkan. Simpan cadangan bila perlu.',
  ];
  static const consentAgreeLabel =
      'Saya setuju data anak saya disimpan untuk tujuan pemantauan dan edukasi.';
  static const consentSubmit = 'Setuju dan lanjutkan';
  static const consentDeclineHint =
      'Tanpa persetujuan, ${AppConfig.appName} tidak bisa dipakai.';
  static const consentPrivacySemantics = 'Privasi data anak';
  static const consentDataTitle = 'Yang kami simpan dan jaga';
  static const consentDisclaimerTitle = 'Perlu kamu tahu';
  static const consentError =
      'Persetujuan belum tersimpan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const consentSessionError =
      'Sesi belum siap. Tunggu sebentar, lalu coba lagi.';
  static const consentEyebrow = 'PERSETUJUAN & PRIVASI';
  static const consentStepLabel = 'Persetujuan';
  static const consentDataItems = <({String title, String body})>[
    (
      title: 'Profil anak',
      body:
          'Nama panggilan, tanggal lahir, jenis kelamin, berat, tinggi, dan '
          'catatan perkembangannya.',
    ),
    (
      title: 'Foto profil (opsional)',
      body:
          'Hanya tersimpan di perangkat ini dan tidak pernah diunggah ke '
          'server maupun AI.',
    ),
    (
      title: 'Foto makanan',
      body:
          'Dikirim hanya untuk dikenali AI, lalu dihapus setelah dianalisis. '
          'Foto tidak disimpan.',
    ),
    (
      title: 'Akses terbatas',
      body:
          'Hanya kamu yang bisa mengakses data ini lewat pengamanan tingkat '
          'baris di server.',
    ),
    (
      title: 'Kendali penuh',
      body:
          'Ekspor data sebagai cadangan, hapus riwayat chat, atau hapus '
          'seluruh data kapan pun di Pengaturan.',
    ),
    (
      title: 'Tidak perlu akun',
      body:
          'Cukup buka aplikasi. Bila aplikasi dihapus, data ikut hilang '
          'kecuali kamu sudah menyimpan cadangan.',
    ),
  ];

  // â”€â”€ Anak (profil) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const childAddTitle = 'Tambah anak';
  static const childEditTitle = 'Ubah data anak';
  static const childNicknameLabel = 'Nama panggilan';
  static const childNicknameHint = 'Mis. Siti, Arka, Bila';
  static const childBirthDateLabel = 'Tanggal lahir';
  static const childSexLabel = 'Jenis kelamin';
  static const childSexMale = 'Laki-laki';
  static const childSexFemale = 'Perempuan';
  static const childAvatarLabel = 'Avatar';
  static const childDetailsSectionTitle = 'Data anak';
  static const childAvatarHint =
      'Avatar mengikuti jenis kelamin. Kamu bisa menambahkan foto sendiri.';
  static const childPhotoTitle = 'Foto profil';
  static const childPhotoHint =
      'Opsional. Foto hanya tersimpan di perangkat ini dan tidak pernah '
      'diunggah.';
  static const childPhotoTake = 'Ambil foto';
  static const childPhotoGallery = 'Galeri';
  static const childPhotoRemove = 'Hapus foto';
  static const childPhotoProcessing = 'Menyiapkan foto…';
  static const childPhotoError = 'Foto tidak bisa dipakai. Coba foto lain.';
  static const childPhotoPermissionError =
      'Izin kamera atau galeri belum diberikan. Aktifkan dulu di pengaturan '
      'HP kamu.';
  static const childPhotoSaveError =
      'Data anak tersimpan, tetapi foto gagal disimpan. Coba lagi dari '
      'halaman Ubah data anak.';
  static const childPhotoRemoveTitle = 'Hapus foto profil?';
  static const childPhotoRemoveBody =
      'Foto akan dihapus dari perangkat ini dan avatar ilustrasi dipakai lagi.';
  static String childPhotoPreviewSemantics(String label) =>
      'Pratinjau foto profil $label';
  static const childPhotoAddSemantics = 'Tambah atau ganti foto profil';
  static const childPhotoAdjust = 'Atur foto';
  static const childPhotoCropTitle = 'Atur foto profil';
  static const childPhotoCropHint =
      'Geser dan cubit foto agar bagian yang kamu mau berada di dalam '
      'lingkaran.';
  static const childPhotoCropUse = 'Pakai foto';
  static const childPhotoCropReset = 'Atur ulang';
  static const childPhotoCropZoomIn = 'Perbesar';
  static const childPhotoCropZoomOut = 'Perkecil';
  static const childPhotoCropCancel = 'Batal';
  static const childPhotoCropError = 'Foto tidak bisa diproses. Coba lagi.';
  static const childPhotoCropGuideSemantics =
      'Area foto profil berbentuk lingkaran';
  static const childPhotoViewerTitle = 'Foto profil';
  static const childPhotoViewerAdjust = 'Atur';
  static const childPhotoViewerRemove = 'Hapus';
  static const childPhotoViewerDone = 'Selesai';
  static const childPhotoViewerEmptyHint =
      'Belum ada foto. Tambahkan dari form data anak.';
  static String childPhotoViewerSemantics(String name) =>
      'Foto profil $name. Ketuk untuk mengatur atau menghapus.';
  static String childAvatarDefaultSemantics(String sexLabel) =>
      'Avatar ilustrasi $sexLabel';
  static const childSave = 'Simpan';
  static const childDelete = 'Hapus';
  static const childDeleteTitle = 'Hapus data anak?';
  static const childDeleteBody =
      'Data anak beserta seluruh pengukurannya akan dihapus permanen. '
      'Tindakan ini tidak bisa dibatalkan.';
  static const childDeleteConfirm = 'Hapus';
  static const childDeleteCancel = 'Batal';
  static const childDeleteError =
      'Gagal menghapus data anak. Periksa koneksi lalu coba lagi.';
  static const childDeleted = 'Data anak dihapus.';
  static const childListTitle = 'Anak saya';
  static const childMaxReached = 'Maksimal 5 anak per akun.';
  static const childEmptyTitle = 'Belum ada anak terdaftar';
  static const childEmptyBody =
      'Tambahkan anak pertama. Cukup nama panggilan, tanggal lahir, dan jenis kelamin.';
  static const childEmptyCta = 'Tambah anak';
  static const childAgeYears = 'tahun';
  static const childAgeMonths = 'bulan';
  static const childSelectedBadge = 'Sedang dipilih';
  static const childOptionsTooltip = 'Opsi anak';
  static const childManageHint =
      'Ketuk kartu untuk memilih anak yang tampil di Beranda.';
  static const childListLoadError =
      'Gagal memuat data anak. Periksa koneksi internet kamu, lalu coba lagi.';
  static const childBirthDateHint = 'Usia 0 sampai 60 bulan.';
  static const childNicknameMaxLength = 'Maksimal 30 karakter.';
  static const childSaveError =
      'Gagal menyimpan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const childNotFound = 'Anak tidak ditemukan.';

  // â”€â”€ Tumbuh â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const growthTitle = 'Tumbuh';
  static const growthSubtitle =
      'Pantau berat, tinggi, dan status gizi anak menurut Permenkes 2/2020.';
  static const growthAddMeasurement = 'Tambah ukuran';
  static const growthTabLengthHeightShort = 'Tinggi';
  static const growthTabWeightShort = 'Berat';
  static const growthTabWeightHeightShort = 'BB/TB';
  static const growthTabLengthHeightSemantics =
      'Grafik tinggi badan menurut umur';
  static const growthTabWeightSemantics = 'Grafik berat badan menurut umur';
  static const growthTabWeightHeightSemantics =
      'Grafik berat badan menurut panjang atau tinggi badan';
  static const growthHistoryTitle = 'Riwayat pengukuran';
  static const growthChartTitle = 'Grafik pertumbuhan';
  static const growthChartHintCaption =
      'Ketuk titik untuk detail · Tabel rujukan: Permenkes 2/2020';
  static const growthChartSdUpperPos3 = '+3 SD';
  static const growthChartSdUpperPos1 = '+1 SD';
  static const growthChartSdLower = '-2 SD';
  static const growthChartSdMedian = 'Median';
  static const growthAxisXAge = 'Usia (bulan)';
  static const growthAxisXHeight = 'Panjang/tinggi badan (cm)';
  static const growthAxisYHeight = 'Tinggi badan (cm)';
  static const growthAxisYWeight = 'Berat badan (kg)';
  static const growthPointTitle = 'Detail ukuran';
  static const growthPointDate = 'Tanggal';
  static const growthPointAge = 'Usia';
  static const growthPointValue = 'Nilai';
  static const growthPointZScore = 'z-score';
  static const growthPointMedianAbove = 'di atas median';
  static const growthPointMedianBelow = 'di bawah median';
  static const growthPointMedianEqual = 'sesuai median';
  static String growthPointAgeValue(int months) => '$months bulan';
  static const growthTrendHint =
      'Belum cukup data untuk melihat tren. Tambah satu ukuran lagi.';
  static const growthLegendBand = 'Pita: rentang normal dan perlu perhatian';
  static const growthLegendChild = 'Titik hijau: ukuran anak';
  static const growthChartReadingTitle = 'Bacaan grafik';
  static const growthDetailOpenSemantics = 'Buka detail pengukuran';
  static const growthDetailCloseSemantics = 'Tutup detail pengukuran';
  static const growthLatestWeight = 'Berat terakhir';
  static const growthLatestHeight = 'Tinggi terakhir';
  static const growthDeltaSame = 'Sama dengan ukur lalu';
  static const growthDeltaSince = 'sejak ukur terakhir';
  static const growthHistoryEmpty = 'Belum ada riwayat pengukuran.';
  static const growthLoadError =
      'Gagal memuat pengukuran. Periksa koneksi internet kamu, lalu coba lagi.';
  static const growthReferenceError =
      'Tabel rujukan belum bisa dimuat. Periksa koneksi, lalu coba lagi.';
  static const growthNoChildTitle = 'Belum ada anak';
  static const growthNoChildBody =
      'Tambahkan profil anak dulu untuk mulai memantau pertumbuhan.';
  static const growthNoChildCta = 'Tambah anak';
  static const growthEditTitle = 'Ubah pengukuran';
  static const growthSheetHint =
      'Catat hasil ukur di Posyandu atau timbangan rumah.';
  static const growthDateLocked = 'Tanggal ukur tidak bisa diubah.';
  static const growthOptionsTooltip = 'Opsi pengukuran';
  static const growthDeleteTitle = 'Hapus pengukuran?';
  static const growthDeleteBody = 'Pengukuran ini akan dihapus permanen.';
  static const growthDeleteError =
      'Gagal menghapus pengukuran. Periksa koneksi lalu coba lagi.';
  static const growthDeleted = 'Pengukuran dihapus.';
  static const growthViewChart = 'Lihat di grafik';
  static const growthMeasureWeight = 'Berat (kg)';
  static const growthMeasureHeightLength = 'Panjang/tinggi (cm)';
  static const growthMeasureDate = 'Tanggal ukur';
  static const growthMeasureMode = 'Cara ukur';
  static const growthMeasureModeLying = 'Terlentang';
  static const growthMeasureModeStanding = 'Berdiri';
  static const growthMeasureModeLyingSemantics = 'Diukur terlentang (baring)';
  static const growthMeasureModeStandingSemantics = 'Diukur berdiri';
  static const growthMeasureNote = 'Catatan (opsional)';
  static const growthMeasureSave = 'Simpan pengukuran';
  static const growthMeasureSaved = 'Pengukuran tersimpan';
  static const growthNoteMaxLength = 200;
  static const growthNoMeasurementsTitle = 'Belum ada pengukuran';
  static const growthNoMeasurementsBody =
      'Ukur berat dan panjang/tinggi anak untuk melihat grafik dan statusnya.';
  static const growthNoMeasurementsCta = 'Tambah ukuran pertama';
  static const growthEyebrow = 'TUMBUH';
  static const growthHeaderTitle = 'Tumbuh Kembang';
  static String growthBannerTitle(String name) => 'Pantau tumbuh kembang $name';
  static const growthBannerBody =
      'Catat ukuran rutin agar arah tumbuh anak terlihat.';
  static const growthBannerDateLabel = 'Ukur terakhir';
  static const growthBannerTrendOk = 'Tren stabil';
  static const growthBannerTrendAttention = 'Berat turun dari ukur sebelumnya';
  static const growthBannerTrendInsufficient = 'Butuh satu ukuran lagi';
  static const growthLatestCardTitle = 'Pengukuran terakhir';
  static const growthLatestValueSemantics = 'Nilai terakhir pada grafik';

  // ── Kesimpulan tumbuh (deterministik dari data & aturan, bukan AI) ──
  static const growthConclusionTitle = 'Kesimpulan tumbuh';
  static const growthConclusionGoodTitle = 'Tumbuh baik';
  static const growthConclusionGoodBody =
      'Ukuran terakhir berada dalam rentang normal dan arah pertumbuhan '
      'terpantau baik. Lanjutkan pemantauan rutin di Posyandu.';
  static const growthConclusionWatchTitle = 'Perlu perhatian';
  static const growthConclusionAlertTitle = 'Perlu diperiksa';
  static const growthConclusionInsufficientTitle = 'Belum cukup data';
  static const growthConclusionInsufficientBody =
      'Baru ada satu pengukuran. Tambah satu ukuran lagi untuk melihat arah '
      'pertumbuhan.';
  static const growthConclusionTrendWeightDrop =
      'Berat badan turun dibanding pengukuran sebelumnya. Konsultasikan ke '
      'Posyandu atau puskesmas.';
  static const growthConclusionTrendHazWorsened =
      'Kategori tinggi menurut usia menurun dibanding pengukuran sebelumnya. '
      'Konsultasikan ke Posyandu atau puskesmas.';
  static const growthConclusionTrendGeneric =
      'Ada perubahan pertumbuhan yang perlu dipantau. Konsultasikan ke '
      'Posyandu atau puskesmas.';
  static const growthConclusionFactTrendOk = 'Arah pertumbuhan terpantau baik.';
  static const growthConclusionFactTrendAttention =
      'Arah pertumbuhan perlu dipantau.';
  static const growthConclusionFactTrendInsufficient =
      'Butuh satu ukuran lagi untuk menilai tren.';
  static String growthConclusionFactsNormal(int normal, int total) =>
      '$normal dari $total ukuran dalam rentang normal.';

  // â”€â”€ Validasi ukur (PRD Â§5.1 skema: 1â€“30 kg, 35â€“130 cm, 0â€“60 bln) â”€â”€
  static const validationWeightRange = 'Berat harus antara 1 dan 30 kg.';
  static const validationHeightRange =
      'Panjang/tinggi harus antara 35 dan 130 cm.';
  static const validationDateFuture = 'Tanggal ukur tidak boleh di masa depan.';
  static const validationDateBeforeBirth =
      'Tanggal ukur tidak boleh sebelum anak lahir.';
  static const validationAgeRange =
      'Usia saat ukur di luar 0 sampai 60 bulan. Remaja tidak bisa dipantau aplikasi ini.';
  static const validationDuplicateDate =
      'Sudah ada pengukuran pada tanggal ini. Ubah atau hapus dulu yang lama.';
  static const validationRequired = 'Wajib diisi.';

  // â”€â”€ Status ramah (PRD Â§3.9 + Â§3.5) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const statusNormalTitle = 'Sesuai umur';
  static const statusNormalBody =
      'Pertumbuhan anak sejalan dengan standar untuk umurnya.';
  static const statusNormalAction = 'Lanjut ukur bulan depan';
  static const statusBelowTitle = 'Di bawah rata-rata';
  static const statusBelowBody =
      'Angkanya di bawah rata-rata untuk umurnya. Ini bukan diagnosis.';
  static const statusBelowAction = 'Periksakan ke Posyandu atau puskesmas';
  static const statusAlertTitle = 'Perlu diperiksa segera';
  static const statusAlertBody =
      'Sebaiknya anak diperiksa tenaga kesehatan dalam waktu dekat.';
  static const statusAlertAction = 'Hubungi Posyandu/puskesmas';
  static const statusAboveTitle = 'Di atas rata-rata';
  static const statusAboveBody = 'Angkanya di atas rata-rata untuk umurnya.';
  static const statusAboveAction = 'Konsultasikan pola makan';
  static const statusOutOfRangeTitle = 'Periksa kembali';
  static const statusOutOfRangeBody =
      'Angka ini tampak tidak biasa. Periksa kembali berat dan panjang/tinggi '
      'yang kamu masukkan.';
  static const statusDetailTitle = 'Detail angka';
  static const statusDetailZScore = 'Skor z';
  static const statusDetailCategory = 'Kategori resmi';
  static const statusDetailDate = 'Tanggal ukur';
  static const statusDetailFootnote =
      'Skor z dihitung dari tabel Permenkes 2/2020.';
  static const statusViewDetail = 'Lihat detail';
  static const statusCardTitle = 'Status pertumbuhan';
  static const statusTrendNeedsAttention =
      'Berat turun dibanding pengukuran sebelumnya. Sebaiknya periksakan.';
  static const statusTrendTracked = 'Tren sesuai. Lanjutkan pemantauan rutin.';
  static const statusAddFirst = 'Tambah ukuran';

  // â”€â”€ Piring Hari Ini (PRD Â§3.7, Â§6.3) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const piringTitle = 'Piring Hari Ini';
  static const piringEmpty = 'Belum ada catatan makan hari ini.';
  static const piringAnimalProteinMissing =
      'Belum ada protein hewani hari ini.';
  static const piringAnimalProteinPresent =
      'Protein hewani sudah ada hari ini.';
  static const piringLegendAnimal = 'Busur oranye menandai protein hewani.';
  static const piringTargetReached = 'Keragaman pangan hari ini tercapai';
  static const piringGroupsLabel = 'kelompok';
  static const piringLegendMissing = 'Belum tercatat';
  static const piringLegendMet = 'Tercatat';
  static const piringLegendSemantics = 'Kelompok pangan';
  static const piringCta = 'Catat makanan';
  static const piringUnreviewedCaption =
      'Aturan keragaman pangan belum ditinjau ahli gizi.';
  static const piringNoProfile =
      'Target keragaman belum tersedia untuk usia ini. Tetap catat kelompok yang dimakan.';
  static const tipTitle = 'Tips hari ini';
  static const tipsAction = 'Catat sekarang';
  static const asiExclusiveTitle = 'Bayi di bawah 6 bulan';
  static const asiExclusiveBody =
      'ASI eksklusif adalah yang terbaik untuk usia ini. Setelah usia 6 bulan, '
      'diversifikasi pangan bisa dimulai dengan pendampingan bidan atau ahli gizi.';
  static String piringGroupsMetSemantics(int met, int total) =>
      'Keragaman pangan hari ini: $met dari $total kelompok terisi.';
  static String piringTargetNote(
    int target, {
    required bool breastMilkNotCounted,
  }) => breastMilkNotCounted
      ? 'Target hari ini: $target kelompok (ASI tidak dihitung).'
      : 'Target hari ini: $target kelompok.';
  static const heroAsiCta = 'Catat ASI';

  // â”€â”€ Kelompok pangan (PRD Â§3.7) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const groupGrainsTubersShort = 'Makanan pokok';
  static const groupLegumesNutsShort = 'Tempe & kacang';
  static const groupDairyShort = 'Susu & olahan';
  static const groupFleshShort = 'Lauk hewani';
  static const groupEggsShort = 'Telur';
  static const groupVitAFruitVegShort = 'Buah/sayur vit A';
  static const groupOtherFruitVegShort = 'Buah/sayur lain';
  static const groupGrainsTubers = 'Makanan pokok';
  static const groupGrainsTubersExamples = 'Nasi, bubur, kentang, ubi';
  static const groupLegumesNuts = 'Kacang dan biji-bijian';
  static const groupLegumesNutsExamples = 'Tahu, tempe, kacang hijau';
  static const groupDairy = 'Susu dan olahannya';
  static const groupDairyExamples = 'Susu, yogurt, keju';
  static const groupFlesh = 'Daging, ikan, unggas, hati';
  static const groupFleshExamples = 'Ikan kembung, hati ayam, daging';
  static const groupEggs = 'Telur';
  static const groupEggsExamples = 'Telur rebus, orak-arik';
  static const groupVitAFruitVeg = 'Buah & sayur vitamin A';
  static const groupVitAFruitVegExamples =
      'Wortel, labu, bayam, pepaya, mangga';
  static const groupOtherFruitVeg = 'Buah & sayur lainnya';
  static const groupOtherFruitVegExamples = 'Pisang, apel, kol, buncis';

  /// Label kelompok menurut kode resmi PRD Â§3.7 (dipakai tips & aksi).
  static String groupLabel(String code) => switch (code) {
    'breast_milk' => 'ASI',
    'grains_tubers' => groupGrainsTubers,
    'legumes_nuts' => groupLegumesNuts,
    'dairy' => groupDairy,
    'flesh' => groupFlesh,
    'eggs' => groupEggs,
    'vit_a_fruit_veg' => groupVitAFruitVeg,
    'other_fruit_veg' => groupOtherFruitVeg,
    _ => code,
  };

  /// Label pendek untuk tombol aksi (muat di 360dp).
  static String groupShortLabel(String code) => switch (code) {
    'breast_milk' => 'ASI',
    'grains_tubers' => groupGrainsTubersShort,
    'legumes_nuts' => groupLegumesNutsShort,
    'dairy' => groupDairyShort,
    'flesh' => groupFleshShort,
    'eggs' => groupEggsShort,
    'vit_a_fruit_veg' => groupVitAFruitVegShort,
    'other_fruit_veg' => groupOtherFruitVegShort,
    _ => code,
  };

  /// Contoh makanan untuk satu kelompok (baris bantuan di checklist).
  static String groupExamples(String code) => switch (code) {
    'breast_milk' => 'Cukup satu tanda untuk hari ini',
    'grains_tubers' => groupGrainsTubersExamples,
    'legumes_nuts' => groupLegumesNutsExamples,
    'dairy' => groupDairyExamples,
    'flesh' => groupFleshExamples,
    'eggs' => groupEggsExamples,
    'vit_a_fruit_veg' => groupVitAFruitVegExamples,
    'other_fruit_veg' => groupOtherFruitVegExamples,
    _ => '',
  };

  // â”€â”€ Makan (PRD Â§6.4) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const makanTitle = 'Makan';
  static const makanSubtitle =
      'Catat apa yang anak makan hari ini. Porsi tidak dinilai.';
  static const homeSubtitle = 'Catatan kecil untuk mendampingi tumbuh kembang.';
  static const makanCaptureAction = 'Foto makanan';
  static const makanManualAction = 'Catat manual';
  static const homeGrowthAction = 'Lihat perkembangan';
  static const homePortraitFallbackSemantics =
      'Foto ilustrasi anak sedang makan';
  static const homeDecorativeHeartSemantics = 'Dekorasi hati';
  static const homeDecorativeLeafSemantics = 'Dekorasi daun';
  static const capturePanelCtaLabel = 'Foto makanan';
  static const capturePanelManualLabel = 'Catat manual';

  // Segment Hari ini / Riwayat.
  static const makanSectionToday = 'Hari ini';
  static const makanSectionHistory = 'Riwayat';
  static const makanSectionTodaySemantics = 'Catatan makan hari ini';
  static const makanSectionHistorySemantics =
      'Riwayat catatan makan 30 hari terakhir';

  // ASI.
  static const makanAsiToday = 'ASI hari ini';
  static const makanAsiSubtitle = 'Cukup satu tanda untuk hari ini.';
  static const makanAsiSecondaryNote =
      'Boleh dicatat, tidak dihitung di usia ini.';
  static const makanAsiLogged = 'ASI tercatat hari ini';
  static const makanAsiLoggedFeedback = 'ASI hari ini tercatat.';
  static const makanAsiRemovedFeedback = 'Catatan ASI hari ini dihapus.';

  // Checklist kelompok pangan.
  static const makanGridTitle = 'Catat yang sudah dimakan';
  static const makanGridHint =
      'Ketuk satu kelompok, catatan langsung tersimpan. Ketuk lagi untuk '
      'menghapus.';
  static const makanChecklistActionLog = 'Catat';
  static const makanChecklistActionRemove = 'Hapus';
  static const makanChecklistCounted = 'Tercatat';
  static const makanChecklistUncounted = 'Belum tercatat';
  static const makanChecklistOptional = 'Tidak dihitung di usia ini';
  static String makanChecklistSemantics(
    String label,
    String examples,
    bool logged,
  ) => logged
      ? '$label, sudah tercatat. $examples'
      : '$label, belum tercatat. $examples';
  static String makanChecklistActionSemantics(String label, bool logged) =>
      logged ? 'Hapus catatan $label' : 'Catat $label';
  static String makanChecklistCountSemantics(int met, int total) =>
      '$met dari $total kelompok tercatat hari ini.';

  // Composer "Catat satu kali makan".
  static const makanComposerCta = 'Catat makan';
  static const makanComposerHint =
      'Untuk satu piring yang berisi beberapa kelompok sekaligus.';
  static const catatMakanTitle = 'Catat satu kali makan';
  static const catatMakanSubtitle =
      'Pilih waktu makan dan kelompok yang ada di piring.';
  static const catatMakanMealTypeLabel = 'Waktu makan';
  static const catatMakanGroupsLabel = 'Kelompok yang dimakan';
  static const catatMakanGroupsHint =
      'Pilih minimal satu. Boleh lebih dari satu.';
  static const catatMakanPortionLabel = 'Porsi (opsional)';
  static const catatMakanPortionHint =
      'Porsi hanya catatan kamu, bukan penilaian.';
  static const catatMakanSave = 'Simpan catatan';
  static const catatMakanSaved = 'Catatan makan tersimpan.';
  static const catatMakanEmptyGroups = 'Pilih minimal satu kelompok dulu.';
  static const catatMakanError =
      'Gagal menyimpan catatan. Periksa koneksi internet kamu, lalu coba lagi.';
  static String catatMakanSelectedCount(int count) => '$count kelompok dipilih';

  // Diary hari ini.
  static const makanDiaryTodayTitle = 'Catatan hari ini';
  static const makanDiaryEmpty =
      'Belum ada catatan hari ini. Ketuk kelompok di atas untuk mulai.';
  static const makanTimelineHint =
      'Geser catatan ke kiri atau ketuk ikon hapus untuk membuangnya.';
  static const makanDeleteLog = 'Hapus catatan';
  static const makanLogDeleted = 'Catatan dihapus.';
  static const makanUndoAction = 'Urungkan';
  static String makanLogAdded(String label) => '$label ditambahkan ke catatan.';
  static String makanGroupAlreadyLogged(String label) =>
      '$label sudah tercatat hari ini.';
  static const makanGroupInCombinedLog =
      'Kelompok ini tercatat dalam catatan gabungan. Hapus lewat daftar '
      'catatan hari ini.';
  static String makanGroupLogSemantics(String label) => 'Catat $label';
  static String makanGroupLoggedSemantics(String label) =>
      '$label, sudah tercatat hari ini';
  static String makanDayToggleSemantics(String day, int met, int total) =>
      '$day, $met dari $total kelompok. Ketuk untuk membuka catatan.';
  static String makanTodayProgress(int met, int total) =>
      '$met dari $total kelompok';
  static String makanTodayProgressSuffix(int total) => 'dari $total kelompok';
  static const makanToday = 'Hari ini';
  static const mealBreakfast = 'Sarapan';
  static const mealLunch = 'Siang';
  static const mealDinner = 'Malam';
  static const mealSnack = 'Camilan';
  static const makanYesterday = 'Kemarin';
  static const makanLoadError =
      'Gagal memuat catatan makan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const makanSaveError =
      'Gagal menyimpan catatan. Periksa koneksi internet kamu, lalu coba lagi.';

  // Riwayat makan.
  static const makanHistoryTitle = 'Riwayat makan';
  static const makanHistorySubtitle =
      'Lihat catatan 30 hari terakhir anak kamu.';
  static const makanHistoryLoadError =
      'Gagal memuat riwayat makan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const makanHistoryEmptyTitle = 'Belum ada catatan';
  static const makanHistoryEmptyBody =
      'Mulai catat makan hari ini. Riwayat akan muncul di sini.';
  static const makanHistoryEmptyCta = 'Catat makan hari ini';
  static const makanHistoryDayEmpty = 'Tidak ada catatan pada hari ini.';
  static const makanHistoryDayOutsideWindow =
      'Tanggal ini di luar 30 hari terakhir, jadi belum ada catatan yang '
      'bisa ditampilkan.';
  static const makanHistoryUnavailable =
      'Riwayat belum bisa ditampilkan. Coba muat ulang.';
  static const makanHistoryWindowNote =
      'Riwayat yang tersedia: 30 hari terakhir.';
  static const makanHistorySummaryTitle = 'Ringkasan makan';
  static const makanHistoryRange7 = '7 hari';
  static const makanHistoryRange30 = '30 hari';
  static const makanHistoryRange7Semantics =
      'Tampilkan ringkasan 7 hari terakhir';
  static const makanHistoryRange30Semantics =
      'Tampilkan ringkasan 30 hari terakhir';
  static const makanHistoryCalendarTitle = 'Pilih tanggal';
  static const makanHistoryCalendarHint =
      'Ketuk tanggal untuk melihat catatannya.';
  static const makanHistoryPrevMonth = 'Bulan sebelumnya';
  static const makanHistoryNextMonth = 'Bulan berikutnya';
  static String makanHistoryDaysWithLogs(int logged, int total) =>
      '$logged dari $total hari ada catatan';
  static String makanHistoryTargetDays(int days) =>
      '$days hari mencapai target';
  static String makanHistoryAnimalDays(int days) =>
      '$days hari ada protein hewani';
  static String makanHistoryDaySemantics(
    String day,
    int met,
    int total,
    bool hasLogs, {
    bool reached = false,
  }) {
    if (!hasLogs) return '$day, belum ada catatan.';
    final suffix = reached ? ' Target tercapai.' : '';
    return '$day, $met dari $total kelompok.$suffix '
        'Ketuk untuk melihat catatan.';
  }

  static String makanHistoryDayProgress(int met, int total) =>
      '$met dari $total kelompok';
  static const makanHistoryLegendLogged = 'Ada catatan';
  static const makanHistoryLegendReached = 'Target tercapai';
  static const makanWeekRecapTitle = 'Rekap 7 hari';
  static String makanWeekRecapLogged(int days, int total) =>
      '$days dari $total hari ada catatan';
  static String makanWeekRecapTarget(int reached, int evaluated) =>
      '$reached dari $evaluated hari mencapai target';
  static String makanWeekRecapAnimal(int days) =>
      '$days hari ada protein hewani';
  static String makanWeekRecapMostMissed(String group, int days) =>
      'Paling sering belum terisi: $group ($days hari).';
  static const makanWeekRecapMostMissedEmpty =
      'Semua kelompok pangan sudah terisi di hari yang tercatat.';
  static const makanWeekRecapNoTarget =
      'Target kelompok belum tersedia untuk usia ini.';

  // Info "Cara kerja Piring Hari Ini".
  static const piringInfoOpen = 'Cara kerja';
  static const piringInfoOpenSemantics = 'Cara kerja Piring Hari Ini';
  static const piringInfoTitle = 'Cara kerja Piring Hari Ini';
  static const piringInfoIntro =
      'Piring Hari Ini adalah catatan keragaman pangan, bukan penilaian gizi.';
  static const piringInfoResetTitle = 'Mulai dari nol setiap hari';
  static const piringInfoResetBody =
      'Semua catatan pada hari ini dihitung menurut waktu perangkat. Saat '
      'tengah malam, hitungan mulai lagi dari nol.';
  static const piringInfoTargetTitle = 'Target kelompok';
  static String piringInfoTargetBody(
    int target, {
    required bool breastMilkNotCounted,
  }) => breastMilkNotCounted
      ? 'Target usia ini: minimal $target dari 7 kelompok. ASI tidak dihitung.'
      : 'Target usia ini: minimal $target dari 8 kelompok.';
  static const piringInfoAsiTitle = 'ASI dicatat sekali';
  static const piringInfoAsiBody =
      'Cukup satu tanda untuk hari ini. Kamu tidak perlu menghitung berapa '
      'kali menyusui.';
  static const piringInfoAnimalTitle = 'Protein hewani dicek terpisah';
  static const piringInfoAnimalBody =
      'Susu, lauk hewani, dan telur tetap masuk hitungan kelompok, lalu dicek '
      'lagi sebagai protein hewani.';
  static const piringInfoNotJudgingTitle = 'Catatan, bukan penilaian';
  static const piringInfoNotJudgingBody =
      'Porsi dan jumlah tidak dinilai. Yang dilihat hanya variasi kelompok '
      'pangan.';
  static const piringInfoClose = 'Tutup';

  // Tur singkat sekali jalan.
  static const piringTourTitle = 'Mulai dari sini';
  static const piringTourBody =
      'Ketuk kelompok yang sudah dimakan hari ini. Kalau satu piring berisi '
      'beberapa kelompok, pakai "Catat satu kali makan" agar cukup sekali '
      'simpan.';
  static const piringTourDismiss = 'Mengerti';
  static const piringTourSemantics = 'Panduan singkat Piring Hari Ini';

  // Strip 7 hari di Beranda & Riwayat.
  static const homeWeekTitle = '7 hari terakhir';
  static const homeWeekHistoryCta = 'Lihat riwayat';
  static const homeWeekEmpty = 'Belum ada catatan minggu ini.';
  static const homeWeekHint = 'Ketuk satu hari untuk melihat catatannya.';
  static const homeWeekToday = 'Hari ini';
  static const homeWeekLoadError = 'Riwayat belum bisa dimuat.';
  static String homeWeekDaySemantics(
    String day,
    int met,
    int total, {
    required bool hasLogs,
    required bool reached,
  }) {
    if (!hasLogs) return '$day, belum ada catatan.';
    final suffix = reached ? ' Target tercapai.' : '';
    return '$day, $met dari $total kelompok.$suffix';
  }

  // â”€â”€ Catat manual (di dalam pemindai) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const manualFoodTitle = 'Catat manual';
  static const manualFoodSubtitle =
      'Tulis nama makanannya, lalu pilih kelompoknya.';
  static const manualFoodNameLabel = 'Nama makanan';
  static const manualFoodNameHint = 'Mis. bubur ayam, telur rebus, tahu';
  static const manualFoodGroupsLabel = 'Kelompok yang dimakan';
  static const manualFoodSave = 'Simpan catatan';
  static const manualFoodSaved = 'Catatan makan tersimpan.';
  static const manualFoodError =
      'Gagal menyimpan catatan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const manualFoodEmptyName = 'Tulis nama makanannya dulu.';
  static const manualFoodEmptyGroups = 'Pilih minimal satu kelompok.';
  static const manualFoodSearchLabel = 'Cari dari daftar pangan';
  static const manualFoodSearchHint = 'Mis. tempe, nasi, bayam';
  static const manualFoodSearchLoading = 'Memuat daftar pangan…';
  static const manualFoodSearchError = 'Daftar pangan tidak bisa dimuat.';
  static const manualFoodSearchEmpty =
      'Tidak ditemukan. Tulis nama sendiri di bawah lalu pilih kelompoknya.';
  static const manualFoodSearchClear = 'Hapus pencarian';
  static const manualFoodNoGroupsHint =
      'Kelompok pangan belum ditentukan untuk item ini. Pilih manual.';
  static const manualFoodNoGroupsShort = 'Kelompok belum ditentukan';
  static const manualFoodCatalogUnreviewed =
      'Daftar pangan belum ditinjau ahli gizi.';
  static String manualFoodFromCatalog(String name) =>
      'Terisi dari daftar: $name. Kamu bisa mengubahnya.';
  static String manualFoodSuggestionSemantics(String name, String groups) =>
      groups.isEmpty
      ? '$name. Kelompok belum ditentukan.'
      : '$name. Kelompok: $groups.';

  // Keamanan pangan (assets/rules/food_safety_rules.json).
  static const foodSafetyTitle = 'Catatan keamanan pangan';
  static const foodSafetyUnreviewedShort = 'Belum ditinjau';
  static const foodSafetyViewDetail = 'Ketuk untuk melihat detail';
  static const foodSafetyUnreviewedNote =
      'Catatan keamanan pangan ini belum ditinjau ahli gizi atau bidan.';
  static const foodSafetyLoadError =
      'Catatan keamanan pangan belum bisa dimuat.';
  static String foodSafetySource(String source) => 'Sumber: $source';
  static String foodSafetyNoticeSemantics(
    String summary, {
    required bool unreviewed,
  }) {
    final marker = unreviewed ? ' $foodSafetyUnreviewedShort.' : '';
    return '$foodSafetyTitle: $summary.$marker $foodSafetyViewDetail.';
  }

  // â”€â”€ Scan makanan (PRD Â§6.4) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const photoScanFab = 'Foto makanan';
  static const photoScanFabSemantics =
      'Foto makanan. Foto dikenali lalu dihapus; tidak disimpan.';
  static const scanTitle = 'Scan makanan';
  static const scanHint = 'Posisikan piring di dalam lingkaran';
  static const scanShutter = 'Ambil foto';
  static const scanShutterSemantics = 'Ambil foto makanan';
  static const scanGallery = 'Galeri';
  static const scanClose = 'Tutup';
  static const scanAnalyzing = 'Mengenali isi piring.';
  static const scanCameraPermissionTitle = 'Izin kamera dibutuhkan';
  static const scanCameraPermissionBody =
      'Izinkan akses kamera untuk memindai makanan kamu.';
  static const scanCameraUnavailableTitle = 'Kamera tidak bisa dipakai';
  static const scanCameraUnavailableBody =
      'Kamera tidak bisa dipakai di perangkat ini. Kamu tetap bisa mencatat manual.';
  static const scanOpenSettings = 'Buka Pengaturan';
  static const scanNoFoodTitle = 'Makanan tidak terdeteksi';
  static const scanNoFoodBody =
      'Makanan tidak terdeteksi. Coba foto ulang dengan cahaya cukup.';
  static const scanSheetEyebrow = 'HASIL PEMINDAIAN';
  static const scanSheetTitle = 'Periksa isi piring';
  static const scanSheetSubtitle =
      'Sesuaikan nama, kelompok, dan porsi sebelum disimpan.';
  static String scanItemCount(int count) => '$count makanan';
  static const scanConfidenceLow = 'Perlu dicek';
  static const scanConfidenceLowSemantics =
      'Keyakinan model rendah. Periksa lagi nama dan kelompoknya.';
  static const scanAddItemHint = 'Nama makanan';
  static const scanAddItemButton = 'Tambah';
  static const scanAddItemCta = 'Tambah makanan';
  static const scanAddItemEmpty = 'Tulis nama makanannya dulu.';
  static const scanGroupEdit = 'Ubah';
  static const scanItemEmptyGroups =
      'Pilih minimal satu kelompok untuk item ini.';
  static const scanEmptyTitle = 'Belum ada makanan';
  static const scanEmptyBody =
      'Tambah makanan secara manual, atau foto ulang piringnya.';
  static const scanEmptySemantics = 'Belum ada makanan terdeteksi';
  static const scanPortionOptional = '$portionLabel (opsional)';
  static String scanFooterSummary(int items, int groups) =>
      '$items makanan · $groups kelompok';
  static const scanPrivacyNote =
      'Foto tidak disimpan. Hanya catatan makan yang tersimpan.';
  static String scanDiversityPreview(int met, int total) =>
      'Setelah disimpan: $met dari $total kelompok hari ini.';
  static const scanGroupPickerTitle = 'Kelompok makanan';
  static const scanGroupPickerSubtitle = 'Pilih semua yang ada di porsi ini.';
  static const scanGroupPickerDone = 'Selesai';
  static const scanGroupPickerFull =
      'Sudah 3 kelompok. Lepas satu untuk mengganti.';
  static String scanGroupPickerCount(int selected, int max) =>
      '$selected dari $max dipilih';
  static String scanGroupPickerFor(String name) => 'Untuk $name';
  static const scanSave = 'Simpan ke catatan';
  static const scanSaved = 'Catatan tersimpan.';
  static const scanSaveError =
      'Gagal menyimpan catatan. Periksa koneksi internet kamu, lalu coba lagi.';
  static const scanQuotaTitle = 'Kuota analisis habis';
  static const scanBusyTitle = 'Layanan sedang sibuk';
  static const scanOfflineTitle = 'Tidak ada koneksi internet';
  static const scanManualButton = 'Catat manual';
  static const scanRetry = 'Coba lagi';
  static const scanPhotoAgain = 'Foto lagi';
  static const scanNoChild =
      'Tambahkan profil anak dulu sebelum mencatat makanan.';
  static const scanGroupLabel = 'Kelompok';
  static const scanMealTypeLabel = 'Jenis makan';
  static const portionLabel = 'Porsi';
  static const portionLittle = 'Sedikit';
  static const portionMedium = 'Sedang';
  static const portionFinished = 'Habis';
  static String scanSheetError(String code) => switch (code) {
    'quota_daily' =>
      'Kuota analisis hari ini habis. Kamu masih bisa mencatat manual.',
    'image_too_large' =>
      'Foto terlalu besar. Coba lagi dengan cahaya terang di dekat jendela.',
    'invalid_image' =>
      'Foto tidak bisa dipakai. Coba foto ulang dengan cahaya cukup.',
    'timeout' =>
      'Prosesnya terlalu lama. Periksa koneksi internet kamu, lalu coba lagi.',
    'ai_unavailable' => 'Layanan sedang sibuk, coba lagi sebentar.',
    'offline' =>
      'Tidak ada koneksi internet. Scan membutuhkan internet; kamu tetap bisa mencatat manual.',
    'unauthorized' => 'Sesi berakhir. Tutup lalu buka aplikasi lagi.',
    _ => 'Layanan sedang sibuk, coba lagi sebentar.',
  };

  // â”€â”€ Tanya Gizi (PRD Â§6.7) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const tanyaTitle = 'Tanya Gizi';
  static const tanyaHeaderSubtitle = 'Asisten edukasi gizi';
  static const tanyaMenuSemantics = 'Menu Tanya Gizi';
  static const tanyaDisclaimerBanner =
      'Informasi umum, bukan pengganti tenaga kesehatan.';
  static String tanyaAssistantTyping() =>
      '${AppConfig.appName} sedang menjawab.';
  static const tanyaInputHint = 'Tulis pertanyaan...';
  static const tanyaInputSemantics = 'Tulis pertanyaan tentang gizi anak';
  static const tanyaSendSemantics = 'Kirim pertanyaan';
  static const tanyaEmptyEyebrow = 'ASISTEN EDUKASI';
  static const tanyaEmptyTitle = 'Tanya apa saja tentang gizi anak';
  static const tanyaEmptyBody =
      'Misalnya soal MPASI, anak pilih-pilih makanan, atau porsi makan. '
      'Jawaban bersifat edukasi umum.';
  static const tanyaQuickChipsTitle = 'Mulai dari pertanyaan ini';
  static const tanyaChipMpasi = 'Ide MPASI untuk bayi 1 tahun';
  static const tanyaChipMpasiHint = 'Contoh menu dan tekstur';
  static const tanyaChipPickyEater = 'Anak susah makan sayur';
  static const tanyaChipPickyEaterHint = 'Strategi saat anak menolak';
  static const tanyaChipSnack = 'Camilan sehat untuk anak';
  static const tanyaChipSnackHint = 'Ide camilan di antara waktu makan';
  static const tanyaChipMilk = 'Berapa banyak susu untuk anak';
  static const tanyaChipMilkHint = 'Panduan porsi dan jadwal';
  static const tanyaDeleteHistory = 'Hapus riwayat chat';
  static const tanyaDeleteConfirmTitle = 'Hapus riwayat chat?';
  static const tanyaDeleteConfirmBody =
      'Semua pertanyaan dan jawaban sebelumnya akan dihapus permanen. '
      'Tindakan ini tidak bisa dibatalkan.';
  static const tanyaDeleteConfirm = 'Hapus';
  static const tanyaDeleteCancel = 'Batal';
  static const tanyaDeleteDone = 'Riwayat chat dihapus.';
  static const tanyaDeleteError =
      'Gagal menghapus riwayat. Periksa koneksi internet kamu, lalu coba lagi.';
  static const tanyaNoChildTitle = 'Belum ada anak';
  static const tanyaNoChildBody =
      'Tambahkan profil anak dulu agar jawaban bisa disesuaikan dengan usia '
      'dan jenis kelamin.';
  static const tanyaNoChildCta = 'Tambah anak';
  static const tanyaSyncFailed =
      'Riwayat belum tersimpan. Periksa koneksi internet kamu.';
  static const tanyaSyncRetry = 'Simpan lagi';
  static const tanyaFollowupsTitle = 'Lanjutkan bertanya';
  static const tanyaTypingLabel = 'Sedang menyusun jawaban...';
  static const tanyaInputClear = 'Hapus teks';
  static String tanyaNewMessagesCount(int count) => '$count pesan baru';
  static const tanyaCopy = 'Salin teks';
  static const tanyaCopyDone = 'Teks disalin.';
  static const tanyaToday = 'Hari ini';
  static const tanyaYesterday = 'Kemarin';
  static const tanyaScrollToLatest = 'Ke pesan terbaru';
  static const tanyaPrivacyNote =
      'Percakapan tersimpan di akun ini dan bisa dihapus kapan saja.';
  static const tanyaAboutTitle = 'Tentang Tanya Gizi';
  static const tanyaAboutSubtitle = 'Cara kerja dan batas aman asisten.';
  static const tanyaAboutEducationTitle = 'Jawaban untuk belajar';
  static const tanyaAboutEducationBody =
      'Tanya Gizi membantu kamu belajar soal gizi anak. Jawabannya edukasi '
      'umum, bukan diagnosis atau resep obat.';
  static const tanyaAboutPrivacyTitle = 'Data yang dikirim';
  static const tanyaAboutPrivacyBody =
      'Hanya usia (bulan) dan jenis kelamin anak yang dikirim ke layanan AI. '
      'Nama, tanggal lahir, dan foto tidak ikut.';
  static const tanyaAboutQuotaTitle = 'Kuota harian';
  static String tanyaAboutQuotaBody() =>
      'Maksimal ${AppConfig.chatDailyLimit} pertanyaan per hari, dihitung '
      'per hari WIB. Sisa kuota tampil di kotak tulis.';
  static const tanyaAboutEmergencyTitle = 'Kalau darurat';
  static const tanyaAboutEmergencyBody =
      'Untuk kejang, sesak, tersedak, atau kondisi darurat lain, hubungi 112 '
      'atau bawa anak ke IGD terdekat.';
  static const tanyaAboutClose = 'Mengerti';
  static String tanyaComposerContext(String name, String age) =>
      'Untuk $name · $age';
  static String tanyaTimeSemantics(String time) => 'Pukul $time';
  static String tanyaAnswerSemantics() =>
      'Jawaban dari asisten ${AppConfig.appName}';
  static const tanyaUserMessageSemantics = 'Pesanmu';
  static String tanyaQuotaRemaining(int remaining) =>
      'Sisa $remaining/${AppConfig.chatDailyLimit}';
  static const tanyaQuotaSemantics = 'Sisa kuota Tanya Gizi hari ini';

  /// Kode dari Edge Function â†’ kalimat ramah (PRD Â§6.9). Tidak ada detail
  /// teknis yang bocor ke pengguna.
  static String tanyaError(String code) => switch (code) {
    'quota_daily' =>
      'Kuota Tanya Gizi hari ini habis. Kamu masih bisa melihat '
          'Piring Hari Ini dan Tumbuh.',
    'timeout' =>
      'Prosesnya terlalu lama. Periksa koneksi internet kamu, lalu '
          'coba lagi.',
    'offline' => 'Tidak ada koneksi internet. Tanya Gizi membutuhkan internet.',
    'unauthorized' => 'Sesi berakhir. Tutup lalu buka aplikasi lagi.',
    'invalid_input' => 'Pertanyaan tidak bisa diproses. Coba tulis ulang.',
    'function_unavailable' =>
      'Layanan Tanya Gizi belum tersedia. Coba lagi nanti.',
    'misconfigured' => 'Tanya Gizi belum siap digunakan. Coba lagi nanti.',
    _ => 'Layanan sedang sibuk, coba lagi sebentar.',
  };

  // Kartu safety (PRD Â§3.8, Â§6.7).
  static const tanyaSafetyReferTitle = 'Sebaiknya periksakan';
  static const tanyaSafetyReferBody =
      'Gejala seperti ini sebaiknya diperiksa langsung oleh tenaga '
      'kesehatan. Hubungi Posyandu, puskesmas, atau dokter. Ini bukan '
      'diagnosis.';
  static const tanyaSafetyReferAck = 'Mengerti';
  static const tanyaSafetyReferAckDone = 'Panduan sudah dibaca';
  static const tanyaSafetyReferSemantics = 'Saran menghubungi tenaga kesehatan';
  static const tanyaSafetyEmergencyTitle = 'Ini darurat';
  static const tanyaSafetyEmergencyBody =
      'Segera bawa anak ke IGD terdekat atau hubungi 112. Jangan menunggu '
      'dan jangan beri obat sendiri.';
  static const tanyaSafetyEmergencyCall = 'Hubungi 112';
  static const tanyaSafetyEmergencyNote =
      'Atau langsung ke IGD terdekat sekarang juga.';
  static const tanyaSafetyEmergencySemantics =
      'Peringatan darurat. Segera ke IGD terdekat atau hubungi 112';
  static const tanyaCallFailed =
      'Tidak bisa membuka panggilan. Hubungi 112 secara manual.';

  // â”€â”€ Navigasi â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const navHome = 'Beranda';
  static const navMakan = 'Makan';
  static const navRecipe = 'Resep';
  static const navGrowth = 'Tumbuh';
  static const navAccount = 'Akun';

  /// Tanya Gizi bukan lagi tab - dibuka dari bubble mengambang.
  static const tanyaBubbleSemantics = 'Buka Tanya Gizi';

  // â”€â”€ Beranda â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const greetingMorning = 'Selamat pagi';
  static const greetingNoon = 'Selamat siang';
  static const greetingEvening = 'Selamat sore';
  static const greetingNight = 'Selamat malam';
  static const homeManageChild = 'Kelola anak';
  static const homeSwitchChildHint =
      'Pilih anak untuk melihat ringkasannya di Beranda.';
  static const childSwitcherTooltip = 'Ganti anak';
  static String homeGreeting(String greeting, String nickname) =>
      '$greeting, $nickname';
  static const homeLoadError =
      'Tidak bisa memuat data. Periksa koneksi internet kamu, lalu coba lagi.';

  // â”€â”€ Navigasi lain â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const routeNotFoundTitle = 'Halaman tidak ditemukan';
  static const routeNotFoundBody =
      'Alamat ini tidak ada. Kembali ke Beranda, ya.';

  // â”€â”€ Kategori resmi (PRD Â§3.4) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const Map<String, String> officialCategoryHaz = {
    'very_short': 'Sangat pendek',
    'short': 'Pendek',
    'normal': 'Normal',
    'tall': 'Tinggi',
  };
  static const Map<String, String> officialCategoryWaz = {
    'very_low': 'Berat badan sangat kurang',
    'low': 'Berat badan kurang',
    'normal': 'Berat badan normal',
    'risk_overweight': 'Risiko berat badan lebih',
  };
  static const Map<String, String> officialCategoryWhz = {
    'severe_wasting': 'Gizi buruk',
    'wasting': 'Gizi kurang',
    'normal': 'Gizi baik',
    'risk_over': 'Berisiko gizi lebih',
    'overweight': 'Gizi lebih',
    'obese': 'Obesitas',
  };

  /// Indeks antropometri (tampilan detail).
  static const hazLabel = 'PB/U atau TB/U';
  static const wazLabel = 'BB/U';
  static const whzLabel = 'BB/PB atau BB/TB';
  static const statusOutOfRangeShort = 'Di luar rentang wajar';

  // ── Pengaturan & pengingat (PRD §6.8) ──────────────────────────────
  static const settingsRemindersTitle = 'Pengingat';
  static const settingsReminderFootnote =
      'Pengingat default mati dan hanya tampil di perangkat ini. '
      'Kamu bisa mematikannya kapan saja.';
  static const settingsReminderMonthlyTitle = 'Ukur anak bulanan';
  static String settingsReminderMonthlyBody(int day) =>
      'Setiap tanggal $day, pukul 08.00';
  static const settingsReminderMonthlyDayLabel = 'Tanggal';
  static const settingsReminderDailyTitle = 'Catat makan harian';
  static String settingsReminderDailyBody(String time) =>
      'Setiap hari, pukul $time';
  static const settingsReminderTimeLabel = 'Pukul';
  static const settingsReminderPermissionDenied =
      'Izin notifikasi belum diberikan. Aktifkan dulu di pengaturan HP kamu.';
  static const settingsReminderSaveError =
      'Gagal menyimpan pengingat. Coba lagi.';

  // ── Tanya Gizi — tombol tutup route penuh (dulu tab) ──────────────
  static const tanyaClose = 'Tutup Tanya Gizi';

  // ── Akun (tab kelima - PRD §6.8, §9.4) ────────────────────────────
  static const accountEyebrow = 'AKUN';
  static const accountTitle = 'Akun';
  static const accountSubtitle = 'Profil anak, foto, dan pengingat kamu.';
  static const accountSettingsTitle = 'Pengaturan';
  static const accountAppearanceTitle = 'Tampilan';
  static const accountAppearanceBody = 'Pilih tema yang nyaman untuk kamu.';
  static const accountAppearanceSemantics = 'Pilih tema tampilan';
  static const accountThemeLight = 'Terang';
  static const accountThemeDark = 'Gelap';
  static const accountThemeSystem = 'Sistem';
  static const accountThemeLightDesc = 'Hangat dan jelas untuk siang hari.';
  static const accountThemeDarkDesc = 'Warna lebih tenang untuk mata.';
  static const accountThemeSystemDesc = 'Mengikuti pengaturan perangkat kamu.';
  static const accountThemeSelectedSemantics = 'Sedang dipakai';
  static const accountChildSection = 'Profil anak';
  static const accountChildManage = 'Kelola anak';
  static const accountChildEmptyTitle = 'Belum ada anak';
  static const accountChildEmptyBody =
      'Tambahkan profil anak agar ringkasan dan pengingat bisa dipakai.';
  static const accountChildEmptyCta = 'Tambah anak';
  static const accountChildAdd = 'Tambah';
  static const accountChildAddTooltip = 'Tambah anak';
  static const accountChildEdit = 'Ubah data anak';
  static const accountChildrenAll = 'Semua anak';
  static const accountLastMeasurement = 'Pengukuran terakhir';
  static const accountNoMeasurement = 'Belum ada pengukuran';
  static const accountNoMeasurementBody =
      'Catat berat dan tinggi untuk melihat status gizi.';
  static const accountAddMeasurement = 'Tambah';
  static const accountMeasurementLoading = 'Memuat ukuran…';
  static const piringReviewStatusError =
      'Status tinjauan aturan belum bisa dimuat. Buka lagi nanti.';
  static const accountMeasurementError = 'Ukuran terakhir gagal dimuat';
  static const accountMeasurementErrorBody =
      'Data anak lainnya tetap aman. Muat ulang untuk mencoba lagi.';
  static const accountMeasurementToday = 'Hari ini';
  static const accountMeasurementYesterday = 'Kemarin';
  static String accountMeasurementDaysAgo(int days) => '$days hari lalu';
  static const accountPrivacyTitle = 'Privasi & data';
  static const accountPrivacyAnonymousNote =
      'Data ini tersimpan di perangkat kamu. Bila aplikasi dihapus, data ikut '
      'hilang — cadangkan dulu bila ingin menyimpannya.';
  static const accountPrivacyChildTitle = 'Data profil anak';
  static const accountPrivacyChildBody =
      'Tersimpan di perangkat ini dan hanya bisa diakses dari perangkat ini.';
  static const accountPrivacyPhotoTitle = 'Foto profil anak';
  static const accountPrivacyPhotoBody =
      'Opsional, hanya di perangkat ini, dan tidak pernah diunggah.';
  static const accountPrivacyFoodTitle = 'Foto makanan';
  static const accountPrivacyFoodBody =
      'Dihapus setelah dikenali. Tidak disimpan.';
  static const accountPrivacyReminderTitle = 'Data pengingat';
  static const accountPrivacyReminderBody =
      'Hanya di perangkat ini dan bisa dimatikan kapan saja.';

  // ── Data di perangkat (guest-only, tanpa akun/email) ────────────────
  static const deviceDataSection = 'Data kamu';
  static const deviceDataTitle = 'Data di perangkat ini';
  static const deviceDataWarning =
      'Bila aplikasi dihapus, data di perangkat ini ikut hilang. Simpan '
      'cadangan bila kamu ingin menyimpannya.';
  static const deviceDataExportAction = 'Cadangkan sekarang';
  static const deviceDataExportHint =
      'Berkas JSON, Excel, atau CSV dibagikan lewat pilihan kamu.';
  static const homeBackupStrip = 'Data tersimpan di perangkat ini';
  static const homeBackupStripAction = 'Cadangkan';
  static const backupTipTitle = 'Simpan cadangan datamu';
  static const backupTipBody =
      'Data bisa hilang bila aplikasi dihapus. Ekspor sekali klik untuk '
      'menyimpannya.';
  static const backupTipAction = 'Cadangkan sekarang';
  static const backupTipDismiss = 'Nanti saja';

  static const accountDeleteTitle = 'Hapus data';
  static const accountDeleteBody =
      'Data anak, pengukuran, catatan makan, dan chat akan dihapus permanen '
      'dari perangkat ini (termasuk foto profil anak). Tindakan ini tidak '
      'bisa dibatalkan.';
  static const accountDeleteConfirm = 'Hapus data';
  static const accountDeleteStarted = 'Data sedang dihapus…';
  static const accountDeleteDone = 'Data kamu sudah dihapus.';
  static const accountDeleteError = 'Gagal menghapus data. Coba lagi.';
  static const accountDeleteCancel = 'Batal';
  static const accountReferenceTitle = 'Sumber rujukan';
  static const accountReferenceSubtitle = 'Permenkes 2/2020 & WHO';
  static const accountReferenceSheetTitle = 'Sumber rujukan';
  static const accountReferencePermenkes =
      'Permenkes No. 2 Tahun 2020 tentang Standar Antropometri Anak';
  static const accountReferenceWho = 'WHO Child Growth Standards (2006)';
  static const accountReferenceNote =
      'Z-score dan klasifikasi status gizi dihitung di perangkat dari tabel '
      'rujukan resmi, bukan dari AI.';
  static const accountReferenceClose = 'Tutup';
  static const accountAboutBody =
      'Alat bantu edukasi dan pemantauan gizi, bukan alat diagnosis.';
  static const accountVersionLabel = 'Versi';
  static const accountDisclaimerTitle = 'Tentang aplikasi';
  static const accountDisclaimerBody =
      'Alat bantu edukasi dan pemantauan gizi, bukan alat diagnosis. '
      'Selalu konsultasikan tumbuh kembang anak ke tenaga kesehatan.';

  // ── Akun: tautkan akun (Batch 9) ───────────────────────────────────
  static const accountLinkSection = 'Keamanan akun';
  static const accountLinkAnonymousTitle = 'Akun sementara';
  static const accountLinkAnonymousBody =
      'Data kamu hanya bisa diakses dari perangkat ini. Tautkan akun agar '
      'data anak dan catatan tidak hilang saat ganti perangkat.';
  static const accountLinkEmailAction = 'Tautkan email';
  static const accountLinkGoogleAction = 'Tautkan Google';
  static const accountLinkLinkedTitle = 'Akun tertaut';
  static const accountLinkLinkedBody =
      'Data kamu bisa dipulihkan di perangkat lain dengan akun yang sama.';
  static const accountLinkGoogleLabel = 'Google';
  static const accountLinkSignOut = 'Keluar';
  static const accountLinkSignOutTitle = 'Keluar dari akun?';
  static const accountLinkSignOutBody =
      'Data tetap aman di akun kamu. Untuk melihatnya lagi, masuk dengan '
      'email atau Google yang sama.';
  static const accountLinkSignOutSuccess = 'Kamu sudah keluar.';
  static const accountLinkSignInSwitch = 'Sudah punya akun? Masuk';
  static const accountLinkLinkSwitch = 'Belum punya akun? Tautkan';
  static const accountLinkLinkTitle = 'Tautkan akun';
  static const accountLinkSignInTitle = 'Masuk ke akun';
  static const accountLinkSheetIntro =
      'Data anak dan catatan tetap di akun ini. Tidak ada data yang dipindah.';
  static const accountLinkSignInIntro =
      'Masukkan email akun yang pernah kamu tautkan.';
  static const accountLinkEmailLabel = 'Email';
  static const accountLinkEmailHint = 'nama@email.com';
  static const accountLinkSendCode = 'Kirim kode';
  static const accountLinkCodeLabel = 'Kode dari email';
  static const accountLinkCodeHint = '6 digit';
  static const accountLinkVerify = 'Verifikasi';
  static const accountLinkResend = 'Kirim ulang';
  static const accountLinkCancel = 'Batal';
  static const accountLinkGooglePending =
      'Selesaikan tautan di browser, lalu kembali ke aplikasi.';
  static const accountLinkLinkSuccess = 'Akun berhasil ditautkan.';
  static const accountLinkSignInSuccess = 'Berhasil masuk.';
  static String accountLinkCodeSent(String email) =>
      'Kode dikirim ke $email. Cek kotak masuk dan folder spam.';
  static String accountLinkSignedInAs(String email) => 'Tertaut: $email';

  // ── Akun: kegagalan autentikasi ────────────────────────────────────
  static const authErrorInvalidEmail = 'Format email belum benar.';
  static const authErrorRateLimited =
      'Terlalu banyak percobaan atau kirim email. Tunggu beberapa menit lalu '
      'coba lagi.';
  static const authErrorInvalidCode =
      'Kode salah atau kedaluwarsa. Minta kode baru.';
  static const authErrorEmailNotFound =
      'Email ini belum terdaftar. Pilih Daftar untuk menautkan email ke akun '
      'ini.';
  static const authErrorEmailNotConfirmed =
      'Email belum diverifikasi. Buka email kamu dan cek kotak masuk atau '
      'spam.';
  static const authErrorEmailTaken = 'Email ini sudah dipakai akun lain.';
  static const authErrorProviderUnavailable =
      'Metode masuk ini belum tersedia. Coba metode lain atau coba lagi '
      'nanti.';
  static const authErrorRedirectMisconfigured =
      'Pengaturan masuk Google belum benar. Coba lagi nanti atau hubungi '
      'pemilik aplikasi.';
  static const authErrorLinkingDisabled =
      'Penautan akun belum diaktifkan di server. Masuk dengan email dulu, '
      'lalu coba lagi nanti.';
  static const authErrorEmailSendFailed =
      'Email belum bisa dikirim saat ini. Coba lagi beberapa saat, atau masuk '
      'dengan Google.';
  static const authErrorServerUnavailable =
      'Server CekGizi sedang sibuk. Coba lagi beberapa saat lagi.';
  static const authErrorNetwork =
      'Tidak bisa menghubungi server. Periksa koneksi internet kamu, lalu '
      'coba lagi.';
  static const authErrorUnknown = 'Gagal memproses akun. Coba lagi.';
  static const authErrorSessionExpired =
      'Sesi loginmu sudah berakhir. Coba lagi sebentar lagi.';
  static const authErrorGoogleLaunch = 'Tidak bisa membuka Google. Coba lagi.';

  // ── Auth Gate full-screen (setelah consent, sebelum Beranda) ───────
  static const authBack = 'Kembali';
  static const authWelcomeEyebrow = 'AKUN CEKGIZI';
  static const authWelcomeStep = 'Satu langkah lagi';
  static const authStepSemantics = 'Satu langkah lagi sebelum Beranda';
  static const authWelcomeTitle = 'Data anakmu, aman di akunmu';
  static const authWelcomeBody =
      'Masuk dengan kode email atau Google agar catatan anak dan '
      'pertumbuhannya bisa dibuka lagi di perangkat lain.';
  static const authWelcomeEmailAction = 'Masuk dengan email';
  static const authWelcomeGoogleAction = 'Lanjutkan dengan Google';
  static const authWelcomeRegisterQuestion = 'Baru di CekGizi? ';
  static const authWelcomeRegisterAction = 'Daftar';
  static const authWelcomeLoginQuestion = 'Sudah punya akun? ';
  static const authWelcomeLoginAction = 'Masuk';
  static const authGuestAction = 'Lanjutkan sebagai tamu';
  static const authGuestBody =
      'Kamu tetap bisa memakai aplikasi di perangkat ini. Data tamu '
      'tidak bisa dipulihkan bila aplikasi dihapus atau perangkat diganti.';
  static const authGuestSuccess = 'Kamu masuk sebagai tamu.';
  static const authOrDivider = 'atau';
  static const authTrustItems = <({String title, String body})>[
    (
      title: 'Pulih di perangkat lain',
      body: 'Masuk dengan akun yang sama untuk melihat data kamu lagi.',
    ),
    (
      title: 'Tanpa kata sandi',
      body: 'Cukup verifikasi kode yang dikirim ke email kamu.',
    ),
    (
      title: 'Foto profil tetap privat',
      body: 'Foto profil anak hanya tersimpan di perangkat ini.',
    ),
  ];
  static const authLoginTitle = 'Selamat datang kembali';
  static const authLoginBody =
      'Masukkan email akun yang sudah tertaut. Kami akan mengirim kode '
      'masuk enam digit.';
  static const authLoginSendAction = 'Kirim kode masuk';
  static const authLoginGoogleAction = 'Masuk dengan Google';
  static const authLoginSwitchQuestion = 'Belum punya akun? ';
  static const authLoginSwitchAction = 'Daftar';
  static const authRegisterWithThisEmail = 'Daftar dengan email ini';
  static const authLoginNote =
      'Masuk ke akun lama tidak memindahkan data tamu yang ada di '
      'perangkat ini.';
  static const authRegisterTitle = 'Buat akun, data tetap di sini';
  static const authRegisterBody =
      'Tautkan email atau Google ke akun perangkat ini. Anak, pengukuran, '
      'catatan makan, dan chat tidak berpindah atau hilang.';
  static const authRegisterSendAction = 'Kirim kode pendaftaran';
  static const authRegisterGoogleAction = 'Tautkan Google';
  static const authRegisterSwitchQuestion = 'Sudah punya akun? ';
  static const authRegisterSwitchAction = 'Masuk';
  static const authRegisterNote =
      'Akun ini memakai data yang sama dengan sesi perangkat kamu saat ini.';
  static const authHelpAction = 'Tidak bisa masuk?';
  static const authHelpTitle = 'Tidak bisa masuk?';
  static const authHelpBody =
      'Coba langkah berikut. Kamu tidak perlu kata sandi karena masuk '
      'memakai kode email.';
  static const authHelpResendTitle = 'Minta kode baru';
  static const authHelpResendBody =
      'Kirim ulang kode masuk ke email akun kamu.';
  static const authHelpCheckTitle = 'Periksa email lagi';
  static const authHelpCheckBody =
      'Cek kotak masuk, folder spam, dan pastikan emailnya sama.';
  static const authHelpGoogleTitle = 'Masuk dengan Google';
  static const authHelpGoogleBody =
      'Gunakan Google bila akun kamu pernah ditautkan dengan Google.';
  static const authHelpGuestTitle = 'Lanjut sebagai tamu';
  static const authHelpGuestBody =
      'Buka aplikasi di perangkat ini tanpa memulihkan akun lama.';
  static const authOtpLinkTitle = 'Masukkan kode pendaftaran';
  static const authOtpSignInTitle = 'Masukkan kode masuk';
  static const authOtpLinkBody =
      'Kode dikirim untuk menautkan email ke akun perangkat ini.';
  static const authOtpSignInBody =
      'Kode dikirim untuk masuk ke akun yang sudah tertaut.';
  static const authOtpLabel = 'Kode enam digit';
  static const authOtpHint = '6 digit';
  static const authOtpChangeEmail = 'Ganti email';
  static const authOtpVerifyAction = 'Verifikasi dan lanjut';
  static String authOtpResendIn(int seconds) => 'Kirim ulang ($seconds dtk)';
  static const authOtpNoCode = 'Belum menerima kode? ';
  static const authOtpResendAction = 'Kirim ulang';
  static const authEmailRequired = 'Masukkan email dulu.';
  static const authGooglePendingSignIn =
      'Selesaikan masuk dengan Google di browser, lalu kembali ke aplikasi.';
  static const authLinkedAlreadyTitle = 'Akun sudah tertaut';
  static const authLinkedAlreadyBody =
      'Kamu sudah masuk. Kembali ke Beranda untuk melanjutkan.';
  static const authBackHome = 'Kembali ke Beranda';
  static const authAccountSecureAction = 'Amankan akunmu';
  static const authAccountSignInOther = 'Masuk ke akun lain';

  // ── Akun: ekspor data (Batch 9) ────────────────────────────────────
  static const accountExportSheetTitle = 'Ekspor data';
  static const accountExportSheetBody =
      'File dibuat di perangkat dan hanya dibagikan lewat pilihan kamu. '
      'Tidak ada data yang diunggah ke server lain.';
  static const accountExportIncludes =
      'Isi: profil anak, pengukuran, catatan makan, chat, persetujuan, dan '
      'pemakaian AI. Foto profil dan foto makanan tidak ikut karena tidak '
      'disimpan di server.';
  static const accountExportFormatJson = 'JSON';
  static const accountExportFormatJsonBody =
      'Cadangan lengkap semua data dalam satu file.';
  static const accountExportFormatXlsx = 'Excel (.xlsx)';
  static const accountExportFormatXlsxBody =
      'Tabel rapi beberapa sheet; lebar kolom menyesuaikan isi.';
  static const accountExportFormatCsv = 'CSV';
  static const accountExportFormatCsvBody =
      'Satu tabel teks sederhana untuk dibuka di aplikasi apa pun.';
  static const accountExportAction = 'Buat file & bagikan';
  static const accountExportWorking = 'Menyiapkan file...';
  static const accountExportError = 'Gagal membuat file ekspor. Coba lagi.';
  static const accountExportSuccess = 'File ekspor siap dibagikan.';
  static const accountExportEmpty = 'Belum ada data untuk diekspor.';

  // ── Laporan ekspor bersama (CSV & Excel) ────────────────────────────
  static const exportCsvReportTitle = 'Laporan Data ${AppConfig.appName}';
  static const exportCsvExportedAtLabel = 'Waktu ekspor';
  static const exportCsvAppVersionLabel = 'Versi aplikasi';
  static const exportCsvNoData = 'Belum ada data.';
  static const exportCsvSectionChildren = 'PROFIL ANAK';
  static const exportCsvChildrenHeaders = [
    'Nama panggilan',
    'Tanggal lahir',
    'Jenis kelamin',
    'Usia saat ekspor (bulan)',
  ];
  static const exportCsvSectionMeasurements = 'PENGUKURAN TUMBUH';
  static const exportCsvMeasurementHeaders = [
    'Nama anak',
    'Tanggal ukur',
    'Usia saat ukur (bulan)',
    'Berat (kg)',
    'Panjang/Tinggi (cm)',
    'Cara ukur',
    'Z-score PB/U-TB/U',
    'Status PB/U-TB/U',
    'Z-score BB/U',
    'Status BB/U',
    'Z-score BB/PB-BB/TB',
    'Status BB/PB-BB/TB',
    'Catatan',
  ];
  static const exportCsvSectionFoodLogs = 'CATATAN MAKAN';
  static const exportCsvFoodLogHeaders = [
    'Nama anak',
    'Tanggal',
    'Waktu',
    'Jenis makan',
    'Sumber',
    'Nama makanan',
    'Porsi',
    'Kelompok pangan',
  ];
  static const exportCsvSectionChat = 'RIWAYAT TANYA GIZI';
  static const exportCsvChatHeaders = [
    'Nama anak',
    'Tanggal',
    'Waktu',
    'Peran',
    'Pesan',
    'Status keamanan',
  ];
  static const exportCsvSectionConsents = 'PERSETUJUAN';
  static const exportCsvConsentHeaders = [
    'Versi persetujuan',
    'Tanggal disetujui',
  ];
  static const exportCsvSectionAiUsage = 'PEMAKAIAN AI';
  static const exportCsvAiUsageHeaders = [
    'Tanggal',
    'Pemindaian foto',
    'Tanya Gizi',
  ];
  static const exportCsvSourceScan = 'Pindai foto';
  static const exportCsvSourceManual = 'Manual';
  static const exportCsvSourceRecipe = 'Resep';
  static const exportCsvChildGeneral = 'Umum';
  static const exportCsvRoleUser = 'Pengguna';
  static const exportCsvRoleAssistant = 'Asisten';
  static const exportCsvSafetyNone = 'Normal';
  static const exportCsvSafetyRefer = 'Perlu rujukan';
  static const exportCsvSafetyEmergency = 'Darurat';

  // ── Workbook Excel (.xlsx): nama sheet & ringkasan ──────────────────
  static const exportXlsxSheetSummary = 'Ringkasan';
  static const exportXlsxSheetChildren = 'Profil Anak';
  static const exportXlsxSheetMeasurements = 'Pengukuran Tumbuh';
  static const exportXlsxSheetFoodLogs = 'Catatan Makan';
  static const exportXlsxSheetChat = 'Riwayat Tanya Gizi';
  static const exportXlsxSheetConsents = 'Persetujuan';
  static const exportXlsxSheetAiUsage = 'Pemakaian AI';
  static const exportXlsxSummarySection = 'Ringkasan isi data';
  static const exportXlsxSummaryPartHeader = 'Bagian';
  static const exportXlsxSummaryRowCountHeader = 'Jumlah baris';

  // ── Resep (PRD §6.6) — katalog menunggu data tinjauan ahli gizi ────
  static const recipesEyebrow = 'RESEP';
  static const recipesTitle = 'Resep';
  static const recipesSubtitle = 'Ide masakan rumahan sesuai usia anak.';
  static const recipesFeaturedEyebrow = 'Ide hari ini';
  static String recipesFeaturedSemantics(
    String title,
    int minutes,
    String bandLabel,
  ) =>
      'Ide hari ini: $title. $minutes menit. Usia $bandLabel. '
      'Buka detail resep.';
  static String recipesBandTitle(String code) => switch (code) {
    '6-8' => '6–8 bulan',
    '9-11' => '9–11 bulan',
    '12-23' => '12–23 bulan',
    '24+' => '24 bulan ke atas',
    _ => code,
  };
  static const recipesSearchHint = 'Cari resep atau bahan';
  static const recipesSearchSemantics = 'Cari resep atau bahan';
  static const recipesSearchClear = 'Hapus pencarian';
  static const recipesFilterAll = 'Semua usia';
  static const recipesFilterAllSemantics = 'Tampilkan resep untuk semua usia';
  static const recipesProteinFilter = 'Protein hewani';
  static const recipesProteinFilterSemantics =
      'Saring resep yang mengandung protein hewani';
  static const recipesEmptyTitle = 'Tidak ada resep yang cocok';
  static const recipesEmptyBody =
      'Coba ubah kata kunci, rentang usia, atau saring protein hewani.';
  static const recipesEmptyReset = 'Atur ulang filter';
  static const recipesLoadError = 'Katalog resep belum bisa dimuat. Coba lagi.';
  static const recipesReviewPendingNote =
      'Konten resep belum ditinjau ahli gizi atau bidan. Selalu sesuaikan '
      'dengan saran tenaga kesehatan.';
  static const recipesReviewPendingShort = 'Belum ditinjau ahli gizi';
  static String recipesReviewedBy(String name, String date) =>
      'Ditinjau oleh $name · $date';
  static String recipesReviewedByName(String name) => 'Ditinjau oleh $name';
  static String recipesMinutes(int minutes) => '$minutes menit';
  static String recipesGroupCount(int count) => '$count kelompok pangan';
  static String recipesGroupCountShort(int count) => '$count kelompok';
  static String recipesMoreGroups(int count) => '+$count';
  static const recipesProteinBadge = 'Protein hewani';
  static String recipesResultCount(int count) => '$count resep';
  static String recipesFilterBandLabel(String code) => switch (code) {
    '6-8' => '6–8 bln',
    '9-11' => '9–11 bln',
    '12-23' => '12–23 bln',
    '24+' => '24+ bln',
    _ => code,
  };
  static String recipesFilterBandSemantics(String code) => switch (code) {
    '6-8' => 'Resep untuk usia 6 sampai 8 bulan',
    '9-11' => 'Resep untuk usia 9 sampai 11 bulan',
    '12-23' => 'Resep untuk usia 12 sampai 23 bulan',
    '24+' => 'Resep untuk usia 24 bulan ke atas',
    _ => code,
  };
  static String recipesCardSemantics(
    String title,
    int minutes,
    String bandLabel,
  ) => '$title. $minutes menit. Usia $bandLabel. Buka detail resep.';
  static String recipesThumbSemantics(String groups) =>
      'Kelompok pangan resep: $groups.';
  static const recipesDetailTitle = 'Detail resep';
  static const recipesBackTooltip = 'Kembali';
  static const recipesIngredientsTitle = 'Bahan';
  static const recipesStepsTitle = 'Langkah memasak';
  static const recipesSafetyTitle = 'Catatan keamanan';
  static String recipesIngredientsCount(int count) => '$count bahan';
  static String recipesStepsCount(int count) => '$count langkah';
  static const recipesTextureLabel = 'Tekstur sesuai usia';
  static const recipesAllergenLabel = 'Alergen & keamanan';
  static const recipesNoAllergenNote =
      'Tidak ada catatan alergen umum untuk resep ini.';
  static String recipesStepSemantics(int number) => 'Langkah $number';
  static String recipesIngredientSemantics(String name, String amount) =>
      '$name, $amount';
  static const recipesIngredientsHint =
      'Tandai bahan yang sudah disiapkan sebelum mulai memasak.';
  static String recipesChecklistProgress(int done, int total) =>
      '$done dari $total bahan disiapkan';
  static const recipesChecklistReset = 'Atur ulang';
  static const recipesLogCta = 'Catat sebagai makan';
  static const recipesLogSheetTitle = 'Catat sebagai makan';
  static const recipesLogSheetSubtitle =
      'Pilih waktu makan. Resep ini akan masuk ke Piring Hari Ini.';
  static const recipesLogSaved = 'Resep dicatat sebagai makan.';
  static const recipesLogError = 'Resep belum bisa dicatat. Coba lagi.';
  static const recipesLogNoChild =
      'Tambahkan profil anak dulu untuk mencatat resep.';
  static const recipesNoChildTitle = 'Belum ada anak';
  static const recipesNoChildBody =
      'Tambahkan profil anak agar resep bisa disesuaikan dengan usianya.';
  static const recipesNoChildCta = 'Tambah anak';
  static const recipesNotFoundTitle = 'Resep tidak ditemukan';
  static const recipesNotFoundBody =
      'Resep ini mungkin sudah diperbarui. Kembali ke katalog untuk melihat '
      'daftar terbaru.';
  static const recipesBackToCatalog = 'Kembali ke katalog';
  static const recipesDisclaimer =
      'Sesuaikan tekstur dan porsi dengan kemampuan makan anak. Informasi '
      'ini bukan pengganti saran tenaga kesehatan.';

  // ── Pemindai di tab Makan (PRD §6.4) ──────────────────────────────
  static const capturePanelTitle = 'Kenali isi piring';
  static const capturePanelBody =
      'Foto piring anak, lalu periksa sendiri hasilnya sebelum disimpan.';
  static const capturePanelCta = photoScanFab;
  static const capturePanelSemantics =
      'Kenali isi piring. Buka kamera untuk memotret makanan anak.';
  static const homeMetricProtein = 'Protein hewani';
  static const homeMetricTrend = 'Tren berat';
  static const homeMetricNoTrend = 'Belum ada ukuran';
  static const capturePanelEyebrow = 'FOTO PIRING';
  static const capturePanelStepPhoto = 'Foto piring';
  static const capturePanelStepRecognize = 'Dikenali AI';
  static const capturePanelStepReview = 'Kamu periksa';
  static const capturePanelPrivacy =
      'Foto dihapus setelah dikenali. Tidak disimpan.';
  static const capturePanelManualCta = 'Catat tanpa foto';
  static const scanPreparing = 'Menyiapkan kamera…';
}
