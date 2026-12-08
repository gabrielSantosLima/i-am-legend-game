"""Render the project cast specs and install the frames into the game.

Run `build_cast.py` first, then this script. Frames are 32x40 with the feet on
row 37, which keeps every animation on the same baseline.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SPECS = ROOT / "tools" / "pixelart" / "specs"
ASSETS = ROOT / "assets" / "characters"
SKILL = Path(
    os.environ.get(
        "PICME_SKILL",
        str(Path.home() / "projects" / "gabriel" / "picme" / ".opencode" / "skills" / "pixel-art"),
    )
)

PLAYER = {
    "idle": ["idle_0", "idle_1"],
    "walk": ["walk_0", "walk_1", "walk_2", "walk_3"],
    "run": ["walk_0", "walk_1", "walk_2", "walk_3"],
    "attack": ["attack_0", "attack_1"],
    "interact": ["idle_0", "idle_1"],
    "repair": ["attack_0", "attack_1"],
    "jump": ["walk_1"],
    "fall": ["walk_2"],
    "hurt": ["hurt_0"],
    "death": ["death_0"],
}
RUTH = {
    "idle": ["idle_0", "idle_1"],
    "walk": ["walk_0", "walk_1", "walk_2", "walk_3"],
    "push": ["attack_0"],
}
VAMPIRE = {
    "idle": ["idle_0", "idle_1"],
    "walk": ["walk_0", "walk_1", "walk_2", "walk_3"],
    "attack": ["attack_0", "attack_1"],
}


def normal_map(image: Image.Image, strength: float = 2.0) -> Image.Image:
    gray = image.convert("L")
    width, height = gray.size
    source = gray.load()
    result = Image.new("RGB", image.size)
    target = result.load()
    for y in range(height):
        for x in range(width):
            left = source[max(0, x - 1), y]
            right = source[min(width - 1, x + 1), y]
            top = source[x, max(0, y - 1)]
            bottom = source[x, min(height - 1, y + 1)]
            dx = (left - right) / 255.0 * strength
            dy = (top - bottom) / 255.0 * strength
            length = (dx * dx + dy * dy + 1.0) ** 0.5
            target[x, y] = (
                int((dx / length * 0.5 + 0.5) * 255),
                int((dy / length * 0.5 + 0.5) * 255),
                int((1.0 / length * 0.5 + 0.5) * 255),
            )
    return result


def render(spec: str, output: Path) -> None:
    renderer = SKILL / "scripts" / "render_pixel_art.py"
    if not renderer.exists():
        raise SystemExit(f"renderer not found: {renderer}")
    subprocess.run(
        [
            sys.executable,
            str(renderer),
            str(SPECS / f"{spec}.json"),
            "-o",
            str(output),
            "--scale",
            "1",
            "--no-1x",
        ],
        check=True,
        capture_output=True,
    )


def install(name: str, mapping: dict[str, list[str]], source: dict[str, Path]) -> None:
    target = ASSETS / name
    target.mkdir(parents=True, exist_ok=True)
    for old in target.glob("*.png"):
        old.unlink()
    for animation, keys in mapping.items():
        for index, key in enumerate(keys):
            frame = Image.open(source[key]).convert("RGBA")
            out = target / f"{name}_{animation}_{index:02d}.png"
            frame.save(out)
            normal_map(frame).save(out.with_name(f"{out.stem}_n.png"))


def burn_frames() -> None:
    base = Image.open(ASSETS / "vampire" / "vampire_idle_00.png").convert("RGBA")
    for number in range(4):
        frame = base.copy()
        pixels = frame.load()
        fade = 1.0 - number * 0.12
        for y in range(frame.height):
            for x in range(frame.width):
                red, green, blue, alpha = pixels[x, y]
                if alpha == 0:
                    continue
                heat = (red + green + blue) / 765.0
                pixels[x, y] = (
                    min(255, int(190 + 65 * heat)),
                    min(255, int(80 + 110 * heat * fade)),
                    min(255, int(30 + 30 * (1.0 - heat))),
                    int(alpha * (0.95 - number * 0.18)),
                )
        out = ASSETS / "vampire" / f"vampire_burn_{number:02d}.png"
        frame.save(out)
        normal_map(frame).save(out.with_name(f"{out.stem}_n.png"))


def main() -> None:
    jobs = (
        ("survivor", "player", PLAYER),
        ("ruth", "ruth", RUTH),
        ("vampire", "vampire", VAMPIRE),
    )
    with tempfile.TemporaryDirectory() as folder:
        temp = Path(folder)
        for spec, name, mapping in jobs:
            output = temp / spec / f"{spec}.png"
            output.parent.mkdir(parents=True, exist_ok=True)
            render(spec, output)
            source = {
                frame.stem.split("_", 1)[1]: frame for frame in output.parent.glob(f"{spec}_*.png")
            }
            install(name, mapping, source)
    burn_frames()
    print("cast installed in", ASSETS)


if __name__ == "__main__":
    main()
