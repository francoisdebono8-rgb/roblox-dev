#!/usr/bin/env python3
"""Tests de la planche d'un quartier (OUTILLEUR, 20/12, DEC-061) : les angles
au sol d'abord, puis ceux des toits ; l'avant à gauche et l'après à droite,
angle par angle ; une colonne d'après qui attend le kit quand il n'y a pas
encore de captures ; les noms d'angles lus dans la réponse de
NDDistrictBoard.list(). Sans Studio : des captures fabriquées.

    python3 tools/quartiers/test_planche_quartier.py
"""
import json
import os
import re
import sys
import tempfile
import unittest

try:
    from PIL import Image
except ImportError:
    print("PlancheQuartier: SKIP (pip install pillow)")
    sys.exit(0)

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import planche_quartier as Q  # noqa: E402

IDS = ["toit_enfilade", "sol_enfilade_a", "sol_facades", "toit_plongee"]


def shoot(folder, district, ids, shade):
    for n, aid in enumerate(ids):
        Image.new("RGB", (1920, 1080), (shade, 30 + 40 * n, 255 - shade)).save(
            os.path.join(folder, f"{district}_{aid}.jpg"), quality=95)


class District(unittest.TestCase):
    def test_ground_then_roofs(self):
        self.assertEqual(Q.order(set(IDS), []), ["sol_enfilade_a", "sol_facades", "toit_enfilade", "toit_plongee"])
        self.assertEqual(Q.order({"a", "b"}, ["b", "a", "c"]), ["b", "a"])

    def test_before_left_after_right(self):
        with tempfile.TemporaryDirectory() as before, tempfile.TemporaryDirectory() as after:
            shoot(before, "BackAlley", IDS, 40)
            shoot(after, "BackAlley", IDS, 220)
            shoot(before, "Ichiraku", ["sol_face"], 120)  # another district: not on this board
            sheet, ids = Q.build(before, after, "BackAlley", "2026-12-20")
        self.assertEqual(ids, ["sol_enfilade_a", "sol_facades", "toit_enfilade", "toit_plongee"])
        cw, ch = Q.CELL
        head, label_h = 110, 44
        for r, aid in enumerate(ids):
            n = IDS.index(aid)
            y = head + label_h + r * (ch + Q.GAP) + ch // 2
            left = sheet.getpixel((Q.LEFT + cw // 2, y))
            right = sheet.getpixel((Q.LEFT + cw + Q.GAP + cw // 2, y))
            self.assertLess(abs(left[0] - 40), 12, aid)
            self.assertLess(abs(right[0] - 220), 12, aid)
            self.assertLess(abs(left[1] - (30 + 40 * n)), 12, aid)

    def test_the_after_column_waits_for_the_kit(self):
        with tempfile.TemporaryDirectory() as before:
            shoot(before, "Ichiraku", ["sol_face", "toit_haut"], 60)
            sheet, ids = Q.build(before, None, "Ichiraku")
        cw, ch = Q.CELL
        px = sheet.getpixel((Q.LEFT + cw + Q.GAP + 6, 110 + 44 + 6))
        self.assertEqual(px, Q.EMPTY)

    def test_the_names_of_the_angles(self):
        with tempfile.TemporaryDirectory() as before:
            shoot(before, "BackAlley", ["sol_enfilade_a"], 60)
            with open(os.path.join(before, "angles.json"), "w", encoding="utf-8") as f:
                json.dump([{"id": "BackAlley", "state": "figé", "angles": [
                    {"id": "sol_enfilade_a", "label": "au sol, l'enfilade de la ruelle", "kind": "sol"}]}], f)
            names, listed = Q.labels([before], "BackAlley")
        self.assertEqual(listed, ["sol_enfilade_a"])
        self.assertEqual(names["sol_enfilade_a"][2], "figé")

    def test_no_capture_is_an_error(self):
        with tempfile.TemporaryDirectory() as before:
            with self.assertRaises(ValueError):
                Q.build(before, None, "BackAlley")

    def test_the_client_proposes_ground_and_roof_angles_for_both_districts(self):
        with open(os.path.join(HERE, "planche_quartier.luau"), encoding="utf-8") as f:
            src = f.read()
        self.assertIn('{id="BackAlley"', src)
        self.assertIn('{id="Ichiraku"', src)
        kinds = re.findall(r'add\("(\w+)",', src)
        self.assertTrue(any(k.startswith("sol") for k in kinds) and any(k.startswith("toit") for k in kinds))
        self.assertIn("Board.FROZEN=", src, "the angles are frozen once looked at in Studio")


if __name__ == "__main__":
    unittest.main(verbosity=1)
