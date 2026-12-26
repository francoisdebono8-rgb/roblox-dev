"""(27/11 late, François: « tout ce que tu as produit... c'est pas au niveau », « on reprend
tout sur de nouvelles bonnes bases avec cette bonne méthode ») The village's people, redone
one at a time after his reference sheets (REFERENCES/2026-11-27-modeles-originaux/pnj), on
the body they are drawn on: Roblox's blocky R15 body (outfit_models.REF), the classic head.

The method, for every piece:
  - read the sheet's front for the silhouette, its side for the depth, its back for the knots
    and the straps, its exploded view for what is a separate piece;
  - give the cloth a real build: an inner and an outer face (it has a thickness), a rolled or
    hemmed edge, seams and folds in the shading, the layers stacked in the right order (shirt,
    then apron, then its straps and its tie);
  - render front, side and back on the mannequin beside the sheet (render_board), and take it
    up again until it matches; then see it in the game on the real body.

Same frame and format as outfit_models (Roblox frame of each body part, its centre, the face
looks -Z); outfit_models merges MODELS, wardrobe_models.SETS carries the sets.
"""
import math

from mathutils import Vector, noise

from nd_mesh import loft, tube


def O():
    import outfit_models  # lazy: outfit_models imports this module at its end
    return outfit_models


def grey(g):
    return (g, g, g)


# ------------------------------------------------------------------ building blocks
def band(pc, pts, normals, width, thick=.025, col=None, round_=.35):
    """A flat strip of cloth along pts (a strap, a collar band, a stitched line), lying on the
    surface whose outward normal at each point is normals[i]: `width` across, `thick` through,
    its long edges rounded (`round_` of the thickness), both faces built."""
    rows = []
    n = len(pts)
    for i in range(n):
        p = Vector(pts[i])
        t = (Vector(pts[min(i + 1, n - 1)]) - Vector(pts[max(i - 1, 0)])).normalized()
        nm = Vector(normals[i]).normalized()
        side = t.cross(nm).normalized()
        w, h = width / 2, thick / 2
        r = h * round_
        sec = [(-w, -h), (-w - r, 0), (-w, h), (w, h), (w + r, 0), (w, -h)]
        rows.append([p + side * a + nm * (b + h) for a, b in sec])
    loft(pc, rows, col or O().shade(.93, .04), cap0=True, cap1=True)


def panel(pc, grid, thick, col_out, col_in=None, rim=None, inward_dir=None):
    """A cloth panel from a grid of points (rows of columns) with a thickness: the outer face,
    the inner face pushed `thick` along each point's inward direction (grid[i][j] - its row's
    centre, flattened), and the rim joining them all round (`rim`: the rim's colour)."""
    rows = len(grid)
    cols = len(grid[0])

    def inward(p, ri):
        if inward_dir is not None:      # a flat panel: straight in
            return Vector(inward_dir).normalized()
        c = sum(grid[ri], Vector()) / cols
        d = Vector((c.x - p.x, 0, c.z - p.z))
        return d.normalized() if d.length > 1e-4 else Vector((0, 0, 1))
    inner = [[p + inward(p, ri) * thick for p in grid[ri]] for ri in range(rows)]
    loft(pc, grid, col_out, cap0=False, cap1=False, closed=False)
    loft(pc, [list(reversed(r)) for r in inner], col_in or col_out, cap0=False, cap1=False, closed=False)
    rc = rim or col_out
    loft(pc, [[grid[0][j], inner[0][j]] for j in range(cols)], rc, cap0=False, cap1=False, closed=False)
    loft(pc, [[inner[-1][j], grid[-1][j]] for j in range(cols)], rc, cap0=False, cap1=False, closed=False)
    loft(pc, [[inner[i][0], grid[i][0]] for i in range(rows)], rc, cap0=False, cap1=False, closed=False)
    loft(pc, [[grid[i][-1], inner[i][-1]] for i in range(rows)], rc, cap0=False, cap1=False, closed=False)


def box_ring(part, pad, y, n=36, flat=None):
    """A ring round a body part's box (a rounded box, the cloth `pad` off its faces) at height
    y, as (point, outward normal) pairs, starting at the front centre and going round by his
    left (+X). flat: a superellipse exponent (.125 = boxy)."""
    S = O().size(part)
    a, b = S.x / 2 + pad, S.z / 2 + pad
    # (seen in the game) Roblox's R15 arms are rounded: a boxy ring stood off them like a crate
    e = flat or (.45 if part in O().ROUND else .18)
    out = []
    for i in range(n):
        t = -math.pi / 2 + i / n * math.tau
        c, s = math.cos(t), math.sin(t)
        x = a * math.copysign(abs(c) ** e, c)
        z = b * math.copysign(abs(s) ** e, s)
        nx = math.copysign(abs(c) ** (2 - e), c) / a
        nz = math.copysign(abs(s) ** (2 - e), s) / b
        out.append((Vector((x, y, z)), Vector((nx, 0, nz)).normalized()))
    return out


