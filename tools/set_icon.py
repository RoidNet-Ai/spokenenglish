#!/usr/bin/env python3
"""Writes one square source image into every place the app and the stores read.

    python3 tools/set_icon.py path/to/icon-1024.png

Android gets the legacy launcher icon at five densities plus an adaptive icon:
the artwork itself as the foreground on a solid background, so the launcher can
mask it to its own shape without a plate behind it. iOS gets the full AppIcon
set from the same file. The 1024 master is kept at assets/icon/icon.png.

The source must be a square PNG, at least 1024x1024. Nothing here draws an
icon: it only scales the file an image model produced.
"""
import os
import shutil
import sys

from PIL import Image

RES = "android/app/src/main/res"
IOS = "ios/Runner/Assets.xcassets/AppIcon.appiconset"

LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
# 108dp adaptive canvas; the artwork sits at 66% so a mask never cuts it.
FOREGROUND = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

IOS_SIZES = {
    "Icon-App-20x20@1x.png": 20, "Icon-App-20x20@2x.png": 40, "Icon-App-20x20@3x.png": 60,
    "Icon-App-29x29@1x.png": 29, "Icon-App-29x29@2x.png": 58, "Icon-App-29x29@3x.png": 87,
    "Icon-App-40x40@1x.png": 40, "Icon-App-40x40@2x.png": 80, "Icon-App-40x40@3x.png": 120,
    "Icon-App-60x60@2x.png": 120, "Icon-App-60x60@3x.png": 180,
    "Icon-App-76x76@1x.png": 76, "Icon-App-76x76@2x.png": 152,
    "Icon-App-83.5x83.5@2x.png": 167,
    "Icon-App-1024x1024@1x.png": 1024,
    "Icon-App-50x50@1x.png": 50, "Icon-App-50x50@2x.png": 100,
    "Icon-App-57x57@1x.png": 57, "Icon-App-57x57@2x.png": 114,
    "Icon-App-72x72@1x.png": 72, "Icon-App-72x72@2x.png": 144,
}


def main(src: str) -> int:
    img = Image.open(src).convert("RGBA")
    if img.width != img.height or img.width < 1024:
        print(f"::error::{src} must be square and at least 1024px (is {img.size})")
        return 1
    master = img.resize((1024, 1024), Image.LANCZOS)
    os.makedirs("assets/icon", exist_ok=True)
    master.save("assets/icon/icon.png")
    os.makedirs("store", exist_ok=True)
    master.save("store/icon-1024.png")

    for density, size in LEGACY.items():
        d = f"{RES}/mipmap-{density}"
        os.makedirs(d, exist_ok=True)
        img.resize((size, size), Image.LANCZOS).save(f"{d}/ic_launcher.png")

    for density, size in FOREGROUND.items():
        d = f"{RES}/mipmap-{density}"
        os.makedirs(d, exist_ok=True)
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        inner = int(size * 0.66)
        art = img.resize((inner, inner), Image.LANCZOS)
        off = (size - inner) // 2
        canvas.paste(art, (off, off), art)
        canvas.save(f"{d}/ic_launcher_foreground.png")

    anydpi = f"{RES}/mipmap-anydpi-v26"
    os.makedirs(anydpi, exist_ok=True)
    xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n'
    )
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        with open(f"{anydpi}/{name}", "w", encoding="utf-8") as fh:
            fh.write(xml)

    values = f"{RES}/values"
    os.makedirs(values, exist_ok=True)
    with open(f"{values}/colors.xml", "w", encoding="utf-8") as fh:
        fh.write(
            '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
            '    <color name="ic_launcher_background">#2563EB</color>\n'
            '</resources>\n'
        )

    for name, size in IOS_SIZES.items():
        path = f"{IOS}/{name}"
        if not os.path.exists(path):
            continue
        img.resize((size, size), Image.LANCZOS).convert("RGB").save(path)

    if os.path.exists(src) and os.path.abspath(src) != os.path.abspath("assets/icon/icon.png"):
        shutil.copyfile(src, "store/icon-source.png")
    print("icon written: android mipmaps + adaptive, ios appiconset, assets/icon/icon.png")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
