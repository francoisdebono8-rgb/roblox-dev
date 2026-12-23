# (23/12, 02 h 29, François sends kit_village_konoha_v2: his whole village, generated in Blender at R15
# size (1 unit = 1 stud, R15 = 5 studs), 268 houses, 35 places, the cliff, river, streets, lanterns;
# « dans le jeu tel quel », his forest replaced by light trees.) This script readies HIS .blend for
# Roblox, without changing a shape:
#   - drops V_foret (2 M triangles) and V_gabarits_r15 (the scale dummies);
#   - curves (cables) become meshes, merged per cell;
#   - every object is split by material (one MeshPart = one SurfaceAppearance = one of his textures);
#     the name keeps it: "<object>__<material>";
#   - shared meshes (trees, poles, lanterns) are exported ONCE as templates, with their placements;
#   - each house gets a collision box (its walls' oriented box) so the body climbs, breaches and
#     runs over roofs as in the game's rules (INBOX-ANIM-KK1-COMBATS-20261222);
#   - FBX per group, world placement kept (x east, y north, z up -> Roblox X, Y, -Z), + manifest.json.
#   python3 konoha_v2_export.py <village.blend> <out dir>
import bpy, bmesh, json, math, os, sys
from mathutils import Vector, Matrix

SRC, OUT = sys.argv[-2], sys.argv[-1]
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=SRC)
ROOF = ("tuile", "tole", "toit_planches")
NOCOLL = ("vitre", "lanterne", "fer", "noren", "papier", "cable", "acier", "eau", "feuille", "feuillage", "porte")
WALL = ("enduit", "bois", "brique")
MAXTRIS = 9000


def mat_key(m):
	return (m.name if m else "none").replace("KN_", "")


def tris_of(ob):
	return sum(len(p.vertices) - 2 for p in ob.data.polygons)


# 1. drop the forest and the dummies
for cn in ("V_foret", "V_gabarits_r15"):
	c = bpy.data.collections.get(cn)
	if c:
		for o in list(c.objects):
			bpy.data.objects.remove(o)
for o in list(bpy.data.objects):
	if o.type not in ('MESH', 'CURVE'):
		continue
	if o.name == "foret_sol":
		bpy.data.objects.remove(o)

# 2. curves to meshes
for o in [o for o in bpy.data.objects if o.type == 'CURVE']:
	dg = bpy.context.evaluated_depsgraph_get()
	me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
	if len(me.polygons) == 0:
		bpy.data.objects.remove(o); continue
	n = bpy.data.objects.new(o.name + "_m", me)
	n.matrix_world = o.matrix_world.copy()
	for c in o.users_collection:
		c.objects.link(n)
	bpy.data.objects.remove(o)

manifest = {"templates": {}, "placements": [], "parts": [], "houses": [], "groups": {}}

# 3. templates: meshes used more than 3 times
users = {}
for o in bpy.data.objects:
	if o.type == 'MESH':
		users.setdefault(o.data.name, []).append(o)
TEMPL = {k: v for k, v in users.items() if len(v) > 3}
for k, obs in TEMPL.items():
	for o in obs:
		loc, rot, sca = o.matrix_world.decompose()
		manifest["placements"].append({"t": k, "p": [round(x, 3) for x in loc], "q": [round(x, 5) for x in rot], "s": [round(x, 4) for x in sca]})


def split_by_material(o, prefix):
	"""New objects, one per material of o, in o's frame (o's matrix), named prefix__mat."""
	out = []
	me = o.data
	for mi, m in enumerate(me.materials):
		bm = bmesh.new(); bm.from_mesh(me)
		bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index != mi], context='FACES')
		bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
		if not bm.faces:
			bm.free(); continue
		for f in bm.faces:
			f.material_index = 0
		nm = bpy.data.meshes.new(prefix + "__" + mat_key(m)); bm.to_mesh(nm); bm.free()
		nm.materials.append(m)
		n = bpy.data.objects.new(prefix + "__" + mat_key(m), nm)
		n.matrix_world = o.matrix_world.copy()
		out.append(n)
	return out


def safe(s):
	return "".join(ch if ch.isalnum() or ch in "_-" else "_" for ch in s)[:48]


groups = {}
def add(group, ob):
	groups.setdefault(group, []).append(ob)

# templates first (exported at the origin, untransformed)
for k, obs in TEMPL.items():
	src = obs[0]
	tmp = bpy.data.objects.new("T_" + safe(k), src.data)
	for piece in split_by_material(tmp, "T_" + safe(k)):
		piece.matrix_world = Matrix.Identity(4)
		add("templates", piece)
		manifest["templates"].setdefault(k, []).append(piece.name)
	bpy.data.objects.remove(tmp)

