"""Elara & Melissa: layered, animated pixel-art characters.

Layers share one 8x5 frame grid so hairstyles, hats and staffs can be combined
freely without breaking animation.  Palette keys are remapped at runtime:
  #ff00ff hair, #00ff00 outfit, #00ffff staff, #ff8800 accent.
"""
from __future__ import annotations

import json
import math
import os

from PIL import Image

from art_common import (ASSETS, Canvas, hexc, mix, save_sheet, shade,
                        write_json)

FW, FH = 24, 32
COLS = 8
OUTLINE = hexc("#241a2e")

SKIN = hexc("#f4cba3")
SKIN_D = hexc("#dda27c")
SKIN_L = hexc("#ffe0bd")
BLUSH = hexc("#e8968f")
EYE = hexc("#2a2140")
WHITE = hexc("#fff8f0")
MOUTH = hexc("#a9525c")

OUTFIT = hexc("#00ff00")
OUTFIT_D = hexc("#00b400")
OUTFIT_L = hexc("#b6ffb6")
HAIR = hexc("#ff00ff")
HAIR_D = hexc("#c000c0")
HAIR_L = hexc("#ff9cff")
STAFF = hexc("#00ffff")
STAFF_D = hexc("#00b4b4")
ACCENT = hexc("#ff8800")
ACCENT_D = hexc("#c06000")
BOOT = hexc("#43324e")
BOOT_L = hexc("#6b5279")
BELT = hexc("#e8c05a")
BELT_D = hexc("#b28a35")
WOOD = hexc("#8a5a3b")
WOOD_D = hexc("#5d3a28")


ANIMS = [
    ("idle", 0, 4, 6, True),
    ("walk", 4, 6, 11, True),
    ("run", 10, 6, 15, True),
    ("jump", 16, 1, 1, False),
    ("fall", 17, 1, 1, False),
    ("land", 18, 2, 12, False),
    ("cast", 20, 3, 12, False),
    ("hurt", 23, 1, 1, False),
    ("death", 24, 4, 8, False),
    ("celebrate", 28, 4, 8, True),
    ("interact", 32, 2, 8, False),
    ("swim", 34, 3, 8, True),
    ("climb", 37, 3, 8, True),
]


def pose_default():
    return {
        "body": 0, "head": 0, "lean": 0, "head_dx": 0,
        "leg_b": (-1, 0), "leg_f": (1, 0), "arm_b": (0, 0), "arm_f": (0, 0),
        "eyes": "open", "mouth": "smile", "blink": False, "skirt": 0,
        "staff": "idle", "staff_dx": 0, "staff_dy": 0, "squash": 0,
        "hair_sway": 0,
    }


