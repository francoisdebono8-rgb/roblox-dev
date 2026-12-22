"""The village made to be run through (22/12, 0 h 29, François: « rends ça joli et adapte aux
courses, mouvements, monde ninja »): a second village over the first one, crossed without
touching the ground.

  * giants: trees of 95 studs whose limbs are walked on, a deck round the trunk, pegs in a
    spiral to go up without a wall run;
  * masts with a round perch, a chakra leap apart (69 studs flat at most, Client/HubLeap),
    and lantern ropes between them, thick enough to run on;
  * perches up the hospital's and the academy's outer walls (the plan: « prises sur les murs
    extérieurs »), and ink footprints that show where a wall is run up;
  * no ramp and no stairs (22/12, 0 h 54: « pas de rampe on est des ninjas »): walls run up in one
    breath (plan01_places.runway) and rows of posts, each a hop higher than the last;
  * and what makes it pretty: a pond and the lantern canal behind the council (one runs on the water), its red
    bridges, flower beds, bamboo, bushes, tufts.

Nothing of it stands in a street or a duel's circle (plan01_village.check). Our own drawing.
"""
import math, random
from mathutils import Vector, Matrix, noise
from plan01_kit import *
from plan01_places import place, PLACE, ring_stones, slab, emblem, disc
import plan01_data as D
import plan01_trees as TR


# ---------------------------------------------------------------- solids turned any way
def bar_solid(b, a, c, w, h):
    """What stops a body along a limb, a rope or a plank: a box from a to c, its top through them."""
    a, c = Vector(a), Vector(c)
    d = c - a
    L = d.length
    yaw = math.degrees(math.atan2(d.x, d.z))
    pitch = -math.degrees(math.asin(max(-1, min(1, d.y / L))))
    m = (a + c) / 2 - Vector((0, h / 2, 0))
    b.solids.append(("L", m.x, m.y, m.z, w, h, L, yaw, pitch))


def turned_box(b, x, y, z, sx, sy, sz, yaw):
    b.solids.append(("L", x, y, z, sx, sy, sz, yaw, 0))


def drum(b, x, z, y0, y1, r):
    """A round trunk: two boxes at 45 degrees, faces wide enough to run up."""
    s = r * 1.84
    for yaw in (0, 45):
        turned_box(b, x, (y0 + y1) / 2, z, s, y1 - y0, s, yaw)


# ---------------------------------------------------------------- the giants
def ring_deck(b, c, y, r0, r1, n=16, open_at=()):
    """A deck of planks round a trunk, its braces, a rope rail, a lantern in four."""
    for k in range(n):
        a0, a1 = (k + .04) / n * math.tau, (k + .96) / n * math.tau
        col = speck(shade(HONEY, -.06 + .05 * (k % 3)), (k * 2.1, y, 0), .14, 1)
        pc = b.pc("Timber")
        q = []
        for yy in (y, y - .8):
            for r, a in ((r0, a0), (r1, a0), (r1, a1), (r0, a1)):
                q.append(pc.add(Vector((c[0] + math.cos(a) * r, yy, c[1] + math.sin(a) * r)), shade(col, .05 if yy == y else -.35)))
        pc.face(q[0], q[3], q[2], q[1])
        pc.face(q[4], q[5], q[6], q[7])
        pc.face(q[1], q[2], q[6], q[5])
        pc.face(q[0], q[1], q[5], q[4])
        pc.face(q[2], q[3], q[7], q[6])
        am = (a0 + a1) / 2
        if k % 2 == 0:
            b.rod("Timber", (c[0] + math.cos(am) * r0 * .8, y - 6.5, c[1] + math.sin(am) * r0 * .8), (c[0] + math.cos(am) * (r1 - 1), y - .8, c[1] + math.sin(am) * (r1 - 1)), .45, DARK, 5)
    m = 8
    for k in range(m):
        a = (k + .5) / m * math.tau
        rm = (r0 + r1) / 2
        turned_box(b, c[0] + math.cos(a) * rm, y - .45, c[1] + math.sin(a) * rm, 2 * r1 * math.tan(math.pi / m) * .98, .9, r1 - r0, 90 - math.degrees(a))
    posts_ = []
    for k in range(n):
        a = k / n * math.tau
        if any(abs((math.degrees(a) - o + 180) % 360 - 180) < 26 for o in open_at):
            posts_.append(None)
            continue
        p = Vector((c[0] + math.cos(a) * (r1 - .5), y, c[1] + math.sin(a) * (r1 - .5)))
        b.box("Timber", Matrix.Translation(p + Vector((0, 1.9, 0))), (.55, 3.8, .55), VERMILION if k % 4 == 0 else DARK, skip="-y")
        posts_.append(p)
        if k % 4 == 0:
            lantern(b, Matrix.Translation(p + Vector((0, 5.6, 0))), .9, light=k == 0)
            b.rod("Timber", p + Vector((0, 3.6, 0)), p + Vector((0, 6.1, 0)), .14, DARK, 4)
    for p, q in zip(posts_, posts_[1:] + posts_[:1]):
        if p and q:
            for h, dip in ((3.4, .5), (1.9, .35)):
                mid = (p + q) / 2 + Vector((0, h - dip, 0))
                b.rod("Cloth", p + Vector((0, h, 0)), mid, .13, shade(CLOTH["lin"], -.25), 4)
                b.rod("Cloth", mid, q + Vector((0, h, 0)), .13, shade(CLOTH["lin"], -.25), 4)


def spiral(b, r, y1, turn0, step=2.3, per=30):
    """Pegs up a trunk: each a plank on two bolts, a hop apart."""
    n = int(y1 / step)
    for k in range(n):
        a = math.radians(turn0 + k * per)
        y = step * (k + 1)
        M = Matrix.Translation((math.cos(a) * r, y, math.sin(a) * r)) @ Ry(90 - math.degrees(a))
        c = speck(HONEY, (k * 1.3, y, 0), .16, 1)
        b.box("Timber", M @ T(0, -.35, 0), (4.2, .7, 3.6), lambda p, q, c=c: shade(c, .05 if q[1] > 0 else -.3))
        b.box("Timber", M @ T(0, -.35, 1.85), (4.3, .8, .3), VERMILION, skip="-z")
        b.rod("Timber", M @ Vector((0, -2.6, -1.6)), M @ Vector((0, -.7, 1.0)), .32, DARK, 5)
        turned_box(b, math.cos(a) * r, y - .4, math.sin(a) * r, 4.2, .8, 3.6, 90 - math.degrees(a))


