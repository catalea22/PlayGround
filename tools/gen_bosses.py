"""Nine boss sprites, including four colour phases of the final Kuçedra."""
from __future__ import annotations

import math
import os

from PIL import Image

from art_common import ASSETS, Canvas, hexc, mix, save_sheet, shade, write_json

OUT = hexc("#160f1e")
COLS = 8


def poly(cv, pts, col):
    ys = [p[1] for p in pts]
    for y in range(int(min(ys)), int(max(ys)) + 1):
        xs = []
        for i in range(len(pts)):
            x1, y1 = pts[i]
            x2, y2 = pts[(i + 1) % len(pts)]
            if (y1 <= y < y2) or (y2 <= y < y1):
                xs.append(x1 + (y - y1) * (x2 - x1) / (y2 - y1))
        xs.sort()
        for i in range(0, len(xs) - 1, 2):
            cv.rect(xs[i], y, xs[i + 1] - xs[i] + 1, 1, col)


def glow_eyes(cv, cx, cy, col, w=4, gap=8):
    for sx in (-gap // 2, gap // 2):
        cv.rect(cx + sx - w // 2, cy, w, 3, col)
        cv.set(cx + sx - w // 2, cy + 1, mix(col, hexc("#ffffff"), 0.8))


def wings(cv, cx, cy, spread, flap, col, dark, feather=False):
    for side in (-1, 1):
        pts = [(cx + side * 4, cy), (cx + side * spread, cy - 10 + flap),
               (cx + side * (spread + 6), cy + 4 + flap), (cx + side * 8, cy + 12)]
        poly(cv, pts, dark if side > 0 else col)
        for i in range(3):
            cv.line(cx + side * 6, cy + 2, cx + side * (spread - i * 4),
                    cy - 6 + flap + i * 5, col if side > 0 else dark)


# ------------------------------------------------------------------ bosses

def boss_guardian_farm(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    bob = int(math.sin(f * 0.7) * 1)
    stone, dark, moss = pal["main"], pal["dark"], pal["accent"]
    # legs
    cv.rect(cx - 12, gy - 14, 8, 14, dark)
    cv.rect(cx + 4, gy - 14, 8, 14, dark)
    cv.rect(cx - 14, gy - 4, 12, 4, stone)
    cv.rect(cx + 2, gy - 4, 12, 4, stone)
    # torso
    cv.rect(cx - 16, gy - 34 + bob, 32, 22, stone)
    cv.rect(cx - 16, gy - 34 + bob, 32, 4, shade(stone, 1.15))
    cv.rect(cx - 12, gy - 20 + bob, 24, 4, dark)
    # cracks + moss
    for i in range(4):
        cv.line(cx - 12 + i * 7, gy - 32 + bob, cx - 9 + i * 7, gy - 22 + bob, shade(stone, 0.65))
    for i in range(7):
        cv.set(cx - 14 + i * 4, gy - 34 + bob + (i % 3), moss)
    # head
    cv.rect(cx - 9, gy - 46 + bob, 18, 13, stone)
    cv.rect(cx - 10, gy - 47 + bob, 20, 4, dark)
    # horns
    cv.line(cx - 8, gy - 46 + bob, cx - 13, gy - 54 + bob, moss)
    cv.line(cx + 8, gy - 46 + bob, cx + 13, gy - 54 + bob, moss)
    glow_eyes(cv, cx, gy - 42 + bob, hexc("#d8ff8a"), 3, 8)
    cv.rect(cx - 3, gy - 37 + bob, 6, 2, shade(stone, 0.6))
    # arms
    raise_ = 4 if f in (4, 5) else 0
    cv.rect(cx - 22, gy - 30 + bob - raise_, 7, 18, stone)
    cv.rect(cx + 15, gy - 30 + bob - raise_, 7, 18, stone)
    # club
    cv.line(cx + 22, gy - 14 + bob, cx + 25, gy - 46 + bob - raise_, hexc("#6a4a2a"), 3)
    cv.rect(cx + 20, gy - 52 + bob - raise_, 10, 8, shade(stone, 1.1))
    for i in range(3):
        cv.set(cx + 21 + i * 3, gy - 54 + bob - raise_, moss)


def boss_shadow_lady(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    bob = int(math.sin(f * 0.9) * 2)
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    # dress
    for i in range(26):
        ww = 6 + i // 1.4
        cv.rect(cx - ww, gy - 26 + i + bob, ww * 2, 1, main if i % 3 else dark)
    for i in range(6):
        cv.rect(cx - 16 + i * 6, gy - 2 + bob, 4, 4 + (i % 2) * 3, dark)
    # torso
    cv.rect(cx - 6, gy - 38 + bob, 12, 14, main)
    cv.rect(cx - 8, gy - 38 + bob, 16, 3, acc)
    # arms
    lift = 6 if f in (4, 5) else 0
    cv.line(cx - 7, gy - 34 + bob, cx - 18, gy - 30 + bob - lift, main, 3)
    cv.line(cx + 7, gy - 34 + bob, cx + 18, gy - 30 + bob - lift, main, 3)
    # orbs
    for side in (-1, 1):
        ox = cx + side * (20 if f in (4, 5) else 17)
        oy = gy - 30 + bob - lift
        cv.ellipse(ox, oy, 4, 4, acc)
        cv.ellipse(ox, oy, 2, 2, mix(acc, hexc("#ffffff"), 0.6))
    # head + veil
    cv.ellipse(cx, gy - 46 + bob, 9, 9, main)
    cv.rect(cx - 10, gy - 55 + bob, 20, 6, dark)
    cv.rect(cx - 12, gy - 52 + bob, 4, 14, dark)
    cv.rect(cx + 8, gy - 52 + bob, 4, 14, dark)
    # silver mask
    cv.rect(cx - 6, gy - 47 + bob, 12, 9, hexc("#c8d0e0"))
    cv.rect(cx - 5, gy - 46 + bob, 10, 7, hexc("#e8eef8"))
    glow_eyes(cv, cx, gy - 44 + bob, acc, 2, 6)
    cv.set(cx, gy - 40 + bob, hexc("#8a7a9a"))
    # crown
    for i in range(3):
        cv.rect(cx - 6 + i * 5, gy - 58 + bob, 2, 4, acc)


def boss_swamp_beast(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.8) * 1)
    # body
    cv.ellipse(cx, gy - 18 + bob, 22, 13, main)
    cv.ellipse(cx - 4, gy - 22 + bob, 16, 9, dark)
    # legs
    for dx in (-16, -6, 8, 17):
        cv.rect(cx + dx, gy - 12, 6, 12, dark)
        cv.rect(cx + dx - 1, gy - 3, 8, 3, main)
    # tail
    for i in range(6):
        cv.ellipse(cx - 22 - i * 3, gy - 20 + i * 2 + int(math.sin(f + i) * 2), 3, 2.4, dark)
    # head (huge jaw)
    jaw = 5 if f in (4, 5) else 0
    cv.rect(cx + 6, gy - 30 + bob, 20, 14, main)
    cv.rect(cx + 10, gy - 16 + bob + jaw, 20, 7, dark)
    cv.rect(cx + 12, gy - 15 + bob + jaw, 16, 3, hexc("#3a1020"))
    for i in range(5):
        cv.line(cx + 13 + i * 3, gy - 15 + bob + jaw, cx + 14 + i * 3, gy - 12 + bob + jaw, hexc("#f0e8d0"))
        cv.line(cx + 13 + i * 3, gy - 23 + bob, cx + 14 + i * 3, gy - 26 + bob, hexc("#f0e8d0"))
    glow_eyes(cv, cx + 16, gy - 26 + bob, acc, 3, 8)
    # vines
    for i in range(5):
        x = cx - 18 + i * 9
        cv.line(x, gy - 26 + bob, x - 3, gy - 38 + bob, hexc("#4a7a3a"))
        cv.ellipse(x - 3, gy - 38 + bob, 2, 2, hexc("#7aa84a"))
    # spikes
    for i in range(4):
        cv.line(cx - 12 + i * 8, gy - 30 + bob, cx - 10 + i * 8, gy - 36 + bob, acc)


def boss_crystal_golem(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.7) * 1)
    # legs
    cv.rect(cx - 12, gy - 16, 9, 16, dark)
    cv.rect(cx + 3, gy - 16, 9, 16, dark)
    # torso (angular)
    poly(cv, [(cx - 17, gy - 16), (cx - 13, gy - 38 + bob), (cx + 13, gy - 38 + bob), (cx + 17, gy - 16)], main)
    poly(cv, [(cx - 8, gy - 16), (cx - 6, gy - 34 + bob), (cx + 2, gy - 34 + bob), (cx + 3, gy - 16)], acc)
    # shoulders + arms
    for side in (-1, 1):
        sx = cx + side * 18
        poly(cv, [(sx - 5, gy - 36 + bob), (sx + 5, gy - 36 + bob), (sx + 7, gy - 16), (sx - 7, gy - 16)], dark)
        for i in range(3):
            cv.line(sx, gy - 34 + bob, sx + side * 5, gy - 44 + bob - i * 3, acc)
    # head
    poly(cv, [(cx - 8, gy - 40 + bob), (cx - 5, gy - 50 + bob), (cx + 5, gy - 50 + bob), (cx + 8, gy - 40 + bob)], main)
    cv.rect(cx - 5, gy - 47 + bob, 10, 3, dark)
    glow_eyes(cv, cx, gy - 46 + bob, hexc("#ffffff"), 3, 6)
    # core
    cv.ellipse(cx, gy - 26 + bob, 5, 6, acc)
    cv.ellipse(cx, gy - 26 + bob, 3, 4, mix(acc, hexc("#ffffff"), 0.7))
    for i in range(5):
        a = f * 0.6 + i * 1.2
        cv.set(cx + math.cos(a) * 9, gy - 26 + bob + math.sin(a) * 9, hexc("#ffffff"))


def boss_ice_dragon(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.8) * 2)
    flap = [0, -4, -8, -4, 0, 4, 8, 4][f % 8]
    # wings
    wings(cv, cx - 2, gy - 30 + bob, 26, flap, main, dark)
    # body
    cv.ellipse(cx - 2, gy - 20 + bob, 17, 11, main)
    cv.ellipse(cx - 2, gy - 24 + bob, 12, 7, dark)
    # tail
    for i in range(7):
        cv.ellipse(cx - 18 - i * 3, gy - 18 + i + int(math.sin(f + i * 0.7) * 2), 3.4, 2.6, dark if i % 2 else main)
    # legs
    for dx in (-10, 2):
        cv.rect(cx + dx, gy - 12, 6, 12, dark)
        cv.rect(cx + dx - 2, gy - 3, 9, 3, main)
        for i in range(3):
            cv.set(cx + dx - 2 + i * 3, gy - 1, hexc("#e8f8ff"))
    # neck + head
    cv.rect(cx + 8, gy - 38 + bob, 9, 18, main)
    cv.rect(cx + 12, gy - 46 + bob, 16, 10, main)
    cv.rect(cx + 22, gy - 42 + bob, 8, 5, dark)
    cv.rect(cx + 26, gy - 41 + bob, 4, 2, hexc("#2a2030"))
    glow_eyes(cv, cx + 18, gy - 44 + bob, acc, 3, 7)
    # horns
    cv.line(cx + 12, gy - 46 + bob, cx + 6, gy - 56 + bob, hexc("#e8f8ff"))
    cv.line(cx + 14, gy - 47 + bob, cx + 10, gy - 58 + bob, hexc("#e8f8ff"))
    # back spikes
    for i in range(4):
        cv.line(cx - 8 + i * 5, gy - 28 + bob, cx - 7 + i * 5, gy - 36 + bob, acc)
    # breath
    if f in (4, 5):
        for i in range(5):
            cv.ellipse(cx + 30 + i * 5, gy - 38 + bob + i, 3, 2, mix(acc, hexc("#ffffff"), 0.3))


def boss_ancient_keeper(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.6) * 1)
    # roots legs
    for i in range(4):
        x = cx - 14 + i * 9
        cv.line(x, gy, x - 4 + (i % 2) * 8, gy - 18, dark, 3)
        cv.rect(x - 2, gy - 4, 4, 4, dark)
    # trunk body
    cv.rect(cx - 14, gy - 44 + bob, 28, 30, main)
    cv.rect(cx - 10, gy - 42 + bob, 6, 26, dark)
    cv.rect(cx + 4, gy - 42 + bob, 5, 26, shade(main, 1.1))
    # bark texture
    for i in range(5):
        cv.line(cx - 12 + i * 6, gy - 42 + bob, cx - 10 + i * 6, gy - 16 + bob, shade(dark, 0.8))
    # arms (branches)
    lift = 5 if f in (4, 5) else 0
    for side in (-1, 1):
        cv.line(cx + side * 13, gy - 38 + bob, cx + side * 24, gy - 30 + bob - lift, main, 4)
        cv.line(cx + side * 24, gy - 30 + bob - lift, cx + side * 28, gy - 40 + bob - lift, dark, 2)
        for i in range(3):
            cv.line(cx + side * 24, gy - 30 + bob - lift, cx + side * (28 + i * 2), gy - 26 + bob - lift + i * 4, dark, 1)
    # head / mask
    cv.ellipse(cx, gy - 50 + bob, 10, 9, main)
    cv.rect(cx - 9, gy - 58 + bob, 18, 5, dark)
    glow_eyes(cv, cx, gy - 51 + bob, acc, 3, 8)
    # antlers
    for side in (-1, 1):
        cv.line(cx + side * 6, gy - 57 + bob, cx + side * 13, gy - 66 + bob, acc)
        cv.line(cx + side * 13, gy - 66 + bob, cx + side * 17, gy - 64 + bob, acc)
        cv.line(cx + side * 10, gy - 61 + bob, cx + side * 15, gy - 60 + bob, acc)
    # glowing core
    cv.ellipse(cx, gy - 30 + bob, 5, 6, acc)
    cv.ellipse(cx, gy - 30 + bob, 2, 3, hexc("#ffffff"))
    # fireflies
    for i in range(4):
        a = f * 0.9 + i * 1.6
        cv.set(cx + math.cos(a) * 16, gy - 36 + math.sin(a) * 12, hexc("#e8ffa0"))


def boss_ash_king(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.7) * 1)
    # robe
    for i in range(24):
        ww = 8 + i // 1.6
        cv.rect(cx - ww, gy - 24 + i + bob, ww * 2, 1, main if i % 2 else dark)
    # bandages floating
    for side in (-1, 1):
        for i in range(3):
            cv.line(cx + side * 12, gy - 36 + bob + i * 4,
                    cx + side * (20 + i * 2), gy - 30 + bob + i * 5 + int(math.sin(f + i) * 2),
                    hexc("#d8c8a0"))
    # torso
    cv.rect(cx - 10, gy - 38 + bob, 20, 15, hexc("#c8b88a"))
    for i in range(4):
        cv.rect(cx - 10, gy - 37 + i * 3 + bob, 20, 1, hexc("#8a7a5a"))
    # arms
    lift = 4 if f in (4, 5) else 0
    cv.line(cx - 9, gy - 34 + bob, cx - 18, gy - 28 + bob - lift, hexc("#c8b88a"), 3)
    cv.line(cx + 9, gy - 34 + bob, cx + 18, gy - 30 + bob, hexc("#c8b88a"), 3)
    # head
    cv.rect(cx - 7, gy - 50 + bob, 14, 12, hexc("#d8c8a0"))
    for i in range(3):
        cv.rect(cx - 7, gy - 49 + i * 3 + bob, 14, 1, hexc("#a89870"))
    glow_eyes(cv, cx, gy - 46 + bob, acc, 3, 6)
    # pharaoh crown
    cv.rect(cx - 8, gy - 55 + bob, 16, 5, hexc("#c8a04a"))
    cv.rect(cx - 4, gy - 60 + bob, 8, 6, hexc("#e8c05a"))
    cv.set(cx, gy - 59 + bob, hexc("#8fe8ff"))
    # staff
    cv.line(cx + 18, gy - 30 + bob, cx + 22, gy - 56 + bob, hexc("#8a6a42"))
    cv.ellipse(cx + 22, gy - 58 + bob, 4, 4, acc)
    cv.ellipse(cx + 22, gy - 58 + bob, 2, 2, hexc("#fff0a0"))
    # sand swirl
    for i in range(6):
        a = f * 0.7 + i
        cv.set(cx - 20 + math.cos(a) * 8, gy - 8 + math.sin(a) * 4, hexc("#e0c088"))


