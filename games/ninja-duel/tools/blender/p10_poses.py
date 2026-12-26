"""How each of the 35 light blows is taken: the struck body's poses (tools/blender/p10_answers.py puts them at the blows' times).

One answer per blow of p9_poses.py, in the struck one's own space: x his right, y up, -z ahead of him, where the other one
stands; `turn` > 0 to his left, `pitch` > 0 bowed, `lean` > 0 tipped to his left. For each blow:
  hit    where the blow leaves him on the instant it lands; the screen stops on it
  reel   where it throws him, his weight on the foot that catches him
  still  where the next blow of the string finds him (none: half-way back up)
  kept   the same blow on his guard: where his arms take it (`cover`, before it lands) and what it does to him (`push`)
The feet are not here: they step with the ground (p10_answers.steps), except where a blow takes one.
Generic falls and staggers of our own.
"""
from p9_poses import held, limb

# the one who is struck: any body, upright enough to be thrown, his hands up
BASE = {
    "root": {"turn": -20, "pitch": 4, "sink": .35}, "Waist": {"turn": 4, "pitch": 6}, "Neck": {"turn": 14, "pitch": -4},
    "LL": {"foot": [-.5, -.75], "yaw": 10}, "RL": {"foot": [.6, .6], "yaw": -35, "toe": -8},
    "LA": held(-.75, .25, -1.45, 70, 15, 15, 85), "RA": held(.5, .2, -1.2, 65, 20, -15, 110),
}


def r(turn=0, pitch=0, lean=0, sink=0.0, z=0.0, x=0.0, y=None):
    d = {"turn": turn, "pitch": pitch, "lean": lean, "z": z, "x": x}
    d["y" if y is not None else "sink"] = y if y is not None else sink
    return d


def w(turn=0, pitch=0, lean=0):
    return {"turn": turn, "pitch": pitch, "lean": lean}


def body(root, waist, neck, LA, RA, **more):
    return dict({"root": root, "Waist": waist, "Neck": neck, "LA": LA, "RA": RA}, **more)


# arms that no longer obey: thrown up, sent ahead by a body that leaves, hanging, flung aside, left behind
UP, UP2 = limb(150, 32, 0, 25), limb(165, 40, 0, 12)
AHEAD, AHEAD2 = limb(82, 14, 0, 30), limb(95, 22, 0, 15)
LOOSE = limb(58, 26, 0, 62)
HANG, LIMP = limb(22, 12, 0, 22), limb(4, 8, 0, 8)
OUT, OUT2 = limb(25, 70, 0, 25), limb(35, 88, 0, 12)
BEHIND = limb(-48, 32, 0, 22)
LOW_L, LOW_R = held(-.8, -.25, -1.2, 45, 15, 10, 75), held(.65, -.3, -1.05, 40, 18, -10, 90)      # the guard, half up again
FACE_L, FACE_R = held(-.2, 1.2, -1.05, 118, 12, 25, 118), held(.2, 1.2, -1.05, 118, 12, -25, 118)
BELLY_L, BELLY_R = held(-.15, -.7, -.95, 32, 10, 30, 92), held(.15, -.7, -.95, 32, 10, -30, 92)
NECK_L = held(-.55, .85, -.75, 92, 28, 20, 138)

ANSWER = {}

