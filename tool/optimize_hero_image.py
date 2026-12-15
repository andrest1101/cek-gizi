"""Siapkan foto hero Beranda: rapikan tepi alpha, kecilkan, simpan WebP.

Sumber: assets/images/bayi_remove_bg.png (sumber PNG asli tetap tersedia).
Hasil : assets/images/hero_child.webp (<= 720 px, alpha dipertahankan).

Jalankan dari akar repo:
    python tool/optimize_hero_image.py
"""

from __future__ import annotations

import pathlib

from PIL import Image, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "images" / "bayi_remove_bg.png"
TARGET = ROOT / "assets" / "images" / "hero_child.webp"

# Lebar maksimum foto hero. Kartu hero menampilkannya <= 112 dp, jadi 640 px
# sudah tajam untuk layar 3x; 720 px memberi ruang untuk tablet.
MAX_SIZE = 720
QUALITY = 82


def _erode_alpha(image: Image.Image, passes: int = 2) -> Image.Image:
    """Kecilkan area opaque 1 px per pass untuk memotong fringe sisa cutout."""
    alpha = image.getchannel("A")
    for _ in range(passes):
        alpha = alpha.filter(ImageFilter.MinFilter(3))
    result = image.copy()
    result.putalpha(alpha)
    return result


def _resize_premultiplied(image: Image.Image, target: tuple[int, int]) -> Image.Image:
    """Resize RGBA dengan premultiplied alpha agar tepi tidak ber-halo."""
    premultiplied = image.convert("RGBa")
    resized = premultiplied.resize(target, Image.LANCZOS)
    return resized.convert("RGBA")


def main() -> None:
    source = Image.open(SOURCE).convert("RGBA")
    cleaned = _erode_alpha(source)

    bbox = cleaned.getchannel("A").getbbox()
    if bbox is not None:
        cleaned = cleaned.crop(bbox)

    longest = max(cleaned.size)
    if longest > MAX_SIZE:
        scale = MAX_SIZE / longest
        size = (
            max(1, round(cleaned.width * scale)),
            max(1, round(cleaned.height * scale)),
        )
        cleaned = _resize_premultiplied(cleaned, size)

    TARGET.parent.mkdir(parents=True, exist_ok=True)
    cleaned.save(TARGET, "WEBP", quality=QUALITY, method=6)
    print(f"source={source.size} -> {TARGET.relative_to(ROOT)} {cleaned.size}")
    print(f"bytes={TARGET.stat().st_size}")


if __name__ == "__main__":
    main()
