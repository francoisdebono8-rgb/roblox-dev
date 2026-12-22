# (22/12, consigne DESIGN INBOX-DESIGN-CARTE-OEUVRE-20261222, planche KK2) The wave-1 buildings
# after the work's Konoha, redone in Blender at our size and in our render (DEC-065): what KK2
# keeps (white and cream plaster, orange and turquoise bands round the buildings, round towers,
# yellow cones, tanks, black cables), no emblem, no lettering, no file of anyone else.
#   - the hospital: a long white block of 4 levels, a yellow awning over every window, a pale blue
#     tiled skirt round the roof, a low fence round the roof (the duel), a grey tank at one end and
#     a yellow kiosk at the other, black cables sagging along the front, a green entrance;
#   - the academy: the round building ringed with orange eaves, the red door under its little roof,
#     two low wings, the tree and its swing before the wall, the yard.
# Same machinery as village_kit.py: one mesh per piece (what stops a body), one palette image.
#   blender -b --python konoha_wave1.py -- <out dir>
import bpy, bmesh, os, sys, json, math, importlib.util
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))


def _load(name):
	spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
	m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m


VK = _load("village_kit")
VS = VK.VS          # the same module village_kit fills (its COLLECT)
box, cyl, ball, hip_roof, cloth = VS.box, VS.cyl, VS.ball, VS.hip_roof, VS.cloth

WHITE = (238, 236, 228); CREAM = (232, 222, 196); GREY = (176, 178, 180); DKGREY = (96, 100, 106)
YELLOW = (236, 196, 64); YELLOW2 = (246, 226, 140); SKY = (150, 196, 222); SKYDK = (110, 156, 186)
GREEN = (58, 128, 96); GLASS = (92, 120, 132); BLACK = (30, 30, 34); ORANGE = (222, 118, 58)
ORANGE2 = (196, 92, 44); RED = (176, 44, 40); WOOD = (110, 78, 52); LEAF = (84, 132, 70); LEAF2 = (64, 108, 56)
EARTH = (196, 172, 130); STONE = (160, 154, 144); TURQ = (70, 168, 160)