def make_poses():
    poses = []
    # idle 0-3
    for i in range(4):
        p = pose_default()
        p["body"] = 1 if i == 2 else 0
        p["head"] = 1 if i == 2 else 0
        p["arm_b"] = (0, 1 if i == 2 else 0)
        p["blink"] = i == 3
        p["hair_sway"] = 0 if i < 2 else 1
        poses.append(p)
    # walk 4-9
    leg_b = [(-2, 0), (-1, -1), (1, -1), (2, 0), (1, 0), (-1, 0)]
    leg_f = [(2, 0), (1, 0), (-1, 0), (-2, -1), (-1, -1), (1, 0)]
    for i in range(6):
        p = pose_default()
        p["leg_b"] = leg_b[i]
        p["leg_f"] = leg_f[i]
        p["body"] = [0, 1, 0, 0, 1, 0][i]
        p["arm_b"] = ([-1, -1, 0, 1, 1, 0][i], 0)
        p["arm_f"] = ([1, 1, 0, -1, -1, 0][i], 0)
        p["hair_sway"] = [-1, 0, 1, 1, 0, -1][i]
        p["skirt"] = [1, 0, -1, -1, 0, 1][i]
        poses.append(p)
    # run 10-15
    leg_b = [(-3, 0), (-2, -2), (0, -2), (3, 0), (2, 0), (0, -1)]
    leg_f = [(3, 0), (2, 0), (0, -1), (-3, -2), (-2, -2), (0, 0)]
    for i in range(6):
        p = pose_default()
        p["leg_b"] = leg_b[i]
        p["leg_f"] = leg_f[i]
        p["lean"] = 1
        p["head_dx"] = 1
        p["body"] = [0, 1, 0, 0, 1, 0][i]
        p["arm_b"] = ([-2, -2, 0, 2, 2, 0][i], -1)
        p["arm_f"] = ([2, 2, 0, -2, -2, 0][i], -1)
        p["hair_sway"] = [-2, -1, 0, 1, 2, 0][i]
        p["skirt"] = [2, 1, 0, -1, -2, 0][i]
        poses.append(p)
    # jump 16
    p = pose_default()
    p["body"] = -1
    p["leg_b"] = (-2, -3)
    p["leg_f"] = (2, -1)
    p["arm_b"] = (-2, -2)
    p["arm_f"] = (1, -3)
    p["staff"] = "up"
    p["eyes"] = "wide"
    p["mouth"] = "open"
    poses.append(p)
    # fall 17
    p = pose_default()
    p["leg_b"] = (-2, 1)
    p["leg_f"] = (2, 0)
    p["arm_b"] = (-2, -1)
    p["arm_f"] = (2, -1)
    p["staff"] = "up"
    p["eyes"] = "wide"
    p["mouth"] = "open"
    poses.append(p)
    # land 18-19
    for i in range(2):
        p = pose_default()
        p["body"] = 2
        p["head"] = 1
        p["leg_b"] = (-1, 0)
        p["leg_f"] = (1, 0)
        p["arm_b"] = (-1, 1)
        p["arm_f"] = (1, 1)
        p["skirt"] = 1
        poses.append(p)
    # cast 20-22
    p = pose_default()
    p["lean"] = -1
    p["arm_f"] = (0, -2)
    p["staff"] = "windup"
    p["eyes"] = "focused"
    poses.append(p)
    p = pose_default()
    p["lean"] = 1
    p["arm_f"] = (2, -1)
    p["staff"] = "cast"
    p["eyes"] = "focused"
    p["mouth"] = "open"
    poses.append(p)
    p = pose_default()
    p["arm_f"] = (1, 0)
    p["staff"] = "idle"
    poses.append(p)
    # hurt 23
    p = pose_default()
    p["lean"] = -2
    p["head"] = 1
    p["arm_b"] = (-2, -1)
    p["arm_f"] = (1, -2)
    p["eyes"] = "hurt"
    p["mouth"] = "open"
    poses.append(p)
    # death 24-27
    for i in range(4):
        p = pose_default()
        p["body"] = 2 + i * 2
        p["head"] = i * 2
        p["lean"] = i
        p["leg_b"] = (-2, 0)
        p["leg_f"] = (1, 0)
        p["arm_b"] = (-2, 0)
        p["arm_f"] = (2, 0)
        p["eyes"] = "closed"
        p["mouth"] = "flat"
        p["staff"] = "drop"
        poses.append(p)
    # celebrate 28-31
    for i in range(4):
        p = pose_default()
        p["body"] = -1 if i in (1, 2) else 0
        p["head"] = -1 if i in (1, 2) else 0
        p["arm_b"] = (-3, -3)
        p["arm_f"] = (2, -4)
        p["staff"] = "up"
        p["eyes"] = "happy"
        p["mouth"] = "open"
        p["hair_sway"] = [-1, 0, 1, 0][i]
        poses.append(p)
    # interact 32-33
    for i in range(2):
        p = pose_default()
        p["arm_f"] = (3, 0) if i else (2, -1)
        p["eyes"] = "open"
        poses.append(p)
    # swim 34-36
    for i in range(3):
        p = pose_default()
        p["body"] = 1
        p["leg_b"] = (-2, 2 + i)
        p["leg_f"] = (2, 3 - i)
        p["arm_b"] = (-2, -1)
        p["arm_f"] = (2, -1)
        p["staff"] = "up"
        p["eyes"] = "focused"
        poses.append(p)
    # climb 37-39
    for i in range(3):
        p = pose_default()
        p["arm_b"] = (-1, -4 + (i % 2))
        p["arm_f"] = (1, -5 + (i % 2))
        p["leg_b"] = (-1, 1)
        p["leg_f"] = (1, -1)
        p["eyes"] = "focused"
        poses.append(p)
    assert len(poses) == 40, len(poses)
    return poses


