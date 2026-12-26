"""The poses of a fight in the air (tools/blender/p11_air.py puts them at the blows' times): how each of the eight kits goes up
after a body he has sent there, what he does to it, and how it takes each blow.

Same rules as on the ground (p9_poses.py): a blow is wound up, goes in one stroke, and stays in it a moment. Up there nothing
holds the feet: the whole body is the blow, and what reads from behind the shoulder is its outline (a leg thrown out, a body
laid flat, upside down, turned right round).
  Leap       he goes up: `push` off the ground, `rise`, `coil` wound for the first blow
  Air1 Air2  the string, one then the other
  AirDrive   (stick forward) sends him away; AirSpike (back) drives him down; AirSwitch (side) from round his flank
  Slam       the end. Seven of them send him down and stay up there: `stay` the time of the gesture, `fall` their own way of coming
             down. LEAF takes him down in his arms: `thru` he has him, `ride` all the way to the floor, `land`
  AirFlip    out of a jump, nothing before it
Space: the root's, x right, y up, -z ahead; the other one hangs about 4.1 studs ahead, a third of a stud higher (belly .3,
chest 1.4, face 2.7). `turn` > 0 to his left, `pitch` > 0 forward (360: a somersault), `lean` > 0 tipped to his left.
Generic gestures of our own.
"""
from p9_poses import BACK_HAND, CHIN_L, CHIN_R, FOLD_L, FOLD_R, POCKET, ROBE, hand, held, kick, limb, on

AIR = {}


def P(root, waist, neck, RL, LL, RA, LA, **more):
    """root: turn, pitch, lean, y, z, x. waist, neck: turn, pitch, lean."""
    names = ("turn", "pitch", "lean")
    d = {"root": dict(zip(names + ("y", "z", "x"), tuple(root) + (0,) * (6 - len(root)))), "Waist": dict(zip(names, tuple(waist) + (0,) * (3 - len(waist)))),
         "Neck": dict(zip(names, tuple(neck) + (0,) * (3 - len(neck)))), "RL": RL, "LL": LL, "RA": RA, "LA": LA, "air": True}
    d.update(more)
    return d


# a body that falls, its blow spent: every blow of the air ends there
FALL = P((-14, -4, 0), (4, 4), (10, -6), limb(34, 8, 0, 58, -25), limb(8, 8, 0, 44, -30), limb(24, 42, 0, 48), limb(30, 46, 0, 44))
# he has come down with it: a knee and a hand on the floor
LAND = dict(P((-10, 30, 0), (0, 22), (6, -40), on(.6, .55, -20, -34), on(-.55, -.95, 8), limb(-62, 34, 0, 18), hand(-.3, -2.3, -1.5, 40, 12, 0, 12)), air=False)
LAND["root"] = {"turn": -10, "pitch": 30, "sink": 1.05, "z": -.2}
DOWN_R, DOWN_L = limb(-42, 34, 0, 22), limb(-42, 34, 0, 22)                       # arms thrown behind
TUCK_R, TUCK_L = limb(112, 6, 0, 132, -10), limb(112, 6, 0, 132, -10)             # knees against the chest

# ------------------------------------------------------------------ LION: a line each time
AIR["Lion"] = {
    "Leap": {        # an arrow: one knee up, the other leg straight under him, the fists already home
        "push": P((-44, -6, 0, 0, -.1), (6, -8), (38, -12), limb(-20, 4, 0, 10, -38), limb(98, 8, 10, 112, -20), CHIN_R, limb(-38, 30, 0, 26)),
        "rise": P((-56, 2, 0, .1, 0), (4, 6), (50, -16), limb(-6, 6, 0, 30, -38), limb(112, 8, 20, 132, -20), CHIN_R, limb(-24, 26, 0, 46)),
        "coil": P((-28, -10, 0, 0, .2), (8, 10), (20, -6), limb(116, 6, 0, 140, 8), limb(-8, 6, 0, 58, -30), CHIN_R, CHIN_L)},
    "Air1": {        # the sole, straight through the chest; he is laid back behind it, the arms torn away
        "wind": P((-32, -8, 0, 0, .3), (10, 12), (22, -8), limb(122, 6, 0, 146, 12), limb(-12, 6, 0, 62, -30), CHIN_R, CHIN_L),
        "hit": P((8, -40, 0, .12, -.95), (4, -8), (-8, 28), kick(.1, 1.4, -3.02, 130, 5, 0, 3, 10, 0), limb(22, 8, 0, 92, -30), limb(-38, 44, 0, 22), limb(-32, 52, 0, 22)),
        "thru": P((10, -47, 0, .14, -1.12), (5, -10), (-10, 33), kick(.1, 1.5, -3.18, 134, 5, 0, 0, 10, 0), limb(16, 8, 0, 86, -30), limb(-52, 58, 0, 12), limb(-46, 66, 0, 12)),
        "stay": P((4, -26, 0, .08, -.6), (4, 0), (-4, 16), limb(84, 6, 0, 66, -10), limb(8, 8, 0, 70, -30), limb(-26, 44, 0, 46), limb(-18, 44, 0, 52))},
    "Air2": {        # and the other leg comes round: the hips go right over, the shin in the ribs, the head away from it
        "wind": P((34, -8, 4, .05, .3), (12, 6), (-38, 2), limb(2, 8, 0, 66, -30), limb(-12, 44, 0, 116, -10), CHIN_R, held(-1.1, .1, -.6, 40, 30, 0, 112)),
        "hit": P((-84, -10, -24, .3, -.95), (-14, 2, -8), (78, 6, 14), limb(-10, 8, 0, 56, -32), kick(-.05, 1.6, -2.92, 20, 100, 20, 5, -30, 0), CHIN_R, limb(-52, 16, 0, 26)),
        "thru": P((-112, -10, -28, .3, -.98), (-20, 2, -10), (98, 6, 16), limb(-6, 8, 0, 60, -32), kick(.85, 1.55, -2.78, 16, 104, 26, 5, -30, 0), CHIN_R, limb(-66, 20, 0, 18)),
        "stay": P((-100, -4, -12, .25, -.6), (-14, 4, -4), (90, 2, 8), limb(0, 8, 0, 60, -32), limb(50, 50, 20, 80, -10), CHIN_R, limb(-34, 18, 0, 50))},
    "AirDrive": {    # laid flat on his side, the heel at the end of him
        "wind": P((-66, 8, 0, .1, .4), (-8, 10), (62, -8), limb(46, 20, -20, 112, -20), limb(118, 30, 40, 140, -10), CHIN_R, CHIN_L),
        "hit": P((-94, 0, -76, .75, -1.05), (0, 0, -8), (58, 0, 42), limb(52, 24, -20, 128, -20), kick(.0, 1.35, -3.05, 10, 118, 0, 2, 0, 0), limb(-14, 62, 0, 60), held(-1.25, -.75, -.35, 15, 25, 0, 60)),
        "thru": P((-98, 0, -82, .8, -1.24), (0, 0, -10), (58, 0, 46), limb(48, 24, -20, 132, -20), kick(.0, 1.4, -3.22, 10, 120, 0, 0, 0, 0), limb(-20, 78, 0, 40), held(-1.3, -.85, -.3, 10, 25, 0, 50)),
        "stay": P((-90, 4, -56, .6, -.8), (0, 4, -6), (60, 0, 34), limb(50, 24, -20, 116, -20), limb(66, 62, 0, 30, 0), limb(-10, 58, 0, 66), held(-1.2, -.6, -.45, 20, 25, 0, 74))},
    "AirSpike": {    # the leg goes up as far as it goes, and the heel comes down with everything above it
        "wind": P((-14, -40, 0, .4, .25), (0, -16), (12, 30), limb(146, 5, 0, 4, 8), limb(4, 6, 0, 52, -30), limb(-10, 58, 0, 26), limb(0, 62, 0, 26)),
        "hit": P((8, -2, 0, 1.55, -1.2), (2, 22), (-8, -14), kick(.1, 2.5, -3.1, 100, 4, 0, 4, 5, 0), limb(-26, 8, 0, 46, -30), limb(-62, 40, 0, 18), limb(-56, 46, 0, 18)),
        "thru": P((10, 26, 0, 1.5, -1.2), (2, 30), (-10, -28), kick(.1, .55, -2.95, 60, 4, 0, 2, 5, 0), limb(-44, 8, 0, 40, -30), limb(-80, 42, 0, 12), limb(-74, 48, 0, 12)),
        "stay": P((6, 40, 0, .9, -.6), (0, 26), (-6, -34), limb(40, 6, 0, 8, -5), limb(-46, 10, 0, 50, -30), limb(-66, 46, 0, 20), limb(-58, 50, 0, 20))},
    "AirSwitch": {   # round him and his back turned: a line again, the heel in the ribs
        "wind": P((-92, 10, 0, .1, .1), (-12, 8), (-36, -6), limb(100, 10, 0, 130, -10), limb(24, 8, 0, 66, -30), CHIN_R, CHIN_L),
        "hold": P((-160, 34, 0, .25, .1), (-8, 6), (-46, -14), limb(108, 6, 0, 144, 0), limb(30, 8, 0, 76, -30), CHIN_R, CHIN_L),
        "hit": P((-184, 78, 0, .95, -1.0), (-4, -14), (-26, -48), kick(-.1, 1.4, -3.05, -80, 4, 0, 2, 20, 0), limb(66, 8, 0, 118, -20), held(.4, -.2, -1.2, 60, 10, 0, 90), held(-.4, -.2, -1.2, 60, 10, 0, 90)),
        "thru": P((-187, 84, 0, 1.0, -1.18), (-4, -18), (-28, -52), kick(-.1, 1.5, -3.22, -84, 4, 0, 0, 20, 0), limb(60, 8, 0, 122, -20), held(.5, -.4, -1.1, 50, 12, 0, 80), held(-.5, -.4, -1.1, 50, 12, 0, 80)),
        "stay": P((-172, 52, 0, .7, -.7), (-4, -4), (-30, -30), limb(-40, 6, 0, 30, 0), limb(48, 8, 0, 100, -25), held(.6, -.3, -1.0, 45, 14, 0, 84), held(-.6, -.3, -1.0, 45, 14, 0, 84))},
    "Slam": {        # he goes on round with his own kick: his back, then the other heel comes over the top. The body goes down; he does not
        "wind": P((-196, 6, 0, .9, .0), (-14, 8), (-34, -6), limb(34, 12, 0, 100, -20), limb(14, 8, 0, 76, -30), CHIN_R, CHIN_L),
        "hold": P((-292, -18, 0, 1.6, .1), (-10, -8), (52, 6), limb(132, 14, 0, 26, 5), limb(-2, 8, 0, 54, -32), limb(-14, 60, 0, 30), limb(-14, 60, 0, 30)),
        "hit": P((-356, -4, 0, 1.75, -.95), (0, 12), (-4, -22), kick(.2, 2.0, -3.1, 104, 5, 0, 4, 5, 0), limb(-20, 8, 0, 58, -30), limb(-50, 46, 0, 18), limb(-50, 46, 0, 18)),
        "thru": P((-352, 12, 0, 1.7, -.95), (0, 20), (-8, -36), kick(.2, .3, -2.85, 74, 5, 0, 2, 5, 0), limb(-30, 8, 0, 54, -32), limb(-64, 52, 0, 12), limb(-64, 52, 0, 12)),
        "stay": P((-356, 4, 0, 1.6, -.5), (0, 14), (-4, -34), limb(34, 6, 0, 20, -8), limb(-16, 9, 0, 62, -30), limb(-40, 50, 0, 26), limb(-40, 50, 0, 26)),
        "fall": P((-384, 0, 0, 1.6, 0), (-6, 8), (28, -22), limb(-6, 7, 0, 34, -34), limb(28, 7, 0, 66, -26), limb(-24, 34, 0, 40), limb(-24, 34, 0, 40))},
    "AirFlip": {     # out of a jump: he turns once on himself and the leg comes round with him
        "wind": P((96, 2, 0, .1, .2), (14, 6), (-20, -2), limb(70, 26, 0, 118, -10), limb(20, 6, 0, 60, -30), CHIN_R, CHIN_L),
        "hold": P((228, -4, 6, .3, .0), (16, 2), (30, 0), limb(74, 44, -10, 122, -10), limb(16, 6, 0, 66, -30), CHIN_R, CHIN_L),
        "hit": P((372, -8, 34, .75, -1.0), (10, 0, 10), (-20, 4, -24), kick(-.05, 1.9, -2.95, 60, 100, -40, 2, -20, 0), limb(38, 6, 0, 104, -20), limb(-16, 40, 0, 60), held(-1.1, .3, -.7, 40, 45, 0, 100)),
        "thru": P((400, -8, 38, .75, -1.05), (14, 0, 12), (-42, 4, -26), kick(-1.0, 1.8, -2.65, 55, 100, -50, 2, -20, 0), limb(42, 6, 0, 108, -20), limb(-24, 48, 0, 50), held(-1.15, .25, -.5, 30, 50, 0, 95)),
        "stay": P((416, -2, 18, .4, -.6), (10, 2, 6), (-50, 0, -12), limb(54, 44, -30, 74, -10), limb(28, 6, 0, 84, -22), limb(-10, 40, 0, 60), held(-1.1, .2, -.7, 45, 40, 0, 100))},
}

