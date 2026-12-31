# Contrôler un écran intégré contre sa maquette (V8, 26/12)

DESIGN fait ce contrôle après chaque écran posé, et reste responsable du résultat. Rien ne passe « en jeu » dans l'INDEX sans lui.

## 1. Quand
1. DEV annonce l'écran dans la boîte de réception, avec les écarts qu'il a dû faire.
2. DESIGN contrôle **le jour même**, d'abord sans Studio, puis dans Studio quand son tour vient.
3. Chaque écart est corrigé ou accepté par écrit. Un écart accepté va dans `tools/design/controle/accords.json`, avec sa raison.

## 2. Sans Studio, en deux minutes
`tools/ui/dessine.py` (du DEV) dessine le vrai code du jeu. La comparaison :
```
python3 tools/design/controle/comparer.py combat combat@1600x900
python3 tools/design/controle/comparer.py combat-telephone combat@844x390t
```
Elle écrit dans `/tmp/controle/` une planche (maquette, jeu, l'un sur l'autre, différences) et la liste des écarts, mot par mot. Elle sort en erreur s'il reste quelque chose à traiter. L'écran doit avoir une scène dans `tools/ui/apercu.luau` : le DEV l'ajoute en le posant.

## 3. Dans Studio
1. L'écran ouvert en jeu, à 1600 × 900, puis en iPhone 14 paysage (simulateur d'appareil).
2. Faire tourner `tools/design/controle/releve.luau` côté client, garder sa réponse dans `releve.json`, et prendre la capture au même moment.
3. `python3 tools/design/controle/comparer.py duels --image capture.png --releve releve.json`
4. Filmer dix secondes : ouvrir, changer de choix trois fois vite, agir, fermer.

## 4. Ce qu'on juge

| | Toléré | Qui corrige |
|---|---|---|
| Place d'un mot | 2,2 % de la hauteur (20 px sur 900) | DEV |
| Taille d'une lettre | 14 % ; jamais un `TextSize` sous 13 | DEV |
| Couleur | une nuance (distance 40 sur 441) | DEV |
| Police | Inter pour lire, Lame pour les noms ; plus une seule ancienne police | DEV |
| Rouge | un seul par écran | DESIGN |
| Cible au doigt | 44 px | DEV |
| Dessin flou, déchiré ou étiré | rien | DESIGN |
| Mouvement | les temps d'`ECRANS.md`, à 50 ms près ; se reprend en route | DEV |
| Pose, vêtement, effet | rien ne traverse | ANIMATEUR |
| Réduire les mouvements, manette, téléphone | tout reste faisable | DEV, avec DESIGN |

Puis la question que la machine ne pose pas : côte à côte à la taille d'une vignette, voit-on **la même image** ? Sinon, dire en une phrase ce qui s'est perdu.
Preuves, à ne pas confondre : TECHNICAL (tests), NATIVE_STUDIO (vu dans Studio), HUMAN_VISUAL_FEEL (François), LIVE_ROBLOX (en ligne).

## 5. Premier contrôle : du défi à la victoire (26/12, sans Studio)

| Écran | Ordinateur | Téléphone | Reste |
|---|---|---|---|
| `affiche` | 3 mots sur 3 | 2 sur 2 | rien |
| `combat` | 19 sur 19 | 10 sur 10 | « Ready » en `TextSize` 11 au téléphone |
| `victoire` | 6 sur 6 | 6 sur 6 | le niveau gagné en rouge : un deuxième rouge |
| `defaite` | 5 sur 6 | 5 sur 6 | le même rouge |

Les écarts acceptés sont dans `tools/design/controle/accords.json`. À voir dans Studio : les corps, les têtes, le flou, le contraste sur la rue, la caméra.
Limite : `releve.luau` n'a pas encore tourné dans Studio.

## 6. Deuxième contrôle : tous les écrans posés (26/12, 23 h, sans Studio)

Dix écrans, ordinateur et téléphone (`combat-impact` à part) : `affiche`, `combat`, `victoire`, `defaite`, `passage-de-rang`, `progression`, `nouvelle`, `niveau`, `annonces`, `defi`. **Tous les mots sont conformes ou l'écart est accepté**, avec sa raison dans `accords.json`. Un écart accepté n'est plus surveillé au pixel : le regarder à l'œil dans Studio.

**Le point qui restait** : les quatre chiffres « 1 2 3 4 » du village s'affichent bien, avec les anciens boutons, dès qu'un maître est choisi.

**Vus dans Studio le 26/12 au soir** : les dix, ordinateur et iPhone 14 simulé, et un vrai duel. Résultat dans `ENVIRONNEMENT.md`, planche 6.

### 6 bis. Les écrans d'arrivée, dans Studio (27/12, ordinateur, version `01ea1fe0`)

| Écran | Vu | Reste |
|---|---|---|
| `chargement` | le pinceau découvre la Porte, le trait avance, les conseils tournent : conforme | la petite ligne du bas est tout juste lisible : un cran de plus |
| `dialogue` | la caméra, le lin, le nom, les deux phrases : conforme | « Follow the path » et la ligne des touches restent par-dessus |
| `confirmation` | la bande, le mot, l'action rouge, son corps encré : conforme | les mêmes deux textes d'avant restent derrière et devant |

Le téléphone n'a pas été revu dans Studio pour ces trois-là.

