# Ninja Duel • Audit du code du 17 décembre 2026

**Décision proposée** — poursuivre les essais privés. Reporter l’ouverture publique et les achats jusqu’à ce que les gains, la reconnexion et les défis de rue soient fiables.

Branche commune [claude/ninja-duel-2026-10-14](https://github.com/francoisdebono8-rgb/roblox-dev/commit/17ccddbe07abccc1540227474448cdfb9b101feb), dernier envoi visible le 27 novembre. L’audit porte sur le code intégré. Les modifications locales, les autres branches et la version réellement publiée sur Roblox peuvent différer.

## 1. Pourquoi le joueur risque de décrocher

L’histoire demande huit victoires contre huit inspirations. Le serveur ne propose qu’un seul défi à la fois pour tout le monde. Le joueur dont les sceaux manquants servent au tirage peut même être différent de celui qui prend le combat.

Il s’écoule **70 secondes après chaque défi** avant le prochain. Même seul avec huit victoires consécutives, le joueur cumule au moins **8 min 10 s entre les huit duels**, hors combats, déplacements et apparition initiale. À quatre débutants sur le même serveur, 32 victoires exigent au moins **36 min 10 s** d’intervalles cumulés à l’échelle du serveur. Ces chiffres sont des minima théoriques pour la série complète. Ils ne mesurent pas le temps passé inactif par chacun.

**Déconnexion reproduite.** Une fois le défi pris, le départ de son propriétaire ne le libère pas. Dans le simulateur, il est encore réservé à 599 s et libéré à 601 s après sa prise. Les 70 secondes du prochain délai commencent alors. Jusqu’à environ 11 min 10 s peuvent séparer la prise d’un défi abandonné et l’apparition suivante.

**Correction proposée.** Permettre de demander un adversaire manquant depuis le journal, réserver une rue libre par duel et libérer la réservation au départ, à la fin ou si le démarrage échoue. Garder les apparitions spontanées. Ne pas supprimer la réservation au simple départ du village, qui se produit aussi au début normal du duel.

**Validation.** Deux joueurs prennent deux défis différents, le premier se déconnecte, le second termine et reçoit son sceau. Un troisième peut reprendre la place libre sans attendre l’expiration.

Sources — [Story.luau L118-136](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/Story.luau#L118-L136) · [Solo.luau L218](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/Solo.luau#L218) · [SoloPlay.luau L205-226](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/SoloPlay.luau#L205-L226) · [SoloPlay.luau L260-299](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/SoloPlay.luau#L260-L299) · [Matches.luau L540](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L540) · [Matches.luau L1437-1452](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L1437-L1452).

## 2. Profils, économie et jeu en ligne

Ces reproductions utilisent les modules du jeu avec des services simulés. Elles démontrent ce qui arrive dans le scénario indiqué. La fréquence en production reste inconnue.

| Priorité | Situation observée | Correction et contrôle de sortie |
|---|---|---|
| P0 | **Sauvegarde temporaire.** Sans accès au stockage au démarrage, même avec Live actif, le serveur utilise sa mémoire. 400 Ryō sauvegardés puis 0 dans une nouvelle instance simulée. La branche de traitement des achats accepte le succès de la même méthode de sauvegarde. | Réserver la mémoire aux tests. En production, réessayer le stockage, informer le joueur et suspendre les opérations payantes et la progression tant que la persistance n’est pas confirmée. [Progression.luau L65-79](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L65-L79) · [Progression.luau L680-716](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L680-L716) |
| P0 | **Victoire perdue.** Pendant une sauvegarde suspendue, le profil est annoncé prêt. Les commandes de gain sont refusées. Une victoire IA donne zéro Ryō et aucune récompense. Le traitement d’un voyou renvoie +60 alors que le portefeuille ne bouge pas. | Mettre en attente les résultats, les appliquer une seule fois après la sauvegarde et afficher les gains réellement crédités. Vérifier aussi maîtrise, quêtes, sceaux et finale. [ProfileRepository.luau L74-97](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/ProfileRepository.luau#L74-L97) · [Progression.luau L310-350](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L310-L350) · [Thugs.luau L231-238](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Thugs.luau#L231-L238) |
| P0 | **Reconnexion bloquée.** Lors du départ en pleine écriture, le lien joueur-profil disparaît avant la tentative de libération, qui échoue. Le serveur conserve le profil et renouvelle son verrou. Un second serveur reçoit « Session locked ». Lors d’un départ en plein chargement, le profil passe à « prêt » après le départ. | Fermer le profil après l’opération en cours, annuler les chargements orphelins et arrêter tout renouvellement après départ. Tester deux serveurs, sauvegarde automatique et fermeture simultanées. [Progression.luau L84-111](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L84-L111) · [Progression.luau L719-751](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L719-L751) · [ProfileRepository.luau L137-153](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/ProfileRepository.luau#L137-L153) |
| P1 | **Classement incohérent.** Si le profil du vainqueur est occupé, il reste à 1 000, le perdant tombe à 976. Lors d’une déconnexion, la fermeture du profil et l’enregistrement du forfait utilisent deux traitements séparés. Ce second risque dépend de leur ordre. | Donner un identifiant au résultat du duel, enregistrer les deux côtés avec reprise des écritures manquantes, puis fermer le profil. [Progression.luau L452-471](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L452-L471) · [Online.luau L256-268](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Online.luau#L256-L268) · [Main.server.luau L40-43](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Main.server.luau#L40-L43) |
| P1 | **Création validée à tort.** Le test renvoie un succès et efface l’étape de création alors que le profil occupé n’a enregistré ni l’introduction ni la tenue. | Conserver les choix et la fiche jusqu’à confirmation. Simuler une défaillance puis une reprise sans double attribution. [Forest.luau L125-148](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Forest.luau#L125-L148) · [Progression.luau L807-815](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L807-L815) |
| P1 | **Échec du chargement.** Le code présente tous les kits comme possédés après un échec. Il manque alors un profil pour enregistrer les gains. Constat de lecture. | Expliquer l’indisponibilité, permettre une nouvelle tentative et désactiver les modes à enjeu jusqu’au retour du profil. [Progression.luau L125-134](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L125-L134) · [Progression.luau L272-278](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L272-L278) |
| Avant les achats | **Historique des reçus limité à 50.** Après 51 crédits fictifs, la répétition du premier a porté le solde de 51 000 à 52 000. Test du registre local, aucun paiement réel. | Conserver une preuve durable du traitement de chaque achat, y compris après reconnexion et nouvelle livraison du reçu. [ProfileSchema.luau L436-441](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/ProfileSchema.luau#L436-L441) · [Progression.luau L685-699](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L685-L699) |

## 3. Combat et interface

- **Garde au round suivant.** Une intention de garde encore active traverse la réinitialisation. Après 0,2 s de simulation, le combattant revient en garde sans nouvelle commande. Le client efface sa liste de gardes en changeant de manche. Réinitialiser les intentions côté serveur puis réémettre les commandes effectivement maintenues. Tester clavier, manette et tactile. [Matches.luau L797-815](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L797-L815) · [Combat.luau L1983-1986](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Combat.luau#L1983-L1986) · [Input.luau L256-275](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Client/Input.luau#L256-L275).
- **Quêtes de jutsu.** Cinq utilisations acceptées de la même technique font avancer la quête « Use 5 jutsu » à 1/5. La maîtrise compte volontairement les techniques distinctes. Les quêtes réutilisent ce compteur. Séparer les usages réussis et la variété dans les deux modes. [Matches.luau L1325-1329](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L1325-L1329) · [Progression.luau L318-350](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Progression.luau#L318-L350) · [Matches.luau L748-755](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L748-L755) · [DailyQuests.luau L33-48](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/DailyQuests.luau#L33-L48).
- **Interface de sélection.** Après réception du kit Leaf, le message Ready renvoie une sélection sans kits. Le client écrase alors sa copie dans UI, tandis que HubClient conserve la sienne. L’effet visuel dépend du moment où le profil arrive. Renvoyer l’état complet et tester les deux ordres d’arrivée. [Matches.luau L1005-1010](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Matches.luau#L1005-L1010) · [UI.luau L1495-1502](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Client/UI.luau#L1495-L1502) · [UI.luau L1525-1538](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Client/UI.luau#L1525-L1538) · [HubClient.luau L369-370](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Client/HubClient.luau#L369-L370).
- **Examen hebdomadaire.** Après un échec simulé de publication du classement, deux passages de clôture n’ont produit qu’une tentative d’écriture. Le serveur marque la semaine traitée trop tôt. Confirmer l’écriture ou relire le résultat déjà enregistré avant de mémoriser la clôture. [WeeklyExam.luau L143-175](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/WeeklyExam.luau#L143-L175).
- **Séparation Studio et production.** Les profils ont une base de développement. Pour les classements et l’examen, les adaptateurs vérifient surtout l’identifiant de la place. Si Studio dispose de l’accès aux services d’une place publiée, isoler aussi ces écritures. Aucune pollution réelle des scores n’a été constatée. [Leaderboards.luau L62-70](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Leaderboards.luau#L62-L70) · [WeeklyExam.luau L30-40](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/WeeklyExam.luau#L30-L40).

## 4. Équilibrage et apprentissage

**112 manches IA contre IA**, huit kits, les deux côtés de chaque opposition et deux graines aléatoires, dégâts à 0,9. La simulation limite une manche à 120 s et départage alors aux points de vie. Ces mesures n’estiment pas le taux de victoire entre humains.

| Kit interne | Victoires sur 28 manches |
|---|---:|
| Legion | 20 |
| Sand | 20 |
| Copycat | 16 |
| Leaf | 14 |
| Lion | 11 |
| Flashstep | 11 |
| Mirage | 10 |
| GentleFist | 10 |

Les confrontations sans Gaara durent environ 36,5 s en moyenne d’après les valeurs arrondies de la matrice. La cible du projet est de 30 à 40 s. Trois essais sur les 28 mêmes confrontations avec Gaara donnent les résultats suivants.

| Variante de simulation | Durée moyenne | Victoires de Gaara |
|---|---:|---:|
| Réglage actuel | 61,0 s | 20/28 |
| Paramètre de recharge passé de 3,5 à 7 | 58,8 s | 17/28 |
| Aucune charge, régénération désactivée | 49,4 s | 9/28 |

Je conserverais le bouclier et testerais d’abord la lisibilité de sa rupture et la réaction de l’IA après une absorption. Même sans protection, ces duels restent longs. Mesurer le temps sans contact avant de toucher aux dégâts globaux. [Balance.sim.luau L12-30](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tests/Balance.sim.luau#L12-L30) · [Fighters.luau L168-179](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/Fighters.luau#L168-L179) · [Combat.luau L351-374](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Combat.luau#L351-L374) · [Combat.luau L1857-1860](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Combat.luau#L1857-L1860).

**Apprentissage.** Le robot gagne ses 24 combats guidés avec un kit, en 43 s de médiane. Sur les combats où la consigne est apparue, il réussit la garde 2 fois sur 15, la saisie 0 sur 4 et l’évasion 0 sur 4. Le coach protège les derniers 20 % de santé. La suite exige de voir trois consignes, sans en imposer la maîtrise. Proposer une seconde occasion de réussir une défense avant le premier combat libre et vérifier auprès de vrais débutants. Le parcours automatisé de la porte au marché saute la nouvelle forêt. [DuelBot.spec.luau L39-49](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tests/DuelBot.spec.luau#L39-L49) · [Coach.luau L105-115](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Server/Coach.luau#L105-L115) · [LoopBot.luau L237-255](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tools/loopbot/LoopBot.luau#L237-L255).

**Latence.** À 100 ms simulées, 8 attaques légères sur 61 prédictions évaluées diffèrent de l’action du serveur, soit 13,1 % pour un plafond de 15 %. À 0 ms, 0 sur 73. Le test passe. Vérifier les changements brusques d’animation avec deux clients avant d’en faire une priorité. [Prediction.spec.luau L107-125](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tests/Prediction.spec.luau#L107-L125).

## 5. Code livré et contrôles

- **Périmètre.** Les 471 fichiers Luau de src ont été récupérés et vérifiés par empreinte Git, dont 97 serveur, 282 client et 92 partagés. Ils représentent 110 740 lignes, données d’animation et de maillages comprises. Analyse automatisée de l’ensemble et lecture ciblée des chemins critiques. Le relevé de 896 références directes simples trouve trois références absentes dans le laboratoire chakra facultatif, protégé et exclu de la version joueur.
- **Quatre versions reconstruites.** Les 445 scripts de la version joueur correspondent aux sources. La même base est présente dans DEV, QA et FILM en tenant compte des drapeaux de démarrage. Empreinte commune `85e04e0a58ac`. La copie locale provient des objets GitHub, sans historique Git. Son champ SourceCommit vaut donc unknown et le prévol l’accepte à tort comme vérifié. [preflight.py L332-346](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tools/preflight/preflight.py#L332-L346).
- **Tests.** Sur 122 entrées de tests/run.sh, 121 ont réussi dans la passe séquentielle. Loop a réussi séparément après récupération des images de catalogue manquantes dans la copie locale. Les trois suites supplémentaires Interactions, Ultimates et Prediction réussissent aussi. Les 105 fichiers de spécifications Luau ont ainsi été exécutés. Les contrôles documentaires ont validé 102 entrées en utilisant l’arbre Git pour vérifier l’existence des liens.
- **Intégration continue.** 10 contrôles d’isolation sur 11 réussissent. L’échec local correspond à l’étape rouge du [dernier lancement GitHub](https://github.com/francoisdebono8-rgb/roblox-dev/actions/runs/46074885602). La liste des interfaces préservées à l’écran contient NinjaDuelDevPanel et ClipAssistPanel. Les modules concernés sont absents de la version joueur. Déplacer cette exception dans les outils Studio et conserver le contrôle. Identifier aussi les scripts par leur chemin complet car les trois paires HubFight, SkillTrees et Looks s’écrasent dans le dictionnaire du test. [UI.luau L276](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Client/UI.luau#L276) · [test_build_isolation.py L30-39](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tests/test_build_isolation.py#L30-L39) · [test_build_isolation.py L62-68](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/tests/test_build_isolation.py#L62-L68).
- **Boutique.** Le prévol relève 26 offres sur 26 sans identifiant payant, marquées SOON. Les masquer pour une bêta gratuite. Réserver les achats réels à une version avec sauvegarde durable et traitement fiable des reçus. [Config.luau L237-242](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/Config.luau#L237-L242) · [Config.luau L279-296](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/src/Shared/Config.luau#L279-L296).

## 6. Ordre de travail recommandé

1. **Serveur** — fiabiliser le chargement, les résultats mis en attente, les départs et la fermeture. Tester à nouveau pendant une écriture et à la reconnexion.
2. **Progression** — rendre les sceaux accessibles à plusieurs joueurs en parallèle. Vérifier le départ du propriétaire, la reprise et la remise des gains.
3. **Combat et interface** — corriger la garde, les quêtes, le chargement des kits et la création. Comparer les manches lentes à la cible avant tout réglage général.
4. **Validation** — remettre le contrôle d’isolation au vert. Dans la même version, rejouer à deux les ruelles, la caméra contre les façades, les projections entre maisons et le combat sur les murs. Puis faire jouer 3 à 5 débutants sur une place de test publiée, dont au moins un sur téléphone. Vérifier qu’ils savent trouver le sceau suivant et que les gains survivent à la reconnexion.

Aucun changement poussé dans le dépôt. Aucune session native Studio ni aucune transaction Roblox réelle pendant cet audit.


## Annexe de reproduction

Le bloc ci-dessous est le script de diagnostic exécuté sur la révision auditée. L’enregistrer dans `games/ninja-duel/audit.luau` et exécuter `lune run audit.luau` depuis ce dossier. Il utilise le simulateur du dépôt et des profils factices. Il imprime des observations. Une sortie sans erreur ne garantit donc pas la correction. Les cas « création » et « voyou » imposent directement l’état occupé. La sauvegarde en cours et le départ pendant un chargement utilisent une suspension réelle de coroutine. Pour les jutsu, la réponse positive du moteur est simulée afin d’isoler le comptage.

```luau
local H=require("./tests/Harness")
local old=H.envBase.game.GetService
H.envBase.game.GetService=function(g,k) if k=="HttpService" then return {GenerateGUID=function() return "srv" end} end return old(g,k) end
H.envBase.task={delay=function() end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local P=H.load("Server/Progression")
local R=H.load("Server/ProfileRepository")
local C=H.load("Shared/Config")
local M=H.load("Server/Matches")
local F=H.load("Server/Forest")
local now=1000
local function newPlayer(i)
 local p={Name="tester"..i,UserId=i,Parent=H.Players}
 function p:GetAttribute(k) return self[k] end
 function p:SetAttribute(k,v) self[k]=v end
 local h=P.load(p)
 return p,h
end
local temp=P.init()
print("fallback",C.Progression.Live,temp.store.data~=nil)
local pl,h=newPlayer(100)
assert(P.run(pl,"earnRyo",{amount=400}))
assert(P.repo:save(h))
print("server1",h.data.wallet.ryo)
P.release(pl)
P.repo=nil
P.init()
local _,h2=newPlayer(100)
print("server2",h2.data.wallet.ryo)
local store=R.memoryStore()
P.repo=R.new(store,{owner="A",clock=function() return now end,sleep=function() end})
local a,ha=newPlayer(101)
assert(P.chooseStarter(a,"Leaf"))
local b,hb=newPlayer(102)
assert(P.chooseStarter(b,"Leaf"))
local update=store.update
store.update=function(self,k,fn)
 if k=="p_u_101" then coroutine.yield() end
 return update(self,k,fn)
end
local w=coroutine.create(function() assert(P.repo:save(ha)) end)
assert(coroutine.resume(w))
local before=ha.data.wallet.ryo
local gain=P.duelEnded(a,{playerId="Leaf",human={},aiLevel="easy"},true)
print("during save",ha.busy,P.ready(a),"reward",gain,"wallet",before,ha.data.wallet.ryo)
local ranked=P.rankedDuel(a,b)
print("ranked winner",ranked[a],"loser",ranked[b] and ranked[b].after)
P.release(a)
assert(coroutine.resume(w))
store.update=update
now+=40
P.repo:pulse()
local r2=R.new(store,{owner="B",clock=function() return now end,sleep=function() end})
print("after disconnect",P.repo.handles.u_101~=nil,store.data.p_u_101.lease.expires-now,r2:load("u_101"))
local c,hc=newPlayer(103)
F.state[c]={stage="create"}
hc.busy=true
print("creation",F.create(c,{}),hc.data.intro,F.state[c])
hc.busy=false
local m=M.new({FireClient=function() end})
m.solo.challenge={taken=c,takenAt=0}
m:remove(c)
m.solo:challengeStep(599)
print("challenge at 599",m.solo.challenge~=nil)
m.solo:challengeStep(601)
print("challenge at 601",m.solo.challenge~=nil)
local combat,x,y=H.duel("Leaf","Lion")
local session={round=1,epoch=1,combat=combat,origin=H.V.zero}
x.guardWanted=true
m:resetRound(session)
print("guard after reset",x.guardWanted,x.guardHeld)
H.step(combat,0.2)
print("guard after tick",x.guardWanted,x.guardHeld,x.state)
local W=H.load("Server/WeeklyExam")
local writes=0
local svc={ordered=function() return {GetSortedAsync=function() return {GetCurrentPage=function() return {{key="1",value=10}} end} end} end,
store={GetAsync=function() return nil end,UpdateAsync=function() writes+=1 if writes==1 then error("interruption") end end},
now=function() return 1797500000 end,name=function() return "test" end,cliff=function() end,players=function() return {} end}
local exam=W.new(svc)
exam:close()
exam:close()
print("two closures, first failed, write attempts",writes,exam.week)
local p,hp=newPlayer(104)
assert(P.chooseStarter(p,"Leaf"))
local received
local server=M.new({FireClient=function(_,_,data) received=data end})
server:session(p)
server:kitsLoaded(p)
print("initial kits",received.kits and received.kits.selected)
server:request(p,{action="Ready"})
print("Ready response",received.phase,received.kits)
local day=20000
local D=H.load("Shared/DailyQuests")
while D.today(day)[1].id~="Jutsu5" do day+=1 end
P.now=function() return day*86400 end
local actor={usedJutsu={}}
local fake={human=actor,playerId="Leaf",combat={request=function() return true end}}
H.workspace.GetServerTimeNow=function() return now end
for i=1,5 do now+=20;server:act(fake,actor,{action="Technique1",clientTime=now},now) end
P.duelEnded(p,fake,true)
print("5 identical accepted commands",hp.data.daily.progress)
local loadingStore=R.memoryStore()
local loadUpdate=loadingStore.update
loadingStore.update=function(self,k,fn) coroutine.yield() return loadUpdate(self,k,fn) end
P.repo=R.new(loadingStore,{owner="C",clock=function() return now end,sleep=function() end})
local early={Name="tester105",UserId=105,Parent=H.Players}
local thread=coroutine.create(function() P.load(early) end)
assert(coroutine.resume(thread))
P.release(early)
early.Parent=nil
assert(coroutine.resume(thread))
print("departed during load: ready after departure",P.ready(early),P.repo.handles.u_105~=nil)
loadingStore.update=loadUpdate
local p6,h6=newPlayer(106)
for i=1,51 do assert(P.run(p6,"grantRyo",{amount=1000,receipt="receipt_"..i})) end
local amount=h6.data.wallet.ryo
local ok=P.run(p6,"grantRyo",{amount=1000,receipt="receipt_1"})
print("old receipt after 51 grants",ok,amount,h6.data.wallet.ryo)
local q,hq=newPlayer(107)
assert(P.chooseStarter(q,"Leaf"))
local coins=hq.data.wallet.ryo
hq.busy=true
local purse=H.load('Server/Thugs').ended(q,true)
print("rogue: displayed vs credited",purse,hq.data.wallet.ryo-coins)

```

### Sortie observée

```text
[NinjaDuel] progression: no DataStore here, profiles kept in memory for this session
fallback true true
server1 400
[NinjaDuel] progression: no DataStore here, profiles kept in memory for this session
server2 0
during save true true reward nil wallet 0 0
ranked winner nil loser 976
[WARN]
[NinjaDuel] progression: tester101's profile not saved on leaving (Profile unavailable / busy)
after disconnect true 120 nil Session locked
creation true nil nil
challenge at 599 true
challenge at 601 false
guard after reset true false
guard after tick true true Guarding
two closures, first failed, write attempts 1 2026-12-11
[NinjaDuelFirst] 104 joined 0.0s
initial kits Leaf
Ready response Selection nil
5 identical accepted commands {
    Jutsu5 = 1,
}
departed during load: ready after departure true true
old receipt after 51 grants true 51000 52000
rogue: displayed vs credited 60 0

```
