"""The other half of the strings (25/12, DEV; François, 20 h 30: « il faudrait le même système, mais pour la réception des
coups [...] comme ça, quand on donne un coup, la réponse est adaptée, parce que là, ça fait un décalage »).

A struck body used to play one of five shared recoils, whatever hit it. Here each of the 35 light blows of p9_strings.py has
its own answer, made on the same clock: the body is where the blow puts it on the instant it lands (the screen stops on it),
it is thrown when the screen lets go, steps to catch itself, and the next blow of the string finds it still taken.

    lune run tools/syphodev/blow_times.luau TIMES.json
    python3 tools/blender/p10_answers.py OUT_DIR TIMES.json [--quick] [--write] [kit ...]
      OUT_DIR/ninja_answers.blend   one Action a blow ("Taken.Lion.Light1", "Kept.Lion.Light1" on a guard,
                                    "Slip.under.L" a dodge), markers hit / next / free
      --write                       src/Client/AuthoredJutsu47.luau (47b to 47e)
    python3 tools/blender/p10_answers.py OUT_DIR TIMES.json --from FILE.blend --write      a file reworked by hand

The clock of an answer (`r`, seconds): 0 the contact; SNAP the pose the screen holds; then the time after the stop. `next`: when
the next blow of the string lands; `free`: when he is let go. After `next` the engine gives him back his own stance, whatever
it is (VelmoraMotionEngine), so one answer serves every body.
The ground: a struck body is carried back about a stud a blow (the server's), thrown as the screen lets go (CARRIED). The feet
are planted in the world and step under it.
"""
import copy
import functools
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
from p10_poses import ANSWER, BASE, COVER, KEPT, SLIP, WAY, driven  # noqa: E402

FPS = 60
SNAP = .06                                        # Presentation.SNAP: what he plays of it before the screen holds him
LAND = .045                                       # the blow has done its work by then
CARRIED, SLOW = 1.12, .075                        # studs a blow carries him back, and how fast that dies out
FAST = 34.0                                       # degrees a frame (VelmoraMotionEngine AUTHORED_SPEED)
UPPER = S.UPPER
turned = lambda a, b: math.degrees(math.acos(max(-1, min(1, (np.trace(a.T @ b) - 1) / 2))))


def carried(r):
    return CARRIED * (1 - math.exp(-(r - SNAP) / SLOW)) if r > SNAP else 0.0


# ------------------------------------------------------------------ legs: the engine's own solver, the feet where the world has them
L1, L2, TOE, SOLE = 1.05, 1.0, .725, .41          # thigh, shin; the ankle to the end of the toes, to the ground


def leg(T, side, spot, yaw, up=0.0, toe=0.0):
    """The joints of a leg whose foot stands at `spot` (x, z, root space), `up` off the ground. A foot the leg cannot reach flat
    goes up on its toes, as far as it has to."""
    p0, H = T["Root"]; pivot = p0 + H @ np.array([.5 * side, -.55, 0]); h = np.array([-math.sin(yaw), 0, -math.cos(yaw)]); flat = np.array([spot[0], 0, spot[1]])

    def ankle(a):
        c, s = math.cos(a), math.sin(a)
        return flat + h * (TOE - TOE * c + SOLE * s) + np.array([0, SA.FLOOR + SOLE * c + TOE * s + up, 0])
    a = -math.radians(min(toe, 0)); most = L1 + L2 - .012; way = (flat - pivot) * [1, 0, 1]; far = np.linalg.norm(way)
    if far > 1e-3 and (way @ h) / far > .3:       # in front of him, and he is leaving it: it is dragged after him, on its heel
        room = math.sqrt(max(.05, most ** 2 - (pivot[1] - SA.FLOOR - SOLE) ** 2)) if pivot[1] - SA.FLOOR - SOLE < most else .22
        if far > room:
            flat = flat - way * (1 - room / far); toe = max(toe, min(24, (far - room) * 40)); a = 0.0
    if np.linalg.norm(ankle(a) - pivot) > most and toe <= 0:
        lo, hi = a, math.radians(72)
        for _ in range(18):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if np.linalg.norm(ankle(mid) - pivot) > most else (lo, mid)
        a = hi
    A = ankle(a); d = H.T @ (A - pivot); n = np.linalg.norm(d); u = d / n; D = min(max(n, .45), L1 + L2 - 1e-3); arc = lambda c: math.acos(max(-1, min(1, c)))
    bend = math.pi - arc((L1 * L1 + L2 * L2 - D * D) / (2 * L1 * L2)); q = arc((L1 * L1 + D * D - L2 * L2) / (2 * L1 * D))
    hint = np.array([side * .18, 0, -1.0]); hint /= np.linalg.norm(hint); w = hint - u * (hint @ u); w /= np.linalg.norm(w); y = -(u * math.cos(q) + w * math.sin(q)); x = np.cross(w, y); x /= np.linalg.norm(x)
    hip = np.stack([x, y, np.cross(x, y)], 1); knee = SA.rx(-bend); tilt = max(toe, 0) if a <= 1e-4 else -math.degrees(a)
    return hip, knee, (hip @ knee).T @ H.T @ SA.ry(yaw) @ SA.rx(math.radians(tilt))


