"""The poses of the eight strings (tools/blender/p9_strings.py), written over each kit's guard (tools/blender/e2_strikes.GUARD).

The same blows as before, each kit's own way of hitting pushed as far as the body goes now that there is time, and drawn for
the lens of a duel: it stands behind the player's right shoulder (31 degrees off the line), where a straight punch is hidden
by his own back. What reads from there: the shoulders turning right round, the other arm, a leg, a drop, a leap.
Space: the root's, x right, y up, -z forward, the floor at -3.01; the other one stands 4.1 studs ahead (chest 1.15, head 2.6,
belt 0): a fist touches him at z -3.2, a sole at -3.0. `turn` < 0: the left shoulder goes forward. Generic gestures of our own.
"""
import e2_strikes as E
import e4_strikes as E4  # noqa: F401  (the five other guards)
from e2_strikes import pivot

G = E.GUARD
PHRASE = {}


def on(x, z, yaw=0, toe=0, **k):
    """A foot on the ground."""
    return dict({"foot": [x, z], "yaw": yaw, "toe": toe}, **k)


def kick(x, y, z, *hint, **k):
    return dict({"foot": [x, y, z], "hint": list(hint) or [90, 5, 0, 5, -20, 0], "orient": False}, **k)


def hand(x, y, z, *hint, **wrist):
    h = {"hand": [x, y, z], "hint": list(hint) or [92, 6, 0, 4]}
    return dict(h, wrist=wrist) if wrist else h


def held(x, y, z, *hint, **wrist):
    """A hand held against the chest: it goes with it."""
    h = {"chest": [x, y, z], "hint": list(hint) or [60, 20, 0, 110]}
    return dict(h, wrist=wrist) if wrist else h


def limb(swing, spread, twist, bend, ankle=0, /, **wrist):
    h = {"swing": swing, "spread": spread, "twist": twist, "bend": bend, "ankle": ankle}
    return dict(h, wrist=wrist) if wrist else h


# ------------------------------------------------------------------ LION, the avenger
# Side-on, upright. He coils, then one clean line, and stays in it: a spear, a cross, a leg straight up, a T.
CHIN_R = held(-.45, .55, -1.05, 70, 25, -20, 125)       # his right fist, by the chin
CHIN_L = held(.35, .5, -1.05, 70, 25, 20, 125)
PHRASE["Lion"] = {
    "Light1": {      # the lead fist, a spear; the right elbow goes back as far
        "wind": {"root": {"turn": -34, "z": .12, "sink": .35}, "Waist": {"turn": 8}, "Neck": {"turn": 24}, "LL": on(-.3, -.65, 25, -16), "RL": on(.5, .6, -60),
                 "LA": held(-.35, .2, -1.15, 60, 10, 30, 110), "RA": held(.5, .35, -1.1, 70, 25, -10, 115)},
        "hit": {"root": {"turn": -84, "z": -.2, "sink": .3, "lean": -5}, "Waist": {"turn": -12}, "Neck": {"turn": 78, "lean": 4},
                "LL": on(-.2, -1.25, 40), "RL": on(.4, .85, -80, -12), "LA": hand(.0, 1.6, -3.25, 60, 85, 0, 3), "RA": limb(-55, 25, 0, 95)},
        "thru": {"root": {"turn": -92, "z": -.3, "sink": .34, "lean": -6}, "Waist": {"turn": -14}, "Neck": {"turn": 80, "lean": 5},
                 "LL": on(-.2, -1.25, 40), "RL": on(.4, .85, -85, -18), "LA": hand(.05, 1.6, -3.4, 60, 88, 0, 1), "RA": limb(-65, 28, 0, 100)},
    },
    "Light2": {      # the cross: the back shoulder goes right through, the other fist tears back to the ribs
        "wind": {"root": {"turn": -90, "z": .1, "sink": .45}, "Waist": {"turn": -16, "pitch": -4}, "Neck": {"turn": 80}, "LL": on(-.25, -.95, 25), "RL": on(.5, .75, -85),
                 "LA": hand(-.2, 1.5, -2.5, 60, 72, 0, 10), "RA": held(1.15, .65, -.5, -30, 75, 0, 135)},
        "hit": {"root": {"turn": 42, "z": -.5, "pitch": 9, "sink": .35}, "Waist": {"turn": 20, "pitch": 5}, "Neck": {"turn": -52, "pitch": -4},
                "LL": on(-.4, -1.3, 10, step=.3), "RL": on(.45, .42, -8, -36), "RA": hand(-.05, 1.95, -3.25, 95, 6, 30, 3), "LA": held(-1.15, -.3, .25, -45, 20, 0, 110)},
        "thru": {"root": {"turn": 52, "z": -.62, "pitch": 11, "sink": .4}, "Waist": {"turn": 24, "pitch": 6}, "Neck": {"turn": -62, "pitch": -5},
                 "LL": on(-.4, -1.3, 10), "RL": on(.45, .42, 0, -40), "RA": hand(-.15, 1.92, -3.42, 95, 6, 40, 1), "LA": held(-1.15, -.35, .4, -55, 20, 0, 110)},
    },
    "Light4": {      # the back leg, straight up under the chin; the arms thrown down behind
        "wind": {"root": {"turn": 30, "z": -.45, "pitch": 8, "sink": .5}, "Waist": {"turn": 8, "pitch": 6}, "Neck": {"turn": -34, "pitch": -4}, "LL": on(-.4, -1.0, 10), "RL": limb(18, 6, 0, 82, -20),
                 "RA": held(.75, .25, -1.45, 72, 15, 0, 62), "LA": held(-1.05, -.2, -.15, -20, 25, 0, 105)},
        "hit": {"root": {"turn": -6, "z": -.85, "pitch": -20, "y": .12}, "Waist": {"pitch": -10}, "Neck": {"pitch": 18, "turn": 6}, "LL": on(-.35, -1.05, 12, -10),
                "RL": kick(.25, 1.35, -2.75, 130, 5, 0, 2, -10, 0), "LA": limb(-45, 45, 0, 20), "RA": limb(-50, 40, 0, 20)},
        "thru": {"root": {"turn": -10, "z": -.75, "pitch": -33, "y": .16}, "Waist": {"pitch": -15}, "Neck": {"pitch": 26, "turn": 8}, "LL": on(-.35, -1.05, 12, -12),
                 "RL": kick(.3, 2.0, -2.15, 160, 5, 0, 0, -25, 0), "LA": limb(-60, 60, 0, 15), "RA": limb(-65, 55, 0, 15)},
    },
    "Light3": {      # the knee to the chest, side-on, a beat; then the T: the heel goes through him, the body tipped right away
        "wind": {"root": {"turn": -55, "z": -.2, "sink": .25, "pitch": 6}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 56, "pitch": -4}, "RL": on(.3, .25, -70), "LL": limb(95, 20, 20, 125, -10),
                 "LA": CHIN_L, "RA": CHIN_R},
        "hold": {"root": {"turn": -78, "z": -.05, "sink": .32, "pitch": 8, "lean": -8}, "Waist": {"turn": -8, "pitch": 10}, "Neck": {"turn": 76, "pitch": -8}, "RL": on(.3, .25, -95), "LL": limb(112, 30, 40, 138, -10),
                 "LA": CHIN_L, "RA": CHIN_R},
        "hit": {"root": {"turn": -92, "z": -.4, "lean": -46}, "Waist": {"lean": -10}, "Neck": {"turn": 66, "lean": 34}, "RL": on(.2, .1, -115), "LL": kick(.0, 1.25, -2.95, 10, 118, 0, 2, 0, 0),
                "LA": held(-1.25, -.75, -.35, 15, 25, 0, 60), "RA": limb(-10, 60, 0, 70)},
        "thru": {"root": {"turn": -96, "z": -.52, "lean": -54}, "Waist": {"lean": -12}, "Neck": {"turn": 66, "lean": 38}, "RL": on(.2, .1, -118), "LL": kick(.0, 1.35, -3.1, 10, 120, 0, 0, 0, 0),
                 "LA": held(-1.3, -.85, -.3, 10, 25, 0, 50), "RA": limb(-15, 75, 0, 50)},
        "stay": {"root": {"turn": -92, "z": -.45, "lean": -44}, "Waist": {"lean": -10}, "Neck": {"turn": 68, "lean": 32}, "RL": on(.2, .1, -112), "LL": kick(.0, .9, -2.9, 10, 105, 0, 10, 0, 0),
                 "LA": held(-1.25, -.7, -.35, 15, 25, 0, 60), "RA": limb(-10, 55, 0, 70)},
        "back": {"root": {"turn": -66, "z": -.1, "sink": .2, "lean": -6}, "Neck": {"turn": 56}, "RL": on(.35, .35, -80), "LL": on(-.25, -.9, 35, 0, lift=.25), "LA": held(-1.2, -.2, -.8, 45, 15, 20, 60), "RA": CHIN_R},
    },
}

