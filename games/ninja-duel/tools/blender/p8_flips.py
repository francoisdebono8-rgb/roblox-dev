"""The ninja's figures in the air, from real acrobats, reworked in Blender (25/12, DEV; François: « pour les saltos,
j'aimerais de vraies animations ninja retravaillées dans Blender »). They replace those of the same morning, written pose
by pose, whose limbs were still while the body turned.

    python3 tools/blender/p8_flips.py OUT_DIR [--write] [name ...]
      OUT_DIR/ninja_flips.blend   the body of the game (fifteen bones, its boxes), one Action a clip, its keys on the
                                  poses below, markers "spin" and "open"
                                  (to look at them moving: tools/blender/p8_film.py)
      --write                     src/Client/AuthoredJutsu45.luau and 45b, read back from Blender
    python3 tools/blender/p8_flips.py OUT_DIR --from FILE.blend --write
                                  the clips of a file reworked by hand in Blender (the same Actions)

How a figure is made: key poses taken from a recording (tools/blender/cmu_body.py), pushed further (a tighter ball, the
legs split, one never like the other: what makes a ninja of an athlete), a launch before them and a way down after them of
its own, curves through all of it. Seen in the anime before writing: the body is never symmetrical, the legs go one ahead
and one behind while he is upside down, the arms trail, the turn is very quick and what is held is the way out of it.

  Parkour.Fly.Front Back Double    the ball: forward (the gymnast's back somersault run backwards in time), backward, twice
  Parkour.Fly.Aerial Side          the wheels without hands, over one shoulder, off one leg
  Parkour.Fly.Butterfly Cork Twist flat like a blade; backward with a whole twist; upright, a kick thrown round
  Parkour.Fly.Layout Flash         stretched backward, arms like wings; the same, the legs in scissors
  Parkour.Fly.Glide Dive           a runner's leap, arms swept back; head first, then the ball
  Parkour.Fly.Roll                 the roll over one shoulder of a runner who lands
  Parkour.Fly.LandThree LandSkid LandSquat   a hand on the ground and a leg stretched; side on, braking; on both heels
"""
import json
import math
import os
import re
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cmu_body as CB  # noqa: E402
import syph_author as SA  # noqa: E402

FPS, PRE = 60, "Lion.Parkour.Fly."
JN = CB.JN


# ------------------------------------------------------------------ the poses written by hand
def P(root=(0,), waist=(0,), neck=(0,), LL=None, RL=None, LA=None, RA=None):
    leg = lambda v: dict(zip(("swing", "spread", "bend", "ankle"), v))
    up = lambda v: dict(zip(("pitch", "lean", "turn"), v))
    arm = lambda v: dict(zip(("swing", "spread", "bend"), v))
    return {"root": up(root), "Waist": up(waist), "Neck": up(neck), "LL": leg(LL), "RL": leg(RL), "LA": arm(LA), "RA": arm(RA)}


def mirrored(p):
    flip = lambda d: dict(d, lean=-d.get("lean", 0), turn=-d.get("turn", 0))
    return {"root": flip(p["root"]), "Waist": flip(p["Waist"]), "Neck": flip(p["Neck"]), "LL": p["RL"], "RL": p["LL"], "LA": p["RA"], "RA": p["LA"]}


def pitched(p, pitch):
    q = {k: dict(v) for k, v in p.items()}; q["root"]["pitch"] = pitch
    return q


