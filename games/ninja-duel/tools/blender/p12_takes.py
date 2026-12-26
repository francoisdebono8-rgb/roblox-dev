"""How each blow of p12_poses.py is taken (tools/blender/p12_moves.py puts them at the blows' times): same space and same words as
p10_poses.py, in the struck one's own frame (x his right, y up, -z towards the one who strikes; `turn` > 0 to his left, `pitch` > 0
bowed, `lean` > 0 tipped to his left).
  hit    where the blow leaves him on the instant it lands; the screen stops on it
  reel   where it throws him. Off his feet (`go`): what comes after is the engine's: he rises (Launched), falls on his back
         (Fall.Back, then the floor, Taken.Floor.*) or flies (Knockback)
  still  on his feet: where the next blow finds him
  KEPT   the same blow on his guard: what he covers, how hard it drives it home, from which side (p10_poses.COVER). The shape of
         his dodge follows from it (p10_poses.WAY). Nobody guards against a hold
A hold has only `hit`: he is in it as long as it lasts. A body thrown down goes down on its back or on its side, never on its
face: the floor's gesture and the getting up are made for that.
Generic falls and staggers of our own.
"""
from p9_poses import held, limb as L
from p10_poses import AHEAD, AHEAD2, BEHIND, BELLY_L, BELLY_R, HANG, LIMP, LOOSE, LOW_L, LOW_R, OUT, OUT2, UP, UP2, body, r, w


def go(root, waist, neck, LA, RA, RL, LL):
    return body(root, waist, neck, LA, RA, RL=RL, LL=LL, air=True)


# legs that are not under him any more: hanging, behind, both up in front, straight
HUNG = (L(14, 8, 0, 34, -30), L(-6, 8, 0, 26, -32))
TRAIL = (L(-30, 9, 0, 26, -35), L(-15, 9, 0, 40, -35))
FRONT = (L(66, 11, 0, 26, -5), L(78, 11, 0, 16, -5))
RAISED = (L(92, 14, 0, 28, -5), L(78, 14, 0, 40, -10))
STIFF = (L(-3, 4, 0, 6, -40), L(3, 4, 0, 12, -40))
# his hands on what holds him: at his collar, at his throat
COLLAR = (held(-.32, 1.05, -1.45, 88, 12, 20, 96), held(.32, 1.05, -1.45, 88, 12, -20, 96))
THROAT = (held(-.2, 1.5, -1.15, 106, 10, 24, 112), held(.2, 1.5, -1.15, 106, 10, -24, 112))
PINNED = (L(3, 3, 0, 12), L(3, 3, 0, 12))
PINNED_LEGS = (L(2, 4, 0, 8, -35), L(4, 4, 0, 14, -35))

TAKES = {}

# ------------------------------------------------------------------ to THE AVENGER
TAKES["Lion"] = {
    "Heavy": {       # the leg comes down on his shoulder: his knees give, and he goes over backwards
        "hit": body(r(-8, 16, 10, .95, .05), w(2, 24, 8), w(4, 28, 10), OUT, HANG),
        "reel": go(r(-4, -54, 10, z=.4, y=-.7), w(4, 20, 4), w(2, 24), L(92, 48, 0, 16), L(106, 38, 0, 20), *RAISED)},
    "LionKick": {    # under the chin, all the way up
        "hit": body(r(-10, -18, 0, z=.12, y=.2), w(0, -26), w(4, -58), UP, UP),
        "reel": go(r(-4, -46, 0, z=.4, y=.6), w(2, -28), w(2, -40), UP2, UP2, *TRAIL)},
    "Sweep": {       # both feet gone to his left: he hangs there on his side, then comes down
        "hit": go(r(-20, 4, -26, z=.05, y=-.25), w(4, 8, -8), w(8, 0, -10), OUT, OUT, L(14, -10, 0, 22, -15), L(26, 44, 0, 20, -15)),
        "reel": go(r(-14, -34, -58, z=.1, y=-1.1), w(4, 14, -8), w(6, 14, -12), L(82, 66, 0, 20), L(36, 84, 0, 20), L(48, -8, 0, 18, -15), L(60, 40, 0, 22, -15))},
    "VaultKick": {   # from above, on the side of the head: he goes round under it
        "hit": body(r(-38, 10, -14, .5, .1, .1), w(-18, 16, -10), w(-40, 24, -14), OUT, HANG),
        "reel": body(r(-58, 20, -20, .85, .2, .2), w(-24, 24, -12), w(-30, 26, -12), OUT2, HANG),
        "still": body(r(-34, 18, -8, .75, .1, .1), w(-10, 20), w(-6, 8), LOW_L, LOW_R)},
    "KneeStrike": {  # folded over the knee, his head still held down
        "hit": body(r(-6, 36, 0, z=.42, y=.12), w(0, 44), w(0, 30), HANG, HANG),
        "reel": go(r(-4, 28, 0, z=.5, y=.5), w(0, 40), w(0, 8), L(70, 18, 0, 14), L(74, 18, 0, 14), *HUNG)},
    "DashAttack": {  # the sole in the belly: he is sent back on his heels, bent in two
        "hit": body(r(-8, 26, 0, .25, .5), w(0, 40), w(2, 8), AHEAD2, AHEAD2),
        "reel": body(r(-4, 32, 0, .6, .95), w(0, 46), w(2, 18), L(106, 12, 0, 14), L(106, 12, 0, 14)),
        "still": body(r(-12, 24, 0, .8, .5), w(2, 34), w(4, -8), BELLY_L, BELLY_R)},
    "FlyingKick": {  # the heel in the chest, from far: off he goes, his hands and his feet after him
        "hit": body(r(-20, 10, -6, .2, .4), w(-8, 22, -4), w(-10, 22, -6), AHEAD2, AHEAD2),
        "reel": go(r(-28, 24, -10, z=.6, y=.35), w(-10, 30, -6), w(-6, 26), L(100, 12, 0, 8), L(104, 12, 0, 8), *FRONT)},
    "Grab": {"hit": body(r(6, -10, 4, z=-.06, y=.16), w(4, -8, 2), w(-6, -14), held(-.1, 1.15, -1.45, 92, 10, 24, 100), held(.12, .95, -1.4, 82, 10, -24, 100))},
    "Throw": {       # the sole in the belly from as near as that: he leaves folded round it
        "hit": go(r(-8, 26, 0, z=-.12, y=.12), w(0, 38), w(0, 6), AHEAD2, AHEAD2, L(20, 8, 0, 40, -20), L(4, 8, 0, 50, -25)),
        "reel": go(r(-12, 8, -6, z=.75, y=.4), w(0, 38), w(2, 22), L(110, 14, 0, 8), L(112, 14, 0, 8), *FRONT)},
    "ThrowUp": {     # the leg goes up between them, with him on it: his seat first, everything else after it
        "hit": go(r(-4, 24, 0, z=-.1, y=.3), w(0, 34), w(0, 12), AHEAD, AHEAD, L(24, 10, 0, 46, -25), L(6, 10, 0, 56, -30)),
        "reel": go(r(-6, -26, 0, z=.25, y=.95), w(0, 26), w(0, 26), L(96, 24, 0, 14), L(90, 30, 0, 18), L(64, 14, 0, 40, -10), L(48, 14, 0, 56, -15))},
}

