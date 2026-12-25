"""(25/12, François : « tous les gens du village au niveau du cuisinier », « il va tout falloir
refaire de toute façon, en ajouter plus ») New villagers of Konoha made the way the ramen cook was
(folk_models.py): on Roblox's blocky R15 body, each piece with its thickness, its hem, its layers in
order (under-layer, then the top, then what is tied over it), a Blender hair and a Blender face.
Types read from the Naruto village crowd (looked at, never copied, no crest or lettering):

  V01 the grandmother: a plum kimono to the shins, a wide mustard obi with its flat bow on the back,
      a short grey haori over it, white tabi and zori; grey hair in a bun with a pin; kind closed eyes.
  V02 the chûnin: the navy long-sleeved suit, the green flak vest (its collar, its scroll pockets on
      the chest), the headband, taped shins, ninja sandals; spiky dark hair; a sure look.
  V03 the merchant: a brown happi coat with a darker collar band, a dark apron tied at the waist,
      a towel knotted round the forehead, loose grey trousers, geta; a moustache, a wide grin.
"""
import math

from mathutils import Vector

from nd_mesh import loft, ellipsoid
import folk_models as F


def O():
    return F.O()


grey = F.grey
band, panel, box_ring, sleeve = F.band, F.panel, F.box_ring, F.sleeve


# ------------------------------------------------------------------ shared pieces
def hip_skirt(o, slot, length, pad, flare, seed, name="Skirt", split=False):
    """A long garment's skirt from the hips down: a tube round the legs (it hangs from the hips,
    the legs swing under it), its hem flared."""
    S = O().size("LowerTorso")
    pc = o.add("LowerTorso", slot, name=name)
    rows = []
    k = 7
    for i in range(k):
        u = i / (k - 1)
        y = S.y / 2 - .1 - u * length
        ring = []
        for p, nm in box_ring("LowerTorso", pad + flare * u * u, y, n=36, flat=.4):
            f = .02 * (1 + math.sin(math.atan2(p.z, p.x) * 6 + seed)) * u
            ring.append(Vector((p.x * 1.0, y, p.z * (1.0 + .05 * u))) + nm * f)
        rows.append(ring)
    inner = [Vector((p.x * .95, rows[-1][0].y + .02, p.z * .95)) for p in rows[-1]]
    loft(pc, rows + [inner], O().shade(.9, .05, seed, ao_y=(rows[-1][0].y, .2)), cap0=False, cap1=False)
    return pc


def obi(o, slot, y0=.55, y1=1.0, pad=.07):
    pc = o.add("UpperTorso", slot, name="Obi")
    sleeve(pc, "UpperTorso", y0, y1, pad, thick=.04, folds=.003, seed=31)
    return pc


def tabi_zori(o, sole_slot="Sole", strap_slot="Strap", sock_slot=None):
    for side in ("Right", "Left"):
        part = side + "Foot"
        S = O().size(part)
        y = -S.y / 2
        if sock_slot:
            sk = o.add(part, sock_slot, name="Tabi")
            sleeve(sk, part, -.1, 1.0, .02, thick=.02, folds=.002)
        sole = o.add(part, sole_slot, name="Zori")
        rows = []
        for dy, grow in ((-.07, -.02), (-.05, 0.0), (.0, 0.0), (.02, -.02)):
            rows.append([Vector((p.x, p.y, p.z * 1.05 - .04)) for p, nm in box_ring(part, .05 + grow, y + dy, n=32, flat=.3)])
        loft(sole, rows, O().shade(.85, .06), cap0=True, cap1=True)
        th = o.add(part, strap_slot, name="Thong")
        toe = Vector((0, y + .06, -S.z / 2 - .02))
        for sx in (-1, 1):
            band(th, [toe, Vector((sx * .2, y + .18, -S.z / 4)), Vector((sx * .45, y + .08, .05))],
                 [Vector((0, 1, -.4)), Vector((sx * .5, 1, 0)), Vector((sx, .3, 0))], .07, thick=.04)


def face_kind(o, smile=True, brows_down=False, moustache=False, closed=False, wrinkles=0, pale=False):
    """The face drawn as raised ink strokes on the classic head (the cook's method)."""
    ink = o.add("Head", "Ink", mat="SmoothPlastic", name="Ink")
    line = o.add("Head", "Line", mat="SmoothPlastic", name="Line") if wrinkles else None
    z = -.6
    N = Vector((0, 0, -1))
    white = lambda q, r: grey(1)

    def arc(pc, cx, cy, w, h, width, n=9, thick=.012):
        pts = [Vector((cx - w / 2 * math.cos(math.pi * i / (n - 1)), cy + h * math.sin(math.pi * i / (n - 1)), z)) for i in range(n)]
        band(pc, pts, [N] * n, width, thick=thick, col=white)
    for sx in (-1, 1):
        tilt = -.05 if brows_down else .04
        pts = [Vector((sx * (.1 + .28 * u), .27 + .03 * math.sin(u * math.pi) + tilt * u * (1 if brows_down else -1) * -1, z)) for u in [k / 6 for k in range(7)]]
        band(ink, pts, [N] * 7, .06, thick=.014, col=white)
        if closed:
            arc(ink, sx * .23, .1, .22, .06, .04)
        elif pale:
            # (the Hyûga) pale eyes: a light oval in its ink ring, no pupil
            eye = o.add("Head", "Eye", mat="SmoothPlastic", name="Eye%d" % (sx + 1))
            ellipsoid(ink, Vector((sx * .22, .08, z - .003)), (.075, .1, .01), white, seg=14, rings=6)
            ellipsoid(eye, Vector((sx * .22, .08, z - .012)), (.06, .085, .01), white, seg=14, rings=6)
        else:
            # an open eye: a tall dark oval with a highlight-free pupil (the anime's simple eye)
            ellipsoid(ink, Vector((sx * .22, .08, z - .005)), (.05, .085, .012), white, seg=12, rings=6)
        for w in range(wrinkles):
            band(line, [Vector((sx * .38, .12 - w * .05, z)), Vector((sx * .46, .1 - w * .07, z))], [N, N], .016, thick=.007, col=white)
    if moustache:
        for sx in (-1, 1):
            pts = [Vector((sx * (.02 + .2 * u), -.12 - .05 * u * u, z)) for u in [k / 5 for k in range(6)]]
            band(ink, pts, [N] * 6, .07 - .03, thick=.02, col=white)
    if smile:
        arc(ink, 0, -.2, .34 if not moustache else .4, -.08, .035)
    else:
        band(ink, [Vector((-.1, -.2, z)), Vector((.1, -.2, z))], [N, N], .03, thick=.012, col=white)


# ------------------------------------------------------------------ V01 the grandmother
def item_v01_kimono():
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Kimono")
    sleeve(up, "UpperTorso", -.02, 1.0, .05, folds=.008, seed=41, yoke=(.42, .34))
    F_lapel(o, "Collar")
    hip_skirt(o, "Cloth", 2.1, .1, .05, 42)
    # wide kimono sleeves hanging from the forearm
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, 1.02, .02, flare=.04, seed=43))
    o.both("LowerArm", "Cloth", lambda pc, part: sleeve(pc, part, -.02, .7, .06, flare=.16, seed=44))
    ob = obi(o, "Obi", .52, 1.0, .1)
    # the flat bow on the back (otaiko): a padded square panel
    S = O().size("UpperTorso")
    bow = o.add("UpperTorso", "Obi", name="Bow")
    zb = S.z / 2 + .14
    grid = [[Vector((-.62 + 1.24 * j / 6, -S.y / 2 - .1 + .95 * (1 - i / 4), zb + .1 + .05 * math.sin(math.pi * j / 6))) for j in range(7)] for i in range(5)]
    panel(bow, grid, .07, O().shade(.9, .04), rim=O().shade(.8, .03), inward_dir=(0, 0, -1))
    cord = o.add("UpperTorso", "Cord", name="Obijime")
    sleeve(cord, "UpperTorso", .73, .79, .13, thick=.02, folds=0.0)
    return o.items


