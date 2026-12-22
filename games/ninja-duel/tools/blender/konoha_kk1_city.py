#!/usr/bin/env python3
"""(22/12, 14 h, François: « pk tu prends pas vraiment la map et tu refais pareil, là tu vas faire une
seule rue ??? ») The whole village of his map (docs/reports/village/reference-oeuvre-2026-12-22/
carte_konoha_numerotee.jpg, KK1), read off the picture itself: every street, every block, the woods, the
river and the ponds, at the DESIGN's scale (the wall 1800 studs across, the gate in the east, the cliff
in the west). What this writes is the plan the kit is built and placed from:

  - the ground (a picture of the streets, the open ground, the grass and the water, one texel ≈ 1.8 stud);
  - one house per lot along every edge of every block, facing its street, 2 to 5 levels, taller towards
    the middle (the avenue, the Kage's square) and lower towards the wall;
  - trees on the map's green;
  - the great places (KK1's numbers) at their pins, the houses kept off them.

Plan studs: E east, S south from the village's centre; in the game x = -S, z = -2898 + E (the gate at
the player's way out of the forest, world z -1998). The map's pixels: the wall circle is centred on
(676, 860), radius 644 px = 900 studs.

    python3 tools/blender/konoha_kk1_city.py <map.jpg> <out dir>
"""
import json
import math
import os
import sys

import cv2
import numpy as np

CX, CY, RPX = 676, 860, 644
R = 900.0
K = R / RPX                        # studs per map pixel
CENTRE_Z = -2898
LEVEL = 11
HOUSE_TYPES = [{"w": 32, "d": 30}, {"w": 36, "d": 30}, {"w": 30, "d": 30}, {"w": 28, "d": 28}, {"w": 40, "d": 32}, {"w": 34, "d": 30}]

# the great places (KK1's numbers, the DESIGN's positions in studs), their footprint and height
PLACES = {
	1: {"name": "La grande porte", "e": 900, "s": 0, "w": 22, "d": 102, "h": 108, "kind": "gate"},
	2: {"name": "La falaise des visages", "e": -905, "s": 0, "w": 70, "d": 620, "h": 150, "kind": "cliff"},
	3: {"name": "Le bâtiment du Kage", "e": -770, "s": 0, "w": 130, "d": 130, "h": 96, "kind": "kage"},
	4: {"name": "Le stade (tournoi)", "e": -17, "s": 271, "w": 110, "d": 110, "h": 40, "kind": "stadium"},
	16: {"name": "L'hôpital", "e": 14, "s": 159, "w": 150, "d": 56, "h": 76, "kind": "hospital"},
	18: {"name": "L'académie", "e": -595, "s": -64, "w": 160, "d": 100, "h": 64, "kind": "academy"},
	20: {"name": "Le comptoir de ramen", "e": 159, "s": 48, "w": 34, "d": 24, "h": 18, "kind": "stand"},
	28: {"name": "Salon de dango", "e": 416, "s": -50, "w": 30, "d": 26, "h": 22, "kind": "shop"},
	29: {"name": "Confiserie", "e": 335, "s": 48, "w": 30, "d": 26, "h": 22, "kind": "shop"},
	37: {"name": "Le poste de police", "e": -190, "s": 59, "w": 70, "d": 50, "h": 34, "kind": "police"},
}


def to_plan(x, y):
	return ((x - CX) * K, (y - CY) * K)