class Foot:
    """Where a foot is in the world, all along a string: it stands, or it is on its way to the next spot."""

    def __init__(self, spot, yaw, toe):
        self.stands = [[-9.0, 9e9, np.array(spot, float), math.radians(yaw), toe]]; self.free = []

    def step(self, a, b, spot, yaw, toe=0.0, lift=None):
        self.stands[-1][1] = a; self.stands.append([b, 9e9, np.array(spot, float), math.radians(yaw), toe]); self.stands[-1].append(lift)

    def at(self, t):
        for k, s in enumerate(self.stands):
            if t <= s[1] or k == len(self.stands) - 1:
                if t >= s[0]:
                    return s[2], s[3], 0.0, s[4]
                p = self.stands[k - 1]; u = (t - p[1]) / (s[0] - p[1]); v = u * u * (3 - 2 * u); h = s[5] if len(s) > 5 and s[5] is not None else min(.34, 2.6 * (s[0] - p[1]))
                return p[2] + (s[2] - p[2]) * v, p[3] + (s[3] - p[3]) * v, h * math.sin(math.pi * u), p[4] + (s[4] - p[4]) * v
        raise AssertionError


# ------------------------------------------------------------------ a string, received
def pose(kit, blow, part, base=None):
    """The body of a pose (its legs only if it is in the air)."""
    k = copy.deepcopy(BASE if part is None else dict(BASE, **ANSWER[kit][blow][part])); T, errs, spec = S.solved(k)
    return T, bool(k.get("air"))


def reached(A, B, most):
    """From A towards B, no joint further than `most` degrees: what a body can do in the time a blow leaves it (its arms trail)."""
    T = dict(B)
    for j in UPPER:
        a = turned(A[j][1], B[j][1]) * (.6 if j == "Root" else 1)
        if a > most:
            k = most / a; T[j] = (A[j][0] + (B[j][0] - A[j][0]) * k, S.part_of(B[j][1] @ A[j][1].T, k) @ A[j][1])
    return T


def clocks(kit, times, blows):
    """For each blow of a string: when the next one lands on him, and when he is free, on his own clock."""
    out = {}
    for name, then in zip(blows, blows[1:] + (None,)):
        t = times[kit]["blows"][name]; free = SNAP + t["stun"] - t["stop"]
        out[name] = (SNAP + t["active"] + times[kit]["blows"][then]["startup"] - t["stop"] if then else None, free)
    return out


# ------------------------------------------------------------------ where the blow is
STRIKER = {("Legion", "Light5"): ("Head",), ("Mirage", "Light1"): ("RightHand",), ("Flashstep", "Light2"): ("RightHand",), ("Copycat", "Light4"): ("RightHand",), ("Flashstep", "Light3"): ("RightLowerLeg",), ("GentleFist", "Light3"): ("LeftHand", "RightHand"), ("Legion", "Light3"): ("LeftFoot", "RightFoot")}
FAR = ("Sand",)                                   # it is not his hand that touches


def striker(kit, name, t):
    if (kit, name) in STRIKER:
        return STRIKER[kit, name]
    return (("Left" if t["side"] == 1 else "Right") + ("Foot" if t["kind"] == "kick" else "LowerLeg" if t["kind"] == "knee" else "Hand"),)


