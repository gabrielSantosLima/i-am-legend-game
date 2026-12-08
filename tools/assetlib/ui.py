"""HUD, menus, panels, icons and interaction UI."""

from __future__ import annotations

from .draw import C, border, dither, ellipse, line, new, outline, poly, rect, save

GLYPHS = {
    "A": ["01110", "10001", "11111", "10001", "10001"],
    "D": ["11110", "10001", "10001", "10001", "11110"],
    "E": ["11111", "10000", "11110", "10000", "11111"],
    "F": ["11111", "10000", "11110", "10000", "10000"],
    "I": ["11111", "00100", "00100", "00100", "11111"],
    "S": ["01111", "10000", "01110", "00001", "11110"],
    "C": ["01111", "10000", "10000", "10000", "01111"],
    "1": ["00100", "01100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00010", "00100", "11111"],
    "3": ["11110", "00001", "01110", "00001", "11110"],
    " ": ["00000", "00000", "00000", "00000", "00000"],
}


def _text(img, text: str, x: int, y: int, color) -> None:
    cursor = x
    for char in text:
        glyph = GLYPHS.get(char, GLYPHS[" "])
        for row, bits in enumerate(glyph):
            for column, bit in enumerate(bits):
                if bit == "1":
                    img.putpixel((cursor + column, y + row), color)
        cursor += 6


def _panel(name: str, fill, border_color, inner=None) -> None:
    image = new(24, 24)
    rect(image, 0, 0, 23, 23, fill)
    border(image, 0, 0, 23, 23, border_color, 1)
    if inner:
        border(image, 2, 2, 21, 21, inner, 1)
    save(image, f"ui/panels/{name}.png", with_normal=False)


def _button(name: str, fill, border_color, highlight) -> None:
    image = new(64, 24)
    rect(image, 1, 1, 62, 22, fill)
    border(image, 1, 1, 62, 22, border_color, 1)
    line(image, [(3, 3), (60, 3)], highlight, width=1)
    line(image, [(3, 21), (60, 21)], C["void"], width=1)
    if name == "button_pressed":
        line(image, [(3, 3), (60, 3)], C["void"], width=2)
        line(image, [(3, 4), (60, 4)], C["iron_shadow"], width=1)
    save(image, f"ui/panels/{name}.png", with_normal=False)


def generate_panels() -> None:
    _panel("panel", C["dark_base"], C["steel"], C["iron"])
    _panel("panel_dark", C["void"], C["iron"], C["deep_shadow"])
    _panel("slot", C["dark_base"], C["steel"], C["deep_shadow"])
    _button("button", C["iron"], C["steel"], C["steel_highlight"])
    _button("button_hover", C["steel"], C["steel_highlight"], C["moon_highlight"])
    _button("button_pressed", C["iron_shadow"], C["steel"], C["iron"])

    banner = new(192, 24)
    rect(banner, 0, 0, 191, 23, C["deep_shadow"])
    border(banner, 0, 0, 191, 23, C["iron"], 1)
    line(banner, [(2, 2), (189, 2)], C["dark_base"])
    save(banner, "ui/panels/objective_banner.png", with_normal=False)

    prompt = new(48, 16)
    rect(prompt, 0, 0, 47, 15, C["deep_shadow"])
    border(prompt, 0, 0, 47, 15, C["steel"], 1)
    save(prompt, "ui/panels/prompt.png", with_normal=False)

    slot = new(200, 32)
    rect(slot, 0, 0, 199, 31, C["deep_shadow"])
    border(slot, 0, 0, 199, 31, C["iron"], 1)
    rect(slot, 4, 4, 28, 28, C["dark_base"])
    save(slot, "ui/panels/save_slot.png", with_normal=False)

    letter = new(320, 240)
    rect(letter, 0, 0, 319, 239, C["steel_highlight"])
    border(letter, 0, 0, 319, 239, C["leather"], 2)
    for y in range(32, 228, 14):
        line(letter, [(24, y), (296, y)], C["steel"], width=1)
    rect(letter, 24, 16, 120, 19, C["iron"])
    save(letter, "ui/panels/letter.png", with_normal=False)


def generate_keycaps() -> None:
    keycaps = {"A": C["steel"], "D": C["steel"], "E": C["steel"], "F": C["steel"],
               "I": C["steel"], "1": C["steel"], "2": C["steel"], "3": C["steel"]}
    for label, color in keycaps.items():
        image = new(16, 16)
        rect(image, 0, 0, 15, 15, C["deep_shadow"])
        rect(image, 1, 1, 14, 14, color)
        line(image, [(1, 1), (14, 1)], C["steel_highlight"])
        line(image, [(1, 14), (14, 14)], C["iron_shadow"])
        _text(image, label, 5, 6, C["void"])
        save(image, f"ui/keycaps/key_{label}.png", with_normal=False)

    for label in ("ESC", "LMB"):
        image = new(24, 16)
        rect(image, 0, 0, 23, 15, C["deep_shadow"])
        rect(image, 1, 1, 22, 14, C["steel"])
        line(image, [(1, 1), (22, 1)], C["steel_highlight"])
        if label == "LMB":
            rect(image, 4, 2, 19, 13, C["steel_highlight"])
            rect(image, 5, 3, 18, 12, C["iron"])
            line(image, [(11, 3), (11, 8)], C["void"])
            rect(image, 6, 4, 10, 7, C["steel"])
            rect(image, 12, 4, 17, 6, C["steel"])
        else:
            _text(image, "ESC", 4, 6, C["void"])
        save(image, f"ui/keycaps/key_{label.lower()}.png", with_normal=False)