def giant(b, v):
    """v 1: the wide one, a hut on its lower deck. v 2: the tall one, two decks. Its three great limbs
    are flat on top and level, to run on: `limbs` = (height, azimuth, length)."""
    r = random.Random(100 + v)
    H = {1: 60, 2: 70}[v]
    R = {1: 7.4, 2: 6.4}[v]
    limbs = {1: ((27, 20, 33), (27, 200, 30), (43, 112, 30), (43, 292, 31)), 2: ((30, 75, 29), (46, 195, 32), (46, 330, 30), (60, 100, 26))}[v]
    f = TR.Field((-46, -4, -46), (46, H + 26, 46), .85)
    bend = Vector((1.6, 0, -1.2)) if v == 1 else Vector((-1.4, 0, 1.0))
    pts = [Vector((0, -3, 0)), Vector((0, H * .3, 0)) + bend, Vector((0, H * .65, 0)) + bend * .5, Vector((0, H, 0))]
    rad = [R * 1.25, R * .98, R * .8, R * .52]
    for k in range(3):
        f.cone(pts[k], pts[k + 1], rad[k], rad[k + 1], 3.0, .8, .7, v)
    for k in range(9):                                      # the roots, ridges to climb on
        a = k / 9 * math.tau + r.uniform(-.15, .15)
        L = R * r.uniform(2.3, 3.0)
        m = Vector((math.cos(a) * R * 1.35, 3.4, math.sin(a) * R * 1.35))
        f.cone(Vector((math.cos(a) * R * .5, 12, math.sin(a) * R * .5)), m, R * .5, R * .36, 4.0)
        f.cone(m, Vector((math.cos(a + .22) * L, -1.6, math.sin(a + .22) * L)), R * .36, .8, 2.4)
    clouds, runs = [], []
    for (y, az, L) in limbs:
        a = math.radians(az)
        d = Vector((math.cos(a), 0, math.sin(a)))
        p0, p1 = Vector((0, y - 3.1, 0)) + d * 2, Vector((0, y - 2.7, 0)) + d * L
        f.cone(Vector((0, y - 8, 0)) + d * R * .4, p0 + d * 8, 3.4, 3.2, 3.2)
        f.cone(p0, p1, 3.7, 2.7, 2.6, .35, .2, v + y)
        runs.append((y, d, L))
        # its forks, past where one runs
        for s in (-1, 1):
            q = p1 + (d + Vector((-d.z, 0, d.x)) * s * .8 + Vector((0, .75, 0))).normalized() * 11
            f.cone(p1 - d * 2, q, 2.0, .7, 1.6)
            clouds.append((q + Vector((0, 3, 0)), (10.5, 6.6, 10.5), .45 + .2 * s))
        clouds.append((p1 + d * 7 + Vector((0, -1.5, 0)), (8.6, 4.8, 8.6), .25))
    for k in range(6):                                      # the head: limbs that open like a fan
        a = k / 6 * math.tau + .4 * v
        d = Vector((math.cos(a), 0, math.sin(a)))
        q = Vector((0, H + 9 + 3 * (k % 2), 0)) + d * (15 + 3 * (k % 2))
        f.cone(Vector((0, H - 5, 0)), q, 2.8, .8, 2.4)
        clouds.append((q + Vector((0, 3.5, 0)), (12.5, 8.4, 12.5), .5 + .1 * (k % 3)))
    clouds += [(Vector((0, H + 16, 0)), (15, 9, 15), .8), (Vector((3, H + 21, -3)), (10, 6.5, 10), .95)]
    for (y, d, L) in runs:                                  # flat to run on, from the trunk to the fork
        lo = Vector((min(0, d.x * L) - 4.6, y - 1.2, min(0, d.z * L) - 4.6))
        hi = Vector((max(0, d.x * L) + 4.6, y + 4.0, max(0, d.z * L) + 4.6))
        s, G = f._part(np_(lo), np_(hi))
        away = np.abs(G[0] * -d.z + G[2] * d.x)             # only over the limb, never into the trunk
        along = G[0] * d.x + G[2] * d.z
        over = (away < 4.4) & (along > R * .95) & (along < L + 1)
        e = (G[1] - y).astype(np.float32)
        o = f.d[s]
        k_ = 1.0
        h = np.clip(k_ - np.abs(o - e), 0, None) / k_
        f.d[s] = np.where(over, np.maximum(o, e) + h * h * k_ * .25, o)
    f.rough(.34, .24)
    b.pieces["Bark"] = TR.bark_piece("Bark", f, 5200, moss=.75, ground=2)
    b.pieces["Leaves"] = TR.leaves_piece("Leaves", clouds, .78, 2.3, TR.GREEN, seed=v + 5)
    # ---- what stops a body
    drum(b, 0, 0, 0, H * .5, R * 1.02)
    drum(b, 0, 0, H * .5, H, R * .74)
    for (y, d, L) in runs:
        bar_solid(b, d * (R * .6) + Vector((0, y, 0)), d * (L + 1.5) + Vector((0, y, 0)), 5.4, 3.4)
    # ---- the decks, the pegs, the hut
    y1, az1 = limbs[0][0], [az for y, az, L in limbs if y == limbs[0][0]]
    ring_deck(b, (0, 0), y1 + .25, R * .95, R + 8.5, 16, az1)
    spiral(b, R + 2.1, y1 - 1.4, az1[0] + 40, 2.35, 27)
    y2, az2 = limbs[2][0], [az for y, az, L in limbs if y == limbs[2][0]]
    ring_deck(b, (0, 0), y2 + .25, R * .8, R + 7.0, 14, az2)
    if v == 1:
        hut(b, T(0, y1 + .3, 0) @ Ry(20) @ T(0, 0, R + 4.2))
    # a rope of paper round the trunk, laid on the bark (the field says where it is)
    m = 18
    ring = []
    for k in range(m):
        a = k / m * math.tau
        y = 14.5 - .8 * (k % 2)
        t = np.arange(R * .5, R * 3, .12)
        d = f.sample(np.stack([np.cos(a) * t, np.full_like(t, y), np.sin(a) * t], 1))
        out = t[np.argmax(d > .25)] if (d > .25).any() else R * 1.4
        ring.append(Vector((math.cos(a) * (out + .35), y, math.sin(a) * (out + .35))))
    for k in range(m):
        p, q = ring[k], ring[(k + 1) % m]
        b.rod("Cloth", p, q, .42, CLOTH["lin"], 6)
        if k % 3 == 0:
            a = k / m * math.tau
            u = Vector((math.cos(a), 0, math.sin(a)))
            for j in range(2):
                b.box("Cloth", Matrix.Translation(p + u * (.4 + .3 * j) + Vector((0, -1.6 - 1.9 * j, 0))) @ Ry(90 - math.degrees(a)), (1.5, 1.9, .14), CLOTH["lin"])


