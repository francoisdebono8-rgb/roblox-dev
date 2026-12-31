"""Verify built artifacts exclude debug/Motion Lab code from normal play."""
from pathlib import Path
import ast
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
# Studio-only modules that must never reach the normal place: the inspector,
# Codex's dev tools (F6 panel, setups, profiler, report, self-test) and its
# chakra lab (docs/tools/DEVTOOLS.md). build.py's DEBUG_SOURCES must list them.
INSPECTOR = {'DevHooks', 'CombatInspector', 'CombatDebug'}
DEV_TOOLS = {'DevTools', 'DevCommands', 'DevScenarios', 'DevProfiler', 'DevReport', 'DevQA', 'DevMetrics',
             'DevClient', 'DevVolumes', 'DevVisual', 'ChakraLab', 'ChakraDev', 'ChakraStudioView', 'ChakraStudioQA', 'DevRosterCheck', 'DevGateCheck', 'TutorialBot', 'TutorialProbe', 'Repro', 'DevChallengeFilm',
             # (19/12, audit du code B4: « il manque DevFlight et DevSceneFilm »)
             'DevFlight', 'DevSceneFilm'}
DEBUG_ONLY = INSPECTOR | DEV_TOOLS
# The filming place's tools (tools/capture/studio), in the capture place only.
CAPTURE_TOOLS = {'ClipKit', 'HiraishinKunai', 'ShotRunner', 'Sets', 'SetSnapshot', 'NDFactoryBoot', 'ClipAssist', 'ClipSight', 'NDReplay', 'NDDirector', 'ClipJudge'}
PROFILES = ('NinjaDuel.json', 'NinjaDuel-Debug.json', 'NinjaDuel-QA.json', 'NinjaDuel-Capture.json')
# Strings that only the debug-only modules contain (remote, GUI, Output and folder names).
MARKERS = ('NinjaDuelDevControl', 'NinjaDuelDevPanel', 'NinjaDuelDevMeasure', 'DevObservedVolume', '[NinjaDuelPerf]',
           '[NinjaDuelDevQA]', '[NinjaDuelChakraQA]', 'NinjaDuelChakraLab', 'NinjaDuelCombatDebug',
           'DevVisualPanel', '[NinjaDuelVisual]', 'ClipAssistPanel', '[NinjaDuelClip]')


def scripts(filename):
    result = {}
    for item in ET.parse(ROOT / 'dist' / filename).iter('Item'):
        if item.get('class') in ('Script', 'LocalScript', 'ModuleScript'):
            properties = item.find('Properties')
            name = properties.findtext("string[@name='Name']")
            # Both the client and server entry points are named Main.
            key = item.get('class') + ':' + name if name == 'Main' else name
            result[key] = properties.findtext("*[@name='Source']") or ''
    return result


def debug_sources():
    """build.py's DEBUG_SOURCES, read without running the build."""
    tree = ast.parse((ROOT / 'build.py').read_text(encoding='utf-8'))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == 'DEBUG_SOURCES' for t in node.targets):
            return ast.literal_eval(node.value)
    raise AssertionError('DEBUG_SOURCES not found in build.py')