def ring(name, c, r_in, r_out, z0, z1, rgb, seg=40, flare=0.0):
	"""An eave ring: a short cone shell from radius r_in at z1 down to r_out at z0 (flared skirt)."""
	bm = bmesh.new()
	top_o = [bm.verts.new((c[0] + r_in * math.cos(a), c[1] + r_in * math.sin(a), z1)) for a in [k / seg * 2 * math.pi for k in range(seg)]]
	bot_o = [bm.verts.new((c[0] + r_out * math.cos(a), c[1] + r_out * math.sin(a), z0 + flare)) for a in [k / seg * 2 * math.pi for k in range(seg)]]
	bot_i = [bm.verts.new((c[0] + (r_out - .8) * math.cos(a), c[1] + (r_out - .8) * math.sin(a), z0 + flare)) for a in [k / seg * 2 * math.pi for k in range(seg)]]
	top_i = [bm.verts.new((c[0] + (r_in - .2) * math.cos(a), c[1] + (r_in - .2) * math.sin(a), z1 - .8)) for a in [k / seg * 2 * math.pi for k in range(seg)]]
	for k in range(seg):
		j = (k + 1) % seg
		bm.faces.new((top_o[k], bot_o[k], bot_o[j], top_o[j]))
		bm.faces.new((bot_o[k], bot_i[k], bot_i[j], bot_o[j]))
		bm.faces.new((bot_i[k], top_i[k], top_i[j], bot_i[j]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	return VS.obj(name, bm, rgb, smooth=True)


def awning(name, x, y, z, w, rgb, rgb2):
	"""A striped awning over a window on a wall facing -Y: a sloped slab, its stripes in two yellows."""
	o = []
	n = 4
	for i in range(n):
		xs = x - w / 2 + (i + .5) * w / n
		col = rgb if i % 2 == 0 else rgb2
		o.append(box(name, (xs, y - 1.7, z + .3), (w / n, 3.2, .45), col, rot=('X', -14)))
		o.append(box(name, (xs, y - 3.2, z - .5), (w / n, .3, 1.4), col))
	return o


def cable(name, a, b, sag, rgb, n=10, r=.18):
	"""A black cable sagging from a to b (a catenary-ish curve of thin boxes)."""
	pts = []
	for i in range(n + 1):
		t = i / n
		p = Vector(a).lerp(Vector(b), t)
		p.z -= sag * 4 * t * (1 - t)
		pts.append(p)
	o = []
	for i in range(n):
		p, q = pts[i], pts[i + 1]
		d = q - p; L = d.length
		ob = box(name, (0, 0, 0), (r, r, L), rgb)
		ob.matrix_world = Matrix.Translation((p + q) / 2) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
		o.append(ob)
	return o


def fence(name, x0, x1, y0, y1, z, h, rgb):
	"""A low wire fence round a rectangle: posts, a top rail, thin uprights (a grid read from afar)."""
	o = []
	def run(a, b):
		a, b = Vector(a), Vector(b)
		L = (b - a).length; d = (b - a).normalized()
		n = max(2, int(L / 1.2))
		for i in range(n + 1):
			p = a + d * (L * i / n)
			th = .35 if i % 6 == 0 else .12
			o.append(box(name, (p.x, p.y, z + h / 2), (th, th, h), rgb))
		mid = (a + b) / 2
		rot = math.degrees(math.atan2(d.y, d.x))
		o.append(box(name, (mid.x, mid.y, z + h), (L, .25, .25), rgb, rot=('Z', rot)))
		o.append(box(name, (mid.x, mid.y, z + .3), (L, .2, .2), rgb, rot=('Z', rot)))
	run((x0, y0), (x1, y0)); run((x1, y0), (x1, y1)); run((x1, y1), (x0, y1)); run((x0, y1), (x0, y0))
	return o


def octagon(name, c, r, h, rgb, r2=None):
	return cyl(name, c, r, h, rgb, seg=8, r2=r2)


def shrub(name, c, s):
	return [ball(name, c, (s, s, s * .7), LEAF), ball(name, (c[0] + s * .6, c[1], c[2] - .2), (s * .7, s * .7, s * .55), LEAF2)]


# ------------------------------------------------------------------ the hospital
def hospital(L=96.0, D=36.0, F=11.0, levels=4):
	"""(22/12, 14 h: « trop petits ») length, depth, floor height and levels are the caller's."""
	o = []
	H = levels * F
	o.append(box("H.ground", (0, -10, -.5), (150, 110, 1), EARTH))
	o.append(box("H.walls", (0, 0, H / 2), (L, D, H), WHITE))
	o.append(box("H.centre", (0, -D / 2 - 2, (H + 4) / 2), (24, 4, H + 4), CREAM))       # the centre bay, a step forward
	for k in range(1, levels):
		o.append(box("H.band", (0, -D / 2 - .15, k * F), (L, .5, .6), CREAM))
	# windows and their yellow awnings, front and back; side windows
	nwin = max(10, int(L / 9.6))
	for k in range(levels):
		z = k * F + 5.2
		for i in range(nwin):
			x = -L / 2 + 6 + i * (L - 12) / (nwin - 1)
			if abs(x) < 13:
				continue
			for side in (-1, 1):
				y = side * (D / 2 + .1)
				o.append(box("H.win", (x, y, z), (4.4, .3, 4.8), GLASS))
				o.append(box("H.frame", (x, y, z - 2.6), (5.2, .5, .4), WHITE))
				if side == -1 and k > 0:
					o += awning("H.awn", x, y, z + 3.2, 5.6, YELLOW, YELLOW2)
		for j in range(max(3, int(D / 12))):
			yy = -D / 2 + 8 + j * (D - 16) / (max(3, int(D / 12)) - 1)
			for sx in (-1, 1):
				o.append(box("H.win", (sx * (L / 2 + .1), yy, z), (.3, 4.4, 4.8), GLASS))
	# the centre bay: tall glass, the entrance, a blank green plate (no emblem, no lettering)
	for k in range(1, levels):
		o.append(box("H.cwin", (0, -D / 2 - 4.1, k * F + 5.2), (14, .3, 6), GLASS))
	o.append(box("H.door", (0, -D / 2 - 4.1, 4.2), (10, .4, 8.4), GREEN))
	o.append(box("H.porch", (0, -D / 2 - 8, 9.4), (20, 8, .8), GREEN))
	for sx in (-1, 1):
		o.append(box("H.ppost", (sx * 9, -D / 2 - 11.4, 4.6), (.8, .8, 9.2), WHITE))
	o.append(box("H.plate", (0, -D / 2 - 4.4, F * 1 + 9.4), (16, .6, 3.4), GREEN))
	o.append(box("H.plate2", (0, -D / 2 - 4.75, F * 1 + 9.4), (14.4, .2, 2.2), CREAM))
	# the roof: a pale blue tiled skirt all round, the deck, the fence of the duel
	o.append(box("H.deck", (0, 0, H + .3), (L, D, .6), (206, 206, 200)))
	sk = 2.4
	for (cx, cy, sx, sy, rx) in ((0, -D / 2 - sk / 2, L + 2 * sk, sk, -1), (0, D / 2 + sk / 2, L + 2 * sk, sk, 1)):
		o.append(box("H.skirt", (cx, cy, H - .6), (sx, sy + .6, .5), SKY, rot=('X', 22 * rx)))
	for sx in (-1, 1):
		o.append(box("H.skirt", (sx * (L / 2 + sk / 2), 0, H - .6), (sk + .6, D, .5), SKY, rot=('Y', -22 * sx)))
	for (cx, cy, sx, sy) in ((0, -D / 2, L + .6, .8), (0, D / 2, L + .6, .8), (-L / 2, 0, .8, D + .6), (L / 2, 0, .8, D + .6)):
		o.append(box("H.skirtrim", (cx, cy, H + .9), (sx, sy, .6), SKYDK))
	o += fence("H.fence", -L / 2 + .6, L / 2 - .6, -D / 2 + .6, D / 2 - .6, H + .6, 3.2, GREY)
	# the grey tank (west) and the yellow kiosk (east), both standing off the duel's floor
	o.append(octagon("H.tankbase", (-L / 2 + 10, 6, H + 1.6), 6.4, 2.4, DKGREY))
	o.append(octagon("H.tank", (-L / 2 + 10, 6, H + 7.2), 5.6, 9, GREY))
	o.append(octagon("H.tanktop", (-L / 2 + 10, 6, H + 12.6), 5.8, 1.8, GREY, r2=3.2))
	o.append(octagon("H.kiosk", (L / 2 - 10, 6, H + 4.4), 5.4, 7.6, WHITE))
	o.append(octagon("H.kroof", (L / 2 - 10, 6, H + 10.4), 7.4, 4.4, YELLOW, r2=.6))
	o.append(octagon("H.kband", (L / 2 - 10, 6, H + 8.0), 5.6, .8, ORANGE))
	# black cables sagging along the front and over the roof
	for k, z in enumerate([j * F + .4 for j in range(2, levels)]):
		o += cable("H.cable", (-L / 2 - .4, -D / 2 - .5, z), (-14, -D / 2 - .5, z - 1), 3.5 + k, BLACK)
		o += cable("H.cable", (14, -D / 2 - .5, z - 1), (L / 2 + .4, -D / 2 - .5, z), 3.0 + k, BLACK)
	o += cable("H.cable", (-L / 2 + 10, 6, H + 11), (L / 2 - 10, 6, H + 9), 6, BLACK)
	for x in range(-int(L / 2) + 4, int(L / 2) - 2, 9):
		if abs(x) > 13:
			o += shrub("H.shrub", (x, -D / 2 - 3, 1.4), 2.2)
	return o


# ------------------------------------------------------------------ the academy
def academy(R=20.0, F=11.0, wing=30.0, yard=True):
	"""(22/12, 14 h: « trop petits ») drum radius, floor height, wing length, whether its own yard."""
	o = []
	o.append(box("A.ground", (0, -20, -.5), (130, 120, 1), EARTH))
	# the round building: three levels, an orange eave ring at each, a cream drum on top
	o.append(cyl("A.drum", (0, 0, 1.5 * F), R, 3 * F, WHITE, seg=40))
	for k in (1, 2):
		o.append(ring("A.eave", (0, 0), R, R + 4.5, k * F - 1.8, k * F + 1.2, ORANGE, flare=.4))
	o.append(ring("A.eavetop", (0, 0), R - 1.5, R + 5.5, 3 * F - 1, 3 * F + 3.5, ORANGE2, flare=.6))
	o.append(cyl("A.crown", (0, 0, 3 * F + 5), R - 3, 6, CREAM, seg=40))
	o.append(cyl("A.crownroof", (0, 0, 3 * F + 9.5), R - 1, 3, ORANGE, seg=40, r2=R - 6))
	o.append(cyl("A.cap", (0, 0, 3 * F + 11.5), R - 6.2, 1, TURQ, seg=40))
	# its small windows round the drum
	for k in range(3):
		for i in range(14):
			a = i / 14 * 2 * math.pi + (k % 2) * .22
			if abs(math.degrees(a) - 270) < 18:
				continue
			ob = box("A.win", (0, 0, 0), (2.6, .4, 3.4), GLASS)
			ob.matrix_world = Matrix.Translation((R * math.cos(a), R * math.sin(a), k * F + 5.5)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
			o.append(ob)
	# the red door under its little orange roof, facing the yard (-Y)
	o.append(box("A.door", (0, -R - .3, 4.4), (7, .8, 8.8), RED))
	o.append(box("A.doorframe", (0, -R - .5, 9.2), (9.4, 1.0, .8), WOOD))
	o.append(box("A.porchwall", (0, -R - 2.4, 6), (12, 4, 12), CREAM))
	o.append(box("A.porchdoor", (0, -R - 4.5, 4.4), (6.4, .4, 8.4), RED))
	o.append(hip_roof("A.porchroof", (0, -R - 2.6, 12), 12.4, 4.6, 2.6, 1.6, ORANGE, flare=.8))
	o.append(box("A.plate", (0, -R - 4.6, 10.4), (5, .3, 1.6), GREEN))
	# two low wings with orange roofs
	for sx in (-1, 1):
		cx = sx * (R + wing / 2 - 1)
		wd, wh = wing * .73, F * 1.65
		o.append(box("A.wing", (cx, 6, wh / 2), (wing, wd, wh), CREAM))
		o.append(box("A.wingband", (cx, 6, wh * .68), (wing + .4, wd + .4, .8), TURQ))
		o.append(hip_roof("A.wingroof", (cx, 6, wh), wing, wd, wing * .2, 2.4, ORANGE, flare=1.2))
		nw = int(wing / 7)
		for i in range(nw):
			xw = cx - wing / 2 + 4 + i * (wing - 8) / max(1, nw - 1)
			o.append(box("A.wwin", (xw, 6 - wd / 2 - .1, wh * .33), (3.6, .3, 4.2), GLASS))
			o.append(box("A.wwin", (xw, 6 - wd / 2 - .1, wh * .83), (3.6, .3, 3.2), GLASS))
	if not yard:
		return o
	# the yard: low wall, the tree and its swing on the left, posts for aiming
	o.append(box("A.yard", (0, -48, .05), (110, 50, .2), (214, 194, 150)))
	for c, s in (((-55, -48, 2.2), (1, 50, 4.4)), ((55, -48, 2.2), (1, 50, 4.4)),
	             ((-35, -73, 2.2), (40, 1, 4.4)), ((35, -73, 2.2), (40, 1, 4.4))):
		o.append(box("A.wall", c, s, CREAM))
		o.append(box("A.wallcap", (c[0], c[1], 4.7), (s[0] + .6, s[1] + .6, .6), ORANGE))
	tx, ty = -40, -60
	o.append(cyl("A.trunk", (tx, ty, 7), 1.6, 14, WOOD, seg=10, r2=1.1))
	o.append(box("A.branch", (tx + 4, ty, 12.6), (9, 1.1, 1.1), WOOD))
	for (dx, dy, dz, s) in ((0, 0, 17, 7.5), (5, 2, 15.5, 5.5), (-4, -1, 15, 5), (2, -3, 19, 4.6)):
		o.append(ball("A.leaves", (tx + dx, ty + dy, dz), (s, s, s * .75), LEAF if s > 5 else LEAF2))
	for sx in (5.2, 7.8):
		o.append(box("A.rope", (tx + sx, ty, 9.3), (.15, .15, 6.6), BLACK))
	o.append(box("A.seat", (tx + 6.5, ty, 6), (3.6, 1.2, .35), WOOD))
	for x in (14, 24, 34):
		o.append(cyl("A.post", (x, -60, 2.8), .9, 5.6, WOOD, seg=10))
	return o


PIECES = {
	"KHosp_Body":    (["H.walls", "H.centre", "H.band", "H.win", "H.frame", "H.cwin", "H.door", "H.plate", "H.plate2"], "box", True),
	"KHosp_Front":   (["H.awn", "H.cable", "H.shrub"], "none", False),
	"KHosp_Porch":   (["H.porch", "H.ppost"], "mesh", False),
	"KHosp_Roof":    (["H.deck", "H.skirt", "H.skirtrim", "H.tankbase", "H.tank", "H.tanktop", "H.kiosk", "H.kroof", "H.kband"], "mesh", False),
	"KHosp_Fence":   (["H.fence"], "mesh", False),
	"KAcad_Drum":    (["A.drum", "A.win", "A.crown", "A.crownroof", "A.cap", "A.door", "A.doorframe"], "mesh", True),
	"KAcad_Eaves":   (["A.eave", "A.eavetop"], "mesh", False),
	"KAcad_Porch":   (["A.porchwall", "A.porchdoor", "A.porchroof", "A.plate"], "mesh", False),
	"KAcad_Wings":   (["A.wing", "A.wingband", "A.wingroof", "A.wwin"], "mesh", True),
	"KAcad_Yard":    (["A.yard"], "box", False),
	"KAcad_Wall":    (["A.wall", "A.wallcap"], "mesh", True),
	"KAcad_Tree":    (["A.trunk", "A.branch", "A.leaves"], "mesh", False),
	"KAcad_Swing":   (["A.rope", "A.seat"], "none", False),
	"KAcad_Posts":   (["A.post"], "mesh", False),
}
PLACE = {"KHosp": "Hospital", "KAcad": "Academy"}
BUILD = {"Hospital": hospital, "Academy": academy}


def main(out):
	"""As village_kit.main, with these pieces."""
	VK.PIECES = {k: (PLACE[k.split("_")[0]], v[0], v[1], v[2]) for k, v in PIECES.items()}
	VK.BUILD = BUILD
	VK.SCALE = {"Hospital": 1.0, "Academy": 1.0}
	return VK.main(out)


if __name__ == "__main__" and "--" in sys.argv:
	main(sys.argv[sys.argv.index("--") + 1])