def np_(v):
    return np.array((v[0], v[1], v[2]), float)


import numpy as np


def hut(b, M):
    """A lookout's hut on the deck: a door one can stand in, a round window, a little roof."""
    w, d, h = 9, 7, 7.5
    for s in "SENW":
        F, L = side(M, w, d, s)
        if s == "S":
            b.panel("Timber", F, 0, 2.2, 0, h, 0, speck(HONEY, (1, 2, 3)))
            b.panel("Timber", F, 6.8, L, 0, h, 0, speck(HONEY, (4, 2, 3)))
            b.panel("Timber", F, 2.2, 6.8, 6.4, h, 0, HONEY)
            noren(b, F @ T(4.5, 6.4, .2), 4.4, 2.6, "indigo")
        else:
            boards(b, F, 0, L, 0, h, 0, HONEY)
            if s != "N":
                moon(b, F, L / 2, 4.2, 1.7, .1, lit=True, col=VERMILION)
        posts(b, F, (0,), 0, h, .1, .8, DARK, plain=True)
    gable(b, M @ T(0, h, 0), w, d, 4.2, ROOF["brun"], "x", over=1.8, gend=1.0, solid=False, rib=1.8)
    lantern(b, M @ T(w / 2 + .6, 6.6, d / 2 + .6), 1.0, light=True)


@place("Giant1", None)
def giant1(b, M):
    giant(b, 1)


@place("Giant2", None)
def giant2(b, M):
    giant(b, 2)


# ---------------------------------------------------------------- the masts and the ropes
def mast(b, h, flag):
    b.lathe("Stone", T(0), [(3.4, 0), (3.5, 1.4), (2.5, 2.2), (1.6, 2.4)], lambda p, n: speck(shade(STONE, (-.25, .06, .1, 0)[n]), p, .12, .3), 10)
    b.rod("Timber", (0, 1.5, 0), (0, h + 12, 0), 1.25, lambda p, k: speck(shade(VERMILION, -.15 if k == 0 else .03), p, .08, .2), 9, .55)
    for k in range(int(h / 4.4)):                            # the rungs, both sides
        y = 5 + k * 4.4
        if y > h - 3:
            break
        b.box("Timber", T(0, y, 0) @ Ry(90 * (k % 2)), (5.2, .5, .6), DARK)
    n = 10
    r = 5.0
    pc = b.pc("Timber")
    for k in range(n):                                       # the perch: ten planks in a wheel
        a0, a1 = (k + .03) / n * math.tau, (k + .97) / n * math.tau
        c = speck(shade(HONEY, .05 * (k % 2) - .03), (k, h, 0), .12, 1)
        q = [pc.add(Vector((math.cos(a) * rr, h - dy, math.sin(a) * rr)), shade(c, .04 if dy == 0 else -.35)) for dy in (0, .7) for rr, a in ((1.0, a0), (r, a0), (r, a1), (1.0, a1))]
        pc.face(q[0], q[3], q[2], q[1])
        pc.face(q[4], q[5], q[6], q[7])
        pc.face(q[1], q[2], q[6], q[5])
    b.lathe("Timber", T(0, h - .5, 0), [(r + .25, -.35), (r + .3, .5), (r - .15, .55), (r - .15, -.35)], VERMILION, 20)
    for k in range(5):
        a = k / 5 * math.tau + .3
        b.rod("Timber", (0, h - 6, 0), (math.cos(a) * (r - .6), h - .7, math.sin(a) * (r - .6)), .34, DARK, 5)
    # its head: a lantern, a long swallow-tailed flag
    b.rod("Timber", (0, h + 9.4, 0), (3.4, h + 9.4, 0), .22, DARK, 5)
    lantern(b, T(3.2, h + 9.2, 0), 1.5, light=True)
    b.blob(T(0, h + 12.4, 0), (.9, .9, .9), BRASS, 8, 5, 0, 0, "Metal")
    c = CLOTH[flag]
    pts = [(0, 11.4, 0), (-3.4, 11.0, .5), (-6.8, 10.7, -.3), (-10, 10.2, .5)]
    pc = b.pc("Cloth")
    for s in (1, -1):
        row = []
        for k, (x, y, z) in enumerate(pts):
            hh = 2.6 - .45 * k
            row.append((pc.add(Vector((x, h + y, z)), shade(c, .05 - .05 * k)), pc.add(Vector((x, h + y - hh, z)), shade(c, -.08 - .05 * k))))
        for (p, q), (p2, q2) in zip(row, row[1:]):
            pc.face(*((p, q, q2, p2) if s > 0 else (p, p2, q2, q)))
    b.solids.append(("B", 0, h / 2, 0, 1.8, h, 1.8, 0))


