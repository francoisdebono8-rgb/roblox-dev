# Le monde : direction par quartier, pour l'ANIMATEUR (DESIGN, 27/12)

Demande de François, 26/12, 23 h 34 : DESIGN donne la direction de tout le jeu, l'ANIMATEUR réalise. Zone témoin choisie par François : **l'entrée de la forêt**. Rien n'est généralisé avant son oui sur elle.

**Voir** : `docs/reports/design-monde-2026-12-27/`, 21 planches, avant et après au même endroit, même lumière. **Reprendre** : `tools/design/monde/`, les modèles et leurs places exactes. Essai fait dans une place à part, version `01ea1fe0` : NATIVE_STUDIO, pas l'avis de François, rien dans le jeu.

## 1. Les règles pour tous

1. **Garder les dimensions de jeu** : routes, portes, collisions des géants (`Hub.GIANT`), et les 24 cercles de `Shared/RoundVillage`. Rien de posé au sol dans un cercle, rien de plus haut que 4 unités à moins de 8 de son bord.
2. **Un lieu se reconnaît sans texte** : une silhouette, un signe, une entrée. Dans cet ordre.
3. **La lumière générale ne change pas** sans François. Seulement des lanternes, chaudes, par deux, là où on doit aller.
4. **Mêmes surfaces que le village** (`KonohaV2Surfaces`). Les feuillages en mat.
5. **Nos signes à nous** : aucun emblème de clan ou de village connu.
6. **Une zone à la fois**, une capture avant et après au même endroit, et la mesure de fluidité par l'OUTILLEUR.

## 2. La forêt (zone témoin)

