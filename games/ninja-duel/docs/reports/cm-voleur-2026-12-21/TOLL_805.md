# TOLL_805 : la prise du clip « He wants ALL my money » (CM, 21/12, 22 h)

Clip : 9,6 s, sans voix. Montage : `series_edit.py`, clip `toll`. Journal : `TOLL_805_events.json`. Planche : `TOLL_v2_planche.jpg`.

```
python3 tools/marketing/video/series_retake.py toll TAKE.mp4 OUT/TOLL_v2 --scene0 4.148 --events TOLL_805_events.json
```

**Scripts à jour** : `~/Documents/NinjaDuel/MEDIA/SERIE_AVATAR/NDCM_TOLL.rbxm` (3 modules : NDCM_TollTake, NDCM_TollLens, NDCM_TollDouble).
Les deux fichiers `tools/capture/command-bar/NDCM_TOLL_*.luau` sont la première version. Ils restent à remplacer (liaison Mac coupée au moment du rangement).

## Scène (rue « Legion », écart 20, départ 3 s, X = 2,0)
Kit de l'avatar : Lion. Kit du bandit : Flashstep. K.O. à X+3,5, tenu 4,5 s.
- Bandit : court 0,1 (0,25 s), s'arrête 0,4, « Pay the toll. » 0,85 (1,1 s).
- Avatar : « No. » 2,0 (0,7 s), court X+0,75 (0,2 s), s'arrête X+1,0, trois coups légers X+1,2 / 1,45 / 1,7.
- Bandit : trois coups légers X+2,1 / 2,35 / 2,6, coup lourd X+3,15.
- Avatar : esquive à gauche X+3,2, revient X+3,7 (0,3 s), coup lourd X+4,0, « Toll's closed. » X+5,7 (2,5 s).

## Ce qu'il faut savoir pour la prochaine prise
- `require(game.ServerScriptService.NinjaDuelServer.Garment).preload()` d'abord. Dans `execute_luau`, le cache de `require` est séparé : sans lui, `Garment.ready` répond faux et l'avatar porte les anciennes pièces.
- Attendre la rue : `ContentProvider:PreloadAsync({ workspace })` puis 22 s. La prise 804 avait des façades vides.
- Le bandit du clip est un double d'image : le corps du joueur, veste et pantalon superposés teints, cagoule, écharpe et ceinture. Il suit l'adversaire du duel, qui est caché. Rien n'est changé dans le jeu.
- Une course même courte garde son élan : `stop` 0,15 s avant la fin garde 8 studs entre eux.
