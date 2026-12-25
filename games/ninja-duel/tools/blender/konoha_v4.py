# (24/12, 00 h 22, François on v3 in the game: « je reconnais pas full Konoha… Konoha, il y a 3 petits
# endroits et sur le haut du toit tu dois pouvoir combattre. C'est grand… les persos, ils doivent être en
# dessous d'une seule fenêtre. Et la palette de couleurs fait un peu trop générique… 5-6 lieux où ça se
# tape… ça doit être beau et agréable… le style lollipop c'est bien, mais il faut qu'on ajoute notre
# patte, animé, cartoon ».) His answers: the eight places (the Hokage's roof, the hospital's roof,
# Ichiraku's street, training ground 3, the academy and its yard, the Chûnin stadium, the cliff - bare -,
# the Uchiha quarter); ink outlines, painted shadows, the anime's palette.
# This script keeps konoha_v3.py's wall, gates and bridges and its helpers, and builds the places
# BIGGER than a house (a window taller than a body: 8 x 10 and more; a storey 18-20), with roofs made
# to fight on (flat decks, parapets you can stand on, no clutter in the middle).
#   python3 konoha_v4.py <out dir> [render]
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import konoha_v3 as K
from konoha_v3 import box, cyl, tube, hip, add_geom, OBJ

OUT, RENDER = K.OUT, K.RENDER

# the anime's palette, over his textures (a multiplier on his albedo; konoha_v4_tex.py bakes the same)
TINT = {
	"enduit_rouge": (1.18, .86, .72),     # the Hokage's orange-red, not a brick red
	"toit_planches": (1.10, .98, .80),    # the ochre plank rings
	"enduit_creme": (1.05, 1.0, .90),
	"enduit_blanc": (1.0, .96, 1.05),    # the hospital's pale lilac
	"tuile_orange": (1.08, .96, .86),
	"tole_turquoise": (.95, 1.04, 1.04),
}
INK = "encre"
K.SPLIT = K.SPLIT + (INK,)   # (21 k triangles of ink on the Hokage: over Roblox's 20 k) in cells like the windows


def win(obj, M, c, w, h, face=-1, frame="bois_sombre"):
	"""One window on a flat face (local x along the face, y = the face): frame, pane, sill."""
	x, y, z = c
	box(obj, frame, (x, y + face * .7, z), (w + 2, 1.2, h + 2), M=M)
	box(obj, "uni_vitre", (x, y + face * 1.35, z), (w, .3, h), M=M)
	box(obj, frame, (x, y + face * 1.9, z - h / 2 - 1.2), (w + 3, 2.2, 1.0), M=M)


