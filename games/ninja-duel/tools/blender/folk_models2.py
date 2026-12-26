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
    _band_head(o, "Band", y=.3)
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
    """(26/12, François : « du côté du CM, sa manière de faire les tenues, bonnes, ces bandeaux aussi »)
    The headband the CM's way (tools/marketing/.../one_jutsu_left/models.py `band`): a thick band
    standing off the head, two cream pipings along its edges, a knot block at the back and its
    tails; the plate in front."""
    b = o.add("Head", slot, name="Band")
    w = width if width < .1 else max(width, .24)
    pts, nms = [], []
    for i in range(41):
        t = i / 40 * math.tau
        c, s_ = math.cos(t), math.sin(t)
        pts.append(Vector((.67 * math.copysign(abs(c) ** .72, c), y, .67 * math.copysign(abs(s_) ** .72, s_))))
        nms.append(Vector((c, 0, s_)))
    band(b, pts, nms, w, thick=.05)
    pip = o.add("Head", "Piping", name="Piping") if w >= .1 else None
    for dy in (() if pip is None else (-w / 2 + .03, w / 2 - .03)):
        pp = [Vector((p.x * 1.045, p.y + dy, p.z * 1.045)) for p in pts]
        band(pip, pp, nms, .025, thick=.018)
    if w >= .1:
        O().box(b, (0, y, .72), (.13, w / 2 + .03, .07), O().shade(.9, .04))      # the knot
    if plate:
        p = o.add("Head", "Plate", mat="Metal", name="Plate")
        O().box(p, (0, y, -.7), (.28, w / 2 - .02, .018), O().shade(.95, .03))
    if tails:
        for sx in (-1, 1):
            band(b, [Vector((sx * .06, y - .02, .74)), Vector((sx * .16, y - .22, .8)), Vector((sx * .24, y - .5, .82))], [Vector((0, 0, 1))] * 3, .11, thick=.025)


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
    E = lambda c, rx, ry: ellipsoid(mk, Vector((c[0], y + c[1], zm)), (rx, ry, .006), white, seg=12, rings=4)
    L = lambda pts, w: band(mk, [Vector((px, y + py, zm)) for px, py in pts], [N] * len(pts), w, thick=.008, col=white)
    # (25/12, 23 h 39, « plus proche ») each clan's own thing, drawn for the game, not its emblem
    if kind == "uchiha":          # an open folding fan (the clan of the fan and of fire)
        piv = (0, -r * .55)
        for k in range(7):
            a = math.radians(40 + 100 * k / 6)
            L([piv, (math.cos(a) * r * .8, -r * .55 + math.sin(a) * r * .95)], .045)
        L([(math.cos(math.radians(40 + 100 * k / 10)) * r * .8, -r * .55 + math.sin(math.radians(40 + 100 * k / 10)) * r * .95) for k in range(11)], .09)
        E(piv, r * .1, r * .1)
    elif kind == "hyuga":         # an eye, its pale iris
        L([(-r * .7, 0), (-r * .3, r * .3), (r * .3, r * .3), (r * .7, 0)], .06)
        L([(-r * .7, 0), (-r * .3, -r * .3), (r * .3, -r * .3), (r * .7, 0)], .06)
        E((0, 0), r * .2, r * .2)
    elif kind == "akimichi":      # a butterfly
        for sx in (-1, 1):
            E((sx * r * .34, r * .2), r * .3, r * .26)
            E((sx * r * .26, -r * .3), r * .2, r * .18)
        L([(0, r * .45), (0, -r * .5)], .07)
    elif kind == "aburame":       # a beetle
        E((0, -r * .1), r * .28, r * .38)
        E((0, r * .4), r * .14, r * .12)
        for sx in (-1, 1):
            for j, yy in enumerate((.15, -.1, -.35)):
                L([(sx * r * .22, r * yy), (sx * r * .55, r * (yy + .1 - j * .1))], .04)
    elif kind == "inuzuka":       # a dog's paw print
        E((0, -r * .2), r * .3, r * .26)
        for k, (px, py) in enumerate(((-.42, .2), (-.15, .42), (.15, .42), (.42, .2))):
            E((r * px, r * py), r * .12, r * .14)
    elif kind == "nara":          # a stag's head
        E((0, -r * .25), r * .18, r * .3)
        for sx in (-1, 1):
            E((sx * r * .25, r * .0), r * .12, r * .06)
            L([(sx * r * .1, r * .05), (sx * r * .3, r * .35), (sx * r * .55, r * .65)], .05)
            L([(sx * r * .3, r * .35), (sx * r * .12, r * .6)], .04)
            L([(sx * r * .42, r * .5), (sx * r * .68, r * .45)], .04)
    elif kind == "yamanaka":      # a flower on its stem
        for k in range(5):
            a = math.pi / 2 + k * math.tau / 5
            E((math.cos(a) * r * .28, r * .15 + math.sin(a) * r * .28), r * .17, r * .17)
        L([(0, -r * .05), (0, -r * .7)], .05)
        E((r * .18, -r * .45), r * .14, r * .07)