# ------------------------------------------------------------------ to THE AVENGER: a line each time, and he is taken by it
ANSWER["Lion"] = {
    "Light1": {      # the spear, full face: the head goes first, the rest has to follow
        "hit": body(r(-12, -5, 0, .3, .08), w(2, -12), w(10, -40), LOOSE, LOOSE),
        "reel": body(r(-6, -13, 0, .42, .3), w(6, -20), w(6, -22), AHEAD2, limb(80, 40, 0, 40)),
        "still": body(r(-16, 0, 0, .5, .1), w(4, 4), w(10, 8), LOW_L, LOOSE)},
    "Light2": {      # the cross: the chin goes round to his right, the shoulder with it, the arm is left hanging in front
        "hit": body(r(-34, -2, -6, .35, .1), w(-18, -4, -4), w(-52, -10, -10), AHEAD, BEHIND),
        "reel": body(r(-62, 6, -14, .6, .28, .15), w(-28, 10, -8), w(-40, 16, -8), AHEAD2, limb(-60, 45, 0, 15)),
        "still": body(r(-40, 14, -6, .7, .15), w(-10, 16), w(-6, 14), HANG, LOW_R)},
    "Light4": {      # under the chin: he leaves the ground by the head, wide open
        "hit": body(r(-14, -12, 0, z=.12, y=.12), w(0, -22), w(6, -55), UP, UP),
        "reel": body(r(-6, -24, 0, z=.42, y=.22), w(4, -30), w(6, -48), UP2, UP2),
        "still": body(r(-10, -8, 0, .55, .25), w(4, -12), w(8, -14), OUT, OUT)},
    "Light3": {      # the heel in the chest: he closes round it, then he is no longer there
        "hit": body(r(-8, 18, 0, .2, .45), w(0, 30), w(4, 26), AHEAD2, AHEAD2),
        "reel": body(r(0, 34, 0, z=.5, y=.35), w(0, 34), w(0, 30), limb(100, 12, 0, 8), limb(100, 12, 0, 8), RL=limb(70, 8, 0, 25, 10), LL=limb(80, 8, 0, 15, 10), air=True)},
}

# ------------------------------------------------------------------ to THE HARD WORKER: folded lower each time, then straightened by the hidden fist
ANSWER["Leaf"] = {
    "Light1": {      # the open hand under the ribs: the chest caves, the head comes forward
        "hit": body(r(-14, 6, 0, .4, .22), w(2, 20), w(6, 16), AHEAD, AHEAD),
        "reel": body(r(-10, 10, 0, .55, .4), w(2, 28), w(8, 20), AHEAD2, limb(70, 20, 0, 50)),
        "still": body(r(-16, 12, 0, .6, .25), w(4, 20), w(8, 4), LOW_L, BELLY_R)},
    "Light2": {      # the foot in the belly: the hips go, he folds over it
        "hit": body(r(-10, 26, 0, .3, .5), w(0, 40), w(4, 6), AHEAD2, AHEAD2),
        "reel": body(r(-8, 32, 0, .55, .7), w(0, 46), w(4, 14), limb(105, 12, 0, 20), limb(105, 12, 0, 20)),
        "still": body(r(-14, 28, 0, .7, .45), w(2, 38), w(4, -6), BELLY_L, BELLY_R)},
    "Light4": {      # the shin inside the knee: the front leg goes, he drops into the hole it leaves
        "hit": body(r(-16, 10, -8, .55, .1, .05), w(2, 12, 6), w(8, 14, 6), OUT, OUT),
        "reel": body(r(-8, 22, -16, 1.1, .2, .15), w(6, 20, 10), w(8, 10, 8), limb(50, 30, 0, 40), OUT2),
        "still": body(r(-14, 20, -8, 1.0, .15, .1), w(4, 18, 4), w(8, 0, 2), LOOSE, limb(34, 42, 0, 34)), "swept": "LL", "across": -.7},
    "Light5": {      # and the fist he had not seen: the head comes up out of it
        "hit": body(r(-26, 0, -4, .35, .2), w(-10, -10, -4), w(-34, -36, -6), OUT, UP),
        "reel": body(r(-44, -14, -10, .4, .35, .1), w(-18, -20, -6), w(-34, -30, -8), OUT2, UP2),
        "still": body(r(-24, -4, -4, .5, .15), w(-6, -4), w(-8, -6), OUT, LOW_R)},
    "Light3": {      # the foot across the head: it takes the head, the head takes the body round
        "hit": body(r(-52, 4, -22, .3, .1, .2), w(-28, 6, -18), w(-58, 6, -20), UP, BEHIND),
        "reel": body(r(-170, 6, -44, z=.3, x=.35, y=.35), w(-30, 14, -20), w(-46, 10, -16), OUT2, OUT2, RL=limb(-10, 24, 0, 40, -20), LL=limb(20, 38, 0, 20, -20), air=True)},
}

