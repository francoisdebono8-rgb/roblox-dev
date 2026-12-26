"""The air and the ground of the eight kits on film, before and after (tools/blender/p11_air.py, p9_strings.py, p12_moves.py): the same inputs,
recorded twice by tools/syphodev/fight_rows.luau, drawn by p9_film.py. Plain figures of our own; the names are the kits'.

    fight_rows.luau <kit> DIR/<kit>.air.slam.json - 3.4 99 plan:air.slam      (air.drive, air.spike, jump.heavy ...)
                    <kit> DIR/<kit>.t.json - 2.6 99                           the string on the ground
                    <kit> DIR/<kit>.grab.json - 2.4 99 plan:grab              the hold and the throw (heavy, launcher, low, side, knee; cast.1 to cast.4: a jutsu)
    python3 tools/blender/p11_film.py OUT.mp4 BEFORE_DIR AFTER_DIR [--only end,route,ground,hold,special,jutsu,rise,throw] [kit ...]

Each scene at its real speed from the player's own lens, then slowly. Both recordings are cut on their own blow: they may not
come at the same time in the two.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import p9_film as P9  # noqa: E402
from p10_film import KIT  # noqa: E402

RATE, W, H, SLOW = P9.RATE, P9.W, P9.H, P9.SLOW
# (what it is called on screen, the recordings, the blow it is cut on, frames before and after it: at its real speed, slowly)
SCENES = {
    "end": ("LA FIN EN L’AIR", ["Leaf.air.slam", "Leaf.air.finisher"] + [k + ".air.slam" for k in ("Lion", "Flashstep", "Mirage", "GentleFist", "Sand", "Copycat", "Legion")], "Slam", (46, 58), (13, 33)),
    "route": ("UN AUTRE COUP EN L’AIR", ["Leaf.air.drive", "Flashstep.air.drive", "Mirage.air.drive", "GentleFist.air.spike", "Copycat.air.spike", "Flashstep.jump.heavy", "GentleFist.jump.heavy"], None, (22, 26), (13, 17)),
    "ground": ("AU SOL", ["Leaf.t", "Mirage.t", "Copycat.t", "Sand.t"], None, (84, 26), (20, 20)),
    "hold": ("LA PRISE", [k + ".grab" for k in ("Lion", "Leaf", "Flashstep", "Mirage", "GentleFist", "Sand", "Copycat", "Legion")], "Throw", (44, 40), (20, 30)),
    "special": ("LE COUP FORT", ["Lion.side", "Leaf.low", "Flashstep.heavy", "Mirage.heavy", "GentleFist.launcher", "Sand.heavy", "Copycat.low", "Legion.knee"], None, (30, 34), (14, 20)),
    "jutsu": ("LE GESTE", ["Lion.cast.1", "Lion.cast.4", "Mirage.cast.2", "Mirage.cast.3", "GentleFist.cast.1", "GentleFist.cast.2", "Sand.cast.2", "Sand.cast.3", "Copycat.cast.1", "Copycat.cast.3", "Legion.cast.2"], None, (30, 40), (18, 26)),
    "rise": ("SE RELEVER", [k + ".heavy" for k in ("Lion", "Leaf", "Flashstep", "Mirage", "GentleFist", "Copycat", "Legion")], None, (26, 34), (3, 27)),      # (the one who falls: <his kit>.heavy.json, Lion strikes)
    "throw": ("LANCER", [k + ".kunai" for k in ("Lion", "Mirage", "Sand", "Legion")], None, (14, 26), (6, 20)),
}
LONGER = {"Leaf.air.slam": (0, 40), "Leaf.air.finisher": (0, 40)}      # (he goes all the way down with him: more of it, slowly)
TITLE = {"Leaf.air.finisher": "SA FIN SPÉCIALE", "Lion.side": "DE CÔTÉ, SUR LES MAINS", "Leaf.low": "AUX JAMBES", "Copycat.low": "AUX JAMBES", "GentleFist.launcher": "CE QUI FAIT DÉCOLLER", "Legion.knee": "APRÈS UN COUP",
         "Lion.cast.1": "TROIS PETITS FEUX", "Lion.cast.4": "IL POUSSE UNE PORTE", "Mirage.cast.2": "LE DEMI-CERCLE", "Mirage.cast.3": "LE RIDEAU", "GentleFist.cast.1": "LA PAUME", "GentleFist.cast.2": "LES PAUMES", "Sand.cast.2": "LE COUVERCLE",
         "Sand.cast.3": "LE FILET", "Copycat.cast.1": "LA VAGUE", "Copycat.cast.3": "LA CLOCHE", "Legion.cast.2": "LE DISQUE"}
ON = {"Leaf.t": "Light4", "Lion.side": "VaultKick", "Leaf.low": "LeafHurricane", "Copycat.low": "Sweep", "GentleFist.launcher": "Launcher", "Legion.knee": "Headbutt"}


def blow(d, name):
    """The frame of the contact a scene is cut on: the first one of that blow, or the last blow of all; a jutsu, the image it leaves him; a way up, the image it starts; a throw, the one it leaves his hand."""
    if name == "rises":
        return next(i for i, f in enumerate(d["frames"]) if f["a"].get("reaction") == "Wakeup")
    if name == "throws":
        return next(i for i, f in enumerate(d["frames"]) if f["a"].get("mode") == "throw") + 6
    if name == "leaves":
        return next(i for i, f in enumerate(d["frames"]) if f["a"].get("state") == "TechniqueActive" or f["a"].get("move"))
    hits = [h for h in d["hits"] if name is None or h.get("move") == name] or d["hits"]
    return (hits[0] if name else hits[-1])["frame"]


def main(mp4, before, after, *rest):
    rest = list(rest); only = list(SCENES)
    if "--only" in rest:
        i = rest.index("--only"); only = rest[i + 1].split(","); del rest[i:i + 2]
    os.makedirs(os.path.dirname(os.path.abspath(mp4)), exist_ok=True); base = os.path.splitext(mp4)[0]; plan, marks, R = ([], []), [], ({}, {})
    for key in only:
        title, names, on, real, slow = SCENES[key]; on = {"jutsu": "leaves", "rise": "rises", "throw": "throws"}.get(key, on)
        for n in names:
            if rest and n.split(".")[0] not in rest:
                continue
            a = len(plan[0]); m = lambda c, s: int(sum(c) / 60 / s * RATE); more = LONGER.get(n, (0, 0)); slowly = (slow[0] + more[0], slow[1] + more[1])
            for q, d in enumerate((before, after)):
                R[q][n] = json.load(open(os.path.join(d, n + ".json")))
                if key == "rise":                 # (the lens follows the one who gets up)
                    R[q][n]["frames"] = [{"a": x["b"], "b": x["a"]} for x in R[q][n]["frames"]]
                f = blow(R[q][n], ON.get(n, on) if key == "special" else on); g = blow(R[q][n], ON.get(n, on)); last = len(R[q][n]["frames"]) - 2
                plan[q].extend((n, "real", min(last, max(0, f - real[0] + i * 60 / RATE))) for i in range(m(real, 1)))
                plan[q].extend((n, "slow", min(last, max(0, g - slowly[0] + i * 60 / RATE * SLOW))) for i in range(m(slowly, SLOW)))
            marks.append((TITLE.get(n, title), KIT[n.split(".")[0]], a, a + m(real, 1), len(plan[0])))
    S = list(P9.scene(base + ".scene.npz")); c = S[0].mean(1); clear = ~((c[:, 2] > .6) & (c[:, 0] < -8) & (c[:, 0] > -21.8)); S[0], S[1] = S[0][clear], S[1][clear]      # (the lanterns and the trees the slow lens would go through)
    exe = os.path.join(os.path.dirname(os.path.abspath(base)), "film_cpu"); jobs = []
    subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-w", "-o", exe, os.path.join(HERE, "film_cpu.c"), "-lm"], check=True)
    for q in (0, 1):
        raw = "%s.%d.bin" % (base, q); P9.film(R[q], plan[q], raw, S)
        jobs.append(subprocess.Popen("%s %s 0 %d | ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s %dx%d -r %d -i - -c:v libx264 -preset ultrafast -qp 6 -pix_fmt yuv444p %s.%d.mkv" % (exe, raw, len(plan[q]), W, H, RATE, base, q), shell=True))
    assert all(j.wait() == 0 for j in jobs)
    font = next(p for p in ("/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") if os.path.exists(p)); text = []

    def say(t, x, y, size, col, a, b):
        text.append("drawtext=fontfile=%s:text='%s':x=%s:y=%s:fontsize=%d:fontcolor=%s:borderw=3:bordercolor=0x14110f:enable='between(n,%d,%d)'" % (font, t, x, y, size, col, a, b))
    say("AVANT", "24", "18", 34, "0xd8d2c4", 0, 10 ** 6); say("MAINTENANT", "24", str(H + 18), 34, "0xffc94d", 0, 10 ** 6)
    for title, kit, a, b, c in marks:
        say(title, "w-tw-24", "18", 28, "white", a, c - 1); say(kit, "w-tw-24", "54", 26, "0xd8d2c4", a, c - 1); say("au ralenti", "w-tw-24", "88", 24, "0xffc94d", b, c - 1)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", base + ".0.mkv", "-i", base + ".1.mkv", "-filter_complex", "[0][1]vstack=2,drawbox=x=0:y=%d:w=iw:h=4:color=0x14110f:t=fill,%s" % (H - 2, ",".join(text)),
                    "-c:v", "libx264", "-preset", "medium", "-crf", "26", "-pix_fmt", "yuv420p", "-movflags", "+faststart", mp4], check=True)
    for q in (0, 1):
        for x in (".%d.bin", ".%d.mkv"):
            os.remove(base + x % q)
    print(mp4, len(plan[0]), "frames,", round(len(plan[0]) / RATE, 1), "s", [(m[0], m[1], round(m[2] / RATE, 1)) for m in marks])


if __name__ == "__main__":
    main(*sys.argv[1:])