# off the ground
RUN = P((14,), (8,), (-20,), LL=(-36, 4, 16, -46), RL=(98, 5, 112, -16), LA=(-56, 26, 16), RA=(-48, 34, 24))              # a knee driven, the arms left behind
RUN2 = P((8, 0, -10), (4, 0, -14), (-14,), LL=(-30, 5, 12, -46), RL=(84, 6, 98, -14), LA=(96, 22, 46), RA=(-62, 30, 30))    # one arm thrown ahead
JUMP = P((-6,), (-8,), (-10,), LL=(-10, 6, 10, -44), RL=(20, 7, 42, -34), LA=(146, 44, 26), RA=(108, 54, 34))              # both arms thrown up, one higher
THROWR = P((22, 0, -8), (12, 0, -8), (-12,), LL=(-4, 6, 16, -44), RL=(-34, 8, 26, -40), LA=(96, 30, 40), RA=(70, 40, 40))   # off the left foot, the right leg thrown behind
KNEEUP = P((-4, 10, 0), (-6, 4, 0), (-6,), LL=(-8, 8, 12, -46), RL=(64, 20, 84, -30), LA=(104, 54, 52), RA=(96, 34, 44))    # a knee driven up, the arms thrown round
RUNL, JUMP2, THROWL = mirrored(RUN), mirrored(JUMP), mirrored(THROWR)
PUSHOFF = P((26,), (10,), (-18,), LL=(78, 6, 92, -10), RL=(-26, 5, 24, -30), LA=(-40, 24, 40), RA=(46, 18, 70))             # out of the roll, the first stride of the run
# in the air
WIDE = P((6, 0, 4), (4, 0, 6), (14,), LL=(66, 8, 92, -14), RL=(4, 7, 20, -30), LA=(26, 104, 20), RA=(-34, 72, 26))
WING = P((22,), (10,), (4,), LL=(16, 8, 40, -28), RL=(-16, 8, 52, -34), LA=(-44, 72, 14), RA=(-56, 56, 18))
SCIS = P((10, 0, -6), (10, 0, -10), (10,), LL=(56, 7, 42, -22), RL=(-34, 7, 44, -36), LA=(-40, 48, 30), RA=(72, 40, 40))
STAR = P((2, -6, 0), (-4, -6, 0), (12, 6, 0), LL=(20, 34, 40, -24), RL=(8, 22, 16, -34), LA=(10, 128, 14), RA=(10, 88, 22))
SWEPT = P((26,), (8,), (-24,), LL=(74, 6, 74, -20), RL=(-52, 6, 46, -44), LA=(-62, 34, 10), RA=(-70, 26, 12))
SWEPT2 = P((30, 0, 6), (10, 0, 8), (-28,), LL=(82, 6, 96, -18), RL=(-44, 6, 70, -44), LA=(-52, 48, 14), RA=(-64, 40, 14))
HAWK = P((60,), (-4,), (-34,), LL=(-18, 6, 14, -44), RL=(-4, 6, 40, -44), LA=(-54, 32, 8), RA=(-60, 26, 10))
HAWK2 = P((96,), (2,), (-36,), LL=(-10, 6, 22, -44), RL=(6, 6, 58, -44), LA=(-46, 44, 10), RA=(-56, 34, 12))
SWALLOW = P((0,), (-6,), (-6,), LL=(6, 5, 10, -44), RL=(18, 5, 26, -44), LA=(40, 96, 12), RA=(20, 84, 16))
ARCH = P((0,), (-16,), (-22,), LL=(-2, 5, 34, -44), RL=(10, 6, 52, -44), LA=(60, 88, 18), RA=(30, 80, 22))
HOLLOW = P((0,), (12,), (16,), LL=(40, 6, 18, -36), RL=(30, 6, 30, -36), LA=(34, 88, 20), RA=(16, 78, 24))
KICK1 = P((0,), (-10,), (-14,), LL=(64, 5, 6, -44), RL=(-44, 6, 30, -44), LA=(30, 80, 16), RA=(-20, 70, 30))
KICK2 = P((0,), (-6,), (-10,), LL=(84, 5, 8, -44), RL=(-30, 6, 44, -44), LA=(20, 92, 14), RA=(-30, 76, 24))
KICK3 = P((0,), (4,), (0,), LL=(62, 6, 16, -40), RL=(-6, 6, 60, -40), LA=(24, 98, 16), RA=(-24, 84, 24))
# the feet find the ground, five ways
DOWN = P((12,), (12,), (6,), LL=(38, 11, 46, -8), RL=(20, 10, 32, -16), LA=(14, 62, 30), RA=(-24, 46, 36))
DOWNR = P((10, 0, 6), (12, 0, 8), (8,), LL=(6, 8, 14, -26), RL=(66, 9, 86, -8), LA=(52, 34, 54), RA=(-42, 42, 28))
DOWNL = mirrored(DOWNR)
DOWNW = P((8, -7, 16), (10, -4, 10), (10, 0, -16), LL=(28, 26, 32, -14), RL=(12, 22, 20, -20), LA=(26, 98, 22), RA=(34, 36, 62))
DOWNC = P((16,), (12,), (2,), LL=(34, 6, 42, -12), RL=(28, 6, 38, -14), LA=(-40, 70, 14), RA=(-48, 58, 18))


# ------------------------------------------------------------------ what is added to a recording: (joint, axis, degrees, from, whole, until, gone)
def ball(a, b, c, d, hip=30, knee=16, chin=16, split=0):
    """The ball drawn tighter; `split`: one leg left behind the other."""
    out = [("Neck", "pitch", chin, a, b, c, d), ("Waist", "pitch", 10, a, b, c, d)]
    for s, k in (("Left", split * .3), ("Right", -split)):
        out += [(s + "Hip", "swing", hip + k, a, b, c, d), (s + "Knee", "bend", knee + (split * .5 if s == "Right" else 0), a, b, c, d)]
    return out


def drift(a, b, deg=14):
    """The arms lifted by the air as he comes down."""
    return [("LeftShoulder", "spread", deg, a, b, b + 9, b + 10), ("RightShoulder", "spread", deg * .8, a, b, b + 9, b + 10)]