# ------------------------------------------------------------------ to THE YELLOW FLASH: he opens where the blade has been
ANSWER["Flashstep"] = {
    "Light1": {      # across, to his right: the shoulders follow the edge, a hand comes to his face
        "hit": body(r(-38, 0, -6, .35, .08), w(-24, -4, -6), w(-42, -8, -6), AHEAD, BEHIND),
        "reel": body(r(-56, 4, -12, .5, .22, .15), w(-30, 4, -8), w(-34, 8, -6), FACE_L, limb(-50, 55, 0, 20)),
        "still": body(r(-40, 8, -4, .55, .1), w(-14, 10), w(-10, 8), FACE_L, LOW_R)},
    "Light2": {      # up, to the sky: his chest opens with it, on his toes
        "hit": body(r(-4, -10, 6, z=.12, y=.1), w(14, -20, 6), w(22, -40, 6), LOOSE, UP),
        "reel": body(r(12, -20, 10, z=.32, y=.16), w(24, -28, 8), w(24, -38, 6), OUT, UP2),
        "still": body(r(2, -8, 4, .3, .2), w(10, -12), w(8, -14), OUT, UP)},
    "Light4": {      # down, through him: he goes down with it
        "hit": body(r(-24, 26, -6, .6, .2), w(-14, 34, -6), w(-12, 30), AHEAD, HANG),
        "reel": body(r(-40, 34, -12, 1.1, .35, .1), w(-20, 36, -8), w(-14, 18), limb(80, 10, 0, 8), limb(64, 12, 0, 6)),
        "still": body(r(-30, 28, -6, 1.0, .25), w(-10, 26), w(-4, -10), limb(72, 12, 0, 6), limb(60, 14, 0, 8))},
    "Light3": {      # the knee, his own head pulled onto it
        "hit": body(r(-10, 4, 0, z=.2, y=.1), w(0, 24), w(4, -34), AHEAD2, AHEAD2),
        "reel": body(r(-6, -34, 0, z=.4, y=.5), w(0, -26), w(0, -44), UP2, UP2, RL=limb(34, 14, 0, 40, -20), LL=limb(20, 12, 0, 55, -20), air=True)},
}

# ------------------------------------------------------------------ to THE PERFECT BROTHER: little is asked of him, a lot is taken
ANSWER["Mirage"] = {
    "Light1": {      # the back of a hand: the face is turned away, he has not understood yet
        "hit": body(r(-14, 2, 4, .35, .04), w(8, 2, 4), w(62, -4, 12), LOOSE, held(.55, .1, -1.2, 62, 20, -15, 105)),
        "reel": body(r(4, 6, 8, .45, .12, -.1), w(20, 8, 6), w(58, 10, 10), limb(20, 45, 0, 40), LOOSE),
        "still": body(r(-10, 6, 2, .45, .05), w(6, 8), w(26, 6), LOW_L, LOW_R)},
    "Light2": {      # the palm, straight: the chest stops, the rest goes on
        "hit": body(r(-12, 4, 0, .3, .3), w(2, 18), w(6, 24), AHEAD2, AHEAD2),
        "reel": body(r(-6, -4, 0, .4, .65), w(2, 10), w(6, 26), limb(98, 14, 0, 10), limb(98, 14, 0, 10)),
        "still": body(r(-14, 8, 0, .55, .35), w(4, 14), w(8, 6), LOW_L, FACE_R)},
    "Light4": {      # the edge on the collarbone: that side gives, the knee under it too
        "hit": body(r(-8, 12, 18, .6, .1, -.05), w(8, 16, 16), w(20, 12, 22), LIMP, LOOSE),
        "reel": body(r(4, 20, 26, 1.15, .2, -.15), w(14, 22, 18), w(16, 16, 14), LIMP, held(-.45, .8, -.85, 98, -14, -30, 128)),
        "still": body(r(-4, 18, 14, 1.0, .1), w(8, 18, 8), w(10, 4, 4), LIMP, held(-.45, .75, -.85, 98, -14, -30, 128))},
    "Light3": {      # the flat of the hand: he was coming up, and he is no longer there
        "hit": body(r(-8, 12, 0, .3, .42), w(0, 26), w(4, 16), AHEAD2, AHEAD2),
        "reel": body(r(0, 24, 0, z=.58, y=.28), w(0, 32), w(0, 26), limb(100, 14, 0, 8), limb(100, 14, 0, 8), RL=limb(62, 8, 0, 28, 8), LL=limb(72, 8, 0, 18, 8), air=True)},
}

