#!/usr/bin/env python3
"""(19/12, CM) The edit of one clip of the series « YOUR AVATAR CAN DO THIS »
(docs/reports/cm-serie-avatar-2026-12-19), written from the scene's own clock.

A take of NDCM_SERIES_TAKE is one continuous native capture whose shots are cut
by NDCM_SHOTS on the scene's clock. So the edit is the take from scene 0 to the
end of the avatar's line, with no hold (the clip loops: its last line answers
its first), the hook on image 0, the real keys at the moments the avatar uses
them, and the series' call to play over the last seconds.

    python3 series_edit.py floor TAKE.mp4 SCENE0 [--cut A B ...] > edit.json
    python3 render.py edit.json out.mp4

SCENE0: the video second where scene 0 is (the first cut of the take, after the
sync flash: tools/capture cut detection, or the frame where S1 starts).
--cut A B: drop scene seconds A to B (e.g. dust that fills the lens); keys and
the end move with it.
"""
import argparse
import json
import sys

# Keys: Shared/Controls (keyboard / pad labels) and the kits (Fighters,
# SealJutsu, ChakraMoves). A seal jutsu is C held then two signs of 1-4; on the
# pad L2 + R1 held then two of □ △ ○ ×. '>' reads "then".
CLIPS = {
    'floor': {
        # (19/12 17 h, FLOOR_15, François: « au début on voit pas bien nos
        # personnages ») it opens on the avatar making his clones (scene 0.1),
        # the hook at the top over the ground, the keys at the bottom
        'hook': 'Watch the floor', 'chakra': 'Wind', 'start': 0.0, 'end_line': 5.95, 'line_read': 2.85,
        # (v1) the hook ends with the avatar's shot (S1's bubble is at the top); (v2)
        # his bubble lasts 1.3 s (FLOOR_16), then the call to play takes its place
        'hook_y': 200, 'hook_until': 0.85, 'keys_y': 330,
        # (17 h 26, François: « trop de touches, choisir une seule ») one combo: the
        # floor clone, on the keyboard
        'keys': [
            {'scene': 1.95, 'kb': ['C', '+', '1', '>', '2'], 'pad': ['L2', '+', 'R1', '+', '□', '>', '△'], 'label': 'SHADOW CLONE: AMBUSH'},
        ],
        'typo': 'v3',
    },
    # (19/12 evening) clips 2 and 3 from the stats of the first two: most
    # viewers leave at 0:02, so the hook lasts 0.6 s over an action already
    # under way and the blow that pays comes before 2 s; one key (François,
    # 17 h 26); the game is not on Roblox in this version yet (François, 18 h 45:
    # no publication for now), so the end says SOON and asks to follow.
    'sand': {
        # (SAND_9, 10 s: François 19 h 29, « on va rallonger les 2 clips à 10
        # secondes ») Gaara's cast on image 0, the capture held, the swap at
        # scene 1.5, the K.O. at 5.3, the avatar standing to the end
        # (19 h 49, François: « la fin où le personnage fait rien est un peu trop
        # longue », « pourquoi partie 3 ? ») the clip ends as Gaara lands, the
        # end card over his flight; FOLLOW FOR MORE
        'hook': 'Watch the sand', 'chakra': 'Lightning', 'start': 0.1, 'end_line': 2.7, 'line_read': 4.75,
        'hook_y': 200, 'hook_until': 0.6, 'keys_y': 330,
        'keys': [
            {'scene': 1.47, 'kb': ['Q'], 'pad': ['○'], 'label': 'SUBSTITUTION'},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.2,
    },
    'find': {
        # (FIND_10, 19 h 49, François: « tout est à revoir » : the fireball, the
        # context, the end and the finish not understood) the Plaza (light);
        # a high shot from the avatar's side: Sasuke's « Too slow. », his
        # fireball down the frame, the avatar gone, the fire on the empty
        # place, the avatar already behind him; side on, the earth hand buries
        # him; he is thrown out and lands, knocked out; the avatar answers
        # « Too slow. ». Hook and key low: Sasuke is at the top of the high shot.
        'hook': 'Watch his feet', 'chakra': 'Earth', 'start': 0.0, 'end_line': 5.9, 'line_read': 2.95,
        'hook_y': 1500, 'hook_until': 0.6, 'keys_y': 1500,
        'keys': [
            {'scene': 2.0, 'kb': ['C', '+', '2', '>', '3'], 'pad': ['L2', '+', 'R1', '+', '△', '>', '○'], 'label': 'DOTON: HEADHUNTER'},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.6,
    },
    # (19/12 20 h 40, LOOK UP v2, board PLANCHE_LOOK_UP; replaces « find ») Lee's
    # Dynamic Entry on image 0 (the problem: too fast), the avatar thrown toward
    # the Hyūga hall, the climb, the Chidori on the wall, the dive, the K.O.,
    # « Always look up. ». One combo (François, 17 h 26): the Chidori on the
    # wall then the click, at the charge. The hook at the top: Lee leaps at
    # the lens low in the frame. Timings: first guesses until the first take.
    'up': {
        'hook': 'Look up', 'chakra': 'Lightning', 'start': 0.0, 'end_line': 4.4, 'line_read': 1.5,
        'hook_y': 200, 'hook_until': 0.6, 'keys_y': 330,
        'keys': [
            {'scene': 2.3, 'kb': ['2', '>', 'LMB'], 'pad': ['R1', '+', '△', '>', '□'], 'label': 'WALL CHIDORI'},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.4,
    },
}
HOOK_UNTIL = 1.2   # the hook stays over the first line, then leaves the picture to the action
CTA_FOR = 1.6      # the series' call to play: the last seconds, over the moving image
POP = 0.25         # the bubble's pop, before its words can be read


def build(name, src, scene0, cuts):
    c = CLIPS[name]
    end = c['end_line'] + POP + c['line_read']
    cuts = sorted(cuts)

    def out_time(s):  # scene second -> output second, the cut spans removed
        t = s
        for a, b in cuts:
            if s >= b:
                t -= b - a
            elif s > a:
                t -= s - a
        return t

    first = c.get('start', 0.0)  # the scene second the clip opens on
    cuts = [(0.0, first)] + cuts if first > 0 else cuts
    spans, start = [], 0.0
    for a, b in cuts:
        spans.append((start, a))
        start = b
    spans.append((start, end))
    clips = [{'src': src, 'in': round(scene0 + 0.03 + a, 3), 'out': round(scene0 + b, 3)} for a, b in spans if b - a > 0.05]
    total = out_time(end)
    return {
        'fps': 30,
        **({'typo': c['typo']} if 'typo' in c else {}),
        'clips': clips,
        'hook': {'text': c['hook'], 'chakra': c['chakra'], 'until': c.get('hook_until', HOOK_UNTIL), 'animate': False, 'y': c.get('hook_y', 1300)},
        'keys': [{'at': round(out_time(k['scene']), 3), 'kb': k['kb'], 'pad': k['pad'], 'label': k['label'], 'dur': c.get('key_dur', 1.5),
                  'chakra': c['chakra'], 'y': c.get('keys_y', 1250)} for k in c['keys']],
        'end': {'at': round(max(0.0, total - CTA_FOR), 3), 'style': 'cta', 'chakra': c['chakra'], 'line': c.get('cta_line', 'FREE ON ROBLOX'),
                'kicker': c.get('cta_kicker', 'YOUR AVATAR CAN DO THIS'), **({'top': c['cta_top']} if 'cta_top' in c else {})},
        'loudness': -14,
    }


def main(argv):
    p = argparse.ArgumentParser()
    p.add_argument('clip', choices=sorted(CLIPS))
    p.add_argument('src')
    p.add_argument('scene0', type=float)
    p.add_argument('--cut', nargs=2, type=float, action='append', default=[], metavar=('A', 'B'))
    a = p.parse_args(argv)
    json.dump(build(a.clip, a.src, a.scene0, [tuple(x) for x in a.cut]), sys.stdout, ensure_ascii=False, indent=1)
    print()


if __name__ == '__main__':
    main(sys.argv[1:])
