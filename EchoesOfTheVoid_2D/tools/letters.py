"""The pixel font in four sizes, and the name of the game as a picture."""
import math

from make_art import FONT, Img
from make_art import rgb as _rgb

W, H = 6, 10  # one cell: 5 wide with a gap, 7 above the line, 2 below it, and a gap
LOWER = {
    "`": "#..|.#.", "{": "..#|.#.|.#.|#..|.#.|.#.|..#", "|": "#|#|#|#|#|#|#", "}": "#..|.#.|.#.|..#|.#.|.#.|#..", "~": "||||.#.#|#.#.",
    "a": "||.###.|....#|.####|#...#|.####", "b": "#....|#....|####.|#...#|#...#|#...#|####.", "c": "||.###|#...|#...|#...|.###",
    "d": "....#|....#|.####|#...#|#...#|#...#|.####", "e": "||.###.|#...#|#####|#....|.####", "f": "..##|.#..|####|.#..|.#..|.#..|.#..",
    "g": "||.####|#...#|#...#|#...#|.####|....#|.###.", "h": "#....|#....|####.|#...#|#...#|#...#|#...#", "i": "#||#|#|#|#|#",
    "j": "..#||..#|..#|..#|..#|..#|#.#|.#.", "k": "#...|#...|#..#|#.#.|##..|#.#.|#..#", "l": "#.|#.|#.|#.|#.|#.|.#",
    "m": "||##.#.|#.#.#|#.#.#|#.#.#|#.#.#", "n": "||####.|#...#|#...#|#...#|#...#", "o": "||.###.|#...#|#...#|#...#|.###.",
    "p": "||####.|#...#|#...#|#...#|####.|#....|#....", "q": "||.####|#...#|#...#|#...#|.####|....#|....#", "r": "||#.##|##..|#...|#...|#...",
    "s": "||.####|#....|.###.|....#|####.", "t": ".#..|.#..|####|.#..|.#..|.#..|..##", "u": "||#...#|#...#|#...#|#...#|.####",
    "v": "||#...#|#...#|#...#|.#.#.|..#..", "w": "||#...#|#.#.#|#.#.#|#.#.#|.#.#.", "x": "||#...#|.#.#.|..#..|.#.#.|#...#",
    "y": "||#...#|#...#|#...#|#...#|.####|....#|.###.", "z": "||#####|...#.|..#..|.#...|#####",
}


def rgb(h):
    return _rgb(h)[:3]


def _glyphs():
    """Every letter from 32 to 126 as rows of booleans, pushed to the left of its cell."""
    out = []
    for block in FONT.strip().split("\n\n"):
        lines = [row.split("|") for row in block.split("\n")]
        for x in range(16):
            rows = [lines[y][x] for y in range(7)]
            left = min((r.index("#") for r in rows if "#" in r), default=0)
            digit = 16 <= len(out) < 26  # figures keep their width, so a running clock stands still
            out.append([[c == "#" for c in (r if digit else r[left:])] for r in rows])
    order = [LOWER.get(chr(c), "") for c in range(96, 127)]
    out = out[:64] + [[[c == "#" for c in r] for r in g.split("|")] for g in order]
    return out


def _grown(cell, n):
    """The same letter n times the size, its steps rounded off instead of merely enlarged."""
    if n == 4:
        return _grown(_grown(cell, 2), 2)
    h, w = len(cell), len(cell[0])
    at = lambda x, y: 0 <= x < w and 0 <= y < h and cell[y][x]
    out = [[False] * (w * n) for _ in range(h * n)]
    for y in range(h):
        for x in range(w):
            up, down, left, right, here = at(x, y - 1), at(x, y + 1), at(x - 1, y), at(x + 1, y), at(x, y)
            corner = lambda a, b, c, d: a if a == b and a != c and a != d else here
            four = [corner(left, up, down, right), corner(up, right, left, down), corner(down, left, right, up), corner(right, down, up, left)]
            for j in range(n):
                for i in range(n):
                    side = (0 if i < n / 2 - 0.5 else 1 if i > n / 2 - 0.5 else None, 0 if j < n / 2 - 0.5 else 1 if j > n / 2 - 0.5 else None)
                    out[y * n + j][x * n + i] = here if None in side else four[side[1] * 2 + side[0]]
    return out