def sleeve(pc, part, y0, y1, pad, flare=0.0, thick=.035, col=None, seed=0.0, folds=.012, n=24, yoke=None, k=None):
    """A tube of cloth round a limb or the torso with a thickness and a hemmed edge at its
    open end (y1, a fraction from the part's top): the outer face, the hem turned in, the
    inner face back up. Its folds are long and soft (not lumps)."""
    S = O().size(part)
    if "UpperArm" in part and y0 <= 0.0:
        pad = max(pad, .05)      # (25/12) the shoulder's corners showed through a tight sleeve
        y0 = 0.0                 # (26/12, « les épaules bien plus haut que le torse ») flush with the torso's top
    rows = []
    # (a budget: nine people in a street) rings by the length of the tube, 3 to 7
    k = k or max(3, min(7, int(abs(y1 - y0) * O().size(part).y / .25) + 2))
    for i in range(k):
        u = i / (k - 1)
        y = S.y / 2 - (y0 + (y1 - y0) * u) * S.y
        ring = []
        for p, nm in box_ring(part, pad + flare * u, y, n=n):
            f = folds * (.5 + .5 * noise.noise(Vector((p.x * 2.2 + seed, y * 1.2, p.z * 2.2))))
            ring.append(p + nm * f)
        rows.append(ring)
    hem_y = rows[-1][0].y
    roll = [p + Vector((0, -.012, 0)) + (p - Vector((0, p.y, 0))).normalized() * .006 for p in rows[-1]]
    inner_low = [Vector((p.x, hem_y + .01, p.z)) - (Vector((p.x, 0, p.z))).normalized() * thick for p in rows[-1]]
    inner_top = [Vector((p.x, rows[0][0].y, p.z)) - (Vector((p.x, 0, p.z))).normalized() * thick for p in rows[0]]
    c = col or O().shade(.92, .05, seed, ao_y=(hem_y, .1))

    def cc(p, ri):
        g = c(p, ri)
        if ri >= k:             # the hem and the inside: darker
            return tuple(x * .78 for x in g)
        return g
    if yoke:
        # (seen in the game: the shoulders' top was open, the skin showed) a top over the
        # shoulders closing round the neck: rings from the torso's edge in to the neck opening
        na, nb = yoke
        top_y = rows[0][0].y
        cap = []
        for k in range(1, 5):
            u = k / 4
            ring = []
            for p in rows[0]:
                d = Vector((p.x, 0, p.z))
                ang = math.atan2(p.z, p.x)
                q = Vector((math.cos(ang) * na, 0, math.sin(ang) * nb))
                r = d.lerp(q, u)
                ring.append(Vector((r.x, top_y + .03 * math.sin(u * math.pi * .5) + .02 * u, r.z)))
            cap.append(ring)
        loft(pc, list(reversed(cap)) + rows + [roll, inner_low], cc, cap0=False, cap1=False)
        return
    if "UpperArm" in part and y0 <= 0.0:
        # (25/12, François : « au niveau épaule quasi tous un problème ») an upper sleeve open at
        # the top showed the arm's top and the inside of the cloth at the shoulder: a dome over it,
        # the way the avatar's sleeves are closed (outfit_models._shell cap_top, CAP_H)
        top = rows[0]
        yt = top[0].y
        dome = []
        for j in range(4, 0, -1):
            a = math.pi / 2 * j / 4
            r = max(math.cos(a), .08)
            dome.append([Vector((p.x * r, yt + .05 * math.sin(a), p.z * r)) for p in top])
        loft(pc, dome + rows + [roll, inner_low], cc, cap0=True, cap1=False)
        return
    loft(pc, rows + [roll, inner_low, inner_top], cc, cap0=False, cap1=False)


def stitches(pc, pts, normals, every=.07, size=.02, col=None):
    """A stitched line: short dashes along pts, a hair off the surface."""
    total = 0.0
    out = []
    for i in range(len(pts) - 1):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        seg = (b - a).length
        k = 0.0
        while k < seg:
            if int((total + k) / every) % 2 == 0:
                u = k / seg
                out.append((a.lerp(b, u), Vector(normals[i]).lerp(Vector(normals[i + 1]), u), (b - a).normalized()))
            k += every / 2
        total += seg
    for p, nm, t in out:
        band(pc, [p - t * size, p + t * size], [nm, nm], size * .6, thick=.006, col=col or (lambda q, r: grey(.7)))


# ------------------------------------------------------------------ N04 the ramen cook
# The sheet (N04): a stocky cheerful cook. A navy work jacket crossed at the front (a darker
# collar band), short sleeves ending in a thick turned-up cuff above the elbow, its hem on the
# hips; loose charcoal trousers gathered under the knee, the shins bare; a cream bib apron:
# the bib up to the chest, two straps over the shoulders straight down the back to the waist,
# the waistband round him and a big bow on his back whose tails hang to the knee, the skirt to
# the knee with a stitched patch pocket; a white cloth knotted on his head, its two ends out
# at the back; short black hair at the temples and the nape; wooden sandals with a dark thong.
NAVY_PAD = .05


