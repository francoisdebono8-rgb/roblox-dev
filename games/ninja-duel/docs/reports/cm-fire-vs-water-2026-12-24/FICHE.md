# « FIRE VS WATER. » : le vrai jeu, tout en action (CM, 24 et 25/12)

## État
- **Version 2 envoyée à François le 25/12 en début d’après-midi.** Son avis est attendu ; rien n'est publié sans son clic.
- Son retour sur la version 1 (25/12, 13 h 24) : « beaucoup, beaucoup mieux », mais les échanges de techniques se voyaient mal. Le feu lancé en l'air devait descendre sur l'ennemi, le dragon contre le feu était confus, et la dernière boule de feu ne se voyait pas assez.
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_FIRE_VS_WATER/`. Miniature et titre inchangés, une ligne de la description complétée.

## Ce qu'on voit (18 s)
1. **Gardé de la version 1 (0 à 6,9 s).** Un ninja sur le toit saute et frappe l'avatar ; la poursuite par le mur, les toits et l'eau (`WATCH THE ROOF.`, `RUN UP WALLS.`, `RUN ON WATER.`).
2. **Refilmé.** Le ninja fait ses signes, le dragon part, l'avatar saute, le dragon passe sous ses pieds (`DODGE DRAGONS.`).
3. Vus de côté tous les deux : l'avatar en haut crache le feu, la boule descend et touche le ninja sur l'eau (`SPIT FIRE.`).
4. Le ninja relance son dragon, l'avatar prend son souffle, la boule de feu et la gueule du dragon se rencontrent, puis la vapeur (`FIRE VS WATER.`).
5. Le ninja frappe, il ne reste qu'une bûche ; l'avatar revient et place trois coups, le dernier l'envoie en l'air (`SWAP WITH A LOG.`).
6. La dernière boule de feu : à sa bouche, puis de côté tout le long de sa course, puis au contact, l'explosion, K.O.
7. Le visage de l'avatar (`YOUR AVATAR. YOUR JUTSU.`), NINJA DUEL, SOON ON ROBLOX.

## Ce qui est provoqué pour le tournage
- L'attaque du toit et la course du ninja dans le village : sa statue est déplacée par script, avec les clips du voleur du jeu.
- Le duel : `sceneFilm`, les vrais coups du moteur, dans un ordre écrit. Le ninja a la tenue du voleur et le kit Copycat.
- La caméra n'est pas celle du joueur. Tenue bleu canard mise à la main. Passants, bandeau d'objectif et musique du jeu retirés.
- Le duel est monté de sept prises (H1 à H6, I1). Deux raccords entre prises dans la dernière boule de feu : quand elle arrive sur le ninja, et dans les flammes.
- Images tenues exprès sur les impacts : dragon sous les pieds, boule qui descend et son impact, départ et arrivée du dragon, feu contre dragon, boule au contact et explosion. La dernière boule de feu et l'explosion passent au ralenti (la moitié de la vitesse), le retour de l'avatar après la bûche en accéléré.
- Images calculées entre deux vraies pour les plans calmes et les ralentis : Studio rendait 17 à 32 images par seconde, trois Studio tournaient sur le Mac.

## Pour le DEV
- La pyramide noire et la flaque du dragon d'eau, l'erreur d'`ElementFX` et les défauts du voleur : corrigés (cabb10c1, 7f2a48d9). La pyramide et la flaque ne se voient plus dans les prises du 25/12.
- **Vu en filmant.** Le grand disque rouge de visée se pose sur le visage de celui qui lance le dragon et le cache, vu de près. Coupé au montage. À regarder dans une vraie partie avant d'y toucher.
- **Mesuré le 24/12, pas repris.** Après une quinzaine de duels dans la même session de Studio : 5,4 Go de mémoire et des images figées.

## Fabrication
`tools/marketing/video/real_game/fire_vs_water/` : `duels.server.luau` et `duels.client.luau` (copie FILM seulement, après les deux `hook` de `robbed/`), `edit_w.py`, `cover_v.py`. La version 1 reste dans `shots2.*` et `edit_v.py`. Le village vient toujours de la prise F1 (24/12).
- Caméra : `N.fit` recule juste assez pour garder les points demandés des deux corps dans l'image.
- 539 images, pas de noir, −13,4 LUFS, crête −3,1 dB. Son mesuré, pas écouté.
- `meCast2` a été réécrit après le tournage (il n'existait que dans le Play), pas rejoué depuis.

Pour la prochaine fois : fermer ou mettre en pause les autres Studio avant de tourner.

## Textes prêts
Voir `TEXTES.md`.
