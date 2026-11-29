"""Portraits, NPC sprites and UI icons."""
from __future__ import annotations

import math
import os

from art_common import ASSETS, Canvas, hexc, mix, save_sheet, shade, write_json

OUT = hexc("#1c1424")

# ------------------------------------------------------------------ portraits

SKIN = hexc("#f4cba3")
SKIN_D = hexc("#dda27c")
EYE = hexc("#2a2140")
WHITE = hexc("#fff8f0")


def portrait_base(cv, skin=SKIN, skin_d=SKIN_D, outfit="#5b9e6a", outfit_d="#3d7550"):
    o, od = hexc(outfit), hexc(outfit_d)
    # shoulders
    cv.rect(4, 38, 40, 10, o)
    cv.rect(4, 38, 40, 2, mix(o, hexc("#ffffff"), 0.2))
    cv.rect(18, 34, 12, 6, skin_d)
    cv.rect(19, 34, 10, 5, skin)
    # head
    cv.ellipse(24, 22, 12, 13, skin)
    cv.rect(14, 30, 20, 5, skin)
    cv.set(12, 24, skin_d)
    cv.set(35, 24, skin_d)
    cv.set(13, 28, skin_d)
    cv.set(34, 28, skin_d)
    # ears
    cv.ellipse(12, 23, 2, 3, skin)
    cv.ellipse(36, 23, 2, 3, skin)
    cv.set(12, 23, skin_d)
    cv.set(36, 23, skin_d)


def p_eyes(cv, expr, eye_col="#3a6a4a", cx=24, cy=24, gap=8):
    eye_col = hexc(eye_col) if isinstance(eye_col, str) else eye_col
    lash = hexc("#3a2a30")
    if expr == "happy":
        for sx in (-gap, gap):
            cv.set(cx + sx - 2, cy + 1, EYE)
            cv.set(cx + sx - 1, cy, EYE)
            cv.set(cx + sx, cy, EYE)
            cv.set(cx + sx + 1, cy + 1, EYE)
            cv.set(cx + sx + 2, cy + 1, EYE)
        return
    for sx in (-gap, gap):
        if expr == "angry":
            cv.rect(cx + sx - 2, cy - 1, 5, 4, WHITE)
            cv.rect(cx + sx - 1, cy, 3, 3, EYE)
            cv.set(cx + sx - 1, cy, eye_col)
            cv.set(cx + sx + 1, cy + 1, WHITE)
            cv.hline(cx + sx - 2, cy - 2, 5, lash)
        elif expr == "sad":
            cv.rect(cx + sx - 2, cy - 1, 5, 5, WHITE)
            cv.rect(cx + sx - 1, cy + 1, 3, 3, EYE)
            cv.set(cx + sx - 1, cy + 1, eye_col)
            cv.set(cx + sx + 1, cy + 2, WHITE)
            cv.hline(cx + sx - 2, cy - 2, 5, lash)
            cv.set(cx + sx - 2, cy + 1, lash)
        elif expr == "worried":
            cv.rect(cx + sx - 2, cy - 2, 5, 6, WHITE)
            cv.rect(cx + sx - 1, cy, 3, 4, EYE)
            cv.set(cx + sx - 1, cy, eye_col)
            cv.set(cx + sx + 1, cy + 1, WHITE)
            cv.hline(cx + sx - 2, cy - 3, 5, lash)
        else:
            cv.rect(cx + sx - 2, cy - 1, 5, 5, WHITE)
            cv.rect(cx + sx - 1, cy, 3, 4, EYE)
            cv.set(cx + sx - 1, cy, eye_col)
            cv.set(cx + sx + 1, cy + 1, WHITE)
            cv.hline(cx + sx - 2, cy - 2, 5, lash)
    if expr == "sad":
        cv.set(cx - gap - 2, cy + 5, hexc("#9fd8ff"))
        cv.set(cx - gap - 2, cy + 6, hexc("#9fd8ff"))


def p_brows(cv, expr, col, cx=24, cy=17, gap=8):
    for sx in (-gap, gap):
        if expr == "angry":
            cv.line(cx + sx - 3, cy - 1, cx + sx + 2, cy + 2, col, 2)
        elif expr == "sad":
            cv.line(cx + sx - 3, cy + 2, cx + sx + 2, cy - 1, col, 2)
        elif expr == "worried":
            cv.line(cx + sx - 3, cy - 1, cx + sx + 2, cy - 2, col, 2)
        else:
            cv.line(cx + sx - 3, cy, cx + sx + 2, cy, col, 2)