# (the recording loses his right leg for a tenth of a second: it follows the left one)
LOST = {"RL": (86, 14, 112, -34)}
LS, RS, LH, RH, LK, RK = ("LeftShoulder", "RightShoulder", "LeftHip", "RightHip", "LeftKnee", "RightKnee")
# keys: (second of the clip, second of the recording | pose | ("limbs", second, the body's turn), {what this key adds})
FIG = {
    "Back": dict(take="back", length=.96, spin=.18, open=.60,
        keys=[(0, JUMP), (.10, 21.37), (.18, 21.405), (.245, 21.45), (.30, 21.49), (.355, 21.525), (.41, 21.565), (.465, 21.605), (.52, 21.64),
              (.60, pitched(WIDE, -332)), (.76, pitched(WIDE, -350)), (.96, pitched(DOWN, -350))],
        more=ball(.2, .30, .43, .55, split=30) + drift(.6, .9)),
    "Front": dict(take="back", length=.94, spin=.18, open=.58,
        keys=[(0, RUN2), (.10, pitched(RUN2, 26), {(LS, "swing"): 26, (RH, "swing"): -14, (LH, "swing"): 30}), (.19, 21.69, {(LS, "swing"): 40}),
              (.235, 21.655), (.29, 21.61), (.34, 21.57), (.385, 21.535), (.43, 21.50), (.49, 21.455), (.58, pitched(WING, -22)), (.72, pitched(WING, 8)), (.94, DOWNC)],
        more=ball(.2, .27, .40, .50, split=22) + drift(.6, .9)),
    "Double": dict(take="back", length=1.24, spin=.20, open=.88,
        keys=[(0, JUMP), (.10, pitched(JUMP, 24)), (.20, 21.69, {(LS, "swing"): 40}), (.255, 21.655), (.30, 21.61), (.34, 21.57), (.38, 21.535), (.42, 21.50),
              (.46, ("limbs", 21.53, -55)), (.50, ("limbs", 21.54, -15)), (.54, ("limbs", 21.55, 25)), (.58, ("limbs", 21.56, 66)), (.62, ("limbs", 21.56, 108)),
              (.66, ("limbs", 21.55, 150)), (.70, 21.53), (.745, 21.49), (.79, 21.455), (.88, pitched(STAR, -18)), (1.0, pitched(STAR, 2)), (1.24, DOWNW)],
        more=ball(.22, .30, .68, .78, hip=32, knee=18, split=8) + drift(.95, 1.2, 12)),
    "Aerial": dict(take="wheel", length=.94, spin=.16, open=.58,
        keys=[(0, THROWL), (.10, 33.925, {(LH, "swing"): -30}), (.16, 33.955), (.225, 34.00), (.28, 34.04), (.335, 34.08), (.39, 34.12), (.445, 34.16), (.505, 34.20),
              (.58, 34.25), (.70, 34.30), (.94, DOWNL)],
        more=[(LH, "swing", -30, .14, .22, .34, .46), (RH, "swing", 26, .18, .28, .42, .54), (LK, "bend", -22, .14, .22, .36, .48),
              (LS, "spread", 24, .5, .62, .74, .9), (RS, "spread", 20, .5, .62, .74, .9)]),
    "Side": dict(take="side", length=.94, spin=.16, open=.60,
        keys=[(0, THROWR), (.10, 1.62, {(LH, "swing"): -30, (LK, "bend"): -20}), (.16, 1.65), (.22, 1.685), (.275, 1.73), (.33, 1.77), (.385, 1.81), (.44, 1.855), (.50, 1.90),
              (.60, 1.965), (.74, 2.04), (.94, DOWNW)],
        more=[(RH, "spread", 18, .16, .24, .36, .5), (LH, "spread", 14, .3, .4, .5, .6), (LK, "bend", -26, .3, .4, .5, .62), (RK, "bend", -14, .16, .24, .34, .46)]),
    "Butterfly": dict(take="blade", length=.96, spin=.16, open=.62,
        keys=[(0, THROWR), (.15, .50), (.225, .54), (.285, .58), (.345, .62), (.405, .66), (.46, .695), (.515, .735), (.565, .78), (.62, .825), (.70, .89), (.80, .97), (.96, DOWNR)],
        more=[(LH, "swing", -26, .34, .44, .56, .68), (LK, "bend", -24, .34, .44, .56, .68), (RH, "swing", -18, .2, .3, .42, .54), (RK, "bend", -20, .2, .3, .42, .54),
              ("Neck", "pitch", -14, .2, .3, .5, .66)]),
    "Cork": dict(take="full", length=.98, spin=.18, open=.64,
        keys=[(0, JUMP2), (.17, 26.48), (.235, 26.515), (.29, 26.55), (.345, 26.59), (.40, 26.625), (.455, 26.66, LOST), (.51, 26.70, LOST), (.57, 26.74, LOST), (.64, 26.785),
              (.76, pitched(SCIS, -346)), (.98, DOWNL)],
        more=[(LH, "swing", -20, .3, .4, .5, .62), (RH, "swing", 20, .3, .4, .5, .62)] + drift(.8, .95, 12)),
    "Twist": dict(take="kick", length=.94, spin=.14, open=.62, lead=-20,
        keys=[(0, KNEEUP), (.14, 2.08), (.20, 2.13), (.26, 2.18), (.32, 2.23), (.38, 2.29), (.44, 2.35), (.50, 2.41), (.56, 2.47), (.62, 2.53), (.72, 2.60), (.94, DOWNW)],
        more=[("Root", "lean", -16, .1, .24, .4, .62), (RH, "swing", 22, .1, .2, .34, .46), (RK, "bend", 20, .1, .2, .34, .46), (RH, "swing", -26, .40, .52, .66, .84),
              (RK, "bend", 58, .40, .52, .66, .84), (LH, "swing", 16, .34, .44, .54, .66), (LK, "bend", -20, .34, .44, .54, .66), (LK, "bend", 40, .1, .18, .28, .38)]),
    "Layout": dict(take="long", length=1.14, spin=.20, open=.78,
        keys=[(0, JUMP), (.10, 3.95), (.20, 4.02), (.27, 4.08), (.34, 4.14, {("RightElbow", "bend"): -20}), (.42, pitched(ARCH, -150)), (.51, pitched(SWALLOW, -206)),
              (.60, pitched(SWALLOW, -258)), (.69, pitched(HOLLOW, -306)), (.78, pitched(HOLLOW, -338)), (.92, pitched(WIDE, -352)), (1.14, pitched(DOWNC, -346))],
        more=drift(.9, 1.1, 12)),
    "Flash": dict(take="flash", length=1.0, spin=.18, open=.66,
        keys=[(0, JUMP2), (.10, 4.27), (.18, 4.32), (.25, 4.39), (.31, 4.46), (.37, pitched(KICK1, -150)), (.45, pitched(KICK2, -212)), (.54, pitched(KICK3, -282)),
              (.66, pitched(SCIS, -340)), (.80, pitched(SCIS, -352)), (1.0, pitched(DOWNL, -350))],
        more=drift(.8, .95, 12)),
    "Glide": dict(length=1.0, spin=.26, open=.60,
        keys=[(0, RUNL), (.14, pitched(SWEPT, 18)), (.26, SWEPT), (.46, SWEPT2), (.62, pitched(SCIS, 18)), (.80, pitched(SCIS, 10)), (1.0, DOWNL)], more=drift(.7, .95, 10)),
    "Dive": dict(take="back", length=1.16, spin=.46, open=.86,
        keys=[(0, RUNL), (.14, pitched(SWEPT, 34)), (.30, HAWK), (.46, HAWK2), (.54, 21.60, {(LS, "swing"): 30}), (.59, 21.565), (.64, 21.53), (.69, 21.49), (.76, 21.455),
              (.86, pitched(WING, -20)), (.97, pitched(WING, 8)), (1.16, DOWN)],
        more=ball(.5, .56, .68, .78, split=18)),
    # on the ground, over one shoulder
    "Roll": dict(take="roll", length=.74, ground=True,
        keys=[(0, pitched(DOWNL, 24), {("Waist", "pitch"): 10}), (.09, .60), (.17, .71), (.24, .81), (.31, .91), (.37, 1.00), (.43, 1.08), (.50, 1.17), (.57, 1.27), (.64, 1.37), (.74, PUSHOFF)],
        more=[]),
}


