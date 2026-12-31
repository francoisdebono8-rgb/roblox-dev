# Les vêtements du DESIGN sur le corps unique (27/12)

Les six hauts de `Client/Cloth` (tunique, col haut, veste, haori, gi, col roulé), cousus sur le corps des combattants (`Server/World.RIG`), et un banc qui les fait bouger sans Studio.

| Ordre | Fichier | Ce qu'il fait |
|---|---|---|
| 1 | `poses.luau` (`lune run`, depuis `games/ninja-duel`) | lit les vraies animations du jeu et la garde-robe, dans `/tmp/cz` |
| 2 | `coudre.py` | simule le tissu sur le corps unique (Blender, 90 s) |
| 3 | `alleger.py` | le rend léger ; `--poser` écrit `src/Client/ClothData1..n` |
| 3 bis | `coins.py --poser` | (31/12) aux épaules, la pointe du corps en blocs sortait du tissu : un point de peau. À relancer après `alleger.py --poser` |
| 4 | `mesurer.py avant` puis `apres` | 82 animations, 8 instants, 4 côtés : la peau qui dépasse, les cuisses qui traversent |
| 5 | `planche.py` | les deux planches avant / après |

Avant : `mkdir -p /tmp/dz/v4 /tmp/cz`, copier `tools/design/v4/*` dans `/tmp/dz/v4` et `tools/design/v4/cloth.py` dans `/tmp/dz`.
`cloth_std.json` (l'« avant ») se lit sur la branche commune d'avant la pose : `alleger.py --poser` remplace ces données.

**Ce que le banc ne montre pas** : la lumière du jeu, la vraie tête et les vrais cheveux, l'ajustement de `Client/OutfitFit` sur les anciens corps. Il retrouve le trou dans le dos que l'ANIMATEUR a filmé le 26/12, au même endroit et dans les mêmes gestes.
