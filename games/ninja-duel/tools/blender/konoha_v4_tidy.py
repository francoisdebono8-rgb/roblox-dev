# (25/12, François on ND-A62: « il faudrait que vraiment toutes les rues aient une synchro ensemble, qu'il n'y
# ait pas d'éléments bizarres, comme des arbres à des endroits bizarres, des arbres trop petits par rapport à
# la taille, que tout soit à la même échelle, que les chemins et le village soient cohérents ».)
# His village's shared pieces (trees, poles, lanterns, two house types: manifest.json placements) checked
# against what stands around them, in his frame (x east, y north, studs):
#   - his streets and roads (rues.json, the triangles of his sol model), his river and ponds (konoha_plan.json),
#   - his houses' boxes (manifest houses), the wall's ring, the places of konoha_v4.py (FOOT below);
# a tree goes when its trunk stands in a street, in water, in a house, in a place, outside the wall, or on top
# of another tree; the trees that stay are made a Konoha size (×1.6: 30 to 54 studs, a house is 34 with its
# roof), less where a house stands in their crown; a pole or a lantern goes when it stands in a house, in
# water or in a place. Houses whose box enters a place give way (clear).
# Writes tidy.json (read by konoha_v2_luau.py) and plan_tidy.png (the plan, what goes in red).
#   python3 konoha_v4_tidy.py <docs/reports/village/konoha-v2-2026-12-23>
import json, math, os, sys
from shapely.geometry import Polygon, Point, LineString, box as sbox
from shapely.ops import unary_union
from shapely import affinity
from PIL import Image, ImageDraw

DOC = sys.argv[1]
man = json.load(open(os.path.join(DOC, "manifest.json")))
plan = json.load(open(os.path.join(DOC, "konoha_plan.json")))
rues = json.load(open(os.path.join(DOC, "rues.json")))
S = plan["studs_par_metre"]

roads = unary_union([Polygon(t) for tris in rues.values() for t in tris if Polygon(t).area > 1e-3]).buffer(0)
river = LineString([(p[0] * S, p[1] * S) for p in plan["riviere"]["points"]]).buffer(plan["riviere"]["largeur"] * S / 2 + 3)
ponds = unary_union([Point(e[0] * S, e[1] * S).buffer(e[2] * S + 3) for e in plan["eaux"]])
water = unary_union([river, ponds])

def rect(cx, cy, x0, x1, y0, y1):
	return sbox(cx + x0, cy + y0, cx + x1, cy + y1)
FOOT = {
	"hokage": Point(0, 725.7).buffer(126),
	"hopital": rect(-105.4, 496.4, -122, 80, -96, 70),
	"academie": unary_union([rect(-231.1, 679.3, -100, 100, -62, 36), rect(-231.1, 679.3, -100, -10, -128, -30)]),
	"terrain3": Point(-39.1 * S, -99.1 * S).buffer(72),
	"ichiraku": rect(-26.9 * S, 82.6 * S, -50, 50, -22, 14),
	"uchiha": rect(-155.4 * S, 36.8 * S - 40, -84, 84, -64, 64),
	"naka": Point(-203.2 * S, 55.1 * S).buffer(42),
	"marche": Point(0, 0).buffer(62),
	"arene": Point(-110.1 * S - 30, 153.0 * S + 20).buffer(96),   # the duel arena at 55 %, between his streets and the academy yard
}
places = unary_union(list(FOOT.values()))

def house_poly(h):
	w, d = h["size"][0], h["size"][1]
	q = h["q"]   # w, x, y, z: a turn about z
	yaw = 2 * math.atan2(q[3], q[0])
	p = sbox(-w / 2, -d / 2, w / 2, d / 2)
	p = affinity.rotate(p, yaw, use_radians=True, origin=(0, 0))
	return affinity.translate(p, h["c"][0], h["c"][1])

clear = sorted(h["name"] for h in man["houses"] if house_poly(h).intersects(places))
houses = [(h["name"], house_poly(h)) for h in man["houses"] if h["name"] not in clear]
house_u = unary_union([p for _, p in houses])

R_WALL_IN = 857 - 12 - 6
CROWN = 10.0       # his crowns are ~20 wide at scale 1
GROW = 1.6