# ------------------------------------------------------------------ LEAF, the hard worker
# The long low lunge, the right hand folded in the small of the back for three blows; then it comes out, and he spins.
BACK_HAND = held(.25, -.75, .95, -45, 10, 0, 80)
PHRASE["Leaf"] = {
    "Light1": {      # the open hand sent out from a full lunge, long and low
        "wind": {"root": {"turn": -14, "z": .05, "sink": .45}, "Waist": {"turn": 6}, "Neck": {"turn": 8}, "LL": on(-.4, -.95, 8, -14), "RL": on(.6, .95, -35, -10), "LA": held(-.65, .2, -1.4, 65, 10, 20, 70, swing=-50), "RA": BACK_HAND},
        "hit": {"root": {"turn": -62, "z": -.35, "sink": .55, "pitch": 6}, "Waist": {"turn": -18, "pitch": 4}, "Neck": {"turn": 72, "pitch": -6}, "LL": on(-.35, -1.75, 5), "RL": on(.58, 1.1, -60, -26),
                "LA": hand(-.1, .85, -3.2, 85, 25, 10, 3, swing=-70), "RA": BACK_HAND},
        "thru": {"root": {"turn": -70, "z": -.48, "sink": .66, "pitch": 7}, "Waist": {"turn": -22, "pitch": 5}, "Neck": {"turn": 80, "pitch": -7}, "LL": on(-.35, -1.75, 5), "RL": on(.58, 1.1, -66, -32),
                 "LA": hand(-.05, .85, -3.4, 85, 28, 10, 1, swing=-75), "RA": BACK_HAND},
    },
    "Light2": {      # up out of it: the back leg, dead straight, into the chest; the back stays straight
        "wind": {"root": {"turn": -30, "z": -.5, "sink": .15}, "Neck": {"turn": 30}, "LL": on(-.3, -1.05, 10), "RL": limb(70, 6, 0, 110, -15), "LA": held(-.7, .5, -1.5, 80, 10, 20, 50, swing=-60), "RA": BACK_HAND},
        "hit": {"root": {"turn": 12, "z": -.8, "pitch": -16, "y": .06}, "Waist": {"turn": 4, "pitch": -4}, "Neck": {"turn": -14, "pitch": 12}, "LL": on(-.3, -.95, 14, -8),
                "RL": kick(.2, 1.05, -2.9, 105, 5, 0, 2, -15, 0), "LA": held(-1.2, .3, -.9, 50, 30, 10, 80, swing=-60), "RA": BACK_HAND},
        "thru": {"root": {"turn": 18, "z": -.92, "pitch": -21, "y": .08}, "Waist": {"turn": 6, "pitch": -5}, "Neck": {"turn": -22, "pitch": 16}, "LL": on(-.3, -.95, 16, -10),
                 "RL": kick(.2, 1.3, -2.95, 112, 5, 0, 0, -10, 0), "LA": held(-1.25, .25, -.8, 45, 32, 10, 80, swing=-60), "RA": BACK_HAND},
    },
    "Light4": {      # down on that leg, right under him: the left palm in the belly
        "wind": {"root": {"turn": 10, "z": -.75, "sink": .35, "pitch": 2}, "Waist": {"turn": 4, "pitch": 4}, "Neck": {"turn": -12, "pitch": -4}, "LL": on(-.32, -.7, 14, -14, step=.05), "RL": limb(62, 6, 0, 48, -10), "LA": held(-1.1, -.1, -.6, 20, 30, 0, 100, swing=-50), "RA": BACK_HAND},
        "hit": {"root": {"turn": -52, "z": -.45, "sink": .8, "pitch": 16}, "Waist": {"turn": -18, "pitch": 10}, "Neck": {"turn": 64, "pitch": -18}, "LL": on(-.36, .3, -20, -34), "RL": on(.5, -1.45, -30),
                "LA": hand(.0, .1, -2.95, 75, 15, 10, 3, swing=-75), "RA": BACK_HAND},
        "thru": {"root": {"turn": -62, "z": -.6, "sink": .86, "pitch": 17}, "Waist": {"turn": -22, "pitch": 11}, "Neck": {"turn": 76, "pitch": -20}, "LL": on(-.36, .3, -26, -38), "RL": on(.5, -1.45, -34),
                 "LA": hand(.05, .1, -3.15, 75, 18, 10, 1, swing=-80), "RA": BACK_HAND},
    },
    "Light5": {      # and the hidden hand comes out
        "wind": {"root": {"turn": -30, "z": -.5, "sink": .6, "pitch": 11}, "Waist": {"turn": -8, "pitch": 6}, "Neck": {"turn": 36, "pitch": -12}, "LL": on(-.36, .35, -4, -34), "RL": on(.5, -1.45, -24), "LA": limb(62, 22, 0, 42, swing=-60),
                 "RA": held(1.1, -.5, -.3, -22, 24, 0, 112)},
        "hit": {"root": {"turn": 36, "z": -.2, "sink": .3, "pitch": 8}, "Waist": {"turn": 20, "pitch": 4}, "Neck": {"turn": -52, "pitch": -4}, "LL": on(-.45, .4, 25, -34), "RL": on(.45, -1.5, -5),
                "RA": hand(-.05, 1.6, -3.25, 95, 6, 30, 3), "LA": held(-1.15, -.4, -.15, -40, 20, 0, 110)},
        "thru": {"root": {"turn": 44, "z": -.32, "sink": .36, "pitch": 9}, "Waist": {"turn": 24, "pitch": 5}, "Neck": {"turn": -64, "pitch": -5}, "LL": on(-.45, .4, 30, -38), "RL": on(.45, -1.5, 0),
                 "RA": hand(-.15, 1.62, -3.42, 95, 6, 40, 1), "LA": held(-1.15, -.45, .0, -50, 20, 0, 110)},
    },
    "Light3": {      # he goes on turning, his back to him, leaves the ground, and the right leg comes round at the height of the head
        "wind": {"root": {"turn": 130, "z": -.45, "sink": .6, "pitch": 6}, "Waist": {"turn": 16}, "Neck": {"turn": 20}, "LL": on(-.2, -.75, 120, -20), "RL": on(.35, -.55, 80, -14), "RA": held(.4, .2, -1.1, 60, 20, 0, 115), "LA": held(-.4, .1, -1.1, 60, 20, 0, 115)},
        "hold": {"root": {"turn": 240, "z": -.5, "y": .15, "lean": 4}, "Waist": {"turn": 22}, "Neck": {"turn": 60}, "LL": limb(20, 5, 0, 45, -25), "RL": limb(60, 40, -20, 115, -10), "RA": held(.7, .2, -1.0, 55, 25, 0, 110), "LA": held(-.7, .1, -1.0, 55, 25, 0, 110), "air": True},
        "hit": {"root": {"turn": 376, "z": -.95, "y": .8, "lean": 26}, "Waist": {"turn": 12, "lean": 10}, "Neck": {"turn": -24, "lean": -18}, "LL": limb(40, 4, 0, 95, -20),
                "RL": kick(-.05, 1.95, -2.85, 60, 100, -40, 2, -20, 0), "RA": held(.75, -.1, -.95, 40, 20, 0, 95), "LA": held(-1.1, .3, -.7, 40, 45, 0, 100), "air": True},
        "thru": {"root": {"turn": 404, "z": -1.0, "y": .78, "lean": 28}, "Waist": {"turn": 16, "lean": 12}, "Neck": {"turn": -46, "lean": -20}, "LL": limb(44, 4, 0, 100, -20),
                 "RL": kick(-.9, 1.9, -2.55, 55, 100, -50, 2, -20, 0), "RA": held(.85, -.2, -.85, 30, 22, 0, 90), "LA": held(-1.15, .25, -.5, 30, 50, 0, 95), "air": True},
        "stay": {"root": {"turn": 424, "z": -.8, "y": .3, "lean": 14}, "Waist": {"turn": 10, "lean": 6}, "Neck": {"turn": -58, "lean": -10}, "LL": limb(24, 5, 0, 50, -20), "RL": limb(55, 50, -30, 80, -10), "RA": held(.8, -.2, -.85, 30, 25, 0, 90), "LA": held(-1.1, .2, -.7, 45, 40, 0, 100), "air": True},
        "back": {"root": {"turn": 356, "z": -.35, "sink": .65, "pitch": 6}, "Neck": {"turn": 6}, "LL": on(-.35, -1.2, 40), "RL": on(.6, .55, -30, -14), "RA": held(.7, -.5, .5, -20, 25, 0, 90), "LA": held(-.8, .35, -1.6, 75, 12, 25, 45, swing=-50)},
    },
}

