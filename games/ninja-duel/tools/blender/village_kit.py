# (22/12, DEC-064, VILLAGE-001; François 00 h 52 « ajoute », the three places)
# The kit of the first wave's three places, from the silhouettes François saw
# (village_silhouettes.py), at the game's size: one mesh per piece, grouped
# by what stops a body (Shared/DistrictKit: a body-box block, a meshed roof,
# cloth walked through), coloured through ONE shared palette image (each face
# mapped to its colour's cell), exported as one FBX per place.
#
#   blender -b --factory-startup --python village_kit.py -- <out dir>
# Writes <out>/kit__Hospital.fbx, kit__Academy.fbx, kit__Gate.fbx, palette.png
# and pieces.json: per piece, its bounding-box centre in Blender units (= studs)
# and its size, for the placement in DistrictKit (Roblox = (-bx, bz, by)).
import bpy, bmesh, os, sys, json, math, re, importlib.util
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("village_silhouettes", os.path.join(HERE, "village_silhouettes.py"))
VS = importlib.util.module_from_spec(spec); spec.loader.exec_module(VS)

# the places at the game's size (studs): the village is 1.95 x its plan, the
# silhouettes were drawn at about half of that
SCALE = {"Hospital": 1.3, "Academy": 1.2, "Gate": 2.0}
# piece -> (place, name prefixes, solid, wall)
PIECES = {
	"Hosp_Body":    ("Hospital", ["h.walls", "h.band", "h.win", "h.door"], "box", True),
	"Hosp_Porch":   ("Hospital", ["h.porch", "h.canpost"], "mesh", False),
	"Hosp_Balconies": ("Hospital", ["h.balc", "h.rail", "h.railcap"], "mesh", False),
	"Hosp_Roof":    ("Hospital", ["h.deck", "h.parapet", "h.coping", "h.hut", "h.hutroof", "h.glassbase", "h.glass", "h.glassrib"], "mesh", False),
	"Hosp_Tanks":   ("Hospital", ["h.leg", "h.tank", "h.tankband", "h.tankcap"], "mesh", False),
	"Hosp_Sheets":  ("Hospital", ["h.post", "h.line", "h.sheet"], "none", False),
	"Hosp_Street":  ("Hospital", ["h.drape", "h.lcord", "h.lantern"], "none", False),
	"Acad_Body":    ("Academy", ["a.plinth", "a.walls", "a.floor", "a.post", "a.win", "a.door"], "box", True),
	"Acad_Step":    ("Academy", ["a.step"], "box", False),
	"Acad_Roof":    ("Academy", ["a.roof"], "mesh", False),
	"Acad_Yard":    ("Academy", ["a.yard"], "box", False),
	"Acad_Belfry":  ("Academy", ["a.bpost", "a.bdeck", "a.broof", "a.bell", "a.rope"], "mesh", False),
	"Acad_YardWall": ("Academy", ["a.yardwall"], "mesh", True),
	"Acad_Targets": ("Academy", ["a.tboard", "a.tcap", "a.target"], "mesh", False),
	"Acad_Posts":   ("Academy", ["a.tpost"], "mesh", False),
	"Gate_Pillars": ("Gate", ["g.base", "g.pillar"], "mesh", True),
	"Gate_Beam":    ("Gate", ["g.beam", "g.tie"], "mesh", False),
	"Gate_Lanterns": ("Gate", ["g.cord", "g.lantern", "g.lcap"], "none", False),
}
BUILD = {"Hospital": VS.hospital, "Academy": VS.academy, "Gate": VS.gate}

CELL = 32; GRID = 8   # a 256 x 256 palette, 64 colours


def rgb_of(mat):
	m = re.search(r"_(\d+)_(\d+)_(\d+)$", mat.name)
	return tuple(int(x) for x in m.groups()) if m else (200, 200, 200)


def stem(name):
	return name.split(".")[0] + "." + name.split(".")[1] if "." in name else name


def prefix_of(ob):
	# "h.walls.003" -> "h.walls"
	parts = ob.name.split(".")
	return parts[0] + "." + parts[1]


