"""Author the project's own cast as deterministic pixel-art specs.

The cast is drawn at 32x40 with a single side-view perspective and a shared
palette so the player, the ally and the vampire read as one set. Frames are
built from the same body with per-frame limb offsets, which keeps the baseline
and the silhouette consistent.
"""

from __future__ import annotations

import json
from pathlib import Path

SPECS = Path(__file__).resolve().parent / "specs"

PALETTE = {
    ".": "transparent",
    "#": "#07080c",
    "s": "#b07a5c",
    "S": "#efc9a3",
    "h": "#2a1c14",
    "H": "#5a3d26",
    "j": "#3c5b3a",
    "J": "#6f8a55",
    "i": "#8a5a4a",
    "t": "#242c3a",
    "T": "#3a506b",
    "b": "#151a24",
    "w": "#7a5533",
    "W": "#c49a63",
    "m": "#9aa1ad",
    "e": "#07080c",
}

VAMPIRE_PALETTE = {
    ".": "transparent",
    "#": "#07080c",
    "s": "#93b4c4",
    "S": "#c6dbe3",
    "h": "#0e1118",
    "H": "#242c3a",
    "j": "#2b3a52",
    "J": "#4c6a86",
    "i": "#5a1f24",
    "t": "#151a24",
    "T": "#242c3a",
    "b": "#07080c",
    "w": "#4a4f5c",
    "W": "#9aa1ad",
    "m": "#c0433f",
    "e": "#e06a5a",
}

RUTH_PALETTE = {
    ".": "transparent",
    "#": "#07080c",
    "s": "#d9a880",
    "S": "#efc9a3",
    "h": "#8a2b2f",
    "H": "#c0433f",
    "j": "#8a2b2f",
    "J": "#c0433f",
    "i": "#5a1f24",
    "t": "#242c3a",
    "T": "#3a506b",
    "b": "#151a24",
    "w": "#7a5533",
    "W": "#c49a63",
    "m": "#9aa1ad",
    "e": "#07080c",
}


def blank(width: int, height: int, fill: str = ".") -> list[list[str]]:
    return [[fill] * width for _ in range(height)]


def rect(grid, x0, y0, x1, y1, key):
    for y in range(max(0, y0), min(len(grid), y1 + 1)):
        for x in range(max(0, x0), min(len(grid[0]), x1 + 1)):
            grid[y][x] = key


def survivor(frame: dict) -> list[list[str]]:
    grid = blank(32, 40)
    bob = frame.get("bob", 0)
    head_dy = frame.get("head_dy", 0)
    arm = frame.get("arm", 0)
    weapon = frame.get("weapon", "low")
    front = frame.get("front", 0)
    back = frame.get("back", 0)

    # Legs first, so the torso covers the hips. Back leg is darker.
    rect(grid, 13 + back, 26 + bob, 16 + back, 35 + bob, "t")
    rect(grid, 12 + back, 35 + bob, 17 + back, 37 + bob, "b")
    rect(grid, 18 + front, 26 + bob, 21 + front, 35 + bob, "t")
    rect(grid, 18 + front, 35 + bob, 23 + front, 37 + bob, "b")
    # Torso and shoulders.
    rect(grid, 13, 14 + bob, 20, 26 + bob, "j")
    rect(grid, 12, 14 + bob, 21, 16 + bob, "J")
    rect(grid, 13, 24 + bob, 20, 25 + bob, "i")
    rect(grid, 13, 25 + bob, 20, 25 + bob, "b")
    # Head, hair and face.
    rect(grid, 14, 5 + bob + head_dy, 21, 13 + bob + head_dy, "s")
    rect(grid, 14, 4 + bob + head_dy, 21, 6 + bob + head_dy, "h")
    rect(grid, 14, 7 + bob + head_dy, 15, 11 + bob + head_dy, "h")
    grid[9 + bob + head_dy][20] = "e"
    rect(grid, 18, 11 + bob + head_dy, 19, 12 + bob + head_dy, "S")
    rect(grid, 15, 14 + bob + head_dy, 17, 14 + bob + head_dy, "s")
    if frame.get("long_hair"):
        rect(grid, 13, 7 + bob + head_dy, 14, 17 + bob + head_dy, "h")
        rect(grid, 16, 14 + bob + head_dy, 18, 21 + bob + head_dy, "H")
    # Arm and weapon.
    shoulder_y = 16 + bob + arm
    rect(grid, 20, shoulder_y, 23, shoulder_y + 2, "J")
    rect(grid, 23, shoulder_y + 2, 24, shoulder_y + 3, "s")
    hand_x, hand_y = 23, shoulder_y + 3
    if weapon == "thrust":
        rect(grid, hand_x + 1, hand_y - 2, hand_x + 6, hand_y - 1, "w")
        grid[hand_y - 2][hand_x + 6] = "m"
    else:
        rect(grid, hand_x + 1, hand_y, hand_x + 2, hand_y + 6, "w")
        grid[hand_y + 6][hand_x + 1] = "m"
    return grid