# ------------------------------------------------------------------ a figure from its keys
def ramp(t, a, b, c, d):
    if t <= a or t >= d:
        return 0.0
    u = (t - a) / (b - a) if t < b else 1.0 if t <= c else (d - t) / (d - c)
    return u * u * (3 - 2 * u)


def written(p):
    T, _ = SA.build_key(dict(p, air=True)); T.pop("_x", None)
    for j in JN:
        T.setdefault(j, (np.zeros(3), np.eye(3)))
    return T


def facing(spec, take):
    """How far each recorded key is turned so that he leaves looking his way and lands looking it too, whole turns kept:
    the correction grows evenly from the first recorded key to the last."""
    ks = [(k[0], k[1]) for k in spec["keys"] if isinstance(k[1], (int, float))]
    a, b = ks[0][1], ks[-1][1]; n = max(2, int(abs(b - a) / .008)); h0 = h = CB.heading(take.at(a))
    for i in range(1, n + 1):
        h += (CB.heading(take.at(a + (b - a) * i / n)) - h + 180) % 360 - 180
    lead = spec.get("lead", 0); end = h + lead - h0
    return [ks[0][0], ks[-1][0]], [lead - h0, lead - h0 + round(end / 360) * 360 - end]


def keys_of(spec):
    take = CB.Take(spec["take"]) if "take" in spec else None
    fix = facing(spec, take) if take else None; out = []
    for k in spec["keys"]:
        t, what = k[0], k[1]; rec = isinstance(what, (int, float))
        if isinstance(what, tuple):
            T = take.at(what[1]); T["Root"] = (np.zeros(3), SA.sem_R("Root", {"pitch": what[2]}))
        else:
            T = take.at(what) if rec else written(what)
        T = dict(T)
        for name, v in (k[2] if len(k) > 2 else {}).items():
            if isinstance(name, tuple):
                CB.push(T, name[0], name[1], v)
            else:
                T.update(SA._limb_T(name, (v[0], v[1], 0, v[2], v[3], 0)))
        for j, ax, d, a, b, c, e in spec["more"]:
            w = ramp(t, a, b, c, e)
            if w:
                CB.push(T, j, ax, d * w)
        if rec:
            T["Root"] = (np.zeros(3), SA.ry(math.radians(float(np.interp(t, fix[0], fix[1])))) @ T["Root"][1])
        out.append((t, CB.fold(T)))
    return out


# ------------------------------------------------------------------ the landings: feet and hand held where they stand
FL = SA.FLOOR + .25            # a hand flat on the ground
STAND = {"root": {}, "LL": {"foot": [-.52, -.02], "yaw": 6, "hint": [4, 3, 0, 8, 0, 0]}, "RL": {"foot": [.52, .02], "yaw": -6, "hint": [4, 3, 0, 8, 0, 0]},
         "LA": {"swing": 4, "spread": 9, "bend": 14}, "RA": {"swing": 4, "spread": 9, "bend": 14}}


def K(t, ease, **k):
    return dict(k, t=t, ease=ease)


