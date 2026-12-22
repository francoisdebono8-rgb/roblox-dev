# Clip « 1V1 FOR THE LAST RAMEN. » (22/12/2026, 17,3 s)

Statut : envoyé à François, avis attendu, pas publié.

Demande (15 h 18) : des adversaires qui se battent à travers le village, sur plusieurs endroits, avec des moments drôles.

- Lieux : grande rue (stand), résidences ouest, marché, toits, château d'eau, retour dans la rue.
- Vrai moteur (`DevSceneFilm`) : le duel aux poings des résidences (parade, garde, riposte, LeafRising) et la boule de feu FireBloom. Le bol est ajouté à l'écran, sur la tête du combattant.
- Mis en scène avec nos tenues et animations : tout le reste.
- Blender : bol plein, bol vide, baguettes, stand, tabouret, trou dans le sol, yeux ronds et cri de l'avatar (`ramen_model.py`, `ramen_blender.py`, `ramen_pack.py`). La mamie vient de `cast_model.py`.
- Tournage : `NDCM_SCENE_RAMEN_FILM.luau`, `NDCM_SCENE_RAMEN_DUEL.luau`, à mettre à la suite de `NDCM_STAGE_SABRE.luau` (`mk.py` fait les changements).

## À savoir pour la prochaine fois
- Le premier effet de technique lancé après un démarrage fige l'enregistrement environ 0,3 s : jouer la scène une fois à blanc avant d'enregistrer.
- Tenue SHADOW SCOUT : à essayer en premier après le démarrage, sinon la mémoire des EditableMesh est pleine et la tenue ne se construit pas.
- `M.add` (outils Blender) retourne chaque pièce vers l'extérieur : l'intérieur d'un bol doit passer par `raw`.