# ------------------------------------------------------------------ to THE FATED GENIUS: a short jolt, and what was touched no longer answers
ANSWER["GentleFist"] = {
    "Light1": {      # a palm by his right breast: that shoulder goes, the arm drops
        "hit": body(r(-34, 0, -4, .38, .12), w(-20, 4, -4), w(4, 14, -4), LOOSE, limb(-18, 26, 0, 30)),
        "reel": body(r(-44, 2, -6, .5, .3, .08), w(-24, 6, -6), w(2, 18), LOW_L, LIMP),
        "still": body(r(-34, 6, -4, .5, .15), w(-12, 10), w(10, 6), LOW_L, LIMP)},
    "Light2": {      # the other one: the other arm
        "hit": body(r(8, 0, 6, .4, .12), w(22, 4, 6), w(-14, 14, 4), limb(-18, 26, 0, 30), LIMP),
        "reel": body(r(20, 4, 8, .55, .3, -.08), w(28, 8, 6), w(-18, 20), LIMP, LIMP),
        "still": body(r(8, 10, 4, .6, .15), w(12, 14), w(-4, 10), LIMP, LIMP)},
    "Light4": {      # low, in the belly: with two arms that hang
        "hit": body(r(-6, 24, 0, .55, .42), w(4, 36), w(0, 20), LIMP, LIMP),
        "reel": body(r(-8, 30, 0, .85, .6), w(2, 42), w(2, 26), limb(48, 10, 0, 6), limb(48, 10, 0, 6)),
        "still": body(r(-12, 26, 0, .8, .4), w(4, 34), w(4, 0), HANG, HANG)},
    "Light3": {      # both palms together: he is sent off as he stood
        "hit": body(r(-6, 2, 0, z=.4, y=.05), w(0, 22), w(0, 34), AHEAD2, AHEAD2),
        "reel": body(r(0, -16, 0, z=.6, y=.3), w(0, 14), w(0, 34), limb(105, 12, 0, 5), limb(105, 12, 0, 5), RL=limb(38, 8, 0, 12, -10), LL=limb(48, 8, 0, 8, -10), air=True)},
    "PalmThrust": {  # one, through a body whose points are closed: like a plank
        "hit": body(r(-10, -2, 0, z=.35, y=.02), w(0, 10), w(0, 28), limb(50, 10, 0, 5), limb(50, 10, 0, 5)),
        "reel": body(r(0, -30, 0, z=.5, y=.3), w(0, -4), w(0, 20), limb(70, 14, 0, 4), limb(70, 14, 0, 4), RL=limb(24, 6, 0, 4, -14), LL=limb(30, 6, 0, 4, -14), air=True)},
}

# ------------------------------------------------------------------ to THE UNTOUCHABLE: no hand reaches him; it comes from everywhere
ANSWER["Sand"] = {
    "Light1": {      # in the eyes: he bends back from it behind his arm
        "hit": body(r(-16, -8, 2, .3, .1), w(4, -12), w(18, -26, 4), held(-.1, .95, -1.35, 108, -6, 40, 88), LOOSE),
        "reel": body(r(-8, -18, 4, .4, .32), w(10, -20, 4), w(26, -14, 6), held(.05, 1.05, -1.25, 114, -8, 45, 95), OUT),
        "still": body(r(-14, -6, 2, .45, .2), w(6, -6), w(16, -4), held(-.1, .95, -1.35, 108, -6, 40, 88), LOW_R)},
    "Light2": {      # swept: both feet leave their place, to his right
        "hit": body(r(-30, 2, -20, .4, .05, .2), w(-14, 4, -16), w(-6, 0, 10), OUT2, BEHIND),
        "reel": body(r(-46, 8, -34, .75, .1, .6), w(-20, 10, -22), w(-8, 2, 24), limb(120, 60, 0, 15), limb(-20, 60, 0, 20)),
        "still": body(r(-34, 10, -14, .75, .05, .3), w(-10, 12, -6), w(4, 0, 8), OUT, LOW_R), "aside": .55},
    "Light4": {      # taken from under and lifted: his toes look for the ground
        "hit": body(r(-14, -8, 0, z=.05, y=.18), w(2, -16), w(6, -42), UP, UP),
        "reel": body(r(-10, -14, 0, z=.15, y=.45), w(2, -20), w(4, -40), UP2, UP2, RL=limb(6, 8, 0, 20, -45), LL=limb(14, 8, 0, 25, -45)),
        "still": body(r(-14, -2, 0, .6, .1), w(4, 2), w(8, -4), OUT, OUT)},
    "Light3": {      # a wave, head to foot: it opens him like a star, turns him, and goes with him
        "hit": body(r(-36, -6, -8, .2, .3), w(-14, -4, -6), w(18, -12, -4), limb(72, 82, 0, 12), limb(38, 86, 0, 12)),
        "reel": body(r(-74, -34, -16, z=.5, x=.1, y=.4), w(-20, -10, -8), w(24, -12, -6), limb(100, 88, 0, 6), limb(60, 92, 0, 6), RL=limb(38, 42, 0, 34, -10), LL=limb(64, 36, 0, 24, -10), air=True)},
}

