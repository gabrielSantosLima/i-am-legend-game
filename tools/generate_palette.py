"""Write the 32-color master palette as a GIMP palette, a hex list and a swatch sheet."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "palette"

PALETTE = [
    ("07080C", "void"),
    ("0E1118", "deep shadow"),
    ("151A24", "shadow"),
    ("242C3A", "dark base"),
    ("2B3A52", "night sky"),
    ("3A506B", "moonlit stone"),
    ("4C6A86", "cool mid"),
    ("93B4C4", "moon highlight"),
    ("C6DBE3", "cold specular"),
    ("2A1C14", "dark wood"),
    ("3D2A1C", "wood shadow"),
    ("5A3D26", "wood base"),
    ("7A5533", "wood light"),
    ("8A5A4A", "brick"),
    ("9C7145", "leather"),
    ("C49A63", "skin shadow"),
    ("D96B2B", "fire core"),
    ("F09A3E", "fire light"),
    ("FFC46B", "fire highlight"),
    ("5A1F24", "dried blood"),
    ("8A2B2F", "blood shadow"),
    ("C0433F", "fresh blood"),
    ("E06A5A", "blood highlight"),
    ("55613A", "olive"),
    ("3C5B3A", "foliage"),
    ("6F8A55", "foliage light"),
    ("4A4F5C", "iron shadow"),
    ("6D7480", "iron"),
    ("9AA1AD", "steel"),
    ("C9CED6", "steel highlight"),
    ("B07A5C", "skin base"),
    ("EFC9A3", "skin light"),
]


def _rgb(hex_color: str) -> tuple[int, int, int]:
    return tuple(int(hex_color[i : i + 2], 16) for i in (0, 2, 4))


def write_gpl() -> None:
    lines = ["GIMP Palette", "Name: Legend 32", "Columns: 8", "#"]
    for hex_color, name in PALETTE:
        r, g, b = _rgb(hex_color)
        lines.append(f"{r:3d} {g:3d} {b:3d}\t{name}")
    (OUT / "legend-32.gpl").write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_hex() -> None:
    lines = [f"#{hex_color.lower()} {name}" for hex_color, name in PALETTE]
    (OUT / "legend-32.hex").write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_swatch_sheet() -> None:
    columns = 8
    cell = 72
    swatch = 64
    rows = (len(PALETTE) + columns - 1) // columns
    image = Image.new("RGB", (columns * cell, rows * cell), (7, 8, 12))
    draw = ImageDraw.Draw(image)
    font = ImageFont.load_default(size=11)
    for index, (hex_color, _name) in enumerate(PALETTE):
        column = index % columns
        row = index // columns
        x = column * cell + (cell - swatch) // 2
        y = row * cell + (cell - swatch) // 2
        color = _rgb(hex_color)
        draw.rectangle((x, y, x + swatch - 1, y + swatch - 1), fill=color)
        luminance = 0.299 * color[0] + 0.587 * color[1] + 0.114 * color[2]
        label_color = (7, 8, 12) if luminance > 140 else (233, 236, 240)
        draw.text((x + 3, y + 3), f"{index:02d}", fill=label_color, font=font)
    image.save(OUT / "legend-32.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    write_gpl()
    write_hex()
    write_swatch_sheet()
    print(f"wrote palette files to {OUT}")


if __name__ == "__main__":
    main()