def F_lapel(o, slot):
    """The crossed collar of a kimono: a band from the back of the neck down the front, his left
    over his right."""
    S = O().size("UpperTorso")
    zf = -(S.z / 2 + .06) - .004
    pts, nms = [], []
    for k in range(7):
        a = math.pi * k / 6
        pts.append(Vector((-.36 * math.cos(a), S.y / 2 + .02, -.28 * math.sin(a) + .02)))
        nms.append(Vector((0, 1, 0)))
    pts.reverse(); nms.reverse()
    for k in range(1, 9):
        u = k / 8
        pts.append(Vector((-.36 + .8 * u ** 1.1, S.y / 2 - u * S.y * .72, zf)))
        nms.append(Vector((0, 0, -1)))
    band(o.add("UpperTorso", slot, name="Collar"), pts, nms, .16, thick=.035)


def item_v01_haori():
    """A short grey haori worn open: its back and sides, two narrow fronts that leave the
    kimono's collar and the obi seen, wide sleeves to the elbow."""
    o = O().Out()
    S = O().size("UpperTorso")
    pc = o.add("UpperTorso", "Haori", name="Haori")
    pad = .13
    rows = []
    for i in range(6):
        u = i / 5
        y = S.y / 2 + .02 - u * (S.y + .35)
        ring = [p for p, nm in box_ring("UpperTorso", pad + .04 * u, y, n=40)]
        # open at the front: keep the points away from the middle of the front
        rows.append(ring)
    # cut a gap at the front centre: build as an open sheet from the left front edge round the back
    n = len(rows[0])
    gap = 5                         # points either side of the front centre removed
    keep = list(range(gap, n - gap + 1))
    sheet = [[r[j % n] for j in keep] for r in rows]
    loft(pc, sheet, O().shade(.9, .04, 45), cap0=False, cap1=False, closed=False)
    inner = [[p - Vector((p.x, 0, p.z)).normalized() * .03 for p in r] for r in sheet]
    loft(pc, [list(reversed(r)) for r in inner], O().shade(.7, .03), cap0=False, cap1=False, closed=False)
    o.both("UpperArm", "Haori", lambda pc, part: sleeve(pc, part, -.08, .95, .09, flare=.07, seed=47))
    return o.items


def item_v01_hair():
    from wardrobe_models import lock, skull
    o = O().Out()
    h = o.add("Head", "Hair")
    skull(h, front=2.0, r=(.64, .66), top=.66, y0=.15, z_off=.02, hairline=.46)
    # swept back from the face to the bun: long flat locks over the crown
    for k in range(9):
        a = math.radians(-70 + 140 * k / 8)
        root = Vector((math.sin(a) * .5, .5, -math.cos(a) * .45))
        lock(h, root, (-math.sin(a) * .2, .3, 1), .7, .3, thick=.06, dark=.75)
    bun = o.add("Head", "Hair", name="Bun")
    ellipsoid(bun, Vector((0, .55, .62)), (.3, .27, .24), O().shade(.92, .05), seg=16, rings=10)
    pin = o.add("Head", "Pin", mat="SmoothPlastic", name="Pin")
    from nd_mesh import tube
    tube(pin, [Vector((-.42, .62, .62)), Vector((.42, .66, .6))], .025, O().shade(.95, .02), sides=6)
    ellipsoid(pin, Vector((.44, .66, .6)), (.05, .05, .05), O().shade(.95, .02), seg=8, rings=5)
    return o.items


def item_v01_face():
    o = O().Out()
    face_kind(o, smile=True, closed=True, wrinkles=2)
    return o.items


def item_v01_feet():
    o = O().Out()
    tabi_zori(o, sock_slot="Tabi")
    return o.items


# ------------------------------------------------------------------ V02 the chûnin
def item_v02_suit():
    o = O().Out()
    up = o.add("UpperTorso", "Suit", name="Suit")
    sleeve(up, "UpperTorso", -.02, 1.0, .04, folds=.006, seed=51, yoke=(.4, .32))
    lo = o.add("LowerTorso", "Suit", name="Seat")
    sleeve(lo, "LowerTorso", .2, 1.05, .05, seed=52)
    o.both("UpperArm", "Suit", lambda pc, part: sleeve(pc, part, -.06, 1.02, .02, seed=53))
    o.both("LowerArm", "Suit", lambda pc, part: sleeve(pc, part, -.02, .95, .025, seed=54))
    o.both("UpperLeg", "Suit", lambda pc, part: sleeve(pc, part, -.04, 1.03, .05, flare=.02, seed=55))
    o.both("LowerLeg", "Suit", lambda pc, part: sleeve(pc, part, -.03, .45, .05, seed=56))
    # the taped shins
    o.both("LowerLeg", "Tape", lambda pc, part: sleeve(pc, part, .42, .98, .025, thick=.02, folds=.01, seed=57))
    # the cuffs' ring at the wrist
    o.both("LowerArm", "Tape", lambda pc, part: sleeve(pc, part, .82, .98, .04, thick=.02, folds=.002, seed=58))
    return o.items


def item_v02_vest():
    o = O().Out()
    S = O().size("UpperTorso")
    v = o.add("UpperTorso", "Vest", name="Vest")
    sleeve(v, "UpperTorso", -.04, 1.06, .13, folds=.004, seed=61, thick=.06, yoke=(.46, .38))
    # the high soft collar round the neck
    col = o.add("UpperTorso", "Vest", name="VestCollar")
    rows = []
    for k, (h, r) in enumerate(((0, .46), (.12, .44), (.22, .42), (.26, .4))):
        rows.append([Vector((math.cos(t) * r, S.y / 2 + .02 + h, math.sin(t) * r * .82 + .04)) for t in [i / 28 * math.tau for i in range(28)]])
    loft(col, rows, O().shade(.88, .05), cap0=False, cap1=False)
    # the scroll pockets: two rows of three over the chest, each a padded block with a flap
    pk = o.add("UpperTorso", "Pocket", name="Pockets")
    zf = -(S.z / 2 + .2)
    for sx in (-1, 1):
        for j in range(2):
            x = sx * (.28 + j * .3)
            O().box(pk, (x, .05, zf), (.12, .22, .06), O().shade(.86, .04))
            O().box(pk, (x, .25, zf - .02), (.13, .05, .07), O().shade(.8, .03))
    # the zip down the middle and the shoulder seams
    zp = o.add("UpperTorso", "Trim", name="Zip")
    band(zp, [Vector((0, S.y / 2 + .02, zf + .04)), Vector((0, -S.y / 2 + .05, zf + .04))], [Vector((0, 0, -1))] * 2, .04, thick=.01)
    return o.items


def item_v02_headband():
    o = O().Out()
    b = o.add("Head", "Band", name="Band")
    pts, nms = [], []
    for i in range(41):
        t = i / 40 * math.tau
        c, s = math.cos(t), math.sin(t)
        a = .64
        pts.append(Vector((a * math.copysign(abs(c) ** .75, c), .3, a * math.copysign(abs(s) ** .75, s))))
        nms.append(Vector((c, 0, s)))
    band(b, pts, nms, .16, thick=.03)
    p = o.add("Head", "Plate", mat="Metal", name="Plate")
    O().box(p, (0, .3, -.66), (.27, .09, .015), O().shade(.95, .03))
    # the knot's tails at the back
    for sx in (-1, 1):
        band(b, [Vector((sx * .05, .3, .66)), Vector((sx * .14, .12, .72)), Vector((sx * .2, -.12, .74))],
             [Vector((0, 0, 1))] * 3, .1, thick=.02)
    return o.items


