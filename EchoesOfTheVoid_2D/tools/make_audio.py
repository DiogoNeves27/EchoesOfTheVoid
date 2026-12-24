"""Synthesises every sound and the music loops. Standard library only:  python tools/make_audio.py"""
import functools
import math
import os
import random
import re
import sys
import struct
import wave
from concurrent.futures import ProcessPoolExecutor

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
RATE = 22050
rnd = random.Random(3)


def write(name, data):
    peak = max(1e-6, max(abs(v) for v in data))
    gain = min(1.0, 0.89 / peak)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(v * gain * 32767)) for v in data))


def voice(dur, f0, f1=None, shape="sine", vol=0.5, attack=0.004, decay=3.0, noise=0.0, lp=1.0):
    """A pitch glide with a percussive envelope, plus low-passed noise."""
    n = int(dur * RATE)
    f1 = f0 if f1 is None else f1
    out, phase, held = [], 0.0, 0.0
    for i in range(n):
        k = i / n
        phase += (f0 * (f1 / f0) ** k) / RATE
        x = phase % 1.0
        s = {"sine": math.sin(x * math.tau), "square": 1.0 if x < 0.5 else -1.0, "saw": 2 * x - 1,
             "tri": 4 * abs(x - 0.5) - 1}[shape]
        held += (rnd.uniform(-1, 1) - held) * lp
        env = min(1.0, i / (attack * RATE + 1)) * (1 - k) ** decay
        out.append((s * (1 - noise) + held * noise) * env * vol)
    return out


def mix(*parts):
    """parts: (start seconds, samples)"""
    total = max(int(t * RATE) + len(s) for t, s in parts)
    out = [0.0] * total
    for t, s in parts:
        o = int(t * RATE)
        for i, v in enumerate(s):
            out[o + i] += v
    return out


def arpeggio(notes, step, dur, shape="tri", vol=0.4):
    return mix(*[(i * step, voice(dur, f, f, shape, vol, decay=2.0)) for i, f in enumerate(notes)])


def sounds():
    s = {
        "arc": mix((0, voice(0.14, 900, 260, "tri", 0.35, noise=0.55, lp=0.45))),
        "shard": voice(0.08, 1250, 1900, "sine", 0.3),
        "drone": voice(0.07, 680, 420, "square", 0.16),
        "lance": mix((0, voice(0.22, 420, 80, "saw", 0.35, noise=0.3, lp=0.6)), (0, voice(0.1, 1600, 500, "sine", 0.25))),
        "nova": mix((0, voice(0.4, 130, 40, "sine", 0.8, decay=2.0)), (0, voice(0.3, 300, 60, "sine", 0.4, noise=0.9, lp=0.12))),
        "hit": voice(0.05, 260, 120, "square", 0.18, noise=0.6, lp=0.7),
        "die": voice(0.16, 300, 55, "saw", 0.5, noise=0.5, lp=0.3),
        "frag": voice(0.07, 1100, 1650, "sine", 0.25),
        "heal": arpeggio([523, 659, 784], 0.06, 0.2),
        "ouch": mix((0, voice(0.3, 180, 60, "square", 0.45, noise=0.35, lp=0.25))),
        "shield": mix((0, voice(0.35, 640, 620, "tri", 0.45)), (0, voice(0.25, 1280, 1260, "sine", 0.2))),
        "level": arpeggio([392, 523, 659, 784, 1047], 0.075, 0.35),
        "pick": arpeggio([659, 988], 0.07, 0.22),
        "charge": voice(0.45, 110, 330, "saw", 0.5, attack=0.3, decay=0.6, noise=0.2, lp=0.2),
        "spit": voice(0.18, 520, 170, "tri", 0.35, noise=0.35, lp=0.4),
        "lunge": voice(0.22, 140, 420, "saw", 0.7, noise=0.5, lp=0.3),
        "slam": mix((0, voice(0.35, 110, 35, "sine", 0.8, decay=2.2)), (0, voice(0.2, 90, 40, "square", 0.25, noise=0.8, lp=0.1))),
        "roar": mix((0, voice(1.3, 90, 42, "saw", 0.6, attack=0.15, decay=1.2, noise=0.45, lp=0.08)),
                    (0.1, voice(1.0, 134, 61, "square", 0.25, attack=0.2, decay=1.4))),
        "victory": mix((0, arpeggio([392, 494, 587, 784], 0.16, 0.5)), (0.7, voice(1.8, 784, 784, "tri", 0.35, decay=1.5)),
                       (0.7, voice(1.8, 494, 494, "tri", 0.25, decay=1.5)), (0.7, voice(1.8, 196, 196, "sine", 0.35, decay=1.5))),
        "defeat": mix((0, arpeggio([392, 311, 262, 196], 0.28, 0.6, "tri", 0.4)), (0.8, voice(1.6, 65, 60, "sine", 0.6, decay=1.2))),
        "boss_down": mix((0, voice(2.4, 200, 28, "saw", 0.55, decay=1.0, noise=0.6, lp=0.06)), (0, voice(0.8, 1400, 90, "sine", 0.3)),
                         *[(0.25 * i, voice(0.4, 100 - i * 8, 30, "sine", 0.6)) for i in range(6)]),
        "move": voice(0.04, 700, 700, "tri", 0.2),
        "confirm": arpeggio([523, 784], 0.05, 0.14),
        "back": arpeggio([523, 349], 0.05, 0.14),
        "deny": voice(0.16, 150, 140, "square", 0.25),
    }
    for name, data in s.items():
        write(name, data)


