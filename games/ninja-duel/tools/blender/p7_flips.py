"""The ninja's figures in the air (25/12, DEV; François: « que les saltos, ça soit moins
répétitif, qu'il y en ait plusieurs, de plusieurs formes, que ça s'adapte un peu au
mouvement »): eleven of them, shared by every kit (AuthoredMotion SHARED "Parkour"), chosen
by the way he moves (Client/HubFlips).

    python3 tools/blender/p7_flips.py OUT_DIR [--write] [name ...]
      OUT_DIR: a sheet per figure (side, front, three-quarter), and grades.json
      --write: src/Client/AuthoredJutsu45.luau

  Lion.Parkour.Fly.Front      one tucked turn forward
  Lion.Parkour.Fly.Double     two tucked turns forward (a high leap)
  Lion.Parkour.Fly.Aerial     one turn forward, the legs split like a wheel's spokes
  Lion.Parkour.Fly.Side       a cartwheel in the air, to his right (mirrored: his left)
  Lion.Parkour.Fly.Back       one tucked turn backward
  Lion.Parkour.Fly.Layout     one long turn backward, the body stretched, arms wide
  Lion.Parkour.Fly.Cork       the body laid forward, drilling round its own length
  Lion.Parkour.Fly.Butterfly  the body laid flat, turning like a blade, the legs apart
  Lion.Parkour.Fly.Dive       arms thrown back, head first, then the roll under him
  Lion.Parkour.Fly.Glide      no turn: a knee up, a leg behind, the arms swept back
  Lion.Parkour.Fly.Twist      upright, one turn and a half round himself, a knee up

Markers: "spin" and "open", where the turn starts and where it ends. A flight longer than the
clip holds the way up before "spin" and the way down after "open"; the turn keeps its own pace
(Client/HubBody.flyTime). The body turns round its belly (PIVOT), not round its hips.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import syph_author as SA  # noqa: E402
from e2_strikes import key, merge  # noqa: E402

A = {"air": True}
PIVOT = np.array([0.0, 0.62, 0.0])     # the belly, over the hips' joint

# a turn round the body's own length, after the others: "spin" (+: to his left)
_sem = SA.sem_R


def sem_R(joint, sem):
    R = _sem(joint, sem)
    if joint == "Root" and sem.get("spin"):
        R = R @ SA.ry(math.radians(sem["spin"]))
    return R


SA.sem_R = sem_R

# ------------------------------------------------------------------ the poses
# off the ground: the body long, the arms thrown up, the toes the last to leave
PUSH = {"root": {"pitch": -8}, "Waist": {"pitch": -8}, "Neck": {"pitch": -14},
        "LL": {"swing": -6, "spread": 5, "bend": 10, "ankle": -38}, "RL": {"swing": 34, "spread": 5, "bend": 62, "ankle": -20},
        "LA": {"swing": 158, "spread": 22, "bend": 14}, "RA": {"swing": 142, "spread": 28, "bend": 22}}
# the way up of a runner: one knee driven, the arms behind him
DRIVE = {"root": {"pitch": 16}, "Waist": {"pitch": 6}, "Neck": {"pitch": -20},
         "LL": {"swing": -34, "spread": 5, "bend": 26, "ankle": -40}, "RL": {"swing": 92, "spread": 6, "bend": 104, "ankle": -10},
         "LA": {"swing": -52, "spread": 26, "bend": 14}, "RA": {"swing": -58, "spread": 24, "bend": 12}}
# a ball: the knees to the chest, the hands on the shins, the chin in
BALL = {"Waist": {"pitch": 26}, "Neck": {"pitch": 26},
        "LL": {"swing": 128, "spread": 9, "bend": 142, "ankle": -18}, "RL": {"swing": 124, "spread": 9, "bend": 140, "ankle": -18},
        "LA": {"swing": 62, "spread": 24, "bend": 74}, "RA": {"swing": 62, "spread": 24, "bend": 74}}
# the way down: the feet reach for the ground, the arms out for balance
REACH = {"root": {"pitch": 4}, "Waist": {"pitch": 6}, "Neck": {"pitch": 8},
         "LL": {"swing": 42, "spread": 8, "bend": 46, "ankle": -6}, "RL": {"swing": 18, "spread": 8, "bend": 30, "ankle": -18},
         "LA": {"swing": 40, "spread": 66, "bend": 24}, "RA": {"swing": 24, "spread": 70, "bend": 24}}
# the knees gather for the landing
GATHER = {"root": {"pitch": 10}, "Waist": {"pitch": 12}, "Neck": {"pitch": 2},
          "LL": {"swing": 58, "spread": 10, "bend": 78, "ankle": 4}, "RL": {"swing": 40, "spread": 10, "bend": 66, "ankle": 0},
          "LA": {"swing": 30, "spread": 58, "bend": 34}, "RA": {"swing": 16, "spread": 62, "bend": 34}}
# a star: legs and arms apart (the wheel in the air)
STAR = {"Waist": {"pitch": 0}, "Neck": {"pitch": -6},
        "LL": {"swing": 6, "spread": 62, "bend": 6, "ankle": -36}, "RL": {"swing": -6, "spread": 62, "bend": 6, "ankle": -36},
        "LA": {"swing": 20, "spread": 118, "bend": 10}, "RA": {"swing": 20, "spread": 118, "bend": 10}}
# stretched, a little arched, the arms wide
LONG = {"Waist": {"pitch": -12}, "Neck": {"pitch": -16},
        "LL": {"swing": -14, "spread": 4, "bend": 10, "ankle": -40}, "RL": {"swing": -8, "spread": 4, "bend": 6, "ankle": -40},
        "LA": {"swing": 14, "spread": 92, "bend": 10}, "RA": {"swing": 14, "spread": 92, "bend": 10}}
# a spindle: everything along the body's axis, the arms crossed on the chest
SPINDLE = {"Waist": {"pitch": 4}, "Neck": {"pitch": 6},
           "LL": {"swing": 4, "spread": 3, "bend": 12, "ankle": -38}, "RL": {"swing": 22, "spread": 3, "bend": 58, "ankle": -34},
           "LA": {"chest": [0.42, 0.42, -0.95], "hint": [70, 0, 40, 100]}, "RA": {"chest": [-0.42, 0.2, -1.0], "hint": [60, 0, -40, 105]}}
# the legs one before, one behind (the spokes of the wheel)
SPLIT = {"Waist": {"pitch": 2}, "Neck": {"pitch": -4},
         "LL": {"swing": 84, "spread": 6, "bend": 12, "ankle": -34}, "RL": {"swing": -52, "spread": 6, "bend": 22, "ankle": -38},
         "LA": {"swing": -20, "spread": 76, "bend": 14}, "RA": {"swing": 40, "spread": 76, "bend": 14}}
SPLIT2 = merge(SPLIT, {"LL": {"swing": -30, "bend": 26}, "RL": {"swing": 74, "bend": 30}, "LA": {"swing": 40}, "RA": {"swing": -20}})
# flat like a blade, the legs open behind, the arms wide
BLADE = {"Waist": {"pitch": -14, "turn": 12}, "Neck": {"pitch": -26},
         "LL": {"swing": -26, "spread": 44, "bend": 14, "ankle": -40}, "RL": {"swing": -38, "spread": 40, "bend": 34, "ankle": -40},
         "LA": {"swing": 30, "spread": 96, "bend": 16}, "RA": {"swing": -20, "spread": 74, "bend": 40}}
# the hawk: head first, the arms swept back along him, the legs behind
HAWK = {"Waist": {"pitch": -6}, "Neck": {"pitch": -34},
        "LL": {"swing": -16, "spread": 5, "bend": 14, "ankle": -40}, "RL": {"swing": -2, "spread": 5, "bend": 36, "ankle": -40},
        "LA": {"swing": -48, "spread": 34, "bend": 8}, "RA": {"swing": -48, "spread": 34, "bend": 8}}


def fly(keys, L, spin, open_):
    return {"keys": keys, "length": L, "markers": {"spin": spin, "open": open_}, "loop": False}


def at(pose, **root):
    return merge(pose, {"root": root})


def front():
    L = .56
    return fly([key(0, PUSH, "out", **A), key(.10, at(BALL, pitch=52), "linear", **A), key(.20, at(BALL, pitch=150), "linear", **A),
                key(.30, at(BALL, pitch=248), "linear", **A), key(.40, at(REACH, pitch=340), "out", **A),
                key(L, at(GATHER, pitch=368), "smooth", **A)], L, .05, .42)


def double():
    L = .86
    keys = [key(0, PUSH, "out", **A)]
    for t, p in ((.09, 48), (.17, 140), (.245, 235), (.32, 330), (.395, 425), (.47, 520), (.55, 610)):
        keys.append(key(t, at(BALL, pitch=p), "linear", **A))
    keys += [key(.66, at(REACH, pitch=704), "out", **A), key(L, at(GATHER, pitch=728), "smooth", **A)]
    return fly(keys, L, .05, .68)


def aerial():
    L = .62
    return fly([key(0, DRIVE, "out", **A), key(.11, at(SPLIT, pitch=62), "linear", **A), key(.23, at(SPLIT, pitch=158), "linear", **A),
                key(.34, at(SPLIT2, pitch=246), "linear", **A), key(.46, at(REACH, pitch=342), "out", **A),
                key(L, at(GATHER, pitch=368), "smooth", **A)], L, .05, .48)


def side():
    L = .60
    lift = merge(PUSH, {"root": {"pitch": 0, "lean": -14}, "LA": {"swing": 40, "spread": 150}, "RA": {"swing": 20, "spread": 60}})
    return fly([key(0, lift, "out", **A), key(.11, at(STAR, lean=-66), "linear", **A), key(.22, at(STAR, lean=-160), "linear", **A),
                key(.33, at(STAR, lean=-254), "linear", **A), key(.45, at(REACH, lean=-342, pitch=4), "out", **A),
                key(L, at(GATHER, lean=-360, pitch=10), "smooth", **A)], L, .05, .47)


def back():
    L = .58
    throw = merge(PUSH, {"root": {"pitch": -16}, "Waist": {"pitch": -16}, "RL": {"swing": -4, "bend": 12, "ankle": -38}})
    return fly([key(0, throw, "out", **A), key(.11, at(BALL, pitch=-64), "linear", **A), key(.21, at(BALL, pitch=-160), "linear", **A),
                key(.31, at(BALL, pitch=-256), "linear", **A), key(.43, at(REACH, pitch=-344), "out", **A),
                key(L, at(GATHER, pitch=-352), "smooth", **A)], L, .05, .45)


def layout():
    L = .92
    throw = merge(PUSH, {"root": {"pitch": -14}, "Waist": {"pitch": -14}, "RL": {"swing": -4, "bend": 8, "ankle": -40}})
    keys = [key(0, throw, "out", **A)]
    for t, p in ((.14, -52), (.29, -130), (.43, -208), (.57, -284)):
        keys.append(key(t, at(LONG, pitch=p), "linear", **A))
    keys += [key(.72, at(REACH, pitch=-346), "out", **A), key(L, at(GATHER, pitch=-352), "smooth", **A)]
    return fly(keys, L, .08, .74)


def cork():
    L = .72
    keys = [key(0, DRIVE, "out", **A), key(.12, at(SPINDLE, pitch=58, spin=70), "linear", **A),
            key(.22, at(SPINDLE, pitch=80, spin=170), "linear", **A), key(.32, at(SPINDLE, pitch=84, spin=270), "linear", **A),
            key(.42, at(SPINDLE, pitch=74, spin=360), "linear", **A), key(.55, at(REACH, pitch=26, spin=360), "out", **A),
            key(L, at(GATHER, pitch=10, spin=360), "smooth", **A)]
    return fly(keys, L, .06, .50)


def butterfly():
    L = .70
    wind = merge(DRIVE, {"root": {"pitch": 20, "turn": -24, "lean": -10}, "LA": {"swing": 40, "spread": 80}, "RA": {"swing": -30, "spread": 60}})
    keys = [key(0, wind, "out", **A)]
    for t, turn, pitch in ((.12, 66, 66), (.23, 160, 80), (.34, 256, 78), (.44, 334, 58)):
        keys.append(key(t, at(BLADE, turn=turn, pitch=pitch), "linear", **A))
    keys += [key(.56, at(REACH, turn=360, pitch=16), "out", **A), key(L, at(GATHER, turn=360, pitch=10), "smooth", **A)]
    return fly(keys, L, .06, .54)


def dive():
    L = 1.0
    keys = [key(0, DRIVE, "out", **A), key(.18, at(HAWK, pitch=48), "smooth", **A), key(.38, at(HAWK, pitch=84), "smooth", **A),
            key(.52, at(HAWK, pitch=112), "in2", **A), key(.62, at(BALL, pitch=196), "linear", **A), key(.71, at(BALL, pitch=282), "linear", **A),
            key(.81, at(REACH, pitch=348), "out", **A), key(L, at(GATHER, pitch=370), "smooth", **A)]
    return fly(keys, L, .40, .83)


def glide():
    L = .80
    swap = merge(DRIVE, {"root": {"pitch": 30}, "LL": {"swing": -48, "bend": 34}, "RL": {"swing": 78, "bend": 112},
                         "LA": {"swing": -64, "spread": 30}, "RA": {"swing": -66, "spread": 30}, "Neck": {"pitch": -30}})
    pass_ = merge(DRIVE, {"root": {"pitch": 22}, "LL": {"swing": 30, "bend": 74}, "RL": {"swing": 34, "bend": 66},
                          "LA": {"swing": -30, "spread": 46, "bend": 20}, "RA": {"swing": -34, "spread": 46, "bend": 20}, "Neck": {"pitch": -14}})
    return fly([key(0, DRIVE, "out", **A), key(.24, swap, "smooth", **A), key(.46, merge(swap, {"root": {"pitch": 34}}), "smooth", **A),
                key(.62, pass_, "smooth", **A), key(L, GATHER, "smooth", **A)], L, .24, .46)


def twist():
    L = .66
    knee = {"Waist": {"pitch": 2}, "Neck": {"pitch": -4},
            "LL": {"swing": -8, "spread": 4, "bend": 12, "ankle": -40}, "RL": {"swing": 88, "spread": 4, "bend": 118, "ankle": -20},
            "LA": {"chest": [0.38, 0.4, -0.95], "hint": [70, 0, 40, 100]}, "RA": {"chest": [-0.38, 0.18, -1.0], "hint": [60, 0, -40, 105]}}
    keys = [key(0, PUSH, "out", **A)]
    for t, turn in ((.10, 80), (.19, 180), (.28, 285), (.37, 390), (.46, 480)):
        keys.append(key(t, at(knee, turn=turn, pitch=2, lean=6 if turn % 200 < 100 else -6), "linear", **A))
    # (one turn and a half and the half that brings him back to face his way)
    keys += [key(.55, at(REACH, turn=576, pitch=4), "linear", **A), key(L, at(GATHER, turn=720, pitch=10), "out", **A)]
    return fly(keys, L, .05, .58)


FIGURES = {"Front": front, "Double": double, "Aerial": aerial, "Side": side, "Back": back, "Layout": layout, "Cork": cork,
           "Butterfly": butterfly, "Dive": dive, "Glide": glide, "Twist": twist}


def about_belly(clip):
    """The turns are round the belly: the hips swing round it."""
    for row in clip["joints"]["Root"]:
        R = SA.q_to_R(row[3:7])
        p = np.array(row[:3]) + PIVOT - R @ PIVOT
        row[:3] = [round(float(v), 4) for v in p]
    return clip


def main(out_dir, write=False, only=()):
    os.makedirs(out_dir, exist_ok=True)
    built = {}
    for name, fn in FIGURES.items():
        if only and name not in only:
            continue
        spec = fn()
        clip, errs = SA.make_clip(dict(spec), None)
        clip["markers"] = dict(spec["markers"])
        about_belly(clip)
        full = "Lion.Parkour.Fly." + name
        times = sorted({round(k["t"], 4) for k in spec["keys"]})
        SA.sheet(clip, os.path.join(out_dir, "sheet_%s.png" % name), full, times, dpi=70)
        print("%-28s %.2f s  %d keys  %s" % (full, clip["length"], len(times), errs or ""))
        built[full] = clip
    if write:
        path = os.path.join(HERE, "..", "..", "src", "Client", "AuthoredJutsu45.luau")
        text = SA.to_luau(built, "25/12: the ninja's figures in the air, tools/blender/p7_flips.py")
        open(path, "w").write(text)
        print("wrote", os.path.basename(path), len(built), len(text))


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    main(a[0], "--write" in sys.argv, a[1:])
