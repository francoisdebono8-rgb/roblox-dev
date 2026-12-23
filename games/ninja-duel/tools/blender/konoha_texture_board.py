# The material board, labelled: the render of konoha_world.py scene T, a name and its district under
# each tile.  python3 konoha_texture_board.py <dir with T_board.png>
import sys, os
from PIL import Image, ImageDraw, ImageFont
d = sys.argv[1]
im = Image.open(os.path.join(d, "T_board.png")).convert("RGB")
W, H = im.size
FR = {"avenue_wall": "A · enduit corail", "avenue_roof_teal": "A · tôle sarcelle", "avenue_roof_red": "A · tôle rouge", "noren": "A · noren indigo",
      "wood_dark": "tous · bois sombre", "wood_light": "tous · bois clair", "kage_vermilion": "B · laque vermillon", "kage_plaster": "B · enduit crème",
      "cliff_rock": "B · roche falaise", "clan_white": "C · mur blanc", "kawara": "C · tuiles kawara", "clan_indigo": "C · laque clan indigo",
      "clan_crimson": "C · laque clan carmin", "dome_turquoise": "D · dôme turquoise", "dome_coral": "D · dôme corail", "home_mint": "D · enduit menthe",
      "shingle_moss": "E · bardeaux mousse", "bridge_red": "E · pont laqué rouge", "water": "E · eau", "stone_quay": "E · pierre de quai",
      "hospital_green": "F · laque verte", "street_ground": "tous · terre battue", "grass": "G · herbe", "tree_bark": "G · écorce arbre géant"}
import json
names = json.load(open(os.path.join(d, "T_board.json"), encoding="utf-8"))
out = Image.new("RGB", (W, H + 120), (244, 238, 226))
out.paste(im, (0, 120))
dr = ImageDraw.Draw(out)
f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 34)
fs = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 15)
fl = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 13)
dr.text((30, 22), "NOTRE KONOHA · TES MATIÈRES, QUARTIER PAR QUARTIER", font=f, fill=(40, 30, 24))
dr.text((30, 70), "tes textures (kit_materiaux_konoha) + nos laques unies · A avenue, B Kage, C clans, D maisons, E rivière, F lieux, G verts", font=fs, fill=(90, 70, 60))
for i, n in enumerate(names):
	c, r = i % 6, i // 6
	x, y = 38 + c * 190, 120 + 78 + r * 190 + 160
	t = FR.get(n, n)
	a, _, b = t.partition(" · ")
	b = b.replace("laque vermillon", "vermillon")
	dr.rectangle((x - 4, y - 40, x + 182, y + 2), fill=(20, 18, 16))
	dr.text((x + 1, y - 39), a, font=fs, fill=(240, 200, 120))
	dr.text((x + 1, y - 19), b, font=fl, fill=(250, 246, 236))
out.save(os.path.join(d, "matieres.jpg"), quality=90)
