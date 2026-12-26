"""The strings on film, before and after, on a real opponent: what tools/syphodev/fight_rows.luau recorded (the server's own
fight, both bodies drawn by the game's pose engine), drawn on the processor alone (film_cpu.c).

    lune run tools/syphodev/fight_rows.luau Lion NEW/Lion.json          (one file a kit; the same from the sources of before)
    python3 tools/blender/p9_film.py OUT.mp4 OLD_DIR NEW_DIR [kit ...]

Each kit: the string at its real speed from the player's own lens (behind his right shoulder, Client/Camera), before above and
after below, then slowly from the side.
"""
import json
import math
import os
import struct
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import warnings; warnings.filterwarnings("ignore", category=DeprecationWarning)  # noqa: E402,E702
import p8_film as P8  # noqa: E402
import p8_flips as F  # noqa: E402
import syph_author as SA  # noqa: E402

RATE, W, H, SS, SLOW = 30, 720, 540, 2, .33
NAMES = {"Lion": "THE AVENGER", "Leaf": "THE HARD WORKER", "Flashstep": "THE YELLOW FLASH", "Mirage": "THE PERFECT BROTHER", "GentleFist": "THE FATED GENIUS",
         "Sand": "THE UNTOUCHABLE", "Copycat": "THE COPYCAT", "Legion": "THE LOUDMOUTH"}
OTHER = {"UpperTorso": (.30, .16, .10), "UpperArm": (.30, .16, .10), "LowerTorso": (.10, .07, .06), "UpperLeg": (.10, .07, .06), "LowerLeg": (.42, .36, .28), "Band": (.35, .05, .04), "Hair": (.45, .44, .42), "Belt": (.12, .12, .13), "Collar": (.5, .4, .28)}


def scene(cache):
    """The street's triangles, and the body's, each in the space of its limb. Blender is asked once."""
    if os.path.exists(cache):
        z = np.load(cache, allow_pickle=True); return z["street"], z["paint"], z["body"], z["skin"], list(z["part"]), list(z["name"]), z["sun"]
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); rig = F.body(bpy); P8.street(bpy); bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); rest = SA.fk({})
    street, paint, body, skin, part, name = [], [], [], [], [], []
    for o in bpy.context.scene.objects:
        if o.type != "MESH":
            continue
        ev = o.evaluated_get(dg); me = ev.to_mesh(); me.calc_loop_triangles(); v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v)
        t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get("vertices", t); M = np.array(ev.matrix_world, np.float32); tri = (v.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3])[t.reshape(-1, 3)]
        m = o.active_material; col = m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value[:3]
        if o.parent == rig:
            p = o.parent_bone; local = tri @ F.TO.astype(np.float32) - rest[p][1].astype(np.float32); body.append(local); skin.append(np.tile(np.array(col, np.float32), (len(tri), 1))); part += [p] * len(tri); name += [m.name] * len(tri)
        else:
            street.append(tri); paint.append(np.tile(np.array([*col, 1.0 if m.name == "Stone" else 0.0], np.float32), (len(tri), 1)))
    sun = np.array(bpy.data.objects["Sun"].matrix_world.to_3x3().col[2]); out = (np.concatenate(street), np.concatenate(paint), np.concatenate(body), np.concatenate(skin), part, name, sun)
    np.savez_compressed(cache, street=out[0], paint=out[1], body=out[2], skin=out[3], part=np.array(part), name=np.array(name), sun=sun); return out


def quat(R):
    return SA.R_to_q(np.array(R, float).reshape(3, 3))


def pose(a, b, u):
    """A recorded body between two of its frames: part -> (R, p) in the world."""
    mix = lambda x, y: (np.array(x[:3], float) * (1 - u) + np.array(y[:3], float) * u, SA.q_to_R(SA.slerp(quat(x[3:]), quat(y[3:]), u)))
    p0, R0 = mix(a["root"], b["root"]); out = {"HumanoidRootPart": (R0, p0)}; idle = [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]
    for j in SA.ORDER:
        k = SA.KEYS[j["name"]] if SA.KEYS[j["name"]] in a["joints"] else j["name"]; t, TR = mix(a["joints"].get(k, idle), b["joints"].get(k, idle)); R0, p0 = out[j["part0"]]
        c0, c1 = np.array(j["c0"]["pos"], float), np.array(j["c1"]["pos"], float); R1 = R0 @ TR; out[j["part1"]] = (R1, p0 + R0 @ (c0 + t) - R1 @ c1)
    return out