def item_v02_hair():
    from wardrobe_models import lock, skull
    o = O().Out()
    h = o.add("Head", "Hair")
    skull(h, front=2.2, r=(.65, .67), top=.7, y0=.0, z_off=.02, hairline=.44)
    for k in range(11):          # short spikes up and back over the headband
        a = math.radians(-100 + 200 * k / 10)
        root = Vector((math.sin(a) * .5, .55, -math.cos(a) * .42))
        lock(h, root, (math.sin(a) * .5, 1, math.cos(a) * .2 + .4), .45, .24, thick=.09, dark=.65)
    for k in range(5):           # the nape
        a = math.radians(140 + 80 * k / 4)
        root = Vector((math.sin(a) * .6, .1, -math.cos(a) * .6))
        lock(h, root, (math.sin(a) * .2, -1, -math.cos(a) * .3), .22, .2, thick=.07, free=True, dark=.6, blunt=.3)
    return o.items


def item_v02_face():
    o = O().Out()
    face_kind(o, smile=False, brows_down=True)
    return o.items


def item_v02_sandals():
    o = O().Out()
    for side in ("Right", "Left"):
        part = side + "Foot"
        S = O().size(part)
        y = -S.y / 2
        sole = o.add(part, "Sandal", name="Sole")
        rows = [[Vector((p.x, p.y, p.z * 1.04 - .03)) for p, nm in box_ring(part, .04 + g, y + dy, n=32, flat=.3)]
                for dy, g in ((-.06, -.02), (-.04, 0.0), (.0, 0.0), (.02, -.02))]
        loft(sole, rows, O().shade(.85, .05), cap0=True, cap1=True)
        up = o.add(part, "Sandal", name="Upper")
        sleeve(up, part, -.2, .55, .03, thick=.03, folds=.002)     # the band round the heel and the ankle
    return o.items


# ------------------------------------------------------------------ V03 the merchant
def item_v03_happi():
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Happi")
    sleeve(up, "UpperTorso", -.02, 1.0, .06, folds=.012, seed=71, yoke=(.42, .34))
    F_lapel(o, "Band")
    hip_skirt(o, "Cloth", .55, .1, .05, 72, name="HappiHem")
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, .95, .04, flare=.06, seed=73))
    o.both("UpperArm", "Band", lambda pc, part: sleeve(pc, part, .86, 1.0, .1, thick=.04, folds=.002, seed=74))
    obi(o, "Belt", .78, 1.0, .1)
    return o.items


def item_v03_apron():
    o = O().Out()
    S = O().size("LowerTorso")
    ap = o.add("LowerTorso", "Apron", name="Apron")
    zf = -(S.z / 2 + .2)
    grid = []
    for i in range(7):
        u = i / 6
        y = S.y / 2 + .02 - u * 1.9
        w = .62 + .06 * u
        grid.append([Vector((-w + 2 * w * j / 8, y, zf - .06 * u - .03 * (1 - ((j - 4) / 4) ** 2))) for j in range(9)])
    panel(ap, grid, .03, O().shade(.9, .04), O().shade(.75, .02), rim=O().shade(.8, .02), inward_dir=(0, 0, 1))
    tie = o.add("UpperTorso", "Tie", name="ApronTie")
    sleeve(tie, "UpperTorso", .92, 1.0, .17, thick=.02, folds=0.0)
    return o.items


def item_v03_trousers():
    o = O().Out()
    lo = o.add("LowerTorso", "Pants", name="Seat")
    sleeve(lo, "LowerTorso", .3, 1.05, .08, seed=75)
    o.both("UpperLeg", "Pants", lambda pc, part: sleeve(pc, part, -.04, 1.03, .12, flare=.04, seed=76, folds=.02))
    o.both("LowerLeg", "Pants", lambda pc, part: sleeve(pc, part, -.03, .8, .16, flare=-.02, seed=77, folds=.02))
    return o.items


def item_v03_towel():
    o = O().Out()
    t = o.add("Head", "Towel", name="Towel")
    pts, nms = [], []
    for i in range(41):
        tt = i / 40 * math.tau
        c, s = math.cos(tt), math.sin(tt)
        pts.append(Vector((.66 * math.copysign(abs(c) ** .75, c), .38 + .02 * math.sin(tt * 3), .66 * math.copysign(abs(s) ** .75, s))))
        nms.append(Vector((c, 0, s)))
    band(t, pts, nms, .18, thick=.06)
    # the twisted knot over his forehead, a little to his left, with its two short ends
    ellipsoid(t, Vector((.18, .4, -.7)), (.12, .1, .08), O().shade(.9, .04), seg=12, rings=7)
    for d in ((1, .6), (1, -.3)):
        dv = Vector((d[0], d[1], -.4)).normalized()
        band(t, [Vector((.18, .4, -.72)) + dv * .22 * u for u in (0, .5, 1)], [Vector((0, 0, -1))] * 3, .1, thick=.03)
    return o.items


def item_v03_hair():
    from wardrobe_models import lock, skull
    o = O().Out()
    h = o.add("Head", "Hair")
    skull(h, front=2.3, r=(.635, .645), top=.6, y0=-.02, z_off=.0, hairline=.45)
    for k in range(7):
        a = math.radians(-100 + 200 * k / 6)
        root = Vector((math.sin(a) * .62, .1, math.cos(a) * .62))
        lock(h, root, (math.sin(a) * .25, -1, math.cos(a) * .25), .16, .26, thick=.08, free=True, dark=.6, blunt=.3)
    return o.items


def item_v03_face():
    o = O().Out()
    face_kind(o, smile=True, moustache=True, closed=True, wrinkles=1)
    return o.items


def item_v03_geta():
    o = O().Out()
    for side in ("Right", "Left"):
        part = side + "Foot"
        S = O().size(part)
        y = -S.y / 2
        sole = o.add(part, "Wood", name="Geta")
        rows = [[Vector((p.x, p.y, p.z * 1.06 - .05)) for p, nm in box_ring(part, .06 + g, y + dy, n=32, flat=.22)]
                for dy, g in ((-.05, -.02), (-.03, 0.0), (.03, 0.0), (.05, -.02))]
        loft(sole, rows, O().shade(.85, .06), cap0=True, cap1=True)
        for zz in (-.25, .22):                      # the two teeth under the sole
            O().box(sole, (0, y - .12, zz), (.42, .07, .06), O().shade(.7, .05))
        th = o.add(part, "Strap", name="Thong")
        toe = Vector((0, y + .1, -S.z / 2 - .02))
        for sx in (-1, 1):
            band(th, [toe, Vector((sx * .2, y + .22, -S.z / 4)), Vector((sx * .46, y + .12, .05))],
                 [Vector((0, 1, -.4)), Vector((sx * .5, 1, 0)), Vector((sx, .3, 0))], .08, thick=.04)
    return o.items



# ------------------------------------------------------------------ batch 2 (25/12, « au moins un de chaque sorte »)
def _suit(o, slot, long_arms=True, pants_to=1.0, shins=None, seed=0):
    up = o.add("UpperTorso", slot, name="Top")
    sleeve(up, "UpperTorso", -.02, 1.0, .04, folds=.008, seed=seed, yoke=(.4, .32))
    lo = o.add("LowerTorso", slot + "P" if False else slot, name="Seat")
    sleeve(lo, "LowerTorso", .2, 1.05, .05, seed=seed + 1)
    if long_arms:
        o.both("UpperArm", slot, lambda pc, part: sleeve(pc, part, -.06, 1.02, .02, seed=seed + 2))
        o.both("LowerArm", slot, lambda pc, part: sleeve(pc, part, -.02, .9, .025, seed=seed + 3))
    else:
        o.both("UpperArm", slot, lambda pc, part: sleeve(pc, part, -.06, .5, .03, flare=.03, seed=seed + 2))