def boss_storm_giant(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.7) * 1)
    # legs
    cv.rect(cx - 14, gy - 18, 10, 18, dark)
    cv.rect(cx + 4, gy - 18, 10, 18, dark)
    cv.rect(cx - 16, gy - 4, 14, 4, main)
    cv.rect(cx + 2, gy - 4, 14, 4, main)
    # torso
    cv.rect(cx - 18, gy - 42 + bob, 36, 26, main)
    cv.rect(cx - 18, gy - 42 + bob, 36, 5, dark)
    # cloud shoulders
    for side in (-1, 1):
        for i in range(3):
            cv.ellipse(cx + side * (16 + i * 2), gy - 40 + bob - i * 2, 7, 5, dark)
    # head
    cv.rect(cx - 8, gy - 54 + bob, 16, 13, main)
    cv.rect(cx - 9, gy - 56 + bob, 18, 5, dark)
    glow_eyes(cv, cx, gy - 50 + bob, acc, 4, 8)
    # beard cloud
    for i in range(3):
        cv.ellipse(cx, gy - 41 + bob + i, 9 - i * 2, 3, dark)
    # arms + lightning spear
    lift = 6 if f in (4, 5) else 0
    cv.rect(cx - 25, gy - 38 + bob - lift, 7, 20, dark)
    cv.rect(cx + 18, gy - 38 + bob - lift, 7, 20, dark)
    sx = cx + 24
    cv.line(sx, gy - 20 + bob, sx + 4, gy - 62 + bob - lift, hexc("#8a94a8"), 3)
    cv.line(sx + 4, gy - 62 + bob - lift, sx + 10, gy - 52 + bob - lift, acc)
    cv.line(sx + 4, gy - 62 + bob - lift, sx - 2, gy - 50 + bob - lift, acc)
    # arcs
    for i in range(4):
        a = f * 0.8 + i * 1.5
        x = cx + math.cos(a) * 20
        y = gy - 30 + math.sin(a) * 16
        cv.line(x, y, x + 3, y + 3, acc)
        cv.line(x + 3, y + 3, x, y + 6, acc)
    # belt
    cv.rect(cx - 16, gy - 26 + bob, 32, 3, acc)