# ------------------------------------------------------------------ to THE HARD WORKER
TAKES["Leaf"] = {
    "Heavy": {       # the heel goes right through the middle of him: folded shut, and gone
        "hit": body(r(0, 30, 0, .2, .6), w(0, 42), w(0, 12), AHEAD2, AHEAD2),
        "reel": go(r(4, 30, 0, z=.95, y=.1), w(0, 46), w(0, 20), L(112, 10, 0, 6), L(112, 10, 0, 6), L(84, 9, 0, 14, 8), L(94, 9, 0, 8, 8))},
    "LeafRising": {  # two heels under the chin: straight as a post, straight up
        "hit": body(r(-6, -10, 0, z=.06, y=.35), w(0, -20), w(0, -62), LIMP, LIMP),
        "reel": go(r(-2, -26, 0, z=.25, y=.95), w(0, -22), w(0, -50), L(-28, 20, 0, 10), L(-28, 20, 0, 10), *STIFF)},
    "LeafHurricane": {      # his feet gone to his right, and he is still up there
        "hit": go(r(-20, 6, 26, z=.05, y=-.2), w(4, 10, 8), w(8, 0, 12), OUT, OUT, L(26, 42, 0, 20, -15), L(12, -10, 0, 24, -15)),
        "reel": go(r(-24, -24, 58, z=.1, y=-.4), w(4, 14, 8), w(8, 10, 12), L(40, 86, 0, 16), L(70, 60, 0, 24), L(58, 40, 0, 22, -15), L(44, -6, 0, 20, -15))},
    "LeafWhirlwind": {      # the foot across his head: half-way round before he finds the ground again
        "hit": body(r(-48, 4, -18, .35, .1, .15), w(-24, 6, -14), w(-54, 6, -18), AHEAD, BEHIND),
        "reel": body(r(-92, 10, -26, .7, .25, .35), w(-26, 12, -14), w(-40, 12, -14), OUT2, BEHIND),
        "still": body(r(-58, 14, -10, .7, .15, .2), w(-14, 16), w(-16, 8), HANG, LOW_R)},
    "KneeStrike": {  # the knee in the chest, the chin after it: he leaves the ground upright
        "hit": body(r(-8, -4, 0, z=.4, y=.15), w(0, 8), w(4, -34), UP, UP),
        "reel": go(r(-6, -22, 0, z=.65, y=.6), w(0, -4), w(2, -34), UP2, AHEAD2, *HUNG)},
    "DashAttack": {  # the hand on the breastbone, at the end of the lunge: the shoulders cave, he runs backwards to catch up
        "hit": body(r(-26, -2, 0, .35, .3), w(-12, 12), w(-10, 22), AHEAD, AHEAD),
        "reel": body(r(-42, -8, -6, .5, .7), w(-18, 10), w(-14, 16), AHEAD2, BEHIND),
        "still": body(r(-26, 6, 0, .6, .35), w(-4, 14), w(2, 6), LOW_L, LOOSE)},
    "FlyingKick": {  # one straight leg, both feet of him off the ground
        "hit": body(r(-4, 14, 0, .1, .5), w(0, 28), w(0, 30), AHEAD2, AHEAD2),
        "reel": go(r(0, 24, 0, z=.8, y=.4), w(0, 34), w(0, 34), L(108, 14, 0, 6), L(108, 14, 0, 6), L(62, 10, 0, 18, 8), L(74, 10, 0, 10, 8))},
    "Grab": {"hit": body(r(-10, 8, 0, .1, -.1), w(0, 12), w(2, -8), COLLAR[0], held(.2, -.55, -1.1, 40, 10, -30, 86))},
    "Throw": {       # low, once round, and let go at the end of the lunge: his feet never touch
        "hit": go(r(-62, -6, -18, z=.1, y=-.1), w(-14, 12), w(-20, 8), OUT2, AHEAD2, L(24, 20, 0, 30, -20), L(-6, 20, 0, 40, -30)),
        "reel": go(r(-112, -46, -36, z=.4, y=-.2), w(-16, 14), w(-20, 10), OUT2, OUT2, L(44, 30, 0, 24, -20), L(18, 30, 0, 36, -30))},
    "ThrowUp": {     # the foot in the belly opens up under him: over the other one's head
        "hit": go(r(0, 26, 0, z=-.15, y=.3), w(0, 34), w(0, 6), L(84, 20, 0, 24), L(84, 20, 0, 24), *HUNG),
        "reel": go(r(4, 10, 0, z=.0, y=.9), w(0, 24), w(0, -8), OUT2, OUT2, *TRAIL)},
}

