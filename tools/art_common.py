"""Shared pixel-art helpers for the MOTRAT E HUMBURA asset pipeline.

Everything is drawn at native pixel resolution with a tiny software rasteriser
so the result stays crisp and palette-controlled.  No external art is used.
"""
from __future__ import annotations

import math
import os
import random
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")


def clamp(v, a, b):
    return max(a, min(b, v))


class Canvas:
    """A sparse pixel canvas.  Pixels are stored as RGBA tuples."""

    def __init__(self, w, h):
        self.w = w
        self.h = h
        self.px = {}

    def set(self, x, y, c):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h and c is not None:
            self.px[(x, y)] = c

    def get(self, x, y):
        return self.px.get((int(x), int(y)))

    def rect(self, x, y, w, h, c):
        for yy in range(int(y), int(y + h)):
            for xx in range(int(x), int(x + w)):
                self.set(xx, yy, c)

    def hline(self, x, y, w, c):
        self.rect(x, y, w, 1, c)

    def vline(self, x, y, h, c):
        self.rect(x, y, 1, h, c)

    def ellipse(self, cx, cy, rx, ry, c):
        for yy in range(int(cy - ry), int(cy + ry + 1)):
            for xx in range(int(cx - rx), int(cx + rx + 1)):
                dx = (xx + 0.5 - cx) / max(0.001, rx)
                dy = (yy + 0.5 - cy) / max(0.001, ry)
                if dx * dx + dy * dy <= 1.0:
                    self.set(xx, yy, c)

    def line(self, x0, y0, x1, y1, c, width=1):
        x0, y0, x1, y1 = int(x0), int(y0), int(x1), int(y1)
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx + dy
        while True:
            if width <= 1:
                self.set(x0, y0, c)
            else:
                self.rect(x0, y0, width, width, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def blit(self, other, dx=0, dy=0):
        for (x, y), c in other.px.items():
            self.set(x + dx, y + dy, c)

    def copy(self):
        c = Canvas(self.w, self.h)
        c.px = dict(self.px)
        return c

    def tint(self, mapping):
        c = self.copy()
        c.px = {k: mapping.get(v, v) for k, v in c.px.items()}
        return c

    def outline(self, color, diagonal=False):
        """Add a 1px border around the current silhouette."""
        add = {}
        offsets = [(-1, 0), (1, 0), (0, -1), (0, 1)]
        if diagonal:
            offsets += [(-1, -1), (1, -1), (-1, 1), (1, 1)]
        for (x, y) in self.px.keys():
            for ox, oy in offsets:
                p = (x + ox, y + oy)
                if 0 <= p[0] < self.w and 0 <= p[1] < self.h and p not in self.px:
                    add[p] = color
        self.px.update(add)
        return self

    def flip(self):
        c = Canvas(self.w, self.h)
        for (x, y), col in self.px.items():
            c.px[(self.w - 1 - x, y)] = col
        return c

    def shadow(self, color):
        """Darken the bottom-right edge of the silhouette."""
        add = {}
        for (x, y) in self.px.keys():
            if (x + 1, y + 1) not in self.px:
                add[(x, y)] = color
        self.px.update(add)
        return self

    def image(self):
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        px = img.load()
        for (x, y), c in self.px.items():
            px[x, y] = c if len(c) == 4 else (*c[:3], 255)
        return img

    def save(self, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        self.image().save(path)


def hexc(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def mix(c1, c2, t):
    return tuple(int(c1[i] * (1 - t) + c2[i] * t) for i in range(3)) + (255,)


def shade(c, f):
    return (clamp(int(c[0] * f), 0, 255), clamp(int(c[1] * f), 0, 255),
            clamp(int(c[2] * f), 0, 255), 255)


def dither_rect(cv, x, y, w, h, c1, c2, amount=0.5, seed=0):
    rnd = random.Random(seed)
    for yy in range(int(y), int(y + h)):
        for xx in range(int(x), int(x + w)):
            cv.set(xx, yy, c1 if rnd.random() > amount else c2)


def noise_rect(cv, x, y, w, h, base, variants, seed=0, density=0.18):
    rnd = random.Random(seed)
    for yy in range(int(y), int(y + h)):
        for xx in range(int(x), int(x + w)):
            c = base
            if rnd.random() < density:
                c = variants[rnd.randrange(len(variants))]
            cv.set(xx, yy, c)


def save_sheet(frames, cols, frame_w, frame_h, path, bg=None):
    """Pack a list of canvases into a grid sheet."""
    rows = math.ceil(len(frames) / cols)
    img = Image.new("RGBA", (cols * frame_w, rows * frame_h), bg or (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        x = (i % cols) * frame_w
        y = (i // cols) * frame_h
        img.alpha_composite(fr.image(), (x, y))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    return img


def write_json(path, data):
    import json
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
