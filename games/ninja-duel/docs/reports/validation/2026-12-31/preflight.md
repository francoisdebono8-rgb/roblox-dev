# Pré-vol de publication : PAS PRÊT

Commit a10fa78e, 31/12/2026 15:03. 10 vert, 3 rouge, 2 orange.

| Domaine | Point | État | Preuve | Ce qu'il faut faire |
|---|---|---|---|---|
| Offres | Les lots | **ORANGE** | 1 lot(s) dans Config.Shop.Bundles (SetPrologue8), pas encore affiché(s) dans la boutique. | Quand la boutique les montre, ils comptent dans « chaque offre affichée a un ID ». |
| Offres | Chaque offre affichée a un ID | **ROUGE** | 26 offres sur 26 affichent SOON, faute d'ID : 2X XP (passe), VIP (passe), MARKED GOLD KUNAI (apparence), SHADOW EDGE (apparence), THE LOUDMOUTH'S JUMPSUIT (apparence), THE AVENGER'S HIGH COLLAR (apparence), THE HARD WORKER'S GREEN SUIT (apparence), THE FATED GENIUS'S ROBE (apparence), THE UNTOUCHABLE'S COAT (apparence), THE COPYCAT'S FLAK VEST (apparence), THE PERFECT BROTHER'S ANBU GEAR (apparence), THE YELLOW FLASH'S JACKET (apparence), EMBER MONK (apparence), MIST HUNTER (apparence), STORM COURIER (apparence), SHADOW SCOUT (apparence), LEAF MEDIC (apparence), SAND NOMAD (apparence), ANBU SILVER (apparence), VOID PURPLE (apparence), BLACK FLAME (apparence), SAGE GOLD (apparence), GOLD LEAF (apparence), 1000 RYŌ (Ryō), 3000 RYŌ (Ryō), 8000 RYŌ (Ryō). | François crée les offres sur la page du jeu et envoie les ID ; le DEV les met dans Shared/Config. Ou bien l'offre n'est plus affichée. |
| Offres | Les kits en vente | **ORANGE** | 8 kits sur 8 sans ID (Config.Progression.Products) : ils ne sont pas affichés en vente, seulement « TRY » (Lion, Legion, Sand, Leaf, GentleFist, Mirage, Copycat, Flashstep). | Les 8 kits sont dans la liste des offres à créer ; sans ID, ils ne se vendent pas. |
| Offres | Aucune offre retirée n'est encore affichée | **VERT** | Ni EARLY ACCESS, ni MORE BUILDS, ni aura en Robux. |  |
| Offres | Aucun ID en double | **VERT** | 0 ID, tous différents. |  |
| Offres | Chaque produit a son effet | **VERT** | Kits, apparences et paquets de Ryō passent par le reçu (Server/Progression : processReceipt, productFor). |  |
| Offres | Chaque passe a son effet | **VERT** | Chaque passe affichée est lue côté serveur. |  |
| Écrans | La bêta sort avec les nouveaux écrans | **ROUGE** | Config.UI4 = false, UI4Fight = true : la version publique montrerait les anciens écrans. | François, 31/12 : la bêta sort avec les nouveaux écrans. Le DEV passe Config.UI4 à true quand chaque écran est au niveau des écrans validés (tableau du DESIGN). |
| Outils | Aucun outil de debug ni de tournage | **VERT** | Profil release ; aucun des 26 modules Studio, des 11 outils de tournage, des 13 marqueurs de debug ; pas de drapeau NinjaDuelDebug, QA ni UI4. |  |
| Test | Pas de code de test dans la place | **VERT** | 672 scripts : aucun spec, banc de test, robot ni outil de cabine. |  |
| Version | La ligne de version est la bonne | **VERT** | Ligne de version de la place : SourceCommit eeafbf1b49b6, RuntimeFingerprint 7a93399230c3. Les sources n'ont pas changé depuis (HEAD a10fa78e), sans changement non commité ; même moteur que NinjaDuel-Debug, NinjaDuel-QA, NinjaDuel-Capture. |  |
| Essais | La place à publier a joué tous ses essais | **ROUGE** | Essais : statut SKIPPED. | python3 tools/dev.py valide --tout, sur le commit à publier. |
| DataStore | Les noms sont ceux du jeu publié | **VERT** | Les 20 DataStore du jeu publié sont ceux de la référence (datastores.json, 2026-12-31). |  |
| DataStore | Le jeu publié sauvegarde les profils ; Studio a les siens | **VERT** | Live = true ; profils dans NinjaDuel_Progression (portée skills_v1) ; Studio écrit dans NinjaDuel_Progression_DEV. |  |
| Codes | 3 codes actifs au plus en même temps | **VERT** | Au plus 0 codes actifs à la fois à partir du 2026-12-31 (0 codes). |  |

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