def note(semi, base=55.0):
    return base * 2 ** (semi / 12)


@functools.lru_cache(maxsize=None)
def held_note(dur, f, shape, vol, attack, decay):
    return voice(dur, f, f, shape, vol, attack=attack, decay=decay)


def music(name, bpm, roots, beat_vol, lead_vol, seed, scale=(0, 3, 5, 7, 10, 12, 15), lead="tri", figure=(0, 7, 12, 15, 12, 7), drum=(1, 3, 5, 7)):
    """A loop of four sections, eight bars each: the ground, a melody over it, a turn to another key with a running
    figure, then everything together. Tails wrap round, so the end runs into the start."""
    r = random.Random(seed)
    rnd.seed(seed)
    beat = 60.0 / bpm
    total = int(beat * 128 * RATE)
    out = [0.0] * total

    def add(t, samples):
        o = int(t * RATE)
        for i, v in enumerate(samples):
            out[(o + i) % total] += v

    motif = [(b, r.randrange(7)) for b in (0, 1.5, 2, 3, 4, 5.5, 6) if b == 0 or r.random() < 0.75]
    for section in range(4):
        chords = [x + 5 for x in roots[2:] + roots[:2]] if section == 2 else roots
        for c, root in enumerate(chords):
            t = (section * 4 + c) * 8 * beat
            for semi, v in ((0, 0.16), (7, 0.1), (12, 0.08), (12 + scale[1], 0.05)):
                f = note(root + semi, 110.0)
                for detune in (0.997, 1.003):
                    add(t, held_note(beat * 10, f * detune, "tri", v * 0.5, beat * 2, 0.8))
            if section in (1, 3):  # the melody, answered an octave up the second time round
                for b, step in motif:
                    f = note(root + scale[(step + c) % 7], 440.0 if section == 1 or c % 2 == 0 else 880.0)
                    add(t + b * beat, held_note(beat * 2.2, f, lead, lead_vol * (1.2 if lead == "tri" else 1.5 if lead == "sine" else 0.6), 0.015, 3.0))
            for b in range(8):
                add(t + b * beat, held_note(beat * 0.9, note(root), "sine", beat_vol, 0.004, 3.0))
                if beat_vol > 0.3 and b in drum:
                    add(t + b * beat, voice(0.08, 200, 100, "sine", beat_vol * 0.4, noise=0.8, lp=0.35))
                if section >= 2:  # running eighths
                    for half in (0, 0.5):
                        f = note(root + figure[(b * 2 + int(half * 2)) % len(figure)], 220.0)
                        add(t + (b + half) * beat, held_note(beat * 0.6, f, "tri", lead_vol * 0.55, 0.006, 3.5))
                        if beat_vol > 0.3:
                            add(t + (b + half) * beat, voice(0.03, 4000, 3000, "sine", beat_vol * 0.12, noise=0.95, lp=0.9))
                if section != 1 and r.random() < 0.4:  # stray bells
                    f = note(root + r.choice(scale), 440.0)
                    add(t + (b + r.choice((0, 0.5))) * beat, held_note(beat * 2.5, f, "sine", lead_vol, 0.02, 3.0))
    write(name, out)


