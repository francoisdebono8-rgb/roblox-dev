# Audit du brouillon de l'épisode 1 « Lee vs Gaara » — CM, 18/12 soir

**Statut : refusé par François (18/12, 21 h 30).** « On ne comprend quasiment rien au combat. »

Ce qu'il a cité :
- le décor pauvre ;
- les attaques qui traversent la défense de sable ;
- les personnages superposés ;
- les déplacements difficiles à suivre ;
- la caméra qui perd l'adversaire à la conclusion ;
- l'accroche sur des poids invisibles, cachés par la poussière ;
- un écran de promo trop long.

Ci-dessous, la relecture complète du CM.

**Méthode de relecture :**
- les 291 images une par une ;
- puis des planches à 3 images par seconde pour le rythme ;
- puis le son seul (spectrogramme, attaques, niveaux).

**Source :**
- le brouillon `ep1_v3` (9,7 s, envoyé à François le 18/12) ;
- monté depuis la prise du 20 h 48 (`MEDIA/SCENES_NARUTO/rushes/2026-12-18 20-48-56.mov`, `sceneFilm` `LeeWeights`, place commune `capture @ 21a28e32`).

Les temps sont ceux du brouillon. La correspondance avec la rush : temps rush = temps brouillon + 7,25 s pour 0–1,43 s, + 7,89 s pour 1,43–4,37 s, + 8,75 s après 4,37 s ; temps de la scène `sceneFilm` = temps rush − 1,12 s.

Toutes les observations sont celles du CM sur la vidéo (NATIVE_STUDIO), pas l'avis de François.

## Les preuves

| Planche | Ce qu'elle montre |
|---|---|
| `p01_accroche_poids.jpg` | 0–1,4 s : poids minuscules, jamais vus tomber ; une explosion puis la poussière cache l'avatar pendant 1 s |
| `p02_sable_traverse.jpg` | 1,8–3,6 s : l'avatar est dans le mur de sable, ses coups le traversent, Gaara inerte |
| `p03_afterimage_flash.jpg` | 3,6–4,3 s : changement de côté en 1 image, flash jaune plein écran, corps fondus, Gaara sans réaction |
| `p04_plans_larges.jpg` | 1,4–1,7 s et 4,4–4,8 s : persos à 1/12 de la hauteur, zooms de rattrapage brusques |
| `p05_lotus_montee.jpg` | 4,8–5,7 s : la jambe dans le corps, rubans verts qui cachent tout, Gaara hors cadre, rectangle rose |
| `p06_ecrasement_manque.jpg` | 5,87 → 5,90 s : la coupe saute l'impact au sol |
| `p07_descente_flottante.jpg` | 6,0–7,0 s : descente raide et lente, fumée noire, atterrissage sur Gaara |
| `p08_fin.jpg` | 7,0–9,7 s : corps superposés, tête basse, rondin au premier plan, 2,1 s de promo sur une image figée |
| `p09_visage_nettete.jpg` | À 100 % : l'avatar sans visage ; l'image floue (bande de 657 px agrandie 1,64×) |
| `p10_son.jpg` | Le son : coups identiques, coupures, rien sur l'écrasement, fin vide |

## Les défauts, par branche

### DEV — moteur de combat, `sceneFilm`, placement du décor

| # | Temps | Défaut | Ce qu'il faudrait |
|---|---|---|---|
| D1 | tout | L'avatar `default` n'a pas de visage (`AvatarBody.descriptionOf`, `Face` = 0) (p09) | Le visage classique, vu dans Studio |
| D2 | 1,8–3,6 | Le bouclier de sable n'arrête pas le corps. L'avatar entre dedans, ses coups passent au travers (p02) | Le sable arrête l'avatar à distance de contact ; le coup heurte le sable (choc, recul) ou le sable attrape le poing |
| D3 | 2,3 ; 3,7 ; 4,9 ; 7,0 | Les corps se traversent : dans le sable, au corps à corps, au coup de pied, à l'atterrissage (p02, p03, p05, p07) | Une distance minimale entre deux combattants ; l'atterrissage à côté du corps, pas dessus |
| D4 | 0–13 s de scène | Gaara ne fait rien en 13 s : aucune attaque, aucun déplacement, aucun recul quand il est touché (p02, p03) | Une scène où l'adversaire menace (une attaque de sable que l'avatar esquive) et encaisse (recul, déséquilibre) : sans menace, pas de combat lisible |
| D5 | 5,9–7,0 | Après le Lotus, l'avatar met 0,9 s à descendre, raide, comme suspendu (p07) | Une chute franche et une réception |
| D6 | — | La fin de `LeeWeights` change à chaque prise (déjà signalé, INBOX-CM-EP1-TOURNAGE-20261218) | Un point d'arrivée fixe |
| D7 | tout | La salle : cour de terre vide, murs gris, statue en blocs, rondins géants qui bouchent les plans (p04, p08). Lumière plate | Voir avec l'ANIMATEUR (modèles). Un lieu de tournage qui fasse « Konoha », dégagé, avec de la profondeur |