def inside(Ra, pa, ha, Rb, pb, hb, moves):
    """How deep two boxes are in each other (below 0: how far apart), for each of the `moves` (n x 3) of the second one."""
    axes = np.array([Ra[:, i] for i in range(3)] + [Rb[:, i] for i in range(3)] + [np.cross(Ra[:, i], Rb[:, k]) for i in range(3) for k in range(3)]); n = np.linalg.norm(axes, axis=1); axes = axes[n > 1e-6] / n[n > 1e-6][:, None]
    return (np.abs(axes @ Ra) @ ha + np.abs(axes @ Rb) @ hb - np.abs((pb - pa + moves) @ axes.T)).min(1)


def meets(kit, name, times, blows9, was, T):
    """How far his body has to be from where the pose has it, along the blow, for what strikes to be against him: a fist on the
    face, a heel in the belly and not through it. Looked for all through the blow (a blade has passed by the time the screen
    stops; a chin is caught on its way up)."""
    t = times[kit]["blows"][name]
    if kit in FAR or kit + "." + name not in blows9:
        return 0.0
    fr = blows9[kit + "." + name]["frames"]; half = lambda q: np.array(SA.RIG["sizes"][q], float) / 2; turn = np.diag([-1.0, 1.0, -1.0]); D = t["contact"]; on = ("Head", "UpperTorso", "LowerTorso") if t["zone"] != "legs" else ("LeftUpperLeg", "LeftLowerLeg", "RightLowerLeg"); seen = []
    for r in (0, LAND / 2, LAND):
        W = SA.fk(fr[min(len(fr) - 1, int(round((t["startup"] + r) * FPS)))]); V = SA.fk(middle(was, T, (r / LAND) ** 1.25))
        seen.append((r / LAND, [(turn @ W[q][0], turn @ W[q][1] - np.array([0, 0, D]), half(q)) for q in striker(kit, name, t)], V))

    ways = np.arange(-.45, 1.051, .03); push = np.zeros((len(ways), 3)); push[:, 2] = ways
    deep = [np.max([inside(R, p, h, V[q][0], V[q][1], half(q), push * u) for R, p, h in H for q in on], 0) for u, H, V in seen]; ever, last = np.max(deep, 0), deep[-1]
    k = int(np.argmin(np.maximum(0, .06 - ever) + 1.6 * np.maximum(0, last - .3) + .1 * np.abs(ways))); LEFT[kit, name] = (float(ways[k]), float(ever[15]), float(ever[k]), float(last[k]))
    return float(ways[k])


def middle(A, B, k):
    T = {j: (A[j][0] + (B[j][0] - A[j][0]) * k, S.part_of(B[j][1] @ A[j][1].T, k) @ A[j][1]) for j in S.JN}
    return T


LEFT = {}                                         # what `meets` did: the move, how deep it was, how deep it is, and when the screen stops


