#!/usr/bin/env bash
# Render the pixel-art specs with the PicMe pixel-art skill renderer.
#
# The renderer lives outside this repository:
#   PICME_SKILL=/path/to/picme/.opencode/skills/pixel-art
#
# Usage: bash tools/pixelart/render.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SKILL="${PICME_SKILL:-$HOME/projects/gabriel/picme/.opencode/skills/pixel-art}"
RENDER="$SKILL/scripts/render_pixel_art.py"

if [[ ! -f "$RENDER" ]]; then
	echo "renderer not found: $RENDER" >&2
	echo "set PICME_SKILL to the pixel-art skill directory" >&2
	exit 1
fi

cd "$ROOT"
python tools/pixelart/build_specs.py
python tools/pixelart/build_cast.py
python tools/pixelart/render_cast.py

python "$RENDER" tools/pixelart/specs/window_frame.json \
	-o assets/environment/openings/window_frame.png --no-1x >/dev/null
python "$RENDER" tools/pixelart/specs/market_awning.json \
	-o assets/environment/props/market_awning.png --no-1x >/dev/null
python "$RENDER" tools/pixelart/specs/market_sign.json \
	-o assets/environment/props/market_sign.png --no-1x >/dev/null
python "$RENDER" tools/pixelart/specs/market_goods.json \
	-o assets/environment/props/market_goods.png --no-1x >/dev/null
python "$RENDER" tools/pixelart/specs/crate_stack.json \
	-o assets/environment/props/crate_stack.png --no-1x >/dev/null

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
python "$RENDER" tools/pixelart/specs/dog.json -o "$TMP/dog.png" --scale 1 --no-1x >/dev/null
python - "$TMP" <<'PY'
import sys
from pathlib import Path

from PIL import Image

source = Path(sys.argv[1])
target = Path("assets/characters/dog")
target.mkdir(parents=True, exist_ok=True)
mapping = {
    "idle_0": ("idle", 0), "idle_1": ("idle", 1),
    "walk_0": ("walk", 0), "walk_1": ("walk", 1),
    "walk_2": ("walk", 2), "walk_3": ("walk", 3),
    "bite": ("bite", 0), "bark": ("bark", 0),
}


def normal_map(image, strength=2.0):
    gray = image.convert("L")
    width, height = gray.size
    src = gray.load()
    result = Image.new("RGB", image.size)
    dst = result.load()
    for y in range(height):
        for x in range(width):
            left = src[max(0, x - 1), y]
            right = src[min(width - 1, x + 1), y]
            top = src[x, max(0, y - 1)]
            bottom = src[x, min(height - 1, y + 1)]
            dx = (left - right) / 255 * strength
            dy = (top - bottom) / 255 * strength
            length = (dx * dx + dy * dy + 1) ** 0.5
            dst[x, y] = (
                int((dx / length * 0.5 + 0.5) * 255),
                int((dy / length * 0.5 + 0.5) * 255),
                int((1.0 / length * 0.5 + 0.5) * 255),
            )
    return result


for path in source.glob("dog_*.png"):
    key = path.stem.replace("dog_", "")
    if key not in mapping:
        continue
    animation, index = mapping[key]
    frame = Image.open(path).convert("RGBA")
    out = target / f"dog_{animation}_{index:02d}.png"
    frame.save(out)
    normal_map(frame).save(out.with_name(f"{out.stem}_n.png"))
PY

echo "pixel-art assets rendered"
