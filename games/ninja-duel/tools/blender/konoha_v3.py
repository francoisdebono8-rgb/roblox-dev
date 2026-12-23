# (23/12, 14 h, François in his v2 village: « on n'a plus ce côté arène de Konoha, entouré par des gros
# murs. La porte d'entrée n'est plus rouge, plus si grande… on ne reconnaît aucun bâtiment iconique :
# l'académie, l'hôpital, même le bâtiment des Hokage très mal fait… pas les textures d'eau, les ponts
# sont à plat… couleurs trop vives ».) What this script models, in his village's frame (x east, y north,
# 1 unit = 1 stud) and his kit's materials (names = his; new plain lacquers uni_*):
#   - THE WALL: a ring 857 studs round, 110 high, 24 thick, a walkway between two tiled parapets,
#     stone footing, pilasters inside and out: the arena that holds the village;
#   - THE GREAT GATE (south) and the two side gates: red lacquered pillars and lintel under a deep
#     tiled roof, the two huge green doors open inward, a blank signboard (no lettering), a guard booth;
#   - THE HOKAGE RESIDENCE: the great red drum on its plinth, two rows of windows, a tiled ring roof,
#     the upper drum with the white disc where the work paints its sign (blank: no lettering), the
#     stepped roof, the mast; two cream annexes; its plaza;
#   - THE ACADEMY: the long three-storey hall under a deep orange roof, its central tower, the red disc
#     on its face, the porch, the yard, the swing tree, the training posts;
#   - THE HOSPITAL: the tall pale block and its two towers, rows of windows, the flat roof of the work's
#     rooftop duel (rails, water tanks on legs, the stair hut), the entrance canopy;
#   - THE BRIDGES: arched, lacquered rails, where his streets cross his river.
# Every face gets box-projected UVs at its texture's size (a tile, a plank, a stone stays the size it
# is next to a 5-stud body). Exports one FBX + manifest; konoha_v2_luau.py adds them to the game.
#   python3 konoha_v3.py <out dir> [render]
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix

OUT = sys.argv[-1] if not sys.argv[-1] == "render" else sys.argv[-2]
RENDER = sys.argv[-1] == "render"
os.makedirs(OUT, exist_ok=True)
KIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "reports", "village", "konoha-v2-2026-12-23")
TILE = {"tuile": 7, "tole": 8, "toit_planches": 9, "enduit": 16, "bois": 9, "dallage": 12, "brique": 10,
        "roche": 40, "terre": 24, "herbe": 12, "feuillage": 10}


def tile_of(mat):
	for k, v in TILE.items():
		if mat.startswith(k):
			return v
	return 10


OBJ = {}   # object name -> {mat: bmesh}


def bm_of(obj, mat):
	d = OBJ.setdefault(obj, {})
	if mat not in d:
		d[mat] = bmesh.new()
	return d[mat]


def add_geom(obj, mat, build, M=Matrix.Identity(4)):
	"""build(bm) creates geometry in a temp bmesh; it is transformed by M and merged."""
	t = bmesh.new()
	build(t)
	t.transform(M)
	me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free()
	bm_of(obj, mat).from_mesh(me)
	bpy.data.meshes.remove(me)


def box(obj, mat, c, s, rz=0.0, M=Matrix.Identity(4)):
	def b(t):
		bmesh.ops.create_cube(t, size=1)
		t.transform(Matrix.Diagonal((s[0], s[1], s[2], 1)))
	add_geom(obj, mat, b, M @ Matrix.Translation(c) @ Matrix.Rotation(rz, 4, 'Z'))


