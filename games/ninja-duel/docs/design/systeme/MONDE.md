# Le monde : direction par quartier, pour l'ANIMATEUR (DESIGN, 27/12)

Demande de François, 26/12, 23 h 34 : DESIGN donne la direction de tout le jeu, l'ANIMATEUR réalise. Zone témoin choisie par François : **l'entrée de la forêt**. Rien n'est généralisé avant son oui sur elle.

**Réponses de François, 27/12, 0 h 35 à 0 h 42** : la direction est « très bien », avec trois corrections, faites et revues dans Studio : **un peu moins de lianes** ; **les verts un peu moins clairs** ; **moins d'éléments de décor superficiels, comme les tentes**. Au grand carrefour, **c'est le combat qui bouge**. Planches 22 à 24 : après corrections. Les planches 3 à 16 montrent la première version, avec plus d'objets : pour les objets, cette page fait foi.

**Voir** : `docs/reports/design-monde-2026-12-27/`, 24 planches, avant et après au même endroit, même lumière. **Reprendre** : `tools/design/monde/`, les modèles et leurs places exactes. Essai fait dans une place à part, version `01ea1fe0` : NATIVE_STUDIO, pas l'avis de François, rien dans le jeu.

## 1. Les règles pour tous

1. **Garder les dimensions de jeu** : routes, portes, collisions des géants (`Hub.GIANT`), et les 24 cercles de `Shared/RoundVillage`. Rien de posé au sol dans un cercle, rien de plus haut que 4 unités à moins de 8 de son bord.
2. **Un lieu se reconnaît sans texte** : une silhouette, un signe, une entrée. Dans cet ordre.
3. **La lumière générale ne change pas** sans François. Seulement des lanternes, chaudes, par deux, là où on doit aller.
4. **Mêmes surfaces que le village** (`KonohaV2Surfaces`). Les feuillages en mat.
5. **Nos signes à nous** : aucun emblème de clan ou de village connu.
6. **Pas de remplissage.** Un objet reste s'il dit où l'on est (porte, enseigne, toile, lanterne, plante, stèle). Tout ce qui ne fait que meubler sort : tentes, caisses, tonneaux, charrettes, parasols, animaux, marmite, ruches, pots, panneaux, souches, troncs couchés, champignons.
7. **Une zone à la fois**, une capture avant et après au même endroit, et la mesure de fluidité par l'OUTILLEUR.

## 2. La forêt (zone témoin)

