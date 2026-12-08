"""Author pixel-art specs for the assets the generated library cannot express.

The specs are rendered by the deterministic renderer shipped with the PicMe
pixel-art skill:

    python <skill>/scripts/render_pixel_art.py tools/pixelart/specs/<name>.json \
        -o assets/... --ascii

Only the .json specs and their rendered PNGs live in this repository.
"""

from __future__ import annotations

import json
from pathlib import Path

SPECS = Path(__file__).resolve().parent / "specs"


def blank(width: int, height: int, fill: str = ".") -> list[list[str]]:
    return [[fill] * width for _ in range(height)]


def rect(grid, x0, y0, x1, y1, key):
    for y in range(max(0, y0), min(len(grid), y1 + 1)):
        for x in range(max(0, x0), min(len(grid[0]), x1 + 1)):
            grid[y][x] = key


def write(name: str, width: int, height: int, palette: dict, frames: list[tuple[str, list[list[str]]]]) -> None:
    for _, grid in frames:
        if len(grid) != height or any(len(row) != width for row in grid):
            raise ValueError(f"{name}: frame size mismatch, expected {width}x{height}")
    spec = {
        "name": name,
        "size": [width, height],
        "scale": 4,
        "palette": palette,
        "frames": [
            {
                "name": frame_name,
                "pixels": ["".join(row) for row in grid],
                "ops": [{"op": "outline", "color": "#"}],
            }
            for frame_name, grid in frames
        ],
    }
    target = SPECS / f"{name}.json"
    target.write_text(json.dumps(spec, indent=2), encoding="utf-8")
    print("wrote", target)


def window_frame() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "d": "#2a1c14",
        "w": "#5a3d26",
        "W": "#7a5533",
        "g": "#2b3a52",
        "G": "#3a506b",
        "L": "#93b4c4",
        "s": "#6d7480",
    }
    grid = blank(40, 48)
    rect(grid, 1, 1, 38, 41, "w")
    rect(grid, 2, 2, 37, 40, "W")
    rect(grid, 4, 4, 35, 38, "g")
    for x in range(4, 36):
        if x % 7 == 0:
            grid[4][x] = "G"
            grid[5][x] = "L"
    for x in (5, 6, 33, 34):
        for y in range(6, 37):
            grid[y][x] = "G"
    rect(grid, 18, 4, 21, 38, "w")
    rect(grid, 4, 20, 35, 22, "w")
    rect(grid, 4, 21, 35, 21, "W")
    rect(grid, 2, 41, 37, 43, "W")
    rect(grid, 0, 44, 39, 46, "s")
    rect(grid, 0, 47, 39, 47, "d")
    write("window_frame", 40, 48, palette, [("frame", grid)])


def market_awning() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "r": "#8a2b2f",
        "R": "#c0433f",
        "c": "#c6dbe3",
        "w": "#5a3d26",
    }
    grid = blank(64, 20)
    for x in range(4, 60):
        column = (x - 4) // 7
        key = "R" if column % 2 == 0 else "c"
        for y in range(0, 12 - abs(x - 32) // 8):
            grid[y][x] = key
    for x in range(2, 62):
        grid[0][x] = "w"
        grid[12 - abs(x - 32) // 8][x] = "r"
    for x in (6, 30, 56):
        rect(grid, x, 12, x + 1, 19, "w")
    write("market_awning", 64, 20, palette, [("awning", grid)])


def market_sign() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "w": "#5a3d26",
        "W": "#7a5533",
        "p": "#93b4c4",
        "P": "#c6dbe3",
        "b": "#242c3a",
    }
    grid = blank(32, 24)
    rect(grid, 2, 3, 29, 20, "w")
    rect(grid, 3, 4, 28, 19, "W")
    rect(grid, 5, 6, 26, 17, "b")
    rect(grid, 7, 8, 24, 9, "p")
    rect(grid, 7, 11, 18, 12, "p")
    rect(grid, 7, 14, 21, 15, "p")
    rect(grid, 14, 0, 17, 3, "w")
    write("market_sign", 32, 24, palette, [("sign", grid)])


def market_goods() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "w": "#5a3d26",
        "W": "#7a5533",
        "g": "#3c5b3a",
        "G": "#6f8a55",
        "o": "#d96b2b",
        "O": "#f09a3e",
        "r": "#8a2b2f",
        "R": "#c0433f",
    }
    grid = blank(32, 16)
    rect(grid, 1, 7, 30, 14, "w")
    rect(grid, 2, 8, 29, 9, "W")
    for x, color, light in ((4, "g", "G"), (12, "o", "O"), (20, "r", "R"), (26, "g", "G")):
        rect(grid, x, 3, x + 4, 7, color)
        grid[3][x + 1] = light
        grid[4][x + 2] = light
    write("market_goods", 32, 16, palette, [("goods", grid)])


