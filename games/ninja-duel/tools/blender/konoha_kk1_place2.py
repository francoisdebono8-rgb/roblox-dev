# (22/12, second pass) Where every piece of the KK1 kit 2 (konoha_kk1_kit2.py) stands, from the plan of
# François's map (plan.json, konoha_kk1_city.py), and what colours it wears. One rule for all, the one
# Server/District follows: a sub-part's world CFrame is
#   CFrame.new(anchor) * CFrame.Angles(0, phi, 0) * CFrame.new(-cx * sx, cz, cy)
# (cx, cy, cz) its box centre in the kit (Blender: x = the plan's S, y = E), sx the house's stretch along
# its street, the anchor the plan's point (world x = -S, z = CENTRE_Z + E).
#   python3 konoha_kk1_place2.py <plan.json> <pieces2.json> [ids2.json] --luau <out.luau> [--json <out>]
import json, math, sys, random

CENTRE_Z = -2898.0
GATE_DEG, GATE_HALF = 90.0, 6.0
CLIFF_DEG, CLIFF_HALF = 270.0, 21.0
SAG = 1.6     # konoha_kk1_kit2.SAG

WALLS = [(236, 224, 198), (240, 236, 226), (238, 206, 176), (226, 196, 140), (232, 190, 178), (190, 210, 220),
         (200, 212, 182), (214, 190, 150), (244, 226, 190)]
ROOFS = [(190, 92, 56), (214, 120, 62), (150, 70, 48), (64, 140, 136), (84, 110, 132), (196, 150, 70), (176, 80, 60)]
CLOTH = [(190, 54, 46), (54, 70, 120), (50, 130, 128), (210, 160, 60), (220, 110, 50), (236, 232, 220)]
LEAVES = [(92, 140, 70), (78, 128, 62), (110, 150, 74), (70, 116, 66), (122, 158, 82)]

LANDMARKS = {
	"cliff": ["KCliff_Rock", "KCliff_Ridge"],
	"kage": ["KKage_Drum", "KKage_Eaves", "KKage_Porch"],
	"stadium": ["KStadium_Stands", "KStadium_Wall", "KStadium_Floor"],
	"hospital": ["KKHosp_Body", "KKHosp_Front", "KKHosp_Porch", "KKHosp_Roof", "KKHosp_Fence"],
	"academy": ["KKAcad_Drum", "KKAcad_Eaves", "KKAcad_Porch", "KKAcad_Wings"],
	"stand": ["KRamen", "KRamen_Soft"],
	"police": ["KPolice"],
}
SHOPS = {"28": "KShop0", "29": "KShop1"}


def phi_of(ds, de):
	return math.atan2(ds, -de)


def toward_centre(s, e):
	n = math.hypot(s, e) or 1.0
	return phi_of(-s / n, -e / n)