for col in [c for c in bpy.data.collections if c.name.startswith("V_")]:
	cname = col.name[2:]
	g = "maisons" if cname.startswith("maisons") else cname
	for o in list(col.objects):
		if o.type != 'MESH':
			continue
		# the house's collision box: its walls (not roof, glass, doors), in its own frame
		if g == "maisons":
			vs = [o.data.vertices[i].co for f in o.data.polygons if any(w in mat_key(o.data.materials[f.material_index]) for w in WALL) for i in f.vertices]
			if vs:
				lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
				hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
				c = o.matrix_world @ ((lo + hi) / 2)
				loc, rot, sca = o.matrix_world.decompose()
				manifest["houses"].append({"name": safe(o.name), "c": [round(x, 3) for x in c], "q": [round(x, 5) for x in rot],
				                           "size": [round((hi - lo)[i] * sca[i], 3) for i in range(3)]})
		if o.data.name in TEMPL:
			continue
		pieces = split_by_material(o, safe(o.name))
		for pc in pieces:
			# too heavy for one MeshPart: cut in halves along its longest side until it fits
			stack = [pc]
			while stack:
				p = stack.pop()
				if tris_of(p) <= MAXTRIS:
					add(g, p); continue
				vs = [p.matrix_world @ v.co for v in p.data.vertices]
				ext = [max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3)]
				ax = ext.index(max(ext[:2]))
				mid = (max(v[ax] for v in vs) + min(v[ax] for v in vs)) / 2
				for side in (0, 1):
					bm = bmesh.new(); bm.from_mesh(p.data)
					kill = []
					for f in bm.faces:
						cen = p.matrix_world @ f.calc_center_median()
						if (cen[ax] < mid) == bool(side):
							kill.append(f)
					bmesh.ops.delete(bm, geom=kill, context='FACES')
					bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
					nm = bpy.data.meshes.new(p.name + "_%d" % side); bm.to_mesh(nm); bm.free()
					nm.materials.append(p.data.materials[0])
					n = bpy.data.objects.new(p.name.split("__")[0] + "_%d__" % side + p.name.split("__")[1], nm)
					n.matrix_world = p.matrix_world.copy()
					stack.append(n)
		bpy.data.objects.remove(o)

# merge the many little cable meshes per group into cells of 300 studs, per material
def merge_cells(g, cell=300.0):
	byk = {}
	for p in groups.get(g, []):
		vs = p.data.vertices
		c = p.matrix_world @ (sum((v.co for v in vs), Vector()) / max(1, len(vs)))
		k = (int(c.x // cell), int(c.y // cell), p.name.split("__")[1])
		byk.setdefault(k, []).append(p)
	new = []
	cut = {}
	for k, ps in byk.items():
		run, n = [], 0
		for p in ps:
			t = tris_of(p)
			if run and n + t > MAXTRIS:
				cut[k + (len(cut),)] = run; run, n = [], 0
			run.append(p); n += t
		if run:
			cut[k + (len(cut),)] = run
	for k, ps in cut.items():
		bm = bmesh.new()
		for p in ps:
			t = bmesh.new(); t.from_mesh(p.data); t.transform(p.matrix_world)
			tm = bpy.data.meshes.new("tmp"); t.to_mesh(tm); t.free()
			bm.from_mesh(tm); bpy.data.meshes.remove(tm)
		cen = sum((v.co for v in bm.verts), Vector()) / max(1, len(bm.verts))
		bm.transform(Matrix.Translation(-cen))
		nm = bpy.data.meshes.new("m"); bm.to_mesh(nm); bm.free()
		nm.materials.append(ps[0].data.materials[0])
		n = bpy.data.objects.new("%s_%d_%d_%d__%s" % (g, k[0], k[1], k[3], k[2]), nm)
		n.matrix_world = Matrix.Translation(cen)
		new.append(n)
	groups[g] = new

merge_cells("vie_des_rues")

# 4. FBX per group (cut into files of at most 400 parts), and the manifest of every part
scn = bpy.context.scene
for g, obs in groups.items():
	files = [obs[i:i + 400] for i in range(0, len(obs), 400)]
	for fi, chunk in enumerate(files):
		gc = bpy.data.collections.new("X_%s_%d" % (g, fi)); scn.collection.children.link(gc)
		for ob in chunk:
			gc.objects.link(ob)
			loc, rot, sca = ob.matrix_world.decompose()
			mk = ob.name.split("__")[1]
			manifest["parts"].append({"name": ob.name, "file": "%s_%d" % (g, fi), "group": g, "mat": mk, "tris": tris_of(ob),
			                          "p": [round(x, 3) for x in loc]})
		bpy.ops.object.select_all(action='DESELECT')
		for ob in chunk:
			ob.select_set(True)
		bpy.context.view_layer.objects.active = chunk[0]
		fn = os.path.join(OUT, "konoha_v2__%s_%d.fbx" % (g, fi))
		bpy.ops.export_scene.fbx(filepath=fn, use_selection=True, object_types={'MESH'}, apply_scale_options='FBX_SCALE_UNITS',
		                         add_leaf_bones=False, bake_anim=False, mesh_smooth_type='FACE', path_mode='STRIP')
		manifest["groups"]["%s_%d" % (g, fi)] = {"parts": len(chunk), "tris": sum(tris_of(o) for o in chunk), "bytes": os.path.getsize(fn)}
# the materials: his textured ones name their maps; the plain ones (KN_uni_*) their colour
mats = {}
for m in bpy.data.materials:
	if not m.name.startswith("KN_"):
		continue
	k = mat_key(m)
	b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None) if m.use_nodes else None
	col = [1, 1, 1]; rough = .7
	if b:
		c = b.inputs["Base Color"].default_value
		col = [round((x * 12.92 if x <= .0031308 else 1.055 * x ** (1 / 2.4) - .055) * 255) for x in c[:3]]
		rough = round(b.inputs["Roughness"].default_value, 2)
	mats[k] = {"rgb": col, "rough": rough, "textured": not k.startswith("uni_")}
manifest["materials"] = mats
json.dump(manifest, open(os.path.join(OUT, "manifest.json"), "w"))
print("GROUPS", json.dumps(manifest["groups"], indent=0))
print("templates", len(manifest["templates"]), "placements", len(manifest["placements"]), "houses", len(manifest["houses"]))