def _legs(o, slot, to=1.0, pad=.06, seed=0):
    o.both("UpperLeg", slot, lambda pc, part: sleeve(pc, part, -.04, 1.03, pad, flare=.02, seed=seed))
    if to > 0:
        o.both("LowerLeg", slot, lambda pc, part: sleeve(pc, part, -.03, to, pad, seed=seed + 1))


def _band_head(o, slot, y=.3, width=.16, tails=True, plate=True):
    b = o.add("Head", slot, name="Band")
    pts, nms = [], []
    for i in range(41):
        t = i / 40 * math.tau
        c, s_ = math.cos(t), math.sin(t)
        pts.append(Vector((.64 * math.copysign(abs(c) ** .75, c), y, .64 * math.copysign(abs(s_) ** .75, s_))))
        nms.append(Vector((c, 0, s_)))
    band(b, pts, nms, width, thick=.03)
    if plate:
        p = o.add("Head", "Plate", mat="Metal", name="Plate")
        O().box(p, (0, y, -.66), (.27, .09, .015), O().shade(.95, .03))
    if tails:
        for sx in (-1, 1):
            band(b, [Vector((sx * .05, y, .66)), Vector((sx * .14, y - .18, .72)), Vector((sx * .2, y - .42, .74))], [Vector((0, 0, 1))] * 3, .1, thick=.02)


def _hair(o, kind, seed=0):
    from wardrobe_models import lock, skull
    h = o.add("Head", "Hair")
    if kind == "spiky":
        skull(h, front=2.2, r=(.65, .67), top=.7, y0=.0, z_off=.02, hairline=.44)
        for k in range(11):
            a = math.radians(-100 + 200 * k / 10)
            lock(h, Vector((math.sin(a) * .5, .55, -math.cos(a) * .42)), (math.sin(a) * .5, 1, math.cos(a) * .2 + .4), .45, .24, thick=.09, dark=.65)
    elif kind == "long":          # long straight hair to the back (the Hyûga)
        skull(h, front=2.0, r=(.65, .67), top=.68, y0=-.1, z_off=.02, hairline=.48)
        for k in range(13):
            a = math.radians(-120 + 240 * k / 12)
            lock(h, Vector((math.sin(a) * .62, .3, math.cos(a) * .6)), (math.sin(a) * .1, -1, math.cos(a) * .15 + .05), 1.3, .3, thick=.07, dark=.7)
        for sx in (-1, 1):           # the two front locks framing the face
            lock(h, Vector((sx * .5, .4, -.5)), (sx * .1, -1, -.05), .8, .22, thick=.06, dark=.7)
    elif kind == "pony":          # high ponytail (the Nara, the Yamanaka)
        skull(h, front=2.1, r=(.64, .66), top=.66, y0=.1, z_off=.02, hairline=.46)
        for k in range(9):
            a = math.radians(-80 + 160 * k / 8)
            lock(h, Vector((math.sin(a) * .5, .45, -math.cos(a) * .45)), (-math.sin(a) * .2, .4, 1), .7, .28, thick=.06, dark=.75)
        for k in range(7):
            a = k / 7 * math.tau
            lock(h, Vector((.0, .72, .5)), (math.cos(a) * .4, 1 if kind == "pony" else .2, math.sin(a) * .4 + .6), .45, .14, thick=.08, dark=.7, free=True)
    elif kind == "fringe":        # kid's soft fringe
        skull(h, front=2.2, r=(.65, .67), top=.68, y0=.05, z_off=.02, hairline=.36)
        for k in range(7):
            x = -.42 + .84 * k / 6
            lock(h, Vector((x, .5, -.58)), (x * .2, -1, -.25), .34, .2, thick=.07, dark=.7)
    elif kind == "buns":          # two buns (a girl)
        skull(h, front=2.2, r=(.65, .67), top=.68, y0=.05, z_off=.02, hairline=.38)
        for sx in (-1, 1):
            ellipsoid(h, Vector((sx * .45, .62, .15)), (.22, .22, .2), O().shade(.92, .05), seg=14, rings=8)
        for k in range(6):
            x = -.4 + .8 * k / 5
            lock(h, Vector((x, .5, -.58)), (x * .2, -1, -.2), .3, .18, thick=.06, dark=.7)
    elif kind == "wild":          # wild back-swept spikes (the Inuzuka)
        skull(h, front=2.1, r=(.66, .68), top=.72, y0=-.05, z_off=.02, hairline=.42)
        for k in range(13):
            a = math.radians(-130 + 260 * k / 12)
            lock(h, Vector((math.sin(a) * .55, .45, -math.cos(a) * .45)), (math.sin(a) * .6, .5, 1), .55, .26, thick=.09, dark=.6)
    elif kind == "short":
        skull(h, front=2.3, r=(.635, .645), top=.62, y0=-.02, z_off=.0, hairline=.45)
    return h


def item_v04_boy():                # a village boy: a striped tee, shorts, a long scarf, goggles up
    o = O().Out()
    _suit(o, "Shirt", long_arms=False, seed=81)
    st = o.add("UpperTorso", "Stripe", name="Stripes")
    for y in (.3, .55, .8):
        sleeve(st, "UpperTorso", y, y + .07, .07, thick=.01, folds=0.0)
    _legs(o, "Shorts", to=0.0, pad=.07, seed=82)
    sc = o.add("UpperTorso", "Scarf", name="Scarf")
    sleeve(sc, "UpperTorso", -.12, .08, .12, thick=.05, folds=.01)
    S = O().size("UpperTorso")
    band(sc, [Vector((.3, S.y / 2 - .05, S.z / 2 + .14)), Vector((.36, 0, S.z / 2 + .2)), Vector((.4, -S.y / 2 - .3, S.z / 2 + .26)), Vector((.42, -S.y / 2 - .9, S.z / 2 + .3))],
         [Vector((0, 0, 1))] * 4, .2, thick=.03)
    _hair(o, "spiky")
    g = o.add("Head", "Goggles", name="Goggles")
    _band_head(o, "Strap", y=.55, width=.08, tails=False, plate=False)
    for sx in (-1, 1):
        ellipsoid(g, Vector((sx * .2, .6, -.62)), (.15, .11, .06), O().shade(.95, .02), seg=12, rings=6)
    face_kind(o, smile=True)
    tabi_zori(o, sole_slot="Sole", strap_slot="Strap")
    return o.items


def item_v05_girl():               # a village girl: a short yukata with a big bow, two buns
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Yukata")
    sleeve(up, "UpperTorso", -.02, 1.0, .05, folds=.008, seed=91, yoke=(.42, .34))
    F_lapel(o, "Collar")
    hip_skirt(o, "Cloth", 1.0, .1, .1, 92)
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, .9, .04, flare=.1, seed=93))
    obi(o, "Obi", .6, 1.0, .1)
    S = O().size("UpperTorso")
    bow = o.add("UpperTorso", "Obi", name="Bow")
    for sx in (-1, 1):
        ellipsoid(bow, Vector((sx * .25, -S.y / 2 + .2, S.z / 2 + .2)), (.24, .17, .08), O().shade(.9, .04), seg=12, rings=6)
    _hair(o, "buns")
    face_kind(o, smile=True)
    tabi_zori(o, sock_slot="Tabi")
    return o.items


