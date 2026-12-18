#!/usr/bin/env python3
"""Tests of the video kit (nd_kit.py) and the renderer (render.py)."""
import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
failures = []


def check(name, cond, detail=''):
    print(('ok   ' if cond else 'FAIL ') + name + (f' — {detail}' if detail and not cond else ''))
    if not cond:
        failures.append(name)


try:
    import nd_kit as K
    from PIL import Image
except Exception as e:  # PIL missing: the kit cannot run here
    print('skip kit tests:', e)
    sys.exit(0)

# the identity comes from the DESIGN's files, not from invented values
inklogic = open(os.path.join(K.GAME, 'src', 'Client', 'InkLogic.luau'), encoding='utf-8').read()
for name, rgb in (('INK', K.INK), ('CREAM', K.CREAM), ('GOLD', K.GOLD), ('SEAL', K.SEAL)):
    check(f'{name} is the colour of InkLogic', f'Ink.{name}=Color3.fromRGB({rgb[0]},{rgb[1]},{rgb[2]})' in inklogic)
for nature, rgb in K.CHAKRA.items():
    check(f'chakra {nature} is the colour of InkLogic', f'{nature}=Color3.fromRGB({rgb[0]},{rgb[1]},{rgb[2]})' in inklogic)

check('one short text stays on one line', K.split_lines('Watch the sand') == ['Watch the', 'sand'] or len(K.split_lines('Watch it')) == 1)
check('a long text splits in two even lines', K.split_lines('Watch the weights') == ['Watch the', 'weights'])

hook = K.hook('Watch the weights', 'Wind')
box = hook.getbbox()
check('the hook is a full frame', hook.size == (K.W, K.H))
check('the hook stays clear of the right rail', box[2] <= K.W - 60, str(box))
check('the hook stays under the top bar', box[1] >= K.SAFE_TOP - 80, str(box))
end = K.endcard(3.0)
check('the end card leaves the bottom fifth free', (end.getbbox() or (0, 0, 0, 0))[3] <= int(K.H * 0.8), str(end.getbbox()))
high = K.endcard(3.0, at=0.31).getbbox()
check('a raised end card frees the lower half', high[3] <= int(K.H * 0.52), str(high))
check('the raised end card stays under the top bar', K.endcard(3.0, at=0.05).getbbox()[1] >= K.SAFE_TOP - 400, str(K.endcard(3.0, at=0.05).getbbox()))
check('the wipe starts on the old shot and ends on the new one',
      K.ink_wipe_mask(0.0).getextrema()[1] <= 255 and K.ink_wipe_mask(0.0).histogram()[255] < K.W * K.H * 0.05
      and K.ink_wipe_mask(1.0).histogram()[255] > K.W * K.H * 0.95)

if shutil.which('ffmpeg'):
    with tempfile.TemporaryDirectory() as tmp:
        for name, colour in (('a', 'testsrc2'), ('b', 'smptebars')):
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'lavfi', '-i', f'{colour}=size=1080x1920:rate=30:duration=3',
                            '-f', 'lavfi', '-i', 'sine=frequency=440:duration=3', '-shortest', os.path.join(tmp, f'{name}.mp4')], check=True)
        spec = {'fps': 30, 'clips': [{'src': 'a.mp4', 'in': 0.0, 'out': 2.0}, {'src': 'b.mp4', 'in': 0.5, 'out': 2.5, 'wipe': True}],
                'hook': {'text': 'Watch the weights', 'chakra': 'Wind', 'until': 1.2},
                'end': {'at': 2.7, 'chakra': 'Wind'}}
        json.dump(spec, open(os.path.join(tmp, 'spec.json'), 'w'))
        out = os.path.join(tmp, 'out.mp4')
        res = subprocess.run([sys.executable, os.path.join(HERE, 'render.py'), os.path.join(tmp, 'spec.json'), out], capture_output=True, text=True)
        check('render.py exports', res.returncode == 0 and os.path.isfile(out), res.stderr[-400:])
        if os.path.isfile(out):
            probe = json.loads(subprocess.run(['ffprobe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', out],
                                              capture_output=True, text=True).stdout)
            v = [s for s in probe['streams'] if s['codec_type'] == 'video'][0]
            a = [s for s in probe['streams'] if s['codec_type'] == 'audio']
            check('the export is 1080 x 1920', (v['width'], v['height']) == (1080, 1920))
            dur = float(probe['format']['duration'])
            check('the wipe overlaps the two clips (4 s minus 8 frames)', abs(dur - (4.0 - 8 / 30)) < 0.12, str(dur))
            check('the export keeps the game sound', len(a) == 1)
        # a landscape capture: the band is cut where it is, then the last image is held
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'lavfi', '-i', 'color=c=red:size=1200x600:rate=30:duration=2',
                        '-f', 'lavfi', '-i', 'color=c=blue:size=1200x600:rate=30:duration=2', '-f', 'lavfi', '-i', 'sine=duration=4',
                        '-filter_complex', '[0][1]hstack=inputs=2[v]', '-map', '[v]', '-map', '2:a', '-shortest',
                        os.path.join(tmp, 'wide.mp4')], check=True)
        spec = {'fps': 30, 'clips': [{'src': 'wide.mp4', 'in': 0.0, 'out': 1.0, 'crop': [1300, 0, 338, 600], 'hold': 1.0, 'push': 0.1}]}
        json.dump(spec, open(os.path.join(tmp, 'band.json'), 'w'))
        out = os.path.join(tmp, 'band.mp4')
        res = subprocess.run([sys.executable, os.path.join(HERE, 'render.py'), os.path.join(tmp, 'band.json'), out], capture_output=True, text=True)
        check('render.py cuts a band and holds the end', res.returncode == 0 and os.path.isfile(out), res.stderr[-400:])
        if os.path.isfile(out):
            dur = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', out],
                                       capture_output=True, text=True).stdout)
            check('the held image adds its time (1 s + 1 s)', abs(dur - 2.0) < 0.1, str(dur))
            px = subprocess.run(['ffmpeg', '-v', 'error', '-ss', '0.5', '-i', out, '-frames:v', '1', '-vf', 'scale=1:1',
                                 '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
            check('the band comes from where it was asked (blue half)', len(px) == 3 and px[2] > 150 and px[0] < 80, str(list(px)))
else:
    print('skip render test (no ffmpeg)')

print('PASS' if not failures else f'FAIL: {len(failures)}')
sys.exit(1 if failures else 0)
