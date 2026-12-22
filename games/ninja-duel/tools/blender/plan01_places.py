"""The six places of François's plan and what holds them together: the hospital and its roof
(« le toit des citernes »), the council, the academy (« la cour ouverte »), the arena (« les
quatre portes »), the gate, the crest, and the pieces repeated in the streets.

Each is a function (b, M): b the Build, M the centre of its footprint on the ground, final studs.
Our own drawing: the gate is the village's emblem, La Porte (two leaning pillars, a beam like a
wave, one lantern).
"""
import math, random
from mathutils import Vector, noise
from plan01_kit import *
from plan01_lots import block, yard, umbrella, chimney, dummy, bird, hedge, pennant, nobori, small_tree, pine, cherry, rock, crates, stall_island, hay, ladder, low_wall, path_stones, jar
import plan01_data as D

PLACE = {}


def place(name, at):
    def deco(fn):
        PLACE[name] = (fn, at)
        return fn
    return deco


def build(name):
    b = Build(name, seed=len(name) * 11 + 5)
    PLACE[name][0](b, T(0, 0, 0))
    return b


def slab(b, M, w, d, y, nx, nz, col, piece="Stone", gap=.12):
    """A paved floor: one quad a slab, never quite the same tone. col(x, z) -> colour."""
    pc = b.pc(piece)
    for i in range(nx):
        for k in range(nz):
            x0, x1 = -w / 2 + w * i / nx + gap, -w / 2 + w * (i + 1) / nx - gap
            z0, z1 = -d / 2 + d * k / nz + gap, -d / 2 + d * (k + 1) / nz - gap
            c = col((x0 + x1) / 2, (z0 + z1) / 2)
            q = [pc.add(M @ Vector(v), c) for v in ((x0, y, z1), (x1, y, z1), (x1, y, z0), (x0, y, z0))]
            pc.face(*q)


def disc(b, M, r, y, col, rings=(0, .33, .66, 1), n=48, piece="Ground"):
    pc = b.pc(piece)
    idx = []
    for q in rings:
        idx.append([pc.add(M @ Vector((math.cos(k / n * math.tau) * r * q, y, math.sin(k / n * math.tau) * r * q)), col(q, k / n)) for k in range(n)])
    for i in range(len(rings) - 1):
        for k in range(n):
            j = (k + 1) % n
            pc.face(idx[i + 1][k], idx[i][k], idx[i][j], idx[i + 1][j]) if i else pc.face(idx[1][k], idx[0][k], idx[1][j])


def ring_marks(b, M, r, y, col=None, n=40, w=1.5, piece="Ground"):
    """The duel's circle, as the plan draws it: dashes, laid flush in the ground, and the two marks where the fighters stand."""
    col = col or rgb(158, 62, 40)
    pc = b.pc(piece)
    for k in range(n):
        a0, a1 = (k + .16) / n * math.tau, (k + .84) / n * math.tau
        q = [pc.add(M @ Vector((math.cos(a) * rr, y, math.sin(a) * rr)), speck(col, (k * 1.9, rr, 0), .12, 1)) for a, rr in ((a0, r - w), (a0, r), (a1, r), (a1, r - w))]
        pc.face(q[0], q[3], q[2], q[1])


def ring_stones(b, M, r, y, n=72, w=3.4, col=None):
    """The circle's border: a course of flat stones let into the ground, so the ring is built, not drawn."""
    pc = b.pc("Ground")
    rr = random.Random(int(r))
    for k in range(n):
        a0, a1 = (k + .06) / n * math.tau, (k + .94) / n * math.tau
        c = speck(shade(col or STONE, rr.uniform(-.14, .10)), (k * 2.3, r, 0), .1, 1)
        w0 = w * rr.uniform(.82, 1.08)
        q = [pc.add(M @ Vector((math.cos(a) * d, y, math.sin(a) * d)), shade(c, e)) for a, d, e in ((a0, r, -.03), (a0, r + w0, .03), (a1, r + w0, .03), (a1, r, -.03))]
        pc.face(q[0], q[3], q[2], q[1])


def stand_marks(b, M, axis, start, y, piece="Ground"):
    for s in (-1, 1):
        x, z = (s * start, 0) if axis == "x" else (0, s * start)
        disc(b, M @ T(x, 0, z), 2.6, y, lambda q, a: rgb(44, 42, 48) if q < .7 else rgb(196, 78, 50), (0, .69, .7, 1), 20, piece)


# ================================================================ 01 the hospital
def plus(b, F, x, y, r):
    """The house's sign: a white cross on a teal disc (ours: not the red cross)."""
    b.lathe("Gear", F @ T(x, y, .3) @ Rx(90), [(r, 0), (r, .9), (r * .93, 1.2)], lambda p, n: shade(TEAL, (-.3, .1, 0)[n]), 28)
    b.lathe("Metal", F @ T(x, y, .3) @ Rx(90), [(r + .9, 0), (r + .9, .8), (r - .1, .8), (r - .1, 0)], COPPER, 28)
    for w, h in ((r * 1.25, r * .42), (r * .42, r * 1.25)):
        b.box("Gear", F @ T(x, y, 1.75), (w, h, .7), CLOTH["lin"], skip="-z")


# (22/12, 1 h 19, François: « prends anim ») The hospital, the academy and the gate follow the ANIMATEUR's
# board (village_silhouettes.py, 21/12, our own design): his volumes and his colours, at the plan's sizes.
AN = {"plaster": rgb(232, 226, 210), "timber": rgb(78, 58, 45), "window": rgb(58, 70, 88), "deck": rgb(164, 154, 137), "sheet": rgb(244, 242, 236),
      "copper": rgb(186, 112, 62), "verdi": rgb(96, 152, 132), "glass": rgb(170, 206, 204), "tile": rgb(58, 96, 96), "ochre": rgb(200, 164, 114),
      "slate": rgb(66, 88, 124), "bronze": rgb(150, 112, 52), "board": rgb(190, 160, 118), "lacquer": rgb(134, 46, 38), "cream": rgb(236, 226, 200)}


def care_wall(b, F, x0, x1, y0, y1, z=0, foot=False):
    b.panel("Plaster", F, x0, x1, y0, y1, z, lambda p, y: speck(shade(AN["plaster"], -.17 if foot and y == 0 else (-.05 if y == 0 else .01)), p, .035, .15))


def square_window(b, F, x, y, w=8.4, h=8.2, z=0, lit=False, k=0):
    """The big square window of the board: dark glass, a timber frame, a cross of bars; here and there
    a white curtain, a lamp behind it, a pot on the sill."""
    g = AN["window"]
    b.panel("Light" if lit else "Panes", F, x - w / 2, x + w / 2, y, y + h, z + .10, rgb(255, 222, 160) if lit else (lambda p, q: shade(g, .16 if q else -.12)))
    if k % 3 != 1:                                      # a curtain, drawn to one side or half way down
        pc = b.pc("Cloth")
        e = -1 if k % 2 else 1
        q = w * (.30 if k % 3 else .42)
        i = [pc.add(F @ Vector((x + e * u, y + v, z + .2)), shade(AN["sheet"], c)) for u, v, c in ((w / 2, h, 0), (w / 2 - q, h, -.03), (w / 2 - q * .8, h * .5, -.09), (w / 2 - q * 1.05, .1, -.05), (w / 2, .1, -.04))]
        pc.face(*(i if e > 0 else i[::-1]))
    bar(b, F, x, y + h / 2, .42, h, z + .30, AN["timber"])
    bar(b, F, x, y + h * .52, w, .36, z + .32, AN["timber"])
    frame(b, F, x, y, w, h, z, .7, .8, AN["timber"])
    b.box("Plaster", F @ T(x, y - .62, z + .7), (w + 2.0, .55, 1.5), shade(AN["plaster"], .03), skip="-z-y")
    if k % 5 == 2:
        flowers(b, F @ T(x + 1.5, y - .3, z + .9), w * .4, .9)


STROKES = {                                             # our own capitals, cut from a thick stroke in a cell w by 11
    "H": (8.2, [[(0, 0), (0, 11)], [(8.2, 0), (8.2, 11)], [(0, 5.8), (8.2, 5.8)]]),
    "O": (8.8, [[(2.6, 0), (6.2, 0), (8.8, 2.8), (8.8, 8.2), (6.2, 11), (2.6, 11), (0, 8.2), (0, 2.8), (2.6, 0)]]),
    "S": (7.4, [[(7.2, 9.4), (5.6, 11), (1.8, 11), (0, 9.2), (0, 7.4), (1.6, 6.0), (5.8, 5.0), (7.4, 3.6), (7.4, 1.8), (5.6, 0), (1.8, 0), (.1, 1.6)]]),
    "P": (7.4, [[(0, 0), (0, 11)], [(0, 11), (5.2, 11), (7.4, 9.2), (7.4, 6.6), (5.2, 4.8), (0, 4.8)]]),
    "I": (0, [[(0, 0), (0, 11)]]),
    "T": (8.2, [[(0, 11), (8.2, 11)], [(4.1, 11), (4.1, 0)]]),
    "A": (8.8, [[(0, 0), (3.4, 11)], [(3.4, 11), (5.4, 11)], [(5.4, 11), (8.8, 0)], [(1.4, 3.8), (7.4, 3.8)]]),
    "L": (6.6, [[(0, 11), (0, 0)], [(0, 0), (6.6, 0)]]),
}


def letters(b, F, text, h, col, side_, d=1.4, t=2.1, gap=3.6):
    """The word upright in F (x along, y up, its face at z = d), centred on x = 0."""
    k = h / 11.0
    W = sum(STROKES[c][0] for c in text) + gap * (len(text) - 1)
    x = -W / 2
    for c in text:
        w, lines = STROKES[c]
        for ln in lines:
            for (x0, y0), (x1, y1) in zip(ln, ln[1:]):
                a, e = Vector((x + x0, y0)), Vector((x + x1, y1))
                L = (e - a).length + t * .92            # (each stroke runs past its joints: no notch at a corner)
                m = (a + e) / 2
                ang = math.degrees(math.atan2(e.y - a.y, e.x - a.x))
                b.box("Gear", F @ T(m.x * k, (m.y + t / 2) * k, d / 2) @ Rz(ang), (L * k, t * k, d), lambda p, q: col if q[2] > 0 else side_)
        x += w + gap
    return W * k