# ------------------------------------------------------------------ FLASHSTEP, the yellow flash
# Low, always forward; the blade draws one line without lifting: across, up, down; then he leaves the ground, the knee first.
PHRASE["Flashstep"] = {
    "Light1": {      # across, from the right
        "wind": {"root": {"turn": -42, "z": .05, "pitch": 12, "sink": .5}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 38, "pitch": -12}, "RA": hand(1.35, 1.35, -1.9, 80, 35, -40, 40, twist=90), "LA": held(-1.0, -.4, -.7, 30, 35, 0, 70)},
        "hit": {"root": {"turn": -4, "z": -.35, "pitch": 14, "sink": .5}, "Waist": {"turn": 8, "pitch": 8}, "Neck": {"turn": 0, "pitch": -14}, "LL": on(-.6, -1.4, 10), "RL": on(.75, .6, -30, -22), "RA": hand(.2, 1.6, -3.15, 92, 15, 10, 6, twist=90), "LA": limb(-45, 35, 0, 45)},
        "thru": {"root": {"turn": 22, "z": -.45, "pitch": 16, "sink": .55}, "Waist": {"turn": 18, "pitch": 9}, "Neck": {"turn": -34, "pitch": -16}, "LL": on(-.6, -1.4, 10), "RL": on(.75, .6, -22, -28), "RA": hand(-1.55, 1.35, -2.5, 80, -15, 55, 12, twist=90), "LA": limb(-62, 38, 0, 35)},
    },
    "Light2": {      # up, from the left hip to the sky: all of him opens
        "wind": {"root": {"turn": 36, "z": -.2, "pitch": 24, "sink": .8}, "Waist": {"turn": 18, "pitch": 12}, "Neck": {"turn": -46, "pitch": -24}, "LL": on(-.55, -1.2, 20), "RL": on(.7, .5, -10, -28), "RA": held(-.85, -.75, -.75, 35, -20, 60, 60, twist=90), "LA": limb(-60, 35, 0, 40)},
        "hit": {"root": {"turn": -12, "z": -.5, "pitch": 4, "sink": .3}, "Waist": {"turn": -4, "pitch": 0}, "Neck": {"turn": 14, "pitch": -6}, "LL": on(-.55, -1.3, 14), "RL": on(.65, .4, -40, -24), "RA": hand(.45, 1.6, -3.15, 95, 20, -10, 4, twist=90), "LA": limb(-20, 45, 0, 50)},
        "thru": {"root": {"turn": -46, "z": -.45, "pitch": -10, "y": .1}, "Waist": {"turn": -18, "pitch": -8}, "Neck": {"turn": 56, "pitch": 6}, "LL": on(-.5, -.7, 14, -24), "RL": on(.55, .25, -60, -28), "RA": hand(1.55, 3.55, -.9, 150, 35, -30, 4, twist=90), "LA": limb(10, 60, 0, 40)},
    },
    "Light4": {      # down, through him, to the floor
        "wind": {"root": {"turn": -52, "z": -.4, "pitch": -13, "y": .12}, "Waist": {"turn": -20, "pitch": -10}, "Neck": {"turn": 62, "pitch": 8}, "LL": on(-.5, -.7, 14, -26), "RL": on(.55, .25, -64, -30), "RA": hand(1.35, 3.6, -.3, 170, 30, -20, 8, twist=90), "LA": limb(25, 60, 0, 35)},
        "hit": {"root": {"turn": 2, "z": -.5, "pitch": 22, "sink": .5}, "Waist": {"turn": 10, "pitch": 12}, "Neck": {"turn": -8, "pitch": -22}, "LL": on(-.55, -1.4, 10), "RL": on(.7, .5, -30, -30), "RA": hand(.15, 1.1, -3.15, 88, 8, 0, 5, twist=90), "LA": limb(-50, 35, 0, 25)},
        "thru": {"root": {"turn": 26, "z": -.6, "pitch": 34, "sink": .85}, "Waist": {"turn": 20, "pitch": 18}, "Neck": {"turn": -36, "pitch": -34}, "LL": on(-.55, -1.4, 10), "RL": on(.7, .5, -20, -36), "RA": hand(-.95, -1.3, -2.4, 60, -10, 40, 6, twist=90), "LA": limb(-85, 32, 0, 10)},
    },
    "Light3": {      # from down there, up: the knee, all his weight behind it, the free hand at the neck
        "wind": {"root": {"turn": 10, "z": -.45, "pitch": 40, "sink": 1.05}, "Waist": {"turn": 6, "pitch": 16}, "Neck": {"turn": -14, "pitch": -44}, "LL": on(-.45, -1.15, 6, -6), "RL": on(.5, .45, -14, -38), "RA": limb(-75, 28, 0, 12, twist=90), "LA": limb(-80, 28, 0, 10)},
        "hit": {"root": {"turn": -14, "z": -1.55, "pitch": -6, "y": .7}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 18, "pitch": -4}, "RL": limb(112, 4, 0, 132, -35), "LL": limb(-22, 4, 0, 18, -40), "LA": hand(-.45, 2.6, -3.2, 105, 8, 0, 20), "RA": limb(-55, 45, 0, 40, twist=90), "air": True},
        "thru": {"root": {"turn": -16, "z": -1.7, "pitch": -12, "y": .85}, "Waist": {"turn": -8, "pitch": 4}, "Neck": {"turn": 22, "pitch": 0}, "RL": limb(120, 4, 0, 138, -35), "LL": limb(-28, 4, 0, 14, -40), "LA": hand(-.45, 2.6, -3.25, 105, 8, 0, 25), "RA": limb(-65, 55, 0, 30, twist=90), "air": True},
        "stay": {"root": {"turn": -18, "z": -1.45, "pitch": -4, "y": .35}, "Waist": {"turn": -4, "pitch": 6}, "Neck": {"turn": 20}, "RL": limb(75, 6, 0, 95, -25), "LL": limb(-8, 5, 0, 30, -30), "LA": limb(50, 30, 0, 50), "RA": limb(-30, 45, 0, 50, twist=90), "air": True},
        "back": {"root": {"turn": -20, "z": -.7, "pitch": 26, "sink": .95}, "Waist": {"pitch": 12}, "Neck": {"turn": 14, "pitch": -28}, "LL": on(-.65, -1.3, 14), "RL": on(.8, .2, -30, -24), "LA": hand(-.9, -2.2, -1.5, 40, 15, 0, 20), "RA": limb(-60, 35, 0, 30, twist=90)},
    },
}