for _h, _f in ((34, "ciel"), (46, "vermillon"), (56, "moutarde")):
    PLACE["Mast%d" % _h] = ((lambda b, M, h=_h, f=_f: mast(b, h, f)), None)
PERCHES = {"Mast34": (0, 33.7, 0, 8.6), "Mast46": (0, 45.7, 0, 8.6), "Mast56": (0, 55.7, 0, 8.6)}     # (its top: the planks)


def rope(b, a, c, sag, kind=0):
    """A thick rope from a to c, lanterns and paper hung under it, a path on top."""
    a, c = Vector(a), Vector(c)
    L = (c - a).length
    n = max(8, int(L / 9))
    pts = [a.lerp(c, k / n) - Vector((0, sag * (1 - (2 * k / n - 1) ** 2), 0)) for k in range(n + 1)]
    for k, (p, q) in enumerate(zip(pts, pts[1:])):
        b.rod("Cloth", p, q, .52, speck(shade(HONEY, .18), (k * 1.7, 0, 0), .12, 1), 7)
        b.rod("Cloth", p.lerp(q, .46), p.lerp(q, .54), .68, VERMILION, 7)       # its whippings: where the foot goes
    r = random.Random(int(L))
    for k in range(1, n):
        p = pts[k] - Vector((0, .5, 0))
        if k % 3 == 1:
            lantern(b, Matrix.Translation(p - Vector((0, .6, 0))), 1.25, light=k % 6 == 1)
        else:
            col = CLOTH[("vermillon", "moutarde", "lin", "ciel", "corail")[(k * 3 + kind) % 5]]
            d = (c - a).normalized()
            for s in (1, -1):
                q = [b.pc("Cloth").add(p + d * x + Vector((0, y, 0)), shade(col, 0 if s > 0 else -.12)) for x, y in ((-1.5, 0), (1.5, 0), (0, -3.4))]
                b.pc("Cloth").face(*(q if s > 0 else q[::-1]))
    m = max(4, n // 3)
    for k in range(m):
        i, j = n * k // m, n * (k + 1) // m
        bar_solid(b, pts[i] + Vector((0, .5, 0)), pts[j] + Vector((0, .5, 0)), 2.6, 1.0)


# from, to (x, y, z), how much it hangs: from a perch to a perch, never over a duel's circle nor the market
ROPES = {
    "Rope1": ((-86, 46.2, 186), (86, 46.2, 186), 4.5),          # over the avenue's north end: the council is framed under it
    "Rope2": ((-161, 63.6, -128), (-89, 56.2, -128), 3.0),      # from the hospital's roof to the council's west mast
    "Rope3": ((-94, 46.2, 190), (-176, 43.4, 236), 3.5),        # from the avenue's mast into the gardens' giant
    "Rope4": ((99, 46.2, -122), (134, 43.4, 6), 4.0),           # from the council's east mast to the plaza's giant
    "Rope5": ((94, 46.2, 190), (124, 43.4, 372), 6.0),          # over the smithy and the tea house to the gate's giant
}


def _rope(name):
    a, c, sag = ROPES[name]
    mx, mz = (a[0] + c[0]) / 2, (a[2] + c[2]) / 2
    return (lambda b, M: rope(b, (a[0] - mx, a[1], a[2] - mz), (c[0] - mx, c[1], c[2] - mz), sag, int(name[-1]))), (mx, mz)


for _n in ROPES:
    PLACE[_n] = _rope(_n)


# ---------------------------------------------------------------- the walls
@place("Pegs", None)
def pegs(b, M):
    """Seven perches up an outer wall (the wall is z = 0, out is +z), 60 high: hop, hop, or a run between two."""
    for k in range(7):
        x, y = (-9, 0, 9, 0)[k % 4], 8.2 * (k + 1)
        c = speck(HONEY, (k * 2.7, y, 1), .14, 1)
        b.box("Timber", M @ T(x, y - .4, 2.1), (6.4, .8, 4.2), lambda p, q, c=c: shade(c, .06 if q[1] > 0 else -.3), skip="-z")
        b.box("Timber", M @ T(x, y - .4, 4.3), (6.6, 1.0, .4), VERMILION, skip="-z")
        for s in (-2.2, 2.2):
            b.rod("Timber", M @ Vector((x + s, y - 4.6, .2)), M @ Vector((x + s, y - .8, 3.4)), .4, DARK, 5)
        b.solid(M, x, y - .4, 2.2, 6.4, .8, 4.4)
        if k % 2 == 0:
            lantern(b, M @ T(x + 3.9, y + 1.6, .9), .85, light=k == 2)


def foot(b, M, col, right):
    """One bare footprint, as brushed: the ball, the heel, five toes."""
    pc = b.pc("Ground")

    def spot(x, y, rx, ry, n=8):
        c = pc.add(M @ Vector((x, y, 0)), col)
        q = [pc.add(M @ Vector((x + math.cos(i / n * math.tau) * rx, y + math.sin(i / n * math.tau) * ry, 0)), col) for i in range(n)]
        for i in range(n):
            pc.face(c, q[i], q[(i + 1) % n])
    s = 1 if right else -1
    spot(0, .55, .62, .72)
    spot(-.06 * s, -.85, .42, .55)
    for k in range(5):
        spot((-.52 + .26 * k) * s, 1.42 + (.1, .16, .12, .02, -.12)[k], .13 + .03 * (k == 0), .16, 6)


@place("Prints", None)
def prints(b, M):
    """Where one runs up: fourteen footprints in ink, straight up a wall (z = 0, out +z), 46 high."""
    for k in range(14):
        y = 2.2 + k * 3.2
        foot(b, M @ T((.95 if k % 2 else -.95) + .5 * math.sin(k * .7), y, .14) @ Rz(5 * math.sin(k * .9)), shade(INK, .1) if k < 12 else VERMILION, k % 2 == 1)


@place("PrintsLow", None)
def prints_low(b, M):
    """The same on the village's wall, 18 high, then along it."""
    for k in range(5):
        foot(b, M @ T(.9 if k % 2 else -.9, 2.0 + k * 3.1, .14), shade(INK, .1), k % 2 == 1)
    for k in range(9):
        foot(b, M @ T(3.4 + k * 3.3, 15.4 + (.8 if k % 2 else -.8) - .05 * k * k, .14) @ Rz(-84 - k), shade(INK, .1) if k < 7 else VERMILION, k % 2 == 1)


# ---------------------------------------------------------------- the posts
POST_COL = ("mousse", "ciel", "indigo", "lin", "moutarde", "corail", "vermillon")


def post(b, k):
    """The k-th of the seven posts up to the hospital's roof: a bare trunk, a pad of straw on its head,
    as many dots as its rank, its colour warmer the higher it is."""
    h = D.POST_H[k]
    col = CLOTH[POST_COL[k]]
    r = random.Random(70 + k)
    b.lathe("Stone", T(0), [(4.5, 0), (4.6, 1.0), (3.7, 1.7), (3.0, 1.9)], lambda p, n: speck(shade(STONE, (-.28, .05, .1, 0)[n]), p, .12, .3), 10)
    wood = rgb(172, 140, 102)
    seg = max(1, int(h / 9))
    for j in range(seg):                                 # the trunk, a hair crooked, its knots
        y0, y1 = 1.2 + (h - 2.4) * j / seg, 1.2 + (h - 2.4) * (j + 1) / seg
        b.rod("Timber", (0, y0, 0), (0, y1, 0), 2.95 - .3 * j / seg, lambda p, q: speck(shade(wood, -.16 if q == 0 and j == 0 else 0), p, .16, .22), 12, 2.95 - .3 * (j + 1) / seg)
    for y in ([h * .34, h * .62] if h > 12 else [h * .45]):   # rope, wound three times, its end hanging
        for q in range(3):
            b.lathe("Cloth", T(0, y + q * .62, 0), [(2.86, -.34), (3.22, 0), (2.86, .34)], shade(CLOTH["lin"], -.10 - .05 * (q % 2)), 14)
        a = r.uniform(0, math.tau)
        b.rod("Cloth", (math.cos(a) * 3.1, y, math.sin(a) * 3.1), (math.cos(a) * 3.3, y - 2.6, math.sin(a) * 3.3), .22, CLOTH["lin"], 5, .1)
    b.lathe("Cloth", T(0, h - 3.0, 0), [(2.78, -1.0), (2.98, -.9), (2.98, .9), (2.78, 1.0)], col, 14)
    for s in (0, 180):                                   # its rank, in dots, read from both sides
        M = Ry(s) @ T(0, h - 3.0, 3.02)
        n = k + 1
        for i in range(n):
            row, q = (0, i) if n <= 4 or i < 4 else (1, i - 4)
            m = min(n, 4) if row == 0 else n - 4
            b.blob(M @ T((q - (m - 1) / 2) * .82, (.42 if n > 4 else 0) - .84 * row, -.16 * ((q - (m - 1) / 2) * .82) ** 2 * 1.0), (.30, .30, .10), INK if POST_COL[k] in ("lin", "moutarde") else CLOTH["lin"], 7, 4, 0, i, "Gear")
    # the pad: straw in wedges, a border of its colour
    n = 16
    pc = b.pc("Timber")
    for i in range(n):
        a0, a1 = i / n * math.tau, (i + 1) / n * math.tau
        for q, (r0, r1) in enumerate(((0, 1.5), (1.5, 2.8), (2.8, 3.7))):
            c = speck(shade(rgb(214, 190, 120), (.06 if (i + q) % 2 else -.07)), (i * 2.0, q, k), .08, 1)
            v = [pc.add(Vector((math.cos(a) * rr, h, math.sin(a) * rr)), c) for a, rr in ((a0, r0), (a0, r1), (a1, r1), (a1, r0))]
            pc.face(v[0], v[3], v[2], v[1]) if r0 else pc.face(v[0], v[2], v[1])
    b.lathe("Cloth", T(0, h, 0), [(2.6, -1.5), (3.8, -.95), (4.15, -.5), (4.1, .02), (3.68, .03)], lambda p, q: shade(col, (-.4, -.2, 0, .08, .08)[q]), 16)
    # a thin streamer at its back, out of the landing
    a = r.uniform(.6, 1.4) + math.pi
    x, z = math.cos(a) * 3.9, math.sin(a) * 3.9
    b.rod("Timber", (x, h - 1.4, z), (x, h + 6.6, z), .16, DARK, 5, .1)
    row = []
    pcc = b.pc("Cloth")
    for s in (1, -1):
        row = []
        for i in range(6):
            t = i / 5
            yy = h + 6.3 - .5 * t - .5 * math.sin(t * 5 + k)
            row.append((pcc.add(Vector((x - 6.4 * t, yy, z + .5 * math.sin(t * 6 + k))), shade(col, .04 - .06 * t)), pcc.add(Vector((x - 6.4 * t, yy - 1.25 + .7 * t, z + .5 * math.sin(t * 6 + k))), shade(col, -.10 - .06 * t))))
        for (p0, q0), (p1, q1) in zip(row, row[1:]):
            pcc.face(*((p0, q0, q1, p1) if s > 0 else (p0, p1, q1, q0)))
    if k % 2:
        b.rod("Timber", (0, h - 5.2, 2.6), (0, h - 5.2, 5.0), .18, DARK, 5)
        lantern(b, T(0, h - 6.0, 4.8), 1.1, light=k in (3, 5))
    b.solids.append(("B", 0, h / 2, 0, 6, h, 6, 0))


for _k in range(7):
    PLACE["Post%d" % (_k + 1)] = ((lambda b, M, k=_k: post(b, k)), None)
    PERCHES["Post%d" % (_k + 1)] = (0, D.POST_H[_k] - .3, 0, 7.0)
PERCHES["BellTower"] = (0, 17.6, 0, 8.0)


# ---------------------------------------------------------------- the water
def arch(b, M, L, rise, w):
    """A red bridge, bent just enough to be a bow (along x), its planks, its rail."""
    n = 14

    def at(t):
        return Vector((-L / 2 + L * t, rise * (1 - (2 * t - 1) ** 2) + .5, 0))
    for k in range(n):
        p, q = at(k / n), at((k + 1) / n)
        m = (p + q) / 2
        ang = math.degrees(math.atan2(q.y - p.y, q.x - p.x))
        c = speck(shade(HONEY, .04 * (k % 2) - .02), (k * 2.2, 1, 0), .14, 1)
        b.box("Timber", M @ Matrix.Translation(m) @ Rz(ang), ((q - p).length - .12, .6, w - 1.2), lambda v, u, c=c: shade(c, .05 if u[1] > 0 else -.35))
        for s in (-1, 1):
            b.box("Timber", M @ Matrix.Translation(m + Vector((0, -.3, s * (w / 2 - .3)))) @ Rz(ang), ((q - p).length + .1, 1.5, .8), shade(VERMILION, -.06))
            b.box("Timber", M @ Matrix.Translation(m + Vector((0, 3.5, s * (w / 2 - .3)))) @ Rz(ang), ((q - p).length + .1, .5, .6), VERMILION)
    for k in range(0, n + 1, 2):
        p = at(k / n)
        for s in (-1, 1):
            b.box("Timber", M @ Matrix.Translation(p + Vector((0, 2.0, s * (w / 2 - .3)))), (.8, 4.4, .8), VERMILION, skip="-y")
            if k in (0, n):
                b.blob(M @ Matrix.Translation(p + Vector((0, 4.7, s * (w / 2 - .3)))), (.62, .8, .62), BRASS, 8, 5, 0, 0, "Metal")
    x = (M.to_3x3() @ Vector((1, 0, 0)))
    for k in range(7):
        p, q = M @ at(k / 7), M @ at((k + 1) / 7)
        bar_solid(b, p + Vector((0, .3, 0)), q + Vector((0, .3, 0)), w - 1.0, .9)
    for s in (-1, 1):
        p, q = M @ (at(.25) + Vector((0, 2.6, s * (w / 2 - .3)))), M @ (at(.75) + Vector((0, 2.6, s * (w / 2 - .3))))
        bar_solid(b, p + Vector((0, 1, 0)), q + Vector((0, 1, 0)), .5, 3.0)


def lily(b, x, z, s, k, y=-.62):
    pc = b.pc("Green")
    n = 10
    c = lerp(LEAF[1], LEAF[2], (k % 3) / 3)
    m = pc.add(Vector((x, y, z)), shade(c, -.1))
    q = [pc.add(Vector((x + math.cos((i + .5) / (n + 1) * math.tau + k) * s, y + .02, z + math.sin((i + .5) / (n + 1) * math.tau + k) * s)), c) for i in range(n)]
    for i in range(n - 1):
        pc.face(m, q[i + 1], q[i])
    if k % 3 == 0:
        for i in range(6):
            a = i / 6 * math.tau
            b.blob(T(x + math.cos(a) * .5, y + .5, z + math.sin(a) * .5) @ Rz(0), (.42, .5, .42), FLOWERS[2], 5, 3, .1, i)
        b.blob(T(x, y + .6, z), (.35, .4, .35), FLOWERS[1], 5, 3, 0, 0)


def paper_boat(b, M, c):
    """A folded boat, a flame in a paper cup in the middle of it."""
    pc = b.pc("Cloth")
    L, w, h = 2.3, 1.0, 1.1
    v = {"a": (-L, h, 0), "b": (L, h, 0), "c": (0, .1, -w), "d": (0, .1, w), "e": (-L * .45, -.1, 0), "f": (L * .45, -.1, 0), "g": (0, h * .9, -w * .9), "h": (0, h * .9, w * .9)}
    for t in (("a", "e", "d"), ("a", "d", "h"), ("b", "d", "f"), ("b", "h", "d"), ("a", "c", "e"), ("a", "g", "c"), ("b", "f", "c"), ("b", "c", "g"), ("e", "f", "d"), ("e", "c", "f")):
        for o in (1, -1):
            i = [pc.add(M @ Vector(v[q]), shade(c, (.08 if q in "abgh" else -.14) - (.1 if o < 0 else 0))) for q in t[::o]]
            pc.face(*i)
    b.cyl("Light", M @ T(0, .1, 0), .62, 1.5, lambda p, y: lerp(AMBER, PAPER, .2 + .5 * y), 8, r2=.78)


def koi(b, x, z, a, k):
    """A carp just under the surface."""
    c = (rgb(236, 112, 58), rgb(244, 236, 222), rgb(230, 160, 60))[k % 3]
    M = T(x, -1.5, z) @ Ry(a)
    b.blob(M, (.55, .38, 1.7), c, 7, 5, .05, k, "Gear")
    b.blob(M @ T(0, .16, .3), (.42, .3, .6), CLOTH["vermillon"] if k % 3 == 1 else shade(c, .3), 6, 4, .1, k, "Gear")
    b.blob(M @ T(0, 0, -2.0) @ Ry(24), (.12, .4, .75), shade(c, .2), 5, 3, .1, k, "Gear")


CANAL = (-98, -323, 98, -303)


@place("Canal", (0, -313))
def canal(b, M):
    """The lantern canal, behind the council: stone sides, paper boats, carps, the great bow bridge on the axis
    of the hall and the four stones, stepping stones east and west."""
    x0, z0, x1, z1 = CANAL
    w, d = x1 - x0, z1 - z0
    r = random.Random(77)
    for s in (-1, 1):                                        # its two banks
        x = -w / 2
        while x < w / 2:
            q = min(r.uniform(5, 8.4), w / 2 - x)
            if q > 1:
                c = speck(shade(STONE, r.uniform(-.12, .1)), (x, s, 0), .1, 1)
                b.box("Stone", T(x + q / 2, -1.4, s * (d / 2 + .3)), (q - .12, 3.8, 2.4), lambda p, u, c=c: shade(c, .05 if u[1] > 0 else -.35), skip="-y")
            x += q
    for s in (-1, 1):
        z = -d / 2
        for k in range(3):
            c = speck(shade(STONE_DARK, .1), (k, s, 9), .1, 1)
            b.box("Stone", T(s * (w / 2 + .3), -1.4, z + d / 6 + k * d / 3), (2.4, 3.8, d / 3 - .12), lambda p, u, c=c: shade(c, .05 if u[1] > 0 else -.35), skip="-y")
    arch(b, Ry(90), d + 14, 2.2, 13)
    for s in (-1, 1):                                        # stepping stones: a hop each
        for k in range(4):
            x, z = s * 58 + (1.6 if k % 2 else -1.6), -d / 2 + 2.8 + k * (d - 5.6) / 3
            b.cyl("Stone", T(x, -5, z), 2.5, 5.35, lambda p, y: speck(shade(STONE, .08), p, .1, .3), 9)
            b.solids.append(("B", x, -2.3, z, 4.2, 5.3, 4.2, 0))
    for k in range(7):                                       # paper boats, a flame in each
        x, z = -84 + 27.5 * k + r.uniform(-4, 4), r.uniform(-6, 6)
        if abs(x) < 9 or abs(abs(x) - 58) < 5:
            x += 11
        c = CLOTH[("lin", "corail", "moutarde", "ciel")[k % 4]]
        M2 = T(x, -.62, z) @ Ry(r.uniform(0, 180))
        paper_boat(b, M2, c)
        if k % 3 == 0:
            b.lights.append((x, 1.2, z, 16))
    for k in range(9):
        koi(b, r.uniform(-88, 88), r.uniform(-7, 7), r.uniform(0, 360), k)
    for k in range(16):
        x, z = r.uniform(-92, 92), r.choice((-1, 1)) * r.uniform(5.5, 8.6)
        if abs(x) > 11 and abs(abs(x) - 58) > 6:
            lily(b, x, z, r.uniform(1.1, 2.0), k)
    for s in (-1, 1):
        for x in (-80, -34, 34, 80):
            m = T(x, 0, s * (d / 2 + 4.4))
            b.box("Stone", m @ T(0, .5, 0), (1.8, 1.0, 1.8), STONE_DARK, skip="-y")
            b.box("Timber", m @ T(0, 3.2, 0), (.6, 5.2, .6), DARK, skip="-y")
            lantern(b, m @ T(0, 6.8, 0), 1.15, light=x > 0)


POND = (-528, -430, 27, 27)                                  # centre, half sizes: water one runs on


@place("Pond", (POND[0], POND[1]))
def pond_place(b, M):
    """The watcher's pond, in the north-west corner: a ragged shore, reeds, lilies, a small pier."""
    _, _, rx, rz = POND
    r = random.Random(19)
    n = 40
    g, st = b.pc("Green"), b.pc("Ground")
    rows = []
    for k in range(n):
        a = k / n * math.tau
        w = 1 + .07 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, 5)))
        row = []
        for q, y, pc, c in ((1.34, .06, g, LEAF[1]), (1.20, .34, g, LEAF[2]), (1.08, .30, st, rgb(188, 164, 120)), (.94, -1.1, st, rgb(140, 118, 84)), (.86, -3.2, st, rgb(90, 80, 62))):
            p = Vector((math.cos(a) * rx * q * w, y, math.sin(a) * rz * q * w))
            row.append((p, pc, speck(c, p, .12, .2)))
        rows.append(row)
    for k in range(n):
        A, B = rows[k], rows[(k + 1) % n]
        for j in range(4):
            pc = A[j][1] if A[j][1] is A[j + 1][1] else st
            q = [pc.add(p, c) for p, _, c in (A[j], B[j], B[j + 1], A[j + 1])]
            pc.face(q[0], q[1], q[2], q[3]) if (B[j][0] - A[j][0]).cross(A[j + 1][0] - A[j][0]).y > 0 else pc.face(q[3], q[2], q[1], q[0])
    for k in range(24):
        a = k / 24 * math.tau + r.uniform(-.08, .08)
        if abs(math.sin(a) - 1) < .05:
            continue
        s = r.uniform(.9, 2.6)
        b.blob(T(math.cos(a) * rx * 1.05, s * .2, math.sin(a) * rz * 1.05), (s * 1.3, s, s * 1.1), shade(STONE, r.uniform(-.25, .05)), 7, 5, .35, k, "Stone")
    for k in range(9):                                       # reeds
        a = r.uniform(0, math.tau)
        x, z = math.cos(a) * rx * .93, math.sin(a) * rz * .93
        for q in range(7):
            dx, dz = r.uniform(-1.4, 1.4), r.uniform(-1.4, 1.4)
            h = r.uniform(4, 7)
            b.rod("Green", (x + dx, -1.4, z + dz), (x + dx * 1.5, h, z + dz * 1.5), .13, shade(LEAF[2], r.uniform(-.2, .1)), 4, .04)
            if q % 3 == 0:
                b.rod("Timber", (x + dx * 1.42, h * .8, z + dz * 1.42), (x + dx * 1.5, h * 1.05, z + dz * 1.5), .3, shade(WOOD, .05), 5)
    for k in range(13):
        a, q = r.uniform(0, math.tau), r.uniform(.3, .8)
        lily(b, math.cos(a) * rx * q, math.sin(a) * rz * q, r.uniform(1.4, 2.6), k)
    for k in range(6):
        a = r.uniform(0, math.tau)
        koi(b, math.cos(a) * 13, math.sin(a) * 13, r.uniform(0, 360), k)
    for k in range(9):                                       # the pier, from the south shore
        z = rz * 1.16 - k * 2.5
        b.box("Timber", T(0, 1.0, z), (6.2, .5, 2.3), speck(HONEY, (k * 2, 0, 1), .16, 1))
    for z in (rz * 1.0, rz * .6, rz * .36):
        for s in (-1, 1):
            b.rod("Timber", (s * 2.8, -4, z), (s * 2.8, 2.9, z), .42, DARK, 6)
    b.solids.append(("B", 0, .8, rz * .77, 6.2, .9, rz * .9, 0))
    lantern(b, T(2.8, 5.0, rz * .36), 1.0, light=True)
    b.rod("Timber", (2.8, 2.8, rz * .36), (2.8, 5.5, rz * .36), .16, DARK, 5)