# ------------------------------------------------------------------ to THE COPYCAT: always what he did not expect
ANSWER["Copycat"] = {
    "Light1": {      # pushed away by the face: the arms go round looking for something to hold
        "hit": body(r(-14, -8, 0, .3, .12), w(2, -14), w(8, -44), limb(100, 45, 0, 30), limb(100, 45, 0, 30)),
        "reel": body(r(-8, -22, 0, .4, .4), w(2, -24), w(6, -30), limb(150, 75, 0, 10), limb(60, 80, 0, 10)),
        "still": body(r(-14, -8, 0, .5, .25), w(4, -6), w(8, -6), limb(60, 60, 0, 30), OUT)},
    "Light2": {      # the shin under him: the front leg is not there any more
        "hit": body(r(-22, 10, 12, .55, .05, -.05), w(-4, 12, -8), w(10, 14, -6), OUT, OUT),
        "reel": body(r(-30, 18, 22, 1.05, .1, -.15), w(-8, 18, -14), w(12, 12, -10), limb(40, 40, 0, 10), OUT2),
        "still": body(r(-26, 18, 10, .95, .1), w(-4, 18, -4), w(10, 2, -2), limb(50, 25, 0, 15), LOW_R), "swept": "LL"},
    "Light4": {      # the flat of the blade in the ribs, from his right: folded sideways on it
        "hit": body(r(6, 6, 8, .4, .08, -.1), w(18, 10, -20), w(18, 8, -14), OUT, held(.75, -.5, -.6, 15, 18, -10, 95)),
        "reel": body(r(24, 12, 16, .75, .15, -.3), w(26, 16, -26), w(22, 10, -14), limb(60, 55, 0, 15), held(.7, -.55, -.6, 12, 14, -14, 100)),
        "still": body(r(8, 14, 6, .8, .1, -.1), w(12, 16, -12), w(10, -2, -4), LOW_L, held(.7, -.55, -.6, 12, 14, -14, 100))},
    "Light3": {      # the point in the chest: that side of him stops, all the rest goes on round it, and leaves
        "hit": body(r(-2, 16, 0, .3, .44), w(10, 26), w(4, 22), AHEAD2, limb(66, 22, 0, 44)),
        "reel": body(r(14, 30, 4, z=.56, y=.3), w(14, 34), w(6, 26), limb(104, 14, 0, 8), limb(88, 22, 0, 18), RL=limb(58, 10, 0, 34, 4), LL=limb(80, 8, 0, 14, 10), air=True)},
}

