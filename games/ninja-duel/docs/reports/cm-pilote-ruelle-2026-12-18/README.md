# Pilote CM « WATCH THE WALL » — un duel de rue dans les Back Alleys (18/12 soir)

**Décisions de François (18/12, 21 h 30 puis 22 h) :**
- Un seul pilote de grande qualité, aucune autre production avant sa validation.
- Concept choisi : « ruelle + mur ».
- Adversaire : au choix du CM.

**Mécanique propre à Ninja Duel :** les duels de rue, où le village se casse. On se bat n'importe où dans Konoha, et les maisons se percent (`WorldReaction.breach`).

**Les essais et leurs observations (NATIVE_STUDIO) :**
- Faits dans la place commune (`capture @ 21a28e32`), avec `sceneFilm` dans `BackAlley`.
- Filmés par la capture vidéo de Studio (`Roblox_Studio.video_capture`), le simulateur réglé sur une vue de 540 × 960.
- Ce sont les observations du CM, pas l'avis de François.

## Ce qui est réglé

- **L'image verticale nette** (O1 de `cm-ep1-audit-2026-12-18`). Le simulateur d'appareil du client (`hd_1080`, résolution 540 × 960) et la capture vidéo de Studio donnent :
  - 1104 × 1952 en natif, 30,2 images par seconde, aucune perte ;
  - le son du jeu dans le fichier ;
  - et tout cela **sans prendre l'écran de François**, Studio même en arrière-plan.

  Planche `q01`.
- **Le lieu.** Les Back Alleys (`HubMap.Streets` `BackAlley`) : une ruelle de 19 studs entre deux rangées de machiya, avec lanternes, banderoles et pavés. Il y a de la profondeur, c'est fait pour le vertical. Les murs sont déjà des maisons (`WorldMaterial` « house », 417 pièces).
- **Les visages.** Sans `look`, l'avatar est celui de François : visage et cheveux. Naruto a des expressions (bouche ouverte quand il est touché, `q02` à 3,6 s).

## Le scénario (environ 13 s)

| Temps | Plan | Ce qu'on voit | Texte / son |
|---|---|---|---|
| 0–1,0 | A, image 0 | Le mur d'une machiya (lanterne, fenêtre) remplit la droite de l'image. Naruto entre devant, sa bulle du jeu : « You're in my way. » | « WATCH THE WALL 👀 » |
| 1,0–1,6 | B | Gros plan de 3/4 face sur le visage de l'avatar : il sourit | — |
| 1,6–3,6 | C | Naruto fait un clone, le Rasengan se forme (sphère bleue visible), il fonce ; l'avatar esquive au dernier moment (AfterImage) ; le Rasengan frappe **le mur** : premier trou, éclats, poussière | le choc |
| 3,6–5,0 | D | Naruto se retourne, l'avatar est déjà derrière lui | — |
| 5,0–7,0 | E | Trois coups lisibles ; Naruto encaisse chacun (recul, visage) | les coups |
| 7,0–8,5 | F | DYNAMIC ENTRY : le coup de pied volant envoie Naruto **dans le même mur**. Il passe par le trou, la façade éclate, la poussière sort | le gros choc |
| 8,5–12,0 | G | La poussière retombe sur le trou ; l'avatar se pose devant, debout, et tourne la tête vers nous | — |
| 12,0–13,0 | — | « NINJA DUEL · FREE ON ROBLOX », petit, sur l'image qui bouge encore. Aucune carte sombre | — |

**Le principe :**
- Une promesse : regarde le mur.
- Le mur casse une première fois, par la faute de Naruto.
- Puis Naruto lui-même passe au travers.

Tout se comprend sans le son et sans lire.

## Ce que le jeu doit permettre (demandes)

### DEV

| # | Demande | Constat |
|---|---|---|
| P1 | **La traversée.** Un corps projeté dans un mur de maison avec assez d'énergie passe dans le trou : il disparaît dans la maison (ou ressort dans la rue d'à côté), et le trou grandit à sa taille. À défaut, il reste au moins enfoncé dans le trou, jambes dehors | `q02` : les brèches se font (2,5 et 3,3 s), mais Naruto reste collé au mur, dans la ruelle |
| P2 | **Les corps ne se traversent plus** : une distance minimale entre deux combattants, et un atterrissage jamais sur l'autre corps | `cm-ep1-audit` D3 ; ici aussi à 3,4 s |
| P3 | **`sceneFilm` : une réplique.** Un temps `say` qui affiche la vraie bulle de manga du jeu (Banter) au-dessus d'un combattant. Et aucune bulle de passant avant t = 0 | `q02`, image à 0,6 s de la prise 102 : la bulle d'un passant |
| P4 | **Un jutsu raté qui rencontre un mur le perce.** CloneRasengan esquivé, la sphère va au mur | `q03` : aucun coup, aucune brèche, la sphère ne se voit pas |
| P5 | **`sceneFilm` : des places sûres.** Une direction `toward` donnée en tableau `{x,y,z}` dans le JSON de `NDDev`, et une place de départ par combattant (`at`, relative à la rue). Ainsi le mur visé est le même à chaque prise | Huit prises de LeeWeights, huit fins différentes |
| P6 | Le look `default` avec un visage (D1) | déjà signalé |

### ANIMATEUR

- **Les réactions de Naruto** à chaque coup : recul, déséquilibre, visage. Et la projection du DYNAMIC ENTRY lisible : vol en arrière, bras devant.
- **Le Rasengan visible** : la sphère bleue dans la main pendant la course.
- **La brèche** : un éclat plus gros quand un corps passe ; la poussière qui sort par le trou ; des planches qui pendent.
- **La pose après la victoire** : debout, lisible de face (A7).

### OUTILLEUR

- Mettre la capture native dans F4 / ClipAssist : `video_capture` de Studio, simulateur 540 × 960, et le repère de temps de la scène dans le manifeste (`game_clock_alignment` est à `not_configured`).
- NDReplay sur les corps visibles (O2), pour filmer le même combat sous plusieurs angles.

## La part du CM

- **Les caméras** : un module de plans en portrait pour la ruelle, calés sur les événements de la scène. Plans A à G, visages de 3/4 face, persos sur la moitié de la hauteur au moins.
- **Le son** : les sons du jeu d'abord ; un gros choc sur chaque brèche ; une musique à proposer à François.
- **Le montage** (`render.py`) : aucune carte de fin sombre, le texte d'accroche seulement.
- **Avant de livrer** : les six questions de François, et la relecture image par image.