def generate_icons() -> None:
    def clock(img):
        ellipse(img, 1, 1, 14, 14, C["steel"])
        ellipse(img, 2, 2, 13, 13, C["steel_highlight"])
        line(img, [(8, 8), (8, 4)], C["void"])
        line(img, [(8, 8), (11, 8)], C["void"])

    def sun(img):
        ellipse(img, 4, 4, 11, 11, C["fire_light"])
        ellipse(img, 5, 5, 10, 10, C["fire_highlight"])
        for x, y in ((7, 0), (7, 14), (0, 7), (14, 7), (2, 2), (12, 2), (2, 12), (12, 12)):
            rect(img, x, y, x + 1, y + 1, C["fire_light"])

    def moon(img):
        ellipse(img, 2, 2, 12, 13, C["steel_highlight"])
        ellipse(img, 6, 1, 15, 10, (0, 0, 0, 0))

    def heart(img):
        poly(img, [(2, 5), (5, 2), (8, 5), (11, 2), (14, 5), (14, 9), (8, 14), (2, 9)], C["fresh_blood"])
        line(img, [(4, 4), (6, 4)], C["blood_highlight"])

    def wood(img):
        rect(img, 1, 3, 14, 7, C["wood_base"])
        rect(img, 1, 9, 14, 13, C["wood_base"])
        line(img, [(1, 3), (14, 3)], C["wood_light"])
        line(img, [(1, 9), (14, 9)], C["wood_light"])

    def stone(img):
        ellipse(img, 1, 4, 14, 14, C["iron"])
        ellipse(img, 3, 6, 10, 12, C["steel"])
        line(img, [(4, 9), (8, 7), (11, 9)], C["steel_highlight"])
        rect(img, 2, 12, 13, 13, C["iron_shadow"])

    def iron(img):
        poly(img, [(1, 11), (3, 5), (10, 3), (14, 6), (13, 12), (7, 13)], C["steel"])
        line(img, [(3, 7), (10, 5)], C["steel_highlight"])
        line(img, [(4, 10), (11, 9)], C["iron"])
        rect(img, 5, 6, 6, 7, C["iron_shadow"])
        rect(img, 10, 8, 11, 9, C["iron_shadow"])

    def fuel(img):
        rect(img, 3, 4, 12, 14, C["blood_shadow"])
        rect(img, 4, 5, 11, 13, C["dried_blood"])
        rect(img, 4, 5, 11, 6, C["blood_highlight"])
        rect(img, 4, 1, 8, 4, C["steel"])
        line(img, [(5, 9), (10, 9)], C["steel_highlight"])
        rect(img, 7, 10, 9, 12, C["fire_highlight"])

    def stake(img):
        line(img, [(3, 13), (12, 2)], C["wood_light"], width=3)
        rect(img, 11, 1, 13, 3, C["steel"])

    def cross(img):
        rect(img, 6, 1, 9, 14, C["wood_light"])
        rect(img, 2, 5, 13, 8, C["wood_light"])
        rect(img, 6, 5, 9, 8, C["steel_highlight"])

    def garlic(img):
        ellipse(img, 3, 5, 13, 14, C["steel_highlight"])
        rect(img, 4, 7, 12, 13, C["steel_highlight"])
        line(img, [(4, 9), (4, 13)], C["steel"])
        line(img, [(8, 8), (8, 13)], C["steel"])
        line(img, [(12, 9), (12, 13)], C["steel"])
        line(img, [(5, 7), (4, 4)], C["foliage"])
        line(img, [(8, 6), (8, 1)], C["foliage_light"])
        line(img, [(11, 7), (13, 4)], C["foliage"])

    def vampiris(img):
        ellipse(img, 1, 1, 14, 14, C["fire_core"])
        ellipse(img, 3, 3, 12, 12, C["fire_highlight"])
        for x in (2, 5, 8, 11, 14):
            rect(img, x, 2, x, 13, C["steel_highlight"])
        rect(img, 2, 7, 13, 8, C["steel_highlight"])
        rect(img, 6, 4, 9, 11, C["void"])
        rect(img, 6, 9, 6, 12, C["steel_highlight"])
        rect(img, 9, 9, 9, 12, C["steel_highlight"])

    painters = {
        "clock": clock, "day": sun, "night": moon, "health": heart,
        "wood": wood, "stone": stone, "iron": iron, "fuel": fuel,
        "stake": stake, "cross": cross, "garlic": garlic, "vampiris": vampiris,
    }
    for name, painter in painters.items():
        image = new(16, 16)
        painter(image)
        outline(image, C["void"])
        save(image, f"ui/icons/icon_{name}.png", with_normal=False)

    for name in ("cross", "garlic", "vampiris"):
        image = new(24, 24)
        source = new(16, 16)
        painters[name](source)
        image.paste(source, (4, 4), source)
        outline(image, C["void"])
        save(image, f"ui/icons/ability_{name}.png", with_normal=False)
        cooldown = new(24, 24)
        ellipse(cooldown, 1, 1, 22, 22, (7, 8, 12, 170))
        save(cooldown, f"ui/icons/cooldown_{name}.png", with_normal=False)