# ------------------------------------------------------------------ to THE LOUDMOUTH: thrown about
ANSWER["Legion"] = {
    "Light1": {      # the wide hook, from his right: head, shoulders, feet, one after the other to the left
        "hit": body(r(-4, 0, 8, .35, .08, -.05), w(14, -2, 8), w(58, -8, 14), LOOSE, AHEAD),
        "reel": body(r(24, 6, 18, .6, .2, -.3), w(26, 8, 12), w(46, 12, 10), OUT2, AHEAD2),
        "still": body(r(6, 10, 6, .6, .1, -.1), w(10, 12), w(20, 8), HANG, LOW_R)},
    "Light2": {      # the hammer from above: into his own shoulders
        "hit": body(r(-20, 16, -2, .7, .12), w(-4, 26), w(-2, 44), HANG, HANG),
        "reel": body(r(-24, 28, -4, 1.1, .3), w(-8, 38), w(-6, 40), limb(62, 12, 0, 8), limb(66, 14, 0, 8)),
        "still": body(r(-20, 22, 0, .95, .2), w(-2, 28), w(4, 10), HANG, FACE_R)},
    "Light4": {      # shoved off by the foot: he runs backwards after his balance
        "hit": body(r(-10, 14, 0, .3, .5), w(0, 30), w(4, 12), AHEAD2, AHEAD2),
        "reel": body(r(-8, -2, 0, .45, .85), w(2, 12), w(4, 14), limb(115, 40, 0, 10), limb(80, 60, 0, 10)),
        "still": body(r(-14, 6, 0, .6, .4), w(4, 12), w(8, -2), LOOSE, OUT)},
    "Light5": {      # head against head: both hands go to his nose
        "hit": body(r(-16, -6, 0, .35, .1), w(2, -10), w(8, -44), LOOSE, LOOSE),
        "reel": body(r(-10, -8, 0, .6, .35), w(4, -6), w(8, -10), FACE_L, FACE_R),
        "still": body(r(-16, 10, 0, .75, .2), w(4, 14), w(8, 16), FACE_L, FACE_R)},
    "Light3": {      # both feet: a parcel
        "hit": body(r(-6, 26, 0, .1, .6), w(0, 42), w(0, 24), AHEAD2, AHEAD2),
        "reel": body(r(0, 30, 0, z=.85, y=.55), w(0, 46), w(0, 30), limb(116, 16, 0, 5), limb(116, 16, 0, 5), RL=limb(104, 10, 0, 12, 10), LL=limb(110, 10, 0, 6, 10), air=True)},
}

# ------------------------------------------------------------------ the same blows, on a guard
# Where his arms go before it lands, and what it does to them: a guard that has seen the blow coming. (cover, how hard 1 to 3,
# which way it turns him: 1 his left, -1 his right)
HIGH_L, HIGH_R = held(-.72, 1.2, -.72, 112, 22, 10, 126), held(.72, 1.2, -.72, 112, 22, -10, 126)
CHIN_L, CHIN_R = held(-.2, .72, -1.15, 85, 8, 25, 115), held(.2, .72, -1.15, 85, 8, -25, 115)
COVER = {
    "face": body(r(-16, 6, 0, .5), w(4, 8), w(10, 14), held(-.3, 1.05, -1.12, 108, 6, 20, 118), held(.3, 1.05, -1.12, 108, 6, -20, 118)),
    "left": body(r(2, 6, 4, .5), w(8, 6, 4), w(-6, 10, 4), HIGH_L, CHIN_R),
    "right": body(r(-38, 6, -4, .5), w(-8, 6, -4), w(34, 10, -4), CHIN_L, HIGH_R),
    "under": body(r(-14, -2, 0, .45, .1), w(4, -4), w(8, -12), held(-.18, .3, -1.5, 62, 2, 30, 70), held(.18, .4, -1.42, 64, 2, -30, 74)),
    "above": body(r(-14, 4, 0, .8), w(4, 4), w(8, -6), held(-.35, 1.72, -1.05, 140, 4, 32, 66), held(.35, 1.78, -.98, 142, 4, -32, 66)),
    "chest": body(r(-16, 8, 0, .5), w(4, 10), w(10, 4), held(-.26, .45, -1.15, 80, 4, 20, 122), held(.26, .45, -1.15, 80, 4, -20, 122)),
    "ribs_l": body(r(4, 6, 10, .55), w(8, 8, 10), w(-6, 8, -8), held(-.98, -.1, -.5, 18, 12, 10, 114), CHIN_R),
    "ribs_r": body(r(-40, 6, -10, .55), w(-8, 8, -10), w(36, 8, 8), CHIN_L, held(.98, -.1, -.5, 18, 12, -10, 114)),
    "belly": body(r(-14, 14, 0, .65, .15), w(4, 18), w(8, -4), held(-.1, -.5, -1.08, 40, 4, 34, 82), held(.1, -.58, -1.0, 38, 4, -34, 86)),
    "shin": body(r(-20, 2, -4, .3, .1), w(4, 6), w(12, 6), CHIN_L, CHIN_R, LL=limb(74, 8, 0, 96, -12)),
}
KEPT = {
    "Lion": {"Light1": ("face", 1, 0), "Light2": ("left", 2, -1), "Light4": ("under", 3, 0), "Light3": ("chest", 3, 0)},
    "Leaf": {"Light1": ("chest", 1, 0), "Light2": ("belly", 2, 0), "Light4": ("shin", 2, 0), "Light5": ("face", 2, -1), "Light3": ("left", 3, -1)},
    "Flashstep": {"Light1": ("left", 1, -1), "Light2": ("chest", 2, 0), "Light4": ("above", 2, 0), "Light3": ("under", 3, 0)},
    "Mirage": {"Light1": ("right", 1, 1), "Light2": ("chest", 2, 0), "Light4": ("above", 2, 1), "Light3": ("chest", 3, 0)},
    "GentleFist": {"Light1": ("ribs_r", 1, 1), "Light2": ("ribs_l", 1, -1), "Light4": ("belly", 1, 0), "Light3": ("chest", 3, 0), "PalmThrust": ("chest", 3, 0)},
    "Sand": {"Light1": ("face", 1, 0), "Light2": ("ribs_l", 2, -1), "Light4": ("under", 2, 0), "Light3": ("face", 3, 0)},
    "Copycat": {"Light1": ("face", 1, 0), "Light2": ("shin", 2, 0), "Light4": ("ribs_r", 2, 1), "Light3": ("chest", 3, 0)},
    "Legion": {"Light1": ("right", 2, 1), "Light2": ("above", 3, 0), "Light4": ("belly", 2, 0), "Light5": ("face", 2, 0), "Light3": ("chest", 3, 0)},
}


