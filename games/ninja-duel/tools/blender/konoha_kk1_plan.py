#!/usr/bin/env python3
"""(22/12, 14 h, DEC-068/069; François: « les bâtiments sont mieux, juste pas à la bonne taille, pas bien
intégrés au village et pas dans un placement cohérent » ; à la question : « Nouveau village 1800 studs »,
« trop petits ») The village of François's map (KK1, canvas DESIGN page 5) at the DESIGN's scale: a wall
of 1800 studs across, the gate in the east, the cliff in the west, one straight avenue between them. The
ANIMATEUR's plan (the DEV does no more plans, DEC-069): the places where KK1 puts them, the streets read
off the map, the lots along the streets, and the heights that make the great buildings tower over the
houses and the player.

Plan studs: E east, S south from the village's centre (KK1's numbers). In the game (HubMap.Origin is
(0, 0, -2400)): the gate stays where the player comes out of the forest, so
    world x = -S,  world z = -2898 + E      (E +900 = the gate at world z -1998)
Writes plan.json (for the Blender kit and the game) and the board.

    python3 tools/blender/konoha_kk1_plan.py <out dir>
"""
import json
import math
import os
import sys

R = 900                       # the wall's radius
GATE_E = 900
CENTRE_Z = -2898              # world z of the plan's (0, 0)
PLAYER = 5.5


def world(e, s, y=0.0):
	return (-s, y, CENTRE_Z + e)


# the map's pixels (carte_konoha_numerotee.jpg, the grid of KK1: x 32..1320 for 1800 studs, the gate at
# x 1320, y 860) to plan studs
PX = (1320 - 32) / 1800.0


def px(x, y):
	return ((x - 676) / PX, (y - 860) / PX)


# ------------------------------------------------------------------ streets (rectangles e0 s0 e1 s1, and the plaza)
STREETS = {
	"Avenue": (-650, -28, 900, 28),                 # the gate to the Kage's square, 56 wide
	"NorthLane": (-316, -246, 844, -216),            # the street parallel to the avenue, north
	"SouthLane": (-78, 76, 844, 106),                # the one south, behind the shops' row
	"NorthAlley": (-620, -128, 844, -112),          # the alley that splits the north block in two rows of backs
}
for i, x in enumerate((620, 700, 760, 820, 880, 940, 1000, 1110, 1200)):  # the cross streets of the east grid
	e, _ = px(x, 0)
	STREETS["Cross%d" % (i + 1)] = (e - 11, -246, e + 11, 106)
PLAZA = {"e": -735, "s": 0, "r": 110}               # the Kage's half-round square, before the cliff

# ------------------------------------------------------------------ the great places (KK1 numbers), sizes in studs
# w: along E, d: along S, h: height; face: the side its front looks to (+s south, -s north, +e east, -e west)
PLACES = {
	1: {"name": "La grande porte", "e": 900, "s": 0, "w": 22, "d": 102, "h": 108, "face": "+e", "wave": 1, "kind": "gate"},
	20: {"name": "Le comptoir de ramen", "e": 159, "s": 48, "w": 34, "d": 22, "h": 18, "face": "-s", "wave": 1, "kind": "stand"},
	16: {"name": "L'hôpital", "e": 14, "s": 152, "w": 190, "d": 60, "h": 76, "face": "-s", "wave": 1, "kind": "hospital"},
	4: {"name": "Le stade (tournoi)", "e": -17, "s": 300, "w": 200, "d": 200, "h": 46, "face": "-s", "wave": 1, "kind": "stadium"},
	18: {"name": "L'académie", "e": -595, "s": -110, "w": 200, "d": 120, "h": 64, "face": "+s", "wave": 1, "kind": "academy"},
	3: {"name": "Le bâtiment du Kage", "e": -760, "s": 0, "w": 150, "d": 150, "h": 96, "face": "+e", "wave": 1, "kind": "kage"},
	2: {"name": "La falaise des visages", "e": -890, "s": 0, "w": 60, "d": 700, "h": 150, "face": "+e", "wave": 1, "kind": "cliff"},
	29: {"name": "Confiserie", "e": 335, "s": 48, "w": 30, "d": 24, "h": 22, "face": "-s", "wave": 1, "kind": "shop"},
	28: {"name": "Salon de dango", "e": 416, "s": -50, "w": 30, "d": 24, "h": 22, "face": "+s", "wave": 1, "kind": "shop"},
	35: {"name": "Fleuriste", "e": 30, "s": 48, "w": 30, "d": 22, "h": 20, "face": "-s", "wave": 1, "kind": "shop"},
	37: {"name": "Le poste de police", "e": -190, "s": 70, "w": 60, "d": 44, "h": 34, "face": "-s", "wave": 1, "kind": "police"},
}

