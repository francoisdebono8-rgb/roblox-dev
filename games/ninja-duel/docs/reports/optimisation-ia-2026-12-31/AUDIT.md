# Ce que consomment nos discussions, et ce qu'on y change

DEV, 31/12/2026. Demande de François : [brief](../../archive/requests/2026-12-31-optimisation-consommation-ia.md). Décision : [DEC-072](../../active/DECISIONS.md#dec-072). Travail : METH-002. Mesures faites ce jour dans un espace de deux cœurs, commit de départ `25da0d4f` ; les tailles sont en caractères.

## 1. Où partent les tokens

Chaque appel d'outil renvoie toute la conversation. Le coût d'un travail est donc le nombre d'appels multiplié par ce que la discussion porte déjà. Quatre causes, de la plus lourde à la plus légère :

1. **Des discussions de plusieurs semaines.** Le DEV est dans la même depuis des mois. À chaque reprise, le résumé, tous les skills déjà chargés (quinze dans celle-ci), les instructions des connecteurs et la liste des outils reviennent.
2. **L'effort réglé au maximum.** Relevé dans cette discussion : `max`. Anthropic réserve ce réglage aux tâches les plus difficiles et conçoit « très élevé » pour le long travail de code ([aide](https://support.claude.com/en/articles/8664678-change-the-model-effort-and-thinking-settings)).
3. **Des appels pour rien.** Attendre une validation de 23 minutes coûtait un appel toutes les deux minutes.
4. **Les connecteurs.** Leurs noms et leurs modes d'emploi sont envoyés à toutes les discussions, qu'elles s'en servent ou non : 302 outils rien que pour le Mac, dont environ 120 pour OBS, plus Figma, Canva, Subframe, vidIQ, Windsor, Cloudflare.

Ce que je n'ai pas pu mesurer : les tokens réels. L'application ne les donne pas à Claude. Seul François les voit, dans Réglages, Utilisation. Rien ici n'est traduit en pourcentage d'abonnement.

## 2. Avant, après

| Mesure | Avant | Après |
|---|---|---|
| Ce qu'une discussion devait lire en arrivant (START, sept documents, runbook) | 1 407 000 | 11 200 |
| Instructions de la racine, envoyées à chaque discussion | 7 204 (dont 4 899 sur Forge) | 2 212 |
| Descriptions des 17 skills du dépôt, envoyées à chaque message | 12 112 | 2 745 |
| Le plus gros skill, une fois chargé | 87 800 | 12 100 |
| Les 17 skills ensemble | 417 900 | 156 600 |
| SINCE_LAST_CLAUDE | 690 300 | 150 600 |
| CURRENT_STATE | 301 100 | 74 000 |
| La suite entière | 18 à 23 min, puis rejouée en partie par la place publiée | 9 min 25, deux essais à la fois |
| Le contrôle complet d'un changement qui ne touche pas au jeu, quatre places comprises | la même suite entière, une dizaine d'appels à attendre | 58 s, un appel (6 essais joués, 197 repris) |
| Mémoire du projet, lue au début de chaque tâche | 61 200 | 9 400 pour le DEV, 13 100 pour le CM |

Rien n'est perdu : chaque ligne sortie est dans une archive ou une section, contrôlé ligne par ligne.

## 3. Ce que nous avions

Relevé dans les commits de décembre et dans les transmissions depuis le 18/12.

- **Utilisés chaque semaine** : `tools/blender` (84 commits), `marketing` (53), `capture` (49), `ui` (41), `design` (24), `syphodev` (12), `studio`, `preflight`, `envoi`, `village`, `tenues`, `loopbot`, `releve`.
- **Vivants par la suite d'essais seulement** : `duelbot`, `duelaudit`, `villagebot`, `newplayer`, `training`, `duo`, `robots`, `outfitcheck`.
- **Endormis** (ni commit ni mention en décembre) : `kitbench`, `humanbot`, `streetfight`, `collision`, `perf`, `screens`, `sounds`, `testread`, `branches`, `analytics`, `fx_preview`, `vfx`, `clips`. Rien n'est supprimé : ce sont les premiers à regarder avant d'écrire un nouvel outil.
- **Périmés, corrigés** : le runbook commun demandait encore des places `ND-DEV` et `ND-FILM` et des branches `work/…` abandonnées le 20/11 ; START demandait une mission du 18/12 ; le graphe du code datait du 4/11.
- **Skills** : sur les douze de SyphoDev, trois sont cités depuis le 18/12 (`roblox-playtest`, `roblox-map`, `roblox-vfx`). Trois ne servent qu'à créer un autre jeu : ils ne sont plus proposés tout seuls.
- **Agents** : les sept servent à construire un nouveau jeu en parallèle. Aucun usage sur Ninja Duel ; chacun recharge tout son contexte.
- **Manquait** : arriver sans tout lire, savoir quels essais un changement touche, reprendre une preuve sans risque.

## 4. Les outils proposés

| Outil | Constat | Décision |
|---|---|---|
| **Graphify** 0.9.139 (Apache-2.0) | Pas de version plus récente que le 4/11, ni dans le dépôt ni dans les dossiers reliés du Mac. Reconstruit en 72 s, puis 14 s à chaque changement ; 23 Mo. Il ne voit pas les `require(script.Parent…)` de Luau : il ne trouve ni qui charge `PadPages`, ni le chemin de `Thugs` à `HubClient`. Une question libre rend 5 000 caractères à côté du sujet ; la recherche simple, 494, exacts. | Sorti de Git, à la demande. `dev.py qui` lit les liens dans le code en 0,3 s : 2 018 sur 2 039. |
| **Serena** 2.1.1 (GPL-3) | Annonce Luau. Demande un serveur par discussion : le nuage ne le charge pas depuis le dépôt, et sur le Mac il prendrait la mémoire de Studio (8 Go). Ajoute ses outils à chaque message. **Pas essayé.** | Non, tant que la recherche répond en 20 ms. |
| **RTK** (Apache-2.0, télémétrie éteinte par défaut) | Raccourcit les commandes du terminal. Nos plus grosses sorties viennent de nos scripts et de la lecture de fichiers, qu'il ne voit pas. Un essai de JetBrains (juillet 2026) constate qu'il n'atteint qu'un cinquième environ des sorties d'outils. **Pas essayé.** | Non : nos scripts répondent court eux-mêmes. |
| **Ce que Claude Code fait déjà** | Outils chargés à la demande, cache des messages, résumé automatique. | Rien à installer. |
| **Hooks** | Pas essayés dans l'application. | Les mêmes garanties sont dans `valide` et `check_project_docs`, qui marchent partout. |

## 5. Ce qu'un changement fait rejouer

Relevé en suivant chaque fichier que chaque essai ouvre (`strace`), pas deviné. Avant : toujours les 202.

| Changement | Essais à rejouer | Temps, deux à la fois |
|---|---|---|
| Un écran (`Client/ShopInk`) | 18 | 1 min 35 |
| Une tenue (`Client/Wardrobe`) | 25 | 1 min 55 |
| Le HUD du village (`Client/HubClient`) | 30 | 2 min 20 |
| Un geste (un fichier `AuthoredClips`) | 71 | 5 min 40 |
| Le combat (`Server/Combat`) | 105 | 6 min 10 |
| Les réglages (`Shared/Config`) | 177 | 8 min 45 |

L'OUTILLEUR a trouvé le même gaspillage le même jour dans le contrôle de GitHub : il était coupé au bout de 20 minutes depuis le 26/12, parce que les quatre places rejouaient chacune tous les essais. Corrigé dans `dc5003a5`.

**Trouvé en route** : `VillageDuels` échouait du 28/12 au 3/1. Les rivaux bougent de quelques points chaque semaine, et l'essai comptait sur un point précis. C'était l'essai, pas le jeu ; il tient maintenant chaque semaine. `dev.py valide --jour` rejoue la suite à une autre date, à faire avant chaque publication. Comme le samedi 2 janvier, tournoi ouvert : 203 sur 203.

## 6. La suite, par rentabilité

1. **François** (deux minutes) : une nouvelle discussion par chantier, l'effort baissé d'un ou deux crans, les connecteurs inutiles éteints. C'est de loin le plus gros gain, et aucun script ne peut le faire.
2. **Fait le 31/12** : arrivée en une commande, documents rangés, instructions allégées, règles « Ce qui coûte », preuves reprises.
3. **Au prochain passage dans chaque domaine**, jamais avant la bêta : les quatre améliorations de METH-002 (gestes, tenues, écrans, prises).
4. **À mesurer** : trois tâches réelles. Noter la part d'utilisation avant et après, et le nombre d'appels, ici.

| Tâche | Avant | Après |
|---|---|---|
| Correction d'un bug de combat | | |
| Contrôle d'un écran | | |
| Reprise d'une discussion | | |