def film(rows, plan, raw, S):
    """One film: `plan` [(kit, mode, frame)], the camera eased behind the pair."""
    street, paint, body, skin, part, name, sun = S; parts = sorted(set(part)); idx = {p: np.array([i for i, q in enumerate(part) if q == p]) for p in parts}
    his = skin.copy()
    for i, n in enumerate(name):
        for k, c in OTHER.items():
            if str(n).split(".")[0].endswith(k):
                his[i] = c
    look = None; TO = F.TO.astype(np.float32); eye = None
    with open(raw, "wb") as f:
        f.write(struct.pack("7i3f", W, H, SS, len(street), 2 * len(body), len(plan), 1024, *sun)); f.write(P8.stones()); f.write(paint.tobytes())
        for c in (skin, his):
            f.write(np.concatenate([c, np.full((len(c), 1), 2.0, np.float32)], 1).astype(np.float32).tobytes())
        f.write(street.astype(np.float32).tobytes()); last = None
        for kit, mode, t in plan:
            fr = rows[kit]["frames"]; i = min(int(t), len(fr) - 2); u = min(1.0, t - i); A, B = pose(fr[i]["a"], fr[i + 1]["a"], u), pose(fr[i]["b"], fr[i + 1]["b"], u)
            pa, pb = A["HumanoidRootPart"][1], B["HumanoidRootPart"][1]; way = (pb - pa) * [1, 0, 1]; way = way / np.linalg.norm(way); right = np.cross(way, [0, 1, 0]); mid = pa + way * min(2.6, .5 * np.linalg.norm((pb - pa) * [1, 0, 1]))
            # (one of them is sent to the ground and the other one stays up there: the lens keeps both, a little further away and wider)
            apart = min(18.0, max(0.0, abs(pa[1] - pb[1]) - 2.5)); mid = mid + [0, np.sign(pb[1] - pa[1]) * apart * .5, 0]; far, wide = 1 + apart / 40, 1 + apart / 19
            if mode == "real":
                boom = -way * math.cos(.55) + right * math.sin(.55); e = mid + boom * 12.2 * far + [0, 4.9, 0]; o = mid + np.array([0, .3, 0]); lens = .5 / math.tan(math.radians(23)) / wide
            else:
                boom = right * math.cos(.25) - way * math.sin(.25); e = mid + boom * 13.5 * far + [0, 1.9, 0]; o = mid + np.array([0, -.1, 0]); lens = .5 / math.tan(math.radians(20)) / wide
            if last != (kit, mode):
                look, eye = o, e; last = (kit, mode)
            k = np.array([.3, .3, .3] if mode == "real" else [.14, .3, .14]); look = look + (o - look) * k; eye = eye + (e - eye) * k; d = look - eye; d = d / np.linalg.norm(d); r = np.cross(d, [0, 1, 0]); r = r / np.linalg.norm(r); up = np.cross(r, d)
            f.write(struct.pack("13f", *(F.TO @ eye), *(F.TO @ r), *(F.TO @ up), *(F.TO @ d), lens))
            for X in (A, B):
                out = np.empty_like(body)
                for p in parts:
                    R, c = X[p]; out[idx[p]] = (body[idx[p]] @ R.T.astype(np.float32) + c.astype(np.float32)) @ TO.T
                f.write(out.reshape(-1, 9).astype(np.float32).tobytes())


def main(mp4, old, new, *kits):
    kits = kits or list(NAMES); load = lambda d: {k: json.load(open(os.path.join(d, k + ".json"))) for k in kits}; R = (load(old), load(new)); os.makedirs(os.path.dirname(os.path.abspath(mp4)), exist_ok=True); base = os.path.splitext(os.path.abspath(mp4))[0]
    S = scene(base + ".scene.npz"); plan, marks = ([], []), []
    for k in kits:
        # the two of them start together; each string goes on for as long as it lasts
        a = len(plan[0]); hits = [r[k]["hits"] for r in R]; first = [h[0]["frame"] for h in hits]; long = max(h[-1]["frame"] - f for h, f in zip(hits, first)); lead, tail = 20, 38; n = int((lead + long + tail) / 60 * RATE); m = int((14 + long + 14) / 60 / SLOW * RATE)
        for q in (0, 1):
            plan[q].extend([(k, "real", first[q] - lead + i * 60 / RATE) for i in range(n)] + [(k, "slow", first[q] - 14 + i * 60 / RATE * SLOW) for i in range(m)])
        marks.append((NAMES[k], a, a + n, a + n + m))
    exe = os.path.join(os.path.dirname(base), "film_cpu"); subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-w", "-o", exe, os.path.join(HERE, "film_cpu.c"), "-lm"], check=True); jobs = []
    for q in (0, 1):
        raw = "%s.%d.bin" % (base, q); film(R[q], plan[q], raw, S)
        jobs.append(subprocess.Popen("%s %s 0 %d | ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s %dx%d -r %d -i - -c:v libx264 -preset ultrafast -qp 6 -pix_fmt yuv444p %s.%d.mkv" % (exe, raw, len(plan[q]), W, H, RATE, base, q), shell=True))
    assert all(j.wait() == 0 for j in jobs)
    font = next(p for p in ("/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") if os.path.exists(p)); say = lambda t, x, y, size, col, a, b: "drawtext=fontfile=%s:text='%s':x=%s:y=%s:fontsize=%d:fontcolor=%s:borderw=5:bordercolor=0x14110f:enable='between(n,%d,%d)'" % (font, t.replace("'", "\u2019"), x, y, size, col, a, b)
    texts = [say("AVANT", "24", "18", 34, "0xd8d2c4", 0, 10**6), say("MAINTENANT", "24", str(H + 18), 34, "0xffc94d", 0, 10**6)]
    for t, a, b, c in marks:
        texts += [say(t, "w-tw-24", "18", 34, "white", a, c - 1), say("au ralenti", "w-tw-24", "62", 26, "0xffc94d", b, c - 1)]
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", base + ".0.mkv", "-i", base + ".1.mkv", "-filter_complex", "[0][1]vstack=2,drawbox=x=0:y=%d:w=iw:h=4:color=0x14110f:t=fill,%s" % (H - 2, ",".join(texts)), "-c:v", "libx264", "-preset", "slow", "-crf", "21", "-pix_fmt", "yuv420p", "-movflags", "+faststart", mp4], check=True)
    for q in (0, 1):
        for x in (".%d.bin", ".%d.mkv"):
            os.remove(base + x % q)
    print(mp4, len(plan[0]), "frames,", round(len(plan[0]) / RATE, 1), "s")


if __name__ == "__main__":
    main(*sys.argv[1:])
