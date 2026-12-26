"""The jutsu of the eight kits, gathered and let go with the whole body (26/12, DEV; François, 25/12, 22 h 28: « vois les animes en
l'air, tout ce qui peut intervenir dans un duel »): the seals, the breath, the arms, the feet, at the server's own times.

    lune run tools/syphodev/blow_times.luau TIMES.json         the stances (as for p9 to p12)
    lune run tools/syphodev/jutsu_times.luau JUTSU.json        how long each jutsu is woven, leaves him, and is over
    python3 tools/blender/p13_jutsu.py OUT_DIR TIMES.json JUTSU.json [--quick] [--write] [--quiet] [kit ...]
      OUT_DIR/ninja_jutsu.blend   one Action a clip ("Lion.FireBloom.Channel", ".Release", ".Recover")
      --write                     src/Client/AuthoredJutsu50.luau (50b ...), read back from Blender; always the eight kits
    python3 tools/blender/p13_jutsu.py OUT_DIR TIMES.json JUTSU.json --from FILE.blend --write      a file reworked by hand

A jutsu is one movement from the stance to the stance, cut where the engine changes clips: the weaving (Channel, played over the
time the server gives it), what leaves him (Release), the way back (Recover). The poses: p13_poses.py.
"""
import copy
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import warnings  # noqa: E402

warnings.filterwarnings("ignore", category=DeprecationWarning)
import p8_flips as F  # noqa: E402
import p9_strings as S  # noqa: E402
import p11_air as AIR11  # noqa: E402
from p12_poses import G  # noqa: E402
from p13_poses import BLOWS, JUTSU  # noqa: E402
from p9_poses import hand, held, limb, on  # noqa: E402

FPS = S.FPS
TIMES = {"Rasengan": {"startup": .1, "active": .12, "recovery": .48}}      # a variant of the dash with a clock of its own (VelmoraMotionEngine)
HIT_EVERY = .15                                   # seconds between two of the sixty-four palms (Server/Techniques)


def flurry(n):
    """The palms, one after the other, each out as the server counts it: the shoulders turn with them, high, low, high."""
    out = []; HEIGHT = (1.15, .55, 1.4, .8, .35, 1.25, .7, 1.1, .95)
    for i in range(n + 1):
        right, y = i % 2 == 0, HEIGHT[i % len(HEIGHT)]; s = 1 if right else -1; low = max(0, 1.0 - y)
        go = hand(-.05 * s, y, -3.7, 88, 6, 0, 2); wait = held(.95 * s, -.2, -.35, 14, 26, 0, 122)
        out.append(G((34 * s, 8 + 12 * low, 0, .75 + .4 * low, -.62), (12 * s, 6), (-40 * s, -10), on(.55, .7, -28 + 10 * s, -20), on(-.4, -1.35, 12), *((go, wait) if right else (wait, go))))
    return out


def spin(turns, start):
    """Right round on one foot behind his forearms, lower and lower; they open as he comes out of it."""
    out = []; n = int(turns * 4)
    for i in range(n + 1):
        a = start + 360.0 * turns * i / n; k = i / n
        arm = [limb(66, 44, 0, 20)] * 2 if i == n else [held(.5, .5 - .1 * k, -1.0, 66, 20, -10, 112), held(-.5, .4 - .1 * k, -1.0, 62, 20, 10, 112)]
        out.append(G((a, 6, 0, .5 + .4 * k, 0), (-14 + 20 * k, 4), (30 - 24 * k, -4), limb(24, 22, 0, 60 - 20 * k, -10) if 0 < i < n else on(.45, .4, a - 10), on(-.2, -.3, a - 4, -8), *arm))
    return out


LATE = .05                                        # the end of the gesture: this long after the jutsu has left him
SLOW = 1.9                                        # when there is time, the gathering is this much slower than a joint can go
HOLD = .55                                        # what time is left over: this much of it at the end of the gathering, the rest on the seals


def needs(A, B, push=1.5):
    """Seconds from one pose to the next: at rest at both ends (1.5), or thrown through (less)."""
    return push * S.apart(A, B) / S.FAST / FPS