class BuildIsolation(unittest.TestCase):
    def test_normal_artifact_has_no_diagnostic_modules_or_motion_lab(self):
        code = scripts('NinjaDuel.rbxlx')
        self.assertTrue({'DevHooks', 'CombatInspector', 'CombatDebug', 'NativeQA'}.isdisjoint(code))
        self.assertNotIn('NinjaDuelDebug\",true', '\n'.join(code.values()))
        self.assertNotIn('NinjaDuelAdapter', code)
        self.assertNotIn('ForgeMotionLab', code)
        manifest = json.loads((ROOT / 'dist/NinjaDuel.json').read_text())
        self.assertFalse(manifest['debugOnly'])
        self.assertTrue(all('motion-lab' not in path for path in manifest['sources']))

    def test_normal_artifact_has_none_of_the_dev_tools(self):
        code = scripts('NinjaDuel.rbxlx')
        self.assertEqual(DEBUG_ONLY & set(code), set(), 'debug-only module in the normal place')
        text = '\n'.join(code.values())
        for marker in MARKERS:
            self.assertNotIn(marker, text, marker)
        manifest = json.loads((ROOT / 'dist/NinjaDuel.json').read_text())
        shipped = {Path(path).name.split('.')[0] for path in manifest['sources']}
        self.assertEqual(DEBUG_ONLY & shipped, set(), 'debug-only source in the normal manifest')
        # The fingerprint covers exactly the shipped sources, so it differs from Debug's.
        debug = json.loads((ROOT / 'dist/NinjaDuel-Debug.json').read_text())
        self.assertNotEqual(manifest['buildFingerprint'], debug['buildFingerprint'])

    def test_debug_sources_are_declared_and_exist(self):
        declared = {name.split('.')[0] for name in debug_sources()}
        self.assertTrue(DEBUG_ONLY <= declared, DEBUG_ONLY - declared)
        present = {p.name for p in (ROOT / 'src').rglob('*.luau')}
        for name in debug_sources():
            self.assertIn(name, present, name + ' is listed in DEBUG_SOURCES but missing from src')

    # (19/12, audit du code B4) every Dev* source is Studio-only by
    # convention, listed or not: none in the release
    def test_every_dev_source_stays_out_of_the_release(self):
        code = scripts('NinjaDuel.rbxlx')
        devs = {p.name.split('.')[0] for p in (ROOT / 'src').rglob('Dev*.luau')}
        self.assertTrue(devs, 'no Dev source found')
        self.assertEqual(devs & set(code), set(), 'a Dev source in the release')

    # (19/12, audit du code B4: « Ultimates, Interactions et Prediction ne sont
    # pas dans run.sh ») every suite of the build's gate is in the full run
    def test_the_build_gate_suites_are_in_the_full_run(self):
        build = (ROOT / 'build.py').read_text(encoding='utf-8')
        run = (ROOT / 'tests/run.sh').read_text(encoding='utf-8')
        gate = set(re.findall(r"'(tests/[\w]+\.spec\.luau)'", build))
        self.assertTrue(len(gate) > 40, len(gate))
        missing = {spec for spec in gate if spec not in run}
        self.assertEqual(missing, set(), 'in the build gate, not in tests/run.sh')

    # (19/12, audit du code B5: « AuthoredJutsu annonce 1..5 mais fait 43
    # require ») until the ANIMATEUR's aggregators find their chunks by
    # themselves: each one lists every chunk on disk, once, in order
    def test_the_clip_aggregators_list_every_chunk_in_order(self):
        for base in ('AuthoredJutsu', 'AuthoredClips'):
            source = (ROOT / 'src/Client' / (base + '.luau')).read_text(encoding='utf-8')
            # (26/12) a letter after the number too: 49, 49b, 49c… (they were outside this check)
            listed = re.findall(r'require\(script\.Parent\.' + base + r'(\d+[a-z]?)\)', source)
            on_disk = [p.stem[len(base):] for p in (ROOT / 'src/Client').glob(base + '*.luau')]
            on_disk = sorted((n for n in on_disk if re.fullmatch(r'\d+[a-z]?', n)), key=lambda n: (int(re.match(r'\d+', n).group()), n))
            self.assertEqual(listed, on_disk, base + ': chunks on disk and chunks merged differ')

    # (26/12) The place leaves out data nothing in it can read (build.py: 11 MB of 48). Read again here on
    # the four files, line by line, apart from build.py's own rules.
    def test_the_place_plays_the_same_clips_and_carries_every_model_it_asks_for(self):
        def entries(text):
            """A data file's entries, in order: [(name, its text)]."""
            out, name, lines = [], None, []
            for line in text.split('\n'):
                head = re.match(r'\t(?:\["([^"]+)"\]=|\{"([^"]+)",)\{', line)
                if head:
                    name, lines = head.group(1) or head.group(2), []
                if name is not None:
                    lines.append(line)
                    if line == '\t}},' or line.endswith('"}},'):
                        out.append((name, '\n'.join(lines)))
                        name = None
            self.assertIsNone(name, 'an entry without its end')
            return out

        def laid(read):
            """The clips as the game lays them (the last of a name is the one it plays), and how many are written."""
            played, written = {}, 0
            for index in ('AuthoredClips', 'AuthoredJutsu'):
                files = re.findall(r'require\(script\.Parent\.(' + index + r'\d+[a-z]?)\)', read(index))
                self.assertTrue(files, index)
                for file in files:
                    for name, text in entries(read(file)):
                        played[name] = text
                        written += 1
            return played, written
        source = {p.name.split('.')[0]: p.read_text(encoding='utf-8') for p in (ROOT / 'src').rglob('*.luau') if not p.name.startswith('Main.')}
        played, _ = laid(source.__getitem__)
        self.assertGreater(len(played), 1200)
        village = set(re.findall(r'(\w+)=true', re.search(r'^R\.Models=\{([^}]*)\}', source['RoundVillage'], re.M).group(1)))
        models = [n for n in source if re.fullmatch(r'HubMeshData\d+', n)]
        drawn = [e for n in sorted(models, key=lambda n: int(n[11:])) for e in entries(source[n]) if e[0] in village]
        self.assertEqual({name for name, _ in drawn}, village)
        slim = {'KonohaKK1', 'KonohaKK1Ground'}
        self.assertIn('\nDistrictKit.KONOHA_V2=true\n', source['DistrictKit'])
        for name, text in source.items():
            if name in slim:
                continue
            for left in slim:
                if re.search(r'require\(.*\b' + left + r'\)', text):
                    self.assertEqual(name, 'DistrictKit', name + ' reads ' + left + ', which the place does not carry')
        guarded = source['DistrictKit'].split('if not DistrictKit.KONOHA_V2 then', 1)[1].split('\nend\n', 1)[0]
        for left in slim:
            self.assertEqual(len(re.findall(r'require\(.*\b' + left + r'\)', source['DistrictKit'])), 1)
            self.assertIn('.' + left + ')', guarded, left + ' is read while his village stands')
        for profile in PROFILES:
            code = scripts(profile.replace('.json', '.rbxlx'))
            there, written = laid(code.__getitem__)
            self.assertEqual(there, played, profile + ': other clips than the sources play')
            self.assertEqual(written, len(there), profile + ': a clip nobody can see is still carried')
            carried = [e for n in sorted(models, key=lambda n: int(n[11:])) for e in entries(code[n])]
            self.assertEqual(carried, drawn, profile + ': not the models of Shared/RoundVillage.Models')
            self.assertEqual(slim & set(code), set(), profile)
            # every other source is there whole (a name may be both the client's and the server's)
            data = re.compile(r'(?:AuthoredClips|AuthoredJutsu|HubMeshData)\d+[a-z]?')
            carried = {(i.findtext("Properties/string[@name='Name']"), i.findtext("Properties/ProtectedString[@name='Source']") or '')
                       for i in ET.parse(ROOT / 'dist' / profile.replace('.json', '.rbxlx')).iter('Item') if i.get('class') in ('Script', 'LocalScript', 'ModuleScript')}
            for p in (ROOT / 'src').rglob('*.luau'):
                name = p.name.split('.')[0]
                if name in slim or name == 'Main' or data.fullmatch(name) or name in DEBUG_ONLY or name == 'NativeQA' or name.startswith('Dev'):
                    continue
                self.assertTrue((name, p.read_text(encoding='utf-8')) in carried, f'{profile}: {p.relative_to(ROOT)} is not in the place as written')
        self.assertLess((ROOT / 'dist/NinjaDuel.rbxlx').stat().st_size, 42e6, 'the place grew again: what of it does the game read?')

    # (31/12, DEC-073: François said yes) the DESIGN's new screens (Client/PageKit) are on for everyone, by Config.UI4, in every
    # place; the Studio attribute that turned them on before that is never in the release nor in the native battery
    def test_the_new_screens_are_on_in_every_place(self):
        said = {p: any('workspace:SetAttribute("NinjaUI4",true)' in s for s in scripts(p.replace('.json', '.rbxlx')).values()) for p in PROFILES}
        self.assertEqual(said, {'NinjaDuel.json': False, 'NinjaDuel-Debug.json': True, 'NinjaDuel-QA.json': False, 'NinjaDuel-Capture.json': True})
        code = scripts('NinjaDuel.rbxlx')
        self.assertNotIn('DevPages', code)
        self.assertNotIn('DevTour', code)
        self.assertIn('DevTour', scripts('NinjaDuel-Debug.rbxlx'))
        for p in PROFILES:
            self.assertRegex(scripts(p.replace('.json', '.rbxlx'))['Config'], r'\n\tUI4 = true,', p)

    # (31/12) the players' chat of the village (Client/VillageChat): only the place itself can say which chat system it has
    def test_every_place_says_its_chat(self):
        for profile in PROFILES:
            root = ET.parse(ROOT / 'dist' / profile.replace('.json', '.rbxlx')).getroot()
            chat = [i for i in root.iter('Item') if i.get('class') == 'TextChatService']
            self.assertEqual(len(chat), 1, profile)
            self.assertEqual(chat[0].findtext("Properties/token[@name='ChatVersion']"), '1', profile)
            self.assertEqual({i.get('class') for i in chat[0].findall('Item')}, {'ChatWindowConfiguration', 'ChatInputBarConfiguration', 'BubbleChatConfiguration'}, profile)

    # (26/12, the OUTILLEUR's N6) another account's animations, refused by Roblox at every start
    def test_no_place_carries_an_animation_that_is_not_ours(self):
        self.assertIn('DonorAnimations = false', (ROOT / 'src/Shared/Config.luau').read_text(encoding='utf-8'))
        refused = {'18342131933', '18342045122', '18341956985', '18341905406'}
        for profile in PROFILES:
            root = ET.parse(ROOT / 'dist' / profile.replace('.json', '.rbxlx')).getroot()
            self.assertEqual([i.get('class') for i in root.iter('Item') if i.get('class') == 'Animation'], [], profile)
            for item in root.iter('Item'):
                if item.get('class') in ('Script', 'LocalScript', 'ModuleScript'):
                    continue
                for value in item.find('Properties').iter():
                    self.assertFalse(refused & set(re.findall(r'\d{8,}', value.text or '')), f'{profile}: {item.get("class")}')
            # his effects stay
            names = {i.findtext("Properties/string[@name='Name']") for i in root.iter('Item')}
            self.assertTrue({'BanglaAssets', 'BasicPunch', 'ComboPunch'} <= names, profile)
            manifest = json.loads((ROOT / 'dist' / profile).read_text())
            self.assertEqual(refused & {str(n) for n in manifest['externalAssets']}, set(), profile)

    def test_no_shipped_module_requires_a_debug_only_module(self):
        # Only Main.server may name one, inside its Studio + NinjaDuelDebug/QA guards;
        # Main.client looks DevClient up with FindFirstChild under IsStudio.
        stems = DEBUG_ONLY | {'NativeQA'}
        allowed = {('Script:Main', 'DevHooks'), ('Script:Main', 'NativeQA')}
        code = scripts('NinjaDuel.rbxlx')
        for name, source in code.items():
            for target in re.findall(r'require\(\s*script\.Parent\.(\w+)', source):
                if target in stems:
                    self.assertIn((name, target), allowed, f'{name} requires debug-only {target}')
        self.assertRegex(code['Script:Main'], r'IsStudio\(\) and workspace:GetAttribute\("NinjaDuelDebug"\)==true then\s+require\(script\.Parent\.DevHooks\)')
        client = code['LocalScript:Main']
        self.assertIn('RunService:IsStudio() and script.Parent:FindFirstChild("DevClient")', client)
        self.assertNotRegex(client, r'require\(\s*script\.Parent\.Dev')

    def test_debug_place_contains_observer_and_has_no_automatic_native_qa(self):
        code = scripts('NinjaDuel-Debug.rbxlx')
        self.assertTrue({'DevHooks', 'CombatInspector', 'CombatDebug'} <= code.keys())
        self.assertTrue(DEV_TOOLS <= code.keys(), DEV_TOOLS - code.keys())
        self.assertNotIn('NativeQA', code)
        self.assertTrue(any('SetAttribute("NinjaDuelDebug",true)' in source for source in code.values()))
        self.assertFalse(any('SetAttribute("NinjaDuelQA",true)' in source for source in code.values()))

    def test_qa_place_is_explicitly_opted_in(self):
        code = scripts('NinjaDuel-QA.rbxlx')
        self.assertTrue({'DevHooks', 'CombatInspector', 'CombatDebug', 'NativeQA'} <= code.keys())
        # Same rule as the inspector: QA = Debug + NativeQA, so the dev tools are there too.
        self.assertTrue(DEV_TOOLS <= code.keys(), DEV_TOOLS - code.keys())
        self.assertTrue(any('SetAttribute("NinjaDuelQA",true)' in source for source in code.values()))

    def test_debug_and_qa_keep_the_exact_normal_engine_sources(self):
        normal = scripts('NinjaDuel.rbxlx')
        for variant in ('NinjaDuel-Debug.rbxlx', 'NinjaDuel-QA.rbxlx', 'NinjaDuel-Capture.rbxlx'):
            other = scripts(variant)
            for name, source in normal.items():
                if not name.endswith(':Main'):
                    self.assertEqual(source, other[name], (variant, name))

    # (Issue #45) The filming place is the Debug place of the same commit plus
    # the capture tools, and only it carries them.
    def test_capture_place_is_debug_plus_the_capture_tools(self):
        capture, debug = scripts('NinjaDuel-Capture.rbxlx'), scripts('NinjaDuel-Debug.rbxlx')
        self.assertEqual(set(capture) - set(debug), CAPTURE_TOOLS)
        self.assertEqual(set(debug) - set(capture), set())
        for name, source in debug.items():
            self.assertEqual(source, capture[name], name)
        self.assertNotIn('NativeQA', capture)
        for filename in ('NinjaDuel.rbxlx', 'NinjaDuel-Debug.rbxlx', 'NinjaDuel-QA.rbxlx'):
            text = (ROOT / 'dist' / filename).read_text(encoding='utf-8')
            self.assertEqual(CAPTURE_TOOLS & set(scripts(filename)), set(), filename)
            self.assertNotIn('NDFactory', text, filename)
        tools = {p.name.split('.')[0]: p.read_text(encoding='utf-8') for p in (ROOT / 'tools/capture/studio').glob('*.luau')}
        self.assertEqual(set(tools), CAPTURE_TOOLS)
        for name, source in tools.items():
            self.assertEqual(capture[name], source, name)

    def test_every_profile_shares_the_runtime_fingerprint_and_commit(self):
        manifests = {f: json.loads((ROOT / 'dist' / f).read_text()) for f in PROFILES}
        self.assertEqual({m['profile'] for m in manifests.values()}, {'release', 'debug', 'qa', 'capture'})
        self.assertEqual(len({m['runtimeFingerprint'] for m in manifests.values()}), 1, 'runtime differs between profiles')
        self.assertEqual(len({m['sourceCommit'] for m in manifests.values()}), 1, 'profiles built from different commits')
        self.assertEqual(len({m['buildFingerprint'] for m in manifests.values()}), 4, 'two profiles share a build fingerprint')
        release = manifests['NinjaDuel.json']
        self.assertEqual(release['runtimeFingerprint'], release['buildFingerprint'])
        for filename, manifest in manifests.items():
            values = {}
            for item in ET.parse(ROOT / 'dist' / filename.replace('.json', '.rbxlx')).iter('Item'):
                if item.get('class') == 'StringValue':
                    props = item.find('Properties')
                    values[props.findtext("string[@name='Name']")] = props.findtext("string[@name='Value']")
            self.assertEqual(values['RuntimeFingerprint'], manifest['runtimeFingerprint'], filename)
            self.assertEqual(values['BuildFingerprint'], manifest['buildFingerprint'], filename)
            self.assertEqual(values['BuildProfile'], manifest['profile'], filename)
            self.assertTrue(manifest['sourceCommit'].startswith(values['SourceCommit'].split('-')[0]), filename)


