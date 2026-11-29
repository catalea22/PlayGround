"""Original chiptune soundtrack + SFX, synthesized with pure Python.

No third-party samples are used.  Tracks are rendered as 16-bit mono WAV,
then encoded to OGG with ffmpeg when available.
"""
from __future__ import annotations

import array
import math
import os
import random
import shutil
import struct
import subprocess
import wave

from art_common import ASSETS, write_json

SR = 22050
TAU = math.pi * 2

SCALES = {
    "major": [0, 2, 4, 5, 7, 9, 11],
    "minor": [0, 2, 3, 5, 7, 8, 10],
    "dorian": [0, 2, 3, 5, 7, 9, 10],
    "phrygian": [0, 1, 3, 5, 7, 8, 10],
    "penta": [0, 3, 5, 7, 10],
}


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def osc(kind, phase, pw=0.5):
    if kind == "sine":
        return math.sin(TAU * phase)
    if kind == "square":
        return 1.0 if (phase % 1.0) < pw else -1.0
    if kind == "tri":
        p = phase % 1.0
        return 4 * abs(p - 0.5) - 1
    if kind == "saw":
        return 2 * (phase % 1.0) - 1
    if kind == "organ":
        return 0.6 * math.sin(TAU * phase) + 0.4 * math.sin(TAU * phase * 2) + 0.2 * math.sin(TAU * phase * 3)
    return 0.0


