# L'atelier V6 et V7 (26/12) : menu, interface du village, combat, visages

Travail fait dans `/tmp/dz/v6` (les chemins y pointent : copier ce dossier là, `../atelier_v5` sous `/tmp/dz/v5`, `../v4` sous `/tmp/dz/v4`).
Blender en module Python (`pip install bpy`), `opencv`, `cairo`, `scipy`.

| Ordre | Fichier | Ce qu'il sort |
|---|---|---|
| 1 | `vign.py` | les six dessins du menu (kunai, rouleau, tunique, La Porte, pièces, cloche) |
| 2 | `wash.py` | les coups de pinceau, le galet, les crêtes, le lin |
| 3 | `icons6.py` | les pictogrammes du menu, du village, du combat |
| 4 | `mapill.py` | le village peint depuis son vrai plan |
| 5 | `faces6.py`, `ports.py`, `full.py` | les douze visages (`InkPictures.luau`), les bustes, les corps des maquettes |
| 6 | `reach6.py`, `poses6.py --lua` | les poses du menu (`MenuPoses.luau`) ; sans `--lua`, leur planche de contrôle |
| 7 | `art6.py` | `InkArt.luau`, `InkArt1-5.luau` : tout ce qui se dessine dans le menu et le village |
| 8 | `svg6.py` (outils), `menus6.py`, `huds6.py`, `duels6.py` | les 22 maquettes, SVG à calques et rendu |
| 9 | `powers6.py`, `tech6.py` | les dessins des techniques, puis `InkTech.luau`, `InkTech1.luau` |
| 10 | `screens7.py` | les 18 écrans à intégrer (V7), sur les captures de `cap/` |
| 11 | `library6.py` | `docs/design/systeme/` (bibliothèque, planche, jetons, mesures des maquettes) |

Une image en mémoire ne dépasse pas 1024 px de côté dans Roblox (`EditableImage`).