# ------------------------------------------------------------------ to THE YELLOW FLASH
TAKES["Flashstep"] = {
    "Heavy": {       # it has crossed him from the shoulder to the hip and he has not understood: a hand on it, and he goes
        "hit": body(r(-30, 12, -8, .4, .1), w(-14, 22, -8), w(-10, 16, -6), OUT, BELLY_R),
        "reel": go(r(-58, -38, -20, z=.2, y=-.6), w(-16, 22, -8), w(-12, 18), OUT2, held(-.1, .1, -.95, 50, 6, -30, 100), L(52, 12, 0, 50, -15), L(66, 14, 0, 30, -10))},
    "Launcher": {    # from the hip to the shoulder: it opens him, and he goes up turning
        "hit": body(r(20, -14, 14, z=.1, y=.15), w(18, -18, 10), w(24, -34, 8), OUT, UP),
        "reel": go(r(74, -26, 30, z=.3, y=.6), w(28, -18, 12), w(26, -26, 8), L(-34, 62, 0, 14), UP2, L(34, 24, 0, 26, -30), L(-28, 14, 0, 44, -35))},
    "Sweep": {       # the ankles, in passing: they go on with him
        "hit": go(r(-18, -4, 22, z=.0, y=-.3), w(2, 10, 6), w(4, 2, 8), OUT, OUT, L(34, 26, 0, 40, -15), L(48, 2, 0, 34, -15)),
        "reel": go(r(-28, -50, 34, z=.15, y=-1.15), w(2, 16, 6), w(4, 14, 8), L(50, 84, 0, 16), L(78, 58, 0, 24), L(72, 30, 0, 26, -10), L(84, 6, 0, 18, -10))},
    "AngleStep": {   # up across the ribs, from his left: he bends round it like a bow
        "hit": body(r(14, 4, -16, .3, .05, .1), w(10, 8, -14), w(14, 4, -12), UP, LOOSE),
        "reel": body(r(30, 2, -24, .55, .1, .3), w(14, 8, -18), w(18, 6, -14), UP2, OUT),
        "still": body(r(8, 10, -10, .6, .1, .15), w(6, 14, -6), w(6, 4), held(-.5, -.5, -.95, 40, 10, 30, 96), LOW_R)},
    "KneeStrike": {  # from under him, in the short ribs: lifted on one side, bent round it
        "hit": body(r(-26, 14, 22, z=.3, y=.15), w(-8, 22, 18), w(-8, 8, 10), HANG, held(.15, -.45, -.95, 40, 8, -30, 98)),
        "reel": go(r(-40, 8, 34, z=.45, y=.55), w(-12, 24, 20), w(-10, 0, 12), OUT, held(.1, -.5, -.95, 40, 8, -30, 100), L(26, 30, 0, 40, -30), L(4, 4, 0, 56, -35))},
    "DashAttack": {  # he has gone through: the shoulder follows him round
        "hit": body(r(30, 4, 10, .35, .1), w(20, 8, 8), w(28, 6, 8), BEHIND, AHEAD),
        "reel": body(r(70, 10, 14, .6, .2, -.15), w(24, 12, 8), w(26, 10, 6), OUT2, LOOSE),
        "still": body(r(28, 12, 4, .6, .1), w(6, 14), w(-4, 0), LOW_L, LOW_R)},
    "Grab": {"hit": body(r(10, 4, 6, .15, -.1), w(6, 6, 4), w(-8, -8), COLLAR[0], LOOSE)},
    "Throw": {       # an arm across his chest that does not stop: his feet leave first
        "hit": go(r(-6, -26, 0, z=.1, y=-.1), w(0, 14), w(0, 18), AHEAD2, AHEAD2, L(48, 9, 0, 30, -10), L(34, 9, 0, 42, -15)),
        "reel": go(r(-10, -76, 6, z=.35, y=-.6), w(0, 22), w(0, 26), L(104, 34, 0, 16), L(116, 28, 0, 20), *RAISED)},
    "ThrowUp": {     # by one arm: it goes first, and he hangs from it, on his side
        "hit": go(r(-24, -4, 16, z=.05, y=.35), w(-8, -4, 10), w(-6, -10, 8), L(20, 30, 0, 24), UP2, *HUNG),
        "reel": go(r(-62, -14, 34, z=.15, y=.85), w(-14, -8, 16), w(-10, -12, 10), L(-20, 50, 0, 20), UP2, L(20, 24, 0, 44, -30), L(-14, 8, 0, 30, -35))},
}

