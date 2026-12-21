"""The 31 houses of François's plan (M01 to M31), each composed by hand on its own lot: what
it is, which way it looks, what is recognised from afar. The lots' rectangles and roof
colours are the plan's (plan01_data.LOTS); a lot is a maximum, everything stays inside.

A lot is a function (b, M): b the Build, M the lot's centre on the ground (x east, z south).
"""
import math
from mathutils import Vector
from plan01_kit import *
import plan01_kit as K
from plan01_data import LOTS

G, U = 11.0, 9.5           # the ground floor, an upper floor (studs): a door is 8
PLINTH = 1.1


def bay(b, F, code, x0, x1, y, h, z, wallc, wood):
    """One bay of a facade. Codes: see block()."""
    cx, w = (x0 + x1) / 2, x1 - x0
    parts = code.split(":")
    k, a = parts[0], parts[1:]
    if k == "-":
        return
    if k == "D":
        door(b, F, cx, y, z, col=VERMILION if a and a[0] == "r" else TEAL if a and a[0] == "t" else HONEY, w=min(6, w - 1.6))
        bracket_lantern(b, F, cx + min(6, w - 1.6) / 2 + 1.0, y + 8.6, z, .9, light=True)
    elif k == "S":
        shop(b, F, x0 + .5, x1 - .5, y, 8.4, z, goods=a[0] if a else "bols", cloth=a[1] if len(a) > 1 else "indigo")
    elif k == "L":
        lattice(b, F, x0 + .5, x1 - .5, y + 2.4, y + 8.4, z, wood, lit=bool(a))
        boards(b, F, x0 + .3, x1 - .3, y, y + 2.1, z)
    elif k == "P":
        boards(b, F, x0 + .3, x1 - .3, y, y + 3.8, z)
    elif k == "W":
        boards(b, F, x0 + .3, x1 - .3, y, y + 3.0, z)
        window(b, F, cx, y + 4.0, min(5.2, w - 2.4), 4.4, z, wood, lit="lit" in a, hood=None, box="box" in a)
    elif k == "B":
        boards(b, F, x0 + .2, x1 - .2, y, y + h - .6, z, WOOD)
    elif k == "w":
        window(b, F, cx, y + 2.4, min(5.0, w - 2.4), 4.6, z, wood, lit="lit" in a, box="box" in a, hood=ROOF["nuit"] if "hood" in a else None)
    elif k == "2":                                       # a pair of narrow windows
        for s in (-1, 1):
            window(b, F, cx + s * w / 4, y + 2.4, min(3.0, w / 2 - 1.4), 4.6, z, wood, lit="lit" in a, bars=2)
    elif k == "b":
        window(b, F, cx, y + .6, min(6, w - 2), 6.6, z, wood, lit="lit" in a)
        balcony(b, F, x0 + .4, x1 - .4, y + .1, 3.0, z, laundry="linge" in a)
    elif k == "o":
        moon(b, F, cx, y + 4.9, min(3.4, w / 2 - 1.2), z, col=VERMILION if not a else {"t": TEAL, "d": DARK}[a[0]])
    elif k == "l":
        lattice(b, F, x0 + .6, x1 - .6, y + 2.2, y + 7.4, z, wood, lit=bool(a))
    elif k == "v":                                       # a vent of slats, high
        lattice(b, F, cx - 1.6, cx + 1.6, y + h - 4.2, y + h - 1.6, z, wood)


def block(b, M, w, d, floors, wallc, roof, sides, recess=None, wood=None, plinth=STONE, ground=G, upper=U, y0=0, party="", bandc=None, solid=True):
    """A house block: w (x) by d (z) standing on M.
    sides = {"S": ["D|S:bols|W", "w|b|w"], ...}: a string per floor, a bay per code:
      ground   D door (D:r red, D:t teal), S:<goods>:<cloth> shop, L slats (L:lit), W window (W:lit:box),
               P plaster over boards, B boards, - nothing
      above    w window (:lit :box :hood), 2 a pair, b balcony (:linge), o round window, l slats, v vent
    recess = (side, studs): the ground floor set back there (the plan: shop windows set back).
    roof = ("gable", axis, rise, colour, {options}) | ("hip", rise, colour, {}) | ("irimoya", rise, colour)
         | ("terrace", {options}) | None. party: sides built against a neighbour (no bays, no eave)."""
    wallc = PLASTER[wallc] if isinstance(wallc, str) else wallc
    wood = wood or WOOD
    H = ground + (floors - 1) * upper
    rs, rz = recess or (None, 0)
    M = M @ T(0, y0, 0)
    b.box("Stone", M @ T(0, PLINTH / 2, 0), (w + .7, PLINTH, d + .7), lambda p, c: speck(shade(plinth, .05 if c[1] > 0 else -.3), p, .1, .5), skip="-y")
    if rs:
        off = {"S": (0, -rz / 2), "N": (0, rz / 2), "E": (-rz / 2, 0), "W": (rz / 2, 0)}[rs]
        gw, gd = (w, d - rz) if rs in "NS" else (w - rz, d)
        if solid:
            b.solid(M, off[0], ground / 2, off[1], gw, ground, gd)
            if H > ground:
                b.solid(M, 0, (ground + H) / 2, 0, w, H - ground, d)
    elif solid:
        b.solid(M, 0, H / 2, 0, w, H, d)
    for s in "SENW":
        F, L = side(M, w, d, s)
        spec = sides.get(s, [])
        for fl in range(floors):
            fy = 0 if fl == 0 else ground + (fl - 1) * upper
            fh = ground if fl == 0 else upper
            z = -rz if (s == rs and fl == 0) else 0
            base = PLINTH if fl == 0 else 0
            wall(b, F, 0, L, fy, fy + fh, z, wallc if fl or s != rs else shade(wallc, -.12), foot=fl == 0)
            if s in party:
                continue
            codes = spec[min(fl, len(spec) - 1)].split("|") if spec else ["-"] * max(1, int(round(L / 9)))
            if spec and fl >= len(spec):
                codes = ["-"] * len(codes)
            n = len(codes)
            for k, code in enumerate(codes):
                bay(b, F, code, L * k / n, L * (k + 1) / n, fy + base, fh - base, z, wallc, wood)
            xs = [L * k / n for k in range(n + 1)]
            xs[0] += .45
            xs[-1] -= .45
            posts(b, F, xs, fy + base * .5, fy + fh, 0 if (s == rs and fl == 0) else z, .9, wood, plain=s != rs)
            if fl:
                rail(b, F, 0, L, fy, 0, 1.0, bandc or wood, .8, plain=s != rs)
        rail(b, F, 0, L, H - .4, 0, .9, shade(wood, -.2), .7, plain=True)
        if s == rs:                                     # the ceiling over the set-back front
            pc = b.pc("Timber")
            q = [pc.add(F @ Vector(v), shade(DARK, -.35)) for v in ((0, ground - .1, 0), (L, ground - .1, 0), (L, ground - .1, -rz), (0, ground - .1, -rz))]
            pc.face(*q)
            pc.face(*q[::-1])
            rail(b, F, 0, L, ground - .9, -.2, .8, wood, .6)
    R = M @ T(0, H, 0)
    if roof:
        kind = roof[0]
        opt = roof[-1] if isinstance(roof[-1], dict) else {}
        if kind == "gable":
            gable(b, R, w, d, roof[2], ROOF[roof[3]], roof[1], wallc=wallc, solid=solid, **opt)
        elif kind == "hip":
            hip(b, R, w, d, roof[1], ROOF[roof[2]], solid=solid, **opt)
        elif kind == "irimoya":
            rise = roof[1]
            long_x = w >= d
            tw, td = (w * .62, d * .40) if long_x else (w * .40, d * .62)
            hip(b, R, w, d, rise * .5, ROOF[roof[2]], top=(tw, td), solid=solid, curl=False, **opt)
            gable(b, R @ T(0, rise * .5 - .4, 0), tw, td, rise * .55, ROOF[roof[2]], "x" if long_x else "z", over=1.6, gend=1.4, wallc=wallc, solid=solid)
        elif kind == "terrace":
            terrace(b, R, w, d, solid=solid, **opt)
    return H


def yard(b, M, w, d, col=None, edge="S"):
    """The lot's own ground: gravel, its stone line."""
    b.box("Ground", M @ T(0, .12, 0), (w, .24, d), lambda p, c: speck(shade(col or rgb(176, 160, 130), 0), p, .08, .2), skip="-y")
    for s in edge:
        F, L = side(M, w, d, s)
        cobble_edge(b, F, .3, L - .3, -.8, seed=int(w + d))


def hedge(b, M, x0, x1, z, h=3.0, axis="x"):
    n = max(2, int(abs(x1 - x0) / 2.6))
    for k in range(n):
        t = x0 + (x1 - x0) * (k + .5) / n
        p = (t, h * .5, z) if axis == "x" else (z, h * .5, t)
        b.blob(M @ T(*p), (1.7, h * .62, 1.35) if axis == "x" else (1.35, h * .62, 1.7), LEAF[k % 2], 7, 4, .22, k)


def path_stones(b, M, pts):
    for k, (x, z) in enumerate(pts):
        b.cyl("Stone", M @ T(x, .1, z), 1.35 + .2 * (k % 3), .34, lambda p, y: speck(shade(STONE, .06), p, .1, .6), 7)


LOT = {}


def lot(name, what):
    def deco(fn):
        fn.what = what
        LOT[name] = fn
        return fn
    return deco


# ================================================================ the avenue, west side
@lot("M14", "L'auberge de la Porte : trois étages, galerie, grande lanterne ; on la voit en entrant")
def m14(b, M):                                          # 76 x 84, red; fronts E (the avenue) and N
    yard(b, M, 74, 82, edge="EN")
    # the main house, three floors, along the avenue
    H = block(b, M @ T(14, 0, 4), 40, 60, 3, "creme", ("irimoya", 13, "rouge", {}), {
        "E": ["W:lit|D:r|S:bols:vermillon|S:bols:vermillon|W:lit", "w:lit|b|b|b|w:lit", "2:lit|w|o|w|2:lit"],
        "N": ["W|D|W", "w|b:linge|w", "w|w|w"], "S": ["P|P|P", "w|-|w", "-|w|-"], "W": ["P|P|-|-|-", "w|-|-|-|-", "w|w|w|w|w"]},
        recess=("E", 2.6), bandc=VERMILION)
    # the low wing at the back, its terrace with tables
    block(b, M @ T(-21, 0, 14), 30, 40, 1, "ocre", ("terrace", {"gaps": "E"}), {"W": ["W|P|W|P"], "S": ["P|W|P"], "N": ["D|W|W"]}, party="E")
    for x, z in ((-28, 4), (-28, 16), (-16, 24)):
        b.cyl("Timber", M @ T(x, 11.3, z), .35, 2.2, DARK, 6)
        b.cyl("Timber", M @ T(x, 13.4, z), 1.9, .3, HONEY, 10, foot=True)
        umbrella(b, M @ T(x, 11.3, z), 4.2, 8, "vermillon" if x < -20 else "moutarde")
    F, L = side(M @ T(14, 0, 4), 40, 60, "E")
    great_lantern(b, F @ T(30, G + 9.2, 2.2), 2.0)
    blade(b, F, 6.0, G + 1.2, 9, "vermillon", 0, "bol")
    awning(b, F, 25, 47, G - .8, 3.6, 1.6, "vermillon")
    pipe(b, side(M @ T(14, 0, 4), 40, 60, "N")[0], 39, 1, H, 0)
    planter(b, M @ T(36, 0, -20), 2, 8)
    for z in (-14, 34):
        crates(b, M @ T(-30, 0, z - 20 if z > 0 else -34), int(z))
    hedge(b, M, -34, -8, -38, 3.2)


def umbrella(b, M, r=4, h=8, cloth="vermillon", solid=False):
    """A paper parasol."""
    b.rod("Timber", M @ Vector((0, 0, 0)), M @ Vector((0, h, 0)), .16, DARK, 5)
    pc = b.pc("Cloth")
    n = 12
    c = CLOTH[cloth]
    top = pc.add(M @ Vector((0, h + .9, 0)), shade(c, .2))
    under = pc.add(M @ Vector((0, h + .5, 0)), shade(c, -.4))
    ring = [pc.add(M @ Vector((math.cos(k / n * math.tau) * r, h - .7, math.sin(k / n * math.tau) * r)), shade(c if k % 2 else CLOTH["lin"], 0)) for k in range(n)]
    low = [pc.add(M @ Vector((math.cos(k / n * math.tau) * r, h - .72, math.sin(k / n * math.tau) * r)), shade(c, -.35)) for k in range(n)]
    for k in range(n):
        j = (k + 1) % n
        pc.face(top, ring[j], ring[k])
        pc.face(under, low[k], low[j])


