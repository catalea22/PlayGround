"""World art: tilesets, parallax backgrounds, props and ambience for 10 worlds."""
from __future__ import annotations

import math
import os
import random

from PIL import Image

from art_common import (ASSETS, Canvas, clamp, dither_rect, hexc, mix,
                        noise_rect, save_sheet, shade, write_json)

T = 16
COLS = 8
ROWS = 4

THEMES = {
    "forest": dict(
        sky=("#1f3f4a", "#6f9270"), far="#3b5c49", mid="#2b4638", near="#1b2f29",
        ground="#5a4c3c", ground_d="#3f352a", top="#7fa05a", top_d="#5d7c42",
        accent="#efc86a", water="#3f7d86", lava="#d9663f", ice="#bfe6e0",
        wall="#3a3a33", celestial="sun", celestial_col="#ffe6a8",
        tree="pine", mood="calm",
    ),
    "meadow": dict(
        sky=("#3f86b8", "#bde0c4"), far="#5f9b6b", mid="#477f55", near="#2f5f41",
        ground="#6b5537", ground_d="#4c3d28", top="#8fc25b", top_d="#6aa143",
        accent="#ffd76a", water="#4f9fbf", lava="#e07a3a", ice="#d8f4ea",
        wall="#6a5a44", celestial="sun", celestial_col="#fff2bd",
        tree="oak", mood="bright",
    ),
    "moon": dict(
        sky=("#141a3a", "#3a4b78"), far="#2c3659", mid="#232a49", near="#161b33",
        ground="#3f3d57", ground_d="#2b293d", top="#7f86b8", top_d="#5d6490",
        accent="#bfe9ff", water="#2f5f8f", lava="#a5527f", ice="#cfe0ff",
        wall="#2a2940", celestial="moon", celestial_col="#e9f1ff",
        tree="silver", mood="mystic",
    ),
    "swamp": dict(
        sky=("#2b3b2f", "#7d8a58"), far="#3c4d35", mid="#2e3c2a", near="#1d271d",
        ground="#4a4630", ground_d="#332f21", top="#6c7d3f", top_d="#4d5c2c",
        accent="#c9d86a", water="#41583a", lava="#8f5a2f", ice="#a9c9a0",
        wall="#343a2b", celestial="none", celestial_col="#d8e6a0",
        tree="dead", mood="eerie",
    ),
    "crystal": dict(
        sky=("#131a3d", "#2f3c72"), far="#273264", mid="#1d264e", near="#121733",
        ground="#3a3f63", ground_d="#262a45", top="#6f7fc0", top_d="#4c5a96",
        accent="#7ff0ff", water="#2f6f9f", lava="#b0528f", ice="#bfefff",
        wall="#242a4a", celestial="none", celestial_col="#9ff4ff",
        tree="crystal", mood="magical",
    ),
    "snow": dict(
        sky=("#5f86a8", "#d9eef4"), far="#8aa8bd", mid="#6d8ba3", near="#4d6880",
        ground="#8fa2b5", ground_d="#67798c", top="#eef8ff", top_d="#c2d8e6",
        accent="#a8e8ff", water="#5b9fbf", lava="#d97a5a", ice="#dff8ff",
        wall="#6c7f92", celestial="sun", celestial_col="#fff6d8",
        tree="snowpine", mood="cold",
    ),
    "ancient": dict(
        sky=("#1d3a2c", "#7d9a5a"), far="#33563f", mid="#254434", near="#16291f",
        ground="#4c4732", ground_d="#353122", top="#6f8f45", top_d="#4f6c30",
        accent="#e8d06a", water="#3f7a6a", lava="#c46a3a", ice="#bfe0c0",
        wall="#333d2b", celestial="rays", celestial_col="#ffe9a8",
        tree="giant", mood="mystic",
    ),
    "desert": dict(
        sky=("#b06a4f", "#f2c98a"), far="#b98358", mid="#9c6a48", near="#7a4e34",
        ground="#b98a56", ground_d="#8c633a", top="#e0b878", top_d="#b98d55",
        accent="#ffe08a", water="#4f9f9f", lava="#e0703a", ice="#e8e0c8",
        wall="#8a6a4a", celestial="sun", celestial_col="#fff0b8",
        tree="palm", mood="hot",
    ),
    "storm": dict(
        sky=("#1c2438", "#4c5a72"), far="#303a52", mid="#242c42", near="#151a29",
        ground="#3f4658", ground_d="#2a3040", top="#6a7794", top_d="#4c5872",
        accent="#9fd8ff", water="#2f5f7f", lava="#c05a4f", ice="#b8d8e8",
        wall="#282f42", celestial="storm", celestial_col="#cfe6ff",
        tree="dead", mood="stormy",
    ),
    "castle": dict(
        sky=("#1a1120", "#4a2230"), far="#2b1a28", mid="#20131e", near="#120a14",
        ground="#3a2f3a", ground_d="#241d26", top="#6a5568", top_d="#4a3a4c",
        accent="#ff8a6a", water="#3a3f5f", lava="#e05a3a", ice="#c0b8d8",
        wall="#2c2230", celestial="moon", celestial_col="#ff9a7a",
        tree="none", mood="dark",
    ),
}
ORDER = ["forest", "meadow", "moon", "swamp", "crystal", "snow", "ancient",
         "desert", "storm", "castle"]


def tile_ground_top(c, pal, alt=False, rnd=None):
    rnd = rnd or random.Random(1)
    base, top, topd = hexc(pal["ground"]), hexc(pal["top"]), hexc(pal["top_d"])
    c.rect(0, 0, T, T, base)
    c.rect(0, 0, T, 5, top)
    c.hline(0, 0, T, mix(top, hexc("#ffffff"), 0.18))
    c.hline(0, 4, T, topd)
    for x in range(T):
        if rnd.random() < 0.4:
            c.set(x, 5, topd)
    # soil speckles
    for _ in range(14):
        x, y = rnd.randrange(T), rnd.randrange(6, T)
        c.set(x, y, shade(base, 0.8 if rnd.random() < 0.5 else 1.15))
    # small roots / stones
    if alt:
        c.set(3, 8, shade(base, 0.65))
        c.set(4, 9, shade(base, 0.65))
        c.set(11, 12, shade(base, 1.2))
    c.rect(0, T - 1, T, 1, shade(base, 0.72))


