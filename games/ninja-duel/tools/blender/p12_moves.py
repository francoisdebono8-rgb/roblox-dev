"""Everything else a duel is made of (25/12, DEV; François, 22 h 28: « après, vois les animes en l'air, tout ce qui peut
intervenir dans un duel »): the heavies, the blow that sends up, the one at the legs, the one from the side, the knee, the dash,
the hold and the throws, on the system of the strings (p9_strings.py) and with their answers (p10_answers.py).

    lune run tools/syphodev/blow_times.luau TIMES.json
    python3 tools/blender/p12_moves.py OUT_DIR TIMES.json [--quick] [--write] [--quiet] [kit ...]
      OUT_DIR/ninja_moves.blend   one Action a blow ("Lion.Heavy", "Taken.Lion.Heavy")
      --write                     src/Client/AuthoredJutsu49.luau (49b ...), read back from Blender
    python3 tools/blender/p12_moves.py OUT_DIR TIMES.json --from FILE.blend --write      a file reworked by hand

A blow that comes inside a string leaves from the one before it (AFTER), the others from the stance. Each has its answer
(p12_takes.py): on his feet he steps under it and comes back to his guard; off them, the engine's rise, fall or flight takes
over from where the blow has thrown him (`next`, `free`); held, he stays in it (`held`).
"""
import copy
import hashlib
import json
import math
import os
import pickle
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import warnings  # noqa: E402

warnings.filterwarnings("ignore", category=DeprecationWarning)
import p8_flips as F  # noqa: E402
import p9_strings as S  # noqa: E402
import p10_answers as ANS  # noqa: E402
import p11_air as AIR11  # noqa: E402
import syph_author as SA  # noqa: E402
from p9_poses import PHRASE  # noqa: E402
from p10_poses import BASE  # noqa: E402
from p12_poses import MOVE  # noqa: E402
from p12_takes import KEPT, LED, TAKES  # noqa: E402

FPS = S.FPS
ONE, TWO = ("Light1",), ("Light1", "Light2")      # what comes before, in the string
AFTER = {**{n: ONE for n in ("KneeStrike", "CounterPalm", "Headbutt")}, "SandFist": TWO,
         **{n: TWO for n in ("LionKick", "LeafRising", "SandPillar", "UzumakiKick", "Launcher", "Sweep", "LeafHurricane", "SandLowWave", "Tackle", "VaultKick", "LeafWhirlwind", "AngleStep", "FeintStep", "CircleStep", "SandGlide", "MirrorClone")}}


def hinted(kit):
    """The kit's poses, each limb sent to its spot the way that gets there (p11_air.aimed)."""
    out = {}
    for name, book in MOVE[kit].items():
        rest = {k: v for k, v in book.items() if not isinstance(v, dict)}; out[name] = dict(AIR11.aimed({k: v for k, v in book.items() if isinstance(v, dict)}, name, S.G[kit]), **rest)
    return out


# ------------------------------------------------------------------ the other one
SNAP, LAND = ANS.SNAP, ANS.LAND
FLIES = ("FlyingKick", "CounterPalm", "SandFist")  # what sends him off for good: the engine's flight (Motion.SENT)
# what touches him (else the hand or the foot its kind and its side say): for him to be against it, not through it
STRIKES = {("Lion", "Heavy"): ("RightFoot",), ("Lion", "LionKick"): ("RightFoot",), ("Lion", "VaultKick"): ("LeftFoot",), ("Lion", "DashAttack"): ("RightFoot",), ("Lion", "FlyingKick"): ("LeftFoot",),
           ("Leaf", "Heavy"): ("RightFoot",), ("Leaf", "LeafRising"): ("RightFoot", "LeftFoot"), ("Leaf", "LeafWhirlwind"): ("RightFoot",), ("Leaf", "KneeStrike"): ("LeftLowerLeg",), ("Leaf", "DashAttack"): ("LeftHand",), ("Leaf", "FlyingKick"): ("LeftFoot",),
           ("Mirage", "Heavy"): ("RightHand",), ("Mirage", "Launcher"): ("RightFoot",), ("Mirage", "FeintStep"): ("RightLowerArm",), ("GentleFist", "Heavy"): ("RightHand",), ("GentleFist", "Launcher"): ("LeftHand",), ("GentleFist", "DashAttack"): ("LeftHand",),
           ("Copycat", "Launcher"): ("RightHand",), ("Copycat", "FeintStep"): ("LeftHand",), ("Copycat", "DashAttack"): ("LeftUpperArm",), ("Legion", "Headbutt"): ("Head",), ("Legion", "HeadDive"): ("Head",)}
