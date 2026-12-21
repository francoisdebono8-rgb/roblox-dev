#!/usr/bin/env python3
"""(21/12, DEC-064) The board of the village's first-wave silhouettes, from the renders of
village_silhouettes.py: one row per place (hospital roof, academy, great gate), three views.

    python3 tools/blender/village_board.py <renders dir> <out.jpg>
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROWS = [
    ("hopital", "1 · LE TOIT DE L'HÔPITAL",
     "draps blancs sur trois fils, deux citernes de cuivre, une verrière, l'abri de l'escalier ; parapet bas : on peut tomber dans la rue (40 studs)"),
    ("academie", "2 · L'ACADÉMIE ET SA COUR",
     "long toit bleu ardoise aux coins relevés, la cloche dans sa tour au coin de la cour, le mur de cibles peintes, les poteaux d'entraînement"),
    ("porte", "3 · LA GRANDE PORTE",
     "deux piliers laqués penchés l'un vers l'autre, la poutre en vague, cinq lanternes ambrées, les murs qui partent dans les arbres"),
]
VIEWS = {"hopital": ("de la rue", "de côté", "d'un toit voisin"),
         "academie": ("de la rue", "de côté", "d'un toit voisin"),
         "porte": ("de face", "en arrivant par la route", "d'en haut")}


def font(size, bold=False):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),
              "/System/Library/Fonts/Supplemental/Arial%s.ttf" % (" Bold" if bold else "")):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def main(src, out):
    tw, th = 600, 450
    left, top, gap = 24, 110, 10
    rowh = 34 + th + 34
    W = left * 2 + 3 * tw + 2 * gap
    H = top + 3 * rowh + 60
    im = Image.new("RGB", (W, H), (244, 240, 232))
    d = ImageDraw.Draw(im)
    d.text((left, 22), "Le village, vague 1 (DEC-064) : les silhouettes, premier jet Blender — à valider ou corriger", fill=(28, 24, 22), font=font(30, True))
    d.text((left, 64), "21/12 · volumes simples, rendu à plat (ombre en deux tons, trait d'encre) · la silhouette grise = un joueur (5,5 studs) · "
           "tout est à nous : aucun emblème, aucune enseigne, aucune forme copiée", fill=(90, 84, 78), font=font(16))
    y = top
    for key, title, note in ROWS:
        d.text((left, y), title, fill=(28, 24, 22), font=font(21, True))
        d.text((left + 380, y + 4), note, fill=(90, 84, 78), font=font(15))
        for i, v in enumerate(("face", "cote", "haut")):
            x = left + i * (tw + gap)
            p = os.path.join(src, "%s_%s.png" % (key, v))
            im.paste(Image.open(p).convert("RGB").resize((tw, th), Image.LANCZOS), (x, y + 32))
            d.text((x + 8, y + 32 + th + 6), VIEWS[key][i], fill=(60, 56, 52), font=font(15))
        y += rowh
    d.text((left, H - 44), "Ce que je te demande : oui / non par lieu, et ce qu'il faut changer (forme, hauteur, couleur, ce qu'on y fait). "
           "Le kit (20 à 40 pièces) ne commence qu'après ton oui.", fill=(28, 24, 22), font=font(17))
    im.save(out, quality=90)
    return out


if __name__ == "__main__":
    print(main(sys.argv[1], sys.argv[2]))
