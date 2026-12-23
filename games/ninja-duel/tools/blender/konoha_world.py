# (23/12, 00 h 59, François: « modélise d'abord entièrement dans Blender, rendus quartier par quartier,
# lieu important par lieu important, texture prévue… donne une âme à NOTRE Konoha… couleurs plus vives,
# différents toits ») Every district and every landmark of our Konoha, modelled by hand on the avenue's
# primitives (konoha_avenue.py), each with ITS roof and ITS colours:
#   A the avenue      flat roofs + corrugated lean-tos in vivid teal, red, saffron, emerald
#   B the Kage        vermilion ring roofs and cones; the guardians' cliff (our own stone masks)
#   C the clans       grey kawara gables, white walls; each clan its lacquer colour on gates and caps
#   D the homes       round houses under turquoise / mint / coral DOMES, rounded blocks with tanks
#   E the river       stilt houses under moss shingle gables, red arched bridges, springs, shrine
#   F the great places hospital (green ring roof), the tournament stadium, the police post
#   G the greens      training posts, the memorial stone, the giant trees
# Our signature over the whole village: GIANT TREES growing through it, with platforms and plank
# walkways from roof to roof: the Hidden Leaf, and a ninja's road above the streets.
# No clan emblem, no lettering anywhere: our shapes, our colours.
#   python3 konoha_world.py <out dir> <scene> [w h samples]      scenes: see SCENES
import bpy, bmesh, math, random, os, sys
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import konoha_avenue as K
import konoha_kn as KN
from konoha_avenue import box, cyl, rounded_block, corrugated, tiled_gable, placed, shophouse, wooden_house, \
	round_tower, ramen_stand, pole, wire, lantern, barrel, crate, plant, mesh_obj, window, cut, roof_life, \
	M_plaster, M_wood, M_roof, M_tile, M_stone, M_cloth, M_metal, M_ground, M_leaf, glow, glass, grimy, LEVEL, WOOD_D, WOOD_L

# ------------------------------------------------------------------------------------- our palette
VIVID_WALL = [(240, 222, 186), (236, 170, 140), (150, 206, 196), (244, 206, 120), (170, 210, 160), (176, 200, 230), (232, 176, 178), (246, 236, 214)]
VIVID_ROOF = [(40, 150, 150), (200, 64, 52), (232, 168, 44), (46, 140, 90), (60, 110, 180), (214, 104, 60)]
VIVID_CLOTH = [(36, 70, 150), (200, 46, 40), (30, 140, 120), (236, 170, 40), (140, 60, 140)]
VERMILION = (222, 84, 44)
CLAN = {"indigo": (52, 64, 150), "crimson": (176, 36, 48), "violet": (118, 70, 150), "jade": (40, 140, 100), "amber": (210, 140, 30)}
DOME = [(70, 190, 190), (130, 210, 170), (236, 130, 110), (100, 160, 220), (240, 190, 80)]
MOSS = (96, 128, 70)
R = random.Random(23)
EXPO = float(os.environ.get('KW_EXPO', '-0.35'))


def M_water():
	key = ("water",)
	if key in K.MATS:
		return K.MATS[key]
	m = bpy.data.materials.new("water"); nt = K._nodes(m)
	out = nt.nodes.new("ShaderNodeOutputMaterial"); b = nt.nodes.new("ShaderNodeBsdfPrincipled")
	b.inputs["Base Color"].default_value = (*K.lin((40, 130, 150)), 1); b.inputs["Roughness"].default_value = .06
	tx = nt.nodes.new("ShaderNodeTexNoise"); tx.inputs["Scale"].default_value = .4
	bp = nt.nodes.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .15
	nt.links.new(tx.outputs["Fac"], bp.inputs["Height"]); nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
	nt.links.new(b.outputs[0], out.inputs["Surface"])
	K.MATS[key] = m
	return m


def M_lacquer(c): return grimy("lacquer", c, rough=.35, scale=3, grime=.3, bump=.05)
def M_grass(): return grimy("grass", (92, 138, 62), rough=.95, scale=.08, grime=.3, bump=.4)
def M_gravel(): return grimy("gravel", (200, 196, 184), rough=.95, scale=8, grime=.2, bump=.6)
def M_sand(): return grimy("sand", (214, 190, 140), rough=.98, scale=.1, grime=.2, bump=.3)


def sphere(name, c, r, mat, sub=3, rough=0.0, scale=(1, 1, 1), seed=0, half=False):
	bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
	rr = random.Random(seed)
	for v in bm.verts:
		v.co *= 1 + rr.uniform(-rough, rough)
	if half:
		bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -.05], context='VERTS')
	bm.transform(Matrix.Diagonal((scale[0], scale[1], scale[2], 1)))   # baked: textures keep their size
	ob = mesh_obj(name, bm, mat)
	ob.location = c
	for p in ob.data.polygons:
		p.use_smooth = True
	return ob


def ground(c, w, d, mat, z=-.25):
	return box("ground", Vector((c[0], c[1], z)), (w, d, .5), mat, bev=0)


# ------------------------------------------------------------------------------------ new buildings
def dome_house(p, r, levels, wall, dome):
	"""D: a round house under a coloured dome, a ring of eave, round windows, a door hood; the dome
	tops a ninja can run over."""
	o = []
	H = levels * LEVEL
	wm = M_plaster(wall)
	o.append(cyl(p + "_base", (0, 0, 1), r + .4, 2, M_stone((170, 160, 146)), seg=32))
	body = cyl(p + "_drum", (0, 0, H / 2 + 1), r, H - 2, wm, seg=40, bev=0)
	cutters = []
	for k in range(levels):
		for i in range(6):
			a = i / 6 * 2 * math.pi + k * .5
			if k == 0 and abs(((math.degrees(a) - 270) + 180) % 360 - 180) < 35:
				continue
			kc, parts = window(p + "_w", (r * math.cos(a), r * math.sin(a), k * LEVEL + 6), (math.cos(a), math.sin(a), 0), 2.4, 3.6, M_wood(WOOD_D), shutters=M_lacquer(dome) if (i + k) % 3 == 0 else None)
			cutters.append(kc); o += parts
	cut(body, cutters); o.append(body); o += cutters
	o.append(cyl(p + "_eave", (0, 0, H + .3), r + 2.2, .8, M_wood(WOOD_D), seg=40))
	o.append(sphere(p + "_dome", (0, 0, H + .6), 1, M_lacquer(dome), sub=4, scale=(r + 1.6, r + 1.6, r * .7), half=True))
	o.append(cyl(p + "_vent", (0, 0, H + r * .7 + 1.2), 1.0, 2.4, M_metal((130, 130, 124)), seg=12))
	o.append(box(p + "_door", Vector((0, -r - .2, 4.2)), (4, 1, 8.4), M_wood(WOOD_L)))
	o.append(corrugated(p + "_hood", Vector((0, -r - 1.8, 9.2)), 6.4, 3.2, .9, M_roof(dome)))
	return o


def block_home(p, w, d, levels, wall, roofc):
	"""D: a rounded-corner block of homes: flat roof with a coloured lip, tank, laundry, balconies."""
	o = []
	H = levels * LEVEL
	wm = M_plaster(wall)
	body = rounded_block(p + "_body", Vector((0, 0, 0)), w, d, H, 4, wm)
	cutters = []
	for k in range(levels):
		n = max(2, int(w / 7))
		for i in range(n):
			kc, parts = window(p + "_w", (-w / 2 + (i + .5) * w / n, -d / 2, k * LEVEL + 6), (0, -1, 0), 3.4, 4.4, M_wood(WOOD_D), shutters=M_lacquer(roofc) if (i + k) % 2 else None)
			cutters.append(kc); o += parts
	cut(body, cutters); o.append(body); o += cutters
	o.append(rounded_block(p + "_lip", Vector((0, 0, H)), w + 1.4, d + 1.4, 1.0, 4.6, M_lacquer(roofc)))
	o.append(box(p + "_door", Vector((w / 4, -d / 2 - .2, 4.2)), (4, .8, 8.4), M_wood(WOOD_L)))
	o.append(corrugated(p + "_hood", Vector((w / 4, -d / 2 - 1.8, 9.2)), 6.4, 3.2, .9, M_roof(roofc)))
	for k in range(1, levels):
		o.append(box(p + "_balc", Vector((-w / 4, -d / 2 - 1.4, k * LEVEL + .3)), (w / 3, 2.8, .4), M_wood(WOOD_L)))
		o.append(box(p + "_brail", Vector((-w / 4, -d / 2 - 2.7, k * LEVEL + 1.6)), (w / 3, .25, 2.4), M_wood(WOOD_D), bev=0))
	o += roof_life(p, w, d, H, wm, roofc, R.uniform(-w / 5, w / 5))
	return o