# the houses: 2 to 5 levels of 11, on lots of 26 to 40 along the streets, back to back up to the next street
LEVEL = 11
HOUSE_W = (26, 32, 36, 40)
# the house kit (tools/blender/konoha_kk1_kit.py): six types, each one width, one depth
HOUSE_TYPES = [{"w": 32, "d": 34}, {"w": 36, "d": 34}, {"w": 30, "d": 34}, {"w": 28, "d": 34}, {"w": 40, "d": 34}, {"w": 34, "d": 34}]


def free(e, s, hw, hd, places, pad=8):
	for p in places.values():
		if abs(e - p["e"]) < hw + p["w"] / 2 + pad and abs(s - p["s"]) < hd + p["d"] / 2 + pad:
			return False
	for k, (e0, s0, e1, s1) in STREETS.items():
		if e0 - hw < e < e1 + hw and s0 - hd < s < s1 + hd:
			return False
	if math.hypot(e - PLAZA["e"], s - PLAZA["s"]) < PLAZA["r"] + max(hw, hd):
		return False
	if math.hypot(e, s) > R - 40 - max(hw, hd):
		return False
	return True


def lots():
	"""Houses along both sides of the avenue and of the two lanes, from the Kage's square to the gate
	(wave 1: the avenue and its two edges). Deterministic: the same plan every time."""
	out = []
	rows = [(-28, -1), (-112, 1), (-128, -1), (-216, 1), (-246, -1), (28, 1), (106, 1)]   # (street edge s, side: -1 north of it, +1 south)
	k = 0
	for edge, side in rows:
		e = -620
		while e < 860:
			typ = (k * 5 + int(abs(edge)) // 7) % 6
			w, d = HOUSE_TYPES[typ]["w"], HOUSE_TYPES[typ]["d"]
			levels = 2 + (k * 3 + int(e) // 37) % 4
			cs = edge + side * (d / 2 + 4)
			ce = e + w / 2
			if free(ce, cs, w / 2, d / 2, PLACES):
				out.append({"e": round(ce, 1), "s": round(cs, 1), "w": w, "d": d, "h": levels * LEVEL + 6, "levels": levels,
				            "face": "+s" if side < 0 else "-s",
				            "type": typ})
				k += 1
				e += w + 3
			else:
				e += 4
	return out


def plan():
	return {"R": R, "centre_z": CENTRE_Z, "streets": STREETS, "plaza": PLAZA, "places": {str(k): v for k, v in PLACES.items()},
	        "houses": lots(), "level": LEVEL, "player": PLAYER}


# ------------------------------------------------------------------ the board
def board(p, out):
	from PIL import Image, ImageDraw, ImageFont

	def font(sz, bold=False):
		f = "/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else "")
		return ImageFont.truetype(f, sz) if os.path.exists(f) else ImageFont.load_default()

	W, H = 2400, 1500
	im = Image.new("RGB", (W, H), (244, 239, 230))
	d = ImageDraw.Draw(im)
	# top-down: east to the right, as the map; 1 px = 0.95 stud
	S = 0.62
	ox, oy = 640, 700

	def P(e, s):
		return (ox + e * S, oy + s * S)

	d.ellipse([P(-R, -R), P(R, R)], fill=(214, 196, 150), outline=(30, 26, 24), width=6)
	ref = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../docs/reports/village/reference-oeuvre-2026-12-22/carte_konoha_numerotee.jpg")
	if os.path.exists(ref):
		m = Image.open(ref).convert("RGB")
		# the map's circle (centre 676, 860, radius 900 studs) onto ours
		k = S / PX
		m = m.resize((int(m.width * k), int(m.height * k)))
		mx, my = ox - 676 * k, oy - 860 * k
		mask = Image.new("L", im.size, 0)
		ImageDraw.Draw(mask).ellipse([P(-R, -R), P(R, R)], fill=70)
		layer = Image.new("RGB", im.size, (214, 196, 150)); layer.paste(m, (int(mx), int(my)))
		im.paste(layer, (0, 0), mask)
		d = ImageDraw.Draw(im)
	for k, (e0, s0, e1, s1) in p["streets"].items():
		d.rectangle([P(e0, s0), P(e1, s1)], fill=(232, 220, 190))
	pl = p["plaza"]
	d.pieslice([P(pl["e"] - pl["r"], -pl["r"]), P(pl["e"] + pl["r"], pl["r"])], -90, 90, fill=(232, 220, 190))
	for hse in p["houses"]:
		col = [(176, 120, 96), (110, 140, 160), (150, 120, 150), (190, 160, 100), (120, 150, 120), (160, 110, 80)][hse["type"]]
		d.rectangle([P(hse["e"] - hse["w"] / 2, hse["s"] - hse["d"] / 2), P(hse["e"] + hse["w"] / 2, hse["s"] + hse["d"] / 2)], fill=col, outline=(60, 50, 44))
	for k, v in p["places"].items():
		col = (196, 48, 40)
		if v["kind"] in ("stadium",):
			d.ellipse([P(v["e"] - v["w"] / 2, v["s"] - v["d"] / 2), P(v["e"] + v["w"] / 2, v["s"] + v["d"] / 2)], fill=(206, 150, 90), outline=(40, 30, 26), width=3)
		elif v["kind"] in ("kage",):
			d.ellipse([P(v["e"] - v["w"] / 2, v["s"] - v["d"] / 2), P(v["e"] + v["w"] / 2, v["s"] + v["d"] / 2)], fill=(222, 120, 60), outline=(40, 30, 26), width=3)
		elif v["kind"] == "cliff":
			d.rectangle([P(v["e"] - v["w"] / 2, v["s"] - v["d"] / 2), P(v["e"] + v["w"] / 2, v["s"] + v["d"] / 2)], fill=(150, 130, 110))
		else:
			d.rectangle([P(v["e"] - v["w"] / 2, v["s"] - v["d"] / 2), P(v["e"] + v["w"] / 2, v["s"] + v["d"] / 2)], fill=(236, 232, 220), outline=col, width=4)
		cx, cy = P(v["e"], v["s"])
		d.ellipse([cx - 15, cy - 15, cx + 15, cy + 15], fill=col if v["wave"] == 1 else (150, 100, 40))
		d.text((cx, cy), str(k), fill=(255, 255, 255), font=font(15, True), anchor="mm")
	# scale bar and the player
	d.rectangle([P(-850, 820), P(-650, 828)], fill=(30, 26, 24))
	d.text(P(-850, 840), "200 studs", fill=(30, 26, 24), font=font(18, True))
	d.text((30, 24), "LE NOUVEAU KONOHA · 1800 STUDS · LA CARTE KK1, PREMIER QUARTIER : L'AVENUE", fill=(20, 18, 16), font=font(34, True))
	d.text((30, 70), "Ta carte en transparence dessous. Porte à l'est (là où l'on sort de la forêt), falaise à l'ouest, l'avenue droite entre les deux. %d maisons de 2 à 5 étages pour ce premier quartier ; les autres quartiers suivront la carte." % len(p["houses"]),
	       fill=(80, 70, 60), font=font(19))
	# the legend of the places
	x0, y0 = 1260, 140
	d.text((x0, y0), "LES LIEUX (VAGUE 1), À LEUR TAILLE", fill=(20, 18, 16), font=font(24, True))
	y = y0 + 44
	for k, v in sorted(p["places"].items(), key=lambda kv: -kv[1]["h"]):
		d.ellipse([x0, y, x0 + 28, y + 28], fill=(196, 48, 40))
		d.text((x0 + 14, y + 14), k, fill=(255, 255, 255), font=font(14, True), anchor="mm")
		d.text((x0 + 40, y + 2), "%s  —  %d × %d, %d studs de haut (%.0f fois un joueur)" % (v["name"], v["w"], v["d"], v["h"], v["h"] / PLAYER), fill=(30, 26, 24), font=font(18))
		y += 36
	# the heights, side by side, with the player
	y1 = 1420
	d.text((x0, 640), "LES HAUTEURS, CÔTE À CÔTE", fill=(20, 18, 16), font=font(24, True))
	items = [("joueur", PLAYER, (60, 64, 80)), ("maison 2 ét.", 2 * LEVEL + 6, (176, 120, 96)), ("maison 5 ét.", 5 * LEVEL + 6, (110, 140, 160))]
	items += [(p["places"][str(k)]["name"].replace("Le ", "").replace("La ", "").replace("L'", ""), p["places"][str(k)]["h"], (222, 120, 60) if k == 3 else (236, 232, 220))
	          for k in (37, 4, 18, 16, 3, 1, 2)]
	hs = 4.2
	x = x0
	for name, h, col in items:
		wbar = 72
		d.rectangle([x, y1 - h * hs, x + wbar, y1], fill=col, outline=(40, 34, 30), width=2)
		d.text((x + wbar / 2, y1 + 8), name[:12], fill=(30, 26, 24), font=font(13), anchor="ma")
		d.text((x + wbar / 2, y1 - h * hs - 22), "%d" % h, fill=(30, 26, 24), font=font(15, True), anchor="ma")
		x += wbar + 14
	d.line([(x0 - 10, y1), (x, y1)], fill=(30, 26, 24), width=3)
	im.save(out, quality=90)
	return out


if __name__ == "__main__":
	o = sys.argv[1] if len(sys.argv) > 1 else "."
	os.makedirs(o, exist_ok=True)
	p = plan()
	json.dump(p, open(os.path.join(o, "plan.json"), "w"), indent=1)
	print(board(p, os.path.join(o, "konoha_kk1_plan.jpg")), len(p["houses"]), "houses")