def generate_bars() -> None:
    frame = new(64, 10)
    rect(frame, 0, 0, 63, 9, C["deep_shadow"])
    border(frame, 0, 0, 63, 9, C["iron"], 1)
    save(frame, "ui/hud/health_frame.png", with_normal=False)
    fill = new(60, 6)
    rect(fill, 0, 0, 59, 5, C["fresh_blood"])
    line(fill, [(0, 0), (59, 0)], C["blood_highlight"])
    save(fill, "ui/hud/health_fill.png", with_normal=False)
    low = new(60, 6)
    rect(low, 0, 0, 59, 5, C["dried_blood"])
    save(low, "ui/hud/health_fill_low.png", with_normal=False)

    clock = new(64, 32)
    rect(clock, 0, 0, 63, 31, C["deep_shadow"])
    border(clock, 0, 0, 63, 31, C["steel"], 1)
    rect(clock, 4, 4, 59, 27, C["dark_base"])
    save(clock, "ui/hud/clock_frame.png", with_normal=False)
    clock_night = new(64, 32)
    clock_night.paste(clock, (0, 0), clock)
    rect(clock_night, 4, 4, 59, 27, C["night_sky"])
    save(clock_night, "ui/hud/clock_frame_night.png", with_normal=False)

    research = new(48, 8)
    rect(research, 0, 0, 47, 7, C["deep_shadow"])
    border(research, 0, 0, 47, 7, C["iron"], 1)
    save(research, "ui/hud/research_bar.png", with_normal=False)


def generate_misc() -> None:
    arrow = new(16, 16)
    poly(arrow, [(3, 2), (12, 8), (7, 8), (7, 14), (3, 14)], C["steel_highlight"])
    outline(arrow, C["void"])
    save(arrow, "ui/cursor/arrow.png", with_normal=False)

    stake_cursor = new(16, 16)
    line(stake_cursor, [(3, 13), (12, 3)], C["wood_light"], width=3)
    rect(stake_cursor, 11, 1, 13, 3, C["steel"])
    outline(stake_cursor, C["void"])
    save(stake_cursor, "ui/cursor/stake.png", with_normal=False)

    node = new(24, 24)
    ellipse(node, 2, 2, 21, 21, C["dark_base"])
    ellipse(node, 4, 4, 19, 19, C["iron"])
    ellipse(node, 7, 7, 16, 16, C["steel"])
    save(node, "ui/research/node.png", with_normal=False)

    link = new(24, 8)
    rect(link, 0, 3, 23, 4, C["iron"])
    save(link, "ui/research/link.png", with_normal=False)

    background = new(640, 360)
    for y in range(360):
        color = C["void"] if y < 100 else (C["deep_shadow"] if y < 200 else C["shadow"])
        rect(background, 0, y, 639, y, color)
    for y in range(100, 200, 2):
        dither(background, 0, y, 639, y, C["night_sky"], 7, offset=y)
    ellipse(background, 468, 30, 536, 98, C["steel_highlight"])
    ellipse(background, 482, 44, 522, 84, C["moon_highlight"])
    ellipse(background, 498, 56, 510, 68, C["steel"])
    ellipse(background, 514, 74, 520, 80, C["steel"])
    for x, width, height in ((0, 70, 120), (60, 80, 90), (130, 60, 140), (180, 90, 110)):
        rect(background, x, 300 - height, x + width, 360, C["void"])
    poly(background, [(0, 360), (0, 250), (90, 210), (150, 250), (220, 220), (300, 260), (380, 230), (470, 270), (560, 240), (640, 270), (640, 360)], C["dark_base"])
    for x in (100, 170, 250, 330, 420, 500, 570):
        rect(background, x, 268, x + 14, 284, C["deep_shadow"])
        rect(background, x + 3, 271, x + 11, 279, C["fire_light"] if x % 3 else C["fire_core"])
        line(background, [(x + 7, 271), (x + 7, 279)], C["dark_wood"])
    for x in range(0, 640, 16):
        rect(background, x, 330, x + 2, 360, C["void"])
    rect(background, 0, 328, 639, 331, C["void"])
    save(background, "ui/menu/background.png", with_normal=False)