def great_lantern(b, M, s=2.0):
    lantern(b, M, s, AMBER, light=True)


@lot("M13", "La tisserande et la libraire : deux maisons accolées, un pignon sur l'avenue")
def m13(b, M):                                          # 66 x 62, blue; fronts E; W on the gardens' lane
    yard(b, M, 64, 60, edge="EW")
    H1 = block(b, M @ T(12, 0, -14.5), 36, 26, 2, "ardoise", ("gable", "x", 9, "bleu", {}), {
        "E": ["S:tissus:ciel|D:t|S:tissus:ciel", "w:box|b|w:box"], "N": ["W|P|P|W", "w|w|-|w"], "W": ["P|W|P", "w|-|w"]}, recess=("E", 2.4), party="S")
    H2 = block(b, M @ T(12, 0, 13.5), 36, 30, 3, "rose", ("gable", "z", 9, "bleu", {}), {
        "E": ["L:lit|S:livres:prune|D", "2|o:t|2", "w:lit|w|w:lit"], "S": ["W|P|P|W", "w|-|-|w", "w|w|w|w"], "W": ["P|D|P", "w|w|w", "-|w|-"]}, recess=("E", 2.4), party="N")
    block(b, M @ T(-19.5, 0, 2), 25, 34, 1, "creme", ("gable", "z", 6, "nuit", {}), {"W": ["W|D|W|P"], "N": ["W|P"], "S": ["P|W"]}, party="E")
    F, _ = side(M @ T(12, 0, 13.5), 36, 30, "E")
    blade(b, F, 27.4, G + .6, 8, "prune", 0, "livre")
    F1, _ = side(M @ T(12, 0, -14.5), 36, 26, "E")
    awning(b, F1, 1, 9, 9.6, 3.2, 1.5, "ciel")
    awning(b, F1, 17, 25, 9.6, 3.2, 1.5, "ciel")
    cloths(b, M @ T(-19, 13.8, -20) @ Ry(0), 18)
    for x in (-28, -10):
        b.rod("Timber", M @ Vector((x, 0, -20)), M @ Vector((x, 14, -20)), .22, DARK, 5)
    dye_vats(b, M @ T(-20, 0, -21))
    hedge(b, M, -30, -8, 27, 3)


def dye_vats(b, M):
    for k, c in enumerate(("indigo", "corail", "moutarde")):
        b.cyl("Timber", M @ T(-6 + k * 5.4, 0, 0), 2.1, 2.2, lambda p, y: speck(shade(WOOD, -.1), p, .15, .9), 12, cap=False)
        b.cyl("Gear", M @ T(-6 + k * 5.4, 1.8, 0), 2.0, .1, CLOTH[c], 12)


@lot("M12", "Le comptoir HOTARU : les nouilles de l'angle, terrasse sur le toit, lanternes partout")
def m12(b, M):                                          # 66 x 68, green; the corner: N (market) and E (plaza)
    yard(b, M, 64, 66, edge="NE")
    # the counter: low, open on two sides, a terrace over it
    block(b, M @ T(13, 0, -16), 34, 30, 1, "safran", ("terrace", {"gaps": "W"}), {
        "E": ["S:bols:vermillon|S:bols:vermillon|D:r"], "N": ["S:bols:vermillon|S:bols:vermillon|S:bols:vermillon"]}, recess=("E", 3.0), party="W")
    FN, _ = side(M @ T(13, 0, -16), 34, 30, "N")
    awning(b, FN, 1, 33, G - .7, 3.2, 1.5, "vermillon")
    for k in range(6):
        lantern(b, FN @ T(3 + k * 5.6, G + 1.4, 1.2), 1.0, AMBER, light=k in (1, 4))
    b.box("Timber", FN @ T(17, G + 2.0, 1.0), (33, .3, .3), DARK)
    # the roof garden: tables, a pergola, the great bowl of the sign
    R = M @ T(13, G, -16)
    for x, z in ((-9, -6), (0, 5), (9, -5)):
        b.cyl("Timber", R @ T(x, .3, z), .3, 2.0, DARK, 6)
        b.cyl("Timber", R @ T(x, 2.2, z), 1.7, .28, HONEY, 10, foot=True)
        for q in range(3):
            b.cyl("Gear", R @ T(x + math.cos(q * 2.1) * 2.9, .3, z + math.sin(q * 2.1) * 2.9), .75, 1.3, CLOTH["indigo"], 8)
    big_bowl(b, R @ T(12.4, 2.4, -10.5), 4.2)
    pergola(b, R @ T(-3, 0, 3), 22, 16, 9.5)
    # the house behind, the kitchen's chimney
    H = block(b, M @ T(-17, 0, -8), 26, 46, 2, "creme", ("gable", "z", 8, "vert", {}), {
        "N": ["W:lit|D|W:lit", "w|b|w"], "W": ["P|W|P|W|P", "w|-|w|-|w"], "S": ["P|P|P", "w|-|w"], "E": ["-|-|-|P|W", "-|-|w|w|w"]})
    block(b, M @ T(12, 0, 16.5), 32, 27, 2, "sauge", ("gable", "x", 7.5, "vert", {}), {"E": ["L|D|L", "l|w:box|l"], "S": ["W|P|W", "w|w|w"], "W": ["-|-|-", "-|-|w"]}, party="N")
    chimney(b, M @ T(-22, H + 2, -20), 2.2, 12)
    F, _ = side(M @ T(12, 0, 16.5), 32, 27, "E")
    blade(b, F, 24, G + .8, 7.5, "vermillon", 0, "bol")


def big_bowl(b, M, r=4):
    """The sign seen from the plaza: a bowl as big as a cart, its steam a curl of copper."""
    b.lathe("Gear", M, [(r * .42, 0), (r * .46, .5), (r * .5, .6), (r * .95, r * .62), (r, r * .8), (r * .93, r * .8)], lambda p, n: (INK, INK, CLOTH["vermillon"], CLOTH["vermillon"], shade(CLOTH["vermillon"], .15), INK)[n], 18)
    b.cyl("Gear", M @ T(0, r * .7, 0), r * .9, .2, rgb(238, 198, 120), 16)
    for k in range(7):
        a = k * .9
        b.blob(M @ T(math.cos(a) * r * .5, r * .82, math.sin(a) * r * .5), (r * .3, .35, r * .16), rgb(246, 226, 170), 6, 3, .1, k, "Gear")
    for s in (-.18, .18):
        b.rod("Timber", M @ Vector((s * r, r * .7, 0)), M @ Vector((r * (.85 + s), r * 1.9, -r * .5)), .16, HONEY, 5)
    pts = [Vector((math.sin(t * 2.6) * r * .28 - r * .3, r * (.95 + t * .32), 0)) for t in [k * .5 for k in range(8)]]
    for p, q in zip(pts, pts[1:]):
        b.rod("Metal", M @ p, M @ q, .22, COPPER, 5)


def pergola(b, M, w, d, h):
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.box("Timber", M @ T(sx * w / 2, h / 2, sz * d / 2), (.6, h, .6), DARK, skip="-y")
    for sz in (-1, 1):
        b.box("Timber", M @ T(0, h, sz * d / 2), (w + 2, .6, .6), WOOD)
    n = int(w / 2.4)
    for k in range(n + 1):
        b.box("Timber", M @ T(-w / 2 + w * k / n, h + .5, 0), (.4, .5, d + 2), HONEY)
    for k in range(9):
        b.blob(M @ T(-w / 2 + w * ((k * 5) % 9 + .5) / 9, h + 1.1, -d / 2 + d * ((k * 7) % 9 + .5) / 9), (2.3, .9, 1.9), LEAF[k % 3], 7, 3, .3, k)
        if k % 2 == 0:
            b.blob(M @ T(-w / 2 + w * ((k * 5) % 9 + .5) / 9, h - .5, -d / 2 + d * ((k * 7) % 9 + .9) / 9), (.5, 1.1, .5), FLOWERS[4], 6, 4, .1, k)
    for sz in (-1, 1):
        for k in range(3):
            lantern(b, M @ T(-w / 3 + w / 3 * k, h - .5, sz * d / 2), .7)


def chimney(b, M, r=2, h=10, solid=True):
    b.box("Stone", M @ T(0, h / 2, 0), (r * 2, h, r * 2), lambda p, c: speck(shade(PLASTER["brique"], -.1 if c[1] > 0 else -.25), p, .12, .4), skip="-y")
    b.box("Stone", M @ T(0, h + .3, 0), (r * 2 + .8, .7, r * 2 + .8), STONE_DARK)
    for s in (-1, 1):
        b.cyl("Metal", M @ T(s * r * .45, h + .6, 0), r * .36, 1.6, COPPER, 8)
    if solid:
        b.solid(M, 0, h / 2, 0, r * 2, h, r * 2)


# ================================================================ the avenue, east side
@lot("M15", "Le forgeron : la forge ouverte sur la rue, une cheminée haute, un kunaï géant en enseigne")
def m15(b, M):                                          # 50 x 58, brown; W the avenue, N the cross street
    yard(b, M, 48, 56, edge="WN")
    H = block(b, M @ T(4, 0, 12), 34, 28, 2, "brique", ("gable", "x", 9, "brun", {}), {
        "W": ["S:lames:prune|D|S:lames:prune", "w|b|w"], "S": ["W|P|P|W", "w|w|-|w"], "E": ["P|W|P", "w|-|w"], "N": ["-|-|-|-", "w|-|-|w"]}, recess=("W", 2.4), party="N")
    # the forge: a lean roof on posts, its hearth
    forge(b, M @ T(3, 0, -14.5), 36, 23)
    chimney(b, M @ T(14, 0, -7), 2.6, 32)
    F, _ = side(M @ T(4, 0, 12), 34, 28, "W")
    kunai_sign(b, F @ T(14, G + 9.8, 2.4), 3.0)
    crates(b, M @ T(-20, 0, 20), 5)
    pipe(b, side(M @ T(4, 0, 12), 34, 28, "S")[0], 1.4, 1, H)


def forge(b, M, w, d):
    h = 13
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.beam(M @ T(sx * (w / 2 - 1), h / 2, sz * (d / 2 - 1)), (1.2, h, 1.2), DARK)
    gable(b, M @ T(0, h, 0), w - 1, d - 4, 6.5, ROOF["brun"], "x", over=2.2, gend=1.2, wallc=shade(PLASTER["brique"], -.2))
    for sz in (-1, 1):
        b.beam(M @ T(0, h - .4, sz * (d / 2 - 2)), (w - 1, .9, .8), WOOD)
    # the hearth and its glow, the anvils, the racks
    b.box("Stone", M @ T(11, 2, 4), (8, 4, 6), lambda p, c: speck(STONE_DARK, p, .15, .5), skip="-y", solid=True)
    b.cyl("Light", M @ T(11, 4, 4), 2.2, .4, rgb(255, 120, 40), 10)
    for x in (-10, -2):
        b.box("Timber", M @ T(x, .9, 2), (2, 1.8, 2), DARK, skip="-y")
        b.box("Metal", M @ T(x, 2.3, 2), (3.2, 1.0, 1.3), STONE_DARK)
        b.rod("Metal", M @ Vector((x + 1.4, 2.5, 2)), M @ Vector((x + 2.9, 2.6, 2)), .45, STONE_DARK, 6, .08)
    b.box("Timber", M @ T(-3, 4, 9.4), (20, .4, .5), HONEY)
    b.box("Timber", M @ T(-3, 7, 9.4), (20, .4, .5), HONEY)
    for k in range(9):
        b.rod("Metal", M @ Vector((-12 + k * 2.2, 3, 9.1)), M @ Vector((-12 + k * 2.2, 8.6, 9.1)), .12, rgb(170, 176, 184), 4)
        b.box("Metal", M @ T(-12 + k * 2.2, 8.4, 9.1), (.7, 1.8, .16), rgb(190, 196, 204))


