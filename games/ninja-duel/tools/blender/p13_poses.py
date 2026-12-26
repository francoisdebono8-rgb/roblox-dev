"""The jutsu of the eight kits (tools/blender/p13_jutsu.py puts them at the server's times): how each one weaves it, lets it go
and comes back. Same space and same words as the strings (p9_poses.py) and the specials (p12_poses.py).

    JUTSU[kit][jutsu] = {"weave": [(when, pose), ...], "leave": [...], "after": [...]}
      when: 0 to 1 of that part (the weaving ends as the jutsu leaves him: at 1 he is at the end of his gesture)

What a jutsu had until then: the hands busy before the chest, the feet nailed down, the same bend of the back for a fire and
for a wire. Each has now the weight of what it does: it is gathered low or far back, and the whole body lets it go. All of it is
our own: the hands' four shapes (SEAL), and gestures of work and of sport (a stone skimmed, a door pushed, a javelin, a curtain
drawn, a lid pressed down, a net cast, a bell rope, a discus). None is taken from anyone's film or book, and none should be.
"""
from p9_poses import BACK_HAND, CHIN_L, CHIN_R, FOLD_L, FOLD_R, POCKET, ROBE, hand, held, kick, limb, on
from p12_poses import G

JUTSU = {}
A = dict(air=True)

# what a jutsu ends in when it is a blow, thrown from the stance (or from a hand already charged): p9_strings.phrase
BLOWS = {
    "Lion": {"ChidoriThrust": {      # the javelin goes: one line, from the back heel to the fingers, and he stays in it
        "wind": G((-26, 12, 0, .6, -.35), (-14, 8), (38, -16), on(.5, .7, -34, -30), on(-.35, -.95, 12), limb(10, 62, 0, 116), hand(-.3, 1.0, -2.2, 70, 20, 0, 24)),
        "hit": G((26, 22, 0, .4, -.95), (16, 12), (-40, -28), on(.45, .5, -14, -48), on(-.4, -1.7, 10), hand(-.05, .95, -4.35, 118, 4, 0, 2), limb(-20, 36, 0, 50)),
        "thru": G((36, 27, 0, .45, -1.15), (20, 14), (-54, -34), on(.45, .4, -8, -54), on(-.4, -1.8, 10), hand(-.05, .8, -4.7, 122, 4, 0, 0), limb(-50, 34, 0, 20)),
        "stay": G((34, 26, 0, .55, -1.1), (18, 14), (-50, -33), on(.45, .4, -10, -50), on(-.4, -1.8, 10), hand(-.0, .7, -4.55, 116, 6, 0, 2), limb(-44, 34, 0, 24)),
        "back": G((-24, 10, 0, .5, -.5), (0, 8), (22, -12), on(.5, .6, -52, -12), on(-.32, -1.15, 16), limb(10, 30, 0, 60), held(-.9, .0, -.9, 45, 15, 20, 70)), "back_at": .5}},
    "Copycat": {"ChidoriThrust": {   # nothing wasted: the lid comes off, and one straight line from the hip, hardly leaning; the other hand is in its pocket
        "wind": G((-30, 8, 0, .6, -.2), (-10, 6), (38, -12), on(.55, .7, -52, -18), on(-.35, -.85, 12), held(.72, -.3, -.6, 0, 18, 0, 112), POCKET),
        "hit": G((34, 12, 0, .32, -.9), (14, 6), (-46, -16), on(.45, .5, -8, -42), on(-.4, -1.5, 10), hand(-.05, 1.05, -4.25, 104, 4, 0, 2), POCKET),
        "thru": G((42, 15, 0, .35, -1.05), (18, 8), (-58, -20), on(.45, .4, -4, -46), on(-.4, -1.6, 10), hand(-.05, 1.0, -4.55, 108, 4, 0, 0), POCKET),
        "stay": G((40, 15, 0, .42, -1.0), (16, 8), (-54, -20), on(.45, .4, -6, -42), on(-.4, -1.6, 10), hand(-.0, .9, -4.45, 102, 6, 0, 2), POCKET),
        "back": G((-10, 6, 0, .4, -.45), (0, 4), (8, -8), on(.5, .6, -38, -10), on(-.36, -1.0, 14), limb(14, 22, 0, 40), POCKET), "back_at": .5}},
    "Legion": {"Rasengan": {         # the heel of the hand, and all of him behind it: the shoulder, the chest, and nearly his balance
        "wind": G((-34, 20, 0, .7, -.2), (-12, 12), (46, -26), on(.65, .7, -54, -22), on(-.5, -.8, 16), held(1.0, .1, -.55, 6, 50, 0, 116), limb(66, 16, 0, 30)),
        "hit": G((34, 28, 0, .4, -.95), (18, 14), (-48, -34), on(.6, .4, -4, -54), on(-.5, -1.7, 12), hand(-.05, .8, -4.3, 122, 4, 0, 2), limb(-20, 62, 0, 34)),
        "thru": G((44, 38, 0, .5, -1.2), (22, 16), (-62, -42), on(.62, .1, -4, -60), on(-.5, -1.85, 12, -6), hand(-.05, .55, -4.7, 128, 4, 0, 0), limb(-46, 70, 0, 18)),
        "stay": G((42, 36, 0, .58, -1.1), (20, 16), (-58, -40), on(.65, .1, -10, -50), on(-.5, -1.85, 12), hand(-.0, .5, -4.55, 122, 8, 0, 2), limb(-36, 68, 0, 26)),
        "back": G((-10, 16, 0, .7, -.5), (0, 12), (10, -18), on(.7, .5, -36, -12), on(-.55, -1.2, 16), limb(20, 40, 0, 50), limb(24, 44, 0, 50)), "back_at": .5}},
    "Leaf": {"GreatWhirlwind": {     # up, and round once: the first half of the turn is the blow, the rest of it is to come down on his feet
        "wind": G((-28, 8, 0, .7, -.1), (-6, 6), (32, -10), on(.5, .7, -70, -20), on(-.3, -.5, -10, -14), BACK_HAND, held(-.5, .3, -1.2, 66, 14, 10, 104, swing=-50)),
        "hit": G((52, 2, 32, .45, -.95), (12, 0, 10), (-46, 0, -26), kick(-.05, 1.3, -3.15), limb(10, 6, 0, 46, -34), BACK_HAND, limb(-14, 58, 0, 40), **A),
        "thru": G((72, 0, 38, .62, -1.05), (16, 0, 12), (-58, 0, -30), limb(92, 6, -44, 2, 56), limb(16, 6, 0, 60, -34), BACK_HAND, limb(-30, 68, 0, 24), **A),
        "stay": G((286, 4, 16, .6, -.75), (10, 2, 4), (20, -4, -10), limb(46, 34, -10, 84, -10), limb(0, 8, 0, 44, -30), BACK_HAND, held(-1.1, .1, -.8, 40, 40, 0, 90), **A),
        "back": G((352, 8, 0, .85, -.3), (6, 6), (8, -10), on(.6, .65, -32, -14), on(-.4, -1.05, 12), BACK_HAND, held(-.8, .35, -1.6, 75, 12, 25, 45, swing=-50)), "back_at": .4}},
}

