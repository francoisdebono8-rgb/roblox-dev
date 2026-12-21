"""What a foot stands on in the plan's village: the tops of the solids over a point.
  python3 plan01_tops.py x,z [x,z ...]"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plan01 as P
import plan01_village as V

W = []


def world():
    """Every solid in the village's frame: (model, kind, matrix, half sizes)."""
    if W:
        return W
    from mathutils import Matrix, Vector
    cache = {}
    for (m, x, y, z, yaw, s, tag) in V.layout():
        if m not in cache:
            cache[m] = P.build(m).solids
        sc = s if isinstance(s, tuple) else (s, s, s)
        U = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Y")
        for q in cache[m]:
            k, cx, cy, cz, sx, sy, sz = q[:7]
            turn = q[7] if len(q) > 7 else 0
            L = Matrix.Translation((cx * sc[0], cy * sc[1], cz * sc[2]))
            if k == "R":
                L = L @ Matrix.Rotation(math.radians(turn), 4, "X")
            else:
                L = L @ Matrix.Rotation(math.radians(turn), 4, "Y")
                if k == "L":
                    L = L @ Matrix.Rotation(math.radians(q[8]), 4, "X")
            quarter = k in "BW" and int(turn % 360 / 90 + .5) % 2 == 1
            hx, hz = (sx * (sc[2] if quarter else sc[0]) / 2, sz * (sc[0] if quarter else sc[2]) / 2)
            M = U @ L
            W.append((m, k, M.inverted(), M, (hx, sy * sc[1] / 2, hz)))
    return W


def at(px, pz):
    """The heights a foot can stand at over (px, pz)."""
    from mathutils import Vector
    out = [(0.0, "ground")]
    for (m, k, I, M, h) in world():
        c = M.translation
        if (c.x - px) ** 2 + (c.z - pz) ** 2 > (h[0] + h[1] + h[2]) ** 2:
            continue
        o, d = I @ Vector((px, 400, pz)), I.to_3x3() @ Vector((0, -1, 0))
        if k == "W":                                         # the slope: from (-y, -z) to (+y, +z)
            if abs(o.x) <= h[0] and abs(o.z) <= h[2]:
                out.append((c.y - h[1] + 2 * h[1] * (o.z / h[2] + 1) / 2, m))
            continue
        lo, hi = -1e9, 1e9
        for e in range(3):
            if abs(d[e]) < 1e-9:
                if abs(o[e]) > h[e]:
                    lo, hi = 1, 0
            else:
                a, b = (-h[e] - o[e]) / d[e], (h[e] - o[e]) / d[e]
                lo, hi = max(lo, min(a, b)), min(hi, max(a, b))
        if lo <= hi:
            out.append((400 - lo, m))
    return sorted(out)


if __name__ == "__main__":
    for a in sys.argv[1:]:
        x, z = (float(q) for q in a.split(","))
        print("%7.1f %7.1f  " % (x, z), "  ".join("%.1f(%s)" % q for q in at(x, z)[-4:]))