# ------------------------------------------------------------------ to MIRAGE: it takes almost nothing
TAKES["Mirage"] = {
    "Heavy": {       # a hand on top of his head: he folds up where he stands, straight down, and rolls on his back
        "hit": body(r(-4, 20, 0, 1.25, .05), w(0, 26), w(0, 36), LIMP, LIMP),
        "reel": go(r(0, -44, 0, z=.2, y=-1.45), w(0, 30), w(0, 34), L(70, 30, 0, 30), L(84, 26, 0, 30), L(104, 14, 0, 70, -5), L(94, 14, 0, 84, -10))},
    "Launcher": {    # a foot under the chin: only the chin goes up, and the rest of him hangs from it
        "hit": body(r(-4, 2, 0, z=.05, y=.2), w(0, 10), w(0, -58), LIMP, LIMP),
        "reel": go(r(-8, -8, 4, z=.15, y=.65), w(0, 18), w(0, -52), L(-8, 14, 0, 16), L(10, 12, 0, 24), L(34, 8, 0, 66, -30), L(14, 8, 0, 48, -35))},
    "Sweep": {       # his heel drawn from under him: one foot in the air, and there is nothing behind him
        "hit": go(r(-10, -14, 0, z=.1, y=-.15), w(0, 10), w(0, 16), AHEAD, AHEAD, L(20, 8, 0, 40, -20), L(52, 6, 0, 16, -5)),
        "reel": go(r(-4, -60, 0, z=.2, y=-1.1), w(0, 22), w(0, 28), L(100, 34, 0, 20), L(112, 28, 0, 24), L(58, 12, 0, 44, -15), L(88, 8, 0, 12, 0))},
    "FeintStep": {   # an elbow at the temple, from where he was not looking
        "hit": body(r(24, 4, 14, .35, .05, -.1), w(14, 6, 12), w(32, 8, 16), BEHIND, AHEAD),
        "reel": body(r(44, 8, 22, .6, .1, -.25), w(18, 10, 14), w(26, 12, 14), LIMP, OUT),
        "still": body(r(14, 10, 10, .6, .05, -.1), w(6, 14, 4), w(4, 6), LOW_L, LOOSE)},
    "CounterPalm": {        # he runs into it: the chest stops, everything else goes on
        "hit": body(r(-16, -4, 0, .25, .35), w(-6, 14), w(-4, 26), AHEAD2, AHEAD2),
        "reel": go(r(-14, 4, 0, z=.65, y=.35), w(-6, 26), w(-2, 26), L(98, 10, 0, 8), L(98, 10, 0, 8), L(58, 10, 0, 24, 5), L(68, 10, 0, 16, 5))},
    "DashAttack": {  # moved aside like a door
        "hit": body(r(-34, 2, -10, .35, .15, .1), w(-18, 6, -8), w(-20, 10, -6), AHEAD, LOOSE),
        "reel": body(r(-70, 6, -14, .6, .25, .3), w(-22, 10, -8), w(-20, 12, -6), OUT, LOOSE),
        "still": body(r(-40, 10, -4, .6, .15, .15), w(-8, 14), w(2, 4), LOW_L, LOW_R)},
    "Grab": {"hit": go(r(0, -4, 0, z=-.05, y=.4), w(0, 2), w(0, -34), *THROAT, L(16, 8, 0, 40, -35), L(-6, 8, 0, 30, -35))},
    "Throw": {       # the hand opens, and he falls away from it
        "hit": go(r(-6, -18, 0, z=.2, y=.1), w(0, 8), w(0, 12), AHEAD2, AHEAD2, *HUNG),
        "reel": go(r(-4, -64, 0, z=.45, y=-.3), w(0, 20), w(0, 26), L(100, 24, 0, 10), L(100, 24, 0, 10), L(70, 12, 0, 24, -10), L(58, 12, 0, 34, -15))},
    "ThrowUp": {
        "hit": go(r(0, -8, 0, z=.05, y=.4), w(0, -6), w(0, -32), *THROAT, *STIFF),
        "reel": go(r(0, -26, 0, z=.1, y=.85), w(0, -10), w(0, -24), L(20, 30, 0, 20), L(20, 30, 0, 20), *STIFF)},
}

