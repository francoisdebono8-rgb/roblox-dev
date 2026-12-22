"""The village of François's plan put together: what stands where, checked against the plan's own
rules (nothing inside the duels' circles, the avenue free from x -76 to 76, nothing in the
cross street's 96 studs), pictures at a walker's height, and the data the game reads.

  python3 plan01_village.py check
  python3 plan01_village.py render OUT_DIR [views...]
  python3 plan01_village.py write ../../src | fbx OUT_DIR | raw OUT_DIR | ids READ.json ../../src     (plan01_write.py)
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
    import sys as _s
    if __name__ == "__main__" and "plan01_village" not in _s.modules:      # (one list, whoever imports it)
        _s.modules["plan01_village"] = _s.modules["__main__"]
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
    for x, z, t in ((-98, 338, "TreeCherry"), (-98, 386, "TreeCherry"), (93, 296, "TreeCherry"), (94, 236, "TreeCherry"), (-91, 236, "TreeCherry")):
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
            if not any(abs(x - rx) < 18 for rx in D.RUNS):
                put("Lamp", x, 49.2, -90)
    # ---- the market: stalls on both sides, facing the street
    k = 0
    for x in (-410, -390, -370, -350, -330, -310, -290, -270, -250, -230):
        put("Stall%d" % (k % 3 + 1), x, 42.5, 0, tag="stall")
        k += 1
    for x in (-272, -252, -232, -352, -372, -392, -436, -458, -480):
        put("Stall%d" % (k % 3 + 1), x, 154.4, 180, tag="stall")
        k += 1
    for x, z in ((-342, 153), (-404, 154), (-496, 154), (-221, 153)):
        put("Barrel1", x, z)
        put("Barrel1", x + 2.6, z + .6)
    for x, z in ((-502, 160), (-416, 158), (-172, 42)):
        put("Crates1", x, z, r.uniform(0, 360))
    # ---- the hospital's court
    for x, z in ((-372, -8), (-264, -8), (-320, -8)):
        put("Bench1", x, z)
    for x in (-404, -390, -250, -236):
        put("Hedge1", x, -73)
    for x, z in ((-400, -40), (-400, -22), (-240, -40), (-240, -22)):
        put("Planter1", x, z, 90)
    for x, z in ((-300, -62), (-340, -62), (-398, 34), (-242, 34)):
        put("StoneLantern1", x, z)
    # ---- the academy's way
    for z in (38, 2, -34, -70, -104):
        for x, yaw in ((237.4, 0), (394.6, 180)):
            put("Lamp", x, z, yaw)
    for z in (20, -16, -52, -88):
        put("Hedge1", 236.6, z, 90)
        put("Hedge1", 395.6, z, 90)
    # ---- its yard (the board): a low wall with an opening, the wall of targets, the bell at the corner, three posts
    put("YardWall", 266, -99)
    put("YardWall", 366, -99)
    put("TargetWall", 243.5, -62, 90)
    put("BellTower", 383, -86)
    for x in (352, 361, 370):
        put("TrainPost", x, -88)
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
        low = z < -40 and -350 < x < -290                       # the three before the hospital's door: low, its sign stays in sight
        put("TreePine" if low else kinds[k % 4] if (x, z) not in ((242, 16), (388, 16)) else "TreeCherry", x, z, r.uniform(0, 360), scale=r.uniform(.85, 1.05) * (.48 if low else 1), tag="tree")
    for x, z, t, s in ((-104, -300, "TreeTall", .8), (100, -300, "TreeTall", .8), (112, -96, "TreeRound", .7), (-545, -30, "TreeRound", .7), (200, -80, "TreePine", .8), (456, -76, "TreeRound", .75),
                       (-116, -40, "TreePine", .7), (160, 290, "TreePine", .7), (474, 60 - 34, "TreePine", .7), (478, 290, "TreeRound", .7), (-550, 262, "TreeTall", .85), (-440, 262 - 4, "TreeRound", .6),
                       (-553, -482, "TreeTall", .8), (-324, -400, "TreePine", .8), (150, -440, "TreeTall", .85), (408, -430, "TreePine", .8), (540, -420, "TreeTall", .9), (540, -340, "TreeRound", .75), (-548, -330, "TreeRound", .8), (-548, -20, "TreePine", .8)):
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
    ninja(r)
    P.FOREST.forest(put)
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


def ninja(r):
    """The village run through (plan01_ninja): giants, masts, ropes, wall perches, footprints, water, green."""
    import numpy as np
    from scipy import ndimage
    G = ((128, 384, "Giant1", 200), (-189, 242, "Giant1", 70), (-479, -404, "Giant2", 140), (143, -430, "Giant2", 20), (-538, 206, "Giant2", 250), (139, 23, "Giant1", 10), (536, -434, "Giant1", 160), (543, -30, "Giant2", 40))
    for x, z, m, yaw in G:
        put(m, x, z, yaw, tag="giant")
    for m, x, z in (("Mast46", -90, 186), ("Mast46", 90, 186), ("Mast56", -85, -128), ("Mast46", 96, -122), ("Mast56", -152, -330), ("Mast34", -545, -170), ("Mast34", -545, -30), ("Mast34", 541, -180), ("Mast46", 478, -318), ("Mast34", 172, 300), ("Mast34", -323, -390)):
        put(m, x, z, 0, tag="mast")
    for k, x, z in D.POSTS:                                  # the two rows up to the hospital's roof
        put("Post%d" % (k + 1), x, z, 0 if x < -320 else 180, tag="post")
    from plan01_ninja import ROPES
    for n in ROPES:
        _, at = P.PLACES.PLACE[n]
        put(n, at[0], at[1], tag="rope")
    # perches on the outer walls: the hospital's (the plan's « prises »), the academy's back
    for x, z, yaw in ((-159.6, -200, 90), (-159.6, -286, 90), (-480.4, -230, -90), (-480.4, -130, -90), (-250, -320.4, 180), (-390, -320.4, 180)):
        put("Pegs", x, z, yaw, tag="wall")
    for x, z, yaw in ((-159.5, -160, 90), (-159.5, -244, 90), (-480.5, -180, -90), (-280, -79.5, 0), (-360, -79.5, 0), (-320, -320.5, 180), (40, -394.8, 0), (-40, -394.8, 0)):
        put("Prints", x, z, yaw, scale=(1, 1 if z > -390 else .5, 1), tag="wall")
    for k, x in enumerate((-500, -420, -330, -230, 230, 330, 430, 520)):
        put("PrintsLow", x, 413.0, 180, tag="wall")
    for k, z in enumerate((300, 120, -60, -240, -400)):
        put("PrintsLow", -566.0, z, 90, tag="wall")
        put("PrintsLow", 566.0, z, -90, tag="wall")
    put("Canal", 0, -313, tag="place")
    put("Pond", -528, -430, tag="place")
    for x, z in ((-104, -298), (-66, -330), (-24, -297), (30, -330), (70, -297), (106, -328)):
        put("TreeCherry", x, z, r.uniform(0, 360), scale=r.uniform(.72, .85))
    # ---- the green, where nothing else stands: a map of what is taken, then by size
    x0, z0, x1, z1 = -562, -504, 562, 410
    W, H = x1 - x0, z1 - z0
    occ = np.zeros((H, W), bool)

    def rect(cx, cz, w, d, m=0):
        occ[max(0, int(cz - d / 2 - m - z0)):max(0, int(cz + d / 2 + m - z0)), max(0, int(cx - w / 2 - m - x0)):max(0, int(cx + w / 2 + m - x0))] = True
    for a, b, c, d in D.STREETS.values():
        rect((a + c) / 2, (b + d) / 2, c - a, d - b, 1.5)
    for (x, z, w, d, _) in D.LOTS.values():
        rect(x, z, w, d, 1)
    for (x, z, w, d) in [D.HOSPITAL, D.COUNCIL, D.SCHOOL, *D.DOJOS, *D.RUN_LANES, *D.CREST]:
        rect(x, z, w, d, 2)
    rect(D.ARENA_FLOOR[0], D.ARENA_FLOOR[1], 280, 280, 2)
    rect(0, -313, 200, 24, 3)
    rect(0, 100, 1130, 96, 3)
    for x, z in D.GATE_TOWERS:
        rect(x, z, 30, 34, 1)
    zz, xx = np.mgrid[z0:z1, x0:x1]
    keep = {"TreeRound": 4, "TreeTall": 4, "TreeCherry": 4, "TreePine": 4, "Giant1": 19, "Giant2": 17, "Lamp": 2, "TwinLamp": 2, "Bench1": 6, "Planter1": 5, "Hedge1": 7, "Torii1": 15, "Memorial": 9, "Stall1": 9, "Stall2": 9, "Stall3": 9, "Pole": 5}
    for (m, x, y, z, yaw, s, tag) in A:
        q = keep.get(m, 5 if m.startswith(("Mast", "Post")) else 0)
        if q:
            occ[(xx - x) ** 2 + (zz - z) ** 2 < q * q] = True
    occ[(xx + 528) ** 2 + (zz + 430) ** 2 < 37 ** 2] = True
    occ[(xx + 166) ** 2 + (zz + 402) ** 2 < 24 ** 2] = True
    for reach, n, models in ((8.5, 20, ("Bamboo1", "Rocks1", "Bamboo1")), (6.5, 26, ("Bush1", "Rocks1", "Meadow1")), (6.0, 58, ("Meadow1", "Meadow2", "Bush1", "Meadow2")), (4.4, 96, ("Tufts",))):
        dt = ndimage.distance_transform_edt(~occ)
        for k in range(n):
            ok = np.argwhere(dt > reach)
            if not len(ok):
                break
            j = ok[r.randrange(len(ok))]
            x, z = int(j[1]) + x0, int(j[0]) + z0
            put(models[k % len(models)], x, z, r.uniform(0, 360), scale=r.uniform(.85, 1.15), tag="green")
            gap = reach * (1.7 if reach > 6 else 1.2)
            near = (xx - x) ** 2 + (zz - z) ** 2 < gap * gap
            occ |= near
            dt[near] = 0
            dt = np.minimum(dt, np.sqrt((xx - x) ** 2 + (zz - z) ** 2) - gap * .6)
    # beds along the avenue's lots and the council's way
    for x, z, yaw in ((-90, 340, 90), (90, 330, 90), (-94, 262, 90), (93, 262, 90), (-60, 26 + 4, 0), (60, 30, 0), (-41.4, -30, 90), (41.4, -30, 90), (-96, 214, 90), (100, 214, 90)):
        put("Bed1", x, z, yaw, tag="green")


FLAT = {"Kerbs", "Paving", "MarkStreet", "MarkPlaza", "MarkMarket", "MarkAcademy", "Petals", "Garland", "Pebbles"}
REACH = {"Lamp": 1.2, "TwinLamp": 1.4, "Bench1": 4.6, "Stall1": 7, "Stall2": 7, "Stall3": 7, "Planter1": 4.6, "Hedge1": 6, "Fence1": 5, "Barrel1": 1.3, "Crates1": 4, "StoneLantern1": 2, "Pole": 3, **{"Post%d" % (k + 1): 4.6 for k in range(7)},
         "Nobori1": 1, "Nobori2": 1, "Giant1": 12, "Giant2": 11, "Mast34": 3.5, "Mast46": 3.5, "Mast56": 3.5, "Tufts": 5, "Meadow1": 5, "Meadow2": 5, "Bush1": 4, "Rocks1": 5, "Bamboo1": 7, "Bed1": 1.8, "TreeRound": 2.4, "TreeTall": 2.2, "TreeCherry": 1.8, "TreePine": 1.6, "Memorial": 7}


def check():
    """The plan's rules. Returns the list of what breaks them."""
    bad = []
    for (m, x, y, z, yaw, s, tag) in layout():
        if m in FLAT or tag in ("lot", "place", "wall", "far", "tree", "rope", "forest"):   # (the plan's own trees are where it puts them)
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
        for (rx, rz, w, d) in D.RUN_LANES:                  # the run-up of the two runways
            if abs(x - rx) < w / 2 + min(reach, 2.4) and abs(z - rz) < d / 2 + 1:
                bad.append("%s at %.0f, %.0f in a runway's lane" % (m, x, z))
    return bad


