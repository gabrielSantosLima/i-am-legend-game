"""Props, pickups, furniture and location-specific set dressing."""

from __future__ import annotations

import random

from .draw import (
    C,
    border,
    dither,
    ellipse,
    line,
    new,
    outline,
    poly,
    rect,
    save,
)

REVIEW = []


def _prop(name: str, width: int, height: int, painter, normal: bool = True, review: bool = False) -> None:
    image = new(width, height)
    painter(image)
    outline(image)
    save(image, f"environment/props/{name}.png", with_normal=normal)
    if review:
        REVIEW.append((name.replace("prop_", ""), image))


def _icon(name: str, painter) -> None:
    image = new(16, 16)
    painter(image)
    outline(image)
    save(image, f"ui/icons/icon_{name}.png", with_normal=False)


def generate_icons() -> None:
    def wood(img):
        rect(img, 1, 4, 14, 7, C["wood_base"])
        rect(img, 1, 9, 14, 12, C["wood_base"])
        line(img, [(1, 4), (14, 4)], C["wood_light"])
        line(img, [(1, 9), (14, 9)], C["wood_light"])
        rect(img, 1, 7, 14, 8, C["dark_wood"])

    def stone(img):
        poly(img, [(2, 12), (4, 5), (10, 3), (14, 8), (12, 13)], C["iron"])
        poly(img, [(4, 6), (9, 4), (12, 7), (10, 11), (5, 12)], C["steel"])
        line(img, [(5, 8), (9, 7), (11, 10)], C["steel_highlight"])

    def iron(img):
        poly(img, [(2, 12), (3, 6), (11, 3), (14, 7), (12, 12)], C["steel"])
        line(img, [(4, 7), (10, 5)], C["steel_highlight"])
        line(img, [(4, 10), (11, 9)], C["iron"])
        rect(img, 5, 11, 9, 12, C["iron_shadow"])

    def fuel(img):
        rect(img, 3, 4, 12, 14, C["dried_blood"])
        rect(img, 4, 1, 8, 3, C["iron"])
        rect(img, 4, 5, 11, 7, C["blood_shadow"])
        line(img, [(5, 8), (10, 8)], C["steel"])
        rect(img, 6, 11, 9, 13, C["fire_highlight"])

    def stake(img):
        line(img, [(3, 13), (12, 2)], C["wood_light"], width=3)
        line(img, [(3, 13), (10, 3)], C["wood_base"], width=1)
        rect(img, 11, 1, 13, 3, C["steel"])

    def cross(img):
        rect(img, 6, 1, 9, 14, C["wood_light"])
        rect(img, 2, 5, 13, 8, C["wood_light"])
        line(img, [(7, 2), (7, 14)], C["wood_base"])
        rect(img, 6, 5, 9, 8, C["steel_highlight"])

    def garlic(img):
        ellipse(img, 4, 6, 12, 14, C["steel_highlight"])
        rect(img, 5, 8, 11, 13, C["steel_highlight"])
        line(img, [(5, 8), (5, 13)], C["steel"])
        line(img, [(11, 8), (11, 13)], C["steel"])
        line(img, [(8, 6), (8, 2)], C["foliage"])
        line(img, [(8, 4), (5, 1)], C["foliage_light"])
        line(img, [(8, 4), (11, 1)], C["foliage_light"])

    def garlic_bomb(img):
        ellipse(img, 2, 5, 13, 14, C["steel_highlight"])
        rect(img, 1, 9, 14, 11, C["steel"])
        line(img, [(8, 5), (8, 1)], C["wood_shadow"], width=2)
        rect(img, 8, 1, 9, 2, C["fire_light"])

    def key(img):
        ellipse(img, 1, 4, 8, 11, C["steel"])
        ellipse(img, 3, 6, 6, 9, (0, 0, 0, 0))
        rect(img, 7, 7, 14, 9, C["steel"])
        rect(img, 12, 9, 14, 12, C["steel"])
        line(img, [(2, 5), (5, 5)], C["steel_highlight"])

    def book(img):
        rect(img, 2, 3, 13, 13, C["dried_blood"])
        rect(img, 3, 4, 12, 12, C["steel_highlight"])
        line(img, [(3, 4), (3, 12)], C["blood_shadow"])
        rect(img, 5, 6, 10, 7, C["iron"])
        rect(img, 5, 9, 9, 10, C["iron"])

    def letter(img):
        rect(img, 1, 4, 14, 12, C["steel_highlight"])
        poly(img, [(1, 4), (8, 9), (14, 4)], C["steel"])
        line(img, [(1, 4), (8, 9)], C["iron"])
        line(img, [(14, 4), (8, 9)], C["iron"])
        rect(img, 5, 6, 10, 7, C["fresh_blood"])

    def pills(img):
        rect(img, 3, 4, 12, 13, C["steel_highlight"])
        rect(img, 3, 4, 12, 7, C["steel"])
        rect(img, 5, 8, 10, 11, C["fresh_blood"])
        line(img, [(8, 9), (8, 10)], C["void"])

    def flashlight(img):
        rect(img, 3, 5, 9, 12, C["iron"])
        rect(img, 9, 3, 13, 14, C["steel"])
        rect(img, 10, 5, 12, 7, C["fire_highlight"])
        rect(img, 10, 10, 12, 12, C["fire_highlight"])

    def candle(img):
        rect(img, 6, 5, 9, 13, C["steel_highlight"])
        rect(img, 6, 5, 9, 6, C["steel"])
        line(img, [(7, 4), (8, 2)], C["fire_light"])
        rect(img, 8, 2, 9, 4, C["fire_highlight"])

    def medical(img):
        rect(img, 1, 4, 14, 13, C["steel_highlight"])
        rect(img, 1, 4, 14, 6, C["steel"])
        rect(img, 6, 5, 9, 12, C["fresh_blood"])
        rect(img, 4, 7, 11, 10, C["fresh_blood"])
        rect(img, 6, 7, 9, 10, C["steel_highlight"])

    def battery(img):
        rect(img, 3, 4, 12, 13, C["iron"])
        rect(img, 3, 2, 7, 4, C["steel"])
        rect(img, 7, 2, 12, 4, C["iron_shadow"])
        rect(img, 5, 6, 10, 11, C["olive"])
        line(img, [(7, 8), (9, 8)], C["void"])

    def hammer(img):
        line(img, [(4, 13), (10, 4)], C["wood_light"], width=2)
        rect(img, 8, 1, 14, 5, C["steel"])
        rect(img, 9, 2, 13, 3, C["steel_highlight"])

    def saw(img):
        poly(img, [(1, 10), (12, 2), (14, 4), (5, 13)], C["steel"])
        for x in range(2, 12, 2):
            rect(img, x, 10 - x, x + 1, 11 - x, C["steel_highlight"])
        rect(img, 10, 1, 14, 4, C["wood_base"])

    def nails(img):
        for x, y in ((3, 2), (8, 1), (12, 4), (5, 8), (10, 10)):
            rect(img, x, y, x + 1, y + 5, C["steel"])
            rect(img, x - 1, y, x + 2, y, C["steel_highlight"])

    def toolbox(img):
        rect(img, 1, 5, 14, 13, C["dried_blood"])
        rect(img, 1, 5, 14, 6, C["blood_shadow"])
        rect(img, 5, 2, 10, 5, C["iron"])
        line(img, [(4, 8), (11, 8)], C["steel"])
        rect(img, 7, 8, 8, 10, C["steel_highlight"])

    painters = {
        "wood": wood,
        "stone": stone,
        "iron": iron,
        "fuel": fuel,
        "stake": stake,
        "cross": cross,
        "garlic": garlic,
        "garlic_bomb": garlic_bomb,
        "key": key,
        "book": book,
        "letter": letter,
        "pills": pills,
        "flashlight": flashlight,
        "candle": candle,
        "medical": medical,
        "battery": battery,
        "hammer": hammer,
        "saw": saw,
        "nails": nails,
        "toolbox": toolbox,
    }
    for name, painter in painters.items():
        _icon(name, painter)


