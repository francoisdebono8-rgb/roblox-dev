# (22/12, 15 h 17, François: « ça va pas du tout… trop rectangulaire, sans âme… va t'inspirer de villages
# naruto sur Roblox ou sur le net pour ressentir l'âme… le rendu Blender de la map doit être poussé »)
# The KK1 village's kit, second pass. What the references have and the first pass lacked
# (docs/reports/village/kk1-2026-12-22/ame_du_village.md):
#   - matter: plaster, wood, clay roof tiles, cloth, metal; each part of a house is its own MeshPart in
#     its own Roblox material, the walls, roofs and cloth recoloured per house (no flat palette);
#   - silhouettes: roofs that overhang and flare, upper floors that jut out, balconies, outside stairs,
#     water tanks on stilts, sheds and pipes on the roofs, a round tower with its cone;
#   - a street level: wooden shop fronts, noren, awnings, lanterns by the doors, signboards (blank: no
#     lettering), crates, planters;
#   - the street's air: strings of lanterns and of little flags across the streets, nobori banners, stalls;
#   - trees with branches and leaves in clumps.
# Our own design throughout (DEC-064): no emblem, no lettering, nothing copied.
#   blender -b --python konoha_kk1_kit2.py -- <out dir>          (or: python3 with the bpy module)
# Writes kit2__<Group>.fbx (one object per sub-part, named <Piece>__<role>[_<n>]) and pieces2.json:
#   {piece: {"subs": [{"name", "role", "centre", "size", "tris", "rgb", "recolor"}], "foot": [w, d]}}
import bpy, bmesh, os, sys, json, math, random, importlib.util
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))


def _load(name):
	spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
	m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m


KW = _load("konoha_wave1")
VS = KW.VS
LEVEL = 11.0

# role -> (Roblox material, default colour, collides, a fighter runs on it, recoloured per house)
ROLES = {
	"wall":  ("Plaster", (232, 220, 196), True, True, True),
	"wood":  ("WoodPlanks", (150, 104, 66), True, True, False),
	"trim":  ("Wood", (96, 64, 42), False, False, False),
	"roof":  ("ClayRoofTiles", (196, 96, 58), True, False, True),
	"glass": ("SmoothPlastic", (54, 78, 88), False, False, False),
	"cloth": ("Fabric", (196, 64, 52), False, False, True),
	"metal": ("Metal", (170, 174, 172), True, False, False),
	"stone": ("Slate", (138, 130, 118), True, True, False),
	"lamp":  ("Neon", (255, 168, 96), False, False, True),
	"bark":  ("Wood", (104, 74, 52), True, False, False),
	"leaf":  ("Grass", (92, 140, 70), False, False, True),
	"paper": ("SmoothPlastic", (238, 228, 204), False, False, False),
	"rock":  ("Rock", (150, 128, 104), True, True, False),
	# (22/12, 16 h 48, the fights: « est-ce qu'on peut sauter sur les toits ») a house is seen in its parts
	# and stopped by two invisible solids of its own: a box flush with its walls (a fighter runs up it, a
	# heavy blow breaks a hole in it) and its roof without the eaves (the run up the wall comes over the
	# top instead of stalling under an eave); the outside stairs are walked on
	"col":     ("SmoothPlastic", (232, 220, 196), True, True, True),
	"roofcol": ("SmoothPlastic", (190, 92, 56), True, False, False),
	"stair":   ("WoodPlanks", (150, 104, 66), True, False, False),
}
C = {k: v[1] for k, v in ROLES.items()}


def b(pfx, role, c, s, rot=None, taper=None, rgb=None):
	return VS.box(pfx + "." + role, c, s, rgb or C[role], rot=rot, taper=taper)


def cy(pfx, role, c, r, h, seg=16, r2=None, rgb=None):
	return VS.cyl(pfx + "." + role, c, r, h, rgb or C[role], seg=seg, r2=r2)


def turned(ob, angle, about=(0, 0, 0)):
	"""Turn an object about the vertical through `about` (radians)."""
	ob.matrix_world = Matrix.Translation(about) @ Matrix.Rotation(angle, 4, 'Z') @ Matrix.Translation(-Vector(about)) @ ob.matrix_world
	return ob


