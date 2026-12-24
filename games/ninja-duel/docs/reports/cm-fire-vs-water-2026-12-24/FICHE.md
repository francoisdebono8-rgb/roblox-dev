# « FIRE VS WATER. » : le vrai jeu, tout en action (CM, 24/12)

## État
- Filmé, monté et envoyé à François le 24/12 vers 2 h. Son avis est attendu ; rien n'est publié sans son clic.
- Remplace « I GOT ROBBED. » (retour du 24/12 à 1 h 16 : plus visuel, et personne ne sait ce que sont 300 ryō). Plus d'histoire d'argent.
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_FIRE_VS_WATER/`.

## Ce qu'on voit (16,9 s)
1. Un ninja sur le toit, l'avatar passe dessous. Il saute et le frappe (`WATCH THE ROOF.`).
2. La poursuite : le mur, les toits, l'eau, les deux corps toujours à l'image (`RUN UP WALLS.`, `RUN ON WATER.`).
3. Le duel sur le lac : le dragon d'eau part de l'épaule du ninja, l'avatar saute par-dessus et crache le feu d'en haut (`DODGE DRAGONS.`, `SPIT FIRE.`).
4. La bûche, puis trois coups dont celui qui l'envoie en l'air (`SWAP WITH A LOG.`).
5. La boule de feu contre le dragon, la vapeur (`FIRE VS WATER.`).
6. La dernière boule de feu dans l'objectif, K.O., le visage de l'avatar (`YOUR AVATAR. YOUR JUTSU.`), puis NINJA DUEL, SOON ON ROBLOX.

Chaque texte nomme une chose que le joueur peut faire. L'interface du jeu reste à l'image.

## Ce qui est provoqué pour le tournage
- L'attaque du toit et la course du ninja dans le village : sa statue est déplacée par script, avec les clips du voleur du jeu.
- Le duel : `sceneFilm`, les vrais coups du moteur, dans un ordre écrit. Le ninja a la tenue du voleur et le kit Copycat.
- La caméra n'est pas celle du joueur. Tenue bleu canard mise à la main. Passants, bandeau d'objectif et musique du jeu retirés.
- Le duel est monté de six prises. La dernière boule de feu vient du tournage de « I GOT ROBBED. », une heure plus tôt (« ROUND 2 » à l'écran), son après-coup d'une autre prise ; la coupe est dans les flammes.
- Deux arrêts sur image voulus (dragon sous les pieds, feu contre dragon). Les accrocs de Studio sont refermés au montage.

## Pour le DEV
1. **Vu en filmant.** Dragon d'eau : à l'impact, une grande pyramide noire translucide pendant quelques images, et une flaque brune et bleue posée sur l'eau du lac. Piste : `FXPlane` et `Puddle` (`Client/VfxKit.luau`, `Effects`). Retirés de l'image par le script de tournage, donc toujours là dans le jeu.
2. **Mesuré dans Studio.** Après une quinzaine de duels dans la même session : 5,4 Go de mémoire, « Failed to create empty EditableMesh… memory budget limits » à répétition, image figée jusqu'à 1,4 s. Une session neuve tient 30 images par seconde. Pas encore cherché si un vrai joueur l'atteint.
3. **Vu une fois dans la console.** `Client/ElementFX.luau:91`, « attempt to index nil with 'FindFirstChild' », appelé par `Effects:update`, quand le corps d'un combattant disparaît pendant le duel.
4. Les trois défauts de « I GOT ROBBED. » sont corrigés par le DEV (7f2a48d9), pas revus par le CM.

## Fabrication
`tools/marketing/video/real_game/fire_vs_water/` : `shots2.server.luau` et `shots2.client.luau` (copie FILM seulement, après les deux `hook` de `robbed/` ; recopiés après la fermeture du Studio de tournage, pas relancés depuis), `edit_v.py`, `cover_v.py`. Prises de `video_capture`. 508 images, aucune répétée, pas de noir, −13,7 LUFS, crête −2,5 dB. Son mesuré, pas écouté.

Pour la prochaine fois : un duel à la fois, 2 s entre deux ; la prise du K.O. en premier dans un Play neuf.

## Textes prêts
Voir `TEXTES.md`.
