"""The forest's bandit in the game (22/12): our own villain, the CM's of the clip « He wants ALL my
money » (bandit_model.py, an original character; François published it 22/12, 0 h 21), on the duel's
own Roblox body.

One mesh a bone: the body part and what is worn on it, melted down to a phone's budget, the
hollows' shadows baked in its colours. Nothing of another fighter under it (François 21/12:
« tenue du bandit par dessus Lee, on abandonne ces tenues »).

  python3 bandit_game.py render OUT.jpg
  python3 bandit_game.py fbx OUT_DIR ../../src      bandit.fbx, bandit.json and src/Shared/BanditLook.luau
  python3 bandit_game.py ids READ.json ../../src    src/Shared/BanditMeshes.luau from the ids Studio read
"""
import hashlib, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import bpy
from mathutils import Vector
import bandit_model as B
from bandit_model import A, M, mix, sm, tube, ball, quads, strip, slab, SQ, rbox, INK, RED, RED2, LEA, LEA2, LINEN

# what each piece keeps, at most (triangles)
KEEP = {"Hair": 4200, "Gear": 4400, "Belt": 1300, "ShinLeft": 1000, "ShinRight": 1000, "Case": 700, "Head": 900, "Face": 1100}

# ---------------------------------------------------------------- his clothes (the clip dressed the avatar's
# own body; here they are his: a crossed jacket edged in red, wide cuffs, loose trousers, split-toed shoes)
CLOTH, CLOTH2 = A([52, 48, 62.]), A([26, 23, 32.])
PANT, PANT2 = A([40, 37, 48.]), A([20, 18, 26.])
CL = {}


def cap(mm, y, x, z, col, up=True, n=24):
    a = np.linspace(0, 2 * np.pi, n, endpoint=False)
    q = lambda f: np.sign(f) * np.abs(f) ** SQ
    V = np.concatenate([np.stack([x * q(np.sin(a)), 0 * a + y, -z * q(np.cos(a))], 1), [[0, y, 0]]])
    T = [[i, (i + 1) % n, n] if up else [(i + 1) % n, i, n] for i in range(n)]
    base = mm.n
    mm.v.append(V); mm.c.append(np.broadcast_to(col, V.shape).copy()); mm.t.append(np.asarray(T, int)); mm.n += len(V)
    v = V; t = np.asarray(T, int)
    nrm = np.cross(v[t[0, 1]] - v[t[0, 0]], v[t[0, 2]] - v[t[0, 0]])[1]
    if (nrm > 0) != up:
        mm.t[-1] = mm.t[-1][:, ::-1]
    mm.t[-1] = mm.t[-1] + base


def cloth(c, c2, bands=()):
    """The cloth's colour: darker in its folds and toward its foot; `bands` = (y0, y1, colour) crisp edges."""
    def f(a, y, t, fo):
        k = np.clip(.30 + .55 * t - 13 * fo, 0, 1)
        out = mix(c, c2, k)
        for y0, y1, b in bands:
            out = np.where(((y >= y0) & (y <= y1))[..., None], b, out)
        return out
    return f


