# « FIRE VS WATER. » : le vrai jeu, tout en action (CM, 24 et 25/12)

## État
- **Version 4 envoyée à François le 25/12 vers 16 h 10.** Son avis est attendu ; rien n'est publié sans son clic.
- Version 1 (24/12) : « beaucoup, beaucoup mieux », mais les échanges de techniques se voyaient mal. Version 2 (25/12, 14 h) : échanges refilmés, il n'en a plus parlé. Il demande ensuite de meilleures transitions et du contexte.
- **Version 3 (15 h 10) refusée :** « tu as juste rajouté trop de transition […] il vaut mieux rajouter des scènes […] faut que ça soit fluide ». **La règle à garder : pour relier deux moments, une scène de plus ou un plan plus long, jamais un effet.**
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_FIRE_VS_WATER/`. Miniature, titre et textes inchangés.

## Ce qu'on voit (24,6 s)
1. Du toit, le ninja guette l'avatar qui passe dans la rue, puis saute (`WATCH THE ROOF.`).
2. De face, sans coupe : il tombe derrière lui, le frappe, repart par les toits, l'avatar se relève (`CHASE HIM`).
3. La course : le mur (`UP WALLS.`), le toit jaune, puis les toits bleus et rouges d'un seul tenant (`OVER ROOFS.`). **Scène ajoutée :** le plongeon en salto au-dessus du lac. Puis la course sur l'eau (`ON WATER.`).
4. **Scène ajoutée :** l'avatar le rattrape au bord du lac. Bulle du ninja : « YOU FOUND ME?! »
5. **Scène ajoutée :** l'écran de duel du jeu, visage de l'avatar puis du ninja, « YOU VS SLY TANUKI ». Ensuite les deux face à face sur le lac.
6. Le dragon esquivé (`DODGE HIS DRAGON.`), le feu qui descend sur lui (`SPIT FIRE.`). **Allongé :** l'explosion et les deux combattants debout.
7. Le feu contre le dragon (`FIRE VS WATER.`). **Plan ajouté :** l'avatar en garde après la vapeur.
8. **D'un seul tenant :** le coup sur la bûche (`SWAP WITH A LOG.`), les trois coups, l'envol du ninja.
9. La dernière boule de feu (`FINISH HIM.`) et toute l'explosion dans le même plan large, sur 1,9 s. K.O., le visage de l'avatar, `YOUR AVATAR. YOUR JUTSU.`, NINJA DUEL, SOON ON ROBLOX.

## Les raccords
Que des coupes simples. Elles tombent sur un geste qui continue : il saute du toit / il tombe derrière l'avatar ; bras levés au-dessus du toit / bras levés au-dessus du lac ; l'avatar retombe à gauche / même cadre, il est debout.

## Ce qui est provoqué pour le tournage
- L'attaque du toit et la course du ninja dans le village : sa statue est déplacée par script, avec les clips du voleur du jeu.
- Le duel : `sceneFilm`, les vrais coups du moteur, dans un ordre écrit. Le ninja a la tenue du voleur et le kit Copycat.
- La caméra n'est pas celle du joueur. Tenue bleu canard mise à la main. Passants et musique du jeu retirés.
- **Effacé ou remplacé au montage :** le nom du compte sur l'écran de duel (« YOU » à la place), « HE HAS YOUR RYŌ » dessous, le bandeau d'objectif et de lieu dans le ciel du plongeon et de la rencontre.
- Images tenues sur les impacts, ralentis (dernière boule, début de l'explosion, visage), accéléré ×1,9 pendant une seconde après la bûche, images calculées entre deux vraies pour les plans calmes et les ralentis.

## Pour le DEV
- **Vu en filmant, en format téléphone vertical (540 × 960).** Écran de duel : la ligne sous le nom de l'adversaire est coupée, « AGE 13 • COPIES YOUR ».
- **Vu dans la console de `NinjaDuel-v2j`, 14 h 40.** `Client/UI:2539`, « attempt to index nil with 'LocalPlayer' », en boucle. Lu seulement, rien touché.
- **Vu en filmant.** Le grand disque rouge de visée couvre le visage de celui qui lance le dragon, de près. À regarder dans une vraie partie avant d'y toucher.

## Fabrication
`tools/marketing/video/real_game/fire_vs_water/` : `edit_y.py` (le montage), après `duels.*` et `long.*`. Versions 1 à 3 : `edit_v.py`, `edit_w.py`, `edit_x.py`.
- Prises : F1 (village), A4 et A5 (plongeon, rencontre, écran de duel ; 24/12), H1 à H6 et I1 (duel, 25/12 midi), A1a (le mot « YOU »). Toutes entre 25 et 33 images par seconde là où ça bouge, sauf les plans calmes complétés au montage.
- **Pas obtenu : le ninja qui sort de la vapeur en courant, et l'arrivée au lac en un seul plan.** Filmés, mais à 1 à 11 images par seconde : quatre Studio ouverts sur le Mac. `hub.client.luau` est la première caméra de l'arrivée. À refaire quand le Mac est libre.
- Essayé : rejouer l'action au ralenti avec `NDReplay` pendant la capture. Bon quand le Mac répond (148 images pour 2,6 s), inutile quand il est saturé (26 images pour 2,3 s).
- 737 images, aucune noire ; seules images répétées : les arrêts voulus sur les impacts. −13,3 LUFS, crête −2,0 dB. Son mesuré, pas écouté.
- Village filmé avant son rangement (5cd9e519).

## Textes prêts
Voir `TEXTES.md`.