# the hands' four shapes: flat together; one over the other, the elbows out; locked before the mouth; one up, the other under its elbow
SEAL = {
    "flat": (held(.09, .4, -1.25, 62, -4, -30, 118), held(-.09, .4, -1.25, 62, -4, 30, 118)),
    "over": (held(.14, .12, -1.25, 52, 40, -60, 100), held(-.14, -.2, -1.25, 42, 40, 60, 100)),
    "lock": (held(.12, .88, -1.2, 84, 24, -40, 120), held(-.12, .8, -1.2, 84, 24, 40, 120)),
    "sign": (held(.02, .98, -1.12, 86, 8, -30, 124), held(.16, .22, -1.2, 56, 26, 50, 112)),
}


def seal(shape, root, waist, neck, RL, LL):
    R, L = SEAL[shape]
    return G(root, waist, neck, RL, LL, R, L)


# ------------------------------------------------------------------ LION: held back, then all of it at once
BACK, FRONT = on(.5, .65, -58), on(-.3, -.75, 20)                    # his two feet, side-on
JUTSU["Lion"] = {
    "PhoenixFlower": {       # one seal, and three small fires skimmed like stones off the edge of the hand: right, left, right
        "weave": [(.3, seal("over", (-34, 6, 0, .4, .05), (0, 6), (32, -8), BACK, FRONT)),
                  (.84, G((-58, 10, 0, .7, .15), (-18, 8), (70, -16), on(.5, .8, -68), on(-.3, -.75, 14), limb(-22, 44, 0, 40), limb(62, 16, 0, 40)))],
        "leave": [(.0, G((16, 14, 0, .7, -.5), (12, 8), (-22, -14), on(.5, .55, -38, -26), on(-.35, -1.35, 12), limb(114, -8, 0, 6), limb(-30, 46, 0, 40))),
                  (.5, G((-44, 14, 0, .62, -.55), (-14, 8), (52, -14), on(.5, .55, -58, -18), on(-.35, -1.35, 16), limb(-30, 50, 0, 44), limb(114, -8, 0, 6))),
                  (1.0, G((26, 18, 0, .75, -.7), (18, 10), (-36, -18), on(.5, .55, -34, -32), on(-.35, -1.35, 12), limb(120, -12, 0, 2), limb(-48, 48, 0, 26)))],
        "after": [(.5, G((-20, 8, 0, .4, -.2), (0, 8), (18, -8), on(.5, .6, -54, -8), on(-.3, -1.0, 16), limb(20, 40, 0, 70), held(-.6, .1, -.9, 40, 20, 10, 90)))]},
    "FireBloom": {           # one seal; both arms far behind him, a knee up; and he pushes, foot and palms together, as one pushes a door
        "weave": [(.28, seal("lock", (-24, 6, 0, .55, .05), (0, 6), (24, -8), BACK, FRONT)),
                  (.82, G((-14, -6, 0, .2, .5), (-4, -10), (16, 12), on(.5, .9, -62), limb(58, 10, 0, 74, -10), limb(-26, 34, 0, 60), limb(-26, 34, 0, 60)))],
        "leave": [(.0, G((-4, 20, 0, .85, -.7), (2, 12), (2, -22), on(.6, .7, -44, -34), on(-.4, -1.6, 12), hand(.5, .35, -2.9, 108, 6, 0, 24), hand(-.5, .35, -2.9, 108, 6, 0, 24))),
                  (.45, G((-4, 28, 0, 1.05, -.95), (2, 18), (2, -32), on(.6, .7, -44, -38), on(-.4, -1.6, 12), hand(.5, .3, -4.2, 126, 6, 0, 0), hand(-.5, .3, -4.2, 126, 6, 0, 0))),
                  (1.0, G((-4, 24, 0, 1.0, -.85), (2, 16), (2, -28), on(.6, .7, -44, -36), on(-.4, -1.6, 12), hand(.6, .25, -4.0, 118, 10, 0, 2), hand(-.6, .25, -4.0, 118, 10, 0, 2)))],
        "after": [(.45, G((-30, 6, 0, .5, -.35), (0, 6), (28, -8), on(.5, .65, -56, -10), on(-.3, -1.15, 16), limb(40, 60, 0, 40), limb(-10, 40, 0, 60)))], "hold": 1.2},
    "WireTrap": {            # both fists crossed under the chin; the arms flung wide; and he hauls it in
        "weave": [(.55, G((-52, 10, 0, .6, .15), (-14, 12), (62, -14), on(.5, .8, -66), on(-.3, -.75, 14), held(-.4, .3, -1.15, 66, -20, -30, 116), held(.4, .2, -1.15, 60, -20, 30, 116))),
                  (.8, G((-56, 6, 0, .62, .2), (-16, 8), (66, -8), on(.5, .8, -68), on(-.3, -.75, 14), held(-.5, .35, -1.1, 68, -24, -30, 118), held(.5, .25, -1.1, 62, -24, 30, 118)))],
        "leave": [(.0, G((14, 4, 0, .6, -.75), (8, -10), (-20, 6), on(.5, .55, -30, -30), on(-.4, -1.5, 14), limb(74, 84, 0, 4), limb(78, 80, 0, 4))),
                  (1.0, G((18, 6, 0, .62, -.85), (10, -12), (-26, 8), on(.5, .55, -30, -34), on(-.4, -1.5, 14), limb(70, 92, 0, 0), limb(74, 88, 0, 0)))],
        "after": [(.3, G((-44, -14, 0, .8, .1), (-10, -8), (52, 18), on(.55, .7, -64), on(-.35, -1.2, 16, 12), held(.7, -.25, -.5, 10, 30, 0, 118), held(-.6, -.25, -.7, 20, 26, 0, 112))),
                  (.62, G((-42, -10, 0, .7, .1), (-10, -6), (50, 14), on(.55, .7, -62), on(-.35, -1.1, 16, 8), held(.7, -.2, -.5, 14, 30, 0, 118), held(-.6, -.2, -.7, 24, 26, 0, 112)))]},
    "Chidori": {             # one seal; the hand goes back by his ear like a javelin, the other arm aims; and he waits, drawn
        "weave": [(.14, seal("over", (-34, 6, 0, .45, .05), (0, 6), (32, -8), BACK, FRONT)),
                  (.5, G((-66, -2, 0, .75, .3), (-18, -2), (82, 4), on(.6, .95, -80), on(-.35, -.95, 12), limb(-16, 80, 0, 116), hand(-.05, 1.35, -2.35, 80, 14, 0, 8))),
                  (.76, G((-72, -4, 0, 1.0, .38), (-20, -4), (90, 8), on(.6, .95, -84), on(-.35, -.95, 12), limb(-20, 82, 0, 112), hand(-.05, 1.25, -2.3, 80, 14, 0, 8))),
                  (1.0, G((-60, 10, 0, .9, -.1), (-16, 6), (74, -14), on(.6, .95, -74, -26), on(-.35, -.95, 12), limb(-14, 78, 0, 118), hand(-.05, 1.2, -2.6, 84, 14, 0, 6)))],
        "leave": [(1.0, G((-58, 12, 0, .85, -.2), (-14, 6), (70, -16), on(.6, .95, -72, -30), on(-.35, -.95, 12), limb(-14, 78, 0, 118), hand(-.05, 1.15, -2.7, 84, 14, 0, 6)))],
        "after": [], "hold": 1.2},
}