# ------------------------------------------------------------------ MIRAGE, the prodigy
# Upright, his feet where they are, one hand in the robe. One arm moves, slowly, then it is done; he stays there.
ROBE = held(-.2, .0, -.9, 35, 15, 0, 120)
PHRASE["Mirage"] = {
    "Light1": {      # the back of the hand, across the face
        "wind": {"root": {"turn": -40, "sink": .08}, "Waist": {"turn": -4}, "Neck": {"turn": 40, "pitch": 4}, "RA": held(.1, .45, -1.3, 75, 10, 35, 95), "LA": ROBE},
        "hit": {"root": {"turn": -20, "z": -.18, "sink": .06}, "Waist": {"turn": 4}, "Neck": {"turn": 14, "pitch": 4}, "RL": on(.55, .35, -30, -8), "RA": hand(.25, 1.95, -3.05, 95, 18, -10, 5), "LA": ROBE},
        "thru": {"root": {"turn": -34, "z": -.2, "sink": .06}, "Waist": {"turn": -12}, "Neck": {"turn": 40, "pitch": 4}, "RL": on(.55, .35, -36, -8), "RA": hand(1.75, 1.95, -2.35, 90, 40, -40, 4), "LA": ROBE},
    },
    "Light2": {      # the hand comes back to his hip, he turns away on it; the palm, straight, in the chest
        "wind": {"root": {"turn": -66, "z": .08, "sink": .16}, "Waist": {"turn": -14}, "Neck": {"turn": 74, "pitch": 4}, "RA": held(1.2, -.35, .1, -45, 22, 0, 110, swing=-60), "LA": ROBE},
        "hit": {"root": {"turn": 22, "z": -.32, "sink": .12}, "Waist": {"turn": 14}, "Neck": {"turn": -34, "pitch": 2}, "LL": on(-.45, -.8, 14), "RL": on(.55, .3, -10, -16), "RA": hand(-.05, 1.4, -3.25, 95, 6, 25, 2, swing=-78), "LA": ROBE},
        "thru": {"root": {"turn": 28, "z": -.4, "sink": .14}, "Waist": {"turn": 18}, "Neck": {"turn": -44, "pitch": 2}, "LL": on(-.45, -.8, 14), "RL": on(.55, .3, -4, -20), "RA": hand(-.1, 1.4, -3.42, 95, 6, 30, 0, swing=-80), "LA": ROBE},
    },
    "Light4": {      # the arm goes up, all the way, without hurry; the edge of the hand comes down from the collarbone to the belt, and he with it, his back straight
        "wind": {"root": {"turn": -8, "z": -.15, "sink": .04}, "Waist": {"turn": -4, "pitch": -4}, "Neck": {"turn": 12, "pitch": 2}, "LL": on(-.45, -.7, 14), "RL": on(.55, .35, -24, -8), "RA": hand(1.0, 3.75, -.5, 165, 15, 0, 6, twist=80), "LA": ROBE},
        "hold": {"root": {"turn": -12, "z": -.1, "y": .06}, "Waist": {"turn": -6, "pitch": -6}, "Neck": {"turn": 18, "pitch": 2}, "LL": on(-.45, -.7, 14, -8), "RL": on(.55, .35, -26, -14), "RA": hand(1.05, 3.85, -.1, 170, 15, 0, 8, twist=80), "LA": ROBE},
        "hit": {"root": {"turn": 2, "z": -.55, "sink": .5, "pitch": 3}, "Waist": {"turn": 2, "pitch": 2}, "Neck": {"turn": -4, "pitch": 0}, "LL": on(-.5, -1.5, 12), "RL": on(.55, .35, -20, -26), "RA": hand(.2, 1.45, -3.15, 100, 8, 0, 4, twist=90), "LA": ROBE},
        "thru": {"root": {"turn": -2, "z": -.68, "sink": .95, "pitch": 5}, "Waist": {"turn": 0, "pitch": 3}, "Neck": {"turn": 2, "pitch": 2}, "LL": on(-.5, -1.5, 12), "RL": on(.55, .35, -20, -40), "RA": hand(.25, .1, -3.2, 80, 8, 0, 3, twist=90), "LA": ROBE},
    },
    "Light3": {      # he turns his back on him; the heel goes, without a look
        "wind": {"root": {"turn": -80, "z": -.15, "sink": .05}, "Waist": {"turn": -8}, "Neck": {"turn": 20, "pitch": 6}, "LL": on(-.2, -.35, -60, -8), "RL": on(.3, -.2, -70, -10), "RA": held(.45, -.1, -1.0, 45, 10, 10, 115), "LA": ROBE},
        "hold": {"root": {"turn": -160, "z": -.2, "sink": .1}, "Waist": {"turn": -8, "pitch": 4}, "Neck": {"turn": -8, "pitch": 4}, "LL": on(.3, -.1, -165, -4), "RL": limb(80, 4, 0, 125, -10), "RA": held(.45, -.1, -1.0, 45, 10, 10, 115), "LA": ROBE},
        "hit": {"root": {"turn": -180, "z": -.5, "pitch": 40}, "Waist": {"turn": -6, "pitch": -8}, "Neck": {"turn": -20, "pitch": -14}, "LL": on(.3, -.05, -178), "RL": kick(-.2, .65, -2.9, -120, 4, 0, 2, 20, 0), "RA": held(.45, -.1, -1.0, 45, 10, 10, 115), "LA": ROBE},
        "thru": {"root": {"turn": -183, "z": -.62, "pitch": 48}, "Waist": {"turn": -6, "pitch": -12}, "Neck": {"turn": -24, "pitch": -18}, "LL": on(.3, -.05, -180), "RL": kick(-.2, .8, -3.05, -125, 4, 0, 0, 20, 0), "RA": held(.45, -.1, -1.0, 45, 10, 10, 115), "LA": ROBE},
        "stay": {"root": {"turn": -178, "z": -.5, "pitch": 34}, "Waist": {"turn": -6, "pitch": -8}, "Neck": {"turn": -16, "pitch": -12}, "LL": on(.3, -.05, -176), "RL": kick(-.2, .1, -2.75, -95, 4, 0, 12, 20, 0), "RA": held(.45, -.1, -1.0, 45, 10, 10, 115), "LA": ROBE},
        "back": {"root": {"turn": -104, "z": -.15, "sink": .08}, "Waist": {"turn": 0}, "Neck": {"turn": 60, "pitch": 6}, "LL": on(-.2, -.4, -60), "RL": on(.45, .2, -90), "RA": held(.7, -.6, -.8, 30, 15, 0, 70), "LA": ROBE},
    },
}

