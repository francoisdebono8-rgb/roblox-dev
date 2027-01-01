# Validation de la bêta — rapport unique (OUTILLEUR)

## Passage refait, 01/01/2027, 22 h 20 à 23 h, monde 3D visible : GO technique sur `1e0ed742`

Tête de la branche commune : **`1e0ed742`, runtime `9c69c6983216`**. C'est la correction du bandit et des corps par le DEV.
- La console dit `release @ 1e0ed742`. La CI est verte sur ce commit.
- Le DEV ne l'avait pas encore vue à l'écran. **Ce passage est cette vue.** Au DEV de la nommer candidate.
- Une seule Studio en Play, la mienne, donc le monde 3D était visible tout du long. Preuves : `final2/`.

| # | Essai | Résultat | Preuve |
|---|---|---|---|
| G1 | Le joueur est habillé dès la première image de la forêt | PASS | `final2/01` |
| G2 | **Début du combat du bandit** : le bandit est face au joueur, les deux à l'écran, à la première image de la manche | PASS (corrige F10) | `final2/02` |
| G3 | Pendant la manche, aucun tronc dans l'anneau ne cache un des deux ; l'impact et le K.O. se voient | PASS (corrige F10) | `final2/03`, `04`, `05` |
| G4 | Création en 3D : le perso, les coiffures et les tenues en vignettes | PASS | `final2/06` |
| G5 | Genin Forest : ceinture blanche, plus de bande couleur peau | PASS (corrige le n° 29) | `final2/07` |
| G6 | Porte : l'Ōtsutsuki dans l'image, page de conversation, pas de bras du joueur dans le cadre | PASS | `final2/08` |
| G7 | Choix du maître en 3D, premier duel, victoire avec le portrait du joueur habillé | PASS | `final2/09`, `11` ; robot `joueur`, 38,5 s |
| G8 | Marché : les six aperçus portés par le joueur | PASS | `final2/12` : à l'ouverture, les cartes restent vides 1 à 2 s (P2, DEV) |
| G9 | « No such code » n'est plus redit sur le titre SHOP | PASS (corrige F11) | `final2/13` |
| G10 | Deux clients : les deux corps sont entiers chez l'autre au village ; défi, duel sur « Avenue », puis forfait quand l'un part (« They ran. You win. », +24) | PASS | journal serveur, textes à l'écran (pas de capture à plusieurs) |
| G11 | Premier duel : la consigne du coach se pose sur le corps du joueur quand la caméra le cadre bas | FAIL | `final2/10`. **P2, DESIGN** |
| G12 | Console | PASS | aucune erreur rouge ; `[AwakenFX]` (9 images remplacées, P2 ANIMATEUR) ; un avertissement « Player:Move called, but player currently has no humanoid » (P2, DEV) |

Pas vus : le stade et The Class Rep (le stade n'est bâti qu'au tournoi), deux rivaux de rue de près, la manette, un vrai téléphone, la sauvegarde.

**Verdict : GO technique.** Le P1 du bandit est corrigé et vu. Aucun P0, aucun P1 ne reste. Il reste : **ton essai, ton GO et le jour.**


## Passage final, 01/01/2027, 18 h 20 à 19 h : GO technique

Candidate : **commit `eacebd43`, runtime `9ad3b379a05c`**. Ma place est construite à `d1c675a1`, même runtime. La console dit `release @ d1c675a1`.

Mesures de Claude (TECHNICAL / NATIVE_STUDIO), pas l'avis de François. **Son essai humain et son GO de publication restent à lui.**

**Les trois blocages de 15 h sont levés :**

1. **Essais.**
   - La place à publier du DEV a joué ses 97 essais.
   - CI verte sur `d1c675a1` (même runtime) : les quatre builds et toutes les suites.
   - Le rouge « Essais » du pré-vol d'ici vient seulement de ma construction sans luau.
2. **Offres.** Aucune offre en Robux n'est affichée. Les 26 sont cachées (pré-vol VERT).
   - La boutique de la bêta ne montre que « Fighters » et « Ryō ».
   - « I have a code » répond : NINJADUEL est refusé (« No such code ») tant que le jour J n'est pas donné, comme prévu.