F3 = {"LL": {"foot": [-.78, -.62], "yaw": 16, "hint": [100, 14, 0, 124, 10, 0]}, "RL": {"foot": [1.2, .9], "yaw": -34, "toe": -26, "hint": [-8, 34, 0, 34, -20, 0]}}
H3 = {"hand": [.62, FL, -1.6], "hint": [92, 12, 0, 24]}
FS = {"LL": {"foot": [-.9, -1.12], "yaw": 38, "hint": [62, 26, 0, 60, 6, 0]}, "RL": {"foot": [.92, .88], "yaw": -62, "hint": [44, 30, 0, 112, 6, 0]}}
HS = {"hand": [1.5, FL + .1, 1.2], "hint": [-20, 40, 0, 20]}
FQ = {"LL": {"foot": [-.62, -.1], "yaw": 14, "hint": [96, 10, 0, 118, 10, 0]}, "RL": {"foot": [.62, .02], "yaw": -14, "hint": [96, 10, 0, 118, 10, 0]}}
S = lambda a, b, c: dict(swing=a, spread=b, bend=c)
U = lambda p=0, t=0, l=0: dict(pitch=p, turn=t, lean=l)
LAND = {
    "LandThree": dict(length=.92, keys=[
        K(0, "out", root=dict(y=-.18, pitch=14), Waist=U(10), Neck=U(6), LA=S(-10, 78, 20), RA=S(60, 30, 40), **F3),
        K(.11, "smooth", root=dict(y=-1.36, x=-.05, z=.05, pitch=40, turn=10, lean=6), Waist=U(24, 8), Neck=U(-34, -14), LA=S(-64, 62, 10), RA=H3, **F3),
        K(.20, "smooth", root=dict(y=-1.55, x=-.06, z=.06, pitch=46, turn=12, lean=7), Waist=U(27, 9), Neck=U(-46, -16), LA=S(-84, 58, 8), RA=H3, **F3),
        K(.42, "in2", root=dict(y=-1.47, x=-.06, z=.05, pitch=43, turn=11, lean=6), Waist=U(25, 8), Neck=U(-44, -15), LA=S(-72, 54, 14), RA=H3, **F3),
        K(.62, "out2", root=dict(y=-.72, z=.02, pitch=22, turn=4), Waist=U(14, 2), Neck=U(-22), LL={"foot": [-.66, -.36], "yaw": 10, "hint": [60, 8, 0, 72, 6, 0]},
          RL={"foot": [.72, .36], "yaw": -14, "toe": -10, "hint": [18, 12, 0, 46, -4, 0]}, LA=S(-28, 30, 24), RA=S(34, 16, 40)),
        K(.92, "smooth", **STAND)]),
    "LandSkid": dict(length=.86, keys=[
        K(0, "out", root=dict(y=-.2, pitch=6, turn=-24), Waist=U(8, -6), Neck=U(0, 18), LA=S(40, 70, 24), RA=S(-10, 60, 30), **FS),
        K(.12, "smooth", root=dict(y=-1.22, x=.16, z=.2, pitch=20, turn=-44, lean=-14), Waist=U(16, -14, -10), Neck=U(-12, 46), LA=S(62, 58, 26), RA=HS, **FS),
        K(.22, "smooth", root=dict(y=-1.42, x=.2, z=.26, pitch=24, turn=-48, lean=-18), Waist=U(18, -16, -13), Neck=U(-14, 50), LA=S(70, 62, 18), RA=HS, **FS),
        K(.40, "in2", root=dict(y=-1.32, x=.17, z=.22, pitch=22, turn=-44, lean=-16), Waist=U(17, -14, -11), Neck=U(-13, 46), LA=S(60, 54, 26), RA=HS, **FS),
        K(.60, "out2", root=dict(y=-.62, x=.04, z=.06, pitch=12, turn=-18), Waist=U(10, -6), Neck=U(0, 20), LL={"foot": [-.7, -.5], "yaw": 18, "hint": [44, 10, 0, 56, 6, 0]},
          RL={"foot": [.7, .4], "yaw": -26, "hint": [26, 14, 0, 58, 2, 0]}, LA=S(30, 28, 34), RA=S(-14, 30, 30)),
        K(.86, "smooth", **STAND)]),
    "LandSquat": dict(length=.74, keys=[
        K(0, "out", root=dict(y=-.15, pitch=14), Waist=U(10), Neck=U(4), LA=S(20, 70, 26), RA=S(-6, 62, 30), **FQ),
        K(.11, "smooth", root=dict(y=-1.22, z=.34, pitch=44), Waist=U(22), Neck=U(-30), LA=S(-46, 44, 12), RA=S(-54, 40, 14), **FQ),
        K(.19, "smooth", root=dict(y=-1.42, z=.42, pitch=50), Waist=U(25), Neck=U(-44), LA=S(-66, 38, 8), RA=S(-74, 34, 10), **FQ),
        K(.31, "in2", root=dict(y=-1.30, z=.38, pitch=46), Waist=U(23), Neck=U(-40), LA=S(-52, 36, 16), RA=S(-60, 32, 18), **FQ),
        K(.49, "out2", root=dict(y=-.5, z=.1, pitch=18), Waist=U(11), Neck=U(-16), LL={"foot": [-.58, -.06], "yaw": 10, "hint": [46, 6, 0, 56, 4, 0]},
          RL={"foot": [.58, .02], "yaw": -10, "hint": [46, 6, 0, 56, 4, 0]}, LA=S(26, 18, 44), RA=S(14, 20, 40)),
        K(.74, "smooth", **STAND)]),
}


def landing(spec):
    """Every frame of a landing (syph_author: the planted feet solved again between two keys)."""
    n, rows = SA.sample(SA.resolve([dict(k) for k in spec["keys"]]), spec["length"]); inv = {v: k for k, v in SA.KEYS.items()}
    return [{inv[k]: (np.array(l[i][:3]), SA.q_to_R(l[i][3:7])) if k == "Root" else (np.zeros(3), SA.q_to_R(l[i])) for k, l in rows.items()} for i in range(n)]


# ------------------------------------------------------------------ Blender
TO = np.array([[-1.0, 0, 0], [0, 0, 1.0], [0, 1.0, 0]])      # Roblox axes -> Blender's (z up, he looks at -y)
SKIN, NAVY, TRIM, RED, CLOTH, WHITE, DARK, HAIR = ((.86, .66, .46), (.03, .06, .20), (.10, .20, .55), (.50, .02, .02), (.02, .03, .09), (.80, .80, .78), (.015, .02, .05), (.10, .05, .025))
PAINT = {"Head": SKIN, "UpperTorso": NAVY, "LowerTorso": CLOTH, "UpperArm": NAVY, "LowerArm": SKIN, "Hand": SKIN, "UpperLeg": CLOTH, "LowerLeg": WHITE, "Foot": DARK}