def _jacket(o, slot, length=.5, pad=.07, sleeves=.95, lower=None, seed=0):
    """A wrapped work jacket (the village's everyday top): the body, its crossed collar, its skirt to
    `length` below the hips, its sleeves to `sleeves` of the upper arm (and the forearm when > 1)."""
    up = o.add("UpperTorso", slot, name="Jacket")
    sleeve(up, "UpperTorso", -.02, 1.0, pad, folds=.012, seed=seed, yoke=(.42, .34))
    F_lapel(o, slot + "Collar")
    if length:
        hip_skirt(o, slot, length, pad + .04, .05, seed + 1, name="JacketSkirt")
    o.both("UpperArm", slot, lambda pc, part: sleeve(pc, part, -.06, min(1.02, sleeves), .06, flare=.03, seed=seed + 2))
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



# ------------------------------------------------------------------ batch 3 (25/12, 23 h 39)
# François : « vieux, jeune, emmenés de l'académie, ANBU, jônin, maître de classe, cheveux et tenues ».
def _hair2(o, kind, seed=0):
    """More heads of hair: a bald crown with its white ring, a bob, a low tail, a topknot, messy."""
    from wardrobe_models import lock, skull
    h = o.add("Head", "Hair")
    if kind == "bald":            # an old man: bald on top, a ring of hair over the ears and the nape
        for k in range(15):
            a = math.radians(70 + 220 * k / 14)
            lock(h, Vector((math.sin(a) * .64, .05, -math.cos(a) * .64)), (math.sin(a) * .3, -1, -math.cos(a) * .3), .28, .22, thick=.06, dark=.85, blunt=.4)
    elif kind == "bob":           # a bob to the jaw, a straight fringe
        skull(h, front=2.1, r=(.66, .68), top=.68, y0=-.2, z_off=.02, hairline=.34)
        for k in range(15):
            a = math.radians(-150 + 300 * k / 14)
            lock(h, Vector((math.sin(a) * .66, .25, math.cos(a) * .66)), (math.sin(a) * .15, -1, math.cos(a) * .15), .62, .3, thick=.07, dark=.75, blunt=.5)
        for k in range(8):
            x = -.45 + .9 * k / 7
            lock(h, Vector((x, .5, -.6)), (0, -1, -.15), .3, .16, thick=.05, dark=.75, blunt=.6)
    elif kind == "lowtail":       # tied low at the nape, the tail down the back
        skull(h, front=2.1, r=(.64, .66), top=.66, y0=-.05, z_off=.02, hairline=.42)
        for k in range(6):
            a = k / 6 * math.tau
            lock(h, Vector((0, -.15, .62)), (math.cos(a) * .15, -1, math.sin(a) * .15 + .25), 1.1, .16, thick=.08, dark=.7, free=True)
        for sx in (-1, 1):
            lock(h, Vector((sx * .45, .45, -.52)), (sx * .1, -1, -.05), .55, .18, thick=.05, dark=.7)
    elif kind == "topknot":       # short on the sides, a knot on the crown
        skull(h, front=2.3, r=(.645, .655), top=.64, y0=-.02, z_off=.0, hairline=.45)
        ellipsoid(h, Vector((0, .74, .1)), (.2, .16, .2), O().shade(.92, .05), seg=12, rings=8)
        for k in range(5):
            a = k / 5 * math.tau
            lock(h, Vector((0, .82, .12)), (math.cos(a) * .5, .6, math.sin(a) * .5), .25, .12, thick=.06, dark=.7, free=True)
    elif kind == "messy":         # a teen's mess: locks every way, longer on top
        skull(h, front=2.1, r=(.66, .68), top=.72, y0=-.05, z_off=.02, hairline=.4)
        for k in range(17):
            a = math.radians(-160 + 320 * k / 16)
            up = .7 if k % 2 else .2
            lock(h, Vector((math.sin(a) * .55, .45, -math.cos(a) * .5)), (math.sin(a) * .7, up, -math.cos(a) * .7), .42, .24, thick=.08, dark=.65, curl=.1 * (k % 3))
    return h