3. **Écrans.** Les nouveaux écrans sont allumés (pré-vol VERT), et le DESIGN donne GO côté image (tableau des 28 écrans).
   - J'ai vu dans le nouveau style : chargement, objectif, coach, HUD de combat, création, page de la porte, HUD du village, victoire, menu, marché, boutique, code, commandes tactiles.
   - **Réglage « Enable Mesh / Image APIs »** : ALLUMÉ, lu par le DEV sur la page du jeu avec l'accord de François (pré-vol VERT).

| # | Essai (candidate `9ad3b379`) | Résultat | Preuve |
|---|---|---|---|
| F1 | Intro : forêt, « Follow the path », « Hold Shift to run », bandit | PASS | `final/02`, `03`, `04` ; combat du bandit joué par le robot `joueur`, gagné en 6,7 s |
| F2 | Création, page de la porte (« Hold E to pass »), choix de l'inspiration en marchant jusqu'au maître | PASS | `final/06`, `07`, `08` ; choix du Loudmouth (Legion) |
| F3 | Premier duel contre le Fated Genius, puis la victoire | PASS | robot `joueur`, 53,6 s ; +180, +60 XP, « Academy Graduate » ; `final/09` |
| F4 | Console | PASS | plus aucun « [VfxHit] … images not served » ; plus de `81504106` ; aucune erreur rouge |
| F5 | Tenue de dos, en course et en combat | PASS | pantalon et tunique sans peau entre les pièces ; `final/03` |
| F6 | Boutique et code | PASS | `final/12`, `13` |
| F7 | Tactile en combat : Galaxy A06, iPhone 14, iPhone 7 | PASS | Lock, Grab, Heavy, Guard, Dash, Strike, Jump lisibles et sans chevauchement ; sur iPhone 7, des icônes sans texte ; `final/14` à `16` |
| F8 | Deux clients : défi par le coup, acceptation 1,6 s plus tard, duel sur « Avenue » | PASS | journal serveur |
| F9 | Deux clients : un joueur quitte en plein duel | PASS | l'autre voit « They ran. You win. », +24, « OPPONENT LEFT / BACK TO KONOHA » |
| F10 | Début du combat du bandit | FAIL | le bandit est au premier plan en bas à gauche, le joueur lui tourne le dos ; un gros arbre dans l'anneau cache les deux combattants ; `final/04`, `05`. **P1, DEV (caméra, anneau) et ANIMATEUR (arbres)** |
| F11 | Le message « No such code » | FAIL | il se pose sur le titre SHOP, en haut à gauche ; `final/13`. **P2, DESIGN** |
| F12 | Le chemin du code | à dire | menu → Shop ouvre le **marché** ; le code est dans la SHOP, qu'on ouvre en touchant sa bourse de Ryō en haut à droite. **CM** : « SHOP, HAVE A CODE? » devient « Shop → touche tes Ryō → I have a code ». P2 |
| F13 | `[AwakenFX]` : 9 images remplacées par celles du jeu | FAIL | console. **P2, ANIMATEUR** |

**Pas vu par moi sur cette candidate :**
- **Le rendu 3D après les 20 premières secondes.** La fenêtre du DEV était en Play en même temps que la mienne, et ma capture n'a plus montré que l'interface. Les portraits, les aperçus du marché et les tenues de la boutique n'étaient donc pas visibles pour moi ; ils le sont dans le tableau du DESIGN.
- Les deux points que le DEV m'avait confiés : la caméra de la porte à deux joueurs et le bras dans une conversation. Le DEV les revoit lui-même à l'écran depuis 18 h 35.
- Manette et console, vrai téléphone, sauvegarde et reconnexion du même compte (il faut le jeu en ligne), tournoi, classé et entraînement sur ce runtime. Les trois derniers sont PASS sur le runtime du 31/12 (ci-dessous).

**Verdict : GO technique pour la bêta.** Aucun P0 ne reste. Le P1 du début du combat du bandit dégrade la première minute sans la bloquer : le combat se joue et le coach parle. À François de dire s'il le veut corrigé avant.
- Restent, avant la publication : **ton essai à toi**, **ton GO** et **le jour**.
- Le jour J : entrer dans le jeu publié avec un vrai compte, en sortir, puis revenir, pour la sauvegarde.

Note : pour fermer Studio sans laisser de fenêtre « enregistrer ? » sur l'écran de François, j'ai enregistré mes deux copies d'essai (`LAB/robots/NinjaDuel-partie.rbxlx` et `NinjaDuel-final.rbxlx`). Ce ne sont que des copies de `dist/`, aucune place du jeu.

---

