# (22/12, 14 h, François: « prends vraiment la map », « nouveau village 1800 studs », « trop petits »)
# The kit of the village of his map (tools/blender/konoha_kk1_city.py writes where each goes):
#   - the ground: one disc 1800 studs across, the map's streets, grass and water painted on it;
#   - the wall: one arc of 5 degrees, set 71 times round (the gate's gap in the east);
#   - the houses: six types of KK2's traits (cream, white, pale blue, a round tower with its yellow cone,
#     pink with an orange roof and a balcony, ochre), each in 2 to 5 levels of 11 studs: 24 meshes;
#   - three trees;
#   - the great places at their size: the hospital (6 levels of 12.5), the academy (a drum of 34),
#     the Kage's building (a drum of 62, 5 levels), the stadium, the cliff with its empty places, the
#     ramen counter, two shops, the police station.
# Colours: one palette image (village_kit.py's machinery); the ground: its own picture.
#   blender -b --python konoha_kk1_kit.py -- <out dir> <ground.png>
import bpy, bmesh, os, sys, json, math, importlib.util
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))


def _load(name):
	spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
	m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m


KW = _load("konoha_wave1")
VK, VS = KW.VK, KW.VS
box, cyl, ball, hip_roof, ring = KW.box, KW.cyl, KW.ball, KW.hip_roof, KW.ring
C = KW
LEVEL = 11.0

HOUSE_TYPES = [{"w": 32, "d": 30}, {"w": 36, "d": 30}, {"w": 30, "d": 30}, {"w": 28, "d": 28}, {"w": 40, "d": 32}, {"w": 34, "d": 30}]
WALLS = [(232, 222, 196), (238, 236, 228), (176, 204, 220), (238, 236, 228), (226, 178, 170), (214, 180, 112)]
ROOFS = [None, (70, 150, 150), None, (236, 196, 64), (222, 118, 58), (130, 84, 56)]
BANDS = [(222, 118, 58), (70, 168, 160), (70, 168, 160), (222, 118, 58), (238, 236, 228), (110, 78, 52)]


def windows(pfx, w, d, levels, front=True):
	o = []
	for k in range(levels):
		z = k * LEVEL + 5.6
		n = max(2, int(w / 9))
		for i in range(n):
			x = -w / 2 + w / (2 * n) + i * w / n
			if k == 0 and front and abs(x) < 4:
				continue
			o.append(box(pfx + ".win", (x, -d / 2 - .1, z), (3.6, .3, 4.4), C.GLASS))
			o.append(box(pfx + ".win", (x, d / 2 + .1, z), (3.6, .3, 4.4), C.GLASS))
		for j in range(max(1, int(d / 12))):
			y = -d / 2 + d / (2 * max(1, int(d / 12))) + j * d / max(1, int(d / 12))
			for sx in (-1, 1):
				o.append(box(pfx + ".win", (sx * (w / 2 + .1), y, z), (.3, 3.6, 4.4), C.GLASS))
	return o