def generate_props() -> None:
    def generator(img):
        rect(img, 2, 10, 29, 39, C["iron"])
        rect(img, 2, 10, 29, 13, C["steel"])
        rect(img, 4, 15, 27, 27, C["iron_shadow"])
        rect(img, 6, 17, 20, 25, C["steel"])
        rect(img, 7, 18, 15, 20, C["fire_highlight"])
        rect(img, 17, 18, 19, 20, C["olive"])
        line(img, [(7, 22), (19, 22)], C["void"])
        rect(img, 22, 17, 25, 25, C["steel_highlight"])
        line(img, [(23, 18), (23, 24)], C["void"])
        for x in (5, 13, 21):
            rect(img, x, 30, x + 3, 36, C["iron_shadow"])
        rect(img, 3, 37, 28, 39, C["void"])
        rect(img, 24, 4, 27, 10, C["iron"])
        rect(img, 23, 3, 28, 4, C["iron_shadow"])
        poly(img, [(24, 4), (27, 4), (29, 1)], (154, 161, 173, 90))
        rect(img, 6, 28, 16, 29, C["dried_blood"])

    def freezer(img):
        rect(img, 3, 4, 28, 47, C["steel"])
        rect(img, 3, 4, 28, 10, C["steel_highlight"])
        rect(img, 4, 5, 27, 6, C["moon_highlight"])
        line(img, [(3, 11), (28, 11)], C["iron"])
        rect(img, 5, 14, 26, 30, C["steel"])
        rect(img, 23, 16, 24, 24, C["iron"])
        rect(img, 5, 36, 12, 44, C["iron_shadow"])

    def tank(img):
        rect(img, 6, 8, 25, 46, C["iron"])
        rect(img, 8, 10, 23, 44, C["steel"])
        for y in (14, 22, 30, 38):
            line(img, [(8, y), (23, y)], C["iron_shadow"])
        rect(img, 4, 6, 27, 9, C["iron_shadow"])
        rect(img, 14, 2, 17, 7, C["iron"])

    def workbench(img):
        rect(img, 0, 8, 47, 14, C["wood_base"])
        rect(img, 0, 8, 47, 9, C["wood_light"])
        for x in (3, 43):
            rect(img, x, 14, x + 3, 31, C["wood_shadow"])
        rect(img, 8, 2, 20, 8, C["steel"])
        line(img, [(10, 3), (18, 3)], C["steel_highlight"])
        rect(img, 28, 3, 32, 8, C["wood_light"])
        rect(img, 38, 4, 44, 8, C["iron"])

    def bookshelf(img):
        rect(img, 1, 1, 30, 47, C["dark_wood"])
        for y in (4, 18, 32):
            rect(img, 2, y, 29, y + 1, C["wood_light"])
            for x in range(3, 28, 3):
                color = [C["dried_blood"], C["olive"], C["leather"], C["iron"]][x % 4]
                rect(img, x, y + 2, x + 2, y + 12, color)
            rect(img, 2, y + 13, 29, y + 14, C["wood_shadow"])

    def microscope(img):
        rect(img, 4, 18, 19, 22, C["iron"])
        rect(img, 11, 8, 15, 18, C["steel"])
        rect(img, 8, 4, 16, 8, C["iron"])
        line(img, [(14, 3), (18, 1)], C["steel_highlight"])
        ellipse(img, 15, 14, 20, 18, C["steel_highlight"])
        rect(img, 6, 22, 17, 23, C["void"])

    def crate(img):
        rect(img, 1, 1, 30, 30, C["wood_base"])
        border(img, 1, 1, 30, 30, C["wood_light"], 2)
        line(img, [(1, 1), (30, 30)], C["wood_shadow"], 2)
        line(img, [(30, 1), (1, 30)], C["wood_shadow"], 2)
        border(img, 1, 1, 30, 30, C["dark_wood"], 1)

    def barrel(img):
        rect(img, 2, 4, 21, 31, C["wood_base"])
        line(img, [(2, 4), (2, 31)], C["wood_light"])
        line(img, [(21, 4), (21, 31)], C["dark_wood"])
        for y in (8, 16, 24):
            rect(img, 1, y, 22, y + 2, C["iron"])
        ellipse(img, 2, 1, 21, 7, C["wood_shadow"])

    def fuel_can(img):
        rect(img, 3, 6, 12, 23, C["dried_blood"])
        rect(img, 3, 6, 12, 8, C["blood_shadow"])
        rect(img, 4, 3, 8, 6, C["iron"])
        line(img, [(5, 10), (10, 10)], C["steel"])
        line(img, [(5, 14), (10, 14)], C["steel"])

    def wood_pile(img):
        for index, y in enumerate((10, 7, 4)):
            for x in range(2, 30, 6):
                rect(img, x, y, x + 5, y + 2, C["wood_base"] if index % 2 else C["wood_light"])
        rect(img, 0, 13, 31, 15, C["dark_wood"])

    def sofa(img):
        rect(img, 2, 6, 61, 18, C["dried_blood"])
        rect(img, 2, 6, 61, 8, C["blood_shadow"])
        rect(img, 0, 10, 6, 22, C["blood_shadow"])
        rect(img, 57, 10, 63, 22, C["blood_shadow"])
        rect(img, 8, 12, 30, 18, C["blood_shadow"])
        rect(img, 33, 12, 55, 18, C["blood_shadow"])

    def armchair(img):
        rect(img, 4, 4, 27, 16, C["olive"])
        rect(img, 2, 8, 7, 22, C["foliage"])
        rect(img, 24, 8, 29, 22, C["foliage"])
        rect(img, 7, 12, 24, 18, C["foliage"])
        rect(img, 6, 20, 9, 23, C["dark_wood"])
        rect(img, 22, 20, 25, 23, C["dark_wood"])

    def table(img):
        rect(img, 1, 4, 46, 9, C["wood_base"])
        rect(img, 1, 4, 46, 5, C["wood_light"])
        for x in (5, 40):
            rect(img, x, 9, x + 3, 19, C["wood_shadow"])
        rect(img, 10, 9, 14, 15, C["dark_wood"])

    def tv(img):
        rect(img, 2, 3, 29, 23, C["iron"])
        rect(img, 4, 5, 27, 18, C["void"])
        rect(img, 6, 7, 24, 15, C["night_sky"])
        line(img, [(8, 9), (20, 9)], C["cool_mid"])
        rect(img, 6, 20, 10, 21, C["steel"])
        rect(img, 12, 20, 22, 21, C["iron_shadow"])

    def rug(img):
        rect(img, 0, 2, 63, 17, C["dried_blood"])
        border(img, 1, 3, 62, 16, C["blood_shadow"], 2)
        border(img, 4, 6, 59, 13, C["brick"], 1)
        for x in range(8, 56, 8):
            rect(img, x, 8, x + 3, 11, C["blood_shadow"])

    def bed(img):
        rect(img, 2, 6, 61, 31, C["wood_shadow"])
        rect(img, 4, 8, 59, 28, C["steel_highlight"])
        rect(img, 4, 8, 59, 14, C["steel"])
        rect(img, 8, 10, 26, 16, C["steel_highlight"])
        rect(img, 2, 4, 61, 7, C["dark_wood"])
        rect(img, 2, 26, 10, 31, C["wood_base"])

    def fridge(img):
        rect(img, 2, 3, 29, 47, C["steel_highlight"])
        line(img, [(2, 16), (29, 16)], C["iron"])
        rect(img, 24, 6, 25, 13, C["iron"])
        rect(img, 24, 19, 25, 26, C["iron"])
        rect(img, 4, 34, 10, 44, C["steel"])

    def stove(img):
        rect(img, 1, 6, 30, 31, C["steel_highlight"])
        rect(img, 1, 6, 30, 8, C["steel"])
        for x in (5, 14, 23):
            ellipse(img, x, 9, x + 5, 13, C["void"])
        rect(img, 3, 18, 28, 29, C["iron_shadow"])
        rect(img, 6, 20, 25, 21, C["iron"])

    def sink(img):
        rect(img, 0, 4, 31, 10, C["steel"])
        rect(img, 3, 10, 28, 21, C["steel_highlight"])
        rect(img, 6, 12, 25, 18, C["iron_shadow"])
        rect(img, 14, 1, 16, 7, C["steel"])
        line(img, [(16, 1), (21, 1)], C["steel_highlight"])

    def bathtub(img):
        rect(img, 1, 4, 62, 21, C["steel_highlight"])
        rect(img, 3, 6, 60, 16, C["steel"])
        rect(img, 6, 8, 57, 13, C["night_sky"])
        rect(img, 1, 4, 4, 21, C["steel"])
        rect(img, 59, 4, 62, 21, C["steel"])

    def toilet(img):
        rect(img, 4, 2, 19, 14, C["steel_highlight"])
        rect(img, 6, 4, 17, 12, C["steel"])
        rect(img, 2, 14, 21, 27, C["steel_highlight"])
        ellipse(img, 4, 15, 20, 24, C["steel"])
        ellipse(img, 7, 17, 17, 22, C["night_sky"])
        rect(img, 5, 27, 19, 31, C["steel"])

    def mirror(img):
        rect(img, 2, 1, 21, 31, C["wood_base"])
        rect(img, 4, 3, 19, 29, C["cool_mid"])
        line(img, [(6, 26), (17, 6)], C["moon_highlight"])
        line(img, [(9, 27), (18, 12)], C["steel"])

    def fireplace(img):
        rect(img, 0, 4, 47, 31, C["iron"])
        rect(img, 3, 8, 44, 31, C["void"])
        rect(img, 8, 18, 39, 31, C["dark_wood"])
        poly(img, [(12, 28), (19, 14), (24, 22), (30, 12), (37, 28)], C["fire_core"])
        poly(img, [(16, 28), (22, 18), (27, 24), (32, 17), (35, 28)], C["fire_light"])
        rect(img, 0, 0, 47, 4, C["wood_shadow"])

    def mural(img):
        rect(img, 0, 0, 63, 31, C["night_sky"])
        for y in range(6, 26):
            dither(img, 0, y, 63, y, C["cool_mid"], 5, offset=y)
        poly(img, [(0, 31), (0, 22), (12, 18), (23, 23), (38, 16), (52, 21), (63, 17), (63, 31)], C["olive"])
        ellipse(img, 48, 4, 58, 14, C["steel_highlight"])
        rect(img, 0, 0, 63, 2, C["wood_base"])

    def lamp(img):
        rect(img, 5, 18, 10, 46, C["iron"])
        rect(img, 6, 18, 7, 46, C["steel"])
        rect(img, 1, 44, 15, 47, C["iron_shadow"])
        poly(img, [(0, 18), (15, 18), (12, 5), (3, 5)], C["steel"])
        poly(img, [(2, 17), (13, 17), (11, 8), (4, 8)], C["fire_highlight"])
        rect(img, 4, 10, 11, 15, C["fire_light"])
        line(img, [(7, 5), (7, 1)], C["iron"])

    def radio(img):
        rect(img, 1, 4, 14, 13, C["wood_base"])
        rect(img, 3, 6, 8, 11, C["dark_wood"])
        line(img, [(9, 6), (12, 6)], C["steel"])
        line(img, [(9, 8), (12, 8)], C["steel"])
        ellipse(img, 10, 10, 12, 12, C["steel"])

    def clock(img):
        ellipse(img, 1, 1, 14, 14, C["wood_base"])
        ellipse(img, 2, 2, 13, 13, C["steel_highlight"])
        line(img, [(8, 8), (8, 4)], C["void"])
        line(img, [(8, 8), (11, 8)], C["void"])
        rect(img, 7, 0, 9, 1, C["steel"])

    def market_shelf(img):
        rect(img, 0, 0, 63, 47, C["iron"])
        for y in (4, 18, 32):
            rect(img, 1, y, 62, y + 1, C["steel"])
            for x in range(3, 60, 7):
                color = [C["steel_highlight"], C["olive"], C["brick"], C["leather"]][x % 4]
                rect(img, x, y + 2, x + 4, y + 12, color)
        rect(img, 0, 44, 63, 47, C["iron_shadow"])

    def counter(img):
        rect(img, 0, 4, 63, 13, C["wood_base"])
        rect(img, 0, 4, 63, 5, C["wood_light"])
        rect(img, 2, 13, 61, 23, C["wood_shadow"])
        for x in range(6, 60, 10):
            rect(img, x, 15, x + 6, 21, C["dark_wood"])
        rect(img, 44, 0, 56, 4, C["steel"])

    def cart(img):
        rect(img, 2, 8, 29, 18, C["steel_highlight"])
        for x in range(5, 28, 5):
            line(img, [(x, 8), (x, 18)], C["iron"])
        line(img, [(2, 18), (6, 23)], C["iron"])
        line(img, [(29, 18), (25, 23)], C["iron"])
        ellipse(img, 4, 20, 10, 26, C["void"])
        ellipse(img, 21, 20, 27, 26, C["void"])
        line(img, [(27, 8), (31, 2)], C["steel"])

    def register(img):
        rect(img, 1, 6, 14, 14, C["iron"])
        rect(img, 3, 3, 12, 6, C["steel"])
        rect(img, 4, 8, 11, 10, C["olive"])
        for x in (4, 7, 10):
            rect(img, x, 12, x + 1, 13, C["steel_highlight"])

    def ladder(img):
        rect(img, 2, 0, 4, 63, C["wood_base"])
        rect(img, 11, 0, 13, 63, C["wood_base"])
        for y in range(4, 64, 8):
            rect(img, 2, y, 13, y + 1, C["wood_light"])

    def library_table(img):
        rect(img, 1, 6, 46, 12, C["wood_shadow"])
        rect(img, 1, 6, 46, 7, C["wood_base"])
        for x in (4, 41):
            rect(img, x, 12, x + 3, 23, C["dark_wood"])
        rect(img, 14, 2, 20, 6, C["steel_highlight"])
        rect(img, 22, 3, 28, 6, C["dried_blood"])

    def catalog(img):
        rect(img, 2, 2, 29, 31, C["wood_shadow"])
        rect(img, 4, 4, 27, 29, C["wood_base"])
        for y in range(6, 28, 4):
            for x in range(6, 26, 4):
                rect(img, x, y, x + 2, y + 2, C["steel_highlight"])
                rect(img, x, y + 2, x + 2, y + 3, C["void"])

    def prison_bars(img):
        for x in range(2, 32, 6):
            rect(img, x, 0, x + 2, 63, C["steel"])
            line(img, [(x, 0), (x, 63)], C["steel_highlight"])
        rect(img, 0, 8, 31, 10, C["iron"])
        rect(img, 0, 42, 31, 44, C["iron"])

    def cell_door(img):
        rect(img, 0, 0, 31, 63, C["iron"])
        rect(img, 3, 3, 28, 60, C["void"])
        for x in range(5, 28, 5):
            rect(img, x, 3, x + 2, 60, C["steel"])
        rect(img, 3, 20, 28, 23, C["iron_shadow"])
        rect(img, 22, 30, 26, 36, C["steel_highlight"])

    def prison_bed(img):
        rect(img, 0, 8, 47, 23, C["iron"])
        rect(img, 2, 10, 45, 17, C["steel_highlight"])
        rect(img, 2, 10, 45, 12, C["steel"])
        for x in (2, 43):
            rect(img, x, 17, x + 2, 23, C["iron_shadow"])

    def grate(img):
        rect(img, 1, 1, 30, 30, C["deep_shadow"])
        for x in range(3, 30, 5):
            rect(img, x, 2, x + 2, 29, C["steel"])
        for y in (6, 16, 26):
            rect(img, 2, y, 29, y + 2, C["iron"])
        border(img, 0, 0, 31, 31, C["void"], 2)

    def ash_mound(img):
        ellipse(img, 0, 6, 63, 15, C["iron_shadow"])
        ellipse(img, 4, 3, 40, 12, C["steel"])
        ellipse(img, 16, 1, 52, 10, C["steel_highlight"])
        for x in range(4, 60, 7):
            rect(img, x, 9, x + 2, 10, C["void"])

    def bones(img):
        for x, y in ((2, 4), (9, 7), (5, 12)):
            rect(img, x, y, x + 5, y + 1, C["steel_highlight"])
            rect(img, x, y - 1, x, y + 1, C["steel_highlight"])
            rect(img, x + 5, y - 1, x + 5, y + 1, C["steel_highlight"])
        ellipse(img, 2, 8, 8, 13, C["steel"])

    def crane(img):
        rect(img, 2, 58, 42, 62, C["iron_shadow"])
        rect(img, 4, 56, 38, 58, C["iron"])
        rect(img, 8, 12, 14, 58, C["iron"])
        for y in range(14, 58, 8):
            line(img, [(9, y), (13, y + 6)], C["steel"])
            line(img, [(13, y), (9, y + 6)], C["steel"])
        line(img, [(11, 12), (58, 12)], C["iron"], width=2)
        line(img, [(11, 10), (58, 10)], C["steel"], width=1)
        line(img, [(14, 12), (8, 24)], C["iron"], width=2)
        line(img, [(54, 12), (54, 32)], C["steel_highlight"], width=1)
        rect(img, 50, 32, 58, 35, C["steel"])
        line(img, [(54, 35), (54, 41)], C["steel"], width=1)
        rect(img, 52, 41, 57, 42, C["steel_highlight"])
        rect(img, 52, 42, 53, 46, C["steel_highlight"])
        rect(img, 9, 6, 14, 12, C["iron_shadow"])
        rect(img, 2, 58, 42, 59, C["steel"])

    def papers(img):
        for index, (x, y) in enumerate(((2, 2), (7, 6), (1, 10))):
            rect(img, x, y, x + 12, y + 8, C["steel_highlight"])
            line(img, [(x + 2, y + 2), (x + 10, y + 2)], C["iron"])
            line(img, [(x + 2, y + 4), (x + 8, y + 4)], C["iron"])

    def jars(img):
        for x, color in ((2, C["fresh_blood"]), (10, C["olive"]), (18, C["dried_blood"])):
            rect(img, x, 4, x + 6, 14, C["steel"])
            rect(img, x + 1, 6, x + 5, 13, color)
            rect(img, x, 2, x + 6, 5, C["iron"])

    def flasks(img):
        for x, color in ((2, C["olive"]), (10, C["fresh_blood"]), (18, C["steel_highlight"])):
            poly(img, [(x, 6), (x + 6, 6), (x + 5, 14), (x + 1, 14)], C["steel"])
            rect(img, x + 1, 9, x + 5, 13, color)
            rect(img, x + 1, 2, x + 4, 6, C["steel_highlight"])

    def newspaper(img):
        rect(img, 1, 2, 30, 22, C["steel_highlight"])
        rect(img, 3, 4, 28, 6, C["iron"])
        for y in (8, 11, 14, 17):
            line(img, [(3, y), (16, y)], C["iron_shadow"])
        rect(img, 19, 8, 28, 18, C["steel"])

    def poster(img):
        rect(img, 2, 1, 29, 30, C["steel_highlight"])
        rect(img, 4, 3, 27, 12, C["dried_blood"])
        for y in (15, 19, 23, 27):
            line(img, [(5, y), (24, y)], C["iron"])
        border(img, 2, 1, 29, 30, C["iron"], 1)

    props = [
        ("generator", 32, 40, generator, True),
        ("freezer", 32, 48, freezer, True),
        ("water_tank", 32, 48, tank, True),
        ("workbench", 48, 32, workbench, True),
        ("bookshelf", 32, 48, bookshelf, True),
        ("microscope", 24, 24, microscope, True),
        ("crate", 32, 32, crate, True),
        ("barrel", 24, 32, barrel, True),
        ("fuel_can", 16, 24, fuel_can, True),
        ("wood_pile", 32, 16, wood_pile, True),
        ("sofa", 64, 24, sofa, True),
        ("armchair", 32, 24, armchair, True),
        ("table", 48, 20, table, True),
        ("tv", 32, 24, tv, True),
        ("rug", 64, 20, rug, True),
        ("bed", 64, 32, bed, True),
        ("fridge", 32, 48, fridge, True),
        ("stove", 32, 32, stove, True),
        ("sink", 32, 24, sink, True),
        ("bathtub", 64, 24, bathtub, True),
        ("toilet", 24, 32, toilet, True),
        ("mirror", 24, 32, mirror, True),
        ("fireplace", 48, 32, fireplace, True),
        ("mural", 64, 32, mural, True),
        ("lamp", 16, 48, lamp, True),
        ("radio", 16, 16, radio, True),
        ("clock", 16, 16, clock, True),
        ("market_shelf", 64, 48, market_shelf, True),
        ("market_counter", 64, 24, counter, True),
        ("cart", 32, 24, cart, True),
        ("register", 16, 16, register, True),
        ("ladder", 16, 64, ladder, True),
        ("library_table", 48, 24, library_table, True),
        ("catalog", 32, 32, catalog, True),
        ("prison_bars", 32, 64, prison_bars, True),
        ("cell_door", 32, 64, cell_door, True),
        ("prison_bed", 48, 24, prison_bed, True),
        ("prison_grate", 32, 32, grate, True),
        ("ash_mound", 64, 16, ash_mound, True),
        ("bones", 16, 16, bones, False),
        ("crane", 64, 64, crane, True),
        ("papers", 16, 16, papers, False),
        ("jars", 26, 16, jars, True),
        ("flasks", 26, 16, flasks, True),
        ("newspaper", 32, 24, newspaper, False),
        ("poster", 32, 32, poster, False),
    ]
    for name, width, height, painter, normal in props:
        _prop(name, width, height, painter, normal=normal, review=name in {
            "generator", "freezer", "workbench", "bookshelf", "crate", "sofa",
            "fireplace", "market_shelf", "prison_bars", "crane", "mural", "lamp",
        })


def generate() -> list:
    REVIEW.clear()
    generate_icons()
    generate_props()
    return list(REVIEW)