def item_cook_jacket():
    o = O().Out()
    up = o.add("UpperTorso", "Cloth", name="Jacket")
    sleeve(up, "UpperTorso", -.02, 1.0, NAVY_PAD, folds=.01, seed=1, yoke=(.42, .34))
    lo = o.add("LowerTorso", "Cloth", name="JacketHem")
    sleeve(lo, "LowerTorso", -.4, 1.25, NAVY_PAD + .02, flare=.03, seed=2)
    # the crossed front: his left side over his right, a darker band along its edge, from the
    # back of the neck over the shoulder down to the waist on his left
    S = O().size("UpperTorso")
    zf = -(S.z / 2 + NAVY_PAD) - .004
    pts, nms = [], []
    # round the back of the neck
    for k in range(7):
        a = math.pi * k / 6
        pts.append(Vector((-.42 * math.cos(a), S.y / 2 + .025, .32 * math.sin(a) * -1 + .02)))
        nms.append(Vector((0, 1, 0)))
    pts.reverse()
    nms.reverse()
    # down the front: from his right of the neck across to his left of the waist (the lap)
    for k in range(1, 11):
        u = k / 10
        pts.append(Vector((-.42 + .95 * u ** 1.15, S.y / 2 - u * S.y * .98, zf)))
        nms.append(Vector((0, 0, -1)))
    col = o.add("UpperTorso", "Band", name="Collar")
    band(col, pts, nms, .2, thick=.04)
    # the under flap's edge, his right side, seen in the V above the lap
    pts2 = [Vector((.42 - .5 * u, S.y / 2 - u * S.y * .45, zf + .005)) for u in [k / 5 for k in range(6)]]
    band(col, pts2, [Vector((0, 0, -1))] * 6, .16, thick=.03)
    # short wide sleeves, the turned-up cuff above the elbow
    o.both("UpperArm", "Cloth", lambda pc, part: sleeve(pc, part, -.06, .6, .0, flare=.015, seed=3))
    o.both("UpperArm", "Band", lambda pc, part: sleeve(pc, part, .44, .66, .035, flare=.0, thick=.05, seed=4, folds=.004,
                                                         col=O().shade(.9, .03)))
    return o.items


def item_cook_trousers():
    o = O().Out()
    lo = o.add("LowerTorso", "Cloth", name="Seat")
    sleeve(lo, "LowerTorso", .3, 1.05, .07, seed=5)
    o.both("UpperLeg", "Cloth", lambda pc, part: sleeve(pc, part, -.04, 1.03, .12, flare=.05, seed=6, folds=.02))
    # loose to under the knee, then gathered in a band (the shins bare)
    o.both("LowerLeg", "Cloth", lambda pc, part: sleeve(pc, part, -.03, .66, .18, flare=-.02, seed=7, folds=.02))
    o.both("LowerLeg", "Cloth", lambda pc, part: sleeve(pc, part, .62, .76, .1, seed=8, folds=.004, col=O().shade(.8, .03)))
    return o.items


APRON_OFF = .11   # the apron's distance off the body's faces (over the jacket)


def item_cook_apron():
    o = O().Out()
    S = O().size("UpperTorso")
    cream = O().shade(.95, .03)
    zf = -(S.z / 2 + APRON_OFF)
    # the bib: a panel over the chest, a little narrower than him, slightly curved
    bib = o.add("UpperTorso", "Apron", name="Bib")
    grid = []
    for i in range(6):
        u = i / 5
        y = S.y / 2 - .42 - u * (S.y - .44)
        w = .6 + .1 * u
        grid.append([Vector((-w + 2 * w * j / 10, y, zf - .03 * (1 - ((j - 5) / 5) ** 2))) for j in range(11)])
    panel(bib, grid, .03, cream, O().shade(.8, .02), rim=O().shade(.88, .02), inward_dir=(0, 0, 1))
    # the straps: from the bib's top corners up over the shoulders and straight down his back
    straps = o.add("UpperTorso", "Tie", name="Straps")
    zb = S.z / 2 + APRON_OFF - .02
    for sx in (-1, 1):
        x = sx * .55
        pts = [Vector((x, S.y / 2 - .44, zf + .01)), Vector((x, S.y / 2 - .2, zf + .02)), Vector((x, S.y / 2 - .02, zf + .03)), Vector((x * 1.02, S.y / 2 + .1, -.2)),
               Vector((x * 1.02, S.y / 2 + .12, 0)), Vector((x * 1.02, S.y / 2 + .1, .2)), Vector((x, S.y / 2 - .02, zb)),
               Vector((x, -S.y / 2 + .15, zb))]
        nms = [Vector((0, 0, -1)), Vector((0, 0, -1)), Vector((0, .5, -1)), Vector((0, 1, -.5)), Vector((0, 1, 0)), Vector((0, 1, .5)), Vector((0, .3, 1)), Vector((0, 0, 1))]
        band(straps, pts, nms, .15, thick=.03)
    # the waistband round him, on the torso's bottom (a blocky torso holds the waist there)
    wb = o.add("UpperTorso", "Tie", name="Waistband")
    # (seen in the game: on Roblox's torso, narrower at the waist than its box, a band at the
    # apron's distance stood off him like a hoop) it hugs the jacket
    ring = box_ring("UpperTorso", NAVY_PAD + .04, -S.y / 2 + .08, n=40)
    pts = [p for p, nm in ring] + [ring[0][0]]
    nms = [nm for p, nm in ring] + [ring[0][1]]
    band(wb, pts, nms, .16, thick=.035)
    # the skirt: from the waist to the knee, wrapping round to his sides, standing a little off
    # the legs (it hangs from the hips: the legs swing under it)
    Sl = O().size("LowerTorso")
    sk = o.add("LowerTorso", "Apron", name="Skirt")
    grid = []
    length = 2.25
    for i in range(9):
        u = i / 8
        y = Sl.y / 2 + .1 - u * length
        row = []
        for j in range(15):
            v = j / 14
            t = -math.pi / 2 + (v - .5) * 2.0        # an arc round his front
            # (seen walking in the game: the knee came through) it flares out in front as it falls
            a, b = Sl.x / 2 + APRON_OFF + .1 * u, Sl.z / 2 + APRON_OFF + .42 * u ** 1.3
            x = a * math.copysign(abs(math.cos(t)) ** .22, math.cos(t))
            z = b * math.copysign(abs(math.sin(t)) ** .22, math.sin(t))
            z -= .008 * noise.noise(Vector((x * 3, y * 2, 0))) * u
            row.append(Vector((x, y, z)))
        grid.append(row)
    panel(sk, grid, .03, O().shade(.95, .03, ao_y=(Sl.y / 2 + .1, .2)), O().shade(.8, .02), rim=O().shade(.86, .02))
    # the patch pocket, stitched, on the front a little below the waist
    pk = o.add("LowerTorso", "Apron", name="Pocket")
    def skirt_z(y):     # the skirt's front at height y (it flares out as it falls)
        u = (Sl.y / 2 + .1 - y) / length
        return -(Sl.z / 2 + APRON_OFF + .42 * u ** 1.3)
    zp = skirt_z(-.8) - .03
    pgrid = [[Vector((-.52 + 1.04 * j / 8, -.42 - .72 * i / 4, skirt_z(-.42 - .72 * i / 4) - .05)) for j in range(9)] for i in range(5)]
    panel(pk, pgrid, .02, O().shade(.93, .03, ao_y=(-1.14, .2)), rim=O().shade(.72, .02), inward_dir=(0, 0, 1))
    # its hemmed top edge, a fold of the cloth
    hem = o.add("LowerTorso", "Apron", name="PocketHem")
    band(hem, [Vector((-.52 + 1.04 * j / 8, -.45, skirt_z(-.45) - .075)) for j in range(9)], [Vector((0, 0, -1))] * 9, .07, thick=.018,
         col=lambda q, r: grey(.84))
    # the bow on his back: a knot, two loops out to the sides, two tails down to the knee
    bow = o.add("LowerTorso", "Tie", name="Bow")
    zb = Sl.z / 2 + APRON_OFF + .06
    O().box(bow, (0, .14, zb), (.1, .09, .05), O().shade(.85, .03))
    for sx in (-1, 1):
        loop = []
        for k in range(13):
            a = k / 12 * math.tau
            loop.append(Vector((sx * (.12 + .42 * (1 - math.cos(a)) * .5), .14 + .2 * math.sin(a), zb + .02)))
        band(bow, loop, [Vector((0, 0, 1))] * len(loop), .15, thick=.035)
        tail = [Vector((sx * (.06 + .16 * u), .08 - 1.45 * u, zb + .01 + .06 * u * u)) for u in [k / 8 for k in range(9)]]
        band(bow, tail, [Vector((0, 0, 1))] * len(tail), .2, thick=.03)
    return o.items


