# Films écrits dans Blender, joués et filmés dans Studio

Chaîne de « JUST ONE HIT. » et de la série (CM, 23/12). Les chemins des scripts sont ceux du poste de travail du CM (`/home/claude/cm/serie/jNN`) : à adapter avant de les lancer.

1. `pz.py`, `act.py` : le corps R15 exact et les clips du jeu, hors de Studio. Un acteur a une ligne de temps : clips, poses, déplacements, pieds posés, mains envoyées à un endroit précis (`hand`).
2. `<film>/fight.py` : la chorégraphie. `<film>/film.py` : les plans, leurs vitesses, et `gap` (corps qui se touchent). `smooth.py` : secousses et pieds qui glissent. `chk.py` : quelques images au trait.
3. `wood.py`, `setb.py` : la forêt et le village du plan, en décor. `props.py` : parchemins, papier explosif, kunai, visages du bandit, son arbre.
4. `<film>/blend.py build` : le fichier .blend. `<film>/bake.py` le relit et en fait un module de données pour Studio.
5. `pack_ep.py` : les maillages en un module (EditableMesh). `mk.py` + `one.py` : `stage.luau` + la scène en un module. `data.py` : les données.
6. Dans Studio, en Play : importer les modules dans ReplicatedStorage, fabriquer le modèle de l'avatar (`NDCM_V_take.luau`), charger la scène, filmer au ralenti (0,3) par morceaux de moins de 30 s. **Retirer `NinjaDuelHub` côté client avant de filmer : on passe de 40 à 60 images/s.** Fenêtre visible, écran allumé.
7. `align.py` : où commence chaque prise. `<film>/edit_g.py` : pour chaque instant, la meilleure image de toutes les prises, puis textes, bulles, son et export.