def boss_kucedra(cv, f, w, h, pal):
    cx, gy = w // 2, h - 2
    main, dark, acc = pal["main"], pal["dark"], pal["accent"]
    bob = int(math.sin(f * 0.7) * 2)
    flap = [0, -5, -10, -5, 0, 5, 10, 5][f % 8]
    # massive wings
    for side in (-1, 1):
        base_x = cx - 2 + side * 6
        pts = [(base_x, gy - 40 + bob),
               (base_x + side * 30, gy - 64 + bob + flap),
               (base_x + side * 40, gy - 46 + bob + flap),
               (base_x + side * 30, gy - 34 + bob),
               (base_x + side * 14, gy - 30 + bob)]
        poly(cv, pts, dark if side < 0 else main)
        for i in range(4):
            cv.line(base_x + side * 6, gy - 42 + bob,
                    base_x + side * (30 - i * 4), gy - 58 + bob + flap + i * 6,
                    acc if i % 2 else shade(main, 0.8))
    # tail
    for i in range(9):
        cv.ellipse(cx - 22 - i * 4, gy - 22 + i + int(math.sin(f * 0.6 + i * 0.5) * 3), 4, 3, dark if i % 2 else main)
    # body
    cv.ellipse(cx, gy - 30 + bob, 22, 15, main)
    cv.ellipse(cx, gy - 34 + bob, 15, 9, dark)
    # belly scales
    for i in range(4):
        cv.ellipse(cx + 4, gy - 26 + i * 3 + bob, 9 - i, 2, mix(main, acc, 0.25))
    # legs
    for dx in (-12, 4):
        cv.rect(cx + dx, gy - 16, 8, 16, dark)
        cv.rect(cx + dx - 3, gy - 4, 14, 4, main)
        for i in range(3):
            cv.set(cx + dx - 3 + i * 5, gy - 1, hexc("#f0e8d0"))
    # neck + head
    cv.rect(cx + 12, gy - 52 + bob, 12, 24, main)
    cv.rect(cx + 10, gy - 56 + bob, 22, 14, main)
    cv.rect(cx + 28, gy - 50 + bob, 14, 8, dark)
    cv.rect(cx + 36, gy - 49 + bob, 6, 3, hexc("#1a0a12"))
    glow_eyes(cv, cx + 24, gy - 53 + bob, acc, 4, 9)
    # horns
    cv.line(cx + 12, gy - 56 + bob, cx + 4, gy - 68 + bob, hexc("#e8d0a0"))
    cv.line(cx + 18, gy - 56 + bob, cx + 16, gy - 70 + bob, hexc("#e8d0a0"))
    # crown spikes
    for i in range(5):
        cv.line(cx - 12 + i * 6, gy - 42 + bob, cx - 10 + i * 6, gy - 50 + bob, acc)
    # fire / magic breath
    if f in (4, 5):
        for i in range(6):
            r = 5 - i * 0.6
            cv.ellipse(cx + 44 + i * 6, gy - 46 + bob + i, r, r * 0.7,
                       mix(acc, hexc("#ffffff"), 0.2 if i < 3 else 0))
    if f in (6, 7):
        for i in range(8):
            a = i * 0.8
            cv.set(cx + math.cos(a) * 28, gy - 34 + math.sin(a) * 20, hexc("#ffffff"))


