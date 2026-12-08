"""Particles, decals, light shafts and full-screen effects."""

from __future__ import annotations

import math
import random

from .draw import C, ellipse, line, new, poly, rect, save


def _frames(name: str, count: int, width: int, height: int, painter, normal: bool = False) -> None:
    for index in range(count):
        image = new(width, height)
        painter(image, index, count)
        save(image, f"fx/{name}_{index:02d}.png", with_normal=normal)


def generate() -> None:
    def blood_drop(img, index, count):
        rect(img, 1, 1, 2, 3, C["fresh_blood"])
        rect(img, 1, 3, 2, 4, C["blood_shadow"])

    _frames("blood_drop", 2, 4, 4, blood_drop)

    for variant, seed in enumerate((71, 72, 73)):
        image = new(16, 16)
        rng = random.Random(seed)
        for _ in range(10):
            x = rng.randint(2, 12)
            y = rng.randint(3, 12)
            radius = rng.randint(1, 2)
            ellipse(image, x - radius, y - radius, x + radius, y + radius, C["fresh_blood"])
        ellipse(image, 6, 5, 10, 9, C["blood_shadow"])
        save(image, f"fx/blood_splat_{variant:02d}.png", with_normal=False)

    _frames("dust", 2, 4, 4, lambda img, i, n: rect(img, 1, 1, 2, 2, C["steel_highlight"]))
    def footstep(img, index, count):
        alpha = 110 - index * 30
        rect(img, 5 + index, 3, 11 + index, 5, (147, 180, 196, alpha))
        rect(img, 6 + index, 1, 10 + index, 3, (147, 180, 196, alpha))

    _frames("footstep", 2, 16, 8, footstep)

    def ember(img, index, count):
        color = C["fire_highlight"] if index % 2 else C["fire_light"]
        rect(img, 2, 0, 3, 1, color)
        rect(img, 2, 1, 3, 2, C["fire_core"])
        rect(img, 1, 2, 2, 3, (255, 196, 107, 210))
        rect(img, 1, 3, 1, 3, (255, 196, 107, 150))
        rect(img, 0, 3, 0, 3, (255, 154, 62, 100))

    _frames("ember", 2, 4, 4, ember)

    def smoke(img, index, count):
        alpha = 80 + index * 20
        ellipse(img, 1 + index, 6, 10 + index, 15, (154, 161, 173, alpha))
        ellipse(img, 5, 2 + index, 14, 11, (198, 219, 227, max(40, alpha - 25)))
        ellipse(img, 7 + index, 5, 15, 13, (110, 116, 128, max(30, alpha - 40)))

    _frames("smoke", 3, 16, 16, smoke)

    def fire(img, index, count):
        sway = int(math.sin(index / count * math.tau) * 2)
        poly(img, [(4, 23), (2, 14), (8 + sway, 4), (13, 13), (12, 23)], C["fire_core"])
        poly(img, [(6, 23), (5, 16), (9, 9), (11, 16), (10, 23)], C["fire_light"])
        rect(img, 7, 16, 9, 23, C["fire_highlight"])

    _frames("fire", 3, 16, 24, fire)

    def garlic_cloud(img, index, count):
        alpha = 160 - index * 30
        for x, y, r in ((8, 14, 7), (18, 10, 8), (25, 18, 6), (12, 23, 6)):
            ellipse(img, x - r, y - r, x + r, y + r, (60, 91, 58, alpha))
            ellipse(img, x - r + 2, y - r + 2, x + r - 1, y + r - 1, (111, 138, 85, alpha))
        rect(img, 14, 8, 18, 11, (198, 219, 227, max(40, alpha - 80)))

    _frames("garlic_cloud", 3, 32, 32, garlic_cloud)

    def cross_pulse(img, index, count):
        radius = 3 + index * 3
        alpha = 220 - index * 45
        rect(img, 15, 16 - radius, 17, 16 + radius, (255, 196, 107, alpha))
        rect(img, 16 - radius, 15, 16 + radius, 17, (255, 196, 107, alpha))
        rect(img, 15, 15, 17, 17, (255, 236, 190, alpha))

    _frames("cross_pulse", 3, 32, 32, cross_pulse)
    _frames(
        "cross_beam",
        2,
        32,
        32,
        lambda img, i, n: line(img, [(16, 2), (16, 30)], (255, 196, 107, 190 - i * 80), width=2),
    )

    def vampiris(img, index, count):
        radius = 8 + index * 7
        alpha = 230 - index * 50
        for angle in range(0, 360, 20):
            x = 32 + int(math.cos(math.radians(angle)) * radius)
            y = 32 + int(math.sin(math.radians(angle)) * radius)
            rect(img, x - 1, y - 1, x + 1, y + 1, (255, 196, 107, max(alpha, 40)))
        ellipse(img, 32 - radius // 3, 32 - radius // 3, 32 + radius // 3, 32 + radius // 3,
                (255, 154, 62, max(alpha - 60, 30)))

    _frames("vampiris_burst", 4, 64, 64, vampiris)

    def bark(img, index, count):
        radius = 3 + index * 6
        alpha = 210 - index * 50
        for angle in range(200, 341, 20):
            x = 12 + int(math.cos(math.radians(angle)) * radius)
            y = 12 + int(math.sin(math.radians(angle)) * radius)
            rect(img, x, y, x + 1, y + 1, (198, 219, 227, alpha))

    _frames("bark_wave", 3, 24, 24, bark)

    for name, color, seed in (
        ("splinters", C["wood_light"], 81),
        ("stone_chips", C["steel"], 82),
        ("sparks", C["fire_highlight"], 83),
    ):
        for variant in range(2):
            image = new(8, 8)
            rng = random.Random(seed + variant)
            for index in range(6):
                x = 1 + index + rng.randint(0, 1)
                y = 6 - index + rng.randint(-1, 1)
                rect(image, x, y, x + 2, y + 1, color)
                if index % 2:
                    rect(image, x + 1, y - 1, x + 1, y - 1, C["steel_highlight"])
            save(image, f"fx/{name}_{variant:02d}.png", with_normal=False)

    debris = new(16, 8)
    rect(debris, 0, 5, 15, 7, C["wood_shadow"])
    rect(debris, 1, 3, 6, 5, C["wood_base"])
    rect(debris, 7, 1, 12, 4, C["iron"])
    rect(debris, 12, 3, 15, 5, C["steel"])
    rect(debris, 2, 3, 5, 3, C["wood_light"])
    save(debris, "fx/debris.png", with_normal=False)

    shaft = new(32, 96)
    for y in range(96):
        width = 5 + y // 6
        alpha = max(0, 150 - y * 2)
        rect(shaft, 16 - width // 2, y, 16 + width // 2, y, (255, 236, 190, alpha))
        if y < 48:
            rect(shaft, 15, y, 16, y, (255, 252, 230, alpha))
    save(shaft, "fx/sun_shaft.png", with_normal=False)

    vignette = new(640, 360)
    for y in range(360):
        for x in range(640):
            dx = (x - 320) / 320
            dy = (y - 180) / 180
            distance = math.sqrt(dx * dx + dy * dy)
            alpha = int(max(0.0, min(1.0, (distance - 0.72) * 1.9)) * 120)
            if alpha:
                vignette.putpixel((x, y), (7, 8, 12, alpha))
    save(vignette, "fx/vignette.png", with_normal=False)

    grain = new(128, 128)
    rng = random.Random(91)
    for y in range(128):
        for x in range(128):
            value = rng.randint(0, 255)
            grain.putpixel((x, y), (198, 219, 227, 12 if value > 128 else 0))
    save(grain, "fx/grain.png", with_normal=False)

    flash = new(640, 360)
    rect(flash, 0, 0, 639, 359, (192, 67, 63, 90))
    save(flash, "fx/damage_flash.png", with_normal=False)
