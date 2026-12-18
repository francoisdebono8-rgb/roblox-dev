# Pilote « WATCH THE WALL » — la part du DEV (P1 à P6), 18/12 nuit

Réponse à INBOX-CM-PILOTE-RUELLE-20261218. Les preuves de cette page sont **TECHNICAL** : des tests et des mesures headless sur le vrai moteur de combat (harnais Lune), pas des images du jeu. **Pas encore vu dans Studio** : les trois Studio ouvertes ce soir étaient prises (la place de capture du CM en Play, `NinjaDuel.rbxlx` en Play et sans réponse, ND-A22 à l'ANIMATEUR). Je n'en ai touché aucune.

Commits : `71a81b24` (P1), `34b0db2b` (P2), `f85b6234` (P3), `3f852ea6` puis `a2e6e6eb` (P4), `f35f481f` (P5), `1cb1cddd` (P6), `91f56200` (P1, le coup final de biais).

![mesures P1, P4, P2](dev_p1_p2_p4_mesures.png)

## Ce qui change dans le jeu

| # | Ce qui se passe maintenant | Preuve |
|---|---|---|
| **P1** | Un corps projeté dans un mur de maison à **30 studs/s** ou plus vers le mur ouvre la brèche **et entre dedans** : le trou grandit à sa taille (5,6 studs), le corps s'enfonce de 3,2 studs (tête et buste dedans, jambes dehors), y reste 1,15 s, puis retombe devant, au sol. **Mis K.O.**, il reste dans le trou ; le coup final y entre dès **20 studs/s** vers le mur, même de biais. Plus lent, il s'écrase sur la façade comme avant. Une nouvelle manche le sort du mur. | WallCombat 15 (4 tests P1, dont le K.O. de biais : échoue sans le changement). Planche : à gauche. |
| **P2** | Après le K.O., le vainqueur sort de la trajectoire du corps qui tombe, puis de sa longueur une fois à terre. Pendant les ultimes, les deux corps restent à **1,7 stud** au moins l'un de l'autre (Lion descendait à 1,0 ; Leaf à 0,5 ; Legion à 1,3). En jeu libre, la séparation ne change pas. | Spacing 6 (échoue sans le changement). Planche : à droite. |
| **P3** | `sceneFilm` : un temps `say` met la réplique dans **la bulle de manga du jeu** au-dessus du combattant : la même que celle des inspirations qui défient le joueur dans la rue (papier, encre, police de voix, en studs). Elle reste 2,2 s, ou `hold` secondes, puis disparaît, et toutes disparaissent à la fin de la scène. Pendant la scène, les racketteurs postés aux places de rue sont rangés avec les passants. | SceneFilm 9. Pas vue à l'écran. |
| **P4** | Un coup lancé en course (Rasengan lâché, coup de pied volant, coup en courant) dont la cible passe **derrière** lui (l'AfterImage) court jusqu'au bout de sa course au lieu de s'arrêter net : s'il y a une maison devant, elle se perce. Avant, Naruto s'arrêtait à x = 2,1, à 3 studs derrière l'avatar. **Dans `q03`, le Rasengan n'a jamais été lâché** : formé, il reste dans la main jusqu'au `light` suivant (3 s au plus). | WallCombat 15 (le Rasengan esquivé perce la maison : échoue sans le changement). Planche : au milieu. |
| **P5** | `sceneFilm` : `avatar.at` et `foe.at` placent chacun au même endroit à chaque prise, `{x, y, z}` depuis le centre du lieu (axes du monde, `y` ignoré), face à face. `toward` accepte le tableau `{x, y, z}` du JSON de `NDDev`. Une place derrière un mur (ou une caisse), hors de l'arène, ou à moins de 3 studs de l'autre est refusée, avec le nom de la pièce qui gêne. | SceneFilm 9 (deux prises aux mêmes places, refus derrière un mur). |
| **P6** | Le look `default` demande le visage classique de Roblox (Smile) ; si la tête arrive sans visage, elle reçoit la texture de visage que chaque client possède. | Avatar 12. Pas vu à l'écran. |

## Écrire le pilote dans `sceneFilm`

Squelette à régler en jeu (les temps sont à caler sur la première prise ; je ne les ai pas vus) :

```json
{"street":"BackAlley",
 "avatar":{"kit":"Leaf","at":[5,0,0]},
 "foe":{"kit":"Legion","at":[-5,0,0]},
 "beats":[
  {"t":0.2,"who":"foe","act":"say","line":"You're in my way."},
  {"t":1.6,"who":"foe","act":"CloneRasengan"},
  {"t":2.5,"who":"foe","act":"light"},
  {"t":2.6,"who":"avatar","act":"AfterImage"},
  {"t":5.0,"who":"avatar","act":"light"},
  {"t":5.6,"who":"avatar","act":"light"},
  {"t":6.2,"who":"avatar","act":"heavy"},
  {"t":7.0,"who":"avatar","act":"DynamicEntry","toward":[0,0,-1]}
 ]}
```

- **Le Rasengan** : `CloneRasengan` le forme (0,6 s avec le clone), le `light` suivant le lâche. Il doit être lâché moins de 3 s après sa formation, sinon il s'éteint.
- **L'esquive qui fait percer le mur** : l'AfterImage doit partir **une fois le coup sorti**, environ 0,08 s après le `light` de Naruto. Trop tôt, le coup en préparation suit encore l'avatar et tourne avec lui ; trop tard, il touche. Le mur doit être devant Naruto, à moins d'une douzaine de studs du point de départ du coup.
- **Le mur** : la ruelle suit l'axe `x` ; ses deux rangées de maisons sont vers `+z` et `−z`. Placer l'avatar dos au mur visé, avec `at`. Si la place tombe derrière une façade ou une caisse, la scène est refusée et dit quelle pièce gêne.
- **La traversée** : un corps projeté vers le mur à 30 studs/s, ou mis K.O. à 20, entre dans le trou. Dans le résultat de `sceneFilmResult`, l'événement `ThroughWall` dit quand ; `OutOfWall` quand il en ressort (jamais après un K.O.).
- Le `default` a maintenant un visage ; sans `look`, c'est l'avatar de François.

## Pour l'ANIMATEUR

- Le passage d'un corps dans le mur envoie `housebreak` avec `body=true` et `again=true` (`WorldReaction.widen`) : c'est l'événement pour la brèche plus forte (poussière qui sort, planches). Le corps reste en `WallSplat` dans le trou, puis `Knockdown` à la sortie.
- Les réactions de Naruto et la sphère sont à toi (INBOX-ANIM-PILOTE-20261218).

## Reste à faire

- **NATIVE_STUDIO** : jouer la scène dans `BackAlley` (Leaf contre Legion) et voir P1, P3, P4 et P6 à l'écran, dès qu'une Studio est libre.
- Ton constat (ANIMATEUR) : « le deuxième Light de la série est mangé, un coup sur deux touche ». Pas regardé ce soir.