# ------------------------------------------------------------------ GENTLEFIST, the genius of the palms
# One axis, two arms in one line through the shoulders: what one palm sends, the other pulls. High, high, low; then both.
PHRASE["GentleFist"] = {
    "Light1": {
        "wind": {"root": {"turn": -30, "z": .05, "sink": .5}, "Waist": {"turn": 4}, "Neck": {"turn": 24}, "LL": on(-.5, -1.0, 25, -10), "LA": held(-.6, .15, -1.15, 60, 15, 20, 100, swing=-70), "RA": held(.9, -.4, -.8, 25, 25, 0, 85, swing=-55)},
        "hit": {"root": {"turn": -80, "z": -.25, "sink": .5}, "Waist": {"turn": -12}, "Neck": {"turn": 80}, "LL": on(-.35, -1.5, 25), "RL": on(.75, .8, -90), "LA": hand(.0, 1.25, -3.25, 60, 85, 0, 3, swing=-75), "RA": hand(.05, 1.3, 1.75, -60, 85, 0, 6, swing=-60)},
        "thru": {"root": {"turn": -88, "z": -.35, "sink": .55}, "Waist": {"turn": -14}, "Neck": {"turn": 80}, "LL": on(-.35, -1.5, 25), "RL": on(.75, .8, -94), "LA": hand(.05, 1.25, -3.42, 60, 88, 0, 1, swing=-80), "RA": hand(-.05, 1.3, 1.85, -65, 88, 0, 2, swing=-70)},
    },
    "Light2": {      # right round: the other palm, the foot with it
        "wind": {"root": {"turn": -84, "z": -.05, "sink": .75}, "Waist": {"turn": -10}, "Neck": {"turn": 80}, "LL": on(-.35, -1.1, 30), "RL": on(.65, .55, -80, -16), "LA": limb(30, 72, 0, 22, swing=-60), "RA": limb(-22, 48, 0, 62, swing=-60)},
        "hit": {"root": {"turn": 74, "z": -.3, "sink": .5}, "Waist": {"turn": 12}, "Neck": {"turn": -78}, "LL": on(-.55, .75, 78, -10), "RL": on(.4, -1.45, -18, 0, step=.35), "RA": hand(.0, 1.35, -3.25, 60, 85, 0, 3, swing=-75), "LA": hand(-.05, 1.3, 1.75, -60, 85, 0, 6, swing=-60)},
        "thru": {"root": {"turn": 82, "z": -.4, "sink": .55}, "Waist": {"turn": 14}, "Neck": {"turn": -80}, "LL": on(-.55, .75, 84, -14), "RL": on(.4, -1.45, -18), "RA": hand(-.05, 1.35, -3.42, 60, 88, 0, 1, swing=-80), "LA": hand(.05, 1.3, 1.85, -65, 88, 0, 2, swing=-70)},
    },
    "Light4": {      # and down: he goes right under, the palm in the belly, the other one high behind
        "wind": {"root": {"turn": 22, "z": -.25, "sink": .8}, "Waist": {"turn": 4, "pitch": 4}, "Neck": {"turn": -24, "pitch": -6}, "LL": on(-.5, .35, 30, -20), "RL": on(.42, -1.2, -20), "LA": limb(-8, 40, 0, 34, swing=-60), "RA": limb(40, 66, 0, 26, swing=-60)},
        "hit": {"root": {"turn": -74, "z": -.3, "sink": 1.1, "lean": 8}, "Waist": {"turn": -10, "lean": 6}, "Neck": {"turn": 76, "lean": -10}, "LL": on(-.35, -1.75, 20, 0, step=.35), "RL": on(.65, .75, -85), "LA": hand(.0, -.1, -3.15, 45, 75, 0, 3, swing=-75), "RA": hand(.0, 1.7, 1.5, -80, 110, 0, 6, swing=-60)},
        "thru": {"root": {"turn": -82, "z": -.42, "sink": 1.22, "lean": 10}, "Waist": {"turn": -12, "lean": 8}, "Neck": {"turn": 80, "lean": -12}, "LL": on(-.35, -1.75, 20), "RL": on(.65, .75, -90), "LA": hand(.05, -.2, -3.35, 45, 78, 0, 1, swing=-80), "RA": hand(-.05, 1.8, 1.55, -85, 115, 0, 2, swing=-70)},
    },
    "Light3": {      # both palms from the hip, one over the other, the whole step behind them
        "wind": {"root": {"turn": -58, "z": .0, "sink": .95, "pitch": 8}, "Waist": {"turn": -14, "pitch": 6}, "Neck": {"turn": 72, "pitch": -12}, "LL": on(-.4, -1.0, 15), "RL": on(.6, .6, -66), "RA": held(.95, -.35, -.35, 0, 26, 0, 112, swing=-60), "LA": held(.35, -.7, -.9, 40, -15, 55, 88, swing=-60)},
        "hold": {"root": {"turn": -68, "z": .12, "sink": 1.05, "pitch": 9}, "Waist": {"turn": -18, "pitch": 7}, "Neck": {"turn": 80, "pitch": -14}, "LL": on(-.4, -1.0, 15, -8), "RL": on(.6, .6, -72), "RA": held(1.0, -.3, -.2, -10, 28, 0, 116, swing=-60), "LA": held(.45, -.7, -.85, 40, -15, 58, 92, swing=-60)},
        "hit": {"root": {"turn": -36, "z": -.65, "sink": .85, "pitch": 12, "lean": 4}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 42, "pitch": -14}, "LL": on(-.4, -1.95, 8, 0, step=.4), "RL": on(.65, .7, -60, -20), "RA": hand(.15, 1.75, -3.1, 98, 6, 40, 3, swing=-78), "LA": hand(.0, .1, -3.25, 72, 22, 12, 3, swing=-78)},
        "thru": {"root": {"turn": -38, "z": -.82, "sink": .95, "pitch": 14, "lean": 5}, "Waist": {"turn": -7, "pitch": 7}, "Neck": {"turn": 45, "pitch": -16}, "LL": on(-.4, -1.95, 8), "RL": on(.65, .7, -62, -26), "RA": hand(.15, 1.8, -3.28, 98, 6, 42, 1, swing=-82), "LA": hand(.05, .05, -3.42, 72, 24, 12, 1, swing=-82)},
        "stay": {"root": {"turn": -36, "z": -.7, "sink": .9, "pitch": 11, "lean": 4}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 42, "pitch": -13}, "LL": on(-.4, -1.95, 8), "RL": on(.65, .7, -60, -20), "RA": hand(.2, 1.6, -3.0, 95, 8, 38, 10, swing=-78), "LA": hand(.0, .15, -3.05, 70, 22, 12, 10, swing=-78)},
    },
    "PalmThrust": {  # his points are closed: one palm, from the floor
        "wind": {"root": {"turn": -70, "z": .05, "sink": 1.05, "pitch": 8}, "Waist": {"turn": -14, "pitch": 6}, "Neck": {"turn": 80, "pitch": -12}, "LL": on(-.4, -1.05, 20), "RL": on(.6, .65, -80), "RA": held(1.15, -.55, .15, -50, 24, 0, 112, swing=-70), "LA": hand(-.1, 1.0, -2.6, 70, 60, 0, 12, swing=-60)},
        "hit": {"root": {"turn": 56, "z": -.7, "sink": .6, "pitch": 12}, "Waist": {"turn": 16, "pitch": 6}, "Neck": {"turn": -66, "pitch": -12}, "LL": on(-.5, .5, 45, -26), "RL": on(.4, -1.85, 0, 0, step=.4), "RA": hand(.0, 1.05, -3.35, 85, 25, 20, 2, swing=-80), "LA": hand(-.5, 1.9, 1.2, -80, 80, 0, 6, swing=-60)},
        "thru": {"root": {"turn": 64, "z": -.86, "sink": .66, "pitch": 14}, "Waist": {"turn": 20, "pitch": 7}, "Neck": {"turn": -76, "pitch": -14}, "LL": on(-.5, .5, 50, -30), "RL": on(.4, -1.85, 0), "RA": hand(-.05, 1.07, -3.52, 85, 28, 24, 0, swing=-84), "LA": hand(-.5, 2.0, 1.2, -85, 85, 0, 2, swing=-70)},
        "stay": {"root": {"turn": 56, "z": -.76, "sink": .64, "pitch": 12}, "Waist": {"turn": 16, "pitch": 6}, "Neck": {"turn": -66, "pitch": -12}, "LL": on(-.5, .5, 45, -26), "RL": on(.4, -1.85, 0), "RA": hand(.0, 1.05, -3.35, 85, 25, 20, 4, swing=-80), "LA": hand(-.6, 1.6, 1.2, -70, 70, 0, 10, swing=-60)},
    },
}

