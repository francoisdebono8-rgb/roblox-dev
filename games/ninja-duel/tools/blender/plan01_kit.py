"""The architecture kit of the village drawn by François's plan (Konoha_Plan.pdf, 21/12:
« Konoha + plan de jeu 01 »). Everything here is our own drawing: battered stone feet,
dark timber, warm plaster, roofs whose ridge ends curl like the wave of the village's
emblem (La Porte), amber lanterns, copper gutters.

Units: FINAL studs (the plan's), x right (east), y up, z south, as Roblox. A facade is
drawn in its own frame F: x along the wall from its left end (seen from outside), y up,
z out of the wall. `Build` gathers the pieces (one mesh per material) and the solids (what
stops a body, for Server/Hub), so what is seen is what is stood on.
"""
import math, random
from mathutils import Vector, Matrix, noise
from nd_mesh import Piece, rgb, lerp, smooth


def T(x, y=0, z=0):
    return Matrix.Translation((x, y, z))


def Rx(a):
    return Matrix.Rotation(math.radians(a), 4, "X")


def Ry(a):
    return Matrix.Rotation(math.radians(a), 4, "Y")


def Rz(a):
    return Matrix.Rotation(math.radians(a), 4, "Z")


# ---------------------------------------------------------------- colours
ROOF = {  # the plan's four roofs
    "bleu": rgb(58, 88, 112), "rouge": rgb(158, 66, 44), "brun": rgb(112, 86, 66), "vert": rgb(62, 104, 90),
    "nuit": rgb(48, 56, 68), "cuivre": rgb(86, 142, 122), "paille": rgb(176, 142, 84)}
PLASTER = {
    "creme": rgb(224, 204, 168), "ocre": rgb(204, 156, 96), "sauge": rgb(172, 182, 146), "brique": rgb(190, 122, 92),
    "ardoise": rgb(140, 154, 162), "rose": rgb(214, 168, 142), "blanc": rgb(226, 218, 200), "safran": rgb(214, 162, 72)}
WOOD = rgb(104, 70, 45)
DARK = rgb(62, 42, 32)
HONEY = rgb(158, 112, 68)
VERMILION = rgb(178, 58, 38)
TEAL = rgb(40, 96, 94)
STONE = rgb(142, 136, 124)
STONE_DARK = rgb(98, 95, 90)
COPPER = rgb(94, 148, 126)
BRASS = rgb(206, 158, 72)
PAPER = rgb(250, 220, 158)
AMBER = rgb(255, 186, 92)
INK = rgb(34, 32, 38)
GLASS = rgb(52, 62, 72)
CLOTH = {"indigo": rgb(52, 66, 120), "moutarde": rgb(212, 158, 58), "corail": rgb(206, 88, 66), "lin": rgb(232, 220, 194),
         "mousse": rgb(98, 126, 78), "prune": rgb(112, 62, 96), "vermillon": rgb(186, 54, 38), "ciel": rgb(118, 160, 178)}
LEAF = (rgb(52, 92, 48), rgb(78, 122, 58), rgb(116, 154, 76))
FLOWERS = (rgb(226, 98, 96), rgb(240, 190, 88), rgb(222, 150, 190), rgb(240, 232, 214), rgb(140, 120, 200))


def shade(c, k):
    """k < 0 darker, k > 0 lighter."""
    return lerp(c, (0.05, 0.04, 0.06), -k) if k < 0 else lerp(c, (1, .97, .9), k)


def speck(c, p, amount=.05, f=.31):
    n = noise.noise(Vector((p[0] * f + 7.1, p[1] * f + 3.3, p[2] * f + 1.7)))
    return tuple(max(0, min(1, x * (1 + n * amount * 2))) for x in c)


SOLID_MIN = .35


class Build:
    """Pieces by material, and the solids. `at`: the transform every call is under."""
    MATS = {"Plaster": "Concrete", "Timber": "Wood", "Tiles": "Slate", "Stone": "Slate", "Cloth": "Fabric",
            "Panes": "SmoothPlastic", "Light": "Neon", "Metal": "Metal", "Green": "Grass", "Gear": "SmoothPlastic",
            "Ground": "Concrete"}
    SMOOTH = {"Light", "Green"}

    def __init__(self, name, seed=1):
        self.name = name
        self.pieces = {}
        self.solids = []
        self.lights = []     # (x, y, z, range) lanterns worth a real light
        self.rng = random.Random(seed)

    def pc(self, name):
        if name not in self.pieces:
            self.pieces[name] = Piece(name, self.MATS[name], flat=name not in self.SMOOTH)
        return self.pieces[name]

    # -------------------------------------------------------- solids
    def solid(self, M, cx, cy, cz, sx, sy, sz, kind="B", yaw=0):
        """A box (or a wedge W rising toward its +z after `yaw`) in frame M (turned by
        quarter turns only)."""
        c = M @ Vector((cx, cy, cz))
        x = (M.to_3x3() @ Vector((1, 0, 0)))
        turn = math.degrees(math.atan2(-x.z, x.x))
        if kind == "B":
            quarter = int(round(turn / 90)) % 2 == 1
            if quarter:
                sx, sz = sz, sx
            self.solids.append(("B", c.x, c.y, c.z, sx, sy, sz, 0))
        else:
            self.solids.append((kind, c.x, c.y, c.z, sx, sy, sz, (turn + yaw) % 360))

    # -------------------------------------------------------- shapes
    def box(self, piece, M, size, col, skip="", solid=False):
        """A box centred on M. col: a colour or f(point, corner(-1/1 x y z))."""
        pc = self.pc(piece)
        sx, sy, sz = size[0] / 2, size[1] / 2, size[2] / 2
        i = []
        for y in (-1, 1):
            for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                p = M @ Vector((x * sx, y * sy, z * sz))
                i.append(pc.add(p, col(p, (x, y, z)) if callable(col) else col))
        faces = {"-z": (1, 0, 4, 5), "+x": (2, 1, 5, 6), "+z": (3, 2, 6, 7), "-x": (0, 3, 7, 4), "+y": (7, 6, 5, 4), "-y": (0, 1, 2, 3)}
        for k, f in faces.items():
            if k not in skip:
                pc.face(*[i[j] for j in f])
        if solid:
            self.solid(M, 0, 0, 0, *size)

    def beam(self, M, size, col, edge=.14, piece="Timber"):
        """A post or a beam with its edges cut, a little lighter there (its long side: the
        largest of `size`)."""
        pc = self.pc(piece)
        ax = max(range(3), key=lambda k: size[k])
        u, v = [k for k in range(3) if k != ax]
        L = size[ax] / 2
        a, b = size[u] / 2, size[v] / 2
        e = min(edge, a * .5, b * .5)
        sec = [(-a + e, -b), (a - e, -b), (a, -b + e), (a, b - e), (a - e, b), (-a + e, b), (-a, b - e), (-a, -b + e)]
        rings = []
        for s in (-L, L):
            r = []
            for p, q in sec:
                w = [0, 0, 0]
                w[ax], w[u], w[v] = s, p, q
                pp = M @ Vector(w)
                r.append(pc.add(pp, speck(col(pp) if callable(col) else col, pp, .07, .5)))
            rings.append(r)
        for k in range(8):
            j = (k + 1) % 8
            pc.face(rings[0][k], rings[0][j], rings[1][j], rings[1][k])
        pc.face(*rings[0][::-1])
        pc.face(*rings[1])

    def panel(self, piece, F, x0, x1, y0, y1, z, col, nx=1, ys=None):
        """An upright sheet facing out of the wall; `ys`: its rows (heights)."""
        pc = self.pc(piece)
        ys = ys or [y0, y1]
        idx = []
        for y in ys:
            idx.append([])
            for k in range(nx + 1):
                p = F @ Vector((x0 + (x1 - x0) * k / nx, y, z))
                idx[-1].append(pc.add(p, col(p, y) if callable(col) else col))
        for j in range(len(ys) - 1):
            for k in range(nx):
                pc.face(idx[j][k], idx[j][k + 1], idx[j + 1][k + 1], idx[j + 1][k])

    def cyl(self, piece, M, r, h, col, sides=10, r2=None, cap=True, foot=False):
        """A cylinder along y, its foot at M."""
        pc = self.pc(piece)
        r2 = r if r2 is None else r2
        rings = []
        for y, rr in ((0, r), (h, r2)):
            ring = []
            for k in range(sides):
                a = k / sides * math.tau
                p = M @ Vector((math.cos(a) * rr, y, math.sin(a) * rr))
                ring.append(pc.add(p, col(p, y) if callable(col) else col))
            rings.append(ring)
        for k in range(sides):
            j = (k + 1) % sides
            pc.face(rings[0][j], rings[0][k], rings[1][k], rings[1][j])
        if cap:
            pc.face(*rings[1][::-1])
        if foot:
            pc.face(*rings[0])

    def lathe(self, piece, M, prof, col, sides=12):
        """A turned shape: prof = [(radius, y)...]."""
        pc = self.pc(piece)
        rings = []
        for n, (r, y) in enumerate(prof):
            ring = []
            for k in range(sides):
                a = k / sides * math.tau
                p = M @ Vector((math.cos(a) * r, y, math.sin(a) * r))
                ring.append(pc.add(p, col(p, n) if callable(col) else col))
            rings.append(ring)
        for n in range(len(rings) - 1):
            for k in range(sides):
                j = (k + 1) % sides
                pc.face(rings[n][j], rings[n][k], rings[n + 1][k], rings[n + 1][j])
        pc.face(*rings[-1][::-1])
        pc.face(*rings[0])

    def rod(self, piece, a, b, r, col, sides=6, r2=None):
        a, b = Vector(a), Vector(b)
        d = b - a
        if d.length < 1e-4:
            return
        q = Vector((0, 1, 0)).rotation_difference(d.normalized()).to_matrix().to_4x4()
        self.cyl(piece, Matrix.Translation(a) @ q, r, d.length, col, sides=sides, r2=r2, foot=True)

    def blob(self, M, radii, col, seg=8, rings=5, bump=.18, k=0, piece="Green"):
        """A clump of leaves."""
        pc = self.pc(piece)
        rs = []
        for i in range(rings + 1):
            phi = math.pi * i / rings
            ring = []
            for s in range(seg):
                th = (s + (i % 2) * .5) / seg * math.tau
                d = Vector((math.sin(phi) * math.cos(th), math.cos(phi), math.sin(phi) * math.sin(th)))
                b = 1 + bump * noise.noise(d * 2.3 + Vector((k * 1.7, k, 1)))
                p = M @ Vector((d.x * radii[0] * b, d.y * radii[1] * b, d.z * radii[2] * b))
                c = lerp(shade(col, -.45), shade(col, .16), smooth((d.y + .75) / 1.6))
                ring.append(pc.add(p, speck(c, p, .12, .6)))
            rs.append(ring)
        for i in range(rings):
            for s in range(seg):
                j = (s + 1) % seg
                pc.face(rs[i + 1][j], rs[i + 1][s], rs[i][s], rs[i][j])

    def out(self):
        for p in self.pieces.values():
            if getattr(p, "nrm", None) or getattr(p, "done", False):
                continue
            part_twins(p)
            orient(p)
            p.done = True
        return [p for p in self.pieces.values() if p.f]


