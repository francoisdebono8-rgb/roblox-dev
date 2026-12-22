"""The forest's bandit in the game (22/12): the CM's original villain of the clip « He wants ALL my
money » (bandit_model.py, François published it 22/12, 0 h 21), on the duel's own Roblox body.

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

# what each bone keeps, at most (triangles); the face stays as drawn
KEEP = {"Hair": 5200, "Gear": 5600, "Belt": 1700, "ShinLeft": 1500, "ShinRight": 1500, "Case": 1100, "Head": 1300}
BODY_KEEP = 340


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
    for src, body in ((B.BODY, True), (B.P, False)):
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
        want = None if name == "Face" else KEEP.get(name, BODY_KEEP)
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
        lo, hi = e["V"].min(0), e["V"].max(0)
        c, s = (lo + hi) / 2, hi - lo
        me = bpy.data.meshes.new("Bandit__" + key)
        me.from_pydata((e["V"] - c).tolist(), [], e["T"].tolist())
        a = me.color_attributes.new("Col", "BYTE_COLOR", "POINT")
        a.data.foreach_set("color", np.c_[e["C"], np.ones(len(e["C"]))].astype(np.float32).ravel())
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        me.normals_split_custom_set_from_vertices(e["N"].tolist())
        ob = bpy.data.objects.new(me.name, me)
        sc.collection.objects.link(ob)
        ob.select_set(True)
        pr = printed(e)
        index[me.name] = {"file": "bandit.fbx", "print": pr}
        total += len(e["T"])
        # back to Roblox's axes: x, z, y
        rows.append('\t{"%s","%s",%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,"%s"},' % (key, e["on"], c[0], c[2], c[1], max(s[0], .02), max(s[2], .02), max(s[1], .02), pr))
    path = os.path.join(out, "bandit.fbx")
    # (front -y in Blender, -z in Roblox: a half turn from the village's files)
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS", axis_forward="Z", axis_up="Y",
                             mesh_smooth_type="OFF", use_mesh_modifiers=False, add_leaf_bones=False, colors_type="SRGB")
    json.dump(index, open(os.path.join(out, "bandit.json"), "w"), indent=0, sort_keys=True)
    L = ["-- GENERATED by tools/blender/bandit_game.py fbx: do not edit by hand.",
         "-- The forest's bandit on the duel's Roblox body, a mesh a bone (the CM's original villain,",
         "-- tools/blender/bandit_model.py): {piece, the body part it is on, centre x y z in that",
         "-- part's frame, size x y z, print}. Client/KonohaRogueFX puts them on; Shared/BanditMeshes",
         "-- has their ids once published.", "return {"] + rows + ["}"]
    open(os.path.join(src, "Shared", "BanditLook.luau"), "w").write("\n".join(L) + "\n")
    ids_path = os.path.join(src, "Shared", "BanditMeshes.luau")
    if not os.path.exists(ids_path):
        open(ids_path, "w").write(IDS_HEAD + "return {\n}\n")
    print(path, os.path.getsize(path) // 1024, "KB;", len(rows), "meshes,", total, "triangles")


IDS_HEAD = """-- GENERATED by tools/blender/bandit_game.py ids: do not edit by hand.
-- The bandit's meshes on Roblox: piece -> {mesh id, the print of what was published}.
"""


def ids(read, src):
    got = json.load(open(read))
    index = json.load(open(os.path.join(os.path.dirname(os.path.abspath(read)), "bandit.json")))
    L = [IDS_HEAD + "return {"]
    for full in sorted(index):
        if full in got:
            L.append('\t%s={"%s","%s"},' % (full.split("__")[1], got[full], index[full]["print"]))
    L.append("}")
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