# ------------------------------------------------------------------ SAND, the one nobody touches
# Arms folded, his feet do not move: he shows, and the sand goes. Only for the last one does he unfold for good, and stamp.
FOLD_L, FOLD_R = held(.45, -.1, -1.1, 45, 10, 0, 115), held(-.45, .05, -1.22, 45, 10, 0, 115)
PHRASE["Sand"] = {
    "Light1": {      # one hand comes out and opens in front of him
        "wind": {"root": {"turn": -18, "sink": .06, "lean": -4}, "Waist": {"turn": -8}, "Neck": {"turn": 26, "lean": 8}, "RA": held(.35, .25, -1.25, 72, 20, 0, 105, swing=-20), "LA": FOLD_L},
        "hit": {"root": {"turn": 10, "sink": .06, "pitch": 3}, "Waist": {"turn": 8, "pitch": 2}, "Neck": {"turn": -14, "lean": 6, "pitch": -2}, "RA": hand(.55, 2.2, -2.45, 100, 14, 0, 6, swing=-60), "LA": FOLD_L},
        "thru": {"root": {"turn": 14, "sink": .06, "pitch": 5}, "Waist": {"turn": 12, "pitch": 4}, "Neck": {"turn": -20, "lean": 7, "pitch": -4}, "RA": hand(.4, 2.35, -2.5, 104, 12, 0, 2, swing=-80), "LA": FOLD_L},
    },
    "Light2": {      # the other one, from across his chest, sweeps him aside: the shoulders open with it
        "wind": {"root": {"turn": -30, "sink": .12}, "Waist": {"turn": -20}, "Neck": {"turn": 46, "lean": -5}, "LA": held(.75, .4, -.95, 65, -20, -50, 100), "RA": limb(-22, 24, 0, 35)},
        "hit": {"root": {"turn": 0, "sink": .06, "pitch": 2}, "Waist": {"turn": 4}, "Neck": {"turn": -6, "lean": -5}, "LA": hand(-.45, 1.75, -2.6, 92, 14, -5, 5, swing=-20), "RA": limb(-8, 28, 0, 28)},
        "thru": {"root": {"turn": 22, "sink": .06}, "Waist": {"turn": 24}, "Neck": {"turn": -42, "lean": -6}, "LA": {"swung": 38, "lift": 4}, "RA": limb(12, 30, 0, 34)},
    },
    "Light4": {      # from down there, up: he lifts it over his head
        "wind": {"root": {"turn": -14, "sink": .35, "pitch": 16}, "Waist": {"turn": -10, "pitch": 12}, "Neck": {"turn": 22, "pitch": 8}, "RA": hand(.9, -1.5, -1.0, 25, 12, 0, 12, swing=40), "LA": limb(-15, 40, 0, 25)},
        "hit": {"root": {"turn": 4, "sink": .05, "pitch": 0}, "Waist": {"turn": 4}, "Neck": {"turn": -6, "pitch": -4}, "RA": hand(.6, 1.6, -2.65, 92, 10, 0, 5, swing=40), "LA": limb(0, 30, 0, 25)},
        "thru": {"root": {"turn": 12, "y": .06, "pitch": -10}, "Waist": {"turn": 8, "pitch": -10}, "Neck": {"turn": -14, "pitch": -14}, "LL": on(-.55, -.15, 6, -14), "RL": on(.6, .15, -12, -14), "RA": hand(.95, 4.2, -.5, 168, 10, 0, 3, swing=40), "LA": limb(10, 38, 0, 20)},
    },
    "Light3": {      # everything drawn in, the head down; a foot stamps, both arms thrown wide open over him
        "wind": {"root": {"turn": -6, "z": .12, "sink": .35, "pitch": 10}, "Waist": {"pitch": 12}, "Neck": {"turn": 6, "pitch": 14}, "RA": held(-.55, .5, -.95, 65, -15, 45, 128), "LA": held(.55, .4, -1.05, 65, -15, -45, 122)},
        "hold": {"root": {"turn": -8, "z": .18, "sink": .5, "pitch": 14}, "Waist": {"pitch": 16}, "Neck": {"turn": 8, "pitch": 18}, "LL": limb(35, 6, 0, 60, -10), "RA": held(-.6, .5, -.92, 65, -18, 48, 130), "LA": held(.6, .4, -1.02, 65, -18, -48, 124)},
        "hit": {"root": {"turn": 0, "z": -.45, "sink": .3, "pitch": 2}, "Waist": {"pitch": -4}, "Neck": {"pitch": 4}, "LL": on(-.7, -1.35, 10), "RL": on(.65, .4, -20, -18), "RA": hand(1.3, 2.7, -2.3, 112, 24, -14, 4, swing=-75), "LA": hand(-1.3, 2.7, -2.3, 112, 24, -14, 4, swing=-75)},
        "thru": {"root": {"turn": 0, "z": -.55, "sink": .34, "pitch": -2}, "Waist": {"pitch": -8}, "Neck": {"pitch": 10}, "LL": on(-.7, -1.35, 10), "RL": on(.65, .4, -20, -22), "RA": hand(2.0, 2.9, -1.75, 115, 42, -26, 2, swing=-85), "LA": hand(-2.0, 2.9, -1.75, 115, 42, -26, 2, swing=-85)},
        "stay": {"root": {"turn": 0, "z": -.5, "sink": .32, "pitch": 0}, "Waist": {"pitch": -5}, "Neck": {"pitch": 6}, "LL": on(-.7, -1.35, 10), "RL": on(.65, .4, -20, -18), "RA": hand(2.0, 2.3, -1.9, 104, 42, -26, 8, swing=-80), "LA": hand(-2.0, 2.3, -1.9, 104, 42, -26, 8, swing=-80)},
    },
}

