# Pré-vol de publication : PAS PRÊT

Commit bc648e9b, 01/01/2027 18:38. 13 vert, 1 rouge, 2 orange.

| Domaine | Point | État | Preuve | Ce qu'il faut faire |
|---|---|---|---|---|
| Offres | Les lots | **ORANGE** | 1 lot(s) dans Config.Shop.Bundles (SetPrologue8), pas encore affiché(s) dans la boutique. | Quand la boutique les montre, ils comptent dans « chaque offre affichée a un ID ». |
| Offres | Chaque offre affichée a un ID | **VERT** | Aucune offre en Robux n'est affichée. 26 offres sans ID sont cachées (Config.Shop.Unsold = false ; tests/ShopInk « nothing on sale »). |  |
| Offres | Les kits en vente | **ORANGE** | 8 kits sur 8 sans ID (Config.Progression.Products) : ils ne sont pas affichés en vente, seulement « TRY » (Lion, Legion, Sand, Leaf, GentleFist, Mirage, Copycat, Flashstep). | Les 8 kits sont dans la liste des offres à créer ; sans ID, ils ne se vendent pas. |
| Offres | Aucune offre retirée n'est encore affichée | **VERT** | Ni EARLY ACCESS, ni MORE BUILDS, ni aura en Robux. |  |
| Offres | Aucun ID en double | **VERT** | 0 ID, tous différents. |  |
| Offres | Chaque produit a son effet | **VERT** | Kits, apparences et paquets de Ryō passent par le reçu (Server/Progression : processReceipt, productFor). |  |
| Offres | Chaque passe a son effet | **VERT** | Chaque passe affichée est lue côté serveur. |  |
| Écrans | La bêta sort avec les nouveaux écrans | **VERT** | Config.UI4 = true, UI4Fight = true (Shared/Config). |  |
| Réglages | « Enable Mesh / Image APIs » est allumé sur la page du jeu | **VERT** | Vu par le DEV, lu sur la page du jeu avec l'accord de François le 2027-01-01. |  |
| Outils | Aucun outil de debug ni de tournage | **VERT** | Profil release ; aucun des 26 modules Studio, des 11 outils de tournage, des 13 marqueurs de debug ; pas de drapeau NinjaDuelDebug, QA ni UI4. |  |
| Test | Pas de code de test dans la place | **VERT** | 675 scripts : aucun spec, banc de test, robot ni outil de cabine. |  |
| Version | La ligne de version est la bonne | **VERT** | Ligne de version de la place : SourceCommit d1c675a1ec67, RuntimeFingerprint 9ad3b379a05c. Les sources n'ont pas changé depuis (HEAD bc648e9b), sans changement non commité ; même moteur que NinjaDuel-Debug, NinjaDuel-QA, NinjaDuel-Capture. |  |
| Essais | La place à publier a joué tous ses essais | **ROUGE** | Essais : statut SKIPPED. | python3 tools/dev.py valide --tout, sur le commit à publier. |
| DataStore | Les noms sont ceux du jeu publié | **VERT** | Les 20 DataStore du jeu publié sont ceux de la référence (datastores.json, 2026-12-31). |  |
| DataStore | Le jeu publié sauvegarde les profils ; Studio a les siens | **VERT** | Live = true ; profils dans NinjaDuel_Progression (portée skills_v1) ; Studio écrit dans NinjaDuel_Progression_DEV. |  |
| Codes | 3 codes actifs au plus en même temps | **VERT** | Au plus 0 codes actifs à la fois à partir du 2027-01-01 (0 codes). |  |

## Ce que le pré-vol ne prouve pas (la preuve est ailleurs)

| Domaine | Point | Où |
|---|---|---|
| Achats | Un achat donne une seule fois (reçu) ; un achat sur téléphone marche | tests/Progression.spec (reçus) ; un achat réel dans la place de test (François) |
| Données | Rien ne se perd : déconnexion, changement de serveur, serveur qui ferme | DEV, étape 5 n° 3 ; un essai dans la place de test |
| Fluidité | 30 images/s ou plus sur un téléphone moyen, dans le village et en duel | tools/perf (la matrice d'appareils de Studio) |
| Premières minutes | Un nouveau joueur fait son premier combat en moins de 2 minutes et le gagne | tools/newplayer (le robot des 10 premières minutes) ; tests/DuelBot.spec |
| Contenu | Les 8 kits ont leur départ, leur arbre et leur transformation | tools/kits (le comparateur) |
| Page | Icône, 3 images, description, bande-annonce, codes datés | DESIGN et CM ; la page du jeu (François) |
| Écrans | Chaque écran au niveau des écrans validés (DA V7), ordinateur et téléphone | le tableau des 28 écrans du DESIGN (tools/design/controle/tout.py) ; l'essai de François |
| Test | 3 à 5 joueurs ; leurs signalements bloquants sont corrigés | tools/testread (la page de lecture du test) |

## Les DataStore du jeu

| Nom | Où | Jeu publié |
|---|---|---|
| `NinjaDuelBestRun` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelChampions` | Server/ChampionCliff | oui |
| `NinjaDuelExam_<examen>` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelKit_Copycat` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Flashstep` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_GentleFist` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Leaf` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Legion` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Lion` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Mirage` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelKit_Sand` | Server/Leaderboards (classement par kit) | oui |
| `NinjaDuelMerit` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelRating` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelReports` | Server/Reports | oui |
| `NinjaDuelRooftops` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelWeekRating_<semaine>` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelWeekRun_<semaine>` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelWeekWins_<semaine>` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuelWins` | Server/Leaderboards (classement, ordonné) | oui |
| `NinjaDuel_Progression` | Server/ProfileRepository (profils) | oui |
| `NinjaDuel_Progression_DEV` | Server/ProfileRepository (Studio) | non (Studio) |