# ------------------------------------------------------------------ LEAF: tall, a hand in the back; then the hand comes out
AIR["Leaf"] = {
    "Leap": {        # he runs up the air: long legs, the open hand ahead, the other one folded behind him
        "push": P((-16, 8, 0, 0, -.1), (2, 4), (12, -22), limb(-34, 4, 0, 8, -40), limb(92, 6, 0, 88, -15), BACK_HAND, held(-.5, .6, -1.9, 110, 10, 10, 30, swing=-40)),
        "rise": P((-10, 4, 0, .1, 0), (0, 4), (8, -26), limb(84, 6, 0, 92, -15), limb(-30, 4, 0, 14, -40), BACK_HAND, held(-.5, .8, -1.8, 125, 10, 10, 34, swing=-40)),
        "coil": P((14, -4, 0, 0, .2), (6, 8), (-14, -12), limb(-22, 6, 0, 40, -36), limb(60, 6, 0, 118, -20), BACK_HAND, held(-.9, .3, -1.2, 70, 18, 10, 90, swing=-50))},
    "Air1": {        # the knee, from under: it lifts him, all the height of the body above it
        "wind": P((18, 10, 0, -.15, .3), (6, 12), (-20, -26), limb(-28, 6, 0, 46, -36), limb(30, 6, 0, 122, -20), BACK_HAND, held(-.7, .2, -1.3, 60, 16, 10, 86, swing=-50)),
        "hit": P((-12, -14, 0, .45, -1.75), (-4, -6), (16, 6), limb(-26, 5, 0, 16, -40), limb(112, 3, 0, 134, -35), BACK_HAND, hand(-.5, 2.95, -3.1, 110, 10, 0, 22, swing=-50)),
        "thru": P((-14, -20, 0, .62, -1.9), (-6, -8), (20, 10), limb(-32, 5, 0, 12, -40), limb(122, 3, 0, 138, -35), BACK_HAND, hand(-.5, 3.1, -3.15, 110, 10, 0, 24, swing=-50)),
        "stay": P((-8, -8, 0, .4, -1.2), (-2, 0), (10, 0), limb(-14, 6, 0, 28, -38), limb(76, 4, 0, 104, -30), BACK_HAND, held(-.8, .6, -1.5, 90, 16, 10, 60, swing=-50))},
    "Air2": {        # upright as a post, once round, and the leg lies across the height of his face
        "wind": P((110, -2, 0, .2, .2), (14, 2), (-24, 0), limb(66, 26, 0, 120, -10), limb(6, 5, 0, 40, -34), BACK_HAND, held(-.5, .2, -1.1, 60, 20, 0, 115)),
        "hold": P((236, -2, 2, .4, .0), (18, 0), (34, 0), limb(70, 44, -16, 124, -10), limb(4, 5, 0, 46, -34), BACK_HAND, held(-.7, .1, -1.0, 55, 25, 0, 110)),
        "hit": P((372, -4, 26, 1.15, -1.15), (12, 0, 10), (-22, 0, -24), kick(-.05, 2.45, -2.95, 60, 100, -40, 2, -20, 0), limb(4, 5, 0, 30, -36), BACK_HAND, held(-1.2, .1, -.8, 35, 45, 0, 80)),
        "thru": P((402, -4, 30, 1.15, -1.15), (16, 0, 12), (-46, 0, -26), kick(-1.0, 2.35, -2.6, 55, 100, -50, 2, -20, 0), limb(8, 5, 0, 34, -36), BACK_HAND, held(-1.25, .0, -.6, 25, 50, 0, 74)),
        "stay": P((420, -2, 12, .5, -.6), (12, 0, 6), (-56, 0, -12), limb(50, 46, -30, 70, -10), limb(12, 6, 0, 42, -34), BACK_HAND, held(-1.1, .1, -.8, 40, 40, 0, 90))},
    "AirDrive": {    # tall, side-on: the knee stays folded under him and the other leg goes straight out, the hand still in his back
        "wind": P((6, 6, 0, .15, .4), (8, 8), (-10, -8), limb(76, 20, 0, 130, -10), limb(82, 6, 0, 126, -20), BACK_HAND, held(-.8, .3, -1.25, 65, 18, 10, 92, swing=-50)),
        "hit": P((82, 0, 26, .4, -1.15), (8, 0, 8), (-66, 0, -20), kick(.0, 1.45, -3.05, 10, 118, 0, 2, 0, 0), limb(74, 8, 0, 140, -20), BACK_HAND, held(-1.0, .3, -.8, 50, 34, 0, 98, swing=-50)),
        "thru": P((87, 0, 31, .44, -1.34), (9, 0, 10), (-68, 0, -24), kick(.0, 1.5, -3.22, 10, 120, 0, 0, 0, 0), limb(70, 8, 0, 142, -20), BACK_HAND, held(-1.05, .3, -.75, 48, 36, 0, 96, swing=-50)),
        "stay": P((70, 2, 15, .35, -.8), (8, 2, 4), (-56, 0, -10), limb(52, 56, 0, 40, 0), limb(64, 8, 0, 122, -24), BACK_HAND, held(-1.1, .3, -.8, 50, 36, 0, 94, swing=-50))},
    "AirSpike": {    # the hand that was behind his back: straight up over his head, then down like a blade; he stays upright
        "wind": P((-32, -10, 0, .35, .1), (-16, -10), (44, 10), limb(-14, 6, 0, 42, -36), limb(24, 6, 0, 74, -30), limb(172, 14, 0, 10, twist=80), hand(-.35, 2.0, -2.05, 85, 12, 0, 20, swing=-60)),
        "hit": P((22, 10, 0, .85, -.85), (14, 10), (-32, -14), limb(-20, 6, 0, 22, -38), limb(4, 6, 0, 60, -32), hand(.1, 3.05, -3.05, 98, 8, 0, 4, twist=85), held(-1.05, -.3, .0, -35, 22, 0, 104)),
        "thru": P((32, 18, 0, .85, -.95), (18, 16), (-44, -26), limb(-28, 6, 0, 18, -40), limb(-4, 6, 0, 56, -34), hand(.0, 1.3, -3.1, 62, 6, 0, 2, twist=85), held(-1.05, -.35, .15, -45, 22, 0, 100)),
        "stay": P((20, 10, 0, .6, -.6), (10, 12), (-28, -20), limb(-16, 6, 0, 26, -38), limb(4, 6, 0, 58, -32), limb(38, 8, 0, 10, twist=85), held(-1.0, -.3, -.1, -20, 22, 0, 104))},
    "AirSwitch": {   # past his shoulder, and the heel comes back on its own way
        "wind": P((-40, 0, 0, .2, .1), (-10, 4), (40, -4), limb(52, 10, 0, 100, -20), limb(96, 40, 20, 128, -10), BACK_HAND, held(-.6, .3, -1.2, 60, 20, 10, 100)),
        "hold": P((-122, -2, -14, .4, .0), (-14, 0), (76, 0, 8), limb(30, 8, 0, 70, -30), limb(86, 56, 20, 120, -10), BACK_HAND, held(-.7, .2, -1.1, 55, 25, 0, 104)),
        "hit": P((-222, 4, -42, 1.0, -1.25), (-14, 4, -10), (-40, 0, 26), limb(24, 8, 0, 74, -30), kick(.0, 1.7, -2.95, 0, 110, 30, 4, 20, 0), BACK_HAND, held(-1.15, .0, -.6, 20, 40, 0, 84)),
        "thru": P((-256, 4, -46, 1.0, -1.2), (-18, 4, -12), (-20, 0, 28), limb(28, 8, 0, 78, -30), kick(.95, 1.55, -2.65, 0, 112, 40, 4, 20, 0), BACK_HAND, held(-1.2, -.05, -.4, 10, 46, 0, 78)),
        "stay": P((-272, 2, -22, .5, -.6), (-10, 2, -6), (0, 0, 14), limb(20, 8, 0, 60, -30), limb(50, 50, 20, 74, 0), BACK_HAND, held(-1.05, .1, -.8, 40, 36, 0, 92))},
    "Slam": {        # both hands come out: round his waist, and down with him. He is on top, the other one underneath: the floor is for him
        "wind": P((374, -8, 0, .05, .3), (6, -8), (-14, 4), limb(46, 12, 0, 96, -24), limb(66, 12, 0, 110, -20), limb(66, 64, 0, 26), limb(66, 64, 0, 26)),
        "hit": P((362, 16, 0, -.2, -.35), (0, 14), (-2, -22, 12), limb(-8, 10, 0, 40, -34), limb(38, 12, 0, 84, -24), hand(.45, .35, -2.3, 60, 40, -40, 60), hand(-.45, .15, -2.35, 60, 40, 40, 60)),
        "thru": P((360, 60, 0, -.7, -.45), (0, 10), (0, -40, 6), limb(-16, 10, 0, 36, -36), limb(40, 16, 0, 92, -24), hand(.8, -1.1, -2.3, 60, 40, -40, 60), hand(-.8, -1.2, -2.3, 60, 40, 40, 60)),
        "ride": P((360, 94, 0, -1.3, -.5), (0, 2), (0, -46), limb(-4, 10, 0, 16, -42), limb(56, 22, 0, 104, -20), hand(1.0, -2.55, -1.7, 60, 30, -30, 50), hand(-1.0, -2.55, -1.7, 60, 30, 30, 50)),
        "land": dict(P((356, 46, 0), (0, 22), (2, -40), on(.75, .55, -20, -34), on(-.95, -1.0, 12), hand(.5, -2.2, -2.0, 50, 16, 0, 16), limb(-34, 44, 0, 36)), air=False, root={"turn": 356, "pitch": 46, "sink": 1.15, "z": -.45})},
    # his finishers: he does not go down along with him, he is on top of him, a knee on each side and both hands at his collar
    "SlamOver": {
        "wind": P((-6, -14, 0, .35, .2), (0, -8), (0, 10), limb(70, 14, 0, 116, -20), limb(84, 14, 0, 126, -20), limb(120, 26, 0, 60), limb(120, 26, 0, 60)),
        "hit": P((-2, -2, 0, .45, -.5), (0, 10), (0, 8), limb(100, 20, 0, 118, -20), limb(108, 20, 0, 124, -20), hand(.42, 1.5, -2.2, 80, 24, -20, 40), hand(-.42, 1.5, -2.2, 80, 24, 20, 40)),
        "thru": P((0, 14, 0, .35, -1.35), (0, 14), (0, 0), limb(98, 24, 0, 122, -20), limb(104, 24, 0, 126, -20), hand(.42, .35, -3.0, 80, 24, -20, 30), hand(-.42, .35, -3.0, 80, 24, 20, 30)),
        "ride": P((0, 22, 0, -.65, -2.35), (0, 16), (0, -14), limb(92, 26, 0, 134, -30), limb(98, 26, 0, 138, -30), hand(.42, -1.7, -3.75, 70, 20, -20, 24), hand(-.42, -1.7, -3.75, 70, 20, 20, 24)),
        "land": P((0, 34, 0, -1.0, -2.45), (0, 22), (0, -30), limb(92, 28, 0, 138, -30), limb(98, 28, 0, 142, -30), hand(.42, -1.95, -3.85, 70, 20, -20, 24), hand(-.42, -1.95, -3.85, 70, 20, 20, 24))},
    # in the gate: one hand at the collar, the other fist up there all the way down; it lands with the floor
    "SlamFist": {
        "wind": P((-24, -16, 0, .35, .2), (-14, -8), (30, 10), limb(70, 14, 0, 116, -20), limb(84, 14, 0, 126, -20), limb(-40, 40, 0, 96), limb(120, 26, 0, 60)),
        "hit": P((-18, -2, 0, .45, -.5), (-12, 8), (26, 8), limb(100, 20, 0, 118, -20), limb(108, 20, 0, 124, -20), limb(-30, 50, 0, 112), hand(-.3, 1.5, -2.2, 80, 24, 20, 40)),
        "thru": P((-26, 10, 0, .35, -1.35), (-20, 8), (40, 0), limb(98, 24, 0, 122, -20), limb(104, 24, 0, 126, -20), limb(130, 70, 0, 96), hand(-.3, .35, -3.0, 80, 24, 20, 30)),
        "ride": P((-30, 14, 0, -.6, -2.35), (-26, 4), (50, -10), limb(92, 26, 0, 134, -30), limb(98, 26, 0, 138, -30), limb(166, 44, 0, 78), hand(-.25, -1.7, -3.7, 70, 20, 20, 24)),
        "land": P((24, 40, 0, -1.0, -2.45), (16, 26), (-34, -36), limb(92, 28, 0, 138, -30), limb(98, 28, 0, 142, -30), hand(.05, -1.85, -3.6, 60, 14, 0, 6), limb(-30, 44, 0, 70))},
    "AirFlip": {     # out of a jump: over himself, his hand not leaving his back, and one heel opens on him
        "wind": P((0, 72, 0, .45, .1), (0, 30), (0, 22), TUCK_R, TUCK_L, BACK_HAND, held(-.3, -.5, -1.2, 50, 10, 0, 90)),
        "hold": P((0, 206, 0, .8, .0), (0, 32), (0, 24), TUCK_R, TUCK_L, BACK_HAND, held(-.3, -.6, -1.2, 45, 10, 0, 86)),
        "hit": P((0, 338, 0, .7, -1.0), (0, 2), (0, 10), kick(.15, 2.0, -3.02, 108, 4, 0, 3, 5, 0), limb(40, 6, 0, 122, -25), BACK_HAND, limb(16, 76, 0, 20)),
        "thru": P((0, 348, 0, .65, -1.05), (0, 10), (0, 0), kick(.15, .8, -3.02, 88, 4, 0, 0, 5, 0), limb(36, 6, 0, 126, -25), BACK_HAND, limb(4, 86, 0, 14)),
        "stay": P((0, 356, 0, .5, -.7), (0, 8), (0, -6), limb(50, 5, 0, 22, -5), limb(28, 6, 0, 102, -28), BACK_HAND, limb(18, 68, 0, 30))},
}