POSES = make_poses()


def head_anchor(p, taller=0):
    return 12 + p["lean"] + p["head_dx"], 10 + p["head"] + p["body"] - taller


def draw_body(p, char="elara"):
    cv = Canvas(FW, FH)
    ox = p["lean"]
    dy = p["body"]
    skin = SKIN
    skin_d = SKIN_D

    # ---- legs / boots
    for (dx, ddy), front in ((p["leg_b"], False), (p["leg_f"], True)):
        lx = (9 if not front else 13) + dx + ox
        ly = 24 + dy + ddy
        col = shade(BOOT, 0.8) if not front else BOOT
        cv.rect(lx, ly, 3, 4, hexc("#4c3d5c") if front else hexc("#392e46"))
        cv.rect(lx, ly + 4, 4, 3, col)
        cv.rect(lx, ly + 6, 4, 1, shade(col, 0.7))
        cv.set(lx, ly + 4, BOOT_L)
        cv.set(lx + 1, ly + 4, BOOT_L)

    # ---- skirt (short, so the legs stay readable)
    sway = p["skirt"]
    hem = 24 + dy
    cv.rect(7 + ox, 20 + dy, 10, 3, OUTFIT_D)
    cv.rect(6 + ox + sway, hem - 1, 12, 2, OUTFIT)
    cv.hline(6 + ox + sway, hem + 1, 12, OUTFIT_D)
    cv.set(9 + ox + sway, hem, OUTFIT_L)
    cv.set(13 + ox + sway, hem, OUTFIT_L)
    # ---- torso
    cv.rect(8 + ox, 15 + dy, 8, 6, OUTFIT)
    cv.rect(9 + ox, 21 + dy, 6, 1, OUTFIT_D)
    cv.vline(8 + ox, 15 + dy, 6, OUTFIT_L)
    cv.vline(15 + ox, 15 + dy, 5, OUTFIT_D)
    # collar
    cv.rect(9 + ox, 15 + dy, 6, 1, OUTFIT_L)
    cv.set(11 + ox, 16 + dy, OUTFIT_L)
    # belt
    cv.rect(8 + ox, 20 + dy, 8, 1, BELT)
    cv.set(11 + ox, 20 + dy, BELT_D)
    cv.set(12 + ox, 20 + dy, hexc("#fff0a8"))
    # chest accent
    cv.set(12 + ox, 17 + dy, ACCENT)
    cv.set(12 + ox, 18 + dy, ACCENT_D)
    # ---- back arm
    bx, by = p["arm_b"]
    cv.line(9 + ox, 16 + dy, 9 + bx + ox, 21 + by + dy, OUTFIT_D, 2)
    cv.rect(8 + bx + ox, 21 + by + dy, 2, 2, skin_d)
    # ---- neck
    cv.rect(11 + ox, 13 + dy, 3, 3, skin_d)
    cv.rect(11 + ox, 13 + dy, 2, 2, skin)

    # ---- head
    hx, hy = head_anchor(p)
    cv.ellipse(hx, hy, 5.8, 5.4, skin)
    cv.rect(hx - 4, hy + 2, 8, 3, skin)
    # jaw / cheek shading
    cv.set(hx - 4, hy + 4, skin_d)
    cv.set(hx + 3, hy + 4, skin_d)
    cv.set(hx + 4, hy + 3, skin_d)
    cv.set(hx - 5, hy + 1, skin_d)
    # ears
    cv.rect(hx - 6, hy + 1, 1, 2, skin)
    cv.rect(hx + 5, hy + 1, 1, 2, skin)
    # blush
    cv.set(hx - 4, hy + 2, BLUSH)
    cv.set(hx + 3, hy + 2, BLUSH)

    # ---- face
    eyes = p["eyes"]
    if eyes == "closed" or p["blink"]:
        cv.hline(hx - 3, hy + 1, 2, EYE)
        cv.hline(hx + 1, hy + 1, 2, EYE)
    elif eyes == "happy":
        cv.set(hx - 3, hy, EYE)
        cv.set(hx - 2, hy + 1, EYE)
        cv.set(hx + 1, hy + 1, EYE)
        cv.set(hx + 2, hy, EYE)
    elif eyes == "hurt":
        cv.set(hx - 3, hy + 1, EYE)
        cv.set(hx - 2, hy, EYE)
        cv.set(hx + 1, hy, EYE)
        cv.set(hx + 2, hy + 1, EYE)
    else:
        wide = 1 if eyes == "wide" else 0
        for ex in (hx - 3, hx + 1):
            cv.rect(ex, hy, 2, 3 + wide, EYE)
            cv.set(ex, hy, WHITE)
    # brows (soft, tucked just under the fringe)
    if eyes not in ("closed", "happy"):
        cv.set(hx - 3, hy - 1, shade(SKIN_D, 0.85))
        cv.set(hx + 2, hy - 1, shade(SKIN_D, 0.85))
    # mouth
    m = p["mouth"]
    if m == "open":
        cv.rect(hx - 1, hy + 3, 2, 2, MOUTH)
        cv.set(hx - 1, hy + 3, hexc("#7a3038"))
    elif m == "flat":
        cv.hline(hx - 1, hy + 3, 3, MOUTH)
    else:
        cv.set(hx - 1, hy + 3, MOUTH)
        cv.set(hx, hy + 4, MOUTH)
        cv.set(hx + 1, hy + 3, MOUTH)

    # ---- front arm (drawn over torso)
    fx, fy = p["arm_f"]
    cv.line(15 + ox, 16 + dy, 15 + fx + ox, 21 + fy + dy, OUTFIT, 2)
    cv.set(15 + ox, 16 + dy, OUTFIT_L)
    cv.rect(14 + fx + ox, 21 + fy + dy, 2, 2, skin)
    cv.set(14 + fx + ox, 21 + fy + dy, SKIN_L)
    return cv


