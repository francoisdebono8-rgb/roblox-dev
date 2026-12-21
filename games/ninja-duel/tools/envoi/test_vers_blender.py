#!/usr/bin/env python3
"""Tests of the Studio -> Blender extraction (no Studio, no Blender): python3 tools/envoi/test_vers_blender.py"""
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import vers_blender as V  # noqa: E402

FIXTURE = os.path.join(HERE, "essais", "extraction_essai.rbxm")
IDENTITY = [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]


def volume(v, f):
    """Signed volume of a closed mesh: positive when its faces point outward."""
    total = 0.0
    for face in f:
        a = v[face[0]]
        for i in range(1, len(face) - 1):
            b, c = v[face[i]], v[face[i + 1]]
            total += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
                      + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return total


class Shapes(unittest.TestCase):
    def test_every_shape_is_closed_and_points_outward(self):
        for shape, expected in (("Block", 4 * 2 * 6), ("Wedge", 4 * 2 * 6 / 2), ("Cylinder", None), ("Ball", None)):
            part = {"shape": shape, "size": [4, 2, 6], "cf": IDENTITY}
            v, f, _, _ = V.geometry(part)
            vol = volume(v, f)
            self.assertGreater(vol, 0, shape)
            if expected:
                self.assertAlmostEqual(vol, expected, places=6, msg=shape)
            # still outward once in Blender's frame (a rotation, not a mirror)
            bv, bf, _, _ = V.world(part)
            self.assertAlmostEqual(volume(bv, bf), vol, places=6, msg=shape)

    def test_the_wedge_slopes_down_to_the_front(self):
        v, _, _, _ = V.geometry({"shape": "Wedge", "size": [2, 2, 2], "cf": IDENTITY})
        top = [p for p in v if p[1] > 0]
        self.assertTrue(all(p[2] > 0 for p in top), "the high edge is at the back (+z)")

    def test_a_refused_mesh_is_a_box_of_its_size(self):
        v, f, uvs, refused = V.geometry({"class": "MeshPart", "refused": "no permission", "size": [3, 4, 5], "cf": IDENTITY})
        self.assertTrue(refused)
        self.assertAlmostEqual(volume(v, f), 60)


class Placing(unittest.TestCase):
    def test_roblox_to_blender(self):
        self.assertEqual(V.to_blender((1, 2, 3)), (-1, 3, 2))

    def test_a_part_turned_and_moved(self):
        # turned 90 degrees about y: its +x goes to -z
        cf = [10, 0, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0]
        self.assertEqual(V.place(cf, (1, 0, 0)), (10, 0, -1))

    def test_a_mesh_is_brought_to_its_part_size(self):
        part = {"class": "MeshPart", "size": [4, 2, 2], "cf": IDENTITY,
                "mesh": {"v": [-1, -1, -1, 1, 1, 1, 1, -1, 1], "f": [0, 1, 2], "uv": [0, 0, 1, 1, 1, 0], "native": [2, 2, 2]}}
        v, f, uvs, refused = V.geometry(part)
        self.assertFalse(refused)
        self.assertEqual(v[0], (-2, -1, -1))
        self.assertEqual(v[1], (2, 1, 1))
        self.assertEqual(f, [(0, 1, 2)])
        self.assertEqual(uvs[0], (0, 1), "v is flipped (Roblox counts it from the top)")


class Reading(unittest.TestCase):
    def test_the_rbxm_written_by_studio(self):
        # four parts made in Studio and exported by export_rbxm (21/12)
        data = V.extractions(FIXTURE)
        self.assertEqual(list(data), ["Essai"])
        parts = data["Essai"]["parts"]
        self.assertEqual([p.get("shape") for p in parts], ["Block", "Ball", "Cylinder", "Wedge"])
        self.assertEqual(parts[0]["size"], [4, 1, 2])
        self.assertEqual(data["Essai"]["source"], "test OUTILLEUR")


if __name__ == "__main__":
    unittest.main()
