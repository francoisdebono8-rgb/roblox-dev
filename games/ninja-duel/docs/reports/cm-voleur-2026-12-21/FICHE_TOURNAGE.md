# « This guy just stole your money. » : fiche de tournage (CM, 21/12/2026)

François, 21 h 53 : « un clip qui réglera enfin les pb, va voir ce que proposent les jeux similaires, on est en dehors des clous ».

## Ce qui change par rapport aux 20 Shorts précédents
- Une voix (celle de François s'il est d'accord). Dans la veille du 24/11, toutes les vidéos de @rvgrim regardées et au-dessus de 100 k vues ont sa voix, sauf une de 14 s.
- La première phrase est un conflit qui vise le spectateur (« your money »), compréhensible sans connaître le jeu.
- Une mécanique du jeu racontée comme une histoire, pas un duel chorégraphié.
- Des personnages originaux : l'avatar du joueur et le voleur du village. Aucun personnage de manga, ni à l'image, ni dans le titre, ni dans les hashtags.
- Une question de fin qui choisit l'épisode suivant.

## Les faits (Server/Thieves.luau)
Bourse 300 : il prend 20 % = 60. Prime = 50 % du vol, 20 au moins = 30. Total 330. Cachette au loin, étiquette « WANTED ».

## Plans (20,8 s, 9:16, 60 i/s, profondeur de champ coupée, qualité 12)
| Temps | Voix | Plan à tourner |
|---|---|---|
| 0–1,7 | This guy just STOLE your MONEY. | Le voleur de face, énorme, court vers nous avec la bourse ; l'avatar à terre derrière |
| 1,7–4,8 | He drops off a roof, hits you once, and he's gone. | Le vrai vol : chute du toit, coup, compteur 300 → 240, fuite. Vu de côté, jamais dans le dos de l'avatar |
| 4,8–7,0 | Normally, that's it. You're broke. | Gros plan de l'avatar, silence |
| 7,0–9,0 | In my game, you HUNT him down. | L'étiquette WANTED, choc |
| 9,0–10,9 | He's hiding somewhere in the village. | La mini-carte et la place cerclée |
| 10,9–13,2 | So you run up walls until you find him. | Course sur le mur (prise up44, 4,85–7,15 s, à refaire avec la tenue actuelle) |
| 13,2–15,6 | And now he's not so brave. | Le voleur acculé, trois coups lisibles, de profil |
| 15,6–18,4 | You get it all BACK. Plus a bounty. | Compteur 240 → 300 → 330 |
| 18,4–20,8 | What should happen to him next? | Le voleur face caméra, inquiet ; la boucle repart sur sa fuite |

## À vérifier dans Studio
Déclencher le vol à la demande (`Thieves.snatch(player, now)`), lire le vol de côté, l'étiquette et le compteur lisibles en 9:16.

## Mesure
« Ont continué de regarder » à 48 h contre COPY THAT (22,6 %) et MINATO (18,8 %).

## Mise à jour du 21/12, 22 h : sans voix, vraies images dans le style de la maquette
François, 21 h 59 : la maquette est bien, « ce format-là marche bien », mais il ne sait pas si on peut le faire avec notre Roblox. 22 h 00 : « je ne veux pas mettre ma voix », le son de l'essai précédent était horrible.
- **Pas de voix.** L'histoire passe par l'image, un texte court par plan et les bulles. 16,8 s au lieu de 20,8.
- **Essai `hybride.py`** : l'avatar détouré d'une prise (up37c, 12,1 s ; `cut.py`), la rue vide (up44c, 14,75 s) et la course sur le mur (up44c) viennent du jeu. Encore dessinés : le voleur, l'affiche, la carte, les pièces.
- **Au tournage** : le voleur du jeu, de face, sur fond vert (méthode de la miniature du 21/12), en 5 poses : il court avec la bourse, il tombe du toit, il frappe, il lève les mains, portrait pour l'affiche. L'avatar en 4 poses : debout, à terre, coup de poing, victoire.
- Les personnages restent originaux : l'avatar du joueur et le voleur du village.

## Nuit du 21 au 22/12 : deux clips (François, 22 h 03)
1. **« He wants ALL my money. »** : le combat habituel avec une petite mise en scène, à sortir en premier. L'avatar contre le bandit du village, un personnage du jeu à nous. Scripts `tools/capture/command-bar/NDCM_TOLL_LENS.client.luau` puis `NDCM_TOLL_TAKE.server.luau`. Syntaxe vérifiée, **pas encore joués dans Studio** (Mac hors ligne). À regarder d'abord : la tenue du bandit (attribut `NinjaRogueLook` posé pendant la scène), sa charge, le dernier coup lourd.
2. **« This guy just stole your money. »** vers 1 h 30 : `hybride.py`, monté et prêt. Le voleur est encore dessiné.