def received(kit, times, blows, blows9):
    clock = clocks(kit, times, blows); base, _ = pose(kit, None, None); keys = [(-.2, base), (0.0, base)]; U = 0.0; at_ = {}; prev = base; Z = 0.0
    feet = {"RL": Foot(BASE["RL"]["foot"], BASE["RL"]["yaw"], BASE["RL"]["toe"]), "LL": Foot(BASE["LL"]["foot"], BASE["LL"]["yaw"], 0.0)}; off = []; where = []
    for name in blows:
        nxt, free = clock[name]; A = ANSWER[kit][name]; hit, _ = pose(kit, name, "hit"); reel, air = pose(kit, name, "reel"); hit = reached(prev, hit, FAST * LAND * FPS); dz = meets(kit, name, times, blows9, prev, hit); shift = lambda T, k: dict(T, Root=(T["Root"][0] + np.array([0, 0, dz * k]), T["Root"][1])); hit = shift(hit, 1); reel = shift(reel, .5)
        end = nxt if nxt else .5; way = min(.13, .45 * (end - SNAP)); keys.append((U + LAND, hit, "in")); keys.append((U + SNAP, reached(hit, middle(hit, reel, .06), 12))); where.append((U, Z))
        reel = reached(keys[-1][1], reel, FAST * way * FPS * .62); keys.append((U + SNAP + way, reel)); step = lambda q: U + SNAP + q * (end - SNAP)
        if air:                                   # the last one: he leaves the ground with it
            off.append((U + SNAP + .012, U + SNAP + way)); keys.append((U + end, reel)); at_[name] = (U, None, end); break
        still = pose(kit, name, "still")[0] if "still" in A else middle(reel, base, .4); still = reached(reel, still, FAST * (end - SNAP - way) * FPS * .62); keys.append((U + end, still))
        # the foot behind catches him, the one in front comes back under him; both are carried as far as he is
        gone = carried(end); aside = A.get("aside", 0.0); b = BASE["RL"]["foot"]; c = BASE["LL"]["foot"]; swept = A.get("swept")
        if swept == "LL":                         # the front leg taken from under him: it goes across, he hops on the other, it comes back
            feet["LL"].step(U + .004, U + .11, [c[0] + A.get("across", .75), c[1] + Z + .35], 30, 0, .3); feet["RL"].step(step(.30), step(.62), [b[0] + .1, b[1] + Z + gone], -35, -8); feet["LL"].step(step(.64), step(.97), [c[0], c[1] + Z + gone], 10)
        else:
            feet["RL"].step(step(.02), step(.42), [b[0] + aside, b[1] + Z + gone], -35, -8); feet["LL"].step(step(.20 if not aside else .3), step(.80), [c[0] + aside * .6, c[1] + Z + gone], 10)
        at_[name] = (U, end, free); prev = still; U += end; Z += gone
    keys.append((U + .4, keys[-1][1]))
    return keys, feet, off, where, at_, base


def mover(keys, feet, off, where):
    """The struck body at any time of a string."""
    ts = [k[0] for k in keys]; plain = [(k[0], k[1], {}) for k in keys]; Q, P = S.quats(plain)

    def body(t):
        t = min(max(t, ts[0]), ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t - ts[i]) / h; T = {}; rush = len(keys[i + 1]) > 2
        for j in S.JN:
            q = SA.slerp(Q[j][i], Q[j][i + 1], u ** 1.25) if rush else S.hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
        T["Root"] = (P[i] + (P[i + 1] - P[i]) * u ** 1.25 if rush else S.hermite(P, ts, i, u, h), T["Root"][1]); U, Z = [w for w in where if w[0] <= t + 1e-9][-1] if t >= 0 else where[0]; gone = Z + carried(t - U)
        for name, side in (("RL", 1), ("LL", -1)):
            spot, yaw, up, toe = feet[name].at(t); hip, knee, ankle = leg(T, side, spot - np.array([0, gone]), yaw, up, toe); a = 0.0
            for f0, f1 in off:
                a = max(a, 0 if t < f0 else min(1, (t - f0) / (f1 - f0)))
            for j, R in zip(SA.LIMB[name][:3], (hip, knee, ankle)):
                T[j] = (T[j][0], R if a <= 0 else S.part_of(T[j][1] @ R.T, a * a * (3 - 2 * a)) @ R)
        return T
    return body


def blows_of(kit, times):
    """The blows of p9_strings.py (kept in a file from one run to the next: they take longer than the answers)."""
    import contextlib
    import hashlib
    import io
    import pickle
    import tempfile
    key = hashlib.sha1(b"".join(open(os.path.join(HERE, f), "rb").read() for f in ("p9_strings.py", "p9_poses.py")) + json.dumps(times[kit], sort_keys=True).encode()).hexdigest()[:16]; path = os.path.join(tempfile.gettempdir(), "nd_blows_%s_%s.pkl" % (kit, key))
    if os.path.exists(path):
        return pickle.load(open(path, "rb"))
    with contextlib.redirect_stdout(io.StringIO()):
        blows = S.build(times, [kit])
    pickle.dump(blows, open(path, "wb")); return blows