def kawara_house(p, w, d, levels, accent, wall=(244, 240, 230)):
	"""C: a clan house: white plaster on a stone base, dark posts, a deep grey kawara gable roof with
	upturned ends, an accent-lacquered veranda; one storey or two."""
	o = []
	H = levels * LEVEL
	o.append(box(p + "_base", Vector((0, 0, 1)), (w + 1, d + 1, 2), M_stone((150, 146, 138))))
	o.append(box(p + "_body", Vector((0, 0, H / 2 + 2)), (w, d, H), M_plaster(wall), bev=.1))
	for i in range(int(w / 5) + 1):
		x = -w / 2 + i * w / int(w / 5)
		o.append(box(p + "_post", Vector((x, -d / 2 - .25, H / 2 + 2)), (.8, .6, H), M_wood((60, 44, 34)), bev=.05))
	for k in range(levels):
		for i in range(int(w / 5)):
			x = -w / 2 + (i + .5) * w / int(w / 5)
			o.append(box(p + "_shoji", Vector((x, -d / 2 - .1, k * LEVEL + 7)), (w / int(w / 5) - 1.6, .2, 6.4), M_cloth((246, 240, 224)), bev=0))
			for q in range(3):
				o.append(box(p + "_sl", Vector((x, -d / 2 - .3, k * LEVEL + 4.6 + q * 2.2)), (w / int(w / 5) - 1.6, .12, .14), M_wood((60, 44, 34)), bev=0))
	# the veranda
	o.append(box(p + "_veranda", Vector((0, -d / 2 - 2.4, 2.2)), (w + 2, 4.4, .6), M_wood(WOOD_L)))
	for i in range(int(w / 6) + 1):
		o.append(box(p + "_vpost", Vector((-w / 2 - .6 + i * (w + 1.2) / int(w / 6), -d / 2 - 4.3, 6)), (.8, .8, 8), M_lacquer(accent)))
	o += tiled_gable(p + "_vroof", Vector((0, -d / 2 - 3.4, 10)), w + 2, 1.6, 1.6, 1.4, M_tile((88, 92, 102)))
	o += tiled_gable(p + "_roof", Vector((0, 0, H + 2)), w, d, d * .32, 3.0, M_tile((80, 84, 96)))
	for sx in (-1, 1):
		o.append(cyl(p + "_onigawara", (sx * (w / 2 + 3.2), 0, H + 2 + d * .32 + .9), .9, 2.4, M_tile((70, 74, 86)), seg=8, r2=.3))
	return o


def clan_compound(p, w, d, accent, houses):
	"""C: white walls under a grey tile cap, a covered gate lacquered in the clan's colour, a gravel
	court with a pine and stone lanterns, the houses inside; the clan's cloth on the gate (no sign)."""
	o = []
	wall_h = 9
	for (cx, cy, lx, ly) in ((0, -d / 2, w, 1.6), (0, d / 2, w, 1.6), (-w / 2, 0, 1.6, d), (w / 2, 0, 1.6, d)):
		if cy == -d / 2:
			for side in (-1, 1):   # the front wall, open in the middle for the gate
				seg = (w - 14) / 2
				x = side * (7 + seg / 2)
				o.append(box(p + "_wall", Vector((x, cy, wall_h / 2)), (seg, 1.6, wall_h), M_plaster((246, 242, 232)), bev=.1))
				o.append(box(p + "_wstone", Vector((x, cy - .1, 1.2)), (seg, 1.8, 2.4), M_stone((140, 136, 128))))
				o.append(corrugated(p + "_cap", Vector((x, cy, wall_h + .5)), seg + .4, 3.2, 0, M_tile((86, 90, 100)), ribs=int(seg / .9)))
				o.append(box(p + "_capband", Vector((x, cy, wall_h - .6)), (seg + .2, 1.9, .8), M_lacquer(accent), bev=0))
			continue
		o.append(box(p + "_wall", Vector((cx, cy, wall_h / 2)), (lx, ly, wall_h), M_plaster((246, 242, 232)), bev=.1))
		o.append(box(p + "_wstone", Vector((cx, cy, 1.2)), (lx + .2, ly + .2, 2.4), M_stone((140, 136, 128))))
		rot = 0 if lx > ly else math.pi / 2
		ln = max(lx, ly)
		o.append(corrugated(p + "_cap", Vector((cx, cy, wall_h + .5)), ln + .4, 3.2, 0, M_tile((86, 90, 100)), ribs=int(ln / .9), rot=rot))
		o.append(box(p + "_capband", Vector((cx, cy, wall_h - .6)), (lx + .2, ly + .2, .8), M_lacquer(accent), bev=0))
	# the gate
	for sx in (-1, 1):
		o.append(box(p + "_gpost", Vector((sx * 6.2, -d / 2, 7)), (1.6, 1.6, 14), M_lacquer(accent)))
	o.append(box(p + "_gbeam", Vector((0, -d / 2, 13.2)), (15, 1.8, 1.2), M_lacquer(accent)))
	o += tiled_gable(p + "_groof", Vector((0, -d / 2, 14)), 14, 3, 2.6, 2.0, M_tile((80, 84, 96)))
	for sx in (-1, 1):
		door = box(p + "_gdoor", Vector((sx * 3.6, -d / 2 - .6 - 1.4, 6)), (5.2, .5, 11), M_wood((70, 52, 40)), rot=sx * .6)
		o.append(door)
	o.append(box(p + "_gcloth", Vector((0, -d / 2 - 1.1, 10.4)), (10, .12, 3.4), M_cloth(accent), bev=0))
	# the court
	o.append(box(p + "_court", Vector((0, 0, .05)), (w - 2, d - 2, .3), M_gravel(), bev=0))
	for (hx, hy, hw, hd, lv) in houses:
		o += placed(kawara_house(p + "_h%d" % len(o), hw, hd, lv, accent), Matrix.Translation((hx, hy, 0)))
	o += pine(p + "_pine", (w / 2 - 10, -d / 2 + 12, 0))
	for sx in (-1, 1):
		o += stone_lantern(p + "_sl", (sx * 9, -d / 2 + 8, 0))
	return o


def pine(p, at, h=26):
	o = [cyl(p + "_trunk", (at[0], at[1], at[2] + h / 2), 1.2, h, M_wood((90, 70, 56)), seg=10, r2=.6)]
	rr = random.Random(hash(p))
	for k in range(5):
		z = at[2] + h * (.45 + k * .12)
		a = rr.uniform(0, 6.28); rx = rr.uniform(2, 5)
		o.append(sphere(p + "_pad", (at[0] + rx * math.cos(a), at[1] + rx * math.sin(a), z), 1, M_leaf((50, 100, 60)), sub=2, rough=.2, scale=(6 - k * .6, 5 - k * .5, 1.8), seed=k))
	return o


def stone_lantern(p, at):
	x, y, z = at
	return [cyl(p, (x, y, z + .6), 1.4, 1.2, M_stone((160, 156, 146)), seg=8),
	        cyl(p, (x, y, z + 3), .5, 4, M_stone((160, 156, 146)), seg=8),
	        box(p, Vector((x, y, z + 5.6)), (2.2, 2.2, 1.6), M_stone((160, 156, 146)), bev=.2),
	        box(p + "_light", Vector((x, y, z + 5.6)), (1.4, 2.4, .9), glow((255, 210, 140), 1.5), bev=0),
	        cyl(p, (x, y, z + 7), 2.2, 1.2, M_stone((150, 146, 136)), seg=4, r2=.4)]