# ------------------------------------------------------------------ LEAF: no seal, no fire; what he has is his body
JUTSU["Leaf"] = {
    "RemoveWeights": {       # he shakes himself out, like before a race: a knee, a stamp, everything loose; and he is on his toes
        "weave": [(.45, G((-10, -4, 0, .05, .05), (0, -4), (10, 0), limb(74, 8, 0, 88, -10), on(-.5, -.1, 14), limb(20, 30, 0, 60), limb(-14, 26, 0, 30))),
                  (.95, G((4, 20, 0, .8, .0), (0, 16), (-4, -10), on(.55, .3, -20), on(-.55, -.25, 16), limb(-18, 26, 0, 14), limb(-18, 26, 0, 14)))],
        "leave": [(.0, G((0, -8, 0, .05, .0), (0, -8), (0, 10), on(.5, .3, -22, -14), on(-.5, -.3, 14, -14), limb(16, 50, 0, 12), limb(16, 50, 0, 12))),
                  (1.0, G((0, -10, 0, -.12, .0), (0, -9), (0, 12), on(.48, .3, -22, -26), on(-.48, -.32, 14, -26), limb(18, 58, 0, 10), limb(18, 58, 0, 10)))],
        "after": [(.35, G((-10, 4, 0, -.2, 0), (0, 2), (8, 0), on(.45, .35, -26, -34), on(-.4, -.45, 12, -34), limb(0, 40, 0, 40), limb(0, 40, 0, 40)))]},
}