- **Ce qu'on doit sentir** : un lieu ancien, qu'on traverse avec un peu de respect, puis la porte.
- **Palette** : écorce `#6E4A34`, feuillage `#3F8A3A`, herbe claire `#8FC75A`, terre `#C9A66B`, pierre `#8A8D90`.
- **Dans l'ordre** : 1. les neuf géants, écorce creusée et racines ; 2. les cimes, vraies branches et feuillage au lieu des boules ; 3. le chemin usé de 14 à 18 unités qui remplace la route droite de 54 (`route_0__terre_battue`), clairière du bandit gardée ; 4. fougères, herbes, rochers moussus ; 5. trois lanternes, la corde, le panneau ; 6. le camp.
- **Vie** : papiers de la corde qui bougent, feu, quelques feuilles. Rien d'autre.
- **À finir** : le chemin jusqu'au seuil de la porte ; la toile du camp ; la peau du sol sous l'herbe vue de très haut.
- **Mesures** (part de l'image presque noire, même lumière) : départ 45 → 15 %, bandit 35 → 5, vue d'en haut 60 → 11, porte 33 → 7, retour 47 → 8, sol 52 → 17.
- **Coût au départ** : appels de dessin 740-749 → 869-880, triangles 754-805 k → 976-988 k. **Images par seconde : pas concluant** (60, puis 49 → 24, trois Studio ouverts). À mesurer seul avant de garder. Pour alléger : une seule pièce par groupe d'herbes, et rien de fin au-delà de 120 unités.

## 3. Les sept quartiers

| Quartier | Idée | Palette | Signe | Vie | Attention |
|---|---|---|---|---|---|
| **1. Sud**, rue d'arrivée | une rue de petits commerces qui te souhaite la bienvenue | `#C96A2E` `#E8D9A8` `#7A5238` `#BA3628` `#2C5480` | auvents rayés, enseigne en volume (kunai, fil) | linge entre les toits, charrette, chat | tout contre les murs |
| **2. Centre**, le marché | le cœur, bruyant et coloré | `#3F8A3A` `#B9B2A6` `#BA3628` `#DEA448` `#2C5480` | l'arbre | parasols, tables, caisses, marchands | le dos des échoppes est une boîte ; joints des pavés trop noirs |
| **3. Nord**, les grandes maisons | calme, propre, officiel | `#ECE8E4` `#3FA7A0` `#3A7A56` `#A8322A` `#8A8D90` | croix verte ; feuille et cloche ; lanternes du conseil | draps, cerfs-volants, élèves | la terrasse de l'hôpital reste libre : futur duel |
| **4. Stade** | un jour de fête, tous les jours | `#8C3B36` `#BA3628` `#2C5480` `#DEA448` `#D9B25C` | grande porte à toit de chaume, tambour, 18 bannières | fanions, vendeurs, bannières qui battent | mur de 22 unités : ce sont les bannières qui le font voir |
| **5. Lac** | le calme après la rue | `#5FC4CC` `#3F8A3A` `#F2B8CC` `#7A5238` `#E98A3C` | ponton et deux lanternes | barque qui bouge, ronds dans l'eau | centre vide ; le chemin de pierre sous l'eau est à retirer |
| **6. Est**, rive des artisans | la rivière qui teint les tissus | `#6B4A9C` `#E07A3A` `#2C5480` `#EFE6D2` `#5FC4CC` | hauts séchoirs, longs tissus | tissus qui ondulent, barque, paniers | hors du cercle `EastBank` : 54 unités autour de (396, -2870) |
| **7. Ouest et domaines** | chaque famille a sa porte, son signe, sa plante, sa manie | par domaine, § 5 | un signe par porte | une scène devant chacune | cours vides : plus tard, même méthode |

## 4. Les bâtiments, un par un

« Aujourd'hui » : ce que voit quelqu'un qui passe. « Il faut » : ce qui suffit pour le reconnaître.

| Bâtiment | Aujourd'hui | Il faut | Où (essai) |
|---|---|---|---|
| Hôpital | mur blanc nu sur l'avenue | entrée blanche à auvent turquoise, croix ronde, deux draps blancs à croix verte, environ 37 unités de haut, buis | façade x -30, z -3382 |
| Stade | muret de brique | porte rouge à chaume, tour du tambour, bannières sur le mur et en allée | porte dans l'axe (-0,34 ; 0,94) depuis (-393, -3444) |
| Académie | porte banale sous un cercle blanc | portail à la feuille, cloche dans sa tour, cibles contre le mur, cerfs-volants | (-203, -3504), 62° |
| Conseil | déjà fort | quatre lanternes en allée, deux drapeaux | x ±22, z -3540 et -3518 |
| Bains | comme le poste de police | porche bleu aux trois vapeurs, bûches, petite pièce vitrée rouge sur le toit, vapeur | (-532, -3291) ; retirer un des deux arbres devant |
| Cimetière | blocs blancs | stèles gravées de quatre formes, fleurs, encens, allée de lanternes, flamme au bout, érables rouges **nulle part ailleurs** | centre (-432, -2312), 42° |
| Entraînement | troncs et stèle vide | cibles, mannequins, deux bannières. **D'abord écarter les troncs** du cercle | cercle `Leaf` |
| Ramen | dos de cabane en bois | comptoir ouvert, tabourets, bol géant et baguettes, vapeur | (-55, -3193) |
| Raviolis | mur fermé | ouvrir la façade ; brochette géante, auvent vert | (-48, -3075) |
| Grill | maison banale | flamme ronde en façade, auvent ocre, fumée au toit | (41,5 ; -3302) |
| Fleuriste | maison banale | gradins de pots, auvent bleu, fleurs qui montent | (52, -3071) |

## 5. Les sept portes

Un seul modèle, `portail` dans `village.py` : deux piliers, un toit, des battants ouverts, 20 de large sur 14 de haut. Changent : la laque, la tuile, la toile, le signe, et une scène devant.

| Signe | Laque | Tuile | Toile | Scène | Place |
|---|---|---|---|---|---|
| Lune | `#D6DEEC` | tôle bleue | `#4668A0` | rien : c'est la maison sobre | (471, -3529) |
| Flamme | `#3A4468` | ardoise | `#364068` | rien ; **il n'y avait pas de porte** | (-557, -2941) |
| Patte | `#92603C` | planches | `#864A2C` | trois chiens, leurs gamelles | (471, -3119) |
| Marmite | `#C43C2C` | corail | `#BA3628` | grande marmite, vapeur | (610, -2715) |
| Bois | `#705C3E` | verte | `#4C6C3C` | jeunes plants | (511, -2301) |
| Fleur | `#EED6D6` | corail | `#C45C86` | étal de fleurs | (299, -2172) |
| Ruche | `#463E4A` | planches | `#424052` | ruches ; un arbre cache la porte | (-673, -2511) |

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
Deux solutions : décaler le cercle sur les pavés au sud de l'arbre, ou déplacer l'arbre. DESIGN conseille la première. François tranche.

## 7. Les cinq premières minutes

Durées visées, pas mesurées. Chaque étape montre la suivante au loin.
1. **0:00, la forêt.** Corde, chemin, porte au fond. Une consigne : « Follow the path ».
2. **0:40, le bandit.** Le camp se voit avant l'homme. Une chose à apprendre à la fois.
3. **2:00, la porte.** Les arbres s'écartent. Un silence, puis la musique du village (DEV, CM pour les mots).
4. **2:20, on lui parle.** `TalkInk`, posé.
5. **2:45, il crée son ninja.** `creation`, à poser en premier.
6. **4:00, il choisit son modèle.** `choix-maitre-arrivee`, puis `choix-maitre`.

## 8. Références regardées

Pour l'idée, jamais pour copier : [cordes sacrées](https://www.mlit.go.jp/tagengo-db/common/001561499.pdf), [Yakushima](https://www.mlit.go.jp/tagengo-db/common/001564443.pdf), [ancien hôpital Saiseikan](https://www.gov-online.go.jp/hlj/en/february_2025/february_2025-02.html), [ancienne école Kaichi](https://www.mlit.go.jp/tagengo-db/common/001654055.pdf), [bannières de sumo](https://japantimes.co.jp/sports/2018/11/13/sumo/sumo-101-nobori), [tour du tambour](https://www.japanistry.com/ryogoku-kokugikan), [bains de Dogo](https://en.matsuyama-sightseeing.com/topics/2-2), [cimetière d'Okunoin](https://www.tokyoweekender.com/location/okunoin-cemetery/), [enseignes de Dotonbori](https://www.mlit.go.jp/tagengo-db/en/R4-00636.html), [Nagamachi](https://visitkanazawa.jp/en/know-before-you-go/detail_310.html), [teinture en rivière](https://web-japan.org/atlas/crafts/cra12.html), [silhouettes et repères](https://worldofleveldesign.com/categories/game_environments_design/silhouette-design-game-environments.php).
