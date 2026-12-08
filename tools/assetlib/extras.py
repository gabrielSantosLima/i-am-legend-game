"""Remaining set dressing: garage, decals, loot, gate, UI overlays."""

from __future__ import annotations

import math

from PIL import Image

from .draw import ASSETS, C, border, dither, ellipse, line, new, outline, poly, rect, save


def generate() -> list:
    review = []

    def garage(variant: str) -> None:
        image = new(64, 64)
        rect(image, 0, 0, 63, 63, C["dark_wood"])
        fill = C["wood_shadow"]
        if variant == "stone":
            fill = C["iron_shadow"]
        elif variant == "iron":
            fill = C["deep_shadow"]
        rect(image, 2, 2, 61, 61, fill)
        border(image, 2, 2, 61, 61, C["wood_light"], 1)
        for y in range(8, 60, 10):
            rect(image, 2, y, 61, y + 1, C["dark_wood"])
            for x in range(4, 60, 8):
                rect(image, x, y + 2, x + 5, y + 8, C["wood_base"] if variant == "intact" else fill)
        if variant == "broken":
            poly(image, [(4, 4), (30, 4), (22, 30), (6, 26)], C["void"])
            poly(image, [(62, 30), (44, 62), (62, 62)], C["void"])
        if variant == "wood":
            for y in (6, 22, 38, 54):
                rect(image, 1, y, 62, y + 5, C["wood_base"])
                line(image, [(1, y), (62, y)], C["wood_light"])
        elif variant == "stone":
            for y in (4, 18, 32, 46, 60):
                rect(image, 2, y, 61, y + 2, C["steel"])
                rect(image, 2, y, 61, y, C["steel_highlight"])
            for x in (14, 30, 46):
                rect(image, x, 2, x + 2, 61, C["iron"])
        elif variant == "iron":
            for x in (4, 18, 32, 46, 60):
                rect(image, x, 2, x + 3, 61, C["iron"])
                line(image, [(x, 2), (x, 61)], C["steel_highlight"])
            for y in (10, 30, 50):
                rect(image, 2, y, 61, y + 1, C["steel_highlight"])
                for x in (8, 24, 40, 56):
                    rect(image, x, y - 1, x + 1, y + 2, C["steel"])
        rect(image, 26, 28, 37, 31, C["steel"])
        outline(image)
        save(image, f"environment/openings/garage_{variant}.png")
        review.append((f"garage {variant}", image))

    for variant in ("intact", "broken", "wood", "stone", "iron"):
        garage(variant)

    mailbox = new(16, 32)
    rect(mailbox, 6, 12, 9, 31, C["wood_shadow"])
    rect(mailbox, 1, 4, 14, 12, C["iron"])
    rect(mailbox, 2, 5, 13, 7, C["steel"])
    line(mailbox, [(13, 5), (13, 1)], C["steel_highlight"], width=1)
    rect(mailbox, 12, 1, 14, 2, C["fresh_blood"])
    outline(mailbox)
    save(mailbox, "environment/house/mailbox.png")
    review.append(("mailbox", mailbox))

    stairs = new(32, 32)
    for index, y in enumerate((24, 18, 12, 6)):
        rect(stairs, index * 4, y, 31, 31, C["wood_base"] if index % 2 else C["wood_shadow"])
        line(stairs, [(index * 4, y), (31, y)], C["wood_light"])
    outline(stairs)
    save(stairs, "environment/house/stairs.png")

    greenhouse = new(64, 48)
    rect(greenhouse, 2, 10, 61, 47, C["void"])
    for x in (2, 20, 38, 56):
        rect(greenhouse, x, 2, x + 5, 47, C["steel"])
    for y in (10, 28, 44):
        rect(greenhouse, 2, y, 61, y + 2, C["iron"])
    for x in (8, 16, 26, 34, 44, 52):
        rect(greenhouse, x, 32, x + 6, 42, C["olive"])
        rect(greenhouse, x + 1, 28, x + 2, 36, C["foliage"])
    rect(greenhouse, 2, 2, 61, 6, C["iron_shadow"])
    outline(greenhouse)
    save(greenhouse, "environment/house/greenhouse.png")
    review.append(("greenhouse", greenhouse))

    def decal(name: str, painter, normal: bool = False) -> None:
        image = new(32, 32)
        painter(image)
        save(image, f"environment/decals/{name}.png", with_normal=normal)

    def grime(img):
        for index in range(30):
            x = (index * 7 + 3) % 29 + 1
            y = (index * 11 + 5) % 29 + 1
            ellipse(img, x, y, x + 3, y + 2, (21, 26, 36, 130))

    def blood(img):
        ellipse(img, 8, 10, 22, 22, (90, 31, 36, 180))
        ellipse(img, 12, 7, 18, 16, (138, 43, 47, 200))
        for x, y in ((5, 6), (26, 13), (10, 26), (24, 24)):
            ellipse(img, x, y, x + 3, y + 2, (192, 67, 63, 170))

    def crack(img):
        line(img, [(16, 0), (12, 9), (19, 16), (13, 24), (17, 31)], (7, 8, 12, 210), width=1)
        line(img, [(19, 16), (28, 20)], (7, 8, 12, 180), width=1)
        line(img, [(12, 9), (4, 12)], (7, 8, 12, 170), width=1)

    def moss(img):
        for x, y, r in ((6, 24, 5), (18, 26, 4), (26, 22, 3)):
            ellipse(img, x - r, y - r // 2, x + r, y + r // 2, (60, 91, 58, 160))
            ellipse(img, x - 2, y - 1, x + 2, y + 1, (111, 138, 85, 170))

    decal("grime", grime)
    decal("blood_stain", blood)
    decal("crack", crack)
    decal("moss", moss)

    gate = new(32, 64)
    rect(gate, 0, 0, 31, 63, C["iron"])
    rect(gate, 2, 2, 29, 61, C["deep_shadow"])
    for y in range(4, 60, 6):
        rect(gate, 2, y, 29, y + 1, C["iron_shadow"])
    line(gate, [(2, 4), (29, 58)], C["steel_highlight"], width=2)
    line(gate, [(2, 58), (29, 4)], C["steel"], width=2)
    rect(gate, 12, 28, 19, 37, C["steel"])
    ellipse(gate, 14, 30, 17, 34, C["void"])
    outline(gate)
    save(gate, "environment/openings/library_gate.png")
    review.append(("library gate", gate))

    sign = new(32, 24)
    rect(sign, 12, 10, 19, 23, C["wood_shadow"])
    rect(sign, 1, 1, 30, 10, C["steel"])
    rect(sign, 2, 2, 29, 9, C["iron"])
    poly(sign, [(6, 5), (14, 5), (14, 3), (20, 6), (14, 9), (14, 7), (6, 7)], C["steel_highlight"])
    outline(sign)
    save(sign, "environment/street/sign.png")
    review.append(("sign", sign))

    transition = new(32, 64)
    rect(transition, 0, 0, 31, 63, C["dark_wood"])
    rect(transition, 3, 3, 28, 60, C["void"])
    rect(transition, 4, 4, 27, 59, (255, 236, 190, 120))
    rect(transition, 14, 4, 17, 59, (255, 236, 190, 200))
    outline(transition)
    save(transition, "environment/openings/transition_door.png")

    def loot_can(img):
        rect(img, 3, 3, 12, 14, C["steel_highlight"])
        rect(img, 3, 3, 12, 5, C["steel"])
        rect(img, 4, 6, 11, 13, C["dried_blood"])
        rect(img, 4, 6, 11, 7, C["blood_highlight"])
        line(img, [(7, 1), (8, 1)], C["steel"], width=1)
        rect(img, 8, 1, 11, 2, C["steel"])
        line(img, [(5, 9), (10, 9)], C["blood_shadow"])

    def loot_bottle(img):
        rect(img, 5, 1, 10, 5, C["olive"])
        rect(img, 3, 5, 12, 15, C["steel"])
        rect(img, 4, 7, 11, 14, C["olive"])
        line(img, [(5, 8), (5, 13)], C["foliage"])
        rect(img, 3, 5, 12, 6, C["steel_highlight"])

    def loot_bag(img):
        poly(img, [(3, 6), (12, 6), (14, 14), (1, 14)], C["leather"])
        line(img, [(6, 6), (7, 2)], C["wood_base"])
        line(img, [(9, 6), (8, 2)], C["wood_base"])
        rect(img, 5, 8, 10, 12, C["wood_shadow"])

    def batteries(img):
        rect(img, 1, 4, 6, 14, C["iron"])
        rect(img, 9, 4, 14, 14, C["iron"])
        rect(img, 2, 2, 5, 4, C["steel_highlight"])
        rect(img, 10, 2, 13, 4, C["steel_highlight"])
        rect(img, 2, 6, 5, 12, C["olive"])
        rect(img, 10, 6, 13, 12, C["olive"])
        line(img, [(2, 8), (5, 8)], C["foliage"])
        line(img, [(10, 8), (13, 8)], C["foliage"])
        line(img, [(3, 10), (3, 11)], C["void"])
        line(img, [(11, 10), (11, 11)], C["void"])

    def torah(img):
        rect(img, 0, 2, 3, 15, C["wood_base"])
        rect(img, 12, 2, 15, 15, C["wood_base"])
        line(img, [(1, 2), (1, 15)], C["wood_light"])
        line(img, [(13, 2), (13, 15)], C["wood_light"])
        rect(img, 4, 4, 11, 13, C["steel_highlight"])
        for y in (6, 8, 10, 12):
            line(img, [(4, y), (11, y)], C["leather"])
        rect(img, 4, 4, 11, 5, C["leather"])
        rect(img, 7, 6, 9, 13, C["steel"])
        line(img, [(8, 7), (8, 12)], C["steel_highlight"])

    def lock(img):
        rect(img, 3, 7, 12, 14, C["steel"])
        rect(img, 4, 8, 11, 13, C["iron"])
        ellipse(img, 5, 1, 10, 8, C["steel_highlight"])
        ellipse(img, 7, 3, 8, 6, C["void"])
        rect(img, 7, 9, 8, 12, C["void"])

    def chain(img):
        for x, y in ((2, 2), (6, 5), (10, 8), (6, 11), (2, 14)):
            ellipse(img, x, y, x + 5, y + 4, C["steel"])
            ellipse(img, x + 1, y + 1, x + 4, y + 3, C["void"])

    def broken_chair(img):
        rect(img, 6, 16, 24, 20, C["wood_base"])
        rect(img, 6, 4, 9, 18, C["wood_shadow"])
        rect(img, 6, 16, 9, 30, C["wood_shadow"])
        line(img, [(24, 20), (30, 30)], C["wood_base"], width=2)
        line(img, [(8, 20), (2, 29)], C["wood_shadow"], width=2)
        rect(img, 18, 8, 24, 12, C["wood_shadow"])

    items = {
        "loot_can": loot_can,
        "loot_bottle": loot_bottle,
        "loot_bag": loot_bag,
        "batteries": batteries,
        "torah": torah,
        "lock": lock,
        "chain": chain,
        "broken_chair": broken_chair,
    }
    for name, painter in items.items():
        image = new(16 if name not in ("broken_chair",) else 32, 16 if name not in ("broken_chair",) else 32)
        painter(image)
        outline(image)
        save(image, f"environment/props/{name}.png")
        if name in ("loot_can", "torah", "lock", "batteries"):
            review.append((name, image))


    def car_burnt(img):
        poly(img, [(4, 12), (60, 12), (56, 23), (8, 23)], C["iron_shadow"])
        poly(img, [(18, 4), (46, 4), (54, 12), (10, 12)], C["iron"])
        poly(img, [(20, 6), (32, 6), (32, 12), (16, 12)], C["night_sky"])
        poly(img, [(34, 6), (44, 6), (48, 12), (34, 12)], C["night_sky"])
        rect(img, 6, 14, 58, 16, C["blood_shadow"])
        rect(img, 12, 18, 22, 20, C["dark_wood"])
        rect(img, 40, 18, 52, 20, C["dark_wood"])
        ellipse(img, 10, 22, 22, 31, C["void"])
        ellipse(img, 42, 22, 54, 31, C["void"])
        ellipse(img, 13, 25, 19, 29, C["steel"])
        ellipse(img, 45, 25, 51, 29, C["steel"])
        line(img, [(4, 12), (60, 12)], C["steel"])
        for x in (26, 35, 50):
            rect(img, x, 13, x + 2, 14, C["brick"])

    def bush_dead(img):
        line(img, [(16, 16), (16, 8)], C["dark_wood"], width=2)
        for x, y in ((16, 12), (8, 8), (24, 7), (4, 12), (28, 12)):
            line(img, [(16, 12), (x, y)], C["dark_wood"], width=1)
        for x, y in ((8, 8), (24, 7), (4, 12), (28, 12)):
            rect(img, x - 1, y - 1, x + 1, y, C["wood_shadow"])

    for name, width, height, painter in (
        ("car_burnt", 64, 32, car_burnt),
        ("bush_dead", 32, 16, bush_dead),
    ):
        image = new(width, height)
        painter(image)
        outline(image)
        save(image, f"environment/street/{name}.png")

    settings = new(200, 160)
    rect(settings, 0, 0, 199, 159, C["deep_shadow"])
    border(settings, 0, 0, 199, 159, C["steel"], 1)
    rect(settings, 4, 4, 195, 26, C["dark_base"])
    for y in range(38, 150, 22):
        rect(settings, 8, y, 120, y + 8, C["iron_shadow"])
        rect(settings, 130, y + 1, 190, y + 8, C["iron"])
        rect(settings, 150, y + 2, 170, y + 7, C["steel"])
    save(settings, "ui/panels/settings.png", with_normal=False)
    review.append(("settings", settings))

    low = new(640, 360)
    for y in range(360):
        for x in range(640):
            dx = (x - 320) / 320
            dy = (y - 180) / 180
            distance = math.sqrt(dx * dx + dy * dy)
            alpha = int(max(0.0, min(1.0, (distance - 0.65) * 2.0)) * 170)
            if alpha:
                low.putpixel((x, y), (90, 31, 36, alpha))
    save(low, "fx/low_health.png", with_normal=False)


    ruth = Image.open(ASSETS / "characters/ruth/ruth_idle_00.png").convert("RGBA")
    silhouette = new(64, 64)
    source_px = ruth.load()
    target_px = silhouette.load()
    for y in range(64):
        for x in range(64):
            if source_px[x, y][3] > 0:
                target_px[x, y] = (7, 8, 12, 255)
    save(silhouette, "characters/ruth/ruth_silhouette.png")
    review.append(("ruth silhouette", silhouette))

    def portrait(name: str, skin, skin_light, hair, hair_light, top, eye, beard: bool) -> None:
        image = new(64, 64)
        rect(image, 12, 46, 51, 63, top)
        rect(image, 14, 48, 49, 50, C["dark_wood"])
        rect(image, 22, 14, 41, 45, skin)
        rect(image, 21, 16, 23, 42, skin_light)
        rect(image, 18, 8, 44, 20, hair)
        rect(image, 16, 12, 19, 40, hair)
        rect(image, 28, 9, 40, 12, hair_light)
        rect(image, 35, 26, 38, 28, C["steel_highlight"])
        rect(image, 36, 27, 37, 28, eye)
        rect(image, 40, 31, 41, 32, skin_light)
        rect(image, 30, 36, 37, 38, C["dried_blood"])
        if beard:
            rect(image, 27, 38, 38, 44, C["wood_shadow"])
        else:
            rect(image, 31, 38, 36, 39, C["blood_shadow"])
        outline(image)
        save(image, f"characters/portraits/portrait_{name}.png")
        review.append((f"portrait {name}", image))

    portrait("player", C["skin_base"], C["skin_light"], C["dark_wood"], C["wood_shadow"], C["brick"], C["void"], True)
    portrait("ruth", C["skin_light"], C["skin_light"], C["blood_shadow"], C["fresh_blood"], C["steel"], C["void"], False)
    portrait("vampire", C["steel"], C["steel_highlight"], C["void"], C["deep_shadow"], C["dark_wood"], C["fresh_blood"], False)

    for index in range(3):
        crowd = new(32, 64)
        rect(crowd, 10, 8, 21, 20, C["void"])
        rect(crowd, 6, 20, 25, 50, C["void"])
        rect(crowd, 10, 50, 14, 63, C["void"])
        rect(crowd, 18, 50, 22, 63, C["void"])
        rect(crowd, 12 + index, 14, 14 + index, 15, C["steel"])
        save(crowd, f"characters/crowd/crowd_{index:02d}.png", with_normal=False)

    for index in range(4):
        repair = new(32, 32)
        rect(repair, 0, 0, 31, 31, C["wood_shadow"])
        rect(repair, 2, 2, 29, 29, C["night_sky"])
        for board in range(index + 1):
            y = 4 + board * 7
            rect(repair, 0, y, 31, y + 4, C["wood_base"])
            line(repair, [(0, y), (31, y)], C["wood_light"])
        if index < 3:
            rect(repair, 4, 26, 4 + index * 8, 28, C["olive"])
        outline(repair)
        save(repair, f"environment/openings/repair_overlay_{index:02d}.png")
    review.append(("repair", Image.open(ASSETS / "environment/openings/repair_overlay_02.png")))

    def dresser(img):
        rect(img, 2, 6, 29, 31, C["wood_base"])
        rect(img, 3, 7, 28, 29, C["wood_shadow"])
        for y in (10, 18, 26):
            rect(img, 5, y, 26, y + 6, C["wood_base"])
            rect(img, 13, y + 2, 18, y + 3, C["steel"])

    def curtains(img):
        for x in (4, 14, 24):
            rect(img, x, 0, x + 6, 47, C["dried_blood"])
            line(img, [(x + 1, 2), (x + 1, 45)], C["blood_shadow"])
            line(img, [(x + 5, 2), (x + 5, 45)], C["blood_highlight"])
        rect(img, 0, 0, 31, 3, C["wood_base"])

    def chair(img):
        rect(img, 6, 4, 9, 20, C["wood_shadow"])
        rect(img, 6, 16, 21, 20, C["wood_base"])
        rect(img, 6, 20, 9, 31, C["wood_shadow"])
        rect(img, 18, 20, 21, 31, C["wood_shadow"])
        line(img, [(9, 4), (18, 4)], C["wood_light"], width=2)

    def cabinet(img):
        rect(img, 2, 4, 21, 28, C["steel"])
        rect(img, 3, 5, 20, 27, C["steel_highlight"])
        line(img, [(12, 5), (12, 27)], C["iron"])
        rect(img, 5, 8, 10, 12, C["night_sky"])
        rect(img, 14, 8, 19, 12, C["night_sky"])
        rect(img, 11, 18, 12, 20, C["iron"])

    for name, width, height, painter in (
        ("dresser", 32, 32, dresser),
        ("curtains", 32, 48, curtains),
        ("chair", 24, 32, chair),
        ("medicine_cabinet", 24, 32, cabinet),
    ):
        image = new(width, height)
        painter(image)
        outline(image)
        save(image, f"environment/house/{name}.png")
        review.append((name, image))

    library = new(96, 64)
    rect(library, 2, 18, 93, 63, C["iron"])
    rect(library, 4, 20, 91, 61, C["steel"])
    for x in (8, 30, 64, 86):
        rect(library, x, 12, x + 5, 63, C["steel_highlight"])
        line(library, [(x, 12), (x, 63)], C["moon_highlight"])
    rect(library, 24, 14, 72, 22, C["dark_base"])
    rect(library, 36, 30, 60, 60, C["wood_shadow"])
    line(library, [(48, 30), (48, 60)], C["void"])
    poly(library, [(2, 18), (48, 4), (93, 18)], C["dark_base"])
    rect(library, 0, 60, 95, 63, C["iron_shadow"])
    outline(library)
    save(library, "environment/library/library_facade.png")
    review.append(("library facade", library))

    ramps = new(320, 160)
    groups = [
        (C["void"], C["steel_highlight"]),
        (C["night_sky"], C["moon_highlight"]),
        (C["dark_wood"], C["skin_shadow"]),
        (C["fire_core"], C["fire_highlight"]),
        (C["dried_blood"], C["blood_highlight"]),
        (C["olive"], C["foliage_light"]),
        (C["iron_shadow"], C["steel_highlight"]),
        (C["skin_base"], C["skin_light"]),
    ]
    for row, ramp in enumerate(groups):
        for column in range(4):
            t = column / 3
            base = ramp[0]
            top = ramp[1]
            color = tuple(int(base[i] + (top[i] - base[i]) * t) for i in range(3)) + (255,)
            rect(ramps, column * 40 + 2, row * 20 + 2, column * 40 + 38, row * 20 + 18, color)
    save(ramps, "palette/ramps.png", with_normal=False)

    return review