# ------------------------------------------------------------------ MIRAGE: one hand, and nothing he does not need
M_BACK, M_FRONT = on(.32, .4, -40), on(-.28, -.5, 14)
JUTSU["Mirage"] = {
    "NeedleFan": {           # out of the sleeve, across him; and the hand opens to the side, the sleeve after it
        "weave": [(.8, G((30, 0, 0, .16, .12), (14, 0), (-38, 2), on(.32, .4, -14), M_FRONT, held(-.62, .42, -.98, 74, -30, -20, 114), ROBE))],
        "leave": [(.0, G((2, 6, 0, .2, -.32), (-4, 4), (4, -6), on(.32, .4, -26, -14), on(-.3, -.95, 14), limb(84, 26, 0, 4), ROBE)),
                  (1.0, G((-16, 4, 0, .2, -.34), (-12, 2), (28, -4), on(.32, .4, -32, -16), on(-.3, -.95, 14), limb(80, 70, 0, 0), ROBE))],
        "after": [(.45, G((-14, 2, 0, .12, -.1), (-2, 2), (16, 0), on(.32, .4, -34, -4), on(-.3, -.75, 14), limb(40, 40, 0, 60), ROBE))]},
    "FireBloom": {           # the hand starts by his other hip and draws a great half circle, the palm out: where it has been, it burns
        "weave": [(.7, G((34, 6, 0, .3, .12), (14, 6), (-42, -8), on(.32, .4, -12), M_FRONT, held(-.6, -.3, -.9, 44, -30, -10, 84), ROBE)),
                  (.86, G((36, 7, 0, .32, .12), (15, 6), (-44, -9), on(.32, .4, -12), M_FRONT, held(-.64, -.34, -.88, 42, -32, -10, 84), ROBE))],
        "leave": [(.0, G((22, 4, 0, .26, -.3), (8, 2), (-28, -4), on(.32, .5, -20, -14), on(-.3, -1.05, 12), limb(72, -20, 0, 6), ROBE)),
                  (.4, G((4, -2, 0, .16, -.36), (2, -2), (-4, 4), on(.32, .5, -28, -16), on(-.3, -1.05, 12), limb(132, 4, 0, 4), ROBE)),
                  (1.0, G((-18, 2, 0, .22, -.34), (-12, 0), (30, 0), on(.32, .5, -34, -16), on(-.3, -1.05, 12), limb(88, 66, 0, 2), ROBE))],
        "after": [(.45, G((-20, 2, 0, .15, -.1), (-2, 4), (20, -4), M_BACK, on(-.28, -.75, 14), limb(46, 40, 0, 60), ROBE))], "hold": 1.2},
    "MirageCast": {          # the flat of the hand comes up before his eyes; and he draws it aside, slowly, like a curtain
        "weave": [(.6, G((12, 2, 0, .06, .0), (6, 2), (-18, -4), on(.32, .4, -20), M_FRONT, held(-.42, .95, -1.12, 88, -26, -20, 112), ROBE)),
                  (.94, G((16, 3, 0, .06, -.03), (8, 3), (-24, -6), on(.32, .4, -18), M_FRONT, held(-.5, 1.0, -1.08, 90, -30, -20, 114), ROBE))],
        "leave": [(1.0, G((8, 1, 0, .05, .02), (4, 1), (-12, -2), on(.32, .4, -24), M_FRONT, limb(98, -6, 0, 60), ROBE))],
        "after": [(.35, G((-12, -3, 0, .04, .1), (-8, -2), (20, 4), M_BACK, M_FRONT, limb(94, 56, 0, 16), ROBE))]},
    "Read": {                # the weight goes back, the hand comes down open: come
        "weave": [(.9, G((-30, -8, 0, .25, .3), (-8, -4), (36, 8), on(.34, .6, -52), on(-.26, -.6, 10, 6), limb(46, 16, 40, 52), ROBE))],
        "leave": [(.0, G((-32, -10, 0, .28, .34), (-8, -4), (38, 10), on(.34, .6, -52), on(-.26, -.6, 10, 8), limb(50, 14, 40, 44), ROBE)),
                  (.3, G((-32, -9, 0, .32, .34), (-8, -5), (38, 10), on(.34, .6, -52), on(-.26, -.6, 10, 8), limb(48, 14, 40, 48), ROBE)),
                  (.6, G((-32, -11, 0, .26, .36), (-8, -4), (38, 11), on(.34, .6, -52), on(-.26, -.6, 10, 9), limb(52, 14, 40, 42), ROBE)),
                  (1.0, G((-32, -9, 0, .31, .34), (-8, -5), (38, 10), on(.34, .6, -52), on(-.26, -.6, 10, 8), limb(49, 14, 40, 47), ROBE))],
        "after": []},
}

