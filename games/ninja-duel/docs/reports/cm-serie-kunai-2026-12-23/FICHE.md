# Combat 2 sur 3 : « COUNT THE KUNAI. » (CM, 23/12)

## État
- **Filmé, monté et envoyé à François le 24/12 vers 0 h 20.** Son avis est attendu ; rien n'est publié sans son clic.
- Demande du 23/12 à 22 h 56 : « Passe au deuxième clip ».
- Fichiers sur le Mac : `MEDIA/SERIE_AVATAR/_A_PUBLIER_EP2_COUNT_THE_KUNAI/`.

## L'histoire
L'avatar, CHUNIN, affronte un ninja du sable, JONIN. Le gagnant prend le rang.
1. Dix avatars sautent et lancent chacun un kunai vers la caméra. Le sable se lève et les arrête ; un compteur les suit jusqu'à 9. Le dixième passe à côté de l'oreille du rival, un papier explosif attaché.
2. Les clones attaquent. Il garde les bras croisés : le sable frappe pour lui.
3. L'avatar traverse ses étoiles de sable et passe au corps à corps : trois coups, trois plaques, la troisième casse. Il arrête le quatrième à la main et l'éjecte.
4. Une main de sable plus haute que les maisons. L'avatar l'évite, court sur le bras, saute ; deux mains se referment : c'était un clone.
5. Le vrai est loin. Chakra, un signe, une boule de feu, un bond en arrière. Le rival met tout son sable devant lui.
6. « HE BLOCKED 9. » « I THREW 10. » Le papier brûle derrière lui.
7. L'explosion le projette à travers son propre mur. Coup de pied, talon au-dessus des toits, cratère.
8. Le dixième kunai retombe dans la main de l'avatar. « NEW RANK JONIN. » L'ANBU de la marée apparaît : « ONE LEFT. »

## Le lien avec le jeu
- Le kit du sable (`Fighters.luau`) : `SandShield` arrête trois coups tout seul, jamais dans le dos (`Cover = -0.4`). Aussi `SandHand`, `SandFist`, `SandShuriken`, `DesertWave`.
- Rangs de `src/Shared/Ranked.luau`.
- Le rival est à nous : tenue sobre, emblème de deux dunes. Aucun personnage de Naruto.

## Fabrication
`tools/marketing/video/film_blender/ep2_count_the_kunai/` : `fight.py` → `film.py` → `pack2.py` (sable, main, mur, poteau, dalles, lune) et `data2.py` → `mkscene.py` (`scene_new.luau` + les outils de `scene_k.luau`) avec `one.py` → prises Studio → `edit_m.py takes.txt`.
Le sol du village est corrigé dans le jeu depuis 16 h 46 : la préparation (`prep.luau`) n'agrandit plus les rues. Lieu : l'avenue nord du village v3, `_prochaine` du 23/12 à 23 h 07.

## Ce que le tournage a appris
- Une matière Neon à couleurs de sommets sature très fort : le ciel de l'heure bleue s'écrit en gris bleutés (47, 51, 71) pour paraître bleu nuit. Le sable pâle brûle : clair 160, 141, 106 et lignes 121, 98, 67.
- Exposition −0,08 et lumière 3,0 (combat 1 : 0,10 et 3,3).
- `Copycat.Light1` frappe de la main gauche, `Light2` de la droite : imposer l'autre main cache le coup.
- Les neuf kunai tiennent tous dans l'image, le compteur est dans le ciel : on peut vraiment les compter.
- Le talon au-dessus des toits montrait l'avatar de trois quarts dos : caméra passée de l'autre côté, la lune derrière lui.
- `manage_instance launch` a échoué trois fois avec sept Studio ouverts, et a réussi une fois ceux-ci fermés.

## Textes prêts
- **YouTube, titre :** Chunin vs Jonin: count the kunai 🎯 | Naruto-inspired Roblox game
- **YouTube, description :** He blocked nine. I threw ten. A chunin challenges a jonin of the sand, and the winner takes the rank. Fight 2 of 3. Ninja Duel is a Naruto fan game, soon on Roblox. #naruto #roblox #robloxanime
- **TikTok :** he blocked 9. i threw 10. 🎯 (fight 2/3) #naruto #roblox #robloxanime #animefight #ninjaduel
- **Commentaire à épingler :** Did you see the 10th one before it blew up? 👀 Next: the Anbu.

## Mesures
1080 × 1920, 30 images/s, 969 images (32,3 s), aucune répétée, figée ni noire, 23,95 Mo, −14,6 LUFS, crête −2,7 dB. Le son est mesuré, pas écouté.
