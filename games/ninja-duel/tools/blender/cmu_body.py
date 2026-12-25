"""Real acrobats on the game's body (25/12, DEV; François: « de vrais animes ninja retravaillé dans blender […]
aller sur internet voir des mouv de ninjas »).

The recordings are the CMU Graphics Lab Motion Capture Database's (subjects 49, 88, 89, 90, 127), in Bruce Hahne's BVH
conversion. CMU: « This data is free for use in research and commercial projects worldwide. […] The data used in this
project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217. »
tools/blender/imports/cmu_flips.json holds the seconds used here, sixty frames a second:

    python3 tools/blender/cmu_body.py BVH_DIR        reads the .bvh files again and writes that file

A recording is the places of fifteen joints and the turns of the head, the hands, the feet and the arms since the T-pose.
`Take.at(t)` is the body at that second, as the game's joints (Motor6D.Transform, tools/syphodev/rig.json): the hips and
the chest from their joints, each arm and leg from where its three joints are, folded like a hinge (the elbow forward, the
knee back: the recordings lose a leg for a tenth of a second here and there), the feet pointed as a leaping body has them.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import syph_author as SA  # noqa: E402

DATA = os.path.join(HERE, "imports", "cmu_flips.json")
# the seconds used: name -> (file, from, to)
USED = {"back": ("89_05", 21.0, 22.1), "wheel": ("89_05", 33.5, 34.8), "side": ("90_08", 1.4, 2.5), "blade": ("88_06", .3, 1.4),
        "full": ("88_02", 26.2, 27.1), "long": ("90_12", 3.7, 4.8), "flash": ("90_13", 3.9, 5.1), "kick": ("90_05", 1.7, 2.9), "roll": ("127_23", .3, 1.8)}
POINTS = ["Hips", "Spine", "Neck1", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot",
          "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]
TURNS = ["Head", "LeftHand", "RightHand", "LeftFoot", "RightFoot", "LeftArm", "RightArm"]
MASS = {"Head": 7, "UpperTorso": 25, "LowerTorso": 16, "UpperArm": 3, "LowerArm": 2, "Hand": .8, "UpperLeg": 11, "LowerLeg": 5, "Foot": 1.7}
JN = [j["name"] for j in SA.ORDER]


# ------------------------------------------------------------------ the .bvh files
def _rot(axis, a):
    c, s, o, z = np.cos(a), np.sin(a), np.ones_like(a), np.zeros_like(a)
    m = {"X": [[o, z, z], [z, c, -s], [z, s, c]], "Y": [[c, z, s], [z, o, z], [-s, z, c]], "Z": [[c, -s, z], [s, c, z], [z, z, o]]}[axis]
    return np.moveaxis(np.array(m), -1, 0)


def read_bvh(path):
    """-> (names, places (frame, joint, 3), turns (frame, joint, 3, 3), seconds a frame)."""
    head, motion = open(path).read().split("MOTION")
    names, parent, offset, channels, stack, last = [], [], [], [], [], None
    for line in head.splitlines():
        w = line.split()
        if not w:
            continue
        if w[0] in ("ROOT", "JOINT", "End"):
            names.append(w[1] if w[0] != "End" else names[stack[-1]] + "_End")
            parent.append(stack[-1] if stack else -1); offset.append([0, 0, 0]); channels.append([]); last = len(names) - 1
        elif w[0] == "{":
            stack.append(last)
        elif w[0] == "}":
            stack.pop()
        elif w[0] == "OFFSET":
            offset[last] = [float(x) for x in w[1:4]]
        elif w[0] == "CHANNELS":
            channels[last] = w[2:]
    lines = [x for x in motion.splitlines() if x.strip()]
    n, dt = int(lines[0].split()[1]), float(lines[1].split()[-1])
    data = np.array([[float(x) for x in l.split()] for l in lines[2:2 + n]])
    P, R, c = np.zeros((len(data), len(names), 3)), np.zeros((len(data), len(names), 3, 3)), 0
    for j in range(len(names)):
        r, t = np.repeat(np.eye(3)[None], len(data), 0), np.repeat(np.array(offset[j], float)[None], len(data), 0)
        for ch in channels[j]:
            v = data[:, c]; c += 1
            if ch.endswith("position"):
                t[:, "XYZ".index(ch[0])] = v
            else:
                r = r @ _rot(ch[0], np.radians(v))
        p = parent[j]
        if p < 0:
            P[:, j], R[:, j] = t, r
        else:
            P[:, j] = P[:, p] + np.einsum("fij,fj->fi", R[:, p], t); R[:, j] = R[:, p] @ r
    return names, P, R, dt


def extract(folder):
    out = {}
    for key, (name, t0, t1) in USED.items():
        names, P, R, dt = read_bvh(os.path.join(folder, name + ".bvh")); ix = {k: i for i, k in enumerate(names)}
        ks = [int(round((t0 + i / 60) / dt)) for i in range(int(round((t1 - t0) * 60)) + 1)]
        base = P[ks[0], ix["Hips"]] * np.array([1, 0, 1])
        out[key] = {"from": name, "t0": t0, "fps": 60,
                    "points": [[round(float(v), 2) for k in POINTS for v in P[f, ix[k]] - base] for f in ks],
                    "turns": [[round(float(v), 3) for k in TURNS for v in SA.R_to_q(R[f, ix[k]] @ R[0, ix[k]].T)] for f in ks]}
    json.dump(out, open(DATA, "w"), separators=(",", ":"))
    return out


# ------------------------------------------------------------------ on the game's body
def unit(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)


def _frame(up, right):
    y = unit(up); x = unit(right - (right * y).sum(-1, keepdims=True) * y)
    return np.stack([x, y, np.cross(x, y)], axis=-1)


def _hinge(a, b, c, sgn, guess):
    """The two parts between three joints, a hinge in the middle; nearly straight, the hinge is the one of the moments around."""
    d1, d2 = unit(b - a), unit(c - b)
    h = sgn * np.cross(d1, d2); s = np.linalg.norm(h, axis=1); w = np.clip((s - .12) / .3, 0, 1); x = unit(h)
    g = unit(guess - (guess * d1).sum(-1, keepdims=True) * d1); out = np.zeros_like(x); idx = np.arange(len(x))
    for i in idx:
        k = w * np.exp(-((idx - i) / 4.5) ** 2); v = (x * k[:, None]).sum(0)
        if k.sum() < .3 or np.linalg.norm(v) < .2 * k.sum():
            v = v + g[i] * .3
        v = v - (v @ d1[i]) * d1[i]; out[i] = v / (np.linalg.norm(v) + 1e-9)
    x2 = unit(out - (out * d2).sum(-1, keepdims=True) * d2)
    return np.stack([out, -d1, np.cross(out, -d1)], axis=-1), np.stack([x2, -d2, np.cross(x2, -d2)], axis=-1)


class Take:
    """One recording on the game's body. `face`: "body", he looks at -z where he looked at the first second asked;
    "way", -z is where he goes."""
    _data = None

    def __init__(self, key, face="body", start=None):
        if Take._data is None:
            Take._data = json.load(open(DATA))
        d = Take._data[key]; self.t0, self.fps = d["t0"], d["fps"]
        P = np.array(d["points"]).reshape(-1, len(POINTS), 3); Q = np.array(d["turns"]).reshape(-1, len(TURNS), 4); self.n = len(P)
        k0 = 0 if start is None else int(round((start - self.t0) * self.fps))
        p = lambda k: P[:, POINTS.index(k)]
        if face == "way":
            way = p("Hips")[-1] - p("Hips")[k0]
        else:
            way = np.cross(p("LeftUpLeg")[k0] - p("RightUpLeg")[k0], [0, 1, 0])
        A = SA.ry(-math.atan2(-way[0], -way[2])); T0 = SA.ry(math.pi)
        v = lambda x: x @ A.T
        J = {k: v(p(k)) for k in POINTS}
        turn = lambda k: np.array([A @ SA.q_to_R(unit(q)) @ T0.T for q in Q[:, TURNS.index(k)]])
        W = {"LowerTorso": _frame(J["Spine"] - (J["LeftUpLeg"] + J["RightUpLeg"]) / 2, J["RightUpLeg"] - J["LeftUpLeg"]),
             "UpperTorso": _frame(J["Neck1"] - J["Spine"], J["RightArm"] - J["LeftArm"]), "Head": turn("Head")}
        for s, sg in (("Right", 1), ("Left", -1)):
            hang = SA.rz(sg * math.pi / 2)            # the T-pose's arm, let down along the body
            W[s + "UpperArm"], W[s + "LowerArm"] = _hinge(J[s + "Arm"], J[s + "ForeArm"], J[s + "Hand"], 1, (turn(s + "Arm") @ hang)[:, :, 0])
            W[s + "UpperLeg"], W[s + "LowerLeg"] = _hinge(J[s + "UpLeg"], J[s + "Leg"], J[s + "Foot"], -1, W["LowerTorso"][:, :, 0])
            W[s + "Hand"], W[s + "Foot"] = turn(s + "Hand") @ hang, turn(s + "Foot")
        self.W = W

    def _joints(self, i):
        T = {}
        for j in SA.ORDER:
            R0 = np.eye(3) if j["part0"] == "HumanoidRootPart" else self.W[j["part0"]][i]
            T[j["name"]] = (np.zeros(3), R0.T @ self.W[j["part1"]][i])
        return T

    def at(self, t):
        """The joints at second `t` of the recording, the feet pointed, the wrists quiet."""
        x = (t - self.t0) * self.fps; i = int(max(0, min(self.n - 2, math.floor(x)))); u = max(0.0, min(1.0, x - i))
        T = blend(self._joints(i), self._joints(i + 1), u)
        for f in ("RightAnkle", "LeftAnkle"):
            e = angles(f, T[f][1])
            T[f] = (np.zeros(3), SA.sem_R(f, {"swing": max(-52, min(6, -34 + .35 * e["swing"])), "spread": max(-14, min(14, .4 * e["spread"])),
                                              "twist": max(-18, min(18, .4 * e["twist"]))}))
        for f in ("RightWrist", "LeftWrist"):
            T[f] = (np.zeros(3), SA.q_to_R(SA.slerp(np.array([0, 0, 0, 1.0]), SA.R_to_q(T[f][1]), .5)))
        return T


# ------------------------------------------------------------------ joints
def side(j):
    return 1.0 if SA.JOINTS[j]["c0"]["pos"][0] >= 0 else -1.0


def angles(j, R):
    """The semantic angles (syph_author.sem_R) of a joint's turn, in degrees."""
    b, a, c, d = math.asin(max(-1, min(1, R[1, 0]))), math.atan2(-R[1, 2], R[1, 1]), math.atan2(-R[2, 0], R[0, 0]), math.degrees
    return {"pitch": -d(a), "lean": d(b), "turn": d(c)} if j in SA.UP else {"swing": d(a), "spread": d(b) * side(j), "twist": d(c)}