def water_rows():
    """The holes in the ground the water fills: (x0, z0, x1, z1, depth), rows for the round pond."""
    out = [CANAL + (6,)]
    cx, cz, rx, rz = POND
    n = 9
    for k in range(n):
        z0, z1 = -rz + 2 * rz * k / n, -rz + 2 * rz * (k + 1) / n
        m = min(abs(z0), abs(z1)) if z0 * z1 > 0 else 0
        hw = rx * math.sqrt(max(0, 1 - (max(abs(z0), abs(z1)) * .5 + m * .5) ** 2 / rz ** 2))
        out.append((round(cx - hw, 1), round(cz + z0, 1), round(cx + hw, 1), round(cz + z1, 1), 8))
    return out


# ---------------------------------------------------------------- the green
@place("Tufts", None)
def tufts(b, M):
    r = random.Random(3)
    pc = b.pc("Green")
    for k in range(9):
        a, q = r.uniform(0, math.tau), 6 * math.sqrt(r.random())
        x, z = math.cos(a) * q, math.sin(a) * q
        for t in range(3):
            y = r.uniform(0, 3.14)
            h, w = r.uniform(1.1, 2.6), r.uniform(.3, .55)
            dx, dz = math.cos(y) * w, math.sin(y) * w
            c = LEAF[r.randrange(1, 3)]
            tip = Vector((x + r.uniform(-.9, .9), h, z + r.uniform(-.9, .9)))
            i = [pc.add(Vector((x - dx, 0, z - dz)), shade(c, -.35)), pc.add(Vector((x + dx, 0, z + dz)), shade(c, -.35)), pc.add(tip, shade(c, .14))]
            pc.face(*i)
            j = [pc.add(pc.v[e], pc.c[e]) for e in i]
            pc.face(*j[::-1])