def timed(kit, name, t, base):
    """[(seconds, body, spec)] of a jutsu: each pose as soon as it can be there, what is left over held on the gathering; and the
    least time it can be woven in."""
    B = JUTSU[kit][name]; c, a, r = t["channel"], t["active"], t["recovery"]; far = []

    def of(poses, tag):
        P = AIR11.aimed({tag + "%02d" % i: p for i, p in enumerate(poses)}, name, S.G[kit]); out = []
        for p in P.values():
            T, errs, spec = S.solved(S.over(S.G[kit], copy.deepcopy(p))); out.append((T, spec)); far.extend("%s.%s %s%d: %s is %.2f short" % (kit, name, tag, len(out) - 1, l, e) for l, e in errs.items() if e > .12)
        return out
    weave = of([p for _, p in B["weave"]], "w")
    if "flurry" in B:
        a = B["flurry"] * HIT_EVERY + .1; when = [LATE + i * HIT_EVERY for i in range(B["flurry"] + 1)]; leave = of(flurry(B["flurry"]), "f")
    elif "spin" in B:
        P = spin(B["spin"], -34); when = [LATE + (a - LATE) * i / (len(P) - 1) for i in range(len(P))]; leave = of(P, "s")
    else:
        when = [max(LATE, u * a) for u, _ in B["leave"]]; leave = of([p for _, p in B["leave"]], "l")
    after = of([p for _, p in B["after"]], "a")
    # the weaving
    chain = [base] + weave; steps = [needs(A_[0], B_[0]) for A_, B_ in zip(chain, chain[1:])]; stroke = needs(weave[-1][0], leave[0][0], 1.5) if when[0] <= LATE + .01 else 0
    if B.get("hold"):                             # he may hold it: the weaving ends on the gathering itself, and the whole stroke comes after
        when[0], stroke = max(when[0], stroke), 0
    least = sum(steps) + stroke - (LATE if stroke else 0); left = c - least; k = 1.0 if left >= 0 else c / least; keys, now = [(0.0,) + base], 0.0
    if left > 0:                                  # there is time: he goes there slower, before he holds anything
        k = min(SLOW, 1 + left / sum(steps)); left -= (k - 1) * sum(steps)
    for i, (body, st) in enumerate(zip(weave, steps)):
        now += st * k; keys.append((now,) + body); rest = max(0, left) * (HOLD if i == len(weave) - 1 else (1 - HOLD) / max(1, len(weave) - 1))
        if len(weave) == 1:
            rest = max(0, left)
        if rest > .02:
            now += rest; keys.append((now,) + body)
    now = c
    for w, body in zip(when, leave):
        now = max(c + w, keys[-1][0] + 1 / FPS); keys.append((now,) + body)
    for (u, _), body in zip(B["after"], after):
        now = max(c + a + u * (r + .1), keys[-1][0] + needs(keys[-1][1], body[0]) * .8); keys.append((now,) + body)
    end = max(c + a + r + .12, keys[-1][0] + needs(keys[-1][1], base[0]) * .9); keys += [(end,) + base, (end + .2,) + base]
    return keys, c, a, end - c - a, least, far


HELD, STEPS = 32, 8                               # images of a held jutsu, once round; and how many small moves are in it


def holding(kit, name, base):
    """A jutsu held longer than it takes to weave: he stays at the end of the gathering, and it shakes him a little. It loops."""
    last = JUTSU[kit][name]["weave"][-1][1]; bodies = []
    for i in range(STEPS):
        p = copy.deepcopy(last); odd = i % 2; p["root"]["sink"] += .07 * odd; p["root"]["pitch"] = p["root"].get("pitch", 0) + 1.2 * odd
        p.setdefault("Waist", {}); p["Waist"]["turn"] = p["Waist"].get("turn", 0) + (1.4, -.6, .5, -1.4, 1.1, -1.0, -.4, 1.2)[i]; p["Waist"]["pitch"] = p["Waist"].get("pitch", 0) + 1.6 * odd
        bodies.append(S.solved(S.over(S.G[kit], next(iter(AIR11.aimed({"h": p}, name, S.G[kit]).values()))))[0])
    P = bodies * 3 + [bodies[0]]; step = HELD / FPS / STEPS; body = S.moving([(i * step,) + (T, base[1]) for i, T in enumerate(P)])      # (three rounds: the middle one joins itself)
    return [body((HELD + f) / FPS) for f in range(HELD + 1)]