## Rapport du 31/12/2026, 15 h (candidates précédentes)

Mesures de Claude (TECHNICAL / NATIVE_STUDIO). Ce n'est pas l'avis de François : son essai humain reste à part.

## Verdict : NO-GO pour l'instant

Trois points bloquent la publication (P0) :

1. **La place à publier n'a pas joué ses essais.** Le pré-vol est rouge sur « Essais », car ma place est construite ici sans luau ni lune.
   - **15 h 40 : la CI est verte sur le runtime de la candidate** (`eeafbf1b`) : quatre builds, release avec ses suites, toutes les suites. Il reste seulement à construire la place à publier là où luau tourne.
   - Sur le même arbre du jeu (`7a933992`), le DESIGN a obtenu `dev.py valide` BON, 204 suites sur 204.
   - Le DEV a fermé les trois suites rouges (`eeafbf1b`) : `VillageDuels`, `CupInk` et `Onlookers` étaient des défauts des essais, pas du jeu.
   - Reste à construire la release avec ses suites : sur le Mac, ou en CI.
   - La CI n'avait fini aucune série depuis le 26/12, car chaque envoi annulait la série en cours. C'est corrigé ici : la série en cours va jusqu'au bout, une seule attend derrière.
2. **26 offres affichées sans ID**, toutes en SOON. Le pré-vol est rouge.
   - **Décision de François (31/12, 15 h 15)** : pas de produits Robux pour la bêta, ils seront créés plus tard.
   - Le DEV cache ces offres dans la version à publier. Le pré-vol reste tel quel et passera au vert.
3. **La direction artistique n'est pas homogène.** La version publique a `UI4` éteint, donc l'ancien style.
   - **Décision de François (31/12, 15 h 03)** : la bêta sort avec les nouveaux écrans. Tout écran sous le niveau des écrans validés (DA V7) est refait avant.
   - Le tableau des 28 écrans du DESIGN dit lesquels. Deux sont déjà des P0 du DEV : la carte d'un maître chez lui, et l'attente d'un autre joueur.
   - Le pré-vol a maintenant un point « Écrans », rouge tant que `Config.UI4` est faux.

Le moteur, le parcours et le multijoueur tiennent. Ce qui empêche le GO, ce sont la preuve par les essais, la boutique et l'image.

## Version

- **Candidate : runtime `7a93399230c3`**, construite à `762134bb`. `eeafbf1b` (le DEV, 15 h) ne change que des essais : même runtime.
  - Les quatre profils (release, debug, qa, capture) ont le même runtime, et `sourceDirty=false`.
  - Le pré-vol confirme la ligne de version.
- **Le parcours, le multijoueur et les appareils ont été mesurés sur le runtime précédent**, `66f9bb55eb3c` (places `dc5003a5`, puis `41f0d105`).
  - Entre `66f9bb55` et `7a933992`, seuls les vêtements du client changent (`Client/Cloth*.luau`, les six hauts du DESIGN). Seules les tenues ont été rejouées sur `762134bb`.
- Studio : une seule fenêtre à moi à la fois.
  - Le 31/12 vers 14 h 55, une fenêtre du CM (`CM_GETUP_tournage.rbxlx`) s'est ouverte pendant mon créneau.
  - La copie de travail `LAB/robots/NinjaDuel-partie.rbxlx` est reconstruite depuis `dist/` à chaque candidate, jamais enregistrée par Studio.

## Tableau des essais

Sévérités : P0 bloque la sortie, P1 la dégrade fortement, P2 peut attendre.

