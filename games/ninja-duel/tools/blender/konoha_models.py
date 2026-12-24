"""Konoha, the hub, in modelled pieces (14/11, François: the decor at the
level of the weapons and dragons; contract: docs/systems/HUB_DRESS.md).

  python3 konoha_models.py render OUT_DIR [names...]   preview renders
  python3 konoha_models.py write ../../src/Client      HubMeshData + chunks

Same chain as fx_models.py (nd_mesh pieces, packed, built at run time by
Client/MeshKit). Everything is modelled here in the ROBLOX frame (x, y up, z;
studs) because the unique pieces sit at Hub.luau's coordinates (relative to
HubMap.Origin) and the repeated ones in their own frame; `blender()` turns a
piece into nd_mesh's Blender frame (x, y = Roblox -z, z up) for the export.
Architecture is flat-shaded, one material per piece; the detail is geometry
and vertex colours (grime at the foot of walls, varied tiles), no UVs.
Art direction: modern anime, not cartoon; little white, more detail; tiles,
beams, rafters under the eaves, paper lanterns, weathered wood. No logos.
"""
import math, os, sys, random
import bpy  # (also brings mathutils)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector, Matrix, noise
from nd_mesh import Piece, rgb, lerp, smooth, loft, tube, ellipsoid, torus, model_luau, stats

# ---------------------------------------------------------------- palette
# Hub.luau's colours, a little darker and less white (« moins de blanc »).
C = {
    "plaster": rgb(196, 186, 166), "plasterWarm": rgb(204, 182, 150), "plasterGreen": rgb(172, 182, 154),
    "wood": rgb(112, 78, 50), "woodDark": rgb(70, 48, 32), "woodLight": rgb(150, 112, 74), "woodGrey": rgb(118, 108, 96),
    "red": rgb(160, 52, 38), "redDark": rgb(118, 36, 28), "green": rgb(92, 120, 80),
    "roofBlue": rgb(64, 84, 120), "roofGreen": rgb(70, 100, 80), "roofTerra": rgb(150, 80, 54), "roofDark": rgb(58, 62, 64),
    "roofTile": rgb(56, 68, 66), "stone": rgb(160, 156, 148), "stoneDark": rgb(104, 100, 96), "rock": rgb(138, 122, 104),
    "rockDark": rgb(100, 88, 76), "cloth": rgb(224, 218, 204), "lantern": rgb(196, 58, 42), "black": rgb(36, 38, 42),
    "leaf": rgb(64, 102, 54), "leafDark": rgb(46, 80, 42), "leafLight": rgb(92, 128, 66), "bark": rgb(88, 64, 46),
    "paper": rgb(232, 214, 176), "iron": rgb(58, 58, 62), "rope": rgb(150, 122, 82), "water": rgb(70, 104, 118),
}


def jitter(c, p, amount=.06, f=.7):
    n = noise.noise(Vector(p) * f)
    return tuple(max(0, min(1, x * (1 + n * amount * 2))) for x in c)


def grime(c, p, base=0.0, height=2.2, k=.38):
    """Darker at the foot of a wall (splashes, dirt), fading up."""
    t = 1 - smooth((p.y - base) / height)
    return lerp(c, (c[0] * .45, c[1] * .42, c[2] * .38), t * k)


# ---------------------------------------------------------------- transforms (Roblox frame)
def T(x, y=0, z=0):
    return Matrix.Translation((x, y, z))


def Rx(a):
    return Matrix.Rotation(a, 4, "X")


def Ry(a):
    return Matrix.Rotation(a, 4, "Y")


def Rz(a):
    return Matrix.Rotation(a, 4, "Z")


def colour(col, p, face):
    return col(p, face) if callable(col) else col


def box(pc, m, size, col, cell=0.0, top=True, bottom=False):
    """A box of `size` round the transform m. Each face is its own grid (flat
    shading); `cell` > 0 subdivides big faces so the vertex colours can carry
    grime and variation. col(p_world, face_name) or a colour."""
    sx, sy, sz = size[0] / 2, size[1] / 2, size[2] / 2
    faces = {
        "px": (Vector((sx, 0, 0)), Vector((0, 0, -sz)), Vector((0, sy, 0))),
        "nx": (Vector((-sx, 0, 0)), Vector((0, 0, sz)), Vector((0, sy, 0))),
        "pz": (Vector((0, 0, sz)), Vector((sx, 0, 0)), Vector((0, sy, 0))),
        "nz": (Vector((0, 0, -sz)), Vector((-sx, 0, 0)), Vector((0, sy, 0))),
        "py": (Vector((0, sy, 0)), Vector((sx, 0, 0)), Vector((0, 0, -sz))),
        "ny": (Vector((0, -sy, 0)), Vector((sx, 0, 0)), Vector((0, 0, sz))),
    }
    for name, (c, u, v) in faces.items():
        if name == "py" and not top:
            continue
        if name == "ny" and not bottom:
            continue
        nu = max(1, int(round(u.length * 2 / cell))) if cell else 1
        nv = max(1, int(round(v.length * 2 / cell))) if cell else 1
        nu, nv = min(nu, 24), min(nv, 24)
        idx = []
        for j in range(nv + 1):
            row = []
            for i in range(nu + 1):
                lp = c + u * (2 * i / nu - 1) + v * (2 * j / nv - 1)
                wp = m @ lp
                row.append(pc.add(wp, colour(col, wp, name)))
            idx.append(row)
        for j in range(nv):
            for i in range(nu):
                pc.face(idx[j][i], idx[j][i + 1], idx[j + 1][i + 1], idx[j + 1][i])


def cyl(pc, m, r, h, col, sides=10, r2=None, cap=True):
    """A cylinder along y (base at 0, top at h) under transform m."""
    r2 = r if r2 is None else r2
    rings = []
    for y, rr in ((0, r), (h, r2)):
        rings.append([m @ Vector((math.cos(a) * rr, y, math.sin(a) * rr)) for a in [i / sides * math.tau for i in range(sides)]])
    loft(pc, rings, col if not callable(col) else (lambda p, k: col(p, k)), cap0=cap, cap1=cap)


def prism(pc, pts2d, m, depth, col):
    """An extruded polygon (x, y points) along z (-depth/2..depth/2) under m."""
    a = [m @ Vector((x, y, -depth / 2)) for x, y in pts2d]
    b = [m @ Vector((x, y, depth / 2)) for x, y in pts2d]
    loft(pc, [a, b], col)


# ---------------------------------------------------------------- the house kit
def tiled_roof(tiles, under, m, w, d, pitch=24, over=1.6, along="z", color=None, thick=.9, rib=1.3, course=1.5, tiles2=None):
    """Hub.roof(): two slopes from a ridge over a w (x) by d (z) body whose top
    is at m's origin, the slabs .9 thick centred on the slope line, an
    overhang `over`. Modelled: courses of round tiles (ribs down the slope,
    a step at each course), the ridge capped, rafter ends under the eaves,
    the gables closed by boarded triangles."""
    color = color or C["roofTile"]
    p = math.radians(pitch)
    span = d if along == "x" else w
    length = (w if along == "x" else d) + over * 2
    half = span / 2 + over
    rise = math.tan(p) * half
    slope = half / math.cos(p)
    rng = random.Random(int(w * 7 + d * 3))
    # local frame: s across the span (-half..half), L along the ridge
    def to(s, L, up):
        y = rise - abs(s) * math.tan(p) + up
        return m @ (Vector((s, y, L)) if along == "z" else Vector((L, y, s)))
    nrib = int(length / rib)
    for side in (-1, 1):
        tl = tiles2 if (tiles2 is not None and side > 0) else tiles
        ncourse = max(2, int(slope / course))
        for ci in range(ncourse):
            s0 = side * half * ci / ncourse
            s1 = side * half * (ci + 1) / ncourse
            for ri in range(nrib):
                L0 = -length / 2 + ri * rib
                L1 = L0 + rib
                tone = jitter(color, (ri * 3.1, ci * 1.7, side), .12, 1.3)
                tone = lerp(tone, rgb(30, 32, 34), .25 * (ri % 2))
                # a tile: a low arched strip whose lower edge lifts (the step)
                lift = .14 * course / 1.1
                pts = []
                for k in range(4):
                    u = k / 3  # (arched: 3 strips)
                    L = L0 + (L1 - L0) * u
                    arch = .12 * rib / .9 * math.sin(u * math.pi)
                    pts.append((L, arch))
                ring0 = [to(s0, L, thick / 2 + a) for L, a in pts]
                ring1 = [to(s1, L, thick / 2 + a + lift) for L, a in pts]
                idx0 = [tl.add(v, tone) for v in ring0]
                idx1 = [tl.add(v, lerp(tone, (0, 0, 0), .3)) for v in ring1]
                for k in range(3):
                    tl.face(idx0[k], idx0[k + 1], idx1[k + 1], idx1[k])
                # the lip under the step
                lo = [to(s1, pts[0][0], thick / 2), to(s1, pts[-1][0], thick / 2)]
                idx2 = [tl.add(v, rgb(24, 26, 28)) for v in lo]
                tl.face(idx1[0], idx1[3], idx2[1], idx2[0])
        # the slab under the tiles (its underside shows under the eaves)
        a = [to(0, -length / 2, -thick / 2), to(0, length / 2, -thick / 2), to(side * half, length / 2, -thick / 2), to(side * half, -length / 2, -thick / 2)]
        b = [to(0, -length / 2, thick / 2), to(0, length / 2, thick / 2), to(side * half, length / 2, thick / 2), to(side * half, -length / 2, thick / 2)]
        loft(under, [a, b], C["woodDark"])
        # rafter ends under the eave
        for ri in range(int(length / 1.3)):
            L = -length / 2 + .65 + ri * 1.3
            if abs(L) > length / 2 - .4:
                continue
            e0 = to(side * (half - 1.4), L, -thick / 2 - .05)
            e1 = to(side * (half - .05), L, -thick / 2 - .05)
            dv = (e1 - e0)
            mm = Matrix.Translation((e0 + e1) / 2) @ (dv.to_track_quat("Y", "Z").to_matrix().to_4x4())
            box(under, mm, (.32, dv.length, .32), lerp(C["wood"], C["woodDark"], .4))
    # ridge cap: a row of round caps
    for ri in range(int(length / (.8 * rib / .9)) + 1):
        L = -length / 2 + ri * .8 * rib / .9
        c = to(0, L, thick / 2 + .25)
        ellipsoid(tiles, c, (.55 * rib / .9, .35 * rib / .9, .45 * rib / .9), jitter(rgb(40, 44, 46), (L, 0, 0), .1), seg=6, rings=3)
    # gables: boarded triangles with a beam under
    for end in (-1, 1):
        Lg = end * ((w if along == "x" else d) / 2 - .3)
        tri = [to(-span / 2, Lg, -thick / 2), to(span / 2, Lg, -thick / 2), to(0, Lg, -thick / 2 - .02)]
        tri[2] = m @ (Vector((0, rise - .2, Lg)) if along == "z" else Vector((Lg, rise - .2, 0)))
        tri[0] = m @ (Vector((-span / 2, 0, Lg)) if along == "z" else Vector((Lg, 0, -span / 2)))
        tri[1] = m @ (Vector((span / 2, 0, Lg)) if along == "z" else Vector((Lg, 0, span / 2)))
        off = (Vector((0, 0, end * .3)) if along == "z" else Vector((end * .3, 0, 0)))
        back = [v - off for v in tri]
        loft(under, [back, tri], lambda q, k: lerp(C["woodDark"], C["wood"], .3 + .2 * math.sin(q.x * 3 + q.z * 3)))
    return rise


def wall_col(base):
    def f(p, face):
        c = jitter(base, p, .05, .35)
        return grime(c, p, 0, 2.6, .45)
    return f


def window(frame, glass, m, w=3.2, h=2.6):
    """A window set in the wall (m: its centre, facing +x): a dark recess, a
    frame, a wooden lattice (shōji grid)."""
    box(glass, m @ T(-.02, 0, 0), (.1, h, w), rgb(48, 44, 40))
    for y in (-h / 2, h / 2):
        box(frame, m @ T(.1, y, 0), (.25, .22, w + .4), C["woodDark"])
    for z in (-w / 2, w / 2):
        box(frame, m @ T(.1, 0, z), (.25, h + .2, .22), C["woodDark"])
    box(frame, m @ T(.12, -h / 2 - .2, 0), (.5, .16, w + .6), C["wood"])
    for k in range(1, 4):
        box(frame, m @ T(.07, 0, -w / 2 + w * k / 4), (.08, h, .08), C["woodLight"])
    box(frame, m @ T(.07, 0, 0), (.08, .08, w), C["woodLight"])


def paper_lantern(pc, cap, m, w=1.6, h=2.2, color=None):
    """A paper lantern: ribbed, bulging, a black cap and foot, centred at m."""
    color = color or C["lantern"]
    rings = []
    n = 9
    for j in range(n):
        v = j / (n - 1)
        y = -h / 2 + h * v
        r = (w / 2) * (.62 + .38 * math.sin(v * math.pi))
        rings.append([m @ Vector((math.cos(a) * r, y, math.sin(a) * r)) for a in [i / 14 * math.tau for i in range(14)]])
    loft(pc, rings, lambda p, k: lerp(color, rgb(250, 220, 160), .18 * (k % 2)))
    for y in (h / 2, -h / 2):
        cyl(cap, m @ T(0, y - .08, 0), w * .34, .18, C["black"], sides=10)


def door(frame, m, w=3.6, h=6.4, color=None):
    """A sliding wooden door with its frame and panels (m: centre of its foot, facing +x)."""
    color = color or C["woodDark"]
    box(frame, m @ T(0, h / 2, 0), (.16, h, w), color)
    for z in (-w / 4, w / 4):
        for y in (h * .3, h * .72):
            box(frame, m @ T(.1, y, z), (.06, h * .3, w * .36), lerp(color, C["wood"], .3))
    box(frame, m @ T(.12, h + .2, 0), (.35, .4, w + .8), C["wood"])
    for z in (-w / 2 - .2, w / 2 + .2):
        box(frame, m @ T(.12, h / 2, z), (.35, h + .4, .4), C["wood"])


