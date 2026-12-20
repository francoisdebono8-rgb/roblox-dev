#!/usr/bin/env python3
"""La planche d'une tenue superposée (OUTILLEUR, 20/12, DEC-061).

La demande du DEV : « 6 corps : bloc classique, Rthro, féminin, mince, Korblox,
et l'avatar de François ; chacun de face, de profil et en plein coup de pied, de
près, en plein soleil ; une image par tenue dans docs/reports/tenues/ ».

Entrée : un dossier de captures Studio, une par corps et par vue, nommées
<corps>_<vue>.jpg (ou .png) : bloc_face.jpg, korblox_coup.jpg… Le client
(planche_tenue.luau, NDTenueBoard.shot) a cadré chaque corps au centre de
l'image, dans une case de proportion Board.ASPECT ; on garde ce centre.
Facultatif, dans le même dossier : planche.json, ce que le serveur et le client
ont répondu ({"board": boardState, "shots": [shot, …]}) : la planche dit alors
combien de vêtements chaque corps porte et pourquoi un corps manque.

Sortie : une image, <sortie>/<tenue>_<date>.jpg. Une colonne par corps, une
ligne par vue (face, profil, coup de pied). Les corps, leurs noms et les vues
sont lus dans outfit_bodies.luau (Bodies.BOARD, Bodies.AVATARS) et
planche_tenue.luau (Board.ORDER, Board.ASPECT) : la planche suit les outils
sans qu'on les recopie.

    python3 tools/tenues/planche_superposee.py <captures> <tenue> [--sortie DIR] [--date AAAA-MM-JJ] [--commit SHA] [--titre TEXTE] [--vues face,profil,dos]

Une combinaison (21/12, DEC-063 : plusieurs articles portés ensemble,
NDOutfitBodies.board({items=…})) se monte de la même façon ; la planche liste
alors ses couches, de la peau vers l'extérieur, d'après planche.json.
"""
import argparse
import datetime
import json
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(os.path.dirname(HERE))
BODIES = os.path.join(GAME, "tools", "outfitcheck", "outfit_bodies.luau")
CLIENT = os.path.join(HERE, "planche_tenue.luau")
OUT = os.path.join(GAME, "docs", "reports", "tenues")
FONTS = ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/Library/Fonts/Arial Bold.ttf",
         "/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]
INK, PAPER, SOFT, EMPTY = (26, 24, 30), (244, 240, 230), (110, 104, 96), (206, 200, 190)
CELL_H = 420
GAP = 10
LEFT = 170
VIEW_NAMES = {"face": "FACE", "profil": "PROFIL", "coup": "COUP DE PIED", "dos": "DOS"}


def font(size):
    for path in FONTS:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except OSError:
                pass
    return ImageFont.load_default()


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def board_bodies(src=None):
    """[(key, label)] of Bodies.BOARD, in its order, labels from Bodies.AVATARS."""
    src = src if src is not None else read(BODIES)
    m = re.search(r"Bodies\.BOARD=\{([^}]*)\}", src)
    if not m:
        raise ValueError("Bodies.BOARD introuvable dans outfit_bodies.luau")
    keys = re.findall(r'"([^"]+)"', m.group(1))
    labels = dict(re.findall(r'\{key="([^"]+)",label="([^"]+)"', src))
    return [(k, labels.get(k, k.upper())) for k in keys]


def board_views(src=None):
    """(views in Board.ORDER, Board.ASPECT, {view: pose text}) from planche_tenue.luau."""
    src = src if src is not None else read(CLIENT)
    m = re.search(r"Board\.ORDER=\{([^}]*)\}", src)
    views = re.findall(r'"([^"]+)"', m.group(1)) if m else ["face", "profil", "coup"]
    a = re.search(r"Board\.ASPECT=([0-9.]+)/([0-9.]+)", src)
    aspect = float(a.group(1)) / float(a.group(2)) if a else 0.75
    poses = {}
    for view, clip, t in re.findall(r'(\w+)=\{dir=Vector3\.new\([^)]*\),pose=\{"([^"]+)",([0-9.]+)\}', src):
        seconds = f"{float(t):.3f}".replace(".", ",")
        poses[view] = f"{clip} à {seconds} s"
    return views, aspect, poses


def centre(img, aspect):
    """The centre of `img` at proportion `aspect` (width / height), as big as it fits."""
    w, h = img.size
    if w / h > aspect:
        cw = round(h * aspect)
        x = (w - cw) // 2
        return img.crop((x, 0, x + cw, h))
    ch = round(w / aspect)
    y = (h - ch) // 2
    return img.crop((0, y, w, y + ch))


def capture(folder, key, view):
    for ext in (".jpg", ".jpeg", ".png"):
        path = os.path.join(folder, f"{key}_{view}{ext}")
        if os.path.exists(path):
            return path
    return None


def notes(folder):
    """(bodies worn, why a body is missing, the garments in layer order) from planche.json."""
    path = os.path.join(folder, "planche.json")
    if not os.path.exists(path):
        return {}, {}, []
    data = json.loads(read(path))
    board = data.get("board") or {}
    garments = sorted(board.get("garments") or [], key=lambda g: (g.get("order") or 0, g.get("name") or ""))
    return board.get("bodies") or {}, board.get("missing") or {}, garments


