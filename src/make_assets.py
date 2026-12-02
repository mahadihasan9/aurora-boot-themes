#!/usr/bin/env python3

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
ICONS = ASSETS / "icons"
SLICES = ASSETS / "slices"
S = 4
ICON = 96

TEAL = (126, 227, 208)
VIOLET = (167, 139, 250)
BLUE = (124, 180, 255)
AMBER = (245, 200, 107)
WHITE = (235, 245, 255)

DEJAVU = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
DEJAVU_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

def fnt(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(DEJAVU_BOLD if bold else DEJAVU, size * S)

def rgba(color: tuple[int, int, int], alpha: int) -> tuple[int, int, int, int]:
    return (*color, alpha)

def box(x0: float, y0: float, x1: float, y1: float) -> list[float]:
    return [x0 * S, y0 * S, x1 * S, y1 * S]

def tile(accent: tuple[int, int, int]) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    n = ICON * S
    grad = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    top = (24, 38, 64)
    bottom = (8, 15, 28)
    for y in range(n):
        t = y / max(1, n - 1)
        col = tuple(round(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        gd.line([(0, y), (n, y)], fill=(*col, 224))

    mask = Image.new("L", (n, n), 0)
    ImageDraw.Draw(mask).rounded_rectangle(box(2, 2, 94, 94), radius=21 * S, fill=255)
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    img.paste(grad, (0, 0), mask)

    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        box(2, 2, 94, 94),
        radius=21 * S,
        outline=rgba(accent, 70),
        width=max(1, round(1.4 * S)),
    )
    d.rounded_rectangle(
        box(5, 5, 91, 91),
        radius=18 * S,
        outline=rgba((255, 255, 255), 18),
        width=max(1, round(0.8 * S)),
    )
    return img, d

def centre_text(
    d: ImageDraw.ImageDraw,
    text: str,
    size: int,
    color: tuple[int, int, int, int],
    bold: bool = True,
    cx: float = 48,
    cy: float = 48,
) -> None:
    d.text((cx * S, cy * S), text, font=fnt(size, bold), fill=color, anchor="mm")

def save(img: Image.Image, name: str) -> None:
    img.resize((ICON, ICON), Image.LANCZOS).save(ICONS / f"{name}.png", optimize=True)

def icon_disc(name: str = "vtoyiso") -> None:
    img, d = tile(TEAL)
    d.ellipse(box(27, 27, 69, 69), outline=rgba(TEAL, 225), width=round(4 * S))
    d.ellipse(box(44, 44, 52, 52), fill=rgba(TEAL, 230))
    d.arc(box(31, 31, 65, 65), 205, 265, fill=rgba(WHITE, 120), width=round(1.6 * S))
    save(img, name)

def icon_folder() -> None:
    img, d = tile(AMBER)
    d.rounded_rectangle(box(24, 27, 48, 41), radius=4 * S, fill=rgba(AMBER, 130))
    d.rounded_rectangle(
        box(22, 34, 74, 69),
        radius=6 * S,
        fill=rgba(AMBER, 48),
        outline=rgba(AMBER, 220),
        width=round(2.2 * S),
    )
    d.line(box(30, 47, 66, 47), fill=rgba(AMBER, 110), width=round(1.6 * S))
    save(img, "vtoydir")

def icon_efi() -> None:
    img, d = tile(BLUE)
    d.rounded_rectangle(
        box(26, 32, 70, 64),
        radius=5 * S,
        fill=rgba(BLUE, 38),
        outline=rgba(BLUE, 220),
        width=round(2.2 * S),
    )
    for x in (36, 48, 60):
        d.line(box(x, 26, x, 32), fill=rgba(BLUE, 190), width=round(2 * S))
        d.line(box(x, 64, x, 70), fill=rgba(BLUE, 190), width=round(2 * S))
    centre_text(d, "EFI", 15, rgba(BLUE, 235))
    save(img, "vtoyefi")

def icon_windows(name: str = "windows") -> None:
    img, d = tile(BLUE)
    for x0 in (25, 50):
        for y0 in (27, 52):
            d.rounded_rectangle(
                box(x0, y0, x0 + 20, y0 + 20),
                radius=2 * S,
                fill=rgba(BLUE, 215),
            )
    save(img, name)
    if name == "windows":
        save(img, "vtoywim")

def icon_layers() -> None:
    img, d = tile(VIOLET)
    for i, (x0, y0) in enumerate(((20, 38), (26, 29), (32, 20))):
        d.rounded_rectangle(
            box(x0, y0, x0 + 44, y0 + 26),
            radius=4 * S,
            fill=rgba(VIOLET, 38 + i * 12),
            outline=rgba(VIOLET, 190),
            width=round(1.8 * S),
        )
    save(img, "vtoyimg")

def icon_drive() -> None:
    img, d = tile(BLUE)
    d.rounded_rectangle(
        box(22, 32, 74, 66),
        radius=5 * S,
        outline=rgba(BLUE, 220),
        width=round(2.2 * S),
    )
    d.rounded_rectangle(box(29, 39, 67, 53), radius=3 * S, fill=rgba(BLUE, 38))
    d.ellipse(box(56, 57, 62, 63), fill=rgba(TEAL, 220))
    d.ellipse(box(46, 57, 52, 63), fill=rgba(BLUE, 150))
    save(img, "vtoyvhd")

def icon_ventoy() -> None:
    img, d = tile(TEAL)
    d.polygon(
        [(30 * S, 30 * S), (43 * S, 30 * S), (48 * S, 54 * S),
         (53 * S, 30 * S), (66 * S, 30 * S), (55 * S, 70 * S), (41 * S, 70 * S)],
        fill=rgba(TEAL, 230),
    )
    save(img, "vtoyvtoy")

def icon_return() -> None:
    img, d = tile((143, 168, 200))
    centre_text(d, "↩", 42, rgba((173, 198, 228), 235), bold=False, cy=47)
    save(img, "vtoyret")

def icon_globe() -> None:
    img, d = tile(BLUE)
    d.ellipse(box(25, 25, 71, 71), outline=rgba(BLUE, 225), width=round(2.4 * S))
    d.ellipse(box(39, 25, 57, 71), outline=rgba(BLUE, 150), width=round(1.4 * S))
    d.line(box(25, 48, 71, 48), fill=rgba(BLUE, 150), width=round(1.4 * S))
    d.line(box(28, 35, 68, 35), fill=rgba(BLUE, 90), width=round(1.2 * S))
    d.line(box(28, 61, 68, 61), fill=rgba(BLUE, 90), width=round(1.2 * S))
    save(img, "os")

def icon_penguin() -> None:
    img, d = tile(AMBER)
    d.ellipse(box(32, 21, 64, 74), fill=rgba((12, 18, 30), 245),
              outline=rgba(WHITE, 150), width=round(1.4 * S))
    d.ellipse(box(37, 39, 59, 71), fill=rgba((238, 244, 252), 240))
    d.ellipse(box(38, 29, 46, 38), fill=rgba(WHITE, 245))
    d.ellipse(box(50, 29, 58, 38), fill=rgba(WHITE, 245))
    d.ellipse(box(41, 32, 45, 36), fill=(10, 16, 28, 255))
    d.ellipse(box(51, 32, 55, 36), fill=(10, 16, 28, 255))
    d.polygon([(43 * S, 41 * S), (53 * S, 41 * S), (48 * S, 47 * S)],
              fill=rgba(AMBER, 255))
    d.ellipse(box(34, 69, 44, 76), fill=rgba(AMBER, 235))
    d.ellipse(box(52, 69, 62, 76), fill=rgba(AMBER, 235))
    save(img, "linux")
    save(img, "gnu-linux")
    save(img, "gnu")

def icon_mint() -> None:
    img, d = tile((139, 212, 80))
    leaf = Image.new("RGBA", (ICON * S, ICON * S), (0, 0, 0, 0))
    ld = ImageDraw.Draw(leaf)
    ld.ellipse(box(30, 25, 68, 71), fill=rgba((139, 212, 80), 90),
               outline=rgba((139, 212, 80), 235), width=round(2.2 * S))
    ld.line(box(48, 31, 48, 67), fill=rgba((214, 244, 180), 220), width=round(1.6 * S))
    leaf = leaf.rotate(-32, resample=Image.BICUBIC, center=(48 * S, 48 * S))
    img.alpha_composite(leaf)
    save(img, "linuxmint")

def icon_ubuntu() -> None:
    img, d = tile((233, 84, 32))
    d.ellipse(box(29, 29, 67, 67), outline=rgba((233, 84, 32), 235), width=round(2.6 * S))
    for angle in (90, 210, 330):
        rad = math.radians(angle)
        cx = 48 + math.cos(rad) * 19
        cy = 48 - math.sin(rad) * 19
        d.ellipse(box(cx - 4, cy - 4, cx + 4, cy + 4), fill=rgba((233, 84, 32), 255))
    save(img, "ubuntu")

def icon_arch() -> None:
    img, d = tile((23, 147, 209))
    d.polygon([(48 * S, 23 * S), (74 * S, 73 * S), (22 * S, 73 * S)],
              outline=rgba((23, 147, 209), 235), width=round(2.4 * S))
    d.line(box(48, 28, 48, 65), fill=rgba((23, 147, 209), 130), width=round(1.4 * S))
    save(img, "arch")

def icon_badge(name: str, letter: str, colour: tuple[int, int, int]) -> None:
    img, d = tile(colour)
    size = 40 if len(letter) == 1 else 27
    centre_text(d, letter, size, rgba(colour, 240))
    save(img, name)

def icon_tools() -> None:
    img, d = tile(AMBER)
    cx, cy = 48, 48
    for i in range(8):
        a = math.radians(i * 45)
        x0, y0 = cx + math.cos(a) * 18, cy + math.sin(a) * 18
        x1, y1 = cx + math.cos(a) * 26, cy + math.sin(a) * 26
        d.line(box(x0, y0, x1, y1), fill=rgba(AMBER, 220), width=round(4.6 * S))
    d.ellipse(box(34, 34, 62, 62), fill=rgba((14, 24, 40), 255),
              outline=rgba(AMBER, 220), width=round(3.2 * S))
    d.ellipse(box(43, 43, 53, 53), fill=(10, 16, 28, 255))
    save(img, "tools")
    save(img, "memtest")
    save(img, "uefi-firmware")

def make_icon_slices() -> None:
    c = 12
    n = c * 3
    big = n * S
    radius = 10 * S
    bar_w = round(4 * S)
    names = {
        "nw": (0, 0), "n": (c, 0), "ne": (2 * c, 0),
        "w": (0, c), "c": (c, c), "e": (2 * c, c),
        "sw": (0, 2 * c), "s": (c, 2 * c), "se": (2 * c, 2 * c),
    }

    def card(
        top: tuple[int, int, int],
        top_a: int,
        bottom: tuple[int, int, int],
        bottom_a: int,
        border_a: int,
        bar_top_a: int,
        bar_bottom_a: int,
        shade_a: int,
    ) -> Image.Image:
        grad = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        gd = ImageDraw.Draw(grad)
        for y in range(big):
            t = y / max(1, big - 1)
            col = tuple(round(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
            gd.line([(0, y), (big, y)], fill=(*col, round(top_a * (1 - t) + bottom_a * t)))
        if bar_top_a:
            for y in range(big):
                t = y / max(1, big - 1)
                col = tuple(
                    round(TEAL[i] * (1 - t) + (58, 150, 140)[i] * t) for i in range(3)
                )
                gd.line(
                    [(0, y), (bar_w, y)],
                    fill=(*col, round(bar_top_a * (1 - t) + bar_bottom_a * t)),
                )

        mask = Image.new("L", (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, big - 1, big - 1], radius=radius, fill=255
        )
        img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        img.paste(grad, (0, 0), mask)
        d = ImageDraw.Draw(img)
        d.rounded_rectangle(
            [0, 0, big - 1, big - 1],
            radius=radius,
            outline=rgba(TEAL, border_a),
            width=round(1.4 * S),
        )
        d.line(
            [(c * S, 2 * S), (big - c * S, 2 * S)],
            fill=rgba((255, 255, 255), shade_a),
            width=S,
        )
        return img.resize((n, n), Image.LANCZOS)

    select = card((46, 100, 128), 234, (12, 34, 58), 234, 195, 255, 120, 40)
    item = card((18, 34, 54), 92, (10, 20, 34), 30, 30, 0, 0, 12)

    for key, (x, y) in names.items():
        select.crop((x, y, x + c, y + c)).save(
            SLICES / f"select_{key}.png", optimize=True
        )
        item.crop((x, y, x + c, y + c)).save(
            SLICES / f"item_{key}.png", optimize=True
        )

def make_terminal_slices() -> None:
    c = 28
    n = c * 3
    big = n * S
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, big - 1, big - 1], radius=14 * S, fill=255
    )
    fill = Image.new("RGBA", (big, big), (7, 13, 25, 238))
    img.paste(fill, (0, 0), mask)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        [round(1 * S), round(1 * S), big - round(1 * S), big - round(1 * S)],
        radius=13.5 * S,
        outline=rgba(TEAL, 80),
        width=round(1.2 * S),
    )
    img = img.resize((n, n), Image.LANCZOS)
    names = {
        "nw": (0, 0), "n": (c, 0), "ne": (2 * c, 0),
        "w": (0, c), "c": (c, c), "e": (2 * c, c),
        "sw": (0, 2 * c), "s": (c, 2 * c), "se": (2 * c, 2 * c),
    }
    for key, (x, y) in names.items():
        img.crop((x, y, x + c, y + c)).save(
            SLICES / f"terminal_box_{key}.png", optimize=True
        )

def main() -> None:
    ICONS.mkdir(parents=True, exist_ok=True)
    SLICES.mkdir(parents=True, exist_ok=True)

    icon_disc()
    icon_folder()
    icon_efi()
    icon_windows()
    icon_layers()
    icon_drive()
    icon_ventoy()
    icon_return()
    icon_globe()
    icon_penguin()
    icon_mint()
    icon_ubuntu()
    icon_arch()
    icon_tools()

    badges = [
        ("debian", "D", (215, 10, 83)),
        ("fedora", "f", (81, 162, 218)),
        ("pop", "P", (72, 185, 199)),
        ("kali", "K", (38, 139, 238)),
        ("manjaro", "M", (53, 191, 164)),
        ("opensuse", "S", (115, 186, 37)),
        ("void", "V", (71, 128, 97)),
        ("gentoo", "G", (140, 109, 181)),
        ("elementary", "e", (100, 186, 156)),
        ("zorin", "Z", (21, 166, 216)),
        ("tails", "T", (86, 52, 124)),
        ("centos", "C", (147, 34, 121)),
        ("rocky", "R", (16, 185, 129)),
        ("alpine", "A", (13, 89, 127)),
        ("android", "A", (61, 220, 132)),
        ("freebsd", "F", (171, 43, 40)),
        ("openbsd", "O", (242, 202, 48)),
        ("netbsd", "N", (255, 102, 0)),
        ("mx", "MX", (66, 165, 245)),
        ("kubuntu", "K", (0, 121, 193)),
        ("xubuntu", "X", (0, 68, 170)),
        ("lubuntu", "L", (0, 104, 200)),
        ("raspbian", "R", (197, 26, 74)),
    ]
    for name, letter, colour in badges:
        icon_badge(name, letter, colour)

    make_icon_slices()
    make_terminal_slices()

if __name__ == "__main__":
    main()