# ------------------------------------------------------------------ GENTLE FIST: open hands, circles, the weight low
PALM = dict(up=70)
JUTSU["GentleFist"] = {
    "VacuumPalm": {          # drawn to the hip, one breath; and the palm goes with the back foot, the hip, the shoulder
        "weave": [(.8, G((-62, 6, 0, .75, .3), (-14, 4), (72, -6), on(.6, .85, -70), on(-.35, -.75, 20), held(.75, -.4, .0, 0, 26, 0, 118), hand(-.1, 1.45, -2.1, 78, 10, 0, 40)))],
        "leave": [(.0, G((38, 16, 0, .5, -.7), (14, 10), (-48, -18), on(.5, .55, -8, -36), on(-.4, -1.35, 10), hand(-.05, .85, -4.05, 104, 4, 0, 2), limb(-46, 34, 0, 18))),
                  (1.0, G((46, 19, 0, .55, -.8), (18, 11), (-58, -21), on(.5, .5, -4, -40), on(-.4, -1.4, 10), hand(-.1, .75, -4.35, 108, 4, 0, 0), limb(-56, 36, 0, 8)))],
        "after": [(.4, G((-10, 6, 0, .55, -.4), (0, 4), (10, -6), on(.5, .7, -36, -12), on(-.4, -1.3, 14), limb(56, 24, 0, 50), limb(10, 40, 0, 60)))]},
    "SixtyFourPalms": {      # both palms drawn to the belt, one breath out, one step in; and then they do not stop
        "weave": [(.9, G((-26, 4, 0, .8, .1), (-8, 2), (30, -4), on(.55, .6, -44), on(-.42, -1.0, 16), held(.62, -.45, -.62, 14, 22, 0, 112), held(-.62, -.45, -.62, 14, 22, 0, 112)))],
        "flurry": 8, "after": [(.45, G((-24, 6, 0, .7, -.1), (-6, 4), (26, -6), on(.6, .6, -44), on(-.45, -.85, 16), limb(50, 30, 0, 50), limb(30, 30, 0, 60)))]},
    "Rotation": {            # he turns in on himself behind his forearms, one whole turn, low; and comes out of it open
        "weave": [(.9, G((-34, 6, 0, .45, .0), (-12, 4), (36, -4), on(.45, .35, -54), on(-.35, -.5, 0), held(.5, .5, -1.0, 66, 20, -10, 112), held(-.5, .4, -1.0, 62, 20, 10, 112)))],
        "spin": 1, "after": [(.4, G((-20, 10, 0, .8, -.1), (0, 6), (18, -8), on(.65, .5, -40), on(-.5, -.8, 18), limb(60, 50, 0, 30), limb(50, 50, 0, 30)))]},
    "ByakuganSight": {       # the head down, both palms press the air to the ground; and he looks up, and the stance opens
        "weave": [(.75, G((-18, 8, 0, .4, .05), (0, 8), (18, 14), on(.5, .5, -44), on(-.35, -.6, 14), limb(34, 22, 0, 40), limb(34, 22, 0, 40)))],
        "leave": [(.0, G((-14, 6, 0, .7, -.05), (4, 4), (12, -14), on(.6, .6, -40), on(-.4, -.9, 14), limb(26, 40, 0, 20), limb(26, 40, 0, 20))),
                  (1.0, G((-14, 8, 0, .75, -.1), (4, 6), (12, -20), on(.6, .6, -40), on(-.4, -.9, 14), limb(24, 48, 0, 16), limb(24, 48, 0, 16)))],
        "after": []},
}