@place("Hospital", D.HOSPITAL[:2])
def hospital(b, M):                                     # 320 x 240, its roof at +60: the front (south) looks at the market
    W, DD, H = 320, 240, 60
    fl = 12
    notch, nh, nd = 48, 14, 10                          # the entrance, set back in the body
    timber, plaster, tile = AN["timber"], AN["plaster"], AN["tile"]
    # ---- solids: the body round its entrance, the roof
    b.solid(M, 0, (H + nh) / 2, 0, W, H - nh, DD)
    b.solid(M, 0, nh / 2, -nd / 2, W, nh, DD - nd)
    for s in (-1, 1):
        b.solid(M, s * (W / 4 + notch / 4), nh / 2, DD / 2 - nd / 2, (W - notch) / 2, nh, nd)
    # ---- four plain faces: cream walls, a timber band a floor, the same square window all along
    for s in "SENW":
        F, L = side(M, W, DD, s)
        n = int(round(L / 16))
        for k in range(n):
            x0, x1 = L * k / n, L * (k + 1) / n
            cx = (x0 + x1) / 2
            on_run = s == "S" and (abs(cx - (L / 2 - 128)) < 13 or abs(cx - (L / 2 + 128)) < 13)
            porch = s == "S" and abs(cx - L / 2) < notch / 2 + 6
            for f in range(5):
                y0, y1 = fl * f, fl * (f + 1)
                if porch and f == 0:                    # (the wall beside the door: below)
                    continue
                care_wall(b, F, x0, x1, y0, y1, 0, f == 0)
                if on_run or (porch and f == 1):        # (behind a runway nothing in the way; over the door its awning)
                    continue
                if porch and f in (2, 3) and abs(cx - L / 2) < 9:
                    continue                            # the sign's wall
                square_window(b, F, cx, y0 + 2.5, lit=(k * 7 + f * 11 + (k * f) % 3) % 6 == 0, k=k * 2 + f * 3)
                if (k * 7 + f * 5) % 23 == 4 and f:     # a sheet put out to dry
                    b.box("Cloth", F @ T(cx, y0 + .3, 1.5), (5.4, 5.4, .16), lambda p, q: shade(AN["sheet"], 0 if q[1] > 0 else -.10))
            if not porch:
                b.box("Stone", F @ T(cx, .9, .35), (x1 - x0, 1.8, .9), speck(rgb(150, 146, 138), (k, 0, 0), .10, 1), skip="-z-y")
        for f in range(1, 5):
            b.box("Timber", F @ T(L / 2, fl * f, .55), (L + 1.1, 1.5, 1.3), timber, skip="-z")
        b.box("Timber", F @ T(L / 2, H - .4, .7), (L + 1.4, 1.1, 1.6), timber, skip="-z")
        for x in (0, L):                                 # the corners' posts
            b.box("Timber", F @ T(x, H / 2, .2), (1.6, H, 1.1), timber, skip="-z-y")
        for k in range(1, n):                            # the pipes, kept to the edges
            if (k * 7) % 5 == 2 and s != "S":
                pipe(b, F, L * k / n, 2, H + 1.5, .3, AN["verdi"])
        if s != "S":                                     # climbing green on two bays a side
            for k in ((3, 11) if L > 300 else (2, 10)):
                ivy(b, F, L * k / n + 8, 0, 34 + 10 * (k % 2), 11, k + ord(s))
    # ---- the entrance: its recess, three doors, the teal awning on its posts
    FS, L = side(M, W, DD, "S")
    c = L / 2
    for s in (-1, 1):                                    # the wall between the recess and the first windows
        care_wall(b, FS, *sorted((c + s * notch / 2, c + s * 32)), 0, fl, 0, True)
        m = FS @ T(c + s * notch / 2, 0, -nd / 2) @ Ry(-s * 90)
        b.panel("Plaster", m, -nd / 2, nd / 2, 0, nh, 0, lambda p, y: speck(shade(plaster, -.16), p, .04, .2))
    care_wall(b, FS, c - notch / 2, c + notch / 2, 0, nh, -nd, True)
    b.box("Plaster", FS @ T(c, nh, -nd / 2), (notch, .6, nd), shade(plaster, -.25))
    b.box("Stone", FS @ T(c, .4, -nd / 2 + 6), (notch + 14, .8, nd + 13), lambda p, k: speck(shade(rgb(150, 146, 138), .06), p, .07, .3), skip="-y", solid=True)
    for x in (-14.6, 0, 14.6):
        door(b, FS, c + x, .8, -nd, timber, 11, 10.4)
    aw, ad = 74.0, 17.0
    hip(b, FS @ T(c, 15.4, ad / 2 - 1.0), aw, ad, 4.6, tile, over=1.6, top=(aw - 16, 3.0), rib=2.6)
    b.box("Timber", FS @ T(c, 15.0, ad / 2 - 1), (aw, 1.3, ad), lambda p, q: shade(timber, .06 if q[1] > 0 else -.2), skip="-z")
    for x in (-33, -14, 14, 33):
        b.beam(FS @ T(c + x, 7.6, ad - 3.4), (1.7, 14.4, 1.7), timber)
        b.box("Stone", FS @ T(c + x, .8, ad - 3.4), (3.2, 1.6, 3.2), rgb(150, 146, 138), skip="-y")
        b.solid(FS, c + x, 7.5, ad - 3.4, 1.9, 15, 1.9)
        for q in (-1, 1):
            b.rod("Timber", FS @ Vector((c + x, 11.4, ad - 3.4)), FS @ Vector((c + x + q * 3.0, 14.4, ad - 3.4)), .35, timber, 5)
    for x in (-23.5, 23.5):
        lantern(b, FS @ T(c + x, 13.2, ad - 3.4), 1.5, light=True)
    b.box("Timber", FS @ T(c, 12.6, ad - 2.9), (24.6, 3.9, .5), timber, skip="-z")
    letters(b, FS @ T(c, 11.35, ad - 2.65), "HOSPITAL", 2.5, AN["cream"], shade(AN["cream"], -.3), .35)
    for x in (-27.5, 27.5):                              # benches and pots for those who wait
        b.box("Timber", FS @ T(c + x, 1.9, 1.6), (7.5, .5, 2.2), shade(HONEY, .05))
        for q in (-3, 3):
            b.box("Timber", FS @ T(c + x + q, 1.2, 1.6), (.6, 1.4, 2.0), timber, skip="-y")
        planter(b, FS @ T(c + x * 1.36, 0, 2.2), 3.4, 3.0, 2.2, "haie")
    # the house's sign, seen from the square
    plus(b, FS, c, 36, 10.5)
    # ---- the two ways up: a wall run up in one breath, to each opening of the parapet
    for rx in (-128, 128):
        runway(b, FS @ T(L / 2 + rx, 0, 0), 26, H)
    # ---- the roof
    R = M @ T(0, H, 0)

    def tone(x, z):
        r = math.hypot(x, z)
        edge = min(W / 2 - abs(x), DD / 2 - abs(z))
        if edge < 13:
            return speck(shade(AN["deck"], -.14), (x, 0, z), .08, .06)
        base = shade(AN["deck"], .07) if (int((x + 400) // 25) + int((z + 400) // 25)) % 2 else AN["deck"]
        return speck(base, (x, 0, z), .10, .06)
    slab(b, R, W - 4, DD - 4, .16, 26, 19, tone)
    pc = b.pc("Stone")
    under = [pc.add(R @ Vector(v), rgb(84, 76, 66)) for v in ((-W / 2, .02, DD / 2), (W / 2, .02, DD / 2), (W / 2, .02, -DD / 2), (-W / 2, .02, -DD / 2))]
    pc.face(*under)
    disc(b, R, 90, .24, lambda q, a: speck(rgb(206, 194, 166), (q * 9, a * 30, 0), .05, .4), (0, .25, .5, .75, .985), 60)
    ring_stones(b, R, 90, .27, 84, 3.2, AN["verdi"])
    ring_marks(b, R, 90, .30, n=48, w=1.8)
    stand_marks(b, R, "x", 22, .32)
    # the parapet, two thick, open over the runways
    for s, a, c2 in (("N", 0, W), ("E", 0, DD), ("W", 0, DD), ("S", 0, 16), ("S", 48, 272), ("S", 304, 320)):
        F, L = side(R, W, DD, s)
        w = c2 - a
        b.box("Plaster", F @ T((a + c2) / 2, 1.7, -1), (w, 3.4, 2), lambda p, k: speck(shade(AN["plaster"], -.02 if k[1] > 0 else -.14), p, .04, .15), skip="-y")
        b.box("Timber", F @ T((a + c2) / 2, 3.65, -1), (w, .7, 3.0), AN["timber"])
        b.solid(F, (a + c2) / 2, 1.9, -1, w, 3.8, 2)
    # the two tanks, where the plan puts them: what is seen of the hospital from everywhere
    for sx in (-1, 1):
        drum_tank(b, R @ T(sx * 128, 0, -86), 14, 21)
        F, _ = side(R, W, DD, "N")
        for k in range(3):                              # the pipes along the edge
            y = 4.4 + k * 1.4
            a, c3 = (sx * 128, -98), (sx * 30, -115)
            b.rod("Metal", R @ Vector((sx * 112, y, -104)), R @ Vector((sx * 44, y, -104)), .55, COPPER, 7)
            b.rod("Metal", R @ Vector((sx * 150, y, -72)), R @ Vector((sx * 150, y, 70)), .55, COPPER, 7)
        for z in range(-60, 80, 26):
            b.box("Metal", R @ T(sx * 150, 3.6, z), (.8, 7, .8), shade(COPPER, -.35), skip="-y")
    # the glass house between them
    glass_roof(b, R @ T(0, 0, -106), 76, 20)
    # the linen: white sheets on both sides, out of the circle
    for sx in (-1, 1):
        for k, x in enumerate((104, 116, 128)):
            z0, z1 = (-46, 52) if k else (22, 66)
            zc, w = (z0 + z1) / 2, z1 - z0
            if k == 0:
                zc, w = 58, 40
            for z in (zc - w / 2, zc + w / 2):
                b.rod("Timber", R @ Vector((sx * x, 0, z)), R @ Vector((sx * x, 9.4, z)), .28, DARK, 6)
            cloths(b, R @ T(sx * x, 9, zc) @ Ry(90), w - 1, sheets=True, h=6.2)
    for sx in (-1, 1):
        for z in (84, 100):
            planter(b, R @ T(sx * 70, .2, z), 12, 3, 2, "haie")
        b.box("Timber", R @ T(sx * 40, 1.6, 108), (16, .5, 2.6), HONEY)
        for q in (-6, 6):
            b.box("Timber", R @ T(sx * 40 + q, .8, 108), (.6, 1.6, 2.2), DARK, skip="-y")
    vent(b, R @ T(86, 0, -104))
    vent(b, R @ T(98, 0, -108), 1.3)
    roof_hut(b, R @ T(-72, 0, -104))


def ivy(b, F, x, y0, h, w, seed):
    r = random.Random(seed)
    for k in range(int(h * .6)):
        y = y0 + h * k / (h * .6)
        ww = w * (.35 + .65 * (1 - y / (h + 6)))
        b.blob(F @ T(x + r.uniform(-.5, .5) * ww, y + 1, .5), (r.uniform(1.4, 2.6), r.uniform(1.1, 2.0), .6), LEAF[r.randrange(3)], 6, 3, .35, k)


def vent(b, M, s=1.6):
    b.cyl("Metal", M, s, 3.4 * s, shade(COPPER, -.2), 10)
    b.lathe("Metal", M @ T(0, 3.2 * s, 0), [(1.7 * s, 0), (1.9 * s, .4 * s), (.3 * s, 1.5 * s)], COPPER, 12)
    b.solid(M, 0, 2.2 * s, 0, 2 * s, 4.4 * s, 2 * s)


def drum_tank(b, M, r, h):
    """The board's round tank: copper staves, three timber hoops, a verdigris hat, on six legs."""
    from plan01_ninja import foot, drum
    timber, copper = AN["timber"], AN["copper"]
    leg = 5.0
    for k in range(6):
        a = (k + .5) / 6 * math.tau
        x, z = math.cos(a) * (r - 2.6), math.sin(a) * (r - 2.6)
        b.beam(M @ T(x, leg / 2, z), (1.8, leg, 1.8), timber)
        b.box("Stone", M @ T(x, .3, z), (3, .6, 3), STONE_DARK, skip="-y")
        a2 = (k + 1.5) / 6 * math.tau
        b.rod("Timber", M @ Vector((x, .8, z)), M @ Vector((math.cos(a2) * (r - 2.6), leg - .4, math.sin(a2) * (r - 2.6))), .4, timber, 5)
    n = 24
    pc = b.pc("Metal")
    for k in range(n):                                   # its staves
        a0, a1 = (k + .03) / n * math.tau, (k + .97) / n * math.tau
        c = speck(shade(copper, (-.07, .05, -.02, .02)[k % 4]), (k * 1.7, 0, r), .10, 1)
        q = [pc.add(M @ Vector((math.cos(a) * r, y, math.sin(a) * r)), shade(c, e)) for a, y, e in ((a0, leg, -.16), (a1, leg, -.16), (a1, leg + h, .05), (a0, leg + h, .05))]
        pc.face(q[1], q[0], q[3], q[2])
    b.lathe("Metal", M, [(r - .25, leg), (r - .25, leg + h)], shade(copper, -.45), n)
    b.lathe("Metal", M @ T(0, leg + .05, 0), [(0, 0), (r, 0)], shade(copper, -.4), n)
    for q in (.10, .50, .90):
        b.lathe("Timber", M @ T(0, leg + h * q, 0), [(r - .1, -.8), (r + .55, -.8), (r + .55, .8), (r - .1, .8)], timber, n)
    b.lathe("Metal", M @ T(0, leg + h, 0), [(r - .5, -.7), (r + 1.4, -.5), (r + 1.4, .3), (r * .45, 4.6), (1.4, 7.0), (0, 7.2)], lambda p, i: shade(AN["verdi"], (-.35, -.2, .04, .0, .08, .1)[i]), n)
    b.blob(M @ T(0, leg + h + 7.7, 0), (.9, 1.1, .9), BRASS, 8, 5, 0, 0, "Metal")
    pictogram(b, M @ T(0, leg + h * .70, r + .1), 3.0, "goutte", AN["cream"])
    for k in range(6):                                   # run up it: nobody here climbs a ladder
        a = math.radians(52) + (.055 if k % 2 else -.055)
        foot(b, M @ Ry(math.degrees(a)) @ T(0, leg + 1.8 + k * 3.1, r + (.62 if k in (0, 3) else .14)), AN["cream"] if k < 5 else VERMILION, k % 2 == 1)
    o = M @ Vector((0, 0, 0))
    drum(b, o.x, o.z, o.y, o.y + leg + h + .6, r)


def roof_hut(b, M):
    """The little house on the roof, over the wards' own way up: cream, a dark door, a teal hat."""
    w, d, h = 20, 15, 10
    for s in "SENW":
        F, L = side(M, w, d, s)
        care_wall(b, F, 0, L, 0, h, 0, True)
        if s == "S":
            door(b, F, L / 2, .2, 0, AN["timber"], 7, 7.6)
        else:
            square_window(b, F, L / 2, 3.2, 4.6, 4.2, 0, s == "E", 1)
        b.box("Timber", F @ T(L / 2, h - .4, .3), (L + .8, .9, .8), AN["timber"], skip="-z")
    hip(b, M @ T(0, h, 0), w, d, 6.4, AN["tile"], over=2.6, rib=2.2)
    lantern(b, M @ T(w / 2 - 2.2, 8.0, d / 2 + 1.2), 1.0, light=True)
    b.solid(M, 0, h / 2, 0, w, h, d)


def glass_roof(b, M, w, d, h=7):
    """A long skylight: iron ribs, green glass."""
    pc = b.pc("Panes")
    n = 12
    for sg in (1, -1):
        for k in range(n):
            x0, x1 = -w / 2 + w * k / n + .2, -w / 2 + w * (k + 1) / n - .2
            c = shade(rgb(140, 192, 184), .12 * (k % 3) - .1)
            q = [pc.add(M @ Vector(v), shade(c, e)) for v, e in (((x0, 1.6, sg * d / 2), -.1), ((x1, 1.6, sg * d / 2), -.1), ((x1, h, 0), .25), ((x0, h, 0), .25))]
            pc.face(*(q if sg > 0 else q[::-1]))
        for k in range(n + 1):
            x = -w / 2 + w * k / n
            b.rod("Metal", M @ Vector((x, 1.6, sg * d / 2)), M @ Vector((x, h + .1, 0)), .24, shade(COPPER, -.3), 4)
    for s in "NESW":
        F, L = side(M, w, d, s)
        b.box("Plaster", F @ T(L / 2, .8, -.4), (L, 1.6, .9), shade(PLASTER["blanc"], -.1), skip="-y")
    for sx in (-1, 1):
        q = [pc.add(M @ Vector((sx * w / 2, y, z)), rgb(120, 170, 164)) for y, z in ((1.6, -d / 2), (1.6, d / 2), (h, 0))]
        pc.face(*(q[::-1] if sx > 0 else q))
    b.rod("Metal", M @ Vector((-w / 2 - .6, h + .2, 0)), M @ Vector((w / 2 + .6, h + .2, 0)), .45, COPPER, 6)
    b.solid(M, 0, 1, 0, w, 2, d)
    b.solid(M, 0, 1.6 + (h - 1.6) / 2, d / 4, w, h - 1.6, d / 2, "W", 180)
    b.solid(M, 0, 1.6 + (h - 1.6) / 2, -d / 4, w, h - 1.6, d / 2, "W", 0)


def runway(b, F, w, h, stroke=True):
    """A wall to run up in one breath (F: x along the wall, y up, z out of it; its foot at the origin):
    lacquered boards between two red posts, one stroke of a brush as high as the wall, the footprints
    of the one who did it, and on top a small gate with a bell: seen from afar, « the roof is there »."""
    from plan01_ninja import foot
    r = random.Random(int(w * 7 + h))
    d = 2.2                                             # how far its face stands off the wall
    board = rgb(38, 50, 78)
    n = max(4, int(round(w / 3.4)))
    b.panel("Timber", F, -w / 2, w / 2, 0, h, d - .25, shade(board, -.45))          # the dark between two boards
    for k in range(n):
        x = -w / 2 + w * (k + .5) / n
        c = shade(board, r.uniform(-.10, .12))
        y0 = 0
        for y1 in (h * r.uniform(.28, .42), h * r.uniform(.62, .78), h):       # (three boards a height, never the same joint)
            b.box("Timber", F @ T(x, (y0 + y1) / 2, d / 2), (w / n - .10, y1 - y0 - .10, d), lambda p, q, c=c, y0=y0, y1=y1: shade(c, -.20 + .26 * ((y1 if q[1] > 0 else y0) / h)), skip="-z-y")
            y0 = y1
    for s in (-1, 1):
        x = s * (w / 2 + .7)
        b.box("Timber", F @ T(x, h / 2, 1.5), (1.7, h, 3.0), lambda p, q: speck(shade(VERMILION, .04 if q[1] > 0 else -.16), p, .06, .2), skip="-z-y")
        for y in [h * q for q in (.02, .25, .5, .75, .97)]:
            b.box("Metal", F @ T(x, y, 1.55), (2.1, 1.1, 3.4), shade(COPPER, -.3), skip="-z")
    # the stroke: laid on with five bristles, full, then lifted
    pc = b.pc("Ground")
    ink = CLOTH["lin"]
    hh = h - 3.5
    wide = min(9.5, w * .38)

    def cx(t):
        return w * (.15 * math.sin(3.7 * t - .2) - .05 + .06 * t)

    def ww(t):
        return wide * (min(1, .45 + 2.6 * t) if t < .22 else 1 - .70 * ((t - .22) / .78) ** 1.35) * (1 + .13 * noise.noise(Vector((t * 5.5, w, 4))))
    m = 34
    z = d + .06
    rows = []
    for k in range(m + 1):
        t = .15 + .85 * k / m
        j, q = .55 * noise.noise(Vector((t * 13, w, 1))), .55 * noise.noise(Vector((t * 13, w, 7)))
        rows.append((F @ Vector((cx(t) - ww(t) / 2 + j, 2.0 + hh * t, z)), F @ Vector((cx(t) + ww(t) / 2 + q, 2.0 + hh * t, z))))
    for (a, c), (a2, c2) in zip(rows, rows[1:]):
        i = [pc.add(v, speck(ink, v, .05, .2)) for v in (a, c, c2, a2)]
        pc.face(*i)
    tip = pc.add(F @ Vector((cx(1) + 1.5, 2.0 + hh * 1.045, z)), ink)
    pc.face(pc.add(rows[-1][0], ink), pc.add(rows[-1][1], ink), tip)
    for q in range(6):                                  # its dry start: the hairs of the brush
        x0 = cx(.15) + (q - 2.5) * ww(.15) / 6
        y0 = 2.0 + hh * (.01 + .07 * ((q * 5) % 6) / 5)
        i = [pc.add(F @ Vector(v), ink) for v in ((x0 - .10, y0, z), (x0 + .22, y0 + .5, z), (x0 + ww(.15) / 13, 2.0 + hh * .152, z), (x0 - ww(.15) / 13, 2.0 + hh * .152, z))]
        pc.face(*i)
    for q in range(7):                                  # where it ran dry, the boards show through
        t0 = .34 + .075 * q
        side_ = (-1, 1, 1, -1, 1, -1, 1)[q]
        t1 = min(.97, t0 + r.uniform(.10, .17))
        tm = (t0 + t1) / 2
        o = side_ * r.uniform(.24, .36)
        i = [pc.add(F @ Vector((cx(t) + o * ww(t) + e, 2.0 + hh * t, z + .02)), shade(board, .02)) for t, e in ((t0, 0), (tm, .15 + .012 * w), (t1, 0), (tm, -.15))]
        pc.face(*i)
    for q in range(12):                                 # drops, thrown to the outside of the curve
        t = r.uniform(.12, .7)
        x = cx(t) + (1 if r.random() < .7 else -1) * (ww(t) / 2 + r.uniform(.6, .13 * w + .6))
        if abs(x) > w / 2 - 1:
            continue
        rr = r.uniform(.10, .38)
        c = [pc.add(F @ Vector((x + math.cos(u / 7 * math.tau) * rr, 2.0 + hh * t + math.sin(u / 7 * math.tau) * rr * 1.3, z)), ink) for u in range(7)]
        pc.face(*c)
    # the footprints, a running stride apart, up the stroke
    k, y = 0, 3.0
    while y < h - 4:
        t = max(.15, (y - 2) / hh)
        foot(b, F @ T(cx(t) + (1.05 if k % 2 else -1.05), y, d + .14) @ Rz(-math.degrees(math.atan2(cx(min(1, t + .04)) - cx(t - .04), .08 * hh))), shade(INK, .06) if y < h - 9 else VERMILION, k % 2 == 1)
        y += 3.9
        k += 1
    # its foot: the stone one takes off from
    b.box("Stone", F @ T(0, .10, d + 4.6), (w + 2, .20, 8), lambda p, q: speck(shade(STONE, .06), p, .12, .3), skip="-y")
    for s in (-1, 1):
        foot(b, F @ T(s * 1.2, .24, d + 5 - .8 * s) @ Rx(-90), VERMILION, s > 0)
    # the gate on its top: the village's own sign (two posts that lean, a beam like a wave), a bell for its lantern
    lean = 1.5 + .04 * w
    for s in (-1, 1):
        x = s * (w / 2 + .7)
        rib(b, F, Vector((x, h - .4, 1.5)), Vector((x - s * lean, h + 11, 1.5)), 1.7, VERMILION)
        lantern(b, F @ T(x - s * .5, h + 5.6, 3.8), 1.05, light=s > 0)
        b.box("Timber", F @ T(x - s * .6, h + 7.1, 2.7), (.4, .4, 2.8), DARK)
    m = 12
    span = w / 2 + 3.4
    q = [(-span + 2 * span * k / m, h + 10.2 + .9 * math.cos((2 * k / m - 1) * 2.7 + math.pi) + 2.8 * abs(2 * k / m - 1) ** 3) for k in range(m + 1)]
    for (x0, y0), (x1, y1) in zip(q, q[1:]):
        a = math.degrees(math.atan2(y1 - y0, x1 - x0))
        L = math.hypot(x1 - x0, y1 - y0) + .1
        b.box("Timber", F @ T((x0 + x1) / 2, (y0 + y1) / 2, 1.5) @ Rz(a), (L, 1.7, 2.4), shade(VERMILION, .02))
        b.box("Timber", F @ T((x0 + x1) / 2, (y0 + y1) / 2 + 1.1, 1.5) @ Rz(a), (L, .7, 3.4), DARK)
    ym = q[m // 2][1] - .8
    bell(b, F @ T(0, ym, 1.5), 1.5)
    for s in (-1, 1):
        b.rod("Cloth", F @ Vector((s * 1.6, ym - .1, 1.5)), F @ Vector((s * (w / 2 - lean * .6), ym + .5, 1.5)), .22, CLOTH["lin"], 5)
        k = max(2, int(w / 7))
        for j in range(k):                               # strips of cloth on the cord
            x = 2.6 + (w / 2 - lean - 3.6) * (j + .5) / k
            c = CLOTH[("vermillon", "moutarde", "indigo")[(j + (s > 0)) % 3]]
            pcc = b.pc("Cloth")
            for f in (1, -1):
                i = [pcc.add(F @ Vector((s * x + u, ym + .25 + v, 1.5)), shade(c, -.08 if f < 0 else 0)) for u, v in ((-.8, 0), (.8, 0), (.8, -2.6), (0, -3.3), (-.8, -2.6))]
                pcc.face(*(i[::-1] if f > 0 else i))
    # what one runs on (kind U: Server/Village gives it breath enough for its whole height)
    m = F @ Vector((0, h / 2, d / 2))
    quarter = abs((F.to_3x3() @ Vector((1, 0, 0))).x) < .5
    b.solids.append(("U", m.x, m.y, m.z, d if quarter else w, h, w if quarter else d, 0))


def bell(b, M, s=1.0):
    """A bronze bell, its mouth down, hung at M."""
    b.rod("Cloth", M @ Vector((0, .6 * s, 0)), M @ Vector((0, -.2 * s, 0)), .16 * s, VERMILION, 5)
    b.lathe("Metal", M @ T(0, -2.7 * s, 0), [(1.18 * s, 0), (1.25 * s, .3 * s), (1.0 * s, .7 * s), (.92 * s, 1.7 * s), (.66 * s, 2.25 * s), (0, 2.5 * s)], lambda p, k: shade(BRASS, (-.25, .1, 0, .06, .1, .1)[k]), 14)
    b.rod("Timber", M @ Vector((0, -2.0 * s, 0)), M @ Vector((0, -3.3 * s, 0)), .18 * s, DARK, 5)
    b.box("Cloth", M @ T(0, -4.2 * s, 0), (.9 * s, 1.7 * s, .08), CLOTH["lin"])


# ================================================================ the council
@place("Council", D.COUNCIL[:2])
def council(b, M):                                      # 172 x 140, its upper hall 106 x 88: what the avenue frames
    # the terrace of stone, what one hops up inside the footprint
    ph = 9
    st, sd = 56, 22
    b.box("Stone", M @ T(0, ph / 2, 0), (172, ph, 140), lambda p, c: speck(shade(STONE, .02 if c[1] > 0 else -.3), p, .1, .06), skip="-y+z+y")
    for s in (-1, 1):
        w = (172 - st) / 2
        b.box("Stone", M @ T(s * (st / 2 + w / 2), ph / 2, 70 - .01), (w, ph, .02), lambda p, c: speck(shade(STONE, -.02 if c[1] > 0 else -.3), p, .1, .06), skip="-z")
        b.solid(M, s * (st / 2 + w / 2), ph / 2, 70 - sd / 2, w, ph, sd)
    b.solid(M, 0, ph / 2, -sd / 2, 172, ph, 140 - sd)
    slab(b, M, 172, 140 - sd, ph + .04, 22, 15, lambda x, z: speck(shade(STONE, .1), (x, 0, z), .1, .2))
    for s in (-1, 1):
        slab(b, M @ T(s * (st / 2 + (172 - st) / 4), 0, 0) @ T(0, 0, 70 - sd / 2), (172 - st) / 2, sd, ph + .04, 7, 3, lambda x, z: speck(shade(STONE, .1), (x, 1, z), .1, .2))
    slab(b, M @ T(0, 0, -sd / 2), 0.1, 0.1, ph, 1, 1, lambda x, z: STONE)
    # no stairs: the terrace comes forward, and before it one great block, half as high (a hop, a hop)
    lip = 11.0
    b.box("Stone", M @ T(0, ph / 2, 48 + lip / 2), (st, ph, lip), lambda p, c: speck(shade(STONE, .0 if c[1] > 0 else -.3), p, .1, .2), skip="-y-z-x+x")
    slab(b, M @ T(0, 0, 48 + lip / 2), st, lip, ph + .04, 7, 2, lambda x, z: speck(shade(STONE, .12), (x, 2, z), .1, .2))
    b.solid(M, 0, ph / 2, 48 + lip / 2, st, ph, lip)
    b.box("Stone", M @ T(0, 2.2, 59.2 + 5.2), (st - 6, 4.4, 10.4), lambda p, c: speck(shade(STONE, .02 if c[1] > 0 else -.26), p, .1, .2), skip="-y")
    slab(b, M @ T(0, 0, 59.2 + 5.2), st - 6, 10.4, 4.44, 5, 1, lambda x, z: speck(shade(STONE, .16), (x, 3, z), .08, .2), gap=.2)
    b.solid(M, 0, 2.2, 59.2 + 5.2, st - 6, 4.4, 10.4)
    for y, z in ((2.2, 69.66), (6.8, 59.06)):            # a band of red lacquer let into each front
        b.box("Timber", M @ T(0, y, z), (st - 14, .7, .2), VERMILION, skip="-z")
    from plan01_ninja import foot
    for s in (-1, 1):
        foot(b, M @ T(s * 1.2, 4.52, 64.6 - .8 * s) @ Rx(-90), VERMILION, s > 0)
    for s in (-1, 1):                                    # the two cheeks, two stone lanterns
        b.box("Stone", M @ T(s * (st / 2 + 1.5), ph / 2 + .8, 70 - sd / 2), (3, ph + 1.6, sd + 1), lambda p, c: speck(shade(STONE_DARK, .05), p, .1, .3), skip="-y", solid=True)
        big_stone_lantern(b, M @ T(s * (st / 2 + 6), ph, 64), 1.5)
    # the balustrade round the terrace
    for s in "NESW":
        F, L = side(M @ T(0, ph, 0), 172, 140, s)
        spans = [(0, L)] if s != "S" else [(0, L / 2 - st / 2 - 3), (L / 2 + st / 2 + 3, L)]
        for a, c in spans:
            for y in (3.2, 1.7):
                b.box("Timber", F @ T((a + c) / 2, y, -1.2), (c - a, .5, .5), VERMILION)
            m = max(2, int((c - a) / 8))
            for k in range(m + 1):
                b.box("Timber", F @ T(a + (c - a) * k / m, 1.9, -1.2), (.9, 3.8, .9), DARK, skip="-y")
            b.solid(F, (a + c) / 2, 1.8, -1.2, c - a, 3.6, .8)
    # the great hall: 138 x 104, one tall floor behind its columns
    P = M @ T(0, ph, -7)
    hw, hd, hh = 138, 104, 24
    b.solid(P, 0, hh / 2, -4, hw - 16, hh, hd - 20)
    for s in "SENW":
        F, L = side(P @ T(0, 0, -4), hw - 16, hd - 20, s)
        n = int(round(L / 15.2))
        for k in range(n):
            x0, x1 = L * k / n, L * (k + 1) / n
            cx = (x0 + x1) / 2
            wall(b, F, x0, x1, 0, hh, 0, PLASTER["creme"])
            mid = abs(cx - L / 2) < 8
            if s == "S" and mid:
                door(b, F, cx, 0, 0, VERMILION, 11, 14)
            elif k % 2 == (0 if s in "SN" else 1):
                lattice(b, F, x0 + 1.2, x1 - 1.2, 3, 16, 0, DARK, 1.3, lit=True)
                boards(b, F, x0 + .6, x1 - .6, 0, 2.6, 0)
            else:
                moon(b, F, cx, 10, 4.4, 0, col=VERMILION)
        posts(b, F, [L * k / n for k in range(n + 1)], 0, hh, 0, 1.6, VERMILION)
        rail(b, F, 0, L, hh - 5, 0, 1.4, WOOD, 1.2, plain=True)
    # the columns of the gallery
    for s in "SENW":
        F, L = side(P, hw - 4, hd - 4, s)
        n = int(round(L / 15.2))
        for k in range(n + (1 if s in "SN" else 0)):
            if s in "EW" and k == 0:
                continue
            x = L * k / n
            b.cyl("Timber", F @ T(x, .6, -1), 1.35, hh - .4, lambda p, y: speck(shade(VERMILION, -.15 if y == 0 else .03), p, .06, .3), 12, cap=False)
            b.cyl("Stone", F @ T(x, 0, -1), 2.1, 1.2, STONE_DARK, 10)
            b.solid(F, x, hh / 2, -1, 2.4, hh, 2.4)
            if s == "S" and k not in (0, n):
                lantern(b, F @ T(x + L / n / 2, hh - 2.4, -2.4), 1.5, light=k % 3 == 1)
        b.beam(F @ T(L / 2, hh - 1.0, -1), (L, 1.8, 1.6), WOOD)
    # the skirt roof, up to the upper hall
    hip(b, P @ T(0, hh, 0), hw, hd, 13, ROOF["rouge"], over=8, top=(104, 78), rib=3.2)
    # the upper hall: the round window with the village's emblem, the balcony over the square
    U = P @ T(0, hh + 12.4, 0)
    uw, ud, uh = 100, 76, 20
    b.solid(U, 0, uh / 2, 0, uw, uh, ud)
    for s in "SENW":
        F, L = side(U, uw, ud, s)
        n = int(round(L / 12.5))
        for k in range(n):
            x0, x1 = L * k / n, L * (k + 1) / n
            wall(b, F, x0, x1, 0, uh, 0, PLASTER["creme"], False)
            if s == "S" and abs((x0 + x1) / 2 - L / 2) < 13:
                continue
            if not (s == "S" and k in (1, n - 2)):
                window(b, F, (x0 + x1) / 2, 4, 7, 10.5, 0, WOOD, lit=k % 3 == 1, bars=4)
        posts(b, F, [L * k / n for k in range(n + 1) if not (s == "S" and abs(L * k / n - L / 2) < 9)], 0, uh, 0, 1.5, VERMILION, plain=s != "S")
        rail(b, F, 0, L, .6, 0, 1.6, VERMILION, 1.4, plain=True)
        rail(b, F, 0, L, uh - .8, 0, 1.4, WOOD, 1.2, plain=True)
    F, L = side(U, uw, ud, "S")
    moon(b, F, L / 2, 10.6, 8.4, 0, lit=True, col=VERMILION, cross=False)
    emblem(b, F @ T(L / 2, 9.8, .5), 6.2)
    # the balcony: where the fastest of the village waits
    bw = 52
    b.box("Timber", F @ T(L / 2, -.4, 6), (bw, 1.0, 13), lambda p, c: speck(shade(HONEY, .05 if c[1] > 0 else -.4), p, .08, .3), solid=True)
    for a, c, z, along in ((L / 2 - bw / 2, L / 2 + bw / 2, 12.1, True), (L / 2 - bw / 2 + .4, 0, 6, False), (L / 2 + bw / 2 - .4, 0, 6, False)):
        for y in (3.0, 1.6):
            if along:
                b.box("Timber", F @ T((a + c) / 2, y, z), (c - a, .55, .55), VERMILION)
            else:
                b.box("Timber", F @ T(a, y, z), (.55, .55, 12.4), VERMILION)
        if along:
            b.solid(F, (a + c) / 2, 1.7, z, c - a, 3.4, .7)
            for k in range(8):
                b.box("Timber", F @ T(a + (c - a) * k / 7, 1.6, z), (.9, 3.6, .9), DARK)
        else:
            b.solid(F, a, 1.7, z, .7, 3.4, 12.4)
    for x in (-20, -7, 7, 20):
        b.rod("Timber", F @ Vector((L / 2 + x, -9, .2)), F @ Vector((L / 2 + x, -1, 10)), .7, DARK, 6)
    for s in (-1, 1):                                    # two long banners
        banner(b, F @ T(L / 2 + s * 31.2, 17.6, 1.6), 6, 14.5, "vermillon")
    irimoya_big(b, U @ T(0, uh, 0), uw, ud, 26, ROOF["rouge"])


def irimoya_big(b, M, w, d, rise, color):
    tw, td = w * .64, d * .44
    hip(b, M, w, d, rise * .46, color, over=8, top=(tw, td), rib=3.2, curl=False)
    gable(b, M @ T(0, rise * .46 - .6, 0), tw, td, rise * .6, color, "x", over=2.6, gend=3, wallc=PLASTER["creme"], rib=3.0)
    for s in (-1, 1):                                    # the ridge's ends: the wave, in copper
        x = s * (tw / 2 + 2.4)
        y = rise * .46 + rise * .6 + .6
        pts = [Vector((x - s * 5, y + .8, 0)), Vector((x - s * 1.4, y + 1.4, 0)), Vector((x + s * 1.8, y + 3.4, 0)), Vector((x + s * 2.6, y + 6.6, 0)), Vector((x + s * .6, y + 8.4, 0)), Vector((x - s * 1.2, y + 7.0, 0)), Vector((x - s * .4, y + 5.6, 0))]
        for k in range(6):
            b.rod("Metal", M @ pts[k], M @ pts[k + 1], 1.25 - .15 * k, COPPER, 8, 1.1 - .15 * k)


def emblem(b, M, r):
    """La Porte: two leaning pillars, a beam like a wave, one lantern (DESIGN's emblem)."""
    for s in (-1, 1):
        q = [(-.98, -.95), (-.62, -.95), (-.40, .42), (-.66, .42)]
        pts = [(s * x * r, y * r) for x, y in q]
        pc = b.pc("Gear")
        for z, inv in ((.9, False),):
            i = [pc.add(M @ Vector((x, y, z)), shade(INK, .06)) for x, y in pts]
            f = i if s > 0 else i[::-1]
            area = sum(pts[k][0] * pts[(k + 1) % 4][1] - pts[(k + 1) % 4][0] * pts[k][1] for k in range(4))
            pc.face(*(i if area > 0 else i[::-1]))
    n = 16
    pc = b.pc("Gear")
    lo, up = [], []
    for k in range(n + 1):
        t = -1.18 + 2.36 * k / n
        y = .56 + .10 * math.cos(t * 2.9) + .16 * abs(t) ** 3
        th = .19 - .05 * abs(t)
        lo.append(pc.add(M @ Vector((t * r, (y - th) * r, 1.0)), INK))
        up.append(pc.add(M @ Vector((t * r, (y + th) * r, 1.0)), shade(INK, .1)))
    for k in range(n):
        pc.face(lo[k], lo[k + 1], up[k + 1], up[k])
    b.lathe("Light", M @ T(0, -.42 * r, .9), [(.08 * r, 0), (.2 * r, .1 * r), (.26 * r, .32 * r), (.2 * r, .54 * r), (.08 * r, .64 * r)], rgb(226, 84, 44), 12)
    b.rod("Gear", M @ Vector((0, .2 * r, .9)), M @ Vector((0, .5 * r, .9)), .03 * r, INK, 4)


def banner(b, M, w, h, cloth, icon="porte"):
    c = CLOTH[cloth]
    pc = b.pc("Cloth")
    b.rod("Timber", M @ Vector((-w / 2 - .8, .2, 0)), M @ Vector((w / 2 + .8, .2, 0)), .35, DARK, 6)
    n = 6
    for sg in (1, -1):
        rows = []
        for k in range(n + 1):
            y = -h * k / n
            rows.append([pc.add(M @ Vector((x, y - (.12 * h if k == n and abs(x) > .1 else 0) * 0, .35 * math.sin(k * 1.1 + x * .3))), shade(CLOTH["lin"] if k in (0, n) else c, -.05 * (k % 2) - (.15 if sg < 0 else 0))) for x in (-w / 2, 0, w / 2)])
        for k in range(n):
            for q in range(2):
                f = (rows[k][q], rows[k + 1][q], rows[k + 1][q + 1], rows[k][q + 1])
                pc.face(*(f if sg > 0 else f[::-1]))
    pictogram(b, M @ T(0, -h * .42, .75), w * .34, icon, CLOTH["lin"])


def big_stone_lantern(b, M, s=1.0):
    b.cyl("Stone", M, 2.4 * s, .9 * s, STONE_DARK, 8)
    b.cyl("Stone", M @ T(0, .9 * s, 0), 1.0 * s, 5 * s, lambda p, y: speck(STONE, p, .1, .5), 8, r2=.8 * s)
    b.cyl("Stone", M @ T(0, 5.8 * s, 0), 2.0 * s, .7 * s, STONE, 8)
    b.box("Light", M @ T(0, 7.4 * s, 0), (1.9 * s, 1.9 * s, 1.9 * s), AMBER)
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.box("Stone", M @ T(sx * 1.05 * s, 7.4 * s, sz * 1.05 * s), (.5 * s, 2.0 * s, .5 * s), STONE_DARK)
    b.lathe("Stone", M @ T(0, 8.4 * s, 0), [(2.9 * s, 0), (2.7 * s, .5 * s), (1.0 * s, 1.7 * s), (.3 * s, 2.0 * s), (.5 * s, 2.6 * s), (.05 * s, 3.2 * s)], lambda p, n: speck(shade(STONE, -.05), p, .1, .5), 8)
    p = M @ Vector((0, 7.4 * s, 0))
    b.lights.append((p.x, p.y, p.z, 26))
    b.solid(M, 0, 5 * s, 0, 3.4 * s, 10 * s, 3.4 * s)


# ================================================================ 02 the academy
@place("School", D.SCHOOL[:2])
def school(b, M):                                       # 288 x 64, the roof walked at +32; the court is on its south
    fl = 11
    H = 2 * fl
    w, d = 282, 54
    slate, ochre, timber = AN["slate"], AN["ochre"], AN["timber"]
    b.box("Stone", M @ T(0, .6, 0), (w + 1, 1.2, d + 1), lambda p, c: speck(STONE, p, .1, .1), skip="-y")
    b.solid(M, 0, H / 2, 0, w, H, d)
    for s in "SENW":
        F, L = side(M, w, d, s)
        n = int(round(L / 11.75))
        for k in range(n):
            x0, x1 = L * k / n, L * (k + 1) / n
            cx = (x0 + x1) / 2
            for f in range(2):
                y0 = fl * f + (1.2 if f == 0 else 0)
                wall(b, F, x0, x1, fl * f, fl * (f + 1), 0, shade(ochre, .05 * f), f == 0)
                if s == "S" and f == 0 and k % 6 == 2:
                    door(b, F, cx, y0, 0, timber, 7, 8.4)
                else:
                    square_window(b, F, cx, y0 + (2.4 if f == 0 else 2.8), 7.0, 6.2, 0, (k * 7 + f * 5) % 5 == 0, k * 2 + f)
        posts(b, F, [L * k / n for k in range(n + 1)], .6, H, 0, 1.3, timber, plain=True)
        rail(b, F, 0, L, fl, 0, 1.4, timber, 1.0, plain=True)
        rail(b, F, 0, L, H - .6, 0, 1.2, timber, .9, plain=True)
        if s != "S":
            for k in range(3, n, 7):
                pipe(b, F, L * k / n + 1.2, 1, H + .6, 0, AN["verdi"])
    # the gallery on the court: the teacher stands under it
    F, L = side(M, w, d, "S")
    gz = 8.6                                            # to z -260.4: the duel's circle starts at -260
    lean(b, F, 3, L - 3, 12.6, gz + .6, 3.0, slate, 0, rib=2.6, solid=True)
    b.box("Timber", F @ T(L / 2, .5, gz / 2), (L - 6, 1.0, gz), lambda p, c: speck(shade(HONEY, .05 if c[1] > 0 else -.35), p, .08, .2), skip="-y", solid=True)
    for k in range(25):
        x = 6 + (L - 12) * k / 24
        b.beam(F @ T(x, 5.2, gz - .8), (.9, 9.0, .9), AN["lacquer"] if k % 4 == 0 else timber)
        if k % 3 == 1:
            lantern(b, F @ T(x + 5.6, 9.0, gz - 1.2), 1.0, light=k % 6 == 1)
    # the roof: its crown is the high way, 32 above the ground
    hip(b, M @ T(0, H, 0), w, d, 10, slate, over=4, top=(236, 20), rib=3.0)
    walk(b, M @ T(0, 32, 0), 236, 20)
    for s in (-1, 1):
        runs(b, side(M, w, d, "E" if s > 0 else "W")[0] @ T(27, 0, 0), 20)


def runs(b, F, h):
    """The footprints of the one who ran up this wall (nobody here climbs a ladder)."""
    from plan01_ninja import foot
    k, y = 0, 1.8
    while y < h:
        foot(b, F @ T(.95 if k % 2 else -.95, y, .14 + .02 * (k % 2)), shade(INK, .1) if y < h - 4 else VERMILION, k % 2 == 1)
        y += 3.1
        k += 1


@place("BellTower", None)
def bell_tower(b, M):
    """The board's bell, in its own small tower at the corner of the yard: four posts, a deck, a slate hat."""
    timber = AN["timber"]
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.beam(M @ T(sx * 4.4, 14, sz * 4.4), (1.7, 28, 1.7), timber)
            b.box("Stone", M @ T(sx * 4.4, .6, sz * 4.4), (3.4, 1.2, 3.4), STONE_DARK, skip="-y")
            b.solid(M, sx * 4.4, 14, sz * 4.4, 1.7, 28, 1.7)
    for s in "SENW":                                     # its braces
        F, L = side(M, 8.8, 8.8, s)
        for y0, y1 in ((2, 9), (9, 16)):
            b.rod("Timber", F @ Vector((0, y0, 0)), F @ Vector((L, y1, 0)), .34, shade(timber, .1), 5)
            b.rod("Timber", F @ Vector((L, y0, 0)), F @ Vector((0, y1, 0)), .34, shade(timber, .1), 5)
        for y in (9, 26.6):
            b.beam(F @ T(L / 2, y, 0), (L, 1.0, 1.0), timber)
    b.box("Timber", M @ T(0, 17.4, 0), (12, 1.0, 12), lambda p, c: speck(shade(HONEY, .04 if c[1] > 0 else -.35), p, .1, .25), solid=True)
    b.lathe("Metal", M @ T(0, 19.8, 0), [(2.9, 0), (3.1, .5), (2.7, 1.2), (2.35, 3.9), (1.6, 5.2), (0, 5.7)], lambda p, n: shade(AN["bronze"], (-.3, .12, 0, .08, .16, .2)[n]), 16)
    for y in (21.2, 23.2):
        b.lathe("Metal", M @ T(0, y, 0), [(2.6, -.16), (2.92, 0), (2.6, .16)], shade(AN["bronze"], -.2), 16)
    b.rod("Timber", M @ Vector((0, 25.2, 0)), M @ Vector((0, 26.8, 0)), .5, timber, 6)
    b.rod("Timber", M @ Vector((-6.4, 21.0, 0)), M @ Vector((-2.0, 21.0, 0)), .55, HONEY, 8)       # the log it is struck with
    for x in (-5.4, -3.2):
        b.rod("Cloth", M @ Vector((x, 21.4, 0)), M @ Vector((x, 26.4, 0)), .12, AN["cream"], 4)
    b.rod("Cloth", M @ Vector((-6.2, 20.8, 0)), M @ Vector((-6.2, 4.0, 0)), .16, AN["cream"], 5)     # its rope, down to the yard
    b.blob(M @ T(-6.2, 3.6, 0), (.5, .8, .5), CLOTH["vermillon"], 6, 4, 0, 0, "Cloth")
    hip(b, M @ T(0, 27.4, 0), 9.6, 9.6, 6.4, AN["slate"], over=3.4, rib=2.0)


@place("TargetWall", None)
def target_wall(b, M):
    """The long wall of painted targets (along x, painted on +z): planks, a timber cap, blades left in it."""
    from plan01_ninja import foot
    timber = AN["timber"]
    r = random.Random(8)
    W, h = 42.0, 11.0
    n = 14
    for k in range(n):
        x = -W / 2 + W * (k + .5) / n
        c = speck(shade(AN["board"], r.uniform(-.08, .06)), (k * 2.1, 1, 0), .12, 1)
        b.box("Timber", M @ T(x, h / 2 + .2, 0), (W / n - .14, h - .4, 1.1), lambda p, q, c=c: shade(c, .03 if q[1] > 0 else -.14), skip="-y")
    for x in (-W / 2 - .4, -W / 6, W / 6, W / 2 + .4):
        b.beam(M @ T(x, h / 2 + .4, -.5), (1.3, h + .8, 1.3), timber)
        b.rod("Timber", M @ Vector((x, h * .7, -1.0)), M @ Vector((x, .2, -4.6)), .5, timber, 5)
    b.box("Timber", M @ T(0, h + .5, 0), (W + 3, .9, 2.4), timber)
    b.box("Tiles", M @ T(0, h + 1.15, 0), (W + 3.6, .5, 3.2), AN["slate"])
    for k in range(5):
        x = -W / 2 + W * (k + .5) / 5
        y = 5.8 + (.5 if k % 2 else -.3)
        for q, (rr, c) in enumerate(((3.3, CLOTH["vermillon"]), (2.45, AN["cream"]), (1.6, CLOTH["indigo"]), (.72, CLOTH["vermillon"]))):
            b.cyl("Gear", M @ T(x, y, .52 + .07 * q) @ Rx(90), rr, .10, c, 20)
        for q in range(2 + k % 2):                       # the blades that hit
            a, d = r.uniform(0, math.tau), r.uniform(.4, 2.6)
            p = Vector((x + math.cos(a) * d, y + math.sin(a) * d, .7))
            t = p + Vector((r.uniform(-.3, .3), r.uniform(.1, .5), 1.7))
            b.rod("Metal", M @ p, M @ t, .16, rgb(120, 128, 138), 5, .10)
            b.rod("Cloth", M @ t, M @ (t + (t - p) * .32), .15, CLOTH["vermillon"], 5)
    b.solid(M, 0, h / 2 + .6, 0, W + 1.5, h + 1.2, 1.8)


@place("YardWall", None)
def yard_wall(b, M):
    """52 studs of the yard's low wall: cream, a slate cap. Over in a hop."""
    b.box("Plaster", M @ T(0, 2.3, 0), (52, 4.6, 1.6), lambda p, c: speck(shade(AN["plaster"], 0 if c[1] > 0 else -.16), p, .05, .1), skip="-y")
    b.box("Stone", M @ T(0, .5, 0), (52.4, 1.0, 2.2), STONE_DARK, skip="-y")
    for k in range(13):
        b.box("Tiles", M @ T(-24 + 4 * k, 4.95, 0), (3.86, .7, 2.7), speck(AN["slate"], (k * 1.9, 0, 0), .12, 1))
    for x in (-26, 26):
        b.beam(M @ T(x, 3.4, 0), (2.2, 6.8, 2.2), AN["timber"])
        b.box("Tiles", M @ T(x, 7.0, 0), (3.6, .6, 3.6), AN["slate"])
    b.solid(M, 0, 2.6, 0, 53, 5.2, 2.0)


@place("TrainPost", None)
def train_post(b, M):
    b.cyl("Timber", M, 1.05, 6.2, lambda p, y: speck(shade(AN["board"], -.12 if y == 0 else .04), p, .14, .3), 9)
    for y in (2.4, 3.0, 3.6, 5.0):
        b.lathe("Cloth", M @ T(0, y, 0), [(1.0, -.26), (1.28, 0), (1.0, .26)], CLOTH["lin"], 10)
    b.solid(M, 0, 3.1, 0, 2.0, 6.2, 2.0)


def walk(b, M, w, d):
    """The flat crown of a big roof: planks between two copper edges, run on."""
    n = max(2, int(w / 6))
    turn = d > w
    if turn:
        M = M @ Ry(90)
        w, d = d, w
        n = max(2, int(w / 6))
    for k in range(n):
        b.box("Timber", M @ T(-w / 2 + w * (k + .5) / n, .1, 0), (w / n - .15, .4, d), speck(shade(HONEY, -.12 + .04 * (k % 3)), (k * 1.7, 0, d), .1, 1), skip="-y")
    for s in (-1, 1):
        b.box("Metal", M @ T(0, .3, s * (d / 2 + .3)), (w, .7, .7), COPPER)


def dojo(b, M, court):
    """48 x 176, walked at +21; `court`: the side of the open court (E or W)."""
    w, d = 44, 172
    wh = 13
    out = "W" if court == "E" else "E"
    sx = 1 if court == "E" else -1
    porch = 6
    blue = ROOF["bleu"]
    b.box("Stone", M @ T(0, .6, 0), (w + 2, 1.2, d + 2), lambda p, c: speck(STONE, p, .1, .1), skip="-y")
    B = M @ T(-sx * porch / 2, 0, 0)
    bw = w - porch
    b.solid(B, 0, wh / 2, 0, bw, wh, d)
    b.solid(M, sx * (w / 2 - porch / 2), .8, 0, porch, 1.6, d)
    for s in "SENW":
        F, L = side(B, bw, d, s)
        n = int(round(L / 9.6))
        for k in range(n):
            x0, x1 = L * k / n, L * (k + 1) / n
            cx = (x0 + x1) / 2
            wall(b, F, x0, x1, 0, wh, 0, PLASTER["creme"])
            if s == court:
                if k % 5 == 2:
                    door(b, F, cx, 1.6, 0, HONEY, 7, 8.6)
                else:
                    window(b, F, cx, 2.4, 8.4, 7.4, 0, DARK, lit=k % 2 == 0, bars=5)
            elif s == out:
                boards(b, F, x0 + .3, x1 - .3, 1.2, 5.4, 0)
                if k % 2:
                    window(b, F, cx, 6.4, 4.8, 3.8, 0, WOOD, bars=2)
            else:
                boards(b, F, x0 + .3, x1 - .3, 1.2, 4.4, 0)
                window(b, F, cx, 5.6, 5, 4.4, 0, WOOD, lit=k == 1)
        posts(b, F, [L * k / n for k in range(n + 1)], .6, wh, 0, 1.0, WOOD, plain=True)
        rail(b, F, 0, L, wh - .6, 0, 1.2, DARK, .9, plain=True)
    # the porch over the court
    F, L = side(B, bw, d, court)
    b.box("Timber", F @ T(L / 2, 1.3, porch / 2), (L, .6, porch), lambda p, c: speck(shade(HONEY, .06 if c[1] > 0 else -.35), p, .08, .2))
    n = 18
    for k in range(n + 1):
        b.beam(F @ T(.6 + (L - 1.2) * k / n, wh / 2 + .8, porch - .6), (.9, wh - 1.4, .9), VERMILION if k % 6 == 0 else WOOD)
        if k % 3 == 1:
            lantern(b, F @ T((L - 1.2) * (k + .5) / n, wh - 1.8, porch - 1.6), .95, light=k % 6 == 1)
    b.beam(F @ T(L / 2, wh - .5, porch - .6), (L, 1.2, .9), WOOD)
    hip(b, M @ T(0, wh, 0), w, d, 8, blue, over=1.9, top=(16, 140), rib=2.8)
    walk(b, M @ T(0, 21, 0), 16, 140)
    # the holds on the outer wall: the way up the plan asks for
    F, L = side(B, bw, d, out)
    for x in (30, 96, 150):
        runs(b, F @ T(x, 0, 0), 13)


@place("DojoWest", D.DOJOS[0][:2])
def dojo_w(b, M):
    dojo(b, M, "E")


@place("DojoEast", D.DOJOS[1][:2])
def dojo_e(b, M):
    dojo(b, M, "W")


@place("Pole", None)
def pole(b, M):
    """One of the four posts of the court (6 x 6), its boards: the kunai's targets."""
    b.box("Stone", M @ T(0, .8, 0), (6, 1.6, 6), lambda p, c: speck(STONE_DARK, p, .1, .4), skip="-y")
    b.beam(M @ T(0, 9, 0), (1.8, 16, 1.8), WOOD)
    for y, s, r in ((12.5, "S", 2.4), (8.2, "S", 1.9)):
        for q, rr, c in ((0, r, CLOTH["lin"]), (1, r * .68, CLOTH["vermillon"]), (2, r * .36, CLOTH["lin"]), (3, r * .14, INK)):
            for sg in (1, -1):
                m = M @ T(0, y, sg * (1.0 + .12 * q)) @ Rx(90 * sg)
                b.cyl("Gear", m, rr, .12, c, 16)
    b.box("Tiles", M @ T(0, 17.4, 0), (4.6, .8, 4.6), ROOF["rouge"])
    b.rod("Cloth", M @ Vector((-1.6, 5.6, 1)), M @ Vector((1.6, 5.6, 1)), .3, ROOF["paille"], 6)
    b.solid(M, 0, 8.5, 0, 2.2, 17, 2.2)
    b.solid(M, 0, .8, 0, 6, 1.6, 6)


# ================================================================ 03 the arena
@place("Arena", D.ARENA_FLOOR[:2])
def arena(b, M):                                        # the track 208 x 208, the stands round it, the four ways
    cx, cz = D.ARENA_FLOOR[:2]
    sand = rgb(222, 190, 136)
    # the track: beaten sand, the circle, a border of flagstones
    pc = b.pc("Ground")
    n = 13
    for i in range(n):
        for k in range(n):
            x0, x1 = -104 + 208 * i / n, -104 + 208 * (i + 1) / n
            z0, z1 = -104 + 208 * k / n, -104 + 208 * (k + 1) / n
            edge = i in (0, n - 1) or k in (0, n - 1)
            q = [pc.add(M @ Vector((x, .10, z)), speck(rgb(188, 170, 142) if edge else shade(sand, -.05), (x, 0, z), .07, .07)) for x, z in ((x0, z1), (x1, z1), (x1, z0), (x0, z0))]
            pc.face(*q)
    disc(b, M, 90, .16, lambda q, a: speck(shade(sand, .05 - .06 * q), (math.cos(a * 6.28) * q * 7, 0, math.sin(a * 6.28) * q * 7), .08, .5), (0, .25, .5, .75, .985), 60)
    ring_marks(b, M, 90, .22, n=48, w=1.8)
    stand_marks(b, M, "x", 24, .24)
    # the stands: four steps of 4, eight blocks
    for (x, z, w, d, top) in D.stands():
        m = M @ T(x - cx, 0, z - cz)
        along_x = w > d
        L = w if along_x else d
        inward = (1 if z < cz else -1) if along_x else (1 if x < cx else -1)
        b.box("Stone", m @ T(0, top / 2 - .3, 0), (w, top - .6, d), lambda p, c, top=top: speck(shade(rgb(176, 132, 98), -.02 if c[1] > 0 else -.28), p, .1, .12), skip="-y+y")
        for q in range(2):                              # the seats: two long planks
            off = (-1.6 + 3.4 * q)
            s_ = (L - .4, .6, 3.0)
            mm = m @ (T(0, top - .3, off) if along_x else T(off, top - .3, 0) @ Ry(90))
            b.box("Timber", mm, s_, speck(shade(HONEY if q else shade(VERMILION, .1), -.04), (x, top, q), .1, .5), skip="-y")
        b.solid(m, 0, top / 2, 0, w, top, d)
    # a rail behind the last row (from row to row, a hop)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for along in ("x", "z"):
                far = 104 + 32
                if along == "x":
                    m = M @ T(sx * 63, 0, sz * 104) @ Ry(0 if sz > 0 else 180)
                else:
                    m = M @ T(sx * 104, 0, sz * 63) @ Ry(90 if sx > 0 else -90)
                F = m @ T(0, 16, 31.4)
                for y in (3.4, 1.8):
                    b.box("Timber", F @ T(0, y, 0), (78, .5, .5), VERMILION)
                for k in range(9):
                    b.box("Timber", F @ T(-38.6 + 77.2 * k / 8, 1.8, 0), (.8, 3.6, .8), DARK, skip="-y")
                b.solid(F, 0, 1.8, 0, 78, 3.6, .7)
                # the back of the stand: boards, arches of shadow
                B = m @ T(0, 0, 32)
                wall(b, B, -39, 39, 0, 16, .02, PLASTER["ocre"])
                for k in range(6):
                    x0 = -39 + 13 * k
                    b.panel("Panes", B, x0 + 2.4, x0 + 10.6, 0, 9.4, .1, INK)
                    posts(b, B, (x0 + 1.6, x0 + 11.4), 0, 16, .1, 1.1, WOOD, plain=True)
                    rail(b, B, x0 + 1.6, x0 + 11.4, 9.8, .1, .9, WOOD, .8, plain=True)
                rail(b, B, -39, 39, 15.4, .1, 1.1, VERMILION, .9, plain=True)
    # the four towers, 36 by 36, up to +34; their banners face out
    for k, (tx, tz) in enumerate(D.ARENA_TOWERS):
        arena_tower(b, M @ T(tx - cx, 0, tz - cz), -1 if tx < cx else 1, -1 if tz < cz else 1)
    # the four ways in: two posts and a lantern each side
    for a in (0, 90, 180, 270):
        m = M @ Ry(a)
        for s in (-1, 1):
            b.beam(m @ T(s * 23, 8, 134), (1.8, 16, 1.8), VERMILION)
            b.box("Stone", m @ T(s * 23, .8, 134), (4, 1.6, 4), STONE_DARK, skip="-y")
            b.solid(m, s * 23, 8, 134, 2, 16, 2)
            lantern(b, m @ T(s * 21, 13.4, 134), 1.3, light=a % 180 == 0)
        slab(b, m @ T(0, 0, 120), 44, 32, .18, 6, 4, lambda x, z: speck(shade(STONE, .06), (x, a, z), .1, .3), gap=.25)


def arena_tower(b, M, ox, oz):
    w = 34
    b.box("Stone", M @ T(0, 5, 0), (w + 2, 10, w + 2), lambda p, c: speck(shade(STONE, -.02 if c[1] > 0 else -.3), p, .12, .15), skip="-y")
    b.solid(M, 0, 5, 0, 36, 10, 36)
    H = 24
    b.solid(M, 0, (10 + H) / 2, 0, w - 4, H - 10, w - 4)
    for s in "SENW":
        F, L = side(M @ T(0, 10, 0), w - 4, w - 4, s)
        wall(b, F, 0, L, 0, H - 10, 0, PLASTER["creme"], False)
        for k in range(3):
            window(b, F, L * (k + .5) / 3, 4.4, 5.4, 6, 0, WOOD, lit=k == 1, bars=3)
        posts(b, F, [L * k / 3 for k in range(4)], 0, H - 10, 0, 1.3, VERMILION, plain=True)
        rail(b, F, 0, L, .7, 0, 1.4, WOOD, 1.0, plain=True)
        # the banners on the faces that look out
        if (s == "E" and ox > 0) or (s == "W" and ox < 0) or (s == "S" and oz > 0) or (s == "N" and oz < 0):
            banner(b, F @ T(L / 2, 13, 1.4), 9, 19, "vermillon", "lame")
    hip(b, M @ T(0, H, 0), w - 4, w - 4, 10, ROOF["rouge"], over=3, rib=2.8)


# ================================================================ the gate
@place("Gate", D.GATE_BEAM[:2])
def gate(b, M):                                         # two towers of 26 x 28 at x ±90, the beam 206 x 24: La Porte
    for s in (-1, 1):
        m = M @ T(s * 90, 0, 0)
        # the stone foot, battered
        pc = b.pc("Stone")
        lo = [(-13, -14), (13, -14), (13, 14), (-13, 14)]
        up = [(-11.4, -12.2), (11.4, -12.2), (11.4, 12.2), (-11.4, 12.2)]
        rows = []
        for k in range(5):
            t = k / 4
            ring = []
            for q in range(4):
                a, c = Vector(lo[q]).lerp(Vector(up[q]), t), Vector(lo[(q + 1) % 4]).lerp(Vector(up[(q + 1) % 4]), t)
                for e in range(4):
                    p = a.lerp(c, e / 4)
                    v = m @ Vector((p.x, 18 * t, p.y))
                    ring.append(pc.add(v, speck(shade(STONE, -.3 + .28 * t + (.05 if k % 2 else 0)), v, .14, .3)))
            rows.append(ring)
        for k in range(4):
            for q in range(16):
                j = (q + 1) % 16
                pc.face(rows[k][j], rows[k][q], rows[k + 1][q], rows[k + 1][j])
        b.box("Stone", m @ T(0, 18.5, 0), (24.6, 1.4, 26), shade(STONE, .08))
        b.solid(m, 0, 9.5, 0, 25, 19, 27)
        # the leaning pillar: four posts of vermilion lacquer, tied, bending over the way in
        lean_x = -s * 9
        for px in (-7, 7):
            for pz in (-7.5, 7.5):
                a, c = Vector((px, 19, pz)), Vector((px * .8 + lean_x, 58, pz * .8))
                rib(b, m, a, c, 2.6, AN["lacquer"])
        for t in (.2, .5, .8):
            y = 19 + 39 * t
            x = lean_x * t
            b.box("Timber", m @ T(x, y, 0), (17.5 - 3 * t, 1.4, 1.8), DARK)
            b.box("Timber", m @ T(x, y, 7.2 - 1.4 * t), (17.5 - 3 * t, 1.6, 1.4), WOOD)
            b.box("Timber", m @ T(x, y, -7.2 + 1.4 * t), (17.5 - 3 * t, 1.6, 1.4), WOOD)
            for px in (-1, 1):
                b.box("Timber", m @ T(x + px * (7.2 - 1.2 * t), y, 0), (1.4, 1.6, 15 - 3 * t), WOOD)
        for k in range(4):                               # the solids follow the lean
            t0, t1 = k / 4, (k + 1) / 4
            b.solid(m, lean_x * (t0 + t1) / 2, 19 + 39 * (t0 + t1) / 2, 0, 17, 39 / 4, 17)
        # the guards' room inside the pillar, half way
        b.box("Plaster", m @ T(lean_x * .34, 32, 0), (11.6, 9, 12.4), lambda p, c: speck(shade(PLASTER["creme"], -.02 if c[1] > 0 else -.2), p, .05, .2))
        for q in ("S", "N"):
            F, L = side(m @ T(lean_x * .34, 27.5, 0), 11.6, 12.4, q)
            lattice(b, F, 1.4, L - 1.4, 2, 7.4, 0, DARK, 1.2, lit=True)
        lantern(b, m @ T(lean_x * .3, 22.6 + 3, 14.4), 1.7, light=True)
        b.box("Timber", m @ T(lean_x * .3, 26, 11), (.6, .6, 8), DARK)
        # the open door, folded back along the yard (out of the street)
        dm = M @ T(s * 78.4, 0, -14) @ Ry(90)
        for k in range(6):
            b.box("Timber", dm @ T(3.2 + 6.1 * k, 17, 0), (5.9, 32, 1.4), lambda p, c, k=k: speck(shade(WOOD, -.05 * (k % 2) - (.15 if c[1] < 0 else 0)), p, .12, .4))
        for y in (6, 17, 28):
            for q in (-1, 1):
                b.box("Metal", dm @ T(18.5, y, q * .9), (36.6, 1.6, .5), shade(COPPER, -.3))
        b.solid(dm, 18.5, 17, 0, 37, 34, 2)
        nobori(b, M @ T(s * 72, 0, 16), 20, "vermillon")
    # the beam: a wave from one pillar to the other, roofed
    wave_beam(b, M)
    # the tie between the pillars, and five amber lanterns in a row under it
    b.beam(M @ T(0, 45.6, 0), (150, 2.6, 3.4), AN["timber"])
    b.solid(M, 0, 45.6, 0, 150, 2.6, 3.4)
    for k in range(5):
        x = -44 + 22 * k
        b.rod("Cloth", M @ Vector((x, 44.4, 0)), M @ Vector((x, 40.8, 0)), .22, AN["timber"], 5)
        lantern(b, M @ T(x, 40.6, 0), 2.7, AMBER)
        b.lights.append((M @ Vector((x, 34, 0))).to_tuple() + (34,)) if k % 2 == 0 else None


def rib(b, M, a, c, w, col):
    """A square post from a to c (it leans)."""
    d = c - a
    q = Vector((0, 1, 0)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    b.beam(M @ Matrix.Translation((a + c) / 2) @ q, (w, d.length, w), col, .3)


def wave_y(x):
    """The beam's line: low in the middle, rising to the pillars, its ends curling up."""
    t = x / 103
    return 55 + 2.6 * math.cos(t * 2.7 + math.pi) + 7.5 * abs(t) ** 3.2


def wave_beam(b, M):
    n = 26
    xs = [-103 + 206 * k / n for k in range(n + 1)]
    pc = b.pc("Timber")
    for (h, d, dy, col) in ((6.4, 10, 0, AN["lacquer"]), (1.8, 13.4, 4.1, AN["timber"])):
        rings = []
        for x in xs:
            y = wave_y(x) + dy
            rings.append([pc.add(M @ Vector((x, y + v * h / 2, z * d / 2)), speck(shade(col, .06 if v > 0 else -.22), (x, y, z), .06, .2)) for v, z in ((-1, 1), (1, 1), (1, -1), (-1, -1))])
        for k in range(n):
            for q in range(4):
                j = (q + 1) % 4
                pc.face(rings[k][q], rings[k + 1][q], rings[k + 1][j], rings[k][j])
        pc.face(*rings[0])
        pc.face(*rings[-1][::-1])
    # its ends curl up, in verdigris
    for s in (-1, 1):
        y = wave_y(103) + 1.0
        pts_ = [Vector((s * 102, y, 0)), Vector((s * 107, y + 2.0, 0)), Vector((s * 110.2, y + 6.0, 0)), Vector((s * 108.6, y + 10.2, 0)), Vector((s * 104.6, y + 11.2, 0)), Vector((s * 102.8, y + 8.4, 0)), Vector((s * 105.2, y + 6.8, 0))]
        for k in range(6):
            b.rod("Metal", M @ pts_[k], M @ pts_[k + 1], 2.0 - .22 * k, AN["verdi"], 9, 1.78 - .22 * k)
    # the braces under it, the sign with the emblem
    for s in (-1, 1):
        for z in (-3.6, 3.6):
            rib(b, M, Vector((s * 78, 42, z)), Vector((s * 52, wave_y(52) - 1.4, z)), 1.6, WOOD)
    for sg in (1, -1):
        F = M @ T(0, 0, 0) @ Ry(0 if sg > 0 else 180)
        b.box("Timber", F @ T(0, wave_y(0) + .4, 6.4), (30, 10.4, 1.2), DARK, skip="-z")
        b.box("Gear", F @ T(0, wave_y(0) + .4, 7.1), (27.6, 8.4, .4), CLOTH["lin"], skip="-z")
        emblem(b, F @ T(0, wave_y(0) + .5, 6.8), 3.6)
    from plan01_ninja import bar_solid                  # stood on: the beam's top is a road
    n = 10
    for k in range(n):
        x0, x1 = -103 + 206 * k / n, -103 + 206 * (k + 1) / n
        bar_solid(b, M @ Vector((x0, wave_y(x0) + 5.0, 0)), M @ Vector((x1, wave_y(x1) + 5.0, 0)), 13.0, 8.0)


# ================================================================ the rampart beside the gate
@place("Rampart", None)
def rampart(b, M):
    """40 studs of the village's wall (along x), 24 high: stone, plaster, a roof of tiles you run on."""
    b.box("Stone", M @ T(0, 3.4, 0), (40, 6.8, 7.4), lambda p, c: speck(shade(STONE, -.02 if c[1] > 0 else -.32), p, .14, .14), skip="-y-x+x")
    for F, _ in (side(M, 40, 6, "S"), side(M, 40, 6, "N")):
        wall(b, F, 0, 40, 6.8, 21, 0, AN["plaster"], False)
        posts(b, F, (0, 10, 20, 30), 6.8, 21, 0, 1.4, AN["timber"], plain=True)
        rail(b, F, 0, 40, 14, 0, 1.1, AN["timber"], .8, plain=True)
        lattice(b, F, 13, 17, 15.4, 18.6, 0, DARK, 1.3)
    gable(b, M @ T(0, 21, 0), 40, 6, 3.2, AN["tile"], "x", over=2.6, gend=0, curl=False, solid=False, rib=4.4)
    b.solid(M, 0, 10.5, 0, 40, 21, 6.4)
    for sg, yaw in ((1, 180), (-1, 0)):
        b.solid(M, 0, 21 + 1.4, sg * 2.8, 40, 3.8, 5.6, "W", yaw)


# ================================================================ the crest
def crag(b, M, w, d, h, seed, front="S", trees=True, stepped=.35, n=None):
    """A ridge of rock over a w by d footprint: beds of stone stepping back, grass on top."""
    r = random.Random(seed)
    pc = b.pc("Stone")
    g = b.pc("Green")
    n = n or max(6, int(w / 7))
    # the profile from the foot (south) to the top, then down behind
    prof = [(0, 0), (.02, .16), (.10, .22), (.12, .44), (.21, .5), (.23, .74), (.32, .80), (.34, .97), (.46, 1.0), (.78, .98), (.92, .6), (1.0, 0)]
    grid = []
    for i in range(n + 1):
        x = -w / 2 + w * i / n
        e = min(i, n - i) / n * 2
        end = smooth(min(1, e * 2.6 + .1)) ** .6
        hh = h * (.72 + .28 * noise.noise(Vector((x * .021 + seed, seed * .7, 0)))) * (.34 + .66 * end)
        row = []
        for j, (t, y) in enumerate(prof):
            px, pz, py = x, d / 2 - t * d, y * hh
            k = noise.noise(Vector((x * .06 + seed, py * .08, seed * 1.3)))
            k2 = noise.noise(Vector((x * .17, py * .2 + seed, 4)))
            if 0 < j < len(prof) - 1:
                pz += (k * 3.4 + k2 * 1.4) * min(1, d / 40)
                py += k2 * 1.6
            if j == 0 or j == len(prof) - 1:
                py = -1
            px += (k2 * 1.8) if 0 < i < n else 0
            pz = max(-d / 2, min(d / 2, pz))
            row.append(Vector((max(-w / 2, min(w / 2, px)), py, pz)))
        grid.append(row)
    warm, cold = rgb(158, 132, 104), rgb(112, 98, 88)
    for i in range(n):
        for j in range(len(prof) - 1):
            top = j in (7, 8, 9)
            q = (grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1])
            tgt = g if top else pc
            ledge = j in (1, 3, 5)
            base = LEAF[1] if top else lerp(cold, warm, .3 + .5 * (j % 2) + .2 * noise.noise(Vector((i * .7, j, seed))))
            if ledge:
                base = lerp(base, LEAF[1], .55)
            ids = [tgt.add(M @ v, speck(shade(base, (-.3 if v.y < 4 else 0)), v, .12, .12)) for v in q]
            tgt.face(*ids)
    for s in (0, n):                                     # the ends closed
        c = pc.add(M @ Vector((grid[s][0].x, 0, 0)), cold)
        ids = [pc.add(M @ v, cold) for v in grid[s]]
        for j in range(len(prof) - 1):
            f = (c, ids[j], ids[j + 1])
            pc.face(*(f[::-1] if s else f))
    # what stops a body: three steps
    b.solid(M, 0, h * .24, 0, w * .98, h * .48, d * .98)
    b.solid(M, 0, h * .62, -d * .1, w * .94, h * .3, d * .74)
    b.solid(M, 0, h * .82, -d * .17, w * .82, h * .3, d * .5)
    return grid


for k, (cx, cz, w, d) in enumerate(D.CREST):
    if k != 3:
        def fn(b, M, w=w, d=d, k=k):
            crag(b, M, w, d, (46, 58, 50, 0, 44, 60, 52)[k], k * 3 + 1)
        PLACE["Crest%d" % (k + 1)] = (fn, (cx, cz))


@place("Crest4", D.CREST[3][:2])
def crest(b, M):                                        # 216 x 124: the terrace of the four stones, over the council's back street
    from plan01_ninja import foot
    w, d = 216, 124
    crag(b, M @ T(0, 0, -13), w, d - 26, 92, 11, n=34)
    ty = 27                                              # the terrace
    F = M @ T(0, 0, d / 2)                               # x along the front, z out: the rock is behind
    zw = -12                                             # the wall's face
    warm = rgb(168, 150, 124)
    r = random.Random(5)
    # the wall: courses of cut stone, leaning a hair, between buttresses
    rows = 6
    for j in range(rows):
        y0, y1 = ty * j / rows, ty * (j + 1) / rows
        x = -95 - (6 if j % 2 else 0)
        while x < 95:
            q = r.uniform(9, 15)
            a, c = max(-95, x), min(95, x + q)
            if c - a > 1:
                k = speck(shade(warm, r.uniform(-.10, .10) - (.10 if j == 0 else 0)), (x, j * 5, 0), .08, 1)
                b.panel("Stone", F, a + .12, c - .12, y0 + .12, y1 - .12, zw + .25, k)
            x += q
    b.box("Stone", F @ T(0, ty / 2, zw - 9), (190, ty, 18), lambda p, c: shade(warm, -.34), skip="-y-z")
    for x in (-95, -20, 20, 95):
        b.box("Stone", F @ T(x, (ty + 4.4) / 2, zw + .6), (6, ty + 4.4, 5), lambda p, c: speck(shade(STONE, .04 if c[1] > 0 else -.22), p, .1, .2), skip="-y")
        b.box("Stone", F @ T(x, ty + 4.9, zw + .6), (7.4, 1.2, 6.4), shade(STONE, .10))
        big_stone_lantern(b, F @ T(x, ty + 5.4, zw + .6), .62)
        b.solid(F, x, (ty + 5) / 2, zw + .6, 6, ty + 5, 5)
    slab(b, F @ T(0, 0, zw - 9), 190, 18, ty + .06, 22, 3, lambda x, z: speck(shade(STONE, .08), (x, 0, z), .1, .3))
    b.solid(F, 0, ty / 2, zw - 9, 190, ty, 18)
    # no stairs up to it: on each side a runway (one breath), and two stones to hop up from
    for s in (-1, 1):
        runway(b, F @ T(s * 57.5, 0, zw + .25), 13, ty)
        for k, (x, h, z) in enumerate(((87.5, 9.0, 9.5), (77.0, 18.0, 5.6))):
            m = F @ T(s * x, 0, zw + z)
            q = 4.3 - .5 * k
            b.lathe("Stone", m, [(q * 1.16, 0), (q * 1.2, 1.2), (q * .98, h * .45), (q * 1.05, h - .9), (q * .96, h), (0, h)], lambda p, i, k=k: speck(shade(STONE, (-.3, -.1, -.06, .04, .12, .14)[i]), p, .16, .3), 9)
            b.lathe("Green", m, [(q * 1.0, h + .02), (q * .62, h + .16), (0, h + .18)], LEAF[1], 9)
            foot(b, m @ T(-.9 * s, h + .3, .3) @ Rx(-90), CLOTH["lin"], False)
            foot(b, m @ T(.9 * s, h + .3, -.5) @ Rx(-90), CLOTH["lin"], True)
            b.solid(m, 0, h / 2, 0, 7, h, 7)
        # the terrace's rail, open over the runway and over the stones
        for x0, x1 in ((22, 49.5), (65.5, 71.5), (82.5, 92)):
            for y in (3.2, 1.7):
                b.box("Timber", F @ T(s * (x0 + x1) / 2, ty + y, zw - .4), (x1 - x0, .5, .5), VERMILION)
            j = max(1, int(round((x1 - x0) / 8)))
            for k in range(j + 1):
                b.box("Timber", F @ T(s * (x0 + (x1 - x0) * k / j), ty + 1.8, zw - .4), (.8, 3.8, .8), DARK, skip="-y")
            b.solid(F, s * (x0 + x1) / 2, ty + 1.8, zw - .4, x1 - x0, 3.6, .6)
    for y in (3.2, 1.7):
        b.box("Timber", F @ T(0, ty + y, zw - .4), (36, .5, .5), VERMILION)
    for k in range(5):
        b.box("Timber", F @ T(-17 + 34 * k / 4, ty + 1.8, zw - .4), (.8, 3.8, .8), DARK, skip="-y")
    b.solid(F, 0, ty + 1.8, zw - .4, 36, 3.6, .6)
    # the middle of the wall: the village's sign over a basin where the rock's water falls
    emblem(b, F @ T(0, 17.5, zw + .5), 6.4)
    b.lathe("Stone", F @ T(0, 0, zw + 6), [(7.6, 0), (8.2, 2.6), (7.0, 2.9), (6.4, 1.2), (0, 1.2)], lambda p, k: speck(shade(STONE, (-.2, .1, .1, -.2, -.3)[k]), p, .1, .2), 20)
    b.lathe("Panes", F @ T(0, 2.1, zw + 6), [(6.8, 0), (0, .02)], rgb(104, 178, 184), 20)
    b.box("Timber", F @ T(0, 8.4, zw + 2.2), (1.4, .9, 4.4), WOOD)
    b.box("Panes", F @ T(0, 5.2, zw + 4.2), (.9, 6.2, .3), rgb(176, 224, 226))
    b.solid(F, 0, 1.4, zw + 6, 15, 2.8, 14)
    # ---- the four stones: one a champion of the season, his name cut in the plate the game writes on
    for k, x in enumerate(D.STONES):
        champion_stone(b, F @ T(x, ty, zw - 12.4), k)


def champion_stone(b, M, k):
    """A standing stone, rough at its back, its face cut flat for a name, a rope round its head, a lamp at its foot."""
    r = random.Random(40 + k)
    h = (17, 21, 19, 16)[k]
    prof = [(4.6, 0), (4.9, h * .16), (4.3, h * .55), (3.9, h * .84), (2.4, h * .97), (0, h)]
    n = 9
    pc = b.pc("Stone")
    idx = []
    for j, (q, y) in enumerate(prof):
        ring = []
        for i in range(n):
            a = i / n * math.tau
            m = 1 + .13 * noise.noise(Vector((math.cos(a) * 1.7 + k * 5, y * .16, math.sin(a) * 1.7)))
            v = Vector((math.cos(a) * q * m * 1.05, y + (.5 * noise.noise(Vector((a, k, 3))) if j == 4 else 0), math.sin(a) * q * m * .62))
            v.z = min(v.z, 1.75)                         # the face, cut flat
            ring.append(pc.add(M @ v, speck(shade(rgb(126, 122, 118), -.24 + .34 * y / h), M @ v, .16, .3)))
        idx.append(ring)
    for j in range(len(prof) - 1):
        for i in range(n):
            q = (i + 1) % n
            pc.face(idx[j][i], idx[j + 1][i], idx[j + 1][q], idx[j][q])
    b.box("Gear", M @ T(0, h * .48, 1.85), (5.2, h * .40, .5), lambda p, c: rgb(52, 48, 52), skip="-z")     # the plate
    for s in (-1, 1):
        b.box("Metal", M @ T(s * 2.75, h * .48, 1.95), (.4, h * .40 + .8, .6), COPPER, skip="-z")
        b.box("Metal", M @ T(0, h * .48 + s * (h * .20 + .2), 1.95), (5.9, .4, .6), COPPER, skip="-z")
    b.lathe("Cloth", M @ T(0, h * .80, 0) @ Matrix.Diagonal((1.05, 1, .56, 1)), [(4.05, -.45), (4.45, 0), (4.05, .45)], CLOTH["lin"], 14)
    for q in range(3):
        b.box("Cloth", M @ T(-1.6 + 1.6 * q, h * .80 - 1.2, 2.62 - .1 * abs(q - 1)), (.7, 1.9, .12), CLOTH["lin"])
    lantern(b, M @ T(-4.0, 2.7, 3.4), .8, light=False)
    lantern(b, M @ T(4.0, 2.7, 3.4), .8, light=True)
    for s in (-1, 1):
        b.box("Stone", M @ T(s * 4.0, .5, 3.4), (1.7, 1.0, 1.7), STONE_DARK, skip="-y")
    b.solid(M, 0, h / 2, 0, 9, h, 5)


def frame_stone(b, M, w, h):
    for s in (-1, 1):
        b.box("Stone", M @ T(s * w / 2, h / 2, 0), (3, h, 4), STONE_DARK)


# ================================================================ the pieces repeated in the streets (their own frame, foot at M)
@place("Lamp", None)
def lamp(b, M):
    b.box("Stone", M @ T(0, .6, 0), (2.2, 1.2, 2.2), STONE_DARK, skip="-y")
    b.beam(M @ T(0, 6.6, 0), (.8, 11.2, .8), DARK)
    b.box("Timber", M @ T(1.0, 12.0, 0), (4.2, .5, .5), WOOD)
    b.rod("Timber", M @ Vector((0, 9.6, 0)), M @ Vector((2.0, 11.8, 0)), .2, WOOD, 5)
    lantern(b, M @ T(2.5, 11.4, 0), 1.15, light=True)
    b.box("Tiles", M @ T(0, 12.7, 0), (1.8, .5, 1.8), ROOF["nuit"])
    b.solid(M, 0, 6, 0, 1, 12, 1)


@place("TwinLamp", None)
def twin_lamp(b, M):
    b.box("Stone", M @ T(0, .7, 0), (2.8, 1.4, 2.8), STONE_DARK, skip="-y")
    b.beam(M @ T(0, 8.6, 0), (1.0, 15, 1.0), VERMILION)
    b.box("Timber", M @ T(0, 15.0, 0), (8.4, .7, .7), DARK)
    for s in (-1, 1):
        lantern(b, M @ T(s * 3.6, 14.4, 0), 1.35, light=s > 0)
        b.rod("Timber", M @ Vector((0, 12, 0)), M @ Vector((s * 3, 14.8, 0)), .22, WOOD, 5)
    b.box("Tiles", M @ T(0, 16.4, 0), (2.4, .6, 2.4), ROOF["rouge"])
    b.solid(M, 0, 8, 0, 1.2, 16, 1.2)


@place("Bench1", None)
def bench1(b, M):
    for x in (-3.4, 3.4):
        b.box("Stone", M @ T(x, .8, 0), (1.2, 1.6, 2.2), STONE_DARK, skip="-y")
    for z in (-.8, 0, .8):
        b.box("Timber", M @ T(0, 1.85, z), (9, .45, .7), HONEY)
    b.solid(M, 0, 1, 0, 9, 2.1, 2.4)


@place("Stall1", None)
def stall1(b, M):
    stall(b, M, "fruits", "moutarde")


@place("Stall2", None)
def stall2(b, M):
    stall(b, M, "poissons", "ciel")


@place("Stall3", None)
def stall3(b, M):
    stall(b, M, "fleurs", "corail")


def stall(b, M, goods, cloth):
    """A market stall 13 x 8, its counter toward +z."""
    stall_island(b, M @ T(0, 0, 1.2), 12, 4.2, goods, cloth)
    for sx in (-1, 1):
        b.rod("Timber", M @ Vector((sx * 6.3, 0, 3.6)), M @ Vector((sx * 6.3, 8.4, 3.6)), .24, DARK, 5)
        b.rod("Timber", M @ Vector((sx * 6.3, 0, -3.6)), M @ Vector((sx * 6.3, 10.2, -3.6)), .24, DARK, 5)
    awning(b, M @ T(0, 0, -3.8), -6.8, 6.8, 10.6, 8.2, 2.2, cloth)
    lantern(b, M @ T(4, 8.6, 2.6), .8, light=True)
    crates(b, M @ T(-4, 0, -2.2), 5, solid=False)


@place("Barrel1", None)
def barrel1(b, M):
    barrel(b, M)
    b.solid(M, 0, 1.45, 0, 2.2, 2.9, 2.2)


@place("Crates1", None)
def crates1(b, M):
    crates(b, M @ T(-1.5, 0, 0), 3)


@place("Planter1", None)
def planter1(b, M):
    planter(b, M, 9, 3, 1.8, "fleurs")
    b.solid(M, 0, 1.2, 0, 9, 2.4, 3)


@place("Hedge1", None)
def hedge1(b, M):
    hedge(b, M, -6, 6, 0, 3.4)
    b.solid(M, 0, 1.6, 0, 12, 3.2, 2.4)


@place("Fence1", None)
def fence1(b, M):
    for x in (-5, 0):
        b.beam(M @ T(x, 1.9, 0), (.8, 3.8, .8), WOOD)
        b.box("Tiles", M @ T(x, 3.9, 0), (1.3, .35, 1.3), ROOF["nuit"])
    for y in (1.2, 2.8):
        b.box("Timber", M @ T(0, y, 0), (10, .5, .4), HONEY)
    for k in range(7):
        b.box("Timber", M @ T(-4.2 + k * 1.4, 2.0, .3), (.5, 3.0, .2), speck(HONEY, (k, 0, 0), .15, 1))
    b.solid(M, 0, 1.9, 0, 10, 3.8, .8)


@place("Nobori1", None)
def nobori1(b, M):
    nobori(b, M, 15, "vermillon")
    b.box("Stone", M @ T(0, .5, 0), (1.6, 1, 1.6), STONE_DARK, skip="-y")


@place("Nobori2", None)
def nobori2(b, M):
    nobori(b, M, 15, "indigo")
    b.box("Stone", M @ T(0, .5, 0), (1.6, 1, 1.6), STONE_DARK, skip="-y")


@place("StoneLantern1", None)
def stone_lantern1(b, M):
    big_stone_lantern(b, M, .75)


@place("Memorial", None)
def memorial(b, M):
    """The garden's end: a tall stone where names are carved, sheltered."""
    b.box("Stone", M @ T(0, .8, 0), (14, 1.6, 10), lambda p, c: speck(shade(STONE, .05 if c[1] > 0 else -.25), p, .1, .3), skip="-y", solid=True)
    b.lathe("Stone", M @ T(0, 1.6, 0) , [(2.4, 0), (2.7, 2), (2.3, 7), (1.2, 9.2), (.2, 9.8)], lambda p, n: speck(shade(rgb(84, 92, 100), .06 * n), p, .08, .3), 6)
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.beam(M @ T(sx * 6, 7.6, sz * 4), (.8, 12, .8), VERMILION)
    gable(b, M @ T(0, 13.4, 0), 13, 9, 4.4, ROOF["bleu"], "x", over=2.4, gend=1.6)
    for x in (-4.4, 4.4):
        planter(b, M @ T(x, 1.6, 3.4), 3.4, 1.4, 1.0)
    b.solid(M, 0, 6, 0, 4.4, 10, 4.4)


@place("Torii1", None)
def torii1(b, M):
    """The little shrine under the crest, its gate stood on by the one who watches."""
    for s in (-1, 1):
        rib(b, M, Vector((s * 9, 0, 0)), Vector((s * 8, 17, 0)), 1.9, VERMILION)
        b.cyl("Stone", M @ T(s * 9, 0, 0), 2.2, 1.4, STONE_DARK, 10)
        b.solid(M, s * 8.5, 8.5, 0, 2.2, 17, 2.2)
    b.box("Timber", M @ T(0, 13.4, 0), (21, 1.5, 1.4), VERMILION)
    n = 10
    pc = b.pc("Timber")
    for (h, d, dy, c) in ((1.8, 2.8, 17.8, VERMILION), (1.0, 3.8, 19.2, INK)):
        rings = []
        for k in range(n + 1):
            t = -1 + 2 * k / n
            y = dy + 1.2 * abs(t) ** 2.6
            rings.append([pc.add(M @ Vector((t * 13.6, y + v * h / 2, z * d / 2)), shade(c, .05 if v > 0 else -.2)) for v, z in ((-1, 1), (1, 1), (1, -1), (-1, -1))])
        for k in range(n):
            for q in range(4):
                j = (q + 1) % 4
                pc.face(rings[k][q], rings[k + 1][q], rings[k + 1][j], rings[k][j])
        pc.face(*rings[0])
        pc.face(*rings[-1][::-1])
    b.solid(M, 0, 18.8, 0, 26, 2.2, 3.8)
    b.box("Timber", M @ T(0, 15.6, 0), (3.4, 3.0, 1.6), DARK)
    emblem(b, M @ T(0, 15.6, .2), 1.3)
    # the shrine behind
    S = M @ T(0, 0, -24)
    b.box("Stone", S @ T(0, 1.2, 0), (18, 2.4, 14), lambda p, c: speck(STONE, p, .1, .3), skip="-y", solid=True)
    b.box("Timber", S @ T(0, 6.6, 0), (11, 8.4, 8), lambda p, c: speck(shade(HONEY, -.1 if c[1] > 0 else -.3), p, .1, .3), solid=True)
    F, L = side(S @ T(0, 2.4, 0), 11, 8, "S")
    door(b, F, L / 2, 0, 0, VERMILION, 5, 6.4)
    gable(b, S @ T(0, 10.8, 0), 12, 9, 6, ROOF["cuivre"], "x", over=3.4, gend=2.6)
    b.rod("Cloth", S @ Vector((-6, 9.6, 5.4)), S @ Vector((6, 9.6, 5.4)), .5, ROOF["paille"], 7)
    for k in range(5):
        b.box("Cloth", S @ T(-4.8 + 2.4 * k, 8.4, 5.4), (.9, 1.9, .1), CLOTH["lin"])


@place("TreeRound", None)
def tree_round(b, M):
    tree_big(b, M, 1)


@place("TreeTall", None)
def tree_tall(b, M):
    tree_big(b, M, 2)


@place("TreeCherry", None)
def tree_cherry(b, M):
    """A cherry in bloom: one bent trunk, limbs that spread low and wide, clouds of petals."""
    from plan01_trees import Field, bark_piece, leaves_piece, _limbs, PINK
    r = random.Random(33)
    f = Field((-20, -2.5, -20), (20, 34, 20), .42)
    pts = [Vector((0, -1.5, 0)), Vector((1.2, 4.5, .4)), Vector((-.4, 9.5, .9)), Vector((.2, 13, 0))]
    for k in range(3):
        f.cone(pts[k], pts[k + 1], 1.75 - .28 * k, 1.75 - .28 * (k + 1), 1.0, .22, .8, 3)
    for k in range(6):
        t = k / 6 * math.tau
        f.cone(Vector((math.cos(t) * .6, 2.6, math.sin(t) * .6)), Vector((math.cos(t + .2) * 4.6, -.6, math.sin(t + .2) * 4.6)), 1.0, .2, 1.3)
    cones, tips = [], []
    for k in range(5):
        t = k / 5 * math.tau + r.uniform(-.25, .25)
        tips += _limbs(r, pts[2] + Vector((0, .8 * (k % 3), 0)), Vector((math.cos(t), .5, math.sin(t))), 8.6, .95, 1, .8, cones, .16)
    for p, q, ra, rb in cones:
        f.cone(p, q, ra, max(.2, rb), .8)
    f.rough(.1, .7)
    clouds = [(t + Vector((0, 1.2, 0)), (r.uniform(4.8, 6.2),) * 1 + (r.uniform(2.7, 3.5),) + (r.uniform(4.8, 6.2),), r.random()) for t, _ in tips]
    top = max(t.y for t, _ in tips)
    for k in range(3):
        t = k * 2.1
        clouds.append((Vector((math.cos(t) * 3.6, top + 1.8, math.sin(t) * 3.6)), (6.4, 3.4, 6.4), .85))
    b.pieces["Bark"] = bark_piece("Bark", f, 900, moss=.25, tint=rgb(92, 68, 62))
    b.pieces["Leaves"] = leaves_piece("Leaves", clouds, .82, 1.45, PINK, seed=4, droop=.2)
    b.solid(M, 0, 6, 0, 2.6, 12, 2.6)


@place("TreePine", None)
def tree_pine(b, M):
    pine(b, M, 30)
    b.solid(M, .6, 6, 0, 2.4, 12, 2.4)


def tree_big(b, M, v):
    from plan01_trees import grow
    grow(b, M, v)


@place("TreeFar", None)
def tree_far(b, M):
    """A tree of the woods beyond the wall: seen from afar only."""
    from plan01_trees import leaves_piece
    r = random.Random(9)
    b.rod("Timber", M @ Vector((0, -1, 0)), M @ Vector((.6, 16, .3)), 1.5, DARK, 6, .8)
    clouds = [(Vector((0, 27, 0)), (9, 7, 9), .8), (Vector((6, 20, 3)), (8, 5.6, 8), .4), (Vector((-6, 21, 2)), (8, 5.4, 8), .5), (Vector((1, 19, -7)), (8, 5.6, 8), .4)]
    b.pieces["Leaves"] = leaves_piece("Leaves", clouds, .34, 2.7, seed=4)


@place("Paving", None)
def paving(b, M):
    """40 by 40 of the avenue's flagstones: the way from the gate to the council."""
    r = random.Random(3)
    pc = b.pc("Ground")
    q = [pc.add(M @ Vector((x, .10, z)), rgb(122, 110, 94)) for x, z in ((-20, 20), (20, 20), (20, -20), (-20, -20))]
    pc.face(*q)
    rows = 7
    for k in range(rows):
        z0, z1 = -20 + 40 * k / rows + .16, -20 + 40 * (k + 1) / rows - .16
        x = -20 - (3 if k % 2 else 0)
        while x < 20:
            w = r.uniform(5, 8.4)
            a, c = max(-20, x) + .16, min(20, x + w) - .16
            if c - a > .8:
                col = speck(lerp(rgb(188, 172, 146), rgb(160, 150, 136), r.random()), (x, k * 3, 0), .06, 1)
                q = [pc.add(M @ Vector((xx, .17, zz)), shade(col, e)) for xx, zz, e in ((a, z1, -.04), (c, z1, -.04), (c, z0, .05), (a, z0, .05))]
                pc.face(*q)
            x += w


@place("Kerbs", (0, 0))
def kerbs(b, M):
    """The line of stones along every street of the plan, a tuft here and there."""
    r = random.Random(21)
    pc = b.pc("Stone")
    rects = [v for k, v in D.STREETS.items() if k not in ("ArenaNorth",)]

    def inside(x, z):
        return any(a < x < c and e < z < f for a, e, c, f in rects)

    def stone(x, z, along, w):
        c = speck(shade(STONE, r.uniform(-.16, .1)), (x, 0, z), .1, 1)
        s = (w - .3, .36, 1.5) if along == "x" else (1.5, .36, w - .3)
        b.box("Stone", M @ T(x, .18, z), s, lambda p, k: shade(c, .04 if k[1] > 0 else -.2), skip="-y")
    grass = b.pc("Green")

    def tuft(x, z):
        for t in range(3):
            a = r.uniform(0, 3.14)
            h, w = r.uniform(1.0, 2.2), r.uniform(.35, .6)
            dx, dz = math.cos(a) * w, math.sin(a) * w
            c = LEAF[r.randrange(1, 3)]
            tip = Vector((x + r.uniform(-.7, .7), h, z + r.uniform(-.7, .7)))
            i = [grass.add(M @ Vector((x - dx, 0, z - dz)), shade(c, -.4)), grass.add(M @ Vector((x + dx, 0, z + dz)), shade(c, -.4)), grass.add(M @ tip, shade(c, .1))]
            grass.face(*i)
            j = [grass.add(grass.v[q], grass.c[q]) for q in i]
            grass.face(*j[::-1])
    for (x0, z0, x1, z1) in rects:
        for z, out in ((z0, -1), (z1, 1)):
            x = x0
            while x < x1:
                w = min(r.uniform(5.5, 8.5), x1 - x)
                if w > 1.5 and not inside(x + w / 2, z + out * 1.2) and not inside(x + w / 2, z + out * .2) and z < 419 and not (z > 400):
                    stone(x + w / 2, z + out * .5, "x", w)
                    if r.random() < .5:
                        tuft(x + r.uniform(0, w), z + out * r.uniform(1.8, 4))
                x += w
        for x, out in ((x0, -1), (x1, 1)):
            z = z0
            while z < z1:
                w = min(r.uniform(5.5, 8.5), z1 - z)
                if w > 1.5 and not inside(x + out * 1.2, z + w / 2) and not inside(x + out * .2, z + w / 2) and z < 396:
                    stone(x + out * .5, z + w / 2, "z", w)
                    if r.random() < .5:
                        tuft(x + out * r.uniform(1.8, 4), z + r.uniform(0, w))
                z += w


def circle_mark(r_, axis, start):
    def fn(b, M):
        ring_stones(b, M, r_, .19, int(r_ * .9))
        ring_marks(b, M, r_, .23, n=40)
        stand_marks(b, M, axis, start, .26)
    return fn


for _k, _n in (("Street", "MarkStreet"), ("Plaza", "MarkPlaza"), ("Market", "MarkMarket"), ("Academy", "MarkAcademy")):
    _x, _y, _z, _d, _a, _s = D.DUELS[_k]
    PLACE[_n] = (circle_mark(_d / 2, _a, _s), (_x, _z))


@place("Petals", None)
def petals(b, M):
    """What a cherry tree lets fall: two dozen petals flat on the ground, 14 round."""
    r = random.Random(8)
    pc = b.pc("Ground")
    for k in range(46):
        a, q = r.uniform(0, math.tau), 15 * math.sqrt(r.random())
        x, z, t, w = math.cos(a) * q, math.sin(a) * q, r.uniform(0, math.pi), r.uniform(.35, .62)
        c = lerp(rgb(246, 190, 204), rgb(255, 232, 236), r.random())
        i = [pc.add(M @ Vector((x + math.cos(t + e) * w * m, .24 + .002 * (k % 9), z + math.sin(t + e) * w * m)), c) for e, m in ((0, 1.3), (1.4, .7), (math.pi, 1.1), (4.9, .7))]
        pc.face(i[0], i[3], i[2], i[1])


@place("Garland", None)
def garland(b, M):
    """Thirty-two studs of small lanterns and paper flags between two street lamps, along x, hung at 13."""
    n = 16
    pts = [Vector((-16 + 32 * k / n, 13.4 - 3.2 * (1 - (2 * k / n - 1) ** 2), 0)) for k in range(n + 1)]
    for a, c in zip(pts, pts[1:]):
        b.rod("Timber", M @ a, M @ c, .09, DARK, 4)
    for k in range(1, n):
        p = pts[k]
        if k % 4 == 2:
            lantern(b, M @ T(p.x, p.y - .1, 0), .62, light=False)
        else:
            c = CLOTH[("vermillon", "moutarde", "lin", "ciel")[k % 4]]
            for s in (1, -1):
                q = [b.pc("Cloth").add(M @ Vector(v), shade(c, 0 if s > 0 else -.1)) for v in ((p.x - .7, p.y, 0), (p.x + .7, p.y, 0), (p.x, p.y - 1.7, 0))]
                b.pc("Cloth").face(*(q[::-1] if s > 0 else q))


@place("Pebbles", None)
def pebbles(b, M):
    """A worn corner of ground: flat stones and blades, 9 round. Never in a circle."""
    r = random.Random(31)
    for k in range(13):
        a, q = r.uniform(0, math.tau), 8 * math.sqrt(r.random())
        s = r.uniform(.35, 1.1)
        b.blob(M @ T(math.cos(a) * q, .08, math.sin(a) * q), (s * 1.3, s * .5, s), shade(STONE, r.uniform(-.2, .12)), 6, 3, .3, k)