def item_cook_head_cloth():
    """The white cloth (tenugui) on his head: over the crown and the forehead down to above the
    brows, a rolled edge round the head, knotted on the back with two ends sticking out to his
    right and one hanging."""
    o = O().Out()
    cap = o.add("Head", "Cloth", name="Cloth")
    rows = []
    # it hugs the head's sides from its lower edge to the top of the head, then closes over the
    # crown in a soft dome (the classic head: a rounded box .6 out, its top at y .6)
    for k in range(10):
        u = k / 9
        ring = []
        for i in range(32):
            t = i / 32 * math.tau
            c, s = math.cos(t), math.sin(t)
            # the lower edge: across the forehead above the brows (y .42), lower round the back (y .02)
            front = max(0.0, -s) ** .7
            y_edge = .42 * front + .24 * (1 - front)
            if u <= .6:
                y = y_edge + (.5 - y_edge) * (u / .6)
                a = .65
            else:
                w = (u - .6) / .4
                y = .5 + .15 * math.sin(w * math.pi / 2)
                a = .65 * math.cos(w * math.pi / 2 * .97) ** .45
            a += .015 * noise.noise(Vector((c * 3, y * 5, s * 3)))
            x = a * math.copysign(abs(c) ** .75, c)    # (the classic head is round seen from above)
            z = a * math.copysign(abs(s) ** .75, s)
            ring.append(Vector((x, y, z)))
        rows.append(ring)
    loft(cap, rows, O().shade(.95, .04), cap0=False, cap1=True)
    # the rolled edge
    roll = o.add("Head", "Cloth", name="Roll")
    pts, nms = [], []
    for i in range(41):
        t = i / 40 * math.tau
        c, s = math.cos(t), math.sin(t)
        front = max(0.0, -s) ** .7
        y = .42 * front + .24 * (1 - front) + .03
        a = .67
        pts.append(Vector((a * math.copysign(abs(c) ** .75, c), y, a * math.copysign(abs(s) ** .75, s))))
        nms.append(Vector((c, 0, s)))
    band(roll, pts, nms, .1, thick=.05)
    # the knot on the back, a little to his right, and the ends
    knot = o.add("Head", "Cloth", name="Knot")
    kc = Vector((-.08, .2, .72))
    from nd_mesh import ellipsoid
    ellipsoid(knot, kc, (.17, .14, .11), O().shade(.88, .04), seg=14, rings=8)
    # two ends flaring out to his right and up, one falling (the sheet's back and side views)
    for d, ln, w in (((-1, .55, .45), .55, .3), ((-1, -.05, .5), .5, .28), ((-.2, -1, .35), .38, .24)):
        dv = Vector(d).normalized()
        pts = [kc + dv * ln * u + Vector((0, -.08 * u * u, .04 * u)) for u in [k / 6 for k in range(7)]]
        nm = dv.cross(Vector((0, 0, 1))).cross(dv).normalized()
        if nm.length < .1:
            nm = Vector((0, 0, 1))
        band(knot, pts, [nm] * len(pts), w, thick=.03)
    return o.items