- **Ce qu'on doit sentir** : un lieu ancien, qu'on traverse avec un peu de respect, puis la porte.
- **Palette** : écorce `#6E4A34`, feuillage `#3F8A3A`, herbe claire `#8FC75A`, terre `#C9A66B`, pierre `#8A8D90`.
- **Dans l'ordre** : 1. les neuf géants, écorce creusée et racines ; 2. les cimes, vraies branches et feuillage au lieu des boules ; 3. le chemin usé de 14 à 18 unités qui remplace la route droite de 54 (`route_0__terre_battue`), clairière du bandit gardée ; 4. fougères, herbes, rochers moussus ; 5. trois lanternes et la corde. Rien d'autre : ni camp, ni panneau, ni tronc couché.
- **Vie** : papiers de la corde qui bougent, quelques feuilles. Rien d'autre.
- **Lianes** : quatre courtes par géant (cinq longues au premier essai), feuilles deux fois moins serrées.
- **Verts** : les tons clairs baissés d'environ un quart, les ombres presque pas, pour ne pas revenir au noir (`moins_clair` dans `foret.py`).
- **Fait depuis** : le chemin va jusqu'au seuil de la porte.
- **Mesures** (part de l'image presque noire, même lumière) : départ 45 → 15 %, bandit 35 → 5, vue d'en haut 60 → 11, porte 33 → 7, retour 47 → 8, sol 52 → 17. Premier essai ; après les corrections, sur six instants du film de la marche : 2 à 5 %.
- **Coût au départ** : appels de dessin 740-749 → 869-880, triangles 754-805 k → 976-988 k. **Images par seconde : pas concluant** (60, puis 49 → 24, trois Studio ouverts). À mesurer seul avant de garder. Pour alléger : une seule pièce par groupe d'herbes, et rien de fin au-delà de 120 unités.

## 3. Les sept quartiers

| Quartier | Idée | Palette | Signe | Vie | Attention |
|---|---|---|---|---|---|
| **1. Sud**, rue d'arrivée | une rue de petits commerces qui te souhaite la bienvenue | `#C96A2E` `#E8D9A8` `#7A5238` `#BA3628` `#2C5480` | auvents rayés, enseigne en volume (kunai, fil) | linge entre les toits | tout contre les murs |
| **2. Centre**, le marché | le cœur, bruyant et coloré | `#3F8A3A` `#B9B2A6` `#BA3628` `#DEA448` `#2C5480` | l'arbre | marchands | le dos des échoppes est une boîte ; joints des pavés trop noirs |
| **3. Nord**, les grandes maisons | calme, propre, officiel | `#ECE8E4` `#3FA7A0` `#3A7A56` `#A8322A` `#8A8D90` | croix verte ; feuille et cloche ; lanternes du conseil | draps, élèves | la terrasse de l'hôpital reste libre : futur duel |
| **4. Stade** | un jour de fête, tous les jours | `#8C3B36` `#BA3628` `#2C5480` `#DEA448` `#D9B25C` | grande porte à toit de chaume, tambour, 18 bannières | fanions, bannières qui battent | mur de 22 unités : ce sont les bannières qui le font voir |
| **5. Lac** | le calme après la rue | `#5FC4CC` `#3F8A3A` `#F2B8CC` `#7A5238` `#E98A3C` | ponton et deux lanternes | nénuphars, ronds dans l'eau | centre vide ; le chemin de pierre sous l'eau est à retirer |
| **6. Est**, rive des artisans | la rivière qui teint les tissus | `#6B4A9C` `#E07A3A` `#2C5480` `#EFE6D2` `#5FC4CC` | hauts séchoirs, longs tissus | tissus qui ondulent | hors du cercle `EastBank` : 54 unités autour de (396, -2870) |
| **7. Ouest et domaines** | chaque famille a sa porte, son signe, sa couleur | par domaine, § 5 | un signe par porte | celui qui y habite | cours vides : plus tard, même méthode |

## 4. Les bâtiments, un par un

« Aujourd'hui » : ce que voit quelqu'un qui passe. « Il faut » : ce qui suffit pour le reconnaître.

| Bâtiment | Aujourd'hui | Il faut | Où (essai) |
|---|---|---|---|
| Hôpital | mur blanc nu sur l'avenue | entrée blanche à auvent turquoise, croix ronde, deux draps blancs à croix verte, environ 37 unités de haut, buis | façade x -30, z -3382 |
| Stade | muret de brique | porte rouge à chaume, tour du tambour, bannières sur le mur et en allée | porte dans l'axe (-0,34 ; 0,94) depuis (-393, -3444) |
| Académie | porte banale sous un cercle blanc | portail à la feuille, cloche dans sa tour, cibles contre le mur | (-203, -3504), 62° |
| Conseil | déjà fort | quatre lanternes en allée, deux drapeaux | x ±22, z -3540 et -3518 |
| Bains | comme le poste de police | porche bleu aux trois vapeurs, bûches, petite pièce vitrée rouge sur le toit, vapeur | (-532, -3291) ; retirer un des deux arbres devant |
| Cimetière | blocs blancs | stèles gravées de quatre formes, fleurs, encens, allée de lanternes, flamme au bout, érables rouges **nulle part ailleurs** | centre (-432, -2312), 42° |
| Entraînement | troncs et stèle vide | cibles, deux bannières. **D'abord écarter les troncs** du cercle | cercle `Leaf` |
| Ramen | dos de cabane en bois | comptoir ouvert, tabourets, bol géant et baguettes, vapeur | (-55, -3193) |
| Raviolis | mur fermé | ouvrir la façade ; brochette géante, auvent vert | (-48, -3075) |
| Grill | maison banale | flamme ronde en façade, auvent ocre, fumée au toit | (41,5 ; -3302) |
| Fleuriste | maison banale | gradins de pots, auvent bleu, fleurs qui montent | (52, -3071) |

## 5. Les sept portes

Un seul modèle, `portail` dans `village.py` : deux piliers, un toit, des battants ouverts, 20 de large sur 14 de haut. Changent : la laque, la tuile, la toile, le signe. Plus de scène devant (François, 27/12).

| Signe | Laque | Tuile | Toile | Place |
|---|---|---|---|---|
| Lune | `#D6DEEC` | tôle bleue | `#4668A0` | (471, -3529) |
| Flamme | `#3A4468` | ardoise | `#364068` | (-557, -2941), **il n'y avait pas de porte** |
| Patte | `#92603C` | planches | `#864A2C` | (471, -3119) |
| Marmite | `#C43C2C` | corail | `#BA3628` | (610, -2715) |
| Bois | `#705C3E` | verte | `#4C6C3C` | (511, -2301) |
| Fleur | `#EED6D6` | corail | `#C45C86` | (299, -2172) |
| Ruche | `#463E4A` | planches | `#424052` | (-673, -2511), un arbre cache la porte |

## 6. Les 24 lieux de duel

Mesuré avec l'objectif du combat posé à 240 places par lieu. *Gêné* : part des places où quelque chose bloque la caméra. *Caché* : l'adversaire ne se voit plus. *Murs* : directions, sur 32, où un mur est à portée pour courir dessus. Aucun sol troué. **Ce n'est pas un vrai duel dans chacun** : le risque de passer à travers un mur n'est ni prouvé ni écarté.

| Lieu | Gêné | Caché | Murs | Avis |
|---|---|---|---|---|
| `Lake`, `Sand`, `PondGarden`, `Legion` | 0 à 1 % | 0 | 0 à 2 | très lisibles, à ne pas remplir ; presque aucun mur pour courir, c'est leur caractère |
| `SouthCrossing`, `Dumplings`, `WestRoad`, `EastBank` | 3 à 6 % | 0 | 4 à 10 | bons |
| `Bridge`, `AcademyYard`, `Council`, `Hospital`, `Copycat`, `Avenue` | 10 à 17 % | 1 à 3 % | 8 à 16 | bons, un poteau ou un coin gêne parfois |
| `SouthYard`, `EastCrossing`, `WestCrossing` | 4 à 6 % | 0 | 4 à 11 | jouables mais fades : rien ne dit où on est |
| `EastMeadow` | 5 % | 0 | 11 | la muraille nue remplit l'image : bannières ou peinture sur le mur |
| `NorthAvenue` | 15 % | 0 | 18 | la caméra bute souvent sur les façades : à surveiller |
| `BackStreet` | 16 % | 8 % | 6 | **bambous devant l'objectif** : les reculer de 10 unités |
| `Leaf` | 14 % | 3 % | 6 | **troncs dans le cercle**, le premier à 16 du centre |
| `GentleFist` | 31 % | 2 % | 19 | **arbre à 10 du centre**, cour étroite : déplacer l'arbre dans un angle |
| `Plaza` | 27 % | 4 % | 9 | **P0.** Arbre et muret entre les deux combattants |
| `HospitalRoof` | sans objet | | | **P0.** À l'intérieur du bâtiment |

### Le toit de l'hôpital
La place est à y 56,3, sous la nouvelle toiture (67 à 80). La terrasse plate est à **y 81**, x -168 à -48, z -3462 à -3405. Libre : **un cercle de 21 autour de (-108, 81, -3428)**, soit le rayon actuel, entre le dôme (x -160 à -130) et la tour de l'escalier (x -85 à -60). Les draps de l'ANIMATEUR sont au bord sud : à garder, c'est le charme du lieu. La rambarde doit arrêter les corps. Le maître `Flashstep` est aussi dans les murs (-138, 49, -3380). Propriétaire : DEV.

### Le grand carrefour
**François, 27/12 : on déplace le combat, l'arbre reste.** Mesuré dans Studio : **centre (0, -2800)**, à l'entrée sud de la place. Libre sur 42 dans toutes les directions (premier obstacle : l'arbre `T_arbre_5`), sol à y 0,5, relief 0,2. Proposé : `radius=44, free=42, axis=X, start=20`. Le grand arbre, les échoppes et la falaise font le fond : planche 24. À vérifier par DEV : les départs, la caméra, la place `stand`.

## 7. Les cinq premières minutes

Durées visées, pas mesurées. Chaque étape montre la suivante au loin.
1. **0:00, la forêt.** Corde, chemin, porte au fond. Une consigne : « Follow the path ».
2. **0:40, le bandit.** Il se tient au milieu de la clairière, rien autour. Une chose à apprendre à la fois.
3. **2:00, la porte.** Les arbres s'écartent. Un silence, puis la musique du village (DEV, CM pour les mots).
4. **2:20, on lui parle.** `TalkInk`, posé.
5. **2:45, il crée son ninja.** `creation`, à poser en premier.
6. **4:00, il choisit son modèle.** `choix-maitre-arrivee`, puis `choix-maitre`.

## 8. Références regardées

Pour l'idée, jamais pour copier : [cordes sacrées](https://www.mlit.go.jp/tagengo-db/common/001561499.pdf), [Yakushima](https://www.mlit.go.jp/tagengo-db/common/001564443.pdf), [ancien hôpital Saiseikan](https://www.gov-online.go.jp/hlj/en/february_2025/february_2025-02.html), [ancienne école Kaichi](https://www.mlit.go.jp/tagengo-db/common/001654055.pdf), [bannières de sumo](https://japantimes.co.jp/sports/2018/11/13/sumo/sumo-101-nobori), [tour du tambour](https://www.japanistry.com/ryogoku-kokugikan), [bains de Dogo](https://en.matsuyama-sightseeing.com/topics/2-2), [cimetière d'Okunoin](https://www.tokyoweekender.com/location/okunoin-cemetery/), [enseignes de Dotonbori](https://www.mlit.go.jp/tagengo-db/en/R4-00636.html), [Nagamachi](https://visitkanazawa.jp/en/know-before-you-go/detail_310.html), [teinture en rivière](https://web-japan.org/atlas/crafts/cra12.html), [silhouettes et repères](https://worldofleveldesign.com/categories/game_environments_design/silhouette-design-game-environments.php).