| # | Essai | Résultat | Preuve | Version | Propriétaire | Sév. |
|---|---|---|---|---|---|---|
| 1 | Quatre profils, un seul commit et un seul runtime | PASS | `dist/*.json`, pré-vol « Version » | 762134bb | OUTILLEUR | – |
| 2 | Essais Python (17), isolation des builds, docs, architecture | PASS | sortie locale | 762134bb | OUTILLEUR | – |
| 3 | Suites Luau sur la candidate | PASS | **CI 52976761411 sur `eeafbf1b` (15 h 20), verte de bout en bout**, la première depuis le 26/12. Build release avec ses suites : 633 s, PASS. Debug, QA et Capture reprennent la réponse en 2 à 3 s. Puis l'isolation, les docs et toutes les suites (208 lignes PASS, aucun échec). Série complète : 27 min. Le DESIGN avait aussi `dev.py valide` BON, 204/204 | 7a933992 | – | – |
| 3b | La place à publier a joué ses propres essais (pré-vol « Essais ») | FAIL | Ma place est construite ici sans luau : SKIPPED. La CI ne garde pas sa place. À construire sur une machine qui a luau et lune (DEV, DESIGN ou Mac) le jour J | 7a933992 | DEV | P0 (une commande) |
| 4 | Pré-vol de publication | FAIL (2 rouges) | `preflight.md` | 762134bb | François (offres), DEV (essais) | P0 |
| 5 | Intro : chemin, bandit, coach, victoire | PASS | console `NinjaDuelFirst` : début 23,8 s, coup 56,3 s, victoire 93,4 s (latence de l'outil comprise) | 66f9bb55 | – | – |
| 6 | Le combat du bandit traverse les arbres ; la caméra fait face à un arbre au début de la manche | FAIL | captures du parcours | 66f9bb55 | DEV + ANIMATEUR | P1 |
| 7 | Création, porte, inspiration, premier duel | PASS | +180 Ryō, ACADEMY GRADUATE | 66f9bb55 | – | – |
| 8 | Premier duel : Minato entre dans le mur d'une maison, des villageois marchent dans l'anneau | FAIL | captures | 66f9bb55 | DEV + ANIMATEUR | P1 |
| 9 | Revanche, défaite 0-2, retour à Konoha, menu | PASS | +20 Ryō, conseil affiché | 66f9bb55 | – | – |
| 10 | Arbre de compétences (maîtrise) | PASS (ancien style) | « Cheaper Dynamic Entry » appris | 66f9bb55 | DESIGN (style) | P1 avec #3 du verdict |
| 11 | Achat en Ryō (masque 250) et équipement | PASS | confirmation, 10 Ryō restants, OWNED | 66f9bb55 | – | – |
| 12 | Défi de rue (E), The 8 → 1/8 BEATEN | PASS | robot `joueur`, 2-0, +60 Ryō | 66f9bb55 | – | – |
| 13 | Portraits de The 8 mal cadrés (Hard Worker, Fated Genius) | FAIL | capture | 66f9bb55 | DESIGN | P2 |
| 14 | Tournoi : inscription, tableau, quart gagné, demi perdue | PASS (partiel) | « You're through! », puis « Out this time… » | 66f9bb55 | – | – |
| 15 | Finale du tournoi et Ōtsutsuki | NON TESTÉ | pas atteints | – | OUTILLEUR | – |
| 16 | Classé : FIGHT, +25 → 1025, niveau 4 | PASS | — | 66f9bb55 | – | – |
| 17 | Marqueurs périmés : « YOUR FIRST DUEL 1 m » après le duel ; « ONIGIRI KEN NEXT • 1013 » | FAIL | captures | 66f9bb55 | DEV | P2 |
| 18 | Entraînement (TRY HIS KIT) | NON TESTÉ | manque de temps | – | OUTILLEUR | P2 |
| 19 | Sauvegarde et reconnexion du même joueur | NON TESTÉ | Studio n'a pas de DataStore (« profiles kept in memory ») et ne peut pas reconnecter le même compte | – | DEV (suites), test en direct | P1 |
| 20 | Multijoueur : défi par le coup → acceptation → duel sur place | PASS | journal serveur : défi, acceptation 1,7 s après, duel 0,05 s après, place « Avenue » | 41f0d105 | – | – |
| 21 | Multijoueur : duel complet à deux clients, résultats identiques des deux côtés | PASS | P1 gagne 2-0 (22 s, 15,8 s) ; P2 voit « DEFEAT 0–2 » ; classement +24 / −24 | 41f0d105 | – | – |
| 22 | Multijoueur : revanche à deux | PASS | « REMATCH • OPPONENT IS READY », nouvelle partie | 41f0d105 | – | – |
| 23 | Multijoueur : déconnexion en plein duel | PASS | P2 quitte à 1-0 pour lui ; P1 voit « VICTORY • FORFEIT, They ran. You win. », +21, bouton « OPPONENT LEFT » ; retour à Konoha ; aucune erreur serveur | 41f0d105 | – | – |
| 24 | Multijoueur : arrivée d'un troisième joueur en cours de partie | PASS | Player3 arrive dans la forêt, profil neuf ; P1 garde 1045 | 41f0d105 | – | – |
| 25 | Les 8 combattants × 7 familles de coups de rue (3 légers, lourd, air, esquive, garde) | PASS | `banc_clips.json` : 56 clips, tous du bon kit, aucun emprunté | 41f0d105 | – | – |
| 26 | Techniques (jutsus) des 8 combattants en duel | NON TESTÉ | seul le kit du parcours a été joué | – | OUTILLEUR | P2 |
| 27 | Impacts « animé moderne » | FAIL | `[VfxHit]` : 4 images non servies (rbxassetid 103142974880636, 79205682571618, 106966465851735, 114052840081545), l'ancien rendu reste ; `[AwakenFX]` : 9 images remplacées | 66f9bb55 | ANIMATEUR + DEV | P1 |
| 28 | Image introuvable `rbxassetid://81504106` (×3 au chargement) | FAIL | console | 762134bb aussi | ANIMATEUR / DEV | P2 |
| 29 | Tenues sur la candidate (aperçu de création) | FAIL (à vérifier) | Genin Forest : une bande couleur peau à mi-torse, devant et derrière ; Genin Navy : un carré gris au col. Voir `tenue_*.jpg`. Le DESIGN mesure encore 0,039 de peau entre les pièces, et l'ANIMATEUR peut le réduire (`OutfitDress.SKIN_UP`) | 762134bb | DESIGN + ANIMATEUR | P2 (P1 si c'est la peau) |
| 30 | Les 28 écrans de la DA, ordinateur et téléphone | NON TESTÉ par moi | tableau du DESIGN attendu (créneau 15 h 30) | – | DESIGN | P1 |
| 31 | Commandes tactiles : Galaxy A06, iPhone 14, iPad, iPhone 7, en combat | PASS | LOCK, GRAB, GUARD, JUMP, STRIKE, HEAVY, DASH lisibles, rien ne se chevauche ; consigne du coach lisible. Voir `appareil_*.jpg` | 66f9bb55 | – | – |
| 32 | Manette et console | NON TESTÉ | – | – | OUTILLEUR | P2 |
| 33 | Performance avec les vrais effets (duel de rue) | FAIL (risque) | 632 appels de dessin, 415k triangles, dont les ombres 349 / 292k : environ 4 fois la référence du 23/11. FPS non mesurable dans Studio | 66f9bb55 | DEV + ANIMATEUR | P1 (téléphone) |