# ------------------------------------------------------------------ FLASHSTEP: the blade never stops
AIR["Flashstep"] = {
    "Leap": {        # he is already gone: laid along his own way up, the arms left behind
        "push": P((-10, 34, 0, 0, -.2), (0, 14), (6, -46), limb(-26, 4, 0, 10, -42), limb(96, 5, 0, 108, -20), limb(-58, 16, 0, 8, twist=90), limb(-58, 16, 0, 8)),
        "rise": P((-4, 22, 0, .1, -.1), (0, 10), (2, -42), limb(-18, 4, 0, 24, -42), limb(-10, 4, 0, 40, -42), limb(-66, 18, 0, 6, twist=90), limb(-66, 18, 0, 6)),
        "coil": P((26, 26, 0, -.1, .1), (16, 14), (-38, -36), limb(-20, 8, 0, 66, -34), limb(74, 8, 0, 112, -20), held(-.85, -.75, -.75, 35, -20, 60, 60, twist=90), limb(-54, 30, 0, 24))},
    "Air1": {        # from the hip to the sky, and he goes up with the edge
        "wind": P((36, 32, 0, -.25, .15), (18, 16), (-50, -42), limb(-14, 8, 0, 72, -34), limb(82, 8, 0, 122, -20), held(-.85, -.85, -.7, 30, -22, 60, 58, twist=90), limb(-62, 32, 0, 18)),
        "hit": P((-14, 2, 0, .45, -1.15), (-6, -2), (18, -6), limb(-30, 8, 0, 22, -40), limb(62, 8, 0, 86, -25), hand(.4, 1.9, -3.12, 95, 20, -10, 4, twist=90), limb(-30, 46, 0, 40)),
        "thru": P((-50, -16, 0, .85, -1.0), (-22, -12), (60, 12), limb(-38, 8, 0, 10, -42), limb(48, 8, 0, 70, -28), limb(158, 26, 0, 4, twist=90), limb(-6, 62, 0, 28)),
        "stay": P((-44, -8, 0, .5, -.6), (-16, -6), (52, 6), limb(-24, 8, 0, 30, -40), limb(40, 8, 0, 70, -28), limb(140, 34, 0, 16, twist=90), limb(-4, 54, 0, 36))},
    "Air2": {        # the edge is up there: it comes back down by the other slant, from his shoulder to his hip
        "wind": P((-54, -8, 0, .35, .05), (-18, -8), (66, 8), limb(8, 8, 0, 66, -32), limb(44, 8, 0, 94, -26), hand(1.2, 3.6, .3, 160, 24, 0, 40, twist=90), held(-.5, .3, -1.3, 70, 14, 10, 96)),
        "hit": P((14, 10, -4, .45, -1.0), (12, 8), (-24, -12), limb(-26, 10, 0, 28, -40), limb(34, 10, 0, 76, -30), hand(.1, 1.75, -3.12, 88, 8, 10, 4, twist=90), limb(-48, 40, 0, 26)),
        "thru": P((50, 16, -6, .45, -1.0), (22, 12), (-68, -16), limb(-36, 12, 0, 18, -42), limb(22, 12, 0, 64, -32), hand(-1.55, .1, -2.35, 50, -34, 40, 6, twist=90), limb(-62, 44, 0, 18)),
        "stay": P((42, 8, -4, .38, -.65), (16, 8), (-56, -10), limb(-22, 12, 0, 32, -40), limb(24, 12, 0, 68, -32), held(-1.0, -.5, -1.0, 40, -26, 50, 70, twist=90), limb(-46, 42, 0, 28))},
    "AirDrive": {    # the edge stays up behind him; the free hand opens on his chest and puts him away
        "wind": P((-26, -4, 0, .3, .35), (-8, -2), (32, 2), limb(16, 8, 0, 72, -32), limb(66, 8, 0, 110, -24), limb(146, 30, 0, 30, twist=90), held(-.6, .2, -.8, 40, 18, 20, 126)),
        "hit": P((-66, 10, 0, .35, -1.0), (-16, 6), (78, -10), limb(-34, 8, 0, 14, -42), limb(54, 8, 0, 88, -26), limb(130, 46, 0, 14, twist=90), hand(-.05, 1.5, -3.2, 60, 82, 0, 3, swing=-76)),
        "thru": P((-74, 13, 0, .36, -1.2), (-18, 7), (86, -12), limb(-40, 8, 0, 8, -43), limb(48, 8, 0, 84, -28), limb(136, 52, 0, 8, twist=90), hand(.0, 1.55, -3.4, 60, 86, 0, 1, swing=-82)),
        "stay": P((-62, 8, 0, .3, -.75), (-14, 6), (74, -8), limb(-26, 8, 0, 22, -41), limb(48, 8, 0, 86, -28), limb(128, 44, 0, 18, twist=90), limb(74, 62, 0, 12, swing=-70))},
    "AirSpike": {    # the other hand joins the first one up there; knees drawn up, the point goes straight down
        "wind": P((-16, -14, 0, .45, .1), (-4, -14), (18, 12), limb(12, 10, 0, 98, -34), limb(22, 10, 0, 106, -34), limb(168, -6, 0, 36, twist=60), limb(166, -8, 0, 42)),
        "hit": P((2, 16, 0, 1.0, -.95), (0, 16), (-2, -22), limb(40, 12, 0, 124, -34), limb(46, 12, 0, 130, -34), hand(.16, 2.95, -3.05, 95, -6, 0, 10, twist=60), hand(-.12, 3.15, -2.9, 95, -6, 0, 16)),
        "thru": P((2, 26, 0, 1.0, -1.0), (0, 26), (-2, -36), limb(46, 12, 0, 128, -34), limb(52, 12, 0, 132, -34), hand(.16, 1.0, -2.95, 55, -6, 0, 6, twist=60), hand(-.12, 1.25, -2.85, 58, -6, 0, 12)),
        "stay": P((2, 16, 0, .7, -.6), (0, 20), (-2, -28), limb(26, 12, 0, 100, -34), limb(32, 12, 0, 106, -34), limb(34, -4, 0, 16, twist=60), limb(34, -4, 0, 20))},
    "AirSwitch": {   # he is past him when it opens: a knee drawn in, the arm still out behind
        "wind": P((30, 24, 0, .0, .1), (16, 14), (-42, -34), limb(50, 8, 0, 112, -26), limb(60, 8, 0, 120, -26), held(-.9, .0, -.7, 50, -30, 60, 90, twist=90), limb(-40, 40, 0, 30)),
        "hit": P((-26, 22, -10, .3, -.95), (-10, 12), (34, -30), limb(-34, 10, 0, 20, -42), limb(88, 8, 0, 122, -22), hand(.45, 1.5, -3.08, 88, 24, -10, 4, twist=90), limb(-56, 46, 0, 14)),
        "thru": P((-96, 26, -18, .35, -1.3), (-26, 12), (78, -28), limb(-44, 12, 0, 12, -44), limb(96, 8, 0, 128, -20), limb(64, 92, 0, 3, twist=90), limb(-70, 52, 0, 8)),
        "stay": P((-86, 18, -10, .3, -.8), (-20, 10), (72, -20), limb(-30, 12, 0, 28, -42), limb(80, 8, 0, 116, -22), limb(56, 80, 0, 10, twist=90), limb(-58, 50, 0, 16))},
    "Slam": {        # a foot on his chest, as on a branch: he pushes off it. The one goes down, the other is already leaving
        "wind": P((26, -2, 0, 1.0, .1), (8, 12), (-32, -14), limb(112, 8, 0, 142, 8), limb(8, 8, 0, 76, -32), held(-.9, -.3, -1.0, 45, -26, 50, 80, twist=90), limb(-10, 48, 0, 50)),
        "hit": P((4, -14, 0, 1.85, -1.3), (0, 8), (-4, -6), kick(.15, 1.65, -2.98, 80, 5, 0, 40, 10, 0), limb(-6, 8, 0, 70, -32), held(-.8, -.2, -1.1, 50, -20, 50, 84, twist=90), limb(-20, 62, 0, 30)),
        "thru": P((0, -32, 0, 2.05, -.7), (0, -4), (0, 6), kick(.15, .6, -2.9, 84, 5, 0, 0, 5, 0), limb(-20, 8, 0, 42, -36), limb(-14, 74, 0, 10, twist=90), limb(-30, 76, 0, 14)),
        "stay": P((-10, -18, 0, 1.9, -.1), (0, 4), (10, -8), limb(56, 8, 0, 44, -10), limb(12, 8, 0, 68, -32), limb(4, 58, 0, 50, twist=90), limb(-10, 60, 0, 36)),
        "fall": P((-34, 4, 0, 1.6, 0), (-8, 8), (40, -20), limb(-10, 8, 0, 50, -34), limb(38, 8, 0, 84, -26), held(.55, -.1, -1.25, 60, 10, 20, 92, twist=90), limb(-30, 36, 0, 30))},
    "AirFlip": {     # out of a jump: knees up, and the edge goes across as he passes; nothing more
        "wind": P((54, 8, 0, .2, .2), (20, 8), (-68, -12), limb(86, 8, 0, 128, -24), limb(94, 8, 0, 134, -24), held(-.95, .35, -.6, 60, -30, 50, 96, twist=90), held(-.6, .1, -1.0, 50, 14, 10, 104)),
        "hit": P((-4, 10, 0, .75, -1.0), (-2, 8), (4, -14), limb(92, 10, 0, 134, -24), limb(100, 10, 0, 140, -24), hand(.45, 2.45, -3.08, 92, 22, -12, 4, twist=90), limb(-30, 50, 0, 30)),
        "thru": P((-54, 12, 0, .78, -1.05), (-20, 8), (68, -14), limb(82, 12, 0, 126, -26), limb(94, 12, 0, 136, -24), hand(2.35, 2.3, -1.6, 84, 66, -44, 3, twist=90), limb(-44, 54, 0, 20)),
        "stay": P((-46, 6, 0, .5, -.7), (-16, 6), (58, -8), limb(40, 10, 0, 86, -30), limb(62, 10, 0, 108, -26), hand(2.15, 1.9, -1.4, 76, 62, -40, 14, twist=90), limb(-36, 50, 0, 28))},
}

