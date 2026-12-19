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

## Le tournage du 19/12 (CM, NATIVE_STUDIO)

**Où et comment.**
- Place commune `PLACES/NinjaDuel.rbxlx`, ligne `capture @ 8e6db474`, Studio `6d0e815a`.
- Simulateur 540 × 960, capture vidéo de Studio (1104 × 1952, 30 i/s, son du jeu).
- Une prise = une scène `sceneFilm` continue, filmée par une caméra en huit plans calée sur l'horloge de la scène.
- Les scripts sont dans le dépôt :
  - `tools/capture/command-bar/NDCM_PILOT_WALL_CAM.client.luau` (la caméra) ;
  - `NDCM_PILOT_WALL_TAKE.server.luau` (la prise).
- Onze prises (`PILOT_1` à `PILOT_11`) et une prise d'essai d'angles (`PILOT_T6`).
- Toutes ont `stalls = 0`. Le K.O. tombe vers 5,0 s, `ThroughWall` vers 5,5 s.

**Ce que les prises ont corrigé, prise par prise.**

| Prise | Défaut vu image par image | Correction |
|---|---|---|
| 3 → 4 | la bulle de Naruto coupée, un poteau devant, l'avatar qui entre dans le plan | S2 de 3/4 face, plus large (fov 64) : la bulle entière |
| 4 → 5 | la fin : 1,3 s de poussière, puis un mur avec un trou noir, aucun des deux combattants | fin refaite (voir plus bas) |
| 5 → 7 | S3 : Naruto filmé de dos pendant sa course | S3a : il fonce vers l'objectif (3/4 face), coupe dans le choc contre le mur |
| T6 | angles d'essai : depuis l'intérieur de la maison, le trou de biais, en plongée | **aucun ne montre Naruto dans le mur** (r02) |
| 7 → 9 | la réplique de l'avatar coupée en haut, puis trop petite pour un téléphone | il recule de 7 studs hors de la poussière ; plan de 3/4 face à 11 studs, fov 64 |
| 9 → 10 | « Now you're in the wall. » : 23 lettres, illisibles à la taille de l'écran | « Not anymore. » : réponse à « You're in my way. », lisible comme la bulle de Naruto |
| 10 → 11 | l'avatar immobile pendant toute la réplique | un lent arc de caméra autour de lui |