def noren(cloth, m, color, n=3, w=1.1, h=2.2):
    """The split curtain over a door (m: its top centre, facing +x)."""
    for k in range(n):
        z = (k - (n - 1) / 2) * (w + .08)
        rows = []
        for j in range(6):
            v = j / 5
            sway = .05 * math.sin(v * 3 + k)
            rows.append([m @ Vector((sway, -h * v, z - w / 2)), m @ Vector((sway, -h * v, z + w / 2))])
        loft(cloth, rows, lambda p, kk: lerp(color, rgb(20, 20, 24), .15 * (kk / 6)), closed=False, cap0=False, cap1=False)
    box(cloth, m @ T(0, .1, 0), (.12, .12, n * (w + .08) + .4), C["woodDark"])


def house(kind, w, d, floors):
    """The repeated houses: origin at the centre of the foot, the street face
    to +x, the ridge along z. Walls w x 8*floors x d."""
    rng = random.Random(hash((kind, w, d, floors)) & 0xffff)
    h = 8 * floors
    base = {"Gable": C["plaster"], "Shop": C["plasterWarm"], "Back": C["plasterWarm"], "Uchiha": C["plaster"], "Flat": C["plasterGreen"]}[kind]
    walls = Piece("Walls", "Concrete", flat=True)
    timber = Piece("Timber", "Wood", flat=True)
    glass = Piece("Openings", "SmoothPlastic", flat=True)
    roofp = Piece("Tiles", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    cloth = Piece("Cloth", "Fabric", flat=True)
    lamp = Piece("Lantern", "Fabric")
    caps = Piece("LanternCap", "SmoothPlastic")
    I = Matrix.Identity(4)
    box(walls, T(0, h / 2, 0), (w, h, d), wall_col(base), cell=2.0)
    # a stone plinth and the timber frame: sills, floor bands, posts, braces
    box(timber, T(0, .5, 0), (w + .3, 1, d + .3), lambda p, f: grime(C["stoneDark"], p, 0, 1, .3))
    for fl in range(1, floors):
        box(timber, T(0, fl * 8, 0), (w + .3, .6, d + .3), C["wood"])
    box(timber, T(0, h - .25, 0), (w + .3, .5, d + .3), C["woodDark"])
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(timber, T(sx * w / 2, h / 2, sz * d / 2), (.9, h, .9), lambda p, f: grime(C["wood"], p, 0, 2, .4))
        for zz in (-d / 4, d / 4):
            box(timber, T(sx * (w / 2 + .05), h / 2, zz), (.3, h, .5), C["woodDark"])
    # windows on every face; the street face keeps the door's place
    for fl in range(floors):
        y = fl * 8 + 4.4
        for z in (-d / 4, d / 4):
            if fl == 0 and kind not in ("Back",) and abs(z) < 1:
                continue
            window(timber, glass, T(w / 2 + .06, y, z), 3.2, 2.6)
        window(timber, glass, T(-w / 2 - .06, y, d / 4) @ Ry(math.pi), 3.0, 2.4)
        window(timber, glass, T(-w / 2 - .06, y, -d / 4) @ Ry(math.pi), 3.0, 2.4)
        for x in (-w / 4, w / 4):
            window(timber, glass, T(x, y, d / 2 + .06) @ Ry(-math.pi / 2), 3.0, 2.4)
            window(timber, glass, T(x, y, -d / 2 - .06) @ Ry(math.pi / 2), 3.0, 2.4)
    if kind not in ("Back",):
        door(timber, T(w / 2 + .08, 0, 0))
        paper_lantern(lamp, caps, T(w / 2 + .9, 6, 2.6), 1.4, 1.9)
        box(timber, T(w / 2 + .5, 7.2, 2.6), (1.2, .2, .2), C["woodDark"])
    if kind == "Shop":
        noren(cloth, T(w / 2 + .3, 6.4, 0), C["roofBlue"])
    if kind == "Uchiha":
        box(timber, T(0, h + .2, 0), (w + .6, .4, d + .6), C["redDark"])
    pieces = [walls, timber, glass]
    if kind == "Flat":
        top = h + 1.0
        box(roofp, T(0, h + .5, 0), (w + 1.2, 1, d + 1.2), lambda p, f: jitter(C["roofDark"], p, .08, .5), cell=2.4)
        # the low decorative lip round the edge (no taller than .5: they run here)
        for sx, sz, lx, lz in ((0, 1, w + 1.6, .4), (0, -1, w + 1.6, .4), (1, 0, .4, d + 1.6), (-1, 0, .4, d + 1.6)):
            box(timber, T(sx * (w + 1.2) / 2, top + .2, sz * (d + 1.2) / 2), (lx, .4, lz), C["woodDark"])
        # gravel, a vent, a hatch on the roof: things a runner jumps over
        box(timber, T(-w / 4, top + .35, d / 5), (1.6, .7, 1.6), C["woodGrey"])
        box(timber, T(w / 5, top + .1, -d / 4), (2.4, .2, 2.0), C["wood"])
        pieces += [roofp]
    else:
        tiled_roof(roofp, under, T(0, h, 0), w, d, 24, 1.6, "z", {"Gable": C["roofBlue"], "Shop": C["roofTerra"], "Back": C["roofDark"], "Uchiha": C["roofDark"]}[kind])
        pieces += [roofp, under]
    if cloth.v:
        pieces.append(cloth)
    if lamp.v:
        pieces += [lamp, caps]
    return pieces


# ---------------------------------------------------------------- street furniture
def lantern_model():
    pc = Piece("Paper", "Fabric")
    cap = Piece("Cap", "SmoothPlastic", flat=True)
    paper_lantern(pc, cap, T(0, 0, 0), 1.6, 2.2)
    cyl(cap, T(0, 1.1, 0), .12, .5, C["iron"], sides=6)
    return [pc, cap]


def lamp_post():
    wood = Piece("Post", "Wood", flat=True)
    box(wood, T(0, 3.5, 0), (.6, 7, .6), lambda p, f: grime(jitter(C["woodDark"], p, .08, 2), p, 0, 1.5))
    box(wood, T(0, .25, 0), (1.0, .5, 1.0), C["stoneDark"])
    # the iron hook the lantern hangs from (its centre at y 7.6, on the post)
    box(wood, T(0, 7.1, 0), (.8, .2, .8), C["woodDark"])
    box(wood, T(0, 8.05, 0), (.1, 1.9, .1), C["iron"])
    box(wood, T(0, 9.0, 0), (.5, .12, .12), C["iron"])
    return [wood]


def stone_lantern():
    st = Piece("Stone", "Slate", flat=True)
    sc = lambda p, f: grime(jitter(C["stone"], p, .1, 1.5), p, 0, 1.6, .4)
    box(st, T(0, .3, 0), (2.6, .6, 2.6), sc)
    cyl(st, T(0, .6, 0), .55, 1.8, sc, sides=8)
    box(st, T(0, 2.7, 0), (2.0, .5, 2.0), sc)
    box(st, T(0, 3.8, 0), (1.6, 1.7, 1.6), sc)
    win = Piece("Light", "Neon", flat=True)
    for a in range(4):
        box(win, T(0, 3.8, 0) @ Ry(a * math.pi / 2) @ T(.81, 0, 0), (.04, .9, .8), rgb(255, 196, 120))
    # the roof: 3.6 wide at y 5.4, curved up at the corners
    rings = []
    for y, r, lift in ((5.0, 2.55, .25), (5.6, 1.4, 0), (6.1, .3, 0)):
        rings.append([Vector((math.cos(a) * r, y + lift * abs(math.cos(2 * a)), math.sin(a) * r)) for a in [i / 8 * math.tau + math.pi / 8 for i in range(8)]])
    loft(st, rings, lambda p, k: jitter(C["stoneDark"], p, .1, 1.5), tip1=Vector((0, 6.4, 0)))
    ellipsoid(st, (0, 6.5, 0), (.3, .3, .3), C["stoneDark"], seg=6, rings=4)
    return [st, win]


def bench():
    wd = Piece("Wood", "Wood", flat=True)
    for k in range(4):
        box(wd, T(0, 1.6 + .02 * (k % 2), -.9 + k * .6), (8, .25, .5), jitter(C["wood"], (k, 0, 0), .1))
    for x in (-3, 3):
        box(wd, T(x, .7, 0), (.5, 1.4, 2.0), C["woodDark"])
        box(wd, T(x, .3, 0), (.6, .2, 2.2), C["woodDark"])
    return [wd]


def crate():
    wd = Piece("Planks", "Wood", flat=True)
    for k in range(5):
        y = -2 + .8 * k + .4
        for f, m in (("px", T(2, y, 0)), ("nx", T(-2, y, 0))):
            box(wd, m, (.1, .74, 4), jitter(C["woodLight"], (k, 1, 0), .14))
        for m in (T(0, y, 2), T(0, y, -2)):
            box(wd, m, (4, .74, .1), jitter(C["woodLight"], (k, 2, 0), .14))
    box(wd, T(0, 1.95, 0), (4, .1, 4), C["woodLight"])
    box(wd, T(0, -1.95, 0), (4, .1, 4), C["woodDark"])
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(wd, T(sx * 1.9, 0, sz * 1.9), (.35, 4.1, .35), C["wood"])
    for sz in (-1, 1):
        mm = T(0, 0, sz * 2.06) @ Rz(math.atan2(4, 4))
        box(wd, mm, (5.4, .4, .12), C["wood"])
    return [wd]


def stump():
    wd = Piece("Bark", "Wood", flat=True)
    rings = []
    for y in (0, 2.5, 5):
        rings.append([Vector((math.cos(a) * (1.5 + .1 * math.sin(a * 7)) * (1.12 if y == 0 else 1), y, math.sin(a) * (1.5 + .1 * math.sin(a * 7)) * (1.12 if y == 0 else 1))) for a in [i / 16 * math.tau for i in range(16)]])
    loft(wd, rings, lambda p, k: jitter(C["bark"], p, .12, 3), cap1=False)
    top = Piece("Cut", "Wood")
    rr = [[Vector((math.cos(a) * r, 5.01, math.sin(a) * r)) for a in [i / 16 * math.tau for i in range(16)]] for r in (1.5, 1.0, .5)]
    loft(top, rr, lambda p, k: lerp(rgb(196, 160, 112), rgb(160, 120, 80), .5 + .5 * math.sin(math.hypot(p.x, p.z) * 14)), cap0=False, tip1=Vector((0, 5.01, 0)))
    # gashes of practice blows
    for k in range(3):
        box(wd, T(0, 2 + k * .9, 0) @ Ry(k * 1.3) @ T(1.55, 0, 0) @ Rx(.3), (.12, .1, .9), rgb(196, 160, 112))
    return [wd, top]


def fence():
    wd = Piece("Wood", "Wood", flat=True)
    col = lambda p, f: grime(jitter(C["wood"], p, .1, 2), p, 0, 1, .3)
    box(wd, T(0, 2.4, 0), (8, .5, .4), col)
    box(wd, T(0, 1.2, 0), (8, .35, .3), col)
    box(wd, T(-4, 1.5, 0), (.6, 3, .6), lambda p, f: grime(C["woodDark"], p, 0, 1, .3))
    ellipsoid(wd, (-4, 3.05, 0), (.32, .12, .32), C["woodDark"], seg=6, rings=3)
    return [wd]


def village_wall(height):
    """A segment of wall along z (10 long, 2 thick).
    (26/11, passe 3, DEV: « le mur extérieur vu de la forêt est un aplat beige ») It was one block of
    plaster with one band: from the forest, a beige sheet. Now a rampart: a footing of dressed stone
    courses, the plaster in panels between timber posts and two beams, aged (rain streaks under the
    coping, grime at the foot), rafter ends under a tiled two-slope coping. Both faces alike; one post
    per segment so the segments tile."""
    pl = Piece("Plaster", "Concrete", flat=True)
    st = Piece("Stone", "Slate", flat=True)
    tm = Piece("Timber", "Wood", flat=True)
    tiles = Piece("Coping", "Slate", flat=True)
    foot = 7.0

    def aged(p, face):
        c = jitter(C["plasterWarm"], p, .07, .3)
        # rain streaks: darker lines running down from the coping, stronger near the top
        streak = .5 + .5 * math.sin(p.z * 2.3 + 1.7 * math.sin(p.z * .7))
        t = smooth((p.y - foot) / max(1.0, height - foot))
        c = lerp(c, (c[0] * .6, c[1] * .58, c[2] * .55), (streak ** 3) * t * .8)
        return grime(c, p, mid, 2.4, .3)
    mid = foot + (height - foot) * .45
    box(pl, T(0, (mid + height) / 2, 0), (2, height - mid, 10), aged, cell=2.0)
    # below the plaster, dark weathered planks standing on the footing (seams every .8)
    box(tm, T(0, (foot + mid) / 2, 0), (2.05, mid - foot, 10), rgb(30, 24, 20))
    for k in range(12):
        c = lerp(rgb(58, 44, 34), rgb(86, 66, 48), ((k * 37) % 5) / 4)
        box(tm, T(0, (foot + mid) / 2, -5 + (k + .5) * 10 / 12), (2.2, mid - foot, 10 / 12 - .06), c)
    # the footing: four courses of stones, staggered, each stone its own tint, standing proud
    rnd = 0
    for row in range(4):
        y0 = row * (foot / 4)
        hgt = foot / 4
        z = -5.0 - (1.1 if row % 2 else 0.0)
        while z < 5.0:
            rnd += 1
            ln = 2.0 + .9 * ((rnd * 37) % 7) / 6
            z0, z1 = max(-5.0, z), min(5.0, z + ln)
            if z1 - z0 > .2:
                k = ((rnd * 53) % 11) / 10
                col = lerp(C["stone"], C["stoneDark"], .25 + .5 * k)
                box(st, T(0, y0 + hgt / 2, (z0 + z1) / 2), (2.6 - .06 * (row % 2), hgt - .1, z1 - z0 - .1),
                    lambda p, f, col=col: grime(jitter(col, p, .08, 1.1), p, 0, 1.6, .4))
            z += ln
    # mortar behind the stones
    box(st, T(0, foot / 2, 0), (2.45, foot, 10), lerp(C["stoneDark"], (.2, .2, .2), .4))
    # a sill on the footing
    box(tm, T(0, foot + .2, 0), (2.5, .4, 10), C["woodDark"])
    # timber: one post per segment (at its start) and two beams
    for zp in (-4.75, .25):
        box(tm, T(0, (mid + height) / 2, zp), (2.3, height - mid, .45), lambda p, f: jitter(C["woodDark"], p, .1, 1.2))
    for y in (mid, height - 1.6):
        box(tm, T(0, y, 0), (2.25, .45, 10), lambda p, f: jitter(C["woodDark"], p, .1, 1.2))
    # rafter ends under the coping
    for k in range(10):
        z = -4.5 + k
        for sx in (-1, 1):
            box(tm, T(sx * 1.35, height - .25, z), (.7, .3, .3), C["wood"])
    # the coping: a tiled two-slope roof with a ridge, overhanging both faces
    box(tiles, T(0, height + .15, 0), (3.2, .3, 10.02), C["woodDark"])
    for k in range(13):
        z = -5 + k * .8 + .4
        for sx in (-1, 1):
            box(tiles, T(sx * .9, height + .6, z) @ Rz(sx * -.38), (2.0, .26, .72), jitter(C["roofTile"], (k, sx, 0), .18, 1))
    box(tiles, T(0, height + 1.0, 0), (.7, .4, 10.02), rgb(40, 44, 46))
    return [pl, st, tm, tiles]


def ladder():
    wd = Piece("Wood", "Wood", flat=True)
    for x in (-.85, .85):
        box(wd, T(x, 0, 0), (.3, 16, .3), lambda p, f: jitter(C["woodLight"], p, .1, 1))
    for k in range(16):
        box(wd, T(0, -7.5 + k, 0), (1.7, .16, .2), C["woodLight"])
        box(wd, T(0, -7.5 + k, 0), (1.9, .1, .26), C["rope"]) if k % 4 == 0 else None
    return [wd]


def water_tank():
    """A wooden tank of radius 3, 5 high, on legs of 2: staves, iron hoops, a lid."""
    wd = Piece("Staves", "Wood", flat=True)
    ir = Piece("Hoops", "Metal")
    for x in (-2, 2):
        for z in (-2, 2):
            box(wd, T(x, 1, z), (.6, 2, .6), C["woodDark"])
    box(wd, T(0, 2.1, 0), (6.2, .3, .5), C["woodDark"])
    box(wd, T(0, 2.1, 0), (.5, .3, 6.2), C["woodDark"])
    n = 28
    for i in range(n):
        a = i / n * math.tau
        box(wd, T(math.cos(a) * 2.88, 4.5, math.sin(a) * 2.88) @ Ry(-a), (.26, 5, .66), jitter(C["woodLight"], (i, 0, 0), .15, 1.3))
    for y in (2.8, 4.5, 6.3):
        cyl(ir, T(0, y, 0), 3.06, .22, C["iron"], sides=24, cap=False)
    rings = [[Vector((math.cos(a) * r, y, math.sin(a) * r)) for a in [i / 16 * math.tau for i in range(16)]] for y, r in ((7.0, 3.1), (7.6, 1.6))]
    loft(wd, rings, C["woodDark"], tip1=Vector((0, 7.9, 0)))
    return [wd, ir]


def tree(variant):
    """(19/12, passe commune 5: « de vrais arbres, hauts et larges, avec des branches et des cimes
    où se poser ») Origin at the foot of the trunk, made for a 14-stud trunk (Server/Hub scales
    it by DressScale): a trunk that flares into buttress roots at its foot and leans a little,
    three or four strong limbs leaving it between 8 and 12 studs and reaching out, and a crown
    of faceted clumps in layers, dark under, lit on top, whose top is a broad, flattened cap at
    about y 19 (Server/Hub's Perch, where a leap lands: Hub.PERCH_TOP 19/14). Three kinds:
    1 a broad oak (wide, low cap), 2 a tall round one, 3 the forest's: taller, tiered
    foliage like the Forest of Death's (the anime's), its limbs carrying their own pads."""
    rng = random.Random(variant * 13 + 5)
    bark = Piece("Trunk", "Wood", flat=True)
    leaves = Piece("Leaves", "Grass", flat=True)
    lean = Vector((rng.uniform(-.9, .9), 0, rng.uniform(-.9, .9)))
    H = 14.0
    pts = [lean * (u * u) + Vector((rng.uniform(-.15, .15) * u, H * u, rng.uniform(-.15, .15) * u)) for u in [i / 10 for i in range(11)]]
    def bark_col(p, k=0):
        c = jitter(C["bark"], p, .16, 2.6)
        return lerp(c, (c[0] * .6, c[1] * .55, c[2] * .5), .5 * smooth((2.5 - p.y) / 2.5))
    tube(bark, pts, lambda k: 1.55 * (1 - .5 * k) + .12 + .55 * max(0, .2 - k) * 5, bark_col, sides=11)
    # buttress roots: out along the ground and down into it
    nroot = 6
    for k in range(nroot):
        a = k / nroot * math.tau + rng.uniform(0, .5)
        reach = rng.uniform(2.6, 3.4)
        tube(bark, [Vector((math.cos(a) * .7, 1.8, math.sin(a) * .7)), Vector((math.cos(a) * 1.9, .55, math.sin(a) * 1.9)),
                    Vector((math.cos(a) * reach, -.25, math.sin(a) * reach))],
             lambda kk: 1.0 * (1 - kk) ** 1.4 + .12, bark_col, sides=7)
    top = pts[-1]
    # the strong limbs, out and up, each ending in its own pad of leaves
    limbs = []
    nlimb = {1: 4, 2: 3, 3: 4}[variant]
    for k in range(nlimb):
        a = k / nlimb * math.tau + rng.uniform(-.3, .3)
        b0 = pts[6 + k % 3]
        out = rng.uniform(5.5, 7.0) * (1.15 if variant == 1 else 1)
        rise = rng.uniform(1.6, 2.8)
        mid = b0 + Vector((math.cos(a) * out * .55, rise * .45, math.sin(a) * out * .55))
        tip = b0 + Vector((math.cos(a) * out, rise, math.sin(a) * out))
        tube(bark, [b0, mid, tip], lambda kk: .7 * (1 - kk) + .16, bark_col, sides=7)
        # a twig fork near the tip
        side = a + rng.choice((-1, 1)) * .9
        tube(bark, [mid, mid + Vector((math.cos(side) * 2.2, 1.6, math.sin(side) * 2.2))], lambda kk: .28 * (1 - kk) + .06, bark_col, sides=5)
        limbs.append(tip)
    shades = (C["leafDark"], C["leaf"], C["leafLight"])
    def clump(cx, cy, cz, s, flat, tone_k, k):
        tone = shades[max(0, min(2, tone_k))]
        ellipsoid(leaves, (cx, cy, cz), (s, s * flat, s),
                  lambda p, kk, tone=tone: lerp(jitter(tone, p, .12, .9), C["leafDark"], .45 * smooth((16 - p.y) / 4.5)),
                  seg=9, rings=5, bump=lambda d, k=k: .32 * noise.noise(d * 2.1 + Vector((k, k * .37, 1))))
    n = 0
    # pads on the limbs' tips
    for t in limbs:
        clump(t.x, t.y + .9, t.z, rng.uniform(2.4, 3.0), .5, 1, n); n += 1
        if variant == 3:
            clump(t.x * .9, t.y - 1.0, t.z * .9, rng.uniform(2.0, 2.6), .5, 0, n); n += 1
    # the crown in layers: under (dark), middle, and the cap (lit, flattened, its top ~19)
    # (open: the limbs show between the pads, the light goes through)
    layers = {1: ((15.6, 3.6, 5, 2.6), (17.4, 1.8, 3, 2.8)),
              2: ((15.8, 3.0, 4, 2.6), (17.6, 1.6, 3, 2.6)),
              3: ((15.2, 3.4, 5, 2.4), (17.4, 1.7, 3, 2.6))}[variant]
    for li, (y, r, count, size) in enumerate(layers):
        for k in range(count):
            a = k / count * math.tau + rng.uniform(-.25, .25) + li * .4
            rr = r * rng.uniform(.75, 1.05)
            clump(top.x + math.cos(a) * rr, y + rng.uniform(-.5, .5), top.z + math.sin(a) * rr,
                  size * rng.uniform(.9, 1.15), .6 if li < 2 else .5, li, n); n += 1
    # the cap's middle: broad and flat, the perch
    clump(top.x, 18.0, top.z, {1: 3.8, 2: 3.2, 3: 3.4}[variant], .36, 2, n)
    return [bark, leaves]


def training_post():
    """(19/12, passe 5, HUB_DRESS TrainingPost) A master's training post: origin at its foot,
    facing +z. A log 1.6 across and 6 high (its top cut, rings showing), set in a ring of
    stones; three pegs in front of it (y 5.1, 4.55, 2.0); straw bound round it at y 2.6-4.2 with
    rope; nicks of strikes in the wood and a kunai stuck in the straw."""
    rng = random.Random(19)
    wood_ = Piece("Log", "Wood", flat=True)
    straw = Piece("Straw", "Fabric", flat=True)
    rope = Piece("Rope", "Fabric", flat=True)
    stone = Piece("Stones", "Slate", flat=True)
    iron = Piece("Kunai", "Metal", flat=True)
    def wood_col(p, f=None):
        c = jitter(C["woodLight"], p, .14, 2.2)
        return lerp(c, C["woodDark"], .35 * smooth((1.2 - p.y) / 1.2))
    cyl(wood_, T(0, 0, 0), .8, 6, wood_col, sides=12)
    cyl(wood_, T(0, 6, 0), .74, .06, C["paper"], sides=12)                  # the cut top, pale
    # (24/12, ANIMATEUR: with its bar straight through it, it read as a cross) three pegs to
    # strike and to parry, as on a wooden dummy: each at its height and its angle, all in front
    for y, turn, long in ((5.1, -34, 1.9), (4.55, 30, 1.9), (2.0, -6, 1.5)):
        peg = T(0, y, 0) @ Ry(math.radians(turn)) @ Rx(math.radians(90))
        cyl(wood_, peg, .3, .78 + long, wood_col, sides=8, r2=.2)
        cyl(wood_, peg @ T(0, .78 + long, 0), .19, .03, C["paper"], sides=8)  # its cut end
    for k in range(5):                                                       # nicks of strikes
        y = 1.2 + k * .5
        a = rng.uniform(-.6, .6)
        box(wood_, T(math.sin(a) * .79, y, math.cos(a) * .79) @ Ry(a), (.5, .05, .06), C["woodDark"])
    straw_c = rgb(204, 176, 112)
    cyl(straw, T(0, 2.4, 0), 1.0, 1.9, lambda p, f: jitter(straw_c, p, .2, 5), sides=14)
    for k in range(16):                                                      # loose stalks
        a = k / 16 * math.tau
        box(straw, T(math.cos(a) * 1.02, 3.4 + rng.uniform(-.6, .6), math.sin(a) * 1.02) @ Ry(-a) @ Rz(rng.uniform(-.3, .3)),
            (.05, rng.uniform(.6, 1.1), .05), straw_c)
    for y in (2.75, 3.4, 4.05):
        cyl(rope, T(0, y, 0), 1.05, .12, C["rope"], sides=14)
    for k in range(9):                                                       # the stones round its foot
        a = k / 9 * math.tau + rng.uniform(0, .3)
        box(stone, T(math.cos(a) * 1.35, .15, math.sin(a) * 1.35) @ Ry(rng.uniform(0, 3)), (rng.uniform(.6, .9), .45, rng.uniform(.5, .8)),
            lambda p, f: jitter(C["stoneDark"], p, .12, 1.5))
    # a kunai stuck in the straw (front, +z)
    m = T(.35, 3.3, 1.0) @ Rx(math.radians(-70))
    box(iron, m @ T(0, .45, 0), (.14, .9, .04), C["iron"])
    box(iron, m @ T(0, -.25, 0), (.08, .5, .08), C["black"])
    cyl(iron, m @ T(0, -.55, 0), .12, .06, C["iron"], sides=8)
    return [wood_, straw, rope, stone, iron]


# ---------------------------------------------------------------- unique pieces (Hub.luau coordinates, origin = HubMap.Origin)
def wood(p, f=None, base=None):
    return grime(jitter(base or C["wood"], p, .1, 1.4), p, 0, 1.8, .35)


def konoha_gate():
    """Piers, feet, beam, roof, the two open doors. GatePlate (y 38, z 202.7,
    14 x 4.2) stays a Part: its place in front of the beam is left free."""
    red = Piece("Lacquer", "Wood", flat=True)
    stone = Piece("Stone", "Slate", flat=True)
    doors = Piece("Doors", "Wood", flat=True)
    iron = Piece("Iron", "Metal", flat=True)
    tiles_a = Piece("TilesN", "Slate", flat=True)
    tiles_b = Piece("TilesS", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    rc = lambda p, f: grime(jitter(C["red"], p, .06, .6), p, 0, 4, .45)
    for x in (-21, 21):
        box(red, T(x, 22, 206), (6, 44, 6), rc, cell=3)
        box(stone, T(x, 1.5, 206), (7.4, 3, 7.4), lambda p, f: grime(jitter(C["stone"], p, .12, 1), p, 0, 1.5, .4))
        box(stone, T(x, 3.3, 206), (6.6, .6, 6.6), C["stoneDark"])
        for y in (14, 30):
            box(iron, T(x, y, 206), (6.3, .7, 6.3), C["iron"])
        # bracket arms (masugumi) under the beam
        for sz in (-1, 1):
            box(red, T(x, 39, 206 + sz * 3.6), (2, 1.2, 1.4), C["redDark"])
            box(red, T(x, 40.2, 206 + sz * 4.4), (3, 1.0, 1.2), C["redDark"])
    box(red, T(0, 42.5, 206), (54, 5, 6), rc, cell=3)
    box(red, T(0, 37.2, 206), (44, 1.4, 4.4), C["redDark"])
    for x in (-14, 14):
        box(red, T(x, 38.4, 206), (1.2, 1.2, 4.8), C["redDark"])
    box(stone, T(0, 45.4, 206), (60, .6, 10), C["woodDark"])
    tiled_roof(tiles_a, under, T(0, 45.6, 206), 54, 6.5, 16, 3.0, "x", C["roofTile"], thick=.8, rib=1.6, course=1.6, tiles2=tiles_b)
    for side in (-1, 1):
        hinge = T(side * 18, 19, 206)
        dc = lambda p, f: jitter(C["green"], p, .08, .8)
        box(doors, hinge @ T(0, 0, -9), (1.4, 36, 18), dc, cell=3)
        for y in (-14, -8, 0, 8, 14):
            box(iron, hinge @ T(0, y, -9), (1.6, .8, 18.2), C["woodDark"])
        for zz in range(6):
            for y in (-8, 8):
                ellipsoid(iron, (side * 18 + (.85 if side < 0 else -.85), 19 + y, 206 - 1.5 - zz * 3), (.25, .25, .25), C["iron"], seg=5, rings=3)
    return [red, stone, doors, iron, tiles_a, tiles_b, under]


def gate_booth():
    wdp = Piece("Wood", "Wood", flat=True)
    tiles = Piece("Tiles", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    cloth = Piece("Cloth", "Fabric", flat=True)
    box(wdp, T(34, 1.7, 188), (10, 3.4, 4), lambda p, f: wood(p, f, C["wood"]), cell=1.5)
    box(wdp, T(34, 3.55, 188), (10.6, .3, 4.6), C["woodDark"])
    for k in range(9):
        box(wdp, T(29.5 + k * 1.1, 1.7, 185.95), (.12, 3.0, .1), C["woodDark"])
    for x in (29.5, 38.5):
        box(wdp, T(x, 4.5, 190), (.8, 9, .8), lambda p, f: wood(p, f, C["woodDark"]))
        box(wdp, T(x, 4.5, 186.2), (.6, 9, .6), C["woodDark"])
    tiled_roof(tiles, under, T(34, 8.8, 189), 10, 5, 14, 1.2, "x", C["roofTile"], thick=.6)
    box(wdp, T(34, 8.4, 189), (11, .4, 6), C["woodDark"])
    # papers and a ledger on the counter, a stool behind
    box(cloth, T(32, 3.75, 188.6), (1.4, .1, 1), C["paper"])
    box(cloth, T(35.5, 3.8, 188.4), (1, .2, .8), rgb(120, 52, 40))
    box(wdp, T(35, .9, 190.5), (1.2, 1.8, 1.2), C["woodLight"])
    return [wdp, tiles, under, cloth]


def ichiraku():
    """Kitchen, counter, 5 stools, posts, the sloping awning, the noren. The
    IchirakuSign (x -19.1, y 9.6, 12 long) stays a Part, its place free."""
    walls = Piece("Walls", "Concrete", flat=True)
    wdp = Piece("Wood", "Wood", flat=True)
    cloth = Piece("Noren", "Fabric", flat=True)
    red = Piece("Stools", "SmoothPlastic")
    tiles = Piece("Awning", "Slate", flat=True)
    lamp = Piece("Lanterns", "Fabric")
    caps = Piece("Caps", "SmoothPlastic", flat=True)
    steel = Piece("Kitchen", "Metal", flat=True)
    box(walls, T(-37, 4.5, 110), (10, 9, 22), wall_col(C["plasterWarm"]), cell=2)
    for z in (99, 121):
        box(wdp, T(-37, 4.5, z), (10.4, 9, .7), C["woodDark"])
    box(wdp, T(-37, 8.8, 110), (10.6, .5, 22.6), C["woodDark"])
    box(wdp, T(-24, 1.7, 110), (2.6, 3.4, 20), lambda p, f: wood(p, f, C["woodLight"]), cell=1.5)
    for k in range(10):
        box(wdp, T(-22.66, 1.7, 100.6 + k * 2), (.1, 3.2, .14), C["wood"])
    box(wdp, T(-24, 3.6, 110), (3.4, .4, 20.6), C["wood"])
    # the kitchen behind the counter: pots, a steam hood, shelves, bowls
    box(steel, T(-30.5, 3.0, 110), (2.4, 1.2, 16), rgb(120, 124, 128))
    for z in (104, 108, 112):
        cyl(steel, T(-30.5, 3.6, z), .9, 1.4, rgb(150, 154, 160), sides=12)
    box(steel, T(-31.5, 7.6, 110), (3, .4, 12), rgb(90, 92, 96))
    for z in range(102, 119, 2):
        cyl(red, T(-24.2, 3.8, z + .5), .35, .28, C["cloth"], sides=8, r2=.45)
    for y in (5.6, 7.0):
        box(wdp, T(-31.9, y, 110), (.8, .15, 14), C["woodDark"])
    for k in range(5):
        z = 102 + k * 4
        cyl(red, T(-21, 1.8, z), .82, .38, C["red"], sides=14)
        cyl(red, T(-21, 0, z), .16, 1.8, C["iron"], sides=6)
        cyl(red, T(-21, 0, z), .6, .08, C["iron"], sides=10)
    for z in (100, 120):
        box(wdp, T(-19.5, 4.5, z), (.8, 9, .8), lambda p, f: wood(p, f, C["woodDark"]))
    m = T(-30, 9.6, 110) @ Rz(math.radians(-8))
    box(wdp, m @ T(0, -.3, 0), (24, .3, 26), C["woodDark"])
    for k in range(13):
        box(wdp, m @ T(0, -.6, -12 + k * 2), (24, .3, .3), C["wood"])
    for k in range(27):
        z = -13 + k
        box(tiles, m @ T(0, .15, z + .5), (24, .3 + .1 * (k % 2), .95), jitter(C["roofTerra"], (k, 0, 0), .12, 1))
    for k in range(-4, 5):
        rows = []
        for j in range(6):
            v = j / 5
            rows.append([Vector((-19.3 + .04 * math.sin(v * 3 + k), 8.8 - 2.4 * v, 110 + k * 2.2 - 1)), Vector((-19.3 + .04 * math.sin(v * 3 + k), 8.8 - 2.4 * v, 110 + k * 2.2 + 1))])
        loft(cloth, rows, lerp(C["cloth"], rgb(196, 188, 172), .4 if k % 2 else 0), closed=False, cap0=False, cap1=False)
        box(cloth, T(-19.3, 7.2, 110 + k * 2.2), (.1, .8, 1.6), rgb(150, 40, 32))
    for z in (99.4, 120.6):
        paper_lantern(lamp, caps, T(-18.6, 7, z), 1.6, 2.2)
    return [walls, wdp, cloth, red, tiles, lamp, caps, steel]




def seal_statue(stat, sleeves, base):
    """The reference's statue (the preliminaries' hall): enormous. Two arms in
    dark patterned sleeves lie along the back wall, from the side walls to the
    middle, and the two hands rise there joined in the seal: palms pressed,
    index and middle fingers straight up together, the other fingers curled
    round the other hand, the thumbs crossed. ~100 wide, ~28 high."""
    B = Vector(base)
    TEAL, TEAL_D = rgb(52, 88, 92), rgb(30, 54, 58)
    def sleeve_col(p, k):
        # rows of round studs (the quilted pattern of the reference)
        u = (p.x % 2.4) / 2.4
        v = (math.atan2(p.y - 5.2, p.z - B.z) % (math.pi / 6)) / (math.pi / 6)
        dot = math.exp(-(((u - .5) / .18) ** 2 + ((v - .5) / .22) ** 2))
        return lerp(lerp(TEAL, TEAL_D, .4 + .3 * noise.noise(p * .2)), rgb(14, 26, 30), dot * .85)
    for side in (-1, 1):
        pts = [B + Vector((side * x, 5.2 + .6 * math.sin(x * .08), 0)) for x in (54, 42, 30, 20, 11)]
        tube(sleeves, pts, lambda k: 5.0 * (1 - .12 * k) + .5 * math.sin(k * 11), sleeve_col, sides=18)
        cyl(sleeves, T(side * 10, 5.2, B.z) @ Rz(math.pi / 2), 4.6, .9, TEAL_D, sides=18)
    sk = lambda p, k=0: jitter(lerp(rgb(184, 160, 118), rgb(150, 126, 92), .3 + .4 * smooth((8 - p.y) / 6)), p, .05, .3)
    sd = lambda p, k=0: lerp(sk(p), rgb(104, 84, 60), .45)
    for side in (-1, 1):
        # the wrist out of the sleeve, turning up
        tube(stat, [B + Vector((side * 10.5, 5.2, 0)), B + Vector((side * 6.5, 6.4, 0)), B + Vector((side * 3.4, 9.5, 0))], lambda k: 3.4 - .5 * k, sk, sides=14)
        # the palm, upright, its inside against the other one
        pc = B + Vector((side * 1.9, 14.0, 0))
        rings = []
        for j in range(8):
            v = j / 7
            y = -5.0 + 10 * v
            w = 4.1 * (1 - .12 * (2 * v - 1) ** 4)
            t_ = 1.85 * (1 - .15 * v)
            rings.append([pc + Vector((math.cos(a) * t_, y, math.sin(a) * w)) for a in [i / 14 * math.tau for i in range(14)]])
        loft(stat, rings, sk)
        # index and middle fingers straight up, the two hands' fingers together
        for fz, L in ((-1.25, 12.0), (1.25, 12.8)):
            root = pc + Vector((-side * 1.05, 4.6, fz * .85))
            # the fingers pressed together, the bundle tapering to one point
            seg = [root + Vector((side * .25 * u, L * u, -fz * .35 * u)) for u in (0, .36, .66, 1.0)]
            tube(stat, seg, lambda k: 1.35 - .2 * k + .1 * math.sin(k * math.pi * 3), sk, sides=12)
            ellipsoid(stat, seg[-1], (1.15, 1.05, 1.15), sk, seg=12, rings=7)
            for kk in (1, 2):
                box(stat, T(*(seg[kk] + Vector((side * 1.2, 0, 0)))), (.15, .12, 1.6), rgb(120, 98, 70))
        # ring and little fingers curled over the back of the other hand
        for fz in (-2.6, -.2):
            root = pc + Vector((-side * .3, 4.2, fz - .6))
            arc = [root, root + Vector((-side * 2.6, 1.6, .2)), root + Vector((-side * 5.2, .4, .3)), root + Vector((-side * 5.6, -2.6, .4))]
            tube(stat, arc, lambda k: 1.25 - .15 * k, sk, sides=11)
            ellipsoid(stat, arc[-1], (1.0, 1.0, 1.0), sk, seg=10, rings=6)
        # the thumbs, crossed over the front
        th0 = pc + Vector((side * .4, -2.6, 3.6))
        th = [th0, th0 + Vector((-side * 1.6, 2.0, 1.6)), th0 + Vector((-side * 4.0, 3.2 + (.9 if side > 0 else 0), 2.0 + (.6 if side > 0 else 0)))]
        tube(stat, th, lambda k: 1.5 - .25 * k, sk, sides=12)
        ellipsoid(stat, th[-1], (1.15, 1.1, 1.15), sk, seg=10, rings=6)
        for j in range(4):
            ellipsoid(stat, pc + Vector((side * 1.75, 4.2, -2.7 + j * 1.8)), (.7, .8, .8), sd, seg=8, rings=5)
    # a low step of stone under the hands
    box(stat, T(B.x, .9, B.z), (14, 1.8, 12), lambda p, f: jitter(rgb(140, 136, 124), p, .08, .5))


def back_windows(glass, frame):
    """The tall windows of the back wall behind the statue (night blue
    panes in dark frames), on the wall's inner face (z -120.9)."""
    for x, w, y0, h in ((-34, 18, 12, 14), (-12, 18, 8, 20), (12, 18, 8, 20), (34, 18, 12, 14)):
        box(glass, T(x, y0 + h / 2, -120.92), (w, h, .1), lambda p, f: lerp(rgb(46, 66, 120), rgb(84, 110, 170), smooth((p.y - y0) / h) * .6 + .2 * noise.noise(p * .3)))
        for xx in (x - w / 2, x + w / 2, x):
            box(frame, T(xx, y0 + h / 2, -120.8), (.9, h + .9, .4), rgb(46, 40, 36))
        for yy in (y0, y0 + h, y0 + h / 2):
            box(frame, T(x, yy, -120.8), (w + .9, .9, .4), rgb(46, 40, 36))

# the hall's inner pillars (Server/Hub HallPillar: x +/-43.6, these z, 2.5 across)
HALL_PILLARS_Z = (-40, -58, -76, -94, -112)


def statue_hands(stat, base):
    """Two forearms and two hands in the seal, from `base` (the top of the
    pedestal, centre). About 9 wide, 29 high. Facing +z."""
    sc = lambda p, k=0: jitter(rgb(170, 164, 154), p, .06, .5)
    sd = lambda p, k=0: jitter(rgb(140, 134, 124), p, .06, .5)
    B = Vector(base)
    wrist_y = 15.0
    for side in (-1, 1):
        # the forearm from a carved sleeve on the pedestal up to the wrist
        a0 = B + Vector((side * 4.6, 0, 0))
        a1 = B + Vector((side * 1.25, wrist_y, 0))
        arm = [a0 + (a1 - a0) * t for t in (0, .25, .55, .8, 1.0)]
        tube(stat, arm, lambda k: 2.15 - .65 * k, sc, sides=14)
        sl = [a0 + (a1 - a0) * t for t in (0, .14, .3)]
        tube(stat, sl, lambda k: 2.9 - .2 * k + .25 * math.sin(k * 7), sd, sides=14)
        # the palm: a thick rounded slab, upright, its inside facing the other hand
        hand0 = len(stat.v)
        pc = B + Vector((side * 1.1, wrist_y + 2.4, 0))
        rings = []
        for j in range(7):
            v = j / 6
            y = -2.6 + 5.2 * v
            w = 2.3 * (1 - .15 * (2 * v - 1) ** 4)
            t_ = 1.05 * (1 - .2 * v)
            ring = []
            for i in range(12):
                a = i / 12 * math.tau
                ring.append(pc + Vector((math.cos(a) * t_, y, math.sin(a) * w)))
            rings.append(ring)
        loft(stat, rings, sc)
        # index and middle fingers, straight up, side by side (z), three phalanges
        for fz, L in ((-.85, 6.4), (.85, 6.8)):
            root = pc + Vector((-side * .25, 2.5, fz))
            pts = [root + Vector((0, L * u, 0)) for u in (0, .38, .68, 1.0)]
            tube(stat, pts, lambda k: .78 - .14 * k + .06 * math.sin(k * math.pi * 3), sc, sides=10)
            ellipsoid(stat, pts[-1], (.66, .6, .66), sc, seg=10, rings=6)
        # ring and little fingers: over the top of the other hand's back, curled down
        for j, fz in enumerate((-1.2, .2)):
            root = pc + Vector((-side * .2, 2.2, fz - .5))
            pts = [root, root + Vector((-side * 1.6, .9, .1)), root + Vector((-side * 3.0, .2, .2)), root + Vector((-side * 3.3, -1.5, .25))]
            tube(stat, pts, lambda k: .72 - .1 * k, sc, sides=9)
            ellipsoid(stat, pts[-1], (.6, .6, .6), sc, seg=8, rings=5)
        # the thumb: from the heel of the palm, across the front of the other
        th0 = pc + Vector((side * .2, -1.4, 2.0))
        pts = [th0, th0 + Vector((-side * .8, 1.1, .9)), th0 + Vector((-side * 2.2, 1.8 + (.5 if side > 0 else 0), 1.2 + (.35 if side > 0 else 0)))]
        tube(stat, pts, lambda k: .85 - .15 * k, sc, sides=10)
        ellipsoid(stat, pts[-1], (.68, .62, .68), sc, seg=8, rings=5)
        # the knuckles on the back of the hand
        for j in range(4):
            ellipsoid(stat, pc + Vector((side * .95, 2.2, -1.5 + j * 1.0)), (.4, .45, .45), sd, seg=8, rings=5)
        # the hands big enough to read from the door: scaled up round the wrists
        wc = B + Vector((0, wrist_y, 0))
        stat.v[hand0:] = [wc + (v - wc) * 1.4 for v in stat.v[hand0:]]

def exam_hall():
    """The hall without HallFloor, HallPlate, HallLight."""
    walls = Piece("Walls", "Concrete", flat=True)
    wdp = Piece("Timber", "Wood", flat=True)
    red = Piece("Lacquer", "Wood", flat=True)
    tiles_a = Piece("TilesW", "Slate", flat=True)
    tiles_b = Piece("TilesE", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    cloth = Piece("Banners", "Fabric", flat=True)
    stat = Piece("Statue", "Concrete", flat=True)
    glass = Piece("Openings", "SmoothPlastic", flat=True)
    H = 30
    wc = wall_col(C["plaster"])
    box(walls, T(-56, H / 2, -72), (2, H, 100), wc, cell=3)
    box(walls, T(56, H / 2, -72), (2, H, 100), wc, cell=3)
    box(walls, T(0, H / 2, -122), (114, H, 2), wc, cell=3)
    box(walls, T(-32.5, H / 2, -22), (47, H, 2), wc, cell=3)
    box(walls, T(32.5, H / 2, -22), (47, H, 2), wc, cell=3)
    box(walls, T(0, 14 + (H - 14) / 2, -22), (18, H - 14, 2), wc, cell=3)
    for x in (-10, 10):
        box(red, T(x, 7, -22), (2, 14, 3), lambda p, f: grime(C["red"], p, 0, 2, .4))
    box(red, T(0, 15, -21.4), (24, 2, 3.4), C["red"])
    box(red, T(0, 16.4, -21.0), (26, .6, 3.0), C["redDark"])
    # bands and sills round the hall
    for y in (1, 12, H - .5):
        for (x, z, sx, sz) in ((-56, -72, 2.3, 100.3), (56, -72, 2.3, 100.3), (0, -122, 114.3, 2.3)):
            box(wdp, T(x, y, z), (sx, .8 if y > 1 else 2, sz), C["woodDark"] if y > 1 else C["stoneDark"])
        for x in (-32.5, 32.5):
            box(wdp, T(x, y, -22), (47.3, .8 if y > 1 else 2, 2.3), C["woodDark"] if y > 1 else C["stoneDark"])
    for z in range(-34, -113, -13):
        for x in (-57.2, 57.2):
            box(wdp, T(x, H / 2, z), (1.4, H, 1.4), lambda p, f: wood(p, f, C["wood"]))
            window(wdp, glass, T(x, 20, z + 6.5) @ Ry(0 if x > 0 else math.pi), 4, 5)
    for x in range(-48, 49, 16):
        if abs(x) > 12:
            box(wdp, T(x, H / 2, -20.8), (1.4, H, 1.4), lambda p, f: wood(p, f, C["wood"]))
    tiled_roof(tiles_a, under, T(0, H, -72), 114, 102, 22, 4, "z", C["roofTile"], thick=.9, rib=2.8, course=3.2, tiles2=tiles_b)
    for side in (-1, 1):
        bx = side * 50
        box(wdp, T(bx, 12, -69), (10, 1, 90), lambda p, f: jitter(C["woodLight"], p, .1, .8), cell=3)
        for k in range(30):
            box(wdp, T(bx, 12.52, -113 + k * 3), (10, .04, .1), C["woodDark"])
        box(wdp, T(side * 44.7, 15.3, -74), (.6, .4, 80), C["woodDark"])
        box(wdp, T(side * 44.7, 13.5, -74), (.4, .3, 80), C["woodDark"])
        for z in range(-112, -35, 10):
            box(wdp, T(side * 44.7, 14, z), (.9, 4, .9), C["woodDark"])
        for z in range(-112, -35, 3):
            box(wdp, T(side * 44.7, 14.4, z), (.2, 1.4, .2), C["wood"])
        for k in range(12):
            y = 12 * (k + 1) / 12
            box(wdp, T(bx, 11, -36 - 0) @ T(0, 0, 0), (.1, .1, .1), C["wood"]) if False else None
        for step in range(1, 13):
            x = side * (30 + (step - 1) * 1.25)
            box(wdp, T(x, step / 2, -27.5), (1.3, step, 6), lambda p, f: wood(p, f, C["woodLight"]))
            box(wdp, T(x, step + .03, -27.5), (1.32, .06, 6.05), C["woodDark"])
        for z in range(-110, -33, 19):
            col = C["red"] if (z // 19) % 2 == 0 else rgb(46, 64, 96)
            rows = [[Vector((side * 54.8, 25 - 14 * v, z - 2.5)), Vector((side * 54.8, 25 - 14 * v, z + 2.5))] for v in [j / 6 for j in range(7)]]
            loft(cloth, rows, lambda p, k, col=col: lerp(col, rgb(20, 20, 24), .12 * (k % 2)), closed=False, cap0=False, cap1=False)
            box(cloth, T(side * 54.75, 25.2, z), (.3, .3, 5.6), C["woodDark"])
            box(cloth, T(side * 54.7, 18, z), (.12, 2.2, 2.2), rgb(214, 196, 150))
    # the hand-sign statue (François 14/11: « deux colonnes surmontées d'une
    # forme ronde et lisse […] il faut des mains nettes, avec les doigts du
    # signe bien visibles »): two sleeved forearms rising to two hands pressed
    # palm to palm in the seal, index and middle fingers of both hands straight
    # up together, the other fingers wrapped over the back of the other hand,
    # the thumbs crossed in front. It faces the door (+z).
    sleeves = Piece("Sleeves", "Fabric", flat=True)
    seal_statue(stat, sleeves, Vector((0, 0, -113)))
    back_windows(glass, wdp)
    # (François 14/11: « l'intérieur de la salle est très vide ») a plank
    # floor laid over HallFloor (its top at .4), pillars along the balconies'
    # edge (Server/Hub's HallPillar parts, solid), more banners, lanterns.
    # the floor of the reference: big pale stone tiles, dark joints, cracks,
    # a round slab before the statue (laid over HallFloor, its top at .4)
    floor = Piece("Tiles", "Slate", flat=True)
    rngf = random.Random(21)
    TILE = 6.0
    nx, nz = int(110 / TILE), int(98 / TILE)
    for i in range(nx):
        for k in range(nz):
            x = -55 + (i + .5) * 110 / nx
            z = -121 + (k + .5) * 98 / nz
            tone = jitter(lerp(rgb(170, 178, 152), rgb(150, 160, 136), rngf.random() * .7), (x, z, 0), .05, .2)
            box(floor, T(x, .45, z), (110 / nx - .22, .1, 98 / nz - .22), tone)
    box(floor, T(0, .41, -72), (110, .02, 98), rgb(70, 74, 64))
    for k in range(9):
        x0, z0 = rngf.uniform(-40, 40), rngf.uniform(-104, -36)
        pts = [Vector((x0, 0, z0))]
        d = Vector((rngf.uniform(-1, 1), 0, rngf.uniform(-1, 1))).normalized()
        for _ in range(7):
            d = (d + Vector((rngf.uniform(-.7, .7), 0, rngf.uniform(-.7, .7)))).normalized()
            pts.append(pts[-1] + d * rngf.uniform(1.5, 3.5))
        for a0, a1 in zip(pts, pts[1:]):
            dv = a1 - a0
            box(floor, T((a0.x + a1.x) / 2, .51, (a0.z + a1.z) / 2) @ Ry(-math.atan2(dv.z, dv.x)), (dv.length + .1, .02, .14), rgb(84, 88, 76))
    ring = [Vector((math.cos(a) * 10, .52, -100 + math.sin(a) * 7)) for a in [i / 40 * math.tau for i in range(40)]]
    loft(floor, [ring, [Vector((v.x, .62, v.z)) for v in ring]], rgb(176, 168, 140), cap1=True)
    pill = Piece("Pillars", "Wood", flat=True)
    for side in (-1, 1):
        for z in HALL_PILLARS_Z:
            x = side * 43.6
            cyl(pill, T(x, .4, z), 1.25, 29.2, lambda q, k: grime(jitter(C["red"], q, .05, .5), q, 0, 3, .4), sides=12)
            box(pill, T(x, .9, z), (3.2, 1.0, 3.2), C["stoneDark"])
            box(pill, T(x, 28.6, z), (3.4, .9, 3.4), C["woodDark"])
            box(pill, T(x, 29.3, z), (1.4, .7, 6.0), C["redDark"])
            box(pill, T(x, 12.2, z), (2.9, .6, 2.9), C["woodDark"])
    # more banners: tall ones hanging from the roof beams over the floor, and
    # big ones on the north wall behind the statue
    for k, x in enumerate((-30, -15, 15, 30)):
        for z in (-48, -98):
            col = C["red"] if (k + (z == -98)) % 2 == 0 else rgb(46, 64, 96)
            rows = [[Vector((x - 2.2, 29 - 16 * v, z + .15 * math.sin(v * 3 + k))), Vector((x + 2.2, 29 - 16 * v, z + .15 * math.sin(v * 3 + k)))] for v in [j / 8 for j in range(9)]]
            loft(cloth, rows, lambda q, kk, col=col: lerp(col, rgb(20, 20, 24), .1 * (kk % 2)), closed=False, cap0=False, cap1=False)
            box(cloth, T(x, 29.2, z), (5.0, .3, .3), C["woodDark"])
            box(cloth, T(x, 22, z + .05), (2.4, 2.4, .1), rgb(214, 196, 150))
            box(cloth, T(x, 13.1, z), (4.4, .4, .3), C["woodDark"])
    for x, col in ((-22, C["red"]), (22, rgb(46, 64, 96)), (-36, rgb(46, 64, 96)), (36, C["red"])):
        rows = [[Vector((x - 4, 27 - 20 * v, -120.85)), Vector((x + 4, 27 - 20 * v, -120.85))] for v in [j / 8 for j in range(9)]]
        loft(cloth, rows, col, closed=False, cap0=False, cap1=False)
        box(cloth, T(x, 27.3, -120.8), (8.6, .4, .4), C["woodDark"])
    lamp = Piece("Lanterns", "Fabric")
    caps = Piece("LanternCaps", "SmoothPlastic", flat=True)
    for side in (-1, 1):
        for z in HALL_PILLARS_Z:
            paper_lantern(lamp, caps, T(side * 41.8, 9.4, z), 1.4, 1.9)
            box(caps, T(side * 42.7, 10.5, z), (1.6, .2, .2), C["woodDark"])
    return [walls, wdp, red, tiles_a, tiles_b, under, cloth, stat, sleeves, glass, floor, pill, lamp, caps]


def training_props():
    """Training Ground Three's dummy and kunai target (21/11, étape 3: the new models of
    konoha_landmarks, where Server/Hub's TrainingProps unit stands them: the dummy at
    (-150, 16), the target at (-162, 30), both facing the ground's duel ring, +x)."""
    import konoha_landmarks as KL
    out = {}
    for fn, at in ((KL.training_dummy, (-150, 0, 16)), (KL.kunai_target, (-162, 0, 30))):
        for pc in fn():
            pc.transform(T(*at) @ Ry(math.pi / 2))
            if pc.name in out:
                base, o = out[pc.name], len(out[pc.name].v)
                base.v += pc.v
                base.c += pc.c
                base.f += [tuple(k + o for k in f) for f in pc.f]
            else:
                out[pc.name] = pc
    return list(out.values())


def memorial_stone():
    st = Piece("Base", "Slate", flat=True)
    mb = Piece("Stone", "Marble", flat=True)
    box(st, T(-172, .5, 78), (8, 1, 6), lambda p, f: jitter(C["stoneDark"], p, .12, 1), cell=1.5)
    box(st, T(-172, 1.15, 78), (6, .3, 4.6), C["stone"])
    m = T(-172, 4.5, 78) @ Ry(math.radians(-20))
    # a cut slab, its top bevelled, names engraved in rows (darker grooves)
    pts = [(-.8, -3.5), (.8, -3.5), (.8, 3.1), (.5, 3.5), (-.5, 3.5), (-.8, 3.1)]
    a = [m @ Vector((x, y, -2.3)) for x, y in pts]
    b = [m @ Vector((x, y, 2.3)) for x, y in pts]
    loft(mb, [a, b], lambda p, k: jitter(C["black"], p, .1, 2))
    for r in range(10):
        for side in (-1, 1):
            for c in range(3):
                box(mb, m @ T(side * .81, 2.4 - r * .55, -1.4 + c * 1.4), (.03, .18, 1.1), rgb(70, 72, 78))
    return [st, mb]


def hyuga_compound():
    walls = Piece("Walls", "Concrete", flat=True)
    wdp = Piece("Timber", "Wood", flat=True)
    tiles_a = Piece("TilesW", "Slate", flat=True)
    tiles_b = Piece("TilesE", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    glass = Piece("Shoji", "SmoothPlastic", flat=True)
    gtiles = Piece("GateTiles", "Slate", flat=True)
    cx, cz, w, d = -186, -107, 34, 96
    box(walls, T(cx, 4, cz), (w, 8, d), wall_col(C["plaster"]), cell=3)
    box(wdp, T(cx, .5, cz), (w + .3, 1, d + .3), C["stoneDark"])
    box(wdp, T(cx, 7.75, cz), (w + .3, .5, d + .3), C["woodDark"])
    for z in range(int(cz - d / 2), int(cz + d / 2) + 1, 6):
        for x in (cx - w / 2, cx + w / 2):
            box(wdp, T(x, 4, z), (.8, 8, .8), lambda p, f: wood(p, f, C["wood"]))
    # sliding shōji panels along the garden face (+x), the engawa in front
    for z in range(int(cz - d / 2) + 3, int(cz + d / 2) - 2, 6):
        box(glass, T(cx + w / 2 + .05, 4, z), (.1, 5.6, 5.2), C["paper"])
        for k in range(1, 4):
            box(wdp, T(cx + w / 2 + .12, 4, z - 2.6 + k * 1.3), (.06, 5.6, .08), C["woodDark"])
        for y in (2, 3.4, 4.8, 6.2):
            box(wdp, T(cx + w / 2 + .12, y, z), (.06, .08, 5.2), C["woodDark"])
    tiled_roof(tiles_a, under, T(cx, 8, cz), w, d, 20, 1.6, "z", C["roofDark"], thick=.9, rib=2.3, course=2.5, tiles2=tiles_b)
    box(wdp, T(-167, 1, -107), (4, 1, 90), lambda p, f: jitter(C["woodLight"], p, .1, .9), cell=2)
    for z in range(-151, -62, 2):
        box(wdp, T(-167, 1.51, z), (4, .03, .08), C["woodDark"])
    for z in range(-150, -63, 6):
        box(wdp, T(-165.3, .25, z), (.5, .5, .5), C["woodDark"])
    for z in (-112, -94):
        box(wdp, T(-108, 6.5, z), (2, 13, 2), lambda p, f: wood(p, f, C["woodDark"]))
    box(wdp, T(-108, 12.4, -103), (2.6, 1, 21), C["woodDark"])
    tiled_roof(gtiles, under, T(-108, 12.9, -103), 3, 22, 26, 1.4, "z", C["roofDark"], thick=.6, rib=.9, course=1.0)
    box(wdp, T(-132, 3.2, -104), (1.4, 6.4, 1.4), lambda p, f: wood(p, f, C["wood"]))
    for k in range(8):
        box(wdp, T(-132, 1.2 + k * .6, -104), (1.5, .25, 1.5), C["woodDark"])
    return [walls, wdp, tiles_a, tiles_b, under, glass, gtiles]


def uchiha_gate():
    red = Piece("Lacquer", "Wood", flat=True)
    for z in (-52, -38):
        box(red, T(96, 7, z), (2.2, 14, 2.2), lambda p, f: grime(jitter(C["redDark"], p, .06, 1), p, 0, 2, .4))
        box(red, T(96, .6, z), (2.8, 1.2, 2.8), C["stoneDark"])
    box(red, T(96, 14, -45), (3, 1.6, 20), C["redDark"])
    box(red, T(96, 15.0, -45), (3.6, .5, 22), C["black"])
    box(red, T(96, 11.6, -45), (1.4, .8, 14), C["redDark"])
    return [red]


def uchiha_pier():
    wdp = Piece("Planks", "Wood", flat=True)
    for k in range(30):
        box(wdp, T(150.5 + k + .5, 1.2 + .03 * (k % 3), -60), (.94, .8, 5), jitter(C["woodGrey"], (k, 0, 0), .15, 1))
    for x in (150.5, 179.5):
        pass
    box(wdp, T(165, .9, -62.3), (30, .3, .3), C["woodDark"])
    box(wdp, T(165, .9, -57.7), (30, .3, .3), C["woodDark"])
    for x in range(152, 179, 6):
        for z in (-62.2, -57.8):
            cyl(wdp, T(x, -3, z), .42, 4.2, lambda p, k: lerp(rgb(50, 60, 54), C["woodDark"], smooth((p.y + 1.2) / 2)), sides=8)
    return [wdp]


def naka_shrine():
    st = Piece("Base", "Slate", flat=True)
    walls = Piece("Walls", "Concrete", flat=True)
    wdp = Piece("Timber", "Wood", flat=True)
    tiles = Piece("Tiles", "Slate", flat=True)
    under = Piece("Eaves", "Wood", flat=True)
    box(st, T(182, .8, -138), (34, 1.6, 26), lambda p, f: jitter(C["stoneDark"], p, .12, 1), cell=2)
    for k in range(4):
        box(st, T(182 + 17.4 + k * .0, .2 + k * .4, -138), (.0, .0, .0), C["stone"]) if False else None
    for k in range(3):
        box(st, T(199.4 - k * .0 + .6, .27 * (k + 1), -138), (1.2, .54 * (k + 1), 8 - k), C["stone"])
    box(walls, T(182, 1.6 + 4, -140), (24, 8, 18), wall_col(C["plaster"]), cell=2)
    for x in (170, 182, 194):
        for z in (-149, -131):
            box(wdp, T(x, 5.6, z), (.9, 8, .9), C["redDark"])
    box(wdp, T(182, 9.35, -140), (24.4, .5, 18.4), C["woodDark"])
    box(wdp, T(194.08, 5, -140), (.16, 6.4, 6), C["redDark"])
    tiled_roof(tiles, under, T(182, 9.6, -140), 24, 18, 26, 2.2, "x", C["roofDark"], thick=.9, rib=1.4, course=1.6)
    cyl(wdp, T(194.6, 8.2, -140) @ Rx(0), .02, .02, C["rope"], sides=3) if False else None
    tube(wdp, [Vector((194.4, 8.4, -143)), Vector((194.6, 7.9, -140)), Vector((194.4, 8.4, -137))], .22, C["rope"], sides=7)
    return [st, walls, wdp, tiles, under]


def torii():
    red = Piece("Lacquer", "Wood", flat=True)
    blk = Piece("Kasagi", "Wood", flat=True)
    for x in (171, 185):
        cyl(red, T(x, 0, -108), .8, 14, lambda p, k: grime(C["red"], p, 0, 1.5, .4), sides=12, r2=.72)
        cyl(blk, T(x, 0, -108), 1.0, .8, C["black"], sides=12)
    # the top beam: flat on top at y 14.9 over the posts, its ends sweeping up
    rows = []
    for i in range(13):
        u = i / 12
        x = 178 - 11 + 22 * u
        up = .9 * (abs(2 * u - 1) ** 3)
        rows.append([Vector((x, 13.5 + up * .6, -109.1)), Vector((x, 13.5 + up * .6, -106.9)), Vector((x, 14.9 + up, -106.9)), Vector((x, 14.9 + up, -109.1))])
    loft(blk, rows, C["black"])
    box(red, T(178, 13.2, -108), (20, .6, 1.8), C["red"])
    box(red, T(178, 11.6, -108), (16, 1, 1.4), C["red"])
    box(red, T(178, 12.4, -108), (1.2, 1.4, 1.2), C["red"])
    return [red, blk]


def hokage_cliff():
    """The cliff alone, after the monument of the Naruto era (four faces,
    before the village climbed onto it): a sheer face of warm sandstone, its
    top a plateau with trees. The faces stand proud of the rock (HeadSlot1..4
    or the avatars, placed by the server; the face carries no niche, so they
    can sit anywhere, staggered). Its solid box stays 330 x 92 x 32, front at
    z -232.
    (27/11, passe commune 4, the DEV seen from the village: « la falaise ne se
    voit pas », a slab: a front face, two flat end panels and a strip of grass,
    with the sky under and behind it) Now a massif: the face goes down under
    the ground (y -14) so no sky shows at its foot; at each end it turns back
    into a hillside that slopes down to the ground; the plateau runs far back
    (to z -560) and comes down behind, all one closed relief, seen from
    anywhere. Trees all over its top."""
    rock = Piece("Cliff", "Rock", flat=True)
    top = Piece("Plateau", "Grass", flat=True)
    trees = Piece("Trees", "Grass", flat=True)
    trunks = Piece("Trunks", "Wood", flat=True)
    SAND = rgb(178, 148, 110)
    SAND_D = rgb(132, 106, 78)
    def rc(p, k=0):
        strata = math.sin(p.y * .3 + noise.noise(p * .02) * 2.2)
        c = lerp(SAND_D, SAND, .55 + .25 * strata + .22 * noise.noise(p * .06))
        c = lerp(c, SAND_D, .28 * max(0, noise.noise(Vector((p.x * .22, 0, 1)))) * smooth((90 - p.y) / 30))
        return grime(c, p, 0, 10, .25)
    FOOT = -14.0
    def crest(x):
        return 92 + 1.5 * noise.noise(Vector((x * .03, 3.1, 0))) - 10 * smooth((abs(x) - 140) / 25)
    # the face: x -165..165, from under the ground to the lip
    X, Y = 90, 30
    rows = []
    for j in range(Y + 1):
        v = j / Y
        row = []
        for i in range(X + 1):
            x = -165 + 330 * i / X
            yt = crest(x)
            y = FOOT + (yt - FOOT) * v
            dz = 1.5 * noise.noise(Vector((x * .05, y * .05, 0))) + .7 * noise.noise(Vector((x * .2, y * .2, 3)))
            dz -= 1.6 * smooth((y - yt + 4) / 4)                     # the lip rounds over onto the plateau
            dz -= 12 * smooth((abs(x) - 130) / 35)                   # the ends turn back into the hillside
            row.append(Vector((x, y, -232 + dz)))
        rows.append(row)
    loft(rock, rows, rc, closed=False, cap0=False, cap1=False)
    lip = rows[-1]
    # the massif behind and beside it: one height field from x -330..330,
    # z -150 (in front of the ends) .. -560 (behind), rock on the slopes,
    # grass on the flat. In front of the face (|x| < 165) it stays under the
    # ground; past the face's ends it climbs from the ground to the crest.
    def height(x, z):
        ax = abs(x)
        # how far back from the face line (z -232), and how far out to the side
        back = smooth((-232 - z) / 4)                                    # 0 in front of the face, 1 just behind it
        ridge = crest(max(-165, min(165, x))) - 6 * smooth((-z - 330) / 120) * 0
        side = 1 - smooth((ax - 175) / 150)                              # the hill falls away past the ends
        rear = 1 - smooth((-z - 400) / 150)                              # and behind
        # past the ends, the hillside comes forward to meet the ground
        flank = smooth((ax - 140) / 25) * smooth((z + 160) / -60)       # full from just inside the face's ends
        cover = max(back, flank)
        hgt = FOOT + (ridge - FOOT) * cover * side * rear
        hgt += 3 * noise.noise(Vector((x * .025, z * .025, 7))) * cover * side * rear
        return hgt
    NX, NZ = 66, 42
    xs = [-330 + 660 * i / NX for i in range(NX + 1)]
    zs = [-150 - 410 * k / NZ for k in range(NZ + 1)]
    grid = []
    for z in zs:
        row = []
        for x in xs:
            y = height(x, z)
            if abs(x) < 165 and z > -236:
                y = FOOT - 2                                              # under the face, out of sight
            row.append(Vector((x, y, z)))
        grid.append(row)
    def hc(p, k=0):
        # grass where it is flat, rock on the steep (by the height's slope)
        e = 4
        gx = height(p.x + e, p.z) - height(p.x - e, p.z)
        gz = height(p.x, p.z + e) - height(p.x, p.z - e)
        steep = smooth((math.sqrt(gx * gx + gz * gz) / (2 * e) - .55) / .5)
        g = lerp(C["leaf"], C["leafDark"], .4 + .3 * noise.noise(p * .05))
        return lerp(g, rc(p), steep)
    loft(top, grid, hc, closed=False, cap0=False, cap1=False)
    # trees all over the top, in groups, set back from the lip; fewer on the slopes
    rng = random.Random(14)
    shades = (C["leafDark"], C["leaf"], C["leafLight"])
    placed = 0
    for k in range(46):
        gx = rng.uniform(-300, 300)
        gz = rng.uniform(-250, -520)
        if abs(gx) < 170 and gz > -248:
            continue
        base = height(gx, gz)
        if base < 8:
            continue
        for j in range(rng.randint(1, 3)):
            x, z = gx + rng.uniform(-6, 6), gz + rng.uniform(-5, 5)
            b = height(x, z)
            h = rng.uniform(9, 15)
            r = rng.uniform(4.5, 7.5)
            cyl(trunks, T(x, b - .8, z), .75, h * .7, C["bark"], sides=6)
            tone = shades[rng.randrange(3)]
            for c_ in range(2):
                ellipsoid(trees, (x + rng.uniform(-2, 2), b + h * .7 + rng.uniform(0, 2.5), z + rng.uniform(-2, 2)), (r, r * .8, r),
                          lambda p, kk, tone=tone: jitter(tone, p, .12, .5), seg=7, rings=5, bump=lambda d, c_=c_: .22 * noise.noise(d * 2 + Vector((c_, k, 1))))
            placed += 1
    return [rock, top, trees, trunks]


# ---------------------------------------------------------------- the carved heads (unused since 14/11: HeadSlot1..4 are empty places)
# François 14/11: the cartoon heads « ne vont pas du tout, sois moins
# enfant »: four heads carved in the cliff like a monument, real anatomy as a
# relief (brow ridge, sockets, the nose's bridge and wings, cheekbones, the
# folds, lips, chin, jaw), weathered stone, each its own person: an elder with
# a beard, a scarred warrior, a calm young man, a woman with her hair up.
# Generic: nobody's portrait, no symbol. (Superseded by the empty places: the
# placeholders until the server carves the avatars.) Origin at the centre,
# face to +z, inside 26 x 30 x 8; hair may run over and behind into the rock.
STONE_FACE = rgb(184, 156, 120)
STONE_SHADE = rgb(112, 90, 66)


def g2(x, y, cx, cy, sx, sy):
    return math.exp(-(((x - cx) / sx) ** 2 + ((y - cy) / sy) ** 2))


def relief_face(pc, p):
    """The face as a carved relief z(x, y) on a dense grid, colour darkening
    in hollows and with rain stains under the brows."""
    old, jaw, smile, brow_in, scar, soft = p["old"], p["jaw"], p["smile"], p["brow_in"], p["scar"], p["soft"]
    W, Hh = 11.6 + jaw * .6, 14.6
    def z_at(x, y):
        e = (x / W) ** 2 + (y / Hh) ** 2
        if e >= 1:
            return -3.6, 0.0
        base = -3.6 + 6.0 * (1 - e) ** .42
        # the jaw: wider and squarer low on the face for a strong jaw
        base += jaw * .5 * g2(x, y, 0, -11, 9, 3)
        f = 0.0
        f += (1.0 - .3 * soft) * math.exp(-((y - 4.6 + brow_in * abs(x) * .06) / 1.0) ** 2) * math.exp(-(x / 8.5) ** 6)   # brow ridge
        for sx in (-1, 1):
            f -= 1.7 * g2(x, y, sx * 4.3, 2.4, 2.4, 1.5)                    # eye socket
            f += .9 * g2(x, y, sx * 4.3, 2.3, 1.3, .75)                      # the eye
            f += .25 * g2(x, y, sx * 4.3, 3.15, 1.6, .25)                    # upper lid
            f += (.9 - .4 * soft) * g2(x, y, sx * 6.6, -.4, 2.6, 1.8)        # cheekbone
            f -= (.5 + .3 * old) * g2(x * 1.0 + sx * 0, y, sx * (3.0 + .25 * (-5 - y)), -6.4, .5, 2.4)  # nasolabial fold
            f -= .4 * g2(x, y, sx * 9.6, 4.0, 1.4, 3)                        # temple
            if old:
                for k in range(3):
                    f -= .18 * g2(x, y, sx * (6.6 + .6 * k), 1.6 + .7 * k, .9, .12)  # crow's feet
            f += .3 * g2(x, y, sx * (3.1 + smile * .5), -8.2 + smile * .6, .7, .6)  # mouth corners
        # the nose: bridge, tip, wings, nostrils
        bridge = math.exp(-((x) / (.8 + .1 * (3 - y))) ** 2) if -4.6 < y < 3.4 else 0
        f += (1.3 + .7 * (3.4 - y) / 8) * bridge * smooth((3.4 - y) / 1.5)
        f += 2.6 * g2(x, y, 0, -4.4, 1.3, 1.1)
        for sx in (-1, 1):
            f += 1.25 * g2(x, y, sx * 1.55, -4.9, .85, .75)
            f -= .7 * g2(x, y, sx * 1.0, -5.5, .45, .3)
        # philtrum, lips, mouth line, chin
        f += .35 * g2(x, y, 0, -6.4, .5, .8)
        f += .75 * g2(x, y, 0, -7.55 + smile * .1, 2.9, .5) * (1 - .3 * smile * abs(x) / 3)
        f += .85 * g2(x, y, 0, -9.0, 2.5, .6)
        f -= .9 * g2(x, y, 0, -8.25 + smile * .08 * x * x / 3, 3.3, .2)
        f -= .45 * g2(x, y, 0, -10.2, 2.4, .4)
        f += 1.1 * g2(x, y, 0, -12.3, 3.4 + jaw, 1.4)
        # forehead lines for the old one
        if old:
            for k in range(3):
                f -= .2 * g2(x, y, 0, 6.6 + .9 * k, 5.5, .14)
        # the scar: a deep diagonal cut across the cheek and brow
        if scar:
            d = abs((y - 1.0) - (-1.15) * (x - 4.5)) / 1.52
            if -4 < x - 4.5 < 4.5:
                f -= .55 * math.exp(-(d / .25) ** 2)
                f += .25 * math.exp(-((d - .4) / .2) ** 2)
        z = base + 1.45 * f * smooth((1 - e) * 3) ** .5
        return min(z, 3.95), f
    X, Y = 50, 58
    idx = []
    for j in range(Y + 1):
        y = -15 + 30 * j / Y
        row = []
        for i in range(X + 1):
            x = -13 + 26 * i / X
            z, f = z_at(x, y)
            hollow = smooth(-f / 1.2) * .7
            stain = .25 * smooth((4.0 - y) / 6) * smooth((y + 6) / 4) * max(0, noise.noise(Vector((x * .9, 0, 3)))) if abs(x) < 9 else 0
            c = lerp(jitter(STONE_FACE, Vector((x, y, z)), .05, .35), STONE_SHADE, min(.85, hollow + stain + (.6 if z <= -3.9 else 0)))
            row.append(pc.add(Vector((x, y, z)), c))
        idx.append(row)
    for j in range(Y):
        for i in range(X):
            q = (idx[j][i], idx[j][i + 1], idx[j + 1][i + 1], idx[j + 1][i])
            if all(pc.v[k].z <= -3.59 for k in q):
                continue
            pc.face(*q)
    return z_at


def hair_mass(pc, center, radii, col, strands=22, depth=.18, y_min=None, part=False, seg=40, rings=18):
    """A carved mass of hair: an ellipsoid (its poles up and down, so no pole
    faces the village) with grooves running down along the strands, like a
    stone bust; optionally parted in the middle."""
    c = Vector(center)
    def bump(d):
        # built with y and z swapped: here d.z is up, d.y is to the front
        th = math.atan2(d.x, d.y)
        g = depth * .5 * (abs(math.sin(th * strands * 1.6)) ** .5 - .5) + .04 * noise.noise(Vector((d.x * 6, d.y * 6, d.z * 2)))
        if part:
            g -= .45 * math.exp(-(d.x / .07) ** 2) * max(0, d.z)
        return g
    i0 = len(pc.v)
    ellipsoid(pc, (0, 0, 0), (radii[0], radii[2], radii[1]), col, seg=seg, rings=rings, bump=bump)
    for i in range(i0, len(pc.v)):
        v = pc.v[i]
        pc.v[i] = c + Vector((v.x, v.z, v.y))
    for i in range(i0, len(pc.v)):
        pc.c[i] = col(pc.v[i], 0) if callable(col) else col


def carved_hair(pc, style, z_at):
    hc = lambda p, k=0: lerp(jitter(lerp(STONE_FACE, STONE_SHADE, .2), p, .06, .3), STONE_SHADE, .35 * smooth((-p.z - 1) / 3))
    deep = lambda p, k=0: lerp(STONE_SHADE, rgb(60, 54, 48), .3)
    if style == "elder":
        hair_mass(pc, (0, 9.4, -2.4), (12.8, 7.8, 4.6), hc, strands=26, y_min=8.0, part=False)
        for sx in (-1, 1):
            hair_mass(pc, (sx * 11.6, -1, -1.2), (2.6, 12.5, 2.8), hc, strands=10, depth=.25, seg=14, rings=10)
            tube(pc, [Vector((sx * .5, -6.5, z_at(0, -6.5)[0] - .1)), Vector((sx * 3.2, -7.4, 2.9)), Vector((sx * 5.2, -10.0, 2.0))],
                 lambda kk: .9 * (1 - .45 * kk) + .2, hc, sides=8)
        hair_mass(pc, (0, -11.6, .6), (6.0, 4.6, 2.8), hc, strands=40, depth=.25, seg=20, rings=10)
    elif style == "warrior":
        hair_mass(pc, (0, 10.0, -2.6), (12.4, 6.6, 4.4), hc, strands=34, depth=.22, y_min=9.0)
        band = []
        for j in range(3):
            y = 8.4 + .7 * j
            band.append([Vector((x, y, max(z_at(x, y)[0], -3.4) + .3)) for x in [-11.8 + 23.6 * i / 18 for i in range(19)]])
        loft(pc, band, deep, closed=False, cap0=False, cap1=False)
        for k in range(6):
            x0 = -9 + 3.6 * k
            b0 = Vector((x0, 13.4, -1.0))
            tip = b0 + Vector((x0 * .25, 3.6 + .8 * math.sin(k * 2.1), -3.6))
            tube(pc, [b0, (b0 + tip) / 2 + Vector((0, .5, .3)), tip], lambda kk: 2.4 * (1 - kk) + .2, hc, sides=8)
    elif style == "calm":
        hair_mass(pc, (0, 9.4, -2.4), (13.0, 7.8, 4.8), hc, strands=28, y_min=7.6, part=True)
        for sx in (-1, 1):
            hair_mass(pc, (sx * 11.2, -.5, -1.0), (2.4, 10.5, 3.0), hc, strands=12, depth=.25, seg=14, rings=10)
    else:
        hair_mass(pc, (0, 9.4, -2.5), (12.4, 7.2, 4.6), hc, strands=30, y_min=8.2)
        hair_mass(pc, (0, 16.4, -2.4), (4.4, 3.4, 3.2), hc, strands=16, depth=.3, seg=16, rings=8)
        tube(pc, [Vector((-5.2, 17.8, -1)), Vector((5.6, 15.8, -2.8))], .35, deep, sides=6)
        for sx in (-1, 1):
            b0 = Vector((sx * 10.2, 6.5, max(z_at(sx * 10.2, 6.5)[0], -2) + .1))
            tube(pc, [b0, b0 + Vector((sx * .6, -6, .3)), b0 + Vector((-sx * .4, -11, -.4))], lambda kk: .9 * (1 - .5 * kk), hc, sides=7)


def carved_head(params, style):
    pc = Piece("Head", "Rock", flat=True)
    z_at = relief_face(pc, params)
    # ears, carved in the side of the head
    for sx in (-1, 1):
        ellipsoid(pc, (sx * 12.0, 1.5, -1.2), (1.2, 3.4, 1.8), lambda p, k: jitter(STONE_FACE, p, .06, .3), seg=8, rings=6)
        ellipsoid(pc, (sx * 12.3, 1.5, -.6), (.5, 2.2, .7), STONE_SHADE, seg=6, rings=4)
    hair = Piece("Hair", "Rock", flat=True)
    carved_hair(hair, style, z_at)
    return [pc, hair]


def empty_place(variant):
    """François 14/11: « mets juste la tête du dev et des emplacements vides,
    style : le prochain ici sera peut-être toi ». A place waiting for its
    champion: the block roughed out of the cliff, chisel marks all over, the
    outline of a head sketched on it in chalk, scaffolding in front (poles,
    planks, a rope, a bucket of tools), and a blank stone plaque at the foot
    for the text (a Part with a SurfaceGui, the server's: its frame is here,
    its face at (0, -12.4, 4.0) is left free, 14 x 3.2). Same box as a head:
    origin at the centre, front +z, 26 x 30 x 8."""
    rng = random.Random(40 + variant)
    blk = Piece("Block", "Rock", flat=True)
    chalk = Piece("Sketch", "SmoothPlastic", flat=True)
    wood = Piece("Scaffold", "Wood", flat=True)
    rope = Piece("Rope", "Fabric")
    iron = Piece("Tools", "Metal", flat=True)
    SAND = rgb(184, 156, 120)
    SAND_D = rgb(132, 106, 78)
    # the roughed-out block: a blunt dome, faceted by the chisel
    rings = []
    for j in range(17):
        v = j / 16
        y = -10.5 + 25 * v
        w = 12.2 * math.sin(math.pi * (.1 + .8 * v)) ** .45
        ring = []
        for i in range(20):
            t = i / 20 * math.tau
            cx, cz = math.cos(t), math.sin(t)
            x = w * (abs(cx) ** .7) * (1 if cx >= 0 else -1)
            z = (3.4 * abs(cz) ** .35) if cz > 0 else (-3.8 * abs(cz) ** .7)
            chip = .35 * noise.noise(Vector((x * .7, y * .7, variant))) if cz > 0 else 0
            ring.append(Vector((x, y, z + chip)))
        rings.append(ring)
    def bc(p, k):
        c = lerp(SAND_D, SAND, .6 + .3 * noise.noise(p * .9))
        return lerp(c, rgb(214, 196, 166), .35 * smooth((p.z - 2.6) / .8))  # fresh-cut stone paler
    loft(blk, rings, bc, tip0=Vector((0, -11, -1)), tip1=Vector((0, 15, -1)))
    # chisel marks: short pale scars
    for k in range(26):
        x, y = rng.uniform(-9, 9), rng.uniform(-8, 12)
        box(blk, T(x, y, 3.45) @ Rz(rng.uniform(-.6, .6)), (rng.uniform(.8, 1.6), .18, .2), rgb(214, 198, 170))
    # the outline of a head sketched in chalk: oval, the eye line, the nose line
    pts = [(math.cos(a) * 8.0, 2.5 + math.sin(a) * 10.0) for a in [i / 24 * math.tau for i in range(25)]]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        d = Vector((x1 - x0, y1 - y0, 0))
        box(chalk, T((x0 + x1) / 2, (y0 + y1) / 2, 3.5) @ Rz(math.atan2(d.y, d.x)), (d.length + .25, .22, .1), rgb(236, 232, 222))
    for (x0, y0, x1, y1) in ((-6, 4, 6, 4), (0, 4, 0, -2.5), (-3, -5.2, 3, -5.2)):
        d = Vector((x1 - x0, y1 - y0, 0))
        box(chalk, T((x0 + x1) / 2, (y0 + y1) / 2, 3.52) @ Rz(math.atan2(d.y, d.x)), (d.length + .2, .16, .1), rgb(232, 228, 216))
    # the blank plaque at the foot (its frame; the text Part goes in front)
    box(blk, T(0, -12.4, 3.0), (16, 4.4, 1.6), lambda p, f: jitter(SAND_D, p, .08, .5))
    box(blk, T(0, -12.4, 3.86), (14.4, 3.4, .1), rgb(170, 144, 110))
    # scaffolding: two poles, a plank walk, a rail, braces, lashings
    side = 1 if variant % 2 else -1
    for x in (-10.5, 10.5):
        box(wood, T(x, 0, 6.2), (.5, 30, .5), lambda p, f: jitter(C["woodLight"], p, .1, 1))
    for y in (-6, 6.5):
        box(wood, T(0, y, 6.0), (23, .35, 2.4), lambda p, f: jitter(C["woodLight"], p, .12, 1.5))
        for k in range(6):
            box(wood, T(-10 + k * 4, y + .19, 6.0), (.06, .04, 2.4), C["woodDark"])
        box(wood, T(0, y + 2.4, 7.2), (22, .25, .25), C["wood"])
    box(wood, T(0, .3, 6.4) @ Rz(math.atan2(12.5, 21)), (24.4, .3, .3), C["wood"])
    for x in (-10.5, 10.5):
        for y in (-6, 6.5):
            cyl(rope, T(x, y - .4, 6.2), .34, .8, C["rope"], sides=8)
    # a rope hanging from the top, a bucket of tools on the planks
    tube(rope, [Vector((side * 8, 15.5, 4.8)), Vector((side * 8.3, 9, 6.6)), Vector((side * 7.9, 7.2, 6.5))], .12, C["rope"], sides=5)
    cyl(wood, T(-side * 7, 6.7, 6.2), .7, 1.2, C["woodDark"], sides=10, r2=.85)
    for k in range(3):
        box(iron, T(-side * 7 + (k - 1) * .3, 8.2, 6.2) @ Rz((k - 1) * .25), (.12, 1.6, .12), C["iron"])
    box(iron, T(side * 4, 6.75, 6.4) @ Ry(.4), (1.4, .3, .4), C["iron"])
    return [blk, chalk, wood, rope, iron]


HEADS = {}

def faces_terrace():
    st = Piece("Stone", "Slate", flat=True)
    wdp = Piece("Rails", "Wood", flat=True)
    lamp = Piece("Lanterns", "Fabric")
    caps = Piece("Caps", "SmoothPlastic", flat=True)
    sc = lambda p, f: grime(jitter(C["stone"], p, .1, .3), p, 0, 3, .3)
    box(st, T(0, 12, -219), (84, 24, 26), sc, cell=3)
    for y in range(3, 24, 3):
        box(st, T(0, y, -205.95), (84, .12, .1), C["stoneDark"])
    box(st, T(0, 24.15, -219), (84.6, .3, 26.6), C["stoneDark"])
    for x in (-41, 41):
        box(wdp, T(x, 25.5, -219), (1, .5, 26), C["woodDark"])
        for z in range(-231, -206, 4):
            box(wdp, T(x, 25, z), (.7, 2, .7), C["woodDark"])
    for x in (-26, 26):
        box(wdp, T(x, 26.7, -206.5), (30, .4, 1), C["woodDark"])
        box(wdp, T(x, 25.4, -206.5), (30, .3, .6), C["wood"])
        for xx in range(int(x - 15), int(x + 16), 3):
            box(wdp, T(xx, 25.4, -206.5), (.6, 2.6, .6), C["woodDark"])
    for step in range(1, 25):
        z = -140 - (step - 1) * 2.8
        box(st, T(0, step / 2, z), (20, step, 2.8), sc)
        box(st, T(0, step + .06, z + 1.25), (20.2, .12, .4), C["stoneDark"])
    for x in (-11, 11):
        box(st, T(x, 12.5, -172), (2, 26, 67), lambda p, f: jitter(C["stoneDark"], p, .1, .4), cell=4) if False else None
    for x in (-11, 11):
        for step in range(4, 25, 4):
            z = -140 - (step - 1) * 2.8
            box(wdp, T(x, step + 1.5, z), (.4, 3, .4), C["woodDark"])
            paper_lantern(lamp, caps, T(x, step + 3, z), 1.6, 2.2)
    return [st, wdp, lamp, caps]

def blender(pieces):
    """Roblox frame (x, y up, z) -> nd_mesh's Blender frame (x, y = -z, z = y)."""
    for pc in pieces:
        pc.v = [Vector((v.x, -v.z, v.y)) for v in pc.v]
    return pieces


MODELS = {
    "KonohaGate": konoha_gate,
    "GateBooth": gate_booth,
    "Ichiraku": ichiraku,
    "ExamHall": exam_hall,
    "TrainingProps": training_props,
    "MemorialStone": memorial_stone,
    "HyugaCompound": hyuga_compound,
    "UchihaGate": uchiha_gate,
    "UchihaPier": uchiha_pier,
    "NakaShrine": naka_shrine,
    "Torii": torii,
    "HokageCliff": hokage_cliff,
    **{"HeadSlot%d" % i: (lambda i=i: empty_place(i)) for i in range(1, 5)},
    "FacesTerrace": faces_terrace,
    "HouseGable_24x20x2": lambda: house("Gable", 24, 20, 2),
    "HouseShop_24x20x2": lambda: house("Shop", 24, 20, 2),
    "HouseShop_24x20x1": lambda: house("Shop", 24, 20, 1),
    "HouseBack_22x20x2": lambda: house("Back", 22, 20, 2),
    "HouseUchiha_26x20x2": lambda: house("Uchiha", 26, 20, 2),
    "HouseFlat_24x20x2": lambda: house("Flat", 24, 20, 2),
    "HouseFlat_22x18x3": lambda: house("Flat", 22, 18, 3),
    "WaterTank": water_tank,
    "TrainingPost": training_post,
    "TreeA": lambda: tree(1),
    "TreeB": lambda: tree(2),
    "TreeC": lambda: tree(3),
    "PaperLantern": lantern_model,
    "LampPost": lamp_post,
    "StoneLantern": stone_lantern,
    "Bench": bench,
    "Crate": crate,
    "Stump": stump,
    "FenceSegment": fence,
    "VillageWall": lambda: village_wall(26),
    "CompoundWall": lambda: village_wall(10),
    "Ladder": ladder,
}

# (19/11, DEC-042) the six houses of the new Konoha, under KonohaLayout's model names
# (tools/blender/konoha_houses.py, 800 to 2 000 triangles each)
import konoha_houses  # noqa: E402
MODELS.update(konoha_houses.MODELS)
# (21/11, étape 3, DEC-047) the plan's landmarks and Training Ground Three's dummy and targets
# (tools/blender/konoha_landmarks.py), under KonohaLayout's model names
import konoha_landmarks  # noqa: E402
MODELS.update(konoha_landmarks.MODELS)


def write(src_dir, limit=110000):
    """HubMeshData.luau (the index) and HubMeshData1..n: chunks under `limit`
    bytes; a big model's pieces may span chunks (the index joins them)."""
    from nd_mesh import piece_luau, q
    chunks, cur, size = [], [], 0
    report = []
    # (19/11) the new houses join HubMeshData once Client/HubDress tags them (HubDress.NAMES,
    # DEV 6: Konoha built from KonohaLayout); until then they ship as FBX (hub_fbx.py) only
    dress = open(os.path.join(src_dir, "HubDress.luau")).read() if os.path.exists(os.path.join(src_dir, "HubDress.luau")) else ""
    # (21/11) HubDress now names every model of the plan (KonohaLayout.Buildings) at run time
    layout = os.path.join(src_dir, "..", "Shared", "KonohaLayout.luau")
    if os.path.exists(layout):
        dress += open(layout).read()
    for name, fn in MODELS.items():
        if name in konoha_landmarks.PROPS_OUT:      # (23/11) the client's props live in PropMeshData
            continue
        # (23/11, passe commune 1) a house ships once the plan names it (Hub.spec: every mesh has a place);
        # the Edo houses wait for the DEV's new town
        if (name in konoha_houses.MODELS or name in konoha_landmarks.MODELS) and '"%s"' % name not in dress and "%s=" % name not in dress:
            print("not in HubDress.NAMES yet:", name)
            continue
        pieces = blender(fn())
        v, t = stats(pieces)
        worst = max(len(p.tris()) for p in pieces)
        assert worst < 20000 and max(len(p.v) for p in pieces) < 60000, (name, worst)
        if name in konoha_houses.REF:
            konoha_houses.check(name, pieces)
        report.append((name, v, t))
        for pc in pieces:
            text = "\t{%s,%s}," % (q(name), piece_luau(pc))
            if cur and size + len(text) > limit:
                chunks.append(cur)
                cur, size = [], 0
            cur.append(text)
            size += len(text)
    if cur:
        chunks.append(cur)
    head = "-- Generated by tools/blender/konoha_models.py. Do not edit: re-run the script.\n"
    for f in os.listdir(src_dir):
        if f.startswith("HubMeshData") and f.endswith(".luau"):
            os.remove(os.path.join(src_dir, f))
    for i, c in enumerate(chunks, 1):
        with open(os.path.join(src_dir, "HubMeshData%d.luau" % i), "w") as fh:
            fh.write(head + "-- {model, piece} pairs, in order.\nreturn {\n" + "\n".join(c) + "\n}\n")
    with open(os.path.join(src_dir, "HubMeshData.luau"), "w") as fh:
        fh.write(head + "-- Konoha's modelled pieces (docs/systems/HUB_DRESS.md), in MeshData's\n"
                 "-- format: model name -> its pieces. A big model spans several chunks.\n"
                 "local all={}\n"
                 "for _,name in {%s} do\n"
                 "\tfor _,pair in require(script.Parent[name]) do\n"
                 "\t\tlocal list=all[pair[1]]\n"
                 "\t\tif not list then list={};all[pair[1]]=list end\n"
                 "\t\ttable.insert(list,pair[2])\n"
                 "\tend\n"
                 "end\nreturn all\n" % ",".join('"HubMeshData%d"' % i for i in range(1, len(chunks) + 1)))
    total = sum(t for _, _, t in report)
    for r in report:
        print("%-22s %6d verts %6d tris" % r)
    print("wrote", len(chunks), "chunks; templates", total, "tris; bytes", sum(len(t) for c in chunks for t in c))


def write_props(src_dir):
    """Client/PropMeshData.luau: the props the client places itself (KonohaLifeFX)."""
    from nd_mesh import piece_luau, q
    lines = []
    for name in konoha_landmarks.PROPS_OUT:
        pieces = blender(MODELS[name]())
        v, t = stats(pieces)
        print("%-22s %6d verts %6d tris" % (name, v, t))
        lines.append("\t%s={%s}," % (name, ",".join(piece_luau(pc) for pc in pieces)))
    with open(os.path.join(src_dir, "PropMeshData.luau"), "w") as fh:
        fh.write("-- Generated by tools/blender/konoha_models.py (props). Do not edit: re-run the script.\n"
                 "-- the kunai boards, the market stalls and barrels: placed on\n"
                 "-- the client by Client/KonohaLifeFX (MeshData's piece format: model -> pieces).\n"
                 "return {\n" + "\n".join(lines) + "\n}\n")


def render(out_dir, names=None):
    from nd_mesh import to_blender, render_set, clear
    os.makedirs(out_dir, exist_ok=True)
    for name, fn in MODELS.items():
        if names and name not in names:
            continue
        clear()
        pieces = blender(fn())
        objs = [to_blender(p) for p in pieces]
        render_set(objs, os.path.join(out_dir, name + ".png"), size=(560, 420), view=(1.1, -.8, .55), fill=.95, world=(.66, .7, .76))
        v, t = stats(pieces)
        print("rendered", name, v, "verts", t, "tris", flush=True)


if __name__ == "__main__":
    if sys.argv[1] == "write":
        write(sys.argv[2])
    elif sys.argv[1] == "props":
        write_props(sys.argv[2])
    else:
        render(sys.argv[2], sys.argv[3:] or None)