def driven(cover, hard, side):
    """The cover, once the blow is in it: the arms are pushed home, the body gives behind them."""
    import copy
    k = copy.deepcopy(COVER[cover]); low = cover in ("belly", "shin"); up = cover == "under"; down = cover == "above"
    k["root"]["z"] = k["root"].get("z", 0) + .1 + .13 * hard; k["root"]["turn"] += side * 7 * hard; k["root"]["lean"] += side * 2.5 * hard
    k["root"]["pitch"] += (5 if low else 4 if down else -5) * hard; k["root"]["sink"] = k["root"].get("sink", 0) + (.22 if down else -.1 if up else .07) * hard
    k["Waist"]["pitch"] += (4 if low else 5 if down else -4) * hard; k["Waist"]["turn"] += side * 5 * hard; k["Neck"]["pitch"] += (-3 if low else 3 if down else -5) * hard; k["Neck"]["turn"] -= side * 4 * hard
    for arm in ("LA", "RA"):
        if "chest" in k[arm]:
            x, y, z = k[arm]["chest"]; k[arm]["chest"] = [x * (1 - .06 * hard), y + (.16 if up else -.22 if down else -.04) * hard, z + .11 * hard]
    if "LL" in k:
        k["LL"]["swing"] -= 8 * hard
    return k

