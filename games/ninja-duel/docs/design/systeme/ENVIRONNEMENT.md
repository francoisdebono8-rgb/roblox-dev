# Le jeu entier vu par DESIGN (27/12, 0 h)

Demande de François du 26/12, 22 h 53 : le monde, le mouvement, l'intégration. **Rien n'a été changé** : chaque point est une proposition à celui dont c'est le périmètre. NATIVE_STUDIO ; ce n'est pas l'avis de François.

**Vu** : une place à part, version `277f4b1a`, `UI4` allumé, ordinateur puis iPhone 14 simulé. Le vrai parcours : forêt, bandit, porte, création, choix du maître, menu, page Duels, deux duels classés (Onigiri Ken, Hiccup Hana), retour au village. Une fois le combat lancé, l'IA du jeu tenait le personnage (`autopilot`) : la caméra et les écrans sont ceux d'un joueur, les gestes non.
**Planches annotées** : `docs/reports/design-ecrans-2026-12-25/monde/`. Le film est chez François, il est trop lourd pour le dépôt.

**Pas vu** : un vrai téléphone, la manette, le toit de l'hôpital en duel, les 24 lieux un par un, la fluidité (l'enregistrement ralentissait le Mac). Aucun intérieur où l'on entre à pied n'a été trouvé, sans fouille complète ; l'atelier et la salle des techniques s'ouvrent par le menu. Le chargement et le dialogue de la porte ont été remplacés par DEV pendant ce passage : à revoir.
**Suite, 27/12, 1 h** : la direction par quartier, les 24 lieux mesurés et l'essai de la forêt sont dans [`MONDE.md`](MONDE.md). Le chargement, le dialogue et la question ont été revus dans Studio : conformes (`CONTROLE.md` § 6 bis).
**Découpage** : aucun document ne nomme « les sept quartiers » ni « les quatre lieux de duel ». DESIGN a pris sept zones (sud, centre, nord, stade, lac, est, ouest et domaines) et quatre lieux (grande rue, lac, entraînement, grand carrefour).

## P0 : à corriger avant que François joue

| | Problème | Vu | Piste | À qui |
|---|---|---|---|---|
| 1 | **L'affiche porte un autre nom que l'adversaire** : « The Loudmouth » pour Onigiri Ken, « The Fated Genius » pour Hiccup Hana | deux affiches sur deux | `FightPoster` écrit `ui.fullName(b)`, qui prend le nom du maître tant que `b.who` n'est pas arrivé ; la barre de vie, une seconde après, a le bon ; `data.dare.who` aussi. Cause déduite du code, pas prouvée | DEV |
| 2 | **« Talk to the Loudmouth, , , the Ramen Stand »** ; pareil sur les étiquettes | à chaque fois | `[•▪]` dans un motif Luau vaut des octets, pas des signes : un point donne trois virgules. `VillageHud` 98, `HubClient` 1225, `PageMenu` 249. Deux `gsub`, un par signe | DEV |

| 2 bis | **Le toit de l'hôpital est à l'intérieur du bâtiment** depuis l'hôpital du 24/12 : duel dans un vide blanc, maître `Flashstep` enfermé dans les murs | vu et mesuré, 27/12 | **corrigé, 27/12** : terrasse à y 81,5, cercle de 21 autour de (-108, -3429,5), le maître près de la rambarde (-62, -3418). À revoir dans Studio | DEV |
| 2 ter | **Le grand carrefour a l'arbre du marché entre les deux combattants** (depuis le 25/12) | vu et mesuré, 27/12 | **corrigé, 27/12** : centre (0, -2800), le long de l'avenue : le joueur part au sud et regarde l'arbre, les échoppes et la falaise. À revoir dans Studio | DEV |

## P1 : ce qui fait baisser la qualité