def _strap(o, slot, part="UpperTorso", w=.12, pad=.08):
    """A strap across the chest from the right shoulder to the left hip (a satchel's, a sword's)."""
    S = O().size(part)
    st = o.add(part, slot, name="Strap")
    zf, zb = -(S.z / 2 + pad), S.z / 2 + pad
    pts = [Vector((-S.x / 2 + .1, S.y / 2 + .02, zf * .6)), Vector((0, 0, zf)), Vector((S.x / 2 + pad, -S.y / 2 + .1, 0)),
           Vector((0, 0, zb)), Vector((-S.x / 2 + .1, S.y / 2 + .02, zb * .6))]
    nms = [Vector((0, 1, -.3)).normalized(), Vector((0, 0, -1)), Vector((1, 0, 0)), Vector((0, 0, 1)), Vector((0, 1, .3)).normalized()]
    band(st, pts, nms, w, thick=.03)
    return st


def item_v18_old_man():        # an old man: a grey kimono to the ankles, a brown haori, a white beard, bald
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Kimono")
    sleeve(up, "UpperTorso", -.02, 1.0, .06, folds=.012, seed=201, yoke=(.42, .34))
    F_lapel(o, "Collar")
    hip_skirt(o, "Cloth", 2.15, .1, .07, 202)
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, 1.02, .04, flare=.05, seed=203))
    o.both("LowerArm", "Cloth", lambda pc, part: sleeve(pc, part, -.02, .7, .07, flare=.12, seed=204))
    ha = o.add("UpperTorso", "Haori", name="Haori")
    sleeve(ha, "UpperTorso", -.04, 1.0, .14, folds=.014, seed=205, thick=.05, yoke=(.46, .38))
    hip_skirt(o, "Haori", .7, .18, .06, 206, name="HaoriSkirt")
    o.both("UpperArm", "Haori", lambda pc, part: sleeve(pc, part, -.08, 1.04, .08, flare=.08, seed=207))
    obi(o, "Obi", .76, .98, .09)
    _hair2(o, "bald")
    bd = o.add("Head", "Beard", name="Beard")
    rows = []
    for k in range(6):
        u = k / 5
        w_ = .46 * (1 - .7 * u ** 1.5)
        rows.append([Vector((math.cos(t) * w_, -.3 - .7 * u, -.66 - .06 * u + math.sin(t) * (.09 * (1 - .6 * u)))) for t in [i / 20 * math.tau for i in range(20)]])
    loft(bd, rows, O().shade(.95, .03), cap0=True, cap1=True)
    for sx in (-1, 1):             # the long brows
        band(bd, [Vector((sx * .1, .3, -.62)), Vector((sx * .32, .28, -.63)), Vector((sx * .44, .18, -.6))], [Vector((0, 0, -1))] * 3, .08, thick=.03)
    face_kind(o, smile=True, closed=True, wrinkles=2)
    tabi_zori(o, sock_slot="Tabi")
    return o.items