# ------------------------------------------------------------------ to THE GENTLE FIST: nothing shows, and nothing answers any more
TAKES["GentleFist"] = {
    "Heavy": {       # the palm rises into the heart: his arms drop, his feet leave
        "hit": body(r(6, -6, 0, z=.3, y=.1), w(4, 16), w(2, 28), LIMP, LIMP),
        "reel": go(r(8, -28, 0, z=.85, y=.1), w(4, 26), w(0, 30), L(60, 16, 0, 20), L(60, 16, 0, 20), L(58, 10, 0, 30, -10), L(48, 10, 0, 40, -15))},
    "Launcher": {    # under the chin, and the whole arm behind it: his head goes round with it, one side of him is dead
        "hit": body(r(-26, -10, -12, z=.08, y=.2), w(-14, -14, -8), w(-34, -40, -12), LIMP, OUT),
        "reel": go(r(-50, -28, -20, z=.3, y=.65), w(-18, -16, -10), w(-30, -30, -12), L(-12, 14, 0, 8), OUT2, L(66, 14, 0, 76, -20), L(-6, 8, 0, 14, -40))},
    "Sweep": {       # behind the knee: that leg is not his any more, he sits down on it
        "hit": body(r(-14, 12, -10, 1.0, .05), w(2, 16, -6), w(6, 10, -6), OUT, OUT),
        "reel": go(r(-22, -46, -26, z=.1, y=-1.4), w(0, 24, -6), w(4, 24), L(90, 50, 0, 20), OUT2, L(84, 14, 0, 90, -5), L(60, 24, 0, 30, -15))},
    "CircleStep": {  # the flank: the breath goes, on that side
        "hit": body(r(20, 8, -18, .35, .05, .1), w(12, 12, -16), w(10, 10, -6), held(-.5, -.45, -.95, 40, 8, 30, 98), LIMP),
        "reel": body(r(34, 12, -26, .65, .1, .3), w(14, 18, -18), w(12, 14, -8), held(-.45, -.5, -.95, 40, 8, 30, 100), HANG),
        "still": body(r(12, 14, -12, .65, .1, .15), w(6, 18, -8), w(4, 4), held(-.45, -.5, -.95, 40, 8, 30, 98), LOW_R)},
    "DashAttack": {  # two fingers: a point, and the whole chest starts back from it
        "hit": body(r(-24, -6, 0, .3, .2), w(-10, -8), w(-8, -22), L(20, 50, 0, 60), L(20, 50, 0, 60)),
        "reel": body(r(-36, -12, -4, .5, .55), w(-14, -6), w(-6, -10), L(40, 60, 0, 40), LIMP),
        "still": body(r(-24, 4, 0, .6, .3), w(-4, 10), w(4, 8), LIMP, LOW_R)},
    "Grab": {"hit": body(r(-6, 4, 0, .2, -.05), w(0, 6), w(0, -6), L(40, -6, 0, 40), L(40, -6, 0, 40))},
    "Throw": {       # one palm at the head, one at the belly, from where they already were: he leaves as he stood, stiff as a door
        "hit": go(r(6, -10, 0, z=.35, y=.1), w(2, 4), w(4, -30), LIMP, L(30, 10, 0, 14), *STIFF),
        "reel": go(r(12, -34, 4, z=.95, y=.15), w(2, 4), w(6, -20), L(48, 18, 0, 10), L(62, 14, 0, 10), L(12, 6, 0, 8, -35), L(22, 6, 0, 16, -30))},
    "ThrowUp": {     # on the flat of the hand, laid out like a cloth
        "hit": go(r(-6, -34, 0, z=-.1, y=.35), w(-2, -10), w(0, -14), OUT, OUT, L(4, 14, 0, 46, -30), L(-8, 14, 0, 40, -30)),
        "reel": go(r(-12, -72, 6, z=.05, y=.85), w(-4, -18), w(0, -22), L(-30, 76, 0, 20), L(-36, 70, 0, 14), L(-16, 14, 0, 44, -30), L(-26, 14, 0, 34, -30))},
}

# ------------------------------------------------------------------ to THE SAND: nobody has touched him
TAKES["Sand"] = {
    "SandHand": {    # it closes on all of him, arms and all, and puts him down
        "hit": body(r(0, 10, 0, .9), w(0, 16), w(0, 18), *PINNED),
        "reel": go(r(0, -52, 0, z=.1, y=-1.5), w(0, 24), w(0, 26), *PINNED, L(70, 6, 0, 50, -10), L(64, 6, 0, 58, -10))},
    "SandPillar": {  # the ground stands up under him: his knees in his chest, and he goes up sitting on it
        "hit": go(r(-8, 12, 0, y=.35), w(0, 26), w(0, 20), OUT, OUT, L(84, 12, 0, 96, 0), L(74, 12, 0, 86, 0)),
        "reel": go(r(-12, 2, 10, y=.95), w(0, 24), w(0, 8), UP, OUT2, L(96, 20, 0, 104, -5), L(70, 24, 0, 84, -10))},
    "SandLowWave": { # what he stands on goes away with his feet
        "hit": go(r(-10, -8, 0, z=.2, y=-.4), w(0, 16), w(0, 12), OUT, OUT, L(62, 12, 0, 30, -5), L(74, 12, 0, 20, -5)),
        "reel": go(r(-6, -52, 6, z=.4, y=-1.25), w(0, 26), w(0, 26), L(72, 70, 0, 20), L(84, 60, 0, 24), L(92, 16, 0, 30, 0), L(102, 16, 0, 20, 0))},
    "SandGlide": {   # it comes from the side: a hand up against it, too late
        "hit": body(r(-26, 4, 14, .35, .1, -.1), w(-12, 8, 10), w(-16, 6, 10), HANG, held(.6, 1.0, -.8, 108, 20, -20, 112)),
        "reel": body(r(-42, 8, 22, .6, .2, -.3), w(-16, 12, 14), w(-14, 8, 10), LOOSE, held(.5, 1.05, -.8, 110, 20, -20, 110)),
        "still": body(r(-28, 10, 10, .6, .1, -.15), w(-6, 14, 4), w(2, 2), LOW_L, LOW_R)},
    "SandFist": {    # a wall that moves: every part of him at once
        "hit": body(r(-10, 18, 0, .2, .6), w(0, 34), w(0, 30), AHEAD2, AHEAD2),
        "reel": go(r(-6, 28, 0, z=1.05, y=.3), w(0, 40), w(0, 32), L(112, 16, 0, 4), L(112, 16, 0, 4), L(80, 14, 0, 10, 8), L(90, 14, 0, 6, 8))},
    "DashAttack": {  # a slap of sand in the chest
        "hit": body(r(-10, -4, 0, .3, .3), w(-2, 6), w(0, -20), OUT, OUT),
        "reel": body(r(-14, -12, 0, .5, .65), w(-2, 0), w(0, -10), OUT2, OUT2),
        "still": body(r(-18, 4, 0, .6, .3), w(2, 12), w(8, 4), LOW_L, LOW_R)},
    "Grab": {"hit": go(r(0, -2, 0, y=.35), w(0, 0), w(0, -14), *PINNED, L(3, 2, 0, 10, -35), L(3, 2, 0, 14, -35))},
    "Throw": {
        "hit": go(r(-10, -14, -8, z=.2, y=.2), w(-4, 10), w(-6, 14), *PINNED, *HUNG),
        "reel": go(r(-20, -56, -14, z=.6, y=-.2), w(-6, 22), w(-6, 24), OUT2, AHEAD2, *RAISED)},
    "ThrowUp": {     # it lets go of him up there, standing, his arms only just come free
        "hit": go(r(0, 0, 0, y=.4), w(0, 4), w(0, -10), *PINNED, *STIFF),
        "reel": go(r(8, 4, -8, y=.95), w(4, 14), w(4, 18), L(20, 44, 0, 40), L(30, 52, 0, 34), L(24, 14, 0, 46, -25), L(2, 14, 0, 34, -30))},
}

