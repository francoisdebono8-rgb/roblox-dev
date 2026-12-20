#!/usr/bin/env python3
"""Ninja Duel Short renderer (CM, 18/12): cuts the footage, lays the kit
(nd_kit.py) over it and exports a vertical 1080 x 1920 H.264 file.

    python3 render.py spec.json OUT.mp4

spec.json:
{
  "fps": 30,
  "clips": [                                   # in order; each is already vertical or gets cropped to 9:16
    {"src": "rush.mp4", "in": 12.4, "out": 15.1},
    {"src": "rush.mp4", "in": 20.0, "out": 24.0, "wipe": true},  # ink wipe INTO this clip (motivated cuts only)
    {"src": "obs.mov", "in": 13.1, "out": 15.6, "crop": [1130, 0, 660, 1174],   # the 9:16 band of a landscape capture
     "hold": 2.4, "push": 0.08}                # then the last image held 2.4 s, pushing in 8 % and easing to a stop
  ],
  "hook": {"text": "Watch the weights", "chakra": "Wind", "until": 2.2},   # "animate": false: whole on image 0
  "tag":  {"series": "Naruto scenes", "n": 1, "from": 2.4, "until": 6.0},
  "end":  {"at": 9.0, "chakra": "Wind", "line": "FREE ON ROBLOX", "y": 0.44},   # end card over the moving image ("y": its centre, 0.31 to clear a low subject)
                                                                     # "style": "cta": only the small name + line at the top, image not darkened ("top": px)
                                                                     # "kicker": a line over the name, e.g. "YOUR AVATAR CAN DO THIS"
  "keys": [{"at": 3.0, "kb": ["Z", "Q"], "pad": ["L2", "○"], "label": "CHAKRA DASH", "dur": 1.6, "y": 1250}],   # the real keys of a move (Shared/Controls, the kit)
  "music": {"src": "track.mp3", "gain_db": -12, "start": 0.0},       # optional, under the game sounds
  "loudness": -14,                                                   # integrated LUFS of the export
  "look": {"sharpen": 0.55, "contrast": 0.12, "saturation": 0.15, "vignette": 0.22},   # (19/12 21 h) the picture's grade, under the overlays
  "fx": [{"at": 4.1, "kind": "punch", "amp": 0.07, "dur": 0.35},   # zoom punch on a blow, easing back
         {"at": 4.1, "kind": "shake", "amp": 14, "dur": 0.3},      # the frame shaken, decaying (px)
         {"at": 5.2, "kind": "flash", "dur": 0.12}]                # a white flash fading out (hides a cut on the impact)
}
Times of hook/tag/end are on the output clock. "crop" cuts that rectangle of
the source (x, y, w, h in source pixels) before filling 9:16: OBS records the
whole screen, the band where the scripted camera framed the fighters is not
always in the middle. "hold" never freezes mid-air by itself: put "out" after
the landing. The sound runs on under the held image. The game's own sound follows
the cuts; the music bed is mixed under it and the whole is normalised (EBU
R128, true peak -1 dB).
"""
import json
import os
import subprocess
import sys
import tempfile

import cv2
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nd_kit as K  # noqa: E402

W, H = K.W, K.H
WIPE_FRAMES = 8


def to_vertical(frame, crop=None):
    """Fill the 9:16 frame: cut `crop` (x, y, w, h) if given, then scale to
    cover and crop the middle."""
    if crop:
        x, y, cw, ch = (int(v) for v in crop)
        frame = frame[max(0, y):y + ch, max(0, x):x + cw]
    h, w = frame.shape[:2]
    if (w, h) == (W, H):
        return frame
    s = max(W / w, H / h)
    frame = cv2.resize(frame, (int(round(w * s)), int(round(h * s))), interpolation=cv2.INTER_AREA if s < 1 else cv2.INTER_LANCZOS4)
    h, w = frame.shape[:2]
    x, y = (w - W) // 2, (h - H) // 2
    return frame[y:y + H, x:x + W]


def read_clip(c, fps):
    """The clip's frames on the output clock: for each output instant, the last
    source frame at or before it (a 60 i/s rush gives every other frame)."""
    cap = cv2.VideoCapture(c['src'])
    src_fps = cap.get(cv2.CAP_PROP_FPS) or fps
    n = int(round((c['out'] - c['in']) * fps))
    start = max(0, int(round(c['in'] * src_fps)))
    cap.set(cv2.CAP_PROP_POS_FRAMES, start)
    frames, idx, cur = [], start, None
    while len(frames) < n:
        target = c['in'] + len(frames) / fps
        ok, f = cap.read()
        if not ok:
            break
        t = idx / src_fps
        idx += 1
        cur = f
        while len(frames) < n and t + 0.5 / src_fps >= c['in'] + len(frames) / fps:
            frames.append(to_vertical(cur, c.get('crop')))
    while cur is not None and len(frames) < n:
        frames.append(frames[-1])
    cap.release()
    if frames and c.get('hold'):
        frames += held(frames[-1], c['hold'], c.get('push', 0.08), fps)
    return frames