**Sans Studio, avec le vrai code (27/12, 1 h)**, ordinateur et téléphone : `chargement`, `dialogue`, `premier-combat`, `confirmation`, `erreur`, `verrouille`. **Tous conformes.** Les écarts sont acceptés dans `accords.json` : les touches s'appellent « Enter » et « Backspace », et « I know how to fight » se range après « Controls ». Deux remarques, pas des blocages : pendant une leçon, « SHIFT, Lock on him » ajoute une deuxième consigne, à cacher ; et `verrouille` montre encore la silhouette dessinée d'une technique, le signe suffit (`ND_UI_CAS=signe`).

### 6 ter. Les pages posées dans la nuit du 27/12 (sans Studio, version `a46a6314`)

| Écran | Verdict | À reprendre |
|---|---|---|
| `creation` | **conforme**, ordinateur et téléphone. L'onglet « Outfit », que je n'avais pas dessiné, est bon : lui de près, dans les mêmes ronds. Les chevrons et les losanges aussi | rien |
| `duels` | **conforme**, ordinateur et téléphone. « Look for a player instead » sous le rang au téléphone : gardé | la phrase passe sur le front du rival quand elle est longue : la couper en deux lignes avant son visage. « Challenge » seul quand le nom ne tient pas dans le trait rouge |
| bulles dans la rue (`parle`) | **adoptées** : du lin, le nom sur un trait de nuit, un coin vers lui | rien |
| « K.O. » | dans la bonne main, le bas de l'écran vide | rien |

Le grand carrefour est bien au centre mesuré (0, -2800) et le toit de l'hôpital sur la terrasse. Le long de l'avenue plutôt qu'en travers : meilleur que ma proposition, on part face au grand arbre. **La forêt n'est pas encore commencée.**

### 6 quater. Le tableau de la bêta (31/12, version `53564bec`)

Dessin validé contre vrai code (`tools/design/controle/tout.py`), puis regardé. **TECHNICAL** : la colonne Studio se remplit au créneau du DESIGN, `UI4` allumé.

| Écran | Ordinateur | Téléphone | Studio |
|---|---|---|---|
| chargement, annonces, défi, question, dialogue, voyou | PASS | PASS | chargement, dialogue, question : PASS le 27/12, ordinateur |
| création, choix du modèle à l'arrivée | PASS | PASS | à voir |
| menu, duels, joueurs, classement | PASS | PASS | menu : vu le 27/12 ; le reste à voir |
| qui se bat (combattants), affiche, combat, premier combat | PASS | PASS | combat : vu le 27/12 ; affiche : mauvais nom corrigé depuis, à revoir |
| victoire, défaite, passage de rang, niveau, nouvelle, ton chemin | PASS | PASS | victoire, niveau : vus le 27/12 ; le reste à voir |
| marché, achat | PASS | PASS (sept mots plus serrés, accepté) | à voir |
| techniques (trois planches validées le 27/12) | PASS | PASS | à voir |
| tournoi, inscription | PASS | PASS | à voir |
| réglages, commandes | PASS | PASS | à voir |
| boutique de la bêta : « Fighters », « Ryō », le code | PASS | PASS | à voir ; Outfits, Rare looks et VIP reviennent avec leurs produits |
| un maître chez lui, le surveillant | PASS | PASS | à voir |
| « The eight » (deux rails de quatre) | PASS | PASS | à voir, avec les vraies têtes |
| le code d'un ami, personne en ligne | PASS | PASS | à voir |
| la course sur les toits, les cibles | PASS | PASS | à voir |
| l'attente d'un autre joueur, « Stop » | essais du DEV | essais du DEV | à voir : pas de dessin |
| les noms dans la rue, la marque d'un défi, le chat | essais du DEV | essais du DEV | **à regarder en premier** : pas de dessin |

#### Vu dans Studio le 31/12 au soir (NATIVE_STUDIO, `c196cea7` + les tenues corrigées, `UI4` allumé)

La colonne Studio ci-dessus date du matin ; ceci la remplace.

| Quoi | Vu | Verdict |
|---|---|---|
| Les 28 écrans, ordinateur | 26 au tour, 27 et 28 au téléphone | PASS, tous au nouveau style, aucun à l'ancienne |
| Les 28 écrans, téléphone 844 × 390 | 24 ; pas vus : victoire, rang gagné, joueurs, tableaux | PASS pour les 24 |
| Conversation de la porte, choix de l'inspiration, essai d'un kit : **vrai parcours**, téléphone | oui | PASS |
| Village à hauteur de joueur : carrefour, lac, toit de l'hôpital, domaine muré, rivière, cour du stade, porte | oui | PASS, mêmes couleurs que les écrans |
| Tenues : tunique, veste, gi, col roulé, haori ; cinq bas ; face, dos, droit et plié | oui | PASS après correction (`OutfitDress.LAP`) |
| Manette, attente d'un autre joueur, chat, boutique réelle de la bêta, commandes tactiles en combat | non | à voir par l'OUTILLEUR |

Points laissés (P2, aucun ne bloque) : dix secondes de tenue d'attente en arrivant dans la forêt ; la consigne d'entraînement passe devant les jambes sur téléphone ; un peu de peau aux genoux et aux coudes très pliés ; bord net entre l'herbe et le chemin.

Ce contrôle ne juge ni les personnages, ni le décor, ni le mouvement.

## 7. Rien ne dépend de la machine de DESIGN
- `python3 tools/design/controle/chemins.py` lit ce dossier et vérifie que chaque fichier cité est suivi par Git, puis que chaque maquette a son `.svg`, son `.jpg` et ses mesures.
- `sh tools/design/preparer.sh tout` refait l'établi et tous les dessins depuis le dépôt seul.
