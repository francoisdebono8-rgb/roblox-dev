"""Le contrôle des pliures (26/12, la méthode unique des tenues : pièces 3D par partie du
corps R15, règles de pliure, et ce contrôle sur toutes les poses de combat).

tools/studio/probes/pliures_client.luau peint en magenta pur les parties que la tenue doit
cacher. Ici : chaque capture -> le nombre de pixels magenta (de la peau vue à travers la
tenue), une image qui les entoure en rouge, et un verdict.

    python3 pliures.py capture1.jpg [capture2.jpg ...] --out dossier [--max 40]

Un pixel compte s'il est proche du magenta (R et B hauts, G bas) : la compression JPEG
et l'anticrénelage le déplacent un peu. Les petits amas isolés (moins de --min pixels)
sont ignorés : un bord de quelques pixels n'est pas une peau visible.
"""
import sys, os, json, argparse
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

def magenta(a):
    r, g, b = a[..., 0].astype(int), a[..., 1].astype(int), a[..., 2].astype(int)
    return (r > 170) & (b > 170) & (g < 110) & (np.abs(r - b) < 80)

def check(path, out, min_px):
    im = Image.open(path).convert("RGB"); a = np.asarray(im)
    m = magenta(a)
    lab, n = ndimage.label(m)
    spots = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        size = int((lab[sl] == i).sum())
        if size >= min_px:
            y0, y1, x0, x1 = sl[0].start, sl[0].stop, sl[1].start, sl[1].stop
            spots.append({"px": size, "box": [x0, y0, x1, y1]})
    total = sum(s["px"] for s in spots)
    d = ImageDraw.Draw(im)
    for s in spots:
        x0, y0, x1, y1 = s["box"]; d.rectangle([x0 - 6, y0 - 6, x1 + 6, y1 + 6], outline=(255, 30, 30), width=4)
    name = os.path.splitext(os.path.basename(path))[0]
    im.save(os.path.join(out, name + "_pliures.jpg"), quality=85)
    return {"capture": name, "skin_px": total, "spots": spots}

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("captures", nargs="+"); ap.add_argument("--out", default=".")
    ap.add_argument("--min", type=int, default=30); ap.add_argument("--max", type=int, default=40,
        help="peau visible tolérée par capture, en pixels (au-delà : NON)")
    a = ap.parse_args(); os.makedirs(a.out, exist_ok=True)
    rows = [check(p, a.out, a.min) for p in a.captures]
    for r in rows: r["ok"] = r["skin_px"] <= a.max
    json.dump(rows, open(os.path.join(a.out, "pliures.json"), "w"), indent=1)
    for r in rows: print(("OK " if r["ok"] else "NON"), r["capture"], r["skin_px"], "px", len(r["spots"]), "taches")
    print("VERDICT", "OK" if all(r["ok"] for r in rows) else "NON")