def house(t, levels):
	"""One house of type t, `levels` high, centred on its lot, its front to -Y (the street)."""
	w, d = HOUSE_TYPES[t]["w"] - 2, HOUSE_TYPES[t]["d"] - 2
	H = levels * LEVEL
	p = "h%d%d" % (t, levels)
	o = []
	if t == 3:      # the round tower with its yellow cone
		r = min(w, d) / 2
		o.append(cyl(p + ".body", (0, 0, H / 2), r, H, WALLS[t], seg=20))
		for k in range(1, levels + 1):
			o.append(cyl(p + ".body", (0, 0, k * LEVEL - .4), r + .4, .8, BANDS[t], seg=20))
		o.append(cyl(p + ".body", (0, 0, H + 5), r + 2.5, 10, ROOFS[t], seg=20, r2=.8))
		for k in range(levels):
			for i in range(6):
				a = i / 6 * 2 * math.pi + .3
				ob = box(p + ".body", (0, 0, 0), (2.6, .4, 3.6), C.GLASS)
				ob.matrix_world = Matrix.Translation((r * math.cos(a), r * math.sin(a), k * LEVEL + 5.6)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
				o.append(ob)
		o.append(box(p + ".body", (0, -r - .2, 3.6), (4.4, .8, 7.2), C.WOOD))
		return o
	o.append(box(p + ".body", (0, 0, H / 2), (w, d, H), WALLS[t]))
	for k in range(1, levels):
		o.append(box(p + ".body", (0, 0, k * LEVEL), (w + .5, d + .5, .7), BANDS[t] if k == levels - 1 else (226, 216, 196)))
	o += windows(p + ".body", w, d, levels)
	o.append(box(p + ".body", (0, -d / 2 - .2, 3.8), (4.6, .6, 7.6), C.WOOD))
	o.append(box(p + ".body", (0, -d / 2 - 2.2, 8.4), (8, 4, .5), BANDS[t]))
	if ROOFS[t] is None:
		o.append(box(p + ".body", (0, 0, H + .4), (w + 1.2, d + 1.2, .8), BANDS[t]))
		if t == 0:
			o.append(cyl(p + ".body", (w / 4, d / 5, H + 4.6), 3.2, 7.6, (176, 178, 180), seg=10))
			o.append(cyl(p + ".body", (w / 4, d / 5, H + 8.8), 3.4, 1.2, (96, 152, 132), seg=10, r2=1.4))
		else:
			o.append(box(p + ".body", (-w / 4, d / 6, H + 3), (8, 8, 6), WALLS[t]))
			o.append(box(p + ".body", (-w / 4, d / 6, H + 6.2), (9, 9, .6), BANDS[t]))
	else:
		o.append(hip_roof(p + ".body", (0, 0, H), w, d, min(w, d) * .3, 1.8, ROOFS[t], flare=1.0))
	if t == 4:      # a balcony on the front at the second level
		o.append(box(p + ".body", (0, -d / 2 - 1.8, LEVEL + .3), (w * .6, 3.6, .5), C.WOOD))
		o.append(box(p + ".body", (0, -d / 2 - 3.5, LEVEL + 1.9), (w * .6, .3, 2.6), C.WOOD))
	if t == 5 and levels >= 3:   # cables from the roof's edge
		o += KW.cable(p + ".body", (-w / 2, -d / 2 - .4, H - 1), (w / 2, -d / 2 - .4, H - 2), 2.4, C.BLACK)
	return o


def trees():
	o = []
	for t, (h, r, col) in enumerate(((16, 8, C.LEAF), (22, 10, C.LEAF2), (13, 7, (104, 150, 78)))):
		p = "tr%d" % t
		o.append(cyl(p + ".tree", (0, 0, h / 2), 1.3 + t * .3, h, C.WOOD, seg=8, r2=.8))
		for (dx, dy, dz, s) in ((0, 0, h, r), (r * .5, r * .2, h - r * .3, r * .75), (-r * .45, -r * .25, h - r * .25, r * .7), (r * .1, -r * .4, h + r * .45, r * .6)):
			o.append(ball(p + ".tree", (dx, dy, dz), (s, s, s * .78), col))
	return o


def kage():
	"""The Kage's building: a great round drum ringed with orange eaves, against the cliff."""
	o = []
	R, F, n = 62.0, 16.0, 5
	o.append(cyl("K.drum", (0, 0, n * F / 2), R, n * F, C.WHITE, seg=56))
	for k in range(1, n):
		o.append(ring("K.eave", (0, 0), R, R + 6, k * F - 2.2, k * F + 1.6, C.ORANGE, seg=56, flare=.5))
	o.append(ring("K.eave", (0, 0), R - 2, R + 8, n * F - 1, n * F + 5, C.ORANGE2, seg=56, flare=.8))
	o.append(cyl("K.top", (0, 0, n * F + 4), R - 4, 1.2, (214, 206, 190), seg=56))
	o.append(cyl("K.pav", (0, 0, n * F + 10), 12, 12, C.CREAM, seg=24))
	o.append(cyl("K.pavroof", (0, 0, n * F + 19), 16, 6, C.ORANGE, seg=24, r2=4))
	for k in range(n):
		for i in range(22):
			a = i / 22 * 2 * math.pi
			if abs(((math.degrees(a) - 270) + 180) % 360 - 180) < 14 and k == 0:
				continue
			ob = box("K.win", (0, 0, 0), (3.4, .4, 5.0), C.GLASS)
			ob.matrix_world = Matrix.Translation((R * math.cos(a), R * math.sin(a), k * F + 8)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
			o.append(ob)
	o.append(box("K.door", (0, -R - .3, 7), (12, 1, 14), C.RED))
	o.append(box("K.porch", (0, -R - 5, 8), (22, 10, 16), C.CREAM))
	o.append(hip_roof("K.porchroof", (0, -R - 5, 16), 22.4, 10.4, 4, 2, C.ORANGE, flare=1))
	o.append(box("K.porchdoor", (0, -R - 10.2, 6.4), (10, .4, 12.8), C.RED))
	return o


def stadium():
	"""The tournament's stadium: a ring of stands round an open floor, four gates."""
	o = []
	Ro, Ri, H = 55.0, 40.0, 40.0
	seg = 48
	for i in range(seg):
		a0, a1 = i / seg * 2 * math.pi, (i + 1) / seg * 2 * math.pi
		am = (a0 + a1) / 2
		if min(abs(((math.degrees(am) - g) + 180) % 360 - 180) for g in (0, 90, 180, 270)) < 7:
			continue
		for step in range(4):     # the stands, stepping up and out
			r = Ri + step * (Ro - Ri) / 4 + (Ro - Ri) / 8
			hh = H * (step + 1) / 4
			ob = box("S.stand", (0, 0, 0), ((Ro - Ri) / 4 + .2, 2 * r * math.sin((a1 - a0) / 2) + .3, hh), (214, 196, 160) if step % 2 else (196, 176, 140))
			ob.matrix_world = Matrix.Translation((r * math.cos(am), r * math.sin(am), hh / 2)) @ Matrix.Rotation(am, 4, 'Z')
			o.append(ob)
		ob = box("S.wall", (0, 0, 0), (1.6, 2 * Ro * math.sin((a1 - a0) / 2) + .3, H + 6), C.CREAM)
		ob.matrix_world = Matrix.Translation((Ro * math.cos(am), Ro * math.sin(am), (H + 6) / 2)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
		ob = box("S.band", (0, 0, 0), (2.2, 2 * Ro * math.sin((a1 - a0) / 2) + .4, 2), C.ORANGE)
		ob.matrix_world = Matrix.Translation((Ro * math.cos(am), Ro * math.sin(am), H + 5)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
	o.append(cyl("S.floor", (0, 0, .15), Ri, .3, (206, 186, 146), seg=48))
	return o


def cliff():
	"""The cliff: a long rock face, its top a ridge of trees, six empty places carved for the faces to
	come (François, 14/11: « le prochain ici sera peut-être toi »)."""
	o = []
	L, H, D = 620.0, 150.0, 70.0
	bm = bmesh.new()
	nx, nz = 32, 10
	import random
	rnd = random.Random(5)
	vs = [[None] * (nz + 1) for _ in range(nx + 1)]
	for i in range(nx + 1):
		for j in range(nz + 1):
			y = (i / nx - .5) * L
			z = j / nz * H
			# (second pass) a rock face, not a wall: strata, buttresses, the top crumbling back
			bulge = (9 * math.sin(i * .7) + 6 * math.sin(j * 1.3 + i * .4) + 5 * (1 if j % 3 == 0 else 0)
			         + 10 * max(0, math.sin(i * .35)) * (1 - j / nz) + rnd.uniform(-3, 3) - 8 * (j / nz) ** 2)
			x = -D / 2 + bulge * (0 if j in (0, nz) else 1)
			vs[i][j] = bm.verts.new((x, y, z))
	for i in range(nx):
		for j in range(nz):
			bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][j + 1], vs[i][j + 1]))
	back = [bm.verts.new((D / 2, (i / nx - .5) * L, 0)) for i in (0, nx)] + [bm.verts.new((D / 2, (i / nx - .5) * L, H)) for i in (nx, 0)]
	bm.faces.new((vs[0][0], vs[0][nz], back[3], back[0]))
	bm.faces.new((vs[nx][nz], vs[nx][0], back[1], back[2]))
	bm.faces.new([vs[i][nz] for i in range(nx + 1)] + [back[2], back[3]][::1])
	bm.faces.new([back[0], back[1]] + [vs[i][0] for i in range(nx, -1, -1)])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	# (22/12, seen in game: Roblox drew none of it, its faces turned in) both sides of every face
	d = bmesh.ops.duplicate(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:])
	bmesh.ops.reverse_faces(bm, faces=[g for g in d["geom"] if isinstance(g, bmesh.types.BMFace)])
	# the cliff's front faces -Y in the kit (the village): turn its x-face to -y
	bm.transform(Matrix.Rotation(-math.pi / 2, 4, 'Z'))
	o.append(VS.obj("Q.rock", bm, (150, 128, 104)))
	for i in range(6):
		y = -150 + i * 60
		o.append(box("Q.niche", (y, -D / 2 - 2, 92), (34, 3, 40), (126, 106, 86)))
	for i in range(18):
		y = -L / 2 + 15 + i * (L - 30) / 17
		o.append(ball("Q.ridge", (y, 6, H + 6), (16, 14, 9), C.LEAF if i % 2 else C.LEAF2))
	return o


