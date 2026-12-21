# TOLL_814 : la prise du clip « He wants ALL my money » (CM, 21/12, 22 h 35)

François, 22 h 20 : « un peu plus d'enjeux et un chouya plus d'échanges d'attaques qui ne soit pas brouillon, qu'on identifie bien comme le coup de pied final, sinon on oublie ».
Clip : 12,4 s, sans voix. Montage : `series_edit.py`, clip `toll`. Planche : `TOLL_v4_planche.jpg`.

```
python3 tools/marketing/video/series_retake.py toll TAKE.mp4 OUT/TOLL_v4 --scene0 5.317 --events TOLL_814_events.json --cut 5.75 6.68 --cut 8.22 8.45 --cut 9.47 9.61 --cut 10.95 11.15
```

Scripts (`tools/capture/command-bar/`, à poser en ModuleScripts) : `NDCM_TOLL_TAKE.server` dans ServerStorage ; `NDCM_TOLL_LENS`, `NDCM_TOLL_DOUBLE`, `NDCM_TOLL_PURSE` (`.client`) dans ReplicatedStorage. Copie prête : `MEDIA/SERIE_AVATAR/NDCM_TOLL.rbxm` sur le Mac.

## La règle retenue
Un coup à la fois. Chacun a sa forme, son plan de profil (toujours le même côté de la rue) et un arrêt de 0,2 à 0,4 s au contact. L'enjeu est un objet qu'on suit : la bourse rouge.

## Scène (rue « Legion », écart 20, départ 3 s ; avatar : kit Lion ; bandit : kit Flashstep ; koAt 9,65 ; koHold 4,5)
| Coup | Touches (s) | Contact |
|---|---|---|
| Le bandit frappe, la bourse vole | heavy 2,4 | 2,72 |
| Salto talon | run 4,28 (0,2), jump 4,46, heavy 4,64 | 4,83 |
| Le bandit revient, l'avatar bloque | foe run 6,6 (0,75), stop 7,35, heavy 7,5 ; guard 7,4 (0,75) | 7,82 |
| Direct, puis coup qui soulève | run 8,42 (0,1), light 8,56, heavy 8,94 | 8,65 et 9,03 |
| Coup de pied final | heavy 9,75 | 10,08 (K.O.) |

Répliques : « Pay the toll. » 0,8 ; « No. » 1,8 ; « Mine now. » 3,3 ; « Toll's closed. » 11,3.
`_G.NDPurse = { theft = 2.74, belt = 4.26, beltSide = -1.2, hits = { 4.86, 9.03 }, ko = 10.07, toss = 11.9 }`

## À savoir
- Course puis coup lourd (FlyingKick) : les corps se chevauchent avant le contact, le coup ne se lit pas. Course, saut, coup lourd (salto talon) se lit très bien et envoie à 28 studs.
- Le coup qui soulève (KneeStrike) sort si le coup lourd arrive 0,38 s après le léger. À 0,47 s, c'est un coup lourd ordinaire.
- `Garment.preload()` d'abord : dans `execute_luau`, le cache de `require` est séparé, sinon l'avatar porte les anciennes pièces.
- Attendre la rue : `ContentProvider:PreloadAsync({ workspace })` puis 20 s.
- Le bandit est un double d'image (corps du joueur, vêtements superposés teints). Rien n'est changé dans le jeu.

## TOLL_822 : même scène, le chef des Brisés (22 h 57)
François a refusé le chef de gang scarabée (TOLL_815, « Non pas du tt »). Il a demandé des tenues de Naruto ; le CM ne les a pas faites et a créé un personnage original.
**Les Brisés**, clan original : tout ce qui casse est réparé à l'or. Le chef : manteau blanc ouvert, armure sombre traversée d'une fissure d'or, visage nu, cicatrice dorée, tresse cuivre, barbe courte, large lame brisée et réparée à l'or dans le dos.
- Mêmes touches, mêmes coups, mêmes coupes. `--scene0 4.155`. Planche : `TOLL_v7_planche.jpg`.
- La scène est écrite une fois : `NDCM_TOLL_SCENE.luau` (ReplicatedStorage) : `purse`, `shots`, `spec(prise)`. Changer de costume ne demande que `_G.NDLook` et une prise.
- `_G.NDLook` (client, avant les `require`) : `chief` (retenu pour le clip), `broken` (homme du clan, masque noir), `lantern` (écarté : trop rond).
- Une copie de la tête posée en chevelure recouvre le visage. Poser les cheveux en pièces simples.
- Copie prête sur le Mac : `NDCM_TOLL_CHIEF.rbxm`.
