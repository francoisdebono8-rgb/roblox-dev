# (21/12, DEC-064, VILLAGE-001) The first wave of the village's strong places,
# as silhouettes: the hospital roof, the academy and its yard, the great gate.
# A first pass in simple volumes (boxes, cylinders, a cloth plane), rendered
# like the outfit silhouettes (flat colour, a two-tone painted shadow, an ink
# line), seen from the street (face), from the side (côté) and from above, as
# from a neighbouring roof (haut). A 5.5-stud figure stands in every view for
# scale. For François to approve or correct BEFORE the kit is modelled.
#
# Our own design (DEC-064): no emblem, no sign, no shape copied from a series.
#
#   blender -b --factory-startup --python village_silhouettes.py -- <out dir>
# 1 Blender unit = 1 stud. Z up, the front of each place faces -Y.
import bpy, bmesh, math, os, sys, json
from mathutils import Vector, Matrix

COLLECT = None


def lin(v):
	return v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4


def toon(name, rgb, emit=False):
	m = bpy.data.materials.get("tv_" + name)
	if m:
		return m
	m = bpy.data.materials.new("tv_" + name); m.use_nodes = True; nt = m.node_tree
	for n in list(nt.nodes):
		nt.nodes.remove(n)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	em = nt.nodes.new("ShaderNodeEmission")
	c = [x / 255 for x in rgb]
	if emit:   # lanterns: lit, no shadow
		em.inputs["Color"].default_value = (*[lin(v) for v in c], 1)
	else:
		d = nt.nodes.new("ShaderNodeBsdfDiffuse"); d.inputs["Color"].default_value = (1, 1, 1, 1)
		s2r = nt.nodes.new("ShaderNodeShaderToRGB")
		ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation = 'CONSTANT'
		ramp.color_ramp.elements[0].position = 0; ramp.color_ramp.elements[0].color = (*[lin(v * .64) for v in c], 1)
		ramp.color_ramp.elements[1].position = .26; ramp.color_ramp.elements[1].color = (*[lin(v) for v in c], 1)
		nt.links.new(d.outputs[0], s2r.inputs[0]); nt.links.new(s2r.outputs["Color"], ramp.inputs["Fac"])
		nt.links.new(ramp.outputs["Color"], em.inputs["Color"])
	nt.links.new(em.outputs[0], out.inputs[0])
	return m


def obj(name, bm, rgb, emit=False, smooth=False):
	me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new(name, me); COLLECT.objects.link(ob)
	ob.data.materials.append(toon("%s_%d_%d_%d" % ((name,) + tuple(rgb)), rgb, emit))
	for p in ob.data.polygons:
		p.use_smooth = smooth
	return ob


def box(name, c, s, rgb, rot=None, taper=None):
	"""A box centred at c, size s; rot = (axis, degrees) about its centre; taper scales the top face."""
	bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
	for v in bm.verts:
		x, y, z = v.co.x * s[0], v.co.y * s[1], v.co.z * s[2]
		if taper and v.co.z > 0:
			x *= taper[0]; y *= taper[1]
		v.co = Vector((x, y, z))
	if rot:
		bm.transform(Matrix.Rotation(math.radians(rot[1]), 4, rot[0]))
	for v in bm.verts:
		v.co += Vector(c)
	return obj(name, bm, rgb)


def cyl(name, c, r, h, rgb, seg=20, r2=None):
	bm = bmesh.new()
	bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
	for v in bm.verts:
		v.co += Vector(c)
	return obj(name, bm, rgb, smooth=True)


def ball(name, c, r, rgb, emit=False):
	bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=14, v_segments=10, radius=1)
	for v in bm.verts:
		v.co = Vector((v.co.x * r[0], v.co.y * r[1], v.co.z * r[2])) + Vector(c)
	return obj(name, bm, rgb, emit, smooth=True)


