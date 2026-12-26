"""The eight kits' strings at their new pace (25/12, DEV; François: « il faut que les animations soient un peu améliorées ou
revisitées pour s'adapter vraiment à ce rythme, et que ça se voit [...] sans repartir de zéro »).

A blow used to have a tenth of a second before its contact; it has up to three. The clips written for the old pace were
stretched by the engine to fill it: a blow in slow motion. Here each string is written again, the same blows in the same
order, as ONE phrase at its real times (tools/syphodev/blow_times.luau, the server's own): the body winds up, holds, goes in
one stroke, stays in it, and what it gives to one blow winds the next.

    lune run tools/syphodev/blow_times.luau TIMES.json
    python3 tools/blender/p9_strings.py OUT_DIR TIMES.json [--write] [kit ...]
      OUT_DIR/ninja_strings.blend   the body of the game, one Action a blow ("Lion.Light1"), markers wind / contact / recover
      --write                       src/Client/AuthoredJutsu46.luau (46b, 46c), read back from Blender
    python3 tools/blender/p9_strings.py OUT_DIR TIMES.json --from FILE.blend --write      a file reworked by hand

How a phrase is made: for each blow its poses over the kit's guard (tools/blender/p9_poses.py), from the stance he stands in and back to it: `wind` (`hold`), `hit`, `thru`
(`stay`, `back`), put at the blow's times; curves through all of it, a stroke that gathers speed until the contact, a planted
foot solved on every frame. A string let go comes back to the guard from wherever it is.
Space: the root's, x right, y up, -z forward; the floor at -3.01; the other one's chest about 4 studs ahead.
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
import cmu_body as CB  # noqa: E402
import e2_strikes as E  # noqa: E402
import e4_strikes as E4  # noqa: E402,F401  (the five other guards)
import p8_flips as F  # noqa: E402
import syph_author as SA  # noqa: E402
from p9_poses import PHRASE  # noqa: E402

FPS = 60
JN = CB.JN
G = E.GUARD


def over(base, pose):
    """A pose over the guard: a limb given a target or angles is replaced whole (e2_strikes.key)."""
    k = E.key(0, base, "smooth", **copy.deepcopy(pose))
    k.pop("t"); k.pop("ease")
    return k


# ------------------------------------------------------------------ curves
def quats(keys):
    Q = {}
    for j in JN:
        q = [SA.R_to_q(T[j][1]) for _, T, _ in keys]
        for i in range(1, len(q)):
            if np.dot(q[i], q[i - 1]) < 0:
                q[i] = -q[i]
        Q[j] = np.array(q)
    return Q, np.array([T["Root"][0] for _, T, _ in keys])


def hermite(x, ts, i, u, h):
    def tang(m):
        if m == 0 or m == len(ts) - 1:
            return np.zeros(x.shape[1])
        ha, hb = ts[m] - ts[m - 1], ts[m + 1] - ts[m]
        a, b = (x[m] - x[m - 1]) / ha, (x[m + 1] - x[m]) / hb
        # a pose the body turns back from is an end of its own, and a stroke that stops there does not carry it past
        if ha > .03 and float(np.dot(a, b)) <= 0:
            return np.zeros(x.shape[1])
        v = (a * hb + b * ha) / (ha + hb); most = 2.5 * min(np.linalg.norm(a), np.linalg.norm(b)); n = np.linalg.norm(v)
        return v * (most / n) if n > most else v
    return (2 * u**3 - 3 * u**2 + 1) * x[i] + (u**3 - 2 * u**2 + u) * h * tang(i) + (3 * u**2 - 2 * u**3) * x[i + 1] + (u**3 - u**2) * h * tang(i + 1)


BALL = lambda p: p[0] + np.array([-math.sin(math.radians(p[1])), 0, -math.cos(math.radians(p[1]))]) * .38


def exact(keys):
    """What the solved legs of each key miss of the pose itself (a foot rolled in the middle of a move, the stance's own ankles):
    given back on the way in and out of it, so that a key is the pose it says."""
    out = []
    for _, T, spec in keys:
        miss = {}
        for leg in ("RL", "LL"):
            a, x = SA._plant(spec, leg), T["_x"].get(leg)
            if a is not None and x is not None:
                S = dict(T); SA.solve_limb(S, leg, a[0], x, yaw=a[1], toe=a[2])
                miss.update({j: T[j][1] @ S[j][1].T for j in SA.LIMB[leg][:3]})
        out.append(miss)
    return out


def part_of(R, u):
    """The turn R, a part `u` of it."""
    return SA.q_to_R(SA.slerp(np.array([0, 0, 0, 1.0]), SA.R_to_q(R), u))


def at(keys, ts, Q, P, t, miss=None):
    """The body at the time `t` of the keys [(t, T, spec)]: the joints on curves; a foot planted in two keys is solved between
    them where it stands, or on its way through the air from one spot to the other."""
    t = min(max(t, ts[0]), ts[-1]); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t - ts[i]) / h; T = {}
    ease = keys[i + 1][2].get("in")                 # how the body goes INTO a pose: a stroke gathers speed all the way
    v = u ** ease if ease else u
    for j in JN:
        q = SA.slerp(Q[j][i], Q[j][i + 1], v) if ease else hermite(Q[j], ts, i, u, h); T[j] = (np.zeros(3), SA.q_to_R(q / np.linalg.norm(q)))
    T["Root"] = (P[i] + (P[i + 1] - P[i]) * v if ease else hermite(P, ts, i, u, h), T["Root"][1])
    s = v if ease else u * u * (3 - 2 * u)
    for leg in ("RL", "LL"):
        sa, sb = keys[i][2], keys[i + 1][2]; a, b = SA._plant(sa, leg), SA._plant(sb, leg); xa, xb = keys[i][1]["_x"].get(leg), keys[i + 1][1]["_x"].get(leg)
        if a is not None and b is not None and xa is not None and xb is not None:
            tgt = a[0] + (b[0] - a[0]) * s; far = float(np.hypot(*(BALL(b) - BALL(a))[[0, 2]])); up = sb[leg].get("step", min(.5, .2 + far * .3) if far > .15 else 0)
            if up:                                      # (a foot has no time to rise in a step of two frames: it is drawn over the ground)
                tgt = tgt + np.array([0, min(up, 2.4 * h) * math.sin(math.pi * s), 0])
            turn = (b[1] - a[1] + 180) % 360 - 180                      # (the short way round)
            SA.solve_limb(T, leg, tgt, xa + (xb - xa) * s, yaw=a[1] + turn * s, toe=a[2] + (b[2] - a[2]) * s)
            if miss:
                for j in SA.LIMB[leg][:3]:
                    T[j] = (T[j][0], part_of(miss[i][j], 1 - s) @ part_of(miss[i + 1][j], s) @ T[j][1])
        elif not (sa.get("air") and sb.get("air")):
            part = "RightFoot" if leg == "RL" else "LeftFoot"; R, p = SA.fk(T)[part]; low = float((p + (R @ SA._rig().corners[part].T).T)[:, 1].min())
            if low < SA.FLOOR:
                x = xa + (xb - xa) * s if xa is not None and xb is not None else (xb if xa is None else xa); SA.solve_limb(T, leg, p + np.array([0, SA.FLOOR - low + .02, 0]), x, orient=False)
    return T


def moving(keys):
    """The body at any time of the keys."""
    ts = [k[0] for k in keys]; Q, P = quats(keys); miss = exact(keys)
    return lambda t: at(keys, ts, Q, P, t, miss)


def spotted(T):
    """The spec of a body in the middle of a move: its feet where they are, on the ground or stepping over it (not a leg thrown)."""
    W = SA.fk(T); spec = {}
    for leg, part in (("RL", "RightFoot"), ("LL", "LeftFoot")):
        R, p = W[part]; low = float((p + (R @ SA._rig().corners[part].T).T)[:, 1].min()); f, up = -R[:, 2], R[:, 1]
        if low < SA.FLOOR + .6:
            a = math.atan2(f[1], up[1]); h = math.cos(a) * f[[0, 2]] - math.sin(a) * up[[0, 2]]              # (a heel in the air: the sole's own up says where it heads)
            s = {"foot": [float(p[0]), float(p[2])], "yaw": math.degrees(math.atan2(-h[0], -h[1])), "toe": math.degrees(a)}; s["lift"] = float(p[1]) - SA.sole_y(s); spec[leg] = s
    return spec


def angles_of(T, leg, like):
    """The leg's angles (what solve_limb works on) that make the leg of the pose T."""
    from scipy.optimize import least_squares
    want = [T[j][1] for j in SA.LIMB[leg][:3]]
    def res(x):
        got = SA._limb_T(leg, x); return np.concatenate([(got[j][1] - w).ravel() for j, w in zip(SA.LIMB[leg][:3], want)])
    lo, hi = np.array([-170, -60, -90, 0, -60, -30.0]), np.array([170, 120, 90, 150, 60, 30.0])          # solve_limb's own bounds
    tries = [least_squares(res, np.clip(np.array(x, float), lo + 1e-3, hi - 1e-3), bounds=(lo, hi), x_scale=10.0, max_nfev=120) for x in (like, [30, 10, 0, 40, 0, 0], [-20, 10, 0, 40, 0, 0])]
    return min(tries, key=lambda r: r.cost).x


# ------------------------------------------------------------------ a phrase
def order(kit, times):
    return ("Light1", "Light2", "Light4", "Light5", "Light3") if times[kit]["length"] == 5 else ("Light1", "Light2", "Light4", "Light3")


def solved(spec):
    """A pose's body. A foot left far behind a low body goes up on its toes: as far as the ankle asks for."""
    spec = copy.deepcopy(spec)
    for _ in range(9):
        (kk, T, errs), = SA.resolve([dict(copy.deepcopy(spec), t=0, ease="smooth")]); again = False
        for leg in ("RL", "LL"):
            if len(spec.get(leg, {}).get("foot", [])) == 2 and T["_x"][leg][4] > 44 and spec[leg].get("toe", 0) > -66:
                spec[leg]["toe"] = spec[leg].get("toe", 0) - 7; again = True
        if not again:
            break
    return T, errs, spec


PARTS = ("wind", "hold", "cock", "hit", "thru", "stay", "back")
FAST = 34.0                                       # degrees a frame: the engine turns no joint faster (AUTHORED_SPEED, 2 200 a second)


def limb_apart(A, B, limb):
    return max(math.degrees(math.acos(max(-1, min(1, (np.trace(A[j][1].T @ B[j][1]) - 1) / 2)))) for j in SA.LIMB[limb][:2])


def poses(kit, name, far=None, book=None, base=None, parts=PARTS):
    """The solved poses of a blow. `book`, `base`, `parts`: another set of poses, over another body (p11_air.py)."""
    out = {}; book = (book or PHRASE)[kit][name]; base = base or G[kit]
    for part in parts:
        if part in book:
            pose = copy.deepcopy(book[part]); was = out.get({"thru": "hit", "stay": "thru"}.get(part)); swung = {l: pose.pop(l) for l in ("LA", "RA") if "swung" in pose.get(l, {})}
            for l in swung:                           # (an arm that sweeps on, as it is: turned about the shoulder, with nothing else moving in it)
                pose[l] = book["hit"][l]
            T, errs, spec = solved(over(base, pose))
            if was:                                   # the end of a stroke is the same arm a little further: of two ways to reach there, the nearest
                near = copy.deepcopy(pose)
                for limb in ("LA", "RA", "LL", "RL"):
                    if "hint" in near.get(limb, {}) and was[0]["_x"].get(limb) is not None:
                        near[limb]["hint"] = [float(v) for v in was[0]["_x"][limb]][:max(4, len(near[limb]["hint"]))]
                U, errs2, spec2 = solved(over(base, near)); swap = [l for l in ("LA", "RA", "LL", "RL") if limb_apart(was[0], U, l) < limb_apart(was[0], T, l) - 5 and errs2.get(l, 0) < errs.get(l, 0) + .05]
                if swap:
                    for l in swap:
                        pose[l] = near[l]
                    T, errs, spec = solved(over(base, pose))
            for l, how in swung.items():
                for j in SA.LIMB[l][:3]:
                    T[j] = was[0][j]
                up = SA.LIMB[l][0]; T[up] = (T[up][0], SA.rx(math.radians(how.get("lift", 0))) @ SA.ry(math.radians(how["swung"])) @ T[up][1]); T["_x"][l] = was[0]["_x"][l]; errs.pop(l, None)
            out[part] = (T, spec)
            for l, e in errs.items():
                if e > .1 and far is not None:
                    far.append("%s.%s %s: %s is %.2f short" % (kit, name, part, l, e))
    return out


def apart(A, B):
    """The largest turn of a joint between two poses, in degrees (the hips turn faster than a limb may)."""
    turn = lambda a, b: math.degrees(math.acos(max(-1, min(1, (np.trace(a.T @ b) - 1) / 2))))
    return max(turn(A[j][1], B[j][1]) * (.6 if j == "Root" else 1) for j in JN)


CARRY = .046                                      # seconds from the contact to the end of the stroke: where the screen freezes


def clock(p, P, S, gap, prev):
    """When each pose before the contact is reached (seconds from the start of the blow; S: the contact), and how the stroke
    gathers speed. `gap`: the seconds between the pose the blow before stopped in (`prev`) and the start of this one. The stroke
    takes the time its way asks for, the way there too: when both do not fit, they share what there is."""
    before = [k for k in ("wind", "hold", "cock") if k in p]; first, last = before[0], before[-1]; at_ = {}; push = P.get("in", 1.4)
    there = lambda A, B: 1.5 * apart(A, B) / FAST / FPS                  # on a curve that leaves and arrives at rest
    need = push * apart(p[last][0], p["hit"][0]) / FAST / FPS; come = there(prev, p[first][0]); whole = S + gap
    if len(before) == 1:
        took = min(need, whole * need / (need + come)); at_[last] = S - took
    else:
        took = min(need, whole * P.get("stroke", .45)); at_[last] = S - took; left = whole - took; mid = [there(p[u][0], p[v][0]) for u, v in zip(before, before[1:])]; k = min(1, left / (come + sum(mid)))
        t = -gap + come * k; at_[first] = t
        for name, m in zip(before[1:-1], mid):
            t += m * k; at_[name] = t
        at_[last] = max(at_[last], t + .02)
        if "hold" in before[1:] and "cock" not in p:                      # the wind-up is reached early, and settles
            at_["wind"] = min(at_["wind"], at_["hold"] - .03)
    way = apart(p[last][0], p["hit"][0]); push = max(1.0, min(P.get("in", 1.7), FAST * (S - at_[last]) * FPS / max(way, 1)))
    return at_, push


SNAP = 24.0                                       # degrees: a joint that goes there and back in two frames goes no further, or it blinks
LEAD = .03                                        # the engine runs a blow's clip this far ahead of the server (VelmoraMotionEngine)
UPPER = [j for j in JN if not any(j in SA.LIMB[leg] for leg in ("RL", "LL"))]


def within(A, W, B, t1, t2):
    """The wind-up W as far as the body has time to go: from A in `t1` seconds, then to the blow B in `t2`. Each joint winds up as
    much as it can and still be there at the contact; what it gave up, in degrees."""
    turn = lambda a, b: math.degrees(math.acos(max(-1, min(1, (np.trace(a.T @ b) - 1) / 2)))); T = dict(W); lost = 0.0; most1, most2 = FAST * t1 * FPS / 1.5, FAST * t2 * FPS
    for j in UPPER:
        easy = .6 if j == "Root" else 1; go = turn(A[j][1], W[j][1])
        for k in np.linspace(1, 0, 21):
            R = part_of(W[j][1] @ A[j][1].T, k) @ A[j][1]; then = turn(R, B[j][1]); back = turn(A[j][1], B[j][1]) < .8 * (k * go + then)
            if easy * k * go <= most1 and easy * then <= most2 and not (back and min(k * go, then) > SNAP and t1 * FPS < 2.5):
                break
        else:                                     # no time to wind up: straight to the blow
            k = 0.0; R = part_of(B[j][1] @ A[j][1].T, t1 / (t1 + t2)) @ A[j][1]; lost += max(0, easy * turn(A[j][1], B[j][1]) - most1 - most2) * 4
        T[j] = (A[j][0] + (W[j][0] - A[j][0]) * k, R); lost += (1 - k) * go
    return T, lost


def stood(T, spec, guard, g, hit):
    """The first wind-up on the feet of the stance: there is no time for a step before it (the step is the blow's), nor to go down
    further than the legs can come back from."""
    turn = lambda a, b: math.degrees(math.acos(max(-1, min(1, (np.trace(a.T @ b) - 1) / 2)))); spec = dict(spec); T = dict(T); T["_x"] = dict(T["_x"]); legs = [l for l in ("RL", "LL") if SA._plant(spec, l) is not None and l in g]
    for _ in range(8):
        far = 0
        for leg in legs:
            spec[leg] = g[leg]; a = SA._plant(g, leg); T["_x"][leg], _ = SA.solve_limb(T, leg, a[0], guard["_x"][leg], yaw=a[1], toe=a[2])
            for j in SA.LIMB[leg][:2]:
                u, v = turn(guard[j][1], T[j][1]), turn(T[j][1], hit[j][1])
                if turn(guard[j][1], hit[j][1]) < .8 * (u + v):
                    far = max(far, min(u, v))
        if far <= SNAP:
            break
        T["Root"] = (guard["Root"][0] + (T["Root"][0] - guard["Root"][0]) * .8, part_of(T["Root"][1] @ guard["Root"][1].T, .85) @ guard["Root"][1])
    return T, spec


def opened(A, p, S):
    """The first blow of a string, thrown from the stance: what shows of its wind-up is short (the clip is entered at LEAD). When it
    is reached, and how far each joint goes for the blow to be there on time."""
    best = None
    for part in np.linspace(.3, .72, 15):
        t1 = (S - LEAD) * part; T, lost = within(A, p["wind"][0], p["hit"][0], t1, S - LEAD - t1)
        if best is None or lost < best[0] - 1e-6:
            best = (lost, LEAD + t1, T)
    return best


def drawn_leg(T, leg):
    """A standing leg as the engine draws it (VelmoraMotionEngine legIK: the knees ahead of the hips, the ankle at its height), so
    that a string leaves the stance, and comes back to it, without the leg turning about itself."""
    side = 1 if leg == "RL" else -1; L1, L2 = 1.05, 1.0; H, p0 = T["Root"][1], T["Root"][0]; up, mid, end, part = SA.LIMB[leg]
    foot = SA.fk(T)[part][0]; pivot = p0 + H @ np.array([.5 * side, -.55, 0]); R = H @ T[up][1]; ankle = pivot + R @ (np.array([0, -L1, 0]) + T[mid][1] @ np.array([0, -L2, 0]))
    toe, yaw = math.asin(max(-1, min(1, -foot[1, 2]))), math.atan2(foot[0, 2], foot[2, 2]); d = H.T @ (np.array([ankle[0], -2.6, ankle[2]]) - pivot); u = d / np.linalg.norm(d); D = min(max(np.linalg.norm(d), .45), L1 + L2 - 1e-3)
    arc = lambda c: math.acos(max(-1, min(1, c))); bend = math.pi - arc((L1 * L1 + L2 * L2 - D * D) / (2 * L1 * L2)); a = arc((L1 * L1 + D * D - L2 * L2) / (2 * L1 * D))
    hint = np.array([side * .18, 0, -1.0]); hint /= np.linalg.norm(hint); w = hint - u * (hint @ u); w /= np.linalg.norm(w); y = -(u * math.cos(a) + w * math.sin(a)); x = np.cross(w, y); x /= np.linalg.norm(x); z = np.cross(x, y)
    hip = np.stack([x, y, z], 1); knee = SA.rx(-bend); return {up: hip, mid: knee, end: (hip @ knee).T @ H.T @ SA.ry(yaw) @ SA.rx(toe)}


def stance(kit, times):
    """The body as it stands in a duel (his Idle), with its feet where they are."""
    T = {}
    for j in SA.ORDER:
        m = np.array(times[kit]["stance"].get(SA.KEYS[j["name"]], [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]), float); T[j["name"]] = (m[:3] if j["name"] == "Root" else np.zeros(3), m[3:].reshape(3, 3))
    for l in ("RL", "LL"):
        for j, R in drawn_leg(T, l).items():
            T[j] = (T[j][0], R)
    spec = spotted(T); T["_x"] = {l: angles_of(T, l, [10, 5, 0, 30, 0, 0]) for l in ("RL", "LL")}
    return T, spec


def phrase(kit, times, chain=None, book=None):
    """{"Kit.Blow": {length, markers, frames}} for a string, and what could not be reached. The blows are one flow; each clip is
    its part of it, then the way back to the guard for a string that stops there. `book`: other poses than the strings'."""
    book = book or PHRASE; far = []; guard, g = stance(kit, times); keys = [(0.0, guard, g), (LEAD, guard, g)]; T0 = 0.0; blows = chain or order(kit, times); at_ = {}; gap, prev = 0.0, guard
    for name in blows:
        # (on screen both bodies hold the contact for `stop`: the next blow leaves that much earlier in the clip)
        t = times[kit]["blows"][name]; last = name == blows[-1]; S, A = t["startup"], t["active"] - (0 if last else t["stop"]); P = book[kit][name]; p = poses(kit, name, far, book)
        if name == blows[0] and "hold" not in p:
            lost, w, T = opened(guard, p, S); p["wind"] = stood(T, p["wind"][1], guard, g, p["hit"][0]); way = apart(T, p["hit"][0]); when, push = {"wind": w}, max(1.0, min(1.4, FAST * (S - w) * FPS / max(way, 1)))
        else:
            when, push = clock(p, P, S, gap, prev)
        for part in ("wind", "hold", "cock"):
            if part in p:
                keys.append((T0 + when[part], *p[part]))
        keys.append((T0 + S, p["hit"][0], dict(p["hit"][1], **{"in": push}))); keys.append((T0 + S + CARRY, *p["thru"]))
        if "stay" in p:
            keys.append((T0 + S + max(A * P.get("rest", .8), .08), *p["stay"]))
        at_[name] = (T0, S, A, min(when.values())); T0 += S + A; gap, prev = A - CARRY, p["thru"][0]
    keys.append((T0 + .3, guard, g)); body = moving(keys); out = {}
    for name in blows:
        a, S, A, wind = at_[name]; P = book[kit][name]; R = times[kit]["blows"][name]["recovery"]; last = name == blows[-1]; off = a + S + A
        here, before = body(off), body(off - 1 / FPS); spec = spotted(here); near = [k for k in keys if k[0] <= off][-1]
        here["_x"] = {l: angles_of(here, l, near[1]["_x"][l]) for l in ("RL", "LL")}; before["_x"] = here["_x"]
        n = math.ceil((S + A + max(R, .24) + (.16 if last else .08) + P.get("slow", 0)) * FPS); tail = n / FPS - S - A; end = [(off - 1 / FPS, before, spec), (off, here, spec)]
        if "back" in P:
            end.append((off + tail * P.get("back_at", .5), *poses(kit, name, None, book)["back"]))
        end.append((off + tail, *poses(kit, name, None, book)["stay"]) if P.get("keep") else (off + tail, guard, g)); let_go = moving(end)
        fr = [body(a + f / FPS) if f / FPS <= S + A else let_go(a + f / FPS) for f in range(n + 1)]
        out[kit + "." + name] = {"length": round(n / FPS, 4), "markers": {"wind": round(float(wind), 4), "contact": round(S, 4), "recover": round(S + times[kit]["blows"][name]["active"], 4)}, "frames": fr}
    return out, far


FILES = ("AuthoredJutsu46", "AuthoredJutsu46b", "AuthoredJutsu46c")      # listed in src/Client/AuthoredJutsu.luau
HEAD = "25/12: the eight strings at their own pace, each one a phrase, tools/blender/p9_strings.py (poses: p9_poses.py)"


def build(times, kits=()):
    built = {}
    for k in kits or PHRASE:
        got, far = phrase(k, times); built.update(got)
        if times[k].get("palm") and "PalmThrust" in PHRASE[k]:                  # GentleFist: the last blow once the points are closed
            other, more = phrase(k, times, chain=("Light1", "Light2", "Light4", "PalmThrust")); built[k + ".PalmThrust"] = other[k + ".PalmThrust"]; far += more
        for f in sorted(set(far)):
            print("  ", f)
    return built


def main(argv):
    out, times = argv[0], json.load(open(argv[1])); os.makedirs(out, exist_ok=True); flags = [a for a in argv[2:] if a.startswith("--")]; rest = [a for a in argv[2:] if not a.startswith("--")]
    blend = os.path.join(out, "ninja_strings.blend")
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
        print(F.measure(n, c))
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