def build(times, kits=()):
    built = {}; TIMES.update(times)
    for kit in kits or ANSWER:
        blows9 = blows_of(kit, times)
        strings = [tuple(S.order(kit, times))] + ([("Light1", "Light2", "Light4", "PalmThrust")] if "PalmThrust" in ANSWER[kit] else [])
        for blows in strings:
            keys, feet, off, where, at_, base = received(kit, times, blows, blows9); body = mover(keys, feet, off, where)
            for name in blows:
                if name not in at_ or "Taken.%s.%s" % (kit, name) in built:
                    continue
                U, nxt, free = at_[name]
                if nxt is None:                   # thrown: the engine's flight takes over from here
                    n = int(round(free * FPS)); fr = [body(U + f / FPS) for f in range(n + 1)]; marks = {"hit": SNAP, "contact": SNAP, "recover": round(SNAP + .14, 4)}
                else:
                    # a string that stops there: he comes back up, on the feet he has just put under him
                    n = int(math.ceil(max(free, nxt + .12) * FPS)); here = body(U + nxt); fr = []
                    for f in range(n + 1):
                        t = f / FPS
                        if t <= nxt:
                            fr.append(body(U + t)); continue
                        u = (t - nxt) / (n / FPS - nxt); s = u * u * (3 - 2 * u); T = middle(here, base, s)
                        for leg_, side in (("RL", 1), ("LL", -1)):
                            foot = BASE[leg_]; a, k, up, toe = feet[leg_].at(U + nxt); w = [x for x in where if x[0] <= U][-1]; spot = a - np.array([0, w[1] + carried(nxt)])
                            for j, R in zip(SA.LIMB[leg_][:3], leg(T, side, spot + (np.array(foot["foot"]) - spot) * s, k + (math.radians(foot["yaw"]) - k) * s, 0, toe)):
                                T[j] = (T[j][0], R)
                        fr.append(T)
                    marks = {"hit": SNAP, "next": round(nxt, 4), "free": round(free, 4)}
                built["Taken.%s.%s" % (kit, name)] = {"length": round(n / FPS, 4), "markers": marks, "frames": fr}
        for name in KEPT[kit]:
            built["Kept.%s.%s" % (kit, name)] = kept(kit, name)
    for shape in SLIP:
        for way in "LRBF":
            built["Slip.%s.%s" % (shape, way)] = slip(shape, way)
    return built


SEEN = .12                                        # how long before it lands a guard has seen the blow (VelmoraMotionEngine Motion.SEEN)


# where the hands go about the point P where it lands (x his right, y up, z towards him), and which way the elbows hang: (left, right)
ROUND_L, ROUND_R = ((-.12, .5, -.05), [112, 22, 10, 126]), ((.12, .5, -.05), [112, 22, -10, 126])
HOLD = {
    "face": (((-.24, .42, 0), [100, 6, 20, 118]), ((.24, .42, 0), [100, 6, -20, 118])),
    "chest": (((-.24, .4, 0), [80, 4, 20, 122]), ((.24, .4, 0), [80, 4, -20, 122])),
    "belly": (((.16, .1, 0), [48, 24, 34, 82]), ((-.16, .16, 0), [46, 24, -34, 86])),        # crossed, pushed down on it
    "left": (ROUND_L, ((.42, -.1, .3), [85, 8, -25, 115])), "right": (((-.42, -.1, .3), [85, 8, 25, 115]), ROUND_R),
    "ribs_l": (((-.1, .42, -.02), [30, 14, 10, 120]), ((.5, .3, .35), [85, 8, -25, 115])), "ribs_r": (((-.5, .3, .35), [85, 8, 25, 115]), ((.1, .42, -.02), [30, 14, -10, 120])),
    "under": (((-.16, .12, 0), [62, 2, 30, 70]), ((.16, .2, .05), [64, 2, -30, 74])),
    "above": (((.18, .12, 0), [140, 4, 32, 66]), ((-.18, .2, .05), [142, 4, -32, 66])),
}