def cyl(obj, mat, c, r, h, seg=32, r2=None, M=Matrix.Identity(4), rx=0.0, caps=True):
	def b(t):
		bmesh.ops.create_cone(t, cap_ends=caps, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
	add_geom(obj, mat, b, M @ Matrix.Translation(c) @ Matrix.Rotation(rx, 4, 'X'))


def tube(obj, mat, c, r_out, r_in, h, seg=48, M=Matrix.Identity(4), a0=0.0, a1=2 * math.pi):
	"""A thick ring (a drum's wall, a roof's lip) from z=c.z-h/2 to +h/2, optionally an arc."""
	def b(t):
		n = seg
		full = abs(a1 - a0 - 2 * math.pi) < 1e-6
		ks = range(n) if full else range(n + 1)
		ob, ot, ib, it = [], [], [], []
		for i in ks:
			a = a0 + (a1 - a0) * i / n
			ca, sa = math.cos(a), math.sin(a)
			ob.append(t.verts.new((r_out * ca, r_out * sa, -h / 2))); ot.append(t.verts.new((r_out * ca, r_out * sa, h / 2)))
			ib.append(t.verts.new((r_in * ca, r_in * sa, -h / 2))); it.append(t.verts.new((r_in * ca, r_in * sa, h / 2)))
		m = len(ob)
		for i in range(m if full else m - 1):
			j = (i + 1) % m
			t.faces.new((ob[i], ob[j], ot[j], ot[i])); t.faces.new((ib[j], ib[i], it[i], it[j]))
			t.faces.new((ot[i], ot[j], it[j], it[i])); t.faces.new((ib[i], ib[j], ob[j], ob[i]))
		if not full:
			t.faces.new((ob[0], ot[0], it[0], ib[0])); t.faces.new((ob[-1], ib[-1], it[-1], ot[-1]))
		bmesh.ops.recalc_face_normals(t, faces=t.faces[:])
	add_geom(obj, mat, b, M @ Matrix.Translation(c))


def hip(obj, mat, c, w, d, h, over, M=Matrix.Identity(4), top=.0):
	"""A hip roof with equal slopes: a base w x d plus eaves, rising h to a ridge along the long side."""
	def b(t):
		W, D = w / 2 + over, d / 2 + over
		if W >= D:
			rw, rd = max(W - D, W * .04), D * .04
		else:
			rw, rd = W * .04, max(D - W, D * .04)
		bot = [t.verts.new((sx * W, sy * D, 0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
		tp = [t.verts.new((sx * rw, sy * rd, h)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
		for i in range(4):
			j = (i + 1) % 4
			t.faces.new((bot[i], bot[j], tp[j], tp[i]))
		t.faces.new(list(reversed(bot)))
		t.faces.new(tp)
		bmesh.ops.recalc_face_normals(t, faces=t.faces[:])
	add_geom(obj, mat, b, M @ Matrix.Translation(c))


def window_row(obj, M, y, z, x0, x1, n, w=6, h=8, face=-1):
	"""A row of windows on the face y (local), facing `face` (-1: -y, +1: +y): frame, sill, dark pane."""
	for i in range(n):
		x = x0 + (x1 - x0) * (i + .5) / n
		box(obj, "bois_sombre", (x, y + face * .6, z), (w + 1.4, 1.0, h + 1.4), M=M)
		box(obj, "uni_vitre", (x, y + face * 1.15, z), (w, .3, h), M=M)
		box(obj, "bois_sombre", (x, y + face * 1.6, z - h / 2 - .9), (w + 2.4, 1.6, .7), M=M)


def ring_windows(obj, c, r, z, n, w=6, h=8, a0=0.0, skip=None):
	for i in range(n):
		a = a0 + 2 * math.pi * i / n
		if skip and skip(a):
			continue
		M = Matrix.Translation((c[0] + r * math.cos(a), c[1] + r * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		box(obj, "bois_sombre", (0, -.6, z), (w + 1.4, 1.2, h + 1.4), M=M)
		box(obj, "uni_vitre", (0, -1.2, z), (w, .3, h), M=M)


# ------------------------------------------------------------------------------------------ the wall
R_WALL, T_WALL, H_WALL = 857.0, 24.0, 110.0
GATES = {"sud": (-math.pi / 2, 1.0), "ouest": (math.pi, .78), "est": (0.0, .78)}


def wall():
	n = 360
	gap = {k: (a, (62 * s + 10) / R_WALL) for k, (a, s) in GATES.items()}
	for i in range(n):
		a = 2 * math.pi * i / n
		def ang_d(x, y): return abs((x - y + math.pi) % (2 * math.pi) - math.pi)
		if any(ang_d(a, g[0]) < g[1] for g in gap.values()):
			continue
		sector = "mur_%d" % (i * 8 // n)
		L = 2 * math.pi * R_WALL / n + .6
		M = Matrix.Translation((R_WALL * math.cos(a), R_WALL * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		# local: x along the wall, y radial OUTWARD is -y here (rotation a+90: local -y points to the centre?)
		box(sector, "dallage", (0, 0, 8), (L, T_WALL + 6, 16), M=M)
		box(sector, "enduit_creme", (0, 0, 16 + (H_WALL - 22) / 2), (L, T_WALL, H_WALL - 22), M=M)
		box(sector, "bois_sombre", (0, 0, H_WALL - 4.5), (L, T_WALL + 1.2, 3), M=M)
		box(sector, "dallage", (0, 0, H_WALL - 2.5), (L, T_WALL - 1, 1), M=M)    # the walkway
		for s in (-1, 1):
			box(sector, "enduit_creme", (0, s * (T_WALL / 2 - 1.5), H_WALL + 2.5), (L, 3, 7), M=M)
			box(sector, "tuile_brun_rouge", (0, s * (T_WALL / 2 - 1.5), H_WALL + 6.6), (L, 5.2, 1.4), M=M)
		if i % 6 == 0:
			for s in (-1, 1):
				box(sector, "enduit_creme", (0, s * (T_WALL / 2 + 3), 16 + (H_WALL - 26) / 2), (9, 6, H_WALL - 26), M=M)
				box(sector, "bois_sombre", (0, s * (T_WALL / 2 + 3.2), H_WALL - 9), (10, 6.6, 2), M=M)
		if i % 12 == 6:
			# a lantern post on the walkway
			box(sector, "bois_sombre", (0, 0, H_WALL + 4), (1.2, 1.2, 10), M=M)
			box(sector, "uni_lanterne", (0, 0, H_WALL + 8), (2.4, 2.4, 3.2), M=M)


def gate(key):
	a, s = GATES[key]
	obj = "porte_" + key
	# local frame: x along the wall, -y toward the outside, +y toward the village
	M = Matrix.Translation((R_WALL * math.cos(a), R_WALL * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z') @ Matrix.Diagonal((s, s, s, 1))
	W0, H0 = 100.0, 96.0
	D = T_WALL + 18
	for sx in (-1, 1):
		x = sx * (W0 / 2 + 16)
		box(obj, "dallage", (x, 0, 7), (36, D + 6, 14), M=M)
		box(obj, "uni_laque_rouge", (x, 0, 14 + (H0 + 8) / 2), (32, D, H0 + 8), M=M)
		for k in range(4):
			box(obj, "bois_sombre", (x, 0, 30 + k * 22), (32.8, D + .8, 2.2), M=M)
		# the wall's end, tied into the pillar
		box(obj, "enduit_creme", (sx * (W0 / 2 + 44), 0, 16 + (H_WALL - 22) / 2), (24, T_WALL, H_WALL - 22), M=M)
		box(obj, "dallage", (sx * (W0 / 2 + 44), 0, 8), (24, T_WALL + 6, 16), M=M)
	# lintel, beams, the roof
	box(obj, "uni_laque_rouge", (0, 0, H0 + 14 + 7), (W0 + 64, D + 2, 14), M=M)
	box(obj, "bois_sombre", (0, 0, H0 + 14 + 15), (W0 + 72, D + 6, 2.4), M=M)
	box(obj, "uni_laque_rouge", (0, 0, H0 + 8), (W0 + 4, D - 6, 4), M=M)
	hip(obj, "tuile_brun_rouge", (0, 0, H0 + 30), W0 + 64, D, 26, 14, M=M)
	box(obj, "bois_sombre", (0, 0, H0 + 29.4), (W0 + 94, D + 30, 1.4), M=M)
	box(obj, "tuile_brun_rouge", (0, 0, H0 + 56.5), (W0 * .55, 3, 2.5), M=M)
	for sx in (-1, 1):
		cyl(obj, "tuile_brun_rouge", (sx * (W0 * .275 + 1), 0, H0 + 58.5), 1.6, 5, seg=8, r2=.4, M=M)
	# the blank signboard on both faces, framed in red
	for fy in (-1, 1):
		box(obj, "uni_laque_rouge", (0, fy * (D / 2 + 1.2), H0 + 21), (64, 1.4, 16), M=M)
		box(obj, "bois_sombre", (0, fy * (D / 2 + 1.9), H0 + 21), (58, 1.0, 12), M=M)
	# the doors, open toward the village, with iron bands and studs
	for sx in (-1, 1):
		hinge = Matrix.Translation((sx * W0 / 2, D / 2 - 4, 0)) @ Matrix.Rotation(-sx * math.radians(78), 4, 'Z')
		Md = M @ hinge
		box(obj, "uni_laque_verte", (-sx * W0 / 4, 0, H0 / 2 + .2), (W0 / 2 - .5, 3.2, H0), M=Md)
		for k in range(5):
			box(obj, "uni_fer", (-sx * W0 / 4, 0, 10 + k * 19), (W0 / 2, 3.8, 1.6), M=Md)
		for k in range(3):
			for j in range(4):
				cyl(obj, "uni_fer", (-sx * (6 + j * 11), -2.0, 20 + k * 28), .9, .8, seg=8, M=Md, rx=math.pi / 2)
	# the guard booth inside, on the left
	bx = -(W0 / 2 + 30)
	box(obj, "bois_clair", (bx, D / 2 + 30, 7), (22, 16, 14), M=M)
	box(obj, "uni_vitre", (bx + 11.2, D / 2 + 30, 8), (.4, 10, 5), M=M)
	hip(obj, "tuile_brun_rouge", (bx, D / 2 + 30, 14), 22, 16, 6, 2.5, M=M)


# --------------------------------------------------------------------------------- the Hokage residence
def hokage():
	obj = "hokage"
	cx, cy = 0.0, 725.7
	M = Matrix.Translation((cx, cy, 0))
	cyl(obj, "dallage", (0, -20, .35), 100, .7, seg=64, M=M)
	cyl(obj, "dallage", (0, 0, 2.5), 62, 5, seg=64, M=M)
	cyl(obj, "enduit_rouge", (0, 0, 5 + 21), 56, 42, seg=64, M=M)
	cyl(obj, "bois_sombre", (0, 0, 5.6), 56.8, 1.4, seg=64, M=M)
	for z in (15, 32):
		ring_windows(obj, (cx, cy), 56, z, 26, w=5, h=8, skip=lambda a: abs(a + math.pi / 2) < .22 and z == 15)
		cyl(obj, "bois_sombre", (0, 0, z - 6), 56.9, 1.2, seg=64, M=M)
	# the ring roof
	cyl(obj, "tuile_brun_rouge", (0, 0, 50), 64, 6, seg=64, r2=50, M=M)
	tube(obj, "bois_sombre", (0, 0, 47), 64.4, 62, 1.6, seg=64, M=M)
	# upper drum, its windows, the blank white disc facing the avenue
	cyl(obj, "enduit_rouge", (0, 0, 53 + 14), 46, 28, seg=64, M=M)
	ring_windows(obj, (cx, cy), 46, 66, 20, w=5, h=7, skip=lambda a: abs(a + math.pi / 2) < .45)
	Md = M @ Matrix.Translation((0, -46.6, 66)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
	# (R_x(90) turns the disc's z to -y: +z is the outside)
	cyl(obj, "uni_laque_rouge", (0, 0, 0), 17.5, 1.6, seg=40, M=Md)
	cyl(obj, "uni_disque", (0, 0, .7), 15.5, 1.6, seg=40, M=Md)
	# the stepped roof, the lantern drum, the mast
	cyl(obj, "tuile_brun_rouge", (0, 0, 84), 52, 6, seg=64, r2=30, M=M)
	tube(obj, "bois_sombre", (0, 0, 81), 52.4, 50, 1.4, seg=64, M=M)
	cyl(obj, "enduit_creme", (0, 0, 91), 24, 10, seg=48, M=M)
	ring_windows(obj, (cx, cy), 24, 91, 12, w=4, h=5)
	cyl(obj, "tuile_brun_rouge", (0, 0, 98), 28, 4, seg=48, r2=10, M=M)
	# (ND-A59: two crossbars on the mast read as a cross) a bare mast and its cap
	cyl(obj, "uni_fer", (0, 0, 115), .9, 30, seg=8, M=M)
	# the door and porch, the steps
	box(obj, "uni_laque_verte", (0, -56.2, 14), (14, 1, 18), M=M)
	box(obj, "uni_laque_rouge", (0, -66, 25), (30, 22, 2), M=M)
	for sx in (-1, 1):
		box(obj, "uni_laque_rouge", (sx * 13, -74, 12.5), (2, 2, 25), M=M)
	for k in range(5):
		box(obj, "dallage", (0, -64 - k * 3, 4.5 - k * 1), (34, 3, 1), M=M)
	# the annexes
	for sx in (-1, 1):
		Ma = M @ Matrix.Translation((sx * 88, 4, 0))
		box(obj, "enduit_creme", (0, 0, 16), (44, 36, 32), M=Ma)
		for z in (8, 19, 29):
			window_row(obj, Ma, -18, z, -20, 20, 5, w=4.4, h=6)
			box(obj, "bois_sombre", (0, 0, z - 5.5), (44.6, 36.6, 1), M=Ma)
		box(obj, "tole_bleue", (0, 0, 32.6), (48, 40, 1.2), M=Ma)
		box(obj, "enduit_creme", (0, 0, 34.4), (44, 36, 2.4), M=Ma)
		# the walkway to the drum
		box(obj, "bois_sombre", (-sx * 25, -4, 26), (12, 8, 1.2), M=Ma)


# ------------------------------------------------------------------------------------------ the academy
def academy():
	obj = "academie"
	M = Matrix.Translation((-231.1, 679.3, 0))
	box(obj, "terre_battue", (0, -82, .15), (150, 80, .3), M=M)
	box(obj, "dallage", (0, 0, 1.5), (128, 50, 3), M=M)
	box(obj, "enduit_creme", (0, 0, 3 + 18), (120, 44, 36), M=M)
	for k, z in enumerate((3, 15, 27)):
		box(obj, "bois_sombre", (0, 0, z + .6), (120.8, 44.8, 1.2), M=M)
		for fy in (-1, 1):
			window_row(obj, M, fy * 22, z + 7, -56, -18, 4, w=5, h=7, face=fy)
			window_row(obj, M, fy * 22, z + 7, 18, 56, 4, w=5, h=7, face=fy)
	box(obj, "bois_sombre", (0, 0, 39.4), (121, 45, 1.4), M=M)
	hip(obj, "tuile_orange", (0, 0, 40), 120, 44, 18, 6, M=M)
	# the central tower
	box(obj, "enduit_creme", (0, -4, 3 + 26), (34, 40, 52), M=M)
	for z in (12, 24, 36, 48):
		window_row(obj, M, -24, z, -10, 10, 2, w=5, h=7)
	hip(obj, "tuile_orange", (0, -4, 55), 34, 40, 16, 5, M=M)
	Md = M @ Matrix.Translation((0, -24.4, 44)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
	cyl(obj, "uni_disque", (0, 0, 0), 9, 1.2, seg=32, M=Md)
	cyl(obj, "uni_laque_rouge", (0, 0, .6), 7.5, 1.2, seg=32, M=Md)
	# the porch
	box(obj, "uni_laque_rouge", (0, -32, 16), (26, 16, 1.6), M=M)
	hip(obj, "tuile_orange", (0, -32, 16.8), 26, 16, 5, 2, M=M)
	for sx in (-1, 1):
		box(obj, "uni_laque_rouge", (sx * 11, -38, 8.5), (1.8, 1.8, 15), M=M)
	box(obj, "uni_porte", (0, -24.2, 9), (10, .6, 12), M=M)
	# the swing tree and the posts
	Mt = M @ Matrix.Translation((52, -70, 0))
	cyl(obj, "bois_sombre", (0, 0, 15), 3.2, 30, seg=12, r2=2.2, M=Mt)
	for (dx, dy, dz, r) in ((0, 0, 34, 13), (-9, 4, 30, 10), (9, -3, 31, 10), (2, 8, 38, 9)):
		def sph(t, r=r):
			bmesh.ops.create_icosphere(t, subdivisions=2, radius=r)
			t.transform(Matrix.Diagonal((1, 1, .75, 1)))
		add_geom(obj, "feuillage", sph, Mt @ Matrix.Translation((dx, dy, dz)))
	box(obj, "bois_sombre", (-9, 0, 24), (18, 1.6, 1.6), M=Mt)
	for sx in (-1, 1):
		box(obj, "uni_corde", (-14 + sx * 2.2, 0, 16), (.25, .25, 16), M=Mt)
	box(obj, "bois_clair", (-14, 0, 8), (6, 1.6, .5), M=Mt)
	for i in range(5):
		cyl(obj, "bois_sombre", (-50 + i * 10, -100, 5), 1.2, 10, seg=10, M=M)


# ------------------------------------------------------------------------------------------ the hospital
def hospital():
	obj = "hopital"
	M = Matrix.Translation((-105.4, 496.4, 0))
	box(obj, "dallage", (0, -10, .2), (170, 90, .4), M=M)
	parts = [((0, 0), (110, 46, 56), 5), ((-70, 4), (34, 54, 66), 6), ((70, 4), (34, 54, 66), 6)]
	for (x, y), (w, d, h), floors in parts:
		Mb = M @ Matrix.Translation((x, y, 0))
		box(obj, "enduit_blanc", (0, 0, h / 2), (w, d, h), M=Mb)
		box(obj, "dallage", (0, 0, 1.2), (w + 2, d + 2, 2.4), M=Mb)
		fh = h / floors
		for k in range(floors):
			z = fh * k + fh * .55
			n = int(w / 9)
			window_row(obj, Mb, -d / 2, z, -w / 2 + 3, w / 2 - 3, n, w=4.6, h=fh * .5)
			window_row(obj, Mb, d / 2, z, -w / 2 + 3, w / 2 - 3, n, w=4.6, h=fh * .5, face=1)
			box(obj, "tole_bleue", (0, 0, fh * (k + 1) - .2), (w + .8, d + .8, .9), M=Mb)
		# the flat roof: parapet, rails
		box(obj, "enduit_blanc", (0, -d / 2 + .8, h + 1.5), (w, 1.6, 3), M=Mb)
		box(obj, "enduit_blanc", (0, d / 2 - .8, h + 1.5), (w, 1.6, 3), M=Mb)
		box(obj, "enduit_blanc", (-w / 2 + .8, 0, h + 1.5), (1.6, d, 3), M=Mb)
		box(obj, "enduit_blanc", (w / 2 - .8, 0, h + 1.5), (1.6, d, 3), M=Mb)
		for sy in (-1, 1):
			box(obj, "uni_fer", (0, sy * (d / 2 - .8), h + 6), (w, .3, .3), M=Mb)
			for i in range(int(w / 4)):
				box(obj, "uni_fer", (-w / 2 + 2 + i * 4, sy * (d / 2 - .8), h + 4.5), (.25, .25, 3), M=Mb)
	# the rooftop of the work's duel: water tanks on legs, the stair hut
	Mr = M @ Matrix.Translation((0, 0, 56))
	for (x, y) in ((-30, 6), (-12, 6), (28, -6)):
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(obj, "uni_fer", (x + sx * 3, y + sy * 3, 4), (.6, .6, 8), M=Mr)
		cyl(obj, "tole_bleue", (x, y, 12.5), 5, 9, seg=24, M=Mr)
		cyl(obj, "uni_fer", (x, y, 17.5), 5.2, 1, seg=24, r2=3, M=Mr)
	box(obj, "enduit_blanc", (40, 10, 5), (14, 12, 10), M=Mr)
	box(obj, "uni_porte", (40, 3.9, 4), (4, .4, 7), M=Mr)
	box(obj, "tole_bleue", (40, 10, 10.6), (16, 14, 1.2), M=Mr)
	# the entrance canopy
	box(obj, "tole_bleue", (0, -34, 14), (40, 20, 1.2), M=M)
	for sx in (-1, 1):
		box(obj, "uni_fer", (sx * 18, -42, 7), (1, 1, 14), M=M)
	box(obj, "uni_vitre", (0, -23.2, 7), (16, .4, 11), M=M)


# ------------------------------------------------------------------------------------------ the bridges
def river_normal(x, y):
	plan = json.load(open(os.path.join(KIT, "konoha_plan.json")))
	pts = [(p[0] * 25 / 7, p[1] * 25 / 7) for p in plan["riviere"]["points"]]
	best = (1e9, None)
	for a, b in zip(pts, pts[1:]):
		ax, ay = b[0] - a[0], b[1] - a[1]
		L2 = ax * ax + ay * ay
		t = max(0, min(1, ((x - a[0]) * ax + (y - a[1]) * ay) / L2))
		px, py = a[0] + ax * t, a[1] + ay * t
		d = math.hypot(x - px, y - py)
		if d < best[0]:
			best = (d, math.atan2(ay, ax))
	return best[1] + math.pi / 2


def bridges():
	for k, p in enumerate(json.load(open(os.path.join(KIT, "ponts.json")))):
		obj = "pont_v3_%d" % k
		x, y = p["c"]
		ang = river_normal(x, y)
		M = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(ang, 4, 'Z')
		span, width, rise = 70.0, 24.0, 7.0
		n = 20
		for i in range(n):
			t0, t1 = i / n, (i + 1) / n
			x0, x1 = -span / 2 + span * t0, -span / 2 + span * t1
			z0, z1 = rise * math.sin(math.pi * t0), rise * math.sin(math.pi * t1)
			L = math.hypot(x1 - x0, z1 - z0)
			pitch = math.atan2(z1 - z0, x1 - x0)
			Ms = M @ Matrix.Translation(((x0 + x1) / 2, 0, (z0 + z1) / 2 + .6)) @ Matrix.Rotation(-pitch, 4, 'Y')
			box(obj, "bois_sombre", (0, 0, 0), (L + .15, width, 1.0), M=Ms)
			for s in (-1, 1):
				box(obj, "uni_laque_rouge", (0, s * (width / 2 - .5), 3.4), (L + .2, .8, .6), M=Ms)
				box(obj, "bois_sombre", (0, s * (width / 2 + .3), -.6), (L + .2, .8, 1.6), M=Ms)
			if i % 3 == 0:
				for s in (-1, 1):
					box(obj, "uni_laque_rouge", (0, s * (width / 2 - .5), 2), (.9, .9, 3.6), M=Ms)
		for s in (-1, 1):
			for sx in (-1, 1):
				Mp = M @ Matrix.Translation((sx * span / 2, s * (width / 2 - .5), 0))
				box(obj, "uni_laque_rouge", (0, 0, 2.6), (1.4, 1.4, 5.2), M=Mp)
				cyl(obj, "uni_laiton", (0, 0, 5.6), .9, 1.2, seg=10, r2=.2, M=Mp)


# -------------------------------------------------------------------------------------------- export
def uv_box(me, size):
	uv = me.uv_layers.new(name="UVMap")
	for poly in me.polygons:
		n = poly.normal
		ax = max(range(3), key=lambda i: abs(n[i]))
		for li in poly.loop_indices:
			co = me.vertices[me.loops[li].vertex_index].co
			if ax == 0: u, v = co.y, co.z
			elif ax == 1: u, v = co.x, co.z
			else: u, v = co.x, co.y
			uv.data[li].uv = (u / size, v / size)


def build_all():
	wall()
	for k in GATES:
		gate(k)
	hokage(); academy(); hospital(); bridges()


SPLIT = ("uni_vitre", "bois_sombre", "uni_fer", "uni_laque_rouge", "dallage", "uni_lanterne")


def split_islands(bm, cell=28.0):
	"""(ND-A58: the hospital's windows came out as three big blue sheets: Roblox's distance LOD of one
	mesh made of a hundred loose panes fills the gaps between them) loose pieces regrouped by cells of
	`cell` studs, each cell its own mesh: the LOD of a cell cannot sheet over a whole facade."""
	bm.faces.ensure_lookup_table()
	seen, groups = set(), {}
	for f in bm.faces:
		if f.index in seen:
			continue
		stack, isl = [f], []
		seen.add(f.index)
		while stack:
			g = stack.pop(); isl.append(g)
			for e in g.edges:
				for h in e.link_faces:
					if h.index not in seen:
						seen.add(h.index); stack.append(h)
		c = sum((g.calc_center_median() for g in isl), Vector()) / len(isl)
		k = (int(c.x // cell), int(c.y // cell), int(c.z // cell))
		groups.setdefault(k, []).extend(g.index for g in isl)
	out = []
	for k, idx in groups.items():
		keep = set(idx)
		t = bm.copy()
		t.faces.ensure_lookup_table()
		bmesh.ops.delete(t, geom=[f for f in t.faces if f.index not in keep], context='FACES')
		bmesh.ops.delete(t, geom=[v for v in t.verts if not v.link_faces], context='VERTS')
		out.append(t)
	return out


def export():
	scn = bpy.context.scene
	objs = []
	for name, mats in list(OBJ.items()):
		for mat, bm in list(mats.items()):
			if mat in SPLIT and not name.startswith("mur_"):
				bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
				parts = split_islands(bm)
				if len(parts) > 1:
					del mats[mat]
					for i, t in enumerate(parts):
						OBJ.setdefault(name + "_c%d" % i, {})[mat] = t
	for name, mats in OBJ.items():
		for mat, bm in mats.items():
			bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
			vs = bm.verts
			if not vs:
				continue
			cen = sum((v.co for v in vs), Vector()) / len(vs)
			bm.transform(Matrix.Translation(-cen))
			me = bpy.data.meshes.new(name + "__" + mat); bm.to_mesh(me)
			uv_box_world(me, tile_of(mat), cen)
			m = bpy.data.materials.get("KN_" + mat) or bpy.data.materials.new("KN_" + mat)
			me.materials.append(m)
			ob = bpy.data.objects.new(name + "__" + mat, me)
			ob.matrix_world = Matrix.Translation(cen)
			scn.collection.objects.link(ob)
			objs.append(ob)
	manifest = {"parts": []}
	bpy.ops.object.select_all(action='DESELECT')
	for ob in objs:
		ob.select_set(True)
		manifest["parts"].append({"name": ob.name, "tris": sum(len(p.vertices) - 2 for p in ob.data.polygons)})
	bpy.context.view_layer.objects.active = objs[0]
	fn = os.path.join(OUT, "konoha_v3.fbx")
	bpy.ops.export_scene.fbx(filepath=fn, use_selection=True, object_types={'MESH'}, apply_scale_options='FBX_SCALE_UNITS',
	                         add_leaf_bones=False, bake_anim=False, mesh_smooth_type='FACE', path_mode='STRIP')
	json.dump(manifest, open(os.path.join(OUT, "manifest_v3.json"), "w"))
	print("parts", len(objs), "max tris", max(p["tris"] for p in manifest["parts"]), "bytes", os.path.getsize(fn))
	return objs


def uv_box_world(me, size, off):
	"""UVs from world coordinates, so neighbouring pieces' textures line up."""
	uv = me.uv_layers.new(name="UVMap")
	for poly in me.polygons:
		n = poly.normal
		ax = max(range(3), key=lambda i: abs(n[i]))
		for li in poly.loop_indices:
			co = me.vertices[me.loops[li].vertex_index].co + off
			if ax == 0: u, v = co.y, co.z
			elif ax == 1: u, v = co.x, co.z
			else: u, v = co.x, co.y
			uv.data[li].uv = (u / size, v / size)


def look(objs):
	"""A quick look in Blender with his textures on the UVs (not the game: the game is the check)."""
	TEX = "/tmp/kitv2/x/textures"
	for ob in objs:
		mat = ob.name.split("__")[1]
		m = ob.data.materials[0]
		m.use_nodes = True
		nt = m.node_tree
		b = nt.nodes.get("Principled BSDF")
		p = os.path.join(TEX, mat + "_ALB.png")
		if os.path.exists(p):
			t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p, check_existing=True)
			nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
		else:
			col = {"uni_laque_rouge": (150, 52, 40), "uni_laque_verte": (62, 98, 74), "uni_fer": (60, 60, 62), "uni_vitre": (40, 52, 60),
			       "uni_disque": (226, 220, 204), "uni_lanterne": (230, 120, 60), "uni_porte": (90, 64, 44), "uni_corde": (170, 150, 110), "uni_laiton": (170, 140, 70)}.get(mat, (200, 200, 200))
			b.inputs["Base Color"].default_value = (*[(c / 255) ** 2.2 for c in col], 1)
	scn = bpy.context.scene
	scn.render.engine = 'CYCLES'; scn.cycles.samples = 16; scn.cycles.use_denoising = True
	scn.render.resolution_x, scn.render.resolution_y = 1200, 750
	wd = bpy.data.worlds.new("w"); scn.world = wd; wd.use_nodes = True
	wd.node_tree.nodes["Background"].inputs["Color"].default_value = (.5, .7, .95, 1)
	wd.node_tree.nodes["Background"].inputs["Strength"].default_value = .8
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); scn.collection.objects.link(sun)
	sun.data.energy = 3.5; sun.rotation_euler = (math.radians(50), 0, math.radians(30))
	g = bpy.data.objects.new("g", bpy.data.meshes.new("g")); scn.collection.objects.link(g)
	bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=1200); bm.to_mesh(g.data)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
	cam.data.clip_end = 5000
	for name, loc, tgt, lens in (("gate", (60, -1050, 40), (0, -857, 60), 24), ("hokage", (40, 470, 40), (0, 725, 50), 24),
	                             ("academie", (-160, 560, 30), (-231, 679, 25), 24), ("hopital", (-60, 380, 25), (-105, 496, 35), 24),
	                             ("mur", (0, -600, 60), (400, -800, 60), 24)):
		cam.location = loc; cam.data.lens = lens
		cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
		scn.render.filepath = os.path.join(OUT, "look_" + name + ".png")
		bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o)
	build_all()
	objs = export()
	if RENDER:
		look(objs)