def small():
	o = []
	# the ramen counter: a stall with its counter, stools, a striped curtain (no lettering)
	w, d = 32, 22
	o.append(box("R.back", (0, d / 2 - 3, 8), (w, 6, 16), C.CREAM))
	o.append(box("R.counter", (0, -2, 3.4), (w - 4, 4, 6.8), C.WOOD))
	o.append(box("R.top", (0, -2, 7), (w - 3, 5, .6), (196, 164, 116)))
	o.append(hip_roof("R.roof", (0, 0, 16), w + 2, d + 2, 5, 1.6, (176, 44, 40), flare=.8))
	for i in range(6):
		o.append(box("R.noren", (-w / 2 + 4 + i * (w - 8) / 5, -d / 2 - .3, 13.6), ((w - 8) / 5 - .6, .2, 4.6), (238, 236, 228) if i % 2 else (196, 56, 44)))
	for i in range(5):
		o.append(cyl("R.stool", (-w / 2 + 6 + i * (w - 12) / 4, -7, 2.2), 1.1, 4.4, C.WOOD, seg=8))
	for sx in (-1, 1):
		o.append(box("R.post", (sx * (w / 2 - 1), -d / 2 + 1, 8), (1, 1, 16), C.WOOD))
	# a shop: a small house with an awning
	for n, (wall, awn) in enumerate((((226, 178, 170), C.YELLOW), ((176, 204, 220), (70, 168, 160)))):
		p = "P%d" % n
		o.append(box(p + ".shop", (0, 0, 11), (28, 24, 22), wall))
		o.append(box(p + ".shop", (0, -12.2, 4.4), (18, .4, 6.2), C.GLASS))
		o.append(box(p + ".shop", (0, -14.5, 8.4), (24, 5, .5), awn))
		o.append(hip_roof(p + ".shop", (0, 0, 22), 28, 24, 7, 1.6, (222, 118, 58) if n == 0 else (70, 150, 150), flare=.8))
	# the police station: a long block, a flat roof, a blue band, a blank plate
	o.append(box("L.body", (0, 0, 17), (68, 48, 34), (214, 214, 210)))
	o.append(box("L.band", (0, 0, 30), (68.6, 48.6, 1.4), (60, 90, 150)))
	o.append(box("L.roof", (0, 0, 34.4), (69.2, 49.2, .8), (90, 100, 116)))
	o += windows("L.body", 66, 46, 3)
	o.append(box("L.door", (0, -24.2, 5.6), (10, .6, 11.2), (60, 90, 150)))
	o.append(box("L.plate", (0, -24.5, 14.4), (14, .4, 3), (238, 236, 228)))
	return o


