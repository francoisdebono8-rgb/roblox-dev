# Transmission pour la phase commune (DESIGN, 26/12 au soir)

La direction est validée par François : plus de refonte générale. DESIGN garde le contrôle artistique : chaque écran posé est comparé à sa maquette, en ordinateur et en téléphone, avant d'être dit fini. **Validée par François le 26/12 à 22 h 39 : la phase commune est ouverte.** Pas de nouvelle version de DESIGN : on corrige, on contrôle, on juge le jeu entier. Tout est derrière `UI4`, éteint dans le jeu public. Aucune publication sans l'accord de François.

## 1. L'état, en une table

**Fini** : dans le code et vu par DESIGN dans Studio. **Posé** : dans le code, pas encore vu dans Studio par DESIGN. **Prêt** : maquettes, mesures et ressources livrées, à poser. **À refaire** : quelque chose de la maquette ne doit pas servir.

| État | Écrans |
|---|---|
| **Fini** | menu, vestiaire, village (objectif, cartes, étiquettes), `victoire`, `defaite`, `passage-de-rang`, `combat`, `nouvelle`, `niveau`, `annonces`, `chargement`, `dialogue`, `confirmation` (ordinateur) |
| **Corrigé le 27/12, à revoir** | `affiche` (nom), `combat-impact` (« K.O. »), `progression` et `defi` (tête) : boîte INBOX-DEV-CORRECTIONS-20261227 |
| **Posé** | `erreur`, `verrouille`, `creation`, `premier-combat`, `duels` |
| **Prêt** | `choix-maitre`, `joueurs`, `classement`, `tournoi`, `inscription`, `marche`, `boutique`, `achat`, `achat-fait`, `choix`, `reglages`, `commandes` |
| **Sans dessin de maître** | `combattants` et `dojo` : la composition se pose avec ce que le jeu montre déjà ; DESIGN ne dessine ni les maîtres, ni leurs techniques |
| **Manque** | rien. Les feuilles du `dojo` demandées par DEV sont là : `dojo-apprise`, `dojo-style`, `dojo-arts` |

« Fini » ne veut pas dire jugé sur un vrai téléphone, à la manette, ni au bout d'un vrai duel : personne ne l'a encore fait.

## 2. Provisoire, manquant, dépendant

| Quoi | Nature | Qui |
|---|---|---|
| Les six hauts du DESIGN sur le corps unique | **cousus et mesurés**, sur la branche `work/design-vetements-corps-unique` ; ils entrent quand François a validé les corps | DESIGN |
| L'épaule des manches longues quand le bras se lève | un réglage : `OutfitDress.SKIN_UP` à 0 | ANIMATEUR |
| Une seule pose de victoire, une seule de défaite | provisoire | ANIMATEUR |
| Vraies auras presque invisibles en plein jour | provisoire : c'est le dessin derrière qui les montre | ANIMATEUR |
| Éclat d'encre au contact | manquant | ANIMATEUR |
| Les huit maîtres | Décision de François (26/12, 22 h 54) : **on ne touche pas aux maîtres**. Ni redessin, ni remplacement. Le sujet est clos | |
| Musique et rue séparées, écran calme | manquant | DEV |
| Prix en Robux (`GetProductInfo`) | manquant ; la maquette écrit 000 exprès | DEV, François pour les offres |
| Un seul module pour confirmer, dire une erreur, dire « pas encore » | manquant | DEV |
| Son du métal frappé (`passage-de-rang`) | manquant | DEV choisit, DESIGN écoute |
| Maquettes V6 à V8 dans le fichier Figma | ne bloque rien (François) : les sources sont les `.svg`. Quota gratuit épuisé. Les `.svg` à calques nommés s'y glissent à la main | François, ou au retour du quota |

## 3. Où est chaque chose

