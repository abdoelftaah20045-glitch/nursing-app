#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
apply_brand.py — يطبّق الاسم والشعار على التطبيق كله من مصدر واحد.

لماذا سكربت بايثون وليس `dart run flutter_launcher_icons`؟
لأن هذا السكربت يجب أن يعمل على أي جهاز (حتى بلا Flutter)، ويكتب في نفس
الوقت: ملفات الترجمة، والملفات المولّدة منها، واسم أندرويد، واسم iOS،
وكل مقاسات الأيقونة، وشاشة الإقلاع.

الاستخدام:
  python3 scripts/apply_brand.py --ar "دافونا" --latin "Dafona" \
      --icon path/to/icon_1024.png [--mark path/to/mark.png] [--splash path.png]

- --icon: صورة 1024×1024 كاملة (أيقونة iOS وأندرويد القديمة).
- --mark: العلامة على خلفية شفافة (اختياري). لو لم تُمرَّر تُشتق من --icon
  بجعل لون البلاطة شفافًا، فتبدو الأيقونة التكيّفية مطابقة للأصل.
- --splash: صورة شاشة البداية للمتجر (اختياري، تُحفظ في docs/brand ولا تُحزم
  داخل التطبيق: شاشة الإقلاع الحقيقية مرسومة من splash_mark + لون العلامة).

ما لا يلمسه: applicationId / bundle id، ولا الثيم، ولا روابط العودة.
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "app"
LANGS = ["ar", "en", "de", "es", "fr"]

# مقاسات أندرويد
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
ADAPTIVE = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
SPLASH = {"mdpi": 288, "hdpi": 432, "xhdpi": 576, "xxhdpi": 864, "xxxhdpi": 1152}

BRAND_BLUE = "#0B5FD9"

# نسبة العلامة من ضلع المربع في الأيقونة التكيّفية وشاشة الإقلاع.
# أندرويد يقصّ المنطقة المرئية إلى دايرة قطرها 66% من المربع، فنترك هامشًا.
ADAPTIVE_MARK_FILL = 0.64
SPLASH_MARK_FILL = 0.55


def fail(msg: str) -> "NoReturn":
    print(f"خطأ: {msg}", file=sys.stderr)
    raise SystemExit(1)


def save_png(im: Image.Image, path: Path, mode: str = "RGBA") -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    out = im.convert(mode)
    out.save(path, "PNG", optimize=True)
    print(f"  {path.relative_to(ROOT)}  {out.size[0]}×{out.size[1]}")


def square(im: Image.Image, side: int) -> Image.Image:
    return im.resize((side, side), Image.LANCZOS)


