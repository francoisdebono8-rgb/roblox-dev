"""The eight ways up from the floor (p14_poses.RISE), from how each lies there to his own stance, in the time the server gives
him (Shared/Config.Wake): <kit>.Getup when he lies on one side, <kit>.Getup.L on the other.

    lune run tools/syphodev/blow_times.luau TIMES.json && lune run tools/syphodev/lying_pose.luau LYING.json
    python3 tools/blender/p14_rise.py OUT TIMES.json LYING.json WAKE [--write] [--quick] [--quiet]          (from games/ninja-duel)
"""
import copy
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cmu_body as CB  # noqa: E402
import p8_flips as F  # noqa: E402
import p9_strings as S  # noqa: E402
import p11_air as AIR11  # noqa: E402
import syph_author as SA  # noqa: E402
from p13_jutsu import swift  # noqa: E402
from p14_poses import AIR, RISE  # noqa: E402

FPS, JN = S.FPS, S.JN


def lying(pose):
    """The body of a pose of the game: {clip key: a CFrame's twelve numbers}."""
    T = {}
    for j in SA.ORDER:
        m = np.array(pose.get(SA.KEYS[j["name"]], [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]), float); T[j["name"]] = (m[:3] if j["name"] == "Root" else np.zeros(3), m[3:].reshape(3, 3))
    T["_x"] = {l: S.angles_of(T, l, [40, 10, 0, 95, 10, 0]) for l in ("RL", "LL")}                  # (his legs, as the poses say them)
    return T


def rested(fr, kit):
    """Each image put down on the floor by whatever is lowest; off it for the part of the way he jumps. The two ends stay where they are."""
    n = len(fr) - 1; a, b, high = AIR.get(kit, (2, 3, 0)); up = np.array([SA.FLOOR - CB.lowest(T, None) for T in fr]); up[0] = up[-1] = 0
    pad = np.pad(up, 1, mode="edge"); up[1:-1] = (.25 * pad[:-2] + .5 * pad[1:-1] + .25 * pad[2:])[1:-1]            # (which part is lowest changes: no jump of the body for it)
    out = []
    for i, T in enumerate(fr):
        u = i / n; y = up[i] + (high * math.sin(math.pi * (u - a) / (b - a)) if a < u < b else 0); T = dict(T); T["Root"] = (T["Root"][0] + np.array([0, y, 0]), T["Root"][1]); out.append(T)
    return out


def joined(fr, start, over=8):
    """The legs are drawn from their angles, which do not say quite all of how he lies: what is missing is given back, less and less."""
    for j in JN:
        q = SA.R_to_q(start[j][1] @ fr[0][j][1].T); q = q if q[3] >= 0 else -q; a = 2 * math.acos(min(1.0, float(q[3]))); n = np.array(q[:3], float); m = np.linalg.norm(n)
        if a < .004 or m < 1e-6:
            continue
        n = n / m; K = np.array([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]])
        for i in range(over):
            b = a * (1 - i / over); D = np.eye(3) + math.sin(b) * K + (1 - math.cos(b)) * K @ K; fr[i] = dict(fr[i]); fr[i][j] = (fr[i][j][0], D @ fr[i][j][1])
    return fr


def build(times, down, wake, kits=()):
    built = {}
    for kit in kits or RISE:
        base = S.stance(kit, times); P = AIR11.aimed({"r%d" % i: p for i, (_, p) in enumerate(RISE[kit])}, "Getup", S.G[kit])
        bodies = [S.solved(S.over(S.G[kit], copy.deepcopy(p)))[0] for p in P.values()]
        for T in bodies:                          # (no height is written: here, the one the floor gives)
            T["Root"] = (T["Root"][0] + np.array([0, SA.FLOOR - CB.lowest(T, None), 0]), T["Root"][1])
        for side, tag in (("R", ""), ("L", ".L")):
            start = lying(down[kit][side]); keys = [(0.0, start, {})] + [(w * wake, T, {}) for (w, _), T in zip(RISE[kit], bodies)] + [(wake,) + base, (wake + .2,) + base]
            body = S.moving(keys); n = int(round(wake * FPS)); fr = rested(joined([body(min(wake, f / FPS)) for f in range(n + 1)], start), kit); fast = swift(fr)
            built[kit + ".Getup" + tag] = {"length": round(n / FPS, 4), "markers": {"up": round(wake, 4)}, "frames": fr}
            print("%-10s Getup%-2s %d images; fastest %3.0f degrees at image %d (%s)%s" % (kit, tag, n, fast[0], fast[1], fast[2], "  <<<" if fast[0] > S.FAST + 6 else ""))
    return built


FILES = ("AuthoredJutsu51",)                      # listed in src/Client/AuthoredJutsu.luau
HEAD = "26/12: up from the floor, each his own way, tools/blender/p14_rise.py (poses: p14_poses.py)"


def main(argv):
    out, times, down, wake = argv[0], json.load(open(argv[1])), json.load(open(argv[2])), float(argv[3]); os.makedirs(out, exist_ok=True); flags = argv[4:]; blend = os.path.join(out, "ninja_rise.blend")
    built = build(times, down, wake)
    for c in built.values():
        c["keys"] = [(i / FPS, T) for i, T in enumerate(c["frames"])]
    if "--quick" not in flags:
        F.to_blender(built, blend, "")
    clips = built if "--quick" in flags else F.from_blender(blend, "")
    if "--quiet" not in flags:
        for n, c in clips.items():
            print(F.measure(n, c))
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