def swift(fr):
    """The fastest joint of a clip: (degrees an image, at which image, which one)."""
    turn = lambda A, B: math.degrees(math.acos(max(-1, min(1, (np.trace(A.T @ B) - 1) / 2))))
    return max(((turn(a[j][1], b[j][1]), i, j) for i, (a, b) in enumerate(zip(fr, fr[1:])) for j in a), default=(0, 0, ""))


def build(times, jutsu, kits=(), only=()):
    built = {}
    for kit in kits or JUTSU:
        base = S.stance(kit, times)
        for name in JUTSU[kit]:
            if only and name not in only:
                continue
            keys, c, a, r, least, far = timed(kit, name, jutsu[kit][name], base); body = S.moving(keys); ch, ac, re = (int(round(x * FPS)) for x in (c, a, r))
            for part, first, n in (("Channel", 0, ch), ("Release", ch, ac), ("Recover", ch + ac, re)):
                n = max(n, 1); fr = [body((first + f) / FPS) for f in range(n + 1)]; built["%s.%s.%s" % (kit, name, part)] = {"length": round(n / FPS, 4), "markers": {"joined": 0.0}, "frames": fr}
            if JUTSU[kit][name].get("hold"):
                built["%s.%s.Hold" % (kit, name)] = {"length": round(HELD / FPS, 4), "markers": {"loop": 0.0}, "frames": holding(kit, name, base)}
            fr = [body(f / FPS) for f in range(ch + ac + re + 1)]; worst = swift(fr)
            print("%-10s %-16s woven in %.2f s, needs %.2f; fastest %3.0f degrees at image %d of %d + %d (%s)%s" % (kit, name, c, least, worst[0], worst[1], ch, ac, worst[2], "  <<<" if worst[0] > S.FAST + 4 else ""))
            for f in far:
                print("      ", f)
        for name, B in BLOWS.get(kit, {}).items():
            if only and name not in only:
                continue
            rest = {k: v for k, v in B.items() if not isinstance(v, dict)}; book = {kit: {name: dict(AIR11.aimed({k: v for k, v in B.items() if isinstance(v, dict)}, name, S.G[kit]), **rest)}}
            when = copy.deepcopy(times[kit]); when["blows"][name] = dict(when["blows"].get(name, when["blows"]["DashAttack"]), **TIMES.get(name, {})); got, far = S.phrase(kit, {kit: when}, (name,), book)
            built.update(got); fr = got[kit + "." + name]["frames"]; worst = swift(fr); print("%-10s %-16s lands at %.2f s; fastest %3.0f degrees at image %d (%s)%s" % (kit, name, when["blows"][name]["startup"], worst[0], worst[1], worst[2], "  <<<" if worst[0] > S.FAST + 6 else ""))
            for f in far:
                print("      ", f)
    return built


FILES = ("AuthoredJutsu50", "AuthoredJutsu50b", "AuthoredJutsu50c")      # listed in src/Client/AuthoredJutsu.luau
HEAD = "26/12: the jutsu, gathered and let go with the whole body, tools/blender/p13_jutsu.py (poses: p13_poses.py)"


def main(argv):
    out, times, jutsu = argv[0], json.load(open(argv[1])), json.load(open(argv[2])); os.makedirs(out, exist_ok=True)
    flags = [a for a in argv[3:] if a.startswith("--")]; rest = [a for a in argv[3:] if not a.startswith("--")]; blend = os.path.join(out, "ninja_jutsu.blend")
    if "--from" in flags:
        blend = rest.pop(0)
    else:
        built = build(times, jutsu, rest)
        for c in built.values():
            c["keys"] = [(i / FPS, T) for i, T in enumerate(c["frames"])]
        if "--quick" not in flags:
            F.to_blender(built, blend, "")
    clips = built if "--quick" in flags else F.from_blender(blend, "")          # --quick: a draft, without going through Blender
    if "--quiet" not in flags:
        for n, c in clips.items():
            print(F.measure(n, c))
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