def more_sounds():
    more = {
        "zap": mix((0, voice(0.14, 1800, 300, "square", 0.22, noise=0.65, lp=0.8))),
        "beam": voice(0.5, 520, 640, "saw", 0.2, attack=0.05, decay=1.2, noise=0.2, lp=0.3),
        "dash": voice(0.2, 260, 760, "sine", 0.7, noise=0.6, lp=0.35),
        "ultimate": mix((0, voice(0.9, 80, 320, "saw", 0.4, attack=0.1, decay=1.4)), (0.1, arpeggio([262, 392, 523, 784], 0.07, 0.5))),
        "power": arpeggio([523, 698, 880, 1175], 0.05, 0.25, "square", 0.22),
        "chest": mix((0, arpeggio([392, 494, 587, 784, 988], 0.08, 0.45)), (0.4, voice(0.6, 1568, 1568, "sine", 0.2, decay=1.6))),
        "portal": voice(0.35, 200, 900, "sine", 0.35, noise=0.2, lp=0.4, decay=1.2),
        "achieve": arpeggio([659, 784, 988, 1319], 0.1, 0.5),
        # the later weapons
        "block": mix((0, voice(0.09, 1500, 1100, "tri", 0.4, noise=0.2, lp=0.7)), (0.02, voice(0.12, 2200, 1900, "sine", 0.18))),
        "bash": voice(0.2, 190, 60, "sine", 0.8, noise=0.45, lp=0.3),
        "glyph": mix((0, voice(0.4, 220, 440, "tri", 0.35, attack=0.08, decay=1.6)), (0.05, voice(0.35, 331, 662, "sine", 0.2, attack=0.08))),
        "raise": voice(0.32, 120, 360, "saw", 0.3, attack=0.05, noise=0.35, lp=0.2, decay=1.6),
        "star": voice(0.16, 1400, 700, "sine", 0.35, noise=0.15, lp=0.6),
        "bounce": voice(0.07, 1700, 2300, "tri", 0.3),
        "needle": voice(0.07, 2600, 900, "square", 0.12, noise=0.5, lp=0.9),
        # heroes
        "rush": voice(0.3, 140, 340, "saw", 0.4, noise=0.5, lp=0.25),
        "phase": voice(0.26, 1300, 240, "sine", 0.4, attack=0.02, noise=0.4, lp=0.5),
        "pulse": mix((0, voice(0.7, 90, 40, "sine", 0.9)), (0, voice(0.6, 660, 110, "tri", 0.35, noise=0.25, lp=0.4))),
        "stasis": mix((0, arpeggio([1568, 1318, 1046, 784, 523], 0.05, 0.6, "sine", 0.3)), (0, voice(0.8, 60, 60, "sine", 0.4, attack=0.2))),
        "bastion": mix((0, voice(0.8, 70, 45, "saw", 0.6, noise=0.4, lp=0.15)), (0.1, voice(0.5, 196, 196, "square", 0.15))),
        "storm": mix((0, voice(0.9, 50, 90, "saw", 0.4, noise=0.75, lp=0.12, decay=1.2)), (0.12, voice(0.25, 2400, 200, "square", 0.22, noise=0.6, lp=0.8)), (0.4, voice(0.3, 1800, 150, "square", 0.2, noise=0.6, lp=0.8))),
        "phalanx": mix(*[(i * 0.07, voice(0.18, 900 + i * 120, 800 + i * 120, "tri", 0.35, noise=0.15, lp=0.7)) for i in range(5)], (0, voice(0.7, 110, 165, "saw", 0.25, decay=1.3))),
        "cuts": mix(*[(i * 0.09, voice(0.11, 2100 - i * 90, 500, "tri", 0.3, noise=0.5, lp=0.7)) for i in range(7)]),
        "converge": voice(1.1, 60, 300, "saw", 0.45, attack=0.3, decay=0.9, noise=0.25, lp=0.15),
        "reclaim": mix((0, arpeggio([196, 247, 294, 392, 494], 0.06, 0.5, "tri", 0.35)), (0, voice(0.7, 330, 80, "saw", 0.2, noise=0.4, lp=0.2))),
        # foes and bosses
        "fire": voice(0.12, 520, 210, "square", 0.16, noise=0.3, lp=0.4),
        "burst": voice(0.4, 150, 40, "sine", 0.8, noise=0.6, lp=0.25),
        "omen": mix((0, voice(1.0, 98, 92, "saw", 0.35, attack=0.15, decay=1.1)), (0.1, voice(0.9, 147, 139, "saw", 0.2, attack=0.15, decay=1.1))),
        "sweep": voice(0.5, 300, 90, "saw", 0.35, attack=0.12, noise=0.35, lp=0.2, decay=1.5),
        "summon": voice(0.55, 90, 260, "tri", 0.45, attack=0.1, noise=0.4, lp=0.15, decay=1.3),
        "phase_up": mix((0, voice(0.9, 65, 130, "saw", 0.5, attack=0.05, noise=0.3, lp=0.2, decay=1.2)), (0.25, voice(0.6, 520, 260, "square", 0.15))),
        # the journey
        "evolve": mix((0, arpeggio([392, 523, 659, 784, 1046, 1318], 0.06, 0.7, "tri", 0.35)), (0.3, voice(0.8, 2093, 2093, "sine", 0.15, decay=1.6)), (0, voice(0.6, 98, 196, "saw", 0.2))),
        "rise": arpeggio([262, 330, 392, 523, 659], 0.08, 0.6, "sine", 0.4),
        "buy": arpeggio([988, 1318], 0.07, 0.25, "square", 0.18),
        "event": mix((0, voice(0.5, 587, 587, "sine", 0.35, decay=1.8)), (0.14, voice(0.6, 880, 880, "sine", 0.3, decay=1.8))),
        "trial": mix((0, voice(0.4, 147, 147, "square", 0.25)), (0.18, voice(0.5, 196, 196, "square", 0.25))),
        "spring": voice(0.8, 440, 880, "sine", 0.35, attack=0.1, noise=0.12, lp=0.6, decay=1.2),
        "cross": mix((0, voice(1.4, 110, 440, "tri", 0.35, attack=0.3, decay=1.0, noise=0.2, lp=0.2)), (0.5, arpeggio([523, 659, 784], 0.12, 0.6, "sine", 0.25))),
        # the far worlds
        "bell": mix((0, voice(1.2, 392, 392, "sine", 0.45, decay=1.8)), (0, voice(0.8, 1081, 1081, "sine", 0.18, decay=2.4)), (0, voice(0.05, 2400, 1200, "tri", 0.3, noise=0.4, lp=0.7))),
        "beat": mix((0, voice(0.16, 74, 48, "sine", 0.9)), (0.2, voice(0.2, 62, 40, "sine", 0.7))),
        "clank": mix((0, voice(0.12, 620, 560, "square", 0.2, noise=0.35, lp=0.6)), (0.01, voice(0.2, 1730, 1700, "sine", 0.16))),
        "tick": voice(0.03, 2100, 1700, "square", 0.25, noise=0.25, lp=0.8),
        # the eight from the far worlds
        "carousel": mix(*[(i * 0.08, voice(0.1, 500 + i * 60, 2300, "sine", 0.2, attack=0.02, noise=0.6, lp=0.5)) for i in range(8)], (0, arpeggio([440, 554, 659, 880], 0.12, 0.5, "tri", 0.3))),
        "rockfall": mix(*[(t, voice(0.5, 90 - i * 8, 34, "saw", 0.45, noise=0.75, lp=0.14)) for i, t in enumerate((0, 0.18, 0.31, 0.5))]),
        "queen": mix((0, voice(1.1, 160, 300, "saw", 0.3, attack=0.3, decay=0.8, noise=0.1, lp=0.4)), (0.1, voice(1.0, 243, 450, "saw", 0.18, attack=0.3, decay=0.8))),
        "broadside": mix((0, voice(0.6, 110, 440, "saw", 0.35, attack=0.25, decay=0.8)), (0.5, voice(0.6, 200, 50, "saw", 0.6, noise=0.5, lp=0.25))),
        "garden": mix((0, voice(0.9, 98, 196, "tri", 0.45, attack=0.15, noise=0.4, lp=0.2)), (0.15, arpeggio([392, 466, 587, 784], 0.1, 0.5, "sine", 0.25))),
        "borrowed": mix(*[(i * 0.09, voice(0.04, 2100 if i % 2 else 1600, 1500, "square", 0.24, noise=0.2, lp=0.8)) for i in range(9)], (0, voice(1.0, 131, 262, "tri", 0.35, attack=0.2))),
        "faces": mix(*[(i * 0.06, voice(0.3, 1400 + i * 170, 1200 + i * 170, "sine", 0.16)) for i in range(7)], (0, voice(0.5, 330, 660, "tri", 0.25, noise=0.2, lp=0.6))),
        "totality": mix((0, voice(1.4, 196, 49, "sine", 0.6, attack=0.1, decay=1.0)), (0.1, voice(1.2, 147, 73, "saw", 0.25, attack=0.3, noise=0.2, lp=0.15, decay=1.0))),
        # what is found, and what lasts
        **{"note%d" % i: mix((0, voice(0.9, f, f, "sine", 0.4, decay=3.5)), (0, voice(0.6, f * 2.01, f * 2.01, "sine", 0.14, decay=5.0)), (0, voice(0.2, f * 3.9, f * 3.8, "tri", 0.08))) for i, f in enumerate((330, 392, 494, 587))},
        "gate": mix((0, voice(0.35, 600, 1500, "sine", 0.22, attack=0.02, noise=0.35, lp=0.5)), (0.08, voice(0.3, 988, 988, "tri", 0.2))),
        "tear": mix((0, voice(1.0, 70, 240, "saw", 0.4, attack=0.3, noise=0.6, lp=0.2)), (0.3, voice(0.8, 900, 180, "sine", 0.2, noise=0.3, lp=0.6))),
        "cage": mix((0, voice(0.12, 1800, 700, "square", 0.25, noise=0.7, lp=0.7)), (0.1, voice(0.3, 420, 160, "tri", 0.4, noise=0.4, lp=0.4)), (0.25, arpeggio([523, 784], 0.1, 0.4, "tri", 0.25))),
        "map": mix((0, voice(0.18, 300, 900, "sine", 0.14, attack=0.03, noise=0.8, lp=0.35)), (0.1, voice(0.2, 1175, 1175, "tri", 0.14))),
        "crest": mix((0, arpeggio([392, 494, 587, 784, 988], 0.11, 0.8, "tri", 0.3)), (0.4, voice(1.2, 196, 196, "saw", 0.2, attack=0.2, decay=1.5, lp=0.3))),
        # the second half of the forge
        "crack": mix((0, voice(0.1, 420, 2400, "sine", 0.25, attack=0.03, noise=0.6, lp=0.4)), (0.09, voice(0.07, 2600, 500, "square", 0.35, noise=0.8, lp=0.95))),
        "mortar": voice(0.26, 130, 55, "sine", 0.8, noise=0.3, lp=0.2),
        "frost": mix((0, voice(0.4, 900, 380, "sine", 0.12, attack=0.04, noise=0.9, lp=0.55, decay=1.6)), (0.05, arpeggio([2093, 2637, 3136], 0.03, 0.16, "sine", 0.12))),
        "thread": mix((0, voice(0.3, 294, 588, "saw", 0.14, attack=0.05)), (0.04, voice(0.3, 441, 882, "sine", 0.22, attack=0.05))),
        "flame": voice(0.4, 110, 90, "saw", 0.12, attack=0.1, decay=1.0, noise=0.95, lp=0.22),
        "build": mix((0, voice(0.08, 500, 380, "square", 0.22, noise=0.4, lp=0.5)), (0.1, voice(0.1, 760, 640, "square", 0.2, noise=0.3, lp=0.6))),
        "gong": mix((0, voice(1.3, 131, 128, "sine", 0.55, decay=1.7)), (0, voice(1.0, 207, 204, "sine", 0.3, decay=2.0)), (0, voice(0.7, 353, 349, "tri", 0.14, decay=2.4)), (0, voice(0.06, 900, 300, "tri", 0.25, noise=0.6, lp=0.5))),
        "buzz": voice(0.24, 210, 290, "saw", 0.22, attack=0.03, noise=0.15, lp=0.5, decay=1.4),
        "quake": voice(0.5, 85, 38, "saw", 0.55, attack=0.02, noise=0.7, lp=0.12, decay=1.5),
        "mirror": mix((0, voice(0.16, 1900, 1200, "sine", 0.2)), (0.03, voice(0.18, 2500, 1500, "tri", 0.14, noise=0.25, lp=0.7))),
        "rail": mix((0, voice(0.07, 3000, 900, "square", 0.3, noise=0.5, lp=0.9)), (0, voice(0.55, 240, 60, "saw", 0.5, noise=0.35, lp=0.25))),
        "vine": voice(0.26, 180, 420, "tri", 0.25, attack=0.06, noise=0.55, lp=0.3, decay=1.5),
        "dice": mix(*[(t, voice(0.04, 1500 - i * 130, 900, "square", 0.24, noise=0.5, lp=0.7)) for i, t in enumerate((0, 0.06, 0.13, 0.22))]),
        "orb": mix((0, voice(0.6, 150, 230, "sine", 0.4, attack=0.12, decay=1.3)), (0, voice(0.5, 453, 690, "tri", 0.12, attack=0.12))),
        "scythe": mix((0, voice(0.3, 700, 260, "sine", 0.2, attack=0.05, noise=0.75, lp=0.45)), (0.08, voice(0.3, 1500, 1350, "sine", 0.1))),
        "journey": arpeggio([392, 523, 659, 784, 659, 784, 1046, 1318], 0.14, 0.8, "tri", 0.4),
    }
    for name, data in more.items():
        write(name, data)


