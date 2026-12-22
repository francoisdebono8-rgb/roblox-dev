"""The village's second plan (DEV, 22/12, for the DESIGN's request « le nouveau plan de données ») : data only.

Ours: no map of an existing work was traced or moved about. The idea comes from the game itself: a village
built like the stands of its own stadium. The stadium stands in the middle of the ground; round it a canal,
then three terraces in half a moon, each 16 studs higher: from the streets above and from the roofs one looks down on
the fights. The stadium is sunk 16 studs, its stands level with the ground, so that the whole half moon is
seen from the gate (seen in Studio on 22/12: at ground level its back hid the village). The hospital and the academy hold the two sides of the gate. Its working name is « le village de
la Porte », from the emblem François chose; the names of the places are ours too.

Kept from what was asked: the scale (1800 studs from side to side, 43 s at a run), no ramp (DEC-066: walls run
up, ledges of 8 studs hopped), human houses (plan 01's thirty-one, used again), three waves, every house placed
by a written rule and nothing drawn at random (the DESIGN's recipe).

FINAL studs from HubMap.Origin: x east, z south, y up; the gate stays where the forest's path arrives.
A direction is an angle from north, clockwise, seen from the stadium F.

  python3 plan02_data.py check        what overlaps, what cannot be reached, how long it takes
  python3 plan02_data.py board OUT    the board (SVG, and PNG with rsvg-convert)
  python3 plan02_data.py lua OUT      the places, for a look in Studio with plan 01's models
"""
import json, math, os, sys

NAME = "Le village de la Porte"
F = (0.0, 40.0)                                  # the stadium's middle
HALF = 900                                       # from the stadium to the village's wall
SOUTH = 421                                      # the wall's south face (the gate's line, plan 01's)
GATE = (0, 406)
STEP = 16                                        # a terrace over the one below: two ledges of 8
SPOKES = (-72, -36, 0, 36, 72)                   # the five ways up from the stadium
SPOKE_W = 44
ENDS = 86                                        # the half moon's rows stop at this angle

CANAL = (236, 268)
QUAY = (268, 302)
# the four rows of houses: the radius of their fronts (they look at the stadium), how deep they may be, their ground
ROWS = {"A": (302, 72, 0), "B": (428, 72, 16), "C": (544, 60, 32), "D": (642, 94, 32)}
STREETS = {"Q": ("Le quai", 268, 302, 0), "H": ("La rue haute", 382, 426, 16), "T": ("La rue des toits", 508, 542, 32), "J": ("La rue des jardins", 606, 640, 32)}
WALLS = ((378, 0, 16), (504, 16, 32), (742, 32, 48))      # radius, foot, top: run up, or two ledges at each way
TERRACE = (746, 840, 48)

# plan 01's houses, used again: width along the front, depth, which way the front looks as modelled, what it is
MODELS = {
    "M01": (58, 40, "E"), "M02": (70, 56, "W"), "M03": (46, 44, "S"), "M04": (62, 40, "S"), "M05": (86, 38, "W"), "M06": (66, 52, "W"), "M07": (36, 64, "S"),
    "M08": (56, 70, "S"), "M09": (76, 72, "W"), "M10": (94, 34, "W"), "M11": (82, 36, "W"), "M12": (66, 68, "N"), "M13": (62, 66, "E"), "M14": (84, 76, "E"),
    "M15": (58, 50, "W"), "M16": (56, 68, "W"), "M17": (70, 82, "N"), "M18": (52, 80, "N"), "M19": (68, 74, "N"), "M20": (82, 80, "N"), "M21": (72, 72, "N"),
    "M22": (86, 94, "N"), "M23": (82, 32, "E"), "M24": (68, 32, "E"), "M25": (116, 54, "S"), "M26": (88, 72, "S"), "M27": (74, 64, "S"), "M28": (102, 60, "S"),
    "M29": (78, 82, "S"), "M30": (86, 58, "W"), "M31": (90, 64, "W"),
}
# the DESIGN's five kinds, and which of the houses above can stand for each until the ANIMATEUR draws his own
KINDS = {
    "T1": ("Maison à citerne", ("M06", "M01", "M02", "M08", "M16")),
    "T2": ("Tour d'angle", ("M07", "M03", "M27", "M01")),
    "T3": ("Maison-boutique", ("M12", "M15", "M04", "M13", "M03")),
    "T4": ("Maison à cour", ("M17", "M21", "M18", "M20", "M29", "M26")),
    "T5": ("Long logis", ("M11", "M23", "M05", "M24", "M10", "M25")),
}
# the rule of each row: by a way up, an angle tower; else the row's own kinds in turn, always the same list
RULE = {"A": ("T3", "T3", "T1"), "B": ("T1", "T3", "T1"), "C": ("T5", "T1", "T5"), "D": ("T4", "T4", "T4")}
GAP = 12                                         # the alley between two houses: jumped from roof to roof

