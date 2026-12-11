/// Pengganti lokal untuk `audioplayers_linux` saat build desktop Linux.
///
/// Paket asli menautkan GStreamer via CMake. Di mesin Linux tanpa paket
/// development GStreamer, `flutter build linux` / `flutter run -d linux`
/// gagal di tahap konfigurasi CMake sebelum kode Dart sempat dijalankan.
///
/// Paket ini mendeklarasikan plugin Linux yang hanya melakukan registrasi
/// kosong (tanpa MethodChannel dan tanpa GStreamer). `OpeningScreen` juga
/// melewati pemutaran suara lebih awal pada `TargetPlatform.linux`, sehingga
/// tidak ada langganan EventChannel yang gagal. Efeknya:
///  - Android, iOS, macOS, Windows, dan web tetap memakai implementasi audio
///    asli (perilaku tidak berubah, termasuk suara khas logo di splash).
///  - Desktop Linux tetap bisa build & run tanpa paket development GStreamer;
///    splash berjalan tanpa suara.
///
/// Lihat `docs/progress.md` (UX-25) untuk alasan dan verifikasinya.
library;