def wall():
	"""One arc of the village's wall, 5 degrees of a circle of 900, 56 high, its tile cap. Built at its
	place on the circle's east-most arc start (angle 0..5 degrees) round the circle's centre."""
	o = []
	R, T, H = 900.0, 10.0, 56.0
	a0, a1 = 0.0, math.radians(5)
	n = 4
	for i in range(n):
		b0, b1 = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
		am = (b0 + b1) / 2
		ln = 2 * R * math.sin((b1 - b0) / 2) + .4
		ob = box("W.wall", (0, 0, 0), (T, ln, H), (222, 212, 190))
		ob.matrix_world = Matrix.Translation((R * math.cos(am), R * math.sin(am), H / 2)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
		ob = box("W.cap", (0, 0, 0), (T + 4, ln, 2), (70, 96, 96))
		ob.matrix_world = Matrix.Translation((R * math.cos(am), R * math.sin(am), H + 1)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
		ob = box("W.band", (0, 0, 0), (T + .6, ln, 1.4), (222, 118, 58))
		ob.matrix_world = Matrix.Translation((R * math.cos(am), R * math.sin(am), H - 6)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
	return o


GROUPS = {
	"Houses": lambda: sum([house(t, l) for t in range(6) for l in (2, 3, 4, 5)], []),
	"Trees": trees,
	"Hospital": lambda: KW.hospital(L=150.0, D=56.0, F=12.5, levels=6),
	"Academy": lambda: KW.academy(R=34.0, F=16.0, wing=44.0, yard=False),
	"Kage": kage,
	"Stadium": stadium,
	"Cliff": cliff,
	"Small": small,
	"Wall": wall,
}


def pieces():
	P = {}
	for t in range(6):
		for l in (2, 3, 4, 5):
			P["KH%d_%d" % (t, l)] = ("Houses", ["h%d%d.body" % (t, l)], "mesh", True)
	for t in range(3):
		P["KTree%d" % t] = ("Trees", ["tr%d.tree" % t], "mesh", False)
	P.update({
		"KKHosp_Body": ("Hospital", ["H.walls", "H.centre", "H.band", "H.win", "H.frame", "H.cwin", "H.door", "H.plate", "H.plate2"], "box", True),
		"KKHosp_Front": ("Hospital", ["H.awn", "H.cable", "H.shrub"], "none", False),
		"KKHosp_Porch": ("Hospital", ["H.porch", "H.ppost"], "mesh", False),
		"KKHosp_Roof": ("Hospital", ["H.deck", "H.skirt", "H.skirtrim", "H.tankbase", "H.tank", "H.tanktop", "H.kiosk", "H.kroof", "H.kband"], "mesh", False),
		"KKHosp_Fence": ("Hospital", ["H.fence"], "mesh", False),
		"KKAcad_Drum": ("Academy", ["A.drum", "A.win", "A.crown", "A.crownroof", "A.cap", "A.door", "A.doorframe"], "mesh", True),
		"KKAcad_Eaves": ("Academy", ["A.eave", "A.eavetop"], "mesh", False),
		"KKAcad_Porch": ("Academy", ["A.porchwall", "A.porchdoor", "A.porchroof", "A.plate"], "mesh", False),
		"KKAcad_Wings": ("Academy", ["A.wing", "A.wingband", "A.wingroof", "A.wwin"], "mesh", True),
		"KKage_Drum": ("Kage", ["K.drum", "K.win", "K.door", "K.top", "K.pav", "K.pavroof"], "mesh", True),
		"KKage_Eaves": ("Kage", ["K.eave"], "mesh", False),
		"KKage_Porch": ("Kage", ["K.porch", "K.porchroof", "K.porchdoor"], "mesh", False),
		"KStadium_Stands": ("Stadium", ["S.stand"], "mesh", False),
		"KStadium_Wall": ("Stadium", ["S.wall", "S.band"], "mesh", True),
		"KStadium_Floor": ("Stadium", ["S.floor"], "box", False),
		"KCliff_Rock": ("Cliff", ["Q.rock", "Q.niche"], "mesh", True),
		"KCliff_Ridge": ("Cliff", ["Q.ridge"], "mesh", False),
		"KRamen": ("Small", ["R.back", "R.counter", "R.top", "R.roof", "R.post"], "mesh", False),
		"KRamen_Soft": ("Small", ["R.noren", "R.stool"], "none", False),
		"KShop0": ("Small", ["P0.shop"], "mesh", True),
		"KShop1": ("Small", ["P1.shop"], "mesh", True),
		"KPolice": ("Small", ["L.body", "L.band", "L.roof", "L.door", "L.plate"], "box", True),
		"KWall": ("Wall", ["W.wall", "W.cap", "W.band"], "mesh", True),
	})
	return P


def ground(out, png):
	"""The ground: a disc of 1800 studs, its top 0, mapped flat on the map's picture (x east = +y here,
	as the plan's E; the plan's S = +x)."""
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o, do_unlink=True)
	R = 900.0
	bm = bmesh.new()
	uv = bm.loops.layers.uv.verify()
	seg = 96
	top = [bm.verts.new((R * math.cos(a), R * math.sin(a), 0)) for a in [i / seg * 2 * math.pi for i in range(seg)]]
	bot = [bm.verts.new((R * math.cos(a), R * math.sin(a), -2)) for a in [i / seg * 2 * math.pi for i in range(seg)]]
	ct = bm.verts.new((0, 0, 0)); cb = bm.verts.new((0, 0, -2))

	def uvof(v):
		# the picture: its column = E (= +y here), its row = S (= +x here)
		return ((v.co.y + R) / (2 * R), 1 - (v.co.x + R) / (2 * R))

	for i in range(seg):
		j = (i + 1) % seg
		f = bm.faces.new((ct, top[i], top[j]))
		for l in f.loops:
			l[uv].uv = uvof(l.vert)
		f = bm.faces.new((cb, bot[j], bot[i]))
		f = bm.faces.new((top[i], bot[i], bot[j], top[j]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	me = bpy.data.meshes.new("KGround"); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new("KGround", me); bpy.context.scene.collection.objects.link(ob)
	img = bpy.data.images.load(png)
	mat = bpy.data.materials.new("ground"); mat.use_nodes = True
	tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = img
	mat.node_tree.links.new(tex.outputs["Color"], mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
	ob.data.materials.append(mat)
	bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
	bpy.ops.export_scene.fbx(filepath=os.path.join(out, "kit__Ground.fbx"), use_selection=True, object_types={'MESH'},
	                         path_mode='COPY', embed_textures=True, apply_scale_options='FBX_SCALE_UNITS', add_leaf_bones=False, bake_anim=False)


def main(out, png):
	VK.PIECES = pieces()
	VK.BUILD = GROUPS
	VK.SCALE = {k: 1.0 for k in GROUPS}
	p = VK.main(out)
	ground(out, png)
	return p


if __name__ == "__main__" and "--" in sys.argv:
	a = sys.argv[sys.argv.index("--") + 1:]
	main(a[0], a[1])