def item_v19_young_woman():    # a young kunoichi off duty: a wrap top with a high collar, a short skirt over shorts, arm warmers, a bob
    o = O().Out()
    up = o.add("UpperTorso", "Top", name="Top")
    sleeve(up, "UpperTorso", -.02, 1.0, .05, folds=.01, seed=211, yoke=(.42, .34))
    _high_collar(o, "Top", h=.2, flare=.0, open_front=False)
    hip_skirt(o, "Skirt", .75, .1, .14, 212, split=True)
    _legs(o, "Shorts", to=0.0, pad=.04, seed=213)
    o.both("LowerArm", "Warmer", lambda pc, part: sleeve(pc, part, .05, .95, .05, flare=.06, folds=.02, seed=214))
    o.both("LowerLeg", "Wrap", lambda pc, part: sleeve(pc, part, .1, .5, .03, thick=.02, folds=.012, seed=215))
    obi(o, "Belt", .88, 1.0, .08)
    _hair2(o, "bob")
    face_kind(o, smile=True)
    o.items += item_v02_sandals()
    return o.items


def item_v20_teacher():        # the academy's class master: the chûnin's uniform, a scroll in his belt, glasses, a topknot
    o = O().Out()
    o.items += item_v02_suit() + item_v02_vest() + item_v02_sandals()
    _band_head(o, "Band", y=.3)
    S = O().size("LowerTorso")
    sc = o.add("LowerTorso", "Scroll", name="Scroll")
    rows = [[Vector((-.6 + 1.2 * u, .35 + math.sin(t) * .16, S.z / 2 + .25 + math.cos(t) * .16)) for t in [i / 16 * math.tau for i in range(16)]] for u in (0, .1, .9, 1)]
    loft(sc, rows, O().shade(.95, .04), cap0=True, cap1=True)
    O().box(sc, (0, .35, S.z / 2 + .25), (.08, .17, .17), O().shade(.8, .03))
    gl = o.add("Head", "Glass", mat="SmoothPlastic", name="Glasses")
    N = Vector((0, 0, -1))
    for sx in (-1, 1):
        pts = [Vector((sx * .22 + .12 * math.cos(t), .08 + .1 * math.sin(t), -.63)) for t in [i / 16 * math.tau for i in range(17)]]
        band(gl, pts, [N] * 17, .025, thick=.015)
    band(gl, [Vector((-.1, .1, -.64)), Vector((.1, .1, -.64))], [N, N], .02, thick=.015)
    _hair2(o, "topknot")
    face_kind(o, smile=True)
    return o.items


def item_v21_student():        # an academy pupil: a tunic, shorts, a cloth band with no plate yet, his satchel, goggles round the neck
    o = O().Out()
    _suit(o, "Shirt", long_arms=False, seed=221)
    hip_skirt(o, "Shirt", .25, .08, .04, 222, name="ShirtHem")
    _legs(o, "Shorts", to=.15, pad=.06, seed=223)
    _band_head(o, "Band", y=.35, width=.12, tails=True, plate=False)
    _strap(o, "Strap", w=.1)
    S = O().size("UpperTorso")
    bag = o.add("UpperTorso", "Bag", name="Satchel")
    O().box(bag, (S.x / 2 + .02, -S.y / 2 - .25, 0), (.14, .3, .34), O().shade(.92, .05))
    O().box(bag, (S.x / 2 + .17, -S.y / 2 - .15, 0), (.02, .18, .3), O().shade(.8, .03))
    gg = o.add("UpperTorso", "Goggles", name="Goggles")
    for sx in (-1, 1):
        ellipsoid(gg, Vector((sx * .2, S.y / 2 - .08, -(S.z / 2 + .14))), (.14, .1, .05), O().shade(.95, .02), seg=12, rings=6)
    _hair(o, "fringe")
    face_kind(o, smile=True)
    tabi_zori(o, sole_slot="Sole", strap_slot="Thong")
    return o.items


