# L'atelier du tailleur, version de production (25-26/12)

Ce qui dessine et exporte le vestiaire du jeu. Travail fait dans `/tmp/dz/v5` (les chemins des scripts y pointent :
copier ce dossier et `../v4` là, sous `v5` et `v4`). Blender en module Python (`pip install bpy`), polices du système Lame dans `lang.py` (v4).

| Ordre | Fichier | Ce qu'il sort |
|---|---|---|
| 1 | `set5.py` | l'atelier : murs, poutres, comptoir, tatami, fenêtre (modèles) |
| 2 | `scene5.py` | la même scène avec le ninja, pour les images de maquette |
| 3 | `bake5.py W H échantillons` | l'image de l'atelier vide, vue de l'œil du jeu (`r/bake.png`, dernier rendu 2458 1214 64) |
| 4 | `room_export.py` | `src/Client/InkRoom.luau`, cette image dans le jeu |
| 5 | `export5.py` | `src/Client/AtelierData1-2.luau`, les objets (la pièce, la tringle, les pans, les rouleaux, le cintre, la tablette) |
| 6 | `ink_shapes.py`, `ink_export.py` | `InkData.luau` (alphabet Lame, pictogrammes, trait) et `InkPictures.luau` (visages, dessins sur lin) |
| 7 | `cloth5.py`, `chk5.py` | `ClothData1-4.luau`, les hauts cousus en deux moitiés (taille .2, coude .62) et leur contrôle |
| 8 | `../v4/poses3.py`, `more5.py`, `poses_more.luau` | les gestes dessinés à partir des vraies animations du jeu |
| 9 | `v5.py` | les écrans composés pour Figma |

La pièce est vraiment en 3D : l'image du rendu est reposée sur ses propres murs depuis l'œil du jeu (`from` et `seen`
dans `MeshKit`). Si l'œil bouge (`D.LOOK` dans `Dressing.luau`), refaire 3 et 4.