# ------------------------------------------------------------------ MIRAGE: he does not hurry, not even up there
STILL_R, STILL_L = limb(-2, 3, 0, 8, -38), limb(-8, 3, 0, 22, -38)               # legs that hang together
AIR["Mirage"] = {
    "Leap": {        # he rises as he stands: the robe closed, the feet together
        "push": P((-30, 0, 0, 0, 0), (-2, 0), (30, -14), limb(-6, 3, 0, 10, -40), limb(20, 4, 0, 40, -36), held(.2, -.1, -.95, 38, 12, 0, 118), ROBE),
        "rise": P((-34, -2, 0, .1, 0), (-2, 0), (34, -8), STILL_R, STILL_L, held(.2, -.1, -.95, 38, 12, 0, 118), ROBE),
        "coil": P((-46, -2, 0, .1, .1), (-8, 0), (52, 2), STILL_R, limb(10, 4, 0, 44, -36), held(1.1, -.5, -.2, -20, 22, 0, 104, swing=-50), ROBE)},
    "Air1": {        # the palm, from the hip, under the chin; nothing else of him moves
        "wind": P((-56, 0, 0, .0, .15), (-12, 2), (64, 0), STILL_R, limb(14, 4, 0, 50, -36), held(1.2, -.7, .0, -40, 22, 0, 100, swing=-60), ROBE),
        "hit": P((20, -8, 0, .3, -1.55), (12, -4), (-30, 6), limb(-12, 3, 0, 10, -40), limb(4, 3, 0, 26, -38), hand(.0, 2.35, -3.75, 115, 6, 10, 3, swing=-78), ROBE),
        "thru": P((28, -13, 0, .45, -1.62), (16, -7), (-40, 10), limb(-16, 3, 0, 6, -42), limb(0, 3, 0, 22, -38), hand(-.05, 3.05, -3.52, 135, 6, 12, 1, swing=-80), ROBE),
        "stay": P((18, -8, 0, .3, -1.1), (12, -4), (-28, 6), limb(-10, 3, 0, 12, -40), limb(2, 3, 0, 26, -38), limb(122, 6, 10, 12, swing=-70), ROBE)},
    "Air2": {        # the same hand on its way back: its back, across his face. He has not turned round for so little
        "wind": P((36, -2, 0, .25, .15), (14, -2), (-48, 4), STILL_R, STILL_L, held(-.55, .6, -1.05, 84, -14, 40, 122), ROBE),
        "hit": P((4, 3, 0, .3, -1.9), (-2, 2), (-2, -2), limb(-6, 3, 0, 10, -40), limb(2, 3, 0, 24, -38), hand(.2, 2.6, -4.2, 96, 14, -14, 4), ROBE),
        "thru": P((-26, 3, 0, .3, -1.85), (-14, 2), (38, -2), limb(-8, 3, 0, 12, -40), limb(4, 3, 0, 26, -38), limb(96, 62, 0, 3), ROBE),
        "stay": P((-20, 2, 0, .3, -1.25), (-10, 0), (30, 0), STILL_R, STILL_L, limb(84, 54, 0, 14), ROBE)},
    "AirDrive": {    # the flat of the hand on his chest. He leans on it, hardly; the other one leaves
        "wind": P((-36, 0, 0, .2, .2), (-10, 2), (44, 2), STILL_R, limb(8, 4, 0, 38, -36), held(.95, .0, -.5, 10, 26, 0, 126, swing=-60), ROBE),
        "hit": P((34, 3, 0, .3, -.95), (12, 2), (-44, -2), limb(-10, 3, 0, 8, -41), limb(2, 3, 0, 24, -38), hand(.0, 1.5, -3.2, 88, 8, 6, 3, swing=-78), ROBE),
        "thru": P((46, 5, 0, .3, -1.15), (16, 3), (-60, -4), limb(-14, 3, 0, 5, -42), limb(-2, 3, 0, 20, -39), hand(.0, 1.5, -3.42, 88, 8, 8, 1, swing=-82), ROBE),
        "stay": P((36, 2, 0, .28, -.7), (12, 1), (-46, 0), STILL_R, STILL_L, limb(82, 12, 6, 12, swing=-74), ROBE)},
    "AirSpike": {    # the arm goes up, all the way; the edge of the hand comes down on him. The rest of him is a post
        "wind": P((-16, -5, 0, .6, .0), (-6, -5), (20, 6), STILL_R, STILL_L, hand(1.05, 4.05, .0, 170, 15, 0, 8, twist=80), ROBE),
        "hold": P((-20, -7, 0, .7, .05), (-8, -7), (26, 8), STILL_R, STILL_L, hand(1.05, 4.1, .3, 174, 15, 0, 8, twist=80), ROBE),
        "hit": P((10, 4, 0, .95, -.8), (6, 4), (-14, -10), limb(-10, 4, 0, 10, -41), limb(-2, 4, 0, 24, -39), hand(.2, 3.05, -3.05, 100, 8, 0, 4, twist=90), ROBE),
        "thru": P((18, 8, 0, .95, -.85), (10, 9), (-26, -24), limb(-14, 4, 0, 8, -42), limb(-6, 4, 0, 22, -40), hand(.15, 1.4, -3.05, 66, 6, 0, 2, twist=90), ROBE),
        "stay": P((12, 5, 0, .75, -.6), (6, 7), (-16, -20), STILL_R, STILL_L, limb(42, 8, 0, 10, twist=90), ROBE)},
    "AirSwitch": {   # he is at his side, and is not looking at him: two fingers at the temple
        "wind": P((10, 0, 0, .2, .1), (-4, 0), (-10, 4), STILL_R, STILL_L, held(-.35, .5, -1.1, 78, -6, 40, 122), ROBE),
        "hit": P((66, -2, 0, .35, -1.5), (12, 0), (30, 6), limb(-10, 3, 0, 8, -40), limb(-2, 3, 0, 20, -40), hand(.05, 2.75, -3.64, 60, 85, 0, 3), ROBE),
        "thru": P((72, -3, 0, .4, -1.62), (15, 0), (38, 8), limb(-12, 3, 0, 6, -40), limb(-4, 3, 0, 18, -40), hand(.1, 2.8, -3.78, 60, 88, 0, 1), ROBE),
        "stay": P((64, -2, 0, .35, -.8), (10, 0), (30, 6), STILL_R, STILL_L, limb(52, 82, 0, 14), ROBE)},
    "Slam": {        # a hand on the top of his head, as one puts out a candle. He watches him go
        "wind": P((-32, -2, 0, .9, .1), (-10, -2), (40, -8), STILL_R, STILL_L, held(1.05, .55, -.75, 40, 50, 0, 118, swing=-70), ROBE),
        "hit": P((18, 2, 0, 1.6, -.95), (8, 4), (-24, -20), limb(-6, 3, 0, 10, -40), limb(2, 3, 0, 22, -38), hand(.05, 3.5, -3.2, 100, 8, 0, 8, swing=-88), ROBE),
        "thru": P((28, 6, 0, 1.55, -1.05), (12, 10), (-38, -34), limb(-8, 3, 0, 10, -41), limb(0, 3, 0, 22, -39), hand(.05, 1.7, -3.15, 66, 8, 0, 3, swing=-88), ROBE),
        "stay": P((20, 4, 0, 1.6, -.8), (8, 8), (-26, -36), STILL_R, STILL_L, limb(48, 10, 0, 8, swing=-70), ROBE),
        "fall": P((-26, 0, 0, 1.6, 0), (-2, 0), (28, -20), STILL_R, STILL_L, held(.2, -.1, -.95, 38, 12, 0, 118), ROBE)},
    "AirFlip": {     # out of a jump: he steps down on him, as on a stair, the robe closed
        "wind": P((-30, -6, 0, .25, .15), (-4, 0), (34, -4), limb(98, 4, 0, 132, 5), limb(12, 4, 0, 50, -36), held(.2, -.1, -.95, 38, 12, 0, 118), ROBE),
        "hit": P((-18, -20, 0, .75, -1.0), (-4, 2), (20, 6), kick(.1, 1.55, -3.02, 96, 4, 0, 4, 5, 0), limb(4, 4, 0, 48, -36), held(.2, -.1, -.95, 38, 12, 0, 118), ROBE),
        "thru": P((-16, -24, 0, .75, -1.16), (-4, 2), (18, 8), kick(.1, 1.2, -3.18, 88, 4, 0, 0, 5, 0), limb(0, 4, 0, 46, -37), held(.2, -.1, -.95, 38, 12, 0, 118), ROBE),
        "stay": P((-22, -12, 0, .55, -.7), (-4, 2), (24, 0), limb(46, 4, 0, 24, -5), limb(4, 4, 0, 40, -37), held(.2, -.1, -.95, 38, 12, 0, 118), ROBE)},
}

# ------------------------------------------------------------------ GENTLEFIST: one axis through both hands, and he turns about it
AIR["GentleFist"] = {
    "Leap": {        # he goes up turning, the arms out like a balance
        "push": P((-60, 0, 0, 0, 0), (-8, 0), (60, -10), limb(-10, 5, 0, 14, -40), limb(60, 6, 0, 90, -25), limb(52, 60, 0, 14, swing=-50), limb(52, 60, 0, 14, swing=-50)),
        "rise": P((-190, 0, 0, .1, 0), (-10, 0), (-30, 0), limb(4, 5, 0, 40, -38), limb(30, 6, 0, 74, -30), limb(60, 74, 0, 10, swing=-60), limb(60, 74, 0, 10, swing=-60)),
        "coil": P((-318, 6, 0, -.05, .1), (6, 6), (-46, -8), limb(-6, 6, 0, 56, -36), limb(56, 8, 0, 100, -25), limb(-24, 40, 0, 40, swing=-60), held(.1, -.6, -1.1, 40, 0, 30, 96, swing=-60))},
    "Air1": {        # low to high: the left palm goes up under his ribs, the right one down behind, a single line
        "wind": P((44, 10, 0, -.15, .2), (12, 10), (-54, -16), limb(-4, 6, 0, 62, -36), limb(62, 8, 0, 108, -25), limb(-12, 40, 0, 40, swing=-60), held(.2, -.8, -1.0, 32, -4, 34, 92, swing=-60)),
        "hit": P((-70, -8, -8, .2, -.55), (-12, -4), (74, 4), limb(-24, 8, 0, 14, -40), limb(28, 8, 0, 60, -32), hand(.1, .3, 1.8, -60, 80, 0, 5, swing=-60), hand(.0, 1.85, -3.2, 85, 82, 0, 3, swing=-76)),
        "thru": P((-78, -13, -11, .35, -.68), (-14, -6), (80, 6), limb(-30, 8, 0, 8, -42), limb(22, 8, 0, 54, -34), hand(.05, .0, 1.8, -65, 82, 0, 2, swing=-68), hand(.05, 2.25, -3.3, 95, 84, 0, 1, swing=-80)),
        "stay": P((-70, -8, -6, .25, -.5), (-10, -4), (72, 4), limb(-20, 8, 0, 20, -40), limb(24, 8, 0, 60, -32), limb(-48, 66, 0, 12, swing=-60), limb(80, 62, 0, 14, swing=-70))},
    "Air2": {        # right round the same axis: the other palm at the heart
        "wind": P((-150, 4, 0, .1, -.1), (-10, 4), (-20, -4), limb(30, 8, 0, 88, -32), limb(38, 8, 0, 92, -32), limb(40, 58, 0, 40, swing=-60), limb(26, 56, 0, 44, swing=-60)),
        "hold": P((-226, 4, 0, .2, -.2), (-10, 4), (-30, -4), limb(34, 8, 0, 92, -32), limb(40, 8, 0, 94, -32), held(.8, .0, -.9, 45, 28, 0, 92, swing=-60), limb(22, 60, 0, 36, swing=-60)),
        "hit": P((-286, 4, 6, .3, -.6), (12, 4), (-78, -4), limb(20, 10, 0, 60, -34), limb(-20, 10, 0, 16, -40), hand(.0, 1.6, -3.2, 60, 85, 0, 3, swing=-76), hand(-.05, 1.5, 1.7, -60, 85, 0, 6, swing=-60)),
        "thru": P((-278, 5, 8, .3, -.74), (14, 5), (-80, -5), limb(14, 10, 0, 54, -34), limb(-28, 10, 0, 10, -42), hand(-.05, 1.6, -3.36, 60, 88, 0, 1, swing=-80), hand(.05, 1.5, 1.75, -65, 88, 0, 2, swing=-70)),
        "stay": P((-284, 4, 4, .28, -.55), (10, 4), (-74, -4), limb(20, 10, 0, 62, -34), limb(-16, 10, 0, 24, -40), limb(64, 66, 0, 14, swing=-66), limb(-40, 64, 0, 14, swing=-60))},
    "AirDrive": {    # his stance, taken up there: the front knee bent, the back leg long, both palms one over the other
        "wind": P((-26, 6, 0, .15, .35), (-6, 8), (30, -12), limb(30, 8, 0, 98, -30), limb(72, 8, 0, 118, -24), held(.9, -.1, -.4, 10, 26, 0, 118, swing=-60), held(-.9, -.1, -.4, 10, 26, 0, 118, swing=-60)),
        "hit": P((-4, 18, 0, .3, -1.0), (-2, 8), (4, -22), limb(-42, 8, 0, 10, -42), limb(66, 8, 0, 98, -24), hand(.2, 1.75, -3.15, 96, 4, 30, 4, swing=-78), hand(-.2, .95, -3.15, 80, 4, 30, 4, swing=-78)),
        "thru": P((-4, 23, 0, .32, -1.2), (-2, 8), (4, -26), limb(-48, 8, 0, 5, -43), limb(62, 8, 0, 94, -26), hand(.2, 1.8, -3.36, 98, 4, 30, 1, swing=-84), hand(-.2, 1.0, -3.36, 82, 4, 30, 1, swing=-84)),
        "stay": P((-4, 12, 0, .28, -.75), (-2, 6), (4, -16), limb(-32, 8, 0, 22, -41), limb(56, 8, 0, 94, -28), limb(82, 6, 20, 22, swing=-72), limb(70, 6, 20, 26, swing=-72))},
    "AirSpike": {    # the same axis, stood upright: one palm at the sky, the other one down on him
        "wind": P((-38, -5, 0, .5, .1), (-10, -6), (48, 6), limb(10, 8, 0, 64, -34), limb(24, 8, 0, 78, -32), limb(166, 22, 0, 24, swing=-60), held(-.5, -.2, -1.1, 50, 12, 30, 96, swing=-60)),
        "hit": P((18, 5, 0, .95, -.85), (10, 7), (-26, -14), limb(-18, 8, 0, 18, -41), limb(14, 8, 0, 58, -34), hand(.1, 3.15, -2.98, 100, 8, 0, 8, swing=-86), limb(150, 44, 0, 10, swing=-60)),
        "thru": P((28, 9, 0, .95, -.95), (14, 11), (-40, -26), limb(-26, 8, 0, 12, -42), limb(8, 8, 0, 52, -35), hand(.05, 1.45, -3.05, 66, 6, 0, 3, swing=-88), limb(170, 24, 0, 3, swing=-60)),
        "stay": P((20, 5, 0, .75, -.6), (10, 8), (-28, -20), limb(-16, 8, 0, 24, -40), limb(14, 8, 0, 60, -34), limb(40, 8, 0, 10, swing=-80), limb(160, 32, 0, 12, swing=-60))},
    "AirSwitch": {   # round his flank: one palm high, one low, on the same side of him
        "wind": P((58, 8, 0, .1, .1), (14, 8), (-66, -10), limb(40, 8, 0, 96, -30), limb(20, 8, 0, 74, -34), held(1.0, .2, -.3, -10, 34, 0, 112, swing=-60), held(-1.0, -.4, -.4, 10, 24, 0, 100, swing=-60)),
        "hit": P((-40, 14, 10, .35, -1.05), (-10, 8, 6), (46, -14, -10), limb(-30, 10, 0, 16, -42), limb(48, 10, 0, 92, -28), hand(.35, 2.05, -3.05, 98, 16, 30, 4, swing=-76), hand(-.1, .55, -3.1, 74, 30, 12, 3, swing=-76)),
        "thru": P((-46, 16, 12, .35, -1.25), (-12, 9, 7), (54, -16, -12), limb(-36, 10, 0, 10, -42), limb(42, 10, 0, 88, -30), hand(.35, 2.1, -3.24, 98, 16, 32, 1, swing=-82), hand(-.05, .5, -3.3, 74, 32, 12, 1, swing=-82)),
        "stay": P((-40, 12, 8, .32, -.7), (-10, 8, 4), (46, -12, -8), limb(-24, 10, 0, 24, -40), limb(44, 10, 0, 92, -30), limb(86, 18, 24, 24, swing=-70), limb(56, 26, 12, 26, swing=-70))},
    "Slam": {        # both palms from above, his weight behind them, sat in his stance on nothing. The last one goes to the ground; he stays on his axis
        "wind": P((-22, -8, 0, 1.0, .1), (-4, -8), (26, 4), limb(24, 16, 0, 88, -30), limb(34, 16, 0, 98, -29), limb(146, 26, 0, 66, swing=-60), limb(146, 26, 0, 66, swing=-60)),
        "hit": P((0, 8, 0, 1.75, -1.0), (0, 10), (0, -20), limb(52, 38, 0, 98, -24), limb(58, 38, 0, 104, -24), hand(.3, 2.1, -3.05, 80, 4, 20, 6, swing=-84), hand(-.3, 2.1, -3.05, 80, 4, 20, 6, swing=-84)),
        "thru": P((0, 14, 0, 1.55, -1.1), (0, 16), (0, -32), limb(60, 42, 0, 108, -22), limb(66, 42, 0, 114, -22), hand(.25, .75, -2.85, 54, 4, 20, 2, swing=-88), hand(-.25, .75, -2.85, 54, 4, 20, 2, swing=-88)),
        "stay": P((0, 8, 0, 1.6, -.6), (0, 12), (0, -32), limb(46, 38, 0, 94, -26), limb(52, 38, 0, 100, -26), limb(36, 10, 10, 10, swing=-70), limb(36, 10, 10, 10, swing=-70)),
        "fall": P((-32, 2, 0, 1.6, 0), (-4, 4), (36, -18), limb(6, 16, 0, 44, -34), limb(34, 16, 0, 78, -30), limb(40, 56, 0, 14, swing=-60), limb(40, 56, 0, 14, swing=-60))},
    "AirFlip": {     # out of a jump: he comes down turning like a seed, upright, and the palm is at the end of the turn
        "wind": P((112, 4, 0, .25, .1), (10, 4), (-20, -4), limb(24, 8, 0, 82, -32), limb(32, 8, 0, 90, -32), limb(56, 66, 0, 24, swing=-60), limb(56, 66, 0, 24, swing=-60)),
        "hold": P((238, 4, 0, .45, -.1), (12, 4), (24, -6), limb(20, 8, 0, 76, -34), limb(28, 8, 0, 84, -33), limb(66, 74, 0, 14, swing=-60), limb(66, 74, 0, 14, swing=-60)),
        "hit": P((374, 10, 0, .7, -.95), (10, 8), (-20, -16), limb(-26, 8, 0, 18, -41), limb(40, 8, 0, 86, -28), hand(.05, 2.35, -3.1, 100, 8, 10, 4, swing=-80), limb(-20, 70, 0, 8, swing=-60)),
        "thru": P((386, 14, 0, .7, -1.1), (14, 12), (-36, -26), limb(-34, 8, 0, 10, -42), limb(34, 8, 0, 80, -30), hand(.0, 1.35, -3.2, 78, 8, 12, 2, swing=-84), limb(-30, 78, 0, 4, swing=-66)),
        "stay": P((376, 8, 0, .5, -.7), (10, 8), (-24, -16), limb(-20, 8, 0, 24, -40), limb(34, 8, 0, 82, -30), limb(58, 14, 0, 14, swing=-72), limb(-16, 66, 0, 12, swing=-60))},
}