def giant_tree(p, at, h=110, r=7, deck=(44, 70), canopy=36):
	"""Our signature: a giant tree through the village, root flares, a trunk you can climb, decks
	ringed with rails at two heights, a canopy of leaf masses."""
	o = []
	x, y, z = at
	o.append(cyl(p + "_trunk", (x, y, z + h / 2), r, h, M_wood((110, 82, 60)), seg=20, r2=r * .55, bev=0))
	for k in range(7):
		a = k / 7 * 6.28
		root = cyl(p + "_root", (0, 0, 0), r * .45, 18, M_wood((106, 80, 58)), seg=10, r2=r * .15, bev=0)
		root.matrix_world = Matrix.Translation((x + r * .9 * math.cos(a), y + r * .9 * math.sin(a), z + 4)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Rotation(math.radians(70), 4, 'Y')
		o.append(root)
	for dz in deck:
		o.append(cyl(p + "_deck", (x, y, z + dz), r + 6, 1.0, M_wood(WOOD_L), seg=28))
		for k in range(20):
			a = k / 20 * 6.28
			o.append(box(p + "_dp", Vector((x + (r + 5.6) * math.cos(a), y + (r + 5.6) * math.sin(a), z + dz + 1.8)), (.4, .4, 3), M_wood(WOOD_D), bev=0))
		o.append(cyl(p + "_drail", (x, y, z + dz + 3.2), r + 5.8, .35, M_wood(WOOD_D), seg=28, bev=0))
		for k in range(6):
			a = k / 6 * 6.28
			o += lantern(p + "_dl", (x + (r + 4.6) * math.cos(a), y + (r + 4.6) * math.sin(a), z + dz - 2.2), r=.7, h=1.4, rgb=(255, 214, 140))
	rr = random.Random(hash(p))
	for k in range(14):
		a = rr.uniform(0, 6.28); rd = rr.uniform(0, canopy * .7)
		o.append(sphere(p + "_leaf", (x + rd * math.cos(a), y + rd * math.sin(a), z + h + rr.uniform(-12, 10)), 1, M_leaf((60 + rr.randint(0, 30), 120 + rr.randint(0, 30), 60)), sub=2, rough=.25, scale=(rr.uniform(14, 22),) * 2 + (rr.uniform(9, 14),), seed=k))
	for k in range(5):
		a = k / 5 * 6.28 + .3
		br = cyl(p + "_branch", (0, 0, 0), r * .35, canopy * .9, M_wood((106, 80, 58)), seg=10, r2=r * .12, bev=0)
		br.matrix_world = Matrix.Translation((x + canopy * .35 * math.cos(a), y + canopy * .35 * math.sin(a), z + h - 14)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Rotation(math.radians(60), 4, 'Y')
		o.append(br)
	return o


def walkway(p, a, b, w=4):
	"""A plank walkway with rope rails between two points (a deck and a roof): the ninja's road."""
	a, b = Vector(a), Vector(b)
	d = b - a
	L = d.length; n = int(L / 1.2)
	o = []
	ang = math.atan2(d.y, d.x)
	for i in range(n):
		t = (i + .5) / n
		q = a.lerp(b, t); q.z -= 1.6 * 4 * t * (1 - t)
		o.append(box(p + "_plank", q, (1.0, w, .35), M_wood((150 + (i % 3) * 8, 112, 74)), bev=.05, rot=ang))
	for s in (-1, 1):
		off = Vector((-math.sin(ang), math.cos(ang), 0)) * s * w / 2
		o += wire(p + "_rope", a + off + Vector((0, 0, 3)), b + off + Vector((0, 0, 3)), sag=2.0, r=.12, mat=M_wood((180, 150, 100)))[0]
	return o


def stilt_house(p, w, d, wall, roof=MOSS):
	"""E: a timber house on posts over the water, a deck, a moss-green shingle gable."""
	o = []
	for sx in (-1, 0, 1):
		for sy in (-1, 1):
			o.append(cyl(p + "_stilt", (sx * (w / 2 - 1), sy * (d / 2 - 1), 2), .7, 8, M_wood((80, 62, 48)), seg=8))
	o.append(box(p + "_floor", Vector((0, -2, 6.2)), (w + 2, d + 6, .8), M_wood(WOOD_L)))
	o.append(box(p + "_body", Vector((0, 0, 6.6 + LEVEL / 2)), (w, d, LEVEL), M_wood((130, 96, 66)), bev=.1))
	for i in range(int(w / 3)):
		o.append(box(p + "_board", Vector((-w / 2 + (i + .5) * w / int(w / 3), -d / 2 - .15, 6.6 + LEVEL / 2)), (.18, .2, LEVEL), M_wood((96, 70, 50)), bev=0))
	o.append(box(p + "_panel", Vector((0, -d / 2 - .3, 6.6 + LEVEL * .6)), (w * .6, .2, 4), M_plaster(wall), bev=0))
	o.append(box(p + "_door", Vector((w / 4, -d / 2 - .3, 6.6 + 4)), (3.4, .3, 7.6), M_wood(WOOD_D), bev=0))
	o += tiled_gable(p + "_roof", Vector((0, 0, 6.6 + LEVEL)), w, d, 5, 2.2, KN.kn("toit_planches", 9))
	return o


def arch_bridge(p, at, length, width=10, accent=(210, 52, 40), rot=0.0):
	"""E: a red arched bridge, its deck in boards, lacquered rails and posts with caps."""
	o = []
	n = 24
	for i in range(n):
		t = (i + .5) / n
		x = -length / 2 + t * length
		z = 6 + 5 * math.sin(math.pi * t)
		o.append(box(p + "_deck", Vector((x, 0, z)), (length / n + .1, width, .6), M_wood(WOOD_L), bev=0))
	for s in (-1, 1):
		for i in range(n + 1):
			t = i / n
			x = -length / 2 + t * length
			z = 6 + 5 * math.sin(math.pi * t)
			if i % 3 == 0:
				o.append(box(p + "_post", Vector((x, s * width / 2, z + 1.8)), (.7, .7, 3.6), M_lacquer(accent), bev=.05))
				o.append(cyl(p + "_cap", (x, s * width / 2, z + 3.9), .55, .7, M_metal((180, 150, 70)), seg=10, r2=.1, bev=0))
			if i < n:
				t2 = (i + 1) / n
				z2 = 6 + 5 * math.sin(math.pi * t2)
				rail = box(p + "_rail", Vector((x + length / n / 2, s * width / 2, (z + z2) / 2 + 3.0)), (length / n + .2, .5, .4), M_lacquer(accent), bev=0)
				o.append(rail)
	for s in (-1, 1):
		o.append(box(p + "_pier", Vector((s * length * .3, 0, 2.5)), (2.4, width - 2, 8), M_stone((140, 132, 120))))
	placed(o, Matrix.Translation(at) @ Matrix.Rotation(rot, 4, 'Z'))
	return o


def torii(p, at, h=20, w=16, accent=(220, 60, 40), rot=0.0):
	o = []
	for sx in (-1, 1):
		o.append(cyl(p + "_pillar", (sx * w / 2, 0, h / 2), 1.0, h, M_lacquer(accent), seg=16))
		o.append(cyl(p + "_foot", (sx * w / 2, 0, .8), 1.4, 1.6, M_wood((40, 34, 30)), seg=16))
	o.append(box(p + "_nuki", Vector((0, 0, h * .75)), (w + 3, 1.2, 1.2), M_lacquer(accent)))
	top = box(p + "_kasagi", Vector((0, 0, h + .8)), (w + 8, 2.2, 1.6), M_wood((40, 34, 30)))
	o.append(top)
	o.append(box(p + "_shimaki", Vector((0, 0, h - .4)), (w + 6, 1.8, 1.2), M_lacquer(accent)))
	placed(o, Matrix.Translation(at) @ Matrix.Rotation(rot, 4, 'Z'))
	return o


def training_post(p, at):
	x, y, z = at
	o = [cyl(p, (x, y, z + 4), .9, 8, M_wood((150, 112, 74)), seg=12, bev=.2)]
	for dz in (3, 5.2):
		o.append(cyl(p + "_rope", (x, y, z + dz), 1.0, .5, M_wood((200, 170, 120)), seg=12, bev=0))
	return o


# -------------------------------------------------------------------------------------- landmarks
def kage_tower(p, at):
	"""B: our Kage's tower: a great drum in warm cream on a stone plinth, three vermilion ring roofs
	stepping in, a balcony ring, wide stairs, plain cloth flags; the top a deck to land on."""
	o = []
	x, y, z = at
	o.append(cyl(p + "_plinth", (x, y, z + 3), 62, 6, M_stone((176, 164, 146)), seg=64))
	for k, (r, h0, h1) in enumerate(((52, 6, 40), (44, 40, 68), (36, 68, 92))):
		body = cyl(p + "_drum", (x, y, z + (h0 + h1) / 2), r, h1 - h0, M_plaster((246, 226, 190)), seg=64, bev=0)
		cutters = []
		for i in range(int(r * .6)):
			a = i / int(r * .6) * 6.28
			for zz in range(int(h0 + 8), int(h1 - 4), 11):
				kc, parts = window(p + "_w", (x + r * math.cos(a), y + r * math.sin(a), z + zz), (math.cos(a), math.sin(a), 0), 3.0, 4.6, M_wood(WOOD_D), sill=False)
				cutters.append(kc); o += parts
		cut(body, cutters); o.append(body); o += cutters
		o.append(cyl(p + "_ring", (x, y, z + h1 + 1.5), r + 7, 3, M_lacquer(VERMILION), seg=64, r2=r - 1))
		o.append(cyl(p + "_ringband", (x, y, z + h1 - .2), r + 7.2, .8, M_wood((70, 40, 30)), seg=64, bev=0))
	o.append(cyl(p + "_crown", (x, y, z + 98), 30, 8, M_lacquer(VERMILION), seg=64, r2=18))
	o.append(cyl(p + "_deck", (x, y, z + 102.5), 18, 1, M_wood(WOOD_L), seg=48))
	for k in range(24):
		a = k / 24 * 6.28
		o.append(box(p + "_rp", Vector((x + 17.5 * math.cos(a), y + 17.5 * math.sin(a), z + 104.5)), (.5, .5, 3), M_wood(WOOD_D), bev=0))
	for k, c in enumerate(VIVID_CLOTH):
		a = math.radians(200 + k * 12)
		px, py = x + 60 * math.cos(a), y + 60 * math.sin(a)
		o.append(cyl(p + "_flagpole", (px, py, z + 18), .4, 36, M_wood(WOOD_D), seg=8, bev=0))
		o.append(box(p + "_flag", Vector((px, py - 3, z + 31)), (.1, 6, 10), M_cloth(c), bev=0))
	# the stairs up to the plinth, toward -X (the avenue)
	for i in range(8):
		o.append(box(p + "_step", Vector((x - 62 - 4 - i * 1.6, y, z + 6 - (i + .5) * .75)), (1.6, 30, .75 * (8 - i)), M_stone((186, 174, 156)), bev=.1))
	return o


def guardian_cliff(p, at, length=560, h=190):
	"""B: the cliff above the village, and in it our own carved guardians: four great stone masks,
	brows and eye-slits and closed mouths, not anyone's face."""
	o = []
	x, y, z = at
	rr = random.Random(77)
	for i in range(int(length / 26)):
		yy = y - length / 2 + i * 26
		hh = h + rr.uniform(-25, 15)
		for j in range(4):
			o.append(sphere(p + "_rock", (x + rr.uniform(-4, 10), yy + rr.uniform(-6, 6), z + hh * (j + .5) / 4), 1, KN.kn("roche_falaise", 40), sub=2, rough=.18,
			                scale=(40 + rr.uniform(-6, 8), 22 + rr.uniform(-4, 6), hh / 4 * .75 + rr.uniform(0, 8)), seed=i * 7 + j))
	for k in range(4):
		yy = y - 150 + k * 100
		fz = z + h - 70
		# a guardian's mask: a smooth oval cut into the rock, a heavy brow ridge, deep eye sockets, a
		# straight nose ridge, a horned crest; no mouth: guardians watch, they do not speak
		o.append(sphere(p + "_mask", (x - 36, yy, fz), 1, KN.kn("roche_falaise", 30), sub=4, scale=(14, 30, 42), seed=k))
		o.append(box(p + "_brow", Vector((x - 48, yy, fz + 11)), (8, 46, 6), KN.kn("roche_falaise", 30), bev=2.5))
		for s_ in (-1, 1):
			o.append(sphere(p + "_eye", (x - 47.5, yy + s_ * 11, fz + 5.5), 1, M_stone((34, 30, 28)), sub=2, scale=(2.4, 7.5, 1.7)))
		o.append(box(p + "_nose", Vector((x - 49, yy, fz - 6)), (5, 5, 16), KN.kn("roche_falaise", 30), bev=2))
		for s_ in (-1, 1):
			horn = cyl(p + "_horn", (0, 0, 0), 4, 22, KN.kn("roche_falaise", 30), seg=10, r2=.6, bev=0)
			horn.matrix_world = Matrix.Translation((x - 40, yy + s_ * 20, fz + 34)) @ Matrix.Rotation(-s_ * math.radians(28), 4, 'X')
			o.append(horn)
	o.append(box(p + "_top", Vector((x + 60, y, z + h - 4)), (120, length, 10), M_grass(), bev=0))
	for i in range(18):
		o += pine(p + "_ptree%d" % i, (x + 40 + rr.uniform(0, 40), y - length / 2 + 20 + i * (length - 40) / 17, z + h), h=rr.uniform(18, 30))
	return o


def library(p, r, wall=(240, 226, 196)):
	"""B: the archive: one of François's tiered towers."""
	return tier_tower(p, r, 3, wall, VERMILION)


def academy(p):
	"""A two-storey long hall in sunny plaster with a round central tower and red ring roof, timber
	verandas, a yard with training posts, a big tree with a deck (our swing-free version)."""
	o = []
	for side in (-1, 1):
		wing = placed(kawara_house(p + "_wing%d" % side, 56, 22, 2, (210, 70, 40), wall=(250, 226, 160)), Matrix.Translation((side * 40, 0, 0)))
		o += wing
	o += placed(round_tower(p + "_tower", 14, 4, (250, 226, 160), VERMILION), Matrix.Translation((0, 0, 0)))
	o.append(cyl(p + "_tring", (0, 0, 3 * LEVEL + 1), 20, 2, M_lacquer(VERMILION), seg=40, r2=15))
	o.append(box(p + "_yard", Vector((0, -50, .05)), (150, 70, .3), M_sand(), bev=0))
	for i in range(6):
		o += training_post(p + "_tp%d" % i, (-50 + i * 8, -66, 0))
	o += giant_tree(p + "_tree", (52, -58, 0), h=60, r=4, deck=(22,), canopy=22)
	return o


def hospital(p):
	"""F: the hospital: a great white rounded block, green-ring roof (ours, no sign), rows of windows
	with green shutters, a covered entrance, a roof garden."""
	o = []
	w, d, H = 110, 50, 5 * LEVEL
	wm = M_plaster((248, 246, 238))
	body = rounded_block(p + "_body", Vector((0, 0, 0)), w, d, H, 14, wm)
	cutters = []
	for k in range(1, 5):
		for i in range(12):
			kc, parts = window(p + "_w", (-w / 2 + 8 + i * (w - 16) / 11, -d / 2, k * LEVEL + 6), (0, -1, 0), 3.6, 5, M_wood((200, 200, 196)), shutters=M_lacquer((60, 160, 110)))
			cutters.append(kc); o += parts
	cut(body, cutters); o.append(body); o += cutters
	o.append(rounded_block(p + "_ringroof", Vector((0, 0, H)), w + 4, d + 4, 2, 16, M_lacquer((60, 160, 110))))
	o.append(rounded_block(p + "_garden", Vector((0, 0, H + 2)), w - 10, d - 10, .6, 10, M_grass()))
	for i in range(5):
		o += plant(p + "_rp%d" % i, (-40 + i * 20, 8, H + 2.6))
	o.append(cyl(p + "_tower", (w / 2 - 14, 0, H + 10), 10, 20, wm, seg=32))
	o.append(cyl(p + "_tdome", (w / 2 - 14, 0, H + 22), 12, 4, M_lacquer((60, 160, 110)), seg=32, r2=4))
	o.append(box(p + "_porch", Vector((0, -d / 2 - 6, 12)), (30, 12, 1.2), M_lacquer((60, 160, 110))))
	for sx in (-1, 1):
		o.append(box(p + "_pp", Vector((sx * 13, -d / 2 - 11, 6)), (1.4, 1.4, 12), wm))
	o.append(box(p + "_door", Vector((0, -d / 2 - .2, 5)), (12, .6, 10), glass(), bev=0))
	return o


def oval_ring(name, ra, rb, t, h, mat, z=0.0, n=72):
	"""An oval band (outer radii ra, rb; thickness t) from z to z+h: stands, walls."""
	bm = bmesh.new()
	o_b, o_t, i_b, i_t = [], [], [], []
	for i in range(n):
		a = i / n * 2 * math.pi
		c, s_ = math.cos(a), math.sin(a)
		o_b.append(bm.verts.new((ra * c, rb * s_, z))); o_t.append(bm.verts.new((ra * c, rb * s_, z + h)))
		i_b.append(bm.verts.new(((ra - t) * c, (rb - t) * s_, z))); i_t.append(bm.verts.new(((ra - t) * c, (rb - t) * s_, z + h)))
	for i in range(n):
		j = (i + 1) % n
		bm.faces.new((o_b[i], o_b[j], o_t[j], o_t[i]))
		bm.faces.new((i_b[j], i_b[i], i_t[i], i_t[j]))
		bm.faces.new((o_t[i], o_t[j], i_t[j], i_t[i]))
		bm.faces.new((i_b[i], i_b[j], o_b[j], o_b[i]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	ob = mesh_obj(name, bm, mat)
	for p in ob.data.polygons:
		p.use_smooth = abs(p.normal.z) < .5
	return ob


def stadium(p):
	"""F: the tournament stadium: an oval of tiered stands in stone and timber, our coloured banners
	all round (plain cloth), four corner towers with roofs, a sand arena with trees."""
	o = []
	A, B = 120, 80
	for k in range(10):
		o.append(oval_ring(p + "_tier", A + k * 3, B + k * 3, 3.2, 4 + k * 3, M_stone((196, 180, 156)) if k % 2 else M_wood((150, 112, 74))))
	ra, rb = A + 30, B + 30
	o.append(oval_ring(p + "_shell", ra + 2, rb + 2, 3, 44, M_plaster((236, 214, 170))))
	o.append(oval_ring(p + "_shellband", ra + 2.4, rb + 2.4, 3.8, 1.6, M_lacquer(VERMILION), z=42))
	for i in range(28):
		a = i / 28 * 6.28
		x, y = (ra + 2.6) * math.cos(a), (rb + 2.6) * math.sin(a)
		o.append(box(p + "_banner", Vector((x, y, 26)), (.2, 7, 18), M_cloth(VIVID_CLOTH[i % len(VIVID_CLOTH)]), bev=0, rot=a))
	for sx in (-1, 1):
		for sy in (-1, 1):
			tx, ty = sx * ra * .72, sy * rb * .72
			o.append(cyl(p + "_tw", (tx, ty, 26), 9, 52, M_plaster((236, 214, 170)), seg=24))
			o.append(cyl(p + "_twroof", (tx, ty, 55), 12, 8, M_lacquer(VERMILION), seg=24, r2=2))
	o.append(cyl(p + "_arena", (0, 0, .2), 1, .4, M_sand(), seg=48, bev=0))
	o[-1].scale = (A - 2, B - 2, 1)
	for i in range(5):
		a = i / 5 * 6.28
		o += pine(p + "_tree%d" % i, (A * .55 * math.cos(a), B * .55 * math.sin(a), 0), h=22)
	return o


def pyramid(name, c, hx, hy, h, mat, apex=.08):
	"""A four-sided hip roof: a base hx by hy (half sizes), rising h to a small top (apex x base)."""
	bm = bmesh.new()
	b = [bm.verts.new((sx * hx, sy * hy, 0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
	t = [bm.verts.new((sx * hx * apex, sy * hy * apex, h)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
	for i in range(4):
		j = (i + 1) % 4
		bm.faces.new((b[i], b[j], t[j], t[i]))
	bm.faces.new(t); bm.faces.new(list(reversed(b)))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	ob = mesh_obj(name, bm, mat)
	ob.location = c
	K.bevel(ob, .3)
	return ob


def gate(p):
	"""A: the great gate: two towers of timber on stone, a vermilion roof, two huge doors in green
	lacquer thrown open, a guard booth, the wall running off both sides (no lettering)."""
	o = []
	for sy in (-1, 1):
		o.append(box(p + "_tower", Vector((0, sy * 26, 24)), (20, 14, 48), M_plaster((236, 220, 186))))
		o.append(box(p + "_tbase", Vector((0, sy * 26, 4)), (22, 16, 8), M_stone((150, 140, 126))))
		for k in range(3):
			o.append(box(p + "_tband", Vector((0, sy * 26, 14 + k * 12)), (20.6, 14.6, 1.2), M_wood(WOOD_D), bev=0))
		o.append(pyramid(p + "_troof", (0, sy * 26, 48), 15, 12, 10, M_lacquer(VERMILION)))
		o.append(pyramid(p + "_troof2", (0, sy * 26, 47.2), 16, 13, 1.2, M_wood((70, 40, 30)), apex=.96))
		o.append(box(p + "_wall", Vector((0, sy * 170, 18)), (8, 280, 36), M_plaster((226, 212, 180))))
		o += tiled_gable(p + "_wroof", Vector((0, sy * 170, 36)), 8, 280, 3, 2, M_tile((88, 92, 100)), rot=math.pi / 2)
	o.append(box(p + "_beam", Vector((0, 0, 42)), (10, 40, 6), M_wood((80, 56, 40))))
	o.append(pyramid(p + "_roof", (0, 0, 45), 10, 26, 7, M_lacquer(VERMILION), apex=.35))
	o.append(box(p + "_cloth", Vector((-5.4, 0, 36)), (.15, 30, 7), M_cloth(VIVID_CLOTH[0]), bev=0))
	for sy in (-1, 1):
		o += lantern(p + "_gl", (-6, sy * 12, 31), r=1.4, h=2.8)
	for k in range(10):
		o += pine(p + "_out%d" % k, (-24 - (k % 3) * 22, (1 if k % 2 else -1) * (60 + k * 14), 0), h=26 + (k * 7) % 12)
	for sy in (-1, 1):
		door = box(p + "_door", Vector((0, 0, 0)), (1.6, 18, 38), M_lacquer((46, 120, 80)))
		door.matrix_world = Matrix.Translation((8 + 7, sy * 18.5, 19)) @ Matrix.Rotation(sy * math.radians(-70), 4, 'Z') @ Matrix.Translation((0, -sy * 9, 0))
		o.append(door)
		for k in range(4):
			st = box(p + "_strap", Vector((0, 0, 0)), (1.8, 18.2, .8), M_metal((60, 56, 50)))
			st.matrix_world = Matrix.Translation((8 + 7, sy * 18.5, 6 + k * 9)) @ Matrix.Rotation(sy * math.radians(-70), 4, 'Z') @ Matrix.Translation((0, -sy * 9, 0))
			o.append(st)
	o.append(box(p + "_booth", Vector((24, -14, 5)), (8, 12, 10), M_wood(WOOD_L)))
	o.append(corrugated(p + "_boothroof", Vector((24, -14, 10.8)), 10, 14, 1.2, M_roof(VIVID_ROOF[0]), rot=math.pi / 2))
	return o


def hot_springs(p):
	o = []
	o.append(cyl(p + "_poolrim", (0, 0, .6), 22, 1.2, M_stone((150, 144, 136)), seg=40, bev=.4))
	o.append(cyl(p + "_pool", (0, 0, .9), 20.5, .8, M_water(), seg=40, bev=0))
	rr = random.Random(4)
	for k in range(26):
		a = k / 26 * 6.28
		o.append(sphere(p + "_rock", (22.5 * math.cos(a), 22.5 * math.sin(a), 1.2), 1, M_stone((130, 126, 118)), sub=1, rough=.3, scale=(rr.uniform(2, 3.4),) * 2 + (rr.uniform(1.4, 2.4),), seed=k))
	o += placed(kawara_house(p + "_bath", 40, 18, 1, (120, 70, 50), wall=(232, 220, 196)), Matrix.Translation((0, 34, 0)))
	o.append(box(p + "_fence", Vector((-30, 0, 5)), (1, 60, 10), M_wood(WOOD_L)))
	for k in range(8):
		o.append(sphere(p + "_steam", (rr.uniform(-12, 12), rr.uniform(-12, 12), 4 + k * 1.5), 1, glow((255, 255, 255), .15), sub=2, scale=(6, 6, 3), seed=k))
	return o


def shrine(p):
	o = []
	o += torii(p + "_torii", (0, -40, 0))
	for i in range(10):
		o.append(box(p + "_step", Vector((0, -30 + i * 2, .3 + i * .6)), (12, 2, .6 * (i + 1)), M_stone((170, 164, 150))))
	o += placed(kawara_house(p + "_hall", 24, 18, 1, (210, 60, 40), wall=(240, 236, 226)), Matrix.Translation((0, 0, 6)))
	o.append(box(p + "_plat", Vector((0, 0, 3)), (34, 30, 6), M_stone((160, 154, 140))))
	for sx in (-1, 1):
		o += stone_lantern(p + "_sl", (sx * 10, -20, 6))
	o += pine(p + "_pine", (20, 10, 6))
	return o


def memorial(p):
	o = []
	o.append(box(p + "_stone", Vector((0, 0, 6)), (3, 12, 12), M_stone((90, 92, 96)), bev=1.2))
	o.append(box(p + "_plinth", Vector((0, 0, .6)), (8, 18, 1.2), M_stone((150, 146, 138))))
	for i in range(3):
		o += training_post(p + "_tp%d" % i, (-30, -14 + i * 14, 0))
	for k in range(12):
		o.append(sphere(p + "_flower", (random.Random(k).uniform(-6, 6), random.Random(k + 1).uniform(-12, 12), .5), 1, M_cloth(VIVID_CLOTH[k % 5]), sub=1, scale=(.5, .5, .4)))
	return o



# ------------------------------------------------------------------- after François's test street
def tier_tower(p, r, levels, wall=None, roof=None):
	"""The tower of François's test street, in our sizes: a ring of paving stones at the foot, a cream
	drum with a red band and red pipes, a skirt of ocre tiles, a red plaster drum, a second skirt, a
	small cream drum, and the blue sheet cone with its red pipe ring and steel chimney."""
	o = []
	cream, red = KN.kn("enduit_creme", 16), KN.kn("enduit_rouge", 16)
	ocre = KN.kn("tuile_ocre", 7)
	cone_m = KN.kn("tole_bleue", 8) if (roof is None or sum(roof) % 2 == 0) else KN.kn("tole_turquoise", 8)
	lac = KN.flat(KN.LAQUE, .45, 0, "laque")
	o.append(cyl(p + "_foot", (0, 0, 1.6), r + 1.2, 3.2, KN.kn("dallage", 8), seg=40, bev=.3))
	stages = [(r, LEVEL + 3, cream), (r * .8, LEVEL, red), (r * .58, LEVEL * .75, cream)][:max(2, min(3, levels))]
	z = 3.2
	for k, (rr_, h, m) in enumerate(stages):
		body = cyl(p + "_drum%d" % k, (0, 0, z + h / 2), rr_, h, m, seg=40, bev=0)
		cutters = []
		n = max(4, int(rr_ * .7))
		for i in range(n):
			a = i / n * 2 * math.pi + k * .4
			if k == 0 and abs(((math.degrees(a) - 270) + 180) % 360 - 180) < 30:
				continue
			kc, parts = window(p + "_w", (rr_ * math.cos(a), rr_ * math.sin(a), z + h * .55), (math.cos(a), math.sin(a), 0), 2.4, 3.6, M_wood(WOOD_D), sill=True)
			cutters.append(kc); o += parts
		cut(body, cutters); o.append(body); o += cutters
		if k == 0:
			o.append(cyl(p + "_band", (0, 0, z + h * .2), rr_ + .25, 1.2, lac, seg=40, bev=0))
			for a in (.6, 2.4, 4.2):
				o.append(cyl(p + "_pipe", (math.cos(a) * (rr_ + .5), math.sin(a) * (rr_ + .5), z + h / 2), .35, h, lac, seg=8, bev=0))
		z += h
		if k < len(stages) - 1:
			# the skirt of tiles, with a little lip
			o.append(cyl(p + "_skirt%d" % k, (0, 0, z + 1.4), rr_ + 5.5, 2.8, ocre, seg=48, r2=rr_ * .8 + .4, bev=0))
			o.append(cyl(p + "_lip%d" % k, (0, 0, z - .1), rr_ + 5.6, .5, M_wood(WOOD_D), seg=48, bev=0))
			z += .4
	rt = stages[-1][0]
	o.append(cyl(p + "_cone", (0, 0, z + rt * 1.0), rt + 3.2, rt * 2.0, cone_m, seg=40, r2=.8, bev=0))
	o.append(cyl(p + "_coneLip", (0, 0, z + .1), rt + 3.3, .5, M_wood(WOOD_D), seg=40, bev=0))
	for t in (.25, .55):
		rad = (rt + 3.2) * (1 - t) + .8 * t
		ring = cyl(p + "_ring", (0, 0, z + rt * 2.0 * t + .3), rad + .2, .7, lac, seg=40, r2=rad + .05, bev=0)
		ring.rotation_euler = (math.radians(4), 0, 0)
		o.append(ring)
	o.append(cyl(p + "_chimney", (0, 0, z + rt * 2.0 + 1.4), .9, 3.0, KN.flat((170, 172, 170), .4, .6, "acier"), seg=16))
	o.append(box(p + "_door", Vector((0, -r - .2, 7.2)), (4, 1, 8), M_wood(WOOD_L)))
	return o


def tufts(p, x0, x1, y, n, seed=0, z=0.0):
	"""Grass tufts along a wall foot or a path edge: a few blades each, his grass."""
	o = []
	rr = random.Random(seed)
	g = KN.kn("herbe", 6)
	for i in range(n):
		x = rr.uniform(x0, x1); yy = y + rr.uniform(-1.2, 1.2)
		for k in range(4):
			b = cyl(p, (0, 0, 0), .35, rr.uniform(1.4, 2.6), g, seg=3, r2=.02, bev=0)
			b.matrix_basis = Matrix.Translation((x + rr.uniform(-.5, .5), yy + rr.uniform(-.5, .5), z + .6)) @ Matrix.Rotation(rr.uniform(-.4, .4), 4, 'X') @ Matrix.Rotation(rr.uniform(-.4, .4), 4, 'Y')
			o.append(b)
	return o


def clouds(cx, cy, n=10, dist=900, seed=3):
	o = []
	rr = random.Random(seed)
	white = KN.flat((250, 252, 255), .9, 0, "nuage")
	for k in range(n):
		a = rr.uniform(0, 6.28); d = dist * rr.uniform(.7, 1.1)
		x, y, z = cx + d * math.cos(a), cy + d * math.sin(a), rr.uniform(220, 360)
		for j in range(7):
			o.append(sphere("cloud", (x + rr.uniform(-60, 60), y + rr.uniform(-25, 25), z + rr.uniform(-10, 20)), 1, white, sub=2, scale=(rr.uniform(28, 48),) * 2 + (rr.uniform(18, 30),), seed=j))
	return o


def puffy_tree(p, at, h=26, r=12, seed=0):
	"""His trees: a short trunk, a crown of leaf masses."""
	o = []
	x, y, z = at
	rr = random.Random(seed)
	o.append(cyl(p + "_trunk", (x, y, z + h * .35), 1.4, h * .7, M_wood(WOOD_D), seg=10, r2=1.0))
	for k in range(9):
		a = rr.uniform(0, 6.28); d = rr.uniform(0, r * .5)
		o.append(sphere(p + "_crown", (x + d * math.cos(a), y + d * math.sin(a), z + h * .7 + rr.uniform(-2, 5)), 1, KN.kn("feuillage", 9), sub=2, rough=.15, scale=(r * rr.uniform(.45, .65),) * 2 + (r * rr.uniform(.4, .55),), seed=seed * 10 + k))
	return o


# --------------------------------------------------------------------------------------- scenes
def mute(c, k=.55, to=(236, 226, 206)):
	return tuple(int(a * (1 - k) + b * k) for a, b in zip(c, to))


def far_village(cx, cy, rx, ry, exclude=None, seed=1):
	"""Simple volumes of our village around a scene, so no render looks into a void."""
	o = []
	rr = random.Random(seed)
	for gx in range(int(cx - rx), int(cx + rx), 30):
		for gy in range(int(cy - ry), int(cy + ry), 30):
			if exclude and exclude(gx, gy):
				continue
			if rr.random() < .25:
				continue
			w2, h2 = rr.uniform(16, 26), LEVEL * rr.choice((1, 2, 2, 3))
			c = mute(VIVID_WALL[rr.randrange(len(VIVID_WALL))])
			k = rr.random()
			if k < .3:
				o.append(cyl("far_round", (gx, gy, h2 / 2), w2 / 2, h2, M_plaster(c), seg=20, bev=0))
				o.append(sphere("far_dome", (gx, gy, h2), 1, M_plaster(mute(DOME[rr.randrange(len(DOME))], .35)), sub=2, scale=(w2 / 2 + 1, w2 / 2 + 1, w2 / 3), half=True))
			elif k < .55:
				o.append(box("far_wood", Vector((gx, gy, h2 / 2)), (w2, w2 * .8, h2), M_plaster((244, 240, 230)), bev=0))
				o.append(box("far_kawara", Vector((gx, gy, h2 + 2.5)), (w2 + 3, w2 * .8 + 3, 5), M_tile((86, 90, 100)), bev=1.5))
			else:
				o.append(rounded_block("far_block", Vector((gx, gy, 0)), w2, w2, h2, 3, M_plaster(c), seg=3))
				o.append(box("far_roof", Vector((gx, gy, h2 + .3)), (w2 + 2, w2 + 2, .6), M_plaster(mute(VIVID_ROOF[rr.randrange(len(VIVID_ROOF))], .35)), bev=0))
				if rr.random() < .5:
					o.append(cyl("far_tank", (gx + 3, gy + 3, h2 + 2.6), 1.8, 4, M_metal((168, 170, 162)), seg=12, bev=0))
	return o


def hills(cx, cy, R0=800):
	o = []
	for a in range(0, 360, 9):
		ar = math.radians(a)
		o.append(sphere("hill", (cx + R0 * math.cos(ar), cy + R0 * math.sin(ar), -10), 1, M_leaf((60, 110, 60)), sub=2, scale=(100, 100, 70 + 25 * math.sin(a * 3)), seed=a))
	return o


def scene_A():
	K.PLASTER[:] = VIVID_WALL[:7]
	K.ROOF_CORR[:] = VIVID_ROOF[:4]
	K.CLOTH[:] = VIVID_CLOTH[:4]
	K.BG_WALL = [mute(c) for c in VIVID_WALL]
	K.BG_ROOF = [mute(c, .4) for c in VIVID_ROOF]
	o = K.build_avenue()
	o.append(box("A_path", Vector((130, 0, .04)), (262, 12, .3), KN.kn("dallage", 9), bev=0))
	for side in (-1, 1):
		o += tufts("A_tuft", 8, 250, side * 6.6, 60, seed=side + 5)
		o += tufts("A_tuftw", 8, 250, side * 13.6, 50, seed=side + 9)
	for k, x in enumerate((60, 140, 205)):
		o += puffy_tree("A_pt%d" % k, (x, (-1) ** k * 11.5, 0), h=20, r=9, seed=k)
	o += giant_tree("A_tree", (170, -48, 0), h=100, r=6, deck=(40,), canopy=30)
	o += walkway("A_walk", (170 - 12, -48 + 0, 40.5), (150, -18, 3 * LEVEL + 1))
	cams = {"A_avenue": ((-4, -6, 6.5), (120, 2, 13), 22), "A_aerial": ((-70, -12, 95), (150, 0, 0), 26)}
	return o, cams


def scene_B():
	o = kage_tower("B_kage", (0, 0, 0))
	o += guardian_cliff("B_cliff", (130, 0, 0))
	o += placed(library("B_lib", 16), Matrix.Translation((-90, -80, 0)))
	o += placed(library("B_arch", 13), Matrix.Translation((-96, 80, 0)))
	o += placed(dome_house("B_intel", 12, 2, (240, 226, 196), VERMILION), Matrix.Translation((-130, -10, 0)))
	o.append(ground((-100, 0), 500, 600, M_sand()))
	o += far_village(-300, 0, 180, 320, exclude=lambda x, y: x > -330 and abs(y + 30) < 150, seed=3)
	o += hills(0, 0)
	cams = {"B_kage": ((-235, -70, 38), (0, 0, 80), 22)}
	return o, cams


def scene_C():
	o = []
	o += clan_compound("C_indigo", 110, 90, CLAN["indigo"], [(0, 14, 50, 26, 2), (-30, -14, 24, 16, 1)])
	o += placed(clan_compound("C_crimson", 100, 90, CLAN["crimson"], [(10, 12, 44, 24, 1), (-28, -10, 22, 18, 2)]), Matrix.Translation((130, 0, 0)))
	o += placed(clan_compound("C_jade", 90, 80, CLAN["jade"], [(0, 10, 40, 22, 1)]), Matrix.Translation((65, -130, 0)) @ Matrix.Rotation(math.pi, 4, 'Z'))
	o.append(ground((65, -40), 500, 400, M_ground()))
	o += far_village(65, -40, 300, 260, exclude=lambda x, y: -70 < x < 200 and -190 < y < 60, seed=5)
	o += hills(65, -40)
	cams = {"C_clans": ((-40, -95, 55), (90, 0, 0), 24), "C_gate": ((30, -75, 6), (0, -45, 9), 22)}
	return o, cams


def scene_D():
	o = []
	rr = random.Random(11)
	spots = []
	for i in range(5):
		for j in range(4):
			x, y = i * 38, j * 38
			if (i, j) in ((2, 1), (2, 2)):
				continue
			spots.append((x + rr.uniform(-3, 3), y + rr.uniform(-3, 3)))
	for k, (x, y) in enumerate(spots):
		if rr.random() < .5:
			o += placed(dome_house("D_dome%d" % k, rr.uniform(9, 12), rr.choice((1, 2, 2, 3)), VIVID_WALL[k % len(VIVID_WALL)], DOME[k % len(DOME)]), Matrix.Translation((x, y, 0)) @ Matrix.Rotation(rr.uniform(-.4, .4), 4, 'Z'))
		else:
			o += placed(block_home("D_block%d" % k, rr.uniform(22, 28), rr.uniform(20, 24), rr.choice((2, 3, 3)), VIVID_WALL[(k + 3) % len(VIVID_WALL)], VIVID_ROOF[k % len(VIVID_ROOF)]), Matrix.Translation((x, y, 0)) @ Matrix.Rotation(rr.choice((0, math.pi / 2, math.pi)), 4, 'Z'))
	o += giant_tree("D_tree", (76, 57, 0), h=95, r=6, deck=(26, 50), canopy=30)
	o += walkway("D_w1", (76 - 12, 57, 26.5), (38, 38, 2 * LEVEL + 1))
	o += walkway("D_w2", (76 + 12, 57, 26.5), (114, 76, 2 * LEVEL + 1))
	for i in range(8):
		o += pole("D_pole%d" % i, (19 + (i % 4) * 38, -19 + (i // 4) * 152))
	o.append(ground((76, 57), 600, 600, M_ground()))
	o += far_village(76, 57, 280, 280, exclude=lambda x, y: -30 < x < 190 and -30 < y < 150, seed=7)
	o += hills(76, 57)
	cams = {"D_homes": ((-50, -60, 70), (80, 60, 10), 26), "D_alley": ((19, -10, 6), (19, 120, 14), 22)}
	return o, cams


def scene_E():
	o = []
	o.append(box("E_river", Vector((0, 0, -1.4)), (900, 70, 1), M_water(), bev=0))
	o.append(box("E_bed", Vector((0, 0, -4)), (900, 74, 2), M_stone((120, 110, 96)), bev=0))
	for s in (-1, 1):
		o.append(box("E_bank", Vector((0, s * 180, -.25)), (900, 290, .5), M_grass(), bev=0))
		o.append(box("E_quay", Vector((0, s * 36, -.6)), (900, 4, 2), M_stone((150, 140, 126)), bev=.3))
	for k in range(6):
		x = -140 + k * 50
		o += placed(stilt_house("E_st%d" % k, 20, 16, VIVID_WALL[k % len(VIVID_WALL)]), Matrix.Translation((x, 28 if k % 2 else -28, -2)) @ Matrix.Rotation(0 if k % 2 else math.pi, 4, 'Z'))
	o += arch_bridge("E_bridge", (20, 0, -1), 90, rot=math.pi / 2)
	o += placed(hot_springs("E_springs"), Matrix.Translation((130, 110, 0)))
	o += placed(shrine("E_shrine"), Matrix.Translation((-120, 130, 0)) @ Matrix.Rotation(math.pi, 4, 'Z'))
	o += far_village(0, 0, 400, 300, exclude=lambda x, y: abs(y) < 200 or (-200 < x < -40 and y < 320), seed=9)
	rr = random.Random(31)
	for k in range(14):
		x = -200 + k * 30 + rr.uniform(-6, 6)
		if -20 < x < 60:
			continue
		sy = 1 if k % 2 else -1
		o += pine("E_bankpine%d" % k, (x, sy * rr.uniform(44, 52), 0), h=rr.uniform(18, 26))
	for k in range(10):
		x = -180 + k * 40
		for sy in (-1, 1):
			o += stone_lantern("E_ql", (x, sy * 39, 0))
	for k in range(3):
		boat = box("E_boat", Vector((-120 + k * 90, (-1) ** k * 12, -.6)), (14, 4.4, 1.6), M_wood((130, 96, 66)), bev=.8)
		o.append(boat)
	o += hills(0, 0)
	cams = {"E_river": ((-70, -85, 34), (20, 0, 4), 24), "E_shrine": ((-112, 232, 9), (-120, 130, 14), 24)}
	return o, cams


def scene_F():
	o = []
	o += hospital("F_hosp")
	o += placed(stadium("F_stad"), Matrix.Translation((260, 90, 0)))
	o.append(ground((120, 40), 800, 600, M_ground()))
	o += far_village(120, 40, 380, 300, exclude=lambda x, y: (-140 < x < 90 and -170 < y < 50) or (100 < x < 430 and -40 < y < 220), seed=13)
	o += hills(120, 40)
	cams = {"F_hospital": ((-90, -120, 30), (0, 0, 25), 24), "F_stadium": ((60, -150, 110), (260, 90, 10), 24)}
	return o, cams


def scene_G():
	o = []
	o.append(ground((0, 0), 800, 800, M_grass()))
	o += memorial("G_mem")
	for k in range(5):
		a = k / 5 * 6.28
		o += giant_tree("G_tree%d" % k, (110 + 60 * math.cos(a), 40 + 60 * math.sin(a), 0), h=rand_h(k), r=6, deck=(34,), canopy=28)
	o += walkway("G_walk", (110 + 60 - 12, 40, 34.5), (110 + 60 * math.cos(1.256) - 8, 40 + 60 * math.sin(1.256) - 8, 34.5))
	o.append(box("G_field", Vector((-10, 60, .05)), (80, 60, .3), M_sand(), bev=0))
	for i in range(3):
		o += training_post("G_tp%d" % i, (-30 + i * 14, 70, 0))
	o += far_village(0, 0, 340, 340, exclude=lambda x, y: -120 < x < 220 and -80 < y < 160, seed=17)
	o += hills(0, 0)
	cams = {"G_greens": ((-90, -80, 16), (60, 40, 40), 22)}
	return o, cams


def rand_h(k): return 90 + (k * 37) % 40


def scene_L():
	"""The gate and the academy, side by side in one scene, two cameras."""
	o = []
	o += gate("L_gate")
	o += placed(academy("L_acad"), Matrix.Translation((260, 0, 0)))
	o.append(ground((140, 0), 900, 700, M_ground()))
	o.append(box("L_road", Vector((120, 0, -.1)), (260, 30, .3), M_sand(), bev=0))
	o += far_village(140, 0, 380, 320, exclude=lambda x, y: x < 60 or (160 < x < 370 and -220 < y < 50), seed=19)
	o += hills(140, 0)
	cams = {"L_gate": ((-95, -34, 16), (0, 0, 30), 22), "L_academy": ((260, -150, 30), (260, 0, 14), 24)}
	return o, cams


def scene_T():
	"""The material board: one tile per material we plan, in rows by district."""
	o = []
	kn = KN.kn
	mats = [("A · murs : enduit crème", kn("enduit_creme", 16)), ("A · jupes : tuile ocre", kn("tuile_ocre", 7)), ("A · cônes : tôle bleue", kn("tole_bleue", 8)),
	        ("A · auvents : tôle turquoise", kn("tole_turquoise", 8)), ("A · boutiques : bois sombre", kn("bois_sombre", 10)), ("A · rue : dallage", kn("dallage", 9)),
	        ("B · bandeaux : enduit rouge", kn("enduit_rouge", 16)), ("B · anneaux : laque vermillon", KN.flat(VERMILION, .4, 0, "laque")), ("B · falaise : roche", kn("roche_falaise", 30)),
	        ("B · archives : tuile orange", kn("tuile_orange", 7)), ("C · clans : laque indigo", KN.flat(CLAN["indigo"], .4, 0, "laque")), ("C · clans : laque carmin", KN.flat(CLAN["crimson"], .4, 0, "laque")),
	        ("D · murs : crème menthe", KN.plaster(VIVID_WALL[4])), ("D · dôme turquoise", KN.flat(DOME[0], .4, 0, "laque")), ("D · dôme corail", KN.flat(DOME[2], .4, 0, "laque")),
	        ("D · sol : terre battue", kn("terre_battue", 24)), ("E · bardeaux : planches", kn("toit_planches", 9)), ("E · pont : laque rouge", KN.flat((210, 52, 40), .4, 0, "laque")),
	        ("E · eau", M_water()), ("F · hôpital : laque verte", KN.flat((60, 160, 110), .4, 0, "laque")), ("G · herbe", kn("herbe", 12)),
	        ("G · feuillage", kn("feuillage", 9)), ("tous · tuyaux : laque", KN.flat(KN.LAQUE, .45, 0, "laque")), ("tous · réservoirs : acier", KN.flat((170, 172, 170), .4, .6, "acier"))]
	for i, (n, m) in enumerate(mats):
		x, y = (i % 6) * 12, -(i // 6) * 12
		b = box("T_" + n, Vector((x, y, .5)), (11, 11, 1), m, bev=0)
	cams = {"T_board": ((30, -18, 100), (30, -18.001, 0), 0)}
	return [], cams, [n for n, _ in mats]


SCENES = {"A": scene_A, "B": scene_B, "C": scene_C, "D": scene_D, "E": scene_E, "F": scene_F, "G": scene_G, "L": scene_L, "T": scene_T}


def setup(W, H, samples):
	scn = bpy.context.scene
	scn.render.engine = 'CYCLES'; scn.cycles.device = 'CPU'; scn.cycles.samples = samples; scn.cycles.use_denoising = True
	scn.render.resolution_x, scn.render.resolution_y = W, H
	scn.view_settings.view_transform = 'Khronos PBR Neutral'; scn.view_settings.look = 'None'; scn.view_settings.exposure = -.35
	wd = bpy.data.worlds.new("w"); scn.world = wd; wd.use_nodes = True
	nt = wd.node_tree
	sky = nt.nodes.new("ShaderNodeTexSky")
	try:
		sky.sun_elevation = math.radians(30); sky.sun_rotation = math.radians(225); sky.sun_disc = False
	except AttributeError:
		pass
	nt.links.new(sky.outputs["Color"], nt.nodes["Background"].inputs["Color"])
	nt.nodes["Background"].inputs["Strength"].default_value = .2
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN')); scn.collection.objects.link(sun)
	sun.data.energy = 4.2; sun.data.color = (1.0, .9, .74); sun.data.angle = math.radians(2)
	sun.rotation_euler = (math.radians(55), 0, math.radians(225 + 90))
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
	cam.data.clip_end = 4000
	return scn, cam


def main(out, scene, W=1280, H=800, samples=24, only=None):
	for ob in list(bpy.data.objects):
		bpy.data.objects.remove(ob, do_unlink=True)
	scn = bpy.context.scene
	K.COLL = bpy.data.collections.new("world"); scn.collection.children.link(K.COLL)
	me = sys.modules[__name__]
	KN.use_kit(K, me)
	K.round_tower = tier_tower; me.round_tower = tier_tower
	res = SCENES[scene]()
	if res[1] and scene != "T":
		tgt = list(res[1].values())[0][1]
		clouds(tgt[0], tgt[1])
	objs, cams = res[0], res[1]
	print("objects", len(K.COLL.objects))
	scn, cam = setup(W, H, samples)
	for name, (loc, tgt, lens) in cams.items():
		if only and name != only:
			continue
		cam.location = loc
		if lens == 0:
			cam.data.type = 'ORTHO'; cam.data.ortho_scale = 76
		else:
			cam.data.type = 'PERSP'; cam.data.lens = lens
		cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler() if lens else (0, 0, 0)
		scn.view_settings.exposure = EXPO
		scn.render.filepath = os.path.join(out, name + ".png")
		bpy.ops.render.render(write_still=True)
	if scene == "T":
		import json
		json.dump(res[2], open(os.path.join(out, "T_board.json"), "w"), ensure_ascii=False)


if __name__ == "__main__":
	a = sys.argv[1:]
	extra = [int(x) for x in a[2:5]]
	only = a[5] if len(a) > 5 else None
	main(a[0], a[1], *extra, only=only)
