# (22/12, DEC-065; François « passe par blender ») The village's little moving
# things (Client/KonohaLifeFX: paper bunting, laundry, the shop banners, their
# ropes) drawn in Blender instead of being boxes made in code. Each is a small
# mesh at its size in the game, white, shaded by ONE grey image (a fold, a hem,
# a seam), so that the game tints it with its own colour (SpecialMesh
# VertexColor) and keeps its sway.
#
#   blender -b --factory-startup --python village_life.py -- <out dir>
# Writes <out>/life__Village.fbx, life_shade.png, life.json (each mesh's size).
# Roblox (x, y, z) = (-bx, bz, by): a piece's width along the rope is Blender Y,
# its height Blender Z, its thickness Blender X.
import bpy, bmesh, os, sys, json, math
from mathutils import Vector

CELL = 64; GRID = 4   # a 256 x 256 grey image: 16 cells


def cell_uv(idx, u, v):
	"""(u, v) in 0..1 inside cell idx -> the image's UV."""
	gx, gy = idx % GRID, idx // GRID
	m = .06
	return ((gx + m + u * (1 - 2 * m)) / GRID, 1 - (gy + m + (1 - v) * (1 - 2 * m)) / GRID)


def sheet(name, outline, cell, thick=.03, wave=0.0, cols=10, rows=8):
	"""A thin cloth from a 2D outline function: outline(u, v) -> (y, z) or None, u/v in 0..1;
	a gentle wave in X. Both faces, UVs in its cell."""
	bm = bmesh.new(); uv = bm.loops.layers.uv.verify()
	grid = {}
	for j in range(rows + 1):
		for i in range(cols + 1):
			u, v = i / cols, j / rows
			p = outline(u, v)
			if p is None:
				continue
			y, z = p
			x = wave * math.sin(u * math.pi * 2.2 + v) * (1 - v * .3)
			grid[(i, j)] = (bm.verts.new((x - thick / 2, y, z)), bm.verts.new((x + thick / 2, y, z)), u, v)
	for j in range(rows):
		for i in range(cols):
			q = [grid.get(k) for k in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))]
			q = [a for a in q if a]
			if len(q) < 3:
				continue
			for side in (0, 1):
				vs = [a[side] for a in q]
				if side == 1:
					vs = vs[::-1]; qq = q[::-1]
				else:
					qq = q
				try:
					f = bm.faces.new(vs)
				except ValueError:
					continue
				for l, a in zip(f.loops, qq):
					l[uv].uv = cell_uv(cell, a[2], a[3])
	me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
	for p in me.polygons:
		p.use_smooth = True
	return ob


def rope(name, cell):
	"""A rope 1 stud long along Blender Y (the game stretches it), a little twisted."""
	bm = bmesh.new(); uv = bm.loops.layers.uv.verify()
	seg, n, r = 6, 6, .045
	rings = []
	for j in range(n + 1):
		y = j / n - .5
		rings.append([bm.verts.new((r * math.cos(a), y, r * math.sin(a))) for a in [k / seg * 2 * math.pi + j * .5 for k in range(seg)]])
	for j in range(n):
		for k in range(seg):
			f = bm.faces.new((rings[j][k], rings[j][(k + 1) % seg], rings[j + 1][(k + 1) % seg], rings[j + 1][k]))
			for l, (u, v) in zip(f.loops, ((k / seg, j / n), ((k + 1) / seg, j / n), ((k + 1) / seg, (j + 1) / n), (k / seg, (j + 1) / n))):
				l[uv].uv = cell_uv(cell, u, v)
	me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
	for p in me.polygons:
		p.use_smooth = True
	return ob


# ------------------------------------------------------------------ the pieces (sizes as in KonohaLifeFX)
def flag(u, v):        # a paper pennant: top edge 0.9 wide, point 1.1 below
	w = .9 * (1 - v)
	return ((u - .5) * w, .55 - v * 1.1)


def shirt(u, v):       # a shirt hung by its shoulders: body 1.0 wide, sleeves out at the top, 1.6 tall
	y = (u - .5) * (1.3 if v < .32 else 1.0)
	return (y, .8 - v * 1.6)


