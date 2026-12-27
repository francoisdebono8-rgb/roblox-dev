# Les écrans, un par un (V8, 26/12)

Une fiche par écran : où il en est, sur quoi se régler, avec quoi le construire. L'entrée du dossier est [`INDEX.md`](INDEX.md) ; le contrôle après intégration, [`CONTROLE.md`](CONTROLE.md).
Chaque maquette existe en ordinateur (1600 × 900) et en téléphone (844 × 390, suffixe `-telephone`), en `.svg` et `.jpg`, dans `maquettes/a-integrer/`. La place exacte de chaque calque est dans `mesures.json` : les fiches ne la recopient pas.

## Ce qui vaut pour tous (les fiches ne disent que l'écart)

- **S'adapter.** Ordinateur : échelle `min(hauteur/900, largeur/1500)`, entre 0,62 et 1,6. Téléphone (`PageKit.isPhone`) : `hauteur/390`, entre 0,85 et 1,35. Un calque reste tenu par le bord dont il est le plus proche ; ce qui est au milieu reste au milieu ; un fond va jusqu'aux bords de l'écran, encoche comprise. Rien sous les boutons de Roblox (`PageKit.bar()`).
- **Lire et toucher.** Aucun `TextSize` sous 13 (`PageKit.read`), aucune cible sous 44 px au doigt, aucun pictogramme sous 20 px (`PageKit.LEAST`). Un corps d'Inter se multiplie par 1,21 pour devenir un `TextSize` de Roblox. Les maquettes de téléphone ne descendent pas sous 13 px de corps (`TextSize` 16) ; seules celles du combat gardent leurs tailles V7, déjà posées.
- **Mouvement.** `PageKit.spring` partout. Page : 340 ms à l'ouverture, 240 à la fermeture. Choix : 180. Appui : 90. Coup de pinceau : 280. Tout se reprend en route, rien ne bloque une entrée, tout s'arrête avec « réduire les mouvements ».
- **Gestes.** Flèches, stick ou croix choisissent ; Entrée ou A fait l'action rouge ; B, Échap ou N reviennent ; LB et RB changent d'onglet. Au doigt, un appui choisit, un appui sur le rouge agit. À la manette, un élément est déjà choisi à l'ouverture.
- **Sons** (`PageKit.sound`) : `open` et `close` pour la page, `brush` pour un choix, `paper` pour une affiche, une plaque ou un parchemin, `cloth` pour un vêtement, `tie` quand le serveur a confirmé, `wood` pour un refus.
- **Données.** Celles que l'ancien module reçoit déjà, sauf la ligne « il manque ». Le serveur décide ; la page n'affiche un résultat qu'après sa réponse.
- **Personnages.** Dans le jeu, toujours le vrai corps : `FightBody` sur une page (encré par `InkBody`), `PageActor` dans le village. Règles, contour, lumière et poses : [`PERSONNAGES.md`](PERSONNAGES.md).
- **Ressources.** Chaque image de chaque maquette, à part et transparente, avec ce qui la dessine dans le jeu : [`RESSOURCES.md`](RESSOURCES.md).
- **Construction.** Seulement quand `PageKit.enabled()` ; l'ancien écran reste intact derrière l'interrupteur.
- **Statuts.** *En jeu* : le jeu est la référence. *Posé* : dans le code, pas encore contrôlé dans Studio. *À intégrer* : la maquette est la référence.

## 1. En jeu (derrière `UI4`)