def p_mouth(cv, expr, cx=24, cy=33):
    lip = hexc("#a9525c")
    if expr == "happy":
        cv.hline(cx - 3, cy, 7, lip)
        cv.hline(cx - 2, cy + 1, 5, hexc("#7a3038"))
        cv.hline(cx - 1, cy + 2, 3, hexc("#e08a8a"))
        cv.set(cx - 4, cy - 1, lip)
        cv.set(cx + 4, cy - 1, lip)
    elif expr == "sad":
        cv.set(cx - 3, cy + 2, lip)
        cv.hline(cx - 2, cy + 1, 5, lip)
        cv.set(cx + 3, cy + 2, lip)
    elif expr == "angry":
        cv.rect(cx - 3, cy + 1, 7, 2, lip)
        for i in range(3):
            cv.set(cx - 2 + i * 3, cy + 1, hexc("#f0e8d0"))
    elif expr == "worried":
        cv.ellipse(cx, cy + 1, 2, 2, hexc("#7a3038"))
    elif expr == "surprised":
        cv.ellipse(cx, cy + 1, 2.5, 3, hexc("#7a3038"))
        cv.ellipse(cx, cy + 2, 1.5, 1.5, hexc("#c07070"))
    else:
        cv.hline(cx - 2, cy + 1, 5, lip)
        cv.set(cx + 2, cy, lip)


