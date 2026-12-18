# Pilote « WATCH THE WALL » — la part du DEV (P1 à P6), 18/12 nuit

Réponse à INBOX-CM-PILOTE-RUELLE-20261218. Preuves **TECHNICAL** (tests et mesures headless sur le vrai moteur de combat) puis **NATIVE_STUDIO** le 19/12 vers minuit, dans la place de capture que François m'a laissée (section « Vu dans Studio »).

Commits : `71a81b24` (P1), `34b0db2b` (P2), `f85b6234` (P3), `3f852ea6` puis `a2e6e6eb` (P4), `f35f481f` (P5), `1cb1cddd` (P6), `91f56200` (P1, le coup final de biais) ; corrigés après Studio : `010acf32` (P5), `81c2135f` (P1), `8e6db474` (P6).

![mesures P1, P4, P2](dev_p1_p2_p4_mesures.png)

## Ce qui change dans le jeu

| # | Ce qui se passe maintenant | Preuve |
|---|---|---|
| **P1** | Un corps projeté dans un mur de maison à **30 studs/s** ou plus vers le mur ouvre la brèche **et entre dedans** : le trou grandit à sa taille (5,6 studs), le corps s'enfonce de 3,2 studs (tête et buste dedans, jambes dehors), y reste 1,15 s, puis retombe devant, au sol. **Mis K.O.**, il reste dans le trou ; le coup final y entre dès **20 studs/s** vers le mur, même de biais. Plus lent, il s'écrase sur la façade comme avant. Une nouvelle manche le sort du mur. | WallCombat 15 (4 tests P1, dont le K.O. de biais : échoue sans le changement). Planche : à gauche. |
| **P2** | Après le K.O., le vainqueur sort de la trajectoire du corps qui tombe, puis de sa longueur une fois à terre. Pendant les ultimes, les deux corps restent à **1,7 stud** au moins l'un de l'autre (Lion descendait à 1,0 ; Leaf à 0,5 ; Legion à 1,3). En jeu libre, la séparation ne change pas. | Spacing 6 (échoue sans le changement). Planche : à droite. |
| **P3** | `sceneFilm` : un temps `say` met la réplique dans **la bulle de manga du jeu** au-dessus du combattant : la même que celle des inspirations qui défient le joueur dans la rue (papier, encre, police de voix, en studs). Elle reste 2,2 s, ou `hold` secondes, puis disparaît, et toutes disparaissent à la fin de la scène. Pendant la scène, les racketteurs postés aux places de rue sont rangés avec les passants. | SceneFilm 9 ; vue dans Studio. |
| **P4** | Un coup lancé en course (Rasengan lâché, coup de pied volant, coup en courant) dont la cible passe **derrière** lui (l'AfterImage) court jusqu'au bout de sa course au lieu de s'arrêter net : s'il y a une maison devant, elle se perce. Avant, Naruto s'arrêtait à x = 2,1, à 3 studs derrière l'avatar. **Dans `q03`, le Rasengan n'a jamais été lâché** : formé, il reste dans la main jusqu'au `light` suivant (3 s au plus). | WallCombat 15 (le Rasengan esquivé perce la maison : échoue sans le changement). Planche : au milieu. |
| **P5** | `sceneFilm` : `avatar.at` et `foe.at` placent chacun au même endroit à chaque prise, `{x, y, z}` depuis le centre du lieu (axes du monde, `y` ignoré), face à face. `toward` accepte le tableau `{x, y, z}` du JSON de `NDDev`. Une place derrière un mur (ou une caisse), hors de l'arène, ou à moins de 3 studs de l'autre est refusée, avec le nom de la pièce qui gêne. | SceneFilm 9 (deux prises aux mêmes places, refus derrière un mur). |
| **P6** | Le look `default` demande le visage classique de Roblox (Smile) ; si la tête arrive sans visage, elle reçoit la texture de visage que chaque client possède. | Avatar 12 ; vu dans Studio, après correction. |

## Vu dans Studio (19/12, 0 h–0 h 30, NATIVE_STUDIO)

Observations de Claude, pas l'avis de François. Place `NinjaDuel-capture-native` (feu vert de François), chargée à chaud jusqu'à `8e6db474`, jamais enregistrée ; `sceneFilm` dans `BackAlley`, Leaf contre Legion, simulateur 540 × 960. Les façades de la ruelle sont à ±9,5 studs du centre (axe `z`).

![Studio : P3, P4, P1, P6](dev_studio_p1_p3_p4_p6.jpg)

- **P3** : la bulle « You're in my way. » est au-dessus de Naruto et la capture de Studio la filme. Elle est en studs : la caméra de duel, très près, la rend énorme.
- **P4** : la maison s'ouvre derrière Naruto ; l'écran dit « RASENGAN MISSED • PUNISH ». Réussi 5 fois sur 6. L'essai raté avait une capture d'écran pendant la prise : le serveur s'arrête une demi-seconde et décale les temps.
- **P1, vivant** : le Light3 l'envoie dans la maison. Il est dans le trou (3,2 studs dedans) pendant 1,15 s, puis retombe devant et se relève.
  - **Défaut trouvé et corrigé** (`81c2135f`) : la maison est un seul bloc solide, et la physique le ressortait sur la façade. Sa racine est maintenant ancrée tant qu'il est dans le trou.
- **P1, K.O.** : le DYNAMIC ENTRY venu de la ruelle le met K.O. dans la maison. Il reste dans le trou.
- **P5** : les places sont tenues à chaque prise.
  - **Défaut trouvé et corrigé** (`010acf32`) : le corps du joueur, debout au centre de la ruelle, comptait comme un mur.
- **P6** : le look `default` sortait avec une tête dynamique sans aucun visage, donc mon premier correctif ne s'appliquait pas.
  - **Corrigé** (`8e6db474`) : le visage classique est posé quand même. On le voit dans la case du HUD.
- **P2** : pas regardé dans Studio.

## Trois prises vérifiées, à monter ensemble

La chorégraphie d'un seul tenant ne marche pas encore. Après les trois coups, la poursuite automatique emmène l'avatar contre le mur, et le DYNAMIC ENTRY envoie alors Naruto vers l'autre côté. Voici trois prises qui marchent séparément :

```json
{"street":"BackAlley","avatar":{"kit":"Leaf","at":[0,0,-6.5]},"foe":{"kit":"Legion","at":[0,0,5]},"koAtEnd":false,"tail":4,
 "beats":[{"t":0.1,"who":"foe","act":"say","line":"You're in my way.","hold":4},
          {"t":2.0,"who":"foe","act":"CloneRasengan"},
          {"t":2.9,"who":"foe","act":"light"},
          {"t":2.92,"who":"avatar","act":"AfterImage"}]}
```
**A** : la réplique, le Rasengan, l'esquive, le mur percé.
- L'AfterImage doit partir **pendant la mise en garde du coup**, 0,02 s après le `light` de Naruto.
- Plus tard, le coup touche ou l'esquive de Lee devient sa Rupture (règle du jeu).
- Ne prenez pas de capture d'écran pendant ces deux secondes.

```json
{"street":"BackAlley","avatar":{"kit":"Leaf","at":[0,0,2]},"foe":{"kit":"Legion","at":[0,0,-5.5]},"koAtEnd":false,"tail":2,
 "beats":[{"t":0.2,"who":"avatar","act":"run","hold":0.35},{"t":0.6,"who":"avatar","act":"light"},
          {"t":0.95,"who":"avatar","act":"light"},{"t":1.3,"who":"avatar","act":"light"}]}
```
**B** : trois coups. Le troisième l'envoie dans la maison, il y reste 1,15 s et retombe devant.

```json
{"street":"BackAlley","avatar":{"kit":"Leaf","at":[0,0,6]},"foe":{"kit":"Legion","at":[0,0,-6]},
 "beats":[{"t":0.3,"who":"avatar","act":"DynamicEntry"}]}
```
**C** : le DYNAMIC ENTRY le met K.O. dans la maison. Il y reste.

- La caméra de duel se coince contre le flanc d'une maison quand l'avatar glisse dans l'espace entre deux maisons après l'AfterImage (prise A). Vos caméras de tournage ne sont pas touchées.

## Pour l'ANIMATEUR

- Le passage d'un corps dans le mur envoie `housebreak` avec `body=true` et `again=true` (`WorldReaction.widen`) : c'est l'événement pour la brèche plus forte (poussière qui sort, planches). Le corps reste en `WallSplat` dans le trou, puis `Knockdown` à la sortie.
- Les réactions de Naruto et la sphère sont à toi (INBOX-ANIM-PILOTE-20261218).

## Reste à faire

- Une prise d'un seul tenant du pilote : la place de l'avatar avant le DYNAMIC ENTRY (la poursuite le colle au mur).
- P2 dans Studio.
- Le constat de l'ANIMATEUR (« le deuxième Light est mangé, un coup sur deux touche ») : pas regardé.