BOSS_DRAW = {
    "gardiani_fushave": boss_guardian_farm,
    "zonja_hijeve": boss_shadow_lady,
    "perbindeshi_kenetes": boss_swamp_beast,
    "golemi_kristalor": boss_crystal_golem,
    "dragoi_akullit": boss_ice_dragon,
    "kujdestari_lashtë": boss_ancient_keeper,
    "mbreti_hirit": boss_ash_king,
    "gjiganti_stuhise": boss_storm_giant,
    "kucedra": boss_kucedra,
}

SIZES = {
    "gardiani_fushave": (48, 56, {"main": "#6a7a5a", "dark": "#3a4632", "accent": "#d8ff8a"}),
    "zonja_hijeve": (48, 56, {"main": "#4a3a62", "dark": "#241a34", "accent": "#c8a0ff"}),
    "perbindeshi_kenetes": (56, 48, {"main": "#5a7a3a", "dark": "#2e4222", "accent": "#d8e86a"}),
    "golemi_kristalor": (56, 56, {"main": "#4a5a9a", "dark": "#28305a", "accent": "#7fe8ff"}),
    "dragoi_akullit": (64, 48, {"main": "#8ac8e8", "dark": "#4a7a9a", "accent": "#e8f8ff"}),
    "kujdestari_lashtë": (56, 60, {"main": "#5a7a4a", "dark": "#2e4a2a", "accent": "#d8ff8a"}),
    "mbreti_hirit": (48, 56, {"main": "#c8b88a", "dark": "#8a7a5a", "accent": "#ffb86a"}),
    "gjiganti_stuhise": (64, 64, {"main": "#5a6a8a", "dark": "#2a3450", "accent": "#9fd8ff"}),
    "kucedra": (96, 72, {"main": "#8a3a4a", "dark": "#4a1a2a", "accent": "#ff8a5a"}),
}

