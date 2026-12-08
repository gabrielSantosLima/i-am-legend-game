"""Character sprites: player, vampire, Ruth and the dog, with animations."""

from __future__ import annotations

import math
import random

from .draw import (
    C,
    contact_sheet,
    ellipse,
    limb,
    line,
    new,
    outline,
    poly,
    rect,
    save,
    sheet,
)

CANVAS = 64
GROUND = 62

SPECS = {
    "player": {
        "skin": C["skin_base"],
        "skin_light": C["skin_light"],
        "hair": C["dark_wood"],
        "hair_light": C["wood_shadow"],
        "top": C["brick"],
        "top_light": C["wood_light"],
        "top_dark": C["wood_shadow"],
        "pants": C["iron"],
        "pants_dark": C["iron_shadow"],
        "boots": C["dark_wood"],
        "eye": C["void"],
        "beard": C["wood_shadow"],
        "accent": C["steel"],
        "dress": None,
    },
    "vampire": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["void"],
        "hair_light": C["deep_shadow"],
        "top": C["dark_wood"],
        "top_light": C["wood_shadow"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": None,
        "coat": True,
        "claws": True,
        "rim": C["steel"],
    },
    "vampire_female": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["blood_shadow"],
        "hair_light": C["fresh_blood"],
        "top": C["wood_shadow"],
        "top_light": C["wood_base"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": C["deep_shadow"],
        "claws": True,
        "rim": C["steel"],
    },
    "vampire_feral": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["void"],
        "hair_light": C["deep_shadow"],
        "top": C["dark_wood"],
        "top_light": C["wood_shadow"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": None,
        "claws": True,
        "rim": C["steel"],
    },
    "infected": {
        "skin": C["leather"],
        "skin_light": C["skin_shadow"],
        "hair": C["dark_wood"],
        "hair_light": C["wood_shadow"],
        "top": C["foliage"],
        "top_light": C["olive"],
        "top_dark": C["olive"],
        "pants": C["wood_shadow"],
        "pants_dark": C["dark_wood"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel"],
        "dress": None,
    },
    "ruth": {
        "skin": C["skin_light"],
        "skin_light": C["skin_light"],
        "hair": C["blood_shadow"],
        "hair_light": C["fresh_blood"],
        "top": C["wood_shadow"],
        "top_light": C["leather"],
        "top_dark": C["dark_wood"],
        "pants": C["steel"],
        "pants_dark": C["iron"],
        "boots": C["dark_wood"],
        "eye": C["void"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": C["steel"],
    },
}

ANIMATIONS = {
    "player": {
        "idle": 4,
        "walk": 8,
        "run": 8,
        "jump": 2,
        "fall": 2,
        "interact": 4,
        "repair": 6,
        "attack": 6,
        "hurt": 2,
        "death": 6,
    },
    "vampire": {"idle": 4, "walk": 8, "attack": 6, "stagger": 2, "burn": 6},
    "vampire_female": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["blood_shadow"],
        "hair_light": C["fresh_blood"],
        "top": C["wood_shadow"],
        "top_light": C["wood_base"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": C["deep_shadow"],
        "claws": True,
        "rim": C["steel"],
    },
    "vampire_feral": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["void"],
        "hair_light": C["deep_shadow"],
        "top": C["dark_wood"],
        "top_light": C["wood_shadow"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": None,
        "claws": True,
        "rim": C["steel"],
    },
    "infected": {
        "skin": C["leather"],
        "skin_light": C["skin_shadow"],
        "hair": C["dark_wood"],
        "hair_light": C["wood_shadow"],
        "top": C["foliage"],
        "top_light": C["olive"],
        "top_dark": C["olive"],
        "pants": C["wood_shadow"],
        "pants_dark": C["dark_wood"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel"],
        "dress": None,
    },
    "ruth": {"idle": 4, "walk": 8, "push": 4, "hurt": 2, "talk": 4},
    "vampire_female": {"idle": 4, "walk": 8, "attack": 6, "burn": 6},
    "vampire_feral": {
        "skin": C["steel"],
        "skin_light": C["steel_highlight"],
        "hair": C["void"],
        "hair_light": C["deep_shadow"],
        "top": C["dark_wood"],
        "top_light": C["wood_shadow"],
        "top_dark": C["void"],
        "pants": C["deep_shadow"],
        "pants_dark": C["void"],
        "boots": C["void"],
        "eye": C["fresh_blood"],
        "beard": None,
        "accent": C["steel_highlight"],
        "dress": None,
        "claws": True,
        "rim": C["steel"],
    },
    "infected": {"idle": 4, "walk": 8, "attack": 6, "death": 6},
    "vampire_feral": {"idle": 4, "walk": 8, "attack": 6, "burn": 6},
}

FOLDERS = {
    "player": "player",
    "vampire": "vampire",
    "vampire_female": "vampire_female",
    "infected": "infected",
    "vampire_feral": "vampire_feral",
    "ruth": "ruth",
}


def _base_pose() -> dict:
    return {
        "bob": 0,
        "lean": 0,
        "head_fwd": 0,
        "hip": [32, 43],
        "shoulder": [32, 24],
        "head": [32, 14],
        "front_knee": [35, 53],
        "front_foot": [36, GROUND],
        "back_knee": [29, 53],
        "back_foot": [28, GROUND],
        "front_elbow": [37, 32],
        "front_hand": [39, 39],
        "back_elbow": [27, 32],
        "back_hand": [25, 39],
        "weapon": None,
        "fallen": 0,
        "arms_forward": False,
    }


def human_pose(spec_name: str, kind: str, index: int, total: int) -> dict:
    pose = _base_pose()
    phase = index / max(total, 1)
    swing = math.sin(phase * math.tau)
    if spec_name in ("vampire", "vampire_feral"):
        pose["shoulder"][1] = 26
        pose["head"] = [35, 16]
        pose["bob"] = 1
    if spec_name == "vampire_feral":
        pose["shoulder"][1] = 29
        pose["head"] = [38, 19]
        pose["front_hand"] = [41, 43]
        pose["back_hand"] = [23, 43]
    if kind == "idle":
        pose["bob"] = [0, 0, 1, 0][index % 4]
        pose["front_hand"][1] += [0, 1, 0, 1][index % 4]
        pose["back_hand"][1] += [1, 0, 1, 0][index % 4]
    elif kind == "walk":
        stride = 6 if spec_name != "vampire" else 4
        pose["front_foot"][0] = 32 + stride * swing
        pose["back_foot"][0] = 32 - stride * swing
        pose["front_knee"][0] = 32 + stride * 0.5 * swing
        pose["back_knee"][0] = 32 - stride * 0.5 * swing
        pose["front_elbow"] = [37 - 3 * swing, 31]
        pose["front_hand"] = [39 - 5 * swing, 38]
        pose["back_elbow"] = [27 + 3 * swing, 31]
        pose["back_hand"] = [25 + 5 * swing, 38]
        pose["bob"] = [0, 1, 0, 0][index % 4]
        pose["lean"] = 1
        if spec_name == "vampire":
            pose["front_hand"] = [38 - 3 * swing, 40]
            pose["back_hand"] = [26 + 3 * swing, 40]
    elif kind == "run":
        pose["front_foot"] = [32 + 9 * swing, GROUND]
        pose["back_foot"] = [32 - 9 * swing, GROUND]
        pose["front_knee"] = [32 + 5 * swing, 51]
        pose["back_knee"] = [32 - 5 * swing, 51]
        pose["front_elbow"] = [40, 30]
        pose["front_hand"] = [43, 34]
        pose["back_elbow"] = [25, 30]
        pose["back_hand"] = [23, 35]
        pose["lean"] = 3
        pose["bob"] = [0, 1, 0, 1][index % 4]
    elif kind == "jump":
        pose["hip"][1] = 40
        pose["shoulder"][1] = 22
        pose["head"][1] = 12
        pose["front_knee"] = [38, 45]
        pose["front_foot"] = [42, 51]
        pose["back_knee"] = [26, 47]
        pose["back_foot"] = [24, 54]
        pose["front_hand"] = [40, 26]
        pose["back_hand"] = [24, 27]
        pose["bob"] = -1
    elif kind == "fall":
        pose["hip"][1] = 42
        pose["front_knee"] = [38, 53]
        pose["front_foot"] = [39, 60]
        pose["back_knee"] = [27, 52]
        pose["back_foot"] = [25, 59]
        pose["front_hand"] = [42, 33]
        pose["back_hand"] = [22, 33]
    elif kind == "interact":
        pose["lean"] = 1
        pose["front_elbow"] = [40, 29]
        pose["front_hand"] = [46, 31]
        pose["back_hand"] = [27, 38]
    elif kind == "repair":
        pose["lean"] = 1
        pose["front_elbow"] = [40, 28]
        pose["front_hand"] = [43, 27 + int(3 * math.sin(phase * math.tau))]
        pose["weapon"] = "hammer"
    elif kind == "attack":
        pose["lean"] = 2
        pose["front_elbow"] = [40, 28]
        pose["front_hand"] = [46, 30]
        pose["back_elbow"] = [25, 31]
        pose["back_hand"] = [22, 34]
        if spec_name in ("vampire", "vampire_female", "vampire_feral"):
            pose["weapon"] = None
            pose["front_elbow"] = [42, 30]
            pose["front_hand"] = [49, 32]
            pose["back_elbow"] = [27, 29]
            pose["back_hand"] = [35, 36]
        else:
            pose["weapon"] = "stake"
        pose["bob"] = -1 if index in (2, 3) else 0
    elif kind == "stagger":
        pose["lean"] = -5
        pose["head_fwd"] = -2
        pose["front_hand"] = [38, 24]
        pose["back_hand"] = [26, 24]
        pose["bob"] = 1
    elif kind == "hurt":
        pose["lean"] = -4
        pose["head_fwd"] = -2
        pose["front_hand"] = [39, 25]
        pose["back_hand"] = [25, 25]
        pose["bob"] = 1
    elif kind == "push":
        pose["lean"] = 2
        pose["front_elbow"] = [41, 29]
        pose["front_hand"] = [48, 31]
        pose["back_elbow"] = [29, 30]
        pose["back_hand"] = [45, 35]
    elif kind == "talk":
        pose["lean"] = 1
        pose["front_elbow"] = [39, 30]
        pose["front_hand"] = [42, 28 + [0, -1, 0, -1][index % 4]]
    elif kind == "death":
        progress = index / max(total - 1, 1)
        if progress >= 0.6:
            pose["fallen"] = 1
        else:
            pose["hip"][1] = 43 + int(10 * progress)
            pose["shoulder"][1] = 24 + int(9 * progress)
            pose["head"][1] = 14 + int(9 * progress)
            pose["lean"] = -3
            pose["front_knee"] = [36, 55]
            pose["back_knee"] = [28, 55]
            pose["front_hand"] = [38, 42]
            pose["back_hand"] = [26, 42]
    return pose


def draw_human(img, spec, pose, index: int, total: int) -> None:
    hip = pose["hip"]
    shoulder = pose["shoulder"]
    head = [pose["head"][0] + pose["head_fwd"], pose["head"][1]]
    top = spec["top"]
    top_dark = spec["top_dark"]
    top_light = spec["top_light"]
    pants = spec["pants"]
    pants_dark = spec["pants_dark"]

    if pose["fallen"]:
        rect(img, 20, 52, 48, 60, top)
        rect(img, 20, 58, 48, 60, top_dark)
        rect(img, 14, 54, 21, 60, pants_dark)
        rect(img, 45, 50, 51, 60, pants)
        ellipse(img, 50, 46, 61, 57, spec["skin"])
        rect(img, 43, 48, 53, 52, spec["hair"])
        rect(img, 56, 52, 58, 53, spec["eye"])
        return

    back = (hip[0] - 3, hip[1])
    front = (hip[0] + 3, hip[1])
    limb(img, back, tuple(pose["back_knee"]), 5, pants_dark)
    limb(img, tuple(pose["back_knee"]), tuple(pose["back_foot"]), 4, pants_dark)
    rect(img, pose["back_foot"][0] - 3, pose["back_foot"][1] - 2, pose["back_foot"][0] + 3, pose["back_foot"][1] + 1, spec["boots"])

    back_shoulder = (shoulder[0] - 8, shoulder[1] + 1)
    limb(img, back_shoulder, tuple(pose["back_elbow"]), 4, top_dark)
    limb(img, tuple(pose["back_elbow"]), tuple(pose["back_hand"]), 3, spec["skin"])
    rect(img, pose["back_hand"][0] - 1, pose["back_hand"][1] - 1, pose["back_hand"][0] + 2, pose["back_hand"][1] + 2, spec["skin_light"])

    limb(img, (shoulder[0], shoulder[1]), (hip[0], hip[1]), 14, top)
    rect(img, hip[0] - 7, hip[1] - 2, hip[0] + 7, hip[1] + 1, spec["boots"])
    line(img, [(shoulder[0] + 4, shoulder[1] + 2), (hip[0] + 4, hip[1] - 3)], top_light, width=2)
    if spec["dress"] is not None:
        poly(
            img,
            [
                (hip[0] - 7, hip[1] - 2),
                (hip[0] + 7, hip[1] - 2),
                (hip[0] + 11, hip[1] + 13),
                (hip[0] - 11, hip[1] + 13),
            ],
            spec["dress"],
        )
        rect(img, hip[0] - 11, hip[1] + 11, hip[0] + 11, hip[1] + 13, spec["pants_dark"])

    limb(img, (hip[0] + 3, hip[1]), tuple(pose["front_knee"]), 5, pants)
    limb(img, tuple(pose["front_knee"]), tuple(pose["front_foot"]), 4, pants)
    rect(img, pose["front_foot"][0] - 3, pose["front_foot"][1] - 2, pose["front_foot"][0] + 3, pose["front_foot"][1] + 1, spec["boots"])

    front_shoulder = (shoulder[0] + 8, shoulder[1] + 1)
    limb(img, front_shoulder, tuple(pose["front_elbow"]), 4, top_light)
    limb(img, tuple(pose["front_elbow"]), tuple(pose["front_hand"]), 3, spec["skin"])
    rect(img, pose["front_hand"][0] - 2, pose["front_hand"][1] - 2, pose["front_hand"][0] + 2, pose["front_hand"][1] + 2, spec["skin_light"])
    rect(img, pose["front_hand"][0] - 2, pose["front_hand"][1] - 2, pose["front_hand"][0] + 3, pose["front_hand"][1] + 3, spec["skin"])

    rect(img, head[0] - 2, head[1] + 4, head[0] + 2, shoulder[1] + 1, spec["skin"])
    rect(img, head[0] - 2, head[1] + 4, head[0] - 1, shoulder[1], spec["skin_light"])
    if spec.get("coat"):
        poly(
            img,
            [
                (hip[0] - 7, hip[1] - 2),
                (hip[0] + 7, hip[1] - 2),
                (hip[0] + 9, hip[1] + 11),
                (hip[0] + 5, hip[1] + 8),
                (hip[0] + 2, hip[1] + 12),
                (hip[0] - 2, hip[1] + 8),
                (hip[0] - 5, hip[1] + 12),
                (hip[0] - 9, hip[1] + 10),
            ],
            top_dark,
        )
    rect(img, head[0] - 5, head[1] - 6, head[0] + 4, head[1] + 5, spec["skin"])
    rect(img, head[0] - 6, head[1] - 4, head[0] - 5, head[1] + 2, spec["skin_light"])
    rect(img, head[0] - 5, head[1] - 7, head[0] + 4, head[1] - 4, spec["hair"])
    rect(img, head[0] - 6, head[1] - 6, head[0] - 5, head[1] + 3, spec["hair"])
    rect(img, head[0] + 2, head[1] - 7, head[0] + 4, head[1] - 5, spec["hair_light"])
    rect(img, head[0] + 2, head[1] - 1, head[0] + 3, head[1], spec["eye"])
    rect(img, head[0] + 4, head[1] + 1, head[0] + 5, head[1] + 1, spec["skin_light"])
    if spec["beard"]:
        rect(img, head[0] - 2, head[1] + 3, head[0] + 3, head[1] + 5, spec["beard"])
    if spec["eye"] == C["fresh_blood"]:
        rect(img, head[0] - 3, head[1] - 1, head[0] - 2, head[1], spec["eye"])
        rect(img, head[0] + 4, head[1] - 2, head[0] + 5, head[1] - 1, spec["hair"])
    if spec["dress"] is not None:
        rect(img, head[0] - 7, head[1] - 4, head[0] - 6, head[1] + 12, spec["hair"])
        rect(img, head[0] - 8, head[1] - 2, head[0] - 7, head[1] + 10, spec["hair_light"])

    weapon = pose["weapon"]
    hand = pose["front_hand"]
    if weapon is not None:
        rect(img, hand[0] - 2, hand[1] - 2, hand[0] + 2, hand[1] + 2, C["leather"])
    if spec.get("claws") and weapon is None:
        for offset in (-2, 0, 2):
            line(img, [(hand[0], hand[1] + offset), (hand[0] + 7, hand[1] + offset - 1)], spec["skin_light"], width=1)
        rect(img, hand[0] + 5, hand[1] - 3, hand[0] + 6, hand[1] - 2, spec["skin_light"])
        rect(img, hand[0] + 5, hand[1] + 2, hand[0] + 6, hand[1] + 3, spec["skin_light"])
    if weapon == "stake":
        line(img, [(hand[0] - 2, hand[1]), (hand[0] + 13, hand[1] - 1)], C["wood_light"], width=2)
        rect(img, hand[0] + 12, hand[1] - 2, hand[0] + 14, hand[1], C["steel"])
        rect(img, hand[0] - 3, hand[1] - 1, hand[0] + 1, hand[1] + 1, C["dark_wood"])
    elif weapon == "hammer":
        line(img, [(hand[0] - 1, hand[1] + 1), (hand[0] + 7, hand[1] - 7)], C["wood_light"], width=2)
        rect(img, hand[0] + 5, hand[1] - 12, hand[0] + 10, hand[1] - 8, C["steel"])
        rect(img, hand[0] + 5, hand[1] - 10, hand[0] + 10, hand[1] - 9, C["steel_highlight"])


def dog_pose(kind: str, index: int, total: int) -> dict:
    pose = {
        "body": [14, 38, 44, 50],
        "head": [44, 34],
        "tail": [(14, 40), (7, 35)],
        "legs": [[18, 50, 18, 57], [24, 50, 24, 57], [36, 50, 36, 57], [42, 50, 42, 57]],
        "mouth": 0,
        "bob": 0,
    }
    phase = index / max(total, 1)
    swing = math.sin(phase * math.tau)
    if kind == "idle":
        pose["tail"][1] = (7, 33 + (index % 2))
        pose["bob"] = 1 if index % 2 else 0
    elif kind == "walk":
        pose["legs"][0][2] = 18 + 2 * swing
        pose["legs"][1][2] = 24 - 2 * swing
        pose["legs"][3][2] = 42 - 2 * swing
        pose["bob"] = 1 if index % 2 else 0
    elif kind == "run":
        pose["body"][1] = 40
        pose["body"][3] = 50
        pose["legs"][0][2] = 16 + 4 * swing
        pose["legs"][1][2] = 26 - 4 * swing
        pose["legs"][3][2] = 44 - 4 * swing
        pose["tail"] = [(14, 40), (5, 34)]
        pose["bob"] = 1
    elif kind == "bite":
        pose["head"] = [46 + index, 32 + index]
        pose["mouth"] = 1
    elif kind == "bark":
        pose["head"] = [44, 32 - (index % 2)]
        pose["mouth"] = 1
    elif kind == "hurt":
        pose["body"][0] = 12
        pose["head"] = [42, 36]
        pose["bob"] = 1
    elif kind == "death":
        progress = index / max(total - 1, 1)
        if progress >= 0.5:
            pose["fallen"] = 1
        else:
            pose["body"][1] = 38 + int(8 * progress)
            pose["body"][3] = 50 + int(6 * progress)
            pose["head"] = [44, 36 + int(6 * progress)]
            pose["legs"] = [[18, 54, 16, 58], [24, 54, 22, 58], [36, 54, 34, 58], [42, 54, 40, 58]]
            pose["tail"] = [(12, 44), (6, 50)]
    return pose


def draw_dog(img, pose, spec) -> None:
    if pose.get("fallen"):
        fur = spec["top"]
        rect(img, 14, 54, 48, 62, fur)
        rect(img, 14, 60, 48, 62, C["dark_wood"])
        rect(img, 44, 56, 60, 62, fur)
        poly(img, [(46, 57), (49, 54), (52, 57)], C["dark_wood"])
        rect(img, 54, 58, 60, 61, fur)
        rect(img, 56, 59, 58, 60, C["steel_highlight"])
        rect(img, 57, 59, 58, 60, spec["eye"])
        rect(img, 60, 59, 62, 61, C["void"])
        rect(img, 50, 61, 55, 62, C["dried_blood"])
        line(img, [(14, 56), (4, 60)], fur, width=2)
        for x in (20, 28, 36):
            line(img, [(x, 54), (x - 3, 49)], C["dark_wood"], width=2)
            rect(img, x - 4, 48, x - 2, 49, C["void"])
        return
    fur = spec["top"]
    fur_light = spec["top_light"]
    fur_dark = spec["top_dark"]
    x0, y0, x1, y1 = pose["body"]
    rect(img, x0, y0 + pose["bob"], x1, y1 + pose["bob"], fur)
    rect(img, x0 + 2, y1 - 3 + pose["bob"], x1 - 2, y1 + pose["bob"], fur_light)
    rect(img, x0, y1 - 1 + pose["bob"], x1, y1 + pose["bob"], fur_dark)
    for leg in pose["legs"]:
        limb(img, (leg[0], leg[1]), (leg[2], leg[3]), 3, fur_dark)
        rect(img, leg[2] - 1, leg[3] - 1, leg[2] + 1, leg[3] + 1, C["void"])
    line(img, pose["tail"], fur, width=2)
    hx, hy = pose["head"]
    hy += pose["bob"]
    rect(img, hx - 7, hy - 4, hx - 4, hy + 3, fur)
    rect(img, hx - 5, hy - 6, hx + 6, hy + 5, fur)
    poly(img, [(hx - 4, hy - 5), (hx - 2, hy - 10), (hx + 1, hy - 5)], fur_dark)
    poly(img, [(hx + 1, hy - 5), (hx + 4, hy - 9), (hx + 5, hy - 4)], fur_dark)
    rect(img, hx - 5, hy - 7, hx + 1, hy - 5, fur_dark)
    rect(img, hx + 3, hy - 7, hx + 6, hy - 6, fur_light)
    rect(img, hx + 6, hy - 2, hx + 11, hy + 2, fur_light)
    rect(img, hx + 10, hy - 1, hx + 12, hy, C["void"])
    rect(img, hx + 2, hy - 2, hx + 4, hy - 1, C["steel_highlight"])
    rect(img, hx + 3, hy - 2, hx + 4, hy - 1, spec["eye"])
    rect(img, hx - 1, hy - 4, hx + 1, hy - 3, fur_dark)
    if pose["mouth"]:
        rect(img, hx + 6, hy + 1, hx + 10, hy + 4, C["dried_blood"])
        rect(img, hx + 7, hy + 2, hx + 8, hy + 3, C["fresh_blood"])
    else:
        rect(img, hx + 6, hy + 2, hx + 10, hy + 3, fur_dark)


def generate() -> list[tuple[str, object]]:
    review: list[tuple[str, object]] = []
    dog_spec = {
        "top": C["wood_shadow"],
        "top_light": C["leather"],
        "top_dark": C["dark_wood"],
        "eye": C["fresh_blood"],
    }
    for name, anims in ANIMATIONS.items():
        spec = SPECS[name]
        folder = FOLDERS[name]
        for kind, total in anims.items():
            frames = []
            for index in range(total):
                image = new(CANVAS, CANVAS)
                if index == 0 and kind not in ("death", "burn"):
                    pass
                pose = human_pose(name, kind, index, total)
                draw_human(image, spec, pose, index, total)
                if kind == "burn":
                    progress = index / max(total - 1, 1)
                    rng = random.Random(index * 97 + 13)
                    px = image.load()
                    for y in range(CANVAS):
                        for x in range(CANVAS):
                            r, g, b, a = px[x, y]
                            if a and rng.random() < 0.25 + progress * 0.7:
                                px[x, y] = (0, 0, 0, 0)
                    for _ in range(3 + index):
                        ex = rng.randint(20, 50)
                        ey = rng.randint(20, 55)
                        rect(image, ex, ey, ex + 1, ey + 1, C["fire_light"] if index % 2 else C["fire_core"])
                outline(image, spec.get("rim") or C["void"])
                frames.append(image)
                save(image, f"characters/{folder}/{folder}_{kind}_{index:02d}.png")
            sheet_image = sheet(frames)
            save(sheet_image, f"characters/{folder}/{folder}_{kind}_sheet.png")
            if kind in ("idle", "walk", "attack", "hurt", "death"):
                review.append((f"{name} {kind}", frames[-1] if kind == "death" else frames[min(2, len(frames) - 1)]))

    dog_anims = {"idle": 4, "walk": 8, "run": 8, "bite": 4, "bark": 4, "hurt": 2, "death": 6}
    for kind, total in dog_anims.items():
        frames = []
        for index in range(total):
            image = new(CANVAS, CANVAS)
            draw_dog(image, dog_pose(kind, index, total), dog_spec)
            outline(image)
            frames.append(image)
            save(image, f"characters/dog/dog_{kind}_{index:02d}.png")
        save(sheet(frames), f"characters/dog/dog_{kind}_sheet.png")
        if kind in ("idle", "walk", "bite", "bark", "death"):
            review.append((f"dog {kind}", frames[-1] if kind == "death" else frames[min(2, len(frames) - 1)]))

    shadow = new(30, 10)
    ellipse(shadow, 0, 2, 29, 9, (7, 8, 12, 150))
    save(shadow, "characters/shadow_blob.png", with_normal=False)
    return review
