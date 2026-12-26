"""How each of the eight throws what he has in his hand: <kit>.Throw.<kind>, the upper body only (the legs go on walking or running,
Client/VelmoraMotionEngine). The release is at the server's time; the engine brings it there when a throw has another.

    lune run tools/syphodev/blow_times.luau TIMES.json
    python3 tools/blender/p15_throws.py OUT TIMES.json [--write] [--quick] [--quiet]                       (from games/ninja-duel)

Until then most of them turned right round with the arm, and what they threw left from a hand that pointed behind them. A thing is
thrown towards the other one: at the release the hand is on the line to him, and the chest is where it takes it there. Ordinary
throws: a stone skimmed, a dart, a ball, a card, a handful of dust.
"""
import copy
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import p8_flips as F  # noqa: E402
import p9_strings as S  # noqa: E402
import p11_air as AIR11  # noqa: E402
from p9_poses import FOLD_L, POCKET, ROBE, hand, held, limb  # noqa: E402
from p13_jutsu import swift  # noqa: E402

FPS = S.FPS
REL = .1                                          # the release, in the clips (each throw's own time: the engine scales the way to it)


def U(waist, neck, RA, LA=None):
    """The upper body over his stance: waist (turn, pitch, lean), neck, right arm, left arm (None: where his guard has it)."""
    n = ("turn", "pitch", "lean"); f = lambda v: dict(zip(n, tuple(v) + (0,) * (3 - len(v)))); d = {"Waist": f(waist), "Neck": f(neck), "RA": RA}
    return d if LA is None else dict(d, LA=LA)


# wind, go (the hand opens: the arm is still going), thru (straight), and how long he takes to be back
THROWS = {
    "Lion.Throw.Shuriken": (       # flat, off the edge of the hand, from his other shoulder; the arm stays on the line
        U((26, 4), (0, 0), held(-.4, .5, -1.05, 74, -22, -20, 114)),
        U((14, 6), (14, -3), hand(-.05, 1.5, -1.95, 84, -6, 0, 60), limb(10, 30, 0, 70)),
        U((-2, 9), (32, -5), hand(1.0, 1.5, -3.6, 92, 20, 0, 0), limb(-30, 34, 0, 50)), .3),
    "Mirage.Throw.Shuriken": (     # two fingers, from the wrist: nothing else of him moves
        U((12, 0), (0, 0), held(-.12, .7, -1.0, 80, -8, -20, 116)),
        U((13, 1), (0, -1), hand(.02, 1.6, -1.9, 88, 0, 0, 64)),
        U((13, 2), (0, -2), hand(.75, 1.6, -3.1, 92, 14, 0, 4)), .24),
    "Flashstep.Throw.Kunai": (     # from the hip, under the hand, before one has seen it
        U((4, 4), (2, -2), limb(6, 12, 0, 62)),
        U((20, 6), (-12, -4), hand(.2, .55, -1.9, 50, 6, 0, 40)),
        U((30, 6), (-20, -4), hand(1.0, 1.6, -3.4, 92, 14, 0, 0), limb(20, 28, 0, 80)), .26),
    "Flashstep.Throw.MarkedKunai": (  # a dart: by the ear, the elbow high, then straight at him
        U((-8, -2), (14, 0), held(.42, .86, -.8, 74, 34, 0, 130)),
        U((18, 6), (-12, -5), hand(.12, 1.95, -1.8, 100, 10, 0, 70)),
        U((36, 14), (-28, -12), hand(.9, 1.35, -3.6, 92, 14, 0, 0), limb(6, 32, 0, 60)), .3),
    "Flashstep.Throw.WindCut": (   # one cut, from his left hip up across: the blade goes where his arm stops
        U((22, 7), (0, -5), held(-.3, .12, -1.05, 54, -16, -10, 98)),
        U((14, 5), (6, -4), hand(-.05, 1.1, -1.95, 70, -6, 0, 50)),
        U((-8, -2), (26, 1), limb(116, 40, 0, 0), limb(-10, 34, 0, 60)), .3),
    "GentleFist.Throw.Kunai": (    # a round of the wrist at the belt, and the palm lets it go
        U((2, 2), (4, -2), held(.42, .1, -1.35, 46, 10, 0, 78)),
        U((16, 5), (-8, -3), hand(.1, .95, -1.95, 66, 6, 0, 50)),
        U((26, 7), (-16, -5), hand(.3, 1.35, -3.5, 88, 8, 0, 0)), .26),
    "Sand.Throw.Sand": (           # his arms are folded, one forearm opens: dust
        U((4, 0), (-2, 0), held(-.42, .3, -1.12, 62, -20, -10, 114)),
        U((2, 0), (0, 0), hand(.1, 1.3, -1.95, 78, 4, 0, 58)),
        U((-4, 0), (6, 0), hand(1.1, 1.35, -2.9, 84, 34, 0, 6)), .26),
    "Copycat.Throw.Kunai": (       # from the side, low, the way one skims a stone; the other hand stays where it is
        U((-10, 5, -5), (16, -3, 4), limb(34, 46, 0, 62), POCKET),
        U((10, 7, -6), (-4, -5, 4), hand(.5, .8, -1.9, 62, 20, 0, 36), POCKET),
        U((28, 8, -4), (-18, -6, 2), hand(1.2, 1.25, -3.5, 84, 14, 0, 0), POCKET), .28),
    "Legion.Throw.Kunai": (        # a ball, with all his back, and his head goes after it
        U((-14, -6), (20, 4), limb(112, 34, 0, 104)),
        U((18, 8), (-12, -6), hand(.15, 2.2, -1.7, 116, 12, 0, 60)),
        U((30, 26), (-22, -20), hand(1.2, .95, -3.5, 88, 18, 0, 0), limb(-10, 40, 0, 50)), .36),
}


