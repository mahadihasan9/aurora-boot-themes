#!/usr/bin/env python3

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageOps

W, H = 1920, 1080

def build(src: Path) -> Image.Image:
    im = ImageOps.exif_transpose(Image.open(src)).convert("RGB")

    target = W / H
    width, height = im.size
    if width / height > target:
        new_width = round(height * target)
        left = (width - new_width) // 2
        im = im.crop((left, 0, left + new_width, height))
    elif width / height < target:
        new_height = round(width / target)
        top = (height - new_height) // 2
        im = im.crop((0, top, width, top + new_height))
    im = im.resize((W, H), Image.LANCZOS)

    im = ImageEnhance.Color(im).enhance(1.12)
    im = ImageEnhance.Contrast(im).enhance(1.03)
    im = ImageEnhance.Brightness(im).enhance(0.92)

    a = np.asarray(im).astype(np.float32)
    x = np.arange(W, dtype=np.float32)[None, :] / W
    y = np.arange(H, dtype=np.float32)[:, None] / H

    left = 0.75 * np.clip((0.64 - x) / 0.19, 0, 1)
    bottom = np.clip((y - 0.70) / 0.30, 0, 1) ** 1.5 * 0.68
    top = np.clip((0.24 - y) / 0.24, 0, 1) ** 1.4 * 0.30
    d = np.sqrt(((x - 0.55) * 1.05) ** 2 + ((y - 0.45) * 1.25) ** 2)
    vignette = np.clip(d - 0.38, 0, 1) ** 1.5 * 0.30

    layers = np.broadcast_arrays(left, bottom, top, vignette)
    shade = np.clip(np.maximum.reduce(layers), 0, 0.86)
    a *= (1.0 - shade)[..., None]

    out = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB")

    draw = ImageDraw.Draw(out, "RGBA")
    y0 = round(H * 0.205)
    draw.rectangle(
        [round(W * 0.070), y0, round(W * 0.152), y0 + 2],
        fill=(126, 227, 208, 115),
    )
    draw.rectangle(
        [round(W * 0.070), y0, round(W * 0.098), y0 + 2],
        fill=(126, 227, 208, 190),
    )
    return out

def main() -> int:
    if len(sys.argv) not in (2, 3):
        print("usage: make_background.py <source-image> [output.png]")
        return 2
    src = Path(sys.argv[1])
    dest = Path(sys.argv[2]) if len(sys.argv) == 3 else Path("background.png")
    if not src.is_file():
        print(f"error: source image not found: {src}", file=sys.stderr)
        return 1
    build(src).save(dest, format="PNG", optimize=True)
    print(f"wrote {dest} ({dest.stat().st_size / 1024 / 1024:.2f} MiB)")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