def kunai_sign(b, M, s=3.0):
    """A kunai as tall as a door, hung point down."""
    blade_ = rgb(120, 128, 140)
    pc = b.pc("Metal")
    for sg in (1, -1):
        v = [pc.add(M @ Vector((x * s, y * s, sg * z * s)), shade(blade_, k)) for x, y, z, k in ((0, 0, .1, .25), (-.42, -.55, 0, -.2), (0, -2.2, 0, .1), (.42, -.55, 0, -.1), (0, -.5, .16, .3))]
        for f in ((0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)):
            pc.face(*(f if sg > 0 else f[::-1]) and [v[k] for k in (f if sg > 0 else f[::-1])])
    b.rod("Cloth", M @ Vector((0, 0, 0)), M @ Vector((0, 1.0 * s, 0)), .13 * s, CLOTH["prune"], 7)
    n = 10
    for k in range(n):
        a, c = k / n * math.tau, (k + 1) / n * math.tau
        b.rod("Metal", M @ Vector((math.cos(a) * .3 * s, (1.32 + math.sin(a) * .3) * s, 0)), M @ Vector((math.cos(c) * .3 * s, (1.32 + math.sin(c) * .3) * s, 0)), .08 * s, blade_, 5)
    b.box("Timber", M @ T(0, 1.75 * s, -1.0), (.5, .5, 3.4), DARK)


@lot("M16", "La maison de thé : une véranda, un jardin clos, le toit-terrasse sous le grand arbre à lanternes")
def m16(b, M):                                          # 68 x 56, green; W the avenue
    yard(b, M, 66, 54, col=rgb(168, 170, 128), edge="W")
    H = block(b, M @ T(12, 0, 0), 38, 44, 2, "sauge", ("irimoya", 11, "vert", {}), {
        "W": ["L:lit|S:jarres:mousse|D:t|S:jarres:mousse|L:lit", "l:1|b|o:t|b|l:1"], "N": ["W|P|W|P", "w|w|w|w"], "S": ["P|W|P|W", "w|w|w|w"], "E": ["P|P|D|P|P", "w|-|w|-|w"]}, recess=("W", 3))
    # the veranda and its garden in front
    F, L = side(M @ T(12, 0, 0), 38, 44, "W")
    b.box("Timber", F @ T(22, 1.0, 3.4), (40, .6, 6), lambda p, c: speck(shade(HONEY, .04 if c[1] > 0 else -.4), p, .1, .6))
    b.solid(F, 22, .8, 3.4, 40, 1.4, 6)
    lean(b, F, 1, 43, G - .4, 6.4, 2.6, ROOF["vert"], 0, solid=True)
    for x in (2, 12, 32, 42):
        b.beam(F @ T(x, 4.4, 5.8), (.7, 7.4, .7), WOOD)
    for x in (7, 17, 27, 37):
        lantern(b, F @ T(x, 7.9, 5.4), .85, light=x in (7, 37))
    G0 = M @ T(-22, 0, 0)
    pond(b, G0 @ T(0, 0, 10), 6.5, 5)
    path_stones(b, G0, [(-9, -3), (-5.5, -4), (-2, -3.4), (1.5, -3.8), (5, -3.2)])
    bamboo(b, G0 @ T(-5, 0, -19), 9, 20, 3.4)
    bamboo(b, G0 @ T(5, 0, -21), 6, 16, 2.4)
    hedge(b, G0, 2, 25, -9.2, 2.8, "z")
    hedge(b, G0, -25, -8, -9.2, 2.8, "z")
    kettle(b, M @ T(12, H + 9.5, 0), 3.2)


def pond(b, M, rx, rz):
    n = 16
    pc = b.pc("Panes")
    c = pc.add(M @ Vector((0, .3, 0)), rgb(70, 128, 130))
    ring = [pc.add(M @ Vector((math.cos(k / n * math.tau) * rx, .3, math.sin(k / n * math.tau) * rz)), rgb(94, 156, 146)) for k in range(n)]
    for k in range(n):
        pc.face(c, ring[(k + 1) % n], ring[k])
    for k in range(n):
        a = (k + .5) / n * math.tau
        b.blob(M @ T(math.cos(a) * (rx + .7), .35, math.sin(a) * (rz + .7)), (1.1, .6 + .25 * (k % 3), .95), shade(STONE, -.08 * (k % 3)), 6, 3, .3, k, "Stone")
    for k in range(4):
        b.cyl("Green", M @ T(math.cos(k * 1.9) * rx * .5, .36, math.sin(k * 1.9) * rz * .5), .8, .05, LEAF[2], 7)


def kettle(b, M, r=3):
    """The tea house's roof sign: a copper kettle."""
    b.lathe("Metal", M, [(r * .7, 0), (r, r * .4), (r * .96, r * .9), (r * .55, r * 1.25), (r * .4, r * 1.3)], lambda p, n: shade(COPPER, (-.3, 0, .1, .05, -.1)[n]), 14)
    b.blob(M @ T(0, r * 1.45, 0), (r * .16, r * .16, r * .16), BRASS, 6, 4, 0, piece="Metal")
    b.rod("Metal", M @ Vector((-r * .8, r * .55, 0)), M @ Vector((-r * 1.55, r * 1.2, 0)), r * .2, COPPER, 7, r * .11)
    for k in range(6):
        a, c = math.pi * k / 6, math.pi * (k + 1) / 6
        b.rod("Metal", M @ Vector((math.cos(a) * r * .8, r * (1.2 + math.sin(a) * .85), 0)), M @ Vector((math.cos(c) * r * .8, r * (1.2 + math.sin(c) * .85), 0)), r * .07, DARK, 5)


# ================================================================ between the plaza and the council
@lot("M01", "Le guetteur : une tour étroite, son balcon tout en haut, un mât à fanions")
def m01(b, M):                                          # 40 x 58, blue; E the council's way
    yard(b, M, 38, 56, edge="E")
    H = block(b, M @ T(3, 0, -11), 26, 28, 3, "creme", ("hip", 8, "bleu", {}), {
        "E": ["L|D:t|L", "w|b|w", "b|o:t|b"], "N": ["W|P|W", "w|-|w", "w|w|w"], "W": ["P|W|P", "w|-|w", "w|b|w"], "S": ["-|-|-", "-|-|-", "w|b|w"]}, recess=("E", 2.2))
    block(b, M @ T(2, 0, 15), 28, 22, 1, "ardoise", ("gable", "x", 6.5, "bleu", {}), {"E": ["S:livres:indigo|D"], "S": ["W|P|W"], "W": ["P|W"]}, party="N")
    b.rod("Timber", M @ Vector((3, H + 7, -11)), M @ Vector((3, H + 24, -11)), .3, DARK, 6)
    for k in range(4):
        pennant(b, M @ T(3, H + 22 - k * 3.4, -11), 4.4 - k * .5, ("vermillon", "moutarde", "ciel", "lin")[k], 40 + k * 14)
    F, _ = side(M @ T(2, 0, 15), 28, 22, "E")
    awning(b, F, .6, 10.6, 9.4, 3.0, 1.4, "indigo")
    planter(b, M @ T(-14, 0, 24), 8, 2.4)


def pennant(b, M, w, cloth, yaw=0):
    pc = b.pc("Cloth")
    M = M @ Ry(yaw)
    c = CLOTH[cloth]
    for sg in (1, -1):
        v = [pc.add(M @ Vector(p), shade(c, k)) for p, k in (((0, .9, 0), 0), ((0, -.9, 0), -.15), ((w * .5, -.4, .3), .05), ((w * .5, .7, .3), .05), ((w, .1, -.1), 0))]
        for f in ((0, 1, 2, 3), (3, 2, 4)):
            pc.face(*[v[k] for k in (f if sg > 0 else f[::-1])])


@lot("M02", "Le théâtre des masques : façade haute, grand masque de cuivre, deux loges")
def m02(b, M):                                          # 56 x 70, red; W the council's way
    yard(b, M, 54, 68, edge="W")
    H = block(b, M @ T(2, 0, 2), 42, 46, 2, "safran", ("gable", "x", 12, "rouge", {"over": 3.0}), {
        "W": ["P|D:r|D:r|D:r|P", "l:1|-|-|-|l:1"], "N": ["W|P|P|W", "w|-|-|w"], "S": ["W|P|P|W", "w|-|-|w"], "E": ["P|D|P", "w|w|w"]}, recess=("W", 3.2), ground=12, upper=13, bandc=VERMILION)
    F, L = side(M @ T(2, 0, 2), 42, 46, "W")
    mask(b, F @ T(23, 21.5, 1.0), 5.0)
    lean(b, F, 8, 38, 12.6, 4.4, 2.0, ROOF["rouge"], 0, solid=True)
    for x in (9, 16, 30, 37):
        nobori(b, F @ T(x, 0, 5.4), 15, ("vermillon", "moutarde")[int(x) % 2])
    for z, s in ((-29, "N"), (31, "S")):
        block(b, M @ T(4, 0, z), 34, 13 if z > 0 else 14, 1, "brique", ("gable", "x", 5, "rouge", {"over": 1.8}), {"W": ["D"], s: ["W|P|W|P"], "E": ["P"]}, party="S" if z < 0 else "N")


def mask(b, M, r=5):
    """A theatre mask, half smile, half frown: ours."""
    n = 18
    pc = b.pc("Metal")
    rows = []
    for (k, z) in ((1.0, 0), (.86, .9), (.5, 1.7), (.0, 2.0)):
        ring = []
        for q in range(n):
            a = q / n * math.tau
            y = math.sin(a) * r * k * (1.12 if math.sin(a) < 0 else .92)
            x = math.cos(a) * r * k * (.86 if math.sin(a) < 0 else 1)
            ring.append(pc.add(M @ Vector((x, y, z * r / 5)), shade(COPPER if x < 0 else BRASS, -.1 + .12 * z)))
        rows.append(ring)
    for i in range(3):
        for q in range(n):
            j = (q + 1) % n
            pc.face(rows[i][q], rows[i][j], rows[i + 1][j], rows[i + 1][q])
    for sx, tilt in ((-1, 14), (1, -14)):
        b.box("Gear", M @ T(sx * r * .36, r * .18, r * .33) @ Rz(tilt), (r * .42, r * .12, .5), INK)
        b.box("Metal", M @ T(sx * r * .36, r * .42, r * .33) @ Rz(-tilt), (r * .5, r * .12, .5), DARK)
    for k in range(6):
        t = -1 + 2 * (k + .5) / 6
        y = -r * .45 + (abs(t) * r * .22 if t < 0 else -abs(t) * r * .2)
        b.box("Gear", M @ T(t * r * .45, y, r * .32) @ Rz(-20 if t < 0 else -20), (r * .19, r * .13, .5), INK)


def nobori(b, M, h=14, cloth="vermillon"):
    """The tall narrow flag of a shop front."""
    b.rod("Timber", M @ Vector((0, 0, 0)), M @ Vector((0, h, 0)), .15, DARK, 5)
    b.box("Timber", M @ T(.85, h - .2, 0), (1.9, .16, .16), DARK)
    pc = b.pc("Cloth")
    c = CLOTH[cloth]
    for sg in (1, -1):
        rows = []
        for k in range(5):
            y = h - .4 - (h - 4.4) * k / 4
            s = .2 * math.sin(k * 1.4)
            rows.append([pc.add(M @ Vector((x, y, s * x)), shade(CLOTH["lin"] if k in (0, 4) else c, -.05 * (k % 2))) for x in (.1, 1.7)])
        for k in range(4):
            f = (rows[k][0], rows[k + 1][0], rows[k + 1][1], rows[k][1])
            pc.face(*(f if sg > 0 else f[::-1]))