Ce qui ne compte pas comme défaut (artefacts de l'outil) :
- Mes clics trop lents ou mal placés : une ancienne règle de décalage de 58 px, depuis corrigée.
- Le passage clavier ↔ tactile dans le simulateur.
- Les avertissements `AvatarBody … invalid userId` : en multijoueur, Studio donne aux joueurs des numéros négatifs.
- La carte de création restée ouverte après que je suis passé par le serveur (raccourci d'essai, sans valeur).

## Comment c'est mesuré

- **Parcours** : place release, profil neuf, vraies touches et vrais clics. Le robot `NDDuelBot` (`debutant`, puis `joueur`) joue les duels ; c'est dit à chaque fois.
- **Multijoueur** : `multiplayer_playtest`, deux clients. Le journal serveur `NDStreetLog`, le robot de rue `NDStreetBot` et `NDDuelBot` tournent sur chaque client.
  - L'intro des deux clients a été passée par le serveur (`Forest.atGate` puis `Forest.create`). C'est un raccourci d'essai : l'intro elle-même est le n° 5.
  - Les captures sont impossibles à plusieurs clients sur le Mac. Les preuves sont l'état des clients, leurs textes à l'écran et le journal serveur.
- **Banc des kits** : `NDKitBench.clips()` (`HubBody.clipName` sur chaque kit et chaque coup), dans un Play solo.
- **Appareils** : simulateur de Studio réglé avant le Play, avec `capture_device_matrix`.

## Ce qui reste avant un GO

1. **La release construite avec ses suites** (CI ou Mac), puis le pré-vol « Essais » au vert.
2. **Les 26 offres cachées** dans la version à publier, puis le pré-vol « Offres » au vert.
3. **`Config.UI4 = true`** et chaque écran au niveau, selon le tableau des 28 écrans du DESIGN. Puis je rejoue tout avec `UI4` allumé.
4. **Le P1 des impacts** : soit les 4 images de `VfxHit` servies, soit un « non » assumé.
5. **Rejouer sur la dernière candidate** : un duel, le multijoueur (défi et déconnexion) et les tenues. Puis le verdict commun.