# ------------------------------------------------------------------ to THE COPYCAT: he hardly moved
TAKES["Copycat"] = {
    "Heavy": {       # both hands on the blade, from above: it stops at the collarbone, he does not
        "hit": body(r(-14, 16, -6, .75, .05), w(-4, 22, -4), w(-6, 20), OUT, HANG),
        "reel": go(r(-20, -46, -12, z=.3, y=-.85), w(-6, 22, -4), w(-6, 24), L(84, 60, 0, 18), held(-.2, .4, -.95, 66, 8, -30, 108), *RAISED)},
    "Launcher": {    # the heel of a hand he had not seen leave the pocket: his feet leave first, he sits down in the air
        "hit": body(r(4, -14, 0, z=.1, y=.2), w(4, -8), w(8, -54), LOOSE, LOOSE),
        "reel": go(r(10, -48, 4, z=.3, y=.6), w(4, 8), w(8, -26), AHEAD2, L(80, 30, 0, 20), L(70, 14, 0, 30, -5), L(88, 14, 0, 16, 0))},
    "Sweep": {       # a toe behind his heel, a hand on his chest: over he goes, in one piece
        "hit": go(r(-4, -18, 4, z=.15, y=-.1), w(0, 2), w(0, 14), OUT, OUT, L(14, 8, 0, 20, -20), L(50, 6, 0, 10, -5)),
        "reel": go(r(0, -66, 6, z=.35, y=-1.0), w(0, 10), w(0, 24), OUT2, OUT2, L(50, 12, 0, 22, -15), L(80, 8, 0, 8, 0))},
    "FeintStep": {   # the back of a fist, in passing: his chin on his shoulder
        "hit": body(r(-30, -2, -8, .35, .1), w(-14, -4, -6), w(-56, -6, -10), LOOSE, BEHIND),
        "reel": body(r(-52, 4, -14, .55, .2, .15), w(-20, 6, -8), w(-44, 8, -10), OUT, LIMP),
        "still": body(r(-34, 10, -6, .6, .1, .1), w(-8, 14), w(-10, 6), LOW_L, HANG)},
    "KneeStrike": {  # a hand on his nape and a knee from outside, in the flank: he goes over it sideways
        "hit": body(r(24, 16, -20, z=.35, y=.12), w(10, 26, -16), w(6, 18, -8), held(-.4, -.5, -.95, 40, 8, 30, 98), HANG),
        "reel": go(r(44, 12, -34, z=.45, y=.5), w(16, 28, -18), w(12, 10, -10), held(-.35, -.55, -.95, 40, 8, 30, 100), OUT2, L(-6, 6, 0, 50, -35), L(30, 32, 0, 36, -30))},
    "DashAttack": {  # a shoulder in the breastbone: the wind goes, he is carried off bent over it
        "hit": body(r(-6, 22, 4, .25, .45), w(0, 34), w(4, 14), L(86, 6, 0, 46), L(84, 10, 0, 50)),
        "reel": body(r(-4, 30, 4, .5, .8), w(0, 40), w(2, 26), L(98, 8, 0, 30), L(104, 12, 0, 26)),
        "still": body(r(-14, 18, 0, .65, .4), w(0, 28), w(6, -2), BELLY_L, LOOSE)},
    "Grab": {"hit": body(r(-30, -6, -10, z=-.04, y=.06), w(-10, -4, -6), w(26, -8, -4), COLLAR[0], L(-16, 26, 0, 26))},
    "Throw": {       # over the leg he had not seen behind his own
        "hit": go(r(-16, -20, -22, z=.1, y=-.15), w(-4, 8, -6), w(-4, 12, -6), OUT, AHEAD2, L(30, 10, 0, 30, -15), L(56, 24, 0, 16, -5)),
        "reel": go(r(-32, -58, -36, z=.25, y=-.8), w(-6, 18, -6), w(-6, 22), OUT2, OUT2, L(62, 14, 0, 28, -10), L(84, 30, 0, 14, 0))},
    "ThrowUp": {     # by the collar and the belt, like a sack: sitting, his heels higher than his head
        "hit": go(r(-6, -20, 4, z=.08, y=.35), w(0, 8), w(2, 4), COLLAR[0], OUT, L(40, 10, 0, 50, -20), L(56, 10, 0, 40, -15)),
        "reel": go(r(-10, -58, 6, z=.2, y=.8), w(-2, 16), w(0, 26), L(70, 44, 0, 20), OUT2, L(86, 12, 0, 46, -5), L(72, 14, 0, 30, -10))},
}