def body(bpy):
    """The game's skeleton as an armature (a bone a part, its head on the joint) and its boxes on it."""
    from mathutils import Matrix, Vector
    W = SA.fk({}); arm = bpy.data.armatures.new("NinjaR15"); ob = bpy.data.objects.new("NinjaR15", arm); bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob; bpy.ops.object.mode_set(mode="EDIT")
    for j in SA.ORDER:
        part = j["part1"]; R, c = W[part]; pivot = c + R @ np.array(j["c1"]["pos"], float); eb = arm.edit_bones.new(part)
        eb.head = Vector(TO @ pivot); far = 2 * c - pivot if np.linalg.norm(c - pivot) > .05 else c + np.array([0, .5, 0])
        if part.endswith("Foot"):
            far = c + np.array([0, -.1, -.6])
        eb.tail = Vector(TO @ far); eb.roll = 0
        if j["part0"] != "HumanoidRootPart":
            eb.parent = arm.edit_bones[j["part0"]]
    bpy.ops.object.mode_set(mode="OBJECT")
    for part, size in SA.RIG["sizes"].items():
        R, c = W[part]; bpy.ops.mesh.primitive_cube_add(size=1); m = bpy.context.object; m.name = part
        m.scale = (size[0] * .985, size[2] * .985, size[1] * .985); bpy.ops.object.transform_apply(scale=True)
        b = m.modifiers.new("soft", "BEVEL"); b.width = .16 if part == "Head" else .09; b.segments = 3
        key = next(k for k in PAINT if part.endswith(k)); mat = bpy.data.materials.get(key) or bpy.data.materials.new(key)
        mat.diffuse_color = (*PAINT[key], 1); mat.use_nodes = True; bs = mat.node_tree.nodes.get("Principled BSDF")
        if bs:
            bs.inputs["Base Color"].default_value = (*PAINT[key], 1); bs.inputs["Roughness"].default_value = .75
        m.data.materials.append(mat); m.parent = ob; m.parent_type = "BONE"; m.parent_bone = part
        rest = ob.matrix_world @ arm.bones[part].matrix_local @ Matrix.Translation((0, arm.bones[part].length, 0))
        m.matrix_parent_inverse = rest.inverted(); m.location = Vector(TO @ c)
    dress(bpy, ob, W)
    return ob


def dress(bpy, ob, W):
    """His eyes, his hair, his belt and his headband: which way he looks and which way he turns, at a glance."""
    from mathutils import Matrix, Vector

    def piece(name, part, at, size, paint, turn=(0, 0, 0), cone=False):
        if cone:
            bpy.ops.mesh.primitive_cone_add(vertices=5, radius1=.5, radius2=0, depth=1)
        else:
            bpy.ops.mesh.primitive_cube_add(size=1)
        m = bpy.context.object; m.name = name; m.scale = size; bpy.ops.object.transform_apply(scale=True)
        if not cone:
            b = m.modifiers.new("soft", "BEVEL"); b.width = .05; b.segments = 2
        mat = bpy.data.materials.get(name.split(".")[0]) or bpy.data.materials.new(name.split(".")[0]); mat.diffuse_color = (*paint, 1); mat.use_nodes = True
        bs = mat.node_tree.nodes.get("Principled BSDF")
        if bs:
            bs.inputs["Base Color"].default_value = (*paint, 1); bs.inputs["Roughness"].default_value = .8
        m.data.materials.append(mat); bone = ob.data.bones[part]; m.parent = ob; m.parent_type = "BONE"; m.parent_bone = part
        m.matrix_parent_inverse = (ob.matrix_world @ bone.matrix_local @ Matrix.Translation((0, bone.length, 0))).inverted()
        m.location = Vector(TO @ (W[part][1] + np.array(at, float))); m.rotation_euler = turn
    for x in (-.3, .3):
        piece("Eye.%d" % (x > 0), "Head", (x, .06, -.755), (.2, .05, .34), (.01, .01, .012))
        piece("Brow.%d" % (x > 0), "Head", (x, .34, -.765), (.32, .06, .07), HAIR, (0, .22 if x > 0 else -.22, 0))
    piece("Band", "Head", (0, .52, 0), (1.56, 1.56, .2), (.02, .07, .45))
    piece("Hair", "Head", (0, .74, .02), (1.58, 1.58, .34), HAIR)
    for i in range(13):          # tufts
        a = i * 2.4; r = .2 + .5 * ((i * 7) % 5) / 5; piece("Hair.%02d" % i, "Head", (r * math.cos(a), .98, r * math.sin(a)), (.5, .5, .55), HAIR, (.5 * math.sin(a), -.5 * math.cos(a), a), True)
    piece("Belt", "LowerTorso", (0, .3, 0), (2.06, 1.08, .3), RED)
    piece("Belt.knot", "LowerTorso", (.7, .02, -.56), (.24, .08, .7), RED, (0, .12, 0))
    piece("Collar", "UpperTorso", (0, .66, 0), (1.1, 1.05, .14), TRIM)


def bone_turn(ob, part, R):
    """The turn of a pose bone (its own axes) that gives its joint the turn R (Roblox axes)."""
    from mathutils import Matrix
    B = np.array(ob.data.bones[part].matrix_local.to_3x3())
    return Matrix((B.T @ (TO @ R @ TO.T) @ B).tolist()).to_quaternion()