# ---------------------------------------------------------------- pictures
VIEWS = {   # eye, target (final studs, a walker's eyes at 6)
    "gate": ((0, 9, 452), (0, 34, 250)), "avenue": ((-20, 7, 392), (4, 26, 60)), "west_side": ((40, 7, 330), (-140, 16, 250)), "east_side": ((-40, 7, 250), (130, 18, 300)),
    "plaza": ((-70, 8, 168), (40, 26, -120)), "market": ((-150, 7, 128), (-420, 12, 84)), "hospital": ((-120, 10, 130), (-360, 34, -80)), "runway": ((-452, 7, 26), (-446, 36, -90)), "care_door": ((-306, 8, 6), (-322, 20, -80)), "drums": ((-250, 78, -140), (-210, 72, -290)), "yard": ((334, 9, -30), (312, 14, -200)), "yard_side": ((300, 12, -40), (400, 16, -110)), "way_in": ((-30, 7, 520), (6, 34, 380)), "forest_start": ((4, 8, 768), (-4, 26, 640)), "forest_clearing": ((-14, 8, 702), (6, 16, 600)), "forest_high": ((-42, 52, 724), (6, 42, 590)), "forest_gate": ((8, 8, 552), (0, 34, 420)), "forest_trunk": ((-2, 8, 744), (-40, 30, 780)), "posts": ((-346, 9, 26), (-432, 30, -40)), "post_top": ((-428, 34, 2), (-440, 58, -80)), "roof": ((-470, 72, -90), (-250, 62, -260)),
    "academy": ((316, 8, 40), (316, 18, -260)), "arena": ((322, 22, 398), (322, 6, 200)), "gardens": ((-310, 7, 170), (-318, 14, 400)), "council": ((0, 7, 60), (0, 40, -200)),
    "north": ((-240, 7, -350), (180, 24, -400)), "crest": ((-6, 9, -300), (0, 30, -430)), "terrace": ((-88, 34, -398), (30, 34, -414)), "arrival": ((0, 9, 640), (0, 40, 380)), "canal": ((-86, 9, -296), (40, 8, -330)), "garden_giant": ((-246, 9, 292), (-186, 44, 236)), "high": ((-60, 62, 250), (-190, 38, 236)),
    "rope": ((-84, 52, 196), (90, 40, 170)), "pond": ((-500, 9, -384), (-536, 6, -440)), "outer_wall": ((-122, 10, -300), (-166, 30, -200)), "limb": ((-150, 36, 262), (-200, 30, 240)), "roofs": ((-120, 60, 330), (60, 20, 0)), "air": ((420, 420, 640), (0, 0, 20)), "east_road": ((504, 7, 30), (506, 14, -300)),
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
    gx0, gz0, gx1, gz1 = D.GROUND[0] - 40, D.GROUND[1] - 40, D.GROUND[2] + 40, D.GROUND[3] + 46
    for q in ((-3000, -3000, 3000, gz0), (-3000, gz1, 3000, 3000), (-3000, gz0, gx0, gz1), (gx1, gz0, 3000, gz1)):
        quad(*q, -.3, (.36, .44, .27))
    from plan01_write import ground_boxes
    for x0, z0, x1, z1 in ground_boxes(D.GROUND[0] - 40, D.GROUND[1] - 40, D.GROUND[2] + 40, D.GROUND[3] + 46):
        quad(x0, z0, x1, z1, 0, (.44, .52, .31))
    w = nd_mesh.Piece("water", "SmoothPlastic", flat=True)
    for x0, z0, x1, z1, deep in P.NINJA.water_rows():
        w.face(*[w.add(Vector(v), (.20, .46, .50)) for v in ((x0, -.7, z1), (x1, -.7, z1), (x1, -.7, z0), (x0, -.7, z0))])
        g.face(*[g.add(Vector(v), (.16, .22, .20)) for v in ((x0, -5, z1), (x1, -5, z1), (x1, -5, z0), (x0, -5, z0))])
    P.to_blender(w)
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
    if a[0] in ("write", "fbx", "raw", "ids"):
        import plan01_write
        if a[0] == "fbx" and len(a) > 2:                 # fbx OUT_DIR Model Model…: only these
            plan01_write.fbx(a[1], a[2:])
        else:
            getattr(plan01_write, a[0])(*a[1:])