LOOSE = ("Sweep", "LeafHurricane", "Tackle", "Grab", "Throw", "ThrowUp", "UzumakiKick", "MirrorClone")      # held, tripped, or struck by another body: he is where the server has him


def taken(kit, name, clip, times):
    """One blow on one body, from his guard: p10_answers' own way of making a string of them, for a string of one."""
    A = TAKES[kit][name]; t = times[kit]["blows"][name]; free = SNAP + t["stun"] - t["stop"]; gone = bool(A.get("reel", A["hit"]).get("air")); ANS.TIMES.update(times)
    if name == "Grab":                            # held: he strains against it, no more than that
        H = ANS.pose(kit, name, "hit")[0]; base = ANS.pose(kit, None, None)[0]; K = [(0.0, ANS.middle(base, H, .5)), (.04, H, "in")]
        for i, (turn, pitch, neck) in enumerate(((5, -3, 10), (-6, 2, -12), (4, -2, 8), (-3, 1, -6), (0, 0, 0))):
            q = copy.deepcopy(A["hit"]); q["root"]["turn"] += turn; q["root"]["pitch"] += pitch; q["Neck"]["turn"] += neck; K.append((.16 + .16 * i, S.solved(dict(copy.deepcopy(BASE), **q))[0]))
        feet = {"RL": ANS.Foot(BASE["RL"]["foot"], BASE["RL"]["yaw"], BASE["RL"]["toe"]), "LL": ANS.Foot(BASE["LL"]["foot"], BASE["LL"]["yaw"], 0.0)}; fr = ANS.mover(K, feet, [(0.0, .04)] if gone else [], [(0.0, 0.0)]) if gone else standing(K, feet)
        n = int(round(.8 * FPS)); return {"length": round(n / FPS, 4), "markers": {"hit": .04, "contact": .04, "held": .04}, "frames": [fr(f / FPS) for f in range(n + 1)]}
    ANS.STRIKER.update(STRIKES); nxt = None if gone else max(SNAP + .2, free - .12); was = ANS.clocks; ANS.clocks = lambda *_: {name: (nxt, free)}
    try:
        keys, feet, off, where, at_, base = ANS.received(kit, times, [name], {} if name in LOOSE or kit in ANS.FAR else {kit + "." + name: clip})
    finally:
        ANS.clocks = was
    if A["hit"].get("air"):                       # (off his feet as it lands, not once the screen lets go)
        off = [(.0, LAND)]
    body = ANS.mover(keys, feet, off, where)
    if gone:
        way = keys[-3][0] - SNAP if len(keys) > 3 else .13; n = int(round(.6 * FPS)); marks = {"hit": SNAP, "contact": SNAP, "recover": round(SNAP + .14, 4)}
        if name not in FLIES:
            marks.update(next=round(SNAP + .15, 4), free=round(SNAP + .38, 4))
        return {"length": round(n / FPS, 4), "markers": marks, "frames": [body(f / FPS) for f in range(n + 1)]}
    n = int(math.ceil(max(free, nxt + .12) * FPS)); here = body(nxt); fr = []
    for f in range(n + 1):
        x = f / FPS
        if x <= nxt:
            fr.append(body(x)); continue
        u = (x - nxt) / (n / FPS - nxt); u = u * u * (3 - 2 * u); T = ANS.middle(here, base, u)
        for limb, side in (("RL", 1), ("LL", -1)):
            foot = BASE[limb]; a, k, up, toe = feet[limb].at(nxt); spot = a - np.array([0, ANS.carried(nxt)])
            for j, R in zip(SA.LIMB[limb][:3], ANS.leg(T, side, spot + (np.array(foot["foot"]) - spot) * u, k + (math.radians(foot["yaw"]) - k) * u, 0, toe)):
                T[j] = (T[j][0], R)
        fr.append(T)
    return {"length": round(n / FPS, 4), "markers": {"hit": SNAP, "next": round(nxt, 4), "free": round(free, 4)}, "frames": fr}