keep, scale, why = {}, {}, {}
trees = []
for i, p in enumerate(man["placements"]):
	x, y = p["p"][0], p["p"][1]
	pt = Point(x, y)
	t = p["t"]
	s = p["s"][0]
	reason = None
	if math.hypot(x, y) > R_WALL_IN:
		reason = "dehors"
	elif water.contains(pt):
		reason = "eau"
	elif places.contains(pt) or (t.startswith("maison") and places.intersects(pt.buffer(21))):
		reason = "lieu"
	elif house_u.contains(pt.buffer(2 if t.startswith("arbre") else .5)) or house_u.contains(pt):
		reason = "maison"
	elif t.startswith("arbre") and roads.contains(pt.buffer(2)):
		reason = "rue"
	elif t.startswith("maison") and (roads.intersects(pt.buffer(14)) or water.intersects(pt.buffer(18))):
		reason = "rue"
	if reason:
		keep[i] = False; why[i] = reason
		continue
	keep[i] = True
	if t.startswith("arbre"):
		trees.append(i)

# the trees that stay: Konoha size where the crown has room, never one on another
placed = []
for i in sorted(trees, key=lambda i: -man["placements"][i]["s"][0]):
	p = man["placements"][i]
	x, y, s = p["p"][0], p["p"][1], p["s"][0]
	best = None
	# (25/12, after the centre's review: crowns of 16 studs beside houses of 34 read as shrubs) a tree is
	# Konoha size or it goes: its crown at least 30 across
	for g in (GROW, 1.45, 1.3):
		if 2 * CROWN * s * g < 30:
			continue
		r = CROWN * s * g
		crown = Point(x, y).buffer(r * .7)
		if crown.intersects(house_u) or crown.intersects(places) or math.hypot(x, y) + r > 845:
			continue
		if any(math.hypot(x - a, y - b) < .55 * (r + rb) for a, b, rb in placed):   # groves may touch
			continue
		best = g
		break
	if best is None:
		keep[i] = False; why[i] = "serre"
		continue
	scale[i] = best
	placed.append((x, y, CROWN * s * best))

out = {"drop": sorted(i for i, k in keep.items() if not k), "scale": {str(i): g for i, g in scale.items() if g != 1.0},
       "why": {str(i): w for i, w in why.items()}, "clear": clear}
json.dump(out, open(os.path.join(DOC, "tidy.json"), "w"), indent=0)
from collections import Counter
print("placements", len(man["placements"]), "dropped", len(out["drop"]), Counter(why.values()), "trees kept", len(placed),
      "grown", Counter(scale.values()), "houses cleared", len(clear))

# the plan
W = 1800; k = W / 1800.0
img = Image.new("RGB", (W, W), (236, 228, 205)); dr = ImageDraw.Draw(img)
def P(x, y): return (W / 2 + x * k, W / 2 - y * k)
def poly(g, fill, outline=None):
	gs = getattr(g, "geoms", [g])
	for q in gs:
		if q.is_empty: continue
		dr.polygon([P(*c) for c in q.exterior.coords], fill=fill, outline=outline)
		for hole in q.interiors:
			dr.polygon([P(*c) for c in hole.coords], fill=(214, 196, 150) if fill else None, outline=outline)
dr.ellipse([P(-857, 857), P(857, -857)], outline=(120, 90, 60), width=6)
poly(roads, (180, 170, 150))
poly(water, (110, 170, 210))
for n, h in houses: poly(h, (240, 236, 226), (90, 80, 70))
for n, h in [(h["name"], house_poly(h)) for h in man["houses"] if h["name"] in clear]: poly(h, (250, 200, 200), (200, 60, 60))
for n, f in FOOT.items(): poly(f, None, (200, 40, 30))
for i, p in enumerate(man["placements"]):
	x, y, s = p["p"][0], p["p"][1], p["s"][0]
	if p["t"].startswith("arbre"):
		r = CROWN * s * scale.get(i, 1.0) * k
		c = P(x, y)
		col = (60, 140, 60) if keep[i] else (220, 40, 40)
		dr.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=col, width=2)
	elif not keep[i]:
		c = P(x, y); dr.rectangle([c[0] - 3, c[1] - 3, c[0] + 3, c[1] + 3], fill=(220, 40, 40))