def item_v22_anbu():           # an ANBU: the dark sleeveless suit, the pale armour on the chest, arm guards, a sword on the back, an animal mask
    o = O().Out()
    up = o.add("UpperTorso", "Suit", name="Suit")
    sleeve(up, "UpperTorso", -.02, 1.0, .03, folds=.004, seed=231, yoke=(.4, .32))
    lo = o.add("LowerTorso", "Suit", name="Seat")
    sleeve(lo, "LowerTorso", .2, 1.05, .04, seed=232)
    _legs(o, "Suit", to=.98, pad=.035, seed=233)
    ar = o.add("UpperTorso", "Armor", name="Armor")
    sleeve(ar, "UpperTorso", .02, .72, .11, folds=.0, seed=234, thick=.07, yoke=(.44, .36))
    for y0 in (.25, .48):        # the plates' lines
        sleeve(ar, "UpperTorso", y0, y0 + .03, .185, thick=.01, folds=0.0)
    o.both("LowerArm", "Guard", lambda pc, part: sleeve(pc, part, .05, .85, .06, thick=.05, folds=.0, seed=235))
    o.both("UpperArm", "Wrap", lambda pc, part: sleeve(pc, part, .6, .98, .03, thick=.02, folds=.012, seed=236))
    o.both("LowerLeg", "Wrap", lambda pc, part: sleeve(pc, part, .45, .98, .045, thick=.02, folds=.012, seed=237))
    _strap(o, "Strap", w=.09, pad=.13)
    S = O().size("UpperTorso")
    sw = o.add("UpperTorso", "Blade", name="Sword")
    O().box(sw, (-.35, -.1, S.z / 2 + .2), (.06, .95, .05), O().shade(.9, .03))
    O().box(sw, (-.35, .9, S.z / 2 + .2), (.13, .03, .07), O().shade(.85, .03))
    O().box(sw, (-.35, 1.2, S.z / 2 + .2), (.045, .28, .045), O().shade(.7, .03))
    m = o.add("Head", "Mask", mat="SmoothPlastic", name="Mask")
    rows = []
    for k in range(7):
        u = k / 6
        yy = .5 - u * 1.05
        w_ = .62 * (1 - .25 * (2 * u - 1) ** 2) - .08 * u
        rows.append([Vector((math.sin(t) * w_, yy, -.62 - .12 * math.cos(t) - .06 * (1 - abs(2 * u - 1)) - .08 * u * u)) for t in [i / 20 * (math.pi * 1.1) - math.pi * .55 for i in range(21)]])
    loft(m, rows, O().shade(.97, .02), cap0=False, cap1=False)
    ey = o.add("Head", "Ink", mat="SmoothPlastic", name="MaskEyes")
    for sx in (-1, 1):
        ellipsoid(ey, Vector((sx * .22, .12, -.79)), (.1, .05, .02), grey(1), seg=12, rings=6)
    pt = o.add("Head", "Paint", mat="SmoothPlastic", name="MaskPaint")
    N = Vector((0, 0, -1))
    for sx in (-1, 1):
        band(pt, [Vector((sx * .12, .38, -.79)), Vector((sx * .3, .26, -.78))], [N, N], .04, thick=.012)
        band(pt, [Vector((sx * .2, -.05, -.81)), Vector((sx * .4, -.2, -.76))], [N, N], .05, thick=.012)
    _hair(o, "spiky")
    o.items += item_v02_sandals()
    return o.items


