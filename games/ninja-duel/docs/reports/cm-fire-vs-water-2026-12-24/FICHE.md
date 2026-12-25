# « FIRE VS WATER. » : le vrai jeu, tout en action (CM, 24 et 25/12)

## État
- **Version 3 envoyée à François le 25/12 vers 15 h 10.** Son avis est attendu ; rien n'est publié sans son clic.
- Version 1 (24/12) : « beaucoup, beaucoup mieux », mais les échanges de techniques se voyaient mal. Version 2 (25/12, 14 h) : échanges refilmés. Son retour, 14 h 28 : « Améliore les transitions entre scène et mise en contexte ».
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_FIRE_VS_WATER/`. Miniature et titre inchangés, première ligne de la description refaite.

## Ce qu'on voit (20,8 s)
1. Un ninja saute d'un toit et frappe l'avatar (`WATCH THE ROOF.`). **Nouveau :** on le voit s'enfuir pendant que l'avatar se relève.
2. La poursuite, une seule phrase qui continue de plan en plan (`CHASE HIM` / `UP WALLS.` / `OVER ROOFS.` / `ON WATER.`).
3. **Nouveau :** la coupe noire du jeu, puis son écran de duel : « STREET DUEL • THE LAKE — ROUND 1 », « YOU VS THE COPYCAT », « BEGIN! ».
4. **Nouveau :** la caméra va sur le ninja, sa bulle : « SHOW ME YOUR JUTSU. » La fin lui répond (`YOUR AVATAR. YOUR JUTSU.`).
5. Le dragon esquivé (`DODGE HIS DRAGON.`), le feu qui descend sur lui (`SPIT FIRE.`), le feu contre le dragon (`FIRE VS WATER.`).
6. Il frappe en sortant de la vapeur, il ne reste qu'une bûche (`SWAP WITH A LOG.`), trois coups, il est lancé en l'air.
7. La dernière boule de feu (`FINISH HIM.`), K.O. ; le visage de l'avatar apparaît à travers le feu, puis NINJA DUEL, SOON ON ROBLOX.

## Les passages d'une scène à l'autre
- **La caméra voyage** (flou dans le sens du mouvement) : chute du toit, fuite, toits, plongeon vers l'eau.
- **Elle suit un corps** : le même personnage reste au même endroit de l'image et change seulement de taille (arrivée sur le toit, ninja, dragon, prise de souffle, boule de feu).
- **Le feu ou la vapeur du plan d'avant s'efface sur le suivant** : retour du ninja, bûche, visage de fin.
- **La coupe noire à bord rouge** est redessinée au montage sur le modèle de celle du jeu.

## Ce qui est provoqué pour le tournage
- L'attaque du toit et la course du ninja dans le village : sa statue est déplacée par script, avec les clips du voleur du jeu.
- Le duel : `sceneFilm`, les vrais coups du moteur, dans un ordre écrit. Le ninja a la tenue du voleur et le kit Copycat. Sa bulle est celle du jeu, sa phrase est écrite pour le clip.
- « YOU » remplace le nom du compte sur l'écran de duel. Une ligne coupée sous « THE COPYCAT » est effacée (voir plus bas).
- La caméra n'est pas celle du joueur. Tenue bleu canard mise à la main. Passants, bandeau d'objectif et musique du jeu retirés.
- Images tenues sur les impacts, ralentis (dernière boule de feu, explosion, bulle, visage), accéléré (retour après la bûche), images calculées entre deux vraies pour les plans calmes et les ralentis.

## Pour le DEV
- **Vu en filmant, en format téléphone vertical (540 × 960).** Écran de duel : la ligne sous le nom de l'adversaire est coupée, « AGE 13 • COPIES YOUR ».
- **Vu dans la console de `NinjaDuel-v2j`, 14 h 40.** `Client/UI:2539`, « attempt to index nil with 'LocalPlayer' », en boucle. Lu seulement, rien touché.
- **Vu en filmant.** Le grand disque rouge de visée couvre le visage de celui qui lance le dragon, de près. À regarder dans une vraie partie avant d'y toucher.
- **Mesuré.** Studio du tournage : 5,2 Go de mémoire après la journée de duels.

## Fabrication
`tools/marketing/video/real_game/fire_vs_water/` : `edit_x.py` (le montage), `long.server.luau` et `long.client.luau` (prises longues, caméra qui vole d'un plan à l'autre), après `duels.*`. Versions 1 et 2 : `edit_v.py`, `edit_w.py`.
- Prises : F1 (village, 24/12), H1 à H6 et I1 (duel, 25/12 midi), A1a (écran de duel et bulle, 25/12, 14 h 40).
- **Pas utilisé :** les prises longues du duel. Studio n'a donné que 6 à 16 images par seconde (deux autres Studio jouaient sur le Mac). La chorégraphie et les caméras marchent ; à refaire quand le Mac est libre.
- 623 images. Noir total 2 images, au milieu de la coupe du jeu. −13,3 LUFS, crête −2,8 dB. Son mesuré, pas écouté.
- Village filmé avant son rangement (5cd9e519).

## Textes prêts
Voir `TEXTES.md`.