def placements(plan, pieces):
	"""[{piece, s, e, phi, sx, colors}] for the whole village."""
	rng = random.Random(22)
	out = []

	def put(piece, s, e, phi, sx=1.0, colors=None, sy=1.0):
		if piece in pieces:
			out.append({"piece": piece, "s": s, "e": e, "phi": phi, "sx": sx, "sy": sy, "colors": colors or {}})

	for k, v in plan["places"].items():
		kind, s, e = v["kind"], v["s"], v["e"]
		if kind == "gate":
			continue
		if kind in ("cliff", "kage"):
			phi = phi_of(0.0, 1.0)
		elif kind == "stadium":
			phi = 0.0
		else:
			phi = toward_centre(s, e)
		for p in ([SHOPS[k]] if kind == "shop" else LANDMARKS[kind]):
			put(p, s, e, phi)
	H = plan["houses"]
	# each house stretched to its lot along its street (sx) and made shallower if its block is thin (sy):
	# konoha_kk1_city.lots cuts every block edge into lots that close the row up
	for h in H:
		fe, fs = h["face"]
		sx, sy = h.get("sx", 1.0), h.get("sy", 1.0)
		colors = {"wall": rng.choice(WALLS), "roof": rng.choice(ROOFS), "cloth": rng.choice(CLOTH)}
		colors["col"] = colors["wall"]      # a hole broken in the wall shows the wall's colour
		put("KH%d_%d" % (h["type"], h["levels"]), h["s"], h["e"], phi_of(fs, fe), sx, colors, sy)
	for t in plan["trees"]:
		r = random.Random("%.1f,%.1f" % (t["s"], t["e"]))
		put("KTree%d" % t["type"], t["s"], t["e"], r.uniform(0, 2 * math.pi), 1.0, {"leaf": r.choice(LEAVES)})
	# the street's things, in front of the houses
	for h in H:
		fe, fs = h["face"]; ue, us = -fs, fe
		front = h["d"] * h.get("sy", 1.0) / 2 + 3.5
		r = random.Random("p%.1f,%.1f" % (h["s"], h["e"]))
		x = r.random()
		side = r.choice((-1, 1)) * (h["w"] * h.get("sx", 1) / 2 - 3)
		ps, pe = h["s"] + fs * front + us * side, h["e"] + fe * front + ue * side
		face = phi_of(fs, fe)
		if x < .22:
			put("KPost", ps, pe, face)
		elif x < .38:
			put("KPlanter", ps, pe, face + math.pi / 2)
		elif x < .5:
			put("KCrates", ps, pe, face + r.uniform(-.4, .4))
		elif x < .6:
			put("KBanner", ps, pe, face, 1.0, {"cloth": r.choice(CLOTH)})
		elif x < .66:
			put("KBench", ps, pe, face)
	# strings of lanterns and flags across the streets: two houses facing each other
	used = set()
	for i, h in enumerate(H):
		fe, fs = h["face"]
		best, bj = None, None
		for j, g in enumerate(H):
			if j == i or (min(i, j), max(i, j)) in used:
				continue
			if g["face"][0] * fe + g["face"][1] * fs > -.5:
				continue
			de, ds = g["e"] - h["e"], g["s"] - h["s"]
			along = de * fe + ds * fs
			perp = abs(de * -fs + ds * fe)
			gap = along - h["d"] * h.get("sy", 1) / 2 - g["d"] * g.get("sy", 1) / 2
			if 8 < gap < 80 and perp < 22 and (best is None or gap < best):
				best, bj = gap, j
		if bj is None:
			continue
		g = H[bj]
		used.add((min(i, bj), max(i, bj)))
		r = random.Random("s%d" % i)
		dh, dg = h["d"] * h.get("sy", 1) / 2, g["d"] * g.get("sy", 1) / 2
		a = (h["s"] + fs * dh, h["e"] + fe * dh)
		bb = (g["s"] + g["face"][1] * dg, g["e"] + g["face"][0] * dg)
		ms, me = (a[0] + bb[0]) / 2, (a[1] + bb[1]) / 2
		L = math.hypot(bb[0] - a[0], bb[1] - a[1])
		# the string's length runs along the kit's X: turned to cross the street
		height = min(h["levels"], g["levels"]) * 11 - 3
		kind = "lanterns" if r.random() < .55 else "flags"
		phi = _x_to(bb[0] - a[0], bb[1] - a[1])
		out.append({"piece": "KCable", "s": ms, "e": me, "phi": phi, "sx": L / 10.0, "sy": 1.0, "colors": {}, "y": height})
		step = 4.6 if kind == "lanterns" else 2.8
		n = max(2, int(L / step))
		for q in range(1, n):
			t = q / n
			ys = height - SAG * 4 * t * (1 - t)
			cs = a[0] + (bb[0] - a[0]) * t; ce = a[1] + (bb[1] - a[1]) * t
			if kind == "lanterns":
				col = {"lamp": r.choice([(255, 150, 96), (255, 214, 140), (240, 96, 70)])}
				out.append({"piece": "KLantern", "s": cs, "e": ce, "phi": phi, "sx": 1.0, "sy": 1.0, "colors": col, "y": ys})
			else:
				out.append({"piece": "KFlags", "s": cs, "e": ce, "phi": phi, "sx": 1.0, "sy": 1.0, "colors": {}, "y": ys})
	for k in range(72):
		a0, a1 = 5.0 * k, 5.0 * (k + 1)
		if any(a1 > c - hh and a0 < c + hh for c, hh in ((GATE_DEG, GATE_HALF), (CLIFF_DEG, CLIFF_HALF))):
			continue
		put("KWall", 0.0, 0.0, math.radians(a0))
	return out


def _x_to(ds, de):
	"""The turn that brings the kit's +X to the plan's direction (ds, de)."""
	return math.atan2(de, ds)