# ------------------------------------------------------------------ COPYCAT, the one who has seen it all
# Round-backed, a hand in his pocket, never more than needed: a palm, a shin; the blade for once; then he is not there any more.
POCKET = limb(-14, 12, 0, 48)
PHRASE["Copycat"] = {
    "Light1": {      # the palm in the face, the other hand has not left the pocket
        "wind": {"root": {"turn": -26, "z": .1, "pitch": 6, "sink": .25}, "Waist": {"turn": 4, "pitch": 8}, "Neck": {"turn": 20, "pitch": -4, "lean": 6}, "LA": held(-.75, .3, -1.25, 65, 18, 10, 90, swing=-60), "RA": POCKET},
        "hit": {"root": {"turn": -62, "z": -.22, "pitch": 2, "sink": .22, "lean": 6}, "Waist": {"turn": -10, "pitch": 8}, "Neck": {"turn": 64, "pitch": -2, "lean": 4}, "LL": on(-.4, -1.25, 20), "RL": on(.65, .75, -60, -10), "LA": hand(-.05, 2.05, -3.15, 85, 45, 5, 4, swing=-80), "RA": POCKET},
        "thru": {"root": {"turn": -68, "z": -.3, "pitch": 2, "sink": .24, "lean": 8}, "Waist": {"turn": -14, "pitch": 9}, "Neck": {"turn": 72, "pitch": -2, "lean": 4}, "LL": on(-.4, -1.25, 20), "RL": on(.65, .75, -64, -14), "LA": hand(.0, 2.1, -3.3, 85, 48, 5, 1, swing=-84), "RA": POCKET},
    },
    "Light2": {      # the shin, low, leaning back on nothing
        "wind": {"root": {"turn": -40, "z": -.1, "pitch": -4, "sink": .2}, "Waist": {"turn": -6, "pitch": 6}, "Neck": {"turn": 42}, "LL": on(-.35, -.85, 26), "RL": limb(-18, 12, 0, 75, -20), "LA": held(-.95, .1, -.95, 45, 25, 0, 90), "RA": POCKET},
        "hit": {"root": {"turn": 22, "z": -.35, "pitch": -16, "lean": 12, "sink": .1}, "Waist": {"turn": 6, "pitch": 4}, "Neck": {"turn": -26, "pitch": 6, "lean": -6}, "LL": on(-.35, -.75, 48, -6), "RL": kick(-.1, -1.2, -2.75, 60, 25, 10, 3, -20, 0), "LA": held(-1.1, .0, -.7, 25, 35, 0, 80), "RA": POCKET},
        "thru": {"root": {"turn": 38, "z": -.38, "pitch": -18, "lean": 14, "sink": .1}, "Waist": {"turn": 8, "pitch": 4}, "Neck": {"turn": -44, "pitch": 6, "lean": -6}, "LL": on(-.35, -.75, 60, -8), "RL": kick(-.85, -1.05, -2.6, 60, 25, 18, 3, -20, 0), "LA": held(-1.15, -.05, -.6, 20, 38, 0, 75), "RA": POCKET},
    },
    "Light4": {      # the hand comes out of the pocket with the blade: one flat stroke, from the left
        "wind": {"root": {"turn": 44, "z": -.2, "pitch": 14, "sink": .55}, "Waist": {"turn": 18, "pitch": 10}, "Neck": {"turn": -58, "pitch": -14}, "LL": on(-.5, .1, 50, -16), "RL": on(.45, -1.05, -6), "RA": held(-.95, .1, -.75, 55, -30, 60, 85, twist=90), "LA": held(-1.0, -.3, -.5, 10, 25, 0, 90)},
        "hit": {"root": {"turn": -6, "z": -.4, "pitch": 10, "sink": .5}, "Waist": {"turn": 0, "pitch": 8}, "Neck": {"turn": 4, "pitch": -12}, "LL": on(-.5, .3, 20, -20), "RL": on(.5, -1.3, -14), "RA": hand(.35, 1.45, -3.1, 92, 18, -5, 4, twist=90), "LA": limb(-15, 40, 0, 70)},
        "thru": {"root": {"turn": -44, "z": -.45, "pitch": 6, "sink": .5}, "Waist": {"turn": -20, "pitch": 6}, "Neck": {"turn": 60, "pitch": -8}, "LL": on(-.5, .3, 0, -22), "RL": on(.5, -1.3, -26), "RA": hand(2.15, 1.75, -1.7, 88, 60, -40, 3, twist=90), "LA": limb(20, 45, 0, 80)},
    },
    "Light3": {      # he drops under the answer, a hand on the ground, and the foot comes up from there
        "wind": {"root": {"turn": 30, "z": .0, "pitch": 16, "sink": .95, "lean": 18}, "Waist": {"turn": 8, "pitch": 12, "lean": 8}, "Neck": {"turn": -36, "pitch": -14, "lean": -10}, "LL": on(-.45, .25, 60, -8), "RL": on(.55, -.8, 0, -10), "LA": hand(-1.3, -2.1, .3, 10, 20, 0, 15), "RA": held(.4, .0, -1.0, 50, 15, 0, 105, twist=80)},
        "hold": {"root": {"turn": 78, "z": .1, "y": -1.25, "lean": 52}, "Waist": {"lean": 14}, "Neck": {"turn": -62, "lean": -30}, "LL": on(-.1, .2, 95, -4), "RL": limb(105, 35, -20, 130, -10), "LA": hand(-.6, -2.75, 1.9, 0, 35, 0, 6), "RA": held(.3, .1, -1.0, 50, 15, 10, 112, twist=80)},
        "hit": {"root": {"turn": 88, "z": -.45, "y": -.85, "lean": 66}, "Waist": {"lean": 14}, "Neck": {"turn": -62, "lean": -40}, "LL": on(-.1, .1, 118), "RL": kick(.0, 1.15, -2.9, 10, 119, 0, 2, 0, 0), "LA": hand(-.6, -2.75, 1.9, 0, 35, 0, 6), "RA": held(.4, .0, -1.0, 45, 15, 0, 110, twist=80)},
        "thru": {"root": {"turn": 92, "z": -.58, "y": -.8, "lean": 72}, "Waist": {"lean": 14}, "Neck": {"turn": -62, "lean": -44}, "LL": on(-.1, .1, 122), "RL": kick(.0, 1.4, -3.0, 10, 120, 0, 0, 0, 0), "LA": hand(-.6, -2.75, 1.9, 0, 35, 0, 4), "RA": held(.4, .0, -1.0, 45, 15, 0, 110, twist=80)},
        "stay": {"root": {"turn": 84, "z": -.4, "y": -1.0, "lean": 56}, "Waist": {"lean": 12}, "Neck": {"turn": -60, "lean": -32}, "LL": on(-.1, .1, 112), "RL": kick(.1, -.2, -2.6, 20, 95, 0, 14, 0, 0), "LA": hand(-.6, -2.7, 1.8, 0, 35, 0, 8), "RA": held(.4, .0, -1.0, 45, 15, 0, 110, twist=80)},
        "back": {"root": {"turn": 10, "z": -.1, "pitch": 14, "sink": .6, "lean": 8}, "Waist": {"pitch": 10}, "Neck": {"turn": -10, "pitch": -12}, "LL": on(-.5, .0, 40), "RL": on(.6, -.35, -20), "LA": held(-1.0, -.3, -.8, 30, 25, 0, 70), "RA": held(.5, -.25, -1.1, 50, 22, -10, 100, twist=80)},
    },
}

