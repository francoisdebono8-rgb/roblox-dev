"""Trees in one piece (21/12, François: « les raccords des arbres sont grotesques »).

The wood is one volume: trunk, roots, limbs are cones melted into each other (a distance
field, a smooth union), skinned once (marching cubes) and reduced in Blender: no joint, the
bark runs from the root to the twig. The leaves are clouds of small bent blades, each lit as
the cloud it belongs to (its normals are the cloud's), over a dark heart: volume, a ragged
edge, light on top.

Frame: Roblox's (x, y up, z). Village trees in final studs; the forest's giants in the base
studs of Server/Hub.GIANTS (the village's old frame, scaled 1.95 by the builder).
"""
import math, random
import numpy as np
from mathutils import Vector, noise
from nd_mesh import Piece, rgb, lerp, smooth

BARK, BARK_DARK, BARK_LIGHT = rgb(104, 76, 54), rgb(58, 42, 34), rgb(150, 116, 80)
MOSS = rgb(96, 124, 58)
GREEN = (rgb(38, 72, 44), rgb(66, 108, 52), rgb(112, 150, 66), rgb(164, 186, 84))
PINK = (rgb(150, 84, 112), rgb(222, 138, 162), rgb(246, 188, 202), rgb(255, 226, 230))
MAPLE = (rgb(110, 38, 30), rgb(186, 66, 38), rgb(226, 112, 48), rgb(248, 170, 76))


class Field:
    """A distance field over a box, cones melted into it one after the other."""

    def __init__(self, lo, hi, h):
        self.lo, self.h = np.array(lo, float), h
        n = np.ceil((np.array(hi, float) - self.lo) / h).astype(int) + 1
        self.n = n
        self.ax = [self.lo[k] + np.arange(n[k]) * h for k in range(3)]
        self.d = np.full(n, 50.0, np.float32)

    def _part(self, lo, hi):
        i0 = [max(0, int((lo[k] - self.lo[k]) / self.h)) for k in range(3)]
        i1 = [min(int(self.n[k]), int((hi[k] - self.lo[k]) / self.h) + 2) for k in range(3)]
        if any(a >= b for a, b in zip(i0, i1)):
            return None, None
        s = tuple(slice(a, b) for a, b in zip(i0, i1))
        X, Y, Z = np.meshgrid(self.ax[0][s[0]], self.ax[1][s[1]], self.ax[2][s[2]], indexing="ij", sparse=True)
        return s, (X, Y, Z)

    def cone(self, a, b, ra, rb, k=.8, flute=0, turns=0, seed=0):
        """A round cone from a to b, melted (k: how wide the melt). flute: ridges along it."""
        a, b = np.array(a, float), np.array(b, float)
        m = max(ra, rb) + k * 1.6 + flute + .4
        s, G = self._part(np.minimum(a, b) - m, np.maximum(a, b) + m)
        if s is None:
            return
        X, Y, Z = G
        d = b - a
        L2 = max(1e-6, d @ d)
        t = np.clip(((X - a[0]) * d[0] + (Y - a[1]) * d[1] + (Z - a[2]) * d[2]) / L2, 0, 1)
        px, py, pz = X - (a[0] + d[0] * t), Y - (a[1] + d[1] * t), Z - (a[2] + d[2] * t)
        r = ra + (rb - ra) * t
        q = np.sqrt(px * px + py * py + pz * pz)
        if flute:
            th = np.arctan2(pz, px) + turns * t
            r = r + flute * (.55 * np.sin(th * 7 + seed) + .45 * np.sin(th * 11 - 1.3 * seed + t * 2.0)) * np.clip(ra / 3, .3, 1)
        e = (q - r).astype(np.float32)
        o = self.d[s]
        h = np.clip(k - np.abs(o - e), 0, None) / k
        self.d[s] = np.minimum(o, e) - h * h * k * .25

    def plane_cut(self, lo, hi, y, k=.5):
        """Flattens what stands over height y inside the box lo..hi (a limb walked on)."""
        s, G = self._part(lo, hi)
        if s is None:
            return
        e = (G[1] - y).astype(np.float32)
        o = self.d[s]
        h = np.clip(k - np.abs(o - e), 0, None) / k
        self.d[s] = np.maximum(o, e) + h * h * k * .25

    def rough(self, amount, f=.5):
        """The bark's own relief: long ridges, a few knots."""
        s, (X, Y, Z) = self._part(self.lo, self.lo + self.n * self.h)
        near = np.abs(self.d) < 1.6
        w = (np.sin(X * f * 2.1 + np.sin(Y * .23) * 1.7) * np.sin(Z * f * 2.3 + np.cos(Y * .19) * 1.9) + .6 * np.sin(X * f * 4.7 + Z * f * 1.9 + np.sin(Y * .31)) * np.cos(Z * f * 4.1 - Y * .1))
        self.d = np.where(near, self.d + amount * w * .5, self.d).astype(np.float32)

    def sample(self, P):
        from scipy.ndimage import map_coordinates
        q = ((np.asarray(P) - self.lo) / self.h).T
        return map_coordinates(self.d, q, order=1, mode="nearest")

    def mesh(self, tris):
        """The skin: vertices, triangles, the hollows' shade per vertex."""
        from skimage import measure
        import bpy
        d = np.pad(self.d, 1, constant_values=5.0)
        v, f, _, _ = measure.marching_cubes(d, 0.0)
        v = (v - 1) * self.h + self.lo
        me = bpy.data.meshes.new("wood")
        me.from_pydata(v.tolist(), [], f.tolist())
        ob = bpy.data.objects.new("wood", me)
        bpy.context.scene.collection.objects.link(ob)
        sm = ob.modifiers.new("s", "SMOOTH")
        sm.factor, sm.iterations = .5, 2
        dec = ob.modifiers.new("d", "DECIMATE")
        dec.ratio = min(1, tris / max(1, len(f)))
        dec.use_collapse_triangulate = True
        dg = bpy.context.evaluated_depsgraph_get()
        ev = ob.evaluated_get(dg)
        m2 = ev.to_mesh()
        V = np.empty(len(m2.vertices) * 3)
        m2.vertices.foreach_get("co", V)
        V = V.reshape(-1, 3)
        F = np.array([tuple(p.vertices) for p in m2.polygons if len(p.vertices) == 3])
        ev.to_mesh_clear()
        bpy.data.objects.remove(ob)
        bpy.data.meshes.remove(me)
        # facing out: the field grows outward
        a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]
        N = np.cross(b - a, c - a)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
        mid = (a + b + c) / 3
        if (self.sample(mid + N * .3) - self.sample(mid - N * .3)).mean() < 0:
            F = F[:, ::-1]
            N = -N
        vn = np.zeros_like(V)
        for k in range(3):
            np.add.at(vn, F[:, k], N)
        vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
        occ = np.zeros(len(V))
        for k, t in enumerate((.5, 1.1, 2.0, 3.4)):
            occ += np.clip(t - self.sample(V + vn * t), 0, None) / t * (.42, .28, .2, .14)[k]
        return V, F, vn, np.clip(1 - occ, 0, 1)