# ------------------------------------------------------------------ SAND: he does not fight up there either; he shows
AIR["Sand"] = {
    "Leap": {        # the sand carries him: arms folded, a foot barely ahead of the other
        "push": P((-8, 0, 0, 0, 0), (0, 0), (8, -18), limb(2, 4, 0, 8, -10), limb(14, 5, 0, 24, -12), FOLD_R, FOLD_L),
        "rise": P((-6, -4, 0, .05, 0), (0, 0), (6, -12), limb(0, 4, 0, 10, -14), limb(16, 5, 0, 30, -14), FOLD_R, FOLD_L),
        "coil": P((-12, -2, 0, .05, .05), (-6, 0), (18, 2), limb(0, 4, 0, 12, -16), limb(18, 5, 0, 34, -16), held(.35, .1, -1.2, 66, 18, 0, 108, swing=-20), FOLD_L)},
    "Air1": {        # one hand unfolds, and closes on nothing: that is enough
        "wind": P((-22, 2, 0, .05, .1), (-12, 4), (34, 2), limb(0, 4, 0, 14, -16), limb(22, 5, 0, 42, -18), held(.5, -.3, -1.1, 50, 16, 0, 112, swing=-10), FOLD_L),
        "hit": P((14, -4, 0, .15, -.25), (12, -2), (-22, 2), limb(-6, 4, 0, 10, -18), limb(12, 5, 0, 28, -18), hand(.45, 2.6, -2.7, 112, 10, 0, 4, swing=-62), FOLD_L),
        "thru": P((20, -8, 0, .22, -.32), (16, -5), (-30, 4), limb(-10, 4, 0, 8, -20), limb(8, 5, 0, 26, -20), hand(.4, 3.1, -2.6, 126, 8, 0, 2, swing=-20), FOLD_L),
        "stay": P((14, -4, 0, .15, -.2), (10, -2), (-20, 2), limb(-6, 4, 0, 12, -18), limb(12, 5, 0, 30, -18), hand(.5, 2.7, -2.5, 116, 10, 0, 12, swing=-10), FOLD_L)},
    "Air2": {        # the other arm, from across him, wipes him out of the way
        "wind": P((-36, 4, 0, .1, .1), (-24, 4), (56, 0, -5), limb(4, 5, 0, 20, -18), limb(26, 6, 0, 50, -20), limb(-18, 28, 0, 34), held(.75, .4, -.95, 65, -20, -50, 100)),
        "hit": P((4, 0, 0, .18, -.25), (6, 0), (-10, 0, -5), limb(-4, 6, 0, 14, -20), limb(14, 7, 0, 34, -20), limb(-6, 34, 0, 26), hand(-.45, 2.1, -2.75, 96, 14, -5, 5, swing=-20)),
        "thru": P((30, -2, 0, .2, -.2), (28, -2), (-54, 2, -6), limb(-8, 8, 0, 12, -20), limb(8, 9, 0, 32, -20), limb(16, 38, 0, 32), {"swung": 44, "lift": 6}),
        "stay": P((24, 0, 0, .18, -.15), (22, 0), (-42, 0, -5), limb(-4, 7, 0, 14, -20), limb(12, 8, 0, 34, -20), limb(10, 34, 0, 30), {"swung": 34, "lift": -6})},
    "Slam": {        # both hands up, and down: that is the sand's work. He has not moved, and folds his arms again
        "wind": P((-10, -3, 0, .9, .05), (-2, -4), (12, 4), limb(-2, 4, 0, 12, -20), limb(14, 5, 0, 32, -20), limb(118, 30, 0, 44, swing=-30), limb(118, 30, 0, 44, swing=-30)),
        "hold": P((-8, -6, 0, 1.4, .05), (0, -8), (8, 6), limb(-6, 4, 0, 14, -22), limb(10, 5, 0, 32, -22), limb(162, 26, 0, 14, swing=-50), limb(162, 26, 0, 14, swing=-50)),
        "hit": P((0, 4, 0, 1.6, -.2), (0, 6), (0, -18), limb(-6, 5, 0, 12, -24), limb(8, 6, 0, 28, -24), limb(74, 20, 0, 10), limb(74, 20, 0, 10)),
        "thru": P((0, 7, 0, 1.6, -.25), (0, 10), (0, -28), limb(-8, 5, 0, 12, -26), limb(6, 6, 0, 28, -26), limb(28, 18, 0, 8), limb(28, 18, 0, 8)),
        "stay": P((0, 4, 0, 1.6, -.1), (0, 8), (0, -28), limb(-4, 5, 0, 12, -24), limb(8, 6, 0, 28, -24), limb(20, 16, 0, 12), limb(20, 16, 0, 12)),
        "fall": P((-8, 0, 0, 1.6, 0), (0, 0), (8, -20), limb(2, 4, 0, 10, -16), limb(12, 5, 0, 24, -16), FOLD_R, FOLD_L)},
}

# ------------------------------------------------------------------ COPYCAT: a hand in the pocket, as long as he can
AIR["Copycat"] = {
    "Leap": {        # he hops after him, no more
        "push": P((-22, 6, 0, 0, 0), (4, 10), (20, -28), limb(-16, 6, 0, 24, -36), limb(78, 7, 0, 96, -20), POCKET, limb(20, 30, 0, 40)),
        "rise": P((-16, -4, 0, .05, 0), (4, 10), (14, -18), limb(14, 6, 0, 50, -34), limb(52, 7, 0, 84, -24), POCKET, limb(34, 36, 0, 44)),
        "coil": P((-40, -8, 0, .05, .15), (-4, 10), (42, -8), limb(-10, 7, 0, 48, -34), limb(74, 24, 10, 122, -10), POCKET, limb(30, 40, 0, 56))},
    "Air1": {        # the hand leaves the pocket for one flat stroke, and that is all of him that moves
        "wind": P((-36, -2, 0, .05, .2), (-14, 6), (50, -4), limb(-6, 6, 0, 50, -35), limb(54, 8, 0, 106, -24), held(.85, -.2, -.6, 20, 24, 0, 112, twist=90), limb(20, 32, 0, 60)),
        "hit": P((22, 2, 0, .3, -.95), (14, 6), (-32, -6), limb(-22, 7, 0, 26, -39), limb(34, 8, 0, 84, -28), hand(-.05, 1.65, -3.15, 86, 8, 10, 4, twist=90), limb(-10, 34, 0, 50)),
        "thru": P((42, 4, 0, .32, -1.0), (20, 8), (-58, -8), limb(-28, 8, 0, 20, -40), limb(28, 8, 0, 78, -30), hand(-1.35, 1.5, -2.65, 78, -28, 34, 8, twist=90), limb(-16, 36, 0, 46)),
        "stay": P((32, 2, 0, .28, -.65), (16, 8), (-44, -6), limb(-16, 7, 0, 30, -38), limb(30, 8, 0, 80, -29), held(-.8, .15, -1.15, 66, -22, 40, 96, twist=90), limb(-6, 34, 0, 52))},
    "Air2": {        # it goes back in the pocket, and the shoulders coming back send the other one: the heel of the hand, under the jaw
        "wind": P((42, 2, 0, .25, .1), (18, 8), (-58, -6), limb(14, 8, 0, 72, -31), limb(32, 8, 0, 88, -29), POCKET, held(-.9, .0, -.5, 20, 24, 0, 124)),
        "hit": P((-40, 2, 0, .35, -1.0), (-16, 6), (54, -4), limb(-20, 8, 0, 26, -39), limb(26, 8, 0, 74, -30), POCKET, hand(-.05, 2.3, -3.12, 100, 10, 0, 4, swing=-70)),
        "thru": P((-52, 2, 0, .38, -1.15), (-20, 6), (68, -4), limb(-26, 8, 0, 20, -40), limb(20, 8, 0, 68, -32), POCKET, hand(.1, 2.5, -3.28, 104, 12, 0, 1, swing=-76)),
        "stay": P((-42, 2, 0, .32, -.7), (-16, 8), (56, -4), limb(-14, 8, 0, 32, -38), limb(24, 8, 0, 72, -31), POCKET, limb(92, 20, 0, 26, swing=-60))},
    "AirDrive": {    # he sits down on the air, puts his sole on him, and pushes off
        "wind": P((-10, -18, 0, .1, .1), (0, 22), (10, -14), limb(118, 6, 0, 142, 5), limb(64, 7, 0, 112, -24), POCKET, limb(-14, 14, 0, 50)),
        "hit": P((-2, -44, 0, .25, -1.05), (0, 24), (2, 6), kick(.05, 1.35, -3.02, 118, 5, 0, 8, 5, 0), limb(60, 8, 0, 118, -20), POCKET, limb(-14, 14, 0, 50)),
        "thru": P((0, -54, 0, .25, -1.0), (0, 22), (0, 14), kick(.05, 1.45, -3.2, 118, 5, 0, 0, 5, 0), limb(54, 8, 0, 112, -20), POCKET, limb(-16, 14, 0, 48)),
        "stay": P((0, -46, 0, .3, -.2), (0, 20), (0, 10), limb(80, 6, 0, 34, 0), limb(48, 8, 0, 96, -24), POCKET, limb(-10, 18, 0, 50))},
    "AirSpike": {    # he is close: the point of the elbow, on the shoulder, all his weight on it for once
        "wind": P((-18, -5, 0, .5, -.1), (-10, -4), (26, 4), limb(8, 8, 0, 66, -32), limb(30, 8, 0, 88, -29), limb(158, 22, 0, 132), limb(10, 36, 0, 50)),
        "hit": P((30, 12, 0, 1.2, -1.75), (14, 14), (-40, -18), limb(-8, 9, 0, 44, -36), limb(22, 9, 0, 78, -31), limb(92, 14, 0, 138), limb(-20, 40, 0, 40)),
        "thru": P((38, 22, 0, 1.05, -1.9), (18, 22), (-50, -32), limb(-14, 9, 0, 40, -37), limb(16, 9, 0, 72, -32), limb(46, 12, 0, 134), limb(-30, 44, 0, 32)),
        "stay": P((26, 12, 0, .8, -1.1), (12, 16), (-34, -24), limb(-8, 9, 0, 42, -36), limb(20, 9, 0, 74, -31), limb(40, 14, 0, 118), limb(-14, 38, 0, 44))},
    "AirSwitch": {   # the hand is out of the pocket: he goes by, and it is already done
        "wind": P((50, 14, 0, .05, .1), (20, 12), (-66, -20), limb(44, 8, 0, 104, -28), limb(30, 8, 0, 92, -30), held(-.95, .1, -.75, 55, -30, 60, 85, twist=90), held(-1.0, -.3, -.5, 10, 25, 0, 90)),
        "hit": P((-20, 12, -8, .3, -.9), (-6, 8), (26, -18), limb(-28, 9, 0, 22, -40), limb(48, 9, 0, 88, -28), hand(.4, 1.8, -3.06, 92, 20, -8, 4, twist=90), limb(-18, 44, 0, 60)),
        "thru": P((-76, 12, -14, .35, -1.15), (-24, 8), (84, -16), limb(-36, 10, 0, 14, -42), limb(42, 9, 0, 84, -30), limb(82, 80, 0, 3, twist=90), limb(6, 56, 0, 66)),
        "stay": P((-66, 8, -8, .3, -.7), (-18, 8), (74, -12), limb(-24, 10, 0, 28, -40), limb(40, 9, 0, 84, -30), limb(60, 72, 0, 12, twist=90), limb(0, 48, 0, 66))},
    "Slam": {        # that hand closes on his collar, and sends him to the ground as one empties a bag. The other one is still in the pocket
        "wind": P((-28, -2, 0, .9, -.1), (-8, 8), (36, -12), limb(8, 8, 0, 62, -32), limb(30, 8, 0, 84, -29), POCKET, held(-.5, .6, -1.3, 84, 14, 0, 86)),
        "hit": P((-38, 6, 0, 1.6, -1.05), (-12, 10), (50, -20), limb(-10, 8, 0, 40, -36), limb(26, 8, 0, 80, -30), POCKET, hand(-.05, 2.0, -3.1, 80, 12, 0, 8)),
        "thru": P((28, 16, 0, 1.55, -1.0), (16, 18), (-42, -36), limb(-16, 9, 0, 36, -37), limb(20, 9, 0, 74, -31), POCKET, limb(26, 16, 0, 6)),
        "stay": P((42, 10, 0, 1.6, -.6), (16, 14), (-56, -34), limb(-10, 9, 0, 38, -36), limb(22, 9, 0, 74, -31), POCKET, limb(-14, 30, 0, 14)),
        "fall": P((-20, 2, 0, 1.6, 0), (0, 8), (22, -20), limb(-4, 6, 0, 30, -36), limb(20, 6, 0, 54, -32), POCKET, limb(8, 14, 0, 24))},
    "AirFlip": {     # out of a jump: one stroke, from over his shoulder to his belt; he is thinking of something else
        "wind": P((-38, -6, 0, .2, .15), (-14, -6), (48, 4), limb(30, 8, 0, 96, -28), limb(50, 8, 0, 110, -25), hand(1.15, 3.7, .2, 165, 20, 0, 34, twist=90), limb(14, 36, 0, 56)),
        "hit": P((18, 10, 0, .65, -.95), (12, 10), (-28, -14), limb(-12, 9, 0, 46, -36), limb(36, 9, 0, 90, -28), hand(.1, 2.5, -3.12, 98, 8, 6, 4, twist=90), limb(-20, 38, 0, 42)),
        "thru": P((36, 18, 0, .65, -1.05), (18, 18), (-50, -26), limb(-22, 10, 0, 38, -38), limb(28, 10, 0, 84, -30), hand(-.7, .6, -2.95, 58, -10, 26, 4, twist=90), limb(-32, 42, 0, 32)),
        "stay": P((28, 12, 0, .5, -.7), (14, 14), (-38, -20), limb(-14, 9, 0, 44, -36), limb(30, 9, 0, 86, -29), held(-.6, -.5, -1.15, 46, -14, 30, 70, twist=90), limb(-20, 38, 0, 42))},
}

