# ONE JUTSU LEFT. (25/12) : film d'animation original, 29,4 s

Personnages, décor, techniques, musique : à nous. L'avatar (veste turquoise) contre SLY TANUKI (manteau noir, écharpe rouge).
Ce n'est pas une image du jeu : le dire dans la description.

1. `fight.py` la chorégraphie (secondes de combat) ; `kv.py out.jpg 9 1.03 4.95 ...` la montre en boîtes en quelques secondes.
2. `film.py` plans, vitesses, objectifs, visages ; `bake.py` écrit `film.npz` + `film.json` (15 s). `pz.py` lit les clips du jeu (`clips.pkl`, refait tout seul).
3. `render.py` dans Blender : `blender -b --factory-startup -P render.py -- W=1080 SPP=16 A=0 B=922 OUT=final` (aperçu : `W=270 SPP=6 STEP=3`, 1 min).
   **Un seul rendu à la fois** : trois en parallèle ont donné 9 images à l'eau verte, noire ou rose. `glitch.py` les retrouve, `jump.py` cherche les sauts et les images figées.
   `words3d.py` fabrique les mots de la fin en lettres pleines (coupe de lame) -> `words.npz`, posées derrière le héros par `render.py`.
4. `edit.py out.mp4` (`CUT` : images retirées en tête ou en queue des plans calmes) textes, son (fait en code), export ; `cover.py` la miniature.

Règles gardées : chacun frappe du côté qui ouvre sa poitrine vers nous (l'avatar à gauche, l'adversaire à droite) ; les têtes tournent un peu vers la caméra ; 3,2 à 3,6 studs entre les deux corps ; l'étoile d'un coup dure 4 à 8 images, même au ralenti.