def clothes():
    m = M()                                                     # the jacket's body, crossed left over right
    fold = lambda a, y, t: .016 * np.sin(y * 9 + 2.2 * np.sin(a)) * sm(.1, -.6, y) + .008 * np.sin(a * 7 + y * 3)
    rbox(m, [.72, .64, .2, -.3, -.72], [.95, 1.05, 1.07, 1.06, 1.05], [.46, .545, .565, .56, .55], cloth(CLOTH, CLOTH2), m=11, n=33, fold=fold, th=.02, inner=False)
    cap(m, .72, .95, .46, CLOTH)
    strip(m, [.50, .74, -.50], [.06, .02, -.565], .10, [0, 0, -1], .035, RED, 0, 8)
    strip(m, [-.50, .74, -.50], [.50, -.74, -.565], .115, [0, 0, -1], .055, RED, 0, 12)
    strip(m, [-.36, .74, -.50], [.62, -.74, -.565], .035, [0, 0, -1], .052, LINEN * .82, 0, 12)
    CL["UpperTorso"] = m
    m = M()                                                     # its skirt: over the hips, split on the sides
    pleat = lambda a, y, t: .034 * np.sin(a * 8) * sm(.1, -.85, y) + .010 * np.sin(y * 11 + a * 2)
    hem = (-.90, -.735, RED)
    for lo, hi in ((-np.pi / 2 + .10, np.pi / 2 - .10), (np.pi / 2 + .10, 3 * np.pi / 2 - .10)):
        rbox(m, [.18, -.2, -.55, -.86], [1.055, 1.07, 1.10, 1.16], [.555, .58, .63, .70], cloth(CLOTH, CLOTH2, (hem,)), m=15, n=19, fold=pleat, th=.045, span=(lo, hi))
    rbox(m, [.52, .18], [1.05, 1.055], [.55, .555], cloth(CLOTH, CLOTH2), m=3, n=33, th=.02, inner=False)
    rbox(m, [.1, -.55], [1.0, .98], [.50, .49], PANT2, m=3, n=25, th=.02, inner=False)
    cap(m, -.55, .98, .49, PANT2, up=False)
    CL["LowerTorso"] = m
    for S, k in (("Left", -1), ("Right", 1)):
        m = M()                                                 # the sleeve, its seam, the folds at the elbow
        rbox(m, [.575, .50, .1, -.35, -.60], [.36, .435, .445, .435, .425], [.36, .435, .445, .435, .425], cloth(CLOTH, CLOTH2, ((.36, .415, RED),)), m=15, n=25, th=.02, inner=False,
             fold=lambda a, y, t: .028 * np.sin(y * 17 + 1.6 * np.sin(a + k)) * sm(.15, -.35, y))
        cap(m, .575, .36, .36, CLOTH)
        cap(m, -.60, .425, .425, CLOTH2, up=False)
        CL[S + "UpperArm"] = m
        m = M()                                                 # the wide cuff, lined
        rbox(m, [.52, .25, -.15, -.45], [.42, .43, .455, .52], [.42, .43, .455, .52], cloth(CLOTH, CLOTH2, ((-.46, -.325, RED),)), m=17, n=25, th=.05, inner=True,
             fold=lambda a, y, t: .026 * np.sin(y * 15 + 1.8 * np.sin(a - k)) * sm(-.1, .35, y))
        cap(m, .52, .42, .42, CLOTH2)
        rbox(m, [-.10, -.50], [.34, .33], [.34, .33], LINEN * .72, m=3, n=17, th=.02, inner=False)
        CL[S + "LowerArm"] = m
        m = M()                                                 # a gloved hand, closed
        rbox(m, [.25, .16, -.12, -.24], [.29, .325, .33, .27], [.29, .33, .33, .26], mix(INK, CLOTH, .25), m=6, n=21, th=.02, inner=False)
        cap(m, .25, .29, .29, INK); cap(m, -.24, .27, .26, INK, up=False)
        for q in range(4):
            x = -.225 + .15 * q
            tube(m, A([[x, .07, -.33], [x, -.02, -.385], [x, -.13, -.37], [x, -.20, -.28]]), .072, mix(INK, CLOTH, .45), 6)
        tube(m, A([[-k * .28, .10, -.20], [-k * .36, .0, -.32], [-k * .22, -.06, -.43]]), .085, mix(INK, CLOTH, .45), 6)
        CL[S + "Hand"] = m
        m = M()                                                 # loose trousers
        rbox(m, [.56, .25, -.2, -.58], [.455, .485, .50, .46], [.455, .49, .505, .465], cloth(PANT, PANT2), m=13, n=25, th=.02, inner=False,
             fold=lambda a, y, t: .026 * np.sin(y * 13 + 2 * np.sin(a + 1.3 * k)) * sm(.2, -.45, y))
        cap(m, .56, .455, .455, PANT2)
        CL[S + "UpperLeg"] = m
        m = M()
        rbox(m, [.54, .46, .30, -.54], [.45, .485, .44, .41], [.45, .49, .44, .41], cloth(PANT, PANT2), m=8, n=21, th=.02, inner=False)
        cap(m, .54, .45, .45, PANT2)
        CL[S + "LowerLeg"] = m
        m = M()                                                 # the shoe: its toe apart, a sole of cord
        rbox(m, [.24, .10, -.06, -.14], [.36, .385, .405, .405], [.40, .50, .565, .575], mix(INK, CLOTH, .22), CZ=[.10, .05, 0, 0], m=6, n=25, th=.02, inner=False)
        cap(m, .24, .36, .40, INK)
        m.v[-1][:, 2] += .10
        rbox(m, [-.135, -.21], [.425, .425], [.60, .60], LEA, m=3, n=25, th=.02, inner=False)
        cap(m, -.135, .425, .60, LEA2); cap(m, -.21, .425, .60, LEA2, up=False)
        x = -k * .13
        tube(m, A([[x, .115, -.455], [x, .02, -.555], [x, -.11, -.585]]), .030, INK * .35, 5)
        for y in (.13, .02):                                    # two straps
            tube(m, A([[-.39, y - .02, -.12], [-.30, y + .115, -.16], [0, y + .135 - .02, -.19], [.30, y + .115, -.16], [.39, y - .02, -.12]]) + A([0, -.03, .02 - .9 * (.13 - y)]), .042, RED2, 5)
        CL[S + "Foot"] = m
    CL["Head"] = B.BODY["Head"]