def item_v23_jonin():          # a jônin: the uniform and vest, his holster on the thigh, pouches at the back, gloves, the band worn low
    o = O().Out()
    o.items += item_v02_suit() + item_v02_vest() + item_v02_sandals()
    _band_head(o, "Band", y=.28, width=.17)
    hs = o.add("RightUpperLeg", "Holster", name="Holster")
    sleeve(hs, "RightUpperLeg", .35, .5, .07, thick=.03, folds=0.0)
    S = O().size("RightUpperLeg")
    O().box(hs, (S.x / 2 + .1, .1 - S.y * 0, 0), (.07, .3, .25), O().shade(.9, .04))
    Sl = O().size("LowerTorso")
    pc = o.add("LowerTorso", "Holster", name="Pouches")
    for x in (-.35, .35):
        O().box(pc, (x, Sl.y / 2 - .25, Sl.z / 2 + .12), (.2, .18, .1), O().shade(.9, .04))
    o.both("Hand", "Glove", lambda pc, part: sleeve(pc, part, .3, 1.0, .03, thick=.02, folds=.0))
    _hair2(o, "messy")
    face_kind(o, smile=False, brows_down=True)
    return o.items


def item_v24_young_man():      # a young genin off duty: a zipped jacket with its collar up, knee shorts, wraps, messy hair
    o = O().Out()
    _jacket(o, "Jacket", length=.15, pad=.06, sleeves=1.8, seed=241)
    _high_collar(o, "Jacket", h=.3, flare=.04, open_front=True)
    S = O().size("UpperTorso")
    zp = o.add("UpperTorso", "Trim", name="Zip")
    band(zp, [Vector((0, S.y / 2, -(S.z / 2 + .1))), Vector((0, -S.y / 2, -(S.z / 2 + .1)))], [Vector((0, 0, -1))] * 2, .05, thick=.012)
    _trousers(o, "Pants", to=.3, pad=.08, seed=242)
    o.both("LowerLeg", "Wrap", lambda pc, part: sleeve(pc, part, .3, .98, .035, thick=.02, folds=.012, seed=243))
    _hair2(o, "messy")
    face_kind(o, smile=True)
    o.items += item_v02_sandals()
    return o.items



# ------------------------------------------------------------------ the clans in layered clothing (26/12)
# François : « tout faire, que ça s'adapte mieux au corps, avec la texture ». These types now wear
# Roblox layered clothing (tools/blender/layered_wear.py: a jacket and trousers that follow the body,
# their texture, their crest on the back; Shared/FolkLooks `wear`): their Blender pieces are only the
# head (hair, face) and what the clan wears over it.
def _head(hair, glasses=False, fangs=False, scarf=False, pale=False, **face):
    def item():
        o = O().Out()
        (_hair2 if hair in ("bald", "bob", "lowtail", "topknot", "messy") else _hair)(o, hair)
        face_kind(o, pale=pale, **face)
        if glasses:
            gl = o.add("Head", "Glass", mat="SmoothPlastic", name="Glasses")
            for sx in (-1, 1):
                ellipsoid(gl, Vector((sx * .22, .1, -.63)), (.13, .11, .03), O().shade(.3, .02), seg=12, rings=6)
            O().box(gl, (0, .12, -.64), (.1, .02, .01), O().shade(.3, .02))
        if fangs:
            mk = o.add("Head", "Paint", mat="SmoothPlastic", name="Fangs")
            for sx in (-1, 1):
                band(mk, [Vector((sx * .26, -.02, -.605)), Vector((sx * .3, -.2, -.605)), Vector((sx * .34, -.02, -.605))], [Vector((0, 0, -1))] * 3, .06, thick=.008)
        if scarf:
            hs = o.add("Head", "Scarf", name="HeadScarf")
            rows = []
            for k in range(6):
                u = k / 5
                a = .68 * (1 - .7 * u ** 2)
                rows.append([Vector((a * math.copysign(abs(math.cos(t)) ** .75, math.cos(t)), .32 + .34 * u, a * math.copysign(abs(math.sin(t)) ** .75, math.sin(t)))) for t in [i / 28 * math.tau for i in range(28)]])
            loft(hs, rows, O().shade(.92, .04), cap0=False, cap1=True)
        return o.items
    return item


