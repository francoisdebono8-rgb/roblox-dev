#!/usr/bin/env python3
"""La planche des modèles importés, à côté d'un géant (OUTILLEUR, 21/12, DEC-064).

La demande du DEV (INBOX-DEV-VILLAGE-20261221) : « une planche des trois candidats
gratuits à côté d'un géant, à l'échelle, de près et depuis le chemin ».

Entrée : un dossier de captures Studio, une par vue de NDImportBoard
(tools/quartiers/planche_imports.luau), nommées <vue>.jpg (ou .png), et
etat.json, la réponse de _G.NDImportBoard.state() (les candidats, ce que
l'import en a gardé, les vues).

Sortie : <sortie>/imports_<géant>_<date>.jpg. En haut, une ligne par candidat :
chargé ou pourquoi pas, sa taille en studs et en corps de 6,5, ses pièces, ce
que l'import a jeté. Puis les vues, deux par ligne : les vues « de près »,
puis celles du chemin.

    python3 tools/quartiers/planche_imports.py <dossier> [--sortie DIR] [--date AAAA-MM-JJ] [--commit SHA]
"""
import argparse
import datetime
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from planche_quartier import centre, font, wrap  # noqa: E402

GAME = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(GAME, "docs", "reports", "quartiers")
INK, PAPER, SOFT, EMPTY, BAD = (26, 24, 30), (244, 240, 230), (110, 104, 96), (206, 200, 190), (170, 40, 30)
CELL = (800, 450)
GAP = 12
EXTS = (".jpg", ".jpeg", ".png")
BODY = 6.5


def capture(folder, view_id):
    for ext in EXTS:
        path = os.path.join(folder, view_id + ext)
        if os.path.exists(path):
            return path
    return None


def facts(c):
    """One line about a candidate: what was loaded, its size, what the import threw away."""
    if not c.get("ok"):
        return "NON CHARGÉ : " + str(c.get("why", "?"))
    size = c.get("size") or [0, 0, 0]
    bits = []
    kit = c.get("kit")
    if kit and kit != "chargé":
        bits.append(f"le jeu ne le charge pas ({kit}) ; vu ici : {c.get('via', '?')}")
    bits.append(f"{size[0]:g} × {size[1]:g} × {size[2]:g} studs (haut de {size[1] / BODY:.1f} corps)")
    bits.append(f"{c.get('parts', 0)} pièce(s), {c.get('meshes', 0)} mesh, {c.get('textures', 0)} texture(s)")
    if "thrown" in c:
        thrown = c.get("thrown")
        if thrown:
            kinds = ", ".join(f"{k} ×{v}" for k, v in sorted((c.get("thrownClasses") or {}).items()))
            bits.append(f"jeté à l'import : {thrown} ({kinds})")
        elif thrown == 0:
            bits.append("rien de jeté à l'import")
    return " · ".join(bits)


def ordered(views):
    """Close-ups first, then the path's views."""
    close = [v for v in views if v["id"].startswith("pres_")]
    rest = [v for v in views if not v["id"].startswith("pres_")]
    return close + rest


def build(folder, date=None, commit=None):
    with open(os.path.join(folder, "etat.json"), encoding="utf-8") as f:
        state = json.load(f)
    giant = state.get("giant") or {}
    cands = state.get("candidates") or []
    views = ordered(state.get("views") or [])
    title_f, text_f, small_f = font(34), font(20), font(17)
    width = CELL[0] * 2 + GAP * 3
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    rows = []
    for c in cands:
        name = f"{c.get('label') or c.get('name')} — {c.get('role', '')}"
        lines = wrap(probe, facts(c), small_f, width - 60)
        rows.append((c, name, lines))
    refused = any(c.get("kit") and c.get("kit") != "chargé" for c in cands if c.get("ok"))
    sub = (f"géant {giant.get('index', '?')} de la route haute : {giant.get('height', '?')} studs de haut, tronc de "
           f"{giant.get('radius', '?')} de rayon · un corps de 6,5 studs à côté de chacun · "
           + ("le jeu (Server/District.import) refuse ces modèles : vus ici insérés en Édition, nettoyés comme le kit"
              if refused else "chargés comme le kit (Server/District.import)"))
    if commit:
        sub += f" · {commit}"
    if date:
        sub += f" · {date}"
    sub_lines = wrap(probe, sub, small_f, width - 4 * GAP)
    head = 62 + 24 * len(sub_lines) + 14 + sum(30 + 24 * len(lines) + 8 for _, _, lines in rows) + 16
    grid_rows = (len(views) + 1) // 2
    height = head + grid_rows * (CELL[1] + 40 + GAP) + GAP
    board = Image.new("RGB", (width, height), PAPER)
    d = ImageDraw.Draw(board)
    d.text((GAP * 2, 18), "MODÈLES IMPORTÉS À CÔTÉ D'UN GÉANT", font=title_f, fill=INK)
    for i, line in enumerate(sub_lines):
        d.text((GAP * 2, 62 + 24 * i), line, font=small_f, fill=SOFT)
    y = 62 + 24 * len(sub_lines) + 14
    for c, name, lines in rows:
        d.text((GAP * 2, y), name, font=text_f, fill=INK if c.get("ok") else BAD)
        y += 30
        for line in lines:
            d.text((GAP * 2 + 20, y), line, font=small_f, fill=SOFT if c.get("ok") else BAD)
            y += 24
        y += 8
    y = head
    for i, v in enumerate(views):
        x = GAP + (i % 2) * (CELL[0] + GAP)
        if i % 2 == 0 and i:
            y += CELL[1] + 40 + GAP
        d.text((x + 4, y + 6), v.get("label", v["id"]), font=small_f, fill=INK)
        path = capture(folder, v["id"])
        top = y + 34
        if path:
            with Image.open(path) as img:
                shot = centre(img.convert("RGB"), CELL[0] / CELL[1]).resize(CELL)
            board.paste(shot, (x, top))
        else:
            d.rectangle((x, top, x + CELL[0], top + CELL[1]), fill=EMPTY)
            d.text((x + 20, top + CELL[1] // 2 - 10), "pas de capture", font=text_f, fill=SOFT)
    return board, giant.get("index", "x")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("dossier")
    ap.add_argument("--sortie", default=OUT)
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    ap.add_argument("--commit")
    args = ap.parse_args(argv)
    board, gi = build(args.dossier, args.date, args.commit)
    os.makedirs(args.sortie, exist_ok=True)
    out = os.path.join(args.sortie, f"imports_geant{gi}_{args.date}.jpg")
    board.save(out, quality=88)
    print(out)
    return out


if __name__ == "__main__":
    main()