def gable(pfx, role, c, w, d, h, over, flare=0.8, rgb=None):
	"""A gable roof, its ridge along X, eaves `over` out on every side, the eave ends turned up."""
	bm = bmesh.new()
	W, D = w / 2 + over, d / 2 + over
	v = {}
	for sx in (-1, 1):
		v[(sx, -1)] = bm.verts.new((sx * W, -D, flare * .5 if True else 0))
		v[(sx, 1)] = bm.verts.new((sx * W, D, flare * .5))
		v[(sx, 0)] = bm.verts.new((sx * W, 0, h))
	t = .5        # tiles' thickness: a slab, seen from under the eave
	for sy in (-1, 1):
		bm.faces.new((v[(-1, sy)], v[(1, sy)], v[(1, 0)], v[(-1, 0)]))
	for sx in (-1, 1):
		bm.faces.new((v[(sx, -1)], v[(sx, 0)], v[(sx, 1)]))
	bm.faces.new((v[(-1, -1)], v[(-1, 1)], v[(1, 1)], v[(1, -1)]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	for vv in bm.verts:
		vv.co += Vector(c)
	return VS.obj(pfx + "." + role, bm, rgb or C[role])


def hip(pfx, role, c, w, d, h, over, flare=1.2, rgb=None):
	return VS.hip_roof(pfx + "." + role, c, w, d, h, over, rgb or C[role], flare=flare)


def eave_band(pfx, c, w, d, z, over=2.2, drop=1.6):
	"""A skirt of tiles round a floor: four sloped slabs (the two-tier houses' middle roof)."""
	o = []
	for sx, sy, ww, dd in ((0, -1, w + 2 * over, over), (0, 1, w + 2 * over, over), (-1, 0, over, d), (1, 0, over, d)):
		cx = c[0] + sx * (w / 2 + over / 2); cyy = c[1] + sy * (d / 2 + over / 2)
		ax = 'X' if sy else 'Y'
		ang = 24 * (sy if sy else -sx)
		o.append(b(pfx, "roof", (cx, cyy, z - drop / 2), (ww, dd, .5), rot=(ax, ang)))
	return o


def window(pfx, x, y, z, nx, ny, wide=3.4, tall=4.2, shutter=False, rng=None):
	"""A window on a wall facing (nx, ny): the glass set in, a wooden frame, a sill; shutters or a
	lattice now and then."""
	o = []
	if ny:
		o.append(b(pfx, "glass", (x, y + ny * .05, z), (wide, .3, tall)))
		o.append(b(pfx, "trim", (x, y + ny * .25, z + tall / 2 + .25), (wide + .9, .5, .5)))
		o.append(b(pfx, "trim", (x, y + ny * .35, z - tall / 2 - .2), (wide + 1.2, .8, .4)))
		for sx in (-1, 1):
			o.append(b(pfx, "trim", (x + sx * (wide / 2 + .2), y + ny * .2, z), (.4, .4, tall)))
		if shutter:
			for sx in (-1, 1):
				o.append(b(pfx, "cloth", (x + sx * (wide / 2 + 1.1), y + ny * .3, z), (1.6, .25, tall), rgb=(110, 150, 140)))
		elif rng and rng.random() < .35:
			o.append(b(pfx, "trim", (x, y + ny * .2, z), (.22, .3, tall)))
			o.append(b(pfx, "trim", (x, y + ny * .2, z), (wide, .3, .22)))
	else:
		o.append(b(pfx, "glass", (x + nx * .05, y, z), (.3, wide, tall)))
		o.append(b(pfx, "trim", (x + nx * .25, y, z + tall / 2 + .25), (.5, wide + .9, .5)))
		o.append(b(pfx, "trim", (x + nx * .35, y, z - tall / 2 - .2), (.8, wide + 1.2, .4)))
	return o


def lantern(pfx, c, r=1.1, h=2.0, role="lamp", rgb=None):
	o = [cy(pfx, role, c, r, h, seg=10, r2=r * .9, rgb=rgb)]
	o.append(cy(pfx, "trim", (c[0], c[1], c[2] + h / 2 + .15), r * .6, .3, seg=8))
	o.append(cy(pfx, "trim", (c[0], c[1], c[2] - h / 2 - .15), r * .6, .3, seg=8))
	return o


def tank(pfx, x, y, z, r=2.6, h=5.0):
	o = []
	for sx in (-1, 1):
		for sy in (-1, 1):
			o.append(b(pfx, "metal", (x + sx * r * .6, y + sy * r * .6, z + 1.5), (.35, .35, 3)))
	o.append(cy(pfx, "metal", (x, y, z + 3 + h / 2), r, h, seg=14))
	o.append(cy(pfx, "metal", (x, y, z + 3 + h + .6), r * 1.02, 1.2, seg=14, r2=r * .3, rgb=(140, 146, 148)))
	return o


# ---------------------------------------------------------------------------------------------- houses
TYPES = [  # w, d (the lot's), the house's character
	{"w": 32, "d": 28, "kind": "shop"},
	{"w": 34, "d": 28, "kind": "balcony"},
	{"w": 30, "d": 28, "kind": "flat"},
	{"w": 30, "d": 30, "kind": "tower"},
	{"w": 36, "d": 30, "kind": "tiers"},
	{"w": 32, "d": 28, "kind": "wooden"},
]


def house(t, levels):
	"""One house, front to -Y (its street), centred on its lot."""
	T = TYPES[t]
	w, d = T["w"] - 3, T["d"] - 4
	H = levels * LEVEL
	p = "KH%d_%d" % (t, levels)
	rng = random.Random(t * 10 + levels)
	o = []
	kind = T["kind"]
	if kind == "tower":
		r = min(w, d) / 2 - .5
		o.append(cy(p, "col", (0, 0, H / 2), r, H, seg=12))
		o.append(cy(p, "roofcol", (0, 0, H + 5.5), r, 9.5, seg=12, r2=.6))
		o.append(cy(p, "stone", (0, 0, 1.6), r + .6, 3.2, seg=22))
		o.append(cy(p, "wall", (0, 0, H / 2 + 1.6), r, H - 3.2, seg=22))
		for k in range(1, levels + 1):
			o.append(VS.obj(p + ".trim", _ring_bm(r - .1, r + .7, k * LEVEL - .3, k * LEVEL + .6, 22), C["trim"]))
		o.append(cy(p, "roof", (0, 0, H + 5.5), r + 3.2, 9.5, seg=22, r2=.6))
		o.append(cy(p, "trim", (0, 0, H + 11), .35, 3, seg=6))
		for k in range(levels):
			for i in range(7):
				a = i / 7 * 2 * math.pi + .25
				if k == 0 and abs(((math.degrees(a) - 270) + 180) % 360 - 180) < 26:
					continue
				gl = b(p, "glass", (0, 0, 0), (2.6, .5, 3.8))
				gl.matrix_world = Matrix.Translation((r * math.cos(a), r * math.sin(a), k * LEVEL + 6)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
				o.append(gl)
				fr = b(p, "trim", (0, 0, 0), (3.4, .7, .45))
				fr.matrix_world = Matrix.Translation(((r + .2) * math.cos(a), (r + .2) * math.sin(a), k * LEVEL + 3.8)) @ Matrix.Rotation(a + math.pi / 2, 4, 'Z')
				o.append(fr)
		o.append(b(p, "wood", (0, -r - .1, 4), (4.6, 1.2, 8)))
		o.append(b(p, "cloth", (0, -r - 2.2, 8.6), (7, 4, .4), rot=('X', -16)))
		o += lantern(p, (3.6, -r - 1.2, 7))
		return o

	jut = 0.0      # (22/12) no floor juts out: the run up a wall would hit its underside
	# the ground floor: stone plinth; a wooden shop front for the shops and the wooden houses
	o.append(b(p, "col", (0, 0, H / 2), (w, d, H)))
	if kind == "flat":
		o.append(b(p, "roofcol", (0, 0, H + .2), (w, d, .4)))
	elif kind == "wooden":
		o.append(gable(p, "roofcol", (0, 0, H), w, d, 7.5, 0, flare=0))
	else:
		o.append(hip(p, "roofcol", (0, 0, H), w, d, min(w, d) * .32, 0, flare=0))
	o.append(b(p, "stone", (0, 0, .8), (w + .6, d + .6, 1.6)))
	gf = "wood" if kind in ("shop", "wooden") else "wall"
	o.append(b(p, gf, (0, 0, LEVEL / 2), (w, d, LEVEL)))
	for k in range(1, levels):
		jj = jut * (1 if k % 2 else .5)
		role = "wood" if kind == "wooden" else "wall"
		o.append(b(p, role, (0, 0, k * LEVEL + LEVEL / 2), (w + .2, d + 2 * jj, LEVEL)))
		o.append(b(p, "trim", (0, 0, k * LEVEL + .2), (w + .9, d + 2 * jj + .9, .8)))      # the floor's beam
	# corner posts, the timber frame read from the street
	for sx in (-1, 1):
		for sy in (-1, 1):
			o.append(b(p, "trim", (sx * (w / 2 + .1), sy * (d / 2 + jut + .1), H / 2), (.8, .8, H)))
	# windows, the front and the back, a few on the sides
	n = max(2, int(w / 8.5))
	for k in range(levels):
		z = k * LEVEL + 6.2
		jj = jut * (1 if k % 2 else .5) if k else 0
		for i in range(n):
			x = -w / 2 + w / (2 * n) + i * w / n
			if k == 0 and abs(x) < 6 and kind not in ("flat", "balcony", "tiers"):
				continue
			if k == 0 and kind == "shop":
				continue
			o += window(p, x, -d / 2 - jj - .1, z, 0, -1, shutter=(kind == "flat" and rng.random() < .4), rng=rng)
			o += window(p, x, d / 2 + jj + .1, z, 0, 1, rng=rng)
		for sx in (-1, 1):
			if rng.random() < .7:
				o += window(p, sx * (w / 2 + .1), rng.uniform(-d / 4, d / 4), z, sx, 0)
	# the door, its frame, a step
	o.append(b(p, "trim", (0, -d / 2 - .2, 4.2), (5.4, .6, 8.4)))
	o.append(b(p, "wood", (0, -d / 2 - .45, 4), (4.2, .3, 7.8), rgb=(120, 80, 50)))
	o.append(b(p, "stone", (0, -d / 2 - 1.6, .3), (7, 2.6, .6)))
	o += lantern(p, (3.9, -d / 2 - 1.3, 7.6), r=.9, h=1.7)
	o.append(b(p, "trim", (3.9, -d / 2 - .7, 8.9), (.3, 1.4, .3)))
	if kind == "shop":
		# a wide shop front: an open counter, noren strips, a long sloped awning, a blank signboard
		o.append(b(p, "trim", (0, -d / 2 - .3, 9.6), (w, .7, 1.2)))
		o.append(b(p, "glass", (-w / 4 - 1, -d / 2 - .05, 5), (w / 2 - 6, .3, 5.6), rgb=(70, 60, 50)))
		o.append(b(p, "wood", (-w / 4 - 1, -d / 2 - 1.2, 2.2), (w / 2 - 5, 2.2, 3.6)))
		for i in range(5):
			o.append(b(p, "cloth", (-w / 2 + 3 + i * (w / 2 - 4) / 4, -d / 2 - .6, 7.4), (w / 10 - .3, .15, 3.4)))
		o.append(b(p, "cloth", (0, -d / 2 - 2.6, 10.2), (w + 1, 5.2, .35), rot=('X', -18)))
		o.append(b(p, "wood", (w / 2 - 3, -d / 2 - .5, 14.5), (2.6, .5, 7), rgb=(84, 58, 40)))
		o.append(b(p, "paper", (w / 2 - 3, -d / 2 - .8, 14.5), (1.8, .2, 6)))
	elif kind == "balcony":
		for k in range(1, levels):
			z = k * LEVEL + .4
			yy = -d / 2 - jut - 1.8
			o.append(b(p, "wood", (0, yy, z), (w * .75, 3.6, .5)))
			o.append(b(p, "trim", (0, yy - 1.7, z + 1.8), (w * .75, .3, .35)))
			for i in range(9):
				o.append(b(p, "trim", (-w * .375 + i * w * .75 / 8, yy - 1.7, z + 1), (.25, .25, 2)))
			if rng.random() < .7:     # the washing on a pole
				o.append(b(p, "trim", (0, yy - 1.2, z + 4.6), (w * .7, .2, .2)))
				for i in range(4):
					o.append(VS.cloth(p + ".cloth", (-w * .3 + i * w * .2, yy - 1.2, z + 4.5), 3.2, 2.8,
					                  rng.choice([(236, 232, 220), (120, 160, 190), (214, 120, 90), (230, 200, 110)]), billow=.4, phase=i))
	elif kind == "tiers":
		o += eave_band(p, (0, 0), w, d + 2 * jut, LEVEL + .6)
	elif kind == "flat":
		# the outside stair up the right side
		steps = int(H / 1.6)
		for i in range(steps):
			z = i * 1.6
			yy = d / 2 - 2 - i * (d - 4) / steps
			o.append(b(p, "stair", (w / 2 + 1.8, yy, z + .4), (3.2, 1.6, .4)))
		# its stringer, a beam under the steps from the ground to the roof, and the rail above them
		run = math.hypot(d - 4, H)
		ang = math.degrees(math.atan2(H, d - 4))
		o.append(b(p, "stair", (w / 2 + 1.8, 0, H / 2 - .4), (1.0, run, .9), rot=('X', -ang)))
		o.append(b(p, "trim", (w / 2 + 3.3, 0, H / 2 + 2.6), (.3, run, .3), rot=('X', -ang)))
		for i in range(0, steps, 4):
			z = i * 1.6
			yy = d / 2 - 2 - i * (d - 4) / steps
			o.append(b(p, "trim", (w / 2 + 3.3, yy, z + 1.6), (.3, .3, 2.8)))
	# the roof
	if kind == "flat":
		o.append(b(p, "wall", (0, 0, H + .9), (w + .6, d + .6, 1.8)))
		o.append(b(p, "trim", (0, 0, H + 1.9), (w + 1.2, d + 1.2, .4)))
		o += tank(p, -w / 4, d / 6, H + 1.8)
		o.append(b(p, "wall", (w / 4, -d / 6, H + 4), (8, 7, 6)))
		o.append(hip(p, "roof", (w / 4, -d / 6, H + 7), 8, 7, 2.2, 1.2, flare=.6))
		o.append(b(p, "metal", (w / 2 - 1, d / 2 - 1, H / 2), (.6, .6, H)))         # a drainpipe
		o.append(b(p, "metal", (-w / 2 + 4, -d / 2 - 1, LEVEL + 5), (3, 1.6, 2.2)))  # the cooler box
	elif kind == "wooden":
		o.append(gable(p, "roof", (0, 0, H), w, d, 7.5, 2.6))
		o.append(b(p, "trim", (0, 0, H + 7.7), (w + 5.4, .9, .9)))
		for sx in (-1, 1):            # the porch's posts and its little roof
			o.append(b(p, "trim", (sx * 6, -d / 2 - 4, 4.6), (.8, .8, 9.2)))
		o.append(gable(p, "roof", (0, -d / 2 - 3, 9.2), 14, 6, 2, 1.2))
	else:
		ov = 2.6
		o.append(hip(p, "roof", (0, 0, H), w, d + 2 * jut, min(w, d) * .32, ov, flare=1.6))
		o.append(b(p, "trim", (0, 0, H + .2), (w + 2 * ov - .4, d + 2 * jut + 2 * ov - .4, .5)))
		if levels >= 3 and kind != "shop":
			o += tank(p, w / 4, d / 5, H + min(w, d) * .2, r=2.2, h=4)
	if kind in ("shop", "balcony") and levels >= 3:
		o.append(b(p, "metal", (-w / 2 - .4, d / 4, H / 2), (.5, .5, H)))
	return o


def _ring_bm(r0, r1, z0, z1, seg):
	bm = bmesh.new()
	vs = []
	for (r, z) in ((r0, z0), (r1, z0), (r1, z1), (r0, z1)):
		vs.append([bm.verts.new((r * math.cos(a), r * math.sin(a), z)) for a in [i / seg * 2 * math.pi for i in range(seg)]])
	for i in range(seg):
		j = (i + 1) % seg
		for k in range(4):
			a, bb = vs[k], vs[(k + 1) % 4]
			bm.faces.new((a[i], a[j], bb[j], bb[i]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	return bm


# ----------------------------------------------------------------------------------------------- trees
def blob(pfx, c, s, rng, rgb=None):
	"""A clump of leaves: an icosphere, its points pushed in and out."""
	bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)
	for v in bm.verts:
		k = 1 + rng.uniform(-.16, .16)
		v.co = Vector((v.co.x * s[0] * k, v.co.y * s[1] * k, v.co.z * s[2] * k)) + Vector(c)
	return VS.obj(pfx + ".leaf", bm, rgb or C["leaf"])


def tree(t):
	p = "KTree%d" % t
	rng = random.Random(40 + t)
	o = []
	h, r = ((15, 9), (21, 11), (12, 7))[t]
	o.append(cy(p, "bark", (0, 0, h * .35), 1.4, h * .7, seg=8, r2=1.0))
	for i in range(3):        # three branches out of the trunk
		a = i / 3 * 2 * math.pi + rng.uniform(0, 1)
		L = r * .7
		br = cy(p, "bark", (0, 0, 0), .55, L, seg=6, r2=.3)
		br.matrix_world = Matrix.Translation((math.cos(a) * L * .35, math.sin(a) * L * .35, h * .55)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Rotation(math.radians(55), 4, 'Y')
		o.append(br)
	for i in range(7):
		a = rng.uniform(0, 2 * math.pi); rr = rng.uniform(0, r * .55)
		s = rng.uniform(.45, .7) * r
		o.append(blob(p, (math.cos(a) * rr, math.sin(a) * rr, h * .75 + rng.uniform(-1, r * .5)), (s, s, s * .72), rng))
	return o


# ----------------------------------------------------------------------------------------------- props
SAG = 1.6


def strings():
	"""What hangs across the streets: a cable 10 studs long (stretched to its street in the game, its sag
	SAG at the middle), and what hangs from it, each placed on its own so nothing gets stretched: a paper
	lantern, a pair of little flags."""
	o = []
	o += KW.cable("KCable.metal", (-5, 0, 0), (5, 0, 0), SAG, (60, 58, 56), n=12, r=.14)
	o += lantern("KLantern", (0, 0, -1.25), r=.8, h=1.5)
	o.append(b("KLantern", "trim", (0, 0, -.2), (.12, .12, .4)))
	for i, rgb in enumerate(((214, 70, 56), (236, 200, 90))):
		f = bmesh.new()
		x = -.7 + i * 1.4
		a1 = f.verts.new((x - .6, 0, 0)); a2 = f.verts.new((x + .6, 0, 0)); a3 = f.verts.new((x, 0, -1.5))
		f.faces.new((a1, a2, a3))
		o.append(VS.obj("KFlags.cloth", f, rgb))
	return o


def props():
	o = []
	# a lantern post
	p = "KPost"
	o.append(b(p, "stone", (0, 0, .5), (1.6, 1.6, 1)))
	o.append(b(p, "trim", (0, 0, 6), (.6, .6, 11)))
	o.append(b(p, "trim", (0, -1.2, 11.2), (.4, 2.8, .4)))
	o += lantern(p, (0, -2.4, 9.8), r=.9, h=1.8)
	# a nobori banner
	p = "KBanner"
	o.append(b(p, "trim", (0, 0, 7), (.35, .35, 14)))
	o.append(b(p, "trim", (.0, -1.3, 13.6), (.25, 2.6, .25)))
	o.append(VS.cloth(p + ".cloth", (0, -1.3, 13.5), 2.4, 9, C["cloth"], billow=.25, yaw=90))
	# a stall: a counter, posts, a cloth roof, crates
	p = "KStall"
	o.append(b(p, "wood", (0, 0, 1.8), (10, 4, 3.6)))
	o.append(b(p, "trim", (0, 0, 3.7), (10.6, 4.6, .3)))
	for sx in (-1, 1):
		for sy in (-1, 1):
			o.append(b(p, "trim", (sx * 4.9, sy * 2.1, 4.5), (.4, .4, 9)))
	o.append(gable(p, "cloth", (0, 0, 8.6), 10, 4.4, 1.8, .8, flare=.2))
	for i in range(3):
		o.append(b(p, "wood", (-3 + i * 3, -.4, 4.4), (2.2, 2, 1.2), rgb=(170, 120, 74)))
		o.append(VS.ball(p + ".leaf", (-3 + i * 3, -.4, 5.3), (.9, .8, .5), [(214, 120, 60), (120, 170, 70), (230, 200, 90)][i]))
	# crates and a barrel
	p = "KCrates"
	o.append(b(p, "wood", (0, 0, 1.3), (2.6, 2.6, 2.6), rgb=(160, 112, 70)))
	o.append(b(p, "wood", (2.4, .4, 1), (2, 2, 2), rgb=(140, 98, 62)))
	o.append(b(p, "wood", (.6, .3, 3.3), (1.8, 1.8, 1.4), rgb=(176, 124, 80)))
	o.append(cy(p, "wood", (-2.2, .5, 1.5), 1.1, 3, seg=12, rgb=(130, 88, 56)))
	o.append(cy(p, "metal", (-2.2, .5, 2.6), 1.15, .25, seg=12))
	# a planter
	p = "KPlanter"
	o.append(b(p, "stone", (0, 0, 1), (5, 2, 2)))
	rng = random.Random(7)
	for i in range(3):
		o.append(blob(p, (-1.6 + i * 1.6, 0, 2.6), (1.4, 1.1, 1.1), rng, rgb=(84, 136, 66)))
	# a bench
	p = "KBench"
	o.append(b(p, "wood", (0, 0, 1.7), (6, 1.8, .4)))
	for sx in (-1, 1):
		o.append(b(p, "trim", (sx * 2.5, 0, .8), (.5, 1.6, 1.6)))
	return o


def wall():
	"""The village wall, 5 degrees of its circle (R 900): plaster on a stone foot, a wooden walkway,
	a tiled cap."""
	o = []
	R, T, H = 900.0, 10.0, 56.0
	n = 4
	for i in range(n):
		b0, b1 = math.radians(5) * i / n, math.radians(5) * (i + 1) / n
		am = (b0 + b1) / 2
		ln = 2 * R * math.sin((b1 - b0) / 2) + .4
		for role, (dz, tt, hh) in (("stone", (0, T + 1, 8)), ("wall", (8, T, H - 8)), ("trim", (H - 1, T + 1.6, 1.4))):
			ob = b("KWall", role, (0, 0, 0), (tt, ln, hh))
			ob.matrix_world = Matrix.Translation((R * math.cos(am), R * math.sin(am), dz + hh / 2)) @ Matrix.Rotation(am, 4, 'Z')
			o.append(ob)
		ob = b("KWall", "roof", (0, 0, 0), (T + 5, ln + .2, .6), rot=('Y', 0))
		ob.matrix_world = Matrix.Translation((R * math.cos(am), R * math.sin(am), H + .6)) @ Matrix.Rotation(am, 4, 'Z')
		o.append(ob)
		for j in range(2):
			a = b0 + (b1 - b0) * (j + .5) / 2
			ob = b("KWall", "trim", (0, 0, 0), (1.2, 1.2, H - 8))
			ob.matrix_world = Matrix.Translation(((R - T / 2 - .5) * math.cos(a), (R - T / 2 - .5) * math.sin(a), 8 + (H - 8) / 2)) @ Matrix.Rotation(a, 4, 'Z')
			o.append(ob)
	return o


GROUPS = {
	"Houses": lambda: sum([house(t, l) for t in range(6) for l in (2, 3, 4, 5)], []),
	"Trees": lambda: sum([tree(t) for t in range(3)], []),
	"Props": lambda: strings() + props(),
	"Wall": wall,
}


# -------------------------------------------------------------------------------------- landmarks, split
# The first kit's great places (hospital, academy, Kage, stadium, cliff, ramen, shops, police), split the
# same way: every colour of a piece its own sub-part, its material guessed from the part's name.
TOKENS = {
	"roof": {"eave", "eavetop", "crownroof", "porchroof", "wingroof", "pavroof", "roof", "kroof", "skirt", "skirtrim"},
	"glass": {"win", "cwin", "wwin"},
	"metal": {"cable", "tank", "tankbase", "tanktop", "fence"},
	"wood": {"door", "doorframe", "porchdoor", "counter", "stool", "post", "ppost", "frame", "plate", "top"},
	"cloth": {"noren", "awn"},
	"rock": {"rock", "niche"},
	"stone": {"stand", "floor", "deck", "cap"},
	"leaf": {"ridge", "shrub", "leaves"},
}


def role_of(name, rgb):
	"""The part's role from its name's second word ("H.cwin.004" -> cwin): exact words, so a wing is no
	window."""
	tok = name.split(".")[1] if "." in name else name
	for role, words in TOKENS.items():
		if tok in words:
			return role
	return "wall"


def collect_landmarks():
	"""Build the first kit's places (konoha_kk1_kit.GROUPS minus houses, trees, wall)."""
	K1 = _load("konoha_kk1_kit")
	out = {}
	P1 = K1.pieces()
	for place in ("Hospital", "Academy", "Kage", "Stadium", "Cliff", "Small"):
		K1.VS.COLLECT = bpy.data.collections.new("L_" + place); bpy.context.scene.collection.children.link(K1.VS.COLLECT)
		K1.GROUPS[place]()
		bpy.context.view_layer.update()
		obs = list(K1.VS.COLLECT.objects)
		for piece, (pl, prefixes, solid, wallflag) in P1.items():
			if pl != place:
				continue
			mem = [ob for ob in obs if ".".join(ob.name.split(".")[:2]) in prefixes]
			for ob in mem:
				rgb = _rgb(ob)
				role = role_of(ob.name, rgb)
				ob.name = "%s__%s_%d_%d_%d" % (piece, role, *rgb)
			out[piece] = {"place": place, "solid": solid, "wall": wallflag}
	return out


def _rgb(ob):
	import re
	m = ob.data.materials[0].name if ob.data.materials else ""
	g = re.search(r"_(\d+)_(\d+)_(\d+)$", m)
	return tuple(int(x) for x in g.groups()) if g else (200, 200, 200)


# --------------------------------------------------------------------------------------------- export
def join_sub(name, members):
	"""One mesh of several objects, in the kit's frame (their transforms applied)."""
	bm = bmesh.new()
	for ob in members:
		tmp = bmesh.new(); tmp.from_mesh(ob.data)
		tmp.transform(ob.matrix_world)
		me = bpy.data.meshes.new("t"); tmp.to_mesh(me); tmp.free()
		bm.from_mesh(me); bpy.data.meshes.remove(me)
	me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
	ob = bpy.data.objects.new(name, me)
	return ob


def main(out, landmarks=True):
	os.makedirs(out, exist_ok=True)
	for o in list(bpy.data.objects):
		bpy.data.objects.remove(o, do_unlink=True)
	scn = bpy.context.scene
	pieces = {}
	groups = {}
	for gname, fn in GROUPS.items():
		VS.COLLECT = bpy.data.collections.new(gname); scn.collection.children.link(VS.COLLECT)
		fn()
		bpy.context.view_layer.update()
		bypiece = {}
		for ob in list(VS.COLLECT.objects):
			piece, role = ob.name.split(".")[0], ob.name.split(".")[1]
			rgb = _rgb(ob)
			key = role if ROLES[role][4] else "%s_%d_%d_%d" % (role, *rgb)
			bypiece.setdefault(piece, {}).setdefault((role, key), []).append(ob)
		groups[gname] = bypiece
	if landmarks:
		lm = collect_landmarks()
		for piece, meta in lm.items():
			pass
		bpy.context.view_layer.update()
		for col in [c for c in bpy.data.collections if c.name.startswith("L_")]:
			bypiece = {}
			for ob in list(col.objects):
				if "__" not in ob.name:
					continue
				piece, rest = ob.name.split("__")
				rest = rest.split(".")[0]
				role = rest.split("_")[0]
				bypiece.setdefault(piece, {}).setdefault((role, rest), []).append(ob)
			groups[col.name[2:]] = bypiece
	tris_total = 0
	for gname, bypiece in groups.items():
		gcol = bpy.data.collections.new("X_" + gname); scn.collection.children.link(gcol)
		for piece, subs in bypiece.items():
			ent = {"group": gname, "subs": []}
			for i, ((role, key), members) in enumerate(sorted(subs.items())):
				name = "%s__%d" % (piece, i)
				ob = join_sub(name, members)
				gcol.objects.link(ob)
				vs = [v.co for v in ob.data.vertices]
				lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
				hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
				tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
				tris_total += tris
				rgb = _rgb(members[0])
				ent["subs"].append({"name": name, "role": role, "centre": [round(x, 3) for x in (lo + hi) / 2],
				                    "size": [round(x, 3) for x in hi - lo], "tris": tris, "rgb": list(rgb),
				                    "recolor": bool(ROLES[role][4]) and gname in ("Houses", "Trees", "Props")})
			pieces[piece] = ent
		# the FBX of the group: its joined sub-parts only
		bpy.ops.object.select_all(action='DESELECT')
		for ob in gcol.objects:
			ob.select_set(True)
		bpy.context.view_layer.objects.active = gcol.objects[0]
		bpy.ops.export_scene.fbx(filepath=os.path.join(out, "kit2__%s.fbx" % gname), use_selection=True, object_types={'MESH'},
		                         apply_scale_options='FBX_SCALE_UNITS', add_leaf_bones=False, bake_anim=False, mesh_smooth_type='FACE')
	json.dump({"roles": {k: list(v) for k, v in ROLES.items()}, "pieces": pieces}, open(os.path.join(out, "pieces2.json"), "w"), indent=0)
	return pieces, tris_total


if __name__ == "__main__" and "--" in sys.argv:
	a = sys.argv[sys.argv.index("--") + 1:]
	p, t = main(a[0])
	print(len(p), "pieces", sum(len(v["subs"]) for v in p.values()), "sub-parts", t, "tris")