def item_cook_hair():
    """Short black hair seen under the cloth: a close mass over the sides and the back of the
    head (open on the face, its top under the cloth), thick at the temples in front of the ears,
    its lower edge in short soft tufts at the nape; nothing on the forehead."""
    from wardrobe_models import lock, skull
    o = O().Out()
    h = o.add("Head", "Hair")
    skull(h, front=2.3, r=(.635, .645), top=.6, y0=-.02, z_off=.0, hairline=.45)
    for sx in (-1, 1):       # the sideburns, in front of the ears
        for y, z in ((.3, -.36), (.26, -.22)):
            lock(h, (sx * .6, y, z), (sx * .15, -1, .05), .3, .22, thick=.08, free=True, dark=.6, blunt=.3)
    for k in range(9):       # the nape: short tufts round the back
        az = -110 + 220 * k / 8
        a = math.radians(az)
        root = Vector((math.sin(a) * .62, .08, math.cos(a) * .62))
        lock(h, root, (math.sin(a) * .25, -1, math.cos(a) * .25), .16, .26, thick=.08, free=True, dark=.6, blunt=.3)
    return o.items


def item_cook_face():
    """His face, drawn on the classic head as thin raised strokes (the sheet's ink): thick
    arched brows, the eyes closed in a smile (two arcs), crow's feet, a wide smile with its
    dimples, the cheek lines, a dusting of stubble round the chin."""
    o = O().Out()
    ink = o.add("Head", "Ink", mat="SmoothPlastic", name="Ink")
    line = o.add("Head", "Line", mat="SmoothPlastic", name="Line")
    z = -.6
    N = Vector((0, 0, -1))

    def arc(pc, cx, cy, w, h, width, k0=0.0, k1=1.0, n=9, thick=.012):
        pts = []
        for i in range(n):
            u = k0 + (k1 - k0) * i / (n - 1)
            a = math.pi * u
            pts.append(Vector((cx - w / 2 * math.cos(a), cy + h * math.sin(a), z)))
        band(pc, pts, [N] * n, width, thick=thick, col=lambda q, r: grey(1))
    for sx in (-1, 1):
        # the brows: thick, arched, their outer end lower
        pts = [Vector((sx * (.09 + .3 * u), .27 + .055 * math.sin(u * math.pi) - .04 * u, z)) for u in [k / 8 for k in range(9)]]
        band(ink, pts, [N] * 9, .085 - .0, thick=.016, col=lambda q, r: grey(1))
        # the eyes, closed and smiling: an arc up
        arc(ink, sx * .24, .1, .26, .07, .045)
        # crow's feet
        for dy in (-.03, .03):
            band(line, [Vector((sx * .41, .1 + dy * .5, z)), Vector((sx * .48, .1 + dy * 1.6, z))], [N, N], .02, thick=.008, col=lambda q, r: grey(1))
        # the cheek lines
        arc(line, sx * .36, -.2, .14, -.05, .022, n=6, thick=.008)
    # the smile and its dimples
    arc(ink, 0, -.18, .5, -.12, .04)
    for sx in (-1, 1):
        band(ink, [Vector((sx * .25, -.17, z)), Vector((sx * .29, -.14, z))], [N, N], .03, thick=.012, col=lambda q, r: grey(1))
    # stubble: small dots round the chin and the jaw
    import random
    rng = random.Random(4)
    st = o.add("Head", "Stubble", mat="SmoothPlastic", name="Stubble")
    for _ in range(44):
        x = rng.uniform(-.4, .4)
        y = -.34 - rng.uniform(0, .17) * (1 - abs(x) / .55)
        O().box(st, (x, y, z - .003), (.008, .008, .005), lambda q, r: grey(1))
    return o.items


def item_cook_sandals():
    """Wooden sandals (zori/geta-like): a thick sole a little longer than the foot, a dark thong
    from between the toes to both sides of the instep."""
    o = O().Out()
    for side in ("Right", "Left"):
        part = side + "Foot"
        S = O().size(part)
        sole = o.add(part, "Wood", name="Sole")
        y = -S.y / 2
        rows = []
        for dy, grow in ((-.11, -.02), (-.09, 0.0), (.02, 0.0), (.04, -.02)):
            ring = []
            for p, nm in box_ring(part, .07 + grow, y + dy, n=32, flat=.3):
                ring.append(Vector((p.x, p.y, p.z * 1.06 - .05)))
            rows.append(ring)
        loft(sole, rows, O().shade(.85, .06), cap0=True, cap1=True)
        th = o.add(part, "Strap", name="Thong")
        toe = Vector((0, y + .08, -S.z / 2 - .02))
        for sx in (-1, 1):
            pts = [toe, Vector((sx * .2, y + .2, -S.z / 4)), Vector((sx * .46, y + .1, .05))]
            band(th, pts, [Vector((0, 1, -.4)), Vector((sx * .5, 1, 0)), Vector((sx, .3, 0))], .09, thick=.05)
    return o.items


