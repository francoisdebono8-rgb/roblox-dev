# (22/12, 19 h 18, François: « les rendus font encore générés par IA et pas construits comme des vrais
# modèles Blender… pars de cette maquette pour aller vers un vrai Konoha reconnaissable ») District A, the
# great avenue from the gate (KK1 #1 → #20 ramen, #35 flowers, #29 sweets, #28 dango): every building
# modelled one by one, as a Blender artist builds them, after the work's street backgrounds (studied
# 22/12, docs/reports/village/konoha-quartiers-2026-12-22/README.md):
#   - narrow sandy street, the facades flush on it, 2 to 4 storeys, no two alike;
#   - plaster in muted sand, olive, pale green and cream over dark timber; rounded corners and round
#     bays; flat roofs with low eaves, corrugated lean-to awnings on brackets, water tanks, pipes;
#   - wooden ground floors: sliding lattice doors, noren, counters, blank signboards (no lettering);
#   - wires on wooden poles across the street, red paper lanterns, a cloth banner over the entrance.
# Real geometry: bevelled edges, windows cut into the walls (boolean) with frames, sills and shutters,
# modelled corrugation and tile rows, rafters under the eaves.
#   python3 konoha_avenue.py <out dir> <view> [w h samples]
import bpy, bmesh, math, random, os, sys
from mathutils import Vector, Matrix

R = random.Random(64)
STREET_W = 30.0          # facade to facade (studs = Blender units, the game's scale)
LEVEL = 11.0
COLL = None