TRACKS = (("music_boss", 132, (0, 1, -4, -5), 0.55, 0.09, 4), ("music_menu", 66, (0, -4, -7, -2), 0.1, 0.1, 1),
          ("music_run", 100, (0, 0, -4, -2), 0.34, 0.07, 2), ("music_rime", 88, (5, 0, 3, -2), 0.24, 0.12, 11),
          ("music_ember", 112, (-2, -2, 1, -4), 0.5, 0.05, 12), ("music_bloom", 94, (-5, -2, -7, -4), 0.3, 0.09, 13),
          ("music_rift", 76, (1, -4, 6, -1), 0.2, 0.13, 14), ("music_dunes", 84, (0, 1, -2, 0), 0.32, 0.1, 15),
          ("music_city", 118, (-3, -5, 0, -7), 0.46, 0.08, 16), ("music_tide", 104, (-4, 0, -7, 1), 0.36, 0.1, 17),
          ("music_steppe", 108, (0, -2, 3, -5), 0.42, 0.09, 21, (0, 2, 5, 7, 10, 12, 14), "saw", (0, 7, 7, 12, 7, 5), (2, 3, 6, 7)),
          ("music_hive", 126, (1, 1, 2, -1), 0.38, 0.07, 22, (0, 1, 4, 6, 7, 10, 12), "saw", (0, 1, 0, 4, 0, 1, 7, 6), (1, 2, 5, 6)),
          ("music_thunder", 116, (-3, 0, -5, 2), 0.52, 0.08, 23, (0, 3, 6, 7, 10, 12, 18), "square", (0, 12, 0, 15), (1, 4, 7)),
          ("music_marrow", 72, (-6, -5, -8, -6), 0.4, 0.11, 24, (0, 1, 3, 7, 8, 12, 13), "sine", (0, 0, 7, 8), (2, 6)),
          ("music_orrery", 120, (2, -3, 4, -1), 0.31, 0.1, 25, (0, 4, 7, 9, 11, 12, 16), "tri", (0, 4, 7, 11, 12, 11, 7, 4), (0, 2, 4, 6)),
          ("music_archive", 80, (3, -2, 1, -4), 0.18, 0.13, 26, (0, 2, 3, 7, 9, 12, 14), "sine", (0, 3, 7, 14, 12, 9)),
          ("music_glass", 96, (4, 6, -1, 2), 0.2, 0.12, 27, (0, 2, 4, 6, 9, 12, 14), "sine", (12, 16, 19, 24, 19, 16)),
          ("music_nadir", 70, (-7, -8, -4, -7), 0.32, 0.1, 28, (0, 1, 5, 6, 10, 12, 13), "tri", (0, 6, 12, 13), (3, 7)))


def run(job):
    if job is None:
        sounds()
        more_sounds()
    else:
        music(*job)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        only = re.compile(sys.argv[1]) if len(sys.argv) > 1 else None  # tracks by name, "effects" for the rest
        list(pool.map(run, [t for t in (None,) + TRACKS if not only or only.search(t[0] if t else "effects")]))
    print("audio written to", os.path.abspath(OUT))