# ------------------------------------------------------------------ R00 the avatar's base outfit
# François's sheet R00 « base R15, réf. avatar principal » (27/11): a dark teal sleeveless wrap vest
# with a thick crossed collar over a cream short-sleeved under-tunic, the vest's skirt to the top
# of the thighs (split at the sides, front and back panels); a wide rust-orange sash knotted on
# his left front, its two ends hanging; dark baggy trousers bloused at mid-shin; thick black
# wraps at the wrists; dark ninja sandals (open toes, a band round the ankle); a teal cloth
# headband knotted at the back with two long tails; big spiky dark hair with a fringe.
def item_r00_under():
    o = O().Out()
    up = o.add("UpperTorso", "Under", name="Under")
    sleeve(up, "UpperTorso", -.02, .9, .03, folds=.006, seed=11, yoke=(.4, .32))
    # (seen in the game: Client/OutfitDress opens an arm piece 15 % on the blocky body's square arm,
    # and the sleeves stood off it like shoulder pads) arm pieces lie on the arm, no pad
    o.both("UpperArm", "Under", lambda pc, part: sleeve(pc, part, -.06, .46, .0, flare=.01, seed=12))
    return o.items


def item_r00_vest():
    o = O().Out()
    S = O().size("UpperTorso")
    v = o.add("UpperTorso", "Cloth", name="Vest")
    sleeve(v, "UpperTorso", .04, 1.0, .08, folds=.012, seed=13, yoke=(.44, .36))
    lo = o.add("LowerTorso", "Cloth", name="VestHips")
    sleeve(lo, "LowerTorso", -.3, 1.0, .1, seed=14)
    # the skirt: a panel in front and one behind each thigh (split at the sides), to the top
    # third of the thigh, hanging with the legs
    O().thigh_tails(o, "Cloth", .62, y_top=-.12, pad=.17, flare=.06, folds=.015)
    # the thick crossed collar: round the back of the neck, down the front from his right to the
    # sash on his left (his left over his right), a raised band
    zf = -(S.z / 2 + .08) - .006
    pts, nms = [], []
    for k in range(7):
        a = math.pi * k / 6
        pts.append(Vector((-.44 * math.cos(a), S.y / 2 + .035, -.34 * math.sin(a) + .02)))
        nms.append(Vector((0, 1, 0)))
    pts.reverse()
    nms.reverse()
    for k in range(1, 11):
        u = k / 10
        pts.append(Vector((-.44 + .9 * u ** 1.1, S.y / 2 - u * S.y * .86, zf)))
        nms.append(Vector((0, 0, -1)))
    col = o.add("UpperTorso", "Collar", name="Collar")
    band(col, pts, nms, .26, thick=.07)
    # the under side's edge, his right, in the V
    band(col, [Vector((.44 - .48 * u, S.y / 2 - u * S.y * .5, zf + .01)) for u in [k / 5 for k in range(6)]], [Vector((0, 0, -1))] * 6, .2, thick=.05)
    return o.items


def item_r00_sash():
    o = O().Out()
    S = O().size("UpperTorso")
    Sl = O().size("LowerTorso")
    up = o.add("UpperTorso", "Sash", name="SashUp")
    sleeve(up, "UpperTorso", .8, 1.03, .13, seed=15, folds=.006)
    lo = o.add("LowerTorso", "Sash", name="SashLow")
    sleeve(lo, "LowerTorso", -.3, .55, .15, seed=16, folds=.006)
    # the knot on his left front and its ends
    knot = o.add("LowerTorso", "Sash", name="Knot")
    kc = Vector((.5, .2, -(Sl.z / 2 + .2)))
    from nd_mesh import ellipsoid
    ellipsoid(knot, kc, (.16, .13, .09), O().shade(.86, .04), seg=14, rings=8)
    for sx, ln, w in ((.5, 1.1, .24), (1.2, .9, .22)):
        pts = [kc + Vector((sx * .14 * u, -ln * u, -.03 - .04 * u * u)) for u in [k / 7 for k in range(8)]]
        band(knot, pts, [Vector((0, 0, -1))] * 8, w, thick=.035)
    # a loop above the knot
    loop = [kc + Vector((-.18 * math.sin(a * .5), .14 * math.sin(a), -.04)) for a in [k / 10 * math.pi for k in range(11)]]
    band(knot, loop, [Vector((0, 0, -1))] * 11, .16, thick=.03)
    return o.items


def item_r00_trousers():
    o = O().Out()
    lo = o.add("LowerTorso", "Pants", name="Seat")
    sleeve(lo, "LowerTorso", .3, 1.05, .08, seed=17)
    o.both("UpperLeg", "Pants", lambda pc, part: sleeve(pc, part, -.04, 1.03, .08, flare=.05, seed=18, folds=.02))
    # baggy to mid-shin, bloused over a band
    o.both("LowerLeg", "Pants", lambda pc, part: sleeve(pc, part, -.03, .6, .14, flare=.01, seed=19, folds=.025))
    o.both("LowerLeg", "Band", lambda pc, part: sleeve(pc, part, .56, .74, .09, seed=20, folds=.004))
    return o.items