# ------------------------------------------------------------------ SAND: his feet do not move, the sand does
S_R, S_L = on(.32, .12, -14), on(-.32, -.12, 14)
JUTSU["Sand"] = {
    "SandShuriken": {        # the back of one hand, out from his folded arms: dust, brushed off a table
        "weave": [(.8, G((20, 4, 0, .02, .05), (10, 2), (-28, -4), S_R, S_L, held(-.52, .42, -1.08, 70, -30, -20, 116), FOLD_L))],
        "leave": [(.0, G((2, 2, 0, .0, -.06), (0, 0), (-2, -2), S_R, S_L, limb(86, 18, 0, 6), FOLD_L)),
                  (1.0, G((-14, 0, 0, .0, -.04), (-10, 0), (22, 2), S_R, S_L, limb(76, 68, 0, 0), FOLD_L))],
        "after": [(.5, G((-4, 0, 0, .0, 0), (-2, 0), (6, 0), S_R, S_L, limb(44, 40, 0, 50), FOLD_L))]},
    "SandCoffin": {          # the elbow goes up, the palm down, high over it; and he presses, down to his hip, as one shuts a lid
        "weave": [(.45, G((-10, -2, 0, .0, .05), (-6, -2), (16, 2), S_R, S_L, limb(70, 40, 0, 70), FOLD_L)),
                  (.94, G((-16, -8, 0, -.05, .06), (-10, -8), (26, 14), S_R, S_L, limb(136, 36, 0, 40), FOLD_L))],
        "leave": [(.0, G((10, 12, 0, .3, -.08), (8, 14), (-18, -16), S_R, S_L, limb(52, 14, 0, 22), FOLD_L)),
                  (1.0, G((14, 16, 0, .42, -.1), (10, 18), (-24, -22), S_R, S_L, limb(30, 16, 0, 26), FOLD_L))],
        "after": [(.45, G((12, 14, 0, .36, -.08), (8, 14), (-20, -18), S_R, S_L, limb(28, 18, 0, 28), FOLD_L))]},
    "DesertWave": {          # both arms at last: gathered low on one side, and cast right across him, like a heavy net
        "weave": [(.84, G((-38, 14, 0, .5, .1), (-24, 12), (62, -18), S_R, S_L, limb(-24, 30, 0, 16), limb(34, -26, 0, 26)))],
        "leave": [(.0, G((6, 10, 0, .3, -.14), (4, 6), (-10, -10), S_R, S_L, limb(80, 10, 0, 6), limb(80, 10, 0, 6))),
                  (.7, G((36, 2, 0, .1, -.12), (24, -4), (-58, 2), S_R, S_L, limb(118, -18, 0, 6), limb(112, 34, 0, 6))),
                  (1.0, G((38, 2, 0, .1, -.12), (26, -4), (-62, 2), S_R, S_L, limb(122, -16, 0, 8), limb(116, 40, 0, 8)))],
        "after": [(.45, G((12, 2, 0, .05, 0), (6, 0), (-18, -2), S_R, S_L, limb(60, 10, 0, 50), limb(60, 24, 0, 50)))]},
    "SandArmor": {           # he closes on himself, the chin down; and opens, and nothing goes through
        "weave": [(.75, G((0, 12, 0, .3, .05), (0, 18), (0, -4), S_R, S_L, held(-.55, .3, -1.05, 60, -24, -20, 118), held(.55, .2, -1.05, 56, -24, 20, 118)))],
        "leave": [(.0, G((0, -10, 0, .0, .0), (0, -12), (0, 14), S_R, S_L, limb(6, 52, 0, 26), limb(6, 52, 0, 26))),
                  (1.0, G((0, -12, 0, .0, .0), (0, -13), (0, 16), S_R, S_L, limb(4, 60, 0, 22), limb(4, 60, 0, 22)))],
        "after": []},
}

