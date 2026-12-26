# V7 : les finitions, et ce qui est prêt pour la phase commune (DESIGN, 26/12)

Demande de François, 26/12, 14 h 04 : menu, identité, vestiaire, combat et progression, animations, puis « préparer l'ensemble de ton travail pour que le développeur puisse reprendre directement tes réalisations ».

- **Pour intégrer** : `docs/design/systeme/INDEX.md`. Il sépare ce qui est dans le jeu de ce qui est en maquette.
- **Films** : `parcours-ordinateur.mp4` (43 s : village, menu, navigation rapide, vestiaire, retour ; deux prises bout à bout, la capture de Studio s'arrête à 30 s) et `parcours-telephone.mp4` (22 s, iPhone 14 simulé).
- Tout est derrière `UI4`, éteint en production. Rien n'est publié, rien n'est téléversé.

## Ce qui a changé dans le jeu
**Menu**
- Entrées plus grandes et plus espacées ; dessins et titres réduits d'environ 12 %.
- « Settings » a son dessin (une cloche) et son geste (il tend l'oreille) : les six entrées en ont un.
- Le dessin suivant est posé d'un coup de pinceau par-dessus le précédent. On peut changer d'entrée tous les dixièmes de seconde : rien n'attend.

**Lettres**
- La police découpée et le trait rouge ne servent plus qu'au nom de la page et à l'action. Le reste est en Inter, y compris dans la rue et sur la grande carte.

**Village**
- Carte ronde 16 % plus grande, avec une épingle rouge sur l'objectif, retenue au bord quand il est loin.
- La grande carte a quitté l'ancien panneau noir : même langage que le menu, « tu es ici » et la même épingle.

**Vestiaire**
- Aucun vêtement ne touche son voisin : il se tourne, puis rétrécit s'il le faut (testé).
- Chaussures, protège-bras et masques sont posés sur une étagère au lieu de pendre.
- Un seul mot par état : *Worn*, *In use*, *Yours*, le prix, *To earn*.
- Il regarde ce qu'il essaie, là où c'est sur lui.
- Téléphone : pour les bas et les chaussures, il recule sur une marche et on le voit en entier.

## Défauts trouvés en filmant, corrigés
| Défaut | Vérifié |
|---|---|
| Ouvrir le menu poussait le joueur de 2 à 3 studs dans la rue : son double le heurtait | 0,00 stud sur 14 ouvertures |
| Son corps nu un cinquième de seconde à l'ouverture et à chaque essayage | relu image par image sur le film |
| Visage absent une image à chaque changement d'expression | idem |
| Un passant plein écran quand la caméra revient | plus vu sur les deux prises suivantes |
| « The tailor is laying out your clothes » restait affiché | plus vu |

Sur le film, au retour du vestiaire, on voit encore deux silhouettes pendant un instant : c'est le premier défaut, corrigé juste après la prise.

## Vérifié (NATIVE_STUDIO, observé par Claude, pas l'avis de François)
- Ordinateur 1920 × 1080 et 1280 × 720, clavier et souris ; iPhone 14 simulé, au clavier.
- 45 images par seconde dans le village avec une seule fenêtre Studio ; la pire image du vestiaire : 0,23 s, au premier essai d'une paire de bottes.
- Tests : `Pages.spec` 25.

## Pas vérifié
- Un vrai téléphone, une vraie manette, une tablette (vue en V6 seulement), « réduire les mouvements » depuis ces changements.
- Les sons : chargés et mesurés, jamais écoutés par quelqu'un.
- L'étiquette au-dessus d'un personnage : les captures de Studio ne la montrent pas.
- Une fois sur 14, le joueur avait bougé de 5 studs après la fermeture du menu. Pas reproduit en huit essais ; peut-être une touche pressée dans la fenêtre.

## Ce qui reste
- **Maquettes seulement** : combat, techniques, progression, passage de rang, choix du combattant, affiche, victoire, défaite (18 écrans, ordinateur et téléphone, avec leurs mesures).
- **Encore l'ancien langage** : boutique, tournoi, pages de réglages, chargement, dialogues du début.
- **ANIMATEUR** : pointes de la tunique en couches, pantalon qui traverse les chaussures, aisselles ouvertes de mes hauts cousus.
- Les dessins des techniques n'existent que pour le Vengeur ; il manque sept combattants.
- Figma : les maquettes V6 et V7 n'y sont pas (quota mensuel consommé), elles sont en SVG à calques.
- JAANUS et Game UI Database, demandés par l'OUTILLEUR : pas encore essayés.