HOLDS = 2.8                                       # studs from the one who holds him (Server/Brawler, the hold)


def let_go(kit, name, times):
    """Thrown: he starts from where he was being held up (`led`), the screen stops on it, and he is gone."""
    hit, reel = (ANS.pose(kit, name, q)[0] for q in ("hit", "reel")); way = .13; K = [(0.0, hit), (SNAP, ANS.middle(hit, reel, .05)), (SNAP + way, ANS.reached(hit, reel, ANS.FAST * way * FPS * .62)), (.6, ANS.reached(hit, reel, ANS.FAST * way * FPS * .62))]
    body = ANS.mover(K, planted(), [(-1.0, -.9)], [(0.0, 0.0)]); n = int(round(.6 * FPS))
    return {"length": round(n / FPS, 4), "markers": {"hit": SNAP, "contact": SNAP, "recover": round(SNAP + .14, 4), "next": round(SNAP + .15, 4), "free": round(SNAP + .38, 4)}, "frames": [body(f / FPS) for f in range(n + 1)]}


def planted():
    return {"RL": ANS.Foot(BASE["RL"]["foot"], BASE["RL"]["yaw"], BASE["RL"]["toe"]), "LL": ANS.Foot(BASE["LL"]["foot"], BASE["LL"]["yaw"], 0.0)}


def led(kit, name, clip, book):
    """What the one who holds him does with him while he winds the throw up, on that one's clock: from the hold to where he lets him go
    (p12_takes.LED). `round`: he is swung about him as he turns, once."""
    L, S_ = LED[kit].get(name, {}), clip["markers"]["contact"]; last = int(round(S_ * FPS)); K = [(0.0, ANS.pose(kit, "Grab", "hit")[0])]; air = [bool(TAKES[kit]["Grab"]["hit"].get("air"))]; his = S.poses(kit, name, None, book)
    for part in ("wind", "hold"):
        if part in L:                             # (when the other one is in that part of it)
            f = int(np.argmin([S.apart(his[part][0], T) for T in clip["frames"][:last]])); K.append((max(K[-1][0] + 2 / FPS, min(f / FPS, S_ - 3 / FPS)), S.solved(dict(copy.deepcopy(BASE), **copy.deepcopy(L[part])))[0])); air.append(bool(L[part].get("air")))
    K.append((S_, ANS.pose(kit, name, "hit")[0])); i = (air + [True]).index(True); body = standing(K, planted(), [(-1.0, -.9)] if i == 0 else [(K[i - 1][0], K[i][0])]); fr = [body(min(f / FPS, S_)) for f in range(last + 2)]
    if L.get("round"):
        yaw = np.unwrap([math.atan2(R[0, 2], R[2, 2]) for R in (SA.fk(T)["UpperTorso"][0] for T in clip["frames"][:last + 2])]); D = np.array([0, 0, HOLDS])
        for T, y in zip(fr, yaw):
            a = 2 * math.pi * min(1.0, max(0.0, (y - yaw[0]) / (yaw[last] - yaw[0]))); R = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]); q, B = T["Root"]; T["Root"] = (R @ (q + D) - D, R @ B)
    return {"length": round((last + 1) / FPS, 4), "markers": {"contact": round(S_, 4)}, "frames": fr}


