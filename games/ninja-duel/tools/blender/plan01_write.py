"""What the game reads of the plan's village, and what goes to Roblox.

  python3 plan01_village.py write ../../src      src/Shared/VillagePlan.luau (places, solids, lights, pieces)
  python3 plan01_village.py fbx OUT_DIR          the meshes, a few FBX of many pieces each, and pieces.json
  python3 plan01_village.py raw OUT_DIR          the same meshes as bytes, for Studio's EditableMesh (nd_raw.py), and pieces.json
  python3 plan01_village.py ids READ.json ../../src    src/Shared/VillageMeshes.luau from the ids Studio read

One mesh per model and material. A piece over LIMIT triangles is cut in slices (Roblox takes
20 000 a mesh). Each piece carries a print of its shape and colours: a published mesh stands
for a piece only while the print is the same (as Client/HubMeshAssets since 21/12).
"""
import hashlib, json, math, os
import bpy
from mathutils import Vector
import nd_mesh
import plan01 as P
import plan01_data as D

LIMIT = 18000
PREFIX = "V1_"
# pieces drawn with the same Roblox material: one mesh for both
MERGE = {"Tiles": "Slate", "Stone": "Slate", "Panes": "Smooth", "Gear": "Smooth", "Plaster": "Wall", "Ground": "Wall",
         "Timber": "Wood", "Cloth": "Cloth", "Light": "Light", "Metal": "Metal", "Green": "Green", "Leaves": "Leaves", "Bark": "Trunk"}
MAT = {"Slate": "Slate", "Smooth": "SmoothPlastic", "Wall": "Concrete", "Wood": "Wood", "Cloth": "SmoothPlastic", "Light": "Neon", "Metal": "Metal", "Green": "SmoothPlastic", "Leaves": "SmoothPlastic", "Trunk": "Wood"}
# (22/12, seen in Studio) Roblox's Fabric turns a white sheet slate grey and its Grass a pink tree purple: the
# colours are ours, on the vertices, so cloth and leaves are plain.
TREES = ("TreeRound", "TreeTall", "TreePine", "TreeCherry", "TreeFar", "Giant1", "Giant2")
FLAT_ON_GROUND = ("Paving", "Kerbs", "Petals", "MarkStreet", "MarkPlaza", "MarkMarket", "MarkAcademy", "Pebbles", "Prints", "PrintsLow", "Tufts", "Meadow1", "Meadow2")
# what a street duel can break, and how hard it is (Server/Hub.BREAKABLE)
BREAK = {"Barrel1": 40, "Crates1": 45, "Bench1": 60, "Lamp": 55, "TwinLamp": 110, "StoneLantern1": 140, "Fence1": 50, "Stall1": 80, "Stall2": 80, "Stall3": 80,
         "Planter1": 60, "Hedge1": 45, "Nobori1": 30, "Nobori2": 30}
HOUSES = set(D.LOTS)


def tris_of(pc):
    return pc.tris()