def bark_piece(name, field, tris, moss=.6, ground=0.0, tint=None, extra=None):
    V, F, N, ao = field.mesh(tris)
    pc = Piece(name, "Wood", flat=False)
    base = tint or BARK
    for p, n, a in zip(V, N, ao):
        s = noise.noise(Vector((p[0] * 1.7, p[1] * .22, p[2] * 1.7)))
        s2 = noise.noise(Vector((p[0] * .3 + 5, p[1] * .12, p[2] * .3)))
        c = lerp(base, BARK_LIGHT, max(0, min(1, .32 + s * .7)))
        c = lerp(c, BARK_DARK, max(0, min(1, .15 - s2 * .5 + (1 - a) * .95)))
        m = smooth((n[1] - .25) / .5) * moss + smooth((ground + 5 - p[1]) / 7) * moss * .55 * max(0, .5 + s2)
        c = lerp(c, lerp(MOSS, GREEN[1], .4 + .5 * s), min(.9, max(0, m)))
        if extra:
            c = extra(p, n, a, c)
        pc.add(Vector(p), c)
    pc.f = [tuple(int(i) for i in f) for f in F]
    pc.done = True
    return pc


def leaves_piece(name, clouds, density=1.0, size=1.5, palette=GREEN, seed=1, heart=True, droop=.35):
    """clouds: [(centre, (rx, ry, rz), tone 0..1)]. One mesh; every vertex has its cloud's normal."""
    r = random.Random(seed)
    pc = Piece(name, "Grass", flat=False)
    pc.nrm = []
    C = [(Vector(c), Vector(q), t) for c, q, t in clouds]
    top = max(c.y + q.y for c, q, _ in C)
    low = min(c.y - q.y for c, q, _ in C)

    def put(p, n, c):
        pc.nrm.append(tuple(n))
        return pc.add(p, c)

    def shade_of(p, n, tone, j):
        up = .5 + .5 * n.y
        hy = (p.y - low) / max(.1, top - low)
        t = .06 + .50 * up + .28 * hy + .22 * (tone - .5) + j
        t = max(0, min(.999, t)) * 3
        i = int(t)
        return lerp(palette[i], palette[min(3, i + 1)], t - i)
    if heart:
        for ci, (c, q, tone) in enumerate(C):
            rows = []
            for i in range(5):
                ph = math.pi * i / 4
                row = []
                for s in range(8):
                    th = (s + .5 * (i % 2)) / 8 * math.tau
                    n = Vector((math.sin(ph) * math.cos(th), math.cos(ph), math.sin(ph) * math.sin(th)))
                    k = .82 + .1 * noise.noise(n * 2 + Vector((ci, 0, 0)))
                    row.append(put(c + Vector((n.x * q.x * k, n.y * q.y * k, n.z * q.z * k)), n, lerp(palette[0], palette[1], .1 + .5 * max(0, n.y))))
                rows.append(row)
            for i in range(4):
                for s in range(8):
                    j = (s + 1) % 8
                    pc.face(rows[i + 1][j], rows[i + 1][s], rows[i][s], rows[i][j])
    for ci, (c, q, tone) in enumerate(C):
        a, b_, cc = q.x, q.y, q.z
        area = 4 * math.pi * (((a * b_) ** 1.6 + (a * cc) ** 1.6 + (b_ * cc) ** 1.6) / 3) ** (1 / 1.6)
        n_leaf = int(area / (size * size) * 1.15 * density)
        ga = math.pi * (3 - math.sqrt(5))
        for k in range(n_leaf):
            y = 1 - 2 * (k + .5) / n_leaf
            rr = math.sqrt(max(0, 1 - y * y))
            th = k * ga + ci
            u = Vector((math.cos(th) * rr, y, math.sin(th) * rr))
            u = (u + Vector((r.gauss(0, .1), r.gauss(0, .1), r.gauss(0, .1)))).normalized()
            p = c + Vector((u.x * a, u.y * b_, u.z * cc)) * r.uniform(.9, 1.08)
            if u.y < -.55 and r.random() < .5:
                continue
            hid = False
            for cj, (c2, q2, _) in enumerate(C):
                if cj != ci:
                    v = p - c2
                    if (v.x / q2.x) ** 2 + (v.y / q2.y) ** 2 + (v.z / q2.z) ** 2 < .74:
                        hid = True
                        break
            if hid:
                continue
            n = Vector((u.x / a, u.y / b_, u.z / cc)).normalized()
            face = (n + Vector((r.gauss(0, .3), r.gauss(0, .3) + .12, r.gauss(0, .3)))).normalized()
            d = (Vector((u.x, u.y * .4 - droop, u.z)) + Vector((r.gauss(0, .45), r.gauss(0, .3), r.gauss(0, .45))))
            d = (d - face * d.dot(face))
            if d.length < 1e-3:
                continue
            d.normalize()
            w = face.cross(d)
            s = size * r.uniform(.75, 1.35)
            jit = r.gauss(0, .055)
            tip = p + d * s * 1.05 - face * s * .12
            root = p - d * s * .75 - face * s * .1
            c0, c1 = shade_of(p, n, tone, jit - .07), shade_of(p, n, tone, jit + .07)
            i = [put(root, n, c0), put(p - w * s * .52 + face * s * .06, n, c0), put(tip, n, c1), put(p + w * s * .52 + face * s * .06, n, c0)]
            # facing out, as `face`
            if (pc.v[i[1]] - pc.v[i[0]]).cross(pc.v[i[2]] - pc.v[i[0]]).dot(face) > 0:
                pc.face(i[0], i[1], i[2])
                pc.face(i[0], i[2], i[3])
            else:
                pc.face(i[0], i[2], i[1])
                pc.face(i[0], i[3], i[2])
    return pc