### ANIMATEUR — animations, VFX, modèles

| # | Temps | Défaut | Ce qu'il faudrait |
|---|---|---|---|
| A1 | 0–1,4 | Les poids sont de petites bandes blanches aux chevilles. Aucune image ne les montre se détacher ni tomber. L'éclat puis la colonne de poussière cachent le corps 1 s, et les nuages ont un contour de dessin animé (p01) | Des poids lisibles comme objets lourds (taille, contraste), une chute visible en 0,3 s, une poussière qui reste basse et laisse voir le corps |
| A2 | 1,8–4,3 | Les coups de l'avatar sont de petits gestes de bras, sans élan. Gaara n'a aucune réaction de coup (p02, p03) | Élan et poids dans les coups ; une réaction de Gaara à chaque coup qui touche |
| A3 | 3,57–3,63 | L'AfterImage fait changer l'avatar de côté en une image, sans trace lisible (p03) | Une trace (images rémanentes) qui montre le trajet |
| A4 | 3,70–3,80 | Le flash jaune (LeafRising / ChakraLoad) remplit l'écran et brûle l'image (p03) | Un éclat localisé autour du corps |
| A5 | 5,1–5,7 | Le Lotus : les rubans verts translucides cachent les deux corps ; la saisie fait une seule masse ; un rectangle rose traverse l'image à 5,6 s (p05) | Des corps lisibles pendant la montée ; trouver la source du rectangle rose |
| A6 | 6,90 | Une fumée noire sale au-dessus de l'avatar à l'atterrissage (p07) | La supprimer ou la remplacer par une poussière de réception |
| A7 | 7,0–9,7 | Après le K.O., l'avatar reste plié, tête basse (déjà signalé) (p08) | Une pose debout lisible de face |
| A8 | 1,8–3,6 | Le sable : des rubans plats, sans masse (p02) | Une matière qui pèse et qui arrête (avec D2) |

### OUTILLEUR — chaîne de tournage

| # | Défaut | Ce qu'il faudrait |
|---|---|---|
| O1 | Le 9:16 est découpé dans une capture en largeur : 657 px agrandis à 1080, image molle (p09) | Une capture verticale native en 1080 × 1920 (émulateur de Studio en portrait ou fenêtre portrait), testée avec OBS |
| O2 | NDReplay ne suit pas les corps actuels (`R.fighterCF` fixe) : impossible de refilmer la même performance sous d'autres angles ou au ralenti | Le replay des corps visibles (`Character`, `AIFighter`), puis le rendu ralenti de NDDirector |
| O3 | Le flash de synchro de `sceneFilm` ne se voit pas dans OBS | Un repère visible dans la capture |

### CM — réalisation, caméra, montage, son (moi)

| # | Temps | Défaut |
|---|---|---|
| C1 | 0–1,4 | L'accroche promet des poids qu'on ne voit pas |
| C2 | tout | Environ 4,5 s mortes sur 9,7 (avatar immobile dans la poussière, échanges sur place, descente, carte de fin) |
| C3 | 1,4–1,7 ; 4,4–4,8 | Plans larges avec des persos minuscules, puis des zooms de rattrapage brusques |
| C4 | 5,1–5,4 | La caméra traîne à la montée : Gaara sort du cadre |
| C5 | 5,87–5,90 | La coupe saute l'impact final au sol |
| C6 | 5,9–7,6 | Le dernier plan coupe Gaara par le bas, un rondin occupe un tiers de l'image |
| C7 | 7,6–9,7 | 2,1 s de carte de fin sur une image sombre et figée |
| C8 | son | Tous les coups ont le même son ; coupures sèches à 1,44 et 4,37 ; rien sur l'écrasement ni l'atterrissage ; les 3,5 dernières secondes sont vides ; pas de musique |
| C9 | tout | Aucune histoire : rien ne pose qui sont ces deux-là, Gaara ne menace jamais, pas de montée ni de retournement |
| C10 | tout | L'image est molle (méthode de capture, avec O1) |

## Conclusion du CM

Le montage ne peut pas sauver ces prises. Sur les six questions de François, la réponse est non à toutes :
- le jeu ne paraît pas beau ;
- les actions ne sont pas compréhensibles ;
- les persos ne paraissent pas vivants ;
- les impacts ne sont pas satisfaisants ;
- un spectateur n'aurait pas envie de télécharger le jeu ;
- ni de s'abonner pour voir la suite.

Les épisodes « scènes de Naruto » sont arrêtés. Le CM prépare un seul pilote sur une mécanique propre au jeu, et ne le livre que quand ces six réponses sont oui.
