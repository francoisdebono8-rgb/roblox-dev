# Les personnages des écrans (26/12, au soir)

Priorité graphique de François : que le personnage d'un écran vaille l'écran. Ce qui suit est dans le code et vu dans Studio, sauf ce qui est marqué autrement.

## 1. Pourquoi ils paraissaient si simples

| Cause | Où | État |
|---|---|---|
| **L'image jugée n'était pas le jeu.** `tools/ui/dessine.py` contrôle les mots et les places sans Studio ; il met des boîtes à la place des corps et rien derrière. Je l'ai envoyée comme « rendu actuel », c'était mon erreur | `v8/captures/10-controle-…` | une image de cet outil ne se montre plus comme un rendu |
| Aucun contour : un `ViewportFrame` n'affiche pas les `Highlight` | `FightBody` | **corrigé** |
| Lumière trop forte : mains et front brûlés, aucune ombre | `MovePreview.shot` | **corrigé** pour les pages de combat |
| Son propre corps absent de l'affiche : un personnage de joueur ne se copie pas sans `Archivable` | `MovePreview.shot` | **corrigé** |
| Deux paires de sourcils chez le rival : son visage cousu (`Head_Ink_…`) sous le nôtre | `FightBody` | **corrigé** |
| Le bras levé sort par la poitrine | `InkBody.shrug` | **corrigé** |
| Pose de défaite sans intention (deux bras qui pendent, petit dans l'image) | `MenuPoses.Kneel`, `KneelOn` | **refaite** |
| Manches ouvertes, trous à l'épaule : trois corps différents pour les mêmes vêtements | tenues | **ANIMATEUR**, corps unique, après lundi 28 |
| Mains ouvertes en griffe : la main du personnage Roblox du joueur ne se ferme pas | avatar | limite ; à compenser par la pose |

## 2. Ce que le jeu fait maintenant : `Client/InkBody`

Le vrai corps du joueur, avec ses cheveux, ses vêtements et son bandeau, traité comme un dessin. `FightBody` s'en sert seul : affiche, victoire, défaite, passage de rang et niveau en profitent sans rien changer.

- **Contour extérieur** : huit copies noires du corps (six au téléphone), décalées tout autour, derrière lui. Largeur : hauteur de l'image / 210, entre 1,5 et 4 px.
- **Contour intérieur** : une copie noire un peu plus grande, reculée, de ce qui passe devant lui : tête, cheveux, bandeau, mains, avant-bras. Jamais d'une partie sous un tissu.
- **Lumière** : de face, haute, à sa gauche ; ombre violette, lumière chaude (`IB.AMBIENT`, `IB.LIGHT`, `IB.FROM`).
- **Douze images par seconde** : il bouge comme un dessin animé, et le contour ne traîne jamais derrière lui.
- **Coût** mesuré sur le Mac, deux jeux de contours superposés (16 copies) : +0,5 ms de carte graphique, +0,2 ms de processeur. **Pas mesuré sur un téléphone.**
- **Options de `FightBody.new`** : `px` (largeur du trait), `near` (cadrer plus près ; 0,12 pour la défaite), `turn`, `moves`, `face`.

**Essayé et écarté** : l'ombre en aplat à deux tons. En poussant la lumière, la limite devient nette mais les couleurs brûlent en blanc : un `ViewportFrame` ne plafonne pas la lumière avant de l'ajouter. Le dégradé doux reste.

## 3. La mise en scène

- **Le lieu du combat reste derrière**, flou. Victoire : chaud, lumineux. Défaite : vidé de ses couleurs, plus sombre, un peu froid (`FightEnd.GRADE`). Le flou monte en 0,45 s, avec la bande.
- `BlurEffect` floute toute la vue du monde, et le personnage de la page n'y est pas : il reste net. C'est l'effet de profondeur voulu, sans réglage de distance.
- **Cadre** : victoire en pied, la main passe le bord de la bande ; défaite plus près, tourné vers le mot.

## 4. Quand se servir d'une illustration

| Qui | Quoi |
|---|---|
| Le joueur | **toujours son vrai corps.** Une image ne porterait pas sa tenue |
| Un rival présent dans la scène | son vrai corps, par `FightBody` |
| Un villageois ou un rival **à nous**, toujours habillé pareil, absent de la scène (chargement, annonce, dialogue à distance) | son illustration, `illustrations/personnages/` : ken, riku, sumi, yuki, jun, mimi, goro, nao, nobu, hana, pogo, wataru, le garde, le voyou |

Pour en mettre une dans le jeu : la passer dans la forme de `InkPictures` (comme `auras6.py --fx`), environ 25 Ko par personnage en pied, et l'appeler par `Ink.picture`. Aucune n'est embarquée aujourd'hui : aucun écran posé n'en a besoin.

**Les huit maîtres ne sont pas illustrés.** Décision de François (26/12, 22 h 54) : **on ne touche pas aux maîtres**. DESIGN ne dessine et n'extrait que des personnages à nous. `combattants` et `dojo` se posent avec ce que le jeu montre déjà et les signes des techniques.

## 5. Ce que DESIGN demande à l'ANIMATEUR

1. **Le corps unique** (`World.RIG`) et les tenues recousues dessus : c'est ce qui se verra le plus, avant toute nouvelle pose.
2. Trois variantes de victoire et deux de défaite, au format de `MenuPoses` (articulation vers rotation), pour ne pas toujours revoir la même.
3. Un geste d'entrée de 0,6 s avant la pose de victoire : aujourd'hui il glisse de 70 px vers le haut en apparaissant.
4. Au-dessus de 90°, une épaule suit déjà le bras (`InkBody.shrug`, 0,24 stud dehors, 0,26 en haut) : ne pas la corriger deux fois.

## 6. L'examinateur du tournoi : The Class Rep (référence de François, 31/12)

Image : `docs/references/personnages/examinateur-20261231.jpg`. Un personnage à nous, jeune et sûr de lui ; il remplace l'ancien corps en blocs posé par `Hub.placeProctor`. Son nom, choisi par François le 1er janvier (« genre le délégué de classe ») : **The Class Rep**.

| Pièce | Ce qu'on reprend | Couleur |
|---|---|---|
| Corps | le corps unique, taille d'un joueur, peau claire | 240, 194, 160 |
| Haut | la tunique croisée (`Tunic`), **manches courtes ouvertes à ajouter**, galon clair au col et au bord, maille sous le col | tissu 40, 42, 66 ; galon 214, 204, 196 |
| Ceinture | étoffe nouée, le nœud à sa gauche, deux pans | 177, 158, 141 |
| Sacoche | une poche à rabat, à sa droite | 149, 127, 104 |
| Bas | le pantalon bouffant arrêté sous le genou (`WrapPants`) | tissu 75, 68, 68 ; bandes 216, 197, 184 |
| Pieds | les sandales (`Sandals`) : les bottes hautes cachaient les bandes | bleu nuit |
| Tête | cheveux en pointes (`HairSpiky`), bandeau large de la Feuille, plaque un peu de travers | cheveux 83, 59, 47 ; bandeau comme la tunique |
| Visage | sourcils décidés, sourire d'un seul côté, un trait fin sur chaque joue | yeux 52, 40, 38 |

- **Pose** : bien droit, poings fermés le long du corps, le poids sur une jambe.
- **Le minimum pour la bêta** : ces pièces existent toutes, sauf les manches et la sacoche. Sans elles il est déjà juste ; elles peuvent suivre.
- Il doit se reconnaître à trente studs : tunique sombre, ceinture claire, bandes blanches aux mollets.
- **Dans le jeu** (01/01) : `Shared/Rivals.PROCTOR`, avec deux pièces à ses couleurs que personne ne peut acheter (`TopTunicRep`, `BottomWrapRep`). Restent pour l'ANIMATEUR, après la bêta : les manches courtes, et la sacoche sur la hanche (elle est dans le dos, `BackPouch`). Son visage est dessiné comme celui des maîtres (`Shared/Face`) : un trait à chaque joue, le sourire en coin.
- **Son caractère** : premier de la classe, un peu chef, il connaît le règlement par cœur et tout le monde l'aime bien quand même. Ses phrases sont au CM.
