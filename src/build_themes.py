#!/usr/bin/env python3

from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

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
    ("aurora-onsen", "ONSEN", "backgrounds/07-onsen.png"),
    ("aurora-katana", "KATANA", "backgrounds/08-katana.png"),
    ("aurora-sparks", "SPARKS", "backgrounds/09-sparks.png"),
    ("aurora-dawnstreak", "DAWNSTREAK", "backgrounds/10-dawnstreak.png"),
    ("aurora-blossom", "BLOSSOM", "backgrounds/11-blossom.png"),
    ("aurora-chika", "CHIKA", "backgrounds/12-chika.png"),
    ("aurora-chisa", "CHISA", "backgrounds/13-chisa.png"),
    ("aurora-evanescia", "EVANESCIA", "backgrounds/14-evanescia.png"),
    ("aurora-firefly", "FIREFLY", "backgrounds/15-firefly.png"),
    ("aurora-neon-city", "NEON CITY", "backgrounds/16-neon-city.png"),
    ("aurora-victory", "VICTORY", "backgrounds/17-victory.png"),
    ("aurora-victory-2", "VICTORY II", "backgrounds/18-victory-2.png"),
    ("aurora-miku", "MIKU", "backgrounds/19-miku.png"),
    ("aurora-kizuna", "KIZUNA", "backgrounds/20-kizuna.png"),
    ("aurora-crimson", "CRIMSON", "backgrounds/21-crimson.png"),
    ("aurora-enchant", "ENCHANT", "backgrounds/22-enchant.png"),
    ("aurora-autumn", "AUTUMN", "backgrounds/23-autumn.png"),
    ("aurora-raiden", "RAIDEN", "backgrounds/24-raiden.png"),
    ("aurora-rappa", "RAPPA", "backgrounds/25-rappa.png"),
    ("aurora-marina", "MARINA", "backgrounds/26-marina.png"),
    ("aurora-graffiti", "GRAFFITI", "backgrounds/27-graffiti.png"),
    ("aurora-fangyi", "FANGYI", "backgrounds/28-fangyi.png"),
    ("aurora-fangyi-2", "FANGYI II", "backgrounds/29-fangyi-2.png"),
    ("aurora-azure", "AZURE", "backgrounds/30-azure.png"),
    ("aurora-nami", "NAMI", "backgrounds/31-nami.png"),
    ("aurora-olive", "OLIVE", "backgrounds/32-olive.png"),
    ("aurora-momiji", "MOMIJI", "backgrounds/33-momiji.png"),
    ("aurora-sailor", "SAILOR", "backgrounds/34-sailor.png"),
    ("aurora-lucia", "LUCIA", "backgrounds/35-lucia.png"),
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
    bg = Image.open(background).convert("RGBA").resize((1024, 768), Image.LANCZOS)
    W, H = bg.size
    d = ImageDraw.Draw(bg, "RGBA")

    left = round(W * 0.070)
    menu_w = round(W * 0.500)
    top = round(H * 0.250)
    item_h, gap, icon = 44, 20, 36

    d.text((left, round(H * 0.072)), "AURORA", font=font(44, True), fill=(234, 246, 255))
    d.text((round(W * 0.073), round(H * 0.160)), f"{display}  /  MULTIBOOT",
           font=font(16), fill=(111, 227, 208))

    def menu_card(
        height: int,
        top_colour: tuple[int, int, int, int],
        bottom_colour: tuple[int, int, int, int],
        border_alpha: int,
        shade_alpha: int,
        bar: bool,
    ) -> Image.Image:
        card = Image.new("RGBA", (menu_w, height), (0, 0, 0, 0))
        grad = Image.new("RGBA", (menu_w, height))
        pixels = grad.load()
        for y in range(height):
            t = y / max(1, height - 1)
            col = tuple(
                round(top_colour[i] * (1 - t) + bottom_colour[i] * t) for i in range(3)
            )
            alpha = round(top_colour[3] * (1 - t) + bottom_colour[3] * t)
            for x in range(menu_w):
                pixels[x, y] = (*col, alpha)
        mask = Image.new("L", (menu_w, height), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, menu_w - 1, height - 1], radius=10, fill=255
        )
        card = grad.copy()
        card.putalpha(ImageChops.multiply(grad.getchannel("A"), mask))
        md = ImageDraw.Draw(card)
        md.rounded_rectangle(
            [0, 0, menu_w - 1, height - 1],
            radius=10,
            outline=(126, 227, 208, border_alpha),
            width=2,
        )
        md.line(
            [(12, 2), (menu_w - 12, 2)],
            fill=(255, 255, 255, shade_alpha),
            width=1,
        )
        if bar:
            bar_layer = Image.new("RGBA", (4, height))
            bp = bar_layer.load()
            for y in range(height):
                t = y / max(1, height - 1)
                col = tuple(
                    round((126, 227, 208)[i] * (1 - t) + (58, 150, 140)[i] * t)
                    for i in range(3)
                )
                alpha = round(255 * (1 - t) + 120 * t)
                for x in range(4):
                    bp[x, y] = (*col, alpha)
            clipped = Image.new("RGBA", card.size, (0, 0, 0, 0))
            clipped.paste(bar_layer, (0, 0))
            clipped.putalpha(
                ImageChops.multiply(clipped.getchannel("A"), mask)
            )
            card.alpha_composite(clipped)
        return card

    for i, (label, icon_name) in enumerate(ENTRIES[:7]):
        y = top + i * (item_h + gap)
        if i == 0:
            card = menu_card(item_h, (46, 100, 128, 234), (12, 34, 58, 234), 195, 40, True)
        else:
            card = menu_card(item_h, (18, 34, 54, 92), (10, 20, 34, 30), 30, 12, False)
        bg.alpha_composite(card, (left, y))
        colour = (255, 255, 255) if i == 0 else (188, 208, 228)
        ic = Image.open(ICONS / f"{icon_name}.png").convert("RGBA")
        ic = ic.resize((icon, icon), Image.LANCZOS)
        iy = y + (item_h - icon) // 2
        bg.paste(ic, (left + 18, iy), ic)
        d = ImageDraw.Draw(bg, "RGBA")
        d.text((left + 18 + icon + 18, y + item_h // 2), label,
               font=font(22, True), fill=colour, anchor="lm")

    bar_y, bar_h = round(H * 0.880), 26
    d = ImageDraw.Draw(bg, "RGBA")
    d.rectangle([left, bar_y, left + menu_w, bar_y + bar_h],
                fill=(18, 34, 56, 215), outline=(44, 70, 100, 255), width=1)
    d.rectangle([left + 1, bar_y + 1, left + round(menu_w * 0.42), bar_y + bar_h - 1],
                fill=(63, 153, 143, 235))
    d.text((left + menu_w // 2, bar_y + bar_h // 2), "Booting in 10 s",
           font=font(16), fill=(205, 220, 240), anchor="mm")

    hint = "Up/Down  Select     Enter  Boot     F5  Tools     C  Console"
    hint_x = round(W * 0.30)
    hint_y = round(H * 0.935)
    d.text((hint_x, hint_y), hint, font=font(16), fill=(143, 168, 200))

    out.parent.mkdir(parents=True, exist_ok=True)
    bg.convert("RGB").save(out, quality=90, optimize=True)
    print(f"wrote {out.relative_to(ROOT)}")


def build_wallpaper_sheet() -> None:
    files = [ROOT / item[2] for item in DESIGNS]
    cw, ch, cols = 320, 180, 5
    rows = (len(files) + cols - 1) // cols
    sheet = Image.new("RGB", (cw * cols, ch * rows), (4, 7, 13))
    for i, path in enumerate(files):
        im = Image.open(path).convert("RGB").resize((cw, ch), Image.LANCZOS)
        sheet.paste(im, ((i % cols) * cw, (i // cols) * ch))
    DOCS.mkdir(parents=True, exist_ok=True)
    sheet.save(DOCS / "wallpapers.jpg", quality=90, optimize=True)
    print("wrote docs/wallpapers.jpg")


def build_gallery_sheet() -> None:
    files = [PREVIEWS / f"{item[0]}.jpg" for item in DESIGNS]
    cw, ch, cols = 320, 240, 5
    rows = (len(files) + cols - 1) // cols
    sheet = Image.new("RGB", (cw * cols, ch * rows), (4, 7, 13))
    for i, path in enumerate(files):
        im = Image.open(path).convert("RGB").resize((cw, ch), Image.LANCZOS)
        sheet.paste(im, ((i % cols) * cw, (i // cols) * ch))
    DOCS.mkdir(parents=True, exist_ok=True)
    sheet.save(DOCS / "gallery.jpg", quality=90, optimize=True)
    print("wrote docs/gallery.jpg")


def build_slideshow() -> None:
    frames = []
    for item in DESIGNS:
        im = Image.open(PREVIEWS / f"{item[0]}.jpg").convert("RGB")
        im = im.resize((640, 480), Image.LANCZOS)
        frames.append(im.convert("P", palette=Image.ADAPTIVE, colors=96))
    DOCS.mkdir(parents=True, exist_ok=True)
    frames[0].save(
        DOCS / "slideshow.gif",
        save_all=True,
        append_images=frames[1:],
        duration=3000,
        loop=0,
        optimize=True,
        disposal=1,
    )
    print("wrote docs/slideshow.gif")


def build_theme(slug: str, display: str, source: str) -> None:
    dest = THEMES / slug
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)

    shutil.copy2(ROOT / source, dest / "background.png")
    shutil.copytree(ICONS, dest / "icons")
    for name in ("item", "select", "terminal_box"):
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
    build_slideshow()


if __name__ == "__main__":
    main()