# (22/12, 16 h 48, François: « est-ce que ça passe pour les combats, est-ce que les murs se cassent, est-ce
# qu'on peut sauter sur les toits ») What the street's air never stops (a cable across the street was an
# invisible wall at roof height), and what breaks in a duel, with its toughness (Server/Hub.BREAKABLE's scale).
NOCOLLIDE = {"KCable", "KLantern", "KFlags"}
HOUSE_SOLID = {"col", "roofcol", "stair", "metal"}
BREAK = {"KCrates": 40, "KBench": 60, "KPlanter": 50, "KPost": 45, "KBanner": 30, "KStall": 70}


def rgb3(c):
	return "Color3.fromRGB(%d,%d,%d)" % tuple(c)


def luau(plan, P2, ids):
	pieces = P2["pieces"]; roles = P2["roles"]
	P = placements(plan, pieces)
	L = ["-- GENERATED by tools/blender/konoha_kk1_place2.py from docs/reports/village/kk1-2026-12-22/plan.json",
	     "-- (François's map KK1; the kit tools/blender/konoha_kk1_kit2.py). Do not edit by hand.",
	     "-- Groups[piece] = its sub-parts {mesh name, offset (-cx, cz, cy), role}; placed = {piece, at, sx, colours}.",
	     "local K={}", "K.Subs={"]
	for name in sorted({p["piece"] for p in P}):
		for s in pieces[name]["subs"]:
			mat, rgb, coll, wall, _ = roles[s["role"]]
			i = ids.get(s["name"], "0")
			extra = ""
			if name in NOCOLLIDE:
				coll, wall = False, False
			house = pieces[name]["group"] == "Houses"
			if house and s["role"] not in HOUSE_SOLID:
				coll, wall = False, False      # seen, not stopping: the invisible col and roofcol do that
			if s["role"] in ("col", "roofcol"):
				extra += ",invisible=true"
			if wall:
				extra += ",wall=true"
			# a house's walls break through under a heavy blow (Server/WorldReaction.breach)
			if house and s["role"] == "col":
				extra += ',worldMaterial="house",roof=true'
			# the street's things break and come back at the duel's end (WorldReaction)
			if name == "KWall":
				extra += ",noClimb=true"     # the way out is the gate
			if name in BREAK and coll:
				extra += ",breakable=%d" % BREAK[name]
			L.append('\t["%s"]={mesh="rbxassetid://%s",material="%s",color=%s,solid="%s"%s},' % (
				s["name"], i, mat, rgb3(s["rgb"] if not s["recolor"] else rgb), "mesh" if coll else "none", extra))
	L += ["}", "K.Groups={"]
	for name in sorted({p["piece"] for p in P}):
		parts = []
		for s in pieces[name]["subs"]:
			cx, cy, cz = s["centre"]
			parts.append('{"%s",%.3f,%.3f,%.3f,%s}' % (s["name"], -cx, cz, cy, '"%s"' % s["role"] if s["recolor"] else "nil"))
		L.append("\t%s={%s}," % (name, ",".join(parts)))
	L += ["}", "K.placed={"]
	for p in P:
		col = ",".join('%s=%s' % (k, rgb3(v)) for k, v in p["colors"].items())
		L.append('\t{"%s",CFrame.new(%.1f,%.1f,%.1f)*CFrame.Angles(0,%.4f,0),%.3f,%.3f%s},' % (
			p["piece"], -p["s"], p.get("y", 0.0), CENTRE_Z + p["e"], p["phi"], p["sx"], p["sy"], ",{" + col + "}" if col else ""))
	L += ["}", "return K", ""]
	return "\n".join(L), P


if __name__ == "__main__":
	a = sys.argv[1:]
	plan = json.load(open(a[0])); P2 = json.load(open(a[1]))
	ids = json.load(open(a[2])) if len(a) > 2 and not a[2].startswith("--") else {}
	txt, P = luau(plan, P2, ids)
	if "--luau" in a:
		open(a[a.index("--luau") + 1], "w").write(txt)
	if "--json" in a:
		json.dump(P, open(a[a.index("--json") + 1], "w"))
	from collections import Counter
	c = Counter(p["piece"][:6] for p in P)
	print(len(P), "placements", sum(len(P2["pieces"][p["piece"]]["subs"]) for p in P), "parts", dict(c))