def tile_fill(c, pal, alt=False, rnd=None):
    rnd = rnd or random.Random(2)
    base = hexc(pal["ground"])
    c.rect(0, 0, T, T, base)
    for _ in range(22):
        x, y = rnd.randrange(T), rnd.randrange(T)
        c.set(x, y, shade(base, rnd.choice([0.78, 0.88, 1.12])))
    if alt:
        c.rect(2, 3, 5, 1, shade(base, 0.72))
        c.rect(9, 10, 4, 1, shade(base, 0.72))
    c.rect(0, 0, 1, T, shade(base, 1.08))
    c.rect(T - 1, 0, 1, T, shade(base, 0.8))


def tile_edge(c, pal, left=True):
    tile_fill(c, pal, True)
    base = hexc(pal["ground"])
    x = 0 if left else T - 1
    c.rect(x, 0, 2, T, shade(base, 0.7))
    c.vline(x + (1 if left else -1), 0, T, hexc(pal["top_d"]))


def tile_platform(c, pal):
    wood = hexc(pal["ground"])
    c.rect(0, 3, T, 7, shade(wood, 1.2))
    c.rect(0, 3, T, 2, hexc(pal["top"]))
    c.hline(0, 3, T, mix(hexc(pal["top"]), hexc("#ffffff"), 0.2))
    c.hline(0, 9, T, shade(wood, 0.6))
    c.rect(2, 10, 2, 4, shade(wood, 0.7))
    c.rect(12, 10, 2, 4, shade(wood, 0.7))


