#!/usr/bin/env python3
"""Repack the Xash3D iOS ipa into an app called "CS 1.6" with a new icon."""

import os
import plistlib
import zipfile

from PIL import Image

APP = "Payload/Launcher.app"
SRC_IPA = "xash.ipa"
ICON = "icon-src.jpg"
OUT_IPA = "CS16-iOS-1.6.ipa"

SIZES = {
    "AppIcon20x20@2x.png": 40,
    "AppIcon20x20@3x.png": 60,
    "AppIcon29x29@2x.png": 58,
    "AppIcon29x29@3x.png": 87,
    "AppIcon40x40@2x.png": 80,
    "AppIcon40x40@3x.png": 120,
    "AppIcon60x60@2x.png": 120,
    "AppIcon60x60@3x.png": 180,
    "AppIcon76x76@2x.png": 152,
    "AppIcon83.5x83.5@2x.png": 167,
    "iTunesArtwork@2x.png": 1024,
}


def make_zip(path, root):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for folder, _, files in os.walk(root):
            for name in files:
                full = os.path.join(folder, name)
                z.write(full, os.path.relpath(full, root))


def main():
    with zipfile.ZipFile(SRC_IPA) as z:
        z.extractall("work")

    app_dir = os.path.join("work", APP)

    # The art has rounded corners drawn in. Crop them away.
    src = Image.open(ICON).convert("RGB")
    w, h = src.size
    c = int(w * 0.09)
    base = src.crop((c, c, w - c, h - c)).resize((1024, 1024), Image.LANCZOS)

    for name, px in SIZES.items():
        base.resize((px, px), Image.LANCZOS).save(os.path.join(app_dir, name))

    plist_path = os.path.join(app_dir, "Info.plist")
    with open(plist_path, "rb") as f:
        info = plistlib.load(f)

    info["CFBundleDisplayName"] = "CS 1.6"
    info["CFBundleName"] = "CS 1.6"
    info["CFBundleIdentifier"] = "com.feruz.cs16"
    info.pop("CFBundleIconName", None)
    phone_icons = ["AppIcon60x60", "AppIcon40x40", "AppIcon29x29", "AppIcon20x20"]
    pad_icons = ["AppIcon60x60", "AppIcon76x76", "AppIcon83.5x83.5", "AppIcon40x40",
                 "AppIcon29x29", "AppIcon20x20"]
    info["CFBundleIcons"] = {
        "CFBundlePrimaryIcon": {"CFBundleIconFiles": phone_icons, "UIPrerenderedIcon": False}
    }
    info["CFBundleIcons~ipad"] = {
        "CFBundlePrimaryIcon": {"CFBundleIconFiles": pad_icons, "UIPrerenderedIcon": False}
    }
    info["UIFileSharingEnabled"] = True
    info["LSSupportsOpeningDocumentsInPlace"] = True

    with open(plist_path, "wb") as f:
        plistlib.dump(info, f, fmt=plistlib.FMT_BINARY)

    make_zip(OUT_IPA, "work")
    print("wrote", OUT_IPA, os.path.getsize(OUT_IPA), "bytes")
    print("name:", info["CFBundleDisplayName"], "id:", info["CFBundleIdentifier"])


if __name__ == "__main__":
    main()