# ------------------------------------------------------------------ to THE LOUDMOUTH: all of him arrives
TAKES["Legion"] = {
    "Heavy": {       # a whole boy behind the fist, on the cheek: he turns as he falls
        "hit": body(r(-30, -4, -8, .5, .25), w(-14, 0, -6), w(-46, -8, -8), AHEAD, BEHIND),
        "reel": go(r(-54, -46, -16, z=.6, y=-.4), w(-18, 12, -6), w(-30, 12), L(80, 50, 0, 20), OUT2, L(60, 14, 0, 36, -10), L(46, 16, 0, 46, -15))},
    "UzumakiKick": { # the other one's feet, under his chin: he goes up like a rag, an arm and a leg each its own way
        "hit": body(r(-8, -14, 4, z=.05, y=.3), w(0, -22, 4), w(-6, -56, 4), UP, OUT),
        "reel": go(r(-16, -32, 14, z=.25, y=.85), w(-4, -24, 6), w(-10, -36, 6), UP2, L(-62, 40, 0, 20), L(48, 34, 0, 40, -20), L(-34, 22, 0, 28, -35))},
    "Tackle": {      # caught at the knees: he sits on the shoulders of the one who has him, and goes over
        "hit": go(r(0, -4, 0, z=.3, y=-.3), w(0, 32), w(0, 18), AHEAD2, AHEAD2, L(44, 8, 0, 26, -5), L(54, 8, 0, 18, -5)),
        "reel": go(r(0, -54, 0, z=.85, y=-1.35), w(0, 30), w(0, 28), L(84, 60, 0, 20), L(96, 52, 0, 24), L(76, 10, 0, 20, 0), L(84, 10, 0, 14, 0))},
    "MirrorClone": { # one on each side: the head goes to one, then to the other
        "hit": body(r(-4, 4, 10, .4, .1), w(6, 8, 10), w(38, 6, 12), LOOSE, LOOSE),
        "reel": body(r(-22, 8, -10, .65, .2), w(-8, 12, -10), w(-40, 10, -12), HANG, OUT),
        "still": body(r(-18, 12, -2, .65, .1), w(0, 16), w(4, 10), HANG, LOW_R)},
    "Headbutt": {    # he sees nothing any more: both hands to his face, and he walks backwards
        "hit": body(r(-6, -8, 0, .3, .25), w(0, -10), w(0, -38), LOOSE, LOOSE),
        "reel": body(r(-12, -12, 0, .55, .65), w(2, -6), w(4, -10), held(-.2, 1.45, -1.0, 116, 12, 25, 122), held(.2, 1.45, -1.0, 116, 12, -25, 122)),
        "still": body(r(-16, 6, 0, .65, .35), w(4, 14), w(6, 18), held(-.2, 1.4, -1.0, 116, 12, 25, 122), held(.2, 1.4, -1.0, 116, 12, -25, 122))},
    "DashAttack": {  # on the run, on the chin: his heels skid
        "hit": body(r(-34, -4, -4, .3, .25), w(-16, -2), w(-48, -10, -6), LOOSE, BEHIND),
        "reel": body(r(-54, -6, -10, .55, .7, .1), w(-20, 6), w(-36, 6), OUT, BEHIND),
        "still": body(r(-34, 8, -4, .65, .35), w(-8, 14), w(-6, 6), HANG, LOW_R)},
    "HeadDive": {    # a head in the stomach, the whole run behind it
        "hit": body(r(0, 28, 0, .2, .7), w(0, 44), w(0, 10), AHEAD2, AHEAD2),
        "reel": go(r(2, 4, 0, z=1.15, y=-.1), w(0, 44), w(0, 24), L(110, 14, 0, 8), L(110, 14, 0, 8), *FRONT)},
    "Grab": {"hit": body(r(-4, 2, 0, .1, -.12), w(0, 4), w(0, -18), *COLLAR)},
    "Throw": {       # from over his head, on his back, all of him flat
        "hit": go(r(4, -76, 6, z=.0, y=1.9), w(0, -10), w(0, -16), UP2, OUT2, L(-6, 12, 0, 40, -30), L(16, 12, 0, 56, -30)),
        "reel": go(r(10, -84, 14, z=.35, y=1.1), w(2, 10), w(2, 8), OUT2, UP2, L(40, 20, 0, 30, -20), L(62, 16, 0, 50, -20))},
    "ThrowUp": {     # with everything he has: a star, over the roofs
        "hit": go(r(4, -14, 0, z=.1, y=.4), w(0, -14), w(0, -22), UP, UP, *STIFF),
        "reel": go(r(18, -40, 14, z=.2, y=1.0), w(4, -20), w(6, -24), L(140, 62, 0, 8), L(118, 70, 0, 8), L(-6, 46, 0, 14, -30), L(10, 44, 0, 10, -30))},
}