def item_r00_wraps():
    o = O().Out()
    # three thick turns round each wrist, each a band with a slight bulge
    for y0 in (.5, .63, .76):
        o.both("LowerArm", "Wrap", lambda pc, part, y0=y0: sleeve(pc, part, y0, y0 + .12, .015, seed=21 + y0, folds=.003, n=16, k=2))
    return o.items


def item_r00_sandals():
    o = O().Out()
    for side in ("Right", "Left"):
        part = side + "Foot"
        S = O().size(part)
        y = -S.y / 2
        sole = o.add(part, "Sole", name="Sole")
        rows = []
        for dy, grow in ((-.08, -.02), (-.06, 0.0), (.02, 0.0), (.04, -.02)):
            rows.append([Vector((p.x, p.y, p.z * 1.04 - .03)) for p, nm in box_ring(part, .05 + grow, y + dy, n=32, flat=.3)])
        loft(sole, rows, O().shade(.85, .05), cap0=True, cap1=True)
        st = o.add(part, "Strap", name="Strap")
        # a band over the instep and one round the heel and up the ankle
        sleeve(st, part, .1, .55, .03, seed=22, folds=.002)
    o.both("LowerLeg", "Strap", lambda pc, part: sleeve(pc, part, .82, 1.0, .04, seed=23, folds=.002))
    return o.items


def item_r00_headband():
    o = O().Out()
    band_ = o.add("Head", "Band", name="Band")
    pts, nms = [], []
    for i in range(41):
        t = i / 40 * math.tau
        c, s_ = math.cos(t), math.sin(t)
        y = .34 + .06 * max(0.0, s_)   # a little higher at the back
        a = .64
        pts.append(Vector((a * math.copysign(abs(c) ** .75, c), y, a * math.copysign(abs(s_) ** .75, s_))))
        nms.append(Vector((c, 0, s_)))
    band(band_, pts, nms, .17, thick=.05)
    knot = o.add("Head", "Band", name="Knot")
    kc = Vector((-.05, .4, .68))
    from nd_mesh import ellipsoid
    ellipsoid(knot, kc, (.11, .09, .07), O().shade(.85, .04), seg=12, rings=8)
    # two long tails flowing back and down to the shoulders, a twist in each
    for sx, ln in ((-1, 1.2), (.4, 1.0)):
        pts = [kc + Vector((sx * .25 * u, -.9 * u * u - .1 * u, .55 * u)) for u in [k / 8 for k in range(9)]]
        nm = [Vector((math.sin(u * 2.5), 0, -math.cos(u * 2.5))) for u in [k / 8 for k in range(9)]]
        band(knot, pts, nm, .16, thick=.03)
    return o.items


def item_hair_r00():
    """Big spiky dark hair, thrown up and back, a heavy fringe of points over the band."""
    from wardrobe_models import lock, skull, scalp, HEAD_C
    import random
    o = O().Out()
    h = o.add("Head", "Hair")
    skull(h, r=(.67, .69), top=.78)
    rng = random.Random(7)
    # (the board: too few, the cap showed) many broad locks, layered, out and up and back
    for az in range(-170, 181, 20):
        for el, ln, w in ((15, .62, .5), (42, .74, .55), (68, .7, .5)):
            a_ = az + (10 if el == 42 else 0)
            root = scalp(a_, el)
            n = (root - HEAD_C).normalized()
            lock(h, root, n + Vector((0, .35, .2)), ln * rng.uniform(.85, 1.15), w, thick=.14, bend=(0, -.1, .1))
    for az in (0, 120, 240):
        lock(h, scalp(az, 85), (math.sin(math.radians(az)) * .3, 1, .3), .6, .5, thick=.14)
    for x in (-.36, -.18, 0, .18, .36):   # the fringe over the band, its points down to the brows
        lock(h, (x, .66, -.6), (x * .5, -1, -.35), .36, .3, thick=.09, bend=(0, 0, -.1), free=True)
    for sx in (-1, 1):
        lock(h, scalp(sx * 100, 0), (sx * .6, -.8, .1), .38, .3, thick=.1)
    return o.items


MODELS = {"CookJacket": item_cook_jacket, "CookTrousers": item_cook_trousers, "CookApron": item_cook_apron,
          "CookHeadCloth": item_cook_head_cloth, "CookHair": item_cook_hair, "CookFace": item_cook_face,
          "CookSandals": item_cook_sandals,
          "R00Under": item_r00_under, "R00Vest": item_r00_vest, "R00Sash": item_r00_sash, "R00Trousers": item_r00_trousers,
          "R00Wraps": item_r00_wraps, "R00Sandals": item_r00_sandals, "R00Headband": item_r00_headband, "HairR00": item_hair_r00}

SETS = {
    # (the avatar's base outfit, sheet R00: a set to see it whole; the DEV wires it as the starting look)
    "PnjR00": ("Base Outfit", [
        ("R00Under", {"Under": (232, 226, 210)}),
        ("R00Vest", {"Cloth": (40, 58, 62), "Collar": (34, 50, 54)}),
        ("R00Sash", {"Sash": (188, 92, 46)}),
        ("R00Trousers", {"Pants": (52, 50, 52), "Band": (40, 38, 40)}),
        ("R00Wraps", {"Wrap": (40, 40, 44)}),
        ("R00Sandals", {"Sole": (34, 34, 38), "Strap": (40, 40, 44)}),
        ("R00Headband", {"Band": (44, 70, 74)}),
        ("HairR00", {"Hair": (34, 30, 32)}),
    ]),
    "PnjN04": ("Ramen Cook", [
        ("CookJacket", {"Cloth": (40, 46, 78), "Band": (30, 34, 58)}),
        ("CookTrousers", {"Cloth": (44, 42, 44)}),
        ("CookApron", {"Apron": (236, 228, 206), "Tie": (230, 222, 200)}),
        ("CookHeadCloth", {"Cloth": (244, 242, 236)}),
        ("CookHair", {"Hair": (30, 28, 30)}),
        ("CookFace", {"Ink": (40, 30, 28), "Line": (150, 96, 66), "Stubble": (96, 72, 58)}),
        ("CookSandals", {"Wood": (118, 82, 54), "Strap": (38, 32, 30)}),
    ]),
}


