#!/usr/bin/env python3
"""La planche d'un quartier, avant / après (OUTILLEUR, 20/12, DEC-061, KONOHA-002).

La demande du DEV : « un quartier : des angles fixes au sol et depuis les toits,
les mêmes avant et après », pour BackAlley et la rue d'Ichiraku.

Entrée : un ou deux dossiers de captures Studio prises par
planche_quartier.luau (NDDistrictBoard.shot), nommées <quartier>_<angle>.jpg
(ou .png) : BackAlley_sol_enfilade_a.jpg… Le premier dossier est l'avant, le
second l'après (le quartier fait du kit). Facultatif, dans l'un des dossiers :
angles.json, la réponse de NDDistrictBoard.list() (les noms des angles, figés ou
proposés).

Sortie : une image, <sortie>/<quartier>_<date>.jpg. Une ligne par angle (ceux
du sol d'abord, puis ceux des toits), l'avant à gauche, l'après à droite ; sans
second dossier, la colonne de droite attend le kit.

    python3 tools/quartiers/planche_quartier.py <avant> [<après>] --quartier BackAlley [--sortie DIR] [--date AAAA-MM-JJ] [--mots AVANT APRÈS]
"""
import argparse
import datetime
import glob
import json
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(GAME, "docs", "reports", "quartiers")
FONTS = ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/Library/Fonts/Arial Bold.ttf",
         "/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]
INK, PAPER, SOFT, EMPTY = (26, 24, 30), (244, 240, 230), (110, 104, 96), (206, 200, 190)
CELL = (800, 450)  # 16:9, the captures' centre
GAP = 12
LEFT = 260
EXTS = (".jpg", ".jpeg", ".png")


def font(size):
    for path in FONTS:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except OSError:
                pass
    return ImageFont.load_default()


def centre(img, aspect):
    w, h = img.size
    if w / h > aspect:
        cw = round(h * aspect)
        x = (w - cw) // 2
        return img.crop((x, 0, x + cw, h))
    ch = round(w / aspect)
    y = (h - ch) // 2
    return img.crop((0, y, w, y + ch))


def found(folder, district):
    """{angle id: path} of a folder's captures of `district`."""
    out = {}
    if not folder:
        return out
    for path in glob.glob(os.path.join(folder, f"{district}_*")):
        name, ext = os.path.splitext(os.path.basename(path))
        if ext.lower() in EXTS:
            out[name[len(district) + 1:]] = path
    return out


def labels(folders, district):
    """{angle id: (label, kind, state)} from an angles.json (NDDistrictBoard.list()), if any."""
    for folder in folders:
        path = folder and os.path.join(folder, "angles.json")
        if path and os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                data = json.load(f)
            for d in data:
                if d.get("id") == district:
                    return {a["id"]: (a.get("label", a["id"]), a.get("kind", ""), d.get("state", ""))
                            for a in d.get("angles", [])}, [a["id"] for a in d.get("angles", [])]
    return {}, []


def title(folders, district):
    """The board's title: the place's name from angles.json (a place of DEC-064), else « QUARTIER : <id> »."""
    for folder in folders:
        path = folder and os.path.join(folder, "angles.json")
        if path and os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                for d in json.load(f):
                    if d.get("id") == district and d.get("label"):
                        return d["label"]
    return f"QUARTIER : {district}"


def order(ids, listed):
    """The angles: as NDDistrictBoard lists them, else the ground ones first, then the roofs."""
    if listed:
        return [i for i in listed if i in ids] + sorted(i for i in ids if i not in listed)
    return sorted(ids, key=lambda i: (0 if i.startswith("sol") else 1 if i.startswith("toit") else 2, i))


def wrap(draw, text, fnt, width):
    lines, line = [], ""
    for word in text.split():
        trial = (line + " " + word).strip()
        if draw.textlength(trial, font=fnt) <= width or not line:
            line = trial
        else:
            lines.append(line)
            line = word
    if line:
        lines.append(line)
    return lines


def build(before, after, district, date=None, words=("AVANT", "APRÈS")):
    """The before / after board of a district (PIL.Image), and its angles."""
    a, b = found(before, district), found(after, district)
    names, listed = labels([before, after], district)
    ids = order(set(a) | set(b), listed)
    if not ids:
        raise ValueError(f"aucune capture {district}_*.jpg dans {before}" + (f" ni {after}" if after else ""))
    head, label_h = 110, 44
    cw, ch = CELL
    width = LEFT + 2 * (cw + GAP)
    height = head + label_h + len(ids) * (ch + GAP) + 20
    sheet = Image.new("RGB", (width, height), PAPER)
    d = ImageDraw.Draw(sheet)
    big, mid, small = font(38), font(22), font(17)
    d.text((24, 16), title([before, after], district), font=big, fill=INK)
    d.text((24, 68), f"{date or datetime.date.today().isoformat()} · mêmes angles, même caméra, la lumière du jeu",
           font=small, fill=SOFT)
    for col, word in enumerate(words):
        x = LEFT + col * (cw + GAP)
        tw = d.textlength(word, font=mid)
        d.text((x + (cw - tw) / 2, head + 8), word, font=mid, fill=INK)
    for r, aid in enumerate(ids):
        y = head + label_h + r * (ch + GAP)
        label, kind, state = names.get(aid, (aid.replace("_", " "), "", ""))
        lines = wrap(d, label, small, LEFT - 36)
        top = y + ch / 2 - 12 * len(lines)
        for i, line in enumerate(lines):
            d.text((20, top + i * 22), line, font=small, fill=INK)
        if state:
            d.text((20, top + len(lines) * 22 + 6), f"angle {state}", font=small, fill=SOFT)
        for col, captures in enumerate((a, b)):
            x = LEFT + col * (cw + GAP)
            path = captures.get(aid)
            if path:
                with Image.open(path) as img:
                    cell = centre(img.convert("RGB"), cw / ch).resize(CELL, Image.LANCZOS)
                sheet.paste(cell, (x, y))
            else:
                d.rectangle((x, y, x + cw - 1, y + ch - 1), fill=EMPTY)
                msg = "à refaire quand le quartier est fait du kit" if col == 1 and not after else "pas de capture"
                tw = d.textlength(msg, font=small)
                d.text((x + (cw - tw) / 2, y + ch / 2 - 10), msg, font=small, fill=SOFT)
    return sheet, ids


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("avant")
    ap.add_argument("apres", nargs="?")
    ap.add_argument("--quartier", required=True)
    ap.add_argument("--sortie", default=OUT)
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    ap.add_argument("--mots", nargs=2, default=("AVANT", "APRÈS"))
    a = ap.parse_args(argv)
    sheet, ids = build(a.avant, a.apres, a.quartier, a.date, tuple(a.mots))
    os.makedirs(a.sortie, exist_ok=True)
    out = os.path.join(a.sortie, f"{re.sub(r'[^A-Za-z0-9_-]+', '_', a.quartier)}_{a.date}.jpg")
    sheet.save(out, quality=86)
    print(out)
    print("angles : " + ", ".join(ids))
    return 0


if __name__ == "__main__":
    sys.exit(main())