@lot("M03", "La marchande de boulettes : un kiosque rond, son toit de paille")
def m03(b, M):                                          # 46 x 44, brown; S the plaza, W the west road
    yard(b, M, 44, 42, edge="SW")
    block(b, M @ T(8, 0, -7), 24, 24, 2, "creme", ("hip", 7, "brun", {}), {"S": ["W:lit|D|W:lit", "w|o|w"], "E": ["P|W|P", "w|-|w"], "N": ["W|P", "w|w"], "W": ["-|-", "w|w"]})
    # the round kiosk
    C = M @ T(-10, 0, 9)
    b.cyl("Stone", C, 9.4, 1.0, lambda p, y: speck(STONE, p, .1, .4), 16)
    b.solid(C, 0, .5, 0, 15, 1.0, 15)
    for k in range(8):
        a = (k + .5) / 8 * math.tau
        b.beam(C @ T(math.cos(a) * 7.6, 5, math.sin(a) * 7.6), (.7, 8.2, .7), WOOD)
    b.lathe("Timber", C @ T(0, 1, 0), [(5.0, 0), (5.2, 2.9), (5.7, 3.1)], lambda p, n: speck(shade(HONEY, (-.3, -.05, .1)[n]), p, .1, .5), 16)
    for k in range(10):
        a = k / 10 * math.tau
        for q in range(3):
            b.blob(C @ T(math.cos(a) * 4.6, 4.4 + q * .55, math.sin(a) * 4.6), (.3, .3, .3), (rgb(232, 150, 168), rgb(244, 236, 214), rgb(150, 178, 96))[q], 6, 4, 0, piece="Gear")
    b.lathe("Tiles", C @ T(0, 8.6, 0), [(11.2, 0), (8.4, 2.6), (4.6, 6.0), (1.2, 8.6), (.5, 9.4)], lambda p, n: speck(shade(ROOF["paille"], (-.3, -.05, .02, .08, .1)[n]), p, .16, .9), 20)
    b.solid(C, 0, 11, 0, 13, 4.6, 13)
    for k in range(8):
        a = (k + .5) / 8 * math.tau
        lantern(b, C @ T(math.cos(a) * 9.6, 8.4, math.sin(a) * 9.6), .8, light=k in (0, 4))


@lot("M04", "L'herboriste : une serre sur le toit, des bocaux en vitrine")
def m04(b, M):                                          # 62 x 40, green; S the plaza
    yard(b, M, 60, 38, edge="S")
    H = block(b, M @ T(-9, 0, -2), 38, 28, 2, "sauge", ("terrace", {"gaps": ""}), {
        "S": ["S:jarres:mousse|D:t|S:fleurs:mousse|L", "w:box|b|w:box|o:t"], "N": ["P|W|P|W", "w|-|-|w"], "W": ["W|P|W", "w|w|w"], "E": ["P|P|P", "-|-|-"]}, recess=("S", 2.6))
    greenhouse(b, M @ T(-11, H, -3), 24, 16)
    block(b, M @ T(20, 0, -1), 18, 26, 1, "creme", ("gable", "z", 6, "vert", {}), {"S": ["S:fleurs:moutarde|D"], "E": ["W|P|W"], "N": ["P|W"]}, party="W")
    F, _ = side(M @ T(-9, 0, -2), 38, 28, "S")
    awning(b, F, .8, 9, 9.7, 3.0, 1.4, "mousse")
    awning(b, F, 19.6, 28, 9.7, 3.0, 1.4, "mousse")
    blade(b, F, 37.4, G + .5, 7.5, "mousse", 0, "goutte")
    planter(b, M @ T(-16, 0, 17), 8, 2)
    planter(b, M @ T(20, 0, 17), 8, 2)


def greenhouse(b, M, w, d, h=8):
    """A glass house: copper bars, plants inside."""
    pc = b.pc("Panes")
    c = rgb(150, 196, 186)
    for s in "NESW":
        F, L = side(M, w, d, s)
        b.box("Timber", F @ T(L / 2, .8, -.2), (L, 1.6, .5), HONEY, skip="-y")
        n = int(L / 3)
        for k in range(n + 1):
            b.box("Metal", F @ T(L * k / n, h / 2, 0), (.24, h, .24), COPPER, skip="-y")
        b.box("Metal", F @ T(L / 2, h, 0), (L + .3, .3, .3), COPPER)
        b.box("Metal", F @ T(L / 2, h * .6, 0), (L, .2, .2), COPPER)
        for k in range(n):
            if (k + len(s)) % 3 != 1:
                b.panel("Panes", F, L * k / n + .15, L * (k + 1) / n - .15, 1.7, h - .2, -.05, shade(c, .1 * (k % 2)))
    for sg in (1, -1):
        v = [pc.add(M @ Vector(p), shade(c, k)) for p, k in (((-w / 2, h, sg * d / 2), 0), ((w / 2, h, sg * d / 2), 0), ((w / 2, h + 4, 0), .2), ((-w / 2, h + 4, 0), .2))]
        pc.face(*(v if sg > 0 else v[::-1]))
        for k in range(int(w / 3) + 1):
            x = -w / 2 + w * k / int(w / 3)
            b.rod("Metal", M @ Vector((x, h + .1, sg * d / 2)), M @ Vector((x, h + 4.1, 0)), .13, COPPER, 4)
    b.rod("Metal", M @ Vector((-w / 2 - .5, h + 4.2, 0)), M @ Vector((w / 2 + .5, h + 4.2, 0)), .3, COPPER, 6)
    for k in range(7):
        x = -w / 2 + w * (k + .5) / 7
        b.blob(M @ T(x, 3 + (k * 5 % 4), (k % 3 - 1) * d * .25), (1.9, 2.4, 1.9), LEAF[k % 3], 7, 4, .35, k)
    b.solid(M, 0, h / 2, 0, w, h, d)
    b.solid(M, 0, h + 2, d / 4, w, 4, d / 2, "W", 180)
    b.solid(M, 0, h + 2, -d / 4, w, 4, d / 2, "W", 0)


# ================================================================ between the council and the academy
@lot("M05", "Les dortoirs du nord : trois maisons en rang, une passerelle, du linge entre elles")
def m05(b, M):                                          # 38 x 86, blue; W and N
    yard(b, M, 36, 84, edge="WN")
    spec = ((-29, 24, 3, "ardoise", "z"), (1, 26, 2, "creme", "x"), (29, 22, 3, "rose", "z"))
    for k, (z, d, fl, c, ax) in enumerate(spec):
        block(b, M @ T(2, 0, z), 28, d, fl, c, ("gable", ax, 7.5, "bleu", {}), {
            "W": [("W|D|W", "D:t|S:livres:indigo", "W:lit|D")[k], ("w|b:linge|w", "w:box|b", "2|b:linge")[k], ("2|w|2", "w|w", "w|w")[k]], "E": ["P|W|P", "w|-|w", "w|b|w"],
            "N": ["W|P|W", "w|w|w", "w|-|w"], "S": ["P|P", "-|w", "w|w"]}, recess=("W", 2.0))
    for z in (-14.5, 16):
        cloths(b, M @ T(4, 17, z) @ Ry(0), 20)
        for x in (-6, 14):
            b.rod("Timber", M @ Vector((x, 0, z)), M @ Vector((x, 17.4, z)), .2, DARK, 5)
        crates(b, M @ T(8, 0, z - .5), int(z))
    pipe(b, side(M @ T(2, 0, 29), 28, 22, "S")[0], 27, 1, 30)


@lot("M06", "Les bains : une grande cheminée rayée, de la vapeur, un bassin sur le toit")
def m06(b, M):                                          # 52 x 66, red; W the council's garden
    yard(b, M, 50, 64, edge="W")
    H = block(b, M @ T(3, 0, 8), 38, 42, 2, "brique", ("irimoya", 12, "rouge", {}), {
        "W": ["L:lit|D:r|D:t|L:lit", "l:1|o|o:t|l:1"], "S": ["W|P|P|W", "l|w|w|l"], "E": ["P|D|P|P", "v|v|v|v"], "N": ["-|-|-", "-|-|-"]}, recess=("W", 2.8), bandc=VERMILION)
    F, L = side(M @ T(3, 0, 8), 38, 42, "W")
    gable(b, F @ T(21, G + .4, 1.6), 22, 7, 4.6, ROOF["rouge"], "x", over=1.2, gend=1.0, wallc=PLASTER["brique"], solid=False)
    noren(b, F @ T(15.8, 9.3, -1.2), 7.4, 3.6, "vermillon")
    noren(b, F @ T(26.2, 9.3, -1.2), 7.4, 3.6, "indigo")
    # the open bath, over the boiler house
    block(b, M @ T(3, 0, -21), 36, 17, 1, "blanc", ("terrace", {"gaps": "", "planks": True}), {"W": ["D|W"], "N": ["P|W|P|W"], "E": ["P|P"]}, party="S")
    bath(b, M @ T(-3, G, -21), 16, 9)
    striped_chimney(b, M @ T(16, G, -22), 2.3, 36)


def bath(b, M, w, d):
    for s in "NESW":
        F, L = side(M, w, d, s)
        b.box("Timber", F @ T(L / 2, 1.0, -.4), (L, 2.0, .8), lambda p, c: speck(shade(HONEY, .1 if c[1] > 0 else -.2), p, .1, .7), skip="-y")
    b.box("Panes", M @ T(0, 1.5, 0), (w - 1.4, .1, d - 1.4), rgb(126, 190, 184), skip="-y")
    b.solid(M, 0, 1, 0, w, 2, d)
    for k in range(3):
        b.blob(M @ T(-w / 2 - 1.8, .8, -d / 3 + k * d / 3), (.7, .8, .7), BRASS, 7, 4, 0, k, "Gear")


def striped_chimney(b, M, r, h):
    n = 9
    for k in range(n):
        b.cyl("Stone", M @ T(0, h * k / n, 0), r * (1 - .035 * k), h / n, lambda p, y, k=k: speck(PLASTER["brique"] if k % 2 else PLASTER["blanc"], p, .08, .5), 14, r2=r * (1 - .035 * (k + 1)), cap=k == n - 1)
    b.cyl("Metal", M @ T(0, h - .4, 0), r * .8, 1.2, COPPER, 14)
    b.solid(M, 0, h / 2, 0, r * 1.6, h, r * 1.6)


@lot("M07", "L'horloger : une petite maison, une grande horloge à eau contre son mur")
def m07(b, M):                                          # 36 x 64, brown; S towards the plaza, W
    yard(b, M, 34, 62, edge="WS")
    H = block(b, M @ T(1, 0, 10), 26, 32, 2, "ocre", ("gable", "z", 8.5, "brun", {}), {
        "S": ["S:jarres:moutarde|D", "w:box|o"], "W": ["W|P|W", "w|-|w"], "E": ["P|W|P", "w|w|w"], "N": ["P|P", "w|w"]}, recess=("S", 2.2))
    block(b, M @ T(1, 0, -18), 24, 18, 1, "creme", ("terrace", {"gaps": "S"}), {"W": ["W|D"], "N": ["W|P"], "E": ["P|W"]})
    water_wheel(b, M @ T(-14.2, 7.2, -18) @ Ry(90), 6.2)
    tank(b, M @ T(5, G, -19), 2.8, 5.5)


def water_wheel(b, M, r=6):
    n = 14
    for sz in (-1, 1):
        for k in range(n):
            a, c = k / n * math.tau, (k + 1) / n * math.tau
            b.rod("Timber", M @ Vector((math.cos(a) * r, math.sin(a) * r, sz * 1.1)), M @ Vector((math.cos(c) * r, math.sin(c) * r, sz * 1.1)), .28, WOOD, 4)
        for k in range(6):
            a = k / 6 * math.tau
            b.rod("Timber", M @ Vector((0, 0, sz * 1.1)), M @ Vector((math.cos(a) * r, math.sin(a) * r, sz * 1.1)), .22, HONEY, 4)
    for k in range(n):
        a = k / n * math.tau
        b.box("Timber", M @ T(math.cos(a) * (r - .3), math.sin(a) * (r - .3), 0) @ Rz(math.degrees(a)), (1.5, .24, 2.4), shade(HONEY, -.1))
    b.rod("Metal", M @ Vector((0, 0, -2)), M @ Vector((0, 0, 2)), .5, COPPER, 8)


@lot("M08", "Le marché couvert aux fleurs : une halle ouverte, sa lucarne")
def m08(b, M):                                          # 56 x 70, green; S the cross street, E the academy's way
    yard(b, M, 54, 68, edge="SE")
    hall(b, M @ T(0, 0, 9), 46, 40, "vert", goods=("fleurs", "fruits"))
    block(b, M @ T(0, 0, -24), 44, 16, 2, "creme", ("gable", "x", 6, "vert", {}), {"N": ["W|P|D|P|W", "w|w|b|w|w"], "E": ["W|P", "w|w"], "W": ["P|W", "w|w"], "S": ["-|-|-|-", "w|w|w|w"]})