item_v07h = _head("long", pale=True, smile=False, wrinkles=1)
item_v08h = _head("short", scarf=True, smile=True, closed=True)
item_v09h = _head("short", glasses=True, smile=False)
item_v10h = _head("wild", fangs=True, smile=True)
item_v11h = _head("pony", smile=False, closed=True)
item_v14h = _head("short", smile=False)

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
    "V18OldMan": item_v18_old_man, "V19YoungWoman": item_v19_young_woman, "V20Teacher": item_v20_teacher, "V21Student": item_v21_student,
    "V22Anbu": item_v22_anbu, "V23Jonin": item_v23_jonin, "V24YoungMan": item_v24_young_man,
    "V07Head": item_v07h, "V08Head": item_v08h, "V09Head": item_v09h, "V10Head": item_v10h, "V11Head": item_v11h, "V14Head": item_v14h,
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
        ("V02Headband", {"Band": (40, 48, 76), "Piping": (236, 228, 210), "Plate": (200, 204, 210)}),
        ("V02Hair", {"Hair": (34, 30, 34)}),
        ("V02Face", {"Ink": (36, 28, 28), "Line": (140, 96, 70)}),
        ("V02Sandals", {"Sandal": (44, 54, 86)}),
    ]),
    "PnjV03": ("Merchant", [
        ("V03Happi", {"Cloth": (150, 92, 52), "Band": (70, 44, 30), "Piping": (236, 228, 210), "Belt": (60, 40, 30)}),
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
        "Trim": (70, 86, 52), "Sandal": (44, 54, 86), "Band": (46, 60, 110), "Piping": (236, 228, 210), "Plate": (200, 204, 210), "Ink": (36, 28, 28)}), ("V03Hair", {"Hair": (40, 34, 34)})]),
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
        "Crest": (196, 46, 40), "CrestMark": (240, 236, 228), "Band": (40, 40, 48), "Piping": (236, 228, 210), "Plate": (200, 204, 210), "Hair": (24, 22, 30), "Ink": (30, 26, 30),
        "Sandal": (30, 30, 36)})]),
    "PnjV16": ("Uchiha Woman", [("V16UchihaWoman", {"Cloth": (40, 38, 56), "Collar": (236, 230, 216), "Apron": (230, 224, 214), "Obi": (150, 40, 40),
        "Crest": (196, 46, 40), "CrestMark": (240, 236, 228), "Hair": (24, 22, 30), "Ink": (30, 26, 30), "Tabi": (240, 238, 232), "Sole": (60, 50, 44),
        "Strap": (150, 40, 40)})]),
    "PnjV17": ("Uchiha Kid", [("V17UchihaKid", {"Shirt": (34, 40, 64), "Shorts": (220, 216, 206), "Crest": (196, 46, 40), "CrestMark": (240, 236, 228),
        "Hair": (24, 22, 30), "Ink": (30, 26, 30), "Sole": (60, 50, 44), "Strap": (40, 40, 44)})]),
    "PnjV18": ("Old Man", [("V18OldMan", {"Cloth": (120, 120, 126), "Collar": (236, 230, 216), "Haori": (96, 70, 50), "Obi": (60, 50, 44),
        "Hair": (230, 228, 224), "Beard": (236, 234, 230), "Ink": (40, 30, 28), "Line": (150, 100, 76), "Tabi": (240, 238, 232), "Sole": (150, 112, 74), "Strap": (60, 50, 44)})]),
    "PnjV19": ("Young Woman", [("V19YoungWoman", {"Top": (170, 60, 80), "TopCollar": (120, 40, 60), "Skirt": (60, 60, 76), "Shorts": (40, 40, 48),
        "Warmer": (230, 226, 216), "Wrap": (230, 226, 216), "Belt": (40, 40, 48), "Hair": (90, 50, 110), "Ink": (40, 30, 40), "Sandal": (44, 54, 86)})]),
    "PnjV20": ("Academy Teacher", [("V20Teacher", {"Suit": (40, 48, 76), "Tape": (232, 228, 218), "Vest": (104, 128, 78), "Pocket": (96, 118, 72),
        "Trim": (70, 86, 52), "Sandal": (44, 54, 86), "Band": (40, 48, 76), "Piping": (236, 228, 210), "Plate": (200, 204, 210), "Scroll": (236, 226, 196), "Glass": (40, 36, 34),
        "Hair": (50, 36, 30), "Ink": (36, 28, 28)})]),
    "PnjV21": ("Academy Pupil", [("V21Student", {"Shirt": (230, 150, 60), "Shorts": (60, 70, 100), "Band": (60, 90, 170), "Piping": (236, 228, 210), "Strap": (110, 76, 50),
        "Bag": (130, 90, 56), "Goggles": (150, 210, 230), "Hair": (60, 40, 30), "Ink": (36, 28, 28), "Sole": (150, 112, 74), "Thong": (60, 50, 44)})]),
    "PnjV22": ("ANBU", [("V22Anbu", {"Suit": (34, 34, 40), "Armor": (196, 198, 204), "Guard": (180, 182, 188), "Wrap": (220, 216, 206),
        "Strap": (60, 56, 50), "Blade": (50, 50, 56), "Mask": (240, 238, 234), "Ink": (20, 20, 24), "Paint": (190, 40, 40), "Hair": (120, 120, 130),
        "Sandal": (30, 30, 36)})]),
    "PnjV23": ("Jonin", [("V23Jonin", {"Suit": (40, 48, 76), "Tape": (232, 228, 218), "Vest": (98, 124, 76), "Pocket": (90, 112, 70), "Trim": (66, 82, 50),
        "Sandal": (44, 54, 86), "Band": (40, 48, 76), "Piping": (236, 228, 210), "Plate": (200, 204, 210), "Holster": (40, 48, 76), "Glove": (36, 36, 42), "Hair": (90, 60, 40),
        "Ink": (36, 28, 28)})]),
    "PnjV24": ("Young Man", [("V24YoungMan", {"Jacket": (230, 120, 40), "JacketCollar": (40, 40, 50), "Trim": (40, 40, 50), "Pants": (50, 56, 80),
        "Wrap": (230, 226, 216), "Hair": (40, 30, 26), "Ink": (36, 28, 28), "Sandal": (44, 54, 86)})]),
    "PnjV07H": ("Hyuga", [("V07Head", {"Hair": (40, 34, 44), "Ink": (60, 56, 70), "Line": (150, 110, 100), "Eye": (224, 218, 240)})]),
    "PnjV08H": ("Akimichi", [("V08Head", {"Hair": (120, 70, 44), "Ink": (36, 28, 28), "Scarf": (236, 196, 90)})]),
    "PnjV09H": ("Aburame", [("V09Head", {"Hair": (40, 36, 30), "Ink": (36, 28, 28), "Glass": (30, 30, 36)})]),
    "PnjV10H": ("Inuzuka", [("V10Head", {"Hair": (70, 46, 34), "Ink": (36, 28, 28), "Paint": (190, 40, 40)})]),
    "PnjV11H": ("Nara", [("V11Head", {"Hair": (34, 30, 34), "Ink": (36, 28, 28)})]),
    "PnjV14H": ("Uchiha", [("V14Head", {"Hair": (24, 22, 30), "Ink": (30, 26, 30)})]),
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
                if _slot in _pal and not (_k in ("PnjV07",) and _slot == "Robe") and not (_k in ("PnjV22", "PnjV20", "PnjV23") and _slot != "Hair") and not (_k in ("PnjV14", "PnjV15", "PnjV16", "PnjV17") and _slot in ("Shirt", "Hair", "Vest", "Suit", "Jacket", "Cloth")):
                    _c[_slot] = _pal[_slot]
            _new.append((_m, _c))
        SETS["%s%s" % (_k, "abc"[_vi])] = (_nm, _new)
