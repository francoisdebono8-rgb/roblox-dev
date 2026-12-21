# Étude des combats de Naruto sur Sakugabooru (21/12)

ANIMATEUR. Demande de François : « une mine d'or » — étudier les combats de l'anime pour améliorer nos coups. Skills suivis : ninja-animation-direction, ninja-player-experience.

**Méthode.** Extraits regardés dans le navigateur, image par image : la vidéo est mise en pause et on pose des vignettes horodatées côte à côte dans la page. Rien n'est téléchargé ni copié dans le dépôt : on cite les extraits par numéro de page, épisode et seconde. Les durées sont relevées sur l'image (24 im/s), pas estimées. Nos chiffres viennent des `markers` et des rotations des clips exportés (`src/Client/AuthoredClips*.luau`, 30 im/s).

Statut : **TECHNICAL** (relevés et mesures). Rien n'est encore modifié en jeu ; les propositions ci-dessous sont à faire puis à voir en jeu.

## Extraits étudiés

| Page | Épisode | Qui | Ce qu'on y apprend |
|---|---|---|---|
| [121591](https://www.sakugabooru.com/post/show/121591) | 30 (N. Matsumoto) | Sasuke contre Neji | disparition-réapparition, poing souple contre attaque large |
| [252598](https://www.sakugabooru.com/post/show/252598) | 48 | Lee contre Gaara | course, coup de poing en trois temps, rythme de Lee |
| [164550](https://www.sakugabooru.com/post/show/164550) | 133 (N. Matsumoto) | Naruto contre Sasuke | corps à corps, uppercut, réaction du corps touché |
| [164555](https://www.sakugabooru.com/post/show/164555) | 133 (N. Matsumoto) | Sasuke contre les clones | enchaînement aérien, appui sur l'adversaire |
| [139538](https://www.sakugabooru.com/post/show/139538) | film 1 (T. Honda) | jeu d'acteur | tissus, gilet, cols (voir `tenues/silhouettes/fiches_vague1.md`) |

Autres pistes notées pour la suite (classées par score sur le site) : [164560](https://www.sakugabooru.com/post/show/164560), [164553](https://www.sakugabooru.com/post/show/164553), [252684](https://www.sakugabooru.com/post/show/252684) (ép. 48, rotations), [252992](https://www.sakugabooru.com/post/show/252992) (ép. 19), [128534](https://www.sakugabooru.com/post/show/128534).

## Ce que montrent les images

### 1. Le contact est une pose tenue, pas un passage
- **164550, 5,90-6,40 s (Naruto frappe Sasuke au ventre).** Naruto arrive en fente très basse, tête en avant, poing enfoncé ; la pose de contact reste **3 dessins de 2 images (≈ 0,25 s)** pendant que c'est le corps de Sasuke qui bouge : il se plie autour du poing et monte sur la pointe des pieds.
- **164550, 7,80-8,40 s (uppercut).** Naruto ramassé sous Sasuke (7,89), extension (7,97), puis gros plan sur le visage touché tenu **2 dessins (8,05-8,14)**, une image étirée de traits de vitesse (8,22), puis plan large : Sasuke décolle.
- **252598, 4,50-5,13 s (Lee).** Poing armé en gros plan pendant **≈ 0,4 s**, une seule image blanche de traînée (5,00), puis la conséquence (Gaara repoussé derrière son sable).

→ **La lecture du coup vient de l'arrêt au contact, et de la réaction de celui qui encaisse.** L'attaquant ne continue pas son geste à pleine vitesse au moment du contact.

### 2. Préparation longue, frappe d'une image
- 252598 : ≈ 10 dessins de préparation pour 1 image de frappe. 164550 : la frappe elle-même tient en 1 à 2 dessins ; tout le reste est préparation et tenue.
- Les traînées (smears) n'occupent qu'**une image**, jamais deux de suite.

### 3. Chaque personnage a son rythme
- **Naruto (Legion)** : écarts de jambes énormes, poids trop engagé, tête qui part avant le corps, poing qui part de loin (164550, 6,40-6,98 : il se jette encore après le premier coup). Bagarreur.
- **Lee (Leaf)** : jambes parfaitement tendues, pose de garde nette entre deux actions (252598, 13,00-13,25 : bras ouverts, immobile), puis départ explosif. Contraste immobile / très rapide.
- **Sasuke (Lion)** : se sert de l'adversaire comme appui (164555, 34,25 : appui renversé sur la tête d'un clone ; 34,75-35,25 : roulade et reprise au sol) ; chaque coup finit dans le départ du suivant. Il disparaît et réapparaît en l'air (121591, 22,08-22,42 : 3 images de traînée violette, puis il est déjà en coup de pied).
- **Neji (GentleFist)** : bouge à peine ; petites rotations du buste, paumes (121591, 22,50-23,92 : Sasuke s'agite autour de lui, lui reste planté).

### 4. La réaction est une phrase entière
164550, 8,47-8,80 et 164555, 34,75-35,50 : touché, le corps se plie, décolle, tourne, se réceptionne en roulade et repart. La réaction est aussi soignée que le coup.

## Nos clips, mesurés (21/12)

Mesures sur les clips exportés, 30 im/s ; « contact » = marqueur `contact`.

| Clip | contact | après le contact |
|---|---|---|
| Lion.Light1 (Sasuke) | 0,133 s | **pose tenue** : 13°, 13°, 11°, 12°, 3° par image |
| Lion.Heavy | 0,300 s | **pose tenue** : 10°, 9°, 7°, 5° par image |
| Leaf.Light1 | 0,083 s | 16° puis 41° : le bras repart presque tout de suite |
| Leaf.Light3 | 0,100 s | **77°, 87°, 74°, 74°** par image : aucun arrêt au contact |
| Leaf.Heavy | 0,267 s | **116°, 116°, 64°, 79°** : le contact tombe en pleine rotation |
| Legion.Heavy | 0,300 s | **113°, 105°, 96°, 84°** : aucun arrêt au contact |
| Legion.Light1 | 0,083 s | 69° puis 19° |
| GentleFist.Light1 | 0,083 s | même profil que Leaf.Light1 (50/63/18/41/17 contre 44/62/16/41/17) |

Constats :
1. **Lion (Sasuke) tient déjà son contact ; Leaf, Legion et GentleFist non** sur leurs coups lourds. C'est l'écart le plus visible avec l'anime.
2. **Leaf, Legion, GentleFist et Copycat ont les mêmes temps** (Light1 contact 0,083 s, Light2 0,083-0,100, Light3 0,100-0,117 ; toute la série Air identique). Ils ne se distinguent pas par le rythme, seulement par les poses. GentleFist.Light1 est presque le même mouvement que Leaf.Light1.
3. Côté DEV (pour information, pas à changer ici) : le hitstop des coups légers est 0 (`Combat.luau`, HITSTOP.light). Ce n'est pas un défaut : l'arrêt doit venir de la pose tenue dans le clip, pas d'un gel du jeu.

## Changements proposés pour les générateurs Blender

Par ordre d'effet attendu. Chaque point se fait dans le générateur du kit (`tools/blender/`), puis export, puis vu en jeu de face, de profil et à la caméra normale.

1. **Tenue au contact pour Leaf, Legion, GentleFist (coups lourds d'abord).** Après le marqueur `contact`, garder la pose de frappe 2 à 3 images à 30 im/s (≈ 0,07-0,10 s) avec un léger enfoncement (quelques degrés), puis repartir. Ne pas déplacer `contact` ni `recover` : la fenêtre de jeu ne change pas, seule la répartition des poses dans le clip change.
2. **Une seule image de traînée.** Là où un générateur étire deux images de suite à pleine vitesse, n'en garder qu'une, et mettre la vitesse dans la préparation.
3. **Donner un rythme propre à chaque kit** (sans toucher aux fenêtres de jeu, voir ci-dessous) :
   - *Legion (Naruto)* : préparation plus large et plus basse, tête en avant, poids qui dépasse l'appui avant ; récupération avec un pas de rattrapage.
   - *Leaf (Lee)* : pose de garde très nette entre deux coups, jambes tendues au maximum au contact, départ explosif.
   - *GentleFist (Neji)* : faible déplacement du centre, paume plutôt que poing, rotation du buste courte ; à refaire pour qu'il ne partage plus la trajectoire de Leaf.Light1.
   - *Lion (Sasuke)* : déjà le meilleur sur la tenue ; ajouter un départ du coup suivant dans la fin du coup précédent (la récupération du Light1 regarde déjà vers le Light2).
4. **Réactions** (`clips_react*.py`) : le corps touché se plie autour du point d'impact et monte sur les pointes avant de reculer (164550, 6,07-6,31).

**À voir avec le DEV avant de toucher aux temps de jeu** : si on veut une vraie différence de rythme entre kits (par exemple un Legion plus lent à partir mais plus lourd), il faut changer `contact`/`recover` dans les tables de combat, ce qui est de l'équilibrage. Je ne le fais pas dans les clips seuls.

## Limites
- Cinq extraits regardés, tous de la première série ou du premier film. Les combats de Shippûden ne sont pas encore regardés.
- Les relevés de durée ont la précision d'un pas de 2 images.
- Rien n'est encore modifié dans le jeu : **pas encore vu en jeu**.
