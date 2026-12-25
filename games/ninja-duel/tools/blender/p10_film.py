"""The answers to the blows on film, before and after (tools/blender/p10_answers.py): the same fights, recorded twice by
tools/syphodev/fight_rows.luau (the server's own fight, both bodies drawn by the game's pose engine), drawn by p9_film.py.

    fight_rows.luau <kit> DIR/<kit>.t.json - 2.6 99                 taken
                    <kit> DIR/<kit>.guard.json - 1.7 99 guard       on his guard          (.late: 2.6 99 late, a perfect guard)
                    <kit> DIR/<kit>.d1.json GentleFist 1.3 1 dodge:Light1:L               (.m1: - 1.3 1 miss:Light1)
    python3 tools/blender/p10_film.py OUT.mp4 BEFORE_DIR AFTER_DIR [--only t,guard,late,d,m] [kit ...]

Each scene at its real speed from the player's own lens (behind his right shoulder), before above and after below, then slowly.
Plain figures of our own; the names on screen are the kits'.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import p9_film as P9  # noqa: E402

RATE, W, H, SLOW = P9.RATE, P9.W, P9.H, P9.SLOW
KIT = {"Lion": "LION", "Leaf": "LEAF", "Flashstep": "FLASHSTEP", "Mirage": "MIRAGE", "GentleFist": "GENTLE FIST", "Sand": "SAND", "Copycat": "COPYCAT", "Legion": "LEGION"}
SCENES = [("t", "COUPS REÇUS", list(KIT)), ("guard", "SUR LA GARDE", ["Lion", "Leaf", "GentleFist", "Legion"]), ("late", "GARDE PARFAITE", ["Lion", "Leaf"]),
          ("d", "ESQUIVE", ["Leaf.d1", "Flashstep.d2", "Lion.d4", "Legion.d3", "Copycat.d5"]), ("m", "COUP QUI PASSE À CÔTÉ", ["Lion.m1", "Lion.m2", "Leaf.m4"])]


def first(d, who, state):
    return next(i for i, f in enumerate(d["frames"]) if f[who]["state"] == state)


def cuts(what, d):
    """(from, to) of the scene at its real speed, then slowly, and the lens of the slow part."""
    hits = [h["frame"] for h in d["hits"]]
    if what == "t":
        return (hits[0] - 16, hits[-1] + 34), (hits[0] - 7, hits[-1] + 20), "slow"
    if what == "guard":
        return (hits[0] - 18, hits[2] + 26 if len(hits) > 2 else hits[-1] + 26), (hits[0] - 9, hits[0] + 26), "slow"
    if what == "late":
        g = first(d, "b", "Guarding"); return (g - 30, g + 26), (g - 7, g + 24), "slow"
    if what == "d":
        g = first(d, "b", "Dodging"); return (g - 14, g + 30), (g - 6, g + 18), "real"
    g = first(d, "a", "Active"); return (g - 18, g + 28), (g - 9, g + 18), "slow"


def main(mp4, before, after, *rest):
    only = rest[rest.index("--only") + 1].split(",") if "--only" in rest else [s[0] for s in SCENES]; kits = [k for k in rest if k in KIT]; os.makedirs(os.path.dirname(os.path.abspath(mp4)), exist_ok=True); base = os.path.splitext(mp4)[0]
    names = [(what, title, k if "." in k else k + "." + what) for what, title, all_ in SCENES if what in only for k in all_ if not kits or k.split(".")[0] in kits]; R = [{n: json.load(open(os.path.join(d, n + ".json"))) for _, _, n in names} for d in (before, after)]
    plan, marks = [], []
    for what, title, n in names:
        d = R[1][n]; real, slow, lens = cuts(what, d); a = len(plan); m = lambda r, s: int((r[1] - r[0]) / 60 / s * RATE)
        plan += [(n, "real", max(0, real[0]) + i * 60 / RATE) for i in range(m(real, 1))]; b = len(plan); plan += [(n, lens, max(0, slow[0]) + i * 60 / RATE * SLOW) for i in range(m(slow, SLOW))]; marks.append((title, KIT[n.split(".")[0]], a, b, len(plan)))
    S = P9.scene(base + ".scene.npz"); exe = os.path.join(os.path.dirname(os.path.abspath(base)), "film_cpu"); subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-w", "-o", exe, os.path.join(HERE, "film_cpu.c"), "-lm"], check=True); jobs = []
    for q in (0, 1):
        raw = "%s.%d.bin" % (base, q); P9.film(R[q], plan, raw, S)
        jobs.append(subprocess.Popen("%s %s 0 %d | ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s %dx%d -r %d -i - -c:v libx264 -preset ultrafast -qp 6 -pix_fmt yuv444p %s.%d.mkv" % (exe, raw, len(plan), W, H, RATE, base, q), shell=True))
    assert all(j.wait() == 0 for j in jobs)
    font = next(p for p in ("/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") if os.path.exists(p)); text = []

    def say(t, x, y, size, col, a, b):
        text.append("drawtext=fontfile=%s:text='%s':x=%s:y=%s:fontsize=%d:fontcolor=%s:borderw=3:bordercolor=0x14110f:enable='between(n,%d,%d)'" % (font, t, x, y, size, col, a, b))
    say("AVANT", "24", "18", 34, "0xd8d2c4", 0, 10 ** 6); say("MAINTENANT", "24", str(H + 18), 34, "0xffc94d", 0, 10 ** 6)
    for title, kit, a, b, c in marks:
        say(title, "w-tw-24", "18", 30, "white", a, c - 1); say(kit, "w-tw-24", "56", 26, "0xd8d2c4", a, c - 1); say("au ralenti", "w-tw-24", "90", 24, "0xffc94d", b, c - 1)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", base + ".0.mkv", "-i", base + ".1.mkv", "-filter_complex", "[0][1]vstack=2,drawbox=x=0:y=%d:w=iw:h=4:color=0x14110f:t=fill,%s" % (H - 2, ",".join(text)),
                    "-c:v", "libx264", "-preset", "medium", "-crf", "23", "-pix_fmt", "yuv420p", "-movflags", "+faststart", mp4], check=True)
    for q in (0, 1):
        for x in (".%d.bin", ".%d.mkv"):
            os.remove(base + x % q)
    print(mp4, len(plan), "frames,", round(len(plan) / RATE, 1), "s", [(m[0], m[1], round(m[2] / RATE, 1)) for m in marks])


if __name__ == "__main__":
    main(*sys.argv[1:])