def hall(b, M, w, d, color, goods=("fruits", "poissons")):
    """An open market hall: rows of posts, stalls between, a raised lantern roof."""
    h = 13
    b.box("Stone", M @ T(0, .4, 0), (w, .8, d), lambda p, c: speck(shade(STONE, .05), p, .08, .3), skip="-y")
    b.solid(M, 0, .4, 0, w, .8, d)
    nx = max(3, int(round(w / 13)) + 1)
    for k in range(nx):
        x = -w / 2 + 1.6 + (w - 3.2) * k / (nx - 1)
        for sz in (-1, 1):
            b.beam(M @ T(x, h / 2 + .6, sz * (d / 2 - 1.6)), (1.3, h - .8, 1.3), VERMILION if k in (0, nx - 1) else WOOD)
            b.solid(M, x, h / 2, sz * (d / 2 - 1.6), 1.3, h, 1.3)
            b.box("Stone", M @ T(x, 1.2, sz * (d / 2 - 1.6)), (2.2, 1.2, 2.2), STONE_DARK, skip="-y")
    for sz in (-1, 1):
        b.beam(M @ T(0, h - .2, sz * (d / 2 - 1.6)), (w - 1, 1.2, 1.0), WOOD)
    tw, td = w * .6, d * .36
    hip(b, M @ T(0, h, 0), w - 3, d - 3, 8, ROOF[color], over=1.9, top=(tw, td), curl=False)
    for s in "NESW":                                     # the clerestory
        F, L = side(M @ T(0, h + 7, 0), tw, td, s)
        lattice(b, F, 0, L, .6, 3.6, 0, WOOD, 1.4, lit=True)
    gable(b, M @ T(0, h + 10.8, 0), tw, td, 5, ROOF[color], "x", over=1.8, gend=1.4)
    b.solid(M, 0, h + 8.6, 0, tw, 4.4, td)
    # the stalls: islands of goods, on the slab
    k = 0
    for x in (-w * .24, w * .24):
        for z in (-d * .2, d * .2):
            g = goods[k % len(goods)]
            S = M @ T(x, .8, z)
            stall_island(b, S, w * .3, 5.2, g, ("moutarde", "corail", "ciel", "mousse")[k % 4])
            k += 1
    for x in (-w * .25, 0, w * .25):
        lantern(b, M @ T(x, h - .8, 0), 1.2, light=x == 0)