### Menu principal
- **Statut** : en jeu, vu dans Studio (ordinateur et iPhone 14 simulé, 26/12). **Référence** : le jeu ; `maquettes/integrees/menu-B*` pour l'intention.
- **Fichiers** : `Client/PageMenu`, `MenuScene`, `MenuPoses`, appelés par `InkHud`. **Ressources** : `Ink.draw` duels, techniques, dressing, map, shop, settings et leurs `sp_…`, `w_…` ; `Ink.sign`.
- **Dimensions** : `Menu.DESK` et `Menu.PHONE`. Au téléphone (V8) : entrées en 18 px, signes de 27, colonnes à 414, 510 et 652.
- **Mouvement** : le nom se coupe, le pinceau passe (280 ms), il répond à l'entrée. **V8 : deux réponses par entrée**, l'une puis l'autre (`MenuScene.ACTS`, `AGAIN`).
- **Données** : `fill(d)` (nom, rang, Ryō, objectif, lieu). **Dépend de** : rien.
- **Connu** : la ligne d'objectif trop longue s'arrête maintenant à un nom entier. Vrai téléphone, vraie manette et sons à l'oreille : pas vérifiés.

### Vestiaire
- **Statut** : en jeu, vu dans Studio (ordinateur et iPhone 14 simulé, 26/12). **Référence** : le jeu ; films dans `docs/reports/design-ecrans-2026-12-25/v8/`.
- **Fichiers** : `Client/Dressing`, `PageActor`, `OutfitDress`, `Cloth`. **Ressources** : `InkAura` (dix auras sur lin), `InkFlare` (les mêmes sans lui, et le chakra), `InkPictures`, `UiSets`.
- **Dimensions** : `D.LOOK.desk` et `D.LOOK.phone` ; quatre objets à l'écran, trois au téléphone ; les rayons s'arrêtent avant la bourse.
- **Mouvement** : `D.REACT` (il répond), `D.KEEP` (il continue tant qu'on regarde), `D.AGAIN` (un geste se rejoue après 1,15 s). **Aura et chakra** : une toile de nuit descend derrière lui et ce qu'il essaie s'y dessine (`D.behind`, `D.shine`) ; toile de lin pour ce qui est sombre.
- **États d'un objet** : porté, à lui, à acheter, pas assez de Ryō, à gagner. Un seul bouton rouge, et rien quand il n'y a rien à faire.
- **Dépend de** : ANIMATEUR, vêtements en couches et force des vraies auras. **Connu** : l'aura portée est celle du jeu, presque invisible en plein jour ; c'est le dessin derrière lui qui la montre. La toute première ouverture attend les décors si le joueur ouvre dès son arrivée (17 s mesurées une fois ; immédiat ensuite).

### Village : objectif, carte ronde, grande carte, étiquettes
- **Statut** : en jeu, vu dans Studio. **Référence** : le jeu ; `maquettes/integrees/hud-*`.
- **Fichiers** : `Client/VillageHud`, `MiniMap`, `TalkTag`, `InkStreet`. **Ressources** : `Ink.draw` stroke, disc, ring, village.
- **Mouvement** : l'objectif vient en 340 ms, reste 5,2 s, revient après 7 s sans bouger ; le nom du lieu reste 4,2 s.
- **Données** : objectif, lieu, positions. **Dépend de** : rien. **Connu** : l'étiquette de parole n'apparaît pas dans les captures de Studio, à voir à l'œil.

### Combat
- **Statut** : **posé** par le DEV le 26/12. **Maquettes** : `combat`, `combat-impact`. Contrôlé avec le vrai code, sans Studio : tous les mots à leur place ([`CONTROLE.md`](CONTROLE.md), § 5).
- **Fichiers** : `Client/FightHud`, `FightTouch`, `InkDuel`, `FaceCam` ; test `tests/FightHud`.
- **Mouvement** : le visage change avec le combat (calme, garde, touché 0,35 s, fatigué sous 25 %, content quand l'ultime est prêt).
- **Dépend de** : ANIMATEUR pour l'éclat d'encre au contact ; DEV pour la caméra (9 à 10 studs, hauteur 3,3 à 3,5, champ 48 à 50) et le contraste des joints des pavés (40 % de l'actuel).
- **Reste** : « Ready » est en `TextSize` 11 au téléphone ; les six signes demandés (`grab`, `tool`, `awaken`, `eye`, `clone`, `sand`) sont prêts dans `Ink.sign`, à brancher.

## 2. Le premier parcours complet (à intégrer en premier)

### Choix du combattant : `combattants`
- **Statut** : **posé** par le DEV le 27/12 (`Client/PickInk`), avec les maîtres du village tels quels. Écarts dans la boîte INBOX-DEV-COMBATTANTS-20261227. Pas encore vu dans Studio. Décision de François (26/12, 22 h 54) : **on ne touche pas aux maîtres**. Ne pas se servir des têtes ni du corps de la maquette comme images : garder ce que le jeu montre déjà. La mise en page, le nom coupé, les barres et le bouton restent.
- **Pourquoi cette image** : on choisit quelqu'un, pas une case. Il est grand, il pose, son nom est coupé.
- **Remplace** : `UI.selection`, `Client/LobbyPanel` (la liste reste, § 3). **Ressources** : `PageActor`, `Ink.word`, `lavis-menu-A`.
- **Mouvement** : changer de combattant fait passer un coup de pinceau (280 ms), le corps suit sans attendre. **Son** : `brush`.
- **Données** : les huit combattants, possédés ou non, leur titre (`Shared/KitTexts`). **Dépend de** : ANIMATEUR, la pose de chacun des huit. **Connu** : `PageActor` garde l'ancien corps 0,22 s, le temps que l'habit se pose.

### Affiche avant le duel : `affiche`
- **Statut** : **posée**, vue dans Studio sur les deux vrais corps (ordinateur, 26/12 au soir). **Fichiers** : `Client/FightPoster`, `FightBody` ; test `tests/FightPoster`.
- **Pourquoi** : deux silhouettes face à face coupées par une lame, comme une affiche de rue.
- **Quand** : seulement quand l'autre l'a défié. Avant les autres duels, les poses d'entrée de l'ANIMATEUR restent, avec nos mots dessus : **DESIGN est d'accord**, une affiche les cacherait.
- **Mouvement** : 1,5 s, passable. **Corrigé le 26/12** : son propre corps manquait, le rival avait deux paires de sourcils. **Reste** : le téléphone, dans un vrai défi.

### Victoire et défaite : `victoire`, `defaite`
- **Statut** : **posées**, vues dans Studio sur le vrai corps (26/12 au soir ; défaite aussi en iPhone 14 simulé). **Fichiers** : `Client/FightEnd`, `FightBody` ; test `tests/FightEnd`.
- **Pourquoi** : la même bande, debout ou à genoux. La défaite dit combien il manquait, jamais une moquerie.
- **Mouvement** : le nom se coupe à 0, il pose à 0,2, les gains tombent un par un (0,12 s d'écart). **Rouge** : « rejouer », lui seul.
- **Derrière** : le lieu du combat, flou (le flou monte en 0,45 s), chaud et lumineux si on gagne, vidé et plus sombre si on perd (`FightEnd.GRADE`). **Reste** : le voir au bout d'un vrai duel, sur chacun des quatre lieux.

### Progression et passage de rang : `progression`, `passage-de-rang`
- **Statut** : **posés** par le DEV (`Client/RankUp`, `RankPlate`, `RankPath`). `passage-de-rang` vu dans Studio ; sur un écran très large la ligne des gains commençait dans la nuit, corrigé. `progression` : pas encore vue dans Studio.
- **Pourquoi** : le rang est une plaque de bandeau en métal ; monter, c'est en faire frapper une neuve.
- **Remplace** : la partie rang de `Client/DuelBoard`, `GainFX` pour le moment du rang. **Ressources** : plaque dessinée dans la maquette (à passer en `Ink.shape`), `marques/`.
- **Mouvement** : 2,4 s, détail dans [`INDEX.md`](INDEX.md) § 4. **Son** : un métal frappé, à choisir avec le DEV (il n'est pas dans `PageKit.SOUND`).
- **Données** : rang, points, prochain palier (`Shared/Rivals`, `Progression`). **Dépend de** : DEV, déclenchement au retour au village.

### Techniques : `dojo`
- **Statut** : **posée** par le DEV le 27/12 (`Client/DojoInk`, `ScrollInk`, `DojoSheet`, `Shared/Scrolls`), avec le signe de chaque technique, en grand (`FightHud.SIGNS`), sans les dessins de la maquette. Pas encore vue dans Studio.
- **Pourquoi** : des parchemins qui montrent ce que fait la technique, pas une icône.
- **Remplace** : `Client/Dojo` et `TreePanel`. **Ressources** : `Ink.draw` `tech_…` (cinq dessins du Vengeur).
- **Envoie** : `LearnNode`, `SetNode`, `NinjaLearn`, `NinjaSet`. **Dépend de** : rien.

### Techniques, la suite : `dojo-apprise`, `dojo-style`, `dojo-arts` (27/12)
- **Accord de François sur les trois maquettes, 27/12, 1 h 54** : « Oui ça me va ». L'écran posé dans le jeu reste à lui montrer.
- **Statut** : **posées** par le DEV le 27/12. Écarts dans la boîte INBOX-DEV-DOJO-20261227. Pas encore vues dans Studio.
- **Ce qui commande.** Ces trois maquettes répondent aux questions de DEV et **priment sur `dojo`** pour la composition : sept parchemins au lieu de cinq, le signe de la technique en grand, aucun dessin de maître. `dojo` garde la feuille d'une technique pas encore apprise (« Learn it » au pied, « Then » en une ligne).
- **La rangée.** Les quatre techniques, l'éveil, « The style », « The body ». Les sept tiennent sur l'ordinateur (124 de large, un tous les 142) ; au téléphone, trois à la fois, on glisse. Au pied du parchemin : un losange par amélioration, « 3 of 9 » au-dessus de quatre, le prix si la technique est ouverte mais pas apprise, un cadenas si le niveau manque.
- **La grande feuille d'une technique apprise** (`dojo-apprise`) : signe, nom, trois chiffres **avec ses améliorations allumées**, puis de 0 à 4 lignes. Chaque ligne : losange, nom, effet en quelques mots, et à droite son état.
- **Le style et ses onze lignes** (`dojo-style`) : sur l'ordinateur, une ligne fait 38 de haut ; celle qu'on regarde s'ouvre à 74 et dit son effet. Au téléphone, deux colonnes de six lignes de 44, rien ne défile ; l'effet de la ligne choisie est au pied.
- **Les états d'une ligne** (`TreeView.status`) : `active`, losange plein, « On » ; `off`, **losange vide, texte pâli, « Off »** ; `learn` et `short`, losange en trace, son prix ; `tier`, cadenas, « Level 9 » ; `locked`, cadenas, « First Longer Copy ». Si `short`, l'action rouge devient « 3 more pages », sans effet.
- **L'action** suit la ligne regardée : « Learn it, 8 pages » ou « Turn it on » en rouge ; **« Turn it off » sur un trait d'encre, pas en rouge**. Deux lignes exclusives : une phrase à gauche de l'action, « Or Pack Call, not both » ; allumer l'une éteint l'autre sous ses yeux.
- **Les arts du ninja** (`dojo-arts`) : cinq natures sur un fil, une seule en couleur, cerclée ; huit arts sur des bouts de lin. Même feuille à droite. Monnaie à part : « ninja pages ».
- **Le geste entre les deux pages** (touche N, ou « Ninja arts ») : les sept parchemins s'enroulent de bas en haut vers leur baguette, de gauche à droite, 30 ms de décalage, 240 ms chacun ; le titre se coupe et se remplace au milieu ; puis le fil se tend, les cinq natures se posent dessus, 40 ms de décalage, et les huit lins tombent en 180 ms. La feuille de droite ne bouge pas, seul son contenu change. 520 ms en tout, on peut repartir en route. Retour : l'inverse. Mouvements réduits : un simple fondu de 120 ms.
- **Sons** : `paper` quand la rangée s'enroule, `brush` au choix d'une ligne, `tie` quand le serveur a appris, un `wood` doux pour allumer ou éteindre.
- **Gestes** : gauche et droite changent de parchemin, haut et bas de ligne, Entrée agit. À l'ouverture d'une feuille, la ligne choisie est la première qu'on peut acheter, sinon la première.
- **Mots courts** : l'effet tient en 44 signes. Le jeu a des phrases plus longues (`Shows`) : le CM écrit la version courte, la longue reste pour plus tard.

## 3. Les écrans autour (à intégrer ensuite)

### Duels classés : `duels`
- **Pourquoi** : dans un dojo, les noms pendent au mur par rang. Gagner, c'est prendre la place de celui du dessus.
- **Remplace** : `Client/DuelBoard`, onglet RANKED. **Ressources** : `cast` (`illustrations/personnages/`) pour la maquette, `Ink.draw` linen, scrap.
- **Mouvement** : la plaque choisie descend de 16 px et sa phrase vient (200 ms). Après une victoire, les deux plaques s'échangent (0,5 s). **Son** : `wood` léger au choix, `paper` à l'échange.
- **Données** : `ladderRows`, `whyLine`, `stakes`, `reward`. **Téléphone** : trois plaques, on glisse. **Dépend de** : rien.

### Joueurs : `joueurs`
- **Statut** : **posé** par le DEV le 27/12 (`Client/DuelPeople`). Écarts dans la boîte INBOX-DEV-JOUEURS-20261227. Pas encore vu dans Studio.
- **Pourquoi** : on reconnaît une tête avant de lire un nom.
- **Remplace** : `Client/LobbyPanel`. **Données** : `render(data)` (nom, état, ami). **Il manque** : la vraie tête de chaque joueur ; `FaceCam` sait la filmer, six au plus à l'écran.
- **États** : libre, en duel, ne veut pas être dérangé (éteints, pas cachés). **Dépend de** : DEV, coût des têtes.

### Classements : `classement`
- **Statut** : **posé** par le DEV le 27/12 (`Client/DuelTables`), avec quatre tableaux de plus que le dessin. Écarts dans la boîte INBOX-DEV-JOUEURS-20261227. Pas encore vu dans Studio.
- **Pourquoi** : trois coups de pinceau de hauteurs différentes font le podium. Sa propre ligne est la seule sur du lin.
- **Remplace** : `Client/Leaderboard`. **Données** : `rows(list,me,most)`. **Mouvement** : les trois traits montent (280 ms, 60 d'écart), les nombres roulent (0,4 s). **Dépend de** : rien.

### Tournoi : `tournoi`
- **Statut** : **posé** par le DEV le 27/12 (`Client/CupInk`, `CupHill`), avec deux états de plus que le dessin (il a gagné, il a perdu). Écarts dans la boîte INBOX-DEV-TOURNOI-20261227. Pas encore vu dans Studio.
- **Pourquoi** : huit au pied de la colline, un seul passe La Porte. Chaque match gagné éclaire un bout de chemin.
- **Remplace** : `Client/CupScreen`. **Envoie** : `CupFight`, `CupSkip`, `CupLeave`. **Ressources** : `Ink.draw` map (La Porte), tracés de `mesures.json`.
- **Mouvement** : le chemin gagné se peint (0,5 s), les autres matchs se règlent dessous. **Téléphone** : la colline est resserrée, les noms sous les têtes. **Données** : `render(data)`. **Connu** : le chemin est un tracé ; dans Roblox, des `Path2D` ou une image par tronçon.

### Inscription au tournoi : `inscription`
- **Statut** : **posé** par le DEV le 27/12 (`Client/EntryInk`, `EntryPack`), sur trois murs : les arbres ont 21 à 24 pièces. Écarts dans la boîte INBOX-DEV-INSCRIPTION-20261227. Pas encore vu dans Studio.
- **Pourquoi** : ce qu'il emporte pend sur le fil, ce qu'il laisse reste dans le noir.
- **Remplace** : `Client/CupEntry`. **Envoie** : `CupStart`. **Données** : `opening`, `spent`, `why`, `toggle`. **Mouvement** : un parchemin pris s'éclaire et la barre de 100 points avance (180 ms) ; trop cher, il recule et la ligne du bas dit pourquoi. **Son** : `paper`, `wood` au refus.

### Marché en Ryō : `marche`
- **Statut** : **posé** par le DEV le 27/12 (`Client/MarketInk`, `MarketWall`, `MarketPoster`), avec un septième mot, « Frames », et plusieurs murs par mot. Écarts dans la boîte INBOX-DEV-MARCHE-20261227. Pas encore vu dans Studio.
- **Pourquoi** : au marché, on colle des affiches. Celle qu'on regarde se décolle du mur, et il porte la tenue dessus.
- **Remplace** : `Client/ShopPanel`, comptoir du marché, et `Wardrobe` pour acheter. **Envoie** : `BuyItem`. **Ressources** : `Ink.draw` linen, `cap/street.jpg` pour la maquette seulement.
- **Mouvement** : l'affiche vient en 180 ms, tourne de 2°, l'ancienne se recolle. **Son** : `paper`. **Téléphone** : une grande affiche et trois petites, on glisse.
- **Dépend de** : ANIMATEUR, les tenues en couches ; DEV, une seule vraie silhouette à la fois (les petites affiches sont des images). **Connu** : ne jamais mélanger Ryō et Robux sur une page.

### Boutique en Robux : `boutique`
- **Statut** : **posée** par le DEV le 27/12 (`Client/ShopInk`, `ShopPurses`, `ShopGoods`), avec les quatre autres mots, qui n'étaient pas dessinés. Écarts dans la boîte INBOX-DEV-BOUTIQUE-20261227. Pas encore vue dans Studio.
- **Remplace** : `ShopPanel`, onglets Robux. **Envoie** : `BuyKit`, `BuyPass`, `BuyRobux`, `RedeemCode`.
- **Pourquoi** : trois bourses de plus en plus lourdes, et à côté ce que jouer rapporte.
- **Il manque** : les prix. « 000 Robux » est volontaire : le prix se lit chez Roblox (`GetProductInfo`), jamais écrit en dur. **Dépend de** : François (les 26 offres), DEV. **Connu** : la fenêtre de paiement est celle de Roblox, on n'imite rien.

### Achat et reçu : `achat`, `achat-fait`
- **Statut** : **posés** par le DEV le 27/12 (`Client/MarketTill`), pour le marché ; la boutique en Robux passe par la fenêtre de Roblox. Écarts dans la même boîte. Pas encore vus dans Studio.
- **Pourquoi** : avant et après, l'un à côté de l'autre. Puis le lin prend l'écran et il essaie ce qu'il a eu.
- **Remplace** : `ShopPanel:confirm`. **Mouvement** : le montant descend en roulant (0,4 s) après la réponse du serveur ; `Win` une fois. **Son** : `tie`. **Rouge** : acheter, puis porter. **Dépend de** : rien.

### Réglages : `reglages`
- **Statut** : **posé** par le DEV le 27/12 (`Client/SettingsInk`). Écarts dans la boîte INBOX-DEV-REGLAGES-20261227. Pas encore vu dans Studio.
- **Pourquoi** : chaque réglage est une corde de cloche, la perle est là où il la laisse. Il écoute.
- **Remplace** : `Client/SettingsPanel`. **Données** : `NinjaVolume`, `NinjaCameraSensitivity`. **Il manque** (DEV) : musique et rue séparées, écran calme ; « ne pas déranger » existe dans `LobbyPanel`. Une ligne sans réglage derrière ne se montre pas.
- **Gestes** : gauche et droite tirent la corde ; au doigt, la perle fait 44 px. **Son** : la cloche au volume choisi. **Connu** : « Tell us about a problem » n'existe que sur la place de test.

### Commandes : `commandes`
- **Statut** : **posé** par le DEV le 27/12 (`Client/ControlsInk`, `ControlsKeys`, `ControlsThumbs`), avec une cinquième ligne par verbe et un mot « Strings » au téléphone. Écarts dans la boîte INBOX-DEV-COMMANDES-20261227. Pas encore vu dans Studio.
- **Remplace** : `Client/ControlsSheet`. **Données** : `Sheet.groups(device)`, `Sheet.combos`. La page suit l'appareil en main. **Pourquoi** : quatre verbes en tête, une touche par ligne, rien d'autre. **Téléphone** : ses propres boutons, pas un clavier. **Dépend de** : rien.

### Chargement : `chargement`
- **Pourquoi** : le pinceau dessine La Porte pendant que le village se construit derrière.
- **Remplace** : `Client/Curtain`. **Mouvement** : l'avancée réelle (`Curtain.ready`) peint le trait sous le nom ; le dessin se découvre par un masque. **Connu** : c'est le premier écran, il doit marcher avant `Ink` : embarquer La Porte et le nom seulement. **Dépend de** : DEV, poids du premier chargement.

### Création du ninja : `creation`
- **Pourquoi** : le garde veut un visage. On choisit des têtes, pas des vignettes.
- **Remplace** : `Client/CreatorPanel`. **Envoie** : `Create`. **Données** : `options`, `defaults`, `random`. **Ressources** : `PageActor`, `FaceCam`. **Mouvement** : il se tourne vers ce qui change (comme `D.REACT`). **Dépend de** : ANIMATEUR, cheveux.

### Dialogue : `dialogue`
- **Pourquoi** : il est là, dans la rue, et ses mots passent sous lui. Pas de portrait dans un cadre.
- **Remplace** : `Client/StoryScene`, `SayBubble` pour les scènes. **Envoie** : `StorySeen`. **Mouvement** : la caméra va à son visage (620 ms), les mots s'écrivent en 25 ms par lettre, un appui les finit, tenir passe tout. **Données** : `S.lines`, `S.speaker`. **Dépend de** : DEV, caméra ; ANIMATEUR, un geste par interlocuteur.

### Choix du modèle, à la porte : `choix-maitre-arrivee`, puis `choix-maitre`
- **Statut** : **posés** par le DEV (`Client/ModelInk`). Écarts et suite (premier duel) dans la boîte INBOX-DEV-CHOIX-20261227. Pas encore vus dans Studio.
- **Pourquoi** : les trois l'attendent dans la rue. Il marche vers celui qu'il aime ; la caméra vient près de lui, il se présente. Pas de carte, pas de portrait encadré. `choix-maitre-leaf` et `choix-maitre-lion` montrent les deux autres.
- **Remplace** : la carte d'un premier modèle dans `Client/HubClient` (`a.kind=="choose"`) et « Choose your inspiration ». **Envoie** : ce que la carte envoie déjà (`a.primary`, `a.second`, `a.third`). **Données** : `Shared/Inspirations` (`title`, `line` coupée à sa première phrase, `with`), `Masters.Starters`.
- **Personnages** : les maîtres du jeu tels quels, dans la rue. Rien à dessiner, rien à changer. Les médaillons sont une vue de leur vraie tête.
- **Construction** : le lin de `TalkInk` pour les mots, la caméra de `TalkLens` (celui qu'on regarde à 27 % de la gauche), les traits de `choix` pour les trois actions.
- **Gestes** : E fait l'action rouge, 2 et 3 les autres ; A et D, stick ou croix passent au suivant ; au doigt, deux flèches de 46 px ; s'éloigner ferme. **Mouvement** : la caméra glisse d'un modèle à l'autre en 480 ms, le lin reste, ses mots changent. Rien ne bloque la marche. **Son** : `brush` au changement, `tie` quand le serveur a répondu.
- **Les cinq autres** : cinq cadenas dans la rangée du haut, sans nom. **Dépend de** : rien. L'image de fond est la proposition de décor de DESIGN : la rue du jeu suffit.

### Choix pressé, le racket : `choix`
- **Statut** : **posé** par le DEV (`Client/RacketInk`). Écarts dans la même boîte. Pas encore vu dans Studio.
- **Pourquoi** : trois traits de pinceau penchés, un trait de feu qui se consume. On lit en une seconde.
- **Remplace** : `Client/RacketPanel`. **Envoie** : `Racket`. **Gestes** : 1, 2, 3 ; carré, rond, triangle. **Mouvement** : le trait se consume vraiment au temps du serveur. **Dépend de** : rien.

### Premier combat : `premier-combat`
- **Pourquoi** : une consigne à la fois, posée sur la chose elle-même, partie dès qu'elle est faite.
- **Remplace** : la leçon de `Client/UI` (`coach…`, `tutorial…`). **Données** : l'étape et ce que le moteur a compté. **Mouvement** : le trait se remplit à chaque réussite. **Dépend de** : DEV, `FightHud` déjà posé.

### Nouvelle et niveau : `nouvelle`, `niveau`
- **Statut** : **posés** par le DEV (`Client/GainInk`). Pas encore vus par DESIGN dans Studio. « Point » et non « page » : accepté.
- **Pourquoi** : trois forces et pas plus. Un petit gain roule dans la bourse ; une nouvelle est un bout de lin près de la carte ; un niveau prend l'écran, avec son chakra.
- **Remplace** : `Client/GainFX` (`showPurse`, `showNews`, `showMoment`). **Ressources** : `Ink.picture("FlareFlame")`, blanche, à teinter par `InkLogic.chakraOf(nature)` ; elle remplace `FlareStorm`, violette pour tous. **Mouvement** : bourse 3 s, nouvelle 6 s, niveau 2,4 s, passable. **Données** : `Shared/Gains`. **Note** : les quêtes du jour ont été retirées (DEC-070) ; l'objectif et les gains tiennent ce rôle.

### Défi reçu : `defi`
- **Statut** : **posé** par le DEV (`Client/InviteInk`). Écarts acceptés. Pas encore vu par DESIGN dans Studio.
- **Remplace** : `LobbyPanel:drawInvite`. **Pourquoi** : une tête, une phrase, deux réponses, un trait qui se consume. **Gestes** : E accepte, X refuse. Jamais au milieu de l'écran. **Dépend de** : rien.

### Annonces : `annonces`
- **Statut** : **posées** par le DEV (`Client/Say`). Écarts acceptés. Pas encore vues par DESIGN dans Studio.
- **Pourquoi** : une seule forme pour tout ce que le village lui dit. La maquette en montre cinq exemples ; **en jeu, une à la fois**.
- **Remplace** : `ChallengeMark` (le message), `LobbyPanel:status`, `ProfileNotice`, les refus d'achat. **Mouvement** : 200 ms pour venir, 4 s, 140 pour partir ; celle qui attend une réponse reste. **Il manque** : une petite file commune (DEV), une fonction `say(signe, phrase, action)`.

### Confirmation, erreur, pas encore : `confirmation`, `erreur`, `verrouille`
- **Pourquoi** : le même grand lé de nuit. Pour confirmer, c'est lui qui hésite ; pour une erreur, la cloche ne sonne pas ; pour ce qui est fermé, on devine la silhouette.
- **Remplace** : les questions et refus d'aujourd'hui, écran par écran. **Règle** : le rouge est la réponse sans perte (« rester »), la perte est écrite avant. Une erreur dit ce qui n'a pas été payé et quoi faire. Une chose fermée dit ce qui l'ouvre et où il en est.
- **Mouvement** : le lé entre en 340 ms ; pas de secousse. **Son** : `wood`. **Il manque** : un seul module `PageAsk` pour les trois (titre, deux lignes, rouge, retour, dessin). **Dépend de** : DEV.