def fonts():
    glyphs = _glyphs()
    for n in (1, 2, 3, 4):
        out = Img(16 * W * n, 6 * H * n)
        for i, rows in enumerate(glyphs):
            cell = [[False] * W for _ in range(H)]
            for y, r in enumerate(rows):
                for x, on in enumerate(r):
                    cell[y][x] = on
            for y, r in enumerate(cell if n == 1 else _grown(cell, n)):
                for x, on in enumerate(r):
                    if on:
                        out.put(i % 16 * W * n + x, i // 16 * H * n + y, (255, 255, 255, 255))
        out.save("font" if n == 1 else "font%d" % n)


def logo():
    """VOID in cut metal, its O a hole with light falling in; the rest of the name runs above it."""
    img = Img(300, 92)
    top, low = rgb("f2fbff"), rgb("4c8aa6")

    def inside(x, y):
        """Which letter covers this point. Letters stand 48 high from y = 34."""
        v = (y - 34) / 48
        if not 0 <= v <= 1 or abs(y - 60.5 - (x - 150) * 0.03) < 0.9:  # one clean cut through all of it
            return False
        if 20 <= x < 78:  # V
            mid = 49
            half = 29 * (1 - v)
            return half - 7 * (1 - 0.1 * v) - 5 < abs(x - mid) < half + 5.5
        if 160 <= x < 176:  # I
            return 162 <= x < 174 and not (v > 0.92 and x > 170)
        if 192 <= x < 262:  # D
            if x < 204:
                return x >= 192
            dx, dy = (x - 204) / 48, (v - 0.5) * 2
            return dx * dx + dy * dy <= 1 and not ((x - 204) / 36) ** 2 + (dy / 0.72) ** 2 < 1
        return False

    for y in range(img.h):
        for x in range(img.w):
            hits = sum(inside(x + (i % 3 + 0.5) / 3, y + (i // 3 + 0.5) / 3) for i in range(9))
            if hits >= 5:
                v = min(5, int((y - 34) / 8)) / 5
                edge = not inside(x + 0.5, y - 0.6) or not inside(x - 0.6, y + 0.5)
                c = [int(a + (b - a) * v) for a, b in zip(top, low)]
                img.put(x, y, tuple(min(255, k + 45) for k in c) + (255,) if edge else tuple(c) + (255,))
    # the hole
    cx, cy = 119, 58
    for y in range(img.h):
        for x in range(img.w):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            d, a = math.hypot(dx, dy), math.atan2(dy, dx)
            if d < 18:
                img.put(x, y, (5, 5, 11, 255))
            elif d < 26:
                k = (d - 18) / 8
                turn = 0.5 + 0.5 * math.cos(a * 1 + 2.4)
                hot, cold = rgb("ffd58a"), rgb("6a4a9c")
                c = [int(h * turn + q * (1 - turn)) for h, q in zip(hot, cold)]
                if k < 0.16:
                    c = rgb("fff6e0")
                step = int(k * 4) / 4
                img.put(x, y, tuple(int(q * (1 - 0.45 * step)) for q in c) + (255,))
    for i in range(-46, 47):  # the disc of light seen edge on
        t = 1 - abs(i) / 46
        for w in range(-1, 2):
            if t > 0.12 * abs(w) * 3:
                img.put(cx + i, cy + w + int(i * 0.06), rgb("fff1cc" if w == 0 else "f0a850") + (int(255 * min(1, t * 1.6)),))
    glyphs = _glyphs()
    x = 0
    text = "ECHOES OF THE"
    total = sum((max((len(r) for r in glyphs[ord(c) - 32] if any(r)), default=3) if c != " " else 2) * 2 + 8 for c in text) - 8
    x = (282 - total) // 2
    for ch in text:
        rows = glyphs[ord(ch) - 32]
        wide = 2
        if ch != " ":
            cell = [[False] * W for _ in range(H)]
            for y, r in enumerate(rows):
                for i, on in enumerate(r):
                    cell[y][i] = on
            wide = max(i + 1 for r in rows for i, on in enumerate(r) if on)
            for y, r in enumerate(_grown(cell, 2)):
                for i, on in enumerate(r):
                    if on:
                        img.put(x + i, 8 + y, rgb("b9d4de") + (255,))
        x += wide * 2 + 8
    img.outline()
    img.save("logo")