# the big places: name, model of plan 01 it can start from, centre, turn, size, ground, wave
BIG = (
    ("Le stade", "Arena", (0, 40), 0, (292, 262), -16, 1), ("La grande porte", "Gate", (0, 406), 0, (206, 28), 0, 1),
    ("L'hôpital", "Hospital", (-570, 262), 180, (320, 240), 0, 2), ("L'académie", "School", (570, 262), 180, (304, 270), 0, 2),
)
UP = (                                           # on the last terrace: name, model, angle, radius, size (along, deep), wave
    ("Les quatre pierres", "Crest4", 0, 832, (216, 124), 3), ("La salle du conseil", "Council", -36, 822, (172, 140), 3), ("Le beffroi", "BellTower", 36, 792, (40, 40), 3),
)


def at(angle, r):
    a = math.radians(angle)
    return F[0] + r * math.sin(a), F[1] - r * math.cos(a)


def turn(angle, front):
    """The model's yaw so that its front looks at the stadium from this angle."""
    return {"S": -angle, "N": 180 - angle, "E": -90 - angle, "W": 90 - angle}[front] % 360


def kind_of(row, side_of_spoke, k):
    return "T2" if side_of_spoke and row in ("A", "B") else RULE[row][k % len(RULE[row])]


def rows():
    """Every house of the half moon: (id, row, kind, model, angle, x, y, z, yaw, along, deep)."""
    out = []
    for row, (rf, deep, y) in ROWS.items():
        spans = []
        half = SPOKE_W / 2 + 2
        edges = [-ENDS] + [s for s in SPOKES for _ in (0, 1)] + [ENDS]
        for i in range(0, len(edges), 2):
            a0, a1 = edges[i], edges[i + 1]
            pad0 = math.degrees(math.asin(half / rf)) if i else 0
            pad1 = math.degrees(math.asin(half / rf)) if i + 2 < len(edges) else 0
            spans.append((a0 + pad0, a1 - pad1))
        n = 0
        wide = lambda m, first: math.degrees(2 * math.atan((MODELS[m][0] / 2 + (0 if first else GAP / 2)) / rf))
        times = {}
        for (a0, a1) in spans:
            # the row's kinds in turn; of the houses each allows, those that fill the street best (then the
            # least used so far, then the list's order): no hole, not the same house all along, never a draw
            room, best = a1 - a0, [None]

            def fill(k, left, got):
                key = round(left + .55 * sum(times.get(m, 0) + [q[1] for q in got].count(m) - 1 for _, m, _ in got) - .01 * len(got), 3)
                if got and left < math.degrees(46 / rf) and (best[0] is None or key < best[0][0]):
                    best[0] = (key, list(got))
                if len(got) >= 7:
                    return
                kd = kind_of(row, not got, k)
                for m in KINDS[kd][1]:
                    w = wide(m, not got)
                    if MODELS[m][1] <= deep and w <= left:
                        got.append((kd, m, w)); fill(k + 1, left - w, got); got.pop()

            fill(0, room, [])
            chosen = best[0][1]
            for _, m, _ in chosen:
                times[m] = times.get(m, 0) + 1
            spare = (room - sum(c[2] for c in chosen)) / max(1, len(chosen) - 1)
            a = a0
            for kd, m, w in chosen:
                mid = a + w / 2
                along, dp, front = MODELS[m]
                x, z = at(mid, rf + dp / 2)
                n += 1
                out.append(("%s%02d" % (row, n), row, kd, m, mid, x, y, z, turn(mid, front), along, dp))
                a += w + spare
    return out