class DevToolsCli(unittest.TestCase):
    """tools/dev.py and the inert lab/ data (Codex's BuildTools checks, ported)."""

    def dev(self, *args):
        return subprocess.run([sys.executable, '-I', str(ROOT / 'tools/dev.py'), *args], cwd=ROOT,
                              capture_output=True, text=True, encoding='utf-8', errors='replace')

    def test_lab_catalogue_is_valid_and_outside_every_build(self):
        data = json.loads((ROOT / 'lab/combat-library.json').read_text(encoding='utf-8'))
        self.assertEqual(len(data['archetypes']), 10)
        self.assertGreaterEqual(len(data['entries']), 30)
        source = '\n'.join(p.read_text(encoding='utf-8') for p in (ROOT / 'src').rglob('*.luau'))
        for name in ('combat-library', 'combat-tags', 'lab/templates'):
            self.assertNotIn(name, source)
        proc = self.dev('catalogue', '--archetype', 'acrobatique')
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertIn('air_side', proc.stdout)
        for filename in PROFILES:
            manifest = json.loads((ROOT / 'dist' / filename).read_text())
            self.assertTrue(all(path.startswith('src/') for path in manifest['sources']), filename)

    def test_report_export_requires_complete_rows_of_the_exact_build(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            artifact = root / 'place.rbxlx'
            artifact.write_bytes(b'fixture')
            manifest = root / 'place.json'
            manifest.write_text(json.dumps({'buildFingerprint': 'exact', 'sha256': hashlib.sha256(b'fixture').hexdigest()}))
            log, out = root / 'log', root / 'out.json'

            def command():
                return self.dev('report', '--log', str(log), '--manifest', str(manifest), '--out', str(out))
            rows = [{'kind': 'begin', 'clientPresent': True}, {'kind': 'meta', 'side': 'server', 'enabled': False, 'seconds': 3},
                    {'kind': 'metric', 'side': 'server', 'name': 'cost', 'value': {'mean': 1}},
                    {'kind': 'meta', 'side': 'client', 'enabled': False, 'seconds': 3}, {'kind': 'end', 'rows': 3}]

            def write(fingerprint, end=True, suffix=''):
                log.write_text('\n'.join('12:00:00.000  [NinjaDuelPerf] ' + json.dumps(dict(r, id='fixture', build=fingerprint)) + suffix
                                         for r in (rows if end else rows[:-1])), encoding='utf-8')
            write('other')
            self.assertNotEqual(command().returncode, 0, 'a foreign build was accepted')
            write('exact', end=False)
            self.assertNotEqual(command().returncode, 0, 'a truncated capture was accepted')
            write('exact', suffix='  -  Server - DevReport:11')
            proc = command()
            self.assertEqual(proc.returncode, 0, proc.stderr)
            result = json.loads(out.read_text(encoding='utf-8'))
            self.assertTrue(result['report']['complete'])
            self.assertEqual(result['report']['server']['stats']['cost'], {'mean': 1})
            artifact.write_bytes(b'rebuilt')
            self.assertNotEqual(command().returncode, 0, 'an artifact that differs from its manifest was accepted')


if __name__ == '__main__':
    unittest.main()