def classify(path):
	"""The map's pixels: 0 outside the wall, 1 street, 2 open ground, 3 green, 4 water, 5+ a block."""
	im = cv2.imread(path); H, W = im.shape[:2]
	rgb = im[:, :, ::-1].astype(int)
	r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
	lum = (r + g + b) / 3
	yy, xx = np.mgrid[0:H, 0:W]
	inside = (xx - CX) ** 2 + (yy - CY) ** 2 < (RPX - 8) ** 2
	dark = ((lum < 115) & inside).astype(np.uint8)
	thick = cv2.morphologyEx(dark, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9)))
	line = dark.copy(); line[thick > 0] = 0
	line = cv2.dilate(line, np.ones((2, 2), np.uint8))
	free = ((line == 0) & inside).astype(np.uint8)
	n, lab, stats, _ = cv2.connectedComponentsWithStats(free, 4)
	big = int(np.argmax(stats[1:, cv2.CC_STAT_AREA]) + 1)
	net = (lab == big).astype(np.uint8)
	wide = cv2.morphologyEx(net, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25)))
	wide = cv2.dilate(wide, np.ones((3, 3), np.uint8)) & net
	street = net & (1 - wide)
	cls = np.zeros((H, W), np.int32)
	cls[street > 0] = 1
	green = (g > r + 5) & (g > b)
	water = b > r + 25
	cls[wide > 0] = 2
	cls[(wide > 0) & green] = 3
	cls[((wide > 0) | (street > 0)) & water] = 4
	blocks = []
	k = 5

	def add_block(mask, col):
		nonlocal k
		sm = cv2.morphologyEx(mask.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7)))
		cnts, _ = cv2.findContours(sm, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
		c = max(cnts, key=cv2.contourArea)
		poly = cv2.approxPolyDP(c, 5.0, True)[:, 0, :].tolist()
		cls[mask] = k
		blocks.append({"id": k, "rgb": [int(v) for v in col], "area": int(mask.sum()), "poly": poly})
		k += 1

	for i in range(1, n):
		if i == big or stats[i, cv2.CC_STAT_AREA] < 60:
			continue
		m = lab == i
		col = np.median(rgb[m], axis=0)
		if col[2] > col[0] + 25:
			cls[m] = 4
		elif col[1] > col[0] + 5 and col[1] > col[2]:
			cls[m] = 3
		else:
			add_block(m, col)
	# the map's plain tan blocks (the residence, the library...) melt into the open ground: the big closed
	# pieces of open ground that do not touch the wall are blocks too
	op = (cls == 2).astype(np.uint8)
	op = cv2.morphologyEx(op, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7)))
	m2, lab2, st2, _ = cv2.connectedComponentsWithStats(op, 4)
	ring = ((xx - CX) ** 2 + (yy - CY) ** 2 > (RPX - 40) ** 2)
	for i in range(1, m2):
		if st2[i, cv2.CC_STAT_AREA] < 1500:
			continue
		m = lab2 == i
		if (m & ring).sum() > 0.08 * m.sum():
			continue
		# a street or the avenue is long but narrow: a block is wide (its middle 30 px from any edge)
		if cv2.distanceTransform(m.astype(np.uint8), cv2.DIST_L2, 3).max() < 30:
			continue
		add_block(m, np.median(rgb[m], axis=0))
	return cls, blocks


def inside_poly(poly, p):
	return cv2.pointPolygonTest(poly, (float(p[0]), float(p[1])), False) >= 0