def stall_island(b, M, w, d, goods, cloth):
    b.box("Timber", M @ T(0, 1.5, 0), (w, 3, d), lambda p, c: speck(shade(WOOD, .1 if c[1] > 0 else -.15), p, .1, .7), skip="-y", solid=True)
    n = int(w / 1.7)
    for sz in (-1, 1):
        for k in range(n):
            x = -w / 2 + w * (k + .5) / n
            Mk = M @ T(x, 3.05, sz * d * .24)
            if goods == "fruits":
                for q in range(5):
                    b.blob(Mk @ T(-.4 + .4 * (q % 3), .3, -.35 + .5 * (q // 3)), (.3, .28, .3), (rgb(226, 124, 52), rgb(196, 54, 44), rgb(150, 176, 70), rgb(236, 196, 80))[k % 4], 5, 3, 0, q, "Gear")
            elif goods == "poissons":
                b.box("Gear", Mk @ T(0, .1, 0), (1.45, .2, 1.8), rgb(214, 230, 234), skip="-y")
                b.blob(Mk @ T(0, .36, 0), (.32, .22, .8), rgb(150, 172, 188) if k % 2 else rgb(222, 122, 92), 6, 3, 0, k, "Gear")
            else:
                b.blob(Mk @ T(0, .5, 0), (.75, .8, .7), LEAF[k % 3], 6, 4, .3, k)
                b.blob(Mk @ T(.1, 1.15, .1), (.42, .36, .42), FLOWERS[k % 5], 6, 3, .1, k, "Gear")
    b.box("Cloth", M @ T(0, 2.3, 0), (w + .2, 1.5, d + .2), shade(CLOTH[cloth], -.05), skip="+y-y")


@lot("M09", "La poste aux oiseaux : le grand pigeonnier sur le toit")
def m09(b, M):                                          # 72 x 76, blue; W the academy's way, S the cross street, E the road
    yard(b, M, 70, 74, edge="WSE")
    H = block(b, M @ T(-9, 0, 6), 46, 52, 2, "ardoise", ("hip", 10, "bleu", {"top": (20, 22)}), {
        "W": ["W:lit|S:livres:indigo|D:t|S:livres:indigo|W:lit", "w|b|o:t|b|w"], "S": ["W|D|L|W", "w:box|b|w|w:box"], "N": ["P|W|W|P", "w|-|-|w"], "E": ["-|-|P|W", "w|w|w|w"]}, recess=("W", 2.8))
    dovecote(b, M @ T(-9, H + 9.6, 6), 16, 18)
    block(b, M @ T(24, 0, -8), 18, 44, 1, "creme", ("gable", "z", 6.5, "bleu", {}), {"E": ["W|D|P|W"], "N": ["W|P"], "S": ["P|W"]}, party="W")
    block(b, M @ T(-8, 0, -29), 42, 13, 1, "creme", ("gable", "x", 5, "nuit", {"over": 1.8}), {"N": ["W|P|D|P|W"], "W": ["P"]}, party="SE")
    F, _ = side(M @ T(-9, 0, 6), 46, 52, "W")
    blade(b, F, 11, G + .5, 8, "ciel", 0, "livre")
    crates(b, M @ T(18, 0, 24), 9)
    crates(b, M @ T(24, 0, 28), 11)


def dovecote(b, M, w, h):
    """A tower of pigeonholes: the birds carry the village's letters."""
    b.box("Plaster", M @ T(0, h / 2, 0), (w, h, w), lambda p, c: speck(shade(PLASTER["blanc"], -.05 if c[1] > 0 else -.22), p, .05, .2), skip="-y")
    for s in "NESW":
        F, L = side(M, w, w, s)
        for j in range(3):
            y = 2.8 + j * 4.6
            b.box("Timber", F @ T(L / 2, y - .5, .6), (L - 1, .3, 1.5), HONEY, skip="-z")
            for k in range(4):
                x = 2.3 + (L - 4.6) * k / 3
                pc = b.pc("Panes")
                c = pc.add(F @ Vector((x, y + 1.2, .06)), INK)
                ring = [pc.add(F @ Vector((x + math.cos(q / 8 * math.tau) * 1.0, y + 1.2 + math.sin(q / 8 * math.tau) * 1.2, .06)), INK) for q in range(8)]
                for q in range(8):
                    pc.face(c, ring[q], ring[(q + 1) % 8])
                if (j * 3 + k) % 4 == 1:
                    bird(b, F @ T(x, y - .1, .9), .8)
        posts(b, F, (.4, L - .4), 0, h, 0, .9)
    b.solid(M, 0, h / 2, 0, w, h, w)
    hip(b, M @ T(0, h, 0), w, w, 9, ROOF["bleu"], over=2.4, rib=2.0)


def bird(b, M, s=.8):
    b.blob(M @ T(0, .45 * s, 0), (.32 * s, .36 * s, .6 * s), rgb(230, 228, 220), 6, 4, 0, piece="Gear")
    b.blob(M @ T(0, .95 * s, .42 * s), (.2 * s, .22 * s, .22 * s), rgb(236, 234, 228), 5, 3, 0, piece="Gear")
    b.rod("Gear", M @ Vector((0, .93 * s, .6 * s)), M @ Vector((0, .88 * s, .86 * s)), .07 * s, BRASS, 4, .01)


# ================================================================ along the east road
@lot("M10", "Les maisons du rempart, côté rouge : trois façades étroites qui se tiennent")
def m10(b, M):                                          # 34 x 94, red; W the road
    yard(b, M, 32, 92, edge="W")
    spec = ((-32, 24, 2, "creme"), (-7, 24, 3, "safran"), (18, 24, 2, "rose"), (37.5, 13, 1, "brique"))
    for k, (z, d, fl, c) in enumerate(spec):
        block(b, M @ T(2, 0, z), 24, d, fl, c, ("gable", "z" if k != 1 else "x", 7 if k < 3 else 4.5, "rouge", {"gend": .5, "over": 2.2}), {
            "W": [("W|D|W", "S:tissus:corail|D:r|L", "L:lit|D|W", "D")[k], ("w|b|w", "w|o|w", "w:box|w:box|b", "-")[k], ("-", "b|w|b", "-", "-")[k]],
            "E": ["P|W|P", "w|-|w", "w|w|w"], "N": ["W|P", "w|w", "w|w"], "S": ["P|W", "w|w", "w|w"]}, recess=("W", 1.8), party=("S", "NS", "NS", "N")[k])
    F, _ = side(M @ T(2, 0, -7), 24, 24, "W")
    blade(b, F, 23, G + .6, 7, "corail", 0, "fil")
    pipe(b, side(M @ T(2, 0, 37.5), 24, 13, "S")[0], 2, 1, 11)


@lot("M11", "Les maisons du rempart, côté brun : l'atelier de marionnettes, ses pantins au balcon")
def m11(b, M):                                          # 36 x 82, brown; W the road
    yard(b, M, 34, 80, edge="W")
    H = block(b, M @ T(2, 0, -22), 26, 30, 2, "ocre", ("gable", "x", 8, "brun", {}), {
        "W": ["S:jarres:prune|D|S:tissus:prune", "w|b|w"], "N": ["W|P", "w|w"], "E": ["P|W|P", "w|-|w"], "S": ["-|-", "w|w"]}, recess=("W", 2.2))
    block(b, M @ T(2, 0, 12), 26, 34, 3, "creme", ("gable", "z", 7.5, "brun", {}), {
        "W": ["L|D:t|L:lit|W", "w|b:linge|w|2", "2|w|o:d|w"], "N": ["-|-", "w|w", "w|w"], "E": ["P|W|P", "w|-|w", "w|w|w"], "S": ["W|P", "w|w", "w|w"]}, recess=("W", 2.0))
    F, _ = side(M @ T(2, 0, -22), 26, 30, "W")
    for x, c in ((12.4, "vermillon"), (17.6, "ciel")):
        puppet(b, F @ T(x, G + 7.2, 3.6), c)
    planter(b, M @ T(-14, 0, 35), 2, 8, kind="haie")


def puppet(b, M, cloth):
    """A wooden puppet on its strings."""
    c = CLOTH[cloth]
    b.blob(M @ T(0, -1.0, 0), (.5, .6, .5), rgb(226, 190, 146), 7, 4, 0, piece="Gear")
    b.lathe("Cloth", M @ T(0, -3.4, 0), [(1.0, 0), (.7, .9), (.36, 1.9)], c, 8)
    for s in (-1, 1):
        b.rod("Timber", M @ Vector((s * .4, -1.8, 0)), M @ Vector((s * 1.3, -2.5, .3)), .13, HONEY, 4)
        b.rod("Timber", M @ Vector((s * .35, -3.3, 0)), M @ Vector((s * .4, -4.6, .1)), .14, HONEY, 4)
        b.rod("Cloth", M @ Vector((s * 1.3, -2.5, .3)), M @ Vector((s * .8, .7, 0)), .03, INK, 3)
    b.box("Timber", M @ T(0, .8, 0), (2.4, .2, .3), DARK)


# ================================================================ the market and the gardens
@lot("M17", "La halle du marché : la grande charpente, poissons et fruits, ouverte des deux côtés")
def m17(b, M):                                          # 70 x 82, blue; N the market, W the gardens' way
    yard(b, M, 68, 80, edge="NW")
    hall(b, M @ T(0, 0, -14), 60, 46, "bleu", goods=("poissons", "fruits", "fruits", "poissons"))
    block(b, M @ T(-4, 0, 26), 50, 22, 2, "creme", ("gable", "x", 7.5, "bleu", {}), {"S": ["W|P|D|P|W", "w|w|b:linge|w|w"], "W": ["W|P", "w|w"], "E": ["P|W", "w|w"], "N": ["-|-|-|-", "w|-|-|w"]})
    fish_sign(b, M @ T(0, 13 + 17.5, -14), 7)
    for x in (-28, 24):
        barrel(b, M @ T(x, 0, -38.5))
        barrel(b, M @ T(x + 3, 0, -38.2))


def fish_sign(b, M, s=6):
    """Two carps chasing each other, on the hall's ridge: seen from the hospital's roof."""
    b.rod("Timber", M @ Vector((0, -2, 0)), M @ Vector((0, s * .9, 0)), .35, DARK, 6)
    for k, c in enumerate((CLOTH["vermillon"], COPPER)):
        m = M @ T(0, s * .62, 0) @ Rz(180 * k)
        for i in range(7):
            a = -.2 + i * .42
            r = s * .52
            w = (.28, .55, .7, .72, .6, .42, .2)[i] * s * .28
            p = Vector((math.cos(a) * r, math.sin(a) * r, 0))
            b.blob(m @ T(*p), (w * 1.15, w * 1.15, w * .75), shade(c, .12 if i % 2 else -.05), 7, 4, 0, i, "Gear")
        for q in (-1, 1):
            a = -.2 - .55
            b.rod("Gear", m @ Vector((math.cos(-.2) * s * .52, math.sin(-.2) * s * .52, 0)), m @ Vector((math.cos(a) * s * (.52 + q * .12), math.sin(a) * s * (.52 + q * .12), 0)), .5, c, 5, .12)


@lot("M18", "Les logis du jardin : quatre petites portes, des pots, un escalier dehors")
def m18(b, M):                                          # 52 x 80, red; N the gardens' lane
    yard(b, M, 50, 78, edge="NW")
    H = block(b, M @ T(2, 0, -20), 40, 28, 2, "rose", ("gable", "x", 8, "rouge", {}), {
        "N": ["D|W:box|W:box|D:t", "b:linge|w|w|b:linge"], "W": ["P|W|P", "w|-|w"], "E": ["W|P|W", "w|-|w"], "S": ["-|-|-", "w|w|w"]}, recess=("N", 2.0))
    block(b, M @ T(4, 0, 16), 36, 36, 2, "creme", ("hip", 8.5, "rouge", {}), {
        "W": ["W|D:r|W|P", "w:box|b|w:box|w"], "S": ["P|W|W|P", "w|b:linge|b:linge|w"], "E": ["W|P|P|W", "w|w|w|w"], "N": ["-|-|-", "w|-|w"]}, recess=("W", 2.0))
    stairs(b, M @ T(-20.5, 0, -8), 4, G, 14)
    for z in (4, 12, 28):
        planter(b, M @ T(-21, 0, z + 3), 2, 5)
    hedge(b, M, -22, 22, 36.4, 3)


def stairs(b, M, w, h, run, yaw=0):
    """Wooden steps climbing toward -z of M over `run`."""
    M = M @ Ry(yaw)
    n = int(h / 1.1)
    for k in range(n):
        b.box("Timber", M @ T(0, h * (k + .5) / n, run / 2 - run * (k + .5) / n), (w, .4, run / n + .3), speck(HONEY, (k, 0, 0), .15, 1))
    for sx in (-1, 1):
        b.rod("Timber", M @ Vector((sx * w / 2, 0, run / 2)), M @ Vector((sx * w / 2, h, -run / 2)), .32, DARK, 5)
        b.rod("Timber", M @ Vector((sx * w / 2, 3.2, run / 2)), M @ Vector((sx * w / 2, h + 3.2, -run / 2)), .2, WOOD, 5)
        for t in (0, .33, .66, 1):
            b.rod("Timber", M @ Vector((sx * w / 2, h * t, run / 2 - run * t)), M @ Vector((sx * w / 2, h * t + 3.2, run / 2 - run * t)), .16, WOOD, 4)
    b.solid(M, 0, h / 2, 0, w, h, run, "W", 180)


@lot("M19", "Le tonnelier et la potière : des jarres hautes comme un homme, le four rond")
def m19(b, M):                                          # 68 x 74, brown; N the market, E the gardens' way
    yard(b, M, 66, 72, edge="NE")
    block(b, M @ T(-14, 0, -18), 32, 32, 2, "ocre", ("gable", "x", 9, "brun", {}), {
        "N": ["S:jarres:moutarde|D|S:jarres:moutarde", "w|b|w"], "W": ["P|W|P", "w|-|w"], "S": ["W|D|W", "w|w|w"], "E": ["-|-|-", "w|-|w"]}, recess=("N", 2.6), party="")
    block(b, M @ T(16, 0, -20), 26, 28, 1, "brique", ("terrace", {"gaps": "W"}), {"N": ["S:bols:corail|S:bols:corail"], "E": ["W|D|W"], "S": ["P|W"]}, recess=("N", 2.6), party="W")
    kiln(b, M @ T(-14, 0, 20), 9.5)
    for k, (x, z, s) in enumerate(((10, 6, 1.6), (15, 9, 1.25), (20, 5, 1.8), (13, 14, 1.1), (22, 14, 1.45), (17, 20, 1.7), (25, 22, 1.2), (8, 24, 1.35))):
        jar(b, M @ T(x, 0, z), s, k)
    for k, (x, z) in enumerate(((10, -26), (22, -14), (16, -20))):
        jar(b, M @ T(x, G + .3, z), 1.0 + .25 * k, k + 3)
    hedge(b, M, -32, 0, 34.4, 3)


def jar(b, M, s, k=0):
    c = (BRASS, shade(TEAL, .1), shade(CLOTH["corail"], -.25), shade(ROOF["brun"], .1), CLOTH["lin"])[k % 5]
    b.lathe("Gear", M, [(1.1 * s, 0), (2.0 * s, 1.6 * s), (1.9 * s, 3.0 * s), (1.0 * s, 3.9 * s), (1.15 * s, 4.3 * s)], lambda p, n: speck(shade(c, (-.35, -.05, .06, -.05, .12)[n]), p, .08, .4), 12)
    b.cyl("Gear", M @ T(0, 2.2 * s, 0), 2.02 * s, .4 * s, shade(CLOTH["lin"], -.1), 12, cap=False)
    b.solid(M, 0, 2 * s, 0, 3 * s, 4 * s, 3 * s)


def kiln(b, M, r=9):
    b.lathe("Stone", M, [(r, 0), (r * .98, r * .3), (r * .78, r * .68), (r * .42, r * .92), (r * .2, r * .98)], lambda p, n: speck(shade(PLASTER["brique"], (-.35, -.12, -.02, .04, .05)[n]), p, .14, .5), 18)
    b.cyl("Stone", M @ T(0, r * .95, 0), r * .2, r * .5, STONE_DARK, 10)
    F = M @ T(0, 0, r * .82)
    b.box("Stone", F @ T(0, 2.6, .4), (6.4, 5.2, 2.4), STONE_DARK, skip="-y")
    b.panel("Light", F, -1.7, 1.7, .6, 4.0, 1.65, rgb(255, 128, 48))
    b.solid(M, 0, r * .35, 0, r * 1.5, r * .7, r * 1.5)


@lot("M20", "Les serres du jardinier : de hautes verrières, un verger en caisses")
def m20(b, M):                                          # 82 x 80, green; N the market, S the gardens' lane
    yard(b, M, 80, 78, col=rgb(150, 160, 112), edge="NS")
    block(b, M @ T(-20, 0, -20), 34, 32, 2, "sauge", ("gable", "z", 9, "vert", {}), {
        "N": ["S:fleurs:mousse|D:t|S:fruits:mousse", "w:box|b|w:box"], "W": ["P|W|P", "w|-|w"], "E": ["W|P|D", "w|w|w"], "S": ["W|P|W", "w|o:t|w"]}, recess=("N", 2.6))
    greenhouse(b, M @ T(18, 0, -18), 32, 26, 11)
    greenhouse(b, M @ T(-20, 0, 22), 34, 20, 9)
    for k in range(9):
        x, z = 4 + (k % 3) * 11, 10 + (k // 3) * 10
        planter(b, M @ T(x + 3, 0, z), 7, 4.4, 1.8, kind="haie" if k % 2 else "fleurs")
        if k % 2:
            small_tree(b, M @ T(x + 3, 1.8, z), 8 + k % 3, k)


def small_tree(b, M, h=9, k=0, flower=None):
    b.rod("Timber", M @ Vector((0, 0, 0)), M @ Vector((.5, h * .55, .2)), .42, WOOD, 6, .26)
    for q, (x, y, z, r) in enumerate(((0, .72, 0, .34), (.22, .62, .1, .24), (-.2, .66, -.08, .25), (.02, .9, .06, .24))):
        b.blob(M @ T(x * h, y * h, z * h), (r * h, r * h * .72, r * h), LEAF[(k + q) % 3], 8, 5, .28, k + q)
    for q in range(5):
        a = q * 1.9 + k
        b.blob(M @ T(math.cos(a) * h * .3, h * (.6 + .07 * q), math.sin(a) * h * .3), (.36, .36, .36), flower or (rgb(226, 124, 52), rgb(196, 54, 44))[k % 2], 5, 3, 0, q, "Gear")


@lot("M21", "La vieille demeure : une cour, un pin tordu, le pavillon sur pilotis")
def m21(b, M):                                          # 72 x 72, blue; N the gardens' lane
    yard(b, M, 70, 70, col=rgb(190, 180, 154), edge="N")
    block(b, M @ T(-3, 0, 14), 56, 28, 1, "blanc", ("irimoya", 13, "bleu", {}), {
        "N": ["L:lit|L:lit|D|L:lit|L:lit"], "S": ["W|P|W|P|W"], "E": ["W|P|W"], "W": ["W|P|W"]}, recess=("N", 4.0), ground=12)
    F, L = side(M @ T(-3, 0, 14), 56, 28, "N")
    b.box("Timber", F @ T(L / 2, 1.5, -1), (L, .6, 6), lambda p, c: speck(shade(HONEY, .05 if c[1] > 0 else -.4), p, .1, .5))
    b.solid(F, L / 2, 1.0, .6, L, 1.8, 3.2)
    pav = M @ T(-24, 0, -20)
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.beam(pav @ T(sx * 6, 7, sz * 6), (1.1, 14, 1.1), WOOD)
    b.box("Timber", pav @ T(0, 7, 0), (15, .7, 15), HONEY, solid=True)
    for s in "NESW":
        Fp, Lp = side(pav @ T(0, 7.3, 0), 14.6, 14.6, s)
        for y in (1.4, 2.8):
            b.box("Timber", Fp @ T(Lp / 2, y, -.2), (Lp, .3, .3), VERMILION)
    hip(b, pav @ T(0, 14, 0), 13, 13, 8, ROOF["bleu"], over=3)
    pine(b, M @ T(16, 0, -18), 17)
    for x, z, s in ((24, -8, 2.0), (10, -27, 1.6), (-8, -10, 1.5)):
        rock(b, M @ T(x, 0, z), s)
    pond(b, M @ T(2, 0, -16), 6, 4.5)
    for s, a, c in (("N", 0, 26), ("N", 44, 70)):
        Fw, Lw = side(M, 70, 70, s)
        low_wall(b, Fw, a, c, 6, -2.4)
    for s in "EW":
        Fw, Lw = side(M, 70, 70, s)
        low_wall(b, Fw, 0, Lw, 6, -1.4) if s == "W" else low_wall(b, Fw, 30, Lw, 6, -1.4)


def low_wall(b, F, x0, x1, h, z):
    """A garden wall: plaster on stone, its own little roof."""
    L = x1 - x0
    b.box("Stone", F @ T((x0 + x1) / 2, .8, z), (L, 1.6, 1.8), lambda p, c: speck(STONE_DARK, p, .12, .5), skip="-y")
    b.box("Plaster", F @ T((x0 + x1) / 2, h / 2 + .6, z), (L, h - 1.4, 1.2), lambda p, c: speck(shade(PLASTER["creme"], -.05 if c[1] > 0 else -.22), p, .05, .2), skip="-y")
    for s in (1, -1):
        m = F @ T(x1 if s < 0 else x0, 0, z) @ Ry(0 if s > 0 else 180)
        lean(b, m, 0, L, h + 1.0, 1.7, .9, ROOF["nuit"], 0, rib=1.6)
    b.solid(F, (x0 + x1) / 2, h / 2 + .5, z, L, h + 1, 2)


def rock(b, M, s=2):
    b.blob(M @ T(0, s * .5, 0), (s * 1.3, s, s * 1.05), shade(STONE, -.12), 7, 5, .38, int(s * 10), "Stone")
    b.blob(M @ T(s * .1, s * 1.15, 0), (s * .8, s * .28, s * .7), LEAF[1], 6, 3, .3, int(s * 7))


def pine(b, M, h=17):
    """A garden pine, bent by a gardener: pads of needles on a crooked trunk."""
    pts = [Vector((0, 0, 0)), Vector((1.6, h * .2, .4)), Vector((-.6, h * .42, 1.2)), Vector((2.2, h * .62, .2)), Vector((1.0, h * .82, -.6))]
    for k in range(4):
        b.rod("Timber", M @ pts[k], M @ pts[k + 1], .95 - .17 * k, shade(WOOD, -.12), 7, .8 - .17 * k)
    for k, (i, a, L, r) in enumerate(((1, 200, 6.5, 3.6), (2, 20, 6, 3.4), (2, 120, 5, 3.0), (3, 250, 5.4, 3.0), (3, 60, 4.6, 2.8), (4, 0, 0, 3.8))):
        p = pts[i]
        q = p + Vector((math.cos(math.radians(a)) * L, 1.2, math.sin(math.radians(a)) * L))
        if L:
            b.rod("Timber", M @ p, M @ q, .42, shade(WOOD, -.12), 5, .2)
        for t in range(3):
            an = t * 2.1 + k
            b.blob(M @ T(q.x + math.cos(an) * r * .5, q.y + .9 + .3 * t, q.z + math.sin(an) * r * .5), (r * .72, r * .3, r * .72), LEAF[0 if t < 2 else 1], 8, 4, .22, k * 3 + t)


@lot("M22", "La grande maison aux deux cours : un pont couvert relie les ailes, un cerisier au milieu")
def m22(b, M):                                          # 86 x 94, red; N the gardens' lane, E the gardens' way
    yard(b, M, 84, 92, col=rgb(188, 172, 140), edge="NE")
    block(b, M @ T(-24, 0, 0), 30, 78, 2, "creme", ("gable", "z", 10, "rouge", {}), {
        "E": ["W|D|L|L|D|W|P", "w|b|w|w|b|w|w"], "W": ["P|W|P|W|P|W|P", "w|-|w|-|w|-|w"], "N": ["W|D:r|W", "w|o|w"], "S": ["W|P|W", "w|w|w"]}, bandc=VERMILION)
    block(b, M @ T(22, 0, 22), 34, 34, 2, "safran", ("irimoya", 11, "rouge", {}), {
        "N": ["L:lit|D|L:lit", "w:box|b|w:box"], "E": ["W|S:tissus:corail|W", "w|b|w"], "S": ["P|W|P", "w|w|w"], "W": ["W|P|D", "w|w|w"]})
    # the covered bridge between them, over the court
    br = M @ T(-2, G, 22)
    b.box("Timber", br @ T(0, .1, 0), (15, .8, 9), HONEY, solid=True)
    for sz in (-1, 1):
        for x in (-6, 0, 6):
            b.beam(br @ T(x, 4, sz * 4), (.6, 8, .6), VERMILION)
        for y in (1.6, 3.0):
            b.box("Timber", br @ T(0, y, sz * 4), (15, .3, .3), VERMILION)
    gable(b, br @ T(0, 8, 0), 15, 8, 4, ROOF["rouge"], "x", over=1.6, gend=0, solid=True, curl=False)
    cherry(b, M @ T(18, 0, -18), 22)
    for k in range(5):
        a = k * 1.26
        rock(b, M @ T(18 + math.cos(a) * 8, 0, -18 + math.sin(a) * 7), 1.1 + .3 * (k % 3))
    path_stones(b, M, [(-6, -30), (-3, -26), (0, -21), (2, -16), (4, -10), (5, -4), (6, 2)])
    for s, a, c in (("N", 4, 30), ("E", 34, 88)):
        Fw, Lw = side(M, 84, 92, s)
        low_wall(b, Fw, a, c, 6, -2)


def cherry(b, M, h=20, flower=True):
    """A cherry tree in bloom: the only pink of the gardens."""
    b.rod("Timber", M @ Vector((0, 0, 0)), M @ Vector((1.0, h * .3, 0)), 1.5, shade(DARK, .1), 8, 1.1)
    for k in range(5):
        a = k * 1.27
        p = Vector((1.0, h * (.28 + .03 * k), 0))
        q = p + Vector((math.cos(a) * h * .3, h * .26, math.sin(a) * h * .3))
        b.rod("Timber", M @ p, M @ q, .6, shade(DARK, .1), 6, .3)
        for t in range(4):
            an = t * 1.7 + k
            b.blob(M @ T(q.x + math.cos(an) * h * .12, q.y + h * (.04 + .035 * t), q.z + math.sin(an) * h * .12), (h * .17, h * .11, h * .17), lerp(rgb(238, 168, 186), rgb(250, 214, 220), t / 3), 8, 5, .3, k * 5 + t)
    for t in range(5):
        an = t * 1.3
        b.blob(M @ T(1 + math.cos(an) * h * .12, h * (.68 + .03 * t), math.sin(an) * h * .12), (h * .19, h * .12, h * .19), lerp(rgb(240, 176, 192), rgb(252, 224, 228), t / 4), 8, 5, .3, t + 40)


# ================================================================ along the west road
@lot("M23", "Les entrepôts : trois portes hautes, un palan, des caisses")
def m23(b, M):                                          # 32 x 82, brown; E the road
    yard(b, M, 30, 80, edge="E")
    for k, z in enumerate((-26, 0, 26)):
        block(b, M @ T(-1.5, 0, z), 22, 24, 2, ("blanc", "brique", "blanc")[k], ("gable", "x", 7.5, "brun", {"gend": 1.4, "over": 1.0}), {
            "E": [("P|D|P", "B|D:r|B", "P|D|P")[k], "-|w|-"], "W": ["P|P|P", "v|-|v"], "N": ["P|P", "w|w"], "S": ["P|P", "w|w"]}, ground=12, upper=8, party=("S", "NS", "N")[k])
        F, _ = side(M @ T(-1.5, 0, z), 22, 24, "E")
        b.beam(F @ T(12, 24.6, 2.6), (.8, .8, 5.6), DARK)
        b.rod("Cloth", F @ Vector((12, 24.2, 4.6)), F @ Vector((12, 14.6 if k == 1 else 18, 4.6)), .1, CLOTH["lin"], 4)
        if k == 1:
            b.box("Timber", F @ T(12, 13, 4.6), (3, 3, 3), HONEY)
    crates(b, M @ T(10.5, 0, -13), 2)
    crates(b, M @ T(10.5, 0, 14), 4)


@lot("M24", "Le potager suspendu : deux terrasses plantées, une échelle entre elles")
def m24(b, M):                                          # 32 x 68, green; E the road
    yard(b, M, 30, 66, edge="E")
    block(b, M @ T(-1, 0, -16), 24, 28, 2, "sauge", ("terrace", {"gaps": "S"}), {"E": ["W|D:t|W", "w:box|b|w:box"], "N": ["W|P", "w|w"], "W": ["P|W|P", "w|-|w"], "S": ["-|-", "w|D"]}, party="")
    block(b, M @ T(-1, 0, 14), 24, 32, 1, "creme", ("terrace", {"gaps": "N"}), {"E": ["S:fruits:mousse|D|W"], "S": ["W|P"], "W": ["P|W|P"]}, party="N")
    for k, (x, z, y) in enumerate(((-6, -24, G + U), (4, -22, G + U), (-6, -12, G + U), (5, -10, G + U), (-6, 8, G), (4, 10, G), (-6, 20, G), (4, 22, G))):
        planter(b, M @ T(x, y + .3, z), 7, 3.4, 1.5, "haie" if k % 2 else "fleurs")
        if k % 3 == 0:
            small_tree(b, M @ T(x, y + 1.8, z), 7, k)
    tank(b, M @ T(6, G + U + .3, -26), 2.6, 5)
    ladder(b, M @ T(2, G, -1.6), U)


def ladder(b, M, h, w=2.4):
    for s in (-1, 1):
        b.rod("Timber", M @ Vector((s * w / 2, 0, .8)), M @ Vector((s * w / 2, h + 3, -.1)), .2, HONEY, 5)
    n = int(h / 1.3)
    for k in range(n + 1):
        t = (k + .5) / (n + 1)
        b.rod("Timber", M @ Vector((-w / 2, (h + 3) * t, .8 - .9 * t)), M @ Vector((w / 2, (h + 3) * t, .8 - .9 * t)), .14, WOOD, 4)


# ================================================================ along the north road
@lot("M25", "Les archives : une longue nef, des hautes fenêtres, deux tourelles à échelles")
def m25(b, M):                                          # 116 x 54, blue; S the road
    yard(b, M, 114, 52, edge="S")
    H = block(b, M @ T(0, 0, -3), 76, 36, 2, "ardoise", ("irimoya", 14, "bleu", {}), {
        "S": ["L|W:lit|D:t|D:t|W:lit|L", "l:1|w:lit|o:t|o:t|w:lit|l:1"], "N": ["P|W|P|P|W|P", "w|w|-|-|w|w"], "E": ["-|-|-", "w|w|w"], "W": ["-|-|-", "w|w|w"]}, recess=("S", 3.4), ground=12, upper=12)
    for s in (-1, 1):
        block(b, M @ T(s * 46.5, 0, -1), 17, 26, 3, "blanc", ("hip", 7.5, "bleu", {"over": 2.4}), {
            "S": ["W|D" if s < 0 else "D|W", "2:lit|w", "w|w"], "E": ["W|P|W", "w|-|w", "w|b|w"], "W": ["W|P|W", "w|-|w", "w|b|w"], "N": ["P|P", "w|w", "w|w"]}, party="E" if s < 0 else "W")
    F, L = side(M @ T(0, 0, -3), 76, 36, "S")
    for x in (24, 52):
        nobori(b, F @ T(x, 0, 6), 15, "indigo")
    for k in range(4):
        planter(b, M @ T(-30 + k * 20, 0, 23), 7, 2, kind="haie")
    b.rod("Timber", M @ Vector((0, H + 12, -3)), M @ Vector((0, H + 20, -3)), .4, DARK, 6)
    open_book(b, M @ T(0, H + 18, -3), 5)


def open_book(b, M, s=5):
    pc = b.pc("Metal")
    for sg in (1, -1):
        for back in (1, -1):
            v = [pc.add(M @ Vector((sg * x * s, y * s, z * s + back * .12)), shade(BRASS if back > 0 else COPPER, k)) for x, y, z, k in ((0, 0, 0, -.2), (.5, .12, .22, .1), (1.0, .02, .12, 0), (1.0, .82, .12, .1), (.5, .94, .22, .2), (0, .8, 0, -.1))]
            for f in ((0, 1, 4, 5), (1, 2, 3, 4)):
                g = f if sg * back > 0 else f[::-1]
                pc.face(*[v[k] for k in g])


@lot("M26", "Le vieux dôme : l'observatoire, sa lunette de cuivre pointée vers la crête")
def m26(b, M):                                          # 88 x 72, red; S the road
    yard(b, M, 86, 70, edge="S")
    H = block(b, M @ T(-14, 0, -2), 46, 46, 2, "safran", ("terrace", {}), {
        "S": ["W|L:lit|D:r|L:lit|W", "w|b|o|b|w"], "E": ["-|-|W|P", "w|w|w|w"], "W": ["P|W|W|P", "w|w|w|w"], "N": ["P|W|W|P", "w|-|-|w"]}, recess=("S", 3), bandc=VERMILION)
    dome(b, M @ T(-14, H, -4), 16)
    block(b, M @ T(25, 0, 0), 32, 40, 2, "creme", ("gable", "z", 9, "rouge", {}), {"S": ["S:livres:prune|D|W", "w|b|w"], "E": ["P|W|W|P", "w|-|-|w"], "N": ["W|P|W", "w|w|w"]}, recess=("S", 2.4), party="W")
    F, _ = side(M @ T(25, 0, 0), 32, 40, "S")
    blade(b, F, 31.2, G + .5, 8, "prune", 0, "lune")


def dome(b, M, r=15):
    n = 20
    b.cyl("Plaster", M, r, 5, lambda p, y: speck(shade(PLASTER["blanc"], -.15 if y == 0 else 0), p, .05, .2), n, cap=False)
    b.cyl("Timber", M @ T(0, 4.6, 0), r + .5, .9, VERMILION, n)
    rows = [(r * math.cos(a), 5.4 + r * .92 * math.sin(a)) for a in [k / 6 * math.pi / 2 for k in range(7)]]
    rows[-1] = (.4, 5.4 + r * .92)
    b.lathe("Tiles", M, rows, lambda p, i: speck(shade(COPPER, -.18 + .06 * i), p, .14, .3), n)
    for k in range(n // 2):
        a = k / (n // 2) * math.tau
        for i in range(5):
            (r0, y0), (r1, y1) = rows[i], rows[i + 1]
            b.rod("Metal", M @ Vector((math.cos(a) * r0, y0, math.sin(a) * r0)), M @ Vector((math.cos(a) * r1, y1, math.sin(a) * r1)), .26, shade(COPPER, -.4), 4)
    b.rod("Metal", M @ Vector((0, 5 + r * .45, -r * .4)), M @ Vector((0, 5 + r * 1.35, -r * 1.25)), 2.0, BRASS, 12, 1.5)
    b.rod("Metal", M @ Vector((0, 5 + r * 1.3, -r * 1.2)), M @ Vector((0, 5 + r * 1.42, -r * 1.32)), 1.9, shade(BRASS, -.3), 12, 1.9)
    b.solid(M, 0, 2.5, 0, r * 1.7, 5, r * 1.7)
    b.solid(M, 0, 5 + r * .3, 0, r * 1.45, r * .6, r * 1.45)
    b.solid(M, 0, 5 + r * .72, 0, r * .9, r * .3, r * .9)


@lot("M27", "La maison des cloches : un campanile ouvert, trois cloches de bronze")
def m27(b, M):                                          # 74 x 64, brown; S the road
    yard(b, M, 72, 62, edge="S")
    block(b, M @ T(12, 0, -3), 44, 40, 2, "creme", ("gable", "x", 10, "brun", {}), {
        "S": ["W|S:lames:prune|D|S:lames:prune|W", "w|b|w|b|w"], "E": ["P|W|W|P", "w|-|-|w"], "N": ["P|W|P|W", "w|-|-|w"], "W": ["-|-|-|-", "w|-|-|w"]}, recess=("S", 2.6))
    bell_tower(b, M @ T(-24, 0, 0), 18, 40)
    crates(b, M @ T(-32, 0, 20), 6)


def bell_tower(b, M, w, h):
    b.box("Stone", M @ T(0, 6, 0), (w, 12, w), lambda p, c: speck(shade(STONE, -.02 if c[1] > 0 else -.25), p, .12, .3), skip="-y", solid=True)
    for sx in (-1, 1):
        for sz in (-1, 1):
            b.beam(M @ T(sx * (w / 2 - 1.2), h / 2 + 4, sz * (w / 2 - 1.2)), (1.6, h - 10, 1.6), VERMILION)
    for y in (12, 24):
        b.box("Timber", M @ T(0, y + .3, 0), (w + 1, .7, w + 1), HONEY, solid=True)
        for s in "NESW":
            F, L = side(M @ T(0, y + .6, 0), w, w, s)
            if not (y == 12 and s == "S"):
                for yy in (1.4, 2.8):
                    b.box("Timber", F @ T(L / 2, yy, -.3), (L, .3, .3), WOOD)
    for k, (x, y, r) in enumerate(((0, h - 5, 3.4), (-3.6, 20.5, 1.9), (3.6, 20.5, 2.2))):
        b.lathe("Metal", M @ T(x, y - r * 1.9, 0), [(r, 0), (r * .92, r * .4), (r * .78, r * 1.2), (r * .5, r * 1.7), (r * .15, r * 1.9)], lambda p, n: shade(BRASS, (-.3, -.1, 0, .1, .1)[n]), 14)
        b.rod("Cloth", M @ Vector((x, y - .1, 0)), M @ Vector((x, y + 2, 0)), .2, CLOTH["vermillon"], 5)
    for s in (-1, 1):
        b.beam(M @ T(0, h - 2.6, s * (w / 2 - 1.2)), (w, 1.2, 1.0), WOOD)
    hip(b, M @ T(0, h - 1, 0), w, w, 9, ROOF["brun"], over=3.2)


@lot("M28", "La caserne de la garde : une cour d'exercice, des râteliers, deux fanions")
def m28(b, M):                                          # 102 x 60, green; S the road
    yard(b, M, 100, 58, edge="S")
    block(b, M @ T(0, 0, -15), 88, 22, 2, "creme", ("gable", "x", 8, "vert", {}), {
        "S": ["W|D|W|W|D:t|W|W|D|W", "w|b|w|w|o:t|w|w|b|w"], "N": ["P|W|P|W|P|W|P|W|P", "w|-|w|-|w|-|w|-|w"], "E": ["W|P", "w|w"], "W": ["P|W", "w|w"]}, recess=("S", 2.4))
    for s in (-1, 1):
        block(b, M @ T(s * 36, 0, 10), 20, 28, 1, "sauge", ("gable", "z", 6.5, "vert", {}), {"S": ["W|D" if s < 0 else "D|W"], "E" if s < 0 else "W": ["W|D|W"], "W" if s < 0 else "E": ["P|W|P"]}, party="N")
        b.rod("Timber", M @ Vector((s * 20, 0, 23)), M @ Vector((s * 20, 24, 23)), .3, DARK, 6)
        pennant(b, M @ T(s * 20, 22, 23), 6, "mousse", 0 if s < 0 else 180)
    for x in (-10, 0, 10):
        dummy(b, M @ T(x, 0, 8))
    for x in (-18, 18):
        b.box("Timber", M @ T(x, 3.4, 2), (9, .4, .5), HONEY)
        for k in range(6):
            b.rod("Metal", M @ Vector((x - 3.8 + k * 1.5, .2, 2.6)), M @ Vector((x - 3.8 + k * 1.5, 7.2, 1.7)), .13, rgb(180, 186, 194), 4)


def dummy(b, M, s=1.0):
    """A training post: straw and rope round a log."""
    b.cyl("Timber", M, .75 * s, 7 * s, lambda p, y: speck(WOOD, p, .14, .8), 9)
    b.rod("Timber", M @ Vector((-2.6 * s, 4.9 * s, 0)), M @ Vector((2.6 * s, 4.9 * s, 0)), .34 * s, HONEY, 6)
    b.cyl("Cloth", M @ T(0, 2.6 * s, 0), 1.05 * s, 1.7 * s, lambda p, y: speck(ROOF["paille"], p, .2, 1.4), 9, foot=True)
    for y in (2.7, 3.4, 4.1):
        b.cyl("Cloth", M @ T(0, y * s, 0), 1.1 * s, .2 * s, CLOTH["vermillon"], 9, cap=False)
    b.solid(M, 0, 3.5 * s, 0, 1.6 * s, 7 * s, 1.6 * s)


@lot("M29", "Les logis de l'académie : une cour carrée, quatre galeries, l'arbre au centre")
def m29(b, M):                                          # 78 x 82, blue; S the road
    yard(b, M, 76, 80, edge="S")
    block(b, M @ T(0, 0, -28), 66, 20, 3, "ardoise", ("gable", "x", 7.5, "bleu", {}), {
        "S": ["-|D|W|D|W|D|-", "-|b:linge|w|b|w|b:linge|-", "w|w|o:t|w|o:t|w|w"], "N": ["P|W|P|W|P|W|P", "w|w|w|w|w|w|w", "w|w|w|w|w|w|w"], "E": ["W|P", "w|w", "w|w"], "W": ["W|P", "w|w", "w|w"]})
    for s in (-1, 1):
        block(b, M @ T(s * 25.5, 0, 9), 18, 54, 2, "creme", ("gable", "z", 6.5, "bleu", {}), {
            "W" if s > 0 else "E": ["W|D|W|W|D|W", "w|b|w|w|b|w"], "E" if s > 0 else "W": ["P|W|P|W|P|W", "w|-|w|-|w|w"], "S": ["W|P", "w|w"]}, party="N")
    small_tree(b, M @ T(0, 0, 8), 24, 2, rgb(236, 190, 88))
    for k in range(6):
        a = k / 6 * math.tau
        b.box("Timber", M @ T(math.cos(a) * 8, 1.4, 8 + math.sin(a) * 8) @ Ry(-math.degrees(a) + 90), (5, .5, 1.8), HONEY)
    dummy(b, M @ T(-10, 0, 28))
    dummy(b, M @ T(10, 0, 28))


# ================================================================ around the arena
@lot("M30", "La taverne des paris : des balcons vers l'arène, le tableau des combats")
def m30(b, M):                                          # 58 x 86, red; W the arena, N the cross street
    yard(b, M, 56, 84, edge="WN")
    H = block(b, M @ T(6, 0, 4), 36, 60, 3, "safran", ("gable", "z", 11, "rouge", {}), {
        "W": ["S:bols:vermillon|D:r|S:bols:vermillon|S:jarres:moutarde|D|W:lit", "b|b|b|b|b|b", "w:lit|b|w|o|b|w:lit"], "N": ["W|D|W", "w|b|w", "w|o|w"], "S": ["P|W|P", "w|w|w", "w|w|w"], "E": ["P|W|P|P|W|P", "w|-|w|w|-|w", "w|w|w|w|w|w"]}, recess=("W", 2.8), bandc=VERMILION)
    F, L = side(M @ T(6, 0, 4), 36, 60, "W")
    awning(b, F, 1, 29, G - .8, 4.0, 1.8, "vermillon")
    blade(b, F, 59, G + 1, 9, "vermillon", 0, "masque")
    board = M @ T(-20, 0, -30)
    b.box("Timber", board @ T(0, 6, 0), (.8, 9, 14), DARK, solid=True)
    for sz in (-1, 1):
        b.beam(board @ T(0, 6, sz * 7), (1.1, 12, 1.1), VERMILION)
    gable(b, board @ T(0, 11.4, 0), 2.6, 15, 2.4, ROOF["rouge"], "z", over=1.4, gend=1, solid=False)
    for j in range(3):
        for k in range(4 - j):
            b.box("Gear", board @ T(-.5, 3.4 + j * 2.4, -4.8 + j * 1.6 + k * 3.2), (.2, 1.5, 2.2), CLOTH["lin"])
    for k in range(3):
        umbrella(b, M @ T(-20, 0, 6 + k * 12), 4.4, 8.4, ("vermillon", "moutarde", "corail")[k])
        b.cyl("Timber", M @ T(-20, 0, 6 + k * 12), 1.9, 2.5, HONEY, 10)


@lot("M31", "Les écuries de l'arène : de grandes portes de bois, le grenier à foin, un tambour")
def m31(b, M):                                          # 64 x 90, brown; W the arena
    yard(b, M, 62, 88, edge="W")
    H = block(b, M @ T(6, 0, 0), 42, 74, 2, "brique", ("gable", "z", 13, "brun", {}), {
        "W": ["B|D|B|B|D|B|B|D", "v|b|v|w|b|w|v|b"], "S": ["B|D|B", "w|o:d|w"], "N": ["B|D|B", "w|o:d|w"], "E": ["B|W|B|W|B|W|B", "v|-|v|-|v|-|v"]}, ground=12.5)
    F, L = side(M @ T(6, 0, 0), 42, 74, "W")
    lean(b, F, 0, L, 12.8, 5.6, 2.4, ROOF["brun"], 0, solid=True)
    for k in range(6):
        b.beam(F @ T(1 + (L - 2) * k / 5, 5.4, 5), (.8, 10.6, .8), WOOD)
    drum(b, M @ T(-24, 0, -34), 5)
    for k, (x, z) in enumerate(((-24, 16), (-22, 24), (-25, 33))):
        hay(b, M @ T(x, 0, z), 3.2)


def drum(b, M, r=5):
    """The arena's great drum on its trestle: seen and heard from the stands."""
    for s in (-1, 1):
        b.beam(M @ T(s * r * .7, r * .5, 0) @ Rz(s * 12), (1.0, r * 1.1, 1.4), VERMILION)
    m = M @ T(0, r * 1.75, -r * .7) @ Rx(90)
    b.lathe("Timber", m, [(r * .86, 0), (r * 1.08, r * .35), (r * 1.08, r * 1.05), (r * .86, r * 1.4)], lambda p, n: speck(shade(CLOTH["vermillon"], (-.2, 0, 0, -.2)[n]), p, .1, .5), 18)
    for y in (-.06, r * 1.4 + .02):
        b.cyl("Gear", m @ T(0, y, 0), r * .82, .1, rgb(236, 218, 184), 18, foot=True)
    b.solid(M, 0, r * 1.5, 0, r * 2, r * 2.6, r * 1.4)


def hay(b, M, r=3):
    b.lathe("Cloth", M, [(r, 0), (r * 1.05, r * .5), (r * .7, r * 1.1), (.3, r * 1.45)], lambda p, n: speck(shade(ROOF["paille"], (-.25, -.05, .05, .15)[n]), p, .2, .9), 10)
    b.solid(M, 0, r * .5, 0, r * 1.6, r, r * 1.6)


def build(name):
    x, z, w, d, color = LOTS[name]
    b = Build(name, seed=int(name[1:]) * 7 + 3)
    LOT[name](b, T(0, 0, 0))
    return b
