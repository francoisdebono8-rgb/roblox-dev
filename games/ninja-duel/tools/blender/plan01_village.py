"""The village of François's plan put together: what stands where, checked against the plan's own
rules (nothing inside the duels' circles, the avenue free from x -76 to 76, nothing in the
cross street's 96 studs), pictures at a walker's height, and the data the game reads.

  python3 plan01_village.py check
  python3 plan01_village.py render OUT_DIR [views...]
  python3 plan01_village.py write ../../src
"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
import plan01_data as D
import plan01 as P

A = []           # (model, x, y, z, yaw, scale, tag)


def put(model, x, z, yaw=0, y=0, scale=1.0, tag=""):
    A.append((model, float(x), float(y), float(z), float(yaw) % 360, scale, tag))


def layout():
    if A:
        return A
    r = random.Random(12)
    for n, (x, z, w, d, c) in D.LOTS.items():
        put(n, x, z, tag="lot")
    for n in ("Hospital", "Council", "School", "DojoWest", "DojoEast", "Arena", "Gate", "Crest1", "Crest2", "Crest3", "Crest4", "Crest5", "Crest6", "Crest7",
              "Kerbs", "MarkStreet", "MarkPlaza", "MarkMarket", "MarkAcademy"):
        _, at = P.PLACES.PLACE[n]
        put(n, at[0], at[1], tag="place")
    for x, z in D.POLES:
        put("Pole", x, z, tag="pole")
    # the wall: beside the gate, then up both sides to the crest
    n = 12
    for s in (-1, 1):
        L = (569 - 103.5) / n
        for k in range(n):
            put("Rampart", s * (103.5 + L * (k + .5)), 416, scale=(L / 40, 1, 1), tag="wall")
        m = 22
        L = (416 + 462) / m
        for k in range(m):
            put("Rampart", s * 569, 416 - L * (k + .5), yaw=90, scale=(L / 40, 1, 1), tag="wall")
    # the flagstones: the way the eye takes, from the gate to the council's stairs
    for k in range(9):
        z = 400 - 40 * k
        put("Paving", 0, z)
    for k in range(4):
        put("Paving", 0, 40 - 40 * k)
    # ---- the avenue's sides (the street itself stays free)
    for z in (388, 356, 324, 292, 262, 232, 202, 178):
        for s in (-1, 1):
            if s > 0 and 244 < z < 284:
                continue
            put("TwinLamp", s * 80.5, z, 90)
    for z in (372, 340, 308, 216):
        for s in (-1, 1):
            put("Bench1", s * 80.5, z, 90)
            put("Planter1", s * 86, z + 9, 90)
    for x, z, t in ((-98, 338, "TreeCherry"), (-98, 386, "TreeCherry"), (93, 296, "TreeCherry"), (94, 236, "TreeCherry"), (118, 392, "TreeRound"), (152, 398, "TreeCherry"), (-91, 236, "TreeCherry")):
        put(t, x, z, r.uniform(0, 360), scale=r.uniform(.72, .9))
    for z in (396, 332, 248, 188):
        put("Nobori1", -77.6, z, 90)
        put("Nobori2", 77.6, z if z != 248 else 288, -90)
    # ---- the square: stone lanterns at its corners, benches at its edge
    for x, z in ((-92, 34), (92, 34), (-92, 166), (92, 166)):
        put("StoneLantern1", x, z)
    for x in (-58, 58):
        put("Bench1", x, 29)
        put("Planter1", x + (12 if x > 0 else -12), 28.5)
    # ---- the council's way
    for z in (12, -20, -52, -84, -112):
        for s in (-1, 1):
            put("Lamp", s * 37.6, z, 180 if s > 0 else 0)
    for z in (-4, -36, -68, -98):
        put("Hedge1", -38.4, z, 90)
        put("Hedge1", 37.8, z, 90)
    # ---- the cross street: lamps on its two sides, never on it
    for x in list(range(-536, -110, 44)) + list(range(128, 550, 44)):
        if not (-332 < x < -288):
            if not (292 < x < 352) and not (178 < x < 470):
                put("Lamp", x, 150.8, 90)
        if not (-528 < x < -490) and not (-146 < x < -104) and not (236 < x < 396) and not (484 < x < 524):
            if not any(abs(x - rx) < 18 for rx in (-448, -192)):
                put("Lamp", x, 49.2, -90)
    # ---- the market: stalls on both sides, facing the street
    k = 0
    for x in (-410, -390, -370, -350, -330, -310, -290, -270, -250, -230):
        put("Stall%d" % (k % 3 + 1), x, 42.5, 0, tag="stall")
        k += 1
    for x in (-272, -252, -232, -352, -372, -392, -436, -458, -480):
        put("Stall%d" % (k % 3 + 1), x, 154.4, 180, tag="stall")
        k += 1
    for x, z in ((-421, 45), (-219, 44), (-342, 153), (-404, 154), (-496, 154), (-221, 153)):
        put("Barrel1", x, z)
        put("Barrel1", x + 2.6, z + .6)
    for x, z in ((-502, 160), (-416, 158), (-172, 42)):
        put("Crates1", x, z, r.uniform(0, 360))
    # ---- the hospital's court
    for x, z in ((-372, -8), (-264, -8), (-320, -8)):
        put("Bench1", x, z)
    for x in (-420, -404, -236, -220):
        put("Hedge1", x, -72)
    for x, z in ((-430, -40), (-430, -10), (-210, -40), (-210, -10)):
        put("Planter1", x, z, 90)
    for x, z in ((-300, -62), (-340, -62), (-416, 30), (-224, 30)):
        put("StoneLantern1", x, z)
    # ---- the academy's way
    for z in (38, 2, -34, -70, -104):
        for x, yaw in ((237.4, 0), (394.6, 180)):
            put("Lamp", x, z, yaw)
    for z in (20, -16, -52, -88):
        put("Hedge1", 236.6, z, 90)
        put("Hedge1", 395.6, z, 90)
    # ---- the gardens
    for z in (184, 222, 262, 312, 346, 380):
        put("Lamp", -289.6, z, 0)
    for x, z, t, s in ((-272, 322, "TreeCherry", .8), (-262, 350, "TreePine", .8), (-334, 262, "TreeCherry", .7), (-184, 306, "TreeCherry", .7), (-184, 252, "TreePine", .7)):
        put(t, x, z, r.uniform(0, 360), scale=s)
    for z in (306, 336, 366):
        put("Fence1", -291.6, z, 90)
        put("Fence1", -328.4, z, 90)
    for x in (-500, -456, -412, -368, -250, -206):
        put("Lamp", x, 299.4, 90)
    put("Memorial", -310, 403, 180)
    put("StoneLantern1", -322, 396)
    put("StoneLantern1", -298, 396)
    # ---- the north, west and east roads
    for x in range(-500, 510, 46):
        if not (-146 < x < -104):
            put("Lamp", x, -333.2, -90)
        if abs(x) > 112:
            put("Lamp", x + 20, -370.8, 90)
    for z in (-300, -250, -200, -150, -100, -50, 0):
        put("Lamp", -493.4, z, 180)
        put("Lamp", -145.6, z, 0)
        if z < 0:
            put("Lamp", 485.4, z, 0)
    put("Torii1", -166, -392, 0, tag="shrine")
    # ---- the plan's 21 trees, then the green that fills the yards
    kinds = ("TreeRound", "TreeTall", "TreePine", "TreeRound")
    for k, (x, z) in enumerate(D.TREES):
        put(kinds[k % 4] if (x, z) not in ((242, 16), (388, 16)) else "TreeCherry", x, z, r.uniform(0, 360), scale=r.uniform(.85, 1.05), tag="tree")
    for x, z, t, s in ((-104, -300, "TreeTall", .8), (100, -300, "TreeTall", .8), (112, -96, "TreeRound", .7), (-512, 60 - 100, "TreeRound", .7), (200, -80, "TreePine", .8), (456, -76, "TreeRound", .75),
                       (-116, -40, "TreePine", .7), (160, 290, "TreePine", .7), (474, 60 - 34, "TreePine", .7), (478, 290, "TreeRound", .7), (-550, 262, "TreeTall", .85), (-440, 262 - 4, "TreeRound", .6),
                       (-510, -440, "TreeTall", .9), (-324, -400, "TreePine", .8), (150, -440, "TreeTall", .85), (408, -430, "TreePine", .8), (540, -420, "TreeTall", .9), (540, -340, "TreeRound", .75), (-548, -330, "TreeRound", .8), (-548, -20, "TreePine", .8)):
        put(t, x, z, r.uniform(0, 360), scale=s)
    for (m, x, y, z, yaw, s, tag) in list(A):
        if m == "TreeCherry":
            put("Petals", x + 2, z + 2, r.uniform(0, 360), scale=(s if not isinstance(s, tuple) else 1) * 1.25)
    for z in (372, 340, 308, 217, 190):
        for s in (-1, 1):
            put("Garland", s * 80.5, z if z > 200 else 190, 90, scale=(1 if z > 230 else (.94 if z == 217 else .75), 1, 1), tag="garland")
    for x, z in ((-112, 152), (120, 47), (-124, -30), (124, -60), (-196, 156), (262, 154), (-524, 158), (524, 42), (-100, 402), (104, 404), (-342, 300), (-276, 230), (232, 60), (400, 60), (-404, -52), (-236, -58),
                 (-140, -320), (150, -380), (320, -384), (-420, -384), (492, 80), (-500, 290)):
        put("Pebbles", x, z, r.uniform(0, 360))
    # ---- the woods beyond the wall
    for s in (-1, 1):
        for k in range(26):
            for row in range(2):
                put("TreeFar", s * (596 + 34 * row + r.uniform(-9, 9)), 420 - 36 * k + r.uniform(-9, 9), r.uniform(0, 360), scale=r.uniform(.9, 1.5), tag="far")
        for k in range(12):
            put("TreeFar", s * (230 + 32 * k + r.uniform(-8, 8)), 446 + r.uniform(-6, 12), r.uniform(0, 360), scale=r.uniform(.9, 1.4), tag="far")
    for k in range(34):
        put("TreeFar", -560 + 34 * k + r.uniform(-9, 9), -534 + r.uniform(-8, 8), r.uniform(0, 360), scale=r.uniform(1.1, 1.9), tag="far")
    return A


FLAT = {"Kerbs", "Paving", "MarkStreet", "MarkPlaza", "MarkMarket", "MarkAcademy", "Petals", "Garland", "Pebbles"}
REACH = {"Lamp": 1.2, "TwinLamp": 1.4, "Bench1": 4.6, "Stall1": 7, "Stall2": 7, "Stall3": 7, "Planter1": 4.6, "Hedge1": 6, "Fence1": 5, "Barrel1": 1.3, "Crates1": 4, "StoneLantern1": 2, "Pole": 3,
         "Nobori1": 1, "Nobori2": 1, "TreeRound": 2.4, "TreeTall": 2.2, "TreeCherry": 1.8, "TreePine": 1.6, "Memorial": 7}


def check():
    """The plan's rules. Returns the list of what breaks them."""
    bad = []
    for (m, x, y, z, yaw, s, tag) in layout():
        if m in FLAT or tag in ("lot", "place", "wall", "far", "tree"):   # (the plan's own trees are where it puts them)
            continue
        k = (max(s) if isinstance(s, tuple) else s)
        reach = REACH.get(m, 3) * k
        for name, (dx, dy, dz, dia, _, _) in D.DUELS.items():
            if dy == y and math.hypot(x - dx, z - dz) < dia / 2 + min(reach, 2.4):
                bad.append("%s at %.0f, %.0f stands in the %s circle" % (m, x, z, name))
        if abs(x) < 76 + min(reach, .9) and 176 < z < 420 and m not in ("Paving",):
            bad.append("%s at %.0f, %.0f in the avenue" % (m, x, z))
        if 52 < z < 148:
            bad.append("%s at %.0f, %.0f in the cross street" % (m, x, z))
        for n, (lx, lz, w, d, _) in D.LOTS.items():
            if abs(x - lx) < w / 2 + min(reach, 1.0) and abs(z - lz) < d / 2 + min(reach, 1.0):
                bad.append("%s at %.0f, %.0f inside %s" % (m, x, z, n))
        for (rx, rz, w, d) in D.RAMPS:
            if abs(x - rx) < w / 2 + 1 and abs(z - rz) < d / 2 + 1:
                bad.append("%s at %.0f, %.0f on a ramp" % (m, x, z))
    return bad