@functools.lru_cache(None)
def on_it(kit, name):
    """Where his arms are for this blow to end on them, and how far back he stands for it not to reach what they cover: from what
    strikes, and where it is when it lands. (left hand, right hand, back), or None: as the pose has it."""
    cover = KEPT[kit][name][0]; t = TIMES[kit]["blows"][name]
    if kit in FAR or cover not in HOLD:
        return None
    fr = blows_of(kit, TIMES)[kit + "." + name]["frames"]; half = lambda q: np.array(SA.RIG["sizes"][q], float) / 2; turn = np.diag([-1.0, 1.0, -1.0]); D = t["contact"]; at = []; P = None
    for r in (0, 1 / 60, 1 / 30, .05):
        W = SA.fk(fr[min(len(fr) - 1, int(round((t["startup"] + r) * FPS)))])
        for q in striker(kit, name, t):
            R, p, h = turn @ W[q][0], turn @ W[q][1] - np.array([0, 0, D]), half(q); tip = p + R @ (np.sign(R[2]) * h) * [0, 0, 1]; at.append((R, p, h))
            if t["kind"] == "slash":              # the blade goes on past the hand
                tip = tip + np.array([0, 0, .45])
            if P is None or tip[2] > P[2]:
                P = np.array([p[0], p[1], tip[2]])
    P = np.clip(P, [-1.0, -.6, -2.4], [1.0, 2.9, -.1]); arms = ("LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand"); rest = ("Head", "UpperTorso", "LowerTorso"); loose = {"swing": 0, "spread": 0, "twist": 0, "bend": 5, "ankle": 0}

    def placed(z, back):
        k = copy.deepcopy(COVER[cover]); k["root"]["z"] = k["root"].get("z", 0) + back
        for arm, (d, hint) in zip(("LA", "RA"), HOLD[cover]):
            k[arm] = {"hand": [float(P[0] + d[0]), float(P[1] + d[1]), float(P[2] + z + d[2])], "hint": list(hint)}
        return k
    ways = np.arange(0, .91, .05); push = np.zeros((len(ways), 3)); push[:, 2] = ways; deep = lambda V, parts, moves: np.max([inside(R, p, h, V[q][0], V[q][1], half(q), moves) for R, p, h in at for q in parts], 0)
    z, back = .1, .3
    for _ in range(3):
        V = SA.fk(S.solved(dict(copy.deepcopy(BASE), **dict(placed(z, back), LL=dict(loose), RL=dict(loose))))[0]); b = deep(V, rest, push - [0, 0, back]); back = float(ways[int(np.argmax(b <= -.05))] if (b <= -.05).any() else ways[int(np.argmin(b))])
        a = float(deep(V, arms, np.zeros((1, 3)))[0]); z = float(np.clip(z + np.clip(a - .2, -.4, .4), -.5, .7))
    k = placed(z, back); return k["LA"], k["RA"], back


def moved(k, on, push=0.0):
    """A guard put where the blow is; `push`: driven home with the arms that take it."""
    k = copy.deepcopy(k)
    if on:
        k["root"]["z"] = k["root"].get("z", 0) + on[2]; k["LA"], k["RA"] = copy.deepcopy(on[0]), copy.deepcopy(on[1])
        for arm in ("LA", "RA"):
            k[arm]["hand"][2] += push
    return k


TIMES = {}                                        # main's: what the server says of each blow (tools/syphodev/blow_times.luau)


def kept(kit, name):
    """The blow on a guard: the arms are where it lands before it does, they are driven home, and he pushes back."""
    cover, hard, side = KEPT[kit][name]; body = lambda k: S.solved(dict(copy.deepcopy(BASE), **copy.deepcopy(k)))[0]; on = on_it(kit, name); base = body({}); C, D = body(moved(COVER[cover], on)), body(moved(driven(cover, hard, side), on, .12 + .14 * hard)); off = "LL" if "LL" in COVER[cover] else None
    K = [(0.0, base), (SEEN - .035, C), (SEEN, middle(C, D, .08)), (SEEN + .045, middle(C, D, .8), "in"), (SEEN + .11 + .02 * hard, D), (SEEN + .2 + .03 * hard, middle(C, D, .3)), (SEEN + .35, middle(base, C, .55))]     # (the engine gives him back his own guard)
    ts = [k[0] for k in K]; plain = [(k[0], k[1], {}) for k in K]; Q, P = S.quats(plain); fr = []
    for f in range(int(round(ts[-1] * FPS)) + 1):
        t = min(f / FPS, ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t - ts[i]) / h; T = {}; rush = len(K[i + 1]) > 2
        for j in S.JN:
            q = SA.slerp(Q[j][i], Q[j][i + 1], u ** 1.2) if rush else S.hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
        T["Root"] = (P[i] + (P[i + 1] - P[i]) * u ** 1.2 if rush else S.hermite(P, ts, i, u, h), T["Root"][1])
        for name_, sd in (("RL", 1), ("LL", -1)):
            if name_ == off and ts[0] < t < ts[-1]:
                lift = max(0.0, min(1.0, t / (SEEN - .035), (ts[-1] - t) / .16)); a = lift * lift * (3 - 2 * lift)
            else:
                a = 0.0
            foot = BASE[name_]; R3 = leg(T, sd, np.array(foot["foot"], float), math.radians(foot["yaw"]), 0, foot.get("toe", 0) - (14 if name_ == "RL" and t > SEEN else 0))
            for j, R in zip(SA.LIMB[name_][:3], R3):
                T[j] = (T[j][0], R if a <= 0 else S.part_of(T[j][1] @ R.T, a) @ R)
        fr.append(T)
    return {"length": round((len(fr) - 1) / FPS, 4), "markers": {"contact": SEEN, "recover": round(SEEN + .11 + .02 * hard, 4)}, "meta": {"cover": cover, "way": WAY[cover]}, "frames": fr}