def item_v06_guard():              # a gate guard: the chûnin's suit and vest, a bandana headband, a bandage on the nose
    o = O().Out()
    for part, slot, pc in item_v02_suit() + item_v02_vest() + item_v02_sandals():
        o.items.append((part, slot, pc))
    b = o.add("Head", "Band", name="Bandana")
    rows = []
    for k in range(6):
        u = k / 5
        ring = []
        for i in range(28):
            t = i / 28 * math.tau
            a = .67 * (1 - .65 * u ** 2)
            ring.append(Vector((a * math.copysign(abs(math.cos(t)) ** .75, math.cos(t)), .3 + .32 * u, a * math.copysign(abs(math.sin(t)) ** .75, math.sin(t)))))
        rows.append(ring)
    loft(b, rows, O().shade(.92, .04), cap0=False, cap1=True)
    p = o.add("Head", "Plate", mat="Metal", name="Plate")
    O().box(p, (0, .36, -.67), (.27, .1, .015), O().shade(.95, .03))
    nb = o.add("Head", "Tape", name="Nose")
    O().box(nb, (0, .02, -.62), (.28, .05, .01), O().shade(.95, .02))
    face_kind(o, smile=True, brows_down=False)
    return o.items


def item_v13_fruit():              # the fruit seller: a work kimono with tied-up sleeves (tasuki), a head scarf, an apron
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Kimono")
    sleeve(up, "UpperTorso", -.02, 1.0, .05, folds=.01, seed=151, yoke=(.42, .34))
    F_lapel(o, "Collar")
    hip_skirt(o, "Cloth", 1.9, .1, .05, 152)
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, .7, .04, flare=.03, seed=153))
    S = O().size("UpperTorso")
    ts = o.add("UpperTorso", "Tasuki", name="Tasuki")
    zf, zb = -(S.z / 2 + .1), S.z / 2 + .1
    for sx in (-1, 1):
        band(ts, [Vector((sx * .75, S.y / 2 - .05, zf)), Vector((-sx * .4, -S.y / 2 + .2, zf)), ],
             [Vector((0, 0, -1))] * 2, .08, thick=.02)
        band(ts, [Vector((sx * .75, S.y / 2 - .05, zb)), Vector((-sx * .4, -S.y / 2 + .2, zb))], [Vector((0, 0, 1))] * 2, .08, thick=.02)
    ap = o.add("LowerTorso", "Apron", name="Apron")
    Sl = O().size("LowerTorso")
    grid = [[Vector((-.6 + 1.2 * j / 8, Sl.y / 2 - u * 1.6, -(Sl.z / 2 + .2) - .04 * u)) for j in range(9)] for u in [i / 6 for i in range(7)]]
    panel(ap, grid, .03, O().shade(.92, .04), rim=O().shade(.8, .02), inward_dir=(0, 0, 1))
    obi(o, "Obi", .8, 1.0, .1)
    hs = o.add("Head", "Scarf", name="HeadScarf")
    rows = []
    for k in range(6):
        u = k / 5
        a = .68 * (1 - .7 * u ** 2)
        rows.append([Vector((a * math.copysign(abs(math.cos(t)) ** .75, math.cos(t)), .3 + .35 * u, a * math.copysign(abs(math.sin(t)) ** .75, math.sin(t)))) for t in [i / 28 * math.tau for i in range(28)]])
    loft(hs, rows, O().shade(.92, .04), cap0=False, cap1=True)
    _hair(o, "short")
    face_kind(o, smile=True, wrinkles=1)
    tabi_zori(o, sock_slot="Tabi")
    return o.items



def _high_collar(o, slot, h=.5, flare=.16, open_front=True):
    S = O().size("UpperTorso")
    col = o.add("UpperTorso", slot, name="HighCollar")
    rows = []
    for hh, r in ((0, .62), (h * .4, .66), (h * .8, .7 + flare * .6), (h, .74 + flare)):
        ring = []
        for k in range(29):
            t = -math.pi / 2 + (k / 28) * (2 * math.pi - (.9 if open_front else 0)) + (.45 if open_front else 0)
            ring.append(Vector((math.cos(t) * r, S.y / 2 + .02 + hh, math.sin(t) * r * .86 + .04)))
        rows.append(ring)
    loft(col, rows, O().shade(.86, .05), cap0=False, cap1=False, closed=not open_front)
    inner = [[Vector((p.x * .93, p.y, p.z * .93)) for p in r] for r in rows]
    loft(col, [list(reversed(r)) for r in inner], O().shade(.6, .03), cap0=False, cap1=False, closed=not open_front)



# ------------------------------------------------------------------ the clans' ordinary members (25/12, 22 h 59)
# François : « tu as refait Sasuke, Itachi, comme tu avais refait Neji ; on veut juste des membres du clan,
# et donc le blason derrière, pas forcément l'officiel ». Ordinary people of each clan, never one of
# the heroes: their own clothes, the clan's trait (the Hyûga's pale eyes, the Inuzuka's red fangs, the
# Aburame's dark glasses, the Akimichi's build, the Nara's ponytail, the Yamanaka's fair hair, the
# Uchiha's dark hair and eyes) and the clan's crest on the back: ours, drawn for the game.
def crest(o, kind, y=.12, part="UpperTorso", r=.5, pad=.1):
    """The clan's crest on the back: a round plate and its mark, a hair off the cloth."""
    S = O().size(part)
    zb = S.z / 2 + pad + .015
    disc = o.add(part, "Crest", mat="SmoothPlastic", name="Crest")
    ellipsoid(disc, Vector((0, y, zb)), (r, r, .012), O().shade(.97, .02), seg=24, rings=6)
    mk = o.add(part, "CrestMark", mat="SmoothPlastic", name="CrestMark")
    zm = zb + .016
    N = Vector((0, 0, 1))
    white = lambda q, rr: grey(1)
    if kind == "uchiha":          # a flame rising from a ring
        for k in range(7):
            a = math.pi * (k / 6)
            band(mk, [Vector((math.cos(a) * r * .62, y - .05 + math.sin(a) * r * .1, zm)), Vector((math.cos(a) * r * .3, y + r * .55, zm))], [N, N], .07, thick=.008, col=white)
        ellipsoid(mk, Vector((0, y - r * .25, zm)), (r * .45, r * .25, .006), white, seg=16, rings=4)
    elif kind == "hyuga":         # a diamond in a ring
        pts = [Vector((0, y + r * .6, zm)), Vector((r * .45, y, zm)), Vector((0, y - r * .6, zm)), Vector((-r * .45, y, zm)), Vector((0, y + r * .6, zm))]
        band(mk, pts, [N] * 5, .08, thick=.008, col=white)
    elif kind == "akimichi":      # three round leaves
        for k in range(3):
            a = math.pi / 2 + k * math.tau / 3
            ellipsoid(mk, Vector((math.cos(a) * r * .38, y + math.sin(a) * r * .38, zm)), (r * .25, r * .25, .006), white, seg=12, rings=4)
    elif kind == "aburame":       # a ring of seven dots
        for k in range(7):
            a = k * math.tau / 7
            ellipsoid(mk, Vector((math.cos(a) * r * .5, y + math.sin(a) * r * .5, zm)), (r * .1, r * .1, .006), white, seg=8, rings=4)
    elif kind == "inuzuka":       # two fangs
        for sx in (-1, 1):
            band(mk, [Vector((sx * r * .3, y + r * .45, zm)), Vector((sx * r * .18, y - r * .4, zm))], [N, N], .1, thick=.008, col=white)
    elif kind == "nara":          # antlers
        for sx in (-1, 1):
            band(mk, [Vector((0, y - r * .5, zm)), Vector((sx * r * .3, y, zm)), Vector((sx * r * .5, y + r * .55, zm))], [N] * 3, .06, thick=.008, col=white)
            band(mk, [Vector((sx * r * .3, y, zm)), Vector((sx * r * .1, y + r * .45, zm))], [N, N], .05, thick=.008, col=white)
    elif kind == "yamanaka":      # a five-petal flower
        for k in range(5):
            a = math.pi / 2 + k * math.tau / 5
            ellipsoid(mk, Vector((math.cos(a) * r * .35, y + math.sin(a) * r * .35, zm)), (r * .2, r * .2, .006), white, seg=10, rings=4)