| Besoin | Chemin (sous `docs/design/systeme/`, sauf mention) |
|---|---|
| Sources modifiables | `maquettes/a-integrer/*.svg`, ordinateur et téléphone |
| Places, tailles, couleurs, corps de texte | `maquettes/a-integrer/mesures.json` |
| Éléments séparés et transparents | `maquettes/elements/`, table par écran dans `RESSOURCES.md`, places dans `maquettes/ressources.json` |
| Icônes, alphabet, encres, visages, auras, personnages à nous | `icones/`, `lame/`, `encres/`, `visages/`, `illustrations/` |
| Couleurs, polices, temps, tailles minimum | `jetons.json` ; dans le code `Ink.C`, `Ink.FONT`, `PageKit` |
| Adaptation, gestes, états, sons | `ECRANS.md`, premier chapitre puis chaque fiche |
| Personnages, contour, poses | `PERSONNAGES.md` |
| Mouvements de référence | films dans `docs/reports/design-ecrans-2026-12-25/v7/` et `v8/` ; temps dans `ECRANS.md` |
| Refaire une ressource | `tools/design/preparer.sh tout`, puis `tools/design/atelier_v6/` |

Rien à téléverser chez Roblox. Une seule dépendance extérieure : la police Inter, `rbxassetid://12187365364`.

## 4. Par discussion

**DEV**
1. Suite proposée après le passage dans le jeu (`ENVIRONNEMENT.md`) : les deux P0, puis `creation`, `duels`, `premier-combat`, et ensuite `dojo` **avec les signes, sans les dessins**, `joueurs`, `classement`.
2. `Ink.picture("FlareFlame")` est prête : blanche, à teinter par `InkLogic.chakraOf(nature)` pour le niveau gagné.
3. Tout personnage posé sur une page passe par `FightBody` : il est encré tout seul. Ne pas remettre de lumière par-dessus.
4. Tes écarts sont acceptés : « point », « Just above you… », « Other duels », « Hit back to fight », « Waiting », « Fight », le téléphone à droite des boutons de Roblox. « Not enough Ryō » suffit pour le moment.
5. J'ai touché à tes fichiers, le moins possible : `MovePreview.shot` (copie du joueur), `FightBody` (encre, sourcils, `near`), `FightEnd` (`GRADE`, `NEAR`, flou qui monte), `RankUp.clear` (gains hors de la bande sur écran large). Tests mis à jour.

**ANIMATEUR** : `PERSONNAGES.md` § 5. Le corps unique d'abord.

**CM** : victoire, défaite et affiche se filment maintenant (Maj + F3 dans une place de travail). Montrer le jeu, jamais une maquette ni une image de `tools/ui`.

**OUTILLEUR** : à passer dans ta partie complète, `UI4` allumé : un vrai duel jusqu'à la carte de fin sur chacun des quatre lieux ; le coût de l'affiche sur un vrai téléphone (deux corps, douze à seize copies).

## 5. Le contrôle, écran par écran

1. Sans Studio : `python3 tools/design/controle/comparer.py <maquette> <scène>`, ordinateur puis `-telephone`. Il juge les mots et les places, **pas les personnages**.
2. Dans Studio : Maj + F3, en 16:9, en écran large (2,25 pour 1) et en iPhone 14 simulé.
3. DESIGN pose la capture à côté de la maquette et écrit l'écart dans `CONTROLE.md`. Un écart accepté va dans `tools/design/controle/accords.json`.
4. L'état change dans la table ci-dessus et dans `INDEX.md`.
5. Refuser un écran : un deuxième rouge, un texte sous 13 px, une cible sous 44 px, un personnage sans contour, un cadre posé sur le jeu.

## 6. Ce que DESIGN suit pendant la phase commune

1. Chaque écran posé, le jour même : ordinateur, téléphone, puis Studio à son tour.
2. Avec l'ANIMATEUR, les défauts relevés par François : mains en pinces, épaules dans la tunique, corps rigides, rival de l'affiche moins travaillé, vêtements sans volume.
3. Les petits textes : les grandir sur l'affiche et les cartes de fin s'il y a la place, après les avoir vus sur un vrai téléphone.
4. Un vrai parcours, de la forêt au premier rang : transitions, sons, gestes.
5. Le village ([`ENVIRONNEMENT.md`](ENVIRONNEMENT.md)) : des propositions, jamais une retouche sans le responsable.
6. Une régression vue après le travail d'une autre branche se dit tout de suite dans la boîte de réception, avec la capture et le commit.

L'ordre de dimanche 27 reste celui de la passe commune 6 : un seul Studio à la fois, DESIGN après l'ANIMATEUR.