# ------------------------------------------------------------------ LEGION: all of him, every time, and nothing kept back
AIR["Legion"] = {
    "Leap": {        # he throws himself up with whatever he has
        "push": P((-20, 4, 0, 0, -.1), (-4, -4), (22, -26), limb(-40, 14, 0, 30, -34), limb(96, 14, 0, 100, -15), limb(-30, 60, 0, 60), limb(150, 30, 0, 20)),
        "rise": P((14, 0, 0, .1, 0), (6, 0), (-18, -22), limb(64, 18, 0, 96, -20), limb(-26, 16, 0, 60, -34), limb(20, 74, 0, 40), limb(120, 50, 0, 30)),
        "coil": P((-44, 14, 0, -.1, .15), (-22, 18), (62, -34), limb(40, 16, 0, 104, -25), limb(66, 16, 0, 116, -25), held(1.2, -.8, .1, -45, 24, 0, 92), limb(60, 36, 0, 60))},
    "Air1": {        # the uppercut that takes him with it: he turns round his own fist
        "wind": P((-56, 24, 0, -.25, .15), (-26, 22), (76, -44), limb(46, 16, 0, 112, -25), limb(72, 16, 0, 124, -25), held(1.2, -1.0, .1, -50, 24, 0, 80), limb(50, 40, 0, 70)),
        "hit": P((26, -4, 0, .45, -.85), (16, -4), (-38, -2), limb(-34, 14, 0, 24, -38), limb(58, 14, 0, 96, -22), hand(.05, 2.45, -3.05, 130, 6, 0, 16), limb(-46, 50, 0, 24)),
        "thru": P((66, -18, 0, .95, -.8), (24, -12), (-66, 8), limb(-44, 14, 0, 12, -40), limb(46, 16, 0, 84, -26), hand(.0, 4.35, -1.6, 168, 2, 0, 8), limb(-62, 58, 0, 14)),
        "stay": P((58, -10, 0, .7, -.5), (18, -8), (-58, 4), limb(-30, 14, 0, 30, -38), limb(40, 16, 0, 80, -28), limb(152, 14, 0, 24), limb(-44, 56, 0, 24))},
    "Air2": {        # the windmill: over the top, a leg flying up behind him, his mouth open
        "wind": P((-48, -20, 0, .4, .15), (-16, -18), (58, 14), limb(-20, 14, 0, 72, -30), limb(70, 14, 0, 96, -20), limb(172, 28, 0, 20), limb(70, 30, 0, 30)),
        "hit": P((22, 14, 0, .5, -1.05), (12, 12), (-28, -14), limb(-30, 14, 0, 66, -32), limb(46, 16, 0, 96, -26), hand(.05, 2.65, -3.12, 100, 10, 5, 6), limb(-44, 66, 0, 26)),
        "thru": P((38, 22, 0, .5, -1.2), (18, 18), (-48, -24), limb(-46, 14, 0, 66, -34), limb(40, 16, 0, 98, -28), hand(-.4, 1.1, -3.1, 72, -4, 26, 8), limb(-74, 76, 0, 14)),
        "stay": P((28, 16, 0, .42, -.7), (12, 16), (-34, -20), limb(-30, 14, 0, 66, -32), limb(36, 16, 0, 94, -28), limb(46, 6, 0, 24), limb(-56, 70, 0, 22))},
    "AirDrive": {    # both feet, and he is flat on his back behind them
        "wind": P((-8, 8, 0, .1, .5), (0, 26), (8, -22), limb(122, 9, 0, 146, 10), limb(122, 9, 0, 146, 10), limb(40, 40, 0, 80), limb(40, 40, 0, 80)),
        "hit": P((0, -80, 0, .85, -1.05), (0, -4), (0, 50), kick(.42, 1.35, -3.05, 88, 5, 0, 3, 15, 0), kick(-.42, 1.35, -3.05, 88, 5, 0, 3, 15, 0), limb(60, 92, 0, 14), limb(60, 92, 0, 14)),
        "thru": P((0, -90, 0, .9, -1.24), (0, -8), (0, 54), kick(.42, 1.4, -3.22, 88, 5, 0, 0, 15, 0), kick(-.42, 1.4, -3.22, 88, 5, 0, 0, 15, 0), limb(90, 104, 0, 8), limb(90, 104, 0, 8)),
        "stay": P((0, -60, 0, .6, -.7), (0, 4), (0, 36), limb(70, 10, 0, 60, 0), limb(76, 10, 0, 68, 0), limb(80, 84, 0, 20), limb(80, 84, 0, 20))},
    "AirSpike": {    # he jumps on him, both feet, as one jumps in a puddle
        "wind": P((-10, 6, 0, 1.0, .0), (0, 20), (10, -28), limb(116, 12, 0, 142, 10), limb(116, 12, 0, 142, 10), limb(120, 60, 0, 40), limb(120, 60, 0, 40)),
        "hit": P((-6, -12, 0, 2.35, -1.95), (0, 12), (6, -20), kick(.42, 2.85, -2.95, 60, 8, 0, 60, 5, 0), kick(-.42, 2.85, -2.95, 60, 8, 0, 60, 5, 0), limb(150, 70, 0, 20), limb(150, 70, 0, 20)),
        "thru": P((-4, -10, 0, 1.9, -1.9), (0, 8), (4, -26), kick(.42, 1.2, -2.85, 50, 8, 0, 6, 5, 0), kick(-.42, 1.2, -2.85, 50, 8, 0, 6, 5, 0), limb(165, 60, 0, 10), limb(165, 60, 0, 10)),
        "stay": P((-4, 0, 0, 1.2, -1.2), (0, 10), (4, -30), limb(28, 10, 0, 20, -10), limb(34, 10, 0, 26, -10), limb(150, 74, 0, 20), limb(150, 74, 0, 20))},
    "AirSwitch": {   # he swings himself round him like a flag round its pole
        "wind": P((-30, 10, 0, .2, .0), (-10, 14), (34, -24), limb(76, 20, 0, 124, -15), limb(70, 20, 0, 118, -15), limb(80, 30, 0, 50), limb(60, 60, 0, 40)),
        "hold": P((70, 0, 20, .5, -.2), (14, 4, 6), (-30, 0, -12), limb(60, 44, -10, 112, -10), limb(50, 26, 0, 104, -15), limb(90, 40, 0, 40), limb(70, 70, 0, 30)),
        "hit": P((26, -10, 62, 1.0, -1.0), (8, 0, 14), (-20, 0, -40), kick(-.05, 1.55, -2.95, 40, 106, -30, 6, -10, 0), limb(30, 14, 0, 92, -20), limb(120, 56, 0, 24), limb(40, 92, 0, 16)),
        "thru": P((56, -10, 68, 1.0, -1.05), (14, 0, 16), (-46, 0, -42), kick(-1.0, 1.4, -2.7, 36, 108, -40, 6, -10, 0), limb(34, 14, 0, 96, -20), limb(128, 66, 0, 16), limb(30, 104, 0, 10)),
        "stay": P((66, -4, 38, .6, -.6), (12, 2, 8), (-56, 0, -22), limb(52, 50, -20, 80, -10), limb(30, 14, 0, 88, -22), limb(100, 60, 0, 30), limb(36, 84, 0, 22))},
    "Slam": {        # bent like a bow, both fists behind his head; then the bow is let go, and he is not sure what he is standing on
        "wind": P((-6, -20, 0, .9, .1), (0, -24), (6, 10), limb(-30, 14, 0, 80, -34), limb(-24, 14, 0, 74, -34), limb(158, -4, 0, 60), limb(158, -4, 0, 60)),
        "hold": P((-6, -30, 0, 1.4, .25), (0, -34), (6, 4), limb(-46, 16, 0, 94, -34), limb(-40, 16, 0, 88, -34), limb(166, -6, 0, 84), limb(166, -6, 0, 84)),
        "hit": P((0, 16, 0, 1.75, -.95), (0, 22), (0, -24), limb(44, 22, 0, 112, -26), limb(52, 22, 0, 118, -26), hand(.16, 1.9, -3.05, 88, -8, 0, 6), hand(-.16, 1.9, -3.05, 88, -8, 0, 6)),
        "thru": P((0, 26, 0, 1.7, -1.05), (0, 34), (0, -40), limb(58, 24, 0, 124, -24), limb(66, 24, 0, 130, -24), hand(.16, .3, -2.85, 50, -8, 0, 4), hand(-.16, .3, -2.85, 50, -8, 0, 4)),
        "stay": P((0, 18, 0, 1.6, -.6), (0, 28), (0, -44), limb(40, 24, 0, 104, -28), limb(48, 24, 0, 110, -28), limb(28, -6, 0, 6), limb(28, -6, 0, 6)),
        "fall": P((12, -12, 0, 1.6, 0), (4, -8), (-14, -10), limb(56, 20, 0, 80, -20), limb(-16, 20, 0, 60, -32), limb(140, 66, 0, 26), limb(70, 84, 0, 26))},
    "AirFlip": {     # out of a jump: a ball, then a boy with two feet in front
        "wind": P((0, 96, 0, .5, .2), (0, 36), (0, 26), TUCK_R, TUCK_L, held(.5, -.8, -1.15, 38, 10, 0, 78), held(-.5, -.8, -1.15, 38, 10, 0, 78)),
        "hold": P((0, 214, 0, .8, .1), (0, 36), (0, 26), TUCK_R, TUCK_L, held(.5, -.8, -1.15, 38, 10, 0, 78), held(-.5, -.8, -1.15, 38, 10, 0, 78)),
        "hit": P((0, 304, 0, .75, -1.0), (0, 6), (0, 26), kick(.42, 1.2, -3.02, 92, 5, 0, 3, 10, 0), kick(-.42, 1.2, -3.02, 92, 5, 0, 3, 10, 0), limb(120, 66, 0, 16), limb(120, 66, 0, 16)),
        "thru": P((0, 300, 0, .75, -1.18), (0, 2), (0, 30), kick(.42, 1.2, -3.18, 92, 5, 0, 0, 10, 0), kick(-.42, 1.2, -3.18, 92, 5, 0, 0, 10, 0), limb(130, 78, 0, 10), limb(130, 78, 0, 10)),
        "stay": P((0, 326, 0, .5, -.7), (0, 6), (0, 10), limb(66, 10, 0, 50, 0), limb(74, 10, 0, 60, 0), limb(100, 72, 0, 24), limb(100, 72, 0, 24))},
}