def derive_mark(icon: Image.Image) -> Image.Image:
    """العلامة = الأيقونة بعد جعل لون البلاطة شفافًا."""
    icon = icon.convert("RGBA")
    tile = icon.getpixel((2, icon.size[1] // 2))  # لون البلاطة من الحافة
    px = icon.load()
    w, h = icon.size
    tr, tg, tb = tile[0], tile[1], tile[2]
    # الشفافية = مدى بُعد اللون عن لون البلاطة، فالحدود الناعمة تفضل ناعمة.
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            dist = abs(r - tr) + abs(g - tg) + abs(b - tb)
            new_alpha = min(255, dist * 255 // 400)
            px[x, y] = (r, g, b, min(a, new_alpha))
    return icon


def mark_on_canvas(mark: Image.Image, side: int, fill_ratio: float) -> Image.Image:
    """العلامة متمركزة داخل مربع، وطولها fill_ratio من ضلع المربع."""
    bbox = mark.split()[3].getbbox()
    if not bbox:
        fail("العلامة فاضية — مفيش بكسلات ظاهرة")
    cropped = mark.crop(bbox)
    cw, ch = cropped.size
    target = int(side * fill_ratio)
    scale = target / max(cw, ch)
    new = (max(1, round(cw * scale)), max(1, round(ch * scale)))
    resized = cropped.resize(new, Image.LANCZOS)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(resized, ((side - new[0]) // 2, (side - new[1]) // 2), resized)
    return canvas


def set_arb_title(lang: str, title: str) -> None:
    path = APP / "lib" / "l10n" / f"app_{lang}.arb"
    data = json.loads(path.read_text(encoding="utf-8"))
    data["appTitle"] = title
    path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"  {path.relative_to(ROOT)}: appTitle = {title}")


def set_generated_title(lang: str, title: str) -> None:
    """الملفات المولّدة من gen-l10n مرفوعة في المستودع، فنحدّثها معها."""
    path = APP / "lib" / "l10n" / "generated" / f"app_localizations_{lang}.dart"
    text = path.read_text(encoding="utf-8")
    new, n = re.subn(
        r"String get appTitle => '.*?';",
        "String get appTitle => '" + title.replace("\\", "\\\\").replace("'", "\\'") + "';",
        text,
    )
    if n != 1:
        fail(f"متوقع سطر appTitle واحد في {path.name}، وجدت {n}")
    path.write_text(new, encoding="utf-8")
    print(f"  {path.relative_to(ROOT)}: appTitle = {title}")


def set_android_name(name: str, rel: str) -> None:
    path = APP / "android" / "app" / "src" / "main" / "res" / rel
    text = path.read_text(encoding="utf-8")
    new, n = re.subn(
        r'<string name="app_name">.*?</string>',
        f'<string name="app_name">{name}</string>',
        text,
    )
    if n != 1:
        fail(f"متوقع app_name واحد في {rel}")
    path.write_text(new, encoding="utf-8")
    print(f"  {rel}: {name}")


def set_ios_name(name: str) -> None:
    path = APP / "ios" / "Runner" / "Info.plist"
    text = path.read_text(encoding="utf-8")
    new, n = re.subn(
        r"(<key>CFBundleDisplayName</key>\s*<string>).*?(</string>)",
        lambda m: m.group(1) + name + m.group(2),
        text,
        flags=re.S,
    )
    if n != 1:
        fail("متوقع CFBundleDisplayName واحد في Info.plist")
    path.write_text(new, encoding="utf-8")
    print(f"  Info.plist CFBundleDisplayName: {name}")


def load_mark(path: Path | None, icon: Image.Image) -> Image.Image:
    """العلامة الشفافة: من ملف SVG/PNG لو موجود، وإلا تُشتق من الأيقونة."""
    if path is None:
        return derive_mark(icon)
    if not path.is_file():
        fail(f"ملف العلامة غير موجود: {path}")
    if path.suffix.lower() == ".svg":
        out = Path("/tmp") / "brand_mark_render.png"
        rc = subprocess.run(
            [
                "magick",
                "-background",
                "none",
                str(path),
                "-resize",
                "2048x2048",
                str(out),
            ],
            capture_output=True,
        )
        if rc.returncode != 0:
            fail("فشل تحويل SVG: " + rc.stderr.decode("utf-8", "replace")[:300])
        return Image.open(out).convert("RGBA")
    return Image.open(path).convert("RGBA")


def build_icons(icon_path: Path, mark_path: Path | None) -> None:
    icon = Image.open(icon_path).convert("RGBA")
    if icon.size != (1024, 1024):
        fail(f"الأيقونة لازم تكون 1024×1024، دي {icon.size}")

    mark = load_mark(mark_path, icon)

    # 1) صورة العلامة الواحدة داخل التطبيق + نسخة شفافة للتكيّفية.
    #    العلامة تُصغَّر إلى 60% من المربع: أندرويد يقصّ الأيقونة التكيّفية
    #    إلى دايرة/مربع، فأي حاجة بره المنطقة الآمنة بتتقص.
    save_png(icon, APP / "assets" / "branding" / "logo.png")
    mark_asset = mark_on_canvas(mark, 1024, ADAPTIVE_MARK_FILL)
    save_png(mark_asset, APP / "assets" / "branding" / "logo_mark.png")

    res = APP / "android" / "app" / "src" / "main" / "res"

    # 2) أيقونة أندرويد القديمة (قبل أندرويد 8)
    for density, side in LEGACY.items():
        save_png(square(icon, side), res / f"mipmap-{density}" / "ic_launcher.png")

    # 3) الطبقة الأمامية للأيقونة التكيّفية (أندرويد 8+)
    for density, side in ADAPTIVE.items():
        save_png(
            square(mark_asset, side),
            res / f"drawable-{density}" / "ic_launcher_foreground.png",
        )

    # 4) لون الخلفية للأيقونة التكيّفية
    (res / "values" / "colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{BRAND_BLUE}</color>\n'
        '    <color name="brand_splash">#0B5FD9</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )
    print(f"  values/colors.xml: ic_launcher_background = {BRAND_BLUE}")

    # ملف الأيقونة التكيّفية نفسه: بلا inset إضافي، لأن العلامة مضبوطة
    # الحجم بالفعل (أي هامش زائد هنا يخلي الأيقونة أصغر من اللازم).
    (res / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '  <background android:drawable="@color/ic_launcher_background"/>\n'
        '  <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )
    print("  mipmap-anydpi-v26/ic_launcher.xml: بلا inset")

    # 5) شعار شاشة الإقلاع (أندرويد 12+ وأقل)
    for density, side in SPLASH.items():
        save_png(
            mark_on_canvas(mark, side, SPLASH_MARK_FILL),
            res / f"drawable-{density}" / "splash_mark.png",
        )

    # 6) أيقونات iOS من الملف المخصص لآبل (مليان بلا شفافية)
    ios_src = APP / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    contents = json.loads((ios_src / "Contents.json").read_text(encoding="utf-8"))
    master = icon
    for entry in contents["images"]:
        filename = entry.get("filename")
        if not filename:
            continue
        side_pt = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        side = round(side_pt * scale)
        save_png(square(master, side), ios_src / filename, mode="RGB")


def main() -> None:
    parser = argparse.ArgumentParser(description="تطبيق اسم وشعار التطبيق")
    parser.add_argument("--ar", help="الاسم العربي")
    parser.add_argument("--latin", help="الاسم اللاتيني")
    parser.add_argument(
        "--skip-name",
        action="store_true",
        help="الأيقونات وشاشة البداية فقط، بلا تغيير الاسم (للتجهيز قبل الاعتماد)",
    )
    parser.add_argument("--icon", required=True, help="أيقونة 1024×1024")
    parser.add_argument("--mark", help="العلامة على خلفية شفافة")
    parser.add_argument("--splash", help="صورة شاشة البداية للمتجر")
    parser.add_argument(
        "--de", help="اسم ألماني مختلف (افتراضيًا اللاتيني)"
    )
    parser.add_argument("--es", help="اسم إسباني مختلف (افتراضيًا اللاتيني)")
    parser.add_argument("--fr", help="اسم فرنسي مختلف (افتراضيًا اللاتيني)")
    args = parser.parse_args()

    icon_path = Path(args.icon).expanduser()
    if not icon_path.is_file():
        fail(f"ملف الأيقونة غير موجود: {icon_path}")

    if not args.skip_name and (not args.ar or not args.latin):
        fail("لازم --ar و --latin، أو --skip-name")

    names = {
        "ar": args.ar,
        "en": args.latin,
        "de": args.de or args.latin,
        "es": args.es or args.latin,
        "fr": args.fr or args.latin,
    }

    if not args.skip_name:
        print("== الاسم في الترجمة والملفات المولّدة ==")
        for lang, name in names.items():
            set_arb_title(lang, name)
            set_generated_title(lang, name)

        print("== اسم الأيقونة على أندرويد ==")
        set_android_name(args.ar, "values/strings.xml")
        set_android_name(args.latin, "values-en/strings.xml")

        print("== اسم التطبيق على iOS ==")
        set_ios_name(args.latin)

    print("== الأيقونات ==")
    build_icons(icon_path, Path(args.mark).expanduser() if args.mark else None)

    if args.splash:
        splash = Path(args.splash).expanduser()
        if not splash.is_file():
            fail(f"ملف شاشة البداية غير موجود: {splash}")
        dest = ROOT / "docs" / "brand" / "splash_1284x2778.png"
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(splash, dest)
        print(f"  {dest.relative_to(ROOT)}")

    if args.skip_name:
        print("\nتم. الأيقونات وشاشة البداية فقط — الاسم كما هو.")
    else:
        print(f"\nتم. الاسم الآن: {args.ar} / {args.latin}")


if __name__ == "__main__":
    main()