def cut(pc):
    """A piece over the limit, in slices along its longest side."""
    t = tris_of(pc)
    n = int(math.ceil(len(t) / LIMIT))
    if n <= 1:
        return [pc]
    lo = [min(v[i] for v in pc.v) for i in range(3)]
    hi = [max(v[i] for v in pc.v) for i in range(3)]
    ax = max(range(3), key=lambda i: hi[i] - lo[i])
    t.sort(key=lambda f: sum(pc.v[i][ax] for i in f))
    out = []
    for k in range(n):
        part = t[len(t) * k // n: len(t) * (k + 1) // n]
        q = nd_mesh.Piece(pc.name + str(k + 1), pc.mat, flat=pc.flat)
        idx = {}
        nr = [] if getattr(pc, "nrm", None) else None
        for f in part:
            g = []
            for i in f:
                if i not in idx:
                    idx[i] = q.add(pc.v[i], pc.c[i])
                    if nr is not None:
                        nr.append(pc.nrm[i])
                g.append(idx[i])
            q.face(*g)
        if nr is not None:
            q.nrm = nr
        out.append(q)
    return out


def pieces(b, name):
    """The model's meshes, merged by material, cut under the limit."""
    groups = {}
    for pc in b.out():
        key = MERGE[pc.name]
        if name in TREES and key == "Wood":
            key = "Trunk"
        g = groups.get(key)
        if g is None or g.flat != pc.flat or (getattr(g, "nrm", None) is None) != (getattr(pc, "nrm", None) is None):
            key2 = key if g is None else key + "Soft"
            g = groups[key2] = nd_mesh.Piece(key2, MAT.get(key, "Wood"), flat=pc.flat)
            if getattr(pc, "nrm", None):
                g.nrm = []
        base = len(g.v)
        g.v += [Vector(v) for v in pc.v]
        g.c += list(pc.c)
        if getattr(pc, "nrm", None):
            g.nrm += list(pc.nrm)
        g.f += [tuple(i + base for i in f) for f in pc.f]
    out = []
    for k in sorted(groups):
        out += cut(groups[k])
    return out


def frame(pc):
    lo = Vector([min(v[i] for v in pc.v) for i in range(3)])
    hi = Vector([max(v[i] for v in pc.v) for i in range(3)])
    return (lo + hi) / 2, hi - lo


def printed(pc):
    h = hashlib.sha1()
    for v in pc.v:
        h.update(("%.2f,%.2f,%.2f;" % (v.x + 0.0, v.y + 0.0, v.z + 0.0)).replace("-0.00", "0.00").encode())
    for c in pc.c:
        h.update(bytes(int(max(0, min(1, x)) * 255 + .5) for x in c))
    for f in pc.f:
        h.update(repr(tuple(f)).encode())
    return "%d/%s" % (len(pc.tris()), h.hexdigest()[:8])


def num(x, d=2):
    s = ("%.*f" % (d, x)).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def used():
    import plan01_village as V
    names = []
    for m, *_ in V.layout():
        if m not in names:
            names.append(m)
    return names


# the lamps' real lights: one lantern in this many has one (Client/LightBudgetFX keeps the nearest)
LIGHT_EVERY = {"Lamp": 3}


def ground_boxes(x0, z0, x1, z1):
    """The ground around the water: the rectangle in bands, each cut where a hole is (as Server/Village.floors)."""
    holes = [q[:4] for q in P.NINJA.water_rows()]
    cuts = sorted({z0, z1, *[v for h in holes for v in (h[1], h[3]) if z0 < v < z1]})
    out = []
    for a, b in zip(cuts, cuts[1:]):
        x = x0
        for h in sorted((h for h in holes if h[1] < b and h[3] > a), key=lambda h: h[0]):
            if h[0] > x:
                out.append((x, a, h[0], b))
            x = max(x, h[2])
        if x < x1:
            out.append((x, a, x1, b))
    return out


def write(src):
    import plan01_village as V
    plan = V.layout()
    L = ["-- GENERATED by tools/blender/plan01_village.py write (plan01_write.py): do not edit by hand.",
         "-- (21/12, François's « Konoha + plan de jeu 01 », 23 h 33) The village of his plan: every",
         "-- place, solid, light and mesh of it, in FINAL studs from HubMap.Origin (x east, z south;",
         "-- never through HubMap.Scale again: the plan's rule 2). Our own architecture, modelled in",
         "-- Blender (tools/blender/plan01_*.py). Server/Village builds the solids, Client/HubDress",
         "-- the meshes (Shared/VillageMeshes: the ids published on Roblox).", "local P={}"]
    x0, z0, x1, z1 = D.GROUND
    L.append("P.Ground={x0=%d,z0=%d,x1=%d,z1=%d}" % (x0, z0, x1, z1))
    L.append("-- the open ground: streets, squares")
    L.append("P.Streets={")
    for k, (a, b_, c, d) in D.STREETS.items():
        L.append('\t{id="%s",x0=%d,z0=%d,x1=%d,z1=%d},' % (k, a, b_, c, d))
    L.append("}")
    L.append("-- the 31 lots: {x, z, width, depth}")
    L.append("P.Lots={")
    for k, (x, z, w, d, c) in D.LOTS.items():
        L.append("\t%s={%d,%d,%d,%d}," % (k, x, z, w, d))
    L.append("}")
    L.append("-- the six duels: centre, the circle's radius, the starts' axis and how far each is from the centre")
    L.append("P.Duels={")
    for k, (x, y, z, dia, ax, s) in D.DUELS.items():
        L.append('\t%s={x=%d,y=%d,z=%d,radius=%d,axis="%s",start=%d},' % (k, x, y, z, dia // 2, ax, s))
    L.append("}")
    models, solids, lights, perch = [], [], [], []
    total = 0
    for name in used():
        b = P.build(name)
        rows = []
        for pc in pieces(b, name):
            c, s = frame(pc)
            total += len(pc.tris())
            rows.append('{"%s","%s",%s,%s,%s,%s,%s,%s,"%s"}' % (pc.name, pc.mat, num(c.x, 3), num(c.y, 3), num(c.z, 3), num(max(s.x, .05), 3), num(max(s.y, .05), 3), num(max(s.z, .05), 3), printed(pc)))
        models.append("\t%s={%s}," % (name, ",".join(rows)))
        if b.solids:
            solids.append("\t%s={%s}," % (name, ",".join('{"%s",%s}' % (q[0], ",".join(num(v) for v in q[1:])) for q in b.solids)))
        if name in P.NINJA.PERCHES:                       # a mast's round perch
            perch.append("\t%s={%s}," % (name, ",".join(num(v) for v in P.NINJA.PERCHES[name])))
        if name in TREES and name != "TreeFar":           # the crown's top, where a leap lands (Client/HubLeap)
            crown = [v for pc in b.out() if pc.name in ("Leaves", "Green") for v in pc.v]
            top = max(v.y for v in crown)
            near = [v for v in crown if v.y > top - 5]
            cx, cz = sum(v.x for v in near) / len(near), sum(v.z for v in near) / len(near)
            perch.append("\t%s={%s,%s,%s,%s}," % (name, num(cx), num(top - 1.6), num(cz), num(max(5, min(9, 1.5 * max(max(abs(v.x - cx), abs(v.z - cz)) for v in near))))))
        if b.lights:
            lights.append("\t%s={%s}," % (name, ",".join("{%s}" % ",".join(num(v, 1) for v in q) for q in b.lights)))
    L.append("-- the meshes of each model: {name, material, centre x y z, size x y z, print}")
    L.append("P.Pieces={"); L += models; L.append("}")
    L.append("-- what stops a body: B a box, U a box run up in one breath (a runway), W a roof's wedge rising")
    L.append("-- toward its +z after `yaw`, L a box turned then pitched (a limb, a rope): {kind, centre x y z,")
    L.append("-- size x y z, turn, pitch}, in the model's frame")
    L.append("P.Solids={"); L += solids; L.append("}")
    L.append("-- the lanterns worth a real light: {x, y, z, range}")
    L.append("P.Lights={"); L += lights; L.append("}")
    L.append("-- the trees' tops: {x, y, z, width}")
    L.append("P.Perch={"); L += perch; L.append("}")
    L.append("-- the water one runs on: rows {x0, z0, x1, z1, depth} open in the ground")
    L.append("P.Water={%s}" % ",".join("{%s}" % ",".join(num(v) for v in q) for q in P.NINJA.water_rows()))
    L.append("P.Breakable={%s}" % ",".join("%s=%d" % kv for kv in BREAK.items()))
    L.append("P.Houses={%s}" % ",".join("%s=true" % n for n in D.LOTS))
    L.append("P.Flat={%s}" % ",".join("%s=true" % n for n in FLAT_ON_GROUND))
    L.append("-- where each stands: {model, x, y, z, yaw, scale x y z} (scale left out: 1)")
    L.append("P.Place={")
    seen = {}
    for (m, x, y, z, yaw, s, tag) in plan:
        sc = s if isinstance(s, tuple) else (s, s, s)
        e = [num(x), num(y), num(z), num(yaw, 1)]
        if any(abs(q - 1) > 1e-6 for q in sc):
            e += [num(q, 4) for q in sc]
        L.append('\t{"%s",%s},' % (m, ",".join(e)))
        seen[m] = seen.get(m, 0) + 1
    L.append("}")
    L.append("return P")
    path = os.path.join(src, "Shared", "VillagePlan.luau")
    open(path, "w").write("\n".join(L) + "\n")
    n = sum(r.count('{"') for r in models)
    print("wrote", path, os.path.getsize(path) // 1024, "KB;", len(models), "models,", n, "meshes,", total, "triangles,", len(plan), "places,", sum(r.count('{"') for r in solids), "solids")
    ids = os.path.join(src, "Shared", "VillageMeshes.luau")
    if not os.path.exists(ids):
        open(ids, "w").write(IDS_HEAD + "return {\n}\n")


IDS_HEAD = """-- GENERATED by tools/blender/plan01_village.py ids: do not edit by hand.
-- The plan's village on Roblox: model -> piece -> {mesh id, the print of what was published}
-- (Shared/VillagePlan.Pieces). The village is built only when every piece is there
-- (Shared/VillageMap.on).
"""


def fbx(out, only=None, target=9.0):
    """FBX files of about `target` MB of pieces, named <model>__<piece>, and pieces.json: what is in each."""
    os.makedirs(out, exist_ok=True)
    scale = .05                                         # the game sets every size: this keeps the import far from its limits
    batches, cur, weight = [], [], 0
    for name in used():
        if only and name not in only:
            continue
        ps = pieces(P.build(name), name)
        w = sum(len(p.tris()) for p in ps)
        if cur and weight + w > target * 7500:
            batches.append(cur); cur, weight = [], 0
        cur.append((name, ps)); weight += w
    if cur:
        batches.append(cur)
    index = {}
    for k, batch in enumerate(batches):
        P.clear()
        for o in list(bpy.data.objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for name, ps in batch:
            for pc in ps:
                c, s = frame(pc)
                me = bpy.data.meshes.new("%s__%s" % (name, pc.name))
                me.from_pydata([((v.x - c.x) * scale, -(v.z - c.z) * scale, (v.y - c.y) * scale) for v in pc.v], [], [list(f) for f in pc.f])
                attr = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
                flat = []
                for lp in me.loops:
                    q = pc.c[lp.vertex_index]
                    flat += [lin(q[0]), lin(q[1]), lin(q[2]), 1.0]
                attr.data.foreach_set("color", flat)
                me.polygons.foreach_set("use_smooth", [not pc.flat] * len(me.polygons))
                if getattr(pc, "nrm", None):
                    me.normals_split_custom_set_from_vertices([(n[0], -n[2], n[1]) for n in pc.nrm])
                ob = bpy.data.objects.new(me.name, me)
                bpy.context.scene.collection.objects.link(ob)
                ob.select_set(True)
                index[me.name] = {"file": "village%02d.fbx" % (k + 1), "print": printed(pc)}
        path = os.path.join(out, "village%02d.fbx" % (k + 1))
        bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS",
                                 axis_forward="-Z", axis_up="Y", mesh_smooth_type="OFF", use_mesh_modifiers=False, add_leaf_bones=False, colors_type="SRGB")
        print(path, os.path.getsize(path) // 1024, "KB", len(batch), "models", flush=True)
    json.dump(index, open(os.path.join(out, "pieces.json"), "w"), indent=0, sort_keys=True)
    print(len(index), "meshes in", len(batches), "files")


def raw(out, *only):
    """Every piece as bytes in Roblox's axes, centred on its box, at the game's size (nd_raw.py)."""
    import numpy as np
    import nd_raw
    rows, index = [], {}
    for name in used():
        if only and name not in only:
            continue
        for pc in pieces(P.build(name), name):
            c, _ = frame(pc)
            V = np.array([(v.x - c.x, v.y - c.y, v.z - c.z) for v in pc.v])
            T = [(f[0], f[k], f[k + 1], i) for i, f in enumerate(pc.f) for k in range(1, len(f) - 1)]
            T = np.array(T, np.int64)
            N = np.array([tuple(n) for n in pc.nrm]) if getattr(pc, "nrm", None) else None
            full = "%s__%s" % (name, pc.name)
            rows.append((full, nd_raw.pack(V, T[:, :3], np.array(pc.c)[:, :3], N, T[:, 3] if pc.flat and N is None else None)))
            index[full] = {"print": printed(pc)}
    nd_raw.save(rows, out, "village")
    json.dump(index, open(os.path.join(out, "pieces.json"), "w"), indent=0, sort_keys=True)


def lin(x):
    x = max(0.0, min(1.0, x))
    return x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4


def ids(read, src):
    """read: {"<model>__<piece>": "rbxassetid://…"} from Studio, and the pieces.json beside the FBX."""
    got = json.load(open(read))
    index = json.load(open(os.path.join(os.path.dirname(os.path.abspath(read)), "pieces.json")))
    path = os.path.join(src, "Shared", "VillageMeshes.luau")
    out = {}
    for full, asset in got.items():
        if full in index:
            m, p = full.split("__")
            out.setdefault(m, {})[p] = (asset, index[full]["print"])
    L = [IDS_HEAD + "return {"]
    for m in sorted(out):
        L.append("\t%s={%s}," % (m, ",".join('%s={"%s","%s"}' % (p, a, q) for p, (a, q) in sorted(out[m].items()))))
    L.append("}")
    open(path, "w").write("\n".join(L) + "\n")
    print("wrote", sum(len(v) for v in out.values()), "ids of", len(index))
