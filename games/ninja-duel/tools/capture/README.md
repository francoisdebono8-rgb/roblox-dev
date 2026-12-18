> Outils de tournage (profil CAPTURE, issue #45). État, priorités et règles : [sources actives](../../docs/active/EXECUTION_RULES.md).

# Capture — la place de tournage, construite comme les autres

La place de tournage n'est plus une copie faite à la main d'une ancienne place
de test : c'est **le quatrième profil de `build.py`**, construit depuis le même
commit que le jeu, la place de développement et la place QA.

```sh
python3 build.py              # GAME    dist/NinjaDuel.rbxlx          (ce que les joueurs ont)
python3 build.py --debug      # DEV     dist/NinjaDuel-Debug.rbxlx    (outils de dev, devcall, F6)
python3 build.py --qa         # QA      dist/NinjaDuel-QA.rbxlx       (Debug + batterie native au Play)
python3 build.py --capture    # FILM    dist/NinjaDuel-Capture.rbxlx  (Debug + outils de tournage)
```

Les quatre places embarquent **les mêmes scripts de jeu**. Leur manifeste
(`dist/*.json`) porte `profile`, `sourceCommit` (dernier commit qui a changé
`src`, `assets`, `build.py`, `vendor` ou `tools/capture` : un commit qui
n'ajoute que `dist/` ou de la doc reconstruit les mêmes octets), `headCommit`,
`sourceDirty`, `runtimeFingerprint` (le même dans les quatre profils d'un
commit) et `buildFingerprint` (propre à chaque profil). Au Play, la sortie
Studio affiche :

```
[NinjaDuel] BUILD <buildFingerprint> | RUNTIME <runtimeFingerprint> | capture @ <commit>
```

Deux prises filmées avec le même `RUNTIME` montrent le même jeu.
`tests/test_build_isolation.py` vérifie que les outils de tournage ne sont que
dans la place FILM et que les quatre profils partagent runtime et commit.

## Ce que la place FILM contient en plus de DEV

| Emplacement dans la place | Fichier source |
|---|---|
| `ReplicatedStorage.NDFactory.ClipKit` | `studio/ClipKit.client.luau` |
| `ReplicatedStorage.NDFactory.HiraishinKunai` | `studio/HiraishinKunai.luau` |
| `ServerStorage.NDFactory.ShotRunner` | `studio/ShotRunner.server.luau` |
| `ServerStorage.NDFactory.Sets` | `studio/Sets.luau` |
| `ServerStorage.NDFactory.SetSnapshot` | `studio/SetSnapshot.luau` |
| `ServerScriptService.NDFactoryBoot` (Script, Studio seulement) | `studio/NDFactoryBoot.server.luau` |
| `ReplicatedStorage.NDFactory.ClipAssist` (chargé par `Client/DevClient`) | `studio/ClipAssist.luau` : l'assistant de tournage **F4**, voir [OUTIL_TOURNAGE_F4](../../docs/tools/OUTIL_TOURNAGE_F4.md) |
| `ReplicatedStorage.NDFactory.NDReplay`, `.NDDirector`, `.ClipSight` | le replay du CM (FILM08), ses caméras et son programme, les lignes de vue qui voient les buissons : même guide |
| `ReplicatedStorage.NDFactory.ClipJudge` | ce qu'un spectateur voit d'un perso et ce qui se passe dans un match (moments forts) ; `sound_cues.py` replace les sons d'un rendu au ralenti : même guide |

`edit_list.py` : le meilleur plan de chaque scène à partir de plusieurs prises F4 (même guide).
18/12 (CM, audit Codex) : le plan choisi est d'abord celui qui montre propres les moments décisifs
(K.O., gros coups, jutsu lancé, éveil, retournement : poids ClipJudge ≥ 5, l'instant vu de 0,2 s avant
à 0,3 s après, le combattant pas caché), puis le plus propre. Une scène dont aucune prise ne montre
le moment décisif sort dans `reshoot`.

`native_take.py` (18/12) : le manifeste d'une prise verticale native (simulateur
540 × 960 + `video_capture` de Studio). Chaque image de la vidéo y est placée
sur le temps de la prise F4, celui du jeu et celui de la scène ; les temps, les
coups et le K.O. de `sceneFilm` y sont placés sur la vidéo. Tests :
`test_native_take.py`. Même guide, § 5.

C'est la disposition qu'utilisait `make_clip_place.py` de la fabrique CLIPS.
Les décors se construisent dans Studio : `require(game.ServerStorage.NDFactory.Sets).all()`.

`command-bar/` : les aides du CM à coller dans la barre de commande pendant
un Play (cadrages caméra côté client, prises dirigées côté serveur). Elles ne
sont dans aucune place. 18/12 : `NDCM_SCENEFILM_CAM.client.luau` (la caméra de
l'épisode 1, `LeeWeights` : quatre plans calés sur l'horloge `NDCamT0` de la scène,
le dernier pris face à l'avatar au moment de l'écrasement, avec une ligne de vue
dégagée) et `NDCM_SCENEFILM_TAKE.server.luau` (lance `sceneFilm` et donne
`NDCamT0`). Au montage, `tools/marketing/video/render.py` coupe la bande 9:16 de
la capture OBS (`crop`) et tient la dernière image en ralentissant (`hold`).

`video_qc.py` (18/12 : + `distinct_per_second` et `jumpy_seconds`, les secondes sous 28 images
différentes, et `phone_preview.mp4` à taille de téléphone) : prévol des vidéos (images noires ou figées possibles, planche
contact ; ne juge ni l'animation ni le combat). Demande ffmpeg/ffprobe.

## Provenance (copié le 07/11/2026, sans réécriture)

| Fichiers | Origine |
|---|---|
| `studio/*.luau` | branche `claude/ninja-duel-tutorial-v2`, commit `26008f1` (05/11, « FILM01: shot maps v2… »), dossier `games/ninja-duel/tools/marketing/factory/studio/` |
| `command-bar/*.luau`, `video_qc.py` | branche `media-clips` (historique séparé, jamais fusionné), dossier `cm_tools/` |

`studio/ShotRunner.server.luau` porte en plus la correction locale du CM
trouvée dans `ND-Clips-integ-0611` (enregistrée sur le Mac le 07/11 à 14 h 46) :
une scène lance un vrai duel d'une manche et attend la fin de son intro
(`spec.intro`, 2,9 s par défaut) au lieu de lancer le tutoriel.

Les places de tournage du Mac (`ND-Clips-v39`, `ND-Clips-integ-0611`)
contiennent une version plus ancienne de `ClipKit` et `ShotRunner` (commit
`768bbad` de la même branche) ; celles-ci sont les versions les plus récentes
de la fabrique. Le reste de la fabrique (scripts Python de montage, textes,
voix) reste sur `claude/ninja-duel-tutorial-v2` et dans le dossier média.

## Règles

- Ne jamais corriger le jeu dans la place FILM : un bug vu au tournage remonte
  à la discussion DEV avec l'heure, la ligne `[NinjaDuel] BUILD …` et la prise.
- Un outil de tournage modifié se modifie ici, puis on reconstruit avec `--capture`.
- La place FILM n'est jamais publiée.