def ring_win(obj, M, r, z, n, w, h, skip=None, a0=0.0):
	for i in range(n):
		a = a0 + 2 * math.pi * i / n
		if skip and skip(a):
			continue
		Mw = M @ Matrix.Translation((r * math.cos(a), r * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		box(obj, "bois_sombre", (0, -.7, z), (w + 2, 1.4, h + 2), M=Mw)
		box(obj, "uni_vitre", (0, -1.4, z), (w, .3, h), M=Mw)


def eave(obj, M, z, r_in, r_out, drop, mat="toit_planches", seg=72):
	"""A ring of sloping planks around a drum (the residence's ochre rings): from r_in at z down to r_out."""
	cyl(obj, mat, (0, 0, z - drop / 2), r_out, drop, seg=seg, r2=r_in, M=M)
	tube(obj, "bois_sombre", (0, 0, z - drop - .5), r_out + .3, r_out - 1.5, 1.2, seg=seg, M=M)


def deck(obj, M, z, r, parapet=3.5, mat="toit_planches"):
	"""A flat round roof to fight on: the floor, a parapet you can stand on, its cap."""
	cyl(obj, mat, (0, 0, z + .5), r, 1.0, seg=72, M=M)
	tube(obj, "enduit_rouge", (0, 0, z + 1 + parapet / 2), r, r - 2, parapet, seg=72, M=M)
	tube(obj, "bois_sombre", (0, 0, z + 1 + parapet + .4), r + .4, r - 2.4, .8, seg=72, M=M)


def tank(obj, M, x, y, z, r=5, h=9):
	"""A rooftop water tank on legs: the work's Konoha has them everywhere."""
	for sx in (-1, 1):
		for sy in (-1, 1):
			box(obj, "uni_fer", (x + sx * r * .6, y + sy * r * .6, z + 2.5), (.7, .7, 5), M=M)
	cyl(obj, "tole_bleue", (x, y, z + 5 + h / 2), r, h, seg=24, M=M)
	cyl(obj, "uni_fer", (x, y, z + 5 + h + .6), r + .2, 1.2, seg=24, r2=r * .55, M=M)


# --------------------------------------------------------------------------------- the Hokage residence
def hokage():
	"""The great round residence, three small round towers against it, and its roofs to fight on:
	the main deck (r 80, at 62) round the upper drum, the top deck (r 46, at 100), the three towers'
	decks (at 46) a jump below the main one."""
	obj = "hokage"
	cx, cy = 0.0, 725.7
	M = Matrix.Translation((cx, cy, 0))
	cyl(obj, "dallage", (0, -40, .35), 130, .7, seg=72, M=M)            # the plaza
	cyl(obj, "dallage", (0, 0, 2), 80, 4, seg=72, M=M)                   # the plinth
	# the main drum: three storeys of 20, windows 8 x 11 (a body is 5)
	R, H = 74.0, 62.0
	cyl(obj, "enduit_rouge", (0, 0, 4 + (H - 4) / 2), R, H - 4, seg=72, M=M)
	front = lambda a: abs(a + math.pi / 2) < .2
	for k, z in enumerate((14, 34, 54)):
		ring_win(obj, M, R, z, 28, 8, 11, skip=front if k == 0 else None)
		if k < 2:
			eave(obj, M, 24 + 20 * k, R, R + 7, 3.5)
	eave(obj, M, H + .2, R, R + 10, 5)
	deck(obj, M, H, R + 6)
	# the upper drum, the white disc facing the avenue (blank: no lettering)
	R2, H2 = 46.0, 38.0
	cyl(obj, "enduit_rouge", (0, 0, H + H2 / 2), R2, H2, seg=64, M=M)
	ring_win(obj, M, R2, H + 18, 18, 7, 10, skip=lambda a: abs(a + math.pi / 2) < .6)
	Md = M @ Matrix.Translation((0, -R2 - .6, H + 18)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
	cyl(obj, "uni_laque_rouge", (0, 0, 0), 16.5, 1.6, seg=48, M=Md)
	cyl(obj, "uni_disque", (0, 0, .7), 14.5, 1.6, seg=48, M=Md)
	eave(obj, M, H + H2 + .2, R2, R2 + 8, 4)
	deck(obj, M, H + H2, R2 + 4)
	# the lantern drum and its point
	cyl(obj, "enduit_creme", (0, 0, H + H2 + 9), 14, 14, seg=40, M=M)
	ring_win(obj, M, 14, H + H2 + 9, 10, 4, 6)
	cyl(obj, "toit_planches", (0, 0, H + H2 + 19), 19, 6, seg=40, r2=4, M=M)
	cyl(obj, "bois_sombre", (0, 0, H + H2 + 25), 1.4, 8, seg=10, r2=.3, M=M)
	# the door, its red porch, the steps
	box(obj, "uni_laque_verte", (0, -R - .3, 4 + 9), (14, 1.2, 18), M=M)
	box(obj, "bois_sombre", (0, -R - .2, 4 + 9), (17, 1.0, 21), M=M)
	box(obj, "uni_laque_rouge", (0, -R - 12, 27), (34, 24, 2), M=M)
	hip(obj, "toit_planches", (0, -R - 12, 28), 34, 24, 4, 2.5, M=M)
	for sx in (-1, 1):
		box(obj, "uni_laque_rouge", (sx * 15, -R - 22, 14), (2.4, 2.4, 26), M=M)
	for k in range(4):
		box(obj, "dallage", (0, -R - 4 - k * 3.4, 3.5 - k), (38, 3.4, 1), M=M)
	# the three small towers, half in the drum: two storeys of 20, their decks at 46
	for a in (math.radians(-172), math.radians(-8), math.radians(90)):
		r, h = 30.0, 44.0
		d = R + r - 14
		Mt = M @ Matrix.Translation((d * math.cos(a), d * math.sin(a), 0))
		cyl(obj, "enduit_rouge", (0, 0, h / 2), r, h, seg=48, M=Mt)
		cyl(obj, "dallage", (0, 0, 1.5), r + 2, 3, seg=48, M=Mt)
		out = lambda b, a=a: math.cos(b - a) < -.35          # the side against the drum
		for k, z in enumerate((11, 31)):
			ring_win(obj, Mt, r, z, 14, 7, 10, skip=out)
		eave(obj, Mt, 22, r, r + 5, 3)
		eave(obj, Mt, h + .2, r, r + 7, 4)
		deck(obj, Mt, h, r + 3)
		tank(obj, Mt, r * .35 * math.cos(a), r * .35 * math.sin(a), h + 1)
	# the tanks on the main deck, at its back: the front stays clear to fight
	for a in (math.radians(60), math.radians(120)):
		tank(obj, M, (R - 4) * math.cos(a), (R - 4) * math.sin(a), H + 1, r=6, h=10)



S = 25 / 7   # his plan is in metres


def tree(obj, M, x, y, h=34, r=13, mat="feuillage"):
	"""A big round tree you can stand in (trunk + three crowns)."""
	cyl(obj, "bois_sombre", (x, y, h * .45), r * .22, h * .9, seg=12, r2=r * .14, M=M)
	for (dx, dy, dz, k) in ((0, 0, h, 1.0), (-r * .6, r * .3, h * .85, .75), (r * .6, -r * .25, h * .88, .75), (r * .1, r * .6, h * 1.08, .7)):
		def sph(t, rr=r * k):
			bmesh.ops.create_icosphere(t, subdivisions=2, radius=rr)
			t.transform(Matrix.Diagonal((1, 1, .78, 1)))
		add_geom(obj, mat, sph, M @ Matrix.Translation((x + dx, y + dy, dz)))


def flat_block(obj, M, c, w, d, h, floors, wall, band, roof_band=None, win_w=8, win_h=10, step=14, faces=(-1, 1), side=True):
	"""A block with storeys of h/floors: walls, a coloured band at each floor (the anime's eaves), a grid
	of big windows, a flat roof with a parapet you can stand on."""
	x, y = c
	Mb = M @ Matrix.Translation((x, y, 0))
	box(obj, wall, (0, 0, h / 2), (w, d, h), M=Mb)
	box(obj, "dallage", (0, 0, 1.2), (w + 3, d + 3, 2.4), M=Mb)
	fh = h / floors
	for k in range(floors):
		z = fh * k + fh * .52
		n = max(1, int((w - 8) / step))
		for fy in faces:
			for i in range(n):
				xx = -w / 2 + 4 + (w - 8) * (i + .5) / n
				win(obj, Mb, (xx, fy * d / 2, z), win_w, win_h, face=fy)
		if side:
			m = max(1, int((d - 8) / step))
			for fx in (-1, 1):
				Ms = Mb @ Matrix.Rotation(math.pi / 2, 4, 'Z')
				for i in range(m):
					yy = -d / 2 + 4 + (d - 8) * (i + .5) / m
					win(obj, Ms, (yy, -fx * w / 2, z), win_w, win_h, face=-fx)
		if k > 0:
			# the band, a sloped little eave (the hospital's turquoise, the academy's orange)
			box(obj, band, (0, 0, fh * k - .8), (w + 6, d + 6, 1.6), M=Mb)
	# the flat roof: band, parapet, cap
	box(obj, roof_band or band, (0, 0, h + .2), (w + 8, d + 8, .8), M=Mb)
	box(obj, "dallage", (0, 0, h + .9), (w - 2, d - 2, .6), M=Mb)          # the floor to fight on
	for (px, py, sx, sy) in ((0, -d / 2 + 1, w, 2), (0, d / 2 - 1, w, 2), (-w / 2 + 1, 0, 2, d), (w / 2 - 1, 0, 2, d)):
		box(obj, wall, (px, py, h + 3.2), (sx, sy, 3.6), M=Mb)
	return Mb


# ------------------------------------------------------------------------------------------ the hospital
def hospital():
	"""(24/12, 00 h 46: « regarde plus des images de Konoha… c'est vraiment iconique ») As the anime draws
	it, looked at on the fandom's stills: a three-storey front block of pale lilac walls cut in bays by
	white pilasters, an orange band under each row of green arched windows, under a big TEAL HIP ROOF
	crossed by pipes; the green entrance box with its round sign (blank here) over teal glass doors;
	behind, a pale blue dome, a tall round tower under a golden ringed cap, two turrets under yellow caps;
	the taller back block whose FLAT ROOF is the duel's: grey slabs, a tall wire fence all round, the
	pink stair hut with its green door carrying the two tanks (a stout ochre one, a tall grey one), the
	white sheets drying on lines; a front court with globe-topped gate posts."""
	obj = "hopital"
	M = Matrix.Translation((-105.4, 496.4, 0))
	box(obj, "dallage", (0, -30, .45), (240, 150, .5), M=M)
	W, D, H = 150.0, 52.0, 62.0
	Mf = M @ Matrix.Translation((0, -18, 0))
	box(obj, "enduit_blanc", (0, 0, H / 2), (W, D, H), M=Mf)
	box(obj, "dallage", (0, 0, 1.2), (W + 3, D + 3, 2.4), M=Mf)
	bays = 10
	for i in range(bays + 1):                               # the white pilasters
		x = -W / 2 + W * i / bays
		box(obj, "uni_disque", (x, -D / 2 - .8, H / 2), (3.4, 1.8, H), M=Mf)
	for k in range(3):
		z = 6 + k * 19
		box(obj, "uni_laque_orange", (0, -D / 2 - 1.2, z), (W, 2.6, 1.6), M=Mf)     # the orange band
		for i in range(bays):
			x = -W / 2 + W * (i + .5) / bays
			if k == 0 and abs(x) < 20:
				continue
			win(obj, Mf, (x, -D / 2, z + 7.5), 7, 10, frame="uni_laque_verte")
			cyl(obj, "uni_laque_verte", (x, -D / 2 - 1.2, z + 12.5), 4.5, 1.2, seg=16, M=Mf @ Matrix.Translation((x * 0, 0, 0)) @ Matrix.Identity(4), rx=math.pi / 2) if False else None
	# the big teal hip roof, its pipes
	hip(obj, "tole_turquoise", (0, 0, H), W, D, 18, 6, M=Mf)
	# the entrance: the green box, its blank round sign, glass doors, steps
	box(obj, "uni_laque_verte", (0, -D / 2 - 6, 24), (40, 12, 10), M=Mf)
	box(obj, "tole_turquoise", (0, -D / 2 - 9, 18.6), (46, 18, 1.4), M=Mf)
	Ms = Mf @ Matrix.Translation((0, -D / 2 - 12.2, 27)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
	cyl(obj, "uni_laque_orange", (0, 0, 0), 6, .8, seg=32, M=Ms)
	box(obj, "uni_vitre", (0, -D / 2 - .4, 9), (18, .5, 15), M=Mf)
	box(obj, "uni_laque_verte", (0, -D / 2 - .2, 9), (21, .4, 18), M=Mf)
	for k in range(3):
		box(obj, "dallage", (0, -D / 2 - 3 - k * 3, 1.5 - k * .5), (30, 3, 1), M=Mf)
	# behind: the dome, the golden-capped tower, the two turrets
	def dome(t):
		bmesh.ops.create_uvsphere(t, u_segments=32, v_segments=16, radius=16)
		bmesh.ops.delete(t, geom=[v for v in t.verts if v.co.z < -.01], context='VERTS')
	Mt = M @ Matrix.Translation((-66, -14, 0))
	cyl(obj, "enduit_blanc", (0, 0, 46), 15, 92, seg=32, M=Mt)
	ring_win(obj, Mt, 15, 74, 8, 5, 8)
	for k in range(4):                                        # the golden ringed cap
		cyl(obj, "tuile_ocre", (0, 0, 94 + k * 5), 17 - k * 3.2, 5, seg=32, r2=15 - k * 3.4, M=Mt)
	def ball(t):
		bmesh.ops.create_icosphere(t, subdivisions=2, radius=4)
	add_geom(obj, "tuile_ocre", ball, Mt @ Matrix.Translation((0, 0, 116)))
	# (25/12: « ils rentrent dans le truc ») the dome sat in the back block and a turret inside it: the
	# dome now on the back roof's west end, the turrets on its east corners, rising over it
	for (x, y, h) in ((66, 14, 100), (66, 66, 94)):
		Mu = M @ Matrix.Translation((x, y, 0))
		cyl(obj, "enduit_blanc", (0, 0, h / 2), 10, h, seg=28, M=Mu)
		ring_win(obj, Mu, 10, h - 8, 7, 4, 6)
		cyl(obj, "tuile_ocre", (0, 0, h + 3), 13, 6, seg=28, r2=6, M=Mu)
	# the back block, taller, and its flat roof: the duel's
	BW, BD, BH = 130.0, 56.0, 80.0
	Mb = flat_block(obj, M, (0, 40), BW, BD, BH, 4, "enduit_blanc", "uni_laque_orange", roof_band="enduit_blanc", faces=(1,), side=True)
	Mr = Mb @ Matrix.Translation((0, 0, BH + 1.2))
	# the tall wire fence: posts and a fine grid (a body is 5, the fence 10)
	for (x0, y0, x1, y1) in ((-BW / 2 + 2, -BD / 2 + 2, BW / 2 - 2, -BD / 2 + 2), (-BW / 2 + 2, BD / 2 - 2, BW / 2 - 2, BD / 2 - 2),
	                         (-BW / 2 + 2, -BD / 2 + 2, -BW / 2 + 2, BD / 2 - 2), (BW / 2 - 2, -BD / 2 + 2, BW / 2 - 2, BD / 2 - 2)):
		L = math.hypot(x1 - x0, y1 - y0); ang = math.atan2(y1 - y0, x1 - x0)
		Mw = Mr @ Matrix.Translation(((x0 + x1) / 2, (y0 + y1) / 2, 0)) @ Matrix.Rotation(ang, 4, 'Z')
		n = int(L / 8)
		for i in range(n + 1):
			box(obj, "uni_fer", (-L / 2 + L * i / n, 0, 5), (.5, .5, 10), M=Mw)
		for z in (.4, 3.6, 6.8, 10):
			box(obj, "uni_fer", (0, 0, z), (L, .22, .22), M=Mw)
		for i in range(int(L / 1.6)):
			box(obj, "uni_fer", (-L / 2 + i * 1.6, 0, 5), (.08, .08, 10), M=Mw)
	# the pink stair hut and its two tanks
	box(obj, "enduit_rose", (34, 8, 8), (26, 20, 16), M=Mr)
	box(obj, "uni_laque_verte", (34, -2.2, 6), (6, .5, 11), M=Mr)
	box(obj, "enduit_rose", (34, 8, 16.6), (28, 22, 1.2), M=Mr)
	cyl(obj, "tuile_ocre", (28, 10, 17.2 + 7), 7, 14, seg=28, M=Mr)
	cyl(obj, "tuile_ocre", (28, 10, 17.2 + 14.8), 7.2, 1.6, seg=28, r2=4, M=Mr)
	cyl(obj, "uni_fer", (40, 6, 17.2 + 12), 4, 24, seg=24, M=Mr)
	cyl(obj, "uni_fer", (40, 6, 17.2 + 24.6), 4.2, 1.2, seg=24, r2=2, M=Mr)
	# the dome on its drum
	cyl(obj, "enduit_blanc", (-42, 4, 2), 17, 4, seg=32, M=Mr)
	add_geom(obj, "tole_bleue", dome, Mr @ Matrix.Translation((-42, 4, 4)))
	# (25/12: « tes draps, on dirait pas trop des draps ») the sheets: thin cloth hanging from the line on
	# pegs, a little loose (each tilted, the lower edge longer), in the open middle of the roof, no ink
	for y in (-12, 2):
		for sx in (-1, 1):
			box(obj, "uni_fer", (-4 + sx * 17, y, 5.2), (.4, .4, 10.4), M=Mr)
		box(obj, "uni_corde", (-4, y, 10), (34, .12, .12), M=Mr)
		for i in range(4):
			x = -16 + i * 8
			lean = (.05, -.04, .06, -.03)[i]
			Mc = Mr @ Matrix.Translation((x, y, 10)) @ Matrix.Rotation(lean, 4, 'X')
			box(obj, "uni_drap", (0, 0, -3.4), (6.4, .08, 6.6), M=Mc)
			box(obj, "uni_drap", (0, -.12, -6.6), (6.6, .08, .5), M=Mc)
			for px in (-2.8, 2.8):
				box(obj, "bois_clair", (px, 0, -.1), (.35, .4, .8), M=Mc)
	# the front court: the gate posts with their globes, a low fence
	for sx in (-1, 1):
		Mg = M @ Matrix.Translation((sx * 26, -80, 0))
		box(obj, "dallage", (0, 0, 7), (4, 4, 14), M=Mg)
		def g(t):
			bmesh.ops.create_icosphere(t, subdivisions=2, radius=2.4)
		add_geom(obj, "dallage", g, Mg @ Matrix.Translation((0, 0, 16)))
		# (25/12) the fence stops short of the north avenue
		Mfe = M @ Matrix.Translation((sx * 50, -80, 0))
		box(obj, "dallage", (0, 0, 1.5), (44, 2, 3), M=Mfe)
		for i in range(12):
			box(obj, "uni_fer", (-22 + i * 4, 0, 5), (.4, .4, 7), M=Mfe)
		box(obj, "uni_fer", (0, 0, 8.4), (44, .5, .5), M=Mfe)


# ------------------------------------------------------------------------------------------ the academy
def academy():
	"""The long pale academy, an orange band at every floor, the flared orange tower, the swing tree,
	the yard, the posts."""
	obj = "academie"
	M = Matrix.Translation((-231.1, 679.3, 0))
	# (25/12: « que les chemins et le village soient cohérents ») his diagonal street runs before the hall: the yard
	# keeps to its west side, off the street
	box(obj, "terre_battue", (-55, -80, .45), (90, 90, .5), M=M)
	flat_block(obj, M, (0, 0), 170, 56, 60, 3, "enduit_creme", "tuile_orange", roof_band="tuile_orange")
	hip(obj, "tuile_orange", (0, 0, 61.4), 170, 56, 14, 8, M=M)
	# the central tower, flared roof (the anime's orange bell)
	Mt = M @ Matrix.Translation((0, -6, 0))
	# (ND-A61: the floor bands of the hall ran across the tower's face and its disc) the tower stands
	# 4 studs proud of the hall
	box(obj, "enduit_creme", (0, -4, 42), (46, 58, 84), M=Mt)
	win(obj, Mt, (0, -33, 76), 9, 6)
	cyl(obj, "tuile_orange", (0, 0, 92), 44, 16, seg=4, r2=14, M=Mt @ Matrix.Rotation(math.pi / 4, 4, 'Z'))
	cyl(obj, "tuile_orange", (0, 0, 103), 16, 6, seg=4, r2=2, M=Mt @ Matrix.Rotation(math.pi / 4, 4, 'Z'))
	Md = Mt @ Matrix.Translation((0, -33.4, 58)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
	cyl(obj, "uni_laque_rouge", (0, 0, 0), 11, 1.2, seg=40, M=Md)
	cyl(obj, "uni_disque", (0, 0, .6), 9.5, 1.2, seg=40, M=Md)
	# the porch
	box(obj, "uni_laque_rouge", (0, -50, 22), (34, 22, 2), M=M)
	hip(obj, "tuile_orange", (0, -50, 23), 34, 22, 6, 3, M=M)
	for sx in (-1, 1):
		box(obj, "uni_laque_rouge", (sx * 15, -59, 11), (2.4, 2.4, 22), M=M)
	box(obj, "uni_porte", (0, -39.3, 9), (14, .6, 16), M=M)
	# the swing tree (a big one), the posts, the yard's benches
	tree(obj, M, -62, -98, h=44, r=17)
	Ms = M @ Matrix.Translation((-62, -98, 0))
	box(obj, "bois_sombre", (-12, 0, 32), (24, 2, 2), M=Ms)
	for sx in (-1, 1):
		box(obj, "uni_corde", (-20 + sx * 2.6, 0, 21), (.3, .3, 22), M=Ms)
	box(obj, "bois_clair", (-20, 0, 10), (7, 2, .6), M=Ms)
	for i in range(5):
		cyl(obj, "bois_sombre", (-92 + i * 12, -120, 6), 1.6, 12, seg=10, M=M)


# ------------------------------------------------------------------------------------- the Chûnin stadium
def stadium():
	"""The round arena of the exam: a sloping red-brick wall with buttresses, the stands, two pavilions
	with orange roofs, trees inside; the floor is bare to fight."""
	obj = "stade"
	cx, cy = -110.1 * S, 153.0 * S
	M = Matrix.Translation((cx, cy, 0))
	R, H = 76.0, 44.0
	cyl(obj, "terre_battue", (0, 0, .25), R, .5, seg=72, M=M)
	tube(obj, "brique", (0, 0, H / 2), R + 8, R, H, seg=72, M=M)
	cyl(obj, "brique", (0, 0, H / 2), R + 20, H, seg=72, r2=R + 9, M=M, caps=False)
	for i in range(24):
		a = 2 * math.pi * i / 24
		Mb = M @ Matrix.Translation(((R + 14) * math.cos(a), (R + 14) * math.sin(a), 0)) @ Matrix.Rotation(a, 4, 'Z')
		box(obj, "brique", (0, 0, H / 2 - 2), (14, 6, H - 4), M=Mb)
	# the walkway on top, the stands inside (three steps)
	tube(obj, "dallage", (0, 0, H + .5), R + 9, R - .5, 1.0, seg=72, M=M)
	for k in range(3):
		tube(obj, "bois_clair", (0, 0, H - 6 - k * 6), R, R - 6 - k * 5, 1.2, seg=72, M=M)
	# two pavilions over the wall, facing each other (the Hokage's box and the other)
	for a in (math.pi / 2, -math.pi / 2):
		Mp = M @ Matrix.Translation(((R + 4) * math.cos(a), (R + 4) * math.sin(a), H)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		box(obj, "enduit_creme", (0, 0, 9), (40, 20, 18), M=Mp)
		for x in (-12, 0, 12):
			win(obj, Mp, (x, 10, 10), 7, 9, face=1)
		hip(obj, "tuile_orange", (0, 0, 18), 40, 20, 9, 5, M=Mp)
	# the gate, the trees inside the arena
	box(obj, "uni_laque_verte", (0, -R - 4, 12), (16, 10, 22), M=M)
	for (x, y) in ((-40, 30), (44, 20), (-20, -46), (30, -40)):
		tree(obj, M, x, y, h=30, r=11)


# ---------------------------------------------------------------------------------- training ground 3
def training3():
	"""The clearing of the bell test: three wooden posts in a row, the memorial stone on its triangle
	paving, a ring of big trees, the grass."""
	obj = "terrain3"
	M = Matrix.Translation((-39.1 * S, -99.1 * S, 0))
	cyl(obj, "herbe", (0, 0, .45), 60, .5, seg=64, M=M)   # (25/12) r 60: his south street passes at 64
	for i, x in enumerate((-14, 0, 14)):
		cyl(obj, "bois_clair", (x, 10, 5), 1.8, 10, seg=12, M=M)
		cyl(obj, "bois_sombre", (x, 10, 10.3), 2.0, .6, seg=12, M=M)
	# the stone: a dark faceted block, on triangles
	cyl(obj, "dallage", (0, -30, .5), 12, 1, seg=3, M=M)
	cyl(obj, "enduit_sombre", (0, -30, 5.5), 3.6, 9, seg=6, r2=2.4, M=M)
	for i in range(11):
		a = 2 * math.pi * i / 11 + .2
		tree(obj, M, 54 * math.cos(a), 54 * math.sin(a), h=40 + 6 * (i % 3), r=13 + 2 * (i % 2))


# --------------------------------------------------------------------------------- Ichiraku's street
def ichiraku():
	"""The ramen stand of the work: a small wooden counter under a roof, the cloth strips over the
	front (blank), stools, its lantern; two stalls beside it and a string of lanterns over the street."""
	obj = "ichiraku"
	M = Matrix.Translation((-26.9 * S, 82.6 * S, 0))
	box(obj, "bois_miel", (0, 4, 7), (26, 12, 14), M=M)
	box(obj, "bois_clair", (0, -3.5, 5), (26, 3, 1), M=M)          # the counter
	box(obj, "bois_sombre", (0, -3, 2.5), (26, 2, 5), M=M)
	hip(obj, "toit_planches", (0, 2, 14), 28, 16, 5, 3, M=M)
	for i in range(6):
		box(obj, "uni_corde", (-11 + i * 4.4, -5.6, 12), (4.0, .2, 3.6), M=M)      # the strips
	for i in range(5):
		cyl(obj, "bois_sombre", (-9 + i * 4.5, -7.5, 1.6), 1.0, 3.2, seg=10, M=M)
	cyl(obj, "uni_lanterne", (14.5, -5, 11), 1.6, 3.4, seg=12, M=M)
	for sx in (-1, 1):
		Ms = M @ Matrix.Translation((sx * 32, 4, 0))
		box(obj, "bois_clair", (0, 0, 6), (18, 10, 12), M=Ms)
		box(obj, "tole_turquoise" if sx < 0 else "tuile_corail", (0, -7, 11), (20, 6, .8), M=Ms)
	for i in range(9):
		cyl(obj, "uni_lanterne", (-40 + i * 10, -16, 18 - abs(i - 4) * .5), 1.3, 2.6, seg=10, M=M)
	box(obj, "uni_corde", (0, -16, 19.5), (82, .2, .2), M=M)


# ---------------------------------------------------------------------------------- the Uchiha quarter
def uchiha():
	"""A walled quarter: grey-white walls under slate caps, grey houses with blue-grey roofs and dark
	blue cloth over the doors, a paved alley; the shrine's torii and the dark temple (no clan sign)."""
	obj = "uchiha"
	cx, cy = -155.4 * S, 36.8 * S - 40   # (25/12) 40 south: his diagonal street clipped the NW corner
	M = Matrix.Translation((cx, cy, 0))
	W, D = 160.0, 120.0
	box(obj, "dallage_bleu", (0, 0, .25), (W, 18, .5), M=M)                    # the alley
	for (px, py, sx, sy) in ((0, -D / 2, W, 3), (0, D / 2, W, 3), (-W / 2, 0, 3, D), (W / 2, 0, 3, D)):
		if py == -D / 2:
			for k in (-1, 1):
				box(obj, "enduit_blanc", (k * (W / 4 + 6), py, 5), (W / 2 - 12, sy, 10), M=M)
				box(obj, "tuile_ardoise", (k * (W / 4 + 6), py, 10.6), (W / 2 - 10, sy + 2, 1.2), M=M)
			continue
		box(obj, "enduit_blanc", (px, py, 5), (sx, sy, 10), M=M)
		box(obj, "tuile_ardoise", (px, py, 10.6), (sx + 2 * (sy > sx) + 2 * (sx >= sy), sy + 2, 1.2), M=M)
	for sy in (-1, 1):
		for i, x in enumerate((-54, -18, 18, 54)):
			Mh = M @ Matrix.Translation((x, sy * 34, 0))
			box(obj, "enduit_gris", (0, 0, 10), (28, 26, 20), M=Mh)
			hip(obj, "tuile_ardoise", (0, 0, 20), 28, 26, 9, 3, M=Mh)
			win(obj, Mh, (-7, -sy * 13, 12), 7, 8, face=-sy)
			box(obj, "uni_porte", (7, -sy * 13.2, 5), (6, .5, 9), M=Mh)
			box(obj, "tole_bleue", (7, -sy * 13.8, 8), (7, .2, 3), M=Mh)        # the cloth over the door
	# the shrine: the torii and the dark temple
	Ms = Matrix.Translation((-203.2 * S, 55.1 * S, 0))
	for sx in (-1, 1):
		cyl(obj, "bois_laque", (sx * 12, 0, 14), 1.6, 28, seg=12, M=Ms)
	box(obj, "bois_laque", (0, 0, 28.5), (34, 3, 2.2), M=Ms)
	box(obj, "bois_laque", (0, 0, 24), (28, 2, 1.4), M=Ms)
	box(obj, "enduit_sombre", (0, 30, 10), (30, 22, 20), M=Ms)
	hip(obj, "tuile_ardoise", (0, 30, 20), 30, 22, 10, 5, M=Ms)



# ------------------------------------------------------------------------------------- the market place
def market():
	"""(25/12, the centre's review: his round market place was a bare sand disc with nothing on it) the
	great tree of the crossroads on a stone planter with its benches, and eight market stalls between his
	avenues, their counters facing the place, awnings in his roof colours."""
	obj = "marche"
	M = Matrix.Translation((0, 0, 0))
	cyl(obj, "dallage", (0, 0, 1.4), 15, 2.8, seg=40, M=M)
	cyl(obj, "terre_battue", (0, 0, 2.85), 13.5, .2, seg=40, M=M)
	tree(obj, M, 0, 0, h=52, r=21)
	for k in range(4):
		a = math.pi / 4 + k * math.pi / 2
		Mb = M @ Matrix.Translation((20 * math.cos(a), 20 * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		box(obj, "bois_miel", (0, 0, 1.9), (9, 2.2, .5), M=Mb)
		for sx in (-1, 1):
			box(obj, "bois_sombre", (sx * 3.6, 0, .9), (.6, 1.8, 1.8), M=Mb)
	roofs = ("tole_turquoise", "tuile_corail", "tuile_ocre", "tuile_verte")
	for k in range(8):
		a = math.pi / 8 + k * math.pi / 4
		Ms = M @ Matrix.Translation((47 * math.cos(a), 47 * math.sin(a), 0)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
		# local -y faces the centre
		box(obj, "bois_clair", (0, 0, 1.9), (13, 6, 3.8), M=Ms)            # the counter
		box(obj, "bois_sombre", (0, -3.1, 3.9), (13.4, .6, .3), M=Ms)
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(obj, "bois_sombre", (sx * 6.2, sy * 2.6 + 1.2, 4.5), (.7, .7, 9), M=Ms)
		box(obj, "bois_clair", (0, 3.6, 5), (13, .4, 10), M=Ms)          # the back
		hip(obj, roofs[k % 4], (0, 0.8, 9), 14, 8.6, 2.6, 1.8, M=Ms)
		for i, (bx, mat) in enumerate(((-4, "feuillage"), (-1.2, "tuile_orange"), (1.6, "bois_miel"), (4.2, "feuillage_sombre"))):
			box(obj, mat, (bx, -.6, 4.4), (2.2, 2.2, 1.0), M=Ms)              # the goods



# ------------------------------------------------------------------------------- the fillings (25/12)
def fillings():
	"""(25/12, 16 h 15: « on veut pas trop de vide ») the empty ground konoha_v4_tidy.py found
	(remplissage.json, his frame): gardens, bamboo groves, wells, crates by a fence, training corners,
	a dog run, each sized to a 5-stud body."""
	spots = json.load(open(os.path.join(K.KIT, "remplissage.json")))
	for i, sp in enumerate(spots):
		obj = "remplir_%d" % (i // 8)
		M = Matrix.Translation((sp["x"], sp["y"], 0)) @ Matrix.Rotation(sp["rot"], 4, 'Z')
		k = sp["kind"]
		if k == "jardin":
			for (x, y, w, d) in ((0, -9, 18, 1.6), (0, 9, 18, 1.6), (-9, 0, 1.6, 18), (9, 3, 1.6, 12)):
				box(obj, "feuillage", (x, y, 1.6), (w, d, 3.2), M=M)
			tree(obj, M, -2, 1, h=24, r=8)
			# a stone lantern: foot, post, the lit box, its little roof and knob (in game the old one read as a mushroom)
			box(obj, "dallage", (4, -3, .4), (3, 3, .8), M=M)
			box(obj, "dallage", (4, -3, 2.4), (1.2, 1.2, 3.2), M=M)
			box(obj, "uni_disque", (4, -3, 4.8), (2.2, 2.2, 1.6), M=M)
			hip(obj, "dallage", (4, -3, 5.6), 3.6, 3.6, 1.2, .2, M=M)
			box(obj, "dallage", (4, -3, 7.0), (.6, .6, .6), M=M)
			for (x, y) in ((5, 4), (-5, -5), (3, 6)):
				cyl(obj, "roche_falaise", (x, y, .5), 1.2, 1.0, seg=7, r2=.6, M=M)
		elif k == "bosquet":
			# (in game: bare green poles) thicker culms with nodes, leaf tufts down the upper half, a ground of leaves
			cyl(obj, "feuillage", (0, 0, .3), 12, .6, seg=16, M=M)
			for (cx, cy) in ((0, 0), (8, 4), (-7, 6), (3, -8), (-6, -5)):
				for j in range(5):
					a = j * 1.26 + cx
					x, y = cx + 1.8 * math.cos(a), cy + 1.8 * math.sin(a)
					h = 22 + (j * 7) % 9
					cyl(obj, "uni_bambou", (x, y, h / 2), .7, h, seg=7, M=M)
					for z in range(5, int(h), 5):
						cyl(obj, "bois_miel", (x, y, z), .8, .5, seg=7, M=M)
				for (dz, rr) in ((14, 3.4), (20, 4.0), (26, 3.6)):
					def puff(t, rr=rr):
						bmesh.ops.create_icosphere(t, subdivisions=1, radius=rr)
						t.transform(Matrix.Diagonal((1.2, 1.2, .8, 1)))
					add_geom(obj, "feuillage", puff, M @ Matrix.Translation((cx + rr * .3, cy - rr * .2, dz)))
		elif k == "puits":
			tube(obj, "dallage", (0, 0, 1.6), 4, 3, 3.2, seg=20, M=M)
			cyl(obj, "uni_eau_puits", (0, 0, 2.8), 3, .2, seg=20, M=M)
			for sx in (-1, 1):
				box(obj, "bois_sombre", (sx * 3.6, 0, 5), (.6, .6, 7), M=M)
			box(obj, "bois_sombre", (0, 0, 8.3), (8.4, .6, .6), M=M)
			hip(obj, "toit_planches", (0, 0, 8.6), 9, 6, 2.4, 1, M=M)
			box(obj, "bois_miel", (0, 8, 1.2), (8, 2.2, .4), M=M)
			for sx in (-1, 1):
				box(obj, "bois_sombre", (sx * 3.2, 8, .5), (.6, 1.8, 1.0), M=M)
		elif k == "caisses":
			for (x, y, z, sz) in ((0, 0, 1.6, 3.2), (3.4, 0, 1.6, 3.2), (1.7, .2, 4.8, 3.2), (-3, 2, 1.2, 2.4)):
				box(obj, "bois_miel", (x, y, z), (sz, sz, sz), M=M)
			for (x, y) in ((6, 3), (7.5, .5)):
				cyl(obj, "bois_sombre", (x, y, 2.2), 1.4, 4.4, seg=12, M=M)
			for j in range(6):
				box(obj, "bois_clair", (-6 + j * 3, -4, 2), (.5, .5, 4), M=M)
			box(obj, "bois_clair", (1.5, -4, 3.2), (16, .3, .5), M=M)
		elif k == "entrainement":
			for j, x in enumerate((-6, 0, 6)):
				cyl(obj, "bois_clair", (x, 0, 3.6), 1.1, 7.2, seg=10, M=M)
				cyl(obj, "uni_corde", (x, 0, 4.8), 1.15, 1.0, seg=10, M=M)
			Mt = M @ Matrix.Translation((0, 7, 4)) @ Matrix.Rotation(math.pi / 2, 4, 'X')
			cyl(obj, "bois_miel", (0, 0, 0), 2.6, .5, seg=20, M=Mt)
			cyl(obj, "uni_laque_rouge", (0, 0, .3), 1.0, .2, seg=16, M=Mt)
			for sx in (-1, 1):
				box(obj, "bois_sombre", (sx * 1.6, 7.4, 1.6), (.4, .4, 3.4), M=M)
		elif k == "enclos":
			for (x, y, w, d) in ((0, -8, 16, .5), (0, 8, 16, .5), (-8, 0, .5, 16), (8, 0, .5, 16)):
				box(obj, "bois_clair", (x, y, 2.2), (w, d, .5), M=M)
			for j in range(8):
				a = j * math.pi / 4
				box(obj, "bois_sombre", (8 * math.cos(a) * 1.0, 8 * math.sin(a) * 1.0, 1.6), (.5, .5, 3.2), M=M)
			box(obj, "bois_miel", (3, 3, 1.6), (5, 4, 3.2), M=M)
			hip(obj, "tuile_brun_rouge", (3, 3, 3.2), 5, 4, 1.6, .6, M=M)

# ------------------------------------------------------------------------------- outlines (our patte)
OUTLINE_MATS = ("enduit", "toit_planches", "tuile", "tole", "uni_laque", "uni_disque", "bois_sombre", "dallage")
OUTLINE_SKIP = ("mur_", "pont_")


def outlines(width=.5):   # (25/12: « les bordures noires pourraient être légèrement atténuées »)
	"""The ink line of a drawing: every big volume gets a shell pushed out along its normals, faces
	flipped, in the ink material. Seen from outside its faces turn their backs and Roblox culls them,
	only the rim round the silhouette shows (the inverted hull)."""
	for name, mats in list(OBJ.items()):
		if name.startswith(OUTLINE_SKIP):
			continue
		ink = None
		for mat, bm in list(mats.items()):
			if not mat.startswith(OUTLINE_MATS):
				continue
			# (25/12, the administrative quarter's review: the ink round the hospital's ground pad drew a black
			# line along his avenue) ground pieces - flat, at the ground - get no line
			t = bm.copy()
			bmesh.ops.remove_doubles(t, verts=t.verts, dist=.001)
			t.faces.ensure_lookup_table()
			seen, flat = set(), []
			for f in t.faces:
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
				zs = [v.co.z for g in isl for v in g.verts]
				if max(zs) - min(zs) < 1.5 and max(zs) < 3.5:
					flat.extend(isl)
			if flat:
				bmesh.ops.delete(t, geom=list(set(flat)), context='FACES')
			if not t.faces:
				t.free(); continue
			t.normal_update()
			for v in t.verts:
				v.co += v.normal * width
			bmesh.ops.reverse_faces(t, faces=t.faces[:])
			me = bpy.data.meshes.new("i"); t.to_mesh(me); t.free()
			if ink is None:
				ink = bmesh.new()
			ink.from_mesh(me); bpy.data.meshes.remove(me)
		if ink is not None:
			mats[INK] = ink


def build_all():
	K.wall()
	for k in K.GATES:
		K.gate(k)
	hokage(); hospital(); academy(); training3(); ichiraku(); uchiha(); market(); fillings()   # the stadium: the duel arena's (ArenaMeshes), not stadium()
	K.bridges()


# -------------------------------------------------------------------------------------------- the look
def r15(scn, loc, rz=0.0):
	"""A 5-stud R15 silhouette for the scale (head, torso, arms, legs)."""
	bm = bmesh.new()
	for c, s in (((0, 0, 4.4), (1.1, 1.1, 1.1)), ((0, 0, 2.9), (2, 1, 2)), ((-1.5, 0, 2.9), (1, 1, 2)), ((1.5, 0, 2.9), (1, 1, 2)),
	             ((-.5, 0, 1), (1, 1, 2)), ((.5, 0, 1), (1, 1, 2))):
		t = bmesh.ops.create_cube(bm, size=1)
		bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ Matrix.Diagonal((*s, 1)), verts=t["verts"])
	me = bpy.data.meshes.new("r15"); bm.to_mesh(me)
	m = bpy.data.materials.new("r15"); m.use_nodes = True
	m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.05, .08, .25, 1)
	me.materials.append(m)
	ob = bpy.data.objects.new("r15", me); scn.collection.objects.link(ob)
	ob.location = loc; ob.rotation_euler = (0, 0, rz)


def look(objs, shots):
	TEX = os.environ.get("TEX", "/tmp/kitv2/x/textures")
	for ob in objs:
		mat = ob.name.split("__")[1]
		m = ob.data.materials[0]
		m.use_nodes = True
		nt = m.node_tree
		b = nt.nodes.get("Principled BSDF")
		b.inputs["Roughness"].default_value = .85
		if mat == INK:
			ob.visible_shadow = False      # (the game: CastShadow off) the shell would shade its own building
			ob.visible_diffuse = ob.visible_glossy = ob.visible_transmission = False   # and steal its sky light
			# the back faces only: what Roblox will show of the shell
			out = nt.nodes["Material Output"]
			geo = nt.nodes.new("ShaderNodeNewGeometry"); tr = nt.nodes.new("ShaderNodeBsdfTransparent")
			em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Color"].default_value = (.05, .035, .03, 1)
			mix = nt.nodes.new("ShaderNodeMixShader")
			nt.links.new(geo.outputs["Backfacing"], mix.inputs[0])
			nt.links.new(em.outputs[0], mix.inputs[1]); nt.links.new(tr.outputs[0], mix.inputs[2])
			nt.links.new(mix.outputs[0], out.inputs["Surface"])
			continue
		p = os.path.join(TEX, mat + "_ALB.png")
		if os.path.exists(p):
			t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p, check_existing=True)
			mul = nt.nodes.new("ShaderNodeMix"); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'
			mul.inputs[0].default_value = 1.0
			tint = (1, 1, 1) if os.environ.get("TEX") else TINT.get(mat, (1, 1, 1))
			mul.inputs[7].default_value = (*tint, 1)
			nt.links.new(t.outputs["Color"], mul.inputs[6]); nt.links.new(mul.outputs[2], b.inputs["Base Color"])
		else:
			col = {"uni_laque_rouge": (170, 58, 40), "uni_laque_verte": (62, 110, 78), "uni_fer": (60, 60, 62), "uni_vitre": (44, 60, 76),
			       "uni_disque": (236, 230, 214), "uni_laque_orange": (220, 130, 50), "uni_drap": (242, 240, 234), "uni_bambou": (120, 160, 70), "uni_eau_puits": (40, 70, 90), "uni_lanterne": (230, 120, 60), "uni_porte": (90, 64, 44), "uni_corde": (170, 150, 110), "uni_laiton": (170, 140, 70)}.get(mat, (200, 200, 200))
			b.inputs["Base Color"].default_value = (*[(c / 255) ** 2.2 for c in col], 1)
	scn = bpy.context.scene
	scn.render.engine = 'CYCLES'; scn.cycles.samples = 24; scn.cycles.use_denoising = True
	scn.render.resolution_x, scn.render.resolution_y = 1400, 875
	scn.view_settings.view_transform = 'AgX'
	wd = bpy.data.worlds.new("w"); scn.world = wd; wd.use_nodes = True
	wd.node_tree.nodes["Background"].inputs["Color"].default_value = (.45, .68, .95, 1)
	wd.node_tree.nodes["Background"].inputs["Strength"].default_value = 1.3
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); scn.collection.objects.link(sun)
	sun.data.energy = 5.5; sun.data.angle = math.radians(1.5); sun.rotation_euler = (math.radians(48), 0, math.radians(-35))
	g = bpy.data.objects.new("g", bpy.data.meshes.new("g")); scn.collection.objects.link(g)
	bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=1500); bm.to_mesh(g.data)
	gm = bpy.data.materials.new("sol"); gm.use_nodes = True
	gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.55, .45, .30, 1)
	g.data.materials.append(gm)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
	cam.data.clip_end = 6000
	for name, loc, tgt, lens in shots:
		cam.location = loc; cam.data.lens = lens
		cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
		scn.render.filepath = os.path.join(OUT, "v4_" + name + ".png")
		bpy.ops.render.render(write_still=True)


SHOTS = {
	"hokage": (("hokage_face", (0, 520, 30), (0, 725, 55), 24), ("hokage_34", (-170, 560, 120), (0, 735, 50), 24),
	           ("hokage_toit", (30, 640, 72), (0, 760, 70), 20)),
	"hospital": (("hopital_face", (-30, 330, 22), (-105, 480, 50), 26), ("hopital_toit", (-150, 470, 110), (-90, 540, 84), 22),
	             ("hopital_toit2", (-60, 510, 90), (-120, 560, 88), 20)),
	"academy": (("academie", (-300, 540, 40), (-231, 679, 45), 22),),
	"stadium": (("stade", (-393 + 40, 546 - 190, 90), (-393, 546, 10), 24), ("stade_dedans", (-393 + 5, 546 - 60, 16), (-393, 546 + 40, 18), 18)),
	"training3": (("terrain3", (-140 + 20, -354 - 60, 14), (-140, -344, 6), 22),),
	"fillings": (("remplir_a", (-335, 720, 14), (-366, 676, 9), 32), ("remplir_b", (420, 530, 22), (450, 580, 4), 30), ("remplir_c", (470, -470, 20), (480, -520, 6), 30)),
	"market": (("marche", (60, -40, 14), (0, 10, 8), 22), ("marche_haut", (70, -90, 70), (0, 0, 0), 24)),
	"ichiraku": (("ichiraku", (-96 + 10, 295 - 40, 9), (-96, 299, 7), 22),),
	"uchiha": (("uchiha", (-555 + 60, 131 - 120, 50), (-555, 131 + 10, 5), 22), ("naka", (-726, 197 - 60, 14), (-726, 197 + 10, 16), 22)),
}
SHOTS_HOKAGE = (("hokage_face", (0, 520, 30), (0, 725, 55), 24),
                ("hokage_34", (-170, 560, 120), (0, 735, 50), 24),
                ("hokage_toit", (30, 640, 72), (0, 760, 70), 20))


if __name__ == "__main__":
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o)
	only = os.environ.get("ONLY")
	if only:
		globals()[only]()
	else:
		build_all()
	if not os.environ.get("NOINK"): outlines()
	objs = K.export()
	if RENDER:
		scn = bpy.context.scene
		for p, rz in (((0, 620, 0), 0), ((8, 628, 0), .6), ((-10, 664, 63), 2.4), ((14, 662, 63), 3.4),
		              ((-100, 430, 0), 0), ((-110, 470, 92), 0), ((-231, 610, 0), 0), ((-393, 540, 0), 0), ((-140, -350, 0), 0),
		              ((-92, 285, 0), 0), ((-555, 131, 0), 0), ((-726, 190, 0), 0), ((20, -30, 0), 0), ((28, 40, 0), 2)):
			r15(scn, p, rz)
		shots = SHOTS[only] if only else tuple(x for v in SHOTS.values() for x in v)
		look(objs, shots)