def hip_roof(name, c, w, d, h, over, rgb, flare=1.5):
	"""A hipped roof over a w x d plan: eaves `over` wider, the eave corners lifted by `flare`."""
	bm = bmesh.new()
	W, D = w / 2 + over, d / 2 + over
	ridge = max(.5, (w - d) / 2)
	e = [bm.verts.new((sx * W, sy * D, flare if (abs(sx) == 1 and abs(sy) == 1) else 0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
	m = [bm.verts.new((sx * W, sy * D, 0)) for sx, sy in ((0, -1), (1, 0), (0, 1), (-1, 0))]
	t = [bm.verts.new((-ridge, 0, h)), bm.verts.new((ridge, 0, h))]
	bm.faces.new((e[0], m[0], e[1], t[1], t[0])); bm.faces.new((e[1], m[1], e[2], t[1]))
	bm.faces.new((e[2], m[2], e[3], t[0], t[1])); bm.faces.new((e[3], m[3], e[0], t[0]))
	bm.faces.new((e[0], m[3], e[3], m[2], e[2], m[1], e[1], m[0]))
	for v in bm.verts:
		v.co += Vector(c)
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	return obj(name, bm, rgb)


def cloth(name, c, w, h, rgb, billow=.8, phase=0.0, yaw=0.0):
	"""A hanging sheet: a plane w x h, top edge on the line at c, billowing in Y."""
	bm = bmesh.new()
	nx, nz = 10, 8
	vs = [[bm.verts.new(((i / nx - .5) * w, 0, -j / nz * h)) for i in range(nx + 1)] for j in range(nz + 1)]
	for j in range(nz):
		for i in range(nx):
			bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
	for v in bm.verts:
		u, k = v.co.x / w + .5, -v.co.z / h
		v.co.y += billow * k * math.sin(math.pi * u) * (1 + .4 * math.sin(6 * u + phase))
		v.co.z += .25 * k * math.sin(4 * u + phase)
	bm.transform(Matrix.Rotation(math.radians(yaw), 4, 'Z'))
	for v in bm.verts:
		v.co += Vector(c)
	ob = obj(name, bm, rgb, smooth=True)
	mod = ob.modifiers.new("t", 'SOLIDIFY'); mod.thickness = .12
	return ob


def wave_beam(name, c, span, amp, th, dp, rgb, waves=1.0):
	"""A beam along X whose top and bottom follow a wave: high at both ends, a dip and a crest."""
	bm = bmesh.new(); n = 40; ring = []
	for i in range(n + 1):
		u = i / n; x = (u - .5) * span
		z = amp * math.cos(2 * math.pi * waves * u) + amp * .6 * (abs(u - .5) * 2) ** 3
		ring.append([bm.verts.new((x, sy * dp / 2, z + sz * th / 2)) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
	for i in range(n):
		a, b = ring[i], ring[i + 1]
		for k in range(4):
			bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
	bm.faces.new(ring[0][::-1]); bm.faces.new(ring[-1])
	for v in bm.verts:
		v.co += Vector(c)
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	return obj(name, bm, rgb, smooth=True)


def figure(c):
	"""The 5.5-stud scale figure (a Roblox body in block form), facing -Y."""
	x, y, z = c; g = (70, 74, 86)
	box("fig.legL", (x - .5, y, z + 1.0), (.9, .9, 2.0), g); box("fig.legR", (x + .5, y, z + 1.0), (.9, .9, 2.0), g)
	box("fig.torso", (x, y, z + 3.0), (2.0, 1.0, 2.0), g)
	box("fig.armL", (x - 1.5, y, z + 3.0), (.9, .9, 2.0), g); box("fig.armR", (x + 1.5, y, z + 3.0), (.9, .9, 2.0), g)
	ball("fig.head", (x, y, z + 4.75), (.7, .7, .75), g)


# ------------------------------------------------------------------ colours (ours)
PLASTER = (232, 226, 210); TIMBER = (72, 54, 42); WINDOW = (58, 70, 88); DECK = (156, 146, 130)
SHEET = (244, 242, 236); COPPER = (186, 112, 62); VERDI = (96, 152, 132); GLASS = (170, 206, 204)
TILE = (58, 96, 96); STONE = (150, 146, 138); EARTH = (176, 152, 116); GRASS = (128, 150, 96)
OCHRE = (200, 164, 114); SLATE = (78, 88, 104); BRONZE = (150, 112, 52); BOARD = (190, 160, 118)
VERMIL = (196, 70, 48); CREAM = (236, 226, 200); INDIGO = (44, 56, 96)
LACQUER = (112, 46, 40); AMBER = (246, 176, 70); CORD = (40, 34, 30)


def ground(name, c, s, rgb):
	return box(name, (c[0], c[1], -.5), (s[0], s[1], 1.0), rgb)


# ------------------------------------------------------------------ 1. the hospital roof
def hospital():
	o = []
	W, D, H = 60, 36, 40
	o.append(ground("h.ground", (0, -6, 0), (110, 80), EARTH))
	o.append(box("h.walls", (0, 0, H / 2), (W, D, H), PLASTER))
	for k in range(1, 4):   # floor bands and window strips, front and sides
		z = k * 10
		o.append(box("h.band", (0, 0, z), (W + .6, D + .6, 1.0), TIMBER))
	for k in range(4):
		z = k * 10 + 5.5
		for i in range(7):
			x = -W / 2 + 5 + i * (W - 10) / 6
			o.append(box("h.win", (x, -D / 2 - .1, z), (4.2, .4, 5.0), WINDOW))
		for j in range(4):
			y = -D / 2 + 6 + j * (D - 12) / 3
			o.append(box("h.win", (W / 2 + .1, y, z), (.4, 4.2, 5.0), WINDOW))
	o.append(box("h.door", (0, -D / 2 - .2, 4.5), (10, .6, 9), TIMBER))
	# (22/12, seen in the game: from the street it read as any block) the street
	# face carries the roof's sign too: balconies where sheets dry over the rails,
	# a deep entrance canopy on posts with two amber lanterns
	o.append(box("h.porch", (0, -D / 2 - 4, 9.6), (20, 8, .8), TILE))
	for sx in (-1, 1):
		o.append(box("h.canpost", (sx * 9, -D / 2 - 7.4, 4.6), (.8, .8, 9.2), TIMBER))
		o.append(box("h.lcord", (sx * 6, -D / 2 - 7.2, 8.6), (.12, .12, 1.6), CORD))
		o.append(ball("h.lantern", (sx * 6, -D / 2 - 7.2, 7.0), (.8, .8, 1.1), AMBER, emit=True))
	for k in (1, 2, 3):
		z = k * 10
		for i, x in enumerate((-20, 0, 20)):
			o.append(box("h.balc", (x, -D / 2 - 1.6, z + .3), (11, 3.2, .6), TIMBER))
			o.append(box("h.rail", (x, -D / 2 - 3.0, z + 1.6), (11, .4, 2.4), PLASTER))
			o.append(box("h.railcap", (x, -D / 2 - 3.0, z + 2.9), (11.4, .8, .3), TIMBER))
			col = (SHEET, CREAM, VERDI)[(k + i) % 3]
			o.append(cloth("h.drape", (x + (k - 2) * 1.0, -D / 2 - 3.5, z + 3.1), 7.0, 5.2, col, billow=.3, phase=k + i))
	# the roof deck and its low parapet: you fight here, you can fall into the street
	o.append(box("h.deck", (0, 0, H + .3), (W, D, .6), DECK))
	for c, s in (((0, -D / 2, H + 1.6), (W, .8, 2.6)), ((0, D / 2, H + 1.6), (W, .8, 2.6)),
	             ((-W / 2, 0, H + 1.6), (.8, D, 2.6)), ((W / 2, 0, H + 1.6), (.8, D, 2.6))):
		o.append(box("h.parapet", c, s, PLASTER))
	o.append(box("h.coping", (0, -D / 2, H + 3.0), (W + .4, 1.2, .3), TIMBER))
	# the stair hut with its tiled roof
	o.append(box("h.hut", (-W / 2 + 7, D / 2 - 7, H + 4), (9, 9, 7), PLASTER))
	o.append(hip_roof("h.hutroof", (-W / 2 + 7, D / 2 - 7, H + 7.5), 9, 9, 3.5, 1.2, TILE, flare=.8))
	# the glass roof over the stairwell
	o.append(box("h.glassbase", (8, 4, H + 1.2), (16, 11, 1.4), TIMBER))
	o.append(hip_roof("h.glass", (8, 4, H + 1.9), 16, 11, 4.5, .2, GLASS, flare=0))
	for i in range(5):
		o.append(box("h.glassrib", (8 - 6 + i * 3, 4, H + 4.0), (.25, 11.6, 4.2), TIMBER))
	# two copper water tanks on legs
	for x in (-14, -2):
		for dx, dy in ((-2.6, -2.6), (2.6, -2.6), (-2.6, 2.6), (2.6, 2.6)):
			o.append(box("h.leg", (x + dx, -8 + dy, H + 2.2), (.6, .6, 3.8), TIMBER))
		o.append(cyl("h.tank", (x, -8, H + 7.6), 4, 7.2, COPPER))
		o.append(cyl("h.tankband", (x, -8, H + 7.6), 4.1, .6, TIMBER))
		o.append(cyl("h.tankcap", (x, -8, H + 12.3), 4.3, 2.2, VERDI, r2=.6))
	# three lines of white sheets snapping in the wind, across the open half of the deck
	for li, y in enumerate((-12, -3, 6)):
		x0, x1 = 4, 28
		o.append(box("h.post", (x0 - 1, y, H + 4), (.4, .4, 8), TIMBER))
		o.append(box("h.post", (x1 + 1, y, H + 4), (.4, .4, 8), TIMBER))
		o.append(box("h.line", ((x0 + x1) / 2, y, H + 7.8), (x1 - x0 + 2, .12, .12), CORD))
		for k in range(4):
			x = x0 + 3 + k * 6
			o.append(cloth("h.sheet", (x, y, H + 7.8), 5.4, 6.8, SHEET, billow=1.2, phase=k * 1.7 + li))
	figure((20, -15, H + .6))
	figure((-24, -D / 2 - 8, 0))
	return o, {"face": (0, H / 2 + 4, 84), "cote": (0, H / 2 + 4, 84), "haut": ((0, -10, H - 14), 108)}


# ------------------------------------------------------------------ 2. the academy and its yard
def academy():
	o = []
	W, D, H = 76, 24, 20
	o.append(ground("a.ground", (0, -16, 0), (120, 100), GRASS))
	o.append(box("a.yard", (0, -38, .05), (84, 50, .2), EARTH))
	o.append(box("a.plinth", (0, 0, 1.0), (W + 2, D + 2, 2.0), STONE))
	o.append(box("a.walls", (0, 0, 2 + H / 2), (W, D, H), OCHRE))
	o.append(box("a.floor", (0, 0, 12), (W + .5, D + .5, 1.0), TIMBER))
	for i in range(11):   # posts
		x = -W / 2 + i * W / 10
		o.append(box("a.post", (x, -D / 2 - .3, 2 + H / 2), (1.0, .6, H), TIMBER))
	for i in range(10):
		x = -W / 2 + 3.8 + i * W / 10
		for z in (7.0, 17.0):
			o.append(box("a.win", (x, -D / 2 - .4, z), (4.2, .3, 4.0), WINDOW))
	o.append(box("a.door", (0, -D / 2 - .5, 6.5), (9, .6, 9), TIMBER))
	o.append(box("a.step", (0, -D / 2 - 2.5, .6), (14, 4, 1.2), STONE))
	# the long slate-blue roof, lifted at its corners
	o.append(hip_roof("a.roof", (0, 0, 2 + H), W, D, 11, 4, SLATE, flare=2.2))
	# the bell: its own little tower at the corner of the yard
	bx, by = 34, -52
	for dx, dy in ((-2.4, -2.4), (2.4, -2.4), (-2.4, 2.4), (2.4, 2.4)):
		o.append(box("a.bpost", (bx + dx, by + dy, 9), (1.0, 1.0, 18), TIMBER))
	o.append(box("a.bdeck", (bx, by, 12), (6.4, 6.4, .6), TIMBER))
	o.append(hip_roof("a.broof", (bx, by, 18), 5.8, 5.8, 3.4, 1.6, SLATE, flare=1.0))
	o.append(cyl("a.bell", (bx, by, 15.6), 1.6, 3.2, BRONZE, r2=1.0))
	o.append(box("a.rope", (bx, by - .2, 9.5), (.18, .18, 9), CORD))
	# the yard: a low wall with an opening, the long wall of painted targets
	for c, s in (((-42, -38, 2), (1, 50, 4)), ((42, -38, 2), (1, 50, 4)),
	             ((-24, -63, 2), (36, 1, 4)), ((24, -63, 2), (36, 1, 4))):
		o.append(box("a.yardwall", c, s, PLASTER))
	o.append(box("a.tboard", (-22, -56, 4.5), (34, 1.0, 9), BOARD))
	o.append(box("a.tcap", (-22, -56, 9.3), (35, 1.6, .6), TIMBER))
	for i in range(5):
		x = -36 + i * 7
		for r, col in ((2.6, VERMIL), (1.9, CREAM), (1.2, INDIGO), (.5, VERMIL)):
			ob = cyl("a.target", (0, 0, 0), r, .25, col, seg=24)
			ob.rotation_euler = (math.radians(90), 0, 0); ob.location = (x, -56.6 - (2.6 - r) * .06, 4.8)
	# training posts in the yard
	for x in (2, 10, 18):
		o.append(cyl("a.tpost", (x, -40, 2.8), .9, 5.6, BOARD))
	figure((6, -32, 0)); figure((-10, -48, 0))
	return o, {"face": (0, 14, 84), "cote": (-14, 14, 92), "haut": ((0, -24, 6), 104)}


# ------------------------------------------------------------------ 3. the great gate
def gate():
	o = []
	o.append(ground("g.ground", (0, 0, 0), (130, 90), GRASS))
	o.append(box("g.road", (0, 0, .05), (26, 90, .2), EARTH))
	H, S = 50, 40          # pillar height, opening between pillar centres
	lean = 5               # degrees, the tops lean in
	for sx in (-1, 1):
		x = sx * S / 2
		o.append(box("g.base", (x, 0, 2), (11, 11, 4), STONE))
		o.append(box("g.pillar", (x - sx * math.sin(math.radians(lean)) * H / 2, 0, 4 + H / 2), (6.5, 6.5, H),
		             LACQUER, rot=('Y', sx * lean), taper=(.82, .82)))
		# the stub walls running off into the trees
		o.append(box("g.wall", (x + sx * 21, 0, 9), (34, 4, 18), PLASTER))
		o.append(box("g.wallcap", (x + sx * 21, 0, 18.6), (35, 6, 1.4), TILE))
	top = 4 + H - 3
	inset = math.sin(math.radians(lean)) * H
	o.append(wave_beam("g.beam", (0, 0, top + 2.5), S - 2 * inset + 18, 2.2, 3.6, 5.0, LACQUER, waves=1.0))
	o.append(box("g.tie", (0, 0, top - 9), (S - 2 * inset + 6, 3.6, 2.4), TIMBER))
	# amber lanterns hanging from the tie beam
	for i in range(5):
		x = -14 + i * 7
		o.append(box("g.cord", (x, 0, top - 12.6), (.15, .15, 4.6), CORD))
		o.append(ball("g.lantern", (x, 0, top - 16.3), (1.2, 1.2, 1.7), AMBER, emit=True))
		o.append(box("g.lcap", (x, 0, top - 14.5), (1.6, 1.6, .4), CORD))
	figure((-3, -12, 0)); figure((4, -16, 0))
	return o, {"face": (0, 28, 100), "cote": "approche", "haut": ((0, 0, 20), 118)}


# ------------------------------------------------------------------ render
def setup():
	scn = bpy.context.scene
	ids = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
	scn.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in ids else 'BLENDER_EEVEE'
	scn.render.resolution_x = 720; scn.render.resolution_y = 540
	scn.world = scn.world or bpy.data.worlds.new("W"); scn.world.use_nodes = True
	bg = scn.world.node_tree.nodes.get("Background"); bg.inputs[0].default_value = (.62, .70, .76, 1)
	scn.view_settings.view_transform = 'Standard'
	scn.render.use_freestyle = True; scn.render.line_thickness_mode = 'ABSOLUTE'; scn.render.line_thickness = 1.3
	fs = scn.view_layers[0].freestyle_settings
	ls = fs.linesets[0] if fs.linesets else fs.linesets.new("L")
	ls.select_by_visibility = True; ls.select_silhouette = True; ls.select_border = True; ls.select_crease = True
	if ls.linestyle is None:
		ls.linestyle = bpy.data.linestyles.new("V")
	ls.linestyle.color = (.08, .07, .08)
	sun = bpy.data.objects.new("v_sun", bpy.data.lights.new("v_sun", "SUN")); scn.collection.objects.link(sun)
	sun.data.energy = 4
	cam = bpy.data.objects.new("v_cam", bpy.data.cameras.new("v_cam")); scn.collection.objects.link(cam)
	scn.camera = cam
	return scn, cam, sun


def aim(ob, pos, tgt):
	ob.location = pos; ob.rotation_euler = (Vector(tgt) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()


def shoot(scn, cam, sun, frames, path, view):
	if view == "haut":
		(tx, ty, tz), scale = frames["haut"]
		cam.data.type = 'ORTHO'; cam.data.ortho_scale = scale
		d = Vector((-.62, -1.0, .86)).normalized()
		aim(cam, Vector((tx, ty, tz)) + d * 300, (tx, ty, tz))
		aim(sun, Vector((0, 0, 0)) + Vector((-.5, -1, 1.1)) * 10, (0, 0, 0))
	elif frames[view] == "approche":   # from the road, at eye height, walking up to it
		cam.data.type = 'PERSP'; cam.data.lens = 28
		aim(cam, (-14, -95, 5.5), (0, 0, 26)); aim(sun, (-5, -10, 9), (0, 0, 0))
	else:
		cx, cz, scale = frames[view]
		cam.data.type = 'ORTHO'; cam.data.ortho_scale = scale
		if view == "face":
			aim(cam, (cx, -300, cz), (cx, 0, cz)); aim(sun, (-5, -10, 9), (0, 0, 0))
		else:
			aim(cam, (300, cx, cz), (0, cx, cz)); aim(sun, (10, -5, 9), (0, 0, 0))
	cam.data.clip_end = 1000
	scn.render.filepath = path; bpy.ops.render.render(write_still=True)
	return path


def main(out):
	global COLLECT
	os.makedirs(out, exist_ok=True)
	scn, cam, sun = setup()
	shots = {}
	for key, fn in (("hopital", hospital), ("academie", academy), ("porte", gate)):
		COLLECT = bpy.data.collections.new(key); scn.collection.children.link(COLLECT)
		obs, frames = fn()
		for v in ("face", "cote", "haut"):
			shots[key + "_" + v] = shoot(scn, cam, sun, frames, os.path.join(out, key + "_" + v + ".png"), v)
		COLLECT.hide_render = True
		for o in COLLECT.objects:
			o.hide_render = True
	json.dump(shots, open(os.path.join(out, "shots.json"), "w"), indent=1)
	return shots


if __name__ == "__main__" and "--" in sys.argv:
	main(sys.argv[sys.argv.index("--") + 1])