def _limbs(r, base, up, length, radius, depth, spread, out, lift=.25):
    """A limb and its forks: fills `out` with cones, returns the tips."""
    pts = [base]
    d = up.normalized()
    p = base
    n = 3
    for k in range(n):
        d = (d + Vector((r.gauss(0, .16), lift * .35 + r.gauss(0, .08), r.gauss(0, .16)))).normalized()
        p = p + d * length / n
        pts.append(p)
    for k in range(n):
        r0, r1 = radius * (1 - .5 * k / n), radius * (1 - .5 * (k + 1) / n)
        out.append((pts[k], pts[k + 1], r0, r1))
    if depth == 0:
        return [(pts[-1], length)]
    tips = []
    kids = 2 if depth > 1 else r.choice((2, 3))
    for k in range(kids):
        a = r.uniform(0, math.tau) if kids > 2 else (0 if k else math.pi) + r.uniform(-.5, .5)
        s = d.cross(Vector((0, 1, 0)))
        s = s.normalized() if s.length > .05 else Vector((1, 0, 0))
        q = s.cross(d)
        nd = (d + (s * math.cos(a) + q * math.sin(a) * .6) * spread + Vector((0, lift, 0))).normalized()
        tips += _limbs(r, pts[-1], nd, length * r.uniform(.62, .8), radius * .52, depth - 1, spread, out, lift)
    return tips


