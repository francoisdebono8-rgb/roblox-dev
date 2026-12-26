"""What touch.luau needs of a recorded fight (tools/syphodev/fight_rows.luau): the points that strike, image by image, and the
boxes of the body they go to.      python3 lab/outils-tiers/essais-dev/touch_export.py DIR FIGHT.json ..."""
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "tools", "blender"))
import syph_author as SA  # noqa: E402

SZ = SA.RIG["sizes"]
TIP = {**{p: [(0, -SZ[p][1] / 2, 0), (0, 0, 0)] for p in ("RightHand", "LeftHand")},
       **{p: [(0, 0, -SZ[p][2] / 2), (0, -SZ[p][1] / 2, SZ[p][2] * .3), (0, 0, 0)] for p in ("RightFoot", "LeftFoot")},
       **{p: [(0, SZ[p][1] / 2, -SZ[p][2] / 2), (0, -SZ[p][1] * .3, -SZ[p][2] / 2)] for p in ("RightLowerLeg", "LeftLowerLeg")},
       **{p: [(0, SZ[p][1] / 2, 0), (0, -SZ[p][1] * .3, 0)] for p in ("RightLowerArm", "LeftLowerArm")},
       "Head": [(0, .1, -SZ["Head"][2] / 2)]}


def body(o):
    """part -> (its axes, its centre), from the root and the joints of one image."""
    r = np.array(o["root"], float); out = {"HumanoidRootPart": (r[3:].reshape(3, 3), r[:3])}
    for j in SA.ORDER:
        key = SA.KEYS[j["name"]] if SA.KEYS[j["name"]] in o["joints"] else j["name"]
        m = np.array(o["joints"].get(key, [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]), float)
        R0, p0 = out[j["part0"]]; R1 = R0 @ m[3:].reshape(3, 3)
        out[j["part1"]] = (R1, p0 + R0 @ (np.array(j["c0"]["pos"], float) + m[:3]) - R1 @ np.array(j["c1"]["pos"], float))
    return out


def main(where, files):
    os.makedirs(where, exist_ok=True); names = ["%s.%d" % (p, i) for p in TIP for i in range(len(TIP[p]))]
    for f in files:
        d = json.load(open(f)); name = os.path.basename(f)[:-5]
        out = {"file": name, "kit": d["kit"], "hits": d["hits"], "names": names, "parts": list(SZ), "sizes": [list(map(float, SZ[p])) for p in SZ], "frames": []}
        for fr in d["frames"]:
            a, b = body(fr["a"]), body(fr["b"])
            out["frames"].append({"p": [np.round(a[p][0] @ np.array(t, float) + a[p][1], 3).tolist() for p in TIP for t in TIP[p]],
                                  "b": [np.round(np.r_[b[q][1], b[q][0].reshape(9)], 4).tolist() for q in SZ]})
        json.dump(out, open(os.path.join(where, name + ".json"), "w"))
    print(len(files), "recordings")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
