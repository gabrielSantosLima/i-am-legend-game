"""Environment tiles, exterior kit, sky and openings."""

from __future__ import annotations

import math
import random

from .draw import (
    C,
    border,
    contact_sheet,
    dither,
    ellipse,
    line,
    new,
    outline,
    poly,
    rect,
    save,
    sheet,
)

TILE = 32


def _speckle(img, color, seed: int, count: int, area=None) -> None:
    rng = random.Random(seed)
    x0, y0, x1, y1 = area or (0, 0, img.width - 1, img.height - 1)
    for _ in range(count):
        x = rng.randint(x0, x1)
        y = rng.randint(y0, y1)
        img.putpixel((x, y), color)


def _bricks(img, base, mortar, width: int = 8, height: int = 5, offset: int = 0) -> None:
    rect(img, 0, 0, img.width - 1, img.height - 1, mortar)
    rows = img.height // height + 1
    for row in range(rows):
        shift = (width // 2) if (row + offset) % 2 else 0
        y0 = row * height
        for x in range(-width, img.width + width, width):
            x0 = x + shift
            rect(img, x0 + 1, y0 + 1, x0 + width - 2, y0 + height - 2, base)
            rect(img, x0 + 1, y0 + 1, x0 + width - 2, y0 + 1, C["brick"])
            rect(img, x0 + 1, y0 + height - 2, x0 + width - 2, y0 + height - 2, C["dark_wood"])


def _planks(img, base, seam, height: int = 8, vertical: bool = False) -> None:
    img.paste(base, (0, 0, img.width, img.height))
    if vertical:
        for x in range(0, img.width, height):
            line(img, [(x, 0), (x, img.height)], seam)
        return
    for y in range(0, img.height, height):
        line(img, [(0, y), (img.width, y)], seam)
        line(img, [(0, y + 1), (img.width, y + 1)], C["wood_light"])


def _wallpaper(img, base, stripe) -> None:
    rect(img, 0, 0, img.width - 1, img.height - 1, base)
    for x in range(0, img.width, 6):
        line(img, [(x, 0), (x, img.height)], stripe)
        for y in range(3, img.height, 9):
            rect(img, x + 2, y, x + 3, y + 1, stripe)
    for y in range(0, img.height, 16):
        line(img, [(0, y), (img.width, y)], C["deep_foliage"] if "deep_foliage" in C else C["foliage"])
    rect(img, 0, img.height - 4, img.width - 1, img.height - 1, C["dark_wood"])


def _checker(img, a, b, size: int = 8) -> None:
    for y in range(0, img.height, size):
        for x in range(0, img.width, size):
            color = a if ((x // size) + (y // size)) % 2 == 0 else b
            rect(img, x, y, x + size - 1, y + size - 1, color)


def _tile(name: str, painter, normal: bool = True) -> None:
    image = new(TILE, TILE)
    painter(image)
    outline(image, C["void"], 1)
    save(image, f"environment/tiles/{name}.png", with_normal=normal)


def generate_tiles() -> list:
    review = []

    def house_wall(img):
        _bricks(img, C["wood_base"], C["wood_shadow"], 8, 5)
        _speckle(img, C["dark_wood"], 3, 30)

    def house_floor(img):
        _planks(img, C["wood_base"], C["dark_wood"])
        _speckle(img, C["wood_shadow"], 5, 24)

    def rug(img):
        rect(img, 0, 0, 31, 31, C["dried_blood"])
        border(img, 1, 1, 30, 30, C["blood_shadow"], 2)
        border(img, 4, 4, 27, 27, C["brick"], 1)
        _speckle(img, C["blood_shadow"], 9, 10)

    def ceiling(img):
        rect(img, 0, 0, 31, 31, C["dark_base"])
        for y in (6, 16, 26):
            rect(img, 0, y, 31, y + 2, C["dark_wood"])
        _speckle(img, C["void"], 11, 12)

    def wallpaper(img):
        _wallpaper(img, C["olive"], C["foliage"])
        _speckle(img, C["dark_wood"], 13, 20)

    def street(img):
        rect(img, 0, 0, 31, 31, C["iron_shadow"])
        _speckle(img, C["void"], 17, 40)
        _speckle(img, C["iron"], 17, 12)
        line(img, [(4, 28), (12, 20), (20, 24)], C["void"])

    def sidewalk(img):
        rect(img, 0, 0, 31, 31, C["iron"])
        line(img, [(0, 16), (31, 16)], C["void"])
        line(img, [(0, 17), (31, 17)], C["steel"])
        line(img, [(16, 0), (16, 15)], C["iron_shadow"])
        line(img, [(16, 18), (16, 31)], C["iron_shadow"])
        _speckle(img, C["steel"], 19, 12)

    def curb(img):
        rect(img, 0, 0, 31, 12, C["steel"])
        rect(img, 0, 13, 31, 31, C["void"])
        _speckle(img, C["iron"], 21, 8)
        line(img, [(0, 0), (31, 0)], C["steel_highlight"])

    def lab_wall(img):
        _checker(img, C["iron"], C["iron_shadow"], 16)
        for y in (0, 16):
            line(img, [(0, y), (31, y)], C["steel"])
        for x in (0, 16):
            line(img, [(x, 0), (x, 31)], C["steel"])
        rect(img, 2, 2, 13, 13, C["dark_base"])
        rect(img, 4, 4, 11, 11, C["iron"])
        _speckle(img, C["olive"], 23, 14)

    def lab_floor(img):
        _checker(img, C["iron_shadow"], C["void"], 8)
        for x in (0, 8, 16, 24):
            line(img, [(x, 0), (x, 31)], C["iron"])
        _speckle(img, C["iron"], 25, 16)

    def market_wall(img):
        rect(img, 0, 0, 31, 31, C["skin_light"])
        _speckle(img, C["skin_shadow"], 13, 22)
        line(img, [(0, 1), (31, 1)], C["skin_base"])
        for x in (0, 31):
            line(img, [(x, 0), (x, 31)], C["skin_shadow"])
        rect(img, 0, 24, 31, 31, C["wood_base"])
        rect(img, 0, 24, 31, 25, C["wood_light"])
        line(img, [(0, 31), (31, 31)], C["wood_shadow"])

    def market_floor(img):
        _planks(img, C["wood_base"], C["wood_shadow"])
        _speckle(img, C["wood_light"], 29, 12)

    def library_wall(img):
        rect(img, 0, 0, 31, 31, C["wood_light"])
        for x in (0, 16):
            rect(img, x, 0, x, 31, C["wood_base"])
        for y in (7, 15, 23):
            line(img, [(0, y), (31, y)], C["leather"])
        rect(img, 0, 26, 31, 31, C["wood_base"])
        _speckle(img, C["wood_shadow"], 23, 10)

    def library_floor(img):
        _planks(img, C["wood_base"], C["wood_shadow"])
        _speckle(img, C["wood_light"], 31, 14)

    def pit(img):
        rect(img, 0, 0, 31, 31, C["dark_base"])
        _speckle(img, C["shadow"], 33, 50)
        _speckle(img, C["moonlit_stone"], 36, 18)
        _speckle(img, C["deep_shadow"], 34, 14)

    def prison_wall(img):
        _bricks(img, C["iron"], C["void"], 16, 8)
        _speckle(img, C["olive"], 37, 8)
        for x in range(0, 32, 8):
            line(img, [(x, 0), (x, 31)], C["void"])

    def prison_floor(img):
        rect(img, 0, 0, 31, 31, C["iron_shadow"])
        for x in range(0, 32, 8):
            line(img, [(x, 0), (x, 31)], C["void"])
        line(img, [(0, 16), (31, 16)], C["void"])
        _speckle(img, C["iron"], 39, 10)

    painters = {
        "tile_house_wall_01": house_wall,
        "tile_house_wall_02": wallpaper,
        "tile_house_floor_01": house_floor,
        "tile_house_rug_01": rug,
        "tile_house_ceiling_01": ceiling,
        "tile_street_road_01": street,
        "tile_street_sidewalk_01": sidewalk,
        "tile_street_curb_01": curb,
        "tile_lab_wall_01": lab_wall,
        "tile_lab_floor_01": lab_floor,
        "tile_market_wall_01": market_wall,
        "tile_market_floor_01": market_floor,
        "tile_library_wall_01": library_wall,
        "tile_library_floor_01": library_floor,
        "tile_pit_ground_01": pit,
        "tile_prison_wall_01": prison_wall,
        "tile_prison_floor_01": prison_floor,
    }
    def house_floor_alt(img):
        _planks(img, C["wood_shadow"], C["dark_wood"], 8, vertical=True)
        _speckle(img, C["wood_base"], 6, 30)
        rect(img, 6, 6, 7, 26, C["wood_base"])

    painters["tile_house_floor_02"] = house_floor_alt
    for name, painter in painters.items():
        _tile(name, painter)
        review.append((name.replace("tile_", ""), _load(f"environment/tiles/{name}.png")))
    return review


def _load(relative: str):
    from PIL import Image

    from .draw import ASSETS

    return Image.open(ASSETS / relative).convert("RGBA")


def generate_exterior() -> list:
    review = []

    facade = new(64, 64)
    _planks(facade, C["wood_base"], C["wood_shadow"], 8)
    for x in (2, 30):
        rect(facade, x, 8, x + 26, 40, C["dark_base"])
        border(facade, x, 8, x + 26, 40, C["steel"], 1)
    rect(facade, 0, 44, 63, 63, C["wood_shadow"])
    outline(facade)
    save(facade, "environment/house/facade.png")
    review.append(("facade", facade))

    roof = new(32, 32)
    for row in range(0, 32, 8):
        offset = 4 if (row // 8) % 2 else 0
        for x in range(-8, 32, 8):
            poly(roof, [(x + offset, row + 7), (x + offset + 4, row), (x + offset + 8, row + 7)], C["wood_shadow"])
            line(roof, [(x + offset, row + 7), (x + offset + 8, row + 7)], C["dark_wood"])
    outline(roof)
    save(roof, "environment/house/roof.png")
    review.append(("roof", roof))

    fence = new(32, 32)
    for x in (2, 12, 22):
        rect(fence, x, 6, x + 3, 30, C["wood_shadow"])
        rect(fence, x, 6, x, 30, C["wood_light"])
    rect(fence, 0, 12, 31, 14, C["wood_base"])
    rect(fence, 0, 22, 31, 24, C["wood_base"])
    outline(fence)
    save(fence, "environment/house/fence.png")
    review.append(("fence", fence))

    tree = new(32, 64)
    rect(tree, 14, 30, 19, 63, C["dark_wood"])
    rect(tree, 15, 30, 17, 63, C["wood_shadow"])
    line(tree, [(16, 36), (6, 26)], C["dark_wood"], 3)
    line(tree, [(17, 30), (27, 20)], C["dark_wood"], 3)
    line(tree, [(6, 26), (2, 20)], C["dark_wood"], 2)
    line(tree, [(27, 20), (31, 14)], C["dark_wood"], 2)
    outline(tree)
    save(tree, "environment/street/dead_tree.png")
    review.append(("dead tree", tree))

    burnt = new(96, 64)
    poly(burnt, [(0, 64), (0, 26), (20, 10), (46, 18), (58, 6), (96, 24), (96, 64)], C["dark_base"])
    rect(burnt, 0, 28, 95, 63, C["deep_shadow"])
    for x in (10, 34, 58, 80):
        rect(burnt, x, 32, x + 8, 44, C["void"])
    line(burnt, [(0, 64), (0, 26), (20, 10), (46, 18), (58, 6), (96, 24), (96, 64)], C["iron"], 1)
    line(burnt, [(2, 30), (20, 14), (46, 21), (58, 9), (94, 27)], C["wood_shadow"], 1)
    for x in (10, 34, 58, 80):
        rect(burnt, x, 32, x + 8, 34, C["steel"])
    outline(burnt)
    save(burnt, "environment/street/burnt_house.png")
    review.append(("burnt house", burnt))

    debris = new(32, 16)
    for _ in range(9):
        rng = random.Random(41)
        x = rng.randint(1, 28)
        y = rng.randint(6, 13)
        rect(debris, x, y, x + rng.randint(2, 5), y + 1, C["wood_shadow"])
    outline(debris)
    save(debris, "environment/street/debris_01.png")

    lamp = new(16, 64)
    rect(lamp, 6, 20, 9, 63, C["iron"])
    rect(lamp, 4, 8, 11, 20, C["void"])
    rect(lamp, 5, 9, 10, 18, C["fire_highlight"])
    poly(lamp, [(3, 8), (12, 8), (8, 2)], C["iron_shadow"])
    outline(lamp)
    save(lamp, "environment/street/street_lamp.png")
    review.append(("street lamp", lamp))

    for name, top, bottom, moon in (
        ("sky_night", C["void"], C["night_sky"], True),
        ("sky_dusk", C["night_sky"], C["brick"], False),
    ):
        sky = new(640, 360)
        for y in range(360):
            t = y / 359
            if t < 0.33:
                color = top
            elif t < 0.66:
                color = C["deep_shadow"] if name == "sky_night" else C["blood_shadow"]
            else:
                color = bottom
            rect(sky, 0, y, 639, y, color)
        for y in range(0, 360, 2):
            if y < 140:
                dither(sky, 0, y, 639, y, C["night_sky"] if name == "sky_night" else C["dried_blood"], 3,
                       offset=y // 2)
        if moon:
            ellipse(sky, 500, 40, 536, 76, C["steel_highlight"])
            ellipse(sky, 512, 48, 520, 56, C["steel"])
            ellipse(sky, 522, 62, 528, 68, C["steel"])
        save(sky, f"environment/street/{name}.png", with_normal=False)

    houses = new(640, 120)
    for x in range(0, 640, 64):
        height = 40 + (x * 7) % 50
        rect(houses, x, 120 - height, x + 62, 119, C["deep_shadow"])
        poly(houses, [(x, 120 - height), (x + 31, 120 - height - 20), (x + 62, 120 - height)], C["void"])
        for wx in (x + 12, x + 38):
            rect(houses, wx, 120 - height + 14, wx + 8, 120 - height + 24, C["void"])
    save(houses, "environment/street/parallax_houses.png", with_normal=False)

    day = new(640, 360)
    for y in range(360):
        t = y / 239
        if t < 0.35:
            color = C["cool_mid"]
        elif t < 0.8:
            color = C["moon_highlight"]
        else:
            color = C["cold_specular"]
        rect(day, 0, y, 639, y, color)
    for x, y, w in ((80, 60, 90), (300, 36, 120), (470, 88, 70)):
        rect(day, x, y, x + w, y + 3, C["cold_specular"])
        rect(day, x + 12, y - 4, x + w - 12, y - 1, C["cold_specular"])
    save(day, "environment/street/sky_day.png", with_normal=False)
    review.append(("sky day", day))

    mountains = new(640, 240)
    rng = random.Random(91)
    peaks = [(0, 240), (0, 150), (90, 70), (170, 130), (260, 40), (340, 120), (430, 60), (520, 140), (600, 90), (640, 160), (640, 240)]
    poly(mountains, peaks, C["cool_mid"])
    ridge = [(0, 240), (0, 168), (90, 92), (170, 150), (260, 62), (340, 140), (430, 82), (520, 158), (600, 110), (640, 178), (640, 240)]
    poly(mountains, ridge, C["moonlit_stone"])
    for x, y in ((84, 104), (255, 74), (424, 94), (596, 122)):
        line(mountains, [(x, y), (x + 18, y + 40)], C["night_sky"])
        line(mountains, [(x + 18, y + 40), (x + 34, y + 26)], C["night_sky"])
    save(mountains, "environment/street/mountains.png", with_normal=False)
    review.append(("mountains", mountains))

    treeline = new(640, 120)
    rng = random.Random(77)
    for x in range(0, 640, 34):
        height = rng.randint(60, 110)
        poly(
            treeline,
            [(x, 120), (x + 17, 120 - height), (x + 34, 120)],
            C["deep_shadow"],
        )
        poly(
            treeline,
            [(x + 17, 120 - height), (x + 26, 120), (x + 34, 120)],
            C["void"],
        )
    for x in range(0, 640, 34):
        rect(treeline, x + 15, 108, x + 19, 120, C["void"])
    save(treeline, "environment/street/treeline.png", with_normal=False)
    review.append(("treeline", treeline))

    crater = new(560, 180)
    ellipse(crater, 0, 40, 559, 179, C["iron"])
    ellipse(crater, 40, 62, 519, 179, C["iron_shadow"])
    ellipse(crater, 110, 84, 449, 179, C["dark_base"])
    ellipse(crater, 190, 112, 369, 179, C["void"])
    arc = [
        (int(280 + 278 * math.cos(a)), int(110 + 70 * math.sin(a)))
        for a in [math.pi * (1 + i / 40) for i in range(0, 21)]
    ]
    line(crater, arc, C["steel_highlight"])
    outline(crater)
    save(crater, "environment/street/crater_rim.png")
    review.append(("crater rim", crater))

    return review


def generate_openings() -> list:
    review = []

    def window(variant: str) -> None:
        image = new(32, 32)
        rect(image, 0, 0, 31, 31, C["wood_shadow"])
        rect(image, 2, 2, 29, 29, C["night_sky"])
        rect(image, 3, 3, 28, 28, C["cool_mid"] if variant != "broken" else C["void"])
        line(image, [(4, 4), (14, 14)], C["moon_highlight"])
        line(image, [(6, 28), (26, 6)], C["moon_highlight"])
        if variant in ("cracked", "broken"):
            line(image, [(16, 3), (12, 14), (20, 20), (16, 28)], C["void"])
            if variant == "broken":
                poly(image, [(10, 10), (22, 10), (28, 22), (14, 28), (8, 18)], C["void"])
        if variant == "wood":
            for y in (6, 14, 22):
                rect(image, 1, y, 30, y + 4, C["wood_base"])
                line(image, [(1, y), (30, y)], C["wood_light"])
        elif variant == "stone":
            for y in (2, 11, 20, 29):
                rect(image, 1, y, 30, y + 2, C["steel"])
                rect(image, 1, y, 30, y, C["steel_highlight"])
            for x in (6, 16, 26):
                rect(image, x, 1, x + 2, 30, C["iron"])
        elif variant == "iron":
            for x in (3, 10, 17, 24):
                rect(image, x, 1, x + 2, 30, C["iron"])
                line(image, [(x, 1), (x, 30)], C["steel"])
            for y in (6, 18, 28):
                rect(image, 1, y, 30, y + 1, C["steel_highlight"])
        border(image, 0, 0, 31, 31, C["dark_wood"], 2)
        border(image, 2, 2, 29, 29, C["wood_light"], 1)
        outline(image)
        save(image, f"environment/openings/window_{variant}.png")
        review.append((f"window {variant}", image))

    for variant in ("intact", "cracked", "broken", "wood", "stone", "iron"):
        window(variant)

    def door(variant: str) -> None:
        image = new(32, 64)
        rect(image, 0, 0, 31, 63, C["dark_wood"])
        if variant == "stone":
            fill = C["iron_shadow"]
        elif variant == "iron":
            fill = C["deep_shadow"]
        else:
            fill = C["wood_base"] if variant != "broken" else C["void"]
        rect(image, 2, 2, 29, 61, fill)
        border(image, 2, 2, 29, 61, C["wood_light"], 1)
        rect(image, 13, 32, 15, 35, C["steel"])
        if variant == "broken":
            poly(image, [(2, 2), (14, 2), (8, 26), (2, 20)], C["deep_shadow"])
            poly(image, [(29, 20), (20, 58), (29, 61)], C["deep_shadow"])
            line(image, [(2, 2), (8, 26)], C["wood_shadow"])
            line(image, [(29, 20), (20, 58)], C["wood_shadow"])
        if variant == "wood":
            for y in (8, 24, 40, 56):
                rect(image, 1, y, 30, y + 4, C["wood_light"])
        elif variant == "stone":
            for y in (4, 18, 32, 46, 60):
                rect(image, 2, y, 29, y + 2, C["steel"])
                rect(image, 2, y, 29, y, C["steel_highlight"])
            for x in (8, 22):
                rect(image, x, 2, x + 2, 61, C["iron"])
        elif variant == "iron":
            for x in (4, 11, 18, 25):
                rect(image, x, 2, x + 2, 61, C["iron"])
                line(image, [(x, 2), (x, 61)], C["steel"])
            for y in (8, 24, 40, 56):
                rect(image, 2, y, 29, y + 1, C["steel_highlight"])
        outline(image)
        save(image, f"environment/openings/door_{variant}.png")
        review.append((f"door {variant}", image))

    for variant in ("intact", "broken", "wood", "stone", "iron"):
        door(variant)

    rubble = new(32, 32)
    ellipse(rubble, 2, 22, 29, 31, C["dark_wood"])
    for _ in range(26):
        rng = random.Random(43)
        x = rng.randint(1, 25)
        y = rng.randint(10, 28)
        color = C["wood_base"] if rng.random() < 0.5 else C["iron"]
        rect(rubble, x, y, x + rng.randint(2, 6), y + rng.randint(1, 3), color)
        rect(rubble, x, y, x + 1, y, C["steel"] if color == C["iron"] else C["wood_light"])
    outline(rubble)
    save(rubble, "environment/openings/rubble.png")
    review.append(("rubble", rubble))

    return review


def generate() -> list:
    return generate_tiles() + generate_exterior() + generate_openings()