def push(T, j, axis, deg):
    """Joint `j` turned further by `deg`: pitch, lean, turn, swing, spread, or bend (a knee, an elbow)."""
    p, R = T[j]; r = math.radians(deg)
    if axis == "pitch":
        R = R @ SA.rx(-r)
    elif axis == "swing":
        R = R @ SA.rx(r)
    elif axis == "bend":
        R = R @ SA.rx(r if "Elbow" in j else -r)
    elif axis in ("lean", "spread"):
        R = SA.rz(r * (1 if j in SA.UP else side(j))) @ R
    else:
        R = SA.ry(r) @ R
    T[j] = (p, R)


def fold(T):
    """The knees and the elbows fold one way only, and not into themselves."""
    for s in ("Right", "Left"):
        for j, sg in ((s + "Knee", -1), (s + "Elbow", 1)):
            e = angles(j, T[j][1]); a = e["swing"] * sg
            if a < 2 or a > 149:
                e["swing"] = sg * min(149, max(2, a)); T[j] = (T[j][0], SA.sem_R(j, e))
    return T


def blend(A, B, u):
    return {j: (A[j][0] + (B[j][0] - A[j][0]) * u, SA.q_to_R(SA.slerp(SA.R_to_q(A[j][1]), SA.R_to_q(B[j][1]), u))) for j in JN}