def _jacket(o, slot, length=.5, pad=.07, sleeves=.95, lower=None, seed=0):
    """A wrapped work jacket (the village's everyday top): the body, its crossed collar, its skirt to
    `length` below the hips, its sleeves to `sleeves` of the upper arm (and the forearm when > 1)."""
    up = o.add("UpperTorso", slot, name="Jacket")
    sleeve(up, "UpperTorso", -.02, 1.0, pad, folds=.012, seed=seed, yoke=(.42, .34))
    F_lapel(o, slot + "Collar")
    if length:
        hip_skirt(o, slot, length, pad + .04, .05, seed + 1, name="JacketSkirt")
    o.both("UpperArm", slot, lambda pc, part: sleeve(pc, part, -.06, min(1.02, sleeves), .03, flare=.04, seed=seed + 2))
    if sleeves > 1:
        o.both("LowerArm", slot, lambda pc, part: sleeve(pc, part, -.02, sleeves - 1, .04, flare=.05, seed=seed + 3))


def _trousers(o, slot, to=.8, pad=.1, seed=0):
    lo = o.add("LowerTorso", slot, name="Seat")
    sleeve(lo, "LowerTorso", .3, 1.05, .08, seed=seed)
    o.both("UpperLeg", slot, lambda pc, part: sleeve(pc, part, -.04, 1.03, pad, flare=.04, seed=seed + 1, folds=.02))
    if to:
        o.both("LowerLeg", slot, lambda pc, part: sleeve(pc, part, -.03, to, pad + .02, flare=-.02, seed=seed + 2, folds=.02))


def item_v07_hyuga():          # a Hyûga elder of the house: a pale wrapped jacket over dark hakama, the pale eyes
    o = O().Out()
    _jacket(o, "Jacket", length=.35, sleeves=1.6, seed=101)
    hip_skirt(o, "Hakama", 2.0, .14, .14, 102, name="Hakama")
    obi(o, "Belt", .8, 1.0, .1)
    crest(o, "hyuga")
    _hair(o, "short")
    face_kind(o, smile=False, pale=True, wrinkles=1)
    tabi_zori(o, sock_slot="Tabi")
    return o.items


def item_v08_akimichi():       # an Akimichi cook-shop owner: big and round, a short jacket, a head scarf, wide trousers
    o = O().Out()
    _jacket(o, "Jacket", length=.3, pad=.12, sleeves=.7, seed=111)
    obi(o, "Belt", .78, 1.0, .16)
    crest(o, "akimichi", pad=.14)
    _trousers(o, "Pants", to=.7, pad=.13, seed=112)
    hs = o.add("Head", "Scarf", name="HeadScarf")
    rows = []
    for k in range(6):
        u = k / 5
        a = .68 * (1 - .7 * u ** 2)
        rows.append([Vector((a * math.copysign(abs(math.cos(t)) ** .75, math.cos(t)), .32 + .34 * u, a * math.copysign(abs(math.sin(t)) ** .75, math.sin(t)))) for t in [i / 28 * math.tau for i in range(28)]])
    loft(hs, rows, O().shade(.92, .04), cap0=False, cap1=True)
    _hair(o, "short")
    face_kind(o, smile=True, closed=True, wrinkles=1)
    tabi_zori(o, sole_slot="Sole", strap_slot="Strap")
    return o.items


def item_v09_aburame():        # an Aburame: a buttoned dark jacket to the thighs, its standing collar, round dark glasses
    o = O().Out()
    _jacket(o, "Coat", length=.9, pad=.08, sleeves=1.9, seed=121)
    _high_collar(o, "Coat", h=.28, flare=.0, open_front=False)
    crest(o, "aburame")
    _trousers(o, "Pants", to=.9, pad=.08, seed=122)
    gl = o.add("Head", "Glass", mat="SmoothPlastic", name="Glasses")
    for sx in (-1, 1):
        ellipsoid(gl, Vector((sx * .22, .1, -.63)), (.13, .11, .03), O().shade(.3, .02), seg=12, rings=6)
    O().box(gl, (0, .12, -.64), (.1, .02, .01), O().shade(.3, .02))
    _hair(o, "short")
    face_kind(o, smile=False)
    o.items += item_v02_sandals()
    return o.items


def item_v10_inuzuka():        # an Inuzuka dog-keeper: a sleeveless padded vest over a dark shirt, the red fangs
    o = O().Out()
    up = o.add("UpperTorso", "Shirt", name="Shirt")
    sleeve(up, "UpperTorso", -.02, 1.0, .04, folds=.01, seed=131, yoke=(.4, .32))
    o.both("UpperArm", "Shirt", lambda pc, part: sleeve(pc, part, -.06, 1.02, .02, seed=132))
    v = o.add("UpperTorso", "Vest", name="Vest")
    sleeve(v, "UpperTorso", -.04, 1.0, .12, folds=.012, seed=133, thick=.05, yoke=(.46, .38))
    fur = o.add("UpperTorso", "Fur", name="FurCollar")
    sleeve(fur, "UpperTorso", -.1, .1, .16, thick=.06, folds=.03, seed=134)
    crest(o, "inuzuka", pad=.14)
    _trousers(o, "Pants", to=.6, pad=.08, seed=135)
    _hair(o, "wild")
    mk = o.add("Head", "Paint", mat="SmoothPlastic", name="Fangs")
    for sx in (-1, 1):
        band(mk, [Vector((sx * .26, -.02, -.605)), Vector((sx * .3, -.2, -.605)), Vector((sx * .34, -.02, -.605))], [Vector((0, 0, -1))] * 3, .06, thick=.008)
    face_kind(o, smile=True)
    o.items += item_v02_sandals()
    return o.items


def item_v11_nara():           # a Nara deer-keeper: a brown farm jacket, a straw hat on his back, the ponytail
    o = O().Out()
    _jacket(o, "Jacket", length=.4, sleeves=1.5, seed=141)
    obi(o, "Belt", .82, 1.0, .1)
    crest(o, "nara")
    _trousers(o, "Pants", to=.5, pad=.1, seed=142)
    o.both("LowerLeg", "Wrap", lambda pc, part: sleeve(pc, part, .45, .98, .03, thick=.02, folds=.012, seed=143))
    _hair(o, "pony")
    face_kind(o, smile=False, closed=True)
    tabi_zori(o, sole_slot="Sole", strap_slot="Strap")
    return o.items


def item_v12_yamanaka():       # a Yamanaka florist: a light shirt, a long green apron with its pocket, fair short hair
    o = O().Out()
    _jacket(o, "Shirt", length=0, pad=.04, sleeves=.6, seed=151)
    _trousers(o, "Pants", to=.9, pad=.07, seed=152)
    S = O().size("UpperTorso")
    ap = o.add("UpperTorso", "Apron", name="Apron")
    zf = -(S.z / 2 + .1)
    grid = [[Vector((-.6 + 1.2 * j / 8, S.y / 2 - .3 - u * 2.6, zf - .03 * u)) for j in range(9)] for u in [i / 8 for i in range(9)]]
    panel(ap, grid, .03, O().shade(.92, .04), rim=O().shade(.8, .02), inward_dir=(0, 0, 1))
    tie = o.add("UpperTorso", "Apron", name="ApronTie")
    sleeve(tie, "UpperTorso", .85, .93, .12, thick=.02, folds=0.0)
    crest(o, "yamanaka")
    fl = o.add("UpperTorso", "Flower", mat="SmoothPlastic", name="Flower")
    for k in range(5):
        a = k / 5 * math.tau
        ellipsoid(fl, Vector((.4 + .07 * math.cos(a), .3 + .07 * math.sin(a), zf - .05)), (.06, .06, .03), O().shade(.95, .03), seg=8, rings=5)
    _hair(o, "fringe")
    face_kind(o, smile=True)
    tabi_zori(o, sole_slot="Sole", strap_slot="Strap")
    return o.items


