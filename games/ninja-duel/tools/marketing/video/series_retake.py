#!/usr/bin/env python3
"""(19/12 evening, CM) One command from a new take of the series « YOUR AVATAR
CAN DO THIS » to the clip ready to publish: scene 0 found in the take, the
edit (series_edit.py), the render (render.py), the QC (tools/capture/video_qc),
a contact sheet, and the thumbnail and TikTok cover from the clip's first
image (the hook over the action).

    python3 series_retake.py sand TAKE.mp4 OUT_DIR/NAME [--scene0 S] [--cut A B]

Scene 0: NDCM_SHOTS takes its first shot when NDCamT0 is set, about 0.4 s
before scene 0 (the first big cut of the take). Scene 0 is the offset that
best lays the shot list's cuts (SHOT_CUTS, each shot's `from` after the
first, as in NDCM_SERIES_TAKE) on the cuts found in the video. Checked on
SAND_9: 1.18 (the hand-made v4 edit used 1.22, one image later).
"""
import argparse
import json
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
QC = os.path.join(HERE, '..', '..', 'capture', 'video_qc.py')

# The scene seconds where each take's shot list cuts (NDCM_SERIES_TAKE): the
# edit's own configs (series_edit.CLIPS[clip]['shot_cuts']).
sys.path.insert(0, HERE)
from series_edit import CLIPS  # noqa: E402
SHOT_CUTS = {k: v['shot_cuts'] for k, v in CLIPS.items() if v.get('shot_cuts')}
SHOT_CUTS.setdefault('floor', [0.85, 2.4, 3.3, 5.9])


def frames(path, w=96, h=174):
    p = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-vf', f'scale={w}:{h},format=gray',
                        '-fps_mode', 'passthrough', '-f', 'rawvideo', '-'], capture_output=True, check=True)
    fr = np.frombuffer(p.stdout, np.uint8).reshape(-1, h, w).astype(np.int16)
    out = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'v', '-show_entries', 'frame=pts_time',
                          '-of', 'csv=p=0', path], capture_output=True, text=True, check=True).stdout.split()
    pts = np.array([float(x.strip(',')) for x in out if x.strip(',')])
    n = min(len(fr), len(pts))
    return fr[:n], pts[:n]


def scene0(path, cuts_at):
    fr, pts = frames(path)
    d = np.r_[0, np.abs(np.diff(fr, axis=0)).mean(axis=(1, 2))]
    y = fr.mean(axis=(1, 2))
    dy = np.r_[0, np.abs(np.diff(y))]
    first = next(pts[i] for i in range(len(pts)) if d[i] > 25)
    cuts = pts[(d > 12) | (dy > 8)]
    best = None
    for o in np.arange(first + 0.15, first + 0.9, 0.005):
        err = sum(min(np.abs(cuts - (b + o)).min(), 0.25) for b in cuts_at)
        if best is None or err < best[0]:
            best = (err, o)
    return round(float(best[1]), 3), round(float(best[0]), 3), float(first)


def run(cmd, **kw):
    print('$', ' '.join(cmd), file=sys.stderr)
    return subprocess.run(cmd, check=True, **kw)


def main(argv):
    p = argparse.ArgumentParser()
    p.add_argument('clip', choices=sorted(SHOT_CUTS))
    p.add_argument('take')
    p.add_argument('out', help='OUT_DIR/NAME, without extension')
    p.add_argument('--scene0', type=float)
    p.add_argument('--cut', nargs=2, type=float, action='append', default=[], metavar=('A', 'B'))
    p.add_argument('--events', help="the take's sceneFilmResult JSON (series_edit --events)")
    a = p.parse_args(argv)
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    if a.scene0 is None:
        s0, err, first = scene0(a.take, SHOT_CUTS[a.clip])
        print(f'first cut {first:.3f}, scene 0 at {s0:.3f} (fit error {err:.3f} over {len(SHOT_CUTS[a.clip])} cuts)')
        if err > 0.15:
            print('WARNING: the shot list does not lay well on the take: check scene 0 by eye (--scene0)')
    else:
        s0 = a.scene0
    edit = a.out + '_edit.json'
    cmd = [sys.executable, os.path.join(HERE, 'series_edit.py'), a.clip, os.path.abspath(a.take), str(s0)]
    for c in a.cut:
        cmd += ['--cut', str(c[0]), str(c[1])]
    if a.events:
        cmd += ['--events', os.path.abspath(a.events)]
    with open(edit, 'w') as f:
        run(cmd, stdout=f)
    mp4 = a.out + '.mp4'
    run([sys.executable, os.path.join(HERE, 'render.py'), edit, mp4])
    run([sys.executable, QC, mp4], stdout=open(a.out + '_qc.json', 'w'))
    # the contact sheet: every 0.3 s
    dur = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', mp4],
                               capture_output=True, text=True).stdout)
    n = int(dur / 0.3) + 1
    run(['ffmpeg', '-v', 'error', '-y', '-i', mp4, '-vf',
         f"fps=1/0.3,scale=168:-2,tile=10x{(n + 9) // 10}", '-frames:v', '1', a.out + '_planche.jpg'])
    # thumbnail 9:16 and TikTok cover 3:4: the first image, hook over the action
    run(['ffmpeg', '-v', 'error', '-y', '-ss', '0.25', '-i', mp4, '-frames:v', '1', '-q:v', '2', a.out + '_miniature_9x16.jpg'])
    # the 3:4 window slides down until the whole hook (two lines, ~300 px) sits 110 px above its bottom edge:
    # cropped from the top, a hook low in the frame lost its last word (LOOK UP v8, « FAST » cut, 20/12)
    hook_y = json.load(open(edit)).get('hook', {}).get('y', 1300)
    top = max(0, min(1920 - 1440, int(hook_y) + 300 + 110 - 1440))
    run(['ffmpeg', '-v', 'error', '-y', '-i', a.out + '_miniature_9x16.jpg', '-vf', f'crop=1080:1440:0:{top}', '-q:v', '2',
         a.out + '_couverture_3x4.jpg'])
    qc, _ = json.JSONDecoder().raw_decode(open(a.out + '_qc.json').read())  # then its « QC assets: » line
    print(json.dumps({'clip': mp4, 'scene0': s0, 'duration': round(dur, 2), 'min_distinct': qc.get('min_distinct'),
                      'jumpy_seconds': qc.get('jumpy_seconds'), 'qc': qc.get('status')}, ensure_ascii=False))


if __name__ == '__main__':
    main(sys.argv[1:])
