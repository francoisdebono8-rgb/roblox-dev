#!/usr/bin/env python3
"""Tests of the CM's capture scripts (edit_list.py, video_qc.py). Stdlib only."""
import importlib.util
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent


def module(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f'{name}.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


E = module('edit_list')
failures = []


def check(name, cond, detail=''):
    print(('ok   ' if cond else 'FAIL ') + name + (f' — {detail}' if detail and not cond else ''))
    if not cond:
        failures.append(name)


def take(label, clean, ko_t, seen='Lee vu · Gaara vu'):
    return {'label': label, 'scenes': [{'scene': 'S1', 'shot': label, 't0': 0.0, 't1': 10.0,
                                         'clean': clean, 'cleanShare': sum(b - a for a, b in clean) / 10, 'errors': 1}],
            'timeline': [{'t': 2.0, 'w': 3.4, 'kind': 'touche', 'who': 'Gaara', 'seen': seen, 'text': 'Lee frappe Gaara'},
                         {'t': ko_t, 'w': 10, 'kind': 'ko', 'who': 'Gaara', 'seen': seen, 'text': 'K.O. : Gaara tombe'}]}


# 1. Codex: 95 % clean but the faults on the K.O. loses to 80 % clean with the K.O. seen.
t1 = take('T1', [[0.0, 8.0], [8.5, 10.0]], 8.2)          # 95 %, K.O. at 8.2 in the fault
t2 = take('T2', [[0.0, 3.0], [5.0, 10.0]], 8.2)          # 80 %, K.O. clean
out = E.edit_list([('t1.json', t1), ('t2.json', t2)])
check('the decisive moment beats the clean share', out['scenes'][0]['take'] == 'T2', out['scenes'][0]['take'])
check('nothing to reshoot when one take shows the K.O.', out['reshoot'] == [])
shown = [m for m in out['scenes'][0]['decisive'] if m['kind'] == 'ko']
check('the chosen shot says the K.O. is shown', shown and shown[0]['shown'])

# 2. The K.O. hidden by the decor in the clean take does not count.
t3 = take('T3', [[0.0, 10.0]], 8.2, seen='Lee vu · Gaara caché (décor)')
out = E.edit_list([('t1.json', t1), ('t3.json', t3)])
check('a hidden K.O. is not shown', all(not m['shown'] for m in out['scenes'][0]['decisive']))
check('no take shows the K.O.: the scene is to reshoot', out['reshoot'] == ['S1'], out['reshoot'])

# 3. Without decisive events, the clean time decides as before.
quiet = lambda label, clean: {'label': label, 'scenes': [{'scene': 'S1', 'shot': label, 't0': 0, 't1': 10, 'clean': clean,
                                                          'cleanShare': sum(b - a for a, b in clean) / 10, 'errors': 0}]}
out = E.edit_list([('a', quiet('A', [[0, 6]])), ('b', quiet('B', [[0, 9]]))])
check('no events: the cleanest take wins', out['scenes'][0]['take'] == 'B')

# 4. Old summaries (no `clean` list, only cleanShare) still load.
old = {'label': 'OLD', 'scenes': [{'scene': 'S1', 't0': 0, 't1': 4, 'cleanShare': 0.9, 'errors': 0}]}
out = E.edit_list([('old', old)])
check('an old summary is still ranked', out['scenes'][0]['take'] == 'OLD')

# 5. video_qc measures distinct images per second (needs ffmpeg).
if shutil.which('ffmpeg') and shutil.which('ffprobe'):
    with tempfile.TemporaryDirectory() as tmp:
        clip = Path(tmp) / 'clip.mp4'
        # 2 s of a moving pattern at 30 i/s, then 2 s where each image is shown twice (15 distinct a second)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'lavfi', '-i', 'testsrc2=size=320x568:rate=30:duration=2',
                        '-f', 'lavfi', '-i', 'testsrc2=size=320x568:rate=15:duration=2',
                        '-filter_complex', '[1]fps=30[s];[0][s]concat=n=2:v=1[v]', '-map', '[v]', str(clip)], check=True)
        res = subprocess.run([sys.executable, str(HERE / 'video_qc.py'), str(clip)], capture_output=True, text=True)
        report = json.loads((Path(tmp) / 'clip_qc' / 'report.json').read_text())
        per = report.get('distinct_per_second') or []
        check('video_qc gives distinct images per second', len(per) >= 3, str(per))
        check('the doubled second is flagged', any(s['second'] >= 2 for s in report.get('jumpy_seconds', [])), str(report.get('jumpy_seconds')))
        check('the smooth seconds are not flagged', not any(s['second'] == 0 for s in report.get('jumpy_seconds', [])))
        check('a phone-size preview is written', (Path(tmp) / 'clip_qc' / 'phone_preview.mp4').is_file())
else:
    print('skip video_qc (no ffmpeg)')

print('PASS' if not failures else f'FAIL: {len(failures)}')
sys.exit(1 if failures else 0)