img.save(os.path.join(DOC, "plan_tidy.png"))   # (not committed: vu-en-jeu-A64/plan-rangement.jpg)


# (25/12, 16 h 15: « on veut pas trop de vide ») the empty ground: every 12-stud point inside the wall that
# is 18 studs or more from a street, a house, water, a place, a tree's crown, the wall; grouped into spots
# and given a filling that fits the quarter: a garden (hedges, a little tree, stones), a bamboo grove, a
# training corner (posts, a target), a well and its bench, a stack of crates and barrels by a fence.
import random
rng = random.Random(25)
# his places' buildings as they stand (lieux_emprise.json: the faces of his lieux model above 1.5 studs, his
# frame), and his placed house types (maison_*)
lieux = [Polygon(r_[0], r_[1:]) for r_ in json.load(open(os.path.join(DOC, "lieux_emprise.json")))]
mais = [Point(p_["p"][0], p_["p"][1]).buffer(22) for i_, p_ in enumerate(man["placements"]) if p_["t"].startswith("maison") and keep.get(i_)]
blocked = unary_union([roads, water, places, house_u] + lieux + mais + [Point(x, y).buffer(r * .8) for x, y, r in placed]).buffer(10)
QUART = []
for q in plan["quartiers"]:
	if "polygone" in q:
		QUART.append((q["id"], Polygon([(a * S, b * S) for a, b in q["polygone"]])))
def quarter(pt):
	for n, g in QUART:
		if g.contains(pt):
			return n
	return "village"
cells = []
for gx in range(-840, 841, 12):
	for gy in range(-840, 841, 12):
		if math.hypot(gx, gy) > 857 - 12 - 34:
			continue
		p = Point(gx, gy)
		if not blocked.contains(p):
			cells.append((gx, gy))
spots = []
KINDS = {"clan_hyuga": ("jardin", "jardin", "entrainement"), "clan_inuzuka": ("enclos", "bosquet", "caisses"),
         "clan_nara": ("bosquet", "bosquet", "jardin"), "clan_akimichi": ("caisses", "jardin", "puits"),
         "clan_yamanaka": ("jardin", "jardin", "puits"), "clan_aburame": ("bosquet", "bosquet", "jardin"),
         "clan_uchiha": ("entrainement", "jardin", "puits"), "village": ("jardin", "bosquet", "puits", "caisses", "entrainement")}
cs = set(cells)
# a cell with free neighbours all round is a real gap (not a sliver between two houses); one filling per 30 studs
for x, y in sorted(cells, key=lambda c: (rng.random())):
	if sum((x + dx, y + dy) in cs for dx in (-12, 0, 12) for dy in (-12, 0, 12)) < 6:
		continue
	if any(math.hypot(x - s_["x"], y - s_["y"]) < 32 for s_ in spots):
		continue
	q = quarter(Point(x, y))
	# (in game: three wells side by side) never the same filling twice within 70 studs
	near = {s_["kind"] for s_ in spots if math.hypot(x - s_["x"], y - s_["y"]) < 70}
	opts = [k_ for k_ in KINDS.get(q, KINDS["village"]) if k_ not in near] or [k_ for k_ in KINDS["village"] if k_ not in near]
	if not opts:
		continue
	spots.append({"x": x, "y": y, "kind": rng.choice(opts), "rot": round(rng.uniform(0, 6.283), 2), "q": q})
json.dump(spots, open(os.path.join(DOC, "remplissage.json"), "w"), indent=0)
from collections import Counter as C2
print("empty cells", len(cells), "fillings", len(spots), C2(s["kind"] for s in spots))

im2 = Image.open(os.path.join(DOC, "plan_tidy.png")); d2 = ImageDraw.Draw(im2)
COL = {"jardin": (40, 160, 60), "bosquet": (20, 100, 40), "puits": (60, 90, 200), "caisses": (150, 90, 40), "entrainement": (200, 60, 160), "enclos": (200, 160, 40)}
for s_ in spots:
	c = P(s_["x"], s_["y"]); d2.ellipse([c[0] - 7, c[1] - 7, c[0] + 7, c[1] + 7], fill=COL[s_["kind"]])
for x, y in cells:
	c = P(x, y); d2.point(c, fill=(0, 0, 0))
im2.save("/tmp/plan_fill.png")