# ================================================================== how it is taken
# The other one, in his own space (x his right, y up, -z towards the one who strikes; `turn` > 0 to his left, `lean` > 0 tipped to
# his left; what goes to the right of the one who strikes goes to HIS left). Nothing under him: what holds the blow is all of him.
#   hit    where it leaves him on the instant it lands; the screen stops on it
#   reel   where it throws him
#   still  where the next blow finds him (none: he is gone with it)
def B(root, waist, neck, RA, LA, RL, LL):
    return P(root, waist, neck, RL, LL, RA, LA)


L = limb
AHEAD, FAR = (L(84, 14, 0, 30), L(84, 14, 0, 30)), (L(108, 14, 0, 8), L(108, 14, 0, 8))         # arms left in front of a body that leaves
UP, HIGH = (L(140, 34, 0, 28), L(140, 34, 0, 28)), (L(166, 40, 0, 10), L(166, 40, 0, 10))       # thrown over his head
BACK, WING = (L(-52, 34, 0, 20), L(-52, 34, 0, 20)), (L(10, 84, 0, 18), L(10, 84, 0, 18))       # dragged behind; wide open
LIMP = (L(6, 8, 0, 10), L(6, 8, 0, 10))                                                         # they no longer answer
DROOP, KICKED = (L(24, 8, 0, 44, -25), L(-6, 8, 0, 34, -30)), (L(66, 9, 0, 22, 5), L(80, 9, 0, 14, 5))       # legs: hanging; left in front
TRAIL, STR = (L(-34, 10, 0, 40, -35), L(-22, 10, 0, 56, -35)), (L(-4, 4, 0, 6, -40), L(2, 4, 0, 12, -40))    # behind; straight
OPEN = (L(30, 26, 0, 34, -20), L(8, 30, 0, 48, -25))
SOFT = (L(38, 24, 0, 46), L(46, 24, 0, 40))


def C(z=.4, deep=1.0, turn=0):
    """Folded round a blow in the belly or the chest, then sent away: hands and feet are the last to leave."""
    return B((turn, 24 * deep, 0, .05, z), (0, 36 * deep), (0, 30), *AHEAD, *DROOP), B((turn * .6, 40 * deep, 0, .15, z + .35), (0, 44 * deep), (0, 26), *FAR, *KICKED)


def V(turn=0, deep=1.0):
    """Struck from above in the belly, on his back in the air: a V that goes down, hands and feet still up there."""
    return B((turn, -40, 0, -.1, .1), (0, 40 * deep), (0, 26), *AHEAD, L(74, 10, 0, 40, -10), L(84, 10, 0, 30, -10)), B((turn, -78, 0, -.3, .1), (0, 34 * deep), (0, 24), L(104, 26, 0, 8), L(112, 22, 0, 12), L(84, 14, 0, 10, 0), L(72, 14, 0, 20, -5))


def T(hit, reel, still=None):
    return dict({"hit": hit, "reel": reel}, **({"still": still} if still else {}))


TAKEN = {}
TAKEN["Lion"] = {
    "Air1": T(*C(.4), B((-6, 12, 0, .05, .2), (2, 20), (4, 10), *SOFT, *DROOP)),                                          # the sole in the chest
    "Air2": T(B((22, 14, 24, .05, .2), (16, 18, 22), (8, 14, 12), L(66, 18, 0, 50), L(20, 40, 0, 40), *DROOP),              # the shin in the ribs: he folds over it, sideways
              B((40, 16, 46, .1, .4), (20, 20, 26), (6, 14, 8), L(84, 24, 0, 20), L(30, 70, 0, 16), L(40, 20, 0, 24, -15), L(50, 24, 0, 16, -15)),
              B((22, 10, 16, .05, .2), (8, 14, 8), (6, 6), *SOFT, *DROOP)),
    "AirDrive": T(*C(.5, 1.15)),
    "AirSpike": T(B((-4, 36, 0, -.05, .15), (0, 30), (0, 44), *UP, *DROOP), B((0, 156, 0, -.4, .1), (0, 24), (0, 10), *HIGH, *TRAIL)),       # the heel on the crown: over he goes, the head first
    "AirSwitch": T(B((26, 12, 26, .05, .2), (14, 14, 20), (10, 10, 14), *WING, *DROOP), B((44, 14, 48, .1, .4), (18, 16, 24), (8, 8, 10), L(30, 100, 0, 10), L(60, 40, 0, 20), L(20, 30, 0, 20, -20), L(30, 34, 0, 14, -20)),
                   B((22, 6, 20, .05, .2), (8, 10, 8), (4, 4), *SOFT, *OPEN)),
    "Slam": T(*V(-12)),
}
TAKEN["Leaf"] = {
    "Air1": T(B((-6, 40, 0, .15, .25), (0, 40), (0, 34), L(60, 12, 0, 20), L(60, 12, 0, 20), *TRAIL),                       # the knee lifts him by the middle
              B((-4, 34, 0, .55, .35), (0, 36), (0, 4), L(76, 18, 0, 10), L(76, 18, 0, 10), L(-20, 10, 0, 20, -35), L(-10, 10, 0, 30, -35)), B((-10, 8, 0, .2, .15), (2, 12), (6, 0), *SOFT, *DROOP)),
    "Air2": T(B((-50, 2, -26, .05, .1), (-26, 4, -18), (-56, 4, -20), L(120, 40, 0, 20), L(-46, 40, 0, 20), *DROOP),        # the foot across the face: he turns right round it
              B((-194, 4, -46, .15, .3), (-28, 10, -18), (-40, 8, -14), *WING, L(-10, 26, 0, 30, -20), L(24, 38, 0, 16, -20)), B((-220, 6, -20, .1, .2), (-10, 10, -6), (-10, 4), *SOFT, *OPEN)),
    "AirDrive": T(*C(.55, 1.25)),
    "AirSpike": T(B((-8, 28, 0, -.1, .1), (0, 34), (0, 50), L(30, 30, 0, 30), L(30, 30, 0, 30), *DROOP), B((-6, 158, 0, -.45, .1), (0, 30), (0, 24), *HIGH, L(-46, 8, 0, 60, -35), L(-36, 8, 0, 74, -35))),        # chopped down: over he goes, the head first
    "AirSwitch": T(B((44, 4, 22, .05, .1), (24, 6, 16), (50, 4, 18), L(-46, 40, 0, 20), L(110, 44, 0, 22), *DROOP), B((130, 6, 44, .12, .3), (26, 10, 16), (36, 6, 12), *WING, L(20, 36, 0, 18, -20), L(-12, 26, 0, 32, -20)),
                   B((150, 4, 16, .08, .2), (10, 8), (10, 4), *SOFT, *OPEN)),
    # held round the waist and taken down: he tips over backwards in the other one's arms, everything he has left up in the wind; then the floor, in the back
    "Slam": {"hit": B((0, 16, 0, -.05, -.4), (0, 14), (0, -34), L(70, 34, 0, 40), L(70, 34, 0, 40), *DROOP),
             "tip": B((0, -48, 0, -.9, -.2), (0, 18), (0, 20), L(104, 26, 0, 22), L(104, 26, 0, 22), L(66, 38, 0, 46, -10), L(76, 38, 0, 40, -10)),
             "ride": B((0, -90, 0, -2.25, .0), (0, 14), (0, 30), L(96, 30, 0, 16), L(96, 30, 0, 16), L(64, 44, 0, 34, -5), L(74, 44, 0, 28, -5)),
             "floor": B((0, -92, 0, -2.4, .0), (0, -4), (0, -14), L(30, 96, 0, 20), L(30, 96, 0, 20), L(20, 34, 0, 20, -20), L(26, 34, 0, 26, -20)),
             "bounce": B((0, -78, 0, -1.75, .1), (0, 16), (0, 24), L(60, 80, 0, 30), L(60, 80, 0, 30), L(56, 30, 0, 50, -15), L(64, 30, 0, 44, -15)),
             "flat": B((0, -90, 0, -2.45, .1), (0, 0), (0, 4), L(4, 62, 0, 14), L(4, 58, 0, 18), L(4, 16, 0, 6, -30), L(16, 18, 0, 30, -25))},
    # under him: his arms are free and find nothing, his legs come up behind the other one's back; the floor, and no way to bounce
    "SlamOver": {"hit": B((0, -6, 0, -.05, -.1), (0, 10), (0, 4), L(30, 40, 0, 50), L(30, 40, 0, 50), *DROOP),
                 "tip": B((0, -52, 0, -.9, -.1), (0, 14), (0, 16), L(40, 84, 0, 26), L(50, 78, 0, 30), L(64, 34, 0, 50, -10), L(74, 34, 0, 44, -10)),
                 "ride": B((0, -88, 0, -2.25, .0), (0, 10), (0, 26), L(56, 100, 0, 16), L(70, 92, 0, 22), L(78, 40, 0, 46, -5), L(88, 40, 0, 40, -5)),
                 "floor": B((0, -92, 0, -2.42, .0), (0, -4), (0, -18), L(16, 108, 0, 10), L(22, 104, 0, 12), L(46, 40, 0, 28, -10), L(54, 40, 0, 22, -10)),
                 "bounce": B((0, -90, 0, -2.4, .0), (0, 4), (0, 14), L(34, 100, 0, 22), L(40, 96, 0, 24), L(66, 34, 0, 60, -15), L(74, 34, 0, 54, -15)),
                 "flat": B((0, -90, 0, -2.45, .1), (0, 0), (0, 4), L(4, 72, 0, 14), L(4, 68, 0, 18), L(8, 22, 0, 12, -30), L(20, 22, 0, 34, -25))},
    "LeafHeel": T(*V(4)),                                                                                                   # no strength left for it: a heel, and he goes down alone
}
TAKEN["Flashstep"] = {
    "Air1": T(B((-4, -18, 4, .1, .1), (10, -22, 4), (18, -42, 4), L(56, 30, 0, 50), L(120, 36, 0, 30), *DROOP),             # the edge goes up: he opens with it
              B((14, -40, 8, .35, .3), (20, -30, 6), (20, -40, 4), *HIGH, *TRAIL), B((4, -16, 4, .15, .15), (8, -12), (8, -16), *UP, *DROOP)),
    "Air2": T(B((-24, 16, 12, -.02, .1), (-16, 18, 10), (-26, 14, 10), L(60, 20, 0, 40), L(-20, 30, 0, 30), *DROOP),        # from the shoulder to the hip: that shoulder goes down, he turns after it
              B((-60, 22, 20, -.05, .3), (-20, 24, 12), (-20, 16, 8), L(90, 30, 0, 14), L(-40, 44, 0, 16), *OPEN), B((-30, 10, 6, .02, .15), (-6, 14), (-6, 8), *SOFT, *DROOP)),
    "AirDrive": T(*C(.5, .95)),
    "AirSpike": T(B((-6, 10, 0, -.15, .1), (0, 28), (0, 40), L(60, 40, 0, 40), L(60, 40, 0, 40), L(50, 10, 0, 90, -20), L(36, 10, 0, 80, -25)),       # nailed: straight down, all of him above it
                  B((0, -40, 0, -.55, .1), (0, 24), (0, 36), *HIGH, L(44, 9, 0, 14, -15), L(56, 9, 0, 24, -15))),
    "AirSwitch": T(B((30, 26, 12, .0, .25), (24, 36, 10), (14, 16), L(60, 16, 0, 60), L(60, 16, 0, 60), *DROOP), B((64, 30, 24, .05, .4), (32, 40, 14), (18, 20), L(30, 10, 0, 90), L(76, 12, 0, 40), *KICKED),
                   B((34, 14, 8, .05, .2), (12, 22), (8, 4), L(36, 10, 0, 84), L(40, 14, 0, 70), *DROOP)),
    "Slam": T(*V(8)),
}
TAKEN["Mirage"] = {
    "Air1": T(B((-4, -22, 0, .1, .05), (0, -8), (0, -54), *LIMP, *STR), B((0, -58, 0, .2, .2), (0, -10), (0, -40), L(-20, 14, 0, 10), L(-20, 14, 0, 10), *STR),       # the palm under the chin: he goes over backwards, in one piece
              B((-6, -26, 0, .1, .1), (0, -4), (4, -20), L(10, 20, 0, 20), L(10, 20, 0, 20), *DROOP)),
    "Air2": T(B((14, 0, 8, .05, .05), (10, 0, 6), (64, -4, 14), *LIMP, *DROOP), B((50, 2, 18, .08, .15), (20, 6, 8), (56, 6, 10), L(20, 40, 0, 26), L(-10, 24, 0, 20), *DROOP),
              B((26, 4, 6, .05, .05), (6, 8), (24, 8), *LIMP, *DROOP)),
    "AirDrive": T(*C(.5, .85)),
    "AirSpike": T(B((-4, 8, 26, -.1, .05), (8, 14, 22), (18, 12, 26), L(40, 40, 0, 40), *LIMP[:1], *DROOP), B((10, -50, 40, -.45, .05), (8, 22, 12), (8, 16, 10), L(84, 60, 0, 14), L(60, 20, 0, 24), L(60, 20, 0, 24, -10), L(36, 14, 0, 40, -20))),       # the edge of the hand where the neck starts: that side goes down, then his back
    "AirSwitch": T(B((0, 0, -6, .0, .05), (0, 4, -6), (-14, 4, -34), *LIMP, *STR), B((-4, 6, -12, -.02, .1), (-4, 14, -8), (-14, 30, -26), *LIMP, *DROOP), B((-6, 8, -8, -.05, .1), (-2, 18, -4), (-6, 40, -14), *LIMP, *DROOP)),
    "Slam": T(B((0, -6, 0, -.12, .05), (0, 12), (0, 42), *LIMP, L(26, 5, 0, 26, -25), L(36, 5, 0, 36, -25)), B((0, -70, 0, -.5, .05), (0, 24), (0, 30), L(128, 20, 0, 12), L(140, 20, 0, 10), L(58, 8, 0, 12, -10), L(70, 8, 0, 22, -10))),        # put down like a nail, by the crown of his head: his legs go first
}
TAKEN["GentleFist"] = {
    "Air1": T(B((-30, -4, -6, .1, .12), (-18, 2, -6), (6, 14, -4), *LIMP, *DROOP), B((-44, -10, -12, .3, .3), (-22, 2, -8), (4, 20), L(-20, 20, 0, 14), L(20, 26, 0, 20), *STR), B((-30, 2, -4, .1, .15), (-8, 10), (8, 14), *LIMP, *DROOP)),
    "Air2": T(B((14, 12, 4, .05, .25), (14, 24, 4), (-8, 26), L(40, 10, 0, 40), *LIMP[:1], *DROOP), B((22, 14, 6, .08, .5), (18, 30, 6), (-10, 34), L(64, 12, 0, 14), L(50, 12, 0, 14), L(40, 8, 0, 26, -20), L(50, 8, 0, 20, -20)),
              B((10, 12, 2, .03, .25), (8, 22), (-2, 26), *LIMP, *DROOP)),
    "AirDrive": T(*C(.6, 1.1)),
    "AirSpike": T(B((0, 4, 0, -.15, .05), (0, 12), (0, 46), *LIMP, L(16, 5, 0, 30, -30), L(24, 5, 0, 40, -30)), B((0, -44, 0, -.6, .05), (0, 14), (0, 40), L(160, 12, 0, 6), L(160, 12, 0, 6), L(44, 6, 0, 10, -15), L(52, 6, 0, 18, -15))),        # a nail, that tips over
    "AirSwitch": T(B((-24, 12, 22, .05, .25), (-14, 14, 24), (-6, 12, 14), *LIMP, *DROOP), B((-34, 14, 40, .08, .5), (-18, 18, 28), (-6, 14, 10), L(60, 60, 0, 10), *LIMP[:1], L(20, 28, 0, 20, -20), L(30, 30, 0, 14, -20)),
                   B((-20, 8, 14, .03, .25), (-6, 14, 8), (0, 14), *LIMP, *OPEN)),
    "Slam": T(*V(0, .9)),
}
TAKEN["Sand"] = {
    "Air1": T(B((-6, -10, 0, .1, .05), (2, -8), (4, -20), L(70, 60, 0, 40), L(60, 66, 0, 40), *OPEN),                       # lifted from under: he looks for something to stand on
              B((4, -26, 6, .3, .1), (4, -6), (6, 10), L(100, 70, 0, 30), L(40, 84, 0, 30), L(70, 24, 0, 70, -10), L(-10, 24, 0, 60, -25)), B((-8, -8, -4, .15, .05), (2, 2), (4, 0), L(60, 60, 0, 40), L(50, 60, 0, 44), *OPEN)),
    "Air2": T(B((-24, 2, -34, .05, .05), (-14, 4, -22), (-20, 2, -18), L(20, 60, 0, 30), L(90, 70, 0, 20), *DROOP), B((-40, 4, -78, .1, .2), (-18, 6, -22), (-14, 4, -10), L(10, 80, 0, 10), L(120, 90, 0, 8), L(-6, 20, 0, 20, -25), L(30, 40, 0, 10, -20)),
              B((-24, 2, -34, .08, .1), (-8, 6, -8), (-6, 2), *WING, *OPEN)),
    "Slam": T(B((0, -14, 0, -.1, .1), (0, 16), (0, 34), *WING, L(40, 22, 0, 40, -15), L(28, 26, 0, 50, -20)), B((6, -74, 6, -.4, .1), (0, 26), (0, 26), L(96, 66, 0, 12), L(84, 74, 0, 16), L(66, 34, 0, 20, -10), L(50, 38, 0, 26, -15))),       # on his back, spread out under the weight of it
}
TAKEN["Copycat"] = {
    "Air1": T(B((-24, 6, -12, .05, .15), (-18, 8, -10), (-22, 6, -8), L(40, 20, 0, 40), L(80, 30, 0, 30), *DROOP),          # one flat stroke across the chest: that shoulder goes back
              B((-54, 4, -24, .08, .35), (-22, 12, -12), (-14, 8, -6), L(-10, 50, 0, 30), L(96, 40, 0, 14), *OPEN), B((-28, 4, -8, .05, .15), (-6, 12), (-4, 6), *SOFT, *DROOP)),
    "Air2": T(B((14, -14, 6, .08, .08), (8, -8, 6), (26, -40, 10), L(20, 26, 0, 30), L(40, 20, 0, 40), *DROOP),             # the heel of the hand, under the jaw
              B((38, -36, 12, .16, .28), (14, -12, 6), (22, -30, 6), *WING, *TRAIL), B((18, -10, 4, .08, .15), (4, 0), (8, -6), *SOFT, *DROOP)),
    "AirDrive": T(B((0, -12, 0, .05, .3), (0, 8), (0, 20), *AHEAD, L(50, 9, 0, 50, -10), L(60, 9, 0, 44, -10)), B((0, -44, 0, .1, .6), (0, 0), (0, 24), *UP, L(88, 12, 0, 30, 5), L(74, 12, 0, 44, 5))),       # pushed: he goes over backwards, his feet where he was
    "AirSpike": T(B((16, 44, 12, -.05, -.1), (8, 30, 10), (4, 20, 8), L(70, 30, 0, 50), L(40, 40, 0, 40), *DROOP), B((20, 164, 8, -.4, .0), (4, 24, 4), (0, 6), L(150, 50, 0, 20), L(130, 40, 0, 30), *TRAIL)),        # the elbow on the nape: over he goes, the head first
    "AirSwitch": T(B((34, -4, 10, .05, .1), (24, -6, 8), (44, -10, 8), L(-30, 50, 0, 24), L(86, 26, 0, 30), *DROOP), B((92, -4, 24, .08, .3), (30, 0, 10), (30, 0, 6), L(-46, 66, 0, 12), L(96, 44, 0, 14), *OPEN),
                   B((60, 4, 8, .05, .15), (12, 8), (8, 4), *SOFT, *DROOP)),
    "Slam": T(B((0, -20, 0, -.15, -.2), (0, 18), (0, 30), L(64, 30, 0, 44), L(64, 30, 0, 44), L(46, 9, 0, 40, -15), L(34, 9, 0, 50, -20)), B((8, -104, 0, -.6, -.1), (0, 24), (0, 34), L(100, 40, 0, 20), L(118, 34, 0, 16), L(66, 16, 0, 16, -5), L(52, 16, 0, 30, -15))),       # by the collar: the shoulders first, and all the rest after them
}
TAKEN["Legion"] = {
    "Air1": T(B((-8, -20, 0, .25, .05), (0, -22), (4, -56), *UP, *STR), B((-20, -46, -6, .75, .25), (-6, -28), (0, -46), *HIGH, *TRAIL), B((-10, -18, 0, .3, .1), (0, -10), (4, -20), *UP, *DROOP)),        # by the chin, all of him after it
    "Air2": T(B((-12, 30, -6, -.05, .1), (-8, 28, -4), (-14, 44, -6), L(20, 34, 0, 30), L(40, 30, 0, 30), *DROOP), B((-20, 70, -10, -.1, .25), (-8, 30, -4), (-10, 30), L(110, 40, 0, 16), L(100, 40, 0, 16), *TRAIL),
              B((-14, 34, -4, .0, .15), (-4, 20), (-6, 6), *SOFT, *DROOP)),
    "AirDrive": T(*C(.6, 1.35)),
    "AirSpike": T(B((0, 6, 0, -.35, .05), (0, 24), (0, 50), *WING, L(84, 16, 0, 116, -5), L(84, 16, 0, 116, -5)), B((0, -44, 0, -.7, .05), (0, 30), (0, 40), *HIGH, L(96, 16, 0, 70, -10), L(88, 16, 0, 62, -10))),       # squashed, and over on his back
    "AirSwitch": T(B((-24, 8, -28, .05, .2), (-14, 12, -22), (-20, 8, -14), L(30, 50, 0, 30), L(70, 40, 0, 30), *DROOP), B((-60, 8, -56, .1, .4), (-20, 14, -24), (-14, 8, -8), *WING, L(10, 30, 0, 20, -20), L(30, 40, 0, 14, -20)),
                   B((-34, 6, -20, .05, .2), (-8, 10, -8), (-6, 4), *SOFT, *OPEN)),
    "Slam": T(*V(0, 1.3)),
}

