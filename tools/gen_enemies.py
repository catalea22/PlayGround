"""Enemy sprites (32x32, 6 frames) + gameplay metadata."""
from __future__ import annotations

import math
import os
import random

from art_common import ASSETS, Canvas, hexc, mix, save_sheet, shade, write_json

FW = FH = 32
COLS = 6
OUT = hexc("#1c1524")
CX, GY = 16, 30


def E(cv, cx, cy, rx, ry, col):
    cv.ellipse(cx, cy, rx, ry, col)


def eyes(cv, cx, cy, col, glow=False, gap=4, w=2):
    for sx in (-gap // 2, gap // 2):
        cv.rect(cx + sx - 1, cy, w, 2, col)
    if glow:
        for sx in (-gap // 2, gap // 2):
            cv.set(cx + sx - 1, cy, mix(col, hexc("#ffffff"), 0.6))


def legs(cv, cx, gy, f, col, spread=5, n=2, h=5):
    phase = (f % 4)
    for i in range(n):
        dx = -spread + i * (spread * 2 // max(1, n - 1)) if n > 1 else 0
        swing = int(math.sin((phase + i) * 1.6) * 1.5)
        cv.rect(cx + dx - 1 + swing, gy - h, 2, h, col)


def draw_bat(cv, f, p):
    bob = int(math.sin(f * 1.1) * 1)
    cy = 17 + bob
    wing = [0, 1, 2, 1, 3, 1][f % 6]
    body = p["main"]
    for side in (-1, 1):
        for i in range(4):
            x0 = CX + side * (2 + i * 2)
            y0 = cy - 1 - i + wing
            cv.line(CX + side * 2, cy, x0, y0 - 3, p["dark"] if i % 2 else body)
            cv.line(CX + side * 2, cy + 1, x0, y0 + 2, p["dark"])
        cv.rect(CX + side * 13, cy - 3 + wing, 2, 4, body)
    E(cv, CX, cy, 4, 5, body)
    cv.rect(CX - 3, cy - 8, 2, 4, body)
    cv.rect(CX + 2, cy - 8, 2, 4, body)
    eyes(cv, CX, cy - 2, p["accent"], True, 4)
    cv.set(CX - 1, cy + 3, hexc("#fff8e0"))
    cv.set(CX + 1, cy + 3, hexc("#fff8e0"))


def draw_bird(cv, f, p):
    cy = 17 + int(math.sin(f) * 1)
    wing = [0, 3, 5, 3, 6, 2][f % 6]
    E(cv, CX, cy, 5, 4, p["main"])
    for side in (-1, 1):
        cv.line(CX + side * 3, cy, CX + side * (9 + wing), cy - 3 + wing, p["dark"])
        cv.line(CX + side * 3, cy + 1, CX + side * (8 + wing), cy + 3, p["main"])
    cv.line(CX + 4, cy - 2, CX + 9, cy - 3, p["accent"])
    cv.line(CX + 4, cy - 1, CX + 9, cy + 1, p["accent"])
    cv.rect(CX - 6, cy + 1, 4, 2, p["dark"])
    eyes(cv, CX + 1, cy - 2, hexc("#2a1a20"), False, 3)


def draw_spider(cv, f, p):
    cy = 20 + int(math.sin(f) * 1)
    for i in range(4):
        for side in (-1, 1):
            y = cy - 3 + i * 2
            k = 5 + (i % 2) * 2
            cv.line(CX + side * 4, y, CX + side * k, y - 5 + (i % 3), p["dark"])
            cv.line(CX + side * k, y - 5 + (i % 3), CX + side * (k + 4), y + 1, p["dark"])
    E(cv, CX, cy, 7, 6, p["main"])
    E(cv, CX, cy - 3, 5, 4, p["dark"])
    eyes(cv, CX, cy - 4, p["accent"], True, 6, 2)
    cv.rect(CX - 2, cy + 3, 4, 2, p["dark"])


def draw_scorpion(cv, f, p):
    cy = 23
    E(cv, CX - 1, cy, 8, 5, p["main"])
    for i in range(3):
        cv.rect(CX - 7 + i * 4, cy - 4, 3, 2, p["dark"])
    # claws
    for side in (-1, 1):
        cv.line(CX + side * 7, cy, CX + side * 12, cy - 3, p["main"])
        cv.rect(CX + side * 12 - 1, cy - 4, 3, 3, p["accent"] if side < 0 else p["main"])
    # tail
    for i in range(4):
        cv.rect(CX + 5 + i, cy - 5 - i * 3, 3, 4, p["dark"] if i % 2 else p["main"])
    cv.rect(CX + 9, cy - 17, 4, 4, p["accent"])
    cv.set(CX + 12, cy - 16, p["accent"])
    eyes(cv, CX - 3, cy - 2, hexc("#2a1a20"), False, 3)
    legs(cv, CX, GY, f, p["dark"], 8, 3, 4)


def draw_wolf(cv, f, p):
    bob = int(math.sin(f * 1.3))
    cy = 20 + bob
    body = p["main"]
    # legs
    for i, dx in enumerate((-7, -4, 4, 7)):
        swing = int(math.sin((f + i) * 1.7) * 2)
        cv.rect(CX + dx + swing, cy + 4, 3, GY - cy - 4, p["dark"] if i < 2 else body)
    E(cv, CX, cy, 10, 5, body)
    cv.rect(CX - 11, cy - 2, 4, 3, p["dark"])  # tail
    # head
    E(cv, CX + 8, cy - 4, 5, 4, body)
    cv.rect(CX + 9, cy - 2, 5, 3, body)
    cv.rect(CX + 11, cy - 3, 3, 2, p["dark"])
    cv.rect(CX + 8, cy - 9, 2, 3, p["dark"])
    cv.rect(CX + 5, cy - 9, 2, 3, p["dark"])
    eyes(cv, CX + 9, cy - 5, p["accent"], True, 4, 1)
    cv.set(CX + 14, cy - 1, hexc("#f0e8e0"))
    for i in range(3):
        cv.rect(CX - 4 + i * 4, cy - 5, 2, 2, p["accent"] if p.get("ice") else p["dark"])


def draw_golem(cv, f, p):
    bob = int(math.sin(f * 0.9))
    top = 8 + bob
    body = p["main"]
    # legs
    cv.rect(CX - 7, 24, 5, 6, p["dark"])
    cv.rect(CX + 2, 24, 5, 6, p["dark"])
    cv.rect(CX - 8, 27, 7, 3, body)
    cv.rect(CX + 1, 27, 7, 3, body)
    # torso
    cv.rect(CX - 8, top + 6, 16, 12, body)
    cv.rect(CX - 9, top + 8, 3, 8, p["dark"])
    cv.rect(CX + 6, top + 8, 3, 8, p["dark"])
    # head
    cv.rect(CX - 5, top - 2, 10, 9, body)
    cv.rect(CX - 5, top - 4, 10, 3, p["dark"])
    eyes(cv, CX, top + 2, p["accent"], True, 6, 2)
    # shoulder details
    if p.get("crystal"):
        for i, (dx, h) in enumerate(((-9, 7), (-5, 10), (4, 8), (8, 6))):
            cv.line(CX + dx, top + 6, CX + dx + (2 if i % 2 else -2), top + 6 - h, p["accent"])
            cv.line(CX + dx, top + 6, CX + dx + 2, top + 6 - h, mix(p["accent"], hexc("#ffffff"), 0.4))
    if p.get("snow"):
        cv.rect(CX - 6, top - 5, 12, 3, hexc("#f0f8ff"))
        cv.rect(CX - 9, top + 5, 4, 2, hexc("#f0f8ff"))
    if p.get("sand"):
        for i in range(4):
            cv.set(CX - 6 + i * 4, top + 7 + (i % 2), p["accent"])
    # arms swing
    arm = int(math.sin(f * 1.2) * 2)
    cv.rect(CX - 12, top + 8 + arm, 4, 11, p["dark"])
    cv.rect(CX + 8, top + 8 - arm, 4, 11, p["dark"])
    cv.rect(CX - 12, top + 18 + arm, 5, 4, body)
    cv.rect(CX + 7, top + 18 - arm, 5, 4, body)


def draw_ghost(cv, f, p):
    bob = int(math.sin(f * 0.9) * 2)
    cy = 15 + bob
    body = p["main"]
    E(cv, CX, cy, 8, 9, body)
    cv.rect(CX - 8, cy + 2, 16, 10, body)
    # wavy hem
    for i in range(5):
        x = CX - 8 + i * 4
        cv.rect(x, cy + 11, 3, 3 + (i % 2), body)
    # arms
    cv.ellipse(CX - 9, cy + 4, 3, 4, p["dark"])
    cv.ellipse(CX + 9, cy + 4, 3, 4, p["dark"])
    eyes(cv, CX, cy - 1, p["accent"], True, 6, 2)
    cv.rect(CX - 1, cy + 5, 3, 2, p["dark"])
    # translucent rim
    for x in range(CX - 7, CX + 8, 3):
        cv.set(x, cy - 8, mix(body, hexc("#ffffff"), 0.35))


def draw_shade(cv, f, p):
    bob = int(math.sin(f * 0.8) * 1)
    cy = 12 + bob
    body = p["main"]
    # cloak
    for i in range(12):
        w = 4 + i
        cv.rect(CX - w, cy + 4 + i, w * 2, 1, body)
    for i in range(5):
        cv.rect(CX - 7 + i * 3, cy + 16, 3, 5 + (i % 2) * 2, p["dark"])
    # hood
    E(cv, CX, cy, 7, 7, p["dark"])
    cv.rect(CX - 5, cy + 2, 10, 6, hexc("#0a0610"))
    eyes(cv, CX, cy, p["accent"], True, 6, 2)
    # claws
    cv.line(CX - 8, cy + 8, CX - 12, cy + 14, p["dark"])
    cv.line(CX + 8, cy + 8, CX + 12, cy + 14, p["dark"])
    cv.set(CX - 12, cy + 14, p["accent"])
    cv.set(CX + 12, cy + 14, p["accent"])


def draw_humanoid(cv, f, p):
    bob = int(math.sin(f * 1.2))
    top = 10 + bob
    body = p["main"]
    # legs
    for i, dx in enumerate((-4, 3)):
        swing = int(math.sin((f + i) * 1.8) * 1.5)
        cv.rect(CX + dx + swing, 22, 4, 8, p["dark"])
        cv.rect(CX + dx + swing - 1, 28, 6, 2, hexc("#241a24"))
    # torso
    cv.rect(CX - 6, top + 5, 12, 9, body)
    cv.rect(CX - 6, top + 5, 12, 2, p["dark"])
    # head
    cv.rect(CX - 4, top - 3, 8, 8, p.get("skin", body))
    if p.get("hood"):
        cv.rect(CX - 5, top - 5, 10, 5, p["dark"])
        cv.rect(CX - 5, top - 2, 2, 6, p["dark"])
        cv.rect(CX + 3, top - 2, 2, 6, p["dark"])
    if p.get("helmet"):
        cv.rect(CX - 5, top - 5, 10, 5, p["dark"])
        cv.rect(CX - 5, top - 1, 10, 2, p["dark"])
        cv.rect(CX - 1, top - 8, 2, 4, p["accent"])
    if p.get("bandage"):
        for i in range(3):
            cv.rect(CX - 4, top - 2 + i * 2, 8, 1, hexc("#e8e0d0"))
    eyes(cv, CX, top + 1, p["accent"], True, 5, 1)
    # arms
    arm = int(math.sin(f * 1.4) * 2)
    cv.rect(CX - 9, top + 6 + arm, 3, 8, p["dark"])
    cv.rect(CX + 6, top + 6 - arm, 3, 8, p["dark"])
    # weapon
    if p.get("sword"):
        cv.line(CX + 10, top + 12 - arm, CX + 15, top + 1 - arm, hexc("#c8d0e0"))
        cv.line(CX + 11, top + 12 - arm, CX + 15, top + 3 - arm, hexc("#8a94a8"))
        cv.rect(CX + 8, top + 11 - arm, 5, 2, p["accent"])
    if p.get("staff"):
        cv.line(CX + 10, top + 14 - arm, CX + 13, top - 6 - arm, hexc("#6a4a32"))
        cv.ellipse(CX + 13, top - 7 - arm, 2.4, 2.4, p["accent"])
    if p.get("bow"):
        for i in range(6):
            cv.set(CX + 11, top + 2 + i * 2, hexc("#8a6a42"))
        cv.line(CX + 11, top + 2, CX + 13, top + 7, hexc("#e8e0c8"))
        cv.line(CX + 13, top + 7, CX + 11, top + 12, hexc("#e8e0c8"))


def draw_plant(cv, f, p):
    bob = int(math.sin(f * 0.9) * 1)
    cv.rect(CX - 2, 18, 4, 12, p["dark"])
    for side in (-1, 1):
        cv.line(CX + side * 2, 22, CX + side * 9, 18, p["main"])
        cv.ellipse(CX + side * 9, 18, 3, 2, p["main"])
    # head
    cy = 12 + bob
    E(cv, CX, cy, 8, 7, p["main"])
    if p.get("trap"):
        cv.rect(CX - 7, cy + 1, 14, 5, hexc("#3a1020"))
        for i in range(4):
            cv.line(CX - 6 + i * 4, cy + 1, CX - 4 + i * 4, cy + 5, hexc("#fff0e0"))
        cv.ellipse(CX, cy - 6, 8, 4, p["dark"])
    eyes(cv, CX, cy - 2, p["accent"], True, 6, 2)
    for i in range(3):
        cv.set(CX - 5 + i * 4, cy + 2, p["accent"])


def draw_snake(cv, f, p):
    bob = int(math.sin(f * 1.4) * 1)
    pts = []
    for i in range(8):
        x = CX - 10 + i * 3
        y = 26 - math.sin(i * 0.8 + f * 0.8) * 4
        pts.append((x, y))
    for i, (x, y) in enumerate(pts):
        cv.ellipse(x, y, 3, 3, p["main"] if i % 2 else p["dark"])
    hx, hy = pts[-1]
    E(cv, hx + 2, hy - 4 + bob, 4, 4, p["main"])
    eyes(cv, hx + 2, hy - 5 + bob, p["accent"], True, 4, 1)
    cv.line(hx + 5, hy - 2 + bob, hx + 8, hy - 1 + bob, p["accent"])


def draw_doll(cv, f, p):
    bob = int(math.sin(f) * 1)
    cy = 14 + bob
    cv.rect(CX - 4, cy + 4, 8, 9, p["main"])
    cv.rect(CX - 6, cy + 12, 12, 4, p["dark"])
    cv.rect(CX - 3, cy - 4, 6, 8, hexc("#f0d8c0"))
    cv.rect(CX - 4, cy - 5, 8, 4, p["dark"])
    for i in range(2):
        cv.set(CX - 2 + i * 3, cy, hexc("#2a1a20"))
        cv.set(CX - 2 + i * 3, cy + 3, hexc("#b04050"))
    cv.line(CX - 2, cy - 9, CX - 2, cy - 5, hexc("#c8c0d0"))
    cv.line(CX + 2, cy - 9, CX + 2, cy - 5, hexc("#c8c0d0"))
    cv.line(CX - 6, cy + 5, CX - 10, cy + 10, p["dark"])
    cv.line(CX + 6, cy + 5, CX + 10, cy + 10, p["dark"])
    cv.set(CX + 3, cy + 6, p["accent"])


def draw_root(cv, f, p):
    base = 30
    for i in range(4):
        x = CX - 9 + i * 6
        h = 10 + (i % 2) * 6 + int(math.sin(f + i) * 2)
        cv.rect(x - 2, base - h, 4, h, p["main"] if i % 2 else p["dark"])
        cv.line(x, base - h, x - 4, base - h - 4, p["accent"])
        cv.line(x, base - h, x + 4, base - h - 3, p["accent"])
    E(cv, CX, base - 6, 11, 5, p["dark"])
    eyes(cv, CX, base - 12, p["accent"], True, 6, 2)


def draw_elemental(cv, f, p):
    bob = int(math.sin(f * 1.6) * 2)
    cy = 16 + bob
    E(cv, CX, cy, 8, 9, p["main"])
    E(cv, CX, cy, 5, 6, mix(p["main"], hexc("#ffffff"), 0.4))
    eyes(cv, CX, cy - 1, p["accent"], True, 6, 2)
    for i in range(5):
        a = f * 0.9 + i * 1.3
        x1 = CX + math.cos(a) * 8
        y1 = cy + math.sin(a) * 9
        x2 = CX + math.cos(a + 0.6) * 13
        y2 = cy + math.sin(a + 0.6) * 13
        cv.line(x1, y1, x2, y2, p["accent"])
    # orbiting sparks
    for i in range(3):
        a = f * 1.2 + i * 2.1
        cv.set(CX + math.cos(a) * 12, cy + math.sin(a) * 12, hexc("#ffffff"))


def draw_guardian(cv, f, p):
    bob = int(math.sin(f * 0.7))
    top = 7 + bob
    cv.rect(CX - 8, 22, 6, 8, p["dark"])
    cv.rect(CX + 2, 22, 6, 8, p["dark"])
    cv.rect(CX - 9, top + 6, 18, 12, p["main"])
    cv.rect(CX - 7, top - 2, 14, 9, p["main"])
    cv.rect(CX - 8, top - 5, 16, 4, p["dark"])
    eyes(cv, CX, top + 2, p["accent"], True, 8, 2)
    # shield
    cv.rect(CX - 15, top + 6, 6, 12, p["dark"])
    cv.rect(CX - 14, top + 7, 4, 10, p["main"])
    cv.rect(CX - 13, top + 10, 2, 4, p["accent"])
    # spear
    cv.line(CX + 12, top + 16, CX + 12, top - 8, hexc("#8a7a5a"))
    cv.line(CX + 12, top - 8, CX + 14, top - 3, hexc("#d8e0f0"))
    cv.line(CX + 12, top - 8, CX + 10, top - 3, hexc("#d8e0f0"))
    cv.rect(CX + 10, top + 6, 4, 2, p["accent"])


def draw_gargoyle(cv, f, p):
    bob = int(math.sin(f) * 1)
    cy = 19 + bob
    for side in (-1, 1):
        wing = 2 + (f % 3)
        cv.line(CX + side * 3, cy - 3, CX + side * (10 + wing), cy - 8, p["dark"])
        cv.line(CX + side * (10 + wing), cy - 8, CX + side * (12 + wing), cy + 2, p["dark"])
        cv.line(CX + side * 3, cy, CX + side * (9 + wing), cy + 3, p["dark"])
    E(cv, CX, cy, 6, 7, p["main"])
    E(cv, CX, cy - 6, 4, 4, p["main"])
    cv.rect(CX - 4, cy - 10, 2, 3, p["dark"])
    cv.rect(CX + 2, cy - 10, 2, 3, p["dark"])
    eyes(cv, CX, cy - 7, p["accent"], True, 5, 1)
    cv.rect(CX - 3, cy + 4, 6, 3, p["dark"])
    for i in range(3):
        cv.set(CX - 2 + i * 2, cy + 7, hexc("#f0e8d0"))


def draw_crow(cv, f, p):
    cy = 16 + int(math.sin(f * 1.2))
    wing = [0, 4, 7, 4, 8, 2][f % 6]
    E(cv, CX, cy, 5, 5, p["main"])
    cv.line(CX - 4, cy - 2, CX - 10 - wing, cy - 6, p["dark"])
    cv.line(CX - 4, cy + 1, CX - 9 - wing, cy + 3, p["dark"])
    cv.line(CX + 4, cy - 2, CX + 9 + wing, cy - 5, p["dark"])
    cv.line(CX + 4, cy + 1, CX + 8 + wing, cy + 4, p["dark"])
    cv.rect(CX + 4, cy - 2, 4, 2, p["accent"])
    eyes(cv, CX + 1, cy - 3, hexc("#ff5a5a"), True, 3, 1)


def draw_mushroom(cv, f, p):
    bob = int(math.sin(f * 0.8))
    cv.rect(CX - 3, 20 + bob, 6, 9, hexc("#e8dcc0"))
    E(cv, CX, 18 + bob, 11, 7, p["main"])
    E(cv, CX, 16 + bob, 9, 5, mix(p["main"], hexc("#ffffff"), 0.15))
    for x, y, r in ((-6, 17, 2), (-1, 14, 1.6), (5, 18, 2), (2, 20, 1.4)):
        E(cv, CX + x, y + bob, r, r, p["accent"])
    eyes(cv, CX, 22 + bob, hexc("#2a1a20"), False, 5, 1)
    cv.hline(CX - 2, 26 + bob, 4, hexc("#8a5a4a"))


def draw_slime(cv, f, p):
    bob = int(math.sin(f * 1.2))
    w = 10 + (f % 3) * 0.6
    E(cv, CX, 25 + bob, w, 6, p["main"])
    E(cv, CX, 22 + bob, w * 0.8, 4, mix(p["main"], hexc("#ffffff"), 0.25))
    E(cv, CX - 4, 23 + bob, 2, 2, hexc("#ffffff"))
    eyes(cv, CX, 23 + bob, hexc("#2a1a20"), False, 6, 1)
    cv.hline(CX - 2, 27 + bob, 4, hexc("#3a2030"))


def draw_frog(cv, f, p):
    bob = int(math.sin(f * 1.4))
    E(cv, CX, 24 + bob, 10, 6, p["main"])
    for side in (-1, 1):
        E(cv, CX + side * 6, 18 + bob, 3.4, 3.4, p["main"])
        E(cv, CX + side * 6, 18 + bob, 2, 2, hexc("#fff8e0"))
        cv.rect(CX + side * 6 - 1, 18 + bob, 2, 2, hexc("#2a1a20"))
    cv.hline(CX - 3, 25 + bob, 6, hexc("#3a2030"))
    for side in (-1, 1):
        cv.rect(CX + side * 8 - 1, 26, 3, 4, p["dark"])


def draw_beetle(cv, f, p):
    bob = int(math.sin(f * 1.3))
    E(cv, CX, 22 + bob, 10, 7, p["main"])
    E(cv, CX, 21 + bob, 8, 5, p["dark"])
    cv.line(CX, 16 + bob, CX, 27 + bob, p["accent"])
    cv.rect(CX - 9, 24, 18, 2, p["accent"])
    for i in range(3):
        cv.set(CX - 5 + i * 4, 19 + bob, p["accent"])
    eyes(cv, CX, 17 + bob, hexc("#2a1a20"), False, 6, 1)
    for i, dx in enumerate((-6, -2, 4, 8)):
        cv.rect(CX + dx, 27, 2, 3, hexc("#241a24"))


def draw_bee(cv, f, p):
    cy = 18 + int(math.sin(f * 1.6) * 2)
    E(cv, CX, cy, 6, 4, p["main"])
    for i in range(3):
        cv.rect(CX - 5 + i * 4, cy - 3, 2, 6, p["dark"])
    E(cv, CX, cy - 5, 4, 3, p["main"])
    eyes(cv, CX + 1, cy - 6, hexc("#2a1a20"), False, 4, 1)
    wing = [2, 5, 2, 5, 2, 5][f % 6]
    for side in (-1, 1):
        cv.ellipse(CX + side * 5, cy - 6 - wing // 2, 4, 2.4, mix(hexc("#e8f8ff"), p["main"], 0.2))
    cv.line(CX + 6, cy, CX + 9, cy - 2, p["accent"])


def draw_mage(cv, f, p):
    bob = int(math.sin(f) * 1)
    top = 10 + bob
    for i in range(10):
        w = 4 + i // 2
        cv.rect(CX - w, top + 6 + i, w * 2, 1, p["main"] if i % 2 else p["dark"])
    E(cv, CX, top + 1, 5, 5, p["dark"])
    cv.rect(CX - 5, top + 2, 10, 5, hexc("#0e0a14"))
    eyes(cv, CX, top + 3, p["accent"], True, 5, 1)
    cv.line(CX + 8, top + 12, CX + 11, top - 6, hexc("#5a4a32"))
    E(cv, CX + 11, top - 7, 2.6, 2.6, p["accent"])
    cv.rect(CX - 5, top + 7, 10, 2, p["accent"])


def draw_orb(cv, f, p):
    cy = 16 + int(math.sin(f * 1.3) * 2)
    E(cv, CX, cy, 9, 9, p["main"])
    E(cv, CX, cy, 6, 6, p["dark"])
    E(cv, CX, cy, 3, 3, p["accent"])
    for i in range(4):
        a = f + i * 1.57
        cv.line(CX + math.cos(a) * 9, cy + math.sin(a) * 9,
                CX + math.cos(a) * 12, cy + math.sin(a) * 12, p["accent"])


PLANS = {
    "bat": draw_bat, "bird": draw_bird, "spider": draw_spider,
    "scorpion": draw_scorpion, "wolf": draw_wolf, "golem": draw_golem,
    "ghost": draw_ghost, "shade": draw_shade, "humanoid": draw_humanoid,
    "plant": draw_plant, "snake": draw_snake, "doll": draw_doll,
    "root": draw_root, "elemental": draw_elemental, "guardian": draw_guardian,
    "gargoyle": draw_gargoyle, "crow": draw_crow, "mushroom": draw_mushroom,
    "slime": draw_slime, "frog": draw_frog, "beetle": draw_beetle,
    "bee": draw_bee, "mage": draw_mage, "orb": draw_orb,
}


def pal(main, dark, accent):
    return {"main": hexc(main), "dark": hexc(dark), "accent": hexc(accent)}


# id: (world, Albanian name, plan, palette, behaviour, hp, speed, dmg, extra)
ENEMIES = {
    "kerpudha": ("forest", "Kërpudha Helmuese", "mushroom", pal("#c0605a", "#7a3a44", "#f0e0b8"), "shooter", 3, 22, 1, {"proj": "spore"}),
    "lakuriqi": ("forest", "Lakuriqi i Natës", "bat", pal("#5a4a78", "#382c4e", "#ffd86a"), "flyer", 2, 46, 1, {}),
    "merimanga": ("forest", "Merimanga e Pyllit", "spider", pal("#6a4a3a", "#3a2822", "#e8c05a"), "ambusher", 3, 30, 1, {"proj": "web"}),
    "ujku": ("forest", "Ujku i Hijeve", "wolf", pal("#5a5a68", "#33333e", "#ffe08a"), "charger", 4, 62, 1, {}),
    "goblini": ("forest", "Goblini i Pyllit", "humanoid", pal("#6a8a4a", "#3a4a2a", "#e8d06a"), "shooter", 4, 34, 1, {"proj": "rock"}),
    "bleta": ("meadow", "Bleta Luftëtare", "bee", pal("#e8c05a", "#4a3a20", "#3a2a20"), "flyer", 2, 58, 1, {}),
    "brumbulli": ("meadow", "Brumbulli i Blinduar", "beetle", pal("#4a5a8a", "#2a3450", "#8fd8ff"), "armored", 6, 24, 2, {}),
    "bima": ("meadow", "Bima Kërcyese", "plant", pal("#5a9a4a", "#356a32", "#ffd86a"), "jumper", 4, 26, 1, {}),
    "golemi_barit": ("meadow", "Golemi i Barit", "golem", pal("#6a7a4a", "#3f4c2e", "#c8e88a"), "walker", 9, 18, 2, {"heavy": True}),
    "fantazma": ("moon", "Fantazma e Argjendtë", "ghost", pal("#c8d8f0", "#8a9ab8", "#9fe8ff"), "ghost", 4, 30, 1, {}),
    "hija": ("moon", "Hija Endacake", "shade", pal("#3a3352", "#1f1a30", "#c8a0ff"), "teleporter", 4, 40, 1, {}),
    "korbi": ("moon", "Korbi Magjik", "crow", pal("#2f2a44", "#1a1628", "#e8c05a"), "flyer", 3, 64, 1, {}),
    "kukulla": ("moon", "Kukulla e Mallkuar", "doll", pal("#a86a8a", "#5a3a50", "#ffe08a"), "summoner", 5, 18, 1, {}),
    "bretkosa": ("swamp", "Bretkosa Helmuese", "frog", pal("#6a9a4a", "#3a5a2a", "#d8e86a"), "shooter", 4, 30, 1, {"proj": "poison"}),
    "gjarpri": ("swamp", "Gjarpri i Kënetës", "snake", pal("#5a7a4a", "#33482a", "#e8d06a"), "ambusher", 4, 40, 1, {}),
    "bima_kapese": ("swamp", "Bima Kapëse", "plant", pal("#8a5a6a", "#4a2a38", "#ff8aa0"), "static", 6, 0, 2, {"trap": True}),
    "balta": ("swamp", "Krijesa e Baltës", "slime", pal("#6a6a3a", "#3a3a20", "#c8d06a"), "splitter", 4, 22, 1, {}),
    "golem_kristal": ("crystal", "Golemi i Kristaltë", "golem", pal("#4a5a8a", "#2a3450", "#7fe8ff"), "armored", 8, 20, 2, {"crystal": True}),
    "lakuriqi_kristal": ("crystal", "Lakuriqi Kristalor", "bat", pal("#4a6a9a", "#283a5a", "#bff4ff"), "flyer", 3, 54, 1, {}),
    "merimanga_minerale": ("crystal", "Merimanga Minerale", "spider", pal("#5a5a8a", "#2a2a4a", "#9fe8ff"), "shooter", 4, 26, 1, {"proj": "crystal"}),
    "fantazma_shpelle": ("crystal", "Fantazma e Shpellës", "ghost", pal("#7a8ac8", "#4a5580", "#c8f0ff"), "ghost", 5, 28, 1, {}),
    "ujku_akullit": ("snow", "Ujku i Akullit", "wolf", pal("#8ab8d8", "#4a6a8a", "#e8f8ff"), "charger", 5, 68, 1, {"ice": True}),
    "golemi_bore": ("snow", "Golemi i Borës", "golem", pal("#a8c8d8", "#6a8a9a", "#ffffff"), "shooter", 9, 16, 2, {"snow": True, "proj": "snow"}),
    "zogu_stuhise": ("snow", "Zogu i Stuhisë", "bird", pal("#7a9ab8", "#3a5a78", "#ffe08a"), "flyer", 4, 70, 1, {}),
    "magjistari_ngrire": ("snow", "Magjistari i Ngrirë", "mage", pal("#8ac8e8", "#3a6a8a", "#dff8ff"), "shooter", 5, 24, 1, {"proj": "ice"}),
    "rrenja": ("ancient", "Rrënja Gllabëruese", "root", pal("#5a7a3a", "#33482a", "#c8e86a"), "ambusher", 6, 0, 2, {}),
    "shpirti": ("ancient", "Shpirti i Pemës", "ghost", pal("#8ac86a", "#4a7a3a", "#e8ffa0"), "summoner", 6, 26, 1, {}),
    "gjarpri_gjelber": ("ancient", "Gjarpri i Gjelbër", "snake", pal("#4a8a3a", "#2a4a22", "#d8f06a"), "ambusher", 5, 44, 1, {}),
    "gardiani_lashtë": ("ancient", "Gardiani i Lashtë", "guardian", pal("#6a6a4a", "#3a3a2a", "#e8d06a"), "armored", 12, 20, 2, {}),
    "akrepi": ("desert", "Akrepi i Hirit", "scorpion", pal("#a86a4a", "#5a3428", "#ffd86a"), "charger", 5, 40, 1, {"poison": True}),
    "gjarpri_rere": ("desert", "Gjarpri i Rërës", "snake", pal("#c8a05a", "#7a5a32", "#ffe8a0"), "ambusher", 5, 46, 1, {}),
    "mumja": ("desert", "Mumja e Lashtë", "humanoid", pal("#c8b88a", "#7a6a4a", "#8fe8ff"), "shooter", 6, 22, 1, {"bandage": True, "proj": "curse"}),
    "golemi_rere": ("desert", "Golemi i Rërës", "golem", pal("#c8a05a", "#7a5a32", "#ffe08a"), "walker", 10, 18, 2, {"sand": True, "heavy": True}),
    "elementali": ("storm", "Elementali i Rrufesë", "elemental", pal("#6a8ac8", "#2a3a6a", "#bff4ff"), "teleporter", 6, 50, 1, {}),
    "harpia": ("storm", "Harpia e Stuhisë", "bird", pal("#7a6a9a", "#3a2a5a", "#ffe08a"), "flyer", 5, 74, 1, {}),
    "golemi_eres": ("storm", "Golemi i Erës", "golem", pal("#8a9ab8", "#4a5a78", "#dff8ff"), "walker", 11, 16, 2, {"heavy": True}),
    "hija_stuhise": ("storm", "Hija e Stuhisë", "shade", pal("#3a3a5a", "#1a1a2e", "#9fd8ff"), "teleporter", 6, 46, 1, {}),
    "kaloresi": ("castle", "Kalorësi i Errësirës", "humanoid", pal("#4a3a52", "#241a2e", "#ff8a6a"), "charger", 8, 40, 2, {"helmet": True, "sword": True}),
    "magjistari": ("castle", "Magjistari i Kuçedrës", "mage", pal("#5a2a4a", "#2a1226", "#ff8aa0"), "shooter", 7, 22, 1, {"proj": "shadow"}),
    "gargojla": ("castle", "Gargojla", "gargoyle", pal("#5a5a68", "#2a2a34", "#ff9a6a"), "flyer", 7, 42, 2, {}),
    "gjuetari": ("castle", "Gjuetari i Shpirtrave", "humanoid", pal("#3a2a4a", "#1a1226", "#9fd8ff"), "shooter", 8, 30, 2, {"hood": True, "bow": True, "proj": "arrow"}),
    "gardiani_fronit": ("castle", "Gardiani i Fronit", "guardian", pal("#4a3a4a", "#221a24", "#ff6a5a"), "armored", 16, 18, 3, {}),
}

BOSSES = {
    "gardiani_fushave": ("Gardiani i Fushave", 48, 56, 10),
    "zonja_hijeve": ("Zonja e Hijeve", 48, 56, 12),
    "perbindeshi_kenetes": ("Përbindëshi i Kënetës", 56, 48, 12),
    "golemi_kristalor": ("Golemi Kristalor", 56, 56, 14),
    "dragoi_akullit": ("Dragoi i Akullit", 64, 48, 14),
    "kujdestari_lashtë": ("Kujdestari i Lashtë", 56, 60, 16),
    "mbreti_hirit": ("Mbreti i Hirit", 48, 56, 16),
    "gjiganti_stuhise": ("Gjiganti i Stuhisë", 64, 64, 18),
    "kucedra": ("Kuçedra", 96, 72, 30),
}


def build_enemy(eid, cfg):
    world, name, plan, palette, beh, hp, speed, dmg, extra = cfg
    frames = []
    for f in range(COLS):
        cv = Canvas(FW, FH)
        draw = PLANS[plan]
        draw(cv, f, {**palette, **extra})
        cv.outline(OUT)
        frames.append(cv)
    path = os.path.join(ASSETS, "enemies", f"{eid}.png")
    save_sheet(frames, COLS, FW, FH, path)
    return {"id": eid, "world": world, "name": name, "plan": plan,
            "behavior": beh, "hp": hp, "speed": speed, "damage": dmg,
            "extra": extra, "frames": COLS, "frame_w": FW, "frame_h": FH,
            "anims": {"idle": [0, 2, 5], "move": [2, 2, 9], "attack": [4, 2, 8]}}


def main():
    meta = {}
    for eid, cfg in ENEMIES.items():
        meta[eid] = build_enemy(eid, cfg)
    write_json(os.path.join(ASSETS, "enemies", "enemies.json"), meta)

    # contact sheet
    from PIL import Image
    cols = 7
    rows = math.ceil(len(ENEMIES) / cols)
    sheet = Image.new("RGBA", (cols * FW, rows * FH), (26, 22, 34, 255))
    for i, eid in enumerate(ENEMIES):
        im = Image.open(os.path.join(ASSETS, "enemies", f"{eid}.png")).crop((0, 0, FW, FH))
        sheet.alpha_composite(im, ((i % cols) * FW, (i // cols) * FH))
    sheet = sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST)
    sheet.save(os.path.join(ASSETS, "..", "documentation", "preview_enemies.png"))
    print("enemies written:", len(ENEMIES))


if __name__ == "__main__":
    main()