# ------------------------------------------------------------------ LEGION, the loudmouth
# Nobody taught him. Wound up from much too far, all of him thrown in, and each time a little too far: he falls into the next one.
PHRASE["Legion"] = {
    "Light1": {      # a hook as wide as he is: the shoulder goes past, so does he
        "wind": {"root": {"turn": 18, "z": .12, "pitch": 2, "sink": .3}, "Waist": {"turn": 14, "pitch": 4}, "Neck": {"turn": -28, "pitch": -4}, "LA": limb(-20, 84, 0, 45), "RA": held(.7, .1, -1.1, 50, 25, 0, 100)},
        "hit": {"root": {"turn": -46, "z": -.4, "pitch": 9, "sink": .25}, "Waist": {"turn": -12, "pitch": 6}, "Neck": {"turn": 50, "pitch": -10}, "LL": on(-.7, -1.3, 20), "RL": on(.8, .5, -50, -22), "LA": hand(-.15, 1.75, -3.0, 85, 60, 10, 40), "RA": limb(-45, 45, 0, 60)},
        "thru": {"root": {"turn": -82, "z": -.52, "pitch": 10, "sink": .3, "lean": 10}, "Waist": {"turn": -24, "pitch": 7}, "Neck": {"turn": 80, "pitch": -10}, "LL": on(-.7, -1.3, 40), "RL": on(.8, .5, -84, -28), "LA": hand(1.05, 1.7, -2.75, 85, 30, 40, 40), "RA": limb(-65, 58, 0, 40)},
    },
    "Light2": {      # the windmill: over the top, a foot in the air behind him, he follows his fist
        "wind": {"root": {"turn": -46, "z": -.05, "pitch": -12, "sink": .05}, "Waist": {"turn": -14, "pitch": -12}, "Neck": {"turn": 54, "pitch": 10}, "LL": limb(52, 8, 0, 72, -10), "RL": on(.65, .3, -60), "RA": limb(166, 25, 0, 22), "LA": limb(70, 25, 0, 30)},
        "hit": {"root": {"turn": 16, "z": -.6, "pitch": 24, "sink": .3}, "Waist": {"turn": 10, "pitch": 12}, "Neck": {"turn": -20, "pitch": -24}, "LL": on(-.55, -1.75, 5), "RL": limb(-28, 8, 0, 35, -25), "RA": hand(.05, 1.5, -3.2, 95, 10, 5, 5), "LA": limb(-35, 60, 0, 35)},
        "thru": {"root": {"turn": 30, "z": -.8, "pitch": 38, "sink": .35}, "Waist": {"turn": 16, "pitch": 18}, "Neck": {"turn": -36, "pitch": -38}, "LL": on(-.55, -1.75, 5), "RL": limb(-52, 10, 0, 45, -30), "RA": hand(-.5, .2, -3.1, 75, -5, 30, 8), "LA": limb(-70, 70, 0, 20)},
    },
    "Light4": {      # he catches himself by throwing the back leg in: the sole in the belly, both arms in the air
        "wind": {"root": {"turn": 10, "z": -.6, "pitch": 6, "sink": .15}, "Waist": {"pitch": 6}, "Neck": {"turn": -10, "pitch": -8}, "LL": on(-.45, -1.05, 6), "RL": limb(88, 8, 0, 118, -15), "RA": limb(20, 60, 0, 60), "LA": limb(0, 70, 0, 50)},
        "hit": {"root": {"turn": 0, "z": -.9, "pitch": -22}, "Waist": {"pitch": -6}, "Neck": {"pitch": 14}, "LL": on(-.4, -1.0, 4, -8), "RL": kick(.25, .45, -3.0, 98, 6, 0, 3, -30, 0), "RA": limb(-25, 92, 0, 18), "LA": limb(-25, 92, 0, 18)},
        "thru": {"root": {"turn": -4, "z": -1.02, "pitch": -31}, "Waist": {"pitch": -9}, "Neck": {"pitch": 20}, "LL": on(-.4, -1.0, 4, -10), "RL": kick(.25, .6, -3.1, 105, 6, 0, 0, -30, 0), "RA": limb(-10, 116, 0, 10), "LA": limb(-10, 116, 0, 10)},
    },
    "Light5": {      # and since he is there: both hands on him, the forehead
        "wind": {"root": {"turn": 0, "z": -.35, "pitch": -16, "sink": .3}, "Waist": {"pitch": -16}, "Neck": {"pitch": -28}, "LL": on(-.65, .2, 14, -14), "RL": on(.6, -1.2, -8), "RA": hand(.75, 1.7, -2.45, 90, 14, 0, 20), "LA": hand(-.75, 1.7, -2.45, 90, 14, 0, 20)},
        "hit": {"root": {"turn": 0, "z": -.95, "pitch": 30, "sink": .35}, "Waist": {"pitch": 22}, "Neck": {"pitch": 14}, "LL": on(-.65, .1, 14, -34), "RL": on(.6, -1.6, -8), "RA": hand(.95, 1.1, -3.1, 80, 25, 0, 35), "LA": hand(-.95, 1.1, -3.1, 80, 25, 0, 35)},
        "thru": {"root": {"turn": 4, "z": -1.05, "pitch": 40, "sink": .42}, "Waist": {"pitch": 28}, "Neck": {"pitch": 20}, "LL": on(-.65, .1, 14, -38), "RL": on(.6, -1.6, -8), "RA": hand(1.05, .8, -3.05, 70, 30, 0, 45), "LA": hand(-1.05, .8, -3.05, 70, 30, 0, 45)},
    },
    "Light3": {      # down, both arms behind him, and he throws himself in, feet first
        "wind": {"root": {"turn": -4, "z": -.2, "pitch": 34, "sink": 1.05}, "Waist": {"pitch": 14}, "Neck": {"turn": 4, "pitch": -36}, "LL": on(-.55, -.75, 8), "RL": on(.55, -.6, -8), "RA": limb(-85, 30, 0, 10), "LA": limb(-85, 30, 0, 10)},
        "hold": {"root": {"turn": -2, "z": -.45, "pitch": -24, "y": .55}, "Waist": {"pitch": 14}, "Neck": {"pitch": 8}, "LL": limb(112, 10, 0, 128, -10), "RL": limb(112, 10, 0, 128, -10), "RA": limb(40, 60, 0, 40), "LA": limb(40, 60, 0, 40), "air": True},
        "hit": {"root": {"turn": 0, "z": -.8, "pitch": -58, "y": .72}, "Waist": {"pitch": 6}, "Neck": {"pitch": 34}, "RL": kick(.38, 1.0, -3.0, 85, 5, 0, 2, -25, 0), "LL": kick(-.38, .85, -2.95, 85, 5, 0, 3, -25, 0), "RA": limb(35, 95, 0, 15), "LA": limb(35, 95, 0, 15), "air": True},
        "thru": {"root": {"turn": 2, "z": -.95, "pitch": -66, "y": .7}, "Waist": {"pitch": 4}, "Neck": {"pitch": 38}, "RL": kick(.38, 1.05, -3.12, 88, 5, 0, 0, -25, 0), "LL": kick(-.38, .9, -3.05, 88, 5, 0, 1, -25, 0), "RA": limb(30, 112, 0, 8), "LA": limb(30, 112, 0, 8), "air": True},
        "stay": {"root": {"turn": 0, "z": -.7, "pitch": -36, "y": .2}, "Waist": {"pitch": 10}, "Neck": {"pitch": 22}, "RL": limb(75, 8, 0, 70, -15), "LL": limb(60, 8, 0, 70, -15), "RA": limb(-10, 85, 0, 30), "LA": limb(-10, 85, 0, 30), "air": True},
        "back": {"root": {"turn": -10, "z": -.1, "pitch": 24, "sink": 1.0}, "Waist": {"pitch": 14}, "Neck": {"turn": 8, "pitch": -26}, "LL": on(-.85, -.7, 14), "RL": on(.9, .3, -28, -20), "RA": limb(30, 60, 0, 40), "LA": hand(-1.0, -2.3, -1.3, 35, 20, 0, 15)},
    },
}
