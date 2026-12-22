"""The village of François's plan, in models: builds, checks, renders and writes them.

  python3 plan01.py render OUT_DIR [names...]     one picture per model
  python3 plan01.py sheet OUT.jpg [names...]      a contact sheet
  python3 plan01.py stats                         triangles, solids, how far each stays in its lot
  python3 plan01.py write ../../src               the meshes and the plan's data (Luau)

plan01_data (the plan's numbers), plan01_kit (the architecture), plan01_lots (the 31 houses),
plan01_places (hospital, council, academy, arena, gate, crest, streets).
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
import nd_mesh
import plan01_data as D
import plan01_lots as LOTS
import plan01_places as PLACES
import plan01_ninja as NINJA            # (its places join plan01_places.PLACE)
import plan01_forest as FOREST          # (the same)


def names():
    return list(LOTS.LOT) + (list(PLACES.PLACE) if PLACES else [])


def build(name):
    if name in LOTS.LOT:
        return LOTS.build(name)
    return PLACES.build(name)


def to_blender(pc, at=(0, 0, 0)):
    """A piece as a Blender object, seen as the game shows it: vertex colours, back faces unseen."""
    me = bpy.data.meshes.new(pc.name)
    me.from_pydata([(v.x + at[0], -(v.z + at[2]), v.y + at[1]) for v in pc.v], [], [list(f) for f in pc.f])
    attr = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    flat = []
    for c in pc.c:
        flat += [max(0.0, min(1.0, x)) ** 2.2 for x in c] + [1.0]
    attr.data.foreach_set("color", flat)
    me.polygons.foreach_set("use_smooth", [not pc.flat] * len(me.polygons))
    if getattr(pc, "nrm", None):                        # the leaves: each lit as its cloud
        me.normals_split_custom_set_from_vertices([(n[0], -n[2], n[1]) for n in pc.nrm])
    ob = bpy.data.objects.new(pc.name, me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(material(pc.mat))
    return ob


def material(kind):
    name = "p01_" + kind
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    out = nt.nodes["Material Output"]
    bs = nt.nodes["Principled BSDF"]
    vc = nt.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "Col"
    nt.links.new(vc.outputs["Color"], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = {"Metal": .38, "SmoothPlastic": .5}.get(kind, .92)
    if kind == "Metal":
        bs.inputs["Metallic"].default_value = .55
    if kind == "Neon":
        nt.links.new(vc.outputs["Color"], bs.inputs["Emission Color"])
        bs.inputs["Emission Strength"].default_value = 1.1
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(geo.outputs["Backfacing"], mix.inputs[0])
    nt.links.new(bs.outputs[0], mix.inputs[1])
    nt.links.new(tr.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    return m


def scene(w=900, h=640, spp=16):
    S = bpy.context.scene
    S.render.engine = "CYCLES"
    S.cycles.device = "CPU"
    S.cycles.samples = spp
    S.cycles.use_denoising = True
    S.cycles.max_bounces = 4
    S.cycles.transparent_max_bounces = 12
    S.render.resolution_x, S.render.resolution_y = w, h
    S.view_settings.view_transform = "Standard"
    S.render.image_settings.file_format = "JPEG"
    S.render.image_settings.quality = 90
    if "Sun" not in bpy.data.objects:
        W = bpy.data.worlds.new("Sky")
        S.world = W
        W.use_nodes = True
        W.node_tree.nodes["Background"].inputs[0].default_value = (.50, .66, .88, 1)
        W.node_tree.nodes["Background"].inputs[1].default_value = .75
        sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
        sun.data.energy = 3.6
        sun.data.color = (1, .93, .80)
        sun.data.angle = math.radians(2)
        sun.rotation_euler = (math.radians(50), math.radians(8), math.radians(-34))
        S.collection.objects.link(sun)
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        cam.data.clip_end = 6000
        S.collection.objects.link(cam)
        S.camera = cam
    return S


def look(eye, target, lens=35):
    cam = bpy.context.scene.camera
    e, t = Vector((eye[0], -eye[2], eye[1])), Vector((target[0], -target[2], target[1]))
    cam.location = e
    cam.rotation_euler = (t - e).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens


def clear():
    for o in list(bpy.data.objects):
        if o.type == "MESH":
            me = o.data
            bpy.data.objects.remove(o)
            bpy.data.meshes.remove(me)


FRONT = {"M01": "E", "M02": "W", "M03": "S", "M04": "S", "M05": "W", "M06": "W", "M07": "W", "M08": "S", "M09": "W", "M10": "W", "M11": "W", "M12": "NE", "M13": "E",
         "M14": "NE", "M15": "NW", "M16": "W", "M17": "NW", "M18": "NW", "M19": "NE", "M20": "N", "M21": "N", "M22": "NE", "M23": "E", "M24": "E", "M25": "S", "M26": "S",
         "M27": "S", "M28": "S", "M29": "S", "M30": "NW", "M31": "W"}


def shot(name, path, w=900, h=640, spp=16):
    clear()
    b = build(name)
    for pc in b.out():
        to_blender(pc)
    ground = nd_mesh.Piece("g", "Concrete", flat=True)
    i = [ground.add(Vector(v), (.45, .48, .33)) for v in ((-900, 0, 900), (900, 0, 900), (900, 0, -900), (-900, 0, -900))]
    ground.face(*i)
    to_blender(ground)
    S = scene(w, h, spp)
    xs = [v.x for p in b.out() for v in p.v]
    zs = [v.z for p in b.out() for v in p.v]
    ys = [v.y for p in b.out() for v in p.v]
    r = max(max(xs) - min(xs), max(zs) - min(zs))
    f = FRONT.get(name, "S")
    dx = {"E": 1, "W": -1}.get(f[-1], .45)
    dz = {"N": -1, "S": 1}.get(f[0], .45)
    v = Vector((dx, .62, dz)).normalized() * r * 1.75
    look((v.x, v.y + 6, v.z), (0, max(ys) * .32, 0), 42)
    S.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return b


def stats():
    tot = [0, 0]
    for n in names():
        b = build(n)
        ps = b.out()
        t = sum(len(p.tris()) for p in ps)
        v = sum(len(p.v) for p in ps)
        tot[0] += t
        tot[1] += v
        xs = [q.x for p in ps for q in p.v]
        zs = [q.z for p in ps for q in p.v]
        ys = [q.y for p in ps for q in p.v]
        line = "%-14s %6d tris %6d verts %2d pieces %3d solids  h %5.1f" % (n, t, v, len(ps), len(b.solids), max(ys))
        if n in D.LOTS:
            _, _, w, d, _ = D.LOTS[n]
            over = max(max(xs) - w / 2, -min(xs) - w / 2, max(zs) - d / 2, -min(zs) - d / 2)
            line += "  out of its lot by %.1f" % over if over > .05 else ""
        print(line)
    print("total %d tris, %d verts" % tuple(tot))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "stats":
        stats()
    elif a[0] == "render":
        os.makedirs(a[1], exist_ok=True)
        for n in (a[2:] or names()):
            shot(n, os.path.join(a[1], n + ".jpg"))
            print("rendered", n, flush=True)