def vampire(frame: dict) -> list[list[str]]:
    grid = blank(32, 40)
    bob = frame.get("bob", 0)
    reach = frame.get("reach", 0)
    # Legs, bent and uneven.
    rect(grid, 12, 28 + bob, 15, 36 + bob, "t")
    rect(grid, 11, 36 + bob, 16, 38 + bob, "b")
    rect(grid, 18, 28 + bob, 21, 36 + bob, "t")
    rect(grid, 18, 36 + bob, 23, 38 + bob, "b")
    # Hunched torso leaning forward.
    rect(grid, 11, 17 + bob, 21, 29 + bob, "j")
    rect(grid, 12, 18 + bob, 20, 19 + bob, "J")
    rect(grid, 15, 22 + bob, 18, 27 + bob, "i")
    # Head pushed forward and low.
    rect(grid, 17, 8 + bob, 25, 16 + bob, "s")
    rect(grid, 17, 7 + bob, 24, 8 + bob, "h")
    grid[11 + bob][24] = "e"
    rect(grid, 21, 13 + bob, 24, 14 + bob, "S")
    rect(grid, 22, 15 + bob, 25, 16 + bob, "S")
    # Long arms reaching forward.
    rect(grid, 20, 18 + bob, 24, 20 + bob, "J")
    rect(grid, 24, 19 + bob, 26 + reach, 20 + bob, "s")
    rect(grid, 25 + reach, 18 + bob, 27 + reach, 19 + bob, "m")
    return grid


def write(name: str, width: int, height: int, palette: dict, frames) -> None:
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


def cast() -> None:
    idle = [("idle_0", survivor({})), ("idle_1", survivor({"bob": 1}))]
    walk = [
        ("walk_0", survivor({"front": 3, "back": -2, "arm": -1})),
        ("walk_1", survivor({"front": 1, "back": 0, "bob": 1})),
        ("walk_2", survivor({"front": -2, "back": 3, "arm": -1})),
        ("walk_3", survivor({"front": 0, "back": 1, "bob": 1})),
    ]
    attack = [
        ("attack_0", survivor({"front": 2, "back": -1, "weapon": "thrust", "arm": -1})),
        ("attack_1", survivor({"front": 3, "back": -2, "weapon": "thrust", "arm": -2})),
    ]
    hurt = [("hurt_0", survivor({"bob": 2, "head_dy": 1, "front": 1, "back": -1}))]
    death = [("death_0", survivor({"bob": 6, "head_dy": 3, "front": 4, "back": -4}))]
    write("survivor", 32, 40, PALETTE, idle + walk + attack + hurt + death)
    ruth_idle = [("idle_0", survivor({"long_hair": True})), ("idle_1", survivor({"bob": 1, "long_hair": True}))]
    ruth_walk = [
        ("walk_0", survivor({"front": 3, "back": -2, "arm": -1, "long_hair": True})),
        ("walk_1", survivor({"front": 1, "back": 0, "bob": 1, "long_hair": True})),
        ("walk_2", survivor({"front": -2, "back": 3, "arm": -1, "long_hair": True})),
        ("walk_3", survivor({"front": 0, "back": 1, "bob": 1, "long_hair": True})),
    ]
    ruth_attack = [
        ("attack_0", survivor({"front": 2, "back": -1, "weapon": "thrust", "arm": -1, "long_hair": True})),
        ("attack_1", survivor({"front": 3, "back": -2, "weapon": "thrust", "arm": -2, "long_hair": True})),
    ]
    write("ruth", 32, 40, RUTH_PALETTE, ruth_idle + ruth_walk + ruth_attack)

    vamp_idle = [("idle_0", vampire({})), ("idle_1", vampire({"bob": 1}))]
    vamp_walk = [
        ("walk_0", vampire({"reach": 0})),
        ("walk_1", vampire({"bob": 1, "reach": 1})),
        ("walk_2", vampire({"reach": 2})),
        ("walk_3", vampire({"bob": 1, "reach": 1})),
    ]
    vamp_attack = [
        ("attack_0", vampire({"reach": 3})),
        ("attack_1", vampire({"reach": 4, "bob": 1})),
    ]
    write("vampire", 32, 40, VAMPIRE_PALETTE, vamp_idle + vamp_walk + vamp_attack)


def main() -> None:
    SPECS.mkdir(parents=True, exist_ok=True)
    cast()


if __name__ == "__main__":
    main()