def meadow(b, seed, cols):
    r = random.Random(seed)
    for k in range(30):
        a, q = r.uniform(0, math.tau), 6.4 * math.sqrt(r.random())
        x, z, h = math.cos(a) * q, math.sin(a) * q, r.uniform(.8, 1.9)
        b.rod("Green", (x, 0, z), (x + r.uniform(-.2, .2), h, z + r.uniform(-.2, .2)), .07, LEAF[1], 3)
        c = cols[k % len(cols)]
        for s in (0, 90):
            i = [b.pc("Cloth").add(T(x, h, z) @ Ry(s + k * 37) @ Rx(-60) @ Vector(v), shade(c, e)) for v, e in (((-.42, 0, 0), -.05), ((0, -.42, 0), -.1), ((.42, 0, 0), .05), ((0, .42, 0), .15))]
            b.pc("Cloth").face(*i)
            j = [b.pc("Cloth").add(b.pc("Cloth").v[e], b.pc("Cloth").c[e]) for e in i]
            b.pc("Cloth").face(*j[::-1])


@place("Meadow1", None)
def meadow1(b, M):
    meadow(b, 5, (FLOWERS[0], FLOWERS[3], FLOWERS[1]))


@place("Meadow2", None)
def meadow2(b, M):
    meadow(b, 6, (FLOWERS[4], FLOWERS[2], FLOWERS[3]))


