"""Generate the placeholder pixel-art textures used by the lighting sandbox."""

from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "sandbox"


def _clamp(value: float) -> int:
    return max(0, min(255, int(value)))


def _normal_map(image: Image.Image, strength: float = 3.0) -> Image.Image:
    gray = image.convert("L")
    width, height = gray.size
    pixels = gray.load()
    normal = Image.new("RGB", (width, height))
    target = normal.load()
    for y in range(height):
        for x in range(width):
            left = pixels[(x - 1) % width, y]
            right = pixels[(x + 1) % width, y]
            top = pixels[x, (y - 1) % height]
            bottom = pixels[x, (y + 1) % height]
            dx = (left - right) / 255.0 * strength
            dy = (top - bottom) / 255.0 * strength
            length = math.sqrt(dx * dx + dy * dy + 1.0)
            target[x, y] = (
                _clamp((dx / length * 0.5 + 0.5) * 255),
                _clamp((dy / length * 0.5 + 0.5) * 255),
                _clamp((1.0 / length * 0.5 + 0.5) * 255),
            )
    return normal


def _crate() -> Image.Image:
    rng = random.Random(7)
    image = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    pixel = image.load()
    for y in range(32):
        for x in range(32):
            if 2 <= x < 30 and 2 <= y < 30:
                base = 104 - (x * 2) + rng.randint(-4, 4)
                pixel[x, y] = (_clamp(base), _clamp(base * 0.7), _clamp(base * 0.45), 255)
    for x in range(2, 30):
        for y in (2, 3, 15, 16, 28, 29):
            pixel[x, y] = (58, 39, 24, 255)
            pixel[x, y - 1] = (132, 96, 62, 255)
    for x in (2, 3, 15, 16, 28, 29):
        for y in range(2, 30):
            pixel[x, y] = (58, 39, 24, 255)
    for corner in ((4, 4), (27, 4), (4, 27), (27, 27)):
        pixel[corner] = (150, 150, 158, 255)
    return image


def _stone() -> Image.Image:
    rng = random.Random(11)
    image = Image.new("RGBA", (32, 32), (46, 50, 62, 255))
    pixel = image.load()
    for y in range(32):
        for x in range(32):
            shade = rng.randint(-6, 6)
            pixel[x, y] = (_clamp(50 + shade), _clamp(54 + shade), _clamp(68 + shade), 255)
    for y in (0, 10, 21, 31):
        for x in range(32):
            pixel[x, y] = (32, 35, 44, 255)
    for x in (0, 16, 31):
        for y in range(32):
            offset = 5 if (y // 11) % 2 else 0
            if (x + offset) % 16 == 0:
                pixel[x, y] = (32, 35, 44, 255)
    for y in (1, 11, 22):
        for x in range(32):
            pixel[x, y] = (74, 79, 96, 255)
    return image


def _tile_strip(tile: Image.Image, columns: int, rows: int) -> Image.Image:
    image = Image.new("RGBA", (tile.width * columns, tile.height * rows), (0, 0, 0, 0))
    for row in range(rows):
        for column in range(columns):
            image.paste(tile, (column * tile.width, row * tile.height))
    return image


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    crate = _crate()
    stone = _stone()
    assets = {
        "crate": crate,
        "stone": stone,
        "floor": _tile_strip(stone, 20, 2),
        "wall": _tile_strip(stone, 1, 4),
    }
    for name, image in assets.items():
        image.save(OUT / f"{name}.png")
        _normal_map(image).save(OUT / f"{name}_normal.png")
    print(f"wrote placeholder textures to {OUT}")


if __name__ == "__main__":
    main()
