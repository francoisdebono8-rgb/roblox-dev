#!/usr/bin/env python3
"""Tests of the imported models' board (no Studio): python3 tools/quartiers/test_planche_imports.py"""
import json
import os
import re
import sys
import tempfile
import unittest

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import planche_imports as P  # noqa: E402

STATE = {
    "state": "prêt",
    "giant": {"index": 6, "height": 98.1, "radius": 10.7, "foot": [35.1, 0, -1877.4]},
    "candidates": [
        {"name": "BigJungleTree", "label": "« Big jungle tree »", "role": "habiller les géants", "ok": True,
         "size": [40, 52, 38], "parts": 25, "meshes": 25, "textures": 25, "thrown": 0, "thrownClasses": {}},
        {"name": "LowPolyTree", "label": "« Low Poly Tree »", "role": "les arbres courants", "ok": True,
         "kit": "asset 7999757737: Requester does not have permission for Asset.", "via": "inséré en Édition (GetObjects)",
         "size": [12, 20, 12], "parts": 2, "meshes": 2, "textures": 0, "thrown": 3, "thrownClasses": {"Script": 1, "Sound": 2}},
        {"name": "GenericRoots", "label": "« GenericRoots »", "role": "les racines", "ok": False,
         "why": "asset 18180239804: User is not authorized to access Asset"},
    ],
    "views": [
        {"id": "chemin", "label": "depuis le chemin", "eye": [0, 6, 0], "at": [1, 6, 0], "fov": 60},
        {"id": "pres_BigJungleTree", "label": "de près : jungle", "eye": [0, 6, 0], "at": [1, 6, 0], "fov": 50},
        {"id": "pres_LowPolyTree", "label": "de près : low poly", "eye": [0, 6, 0], "at": [1, 6, 0], "fov": 50},
    ],
}


def read(path):
    with Image.open(path) as img:
        img.load()
        return img.copy()


class Facts(unittest.TestCase):
    def test_a_loaded_model_says_its_size_in_bodies_and_what_was_thrown(self):
        line = P.facts(STATE["candidates"][1])
        self.assertIn("12 × 20 × 12 studs", line)
        self.assertIn("haut de 3.1 corps", line)
        self.assertIn("jeté à l'import : 3 (Script ×1, Sound ×2)", line)
        self.assertIn("rien de jeté", P.facts(STATE["candidates"][0]))

    def test_a_model_the_game_cannot_load_says_so_first(self):
        line = P.facts(STATE["candidates"][1])
        self.assertTrue(line.startswith("le jeu ne le charge pas (asset 7999757737: Requester does not have permission"))
        self.assertIn("vu ici : inséré en Édition", line)
        self.assertNotIn("le jeu ne le charge pas", P.facts(STATE["candidates"][0]))

    def test_a_refused_model_says_why(self):
        self.assertTrue(P.facts(STATE["candidates"][2]).startswith("NON CHARGÉ : asset 18180239804"))

    def test_close_ups_come_first(self):
        ids = [v["id"] for v in P.ordered(STATE["views"])]
        self.assertEqual(ids, ["pres_BigJungleTree", "pres_LowPolyTree", "chemin"])


class Board(unittest.TestCase):
    def test_the_board_has_every_view_and_a_grey_cell_for_a_missing_one(self):
        with tempfile.TemporaryDirectory() as tmp:
            with open(os.path.join(tmp, "etat.json"), "w", encoding="utf-8") as f:
                json.dump(STATE, f)
            Image.new("RGB", (1280, 720), (30, 120, 40)).save(os.path.join(tmp, "chemin.jpg"))
            Image.new("RGB", (1280, 720), (90, 60, 30)).save(os.path.join(tmp, "pres_BigJungleTree.jpg"))
            out = P.main([tmp, "--sortie", tmp, "--date", "2026-12-21", "--commit", "abc1234"])
            self.assertTrue(re.search(r"imports_geant6_2026-12-21\.jpg$", out))
            img = read(out)
            self.assertEqual(img.width, P.CELL[0] * 2 + P.GAP * 3)
            # two rows of views under the facts
            self.assertGreater(img.height, 2 * P.CELL[1])
            # the first view (the jungle close-up) is brown, the third (the path) green, the second missing (grey)
            px = img.load()
            head = img.height - 2 * (P.CELL[1] + 40 + P.GAP) - P.GAP
            y = head + 34 + P.CELL[1] // 2
            r, g, b = px[P.GAP + P.CELL[0] // 2, y]
            self.assertGreater(r, g)
            r2, g2, b2 = px[P.GAP + P.CELL[0] + P.GAP + P.CELL[0] // 2, y]
            self.assertTrue(abs(r2 - P.EMPTY[0]) < 12 and abs(g2 - P.EMPTY[1]) < 12)
            y3 = y + P.CELL[1] + 40 + P.GAP
            r3, g3, b3 = px[P.GAP + P.CELL[0] // 2, y3]
            self.assertGreater(g3, r3)


if __name__ == "__main__":
    unittest.main()