# ---------------------------------------------------------------- pictures
VIEWS = {   # eye, target (final studs, a walker's eyes at 6)
    "gate": ((0, 9, 452), (0, 34, 250)), "avenue": ((-20, 7, 392), (4, 26, 60)), "west_side": ((40, 7, 330), (-140, 16, 250)), "east_side": ((-40, 7, 250), (130, 18, 300)),
    "plaza": ((-70, 8, 168), (40, 26, -120)), "market": ((-150, 7, 128), (-420, 12, 84)), "hospital": ((-120, 10, 130), (-360, 34, -80)), "roof": ((-470, 72, -90), (-250, 62, -260)),
    "academy": ((316, 8, 40), (316, 18, -260)), "arena": ((322, 22, 398), (322, 6, 200)), "gardens": ((-310, 7, 170), (-318, 14, 400)), "council": ((0, 7, 60), (0, 40, -200)),
    "north": ((-240, 7, -350), (180, 24, -400)), "crest": ((-6, 9, -300), (0, 30, -430)), "terrace": ((-88, 34, -398), (30, 34, -414)), "arrival": ((0, 9, 640), (0, 40, 380)), "roofs": ((-120, 60, 330), (60, 20, 0)), "air": ((420, 420, 640), (0, 0, 20)), "east_road": ((504, 7, 30), (506, 14, -300)),
}