# ------------------------------------------------------------------ and what the air and the floor do with him, whoever sent him there
# A body thrown down goes down on its back, everything it has trailing up behind it, and the floor hits it: it used to stay as the
# blow had left it, stand up for one image on its way in, and lie down.
#   Back           (Fall.Back) once the blow is over: (seconds, pose), he does not keep still up there
#   Hard, Soft     (Taken.Floor.*) driven into the floor, or dropped on it: `floor` it takes him, `bounce`, `flat`
#   Bounce         driven in so hard that he comes back up: `floor`, `up` thrown by the middle, `hang`, `turn` he comes round to his feet
DROP = {
    "Back": [
        (.0, B((6, -56, 6, -.2, .2), (6, 20, 4), (4, 24), L(76, 40, 0, 36), L(98, 32, 0, 26), L(64, 20, 0, 50, -10), L(42, 18, 0, 34, -20))),
        (.18, B((10, -80, 8, -.45, .1), (4, 24), (0, 30), L(100, 36, 0, 16), L(116, 26, 0, 26), L(72, 22, 0, 40, -10), L(50, 20, 0, 24, -20))),
        (.4, B((4, -86, 3, -.45, .1), (-3, 18), (6, 24), L(122, 28, 0, 30), L(92, 46, 0, 12), L(48, 20, 0, 20, -20), L(76, 24, 0, 46, -10))),
        (.64, B((12, -82, 10, -.45, .1), (6, 24), (-2, 30), L(94, 42, 0, 12), L(120, 24, 0, 34), L(76, 22, 0, 46, -10), L(46, 20, 0, 18, -20))),
        (.9, B((5, -87, 4, -.45, .1), (-2, 19), (5, 25), L(120, 30, 0, 28), L(96, 44, 0, 14), L(50, 20, 0, 22, -20), L(74, 24, 0, 42, -10))),
    ],
    "Hard": {"floor": B((8, -93, 8, -2.42, .0), (0, -10), (0, -20), L(22, 100, 0, 16), L(36, 94, 0, 20), L(12, 30, 0, 14, -20), L(28, 26, 0, 28, -20)),
             "bounce": B((2, -72, 3, -1.45, .15), (2, 26), (0, 32), L(74, 70, 0, 34), L(60, 84, 0, 24), L(70, 28, 0, 58, -15), L(48, 24, 0, 38, -20)),
             "flat": B((10, -90, 6, -2.45, .15), (0, 0), (12, 4), L(6, 64, 0, 14), L(-4, 52, 0, 20), L(4, 16, 0, 8, -30), L(22, 20, 0, 42, -20))},
    "Soft": {"floor": B((4, -66, 4, -2.15, .1), (0, 20), (0, 22), L(62, 58, 0, 30), L(74, 50, 0, 28), L(72, 20, 0, 62, -10), L(58, 18, 0, 50, -15)),
             "bounce": B((6, -86, 6, -2.3, .1), (0, 6), (0, 12), L(22, 88, 0, 14), L(16, 82, 0, 20), L(54, 24, 0, 52, -15), L(36, 20, 0, 36, -20)),
             "flat": B((10, -90, 6, -2.45, .15), (0, 0), (12, 4), L(6, 64, 0, 14), L(-4, 52, 0, 20), L(4, 16, 0, 8, -30), L(22, 20, 0, 42, -20))},
    "Bounce": {"floor": B((6, -95, 6, -2.4, .0), (0, -10), (0, -20), L(16, 100, 0, 14), L(30, 96, 0, 18), L(8, 28, 0, 14, -25), L(20, 24, 0, 24, -25)),
               "up": B((8, -72, 14, -.7, .1), (4, -16), (4, -26), L(-34, 46, 0, 18), L(-18, 62, 0, 14), L(-18, 14, 0, 34, -30), L(4, 18, 0, 50, -30)),
               "hang": B((16, -58, 20, .0, .1), (6, -8), (8, -14), L(2, 52, 0, 26), L(22, 58, 0, 20), L(4, 14, 0, 44, -25), L(20, 16, 0, 58, -25)),
               "turn": B((10, -26, 8, .0, .1), (4, 8), (6, 6), *SOFT, L(30, 10, 0, 54, -25), L(6, 10, 0, 44, -30))},
}
