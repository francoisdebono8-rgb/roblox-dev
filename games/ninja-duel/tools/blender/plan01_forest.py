"""The forest before the gate (22/12; François, 21/12: « les arbres, on peut courir dessus […] là c'est
juste du décor planté, généré aléatoirement »): nine giants, each one volume from its roots to its head,
whose great limbs meet half way and are bound with rope (the high road of Server/Hub.GIANTS, run from the
first steps to the gate), a trodden path, the clearing of the first fight, and undergrowth set in groups.

Final studs, the village's frame (x east, z south): Server/Hub's base studs x 1.95. What stops a body on
the giants stays Server/Hub.giants' (unseen under these meshes). Our own drawing.
"""
import math, random
import numpy as np
from mathutils import Vector, Matrix, noise
from plan01_kit import *
from plan01_places import place, PLACE, ring_stones
from plan01_ninja import foot, bar_solid
import plan01_data as D
import plan01_trees as TR

S = 1.95
GIANTS = [(x * S, z * S) for x, z in ((-18, 398), (18, 374), (-34, 352), (-36, 312), (-19, 288), (18, 268), (-19, 250), (36, 322), (44, 286))]
ROAD = ((1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (6, 9), (9, 8))
FOOT, LEDGE, NECK, TOP = 5.5 * S, 22 * S, 3.4 * S, 45 * S
PATH = (780.0, 421.0)                                    # its two ends (z), from the spawn's back to the gate
CLEARING, CLEAR_R, BANDIT, GATE = 330 * S, 24 * S, 318 * S, 236 * S


def path_x(z):
    """The path's middle: it wanders a little, straight again at the gate and in the clearing."""
    k = min(1, abs(z - CLEARING) / 60) * min(1, (z - PATH[1]) / 60) if z > PATH[1] else 0
    return 2.6 * math.sin(z * .034 + .6) * max(0, k)


# ---------------------------------------------------------------- the giants
def ways(i):
    """The limbs of the i-th giant: (direction, half the way to its neighbour, the neighbour's number)."""
    out = []
    for a, c in ROAD:
        if i in (a, c):
            j = c if a == i else a
            d = Vector((GIANTS[j - 1][0] - GIANTS[i - 1][0], 0, GIANTS[j - 1][1] - GIANTS[i - 1][1]))
            out.append((d.normalized(), d.length / 2, j))
    return out


def giant(b, i):
    r = random.Random(300 + i * 7)
    limbs = ways(i)
    reach = max([L for _, L, _ in limbs] + [30]) + 7
    f = TR.Field((-reach, -5, -reach), (reach, 104, reach), 1.05)
    bend = Vector((r.uniform(-1.6, 1.6), 0, r.uniform(-1.6, 1.6)))
    f.cone(Vector((0, -4, 0)), Vector((0, 15, 0)), FOOT * 1.22, FOOT * .98, 3.0, .8, .6, i)
    f.cone(Vector((0, 15, 0)), Vector((0, LEDGE - 4, 0)), FOOT * .98, FOOT * .97, 3.0, .8, .6, i)
    n = 9
    for k in range(n):                                   # the roots
        a = k / n * math.tau + r.uniform(-.16, .16)
        L = FOOT * r.uniform(1.9, 2.5)
        m = Vector((math.cos(a) * FOOT * 1.28, 4.2, math.sin(a) * FOOT * 1.28))
        f.cone(Vector((math.cos(a) * FOOT * .55, 17, math.sin(a) * FOOT * .55)), m, FOOT * .46, FOOT * .32, 4.4)
        f.cone(m, Vector((math.cos(a + .2) * L, -2.0, math.sin(a + .2) * L)), FOOT * .32, 1.0, 2.6)
    for d, L, j in limbs:                                # the great limbs, a road wide
        side_ = Vector((-d.z, 0, d.x))
        for s in (-1, 1):
            f.cone(Vector((0, LEDGE - 3.6, 0)) + d * 5 + side_ * s * 1.9, Vector((0, LEDGE - 2.3, 0)) + d * (L + 2.5) + side_ * s * 1.5, 4.4, 3.0, 2.6, .35, .2, i + j)
        f.cone(Vector((0, LEDGE - 21, 0)) + d * FOOT * .7, Vector((0, LEDGE - 5.5, 0)) + d * min(L * .62, FOOT + 15), 3.6, 2.4, 3.4)
    f.plane_cut(Vector((-reach, LEDGE - .4, -reach)), Vector((reach, LEDGE + 16, reach)), LEDGE, .7)
    f.cone(Vector((0, LEDGE - 6, 0)), Vector((0, LEDGE + 20, 0)) + bend, NECK * 1.06, NECK * .92, 1.6, .5, .4, i + 3)
    f.cone(Vector((0, LEDGE + 20, 0)) + bend, Vector((0, TOP - 2, 0)), NECK * .92, NECK * .80, 2.4, .5, .4, i + 3)
    clouds = []
    for k in range(3):                                   # limbs of its own, higher, only leaves on them
        a = r.uniform(0, math.tau)
        while any(d.dot(Vector((math.cos(a), 0, math.sin(a)))) > .8 for d, _, _ in limbs) and r.random() < .8:
            a = r.uniform(0, math.tau)
        d = Vector((math.cos(a), 0, math.sin(a)))
        y = LEDGE + 15 + 9 * k
        q = Vector((0, y + 9, 0)) + d * r.uniform(17, 24)
        f.cone(Vector((0, y, 0)) + bend * .5, q, 2.7, 1.0, 2.2)
        clouds.append((q + Vector((0, 2.4, 0)), (12.5, 6.6, 12.5), .35 + .1 * k))
    for k in range(6):                                   # the head, open like a fan over the lookout
        a = k / 6 * math.tau + .5 * i
        d = Vector((math.cos(a), 0, math.sin(a)))
        q = Vector((0, TOP - 3 + 4 * (k % 2), 0)) + d * (19 + 4 * (k % 2))
        f.cone(Vector((0, TOP - 12, 0)), q, 2.8, .9, 2.2)
        clouds.append((q + Vector((0, 3.4, 0)), (14.5, 8.0, 14.5), .5 + .12 * (k % 3)))
    clouds.append((Vector((0, TOP + 15, 0)), (16, 7.5, 16), .95))
    f.rough(.40, .20)
    b.pieces["Bark"] = TR.bark_piece("Bark", f, 5200, moss=.85, ground=2)
    b.pieces["Leaves"] = TR.leaves_piece("Leaves", clouds, .40, 3.5, TR.GREEN, seed=i + 40)
    # where two limbs meet: bound with rope, once for the pair
    for d, L, j in limbs:
        if j < i:
            continue
        c = Vector((0, LEDGE - 2.6, 0)) + d * L
        side_ = Vector((-d.z, 0, d.x))
        for q in range(-3, 4):
            ring = [c + d * (q * .95) + side_ * math.cos(t) * 5.6 + Vector((0, math.sin(t) * (2.95 if math.sin(t) > 0 else 3.4), 0)) for t in [u / 12 * math.tau for u in range(12)]]
            for p0, p1 in zip(ring, ring[1:] + ring[:1]):
                b.rod("Cloth", p0, p1, .52, shade(CLOTH["lin"], -.06 - .05 * (q % 2)), 5)
        for s in (-1, 1):                                # strips of paper hang from it
            for q in (-1.6, 1.6):
                M = Matrix.Translation(c + side_ * s * 5.7 + d * q + Vector((0, -2.6, 0))) @ Ry(math.degrees(math.atan2(side_.x, side_.z)))
                b.box("Cloth", M, (1.3, 3.0, .14), CLOTH["lin"] if s > 0 else CLOTH["vermillon"])
    # the one who ran up it before: his footprints, on the side the path comes from
    side_a = {1: 60, 2: 120, 3: 40, 4: -20, 5: 30, 6: 150, 7: 40, 8: 160, 9: 170}[i]
    a = math.radians(side_a)
    u = Vector((math.cos(a), 0, math.sin(a)))
    t = np.arange(FOOT * .4, FOOT * 2.6, .1)
    k, y = 0, 3.5
    while y < LEDGE - 3:
        d0 = f.sample(np.stack([u.x * t, np.full_like(t, y), u.z * t], 1))
        out = t[np.nonzero(d0 > .2)[0][-1]] if (d0 > .2).any() else FOOT
        foot(b, Matrix.Translation(u * (out + .22) + Vector((0, y, 0))) @ Ry(90 - side_a) @ T(1.1 if k % 2 else -1.1, 0, 0) @ Matrix.Scale(1.15, 4), CLOTH["lin"] if y < LEDGE - 8 else CLOTH["vermillon"], k % 2 == 1)
        y += 4.1
        k += 1


for _i in range(1, 10):
    PLACE["Wood%d" % _i] = ((lambda b, M, i=_i: giant(b, i)), GIANTS[_i - 1])


# ---------------------------------------------------------------- the path and the clearing
EARTH, EARTH2, MOSSY = rgb(150, 118, 82), rgb(116, 88, 62), rgb(84, 104, 56)


@place("ForestPath", (0, (PATH[0] + PATH[1]) / 2))
def forest_path(b, M):
    """The trodden way: worn in the middle, its edges eaten by moss, stones and roots across it."""
    r = random.Random(9)
    zc = (PATH[0] + PATH[1]) / 2
    pc = b.pc("Ground")
    rows = []
    n = 104
    for k in range(n + 1):
        z = PATH[0] + (PATH[1] - PATH[0]) * k / n
        w = 6.6 + 1.5 * noise.noise(Vector((z * .05, 1, 0)))
        cx = path_x(z)
        row = []
        for q, y, c in ((-1.34, .03, MOSSY), (-1.0, .10, EARTH2), (-.5, .06, EARTH), (0, .13, shade(EARTH, .10)), (.5, .06, EARTH), (1.0, .10, EARTH2), (1.34, .03, MOSSY)):
            j = 1.5 * noise.noise(Vector((z * .16, q * 3, 2))) if abs(q) > .9 else .5 * noise.noise(Vector((z * .1, q, 5)))
            v = Vector((cx + q * w + j, y, z - zc))
            row.append(pc.add(v, speck(c, v, .13, .25)))
        rows.append(row)
    for a, c in zip(rows, rows[1:]):
        for q in range(6):
            pc.face(a[q], a[q + 1], c[q + 1], c[q])
    for k in range(46):                                  # flat stones, more of them near the gate
        z = PATH[1] + (PATH[0] - PATH[1]) * r.random() ** 1.7
        x = path_x(z) + r.uniform(-5.6, 5.6)
        s = r.uniform(.7, 1.9)
        m = 7
        c = speck(shade(STONE, r.uniform(-.18, .10)), (x, z, 0), .1, 1)
        ring = [pc.add(Vector((x + math.cos(u / m * math.tau) * s * r.uniform(.8, 1.15), .20, z - zc + math.sin(u / m * math.tau) * s * r.uniform(.7, 1.0))), c) for u in range(m)]
        pc.face(*ring[::-1])
    for k in range(11):                                  # roots across it
        z = r.uniform(PATH[1] + 50, PATH[0] - 20)
        if abs(z - CLEARING) < CLEAR_R:
            continue
        s = 1 if k % 2 else -1
        x = path_x(z)
        pts = [Vector((x + s * 13, -.5, z - zc + r.uniform(-3, 3))), Vector((x + s * 7, .32, z - zc)), Vector((x + s * 1.5, .22, z - zc + r.uniform(-3, 3))), Vector((x - s * 4.5, -.4, z - zc + r.uniform(-4, 4)))]
        for q in range(3):
            b.rod("Timber", pts[q], pts[q + 1], .62 - .15 * q, TR.BARK_LIGHT, 6, .5 - .15 * q)
    for k in range(70):                                  # leaves fallen on it
        z = r.uniform(PATH[1] + 10, PATH[0])
        x = path_x(z) + r.uniform(-9, 9)
        a, s = r.uniform(0, math.tau), r.uniform(.35, .7)
        c = shade(TR.GREEN[r.randrange(1, 4)], r.uniform(-.1, .1)) if r.random() < .7 else TR.MAPLE[2]
        q = [pc.add(Vector((x + math.cos(a + u) * s * v, .24 + .05 * (k % 3), z - zc + math.sin(a + u) * s * v)), c) for u, v in ((0, 1.3), (1.4, .55), (math.pi, 1.0), (-1.4, .55))]
        pc.face(*q[::-1])


@place("ForestClearing", (0, CLEARING))
def forest_clearing(b, M):
    """Where the bandit waits: bare earth trodden round, a ragged edge of moss, a broken ring of stones."""
    pc = b.pc("Ground")
    n = 56
    rows = []
    for q, y, c in ((0, .15, shade(EARTH, .12)), (.35, .15, shade(EARTH, .08)), (.68, .14, EARTH), (.90, .13, EARTH2), (1.03, .07, MOSSY)):
        ring = []
        for k in range(n):
            a = k / n * math.tau
            R = CLEAR_R * q * (1 + (.075 * noise.noise(Vector((math.cos(a) * 2.4, math.sin(a) * 2.4, q * 2))) if q > .8 else 0))
            v = Vector((math.cos(a) * R, y, math.sin(a) * R))
            ring.append(pc.add(v, speck(c, v, .12, .16)))
        rows.append(ring)
    for a, c in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            pc.face(a[k], a[j], c[j], c[k]) if a is not rows[0] else pc.face(a[0], c[j], c[k])
    r = random.Random(31)
    for k in range(26):
        a = k / 26 * math.tau + r.uniform(-.05, .05)
        if abs(math.cos(a)) < .22 or r.random() < .18:   # open where the path goes through
            continue
        R = CLEAR_R * r.uniform(.955, 1.0)
        s = r.uniform(1.0, 2.2)
        b.blob(T(math.cos(a) * R, s * .22, math.sin(a) * R), (s * 1.25, s * r.uniform(.55, .9), s), speck(shade(STONE, r.uniform(-.25, .04)), (k, 0, 0), .1, 1), 7, 5, .32, k, "Stone")


# ---------------------------------------------------------------- the undergrowth
@place("Log1", None)
def log1(b, M):
    """A fallen trunk under its moss (along x): over it in a hop."""
    f = TR.Field((-13, -3, -5), (13, 6, 5), .55)
    f.cone(Vector((-11, 1.2, 0)), Vector((11, 1.5, .8)), 2.3, 1.7, 1.0, .35, .3, 2)
    f.cone(Vector((3, 2.2, .3)), Vector((6, 5.2, 2.2)), .9, .5, 1.0)
    f.rough(.22, .5)
    b.pieces["Bark"] = TR.bark_piece("Bark", f, 620, moss=1.0, ground=2)
    for k in range(5):                                   # mushrooms on it
        x = -8 + 3.6 * k
        m = T(x, 3.0, 1.1 if k % 2 else -1.0)
        b.lathe("Gear", m, [(.2, 0), (.24, .7), (.9, .75), (.62, 1.25), (0, 1.45)], lambda p, i: (AN_CREAM, AN_CREAM, CLOTH["corail"], CLOTH["vermillon"], CLOTH["vermillon"])[i], 8)
    b.solid(M, 0, 1.3, .4, 22, 3.6, 3.8)


AN_CREAM = rgb(236, 226, 200)


@place("Fern1", None)
def fern1(b, M):
    pc = b.pc("Green")
    r = random.Random(5)
    for k in range(9):
        a = k / 9 * math.tau + r.uniform(-.2, .2)
        L = r.uniform(3.0, 4.6)
        c = shade(TR.GREEN[1 + k % 2], r.uniform(-.05, .12))
        prev = None
        for q in range(6):
            t = q / 5
            p = Vector((math.cos(a) * L * t, 2.9 * math.sin(t * 2.3) + .1, math.sin(a) * L * t))
            w = (.12 + .95 * math.sin(min(1, t * 1.15 + .12) * math.pi)) * .75
            u = Vector((-math.sin(a), 0, math.cos(a))) * w
            e = (pc.add(p - u, shade(c, .10 * t - .10)), pc.add(p + Vector((0, .22, 0)), shade(c, .16 * t)), pc.add(p + u, shade(c, .10 * t - .10)))
            if prev:
                for i in (0, 1):
                    pc.face(prev[i], prev[i + 1], e[i + 1], e[i])
                    pc.face(prev[i + 1], prev[i], e[i], e[i + 1])
            prev = e


@place("TrailLamp", None)
def trail_lamp(b, M):
    """A crooked post by the path, a lantern on its arm, a strip of cloth: the way goes on."""
    b.rod("Timber", (0, -1, 0), (.5, 8.6, .2), .52, lambda p, k: speck(TR.BARK, p, .16, .4), 7, .36)
    b.rod("Timber", (.45, 7.9, .2), (3.0, 9.1, .2), .30, TR.BARK, 6, .2)
    b.rod("Cloth", (2.7, 8.9, .2), (2.7, 8.0, .2), .10, CLOTH["lin"], 4)
    lantern(b, T(2.7, 7.8, .2), 1.15, light=True)
    b.lathe("Cloth", T(.3, 5.4, .12), [(.44, -.4), (.66, 0), (.44, .4)], CLOTH["vermillon"], 8)
    b.box("Cloth", T(.95, 4.5, .15), (.16, 2.0, .7), CLOTH["vermillon"])
    for k in range(3):
        b.blob(T(math.cos(k * 2.1) * 1.0, .2, math.sin(k * 2.1) * 1.0), (.8, .5, .7), shade(STONE, -.15), 6, 4, .3, k, "Stone")
    b.solids.append(("B", .2, 4.2, 0, 1.1, 8.4, 1.1, 0))


def forest(put):
    """Where all of it stands: the giants on their road, the great trees in groups that leave the path in the
    light, small green where a foot does not go."""
    r = random.Random(77)
    for i, (x, z) in enumerate(GIANTS):
        put("Wood%d" % (i + 1), x, z, tag="forest")
    put("ForestPath", 0, (PATH[0] + PATH[1]) / 2, tag="forest")
    put("ForestClearing", 0, CLEARING, tag="forest")
    taken = [(x, z, FOOT * 2.0) for x, z in GIANTS]

    def free(x, z, m):
        if abs(x - path_x(z)) < 12 + m and z > PATH[1] - 5:
            return False
        if math.hypot(x, z - CLEARING) < CLEAR_R + 4 + m or math.hypot(x, z - GATE) < 40 + m:
            return False
        for i, j in ROAD:                                # not through a limb
            a, c = Vector((*GIANTS[i - 1], 0)), Vector((*GIANTS[j - 1], 0))
            p = Vector((x, z, 0))
            t = max(0, min(1, (p - a).dot(c - a) / (c - a).length_squared))
            if (a.lerp(c, t) - p).length < 7 + m:
                return False
        return all(math.hypot(x - q[0], z - q[1]) > q[2] + m for q in taken)
    # two trees the bandit can wait on, by the clearing's far edge, then the groups
    for x, z, m, s in ((31, 590, "TreeRound", 1.25), (-30, 700, "TreeTall", 1.2)):
        put(m, x, z, r.uniform(0, 360), scale=s, tag="forest")
        taken.append((x, z, 9))
    kinds = ("TreeTall", "TreeRound", "TreeTall", "TreePine")
    groups = 0
    for _ in range(4000):
        if groups >= 20:
            break
        gx, gz = r.uniform(-112, 112), r.uniform(452, 806)
        if not free(gx, gz, 13):
            continue
        kind = kinds[groups % 4]
        groups += 1
        for k in range(3 if groups % 3 else 2):          # a tall one, its younger ones round it
            a, q = r.uniform(0, math.tau), (0 if k == 0 else r.uniform(14, 19))
            x, z = gx + math.cos(a) * q, gz + math.sin(a) * q
            if k and not free(x, z, 5):
                continue
            put(kind, x, z, r.uniform(0, 360), scale=(r.uniform(1.25, 1.5) if k == 0 else r.uniform(.8, 1.0)), tag="forest")
            taken.append((x, z, 11 if k == 0 else 7))
    n = 0
    for _ in range(9000):                                # the depth of the wood
        if n >= 120:
            break
        x, z = r.choice((-1, 1)) * r.uniform(84, 205), r.uniform(440, 836)
        if free(x, z, 9):
            put("TreeFar", x, z, r.uniform(0, 360), scale=r.uniform(1.5, 2.3), tag="forest")
            taken.append((x, z, 9))
            n += 1
    for k in range(16):
        put("TreeFar", -150 + 20 * k + r.uniform(-6, 6), 826 + r.uniform(-8, 10), r.uniform(0, 360), scale=r.uniform(1.6, 2.4), tag="forest")
    small = []

    def low(m, x, z, s=1.0, yaw=None):
        put(m, x, z, r.uniform(0, 360) if yaw is None else yaw, scale=s, tag="forest")
        small.append((x, z))
    for x, z, yaw in ((-19, 712, 24), (22, 700, -35), (-24, 546, 62), (25, 548, -20), (20, 478, 40)):
        low("Log1", x, z, r.uniform(.85, 1.1), yaw)
    for z in (756, 706, 560, 512, 470):                  # the lamps, one side then the other
        s = -1 if int(z) % 4 else 1
        low("TrailLamp", path_x(z) + s * 10.5, z, 1.0, 0 if s < 0 else 180)
    for m, count, lo, hi, gap in (("Rocks1", 13, 13, 60, 16), ("Bush1", 26, 13, 70, 11), ("Fern1", 46, 10.5, 58, 6.5), ("Meadow1", 14, 12, 48, 10), ("Tufts", 40, 9.5, 60, 7)):
        k = 0
        for _ in range(4000):
            if k >= count:
                break
            z = r.uniform(448, 800)
            x = path_x(z) + r.choice((-1, 1)) * (lo + (hi - lo) * r.random() ** 1.6)
            if math.hypot(x, z - CLEARING) < CLEAR_R + 3 or math.hypot(x, z - GATE) < 26:
                continue
            if any(math.hypot(x - q[0], z - q[1]) < (q[2] if q[2] < 12 else FOOT * 1.5) + 1 for q in taken) or any(math.hypot(x - q[0], z - q[1]) < gap for q in small):
                continue
            low(m, x, z, r.uniform(.85, 1.35))
            k += 1