def grow(b, M, v):
    """A village tree. v 1: a wide camphor, 40 high; 2: a tall zelkova, 48 high, opening like a fan."""
    r = random.Random(40 + v)
    H = {1: 19, 2: 24}[v]
    R = {1: 2.3, 2: 1.9}[v]
    f = Field((-24, -2.5, -24), (24, 48, 24), .45)
    bend = Vector((.8, 0, -.5)) if v == 1 else Vector((-.4, 0, .3))
    pts = [Vector((0, -1.5, 0)), Vector((0, H * .35, 0)) + bend, Vector((0, H * .7, 0)) + bend * .4, Vector((0, H, 0))]
    for k in range(3):
        f.cone(pts[k], pts[k + 1], R * (1.25 - .28 * k), R * (1.25 - .28 * (k + 1)), 1.2, .32, .6, v)
    for k in range(7):
        a = k / 7 * math.tau + r.uniform(-.2, .2)
        L = R * r.uniform(2.6, 3.6)
        m = Vector((math.cos(a) * R * 1.3, 1.1, math.sin(a) * R * 1.3))
        f.cone(Vector((math.cos(a) * R * .5, 3.4, math.sin(a) * R * .5)), m, R * .62, R * .48, 1.6)
        f.cone(m, Vector((math.cos(a + .25) * L, -.7, math.sin(a + .25) * L)), R * .48, .22, 1.0)
    cones, tips = [], []
    n = 5 if v == 1 else 6
    for k in range(n):
        a = k / n * math.tau + r.uniform(-.25, .25)
        h = (.5 + .1 * (k % 3)) * H if v == 1 else (.72 + .1 * (k % 3)) * H
        base = Vector((0, h, 0)) + bend * .3
        up = Vector((math.cos(a), .55 if v == 1 else 1.35, math.sin(a)))
        tips += _limbs(r, base, up, {1: 9.5, 2: 9.5}[v], R * .5, 1, .75, cones, .22 if v == 1 else .3)
    for a, c, ra, rc in cones:
        f.cone(a, c, ra, max(.24, rc), .9)
    f.rough(.12, .6)
    clouds = []
    for t, L in tips:
        q = {1: r.uniform(5.6, 7.2), 2: r.uniform(5.0, 6.4)}[v]
        clouds.append((t + Vector((0, 1.4, 0)), (q, q * (.55 if v == 1 else .66), q), r.random()))
    topy = max(t.y for t, _ in tips)
    for k in range(3):
        a = k * 2.1
        clouds.append((Vector((math.cos(a) * 3.4, topy + 2.4, math.sin(a) * 3.4)), (6.4, 4.0, 6.4), .75))
    b.pieces["Bark"] = bark_piece("Bark", f, 1500, moss=.55)
    b.pieces["Leaves"] = leaves_piece("Leaves", clouds, .64, 1.8, GREEN, seed=v)
    b.solid(M, 0, H * .45, 0, R * 1.9, H * .9, R * 1.9)
    for c, q, _ in clouds[-1:]:
        b.solid(M, 0, topy + 2.2, 0, 13, 3.0, 13)        # the crown's top: a leap lands there


def pack(pc, M=None):
    return pc
