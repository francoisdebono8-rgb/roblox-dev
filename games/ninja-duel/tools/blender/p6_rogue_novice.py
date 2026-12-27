#!/usr/bin/env python3
"""INBOX-DEV-DEBUT-20261219 (François, 19/12: « Le premier bandit n'a pas d'identité propre, on dirait
qu'il y a un truc par-dessus l'identité de Lee » ; « l'avatar se bat en débutant, à sa façon »),
ANIMATEUR: two fighting families of their own, on the duel's skeleton (syph_author), on the
contract of the kits' (e2_strikes.blow: guard -> anticipation -> contact -> follow-through -> guard;
the markers and lengths of Leaf.Light1-3 / Leaf.Heavy, so the DEV's timings do not move).

    python3 tools/blender/p6_rogue_novice.py OUT_DIR [--write]
      --write: src/Client/AuthoredJutsu44.luau (a layer of its own, listed in AuthoredJutsu.luau)

THE BANDIT (Rogue): a street brawler, not a martial artist. Hunched, chin tucked, both fists
high and close, wide flat feet, weight back: he waits for you to come. His blows are dirty and
heavy-shouldered (a short jab, a looping hook with the whole back, a stamping shove kick, and a
two-fisted hammer from above the head). Nothing of Lee's Goken: no open hand, no lunge.
  Rogue.Guard   loop   the hunch rocks from foot to foot, the lead fist pumps
  Rogue.Light1  once   a short jab from the lead fist, the shoulder rolled over the chin
  Rogue.Light2  once   a looping rear hook: the back turns, the elbow swings wide and round
  Rogue.Light3  once   a stamping front kick, the sole pushed into the belly, arms out for balance
  Rogue.Heavy   once   both fists clasped above the head, then hammered down with the whole body
  Rogue.Hurt    once   the head snaps back, the hunch caves, the fists come back up
  Rogue.Win     once   he straightens, cracks his neck, spits aside, crosses his arms
  Rogue.Ambush  once   off his tree: a crouch on the branch, the drop with the arms spread, the
                       hard three-point landing, up into his guard (the server moves the root)

THE BEGINNER (Novice): the avatar with no kit. He does not know how to stand yet. Square feet, too
upright, fists stiff in front of the chest and too low, elbows out, leaning back from the danger.
His blows overreach and he has to catch his balance after each: clumsy, but his.
  Novice.Idle   loop   standing, relaxed, a bit lost: looks around, rubs his head, shrugs (21/12)
  Novice.Guard  loop   the stiff stance, shifting nervously, glancing at his own fists
  Novice.Light1 once   a straight punch thrown at arm's length, the body leaning after it
  Novice.Light2 once   a wide round punch with the other hand that turns him too far
  Novice.Light3 once   a low, short kick, both arms flung out to stay up
  Novice.Heavy  once   a long telegraphed haymaker from behind the hip, overcommitted, a stumble
  Novice.Hurt   once   eyes shut, the arms up over the face, a step back
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import syph_author as SA  # noqa: E402
from e2_strikes import key, merge, blow, GUARD  # noqa: E402
from e3_clips import STAND  # noqa: E402

# ------------------------------------------------------------------ the stances
GUARD["Rogue"] = {    # hunched brawler: fists high and close, chin in, wide flat feet, weight back
    "root": {"turn": -30, "pitch": 14, "sink": .5},
    "Waist": {"turn": 6, "pitch": 12},
    "Neck": {"turn": 24, "pitch": -14},
    "LL": {"foot": [-0.75, -0.55], "yaw": 20},
    "RL": {"foot": [0.8, 0.65], "yaw": -40},
    "LA": {"chest": [-0.5, 0.3, -1.35], "hint": [60, 40, 20, 120], "wrist": {"swing": 10}},
    "RA": {"chest": [0.42, 0.32, -1.1], "hint": [55, 45, -20, 135], "wrist": {"swing": 10}},
}
GUARD["Novice"] = {   # stiff, square, too upright, leaning back; fists low, elbows out
    "root": {"turn": -8, "pitch": -4, "sink": .15},
    "Waist": {"turn": 2, "pitch": -4},
    "Neck": {"turn": 6, "pitch": 4},
    "LL": {"foot": [-0.6, -0.25], "yaw": 6},
    "RL": {"foot": [0.6, 0.2], "yaw": -10},
    "LA": {"chest": [-0.4, -0.25, -1.15], "hint": [55, 55, 10, 95], "wrist": {"swing": 0}},
    "RA": {"chest": [0.4, -0.3, -1.1], "hint": [55, 55, -10, 95], "wrist": {"swing": 0}},
}

LIGHT1 = {"markers": {"contact": .0833, "recover": .1833}, "length": .3333}
LIGHT3 = {"markers": {"contact": .1, "recover": .2}, "length": .4}
HEAVY = {"markers": {"contact": .2667, "recover": .4}, "length": .6667}


def done(spec, old):
    spec["markers"] = dict(old["markers"])
    spec["length"] = old["length"]
    spec["loop"] = False
    return spec


# ------------------------------------------------------------------ THE BANDIT
def rogue_guard():
    g = GUARD["Rogue"]
    L = 1.2
    rock = {"root": {"turn": -26, "pitch": 16, "sink": .56}, "LL": {"toe": -6}, "Waist": {"turn": 2},
            "LA": {"chest": [-0.6, 0.35, -1.5], "hint": [65, 35, 20, 110], "wrist": {"swing": 10}}}
    back = {"root": {"turn": -33, "pitch": 12, "sink": .46}, "RL": {"toe": -8}, "Neck": {"turn": 28, "pitch": -12}}
    return {"keys": [key(0, g), key(L * .25, g, "smooth", **rock), key(L * .5, g), key(L * .75, g, "smooth", **back), key(L, g)],
            "length": L, "markers": {}, "loop": True}


def rogue_light1():   # short jab, the shoulder rolled over the chin
    return done(blow("Rogue", LIGHT1,
                     antic={"root": {"turn": -24, "z": 0.08}, "LA": {"chest": [-0.4, 0.4, -1.0], "hint": [60, 40, 20, 130]}},
                     hit={"root": {"turn": -40, "z": -0.25, "pitch": 16, "sink": .55}, "Waist": {"turn": -4, "pitch": 12},
                          "Neck": {"turn": 30, "pitch": -16},
                          "LA": {"hand": [-0.2, 1.55, -2.6], "hint": [92, 10, 15, 8], "wrist": {"swing": 0}}},
                     through={"root": {"turn": -42, "z": -0.3, "pitch": 17, "sink": .55}, "Waist": {"turn": -5, "pitch": 12},
                              "LA": {"hand": [-0.18, 1.55, -2.7], "hint": [92, 10, 15, 4]}}), LIGHT1)


def rogue_light2():   # the looping rear hook: the back turns, the elbow wide and round
    return done(blow("Rogue", LIGHT1,
                     antic={"root": {"turn": -45, "sink": .55}, "Waist": {"turn": 14},
                            "RA": {"chest": [1.0, 0.35, -0.2], "hint": [70, 70, -30, 100]}},
                     hit={"root": {"turn": 15, "z": -0.2, "pitch": 12, "sink": .5}, "Waist": {"turn": -16, "pitch": 12},
                          "Neck": {"turn": -6, "pitch": -14},
                          "RA": {"hand": [0.2, 1.2, -2.35], "hint": [85, 70, -10, 65], "wrist": {"swing": 10}},
                          "LA": {"chest": [-0.55, 0.3, -0.9], "hint": [55, 40, 20, 130]}},
                     through={"root": {"turn": 26, "z": -0.25, "pitch": 13, "sink": .5}, "Waist": {"turn": -20, "pitch": 12},
                              "RA": {"hand": [-0.15, 1.15, -2.25], "hint": [80, 75, -10, 70]},
                              "LA": {"chest": [-0.55, 0.3, -0.9], "hint": [55, 40, 20, 130]}},
                     antic_at=.4), LIGHT1)


def rogue_light3():   # stamping shove kick, arms out for balance
    return done(blow("Rogue", LIGHT3,
                     antic={"root": {"pitch": 2, "z": 0.2, "sink": .45}, "RL": {"swing": 80, "spread": 6, "bend": 115, "ankle": 10},
                            "LA": {"chest": [-0.7, 0.2, -1.0], "hint": [55, 50, 20, 110]}},
                     hit={"root": {"pitch": -12, "z": 0.3, "turn": -20, "sink": .4}, "Waist": {"pitch": 4},
                          "RL": {"foot": [0.4, -0.3, -2.7], "hint": [88, 6, 0, 8, -10, 0]},
                          "LA": {"swing": 40, "spread": 60, "bend": 40}, "RA": {"swing": 20, "spread": 55, "bend": 50}},
                     through={"root": {"pitch": -13, "z": 0.32, "turn": -20, "sink": .4}, "Waist": {"pitch": 4},
                              "RL": {"foot": [0.4, -0.35, -2.8], "hint": [88, 6, 0, 5, -10, 0]},
                              "LA": {"swing": 38, "spread": 62, "bend": 40}, "RA": {"swing": 18, "spread": 57, "bend": 50}}), LIGHT3)


def rogue_heavy():    # both fists clasped above the head, hammered down with the whole body
    return done(blow("Rogue", HEAVY,
                     antic={"root": {"pitch": -10, "sink": .3, "z": 0.25, "turn": -15}, "Waist": {"pitch": -12}, "Neck": {"pitch": 8},
                            "LA": {"hand": [-0.3, 2.8, 0.0], "hint": [170, 10, 10, 40]},
                            "RA": {"hand": [0.3, 2.8, 0.0], "hint": [170, 10, -10, 40]}},
                     hit={"root": {"pitch": 16, "sink": .6, "z": -0.3, "turn": -10}, "Waist": {"pitch": 16}, "Neck": {"pitch": -20},
                          "LA": {"hand": [-0.12, 0.95, -2.35], "hint": [80, 10, 10, 15]},
                          "RA": {"hand": [0.12, 0.95, -2.35], "hint": [80, 10, -10, 15]}},
                     through={"root": {"pitch": 19, "sink": .64, "z": -0.35, "turn": -10}, "Waist": {"pitch": 18}, "Neck": {"pitch": -20},
                              "LA": {"hand": [-0.12, 0.7, -2.3], "hint": [75, 10, 10, 20]},
                              "RA": {"hand": [0.12, 0.7, -2.3], "hint": [75, 10, -10, 20]}},
                     back={"root": {"pitch": 15, "sink": .55, "z": -0.15}},
                     antic_at=.6, through_dt=.08), HEAVY)


def rogue_hurt():
    g = GUARD["Rogue"]
    L = .35
    snap = {"root": {"pitch": -14, "z": 0.35, "sink": .4, "turn": -24}, "Waist": {"pitch": -10}, "Neck": {"pitch": 26, "turn": 10},
            "LA": {"swing": 20, "spread": 40, "bend": 60}, "RA": {"swing": 10, "spread": 45, "bend": 70}}
    cave = {"root": {"pitch": 22, "z": 0.25, "sink": .7}, "Waist": {"pitch": 18}, "Neck": {"pitch": -8},
            "LA": {"chest": [-0.35, 0.35, -0.85], "hint": [60, 40, 20, 140]}, "RA": {"chest": [0.3, 0.4, -0.8], "hint": [55, 45, -20, 140]}}
    return {"keys": [key(0, g), key(.06, g, "out", **snap), key(.2, g, "smooth", **cave), key(L, g)],
            "length": L, "markers": {}, "loop": False}


def rogue_win():
    L = 2.5
    up = {"root": {"sink": .05, "turn": -10}, "Neck": {"pitch": -6},
          "LL": {"foot": [-0.6, 0.0], "yaw": 14}, "RL": {"foot": [0.6, 0.1], "yaw": -16},
          "LA": {"swing": -5, "spread": 12, "bend": 20}, "RA": {"swing": -5, "spread": 12, "bend": 20}}
    neck_l = merge(up, {"Neck": {"roll": -22, "pitch": -4}, "RA": {"chest": [0.4, 0.8, -0.5], "hint": [80, 40, -30, 120]}})
    neck_r = merge(up, {"Neck": {"roll": 22, "pitch": -4}, "RA": {"chest": [0.4, 0.8, -0.5], "hint": [80, 40, -30, 130]}})
    spit = merge(up, {"root": {"turn": 15, "pitch": 8}, "Waist": {"turn": 12, "pitch": 6}, "Neck": {"turn": 45, "pitch": 18}})
    cross = merge(merge({"root": {"sink": .05, "turn": -8}, "Neck": {"pitch": -10, "turn": 8},
                         "LL": {"foot": [-0.65, 0.0], "yaw": 14}, "RL": {"foot": [0.55, 0.15], "yaw": -18}},
                        {"LA": {"chest": [0.45, -0.35, -0.8], "hint": [40, 30, 20, 120]},
                         "RA": {"chest": [-0.45, -0.25, -0.85], "hint": [40, 30, -20, 120]}}))
    g = GUARD["Rogue"]
    return {"keys": [key(0, g), key(.35, STAND, "smooth", **up), key(.7, STAND, "out", **neck_l), key(.95, STAND, "out", **neck_r),
                     key(1.3, STAND, "smooth", **spit), key(1.45, STAND, "out", **merge(spit, {"Neck": {"pitch": 26}})),
                     key(1.9, STAND, "smooth", **cross), key(L, STAND, "smooth", **merge(cross, {"Neck": {"pitch": -14, "turn": 4}}))],
            "length": L, "markers": {}, "loop": False}


def rogue_ambush():
    """Off his tree (DEV: JOUEUR-002). The server carries the root down; the body: crouched on the
    branch looking down, the spring, the drop with the arms spread wide and the knees drawn up,
    a hard three-point landing (one fist on the ground), up into his guard."""
    L = 1.3
    g = GUARD["Rogue"]
    perch = {"root": {"sink": 1.4, "pitch": 30}, "Waist": {"pitch": 16}, "Neck": {"pitch": -30},
             "LL": {"foot": [-0.6, 0.2], "yaw": 20}, "RL": {"foot": [0.6, -0.2], "yaw": -20},
             "LA": {"swing": 40, "spread": 30, "bend": 60}, "RA": {"swing": 40, "spread": 30, "bend": 60}}
    spring = {"air": True, "root": {"y": 1.4, "pitch": -6}, "Waist": {"pitch": -8}, "Neck": {"pitch": -14},
              "LL": {"swing": -20, "spread": 8, "bend": 25}, "RL": {"swing": -25, "spread": 8, "bend": 30},
              "LA": {"swing": 150, "spread": 40, "bend": 30}, "RA": {"swing": 150, "spread": 40, "bend": 30}}
    drop = {"air": True, "root": {"pitch": 10}, "Waist": {"pitch": 6}, "Neck": {"pitch": -24},
            "LL": {"swing": 70, "spread": 18, "bend": 100}, "RL": {"swing": 40, "spread": 14, "bend": 70},
            "LA": {"swing": 5, "spread": 80, "bend": 20}, "RA": {"swing": 5, "spread": 80, "bend": 20}}
    land = {"root": {"sink": 1.45, "pitch": 30, "turn": -20}, "Waist": {"pitch": 18}, "Neck": {"pitch": -36},
            "LL": {"foot": [-0.75, -0.55], "yaw": 20}, "RL": {"foot": [0.8, 0.65], "yaw": -40},
            "RA": {"hand": [0.6, -1.9, -1.4], "hint": [60, 20, -10, 20]},
            "LA": {"swing": 30, "spread": 70, "bend": 40}}
    hold = merge(land, {"root": {"sink": 1.35, "pitch": 26}, "Neck": {"pitch": -30}})
    return {"keys": [key(0, STAND, "smooth", **perch), key(.18, STAND, "in", **merge(perch, {"root": {"sink": 1.55, "pitch": 34}})),
                     key(.3, STAND, "out", **spring), key(.5, STAND, "smooth", **drop), key(.68, STAND, "in", **drop),
                     key(.84, STAND, "smooth", **land), key(1.0, STAND, "smooth", **hold), key(L, g, "smooth")],
            "length": L, "markers": {"land": .84}, "loop": False}


# ------------------------------------------------------------------ THE BEGINNER
def novice_guard():
    g = GUARD["Novice"]
    L = 1.2
    shift = {"root": {"turn": -4, "sink": .18, "x": 0.12}, "Neck": {"turn": -6, "pitch": 14},   # glances down at his fists
             "LA": {"chest": [-0.42, -0.2, -1.2], "hint": [58, 55, 10, 92]}}
    other = {"root": {"turn": -12, "sink": .13, "x": -0.1}, "Neck": {"turn": 12, "pitch": 2},
             "RA": {"chest": [0.42, -0.2, -1.2], "hint": [58, 55, -10, 92]}}
    return {"keys": [key(0, g), key(L * .3, g, "smooth", **shift), key(L * .55, g), key(L * .8, g, "smooth", **other), key(L, g)],
            "length": L, "markers": {}, "loop": True}


def novice_idle():
    """(21/12, INBOX-DEV-VILLAGE: « un vrai Novice.Idle, debout, détendu, un peu perdu ») Standing in
    the street, nobody to fight: he does not know where to stand. Weight on one hip, arms hanging,
    he looks left, up at the rooftops, over his shoulder, rubs the back of his head, shrugs."""
    L = 4.0
    base = merge(STAND, {"root": {"sink": .06, "turn": -6, "x": 0.06}, "Waist": {"turn": 3, "pitch": -2},
                         "Neck": {"pitch": 4},
                         "LL": {"foot": [-0.48, 0.02], "yaw": 4}, "RL": {"foot": [0.66, 0.14], "yaw": -16},
                         "LA": {"swing": 2, "spread": 9, "bend": 16}, "RA": {"swing": 6, "spread": 11, "bend": 12}})
    left = {"root": {"turn": -2, "x": 0.08}, "Waist": {"turn": 8}, "Neck": {"turn": 34, "pitch": 2}}
    up = {"root": {"turn": -4, "x": 0.02}, "Waist": {"turn": 2, "pitch": -5}, "Neck": {"turn": 6, "pitch": -16}}
    # (27/12, DESIGN, ENVIRONNEMENT n° 8: « la peau traverse la tunique, surtout le bras replié dans
    # le dos au repos ») the hand no longer goes round behind the head: the forearm folded behind it
    # crossed the tunic's back. He scratches the side of his head instead, the elbow out to the side,
    # the arm entirely beside the body
    back = {"root": {"turn": -12, "x": -0.05, "sink": .07}, "Waist": {"turn": -10}, "Neck": {"turn": -30, "pitch": 0},
            "RA": {"chest": [1.22, 1.3, -0.1], "hint": [120, 70, -20, 125]}}
    rub = merge(back, {"Neck": {"turn": -22, "pitch": 10},
                       "RA": {"chest": [1.2, 1.42, -0.05], "hint": [125, 70, -20, 132]}})
    shrug = {"root": {"turn": -6, "x": 0.04, "sink": .02}, "Waist": {"turn": 2, "pitch": -3}, "Neck": {"turn": 4, "pitch": 6},
             "LA": {"swing": 8, "spread": 22, "bend": 40}, "RA": {"swing": 10, "spread": 24, "bend": 42}}
    return {"keys": [key(0, base), key(.55, base, "smooth", **merge(left, {"Neck": {"turn": 12}})),
                     key(1.0, base, "smooth", **left), key(1.5, base, "smooth", **up), key(1.95, base, "smooth", **up),
                     key(2.4, base, "smooth", **back), key(2.65, base, "smooth", **rub), key(2.85, base, "smooth", **back),
                     key(3.25, base, "out", **shrug), key(3.5, base, "smooth", **shrug), key(L, base)],
            "length": L, "markers": {}, "loop": True}


def novice_light1():  # a straight punch at arm's length, the body leaning after it
    return done(blow("Novice", LIGHT1,
                     antic={"RA": {"chest": [0.5, -0.35, -0.7], "hint": [50, 50, -10, 110]}, "root": {"turn": -2}},
                     hit={"root": {"turn": 18, "z": -0.35, "pitch": 12}, "Waist": {"turn": -8, "pitch": 8}, "Neck": {"pitch": -4},
                          "RA": {"hand": [0.1, 1.35, -2.75], "hint": [90, 5, 0, 0], "wrist": {"swing": 0}},
                          "LA": {"swing": -20, "spread": 30, "bend": 40}},
                     through={"root": {"turn": 20, "z": -0.45, "pitch": 15}, "Waist": {"turn": -9, "pitch": 9},
                              "RA": {"hand": [0.12, 1.3, -2.85], "hint": [90, 5, 0, 0]},
                              "LA": {"swing": -25, "spread": 35, "bend": 35}}), LIGHT1)


def novice_light2():  # a wide round punch that turns him too far
    return done(blow("Novice", LIGHT1,
                     antic={"root": {"turn": 14}, "LA": {"chest": [-0.9, -0.15, -0.4], "hint": [50, 70, 20, 70]}},
                     hit={"root": {"turn": -35, "z": -0.2, "pitch": 6}, "Waist": {"turn": -10, "pitch": 4}, "Neck": {"turn": 10},
                          "LA": {"hand": [-0.1, 1.3, -2.35], "hint": [85, 60, 10, 30]},
                          "RA": {"swing": 10, "spread": 40, "bend": 60}},
                     through={"root": {"turn": -55, "z": -0.25, "pitch": 8}, "Waist": {"turn": -16, "pitch": 5}, "Neck": {"turn": 22},
                              "LA": {"hand": [0.1, 1.25, -2.2], "hint": [80, 65, 10, 35]},
                              "RA": {"swing": 5, "spread": 50, "bend": 55}},
                     antic_at=.6), LIGHT1)


def novice_light3():  # a low short kick, both arms flung out to stay up
    return done(blow("Novice", LIGHT3,
                     antic={"root": {"pitch": -2, "sink": .28}, "RL": {"swing": 50, "spread": 4, "bend": 85},
                            "LA": {"swing": 20, "spread": 45, "bend": 30}, "RA": {"swing": 20, "spread": 45, "bend": 30}},
                     hit={"root": {"pitch": -4, "sink": .3}, "Waist": {"pitch": -8},
                          "RL": {"foot": [0.25, -1.05, -2.0], "hint": [60, 4, 0, 10, -5, 0]},
                          "LA": {"swing": 15, "spread": 80, "bend": 20}, "RA": {"swing": 35, "spread": 75, "bend": 20}},
                     through={"root": {"pitch": -5, "sink": .31}, "Waist": {"pitch": -7},
                              "RL": {"foot": [0.25, -1.1, -2.1], "hint": [60, 4, 0, 8, -5, 0]},
                              "LA": {"swing": 10, "spread": 85, "bend": 15}, "RA": {"swing": 40, "spread": 70, "bend": 20}}), LIGHT3)


def novice_heavy():   # long telegraphed haymaker from behind the hip, overcommitted, a stumble
    return done(blow("Novice", HEAVY,
                     antic={"root": {"turn": 40, "pitch": -6, "z": 0.2}, "Waist": {"turn": 15, "pitch": -6}, "Neck": {"turn": -30},
                            "RA": {"chest": [0.8, -0.9, 0.6], "hint": [-20, 30, -10, 40]},
                            "LA": {"chest": [-0.6, 0.0, -1.3], "hint": [70, 40, 10, 60]}},
                     hit={"root": {"turn": -15, "z": -0.45, "pitch": 10, "sink": .3}, "Waist": {"turn": -10, "pitch": 8}, "Neck": {"turn": 8, "pitch": -6},
                          "RA": {"hand": [0.45, 0.7, -2.6], "hint": [88, 25, 0, 12]},
                          "LA": {"swing": -40, "spread": 30, "bend": 30}},
                     through={"root": {"turn": -30, "z": -0.65, "pitch": 14, "sink": .35}, "Waist": {"turn": -14, "pitch": 10},
                              "RA": {"hand": [0.4, 0.45, -2.5], "hint": [80, 30, 0, 20]},
                              "LA": {"swing": -55, "spread": 45, "bend": 25}},
                     back={"root": {"turn": -15, "z": -0.6, "pitch": 14, "sink": .3},
                           "LA": {"swing": 10, "spread": 60, "bend": 30}, "RA": {"swing": 10, "spread": 55, "bend": 40}},
                     antic_at=.5, through_dt=.1), HEAVY)


def novice_hurt():
    g = GUARD["Novice"]
    L = .35
    cover = {"root": {"pitch": -10, "z": 0.4, "turn": -15}, "Waist": {"pitch": -8}, "Neck": {"pitch": 12, "turn": 15},
             "LA": {"chest": [-0.15, 0.75, -0.75], "hint": [90, 40, 20, 140]}, "RA": {"chest": [0.15, 0.7, -0.7], "hint": [90, 40, -20, 140]}}
    back = merge(cover, {"root": {"pitch": -4, "z": 0.3, "sink": .25}, "Neck": {"pitch": 6}})
    return {"keys": [key(0, g), key(.07, g, "out", **cover), key(.22, g, "smooth", **back), key(L, g)],
            "length": L, "markers": {}, "loop": False}


def all_specs():
    return {"Rogue.Guard": rogue_guard(), "Rogue.Light1": rogue_light1(), "Rogue.Light2": rogue_light2(),
            "Rogue.Light3": rogue_light3(), "Rogue.Heavy": rogue_heavy(), "Rogue.Hurt": rogue_hurt(),
            "Rogue.Win": rogue_win(), "Rogue.Ambush": rogue_ambush(),
            "Novice.Guard": novice_guard(), "Novice.Idle": novice_idle(), "Novice.Light1": novice_light1(), "Novice.Light2": novice_light2(),
            "Novice.Light3": novice_light3(), "Novice.Heavy": novice_heavy(), "Novice.Hurt": novice_hurt()}


def main(out_dir, write=False, only=None):
    os.makedirs(out_dir, exist_ok=True)
    built, rows = {}, []
    for name, spec in all_specs().items():
        if only and name not in only:
            continue
        clip, errs = SA.make_clip(dict(spec), None)
        clip["markers"] = dict(spec.get("markers") or {})
        g = SA.grade(name, clip)
        times = sorted({round(k["t"], 4) for k in spec["keys"]})
        SA.sheet(clip, os.path.join(out_dir, "sheet_%s.png" % name), "%s  %.1f" % (name, g["score"]), times)
        rows.append({"name": name, "score": g["score"], "why": g["why"], "errs": errs})
        print("%-16s %4.1f  %s %s" % (name, g["score"], " ; ".join(g["why"])[:140], errs or ""), flush=True)
        built[name] = clip
    json.dump(rows, open(os.path.join(out_dir, "grades.json"), "w"), indent=1, ensure_ascii=False)
    if write:
        path = os.path.join(HERE, "..", "..", "src", "Client", "AuthoredJutsu44.luau")
        open(path, "w").write(SA.to_luau(built, "INBOX-DEV-DEBUT-20261219: the bandit (Rogue) and the beginner (Novice), tools/blender/p6_rogue_novice.py"))
        print("wrote AuthoredJutsu44", len(built))


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    main(a[0], "--write" in sys.argv)