@place("Bush1", None)
def bush1(b, M):
    for k, (x, z, s) in enumerate(((0, 0, 2.6), (2.7, .6, 1.9), (-2.4, 1.0, 2.0), (.6, -2.2, 1.7))):
        b.blob(T(x, s * .62, z), (s, s * .86, s), LEAF[k % 2], 8, 5, .25, k + 3)
    r = random.Random(12)
    for k in range(16):
        a, y = r.uniform(0, math.tau), r.uniform(1.0, 2.8)
        b.blob(T(math.cos(a) * 2.6, y, math.sin(a) * 2.3), (.34, .3, .34), FLOWERS[(k % 2) * 2], 5, 3, .1, k)


@place("Rocks1", None)
def rocks1(b, M):
    for k, (x, z, s) in enumerate(((0, 0, 3.4), (4.2, 1.6, 2.2), (-3.4, 2.4, 1.7), (2.0, -3.4, 1.3))):
        b.blob(T(x, s * .5, z), (s * 1.25, s, s * 1.0), shade(STONE, -.14 + .05 * k), 8, 6, .4, k * 7 + 2, "Stone")
        if s > 2:
            b.blob(T(x, s * 1.2, z), (s * .9, s * .28, s * .75), LEAF[1], 7, 3, .3, k)
    b.solid(T(0), 0, 1.6, 0, 6.4, 3.4, 5)
    b.solid(T(0), 4.2, 1.0, 1.6, 4, 2.2, 3.4)