def part_twins(pc):
    """Two faces back to back in one place (cloth, boards): a hair between them, or each shadows the other."""
    seen = {}
    for n, f in enumerate(pc.f):
        k = tuple(sorted((round(pc.v[i].x, 2), round(pc.v[i].y, 2), round(pc.v[i].z, 2)) for i in f))
        if k in seen:
            if len(f) == 4:                              # both cut along the same diagonal, or a wavy cloth crosses itself
                p0 = pc.v[pc.f[seen[k]][0]]
                if min((pc.v[f[0]] - p0).length, (pc.v[f[2]] - p0).length) > .02:
                    pc.f[n] = f = tuple(f[1:]) + (f[0],)
            for m in (seen[k], n):
                g = pc.f[m]
                a, b_, c = (pc.v[g[q]] for q in range(3))
                nr = (b_ - a).cross(c - a)
                if nr.length < 1e-9:
                    continue
                nr = nr.normalized() * .04
                pc.f[m] = tuple(pc.add(pc.v[i] + nr, pc.c[i]) for i in g)
        else:
            seen[k] = n
    used = sorted({i for f in pc.f for i in f})
    new = {i: k for k, i in enumerate(used)}
    pc.v = [pc.v[i] for i in used]
    pc.c = [pc.c[i] for i in used]
    pc.f = [tuple(new[i] for i in f) for f in pc.f]