def assemble():
    P.clear()
    protos, groups = {}, {}
    for (m, x, y, z, yaw, s, tag) in layout():
        if m not in protos:
            b = P.build(m)
            protos[m] = [P.to_blender(pc) for pc in b.out()]
            for o in protos[m]:
                bpy.context.scene.collection.objects.unlink(o)
        sc = s if isinstance(s, tuple) else (s, s, s)
        for o in protos[m]:
            q = bpy.data.objects.new(o.name, o.data)
            q.matrix_world = Matrix.Translation((x, -z, y)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Diagonal((sc[0], sc[2], sc[1], 1))
            bpy.context.scene.collection.objects.link(q)
    import nd_mesh
    g = nd_mesh.Piece("ground", "Concrete", flat=True)

    def quad(x0, z0, x1, z1, y, c):
        g.face(*[g.add(Vector(v), c) for v in ((x0, y, z1), (x1, y, z1), (x1, y, z0), (x0, y, z0))])
    quad(-3000, -3000, 3000, 3000, -.3, (.36, .44, .27))
    quad(D.GROUND[0] - 40, D.GROUND[1] - 40, D.GROUND[2] + 40, D.GROUND[3] + 46, 0, (.44, .52, .31))
    for k, (n, (x0, z0, x1, z1)) in enumerate(D.STREETS.items()):
        quad(x0, z0, x1, z1, .03 + .004 * k, (.80, .69, .52))
    P.to_blender(g)


def render(out, views):
    assemble()
    S = P.scene(1280, 720, int(os.environ.get("SPP", "20")))
    os.makedirs(out, exist_ok=True)
    for v in views or VIEWS:
        eye, tgt = VIEWS[v]
        P.look(eye, tgt, 22)
        S.render.filepath = os.path.join(out, v + ".jpg")
        bpy.ops.render.render(write_still=True)
        print("rendered", v, flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    layout()
    if a[0] == "check":
        bad = check()
        from collections import Counter
        c = Counter(m for m, *_ in A)
        tris = {n: sum(len(p.tris()) for p in P.build(n).out()) for n in c}
        print(len(A), "placed;", sum(tris.values()), "tris of models;", sum(tris[n] * k for n, k in c.items()), "tris on screen at most")
        print("\n".join(bad) if bad else "PASS the plan's rules")
        sys.exit(1 if bad else 0)
    if a[0] == "render":
        render(a[1], a[2:])
    if a[0] == "write":
        import plan01_write
        plan01_write.write(a[1])