@place("Bamboo1", None)
def bamboo1(b, M):
    bamboo(b, M, 13, 27, 6.2)
    b.solid(M, 0, 4, 0, 5, 8, 5)


@place("Bed1", None)
def bed1(b, M):
    """A flower bed against a wall or along a path: 14 by 3.4, low stones, earth, two rows of colour."""
    r = random.Random(9)
    for s in (-1, 1):
        for k in range(6):
            b.blob(T(-5.8 + 2.34 * k, .25, s * 1.6), (1.25, .5, .5), shade(STONE, r.uniform(-.15, .1)), 6, 3, .25, k, "Stone")
    b.box("Ground", T(0, .22, 0), (13.4, .44, 2.8), rgb(92, 66, 48), skip="-y")
    for k in range(26):
        x, z, h = -6.2 + 12.4 * (k + .5) / 26, (-.7, .7, 0)[k % 3], r.uniform(1.2, 2.3)
        b.rod("Green", (x, .4, z), (x, h, z), .09, LEAF[1], 4)
        b.blob(T(x, h, z), (.5, .42, .5), FLOWERS[(k * 2 + k // 5) % 5], 5, 3, .15, k)
        if k % 3 == 0:
            b.blob(T(x, .9, z), (.9, .5, .6), LEAF[1 + k % 2], 5, 3, .3, k)