# ------------------------------------------------------------------ COPYCAT: the hand comes out of the pocket, so it is serious
C_BACK, C_FRONT = on(.42, .55, -44), on(-.3, -.6, 14)
JUTSU["Copycat"] = {
    "WaterDragon": {         # a long weave, lower at each seal; then both arms scoop the river up, and over
        "weave": [(.15, seal("over", (-22, 6, 0, .35, .05), (0, 8), (22, -8), C_BACK, C_FRONT)),
                  (.3, seal("lock", (-14, 6, 0, .48, .05), (0, 8), (14, -8), C_BACK, C_FRONT)),
                  (.45, seal("flat", (-22, 8, 0, .6, .05), (0, 10), (22, -10), C_BACK, C_FRONT)),
                  (.6, seal("sign", (-14, 8, 0, .72, .05), (0, 10), (14, -12), C_BACK, C_FRONT)),
                  (.9, G((-48, 36, 0, 1.05, .25), (-16, 26), (56, -36), on(.6, .7, -62), on(-.4, -.8, 14), limb(-10, 34, 0, 16), limb(34, -4, 0, 16)))],
        "leave": [(.0, G((-8, 14, 0, .75, -.05), (0, 8), (8, -14), on(.6, .7, -38, -10), on(-.45, -1.2, 18), limb(58, 20, 0, 12), limb(72, 14, 0, 12))),
                  (.52, G((-10, -14, 0, .15, .0), (-4, -10), (12, 14), on(.6, .7, -36, -20), on(-.45, -1.2, 16), limb(152, 22, 0, 14), limb(152, 22, 0, 14))),
                  (1.0, G((-24, 28, 0, .75, -.8), (-6, 22), (26, -30), on(.6, .7, -46, -34), on(-.45, -1.5, 12), limb(136, 12, 0, 4), limb(136, 12, 0, 4)))],
        "after": [(.45, G((-26, 12, 0, .5, -.35), (-2, 10), (26, -14), on(.5, .65, -46, -12), on(-.35, -1.1, 14), limb(30, 26, 0, 50), limb(24, 26, 0, 60)))]},
    "LightningBlade": {      # one seal; the hand at his hip, open to the sky, the other one shut over it like a lid; and he sits on it
        "weave": [(.22, seal("sign", (-20, 6, 0, .4, .05), (0, 8), (20, -8), C_BACK, C_FRONT)),
                  (.55, G((-40, 14, 0, .85, .2), (-12, 12), (48, -20), on(.65, .75, -58), on(-.4, -.75, 12), held(.66, -.52, -.6, 10, 24, 10, 104), held(.36, -.24, -.86, 34, -36, 20, 92))),
                  (.8, G((-44, 18, 0, 1.1, .22), (-14, 14), (54, -26), on(.65, .75, -60), on(-.4, -.75, 12), held(.68, -.55, -.58, 8, 24, 10, 104), held(.38, -.27, -.84, 33, -37, 20, 92))),
                  (1.0, G((-40, 18, 0, .95, -.15), (-12, 12), (48, -24), on(.6, .8, -58, -24), on(-.4, -.85, 14), held(.68, -.52, -.55, 6, 24, 10, 104), held(.36, -.22, -.86, 34, -35, 20, 92)))],
        "leave": [(1.0, G((-40, 18, 0, .9, -.25), (-12, 12), (48, -24), on(.6, .8, -58, -28), on(-.4, -.85, 14), held(.68, -.52, -.55, 6, 24, 10, 104), held(.3, -.1, -.95, 40, -28, 20, 96)))],
        "after": []},
    "TrackingFang": {        # one seal; both fists up on a rope that is not there, a knee with them; and he rings the bell: the heel, the fists
        "weave": [(.26, seal("lock", (-20, 6, 0, .4, .05), (0, 8), (20, -8), C_BACK, C_FRONT)),
                  (.76, G((-24, -8, 0, .05, .15), (-4, -8), (28, 14), on(.45, .5, -48, -14), limb(66, 8, 0, 84, -10), limb(150, 14, 0, 34), limb(158, 14, 0, 26)))],
        "leave": [(.0, G((-18, 20, 0, .85, -.3), (-2, 14), (20, -22), on(.5, .6, -46, -14), on(-.45, -1.05, 16), held(.4, -.1, -1.0, 40, 10, 0, 104), held(-.4, -.05, -1.05, 42, 10, 0, 102))),
                  (1.0, G((-18, 24, 0, 1.0, -.35), (-2, 16), (20, -26), on(.5, .6, -46, -18), on(-.45, -1.05, 16), held(.5, -.4, -.85, 24, 14, 0, 104), held(-.5, -.35, -.9, 26, 14, 0, 102)))],
        "after": [(.35, G((-18, 16, 0, .75, -.25), (-2, 12), (20, -18), on(.5, .6, -46, -10), on(-.4, -.95, 16), held(.55, -.35, -.8, 24, 16, 0, 104), held(-.55, -.3, -.85, 26, 16, 0, 102)))]},
}

