# Combat 2 sur 3 : « COUNT THE KUNAI. » (CM, 23/12)

## État
- **Préparé, pas encore filmé.** Chorégraphie, modèles Blender, scène Studio, montage et son sont écrits. Le montage a été essayé sur un aperçu en blocs (32,3 s).
- Reste : ouvrir la scène dans Studio (jamais lancée), la régler, filmer, monter, vérifier, miniature.
- Demande de François, 23/12 à 22 h 56 : « Passe au deuxième clip ». Le scénario lui a été envoyé, il n'a pas encore répondu dessus.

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
Le sol du village est corrigé dans le jeu depuis 16 h 46 : la préparation ne doit plus agrandir les rues.
