"""How each of the eight gets up from the floor (tools/blender/p14_rise.py puts it at the server's time, Config.Wake).

    RISE[kit] = [(when, pose), ...]      when: 0 (lying on his back, his feet towards the other one) to 1 (his stance)

Until then the eight got up alike: flat on the floor, and four images later on their feet. These are ordinary ways of getting up,
from the wrestling mat, the gymnasium, the dance floor and the morning; whose is whose follows docs/characters/FICHES_MOUVEMENT.md.
The height is not written: whatever is lowest rests on the floor (`air`: but for that part of the way, that high above it).
"""
from p9_poses import FOLD_L, FOLD_R, POCKET, ROBE, limb
from p12_poses import G

RISE = {
    # one hand on the floor behind him, a leg pulled under: his eyes have not left you, and his other fist is up already
    "Lion": [(.3, G((-34, -46, 0, 0, .6), (-10, 12), (30, 30), limb(52, 16, 0, 70), limb(74, 8, 0, 104), limb(-58, 34, 0, 8), limb(86, 14, 0, 70))),
             (.62, G((-44, 2, 0, 0, .3), (-12, 10), (48, 0), limb(-8, 14, 0, 104), limb(86, 8, 0, 92), limb(-26, 30, 0, 6), limb(78, 10, 0, 84))),
             (.84, G((-30, 16, 0, 0, .0), (-8, 10), (32, -14), limb(24, 10, 0, 70), limb(48, 8, 0, 74), limb(10, 26, 0, 60), limb(70, 12, 0, 92)))],
    # the knees over his face, the hands by his ears; and the legs throw him onto his feet
    "Leaf": [(.26, G((0, -112, 0, 0, .7), (0, 16), (0, 16), limb(118, 6, 0, 70), limb(118, 6, 0, 70), limb(122, 24, 0, 96), limb(122, 24, 0, 96))),
             (.52, G((0, -62, 0, 0, .5), (0, -14), (0, -6), limb(16, 8, 0, 16), limb(16, 8, 0, 16), limb(104, 34, 0, 40), limb(104, 34, 0, 40))),
             (.78, G((0, 10, 0, 0, .1), (0, 18), (0, -10), limb(66, 12, 0, 104), limb(66, 12, 0, 104), limb(48, 30, 0, 30), limb(48, 30, 0, 30)))],
    # backwards over one shoulder, small, and he is crouched where he was lying, a hand on the floor
    "Flashstep": [(.24, G((0, -128, 14, 0, .8), (0, 30), (0, 34), limb(116, 4, 0, 96), limb(122, 4, 0, 60), limb(60, 60, 0, 20), limb(40, 16, 0, 90))),
                  (.5, G((0, -226, 10, 0, .7), (0, 34), (0, 40), limb(118, 6, 0, 124), limb(112, 6, 0, 124), limb(110, 30, 0, 70), limb(70, 14, 0, 110))),
                  (.76, G((-20, -326, 0, 0, .3), (-6, 22), (22, -20), limb(60, 12, 0, 118), limb(96, 10, 0, 112), limb(70, 16, 0, 8), limb(-30, 40, 0, 40)))],
    # he sits up as one does in the morning, a knee, and he is standing: the left hand never leaves the robe
    "Mirage": [(.36, G((-10, -12, 0, 0, .6), (0, 14), (10, 0), limb(76, 8, 0, 112), limb(62, 8, 0, 62), limb(8, 14, 0, 16), ROBE)),
               (.7, G((-16, 6, 0, 0, .25), (-4, 6), (18, -4), limb(82, 6, 0, 94), limb(-6, 6, 0, 104), limb(30, 14, 0, 40), ROBE))],
    # a hand on the floor, the legs go round him low, and he comes up out of the turn, both palms open
    "GentleFist": [(.28, G((-84, -38, 0, 0, .6), (-10, 10), (30, 10), limb(70, 36, 0, 10), limb(80, 10, 0, 112), limb(-50, 40, 0, 6), limb(50, 30, 0, 40))),
                   (.6, G((-226, 10, 0, 0, .3), (-10, 14), (40, -10), limb(56, 62, 0, 4), limb(74, 6, 0, 128), limb(30, 70, 0, 6), limb(40, 20, 0, 10))),
                   (.84, G((-330, 8, 0, 0, .1), (-4, 6), (14, -8), limb(40, 22, 0, 62), limb(46, 14, 0, 84), limb(60, 44, 0, 24), limb(56, 40, 0, 24)))],
    # his arms fold, and the floor lifts him whole, like a plank
    "Sand": [(.4, G((0, -76, 0, 0, .7), (0, 0), (0, 8), limb(2, 4, 0, 4), limb(2, 4, 0, 4), FOLD_R, FOLD_L)),
             (.72, G((0, -36, 0, 0, .45), (0, 0), (0, 14), limb(0, 4, 0, 2), limb(0, 4, 0, 2), FOLD_R, FOLD_L)),
             (.92, G((0, -4, 0, 0, .05), (0, 0), (0, 4), limb(0, 4, 0, 2), limb(0, 4, 0, 2), FOLD_R, FOLD_L))],
    # on one elbow; a knee; and he pushes on it to stand, his right hand still in its pocket
    "Copycat": [(.34, G((26, -46, 14, 0, .6), (8, 14), (-26, 28), limb(66, 10, 0, 100), limb(30, 10, 0, 40), POCKET, limb(-50, 30, 0, 74))),
                (.7, G((14, 18, 0, 0, .25), (6, 16), (-16, -16), limb(-4, 8, 0, 100), limb(84, 8, 0, 90), POCKET, limb(62, 6, 0, 34)))],
    # over onto his hands, then everything at once: he is up before he is ready to be
    "Legion": [(.24, G((0, -30, 0, 0, .6), (0, 26), (0, 14), limb(84, 30, 0, 84), limb(84, 30, 0, 84), limb(40, 50, 0, 20), limb(40, 50, 0, 20))),
               (.52, G((0, 58, 0, 0, .3), (0, 20), (0, -44), limb(96, 26, 0, 118), limb(70, 26, 0, 110), limb(98, 24, 0, 8), limb(98, 24, 0, 8))),
               (.8, G((8, -6, 0, 0, -.1), (4, -12), (-8, 10), limb(4, 22, 0, 24), limb(10, 22, 0, 24), limb(70, 66, 0, 40), limb(80, 66, 0, 40)))],
}
AIR = {"Leaf": (.42, .74, .55), "Legion": (.68, .92, .35)}      # off the floor: from, to (of the way), how high