# ------------------------------------------------------------------ LEGION: wide, loud, and a little too much of it
L_BACK, L_FRONT = on(.55, .55, -40), on(-.45, -.65, 20)
JUTSU["Legion"] = {
    "ShadowClone": {         # both arms crossed before his face, the feet apart; and thrown open: there, two of us
        "weave": [(.6, G((-10, 14, 0, .75, .1), (0, 14), (10, -16), on(.75, .5, -30), on(-.65, -.55, 26), held(-.42, .62, -1.15, 78, -18, -30, 118), held(.42, .52, -1.15, 74, -18, 30, 118))),
                  (.8, G((-12, 16, 0, .85, .12), (0, 16), (12, -18), on(.75, .5, -30), on(-.65, -.55, 26), held(-.46, .64, -1.12, 78, -20, -30, 120), held(.46, .54, -1.12, 74, -20, 30, 120)))],
        "leave": [(.0, G((6, -10, 0, .35, -.3), (4, -12), (-10, 10), on(.75, .5, -24, -14), on(-.65, -.9, 22), limb(70, 78, 0, 20), limb(74, 74, 0, 20))),
                  (1.0, G((8, -14, 0, .3, -.35), (4, -14), (-12, 14), on(.75, .5, -24, -18), on(-.65, -.9, 22), limb(66, 90, 0, 12), limb(70, 86, 0, 12)))],
        "after": []},
    "MassShadowClone": {     # right down over his crossed fists; and all of him goes up with it, the arms, the chest, the shout
        "weave": [(.35, G((-14, 30, 0, 1.0, .1), (0, 24), (14, -26), on(.8, .5, -30), on(-.7, -.5, 28), held(-.45, .2, -1.15, 60, -20, -30, 116), held(.45, .1, -1.15, 56, -20, 30, 116))),
                  (.75, G((-18, 42, 0, 1.45, .1), (0, 34), (18, -30), on(.8, .5, -30), on(-.7, -.5, 28), held(-.5, .1, -1.1, 56, -24, -30, 118), held(.5, .0, -1.1, 52, -24, 30, 118)))],
        "leave": [(.0, G((0, -18, 0, .0, -.1), (0, -18), (0, 24), on(.8, .5, -26), on(-.7, -.5, 26), limb(140, 56, 0, 16), limb(140, 56, 0, 16))),
                  (1.0, G((0, -24, 0, -.1, -.1), (0, -22), (0, 32), on(.8, .5, -26, -14), on(-.7, -.5, 26, -10), limb(150, 66, 0, 8), limb(150, 66, 0, 8)))],
        "after": [(.35, G((-8, -6, 0, .2, 0), (0, -6), (8, 6), on(.7, .5, -32), on(-.6, -.55, 24), limb(80, 60, 0, 50), limb(80, 60, 0, 50)))]},
    "CloneRasengan": {       # the open hand goes out low and wide behind him, the shoulders after it: a discus, on two big feet
        "weave": [(.35, G((12, 12, 0, .6, .0), (8, 10), (-18, -12), on(.75, .7, -30), on(-.55, -.7, 22), limb(56, -6, 0, 34), limb(20, 50, 0, 40))),
                  (.86, G((-62, 16, 0, 1.0, .2), (-22, 12), (78, -20), on(.75, .7, -64), on(-.55, -.7, 14), limb(-26, 58, 0, 18), limb(76, -6, 0, 24)))],
        "leave": [(.0, G((-56, 20, 0, 1.0, .0), (-20, 12), (70, -22), on(.75, .7, -62, -16), on(-.55, -.7, 16), limb(-22, 56, 0, 26), limb(74, 0, 0, 24))),
                  (1.0, G((-50, 22, 0, .95, -.15), (-18, 12), (64, -24), on(.75, .7, -58, -22), on(-.55, -.7, 16), limb(-16, 52, 0, 40), limb(70, 6, 0, 26)))],
        "after": [(.4, G((-26, 12, 0, .6, .0), (0, 10), (26, -12), on(.7, .65, -42), on(-.55, -.7, 18), limb(20, 30, 0, 60), limb(40, 24, 0, 60)))]},
}