def build(times):
    built = {}
    for name, (wind, go, thru, back) in THROWS.items():
        kit = name.split(".")[0]; base = S.stance(kit, times); P = AIR11.aimed({"wind": wind, "go": go, "thru": thru}, name, S.G[kit]); far = []

        def body_of(p):
            T, errs, spec = S.solved(S.over(S.G[kit], copy.deepcopy(p))); far.extend("%s %s %.2f short" % (name, l, e) for l, e in errs.items() if e > .15 and l in ("RA", "LA"))
            for j in ("Root",) + tuple(j for l in ("RL", "LL") for j in S.SA.LIMB[l][:3]):
                T[j] = base[0][j]                 # (his hips and his legs are the walk's)
            for j in S.SA.LIMB["LA"][:3] if "LA" not in p else ():
                T[j] = base[0][j]                 # (the other arm stays in his guard)
            T["_x"] = base[0]["_x"]; return T, base[1]
        W, O, B = (body_of(P[k]) for k in ("wind", "go", "thru")); end = REL + .06 + back
        keys = [(0.0,) + base, (REL * .4,) + W, (REL,) + O, (REL + .06,) + B, (REL + .06 + back * .3,) + B, (end,) + base, (end + .2,) + base]; body = S.moving(keys); n = int(round(end * FPS)); fr = [body(f / FPS) for f in range(n + 1)]; fast = swift(fr)
        built[name] = {"length": round(n / FPS, 4), "markers": {"release": REL, "aimed": 0.0}, "frames": fr}
        print("%-28s %.2f s; fastest %3.0f degrees at image %d (%s)%s" % (name, n / FPS, fast[0], fast[1], fast[2], "  <<<" if fast[0] > S.FAST + 8 else ""))
        for f in far:
            print("      ", f)
    return built


FILES = ("AuthoredJutsu52",)                      # listed in src/Client/AuthoredJutsu.luau
HEAD = "26/12: what each of them throws, towards the other one, tools/blender/p15_throws.py"


def main(argv):
    out, times = argv[0], json.load(open(argv[1])); os.makedirs(out, exist_ok=True); flags = argv[2:]; blend = os.path.join(out, "ninja_throws.blend"); built = build(times)
    for c in built.values():
        c["keys"] = [(i / FPS, T) for i, T in enumerate(c["frames"])]
    if "--quick" not in flags:
        F.to_blender(built, blend, "")
    clips = built if "--quick" in flags else F.from_blender(blend, "")
    if "--write" in flags:
        F.write(clips, FILES, "", HEAD, None)
    return clips


if __name__ == "__main__":
    main(sys.argv[1:])