| | Problème | Proposition | À qui |
|---|---|---|---|
| 3 | **La caméra traverse l'adversaire juste avant « Begin »** : son dos remplit l'écran un court instant (un début de manche sur trois, planche 1) | garder la caméra hors des deux corps pendant ce passage, ou couper net vers la vue de combat | DEV |
| 4 | **La création du ninja est tout ancienne** : c'est le premier menu | poser `creation` avant `dojo` | **posée, 27/12** (`Client/CreatorInk`) |
| 5 | **Le choix du maître est ancien** | maquette faite le 27/12 : `choix-maitre-arrivee`, `choix-maitre` ; on ne touche pas aux maîtres | **posé, 27/12** (`Client/ModelInk`) |
| 6 | **La page Duels est ancienne**, un clic après le menu neuf | poser `duels` juste après `creation` | **posée, 27/12** (`Client/DuelPage`) |
| 7 | **Restes d'avant dans le jeu** : boutons 1 à 4 et « Click / Strike » du village (aussi au téléphone), consignes du premier combat, « Follow the path » et la ligne « Shift run, Space twice » (**elles restent aussi par-dessus l'affiche, la question et le dialogue**), « K.O. », bulles des rivaux | `premier-combat` pour les consignes ; `FightHud.SIGNS` pour les boutons | **corrigé, 27/12** : « K.O. », bulles, techniques du village, consignes, « Follow the path » sous toutes les pages, ligne des touches retirée. Restent « Click / Strike » |
| 8 | **La peau traverse la tunique**, surtout le bras replié dans le dos au repos ; mains en pinces | le corps unique. D'ici là, retirer du repos le geste du bras derrière le dos | ANIMATEUR |
| 9 | **Deux visages** : sourire d'origine dans la rue, visage dessiné dans les pages | porter le visage dessiné dans la rue, sinon le même style simplifié | ANIMATEUR et DEV |
| 10 | **La tête cache celui qui parle** : bandit, rivaux, coup final | décaler la caméra d'épaule, ou effacer le joueur à moins de 6 studs | DEV |
| 11 | **La forêt n'est pas du même jeu** : 44 à 46 % de l'image presque noire sur deux vues, 2 à 5 % dans la plupart des rues ; feuillages en boules, rochers en cubes, sols coupés en lignes droites | dans l'ordre : éclaircir les troncs, leur donner l'écorce du village, arrondir les rochers, casser le bord des sols, poser des buissons | ANIMATEUR |
| 12 | **Le soleil brûle les murs jaunes** (jusqu'à 9 % de l'image au maximum de clarté), et **la peau se perd** : contraste de 1,1 à 1,6 sur la plupart des sols | essayer `Look.VILLAGE` exposition 0,22 puis 0,12 ; ensuite un contour d'encre sur le joueur seul. Deux essais séparés, avec captures. La lumière générale passe par François | DEV, avec ANIMATEUR |
| 13 | **Têtes coupées droit** dans `progression` et `defi`, ordinateur et téléphone | plus d'air au-dessus des cheveux dans le portrait | DEV |
| 14 | **Le mur cassé est un disque noir** qui flotte, visible de profil | le plaquer au mur, le bord en bois brisé, le fond brun plutôt que noir | ANIMATEUR |
| 15 | **L'adversaire entre gris**, sa peau arrive une seconde après | attendre qu'il soit habillé avant de le montrer | DEV |
| 16 | **« Your First Duel »** reste l'objectif après deux duels classés gagnés | compter aussi ces duels, ou changer la phrase | DEV |

## P2 : à faire quand on y passe

- **Village (ANIMATEUR)** : stèles du cimetière sans gravure ; cour du domaine clos vide ; hôpital sans enseigne ni entrée côté avenue ; stade bas, sans rien qui annonce les tournois ; stèle de l'entraînement en verre vide ; dos des échoppes ; vitres claires d'un côté de la maison, sombres de l'autre ; chemin de pierre sous l'eau du lac ; bains d'un rouge uni ; joints des pavés trop marqués ; muraille nue.
- **Combat** : anneau rouge trop vif et plat, il traverse les rochers (DEV) ; troncs au milieu du cercle d'entraînement, poteaux devant l'action (ANIMATEUR).
- **Textes (DEV)** : « Naruto uzumaki rendan », « again! Right now! » : majuscules perdues ; la ligne sous le nom de l'affiche passe derrière la jambe ; l'objectif se lit mal sur un mur clair.
- **À reproduire** : une carte de victoire remplacée en moins de deux secondes par le duel suivant, sans clic de ma part. L'autre est restée.

## Ce qui marche, à garder
La grande rue et ses lanternes, le lac, le conseil, l'arbre et le marché du carrefour. Le chemin de la forêt qui mène l'œil à la porte. Le menu, la victoire, le niveau, la barre de vie.

## Comment on en décide
1. Un seul réglage à la fois, une capture avant et après au même endroit. Les « avant » sont dans les planches.
2. Le responsable fait l'essai à son tour dans Studio ; DESIGN répond le jour même et écrit le résultat ici.
3. Un changement que tout le monde verrait passe par François.