def portrait_elara(expr="neutral", variant="elara"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#5b9e6a", outfit_d="#3d7550")
    # neck scarf
    cv.rect(18, 35, 12, 3, hexc("#e8c05a"))
    cv.rect(20, 35, 8, 2, hexc("#f4d77e"))
    hair = hexc("#8a5433")
    hair_d = hexc("#5d3420")
    hair_l = hexc("#c98a5e")
    # hair back
    cv.ellipse(24, 18, 14, 14, hair)
    cv.rect(9, 18, 30, 18, hair)
    cv.rect(10, 34, 4, 6, hair_d)
    cv.rect(34, 34, 4, 6, hair_d)
    # face opening
    cv.ellipse(24, 23, 11, 12, SKIN)
    cv.rect(14, 30, 20, 5, SKIN)
    # fringe
    cv.ellipse(24, 10, 12, 5, hair)
    cv.rect(12, 6, 24, 5, hair)
    cv.set(12, 14, hair)
    cv.set(16, 15, hair)
    cv.set(33, 14, hair)
    cv.set(29, 15, hair)
    cv.set(18, 14, hair_d)
    cv.set(28, 14, hair_d)
    cv.hline(15, 8, 14, hair_l)
    # side locks
    cv.rect(10, 16, 4, 18, hair)
    cv.rect(34, 16, 4, 18, hair)
    cv.rect(11, 30, 3, 5, hair_d)
    cv.rect(34, 30, 3, 5, hair_d)
    p_brows(cv, expr, hair_d)
    p_eyes(cv, expr, "#3a7a52")
    p_mouth(cv, expr)
    # blush
    cv.set(16, 29, hexc("#e8968f"))
    cv.set(31, 29, hexc("#e8968f"))
    # earring
    cv.set(11, 27, hexc("#e8c05a"))
    return cv


def portrait_melissa(expr="neutral"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#7a5aa8", outfit_d="#4a3468")
    cv.rect(18, 35, 12, 3, hexc("#c8a0e8"))
    hair = hexc("#7a4a2a")
    hair_d = hexc("#4f2c18")
    hair_l = hexc("#b57a4a")
    cv.ellipse(24, 17, 15, 15, hair)
    cv.rect(8, 18, 32, 26, hair)
    for i in range(4):
        cv.rect(9 + i, 38 + i, 6, 6 - i, hair_d)
        cv.rect(33 - i, 38 + i, 6, 6 - i, hair_d)
    cv.ellipse(24, 23, 11, 12, SKIN)
    cv.rect(14, 30, 20, 5, SKIN)
    cv.ellipse(24, 10, 12, 5, hair)
    cv.rect(12, 6, 24, 5, hair)
    cv.set(15, 14, hair)
    cv.set(33, 14, hair)
    cv.set(19, 14, hair_d)
    cv.set(29, 14, hair_d)
    cv.hline(15, 8, 14, hair_l)
    cv.rect(10, 16, 4, 22, hair)
    cv.rect(34, 16, 4, 22, hair)
    # moon pendant
    cv.ellipse(24, 40, 2.4, 2.4, hexc("#d8f4ff"))
    cv.set(23, 39, hexc("#ffffff"))
    p_brows(cv, expr, hair_d)
    p_eyes(cv, expr, "#4a7aa8")
    p_mouth(cv, expr)
    cv.set(16, 29, hexc("#e8968f"))
    cv.set(31, 29, hexc("#e8968f"))
    # hair clasp
    cv.rect(33, 16, 3, 3, hexc("#8fe3f0"))
    return cv


def portrait_elder(expr="neutral"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#6a6a4a", outfit_d="#44442e")
    hair = hexc("#d8d8d0")
    hair_d = hexc("#9a9a92")
    cv.ellipse(24, 16, 13, 13, hair)
    cv.rect(11, 16, 26, 12, hair)
    cv.ellipse(24, 22, 11, 12, SKIN)
    # beard
    cv.ellipse(24, 36, 9, 10, hair)
    cv.rect(18, 34, 12, 6, hair)
    for i in range(4):
        cv.line(20 + i * 2, 34, 19 + i * 2, 43, hair_d)
    # wrinkles
    cv.line(17, 25, 20, 25, SKIN_D)
    cv.line(29, 25, 32, 25, SKIN_D)
    p_brows(cv, expr, hair_d)
    p_eyes(cv, expr, "#4a6a4a")
    cv.hline(22, 32, 4, hexc("#8a6a6a"))
    # moustache
    cv.rect(20, 31, 8, 2, hair)
    return cv


def portrait_merchant(expr="happy"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#8a4a4a", outfit_d="#5a2e2e")
    cv.rect(18, 35, 12, 3, hexc("#e8c05a"))
    hair = hexc("#4a3020")
    hair_d = hexc("#2e1c12")
    cv.ellipse(24, 13, 12, 8, hair)
    cv.rect(12, 10, 24, 8, hair)
    cv.ellipse(24, 22, 11, 12, SKIN)
    cv.rect(14, 30, 20, 5, SKIN)
    # moustache
    cv.rect(18, 31, 12, 2, hair)
    cv.set(17, 30, hair)
    cv.set(30, 30, hair)
    p_brows(cv, expr, hair_d)
    p_eyes(cv, expr, "#5a4a2a")
    p_mouth(cv, "happy")
    # hat
    cv.rect(12, 6, 24, 3, hexc("#6a3a3a"))
    cv.rect(16, 1, 16, 6, hexc("#8a4a4a"))
    cv.rect(17, 2, 14, 2, hexc("#b06a6a"))
    # gold tooth
    cv.set(27, 33, hexc("#ffe08a"))
    return cv


def portrait_child(expr="happy"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#c88a5a", outfit_d="#8a5a34")
    hair = hexc("#c88a4a")
    hair_d = hexc("#8a5a2a")
    cv.ellipse(24, 16, 13, 13, hair)
    cv.rect(11, 16, 26, 12, hair)
    cv.ellipse(24, 24, 12, 12, SKIN)
    cv.rect(14, 30, 20, 5, SKIN)
    cv.ellipse(24, 11, 13, 6, hair)
    cv.rect(12, 8, 24, 4, hair)
    cv.rect(11, 14, 5, 8, hair)
    cv.rect(32, 14, 5, 8, hair)
    # freckles
    for i in range(3):
        cv.set(17 + i * 2, 28, hexc("#c88a6a"))
        cv.set(28 + i * 2, 28, hexc("#c88a6a"))
    p_brows(cv, expr, hair_d)
    p_eyes(cv, expr, "#4a6a3a")
    p_mouth(cv, "happy")
    cv.set(15, 27, hexc("#e8968f"))
    cv.set(32, 27, hexc("#e8968f"))
    return cv


def portrait_ghost(expr="worried"):
    cv = Canvas(48, 48)
    col = hexc("#cfe0f0")
    col_d = hexc("#93a8c0")
    for i in range(10):
        cv.rect(8 + i // 2, 30 + i, 32 - i, 1, col if i % 2 else col_d)
    cv.rect(10, 34, 28, 8, col)
    cv.ellipse(24, 24, 13, 15, col)
    cv.ellipse(24, 23, 11, 12, col)
    # hollow eyes
    cv.ellipse(19, 23, 3, 4, hexc("#4a5a7a"))
    cv.ellipse(29, 23, 3, 4, hexc("#4a5a7a"))
    cv.set(19, 22, hexc("#dff4ff"))
    cv.set(29, 22, hexc("#dff4ff"))
    cv.ellipse(24, 32, 2, 3, hexc("#4a5a7a"))
    cv.hline(14, 10, 20, hexc("#eef8ff"))
    return cv


def portrait_hermit(expr="neutral"):
    cv = Canvas(48, 48)
    portrait_base(cv, outfit="#4a5a4a", outfit_d="#2e3a2e")
    hood = hexc("#3a4a3a")
    hood_d = hexc("#243024")
    cv.ellipse(24, 20, 15, 16, hood)
    cv.rect(9, 20, 30, 16, hood)
    cv.ellipse(24, 24, 10, 11, SKIN)
    cv.rect(15, 30, 18, 4, SKIN)
    cv.rect(9, 18, 6, 18, hood)
    cv.rect(33, 18, 6, 18, hood)
    cv.rect(14, 8, 20, 5, hood_d)
    # glowing eyes under hood
    p_eyes(cv, expr, "#8fe8a0")
    cv.rect(18, 31, 12, 2, hexc("#d8d8d0"))
    cv.set(21, 32, hexc("#d8d8d0"))
    cv.set(27, 32, hexc("#d8d8d0"))
    return cv


def portrait_kucedra():
    cv = Canvas(48, 48)
    main, dark, acc = hexc("#8a3a4a"), hexc("#4a1a2a"), hexc("#ff8a5a")
    # neck / shoulders
    cv.rect(6, 38, 36, 10, main)
    cv.ellipse(24, 34, 16, 10, dark)
    # head
    cv.ellipse(24, 22, 13, 12, main)
    cv.rect(14, 26, 22, 12, main)
    cv.rect(14, 33, 22, 5, dark)
    # snout
    cv.rect(30, 27, 14, 8, main)
    cv.rect(38, 29, 7, 4, dark)
    cv.set(42, 30, hexc("#1a0a12"))
    # horns
    cv.line(14, 14, 6, 2, hexc("#e8d0a0"))
    cv.line(20, 11, 16, 1, hexc("#e8d0a0"))
    cv.line(34, 12, 42, 3, hexc("#e8d0a0"))
    # eyes
    cv.rect(18, 20, 7, 4, acc)
    cv.rect(20, 21, 3, 2, hexc("#ffe08a"))
    cv.rect(32, 20, 7, 4, acc)
    cv.rect(34, 21, 3, 2, hexc("#ffe08a"))
    # teeth
    for i in range(4):
        cv.set(33 + i * 3, 34, hexc("#f0e8d0"))
    # scales
    for i in range(5):
        cv.set(12 + i * 3, 28 + (i % 2) * 3, dark)
    return cv


def build_portraits():
    items = {
        "elara_neutral": portrait_elara("neutral"),
        "elara_happy": portrait_elara("happy"),
        "elara_sad": portrait_elara("sad"),
        "elara_worried": portrait_elara("worried"),
        "elara_angry": portrait_elara("angry"),
        "melissa_neutral": portrait_melissa("neutral"),
        "melissa_happy": portrait_melissa("happy"),
        "melissa_sad": portrait_melissa("sad"),
        "elder": portrait_elder("neutral"),
        "merchant": portrait_merchant("happy"),
        "child": portrait_child("happy"),
        "ghost": portrait_ghost("worried"),
        "hermit": portrait_hermit("neutral"),
        "kucedra": portrait_kucedra(),
    }
    for name, cv in items.items():
        cv.outline(OUT)
        cv.save(os.path.join(ASSETS, "portraits", f"{name}.png"))


# ---------------------------------------------------------------------- NPCs

def npc_sheet(name, draw):
    frames = []
    for f in range(6):
        cv = Canvas(32, 32)
        draw(cv, f)
        cv.outline(OUT)
        frames.append(cv)
    save_sheet(frames, 6, 32, 32, os.path.join(ASSETS, "npcs", f"{name}.png"))


def villager_draw(outfit, hair, apron=None, hat=None, skin=SKIN):
    from gen_enemies import draw_humanoid, pal
    dark = "#%02x%02x%02x" % shade(hexc(outfit), 0.62)[:3]
    p = pal(outfit, dark, hair)
    p["skin"] = skin
    p["hood"] = bool(hat)
    def draw(cv, f):
        draw_humanoid(cv, f, p)
        # apron / scarf detail
        if apron:
            cv.rect(12, 20, 8, 6, hexc(apron))
        if hat == "straw":
            cv.rect(9, 6, 14, 3, hexc("#d8b06a"))
            cv.rect(12, 2, 8, 5, hexc("#c89a52"))
    return draw


def build_npcs():
    from gen_enemies import draw_humanoid, draw_ghost, pal, eyes
    def elder(cv, f):
        p = pal("#6a6a4a", "#44442e", "#d8d8d0")
        p["skin"] = SKIN
        draw_humanoid(cv, f, p)
        cv.ellipse(16, 13, 5, 4, hexc("#d8d8d0"))  # beard
        cv.rect(13, 12, 6, 2, hexc("#e8e8e0"))
    npc_sheet("elder", elder)
    npc_sheet("villager_a", villager_draw("#8a5a7a", "#4a3020", apron="#e8dcc0"))
    npc_sheet("villager_b", villager_draw("#4a6a8a", "#c88a4a", hat="straw"))
    npc_sheet("villager_c", villager_draw("#a86a4a", "#2e1c12", apron="#8ac86a"))
    npc_sheet("merchant", villager_draw("#8a4a4a", "#4a3020", apron="#e8c05a"))
    npc_sheet("child", villager_draw("#c88a5a", "#c88a4a"))
    npc_sheet("hermit", villager_draw("#4a5a4a", "#d8d8d0", hat="straw"))
    def ghost(cv, f):
        draw_ghost(cv, f, pal("#cfe0f0", "#93a8c0", "#9fe8ff"))
    npc_sheet("ghost", ghost)


# --------------------------------------------------------------------- icons

def icon_coin(size=14):
    c = Canvas(size, size)
    cx = size // 2
    c.ellipse(cx, cx, size / 2 - 1, size / 2 - 1, hexc("#b67b43"))
    c.ellipse(cx, cx, size / 2 - 2, size / 2 - 2, hexc("#f1c65e"))
    c.ellipse(cx, cx, size / 4, size / 4, hexc("#fff0a5"))
    c.set(cx - 1, cx - 1, hexc("#ffffff"))
    return c


def icon_heart(full=True, size=14):
    c = Canvas(size, size)
    col = hexc("#e8556a") if full else hexc("#4a3a4a")
    hi = hexc("#ff9aa8") if full else hexc("#5a4a5a")
    pts = [(3, 3), (4, 2), (6, 2), (7, 3), (8, 2), (10, 2), (11, 3),
           (11, 5), (10, 7), (7, 11), (4, 7), (3, 5)]
    for i in range(len(pts)):
        c.line(*pts[i], *pts[(i + 1) % len(pts)], col)
    c.ellipse(5, 5, 2, 2, col)
    c.ellipse(9, 5, 2, 2, col)
    c.rect(4, 5, 7, 3, col)
    c.set(5, 4, hi)
    c.set(4, 5, hi)
    return c


def icon_crystal(size=16):
    c = Canvas(size, size)
    col = hexc("#7fe8ff")
    c.line(8, 1, 4, 14, col)
    c.line(8, 1, 12, 14, col)
    c.line(4, 14, 12, 14, col)
    c.line(8, 3, 7, 13, hexc("#dffcff"))
    c.set(6, 6, hexc("#ffffff"))
    return c


def icon_page(size=16):
    c = Canvas(size, size)
    c.rect(3, 2, 10, 13, hexc("#e8dcc0"))
    c.rect(4, 3, 8, 11, hexc("#f4ecd8"))
    for i in range(4):
        c.hline(5, 5 + i * 2, 6, hexc("#9a8a6a"))
    c.set(10, 3, hexc("#c8b890"))
    return c


def icon_symbol(size=16):
    c = Canvas(size, size)
    col = hexc("#ffd86a")
    c.line(8, 2, 13, 8, col)
    c.line(13, 8, 8, 14, col)
    c.line(8, 14, 3, 8, col)
    c.line(3, 8, 8, 2, col)
    c.line(8, 5, 8, 11, hexc("#fff0b0"))
    c.set(8, 8, hexc("#ffffff"))
    return c


def icon_memory(size=16):
    c = Canvas(size, size)
    c.ellipse(8, 8, 6, 6, hexc("#c8a0ff"))
    c.ellipse(8, 8, 4, 4, hexc("#f0e0ff"))
    c.set(6, 6, hexc("#ffffff"))
    for a in range(0, 360, 45):
        r = math.radians(a)
        c.set(8 + math.cos(r) * 7, 8 + math.sin(r) * 7, hexc("#e8d8ff"))
    return c


def icon_star(size=16):
    c = Canvas(size, size)
    col = hexc("#ffe08a")
    c.rect(7, 1, 2, 14, col)
    c.rect(1, 7, 14, 2, col)
    c.line(3, 3, 5, 5, col)
    c.line(13, 3, 11, 5, col)
    c.line(3, 13, 5, 11, col)
    c.line(13, 13, 11, 11, col)
    c.ellipse(8, 8, 2.4, 2.4, hexc("#fff8d0"))
    return c


def icon_bolt(size=16):
    c = Canvas(size, size)
    col = hexc("#9fe8ff")
    pts = [(10, 1), (4, 9), (8, 9), (6, 15), (13, 6), (9, 6)]
    for i in range(len(pts)):
        c.line(*pts[i], *pts[(i + 1) % len(pts)], col)
    c.line(9, 3, 6, 8, hexc("#e8ffff"))
    return c


def icon_potion(size=16, col="#e8556a"):
    c = Canvas(size, size)
    c.rect(6, 1, 4, 4, hexc("#c8d0e0"))
    c.rect(5, 4, 6, 2, hexc("#a8b0c0"))
    c.ellipse(8, 10, 5, 5, hexc(col))
    c.rect(4, 9, 9, 4, hexc(col))
    c.ellipse(6, 8, 2, 2, mix(hexc(col), hexc("#ffffff"), 0.5))
    c.set(10, 11, mix(hexc(col), hexc("#000000"), 0.25))
    return c


def icon_chest(size=16):
    c = Canvas(size, size)
    c.rect(2, 6, 12, 8, hexc("#9a6236"))
    c.rect(2, 4, 12, 4, hexc("#b07a44"))
    c.rect(7, 7, 3, 4, hexc("#e8c05a"))
    c.set(8, 8, hexc("#6a4a20"))
    return c


def icon_key(size=16):
    c = Canvas(size, size)
    c.ellipse(5, 5, 3, 3, hexc("#e8c05a"))
    c.ellipse(5, 5, 1.4, 1.4, hexc("#8a6a2a"))
    c.line(7, 7, 13, 13, hexc("#e8c05a"))
    c.line(10, 13, 12, 11, hexc("#e8c05a"))
    c.line(12, 11, 14, 13, hexc("#e8c05a"))
    return c


def icon_dress(size=16, col="#5b9e6a"):
    c = Canvas(size, size)
    c.rect(6, 2, 4, 3, hexc(col))
    c.rect(4, 5, 8, 4, hexc(col))
    c.rect(2, 9, 12, 5, hexc(col))
    c.hline(2, 13, 12, shade(hexc(col), 0.7))
    c.set(5, 6, mix(hexc(col), hexc("#ffffff"), 0.3))
    return c


def icon_hat(size=16, col="#5f9b52"):
    c = Canvas(size, size)
    c.ellipse(8, 11, 7, 2.4, hexc(col))
    c.rect(5, 4, 6, 7, hexc(col))
    c.rect(4, 10, 8, 2, shade(hexc(col), 0.8))
    c.set(8, 5, mix(hexc(col), hexc("#ffffff"), 0.4))
    return c


def icon_staff(size=16):
    c = Canvas(size, size)
    c.line(5, 14, 10, 4, hexc("#8a5a3b"), 2)
    c.ellipse(11, 3, 2.4, 2.4, hexc("#7fe8e8"))
    c.set(10, 2, hexc("#ffffff"))
    return c


def icon_music(size=16):
    c = Canvas(size, size)
    c.rect(6, 2, 2, 9, hexc("#e8e0d0"))
    c.rect(12, 4, 2, 9, hexc("#e8e0d0"))
    c.ellipse(5, 11, 2.4, 2, hexc("#e8e0d0"))
    c.ellipse(11, 13, 2.4, 2, hexc("#e8e0d0"))
    c.rect(7, 2, 6, 2, hexc("#e8e0d0"))
    return c


def icon_quest(size=16):
    c = Canvas(size, size)
    c.rect(3, 1, 10, 14, hexc("#e8dcc0"))
    c.rect(4, 2, 8, 12, hexc("#f4ecd8"))
    c.hline(5, 4, 6, hexc("#9a8a6a"))
    c.hline(5, 7, 6, hexc("#9a8a6a"))
    c.hline(5, 10, 4, hexc("#9a8a6a"))
    c.set(10, 11, hexc("#e8556a"))
    return c


def icon_trophy(size=16):
    c = Canvas(size, size)
    c.rect(5, 2, 6, 6, hexc("#e8c05a"))
    c.rect(3, 3, 2, 4, hexc("#e8c05a"))
    c.rect(11, 3, 2, 4, hexc("#e8c05a"))
    c.rect(7, 8, 2, 4, hexc("#b28a35"))
    c.rect(4, 12, 8, 2, hexc("#e8c05a"))
    return c


def icon_gear(size=16):
    c = Canvas(size, size)
    col = hexc("#c8d0e0")
    c.ellipse(8, 8, 5, 5, col)
    c.ellipse(8, 8, 2, 2, hexc("#3a3a4a"))
    for a in range(0, 360, 45):
        r = math.radians(a)
        c.rect(8 + math.cos(r) * 6 - 1, 8 + math.sin(r) * 6 - 1, 2, 2, col)
    return c


def icon_pause(size=16):
    c = Canvas(size, size)
    c.rect(4, 3, 3, 10, hexc("#e8e0d0"))
    c.rect(9, 3, 3, 10, hexc("#e8e0d0"))
    return c


def icon_arrow(size=16):
    c = Canvas(size, size)
    c.line(3, 8, 12, 8, hexc("#e8e0d0"), 2)
    c.line(12, 8, 8, 4, hexc("#e8e0d0"), 2)
    c.line(12, 8, 8, 12, hexc("#e8e0d0"), 2)
    return c


def build_icons():
    icons = {
        "coin": icon_coin(), "heart": icon_heart(True), "heart_empty": icon_heart(False),
        "crystal": icon_crystal(), "page": icon_page(), "symbol": icon_symbol(),
        "memory": icon_memory(), "star": icon_star(), "bolt": icon_bolt(),
        "potion_red": icon_potion(16, "#e8556a"), "potion_blue": icon_potion(16, "#5a9ae8"),
        "potion_green": icon_potion(16, "#6ac85a"),
        "chest": icon_chest(), "key": icon_key(), "dress": icon_dress(),
        "hat": icon_hat(), "staff": icon_staff(), "music": icon_music(),
        "quest": icon_quest(), "trophy": icon_trophy(), "gear": icon_gear(),
        "pause": icon_pause(), "arrow": icon_arrow(),
    }
    for name, cv in icons.items():
        cv.outline(hexc("#241a2e"))
        cv.save(os.path.join(ASSETS, "ui", f"icon_{name}.png"))
    # decorative UI frames
    for name, w, h, fill, edge, accent in (
        ("panel", 32, 32, "#1c2230", "#e8c05a", "#3a4458"),
        ("button", 24, 16, "#2a3346", "#c8a85a", "#46536e"),
        ("slot", 20, 20, "#141a26", "#5a6a86", "#2a3346"),
    ):
        cv = Canvas(w, h)
        cv.rect(0, 0, w, h, hexc(fill))
        cv.rect(0, 0, w, 1, hexc(edge))
        cv.rect(0, h - 1, w, 1, hexc(edge))
        cv.rect(0, 0, 1, h, hexc(edge))
        cv.rect(w - 1, 0, 1, h, hexc(edge))
        cv.rect(1, 1, w - 2, h - 2, hexc(accent))
        cv.rect(2, 2, w - 4, h - 4, hexc(fill))
        # corner studs
        for x, y in ((1, 1), (w - 3, 1), (1, h - 3), (w - 3, h - 3)):
            cv.set(x, y, hexc(edge))
        cv.save(os.path.join(ASSETS, "ui", f"frame_{name}.png"))


def main():
    build_portraits()
    build_npcs()
    build_icons()
    write_json(os.path.join(ASSETS, "ui", "ui.json"),
               {"portraits": sorted(os.listdir(os.path.join(ASSETS, "portraits")))})
    print("ui written")


if __name__ == "__main__":
    main()