# ------------------------------------------------------------------ the same blows, dodged
# What is coming decides the shape he goes in; which way is the player's (L, R his own left and right, B back, F ahead).
WAY = {"face": "past", "chest": "past", "belly": "past", "ribs_l": "past", "ribs_r": "past", "left": "under", "right": "under", "under": "back", "above": "out", "shin": "over"}
STAND = lambda x, z, yaw=0, toe=0: {"foot": [x, z], "yaw": yaw, "toe": toe}
BY_CHIN, BY_HIP = held(.35, .95, -.85, 100, 20, -20, 135), held(-.55, -.3, -1.0, 38, 18, 15, 108)
LIFTED = held(.5, 1.7, -.6, 150, 18, -10, 58)
SLIP = {
    "past": {        # a straight one: side-on, thin as a blade, it goes along his chest
        "L": body(r(-70, 4, 16, .55, .1), w(-12, 4, 10), w(62, -4, -14), BY_HIP, BY_CHIN, LL=STAND(-1.25, -.1, 50), RL=STAND(.75, .35, -20, -12)),
        "B": body(r(-62, -6, 0, .55, .3), w(-10, -4), w(56, 6), BY_HIP, BY_CHIN, LL=STAND(-.35, -1.0, 10), RL=STAND(.65, 1.05, -50, -6)),
        "F": body(r(-76, 20, 8, .7, -.2), w(-10, 8, 4), w(60, -16, -6), BY_HIP, BY_CHIN, LL=STAND(-.6, -1.5, 20), RL=STAND(.6, 1.0, -50, -30))},
    "under": {       # a round one at the head: right down, a hand to the ground
        "L": body(r(-10, 46, 14, 1.2, .1), w(-6, 26, 6), w(10, -46, -6), held(-.9, -1.3, -.7, 30, 35, 0, 30), held(.3, 1.05, -.95, 110, 14, -20, 128), LL=STAND(-1.35, -.15, 40), RL=STAND(1.15, .55, -40, -20)),
        "B": body(r(-14, 38, 0, 1.25, .35), w(0, 22), w(8, -42), held(-.5, -1.35, -1.1, 45, 12, 0, 20), limb(-30, 50, 0, 25), LL=STAND(-.7, -.95), RL=STAND(.75, 1.2, -30, -25)),
        "F": body(r(-12, 56, 0, 1.25, -.2), w(0, 22), w(8, -56), limb(-42, 28, 0, 20), limb(-38, 30, 0, 24), LL=STAND(-.5, -1.2), RL=STAND(.5, 1.45, -10, -40))},
    "back": {        # from under the chin: the head goes away with it, the back hollow
        "L": body(r(-24, -26, 10, .5, .35), w(-4, -20, 6), w(12, -26, -6), limb(-14, 40, 0, 35), limb(-20, 36, 0, 40), LL=STAND(-.75, -1.2, 10, 10), RL=STAND(.7, .75, -40)),
        "B": body(r(-18, -30, 0, .5, .45), w(0, -22), w(8, -26), limb(-22, 38, 0, 30), limb(-24, 38, 0, 34), LL=STAND(-.5, -1.0, 6, 14), RL=STAND(.6, 1.05, -35)),
        "F": body(r(-68, -6, 16, .6), w(-12, -8, 10), w(54, -8, -10), BY_HIP, limb(-20, 34, 0, 40), LL=STAND(-.9, -1.2, 20), RL=STAND(.6, .9, -45, -20))},
    "out": {         # from above: out from under it, an arm sweeps it off
        "L": body(r(-38, 14, 24, .85, .15), w(-14, 10, 12), w(36, -12, -20), limb(10, 62, 0, 25), LIFTED, LL=STAND(-1.55, .1, 50), RL=STAND(.95, .5, -25, -25)),
        "B": body(r(-34, -8, 10, .7, .4), w(-10, -6, 6), w(30, -4, -10), held(-.6, .4, -1.1, 80, 20, 15, 90), LIFTED, LL=STAND(-.6, -.8), RL=STAND(.7, 1.15, -40)),
        "F": body(r(-44, 26, 18, .9, -.1), w(-10, 14, 8), w(36, -24, -12), BY_HIP, LIFTED, LL=STAND(-1.2, -1.1, 25), RL=STAND(.6, 1.1, -30, -30))},
    "over": {        # at the legs: both knees up, it goes under him
        "L": body(r(-12, 14, 14, y=1.25), w(-4, 16, 6), w(8, -20, -6), limb(55, 62, 0, 28), limb(55, 62, 0, 28), LL=limb(105, 22, 0, 112), RL=limb(92, 20, 0, 118)),
        "B": body(r(-12, 10, 0, y=1.25, z=.2), w(0, 20), w(8, -16), limb(70, 40, 0, 25), limb(70, 40, 0, 25), LL=limb(112, 14, 0, 95), RL=limb(98, 14, 0, 105)),
        "F": body(r(-10, 30, 0, y=1.35, z=-.1), w(0, 20), w(6, -34), limb(50, 50, 0, 30), limb(50, 50, 0, 30), LL=limb(105, 14, 0, 90), RL=limb(80, 14, 0, 115))},
}


def mirrored(k):
    """The same pose the other way round."""
    flip = lambda p: {q: -v if q in ("turn", "lean", "x") else v for q, v in p.items()}

    def side(a):
        a = dict(a)
        if "chest" in a:
            a["chest"] = [-a["chest"][0]] + list(a["chest"][1:]); h = list(a["hint"]); h[2] = -h[2]; a["hint"] = h
        if "foot" in a:
            a["foot"] = [-a["foot"][0]] + list(a["foot"][1:]); a["yaw"] = -a.get("yaw", 0)
        if "twist" in a:
            a["twist"] = -a["twist"]
        return a
    return dict(k, root=flip(k["root"]), Waist=flip(k["Waist"]), Neck=flip(k["Neck"]), LA=side(k["RA"]), RA=side(k["LA"]), LL=side(k["RL"]), RL=side(k["LL"]))


for shape in SLIP.values():
    shape["R"] = mirrored(shape["L"])