def held(last, seconds, push, fps):
    """The last image held `seconds`, pushing in by `push` with an ease-out:
    the image slows to a stop instead of freezing at once."""
    n = int(round(seconds * fps))
    out = []
    for j in range(n):
        k = (j + 1) / n
        z = 1 + push * (1 - (1 - k) ** 3)
        m = cv2.getRotationMatrix2D((W / 2, H / 2), 0, z)
        out.append(cv2.warpAffine(last, m, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT))
    return out


def rgba_np(img):
    a = np.asarray(img, dtype=np.uint8)
    return a


def over(base_bgr, layer_rgba):
    """Alpha-composite an RGBA PIL layer (full frame) over a BGR frame."""
    lay = rgba_np(layer_rgba)
    alpha = lay[:, :, 3:4].astype(np.uint16)
    if not alpha.any():
        return base_bgr
    rgb = lay[:, :, 2::-1].astype(np.uint16)   # RGB -> BGR
    out = (rgb * alpha + base_bgr.astype(np.uint16) * (255 - alpha)) // 255
    return out.astype(np.uint8)


class Look:
    """(19/12 21 h, François: « tu ne prends pas ce temps libre pour vraiment
    améliorer les scènes, le visuel et le rendu ») The native capture is 672 x
    1216, scaled 1.6 times: a light unsharp mask gives back its edges; a soft
    S-curve and a little more colour lift the flat Studio image; a vignette
    pulls the eye to the middle. All in uint8 OpenCV (LUTs, one blur)."""

    def __init__(self, spec):
        self.sharpen = float(spec.get('sharpen', 0))
        c = float(spec.get('contrast', 0))
        x = np.arange(256) / 255.0
        curve = x + c * (x - 0.5) * (1 - np.abs(2 * x - 1))   # S around the middle, ends untouched
        self.lut = np.clip(curve * 255 + 0.5, 0, 255).astype(np.uint8)
        self.sat = float(spec.get('saturation', 0))
        sat = np.clip(np.arange(256) * (1 + self.sat) + 0.5, 0, 255).astype(np.uint8)
        self.sat_lut = sat
        v = float(spec.get('vignette', 0))
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        r = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2) / np.sqrt(2)
        mask = 1 - v * np.clip((r - 0.35) / 0.65, 0, 1) ** 1.6
        self.vig = cv2.merge([(mask * 255).astype(np.uint8)] * 3) if v > 0 else None

    def __call__(self, f):
        if self.sharpen > 0:
            blur = cv2.GaussianBlur(f, (0, 0), 1.3)
            f = cv2.addWeighted(f, 1 + self.sharpen, blur, -self.sharpen, 0)
        f = cv2.LUT(f, self.lut)
        if self.sat:
            hsv = cv2.cvtColor(f, cv2.COLOR_BGR2HSV)
            hsv[:, :, 1] = cv2.LUT(hsv[:, :, 1], self.sat_lut)
            f = cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR)
        if self.vig is not None:
            f = cv2.multiply(f, self.vig, scale=1 / 255)
        return f