KUCEDRA_PHASES = [
    {"main": "#8a3a4a", "dark": "#4a1a2a", "accent": "#ff8a5a"},
    {"main": "#5a3a8a", "dark": "#2a1a4a", "accent": "#c8a0ff"},
    {"main": "#3a2a3a", "dark": "#160f1e", "accent": "#ff5a5a"},
    {"main": "#d8c88a", "dark": "#8a7a4a", "accent": "#ffffff"},
]


def build_boss(bid):
    w, h, pal = SIZES[bid]
    frames = []
    for f in range(COLS):
        cv = Canvas(w, h)
        BOSS_DRAW[bid](cv, f, w, h, {k: hexc(v) for k, v in pal.items()})
        cv.outline(OUT)
        frames.append(cv)
    save_sheet(frames, COLS, w, h, os.path.join(ASSETS, "bosses", f"{bid}.png"))
    return {"id": bid, "frame_w": w, "frame_h": h, "frames": COLS,
            "anims": {"idle": [0, 2, 5], "attack": [2, 2, 7], "cast": [4, 2, 7],
                      "hurt": [6, 1, 8], "rage": [7, 1, 6]}}


def main():
    meta = {}
    for bid in SIZES:
        meta[bid] = build_boss(bid)
    # final boss phases: recolour the same silhouette
    for i, pal in enumerate(KUCEDRA_PHASES):
        w, h, _ = SIZES["kucedra"]
        frames = []
        for f in range(COLS):
            cv = Canvas(w, h)
            boss_kucedra(cv, f, w, h, {k: hexc(v) for k, v in pal.items()})
            cv.outline(OUT)
            frames.append(cv)
        save_sheet(frames, COLS, w, h, os.path.join(ASSETS, "bosses", f"kucedra_p{i}.png"))
    write_json(os.path.join(ASSETS, "bosses", "bosses.json"), meta)

    # preview
    total_w = 5 * 100
    total_h = 2 * 80
    sheet = Image.new("RGBA", (total_w, total_h), (20, 16, 26, 255))
    for i, bid in enumerate(SIZES):
        im = Image.open(os.path.join(ASSETS, "bosses", f"{bid}.png")).crop((0, 0, *SIZES[bid][:2]))
        sheet.alpha_composite(im, ((i % 5) * 100, (i // 5) * 80))
    sheet.resize((total_w * 2, total_h * 2), Image.NEAREST).save(
        os.path.join(ASSETS, "..", "documentation", "preview_bosses.png"))
    print("bosses written")


if __name__ == "__main__":
    main()