def low():
    """The houses of the ground by the gate: the avenue's two, and the gardens' six."""
    out = [("P01", "P", "T4", "M14", None, -34 - 38, 0, 342, 0, 84, 76), ("P02", "P", "T1", "M31", None, 34 + 32, 0, 341, 0, 90, 64)]
    x = -122
    for i, m in enumerate(("M21", "M20", "M22")):
        w, d, f = MODELS[m]
        out.append(("G%02d" % (i + 1), "G", "T4", m, None, x - w / 2, 0, 292 + d / 2, 0, w, d)); x -= w + GAP
    x = 112
    for i, m in enumerate(("M17", "M12", "M19")):
        w, d, f = MODELS[m]
        out.append(("G%02d" % (i + 4), "G", "T4" if m != "M12" else "T3", m, None, x + w / 2, 0, 292 + d / 2, 0, w, d)); x += w + GAP
    return out


def duels():
    """Where a 1v1 is fought: (name, x, y, z, radius, start). Close ones, in the street, and three wide ones."""
    out = [("Le stade", 0, -16, 40, 90, 24), ("La place de la porte", 0, 0, 330, 28, 12)]
    names = {-72: "Le carrefour des Tisserands", -36: "Le carrefour du Conseil", 0: "Le carrefour des Lanternes", 36: "Le carrefour du Beffroi", 72: "Le carrefour des Potiers"}
    for s in SPOKES:
        x, z = at(s, 404)
        out.append((names[s], x, 16, z, 22, 11))
    for s, n in ((-36, "Le perron du Conseil"), (36, "Le perron du Beffroi")):
        x, z = at(s, 623)
        out.append((n, x, 32, z, 20, 10))
    x, z = at(0, 252)
    out.append(("Le pont du stade", x, 3, z, 20, 10))
    out.append(("Le toit de l'hôpital", -570, 60, 262, 70, 20))
    out.append(("La cour de l'académie", 570, 0, 250, 60, 16))
    return out