def orient(pc):
    """Every closed shape turned outward (its volume's sign). The open ones (panels, cloths, slopes)
    are drawn the right way round already: nd_mesh.outward would guess, and turn some inside out."""
    parent = list(range(len(pc.v)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i
    for f in pc.f:
        r = find(f[0])
        for i in f[1:]:
            q = find(i)
            if q != r:
                parent[q] = r
    groups = {}
    for n, f in enumerate(pc.f):
        groups.setdefault(find(f[0]), []).append(n)
    for faces in groups.values():
        edges = {}
        for n in faces:
            f = pc.f[n]
            for a, b in zip(f, f[1:] + f[:1]):
                k = (a, b) if a < b else (b, a)
                edges[k] = edges.get(k, 0) + 1
        if any(c != 2 for c in edges.values()):
            continue
        o = pc.v[pc.f[faces[0]][0]]
        vol = 0
        for n in faces:
            f = pc.f[n]
            for k in range(1, len(f) - 1):
                vol += (pc.v[f[0]] - o).dot((pc.v[f[k]] - o).cross(pc.v[f[k + 1]] - o))
        if vol < 0:
            for n in faces:
                pc.f[n] = pc.f[n][::-1]


# ---------------------------------------------------------------- walls
def side(M, w, d, s):
    """The facade frame of side N E S W of a w (x) by d (z) block standing on M, and its length."""
    if s == "S":
        return M @ T(-w / 2, 0, d / 2), w
    if s == "N":
        return M @ T(w / 2, 0, -d / 2) @ Ry(180), w
    if s == "E":
        return M @ T(w / 2, 0, d / 2) @ Ry(90), d
    return M @ T(-w / 2, 0, -d / 2) @ Ry(-90), d


def wall_paint(base, y0, y1, foot=True):
    """Plaster: dirtier at its foot, a shadow under the eaves, never quite even."""
    def f(p, y):
        c = speck(base, p, .045, .13)
        if foot:
            c = lerp(c, shade(c, -.42), 1 - smooth((y - y0) / 2.6))
        return lerp(c, shade(c, -.34), smooth((y - (y1 - 2.4)) / 2.4))
    return f


def wall(b, F, x0, x1, y0, y1, z, base, foot=True):
    n = max(1, int((x1 - x0) / 7))
    h = y1 - y0
    ys = [y0, y0 + min(2.4, h * .3), y1 - min(2.4, h * .3), y1]
    b.panel("Plaster", F, x0, x1, y0, y1, z, wall_paint(base, y0, y1, foot), nx=n, ys=ys)


def boards(b, F, x0, x1, y0, y1, z, col=None, step=1.5):
    """Lapped boards, dark, over the foot of a wall."""
    col = col or DARK
    n = max(1, int(round((y1 - y0) / step)))
    h = (y1 - y0) / n
    for k in range(n):
        y = y0 + h * k
        c = speck(shade(col, .05 * ((k * 7) % 3)), (x0, y, z), .12, .9)
        pc = b.pc("Timber")
        i = [pc.add(F @ Vector(v), shade(c, s)) for v, s in (((x0, y, z + .26), -.05), ((x1, y, z + .26), -.05), ((x1, y + h, z + .06), -.25), ((x0, y + h, z + .06), -.25))]
        pc.face(*i)
        j = [pc.add(F @ Vector(v), shade(c, -.5)) for v in ((x0, y, z + .02), (x1, y, z + .02))]
        pc.face(j[0], j[1], i[1], i[0])


def posts(b, F, xs, y0, y1, z=0, w=.9, col=None, plain=False):
    for x in xs:
        if plain:
            c = speck(col or WOOD, (x * 1.3, y0, w), .1, .7)
            b.box("Timber", F @ T(x, (y0 + y1) / 2, z + .12), (w, y1 - y0, .7), lambda p, k, c=c: shade(c, .02 if k[1] > 0 else -.12), skip="-z-y+y")
        else:
            b.beam(F @ T(x, (y0 + y1) / 2, z + .12), (w, y1 - y0, .7), col or WOOD)


def rail(b, F, x0, x1, y, z=0, h=.8, col=None, d=.6, plain=False):
    if plain:
        b.box("Timber", F @ T((x0 + x1) / 2, y, z + .1), (x1 - x0, h, d), speck(col or WOOD, (x0, y, z), .08, .6), skip="-z-x+x")
    else:
        b.beam(F @ T((x0 + x1) / 2, y, z + .1), (x1 - x0, h, d), col or WOOD)


def bar(b, F, cx, cy, w, h, z, col):
    """A thin bar drawn flat: a window's lattice."""
    pc = b.pc("Timber")
    i = [pc.add(F @ Vector((cx + x * w / 2, cy + y * h / 2, z)), col) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    pc.face(*i)


# ---------------------------------------------------------------- openings
def door(b, F, x, y=0, z=0, col=None, w=6, h=8, light=True):
    """The plan's door: 6 by 8, two sliding leaves, its frame, a stone step, a lantern."""
    col = col or HONEY
    b.panel("Panes", F, x - w / 2, x + w / 2, y, y + h, z + .08, INK)
    for s in (-1, 1):
        cx = x + s * w / 4
        zz = z + (.3 if s < 0 else .46)
        # the leaf: a solid foot, paper squares over it
        b.box("Timber", F @ T(cx, y + 1.25, zz), (w / 2 - .1, 2.5, .22), speck(col, (cx, y, z), .1), skip="-z")
        b.panel("Light" if light else "Panes", F, cx - w / 4 + .2, cx + w / 4 - .2, y + 2.6, y + h - .3, zz - .04, PAPER if light else rgb(222, 206, 172))
        for k in range(3):
            bar(b, F, cx - w / 4 + .3 + k * (w / 2 - .6) / 2, y + 5.1, .24, 5.2, zz + .1, shade(col, -.2))
        for k in range(4):
            bar(b, F, cx, y + 2.6 + k * 1.72, w / 2 - .2, .22, zz + .12, shade(col, -.2))
    posts(b, F, (x - w / 2 - .4, x + w / 2 + .4), y, y + h + .3, z + .25, .8, DARK)
    rail(b, F, x - w / 2 - 1.2, x + w / 2 + 1.2, y + h + .55, z + .35, .9, DARK, .9)
    if y < 2:
        b.box("Stone", F @ T(x, .3, z + 1.5), (w + 1.6, .6, 2.6), lambda p, c: speck(shade(STONE, .06 if c[1] > 0 else -.3), p, .08, .8), skip="-y")


def frame(b, F, x, y, w, h, z, t, d, col):
    """A frame in one ring: its front, its inner and outer edges (24 triangles)."""
    pc = b.pc("Timber")
    r = []
    for (hw, hh, zz, k) in ((w / 2, h / 2, z, -.3), (w / 2, h / 2, z + d, -.12), (w / 2 + t, h / 2 + t, z + d, .06), (w / 2 + t, h / 2 + t, z, -.3)):
        r.append([pc.add(F @ Vector((x + sx * hw, y + h / 2 + sy * hh, zz)), shade(col, k)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for k in range(3):
        for q in range(4):
            j = (q + 1) % 4
            pc.face(r[k + 1][q], r[k + 1][j], r[k][j], r[k][q])


def window(b, F, x, y, w=4.4, h=4.6, z=0, col=None, lit=False, hood=None, box=False, bars=3):
    """A shoji window: frame, sill, paper squares (lit or not), a little tiled hood, a flower box."""
    col = col or WOOD
    b.panel("Light" if lit else "Panes", F, x - w / 2, x + w / 2, y, y + h, z + .12, PAPER if lit else rgb(206, 194, 164))
    for k in range(1, bars):
        bar(b, F, x - w / 2 + w * k / bars, y + h / 2, .22, h, z + .22, shade(col, -.1))
    for k in (1 / 3, 2 / 3):
        bar(b, F, x, y + h * k, w, .22, z + .24, shade(col, -.1))
    frame(b, F, x, y, w, h, z, .45, .5, speck(col, (x, y, w), .1))
    b.box("Timber", F @ T(x, y - .5, z + .45), (w + 1.5, .42, .9), shade(col, .08), skip="-z-y")
    if hood:
        lean(b, F, x - w / 2 - .9, x + w / 2 + .9, y + h + .9, 2.0, 1.0, hood, z)
    if box:
        b.box("Timber", F @ T(x, y - .85, z + .95), (w, .9, 1.1), shade(HONEY, -.1), skip="-z")
        flowers(b, F @ T(x, y - .4, z + .95), w - .5, .9)


def flowers(b, M, w, d, n=None):
    n = n or max(3, int(w * 1.1))
    for k in range(n):
        x = -w / 2 + w * (k + .5) / n
        b.blob(M @ T(x, .3, b.rng.uniform(-.1, .1) * d), (.62, .5, .5), LEAF[k % 3], seg=5, rings=3, k=k)
        if k % 2 == 0:
            b.blob(M @ T(x, .82, b.rng.uniform(-.2, .25) * d), (.26, .24, .26), FLOWERS[(k + int(w * 3)) % 5], seg=5, rings=3, bump=0, k=k, piece="Gear")


def moon(b, F, x, y, r, z=0, lit=True, col=None, cross=True):
    """The round window: a ring of wood, its lattice, warm light behind."""
    col = col or VERMILION
    n = 20
    pc = b.pc("Light" if lit else "Panes")
    c = pc.add(F @ Vector((x, y, z + .1)), PAPER)
    ring = [pc.add(F @ Vector((x + math.cos(k / n * math.tau) * r, y + math.sin(k / n * math.tau) * r, z + .1)), PAPER if lit else GLASS) for k in range(n)]
    for k in range(n):
        pc.face(c, ring[k], ring[(k + 1) % n])
    t = b.pc("Timber")
    prof = ((r - .1, .1), (r, .75), (r + .9, .75), (r + 1.0, .05))
    idx = []
    for k in range(n):
        a = k / n * math.tau
        idx.append([t.add(F @ Vector((x + math.cos(a) * rr, y + math.sin(a) * rr, z + zz)), shade(col, (.0, .12, -.05, -.4)[j])) for j, (rr, zz) in enumerate(prof)])
    for k in range(n):
        m = (k + 1) % n
        for j in range(3):
            t.face(idx[k][j + 1], idx[m][j + 1], idx[m][j], idx[k][j])
    if cross:
        for k in range(1, 4):
            dx = -r + 2 * r * k / 4
            hh = math.sqrt(max(.01, r * r - dx * dx))
            bar(b, F, x + dx, y, .28, hh * 2, z + .22, DARK)
            bar(b, F, x, y + dx, hh * 2, .28, z + .24, DARK)


def lattice(b, F, x0, x1, y0, y1, z=0, col=None, step=1.0, lit=False):
    """The slatted front of a townhouse."""
    col = col or DARK
    b.panel("Light" if lit else "Panes", F, x0, x1, y0, y1, z + .06, shade(PAPER, -.12) if lit else INK)
    n = max(2, int((x1 - x0) / step))
    for k in range(n):
        x = x0 + (x1 - x0) * (k + .5) / n
        b.box("Timber", F @ T(x, (y0 + y1) / 2, z + .3), (.42, y1 - y0, .42), speck(col, (x, y0, z), .14, 1.1), skip="-z-y+y")
    for y in (y0 + (y1 - y0) * .33, y0 + (y1 - y0) * .72):
        b.box("Timber", F @ T((x0 + x1) / 2, y, z + .22), (x1 - x0, .3, .3), shade(col, -.1), skip="-z-x+x")
    rail(b, F, x0, x1, y0 - .2, z + .3, .6, WOOD, .9)


GOODS = ("bols", "poissons", "tissus", "fruits", "lames", "livres", "fleurs", "jarres")


def shop(b, F, x0, x1, y0=0, h=8.2, z=0, goods="bols", cloth="indigo", curtain=True):
    """An open shop front, set back: its counter, what it sells, the split curtain above."""
    w = x1 - x0
    cx = (x0 + x1) / 2
    b.panel("Panes", F, x0, x1, y0, y0 + h, z + .05, lambda p, y: shade(rgb(96, 62, 42), -.5 + .25 * (y - y0) / h))
    for k in range(2):                                         # shelves in the back
        b.box("Timber", F @ T(cx, y0 + 4.6 + k * 1.7, z + .5), (w - .4, .18, .9), shade(HONEY, -.25), skip="-z")
        n = int(w / 1.1)
        for j in range(n):
            if b.rng.random() < .82:
                c = b.rng.choice(list(CLOTH.values()))
                hh = b.rng.uniform(.6, 1.15)
                b.box("Gear", F @ T(x0 + .6 + (w - 1.2) * j / max(1, n - 1), y0 + 4.7 + k * 1.7 + hh / 2, z + .55), (.68, hh, .5), shade(c, -.2), skip="-z-y")
    b.box("Timber", F @ T(cx, y0 + 1.5, z + 1.9), (w - .3, 3, 1.5), lambda p, c: speck(shade(WOOD, .12 if c[1] > 0 else -.12), p, .1, .7), skip="-y")
    b.box("Timber", F @ T(cx, y0 + 3.1, z + 2.0), (w, .28, 1.9), shade(HONEY, .1))
    n = max(2, int(w / 1.7))
    for j in range(n):
        x = x0 + (w) * (j + .5) / n
        M = F @ T(x, y0 + 3.25, z + 2.0)
        if goods == "bols":
            b.lathe("Gear", M, [(.2, 0), (.6, .5), (.62, .56)], CLOTH["vermillon"] if j % 2 else INK, 8)
            b.blob(M @ T(0, .5, 0), (.5, .2, .5), rgb(240, 214, 150), seg=6, rings=3, bump=0, piece="Gear")
        elif goods == "poissons":
            b.box("Gear", M @ T(0, .12, 0), (1.4, .25, 1.5), rgb(210, 226, 232), skip="-y")
            for q in (-.35, .35):
                b.blob(M @ T(q, .36, 0), (.24, .18, .66), rgb(150, 172, 188) if j % 2 else rgb(222, 122, 92), seg=5, rings=3, bump=0, piece="Gear")
        elif goods == "tissus":
            for q in range(3):
                b.box("Cloth", M @ T(0, .2 + q * .36, 0), (1.35, .34, 1.4), shade(list(CLOTH.values())[(j * 3 + q) % 8], -.05), skip="-y")
        elif goods == "fruits":
            b.box("Timber", M @ T(0, .25, 0), (1.45, .5, 1.5), HONEY, skip="-y")
            for q in range(5):
                b.blob(M @ T(-.4 + .4 * (q % 3), .62, -.35 + .5 * (q // 3)), (.27, .26, .27), (rgb(226, 124, 52), rgb(196, 54, 44), rgb(150, 176, 70))[j % 3], seg=5, rings=3, bump=0, k=q, piece="Gear")
        elif goods == "lames":
            b.box("Cloth", M @ T(0, .08, 0), (1.5, .16, 1.6), CLOTH["prune"], skip="-y")
            for q in (-.4, 0, .4):
                b.box("Metal", M @ T(q, .24, -.1), (.16, .1, 1.1), rgb(178, 184, 192), skip="-y")
        elif goods == "livres":
            for q in range(4):
                b.box("Gear", M @ T(-.5 + q * .33, .5, 0), (.26, .8 + .2 * ((j + q) % 2), 1.0), shade(list(CLOTH.values())[(j + q * 3) % 8], -.1), skip="-y")
        elif goods == "fleurs":
            b.lathe("Gear", M, [(.3, 0), (.5, .4), (.36, .9)], TEAL if j % 2 else CLOTH["corail"], 7)
            b.blob(M @ T(0, 1.4, 0), (.62, .6, .6), LEAF[j % 3], seg=6, rings=4, k=j)
            b.blob(M @ T(.1, 1.85, .2), (.32, .3, .32), FLOWERS[j % 5], seg=5, rings=3, bump=0, k=j, piece="Gear")
        else:
            b.lathe("Gear", M, [(.36, 0), (.62, .5), (.6, 1.0), (.3, 1.3), (.36, 1.45)], (BRASS, TEAL, shade(CLOTH["corail"], -.2))[j % 3], 8)
    if curtain:
        noren(b, F @ T(cx, y0 + h - .2, z + 2.7), w - .6, 2.5, cloth)


def noren(b, M, w, h, cloth="indigo", mark=True):
    """The split curtain (its rod at M), a mark in its middle."""
    col = CLOTH[cloth] if isinstance(cloth, str) else cloth
    n = max(2, int(round(w / 1.9)))
    pc = b.pc("Cloth")
    for k in range(n):
        x0 = -w / 2 + w * k / n + .07
        x1 = -w / 2 + w * (k + 1) / n - .07
        sw = .16 * math.sin(k * 2.1)
        i = [pc.add(M @ Vector(v), c) for v, c in (((x0, 0, 0), shade(col, -.12)), ((x1, 0, 0), shade(col, -.12)), ((x1, -h * .55, .12 + sw), col), ((x0, -h * .55, .12 + sw), col), ((x1, -h, .05 + sw), shade(col, .06)), ((x0, -h, .05 + sw), shade(col, .06)))]
        pc.face(i[0], i[3], i[2], i[1])
        pc.face(i[3], i[5], i[4], i[2])
        pc.face(i[1], i[2], i[3], i[0])
        pc.face(i[2], i[4], i[5], i[3])
        if mark and k % 2 == 0:
            c = pc.add(M @ Vector(((x0 + x1) / 2, -h * .5, .2 + sw)), CLOTH["lin"])
            r = min(.55, (x1 - x0) * .32)
            ring = [pc.add(M @ Vector(((x0 + x1) / 2 + math.cos(a) * r, -h * .5 + math.sin(a) * r, .2 + sw)), CLOTH["lin"]) for a in [q / 8 * math.tau for q in range(8)]]
            for q in range(8):
                pc.face(c, ring[q], ring[(q + 1) % 8])
    b.rod("Timber", M @ Vector((-w / 2 - .3, .08, 0)), M @ Vector((w / 2 + .3, .08, 0)), .13, DARK, 5)


def awning(b, F, x0, x1, y, depth, drop, cloth="moutarde", z=0, solid=True):
    """A striped cloth awning, scalloped, on two arms. Stood on (a hold for the way up)."""
    c0 = CLOTH[cloth]
    c1 = CLOTH["lin"]
    n = max(3, int(round((x1 - x0) / 1.9)))
    pc = b.pc("Cloth")
    for k in range(n):
        a, e = x0 + (x1 - x0) * k / n, x0 + (x1 - x0) * (k + 1) / n
        c = c0 if k % 2 == 0 else c1
        sag = .25
        pts = [(a, y, z + .1), (e, y, z + .1), (e, y - drop * .55 - sag, z + depth * .55), (a, y - drop * .55 - sag, z + depth * .55), (e, y - drop, z + depth), (a, y - drop, z + depth),
               (e, y - drop - .8, z + depth + .05), (a, y - drop - .8, z + depth + .05), ((a + e) / 2, y - drop - 1.25, z + depth + .05)]
        i = [pc.add(F @ Vector(p), shade(c, s)) for p, s in zip(pts, (-.15, -.15, 0, 0, .05, .05, -.1, -.1, -.1))]
        for q in ((0, 3, 2, 1), (3, 5, 4, 2), (5, 7, 6, 4), (7, 8, 6)):
            pc.face(*q[::1] and [i[j] for j in q])
            pc.face(*[pc.add(pc.v[i[j]], shade(pc.c[i[j]], -.35)) for j in q[::-1]])
    for x in (x0 + .2, x1 - .2):
        b.rod("Timber", F @ Vector((x, y - drop - 1.4, z + .2)), F @ Vector((x, y - drop, z + depth)), .14, DARK, 5)
    if solid:
        b.solid(F, (x0 + x1) / 2, y - drop * .5 - .3, z + depth / 2, x1 - x0, .5, depth)


def lean(b, F, x0, x1, y, depth, drop, color, z=0, rib=1.5, solid=False):
    """A lean-to of tiles along a wall: its high edge at y on the wall."""
    pc = b.pc("Tiles")
    n = max(2, int(round((x1 - x0) / rib)))
    rows = [(y, z), (y - drop * .55, z + depth * .5), (y - drop, z + depth)]
    top = []
    for r, (yy, zz) in enumerate(rows):
        line = []
        for k in range(2 * n + 1):
            x = x0 + (x1 - x0) * k / (2 * n)
            up = .16 if k % 2 else -.06
            p = F @ Vector((x, yy + up + .3, zz))
            line.append(pc.add(p, speck(shade(color, (.08 if k % 2 else -.24) - .06 * r), p, .12, .8)))
        top.append(line)
    for r in range(2):
        for k in range(2 * n):
            pc.face(top[r][k], top[r + 1][k], top[r + 1][k + 1], top[r][k + 1])
    u = b.pc("Timber")
    lo = [u.add(F @ Vector(v), shade(DARK, s)) for v, s in (((x0, y - .1, z), -.3), ((x1, y - .1, z), -.3), ((x1, y - drop - .1, z + depth), 0), ((x0, y - drop - .1, z + depth), 0), ((x1, y - drop + .35, z + depth), .1), ((x0, y - drop + .35, z + depth), .1))]
    u.face(lo[0], lo[1], lo[2], lo[3])
    u.face(lo[3], lo[2], lo[4], lo[5])
    for e, s in ((x0, -1), (x1, 1)):
        q = [u.add(F @ Vector(v), DARK) for v in ((e, y + .35, z), (e, y - .1, z), (e, y - drop - .1, z + depth), (e, y - drop + .35, z + depth))]
        u.face(*(q if s < 0 else q[::-1]))
    if solid:
        b.solid(F, (x0 + x1) / 2, y - drop * .5 + .1, z + depth / 2, x1 - x0, .7, depth)


def lantern(b, M, s=1.0, col=None, light=False):
    """A paper lantern hung from M (its top)."""
    col = col or AMBER
    b.rod("Timber", M @ Vector((0, 0, 0)), M @ Vector((0, .5 * s, 0)), .05 * s, INK, 4)
    b.lathe("Light", M @ T(0, -2.3 * s, 0), [(.34 * s, 0), (.72 * s, .35 * s), (.92 * s, 1.0 * s), (.72 * s, 1.75 * s), (.34 * s, 2.1 * s)],
            lambda p, n: lerp(col, rgb(226, 92, 44), (.55, .3, 0, .25, .5)[n]), 10)
    for y in (-2.45, -.22):
        b.cyl("Timber", M @ T(0, y * s, 0), .42 * s, .24 * s, INK, 8, foot=True)
    b.rod("Cloth", M @ Vector((0, -2.45 * s, 0)), M @ Vector((0, -3.2 * s, 0)), .09 * s, CLOTH["vermillon"], 4)
    if light:
        p = M @ Vector((0, -1.3 * s, 0))
        b.lights.append((p.x, p.y, p.z, 22))


def bracket_lantern(b, F, x, y, z=0, s=1.0, light=False, col=None):
    b.box("Timber", F @ T(x, y + .3, z + 1.0), (.24, .24, 2.0), DARK, skip="-z")
    lantern(b, F @ T(x, y - .1, z + 1.7), s, col, light)


def balcony(b, F, x0, x1, y, depth=3.4, z=0, col=None, laundry=False, solid=True):
    """A wooden balcony: its floor, the rail, the brackets."""
    col = col or WOOD
    w = x1 - x0
    cx = (x0 + x1) / 2
    b.box("Timber", F @ T(cx, y - .25, z + depth / 2), (w, .5, depth), lambda p, c: speck(shade(HONEY, .05 if c[1] > 0 else -.45), p, .1, .6))
    n = max(2, int(w / 2.4))
    for k in range(n + 1):
        x = x0 + .2 + (w - .4) * k / n
        b.box("Timber", F @ T(x, y + 1.5, z + depth - .2), (.32, 3, .32), shade(col, -.1), skip="-y")
    for yy, t in ((3.0, .42), (1.7, .26), (.7, .26)):
        b.box("Timber", F @ T(cx, y + yy, z + depth - .2), (w, t, .4), shade(col, .1 if yy == 3 else -.1))
        for x in (x0 + .2, x1 - .2):
            b.box("Timber", F @ T(x, y + yy, z + depth / 2), (.36, t, depth), shade(col, .02))
    for x in (x0 + .8, x1 - .8):
        b.rod("Timber", F @ Vector((x, y - 2.6, z + .1)), F @ Vector((x, y - .4, z + depth - .7)), .24, DARK, 5)
    if laundry:
        cloths(b, F @ T(cx, y + 5.6, z + depth - .6), w - 1.2)
        for x in (x0 + .3, x1 - .3):
            b.box("Timber", F @ T(x, y + 4.4, z + depth - .4), (.24, 3, .24), DARK)
    if solid:
        b.solid(F, cx, y - .25, z + depth / 2, w, .5, depth)
        b.solid(F, cx, y + 1.6, z + depth - .2, w, 3.2, .4)


def cloths(b, M, w, sheets=False, h=2.6):
    """Linen on a line (the line at M, along x)."""
    b.rod("Cloth", M @ Vector((-w / 2, 0, 0)), M @ Vector((w / 2, 0, 0)), .06, CLOTH["lin"], 4)
    pc = b.pc("Cloth")
    x = -w / 2 + .4
    k = b.rng.randrange(8)
    while x < w / 2 - .8:
        ww = b.rng.uniform(4.6, 6.2) if sheets else b.rng.uniform(1.0, 1.9)
        ww = min(ww, w / 2 - .3 - x)
        hh = h * (1 if sheets else b.rng.uniform(.6, 1))
        c = CLOTH["lin"] if sheets else list(CLOTH.values())[k % 8]
        cols = 3 if sheets else 1
        for side_ in (1, -1):
            idx = []
            for j, t in enumerate((0, .5, 1)):
                idx.append([pc.add(M @ Vector((x + ww * q / cols, -hh * t, (.22 * math.sin(q * 2.2 + t * 2 + k) * (t if not sheets else t * 2)))), shade(c, -.04 * j - (.12 if side_ < 0 else 0))) for q in range(cols + 1)])
            for j in range(2):
                for q in range(cols):
                    f = (idx[j][q], idx[j + 1][q], idx[j + 1][q + 1], idx[j][q + 1])
                    pc.face(*(f if side_ > 0 else f[::-1]))
        x += ww + (.5 if sheets else .35)
        k += 1


def blade(b, F, x, y, h, cloth="vermillon", z=0, icon="bol"):
    """A tall sign standing out of the wall, seen from both ends of the street: a picture, no letters."""
    c = CLOTH[cloth]
    b.box("Timber", F @ T(x, y + h + .3, z + 1.9), (.4, .4, 3.8), DARK, skip="-z")
    b.box("Gear", F @ T(x, y + h / 2, z + 2.0), (.5, h, 2.9), lambda p, k: shade(c, .04 if k[1] > 0 else -.18))
    for s in (-1, 1):
        for zz in (.5, 3.5):
            b.box("Timber", F @ T(x + s * .12, y + h / 2, z + zz), (.4, h + .4, .3), DARK)
    for s in (90, -90):
        pictogram(b, F @ T(x + (.3 if s > 0 else -.3), y + h * .62, z + 2.0) @ Ry(s), 1.0, icon, CLOTH["lin"])
        for q in range(3):
            b.panel("Gear", F @ T(x + (.3 if s > 0 else -.3), y + h * .22, z + 2.0) @ Ry(s), -.7, .7, -.5 + q * .5, -.3 + q * .5, .02, CLOTH["lin"])


def pictogram(b, M, r, icon, col):
    """A flat picture facing +z of M, about r wide each way."""
    pc = b.pc("Gear")

    def poly(pts):
        if sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(pts, pts[1:] + pts[:1])) < 0:
            pts = pts[::-1]
        c = pc.add(M @ Vector((sum(p[0] for p in pts) / len(pts) * r, sum(p[1] for p in pts) / len(pts) * r, .02)), col)
        ring = [pc.add(M @ Vector((p[0] * r, p[1] * r, .02)), col) for p in pts]
        for k in range(len(ring)):
            pc.face(c, ring[k], ring[(k + 1) % len(ring)])

    def disc(x, y, rr, n=10):
        poly([(x + math.cos(k / n * math.tau) * rr, y + math.sin(k / n * math.tau) * rr) for k in range(n)])
    if icon == "bol":
        poly([(-1, .1), (-.7, -.6), (-.35, -.85), (.35, -.85), (.7, -.6), (1, .1)])
        poly([(-.5, .25), (-.35, .25), (.35, 1.1), (.2, 1.15)])
        poly([(-.1, .25), (.05, .25), (.75, 1.0), (.62, 1.1)])
    elif icon == "poisson":
        poly([(-1, 0), (-.5, .45), (.2, .5), (.6, .1), (.6, -.1), (.2, -.5), (-.5, -.45)])
        poly([(.5, 0), (1.05, .5), (1.05, -.5)])
    elif icon == "lame":
        poly([(-.16, -.2), (.16, -.2), (.3, .3), (0, 1.1), (-.3, .3)])
        poly([(-.12, -.8), (.12, -.8), (.12, -.2), (-.12, -.2)])
        disc(0, -.98, .22, 8)
    elif icon == "the":
        disc(0, -.1, .7)
        poly([(.6, .1), (1.15, .5), (1.1, .25), (.68, -.25)])
        poly([(-.25, .6), (.25, .6), (.15, .9), (-.15, .9)])
    elif icon == "livre":
        poly([(-1, .6), (-.05, .4), (-.05, -.6), (-1, -.4)])
        poly([(1, .6), (.05, .4), (.05, -.6), (1, -.4)])
    elif icon == "bain":
        for x in (-.6, 0, .6):
            poly([(x - .12, 0), (x + .1, .25), (x - .1, .55), (x + .12, .95), (x + .26, .95), (x + .1, .55), (x + .28, .25), (x + .08, 0)])
        poly([(-1, -.1), (1, -.1), (.7, -.8), (-.7, -.8)])
    elif icon == "fil":
        disc(0, 0, .75)
        poly([(-1, 1.0), (-.85, 1.1), (1.0, -.95), (.9, -1.05)])
    elif icon == "lune":
        poly([(.3, 1), (-.4, .75), (-.8, 0), (-.4, -.75), (.3, -1), (-.05, -.5), (-.15, 0), (-.05, .5)])
    elif icon == "masque":
        poly([(-.8, .5), (0, .8), (.8, .5), (.65, -.3), (0, -.95), (-.65, -.3)])
    elif icon == "goutte":
        poly([(0, 1.05), (.55, .1), (.6, -.4), (.3, -.85), (-.3, -.85), (-.6, -.4), (-.55, .1)])
    elif icon == "feu":
        poly([(0, 1.1), (.35, .4), (.7, .1), (.5, -.75), (-.5, -.75), (-.7, 0), (-.3, .3)])
    elif icon == "porte":
        poly([(-.95, -.9), (-.6, -.9), (-.45, .6), (-.7, .6)])
        poly([(.95, -.9), (.6, -.9), (.45, .6), (.7, .6)])
        poly([(-1.2, .55), (-.6, .8), (0, .6), (.6, .8), (1.2, .55), (1.1, .85), (.6, 1.1), (0, .9), (-.6, 1.1), (-1.1, .85)])
        disc(0, -.05, .3, 8)
    else:
        disc(0, 0, .8)


def pipe(b, F, x, y0, y1, z=0, col=None, r=.34):
    """A copper pipe on its brackets: a way up."""
    col = col or COPPER
    b.cyl("Metal", F @ T(x, y0, z + .7), r, y1 - y0, lambda p, y: speck(col, p, .12, .4), 7, cap=False)
    y = y0 + 2
    while y < y1:
        b.box("Metal", F @ T(x, y, z + .42), (r * 3, .4, .95), shade(col, -.3), skip="-z")
        y += 5


# ---------------------------------------------------------------- roofs
def _ridge(b, a, c, col, r=.62, curl=True, piece="Tiles"):
    """The ridge from a to c: a round cap, its ends curling up like the emblem's wave."""
    a, c = Vector(a), Vector(c)
    d = c - a
    L = d.length
    n = max(2, int(L / 6))
    pts = []
    u = d.normalized()
    if curl:
        pts += [a - u * 1.7 + Vector((0, 2.1, 0)), a - u * 1.55 + Vector((0, 1.1, 0)), a - u * .8 + Vector((0, .3, 0))]
    for k in range(n + 1):
        pts.append(a + d * k / n + Vector((0, .12 * math.sin(k * 1.7), 0)))
    if curl:
        pts += [c + u * .8 + Vector((0, .3, 0)), c + u * 1.55 + Vector((0, 1.1, 0)), c + u * 1.7 + Vector((0, 2.1, 0))]
    pc = b.pc(piece)
    s = u.cross(Vector((0, 1, 0))).normalized()
    rings = []
    for k, p in enumerate(pts):
        t = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
        up = s.cross(t).normalized()
        if up.y < 0 and abs(t.y) < .95:
            up = -up
        rr = r * (1 if 2 < k < len(pts) - 3 or not curl else (.5, .72, .95)[min(k, len(pts) - 1 - k)] if min(k, len(pts) - 1 - k) < 3 else 1)
        ring = []
        for q in range(6):
            an = q / 6 * math.tau + math.pi / 6
            v = p + (s * math.cos(an) + up * math.sin(an)) * rr
            ring.append(pc.add(v, shade(col, .1 if math.sin(an) > .3 else -.35)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        for q in range(6):
            j = (q + 1) % 6
            pc.face(rings[k][q], rings[k][j], rings[k + 1][j], rings[k + 1][q])
    pc.face(*rings[0][::-1])
    pc.face(*rings[-1])


def _slope(b, pts, color, rib, rows, seed=0):
    """A tiled slope between a ridge line and an eave line: pts(u, v) -> Vector, u 0..1 along, v 0 at the
    ridge, 1 at the eave; `rows` = the v of each row; ribs of round tiles run down it."""
    pc = b.pc("Tiles")
    n = 2 * rib
    idx = []
    for r, v in enumerate(rows):
        line = []
        for k in range(n + 1):
            p, nrm = pts(k / n, v)
            up = .2 if k % 2 else -.08
            q = p + nrm * up
            t = (.1 if k % 2 else -.26) + (-.1 if r == len(rows) - 1 else 0) + .05 * (((k // 2) * 7 + r * 3) % 3 - 1)
            line.append(pc.add(q, speck(shade(color, t), q, .1, .45)))
        idx.append(line)
    for r in range(len(rows) - 1):
        for k in range(n):
            pc.face(idx[r][k], idx[r + 1][k], idx[r + 1][k + 1], idx[r][k + 1])


def gable(b, M, w, d, rise, color, axis="x", over=2.6, sag=.09, gend=1.8, wallc=None, solid=True, curl=True, rib=2.2):
    """Two slopes over a w by d block whose top is at M, the ridge along `axis`."""
    if axis == "z":
        M = M @ Ry(90)
        w, d = d, w
    L = w / 2 + gend                         # half length along the ridge
    H = d / 2 + over                         # half span with the eave
    k0 = rise / (d / 2)
    yr = rise + .5

    def height(v):
        """v 0 ridge .. 1 eave: a hair of curve, the eave lifted."""
        s = v * H
        y = yr - k0 * s
        return y - sag * math.sin(min(1, v * 1.02) * math.pi) * rise * .55 + .25 * max(0, v - .8) * 5 * .5
    nr = max(3, int(round(2 * L / rib)))
    rows = (0, .3, .62, .86, 1.0)
    for sg in (1, -1):
        nrm = (M.to_3x3() @ Vector((0, 1, sg * k0)).normalized())

        def pts(u, v, sg=sg):
            x = (-L + 2 * L * u) * (1 if sg > 0 else -1)
            up = .55 * (abs(2 * u - 1) ** 6) * v        # the corners lift
            return M @ Vector((x, height(v) + up, sg * v * H)), nrm
        _slope(b, pts, color, nr, rows)
        # the eave: its thickness, its row of round ends
        u = b.pc("Timber")
        e = [u.add(M @ Vector(v), shade(DARK, s)) for v, s in (((-L, height(1) - .75, sg * (H - .25)), -.1), ((L, height(1) - .75, sg * (H - .25)), -.1), ((L, height(1) + .05, sg * H), .15), ((-L, height(1) + .05, sg * H), .15), ((L, yr - .6, 0), -.5), ((-L, yr - .6, 0), -.5))]
        u.face(e[0], e[1], e[2], e[3])
        u.face(e[3], e[2], e[1], e[0])
        u.face(e[5], e[4], e[1], e[0])                # the underside
        u.face(e[0], e[1], e[4], e[5])
        nraf = max(2, int(2 * L / 3.2))
        for q in range(nraf):                         # rafter ends
            x = -L + 1 + (2 * L - 2) * q / max(1, nraf - 1)
            yy = height(.9) - .95
            b.box("Timber", M @ T(x, yy, sg * (H - 1.2)) @ Rx(sg * math.degrees(math.atan(k0))), (.42, .42, 2.0), shade(HONEY, -.25), skip="+y")
    _ridge(b, M @ Vector((-L + .2, yr + .25, 0)), M @ Vector((L - .2, yr + .25, 0)), shade(color, -.25), curl=curl)
    # the gables: plaster, a king post, a barge board
    for sg in (1, -1):
        pc = b.pc("Plaster")
        c = wallc or PLASTER["creme"]
        x = sg * w / 2
        v = [pc.add(M @ Vector(p), shade(c, s)) for p, s in (((x, 0, -d / 2), -.1), ((x, 0, d / 2), -.1), ((x, rise * .97, 0), -.35))]
        pc.face(*(v if sg < 0 else v[::-1]))
        b.beam(M @ T(x + sg * .12, rise * .48, 0), (.5, rise * .9, .7), WOOD)
        b.beam(M @ T(x + sg * .12, .3, 0), (.5, .7, d * .96), WOOD)
        for s2 in (1, -1):
            a = M @ Vector((sg * (L - .15), yr - .15, 0))
            e = M @ Vector((sg * (L - .15), height(1) - .2, s2 * H))
            mid = (a + e) / 2 + Vector((0, -.25, 0))
            pc2 = b.pc("Timber")
            q = [pc2.add(p, shade(DARK, .12)) for p in (a + Vector((0, .55, 0)), mid + Vector((0, .55, 0)), e + Vector((0, .45, 0)), e - Vector((0, .5, 0)), mid - Vector((0, .5, 0)), a - Vector((0, .5, 0)))]
            f1, f2 = (q[0], q[1], q[4], q[5]), (q[1], q[2], q[3], q[4])
            for f in (f1, f2):
                pc2.face(*f)
                pc2.face(*f[::-1])
    if solid:
        hh = k0 * H
        for sg, yaw in ((1, 180), (-1, 0)):
            b.solid(M, 0, yr - hh / 2, sg * H / 2, 2 * L, hh, H, "W", yaw)


def hip(b, M, w, d, rise, color, over=3.0, solid=True, rib=2.4, top=None, curl=True):
    """Four slopes over a w by d block (the ridge along its long side); `top` = (w, d) of a flat
    crown instead of a ridge."""
    turn = d > w
    if turn:
        M = M @ Ry(90)
        w, d = d, w
        if top:
            top = (top[1], top[0])
    W, D = w / 2 + over, d / 2 + over
    tx, tz = (top[0] / 2, top[1] / 2) if top else (max(.01, w / 2 - d / 2 * .92), 0)
    y0 = -(over) * rise / max(.1, d / 2 - tz) * .62
    yt = rise

    def y_of(v):
        return yt + (y0 - yt) * v - .11 * rise * math.sin(v * math.pi)
    rows = (0, .34, .68, 1.0)
    quads = (((-tx, tz), (tx, tz), (-W, D), (W, D)), ((tx, -tz), (-tx, -tz), (W, -D), (-W, -D)), ((tx, tz), (tx, -tz), (W, D), (W, -D)), ((-tx, -tz), (-tx, tz), (-W, -D), (-W, D)))
    for (a, c, e, g) in quads:
        a, c, e, g = Vector(a), Vector(c), Vector(e), Vector(g)
        L = (g - e).length
        out = ((e + g) / 2 - (a + c) / 2)
        run = max(.1, out.length)
        nrm = M.to_3x3() @ Vector((out.x / run * (yt - y0), run, out.y / run * (yt - y0))).normalized()

        def pts(u, v):
            p = (a.lerp(c, u)).lerp(e.lerp(g, u), v)
            lift = .9 * (abs(2 * u - 1) ** 7) * v * v
            return M @ Vector((p.x, y_of(v) + lift, p.y)), nrm
        _slope(b, pts, color, max(3, int(round(L / rib))), rows)
        u = b.pc("Timber")
        q = [u.add(M @ Vector(p), shade(DARK, s)) for p, s in (((e.x, y0 + .1, e.y), .15), ((g.x, y0 + .1, g.y), .15), ((g.x * .985, y0 - .8, g.y * .985), -.1), ((e.x * .985, y0 - .8, e.y * .985), -.1), ((c.x, yt - 1.2, c.y), -.5), ((a.x, yt - 1.2, a.y), -.5))]
        for f in ((q[0], q[1], q[2], q[3]), (q[3], q[2], q[4], q[5])):
            u.face(*f)
            u.face(*f[::-1])
        nraf = max(2, int(L / 3.6))
        for k in range(1, nraf):
            p = e.lerp(g, k / nraf)
            i = p - out.normalized() * 1.1
            ang = math.degrees(math.atan2(out.x, out.y))
            b.box("Timber", M @ T(i.x, y0 - .75 + 1.1 * (yt - y0) / run * .8, i.y) @ Ry(ang), (.42, .42, 2.0), shade(HONEY, -.25), skip="+y")
    # the four hips and the ridge
    for sx in (1, -1):
        for sz in (1, -1):
            p0, p1 = Vector((sx * tx, yt + .3, sz * tz)), Vector((sx * W, y0 + 1.15, sz * D))
            m = p0.lerp(p1, .5) + Vector((0, -.11 * rise, 0))
            _ridge(b, M @ p0, M @ m, shade(color, -.25), .5, False)
            _ridge(b, M @ m, M @ p1, shade(color, -.25), .5, False)
            tip = M @ (p1 + Vector((sx * .5, .9, sz * .5)))
            b.rod("Tiles", M @ p1, tip, .46, shade(color, -.2), 6, .16)
    if not top and tx > .5:
        _ridge(b, M @ Vector((-tx, yt + .35, 0)), M @ Vector((tx, yt + .35, 0)), shade(color, -.25), .7, curl)
    if solid:
        hy = yt - y0
        rx, rz = W - tx, D - tz
        # the slopes as wedges, the corners as blocks of steps kept low
        b.solid(M, 0, y0 + hy / 2, tz + rz / 2, 2 * tx + rx * .9, hy, rz, "W", 180)
        b.solid(M, 0, y0 + hy / 2, -tz - rz / 2, 2 * tx + rx * .9, hy, rz, "W", 0)
        b.solid(M, tx + rx / 2, y0 + hy / 2, 0, 2 * tz + rz * .9, hy, rx, "W", -90)
        b.solid(M, -tx - rx / 2, y0 + hy / 2, 0, 2 * tz + rz * .9, hy, rx, "W", 90)
        if top:
            b.solid(M, 0, yt - .5, 0, 2 * tx, 1, 2 * tz)


def terrace(b, M, w, d, color=None, parapet=2.2, gaps=(), solid=True, planks=True):
    """A flat roof to live and run on: planks, a low parapet with a coping (`gaps`: sides left open)."""
    color = color or HONEY
    if planks:
        n = max(2, int(d / 3))
        for k in range(n):
            z = -d / 2 + d * (k + .5) / n
            b.box("Timber", M @ T(0, .15, z), (w, .3, d / n - .12), speck(shade(color, -.08 + .05 * (k % 3)), (k * 3.1, 0, w), .1, 1), skip="-y")
    else:
        b.box("Stone", M @ T(0, .15, 0), (w, .3, d), lambda p, c: speck(shade(STONE, -.05), p, .08, .2), skip="-y")
    for s in "NESW":
        if s in gaps:
            continue
        F, L = side(M, w, d, s)
        b.box("Plaster", F @ T(L / 2, parapet / 2, -.4), (L, parapet, .8), lambda p, c: speck(shade(PLASTER["creme"], -.12 if c[1] > 0 else -.3), p, .06, .2), skip="-y")
        b.box("Tiles", F @ T(L / 2, parapet + .2, -.4), (L + .5, .45, 1.5), shade(ROOF["nuit"], .05))
        if solid:
            b.solid(F, L / 2, parapet / 2 + .1, -.4, L, parapet + .4, 1.0)
    if solid:
        b.solid(M, 0, -.2, 0, w, 1, d)


# ---------------------------------------------------------------- roof and street things
def tank(b, M, r=3.4, h=6.5, col=None, legs=2.4, solid=True):
    """A water tank of staves and copper hoops, its cone hat, on legs."""
    col = col or HONEY
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.box("Timber", M @ T(sx * r * .62, legs / 2, sz * r * .62), (.5, legs, .5), DARK, skip="-y")
    b.cyl("Timber", M @ T(0, legs, 0), r, h, lambda p, y: speck(shade(col, -.12 if y == 0 else .02), p, .16, 1.3), 14, foot=True)
    for y in (.14, .5, .86):
        b.cyl("Metal", M @ T(0, legs + h * y - .16, 0), r + .12, .34, COPPER, 14, cap=False)
    b.cyl("Tiles", M @ T(0, legs + h, 0), r + .6, r * .62, shade(COPPER, -.12), 14, r2=.25)
    b.blob(M @ T(0, legs + h + r * .62 + .3, 0), (.5, .5, .5), BRASS, 6, 4, 0, piece="Metal")
    if solid:
        b.solid(M, 0, (legs + h) / 2, 0, r * 1.75, legs + h, r * 1.75)


def planter(b, M, w=5, d=2, h=1.6, kind="fleurs"):
    b.box("Timber", M @ T(0, h / 2, 0), (w, h, d), lambda p, c: speck(shade(HONEY, -.05 if c[1] > 0 else -.35), p, .1, .6), skip="-y")
    if kind == "fleurs":
        flowers(b, M @ T(0, h, 0), w - .5, d * .7)
    else:
        n = max(2, int(w / 1.7))
        for k in range(n):
            b.blob(M @ T(-w / 2 + w * (k + .5) / n, h + .7, 0), (1.0, 1.15, d * .5), LEAF[(k + 1) % 3], 7, 4, .25, k)


def bamboo(b, M, n=6, h=16, r=2.0):
    """A stand of bamboo."""
    for k in range(n):
        a = k * 2.4
        x, z = math.cos(a) * r * (k % 3 + 1) / 3, math.sin(a) * r * (k % 3 + 1) / 3
        hh = h * (.72 + .28 * ((k * 5) % 7) / 6)
        lx, lz = math.cos(a) * 1.3, math.sin(a) * 1.3
        c = lerp(rgb(116, 150, 72), rgb(170, 176, 92), (k * 3 % 5) / 5)
        b.rod("Green", M @ Vector((x, 0, z)), M @ Vector((x + lx * .4, hh * .6, z + lz * .4)), .2, shade(c, -.2), 5)
        b.rod("Green", M @ Vector((x + lx * .4, hh * .6, z + lz * .4)), M @ Vector((x + lx, hh, z + lz)), .17, c, 5, .08)
        for q in range(3):
            y = hh * (.62 + .14 * q)
            b.blob(M @ T(x + lx * (.45 + .2 * q) + math.cos(a + q * 2) * .7, y, z + lz * (.45 + .2 * q) + math.sin(a + q * 2) * .7), (1.25, .7, 1.25), LEAF[(k + q) % 3], 6, 3, .4, k + q)


def crates(b, M, seed=0, solid=True):
    r = random.Random(seed)
    for k, (x, y, z, s) in enumerate(((0, 0, 0, 3.0), (3.1, 0, .4, 2.6), (1.2, 3.0, .1, 2.4))):
        c = speck(HONEY, (x + seed, y, z), .2, 1)
        m = M @ T(x, y + s / 2, z) @ Ry(r.uniform(-9, 9))
        b.box("Timber", m, (s, s, s), lambda p, q: shade(c, .04 if q[1] > 0 else -.22), skip="-y")
        for sx in (-1, 1):
            b.box("Timber", m @ T(sx * (s / 2 - .15), 0, s / 2 + .06), (.36, s, .16), shade(c, -.35), skip="-z")
        b.box("Timber", m @ T(0, s / 2 - .15, s / 2 + .06), (s, .36, .16), shade(c, -.35), skip="-z")
    if solid:
        b.solid(M, 1.5, 1.45, .2, 6, 2.9, 3)


def barrel(b, M, r=1.2, h=2.9, solid=True):
    c = speck(WOOD, M @ Vector((0, 0, 0)), .25, .7)
    b.lathe("Timber", M, [(r * .82, 0), (r, h * .5), (r * .82, h)], lambda p, n: shade(c, (-.25, .05, 0)[n]), 10)
    for y in (.2, .72):
        b.cyl("Metal", M @ T(0, h * y, 0), r * .97, .22, shade(STONE_DARK, -.1), 10, cap=False)


def cobble_edge(b, F, x0, x1, z, seed=3):
    """A line of flat stones along a yard."""
    r = random.Random(seed)
    x = x0
    while x < x1:
        w = r.uniform(1.4, 2.6)
        b.box("Stone", F @ T(x + w / 2, .22, z + r.uniform(-.12, .12)), (w - .12, .44, r.uniform(1.1, 1.5)), speck(shade(STONE, r.uniform(-.15, .1)), (x, 0, z), .1, 1), skip="-y")
        x += w