def lin(c):
	return tuple(((v / 255) / 12.92 if v / 255 <= .04045 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c)


# ------------------------------------------------------------------------------------------ materials
MATS = {}


def _nodes(m):
	m.use_nodes = True
	nt = m.node_tree
	for n in list(nt.nodes):
		nt.nodes.remove(n)
	return nt


def grimy(name, rgb, rough=.85, scale=3.0, grime=.35, kind="noise", bump=.2, metal=0.0):
	"""A surface that looks built and lived in: its colour, a pattern (noise, planks, corrugation),
	darker in the corners and creases (ambient occlusion), lighter on the worn edges."""
	key = (name, rgb, kind)
	if key in MATS:
		return MATS[key]
	m = bpy.data.materials.new(name)
	nt = _nodes(m)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	b = nt.nodes.new("ShaderNodeBsdfPrincipled")
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = metal
	tc = nt.nodes.new("ShaderNodeTexCoord")
	base = nt.nodes.new("ShaderNodeRGB"); base.outputs[0].default_value = (*lin(rgb), 1)
	if kind == "planks":
		tx = nt.nodes.new("ShaderNodeTexWave"); tx.wave_type = 'BANDS'; tx.bands_direction = 'Z'
		tx.inputs["Scale"].default_value = scale; tx.inputs["Distortion"].default_value = 3; tx.inputs["Detail"].default_value = 3
	elif kind == "brick":
		tx = nt.nodes.new("ShaderNodeTexBrick"); tx.inputs["Scale"].default_value = scale
		tx.inputs["Mortar Size"].default_value = .02
	else:
		tx = nt.nodes.new("ShaderNodeTexNoise"); tx.inputs["Scale"].default_value = scale; tx.inputs["Detail"].default_value = 8
	nt.links.new(tc.outputs["Object"], tx.inputs["Vector"])
	fac = tx.outputs["Fac"] if "Fac" in tx.outputs else tx.outputs[0]
	rng = nt.nodes.new("ShaderNodeMapRange"); rng.inputs["To Min"].default_value = .78; rng.inputs["To Max"].default_value = 1.12
	nt.links.new(fac, rng.inputs["Value"])
	mul = nt.nodes.new("ShaderNodeMix"); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'; mul.inputs["Factor"].default_value = 1
	nt.links.new(base.outputs[0], mul.inputs["A"]); nt.links.new(rng.outputs["Result"], mul.inputs["B"])
	ao = nt.nodes.new("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = 2.5
	aor = nt.nodes.new("ShaderNodeMapRange"); aor.inputs["To Min"].default_value = 1 - grime; aor.inputs["To Max"].default_value = 1
	nt.links.new(ao.outputs["AO"], aor.inputs["Value"])
	mul2 = nt.nodes.new("ShaderNodeMix"); mul2.data_type = 'RGBA'; mul2.blend_type = 'MULTIPLY'; mul2.inputs["Factor"].default_value = 1
	nt.links.new(mul.outputs["Result"], mul2.inputs["A"]); nt.links.new(aor.outputs["Result"], mul2.inputs["B"])
	nt.links.new(mul2.outputs["Result"], b.inputs["Base Color"])
	bp = nt.nodes.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump
	nt.links.new(fac, bp.inputs["Height"]); nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
	nt.links.new(b.outputs[0], out.inputs["Surface"])
	m["role"] = name
	MATS[key] = m
	return m


def glow(rgb, strength=4.0):
	key = ("glow", rgb)
	if key in MATS:
		return MATS[key]
	m = bpy.data.materials.new("lamp")
	nt = _nodes(m)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Color"].default_value = (*lin(rgb), 1); e.inputs["Strength"].default_value = strength
	d = nt.nodes.new("ShaderNodeBsdfPrincipled"); d.inputs["Base Color"].default_value = (*lin(rgb), 1)
	mx = nt.nodes.new("ShaderNodeMixShader"); mx.inputs[0].default_value = .55
	nt.links.new(d.outputs[0], mx.inputs[1]); nt.links.new(e.outputs[0], mx.inputs[2])
	nt.links.new(mx.outputs[0], out.inputs["Surface"])
	m["role"] = "lamp"
	MATS[key] = m
	return m


def glass():
	key = ("glass",)
	if key in MATS:
		return MATS[key]
	m = bpy.data.materials.new("glass")
	nt = _nodes(m)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	b = nt.nodes.new("ShaderNodeBsdfPrincipled"); b.inputs["Base Color"].default_value = (*lin((40, 52, 56)), 1)
	b.inputs["Roughness"].default_value = .12
	nt.links.new(b.outputs[0], out.inputs["Surface"])
	m["role"] = "glass"
	MATS[key] = m
	return m


PLASTER = [(214, 196, 158), (190, 186, 140), (200, 210, 176), (226, 214, 186), (176, 170, 128), (206, 184, 150), (186, 196, 180)]
WOOD_D, WOOD_L = (92, 64, 44), (142, 104, 70)
ROOF_CORR = [(98, 112, 82), (120, 92, 66), (84, 96, 100), (132, 112, 74)]
BG_WALL, BG_ROOF = None, None   # the background's colours (None: the street's own)
CLOTH = [(44, 58, 98), (150, 40, 36), (60, 96, 80), (196, 150, 70)]


def M_plaster(c): return grimy("wall", c, scale=2.2, grime=.45, bump=.25)
def M_wood(c=WOOD_D): return grimy("wood", c, kind="planks", scale=1.6, grime=.4, bump=.35)
def M_roof(c): return grimy("roof", c, rough=.6, scale=6, grime=.5, bump=.1, metal=.25)
def M_tile(c=(96, 98, 104)): return grimy("tile", c, rough=.55, scale=5, grime=.5, bump=.2)
def M_stone(c=(150, 144, 132)): return grimy("stone", c, kind="brick", scale=1.2, grime=.5, bump=.4)
def M_cloth(c): return grimy("cloth", c, rough=.95, scale=12, grime=.25, bump=.05)
def M_metal(c=(150, 150, 146)): return grimy("metal", c, rough=.5, scale=4, grime=.5, metal=.6)
def M_ground(): return grimy("ground", (196, 172, 128), rough=.98, scale=.08, grime=.25, bump=.3)
def M_leaf(c=(78, 118, 60)): return grimy("leaf", c, rough=.8, scale=4, grime=.4, bump=.5)


# ------------------------------------------------------------------------------------------- geometry
def link(ob):
	COLL.objects.link(ob)
	return ob


def mesh_obj(name, bm, mat):
	me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new(name, me); link(ob)
	ob.data.materials.append(mat)
	return ob


def bevel(ob, w=.15, seg=2):
	md = ob.modifiers.new("bevel", 'BEVEL'); md.width = w; md.segments = seg; md.limit_method = 'ANGLE'
	return ob


def box(name, c, s, mat, bev=.12, rot=0.0):
	bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
	bm.transform(Matrix.Diagonal((s[0], s[1], s[2], 1)))
	ob = mesh_obj(name, bm, mat)
	ob.matrix_world = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z')
	if bev:
		bevel(ob, min(bev, min(s) * .3))
	return ob


def cyl(name, c, r, h, mat, seg=24, r2=None, bev=.1):
	bm = bmesh.new()
	bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
	ob = mesh_obj(name, bm, mat)
	ob.location = c
	for p in ob.data.polygons:
		p.use_smooth = True
	if bev:
		bevel(ob, bev)
	return ob


def rounded_block(name, c, w, d, h, r, mat, seg=6):
	"""A block with rounded vertical corners (radius r): the work's plaster houses."""
	bm = bmesh.new()
	pts = []
	for cx, cy, a0 in ((w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90), (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)):
		for k in range(seg + 1):
			a = math.radians(a0 + 90 * k / seg)
			pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
	bot = [bm.verts.new((x, y, 0)) for x, y in pts]
	top = [bm.verts.new((x, y, h)) for x, y in pts]
	n = len(pts)
	for i in range(n):
		j = (i + 1) % n
		bm.faces.new((bot[i], bot[j], top[j], top[i]))
	bm.faces.new(top); bm.faces.new(list(reversed(bot)))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	ob = mesh_obj(name, bm, mat)
	ob.location = c
	for p in ob.data.polygons:
		p.use_smooth = abs(p.normal.z) < .5
	return ob


def cut(target, cutters):
	"""Windows and doors cut into a wall (boolean), the cutters removed after."""
	for k in cutters:
		md = target.modifiers.new("cut", 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = k; md.solver = 'EXACT'
		k.hide_render = True; k.hide_viewport = True
	return target


def window(pfx, at, normal, w, h, frame_mat, shutters=None, sill=True, lattice=False):
	"""A window on a wall facing `normal` (unit, horizontal) at `at` (its centre on the wall face): the
	opening's cutter, a glass pane set 0.5 in, a frame, a sill; shutters or a lattice now and then."""
	n = Vector(normal); t = Vector((-n.y, n.x, 0))
	ang = math.atan2(n.y, n.x)
	parts = []
	cutter = box(pfx + "_cut", Vector(at), (2.0, w, h), M_metal(), bev=0, rot=ang)
	g = box(pfx + "_glass", Vector(at) - n * .55, (.1, w, h), glass(), bev=0, rot=ang)
	parts.append(g)
	for dz, hh in ((h / 2 + .2, .4), (-h / 2 - .2, .4)):
		parts.append(box(pfx + "_fr", Vector(at) + n * .05 + Vector((0, 0, dz)), (.35, w + .8, hh), frame_mat, bev=.05, rot=ang))
	for dt in (-1, 1):
		parts.append(box(pfx + "_fr", Vector(at) + n * .05 + t * dt * (w / 2 + .2), (.35, .4, h), frame_mat, bev=.05, rot=ang))
	parts.append(box(pfx + "_fr", Vector(at) - n * .4, (.12, .18, h), frame_mat, bev=0, rot=ang))
	if sill:
		parts.append(box(pfx + "_sill", Vector(at) + n * .35 + Vector((0, 0, -h / 2 - .45)), (.8, w + 1.2, .3), frame_mat, bev=.05, rot=ang))
	if lattice:
		for k in range(1, 4):
			parts.append(box(pfx + "_lat", Vector(at) - n * .45 + t * (-w / 2 + k * w / 4), (.1, .12, h), frame_mat, bev=0, rot=ang))
		parts.append(box(pfx + "_lat", Vector(at) - n * .45, (.1, w, .12), frame_mat, bev=0, rot=ang))
	if shutters:
		for dt in (-1, 1):
			parts.append(box(pfx + "_sh", Vector(at) + n * .25 + t * dt * (w / 2 + .9 + w / 4), (.2, w / 2, h + .3), shutters, bev=.04, rot=ang))
	return cutter, parts


def corrugated(name, c, w, d, slope, mat, ribs=None, rot=0.0):
	"""A lean-to sheet roof: modelled ribs across its width, sloping `slope` studs down its depth."""
	ribs = ribs or max(6, int(w / .9))
	bm = bmesh.new()
	rows = []
	for i in range(ribs * 2 + 1):
		x = -w / 2 + w * i / (ribs * 2)
		z = .18 * (i % 2)
		rows.append((bm.verts.new((x, -d / 2, z - slope / 2)), bm.verts.new((x, d / 2, z + slope / 2))))
	for i in range(len(rows) - 1):
		a, b2 = rows[i], rows[i + 1]
		bm.faces.new((a[0], b2[0], b2[1], a[1]))
	ob = mesh_obj(name, bm, mat)
	sol = ob.modifiers.new("t", 'SOLIDIFY'); sol.thickness = .12
	ob.matrix_world = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z')
	return ob


def tiled_gable(name, c, w, d, h, over, mat, rot=0.0):
	"""A gable roof of kawara tile rows (modelled half-round ridges down the slopes) on a ridge along X."""
	objs = []
	W, D = w / 2 + over, d / 2 + over
	slope = math.atan2(h, D)
	L = math.hypot(D, h)
	for side in (-1, 1):
		base = box(name + "_deck", Vector((0, side * D / 2, h / 2)), (W * 2, L, .35), mat, bev=.05)
		base.matrix_world = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Translation((0, side * D / 2, h / 2)) @ Matrix.Rotation(-side * slope, 4, 'X')
		objs.append(base)
		n = int(W * 2 / 1.1)
		for i in range(n):
			x = -W + (i + .5) * W * 2 / n
			rib = cyl(name + "_tile", (0, 0, 0), .32, L, mat, seg=8, bev=0)
			rib.matrix_world = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Translation((x, side * D / 2, h / 2 + .2)) @ Matrix.Rotation(-side * slope, 4, 'X') @ Matrix.Rotation(math.pi / 2, 4, 'X')
			objs.append(rib)
	ridge = cyl(name + "_ridge", (0, 0, 0), .55, W * 2 + .4, mat, seg=10, bev=0)
	ridge.matrix_world = Matrix.Translation(c) @ Matrix.Rotation(rot, 4, 'Z') @ Matrix.Translation((0, 0, h + .3)) @ Matrix.Rotation(math.pi / 2, 4, 'Y')
	objs.append(ridge)
	return objs


def placed(objs, m):
	"""Move a building built at the origin (its front to -Y) to its lot."""
	# (matrix_basis, not matrix_world: an object given only a .location has a stale matrix_world
	# until the scene updates, and the building's drums and domes were dropped to the ground)
	for o in objs:
		o.matrix_basis = m @ o.matrix_basis
	return objs


# ------------------------------------------------------------------------------------------ buildings
# Each building is built at the origin, front to -Y on y = -d/2, ground at z = 0. Every one is its own.
def shophouse(p, w, d, levels, wall, roof, cloth, rounded=0.0, bay=False, sign=True, balcony=False):
	o = []
	H = levels * LEVEL
	wm = M_plaster(wall)
	# the ground floor: dark timber front, recessed
	o.append(box(p + "_gf", Vector((0, .6, LEVEL / 2)), (w - .4, d - 1.2, LEVEL), M_wood(WOOD_D)))
	# the plaster storeys above, a little over the street
	if rounded > 0:
		body = rounded_block(p + "_body", Vector((0, 0, LEVEL)), w, d, H - LEVEL, rounded, wm)
	else:
		body = box(p + "_body", Vector((0, 0, LEVEL + (H - LEVEL) / 2)), (w, d, H - LEVEL), wm, bev=.25)
	cutters = []
	for k in range(1, levels):
		z = k * LEVEL + 5.8
		n = max(2, int(w / 7))
		for i in range(n):
			x = -w / 2 + (i + .5) * w / n
			if bay and k == levels - 1 and i == n // 2:
				continue
			kc, parts = window(p + "_w", (x, -d / 2, z), (0, -1, 0), 3.2 if i % 2 else 4.2, 4.6, M_wood(WOOD_D),
			                   shutters=M_wood((70, 90, 70)) if (i + k) % 3 == 0 else None, lattice=(i + k) % 4 == 1)
			cutters.append(kc); o += parts
		o.append(box(p + "_beam", Vector((0, -d / 2 - .15, k * LEVEL + .2)), (w + .4, .6, .7), M_wood(WOOD_D), bev=.08))
	cut(body, cutters)
	o.append(body)
	o += cutters      # (hidden: moved with the building, so the holes stay where they were cut)
	# a round bay on the top storey
	if bay:
		z0 = (levels - 1) * LEVEL + 1
		o.append(cyl(p + "_bay", (0, -d / 2 - .8, z0 + LEVEL / 2 - .5), 3.4, LEVEL - 2.5, wm, seg=20))
		o.append(cyl(p + "_baycap", (0, -d / 2 - .8, z0 + LEVEL - 2.9), 3.9, .6, M_wood(WOOD_D), seg=20))
		o.append(cyl(p + "_baybase", (0, -d / 2 - .8, z0 - .55), 3.9, .6, M_wood(WOOD_D), seg=20))
		for a in (-55, -90, -125):
			g = box(p + "_bayglass", Vector((0, 0, 0)), (.1, 1.8, 3.6), glass(), bev=0)
			ar = math.radians(a)
			g.matrix_world = Matrix.Translation((3.42 * math.cos(ar), -d / 2 - .8 + 3.42 * math.sin(ar), z0 + 4.2)) @ Matrix.Rotation(ar, 4, 'Z')
			o.append(g)
	# the shop: sliding lattice doors, a counter, noren, the awning on brackets, a blank signboard
	front = -d / 2 + .6
	for i in range(4):
		x = -w / 2 + 2 + i * (w - 4) / 4 + (w - 4) / 8
		o.append(box(p + "_door", Vector((x, front - .25, 4.3)), ((w - 4) / 4 - .3, .25, 8.2), M_wood(WOOD_L), bev=.05))
		for k in range(1, 4):
			o.append(box(p + "_dlat", Vector((x, front - .42, 1.5 + k * 2)), ((w - 4) / 4 - .5, .1, .14), M_wood(WOOD_D), bev=0))
		o.append(box(p + "_dpane", Vector((x, front - .36, 5.4)), ((w - 4) / 4 - 1.4, .08, 4.2), M_cloth((238, 230, 210)), bev=0))
	for i in range(5):
		o.append(box(p + "_noren", Vector((-w / 2 + 2.2 + i * (w - 4.4) / 4.6 + (w - 4.4) / 9.2, front - 1.0, 7.4)), ((w - 4.4) / 5 - .25, .12, 2.6), M_cloth(cloth), bev=0))
	o.append(box(p + "_norenbar", Vector((0, front - 1.0, 8.8)), (w - 3, .25, .25), M_wood(WOOD_D), bev=0))
	o.append(corrugated(p + "_awning", Vector((0, -d / 2 - 2.4, LEVEL - .6)), w + .6, 5.4, 1.6, M_roof(roof)))
	for x in (-w / 2 + 1.2, w / 2 - 1.2, 0):
		br = box(p + "_bracket", Vector((x, -d / 2 - 1.6, LEVEL - 2)), (.4, 3.4, .4), M_wood(WOOD_D), bev=.05)
		br.matrix_world = Matrix.Translation((x, -d / 2 - 1.4, LEVEL - 2.2)) @ Matrix.Rotation(math.radians(-30), 4, 'X')
		o.append(br)
	if sign:
		sx = w / 2 - 2.2
		o.append(box(p + "_sign", Vector((sx, -d / 2 - 1.2, LEVEL + 5.5)), (1.0, 2.8, 8.5), M_wood((120, 70, 44)), bev=.1))
		o.append(box(p + "_signface", Vector((sx - .55, -d / 2 - 1.2, LEVEL + 5.5)), (.1, 2.2, 7.6), M_cloth((236, 226, 200)), bev=0))
		o.append(box(p + "_signface", Vector((sx + .55, -d / 2 - 1.2, LEVEL + 5.5)), (.1, 2.2, 7.6), M_cloth((236, 226, 200)), bev=0))
		o.append(box(p + "_signarm", Vector((sx, -d / 2 - .5, LEVEL + 9.9)), (.3, 1.6, .3), M_metal(), bev=0))
	if balcony:
		z = (levels - 1) * LEVEL + .3
		o.append(box(p + "_balc", Vector((-w / 4, -d / 2 - 1.6, z)), (w / 2, 3.2, .5), M_wood(WOOD_L)))
		o.append(box(p + "_rail", Vector((-w / 4, -d / 2 - 3.1, z + 2.0)), (w / 2, .25, .3), M_wood(WOOD_D), bev=0))
		for i in range(9):
			o.append(box(p + "_bal", Vector((-w / 2 + .3 + i * (w / 2 - .6) / 8, -d / 2 - 3.1, z + 1.0)), (.2, .2, 2), M_wood(WOOD_D), bev=0))
	# the roof: a flat top, a low eave on rafters, a parapet; on it the tank, a shed, a pipe
	o.append(box(p + "_roofslab", Vector((0, 0, H + .3)), (w + 1.6, d + 1.6, .6), M_wood((110, 90, 70)), bev=.1))
	o.append(box(p + "_eave", Vector((0, -d / 2 - .6, H + .9)), (w + 2.2, 2.0, .35), M_roof(roof), bev=.05))
	for i in range(int(w / 1.6)):
		o.append(box(p + "_rafter", Vector((-w / 2 + .6 + i * 1.6, -d / 2 - .8, H)), (.3, 1.8, .35), M_wood(WOOD_D), bev=0))
	o.append(box(p + "_parapet", Vector((0, d / 2 - .3, H + 1.6)), (w, .6, 2.0), wm))
	tx, ty = R.uniform(-w / 4, w / 4), d / 4
	for sx2 in (-1, 1):
		for sy2 in (-1, 1):
			o.append(box(p + "_tleg", Vector((tx + sx2 * 1.6, ty + sy2 * 1.6, H + 2.2)), (.3, .3, 3.2), M_metal((110, 110, 106)), bev=0))
	o.append(cyl(p + "_tank", (tx, ty, H + 6.4), 2.4, 5.2, M_metal((168, 170, 162)), seg=20))
	o.append(cyl(p + "_tanklid", (tx, ty, H + 9.3), 2.5, .7, M_metal((120, 124, 118)), seg=20, r2=1.2))
	o.append(box(p + "_pipe", Vector((w / 2 - .5, -d / 2 + 1.6, H / 2)), (.45, .45, H), M_metal((120, 124, 118)), bev=0))
	o += roof_life(p, w, d, H, wm, roof, tx)
	return o


def roof_life(p, w, d, H, wm, roof, tx):
	"""What lives on a Konoha flat roof: a stair hut with its own little lean-to, a low rail round
	the street edge, a laundry line with cloths, an outdoor unit, pots, a ladder down the back."""
	o = []
	rr = random.Random(hash(p))
	hx = -tx if abs(tx) > 2 else (w / 4 if rr.random() < .5 else -w / 4)
	hw, hd = min(9.0, w * .3), 7.0
	o.append(box(p + "_hut", Vector((hx, d / 2 - hd / 2 - 1, H + 4.2)), (hw, hd, 7.6), wm, bev=.2))
	o.append(corrugated(p + "_hutroof", Vector((hx, d / 2 - hd / 2 - 1, H + 8.6)), hw + 1.6, hd + 1.6, 1.0, M_roof(roof)))
	o.append(box(p + "_hutdoor", Vector((hx, d / 2 - hd - 1.1, H + 3.6)), (2.6, .3, 5.6), M_wood(WOOD_L), bev=.05))
	for i in range(int(w / 2.2)):
		x = -w / 2 + .6 + i * 2.2
		o.append(box(p + "_rp", Vector((x, -d / 2 + .3, H + 1.9)), (.22, .22, 2.6), M_wood(WOOD_D), bev=0))
	o.append(box(p + "_rr", Vector((0, -d / 2 + .3, H + 3.1)), (w - .8, .3, .25), M_wood(WOOD_D), bev=0))
	# laundry
	y = rr.uniform(-d / 6, d / 6)
	for sx in (-1, 1):
		o.append(box(p + "_lp", Vector((sx * (w / 2 - 2), y, H + 3.4)), (.25, .25, 5.6), M_wood(WOOD_D), bev=0))
	o += wire(p + "_line", (-(w / 2 - 2), y, H + 6.0), ((w / 2 - 2), y, H + 6.0), sag=.6, r=.04, mat=M_wood((200, 200, 196)))[0]
	n = int((w - 6) / 2.6)
	for i in range(n):
		x = -(w / 2 - 3.5) + i * (w - 7) / max(1, n - 1)
		if rr.random() < .7:
			c = rr.choice([(236, 232, 220), (170, 200, 220), (220, 180, 150), (200, 210, 170), (150, 60, 50)])
			o.append(box(p + "_cloth", Vector((x, y, H + 4.6)), (1.8, .08, rr.uniform(2.0, 3.4)), M_cloth(c), bev=0))
	# outdoor unit, pots
	ax = rr.uniform(-w / 3, w / 3)
	o.append(box(p + "_ac", Vector((ax, -d / 2 + 2.6, H + 1.4)), (3.0, 1.6, 2.2), M_metal((196, 196, 188)), bev=.15))
	o.append(box(p + "_acgrill", Vector((ax + .3, -d / 2 + 1.78, H + 1.4)), (1.6, .06, 1.6), M_metal((70, 70, 70)), bev=0))
	for k in range(rr.randint(1, 3)):
		o += plant(p + "_rpl%d" % k, (rr.uniform(-w / 2 + 2, w / 2 - 2), d / 2 - 2.2, H + .6))
	# ladder down the back
	lx = w / 2 - 2.5
	for sx in (-.6, .6):
		o.append(box(p + "_lad", Vector((lx + sx, d / 2 + .4, H / 2 + 1)), (.18, .18, H + 2), M_metal((90, 90, 86)), bev=0))
	for k in range(int(H / 1.6)):
		o.append(box(p + "_rung", Vector((lx, d / 2 + .4, 1 + k * 1.6)), (1.2, .14, .14), M_metal((90, 90, 86)), bev=0))
	return o


def round_tower(p, r, levels, wall, roof):
	"""The work's round house: a drum of plaster on a stone base, ring ledges, a shallow cone roof on
	rafters, a little lantern on top; windows cut round it."""
	o = []
	H = levels * LEVEL
	wm = M_plaster(wall)
	o.append(cyl(p + "_base", (0, 0, 1.5), r + .5, 3, M_stone(), seg=32))
	body = cyl(p + "_drum", (0, 0, H / 2 + 1.5), r, H - 3, wm, seg=40, bev=0)
	cutters = []
	for k in range(levels):
		for i in range(7):
			a = i / 7 * 2 * math.pi + .3 + k * .45
			if k == 0 and abs(((math.degrees(a) - 270) + 180) % 360 - 180) < 30:
				continue
			n = (math.cos(a), math.sin(a), 0)
			kc, parts = window(p + "_w", (r * math.cos(a), r * math.sin(a), k * LEVEL + 6), n, 2.6, 4.2, M_wood(WOOD_D), sill=True)
			cutters.append(kc); o += parts
	cut(body, cutters)
	o.append(body)
	o += cutters
	for k in range(1, levels + 1):
		o.append(cyl(p + "_ledge", (0, 0, k * LEVEL + .2), r + .7, .6, M_wood(WOOD_D), seg=40))
	o.append(cyl(p + "_roof", (0, 0, H + 3), r + 3.4, 5.0, M_roof(roof), seg=40, r2=1.5))
	o.append(cyl(p + "_cap", (0, 0, H + 6), 1.8, 1.6, M_wood(WOOD_D), seg=16))
	# the door, its little roof
	o.append(box(p + "_door", Vector((0, -r - .1, 4.2)), (4.4, 1.2, 8.4), M_wood(WOOD_L)))
	o.append(corrugated(p + "_doorroof", Vector((0, -r - 1.8, 9.2)), 7.0, 3.4, 1.0, M_roof(roof)))
	return o


def wooden_house(p, w, d, levels, roof=(96, 98, 104)):
	"""A traditional two-storey timber house: dark boards, white plaster panels between posts, a tiled
	gable roof, a lower tiled skirt roof over the ground floor's front, sliding lattice doors."""
	o = []
	H = levels * LEVEL
	o.append(box(p + "_body", Vector((0, 0, H / 2)), (w, d, H), M_plaster((232, 226, 210)), bev=.1))
	# the timber frame over the plaster
	for i in range(int(w / 4) + 1):
		x = -w / 2 + i * w / int(w / 4)
		o.append(box(p + "_post", Vector((x, -d / 2 - .2, H / 2)), (.7, .5, H), M_wood(WOOD_D), bev=.05))
	for k in range(levels + 1):
		o.append(box(p + "_rail", Vector((0, -d / 2 - .25, k * LEVEL + (.3 if k == 0 else -.2))), (w + .6, .55, .7), M_wood(WOOD_D), bev=.05))
	# the lower boards of the ground floor and its lattice doors
	o.append(box(p + "_boards", Vector((0, -d / 2 - .1, 2.2)), (w - .4, .3, 4.4), M_wood(WOOD_L)))
	for i in range(3):
		x = -w / 4 + i * w / 4
		o.append(box(p + "_slide", Vector((x, -d / 2 - .4, 5.2)), (w / 4 - .6, .2, 5.6), M_cloth((238, 232, 214)), bev=0))
		for k in range(4):
			o.append(box(p + "_slat", Vector((x, -d / 2 - .55, 2.8 + k * 1.6)), (w / 4 - .6, .12, .14), M_wood(WOOD_D), bev=0))
		for k in range(3):
			o.append(box(p + "_slat", Vector((x - w / 8 + .3 + (k + 1) * (w / 4 - .6) / 4, -d / 2 - .55, 5.2)), (.12, .12, 5.6), M_wood(WOOD_D), bev=0))
	for i in range(3):
		x = -w / 3 + i * w / 3
		o.append(box(p + "_lattice", Vector((x, -d / 2 - .3, LEVEL + 5.6)), (w / 4, .3, 4), M_wood(WOOD_D), bev=.05))
		for k in range(6):
			o.append(box(p + "_lv", Vector((x - w / 8 + (k + .5) * w / 24, -d / 2 - .5, LEVEL + 5.6)), (.15, .12, 3.6), M_wood(WOOD_L), bev=0))
	o += tiled_gable(p + "_roof", Vector((0, 0, H)), w, d, 6.0, 2.4, M_tile(roof))
	o += tiled_gable(p + "_skirt", Vector((0, -d / 2 - 1.4, LEVEL - .2)), w, 0.6, 1.4, 1.2, M_tile(roof))
	return o


def ramen_stand(p, w, d):
	"""A noodle stand open on the street: a long counter, stools, a cloth front hanging under its eave,
	a small tiled roof, the kitchen behind, a red lantern. Our own, no lettering."""
	o = []
	o.append(box(p + "_kitchen", Vector((0, d / 4, 5.5)), (w, d / 2, 11), M_plaster((210, 196, 164))))
	o.append(box(p + "_counter", Vector((0, -d / 2 + 4, 2.4)), (w - 2, 2.4, 4.8), M_wood(WOOD_L)))
	o.append(box(p + "_top", Vector((0, -d / 2 + 4, 4.95)), (w - 1.4, 3.2, .3), M_wood((170, 130, 90))))
	for i in range(6):
		x = -w / 2 + 2.5 + i * (w - 5) / 5
		o.append(cyl(p + "_stool", (x, -d / 2 + 1.6, 1.6), .9, 3.2, M_wood(WOOD_D), seg=12))
		o.append(cyl(p + "_seat", (x, -d / 2 + 1.6, 3.3), 1.2, .4, M_cloth((150, 40, 36)), seg=16))
	for x in (-w / 2 + .6, w / 2 - .6):
		o.append(box(p + "_post", Vector((x, -d / 2 + 2.6, 5.5)), (.8, .8, 11), M_wood(WOOD_D)))
	for i in range(7):
		o.append(box(p + "_noren", Vector((-w / 2 + 1.2 + (i + .5) * (w - 2.4) / 7, -d / 2 + 2.5, 8.6)), ((w - 2.4) / 7 - .3, .12, 3.4),
		             M_cloth((236, 230, 214) if i % 2 else (160, 44, 38)), bev=0))
	o += tiled_gable(p + "_roof", Vector((0, -1.0, 11)), w + 1, d - 2, 4.2, 2.2, M_tile((120, 60, 46)))
	o.append(cyl(p + "_lantern", (-w / 2 + 1.5, -d / 2 + 1.6, 8.0), 1.1, 2.2, glow((230, 70, 50), 2.5), seg=14))
	return o


# ------------------------------------------------------------------------------------------- street
def pole(p, at, h=24):
	o = [cyl(p, (at[0], at[1], h / 2), .5, h, M_wood((84, 66, 50)), seg=10, r2=.4)]
	o.append(box(p + "_arm", Vector((at[0], at[1], h - 1.5)), (.4, 6, .4), M_wood((84, 66, 50)), bev=0))
	for dy in (-2.5, 0, 2.5):
		o.append(cyl(p + "_ins", (at[0], at[1] + dy, h - 1.0), .2, .7, M_metal((200, 200, 196)), seg=8, bev=0))
	return o


def wire(p, a, b, sag=1.2, r=.07, mat=None):
	a, b = Vector(a), Vector(b)
	pts = []
	n = 16
	for i in range(n + 1):
		t = i / n
		q = a.lerp(b, t); q.z -= sag * 4 * t * (1 - t)
		pts.append(q)
	o = []
	for i in range(n):
		q, s = pts[i], pts[i + 1]
		dv = s - q
		ob = cyl(p, (0, 0, 0), r, dv.length, mat or M_metal((34, 34, 34)), seg=5, bev=0)
		ob.matrix_world = Matrix.Translation((q + s) / 2) @ dv.to_track_quat('Z', 'Y').to_matrix().to_4x4()
		o.append(ob)
	return o, pts


def lantern(p, at, r=.9, h=1.8, rgb=(226, 64, 46)):
	o = [cyl(p, at, r, h, glow(rgb, 2.2), seg=14)]
	o.append(cyl(p + "_cap", (at[0], at[1], at[2] + h / 2 + .15), r * .55, .3, M_wood((40, 30, 24)), seg=10, bev=0))
	o.append(cyl(p + "_cap", (at[0], at[1], at[2] - h / 2 - .15), r * .55, .3, M_wood((40, 30, 24)), seg=10, bev=0))
	return o


def barrel(p, at):
	o = [cyl(p, at, 1.3, 3.2, M_wood((120, 82, 52)), seg=16)]
	for dz in (-1, 1):
		o.append(cyl(p + "_hoop", (at[0], at[1], at[2] + dz * 1.0), 1.36, .25, M_metal((60, 60, 58)), seg=16, bev=0))
	return o


def crate(p, at, s=2.4, rot=0.0):
	return [box(p, Vector(at) + Vector((0, 0, s / 2)), (s, s, s), M_wood((150, 112, 74)), bev=.12, rot=rot)]


def plant(p, at):
	o = [cyl(p + "_pot", (at[0], at[1], at[2] + .8), 1.0, 1.6, M_stone((130, 96, 70)), seg=14, r2=.8)]
	for k in range(4):
		bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
		rr = random.Random(hash(p) + k)
		for v in bm.verts:
			v.co *= 1 + rr.uniform(-.2, .2)
		ob = mesh_obj(p + "_leaf", bm, M_leaf((70 + k * 6, 110 + k * 5, 56)))
		ob.location = (at[0] + rr.uniform(-.6, .6), at[1] + rr.uniform(-.6, .6), at[2] + 2.2 + rr.uniform(0, .9))
		ob.scale = (1.0, 1.0, .8)
		o.append(ob)
	return o


def banner_arch(p, x, width):
	"""Over the avenue's entrance: two timber posts, a beam, a long cloth banner hanging (blank)."""
	o = []
	for y in (-width / 2, width / 2):
		o.append(box(p + "_post", Vector((x, y, 11)), (1.2, 1.2, 22), M_wood((70, 52, 40))))
	o.append(box(p + "_beam", Vector((x, 0, 21.4)), (1.4, width + 4, 1.4), M_wood((70, 52, 40))))
	o.append(box(p + "_beam2", Vector((x, 0, 18.8)), (.8, width, .8), M_wood((70, 52, 40))))
	bm = bmesh.new()
	nx, nz = 24, 6
	vs = [[bm.verts.new((0, -width / 2 + 1 + i * (width - 2) / nx, 18.4 - j * 3.6 / nz)) for i in range(nx + 1)] for j in range(nz + 1)]
	for j in range(nz):
		for i in range(nx):
			bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
	for v in bm.verts:
		v.co.x += .3 * math.sin(v.co.y * .5) * (18.4 - v.co.z) / 3.6
	ob = mesh_obj(p + "_cloth", bm, M_cloth((236, 228, 206)))
	ob.location.x = x
	o.append(ob)
	for y in range(-int(width / 2) + 3, int(width / 2) - 1, 4):
		o += lantern(p + "_l", (x + .3, y, 15.6), r=.75, h=1.5)
	return o


def build_avenue():
	"""The avenue's first 240 studs from the gate: both sides, every building its own."""
	o = []
	side_specs = {
		-1: [("shop", 34, 26, 3, 0, 0, 0, dict(rounded=4.0, bay=True)), ("wood", 30, 24, 2), ("shop", 26, 24, 2, 1, 1, 1, dict(balcony=True)),
		     ("tower", 13, 4), ("shop", 38, 28, 3, 3, 2, 2, dict()), ("ramen", 32, 20), ("shop", 28, 24, 4, 4, 3, 3, dict(rounded=3.0)),
		     ("wood", 34, 26, 2)],
		1: [("wood", 32, 26, 2), ("shop", 30, 24, 3, 5, 0, 1, dict(bay=True)), ("tower", 12, 3), ("shop", 36, 26, 2, 6, 1, 2, dict(balcony=True)),
		    ("shop", 26, 22, 3, 2, 3, 0, dict(rounded=4.0)), ("wood", 30, 24, 2), ("shop", 34, 26, 4, 0, 2, 3, dict(bay=True, rounded=3.0)),
		    ("shop", 28, 24, 3, 1, 0, 1, dict())],
	}
	for side in (-1, 1):
		x = 12.0
		for k, spec in enumerate(side_specs[side]):
			kind = spec[0]
			pfx = "A%s%d" % ("n" if side < 0 else "s", k)
			if kind == "shop":
				_, w, d, lv, wc, rc, cc, kw = spec
				parts = shophouse(pfx, w, d, lv, PLASTER[wc], ROOF_CORR[rc], CLOTH[cc], **kw)
			elif kind == "wood":
				_, w, d, lv = spec
				parts = wooden_house(pfx, w, d, lv)
			elif kind == "tower":
				_, r, lv = spec
				w, d = 2 * r + 4, 2 * r + 4
				parts = round_tower(pfx, r, lv, PLASTER[(k + 2) % len(PLASTER)], ROOF_CORR[(k + 1) % 4])
			elif kind == "ramen":
				_, w, d = spec
				parts = ramen_stand(pfx, w, d)
			# the front on the street: y = side * STREET_W/2, facing the street
			ang = 0.0 if side < 0 else math.pi
			yfront = side * STREET_W / 2
			m = Matrix.Translation((x + w / 2, yfront + side * d / 2, 0)) @ Matrix.Rotation(-ang if side > 0 else 0, 4, 'Z')
			if side > 0:
				m = Matrix.Translation((x + w / 2, yfront + d / 2, 0)) @ Matrix.Rotation(math.pi, 4, 'Z')
			else:
				m = Matrix.Translation((x + w / 2, yfront - d / 2, 0))
			# (front to -Y at the origin: on the north side (-Y) the front must face +Y)
			if side < 0:
				m = Matrix.Translation((x + w / 2, yfront - d / 2, 0)) @ Matrix.Rotation(math.pi, 4, 'Z')
			else:
				m = Matrix.Translation((x + w / 2, yfront + d / 2, 0))
			placed(parts, m)
			o += parts
			x += w + R.uniform(0, 1.5)
	# poles along both sides, wires along and across, lanterns on the crossing wires
	poles = []
	for i, x in enumerate(range(20, 250, 38)):
		for side in (-1, 1):
			y = side * (STREET_W / 2 - 2.4)
			o += pole("pole", (x + (8 if side > 0 else 0), y))
			poles.append((x + (8 if side > 0 else 0), y))
	for side in (-1, 1):
		ps = [p for p in poles if (p[1] > 0) == (side > 0)]
		for a, b in zip(ps, ps[1:]):
			for dy in (-2.5, 2.5):
				w_, _ = wire("wire", (a[0], a[1] + dy * .3, 22.9), (b[0], b[1] + dy * .3, 22.9), sag=1.6)
				o += w_
	for i, x in enumerate(range(40, 240, 26)):
		w_, pts = wire("lwire", (x, -STREET_W / 2 + .5, 17.5), (x + 6, STREET_W / 2 - .5, 17.0), sag=1.8, mat=M_metal((40, 40, 40)))
		o += w_
		for k in range(2, 15, 3):
			q = pts[k]
			o += lantern("lan", (q.x, q.y, q.z - 1.3), r=.8, h=1.6, rgb=(226, 64, 46) if (k + i) % 2 else (240, 200, 120))
	# the entrance banner, street things
	o += banner_arch("arch", 6, STREET_W - 2)
	rr = random.Random(5)
	for i in range(26):
		x = rr.uniform(16, 240); side = rr.choice((-1, 1)); y = side * (STREET_W / 2 - rr.uniform(3.5, 5.5))
		k = rr.random()
		if k < .35:
			o += barrel("barrel", (x, y, 1.6))
		elif k < .7:
			o += crate("crate", (x, y, 0), rr.uniform(1.8, 2.6), rr.uniform(-.4, .4))
		else:
			o += plant("plant_%d" % i, (x, y, 0))
	# the ground: the packed street between kerbs of stone, and the lots behind
	o.append(box("street", Vector((130, 0, -.25)), (270, STREET_W + 2, .5), M_ground(), bev=0))
	for side in (-1, 1):
		o.append(box("kerb", Vector((130, side * (STREET_W / 2 + .5), .1)), (270, 1.2, .5), M_stone((140, 132, 120)), bev=.1))
		o.append(box("lot", Vector((130, side * (STREET_W / 2 + 40), -.2)), (270, 78, .4), M_ground(), bev=0))
	# the village beyond, so the eye never meets a void: the ground runs to the walls; blocks of
	# simple houses (flat roofs, tanks) fill the lots behind; the Kage's drum with its ring roofs
	# closes the avenue; the cliff stands behind it; forest hills ring the village.
	o.append(box("ground_far", Vector((250, 0, -.6)), (1400, 1400, .4), M_ground(), bev=0))
	rr2 = random.Random(9)
	for gx in range(-160, 560, 30):
		for gy in list(range(-420, -70, 30)) + list(range(70, 420, 30)):
			if rr2.random() < .2:
				continue
			w2, d2, h2 = rr2.uniform(16, 26), rr2.uniform(16, 26), LEVEL * rr2.choice((1, 2, 2, 3))
			c = (BG_WALL or PLASTER)[rr2.randrange(len(BG_WALL or PLASTER))]
			if rr2.random() < .35:
				o.append(cyl("far_round", (gx, gy, h2 / 2), w2 / 2, h2, M_plaster(c), seg=20, bev=0))
				o.append(cyl("far_rroof", (gx, gy, h2 + 1.5), w2 / 2 + 1.5, 3, M_roof((BG_ROOF or ROOF_CORR)[rr2.randrange(len(BG_ROOF or ROOF_CORR))]), seg=20, r2=2, bev=0))
			else:
				o.append(rounded_block("far_block", Vector((gx, gy, 0)), w2, d2, h2, 3, M_plaster(c), seg=3))
				o.append(box("far_roof", Vector((gx, gy, h2 + .3)), (w2 + 2, d2 + 2, .6), M_roof((BG_ROOF or ROOF_CORR)[rr2.randrange(len(BG_ROOF or ROOF_CORR))]), bev=0))
				if rr2.random() < .5:
					o.append(cyl("far_tank", (gx + 3, gy + 3, h2 + 3), 1.8, 4, M_metal((168, 170, 162)), seg=12, bev=0))
	o.append(cyl("kage_far", (640, 0, 40), 70, 80, M_plaster((224, 208, 176)), seg=48, bev=0))
	for k, (r2, z) in enumerate(((78, 30), (76, 58), (74, 84))):
		o.append(cyl("kage_ring", (640, 0, z), r2, 3, M_roof((198, 96, 52)), seg=48, r2=r2 - 6, bev=0))
	o.append(cyl("kage_top", (640, 0, 92), 64, 10, M_roof((198, 96, 52)), seg=48, r2=30, bev=0))
	o.append(box("cliff_far", Vector((780, 0, 110)), (80, 900, 220), M_stone((150, 128, 104)), bev=6))
	for a in range(0, 360, 8):
		ar = math.radians(a)
		bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
		ob = mesh_obj("hill", bm, M_leaf((60, 96, 56)))
		ob.location = (250 + 700 * math.cos(ar), 700 * math.sin(ar), -10)
		ob.scale = (90, 90, 60 + 20 * math.sin(a * 3))
		o.append(ob)
	return o


# -------------------------------------------------------------------------------------------- render
def render(out, view, W=1600, H=1000, samples=48):
	global COLL
	for ob in list(bpy.data.objects):
		bpy.data.objects.remove(ob, do_unlink=True)
	scn = bpy.context.scene
	COLL = bpy.data.collections.new("avenue"); scn.collection.children.link(COLL)
	objs = build_avenue()
	print("objects", len(objs))
	scn.render.engine = 'CYCLES'; scn.cycles.device = 'CPU'; scn.cycles.samples = samples; scn.cycles.use_denoising = True
	scn.render.resolution_x, scn.render.resolution_y = W, H
	scn.view_settings.view_transform = 'AgX'; scn.view_settings.look = 'AgX - Medium High Contrast'; scn.view_settings.exposure = -.55
	wd = bpy.data.worlds.new("w"); scn.world = wd; wd.use_nodes = True
	nt = wd.node_tree
	sky = nt.nodes.new("ShaderNodeTexSky")
	try:
		sky.sun_elevation = math.radians(24); sky.sun_rotation = math.radians(225)
	except AttributeError:
		pass
	nt.links.new(sky.outputs["Color"], nt.nodes["Background"].inputs["Color"])
	nt.nodes["Background"].inputs["Strength"].default_value = .35
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); scn.collection.objects.link(sun)
	sun.data.energy = 3.4; sun.data.color = (1.0, .87, .7); sun.data.angle = math.radians(2)
	sun.rotation_euler = (math.radians(62), 0, math.radians(225 + 90))
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
	cam.data.clip_end = 3000
	V = {
		"street": ((-4, -6, 6.5), (120, 2, 13), 22),
		"street2": ((150, 8, 5.5), (60, -3, 14), 20),
		"shops": ((70, 9, 7), (58, -15, 9), 24),
		"aerial": ((-70, -12, 95), (150, 0, 0), 26),
	}
	loc, tgt, lens = V[view]
	cam.location = loc; cam.data.lens = lens
	cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
	scn.render.filepath = os.path.join(out, view + ".png")
	bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
	a = sys.argv[1:]
	extra = [int(x) for x in a[2:5]]
	render(a[0], a[1], *extra)