# ------------------------------------------------------------------ the board
def render_board(dst, set_id, size=(1500, 760)):
    """A set worn on the blocky R15 mannequin, seen like the sheet: front, his right side, back
    (left to right), in the set's colours, the classic head rounded, skin as the sheet's."""
    import os
    import wardrobe_models
    from mathutils import Matrix
    from nd_mesh import Piece, to_blender, render_set, clear
    os.makedirs(dst, exist_ok=True)
    M = O()
    clear()
    objs = []
    SKIN = (0.91, 0.73, 0.55)
    pieces, tints = [], []
    for m, cmap in wardrobe_models.SETS[set_id][1]:
        for entry in M.built(m):
            pieces.append(entry)
            tints.append(cmap)
    for k, turn in enumerate((180, 270, 0)):   # (the camera looks at the model's back at 0)
        R = Matrix.Rotation(math.radians(turn), 3, "Z")
        off = Vector(((k - 1) * 4.2, 0, 0))

        def place(v, part):
            c = M.REST[part]
            return R @ Vector((v.x + c[0], v.y - c[2], v.z + c[1])) + off
        for part, c in M.REST.items():
            S = M.REF.get(part, (1.2, 1.2, 1.2))
            pc = Piece(part, "SmoothPlastic")
            if part == "Head":
                rings = [[Vector((math.cos(t) * r, y, math.sin(t) * r))
                          for t in [i / 24 * math.tau for i in range(24)]] for y, r in ((-.6, .5), (-.52, .6), (.52, .6), (.6, .5))]
                loft(pc, rings, lambda p, kk: SKIN)
            else:
                M.box(pc, (0, 0, 0), (S[0] / 2 * .98, S[1] / 2 * .98, S[2] / 2 * .98), lambda p, kk: SKIN)
            b = M.to_blender_frame(pc)
            b.v = [place(v, part) for v in b.v]
            objs.append(to_blender(b))
        for (part, slot, pc), cols in zip(pieces, tints):
            q = Piece(pc.name, pc.mat, pc.flat)
            q.v = [place(v, part) for v in pc.v]
            q.f = list(pc.f)
            tint = [x / 255 for x in cols.get(slot, (150, 150, 150))]
            q.c = [tuple(g * t for g, t in zip(cc, tint)) for cc in pc.c]
            objs.append(to_blender(q))
    out = os.path.join(dst, "%s_board.png" % set_id)
    render_set(objs, out, size=size, view=(0, 1.0, .08), fill=.7, world=(.86, .86, .88))
    print("BOARD", set_id, sum(len(p.tris()) for _, _, p in pieces), flush=True)
    return out


def render_head(dst, set_id, size=(1500, 560)):
    """The head close: front, three-quarter, side, back."""
    import os
    import wardrobe_models
    from mathutils import Matrix
    from nd_mesh import Piece, to_blender, render_set, clear
    M = O()
    clear()
    objs = []
    SKIN = (0.91, 0.73, 0.55)
    pieces, tints = [], []
    for m, cmap in wardrobe_models.SETS[set_id][1]:
        for entry in M.built(m):
            if entry[0] == "Head":
                pieces.append(entry)
                tints.append(cmap)
    for k, turn in enumerate((180, 215, 270, 0)):
        R = Matrix.Rotation(math.radians(turn), 3, "Z")
        off = Vector(((k - 1.5) * 1.8, 0, 0))
        head = Piece("Head", "SmoothPlastic")
        rings = [[Vector((math.cos(t) * r, y, math.sin(t) * r))
                  for t in [i / 24 * math.tau for i in range(24)]] for y, r in ((-.6, .5), (-.52, .6), (.52, .6), (.6, .5))]
        loft(head, rings, lambda p, kk: SKIN)
        b = M.to_blender_frame(head)
        b.v = [R @ v + off for v in b.v]
        objs.append(to_blender(b))
        for (part, slot, pc), cols in zip(pieces, tints):
            q = Piece(pc.name, pc.mat, pc.flat)
            q.v = [R @ v + off for v in pc.v]
            q.f = list(pc.f)
            tint = [x / 255 for x in cols.get(slot, (150, 150, 150))]
            q.c = [tuple(g * t for g, t in zip(cc, tint)) for cc in pc.c]
            objs.append(to_blender(q))
    out = os.path.join(dst, "%s_head.png" % set_id)
    render_set(objs, out, size=size, view=(0, 1.0, .05), fill=.5, world=(.86, .86, .88))
    return out


# (25/12) the new villagers (folk_models2.py), merged here so outfit_models sees them as folk
import folk_models2 as _F2  # noqa: E402
MODELS.update(_F2.MODELS)
SETS.update(_F2.SETS)