def guarded(kit, name, clip, times):
    """The same blow on his guard (p10_answers.kept), where this one lands; a blow another body strikes finds it where he holds it."""
    ANS.TIMES.update(times); ANS.STRIKER.update(STRIKES); ANS.KEPT[kit][name] = KEPT[kit][name]; was = ANS.blows_of, ANS.on_it
    ANS.blows_of = lambda *_: {kit + "." + name: clip}
    if name in LOOSE:
        ANS.on_it = lambda *_: None
    try:
        return ANS.kept(kit, name)
    finally:
        ANS.blows_of, ANS.on_it = was


def standing(K, feet, off=()):
    """A body moved through its keys, its feet where they are (nothing carries it)."""
    was = ANS.carried; go = ANS.mover(K, feet, list(off), [(0.0, 0.0)])

    def at(t):
        ANS.carried = lambda r: 0.0
        try:
            return go(t)
        finally:
            ANS.carried = was
    return at


def build(times, kits=(), only=()):
    """Every clip of the kits asked for; a kit nothing has changed for is read back (two minutes each)."""
    built = {}; code = b"".join(open(os.path.join(HERE, f), "rb").read() for f in ("p9_strings.py", "p10_answers.py", "p10_poses.py", "p11_air.py", "syph_author.py", "p12_moves.py")).split(b"\nFILES = tuple")[0]
    for kit in kits or MOVE:
        said = repr((MOVE[kit], TAKES[kit], LED[kit], KEPT[kit], PHRASE[kit])).encode() + json.dumps(times[kit], sort_keys=True).encode(); path = os.path.join(tempfile.gettempdir(), "nd_moves_%s_%s.pkl" % (kit, hashlib.sha1(code + said).hexdigest()[:16]))
        if os.path.exists(path):
            built.update({n: c for n, c in pickle.load(open(path, "rb")).items() if not only or n.split(".")[-1] in only}); continue
        before = set(built)
        book = {kit: {**PHRASE[kit], **hinted(kit)}}; far = []; ANS.ANSWER[kit].update(TAKES[kit])
        for name in MOVE[kit]:
            if only and name not in only:
                continue
            got, more = S.phrase(kit, times, AFTER.get(name, ()) + (name,), book); clip = built[kit + "." + name] = got[kit + "." + name]; built["Taken.%s.%s" % (kit, name)] = taken(kit, name, clip, times)
            if name in ("Throw", "ThrowUp"):
                built["Taken.%s.%s" % (kit, name)] = let_go(kit, name, times); built["Taken.%s.%s.Led" % (kit, name)] = led(kit, name, clip, book)
            if name in KEPT[kit]:
                built["Kept.%s.%s" % (kit, name)] = guarded(kit, name, clip, times)
            far += [m for m in more if m.split(".")[1].split(" ")[0] == name]
        for f in sorted(set(far)):
            print("  ", f)
        if not only:
            pickle.dump({n: built[n] for n in built if n not in before}, open(path, "wb"))
    return built


FILES = tuple("AuthoredJutsu49" + x for x in ("",) + tuple("bcdefghijklmno"))      # listed in src/Client/AuthoredJutsu.luau
HEAD = "25/12: the heavies, the specials, the dash and the throws, tools/blender/p12_moves.py (poses: p12_poses.py)"


def main(argv):
    out, times = argv[0], json.load(open(argv[1])); os.makedirs(out, exist_ok=True); flags = [a for a in argv[2:] if a.startswith("--")]; rest = [a for a in argv[2:] if not a.startswith("--")]
    blend = os.path.join(out, "ninja_moves.blend")
    if "--from" in flags:
        blend = rest.pop(0)
    else:
        built = build(times, rest)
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
