**DEV, 27/12 : le choix du combattant du DESIGN (`combattants`) est dans le jeu, derrière `UI4`. Tous ses écrans prêts sont posés** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-COMBATTANTS-20261227.
- `Client/PickInk`, tenu par `Client/UI` (`UI:chooses`) avant un duel entre deux joueurs ; `tests/PickInk` (10). Le serveur n'a pas changé : quinze secondes, et il ne prend qu'un combattant qu'on a. Maj + U : 28 écrans, celui-ci d'abord, leur numéro affiché.
- **Aussi dans le jeu public dès la prochaine mise à jour** : une page ouverte (réglages, classements, carte, tournoi) se ferme quand un duel commence ; elle restait par-dessus (`Client/HubClient`, `tests/HubLayout`).
- **Une touche, une page** (écrans du DESIGN) : Roblox fait entendre une touche à tout ce qui écoute, dans un ordre qu'il ne dit pas. Entrée ouvrait le marché depuis le menu et demandait aussitôt s'il achète ; Q passait de son chemin aux duels et le mettait dans la file ; les commandes ouvertes sur une page (Tab), les deux entendaient. Corrigé pour toutes (`PageKit.turned`, `free`, `top`). Trouvé en montant le vrai client et le vrai serveur ensemble, sans Studio, et en pressant chaque touche et chaque bouton : `tests/VillageFlow` (6). Au premier choix, B ou N est « plus tard », et la page revient après les commandes (`tests/FirstSteps`, 6 : la forêt et son bandit, le portail, l'hôte, le premier choix, le premier duel entier, la rue). Dans la forêt, N ne montrait rien mais ouvrait le menu plus tard, tout seul (jeu public aussi).
- La règle du DESIGN pour les touches, partout : Entrée fait le rouge, B ou N revient d'un pas (du duel, du marché, des réglages, de la carte au menu ; des commandes aux réglages ; du menu à la rue).
- L'inscription au tournoi restait par-dessus un duel qui commence (jeu public aussi). Chercher un joueur depuis le menu : le menu ne revient plus par-dessus l'attente. B ou N arrête l'attente, et rien ne s'ouvre plus dessous (jeu public aussi ; cette page n'a pas encore de dessin du DESIGN). B ferme la carte d'un maître (jeu public aussi). Une erreur de l'écran du village se dit une fois dans la console, au lieu de se perdre.
- **Des duels entiers joués sans Studio** (`tests/VillageDuels`, 3 ; à la main, chacun des huit combattants) : la rue, le chemin, un tournoi jusqu'à l'Ōtsutsuki. Réparé, jeu public aussi : la carte comptait ses Ryō depuis la rue (un vêtement « à 940 Ryō » quand il en manquait 700, dès le deuxième duel de suite ; le serveur dit maintenant sa bourse, `progress.purse`) ; elle proposait de rejouer l'Ōtsutsuki déjà battu, et le renvoyait au village sans un mot. Aucune touche ne marchait sur la fin d'un duel ni sur un nouveau rang (Entrée fait le rouge, B ou N rentre ; `UI:endKey`, jeu public aussi). Écrans du DESIGN : son nom s'écrivait « The ōtsutsuki ».
- **Tout le village au doigt, sur un téléphone, sans Studio** (`tests/VillagePhone`, 2) : les premières minutes d'un nouveau joueur, puis chaque page du menu et son retour. Réparé (écrans du DESIGN) : au doigt, on ouvrait le menu et rien ne permettait d'en sortir ; toucher la rue le referme. Chaque bouton est assez grand pour un pouce, aucun n'est couvert. Reste à voir sur un vrai téléphone.
- **Tout le village à la manette, sans Studio** (`tests/VillagePad`, 2 ; François l'essaiera sur une PlayStation) : les premières minutes, puis chaque page. Réparé : une page qui s'en va reprenait la manette à celle qui arrive (des réglages au menu, elle tenait une ligne qui n'était plus là) ; rien de caché ne reste choisi (jeu public aussi : dans la rue, le A suivant pouvait être pour lui et non pour son saut) ; ouvrir le menu dans les deux secondes après un duel lui faisait perdre sa place. La liste des pages pour la manette est sortie de `Client/Main` : `Client/PadPages`. Reste à voir avec une vraie manette.
- **Le jeu public tel qu'il est, écrans du DESIGN éteints** (`tests/VillagePublic`, 3) : ce qui partirait lundi si François garde les anciens écrans. Réparé au passage : au clavier, la boutique, l'arbre et les réglages ne se fermaient qu'à la souris (B ou N maintenant) ; la carte de fin d'un duel répond aussi à Entrée, B et N.
- **Deux vrais joueurs dans le même village, sans Studio** (`tests/VillagePeople`, 6 ; `VillageTravel`, 3 : chacun venait de son serveur, le duel a le sien). Réparé, jeu public aussi sauf mention :
  - **chacun se bat avec son propre corps** (DEC-036), l'avatar et la tenue qu'il a, et son nom est sur sa vie, sur l'affiche et sur la carte de fin. Ce duel datait d'avant : deux joueurs qui se rencontraient se battaient en deux maîtres du village, « The Hard Worker » contre « The Avenger », et aucun ne voyait l'autre. Le corps du maître reste seulement si Roblox n'a pas encore donné l'avatar ; les poids de Lee, seulement s'il les a appris (`Online:own`, `Online:dress` ; `tests/Online`) ;
  - une course sur les toits en cours s'arrête quand il est mis avec quelqu'un (elle continuait sous le choix du combattant, lui immobile) ;
  - quelqu'un le défie pendant qu'il est dans le menu, sur une page, devant quelqu'un qui lui parle ou sur la carte de fin d'un duel : Entrée ou E faisait ce qu'il voulait **et** acceptait le duel. Ces touches sont à la page ; le défi se prend dans la rue, en combat, ou d'un appui dessus ;
  - ce que le village dit par-dessus une page était écrit sur son « Back » et sur les gains d'un duel (écrans du DESIGN) : la ligne se met où rien n'est lu ni pressé (`Client/SayPlace`), à dix tailles de fenêtre et de téléphone ;
  - l'autre est rentré au village : « They left » était un bouton rouge qui ne faisait rien. C'est dit, et Entrée rentre ;
  - **l'autre ferme le jeu en plein duel : celui qui reste ne gagnait que son rang.** Il gagne ce que paie une victoire si une manche était jouée, ou vingt secondes et un coup porté (`Online.fought`) ;
  - chacun défie l'autre : c'est un oui. Un duel qui commence met fin à tout ce que les deux avaient demandé ; « wants to fight you » restait par-dessus leur combat, et l'un lisait que l'autre n'avait pas répondu ;
  - un nouveau, dans la forêt, à la création ou dans son premier duel, ne peut plus être défié depuis la page des joueurs (il en sortait) : « Just arriving » ;
  - deux serveurs : le choix du combattant et les premiers coups passaient pendant que le jeu de l'un chargeait encore ; on attend les deux écrans, 25 s au plus. Le choix prenait les huit pour les siens. Le rideau n'attend plus un village qu'il ne verra pas.
  Reste à voir : deux vrais comptes sur Roblox (NET-001) ; rien ne le remplace.
- **Un duel dans la rue, vu par ceux qui passent** (`Server/Onlookers`, `Client/Onlooker` ; `tests/Onlookers`, 8). L'anneau rouge arrête les promeneurs dehors « pour regarder » (DEC-047), mais seul l'écran des deux qui se battent savait ce qui s'y passe : pour les autres, l'un marchait sans jamais frapper, l'autre glissait, droit comme une planche. Le duel le plus proche (à 80 studs de l'anneau) est maintenant raconté au promeneur, 20 fois par seconde, 3 Ko/s, et son écran le dessine comme celui des deux : coups, techniques, corps à terre. Rien ne prend son écran, sa caméra ni ses touches ; son propre duel passe devant. Les autres duels en vue : debout, en garde (`HubBody.fighters`). Un appareil trop lent y renonce. **Seul dans le jeu, on ne voit aucune différence** : rien ne part quand personne ne passe. Reste à voir : deux clients dans Studio.
- **Plusieurs nouveaux joueurs à la fois** (un clip qui marche en amène d'un coup), jeu public aussi :
  - à la porte, un des trois qui les attendent disparaissait dès que quelqu'un se battait chez lui, et ne revenait plus qu'à sa maison : le serveur l'ôtait du monde pour tous. Chaque écran l'écarte pour lui-même (`HubClient:stepAside`), jamais ceux qu'un nouveau attend ;
  - dans la forêt, chacun a son bandit, mais au même endroit : un seul anneau pour tous, et les corps de l'autre combat au milieu du sien. Chacun a son anneau, et ne voit que son bandit dedans (`Onlooker:clear`) ;
  - « CHALLENGE » sur les autres nouveaux prenait le E de « TALK ». Il n'est là que si les deux ont fini d'arriver (`HubPlayers.mayAsk`) ;
  - ils arrivaient l'un dans l'autre, au même point : chacun est posé à côté (`Hub.beside`). « Reset character » dans la forêt ramène dans la forêt, plus dans la rue de Konoha.
- **Plusieurs joueurs dans le même village**, jeu public aussi (essayés sans Studio, `tests/VillagePeople`, `Rivals`, `Stage`, `Story`, `Shop`) :
  - **chaque joueur avait son stade, deux mille pièces, dans le monde de tous les autres**, alors qu'on ne se bat plus dans un stade quand on se promène : à dix joueurs, le village pesait trois fois son poids sur chaque téléphone. Il n'est fait qu'à la table du tournoi, et s'en va 45 s après le retour dans la rue (`Matches:restStage`) ;
  - un voleur l'arrête, puis l'autre joueur accepte son défi : la page du voleur restait par-dessus le choix des combattants et prenait 1, 2 et 3 ;
  - un duelliste de la rue disparaissait pour tout le monde dès que quelqu'un de trop loin au classement, ou sans kit, appuyait sur lui ou le frappait. Il ne quitte la rue que pour un duel qui a vraiment lieu (`Matches:rivalFight`) ;
  - le deuxième champion, quand l'Ōtsutsuki se bat déjà, revenait dans la rue sans un mot. C'est dit ;
  - seul aussi : un racketteur qui revenait dans la rue à côté de quelqu'un en train de lire une page (la boutique, le vestiaire) ouvrait la sienne par-dessus, et huit secondes après le combat partait tout seul. Il attend qu'on ait fini, le menu compris (`Server/Thugs`, `HubClient:screenName`). Et tant qu'il barre la route, rien de la rue n'ouvre une page : les touches le savaient, pas un doigt (la petite carte, ce qu'on vient de gagner). `tests/VillageRandom` a maintenant des racketteurs ;
  - au téléphone, un mot du menu touché pendant que le menu s'en va ouvrait encore sa page ;
  - **E appuyé deux fois devant quelqu'un, juste après un gain, ouvrait la page des techniques par-dessus le combat qui commençait** : ce qu'il vient de gagner s'en va maintenant avec la rue, et sa touche avec. Les E de la rue (« Talk », le marché) s'éteignent aussi pendant qu'un voleur barre la route ; à la manette, dans le jeu public, A ouvrait la carte du menu par-dessus celui qui lui parle (`PadPages`).
- **Trouvé en chemin, jeu public aussi** : un duel dans la rue lancé juste après l'arrivée, avant que le stade de sa ligne soit prêt (vingt secondes au plus), mettait les deux corps nulle part (`Matches:start`) ; l'ancienne feuille des commandes, ouverte sur la carte de fin, gardait B et N : on ne rentrait plus qu'avec Tab ou la souris.
- **Clavier français** (celui de François) : la carte s'ouvre avec la touche marquée M ; elle attendait la virgule (`Controls.isMap`, dans le jeu public aussi). Les écrans du DESIGN écrivent la lettre imprimée sur la touche : « Q » y désignait la touche A (`Controls.cap` ; `tests/Input`, `tests/DevTour`).

**DEV, 27/12 : la boutique en Robux du DESIGN (`boutique`) est dans le jeu, derrière `UI4`** — TECHNICAL. Vérifiée sans Studio avec le vrai code ; pas encore vue dans Studio, pas l'avis de François. Rien n'est en vente tant que les offres ne sont pas créées (26, chez François). Détail : boîte INBOX-DEV-BOUTIQUE-20261227.
- `Client/ShopInk`, `ShopPurses`, `ShopGoods`, `RobuxPrice`, tenus par `Client/ShopPanel` ; `tests/ShopInk` (12). Le serveur n'a pas changé.

**DEV, 27/12 : le tournoi du DESIGN (`tournoi`) est dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-TOURNOI-20261227.
- `Client/CupInk`, `CupHill`, tenus par `Client/CupScreen` ; `tests/CupInk` (12). `Server/Tournament` : il joue son match sans attendre ceux des autres, et une nouvelle demande, `CupOthers`, les règle une fois le sien gagné. L'ancienne page garde son ordre.

**DEV, 27/12 : l'inscription au tournoi du DESIGN (`inscription`) est dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-INSCRIPTION-20261227.
- `Client/EntryInk`, `EntryPack`, tenus par `Client/CupEntry` ; `Client/InkWidths` ; `tests/EntryInk` (13). Le serveur n'a pas changé : la page demande la même chose (`CupStart`), et tout ce qu'elle laisse prendre, il l'accepte (vérifié pour les huit).

**DEV, 27/12 : les commandes du DESIGN (`commandes`) sont dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-COMMANDES-20261227.
- `Client/ControlsInk`, `ControlsKeys`, `ControlsThumbs`, tenus par `Client/ControlsSheet` ; `tests/ControlsInk` (9). La page suit ce qu'il a en main. Pendant un duel elle prend ses touches (`Input:leave`, `tests/Input`) ; l'ancienne feuille, elle, n'a pas changé.

**DEV, 27/12 : les réglages du DESIGN (`reglages`) sont dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-REGLAGES-20261227.
- `Client/SettingsInk`, tenu par `Client/SettingsPanel` ; `Client/InkBlade` (la lame, commune avec « Qui es-tu ? ») ; `tests/SettingsInk` (11). Les réglages durent la partie, comme avant : rien n'est gardé d'une fois sur l'autre.
- **Aussi dans le jeu public dès la prochaine mise à jour** : le réglage « SOUND » ne changeait presque rien ; il agit maintenant sur tous les sons (`Client/Mixer`, `tests/Soundscape`).

**DEV, 27/12 : le marché en Ryō du DESIGN (`marche`), sa question et son reçu (`achat`, `achat-fait`) sont dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-MARCHE-20261227.
- `Client/MarketInk`, `MarketWall`, `MarketPoster`, `MarketTill`, `Shared/Stall`, tenus par `Client/ShopPanel` ; `tests/Stall` (7), `tests/MarketInk` (22). Le serveur n'a pas changé : la page demande, il vend. La boutique en Robux garde son ancienne carte.
- **Aussi dans le jeu public dès la prochaine mise à jour** : les cadres autour du visage, vendus de 900 à 1 500 Ryō, ne se voyaient nulle part depuis le 21/11 ; ils sont autour du portrait pendant le combat, chez les deux adversaires.

**DEV, 27/12 : les joueurs en ligne (`joueurs`) et les classements (`classement`) du DESIGN sont dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-JOUEURS-20261227.
- `Client/DuelPeople`, `Client/DuelTables`, dans la page des duels ; `tests/DuelPeople` (13), `tests/DuelTables` (13). « The eight » et « Tournament » ouvrent encore l'ancienne page.
- **Aussi dans le jeu public dès la prochaine mise à jour** (serveur) : les tableaux comptent les victoires et la meilleure série ; un duel gagné y est tout de suite ; un tableau qui ne répond pas ne se vide plus. La liste des joueurs dit leur rang et leur série.
- Les tests des pages vont bien plus vite (`tools/ui/gui.luau`).

**DEV, 27/12 : la page des techniques du DESIGN (`dojo-apprise`, `dojo-style`, `dojo-arts`, `dojo`) est dans le jeu, derrière `UI4`** — TECHNICAL. François a validé les maquettes (« Oui ça me va »), pas encore l'écran posé. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio. Détail : boîte INBOX-DEV-DOJO-20261227.
- `Client/DojoInk`, `ScrollInk`, `DojoSheet`, `Shared/Scrolls` : sept parchemins par combattant, une feuille à côté, ses arts du ninja sur la page de derrière. Clavier, manette, téléphone. `tests/Scrolls` (13), `tests/DojoInk` (29). Le serveur n'a pas changé : la page demande, il décide.
- Page des duels : la phrase du rival passe avant son visage, « Challenge » seul quand le nom n'a pas la place.
- **Aussi dans le jeu public dès la prochaine mise à jour** : six phrases de l'arbre donnaient de faux chiffres (chakra du Mirage, vie de quatre combattants, garde de sable) ; elles disent ce que fait le combat, qui n'a pas changé.

**DEV, 27/12, 4 h : le choix du premier modèle à la porte (`choix-maitre`) et le voleur qui barre la route (`choix`) ont les pages du DESIGN, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-CHOIX-20261227.
- `Client/ModelInk` : les trois attendent dans la rue, il s'arrête devant l'un d'eux, la caméra vient, l'autre se présente ; puis son premier duel. `tests/ModelInk`, 15 vérifications.
- `Client/RacketInk` ; `tests/RacketInk`, 11 vérifications. Les trois traits des deux pages : `Client/ChoiceInk`. Le serveur n'a pas changé.
- La forêt dit une chose à la fois (courir, puis bondir) au lieu d'une ligne de touches par-dessus tout.
- **Aussi dans le jeu public dès la prochaine mise à jour** : « LOCK ON HIM » ne s'affiche plus pendant une leçon ; 1, 2, 3 répondent au voleur sans donner un coup en même temps.

**DESIGN, 27/12, 4 h : les six hauts sont recousus sur le corps unique et prêts, sur `work/design-vetements-corps-unique`** — TECHNICAL (banc hors Studio, 82 animations : 64 % de peau visible en moins, cuisses qui traversent divisées par deux). Pas vu dans Studio, pas encore dans la branche commune : attend le oui de François sur les corps. `creation` et `duels` de DEV : conformes sans Studio. `tools/design/tenues/README.md`, `CONTROLE.md` § 6 ter.

**OUTILLEUR, 27/12, 2 h 40 : le relevé des clips est automatique** — TECHNICAL (chiffres lus dans YouTube Studio et par Windsor), pas l'avis de François. `tools/releve/` relève, pour chaque Short de moins de 72 h, les vues YouTube à 30 min, 1 h, 2 h et 24 h, la part qui a continué de regarder, les abonnés gagnés et le total de la chaîne ; côté TikTok, les vues, le temps moyen, la part encore là à 2 s et les vus en entier. Une tâche programmée le relance vers 12 h 36 et 22 h 36 (Paris) et met à jour le doc du projet `claude/releve-clips.md`. Premier relevé : 22 abonnés YouTube (16 la veille) ; « Someone was sleeping in his brother's bed » fait 871 vues à 1 h (record), 64,7 % ont continué de regarder, +5 abonnés.

**DEV, 27/12, 3 h : les lieux de duel suivent de nouveau la carte** — TECHNICAL (mesuré dans la géométrie, sans Studio), pas l'avis de François. Dans le jeu public dès la prochaine mise à jour, pas derrière `UI4`.
- `HospitalRoof` et son maître sont sur la vraie terrasse, `Plaza` au sud du grand arbre (choix de François), `Leaf`, `BackStreet`, `Council`, `AcademyYard`, `GentleFist` dégagés ; l'entraînement, `Sand`, le retour d'un duel et cinq trajets de villageois déplacés ; la leçon du mur ne prend plus un arbre pour un mur.
- `tools/village/konoha_v4_measure.py` mesure, `tests/RoundVillage` (13 vérifications) refuse une carte changée sans mesure. Reste à voir dans Studio : le combat entre les draps, la caméra au carrefour.

**DESIGN, 27/12, 1 h 54 : les trois maquettes du `dojo` sont validées par François** (« Oui ça me va ») — HUMAN_VISUAL_FEEL sur les maquettes seulement ; rien n'est posé dans le jeu. À DEV, après `creation`, `choix-maitre` et `duels`.

**DESIGN, 27/12, 1 h 10 : le `dojo` est complet (technique apprise, style, arts du ninja, geste), et les six derniers écrans de DEV sont conformes** — TECHNICAL (vrai code dessiné sans Studio), pas l'avis de François sur les trois nouvelles maquettes. `docs/design/systeme/ECRANS.md`, `CONTROLE.md` § 6 bis. Reste à DESIGN : recoudre les vêtements de `Client/Cloth` sur le corps unique.

**DESIGN, 27/12, 0 h 50 : François valide la direction du monde (« très bien »), avec moins de lianes, des verts moins clairs et moins d'objets superficiels** — corrections faites et revues, NATIVE_STUDIO, place à part, rien dans le jeu. Le combat du grand carrefour se déplace en (0, -2800), à faire par DEV. La forêt passe à l'ANIMATEUR. Détail : `docs/design/systeme/MONDE.md`.

**DESIGN, 27/12, 1 h : la direction artistique du monde, la forêt transformée à l'essai, les 24 lieux de duel mesurés, le choix du modèle dessiné** — NATIVE_STUDIO (essai dans une place à part, version `01ea1fe0`), pas l'avis de François. Aucun code du jeu modifié, aucune lumière changée. **Deux P0** : `HospitalRoof` est à l'intérieur du nouvel hôpital, `Plaza` a l'arbre du marché entre les combattants. Direction et mesures : `docs/design/systeme/MONDE.md` ; planches : `docs/reports/design-monde-2026-12-27/` ; modèles et places : `tools/design/monde/`. La fluidité de la forêt n'est pas mesurée de façon fiable. Réponse de François : ligne du dessus.

**DEV, 27/12, 2 h : l'écran « Who are you? » du DESIGN, à la porte du village, est dans le jeu, derrière `UI4`** — TECHNICAL. Le premier menu qu'un nouveau joueur voit. Vérifié sans Studio avec le vrai code ; pas encore vu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-CREATION-20261227.
- `Client/CreatorInk` : lui en grand dans ce qu'il essaie, la rue derrière, et des têtes à choisir qui sont la sienne. `tests/CreatorInk`.
- **Aussi dans le jeu public dès la prochaine mise à jour** : la création ne propose plus deux couleurs vendues en Robux que le serveur refusait en silence, ni « Your own hair » en double.
- Les touches dessinées gardent leur couleur sur un grand écran (`Client/InkSkin`, liste `S.OWN`) ; un test refuse une page oubliée.

**DEV, 27/12, 1 h : les défauts vus par DESIGN dans la vraie partie sont corrigés, et sa page des duels classés est dans le jeu, derrière `UI4`** — TECHNICAL. Vérifié sans Studio avec le vrai code ; pas encore revu dans Studio, pas l'avis de François. Détail : boîte INBOX-DEV-CORRECTIONS-20261227.
- **Aussi dans le jeu public dès la prochaine mise à jour** (ce n'est pas derrière `UI4`) : l'adversaire et le joueur restent à leur place pendant qu'on les présente ; la caméra ne passe plus derrière l'autre au début d'un duel serré ni au coup final (`Camera.past`) ; un coup, une esquive ou un saut pressés pendant l'annonce ou après le K.O. ne partent plus pour rien à l'écran (`Presentation.closed`) ; la première image d'un duel a le bon nom.
- **Corrigé dans l'argent** : une victoire classée paie la prime de son rang (DEC-070) ; elle ne l'avait jamais payée (`Ranked.rank` ne la donnait pas).
- **Page des duels** (`Client/DuelPage`, `DuelWall`, `PageCast`) : `tests/DuelPage`, 12 vérifications, 85 fautes volontaires, toutes vues. Les joueurs en ligne et les classements ouvrent encore l'ancienne page.
- **Restes d'avant remplacés** : K.O., la ligne de la forêt, les techniques au village, les bulles de ceux qui parlent (`Client/SpokenInk`).

**DESIGN, 27/12, 0 h 30 : le jeu entier regardé dans une vraie partie, de la forêt au retour au village** — NATIVE_STUDIO (observations), pas l'avis de François. Aucun code du jeu modifié. Version `277f4b1a`, l'IA tenait le personnage en combat. Seize problèmes classés, dont deux P0 (nom faux sur l'affiche, virgules en trop) : `docs/design/systeme/ENVIRONNEMENT.md` ; planches : `docs/reports/design-ecrans-2026-12-25/monde/`. Les sept écrans posés sont vus dans Studio, ordinateur et iPhone simulé. Les huit maîtres : François ne veut pas qu'on y touche. **Pas vérifié** : vrai téléphone, manette, fluidité, le chargement et le dialogue posés ce soir.

**DESIGN, 26/12, 23 h : la phase commune est ouverte par François ; dix écrans posés recontrôlés sans Studio, observations sur le village** — TECHNICAL. Aucun code du jeu modifié. Contrôle : `docs/design/systeme/CONTROLE.md` § 6. Village : `docs/design/systeme/ENVIRONNEMENT.md`, propositions seulement. À faire dans Studio, dimanche après l'ANIMATEUR : `combat`, `combat-impact`, `progression`, `nouvelle`, `niveau`, `annonces`, `defi`.

**DESIGN, 26/12, 22 h 45 : les personnages des écrans sont encrés, la livraison est complète, la branche DESIGN est prête pour la phase commune** — TECHNICAL / NATIVE_STUDIO, pas l'avis de François sur le rendu. Demande de François du 26/12, 21 h 49 (V8 validée, plus de refonte générale). Entrée : `docs/design/systeme/TRANSMISSION.md` ; preuves : `docs/reports/design-ecrans-2026-12-25/v9/README.md`.
- **Dans le jeu, derrière `UI4`** : `Client/InkBody` (contour, lumière, douze images par seconde) sur l'affiche, la victoire, la défaite, le rang et le niveau ; le lieu du combat chaud ou vidé derrière la carte de fin ; pose de défaite refaite.
- **Corrigé** : le corps du joueur absent de l'affiche, deux paires de sourcils au rival, le bras levé qui sortait par la poitrine, les gains du rang dans la nuit sur écran large.
- **Livré** : 158 éléments séparés (`maquettes/elements/`), leur table par écran, `PERSONNAGES.md`, `TRANSMISSION.md`, la flamme à teinter.
- **À refaire** : `combattants` et les dessins du `dojo` reprennent des personnages connus ; il faut huit combattants à nous (décision de François).
- **Pas vérifié** : vrai téléphone, manette, coût sur téléphone, fin d'un vrai duel, les écrans posés ce soir par le DEV dans Studio.

**DESIGN, 26/12, 19 h : V8, la direction V7 est la référence ; tous les écrans dessinés, le dossier d'intégration complet, un contrôle des écrans posés** — TECHNICAL / NATIVE_STUDIO, pas l'avis de François sur les 23 nouveaux écrans. Demande de François du 26/12, 17 h 11. Entrée : `docs/design/systeme/INDEX.md` ; preuves : `docs/reports/design-ecrans-2026-12-25/v8/README.md`.
- **Dans le jeu, derrière `UI4`** : dix auras redessinées avec lui dessus ; sur les pages Aura et Chakra, une toile descend derrière lui et l'effet essayé s'y dessine (`Client/InkAura`, `InkFlare`) ; les gestes se rejouent ; deux réponses par entrée du menu ; plus un `TextSize` sous 13 au téléphone.
- **Corrigé en jouant** : effets invisibles en plein jour, pose gardée sur « NO AURA », rayon caché par ses cheveux, rayons sous la bourse au téléphone, objectif coupé au milieu d'un nom (ce dernier : test seulement).
- **23 écrans nouveaux**, ordinateur et téléphone, avec mesures : duels, tournoi, achats, réglages, chargement, création, dialogues, gains, annonces, confirmations, erreurs, verrouillé. Pas dans le jeu. Prix Robux laissés à 000.
- **`ECRANS.md`** : une fiche par écran. **`CONTROLE.md`** et `tools/design/controle/` : comparer un écran posé à sa maquette, avec ou sans Studio. Premier contrôle, les écrans posés par le DEV (affiche, combat, victoire, défaite) : conformes, deux retouches demandées.
- **Tout se refait depuis le dépôt** : `tools/design/preparer.sh tout`, essayé sur un établi vide.
- **Pas vérifié** : vrai téléphone, vraie manette, sons à l'oreille, force des vraies auras avec les images du jeu, `releve.luau` dans Studio. Figma : quota mensuel épuisé, les maquettes sont en SVG à calques nommés.

**DEV, 26/12, 17 h 50 : l'écran de combat du DESIGN (V7), en ordinateur et en téléphone, derrière `UI4`** — TECHNICAL. Dessiné sans Studio avec le vrai code et posé à côté de ses maquettes ; pas encore vu dans Studio, pas l'avis de François. Éteint dans le jeu public.
- **Repris tel quel** (`Client/FightHud`) : la tête du vrai personnage filmée en direct, un de ses visages dessinés posé dessus selon le moment, la vie en un coup de pinceau, un sceau d'encre par technique qui se remplit par le pied avec les secondes au milieu, l'ultime qui dit pourquoi il ne part pas, la suite de coups en Lame.
- **Au téléphone** (`Client/FightTouch`) : les mêmes boutons qu'avant, avec les mêmes envois et les mêmes règles, à la place de la maquette et en sceaux. Un mot sous chacun pendant une leçon ou le premier combat.
- **Rien des règles n'a changé** : l'écran d'avant continue de décider ce qui se montre, sans se voir ; le nouveau lit ce qu'il décide. F3 passe de l'un à l'autre en plein combat. `Config.UI4Fight=false` garde l'ancien écran de combat si le menu et le village sortent seuls.
- **La maquette est la référence, vérifiée par un test** : `tests/FightHud` (17 PASS) lit `mesures.json` et compare la place, la taille et la couleur de chaque élément du vrai écran, en ordinateur et en téléphone ; huit tailles de fenêtre, six téléphones et tablettes ; les mêmes appuis envoient les mêmes choses qu'avant.
- **`tools/ui` dessine maintenant les images faites en mémoire et les têtes filmées** : `python3 tools/ui/dessine.py combat@1600x900`, `impact@844x390t`.
- **La fin du combat aussi** (`Client/FightEnd`, 18 h 15) : une bande en travers de l'écran, ivoire quand il gagne, nuit quand il perd, le verdict tranché d'un coup, une phrase, ses gains, et lui, son vrai corps, le poing levé ou un genou à terre. Les Ryō roulent, le niveau atteint saute en rouge. Les deux boutons sont ceux d'avant, posés sur les nouveaux dessins : ils envoient la même chose. `tests/FightEnd` (19 PASS) la compare aux quatre maquettes. `python3 tools/ui/dessine.py victoire@1600x900`, `perdu@844x390t`.
- **Et ce sur quoi il s'ouvre** (`Client/FightPoster`, 18 h 30) : l'affiche du duel quand l'autre l'a défié (la nuit de chacun, la lame entre les deux, les deux vrais corps en garde, les noms tranchés), à la place et pour la durée de la carte VS. Avant un autre duel, la caméra continue de montrer la pose d'entrée de chacun : seuls les mots de l'affiche viennent dessus. Puis ROUND 2, qui mène, et BEGIN dans la même écriture. Sous son nom, son rang et ses victoires classées d'affilée (`Ranked.view().run`, nouveau). `tests/FightPoster` (11 PASS). `dessine.py affiche@1600x900`, `entree`, `manche`, `begin`.
- **Le passage de rang** (`Client/RankUp`, `Client/RankPlate`, 18 h 45) : après la carte d'une victoire classée qui fait monter, sa page, une fois. La vieille plaque se fend, la nouvelle est frappée, son nom est tranché, il lève le poing, ce qu'il gagne tombe : la plaque, la bourse du rang la première fois, ce que rapporte une victoire. 2,4 s, « Carry on » répond dès la première image. La plaque est prête pour l'écran de progression (six métaux). `tests/RankUp` (8 PASS). `ND_UI_CAS=rang dessine.py victoire@1600x900`.
- **Son chemin de rang en rang** (`Client/RankPath`, 19 h) : la page sur laquelle s'ouvrent les duels. Son rang tranché, ce qu'il manque pour le suivant et combien de victoires ça fait (les vrais points du jeu), ce qui l'attend là-bas, ses six plaques sur une crête jusqu'à la Porte, sa tête en direct au-dessus de la sienne. Une seule chose à faire : affronter celui qui le suit dans le classement. « Other duels » ouvre la page d'avant, avec ses onglets ; elle s'ouvre seule avant son premier ninja, avant son premier duel, et quand un onglet est demandé (tournoi, classements). `tests/RankPath` (9 PASS) la compare aux deux maquettes, dix fenêtres fois six rangs. `dessine.py chemin@1600x900` (`ND_UI_POINTS`).
- **Ce qu'il gagne en marchant** (`Client/GainInk`, 20 h 45) : la bourse qui roule en haut à gauche, un bout de lin près de la carte quand il peut apprendre, acheter ou changer de rang, et le niveau qui prend l'écran 2,4 s, son vrai corps et son chakra derrière lui. Tout se passe d'un appui (E, la croix à droite, un doigt) et rien n'arrête sa marche. `Client/GainFX` décide toujours de ce qui se dit. `tests/GainInk` (14 PASS) la compare aux quatre maquettes ; 26 fautes volontaires, toutes attrapées. `dessine.py nouvelle@1600x900`, `niveau@844x390t`.
- **Ce que le village lui dit** (`Client/Say`, 21 h 05) : une seule forme, un trait d'encre, un signe, une phrase, au plus une chose à faire ; une à la fois, l'objectif lui laisse sa ligne et revient. Elle remplace le tampon rouge du défi, la pastille brune des refus, la bande noire du salon et l'avis de sauvegarde ; les cris du serveur (« KIT NOT LEARNED ») deviennent des phrases, les noms gardent leurs lettres. En duel, elle est au pied de l'écran et ne couvre ni sceau, ni bouton, ni visage. `tests/Say` (10 PASS) la compare aux deux maquettes ; 44 fautes volontaires, toutes attrapées. `dessine.py annonce@1600x900`.
- **Quelqu'un le défie** (`Client/InviteInk`, 21 h 25) : un bout de lin à gauche, jamais au milieu : la tête de l'autre en direct, une phrase, « Fight » ou « Not now », un trait qui se consume. E ou X, les deux croix de la manette, un doigt. Sur une page ou en duel, le même défi tient en une ligne au pied de l'écran. Avant, à la manette, la touche d'esquive refusait le défi pendant qu'il marchait. `Client/LobbyPanel` décide toujours qui peut défier et ce qu'une réponse envoie. `tests/InviteInk` (7 PASS), 41 fautes volontaires, toutes attrapées. `dessine.py invitation@1600x900`.
- **La page qui demande** (`Client/PageAsk`, 21 h 30) : est-il sûr, le village n'a pas répondu, ce n'est pas encore à lui : le même lé de nuit, un mot tranché, deux lignes, le rouge qui ne coûte rien et l'autre réponse. Elle sert pour quitter le tournoi ; les pages à venir la prendront. `tests/PageAsk` (6 PASS) la compare aux six maquettes, 40 fautes volontaires, toutes attrapées. `dessine.py question@1600x900`. L'habillage des anciennes pages (`InkSkin`) laisse maintenant tous les nouveaux écrans tels qu'ils sont dessinés.
- **Le chargement** (`Client/CurtainInk`, 22 h 05) : le premier écran. La nuit, le nom du jeu tranché, un pinceau qui peint la grande Porte à mesure que le village se construit, le trait rouge sous le nom qui dit où on en est, un conseil vrai toutes les six secondes. `Client/Curtain` décide toujours combien de temps il tient. Au téléphone, le rideau s'arrêtait avant l'encoche et laissait voir la rue des deux côtés : corrigé, avec ou sans les nouveaux écrans. `tests/CurtainInk` (4 PASS) le compare aux deux maquettes, 37 fautes volontaires, toutes attrapées. `dessine.py chargement@1600x900`.
- **Quelqu'un lui parle** (`Client/TalkInk`, `Client/TalkLens`, 22 h 30) : à la porte, l'Ōtsutsuki est là, dans la rue, et ses mots passent sous lui sur un lé de lin déchiré. La caméra vient devant son visage, glisse vers celui qui répond, puis revient derrière le joueur. Les mots s'écrivent, un appui les finit, E tenu passe tout. Un duel qui emporte la rue rend la caméra, et la scène sera redite. `Client/StoryScene` décide toujours quand et ce qui est envoyé. `tests/TalkInk` (9 PASS) le compare aux deux maquettes et joue la caméra dans une rue avec des murs, 65 fautes volontaires, toutes attrapées. `dessine.py dialogue@1600x900`. **À voir dans Studio** : les copies (tenues, visages), la profondeur de champ, la caméra dans les vraies rues.
- **La leçon du premier combat** (`Client/CoachInk`, 23 h) : une consigne à la fois, la touche, une phrase, pourquoi ; le trait se remplit de ce que le serveur compte (`Coach.snapshot` : `got`, `of`), une pierre par chose apprise (`lesson`). Les entraînements des kits passent par le même écran. « I know how to fight » (P, le pavé tactile, un bouton au doigt) : dit une fois, les consignes ne reviennent pas à l'essai suivant. `tests/CoachInk` (19 PASS), 73 fautes volontaires, toutes attrapées. La rangée de la rue (`Client/InkStreet`) prend les mêmes lettres : touches ivoire, phrases en minuscules, le signe d'une technique qui n'a pas encore de dessin.
- **Corrigé pour tout le monde, dans l'ancien écran aussi : au téléphone, le premier combat demandait « Tap GRAB » sans bouton GRAB à l'écran.** Le bouton dont la consigne parle vient maintenant avec elle et reste (`TouchControls`, `FirstMinute.asked`). Et un appui sur « SKIP STEP », qui ne faisait rien dans ce combat, dit qu'il sait se battre.
- **La visite des écrans** (`Client/DevTour`, places de travail seulement) : Maj + U (ou Maj + F3) dans le village les montre l'un après l'autre sur son propre corps, sans se battre ; U (ou F3) remet celui d'avant. Elle a trouvé un vrai défaut, corrigé : après un rang gagné, si un autre duel partait sans « Carry on », la fin du suivant restait vide. `tests/DevTour` (5 PASS).
- **La manche ONE JUTSU LEFT** (LAST-001, `Server/LastJutsu`, `Client/LastLight`) est écrite et éteinte : à une manche partout, une technique chacun, une fois. F6, « Manche : une seule technique », dans une place de travail.
- **Si Roblox refuse de faire une image** (réglage éteint, appareil sans mémoire), tout reste sur les écrans d'avant pour la session : leurs titres et leurs boutons sont des images (`PageKit.draws`, demandé une fois).
- **Essai fait avec l'interrupteur allumé** (`Config.UI4=true`) : les 168 essais passent, sauf celui qui vérifie qu'il est éteint. Le jour du oui : cette ligne, et ce test.
- **Le rappel « TAB, Controls »** a rejoint le même langage (une touche, un mot).
- Les écarts avec la maquette sont écrits au DESIGN (SINCE_LAST_CLAUDE). **À voir dans Studio** : les têtes et leur visage en combat, le coût d'une image, l'écran à la manette, la fin d'un combat (le vrai corps, le flou, le gris), l'affiche (les deux corps habillés à temps, 1,6 s avant), le passage de rang et le son de la plaque, sa tête sur le chemin, le niveau (son corps dans la rue, le flou, ce que coûte le dessin du chakra quand il s'ouvre).

**DEV, 26/12, 17 h : passe commune 6, étape 1, une base saine avant la mise à jour du 28 (DEC-071)** — TECHNICAL. Pas encore vu dans Studio (tournage du CM en cours), pas l'avis de François. Rien n'est LIVE. Plan : document du projet `passe-commune-6-tout-ensemble-2026-12-26`.
- **Le jeu pèse 37,4 Mo au lieu de 48,6**, avec les mêmes gestes à l'écran. `build.py` laisse hors de la place ce que rien n'y lit : 598 clips qu'un fichier plus loin remplace (6,2 Mo), 60 des 64 modèles du village d'avant (4,4 Mo, `RoundVillage.Models` nomme les quatre qui restent), la maquette KK1 (0,6 Mo). Les sources gardent tout. C'est vérifié à chaque construction, puis relu sur les quatre places (`test_build_isolation.py`).
- **Tous les gestes se chargent de nouveau par petits morceaux.** Mes 30 fichiers à lettre du 25 et du 26 (`AuthoredJutsu45b` à `50c`, 5 Mo) échappaient à `Preload` et arrivaient d'un bloc, le défaut F231. Les données des écrans du DESIGN (4 Mo) ne se chargent plus quand ces écrans sont éteints.
- **L'ancien village n'est plus construit pour rien** : 6 019 pièces, dont 5 123 retirées aussitôt ; il en reste 900 (le sol, la forêt, l'horizon ; `Hub.buildRound`). Un modèle du village que Roblox refuse est redemandé jusqu'à ce qu'il vienne : un seul refus privait un serveur de son village pour toute sa vie. En attendant, on se tient sur ses sols. Le rideau du chargement attend le village, 15 s au plus (`NinjaStands`).
- **Le premier combat (N1)** : sur 514 endroits de la forêt où l'on peut croiser le bandit, 96 le mettaient dans un tronc ou derrière, 45 dans des racines ; plus aucun. Le cercle s'écarte des arbres géants (`Forest.setting`, `Forest.circle`). Le joueur s'arrête deux secondes pendant que le bandit tombe devant lui (il courait encore, et le combat partait 80 studs plus loin) ; qui l'a dépassé le trouve devant lui, plus dans son dos. Après le combat, il est là où il était.
- **La porte (N3)** : ce n'était pas l'affichage. Son pied fait 27 studs de rayon ; qui passait à côté entrait dans Konoha sans créer son ninja, avec les mots de la forêt pour toujours. Toute la ligne de la porte compte maintenant (`Forest.arrived`).
- **N5 et N6** : après un combat, le trait d'encre reste sur l'écran jusqu'à ce que son corps soit revenu, 2,5 s au plus (`UI:sweep`) : la forêt restait un instant vide. Les quatre animations d'un autre compte ne sont plus dans la place.
- **Les nouveaux écrans du DESIGN sont allumés dans la place commune** ; F3 montre ceux d'avant, et inversement (`Client/DevPages`). La version publique garde les anciens jusqu'au oui de François.
- **Réglage du jeu public (LIVE_ROBLOX)** : « Activer les API de maillages / images » était éteint. Avec l'accord de François (15 h 53), coché et enregistré, relu après rechargement : page du jeu, Infos sur le jeu, Services API. Sans lui, un jeu publié n'affiche ni les vêtements ni les dessins fabriqués par le code.
- **La V7 du DESIGN est dedans** (menu, carte, vestiaire, panneaux de la rue). F3 refait aussi les panneaux au-dessus des maîtres et la carte ronde, plus grande sur les nouveaux écrans. Son paquet de dessins de techniques (`InkTech`, 167 Ko) n'est chargé que par la page qui les montrera (`Preload.GROUPS`, `own`).
- Tests : RoundVillage 12, District 11, Forest 17, Preload 6, Look 8, Pages 28, isolation 17.
- **À voir dans Studio** : l'arrivée du village derrière le rideau, le premier combat, le menu avec la tenue en couches, F3.

**DESIGN, 26/12, 16 h 30 : V7, les finitions du menu, du village et du vestiaire ; 18 écrans prêts à intégrer** — TECHNICAL / NATIVE_STUDIO, pas l'avis de François. Demande de François du 26/12, 14 h 04. Entrée : `docs/design/systeme/INDEX.md` ; films, preuves et limites : `docs/reports/design-ecrans-2026-12-25/v7/README.md`.
- Dans le jeu, derrière `UI4` : menu aéré à six dessins, grande carte et panneaux de la rue dans le même langage, vestiaire sans chevauchement, version téléphone des bas et des chaussures.
- Corrigé en filmant : le menu poussait le joueur de 2 à 3 studs à chaque ouverture ; corps nu et visage absent un instant pendant les essayages.
- Maquettes avec mesures, à intégrer : combat, techniques, progression, passage de rang, choix du combattant, affiche, victoire, défaite.

**OUTILLEUR, 26/12, 15 h 30 : le contrôle de la semaine, pour la mise à jour du 27 ou du 28/12 (DEC-071)** — TECHNICAL et NATIVE_STUDIO, pas l'avis de François. François, 14 h 50 : « on vise la mise à jour demain ou après-demain, je pense ». Rapport : `docs/reports/semaine/2026-12-26.md`.
- **Version** : `0eb269f6`, release, ouverte dans ma Studio ; suites Luau vertes sur GitHub.
- **Pré-vol : un seul bloquant**, les 26 offres sans ID Roblox (SOON partout) : François crée les produits, ou décide de publier ainsi. `NinjaDuelStreak` retiré par DEC-070 : la référence du pré-vol est mise au 26/12.
- **Revu en jeu** : SHIFT fait courir en duel (F2) ; la bande au sud de la porte est fermée (P1, par rayons) ; le combat du bandit se gagne.
- **Nouveau** : le bandit s'enfonce dans un tronc (N1) ; taches de peau dans le dos de la tunique de base (N2) ; « THE GREAT GATE IS AHEAD » reste après la porte (N3) ; quatre animations Bangla refusées, pas au compte (N6).
- **Reste pour demain matin** : F1 et F7 en duel, le choix de l'inspiration, les robots (à revoir : ils n'ont pas tourné depuis le 27/11), le film de la semaine.

**DEV, 26/12, l'après-midi : les quatre outils tiers essayés dans Studio, et ce qu'ils ont fait trouver (COM-003, PERF-001, NET-002)** — NATIVE_STUDIO (observé par Claude, dans une place à lui, entre 13 h 50 et 14 h 35), puis TECHNICAL. Aucun outil n'entre dans le jeu ; le détail outil par outil est dans `lab/outils-tiers/essais-dev/README.md`.
- **L'éclair et le son d'un coup sont là où il touche.** Ils s'allumaient au ventre, ou derrière le corps, alors que le poing était sur la tête. Le client prend maintenant la main, le pied, le genou ou le front dessinés à cette image, et le corps dessiné de l'autre (`Presentation.SPOT`, `meets`, `spotOf`). Le serveur décide toujours seul du coup.
- **Un coup ne se joue plus deux fois** : la première paume de GENTLEFIST, et le deuxième coup de MIRAGE avec son aiguille (`Presentation.twin`).
- **On n'entend plus un coup avant de le voir arriver.** Au bout d'une ruée, il était dessiné jusqu'à 5 studs trop court quand le coup s'entendait, environ 0,14 s trop tôt. Sur l'image du coup, les deux corps sont mis où le serveur les a (`Presentation.arrive`, `ARRIVE`). Sur 3 020 coups simulés (huit kits, 18 situations, trois lignes) : 180 entendus trop court avant, 39 après, dont 35 donnés par les doubles de LEGION. LEAF qui emmène l'autre au sol : l'autre est au sol quand on entend le sol.
- **On ne s'enfonce plus dans le sol en retombant** : son propre corps continuait sur sa lancée jusqu'à 2,5 studs sous le sol, et un arrêt net dépassait d'un dixième de seconde (`Presentation.smoothRoot`).
- **La place commune allait à la moitié de sa vitesse.** Dans un duel, l'assistant de tournage F4, fermé, prenait 28 % du temps du client ; les villageois et les oiseaux, qu'on ne voit pas de l'arène, 7 % ; les portraits étaient redessinés 13 fois par seconde. Tout cela dort maintenant (`Folk.AWAY`, `Life.AWAY`, `FaceCam.mirror`, `ArenaDuskFX`, `SoloView`, F7). Mesuré avant et après sur le même Mac : 25 images par seconde, puis 39 à 48. F4 n'existe que dans les places de travail : le jeu publié n'était pas concerné par lui.
- **Trois outils pour tous** : `tools/studio/eye/` (un geste entier du vrai jeu sur une seule capture), `tools/studio/profile_by_script.py` (ce que coûte chaque script), `tools/syphodev/net_view.luau` (un combat vu à travers la ligne).
- Tests : `Arrive` 3 (nouveau), GroundBlows 8, CombatFeel 23, FaceCam.
- **Reste à revoir dans Studio** : la plongée, les ruées et les éclairs avec cette version ; les enchaînements en l'air, les jutsu, se relever et les lancers de la nuit ; quatre kits (FLASHSTEP, SAND, COPYCAT, LEGION).

**DEV, 26/12, au petit matin : les gestes des jutsu, les derniers d'un duel (FINI-002, DEC-070)** — TECHNICAL. François, 25/12, 22 h 28 : « après, vois les animes en l'air, tout ce qui peut intervenir dans un duel ». Pas encore revu dans Studio.
- **Avant** : pour presque tous, deux mains occupées devant la poitrine et les pieds cloués, le même dos penché pour un feu et pour un fil ; et le geste arrivait un dixième de seconde après l'effet, parce que le moteur adoucissait chaque raccord.
- **Maintenant** : 23 gestes en trois parties (il prépare, ça part, il revient), aux temps du serveur, tout le corps dedans, et le bras est là quand ça part (`tools/blender/p13_poses.py`, `p13_jutsu.py`, 76 clips, `AuthoredJutsu50` à `50c`). LION : trois petits feux lancés comme des galets, une porte qu'on pousse, un javelot. MIRAGE : un demi-cercle, un rideau qu'on tire, d'une seule main. SAND : une poussière qu'on balaie, un couvercle qu'on presse, un filet qu'on jette, sans bouger les pieds. COPYCAT : la vague soulevée, la main sous le couvercle, la corde d'une cloche. LEGION : les bras qui s'ouvrent, le disque. GENTLEFIST : la paume, les paumes sans s'arrêter, un tour derrière ses avant-bras. LEAF : il se secoue comme avant une course.
- **Ces gestes sont les nôtres** : des gestes de travail et de sport. Aucun ne reprend la pose ou la chorégraphie d'une œuvre ; ne pas en ajouter.
- **Quatre coups qui terminent un jutsu** redessinés aussi (`ChidoriThrust` de LION et de COPYCAT, `Rasengan` de LEGION, `GreatWhirlwind` de LEAF). Les deux premiers et celui de LEAF partaient en 0,04 et 0,06 s : personne ne voyait le bras partir. Ils en prennent 0,12 (`Fighters.<kit>.AttackProfile`).
- **Le moteur** : trois clips marqués `joined` sont un seul mouvement, il n'adoucit plus leurs raccords (`VelmoraMotionEngine`). Un jutsu que l'on garde (la touche tenue) s'arrête sur la préparation et tremble un peu ; il part de là.
- **Se relever, chacun à sa manière** (`tools/blender/p14_poses.py`, `p14_rise.py`, 16 clips, `AuthoredJutsu51`) : avant, les huit se relevaient pareil, à plat sur le dos puis debout quatre images plus tard. LION sur une main, les yeux déjà sur l'autre ; LEAF d'un coup de reins ; FLASHSTEP par une roulade arrière ; MIRAGE s'assied, un genou, debout, la main dans sa robe ; GENTLEFIST en tournant au ras du sol ; SAND les bras croisés, tout droit comme une planche ; COPYCAT sur un coude puis un genou, la main dans la poche ; LEGION à quatre pattes puis d'un bond. Le serveur leur laisse 0,36 s au lieu de 0,24 (`Config.Wake`), intouchables tout du long ; une touche pressée pendant ce temps attend qu'il soit debout.
- **Ce qu'ils lancent part vers l'autre** (`tools/blender/p15_throws.py`, 9 clips, `AuthoredJutsu52`) : la plupart tournaient sur eux-mêmes avec le bras, et l'étoile partait d'une main tendue derrière eux. Chacun a son lancer (LION une pierre à plat, MIRAGE deux doigts, FLASHSTEP sous la main, SAND une poignée de sable les bras croisés, COPYCAT de côté, la main dans la poche, LEGION de tout son dos). Seul le haut du corps lance, les jambes continuent : le moteur tourne la taille de ce qui manque entre les hanches et le lancer (marqueur `aimed`), donc c'est vrai aussi en courant.
- **Équilibre** (`tests/kit_matrix.py`, forces 0,5 et 1,5, 224 manches par kit, trois points d'écart d'un tirage à l'autre) : SAND 63, LEGION 62, COPYCAT 51, FLASHSTEP 47, GENTLEFIST 45, LION 43, MIRAGE 43, LEAF 41. **Mesuré pour la première fois avec les deux combattants verrouillés l'un sur l'autre, comme au début de chaque match** : jusque-là les combats simulés ne l'étaient pas et rien n'y tournait les corps l'un vers l'autre ; les chiffres d'avant ne se comparent qu'entre eux. SAND et LEGION restent trop forts (BAL-002, ouvert) ; entre deux ordinateurs, pas entre deux joueurs.
- **L'ordinateur** : pas plus de quatre lames en dix secondes, d'où qu'elles viennent (certaines n'étaient pas comptées) ; et le jutsu qui porte le moins loin est lancé avant ses poings quand il est enfin assez près (le tour de garde de GENTLEFIST manquait à certaines manches).
- **Ce qui se voit vraiment dans un duel** (`tools/syphodev/clip_census.luau`, trois manches par paire) : debout et marcher 45 % du temps, sauter 18, tourner sur place 13, les coups 14, les réactions 12 dont quatre sur cinq sont celles faites pour le coup reçu.
- Tests : JutsuGestures 6, Rise 3, Throws 4.
- **À faire** : tomber, être projeté et les jutsu des douze autres maîtres sont encore d'avant. L'avis de François en jouant. Rien n'est LIVE.

**DEV, 26/12, fin de nuit : ce que la partie à l'aveugle et le parkour de l'OUTILLEUR ont trouvé côté DEV, corrigé (F1, F2, F5, F7, P1, P2)** — TECHNICAL. Rapports : `docs/reports/parties/2026-12-26.md` et `-parkour.md`. Pas encore revu dans Studio.
- **F1, l'ultime prêt qui ne part pas, sans un mot** : la touche est gardée 0,9 s et l'ultime part au premier moment possible (la fin d'un coup reçu, un poteau contourné, l'atterrissage). Passé ce délai, son parchemin dit pourquoi pendant 1,3 s : « NOT NOW », « TOO FAR », « BLOCKED » ou « LAND FIRST », et la barre reste. Le parchemin s'avance dès l'appui. Une autre action prend sa place, la garde non. L'ordinateur n'attend pas (`Ultimates.press`, `said`, `UI.ultimateScroll`, le bouton du téléphone).
- **F2, SHIFT** : tenu en se déplaçant, il fait courir en duel comme au village ; un appui court, ou un appui sans bouger, verrouille, au relâchement. CTRL court toujours, R3 verrouille à l'appui (`Client/Input`, `Input.TAP`).
- **F5, le niveau 4** : ce que ce niveau ouvre est un kit à gagner (« AT LEVEL 4: WIN THE KITS OF… »), et plus une rencontre avec quelqu'un qu'il vient de battre.
- **F7, la caméra** : un poteau (libre des deux côtés à 1,4 stud) ne la fait plus entrer et sortir ; s'il reste entre elle et lui, elle s'écarte de 0,2 radian. Dans la rue, une maison dans le dos : verrouillée ou à la manette, elle glisse le long de la façade et monte de 3 studs au plus ; à la souris, 8 au plus au lieu de 16. Mesuré sans Studio (`tests/CameraFeel`, 21) : pour le poteau, l'ancienne caméra sautait de 14,4 à 8,2 studs.
- **P1 et P2, sortir du monde** : les deux côtés de la porte sont fermés entre le cercle et la forêt (deux murs invisibles de 48 studs), et le cercle monte à 340 studs, au-dessus de la falaise (`DistrictKit` `edgeRing.wings`, `District.edges`). Un test regarde dans 1 440 directions depuis sept endroits.
- **F6, E lance un duel** : laissé tel quel. L'invite dit « ACCEPT THE CHALLENGE » avec son nom, ou « FIGHT », et l'ordinateur du défi suit l'arbre du joueur (`Matches.challengeLevel`). François veut que ça se batte tout de suite.

**DEV, 26/12, dans la nuit : tout le reste d'un duel dessiné (coups forts, lanceurs, jambes, côté, genou, ruée, prise, projections), sept gestes qui passaient à côté corrigés, un duel 36 fois plus léger sur le réseau, un profil retrouvé en 13 s (FINI-002, BAL-002, NET-002, JOUEUR-004)** — TECHNICAL. François, 25/12, 22 h 28 : « vois les animes en l'air, tout ce qui peut intervenir dans duel » ; 26/12, 2 h 29 : les quatre outils à essayer, « dis à François outil par outil ce que tu en as tiré ».
- **Les coups au sol hors enchaînement** : 74 gestes aux temps du serveur, chacun avec la façon dont il est reçu et gardé (`tools/blender/p12_moves.py`, `p12_poses.py`, `p12_takes.py`, 214 clips, `AuthoredJutsu49` à `49o`). Relus avec les fiches : LION saisit d'une main au col et le tire sur son genou ; LEAF le fait tourner autour de lui ; LEGION le lève au-dessus de sa tête ; SAND ne bouge pas, une main tendue sur le côté, le sable tient l'autre à distance ; GENTLEFIST n'a pas de coup de pied ; COPYCAT garde une main dans la poche.
- **Tenu, l'adversaire suit la projection** (`Taken.<kit>.Throw.Led`, `Motion.led`) : avant, celui qui lançait tournait tout seul pendant que l'autre attendait debout. **Mis à terre**, il est d'abord jeté par le coup, puis pris par le sol, sans se relever entre les deux (`Motion.thrown`, `Brawler.floorHits`).
- **Règles** : ces coups sont armés plus longtemps, comme les autres (`AttackProfile`) ; la prise de SAND porte à 6,4 studs ; le coup fort de MIRAGE fait plier l'autre sur place.
- **Sept gestes dessinés n'atteignaient pas l'autre** : le dernier coup de pied de LION (à 0,9 stud) et son coup de pied sur les mains, le pas de côté de COPYCAT, quatre coups de MIRAGE. Trouvés avec ShapecastHitbox sur 494 coups enregistrés, redessinés, et tenus par un test sans lui (`tests/GroundBlows`).
- **Les outils tiers** : ShapecastHitbox gardé comme contrôle, hors du jeu ; SpringShaker, RbxCameraShaker, BlinkBlox et ProfileStore non ; deux idées reprises et écrites par nous (les deux points suivants). Mesures et façon de les refaire : `lab/outils-tiers/essais-dev/README.md`. Pas encore passés dans Studio.
- **Le réseau d'un duel** (`Shared/Wire`) : le serveur ne redit que ce qui change, et plus du tout les temps qui courent. 5 582 octets par envoi avant, 153 maintenant, soit 164 puis 4,5 Ko/s par joueur (sept matchs entiers, `tests/Wire`, 3 822 envois : le client tient à chaque fois ce que le serveur a pris). Un envoi manqué : le client redemande le tout.
- **Les profils** : un serveur demande à celui qui tient encore le profil de le lâcher (`MessagingService`), et le prend au bout de 12 s s'il ne répond pas. Après un serveur tombé : 87 s d'attente avant, 13 maintenant ; quand l'ancien serveur croit encore que le joueur est là : 86 s, puis 2,3. Le serveur qu'il a quitté ne peut pas le reprendre.
- **Équilibre, refait une seule fois avec tout ce qui précède** (`tests/kit_matrix.py`, forces 0,5 et 1,5, 224 manches par kit) : LEGION 61, SAND 55, COPYCAT 51, LION 48, LEAF 48, GENTLEFIST 45, MIRAGE 45, FLASHSTEP 43. Avant les coups au sol : de 63 à 37. LION seul a été touché : sa marque lui coûtait 9 % de sa vie par manche, elle en brûle 1 par seconde au lieu de 1,4, et ses coups font 7 % de plus (`CombatDamage` 1,28). LEGION reste au-dessus de la cible de 58 : sa vie n'est pas le levier (142 au lieu de 148 : 61 encore). `Rivals.EDGE` suit.
- Tests : GroundBlows 7, Wire 3, ProfileSafety 12, Answers 13.
- **À faire** : l'avis de François en jouant ; un passage dans Studio (deux autres discussions y jouaient toute la nuit) ; l'essai du verrou entre deux vrais serveurs. Rien n'est LIVE.

**DESIGN, 26/12, 5 h : menu, interface du village et vestiaire V6 dans le jeu, derrière `UI4` ; dossier pour la phase commune** — TECHNICAL / NATIVE_STUDIO, pas l'avis de François. Demande de François du 26/12, 2 h 28. Entrée : `docs/design/systeme/INDEX.md` ; preuves et limites : `docs/reports/design-ecrans-2026-12-25/v6/README.md`.
- Dans le jeu : menu « La coupe » avec le personnage vivant, interface du village qui s'efface, étiquette de parole, carte peinte, vestiaire corrigé.
- Maquettes seulement : combat, choix du combattant, affiche, victoire, défaite, dojo, progression.
- HUMAN_VISUAL_FEEL : PENDING. LIVE_ROBLOX : rien de publié, `UI4` éteint.

**DEV, 26/12 après minuit : l'air des huit kits, puis tout revu perso par perso ; un seul plonge, et le sol cogne (FINI-002, DEC-070)** — TECHNICAL. François, 25/12, 22 h 27, sur le film des réponses aux coups : « C top » (sur le film, il n'a pas encore joué avec). 22 h 28 : « vois les animes en l'air, tout ce qui peut intervenir dans duel ». 23 h 43, sur le film de l'air : « il y'a des enchaînements pas logique par rapport aux perso, des enchaînements dans les airs pas cohérent non plus (plusieurs plongeons vers le sol) pour lee ça peut être intéressant mais faut qu'il prenne l'adversaire avec lui et lui fasse cogner […] revoir tt ce que tu as fait ces 4 derniers h et corrigés ce qui n'est pas cohérent avec le perso et dans l'anim elle meme ».
- **Règle nouvelle, un seul plongeon** : au bout d'un enchaînement en l'air, seul LEAF descend, et avec l'autre dans les bras (`MoveGraphs.Leaf.airCarry`, `Brawler.takeHold`, `carried`, `crash`). La prise fait un quart des dégâts, le sol le reste. Les sept autres envoient l'autre au sol, restent en l'air le temps du geste et retombent sur leurs pieds (`Brawler.falls`).
- **LEAF a trois prises** : à la taille, puis les deux basculent ; pour son Lotus, à cheval sur lui, les deux mains au col ; porte ouverte, une main au col et le poing levé, qui tombe avec le sol. Trop blessé pour le Lotus, il n'a plus la force de tenir : un coup de talon, et il reste en haut. On ne s'en dégage pas comme d'une saisie ; la substitution, elle, marche. Marteler le bouton ne le lâche pas.
- **Chaque coup en l'air a son geste et sa réponse**, aux temps du serveur (`tools/blender/p11_air.py`, `p11_poses.py`, 118 clips). Relus avec les fiches des huit (`docs/characters/`) : GENTLEFIST et SAND n'ont ni salto ni coup de pied ; MIRAGE ne tourne pas le dos et ne sort qu'une main ; COPYCAT garde l'autre main dans la poche ; LION fait une ligne à la fois ; FLASHSTEP coupe court et repart ; LEGION dépasse sa cible.
- **Au sol, quatre coups remplacés** : le quatrième de LEAF (un tibia bas, à l'intérieur du genou), le dernier de MIRAGE (la main à plat sur la poitrine, sans tourner le dos), de COPYCAT (la pointe, droit devant), de SAND (les deux mains s'ouvrent, les pieds ne bougent pas).
- **Celui qui tombe** : il restait figé comme le coup l'avait laissé, se redressait une image en touchant le sol, puis se couchait. Il bascule sur le dos, tombe de plus en plus vite, le sol le cogne, il rebondit et reste à plat (`Fall.Back`, `Taken.Floor.*`, `Motion.fall`, `Presentation.dropped`). Enfoncé dans le sol, il en remonte avec un geste à lui ; le coup reçu était rejoué une seconde fois en remontant.
- **Ce qui change dans les règles** : les coups en l'air sont armés plus longtemps, comme au sol, et les deux premiers font 15 % de plus ; un corps tombé de plus de deux studs et demi reste au moins 0,42 s par terre (`Brawler.FLOOR`) ; il se relevait parfois en touchant le sol.
- **Équilibre, ordinateur contre ordinateur** (`tests/kit_matrix.py`, deux forces) : l'air nouveau écarte les huit, de 43-56 à 37-63 (LEGION 63, GENTLEFIST 57, LEAF 44, LION 38, MIRAGE 37). Une retouche des dégâts d'ensemble a été mesurée et retirée : elle rendait le Rasengan de LEGION trop léger (la règle est 18 au moins) et ne changeait rien pour lui (62). L'équilibre se refait une seule fois, avec les coups au sol qui viennent (BAL-002).
- Fichiers : `AuthoredJutsu48` à `48h` ; `Motion.answer`, `heldAnswer`, `holdClip`, `slamTime` ; `Presentation.holds`, `carried`, `back`, `struckAgain`. `fight_rows.luau` a de nouveaux scénarios (`plan:air.slam`, `air.plain`, `air.finisher`, `air.gate`, `air.hurt`, `air.spike`…). Tests : `AirBlows` 7.
- **À faire** : les coups au sol qui ne sont pas dans l'enchaînement (lourds, lanceurs, balayages, genoux, ruée, saisie, projections), écrits et pas encore relus avec les fiches ; l'avis de François en jouant ; un passage dans Studio (NATIVE_STUDIO pas fait : la fenêtre d'une autre discussion était en jeu). Rien n'est LIVE.

**François, 26/12, 1 h 45 (remplacé à 1 h 47, voir plus bas) : les outils de la liste par partie, chaque discussion les prend d'elle-même si c'est important** — HUMAN. Ses mots : « les autres outils, on ne va pas faire tout ça ; note-leur qu'ils le fassent d'eux-mêmes si c'est important ». Aucun outil n'est lancé sur commande. Un outil payant attend son oui ; un module externe dans le jeu passe par le DEV. Liste : doc projet `claude/outilleur-outils-par-partie-2026-12-26.md` ; détail : INBOX-OUTILLEUR-OUTILS-PAR-PARTIE-20261226.

**François, 26/12, 1 h 47 : l'OUTILLEUR installe tous les outils de la liste par partie ; chaque discussion dit à François ce qu'elle en a tiré** — HUMAN. Ses mots : « si, justement, on ne fait que les outils ; mais je veux que tu installes tout, et que chaque discussion me dise ce qu'elle en a tiré ». Cela remplace la règle notée à 1 h 45, que j'avais mal comprise. Installé : cinq modules Luau et BlinkBlox (en archive) dans `lab/outils-tiers/` (hors build, rien de branché), les références dans `docs/tools/REFERENCES.md`, AnimAide dans Blender 5.2.3 (TECHNICAL : elle ne s'active pas, Blender 5 a retiré des fonctions qu'elle utilise). Il faut un clic ou un oui de François pour UI Labs, le plugin Blink, les payants, le pack Sonniss et la bêta des Animation Graphs. Détail : INBOX-OUTILLEUR-OUTILS-PAR-PARTIE-20261226. Contrôles (TECHNICAL) : `tools/check_architecture.py` retrouve les fichiers d'un dossier par un index au lieu de relire tout le dépôt (même sortie, vérifiée sur le dépôt d'avant ; 12 s au lieu de plus de 9 min avec ces sources) ; `tools/check_project_docs.py` ne lit plus les docs d'origine sous `lab/outils-tiers/<outil>/`, dont les liens visent leurs propres sites.

**OUTILLEUR, 26/12, 1 h 40 : où peut aller un joueur dans Konoha, calculé sur la dernière version** — TECHNICAL, avec deux vérifications NATIVE_STUDIO. Rapport : `docs/reports/parties/2026-12-26-parkour.md`, carte `2026-12-26/17-parkour-konoha.png`.
- **La méthode** : une carte des hauteurs mesurée par rayons dans ma Play (un point tous les 6 studs), les murs invisibles reportés pièce par pièce, et les mouvements du code (gravité 140, saut 13,7, double saut 29,3, bond 44,8, bond ciblé, course au mur sur `NinjaWall`).
- **Résultat à l'intérieur du mur invisible** : 100 % des surfaces atteintes avec les mouvements ninja, 60 % à pied seulement, 1 % des hauteurs à pied. Aucun piège, sauf une poche de 3 cases vers (584, −3602).
- **P1, vérifié** : à côté de la porte sud, une bande de `Ground` sort du mur invisible et finit dans le vide à x ≈ ±610. Mon ninja (poussé par `MoveTo`) y est tombé, et le jeu l'a remis à la porte 1,5 s plus tard.
- **P2, calculé** : les falaises du nord (290–299) dépassent le mur invisible (176 de haut, rayon 907). On peut passer par-dessus depuis leur sommet.

**François, 26/12, 1 h 18 : une grosse mise à jour par semaine sur le jeu public, avec ou sans joueurs ; la pub quand le jeu est fini (DEC-071)** — HUMAN. Ses mots sont dans DEC-071. Ce qui reste à fixer avec lui : le jour de la semaine, qui publie, et le mot du CM. Son avis sur la sensation : « pour l'instant j'ai pas encore totalement cette impression mais y a du mieux ».

**OUTILLEUR, 26/12, 1 h 10 : partie à l'aveugle d'un nouveau joueur, de la forêt au troisième duel (skill `roblox-playtest`)** — TECHNICAL / NATIVE_STUDIO, pas l'avis de François. Rapport : `docs/reports/parties/2026-12-26.md`, avec 16 captures.
- **Joué** sur `BUILD 27ffd8bab3eb | RUNTIME 701c54381065`, données neuves, tout à la main dans ma Studio. Trois duels : THE FATED GENIUS gagné, la revanche perdue 0–2, THE PERFECT BROTHER perdu 0–2.
- **Ça marche** : action à ~8 s, conseils au bon moment, clone sur 1, K.O. dans le mur, répliques, ZQSD sur AZERTY, « FIRST WIN OF THE DAY ×3 ».
- **À traiter** :
  - F1 : l'ultime READY refusé sans message (`Server/Ultimates.start`, refus « Busy » ou « Out of range » jamais affichés) ;
  - F2 : SHIFT court au village mais vise en duel ;
  - F3 : bras de l'avatar en blocs ;
  - F4 : l'Ōtsutsuki promet un tournoi par semaine (prévu par DEC-070), mais un nouveau venu ne voit pas où ni quand il a lieu ;
  - F6 : E dans la rue lance un duel contre THE PERFECT BROTHER au niveau 1 ;
  - F7 : caméra bouchée par les murs et les poteaux.
- **Écarté** : « +0 RYŌ » était le compteur qui montait (250 − 180 = 70 « to go »).
- **Prouveur `roblox-map`** : pas lancé. En Edit, la place n'a que le Terrain : le village est construit au lancement. Il faut exporter les pièces pendant une Play et écrire un profil Ninja Duel (gravité 140).
- **Ma fenêtre Studio** (`NinjaDuel-partie.rbxlx`, pid 60623) a refusé de se fermer. Elle reste ouverte en Edit, sans rien d'enregistré.

**OUTILLEUR, 26/12, 0 h 20 : les trois modèles gratuits pris sur le compte de François, chargés par script, meshes toujours refusés (DEC-064)** — TECHNICAL / NATIVE_STUDIO. François, 0 h 08 : « oui tu peux mais pourquoi ».
- **Ce qui est fait** : « Big jungle tree » (13801856348), « Low Poly Tree » (7999757737) et « GenericRoots » (18180239804) sont pris sur le Creator Store. Ils sont gratuits et sont maintenant dans l'inventaire de VNM08080.
- **Mesuré dans une Studio à moi** (`LAB/imports/extraction-vide.rbxlx`, vide, non enregistrée) :
  - `InsertService:LoadAsset` réussit pour les trois (il échouait le 21/12) ;
  - `CreateEditableMeshAsync` refuse toujours leurs meshes : 25 sur 25, 2 sur 2 et 1 sur 1.
  - Les passer dans Blender demande l'export OBJ à la main ou la clé Open Cloud `legacy-asset:manage` (`tools/envoi/README.md`).
- **Fiche du jeu publié, relevée le 26/12** :
  - « Ninja Duel: Prodigy Tournament [BETA] », univers 10774567237, place 77738369296521 ;
  - public, mais pour les 16 ans et plus seulement ;
  - 0 visite, 0 favori, 0 vote depuis le 03/11 ; dernière mise à jour le 04/11.
  - Dans la recherche Roblox, « ninja duel » ne le montre pas dans les 240 premiers résultats. On ne le trouve que par son nom exact.
- **François, 0 h 20** : « en vrai arbres on a les nôtres » : les trois modèles gratuits ne servent pas au jeu.

**DEV, 25/12 dans la nuit : la réponse aux coups des huit kits, reçus, bloqués, esquivés ou manqués (FINI-002, DEC-070)** — TECHNICAL. François, 20 h 30 : « il faudrait le même système, mais pour la réception des coups, quand on bloque, quand on esquive, quand on se déplace, mais surtout pour la réception […] quand on donne un coup, ben, la réponse est adaptée, parce que là, ça fait un décalage ».
- **D'où venait le décalage** : l'écran s'arrêtait et le son partait quand le poing touchait, mais le corps de l'adversaire ne répondait qu'à la nouvelle du serveur. Mesuré sur le code du client : 6 images après le contact avec 90 ms de réseau aller-retour, 10 images avec 160 ms, et 1 image sans réseau. Maintenant : la même image, dans les trois cas (`Presentation.struckBy`, `applyTaken`). Le mot du serveur ne relance pas le geste ; s'il dit que le coup a été bloqué ou esquivé, le geste s'arrête.
- **Reçu** : chacun des 35 coups légers a sa réponse (`Taken.<kit>.<coup>`), sur l'horloge du coup. La tête part du bon côté, le ventre se plie sur le pied, un genou lâche, les bras s'ouvrent. Le corps est à sa place pendant l'arrêt de l'écran, il est projeté quand l'écran repart (il sautait d'un demi-stud en une image), et le coup suivant le trouve encore pris. Le corps du joueur aussi est tenu là où le coup l'a touché ; il glissait pendant l'arrêt.
- **Bloqué** : la garde lit le coup qui arrive et y met les bras une image avant qu'il touche, au point exact où il tombe (`Kept.*`), puis elle est enfoncée et repousse. Une garde parfaite renvoie le coup, et celui qui frappait s'ouvre en arrière ; il se penchait sur l'autre.
- **Esquivé** : la forme de l'esquive suit le coup (`Slip.*`) : dessous pour un coup tournant à la tête, de profil pour un coup droit, en arrière pour un coup qui monte, dehors pour un coup qui tombe, par-dessus pour un coup aux jambes. La direction reste celle du joueur. Les plus acrobates gardent leur roue et leur saut de mains quand cela suffit.
- **Manqué** : quelqu'un qui est debout ou qui marche se penche hors du chemin d'un coup qui passe à moins de deux studs et demi, et tressaille devant celui qui va le toucher.
- **Rien n'a changé dans les règles** : ni temps, ni dégât, ni portée, ni fenêtre de garde. Le serveur dit seulement en plus quel coup a touché (`hitMove`).
- **À savoir** : sur une garde, la suite de l'enchaînement repart au premier coup ; on voit donc surtout les gardes du premier et du dernier coup. Les coups lourds, en l'air, en course, les jutsu et l'arme sortie gardent les réponses partagées.
- Fichiers : `tools/blender/p10_answers.py`, `p10_poses.py`, `p10_film.py` ; clips `AuthoredJutsu47` à `47e` (90 clips) ; `Motion.answer`, `kept`, `repel`, `guardReads`, `slipFor`, `dodgeShape`, `minds`, `sway` (`VelmoraMotionEngine`) ; `Presentation.incoming`, `struckBy`, `applyTaken`, `held`. `tools/syphodev/drawn_fight.luau` rejoue un combat dessiné, sans Studio. Tests : `Answers` 13.
- **À faire** : l'avis de François en jouant, et un passage dans Studio (NATIVE_STUDIO pas fait : les deux fenêtres ouvertes étaient celles d'autres discussions). Rien n'est LIVE.

**DEV, 25/12 dans la soirée : les enchaînements des huit kits, refaits dans Blender pour leur rythme (FINI-002, DEC-070)** — TECHNICAL. François, 18 h 33 : « il faut vraiment que du coup les animations soient un peu améliorées ou revisitées pour s'adapter vraiment à ça, à ce rythme, et que ça se voit, que ce soit vraiment différent […] ça va être plus appliqué, sans repartir de zéro, mais se les adapter ».
- **Pourquoi ça ne se voyait pas** : les clips dataient du rythme d'avant et le moteur les étirait jusqu'au contact, un coup au ralenti. Et la caméra du duel est dans le dos du joueur : son propre corps cache un coup de poing droit.
- **Ce qui est fait** : les 35 coups sont réécrits, chaque enchaînement d'un seul tenant, aux temps exacts du serveur. Le corps s'arme, tient, frappe d'un trait, reste dedans, et cet élan arme le coup suivant. Aucun temps, dégât ni portée n'a changé.

| Kit | Ce qu'on voit |
|---|---|
| Lion | de profil, très droit : le poing avant comme une lance, le direct, la jambe à la verticale sous le menton, puis le genou armé et le coup de pied de côté, le corps couché |
| Leaf | une main dans le dos pendant trois coups : longue fente main ouverte, coup de pied de face, paume basse au ventre ; la main cachée sort, puis coup de pied tournant sauté à la tête |
| Flashstep | la lame en travers, de la hanche au ciel, du ciel au sol, puis le genou sauté |
| Mirage | droit, une main dans la manche : revers, paume, tranchant qui tombe de haut et lui avec, talon en arrière sans un regard |
| GentleFist | les deux bras sur une seule ligne : paume, l'autre paume en passant, paume basse, puis les deux ensemble en grande fente (une seule, plus forte, quand les points sont fermés) |
| Sand | ses pieds ne bougent pas : une main s'ouvre, l'autre balaie, la première soulève ; au dernier, il tape du pied et ouvre les deux bras |
| Copycat | une main dans la poche : paume au visage, tibia bas, lame à plat, puis une main au sol et le pied qui monte |
| Legion | large et brouillon : crochet, marteau d'en haut avec un pied en l'air, coup de pied poussé, coup de tête, les deux pieds |

- **Le coup est à sa place quand il touche** : 0 à 4 degrés par articulation à la première image du contact, sur les 34 coups d'un enchaînement martelé. Avant ces corrections du moteur, le premier coup de Flashstep touchait avec les bras encore à 60 degrés, et le dernier coup de pied de Mirage arrivait cinq images après son contact.
- **Les jambes ne tournent plus sur elles-mêmes** : quand un pied se posait ou se levait, la jambe pivotait de 40 degrés en une image (le moteur la recalculait à sa façon). Elle reste celle du clip.
- **Celui qui est frappé répond** : il bouge dès la première image de l'arrêt (il restait figé dans sa garde), il est encore plié quand le coup suivant arrive, et l'endroit où tombe un coup de pied décide comment il le prend (menton, ventre, jambes).
- **Dans la rue**, on joue l'enchaînement de son kit en entier, et un bouton martelé attend la fin du coup en cours.
- **Mesuré, avant puis maintenant** : écart moyen entre deux kits au contact, 46 puis 63 degrés par articulation ; les deux kits les plus proches, 27 puis 41 ; deux coups de suite d'un même kit, 1 (GentleFist rejouait le même clip) puis 31 au moins.
- Fichiers : `tools/blender/p9_strings.py` et `p9_poses.py` ; clips `AuthoredJutsu46`, `46b`, `46c` ; `Motion.windUp`, `linger`, `shaken`, `legTo`, `FREE_FOOT` (`VelmoraMotionEngine`) ; `Presentation.SNAP` ; `Shared/HubFight.string`. Tests : `Strings` 7, `HubFight` 26.
- **À faire** : l'avis de François en jouant. Rien n'est LIVE.

**DEV, 25/12 au soir : les huit kits ont chacun leur rythme, et l'équilibre est resserré (DEC-070, point 3)** — TECHNICAL. François, 13 h 25 : « J'ai pas pu analyser le rythme, mais je te fais confiance dessus. »
- **Le même principe que THE AVENGER, une cadence par kit** (`Fighters.<kit>.AttackProfile`) : chaque coup se lit, tient jusqu'au suivant, et le dernier, armé plus longtemps, peut se garder. Temps entre les coups, bouton martelé :

| Kit | Entre les coups (s) | Ce qu'on doit sentir |
|---|---|---|
| Flashstep | 0,24 · 0,22 · 0,34 | le plus vif |
| GentleFist | 0,28 · 0,26 · 0,36 | un métronome |
| Lion | 0,28 · 0,28 · 0,38 | la référence |
| Copycat | 0,30 · 0,28 · 0,42 | mesuré, de plus en plus vite |
| Mirage | 0,32 · 0,34 · 0,46 | le plus lent, sans geste perdu |
| Leaf (5 coups) | 0,28 · 0,26 · 0,24 · 0,42 | il accélère, puis il arme |
| Legion (5 coups) | 0,30 · 0,26 · 0,34 · 0,44 | irrégulier, un bagarreur |
| Sand | 0,30 · 0,28 · 0,40 | de loin |

- Avant, un adversaire qui gardait sortait de l'enchaînement après le premier coup, avec les sept kits. Test : CombatFeel, « the eight kits' strings ».
- **Équilibre, ordinateur contre ordinateur** (`tests/kit_matrix.py`, deux forces, 112 manches par kit) : de 77-32 à **58-41**. Le bouclier de Sand revient moins vite, GentleFist frappe plus fort et tient mieux. Les cotes des rivaux suivent (`Rivals.EDGE`).
- **Durée** : le premier combat d'un débutant dure 26 à 68 s selon le kit (milieu de trois essais, `FirstCombat`). François vise 30 à 40 s : Legion et Sand restent un peu longs.
- **Trouvé en route** : quand on s'arrêtait après le troisième coup, la jambe revenait à la garde en une image (42 degrés). Elle y va en quatre (`VelmoraMotionEngine`, pour tous les kits).
- La comparaison par la touche K est retirée.
- **À faire** : l'avis de François kit par kit, puis les gestes eux-mêmes (ANIMATEUR). Rien n'est LIVE.

**DEV, 25/12 : le grand saut, les figures, un combat d'un coup de poing, les saccades, le rythme qui se voit (JOUEUR-007, HUB-002, DEC-070)** — TECHNICAL, puis NATIVE_STUDIO dans ma fenêtre (`LAB/robots/NinjaDuel-v2j`, jamais enregistrée). François y a joué à 13 h 28 ; ce qu'il en a dit est dans les points ci-dessous, le reste est à juger par lui.
- **Le grand saut** (`Client/HubLeap`, `LeapFX`) : Espace tenu en courant, il se charge, lâché il part ; un appui bref reste un saut. Vu : de 70 studs jusqu'à un toit haut de 26 à 30.
- **Les saltos, refaits dans Blender d'après de vrais acrobates** (`tools/blender/p8_flips.py`, `cmu_body.py`, `Client/HubFlips`, `AuthoredJutsu45` et `45b`). François, 15 h 18 : « de vrais animes ninja retravaillé dans blender ». Film envoyé à 16 h 03, avant de les mettre dans le jeu ; son avis est attendu.
  - Douze figures et celle du mur : salto avant, arrière, de côté, tendu, double ; roue en l'air, papillon, vrille, tornade, ciseaux, plongeon, bond. Jamais une des deux dernières.
  - Le choix suit sa vitesse, son virage, la hauteur et ce qu'il y a dessous (`Move.airTime`). Le saut est mesuré au départ, pour que la figure s'ouvre au moment du sol.
  - Quatre façons de retomber : une main au sol, glissade de côté, accroupi, et une roulade s'il court. Un coup, une garde ou un nouveau saut coupe la réception.
  - Vu en jeu aux vraies touches (NATIVE_STUDIO) : une quinzaine de sauts, saut double, grand saut, sur place, en courant, de côté. Images : `docs/reports/dev-saltos-2026-12-25/`. Le corps penche aussi dans les virages et les genoux plient.
- **Un coup de poing lance le combat** (`Server/HubFight.open`, `defend`, `Matches.struckDare`, `masterStruck`) : un rival de la rue ou un maître. Deux secondes d'entrée au lieu de quatre, et le coup compte. Un passant recule et s'enfuit ; au troisième coup, un rival vient le défendre. Vu : un rival frappé en courant, un passant défendu, un maître frappé (« You want a lesson? Fine. »).
- **On ne traverse plus les gens** (`Client/HubSolid`), sauf les passants, qui s'écartent. Vu : il s'arrête contre un maître à 1,7 stud, puis glisse autour. (Le premier essai le laissait passer : la liste relue deux fois par seconde retirait le poteau sous ses mains.)
- **« Les attaques 1, 2, 3, 4 ne marchent pas toutes, ni les C »** : 2 et 3 n'étaient pas apprises et rien ne le disait (un cadenas, et ce qui l'ouvre) ; Y était refusé trop loin (il fonce maintenant) ; C seul n'ouvrait qu'une liste par-dessus les cartes (les cartes se retournent). **Une seule règle partout** : la rue laissait partir les quatre techniques, même celles que le combat garde fermées. Le serveur écrit ce qui est fermé (`Hub.shut`, `NinjaShut`), les pastilles de la rue portent le même cadenas, et le poteau d'entraînement demande les techniques qu'on a. Vu : 2 fermée, apprise, puis lancée.
- **Les saccades, mesurées au profileur** : le premier combat d'une partie faisait six images lentes de suite (95, 85, 59, 49, 48, 51 ms), il en fait deux (50 et 42) ; toutes les deux secondes, pendant trois minutes, 30 à 60 ms perdues à relire tout le village pour rien ; la caméra du combat et la vue des cibles relisaient tout à chaque image. Les menus s'ouvrent sans image lente, sauf le marché (59 ms).
- **« Je ne vois pas du tout la différence »** entre les deux rythmes : mesuré, il avait raison. Les trois premiers coups pesaient pareil, la caméra bougeait de moins d'un demi-degré, et le dernier coup, deviné par l'écran, était joué comme un petit coup (son, caméra, temps d'arrêt). Maintenant la série monte (`Presentation.STEPS`, `Camera.BEATS`) et le dernier coup porte : aux vrais clics, la focale serre de 2,6 puis 2,3 degrés, recule, puis serre de 8 au dernier. Un coup que le serveur annonce avant l'écran n'est plus joué deux fois. François, 13 h 25 : « je te fais confiance dessus ». Le nouveau rythme est donc gardé, et la comparaison (touche K) est retirée.
- **La course automatique** de 40 trajets aux vraies touches : deux arrêts, tous les deux sous les toits du bâtiment rouge. On peut s'approcher de tous les maîtres, rivaux et activités, de tous les côtés.
- **Trouvé en route, de ma faute** : le cadenas posé ce midi arrêtait l'affichage du combat en plein milieu (`Players` jamais déclaré). Corrigé, et un test relit tous les scripts (`tests/Globals.spec.luau`).
- **À faire** : la manette et le téléphone, deux joueurs. Rien n'est LIVE.

**DEV, 24/12, 3 h : THE AVENGER a un nouveau rythme (DEC-070, points 3 et 4)** — TECHNICAL, puis NATIVE_STUDIO dans ma fenêtre (`LAB/robots/NinjaDuel-v2i`, jamais enregistrée). François, 25/12 : « je te fais confiance dessus ». La comparaison en jeu (touche K) est retirée.
- **Trouvé en mesurant** : bouton martelé, ses quatre coups tombaient à 0,08 – 0,27 – 0,43 – 0,65 s (les huit kits sont pareils). Les départs étaient joués jusqu'à deux fois trop vite, la fin du geste ne se voyait jamais, et qui tenait sa garde sortait de l'enchaînement après le premier coup : l'enchaînement ne marchait que contre un corps immobile.
- **Maintenant** (`Fighters.Lion.AttackProfile`) : 0,10 – 0,38 – 0,66 – 1,04 s ; chaque coup tient le corps jusqu'au suivant (`stun`, nouveau réglage par kit, `Brawler.start`), frappe 20 à 25 % plus fort, et seul le dernier, armé plus longtemps, se garde encore. Tests : CombatFeel 20.
- **Pas fait** : les sept autres kits (sur ce modèle, une fois qu'il aura dit oui), l'ordinateur qui finit rarement ses enchaînements (`AI`, BreakOff1 et BreakOff2), les gestes eux-mêmes (ANIMATEUR).
- **Aussi** : les trois points du CM (« FIRE VS WATER. »), réponse dans [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-FINI2-20261224). Rien n'est LIVE.

**DEV, 24/12 nuit : le classé se joue seul, un tournoi par semaine, plus d'histoire ni de quêtes, la manette (DEC-070, RANK-001)** — TECHNICAL, puis NATIVE_STUDIO dans ma fenêtre (`LAB/robots/NinjaDuel-v2i`, jamais enregistrée). François y a joué lui-même vers 1 h 40 et 2 h (POGO battu 2-0, un duel perdu 0-2 contre THE YELLOW FLASH, les toits, l'eau ; son duel contre ONIGIRI KEN a été coupé et donné gagné par mon outil, sa cote de 1 026 vient de là) ; son avis reste à venir.
- **Vu dans Studio** : un rival dans la rue avec son nom et sa cote, sa réplique, la carte VS, le duel, la carte de fin (« ACADEMY 1026 #27 +26, YOU PASSED ONIGIRI KEN », le bouton NEXT), la page RANKED avec les deux corps en garde, la page TOURNAMENT, un voleur retrouvé.
- **Trouvé en regardant, corrigé** : un rival à deux bouches et à tête blanche (dans la page, dans la rue, sur ses clones : `Shared/Face.onSkin`) ; ses vêtements tordus une seconde après (`OutfitDress.bends` : pas de manches souples sur un corps immobile) ; raide comme un poteau sur la page (`DuelBoard.rivalGuard`) ; un maître venu défier à la place même d'un rival (`SoloPlay.standing` : une personne par lieu, voleurs compris) ; des noms l'un sur l'autre (`RivalTags.spread`) ; une bulle qui remplissait l'écran (`SayBubble.NEAR`) ; « YOUR FIRST DUEL » annoncé au retour de ce duel (`InkLogic.stale`) ; un panneau lu à travers la carte ronde.
- **Le poids d'un kit seul, mesuré** (`tests/KitMatrix.sim.luau`, BAL-002) : Sand gagne 78 manches sur 100, Lion 33. Retiré de la force des rivaux et des adversaires du tournoi (`Shared/Rivals.EDGE`).
- **L'échelle** (`Shared/Rivals`, `Server/Rivals`, `Progression.rivalDuel`) : 32 rivaux joués par l'ordinateur, quatre par maître, cote de 820 à 2 080 ; un duel contre l'un d'eux fait bouger les deux cotes (`ProfileSchema.rivalResult`), et ce qu'on leur prend tient jusqu'au tournoi suivant. Il peut appeler les quatre au-dessus de lui et les trois en dessous ; celui qui l'a battu reste son prochain.
- **Leur force** (`AI.between`, `Rivals.strength`) : 0 à 4, mesurée en combats simulés, même kit des deux côtés. 1 (EASY) à une cote de 1 250, 2 (NORMAL) à 1 650, 3 (HARD) à 1 970. Leur arbre se remplit avec leur cote.
- **HARD corrigé** : il gagnait 47 % de ses manches contre NORMAL ; 83 % maintenant (il voit plus tôt et lance plus de jutsu). `master` garde les anciens réglages pour les duels des maîtres. Le tournoi suit le rang du joueur (`Matches.cupStrength`), jamais plus facile qu'avant.
- **Ce que ça paie** (`Shared/Shop.Ryo`, `Shared/Ranked.Ranks`) : une victoire 60 Ryō (elle en payait 50), plus la part du rang battu (10 à 120) ; un rang atteint pour la première fois, 200 à 3 000 ; l'hôte battu, 600 par semaine. Les quêtes du jour payaient jusqu'à 300.
- **Le tournoi** (`Shared/Story`) : la semaine va d'un dimanche 21 h au suivant ; un titre à prendre, puis l'hôte. L'ancien enregistrement d'un profil reste lisible ; un tableau gagné avant garde son hôte.
- **La page DUELS** : RANKED (elle s'ouvre dessus), THE 8, PLAYERS, TOURNAMENT, TABLES. **Carte de fin** : le rang d'abord, puis les gains ; le premier bouton est le rival suivant, ou la revanche.
- **Dans les rues** (`SoloPlay.rivalsStep`, `Client/RivalTags`) : jusqu'à trois rivaux près de lui, son prochain d'abord ; emblème et nom de loin, réplique de près, un point sur la carte ronde.
- **Manette** (`Client/PadFocus.page`, `Client/HubFightClient.padAct`) : corrigé, six pages s'ouvraient sans bouton choisi ; au village, △ frappait et ouvrait la boutique, R1 ouvrait les duels, il n'y avait pas de jutsu. **Jamais essayé avec une vraie manette.**
- **Pas vu dans Studio** : un tournoi joué jusqu'à l'Ōtsutsuki, un voleur qui tombe sur un marcheur en mouvement, la page sur téléphone avec les corps.
- Rien n'est LIVE.

**DEV, 23/12 : une partie complète jouée, les défauts du DEV corrigés, tous les écrans revus, le jeu posé dans le village v3** — TECHNICAL, puis NATIVE_STUDIO sur ordinateur et sur un iPhone 14 simulé (mes places `LAB/robots/NinjaDuel-partie4` à `-v2i`, jamais enregistrées ; observations de Claude, pas l'avis de François). Détail : [rapport](../reports/parties/2026-12-23.md).
- **Vu dans Studio** : la création, l'arrivée, les huit maîtres et les 24 lieux de combat du village v3 (pieds au sol), un duel complet sur le lac, la carte de fin, vingt écrans du menu, les gains (Ryō, XP, LEVEL, cartes, points), l'examen nommé. 60 images par seconde ; console sans erreur du jeu.
- **Trouvé et corrigé le soir en regardant** : l'eau du village à 3,7 studs au-dessus des berges (`District.lowerWater`) ; la taille des textes qui ne suivait pas leur page (`Client/TextFit`, `UITextSizeConstraint` compte après `UIScale`) ; onze autres, dans le rapport.
- **Au téléphone** (iPhone 14 simulé, 843 × 388, encoche de 47 px) : vus, la création, une scène, le village, le menu, un duel entier, la carte de niveau, les huit ultimes, un tournoi jusqu'à CHAMPION, la finale gagnée. Corrigé : les visages du combat à leur place et éclairés (`Client/FaceCam`), voiles et bandes jusqu'aux bords de l'écran (`Client/Glass`), le personnage de la création de face, une taille de mot par famille de boutons, la dernière ligne de la carte de fin, le plan du dernier coup, les plans des ultimes (`Shared/UltimateScripts`).
- **Sauvegarde** (`Server/ProfileRepository`) : un verrou expiré que personne n'a pris est repris, avec tout ce que le joueur a gagné depuis. Avant, un serveur gelé ou un DataStore en panne plus de 120 s rendait l'ancien profil. La règle « un seul serveur écrit » tient à l'écriture elle-même (nom et révision). Tests Profiles 14, ProfileSafety 11.
- **Course des toits** (`Shared/Solo.raceStep`, `inRing`) : courue en entier dans Studio par un outil. Une course honnête était refusée dès que la place du coureur arrivait avec 0,3 s de retard ; ce retard est accepté (`Race.late`), un anneau traversé pendant ce temps compte, la vitesse moyenne permise est la même. La carte de fin a le haut de l'écran pour elle (`HubClient.soloOn`) et la couleur de sa médaille. Ce que la course et les cibles paient arrive aussitôt sur la page (`SoloPlay:ended` → `Matches:kitsLoaded`) : le niveau gagné se dit après la carte, plus au combat suivant. Tests Solo 12.
- **Entraînement au village** : les 26 exercices réussis à la suite dans Studio par `TutorialBot`, le mur compris (13 lieux sur 24 en ont un dans leur cercle). **Toit de l'hôpital** : un duel joué, personne ne passe à travers.
- **Passants** (`Client/KonohaFolkFX`, `Folk.comeOut`) : ils attendent sous le village et n'entrent dans la rue qu'habillés. Vu dans Studio, 53 sur 53, aucun nu.
- **Arbres gris, vu et pas expliqué** : dans ma fenêtre Studio, `feuillage_sombre` (161 houppiers sur 483) est devenu gris vers minuit, vert une demi-heure plus tôt. L'image est bonne (elle s'affiche en `TextureID` sur le même arbre), c'est la `SurfaceAppearance` que Studio ne compose plus. Une `Part.Color` dessous ne se voit pas. Rien n'est changé dans le jeu.
- **Pas vu dans Studio** : la course jouée avec de vraies touches de bout en bout. Le son n'a pas été écouté (les 34 sons se chargent).
- **Contrôle de lecture** : 38 écrans, aucun mot trop petit, trop pâle, coupé, chevauché ou recouvert à 1920 × 1080, 1292 × 860 et 749 × 388.
- Rien n'est LIVE.

**OUTILLEUR, 21/12 minuit : un modèle gratuit ne s'importe pas parce qu'il n'est pas au compte ; la chaîne Studio → Blender** — TECHNICAL. `InsertService:LoadAsset` et `AssetService:CreateEditableMeshAsync` refusent ce qui n'appartient pas au compte (ou ne lui est pas partagé).
- `tools/envoi/extraire_studio.luau` et `vers_blender.py` sortent un modèle de Studio vers un `.blend`. Vérifié sur la veste SetSeriesHero (au compte) et les 160 Parts de « Big jungle tree » ; ses 25 meshes restent refusés.
- Tests : VersBlender 7.

**OUTILLEUR, 21/12 nuit : les arbres gratuits à côté d'un géant, les vues « avant » des trois lieux de DEC-064** — TECHNICAL puis NATIVE_STUDIO. Studio à soi, au second plan (`LAB/robots/NinjaDuel-planches.rbxlx`, build 3885436, jamais enregistrée). Observations de Claude, pas l'avis de François.
- **Le jeu ne charge pas un modèle gratuit d'un autre créateur** : `InsertService:LoadAsset` (`Server/District.import`) répond « Requester does not have permission for Asset » pour les trois candidats, en Play comme en Édition. `game:GetObjects` (Studio) les prend.
- **La planche des modèles importés** (`tools/quartiers/planche_imports.luau`, `docs/reports/quartiers/imports_geant6_2026-12-21.jpg`) :
  - « Big jungle tree » mis sur un géant : son tronc disparaît dans l'octogone, ses racines couvrent le bas des faces, ses lianes pendent au palier ;
  - « GenericRoots » n'a pas de texture.
- **La vigie au sommet d'un géant est enfermée dans ses feuilles** (capture dans `docs/reports/quartiers/constats-2026-12-21/`).
- **Les vues « avant »** de la grande porte, du toit de l'hôpital et de l'académie : 4 angles figés chacun, dont un depuis la forêt et un depuis un toit voisin.
  - L'hôpital et l'académie existent déjà en bâtiments générés (`Hospital`, `Archive`), enfermés entre des immeubles, invisibles depuis l'avenue.
- Tests : PlancheImports 5, PlancheQuartier 8.

**OUTILLEUR, 21/12 nuit : l'envoi en série (DEC-062) et la planche des combinaisons (DEC-063)** — TECHNICAL puis NATIVE_STUDIO. Essais dans une Studio à soi, au second plan (`LAB/robots/NinjaDuel-planches.rbxlx`, commit efec9cb, jamais enregistrée). Observations de Claude, pas l'avis de François.
- **L'envoi en série** (`tools/envoi/README.md`) : un dossier de FBX ou de `.rbxm` → le plan, le contrôle des `.rbxm`, les appels `open_cloud_invoke`, l'Accessory faite dans Studio (`envoi_studio.luau`), le registre (`tools/envoi/registre.json`), puis les numéros dans `LayeredWear` / `DistrictKit` et les appels de la planche.
- **L'étape de Studio**, vérifiée sur SetSeriesHero v1 sans aucun envoi : elle refait les deux Accessory de l'ANIMATEUR à l'identique (attache, Handle, type, ordre, cages). Le premier lot réel reste à faire (vague 1).
- **La planche des combinaisons** : plusieurs articles à la fois (`board({items=…})`), les couches listées sous le titre, une vue de dos. Première planche : `docs/reports/tenues/combinaison_SetSeriesHero_catalogue_dessous_2026-12-21.jpg`. La manche et le col d'une veste de dessous plus longue sortent sous celle de dessus, sur les 6 corps.
- Tests : Envoi 15, PlancheSuperposee 9.

**OUTILLEUR, 20/12 nuit : les deux planches de DEC-061 (INBOX-DEV-TENUES-KIT-20261220)** — TECHNICAL puis NATIVE_STUDIO. Essais faits dans une Studio à soi, au second plan (`LAB/robots/NinjaDuel-planches.rbxlx`, construite au commit 658a353, jamais enregistrée). Observations de Claude, pas l'avis de François.
- **La planche d'une tenue superposée** (`tools/tenues/README.md`) : six corps de duel (bloc R15, Rthro Big Bill, Femme, Garçon Roblox, Korblox, François), de face, de profil et dans `Lion.LionKick` à 0,167 s, de près (objectif 30°), au soleil de midi de F7. Les vêtements sont posés comme le jeu le fait (`Garment.build`, `Humanoid:AddAccessory`), sans les anciennes pièces. Un corps sans tous ses vêtements est retiré.
- **Première planche**, la veste 7192549218 et le pantalon 9120251003 du catalogue : `docs/reports/tenues/planche_catalogue_veste_pantalon_2026-12-20.jpg`. Les six corps portent les deux vêtements (15 `WrapTarget` chacun). Sur Korblox, le pantalon se déforme (un pan au genou, une jambe en fuseau de profil).
- **La planche d'un quartier** (`tools/quartiers/README.md`) : cinq angles figés par quartier (trois au sol, deux depuis les toits), en coordonnées du monde, la lumière du jeu. Planches « avant » : `docs/reports/quartiers/BackAlley_2026-12-20.jpg` et `Ichiraku_2026-12-20.jpg` ; leurs captures sont gardées pour l'après.
- **Deux pièges de Studio** pour toute caméra posée par un outil : la caméra du jeu remet sa vue à chaque image (reprendre la sienne en dernier), et Studio ne dessine en détail qu'autour du `Focus` de la caméra (il faut le déplacer avec elle).
- Tests : PlancheSuperposee 7, PlancheQuartier 6, Robots 7, Preflight 7.

**DEV, 20/12 soir : DEC-061, les tenues en vêtements superposés et le décor en kit (TENUE-001, KONOHA-002)** — TECHNICAL puis NATIVE_STUDIO (essai à chaud dans NinjaDuel.rbxlx en Play, Studio libéré par François à 21 h 41).
- Le jeu sait porter un vêtement superposé : `Shared/LayeredWear` (données, vide), `Server/Garment` (chargement une fois, `InsertService:LoadAsset`), `Outfit.wear` (pose par `Humanoid:AddAccessory`, anciennes pièces gardées pour le reste ; le client ne pose plus de modèle rigide par-dessus).
- Le jeu sait bâtir un quartier depuis un kit : `Shared/DistrictKit` (données, vide), `Server/District` (pièces depuis leur mesh, collision par le mesh, murs à courir et cassables selon le kit, maisons générées retirées dans la zone, construit seulement si `enabled`).
- Essai Studio, observé par Claude : la veste et le pantalon superposés du catalogue Roblox, posés sur le corps de duel recalé (`World.RIG`), suivent la garde et la mise au sol (15 `WrapTarget`, tenue par `RigidConstraint`).
- Limite trouvée : un script ne peut pas régler les cages d'un `WrapLayer` (PluginOrOpenCloud). Un vêtement arrive donc entier, `Accessory` du Fitting Tool envoyé comme Model.
- Tests : Garment 4, District 4.

**OUTILLEUR, 18/12 nuit : la capture verticale native dans F4, l'horloge de la scène dans le manifeste, NDReplay sur les corps visibles (INBOX-CM-PILOTE-RUELLE-20261218)** — NATIVE_STUDIO. Essais faits dans une copie FILM de la branche de travail (`LAB/robots/NinjaDuel-capture-native.rbxlx`, Studio au second plan). Observations de Claude, pas l'avis de François. Mesures : `tools/capture/mesures/2026-12-18_q-native-2/`.
- **F4** : avec le simulateur à 540 × 960, F4 voit l'écran en portrait (539 × 959) et prend tout l'écran pour la bande. La liste de contrôle affiche « Vertical natif ».
- **Horloges de la prise** : à REC et à STOP, F4 garde trois horloges (os, temps du jeu, heure murale). Image par image, il garde aussi le temps du jeu et celui de la scène (`NDSceneT0`, sinon le `NDCamT0` du CM). `Report:Invoke("clock")` les donne.
- **Le manifeste** : `tools/capture/native_take.py` met chaque image de la vidéo sur le temps de la prise, du jeu et de la scène, et place sur la vidéo les temps, les coups et le K.O. de `sceneFilm`. Testé sur une vraie prise (tests NativeTake 8).
- **L'alignement**, mesuré : un panneau 3D affiché à une heure connue apparaît dans la vidéo à moins d'une image de l'heure prévue (3 essais).
- **Ce que la vidéo de Studio garde** :
  - Elle garde les pièces 3D, les SurfaceGui et les boutons tactiles du jeu (`NinjaTouch`).
  - Une BillboardGui en pixels, toujours au premier plan, n'y était pas (deux essais).
  - L'essai avec une bulle en studs, comme `SayBubble`, n'a rien donné de net.
  - F4 coupe maintenant à chaque image les interfaces cachées par « Préparer l'image » : le jeu rallumait `NinjaTouch` à chaque paquet. Le correctif est chargé à chaud dans Studio, mais la session suivante n'a pas fait apparaître `NinjaTouch` : il reste à le voir dans une prise.
- **NDReplay** :
  - Il suit les corps visibles (`R.startDuel()`), d'un corps à l'autre : village, scène, forêt.
  - Il donne un numéro neuf à chaque enregistrement (`NDRs`) : les numéros de deux enregistrements ne se mélangent plus.
  - Il garde le lieu de chaque duel avec son heure : dans une rue, le directeur et F4 prennent l'anneau de la rue au lieu du stade.
  - Il s'arrête de lui-même après 180 s.
  - Le même combat des Back Alleys a été rejoué depuis les deux bouts de la ruelle (`replay_deux_angles_ruelle.jpg`).
  - Limite : les plans automatiques `pair` et `best` du directeur entrent dans les maisons d'une ruelle de 19 studs.

**DEV, 18/12 nuit : le pilote « WATCH THE WALL » du CM (INBOX-CM-PILOTE-RUELLE-20261218, P1 à P6)** — TECHNICAL, puis NATIVE_STUDIO le 19/12 vers minuit (place de capture laissée par François, chargée à chaud jusqu'à `8e6db474`, non enregistrée ; observations de Claude) : P1, P3, P4 et P6 vus ; trois défauts trouvés en jeu, corrigés et revus (racine ancrée dans le trou, corps du joueur pris pour un mur, tête dynamique du `default` sans visage). Réponse INBOX-DEV-PILOTE-RUELLE-20261218 ; détail et planche de mesures : [DEV.md](../reports/cm-pilote-ruelle-2026-12-18/DEV.md).
- P1 : un corps projeté vers une maison à 30 studs/s ou plus entre dans le trou qu'il ouvre (5,6 studs), y reste 1,15 s, retombe devant ; K.O., il y reste, dès 20 studs/s (`Brawler.through`, `Config.Wall.Through`) ;
- P2 : après le K.O., le vainqueur sort du corps tombé ; dans les ultimes, 1,7 stud au moins entre les corps (`Combat:separateFallen`, `Config.Bodies.HoldFloor`) ;
- P3 : `sceneFilm` `say`, la bulle de manga du jeu au-dessus du combattant (`Client/SayBubble`) ; les racketteurs rangés pendant une scène ;
- P4 : un coup en course dont la cible passe derrière lui court au bout de sa course et perce la maison (le Rasengan esquivé) ;
- P5 : `sceneFilm` `avatar.at` / `foe.at`, `toward` en tableau JSON, place derrière un mur refusée ;
- P6 : le look `default` a un visage.
Tests : WallCombat 15, Spacing 6, SceneFilm 9, Avatar 12 ; suite, 4 builds et isolation au vert.

**DEV, 18/12 : reprise des audits des 17–18/12 (DEC-056)** — TECHNICAL, pas de Studio ouvert. Le travail du 27/11 jamais poussé est intégré (`500b9618`) : les trois épisodes du CM, `CleanKeep`, et l'isolation de nouveau au vert. **JOUEUR-002** : plus de duel à distance, le combat là où le bandit arrête le voyageur, « BARE HANDS », le tactile limité à ce que le serveur accepte (Forest 9). **JOUEUR-004** : les 11 cas de l'audit tenus (ProfileSafety 7). Reste : 001, 003, 005–008 en jeu ; reçus durables, défis parallèles.
L'après-midi, dans la place commune ouverte par François (NATIVE_STUDIO, chargée à chaud) :
- prise témoin : le combat du bandit partait avant toute touche ;
- corrigé : pas de combat à l'arrêt ; le combat part à 23 studs, sur place, en BARE HANDS ; plus de losanges SUB (`616f109c`) ;
- vu ensuite : victoire, chemin, création à la porte (tunique forêt, pantalon sable, vus de face et de dos), scène de l'Ōtsutsuki, Konoha ;
- corrigés dans `c8b135df`, pas encore revus à l'écran : le tableau de la course des toits en studs, la page VICTORY du bandit à sa hauteur.
Le Play a été arrêté de l'extérieur avant le choix de l'inspiration. Repris avec l'accord de François (jusqu'à `eb8a82f7`) :
- choix de l'inspiration, chapitre 2 ;
- premier duel avec kit gagné, page de gains complète ;
- corrigés et revus : plus de rectangles d'usure sur la tenue modélisée (JOUEUR-003), la carte dit INSPIRATION, les voyous épargnent le nouveau venu sans inspiration ;
- reste : rival → tournoi, reconnexion (pas en local), les retouches de tenue de l'ANIMATEUR.

**18/12/2026 · Codex · base 17ccddbe · JOUEUR-001 à 008.** Code intégré audité les 17–18/12. Simulations locales sous Lune, 9 tests forêt, 10 tenue et 3 maillages réussis. Sonde supplémentaire avec boutons factices, quatre entrées de sceaux visibles en mode sans kit et combat déclenché même en s’éloignant. LoopBot passe trois parcours de progression distincts, sans valider la continuité depuis la forêt. Les images des 26–27/11 précèdent des correctifs. François signale encore la tenue en combat et l’identité de Lee. Aucun nouveau Play Studio, aucune validation visuelle du HEAD par Codex. Preuves disponibles dans la [revue](ENGINEERING_REVIEW.md).

**OUTILLEUR, 27/11 soir, passe commune 4 : le robot humain sur les murs, la fluidité pour filmer** — NATIVE_STUDIO (copie de la place commune `0cd43300` — BUILD 021aa681, RUNTIME 2789def3, profil capture — dans `LAB/robots/NinjaDuel-P4-robots.rbxlx`, Studio au second plan). Observations de Claude, pas l'avis de François. Mesures : `tools/humanbot/mesures/2026-11-27d_0cd43300/`. Aucune ligne rouge.
- **Ville** : la course le long d'un mur part toute seule à côté d'une maison ; monter demande d'être en l'air, et sur une maison de 15-18 studs la montée (36 studs) pose sur le toit. Se tenir sur le mur : 2 fois sur 6, seulement en sautant à côté d'un long mur puis en tournant le stick dedans à la fin de la course ; garder le stick dedans fait passer le haut en 0,3 s ; on tient 6 s. Rien ne l'apprend à l'écran.
- **Duel de rue (ruelles)** : la caméra se colle aux façades et perd les deux corps ; l'IA se tient 8 s sur le mur au ras du sol et frappe dans le vide ; perchés l'un sous l'autre, 8 s de coups sans qu'aucun ne touche ; le seul coup reçu sur le mur a fait quitter le mur (ce que le DEV change). 24 maisons ouvertes en deux duels : 8 par un corps projeté, 16 par des coups qui touchaient le mur.
- **Fluidité** : chaque capture de Studio gèle le Play ~0,47 s (60 s sans capture : rien au-dessus de 0,3 s) — les à-coups de 0,45 s de mes mesures étaient les miens. Micro-profileur, 8,5 s de duel : médiane 16,6 ms, p99 18,6 ms, une image de 145 ms dans le son (updateFmod) ; Studio au second plan ne dessine que 14,8 i/s.
- Outil : `NDHumanServer.walls()` / `wallsRead()`, `NDHumanWatch.shot()`, section « Les murs » du rapport ; 18 tests.

**DEV, 27/11 matin : les retours de François après avoir joué (« les têtes ça ne va pas, la tenue est buggée quand on arrive, l'adversaire est buggé, la course trop rapide et pas assez ninja, les vêtements quand on bouge »)** — TECHNICAL + NATIVE_STUDIO (sa partie dans la fenêtre `NinjaDuel.rbxlx` lue sans la toucher, puis la même fenêtre chargée à chaud jusqu'à `206a53bd` ; mesures de Claude, pas l'avis de François)
- **Deux tenues l'une dans l'autre** (vu dans sa partie et à l'arrivée dans la forêt) : les 26 boîtes de tissu du serveur (tunique, pantalon, sandales, bandeau) se voyaient par-dessus les 34 pièces modélisées. Elles étaient cachées par `LocalTransparencyModifier`, que trois choses remettaient à 0 : la caméra de Roblox (le personnage près de l'objectif), les fondus de `BodyViews` et ceux des objectifs. `OutfitDress.hideCloth` les cache par leur propre `Transparency` sur l'écran, et les y tient. Vu après : 0 boîte visible à l'arrivée et en duel, une seule tenue (test : Outfit 10).
- **Le bandit de la forêt** (et les voyous en duel) : le corps sculpté du prodige cache les pièces R15 ; `KonohaRogueFX` cachait à son tour les pièces sculptées. Il ne restait ni tête ni mains : une capuche, un bandeau et des vêtements qui flottaient, et les pièces du prodige revenaient avec les fondus. Les pièces R15 sont montrées aux couleurs du voyou, les pièces du prodige cachées, toutes deux tenues par leur `Transparency`. Vu après : tête, torse et mains visibles, le bandit en rouge et noir.
- **La course** (ses choix : plus lente partout, « course ninja nette ») :
  - Konoha et la forêt : 30 au sol au lieu de 36, mesuré 28,8 en course. En l'air, le saut porte toujours à 36 (`HubMove.AIR_RUN`) : les toits que relie le plan du village restent atteints.
  - Le duel : le sprint passe à 42 au lieu de 45 (Lee : 50,4 au lieu de 54). Descendre plus bas casse le réglage des bots : à 40, ils ne feintent plus en entrant (Regression) et Lee n'utilise plus ses routes (Lee) ; à 38, Neji n'atteint plus Naruto pour ses 64 Paumes (AIVariety). Pour aller plus lent, il faut d'abord régler l'IA. Le Chidori formé à distance suit maintenant les règles de variété des autres jutsu (`AI:hogs`), car il sortait 4 fois sur 7 à 38.
  - Avant que son kit ait sa propre course (maîtrise 800), son avatar court la course ninja nette de l'ANIMATEUR (`Lion.Run.F`, `Lion.Sprint`), dans Konoha (`HubBody.NINJA_RUN`) comme en duel (`NinjaRun` sur son corps, `Matches.runOf` → `VelmoraMotionEngine`). Vu en duel : penché, bras en arrière.
- **Les scènes du CM, épisodes 1 à 3** (INBOX-CM-SCENES2-20261127, réponse INBOX-DEV-SCENES2-20261127) — TECHNICAL, pas vu dans Studio :
  - la salle de l'Examen a sa statue des mains au fond de la cour, la cour est vide ; `sceneFilm` y joue (`street="Hall"`), et devant les trois poteaux du terrain d'entraînement (`Training`) ;
  - `avatar.look` : `"default"` (un nouveau compte, sans cheveux) ou un `userId`, toujours en tenue ;
  - après le K.O., l'image tient 3,5 s, sans écran de résultat ;
  - pendant la scène, personne d'autre dans le champ (`Client/SceneClear`) ;
  - presets `NejiGround` et `Bells` ; `LeeWeights` dans la salle ; les poids laissent deux grands trous (9,5 studs chacun) ;
  - corrigés en route : le Kaiten d'une scène était le dash de chakra ; un K.O. qui relançait le corps le laissait en l'air ; un K.O. venu d'en dessous envoie vers le haut ;
  - les lanternes de l'escalier des têtes sont posées sur des poteaux (elles flottaient).
  Tests : SceneFilm 7, Hub 27.
- **Passe 4, les murs après le robot de l'OUTILLEUR** (INBOX-DEV-MURS-20261127) :
  - en duel de rue, la caméra monte au-dessus d'une maison au lieu d'y entrer ;
  - plus de tenue au mur au ras du sol ;
  - l'IA quitte le mur quand l'adversaire n'y est pas ;
  - un coup de poing n'ouvre une maison qu'à partir de 72 de poids, 6 trous au plus ;
  - les sons de combat sont chargés en fond.
  Test : WallCombat 10.
- **Passe commune 4, part du DEV** (27/11 soir, INBOX-DEV-PASSE4-20261127) :
  - le combat continue sur le mur (un coup léger y laisse le corps, le lourd et les projections le font tomber) ;
  - en rue, un projeté va jusqu'aux maisons (14 studs au-delà de l'anneau) ;
  - la falaise des Hokage est construite à l'endroit (son maillage était retourné : invisible depuis le village) ;
  - la plaine et une couronne de collines cachent le bord du monde ;
  - les clones du Kaiten sont éjectés avant la fumée ; `rotationReach` est dans le snapshot.
  Tests : WallCombat 9, Models 6, Hub 26, Naruto 34. À voir dans le jeu.
- **Le robot humain, troisième partie** (INBOX-OUTILLEUR-HUMAIN3-20261127, réponse INBOX-DEV-HUMAIN3-20261127) :
  - un tournoi refusé dit pourquoi (kit pas appris, build hors budget) ;
  - un build vide entre avec le build par défaut du kit, plus à 0 / 100 ;
  - la finale perdue montre la prime du finaliste ;
  - le défieur d'un défi accepté sur le même serveur est prévenu, son bandeau disparaît ;
  - le défi de rue se joue contre l'IA facile tant que son kit a moins de 20 points ;
  - l'écran de gain nomme les maîtres à venir par leur titre, plus par leur vrai nom.
  Tests : Tournament 13, Lobby 10, ChallengeFilm 7, HubLayout 8.
- **`sceneFilm`, la scène écrite du CM** (INBOX-CM-SCENES-20261127, réponse INBOX-DEV-SCENES-20261127) : dans la place commune (Studio), une scène dans une rue de Konoha. L'avatar porte le kit entier d'un prodige (plus les nœuds demandés), face au prodige de la scène. Chaque temps passe par les vraies touches du duel ; les défenses automatiques restent actives. Le K.O. vient sur le dernier temps (sinon forcé, et dit). Le résultat donne l'heure de chaque temps, de chaque coup touché et de chaque coup arrêté par le sable. Scène prête : `LeeWeights` (Lee vs Gaara). Vu dans Studio (NATIVE_STUDIO) : 5 blocages du sable avant 5 s, les poids à 6,3 s, le sable vidé à 9,7 s, le K.O. du Lotus à 13,2 s. Test : SceneFilm 3.
- **Le robot humain, deuxième partie** (INBOX-OUTILLEUR-HUMAIN2-20261127, réponse INBOX-DEV-HUMAIN2-20261127) : un combat contre un voyou donne la moitié de la maîtrise d'un duel s'il est gagné, rien s'il est perdu (`Masters.thugGain`). Après l'arrivée, l'ouverture de la grande porte est fermée derrière le joueur, sur son écran (`Hub:closeGate`) : il ne ressort plus dans la forêt vide. Ouverts : le corps lancé à 220 studs/s (trace demandée à l'OUTILLEUR), les images de 1,6 s et 0,9 s (micro-profileur demandé). Tests : Masters 11, HubLayout 7.
- **Le robot humain de l'OUTILLEUR** (INBOX-OUTILLEUR-HUMAIN-20261127, réponse INBOX-DEV-HUMANBOT-20261127) : pendant l'arrivée, rien du village ne s'ouvre, ni côté client ni côté serveur. Un seul menu est ouvert à la fois. Tab n'ouvre plus CONTROLS sous la création. En duel, la feuille des contrôles libère le curseur. Les balayages périodiques des duels (`KonohaRogueFX`, `BossFX`) ne regardent plus que les corps. Test : HubLayout 7.
- **Les vêtements quand on bouge** : l'essentiel venait des deux tenues superposées. Ce qui reste est propre aux pièces rigides par membre (une par segment R15) : à transmettre à l'ANIMATEUR si François le voit encore.
- **Les têtes du duel** : le bandit en avait perdu la sienne (corrigé ci-dessus), et l'avatar portait deux bandeaux (corrigé avec les boîtes de tissu). La case de l'avatar (tête dynamique : son visage n'est pas dessiné dans un ViewportFrame) montre un visage à l'encre qui ne ressemble pas à son avatar : transmis à la DESIGN (INBOX-DEV-TETES-20261127).

**OUTILLEUR, 27/11 après-midi : le robot humain — prodige, deux joueurs, tournoi complet (François : « Prodige, deux joueurs, tournoi complet »)** — NATIVE_STUDIO (ma Studio, place `_prochaine` `ac418a18`, avant `f68e504e` ; Play solo 24 min puis `multiplayer_playtest` 2 clients 10 min ; clavier AZERTY). Observations de Claude, pas l'avis de François. Mesures : `tools/humanbot/mesures/2026-11-27c_ac418a18/`. Aucune ligne rouge, aucun paiement en double, Ryō justes.
- **Tournoi** : complet (quart 2-0, demi 2-0, finale 1-2, robot de duel). TOURNAMENT avec un kit verrouillé : ENTER ou BEST BUILD ferme la page et rien ne se passe (Tournament.start refuse, owns faux, sans message). NEW TOURNAMENT repart avec « YOUR BUILD 0 / 100 » (defaultBuild garde une liste vide). Finale perdue : « THE HARD WORKER ADVANCES » / « SEE WHO WINS IT », la prime du finaliste (+150 Ryō, +60 maîtrise) versée sans être montrée. Écrans de gain : « Naruto, Itachi, Kakashi will want to meet you ». LEAVE à côté de SKIP, sans confirmation.
- **Prodige de rue** (THE UNTOUCHABLE, IA normal) : perdu 0-2 aux mains, 0-2 et 1-2 au robot de duel ; E double → un seul défi ; REMATCH bat BACK TO KONOHA.
- **Deux joueurs** : défi reçu par-dessus la boutique (Backspace y refuse, deux Entrée acceptent et valident READY) ; le défieur garde « CHALLENGE SENT • WAITING… » + CANCEL inerte pendant tout le duel (Lobby même serveur → pairHere sans statut) ; « WAIT A MOMENT » sans durée ; kit verrouillé choisi en ligne → son kit, sans mot ; REMATCH contre BACK → OPPONENT LEFT.
- **CONTROLS en AZERTY** : Dodge « A », Chakra « W » (justes) mais Move « WASD » en dur.
- **Mesure** : 19 images ≥ 0,4 s en 24 min de Play solo (jusqu'à 2,1 s), 1 en 10 min sur les clients à deux.
- Outil : témoin client `W.OVERLAYS` (entrée du tournoi, PLAYERS ONLINE, CONTROLS) et `W.VILLAGE` (corps regardé au village seulement) ; témoin serveur « refus muet » (`H.SILENT`, Tournament.start) ; rapport : sections duels et deux joueurs ; 15 tests.

**OUTILLEUR, 27/11 midi : le robot humain, deuxième partie (François : « courir un peu partout, envoyer des coups, se battre, acheter des tenues »)** — NATIVE_STUDIO (ma Studio, place `_prochaine` `ac418a18`, Play solo ; préparation serveur notée : porte passée comme la carte, kit Lion, 3000 Ryō ; posé près du voyou et du marché). Outil : `tools/humanbot` (humeur `roam`, coups de rue `NDHumanWatch.fists` par le code du client). 9 min, 185 touches, 87 clics, 214 coups de rue : aucune ligne rouge, aucun paiement ni tenue en double.
- **Achats en rafale au marché** : 5 hauts à 600 Ryō (BUY double-cliqué, deux prix à la suite) → 5 achats côté serveur, chacun une fois, 3005 → 5 Ryō ; le dernier porté, une seule tenue sur le corps.
- **Combat de rue** : un lourd sur le voyou lance ROGUE NINJA ; perdu 0-2 en tapant au hasard ; l'écran dit « WHAT YOU EARNED : HE TOOK 20 RYŌ OFF » et la défaite donne 30 de maîtrise ; le corps lancé à 220 studs/s (10 relevés, 11 studs de haut) pendant le combat.
- **Courir partout** : jusqu'aux têtes des Hokage (caméra derrière les poutres de l'échafaudage) et ressorti par la porte dans la forêt (mini-carte vide) ; aucun corps bloqué ; images de 1,6 s (forêt), 0,7 s (Plaza), 0,9 s (ouverture du marché).
- **Coups de rue** : 102 dans le vide, 11 dans le décor, 2 caisses, 1 voyou.

**OUTILLEUR, 27/11 matin : le robot humain (demande de François : « simule des comportements humains partout »)** — NATIVE_STUDIO (une Studio à soi, place `_prochaine` `ac418a18`, Play solo, profil neuf, 4 Studio ouvertes sur le Mac), observations de Claude, pas l'avis de François. Outil : `tools/humanbot` (mains = `user_mouse_input` / `user_keyboard_input` de Studio, gestes écrits par `chaos.py`, témoin `NDHumanWatch` + `NDHumanServer`). 16 min : 243 clics, 152 touches, 140 boutons ont répondu, 9 commandes du profil acceptées, aucune ligne rouge, aucun paiement ni tenue en double.
- **B dans la forêt** ouvre l'écran du tournoi ; ONLINE DUEL / HOST / JOIN y enlèvent les marques LOCKED/START et ENTER THE STAGE fait `chooseStarter Lion` avant la porte (profil : `intro` vide, `kits.selected` posé, `needsIntro` faux : plus de forêt ni de carte de création à la session suivante). « THE GREAT GATE IS AHEAD » reste au milieu de l'écran du tournoi.
- **La carte de création déborde** (cases fixes de 150 px) : onglet HAIR, la 5e rangée passe sous NEXT / THAT'S ME et cinq coiffures (dont YOUR OWN HAIR) sont hors de l'écran ; onglet COLOUR, six couleurs.
- **Les menus s'empilent** : DUELS, SHOP, RANKS, QUESTS, THE 8 restent cliquables à côté d'un menu ouvert (LEADERBOARDS + SHOP + l'écran du tournoi ensemble) ; Tab pendant la carte de création ouvre CONTROLS dessous, qui reste ouvert à l'arrivée.
- **Les clics traversent MY NINJA** : l'aperçu du ninja laisse passer les clics vers la carte YOU de l'écran du tournoi caché derrière (15 fois).
- **CONTROLS en duel** : la souris reste bloquée au centre (`Camera:mouse` ne la libère que pour le panneau de développement) ; seul Tab ferme la carte.
- **La rafale de tenues tient** : création 1 fois pour 3 clics sur THAT'S ME en 130 ms ; MY NINJA 43 clics, 4 équipements, une seule tenue et un seul jeu de pièces, ceux équipés. REMATCH / BACK TO KONOHA / REMATCH à 100 ms : la revanche, sans état cassé.
- **Images longues** : 14 de 0,43 à 0,47 s à intervalles irréguliers de 25 à 120 s, partout ; 2 de 1,2 s à l'écran de résultat — à refaire dans une Studio seule.
- **Limite des mains** : les gestes de Studio arrivent « déjà traités » (`gameProcessedEvent`) : le duel et la marche les reçoivent, pas les coups de rue (`HubFightClient` les ignore). `VirtualInputManager` n'est pas appelable depuis le Luau des outils.

**DEV, 27/11 nuit : passe 3, les retours de l'OUTILLEUR (INBOX-OUTILLEUR-PASSE3-20261127), puis tout le travail du jour intégré** — TECHNICAL + NATIVE_STUDIO (ma Studio, place commune chargée à chaud jusqu'à `ecda9259`, profil capture ; mesures de Claude, pas l'avis de François)
- **Le défi entre joueurs** : `Server/HubFight.modelOf` s'arrête sous `Workspace` (un `Model`). Test : une pièce d'un corps posé sous `Workspace` donne ce corps. Le Play à deux clients n'est pas refait par le DEV (fenêtres sur l'écran de François) : c'est au robot de l'OUTILLEUR.
- **Les clips de rue** (`Client/HubBody.clipName`) : un kit joue d'abord ses propres coups (le plus proche de son kit), puis sa famille de mouvement, puis Lion. Testé sur les 8 kits : aucun ne joue le coup d'un autre ; le lourd de Gaara est le sien.
- **La caisse cassée** (vu en jeu) : son fond s'affaisse (0,6 à 0,8 stud, de travers, plus petit) et 4 planches tombent à 3 à 4,5 studs du centre (`Server/WorldReaction`, bois trapu ; un rocher garde son tas). Les « morceaux verts » étaient le cratère du coup lourd (`VfxHit`, poids `slam`), coloré par l'herbe de la Plaza : un objet cassé n'a plus de cratère, mais ses éclats (bois ou pierre).
- **Les sons des coups de rue** (`Client/HubFightClient.SOUNDS`, mesurés dans Studio à volume 1) : le léger est le coup du duel (crête 296), le défi joue enfin un son (il n'était jamais joué : taiko « Kyoso », APM, 2,2 s, crête 319), la caisse craque comme du bois (« Wood Break 1 », PSE, 1,5 s, crête 379), une lanterne comme de la pierre.
- **La banque** (`Shared/SoundBank`) porte la sonie mesurée par l'OUTILLEUR : Samurai Sword Echoes, Moeru Kodou, carillons, acclamations reviennent à leur niveau. La salle : « Festival Of Fools » (cornes de parade) devient « Theater Walla 2 » (PSE, un public qui parle avant le spectacle, 36 s, sonie 7,2).
- **L'arbre de la Plaza** : un tronc et un feuillage sont dessinés 2 à 5 fois plus larges que leur boîte (tronc de la Plaza : 11,5 × 9,4 pour une boîte de 2,2). `Client/HubDress.wide` les liste ; `Camera.fadeWide` efface l'arbre quand la ligne de l'objectif le traverse (duel : vers le centre et vers chaque combattant ; spectateur ; marche). Vu en jeu : une ligne à travers le tronc l'efface (3 pièces), une ligne à côté non.
- **Le bord d'un duel de rue** : le serveur trace déjà sa ligne rouge (`Hub.duelRings`). En plus, `Client/StreetRing` fait luire le bord sous un combattant à moins de 6 studs de lui : l'arrêt se lit comme le bord de l'anneau. Rien ne s'affiche au repos : vu en jeu, une deuxième ligne par-dessus la rouge (craie ou néon) en faisait une de trop.
- **Un défi qui attend ou un voyou** dans une place où un duel se joue en sort, et revient après (`Matches:clearRings`) : vu dans Studio, le défi au milieu du duel de la Plaza et le voyou sur son bord.
- **Studio à plusieurs clients** : les joueurs -1, -2 ont chacun un profil de test (`dev_studio_1`, `dev_studio_2`).
- **Les corps « bloqués » à 15 studs du centre (vitesse 49,5)** : la vitesse du témoin est celle voulue (`locomotion`), pas la vitesse réelle ; aucune pièce solide à cet endroit côté serveur (vérifié). Hypothèse : contre l'autre combattant (le mouvement s'arrête à l'écart des corps). À confirmer avec la distance à l'adversaire dans le témoin.
- **La finale vue en jeu après l'intégration de l'ANIMATEUR** (`38e66078`, chargé à chaud) : le chemin court du CM a été vérifié en jeu. Il ouvre la finale (8 sceaux, l'Examen) : le journal passe à « CHAPTER 4 • THE FINAL », « HE WAITS • THE EXAM HALL », 8/8. Ensuite, l'Ōtsutsuki dans son nouveau corps dans la cour, la finale lancée face à lui (`StoryPlay.face`), le duel dans la cour avec la ligne rouge. Les scènes manquées passent dans l'ordre (l'invitation, puis l'Examen) ; SKIP les passe.
- **Intégration** : `unmerged.py` ne signale plus que `claude/dev-passe2` (le DEV) ; l'ANIMATEUR passe 3 (`38e66078`, l'Ōtsutsuki, le mur, le son des coups) est fusionné ; les branches `work/anim-p2-1` et `work/anim-p1-2` sont des `wip` déjà repris par les commits de l'ANIMATEUR (`f358b8b8`, `870e988e`).
- **Limites** : Studio de François rend par à-coups quand sa fenêtre n'est pas devant (15 i/s, des arrêts de 3 s) : la marche ne s'actualise pas et les coups à la main ratent ; la casse a été déclenchée côté serveur pour la vérifier.

**OUTILLEUR, 27/11 nuit : passe commune 3 (DEC-055), le défi par le coup à deux clients, les coups de rue, le banc des kits, le contrôle des sons** — NATIVE_STUDIO (une Studio à soi en arrière-plan, place `PLACES/_prochaine/NinjaDuel.rbxlx` à `9b85b4b8`, sources `6c673043`, profil capture ; Play à 2 clients puis Play solo, sans l'écran de François) ; mesures de Claude, pas l'avis de François
- **Le défi par le coup ne marche pas entre deux joueurs** (TECHNICAL, vu en jeu). Les coups touchent « le décor ». `Server/HubFight` (`modelOf`) remonte d'une pièce tant que le parent est un `Model`, et `Workspace` en est un : un corps de joueur, posé sous `Workspace`, n'est jamais reconnu. Les voyous, les prodiges et l'Ōtsutsuki sont dans des dossiers : pour eux, ça marche. La correction est d'une ligne (s'arrêter sous `Workspace`), au DEV.
- **Avec cette ligne corrigée à chaud dans le Play** :
  - le défi, puis la riposte 1,3 s après, lancent le duel en 0,06 s, sans écran de choix, chacun avec son kit (Lion, Leaf) ;
  - le duel a lieu sur la place la plus proche (`Plaza`, à 21 studs) et se joue en 3 manches ;
  - le témoin relève 10 et 16 corps bloqués : au bord de l'anneau, et à un endroit sans rien de solide dans le village ;
  - il relève aussi la caméra dans le tronc d'un arbre de la place (5 fois), qui cache les combattants (4 fois).
  - Aucune erreur rouge.
- **Les coups de rue** :
  - le mannequin est touché, et le corps se tourne vers lui depuis 120° ; à 9 studs, rien ne se tourne ;
  - la caisse « casse » mais reste entière à l'écran (éclats et morceaux verts à côté), et tout revient 25,2 s après le dernier coup ;
  - le voyou et le prodige qui attend lancent leur combat aussitôt ;
  - l'Ōtsutsuki dit « 0 seals of eight. Go get the rest. ». Avec la finale ouverte pour l'essai, le coup lance la finale sur place, dans la cour, avec sa musique.
- **Le banc des kits** (`tools/kitbench`) : une planche et une vidéo par kit, sur le corps du joueur, aux instants exacts du clip. Chaque coup de rue a son clip, sauf le lourd de Gaara (celui de Sasuke). L'esquive a la même silhouette pour les huit, et la garde ressemble au repos.
- **Les sons** (`tools/sounds`) : les 21 sons se chargent, à la bonne durée. Chacun est gratuit, d'un créateur vérifié (DistrokidOfficial, ProSoundEffects). Par rapport à leur niveau :
  - le duel « Samurai Sword Echoes » et la finale « Moeru Kodou » sont un peu bas ; les acclamations un peu fortes ;
  - le coup léger et le son du défi (un whoosh d'une demi-seconde) risquent d'être couverts par la musique de Konoha ;
  - la casse d'une caisse en bois sonne comme un éboulement de rochers.
- **Limites** : dans un Play à plusieurs clients, les joueurs (-1, -2) n'ont pas de profil : un profil en mémoire leur a été donné pour l'essai. Les captures des clients ne marchent pas. Avec 7 fenêtres Studio ouvertes sur le Mac, le client est tombé à 1 à 5 images par seconde pendant 3 combats : leurs incidents ne comptent pas. La route des toits attend le relais du DEV.

**Passe commune 3 ouverte (26/11, 21 h 33, DEC-055)** : le tournoi de l'Ōtsutsuki. L'histoire avance par chapitres de combat : les 8 sceaux, l'Examen, la finale. Un seul corps : son kit partout dans Konoha, et le premier coup sur un joueur est un défi. Les 8 kits et leurs ultimes au niveau de la référence, le déplacement ninja et la ville, la musique et les sons de rue. Tâches par discussion : doc projet `claude/passe-commune-3-tournoi-otsutsuki-2026-11-26` et `INBOX-DEV-PASSE3-20261126`.

**DEV, 26/11, 23 h 30 : passe 3, la route des toits et le parcours rejoué avec les vraies touches** — NATIVE_STUDIO (Studio du DEV, chargé à chaud depuis `claude/dev-passe2`, profil neuf) ; observations de Claude, pas l'avis de François
- **La route des toits, porte → salle de l'Examen** :
  - Mesure avant (5 856 rayons sur la géométrie solide, le saut de la balade simulé) : pas de route avec des sauts de 28 studs. Le toit le plus proche de la salle était à 32 studs, au-delà du second saut.
  - Le générateur du village (`tools/village/konoha_village.py`) gagne une passe `landmark_links`. Elle pose deux passerelles : l'aile ouest par-dessus l'Avenue, l'aile est depuis le quartier du Hokage.
  - Mesure après : la route existe avec des sauts de 24 studs au plus.
  - Vu en jeu : le promeneur passe du toit de la machiya au toit de l'aile ouest par la passerelle sans toucher le sol (hauteur minimale 23,2 studs).
- **Le parcours rejoué de la forêt à Konoha, à la souris et au clavier.** Trois défauts trouvés et corrigés, vus corrigés en jeu :
  - YOUR FIRST DUEL, choisi chez les trois à la porte, envoyait au stade. Il se joue maintenant dans la place libre la plus proche (la rue principale).
  - La statue serveur du bandit apparaissait dans la clairière pendant son combat, puis sur le chemin. La caméra du duel la rendait visible : elle ne touche plus une pièce cachée par un autre calque (`Camera.keepHidden`).
  - Deux yeux flottaient là où se tenaient le bandit et les voyous : les dessins du visage des statues (SurfaceGui). Ils sont éteints, 12 sur 6 statues.
- **Vu, pas corrigé (pour la DESIGN)** : la carte de résultat du combat de la forêt est un grand rectangle blanc presque vide ; le grand panneau ROOFTOP RACE couvre le haut droit de l'écran près de la porte ; la touche du coach montre « ZQSD » (clavier français).

**DEV, 19/12 : passe 5, se déplacer et se battre partout dans Konoha (DEC-057)** — TECHNICAL (tests sans écran ; Studio pas encore : l'ordinateur n'est pas relié). Commits 19536a6d, 7f4ccd9e, 246f8c21.
- **W1, W2 demandés au tournage du pilote du CM** (le pilote « WATCH THE WALL » est déjà publié par François ; ces correctifs servent aux clips suivants) : un corps dans le mur y entre de 1,4 stud (plus 3,2) : le dos dans le mur, le visage dehors. Après le K.O., le vainqueur ne garde plus la poitrine sur le vaincu : il fait face à sa marche ; sa pose de victoire respire au lieu de se figer.
- **Le saut de chakra (JOUEUR-007)** : saut maintenu, cible là où regarde la caméra (toits, cimes d'arbres), relâché : le vol sur l'arc et la réception (`Client/HubLeap`). Sans écran : la porte → les visages des Hokage en 12 sauts, la forêt en 8. Une ruée en l'air par saut.
- **Le kit à tout moment (HUB-002)** : les techniques 1 à 4 et la charge de chakra (Z) en balade, sur mannequins, voyous, défis, poteaux ; un joueur touché reste une provocation. Un poteau d'entraînement près de chaque maître : l'exercice des quatre techniques paie la maîtrise.
- **Pas encore** : l'écran des techniques et du chakra (DESIGN ; aujourd'hui une notification seulement), l'aura de charge et les effets dans la rue (ANIMATEUR), la vérification dans Studio, les autres activités (route des toits au nord, bandes, sommet de la falaise).

**DEV, 26/11 nuit : passe 3, le son, le kit dans la rue et le fil du tournoi** — NATIVE_STUDIO (place commune dans la Studio du DEV, modules chargés à chaud depuis `claude/dev-passe2`, Play solo, profil en mémoire) ; observations de Claude, pas l'avis de François
- **Le son et la lumière (AMB-001)** : une musique par état en fondu (forêt, Konoha, duel, finale ; `Shared/SoundBank`, `Client/Soundscape`), les ambiances par lieu (oiseaux, foule, carillons, bois, salle), la rue qui applaudit à la fin d'un duel de rue, les groupes NinjaMusic et NinjaAmbience réglés par les attributs NinjaMusicVolume et NinjaAmbienceVolume (le réglage est à la DESIGN). Sons de la bibliothèque Roblox (DistroKid, APM, Pro Sound Effects), chargés et mesurés dans Studio. Lumière de fin d'après-midi (`Look` : 15 h 36, ambiance chaude). Vu en jeu : la musique de la forêt puis celle de Konoha, celle de la finale ; la lumière chaude.
- **Son kit dans la rue (HUB-002)** : clic gauche (enchaînement de 3, coup en l'air), clic droit tapé (lourd), Q (esquive), F tenu (garde), au clavier et à la manette (`Shared/HubFight`, `Server/HubFight`, `Client/HubFightClient`). Tout le monde voit le coup (le corps joue le clip du kit). Ce qu'il touche : caisse ou souche (fissure, casse, remise après 25 s de calme), mannequin, voyou (son combat, à mains nues sans kit), prodige qui défie (son défi), bandit de la forêt, l'Ōtsutsuki, un joueur (un défi, puis le duel s'il riposte dans les 5 s). Vu en jeu : enchaînement qui casse une caisse, coups de Lee, un voyou frappé lance son combat. Pas encore vu : le défi entre deux joueurs (il faut deux clients), l'esquive et la garde à l'écran.
- *(Remplacé le 24/12, DEC-070 : plus de chapitres.)* **Le fil du tournoi (STORY-001)** : `Shared/Story` tire le chapitre de ce que le profil dit déjà (0 forêt, 1 invitation, 2 les 8 sceaux, 3 l'Examen, 4 la finale, 5 après), plus un petit registre `p.story` (Examen gagné, finales, semaine, scènes vues). Le joueur porte NinjaChapter, NinjaSeals, NinjaStoryNext, NinjaFinalOpen, NinjaStoryScene (pour le journal et les bulles de la DESIGN). Le tableau du tournoi gagné ouvre la finale. Les prodiges qui défient dans la rue viennent d'abord pour les sceaux manquants. L'Ōtsutsuki attend dans la cour de la salle de l'Examen (`Server/StoryPlay`, kit de remplacement : celui d'Itachi, marqué NinjaBoss pour le modèle de l'ANIMATEUR). Son invite (E) ou un coup lance la finale : deux manches dans la cour, ses coups plus forts chaque semaine perdue, la musique de la finale. Sinon il dit ce qui manque. REVANCHE refait la finale tant qu'elle est à lui, sinon ramène à Konoha. Vu en jeu, profil neuf : chapitres 0 → 1 → 2 (sceaux 3/8, cible suivante Neji) → 3 → 4, l'Ōtsutsuki dans la cour, E → carte VS « THE ŌTSUTSUKI », duel dans la cour avec la musique de la finale, victoire 2-1, son dernier mot, chapitre 5, puis « You beat me this week ». Tests `Story.spec` 7 PASS.
- **Vu en jeu ensuite (correctifs de la même nuit) :**
  - Les coups partaient où regardait la caméra, à côté du mannequin. Le coup se tourne maintenant vers le corps ou le mannequin à moins de 7 studs et 65° du regard. Le client envoie le sens de son coup au serveur. Vu : mannequin touché, et un coup sur Sasuke lance son défi.
  - Pendant la réplique d'un défi, la caméra recule à 9 studs et regarde au-dessus de sa tête. Le prodige est entier sous sa bulle (reste de la passe 2).
  - Le but de Konoha suit le tournoi : « THE EIGHT SEALS • 3 / 8 », « THE EXAM • WIN THE BRACKET », « THE FINAL • THE ŌTSUTSUKI », « THE ŌTSUTSUKI IS BACK ». Le premier duel et une inspiration qui attend passent avant les sceaux. Vu en jeu aux chapitres 2 et 4.
  - En balade, ce qui se met entre la caméra et la tête s'efface : arbres, étals, objets habillés (`Client/HubSight`). Vu : un tronc et son feuillage effacés devant le joueur.
- **Fait sans être vu à deux joueurs :** un défi par un coup, accepté ou rendu, lance le duel sur place sans écran de choix, chacun avec son kit (`Lobby.spec`). Il faut deux clients pour le voir en jeu, c'est pour les robots de l'OUTILLEUR.
- **Pas fait / à voir :** les bulles des scènes et le journal du chapitre (DESIGN, données prêtes) ; les mots de l'Ōtsutsuki et des 8 (CM : `Banter.Story`, `Banter.Otsutsuki`) ; son modèle, son arène au crépuscule, le mur extérieur vu de la forêt, aplat beige (modèle `VillageWall`, ANIMATEUR) ; techniques et outils dans la rue (phase 2 de HUB-002) ; routes des toits mesurées.

**DEV, 26/11 soir : passe 2, le parcours joué dans Studio et les écrans de tenue repris** — NATIVE_STUDIO (place commune ouverte dans la Studio du DEV, modules chargés à chaud depuis `claude/dev-passe2`, Play solo, profil neuf en mémoire) ; observations de Claude, pas l'avis de François
- **Vu en jeu, fonctionne :** forêt → bandit (bulle `beforeFight`, péage sur l'étiquette) → résultat avec son dernier mot → chemin → carte de la porte → `Create` équipe les choix → Konoha. La boutique n'est plus montrée dans la forêt.
- **Profil neuf nu, cause trouvée et corrigée** (`Hub.loadTurn`) : à l'arrivée, le roster puis le profil chargé (la forêt) demandaient chacun le personnage. Le chargement le plus ancien finissait le dernier et laissait un corps nu, inconnu du hub (`Hub.bodies` gardait l'ancien corps, la forêt ne voyait plus le joueur avancer). Un chargement à la fois, le plus récent en dernier. Vu avant (nu sur le chemin) et après (tenue de base, même corps pour le hub).
- **Aperçus de tenue** (`Client/StylePreview`, boutique, MY NINJA, carte de la porte) : la copie était nue dans la boutique (sa tenue retirée, seule la pièce survolée remise) et gardait la pose prise en marchant. Elle porte maintenant sa tenue, avec la pièce pointée à la place de celle de son emplacement (`Preview.ids`, tenue de base `Shop.BASE` si rien ne reste). Elle est au repos par ses articulations, Motor6D comme AnimationConstraint (le corps du joueur n'a que des AnimationConstraint). La couleur de cheveux pointée se voit sur ses propres cheveux. Hors des cartes, il redevient tel qu'il est.
- **Ajustement des écrans :** l'onglet OUTFIT de la boutique (9 emplacements) sortait de la carte et de l'écran ; la page défile maintenant. Les 15 bandes de MY NINJA dépassaient de 190 px ; elles tiennent dans la vitrine, colonne qui défile au-delà. Les noms des cartes de tenue ne sont plus coupés. Le bouton ENTRER de la carte est à côté de NEXT, l'avatar est cadré entier (`Preview.fit`).
- **« • » cassé à l'écran** (« GENIN TUNIC ¤� NAVY ») : `string.upper` suit la langue de la machine du joueur. `Text.upper` ne passe plus par lui ; les derniers appels du client (arbre, classement, quêtes) passent par `Text.upper`, et `HudText.spec` lit tout le client.
- **Corrigé dans le code, pas encore revu en jeu** (le Mac s'est déconnecté pendant l'essai) — TECHNICAL : dans le combat sans technique, le parchemin de l'ultime (« Y ») ne s'affiche plus ; la bannière dit « OUTSIDE KONOHA • THE FOREST » au lieu de « STREET DUEL » ; la touche du coach s'élargit quand elle porte des mots (« Q AS HIS BLOW LANDS ») ; la face-cam suit les `AnimationConstraint` et `RigidConstraint` (torse et cheveux), piste pour le portrait vide.
- **Encore ouvert (vu, pas corrigé) :** caméra du défi trop près, la bulle couvre la tête du bandit ; la caméra entre dans un objet en bois vert à Konoha ; mur extérieur de la forêt blanc uni ; cartes FEET sans couleur sur la carte de la porte.

**DEV, 26/11 : passe commune 2, l'intro en forêt et la création à la porte (DEC-054)** — TECHNICAL (tests verts), en partie NATIVE_STUDIO (essais à chaud, Studio partagé)
- **L'arrivée** (`Server/Forest`, `HubMap.Forest`, `Hub.forestOutside`) : un nouveau joueur apparaît au bout d'une forêt, hors du village, en tenue de base. Le bandit l'attend sur le chemin : un combat d'une manche, sans technique, outil, éveil, ultime ni substitution (`Combat` `bare`), d'environ 11 s avec l'IA. Puis le chemin vers la grande porte.
- **La création à la porte** : `Client/ForestIntro` ouvre la carte de la DESIGN (`ui.creator`, `Client/CreatorPanel`). ENTER KONOHA envoie `Create`. `Forest.create` fait passer ces choix par `Progression.create`, puis la commande de profil `create` : pièces de départ, une coiffure et une couleur données (à la porte seulement, une fois), `intro` = true. Un choix invalide est ignoré, et le joueur entre quand même. Sans la carte : la garde-robe, puis `IntroDone`.
- **Vu dans Studio, corrigé :** les noms des combattants (le joueur sous son nom, le bandit, le voyou), l'absence de cartes de jutsu dans le combat sans technique, les voyous et le bandit habillés en voyous dans leur duel, l'indication de la forêt cachée en duel.
- **Le défi du CM filmé de face** (`Client/Encounter`) ; les passants s'arrêtent au bord du duel de rue (`KonohaFolkFX.watch`) ; le ralenti du coup décisif est fusionné (`FinalBlow.Decisive`).
- **Reste à mesurer :** le budget EditableMesh et EditableImage : environ 40 échecs à chaque Play, sans doute la cause des tenues et des bâtiments en boîtes.
- **La carte dessinée** (`map_konoha.png`, DESIGN) n'est pas encore sur Roblox : il faut que François autorise l'envoi dans Studio (Assistant Settings → MCP Permissions).

**OUTILLEUR, 26/11 : passe commune 2 (DEC-054), les robots de duel, d'entraînement, de tenues et la fluidité « avant »** — NATIVE_STUDIO (Play de `PLACES/NinjaDuel.rbxlx`, place commune `f28b8ba1`, sources `9e8db7dc`, profil capture, dans une Studio à soi ouverte en arrière-plan, sans l'écran ni la souris de François) ; mesures de Claude, pas l'avis de François
- **Robot de duel et son témoin** (`tools/duelaudit`, `NDDuelAudit` + `NDServerLog`) : 11 duels complets, les 8 kits joués avec l'avatar de François, environ 12 min de combat.
  - Relevé : 18 corps bloqués, 12 coups qui traversent, 12 coups de loin, 53 passages dans le sol, 2 corps l'un dans l'autre, 3 combattants cachés, 1 erreur rouge (vue 2 fois). Aucune caméra dans un mur, aucun état figé, aucun corps sous le sol.
  - Exemples en image (`tools/duelaudit/mesures/2026-11-26_avant_f28b8ba1/`) : la main du Slam dans la tête de Naruto ; Kakashi dans le corps de l'avatar ; Light1 d'Itachi qui compte à 6,9 studs (racines à 11,2) ; Naruto à terre, tête et torse sous le sol ; l'avatar bloqué sur les débris d'un cratère, vitesse serveur 0.
  - L'erreur rouge : client `UltimateFX:590: attempt to index boolean with 'Destroy'`. `wraps.tried=true` est parcouru par `for _,w in wraps do w:Destroy()` ; le `BandageWrap` de l'ultime de Lee n'est jamais détruit.
- **Robot d'entraînement** (`tools/training`, `NDTrainingBot`) : les 29 étapes des tutos des 8 kits, puis le duel d'essai.
  - 26 étapes passent par kit (Naruto 25). Chaque kit bloque sur 2 jutsus et l'éveil : « refused: Locked ». Un nouveau joueur n'a pas les nœuds de l'arbre que l'entraînement lui demande.
  - L'esquive de Legion passe sans refus ni action (SKIP). Le mur de Minato passe en 14,5 s avec le corps figé une fois.
- **Contrôle des tenues** (`tools/outfitcheck`) : 20 tenues, bandages et bracelets d'abord, sur 7 avatars Roblox (François, Bloc R15, Femme, Garçon, Vanessa, Big Bill, Korblox), au repos et sur 9 clips.
  - Dans le bras : les bracelets à 100 % des points en garde (0,72 stud), les coudières 12 %, les bandages 16 %, les protège-bras 18 %.
  - Décollés : les bandes des pieds 46 % au repos, les sandales 86 %, la ceinture de la tunique 90 %, le manteau de Minato 100 %. Le bandeau dépend de la tête : 21 à 26 % dedans sur quatre corps, 67 % décollé sur Big Bill.
  - Limite : les membres d'avatar ont la collision `Box`. Les bras, jambes et torse donnent donc les mêmes chiffres sur les 7 corps ; les captures montrent la différence.
- **Fluidité avant la passe** (`tools/perf`, `Probe.start/stop`) :
  - porte : 40 images/s ; place : 15 ; duel : 15 (Studio en arrière-plan rend à 15) ;
  - simulation : 59 à 60 pas/s partout, pire image 236 ms à la porte, 19,5 ms sur la place et 39 ms en duel ;
  - triangles 177 à 212 k en moyenne, pic 375 k ; appels de dessin 191 à 226, pic 503 ;
  - à-coups du corps en duel : 19,2 % des pas (le rival 11,6 %).
  - L'« après » se refait dans le même état de fenêtre (`tools/perf/README.md`).
- **Collisions relancées pour le DEV** (`tools/collision`, `f28b8ba1` descend de `6ae41cb3`), comparées au 24/11 `c40cc16d` :
  - murs invisibles : 4 % des rayons de façade (avant : 16 %) ; toits invisibles : 1 % (avant : 5 %) ; façades traversées aux rayons : 1 % (avant : 0 %), surtout `shop_house` ;
  - à la marche, le corps entre dans 16 façades sur 160 (avant : 23 sur 175). Six `clan_house` sont la véranda sous l'avant-toit (image). À voir : `MemorialStone` (-223.6, 101.4) et `NakaShrine` ;
  - les toits des `small_house` sont 1 stud trop bas : 34 chutes sur 190 finissent 1 à 1,3 stud sous le dessin ;
  - la `tank_house` du milieu de la rangée sud (-1.6, -240.6) est enfermée dans des solides : 94 % de ses rayons de façade butent 7,5 studs avant le dessin, pas de rue à la marche (avant : 13 %).
  - Le robot de marche partait parfois sur le toit du voisin : corrigé (la rue est cherchée depuis le pied du bâtiment, colonne `startY`).

**DEV, 24/11, 14 h : la série du CM « MY AVATAR VS THE 8 » (DEC-053)** — TECHNICAL : tests verts, rien n'est vu dans Studio
- **`challengeFilm`** (`Server/DevChallengeFilm`, Studio seulement) lance le défi de rue d'une inspiration contre l'avatar, comme un joueur le rencontre, avec une IA aux commandes des deux côtés. Il rend chaque fin de manche et le coup final. Le mode d'emploi est dans `docs/tools/DEVTOOLS.md`.
- **Un défi accepté passe par `Matches:challengeStart`.** L'intro de la 1re manche donne d'abord la réplique (1,6 s), puis la carte VS (1,5 s), puis BEGIN. Le snapshot porte `dare`. La caméra montre d'abord celui qui défie. La bulle et la carte VS sont à la DESIGN.
- **`Progression.view` porte `challenges8`** : les prodiges battus, pour le tableau des 8 (DESIGN).
- **Les 8 inspirations peuvent défier le joueur,** celle de son kit comprise.
- **Simulation des défis filmés (IA `normal` des deux côtés) :** THE LOUDMOUTH bat l'avatar 5 fois sur 5 (Sasuke, Gaara, Lee). Avec le prodige en `easy`, l'avatar gagne 4 fois sur 4. Les manches durent 25 à 55 s.
- **Reste à faire :** le ralenti du coup final pour la manche décisive (snapshot `finalBlow`, caméra sur l'impact), ce soir après le créneau du CM, vérifié dans Studio.

**OUTILLEUR, 24/11, nuit : passe commune 1, le robot de collision et le relevé des écrans, avant puis après** — NATIVE_STUDIO (Play de `PLACES/NinjaDuel.rbxlx`, place commune `c40cc16d`, sources `db13098f`, profil capture ; l'avant dans la copie LAB du 23/11, `d0678d90`) ; observations de Claude, pas l'avis de François
- **Les toits tiennent** (DEV `bba7af8c`, ANIMATEUR) :
  - à la chute au milieu du toit, 0 bâtiment sur 190 où les pieds finissent sous le toit dessiné (avant : 140 sur 229, médiane 4,6 studs) ;
  - aux rayons d'en haut, 1 % des points (avant : 56 %).
- **Les façades ne se traversent plus aux rayons** : 0 % des rayons à hauteur du corps (avant : 3 %, 18 % pour `shop_house`). À la marche, aucune façade sans solide (avant : 21).
- **Il reste des façades où le corps entre** : 23 sur 175 (avant : 41 sur 212), dont 18 de 13 à 32 studs. Le robot ne distingue pas un passage ouvert d'un mur qui ne tient pas : liste à regarder en jeu dans `tools/collision/mesures/2026-11-24_avant_apres_rapport.md`.
- **Les murs invisibles augmentent** : 16 % des rayons de façade (avant : 10 %).
  - `MeshKit.fromAsset` crée les morceaux venus d'un asset en `CollisionFidelity.Box`, les autres en fidélité par défaut. Solides depuis `bba7af8c`, ils collisionnent comme leur boîte ou leur enveloppe.
  - Les boîtes de l'escalier des Hokage (`Stone` 110 × 32 × 122, `Rails`, `Lanterns`, `Caps`, en (0, -241)) couvrent trois `tank_house` de la rangée sud : on s'y tient 7,5 à 12 studs au-dessus du toit dessiné.
- **Les écrans** (`tools/screens/mesures/2026-11-24_apres_c40cc16d/releve.html`, à côté de ceux d'avant) :
  - 24 écrans, 0 ligne rouge ; les orange sont celles du démarrage (20 EditableMesh au lieu de 30) ;
  - corrigés : le but qui barrait le haut, la bulle du passant, TRY THIS KIT (une étape à la fois), les deux onglets choisis, le classement vide, le portrait du premier duel ;
  - toujours là : la victoire du premier duel sans gain et 0 Ryō, PAID WITH ROBUX au-dessus des kits gratuits, les textes qui débordent, la carte, G, les tenues SOON, les kits de départ verrouillés sans prévenir, le corps effacé en duel ;
  - nouveau : l'adversaire de TRY THIS KIT aux cheveux jaunes pour THE FATED GENIUS, CTRL contre SHIFT pour courir, le panneau du racket qui cache le voyou, « +20 RYŌ » affiché après une défaite contre le voyou alors que la bourse ne bouge pas.
- **DEC-052 côté outils** : `tools/lab/lab_place.py` est retiré. Les robots sont envoyés dans le client pendant un Play, sans copie : `tools/robots/inject.py`. Tous les outils les cherchent dans `_G`. Les rayons (`collision.py --rays`, `--compare`) mesurent la même chose avant et après, quoi qui rende la place solide.

**DEV, 23/11, 22 h 15 : pourquoi François ne voyait pas le déplacement ninja** — NATIVE_STUDIO (lu dans sa session ND-DEV en cours, sans la toucher) puis TECHNICAL
- **La cause** : Roblox joint maintenant les avatars par des `AnimationConstraint`, plus par des `Motor6D`. Son avatar dans Konoha en a 15 et aucun `Motor6D`.
  - Le corps ninja du promeneur (`Client/HubBody`) ne cherchait que des `Motor6D` : il ne trouvait rien à poser, et c'est la marche de Roblox qui s'affichait.
  - La physique, elle, tournait : course à 36, saut à 56, second saut, montée des murs. Mais avec les poses de Roblox, rien n'avait l'air ninja.
  - **Corrigé** : `HubBody.joints` prend les deux sortes d'articulation (test dans `Hub.spec`). Ça vaut aussi pour les autres promeneurs (`poseOthers`).
- **Les coups « animé moderne »** (fusionnés ce soir) : dans sa session, une de leurs images n'est pas servie par Roblox (l'anneau au sol, `103142974880636`). Les autres, et les 4 formes essayées, le sont.
  - `VfxHit.check` les vérifie au démarrage : le coup « animé moderne » ne s'allume que si elles arrivent ; sinon l'ancien rendu reste.
  - L'anneau au sol est simplement sauté s'il manque.
- **Vu aussi dans sa sortie Studio** : une trentaine de « Failed to create empty EditableMesh … memory budget » au démarrage (MeshKit, tenues ou vie de Konoha). À mesurer par l'OUTILLEUR sur téléphone.

**DEV, 23/11, 21 h : tout ce qui a été fait est fusionné** (François : « tout ce qui a été fait doit être ajouté ») — TECHNICAL ; rien n'est joué
- **Les coups au corps « animé moderne » du 06/11** (`claude/vfx-redesign`, le choix de François ce jour-là, jamais intégré) sont dans le jeu : `Client/VfxHit`, `VfxMesh`, `VfxDesign`, textures déjà envoyées sur Roblox.
  - Ils dessinent les coups légers, aériens, de rythme, les lanceurs, les finisseurs et les slams : flash blanc sur la cible, éclair rond, sphère et cône de traits de vent dans le sens du coup ; au sol, anneau et poussière, et cratère pour le slam.
  - Les couches venues depuis (infusions et natures, outils, familles) passent toujours. La garde garde son rendu.
  - Interrupteur : `VfxHit.enabled`.
  - **Ça se verra au prochain duel.**
- **Rapports de QA du 14/11** (`claude/qa-combats-2026-11-14`) : `docs/reports/qa-combats-2026-11-14`.
- **Marque, page Roblox, outils marketing et fabrique FILM01** (`claude/ninja-duel-tutorial-v2`) : `assets/brand`, `assets/page`, `tools/marketing`. Ses documents sont dans `docs/archive/2026-11-05-tutorial-v2`.
- **Branches Codex d'octobre** : rapports et sondes de fight-continuity ; les documents des prototypes sont dans `docs/archive/codex-2026-10`.
- **Pas repris, avec la raison** :
  - les branches `work/*` : brouillons « wip », « scratch, not for merge », dont la version finale est déjà sur la branche commune ;
  - le kunai à trois branches de Minato (rejeté : kunai de Minato adulte) ;
  - `FadePool` (essai de performance mis en pause) ;
  - le code d'octobre (remplacé par Online, Progression, ChakraFlow) ;
  - les retours en jeu vers Discord (remplacés par `Server/Reports`) ;
  - `codex/weapon-forge-tycoon-v0` (un autre jeu) ;
  - les branches sans histoire commune (`archive/mac-local-2026-11-07`, `media-clips`, `codex/issue-19-presetforge`), qu'on ne fusionne jamais.
- **Les codes d'ouverture du CM** (`cm/codes-ouverture`, une PR qui attendait parce qu'elle touchait `tests/Codes.spec`) sont fusionnés. Il reste 3 codes, sans date tant que François ne donne pas le jour d'ouverture (`Codes.Opening`). Les fiches des 5 kits du CM (étape 4) sont arrivées en même temps.
- **Pour que ça ne se reproduise pas** (DEC-050) : `tools/branches/unmerged.py` liste tout travail resté sur une branche à côté. Le DEV le lance à chaque passe. Il rend 0 ce soir.
- **`main` avance jusqu'à la branche commune**, en avance rapide, sans publication Roblox.

**DEV, 23/11 soir : les retours de l'OUTILLEUR et de l'ANIMATEUR (étapes 4-5)** — TECHNICAL (tests verts, sans Studio) ; rien n'est joué par François
- **Pré-vol** :
  - EARLY ACCESS et MORE BUILDS sont retirés de `Shared/Shop` ;
  - les auras sont à 6 000 Ryō (ANIMATEUR) ;
  - restent les ID des offres (François) et les codes (CM).
- **Relevé par joueur pour la page du test** (`Server/TestLog`) : clé `s_<UserId>_<arrivée>` dans `NinjaDuelReports`, sur la place de test seulement (`Config.TestPlace.PlaceIds`). Elle contient le temps par écran, l'entonnoir, les duels, ce qu'il a quitté et la course des toits.
- **Premier achat** : la première victoire du jour paie ×3 (`Shop.Ryo.FirstWinOfDay`). Deux duels gagnés et la quête facile dépassent 250 Ryō.
- **Minicarte** : droite (DESIGN `e180ec75`). Elle découpe de nouveau le village.
- **Village** :
  - le mur du village ne s'escalade plus (`NinjaNoClimb`), mais on court toujours dessus en duel ;
  - aucune fente à côté d'un monument : la maison est collée ou à une ruelle (`tools/village` `CRACK`) ;
  - aucun lampadaire devant le milieu d'un mur ;
  - aucun mur d'enceinte dans une maison (il y en avait 12).
- **Le village passe à la graine 5**, 9,33/10 : un seul réseau de toits, une course de 325 studs, des médailles calculées 25/31/42. Elles sont à mesurer de nouveau.
- **ANIMATEUR branché** :
  - le promeneur joue `Parkour.WallRun` sur le mur ;
  - la cape VIP est donnée avec le pass (`Progression.grantVip`) ;
  - 10 couleurs de cheveux (400 à 800 Ryō).
- **Kakashi** : la transformation sera **RAIKIRI: TRACKED** (DEC-048). Le serveur suivra les clips de l'ANIMATEUR.
- **Pas encore** :
  - l'accroche au rebord (`Ledge`, `LedgeUp`) ;
  - l'arbre de Neji qui bouge peu ;
  - la distance d'affichage, qui attend la mesure des images/s pendant le test ;
  - l'action `Screen` des écrans de la DESIGN.

**OUTILLEUR, étapes 4 et 5, 23/11 soir** — TECHNICAL + NATIVE_STUDIO (copie LAB de ND-JEU `acfb00d6`, Galaxy A06 simulé) ; observations de Claude, pas l'avis de François
- **Le comparateur sur les 5 kits** (`tools/kits`, `--etape4`). L'arbre complet, comparé au départ :
  - Minato monte le plus : portée 92→100, mobilité 83→95, dégâts 78→100 ;
  - Kakashi : portée 66→80, dégâts 79→95, sans transformation ;
  - Neji bouge peu : 86→89.
  - La paire la plus proche est Minato–Sasuke (5/100). L'avant/après des clips de l'ANIMATEUR reste à faire : il n'a rien poussé pour l'étape 4.
- **Le prouveur sur le village généré** (`tools/syphodev`) : 6 s au lieu de 527, même rapport.
  - Aucun toit inatteignable ; 19 seulement par la course sur le mur.
  - Le mur du village (Wall_5-12, 46 studs) est atteignable sans être déclaré.
  - 12 chevauchements, dont le mur du village dans 6 maisons et les bords de la carte.
- **Le village dans le jeu** (`tools/villagebot`) :
  - **Course des toits** : 14 courses, 19,5 à 28,7 s, médiane 22,7, les 10 anneaux à chaque fois. **Les médailles 27/34/45 tiennent.**
  - **Toits** : avec la montée corrigée, 9 sur 10 (10,4 à 32,5 studs), chacun au premier essai.
  - **Tour** : 35 lieux, aucune chute. L'hôpital n'est pas atteint : le robot reste coincé 4 fois contre une `tower_house` (−109,7 ; −228,7 du plan).
- **Le pré-vol de publication** (`tools/preflight`, nouveau), sur `9750dbbc` : **PAS PRÊT, 4 rouges** :
  - les 30 offres affichées n'ont pas d'ID ;
  - EARLY ACCESS, MORE BUILDS et les auras THUNDER HALO et SHADOW VEIL sont encore en vente ;
  - les passes EARLY ACCESS et MORE BUILDS sont sans effet côté serveur ;
  - 4 codes sont actifs du 27/11 au 06/12.

  En vert : outils de debug, code de test, version, sauvegarde. En orange : les kits sans ID, le lot des tenues pas encore affiché, `NinjaDuelReports` nouveau.
- **La fluidité sur téléphone** (`tools/perf`, nouveau) :
  - **Images/s** : impossible à mesurer ici. Studio en arrière-plan dessine 15 images/s, même vers le ciel ; la simulation tient 60/s.
  - **Le poids de la scène** : la place du village fait 174 000 triangles et 190 appels de dessin en moyenne (266 000 et 283 au pic) ; le duel, 77 000 et 94. Le client tient 10 622 pièces (`StreamingEnabled` éteint).
  - **Essai dans le LAB** : cacher le décor, la vie et les passants à plus de 160 studs retire 23 à 62 % des triangles et 11 à 22 % des appels.
  - **La minicarte déborde sur tout le côté gauche** sur les 4 téléphones essayés. Son cadre est tourné de 1° (`Client/MiniMap`, `mini.Rotation=1`), et Roblox ne découpe pas dans un cadre tourné. À 0°, elle reste dans son cadre. C'est probablement « la carte prend tout l'écran » de François.
- **Le robot nouveau joueur** (`tools/newplayer`, nouveau), d'après l'entonnoir du serveur :
  - premier combat lancé à 29 s, gagné à 1 min 14 ; habillé à 1 min 28 ; un nœud à 2 min 55 ;
  - **aucun achat en 10 minutes** : le duel rapporte 215 Ryō et l'apparence la moins chère coûte 250.
- **La page de lecture du test** (`tools/testread`, nouveau) : elle lit les signalements de `NinjaDuelReports` (le format du DEV). Il lui manque le relevé par joueur pour l'entonnoir (`CONTRAT.md`).
- **La copie LAB avec les robots** : `tools/lab/lab_place.py`.

**Étape 5 lancée, 23/11 18 h (DEV, DEC-049)** — plan et messages, rien de joué
- **Le plan** : place de test privée pour 3 à 5 joueurs, corrections, puis publication décidée par François sur la liste « prêt à publier ». Doc projet `claude/etape5-ouverture-taches-2026-11-23`, avec un message à coller pour chaque discussion.
- **Les offres** : VIP, le lot des 8 tenues et SERVEUR PRIVÉ+ ajoutés ; MORE BUILDS et EARLY ACCESS retirés.
- **Limite connue** : le corps ninja du promeneur (`HubBody`) n'est posé que sur l'écran du joueur lui-même ; les autres le voient marcher comme sur Roblox. C'est la tâche n° 1 du DEV.
- L'ANIMATEUR, la DESIGN, l'OUTILLEUR et le CM n'ont pas encore poussé leur section de l'étape 4.
- **Fait par le DEV le soir même** (tests verts, sans Studio) :
  - **Les autres voient ton ninja** : `Server/Hub.pose`, avec `NinjaPose`, `NinjaPoseSeq` et `NinjaEmote` sur le personnage ; `Client/HubBody.poseOthers` pose chaque promeneur à moins de 160 studs.
  - **Les émotes dans Konoha** (G), vues de tous, seulement celles qu'on possède.
  - **VIP** (`NinjaVIP`, vérifié à l'arrivée et à l'achat en jeu) et **le lot des 8 tenues** (`Shop.Bundles`, `grantItems`, un seul reçu).
  - **Le bouton SIGNALER** côté serveur (`Server/Reports`), relié à REPORT A PROBLEM de la DESIGN (action `Report`). La place de test est repérée par `Config.TestPlace.PlaceIds`.
  - **Les auras ne se vendent pas en Robux.**
  - **La liste des offres** : 2 passes et 33 produits.

**Étape 4 lancée, 23/11 (DEV, DEC-048)** — TECHNICAL, sans Studio ; à jouer par François
- **Départ réduit des 5 autres kits** (`SkillTrees`, nœuds `Learn*`) :
  - Minato : Marked Kunai et Flying Thunder God ;
  - Itachi : Shadow Shuriken et Sharingan Read ;
  - Neji : Vacuum Palm et Rotation ;
  - Gaara : Sand Shuriken et Sand Armor ;
  - Kakashi : Tracking Fang et Lightning Cut.

  Le reste s'apprend aux paliers II et III. Transformations : Cut and Flash, Fire Geometry, Palm Barrage et Desert Funeral (Gaara : trois vagues de Cercueil en éventail). Celle de Kakashi est à faire. Les constructions légendaires de l'IA comptent les nœuds `Learn*`.
- **Tournoi** (`Server/Tournament`) : on entre avec une construction de 100 points, la même pour tous, tout l'arbre ouvert (`CupStart` accepte `nodes`). Sans choix, la sienne si elle tient, sinon objets, apprentissages et préréglages jusqu'au budget. La vue montre `build`.
- **Classements par kit** (`Server/Leaderboards`, `Kit_<id>`) : la maîtrise du kit, mise à jour à chaque gain (`Progression.run`).
- **Promeneur ninja** (`Client/HubBody`, appelé par `HubMove`) : le corps est posé par les clips du kit dans le village (R15).
  - L'allure suit le sol parcouru.
  - Sur le mur, le corps est penché à 70° hors du mur.
  - Le second saut joue l'AirJump et devient un bond (×1,15 pendant 0,6 s). Le passage du rebord joue le Vault, le coup de pied au mur le Leap.
  - Réception : roulade (en courant) ou réception dure.
  - L'angle et la réception sont **à vérifier dans Studio**.

**Le village généré pour courir en ninja, 23/11 (DEV)** — TECHNICAL, sans Studio (François : « pas ce soir ») ; à jouer par François
- **Pourquoi** : François, après l'étape 3 : « la carte n'est vraiment pas complète et peu cohérente », « la carte prend tout l'écran », « la course ninja, le double saut, le mur, ce n'est pas du tout ninja feel », « tout doit être dans cet esprit ». Il a demandé d'appliquer la méthode de l'ANIMATEUR (SyphoDev) à la génération du village, en gardant des éléments reconnaissables.
- **`tools/village/konoha_village.py`** (son README) :
  - des règles tirées du corps du jeu (`konoha_profile.json`) : le saut fluide (un saut, 13,3 à plat) et le bond (second saut, 22,3) ;
  - des rangées face aux rues, des ruelles franchissables d'un saut, des îlots fermés, une ligne de toits qui monte et descend d'1 à 4 studs ;
  - des passerelles au-dessus des ruelles et la course des toits redessinée sur les nouveaux toits ;
  - une note sur 10 faite de mesures et une planche ; un candidat n'est écrit que s'il bat le plan d'avant.
- **Le plan retenu (graine 9)**, contre le plan d'avant :
  - note 9,4 contre 6,1 (9,6 avant la passe de variété de l'ANIMATEUR, qui casse volontairement la ligne des toits) ;
  - 225 maisons contre 154 ; sol constructible bâti 55 % contre 39 % ;
  - tous les toits dans un seul réseau (sauts et bonds) contre 44 % ;
  - 80 % des maisons dans un îlot qu'on fait en entier sans le second saut, contre 14 % ;
  - plus longue course sans toucher le sol, en sauts fluides : 782 studs de plan contre 221 ;
  - 20 passerelles ;
  - la passe de variété de l'ANIMATEUR (`variety_pass`) appliquée au tissu généré : 14 tours `tower_house` (28 de haut, avec échelle, doublées par `HouseFlat_22x18x3` jusqu'à l'export de leur modèle) et 15 jardinets, jamais devant une porte. Le mur du village passe de 42 à 46 (une tour plus un bond).
- **Ce qui ne bouge pas** : repères, rues, places ouvertes et points d'intérêt (`tools/blender/konoha_layout.py`). `python3 tools/blender/konoha_layout.py` écrit maintenant le même village (graine de `tools/village/SEED`).
- **Jeu** :
  - `Shared/KonohaLayout` gagne `Bridges` (planches entre deux toits, posées par `Server/Hub`, hors du contrat d'habillage) et `Race` ;
  - `Shared/Solo` prend les anneaux et les médailles de `Race` : une boucle depuis les terrasses de THE ROOFTOPS, 10 anneaux, 354 studs de plan, 86 % de sauts sans le second ; médailles 27, 34 et 45 s, à l'échelle de la première course, **à remesurer avec `tools/villagebot`**.
- **Cartes** (`Client/MiniMap`, fichier de la DESIGN, retouche minimale) : les toits du plan et les passerelles sont dessinés sur la minicarte et la grande carte. La grande carte prend au plus 86 % de l'écran, sous un voile plus léger.
- **À surveiller** : les maisons font environ 348 000 triangles, contre 231 000 avant. Il faut vérifier la fluidité sur téléphone dans Studio.
- Suite verte (103), 4 builds, docs et architecture.

**Intégration de l'étape 3, 22/11 (DEV)** — TECHNICAL, sans Studio ; à jouer par François
- **Sur la branche commune** :
  - OUTILLEUR (robots, prouveur ; ses 28 fichiers effacés par erreur dans le commit de l'ANIMATEUR sont remis) ;
  - ANIMATEUR (17 repères, vie des rues, mannequin, cibles, 7 coiffures) ;
  - CM (mots du premier combat, phrases des inspirations, titres).
- **Suites aux robots** :
  - `DamageScale` 0,9 ;
  - revanche du premier combat en easy ;
  - consignes de garde et d'esquive plus patientes ;
  - Gaara novice sans bouclier (DuelBot 24/24, médiane 37 s) ;
  - escalier des visages à côté de la résidence ;
  - échelles sur les toits trop hauts (7) ;
  - plus de surfaces qui scintillent ;
  - médailles de la course (27, 34, 45 s).
- **Modèles du plan** à la taille de leurs lots (173) ; coiffures portées (cheveux de l'avatar cachés, couleur choisie) ; second saut joué avec le clip `<kit>.AirJump`.
- **Titres** : tous ceux que le profil compte sont gagnables. Une seule ligne de titre : celui choisi, sinon celui de l'Examen.
- `tests/Prediction.spec` : un 4e duel par paire (9 % de mauvaises lectures à 100 ms, plafond 15 %).

**Étape 3 de l'OUTILLEUR, 21-22/11 (DEC-047 ; doc projet `claude/outilleur-etape3-2026-11-22`)** — TECHNICAL et NATIVE_STUDIO (copies LAB `8aaa6fd4` et `554f1dec`). Ce sont les observations de Claude, pas l'avis de François.
- **Robot débutant sur le premier combat** (`tools/duelbot`, `tests/DuelBot.spec`, dans `tests/run.sh`). Le même joueur simulé joue sans Studio (banc de test) et dans Studio, comme client.
  - Sans Studio (554f1dec, plans de l'IA activés) : 24 combats gagnés sur 24, médiane 37 s (27 à 66). Consignes faites : bouger, frapper et signature à chaque fois ; garde 4 fois sur 22, s'échapper 0 sur 3.
  - Dans Studio (8aaa6fd4) : 9 combats gagnés sur 9, médiane 52 s (30 à 91). Sasuke contre Gaara : 54 et 91 s.
- **Durée des manches** (`tools/duelbot/rounds.luau`, 554f1dec, 24 manches par case, médianes) :
  - un joueur contre easy : 18 s à `GameDamageScale` 1 ; 21 s à 0,8 ; 25 s à 0,7 ;
  - un joueur contre normal : 24 s ; 29 s ; 33 s ;
  - un débutant contre easy : 24 s ; 30 s ; 36 s.

  Dans Studio, une manche dure environ 1,15 fois plus.
- **Robot du village** (`tools/villagebot`, nouveau Konoha 554f1dec) :
  - course des toits : 10 anneaux sur 10, 22,3 s et 23,5 s (temps du serveur, un joueur qui connaît le parcours) ;
  - 10 toits de 10,4 à 28,6 studs atteints par la course sur le mur, en 1 à 1,5 s ;
  - les maîtres en hauteur (Sand 16,2, Mirage 20,8, Flashstep 31,2) atteints ;
  - aucune chute. Une fois coincé contre la résidence du Hokage (52 studs : la course sur le mur s'arrête à 34-37).
- **Prouveur sur le nouveau Konoha construit** (`ci_dump.py`, profil avec `wallClimb` 36 studs) :
  - 2 toits jamais atteignables : la porte (65 studs) et la résidence du Hokage (52 studs) ;
  - 34 toits seulement par la course sur le mur ;
  - l'escalier vers les visages (`Step_13` à `Step_24`) est dans les murs de la résidence ;
  - 27 pièces qui se traversent, 36 % de vide.
- **Cabine, cheveux** : les 10 couleurs de cheveux sur les 7 avatars types (`tools/tenues/rendus/2026-11-21_554f1dec/couleurs-cheveux.jpg`).
  - Elles prennent sur les 4 avatars qui ont des cheveux, chapeaux-cheveux compris ; revenir à « la sienne » rend l'original.
  - Pas encore de coiffure : l'emplacement `hair` n'a que `HairOwn`.
  - Korblox, Garçon et Bloc n'ont pas de cheveux : la couleur ne se voit pas sur eux.

**Étape 3 du DEV, 21/11 (DEC-047) : le nouveau Konoha, les choses à faire seul, le 1v1 ouvert, l'IA qui change de plan** — TECHNICAL, sans Studio ; à jouer par François
- **Le nouveau Konoha** (`Server/Hub.buildLayout`, `Config.Hub.Layout = "konoha2"`, ND-JEU compris) : 173 bâtiments du plan, 234 murs à courir, rivière Naka ; maisons de l'ancien village en doublure tant que les modèles manquent. Course sur les murs du promeneur (`Client/HubMove`). `tests/Hub.spec` : 18 PASS.
- **Seul** (`Shared/Solo`, `Server/SoloPlay`, `Client/SoloView`) :
  - course des toits (10 anneaux, chrono, classement `Rooftops`) ;
  - cibles au kunai ;
  - étapes de l'entraînement payées ;
  - défi d'un inspirateur dans la rue ;
  - duel demandé n'importe où, joué près de soi.

  Maîtrise au kit choisi, 300 par jour au plus (enregistrement `solo` du profil). `tests/Solo.spec` : 9 PASS.
- **1v1 ouvert** : un anneau autour de chaque duel du village ; les promeneurs restent dehors (`Hub.duelRings`).
- **IA** : plans `pressure` / `distance` / `trap` (`AI.Strategy`), seulement dans les duels du jeu ; presse par défaut ; `strategy` dans le snapshot. Manche moyenne des 4 paires filmées : 33,7 s avec, 33,1 s sans (`tests/AIVariety.spec`).
- **Poses de victoire** : celle choisie est jouée par le gagnant (`looks.victory`) ; les émotes ne sont pas encore jouables dans Konoha.

**Étape 3 du DEV, 21/11 (DEC-047) : le premier combat** — TECHNICAL, à jouer par François
- PLAY lance directement une vraie manche contre le rival de l'histoire, joué par l'IA novice (`AI.LEVELS.first`), avec le coach (`Server/Coach`) : une consigne quand son moment arrive, une seule fois.
- Les coups du novice valent ×0,5 ; le joueur garde 20 % de sa vie ; ses coups valent ×0,6.
- Mesuré headless : un débutant qui frappe au hasard gagne contre les 8 rivaux en 24 à 73 s, et voit 4 ou 5 consignes (`tests/FirstCombat.spec`).
- Pas encore vu dans Studio, ni dessiné par la DESIGN : la consigne réutilise le panneau de la première minute.

**Étape 2 de l'OUTILLEUR, 21/11 (DEC-045 ; doc projet `claude/etape2-deux-arbres-taches-2026-11-21` § OUTILLEUR)**
- **Comparateur des 3 kits** (`tools/kits`, empreinte v3) : la course suit le jeu (`Config.Movement.SprintSpeed` × `SprintScale`, DEC-044) ; une technique verrouillée est listée à part ; les cinq natures sont chiffrées depuis `NinjaTree.Infusion` ; le nœud `Transform` de chaque kit. `empreinte.py AVANT APRES --etape2`. Mesuré dans Studio, ND-JEU `632931f2` (avant) et `b1c21d57` (après DEV 2/4, 3/4, 4/4) (TECHNICAL) :
  - **départ** : Naruto, Sasuke et Lee passent de 4, 4 et 3 techniques à 2 ; l'arbre rend les autres (Rasengan et Multi-clonage ; Chidori et Fil piégé ; Lotus primaire et Retirer les poids). Notes départ → arbre : Naruto dégâts/s 48 → 63, Sasuke 82 → 92, Lee 71 → 76 ;
  - **transformation** : Sasuke (Wall Chidori) ; Naruto et Lee pas encore ;
  - **natures** : les mêmes chiffres pour tous les kits, un effet toutes les 4 s au plus (Feu +1,1 dégâts/s, soit +4 à 6 %). Le Vent : lancer +30 % et dernier coup qui pousse +30 % ; Lee et Gaara n'ont que la poussée.
- **Contrôle des nœuds** (`tools/kits/NodeCheck.luau`, `tests/Nodes.spec.luau`) : le kit avec et sans chaque nœud ; un nœud `Major` qui ne change rien fait échouer le test. Dans Studio (`b1c21d57`) : 0 échec sur 64 ; 53 changent une seule règle, les 6 `Learn*` d'une technique la débloquent ; les 13 nœuds de l'arbre du ninja changent tous `def.Ninja`.
  - `tools/kits/noeuds_lus.py` : le jeu lit chaque champ que changent les nœuds `Major` (109 champs et clés) et les dix champs de `def.Ninja` (`Server/NinjaArts`, `Motor`) ; le test échoue sinon. Reste l'attribut `NinjaNature`, pas encore lu par le client (ANIMATEUR).
- **Cabine repassée** (`tools/tenues/rendus/2026-11-21_632931f2`, et l'avant / après avec `29a59f15`). Observé par Claude (NATIVE_STUDIO, pas l'avis de François) :
  - le torse de Korblox est réglé ; ses bras d'armure (3,28 studs) font encore monter deux blocs au-dessus des épaules sur 17 tenues sur 19 ;
  - Femme et Vanessa gardent leurs cheveux ; un seul bandeau par tête ;
  - **Big Bill sort encore chauve** : `Outfit.strip` déplace son chapeau-cheveux (15656347831) vers `HairAccessory`, où Roblox ne construit rien (1 accessoire depuis `HatAccessory`, 0 depuis `HairAccessory`) ;
  - correction du 20/11 : les paquets Femme, Vanessa et Big Bill n'ont pas de cheveux du tout (`GetAccessories(true)` vide) ; leur « chauve » venait de la cabine.

**Étape 2 du DEV, 21/11 (DEC-045 ; doc projet `claude/etape2-deux-arbres-taches-2026-11-21`)** — TECHNICAL, sans Studio ; à jouer par François
- **Arbre du ninja** (`Shared/NinjaTree`) : 13 nœuds (5 natures exclusives, 3 infusions, 3 mobilités, 2 outils), 1 point par 15 de maîtrise tous kits, paliers à 0/15/40. Enregistrement `ninja` du profil, commandes `ninjaLearn` / `ninjaSet`, vue `Progression.view(...).ninja`, attribut `NinjaNature`. Il entre dans le kit du duel d'un joueur (`def.Ninja`), jamais pour l'IA, les maîtres, les films ni le classé ; il n'est pas encore appliqué en ligne.
- **Départ réduit** : Naruto, Sasuke et Lee démarrent avec 2 techniques. Nœuds `Learn*` pour les autres et l'éveil (`def.AwakeningLocked`).
- **En combat** (`Server/NinjaArts`) : infusions des 5 natures (kunai, dernier coup de la chaîne), une fois toutes les 4 s ; parchemin explosif ; bombe fumigène sur substitution ; course aux murs ×1,4 ; second saut ; relevé rapide. `tests/NinjaArts.spec` : 7 PASS.
- **Rien ne se voit encore** : les effets des natures (`Infusion.<Nature>`) sont à l'ANIMATEUR. Le client sait déjà habiller un kunai de Feu, de Vent ou de Foudre (`FX:infuse`), mais pas de Terre ni d'Eau ; il reste à le brancher sur le champ `ninja` du projectile.

**Étape 1 de l'OUTILLEUR, 20/11 (DEC-043 ; doc projet `claude/jeu-fini-vision-etapes-regles-2026-11-20` § 3)**
- **Place commune automatique** (`tools/mac/place_commune.py`) : l'agent macOS `com.ninjaduel.placecommune` est en service depuis le 20/11, toutes les 2 min. Après un lot poussé et 3 min de calme, il reconstruit les 4 places au même commit et les pose dans `PLACES`.
  - Une place ouverte attend dans `PLACES/_prochaine` ; une place modifiée dans Studio est mise de côté.
  - Premiers passages : `98a2a1f2` posé à 22 h 27, puis `29a59f15` posé à 22 h 39, sans intervention.
  - 7 tests PASS (faux dépôt, faux build).
- **Comparateur de kits** (`tools/kits`) : une empreinte chiffrée par kit (portée, vitesse, mobilité, dégâts/s, tenue, et ce qu'il a en propre), en trois versions (prodige, départ, arbre complet). Il compare avant et après sur la même échelle. Mesuré dans Studio, sources `053395e4` (TECHNICAL) :
  - Kakashi et Sasuke sont les plus proches (écart 6/100) ; l'écart moyen entre les kits est de 20 ;
  - le départ d'un joueur et l'arbre complet ne diffèrent que de 0 à 8 points ;
  - Gaara court moins vite qu'il ne marche (`SprintScale` < 1) : question au DEV.
- **Contrôle des tenues** (`tools/tenues`) : une cabine d'essayage dans Studio, en mode Édition, sur une copie LAB. 7 avatars types, construits comme `AvatarBody` et habillés comme en duel, rendus de face et de dos.
  - Rendus avant (`699d331d`) et après (`29a59f15`) les corrections de l'ANIMATEUR, plus une planche avant / après.
  - Observé par Claude (NATIVE_STUDIO, pas l'avis de François) :
    - les corrections de l'ANIMATEUR se voient sur les 7 corps ;
    - Korblox : torse de 6,30 studs de haut, toute tenue devient une boîte ;
    - deux bandeaux sur une tête : un set qui a son bandeau, plus le bandeau choisi ;
    - la capuche est traversée par le bandeau et le masque ;
    - Femme, Vanessa et Big Bill perdent leurs cheveux ;
    - le bandeau bleu se lit noir ;
    - le col de Naruto monte jusqu'à la bouche.
- `KitPrint.spec` corrigé : il exigeait course ≥ marche, ce que Gaara contredit.

**Vague 2 de l'OUTILLEUR, nuit du 19/11 (plan `claude/vague-2-taches-2026-11-19` § 2 ; PR #142, #136 étendue, #144)**
- **Lecteur de l'entonnoir (#142)** : `tools/analytics/entonnoir.py`. Il lit l'export de la page Entonnoirs (plusieurs formes, le format n'étant pas documenté par Roblox), une saisie à la main, ou la sortie `[NinjaDuelFirst]` du serveur. Il dit où les nouveaux joueurs partent. Les étapes sont lues dans le jeu (`Matches.FUNNEL`). 15 tests PASS, sur des exports inventés.
  - Vu sur le tableau de bord le 19/11 : aucun événement d'entonnoir ; 0 visite sur 7 jours ; dernière mise à jour du jeu publié le 04/11.
- **Robot de la boucle étendu (#136)** : étape `garderobe` (tous les emplacements, dont les nouveaux) ; test de la collection dans `Loop.spec` (chaque objet a son icône et son modèle) ; quêtes du jour notées « pas encore dans le jeu » ; premier achat comparé à une première séance de 20 min (hypothèse). **Pas lancé ici** (pas de lune).
  - Le même contrôle sans lune : `python3 tools/icons/catalogue.py --gate`. Le 19/11 : 37 objets dont 4 « aucun » ; 33 icônes, 33 modèles dans le jeu.
- **Icônes des nouveaux objets (#136)** : `render_icons.py` lit le catalogue par `tools/icons/catalogue.py` (Shop, puis `Catalog.luau` quand il existera). Il connaît masque, cape et dos (vue de dos pour cape et dos). `--manquantes` ne rend que ce qui manque.
  - Vérifié sur le Mac : les 33 icônes refaites sont identiques au pixel près à celles du 19/11. Les cadrages des nouveaux emplacements ont été essayés sur des modèles existants (`MEDIA/ICONES/essai/vague2-emplacements`).
  - Un modèle qui n'a aucune pièce dans l'emplacement ne donne plus un mannequin nu, mais « sans icône », avec la raison.
- **Essai à deux joueurs (#144)** : `tools/duo/` (enregistreur pour chaque client, rapport qui fusionne les deux). **Joué dans Studio (NATIVE_STUDIO)**, sur une copie LAB de ND-JEU `3516f3d9` (`LAB/loopbot/ND-JEU-duo.rbxlx`), avec de vraies entrées pour le défi, l'acceptation et le retour :
  - Défi → invitation reçue : 0,01 s. Acceptée → choix du combattant aussitôt. Duel **dans la rue** « Legion » (ICHIRAKU RAMEN) 15,6 s plus tard (le choix dure 15 s sans READY). Retour à Konoha 0,65 s après le clic, chacun de son côté de la rue.
  - **Dans Studio, aucun défi ne part** : `Server/Lobby` exige `to>0`, et les joueurs de test ont des UserId négatifs. Contourné pour l'essai par `tools/duo/studio_lobby_patch.luau`, dans le serveur de la copie LAB seulement.
  - **Pas de progression à plusieurs dans Studio** (« Profile id required ») : tous les kits ouverts.
  - **Joueur bloqué sur `Ichiraku.StandRoof`** (11 studs de haut) après des coups de Minato. Plus de 30 s sans bouger malgré des déplacements dans quatre directions. Le corps n'était pas ancré et ne touchait rien.
  - Une bulle TALK de Konoha s'affiche pendant le duel de rue.
  - Le duel en ligne ne compte pas dans l'entonnoir (`not s.online`).
  - **Corrigé par le DEV (#146, intégré le 19/11 à 23 h 40)** : le corps bloqué sur un toit pendant un duel du village (`Combat:unstick`), les UserId négatifs acceptés dans Studio seulement (`Lobby.target`), les invites du village cachées hors de la marche, le duel en ligne compté dans l'entonnoir. `Loop.spec` passe avec lune (4 PASS).

**Corps, bandeau, tenues, 19/11 au soir (DEV ; [AVATAR-001](MASTER_BACKLOG.md))** : François demande de vérifier les tailles, les bandeaux et l'affichage. Mesuré dans Studio sur son avatar.
- **Taille** : l'avatar mesurait 5,10 dans Konoha et 5,96 en duel, contre 6,51 pour les prodiges. Il est maintenant à la taille des prodiges dans le village (6,50) comme en duel (6,37, corps du rig).
- **Corps en duel** : plus d'air au coude ni de pieds au-dessus du sol ; la tête est posée sur le torse.
- **Bandeau** : sur le front, plus sur les yeux.
- **Tenues** : en SmoothPlastic. En Fabric, elles sortaient presque noires.
- **Vérifs** : suite 76 PASS. Vu à chaud dans Studio ; la place reconstruite reste à rouvrir.
- **Le plan pour toutes les discussions** est dans le projet : `claude/plan-vrai-jeu-taches-2026-11-19.md`.

**Robot de la boucle, icônes et parcours dans Studio, 19/11 au soir (OUTILLEUR ; plan `claude/plan-vrai-jeu-taches-2026-11-19` § 4 ; branche `work/tools-loopbot`)**
- **Robot de la boucle :** `tests/Loop.spec.luau` et `tools/loopbot/`. Il joue sur les vrais modules du serveur, pour les trois inspirations : arrivée, inspiration, tenue, première minute jusqu'à un vrai coup sur le partenaire, gains, achat au marché, nœud de l'arbre. Il donne aussi le temps estimé jusqu'au premier coup.
  - **Pas lancé ici** : pas de lune dans cet environnement, son téléchargement a été refusé. La structure et les noms sont vérifiés. Il reste à le passer avec lune avant de l'ajouter à `TEST_RUNNERS`.
- **Icônes :** les 33 objets du catalogue (`tools/icons/renders`), rendus le 19/11 avec Blender 5.2 sur le Mac, à partir des modèles de l'ANIMATEUR (`outfit_models.py`, `fx_models.py`, la gourde de `look_gaara.py`) et, pour les bandeaux, de la géométrie du jeu. Même angle, même lumière, PNG transparents de 512 px. Le manifeste dit quel modèle a fait chaque icône.
- **Vu dans Studio (NATIVE_STUDIO)** sur une copie LAB de ND-JEU `bbcfffb7`, avec de vraies entrées, sur PC puis sur un iPhone 13 simulé :
  - Le parcours : la porte, Lee à 35 studs, sa fiche, HE'S MY INSPIRATION, puis la fiche YOUR NINJA (3 choix et DONE), puis YOUR FIRST DUEL **à la porte**.
  - Le jeu met 0,1 à 0,2 s entre chaque bouton et son effet. Le premier coup arrive vers 25 s avec les hypothèses d'écran du robot (cible : 60 s).
  - Le résultat montre la maîtrise et les Ryō, mais pas le prochain nœud.
  - Sur téléphone :
    - boutons de tenue 31 px, DONE 32 px, SKILL TREE 37 px, LATER 30 px, DUELS et SHOP 42 px ;
    - la fiche YOUR NINJA couvre la moitié de celle de Lee ;
    - SKIP STEP couvre le titre de la consigne.
  - Détail : `tools/loopbot/README.md`. Rien n'a été vu par François.

**La méthode SyphoDev appliquée au jeu actuel, 19/11 au soir (DEV ; [METH-001](MASTER_BACKLOG.md), [§ 15 du guide](../tools/METHODE_SYPHODEV.md))** : François demande de vérifier tout ce qui est en place avec la méthode et d'adapter ce qui ne passe pas.
- **Intégré :**
  - #127, les clips : boucles refermées, sauts d'une image lissés, porte `SyphoClips` ;
  - #128, l'eau du lac Uchiha dans son trou : vu dans Studio, on nage ;
  - #129, un vrai bug trouvé par Selene, la pose du mur qui perdait sa vitesse : porte `SyphoLint` ;
  - #130, outils et résultats.
- **Konoha au prouveur :** 341 toits sur 348 en marchant, aucun piège, rien qui flotte ni ne scintille.
- **Vérifs :** suite complète 76 PASS.
- **Reste, par discussion :**
  - ANIMATEUR : mains dans la tête en garde, deux coups sous le sol, VFX à l'arrêt sur image, maisons à 6 000 triangles ;
  - DESIGN : boutons DUELS et SHOP sous 44 px sur téléphone, contours mélangés ;
  - DEV et ANIMATEUR : décider d'un ou de deux squelettes.

Seul le bain dans le lac a été vu en jeu par l'IA. Rien n'a été vu par François.

**Intégration du 19/11 (DEV ; [METH-001](MASTER_BACKLOG.md))** : la PR #126 est fusionnée sur la référence, sur « intègre » de François. Elle apporte la méthode SyphoDev : skills, agents, outillage, route d'animation et preuve dans Studio. Le runtime du jeu ne change pas (aucun fichier `src/`) et les places sont reconstruites. Vérifs : suite complète 74 PASS avec Lune 0.10.5, quatre builds, isolation, documents et architecture PASS.

**Méthode SyphoDev, 19/11 (DEV ; [METH-001](MASTER_BACKLOG.md), guide [METHODE_SYPHODEV](../tools/METHODE_SYPHODEV.md))** : ses skills et agents sont installés dans `.claude/` pour toutes les discussions, avec des `LOCAL.md` remplis pour Ninja Duel. L'outillage cloud passe par `bash tools/syphodev/setup_cloud.sh`. Les contrôles du setup sont verts. La route d'animation joint-space tourne sur le squelette du jeu : le direct du droit d'exemple passe 4 passes chiffrées, puis il est rendu sur le Mac en 15 s. Reste la preuve dans Studio. Technique et Mac seulement : rien n'est vu par François.

**Intégration du 15/11 (DEV, sans Studio ; [UIDA-003](MASTER_BACKLOG.md), [UIDA-004](MASTER_BACKLOG.md), [HUB-002](MASTER_BACKLOG.md), [STYLE-001](MASTER_BACKLOG.md))**

François (15/11) : « fais tout ce que tu n'as pas encore fait et intègre tout » ; « je veux plus que tu testes dans le studio […] moi je joue et je te dis ce qui va pas ».

- **Dans la branche principale :**
  - PR #115 à #124 : DA v3 sur Konoha, la boutique, l'arbre et le HUD de duel ; face-cam en direct ; parchemin de l'ultime ; 1v1 dans la rue et passants écartés ; caméra devant les maisons ; murs où l'on court ; objets qui cassent, village réparé après le duel ; village 1,3 fois plus grand ; quartier des ruelles et huit lieux de combat de rue ; tenues longues qui suivent les jambes ; aperçu de l'avatar dans STYLE.
  - Les PR des autres discussions : #114 (images du DESIGN dans `assets/ui`, pas encore envoyées sur Roblox), #101 (ANIMATEUR), #85 (OUTILLEUR, F4 spectateur) ; les notes de #103 ; le texte « inspirations » de #109.
- **Vérifié sans écran** : suite complète verte (73 suites), quatre builds, isolation, documents, architecture.
- **Pas vu** : aucun rendu dans Studio. François juge en jouant.

**L'avatar du joueur dans le duel (14/11, branche `claude/avatar-articulations`, [AVATAR-001](MASTER_BACKLOG.md))**
- **Vu dans Studio** (ND-JEU `a8d9fd0`, premier duel d'un nouveau joueur avec Naruto) : le joueur se battait dans le corps de Naruto, pas dans son propre avatar. La console disait « [AvatarBody] no joint Root ».
- **Cause** : Roblox construit maintenant les articulations d'un avatar en AnimationConstraint (mise à niveau des articulations des avatars), sans Motor6D. `AvatarBody.fit` ne trouvait aucun Motor6D et refusait tous les avatars ; le duel retombait sur le corps du prodige.
- **Correction** : `AvatarBody.motorize` remplace chaque contrainte par le Motor6D qu'elle représente (Part0 et Part1 sont les pièces de ses attachments, C0 et C1 leurs repères), avant `fit`. Dans Studio, l'avatar du compte de François (15 contraintes) passe `fit` avec ses 15 articulations.
- **Tests** : `Avatar` 5 PASS (le nouveau échoue sans la correction).
- **Vu dans Studio après la correction** (place `a8d9fd0` avec les modules corrigés poussés à chaud) : nouveau joueur, Naruto pris, YOUR FIRST DUEL, et le joueur se bat dans son avatar (gilet rouge, cheveux noirs) avec le kit de Naruto. Il court et frappe avec les animations du jeu, et la console n'affiche plus « no joint Root ».
- **Pas prouvé** : le duel complet avec l'avatar (pieds, vêtements superposés, objets de kit, effets) et les 8 kits ; une build propre de la branche.
**Parcours nouveau joueur dans Konoha, corrigé dans le code (14/11, branche `claude/konoha-premier-parcours`, [HUB-001](MASTER_BACKLOG.md), [SHOP-001](MASTER_BACKLOG.md))** (utilisateur : « la partie son personnage arbre etc n'est pas encore du tt vu », puis « commence à travailler sur la suite sans l'ordi »). Défauts lus dans le code, l'écran étant pris par un tournage :
- **HUD sous la barre Roblox** : le HUD ignore la marge de Roblox, la case lieu et kit était à y = 18, sous les boutons menu et chat. Tout le haut de Konoha est maintenant placé par `Client/HubLayout` sous la barre (`GuiService:GetGuiInset`), à l'échelle de la fenêtre.
- **Objectif trop long** : une centaine de lettres sur une ligne de 840 px, qui passait sous SHOP entre 1280 et 1366 px de large. Il devient un titre court et, dessous, où aller (`Shared/MastersView.goal`) : les trois maîtres et leur lieu, puis après le premier kit « YOUR FIRST DUEL • TALK TO … » au lieu du surveillant ; le maître du premier duel est signalé à travers les murs. En portrait, un lieu par ligne.
- **Téléphone** : Konoha n'avait ni course au tactile ni aides adaptées, et la carte du maître (490 × 380, taille fixe) couvrait le bouton de saut. Un bouton RUN à gauche du saut verrouille la course, qui s'arrête au repos ; la carte se place à côté ou au-dessus des boutons et la case lieu et la boutique s'effacent le temps de parler.
- **Manette** : aucun bouton de la carte du maître, de la boutique ni de l'arbre n'était atteignable (pas de focus). La carte, la boutique et l'arbre donnent maintenant le focus à leur premier bouton ; B ferme la carte, Y ouvre la boutique ; L3 verrouille la course au lieu de devoir le tenir.
- **Boutique** : les trois premiers kits n'offraient que TRY. Ils ont TAKE IT (le même choix que chez le maître) et le lieu du maître.
- **Tests** : nouvelle suite `HubLayout` (12 tailles de fenêtre, deux hauteurs de barre, clavier, tactile, manette, et le client de Konoha lui-même), `MastersView` +1, `Shop` étendu.
- **Vu dans Studio (14/11, NATIVE_STUDIO, ND-JEU `a9db54c` contre `a8d9fd0`, clavier, émulation HD 720, iPhone 14 paysage et portrait)** : avant, le bouton menu de Roblox couvrait « KONOHA » et l'objectif passait sous la case lieu et sous SHOP (fenêtre de 1334 px et HD 720) ; sur iPhone, l'objectif était caché derrière la case et la boutique, avec les touches du clavier affichées. Après, la case est sous la barre, l'objectif a sa ligne (un lieu par ligne en portrait), le bouton RUN est à côté du saut et les touches du clavier ne s'affichent plus. Parcours joué : E chez Naruto, TAKE HIS KIT, la case passe à « YOUR KIT: NARUTO », le repère et la carte disent « YOUR FIRST DUEL », la carte fermée, l'objectif devient « YOUR FIRST DUEL • TALK TO NARUTO », puis le premier duel se lance.
- **Corrigé après ce passage** : la croix de la carte du maître et la croix de coin des panneaux étaient des cases vides (la police des titres n'a pas « ✕ » : un « X ») ; le bouton RUN est rond ; depuis la porte, le repère du surveillant se posait sur celui de Naruto à travers les murs : il se tait tant qu'un nouveau joueur a un maître à trouver ou son premier duel à faire.
- **Pas prouvé** : la manette (court test par François) ; l'avatar du joueur dans le duel (voir AVATAR-001 : Roblox construit maintenant les articulations des avatars autrement).
**Pieds qui glissent à l'arrêt, FILM10 A9 « immobile » (14/11, branche `claude/pieds-arret-a9`, [MOV-002](MASTER_BACKLOG.md))** (mesure du 14/11 en jeu : 6 → 8 studs en 40 s, pas améliorée par #96 et #98)
- **Cause, trouvée sans écran** (`Client/VelmoraMotionEngine` `authoredFeet`) : un pied debout tient bien le sol, mais un adversaire qui tourne autour, un corps écarté ou une petite dérive le font repartir en pas. Ce pas était un ressort sous une levée de 4u(1-u) : il partait et finissait au ras du sol, et sa longue fin glissait sur le sol. C'était 80 % de la glissade mesurée.
- **Correction** : les pieds debout, ceux d'un cycle lent et ceux d'un pivot font un pas minuté (0,12 à 0,26 s selon la distance). Il part de l'endroit où le pied est posé, se lève avant d'avancer (`Motion.STEP_LEAD`), arrive au-dessus de sa place puis se pose droit. Les coups, les réactions, le bond en arrière, un cycle dépassé par le corps et tout corps emporté à plus de 16 studs/s (`Motion.STEP_CARRIED`) gardent le ressort : un pied tenu au sol par un corps projeté restait loin derrière (genou de Naruto à 50° en une image après son Rendan, dans la suite `Naruto`).
- **Mesuré sans écran** (distance des pieds le long du sol, cinq situations debout de 10 s : adversaire qui tourne en garde et sans, écartement, dérive, garde/neutre) : Gaara 7,3 → 2,2 studs, Minato 5,7 → 1,0, Lee 5,4 → 0,7, Sasuke 5,5 → 1,0. En déplacement (marches 3 à 20 studs/s, pas latéral, arrêts et départs) : 23,7 → 22,0, 26,0 → 16,9, 13,6 → 7,7, 16,9 → 9,4. Quelques cas isolés montent un peu (Gaara marche à 6 : 7,2 → 7,6 ; Sasuke arrêts et départs : 0,1 → 1,0).
- **Tests** : `Film10Feet` 4 PASS (les deux nouveaux échouent sans la correction), `Animation` 32 PASS.
- **Pas prouvé** : rien n'est encore vu dans Studio. À confirmer au ralenti par le CM sur Minato contre Gaara.
**Konoha : le village chargé depuis des modèles envoyés sur Roblox (14/11, branche `claude/hub-maillage`, [HUB-001](MASTER_BACKLOG.md))** (utilisateur : « Fais l'envoi du maillage »)
- **Envoi** : les 38 FBX de l'ANIMATEUR (#97, `tools/blender/hub_fbx.py`) passés par l'importateur 3D de Studio, sur le compte de François. 35 modèles et 141 pièces sont importés ; 3 ont échoué (VillageWall, TreeB, HouseShop_24x20x1, 12 pièces), et ces pièces restent construites sur l'ordinateur du joueur comme avant. `tools/blender/imports/hub/Hub.studio.json`, puis `hub_to_luau.py`, donnent `Client/HubMeshAssets.luau`. Les 141 tailles correspondent au manifeste Blender.
- **Vu dans Studio** (modules poussés à chaud dans ND-JEU `a8d9fd0`) : le village se charge par identifiant (287 pièces, aucune construite sur place). À 3,5 s de jeu tout est déjà en place, contre 7 à 12 s pour la construction mesurée le 14/11. Les couleurs de sommet passent : lanternes rouges, poutres, murs.
- **Reste** : relancer les 3 modèles qui ont échoué.

**Intégration du 12/11 : audit feel DEV (#60) + ANIMATEUR (#56, #58, #59) en une fois** (utilisateur : « intègre tt »)
- **Une seule branche** : #56 (effets : préchargement des images, budget de lumières, charge du Katon), #59 (demande moteur : réactions selon le côté du coup, pas chassés en garde) et #58 (130 clips : éjection et saisie de dos et de côté, pas chassés, pivots, arrivées ; trace des déplacements ; foudre Lightning Beams) sont fusionnées dans `claude/feel-audit-lot2` (#60). Deux conflits, résolus en gardant les deux côtés : `Effects.luau` (budget de lumières + trace et foudre) et `tests/run.sh`.
- **Câblé côté DEV** :
  - les arrivées `F.<Tech>.Arrive` (Lightning Strike de Minato, Lightning Cut de Kakashi) jouent dès que l'état `travel` dit le corps arrivé ;
  - un corps saisi n'est plus ramené face au saisisseur pour les 8 persos qui ont leurs clips de saisie (`ReactionSides.Grabbed`, liste par perso, vérifiée par test). Les 15 autres persos n'en ont pas encore et restent ramenés.
  - les éjections de dos et de côté jouent pour tous les persos, via les réactions partagées de Sasuke.
- **Pas fait** : les pivots (`F.Pivot.*`, un coup lancé à plus de 90°). Ça touche le timing de tous les coups : c'est une demande à part. Le signe de l'angle des coups de côté reste à vérifier en jeu (rapport ANIMATEUR, § 1).

**Fin de l'audit feel du 07/11, part DEV : M2, M1, M3, et l'état des déplacements pour l'ANIMATEUR (12/11, branche `claude/feel-audit-lot2`, [COM-003](MASTER_BACKLOG.md), [MOV-002](MASTER_BACKLOG.md), [MOV-004](MASTER_BACKLOG.md), [audit](../reports/feel-audit-2026-11-07/AUDIT.md))** (utilisateur : « Fin de l'audit feel du 07/11, ta part »)
- **M2, corps l'un dans l'autre** (`Server/Combat` `separate`, `Config.Bodies`) : deux corps debout ne restent jamais à moins de 2,5 studs. Avant, ils étaient écartés de 0,35 stud par image, et une fente contre une fente les laissait à 1,5 stud. Un corps debout sur un corps couché est poussé hors de sa longueur (2,8 studs de part et d'autre de la racine, le long de son regard) ; le corps au sol ne glisse pas. Une esquive et une ligne de rush passent toujours au travers.
- **M1, glissades** (`Server/Motor`, `Server/Combat`, nouveau `Shared/StepSpeeds`) : le reste de course en fin de coup ne retombait jamais. La marche redemande sa vitesse à chaque image, et le calcul ne retirait qu'une fraction fixe de l'excédent ; dans le harnais, Sasuke tenait 16 à 19 studs/s pour un plafond de 14. L'excédent part maintenant de la vitesse réelle de l'image d'avant et retombe en ~0,1 s. La marche de fin de coup et la garde qui recule (jusqu'à 40 studs/s sur un Rasengan gardé) suivent les vitesses de pas que l'ANIMATEUR inscrira ; tant qu'il n'a rien inscrit, les anciennes vitesses restent.
- **M3, victimes retournées d'un coup** : mesuré dans le harnais (combats IA contre IA), le serveur ne retourne jamais une victime pendant une réaction ordinaire. Les retournements en une image venaient de la mise en scène des ultimes (`Ultimates.sequence`). La victime d'un ultime tourne maintenant à 900°/s, comme un corps saisi. Le client joue tout seul les variantes de dos et de côté de Launched, Knockback et de la saisie dès qu'elles existent. Le serveur n'arrête de ramener un corps saisi qu'avec `ReactionSides.Grabbed=true` (à mettre par l'ANIMATEUR, test de cohérence).
- **État des déplacements** (`Combat:travelStart` / `travelArrive`, état du duel `travel`, impacts « travel ») : Lightning Strike, Lightning Cut, Dynamic Entry, le Dieu du tonnerre volant, les pas de chakra et les dashes signature de chaque perso. Chaque déplacement donne son nom, son départ, son arrivée, le temps restant puis le temps depuis l'arrivée (1 s). Un coup reçu en chemin l'arrête.
- **Tests** : 4 nouvelles suites (Spacing, StepSpeeds, ReactionSides, Travel), chacune échoue sans sa correction ; 49/49 PASS.
- **Pas prouvé** : rien n'est encore vu dans Studio. Les rotations brusques du lanceur au départ d'un ultime (jusqu'à 157° en une image dans le harnais) restent : c'est la mise en scène de `Ultimates.start`, hors de cette demande.

**Outil visuel F7 intégré, deux défauts qu'il a trouvés corrigés (08/11, soir, PR #55 puis branche `claude/fix-scar-boundary-camera`, [EMB-004](MASTER_BACKLOG.md), [CAM-002](MASTER_BACKLOG.md), [constats](../reports/visuel-f7-2026-11-08/CONSTATS.md))** (demande de l'OUTILLEUR relayée par l'utilisateur)
- **PR #55 (OUTILLEUR)** : relue et fusionnée (`15e0111`). L'outil F7 n'existe que dans les places debug, QA et FILM ; la place de jeu ne change que par son tampon de commit. Builds refaits proprement : ceux de la PR venaient d'un arbre non commité.
- **Constat 3, cratère dans le ciel** : `Server/WorldReaction` ne dessine plus de marque sur une pièce invisible (transparence ≥ 0,95), comme le mur du bord (`Courtyard.Boundary`) ou la boîte d'un arbre autour de son maillage. L'usure compte toujours : un arbre se fend et tombe comme avant.
- **Constat 7, tronc devant le joueur** (`Client/Camera`) : la caméra fait fondre l'arbre que porte la boîte invisible qui l'arrête, et le fondu du décor teste la ligne caméra–joueur sur toute la hauteur de chaque pièce, plus seulement près de son centre.
- **Tests** : 3 nouveaux tests (Embodiment 1, CameraFeel 2), qui échouent sans la correction.
- **Pas prouvé** : pas encore vu dans Studio (places occupées par d'autres discussions). Le même défaut est possible côté client : les marques au sol des effets (`Client/Effects` `floorUnder`) peuvent tomber sur le mur invisible → besoin-animateur.

**Lot 3 animation « jutsu et éveils » (08/11, après-midi, branche `work/anim-lot3-jutsu`, [ANIM-007](MASTER_BACKLOG.md), [rapport](../reports/anim-lot3-2026-11-08/RAPPORT.md))** (utilisateur : « passer aux animations visuelles des techniques jutsu, éveil »)
- **Audit Studio (ND-DEV)** : les 72 techniques de la bêta lancées et enregistrées ; manques de corps = dashes signature au chakra (aucun état côté serveur, DEV), arrivées des téléportations, sorties de CloneRasengan / CloneThrow / BurstStrike. Les 8 éveils ne se voyaient presque plus après l'entrée. La qualité graphique « Automatique » supprime la plupart des particules sur un Mac chargé.
- **Fait** : `Client/AwakenFX` (l'aspect de chaque éveil pendant tout l'état + son entrée), queue de Naruto en flamme au lieu de billes Neon ; suite headless 45/45.
- **Pas prouvé** : la version finale des 8 éveils n'est pas revue dans Studio (ND-FILM tournait en même temps) ; pas de vidéo.

**Lot 2 animation « la course ninja par personnage » (07/11, 23 h – nuit, branche `work/anim-lot2-locomotion`, [ANIM-002](MASTER_BACKLOG.md), [rapport](../reports/anim-lot2-2026-11-07/RAPPORT.md))** (utilisateur : « Lance la suite »)
- **Fait (clips seulement, moteur DEV non touché)** : 72 clips de course, sprint et marche des 8 persos réécrits par `tools/blender/loco_v2.py` : allure propre à chaque perso + bond ninja (appui court, vol allongé, arc de hanche), cadence gardée au plafond 1,8× pour que le moteur tienne le pied. Glisse du pied posé (moteur réel, headless) : course ~15 % → ~5 %, sprint ~24 % → ~8 %. Suite headless 44/44 (lune 0.10.4 + équivalent local de `FuzzyEq`), `test_build_isolation` 11/11.
- **Pas prouvé** : rien vu ni filmé dans Studio ; l'écart avec la course de Sasuke reste modeste (même capture de base).

**Audit animation et lot 1 « la foulée réelle » (07/11, 16 h – 18 h, branche `work/anim-lot1-foulee`, [ANIM-002](MASTER_BACKLOG.md), [rapport](../reports/anim-audit-2026-11-07/RAPPORT.md))** (utilisateur : « Lance l'audit et la première passe d'amélioration dès maintenant. »)
- **Audit** : 714 clips des 8 persos comparés entre eux ; ND-DEV (`debug @ 0e579bf`) : duel IA Naruto–Kakashi, parcours de déplacement (Naruto, Lee, Kakashi) et de combat. Bon : réactions selon la zone (vu : tête, ventre, éjection, chute), gardes, Light2–4, lourds. Moyen : Light1, DashAttack, Air1, projection, saisie presque identiques entre plusieurs persos (3–13°). À remplacer : course, sprint, saut, réception de Naruto, Kakashi, Minato, Neji, Itachi (et Lee en partie) = ceux de Sasuke (1–2°, même capture Mixamo) ; sprint joué 2,4 fois plus vite que son clip.
- **Lot 1** (`Client/VelmoraMotionEngine`) : la cadence suit la distance que le pied posé couvre vraiment, plafonnée à 1,8 fois le clip ; au-delà le pied tient le sol. Pied posé qui glisse : course 46 % → 10–14 % de la vitesse du corps, sprint ~45 % → 24–34 % (headless). Suite `Locomotion` ajoutée (échoue sur l'ancien moteur) ; `Animation` 32/32 avant et après ; suite headless : mêmes résultats que la référence avec lune 0.10.4 (6 suites tombent sur `CFrame:FuzzyEq`, absent de cette version, avant comme après) ; `test_build_isolation` 11/11.
- **Pas prouvé** : vu à l'œil dans Studio (poussé à chaud dans ND-DEV, non enregistré ; Studio tombé à 13–15 i/s), vidéo (OBS non joignable). Branche non poussée : l'accès en écriture au dépôt n'est pas accordé à cette session.

**Mission « game feel » : audit visuel dans Studio, lot 1 orientation (07/11, 15 h 45 – 17 h)** (utilisateur : « je veux qu'il donne enfin la sensation d'un combat d'anime jouable… des défauts observés dans Roblox Studio, avec des exemples précis »)
- **Audit** ([rapport](../reports/feel-audit-2026-11-07/AUDIT.md)) : trois matchs IA contre IA de 60 s (Naruto–Kakashi, Minato–Itachi, Sasuke–Naruto). Ils ont été joués dans `LAB/repro/ND-FEEL` (copie exacte de ND-DEV), parce qu'une autre session relançait les duels de ND-DEV pendant la mesure. Mesure image par image du serveur (`tools/studio/probes/feel_audit.luau`), captures de la caméra de jeu, vidéo OBS. 3 défauts critiques (coups qui touchent de côté, foule de clones qui cache tout, caméra en l'air et au mur), 5 majeurs (glissades, corps imbriqués, victimes retournées d'un coup, coups dans le vide de l'IA, jutsu de déplacement sans trajet), 4 moyens.
- **Lot 1, orientation** (`45cffb8`, `Server/Combat`, `Server/Brawler`, `Server/BanglaCombat`, `Shared/Config`) : en caméra libre, le corps reste engagé sur l'adversaire pendant un échange au lieu de revenir vers la caméra ; le coup finit son virage dans sa mise en garde ; un coup ne touche que ce qui est devant lui (±60° au lieu de ±87°) ; un corps saisi est ramené en 0,2 s au lieu d'un demi-tour en une image. Mesuré dans Studio (`ND-FEEL-L1`, même enregistreur) : Light1 de Minato sorti à 23° de l'adversaire en moyenne avant, 4° après ; Light2 9° → 4°. `Engagement.spec` : 5 tests, tous en échec sur l'ancien code. Suite headless **43 PASS, 0 échec** (42 + Engagement) ; `test_build_isolation` 11/11.
- **Reste** : les coups aériens, les téléportations et les jutsu sortent encore décalés (Launcher de Minato à 180°, Air2 à 169°) ; glissades ; corps imbriqués ; caméra. Les besoins de l'ANIMATEUR sont listés dans l'audit. Le partage des fichiers DEV / ANIMATEUR est dans le [RUNBOOK § 3 quater](../tools/RUNBOOK_4_DISCUSSIONS.md).
- HUMAN_FEEL PENDING : essai à la vraie manette et à la souris.

**Sharingan intégré dans la référence, places du Mac reconstruites, 12,9 Go de rushes supprimés (07/11, 14 h 27 – 16 h, issue #45, [OPS-004](MASTER_BACKLOG.md))** (utilisateur : « Je veux idéalement zéro test en échec… GitHub doit rester notre référence commune. »)
- **Intégration** : `claude/perception-sharingan` (`8afa3cc`, 10 commits) fusionnée dans `work/dev-45-sharingan` sans réécriture, puis corrigée (`0e579bf`). Les 9 suites en échec diagnostiquées une par une : 5 bugs réels corrigés dans le code (poursuite après lanceur, porte de Lee annoncée deux fois, double traînée d'Itachi, copie de Kakashi qui gardait la case 1 s, copie du Sceau d'absorption de Nagato), 2 défauts du banc de test (pas du harnais = une image ; `LocalTransparencyModifier` des fausses pièces), 3 attendus changés parce que le jeu a changé exprès (foule de 10, anneaux de sceau coupés, traînée de la passe jutsu), raison écrite dans chaque test. Aucune suite désactivée, aucune assertion retirée. Détail : [rapport](../reports/sharingan-integration-2026-11-07/RAPPORT.md).
- **Tests** : suite headless **42 PASS, 0 échec** (avant : 39 + 2 échecs sur la référence, 9 suites en échec sur la branche) ; `test_build_isolation` 11/11. Le système de build de la référence est gardé (quatre profils, `runtimeFingerprint`) ; les places Debug de la branche ne sont pas reprises.
- **Places du Mac** : `PLACES/` reconstruites depuis GitHub au commit `0e579bf`, RUNTIME `aec22310b144` dans les quatre (sha256 JEU `23825dacabb5`, DEV `dcd63c942e27`, QA `86d43be012e8`, FILM `0da1e7c98b43`) ; refermées sans enregistrer, sha256 inchangés.
- **Studio, ND-DEV** (dev hooks, sonde `tools/studio/probes/sharingan_integration.luau`) : foule de Naruto (10 clones, la touche prend un clone à 17 studs) ; Byakugan sur Mirage (réseau dessiné sur Itachi) ; copie de Kakashi (Grande boule de feu copiée et lancée, la case revient au Dragon aqueux) ; ninken (Sasuke tenu) ; foudre dans l'eau (arcs sur la flaque) ; Katon le long du fil (Flamme du dragon) ; Rasengan contre Chidori relâchés ensemble (JutsuClash des deux côtés, les deux projetés, cratère) ; poursuite après lanceur (arrivée 0,35 s, 2 coups en l'air, écrasement, à hauteur du corps).
- **Studio, ND-JEU** : `release @ 0e579bf`, même RUNTIME, ni DevHooks ni outils ; sélection Naruto → PLAY → manche contre Neji aux vraies touches (Rasengan formé, lâché, cratère), aucune erreur dans la sortie.
- **Studio, ND-QA** : la batterie native d'octobre donne **21 PASS / 16 FAIL**. La même place construite **avant** l'intégration (`2a314ff`) donne exactement les mêmes 16 échecs : pas une régression, une batterie restée au prototype à quatre persos ([QA-006](MASTER_BACKLOG.md)).
- **Mac** : règle des rushes appliquée avec l'accord du propriétaire (lots A–G) : 3 063 fichiers, **12,9 Go supprimés**, +11,5 Go libres ; les 11 exports finaux gardés et décodés en entier sans erreur, alias dans `MEDIA/00_CLIPS_FINAUX/`. Règle pour la suite : [RUNBOOK § 3 ter](../tools/RUNBOOK_4_DISCUSSIONS.md). `ND-Test-Sharingan.rbxlx` gardé jusqu'à la fin de la vérification.
- **Reste humain** : essai manette ; juger à l'œil la foule, le choc et la poursuite en partie réelle (HUMAN_FEEL PENDING).

**Issue #45 : une source, quatre places, Mac rangé (07/11, 13 h 25 – 14 h 20, [OPS-004](MASTER_BACKLOG.md), [DEC-035](DECISIONS.md))**
- **Builds** : `build.py --capture` fabrique la place de tournage (Debug + outils de la fabrique CLIPS, portés dans `tools/capture/` depuis `claude/ninja-duel-tutorial-v2` `26008f1` et `media-clips`) ; chaque manifeste porte `profile`, `sourceCommit`, `headCommit`, `sourceDirty`, `runtimeFingerprint` ; Main affiche `[NinjaDuel] BUILD … | RUNTIME … | <profil> @ <commit>`. PR #46 (`69c3159`), `9fdc528` ; `dist/` des quatre profils au build `b64ce82` (runtime `1dfa3dbc4a16` dans les quatre). Suite headless 39 PASS + 2 échecs déjà présents (Chakra « client: marks… », Identity:1169) ; `test_build_isolation` 11/11.
- **Mac** : [inventaire](../reports/mac-local-2026-11-07/MAC_LOCAL_INVENTORY.md) et [résultat](../reports/mac-local-2026-11-07/MAC_CLEANUP_RESULT.md). Tout est sous `~/Documents/NinjaDuel/` : `PLACES/ND-DEV`, `ND-JEU`, `ND-QA`, `ND-FILM` (reconstruites sur le Mac depuis GitHub, mêmes sha256 que `dist/`), `MEDIA`, `BLENDER`, `LAB`, `ARCHIVES` (45 places v22–v39, Clips, passe jutsu, builds d'octobre), `_maintenance` (sha1 de 4 716 fichiers avant/après : 0 perte). Anciens dossiers en alias. Fichiers présents seulement sur le Mac sauvegardés sur la branche `archive/mac-local-2026-11-07`. Suppressions faites l'après-midi avec accord (12,9 Go, entrée ci-dessus).
- **Studio** : `ND-DEV` et `ND-FILM` ouvertes depuis le Mac et jouées (duel IA par `devcall` ; duel lancé par le canal de la fabrique dans FILM), même RUNTIME. `ND-JEU`/`ND-QA` ouvertes l'après-midi (entrée ci-dessus).
- **Non intégré** : `claude/vfx-redesign` (7), reste de `claude/ninja-duel-tutorial-v2` (17). (`claude/perception-sharingan` : intégrée l'après-midi, entrée ci-dessus.) Mode d'emploi des discussions : [RUNBOOK](../tools/RUNBOOK_4_DISCUSSIONS.md).

**Vitesse, chakra, saut, air et sol joués dans Studio ; ponts restants, Flamme du dragon, choc Rasengan/Chidori, Mirage lisibles (7/11, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « Et tout ce qui est vitesse très rapide, infusion de chakra, coup de chakra, saut de chakra, et combat en l'air, et au sol. Il faudrait que tu vérifies ça… avec ce que tu m'as dit d'abord. »)
- **Ponts non vérifiés hier, joués** : Byakugan contre Mirage (Neji voit le vrai corps ; ajouté : éclat de vision du chakra, éclats rouges et fumée quand l'illusion est percée, `Shared/Sight`, `Server/Techniques`, `Server/Matches`, `Client/Effects`) ; la Rotation renvoie les lames (marchait) ; kunai de Minato chargé = kunai de vent qui pousse et ouvre « E / SPACE – CHASE » (marchait) ; l'IA se sert rarement du fil et jamais du choc (non changé, voir plus bas).
- **Flamme du dragon** (`Server/Techniques`, `Server/ChakraCombat`, `Client/ChakraFX`) : le feu courait le fil en 0,1-0,2 s, invisible à vitesse réelle → 34 studs/s, durée 0,25-0,65 s selon la distance ; la tête virait au brun et se lisait comme de la fumée en plein jour → elle reste couleur flamme, un cœur lumineux à l'avant, la lumière plus forte. Vu en plein parcours : un feu orange qui remonte le fil jusqu'à Naruto.
- **Rasengan contre Chidori** (`Server/Interactions`, `Client/UltimateFX`, `Server/Brawler`, `Server/BodyState`, `Server/Techniques`) : l'explosion tombait à l'instant du contact → 0,4 s de **frottement** d'abord (les deux tenus, sphère bleue qui tourne contre les arcs du Chidori, étincelles, son), puis l'explosion et les deux projetés. Après le choc l'écran disait « CHIDORI MISSED • PUNISH » : un coup qui a rencontré l'autre n'est plus compté raté (`clashedAt`). Vu : « RASENGAN • CHIDORI • CLASH », aucun « MISSED ».
- **Mirage** (`Client/Presentation`) : le vrai corps derrière l'illusion était trop visible (0,55) → 0,82.
- **Vitesse très rapide** : encre de vitesse pour les yeux normaux, écho rouge pour le Sharingan — vus, marchent.
- **Charge de chakra** (`Client/ChakraFlowFX`) : chargé ou non, le corps se ressemblait (une étincelle de temps en temps). Maintenant un **contour de la couleur de la nature qui respire** et une teinte légère sur tout le corps ; Sasuke crépite (deux arcs à la fois, plus souvent) ; **Lee** : vapeur épaisse, gouttes, sol frappé (avant : rien de visible) ; **Naruto** : les anneaux de vent n'apparaissaient jamais — un `Rate` bas est coupé par la qualité graphique : anneaux émis à la main, sarcelle lisible sur le sable ; **Neji** : contour bleu plus franc (le bleu pâle disparaissait sur ses habits blancs), points de chakra plus denses. Vus tous les quatre.
- **Coup de chakra** (`Server/Brawler`, `Server/Matches`, `Client/ChakraFlowFX`) : le courant du Chidori Nagashi durait 0,23 s (la frappe en cours disparaît en récupération) → la nature reste jusqu'à la fin du coup (0,47 s mesuré) ; à l'impact de foudre, le courant crépite sur le corps tant que le serveur le tient (0,4-0,5 s, arcs plus épais). Les coups chargés frappent plus fort (signatures nommées : CHIDORI NAGASHI…). Vu.
- **Saut de chakra** : +25 contre +17,9 sans charge ; **dash de chakra** au sol (ruée) et en l'air (poursuite) — vus. Le saut consomme la charge : un dash aérien demande une seconde charge (normal).
- **Combat aérien** : lanceur → poursuite → coups en l'air → écrasement final, vu. **Itachi ratait ses deux coups en l'air à chaque essai** (contrat « air » FAIL 3 fois sur 3, mesuré à la main : il finissait 5 à 8 studs sous Lee). Deux causes : la poursuite se disait « arrivée » à 4,5 studs sous un corps qui montait encore à 25 studs/s et s'arrêtait là (`Server/Brawler.chaseArrived` : arrivée seulement près du sommet, montée ≤ 12 au lieu de 30) ; son lanceur poussait le corps à ~23 studs/s à l'horizontale (`Shared/Fighters` Itachi `Launcher.impulseZ` 20 → 10). Après : PASS (voir les contrats). **Au sol** : prise/projection, lourd, enchaînement, route de côté, vus.
- **Contrats des 8 du bêta** (`Server/DevHooks` : le KO de test ignorait le DamageScale 0,6, tous échouaient au « reset ») : reset OK pour les 8. Minato, Neji, Sasuke, Lee, Naruto, Kakashi PASS ; Itachi PASS après la correction de la poursuite. Gaara « guard » FAIL (son bouclier de sable absorbe avant la garde ; en jeu il se défend).
- **Non changé, à décider** : combo aérien peu payant (7 coups ≈ 17 dégâts, échelle ×0,35) ; l'IA ne se sert presque jamais du fil ni du choc ; l'encre de vitesse se lit comme des gribouillis noirs et Lee rapide reste peu visible.
- **Tests** : `ChakraFlow.spec` (le courant tient la récupération ; la nature suit le coup jusqu'au bout, pas le suivant), `AirCombat.spec` (pas d'arrivée sous un corps qui monte vite), `Phase4.spec` (choc marqué sur les deux), `Interactions.spec` (frottement puis explosion), `Chakra.spec` (Flamme du dragon plus lente). **Suites headless non lancées** (pas de luau/lune). `tools/check_architecture.py` plante sur un fichier Python hors Ninja Duel (`raise=` en argument), pas lié. HUMAN_FEEL PENDING : `ND-Test-Sharingan.rbxlx`.

**Les ponts entre jutsu, vérifiés dans Studio un par un (6/11, jusqu'à 20 h 10, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « les 4 ponts que t'as dit ne sont pas réellement au point, c'est faux : la foudre ne va pas dans l'eau, le katon ne suit pas les fils de Sasuke, etc. »)
- **Erreur reconnue** : j'avais affirmé, à la lecture du code seulement, que ces interactions existaient. Mises en jeu dans Studio, plusieurs ne marchaient pas pour un joueur. Ci-dessous ce qui était cassé, ce qui est corrigé et vu, et ce qui marchait déjà (vu aussi).
- **Foudre dans l'eau** (`Server/Interactions`, `Client/ElementFX`, nouveau) : le Dragon aqueux projetait la cible à ~15 studs de sa flaque, la règle « foudre sur un corps dans la flaque » ne se déclenchait jamais. Maintenant : un corps touché par l'eau est **trempé 6 s** (il dégoutte) ; la foudre sur un corps trempé est conduite (×1,5, tenu 0,8 s) ; la foudre qui touche la flaque (un coup de foudre sur quelqu'un dedans, un Chidori / Lightning Blade chargé ou lancé en se tenant dedans) **électrise toute la flaque** : chacun dedans prend 6 et 0,6 s d'étourdissement, les clones dedans disparaissent ; une décharge par flaque toutes les 1,4 s. Vu : Sasuke trempé + Lightning Cut → conduit, 15 dégâts, arcs sur son corps ; Lightning Blade chargée dans la flaque → Sasuke électrocuté, arcs sur toute la flaque.
- **Katon le long des fils** (`Server/Techniques`, `Server/ChakraCombat`, `Server/Combat`, `Client/ChakraFX`, `Client/Effects`) : trois défauts. (1) Le HUD disait « WIRED • **1** = DRAGON FLAME » alors que la touche 1 est la Fleur de phénix : on lançait des fleurs à côté du fil, seule la 4 marchait → les **deux Katon (1 ou 4)** lancent la Flamme du dragon sur un corps lié, et le message nomme les vraies touches (« 1 OR 4 »). (2) Le feu explosait sur le corps à l'instant du souffle → le feu **court le long du fil** de la main au torse (60 studs/s), le fil rougit derrière lui et part en cendre, le corps reste lié jusqu'à l'arrivée ; le fil restait lâché dès le départ (`wireVictim` vidé trop tôt), corrigé. (3) Deux lignes partaient de sa main (le fil et un vieux trait « Binding ») et le feu n'en suivait qu'une → le trait est masqué quand le fil est dessiné. Vu : un seul fil, le feu le parcourt avec sa courbe, « KATON • DRAGON FLAME » à l'écran.
- **La foudre le long du fil** (chakra + outil, fil tenu) : marchait (dégâts, prolongation) mais se lisait comme un fil blanc → des arcs électriques courent du poing au corps pendant 0,5 s. Vu.
- **Feu contre Wind Cut** (`Server/ChakraTuning`, `Server/ChakraCombat`) : la Grande boule de feu et le Wind Cut de Minato se traversaient (« deux jutsu ne s'annulent jamais »). Le feu se nourrit du vent : la boule avale le croissant et grossit (+ dégâts). Vu : Itachi intact, la boule plus forte touche Minato. `Chakra.spec` mis à jour (l'ancien test exigeait qu'ils se traversent).
- **Rasengan contre Chidori** (`Server/Brawler`, `Shared/Config`) : la règle existait mais demandait que les deux coups partent à 0,07 s près, impossible en vrai. Fenêtre des deux jutsu : 0,35 s. Vu : relâchés ensemble → explosion, les deux projetés, onde au sol.
- **Les Portes de Lee** (`Server/Techniques.gateStep`, `Server/Matches`, `Client/LeeFX`) : les portes s'ouvraient une à une côté serveur (vitesse, dégâts, coût en vie) sans que rien ne le dise. Chaque porte s'annonce (« GATE 2 • GATE OF HEALING OPEN »… jusqu'à la 5e, l'adversaire voit « LEE • … »), éclat vert sur lui, sol fissuré dès la 3e ; rougeur de la peau et vapeur qui montent avec la porte. Vu.
- **Messages muets** (`Client/UI`) : le HUD n'affiche que certains mots ; vapeur, eau, trempé, Flamme du dragon, portes, invocation, changement de corps étaient filtrés. Ajoutés.
- **Vus, marchaient déjà** : vapeur (boule de feu contre Dragon aqueux : nuage, personne ne voit, aucun dégât) ; Tsukuyomi (monde rouge et noir, Naruto lié) ; Marque maudite (yeux, flammes noires sur le corps) ; chakra de Kyûbi (yeux fendus, moustaches, flammes rouges) ; sceaux de Minato (kunai plantés avec la formule au sol et le faisceau, Dieu du tonnerre volant au dernier sceau à 13 ans, au choix du stick en Éclair jaune avec sceau de retour) ; genjutsu Mirage d'Itachi (image pleine, vrai corps estompé derrière).
- **Tests** (`Interactions.spec`, `Sasuke.spec`, `Lee.spec`, `Chakra.spec`) : trempé, flaque électrisée, fenêtre des jutsu, touche 1 sur le fil, portes annoncées, feu qui mange le vent. **Suites headless non lancées** (pas de luau/lune). HUMAN_FEEL PENDING : `ND-Test-Sharingan.rbxlx`.
- **Vu, non corrigé (rendu, confié à un autre)** : flaque bleue très « dessin animé » ; poignées des kunai de Minato minuscules à distance ; l'éveil de Lee reste discret entre deux portes.

**Perception : les chiens ninja de Kakashi sortent du sol (6/11, 19 h 35 – 20 h, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « Vas y », puis « continue sur cette voie avec les autres jutsus que tu as listés »)
- **Serveur** (`Server/Hounds`, `Server/Bodies`) : Summoning: Tracking Fang n'est plus un projectile au sol : une meute de 4 ninken (corps légers `hound`) plonge dans le sol aux pieds de Kakashi, creuse jusqu'aux jambes de l'adversaire (aucun coup ne les atteint sous terre : `buried`), jaillit et mord : 4 de dégâts et le corps est tenu 1,1 s (lien de famille « houndpack », ce sont les chiens qui le tiennent), puis chacun part dans sa fumée. S'il a esquivé ou sauté, la meute le poursuit 2,2 s et le premier chien à portée le mord (0,7 s). Hors du sol, un coup renvoie un chien. Réglages `Fighters.Copycat.Bodies.hound`.
- **Client** (`Client/HoundFX`, `Client/BodyViews`) : quatre chiens construits dans le jeu (Pakkun petit et beige, puis gris, brun, noir ; bandeau de Konoha au front ; pattes articulées qui courent), cachés sous le sol pendant qu'ils creusent (une traînée de poussière court au sol), sortie en saut, morsure arc-boutée la tête qui secoue ; poussière qui jaillit, éclat de la morsure, fumée au départ.
- **Vu dans Studio** (Kakashi contre Sasuke) : creusement 0,35 s sur 14 studs, sortie et prise de Sasuke (Bound, 3 PV), deux chiens devant et deux derrière ses jambes, 1,1 s, puis départ ; aucune erreur. **Corrigé en le voyant** : à hauteur de genou les chiens disparaissaient sous ses jambes (agrandis, écartés à 1,6) ; le bandeau posé sur la tête faisait chapeau. IA contre IA 30 s : l'IA de Kakashi lance la meute (esquivée). `Kakashi.spec` : test de la meute.
- **Vu, non corrigé** : les chiens sont faits de formes simples (boules, pattes en bâtons) : un vrai modèle Blender serait la suite.

**Perception : le Sharingan de Kakashi copie (6/11, 19 h – 19 h 35, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « Kakashi : le Sharingan qui copie », puis « Vas y »)
- **Règle** (`Server/Copy`) : un jutsu lancé devant Kakashi (il lui fait face à 60° près, à vue, à 36 studs au plus, pas pendant un coup reçu) est copié dans sa case 1 (celle du Dragon aqueux, « sa première copie ») pour 15 s ou un lancer ; il le lance comme son propriétaire (la technique d'origine, son coût, sa recharge). Découvert (éveil), l'œil copie sous n'importe quel angle. Ne se copient pas : les jutsu Hyuga, le Rasengan (pas de signes), la formule de Minato (sceaux, Dieu du tonnerre volant, barrière), les lectures d'un autre Sharingan, les poids et le Lotus de Lee, une technique lancée en courant. Une foule copiée (Multi Shadow Clone de Naruto) fait 10 Kakashi, et la même touche prend un de leurs corps (`Bodies.tuning` emprunte les réglages du propriétaire).
- **Écran** (`Client/CopyFX`, `Client/Effects`, `Client/UI`) : pendant la lecture, un regard rouge fin part de l'œil de Kakashi vers les mains du lanceur et s'efface en chemin, trois tomoe tournent autour de l'œil, éclat rouge ; ses yeux restent en Sharingan tant qu'il tient une copie (l'adversaire voit qu'il a son jutsu) ; la case 1 affiche le jutsu copié en rouge, « COPY • 26 CHAKRA ». Studio uniquement : `workspace.NDCopyHold` = secondes garde la lecture à l'écran (tournage).
- **Vu dans Studio** : Itachi lance la Grande boule de feu → copiée (case 1 « GREAT FIREBALL • COPY »), Kakashi la relance (12 de dégâts à Itachi) ; Naruto lance la foule → Kakashi la copie, 10 Kakashi encerclent Naruto face à ses 10 clones (20 corps dessinés), la touche reprend un corps derrière Naruto. **Corrigé en le voyant** : le regard en rayon épais faisait laser → faisceau fin qui s'estompe ; la case lâchait la foule copiée avant la sortie du premier clone. IA contre IA (Kakashi contre Itachi, 40 s) : 1 copie (Shadow Shuriken), relancée. Aucune erreur en console. **Suites headless non lancées** ; `tests/Kakashi.spec.luau` ajouté (dans `run.sh`).
- **Vu, non corrigé** : la Grande boule de feu laisse au sol une grande étoile noire à pointes (trace de brûlure) qui rappelle les étoiles d'impact 2D ; les deux yeux de Kakashi passent en Sharingan (un seul dans le manga).

**Perception : le vrai multiclonage, une foule dont on prend n'importe quel corps (6/11, 18 h 30 – 19 h, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « pour le multiclonage, il envoie une foule ; on peut prendre le corps de n'importe quel clone » ; « Go »)
- **Serveur** (`Server/Legion`, `Server/Bodies`) : Multi Shadow Clone (40 chakra, recharge 18 s) fait une foule de **10 clones serveur** (corps légers, plafond `Crowd` à part du plafond de 2 des clones simples, qui la rejoignent). Ils sortent en vague de fumée autour de Naruto, marquent un temps, puis courent encercler l'adversaire : un anneau intérieur à portée (4,3 studs) qui tourne dans un sens, un extérieur (7,4) dans l'autre. Un chef d'orchestre : un coup à la fois (crochet, direct, crochet, coup de pied qui repousse ; un coup sur quatre vient de l'anneau extérieur en courant), toutes les 0,4 à 0,6 s, du clone le plus dans le dos de l'adversaire, préparation visible 0,18 s, et un souffle de 0,85 s après un coup qui touche (pas d'enfermement) ; la foule se retient quand Naruto frappe lui-même. Chaque clone tombe d'un coup (un coup large ou un dôme en efface plusieurs) ; la foule s'efface en vague après 9 s.
- **Prendre le corps d'un clone** : la même touche, foule dehors (le HUD l'affiche « TAKE A BODY • 6 CHAKRA ») : Naruto et le clone échangent leurs places ; sans stick, le clone le plus dans le dos de l'adversaire ; avec le stick, le clone dans cette direction. 6 chakra, 0,6 s entre deux, sans toucher la recharge de la foule ; possible en neutre, en garde ou en récupération, pas pendant un coup reçu. Client : traînée de chakra bleue d'un corps à l'autre, éclat aux deux bouts. `Combat` : crochet générique `recast` (une technique dont l'ouvrage est dehors répond elle-même à sa touche) et `view` (ce que la case affiche).
- **Client** (`Client/BodyViews`, `Client/NarutoFX`) : copies du modèle préparées d'avance, une par image (une copie coûte 2,5 ms ; poser 10 clones 0,3 ms par image, mesuré dans Studio) ; un clone entre l'objectif et le corps du joueur s'estompe ; une fumée sur trois est sonore dans la vague. Les 6 leurres décoratifs de l'ancien multiclonage sont retirés.
- **IA** : Naruto garde son chakra pour la foule la moitié du temps, la lance à mi-distance, puis prend de temps en temps le corps du clone derrière l'adversaire. Vu en IA contre IA (Naruto contre Sasuke) : 2 foules, 4 changements de corps, 9 clones dissipés par Sasuke.
- **Vu dans Studio** (Naruto contre Sasuke, Neji contre Naruto) : foule de 10, anneaux à 4,2 / 7,3 studs mesurés, un seul clone en préparation à la fois, Sasuke touché ; changement de corps sans stick (derrière Sasuke) et au stick (dans la direction) ; traînée créée ; fondu du clone dans l'axe de l'objectif ; Byakugan de Neji : le vrai Naruto en verre avec son contour derrière la foule opaque. Aucune erreur en console. **Suites headless non lancées** (pas de luau/lune) ; `Naruto.spec` réécrit pour la foule et le changement de corps. HUMAN_VISUAL/FEEL PENDING : `ND-Test-Sharingan.rbxlx`, Naruto, technique 3 puis 3 encore.
- **Défauts vus, non corrigés** : la foule serrée cache l'adversaire au centre vu de loin ; les clones n'ont pas le contour sombre du vrai corps (indice involontaire, comme l'ombre) ; les cheveux des clones voisins se chevauchent dans l'anneau.

**Perception : la vision du Byakugan (6/11, 19 h – 21 h, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur : « pour le Byakugan, on voit des 1, 2, 3 pop sur le truc, c'est super moche ; lui, on voit vraiment les vaisseaux du chakra »)
- **Règle partagée** `Shared/Sight.chakraSight` : la Perception de Neji (buff de type `byakugan`) ou un éveil d'un perso `def.Byakugan` (Neji, Hinata) ouvre la vision.
- **Client** `Client/ByakuganFX` (couche `step` d'Effects) : le monde perd un peu de couleur (ColorCorrection `ByakuganSight`), l'adversaire devient du verre (transparence locale ,72) et son réseau de chakra se dessine dedans : 5 chaînes (dos, bras, jambes) en faisceaux bleus courbes, 10 perles par chaîne, 16 impulsions qui circulent, 8 tenketsu ; contour visible à travers murs et arbres (Highlight `ByakuganOutline`). Plein de chakra = veines vives et flux rapide, vide = terne. Préparation d'un jutsu (canalisation, signes, charge, chakra infusé) = le réseau s'embrase et le flux accélère ×2,4. Points fermés par Neji = nœuds noirs, la chaîne qu'ils nourrissent s'éteint ; fermeture grave = réseau entier noir. Un clone ou une image n'a pas de réseau : le vrai corps se distingue. Studio uniquement : `workspace.NDSight = "byakugan"`.
- **Retiré** (`Client/IdentityFX`) : les chiffres « 2, 4, 8… 64 » qui popaient (panneau `PalmCount`) et les pastilles `TenketsuMark` ; il reste l'anneau sous Neji à chaque palier et la lueur de contre.
- **Vu dans Studio** (Neji contre Naruto et Sasuke, caméra de côté) : vrai Naruto en verre avec son réseau, clone opaque sans réseau ; réseau de Sasuke ; réseau scellé après les 64 Palms (sonde : 1 point sombre) ; aucune erreur en console. **Suites headless non lancées** (pas de luau/lune) ; `Identity.spec` mis à jour (réseau, contour, fin du buff, pas de réseau vu par Itachi). HUMAN_VISUAL PENDING : `ND-Test-Sharingan.rbxlx`, Neji contre Naruto, technique 4 « Byakugan: Perception ».
- **À venir** : vrais clones de masse (8 à 15 corps serveur, prendre le contrôle de n'importe quel clone) ; le moteur ne gère aujourd'hui que 2 corps par duel.

**Perception : le Sharingan contre la vitesse (6/11, 17 h 50 – 19 h, branche `claude/perception-sharingan`, pas de nouvelle version)** (utilisateur, devant les vidéos d'un jeu Naruto concurrent : « leur Sharingan sert à quelque chose ; un truc qui va trop vite, on le voit avec le Sharingan »)
- **Règle partagée** `Shared/Sight` : une technique ou un éveil marqué `Unreadable` (Lee « Remove the Weights » et « Eight Gates », Minato « Yellow Flash ») rend le corps illisible tant qu'il frappe, esquive, fonce ou court vite (≥ 11 studs/s). Le Sharingan le lit (`def.Sharingan` : Itachi, Sasuke ; Kakashi seulement découvert).
- **Client** `Client/PerceptionFX` (couche `step` d'Effects) : pour des yeux normaux, le corps adverse (pièces, visage, auras) n'est plus dessiné ; à sa place, 56 traits d'encre noire (Neon noir) qui bouillonnent 20 fois par seconde sur le corps et sur sa trace. Pour le Sharingan : corps net, 4 images rémanentes (cramoisi → indigo) et, dès la préparation d'un coup, un fantôme rouge là où il va arriver. Studio uniquement : attribut `workspace.NDSight` = `normal` / `sharingan` / `off` pour filmer.
- **IA** (`Server/AI`) : sans Sharingan, elle ne voit pas la préparation d'un coup rapide (pas de menace notée, lectures ×0,3) ; avec, elle réagit en 0,6× son temps de réaction.
- **Vu dans Studio** (place de clips intégrée, Naruto et Itachi contre Lee en Eight Gates, caméra de côté) : encre pour Naruto, images rémanentes et fantôme rouge pour Itachi (sonde : fantôme visible 48 images sur 181 pendant ses coups) ; aucune erreur en console. **Non mesuré** : l'effet sur les duels IA contre IA. **Suites headless non lancées** (pas de luau/lune dans le conteneur). HUMAN_VISUAL/FEEL PENDING : `ND-Test-Sharingan.rbxlx`.
- **À venir** (même logique, analyse `analyse-compte-piercevile-2026-11-06` du projet) : vision du Byakugan (réseau de chakra au lieu des chiffres), vrais clones de masse.

**Mission FEEL (issue #44) puis audit de fluidité (5/11, 19 h – 23 h 55, ND-Test-travail, pas de nouvelle version)**
- **FEEL** : rapports [AVANT / APRÈS](../reports/mission-feel-2026-11-05/APRES.md) ; caméra au mur et au lanceur, appuis en retard joués (jusqu'à 1 s), refus toujours signalés par une ligne discrète, appuis comptés vers AnalyticsService (`42939bd`, `8be877c`, `f112cc6`). Coups qui touchent : arrêt sur coup côté client, flash, objectif, son (`daff77d`). HUMAN_VISUAL_FEEL PENDING (partie à la manette).
- **Audit de fluidité, sans correctif** : [rapport](../reports/fluidity-audit-2026-11-05/RAPPORT.md), 8 duels IA contre IA, les 8 persos. Performance correcte (16,7 ms par image, coût du jeu < 5 ms au 95e centile) et 0 coup vu en retard. Ce qui casse : 1) le tracé dessiné saute à chaque paquet (4 à 7 fois plus de cassures de vitesse à l'écran que sur le trajet serveur) ; 2) le corps pivote en une image (orientation du joueur prise au dernier paquet, sans interpolation, et `lookAt` directs côté serveur) ; 3) les jambes, écrites sans plafond quand le pied est planté, sautent de 89 à 170° au départ des coups de pied de Lee ; 4) les coupes des cinématiques de jutsu (voulues, à trancher). Sondes `tools/feel/fluidity_*`.
- **Corrections de l'audit (6/11, nuit, sans Studio, à la demande de l'utilisateur)** : fondu de trajectoire à chaque paquet (projective velocity blending, 66 ms) au lieu du saut ; orientation portée par la vitesse de rotation envoyée par le serveur (`turn`) et fondue à 1 500°/s au plus ; jambe plantée plafonnée quand elle changerait de plus de 50° en une image ; corps tenu au bord de l'arène sans téléportation déclarée. Tests headless : `Animation.spec` (à-coups 54 → 14 studs/s au 90e centile, pivot 176° → 32°, genou de Lee 114° → moins de 55°) et `Fluidity.spec` ; suite 41/41. **Vérification Studio et manette PENDING** ; coupes des cinématiques (n°4) à décider par l'utilisateur.
- **Vidéo 01 Lee contre Itachi** : prises dirigées prêtes (`c8d6596`) ; tournage bloqué (OBS enregistre un écran noir depuis son redémarrage).

**v39 (test, non publiée) : lot « touches PC et manette » et caméra (5/11, 1 h 15 – 2 h)** (utilisateur, après sa partie à la manette : « l'ergonomie des touches c'est pas encore ça » ; « pour la partie caméra elle est vraiment pas bonne, on sent qu'elle bascule entre 2 » ; gênes cochées : esquive / substitution, jutsu et signes, garde / saisie / chakra / kunai, caméra / sprint / verrouillage)
- **Ce que montrait sa partie (v38, journaux d'entrées)** : R3 rappuyé à chaque manche (le verrouillage revenait en libre à chaque manche) ; 13 appuis sur ○ en 22 s pour l'étape « s'échapper » (la consigne disait D-pad →, la substitution ne sortait que dans les 0,12 premières secondes d'un coup léger de 0,27 s) ; L2 seul 26 fois ; « REACTING » sur 147 pressions refusées ; 59 R1 pour 320 □.
- **Caméra** : le verrouillage reste le choix du joueur d'une manche à l'autre ; libre ↔ verrouillé et les cadrages (lanceur, poursuite, mur) glissent au lieu de basculer (cadres aériens plus proches du cadre au sol) ; à la manette (et au tactile), la caméra libre garde l'adversaire dans une zone de 22° toute seule, le stick droit l'emprunte et elle revient en 0,6 s ; à la souris, l'aide s'installe en douceur. `tests/CameraFeel.spec.luau` (l'ancien code échoue 4 tests sur 5). Studio, manette simulée contre Lee facile : en libre, rotation max 80°/s, adversaire à moins de 31° du centre la plupart du temps.
- **Substitution** : ○ / Q pendant un coup au sol = la substitution pendant 0,35 s après le contact (joueurs seulement ; l'IA garde ses temps) ; la consigne du tuto dit ○ et compte aussi la sortie de garde ; une pression refusée pendant un coup affiche « HIT • ○ TO ESCAPE » (vu dans Studio), BOUND / WIRED nomment la même touche.
- **Accords manette** : R1 + L1 = l'ultime seul, à l'appui, dans les deux ordres (la garde n'est lâchée que barre pleine, et revient) ; jutsu de signes = L2 + R1 + □ △ ○ × (plus de page qui lâchait la garde ou brûlait la barre). Rangée des jutsu : symbole du bouton sur le sceau, « R1 + » devant, allumée quand R1 est tenu ; L2 (ou Z) tenu seul : la rangée montre les coups de chakra du perso (vu : Minato □ SEAL STRIKE, △ RASENGAN, × CHAKRA LEAP, ○ FLYING THUNDER GOD, R2 CHAKRA KUNAI).
- **Textes** : « CHAKRA • CHAKRA » / « CHAKRA • LIGHT1 » → « CHAKRA » / « CHAKRA • STRIKE » (vus) ; « NEEDS A SEAL / TARGET » coupé → « NEEDS A SEAL » (vu) ou « OUT OF RANGE » ; « 2 TO FOLLOW » traduit à la manette ; une manette sur un Mac AZERTY ne voit plus ses consignes déformées ; aide, feuille des contrôles, tuto et NativeQA suivent les nouveaux accords.
- **À valider par l'utilisateur à la manette** (demandé) : la caméra ne bascule plus ; la substitution sort quand il la veut. Studio : le contrôle de dev reste bloqué par « Capabilities: Network » (tests à la vraie entrée simulée).
- Suite 40/40 ; commit `4b597d1`.

**v38 (test, non publiée) : les trois défauts restants de la v37, et l'interrupteur d'effets (5/11, 0 h 30 – 0 h 50)** (utilisateur : « pas encore corrigé + lot 3 »)
- **Mur** : en reculant contre le mur de l'arène, le perso ne grimpe plus (il grimpait, retombait, se retournait vers sa visée et regrimpait). Rejoué dans Studio : S tenu 5 s contre le mur, il reste au sol, face à l'adversaire.
- **Caméra libre** : laissée tranquille (ni souris ni stick droit depuis 0,9 s, aucun déplacement), elle ramène l'adversaire au bord du cadre, à 110°/s au plus, et jamais pendant que le joueur dirige. Rejoué contre l'IA facile en mouvement, joueur immobile : adversaire à l'écran 11 s sur 11.
- **Panneau des consignes** : à gauche, sous la jauge du joueur. Il ne cache plus les barres ni le partenaire.
- **Lot 3 : interrupteur d'effets** (feuille des contrôles, EFFECTS FULL / LOW). En LOW, les particules passent à 35 %, la teinte d'écran disparaît et la secousse est réduite (×0,4). Plafond de 110 sprites vivants.
- **Touches PC et manette** : test manette demandé à l'utilisateur (5 gestes, sur la v37). Nouveau lot ajouté au plan.
- Suite 39/39.

**v37 (test, non publiée) : B1 lots 1 et 2, vus dans Studio (04/11, 23 h 50 – 5/11)** (DEC-034 revue ; utilisateur : « relis bien tt ce qu'il a dit avant de poursuivre », puis « fais les test en visu »)
- **Première minute (lot 2)** : le premier roster n'a que PLAY et les persos (ALL MODES ouvre le reste). PLAY → quatre consignes avec le rival de l'histoire comme partenaire (bouger, trois coups, esquive, signature = jutsu 2), puis un vrai duel contre l'IA facile. Le HUD du premier duel ne montre que la signature. Vu dans Studio (Sasuke contre Gaara, clavier AZERTY : « ZQSD », « Direction + A ») : les quatre consignes passent, le Chidori se forme, se lâche sur Gaara (cratère, projection), puis le duel commence ; résultat, REVANCHE en grand ; retour au roster complet. Mesures : `[NinjaDuelFirst]` et l'entonnoir Roblox (« LogOnboardingFunnelStepEvent event fired » dans Studio).
- **L'IA à trois niveaux (lot 1)** : facile par défaut (bouton AI LEVEL sur le roster complet), facile → normale → difficile dans le tournoi. Sim : en réaction 5–13 % du temps en facile, 11–17 % en normale ; tout blocage de plus de 2,5 s vient de l'ultime de l'IA. Studio, premier duel en facile, joueur immobile : 54 PV les 15 premières secondes, puis 14 sur les 15 suivantes (B0, IA normale : 107 en 15 s) ; l'IA facile garde son ultime pour quand elle perd (elle ouvrait la manche 2 avec : 48 PV).
- **Caméra (lot 1)** : au mur, l'objectif ne se colle plus sur la tête (vue par-dessus l'épaule, corps estompé, adversaire dans le cadre) ; plus d'avance vers l'objectif en reculant ; pendant l'intro de manche le corps ne se retourne plus (0° au lieu de 91–170°).
- **Relectures Roblox** : sécurité (actions du tournoi limitées, DND, sièges du serveur de duel), performance (auras et états des anciens corps libérés), interface (bouton FERMER sur la feuille des contrôles).
- **Animations Blender** des sept autres (105 clips) intégrées ; vues en jeu : Earth Wall, Earth Dragon et sabre de Kakashi, Chidori. **Corrigé en le voyant** : la crépitation d'un Chidori restait à l'endroit de la main du duel précédent.
- **Encore vu, pas corrigé** : en mode libre, au mur, l'adversaire sort du cadre ; poussé contre le mur, le corps alterne face au mur / face à l'adversaire ; le panneau des consignes couvre le bout des jauges ; l'avertissement « invalid GuiObject » ; les persos du roster en silhouettes sombres dans la capture Studio (à vérifier dans le jeu publié).
- Suite 39/39. Pas publiée : B1 continue (lot 3, signatures Sasuke et Minato).

**v36 publiée sur Roblox (04/11, 23 h 10)** (DEC-033 : B0 d'abord, publication ensuite ; « vas-y » de l'utilisateur)
- v36 = v35 + les corrections du passage B0 (HUD tactile qui recouvrait le HUD clavier et la jauge adverse ; titre du roster caché par les boutons Roblox). Suite 38/38 PASS.
- Publiée depuis Studio (`ND-Jeu-v36.rbxlx`, md5 cd50bdf5…) par « Publier sous… » sur la place de départ existante de l'expérience (place 77738369296521, jeu 10774567237). Studio a demandé l'autorisation des ressources pour l'expérience : accordée par l'utilisateur. Confirmation de Studio : « available to players ages 16+ ».
- Passage B0 et dix défauts : doc projet `b0-passage-studio-v35-2026-11-04`, QA-001. Pas encore vu sur le jeu en ligne lui-même (serveur public) ni sur un vrai téléphone.

**v34 → v35 : touches simples, jutsu de signes refaits, relecture des bugs, commandes tactiles (04/11)** (utilisateur : « les touches […] pas facilement faisables pour un humain », « Minato […] c'est déjà les mêmes qu'il a », « fais-moi de belles animations », puis « part à la recherche de bugs dans cette v34 »)
- **Touches** (v34) : les jutsu de signes sont une 2e page (C tenu + 1-5 ; manette R1 + L1 tenus + □ △ ○ × / D-pad ↑) ; les routes de combo sont sur les boutons (`Brawler.buttonRoute`). Stick à l'opposé de l'adversaire : vraie esquive / vrai saut (v35).
- **Jutsu de signes** (v34) : Minato a les siens (Rasengan, piège de scellement, barrière espace-temps, Hiraishin niveau 2) ; 14 jutsu qui répétaient un coup du perso sont remplacés (`Server/SealKits`, `Server/Families`). Clips Blender de Minato (`tools/blender/jutsu_minato.py`, `job_jutsu.py`, `nd_seals.py`) ; les 7 autres en cours.
- **Éveils** (v34) : Naruto (colonne de chakra, voile, oreilles, longue queue), Lee (plus de boule rouge sur la tête : peau qui rougit, vapeur), Kakashi (Sharingan gauche).
- **Relecture du code** (v35, doc projet `bugs-v34-relecture-2026-11-04`) : une quarantaine de bugs corrigés (touches, combat, interface, effets), dont trois bloquants : pas de commandes tactiles, tutoriel impossible à quitter (Échap est à Roblox), téléportation ratée qui figeait le joueur.
- **Commandes tactiles** (v35, `Client/TouchControls`) : stick flottant, caméra au doigt, boutons de combat, jutsu et page des signes.
- **Tests** : 38/38 PASS. **Pas encore vu dans Studio** : la v35 attend la vérification à l'écran, puis la publication (avec le « vas-y » de l'utilisateur, donné le 04/11 à 20 h 19 pour la v34).

**v33 : le tournoi contre l'IA (04/11)** (feuille de route `feuille-de-route-tournoi-matchmaking`, étape 2 : tableau de 8, chaque perso une fois, combats IA visibles depuis les tribunes, 2 manches gagnantes)
- **Entrée** : **TOURNAMENT • VS AI** sur le roster, avec le perso choisi (`Server/Tournament`, `Client/CupScreen`).
- **Tableau** : les 8 de la bêta, les affiches de l'histoire en quarts (Naruto–Neji, Sasuke–Gaara, Lee–Minato, Itachi–Kakashi). Quarts, demies, finale ; une phrase de chaque perso avant le match. Les traits du tableau s'allument en or derrière le vainqueur, en rouge pour le prochain match.
- **Ses matchs** : un duel normal contre l'IA, plus forte à chaque tour (paliers Medium, Hard, Boss de `BuildPresets` quand le perso en a). Pas de revanche : la carte de fin dit « CONTINUE • THE BRACKET ».
- **Les matchs IA contre IA** :
  - **WATCH** : joués pour de vrai dans l'arène, un pilote automatique sur le premier perso ; la touche du joueur ne pilote rien.
  - Caméra des tribunes, haute et sur le côté, qui glisse doucement ; un arbre ou un décor entre elle et les deux persos devient transparent.
  - Bandeau « SPECTATING • QUARTER-FINAL » avec SKIP ; sous le compteur de manches, l'étape du tableau.
  - La fiche du perso de gauche dit « AI », pas « YOU », et le bord rouge de vie basse ne s'affiche pas.
  - **SKIP** : le vainqueur est tiré selon le taux de victoire mesuré sur le moteur, `Server/CupOdds`. C'est une matrice de combats IA contre IA sans écran, 10 graines par paire dans les deux sens, recalculée après un rééquilibrage.
- **Éliminé** : le reste du tableau se joue tout seul pour montrer le vainqueur (« ELIMINATED IN THE QUARTER-FINAL »), puis NEW TOURNAMENT ou BACK TO THE ROSTER. **Champion** : carte 勝 CHAMPION avec le nom complet du perso.
- **Présence** : un joueur en tournoi apparaît « IN A TOURNAMENT » dans PLAYERS ONLINE et reste défiable.
- **Tests** : `tests/Tournament.spec.luau` (6, ajouté à `tests/run.sh`) couvre :
  - le tableau, un match regardé et le blocage des touches du joueur ;
  - le SKIP et l'élimination ;
  - le titre de champion ;
  - la table de victoires.
- **Vu dans Studio** (`ND-Test-v31` patché) :
  - un quart IA regardé jusqu'au bout (Neji 2-0, « NEJI HYUGA ADVANCES ») ;
  - deux SKIP ;
  - son quart perdu contre Lee (« DEFEAT 0-2 »), puis le tableau joué jusqu'au champion ;
  - la carte de champion ;
  - le retour au roster.
- **Corrections faites après l'essai** : le « YOU » sur un match regardé, l'arbre devant la caméra, le bord rouge de vie basse, la carte de champion trop grande sur un petit écran, le bouton du roster renommé.
- **Pas encore** : récompenses (étape 3), tournoi entre joueurs (étape 4).

**v31 → v32 : défier un joueur sans code, sur tout le jeu (04/11)** (utilisateur : « voir s'il y a des joueurs connectés et pouvoir lancer un match, que ça envoie une notification à l'autre, l'autre il accepte ou non » ; feuille de route `feuille-de-route-tournoi-matchmaking`, étape 1)
- **Présence** (`Server/Lobby`, `Shared/LobbyProtocol`) : chaque serveur publie ses joueurs dans une liste partagée (MemoryStore `ND_Presence_v1`) avec le nom, le perso choisi, l'état (libre, contre l'IA, en recherche, en duel) et « ne pas déranger ». La liste est rafraîchie toutes les 15 s, et une entrée non rafraîchie disparaît au bout de 45 s. Chaque serveur relit la liste toutes les 10 s.
- **Défi** :
  - **PLAYERS ONLINE** sur le roster liste les joueurs, les amis d'abord ; un bouton **CHALLENGE** par joueur.
  - L'invitation arrive en haut de l'écran sur tous les écrans, y compris pendant un duel contre l'IA : ACCEPT / DECLINE (Entrée / Retour arrière), 20 s.
  - Message entre serveurs : MessagingService, sujet `ND_Lobby_v1`.
- **Duel** :
  - accepté sur le même serveur : la sélection des persos en ligne tout de suite ;
  - entre deux serveurs : un serveur réservé (TeleportService), dont la fiche (MemoryStore `ND_DuelServers_v1`, par PrivateServerId) dit quels joueurs et quels persos sont attendus. Ce n'est jamais dans les données de téléportation du client.
- **Serveur de duel** : les deux joueurs sont mis face à face dans le duel en ligne existant (sélection, manches, revanche). Un autre joueur, un absent au bout de 45 s, ou un retour au roster renvoient vers un serveur public.
- **Garde-fous** : un défi toutes les 10 s, 3 en attente au plus, « ne pas déranger », pas de défi à un joueur en duel. Les joueurs bloqués sur Roblox sont cachés et leurs invitations refusées sans être vues. Le client n'envoie que des identifiants et des booléens.
- **Tests** : `tests/Lobby.spec.luau`, plusieurs serveurs dans un même processus sur de faux MemoryStore, MessagingService et TeleportService (présence, invitation, serveur réservé et sa fiche, même serveur, garde-fous), plus l'écran côté client.
- **Vu dans Studio** (`ND-Test-v31`, joueurs factices injectés côté serveur) :
  - la liste (ami en premier, contre l'IA, ne pas déranger, en duel) ;
  - CHALLENGE, puis la ligne « CHALLENGE SENT • CANCEL » ;
  - l'invitation sur le roster et pendant un duel contre l'IA, acceptée avec Entrée.
- **Deux corrections, d'où la v32** :
  - le rafraîchissement automatique de la liste avalait le clic qui le suivait de moins de 0,25 s : il a maintenant son propre budget ;
  - l'invitation recouvrait le titre de la liste : elle passe tout en haut, et la liste un peu plus bas.
- La vraie téléportation se teste seulement dans le jeu publié, avec deux comptes.

**v30 : la bêta avec les 8 persos prêts (03/11, 21 h 45)** (utilisateur : « on ne peut pas publier la bêta avec les 20 personnages, il n'y en a que 8 qui sont au point »)
- `Shared/BetaRoster` : Sasuke, Naruto, Gaara, Lee, Neji, Itachi, Kakashi, Minato. Le menu (une rangée de 8 centrée), les portraits, et le serveur (duel, tutoriel, choix en ligne : « Not in the beta » pour un autre) ne lisent que cette liste. `Shared/Roster` garde les 20 pour les tests et les outils. Un perso rejoint la bêta quand on l'ajoute à la liste.
- Le sous-titre du menu dit « Eight future legends to start, more every update ».
- **Livré sans la batterie de 25 min** (utilisateur : « on retire juste des personnages ») : les tests touchés (Roster, Seals, Online, Progression, Systems) passent ; `build.py` main, debug et qa. `ND-Jeu-v30` 0d489028, `ND-Test-v30` f66916b5, `ND-Labo-v30` 3473f686 (md5 vérifiés sur l'ordinateur).

**v28 → v29 : signes des mains, combos libres, nouvelles techniques, saut sur place capturé (03/11, 20 h 50 – 22 h)** (utilisateur : « ce qui reste à faire est censé être dans la bêta »)
- **Signes des mains** (`Shared/SealJutsu`, `Combat:openSeals` / `Combat:seal`) : C au clavier (hors d'un mur ; sur un mur, C le lâche toujours), R1 + L3 à la manette, puis deux touches de jutsu (1-4 ou R1 + □ △ ○ ×). Le jutsu part au second signe, par le même lancement qu'une case. Les mêmes quatre suites pour tous : 1-2, 2-3, 3-4, 4-1 (Gaara en a une cinquième, 3-1). La fenêtre reste ouverte 1,4 s pour le premier signe, puis 0,9 s entre deux (`Config.Seals`). Une suite inconnue : « SEALS BROKEN ». Fenêtre passée : la touche redevient la case rapide. Points de chakra fermés : pas de signes. Chaque signe se voit dans les mains (les jambes gardent leur pas) ; une fiche au-dessus des cartes de jutsu montre les suites, et les signes déjà faits s'affichent au centre (寅 TIGER · 巳 SNAKE · 未 RAM · 子 RAT). L'IA s'en sert aussi, après ses cases rapides.
- **33 nouvelles techniques tirées de l'histoire** (8 par perso avec les 4 cases ; KITS_V2 §4) :
  - Sasuke : Shuriken de l'ombre, Moulin à trois lames, Sharingan : contre, Katon : Dragon de flammes.
  - Naruto : Métamorphose (bûche, il ressort derrière), Fuma Shuriken caché, Chakra de Kyūbi, Charge Uzumaki.
  - Gaara : Saisie de sable, Pics de sable, Sables mouvants, Troisième œil, Clone de sable.
  - Lee : Konoha Shōfū, Konoha Senpū, Poing de l'homme ivre, Porte de l'ouverture.
  - Neji : Jūken : point de chakra (sceaux 1,6 s), Rafale de paumes à vide, Pas doux : contre-paume, Champ des huit trigrammes.
  - Itachi : Genjutsu : corbeaux, Clone explosif, Shuriken des angles morts, Katon : feu du phénix.
  - Minato : Éventail de kunai, Coupe du Dieu du Tonnerre Volant, Shunshin, Rasengan.
  - Kakashi : Doton : mur de terre, Doton : chasseur de têtes, Doton : dragon de terre, Sabre de chakra blanc.
- **Combos libres** (`Combat.linkable`, `Config.FreeCombo`) : un coup qui touche proprement ouvre un lien. Une esquive, un saut, une saisie, n'importe quel jutsu (case ou signes) le suit tout de suite, dans tous les ordres, plus seulement les annulations listées par perso. Au plus 3 liens par combo ; la réduction des dégâts et le plafond du combo restent. Réservé au joueur (l'IA garde son plan).
- **Saut sur place capturé** (`job_mocap_loco.py`, `nd_style`) : la partie en l'air du saut capturé, le corps droit, les jambes repliées, les bras en arrière (Gaara garde les bras croisés). Les 8 `Jump.Air` sont les seuls clips qui changent.
- **Vérifié dans Studio** (`ND-Jeu-v26` corrigé en direct, moteur réel) : Kakashi et Gaara tissent leurs signes. La fiche se met à jour et la suite en cours s'allume. Les signes apparaissent dans les mains ; le dragon de terre part, les sables mouvants marquent le sol, et la saisie de sable immobilise. Après un léger propre, les Crocs de traque, l’esquive et le saut partent sans attendre. Test : `tests/Seals.spec.luau` (les 33 jutsu lancés jusqu'au bout).
- **Livré** (`release: PASS`, `Documents/Roblox`, md5 vérifiés sur l'ordinateur) : `ND-Jeu-v29` cc2d08cd, `ND-Test-v29` 2c98af08, `ND-Labo-v29` c1fa09fa.

**v27 → v28 : le chakra de chacun, la caméra jamais cachée, les jutsu lancés capturés (03/11, 20 h 15 – 21 h 30)** (utilisateur : « fini ce qu'on s'est dit tout à l'heure », la bêta sort ce soir)
- **Chakra propre à chaque perso** (`ChakraFlow.Signature`, KITS_V2 tableau 1) : chargé, le coup devient autre chose.
  - Sasuke : le léger est un Chidori Nagashi qui traverse la garde ; le lourd porte un jet de feu.
  - Naruto : un clone surgit et enchaîne le léger ; le lourd est U-ZU-MA-KI (projeté, des clones dessous).
  - Gaara : le poing de sable porte loin ; la main de sable saisit les jambes (immobilisé 0,8 s).
  - Lee : rafale de poings ; le lourd casse la garde ; saut plus haut ; l'esquive ressort dans son dos.
  - Neji : paume à vide à distance ; l'esquive est une courte Rotation qui repousse.
  - Itachi : des corbeaux (genjutsu) ; l'esquive le disperse de côté.
  - Minato : Rasengan au corps ; l'esquive est le Dieu du Tonnerre Volant, dans son dos.
  - Kakashi : Doton, un pic de terre qui le soulève ; l'esquive est le Chasseur de têtes, dans son dos.
- **Vérifié dans Studio** (`ND-Jeu-v26` corrigé en direct, moteur réel) : les 8 signatures déclenchent leur effet (Bound, Launched, clones, corbeaux, téléportations, Rotation) ; un corps entre la caméra et le joueur s'efface en entier (transparence 0,72 sur toutes ses pièces).
- **v28, jutsu lancés** : lancers de kunai et de shuriken, le kunai marqué, la lame de vent, le sable de Gaara, la poussée du dragon d'eau, depuis les captures. Les signes des mains et les souffles de feu restent posés à la main. Le saut sur place reste posé à la main : le grand saut capturé plonge dans une roulade.
- **Reste à faire** : fait en v29 (signes des mains, combos libres, nouvelles techniques, saut sur place capturé).

**v23 → v26 : caméra libre jouable, déplacements et frappes capturés (03/11, 17 h – 19 h 20)** (utilisateur : « j'ouvre le jeu, je peux à peine jouer » ; « ce qui nous intéresse, c'est l'action : les courses, les sauts, les frappes surtout »)
- **Lu dans sa partie** (`ND-Jeu-v23`, Minato contre Itachi, enregistreur posé côté client) : 16 coups, 5 lancés le dos tourné à Itachi (jusqu'à 179°), 7 lancés de 12 à 37 studs ; Itachi a fini la partie avec toute sa vie. La caméra libre (v23) faisait regarder le corps là où regardait la caméra, et aucun test automatique ne jouait ce mode.
- **v25, verrou souple** (`Config.SoftLock`) : dans le mode libre, un coup du joueur lancé à moins de 13 studs avance sur l'adversaire et, s'il est à plus de 40° de lui, se tourne vers la ligne où il se tenait à la pression (900°/s, le virage borné du départ ; un corps qui bouge après la pression n'est pas poursuivi). À la manette, le corps libre regarde là où il va et, arrêté près de l'adversaire, se tourne vers lui ; à la souris, il regarde où regarde la caméra. Réservé au perso du joueur (l'IA garde son orientation) ; la garde garde sa position (l'angle mort du Byakugan). Test : `tests/Movement.spec.luau` (verrou souple).
- **v24, déplacements** : Mixamo comme matière brute (`tools/blender/nd_mocap.py`, `nd_style.py`, `job_mocap_loco.py`, bpy dans l'espace de travail). Attente, marches et courses dans les 4 directions, sprint, saut en course, salto et réception pour les 8, chacun avec sa posture (Gaara les bras croisés, Lee la main arrière dans le dos, Sasuke les mains dans les poches…). Les attentes capturées restent sur les pieds des anciennes (aucun à-coup en entrant dans un coup).
- **v26, frappes** (`job_mocap_strikes.py`) : légers, lourds, lanceurs, balayages, genou, coups de pied sautés, coups en l'air et coups propres à chacun, calés sur les marqueurs du jeu (préparation, contact, récupération), fondus dans les poses de départ et de fin, pied d'appui planté par IK, rotations plafonnées.
- **Reste à voir dans Studio** : le verrou souple manette en main et les nouvelles animations à l'écran (`ND-Test-v26` à ouvrir).

**v22 : ce qui bloquait le joueur dans sa propre partie (03/11, 15 h 40 – 16 h)** (utilisateur : « je joue mais ça a tellement bugué que je pouvais plus bouger »)
- **Lu dans l'enregistreur de sa partie** (`ND-Test-v21`, Sasuke contre Itachi, manette) :
  - l'ultime d'Itachi deux fois en 2 à 3 minutes, 4 s chacune sans la main ;
  - 4 parades, chaque fois le corps figé 0,5 s (« EXPOSED »), puis la paume en contre ;
  - jongles jusqu'à 1,7 s.
- **Ultime de l'IA** : au plus une fois par round, et seulement sur une vraie ouverture (sa fin de coup ou de jutsu, jamais un étourdissement que le bot vient de lui infliger).
- **Garde de l'IA** : levée par réflexe en voyant venir le coup, elle bloque ; 1 fois sur 5 seulement, elle est calée en parade (`AI.ReflexParry`).
- **Paré ou lu** (Read d'Itachi) : exposé 0,35 s au lieu de 0,5 s.
- **Techniques hors de portée** (DEC-031 ; sa partie : le Lightning Strike de Minato refusé « Out of range » 7 fois) : une relocalisation sur l'adversaire n'est plus refusée. Elle file vers lui jusqu'à sa portée, sans coup à l'arrivée. Toujours refusée à travers un mur.
- **B04, touche 5** avec un perso à 4 techniques : plus de « UNKNOWN ACTION » à l'écran.

**Audit de jeu en jouant → v21 (03/11, 14 h 30 – 16 h)** (utilisateur : « les combats trop courts », « fais un audit global du gameplay en y jouant ; dès que tu repères un bug ou une incohérence, tu fais une place où tu le recrées et tu répares » ; puis à 15 h : « freeze, bugs, sensation horrible… les traînées aux bords de l'écran quand on court me rendent fou »)
- **Rounds plus longs** : les dégâts reçus sont multipliés par `Config.DamageScale` (0,6), après la réduction des combos. L'impact visuel et la force du coup gardent le poids d'origine. Le bouclier de Gaara repousse 1/0,6 fois plus lentement, pour qu'il garde sa part. Simulation IA contre IA : 70 s par round en moyenne (de 39 à 120 s), Gaara gagne 64 % de ses duels (82 % sans la compensation).
- **Traînées au bord de l'écran** (lignes de vitesse à la course) : supprimées. Elles restaient aussi affichées pendant toute la recharge du dash, donc presque tout le temps.
- **Places de repro** (`Server/Repro.luau`, Debug seulement ; `tools/make_repro_place.py <id>` → `ND-Bug-<id>.rbxlx`) : la place met le duel dans la situation du bug, affiche ce qui n'allait pas et ce que la correction montre, et rejoue la situation toutes les quelques secondes.
- **B01, touches en QWERTY sur un clavier AZERTY** : le tutoriel et l'aide demandaient Q et Z. Les étiquettes suivent maintenant le clavier (`GetStringForKeyCode`), y compris les notes d'enchaînements de la sélection. Le « A » seul reste l'article (« A CLONE »). Test : `Input.spec` (B01).
- **B02, coups en l'air dans le vide** : un saut sur place à côté d'un adversaire debout monte à 15 studs au-dessus de sa tête, et le léger comme le salto passaient au-dessus de lui. Correction : de là-haut, le léger plonge sur lui et le salto redescend sur sa tête ; les deux finissent à côté de lui. Vérifié dans Studio (les deux touchent). Test : `AirCombat.spec` (B02).
- **B03, l'IA ne lançait jamais son ultime**, alors que son HUD affichait ULTIMATE READY. Maintenant, barre pleine et cible à portée, elle le lance, surtout sur une ouverture, et de plus en plus sûrement tant que la barre reste pleine. Test : `Ultimates.spec` (B03). Les détecteurs de blocage des duels IA acceptent la séquence d'ultime (3,4 à 4 s).
- **Freezes, mesurés** :
  - côté écran : client à 60 images/s, un seul accroc de 82 ms sur 150 s ;
  - côté perso : `Control.sim`, 8 persos × 60 s, aucun moment où l'on est libre, stick tenu, sans bouger. On est sans contrôle 16 à 27 % du temps sous les coups de l'IA ; le plus long blocage est son ultime (4,5 s), tracé par la sim.
  - Ce que l'utilisateur a vu figé pendant l'audit venait en partie des outils : bot immobilisé (`freezeBot`), répétitions des places de repro. L'enregistreur (`DevFlight`) lira ses propres freezes dans la v21.
- **Vu, pas des bugs** : la saisie seule ne projette pas (le tutoriel enseigne « saisis, puis projette ») ; Chidori et Rasengan se gardent en main jusqu'au coup suivant ; « Condition missing » sur le Genjutsu juste après une téléportation de test.

**Vérification Studio de la v19 → v20 (03/11, 14 h)** (utilisateur : « on est demain, vérifie tout, je vois pas mal de choses qui vont pas »)
- **Fichiers ouverts par l'utilisateur** : `ND-Test.rbxlx` (29/10, 32 modules de clips) et `ND-FreezeFix` (banc de l'autre session). Aucun n'était la v19 (55 modules).
- **Méthode** : `ND-Test-v19` ouvert dans Studio ; tutoriel joué par le bot (`tutorialRun`) pour les 8 persos ; sonde client (`TutorialProbe`) qui mesure ce qui se voit. Résultat : aucune erreur dans la console, 28/29 étapes réussies par perso, sauf les blocages corrigés ci-dessous.
- **Corps qui saute de 3 à 9 studs en une image** (atterrissage, plongée, poursuite ; 6 à 20 fois par perso). Cause : `snapshotRoot` prolongeait la chute sous le sol, puis le paquet suivant le remontait. Correction :
  - prolongement à plat, gravité en l'air, arrêt au sol ;
  - le corps dessiné ne parcourt pas plus que la vitesse max du corps par image ; une téléportation déclarée saute toujours.
  - Mesuré en direct : Sasuke 17 → 9 (pire 7,5 → 2,6 studs), Lee 18 → 9, Minato 20 → 3.
- **Corps fondus l'un dans l'autre** (Minato poussé dans Gaara) : l'avance locale ne rapproche jamais plus que ce que garde le serveur.
- **Interface** :
  - le panneau de debug (`CombatDebug`) est caché par défaut (F8) : il couvrait la plaque du joueur ;
  - la plaque du joueur commence après les boutons Roblox (`GuiService.TopbarInset`).
- **Tutoriel bloqué selon l'adversaire** :
  - le bouclier de sable de Gaara mangeait le coup en course et la saisie : baissé pendant les exercices, levé pendant le duel ;
  - le Dieu du Tonnerre Volant de Minato reçoit un sceau ;
  - l'esquive accepte n'importe quel coup ;
  - l'évasion après un coup reçu se fait sur un coup léger (le lourd de Gaara met au sol) ;
  - l'interruption prend une technique tenue sur place (le Rasengan de Naruto fonce).
- **Mesuré sans changement** : l'IA met KO un joueur passif en 17 à 39 s (headless).
- **Livré** : `ND-Test-v20.rbxlx` (+ `ND-Jeu`, `ND-Labo`).

**Parties 8–9 de la feuille de route : le socle dessiné pour les 8 (03/11, 1 h 30)** (utilisateur : « continue la suite étape 8 9 10 », « pk que Neji »)
- **Mesure de départ** : seuls Sasuke et Minato avaient leur garde, leurs coups reçus, chutes, relevés, esquives et poursuite dessinés ; les 6 autres les jouaient en procédural. Aucun des 8 n'avait sa saisie ni ses projections ; seul Sasuke avait le salto talon en l'air (`AirFlip`, lourd en l'air hors chaîne).
- **Garde, réactions, esquives, poursuite des 6** (`tools/blender/job_react_6.py`, le jeu de `clips_react2` sur la garde de chacun) : 23 clips × 6 (garde et impact, coups reçus tête / corps / flanc / dos / jambes des deux côtés, projeté et réception, envoyé en l'air, au sol, relevé des deux côtés, dash, roue, flip arrière, poursuite). Tempo propre : Lee revient le plus vite, Gaara le plus lent, Naruto encaisse large. Gaara pare bras croisés (le sable prend le coup), Neji paumes levées.
- **Saisie, projection, projection en l'air pour les 8** et **salto talon pour 6** (`tools/blender/common_e9.py`) : la jambe avant fait un vrai pas (glissement des pieds 0,18 → 0,04 stud).
- **Flip de saut** pour Lee, Naruto, Kakashi, Neji (ceux qui font des figures, `Motion.ACRO`).
- **Riposte et plongée du mur** jouées avec le Light1 et l'AirDrive dessinés de chacun (Gaara n'a pas d'AirDrive : sa plongée reste procédurale) (`Motion.DRAWN_AS`, client seulement : le timing serveur ne bouge pas) ; une seule règle pour savoir quel clip joue un coup (`Motion.drawnClip`), aussi pour les appuis.
- **Clips** : 449 → 621.
- **Test « un jab plie le corps »** (`CombatFeel`) : mesuré depuis la garde de chacun (l'ancien seuil lisait l'inclinaison absolue : seul un perso penché pouvait le passer). Seuil = le jab dessiné de Sasuke filmé en Studio (12°) ; les 6 nouveaux : 15–21° au jab, 42–52° au coup lourd.
- **Branche parallèle intégrée** (`claude/ninja-duel-tutorial-v2` : freezes, tutoriel v2 et sonde, nouvelle interface, look) ; trois tests réparés après la fusion (bibliothèque `task` du banc de test, escalade avancée image par image).
- **Livré** : `ND-Test-v19.rbxlx` (+ `ND-Jeu`, `ND-Labo`), liste « quoi essayer » du projet mise à jour.
- **Partie 10 (boucle du joueur)** : déjà en place (sélection → duel en rounds → résultat → revanche / retour, tutoriel) ; son interface et son tutoriel sont le chantier de l'autre session : rien de doublé ici.

**É7, les devinettes tiennent le ping (03/11, 1 h 30)** (utilisateur : « continue la suite des étapes »)
- **Tout ce que la touche peut lancer est deviné**, en suivant `Brawler.request` dans le même ordre : coups en l'air (Air1 / Air2 selon la chaîne aérienne, talon `Slam` ou salto `AirFlip`, Lion Combo et finishers), routes au stick (haut, bas, côté) au sol et en l'air, plongée sur un corps au sol (`WallDive`), coup en tombant (`DropStrike`), coup de fin d'esquive ou d'arrivée (`DashAttack`, lourd d'arrivée), enchaînement contre un mur (le client lance le même rayon que le serveur), riposte, paume de Neji (`PalmThrust`), l'image d'Itachi sous illusion.
- **Lecteurs partagés serveur / client** (`Shared/ActionContext`) : le stick (`stick`), la géométrie du plongeon (`airDive`), les surfaces (`surface`).
- **Lu au moment où la touche arrive au serveur** : le snapshot envoie les fenêtres en temps restant (`guess = Brawler.guessView` : chaîne, enchaînement, arrivée, riposte, Lion, annulation, recharge du dash, sortie d'un coup reçu, maintien en l'air). Le client les lit un aller-retour plus tard (`Presentation.viewAt`, aller simple mesuré par `noteSnapshot`), les corps avancés sur leur vitesse, et ne devine que si la réponse est la même à ½ et à 1,5 aller-retour (`steady`). Pas de devinette quand une pression attend déjà, quand le corps touche le sol entre-temps, quand une course monte ou retombe. Les devinettes attendent un aller-retour avant d'être abandonnées.
- **Esquive** : aussi pour sortir d'un coup reçu (passé sa part, `Brawler.standIn`, comme le serveur) et en sprint vers lui quand le dash chakra n'est pas disponible (recharge, chakra, trop loin).
- **Mesure** (`tests/Prediction.spec.luau`, release : duels IA, pressions aléatoires, à 0 et à 100 ms de ping, le joueur ne touche à rien pendant l'aller-retour) :

| | 0 ms : justes / faux | 100 ms : justes / faux (+ coup reçu en route) |
|---|---|---|
| Léger | 37 / 1 | 32 / 2 |
| Lourd | 57 / 0 | 34 / 1 (+1) |
| En l'air | 11 / 0 | 6 / 0 |
| Esquive | 30 / 0 | 19 / 0 (+4 : devenue permutation) |

  Avant (mêmes duels, 100 ms, lecture du snapshot tel quel) : léger 19 % faux, lourd 7 %. Pas devinés exprès : la permutation de sable de Gaara (téléportation) et l'esquive en l'air.
- **Banc de test** : le sol a un vrai parent (le parkour remonte les ancêtres ; `Parent=true` cassait une lecture de rebord).

**É7, les gestes du joueur devinés juste (03/11, 0 h 30)** (utilisateur : « continue tes missions initiales »)
- **L'impact au contact** (`Presentation.localContact`) : au moment où le coup deviné touche le corps dessiné (portée du coup + 1,1 stud), si l'adversaire est ouvert (ni en garde, ni en esquive, ni à terre, ni en Rotation), le son, les éclats et le coup de caméra partent tout de suite ; le contact du serveur pour ce coup ne rejoue que ses effets du monde (pas de second son).
- **Deviner ce que le serveur fera vraiment** : le client lit la situation du corps avec le même lecteur partagé que le serveur (`Shared/ActionContext` : dans le dos, sur le flanc, de près, au bout de la portée, en reculant, en courant) ; les coups de course ; la chaîne ouverte ; pas de devinette dans une riposte, un état tenu (Chidori), une fenêtre de re-entrée. L'esquive suit les règles du serveur (chakra, temps de recharge, sable de Gaara, dash chakra, ré-engagement en sprint) et sort d'une récupération passé son point d'annulation ; le saut aussi.
- **Nouveaux champs du snapshot** : `chainReady`, `stringAlive`, `arrival`, `riposte`, `cancelReady`, `jumpCancel`.
- **Mesure** (`tests/Prediction.spec.luau`, dans la release : duels IA, pressions aléatoires comparées au serveur) — devinettes fausses : coup lourd 64 % → 5 %, léger 60 % → 9 %, esquive 0 % ; esquives devinées 11 → 26 sur 47.

**É7, PV logiques (02/11, 23 h 40)** (utilisateur : « pas logique Naruto moins de PV que Sasuke », « à 13 ans Itachi n'est pas malade ») — remplace les chiffres de l'équilibrage précédent. Les PV suivent l'histoire, l'équilibre passe par les dégâts :

| Perso | PV | Dégâts | Pourquoi |
|---|---|---|---|
| Naruto | 150 | × 0,82 (clones 3 toutes les 2,3 s ; Naruto Rendan 18 → 21) | l'endurance d'Uzumaki ; il gagne au nombre, pas au coup |
| Lee | 140 | × 1,00 | le corps forgé par l'entraînement |
| Gaara | 138 | × 0,88 | l'armure et le bouclier de sable |
| Itachi | 130 | × 1,15 (chakra + 8,6/s, vitesse 18,5) | 13 ans, ANBU, en pleine forme : le prodige précis |
| Sasuke | 130 | × 1,10 | |
| Kakashi | 130 | × 1,05 | |
| Neji | 130 | × 1,12 | |
| Minato | 125 | × 1,00 | le plus rapide de tous |

Matrice IA contre IA des 8 (`tests/Balance.sim.luau`) : 39–61 % (Sasuke 39, Neji et Lee 46, Minato et Kakashi 50, Itachi et Naruto 54, Gaara 61). Indicateur seulement : à confirmer en jouant.

**É7, suite (02/11, 23 h 30)** (utilisateur : « continue sur ta voie »)
- **Pas en avant des coups à la touche** (`Presentation.predictStrike`) : le corps avance vers l'adversaire dès la pression, sur la courbe du serveur (`Combat` drive), arrêté à la portée du coup ; rien sans place pour avancer.
- **Équilibrage des 8** (matrice IA contre IA, `tests/Balance.sim.luau` passée à 8) : écart 25–82 % → 36–64 %. Naruto PV 140 → 128, clones 4 dégâts toutes les 1,9 s → 3 toutes les 2,3 s ; Sasuke PV 120 → 132 ; Neji dégâts × 0,95 → 1,06 ; Lee PV 125 → 132, dégâts × 1,06 ; Gaara PV 140 → 134. L'IA n'est qu'un indicateur : à confirmer en jouant.
- **Essai retiré** : jouer toute la préparation des clips (début accéléré) au lieu d'en sauter le début : plus de sauts mesurés (201 → 227 images > 25° sur les préparations des 8), comme l'essai 1 du 02/11.

**É7, ressenti du perso joué (02/11, 22 h 45)** (utilisateur : « on est pas au niveau de la triche encore, fais le truc le plus impactant niveau ressenti » ; audits du jour : corps affiché ~65 ms derrière le serveur, esquive / saut non prédits)
- **Corps du joueur dessiné au présent** (`Presentation.smoothRoot`) : plus de retard fixe de 45 ms pour son propre perso ; entre deux paquets il continue sur le dernier segment (au plus 1/30 s). L'adversaire reste interpolé 45 ms derrière.
- **Esquive et saut à la touche** (`Presentation.predictMove` / `movement`) : le corps part sur la même courbe que le serveur (esquive 14 studs × DashScale en 0,32 s ; saut à JumpVelocity × JumpScale), la pose d'esquive aussi ; confirmée par l'état serveur en ~0,1 s, sinon abandonnée en douceur (0,16 s). Pas de saut prédit dans une fenêtre de poursuite (le saut manette y est la poursuite).
- **Coup après une course** : l'avance de course s'efface sur 0,18 s pendant le coup au lieu de 0,07 s (le corps n'est plus tiré en arrière au départ du coup).
- **Chevilles** : 54 allers-retours de cheville lissés à l'export (`clips_to_luau.ankle_jitter`) ; les gestes rapides dans un seul sens restent.
- **Preuves** : `Animation.spec` (corps au présent, esquive et saut dès la première image, abandon sans confirmation). Non mesuré en Studio : à sentir en jouant.

**É6, derniers manques de la liste des coups (02/11, 22 h)** (utilisateur : « poursuit sur la suite »)
- **Lotus primaire (Lee) et Naruto Rendan (×)** : portée 13 ; au-delà de 3,4 studs il fonce d'abord (64 studs/s) puis lance. Avant : refusés à 10 studs. L'IA les garde au contact (`AI` Sequence ≤ 9).
- **Kakashi, tantô dégainé** : ses propres coupes (`Copycat.Blade.*`, 12 clips : 3 coupes, estoc de chakra blanc, coupe montante, coupe basse, pas feinté + coupe, attaque en course, coupes aériennes, coupe plongeante), au lieu du couteau partagé de Sasuke et de ses poings sabre en main (`Motion.kunaiClip`).
- **Naruto** : course + △ = plongée tête la première (`HeadDive`, roulade à la réception) ; air □ □ △ = deux clones (vrais corps, `Legion.airDrive`) qui renvoient l'adversaire au sol.
- **Coup lourd aérien propre aux 8** (`<perso>.Slam`) : talon écrasant, marteau, piqué, piqué au kunai, talon, paumes plongeantes, talon de la feuille. Avant : pose procédurale pour 7 sur 8.
- **Jutsu sans animation** : Byakugan, armure de sable, retrait des poids, glissade de sable (route latérale de Gaara).
- **Pipeline Blender** : jambes en l'air en espace bassin avec genou dans le plan du mouvement et clés en arc (`ult_clips._between`) : les 180° de hanche dans les ultimes de Naruto, Sasuke et Lee ont disparu (contrôle FLIP de l'export). Dépôt sur le Mac : un nom de fichier préparé unique par envoi (sinon l'ancien contenu est réécrit).
- **Preuves** : `Lee.spec` (portée), `Naruto.spec` (plongée, clones), `Animation.spec` (clips propres) ; release à jour. Non jugé en jeu.

**É6, ultimes refaites (02/11, soir)** (utilisateur, 20 h 50 : « globalement tous les mêmes … les coups sont mal faits … même effet même sensation à chaque fois » ; 20 h 53 : « fais le juste », sans vidéo)
- **Un script par ultime** (`Shared/UltimateScripts`, partagé serveur/client) : trajectoires des deux corps dans le repère de la prise, coups datés, dernier coup à T-0,3, plans de caméra (coupes, cadrages qui suivent un corps) et moments dessinés.
- **Clips Blender sur toute la séquence** (`tools/blender/ult_clips.py`, job 180/181) : `<perso>.Ultimate` pour le lanceur depuis l'appui, `Ult.<kind>.Victim` pour le corps pris ; joués par une branche de `VelmoraMotionEngine` (champs `ultClip/ultSerial/ultElapsed` du snapshot). Jambes en l'air en espace bassin (vrilles, saltos, chutes cohérents).
- **Chacun le sien :** Naruto, vrais clones (`Bodies`, mode `ult`) puis U-ZU-MA-KI et talon du ciel ; Sasuke, course Chidori qui déchire le sol, empalé, lancé, Lion Combo en l'air ; Gaara, une seule masse de sable de l'inondation à l'éclatement (plus de pyramide) ; Lee, portes, coup montant, flipper aérien avec images rémanentes, bandage, chute ; Neji, trigrammes, pluie de paumes 2→128, silence, dernière paume ; Itachi, œil, monde rouge, croix, épées, 72 h ; Minato, éventail de kunaï, temps arrêté, 8 apparitions, dos tourné, coupes en même temps ; Kakashi, chiens, Raikiri chargé, course, transpercé. Impact frames et mots à l'écran.
- **Preuves :** `tests/Ultimates.spec.luau` 11 PASS (scripts distincts, clips présents et assez longs, aucun corps lié, Naruto ≥ 10 clones réels, chaque indice et plan dessinable), release PASS. Places `ND-Test-v12`, `ND-Jeu`, `ND-Labo` dans Documents/Roblox. **Non jugé en jeu** : acceptation à faire en jouant.

**Arène, É5 close (29/10, 17 h 45)** (photos de référence de l'utilisateur, 17 h 03) : refaite dans Blender d'après le vrai stade (`tools/blender/arena_assets.py`, `arena_kit.py`, `arena_to_luau.py` → `Server/ArenaMeshData`, posée par `Server/ArenaMeshes` dans `World.arena`). Mur intérieur lisse en panneaux gris-vert, bol extérieur rouge en dôme à nervures, spectateurs seulement dans la grande salle et les quatre ailes au nord, sol de terre claire avec grain (texture à 50 %), herbe et touffes irrégulières, buissons et arbres entiers le long du mur, forêt autour. Plus de poteaux, caisses, rochers ni lanternes au milieu. Gameplay inchangé : sol, mur de course (invisible sous le décor), balcon, troncs (cassables). Sans les meshes (tests headless), l'ancien stade en pièces reste le secours.

**Apparence des 8 persos, passe finale bêta (29/10, après-midi)** (utilisateur : « cheveux et bandeau, faut que tu t'y attardes », « les mains sont des moignons », « produis les designs sur Blender »)
- **Visages dessinés** (`Shared/Face`) : yeux, sourcils et bouche sur des plaques tangentes à la tête ; expressions selon l'état (combat, cri sur les lourds et les jutsu, douleur, K.-O., victoire), clignement ; Sharingan et yeux de renard en teinte.
- **Meshes Blender** :
  - `tools/blender/nd_look.py` et `nd_kit.py` : une seule forme de tête dont dérivent la peau, la masse de cheveux et le bandeau ;
  - le bandeau se porte par-dessus les cheveux : la mèche sort dessous, les pointes débordent au-dessus ;
  - des poings avec des doigts.
- **Chaîne de production :**
  - `look_<perso>.py` produit un FBX et un manifeste ;
  - Studio importe le FBX et téléverse les meshes ;
  - `looks_to_luau.py` écrit `Server/LookMeshData` ;
  - au démarrage, `Server/LookMeshes` charge les meshes, puis habille le perso.
  - La version en pièces simples (`Server/Looks`) reste en secours.
- **État (16 h 30) : É4 close.** Les 8 sont en jeu sur meshes Blender (8 imports Studio). Dernière retouche : nœud du bandeau à pans écartés ; épis sans la couronne autour du bandeau (sauf Sasuke inchangé) ; mèches pointues pour Minato et Gaara ; crâne arrêté sous les cheveux (le dessus de la tête ressortait vu d'en haut en combat : « Itachi devient chauve ») ; meshes en détail plein à toute distance. Yeux : la paupière couleur peau n'est pas découpée sur un visage 3D (rectangle clair au-dessus de l'œil) ; un œil plissé est maintenant un blanc plus court, sourcil posé sur le bord. Le joueur pourra plus tard jouer avec son propre skin : les persos ne sont plus la priorité.

**Audit de fluidité (29/10, nuit), après les 2 combats joués par l'utilisateur** (« je pouvais plus bouger », « plein de bugs et d'incohérences ») — [rapport](../reports/fluidity-audit-2026-10-29/REPORT.md).
- **Les causes corrigées :**
  - le stick était coupé hors de l'état neutre (garde, canalisation, récupération) ;
  - l'atterrissage n'était pas détecté pendant les coups et les stuns (faux « en l'air », corps figé) ;
  - un anti-triche jetait la 2e pression ;
  - il n'y avait pas de mémoire des touches ;
  - suspension après un chase, et coup sauté qui se figeait ;
  - boucle garde / stun ;
  - réactions aériennes coupées en vol ;
  - coup ou dodge au réveil perdus ;
  - embardée après un stun ;
  - R1 qui chargeait du chakra, × décidé sur un état périmé, jutsu tenus à la manette ;
  - touches oubliées au nouveau round ;
  - léger de près de Gaara qui était un lanceur ;
  - caméra au K.-O. et au corps à corps ;
  - effets calculés deux fois par image.
- **Mesure (joueur manette scripté contre l'IA, 8 persos) :** pressions mangées 7 % → 2 %, faux « en l'air » → 0.
- **La release bloque maintenant sur la fluidité :** `tests/Fluidity.spec.luau` (12 tests, tous échouaient avant), `tests/Control.spec.luau` (contrôle du joueur), ainsi que Mouvement, Embodiment et CombatFeel, qui étaient hors de la release.
- **Contrôle Studio (`ND-Visual4.rbxlx`, physique réelle) :**
  - agent joueur sur 3 × 70 s (Gaara–Itachi, Naruto–Itachi, Kakashi–Lee) : 0 freeze, 0 état figé, 1 faux « en l'air » de 0,7 s au réveil au pied d'un mur (corrigé : un corps qui se relève est posé au sol) ;
  - vraies touches clavier (marche, saut, garde + D qui marche à 8, dodge, saut en courant) : tout répond ;
  - en garde avec le stick, le corps se déplace de 5,5 studs en 0,6 s ;
  - après un coup sauté, le perso est libre au sol en 0,65 s et marche aussitôt ;
  - K.-O. filmé (Sasuke contre Itachi) : la caméra suit le corps projeté jusqu'à ce qu'il retombe couché ;
  - l'accroupissement d'atterrissage attend que le corps dessiné touche le sol : il est dessiné environ 45 ms derrière le serveur, et l'accroupissement commençait 2 studs en l'air.

**Partie 10, passe visuelle (28/10, 19 h 45 → 21 h 30, utilisateur absent)** — chaque point filmé en Studio (captures en rafale), puis corrigé et refilmé :
- **caméra** : plus large, décalée sur le côté, centrée vers le joueur (plus de corps qui se masquent) ; flash de coup court et clair au lieu d'un corps rouge ;
- **contact** : un coup léger s'arrête à une longueur de bras (4,1) ; un coup au ventre recule les hanches et redresse le buste (le pli de 77° collait les têtes, 1,9 stud) ;
- **course** : un léger en courant ouvre l'enchaînement (le coup de pied sauté reste sur le lourd) ;
- **arène, avec un poids** (retour 19 h 43 « pas un champ de mines ») : le sol ne garde que les coups lourds (slam, pique, grande boule de feu), au plus 10 marques, qui s'effacent après 22 s (60 s pour les grandes) ; une zone qui brûle laisse une brûlure, jamais un cratère ;
- **coup final** (nouveau) : le dernier coup du round projette le corps en arc, au ralenti 0,45 s puis à pleine vitesse, il casse ce qu'il touche, retombe couché et reste au sol ; le K.O. dure 2,6 s ;
- **animations « comme un film »** (passe dans l'export des clips, `clips_to_luau.py`) : 83 coups figés net après l'impact continuent maintenant leur mouvement puis se posent sur la clé (dépassement et retour) ; 31 articulations qui sautaient en une image dans les cycles (garde qui changeait de main en reculant) sont lissées ;
- **Sable de Gaara** : le Cercueil de sable enferme le corps dans des bandes de sable tassé qui montent jusqu'au cou, puis s'effritent (pas encore refilmé : écran du Mac en veille).
Puis (23 h 45 → 0 h 30, écran revenu, `ND-Visual2.rbxlx` ouvert en Studio) :
- **Cercueil de sable filmé** : les bandes de sable enferment le corps (8 bandes, jusqu'au cou), puis l'enterrement ;
- **coup final filmé avec Itachi** : arc, ralenti, retombée couchée, le corps reste au sol pendant le K.O. ;
- **Dragon aqueux de Kakashi** (filmé : une boule bleue) : un long serpent d'eau qui sort du sol devant lui, se cabre et plonge sur la cible, le corps suit le vrai trajet de la tête, cornes et mâchoire ; tous les serpents du jeu suivent maintenant leur trajet ;
- vus sans défaut à corriger : 64 Paumes de Neji (compteur, cercle, projection), Raikiri bleu-blanc, Rasengan de Naruto (formé par le clone, tenu 3 s).
L'écran s'est remis en veille vers 0 h 30.

**Partie 10, la boucle joueur (28/10, soir), après le match observé** — [DEC-030, révision 16 h 55](DECISIONS.md#dec-030--autonomie-de-claude-et-feuille-de-route-par-parties-jusquà-la-bêta-en-ligne-2810). Fait, chaque lot avec release PASS :
- **décor qui casse** (`531447b`) : poteaux d'entraînement, caisses et lanternes de pierre dans la zone de combat (34–56 studs), solidité propre à chaque objet (une caisse cède à un coup lourd) ; cratères, entailles, tranchées et fissures dessinés en relief : blocs du sol soulevés et inclinés, dans sa matière et sa couleur, au lieu d'une marque imprimée ;
- **Katon propre à chaque lanceur** (`14fdbd6`) : Sasuke, boule serrée blanc-jaune qui roule vite, main en anneau à la bouche, recul puis projection du buste ; Itachi, masse rouge sombre plus lente avec traîne et fumée, signe du tigre gardé sur la poitrine, droit, sans main à la bouche (clips Blender refaits) ; souffle visible de la bouche à la boule ;
- **liberté : le chakra dans l'action suivante** (`eb8c2fa`, `Server/ChakraFlow`) : R1 (clavier Z) tenu seul charge le chakra de sa nature pendant 2,4 s. L'action suivante le prend :
  - frappe : ×1,3 à ×1,45, plus d'allonge, et la nature au contact (foudre qui prolonge l'étourdissement, feu qui brûle, vent qui projette plus loin, poing souple qui ferme un point, sable qui ralentit, force brute de Lee) ;
  - saut : bond de chakra ;
  - esquive : dash de chakra vers l'adversaire, au sol sans sprint ni verrou, et en l'air ;
  - outil : le lancer chargé de chakra sans l'accord R1 + R2.
  Le bot s'en sert aussi. Studio, physique réelle : lourd 14,7 → 21,3 (foudre), saut 18 → 30 studs (réduit ensuite à environ ×1,5), dash au sol et en l'air jusqu'à 3–4 studs de l'adversaire.
Reste dans la Partie 10 : combat aérien plus vivant, techniques depuis toutes les positions, contrôle visuel en Studio (écran du Mac verrouillé : le serveur est vérifié, pas encore l'image), puis un match enregistré avec l'utilisateur.

**Méthode (28/10, 13 h 18) : autonomie et parties** — [DEC-030](DECISIONS.md#dec-030--autonomie-de-claude-et-feuille-de-route-par-parties-jusquà-la-bêta-en-ligne-2810). Partie 0 faite : les vingt capturés en Studio, [rapport](../reports/partie0-2026-10-28/REPORT.md). Partie 1 (Sasuke), première livraison `ND-Partie1b.rbxlx` : routes, aériens, Lion Combo, jutsu joués par le corps (signes, souffle, rafales), intro et entrée de la marque maudite, kunai en main sur tout son taijutsu ; contrôlé en Studio sur planches (`tools/studio/probes/audit_*`). Verdict humain PENDING ; restent victoire, murs, substitution. Retour utilisateur 15 h 01 : « pas d'amélioration dingue », la fluidité d'abord, le kunai doit être global. Partie 1c, le socle commun :
- réactivité du joueur local : stick envoyé au changement, état à 30 Hz, corps dessiné en avance sur la piste serveur, coup lancé dès l'appui ;
- **kunai pour tous** : B ou D-pad ← pour le sortir ou le ranger. Lames et lourd au kunai : clips communs `Kunai.*`, +0,6 de portée, ×1,1 de dégâts, coupe. Garde tenue par le bras droit par-dessus toute pose. R le lance et la lame est perdue. Le bot s'en sert aussi. Sasuke retrouve ses coups à mains nues ;
- Katon : 3 signes au lieu de 5, Channel 0,32 s au lieu de 0,5 s ;
- intro filmée de près, chaque combattant à tour de rôle ;
- fil de Sasuke : six spires qui se serrent et un fil tendu jusqu'à la main.
- contrôle Studio `ND-Partie1c.rbxlx` (Itachi au kunai : sortie, garde, course, enchaînement, lancer ; intro ; fil) : 0 erreur. Le bandeau VS cachait la pose d'intro : les noms passent en bas d'écran.

Partie 2 (Sasuke fini), `ND-Partie2a.rbxlx` : pose de victoire `Lion.Win` (dos tourné, mains dans les poches, regard par-dessus l'épaule), jouée par le vainqueur après le K.O. et sur l'écran de résultat ; contrôlée en Studio.

Partie 3 (Itachi), `ND-Partie3a.rbxlx` : 49 clips authored (`tools/blender/itachi_p3.py`), sur sa bible (« inviter, lire, punir avec un geste plus petit »).
- Corps : posture droite, main gauche ouverte qui invite, droite à la sacoche. La démarche de Sasuke est rejouée en version calme : épaules stables, bras contenus.
- Coups : L1 tranchant de main, L2 paume, L3 retrait couvert, Heavy paume traversante.
- Routes, aériens, lancer de shuriken réel et contre-paume.
- Jutsu joués par le corps : Read, Ombre des shuriken, Mirage, Katon (un signe, Channel 0,3 s au lieu de 0,55 s), Phénix.
- Intro immobile, victoire sobre, focalisation Sharingan.
- Réactions, garde, chutes et esquives : clips partagés de Sasuke par alias (`AuthoredMotion.ALIAS`), en attendant des réactions propres.
- Contrôle Studio : 0 erreur.
**Priorité (28/10, nuit) : fluidité de la vidéo de référence** — [DEC-029](DECISIONS.md#dec-029--cible-de-fluidité--la-vidéo-de-référence-de-lutilisateur-2810). Fait : vitesse des articulations plafonnée et transitions plus longues ; traînées de corps et traits de vitesse au-delà d’un sprint et sur les téléports (`Client/MotionSmear`) ; arcs fins mains/pieds pendant les frappes ; la frappe garde l’élan ; caméra proche derrière l’épaule. Studio, IA contre IA 45 s : 1 saut > 40°/image, 0 > 60° (round précédent aux vraies touches, 75 s : 94 et 23). Puis (12 h 08, « pas de différence ») : chaîne kunai de Sasuke animée pose par pose dans Blender, plus amplifiée (Light1 dégainé-taillé, Light2 revers en passant le pied, Light3 taille tournoyante, Heavy salto avant + taille vers le bas) ; kunai en main pendant ces coups. À jouer : `Documents/Roblox/ND-Kunai1.rbxlx`. Verdict humain PENDING.

**Mission en cours (27/10) : Animation Mastery + Combat Breakthrough** — [DEC-028](DECISIONS.md#dec-028--animation-de-production-dans-blender-puis-maîtrise-réelle-du-métier), ANIM-001…006, [gate](../reports/animation-mastery-2026-10-27/GATE.md). Fait : rig d'animateur dans Blender (pieds IK monde, pôles de genou, retarget exact) ; Sasuke et Minato réécrits pose par pose (locomotion complète, taijutsu, lancers, Katon, Chidori, FTG, Rasengan) `8e664a8` ; moteur : transitions inertialisées, frappes en course sur les jambes de la course, pieds plantés tenus au sol `36be268`. 31 suites + release PASS. Studio aux vraies touches : course→frappe, Chidori formé→course→estoc, FTG→Rasengan, 0 erreur. Pass 2 (28/10) : bug des marqueurs corrigé (les coups jouaient après le contact serveur), réactions et défense réécrites pose par pose, pieds tenus sous les coups, sprint sans retournement du genou ; rounds réels 60–90 s VFX activés et coupés, sauts > 60°/frame divisés par deux ([gate](../reports/animation-mastery-2026-10-27/GATE.md)). À jouer : `Documents/Roblox/ND-Anim5.rbxlx`. Reste : verdict humain, quelques à-coups (arrivée FTG, départ de course, Light3 de Minato).

**Bloquant actif (26/10) : VISUAL CONTINUITY BLOCKER** — [brief](../archive/requests/2026-10-26-visual-continuity-blocker-latest-capture.md) : ordre caméra → décollage/air/réception → passage de pose → facing/poursuite magnétiques → contact → relevé → occlusion. Fait : 1. caméra — l'objectif ne traverse plus le mur (la « Boundary cap » était traitée comme un accessoire à estomper ; contrôle final après lissage et secousse, décalage suivant la normale, poussée hors des surfaces à moins de 1,1 stud) ; Studio 50 s de combat collé au mur : 0 image à moins d'un stud de la paroi. 2/4 (partiel) — une frappe sortie ne pivote presque plus (160°/s, 480°/s au départ ; rien vers un corps passé derrière) ; la poursuite vise le point d'interception et ne le corrige qu'à 60 studs/s (fin de la « colle » en l'air) ; le saut du Lion Combo et des lotus est un bond, plus une téléportation. Restent : anticipation du décollage, réception, passages de pose, contact.

**Priorité active (26/10) : STOP ABSTRACT EXPANSION — VISIBLE RUPTURE** — [brief](../archive/requests/2026-10-26-stop-abstract-expansion-visible-rupture.md) (déplacé sous archive/requests : `docs/active` n'accepte que les sept documents canoniques). Plus de nouvelle couche abstraite ; livrable : un combat libre Sasuke–Minato de 60–90 s en Studio visiblement différent. En cours : arène dégagée au centre (poteaux/pierres retirés, rochers en couronne), IA qui rompt l'échange après 1–2 coups et se repositionne, Chidori tenu en main (état du corps) libéré au sol / en l'air / depuis un mur.

**Mission en cours (25/10 soir) : Ninja Embodiment** — [DEC-027](DECISIONS.md#dec-027--ninja-embodiment--le-joueur-devient-le-ninja), briefs sous archive/requests. Audit Studio de départ fait ([rapport](../reports/ninja-embodiment-2026-10-25/AUDIT.md)) : grammaire universelle 68–93 % des frappes, victime verrouillée 22–49 % du temps, aucun usage de mur, Boxer Test FAIL. Travail : EMB-001…004, SYS-001/002. Lots : `db6caf7` résolveur contextuel + agence du défenseur (verrou Lee 49 → 16 %, frappes universelles encore 66–88 %) ; lot 2 monde réactif (EMB-004, [progression](../reports/ninja-embodiment-2026-10-25/PROGRESS.md)) ; lot 3 perception de l'espace (situation « mur », l'IA amène le combat vers le décor, poteaux et pierres au centre) — le vocabulaire de frappe reste majoritairement partagé.

**Mission en cours (25/10) : Combat Convergence Breakthrough** — brief [2026-10-25-combat-convergence-breakthrough](../archive/requests/2026-10-25-combat-convergence-breakthrough.md) (sous archive/requests : `docs/active` n'accepte que les sept documents canoniques). [Rapport d'étape](../reports/combat-convergence-2026-10-25/REPORT.md), cinq lots : `e3b2932` réactions du défenseur, frappes engagées, rotations bornées, objets lancés depuis la main (vu en planches Studio) ; `8bbf439` identité dans l'échange + réaction tenue entre deux coups ; `1758922` corps projetés posés sur le vrai sol puis dérapage (relevé 8,3→0,1 stud ; le harness a maintenant le sol de Studio) ; `01388bd` plus de corps fusionnés (frames sous 2 studs : 13–24 → 0 par combat IA de 20 s) ; `307f731` whiff qui emporte le corps. Lots 2–5 mesurés côté serveur en Studio, **pas encore vus à l'écran** (client sans rendu, écran en veille) : combats A–E à vitesse normale PENDING, pas de verdict de rupture.

**Checkpoint Claude 25/10 : Movement Overhaul, passes 2–4 (Studio).** Rapport §23 : [movement-overhaul-2026-10-25](../reports/movement-overhaul-2026-10-25/REPORT.md). TECHNICAL PASS (29 suites, Movement 17 dont 2 contrôles par mutation). NATIVE_STUDIO PASS mesuré : route continue §20 en une prise pour Lee, Sasuke, Zabuza, Gaara (stick serveur) + vraies entrées pour saut/Light aérien, frappes en course, esquive en sprint ; murs horizontal/vertical, wall-jump tangentiel, poursuite → combo aérien sans pause, esquives qui tournent à chaque fois (bug d'horloge corrigé), sprint et traînée de dash par fighter. HUMAN_VISUAL/FEEL PENDING. Restes : départ de Zabuza à peine plus lent, Haku/Bee non rejoués en Studio, pas d'audit dédié du glissement des pieds.

**Checkpoint Claude 24/10 (soir) : Movement Overhaul, passe 1 (brief 2026-10-24, vidéos regardées).** Carte observé→principe→état→adaptation dans [MOVEMENT_OVERHAUL_AUDIT](../movement/MOVEMENT_OVERHAUL_AUDIT.md). Corps : acrobaties choisies par le contexte et le niveau `ACRO` de chaque fighter (salto arrière sur saut arrière lancé, salto latéral sur saut de côté lancé, salto avant sur un saut sprinté enchaîné — jamais deux de suite, salto en quittant un mur, roue / flip arrière en esquive pour les plus acrobates), annulées par toute action engagée, réception ninja accroupie bras écartés. Serveur : l'esquive rend son élan à la sortie (plus d'arrêt net). Tests : 29 suites PASS dont Movement (9, avec contrôle négatif). Studio non fait ; suite du brief (course plus basse, attaques aériennes qui gardent l'élan, murs, caméra) à venir.

**Checkpoint Claude 24/10 : lot L4-A Kimimaro + Haku (bibles KIMIMARO.md, HAKU.md), headless seulement.** Kimimaro : corps propre (phalanges, coude, circulaire, Heavy coudes croisés ; routes BoneRise / CamelliaArc / BoneReap qui recule ; riposte BoneElbow ; air genou + talon) et os qui naissent au membre avant le contact puis se rétractent (Wave1FX) ; plus de lame claire en garde. Haku : corps propre (senbon oblique, paume + pic de poignet, senbon de sortie, Heavy sur pic ; routes FrostLift / IceSlide / SenbonLow qui recule ; riposte SenbonStab ; air SenbonDive), senbon aux doigts et plaque de glace sous la glisse. Plus de lourd-après-un : le Heavy reste le même geste. Tests : 28 suites PASS. Studio non fait.

**Passe R15 commun Codex, base `b445df5` (18/10) :** contre-mouvement en strafe, continuité du pied en sortie de course, reset des anciens appuis et équilibre latéral. Un module client, trois régressions, 28 suites PASS par build et neuf tests isolation PASS. Comparaison native avant/après et parcours réel partiel ; acceptation feel/manette non close. [Rapport et limites](../archive/reports/r15-common-2026-10-18/REPORT.md). Passe préparée sur `codex/ninja-r15-common-pass` depuis le HEAD Claude, sans remplacer ses lots ; statuts MOV conservés.

**Checkpoint Claude 18/10 (14 h 30) : lot L7-B Killer Bee (bible KILLER_BEE.md), headless seulement.** Corps propre `Client/Wave3Motion` (trois prises visibles : main, coude, genou ; Heavy X ; routes ↑ BladeLift / ←→ BladeSwap / ↓ KneeKick qui recule ; riposte ElbowCut ; air : finisher X, BladeFall) ; sept lames et leurs configurations dans `Wave3FX` (présentation seule, un seul contact serveur) ; timings/portées de la bible via AttackProfile ; plus de lourd-après-un (le Heavy reste le X). Lariat, encre et tentacule conservés. Tests : suite complète PASS. **Studio** : garde (lame droite pointe basse, sept fourreaux dans le dos), L1 montante, L2 au coude, Heavy en X qui projette vus de profil ; gate native Q:Ink et Q:Mist PASS, 0 erreur. Reste à voir : la lame de genou en L3 (non captée aux clics) ; à refaire sur ND-Debug-bee (pose de garde, lame de coude/genou visibles, rien ne traverse le torse).

# État vérifié — audit incrémental combat du 18 octobre 2026

**Checkpoint Claude 18/10 (après-midi) : lot L7-A Zabuza (bible ZABUZA.md).** Corps propre : `Client/Wave1Motion` (L1 manche dans le sternum, L2 arc horizontal de hanche, L3 revers qui freine, Heavy chargé à l'épaule en diagonale pointe au sol, ↑ montée de hanche, ↓ coupe basse qui recule, ←→ arc qui couvre le flanc, air, Silent Killing) ; timings/portées de la bible via AttackProfile ; riposte au manche sur garde tenue (MoveGraphs.riposte, plus de lourd-après-un) ; garde propre via un hook générique `guard` du moteur (aucun `if fighterId`) ; couperet tenu tout le duel, lame dans le prolongement de l'avant-bras (Wave1FX). Tests : suite complète PASS (test Roster20 Zabuza). Studio Mac (Debug, clics réels vs Lee figé) : pointe basse en garde, L2/L3/Heavy lisibles comme arc/revers/diagonale, Heavy projette. Non vérifiés : HUD masqué par un humain, manette, ressenti. Suivant : L7-B Killer Bee (multi-lames).

**Checkpoint Claude 18/10 (midi) : roster cible DEC-026 dans le menu (17+3).** Brouillon Wave4 (ND-Debug-new3, jamais commité) fusionné sur le HEAD en conservant la passe R15 de Codex : Madara `Rival`, Hashirama `Sapling`, Hiruzen `Professor` (fiches *_CHILD), crochets génériques `MoveGraphs.riposte` / `Awakening.Riposte` / Counter `Move` / Attacks `retreat` ; Hinata, Temari, Kabuto hors menu (code conservé). Gate durcie (audit Codex F1/F3 : contrats obligatoires, contrôles négatifs NEG1/NEG2 qui doivent échouer, S20 exige le coup après fermeture). Défaut de jeu trouvé en natif et corrigé : le cône d'un Katon court (Arc) suivait l'auto-facing pendant l'incantation et brûlait un corps qui avait esquivé de côté — direction désormais figée à la pression. Tests : 28 suites PASS. Studio Mac (Debug) : menu à 20 vu, Madara et Hiruzen choisis à la souris et joués aux vraies touches (Madara : 3 légers au sabre, 30 dégâts) ; gate NEW + M7 natives — les trois nouveaux PASS sur séquence et contrôles de corps (routes propres, riposte, contre qui frappe, Katon devant 9 / flanc 0) ; NEG1/NEG2 échouent comme attendu ; voir le commit pour la passe finale des vingt. Non vérifiés : manette, ressenti humain, contre-jeu joué par un humain.

**Passe R15 Codex autorisée directement par l’utilisateur, base1792c40 :** réceptions indépendantes par acteur, compression/relâchement progressifs et cadence murale liée au déplacement dessiné. Deux modules client, aucun serveur/kit/graphe modifié. Trois builds reconstruits :28suites/511cas PASS chacun, neuf tests isolation PASS. Debug final ouvert séparément dans Studio, fingerprint vérifié ; clavier/souris, saut et mur observés. [Preuves et limites](../archive/reports/r15-2026-10-18/REPORT.md). MOV-005 reste IN_PROGRESS ; aucun PASS global du feel/des vingt identités. Brouillon Wave4 de Claude préservé.

**Audit Codex de `5bb52fd..aeff49a` :** M5/M6 cohérents ; clôture M7 à fiabiliser (verdict accepte séquences ratées), QA source périmée. 28 suites/508 cas + neuf tests isolation PASS ; MCP Studio connecté, logs M7 lus et S20 rejoué (3.0 dégâts après fermeture). [Preuves, portée et limites](../archive/audits/2026-10-18-5bb52fd-aeff49a/AUDIT.md). Aucun nouveau PASS feel/visuel ; les anciens constats ci-dessous restent datés.

**Checkpoint Claude 18/10 (nuit), après l'audit Codex : M1→M7 de QA-004 livrés ; bloc combat clos côté technique, rapport/synchronisation avant le bloc suivant (DEC-021).** M7 `7ebcb6a` : une séquence continue par fighter (chaîne→route→E→air→outil→chaque jutsu→garde→KO→round propre), Studio natif **20/20 PASS**, 0 erreur ([rapport](../archive/reports/convergence4/M7_GATE.md)) ; pas une partie aux vraies touches pour les vingt, ni manette, ni ressenti humain. `41364ed` M1 (marionnette persistante rendue à son contrôleur, venin jamais à travers une garde), `e0b9e6d` M2 (zones/charges bornées à Range et aux murs ; téléport non suivi hors portée/vue au release : fizzle, chakra dépensé, cooldown 0,8 s), `ba39455` M3 (un contrat de brume : ni snap/lead jutsu-outil, ni caméra qui suit, bot sur mémoire `fogAim`), `5bb52fd` M4 (grille fiable : push depuis le contact, colonne react, casts distincts par `Cast:<Id>` ; [baseline](../archive/reports/convergence4/M4_BASELINE.md)), `0f09fbc` M5 (charges posé/armé dans le snapshot et la mèche ; fenêtre Absorb visible, fermeture lisible), `0485027` M6 lot 1 (hitstop selon la nature du coup pour les routes/lourds propres ; arc du couperet). Tests : 28 suites PASS (Convergence 14 cas). Studio Mac (Debug, `DevGateCheck` lancé par `workspace:SetAttribute("NinjaDuelGate","M1,M2")`, pipeline serveur natif) : S1–S6, S8, S10, S11, S12, S15–S18, S20 PASS, 0 erreur Output ; vraies touches : marionnette de Sasori portant 2 coups puis toujours à son poste (vu), trois légers de Zabuza avec le couperet en main et son arc (vu), sphère d'Absorb vue. Non natifs : S7/S9 (murs/vue), S13/S14, S19, S21 complet, S23/S24 ; caméra dans la brume en mouvement non capturée ; manette et ressenti humain PENDING.

**Source auditée : `aeff49a7b6ebbfef24068e25e2726b9febffff04`, branche réelle `claude/ninja-duel-2026-10-14`, disponible sur GitHub.** Recontrôler le HEAD avant reprise. Le vieux main local n'est pas autoritaire. [Delta vérifié et preuves](../archive/audits/2026-10-18-feel-preparation/AUDIT.md).

**Build :20anciensIDs câblés. Cible DEC-026 :20prodiges,17conservés +3nouveaux absents.** Les anciens P1 et lacunes d’identité ont reçu des corrections/règles réelles. Le classement 2PASS/8WEAK du17/10 reste historique, pas nouvel état automatiquement reconduit. Gate native complète et feel humain non clos. Diagnostic : [ENGINEERING_REVIEW](ENGINEERING_REVIEW.md) ; petits commits ordonnés dans QA-004 de [MASTER_BACKLOG](MASTER_BACKLOG.md).

| Domaine | Fait au checkpoint | Preuve et limite |
|---|---|---|
| Roster / sélection | Liste runtime de vingt IDs uniques, tous intégrés aux définitions/attaques/graphes/motions/familles | Headless exact HEAD ; preuves natives du17/10 : menu vingt, Haku choisi à la souris et dix nouveaux rejoués via Debug. Au18/10, seulement le delta ciblé est rejoué sur le nouvel artefact ; sélection complète finale encore à prouver. |
| Combat Bibles V1 | Vingt bibles de design au18/10 :17cibles présentes, Madara/Hashirama/Hiruzen absents ; Hinata/Temari/Kabuto retirés de la cible, pas du runtime | [Index/A–E](../characters/ROSTER_20.md), DEC-026.12rubriques de chorégraphie + réemploi/uniques/priorité/gaps/lots. Aucun nouveau geste codé ni PASS Studio de ces cibles. |
| Tests | **28 suites /511 cas PASS** sur la passe R15 base1792c40 | Lune0.10.5/Luau0.743 ; Convergence14cas, Animation17cas ; neuf tests Python d’isolation PASS. Gates roster préservées. Pas de nouveau rejeu des180 sondes de l’audit précédent revendiqué. |
| Réserves actuelles du delta | Verdict M7 non fiable, assert S20 incomplet, QA ancien DevGateCheck | Audit ciblé 5bb52fd..aeff49a lié en tête ; M1–M3 livrés avant cette plage, pas rouverts depuis les anciennes sondes. |
| Identité / éveils | ChainTeleport, Ring/ZoneFree, charges/Katsu/ChainCharges, Absorb/ReflectClear, marionnette persistante et cleaver/shroud implémentés | Convergence/roster PASS ; détails et bornes natives dans l’audit incrémental. Les quatre éveils ne sont plus uniquement numériques. |
| Studio Codex | MCP connecté au Debug M7 en Play ; logs Claude lus et S20 rejoué par attribut DevHooks | Fingerprint2dc36969…0502d2 conforme au manifest Debug. S20 absorption/mêlée/fermeture PASS, kunai après fermeture3.0 dégâts. Les logs M7 comportent une première passe avec faux positifs, puis vingt lignes cohérentes ; verdict automatique à durcir. Aucun nouveau PASS feel/manette/visuel. |
| IA / anciens | Rotation de slots par famille et opportunités ajoutées ; suites anciennes PASS | Grille20 vsLeaf seed unique15–33s ; push/distincts à corriger avant retuning. Aucun nouveau crash ancien reproduit. |
| CORE4, Gaara, Lee | Combat et premières preuves Studio historiques ; qualité/feel non clos | [Bilan convergence 2](../archive/reports/convergence2/FINAL_REPORT.md). Ancien menu six, routes, dash et certains effets observés le 16 octobre ; pas acceptation globale de l’artefact courant. |
| Naruto / corps secondaires | **NATIVE_STUDIO partiel (17/10)** | Merge `caef06f`, `Bodies`, `BodyViews`, `Legion`, `NarutoFX`. Claude, Debug `dd5fa46`, `tools/studio/fighter_check.py` (vraies touches/souris) : chaîne L1→L2→L3, route vers l'avant = UzumakiKick, frappe aérienne, Shadow Clone (clone apparu, trois jabs), Rasengan façonné par un clone (touché), Multi Shadow Clone (deux clones, six jabs), éveil (clones dissipés) ; clones et fumée vus à l'image. Restent : contre-jeu côté adversaire (viser un clone), échange par substitution, kunai transformé, coût client, feel humain. |
| Temari / zones de vent | **NATIVE_STUDIO partiel (17/10)** | Merge `26c2526`, `Zones`, `Gale`, `GaleFX/GaleMotion`. Claude, Debug `dd5fa46`, fighter_check : chaîne, route Updraft, frappe aérienne, Gust (poussée), Kamaitachi, Great Gust, Rising Whirlwind (touchés), éveil Kamatari. Défaut vu : couloir dessiné comme une dalle translucide au sol → remplacé par de la poussière entraînée (`69808f4`), **pas encore revu à l'image**. Restent : vent contre projectiles/dash, plané, IA zoneuse en duel, feel. |
| Identité CORE4, couche récente | **NATIVE_STUDIO partiel (17/10)** | Merge `b25d230`, `IdentityFX`, [rapport](../archive/reports/convergence3/CORE4_IDENTITY.md). Vu le 17/10 : empreinte de paume de Neji (image figée) ; passe fighter_check complète de Minato (chaîne, launcher, air, les cinq techniques résolues, éveil). Passe d'Itachi interrompue (pont MCP injoignable en cours de route ; étapes suivantes non fiables) ; Sasuke, Neji, Gaara, Lee non rejoués sur ce HEAD. Points, sceaux, Read, marque/Chidori en mouvement : PENDING. |
| Chakra, couche récente | **IMPLEMENTED / NOT YET STUDIO-VALIDATED** | Merge `738b449`, `ChakraFX`, fil-objet/conduction/repères, [rapport](../archive/reports/convergence3/CHAKRA_PLAYER_LAYER.md). Rapport headless ; les anciennes observations du kunai de vent ne valident pas cette nouvelle couche. |
| Mouvement, réactions, caméra | Implémentés, validation partielle historique | [Mesures natives](../archive/reports/convergence/VISUAL_AUDIT.md), [contact](../archive/reports/convergence/CONTACT_AND_REACTIONS.md). Quelques défauts corrigés au fil des passes ; aucune garantie de feel final. |
| Stade | Recomposition récente vers une enceinte Chūnin | `ccd1629` ; nouvelles proportions à confronter au parcours, murs/corniches, caméra et IA dans Studio. |
| Online | Fondation serveur intégrée ; produit online non validé | [Rapport](../archive/reports/ONLINE_FOUNDATION.md) : queue casual et codes **par serveur**, sélection, duel deux humains, rematch/forfait. Deux clients/latence non prouvés ; aucune preuve de session Roblox publiée. Départ = forfait, rejoin = nouvelle session (pas de reprise transparente). |
| Progression | Fondation CORE4 intégrée ; intégration joueur incomplète | [Rapport](../archive/reports/PROGRESSION_FOUNDATION.md) et [formats](../systems/PROGRESSION.md) : arbres, validation de builds et budgets ; pas UI ni persistance réelle branchée prouvées. Budgets présents 50/80/100/120+ : faits du code, pas arbitrage économique final. |
| Inputs | Clavier/PS5 testés techniquement ; clavier réel historiquement joué | Manette physique et feel encore PENDING ; ne pas inférer l’ergonomie d’un callback. |
| IA | Combat et réponses spécifiques intégrés | Stress tests historiques headless ; utilisation complète du stade/pièges et diversité en natif restent partielles. |
| Motion Lab/outils | Lab et diagnostics intégrés, isolés du normal | Tests/smokes historiques ; disponibilité et QA de la session à revérifier selon EXECUTION_RULES. |
| Publication | **NON VÉRIFIÉE** | Pas de PlaceID/version/URL ni test live probant dans les sources examinées. L’absence de preuve ne prouve pas une impossibilité du compte. |


Artefact Debug courant SHA256 `cc2e33d505d55f5cb89908819153896c0ea48beda8f07d6ddbbe7ef6958d295d`, fingerprint `ea3b2dc525073dbc3167811a752c7a6333ab765dcafa74224e1293592dfe765b` relu dans la session finale R15 NinjaDuel-Debug.rbxlx. Normal/Debug concordent avec les hashes source du HEAD ; QA reconstruit par la passe R15 : ancien écart DevGateCheck (F2) résolu ; assertions M7/S20 toujours à corriger. Aucun build modifié par Codex.

Les preuves historiques des autres domaines ci-dessus restent datées : aucune revalidation globale implicite. Correctif harness de déplacement intégré avant les trois lots ; anciennes statistiques de duels non directement comparables. Risques antérieurs conservés : clones/décor et coût client, asymétrie des sièges/gigue, HUD chakra, IA/hazards. Les constats préparatoires d'autres systèmes restent dans leurs documents spécialisés et tickets ; ils ne changent pas la fenêtre d'exécution DEC-021.

État antérieur complet : [snapshot conservé](../archive/audits/2026-10-17-roster20/before-active/CURRENT_STATE.md). Le présent fichier possède les faits actuels ; le rapport possède seulement les preuves datées.
