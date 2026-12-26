"""A fight in the air, blow by blow (25/12, DEV; François, 22 h 28: « après, vois les animes en l'air, tout ce qui peut
intervenir dans un duel »): the same system as on the ground (p9_strings.py), where nothing holds the feet.

    lune run tools/syphodev/blow_times.luau TIMES.json
    python3 tools/blender/p11_air.py OUT_DIR TIMES.json [--quick] [--write] [kit ...]
      OUT_DIR/ninja_air.blend   one Action a blow ("Lion.Air1"), markers wind / contact / recover (and land: the slam)
      --write                   src/Client/AuthoredJutsu48.luau (48b to 48h), read back from Blender
    python3 tools/blender/p11_air.py OUT_DIR TIMES.json --from FILE.blend --write      a file reworked by hand

A string is not written in advance up there: after the first blow the player picks the next one. Each blow therefore leaves
from where the first one ends (`stay`), is wound up in the time the server gives it, and falls back to a body that falls.
The slam sends the body down and he stays up there (`fall`: his own way of coming down). One kit does not let go of it
(MoveGraphs airCarry): his lasts as long as the way down, the engine holds it on its `land` marker until the floor is there,
and the other one has two answers to it, held (Taken.<kit>.Slam) and on the floor (Taken.<kit>.Crash).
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
import syph_author as SA  # noqa: E402
from p10_answers import LAND, SNAP, inside, middle  # noqa: E402
from p11_poses import AIR, DROP, FALL, TAKEN  # noqa: E402

FPS, LEAD, CARRY, FAST = S.FPS, S.LEAD, S.CARRY, S.FAST
JN = S.JN
BASE = {"root": {}, "Waist": {}, "Neck": {}, "RL": {"swing": 0}, "LL": {"swing": 0}, "RA": {"swing": 0}, "LA": {"swing": 0}}
PARTS = ("push", "rise", "coil", "wind", "hold", "hit", "thru", "stay", "fall", "ride", "land")
FROM = {"Air1": ("Leap", "coil"), "Air2": ("Air1", "stay"), "AirDrive": ("Air1", "stay"), "AirSpike": ("Air1", "stay"), "AirSwitch": ("Air1", "stay"), "Slam": ("Air2", "stay"), "AirFlip": None}
FROM.update({"SlamOver": ("Leap", "coil"), "SlamFist": ("Leap", "coil")})      # (his finishers come right after the leap)
CARRIER = {"SlamOver": "Slam", "SlamFist": "Slam", "LeafHeel": "Slam"}         # what is thrown on another blow's times
JUMP = dict(FALL, root={"turn": -20, "pitch": 6, "lean": 0, "y": 0, "z": 0, "x": 0})      # a jump, on its way up
turned = lambda a, b: math.degrees(math.acos(max(-1, min(1, (np.trace(a.T @ b) - 1) / 2))))
easy = lambda j: .6 if j == "Root" else 1.0       # the hips may turn faster than a limb (AUTHORED_SPEED)


def one(pose):
    return S.solved(S.over(BASE, pose))[::2]


def reach(A, B, C, t1, t2):
    """The pose B as far as a body has time for it, on its way from A (`t1` seconds before) to C (`t2` after): what each joint can
    turn and still be there; what it gave up, in degrees."""
    T = dict(B); lost = 0.0; most1, most2 = FAST * t1 * FPS / 1.4, FAST * t2 * FPS / 1.1
    for j in JN:
        go, D = turned(A[j][1], B[j][1]), B[j][1] @ A[j][1].T
        for k in np.linspace(1, 0, 21):
            R = S.part_of(D, k) @ A[j][1]
            if easy(j) * k * go <= most1 and easy(j) * turned(R, C[j][1]) <= most2:
                break
        else:                                     # no time to wind up: straight on to the blow
            k = 0.0; R = S.part_of(C[j][1] @ A[j][1].T, t1 / (t1 + t2)) @ A[j][1]; lost += max(0, easy(j) * turned(A[j][1], C[j][1]) - most1 - most2) * 4
        T[j] = (A[j][0] + (B[j][0] - A[j][0]) * max(k, .5 if j == "Root" else k), R); lost += (1 - k) * go
    return T, lost


def wound(prev, seq, hit, W):
    """When each pose before the contact is reached (seconds from the entry of the clip; the contact at W), and how far each joint
    goes for all of it to hold in that time."""
    best = None; grid = np.linspace(.12, .8, 18)
    for cut in ([(a,) for a in grid] if len(seq) == 1 else [(a, b) for a in grid for b in grid if b > a + .1]):
        ts = [c * W for c in cut] + [W]; A = prev; out = []; lost = 0.0; was = 0.0
        for i, B in enumerate(seq):
            C = seq[i + 1] if i + 1 < len(seq) else hit; T, l = reach(A, B, C, ts[i] - was, ts[i + 1] - ts[i]); out.append((ts[i], T)); lost += l; was = ts[i]; A = T
        lost += 30 * abs(cut[-1] - .52)           # (all things equal: half of it to wind up, half to strike)
        if best is None or lost < best[0]:
            best = (lost, out)
    return best


def blow(kit, name, times, P, far):
    """One clip: {length, markers, frames}."""
    p = P[name]
    if name == "Leap":
        keys = [(0.0, *p["push"]), (.12, *p["rise"]), (.26, *p["coil"]), (.5, *p["coil"])]; body = S.moving(keys)
        return {"length": .5, "markers": {"coil": .26}, "frames": [body(f / FPS) for f in range(31)]}
    t = times[kit]["blows"][CARRIER.get(name, name)]; St, A, R = t["startup"], t["active"], t["recovery"]; prev = one(JUMP) if FROM[name] is None else P[FROM[name][0]][FROM[name][1]]
    seq = [q for q in ("wind", "hold") if q in p]; lost, ways = wound(prev[0], [p[q][0] for q in seq], p["hit"][0], St - LEAD); lost -= 0
    if lost > 60:
        far.append("%s.%s: %.0f degrees short in %.3f s" % (kit, name, lost, St))
    air = {"air": True}; keys = [(0.0, *prev), (LEAD, *prev)] + [(LEAD + w, T, dict(p[q][1])) for q, (w, T) in zip(seq, ways)]
    keys += [(St, p["hit"][0], dict(p["hit"][1], **{"in": 1.35})), (St + (TIP * .55 if "ride" in p else CARRY), *p["thru"])]; fall = one(FALL); marks = {"wind": round(float(LEAD + ways[0][0]), 4), "contact": round(St, 4), "recover": round(St + A, 4)}
    for k in keys:
        k[1].setdefault("_x", {})
    if "ride" in p:
        land = St + .36; keys += [(St + TIP, *p["ride"]), (land, *p["ride"]), (land + .07, *p["land"]), (land + .16, *p["land"])]; end = land + .16; body = S.moving(keys); guard, g = S.stance(kit, times); up = S.moving([(end, *p["land"]), (end + .3, guard, g)])
        n = math.ceil((end + .3) * FPS); marks["land"] = round(land, 4)
        return {"length": round(n / FPS, 4), "markers": marks, "frames": [body(f / FPS) if f / FPS <= end else up(f / FPS) for f in range(n + 1)]}
    n = math.ceil((St + A + max(R, .26) + .12) * FPS); keys += [(St + max(A * .85, .11), *p["stay"])] + ([(St + A + .2, *p["fall"])] if "fall" in p else []) + [(n / FPS, *p.get("fall", fall))]; body = S.moving(keys)
    return {"length": round(n / FPS, 4), "markers": marks, "frames": [body(f / FPS) for f in range(n + 1)]}


WAYS = {"L": [[s, o, 0, b, 0, 0] for s in (-95, -50, -10, 30, 70, 110, 145) for o in (4, 45, 85) for b in (4, 60)], "A": [[s, o, 0, b] for s in (-90, -40, 10, 60, 110, 160) for o in (5, 50, 90) for b in (4, 60)]}
KEEP = os.path.join(os.environ.get("TMPDIR", "/tmp"), "p11_hints%s.json" % os.environ.get("HINTS", ""))


def aimed(book, name, base=None):
    """The same poses, each limb sent to its spot the way that gets there: a body on its side or upside down has no use for the
    angles a standing one starts from. (What was found is kept from one run to the next.)"""
    known = aimed.known = getattr(aimed, "known", None) or (json.load(open(KEEP)) if os.path.exists(KEEP) else {}); out = {}
    for part, pose in book.items():
        pose = copy.deepcopy(pose); base = base or BASE; sig = json.dumps(pose, sort_keys=True) + ("" if base is BASE else "/on his feet")
        if sig not in known:
            found = {}; _, errs, _ = S.solved(S.over(base, {k: v for k, v in pose.items() if "swung" not in (v if isinstance(v, dict) else {})}))
            for limb, e in errs.items():
                if e > .06 and not (limb.endswith("L") and len(pose.get(limb, {}).get("foot", [])) == 2):
                    best = (e, None)
                    for h in WAYS["L" if limb.endswith("L") else "A"]:
                        q = copy.deepcopy(pose); q[limb]["hint"] = h; e2 = S.solved(S.over(base, q))[1].get(limb, 9) + .0004 * abs(h[1] - 5)
                        if e2 < best[0] - .02:
                            best = (e2, h)
                    if best[1]:
                        found[limb] = best[1]
            known[sig] = found; json.dump(known, open(KEEP, "w"))
        for limb, h in known[sig].items():
            pose[limb]["hint"] = h
        out[part] = pose
    return out


# The slam comes from above: the server puts him ABOVE studs over the other one by the time it lands (Brawler: a.vault). The poses
# are written as seen from the body he comes down on.
ABOVE = 1.6
LOWER = {"wind": .4, "hold": .8, "hit": 1.0, "thru": 1.0, "stay": 1.0, "fall": 1.0}
TIP = .2                                          # he who holds the body: the time the two of them take to tip over (seconds from the contact)
GRIP, DOWN = 1.7, .45                             # and how far ahead he has it (MoveGraphs airCarry); the way down of an ordinary fight, seconds


def lowered(book):
    out = {}
    for part, pose in book.items():
        pose = copy.deepcopy(pose); by = ABOVE * LOWER[part]
        if by:
            pose["root"]["y"] = pose["root"].get("y", 0) - by
            for limb in ("RA", "LA", "RL", "LL"):
                for k in ("hand", "foot"):
                    if len(pose[limb].get(k, [])) == 3:
                        pose[limb][k][1] -= by
        out[part] = pose
    return out


def poses_of(kit, far=None):
    book = {n: aimed(lowered(p) if n == "Slam" and "ride" not in p else p, n) for n, p in AIR[kit].items()}
    return {n: S.poses(kit, n, far, {kit: book}, BASE, PARTS) for n in book}


def build(times, kits=(), only=()):
    built = {}; far = []
    for kit in kits or AIR:
        P = poses_of(kit, far)
        for name in AIR[kit]:
            if (not only or name in only) and (name == "Leap" or CARRIER.get(name, name) in times[kit]["blows"]):
                c = built[kit + "." + name] = blow(kit, name, times, P, far)
                if "ride" in AIR[kit][name]:
                    built.update(kept(kit, name)); continue
                if name in TAKEN[kit]:
                    a = built["Taken.%s.%s" % (kit, name)] = taken(kit, name, c, times)
                    if name == "Slam" and kit in RIDES:      # the project's own finisher lands as the slam it rides on: a heel, from above
                        built["Taken.%s.%s" % (kit, RIDES[kit])] = dict(a, frames=list(a["frames"]), markers=dict(a["markers"]))
        for name in TAKEN[kit]:                    # (a blow of the project's own clip: only its answer is made here)
            if name in CARRIER and name not in AIR[kit] and not only:
                built["Taken.%s.%s" % (kit, name)] = taken(kit, name, None, times)
    if not kits and not only:
        built.update(dropped())
    for f in sorted(set(far)):
        print("  ", f)
    return built


# ------------------------------------------------------------------ the other one
# He hangs an arm's length ahead, a little higher (measured on recorded fights, tools/syphodev/fight_rows.luau plan:air.string);
# under him for the slam.
WHERE = {"Slam": (3.7, -1.6)}
HANDS = {"R": ("RightHand",), "L": ("LeftHand",), "r": ("RightFoot",), "l": ("LeftFoot",), "k": ("LeftLowerLeg",), "K": ("RightLowerLeg",), "e": ("LeftLowerArm",), "E": ("RightLowerArm",), "-": ()}
WITH = {              # what strikes: hands R L, feet r l, knees K k, elbows E e  (Air1 Air2 AirDrive AirSpike AirSwitch Slam)
    "Lion": "r l l r r r", "Leaf": "k r r R l -", "Flashstep": "R R L RL R r", "Mirage": "R R R R R R", "GentleFist": "L R RL R RL RL", "Sand": "- - - - - -", "Copycat": "R L r E R L", "Legion": "R R rl rl r RL"}
FACE = {"Lion": "", "Leaf": "Air2", "Flashstep": "", "Mirage": "Air1 Air2 AirSwitch", "GentleFist": "", "Sand": "", "Copycat": "Air2", "Legion": "Air1 Air2"}      # full face; the others, in the body
ORDER = ("Air1", "Air2", "AirDrive", "AirSpike", "AirSwitch", "Slam")
half = lambda q: np.array(SA.RIG["sizes"][q], float) / 2


def against(kit, name, clip, times, was, T):
    """How far his body has to be from where the pose has it for what strikes to be on him, and not through him: looked for all
    through the blow, back and forth and up and down."""
    parts = [q for c in dict(zip(ORDER, WITH[kit].split())).get(name, "-") for q in HANDS[c]]
    if not parts:
        return np.zeros(3)
    D, dy = WHERE.get(name, (4.1, .35)); turn = np.diag([-1.0, 1.0, -1.0]); fr = clip["frames"]; St = times[kit]["blows"][name]["startup"]; on = ("Head",) if name in FACE[kit].split() else ("Head", "UpperTorso") if name == "AirSpike" or (kit, name) == ("Mirage", "Slam") else ("UpperTorso", "LowerTorso"); seen = []; blade = .8 if kit == "Flashstep" or (kit, name) == ("Copycat", "AirSwitch") else 0
    for r in (0, LAND / 2, LAND):
        W = SA.fk(fr[min(len(fr) - 1, int(round((St + r) * FPS)))]); V = SA.fk(middle(was, T, (r / LAND) ** 1.25)); H = []
        for q in parts:
            R, c, h = turn @ W[q][0], turn @ W[q][1] - np.array([0, dy, D]), half(q)
            if blade and q == "RightHand":
                h = h + np.array([0, 0, blade / 2]); c = c + R @ np.array([0, 0, -blade / 2])
            H.append((R, c, h))
        seen.append((H, V))
    grid = np.array([(0, y, z) for z in np.arange(-.7, .81, .1) for y in (np.arange(-1.2, .61, .15) if name in ("AirSpike", "Slam") else np.arange(-.45, .46, .15))])
    deep = [np.max([inside(R, c, h, V[q][0], V[q][1], half(q), grid) for R, c, h in H for q in on], 0) for H, V in seen]; ever, last = np.max(deep, 0), deep[-1]
    cost = np.maximum(0, .06 - ever) + 1.6 * np.maximum(0, last - .3) + .1 * np.abs(grid[:, 2]) + .14 * np.abs(grid[:, 1]); k = int(np.argmin(cost)); TOUCH[kit + "." + name] = (tuple(np.round(grid[k], 2)), float(ever[k]), float(last[k]))
    return grid[k]


DRIVEN = {"AirSpike": .1, "Slam": .11, "LeafHeel": .11}            # what sends him down: how long to where it throws him; from there on he falls (Fall.Back)
RIDES = {"Lion": "LionBarrage", "Legion": "NarutoRendan"}
TOUCH = {}                                        # what `against` found: the move, how deep the blow goes, how deep it is when the screen stops
HUNG = {"root": {"turn": 0, "pitch": -14, "lean": 0, "y": 0, "z": 0, "x": 0}}


def taken(kit, name, clip, times):
    """How he takes a blow in the air: on him when it lands, thrown when the screen lets go, and where the next one finds him."""
    t = times[kit]["blows"][CARRIER.get(name, name)]; A = TAKEN[kit][name]; hang = one(dict(FALL, **HUNG))[0]; pose = {k: one(v)[0] for k, v in A.items()}; by = against(kit, name, clip, times, hang, pose["hit"])
    put = lambda T, k: dict(T, Root=(T["Root"][0] + by * k, T["Root"][1])); hit, reel = put(pose["hit"], 1), put(pose["reel"], 1); gone = "still" not in A
    nxt = SNAP + t["active"] + (.15 if name != "AirSwitch" else .12) - t["stop"]; free = SNAP + t["stun"] - t["stop"]; way = DRIVEN.get(name, .15) if gone else min(.12, .5 * (nxt - SNAP))
    # (he may be in any pose when it comes: the clip opens on the way to the blow, the engine brings him in from wherever he is)
    K = [(0.0, middle(hang, hit, .6)), (.03, hit, "in"), (SNAP, middle(hit, reel, .06)), (SNAP + way, reel)]; end = max(free, nxt + .14) if not gone else .5
    if gone:
        K += [(SNAP + way + .12, reel), (end, reel)]
    else:
        still = put(pose["still"], .4); K += [(nxt, still), (end, middle(still, hang, .8))]
    ts = [k[0] for k in K]; plain = [(k[0], k[1], {}) for k in K]; Q, P0 = S.quats(plain); fr = []; n = int(math.ceil(end * FPS))
    for f in range(n + 1):
        t_ = min(f / FPS, ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t_, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t_ - ts[i]) / h; T = {}; rush = len(K[i + 1]) > 2
        for j in JN:
            q = SA.slerp(Q[j][i], Q[j][i + 1], u ** 1.25) if rush else S.hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
        T["Root"] = (P0[i] + (P0[i + 1] - P0[i]) * u ** 1.25 if rush else S.hermite(P0, ts, i, u, h), T["Root"][1]); fr.append(T)
    marks = {"hit": SNAP, "contact": SNAP, "recover": round(SNAP + way, 4), **({"next": round(SNAP + way, 4), "free": round(SNAP + way + .14, 4)} if name in DRIVEN else {})} if gone else {"hit": SNAP, "next": round(nxt, 4), "free": round(max(free, nxt + .1), 4)}
    return {"length": round(n / FPS, 4), "markers": marks, "frames": fr}


def kept(kit, hold="Slam"):
    """How he is held and taken down, and what the floor does to him: written for the two of them (p11_poses.TAKEN, `held` and
    `floor`), on the same clock as the one who holds him (his contact + t is this clip's SNAP + t)."""
    if hold not in TAKEN[kit]:                     # (held as in the hold before it)
        hold = "SlamOver"; return {"Taken.%s.SlamFist" % kit: kept(kit, hold)["Taken.%s.SlamOver" % kit]}
    A = {k: one(v)[0] for k, v in TAKEN[kit][hold].items()}; hang = one(dict(FALL, **HUNG))[0]; tip = SNAP + TIP; out = {}
    for name, K, marks in (
            (hold, [(0.0, middle(hang, A["hit"], .6)), (.03, A["hit"], "in"), (SNAP, middle(A["hit"], A["tip"], .05)), (SNAP + TIP * .55, A["tip"]), (tip, A["ride"]), (tip + .3, A["ride"])], {"hit": SNAP, "contact": SNAP, "held": round(tip, 4)}),
            (hold.replace("Slam", "Crash"), [(0.0, A["ride"]), (.03, A["floor"], "in"), (SNAP, middle(A["floor"], A["bounce"], .05)), (SNAP + .11, A["bounce"]), (SNAP + .24, A["flat"]), (SNAP + .62, A["flat"])], {"hit": SNAP, "contact": SNAP, "floor": SNAP, "next": round(SNAP + .24, 4), "free": round(SNAP + .5, 4)})):
        out["Taken.%s.%s" % (kit, name)] = played(K, marks)
    return out


def dropped():
    """What the air and the floor do with him, whoever sent him there (p11_poses.DROP): the same for all."""
    A = {k: {n: one(p)[0] for n, p in v.items()} for k, v in DROP.items() if k != "Back"}; back = [(t, one(p)[0]) for t, p in DROP["Back"]]; out = {"Fall.Back": played(back, {"hit": 0.0})}
    for name, up, flat in (("Hard", .11, .25), ("Soft", .12, .3)):
        a = A[name]; out["Taken.Floor." + name] = played([(0.0, middle(back[1][1], a["floor"], .55)), (.03, a["floor"], "in"), (SNAP, middle(a["floor"], a["bounce"], .05)), (SNAP + up, a["bounce"]), (SNAP + flat, a["flat"]), (SNAP + flat + .36, a["flat"])], {"hit": SNAP, "contact": SNAP, "floor": SNAP, "next": round(SNAP + flat, 4), "free": round(SNAP + flat + .24, 4)})
    a = A["Bounce"]; out["Taken.Floor.Bounce"] = played([(0.0, middle(back[1][1], a["floor"], .6)), (.02, a["floor"], "in"), (.05, middle(a["floor"], a["up"], .12)), (.17, a["up"]), (.36, a["hang"]), (.62, a["turn"])], {"hit": .02, "contact": .02})
    return out


def played(K, marks):
    """Keys (time, pose, gathers speed or not) to a clip."""
    ts = [k[0] for k in K]; Q, P0 = S.quats([(k[0], k[1], {}) for k in K]); fr = []; n = int(round(ts[-1] * FPS))
    for f in range(n + 1):
        t_ = min(f / FPS, ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t_, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t_ - ts[i]) / h; T = {}; rush = len(K[i + 1]) > 2
        for j in JN:
            q = SA.slerp(Q[j][i], Q[j][i + 1], u ** 1.25) if rush else S.hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
        T["Root"] = (P0[i] + (P0[i + 1] - P0[i]) * u ** 1.25 if rush else S.hermite(P0, ts, i, u, h), T["Root"][1]); fr.append(T)
    return {"length": round(n / FPS, 4), "markers": marks, "frames": fr}


FILES = tuple("AuthoredJutsu48" + x for x in ("", "b", "c", "d", "e", "f", "g", "h"))      # listed in src/Client/AuthoredJutsu.luau
HEAD = "25/12: the blows of the air, each kit its own, tools/blender/p11_air.py (poses: p11_poses.py)"


def main(argv):
    out, times = argv[0], json.load(open(argv[1])); os.makedirs(out, exist_ok=True); flags = [a for a in argv[2:] if a.startswith("--")]; rest = [a for a in argv[2:] if not a.startswith("--")]
    blend = os.path.join(out, "ninja_air.blend")
    if "--from" in flags:
        blend = rest.pop(0)
    else:
        built = build(times, rest)
        for c in built.values():
            c["keys"] = [(i / FPS, T) for i, T in enumerate(c["frames"])]
        if "--quick" not in flags:
            F.to_blender(built, blend, "")
    clips = built if "--quick" in flags else F.from_blender(blend, "")          # --quick: a draft, without going through Blender
    for n, c in clips.items():
        if "--quiet" not in flags:
            print(F.measure(n, c))
    for n, (by, ever, last) in TOUCH.items():
        if ever < 0 or last > .45 or "--quiet" not in flags:
            print("  touch %-22s moved (y %+.2f, z %+.2f)  %.2f deep, %.2f when the screen stops" % (n, by[1], by[2], ever, last))
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