def draw_hair(p, style="bob"):
    cv = Canvas(FW, FH)
    hx, hy = head_anchor(p)
    sway = p["hair_sway"]

    # rounded crown, shaped like a soft bob rather than a helmet
    cv.ellipse(hx, hy - 4.6, 5.6, 3.2, HAIR)
    cv.rect(hx - 5, hy - 7, 10, 2, HAIR)
    cv.set(hx - 6, hy - 5, HAIR)
    cv.set(hx + 5, hy - 5, HAIR)
    cv.set(hx - 5, hy - 8, HAIR)
    cv.set(hx + 4, hy - 8, HAIR)
    # fringe: soft points above the eyes
    cv.rect(hx - 5, hy - 3, 10, 1, HAIR)
    cv.set(hx - 5, hy - 2, HAIR)
    cv.set(hx - 2, hy - 2, HAIR)
    cv.set(hx + 1, hy - 2, HAIR)
    cv.set(hx + 4, hy - 2, HAIR)
    cv.set(hx - 3, hy - 2, HAIR_D)
    cv.set(hx + 3, hy - 2, HAIR_D)
    # highlight
    cv.hline(hx - 4, hy - 5, 6, HAIR_L)
    cv.set(hx - 5, hy - 4, HAIR_L)
    # side strands
    cv.rect(hx - 6, hy - 3, 2, 7, HAIR)
    cv.rect(hx + 5, hy - 3, 2, 7, HAIR)
    cv.set(hx - 6, hy + 3, HAIR_D)
    cv.set(hx + 6, hy + 3, HAIR_D)
    cv.set(hx - 5, hy + 1, HAIR_L)

    if style == "bob":
        cv.rect(hx - 6, hy + 4, 2, 4, HAIR)
        cv.rect(hx + 5, hy + 4, 2, 4, HAIR)
        cv.set(hx - 6, hy + 7, HAIR_D)
        cv.set(hx + 6, hy + 7, HAIR_D)
        cv.set(hx - 5, hy + 4, HAIR_L)
    elif style == "long":
        cv.rect(hx - 7, hy, 3, 14, HAIR)
        cv.rect(hx + 5, hy, 3, 14, HAIR)
        cv.rect(hx - 7, hy + 12, 3, 3, HAIR_D)
        cv.rect(hx + 5, hy + 12, 3, 3, HAIR_D)
        cv.vline(hx - 7, hy + 2, 10, HAIR_D)
        cv.vline(hx + 7, hy + 2, 10, HAIR_D)
        cv.set(hx - 6, hy + 7, HAIR_L)
        cv.set(hx + 6, hy + 7, HAIR_L)
    elif style == "ponytail":
        cv.rect(hx + 4, hy - 3, 3, 3, HAIR)
        cv.ellipse(hx + 8 + sway, hy + 2, 2.4, 5.5, HAIR)
        cv.ellipse(hx + 8 + sway, hy + 7, 1.8, 3.2, HAIR_D)
        cv.set(hx + 6, hy - 2, ACCENT)
        cv.rect(hx - 6, hy + 4, 2, 2, HAIR)
        cv.set(hx + 5, hy + 4, HAIR_D)
    elif style == "buns":
        cv.ellipse(hx - 6, hy - 5, 2.6, 2.6, HAIR)
        cv.ellipse(hx + 6, hy - 5, 2.6, 2.6, HAIR)
        cv.set(hx - 7, hy - 6, HAIR_L)
        cv.set(hx + 5, hy - 6, HAIR_L)
        cv.rect(hx - 6, hy + 4, 2, 2, HAIR)
        cv.rect(hx + 5, hy + 4, 2, 2, HAIR)
    elif style == "braid":
        cv.rect(hx + 4, hy + 3, 3, 3, HAIR)
        for i in range(5):
            yy = hy + 5 + i * 3
            cv.ellipse(hx + 6 + (1 if i % 2 else 0) + sway, yy, 2.2, 1.8, HAIR)
            cv.set(hx + 7 + (1 if i % 2 else 0) + sway, yy + 1, HAIR_D)
        cv.set(hx + 6, hy + 20, ACCENT)
        cv.rect(hx - 6, hy + 4, 2, 2, HAIR)

    # shading on the crown
    cv.hline(hx - 4, hy - 4, 7, HAIR_L)
    cv.set(hx + 4, hy - 2, HAIR_D)
    return cv