def crate_stack() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "w": "#5a3d26",
        "W": "#7a5533",
        "d": "#3d2a1c",
    }
    grid = blank(40, 40)
    for x0, y0 in ((1, 18), (20, 18), (10, 1)):
        rect(grid, x0, y0, x0 + 17, y0 + 17, "w")
        rect(grid, x0 + 1, y0 + 1, x0 + 16, y0 + 2, "W")
        rect(grid, x0 + 1, y0 + 16, x0 + 16, y0 + 17, "d")
        for step in range(4, 16, 4):
            grid[y0 + step][x0 + 1] = "d"
            grid[y0 + step][x0 + 16] = "d"
    write("crate_stack", 40, 40, palette, [("stack", grid)])


def dog() -> None:
    palette = {
        ".": "transparent",
        "#": "#07080c",
        "f": "#9c7145",
        "F": "#c49a63",
        "d": "#5a3d26",
        "e": "#07080c",
        "c": "#8a2b2f",
    }

    def frame(legs, tail_y, head_dy=0, mouth=False):
        grid = blank(40, 32)
        # tail
        for step in range(7):
            grid[max(1, tail_y - step)][4 + step] = "d"
            grid[max(1, tail_y - step) + 1][4 + step] = "f"
        # body and rump
        rect(grid, 8, 12, 29, 21, "f")
        rect(grid, 8, 20, 29, 21, "d")
        rect(grid, 9, 13, 27, 14, "F")
        # chest and neck
        rect(grid, 25, 11, 31, 21, "f")
        rect(grid, 27, 6 + head_dy, 37, 16 + head_dy, "f")
        rect(grid, 27, 6 + head_dy, 37, 7 + head_dy, "F")
        # snout
        rect(grid, 34, 10 + head_dy, 39, 14 + head_dy, "f")
        grid[10 + head_dy][39] = "e"
        if mouth:
            grid[14 + head_dy][35] = "e"
            grid[14 + head_dy][36] = "e"
            grid[14 + head_dy][37] = "e"
        # ear
        rect(grid, 29, 3 + head_dy, 32, 7 + head_dy, "d")
        # eye
        grid[8 + head_dy][33] = "e"
        # collar
        rect(grid, 27, 17, 31, 18, "c")
        # legs
        for x, drop in legs:
            rect(grid, x, 21, x + 2, 29 + drop, "d")
            rect(grid, x, 29 + drop, x + 4, 29 + drop, "f")
        return grid

    frames = [
        ("idle_0", frame([(10, 0), (16, 0), (26, 0), (30, 0)], 10)),
        ("idle_1", frame([(10, 0), (16, 0), (26, 0), (30, 0)], 13)),
        ("walk_0", frame([(8, 0), (17, 0), (24, 0), (31, 0)], 12)),
        ("walk_1", frame([(11, -1), (15, 0), (27, -1), (30, 0)], 10)),
        ("walk_2", frame([(13, 0), (19, 0), (22, 0), (33, 0)], 12)),
        ("walk_3", frame([(9, 0), (16, -1), (25, 0), (29, -1)], 14)),
        ("bite", frame([(10, 0), (16, 0), (26, 0), (30, 0)], 12, head_dy=5, mouth=True)),
        ("bark", frame([(10, 0), (16, 0), (26, 0), (30, 0)], 9, head_dy=-3, mouth=True)),
    ]
    write("dog", 40, 32, palette, frames)


def main() -> None:
    SPECS.mkdir(parents=True, exist_ok=True)
    window_frame()
    market_awning()
    market_sign()
    market_goods()
    crate_stack()
    dog()


if __name__ == "__main__":
    main()
