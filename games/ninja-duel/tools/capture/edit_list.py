#!/usr/bin/env python3
"""Pick the best shot of each scene from several F4 takes of the same program.

One replay program (NDDirector P.run) rendered once per camera map gives one F4
take per map (workspace.NDShot names the map). Each take's summary (the
`[NinjaDuelClip] {...}` line of Output, or Report:Invoke("rec","stop") /
Report:Invoke()['last']) lists its scenes with their clean ranges. This script
reads those summaries and writes the edit list: for every scene, in the
program's order, the take that best shows the scene's decisive moments.

    python3 edit_list.py take_T1.json take_T2.json take_T3.json > edit.json

18/12 (CM, Codex audit): a shot clean for 95 % of its length used to win even
when its 5 % of faults fell on the impact. The decisive moments now come first:
  1. the weight of the decisive events (K.O., big hits, jutsu launched,
     awakening, reversal, parry: ClipJudge weight >= DECISIVE) that the shot
     shows clean (the instant and SHOWN_BEFORE / SHOWN_AFTER around it inside
     one clean range) with their fighter not hidden;
  2. then the clean time, then fewer errors, then the first take given.
A scene whose decisive moment no take shows clean is listed in `reshoot`.
Summaries without a timeline (before 13/11) are ranked on clean time alone.

A summary file may hold the JSON object alone or the whole Output line.
Times: `t0`/`t1` are seconds from the take's REC (the rush, once REC is aligned
with the frame counter), `st0`/`st1` the replay clock (NDClock) when set.
"""
import json
import sys
from pathlib import Path

DECISIVE = 5.0        # ClipJudge weights: K.O. 10, hit 3 + 20 x share, jutsu launched 5, awakening 6, reversal 6, parry 4
SHOWN_BEFORE = 0.2    # the instant must be seen a little before...
SHOWN_AFTER = 0.3     # ...and after (the contact and its reaction)
HIDDEN_WORDS = ('caché',)


def load(path):
    text = Path(path).read_text(encoding='utf-8').strip()
    if '[NinjaDuelClip]' in text:
        text = text.split('[NinjaDuelClip]', 1)[1].strip()
    data = json.loads(text)
    return data.get('last', data) if isinstance(data, dict) else data


def hidden(event):
    """F4 writes what is seen of each fighter: 'Lee vu · Gaara caché (décor)'."""
    who = event.get('who') or ''
    for part in (event.get('seen') or '').split(' · '):
        if who and part.startswith(who):
            return any(word in part for word in HIDDEN_WORDS)
    return False


def decisive(take, scene):
    """The take's raw timeline events that fall in the scene and matter."""
    out = []
    for e in take.get('timeline') or []:
        if not isinstance(e, dict) or e.get('t') is None:
            continue
        if scene['t0'] <= e['t'] <= scene['t1'] and (e.get('w') or 0) >= DECISIVE:
            out.append(e)
    return out


def shown(event, clean):
    a, b = event['t'] - SHOWN_BEFORE, event['t'] + SHOWN_AFTER
    inside = any(r[0] <= a and b <= r[1] for r in clean or [])
    return inside and not hidden(event)


def judge(take, scene):
    events = decisive(take, scene)
    seen = [e for e in events if shown(e, scene.get('clean'))]
    clean_time = sum(max(0.0, r[1] - r[0]) for r in scene.get('clean') or [])
    if not scene.get('clean') and scene.get('cleanShare') is not None:
        clean_time = scene['cleanShare'] * max(0.0, scene['t1'] - scene['t0'])
    return {
        'weight': sum(e.get('w') or 0 for e in seen),
        'clean_time': clean_time,
        'moments': [{'t': e['t'], 'st': e.get('st'), 'kind': e.get('kind'), 'text': e.get('text'),
                     'shown': e in seen} for e in events],
    }


def edit_list(takes):
    order, options = [], {}
    for index, (name, take) in enumerate(takes):
        for scene in take.get('scenes') or []:
            key = scene.get('scene')
            if not key:
                continue
            if key not in options:
                order.append(key)
                options[key] = []
            options[key].append((index, name, take, scene, judge(take, scene)))
    cuts, reshoot = [], []
    for key in order:
        def score(option):
            index, _, _, scene, j = option
            return (-j['weight'], -j['clean_time'], scene.get('errors', 0), index)
        index, name, take, scene, j = min(options[key], key=score)
        any_moment = any(o[4]['moments'] for o in options[key])
        if any_moment and not any(m['shown'] for o in options[key] for m in o[4]['moments']):
            reshoot.append(key)
        cuts.append({
            'scene': key,
            'shot': scene.get('shot'),
            'take': take.get('label'),
            'file': name,
            't0': scene['t0'], 't1': scene['t1'],
            'st0': scene.get('st0'), 'st1': scene.get('st1'),
            'cleanShare': scene.get('cleanShare'),
            'clean': scene.get('clean'),
            'errors': scene.get('errors'),
            # the decisive moments of the chosen shot, and whether a viewer sees them
            'decisive': j['moments'],
            'decisiveShown': j['weight'],
            # what a viewer sees in that shot (F4's timeline, 13/11 evening)
            'timeline': scene.get('timeline') or [],
            'others': [{'shot': s.get('shot'), 'take': t.get('label'), 'cleanShare': s.get('cleanShare'),
                        'errors': s.get('errors'), 'decisiveShown': jj['weight']}
                       for i, _, t, s, jj in options[key] if i != index],
        })
    return {'scenes': cuts,
            'warnings': [c['scene'] for c in cuts if (c['cleanShare'] or 0) < 0.6],
            'reshoot': reshoot}


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    takes = [(path, load(path)) for path in argv[1:]]
    json.dump(edit_list(takes), sys.stdout, ensure_ascii=False, indent=1)
    sys.stdout.write('\n')


if __name__ == '__main__':
    main(sys.argv)