def tile_brick(c, pal, rnd):
    base = hexc(pal["wall"])
    c.rect(0, 0, T, T, shade(base, 0.9))
    for row in range(0, T, 4):
        off = 0 if (row // 4) % 2 == 0 else 4
        c.hline(0, row, T, shade(base, 0.62))
        for x in range(off, T, 8):
            c.vline(x, row, 4, shade(base, 0.62))
        c.hline(0, row + 1, T, shade(base, 1.15))
    c.rect(2, 2, 5, 1, shade(base, 1.25))


def tile_spike(c, pal):
    metal = hexc("#c8ccd8")
    for x in range(0, T, 5):
        c.line(x, T - 1, x + 2, 4, metal, 1)
        c.line(x + 2, 4, x + 4, T - 1, metal, 1)
        c.vline(x + 2, 5, 9, hexc("#7a8090"))
    c.hline(0, T - 2, T, hexc("#5a5f70"))


def tile_liquid(c, pal, surface=False, lava=False):
    col = hexc(pal["lava"] if lava else pal["water"])
    c.rect(0, 0, T, T, col)
    for y in range(T):
        for x in range(T):
            if (x * 3 + y * 5) % 17 == 0:
                c.set(x, y, shade(col, 1.2))
    if surface:
        c.rect(0, 0, T, 2, mix(col, hexc("#ffffff"), 0.4))
        for x in range(T):
            c.set(x, 1 + (1 if (x // 4) % 2 else 0), mix(col, hexc("#ffffff"), 0.6))


def tile_ice(c, pal):
    col = hexc(pal["ice"])
    c.rect(0, 0, T, T, col)
    c.rect(0, 0, T, 2, mix(col, hexc("#ffffff"), 0.5))
    for i in range(3):
        c.line(2 + i * 5, 3, 5 + i * 4, T - 2, shade(col, 0.85))
    c.set(4, 5, hexc("#ffffff"))
    c.set(11, 9, hexc("#ffffff"))


def tile_sand(c, pal):
    col = hexc(pal["top"])
    c.rect(0, 0, T, T, col)
    rnd = random.Random(4)
    for _ in range(26):
        c.set(rnd.randrange(T), rnd.randrange(T), shade(col, 0.88))
    c.hline(0, 0, T, mix(col, hexc("#ffffff"), 0.3))
    c.hline(0, 3, T, shade(col, 0.9))


def tile_metal(c, pal):
    col = hexc("#6a7080")
    c.rect(0, 0, T, T, col)
    c.rect(1, 1, T - 2, T - 2, shade(col, 1.1))
    for x, y in ((3, 3), (12, 3), (3, 12), (12, 12)):
        c.rect(x, y, 2, 2, hexc("#c8d0e0"))
    c.hline(0, 7, T, shade(col, 0.7))


def draw_decor_tile(c, pal, kind):
    top = hexc(pal["top"])
    acc = hexc(pal["accent"])
    if kind == 0:  # grass tuft
        for x, h in ((4, 4), (7, 6), (11, 5)):
            c.vline(x, T - h, h, top)
            c.set(x, T - h, mix(top, hexc("#ffffff"), 0.25))
    elif kind == 1:  # flower
        c.vline(7, 8, 8, hexc("#4f7a3a"))
        c.ellipse(7, 6, 2.4, 2.4, acc)
        c.set(7, 6, hexc("#fff6c0"))
        c.set(4, 11, hexc("#4f7a3a"))
    elif kind == 2:  # mushroom
        c.rect(6, 9, 4, 5, hexc("#e8dcc0"))
        c.ellipse(8, 7, 4.4, 3.4, hexc("#c0605a"))
        c.set(6, 6, hexc("#f0c8b8"))
        c.set(10, 8, hexc("#f0c8b8"))
    elif kind == 3:  # rock
        c.ellipse(8, 11, 5.4, 4.2, hexc(pal["ground"]))
        c.ellipse(7, 10, 3.4, 2.4, shade(hexc(pal["ground"]), 1.2))
        c.set(10, 12, shade(hexc(pal["ground"]), 0.7))
    elif kind == 4:  # crystal
        c.line(8, 2, 5, 14, acc)
        c.line(8, 2, 11, 14, acc)
        c.line(5, 14, 11, 14, acc)
        c.vline(8, 4, 8, mix(acc, hexc("#ffffff"), 0.5))
    elif kind == 5:  # bone
        c.hline(4, 10, 8, hexc("#e8e0cc"))
        c.ellipse(4, 10, 1.8, 1.8, hexc("#e8e0cc"))
        c.ellipse(12, 10, 1.8, 1.8, hexc("#e8e0cc"))
        c.set(8, 11, hexc("#c8c0aa"))
    elif kind == 6:  # torch
        c.rect(7, 7, 2, 9, hexc("#6a4a32"))
        c.rect(6, 5, 4, 3, hexc("#8a6a42"))
        c.ellipse(8, 3, 2.6, 3.2, hexc("#ff9a4a"))
        c.ellipse(8, 2, 1.4, 1.8, hexc("#ffe08a"))
    elif kind == 7:  # banner
        c.hline(2, 1, 12, hexc("#8a7a5a"))
        c.rect(4, 2, 8, 11, hexc(pal["accent"]))
        c.rect(4, 2, 8, 2, shade(hexc(pal["accent"]), 0.7))
        c.line(4, 12, 8, 15, hexc(pal["accent"]))
        c.line(11, 12, 8, 15, hexc(pal["accent"]))
        c.set(8, 7, hexc("#fff0c0"))
    elif kind == 8:  # rubble
        c.ellipse(5, 12, 4, 3, hexc(pal["wall"]))
        c.ellipse(11, 13, 3, 2.4, shade(hexc(pal["wall"]), 1.2))
    elif kind == 9:  # vine
        for i in range(8):
            c.set(8 + (1 if i % 3 == 0 else 0), i * 2, hexc(pal["top"]))
            c.set(7 + (1 if i % 2 else 0), i * 2 + 1, shade(hexc(pal["top"]), 0.8))
    elif kind == 10:  # door
        c.rect(3, 2, 10, 14, hexc("#3a2a22"))
        c.rect(4, 3, 8, 13, hexc(pal["accent"]))
        c.rect(6, 4, 4, 12, shade(hexc(pal["accent"]), 0.75))
        c.set(10, 9, hexc("#ffe08a"))
    elif kind == 11:  # chain
        for i in range(4):
            c.ellipse(8, 3 + i * 4, 2, 2, hexc("#8a90a0"))
            c.ellipse(8, 3 + i * 4, 1, 1, hexc(pal["wall"]))


def build_tileset(theme):
    pal = THEMES[theme]
    sheet = Image.new("RGBA", (COLS * T, ROWS * T), (0, 0, 0, 0))
    tiles = []
    rnd = random.Random(theme)
    for i in range(COLS * ROWS):
        c = Canvas(T, T)
        col, row = i % COLS, i // COLS
        if row == 0:
            if col == 0:
                tile_ground_top(c, pal)
            elif col == 1:
                tile_ground_top(c, pal, True)
            elif col == 2:
                tile_fill(c, pal)
            elif col == 3:
                tile_fill(c, pal, True)
            elif col == 4:
                tile_edge(c, pal, True)
            elif col == 5:
                tile_edge(c, pal, False)
            elif col == 6:
                tile_platform(c, pal)
            else:
                tile_brick(c, pal, rnd)
        elif row == 1:
            if col == 0:
                tile_spike(c, pal)
            elif col == 1:
                tile_liquid(c, pal, True)
            elif col == 2:
                tile_liquid(c, pal)
            elif col == 3:
                tile_liquid(c, pal, True, True)
            elif col == 4:
                tile_liquid(c, pal, False, True)
            elif col == 5:
                tile_ice(c, pal)
            elif col == 6:
                tile_sand(c, pal)
            else:
                tile_metal(c, pal)
        elif row == 2:
            draw_decor_tile(c, pal, col)
        else:
            if col < 4:
                base = hexc(pal["wall"])
                c.rect(0, 0, T, T, shade(base, 1.0 + 0.04 * (col - 1)))
                noise_rect(c, 0, 0, T, T, shade(base, 1.0), [shade(base, 0.9), shade(base, 1.08)], seed=col, density=0.12)
                if col == 1:
                    c.rect(2, 4, 6, 8, shade(base, 0.82))
                    c.hline(2, 4, 6, shade(base, 1.12))
                if col == 2:
                    c.hline(0, 5, T, shade(base, 0.8))
                    c.hline(0, 11, T, shade(base, 0.8))
                if col == 3:
                    c.rect(4, 2, 8, 6, shade(base, 0.75))
            elif col == 4:
                draw_decor_tile(c, pal, 11)
            elif col == 5:
                draw_decor_tile(c, pal, 8)
            elif col == 6:
                draw_decor_tile(c, pal, 9)
            else:
                draw_decor_tile(c, pal, 10)
        sheet.alpha_composite(c.image(), (col * T, row * T))
        tiles.append(c.image())
    path = os.path.join(ASSETS, "tilesets", f"{theme}.png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    sheet.save(path)
    return tiles


# ---------------------------------------------------------------- backgrounds

def sky_gradient(c, top, bottom, h=270):
    top, bottom = hexc(top), hexc(bottom)
    for y in range(h):
        t = y / (h - 1)
        col = mix(top, bottom, t ** 0.9)
        c.hline(0, y, 480, col)


def stars(c, seed, count=70, ymax=150, color="#e8f0ff"):
    rnd = random.Random(seed)
    for _ in range(count):
        x, y = rnd.randrange(480), rnd.randrange(ymax)
        b = rnd.random()
        c.set(x, y, hexc(color) if b > 0.35 else mix(hexc(color), hexc("#8899cc"), 0.5))
        if b > 0.94:
            c.set(x - 1, y, mix(hexc(color), hexc("#8899cc"), 0.4))
            c.set(x + 1, y, mix(hexc(color), hexc("#8899cc"), 0.4))


def cloud(c, x, y, w, col, rnd):
    c.ellipse(x, y, w * 0.5, 4, col)
    for i in range(3):
        c.ellipse(x - w * 0.3 + i * w * 0.28, y - 2 - rnd.random() * 2, w * 0.22, 3.2, col)


def hills(c, base_y, amp, col, seed, step=60, detail=True):
    rnd = random.Random(seed)
    pts = []
    for x in range(-10, 491, 4):
        y = base_y - math.sin(x / 70.0 + seed) * amp - math.sin(x / 23.0 + seed * 2) * amp * 0.3
        pts.append((x, y))
    for (x, y) in pts:
        c.rect(x, int(y), 4, 270 - int(y), col)
    if detail:
        for i in range(40):
            x = rnd.randrange(480)
            idx = min(len(pts) - 1, max(0, x // 4))
            y = int(pts[idx][1])
            c.vline(x, y, 2, shade(col, 1.12))


def pine(c, x, y, h, col, dark):
    w = max(3, int(h * 0.36))
    c.rect(x - 1, y - 3, 3, 6, dark)
    for i in range(4):
        yy = y - 4 - i * (h // 5)
        ww = w - i * (w // 5)
        c.line(x - ww, yy, x, yy - (h // 3), col)
        c.line(x + ww, yy, x, yy - (h // 3), col)
        c.rect(x - ww, yy - 1, ww * 2 + 1, 2, col)


def oak(c, x, y, h, col, dark, rnd):
    c.rect(x - 2, y - h // 3, 5, h // 3 + 2, dark)
    for i in range(5):
        c.ellipse(x + rnd.randrange(-10, 10), y - h + rnd.randrange(-6, 8),
                  rnd.randrange(8, 15), rnd.randrange(6, 11), col)
    c.ellipse(x, y - h + 4, 14, 8, shade(col, 1.1))


def dead_tree(c, x, y, h, col, dark):
    c.rect(x - 1, y - h, 3, h + 2, dark)
    for i in range(4):
        yy = y - h + 6 + i * (h // 6)
        c.line(x, yy, x - 10 - i * 2, yy - 8, dark)
        c.line(x, yy + 3, x + 8 + i * 2, yy - 6, dark)


def crystal_spire(c, x, y, h, col):
    w = max(3, h // 5)
    for i in range(h):
        half = max(0, int(w * (i / max(1, h))))
        c.rect(x - half, y - h + i, half * 2 + 1, 1, col)
    c.line(x, y - h, x - w, y, shade(col, 0.7))
    c.line(x, y - h, x, y, shade(col, 0.7))
    c.line(x, y - h, x + w, y, shade(col, 1.3))
    c.set(x, y - h, mix(col, hexc("#ffffff"), 0.7))


def make_background(theme):
    pal = THEMES[theme]
    rnd = random.Random(theme)
    sky = Canvas(480, 270)
    sky_gradient(sky, pal["sky"][0], pal["sky"][1])
    cel = pal["celestial"]
    far = Canvas(480, 270)
    mid = Canvas(480, 270)
    near = Canvas(480, 270)

    if theme in ("forest", "meadow"):
        # sun + clouds
        sky.ellipse(390, 54, 22, 22, mix(hexc(pal["celestial_col"]), hexc(pal["sky"][1]), 0.25))
        sky.ellipse(390, 54, 15, 15, hexc(pal["celestial_col"]))
        for i in range(4):
            cloud(sky, 40 + i * 120 + rnd.randrange(30), 35 + rnd.randrange(40), 40 + rnd.randrange(30), mix(hexc("#ffffff"), hexc(pal["sky"][1]), 0.35), rnd)
        hills(far, 190, 16, hexc(pal["far"]), 3, detail=True)
        if theme == "forest":
            for i in range(26):
                pine(far, 10 + i * 19, 190 - int(math.sin(i) * 6), 40 + rnd.randrange(30), hexc(pal["far"]), hexc(pal["mid"]))
        else:
            for i in range(8):
                oak(far, 20 + i * 62, 190, 42 + rnd.randrange(20), hexc(pal["far"]), hexc(pal["mid"]), rnd)
        hills(mid, 228, 12, hexc(pal["mid"]), 8)
        for i in range(9):
            if theme == "forest":
                pine(mid, i * 58 - 10, 240, 54 + rnd.randrange(26), hexc(pal["mid"]), hexc(pal["near"]))
            else:
                oak(mid, i * 58, 245, 50, hexc(pal["mid"]), hexc(pal["near"]), rnd)
    elif theme == "moon":
        stars(sky, 11, 90, 170)
        sky.ellipse(360, 60, 26, 26, mix(hexc(pal["celestial_col"]), hexc(pal["sky"][0]), 0.35))
        sky.ellipse(360, 60, 21, 21, hexc(pal["celestial_col"]))
        sky.ellipse(352, 55, 5, 5, mix(hexc(pal["celestial_col"]), hexc("#aab4d8"), 0.5))
        sky.ellipse(368, 68, 3, 3, mix(hexc(pal["celestial_col"]), hexc("#aab4d8"), 0.5))
        hills(far, 200, 22, hexc(pal["far"]), 4)
        for i in range(16):
            x = i * 31 + 6
            h = 40 + rnd.randrange(36)
            c = hexc(pal["far"])
            far.line(x, 200, x, 200 - h, c)
            for j in range(3):
                far.line(x, 200 - h + 10 + j * 9, x - 5, 200 - h + 4 + j * 9, c)
                far.line(x, 200 - h + 12 + j * 9, x + 5, 200 - h + 6 + j * 9, c)
        hills(mid, 235, 14, hexc(pal["mid"]), 9)
        for i in range(7):
            x = 20 + i * 70
            mid.rect(x, 200, 4, 40, hexc(pal["mid"]))
            mid.ellipse(x + 2, 196, 14, 8, hexc(pal["mid"]))
    elif theme == "swamp":
        hills(far, 200, 10, hexc(pal["far"]), 5, detail=False)
        for i in range(14):
            x = 8 + i * 35
            dead_tree(far, x, 205, 36 + rnd.randrange(26), hexc(pal["far"]), hexc(pal["mid"]))
        # mist bands
        for i in range(5):
            y = 150 + i * 24
            for x in range(0, 480, 2):
                if (x + i * 37) % 90 < 60:
                    far.set(x, y + int(math.sin(x / 20 + i) * 2), hexc("#8a9a78"))
        hills(mid, 240, 8, hexc(pal["mid"]), 12, detail=False)
        for i in range(8):
            dead_tree(mid, 30 + i * 60, 248, 40 + rnd.randrange(20), hexc(pal["mid"]), hexc(pal["near"]))
        for i in range(4):
            y = 190 + i * 18
            for x in range(0, 480, 3):
                if (x * 7 + i * 31) % 120 < 50:
                    mid.set(x, y, hexc("#a8b490"))
    elif theme == "crystal":
        for i in range(18):
            x = rnd.randrange(480)
            y = 20 + rnd.randrange(120)
            crystal_spire(far, x, 210, 40 + rnd.randrange(80), mix(hexc("#4f6fb0"), hexc(pal["accent"]), 0.35))
        for i in range(14):
            x = rnd.randrange(480)
            y = 30 + rnd.randrange(90)
            far.set(x, y, hexc(pal["accent"]))
        hills(far, 215, 18, hexc(pal["far"]), 6, detail=False)
        for i in range(10):
            crystal_spire(mid, i * 52 + 10, 250, 30 + rnd.randrange(50), mix(hexc("#6f8fd0"), hexc(pal["accent"]), 0.5))
        # glowing pools
        for i in range(3):
            mid.ellipse(80 + i * 150, 250, 40, 8, mix(hexc(pal["water"]), hexc(pal["accent"]), 0.4))
    elif theme == "snow":
        sky.ellipse(90, 60, 18, 18, hexc(pal["celestial_col"]))
        for i in range(3):
            cloud(sky, 60 + i * 160, 50 + rnd.randrange(30), 60, mix(hexc("#ffffff"), hexc(pal["sky"][1]), 0.4), rnd)
        hills(far, 180, 30, hexc(pal["far"]), 7)
        # mountain peaks
        for i in range(4):
            x = i * 130 + 40
            peak = 80 + rnd.randrange(30)
            for yy in range(peak, 212):
                half = int((yy - peak) * 0.55)
                far.rect(x - half, yy, half * 2, 1, hexc(pal["far"]))
            for yy in range(peak, peak + 26):
                half = int((yy - peak) * 0.32)
                far.rect(x - half, yy, half * 2, 1, hexc("#e8f4ff"))
        for i in range(18):
            pine(far, i * 28, 205, 40 + rnd.randrange(24), hexc(pal["far"]), hexc(pal["mid"]))
        hills(mid, 238, 14, hexc(pal["mid"]), 15)
        for i in range(10):
            pine(mid, i * 52 + 4, 250, 46 + rnd.randrange(20), hexc(pal["mid"]), hexc(pal["near"]))
    elif theme == "ancient":
        # god rays
        for i in range(6):
            x = 40 + i * 85
            for y in range(0, 160):
                far.set(x + int(y * 0.35), y, mix(hexc(pal["far"]), hexc(pal["accent"]), 0.18))
        for i in range(10):
            x = i * 54 + 10
            h = 120 + rnd.randrange(60)
            far.rect(x, 210 - h, 10, h, hexc(pal["far"]))
            far.ellipse(x + 5, 210 - h, 26, 16, hexc(pal["far"]))
            far.ellipse(x + 5, 210 - h + 6, 30, 14, shade(hexc(pal["far"]), 0.9))
        hills(far, 215, 10, hexc(pal["far"]), 9, detail=False)
        for i in range(6):
            x = i * 90 + 20
            mid.rect(x, 150, 14, 120, hexc(pal["mid"]))
            mid.ellipse(x + 7, 146, 40, 20, hexc(pal["mid"]))
            for j in range(3):
                mid.line(x + 7, 170 + j * 18, x - 20, 160 + j * 18, hexc(pal["mid"]))
                mid.line(x + 7, 175 + j * 18, x + 34, 165 + j * 18, hexc(pal["mid"]))
        hills(mid, 248, 10, hexc(pal["near"]), 21, detail=False)
    elif theme == "desert":
        sky.ellipse(120, 52, 24, 24, hexc(pal["celestial_col"]))
        sky.ellipse(120, 52, 18, 18, mix(hexc(pal["celestial_col"]), hexc("#ffffff"), 0.4))
        hills(far, 180, 26, hexc(pal["far"]), 2, detail=False)
        # dunes
        for k in range(3):
            col = mix(hexc(pal["far"]), hexc(pal["mid"]), k / 2)
            base = 205 + k * 18
            for x in range(0, 480, 2):
                y = base - math.sin(x / 90 + k * 2) * 16 - math.sin(x / 33 + k) * 4
                far.rect(x, int(y), 2, 270 - int(y), col)
        # ruined pillars
        for i in range(5):
            x = 50 + i * 95
            far.rect(x, 175, 8, 40, hexc(pal["mid"]))
            far.rect(x - 3, 172, 14, 4, hexc(pal["mid"]))
        hills(mid, 240, 12, hexc(pal["mid"]), 14, detail=False)
        for i in range(3):
            x = 90 + i * 150
            mid.line(x, 250, x - 18, 220, hexc(pal["near"]))
            mid.line(x, 250, x + 18, 220, hexc(pal["near"]))
    elif theme == "storm":
        for i in range(4):
            cloud(sky, 60 + i * 130, 40 + rnd.randrange(50), 90, mix(hexc("#3a4258"), hexc(pal["sky"][0]), 0.3), rnd)
            cloud(sky, 30 + i * 130, 60 + rnd.randrange(40), 70, mix(hexc("#5a6478"), hexc(pal["sky"][1]), 0.2), rnd)
        # lightning bolt
        x, y = 330, 20
        for i in range(8):
            nx = x + rnd.choice([-6, -3, 3, 6])
            ny = y + 9
            sky.line(x, y, nx, ny, hexc("#cfe6ff"))
            sky.line(x + 1, y, nx + 1, ny, hexc("#8fb8e8"))
            x, y = nx, ny
        hills(far, 205, 20, hexc(pal["far"]), 8, detail=False)
        for i in range(8):
            x = i * 66
            far.line(x, 210, x + 8, 150, hexc(pal["far"]))
            far.line(x + 8, 150, x + 16, 210, hexc(pal["far"]))
        hills(mid, 242, 16, hexc(pal["mid"]), 13, detail=False)
        for i in range(6):
            x = 30 + i * 85
            mid.rect(x, 180, 3, 70, hexc(pal["near"]))
    else:  # castle
        stars(sky, 33, 40, 120, "#c8a0b0")
        sky.ellipse(380, 54, 30, 30, hexc(pal["celestial_col"]))
        sky.ellipse(380, 54, 23, 23, mix(hexc(pal["celestial_col"]), hexc("#2a1020"), 0.55))
        hills(far, 200, 12, hexc(pal["far"]), 5, detail=False)
        # distant castle towers
        for i in range(5):
            x = i * 100 + 20
            h = 70 + (i % 3) * 22
            far.rect(x, 210 - h, 22, h, hexc(pal["far"]))
            far.rect(x - 4, 210 - h - 8, 30, 8, hexc(pal["far"]))
            far.rect(x + 8, 210 - h - 18, 6, 12, hexc(pal["far"]))
            for j in range(3):
                far.rect(x + 4 + j * 7, 190 - h + j * 6, 3, 6, mix(hexc(pal["far"]), hexc("#ff9a6a"), 0.4))
        hills(mid, 245, 10, hexc(pal["mid"]), 17, detail=False)
        mid.rect(0, 248, 480, 22, hexc(pal["near"]))
        for i in range(10):
            mid.rect(i * 50, 230, 10, 40, hexc(pal["near"]))
            mid.rect(i * 50 - 3, 226, 16, 6, hexc(pal["near"]))

    # foreground fringe (near layer) - silhouette plants / rocks
    if theme in ("forest", "meadow", "ancient"):
        for i in range(14):
            x = i * 36 + rnd.randrange(12)
            h = 18 + rnd.randrange(26)
            col = hexc(pal["near"])
            near.line(x, 270, x - 8, 270 - h, col)
            near.line(x + 2, 270, x + 10, 270 - h, col)
            near.rect(x - 1, 250, 3, 20, col)
    elif theme == "snow":
        for i in range(12):
            x = i * 42
            near.ellipse(x, 264, 26, 10, hexc(pal["near"]))
    elif theme == "desert":
        for i in range(6):
            x = i * 90 + 20
            near.rect(x, 250, 4, 20, hexc(pal["near"]))
            near.line(x + 2, 252, x - 8, 242, hexc(pal["near"]))
            near.line(x + 2, 256, x + 12, 244, hexc(pal["near"]))
    elif theme == "crystal":
        for i in range(6):
            x = i * 90
            crystal_spire(near, x, 275, 20 + rnd.randrange(16), hexc(pal["near"]))
    else:
        for i in range(8):
            x = i * 66
            near.ellipse(x, 272, 30, 12, hexc(pal["near"]))

    for layer, name in ((sky, "sky"), (far, "far"), (mid, "mid"), (near, "near")):
        path = os.path.join(ASSETS, "backgrounds", theme, f"{name}.png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        layer.save(path)


# ------------------------------------------------------------------- props

def prop_tree(theme, variant=0):
    pal = THEMES[theme]
    c = Canvas(48, 72)
    rnd = random.Random(theme + str(variant))
    if theme in ("forest", "snow"):
        trunk = hexc("#4a3528")
        c.rect(21, 50, 6, 22, trunk)
        for i in range(5):
            y = 12 + i * 10
            w = 22 - i * 3
            c.line(24 - w, y + 10, 24, y, hexc(pal["top_d"] if i % 2 else pal["mid"]))
            c.line(24 + w, y + 10, 24, y, hexc(pal["top_d"] if i % 2 else pal["mid"]))
            c.rect(24 - w, y + 8, w * 2 + 1, 3, hexc(pal["mid"]))
        if theme == "snow":
            for i in range(4):
                c.rect(8 + i * 3, 16 + i * 12, 32 - i * 6, 2, hexc("#e8f4ff"))
    elif theme == "meadow":
        c.rect(21, 44, 6, 28, hexc("#5a3f2a"))
        for i in range(6):
            c.ellipse(24 + rnd.randrange(-14, 14), 30 + rnd.randrange(-14, 10), 12, 9, hexc(pal["mid"]))
        c.ellipse(24, 26, 16, 12, hexc(pal["far"]))
    elif theme in ("moon", "ancient"):
        c.rect(21, 40, 6, 32, hexc(pal["mid"]))
        for i in range(4):
            c.line(24, 46 + i * 7, 8, 36 + i * 7, hexc(pal["mid"]))
            c.line(24, 46 + i * 7, 40, 36 + i * 7, hexc(pal["mid"]))
        c.ellipse(24, 22, 20, 14, hexc(pal["far"]))
        c.ellipse(24, 18, 16, 10, hexc(pal["mid"]))
        if theme == "moon":
            for i in range(5):
                c.set(10 + i * 7, 20 + rnd.randrange(6), hexc("#dff4ff"))
    elif theme == "swamp":
        c.rect(22, 20, 4, 52, hexc(pal["mid"]))
        for i in range(5):
            c.line(24, 28 + i * 8, 8 + rnd.randrange(8), 20 + i * 8, hexc(pal["mid"]))
            c.line(24, 32 + i * 8, 40 - rnd.randrange(8), 22 + i * 8, hexc(pal["mid"]))
        c.ellipse(24, 60, 16, 5, hexc(pal["top_d"]))
    elif theme == "desert":
        c.rect(22, 40, 5, 32, hexc("#8a6a42"))
        for i in range(4):
            c.line(24, 40, 6 + i * 2, 30 - i * 6, hexc(pal["mid"]))
            c.line(24, 40, 42 - i * 2, 30 - i * 6, hexc(pal["mid"]))
    elif theme == "crystal":
        for i in range(4):
            c.line(24, 68, 8 + i * 8, 18 + rnd.randrange(20), hexc(pal["accent"]))
            c.line(24, 68, 16 + i * 6, 30 + rnd.randrange(20), hexc(pal["top"]))
    elif theme == "castle":
        c.rect(20, 30, 8, 42, hexc(pal["wall"]))
        c.rect(14, 26, 20, 8, hexc(pal["top_d"]))
        c.rect(18, 20, 12, 8, hexc(pal["wall"]))
        c.rect(22, 12, 4, 10, hexc(pal["accent"]))
    return c


def prop_house(theme="meadow"):
    c = Canvas(72, 72)
    wall = hexc("#8a6a4a") if theme != "castle" else hexc("#4a3a4a")
    roof = hexc("#a5524a") if theme != "castle" else hexc("#5a2a38")
    c.rect(10, 32, 52, 36, wall)
    c.rect(12, 34, 48, 4, shade(wall, 1.15))
    c.line(6, 34, 36, 8, roof, 3)
    c.line(66, 34, 36, 8, roof, 3)
    for i in range(6):
        c.line(8 + i * 3, 34 - i * 4, 36, 10 + i * 2, shade(roof, 0.9))
        c.line(64 - i * 3, 34 - i * 4, 36, 10 + i * 2, shade(roof, 1.1))
    c.rect(30, 48, 12, 20, hexc("#4a3020"))
    c.rect(31, 49, 10, 19, hexc("#6a4630"))
    c.set(39, 58, hexc("#e8c05a"))
    c.rect(16, 42, 10, 10, hexc("#e8c05a"))
    c.rect(17, 43, 8, 8, hexc("#ffe9a8"))
    c.vline(21, 43, 8, hexc("#8a6a3a"))
    c.hline(17, 47, 8, hexc("#8a6a3a"))
    c.rect(46, 42, 9, 9, hexc("#e8c05a"))
    c.rect(47, 43, 7, 7, hexc("#ffe9a8"))
    c.rect(44, 10, 8, 14, hexc("#6a5a5a"))
    c.rect(24, 20, 24, 3, hexc("#6a4a3a"))
    return c


def prop_crystal(size=40, theme="crystal"):
    pal = THEMES[theme]
    c = Canvas(size, size + 8)
    col = hexc(pal["accent"])
    base = size + 6
    c.line(size // 2, base, 6, base - size + 8, col)
    c.line(size // 2, base, size - 6, base - size + 12, col)
    c.line(size // 2, base, size // 2 + 4, base - size, mix(col, hexc("#ffffff"), 0.4))
    c.line(6, base - size + 8, size // 2 + 4, base - size, col)
    c.line(size - 6, base - size + 12, size // 2 + 4, base - size, col)
    c.rect(4, base, size - 8, 4, hexc(pal["ground"]))
    return c


def prop_chest(open_=False):
    c = Canvas(24, 20)
    c.rect(2, 7, 20, 11, hexc("#7a4a2a"))
    c.rect(3, 8, 18, 9, hexc("#9a6236"))
    c.rect(2, 5, 20, 4, hexc("#8a5a32"))
    c.rect(3, 6, 18, 2, hexc("#b07a44"))
    c.rect(10, 7, 4, 5, hexc("#e8c05a"))
    c.set(11, 9, hexc("#6a4a20"))
    if open_:
        c.rect(2, 1, 20, 5, hexc("#6a3a20"))
        c.rect(4, 3, 16, 3, hexc("#2a1a20"))
        c.set(8, 4, hexc("#ffe9a0"))
    return c


def prop_checkpoint(lit=False):
    c = Canvas(20, 40)
    c.rect(8, 12, 4, 27, hexc("#6a4a32"))
    c.rect(2, 32, 16, 4, hexc("#4a3a30"))
    col = hexc("#ffe08a") if lit else hexc("#6a7a8a")
    c.rect(4, 6, 12, 8, hexc("#3a2a30"))
    c.rect(5, 7, 10, 6, col)
    c.set(7, 9, hexc("#fffbe0") if lit else hexc("#9aa8b8"))
    if lit:
        c.set(3, 4, hexc("#fff2b0"))
        c.set(16, 4, hexc("#fff2b0"))
    return c


def prop_portal():
    c = Canvas(48, 56)
    for i in range(5):
        col = mix(hexc("#6a3a8a"), hexc("#9fe8ff"), i / 4)
        c.ellipse(24, 30, 20 - i * 3, 24 - i * 3, col)
    c.ellipse(24, 30, 7, 11, hexc("#e8fbff"))
    c.rect(6, 52, 36, 4, hexc("#4a3a5a"))
    return c


def prop_torch(theme="castle"):
    c = Canvas(16, 32)
    c.rect(7, 10, 2, 20, hexc("#5a4a42"))
    c.rect(5, 8, 6, 4, hexc("#7a6a5a"))
    c.ellipse(8, 5, 3, 4, hexc("#ff9a4a"))
    c.ellipse(8, 3, 1.6, 2, hexc("#ffe08a"))
    return c


def prop_sign():
    c = Canvas(20, 24)
    c.rect(9, 10, 2, 12, hexc("#6a4a32"))
    c.rect(2, 4, 16, 10, hexc("#a07a4a"))
    c.rect(3, 5, 14, 8, hexc("#c49a62"))
    c.hline(5, 8, 9, hexc("#6a4a32"))
    c.hline(5, 10, 6, hexc("#6a4a32"))
    return c


def prop_grave(theme="swamp"):
    c = Canvas(20, 28)
    c.rect(4, 8, 12, 18, hexc("#7a7a80"))
    c.rect(5, 9, 10, 16, hexc("#9a9aa0"))
    c.rect(9, 2, 2, 8, hexc("#7a7a80"))
    c.rect(6, 5, 8, 2, hexc("#7a7a80"))
    return c


def prop_statue(theme="castle"):
    pal = THEMES[theme]
    c = Canvas(32, 52)
    col = hexc(pal["wall"])
    c.rect(4, 42, 24, 10, shade(col, 0.8))
    c.rect(8, 26, 16, 18, col)
    c.ellipse(16, 20, 8, 8, col)
    c.rect(12, 8, 8, 12, col)
    c.rect(2, 24, 6, 14, col)
    c.rect(24, 22, 6, 16, col)
    c.set(13, 20, hexc("#ff8a6a"))
    c.set(19, 20, hexc("#ff8a6a"))
    c.rect(10, 44, 12, 2, shade(col, 1.2))
    return c


def prop_bush(theme="forest"):
    pal = THEMES[theme]
    c = Canvas(28, 20)
    c.ellipse(14, 12, 13, 8, hexc(pal["mid"]))
    c.ellipse(9, 10, 8, 6, hexc(pal["far"]))
    c.ellipse(19, 9, 8, 6, hexc(pal["far"]))
    for i in range(5):
        c.set(6 + i * 4, 6 + (i % 2), hexc(pal["accent"]))
    return c


def build_props():
    made = {}
    for theme in ORDER:
        made[theme] = {}
        for v in range(2):
            made[theme][f"tree{v}"] = prop_tree(theme, v)
        made[theme]["bush"] = prop_bush(theme)
        made[theme]["crystal"] = prop_crystal(40, theme)
        made[theme]["statue"] = prop_statue(theme)
        made[theme]["torch"] = prop_torch(theme)
        made[theme]["grave"] = prop_grave(theme)
        for name, cv in made[theme].items():
            cv.save(os.path.join(ASSETS, "props", theme, f"{name}.png"))
    for name, cv in (("house", prop_house()), ("chest", prop_chest()),
                     ("chest_open", prop_chest(True)),
                     ("checkpoint", prop_checkpoint()), ("checkpoint_lit", prop_checkpoint(True)),
                     ("portal", prop_portal()), ("sign", prop_sign())):
        cv.save(os.path.join(ASSETS, "props", "common", f"{name}.png"))


def build_ambient():
    # particles
    specs = {
        "leaf": (5, 4, "#8fbf5a"), "leaf_warm": (5, 4, "#d8a45a"),
        "snow": (3, 3, "#eef8ff"), "sand": (2, 2, "#e0c088"),
        "spark": (3, 3, "#9fe8ff"), "ember": (3, 3, "#ff9a4a"),
        "rain": (2, 9, "#9fc8e8"), "bubble": (4, 4, "#9fe0d8"),
        "firefly": (3, 3, "#f8f0a0"), "petal": (4, 4, "#f0a8c0"),
        "dust": (3, 3, "#d8d0b8"), "star": (5, 5, "#fff0a0"),
    }
    for name, (w, h, col) in specs.items():
        c = Canvas(w, h)
        if name == "rain":
            c.rect(0, 0, 1, h, hexc(col))
            c.rect(1, 2, 1, h - 2, mix(hexc(col), hexc("#ffffff"), 0.3))
        elif name in ("leaf", "leaf_warm", "petal"):
            c.ellipse(w // 2, h // 2, w / 2, h / 2.4, hexc(col))
            c.set(w // 2, h // 2, shade(hexc(col), 1.2))
        else:
            c.ellipse(w // 2, h // 2, w / 2, h / 2, hexc(col))
            c.set(w // 2, h // 2, mix(hexc(col), hexc("#ffffff"), 0.6))
        c.save(os.path.join(ASSETS, "effects", f"p_{name}.png"))
    # magic and combat effects
    def star_burst(size, col, core):
        c = Canvas(size, size)
        cx = cy = size // 2
        for a in range(0, 360, 45):
            r = math.radians(a)
            c.line(cx, cy, cx + math.cos(r) * size * 0.45, cy + math.sin(r) * size * 0.45, hexc(col))
        c.ellipse(cx, cy, size * 0.22, size * 0.22, hexc(core))
        return c
    star_burst(16, "#ffe08a", "#ffffff").save(os.path.join(ASSETS, "effects", "fx_star.png"))
    star_burst(20, "#9fe8ff", "#ffffff").save(os.path.join(ASSETS, "effects", "fx_bolt.png"))
    for i, size in enumerate((10, 16, 24)):
        c = Canvas(size, size)
        c.ellipse(size // 2, size // 2, size / 2, size / 2, hexc("#fff0b0"))
        c.ellipse(size // 2, size // 2, size / 3, size / 3, hexc("#ffffff"))
        c.save(os.path.join(ASSETS, "effects", f"fx_flash{i}.png"))
    # dust puffs
    for i, size in enumerate((8, 12, 16)):
        c = Canvas(size, size)
        c.ellipse(size // 2, size // 2, size / 2, size / 2.4, hexc("#e8e0c8"))
        c.set(size // 2, size // 2, hexc("#fff8e8"))
        c.save(os.path.join(ASSETS, "effects", f"fx_dust{i}.png"))
    # collectible sparkle ring
    c = Canvas(24, 24)
    for a in range(0, 360, 30):
        r = math.radians(a)
        c.set(12 + math.cos(r) * 9, 12 + math.sin(r) * 9, hexc("#fff0a0"))
    c.save(os.path.join(ASSETS, "effects", "fx_ring.png"))


def main():
    for theme in ORDER:
        build_tileset(theme)
        make_background(theme)
    build_props()
    build_ambient()
    write_json(os.path.join(ASSETS, "themes.json"),
               {k: {"name": k, "palette": v} for k, v in THEMES.items()})
    print("worlds written")


if __name__ == "__main__":
    main()
