"""Drawing primitives and palette access for the asset library generator."""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from generate_palette import PALETTE

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "assets"

COLORS = {}
for _hex, _name in PALETTE:
    _rgb = tuple(int(_hex[i : i + 2], 16) for i in (0, 2, 4))
    COLORS[_name.replace(" ", "_")] = (*_rgb, 255)

C = COLORS


def new(width: int, height: int) -> Image.Image:
    return Image.new("RGBA", (width, height), (0, 0, 0, 0))


def rect(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color) -> None:
    ImageDraw.Draw(img).rectangle((x0, y0, x1, y1), fill=color)


def border(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color, width: int = 1) -> None:
    draw = ImageDraw.Draw(img)
    for offset in range(width):
        draw.rectangle((x0 + offset, y0 + offset, x1 - offset, y1 - offset), outline=color)


def line(img: Image.Image, points, color, width: int = 1) -> None:
    ImageDraw.Draw(img).line(points, fill=color, width=width)


def limb(img: Image.Image, start, end, width: int, color) -> None:
    ImageDraw.Draw(img).line([start, end], fill=color, width=width)
    radius = max(width // 2, 1)
    rect(img, end[0] - radius, end[1] - radius, end[0] + radius, end[1] + radius, color)


def poly(img: Image.Image, points, color) -> None:
    ImageDraw.Draw(img).polygon(points, fill=color)


def ellipse(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color) -> None:
    ImageDraw.Draw(img).ellipse((x0, y0, x1, y1), fill=color)


def pixel(img: Image.Image, x: int, y: int, color) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def dither(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color, step: int = 2, offset: int = 0) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x + y + offset) % step == 0:
                pixel(img, x, y, color)


def outline(img: Image.Image, color=None, width: int = 1) -> None:
    color = color or C["void"]
    alpha = img.getchannel("A")
    grown = alpha
    for _ in range(width):
        grown = grown.filter(ImageFilter.MaxFilter(3))
    edge = ImageChops.subtract(grown, alpha)
    layer = Image.new("RGBA", img.size, color)
    img.paste(layer, (0, 0), edge)


def normal_map(img: Image.Image, strength: float = 2.2) -> Image.Image:
    gray = img.convert("L")
    width, height = gray.size
    pixels = gray.load()
    result = Image.new("RGB", (width, height))
    target = result.load()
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
                max(0, min(255, int((dx / length * 0.5 + 0.5) * 255))),
                max(0, min(255, int((dy / length * 0.5 + 0.5) * 255))),
                max(0, min(255, int((1.0 / length * 0.5 + 0.5) * 255))),
            )
    return result


def save(img: Image.Image, path: str, with_normal: bool = True) -> None:
    target = ASSETS / path
    target.parent.mkdir(parents=True, exist_ok=True)
    img.save(target)
    if with_normal:
        normal_map(img).save(target.with_name(f"{target.stem}_n.png"))


def sheet(frames: list[Image.Image]) -> Image.Image:
    if not frames:
        raise ValueError("empty sheet")
    width = frames[0].width
    height = frames[0].height
    result = Image.new("RGBA", (width * len(frames), height), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        result.paste(frame, (index * width, 0))
    return result


def contact_sheet(items: list[tuple[str, Image.Image]], columns: int = 6, cell: int = 96) -> Image.Image:
    rows = (len(items) + columns - 1) // columns
    result = Image.new("RGB", (columns * cell, rows * cell), (21, 26, 36))
    draw = ImageDraw.Draw(result)
    try:
        from PIL import ImageFont

        font = ImageFont.load_default(size=10)
    except Exception:
        font = None
    for index, (label, image) in enumerate(items):
        column = index % columns
        row = index // columns
        max_w = cell - 8
        max_h = cell - 22
        if image.width > max_w or image.height > max_h:
            scale = min(max_w / image.width, max_h / image.height)
            image = image.resize(
                (max(1, int(image.width * scale)), max(1, int(image.height * scale))),
                Image.NEAREST,
            )
        x = column * cell + (cell - image.width) // 2
        y = row * cell + 14 + (cell - 14 - image.height) // 2
        result.paste(image, (x, y), image)
        draw.text((column * cell + 4, row * cell + 2), label, fill=(198, 219, 227), font=font)
    return result
