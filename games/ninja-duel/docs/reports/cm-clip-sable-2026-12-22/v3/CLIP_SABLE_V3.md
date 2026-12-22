# CM : « A SAND NINJA BEAT ME. », version 3 (22/12/2026)

- Avis de François : tenues v2 refusées à 17 h 06 (« couleurs vives », « plein de détails », « va t'inspirer de ninja libre de droit ») ; planche des tenues sobres : « Bcp mieux » (17 h 16) ; combat : « + de logique je m'éloigne pr lancer la boule » (17 h 17).
- Durée 19,4 s, 1080 x 1920, 583 images, 29,4 images différentes par seconde, -14,4 LUFS, ni noir ni image figée. Avis attendu, rien n'est publié.

## Tenues (`tools/blender/clans_sobres_model.py`)
- D'après les vraies tenues de travail des shinobi (musée ninja d'Iga) : veste croisée, pantalon, cagoule, bandes. Une couleur sombre par clan : Sable brun, Tide bleu nuit avec chapeau de paille, Storm gris avec un sabre au dos.
- La veste et le pantalon sont ceux du jeu (SeriesJacket, SeriesPants), teints au moment du tournage : `dye` dans `mk.py` lit la ColorMap avec `CreateEditableImageAsync`, change la couleur pixel par pixel, puis la remet par `SurfaceAppearance.ColorMapContent`. Les coutures et les plis restent. Marche depuis la barre de commande en Play ; pas essayé dans un script du jeu.
- Matière Fabric à éviter sur les pièces ajoutées (gros tricot) : SmoothPlastic.

## Combat
- Face-à-face à distance, course, coup bloqué, mur percé, le rival est repoussé, vague lancée de loin, course sur le mur, atterrissage derrière, saut en arrière, signes, boule de feu qui traverse la ruelle.
- Vrai moteur : les blocages, et la boule de feu. Esquive vers l'arrière (`dash`, `toward = "away"`, `hold = 0.3`) : l'écart passe de 7 à 22,6 studs, puis `FireBloom` à 0,75 s, touche à 1,35 s. Entraînement : écart de 13 studs.
- Objectif « depth » (`NDCM_SCENE_SABLE_V3_DUEL.luau`) : la caméra est derrière la cible, le lanceur est de face au loin, la boule vient vers l'image.

## À savoir pour la prochaine fois
- Le personnage du joueur revient dans le décor après chaque duel : `S.pre` le retire à chaque image.
- Un autre Studio était en Play : quelques images perdues dans les vrais duels, prises choisies avec `blast.py`.