def heading(T):
    """Where the hips look, from the line between them (degrees, 0: ahead)."""
    r = T["Root"][1][:, 0]
    return -math.degrees(math.atan2(r[2], r[0]))


def _mass(p):
    return next(v for k, v in MASS.items() if p.endswith(k))


def centre(T):
    """The body's centre of mass, the root part at the origin."""
    F = SA.fk(T); w = {p: _mass(p) for p in SA.RIG["sizes"]}
    return sum(w[p] * F[p][1] for p in w) / sum(w.values())


REST = centre({})


def centred(T):
    """The hips placed so that the centre of mass is where a standing body has it: in the air he turns round that point,
    the one the game carries along the leap."""
    T = dict(T); R = T["Root"][1]; T["Root"] = (np.zeros(3), R); T["Root"] = (REST - centre(T), R)
    return T


def _corners(p):
    s = np.array(SA.RIG["sizes"][p]) / 2
    return np.array([[x * s[0], y * s[1], z * s[2]] for z in (-1, 1) for y in (-1, 1) for x in (-1, 1)])


CORNERS = {p: _corners(p) for p in SA.RIG["sizes"]}


def lowest(T, parts=("RightFoot", "LeftFoot")):
    """The lowest point of these parts (None: of the whole body)."""
    F = SA.fk(T)
    return min(float(((F[p][0] @ CORNERS[p].T).T + F[p][1])[:, 1].min()) for p in (parts or CORNERS))


def inside(T):
    """How deep (studs) a forearm or a hand is in the head or the trunk, and which."""
    F = SA.fk(T); worst = (0.0, "")
    for a in ("RightHand", "LeftHand", "RightLowerArm", "LeftLowerArm"):
        R, c = F[a]; h = SA.RIG["sizes"][a][1] / 2
        for u in (-1, -.3, .4, 1):
            q = c + R @ np.array([0, u * h, 0])
            for b in ("Head", "UpperTorso", "LowerTorso"):
                l = F[b][0].T @ (q - F[b][1]); k = float((np.array(SA.RIG["sizes"][b]) / 2 - np.abs(l)).min())
                if k > worst[0]:
                    worst = (k, a + " in " + b)
    return worst


if __name__ == "__main__":
    d = extract(sys.argv[1]); print({k: len(v["points"]) for k, v in d.items()}, os.path.getsize(DATA), "bytes")
