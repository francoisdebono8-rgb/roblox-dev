#!/usr/bin/env python3
"""Tests de l'envoi en série (OUTILLEUR, 21/12, DEC-062 / DEC-063), sans Studio ni envoi :
le nom des fichiers, le plan et ses étapes, le registre qui empêche un second envoi du
même fichier, les appels prêts pour open_cloud_invoke, l'écriture des numéros dans des
copies de LayeredWear et de DistrictKit, et les chiffres de l'Accessory (ils redonnent
celles faites à la main par l'ANIMATEUR le 20/12).

    python3 tools/envoi/test_envoi.py
"""
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import envoi as E  # noqa: E402
import rbxm as R  # noqa: E402

FIXTURE = os.path.join(HERE, "essais", "SeriesJacket_Test_Accessory.rbxm")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def write(path, data=b"x" * 64):
    with open(path, "wb") as f:
        f.write(data)


class Batch(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.dir = os.path.join(self.tmp, "lot1")
        os.makedirs(self.dir)
        self.reg = os.path.join(self.tmp, "registre.json")
        write(os.path.join(self.dir, "TopTunicNavy__GeninTunic__Shirt.fbx"), b"tunic")
        shutil.copy(FIXTURE, os.path.join(self.dir, "SetSeriesHero__SeriesJacket__Jacket.rbxm"))
        write(os.path.join(self.dir, "kit__WallA.fbx"), b"wall")
        write(os.path.join(self.dir, "notes.txt"), b"ignored")

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_names(self):
        self.assertEqual(E.guess("TopTunicNavy__GeninTunic__Shirt.fbx")["sorte"], "vetement")
        self.assertEqual(E.guess("SetSeriesHero__SeriesJacket__Jacket.rbxm")["sorte"], "accessoire")
        self.assertEqual(E.guess("kit__WallA.glb")["nom"], "WallA")
        self.assertIsNone(E.guess("SeriesJacket.fbx"))

    def test_plan_and_steps(self):
        p = E.plan(self.dir, registre={})
        self.assertEqual(set(p["fichiers"]), {"TopTunicNavy__GeninTunic__Shirt.fbx", "SetSeriesHero__SeriesJacket__Jacket.rbxm", "kit__WallA.fbx"})
        s = {f: r["suite"] for f, r in p["fichiers"].items()}
        self.assertTrue(s["TopTunicNavy__GeninTunic__Shirt.fbx"].startswith("envoyer le FBX"))
        self.assertTrue(s["SetSeriesHero__SeriesJacket__Jacket.rbxm"].startswith("envoyer le .rbxm"))
        self.assertTrue(s["kit__WallA.fbx"].startswith("envoyer le FBX"))
        calls = E.calls(p)
        self.assertEqual(len(calls), 3)
        for c in calls:
            body = json.loads(c["body"])
            self.assertEqual(body["request"]["assetType"], "Model")
            self.assertEqual(body["request"]["creationContext"]["creator"]["userId"], E.CREATEUR)
            self.assertEqual(c["endpoint"], "/assets/v1/assets")
            self.assertEqual(c["scopes"], ["asset:read", "asset:write"])
            self.assertTrue(os.path.isabs(c["files"][0]["path"]))

    def test_errors(self):
        write(os.path.join(self.dir, "Top__Bad__Cape.fbx"), b"bad")
        write(os.path.join(self.dir, "Top__Broken__Shirt.rbxm"), b"not a model")
        shutil.copy(FIXTURE, os.path.join(self.dir, "Top__Jacket__Shirt.rbxm"))
        p = E.plan(self.dir, registre={})
        self.assertIn("type", p["fichiers"]["Top__Bad__Cape.fbx"]["suite"])
        # read before sending: a broken file, or a jacket called a shirt, never goes
        self.assertIn("contrôle : illisible", p["fichiers"]["Top__Broken__Shirt.rbxm"]["suite"])
        self.assertIn("AccessoryType Jacket, attendu Shirt", p["fichiers"]["Top__Jacket__Shirt.rbxm"]["suite"])
        self.assertNotIn("Top__Broken__Shirt.rbxm", [c["fichier"] for c in E.calls(p)])

    def test_a_garment_goes_through_its_steps_and_is_never_sent_twice(self):
        f = "TopTunicNavy__GeninTunic__Shirt.fbx"
        E.plan(self.dir, registre={})
        rec = E.note(self.dir, f, "111", "source", registre_path=self.reg)
        self.assertTrue(rec["suite"].startswith("Studio"))
        acc = os.path.join(self.dir, "GeninTunic_Accessory.rbxm")
        write(acc, b"not an rbxm")
        with self.assertRaises(SystemExit):  # a broken export never goes on
            E.lu(self.dir, f, json.dumps({"ok": True}), accessoire=acc)
        shutil.copy(FIXTURE, acc)
        # (the fixture is a Jacket: the tunic's check asks for a Shirt)
        p = E.load(os.path.join(self.dir, "plan.json"), None)
        p["fichiers"][f]["entree"]["type"] = "Jacket"
        E.save(os.path.join(self.dir, "plan.json"), p)
        rec = E.lu(self.dir, f, json.dumps({"ok": True, "attachment": "BodyFrontAttachment"}), accessoire=acc)
        self.assertTrue(rec["suite"].startswith("envoyer l'Accessory"))
        calls = [c for c in E.calls(E.load(os.path.join(self.dir, "plan.json"), None)) if c["fichier"] == f]
        self.assertEqual(calls[0]["files"][0]["path"], os.path.abspath(acc))
        self.assertEqual(calls[0]["etape"], "final")
        rec = E.note(self.dir, f, "rbxassetid://222", "final", registre_path=self.reg)
        self.assertEqual(rec["suite"], "fait")
        reg = json.loads(read(self.reg))
        self.assertEqual(sorted(v["assetId"] for v in reg.values()), ["111", "222"])
        # a new plan (same files) from the registry alone: nothing to send again
        os.remove(os.path.join(self.dir, "plan.json"))
        p = E.plan(self.dir, registre=reg)
        self.assertEqual(p["fichiers"][f]["source"]["assetId"], "111")
        self.assertNotIn(f, [c["fichier"] for c in E.calls(p) if c["etape"] == "source"])

    def test_write_numbers(self):
        wear = os.path.join(self.tmp, "LayeredWear.luau")
        kit = os.path.join(self.tmp, "DistrictKit.luau")
        shutil.copy(E.WEAR, wear)
        shutil.copy(E.KIT, kit)
        E.plan(self.dir, registre={})
        E.note(self.dir, "SetSeriesHero__SeriesJacket__Jacket.rbxm", "333", "final", registre_path=self.reg)
        E.note(self.dir, "kit__WallA.fbx", "444", "source", registre_path=self.reg)
        E.lu(self.dir, "kit__WallA.fbx", {"ok": True, "mesh": "rbxassetid://555", "texture": "rbxassetid://556"})
        for _ in range(2):  # twice: the same result, no second entry, no second note
            done, waiting = E.ecrire(self.dir, wear_path=wear, kit_path=kit, today="21/12")
        self.assertEqual(sorted(done), ["SetSeriesHero", "WallA"])
        self.assertEqual(waiting, ["TopTunicNavy__GeninTunic__Shirt.fbx"])
        w = read(wear)
        self.assertEqual(w.count("SetSeriesHero={"), 1)
        self.assertEqual(w.count("lot lot1"), 1)
        self.assertIn('{name="SeriesJacket",type="Jacket",asset="rbxassetid://333"}', w)
        self.assertIn("the CM series avatar's outfit", w, "the comments above stay")
        k = read(kit)
        self.assertEqual(k.count("WallA={"), 1)
        self.assertIn('WallA={mesh="rbxassetid://555",texture="rbxassetid://556",solid="mesh"},', k)
        self.assertTrue(re.search(r"DistrictKit\.Pieces=\{\n.*WallA=.*\n\}", k, re.S))

    def test_replacing_an_article_keeps_its_comments(self):
        wear = os.path.join(self.tmp, "LayeredWear.luau")
        shutil.copy(E.WEAR, wear)
        src = read(wear)
        entry = '\tSetSeriesHero={\n\t\t{name="SeriesPants",type="Pants",asset="rbxassetid://9"},\n\t},\n'
        out = E.write_entry(src, "LayeredWear.Items", "SetSeriesHero", entry, "-- (21/12, envoi en série, lot x)")
        self.assertIn("the CM series avatar's outfit", out)
        self.assertIn("rbxassetid://9", out)
        self.assertNotIn("100166345117757", out)
        self.assertEqual(out.count("SetSeriesHero={"), 1)

    def test_studio_code(self):
        f = "TopTunicNavy__GeninTunic__Shirt.fbx"
        E.plan(self.dir, registre={})
        code = E.studio(self.dir, f, "game.Workspace.GeninTunic")
        self.assertIn("NDEnvoi.garment(\"game.Workspace.GeninTunic\",spec)", code)
        self.assertIn('type="Shirt"', code)
        self.assertTrue(code.rstrip().endswith("JSONEncode(r)"))
        self.assertNotIn("return NDEnvoi", code)


class ReadingAnAccessory(unittest.TestCase):
    def test_the_exported_accessory_passes(self):
        errs, info = R.controle(FIXTURE, "Jacket")
        self.assertEqual(errs, [])
        self.assertEqual(info["attaches"], ["BodyFrontAttachment"])
        self.assertEqual(info["ordre"], 6)

    def test_a_wrong_type_or_a_broken_file_is_stopped(self):
        errs, _ = R.controle(FIXTURE, "Pants")
        self.assertTrue(any("AccessoryType" in e for e in errs))
        with tempfile.TemporaryDirectory() as tmp:
            bad = os.path.join(tmp, "x.rbxm")
            write(bad, b"garbage")
            errs, _ = R.controle(bad)
            self.assertTrue(errs and errs[0].startswith("illisible"))
            write(bad, b"<roblox!" + bytes(24))
            errs, _ = R.controle(bad)
            self.assertTrue(errs, "no Accessory in it")

    def test_lz4(self):
        # token 0x30: 3 literals then a match of 0+4 at offset 3; the last literal-only sequence
        block = bytes([0x30]) + b"abc" + bytes([0x03, 0x00]) + bytes([0x10]) + b"!"
        self.assertEqual(R.lz4_block(block, 3 + 4 + 1), b"abcabca!")


class Combos(unittest.TestCase):
    def test_a_combination_waits_for_its_articles(self):
        with tempfile.TemporaryDirectory() as tmp:
            combos = os.path.join(tmp, "c.json")
            with open(combos, "w", encoding="utf-8") as f:
                json.dump({"combinaisons": [
                    {"nom": "a", "articles": ["SetSeriesHero"], "vetements": [{"name": "V", "type": "Jacket", "asset": "rbxassetid://1", "order": 7}]},
                    {"nom": "b", "articles": ["SetSeriesHero", "NotYet"]}]}, f)
            out = E.combinaisons(combos_path=combos)
        self.assertTrue(out[0]["prete"])
        self.assertEqual(out[0]["appel"], '_G.NDOutfitBodies.board({name="a",items={"SetSeriesHero"},'
                                          'garments={{name="V",type="Jacket",asset="rbxassetid://1",order=7}}})')
        self.assertEqual(out[1]["manque"], ["NotYet"])

    def test_the_combinations_file(self):
        out = E.combinaisons()
        self.assertGreaterEqual(len(out), 2)
        self.assertTrue(any(c["prete"] for c in out), "the tuning combinations run today")


class Template(unittest.TestCase):
    """The Accessory's numbers give back the ANIMATEUR's (out_v14/*_Accessory.rbxm, 20/12)."""

    def consts(self):
        src = read(E.STUDIO)
        v = lambda s: tuple(float(x) for x in s.split(","))  # noqa: E731
        ref = v(re.search(r"NDEnvoi\.REF=Vector3\.new\(([^)]*)\)", src).group(1))
        tpl = {k: v(x) for k, x in re.findall(r"(\w+Attachment)=Vector3\.new\(([^)]*)\)", src)}
        return ref, tpl

    def place(self, ref_origin, attach):
        ref, tpl = self.consts()
        h = tuple(r - o for r, o in zip(ref, ref_origin))
        return h, tuple(a - b for a, b in zip(tpl[attach], h))

    def close(self, a, b):
        for x, y in zip(a, b):
            self.assertAlmostEqual(x, y, delta=0.0006)

    def test_the_jacket(self):
        h, a = self.place((0, -0.97, -0.0296), "BodyFrontAttachment")
        self.close(h, (0, 0.7267, -0.0644))
        self.close(a, (0, 0.3283, -0.3208))

    def test_the_trousers(self):
        h, a = self.place((-0.0059, 1.1524, -0.0083), "WaistFrontAttachment")
        self.close(h, (0.0059, -1.3956, -0.0857))
        self.close(a, (-0.0059, 1.6103, -0.2963))

    def test_every_layered_type_has_its_attachment(self):
        src = read(E.STUDIO)
        attach = dict(re.findall(r"(\w+)=\"(\w+Attachment)\"", src.split("NDEnvoi.ATTACH=")[1].split("}")[0]))
        self.assertEqual(set(attach), E.LAYERED)
        _ref, tpl = self.consts()
        for a in attach.values():
            self.assertIn(a, tpl)


if __name__ == "__main__":
    unittest.main(verbosity=1)