def draw_hat(p, kind):
    cv = Canvas(FW, FH)
    hx, hy = head_anchor(p)
    if kind == "leafcap":
        cv.ellipse(hx, hy - 4, 6.4, 2.2, hexc("#5f9b52"))
        cv.rect(hx - 5, hy - 6, 10, 2, hexc("#7cba62"))
        cv.set(hx + 4, hy - 7, hexc("#a8d47f"))
        cv.set(hx - 2, hy - 7, hexc("#4a7a44"))
        cv.set(hx + 6, hy - 3, hexc("#e8c05a"))
    elif kind == "witch":
        cv.ellipse(hx, hy - 4, 8, 2, hexc("#3b2b52"))
        cv.rect(hx - 4, hy - 10, 8, 6, hexc("#4a3566"))
        cv.rect(hx - 2, hy - 14, 5, 5, hexc("#4a3566"))
        cv.set(hx + 1, hy - 16, hexc("#4a3566"))
        cv.rect(hx - 4, hy - 6, 8, 1, hexc("#8a6fb0"))
        cv.set(hx + 2, hy - 7, hexc("#e8c05a"))
    elif kind == "flowercrown":
        for i, xx in enumerate(range(hx - 6, hx + 7, 3)):
            col = [hexc("#f28ba8"), hexc("#ffe08a"), hexc("#b6a6f0")][i % 3]
            cv.ellipse(xx, hy - 5, 1.8, 1.8, col)
            cv.set(xx, hy - 5, hexc("#fff6cf"))
        cv.hline(hx - 6, hy - 3, 12, hexc("#6a9a54"))
    elif kind == "winterhood":
        cv.ellipse(hx, hy - 3, 6.6, 5.2, hexc("#cf6f78"))
        cv.ellipse(hx, hy - 1, 4.6, 4.2, hexc("#e8919a"))
        cv.hline(hx - 5, hy - 6, 10, hexc("#f6d6d9"))
        cv.ellipse(hx + 6, hy + 4, 1.8, 1.8, hexc("#fff4f0"))
        cv.set(hx + 6, hy + 4, hexc("#e6c8c8"))
    elif kind == "crown":
        cv.hline(hx - 5, hy - 5, 10, hexc("#e8c05a"))
        for xx, hh in ((hx - 4, 3), (hx - 1, 5), (hx + 3, 3)):
            cv.rect(xx, hy - 5 - hh, 2, hh, hexc("#f4d77e"))
        cv.set(hx, hy - 10, hexc("#8fe3f0"))
        cv.set(hx + 4, hy - 7, hexc("#e86a7a"))
    return cv