class Track:
    def __init__(self, seconds):
        self.n = int(SR * seconds)
        self.buf = array.array("f", [0.0]) * self.n

    def add(self, start, dur, freq, kind="square", vol=0.2, attack=0.01,
            decay=0.1, sustain=0.7, release=0.1, vib=0.0, pw=0.5,
            slide=0.0):
        s0 = int(start * SR)
        ns = int(dur * SR)
        if s0 >= self.n:
            return
        ns = min(ns, self.n - s0)
        phase = 0.0
        for i in range(ns):
            t = i / SR
            f = freq * (1.0 + slide * (t / max(dur, 0.001)))
            if vib:
                f *= 1.0 + math.sin(TAU * 5.5 * t) * vib
            phase += f / SR
            env = 1.0
            if t < attack:
                env = t / max(attack, 1e-4)
            elif t > dur - release:
                env = max(0.0, (dur - t) / max(release, 1e-4))
            env *= sustain + (1 - sustain) * math.exp(-t / max(decay, 1e-4))
            self.buf[s0 + i] += osc(kind, phase, pw) * vol * env

    def noise(self, start, dur, vol=0.2, tone=0.0, decay=0.1):
        s0 = int(start * SR)
        ns = min(int(dur * SR), self.n - s0)
        rnd = random.Random(int(start * 1000) + 7)
        last = 0.0
        for i in range(ns):
            t = i / SR
            v = rnd.uniform(-1, 1)
            last = last * tone + v * (1 - tone)
            env = math.exp(-t / max(decay, 1e-4))
            self.buf[s0 + i] += last * vol * env

    def kick(self, start, vol=0.5):
        s0 = int(start * SR)
        ns = min(int(0.16 * SR), self.n - s0)
        phase = 0.0
        for i in range(ns):
            t = i / SR
            f = 110 * math.exp(-t * 30) + 40
            phase += f / SR
            env = math.exp(-t * 22)
            self.buf[s0 + i] += math.sin(TAU * phase) * vol * env

    def echo(self, delay=0.28, amount=0.25, taps=3):
        d = int(delay * SR)
        for t in range(1, taps + 1):
            off = d * t
            g = amount ** t
            for i in range(self.n - 1, off - 1, -1):
                self.buf[i] += self.buf[i - off] * g * 0.4

    def normalize(self, peak=0.82):
        mx = max(1e-6, max(abs(v) for v in self.buf))
        g = peak / mx
        for i in range(self.n):
            v = self.buf[i] * g
            self.buf[i] = math.tanh(v * 1.2) * 0.95

    def write(self, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            data = array.array("h", (int(max(-1, min(1, v)) * 32767) for v in self.buf))
            w.writeframes(data.tobytes())


def chord_notes(root, quality):
    if quality == "maj":
        return [root, root + 4, root + 7]
    if quality == "min":
        return [root, root + 3, root + 7]
    if quality == "dim":
        return [root, root + 3, root + 6]
    if quality == "sus":
        return [root, root + 5, root + 7]
    return [root, root + 7, root + 12]


def render_track(cfg):
    bpm = cfg["bpm"]
    beat = 60 / bpm
    bars = cfg["bars"]
    bars_per_chord = cfg.get("bars_per_chord", 1)
    prog = cfg["prog"]
    scale = SCALES[cfg.get("scale", "minor")]
    root = cfg["root"]
    t = Track(bars * 4 * beat + 1.5)
    rnd = random.Random(cfg["seed"])
    lead = cfg.get("lead", "square")
    lead_vol = cfg.get("lead_vol", 0.16)
    motif = cfg["motif"]
    motif_len = sum(d for _, d in motif)

    for bar in range(bars):
        bt = bar * 4 * beat
        ch = prog[(bar // bars_per_chord) % len(prog)]
        root_n, qual = ch
        notes = chord_notes(root + root_n, qual)
        # pad
        if cfg.get("pad"):
            for n in notes:
                t.add(bt, 4 * beat, midi(n + 12), cfg.get("pad_kind", "tri"),
                      vol=cfg.get("pad_vol", 0.05), attack=0.2, release=0.4,
                      sustain=0.9, decay=2.0)
        # bass
        for b in cfg.get("bass_pat", [0, 2]):
            t.add(bt + b * beat, beat * 0.9, midi(notes[0] - 12), "tri",
                  vol=cfg.get("bass_vol", 0.22), attack=0.005, decay=0.4,
                  sustain=0.6, release=0.08)
        # arpeggio
        if cfg.get("arp"):
            for i in range(8):
                n = notes[i % 3] + (12 if (i // 3) % 2 else 0)
                t.add(bt + i * beat / 2, beat * 0.42, midi(n + 12), cfg.get("arp_kind", "square"),
                      vol=cfg.get("arp_vol", 0.045), attack=0.002, decay=0.12,
                      sustain=0.3, release=0.05, pw=0.25)
        # drums
        if cfg.get("drums"):
            if bar % 2 == 0:
                t.kick(bt, cfg.get("kick_vol", 0.35))
                t.kick(bt + 2 * beat, cfg.get("kick_vol", 0.3) * 0.8)
            t.noise(bt + beat, 0.1, cfg.get("snare_vol", 0.12), 0.2, 0.05)
            t.noise(bt + 3 * beat, 0.1, cfg.get("snare_vol", 0.1), 0.2, 0.05)
            for i in range(8):
                t.noise(bt + i * beat / 2, 0.03, cfg.get("hat_vol", 0.03), 0.9, 0.01)
        # melody: play motif with chord-aware transposition
        pos = 0.0
        idx = 0
        while pos < 4 * beat - 1e-6:
            deg, dur = motif[idx % len(motif)]
            idx += 1
            octv = 12 * (deg // len(scale))
            note = scale[deg % len(scale)] + 12 * octv
            # snap chord tones on strong beats
            n = root + root_n + note + cfg.get("lead_oct", 12)
            t.add(bt + pos, dur * beat * 0.95, midi(n), lead, vol=lead_vol,
                  attack=0.01, decay=cfg.get("lead_decay", 0.3), sustain=0.65,
                  release=0.08, vib=cfg.get("vib", 0.004), pw=0.35)
            pos += dur * beat

    if cfg.get("echo"):
        t.echo(cfg.get("echo_delay", 0.3), cfg.get("echo_amt", 0.22))
    t.normalize(cfg.get("peak", 0.8))
    wav = os.path.join(ASSETS, "audio", "music", cfg["id"] + ".wav")
    t.write(wav)
    ogg = os.path.join(ASSETS, "audio", "music", cfg["id"] + ".ogg")
    ff = shutil.which("ffmpeg")
    if ff:
        subprocess.run([ff, "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis",
                        "-q:a", "4", ogg], check=False)
        if os.path.exists(ogg):
            os.remove(wav)
            return ogg
    return wav


TRACKS = [
    dict(id="menu", bpm=72, bars=12, root=57, scale="minor", prog=[(0, "min"), (8, "maj"), (3, "maj"), (10, "maj")],
         motif=[(0, 1), (2, 1), (4, 2), (3, 1), (2, 1), (0, 2)], lead="tri", pad=True, arp=True,
         pad_vol=0.07, echo=True, seed=1, lead_oct=12, lead_vol=0.14),
    dict(id="forest", bpm=88, bars=16, root=60, scale="major", prog=[(0, "maj"), (5, "maj"), (9, "min"), (7, "maj")],
         motif=[(0, 1), (2, 1), (4, 1.5), (2, 0.5), (3, 2), (4, 1), (6, 1), (4, 2)], lead="tri",
         pad=True, arp=True, echo=True, seed=2, lead_oct=12),
    dict(id="meadow", bpm=112, bars=16, root=62, scale="major", prog=[(0, "maj"), (7, "maj"), (9, "min"), (5, "maj")],
         motif=[(4, 0.5), (6, 0.5), (4, 0.5), (2, 0.5), (0, 1), (2, 0.5), (4, 0.5), (5, 1), (4, 1), (2, 2)],
         lead="square", drums=True, bass_pat=[0, 1.5, 2, 3], arp=True, seed=3, lead_vol=0.14),
    dict(id="moon", bpm=64, bars=16, root=53, scale="minor", prog=[(0, "min"), (8, "maj"), (5, "min"), (3, "maj")],
         motif=[(0, 2), (2, 1), (4, 1), (3, 2), (2, 1), (0, 1)], lead="tri", pad=True,
         arp=True, echo=True, echo_amt=0.35, seed=4, lead_oct=24, lead_vol=0.12, arp_vol=0.03),
    dict(id="swamp", bpm=58, bars=16, root=50, scale="phrygian", prog=[(0, "min"), (1, "maj"), (0, "min"), (8, "maj")],
         motif=[(0, 2), (1, 2), (3, 1), (2, 1), (0, 2)], lead="tri", pad=True,
         echo=True, echo_amt=0.3, seed=5, lead_vol=0.12, drums=True, snare_vol=0.04, hat_vol=0.015),
    dict(id="crystal", bpm=76, bars=16, root=64, scale="major", prog=[(0, "maj"), (9, "min"), (5, "maj"), (7, "maj")],
         motif=[(0, 0.5), (2, 0.5), (4, 0.5), (6, 0.5), (7, 1), (4, 1), (2, 2)], lead="sine",
         arp=True, pad=True, echo=True, echo_amt=0.4, seed=6, lead_oct=24, lead_vol=0.12, arp_vol=0.035),
    dict(id="snow", bpm=66, bars=16, root=57, scale="minor", prog=[(0, "min"), (5, "min"), (8, "maj"), (3, "maj")],
         motif=[(4, 2), (3, 1), (2, 1), (0, 2), (2, 1), (4, 1)], lead="tri", pad=True,
         echo=True, seed=7, lead_oct=12, lead_vol=0.13, arp=True, arp_vol=0.025),
    dict(id="ancient", bpm=84, bars=16, root=55, scale="dorian", prog=[(0, "min"), (3, "maj"), (0, "min"), (10, "maj")],
         motif=[(0, 1), (3, 1), (4, 2), (2, 1), (0, 1), (4, 2)], lead="organ", pad=True,
         drums=True, bass_vol=0.24, seed=8, lead_vol=0.12, lead_oct=12),
    dict(id="desert", bpm=100, bars=16, root=52, scale="phrygian", prog=[(0, "min"), (1, "maj"), (0, "min"), (7, "min")],
         motif=[(0, 1), (1, 0.5), (3, 0.5), (4, 1), (3, 1), (1, 2)], lead="saw", drums=True,
         arp=True, seed=9, lead_vol=0.11, lead_oct=12),
    dict(id="storm", bpm=132, bars=16, root=48, scale="minor", prog=[(0, "min"), (3, "maj"), (5, "min"), (7, "maj")],
         motif=[(0, 0.5), (0, 0.5), (2, 0.5), (3, 0.5), (4, 1), (3, 0.5), (2, 0.5), (0, 1)],
         lead="square", drums=True, bass_pat=[0, 1, 2, 3], arp=True, seed=10, lead_vol=0.13),
    dict(id="castle", bpm=70, bars=16, root=45, scale="minor", prog=[(0, "min"), (1, "maj"), (0, "min"), (8, "maj")],
         motif=[(0, 2), (0, 1), (3, 1), (2, 2), (0, 2)], lead="organ", pad=True,
         drums=True, seed=11, lead_vol=0.14, lead_oct=12, bass_vol=0.26),
    dict(id="kucedra", bpm=144, bars=16, root=41, scale="phrygian", prog=[(0, "min"), (1, "maj"), (0, "min"), (7, "min")],
         motif=[(0, 0.5), (0, 0.5), (1, 0.5), (3, 0.5), (4, 1), (3, 0.5), (4, 0.5), (6, 1), (4, 1)],
         lead="saw", drums=True, bass_pat=[0, 0.5, 1, 2, 2.5, 3], arp=True, seed=12,
         lead_vol=0.14, pad=True, pad_vol=0.04),
    dict(id="ending", bpm=68, bars=16, root=60, scale="major", prog=[(0, "maj"), (7, "maj"), (5, "maj"), (9, "min")],
         motif=[(4, 2), (2, 1), (4, 1), (5, 2), (4, 1), (2, 1), (0, 2)], lead="tri",
         pad=True, arp=True, echo=True, seed=13, lead_oct=12, lead_vol=0.14),
]


def render_sfx():
    specs = {
        "jump": ("chirp", 0.16, 420, 720),
        "double_jump": ("chirp", 0.18, 620, 980),
        "land": ("thud", 0.12, 160, 60),
        "coin": ("blip", 0.16, 980, 1480),
        "crystal": ("arp", 0.36, 880, 1760),
        "hit": ("noise", 0.12, 0, 0),
        "hurt": ("buzz", 0.28, 220, 90),
        "magic_star": ("magic", 0.3, 700, 1500),
        "magic_bolt": ("zap", 0.32, 1200, 300),
        "enemy_die": ("noise", 0.26, 0, 0),
        "boss_hit": ("thud", 0.2, 220, 70),
        "boss_roar": ("roar", 0.9, 90, 55),
        "chest": ("arp", 0.5, 660, 1320),
        "checkpoint": ("arp", 0.6, 520, 1560),
        "click": ("blip", 0.06, 700, 820),
        "buy": ("arp", 0.4, 780, 1560),
        "quest": ("arp", 0.7, 600, 1800),
        "level_complete": ("arp", 0.9, 520, 2080),
        "game_over": ("fall", 1.0, 400, 120),
        "dialogue": ("blip", 0.04, 520, 560),
        "portal": ("magic", 0.7, 300, 1200),
        "heal": ("arp", 0.5, 700, 1400),
        "secret": ("arp", 0.8, 900, 2000),
        "achievement": ("arp", 1.0, 660, 2200),
        "victory": ("arp", 1.6, 520, 2600),
        "splash": ("noise", 0.3, 0, 0),
        "lava": ("noise", 0.4, 0, 0),
        "door": ("thud", 0.5, 120, 60),
        "select": ("blip", 0.08, 600, 700),
    }
    for name, (kind, dur, f0, f1) in specs.items():
        t = Track(dur)
        n = t.n
        if kind == "chirp":
            for i in range(n):
                x = i / n
                f = f0 + (f1 - f0) * x
                ph = (i * f / SR) % 1.0
                t.buf[i] = (1 if ph < 0.5 else -1) * 0.25 * math.exp(-x * 3)
        elif kind == "thud":
            for i in range(n):
                x = i / n
                f = f0 + (f1 - f0) * x
                t.buf[i] = math.sin(TAU * (i * f / SR)) * 0.45 * math.exp(-x * 6)
        elif kind == "blip":
            for i in range(n):
                x = i / n
                f = f0 if x < 0.5 else f1
                ph = (i * f / SR) % 1.0
                t.buf[i] = (1 if ph < 0.5 else -1) * 0.22 * math.exp(-x * 4)
        elif kind == "arp":
            notes = [0, 4, 7, 12, 16, 19]
            seg = n // 6
            for k in range(6):
                f = f0 * 2 ** (notes[k] / 12)
                for i in range(seg):
                    x = i / seg
                    ph = (i * f / SR) % 1.0
                    t.buf[k * seg + i] += (1 if ph < 0.5 else -1) * 0.18 * math.exp(-x * 3)
        elif kind == "noise":
            rnd = random.Random(name)
            for i in range(n):
                x = i / n
                t.buf[i] = rnd.uniform(-1, 1) * 0.35 * math.exp(-x * 6)
        elif kind == "buzz":
            for i in range(n):
                x = i / n
                f = f0 + (f1 - f0) * x
                t.buf[i] = (0.5 * (1 if (i * f / SR) % 1 < 0.3 else -1)) * 0.3 * math.exp(-x * 3)
        elif kind == "magic":
            for i in range(n):
                x = i / n
                f = f0 * (1 + x * 2)
                t.buf[i] = math.sin(TAU * (i * f / SR) + math.sin(i / 9.0) * 2) * 0.25 * math.exp(-x * 2.5)
        elif kind == "zap":
            rnd = random.Random(name)
            for i in range(n):
                x = i / n
                f = f0 * (1 - x) + f1 * x
                t.buf[i] = (math.sin(TAU * (i * f / SR)) * 0.4 + rnd.uniform(-0.2, 0.2)) * math.exp(-x * 3)
        elif kind == "roar":
            for i in range(n):
                x = i / n
                f = f0 * (1 + 0.4 * math.sin(x * 12))
                t.buf[i] = (math.sin(TAU * (i * f / SR)) + 0.5 * math.sin(TAU * (i * f * 1.5 / SR))) * 0.4 * (1 - x) ** 1.5
        elif kind == "fall":
            for i in range(n):
                x = i / n
                f = f0 * (1 - x) + f1 * x
                t.buf[i] = (1 if (i * f / SR) % 1 < 0.5 else -1) * 0.22 * (1 - x)
        t.normalize(0.7)
        t.write(os.path.join(ASSETS, "audio", "sfx", name + ".wav"))


def main():
    for cfg in TRACKS:
        path = render_track(cfg)
        print("music:", os.path.basename(path))
    render_sfx()
    write_json(os.path.join(ASSETS, "audio", "audio.json"),
               {"music": [c["id"] for c in TRACKS]})
    print("audio done")


if __name__ == "__main__":
    main()
