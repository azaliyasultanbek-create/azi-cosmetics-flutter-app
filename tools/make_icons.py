"""Generates the AZI Cosmetics app icon + splash logo and writes the
Android mipmaps and iOS AppIcon set. Run: python3 tools/make_icons.py"""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ROSE = (183, 110, 121)
CREAM = (255, 249, 248)
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"


def draw_logo(size, rounded=True, transparent=False):
    mode = "RGBA" if transparent else "RGB"
    bg = (0, 0, 0, 0) if transparent else ROSE
    img = Image.new(mode, (size, size), bg)
    d = ImageDraw.Draw(img)
    if transparent and rounded:
        d.rounded_rectangle([0, 0, size - 1, size - 1], radius=size // 4, fill=ROSE + (255,))
    # monogram
    font = ImageFont.truetype(FONT, int(size * 0.34))
    text = "AZI"
    box = d.textbbox((0, 0), text, font=font)
    w, h = box[2] - box[0], box[3] - box[1]
    d.text(((size - w) / 2 - box[0], (size - h) / 2 - box[1] - size * 0.04), text, font=font, fill=CREAM)
    # small underline
    y = int(size * 0.64)
    d.rounded_rectangle([size * 0.36, y, size * 0.64, y + size * 0.02], radius=size * 0.01, fill=CREAM)
    return img


assets = ROOT / "assets" / "images"
assets.mkdir(parents=True, exist_ok=True)

icon = draw_logo(1024)
icon.save(assets / "app_icon.png")
draw_logo(768, transparent=True).save(assets / "splash_logo.png")

# Android legacy launcher icons
for folder, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    out = ROOT / "android/app/src/main/res" / f"mipmap-{folder}" / "ic_launcher.png"
    icon.resize((px, px), Image.LANCZOS).save(out)

# iOS AppIcon set (no alpha channel, as App Store requires)
iconset = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
contents = json.loads((iconset / "Contents.json").read_text())
for entry in contents["images"]:
    base = float(entry["size"].split("x")[0])
    scale = int(entry["scale"].replace("x", ""))
    px = round(base * scale)
    icon.resize((px, px), Image.LANCZOS).convert("RGB").save(iconset / entry["filename"])
print("done")