def main(out):
	os.makedirs(out, exist_ok=True)
	scn = bpy.context.scene
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o, do_unlink=True)
	palette = {}   # rgb -> cell index
	pieces_out = {}
	for place, fn in BUILD.items():
		VS.COLLECT = bpy.data.collections.new(place); scn.collection.children.link(VS.COLLECT)
		fn()
		s = SCALE[place]
		obs = list(VS.COLLECT.objects)
		bpy.context.view_layer.update()
		# apply modifiers (the sheets' thickness) and transforms, scale to the game
		for ob in obs:
			bpy.context.view_layer.objects.active = ob
			for mod in list(ob.modifiers):
				bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
				bpy.ops.object.modifier_apply(modifier=mod.name)
			ob.data.transform(ob.matrix_world); ob.matrix_world = Matrix.Identity(4)
			ob.data.transform(Matrix.Scale(s, 4))
		groups = {}
		for ob in obs:
			p = prefix_of(ob)
			for piece, (pl, prefixes, solid, wall) in PIECES.items():
				if pl == place and p in prefixes:
					groups.setdefault(piece, []).append(ob)
		keep = []
		for piece, members in groups.items():
			# one mesh: join, faces UV'd into their colour's palette cell
			bm = bmesh.new()
			for ob in members:
				col = rgb_of(ob.data.materials[0]) if ob.data.materials else (200, 200, 200)
				if col not in palette:
					palette[col] = len(palette)
				idx = palette[col]
				tmp = bmesh.new(); tmp.from_mesh(ob.data)
				uv = tmp.loops.layers.uv.verify()
				cx, cy = (idx % GRID + .5) / GRID, 1 - (idx // GRID + .5) / GRID
				for f in tmp.faces:
					for l in f.loops:
						l[uv].uv = (cx, cy)
				me_tmp = bpy.data.meshes.new("tmp"); tmp.to_mesh(me_tmp); tmp.free()
				bm.from_mesh(me_tmp); bpy.data.meshes.remove(me_tmp)
			me = bpy.data.meshes.new(piece); bm.to_mesh(me); bm.free()
			ob = bpy.data.objects.new(piece, me); scn.collection.objects.link(ob)
			bb = [Vector(v.co) for v in me.vertices]
			lo = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb)))
			hi = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
			c = (lo + hi) / 2
			me.transform(Matrix.Translation(-c))   # the piece's centre at its origin, as Roblox will put it
			for p in me.polygons:
				p.use_smooth = False
			_, _, solid, wall = PIECES[piece]
			pieces_out[piece] = {"place": place, "centre": [round(x, 3) for x in c], "size": [round(x, 3) for x in (hi - lo)],
			                     "solid": solid, "wall": wall, "tris": sum(len(p.vertices) - 2 for p in me.polygons)}
			keep.append(ob)
		for ob in obs:
			bpy.data.objects.remove(ob, do_unlink=True)
		# the material: one image for every piece
		mat = bpy.data.materials.get("kit_palette") or bpy.data.materials.new("kit_palette")
		mat.use_nodes = True
		for ob in keep:
			ob.data.materials.append(mat)
		pieces_out.setdefault("_places", {})[place] = [o.name for o in keep]
		VS.COLLECT.hide_render = True
	# the palette image
	img = bpy.data.images.new("palette", CELL * GRID, CELL * GRID, alpha=False)
	px = [0.0] * (CELL * GRID * CELL * GRID * 4)
	for col, idx in palette.items():
		gx, gy = idx % GRID, GRID - 1 - idx // GRID
		for y in range(gy * CELL, gy * CELL + CELL):
			for x in range(gx * CELL, gx * CELL + CELL):
				i = (y * CELL * GRID + x) * 4
				px[i:i + 4] = [col[0] / 255, col[1] / 255, col[2] / 255, 1]
	img.pixels = px
	img.filepath_raw = os.path.join(out, "palette.png"); img.file_format = 'PNG'; img.save()
	mat = bpy.data.materials["kit_palette"]; nt = mat.node_tree
	tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img; tex.interpolation = 'Closest'
	bsdf = nt.nodes.get("Principled BSDF")
	if bsdf:
		nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
	# one FBX per place
	for place in BUILD:
		bpy.ops.object.select_all(action='DESELECT')
		for name in pieces_out["_places"][place]:
			bpy.data.objects[name].select_set(True)
		bpy.ops.export_scene.fbx(filepath=os.path.join(out, "kit__%s.fbx" % place), use_selection=True, object_types={'MESH'},
		                         path_mode='COPY', embed_textures=True, apply_scale_options='FBX_SCALE_UNITS',
		                         add_leaf_bones=False, bake_anim=False, use_mesh_modifiers=True)
	pieces_out["_palette"] = {"%d,%d,%d" % c: i for c, i in palette.items()}
	json.dump(pieces_out, open(os.path.join(out, "pieces.json"), "w"), indent=1)
	return pieces_out


if __name__ == "__main__" and "--" in sys.argv:
	main(sys.argv[sys.argv.index("--") + 1])