def curves(action):
    """The F-curves of an Action (Blender 5: in its slot's channel bag)."""
    if hasattr(action, "fcurves"):
        return list(action.fcurves)
    return [f for layer in action.layers for strip in layer.strips for bag in strip.channelbags for f in bag.fcurves]


def to_blender(built, path, pre="Fly."):
    """`built`: {name: {"length", "markers", "keys": [(t, T)], "frames": [T]}}. One Action a clip: the turns keyed on the key
    poses (the landings and the roll: every other frame), the hips' place on every frame (the body turns round its mass)."""
    import bpy
    from mathutils import Vector
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene; sc.render.fps = FPS; sc.frame_start = 0; ob = body(bpy); ob.animation_data_create()
    for pb in ob.pose.bones:
        pb.rotation_mode = "QUATERNION"
    part_of = {j["name"]: j["part1"] for j in SA.ORDER}
    for name, c in built.items():
        act = bpy.data.actions.new(pre + name); act.use_fake_user = True; ob.animation_data.action = act
        last = {}
        for t, T in c["keys"]:
            for j in JN:
                pb = ob.pose.bones[part_of[j]]; q = bone_turn(ob, pb.name, T[j][1])
                if j in last and q.dot(last[j]) < 0:
                    q.negate()
                last[j] = q; pb.rotation_quaternion = q; pb.keyframe_insert("rotation_quaternion", frame=t * FPS, group=pb.name)
        hips = ob.pose.bones["LowerTorso"]; B = np.array(ob.data.bones["LowerTorso"].matrix_local.to_3x3())
        for i, T in enumerate(c["frames"]):
            hips.location = Vector((B.T @ TO @ T["Root"][0]).tolist()); hips.keyframe_insert("location", frame=i, group="LowerTorso")
        for f in curves(act):
            for k in f.keyframe_points:
                k.interpolation = "BEZIER"; k.handle_left_type = k.handle_right_type = "AUTO"
        for m, t in c["markers"].items():
            act.pose_markers.new(m).frame = int(round(t * FPS))
        act["length"] = c["length"]; act["notes"] = json.dumps({"meta": c.get("meta", {}), "markers": c["markers"]})
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(path), compress=True)


def from_blender(path, pre="Fly."):
    """The clips read back from the Actions of a .blend, as the game plays them."""
    import bpy
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(path)); ob = bpy.data.objects["NinjaR15"]; sc = bpy.context.scene; out = {}
    order = [(j["name"], j["part0"], j["part1"]) for j in SA.ORDER]
    rest = {b.name: np.array(b.matrix_local) for b in ob.data.bones}
    for act in bpy.data.actions:
        if not act.name.startswith(pre):
            continue
        ob.animation_data.action = act
        if hasattr(ob.animation_data, "action_slot") and act.slots:
            ob.animation_data.action_slot = act.slots[0]
        length = float(act.get("length", act.frame_range[1] / FPS)); frames = []
        for i in range(int(round(length * FPS)) + 1):
            sc.frame_set(i); W, T = {"HumanoidRootPart": np.eye(3)}, {}
            for _, _, part in order:
                M = np.array(ob.pose.bones[part].matrix); W[part] = TO.T @ (M[:3, :3] @ rest[part][:3, :3].T) @ TO
            for j, p0, p1 in order:
                T[j] = (np.zeros(3), W[p0].T @ W[p1])
            hips = np.array(ob.pose.bones["LowerTorso"].matrix)[:3, 3] - rest["LowerTorso"][:3, 3]
            T["Root"] = (TO.T @ hips, T["Root"][1]); frames.append(T)
        # (Blender's markers sit on whole frames: one nobody has moved keeps its exact time)
        notes = json.loads(act.get("notes", "{}")); exact = notes.get("markers", {}); at = lambda m: exact[m.name] if m.name in exact and abs(exact[m.name] * FPS - m.frame) <= .51 else round(m.frame / FPS, 4)
        out[act.name[len(pre):]] = {"length": length, "markers": {m.name: at(m) for m in act.pose_markers}, "meta": notes.get("meta", {}), "frames": frames}
    return out


# ------------------------------------------------------------------ the whole
def splined(keys, length):
    """The keys through Blender-like curves, frame by frame (the same tangents), to place the hips before Blender has them."""
    ts = [k[0] for k in keys]; Q = {}
    for j in JN:
        q = [SA.R_to_q(k[1][j][1]) for k in keys]
        for i in range(1, len(q)):
            if np.dot(q[i], q[i - 1]) < 0:
                q[i] = -q[i]
        Q[j] = np.array(q)
    n = int(round(length * FPS)) + 1; out = []
    for f in range(n):
        t = min(length, f / FPS); i = max(0, min(len(ts) - 2, int(np.searchsorted(ts, t, side="right")) - 1)); h = ts[i + 1] - ts[i]; u = (t - ts[i]) / h; T = {}
        for j in JN:
            q = Q[j]

            def tang(m):
                if m == 0 or m == len(ts) - 1:
                    return np.zeros(4)
                ha, hb = ts[m] - ts[m - 1], ts[m + 1] - ts[m]
                return ((q[m] - q[m - 1]) / ha * hb + (q[m + 1] - q[m]) / hb * ha) / (ha + hb)
            x = (2 * u**3 - 3 * u**2 + 1) * q[i] + (u**3 - 2 * u**2 + u) * h * tang(i) + (3 * u**2 - 2 * u**3) * q[i + 1] + (u**3 - u**2) * h * tang(i + 1)
            T[j] = (np.zeros(3), SA.q_to_R(x / np.linalg.norm(x)))
        out.append(T)
    return out


