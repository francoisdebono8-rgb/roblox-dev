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
import os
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
        # (19/12 21 h, François: « vraiment améliorer les scènes, le visuel et le
        # rendu ») the blows felt (SAND_9's events: bound 0.66, the shield breaks
        # 4.2, the heavy lands 5.28) and a sound bed under the game's own
        'shot_cuts': [0.55, 1.5, 2.3, 4.15, 6.3],
        'fx': [
            {'scene': 0.66, 'kind': 'punch', 'amp': 0.04, 'dur': 0.3},
            {'scene': 4.2, 'kind': 'punch', 'amp': 0.05, 'dur': 0.3}, {'scene': 4.2, 'kind': 'shake', 'amp': 10, 'dur': 0.25},
            {'scene': 5.28, 'kind': 'flash', 'dur': 0.1}, {'scene': 5.28, 'kind': 'punch', 'amp': 0.08, 'dur': 0.4},
            {'scene': 5.28, 'kind': 'shake', 'amp': 16, 'dur': 0.35},
        ],
        'sfx': [
            {'scene': 0.1, 'kind': 'whoosh'}, {'scene': 0.66, 'kind': 'hit'}, {'scene': 1.5, 'kind': 'pop'},
            {'scene': 2.4, 'kind': 'chidori', 'dur': 0.9}, {'scene': 4.0, 'kind': 'whoosh'}, {'scene': 4.2, 'kind': 'boom'},
            {'scene': 5.28, 'kind': 'ko'},
        ],
    },
    # (21 h, François: « la vision globale des plans, des échanges, des
    # combats ») WATCH THE SAND v2: the problem in a real exchange first (three
    # blows into the sand), then the coffin, the log, the Chidori through the
    # sand, the kick. NDCM_SERIES_TAKE « sand2 ». Not yet shot: times to set on
    # the take's events (SandShield, Bound, Substitute, Damage).
    'sand2': {
        # (21 h 51, François: the 0:02 drop; « intègre au plan ») the problem as
        # the first image: the fist on the sand, close, already pushing in; a
        # hook that states the problem, not an order; a blow on image 0
        'hook': 'His sand stops everything', 'chakra': 'Lightning', 'start': 0.12, 'start_at_event': 'SandShield',
        'end_line': 3.5, 'line_read': 4.6,
        'hook_y': 200, 'hook_until': 1.0, 'keys_y': 330,
        'keys': [
            {'scene': 2.47, 'kb': ['Q'], 'pad': ['○'], 'label': 'SUBSTITUTION'},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 0.95,
        'shot_cuts': [1.1, 1.7, 2.55, 3.3, 5.02, 5.35, 6.6],
        'fx': [
            {'scene': 0.2, 'kind': 'punch', 'amp': 0.03, 'dur': 0.2}, {'scene': 0.5, 'kind': 'punch', 'amp': 0.03, 'dur': 0.2},
            {'scene': 0.8, 'kind': 'punch', 'amp': 0.04, 'dur': 0.25}, {'scene': 1.66, 'kind': 'punch', 'amp': 0.04, 'dur': 0.3},
            {'scene': 5.1, 'kind': 'punch', 'amp': 0.05, 'dur': 0.3}, {'scene': 5.1, 'kind': 'shake', 'amp': 10, 'dur': 0.25},
            {'scene': 6.2, 'kind': 'flash', 'dur': 0.1}, {'scene': 6.2, 'kind': 'punch', 'amp': 0.08, 'dur': 0.4},
            {'scene': 6.2, 'kind': 'shake', 'amp': 16, 'dur': 0.35},
        ],
        'sfx': [
            {'scene': 0.2, 'kind': 'hit'}, {'scene': 0.5, 'kind': 'hit'}, {'scene': 0.8, 'kind': 'hit'},
            {'scene': 1.1, 'kind': 'whoosh'}, {'scene': 1.66, 'kind': 'hit'}, {'scene': 2.5, 'kind': 'pop'},
            {'scene': 3.3, 'kind': 'chidori', 'dur': 0.9}, {'scene': 4.9, 'kind': 'whoosh'}, {'scene': 5.1, 'kind': 'boom'},
            {'scene': 6.2, 'kind': 'ko'},
        ],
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
        # v6 (20/12, UP_31, HallAlley): François, 13 h 46 « un petit affrontement
        # au début, notre perso monte le mur en courant face au mur, qu'il aille
        # tout en haut du bâtiment en regardant Lee, active son Chidori et lui
        # fonce dessus ». He strikes, Lee parries, Lee's string and whirlwind
        # (« Too slow! »), the sprint up the 51-stud wall facing it (Lee far
        # enough off that he never turns on the way: Motor's StandFace, 40), over
        # onto the roof, he turns to Lee, the Chidori up there (« Up here. »), he
        # steps off and dives onto Lee (released under 44 studs: the dive's
        # window is 0.5 s at 88 studs/s), K.O., « Always look up. »
        # v7 (14 h 20, to shoot after INBOX-CM-WALLRUN): Lee's beating on 2.8 s, the
        # hook low in the cold open (14 h 05: « le titre masque la bulle »)
        'hook': 'Lee was too fast', 'chakra': 'Lightning', 'start': 0.0, 'end_line': 9.4, 'line_read': 1.8,
        'cold_open': {'from': 7.3, 'to': 7.8, 'event': 'TechniqueResolved', 'before': -0.25, 'after': 0.2},
        'hook_y': 1150, 'hook_until': 0.5, 'keys_y': 1450, 'cta_top': 1480,
        'keys': [
            {'scene': 3.05, 'kb': ['CTRL', '+', 'W'], 'pad': ['L3', '+', 'L'], 'label': 'WALL RUN'},
            {'scene': 7.0, 'kb': ['2', '>', 'LMB'], 'pad': ['R1', '+', '△', '>', '□'], 'label': 'CHIDORI DIVE'},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.2,
        'shot_cuts': [1.6, 3.0, 6.6, 8.0, 9.0],
        'fx': [
            {'scene': 8.55, 'kind': 'flash', 'dur': 0.1}, {'scene': 8.55, 'kind': 'punch', 'amp': 0.08, 'dur': 0.4},
            {'scene': 8.55, 'kind': 'shake', 'amp': 16, 'dur': 0.35},
        ],
        'sfx': [
            {'scene': 2.82, 'kind': 'whoosh'}, {'scene': 7.0, 'kind': 'chidori', 'dur': 0.6},
            {'scene': 8.0, 'kind': 'whoosh'}, {'scene': 8.55, 'kind': 'ko'},
        ],
    },
    # (20/12, 19 h 20, François: « un concept et une scène qui reprend ce que
    # Kakashi Itachi a su faire », published tonight) COPY THAT, in the Ichiraku
    # street (Legion: sunlit, warm stone, lanterns): the avatar (Lion) breathes
    # his Great Fireball, Kakashi's Sharingan copies it (Copy: the jutsu cast in
    # front of him is his next) and breathes it back, « Thanks for the jutsu. »,
    # the blast; (20/12 19 h 48, François: « marre que mon perso use chidori »,
    # « la technique des chiens de kakashi ne passe pas en vidéo ») his Lightning
    # Cut, tantô drawn, through the avatar; the avatar's Wire Trap binds him and
    # a Katon runs the wire (Dragon Flame), K.O., « Copy that. ». The lessons of
    # Itachi vs Kakashi: bright colours, both big in the lens, a strong effect
    # every 1-2 s, a real exchange both ways. Scene: CM's command bar (README of
    # the series, « COPY THAT »). The scene seconds below are take WIRE_7's (1.2 s
    # of face-off, fireball 1.21, copy cast 2.21, Kakashi's run 3.6, wire 4.16,
    # fire 4.76, K.O. 5.36, « Copy that. » 6.76).
    'copy': {
        # (21 h 15, François: « montre-le plus large, la vidéo doit réellement
        # faire 12 s ; ils se battent un peu au début, j'envoie ma boule de feu, il
        # la copie puis l'esquive, me la renvoie, je me la prends, quand je me
        # relève je lui lance direct le fil enflammé ») Take FIGHT_2: face-off and
        # run-in, an exchange (his knee blocked, a clash), the avatar steps back,
        # his Great Fireball seen wide over Kakashi's shoulder (the red beam, the
        # dodge), the copy breathed back seen over the avatar's shoulder (« Thanks
        # for the jutsu. », the hit), the avatar gets up and wires him out of his
        # eye's reach, the fire runs the wire, K.O., « Copy that. ». Two holds: the
        # beam on the avatar, the wire taut. (21 h 27, « juste la fluidité du
        # combat ») take FIGHT_5: the fight's lens stays on its side of the street
        # and steps back as they part (fixedSide, fit): no cut in the fight. 12.0 s.
        'hook': 'He copies everything', 'chakra': 'Fire', 'start': 0.08, 'end_line': 8.88, 'line_read': 1.82,
        'hook_y': 330, 'hook_until': 0.85, 'keys_y': 222, 'cta_top': 1480,
        'keys': [
            {'scene': 5.83, 'kb': ['3', '>', '1'], 'pad': ['R1', '+', '○', '>', 'R1', '+', '□'], 'label': 'DRAGON FLAME'},
        ],
        'holds': [
            {'event': 'Copied', 'after': 0.24, 'dur': 0.6, 'push': 0.08},
            {'event': 'WireBind', 'after': 0.3, 'dur': 0.6, 'push': 0.06},
        ],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.4,
        'shot_cuts': [0.95, 2.95, 4.35, 5.5, 6.15, 7.85, 8.87],
    },
    'minato': {
        # (21/12 00 h 19, François: « que cela fasse scène de film et que chaque
        # élément soit cohérent : si Minato fonce dessus c'est parce qu'il ne le
        # voit pas, les plans doivent être adaptés » ; 00 h 35 « j'aimais bien
        # qu'il y ait plusieurs coups et que ce soit vivant, ça doit juste être
        # mieux réalisé » ; 00 h 39 « mon perso éloigné de Minato au moment final
        # de lancer sa boule de feu, qu'on la voie mieux » ; 00 h 40 « pense à des
        # changements de POV ») Take MINATO_711 (NDCM_MINATO_TAKE): Minato sprints
        # at us (telephoto), flash, the blow in the back; the avatar's three blows
        # land (his face), Minato's three answer (his face); the avatar charges,
        # Minato vanishes under the heavy and strikes from behind again; he backs
        # off; the wire seen from above lands BEHIND him, he never turns round;
        # « Too slow. » eyes on the avatar; his own view: only the avatar, no
        # wire; at the wire, low, he runs into it (the pulse drops, a heartbeat,
        # the hold on the wire round his legs); the fire runs the whole wire seen
        # from above, 17 studs from the stake to him; « Watch your step. »
        'hook': 'Can my Roblox avatar beat MINATO?', 'chakra': 'Lightning', 'start': 0.25, 'end_line': 9.85, 'line_read': 1.5,
        'hook_y': 230, 'hook_until': 1.5, 'keys_y': 200, 'cta_top': 1480,
        'keys': [
            {'scene': 8.17, 'kb': ['3', '>', '1'], 'pad': ['R1', '+', '○', '>', 'R1', '+', '□'], 'label': 'TRIPWIRE'},
        ],
        'holds': [
            {'event': 'TripwireBind', 'after': 0.05, 'dur': 0.6, 'push': 0.06},
        ],
        'quiet': [[6.45, 7.8]],
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'FOLLOW FOR MORE', 'key_dur': 1.4,
        'shot_cuts': [0.93, 1.61, 2.45, 3.30, 4.57, 5.47, 6.45, 7.30, 7.56, 8.05, 9.86],
    },

    'toll': {
        # (21/12 22 h 03, François: « un clip qu'on a l'habitude de sortir, avec
        # notre avatar qui se bat avec une petite mise en scène », no voice ;
        # 22 h 20 « un peu plus d'enjeux et un chouya plus d'échanges d'attaques,
        # pas brouillon, qu'on identifie bien comme le coup de pied final, sinon
        # on oublie ») Take TOLL_814: an original bandit asks for the toll, « No. »,
        # his blow sends the avatar's purse into his hand (« Mine now. »); then one
        # blow at a time, each with its own shape, its own shot from the side and a
        # short hold on the contact: the salto heel, the bandit's charge blocked,
        # the counter that lifts him, the last kick; the purse flies back,
        # « Toll's closed. ». The purse says the stake at every moment.
        'hook': 'He wants ALL my money', 'chakra': 'Earth', 'start': 0.09, 'end_line': 11.3, 'line_read': 1.2,
        'hook_y': 1300, 'hook_until': 1.6, 'cta_top': 1480, 'dedupe': True,
        'keys': [],
        'holds': [
            {'scene': 2.87, 'dur': 0.3, 'push': 0.05}, {'scene': 4.9, 'dur': 0.28, 'push': 0.06},
            {'scene': 7.88, 'dur': 0.22, 'push': 0.05}, {'scene': 9.2, 'dur': 0.22, 'push': 0.05},
            {'event': 'ko', 'after': 0.1, 'dur': 0.4, 'push': 0.07},
        ],
        'quiet': [[1.79, 2.6]],
        'sfx_extra': [
            {'scene': 2.78, 'kind': 'coins'}, {'scene': 3.24, 'kind': 'coins'}, {'scene': 4.5, 'kind': 'whoosh'}, {'scene': 4.88, 'kind': 'coins'},
            {'scene': 6.75, 'kind': 'whoosh'}, {'scene': 7.82, 'kind': 'ting'}, {'scene': 9.06, 'kind': 'coins'},
            {'scene': 10.15, 'kind': 'coins'}, {'scene': 10.35, 'kind': 'coins'}, {'scene': 11.24, 'kind': 'coins'},
        ],
        'notes': [{'scene': 2.95, 'text': '-300 coins', 'dur': 1.1, 'hot': '-300'}, {'scene': 10.22, 'text': '+300 coins', 'dur': 0.7, 'hot': '+300'}],
        'notes_y': 1440,
        'typo': 'v3', 'cta_kicker': 'SOON ON ROBLOX', 'cta_line': 'PAY OR FIGHT?',
        'shot_cuts': [0.80, 1.79, 2.37, 3.25, 4.27, 5.14, 6.70, 7.37, 8.45, 9.61, 11.14],
    },
}
HOOK_UNTIL = 1.2   # the hook stays over the first line, then leaves the picture to the action
CTA_FOR = 1.6      # the series' call to play: the last seconds, over the moving image
POP = 0.25         # the bubble's pop, before its words can be read


def sound_bed(path, total, cuts_out, sfx_out, seed=7, quiet=None):
    """(19/12 21 h) An original bed under the game's own sound (no licence to
    check): a light taiko pulse at 150 bpm, a whoosh into each cut, and the
    clip's accents (video.py's synth: taiko, impact, whoosh, zap)."""
    import numpy as np
    import series_sound as V
    np.random.seed(seed)
    buf = np.zeros(int(V.SR * (total + 0.5)))
    beat = V.beat_track(total + 0.5, bpm=150, start=0.0, stop=total) * 0.35
    # (21/12, MINATO) suspense: in a quiet window the pulse drops out (40 ms
    # fades) and a heartbeat speeds up under the game's own sound
    gain = np.ones(len(beat))
    for qa, qb in (quiet or []):
        a, b = int(qa * V.SR), int(qb * V.SR)
        f = int(0.04 * V.SR)
        gain[a:b] = 0.0
        gain[max(0, a - f):a] = np.linspace(1, 0, a - max(0, a - f))
        gain[b:b + f] = np.linspace(0, 1, len(gain[b:b + f]))
    buf += beat * gain

    def at(t, snd, g=1.0):
        V.add(buf, snd * g, max(0, int(t * V.SR)))
    for qa, qb in (quiet or []):
        t, step = qa + 0.05, 0.5
        while t < qb - 0.15:
            at(t, V.heartbeat(), 0.8)
            t += step
            step = max(0.3, step * 0.85)
    # (21 h 51) a blow on image 0: the sound says something happens before the eye does
    at(0.0, V.impact(0.9), 0.9)
    at(0.0, V.taiko(0.5, 60), 0.8)
    for c in cuts_out:
        at(c - 0.14, V.whoosh(0.22), 0.35)
    for e in sfx_out:
        t, k = e['at'], e['kind']
        if k == 'whoosh':
            at(t, V.whoosh(0.4), 0.6)
        elif k == 'hit':
            at(t, V.taiko(0.45, 75), 0.9)
        elif k == 'pop':
            at(t, V.taiko(0.25, 160), 0.7)
            at(t, V.whoosh(0.3, up=False), 0.4)
        elif k == 'chidori':
            n = 0.0
            while n < e.get('dur', 0.8):
                at(t + n, V.zap(0.35), 0.45)
                n += 0.12
        elif k == 'boom':
            at(t, V.impact(1.0), 0.9)
        elif k == 'ting':
            at(t, V.ting(), 0.55)
        elif k == 'coins':
            # (21/12, TOLL) a purse of coins: small bright rings close together
            for i, f in enumerate((3150, 3900, 3450, 4300)):
                at(t + i * 0.055, V.ting(0.3, f), 0.42 - 0.06 * i)
        elif k == 'flashstep':
            at(t, V.zap(0.25), 0.4)
            at(t, V.whoosh(0.3), 0.6)
        elif k == 'ko':
            at(t, V.impact(1.6), 1.2)
            at(t, V.taiko(1.0, 45), 1.0)
    at(total - 1.6, V.taiko(0.8, 55), 0.6)   # the end card lands
    V.write_wav(path, buf)


def from_events(c, result):
    """(19/12 21 h 20, « que ça soit rapide ») The blows felt where the take says
    they happened: sceneFilmResult's events and K.O. replace the clip's guessed
    fx/sfx. Sand that stops a blow and a blow that lands: a small punch and a
    hit; a bind: a punch; the Chidori cast: its crackle until it is formed; a
    dive or a substitution: their sound; the K.O.: flash, punch, shake, boom."""
    ev = sorted((e for e in (result.get('events') or {}).values()), key=lambda e: e.get('since', 0))
    ko = (result.get('ko') or {}).get('since')
    fx, sfx = [], []
    cast = None
    for e in ev:
        t, k = e.get('since', 0), e.get('event', '')
        if ko is not None and abs(t - ko) < 0.05 and k == 'Damage':
            continue
        if c.get('dedupe') and k in ('Damage', 'GuardHit') and any(abs(x['scene'] - t) < 0.03 for x in fx):
            continue  # one contact, one hit felt (a blocked blow says it three times)
        if k in ('SandShield', 'Damage', 'GuardHit'):
            fx.append({'scene': t, 'kind': 'punch', 'amp': 0.03, 'dur': 0.2})
            sfx.append({'scene': t, 'kind': 'hit'})
        elif k.startswith('Bound') or k == 'Bind':
            fx.append({'scene': t, 'kind': 'punch', 'amp': 0.04, 'dur': 0.3})
            sfx.append({'scene': t, 'kind': 'hit'})
        elif k == 'Cast:Chidori':
            cast = t
        elif k == 'TechniqueResolved' and cast is not None:
            sfx.append({'scene': cast, 'kind': 'chidori', 'dur': max(0.3, t - cast + 0.3)})
            cast = None
        elif k == 'Copied' and e.get('who') == 'foe' and not any(x.get('copied') for x in fx):
            fx.append({'scene': t + 0.05, 'kind': 'punch', 'amp': 0.05, 'dur': 0.35, 'copied': True})
            sfx.append({'scene': t, 'kind': 'whoosh'})
        elif k == 'WireBind' or k == 'WirePin':
            fx.append({'scene': t, 'kind': 'punch', 'amp': 0.04, 'dur': 0.3})
            sfx.append({'scene': t, 'kind': 'hit'})
        elif k == 'Cast:LightningStrike':
            # (21/12, MINATO) the Yellow Flash: a crackle and the rush of air
            sfx.append({'scene': t, 'kind': 'flashstep'})
        elif k == 'Tripwire':
            sfx.append({'scene': t, 'kind': 'ting'})
        elif k == 'TripwireBind':
            sfx.append({'scene': t, 'kind': 'ting'})
        elif k == 'Dodge' and c.get('dodge_whoosh'):
            sfx.append({'scene': t, 'kind': 'whoosh'})
        elif k == 'Cast:LightningCut':
            sfx.append({'scene': t, 'kind': 'chidori', 'dur': 0.35})
        elif k in ('WallDive', 'Release:Chidori', 'TeleportShort', 'Teleport'):
            sfx.append({'scene': t, 'kind': 'whoosh'})
        elif k == 'Cast:PhoenixFlower' or k == 'Cast:FireBloom':
            sfx.append({'scene': t, 'kind': 'whoosh'})
        elif k == 'Substitute' or k.startswith('Substitut'):
            sfx.append({'scene': t, 'kind': 'pop'})
    if ko is not None:
        fx += [{'scene': ko, 'kind': 'flash', 'dur': 0.1}, {'scene': ko, 'kind': 'punch', 'amp': 0.08, 'dur': 0.4},
               {'scene': ko, 'kind': 'shake', 'amp': 16, 'dur': 0.35}]
        sfx.append({'scene': ko, 'kind': 'ko'})
    sfx += c.get('sfx_extra', [])
    out = {**c, 'fx': fx or c.get('fx'), 'sfx': sfx or c.get('sfx')}
    # (21 h 51) the opening placed on the take: the first blow, or the image of the end
    first = {}
    for e in ev:
        first.setdefault(e.get('event', ''), e.get('since', 0))
    if c.get('start_at_event') in first:
        out['start'] = max(0.0, first[c['start_at_event']] - 0.08)
    if ko is not None:
        first['ko'] = ko
    if c.get('holds'):
        out['holds_at'] = [{**h, 'scene': first[h['event']] + h.get('after', 0.0)} if 'event' in h else h
                           for h in c['holds'] if 'scene' in h or h.get('event') in first]
    if c.get('notes'):
        out['notes'] = [{**n, 'scene': first[n['event']] + n.get('after', 0.0)} if 'event' in n else n
                        for n in c['notes'] if 'scene' in n or n.get('event') in first]
    co = c.get('cold_open')
    if co and co.get('event') in first:
        t = first[co['event']]
        out['cold_open'] = {**co, 'from': t + co.get('before', -0.1), 'to': t + co.get('after', 0.3)}
    return out


def build(name, src, scene0, cuts, result=None):
    c = CLIPS[name]
    if result:
        c = from_events(c, result)
    end = c['end_line'] + POP + c['line_read']
    cuts = sorted(cuts)
    # (21 h 51, François: the 0:02 drop) a cold open: the clip's strongest image
    # first (scene `from` to `to`), then the story from its start
    co = c.get('cold_open')
    co_dur = (co['to'] - co['from']) if co else 0.0

    # (20 h 49, François: « rajoute 2 s de contexte ») a hold: the image of scene
    # second `scene` held `dur` s with a push-in, the time to read what happens
    holds = sorted(c.get('holds_at') or [], key=lambda h: h['scene'])

    def out_time(s):  # scene second -> output second, the cut spans removed, the holds added
        t = s
        for a, b in cuts:
            if s >= b:
                t -= b - a
            elif s > a:
                t -= s - a
        return t + co_dur + sum(h['dur'] for h in holds if h['scene'] < s)

    first = c.get('start', 0.0)  # the scene second the clip opens on
    cuts = [(0.0, first)] + cuts if first > 0 else cuts
    spans, start = [], 0.0
    for a, b in cuts:
        spans.append((start, a))
        start = b
    spans.append((start, end))
    clips = []
    for a, b in spans:
        if b - a <= 0.05:
            continue
        lead = 0.03
        for h in holds:
            if a < h['scene'] < b:
                clips.append({'src': src, 'in': round(scene0 + lead + a, 3), 'out': round(scene0 + h['scene'], 3),
                              'hold': h['dur'], 'push': h.get('push', 0.08)})
                a, lead = h['scene'], 0.0
        clips.append({'src': src, 'in': round(scene0 + lead + a, 3), 'out': round(scene0 + b, 3)})
    if co:
        clips.insert(0, {'src': src, 'in': round(scene0 + co['from'], 3), 'out': round(scene0 + co['to'], 3)})
    total = out_time(end)
    extra = {}
    if c.get('fx'):
        extra['fx'] = [{**{k: v for k, v in e.items() if k != 'scene'}, 'at': round(out_time(e['scene']), 3)} for e in c['fx']]
        extra['look'] = {'sharpen': 0.55, 'contrast': 0.12, 'saturation': 0.15, 'vignette': 0.22}
    if c.get('sfx'):
        wav = os.path.splitext(os.path.abspath(src))[0] + f'_{name}_bed.wav'
        sound_bed(wav, total, [out_time(x) for x in c.get('shot_cuts', [])],
                  [{**e, 'at': out_time(e['scene'])} for e in c['sfx']],
                  quiet=[(out_time(a), out_time(b)) for a, b in c.get('quiet', [])])
        extra['music'] = {'src': wav, 'gain_db': -9, 'start': 0.0}
    return {
        'fps': 30,
        **extra,
        **({'typo': c['typo']} if 'typo' in c else {}),
        'clips': clips,
        'hook': {'text': c['hook'], 'chakra': c['chakra'], 'until': c.get('hook_until', HOOK_UNTIL), 'animate': False, 'y': c.get('hook_y', 1300)},
        'keys': [{'at': round(out_time(k['scene']), 3), 'kb': k['kb'], 'pad': k['pad'], 'label': k['label'], 'dur': c.get('key_dur', 1.5),
                  'chakra': c['chakra'], 'y': c.get('keys_y', 1250)} for k in c['keys']],
        'notes': [{'at': round(out_time(n['scene']), 3), 'text': n['text'], 'dur': n.get('dur', 1.2), 'hot': n.get('hot'),
                   'chakra': c['chakra'], 'y': c.get('notes_y', 290)} for n in c.get('notes', []) if 'scene' in n],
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
    p.add_argument('--events', help="the take's sceneFilmResult JSON: the blows felt where they happened")
    a = p.parse_args(argv)
    result = json.load(open(a.events)) if a.events else None
    json.dump(build(a.clip, a.src, a.scene0, [tuple(x) for x in a.cut], result), sys.stdout, ensure_ascii=False, indent=1)
    print()


if __name__ == '__main__':
    main(sys.argv[1:])
