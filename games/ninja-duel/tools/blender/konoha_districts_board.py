# (22/12, 19 h 18, François: « ce que tu viens de produire est la maquette… pars de cette maquette pour
# aller vers un vrai Konoha reconnaissable et adapté à notre jeu », « je ne retrouve pas tous les
# quartiers de Konoha ») The districts of his map (KK1), each with the architecture that makes it
# recognisable and what the game does there: the board he says yes to before a district is built.
#   python3 konoha_districts_board.py <map.jpg> <out.jpg>
import sys
from PIL import Image, ImageDraw, ImageFont

F = "/usr/share/fonts/truetype/dejavu/"


def font(sz, bold=False):
	return ImageFont.truetype(F + ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"), sz)


# family: colour, name, how it is built, what the game does there; zones: ellipses on the map (x, y, rx, ry)
FAMILIES = [
	("A", (230, 120, 40), "LA GRANDE AVENUE",
	 "boutiques serrées de 2-3 étages, rez-de-chaussée en bois, noren, auvents, enseignes, lanternes rouges, fils",
	 "l'arrivée, la foule, les duels de rue, ramen, dango, fleurs, barbecue",
	 [(760, 872, 560, 40), (655, 615, 55, 85), (960, 825, 45, 35)]),
	("B", (200, 60, 50), "LE QUARTIER DU KAGE",
	 "bâtiments ronds en enduit clair, toits orange en anneaux, escaliers et passerelles, la falaise derrière",
	 "le Kage, l'académie, la bibliothèque, les archives, le renseignement, l'ANBU, les jōnin",
	 [(205, 860, 120, 300)]),
	("C", (70, 90, 120), "LES DOMAINES DES CLANS",
	 "murs blancs à chaperon de tuiles grises, portails couverts, maisons de bois à toits de tuiles, cours et jardins",
	 "les maîtres chez eux, les duels dans les cours, le parkour sur les toits de tuiles",
	 [(420, 520, 70, 60), (520, 660, 70, 70), (625, 480, 60, 90), (845, 790, 60, 45), (1120, 650, 45, 45),
	  (450, 1040, 60, 50), (390, 1130, 70, 60), (610, 1160, 75, 55), (790, 1170, 60, 55), (770, 1240, 80, 45)]),
	("D", (150, 120, 60), "LES QUARTIERS D'HABITATION",
	 "immeubles ronds et cubes aux angles arrondis, toits plats, réservoirs d'eau, linge, ruelles étroites",
	 "les poursuites, les ruelles, les toits plats pour courir",
	 [(1050, 520, 90, 120), (1180, 760, 90, 60), (1040, 1000, 110, 60), (300, 640, 80, 60)]),
	("E", (60, 140, 170), "LE BORD DE LA RIVIÈRE",
	 "maisons de bois sur la berge, pontons, ponts couverts, sources chaudes, sanctuaire",
	 "les duels sur les ponts et l'eau, la détente aux sources",
	 [(1000, 1180, 240, 70), (820, 1390, 190, 60), (1180, 500, 40, 110)]),
	("F", (230, 200, 70), "LES GRANDS LIEUX",
	 "hôpital, stade du tournoi, poste de police : chacun sa silhouette",
	 "le tournoi, se soigner, les gardes",
	 [(685, 975, 50, 30), (665, 1055, 55, 45), (525, 905, 40, 25)]),
	("G", (70, 150, 70), "LES VERTS",
	 "terrains d'entraînement, cimetière, forêt de la mort, mémorial",
	 "s'entraîner, les arbres géants où l'on court",
	 [(860, 640, 95, 65), (950, 380, 120, 120), (860, 1000, 110, 40)]),
]


def main(map_path, out):
	m = Image.open(map_path).convert("RGB")
	W, H = m.size
	over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
	d = ImageDraw.Draw(over)
	for key, col, *_rest, zones in FAMILIES:
		for (x, y, rx, ry) in zones:
			d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=col + (95,), outline=col + (255,), width=4)
	m = Image.alpha_composite(m.convert("RGBA"), over).convert("RGB")
	d = ImageDraw.Draw(m)
	for key, col, *_rest, zones in FAMILIES:
		for (x, y, rx, ry) in zones:
			d.ellipse([x - 17, y - 17, x + 17, y + 17], fill=col, outline=(20, 18, 16), width=2)
			d.text((x, y), key, fill=(255, 255, 255), font=font(20, True), anchor="mm")
	panel = Image.new("RGB", (1000, H), (244, 236, 220))
	p = ImageDraw.Draw(panel)
	p.text((30, 30), "KONOHA · LES QUARTIERS", fill=(30, 26, 22), font=font(40, True))
	p.text((30, 84), "d'après ta carte · chaque quartier sa façon de bâtir", fill=(90, 80, 70), font=font(22))
	y = 140
	for key, col, name, built, game, zones in FAMILIES:
		p.ellipse([30, y, 70, y + 40], fill=col, outline=(20, 18, 16), width=2)
		p.text((50, y + 20), key, fill=(255, 255, 255), font=font(22, True), anchor="mm")
		p.text((90, y + 2), name, fill=(30, 26, 22), font=font(26, True))
		yy = y + 40
		for label, text in (("bâti", built), ("jeu", game)):
			words = text.split(" "); line = ""
			first = True
			for w in words:
				if p.textlength(line + w + " ", font=font(19)) > 800:
					p.text((90, yy), (label + " : " if first else "") + line, fill=(60, 54, 48), font=font(19)); yy += 26; line = ""; first = False
				line += w + " "
			p.text((90, yy), (label + " : " if first else "") + line, fill=(60, 54, 48), font=font(19)); yy += 30
		y = yy + 18
	p.text((30, H - 60), "Pas d'emblème de clan ni d'écriture : nos formes, nos couleurs.", fill=(120, 60, 50), font=font(20, True))
	board = Image.new("RGB", (W + 1000, H), (244, 236, 220))
	board.paste(m, (0, 0)); board.paste(panel, (W, 0))
	board.save(out, quality=88)


if __name__ == "__main__":
	main(sys.argv[1], sys.argv[2])