# What the one who holds him does with him before he lets him go: on his clock, from the hold (TAKES Grab) to where it leaves him
# (TAKES Throw `hit`); `round`: he is swung about the other one, once, as that one turns.
DIP = body(r(0, 10, 0, .7, -.15), w(0, 16), w(0, -12), HANG, HANG)
LED = {
    "Lion": {"Throw": {"wind": body(r(-2, 10, 0, .25, -.45), w(0, 16), w(0, -12), *COLLAR), "hold": body(r(-4, 24, 0, .3, -.7), w(0, 28), w(0, -10), *COLLAR)}, "ThrowUp": {"wind": body(r(4, 30, 4, .5, -.4), w(2, 28), w(0, 4), HANG, AHEAD)}},
    "Leaf": {"Throw": {"round": True, "wind": go(r(0, 16, -14, z=.1, y=.15), w(-6, 14), w(0, -10), COLLAR[0], OUT, *TRAIL), "hold": go(r(0, 26, -26, z=.15, y=.25), w(-10, 12), w(0, -14), OUT2, AHEAD2, L(-44, 10, 0, 16, -40), L(-26, 14, 0, 34, -40))},
             "ThrowUp": {"wind": body(r(0, 24, 0, .55, -.6), w(0, 22), w(0, -20), AHEAD2, AHEAD2)}},
    "Flashstep": {"ThrowUp": {"wind": DIP}},
    "Mirage": {"ThrowUp": {"wind": go(r(0, 0, 0, z=-.1, y=.25), w(0, 4), w(0, -30), *THROAT, *PINNED_LEGS)}},
    "GentleFist": {"Throw": {"wind": body(r(-4, 6, 0, .3, -.1), w(0, 10), w(0, -8), OUT, OUT)}, "ThrowUp": {"wind": DIP}},
    "Sand": {"Throw": {"wind": go(r(10, 10, 10, z=-.3, y=.5), w(4, 8), w(6, 0), *PINNED, L(3, 2, 0, 16, -35), L(3, 2, 0, 24, -35))}, "ThrowUp": {"wind": go(r(0, 4, 0, y=.1), w(0, 8), w(0, 0), *PINNED, L(20, 4, 0, 40, -30), L(28, 4, 0, 52, -30))}},
    "Copycat": {"ThrowUp": {"wind": DIP}},
    "Legion": {"Throw": {"wind": body(r(0, 4, 0, .1, -.35), w(0, 12), w(0, 4), LOW_L, LOW_R), "hold": go(r(0, -88, 0, z=-2.6, y=3.5), w(0, -12), w(0, -18), L(70, 66, 0, 30), L(54, 74, 0, 26), L(-16, 12, 0, 50, -20), L(8, 12, 0, 66, -20))},
               "ThrowUp": {"wind": DIP}},
}
KEPT = {
    "Lion": {"Heavy": ("above", 3, 0), "LionKick": ("under", 3, 0), "Sweep": ("shin", 2, 0), "VaultKick": ("left", 2, -1), "KneeStrike": ("belly", 2, 0), "DashAttack": ("belly", 3, 0), "FlyingKick": ("chest", 3, 0)},
    "Leaf": {"Heavy": ("belly", 3, 0), "LeafRising": ("under", 3, 0), "LeafHurricane": ("shin", 2, 0), "LeafWhirlwind": ("left", 3, -1), "KneeStrike": ("chest", 2, 0), "DashAttack": ("chest", 2, 0), "FlyingKick": ("chest", 3, 0)},
    "Flashstep": {"Heavy": ("left", 3, -1), "Launcher": ("under", 3, 0), "Sweep": ("shin", 2, 0), "AngleStep": ("ribs_l", 2, -1), "KneeStrike": ("belly", 2, 0), "DashAttack": ("ribs_l", 2, -1)},
    "Mirage": {"Heavy": ("above", 3, 0), "Launcher": ("under", 2, 0), "Sweep": ("shin", 1, 0), "FeintStep": ("right", 2, 1), "CounterPalm": ("chest", 2, 0), "DashAttack": ("chest", 1, 0)},
    "GentleFist": {"Heavy": ("chest", 3, 0), "Launcher": ("under", 3, 0), "Sweep": ("shin", 1, 0), "CircleStep": ("ribs_l", 2, -1), "DashAttack": ("chest", 1, 0)},
    "Sand": {"SandHand": ("above", 3, 0), "SandPillar": ("under", 3, 0), "SandLowWave": ("shin", 2, 0), "SandGlide": ("right", 2, 1), "SandFist": ("chest", 3, 0), "DashAttack": ("chest", 2, 0)},
    "Copycat": {"Heavy": ("above", 3, 0), "Launcher": ("under", 2, 0), "Sweep": ("shin", 2, 0), "FeintStep": ("left", 2, -1), "KneeStrike": ("belly", 2, 0), "DashAttack": ("chest", 3, 0)},
    "Legion": {"Heavy": ("left", 3, -1), "UzumakiKick": ("under", 3, 0), "Tackle": ("belly", 3, 0), "MirrorClone": ("face", 2, 0), "Headbutt": ("face", 3, 0), "DashAttack": ("left", 3, -1), "HeadDive": ("belly", 3, 0)},
}
