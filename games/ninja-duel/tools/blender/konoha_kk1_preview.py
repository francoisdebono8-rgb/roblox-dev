# Blender preview of the whole KK1 village (bpy): python3 -c "import sys;sys.argv=['x','1600','1000','aerial|gate|street'];exec(open('konoha_kk1_preview.py').read())"
# reads the kit FBX in /tmp/kk1out (konoha_kk1_kit.py) and places it by konoha_kk1_place.py, the same rule as the game.
import bpy, json, math, sys, os, glob
from mathutils import Vector
sys.path.insert(0, "/home/claude/pushwt/games/ninja-duel/tools/blender")
import konoha_kk1_place as KP
OUT = "/tmp/kk1out"
plan = json.load(open("/home/claude/pushwt/games/ninja-duel/docs/reports/village/kk1-2026-12-22/plan.json"))
pieces = json.load(open(OUT + "/pieces.json")); pieces["KGround"] = KP.GROUND
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
for f in sorted(glob.glob(OUT + "/kit__*.fbx")):
    bpy.ops.import_scene.fbx(filepath=f)
tmpl = {}
for o in bpy.data.objects:
    if o.type == 'MESH':
        n = o.name.split(".")[0]
        tmpl[n] = o
print("templates", len(tmpl), sorted(tmpl)[:8])
# put each template's mesh in the kit's (Blender) frame, recentred on its box centre, as Roblox does
for n, o in tmpl.items():
    bpy.context.view_layer.update()
    o.data.transform(o.matrix_world); o.matrix_world = o.matrix_world.Identity(4)
    if n in pieces:
        pass  # the FBX meshes are already centred on their box, as in Roblox
        #(__import__("mathutils").Matrix.Translation(-c))
    o.hide_render = True
col = bpy.data.collections.new("V"); bpy.context.scene.collection.children.link(col)
miss = set()
for (p, s, e, phi) in KP.placements(plan):
    if p not in tmpl: miss.add(p); continue
    (x, y, z), ph = KP.world(p, s, e, phi, pieces[p]["centre"])
    ob = bpy.data.objects.new(p, tmpl[p].data); col.objects.link(ob)
    ob.location = (x, y, z); ob.rotation_euler = (0, 0, ph)
print("missing", miss); print([ (o.name,tuple(round(v) for v in o.dimensions)) for o in col.objects if o.name.startswith("KWall")][:3])
# lighting, camera
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 12; sc.cycles.device = 'CPU'; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = int(sys.argv[-3]), int(sys.argv[-2])
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (.62, .76, .9, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .9
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); sc.collection.objects.link(sun)
sun.data.energy = 3.5; sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(140))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
view = sys.argv[-1]
if view == "aerial":
    loc, tgt, lens = Vector((620, 1550, 1250)), Vector((0, -60, 0)), 30
elif view == "gate":
    loc, tgt, lens = Vector((-60, 1150, 120)), Vector((0, 800, 30)), 24
else:
    loc, tgt, lens = Vector((150, 560, 70)), Vector((60, 0, 30)), 26
cam.location = loc; cam.data.lens = lens; cam.data.clip_end = 8000
cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
sc.render.filepath = "/tmp/kkprev/%s.png" % view
import mathutils
for o in col.objects:
    if o.name.startswith("KWall"):
        bb=[o.matrix_world @ mathutils.Vector(c) for c in o.bound_box]; print("WB",o.name,o.location[:],min(v.z for v in bb),max(v.z for v in bb),o.hide_render,len(o.data.materials),[m.name for m in o.data.materials]); break
bpy.ops.render.render(write_still=True)
