#!/usr/bin/env python3

from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
THEMES = ROOT / "themes"
PREVIEWS = ROOT / "previews"
DOCS = ROOT / "docs"
ICONS = ASSETS / "icons"

DEJAVU = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
DEJAVU_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

DESIGNS = [
    ("aurora-lakeside", "LAKESIDE", "backgrounds/01-lake.png"),
    ("aurora-night-code", "NIGHT CODE", "backgrounds/02-programmer.png"),
    ("aurora-guardian", "GUARDIAN", "backgrounds/03-guardian.png"),
    ("aurora-starbound", "STARBOUND", "backgrounds/04-elf.png"),
    ("aurora-noir", "NOIR", "backgrounds/05-noir.png"),
    ("aurora-city-lights", "CITY LIGHTS", "backgrounds/06-urban.png"),
]

ENTRIES = [
    ("Linux Mint 22.3 Cinnamon", "linuxmint"),
    ("Windows 11", "windows"),
    ("Ubuntu 24.04 LTS", "ubuntu"),
    ("Debian 12", "debian"),
    ("Arch Linux", "arch"),
    ("Fedora 40 Workstation", "fedora"),
    ("Ventoy Tools", "tools"),
    ("Reboot", "vtoyret"),
]


def font(px: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(DEJAVU_BOLD if bold else DEJAVU, px)


def build_preview(background: Path, display: str, out: Path) -> None:
    bg = Image.open(background).convert("RGB")
    W, H = bg.size
    d = ImageDraw.Draw(bg, "RGBA")

    left = round(W * 0.070)
    menu_w = round(W * 0.420)
    top = round(H * 0.250)
    item_h, gap, icon = 58, 8, 40

    d.text((left, round(H * 0.072)), "AURORA", font=font(44, True), fill=(234, 246, 255))
    d.text((round(W * 0.073), round(H * 0.160)), f"{display}  •  MULTIBOOT",
           font=font(16), fill=(111, 227, 208))

    for i, (label, icon_name) in enumerate(ENTRIES):
        y = top + i * (item_h + gap)
        if i == 0:
            d.rounded_rectangle(
                [left, y, left + menu_w, y + item_h], radius=18,
                fill=(27, 58, 92, 205), outline=(126, 227, 208, 165), width=2,
            )
            d.line(
                [(left + 20, y + 2), (left + menu_w - 20, y + 2)],
                fill=(255, 255, 255, 34), width=1,
            )
        colour = (255, 255, 255) if i == 0 else (175, 198, 224)
        ic = Image.open(ICONS / f"{icon_name}.png").convert("RGBA")
        ic = ic.resize((icon, icon), Image.LANCZOS)
        iy = y + (item_h - icon) // 2
        bg.paste(ic, (left + 18, iy), ic)
        d = ImageDraw.Draw(bg, "RGBA")
        d.text((left + 18 + icon + 18, y + item_h // 2), label,
               font=font(26, True), fill=colour, anchor="lm")

    bar_y, bar_h = round(H * 0.880), 26
    d = ImageDraw.Draw(bg, "RGBA")
    d.rectangle([left, bar_y, left + menu_w, bar_y + bar_h],
                fill=(18, 34, 56, 215), outline=(44, 70, 100, 255), width=1)
    d.rectangle([left + 1, bar_y + 1, left + round(menu_w * 0.42), bar_y + bar_h - 1],
                fill=(63, 153, 143, 235))
    d.text((left + menu_w // 2, bar_y + bar_h // 2), "Autoboot in 10 s",
           font=font(16), fill=(205, 220, 240), anchor="mm")

    hint = "↑ ↓  Select     Enter  Boot     F5  Tools     C  Console"
    hint_y = round(H * 0.935)
    d.rectangle([left - 8, hint_y - 7, left + menu_w, hint_y + 27],
                fill=(5, 10, 19, 205))
    d.text((left, hint_y), hint, font=font(16), fill=(143, 168, 200))

    out.parent.mkdir(parents=True, exist_ok=True)
    bg.save(out, quality=90, optimize=True)
    print(f"wrote {out.relative_to(ROOT)}")


def build_wallpaper_sheet() -> None:
    files = [ROOT / item[2] for item in DESIGNS]
    cw, ch = 640, 360
    sheet = Image.new("RGB", (cw * 3, ch * 2), (4, 7, 13))
    for i, path in enumerate(files):
        im = Image.open(path).convert("RGB").resize((cw, ch), Image.LANCZOS)
        sheet.paste(im, ((i % 3) * cw, (i // 3) * ch))
    DOCS.mkdir(parents=True, exist_ok=True)
    sheet.save(DOCS / "wallpapers.jpg", quality=90, optimize=True)
    print("wrote docs/wallpapers.jpg")


def build_gallery_sheet() -> None:
    files = [PREVIEWS / f"{item[0]}.jpg" for item in DESIGNS]
    cw, ch = 640, 360
    sheet = Image.new("RGB", (cw * 3, ch * 2), (4, 7, 13))
    for i, path in enumerate(files):
        im = Image.open(path).convert("RGB").resize((cw, ch), Image.LANCZOS)
        sheet.paste(im, ((i % 3) * cw, (i // 3) * ch))
    DOCS.mkdir(parents=True, exist_ok=True)
    sheet.save(DOCS / "gallery.jpg", quality=90, optimize=True)
    print("wrote docs/gallery.jpg")


def build_theme(slug: str, display: str, source: str) -> None:
    dest = THEMES / slug
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)

    shutil.copy2(ROOT / source, dest / "background.png")
    shutil.copytree(ICONS, dest / "icons")
    for name in ("select", "terminal_box"):
        for png in sorted((ASSETS / "slices").glob(f"{name}_*.png")):
            shutil.copy2(png, dest / png.name)
    for pf2 in sorted((ASSETS / "fonts").glob("*.pf2")):
        shutil.copy2(pf2, dest / pf2.name)

    ventoy = (ROOT / "src" / "theme-ventoy.txt.in").read_text(encoding="utf-8")
    grub = (ROOT / "src" / "theme-grub.txt.in").read_text(encoding="utf-8")
    (dest / "theme.txt").write_text(ventoy.replace("{{DESIGN}}", display), encoding="utf-8")
    (dest / "theme-grub.txt").write_text(grub.replace("{{DESIGN}}", display), encoding="utf-8")

    build_preview(dest / "background.png", display, PREVIEWS / f"{slug}.jpg")


def main() -> None:
    for slug, display, source in DESIGNS:
        build_theme(slug, display, source)
    build_wallpaper_sheet()
    build_gallery_sheet()


if __name__ == "__main__":
    main()