def placed(T, spec):
    """Where the hips are, frame by frame: in the air round the centre of mass, the soles on the ground at the very end;
    a roll: whatever is lowest on the ground."""
    T = [CB.centred(t) for t in T]; n = len(T)
    if spec.get("ground"):
        up = np.array([SA.FLOOR - CB.lowest(t, None) for t in T]); pad = np.pad(up, 3, mode="edge")
        up = np.array([pad[i:i + 7].mean() for i in range(n)])
    else:
        i0 = int(spec["open"] * FPS); d = SA.FLOOR - CB.lowest(T[-1]); u = np.clip((np.arange(n) - i0) / (n - 1 - i0), 0, 1); up = d * u * u * (3 - 2 * u)
    for t, y in zip(T, up):
        t["Root"] = (t["Root"][0] + np.array([0, y, 0]), t["Root"][1])
    return T


def build(only=()):
    out = {}
    for name, s in FIG.items():
        if only and name not in only:
            continue
        keys = keys_of(s); frames = placed(splined(keys, s["length"]), s)
        out[name] = {"length": s["length"], "markers": {k: s[k] for k in ("spin", "open") if k in s}, "keys": keys, "frames": frames}
    for name, s in LAND.items():
        if only and name not in only:
            continue
        frames = landing(s); out[name] = {"length": s["length"], "markers": {}, "frames": frames, "keys": [(i / FPS, T) for i, T in enumerate(frames)]}
    return out


def rows(c):
    """A clip in the game's format (tools/blender/syph_author.make_clip)."""
    J = {SA.KEYS[j]: [] for j in JN}
    for T in c["frames"]:
        for j in JN:
            q = SA.R_to_q(T[j][1]); l = J[SA.KEYS[j]]; o = 3 if j == "Root" else 0
            if l and sum(q[k] * l[-1][o + k] for k in range(4)) < 0:
                q = -q
            l.append([round(float(v), 4) for v in (list(T[j][0]) if j == "Root" else []) + list(q)])
    return {"fps": FPS, "frames": len(c["frames"]), "length": round(c["length"], 4), "loop": "loop" in c["markers"], "markers": dict(c["markers"]), "meta": dict({"source": "blender", "e2": 1}, **c.get("meta", {})), "joints": J}


def measure(name, c):
    turn = lambda A, B: math.degrees(math.acos(max(-1, min(1, (np.trace(A.T @ B) - 1) / 2))))
    fast = max((turn(a[j][1], b[j][1]), j, i / FPS) for i, (a, b) in enumerate(zip(c["frames"], c["frames"][1:])) for j in JN)
    deep = max((*CB.inside(T), i / FPS) for i, T in enumerate(c["frames"]))
    return "%-10s %.2f s  soles at the end %.2f  fastest joint %d deg a frame (%s, %.2f s)  deepest limb %.2f %s" % (name, c["length"], CB.lowest(c["frames"][-1]), fast[0], fast[1], fast[2], deep[0], deep[1])


FILES = ("AuthoredJutsu45", "AuthoredJutsu45b")      # both listed in src/Client/AuthoredJutsu.luau
LIMIT = 199000                                         # Studio takes no longer script from a plugin (the hot patches): 200 000


def write(clips, files=FILES, pre=None, head="25/12: the ninja's figures in the air and the ways down, from real acrobats, tools/blender/p8_flips.py",
          credit="Motion: mocap.cs.cmu.edu (created with funding from NSF EIA-0196217), reworked in Blender."):
    """The clips in the game's sources, each file short enough for Studio."""
    pre = PRE if pre is None else pre
    luau = lambda names: re.sub(r"(?<![\d.])0\.(?=\d)", ".", SA.to_luau({pre + n: rows(clips[n]) for n in names}, head)).replace("\nreturn {", "\n-- " + credit + "\nreturn {" if credit else "\nreturn {", 1)
    parts = [[]]
    for n in sorted(clips):
        if parts[-1] and len(luau(parts[-1] + [n])) > LIMIT:
            parts.append([])
        parts[-1].append(n)
    assert len(parts) <= len(files), "the clips need %d files" % len(parts)
    for name, names in zip(files, parts + [[]] * (len(files) - len(parts))):
        text = luau(names); open(os.path.join(HERE, "..", "..", "src", "Client", name + ".luau"), "w").write(text); print("wrote", name, len(names), "clips", len(text))


def main(argv):
    out = argv[0]; os.makedirs(out, exist_ok=True); flags = [a for a in argv[1:] if a.startswith("--")]; rest = [a for a in argv[1:] if not a.startswith("--")]
    blend = os.path.join(out, "ninja_flips.blend")
    if "--from" in flags:
        blend = rest.pop(0)
    else:
        built = build(rest); to_blender(built, blend)
    clips = from_blender(blend)
    if "--from" not in flags:
        gap = max((math.degrees(math.acos(max(-1, min(1, (np.trace(a[j][1].T @ b[j][1]) - 1) / 2)))), n, j) for n in built for a, b in zip(built[n]["frames"], clips[n]["frames"]) for j in JN)
        print("Blender's curves and the ones that placed the hips: %.1f degrees apart at most (%s, %s)" % gap)
    for n, c in clips.items():
        print(measure(n, c))
    if "--write" in flags:
        write(clips)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