clothes()


def lin(c):
    c = np.clip(c / 255.0, 0, 1)
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def Z(v):
    return np.stack([v[:, 0], v[:, 2], v[:, 1]], 1)          # Roblox (y up, front -z) -> Blender (z up, front -y)


def scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    mat = bpy.data.materials.new("Painted")
    mat.use_nodes = True
    nt = mat.node_tree
    vc = nt.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "Col"
    nt.links.new(vc.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"])
    nt.nodes["Principled BSDF"].inputs["Roughness"].default_value = .5
    objs = []
    for src, body in ((CL, True), (B.P, False)):
        for key, m in src.items():
            name, on = (key, key) if body else key
            if on == "-":
                continue
            V, C, T = m.out()
            me = bpy.data.meshes.new(name)
            me.from_pydata(Z(V).tolist(), [], T[:, ::-1].tolist())
            me.update()
            me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
            for a in ("Col", "AO"):
                me.color_attributes.new(a, "FLOAT_COLOR", "POINT")
            me.color_attributes["Col"].data.foreach_set("color", np.c_[lin(np.asarray(C, float)), np.ones(len(C))].astype(np.float32).ravel())
            ob = bpy.data.objects.new(name, me)
            at = B.OFF[on]
            ob.location = (at[0], at[2], at[1])
            sc.collection.objects.link(ob)
            me.materials.append(mat)
            objs.append((ob, name, on, body))
    return sc, objs


def bake(sc, objs):
    """The hollows' shadows, into the colours (Cycles, per vertex)."""
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 32
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.light_settings.distance = .5
    bpy.ops.object.select_all(action="DESELECT")
    for ob, *_ in objs:
        ob.select_set(True)
        ob.data.color_attributes.active_color = ob.data.color_attributes["AO"]
        bpy.context.view_layer.objects.active = ob
    sc.render.bake.target = "VERTEX_COLORS"
    bpy.ops.object.bake(type="AO")
    for ob, name, on, body in objs:
        n = len(ob.data.vertices)
        a, c = np.empty(n * 4, np.float32), np.empty(n * 4, np.float32)
        ob.data.color_attributes["AO"].data.foreach_get("color", a)
        ob.data.color_attributes["Col"].data.foreach_get("color", c)
        c = c.reshape(-1, 4)
        if name != "Face":
            c[:, :3] *= (.42 + .58 * np.clip(a.reshape(-1, 4)[:, :1], 0, 1) ** .9) ** 1.5
        ob.data.color_attributes["Col"].data.foreach_set("color", c.ravel())
        ob.data.color_attributes.active_color = ob.data.color_attributes["Col"]
        ob.data.color_attributes.remove(ob.data.color_attributes["AO"])


def lighten(objs):
    for ob, name, on, body in objs:
        want = KEEP.get(name)
        n = len(ob.data.polygons)
        if want and n > want:
            m = ob.modifiers.new("d", "DECIMATE")
            m.ratio = want / n
            m.use_collapse_triangulate = True
            bpy.context.view_layer.objects.active = ob
            bpy.ops.object.select_all(action="DESELECT")
            ob.select_set(True)
            bpy.ops.object.modifier_apply(modifier="d")


def bones(objs):
    """on -> its one mesh (the face apart: it is drawn over the head): vertices, normals, colours in the bone's frame (Roblox axes)."""
    out = {}
    for ob, name, on, body in objs:
        me = ob.data
        n, m = len(me.vertices), len(me.polygons)
        V, N, C = np.empty(n * 3), np.empty(n * 3), np.empty(n * 4, np.float32)
        me.vertices.foreach_get("co", V)
        me.vertices.foreach_get("normal", N)
        me.color_attributes["Col"].data.foreach_get("color", C)
        T = np.empty(m * 3, int)
        me.polygons.foreach_get("vertices", T)
        key = "Face" if name == "Face" else on
        e = out.setdefault(key, {"on": on, "V": [], "N": [], "C": [], "T": [], "at": 0})
        e["V"].append(V.reshape(-1, 3)); e["N"].append(N.reshape(-1, 3)); e["C"].append(C.reshape(-1, 4)[:, :3])
        e["T"].append(T.reshape(-1, 3) + e["at"])
        e["at"] += n
    for e in out.values():
        for k in "VNCT":
            e[k] = np.concatenate(e[k])
    return out


def make():
    sc, objs = scene()
    bake(sc, objs)
    lighten(objs)
    return sc, objs, bones(objs)


def printed(e):
    h = hashlib.sha1()
    h.update(np.round(e["V"], 3).astype("<f4").tobytes())
    h.update((np.clip(e["C"], 0, 1) * 255).round().astype("u1").tobytes())
    h.update(e["T"].astype("<u4").tobytes())
    return "%d/%s" % (len(e["T"]), h.hexdigest()[:8])


def fbx(out, src):
    os.makedirs(out, exist_ok=True)
    sc, objs, bn = make()
    for ob, *_ in objs:
        bpy.data.objects.remove(ob, do_unlink=True)
    rows, index, total = [], {}, 0
    for key in sorted(bn):
        e = bn[key]
        # his model is drawn as in a mirror (Roblox x, z, y): turned back to the village's axes (x, -z, y),
        # or his white lock and his scar would change sides
        e["V"], e["N"], e["T"] = e["V"] * (1, -1, 1), e["N"] * (1, -1, 1), e["T"][:, ::-1]
        lo, hi = e["V"].min(0), e["V"].max(0)
        c, s = (lo + hi) / 2, hi - lo
        me = bpy.data.meshes.new("Bandit__" + key)
        me.from_pydata((e["V"] - c).tolist(), [], e["T"].tolist())
        a = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        vi = np.empty(len(me.loops), int)
        me.loops.foreach_get("vertex_index", vi)
        a.data.foreach_set("color", np.c_[e["C"][vi], np.ones(len(vi))].astype(np.float32).ravel())
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        me.normals_split_custom_set_from_vertices(e["N"].tolist())
        ob = bpy.data.objects.new(me.name, me)
        sc.collection.objects.link(ob)
        ob.select_set(True)
        pr = printed(e)
        index[me.name] = {"file": "bandit.fbx", "print": pr}
        total += len(e["T"])
        # back to Roblox's axes: x, z, -y
        rows.append('\t{"%s","SmoothPlastic",%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,"%s"},' % (key, c[0], c[2], -c[1], max(s[0], .02), max(s[2], .02), max(s[1], .02), pr))
    path = os.path.join(out, "bandit.fbx")
    # (the village's own settings: plan01_write.fbx)
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS", axis_forward="-Z", axis_up="Y",
                             mesh_smooth_type="OFF", use_mesh_modifiers=False, add_leaf_bones=False, colors_type="SRGB")
    json.dump(index, open(os.path.join(out, "bandit.json"), "w"), indent=0, sort_keys=True)
    # the same meshes as bytes, for Studio's EditableMesh (nd_raw.py), in Roblox's axes
    import nd_raw
    turn = lambda q: np.c_[q[:, 0], q[:, 2], -q[:, 1]]
    srgb = lambda x: np.where(x <= .0031308, x * 12.92, 1.055 * np.maximum(x, 1e-9) ** (1 / 2.4) - .055)
    nd_raw.save([("Bandit__" + k, nd_raw.pack(turn(bn[k]["V"] - (bn[k]["V"].min(0) + bn[k]["V"].max(0)) / 2), bn[k]["T"], srgb(np.clip(bn[k]["C"], 0, 1)), turn(bn[k]["N"])))
                 for k in sorted(bn)], out, "bandit")
    L = ["-- GENERATED by tools/blender/bandit_game.py fbx: do not edit by hand.",
         "-- The forest's bandit on the duel's Roblox body, a mesh a bone (an original villain,",
         "-- tools/blender/bandit_model.py and bandit_game.py): Pieces as Shared/VillagePlan's {name,",
         "-- material, centre x y z in its body part's frame, size x y z, print}, On the body part it",
         "-- is worn on. Client/BanditBody puts them on; Shared/BanditMeshes has their ids.",
         "return {On={%s},Flat={},Pieces={Bandit={" % ",".join('%s="%s"' % (k, bn[k]["on"]) for k in sorted(bn))] + rows + ["}}}"]
    open(os.path.join(src, "Shared", "BanditLook.luau"), "w").write("\n".join(L) + "\n")
    ids_path = os.path.join(src, "Shared", "BanditMeshes.luau")
    if not os.path.exists(ids_path):
        open(ids_path, "w").write(IDS_HEAD + "return {Bandit={\n}}\n")
    print(path, os.path.getsize(path) // 1024, "KB;", len(rows), "meshes,", total, "triangles")


IDS_HEAD = """-- GENERATED by tools/blender/bandit_game.py ids: do not edit by hand.
-- The bandit's meshes on Roblox: piece -> {mesh id, the print of what was published}.
"""


def ids(read, src):
    got = json.load(open(read))
    index = json.load(open(os.path.join(os.path.dirname(os.path.abspath(read)), "bandit.json")))
    L = [IDS_HEAD + "return {Bandit={"]
    for full in sorted(index):
        if full in got:
            L.append('\t%s={"%s","%s"},' % (full.split("__")[1], got[full], index[full]["print"]))
    L.append("}}")
    open(os.path.join(src, "Shared", "BanditMeshes.luau"), "w").write("\n".join(L) + "\n")
    print(len(L) - 2, "ids of", len(index))


def render(path):
    sc, objs, bn = make()
    print({k: len(e["T"]) for k, e in bn.items()}, sum(len(e["T"]) for e in bn.values()))
    w = sc.world
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (.62, .74, .86, 1)
    import math
    for nm, rot, en in (("Key", (50, 8, -32), 3.2), ("Rim", (62, 0, 150), 1.6)):
        l = bpy.data.lights.new(nm, "SUN")
        l.energy, l.angle = en, .12
        o = bpy.data.objects.new(nm, l)
        o.rotation_euler = [math.radians(x) for x in rot]
        sc.collection.objects.link(o)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.lens = 60
    sc.cycles.samples, sc.cycles.use_denoising = 20, True
    sc.render.resolution_x, sc.render.resolution_y = 480, 640
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "JPEG"
    from PIL import Image
    shots = []
    for k, (eye, look) in enumerate((((5.6, -13.4, 4.4), (0, 0, 3.15)), ((-6.4, 12.8, 5.0), (0, 0, 3.15)), ((-1.7, -5.0, 6.0), (0, 0, 5.45)))):
        cam.location = eye
        cam.rotation_euler = (Vector(look) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = "/tmp/bandit_%d.jpg" % k
        bpy.ops.render.render(write_still=True)
        shots.append(Image.open(sc.render.filepath))
    im = Image.new("RGB", (480 * 3, 640))
    for k, a in enumerate(shots):
        im.paste(a, (480 * k, 0))
    im.save(path, quality=90)


if __name__ == "__main__":
    a = sys.argv[1:]
    globals()[a[0]](*a[1:])
