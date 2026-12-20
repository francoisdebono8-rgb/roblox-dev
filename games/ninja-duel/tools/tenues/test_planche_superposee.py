#!/usr/bin/env python3
"""Tests de la planche d'une tenue superposée (OUTILLEUR, 20/12, DEC-061) : la
planche lit les six corps et les trois vues dans les outils (outfit_bodies.luau,
planche_tenue.luau), met chaque capture dans sa case, garde le centre de la
capture à la proportion de la case, et laisse une case grise, avec la raison,
pour un corps retiré. Sans Studio : des captures fabriquées.

    python3 tools/tenues/test_planche_superposee.py
"""
import json
import os
import sys
import tempfile
import unittest

try:
    from PIL import Image
except ImportError:  # the board needs Pillow; a machine without it has no board to test
    print("PlancheSuperposee: SKIP (pip install pillow)")
    sys.exit(0)

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import planche_superposee as P  # noqa: E402

GAME = os.path.dirname(os.path.dirname(HERE))


def colour(i, j):
    return (40 + 30 * i, 60 + 60 * j, 200 - 25 * i)


class Board(unittest.TestCase):
    def test_the_six_bodies_the_dev_asked_for(self):
        bodies = P.board_bodies()
        self.assertEqual([k for k, _ in bodies], ["bloc", "bigbill", "femme", "garcon", "korblox", "francois"])
        with open(P.BODIES, encoding="utf-8") as f:
            src = f.read()
        for key, label in bodies:
            self.assertIn(f'{{key="{key}",label="{label}"', src, "each body of the board is one of Bodies.AVATARS")

    def test_the_three_views_and_the_kick(self):
        views, aspect, poses = P.board_views()
        self.assertEqual(views, ["face", "profil", "coup"])
        self.assertAlmostEqual(aspect, 0.75)
        self.assertIn("Lion.LionKick", poses["coup"])
        self.assertNotIn("face", poses, "face and profile at rest")

    def test_the_kick_clip_exists(self):
        found = False
        for name in os.listdir(os.path.join(GAME, "src", "Client")):
            if name.startswith("AuthoredClips") and name.endswith(".luau"):
                with open(os.path.join(GAME, "src", "Client", name), encoding="utf-8") as f:
                    if '["Lion.LionKick"]' in f.read():
                        found = True
        self.assertTrue(found)

    def test_the_catalog_garments_are_the_devs(self):
        with open(P.BODIES, encoding="utf-8") as f:
            src = f.read()
        self.assertIn('asset="rbxassetid://7192549218"', src)
        self.assertIn('asset="rbxassetid://9120251003"', src)
        self.assertIn("never filmed bare", src)

    def test_the_centre_keeps_the_cell(self):
        wide = Image.new("RGB", (1600, 900))
        c = P.centre(wide, 0.75)
        self.assertEqual(c.size, (675, 900))
        tall = Image.new("RGB", (540, 960))
        c = P.centre(tall, 0.75)
        self.assertEqual(c.size, (540, 720))

    def test_each_capture_goes_in_its_cell(self):
        bodies = P.board_bodies()
        views, aspect, poses = P.board_views()
        with tempfile.TemporaryDirectory() as tmp:
            for i, (key, _) in enumerate(bodies):
                for j, view in enumerate(views):
                    if key == "korblox":
                        continue  # a body taken away: no capture
                    img = Image.new("RGB", (1600, 900), (0, 0, 0))
                    # the centre of the capture carries the colour; the sides would be cut
                    img.paste(Image.new("RGB", (600, 900), colour(i, j)), (500, 0))
                    img.save(os.path.join(tmp, f"{key}_{view}.jpg"), quality=95)
            with open(os.path.join(tmp, "planche.json"), "w", encoding="utf-8") as f:
                json.dump({"board": {"bodies": {"bloc": {"worn": 2}},
                                     "missing": {"korblox": "1 vêtement(s) sur 2 posé(s) : corps retiré"}}}, f)
            sheet, absent = P.build(tmp, "catalogue", "2026-12-20", "ad310913")
        self.assertEqual(sorted(absent), ["korblox_coup", "korblox_face", "korblox_profil"])
        cell_w = round(P.CELL_H * aspect)
        self.assertEqual(sheet.size[0], P.LEFT + len(bodies) * (cell_w + P.GAP))
        head, label_h = 126, 44
        for i, (key, _) in enumerate(bodies):
            for j, view in enumerate(views):
                x = P.LEFT + i * (cell_w + P.GAP) + cell_w // 2
                y = head + label_h + j * (P.CELL_H + P.GAP) + P.CELL_H // 2
                px = sheet.getpixel((x, y))
                if key == "korblox":
                    self.assertTrue(all(abs(a - b) < 12 for a, b in zip(px, P.EMPTY)) or px[0] < 140,
                                    "a grey cell (or its text) for the body taken away")
                else:
                    want = colour(i, j)
                    self.assertTrue(all(abs(a - b) < 14 for a, b in zip(px, want)), (key, view, px, want))

    def test_a_combination_lists_its_layers_inner_first(self):
        garments = [{"name": "Cape", "type": "Jacket", "order": 7}, {"name": "Tunic", "type": "Shirt", "order": 3},
                    {"name": "Vest", "type": "Sweater", "order": 4, "ok": False}]
        with tempfile.TemporaryDirectory() as tmp:
            with open(os.path.join(tmp, "planche.json"), "w", encoding="utf-8") as f:
                json.dump({"board": {"garments": garments}}, f)
            _worn, _missing, ordered = P.notes(tmp)
        self.assertEqual(P.layers(ordered), "Tunic (Shirt, 3) · Vest (Sweater, 4) NON CHARGÉ · Cape (Jacket, 7)")

    def test_the_back_view(self):
        with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as out:
            Image.new("RGB", (800, 600), (90, 90, 90)).save(os.path.join(tmp, "bloc_dos.jpg"))
            self.assertEqual(P.main([tmp, "gourde", "--sortie", out, "--date", "2026-12-21", "--vues", "face,dos"]), 0)
            with Image.open(os.path.join(out, "gourde_2026-12-21.jpg")) as im:
                self.assertLess(im.size[1], 1200, "two rows")
        with open(P.CLIENT, encoding="utf-8") as f:
            self.assertIn("dos={dir=", f.read())

    def test_the_file_name(self):
        self.assertEqual(P.slug("Catalogue veste + pantalon"), "Catalogue_veste_pantalon")
        with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as out:
            Image.new("RGB", (800, 600), (90, 90, 90)).save(os.path.join(tmp, "bloc_face.jpg"))
            self.assertEqual(P.main([tmp, "catalogue", "--sortie", out, "--date", "2026-12-20"]), 0)
            self.assertTrue(os.path.exists(os.path.join(out, "catalogue_2026-12-20.jpg")))


if __name__ == "__main__":
    unittest.main(verbosity=1)
