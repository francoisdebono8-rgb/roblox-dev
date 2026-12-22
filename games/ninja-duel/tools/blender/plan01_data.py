"""François's plan of the village (Konoha_Plan.pdf, 21/12/2026 23 h 33: « Konoha + plan de jeu
01 »), read from the drawing's own vectors: every number below is the plan's, to the stud.

FINAL studs, relative to HubMap.Origin: x east, z south, y up. North is -z. The companion
files the plan names (VillageV1.rbxmx, Lots.csv, Duels.csv) were not sent: heights the
plan does not give are chosen in plan01_lots.py / plan01_places.py.
"""
GROUND = (-565, -510, 565, 421)            # x0 z0 x1 z1: 1130 x 931, its centre (0, -2, -2444.5) in the world

# the 31 lots: centre x, z, width (x), depth (z), the roof's colour
LOTS = {
    "M01": (-61, -76, 40, 58, "bleu"), "M02": (67, -78, 56, 70, "rouge"), "M03": (-76, -6, 46, 44, "brun"),
    "M04": (82, -6, 62, 40, "vert"), "M05": (139, -262, 38, 86, "bleu"), "M06": (129, -159, 52, 66, "rouge"),
    "M07": (134, -56, 36, 64, "brun"), "M08": (196, -16, 56, 70, "vert"), "M09": (438, -18, 72, 76, "bleu"),
    "M10": (537, -247, 34, 94, "rouge"), "M11": (538, -116, 36, 82, "brun"), "M12": (-135, 198, 66, 68, "vert"),
    "M13": (-132, 274, 66, 62, "bleu"), "M14": (-156, 362, 76, 84, "rouge"), "M15": (133, 196, 50, 58, "brun"),
    "M16": (132, 338, 68, 56, "vert"), "M17": (-246, 202, 70, 82, "bleu"), "M18": (-224, 344, 52, 80, "rouge"),
    "M19": (-372, 199, 68, 74, "brun"), "M20": (-465, 208, 82, 80, "vert"), "M21": (-495, 348, 72, 72, "bleu"),
    "M22": (-387, 362, 86, 94, "rouge"), "M23": (-545, -244, 32, 82, "brun"), "M24": (-545, -100, 32, 68, "vert"),
    "M25": (-404, -408, 116, 54, "bleu"), "M26": (-256, -415, 88, 72, "rouge"), "M27": (216, -415, 74, 64, "brun"),
    "M28": (342, -410, 102, 60, "vert"), "M29": (468, -419, 78, 82, "bleu"), "M30": (513, 218, 58, 86, "rouge"),
    "M31": (521, 339, 64, 90, "brun"),
}

# the six duels: centre x, y, z, the circle's diameter, the axis of the two starts and how far each is
DUELS = {
    "Hospital": (-320, 60, -200, 180, "x", 22), "Academy": (316, 0, -184, 152, "x", 18), "Arena": (322, 0, 264, 180, "x", 24),
    "Street": (0, 0, 278, 134, "z", 20), "Plaza": (0, 0, 100, 120, "x", 18), "Market": (-310, 0, 100, 88, "x", 14),
}

# the landmarks' footprints: centre x, z, width, depth
HOSPITAL = (-320, -200, 320, 240)          # its roof at +60, the parapet 2 thick
# The plan drew two ramps of 24 x 120 up to the roof. François, 22/12, 0 h 54: « pas de rampe on est des
# ninjas ». At their two places, in front of the same two openings of the parapet: a wall run up in one
# breath (RUNS, their lanes kept free on the ground) and beside it a row of posts to hop up (POSTS).
RUNS = (-448, -192)
RUN_LANES = ((-448, -20, 28, 120), (-192, -20, 28, 120))
POST_H = (7.0, 14.4, 21.8, 29.2, 36.6, 44.0, 51.4)
POSTS = tuple((k, -320 + s * (105 if k % 2 == 0 else 93), 40 - 17 * k) for s in (-1, 1) for k in range(7))
TANKS = ((-448, -286, 32, 32), (-192, -286, 32, 32))
COUNCIL = (0, -219, 172, 140)
COUNCIL_TOP = (0, -219, 106, 88)
SCHOOL = (316, -300, 288, 64)              # its roof at +32
DOJOS = ((188, -176, 48, 176), (444, -176, 48, 176))      # roofs at +21
POLES = ((232, -244), (232, -122), (400, -244), (400, -122))     # 6 x 6, out of the circle
ARENA_FLOOR = (322, 264, 208, 208)
ARENA_TOWERS = ((196, 168), (196, 390), (448, 168), (448, 390))  # 36 x 36, up to +34
GATE_TOWERS = ((-90, 406), (90, 406))      # 26 x 28
GATE_BEAM = (0, 406, 206, 24)
CREST = ((-490, -485, 120, 38), (-342, -480, 176, 38), (-181, -481, 116, 38), (0, -445, 216, 124), (156, -482, 76, 38), (286, -480, 148, 38), (468, -490, 186, 38))

# the open ground (streets, squares): x0 z0 x1 z1
STREETS = {
    "NorthRoad": (-522, -368, 520, -336), "WestRoad": (-522, -352, -496, 52), "CouncilRoad": (-143, -336, -107, 52),
    "EastRoad": (488, -308, 520, 52), "Academy": (240, -268, 392, 52), "HospitalCourt": (-480, -80, -160, 52),
    "CouncilWay": (-35, -118, 35, 24), "Plaza": (-102, 24, 102, 176), "CrossStreet": (-550, 52, 550, 148),
    "GardenWay": (-327, 148, -293, 396), "GardenLane": (-531, 267, -177, 297), "Avenue": (-76, 176, 76, 420),
    "ArenaNorth": (298, 148, 346, 160), "ArenaFloor": (218, 160, 426, 368), "ArenaWest": (78, 247, 218, 281),
}
# the 21 trees
TREES = ((-535, 171), (-448, 327), (-272, 381), (-191, 241), (-400, 9), (-317, -42), (-236, 9), (-108, -403), (118, -394), (242, 16), (388, 16),
         (490, 22), (546, 15), (510, 144), (510, 401), (-483, -380), (-100, -130), (94, -131), (-550, 373), (-348, -41), (-292, -41))


def stands():
    """The arena's stands: (x, z, w, d, top) each step 8 deep, 4 high; eight blocks of 78, the 48-stud ways between."""
    out = []
    for k in range(4):
        top = 4 * (k + 1)
        for x in (259, 385):
            out.append((x, 156 - 8 * k, 78, 8, top))
            out.append((x, 372 + 8 * k, 78, 8, top))
        for z in (201, 327):
            out.append((214 - 8 * k, z, 8, 78, top))
            out.append((430 + 8 * k, z, 8, 78, top))
    return out

STONES = (-72, -45, 45, 72)          # the champions' four standing stones on the crest's terrace (x, from its middle)