def apply_fx(f, t, fx):
    """The blows felt in the edit: a zoom punch and a shake that decay, and a
    white flash that fades (on the output clock)."""
    zoom, dx, dy, white = 1.0, 0.0, 0.0, 0.0
    for e in fx:
        u = t - e['at']
        d = e.get('dur', 0.3)
        if u < 0 or u > d:
            continue
        k = 1 - u / d
        if e['kind'] == 'punch':
            zoom *= 1 + e.get('amp', 0.06) * k * k
        elif e['kind'] == 'shake':
            a = e.get('amp', 12) * k
            rng = np.random.default_rng(int(round(t * 1000)) + int(e['at'] * 7))
            dx += rng.uniform(-a, a)
            dy += rng.uniform(-a, a)
        elif e['kind'] == 'flash':
            white = max(white, e.get('amp', 0.85) * k)
    if zoom != 1.0 or dx or dy:
        m = cv2.getRotationMatrix2D((W / 2, H / 2), 0, zoom)
        m[0, 2] += dx
        m[1, 2] += dy
        f = cv2.warpAffine(f, m, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    if white > 0:
        f = cv2.addWeighted(f, 1 - white, np.full_like(f, 255), white, 0)
    return f


def render(spec, out_path):
    fps = spec.get('fps', 30)
    timeline = []        # frames of the output, with the clip index of each
    cut_at = []
    overlaps = []        # seconds each clip overlaps the previous one (the ink wipe)
    for i, c in enumerate(spec['clips']):
        frames = read_clip(c, fps)
        n = 0
        if c.get('wipe') and timeline:
            # the wipe overlaps the end of the previous clip and the start of this one
            n = min(WIPE_FRAMES, len(frames), len(timeline))
            for j in range(n):
                k = (j + 1) / (n + 1)
                prev = timeline[len(timeline) - n + j]
                nxt = frames[j]
                m = np.asarray(K.ink_wipe_mask(k), dtype=np.uint16)[:, :, None]
                mixed = ((nxt.astype(np.uint16) * m + prev.astype(np.uint16) * (255 - m)) // 255).astype(np.uint8)
                timeline[len(timeline) - n + j] = over(mixed, K.ink_wipe_band(k))
            frames = frames[n:]
        overlaps.append(n / fps)
        cut_at.append(len(timeline) / fps)
        timeline.extend(frames)
    dur = len(timeline) / fps
    hook = spec.get('hook')
    tag = spec.get('tag')
    end = spec.get('end')
    v3 = spec.get('typo') == 'v3'  # (19/12 17 h 26) typography v3: K.hook3 / K.keys3 / K.cta3
    hook_full = ((K.hook3 if v3 else K.hook)(hook['text'], hook.get('chakra', 'Wind'), y=hook.get('y', K.TITLE_Y))) if hook else None  # (19/12) "y": low, over the floor the hook points at
    tag_layer = K.episode_tag(tag['series'], tag['n'], tag.get('chakra', hook.get('chakra', 'Wind') if hook else 'Wind')) if tag else None
    tmp = tempfile.mkdtemp(prefix='ndrender_')
    silent = os.path.join(tmp, 'video.mp4')
    enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', f'{W}x{H}', '-r', str(fps),
                            '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '17', '-pix_fmt', 'yuv420p', silent],
                           stdin=subprocess.PIPE)
    look = Look(spec['look']) if spec.get('look') else None
    fx = spec.get('fx', [])
    for i, f in enumerate(timeline):
        t = i / fps
        if fx:
            f = apply_fx(f, t, fx)
        if look:
            f = look(f)
        if hook and t < hook['until']:
            # (19/12) "animate": false puts the whole hook on image 0 (a scroller decides on it)
            k = t / 0.2 if hook.get('animate', True) else 1
            f = over(f, hook_full if k >= 1 else K.hook_in(hook['text'], hook.get('chakra', 'Wind'), k))
        if tag and tag['from'] <= t < tag['until']:
            f = over(f, tag_layer)
        # (19/12) the real keys at the moment the avatar uses them (K.keys)
        # one at a time: a key overlay leaves when the next one comes
        keys_list = sorted(spec.get('keys', []), key=lambda e: e['at'])
        for n_k, kk in enumerate(keys_list):
            dur_k = kk.get('dur', 1.6)
            if n_k + 1 < len(keys_list):
                dur_k = min(dur_k, keys_list[n_k + 1]['at'] - kk['at'] - 1 / fps)
            if kk['at'] <= t <= kk['at'] + dur_k:
                if v3:
                    f = over(f, K.keys3(t - kk['at'], kk['kb'], kk.get('label'), dur_k, kk.get('y', 1250), kk.get('chakra', 'Wind')))
                else:
                    f = over(f, K.keys(t - kk['at'], kk['kb'], kk.get('pad'), kk.get('label'), dur_k,
                                       kk.get('y', 1250), kk.get('chakra', 'Wind')))
        # (20/12) the story's context, one short line at a time (K.note3)
        for nt in spec.get('notes', []):
            if nt['at'] <= t <= nt['at'] + nt.get('dur', 1.2):
                f = over(f, K.note3(t - nt['at'], nt['text'], nt.get('dur', 1.2), nt.get('y', K.SAFE_TOP + 40),
                                    nt.get('chakra', 'Wind'), nt.get('hot')))
        if end and t >= end['at'] and end.get('style') == 'cta':
            f = over(f, (K.cta3 if v3 else K.cta)(t - end['at'], end.get('chakra', 'Wind'), end.get('line', 'FREE ON ROBLOX'), end.get('top'), end.get('kicker')))
        elif end and t >= end['at']:
            dark = f.astype(np.float32) * 0.66
            f = over(dark.astype(np.uint8), K.endcard(t - end['at'], end.get('chakra', 'Wind'), end.get('line', 'FREE ON ROBLOX'), end.get('y', 0.44)))
        enc.stdin.write(f.tobytes())
    enc.stdin.close()
    enc.wait()
    # sound: the game's own audio cut like the picture, the music under it, normalised
    parts, filters = [], []
    for i, c in enumerate(spec['clips']):
        # (20/12) a held image holds the game's sound too: silence under it (the
        # music goes on), not the next second played ahead of the picture
        parts += ['-ss', str(c['in']), '-t', str(c['out'] - c['in']), '-i', c['src']]
        pad = f",apad=pad_dur={c['hold']}" if c.get('hold') else ''
        filters.append(f'[{i}:a]aresample=48000,asetpts=PTS-STARTPTS{pad}[a{i}]')
    n = len(spec['clips'])
    has_audio = all(subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=index',
                                    '-of', 'csv=p=0', c['src']], capture_output=True, text=True).stdout.strip() for c in spec['clips'])
    audio = os.path.join(tmp, 'audio.wav')
    if has_audio:
        # the sound follows the picture: a plain cut joins, a wipe crossfades over its frames
        chain = []
        cur = '[a0]'
        for i in range(1, n):
            nxt = f'[j{i}]'
            if overlaps[i] > 0:
                chain.append(f'{cur}[a{i}]acrossfade=d={overlaps[i]:.4f}:c1=tri:c2=tri{nxt}')
            else:
                chain.append(f'{cur}[a{i}]concat=n=2:v=0:a=1{nxt}')
            cur = nxt
        graph = ';'.join(filters + chain + [f'{cur}anull[game]'])
        inputs = parts
        mix = '[game]'
        if spec.get('music'):
            m = spec['music']
            inputs += ['-ss', str(m.get('start', 0)), '-i', m['src']]
            graph += f';[{n}:a]aresample=48000,volume={m.get("gain_db", -12)}dB,atrim=0:{dur:.3f}[mus];[game][mus]amix=inputs=2:duration=first:normalize=0[mix]'
            mix = '[mix]'
        target = spec.get('loudness', -14)
        # two passes: measure, then a linear gain (one pass undershoots on a short clip)
        probe = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-y'] + inputs +
                               ['-filter_complex', graph + f';{mix}loudnorm=I={target}:TP=-1:LRA=11:print_format=json[m]',
                                '-map', '[m]', '-f', 'null', '-'], capture_output=True, text=True)
        norm = f'loudnorm=I={target}:TP=-1:LRA=11'
        try:
            js = probe.stderr[probe.stderr.rindex('{'):probe.stderr.rindex('}') + 1]
            m = json.loads(js)
            norm += (f":measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
                     f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true")
        except (ValueError, KeyError):
            pass
        # a limiter after the gain keeps the true peak under -1 dB once encoded in AAC
        # (20/12, COPY THAT v7: the bed's blow on image 0 went over 0 dB true peak)
        # a 30 ms fade-in on the first image
        graph += f';{mix}{norm},alimiter=limit=0.84:level=false:attack=2:release=40,afade=t=in:d=0.03,apad,atrim=0:{dur:.3f}[out]'
        subprocess.run(['ffmpeg', '-v', 'error', '-y'] + inputs + ['-filter_complex', graph, '-map', '[out]', '-ar', '48000', audio], check=True)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', silent, '-i', audio, '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k',
                        '-movflags', '+faststart', out_path], check=True)
    elif spec.get('music') or spec.get('sfx') or not spec.get('silent_ok'):
        # (20/12, LOOK UP v8 posted silent: a constant-rate copy of the take made
        # with -an dropped the game's sound, and the music went with it, unsaid)
        missing = [c['src'] for c in spec['clips'] if not subprocess.run(
            ['ffprobe', '-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=index', '-of', 'csv=p=0', c['src']],
            capture_output=True, text=True).stdout.strip()]
        raise SystemExit(f'render: no sound in {missing}: the export would be silent. Keep the take\'s audio '
                         f'(constant rate: ffmpeg -i TAKE -vf fps=30 ... -af aresample=async=1:first_pts=0 -c:a aac), '
                         f'or set "silent_ok": true for a picture-only export')
    else:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', silent, '-c:v', 'copy', '-movflags', '+faststart', out_path], check=True)
    return {'duration': round(dur, 3), 'frames': len(timeline), 'cuts': [round(c, 3) for c in cut_at], 'out': out_path}


def main(argv):
    if len(argv) != 3:
        sys.exit(__doc__)
    spec = json.load(open(argv[1], encoding='utf-8'))
    base = os.path.dirname(os.path.abspath(argv[1]))
    for c in spec['clips']:
        c['src'] = os.path.join(base, c['src']) if not os.path.isabs(c['src']) else c['src']
    if spec.get('music') and not os.path.isabs(spec['music']['src']):
        spec['music']['src'] = os.path.join(base, spec['music']['src'])
    print(json.dumps(render(spec, argv[2])))


if __name__ == '__main__':
    main(sys.argv)
