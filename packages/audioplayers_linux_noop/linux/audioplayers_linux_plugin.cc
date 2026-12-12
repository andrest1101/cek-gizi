#include "include/audioplayers_linux/audioplayers_linux_plugin.h"

// Tidak ada MethodChannel yang didaftarkan. Implementasi audio asli memakai
// GStreamer; di desktop Linux kita sengaja membiarkan panggilan AudioPlayer
// gagal dengan MissingPluginException. OpeningScreen._playLogoSound sudah
// menangkapnya dan splash tetap berjalan tanpa suara.
void audioplayers_linux_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  (void)registrar;
}