**Le montage v3** (`montage_v3.json`, `render.py`) : 8,5 s, trois morceaux de la prise 11.
- « WATCH THE WALL » est là dès l'image 0.
- Rien entre le choc et la réplique : la poussière est coupée.
- Petit « NINJA DUEL · FREE ON ROBLOX » en haut, sur l'image qui bouge, sans assombrir. C'est un nouveau mode de `render.py` : `"end": {"style": "cta"}`.
- −14 LUFS, crête −1 dB.
- `video_qc` : aucun noir ; un seul gel, les 0,2 premières secondes (l'avatar immobile).
- Planches : `r04` et `r05`.

**Les six questions** (avis du CM, pas celui de François) :
1. **Beau ?** Plutôt oui : la ruelle au soleil, les éclats, le Rasengan. Les plans de l'avatar sont plus sombres, sur les portes de la boutique.
2. **Lisible ?** Oui : menace, sphère, course, le mur qui éclate, le visage calme, le coup de pied, Naruto dans le mur, la réplique. L'esquive n'est qu'un trait jaune.
3. **Vivant ?** Naruto oui. L'avatar a le visage neutre de François et reste figé après le K.O. (r03).
4. **Impacts ?** Oui pour les deux brèches. Le gag manque : on ne voit pas Naruto dans le mur.
5. **Envie de jouer ?** Probable : « les murs cassent » se comprend.
6. **Envie de la suite ?** Pas sûr. La chute est une réplique, pas une image.

## Ce que le jeu ne permet pas encore (demandes du CM, 19/12)

### DEV

- **W1 — Le corps dans le mur reste invisible** (r02, prise T6). P1 enfonce Naruto de 3,2 studs, mais l'intérieur du trou est noir. De la ruelle, on voit un trou noir et rien d'autre. Vu de l'intérieur de la maison, il est bien là (orange).
  - Le gag « il est dans le mur » ne peut donc pas être filmé.
  - Il faudrait qu'il reste visible depuis la rue : enfoncé d'environ 1,2 à 1,6 stud seulement (dos, jambes et bras dehors), ou l'intérieur du trou éclairé ou plâtré.
  - Critère : de 3/4 face, à 10 studs, en plein jour, on reconnaît Naruto dans le trou.
- **W2 — Après le K.O., le vainqueur est figé** (r03). `freezedetect` relève 0,7 s quasi identiques sur la réplique de la prise 10. Il garde aussi le visage tourné vers le vaincu, même en marchant : la marche du temps 5,6 s le fait reculer à reculons.
  - Une pose de victoire ou de la respiration pendant `koHold` le rendrait vivant.
  - Un `toward` qui le retourne vers la caméra permettrait le plan « il s'éloigne, le trou derrière lui ».

### ANIMATEUR

- **W3 — La poussière du corps dans le mur couvre tout l'écran pendant environ 1,2 s** (r01, prise 11, vidéo 6,9 à 8,1 s, scène 5,8 à 7,0). Toute caméra à moins de 8 studs du trou est dedans.
  - Il faudrait une bouffée forte de 0,3 s, puis une poussière qui retombe au sol et laisse voir le trou.
  - Rappel : A2, A3, A5, A6 et A8 de `cm-ep1-audit` restent ouverts.
- **W4 — L'AfterImage se lit comme un trait jaune** (r04, image 3,25). L'image fantôme, à l'endroit quitté, devrait rester visible environ 0,3 s, pour que le Rasengan la traverse.

### OUTILLEUR

Rien de bloquant. La capture native de Studio et le simulateur ont fonctionné pour les 12 prises, sans prendre l'écran.

### Retour de François (19/12, 1 h 17) et montage v5

> « juste on voit pas que j'esquive le trou quand naruto casse le mur sinon c'est mieux »

**Pourquoi l'esquive ne se voyait pas.** Le plan S3a filmait Naruto qui fonce. La place de l'avatar était hors champ : on ne voyait qu'un trait jaune.

L'AfterImage n'est pas un pas de côté. À 2,70 s, l'avatar est emmené de z −6,4 à z +6,1, derrière Naruto, dans un éclair doré. Le Rasengan arrive ensuite sur la place vide, puis dans le mur.

**Le plan qui le montre** (prises 12 à 14) :
- S3p, de profil et immobile, de 2,15 à 2,97 s. Naruto et sa sphère à gauche, l'avatar devant le mur à droite.
- 0,45 s de face-à-face, puis l'éclair doré. La sphère frappe la place vide et la coupe se fait dans le choc.
- La caméra ne bouge pas : l'éclair doré teinte toute l'image, et une caméra qui bouge à ce moment-là donne l'impression d'un saut (prise 12).
- Pour faire de la place, S2 est raccourci à 0,9 s et S2b à 0,3 s.

**Montage v5** (`montage_v5.json`, prise 14) : 8,3 s. `video_qc` ne relève ni noir, ni gel, ni seconde saccadée. Planche de l'esquive : `r06`.

## Publication (19/12, préparée par le CM ; François publie lui-même)

**Images.**
- `miniature_9x16.jpg` (1080 × 1920) : miniature YouTube Shorts, à téléverser depuis YouTube Studio → Contenu → Shorts → Miniature → Importer un fichier. Il faut un compte validé.
- `couverture_tiktok_3x4.jpg` (1080 × 1440) : couverture TikTok, via « Modifier la couverture » → « Importer ».
- L'image est la vraie image du montage à 4,95 s : le coup de pied part, Naruto grimace devant le mur déjà percé. Le titre « WATCH THE WALL » reprend l'accroche de l'image 0.

**Textes (anglais).**
- Titre YouTube : `He said I was in his way… 🧱 #roblox #naruto`
- Description : ce qui se passe à l'écran (Rasengan, AfterImage derrière lui, le mur percé, DYNAMIC ENTRY dans le même mur), puis le jeu, la question, Discord et TikTok.
- Tags, légende TikTok et commentaire épinglé : voir `claude/cm-pilote-ruelle-2026-12-18.md` (projet).

**À vérifier avant de publier.** Le Short promet que les murs cassent. Les murs cassables (P1 à P4) sont dans la place commune depuis le 18/12. Aucune trace d'une mise à jour du jeu en ligne depuis.
Si la version Roblox en ligne ne les a pas, un joueur venu du Short ne les trouvera pas. Il faut publier la place, avec l'accord de François.