def lots(blocks, places):
	"""Houses along every edge of every block, facing out to the street, then along the same edge pushed
	in by a row and a lane (twice): the big blocks fill to their middle, back to back."""
	houses = []
	placed = []   # (e, s, radius) to keep houses apart

	def clear(e, s, rad):
		for p in places.values():
			if abs(e - p["e"]) < p["w"] / 2 + rad + 6 and abs(s - p["s"]) < p["d"] / 2 + rad + 6:
				return False
		for (pe, ps, pr) in placed:
			if (pe - e) ** 2 + (ps - s) ** 2 < (pr + rad - 2) ** 2:
				return False
		return math.hypot(e, s) <= R - 30 - rad

	def rings(poly0):
		yield poly0
		lo = poly0.min(axis=0) - 4
		size = (poly0.max(axis=0) - lo + 8).astype(int)
		mask = np.zeros((size[1], size[0]), np.uint8)
		cv2.fillPoly(mask, [np.round(poly0 - lo).astype(np.int32)], 1)
		for ring in (1, 2, 3):
			er = cv2.erode(mask, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * ring * 36 + 1, 2 * ring * 36 + 1)))
			if er.sum() < 900:
				return
			cnts, _ = cv2.findContours(er, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
			for c in cnts:
				if cv2.contourArea(c) >= 900:
					yield cv2.approxPolyDP(c, 6.0, True)[:, 0, :].astype(np.float32) + lo

	def place_ring(poly, bl, k):
		area = cv2.contourArea(poly, oriented=True)
		sign = 1 if area > 0 else -1
		for i in range(len(poly)):
			p, q = poly[i], poly[(i + 1) % len(poly)]
			v = q - p; L = float(np.hypot(*v))
			if L < 18:
				continue
			u = v / L
			nrm = np.array([u[1], -u[0]]) * sign          # outward (pointing to the street)
			if inside_poly(poly, (p + q) / 2 + nrm * 4):
				nrm = -nrm
			# (22/12, second pass: « trop rectangulaire », the references' streets are walls of houses) the
			# edge is cut into as many lots as fit, each house stretched (sx, along the street) and if need
			# be made shallower (sy) to its lot: the row closes up, the small blocks get their house too
			typ0 = (k * 5 + i) % 6
			w0 = HOUSE_TYPES[typ0]["w"]
			nlots = max(1, int(round((L - 3) / w0)))
			wfit = (L - 3) / nlots
			if wfit < 16:
				continue
			for j in range(nlots):
				typ = (k * 5 + i + j) % 6
				w, d = HOUSE_TYPES[typ]["w"], HOUSE_TYPES[typ]["d"]
				sx = wfit / w
				if typ == 3 and not (.9 < sx < 1.12):
					typ = 2; w, d = HOUSE_TYPES[2]["w"], HOUSE_TYPES[2]["d"]; sx = wfit / w
				if sx > 1.5:
					sx = 1.5
				ok = False
				for sy in (1.0, .85, .7, .55):
					c = p + u * (1.5 + wfit * (j + .5)) - nrm * (d * sy / 2 + 1.5)
					corners = [c + u * sx2 * w * sx * .46 - nrm * sy2 * d * sy * .46 for sx2 in (-1, 1) for sy2 in (-1, 1)]
					rad = math.hypot(w * sx, d * sy) / 2 * .72
					if all(inside_poly(poly, cc) for cc in corners) and clear(c[0], c[1], rad):
						ok = True
						break
				if not ok:
					continue
				rc = math.hypot(c[0], c[1])
				near = max(0.0, 1 - min(abs(c[1]), rc) / 600)    # the avenue and the middle stand taller
				# (second pass) the skyline broken: each house a level up or down from its neighbours' now and then
				jitter = (-1, 0, 0, 1, 1, -1, 0, 2)[(k * 5 + j * 3 + i) % 8]
				levels = max(2, min(5, 2 + int(round(near * 2.2 + ((k * 7) % 3) * .4)) + jitter))
				houses.append({"e": round(float(c[0]), 1), "s": round(float(c[1]), 1), "face": [round(float(nrm[0]), 4), round(float(nrm[1]), 4)],
				               "type": typ, "levels": levels, "w": w, "d": d, "sx": round(sx, 3), "sy": sy, "block": bl["id"]})
				placed.append((float(c[0]), float(c[1]), rad))
				k += 1
		return k

	k = 0
	for bl in blocks:
		poly0 = np.array([to_plan(x, y) for x, y in bl["poly"]], np.float32)
		if len(poly0) < 3:
			continue
		n0 = len(houses)
		for poly in rings(poly0):
			k = place_ring(poly, bl, k)
		if len(houses) == n0 and cv2.contourArea(poly0) >= 300:
			# a small block the rows missed: one house filling it, facing its longer side's street
			(cx, cy), (rw, rh), ang = cv2.minAreaRect(poly0)
			if rw < rh:
				rw, rh = rh, rw; ang += 90
			a = math.radians(ang)
			u = np.array([math.cos(a), math.sin(a)]); nrm = np.array([-u[1], u[0]])
			if np.dot(nrm, np.array([cx, cy])) > 0:
				nrm = -nrm            # face the village's middle side, where its streets come from
			typ = k % 6 if k % 6 != 3 else 0
			w, d = HOUSE_TYPES[typ]["w"], HOUSE_TYPES[typ]["d"]
			sx = max(.6, min(1.5, (rw - 3) / w)); sy = max(.55, min(1.0, (rh - 3) / d))
			if clear(cx, cy, math.hypot(w * sx, d * sy) / 2 * .72) and rw >= 16 and rh >= 14:
				houses.append({"e": round(float(cx), 1), "s": round(float(cy), 1), "face": [round(float(nrm[0]), 4), round(float(nrm[1]), 4)],
				               "type": typ, "levels": 2 + k % 2, "w": w, "d": d, "sx": round(sx, 3), "sy": round(sy, 3), "block": bl["id"]})
				placed.append((float(cx), float(cy), math.hypot(w * sx, d * sy) / 2 * .72))
				k += 1
	return houses


def trees(cls, step=18):
	out = []
	H, W = cls.shape
	rs = np.random.RandomState(7)
	for e in np.arange(-R, R, step):
		for s in np.arange(-R, R, step):
			je, js = e + rs.uniform(-6, 6), s + rs.uniform(-6, 6)
			x, y = int(CX + je / K), int(CY + js / K)
			if 0 <= x < W and 0 <= y < H and cls[y, x] == 3 and math.hypot(je, js) < R - 20:
				out.append({"e": round(float(je), 1), "s": round(float(js), 1), "type": int(rs.randint(0, 3)), "scale": round(float(rs.uniform(.8, 1.3)), 2)})
	return out


GROUND = {0: (128, 150, 92), 1: (214, 200, 168), 2: (188, 166, 120), 3: (112, 150, 82), 4: (88, 150, 196)}


def ground_image(cls, blocks, out, size=1024):
	"""The ground seen from above, 1800 studs on `size` texels: streets in pale stone, open ground in
	earth, the green, the water, the blocks' lots in a warmer earth."""
	H, W = cls.shape
	img = np.zeros((H, W, 3), np.uint8)
	for c, col in GROUND.items():
		img[cls == c] = col
	img[cls >= 5] = (176, 150, 110)
	x0, y0 = int(CX - RPX), int(CY - RPX)
	crop = img[y0:y0 + 2 * RPX, x0:x0 + 2 * RPX]
	crop = cv2.resize(crop, (size, size), interpolation=cv2.INTER_AREA)
	cv2.imwrite(out, crop[:, :, ::-1])
	return out


def board(cls, blocks, houses, tr, out):
	from PIL import Image, ImageDraw, ImageFont

	def font(sz, bold=False):
		f = "/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else "")
		return ImageFont.truetype(f, sz) if os.path.exists(f) else ImageFont.load_default()

	S = 0.78
	W, H = 2500, 1560
	im = Image.new("RGB", (W, H), (244, 239, 230))
	gx = cv2.resize(cv2.imread(out + ".ground.png")[:, :, ::-1], (int(2 * R * S), int(2 * R * S)))
	ox, oy = 60 + R * S, 90 + R * S
	g = Image.fromarray(gx)
	mask = Image.new("L", g.size, 0); ImageDraw.Draw(mask).ellipse([0, 0, g.size[0] - 1, g.size[1] - 1], fill=255)
	im.paste(g, (int(ox - R * S), int(oy - R * S)), mask)
	d = ImageDraw.Draw(im)
	d.ellipse([ox - R * S, oy - R * S, ox + R * S, oy + R * S], outline=(30, 26, 24), width=6)
	cols = [(186, 110, 86), (104, 140, 166), (150, 116, 150), (196, 164, 96), (118, 150, 116), (170, 104, 74)]
	for t in tr:
		x, y = ox + t["e"] * S, oy + t["s"] * S
		rr = 7 * S * t["scale"]
		d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(70, 120, 60))
	for hse in houses:
		fe, fs = hse["face"]; ue, us = -fs, fe
		c = np.array([hse["e"], hse["s"]])
		w, dd = hse["w"], hse["d"]
		pts = [c + np.array([ue, us]) * sx * w / 2 + np.array([fe, fs]) * sy * dd / 2 for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
		d.polygon([(ox + p[0] * S, oy + p[1] * S) for p in pts], fill=cols[hse["type"]], outline=(50, 40, 34))
	for k, v in PLACES.items():
		x, y = ox + v["e"] * S, oy + v["s"] * S
		if v["kind"] in ("stadium", "kage"):
			d.ellipse([x - v["w"] / 2 * S, y - v["d"] / 2 * S, x + v["w"] / 2 * S, y + v["d"] / 2 * S], fill=(222, 120, 60), outline=(30, 26, 24), width=3)
		else:
			d.rectangle([x - v["w"] / 2 * S, y - v["d"] / 2 * S, x + v["w"] / 2 * S, y + v["d"] / 2 * S], fill=(240, 236, 226), outline=(196, 48, 40), width=3)
		d.ellipse([x - 14, y - 14, x + 14, y + 14], fill=(196, 48, 40))
		d.text((x, y), str(k), fill=(255, 255, 255), font=font(14, True), anchor="mm")
	d.text((40, 20), "KONOHA · TA CARTE EN ENTIER · 1800 STUDS", fill=(20, 18, 16), font=font(38, True))
	x0 = 1530
	d.text((x0, 110), "Lu directement sur ta carte :", fill=(20, 18, 16), font=font(24, True))
	lines = ["%d pâtés de maisons, toutes les rues de la carte" % len(blocks),
	         "%d maisons de 2 à 5 étages, chacune face à sa rue" % len(houses),
	         "%d arbres sur le vert de la carte (bois, terrains)" % len(tr),
	         "la rivière et les étangs à leur place",
	         "les maisons plus hautes vers l'avenue et le centre,",
	         "plus basses vers le mur"]
	for i, l in enumerate(lines):
		d.text((x0, 150 + i * 32), "· " + l, fill=(40, 34, 30), font=font(20))
	d.text((x0, 380), "LES GRANDS LIEUX, À LEUR TAILLE", fill=(20, 18, 16), font=font(24, True))
	y = 420
	for k, v in sorted(PLACES.items(), key=lambda kv: -kv[1]["h"]):
		d.ellipse([x0, y, x0 + 26, y + 26], fill=(196, 48, 40))
		d.text((x0 + 13, y + 13), str(k), fill=(255, 255, 255), font=font(13, True), anchor="mm")
		d.text((x0 + 36, y + 2), "%s : %d × %d, %d studs de haut" % (v["name"], v["w"], v["d"], v["h"]), fill=(30, 26, 24), font=font(19))
		y += 34
	d.text((x0, y + 20), "Un joueur fait 5,5 studs ; un étage 11.", fill=(80, 70, 60), font=font(18))
	d.rectangle([ox - R * S + 20, oy + R * S + 14, ox - R * S + 20 + 200 * S, oy + R * S + 20], fill=(30, 26, 24))
	d.text((ox - R * S + 20, oy + R * S + 26), "200 studs", fill=(30, 26, 24), font=font(16, True))
	im.save(out, quality=90)
	return out


def main(map_path, outdir):
	os.makedirs(outdir, exist_ok=True)
	cls, blocks = classify(map_path)
	houses = lots(blocks, PLACES)
	tr = trees(cls)
	gpath = os.path.join(outdir, "konoha_kk1.jpg.ground.png")
	ground_image(cls, blocks, gpath)
	plan = {"R": R, "centre_z": CENTRE_Z, "level": LEVEL, "places": {str(k): v for k, v in PLACES.items()},
	        "houses": houses, "trees": tr, "house_types": HOUSE_TYPES, "blocks": len(blocks)}
	json.dump(plan, open(os.path.join(outdir, "plan.json"), "w"))
	board(cls, blocks, houses, tr, os.path.join(outdir, "konoha_kk1.jpg"))
	return plan


if __name__ == "__main__":
	p = main(sys.argv[1], sys.argv[2])
	print(p["blocks"], "blocks", len(p["houses"]), "houses", len(p["trees"]), "trees")