def slip(shape, way):
    """A dodge in the shape of what is coming: he is out of its way in four frames, and lands on his feet (Config.DodgeTime .32)."""
    solved = lambda k: S.solved(dict(copy.deepcopy(BASE), **copy.deepcopy(k)))[0]; k = SLIP[shape][way]; base, A = solved({}), solved(k); air = "swing" in k["LL"]; low = middle(base, A, .4)
    if not air:
        low["Root"] = (low["Root"][0] - np.array([0, .12, 0]), low["Root"][1])
    K = [(0.0, low), (.075, A), (.2, middle(A, base, .12)), (.37, middle(A, base, .75))]; ts = [q[0] for q in K]; Q, P = S.quats([(q[0], q[1], {}) for q in K]); fr = []
    for f in range(int(round(ts[-1] * FPS)) + 1):
        t = min(f / FPS, ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t - ts[i]) / h; T = {}
        for j in S.JN:
            q = S.hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
        T["Root"] = (S.hermite(P, ts, i, u, h), T["Root"][1]); there = min(1, .4 + .6 * t / .075) if t < .075 else 1 - max(0, min(1, (t - .2) / .2)); there = there * there * (3 - 2 * there)
        for name, sd in (("RL", 1), ("LL", -1)):
            if air:
                a = 1 - there; a = 1 if t > .4 else a
            else:
                a = 1.0
            b, g = BASE[name], (BASE if air else k)[name]; spot = np.array(b["foot"], float) * (1 - there) + np.array(g["foot"], float) * there; up = .22 * math.sin(math.pi * max(0, min(1, (t - .2) / .2))) if not air else 0.0
            for j, R in zip(SA.LIMB[name][:3], leg(T, sd, spot, math.radians(b.get("yaw", 0) * (1 - there) + g.get("yaw", 0) * there), up, b.get("toe", 0) * (1 - there) + g.get("toe", 0) * there)):
                T[j] = (T[j][0], R if a >= 1 else S.part_of(R @ T[j][1].T, a) @ T[j][1])
        fr.append(T)
    return {"length": round((len(fr) - 1) / FPS, 4), "markers": {"out": .075, "land": .32}, "frames": fr}


FILES = ("AuthoredJutsu47", "AuthoredJutsu47b", "AuthoredJutsu47c", "AuthoredJutsu47d", "AuthoredJutsu47e")      # listed in src/Client/AuthoredJutsu.luau
HEAD = "25/12: how each of the 35 light blows is taken, on the clock of the blow, tools/blender/p10_answers.py (poses: p10_poses.py)"


def main(argv):
    out, times = argv[0], json.load(open(argv[1])); os.makedirs(out, exist_ok=True); flags = [a for a in argv[2:] if a.startswith("--")]; rest = [a for a in argv[2:] if not a.startswith("--")]
    blend = os.path.join(out, "ninja_answers.blend")
    if "--from" in flags:
        blend = rest.pop(0)
    else:
        built = build(times, rest)
        for c in built.values():
            c["keys"] = [(i / FPS, T) for i, T in enumerate(c["frames"])]
        if "--quick" not in flags:
            F.to_blender(built, blend, "")
    clips = built if "--quick" in flags else F.from_blender(blend, "")
    for n, c in clips.items():
        print(F.measure(n, c))
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