def rect(x, z, yaw_deg, w, d):
    a = math.radians(yaw_deg)
    ux, uz = (math.cos(a), -math.sin(a)), (math.sin(a), math.cos(a))
    return [(x + sx * w / 2 * ux[0] + sz * d / 2 * uz[0], z + sx * w / 2 * ux[1] + sz * d / 2 * uz[1]) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def footprint(h):
    """The house's rectangle on the ground (its front toward the stadium, or as modelled by the gate)."""
    _, row, _, m, ang, x, y, z, yaw, along, deep = h
    if ang is None:
        w, d = (along, deep) if MODELS[m][2] in "NS" else (deep, along)
        return rect(x, z, yaw, w, d)
    return rect(x, z, -ang, along, deep)


def apart(p, q):
    """The gap between two convex outlines (negative: they overlap)."""
    best = -1e9
    for poly in (p, q):
        for i in range(len(poly)):
            (x0, z0), (x1, z1) = poly[i], poly[(i + 1) % len(poly)]
            n = (z1 - z0, x0 - x1); l = math.hypot(*n); n = (n[0] / l, n[1] / l)
            a = [v[0] * n[0] + v[1] * n[1] for v in p]; b = [v[0] * n[0] + v[1] * n[1] for v in q]
            best = max(best, min(b) - max(a), min(a) - max(b))
    return best


def houses():
    return rows() + low()


def check():
    H, bad = houses(), []
    P = [(h[0], footprint(h)) for h in H]
    for n, (x, z), yaw, (w, d) in [(b[0], b[2], b[3], b[4]) for b in BIG]:
        P.append((n, rect(x, z, yaw, w, d)))
    for n, m, ang, r, (w, d), wave in UP:
        x, z = at(ang, r)
        P.append((n, rect(x, z, -ang, w, d)))
    for i in range(len(P)):
        for j in range(i + 1, len(P)):
            g = apart(P[i][1], P[j][1])
            if g < 3:
                bad.append("%s / %s: %.1f" % (P[i][0], P[j][0], g))
    for name, x, y, z, r, s in duels():
        for n, poly in P:
            if n == name or (name, n) in ((("Le toit de l'hôpital", "L'hôpital")), ("La cour de l'académie", "L'académie"), ("Le stade", "Le stade")):
                continue
            near = min(math.hypot(px - x, pz - z) for px, pz in [(a[0] + (b[0] - a[0]) * t / 12, a[1] + (b[1] - a[1]) * t / 12) for a, b in zip(poly, poly[1:] + poly[:1]) for t in range(13)])
            if near < r - .5:
                bad.append("duel %s in %s (%.0f of %d)" % (name, n, near, r))
    # the roofs' way: along a row and from a row to the next, what has to be leapt
    by = {}
    for h in rows():
        by.setdefault(h[1], []).append(h)
    along = {r: max(apart(footprint(a), footprint(b)) for a, b in zip(l, l[1:])) for r, l in by.items()}
    up = {}
    for a, b in (("A", "B"), ("B", "C"), ("C", "D")):
        up[a + b] = max(min(apart(footprint(h), footprint(k)) for k in by[b]) for h in by[a])
    kinds = {}
    for h in H:
        kinds[h[2]] = kinds.get(h[2], 0) + 1
    run = 42.0
    print("houses", len(H), {r: len(l) for r, l in by.items()}, kinds)
    print("widest gap along a row (a leap carries 69):", {k: round(v) for k, v in along.items()}, " from a row to the next:", {k: round(v) for k, v in up.items()})
    print("run: gate -> stadium %.0f s, gate -> the four stones %.0f s, side to side %.0f s" % ((GATE[1] - 40 - 100) / run, (GATE[1] - at(0, 780)[1]) / run, 2 * HALF / run))
    print("duels", len(duels()), "| bad:", bad or "none")
    return not bad


COL = {"T1": "#C98F5A", "T2": "#B5543C", "T3": "#D9A441", "T4": "#7C9B6A", "T5": "#8C7A9E"}
INK, PAPER, SEAL = "#1E1A17", "#F2E9D8", "#B3261E"


def arc(r0, r1, a0, a1, fill, extra=""):
    (x0, z0), (x1, z1), (x2, z2), (x3, z3) = at(a0, r0), at(a1, r0), at(a1, r1), at(a0, r1)
    big = 1 if abs(a1 - a0) > 180 else 0
    return '<path d="M%.1f %.1f A%.1f %.1f 0 %d 1 %.1f %.1f L%.1f %.1f A%.1f %.1f 0 %d 0 %.1f %.1f Z" fill="%s" %s/>' % (x0, z0, r0, r0, big, x1, z1, x2, z2, r1, r1, big, x3, z3, fill, extra)


def board(out):
    W, Hh = 2000, 2330
    o = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1000 -1150 %d %d" width="%d" height="%d" font-family="Inter Display,Inter,sans-serif">' % (W, Hh, W, Hh)]
    o.append('<rect x="-1000" y="-1150" width="%d" height="%d" fill="%s"/>' % (W, Hh, PAPER))
    o.append('<text x="-920" y="-1062" font-size="64" font-weight="900" fill="%s">LE VILLAGE DE LA PORTE</text>' % INK)
    o.append('<text x="-920" y="-1010" font-size="31" font-weight="600" fill="#5A4A3A">Un village en gradins autour du stade. Plan à nous, pas encore dans le jeu.</text>')
    # the land: the wood outside, the half moon and the ground by the gate
    o.append('<path d="M-960 %d L-960 40 A960 960 0 0 1 960 40 L960 %d Z" fill="#A9BC8C"/>' % (SOUTH + 40, SOUTH + 40))
    o.append('<path d="M-900 %d L-900 40 A900 900 0 0 1 900 40 L900 %d Z" fill="#DCCBA4" stroke="%s" stroke-width="9"/>' % (SOUTH, SOUTH, INK))
    tiers = ((382, 504, "#E9D9B4"), (508, 742, "#F0E3C4"), (746, 895, "#F6ECD4"))
    for r0, r1, c in tiers:
        o.append(arc(r0, r1, -90, 90, c))
    for r, y0, y1 in WALLS:
        o.append(arc(r, r + 5, -90, 90, "#7A6A58"))
    o.append(arc(CANAL[0], CANAL[1], -100, 100, "#7FB4C4"))
    o.append('<circle cx="0" cy="40" r="230" fill="#E4D2A8"/>')
    for s in SPOKES:
        x0, z0 = at(s, 205); x1, z1 = at(s, 744)
        o.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="#CDB583" stroke-width="%d"/>' % (x0, z0, x1, z1, SPOKE_W))
        (bx, bz), (cx, cz) = at(s, CANAL[0] - 4), at(s, CANAL[1] + 4)
        o.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="#8A5A3A" stroke-width="%d"/>' % (bx, bz, cx, cz, SPOKE_W))
    for k in range(-84, 85, 6):
        if min(abs(k - q) for q in (0, -36, 36)) > 9:
            tx, tz = at(k, 806 + 26 * ((k // 6) % 3 - 1))
            o.append('<circle cx="%.1f" cy="%.1f" r="17" fill="#8FAE74" stroke="#5E7A48" stroke-width="2.5"/>' % (tx, tz))
    o.append('<rect x="-30" y="230" width="60" height="190" fill="#CDB583"/>')
    o.append('<rect x="-880" y="66" width="560" height="46" fill="#CDB583"/><rect x="320" y="66" width="560" height="46" fill="#CDB583"/>')
    for h in houses():
        p = footprint(h)
        o.append('<polygon points="%s" fill="%s" stroke="%s" stroke-width="2.5"/>' % (" ".join("%.1f,%.1f" % q for q in p), COL[h[2]], INK))
    num = 0
    labels = []
    for n, m, (x, z), yaw, (w, d), y, wave in BIG:
        num += 1
        if n == "Le stade":
            o.append('<rect x="%.0f" y="%.0f" width="%d" height="%d" rx="16" fill="#C65A3A" stroke="%s" stroke-width="4"/><circle cx="0" cy="40" r="90" fill="#EFD9A0" stroke="%s" stroke-width="3"/>' % (x - w / 2, z - d / 2, w, d, INK, INK))
        else:
            o.append('<polygon points="%s" fill="#4F6D7A" stroke="%s" stroke-width="4"/>' % (" ".join("%.1f,%.1f" % q for q in rect(x, z, yaw, w, d)), INK))
        labels.append((num, n, x, z if n != "La grande porte" else z + 4, wave))
    for n, m, ang, r, (w, d), wave in UP:
        num += 1
        x, z = at(ang, r)
        o.append('<polygon points="%s" fill="#4F6D7A" stroke="%s" stroke-width="4"/>' % (" ".join("%.1f,%.1f" % q for q in rect(x, z, -ang, w, d)), INK))
        labels.append((num, n, x, z, wave))
    for n, x, y, z, r, s in duels():
        o.append('<circle cx="%.1f" cy="%.1f" r="%d" fill="none" stroke="%s" stroke-width="5" stroke-dasharray="11 7"/>' % (x, z, r, SEAL))
    for k, n, x, z, wave in labels:
        o.append('<circle cx="%.1f" cy="%.1f" r="27" fill="%s" stroke="%s" stroke-width="4"/><text x="%.1f" y="%.1f" text-anchor="middle" font-size="34" font-weight="900" fill="%s">%d</text>' % (x, z, INK, PAPER, x, z + 12, PAPER, k))
    for t, ang, r in (("RUE HAUTE", -54, 404), ("RUE DES TOITS", 54, 525), ("RUE DES JARDINS", -18, 623), ("QUAI DU MARCHÉ", 54, 285)):
        x, z = at(ang, r)
        o.append('<text x="%.1f" y="%.1f" transform="rotate(%.1f %.1f %.1f)" text-anchor="middle" font-size="19" font-weight="800" letter-spacing="3" fill="%s">%s</text>' % (x, z + 7, ang, x, z, "#3A2F28", t))
    y = 520
    o.append('<text x="-920" y="%d" font-size="34" font-weight="900" fill="%s">LES LIEUX</text>' % (y, INK))
    for i, (k, n, *_r) in enumerate(labels):
        cx, cy = -920 + (i % 4) * 470, y + 54 + (i // 4) * 50
        o.append('<text x="%d" y="%d" font-size="31" font-weight="700" fill="%s"><tspan fill="%s" font-weight="900">%d</tspan>  %s</text>' % (cx, cy, "#3A2F28", SEAL, k, n))
    y += 172
    o.append('<text x="-920" y="%d" font-size="34" font-weight="900" fill="%s">LES MAISONS</text>' % (y, INK))
    kinds = {}
    for h in houses():
        kinds[h[2]] = kinds.get(h[2], 0) + 1
    for i, (k, (n, _)) in enumerate(KINDS.items()):
        cx, cy = -920 + (i % 3) * 620, y + 54 + (i // 3) * 50
        o.append('<rect x="%d" y="%d" width="30" height="30" fill="%s" stroke="%s" stroke-width="2.5"/><text x="%d" y="%d" font-size="31" font-weight="700" fill="#3A2F28">%s (%d)</text>' % (cx, cy - 26, COL[k], INK, cx + 44, cy, n, kinds.get(k, 0)))
    y += 172
    o.append('<text x="-920" y="%d" font-size="34" font-weight="900" fill="%s">COMMENT ON S\'Y BAT, COMMENT ON Y BOUGE</text>' % (y, INK))
    lines = ["Cercles rouges : %d duels. Dans les rues, des cercles serrés de 40 à 56 studs." % len(duels()),
             "Trois terrasses, 16 studs plus haut à chaque fois : on court au mur, jamais de rampe.",
             "Les 58 maisons des gradins se relient par les toits, en bonds de 60 studs au plus. Le canal se court.",
             "De la porte au stade : 6 s. De la porte aux quatre pierres : 27 s. D'un bout à l'autre : 43 s."]
    for i, t in enumerate(lines):
        o.append('<text x="-920" y="%d" font-size="30" font-weight="600" fill="#3A2F28">%s</text>' % (y + 52 + 44 * i, t))
    o.append('</svg>')
    os.makedirs(out, exist_ok=True)
    path = os.path.join(out, "plan02.svg")
    open(path, "w").write("\n".join(o))
    os.system('rsvg-convert -w 1600 "%s" -o "%s"' % (path, os.path.join(out, "plan02.png")))
    print("wrote", path)


def lua(out):
    """The places for a look in Studio: model, x, y, z, yaw."""
    L = ["%s,%.1f,%.1f,%.1f,%.1f" % (h[3], h[5], h[6], h[7], h[8]) for h in houses()]
    open(out, "w").write(";".join(L))
    print(len(L), "places,", os.path.getsize(out), "bytes")


if __name__ == "__main__":
    a = sys.argv[1:] or ["check"]
    if a[0] == "check":
        sys.exit(0 if check() else 1)
    globals()[a[0]](*a[1:])