def draw_staff(p, kind="starter"):
    cv = Canvas(FW, FH)
    ox = p["lean"]
    dy = p["body"]
    fx, fy = p["arm_f"]
    hand_x = 15 + fx + ox
    hand_y = 22 + fy + dy
    mode = p["staff"]

    if mode == "drop":
        cv.line(hand_x, 25 + dy, hand_x + 5, 28 + dy, WOOD, 2)
        cv.rect(hand_x + 5, 27 + dy, 3, 3, STAFF)
        return cv

    if mode == "up":
        tip = (hand_x + 2, hand_y - 12)
        cv.line(hand_x, hand_y, tip[0], tip[1], WOOD, 2)
    elif mode == "cast":
        tip = (hand_x + 7, hand_y - 5)
        cv.line(hand_x, hand_y, tip[0], tip[1], WOOD, 2)
    elif mode == "windup":
        tip = (hand_x - 1, hand_y - 11)
        cv.line(hand_x, hand_y, tip[0], tip[1], WOOD, 2)
    else:
        tip = (hand_x + 3, hand_y - 11)
        cv.line(hand_x, hand_y, tip[0], tip[1], WOOD, 2)

    # shaft highlight
    cv.set(hand_x + 1, hand_y - 4, WOOD_D)
    # orb
    ox2, oy2 = tip
    if kind == "moon":
        cv.ellipse(ox2, oy2, 2.6, 2.6, STAFF)
        cv.ellipse(ox2 + 1, oy2 - 1, 1.6, 1.6, hexc("#0b2a3a"))
        cv.set(ox2 - 2, oy2 - 1, hexc("#e8ffff"))
    elif kind == "star":
        cv.rect(ox2 - 1, oy2 - 1, 4, 3, STAFF)
        cv.rect(ox2, oy2 - 2, 2, 5, STAFF)
        cv.set(ox2, oy2, hexc("#fffbe0"))
    elif kind == "storm":
        cv.ellipse(ox2, oy2, 2.4, 2.4, STAFF)
        cv.line(ox2 - 1, oy2 - 2, ox2 + 1, oy2, hexc("#fff8c0"))
        cv.line(ox2 + 1, oy2, ox2 - 1, oy2 + 2, hexc("#fff8c0"))
    else:
        cv.ellipse(ox2, oy2, 2.2, 2.2, STAFF)
        cv.set(ox2 - 1, oy2 - 1, hexc("#e8ffff"))
        cv.set(ox2 + 1, oy2 + 1, STAFF_D)
    # hand over the shaft
    cv.rect(hand_x - 1, hand_y - 1, 2, 2, SKIN)
    return cv