def item_v14_uchiha_man():     # an Uchiha townsman: a dark wrapped jacket to the hips, grey trousers, the crest
    o = O().Out()
    _jacket(o, "Jacket", length=.45, sleeves=1.5, seed=161)
    obi(o, "Belt", .82, 1.0, .1)
    crest(o, "uchiha")
    _trousers(o, "Pants", to=.8, pad=.09, seed=162)
    _hair(o, "short")
    face_kind(o, smile=False)
    tabi_zori(o, sock_slot="Tabi")
    return o.items


def item_v15_uchiha_police():  # an officer of the quarter's police: the dark uniform, a grey vest, the crest on the back
    o = O().Out()
    o.items += item_v02_suit()
    S = O().size("UpperTorso")
    v = o.add("UpperTorso", "Vest", name="Vest")
    sleeve(v, "UpperTorso", -.04, 1.06, .13, folds=.004, seed=171, thick=.06, yoke=(.46, .38))
    _high_collar(o, "Vest", h=.22, flare=.0, open_front=False)
    crest(o, "uchiha", pad=.2)
    arm = o.add("RightUpperArm", "Band", name="Armband")
    sleeve(arm, "RightUpperArm", .3, .5, .06, thick=.02, folds=0.0)
    _band_head(o, "Band", y=.32)
    _hair(o, "short")
    face_kind(o, smile=False, brows_down=True)
    o.items += item_v02_sandals()
    return o.items


def item_v16_uchiha_woman():   # an Uchiha woman: a dark kimono, a light apron, her hair tied low, the crest
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Kimono")
    sleeve(up, "UpperTorso", -.02, 1.0, .05, folds=.01, seed=181, yoke=(.42, .34))
    F_lapel(o, "Collar")
    hip_skirt(o, "Cloth", 2.0, .1, .05, 182)
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, 1.02, .03, flare=.03, seed=183))
    o.both("LowerArm", "Cloth", lambda pc, part: sleeve(pc, part, -.02, .55, .05, flare=.06, seed=184))
    ap = o.add("LowerTorso", "Apron", name="Apron")
    Sl = O().size("LowerTorso")
    grid = [[Vector((-.58 + 1.16 * j / 8, Sl.y / 2 - u * 1.5, -(Sl.z / 2 + .18) - .04 * u)) for j in range(9)] for u in [i / 6 for i in range(7)]]
    panel(ap, grid, .03, O().shade(.92, .04), rim=O().shade(.8, .02), inward_dir=(0, 0, 1))
    obi(o, "Obi", .72, 1.0, .1)
    crest(o, "uchiha", y=.05, r=.42)
    from wardrobe_models import lock, skull
    h = o.add("Head", "Hair")
    skull(h, front=2.1, r=(.64, .66), top=.66, y0=.05, z_off=.02, hairline=.44)
    ellipsoid(h, Vector((0, -.1, .62)), (.2, .22, .16), O().shade(.92, .05), seg=12, rings=8)     # tied low at the nape
    face_kind(o, smile=True)
    tabi_zori(o, sock_slot="Tabi")
    return o.items


def item_v17_uchiha_kid():     # an Uchiha child: a dark tee with the crest, shorts
    o = O().Out()
    _suit(o, "Shirt", long_arms=False, seed=191)
    _legs(o, "Shorts", to=0.0, pad=.07, seed=192)
    crest(o, "uchiha", r=.42, pad=.06)
    _hair(o, "fringe")
    face_kind(o, smile=True)
    tabi_zori(o, sole_slot="Sole", strap_slot="Strap")
    return o.items


MODELS = {
    "V01Kimono": item_v01_kimono, "V01Haori": item_v01_haori, "V01Hair": item_v01_hair, "V01Face": item_v01_face, "V01Feet": item_v01_feet,
    "V02Suit": item_v02_suit, "V02Vest": item_v02_vest, "V02Headband": item_v02_headband, "V02Hair": item_v02_hair,
    "V02Face": item_v02_face, "V02Sandals": item_v02_sandals,
    "V03Happi": item_v03_happi, "V03Apron": item_v03_apron, "V03Trousers": item_v03_trousers, "V03Towel": item_v03_towel,
    "V03Hair": item_v03_hair, "V03Face": item_v03_face, "V03Geta": item_v03_geta,
    "V04Boy": item_v04_boy, "V05Girl": item_v05_girl, "V06Guard": item_v06_guard, "V07Hyuga": item_v07_hyuga,
    "V08Akimichi": item_v08_akimichi, "V09Aburame": item_v09_aburame, "V10Inuzuka": item_v10_inuzuka,
    "V11Nara": item_v11_nara, "V12Yamanaka": item_v12_yamanaka, "V13Fruit": item_v13_fruit,
    "V14UchihaMan": item_v14_uchiha_man, "V15UchihaPolice": item_v15_uchiha_police, "V16UchihaWoman": item_v16_uchiha_woman, "V17UchihaKid": item_v17_uchiha_kid,
}

