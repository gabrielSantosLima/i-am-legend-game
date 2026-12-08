"""Light textures used by PointLight2D and window shafts."""

from __future__ import annotations

import math

from .draw import new, rect, save


def _radial(size: int, power: float) -> "object":
    image = new(size, size)
    center = (size - 1) / 2
    pixels = image.load()
    for y in range(size):
        for x in range(size):
            dx = (x - center) / center
            dy = (y - center) / center
            distance = min(1.0, math.sqrt(dx * dx + dy * dy))
            alpha = int(max(0.0, 1.0 - distance) ** power * 255)
            pixels[x, y] = (255, 255, 255, alpha)
    return image


def generate() -> None:
    for name, power in (("light_radial_soft", 1.6), ("light_radial_pulse", 2.4)):
        for variant, size in (("", 128), ("_small", 64)):
            save(_radial(size, power), f"lighting/{name}{variant}.png", with_normal=False)

    cone = new(64, 64)
    for y in range(64):
        spread = 2 + y // 3
        for x in range(32 - spread, 32 + spread):
            if 0 <= x < 64:
                alpha = int(150 * (1.0 - y / 63))
                cone.putpixel((x, y), (255, 244, 214, alpha))
    save(cone, "lighting/light_cone.png", with_normal=False)

    window = new(64, 96)
    for y in range(96):
        alpha = int(110 * (1.0 - y / 95))
        for x in range(64):
            if (x // 16) % 2 == 0:
                window.putpixel((x, y), (198, 219, 227, alpha))
    save(window, "lighting/light_window.png", with_normal=False)

    glow = _radial(64, 3.0)
    save(glow, "lighting/light_glow.png", with_normal=False)