def towel(u, v):       # a towel folded over the line: 1.3 wide, 1.1 tall, a slight fold
	return ((u - .5) * 1.3, .55 - v * 1.1)


def banner(u, v):      # a shop banner on its bar: 1.5 wide, 5.6 tall
	return ((u - .5) * 1.5, 2.8 - v * 5.6)


PIECES = {"LifeFlag": (flag, 0, .04), "LifeShirt": (shirt, 1, .06), "LifeTowel": (towel, 2, .05), "LifeBanner": (banner, 3, .06)}


def shade_image(out):
	"""White cells with grey painted shading: paper crease, shirt folds and hem, towel fold, banner hems."""
	W = CELL * GRID
	px = [1.0] * (W * W * 4)

	def put(x, y, g):
		i = (y * W + x) * 4
		px[i] = px[i + 1] = px[i + 2] = g

	for idx in range(GRID * GRID):
		gx, gy = idx % GRID, GRID - 1 - idx // GRID
		for yy in range(CELL):
			for xx in range(CELL):
				u, v = xx / (CELL - 1), 1 - yy / (CELL - 1)    # v: 0 at the top of the piece
				g = 1.0
				if idx == 0:      # paper: a crease down the middle, the edge a touch darker
					g -= .10 * max(0, 1 - abs(u - .5) * 30) + .06 * (v > .9)
				elif idx == 1:    # shirt: two soft folds, the collar and hem lines
					g -= .12 * (math.sin(u * math.pi * 3) ** 8) * v + .14 * (v < .05) + .10 * (v > .94)
				elif idx == 2:    # towel: the fold over the line, a striped hem
					g -= .16 * (v < .08) + .10 * (.86 < v < .92)
				elif idx == 3:    # banner: hems at the top and bottom, a seam at each side
					g -= .14 * (v < .04 or v > .96) + .08 * (u < .05 or u > .95)
				elif idx == 4:    # rope: twisted strands
					g = .55 + .18 * math.sin((u * 6 + v * 8) * math.pi)
				put(gx * CELL + xx, gy * CELL + yy, max(0, min(1, g)))
	img = bpy.data.images.new("life_shade", W, W, alpha=False)
	img.pixels = px
	img.filepath_raw = os.path.join(out, "life_shade.png"); img.file_format = 'PNG'; img.save()
	return img


def main(out):
	os.makedirs(out, exist_ok=True)
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o, do_unlink=True)
	img = shade_image(out)
	mat = bpy.data.materials.new("life_shade"); mat.use_nodes = True; nt = mat.node_tree
	tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = img
	nt.links.new(tex.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"])
	obs = []
	for name, (fn, cell, wave) in PIECES.items():
		obs.append(sheet(name, fn, cell, wave=wave))
	obs.append(rope("LifeRope", 4))
	info = {}
	for ob in obs:
		ob.data.materials.append(mat)
		vs = [v.co for v in ob.data.vertices]
		lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
		hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
		c = (lo + hi) / 2
		ob.data.transform(__import__("mathutils").Matrix.Translation(-c))
		d = hi - lo
		info[ob.name] = {"size_roblox": [round(d.x, 3), round(d.z, 3), round(d.y, 3)], "centre_offset": [round(x, 3) for x in c],
		                 "tris": sum(len(p.vertices) - 2 for p in ob.data.polygons)}
	bpy.ops.object.select_all(action='DESELECT')
	for ob in obs:
		ob.select_set(True)
	bpy.ops.export_scene.fbx(filepath=os.path.join(out, "life__Village.fbx"), use_selection=True, object_types={'MESH'},
	                         path_mode='COPY', embed_textures=True, apply_scale_options='FBX_SCALE_UNITS',
	                         add_leaf_bones=False, bake_anim=False, use_mesh_modifiers=True)
	json.dump(info, open(os.path.join(out, "life.json"), "w"), indent=1)
	return info


if __name__ == "__main__" and "--" in sys.argv:
	main(sys.argv[sys.argv.index("--") + 1])