def layers(garments):
    """The layers of a combination, inner first: « SeriesPants (Pants, 3) · … »."""
    out = []
    for g in garments:
        bits = [g.get("type") or "?"]
        if g.get("order") is not None:
            bits.append(str(g["order"]))
        out.append(f"{g.get('name')} ({', '.join(bits)})" + ("" if g.get("ok", True) else " NON CHARGÉ"))
    return " · ".join(out)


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


def build(folder, tenue, date=None, commit=None, title=None, bodies=None, views=None, aspect=None, poses=None):
    """The board image of one outfit (PIL.Image) and the captures missing from it."""
    if bodies is None:
        bodies = board_bodies()
    if views is None or aspect is None or poses is None:
        v, a, p = board_views()
        views = views if views is not None else v
        aspect = aspect if aspect is not None else a
        poses = poses if poses is not None else p
    worn, missing_why, garments = notes(folder)
    cell_w = round(CELL_H * aspect)
    head, label_h, foot = 126, 44, 70
    width = LEFT + len(bodies) * (cell_w + GAP)
    height = head + label_h + len(views) * (CELL_H + GAP) + foot
    sheet = Image.new("RGB", (width, height), PAPER)
    d = ImageDraw.Draw(sheet)
    big, mid, small = font(38), font(22), font(17)
    d.text((24, 18), title or f"TENUE : {tenue}", font=big, fill=INK)
    sub = [date or datetime.date.today().isoformat()]
    if commit:
        sub.append(f"commit {commit[:8]}")
    sub.append("corps de duel (AvatarBody.rig), vêtements superposés de Roblox (Humanoid:AddAccessory)")
    sub.append("plein soleil : le réglage « Midi » de F7")
    d.text((24, 70), " · ".join(sub), font=small, fill=SOFT)
    if garments:
        d.text((24, 94), "couches, de la peau vers l'extérieur : " + layers(garments), font=small, fill=INK)
    absent = []
    for c, (key, label) in enumerate(bodies):
        x = LEFT + c * (cell_w + GAP)
        info = worn.get(key) or {}
        name = label if not info else f"{label} · {info.get('worn', '?')} vêt."
        tw = d.textlength(name, font=small)
        d.text((x + max(0, (cell_w - tw) / 2), head + 12), name, font=small, fill=INK)
    for r, view in enumerate(views):
        y = head + label_h + r * (CELL_H + GAP)
        vname = VIEW_NAMES.get(view, view.upper())
        names = wrap(d, vname, mid, LEFT - 30)
        for i, line in enumerate(names):
            d.text((20, y + CELL_H / 2 - 30 + i * 28), line, font=mid, fill=INK)
        pose = poses.get(view, "repos")
        top = y + CELL_H / 2 + 2 + (len(names) - 1) * 28
        for i, line in enumerate(wrap(d, pose, small, LEFT - 30)):
            d.text((20, top + i * 20), line, font=small, fill=SOFT)
        for c, (key, _label) in enumerate(bodies):
            x = LEFT + c * (cell_w + GAP)
            path = capture(folder, key, view)
            if path:
                with Image.open(path) as img:
                    cell = centre(img.convert("RGB"), aspect).resize((cell_w, CELL_H), Image.LANCZOS)
                sheet.paste(cell, (x, y))
            else:
                absent.append(f"{key}_{view}")
                d.rectangle((x, y, x + cell_w - 1, y + CELL_H - 1), fill=EMPTY)
                why = missing_why.get(key) or "pas de capture"
                lines = ["PAS D'IMAGE"] + wrap(d, why, small, cell_w - 30)
                for i, line in enumerate(lines):
                    tw = d.textlength(line, font=small)
                    d.text((x + (cell_w - tw) / 2, y + CELL_H / 2 - 20 + i * 22), line, font=small, fill=SOFT)
    foot_text = ("À regarder : de la peau entre deux pièces d'un même vêtement, une pièce qui dépasse ou flotte, "
                 "un bas de veste ou une ceinture qui se lit comme une jupe, une manche qui ne suit pas le bras.")
    for i, line in enumerate(wrap(d, foot_text, small, width - 48)):
        d.text((24, height - foot + 14 + i * 22), line, font=small, fill=SOFT)
    return sheet, absent


def slug(text):
    text = re.sub(r"[^A-Za-z0-9_-]+", "_", text.strip())
    return text.strip("_") or "tenue"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("captures")
    ap.add_argument("tenue")
    ap.add_argument("--sortie", default=OUT)
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    ap.add_argument("--commit")
    ap.add_argument("--titre")
    ap.add_argument("--vues", help="les vues, dans l'ordre (ex. face,profil,dos) ; sinon Board.ORDER")
    a = ap.parse_args(argv)
    views = a.vues.split(",") if a.vues else None
    if views:
        _v, aspect, poses = board_views()
        sheet, absent = build(a.captures, a.tenue, a.date, a.commit, a.titre, views=views, aspect=aspect, poses=poses)
    else:
        sheet, absent = build(a.captures, a.tenue, a.date, a.commit, a.titre)
    os.makedirs(a.sortie, exist_ok=True)
    out = os.path.join(a.sortie, f"{slug(a.tenue)}_{a.date}.jpg")
    sheet.save(out, quality=88)
    print(out)
    if absent:
        print("sans image : " + ", ".join(absent))
    return 0


if __name__ == "__main__":
    sys.exit(main())
