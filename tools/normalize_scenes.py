"""Normalize PicMe scene captures into 640x360 pixel-art backgrounds."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFont

from generate_palette import PALETTE

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "source" / "picme-scenes"
REFGEN = ROOT / "assets" / "source" / "refgen"
TARGET = ROOT / "assets" / "environment" / "scenes"
TARGET.mkdir(parents=True, exist_ok=True)

SCENES = [
    "house_exterior_day",
]


def palette_image() -> Image.Image:
    palette = Image.new("P", (1, 1))
    flat: list[int] = []
    for hex_color, _name in PALETTE:
        flat.extend(int(hex_color[i : i + 2], 16) for i in (0, 2, 4))
    flat.extend([0] * (768 - len(flat)))
    palette.putpalette(flat)
    return palette


def normalize(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGB")
    if image.size == (768, 512):
        image = image.crop((0, 40, 768, 472))
    image = image.resize((320, 180), Image.LANCZOS)
    image = ImageEnhance.Brightness(image).enhance(0.82)
    image = ImageEnhance.Color(image).enhance(0.86)
    image = ImageEnhance.Contrast(image).enhance(1.05)
    twilight = Image.new("RGB", image.size, (24, 40, 70))
    image = Image.blend(image, twilight, 0.16)
    quantized = image.quantize(palette=palette_image(), dither=Image.Dither.NONE)
    return quantized.convert("RGB").resize((640, 360), Image.NEAREST)


def normalize_reference(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGB")
    if image.size == (768, 512):
        image = image.crop((0, 40, 768, 472))
    image = image.resize((320, 180), Image.LANCZOS)
    quantized = image.quantize(palette=palette_image(), dither=Image.Dither.NONE)
    return quantized.convert("RGB").resize((640, 360), Image.NEAREST)


def main() -> None:
    count = 0
    for name in SCENES:
        source = SOURCE / f"{name}.png"
        if not source.exists():
            print(f"missing {source}")
            continue
        normalize(source).save(TARGET / f"{name}.png")
        count += 1
        print(f"normalized {name}")

    references = {
        "forest_day": "forest_day",
        "forest_dusk": "forest_dusk",
        "ruins_dusk": "ruins_dusk",
        "house_night": "house_exterior_night",
    }
    for source_name, target_name in references.items():
        source = REFGEN / f"{source_name}.png"
        if not source.exists():
            print(f"missing {source}")
            continue
        image = normalize_reference(source)
        if target_name == "forest_day":
            image = ImageEnhance.Brightness(image).enhance(1.15)
            image = ImageEnhance.Color(image).enhance(1.1)
        elif target_name == "forest_dusk":
            image = ImageEnhance.Brightness(image).enhance(1.1)
            image = ImageEnhance.Color(image).enhance(1.12)
        elif target_name == "ruins_dusk":
            image = ImageEnhance.Brightness(image).enhance(1.1)
            image = ImageEnhance.Color(image).enhance(1.15)
        if target_name == "house_exterior_night":
            image = ImageEnhance.Brightness(image).enhance(0.45)
            image = ImageEnhance.Color(image).enhance(0.6)
            night = Image.new("RGB", image.size, (18, 28, 54))
            image = Image.blend(image, night, 0.32)
        image.save(TARGET / f"{target_name}.png")
        count += 1
        print(f"normalized {source_name} -> {target_name}")

    print("normalized", count, "backgrounds")


if __name__ == "__main__":
    main()