def build_character(char, style="bob"):
    body_frames, hair_frames = [], []
    for p in POSES:
        body_frames.append(draw_body(p, char).outline(OUTLINE))
        hair_frames.append(draw_hair(p, style).outline(OUTLINE))
    return body_frames, hair_frames


def build_hat(kind):
    frames = []
    for p in POSES:
        frames.append(draw_hat(p, kind).outline(OUTLINE))
    return frames


def build_staff(kind):
    frames = []
    for p in POSES:
        frames.append(draw_staff(p, kind).outline(OUTLINE))
    return frames


def preview_sheet(path, frame_img, scale=4):
    bg = Image.new("RGBA", frame_img.size, (24, 20, 34, 255))
    bg.alpha_composite(frame_img)
    bg = bg.resize((bg.width * scale, bg.height * scale), Image.NEAREST)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bg.save(path)


def main():
    meta = {"frame_w": FW, "frame_h": FH, "cols": COLS,
            "animations": [{"name": n, "start": s, "count": c, "fps": f, "loop": l}
                           for n, s, c, f, l in ANIMS]}

    # Elara body is shared by all outfits; only palette changes at runtime.
    body, hair_bob = build_character("elara", "bob")
    save_sheet(body, COLS, FW, FH, os.path.join(ASSETS, "characters", "elara_body.png"))
    styles = ["bob", "long", "ponytail", "buns", "braid"]
    for st in styles:
        _, hair = build_character("elara", st)
        save_sheet(hair, COLS, FW, FH, os.path.join(ASSETS, "characters", f"hair_{st}.png"))
    for kind in ["leafcap", "witch", "flowercrown", "winterhood", "crown"]:
        save_sheet(build_hat(kind), COLS, FW, FH, os.path.join(ASSETS, "characters", f"hat_{kind}.png"))
    for kind in ["starter", "moon", "star", "storm"]:
        save_sheet(build_staff(kind), COLS, FW, FH, os.path.join(ASSETS, "characters", f"staff_{kind}.png"))

    # Melissa: same skeleton, long hair, taller silhouette handled by palette.
    mbody, mhair = build_character("melissa", "long")
    save_sheet(mbody, COLS, FW, FH, os.path.join(ASSETS, "characters", "melissa_body.png"))
    save_sheet(mhair, COLS, FW, FH, os.path.join(ASSETS, "characters", "melissa_hair.png"))
    write_json(os.path.join(ASSETS, "characters", "characters.json"), meta)

    # contact sheet with real colours for visual review
    from art_common import mix as _mix
    def real(frames, hair_map):
        out = []
        for f in frames:
            c = f.copy()
            c.px = {k: (hexc("#8a5433") if v == HAIR else hexc("#5d3420") if v == HAIR_D
                        else hexc("#d59a6a") if v == HAIR_L
                        else hexc("#5b9e6a") if v == OUTFIT
                        else hexc("#3d7550") if v == OUTFIT_D
                        else hexc("#a7d69a") if v == OUTFIT_L
                        else hexc("#7fe6e6") if v == STAFF
                        else hexc("#3aa6a6") if v == STAFF_D else v)
                   for k, v in c.px.items()}
            out.append(c)
        return out
    contact = Canvas(24 * 8, 32 * 5)
    for i, (b, h) in enumerate(zip(real(body, None), real(hair_bob, None))):
        contact.blit(b, (i % 8) * 24, (i // 8) * 32)
        contact.blit(h, (i % 8) * 24, (i // 8) * 32)
    contact.save(os.path.join(ROOT_PREVIEW := os.path.join(ASSETS, "..", "documentation"), "preview_elara.png"))
    preview_sheet(os.path.join(ASSETS, "..", "documentation", "preview_elara_big.png"), contact.image(), 5)
    print("characters written")


if __name__ == "__main__":
    main()