SETS = {
    "PnjV01": ("Grandmother", [
        ("V01Kimono", {"Cloth": (112, 62, 96), "Collar": (236, 230, 216), "Obi": (206, 160, 64), "Cord": (176, 52, 48)}),
        ("V01Haori", {"Haori": (128, 126, 130)}),
        ("V01Hair", {"Hair": (196, 194, 198), "Pin": (120, 70, 44)}),
        ("V01Face", {"Ink": (40, 30, 28), "Line": (150, 100, 76)}),
        ("V01Feet", {"Tabi": (240, 238, 232), "Sole": (150, 112, 74), "Strap": (110, 40, 60)}),
    ]),
    "PnjV02": ("Chunin", [
        ("V02Suit", {"Suit": (40, 48, 76), "Tape": (232, 228, 218)}),
        ("V02Vest", {"Vest": (104, 128, 78), "Pocket": (96, 118, 72), "Trim": (70, 86, 52)}),
        ("V02Headband", {"Band": (40, 48, 76), "Plate": (200, 204, 210)}),
        ("V02Hair", {"Hair": (34, 30, 34)}),
        ("V02Face", {"Ink": (36, 28, 28), "Line": (140, 96, 70)}),
        ("V02Sandals", {"Sandal": (44, 54, 86)}),
    ]),
    "PnjV03": ("Merchant", [
        ("V03Happi", {"Cloth": (150, 92, 52), "Band": (70, 44, 30), "Belt": (60, 40, 30)}),
        ("V03Apron", {"Apron": (54, 58, 72), "Tie": (54, 58, 72)}),
        ("V03Trousers", {"Pants": (116, 116, 120)}),
        ("V03Towel", {"Towel": (236, 232, 222)}),
        ("V03Hair", {"Hair": (52, 44, 40)}),
        ("V03Face", {"Ink": (40, 30, 28), "Line": (150, 100, 76)}),
        ("V03Geta", {"Wood": (164, 120, 80), "Strap": (170, 46, 40)}),
    ]),
    "PnjV04": ("Village Boy", [("V04Boy", {"Shirt": (236, 196, 70), "Stripe": (60, 90, 160), "Shorts": (70, 100, 60), "Scarf": (60, 120, 200),
        "Hair": (90, 60, 40), "Goggles": (150, 210, 230), "Strap": (40, 40, 44), "Ink": (36, 28, 28), "Sole": (150, 112, 74)})]),
    "PnjV05": ("Village Girl", [("V05Girl", {"Cloth": (236, 150, 170), "Collar": (240, 236, 226), "Obi": (230, 200, 90), "Hair": (60, 40, 32),
        "Ink": (36, 28, 28), "Tabi": (240, 238, 232), "Sole": (150, 112, 74), "Strap": (190, 50, 60)})]),
    "PnjV06": ("Gate Guard", [("V06Guard", {"Suit": (40, 48, 76), "Tape": (232, 228, 218), "Vest": (104, 128, 78), "Pocket": (96, 118, 72),
        "Trim": (70, 86, 52), "Sandal": (44, 54, 86), "Band": (46, 60, 110), "Plate": (200, 204, 210), "Ink": (36, 28, 28)}), ("V03Hair", {"Hair": (40, 34, 34)})]),
    "PnjV07": ("Hyuga", [("V07Hyuga", {"Jacket": (226, 220, 232), "JacketCollar": (110, 96, 140), "Hakama": (60, 56, 76), "Belt": (110, 96, 140),
        "Crest": (110, 96, 140), "CrestMark": (236, 232, 240), "Hair": (40, 34, 44), "Ink": (60, 56, 70), "Line": (150, 110, 100), "Eye": (224, 218, 240),
        "Tabi": (240, 238, 232), "Sole": (60, 52, 50), "Strap": (40, 40, 44)})]),
    "PnjV08": ("Akimichi", [("V08Akimichi", {"Jacket": (96, 120, 70), "JacketCollar": (60, 70, 44), "Belt": (170, 60, 40), "Crest": (170, 60, 40),
        "CrestMark": (240, 220, 160), "Pants": (110, 86, 64), "Scarf": (236, 196, 90), "Hair": (120, 70, 44), "Ink": (36, 28, 28), "Line": (150, 100, 76),
        "Sole": (150, 112, 74), "Strap": (60, 50, 44)})]),
    "PnjV09": ("Aburame", [("V09Aburame", {"Coat": (70, 84, 78), "CoatCollar": (50, 60, 56), "Crest": (40, 46, 44), "CrestMark": (190, 210, 170),
        "Pants": (54, 50, 60), "Glass": (30, 30, 36), "Hair": (40, 36, 30), "Ink": (36, 28, 28), "Sandal": (44, 54, 86)})]),
    "PnjV10": ("Inuzuka", [("V10Inuzuka", {"Shirt": (54, 50, 60), "Vest": (120, 96, 72), "Fur": (230, 226, 216), "Crest": (150, 40, 40),
        "CrestMark": (236, 232, 222), "Pants": (70, 66, 76), "Hair": (70, 46, 34), "Paint": (190, 40, 40), "Ink": (36, 28, 28), "Sandal": (44, 54, 86)})]),
    "PnjV11": ("Nara", [("V11Nara", {"Jacket": (126, 96, 62), "JacketCollar": (80, 60, 40), "Belt": (60, 80, 60), "Crest": (60, 80, 60),
        "CrestMark": (236, 228, 200), "Pants": (90, 84, 70), "Wrap": (220, 214, 200), "Hair": (34, 30, 34), "Ink": (36, 28, 28),
        "Sole": (150, 112, 74), "Strap": (60, 50, 44)})]),
    "PnjV12": ("Yamanaka", [("V12Yamanaka", {"Shirt": (236, 230, 218), "ShirtCollar": (200, 190, 170), "Pants": (90, 90, 110), "Apron": (70, 130, 80),
        "Crest": (70, 130, 80), "CrestMark": (250, 236, 180), "Flower": (240, 120, 160), "Hair": (236, 206, 120), "Ink": (40, 70, 110),
        "Sole": (150, 112, 74), "Strap": (60, 50, 44)})]),
    "PnjV13": ("Fruit Seller", [("V13Fruit", {"Cloth": (70, 110, 130), "Collar": (236, 230, 216), "Tasuki": (200, 60, 50), "Apron": (236, 228, 206),
        "Obi": (60, 54, 50), "Scarf": (236, 196, 120), "Hair": (50, 40, 36), "Ink": (40, 30, 28), "Line": (150, 100, 76), "Tabi": (240, 238, 232),
        "Sole": (150, 112, 74), "Strap": (60, 50, 44)})]),
    "PnjV14": ("Uchiha", [("V14UchihaMan", {"Jacket": (40, 40, 56), "JacketCollar": (150, 40, 40), "Belt": (150, 40, 40), "Crest": (196, 46, 40),
        "CrestMark": (240, 236, 228), "Pants": (100, 100, 108), "Hair": (24, 22, 30), "Ink": (30, 26, 30), "Tabi": (240, 238, 232),
        "Sole": (60, 50, 44), "Strap": (40, 40, 44)})]),
    "PnjV15": ("Uchiha Police", [("V15UchihaPolice", {"Suit": (30, 30, 36), "Tape": (232, 228, 218), "Vest": (84, 86, 94), "Pocket": (70, 72, 80),
        "Crest": (196, 46, 40), "CrestMark": (240, 236, 228), "Band": (40, 40, 48), "Plate": (200, 204, 210), "Hair": (24, 22, 30), "Ink": (30, 26, 30),
        "Sandal": (30, 30, 36)})]),
    "PnjV16": ("Uchiha Woman", [("V16UchihaWoman", {"Cloth": (40, 38, 56), "Collar": (236, 230, 216), "Apron": (230, 224, 214), "Obi": (150, 40, 40),
        "Crest": (196, 46, 40), "CrestMark": (240, 236, 228), "Hair": (24, 22, 30), "Ink": (30, 26, 30), "Tabi": (240, 238, 232), "Sole": (60, 50, 44),
        "Strap": (150, 40, 40)})]),
    "PnjV17": ("Uchiha Kid", [("V17UchihaKid", {"Shirt": (34, 40, 64), "Shorts": (220, 216, 206), "Crest": (196, 46, 40), "CrestMark": (240, 236, 228),
        "Hair": (24, 22, 30), "Ink": (30, 26, 30), "Sole": (60, 50, 44), "Strap": (40, 40, 44)})]),
}

# ------------------------------------------------------------------ the crowd: variants of every type
# (25/12, « une multitude ») each type again in other colours (its cloth, its hair), so a street is
# never twenty copies of the same fourteen people
_PALETTES = [
    {"Cloth": (70, 96, 120), "Shirt": (150, 70, 60), "Haori": (90, 70, 60), "Robe": (220, 218, 228), "Coat": (70, 76, 90), "Jacket": (96, 100, 80),
     "Hair": (60, 40, 30), "Apron": (60, 70, 90), "Obi": (180, 120, 60), "Vest": (98, 124, 76), "Pants": (80, 80, 90), "Shorts": (60, 70, 90)},
    {"Cloth": (150, 110, 70), "Shirt": (70, 120, 90), "Haori": (60, 64, 80), "Robe": (236, 230, 210), "Coat": (90, 80, 60), "Jacket": (130, 90, 60),
     "Hair": (30, 26, 30), "Apron": (220, 214, 200), "Obi": (90, 60, 120), "Vest": (110, 132, 80), "Pants": (110, 90, 70), "Shorts": (120, 60, 50)},
    {"Cloth": (110, 60, 70), "Shirt": (60, 80, 140), "Haori": (120, 110, 100), "Robe": (214, 210, 200), "Coat": (60, 66, 60), "Jacket": (70, 80, 100),
     "Hair": (150, 100, 60), "Apron": (120, 50, 50), "Obi": (60, 110, 100), "Vest": (102, 126, 74), "Pants": (60, 60, 64), "Shorts": (230, 226, 216)},
]
for _k in [k for k in SETS if k.startswith("PnjV")]:
    _nm, _parts = SETS[_k]
    for _vi, _pal in enumerate(_PALETTES):
        _new = []
        for _m, _cols in _parts:
            _c = dict(_cols)
            for _slot in list(_c):
                if _slot in _pal and not (_k in ("PnjV07",) and _slot == "Robe") and not (_k in ("PnjV14", "PnjV15", "PnjV16", "PnjV17") and _slot in ("Shirt", "Hair", "Vest", "Suit", "Jacket", "Cloth")):
                    _c[_slot] = _pal[_slot]
            _new.append((_m, _c))
        SETS["%s%s" % (_k, "abc"[_vi])] = (_nm, _new)
