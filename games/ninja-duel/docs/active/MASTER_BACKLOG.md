# Backlog maître cumulatif

Audit documentaire du 2026-10-17, base `04d6eb0`. Propriétaire unique : travail, priorités, dépendances et critères de clôture. Les liens d’archive prouvent la provenance ; ils ne délèguent aucune instruction active. Les anciennes preuves restent datées et ne valent pas validation du HEAD.

Statuts : OPEN/PARTIAL/IN_PROGRESS/DONE/BLOCKED/DEFERRED/REJECTED. Résultat IMPROVED : DONE + outcome IMPROVED + justification/proof. Une clôture technique ne clôt pas l’item visuel adjacent. Chaque ticket référence au moins une source documentaire liée ou une `justification` explicite non vide ; NONE/TBD ne constituent pas une provenance. Chaque exigence détaillée conserve sa source ; consulter [couverture](../archive/reports/SOURCE_COVERAGE.md), specs et documents complets avant exécution. Les idées research restent candidates tant que non validées. Dependencies désigne les prérequis pour clôturer le critère, pas une interdiction d’auditer en parallèle.

Convention DONE : un ticket clôt son critère, pas une feature entière par déduction. `outcome: VERIFIED_TECHNICAL` = DONE technique ; `VERIFIED_NATIVE` = critère natif Studio prouvé ; `VERIFIED_HUMAN` = critère accepté visuellement/humainement. Evidence distingue TECHNICAL / NATIVE_STUDIO / HUMAN_VISUAL : PASS, PENDING, FAIL ou NOT_APPLICABLE justifié, avec artefact et preuve. IMPROVED documente les mêmes dimensions. Les DONE existants VERIFIED_TECHNICAL ne valent pas acceptation Studio/humaine.

Une feature technique peut donc avoir un ticket DONE et un ticket visuel PARTIAL/OPEN : COM-001 → COM-002/003/004/005 ; DEF-001/004 → DEF-002/003/005 ; CHR-*-001 → CHR-*-002 et CHR-CORE-001/002 ; LAB-001 → LAB-002/003 ; QA-002/003 → QA-001/005. Ne pas cacher ces suites lorsque les tests passent. Si tous les critères restent dans le même ticket, conserver PARTIAL jusqu’à leur validation.

Avant tout nouvel ID, rechercher une intention équivalente dans le backlog, y compris DONE/DEFERRED/REJECTED. Enrichir l’ID existant et ajouter la source ; scinder en sous-ID lié au parent seulement si son périmètre devient trop large. Deux formulations ou deux dates ne justifient jamais deux tickets de même intention.

<a id="joueur-001"></a>
**Reprise DEV demandée par François le 18/12 · DEC-056.** Commencer par JOUEUR-001, reproduire 002–003 avant modification. Traiter 004 avant ouverture et poursuivre 005–008. Relier les tickets existants et conserver les preuves par lot. Les rapports documentent les observations et hypothèses. Ouvrir les HTML localement pour les images.

[audit code et reproductions](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Audit_2026-12-17.md) · [quatre audits illustrés](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_4_audits.html) · [direction de jeu](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Direction_Jeu.md) · [boucle, captures et sonde tactile](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Boucle_Joueur.html)

## JOUEUR-001 — Rejouer une session de bout en bout

- status: OPEN
- priority: P0
- dependencies: NONE
- subsystem: qa
- character: ALL
- summary: DEV commence par une prise témoin sur profil QA neuf, puis refait le parcours corrigé. Utiliser HumanBot, Studio MCP, OutfitCheck et LoopBot selon leurs capacités. Préserver les données et le travail local.
- sources: [DEC-056](DECISIONS.md#dec-056) · [boucle, captures et sonde tactile](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Boucle_Joueur.html)
- validation: Conserver commit, profil, empreinte, périphérique, vidéo avec son et repères temporels si possible. Sinon séquences et journaux horodatés, limite explicite. Viser 15–20 min de jeu réel continu sur le même profil, sans forcer kit, victoire ni téléportation. Forêt → création → village → rival → défaite → dojo → revanche → arène → tournoi → reconnexion. Refaire les points sensibles sur téléphone, manette et clavier. Pour chaque anomalie indiquer geste, attendu, observé, correction et preuve avant/après. Séparer PASS logique, natif et humain.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, NATIVE_STUDIO, partiel : forêt → combat → chemin → création → scène de l'Ōtsutsuki → Konoha (« CHOOSE YOUR INSPIRATION »). Le tableau de la course des toits couvrait la rue pendant la scène de la porte : corrigé dans `c8b135df`, pas revu à l'écran. Le Play a été arrêté de l'extérieur avant le choix de l'inspiration ; la suite reste à faire. Repris le même jour (jusqu'à `eb8a82f7`) : choix de l'inspiration, chapitre 2, premier duel avec kit gagné (page de gains complète), retour à « BEAT THE EIGHT ». Corrigés et revus à l'écran : la carte dit INSPIRATION après le choix ; les voyous laissent tranquille le nouveau venu sans inspiration (`Thugs.spares`). Rival, défaite, dojo, revanche, arène et tournoi restent à jouer ; la reconnexion ne se teste pas en local (profils en mémoire).
- outcome: PARTIAL (NATIVE_STUDIO)

## JOUEUR-002 — Comprendre et jouer l’embuscade sans kit

- status: OPEN
- priority: P0
- dependencies: NONE
- subsystem: forest
- character: ALL
- summary: Marche cinématique courte, porte visible, agresseur qui surgit et arme son coup, transition fluide vers le contrôle. Mouvements neutres et commandes autorisées partagées.
- sources: [DEC-056](DECISIONS.md#dec-056) · [boucle, captures et sonde tactile](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Boucle_Joueur.html)
- validation: Tester chargement lent, immobilité, demi-tour, poursuite visible, défaite et victoire. Pas de coup subi sous chargement, de duel inexpliqué à distance, de kit implicite, de sceaux, outil, portrait ou maîtrise de Lee. Première défense lisible. Vérifier création à la porte puis reconnexion.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, TECHNICAL : déclencheur sans horloge (`Forest.meets`), duel là où il l'arrête, « BARE HANDS », tactile limité à `Config.Bare`, coupe UTF-8 (Forest 9). Studio et ressenti à venir ; marche filmée et mouvements neutres non faits. 18/12 DEV, NATIVE_STUDIO (place commune, chargée à chaud jusqu'à `616f109c`) : la prise témoin montre le combat lancé à 10,7 s, avant toute touche. Après correction : immobile, pas de combat ; en marchant, le combat part à 23 studs, sur place, en BARE HANDS. Les losanges SUB sont retirés (`616f109c`). Victoire, chemin, création à la porte, Konoha. La page VICTORY de 630 px pour deux lignes est corrigée dans `c8b135df`, pas revue à l'écran. Reconnexion et défaite non rejouées.
- evidence_addendum_19_12: 19/12 François (HUMAN_VISUAL_FEEL, après avoir joué) : « Le premier bandit n'a pas d'identité propre, on dirait qu'il y a un truc par-dessus l'identité de Lee ; on a toujours la position de Lee au début, pas d'animation, d'introduction. » Son choix : l'avatar se bat d'abord en débutant, à sa façon (garde et coups simples à lui, pas ceux de Lee). DEV, TECHNICAL (Forest.spec 11 PASS) : l'entrée du bandit. Il attend en haut d'un arbre près du chemin, puis saute en un arc de 0,9 s devant le marcheur, se reçoit, dit sa réplique ; le duel part 1 s après, là où il a atterri (`Forest.ambush`, `KonohaRogueFX` : Parkour.Leap, LandHard, Rogue.Taunt). Reste : le corps et la garde du bandit à lui, et la garde de débutant de l'avatar. Cela demande des clips et un modèle à l'ANIMATEUR, puis le branchement DEV des familles `Novice` et `Rogue` dans le duel (le bandit joue aujourd'hui les clips de Lee). Studio à faire.
- evidence_addendum_19_12_soir: 19/12 DEV, TECHNICAL : les familles de clips de l'ANIMATEUR branchées dans le duel. Le bandit de la forêt et les voyous jouent Rogue.* (garde et posture, trois coups, lourd, touché, victoire), l'avatar sans kit joue Novice.* (actor.clips côté serveur, Authored.wear/remap côté client, seulement pendant que le corps est posé) ; le bandit du village saute avec Rogue.Ambush. Les poids de Lee donnés au départ, puis retirés le même soir (François, 21 h 07 : « il doit pas les avoir, pourquoi il les aurait ») : un nouveau joueur porte les pièces de base. Tests : Animation.spec (la pose du coup du bandit n'est pas celle de Lee), Forest.spec. Pas encore vu dans Studio.
- evidence_addendum_26_12: 26/12, 17 h DEV, TECHNICAL (contrôle de l'OUTILLEUR, N1 et N3) : le bandit et le joueur sont posés où rien ne se dresse (514 endroits de la forêt essayés hors de Studio : 96 mettaient le bandit dans un tronc ou derrière, 45 dans des racines, plus aucun), le cercle s'écarte des arbres géants, le joueur est arrêté deux secondes pendant que le bandit tombe devant lui, et retrouve ensuite l'endroit où il était (`Forest.setting`, `HubMove.stopped`). À la porte, toute la ligne ouvre la création : on pouvait la contourner et entrer sans ninja (`Forest.arrived`). À voir dans Studio.
- outcome: PARTIAL (TECHNICAL + NATIVE_STUDIO)

## JOUEUR-003 — Conserver le personnage habillé dans tous les combats

- status: OPEN
- priority: P0
- dependencies: NONE
- subsystem: avatar
- character: ALL
- summary: Comparer corps de promenade et de duel, local et adversaire. Examiner ajustement, soudures, changement de modèle, vêtements de secours et visibilité pendant les transitions.
- sources: [DEC-056](DECISIONS.md#dec-056) · [boucle, captures et sonde tactile](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Boucle_Joueur.html)
- validation: Filmer face, dos, profil sur avatar propriétaire et bloc R15 avec tenue de base puis autre tenue. Marche, garde, trois coups, saut, projection, réception, KO et retour. Pas de double couche, membre manquant, décalage, pièce en retard ou traversée visible. Comparer aussi les deux clients en PvP.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, NATIVE_STUDIO : tenue de base vue de dos dans le duel du bandit (marche, garde, coups, chute), puis tunique forêt et pantalon sable choisis à la porte, vus de face et de dos dans Konoha. Une seule couche, rien qui flotte. Repris le même jour en duel avec kit (col haut, short, sandales noires) : à mi-vie, l'usure de combat du 10/10 se plaquait en rectangles sur la tenue modélisée. Corrigé (`FX.wearMarks`, `FX.wearCloth`) et revu à 20 % de vie : aucun rectangle, la tenue ternie. Reste pour l'ANIMATEUR : col bas en duel, manches qui peuvent rentrer dans le bras, dos lavande au soleil. Profil et PvP pas faits.
- evidence_addendum_19_12: 19/12 François (HUMAN_VISUAL_FEEL, après avoir joué) : « Toujours des problèmes des vêtements qui s'attachent au personnage. » Transmis à l'ANIMATEUR (les tenues sont à lui seul), qui doit le reproduire et le corriger.
- outcome: PARTIAL (NATIVE_STUDIO)

## JOUEUR-004 — Fiabiliser les gains et les contrôles avant ouverture

- status: OPEN
- priority: P0
- dependencies: NONE
- subsystem: progression
- character: ALL
- summary: Reprendre tous les cas de l’audit du 17, notamment indisponibilité DataStore, écritures concurrentes, verrou orphelin, résultat classé partiel, création, reçus, quêtes, examen et réservation PNJ.
- sources: [DEC-056](DECISIONS.md#dec-056) · [audit code et reproductions](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Audit_2026-12-17.md)
- validation: Sur données isolées injecter panne, sauvegarde suspendue, départ, reconnexion et rejeu tardif du reçu. Aucun faux succès, gain perdu ou doublé. Contrôler les deux profils et la libération des PNJ. Corriger le test d’isolation sans affaiblir son contrôle, exécuter les suites et vérifier la provenance des quatre builds.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, TECHNICAL : serveur hors ligne sans mémoire en live, gains pendant une sauvegarde, fermeture après écriture ou chargement, profil libéré après le forfait, rechargement, création confirmée, bourse créditée, garde, Ready, quête jutsu, examen, défi libéré (ProfileSafety 7). Reste : reçus durables au-delà de 50, défis parallèles, essai à deux serveurs. 26/12 DEV, TECHNICAL : le verrou orphelin. Le serveur qui tient encore un profil est prié de le lâcher (`Progression.askFor`, `letGo`, `MessagingService`), et le profil est pris au bout de 12 s s'il ne répond pas ; ses écritures sont alors refusées. Mesuré avec les mêmes pannes que ProfileStore (`lab/outils-tiers/essais-dev/saves.luau`) : 87 s d'attente avant, 13 maintenant ; 86 puis 2,3 quand l'ancien serveur croit encore que le joueur est là. ProfileSafety 12. Reste : l'essai entre deux vrais serveurs.
- outcome: PARTIAL (TECHNICAL)

## JOUEUR-005 — Maîtriser les techniques et apprendre après une défaite

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: combat
- character: ALL
- summary: Tester les huit kits et leurs techniques, notamment portée, garde de sable, feintes, prises, poursuites et effets sous latence. Aligner première capacité réellement équipée, coach, HUD et tactile.
- sources: [DEC-056](DECISIONS.md#dec-056) · [direction de jeu](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Direction_Jeu.md)
- validation: Pour chaque starter réussir la première technique disponible. Revoir les cas de la direction de jeu des deux côtés, à vitesse réelle et au ralenti. Distinguer raté, garde, parade, touche et rupture par pose, son, VFX et réaction. Dojo répétable depuis une défaite, réussite sur effet réel puis transfert en revanche. Équilibrer après mesure.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, TECHNICAL : `firstSlot` calculé par le serveur (coach, HUD, tactile), sceaux tactiles selon `sealReady` (FirstCombat). Revue des huit kits, dojo et exercices à venir.
- outcome: PARTIAL (TECHNICAL)

## JOUEUR-006 — Passer spontanément de la balade au duel

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: village
- character: ALL
- summary: Comparer provocation, riposte et acceptation avec deux joueurs réels. Unifier refus et expiration. Tester le tactile, les passants, la hauteur, un lieu occupé et la déconnexion.
- sources: [DEC-056](DECISIONS.md#dec-056) · [quatre audits illustrés](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_4_audits.html)
- validation: Un refus annule tout départ résiduel. Délai identique côté client et serveur. Entrée directe compréhensible, tenue, techniques et lieu cohérents, enjeu de classement explicite. Tester revanche, arène et tournoi avec le même enchaînement. Vérifier que chacun comprend son objectif suivant.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter. 18/12 DEV, TECHNICAL : une fenêtre de 8 s (riposte, bandeau, invitation), refus et expiration effacent la riposte (HubFight). Essai à deux joueurs à venir.
- outcome: PARTIAL (TECHNICAL)

## JOUEUR-007 — Traverser librement le village

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: map
- character: ALL
- summary: Relier marché, auvents, toits, point de vue, dojo et lisière. Vérifier les parcours hors course, le guidage discret et les limites du monde.
- sources: [DEC-056](DECISIONS.md#dec-056) · [quatre audits illustrés](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_4_audits.html)
- validation: Parcourir dans les deux sens sans menu obligatoire. Tester murs, coins, réception, caméra en ruelle et combat à hauteur différente après les correctifs du 27/11. Pas de mur invisible surprenant, cible perdue ou IA immobilisée. Mesurer la fluidité aussi sans captures.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter.
- evidence_addendum: 19/12 (DEC-057, passe commune 5 ; références Ninja Time, Shindo Life, Shinto) : DEV, saut de chakra (saut maintenu puis relâché), bond ciblé vers bord de toit, cime d'arbre ou poteau avec repère (DESIGN), roulade au sol et ruée en l'air partout, réception roulée après une longue chute ; critère : traverser le village par les toits et la forêt par les arbres sans toucher le sol, mesuré par le robot de l'OUTILLEUR avant et après.
- evidence_addendum_2: 19/12 (DEV, TECHNICAL, commit 7f4ccd9e ; Studio pas encore, l'ordinateur n'est pas relié) : le saut de chakra (`Client/HubLeap`). Le saut maintenu 0,35 s montre la cible où regarde la caméra (le toit d'un des 190 bâtiments, la cime d'un des 421 arbres : `Perch` invisible et solide ajoutée en haut du feuillage par `Server/Hub`), 46 studs à plat, 34 de haut, cône de 30°, jamais par-dessus un bord (forêt, village, plaine) ; relâché, le corps vole sur l'arc et s'y pose (Parkour.Leap étiré, accroupi sur une cime, roulade sur un toit en courant ; les autres le voient, pose `lunge`). Une ruée en l'air par saut (Ninja Time). La réception roulée existait (HubBody, chute > 62). Mesure sans écran (`HubLeap.spec`, 7 PASS) : la porte → les visages des Hokage en 12 sauts par les toits, 190 toits sur 190 reliés, la forêt traversée en 8 sauts d'arbre. Reste : NATIVE_STUDIO (la marque, l'arc, la caméra, les cimes du modèle de l'ANIMATEUR), le robot de l'OUTILLEUR, l'avis de François.
- evidence_addendum_3: 19/12 François (HUMAN_VISUAL_FEEL) : « Plus de double saut ni de salto en balade » après le bandit. DEV, NATIVE_STUDIO (la session laissée après le bandit, touches simulées de Studio) : avec deux appuis séparés de 0,35 s, double saut (vy 54) et salto complet. Le défaut ne s'est pas reproduit dans ces conditions. Deux causes humaines trouvées et corrigées (TECHNICAL, Hub.spec 28 PASS). Roblox redemande le saut à chaque image tant que la touche reste appuyée : un premier saut tenu dépensait le second dans la montée. Et un double appui rapide (moins de 0,18 s) était perdu. Le second saut demande maintenant un nouvel appui (`Move.secondJump`), et un appui trop tôt part à 0,18 s. À rejouer par François.
- evidence_addendum_4: 25/12 (DEV, TECHNICAL et NATIVE_STUDIO ; François : « le saut de chakra […] possible à maintenir en courant », « que les saltos, ça soit moins répétitif », « de vrais animes ninja retravaillé dans blender ») : le grand saut se charge en courant et part au relâché. Douze figures refaites dans Blender d'après de vrais acrobates (`tools/blender/p8_flips.py`), choisies par `Client/HubFlips` selon la vitesse, le virage, la hauteur et le temps en l'air (`Move.airTime`), avec quatre façons de retomber. On ne traverse plus les gens (`Client/HubSolid`). Tests : HubFlips 6, HubLeap 10, Hub 36. Détail et mesures : CURRENT_STATE, 25/12. Reste : l'avis de François en jouant, la manette, le téléphone.
- outcome: PENDING

## JOUEUR-008 — Intégrer la DA approuvée et clarifier les écrans

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: design
- character: ALL
- summary: Identifier pour DEV les sources DESIGN, ANIM et OUTILLEUR, branches, commits, composants, assets et maquettes Figma si accessibles. Reprendre les originaux. Si une source manque, nommer précisément laquelle et avancer sur les éléments disponibles.
- sources: [DEC-056](DECISIONS.md#dec-056) · [direction de jeu](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Direction_Jeu.md)
- validation: Comparer maquette et rendu côte à côte sur ordinateur et petit écran. Une action principale claire. Vérifier création, menus, journal, carte, boutique, HUD, progression, tournoi et défaite. Aucune superposition, troncature ou action indisponible présentée comme prête. Joindre les écarts restants.
- evidence: Base 17ccddbe, diagnostic des 17–18/12 dans ENGINEERING_REVIEW. Correction, NATIVE_STUDIO et HUMAN_VISUAL à documenter.
- outcome: PENDING

## JOUEUR-009 — Un Konoha reconnaissable : maisons, porte, forêt, falaise

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: map
- character: ALL
- summary: (François, 19/12 : « faible au niveau du village […] la forêt, les portes, les maisons, les pierres de Kage ») ANIMATEUR : maisons de Konoha (toits arrondis, enseignes, noren, châteaux d'eau, 3–4 types et variantes, vrais murs et portes à l'échelle), grande porte rouge et sa guérite, forêt de vrais arbres où se poser (cibles du bond ciblé), falaise des Kage taillée avec têtes lisibles de loin et chemin au sommet. DESIGN : identité de Konoha (DA v2 encre) avec ces modèles.
- sources: [DEC-057](DECISIONS.md#dec-057) · document du projet `claude/passe-commune-5-konoha-qui-donne-envie-2026-12-19`
- validation: Vu dans la place commune, depuis la rue, les toits et la forêt, de jour, en mouvement. Références de l'anime consultées avant de modéliser (règle du 14/11). Façades cassables conservées (WorldReaction). Pas de chute de fluidité mesurable (OUTILLEUR).
- evidence: 19/12, ouverture (DEC-057).
- outcome: PENDING

## JOUEUR-010 — Des clips comme le pilote, à la demande

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: capture
- character: ALL
- summary: (François, 19/12 : « je veux que le CM soit capable de produire des clips similaires à celui-là ») OUTILLEUR : généraliser les scripts du pilote (`NDCM_PILOT_WALL_CAM`, `NDCM_PILOT_WALL_TAKE`) en un format unique, une scène `sceneFilm` et une liste de plans calés sur l'horloge de la scène, en JSON, avec le gabarit de montage. CM : la recette écrite du format « WATCH THE … » et trois clips suivants proposés. DEV : ce que `sceneFilm` doit savoir faire pour eux (W1, W2…).
- sources: [DEC-057](DECISIONS.md#dec-057) · [rapport du pilote](../reports/cm-pilote-ruelle-2026-12-18/README.md)
- validation: Un deuxième clip au niveau du pilote, fait avec l'outil en deux heures au plus, sur la place commune, sans prendre l'écran. Les six questions du CM répondues avant livraison. Rien de publié sans François.
- evidence: 19/12, ouverture (DEC-057).
- outcome: PENDING

## DOC-001 — Entrée unique et orchestration cumulative traçable

- status: DONE
- priority: P0
- dependencies: NONE
- subsystem: docs
- character: ALL
- summary: Entrée unique et orchestration cumulative traçable
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Exactement sept sources actives, START par rôles, inventaire complet, conservation historique, références internes valides et vérification anti-doublon documentaire.
- evidence: 2026-10-17 : audit à 04d6eb0, inventaire et dispositions dans archive/audits/2026-10-17/AUDIT.md ; checks documentaires à consigner dans le journal. Aucune preuve gameplay créée.
- outcome: VERIFIED_TECHNICAL

<a id="partie-001"></a>
## PARTIE-001 — Les défauts trouvés en jouant une partie complète

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: player-experience
- character: ALL
- summary: François (23/12, 1 h 09 et 2 h 35) : jouer une partie complète comme un vrai joueur, noter tous les bugs et toutes les incohérences, juger l'ambiance, l'interface et les animations. 230 constats ; ceux du DEV se corrigent ici, les autres sont transmis.
- sources: [rapport du 23/12](../reports/parties/2026-12-23.md) · [DEC-069](DECISIONS.md#dec-069) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-PARTIE-20261223)
- validation: chaque correction revue à l'écran dans le build commun ; l'entraînement fini sans défaite d'office ; un duel sur le toit de l'hôpital et la finale dans le stade joués ; aucune image verte dans l'arène ; puis une nouvelle partie de François.
- evidence: 23/12 DEV : partie jouée au build 8c76aa39 ; les défauts du DEV corrigés (rapport, « L'après-midi »), l'écran DUELS, l'examen, le boss, les mots du combat et les places du village v3 compris ; revu dans Studio le soir sur ordinateur puis sur un iPhone 14 simulé, une trentaine de défauts de plus trouvés et corrigés (« Le soir, dans Studio », « Au téléphone ») ; à minuit, la course des toits courue en entier par un outil, six défauts corrigés ; les 26 exercices de l'entraînement réussis à la suite, un duel joué sur le toit de l'hôpital (« Le dernier tour, sur ordinateur »). Reste : le son écouté, puis une nouvelle partie de François.
- outcome: PENDING

<a id="village-001"></a>
## VILLAGE-001 — Le village lieu par lieu : toit de l'hôpital, académie, grande porte, falaise des champions

- status: IN_PROGRESS
- priority: P0
- dependencies: KONOHA-002
- subsystem: map
- character: ALL
- summary: DEC-064 (François, 21/12) : tout le village est refait autour de lieux forts, dessinés par nous. Chacun a une silhouette lisible de loin, une activité et un duel propre. Vague 1 : le toit de l'hôpital, l'académie et sa cour, la grande porte. Vague 2 : la falaise des champions, les bains et la rivière, les ruelles et le comptoir de nouilles. Vague 3 : la tour de guet, la colline aux cerfs-volants, le sanctuaire. DEV : le duel du toit (draps et citernes cassables, chute dans la rue), les leçons et la cloche de l'académie.
- sources: [DEC-064](DECISIONS.md#dec-064) · [DEC-066](DECISIONS.md#dec-066) · [DEC-069](DECISIONS.md#dec-069) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-VILLAGE-20261221, INBOX-DEV-PLAN-20261222)
- validation: silhouettes validées par François avant modélisation ; chaque lieu reconnu de loin sur la planche ; un duel joué sur le toit de l'hôpital sans blocage ni chute à travers le sol ; François en jouant.
- evidence: 21/12 DEV : décision et plan ; rien de modélisé. 21/12 22 h 15 DEV (TECHNICAL) : la forêt a sa route haute (9 arbres géants posés à la main, paliers, branches, sommets) et le kit accepte des modèles importés, nettoyés de leurs scripts. Tests Forest 13, District 6, HubLeap 8. 22/12 1 h 30 ANIMATEUR (NATIVE_STUDIO) : les trois lieux posés dans l'ancien village. 22/12 2 h DEV (TECHNICAL) : le village entier du plan de François (DEC-066), la forêt et le bandit modélisés, branchés et testés sans Studio ; éteints tant que leurs meshes ne sont pas publiés. Tests VillagePlan 12, Forest 14. 22/12 14 h : le village et le plan du DEV sont abandonnés (François, DEC-069) ; la map continue avec l'ANIMATEUR et le DESIGN.
- outcome: PENDING

<a id="fini-002"></a>
## FINI-002 — Le jeu fini, selon François : sept points

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: progression
- character: ALL
- summary: DEC-070 (François, 24/12 0 h 35) : village esthétique, intro cohérente, combat jouissif, animations jouissives, déplacement vraiment libre et ninja, les 20 maîtres à obtenir, l'envie d'enchaîner et de monter en ranked. Ce ticket suit les sept ; le travail reste dans les tickets de chacun (VILLAGE-001, JOUEUR-002, COM-002 à 007, ANIM-001 à 007, MOV-005, CHR-EXT-002, RANK-001).
- sources: [DEC-070](DECISIONS.md#dec-070) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-FINI2-20261224)
- validation: François joue et dit oui, point par point. Aucun test avec des inconnus. Une partie entière à la manette.
- evidence: 24/12 DEV (TECHNICAL) : `tools/kits/les_vingt.luau` dit où en est chacun des 20. Les 8 ont de 139 à 161 clips Blender, un arbre, une tenue ; les 12 autres ont leurs règles et leurs techniques, et rien d'autre.
- evidence_addendum: 25/12 au soir (DEV, TECHNICAL ; François, 18 h 33 : « que les animations soient un peu améliorées ou revisitées pour s'adapter vraiment à ça, à ce rythme, et que ça se voit ») : les 35 coups légers des huit kits réécrits dans Blender aux temps du serveur (`tools/blender/p9_strings.py`), le corps en place à la première image du contact, l'adversaire qui répond aussitôt, l'enchaînement du kit joué aussi dans la rue. Tests Strings 7, HubFight 26. Reste : l'avis de François en jouant. 25/12 dans la nuit (DEV, TECHNICAL ; François, 20 h 30 : « il faudrait le même système, mais pour la réception des coups, quand on bloque, quand on esquive, quand on se déplace ») : chaque coup léger a sa réponse, reçue, bloquée, esquivée ou manquée, sur l'horloge du coup dessiné (90 clips, `tools/blender/p10_answers.py`) ; mesuré avec 90 ms de réseau : 6 images de retard avant, 0 maintenant (`tests/Answers`, 13). Reste : Studio, et l'avis de François. 26/12 après minuit (DEV, TECHNICAL ; François, 25/12, 22 h 27, sur ce film : « C top » ; puis 23 h 43, sur celui de l'air : « plusieurs plongeons vers le sol […] corrigés ce qui n'est pas cohérent avec le perso et dans l'anim elle meme ») : les coups en l'air des huit et leurs réponses (`tools/blender/p11_air.py`), relus avec les fiches ; seul LEAF descend, l'autre dans les bras ; quatre coups au sol remplacés ; un corps qui tombe cogne le sol. Test AirBlows 7. 26/12 dans la nuit (DEV, TECHNICAL) : les coups au sol hors enchaînement, 74 gestes avec leurs réponses et leurs gardes (`tools/blender/p12_moves.py`), l'adversaire tenu suit la projection, celui qui est mis à terre est pris par le sol ; sept gestes qui s'arrêtaient avant l'autre redessinés, et un test qui le refuse désormais (`tests/GroundBlows`, 7). Reste : Studio, et l'avis de François en jouant.
- evidence_addendum: 26/12, au petit matin (DEV, TECHNICAL) : les gestes des jutsu des huit, trois parties aux temps du serveur (`tools/blender/p13_jutsu.py`, `JutsuGestures` 6), et les quatre coups qui en terminent un ; se relever, chacun à sa manière (`tools/blender/p14_rise.py`, `Rise` 3) ; les lancers, qui partaient derrière eux (`p15_throws.py`, `Throws` 4). Studio PENDING.
- evidence_addendum: 26/12, fin de nuit (DEV, TECHNICAL ; partie à l'aveugle et parkour de l'OUTILLEUR) : l'ultime gardé et son mot (F1, `Ultimates` 16), SHIFT qui court et verrouille (F2, `Input` 24), le niveau 4 (F5), les bords du monde (P1 et P2, `District` 10). Studio PENDING.
- outcome: PENDING

<a id="last-001"></a>
## LAST-001 — La manche ONE JUTSU LEFT : à une manche partout, une technique chacun, une fois

- status: IN_PROGRESS
- priority: P1
- dependencies: NONE
- subsystem: combat
- character: ALL
- summary: Demandée par le CM, « vas-y » de François le 25/12. La manche qui décide un duel : la lumière descend, chacun garde une technique et ne la lance qu'une fois ; les coups, la garde, l'esquive, la substitution, l'outil et les déplacements restent ; les autres techniques, la page des sceaux, l'ultime et l'éveil sont fermés. Il la choisit pendant l'annonce, avec la touche de la technique ; sans choix, la plus chère qu'il connaît. Écrite et essayée hors de Studio, éteinte (`Config.LastJutsu.Enabled`) ; dans une place de travail, F6, « Manche : une seule technique » y va tout de suite.
- sources: [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-CM-ANIME-20261225) · [CURRENT_STATE](CURRENT_STATE.md)
- validation: François perd ou gagne cette manche et sait pourquoi sans qu'on lui explique. Puis il dit si elle s'allume pour tous.
- evidence: 26/12 DEV (TECHNICAL) : `tests/LastJutsu` (11), `tests/LastLight` (3). Mesurée, ordinateur contre ordinateur, 112 manches de chaque (`tests/LastJutsu.sim.luau`) : elle dure autant qu'une autre (55 s contre 54), la technique part 98 fois sur 100, SAND n'y gagne rien (43 % contre 64 ; 28 manches par kit, à dix points près).
- outcome: PENDING

<a id="bal-002"></a>
## BAL-002 — L'équilibre des huit, mesuré : Sand gagne 77 manches sur 100, GentleFist 32

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: combat
- character: ALL
- summary: Même force d'ordinateur des deux côtés, chaque kit contre les sept autres (`tests/KitMatrix.sim.luau`, 168 manches par kit, forces EASY et NORMAL) : Sand 78 %, Legion 64, Copycat 59, Leaf 49, Flashstep 46, Mirage 38, GentleFist 35, Lion 33. L'écart vient du kit seul, joué par l'ordinateur ; entre deux humains il n'est pas connu. En attendant, il est retiré de la force des rivaux et des adversaires du tournoi (`Shared/Rivals.EDGE`). THE AVENGER, le dernier des huit alors, est remonté avec son nouveau rythme ; les autres suivent avec le leur.
- sources: [DEC-070](DECISIONS.md#dec-070) · [CURRENT_STATE](CURRENT_STATE.md)
- validation: chaque kit entre 42 et 58 % contre les sept autres dans le même calcul, sans retirer à aucun ce qui le rend lui-même ; puis des duels joués par François avec Lion et contre Sand.
- evidence: 24/12 DEV (TECHNICAL) : les deux tableaux. 24/12, 3 h (TECHNICAL) : THE AVENGER a son nouveau rythme (FINI-002, `Fighters.Lion.AttackProfile`) ; mesuré de nouveau, moyenne EASY et NORMAL : Sand 77, Legion 63, Copycat 58, Leaf 46, Lion 45 (il était à 33), Flashstep 42, Mirage 36, GentleFist 32. `Rivals.EDGE` suit.
- evidence_addendum: 26/12, 7 h (DEV, TECHNICAL) : les combattants simulés sont verrouillés l'un sur l'autre, comme en match (ils ne l'étaient pas). SAND 63, LEGION 62, COPYCAT 51, FLASHSTEP 47, GENTLEFIST 45, LION 43, MIRAGE 43, LEAF 41. Deux kits au-dessus de 58, un sous 42.
- evidence_addendum: 26/12 DEV (TECHNICAL) : après les nouveaux coups en l'air, 63-37, contre 56-43 la veille au soir avec le même calcul (`tests/kit_matrix.py`, forces 0,5 et 1,5). Une retouche de `CombatDamage` (LION, MIRAGE, LEAF en plus, GENTLEFIST, LEGION en moins) donne 62-35 à 140 manches par kit, sept des huit entre 45 et 62 ; elle est retirée : le Rasengan de LEGION tombait sous 18, et ni LEGION ni LION n'avaient bougé, le levier n'est pas là. LION donne autant qu'il prend (72 % contre 71 % de vie par manche) et perd deux manches sur trois : à regarder manche par manche. À refaire avec les coups au sol. 26/12 dans la nuit (TECHNICAL) : refait avec les coups au sol, 224 manches par kit : LEGION 61, SAND 55, COPYCAT 51, LION 48, LEAF 48, GENTLEFIST 45, MIRAGE 45, FLASHSTEP 43. LION : sa marque maudite lui coûtait 9 % de sa vie par manche ; elle brûle 1 de vie par seconde au lieu de 1,4 et ses coups font 7 % de plus. Il ne reste que LEGION au-dessus de 58 (à force 1,5, 61 encore avec 142 de vie au lieu de 148 : le levier est ailleurs, ses doubles et sa ruée à regarder). `Rivals.EDGE` suit. Puis les duels de François.
- outcome: PENDING

<a id="rank-001"></a>
## RANK-001 — Le classé jouable seul, le tournoi de la semaine, plus d'histoire ni de quêtes

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: progression
- character: ALL
- summary: DEC-070, point 7. (1) Des rivaux du village joués par l'ordinateur, à la cote vraie, font bouger le rang ; (2) la page DUELS s'ouvre sur l'échelle autour du joueur, le combat suivant est à un bouton ; (3) des rivaux se tiennent dans les rues et le défient ; (4) chapitres, sceaux, quêtes du jour et jours d'affilée disparaissent du jeu ; (5) le tournoi de la semaine est le grand rendez-vous, l'Ōtsutsuki son dernier combat.
- sources: [DEC-070](DECISIONS.md#dec-070) · [DEC-043](DECISIONS.md)
- validation: seul, un joueur neuf voit son rang bouger dès son premier combat classé, sait qui battre ensuite et enchaîne sans repasser par un menu ; la force de chaque rival suit sa cote (mesurée) ; plus un mot de chapitre ni de quête à l'écran ; vu dans Studio, puis François en jouant.
- evidence: 24/12 DEV (TECHNICAL) : (1) à (5) faits. Tests Rivals 8, Story 7, Tournament, MastersView, Shop, Ranked, HubLayout, InkSkin (manette) ; force mesurée par `tests/RivalLevels.sim.luau`. Pages dessinées à 1920 × 1080, 1292 × 860 et 749 × 388 (`tools/ui`). 24/12, 1 h 37 – 2 h 15 (NATIVE_STUDIO) : la rue, le duel, la carte de fin, RANKED et TOURNAMENT vus ; François y a joué (POGO battu 2-0, THE YELLOW FLASH perdu 0-2 ; son duel contre ONIGIRI KEN a été coupé par mon outil). Reste : un tournoi jusqu'à l'Ōtsutsuki, une partie entière à la manette, l'avis de François.
- outcome: PENDING

<a id="fini-001"></a>
## FINI-001 — Un jeu qui fait fini : la méthode de DEC-061 partout

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: appearance
- character: ALL
- summary: DEC-062 (François, 20/12 23 h 53) : tout ce qui se voit est fait à la main dans Blender pour une cible connue, envoyé une fois sur Roblox, branché sur le système de Roblox fait pour ça, passé sur sa planche, puis oui de François. Le code ne dessine plus. Lots, dans l'ordre de ce que voit le joueur : 1 tenues, BackAlley et Ichiraku, envoi en série ; 2 forêt, grande porte, place de l'examen, villageois et voyous habillés, cheveux, bandeaux et objets de kit portés ; 3 armes, objets de la rue, autres quartiers, falaise ; 4 effets et Ōtsutsuki en meshes, suppression des données de géométrie et du code d'ajustement.
- sources: [DEC-062](DECISIONS.md#dec-062) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-FINI-20261220)
- validation: les 15 premières minutes d'un nouveau joueur (forêt et bandit, grande porte, rues principales, hall et duels, boutique et garde-robe, les 8 prodiges) sans rien de généré, chaque famille passée sur sa planche et acceptée par François ; puis François en jouant.
- evidence: 20/12 23 h 55 DEV (TECHNICAL) : la porte unique de ce qui se porte accepte les pièces rigides (cheveux, bandeau, gourde : `LayeredWear.RIGID`) ; le serveur publie chaque pièce chargée aux clients (`ReplicatedStorage.NinjaWear`) ; l'aperçu de la boutique et de la porte les essaie sur sa copie de l'avatar ; une pièce envoyée passe avant l'ancien bandeau et les anciens cheveux ; une zone du kit peut remplacer la forêt (`sweep`), sans jamais emporter un corps vivant ni ce que le jeu marque `NinjaKeep`. Tests Garment 6, District 5.
- outcome: PENDING

<a id="tenue-002"></a>
## TENUE-002 — La garde-robe refaite : des pièces à superposer, fiche et silhouette validées avant de modéliser

- status: IN_PROGRESS
- priority: P0
- dependencies: TENUE-001
- subsystem: appearance
- character: ALL
- summary: DEC-063 (François, 21/12) : toutes les tenues sont à revoir. Les inspirations sont iconiques (boutique Robux), la base et les pièces sont originales façon Konoha. Couches : sous-couche, haut, gilet, manteau ou cape, bas, jambes, pieds, plus protège-bras, masque et dos ; le bandeau se porte au front, au cou, au bras ou à la ceinture. Obtention par le rang (gilet de chûnin, ANBU), en Robux et en Ryō. Rendu anime avec plis et coutures discrets. Pour chaque tenue : fiche de références, silhouette validée par François, modélisation, planche (6 corps et combinaisons), oui en jeu. Première vague : la base, Naruto, Sasuke et Lee, le gilet de chûnin, le bandeau aux quatre emplacements. DEV : les emplacements par couche dans la Boutique et le profil (migration), l'ordre des couches, le bandeau à emplacement choisi, le rang qui débloque.
- sources: [DEC-063](DECISIONS.md#dec-063) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-GARDEROBE-20261221)
- validation: chaque silhouette validée par François sur image avant modélisation ; chaque pièce sur la planche des 6 corps et des combinaisons, sans perçage ni pièce qui flotte ; en jeu, une tenue composée de 4 couches qui suit un coup de pied et une course sur un mur ; François en jouant.
- evidence: 21/12 00 h 30 DEV : décision et briefs ; rien de modélisé dans cette nouvelle approche.
- outcome: PENDING

## TENUE-001 — Les tenues du joueur en vêtements superposés Roblox (layered clothing)

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: appearance
- character: ALL
- summary: DEC-061 (François, 20/12) : les tenues sont faites de coques par partie du corps, générées et construites sur chaque client. Sur l'avatar du joueur, ça donne des épaules en ailes, le haut du bras nu, des manchettes qui flottent, une ceinture en jupe, des blocs, et parfois rien (SetRogue). Elles passent au système officiel de vêtements superposés : une pièce skinnée, des cages intérieure et extérieure, posée par Humanoid:AddAccessory en balade et en duel.
- sources: [DEC-061](DECISIONS.md#dec-061) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-CM-TENUES-20261220, INBOX-DEV-TENUES-KIT-20261220)
- validation: essai DEV dans Studio, un vêtement superposé sur le corps de duel recalé (World.RIG) qui plie avec les clips ; puis, par tenue, la planche de l'OUTILLEUR (6 corps, face, profil, coup de pied, plein soleil), sans peau entre deux pièces ni pièce qui dépasse ou flotte ; François juge en jouant.
- evidence: 20/12 DEV : constat et décision. 20/12 22 h DEV (`0b435c21`, TECHNICAL) : le jeu sait porter un vêtement superposé. Le contrat de données est `Shared/LayeredWear`. `Server/Garment` charge chaque vêtement une fois ; `Outfit.wear` le pose d'abord, en balade et en duel, et garde les anciennes pièces pour ce qui n'en a pas. Le client ne met plus de modèle rigide par-dessus. Test Garment : 4 PASS. Vide en attendant les numéros de l'ANIMATEUR. 20/12 21 h 50 DEV (NATIVE_STUDIO, observé par Claude) : une veste et un pantalon superposés du catalogue Roblox, posés sur le corps de duel recalé, plient avec la garde et la mise au sol. En revanche, un script ne peut pas régler les cages d'un WrapLayer (PluginOrOpenCloud). Le vêtement arrive donc entier : Accessory du Fitting Tool envoyé comme Model, chargé par InsertService:LoadAsset. La voie mesh plus cages est retirée.
- outcome: PENDING

## KONOHA-002 — Le décor en kit modulaire, quartier par quartier, comme l'arène

- status: IN_PROGRESS
- priority: P0
- dependencies: NONE
- subsystem: map
- character: ALL
- summary: DEC-061 (François, 20/12) : le village est généré (graine, maisons de 800 à 2 000 triangles étirées sur des blocs invisibles, murs en tronçons de 10 studs) et a été redimensionné après coup. Il est refait d'après trois piliers : le Konoha de l'anime (planche de références), le niveau des jeux Naruto de Roblox, la méthode des kits pros (pièces sur grille, texture commune, tracé en blocs puis kit puis habillage puis lumière). Les meshes sont de vrais modèles envoyés sur Roblox, et la collision vient du mesh. Premier quartier : les ruelles de combat et de tournage (BackAlley, la rue d'Ichiraku).
- sources: [DEC-061](DECISIONS.md#dec-061) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) (INBOX-DEV-TENUES-KIT-20261220)
- validation: la planche du quartier sous des angles fixes (au sol, sur les toits), avant et après ; les parcours de l'OUTILLEUR (toits, murs, rues) ; puis François en jouant.
- evidence: 20/12 DEV : constat et décision. 20/12 22 h DEV (`0b435c21`, TECHNICAL) : le bâtisseur de quartier est prêt. Le contrat est `Shared/DistrictKit` (pièces, zone, tracé, `enabled` après le oui de François). `Server/District` fabrique les pièces depuis leur mesh, avec une collision tirée du mesh, les murs à courir et les cassables du kit ; il retire de la zone les maisons et objets générés. S'il manque une pièce, le village généré reste. Test District : 4 PASS. Vide en attendant le kit de l'ANIMATEUR.
- outcome: PENDING

## HUB-003 — Le village agrandi par rapport aux joueurs (échelle 1,95)

- status: IN_PROGRESS
- priority: P1
- dependencies: NONE
- subsystem: map
- character: ALL
- summary: DEC-060 (François, 19/12) : « agrandir bâtiments etc par rapport aux joueurs, le monde est petit ». HubMap.Scale et KonohaLayout.Scale de 1,3 à 1,95 ; ce qui atteint grandit de HubMap.Grow, les vitesses et durées de sa racine.
- sources: [DEC-060](DECISIONS.md#dec-060)
- validation: tests (Hub, HubLeap, Solo, Loop, Online, toute la suite) ; puis dans Studio : la porte, une rue, une maison vues à hauteur d'avatar ; une course sur un mur jusqu'au toit d'une maison à trois étages ; un bond de chakra d'un toit à l'autre ; la traversée de la porte chez un maître (environ 25 s à pied) ; puis le ressenti de François (taille, vitesse).
- evidence: 19/12 DEV, TECHNICAL : HubMap.Grow ; HubMove (marche, course, saut, murs, rebond) ; HubLeap (portée, temps, toits) ; Solo (médailles, kunai) ; Hub (seuils des murs, quai à hauteur du ponton, horizon sous 2048) ; HubDress, Camera (seuils), KonohaFolkFX (pas des passants) ; Thieves.FAR. Pas encore vu dans Studio.
- outcome: PENDING

## ECO-001 — L'économie de la rue : défaites plafonnées, racket, vol, traque du voleur

- status: IN_PROGRESS
- priority: P1
- dependencies: NONE
- subsystem: progression
- character: ALL
- summary: DEC-059 (François, 19/12) : un duel perdu ne paie que 5 fois par jour ; le racket prend une part de la bourse ; un voleur peut tomber sur le joueur en balade et lui prendre de l'argent ; celui qui a volé se cache en ville, le battre rend l'argent plus une prime.
- sources: [DEC-059](DECISIONS.md#dec-059) · [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md)
- validation: tests/Street.spec (plafond, parts, vol, traque gagnée et perdue, duel quitté, fin du temps, vol annulé, anneau de la carte) ; puis dans Studio : un vol vu de la caméra du joueur (chute, bulle, fuite), l'objectif et l'anneau de la carte, le combat à la cachette, l'écran de fin ; enfin le ressenti de François (fréquence, sommes).
- evidence: 19/12 DEV, TECHNICAL : Shop.LossesPaid, ProfileSchema countLoss et réparation, Progression.duelEnded/versusEnded ; Thugs (parts, noms, figure) ; nouveau Server/Thieves ; Matches.thugFight {name, hunt} ; MastersView.goal, MiniMap.goalSpot ; KonohaRogueFX (états snatch et Rogue.Ambush), HubMove (chute « Robbed »), HubBody/HubFight.Falls ; UI (lignes de fin). tests/Street.spec 10 PASS. Pas encore vu dans Studio.
- outcome: PENDING

## AUDIT-001 — Audit du code du 19/12 : sauvegardes, failles, build

- status: OPEN
- priority: P0
- dependencies: NONE
- subsystem: qa
- character: ALL
- summary: Audit en lecture seule au commit f583161 (session séparée, demande de François) : perte de progression à l'arrêt, profils bloqués par un contenu retiré, kits payants ouverts en mode dégradé, inondation d'attributs, build qui livre sans tests, listes divergentes, petites fuites. Détail : SINCE_LAST_CLAUDE, INBOX-AUDIT-CODE-20261219.
- sources: [SINCE_LAST_CLAUDE](SINCE_LAST_CLAUDE.md) · [DEC-058](DECISIONS.md#dec-058)
- validation: Chaque point avec son test, tests/run.sh, les quatre builds et l'isolation verts. Sur un vrai serveur : arrêt pendant une sauvegarde (BindToClose), reprise du profil sur un autre serveur sans « Session locked ».
- evidence: 19/12 DEV, TECHNICAL : A1 (closeAll attend, sauvegardes parallèles, 25 s), A2 (S.repair : contenu retiré ou changé remis d'aplomb, p.repairs ; Shop.Renamed/Retired), A3 (kits de départ seulement en failed/offline), A4 (commandes gardées en SaveUncertain, Lost prévenu et rechargé), A5 (charge : changement seulement, 10/s), A6 (Ready 2/s), A7 (démarrages journalisés), B1 (~/.ninja-duel-tools, release refusée si SKIPPED sauf --allow-untested), B2 (artefact écrit après la porte), B3 (check() au lieu d'assert), B4 (Dev* hors release par convention, DEV_TOOLS, 3 suites dans run.sh, test d'alignement), B5 (test d'alignement des agrégateurs), P2 (session d'un parti, défis, pauses, écrans, classements). Commits b08d713c, c03344b8, 289dc4af, 0b8b5d2e, 8c7ad064. Reste : B5 dynamique et générateur (ANIMATEUR), P3 (structure, à planifier), rotation des entrées ACK des docs actives. Code mort supprimé et économie décidée le 19/12 au soir (DEC-059, ECO-001). P0 bis (physique, 19/12 soir, choix de François « F1 à F5 ») : F1 séparation par la vraie hauteur des corps (Combat.overlapY, celui du dessus glisse, Bodies.MinPush) ; F2/F3 Motor.sweep (boîte du corps des pieds à la tête, Blockcast, en travers puis en hauteur, pieds posés sur la surface, marche sur un pas de 1,1, clamp avant le balayage) pour travel, flight, descend, la partie manuelle de move et la gravité de secours ; Motor.standY et Ultimates (le sol sous le corps pris, un toit compris) ; F5 HubLeap (vol balayé par la boîte, atterrissage vérifié, faîtes acceptés jusqu'à 8) ; F4 côté DEV : échelle de la grande porte sur le côté, les solides des monuments viendront du générateur de l'ANIMATEUR (Hub.layoutBuilding les pose déjà). tests/Rooftop.spec (duel entier sur un toit à origine+10) ; Harness : boîtes et Blockcast, marche à plat.
- outcome: PARTIAL (TECHNICAL)

## QA-001 — Validation Studio — artefact courant, roster réel et manette

- status: IN_PROGRESS
- priority: P0
- dependencies: QA-002, QA-003
- subsystem: qa
- character: ALL
- summary: Validation Studio du build courant, roster réel et contrôles. (04/11, DEC-033) Lot B0 : v35 rejouée en six scènes, PC / manette / téléphone émulé, effets ON / OFF, tableau de preuves et dix pires défauts ; clôture B0 = tableau rempli et défauts classés. Sortie B1 (DEC-034) : les six scènes rejouées sur le même build que B0, effets allumés et éteints, PC / manette / téléphone émulé, comparées à la baseline B0 ; puis l'utilisateur et des débutants non briefés.
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Commit/hash exacts ; vraie sélection et inputs ; neutral, chaîne, routes, outils, jutsu, défense, relance, air/mur, éveil, KO, reset/rematch. Étendre la couverture au roster courant (ancienne matrice 4×4 historique). Par nouveau fighter au moins un duel IA ; couverture diversifiée des familles puis matchups à risque ; manette réelle et acceptation humaine distinctes.
- evidence: 05/11 (B1, v37 test) : première minute jouée dans Studio (Sasuke contre Gaara, quatre consignes, Chidori lâché, duel facile, résultat, roster complet), caméra au mur et intro de manche rejouées, IA facile mesurée ; détails CURRENT_STATE. 04/11 (B0, DEC-033) : ND-Test-v35 (serveur d76a48b0…) rejoué dans Studio, six scènes, clavier / manette / iPhone émulé ; tableau et dix défauts dans le doc projet `b0-passage-studio-v35-2026-11-04` (IA trop forte pour un débutant, caméra au bord de l'arène, recul hors cadre, adversaire hors écran, HUD tactile superposé et titre caché — ces deux-là corrigés —, Rasengan peu lisible, pas d'interrupteur d'effets). Restent : testeurs débutants, vrai téléphone, défi en ligne à deux comptes. 18/10 : Studio exact bc7faa3 ouvert et MCP connecté (fingerprint fdba31ab…f09194) ; vérifications natives ciblées dans [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md), aucune nouvelle validation exhaustive20. Préparation M4/M7 sous QA-004 ; conserver limites hardware/feel.
- outcome: PENDING

## QA-002 — Contrats headless existants

- status: DONE
- priority: P0
- dependencies: DOC-001
- subsystem: qa
- character: ALL
- summary: Contrats headless existants
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: 27 suites actuelles passent sur sources exactes ; contrats roster exact20, trois hits réels, effet de contact et éveil comportemental explicites. Préserver tests des vingt neutral/whiff/block/buffer.
- evidence: 18/10 Codex41364ed : 28 suites/503 cas PASS Lune0.10.5/Luau0.743 ; Convergence9cas dont trois régressions M1 ajoutées par Claude, gates roster préservées. [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). Les sondes edge ciblées trouvent encore des contrats non couverts ; PASS technique ne vaut pas feel.
- outcome: VERIFIED_TECHNICAL

## QA-003 — Builds normal/debug/QA isolés

- status: DONE
- priority: P0
- dependencies: DOC-001
- subsystem: qa
- character: ALL
- summary: Builds normal/debug/QA isolés
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Trois builds sourceEquality PASS, 4 tests isolation ; normal sans QA/Lab
- evidence: build.py + test_build_isolation.py : PASS
- outcome: VERIFIED_TECHNICAL

## QA-004 — Reproduire séquences anormales et cycle de match

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: qa
- character: ALL
- summary: Reproduire séquences anormales et cycle de match
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Jumpattack/attackjump/launcher-chase/airslam/walldash/teleport/mash/hitstun/cancel/landing ; mort reset rematch sans fuite
- evidence: 18/10 bc7faa3 : anciens P1 corrigés par91d14f7 et tests Convergence PASS. Nouveaux défauts : marionnette consommée par proxy, poison sur block, mineRange26 posée à100, téléport suit cible hors portée pendant channel ; [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). M1/M2 ci-dessous, pas réouverture aveugle des anciens bugs.
- outcome: PENDING


### Préparation incrémentale du 18/10 — petits commits Claude

**Mise à jour DEC-026 :** corrections de combat en cours à poursuivre, sans interruption par la mission de design. M1 est corrigé en source par41364ed, avec trois tests ciblés ; sa gate native reste ouverte. M2–M3 restent les défauts ciblés ; M4–M7 sont des gates de convergence du runtime existant et ne clôturent pas la nouvelle V1 corporelle ni la migration de roster. Avant d’ouvrir une grosse passe identité, prendre les bibles et leur sous-lot ciblé. Ne pas appliquer les premières fiches20 ni l’ancien concept Bee sans armes/Kimimaro lame permanente.

Ordre courant : validation native M1 livré, puis M2→M7 ; base source41364ed, preuves natives bc7faa3 ; recontrôler HEAD et les deltas avant action. Le bloc déjà en cours reste prioritaire sauf défaut bloquant ci-dessous. Preuves datées : [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). Pas de travaux parallèles ni nouveaux kits. Chaque mission se clôt par tests pertinents → build final → scénarios Studio → commit et preuve exacte. Les limites de tests natifs/humains restent explicites.

**M1 — Marionnette persistante et garde honnête** — LIVRÉ (`41364ed`), S1–S5 PASS natifs (DevGateCheck) + vraie touche S1. **M2** `e0b9e6d` (S6/S8/S10 natifs, S7/S9 headless) ; **M3** `ba39455` (S11/S12 natifs) ; **M4** `5bb52fd` (baseline, S15–S17 natifs) ; **M5** `0f09fbc` (S18/S20 natifs) ; **M6 lot 1** `0485027` (S22 vraies touches) — détails CURRENT_STATE. **M7** `7ebcb6a` : livraison de la sonde, clôture À REVALIDER après audit Codex aeff49a ([F1–F3 et missions](../archive/audits/2026-10-18-5bb52fd-aeff49a/AUDIT.md)) : assertions M7/négatifs, assert S20, rebuild QA puis rejeu. Résultat déclaré par Claude : 20/20 PASS natif ([rapport](../archive/reports/convergence4/M7_GATE.md)) ; restent vraies touches pour tous, manette, ressenti humain. Ne pas réimplémenter. (QA-004, ARC-002). Deux corrections : (1) après une route proxy/son interruption, restituer le mode/contrôle d'un corps persistant au lieu de le convertir en corps spent consommable ; (2) ne pas appliquer le poison du jab autonome à une garde réussie. Points d'entrée : Bodies.bind/carry/hitFrom et Wave3Kit.strike/controller. Préserver le contrat de retour existant de hitFrom et les clones éphémères Naruto ; donnée/contrat neutre plutôt que nom de fighter dans le cœur. Ajouter régressions ciblées qui reproduisent les deux logs actuels.

Scénarios Studio (5) : **S1** invoquer Sasori, L1 confirmé→RMB/PuppetBlade puis attendre2s : même marionnette encore contrôlée et active ; **S2** L1→L2→avant+Light/PuppetRise puis attendre2s : corps conservé, launcher/poursuite restent possibles ; **S3** interrompre Sasori pendant route : aucun corps zombie, contrat persistant restauré si corps non détruit ; **S4** adversaire face à la marionnette, garde tenue avant jab : block/chip autorisé, zéro poison nouveau ; retirer garde, jab suivant = poison ; **S5** Naruto route portée + destruction de marionnette par ennemi + KO/reset : les clones consommables disparaissent comme avant, la marionnette détruite ne ressuscite pas, aucun résidu de round.

Commit attendu : fix lifecycle/guard des corps porteurs, pas nouvelle identité Sasori.

**M2 — Bornes d'engagement jusqu'au release** (QA-004, ARC-002). Deux corrections : (1) valider l'implantation Aim des zones/charges selon Range côté serveur ; ne pas borner une zone Self par la distance de l'adversaire ; (2) si cible sort de portée/LOS pendant channel d'un téléport, ne pas la suivre hors borne. Réutiliser le check générique, définir politique release/refund/cooldown explicitement sans la confondre avec un refus initial gratuit. Points : Families.Zone/Teleport, pipeline technique de Combat ; pas trois correctifs nominaux.

Studio (5) : **S6** ClayMine à25 acceptée, à100 refusée (ou clamp explicite conforme à la politique), aucun hazard à100 ; **S7** ciblage derrière mur/hauteur et bornes terrain : pas d'implantation impossible ; **S8** SilentKilling accepté à20 puis cible dash hors32+slack pendant channel : aucune traversée de105studs ; **S9** cible quitte la ligne de vue pendant channel : issue et coût annoncés conformes, pas de blink à travers mur ; **S10** téléport dans la portée, FlickerOut à longue distance et HiddenMist Self : toujours utilisables, refus initial sans dépense. Tester avec4 anciennes familles concernées avant de clore.

**M3 — Une brume, un contrat perceptible** (CHR-CORE-001, COM-005). Conserver transparence et perte de facing/rush déjà livrées. Appliquer l'état shrouded partagé aux aides qui prétendent perdre la cible : caméra effective et snap des outils/projectiles. Préserver le choix de lock du joueur à la sortie, ne pas forcer une préférence persistante ni masquer les vrais inputs manuels. Vérifier que l'IA ne reçoit pas une exemption silencieuse. Points : Camera, Input/Main, Families.releaseAim/Combat.stepThrow, spec.AI seulement si nécessaire ; aucune réécriture de caméra.

Studio (4) : **S11** victime lock-on entre dans brume, Zabuza se déplace latéralement : caméra/visée ne révèlent pas sa position exacte ; **S12** attaque manuelle et tir hors aide restent possibles, Zabuza voit/agit normalement dans sa propre brume ; **S13** sortir puis réentrer : aides et transparence reviennent selon préférence, pas de lame fantôme/cleaver doublé ; **S14** même cas à sièges inversés et IA : mêmes règles. Si le design garde volontairement une aide, documenter honnêtement le contrat au lieu de promettre « no lock ».

**M4 — Mesure de convergence fiable, sans retuning** (QA-001, BAL-001). Corriger le prélèvement push de roster_grid (avant contact, pas après la fin de la réaction), tracer les casts distincts par événements/counters plutôt que cooldowns de fin ; enregistrer entrée/refus pour conversions. Instrumentation locale seulement, aucun changement d'équilibre. Conserver le débit/outil existant.

Studio (3) : **S15** Light3 puis heavy sur une cible à HP produit : distance/temps entre contact et fin de réaction comparés à la grille ; **S16** launcher→E→Air1→retour au sol en une séquence sans refill/replacement, vérifier que chaque requête est acceptée ; **S17** un duel où deux jutsus connus sont utilisés : compteur distinct=2 même après cooldowns/reset. Produire baseline native avant M6 ; aucun objectif de dégâts/durée inventé à partir de ces seeds.

**M5 — Rendre les états tactiques lisibles** (SYS-003, COM-003). Afficher les états existants de charges (posé/armé/consommé/expiré) et Absorb (fenêtre ouverte/objet absorbé/fermée) depuis le snapshot serveur. Réutiliser FamilyFX/FX.layers et feedback ; pas de nouvelle barre de ressource, pas de refonte HUD. Champs réseau minimaux et lifecycle propre.

Studio (4) : **S18** mine vue avant/après0.6s : état change quand le serveur l'arme, trigger/détonation consomment une seule fois ; **S19** Katsu puis expiration/KO/reset : aucun leurre ou glow résiduel ; **S20** Nagato active Absorb2.5s, reçoit jutsu puis melee : projectile absorbé et récompense visibles, melee reste dangereux ; **S21** projectile après fermeture : il touche normalement, la fermeture se lit sans F8. Ne pas augmenter les flashes/particules au point de cacher les corps.

**M6 — Contact et poids, par petits lots de familles** (COM-002/003/005). Ce commit : armes/attaques portées uniquement (Zabuza cleaver + jab/route de corps), en réutilisant poses, Motion.borrow/AttackProfile et réactions. Si une pose manque, l'ajouter au point d'extension existant ; conserver timings/dégâts sauf défaut mesuré. Paumes/os et taijutsu/mobilité sont hors de ce commit ; ouvrir un petit lot suivant seulement sur les défauts qui restent après comparaison. Grille M4 avant/après, aucun nouveau moteur.

Studio (3 par lot) : **S22** trois légers+lourd à vitesse normale : anticipation lisible, source réelle du hit, contact et recovery cohérents ; **S23** même séquence sur garde/whiff/substitution : pas de contact fantôme et punition possible ; **S24** conversion sol→air et changement de côté près du mur : corps/arme/caméra restent lisibles. Comparer avant/après et vérifier un ancien consommateur par famille (Gale pour cleaver emprunté, Legion pour corps).

**M7 — Gate du bloc combat, vingt et continuité** (QA-001/005, CHR-EXT-002, AI-001/BAL-001). Commit de preuves/limites final : vraie sélection des20, au moins une séquence continue par fighter (neutral→chaîne→route→air/outils/jutsu→défense→KO/reset), état spécial utilisé et contré, matchups à risque réciproques (puppet/garde, brume/visée, charges/ruée, absorption/projectiles ; anciens clones/vent). Source/hash exacts, manette physique distincte si disponible, résultats humains non inférés des suites. Ne corriger que les régressions de sortie ciblées dans des commits séparés ; rapport/synchronisation avant autre gros bloc DEC-021.

## QA-006 — Batterie native de la place QA remise au niveau du jeu

- status: OPEN
- priority: P2
- dependencies: QA-003
- subsystem: qa
- character: ALL
- summary: `Server/NativeQA` (lancée au Play de ND-QA) date du prototype à quatre persos du 10/10 (Velmora, clips Bangla, appariements 4×4) ; 16 de ses 37 cas échouent sur le jeu actuel. La réécrire sur les contrats actuels (ou retirer les cas devenus sans objet, raison écrite) pour qu'un échec y signale à nouveau une régression
- sources: [CURRENT_STATE 07/11](CURRENT_STATE.md); [RUNBOOK § 2](../tools/RUNBOOK_4_DISCUSSIONS.md)
- validation: ND-QA au Play : chaque cas PASS ou retiré avec sa raison ; un bug volontaire fait tomber le cas qui le couvre
- evidence: 07/11 : ND-QA `0e579bf` (après intégration Sharingan) 21 PASS / 16 FAIL ; la même place construite à `2a314ff` (avant) 21 PASS / 16 FAIL, mêmes cas (mur, feinte, fenêtre active, Feu/Vent, quatre appariements, canaux, garde, Read ×2, ancre, IA, manette « Grab », contacts, slam, dépendances Bangla). Dernier résultat connu avant : 29 PASS / 3 FAIL le 10/10
- outcome: PENDING

## QA-005 — Contrôles natifs Mac/PC/manette puis périmètre mobile

- status: OPEN
- priority: P1
- dependencies: QA-001
- subsystem: qa
- character: CORE4
- summary: Contrôles natifs Mac/PC/manette puis périmètre mobile
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Chaque action accessible sans conflit, lock/camera confortable ; plateformes testées explicites
- evidence: 05/11 (v39, `4b597d1`, lot « touches PC et manette » de B1) : substitution = ○ / Q pendant le coup (0,35 s, avant 0,12 s ; 13 appuis observés dans sa partie), « HIT • ○ TO ESCAPE » ; R1 + L1 = ultime seul ; signes L2 + R1 + □△○× ; L2 / Z tenu montre les coups de chakra ; rangée des jutsu avec « R1 + » ; textes nettoyés. Input.spec 23 PASS ; vu dans Studio à l'entrée simulée ; essai manette de l'utilisateur demandé. Mapping centralisé Controls ; correctif clavier/PS5 `2de7b03`/`5db5199` + Input.spec 14 PASS (TECHNICAL) ; NATIVE_STUDIO et manette réelle PENDING ; ergonomie humaine non validée 2026-10-16 soir : double tap à 0,1 s par le vrai remote `Action` (anti-triche inclus) : Light1 seul avant, Light1 > Light2 après (`ac31aa2`, probe `double_tap.luau`). Manette matérielle toujours non testée 2026-10-16 soir : contrôles clavier/souris joués par les outils `user_keyboard_input` / `user_mouse_input` de Studio (vraies entrées jusqu’au remote) : W + trois clics = Launcher 4/4 après correction de deux défauts (marche qui contournait l’adversaire, route perdue pour une pression tardive, `3865d87`)
- outcome: PENDING

## MOV-001 — Course huit directions et conscience partielle de la cible

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: movement
- character: CORE4
- summary: Course huit directions et conscience partielle de la cible
- sources: [LOCOMOTION](../archive/movement/LOCOMOTION.md); [CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX](../archive/missions/CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Avant/arrière/strafe/diagonale/orbite/sprint/poursuite/reentrée ; tête/torse visent sans obliger hanches à glisser ; comparaison native avant/après
- evidence: Animation/renderer/IK existent, aucune acceptation native actuelle
- outcome: PENDING
- acceptance: Huit directions, diagonales/orbite et retournements ; tête/torse suivent partiellement la cible sans glisser les jambes ; comparer libre et lock-on en Studio.

## MOV-002 — Appuis, cadence et transfert de poids crédibles

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: movement
- character: CORE4
- summary: Appuis, cadence et transfert de poids crédibles
- sources: [LOCOMOTION](../archive/movement/LOCOMOTION.md); [CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX](../archive/missions/CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Longueur/fréquence du pas liées vitesse, bonne jambe pousse, pied pose stable, centre de gravité, dash impulsé ; comparaison native avant/après
- evidence: 12/11 (M1 glissades de l'[audit feel](../reports/feel-audit-2026-11-07/AUDIT.md)) : le reste de course en fin de coup ne retombait jamais (la marche redemandait sa vitesse à chaque image : Sasuke à 18 studs/s pour un plafond de 14), il retombe maintenant en ~0,1 s ; la marche de fin de coup et la garde qui recule suivent la vitesse des pas que l'ANIMATEUR inscrit dans `Shared/StepSpeeds` (anciennes vitesses tant que rien n'est inscrit) ; test `StepSpeeds`. Studio PENDING. Animation/renderer/IK existent ; 2026-10-14 cadence de foulée plafonnée à 3,8 (au lieu de 3,1) au-delà de la vitesse de course pour que le sprint se lise aussi par les jambes. 2026-10-16 NATIVE_STUDIO ([audit visuel](../archive/reports/convergence/VISUAL_AUDIT.md)) : trajectoire de jambe de course refaite (talon qui remonte, genou qui passe haut, pied posé devant la hanche), bras normalisés par la foulée, appui de sprint ≥ 85 ms ; pied qui « saute » par rapport au corps en sprint 11,7 % → 4,8 % des images, course inchangée 0,1 %. TECHNICAL PASS (Animation 10). HUMAN_VISUAL PENDING
- outcome: PENDING
- acceptance: Pied d’appui, poussée, cadence/amplitude liées à vitesse, hanches et poids ; sprint nettement distinct de course par corps/accélération/caméra bornée, pas WalkSpeed/FOV seuls.
- evidence_addendum: 14/11 (branche `claude/pieds-arret-a9`, FILM10 A9 « immobile ») : un corps debout qui suit un adversaire qui tourne autour, qu'on écarte ou qui dérive faisait glisser ses pieds au début et à la fin de chaque pas (ressort sous une levée 4u(1-u)). Les pieds debout, ceux d'un cycle lent et ceux d'un pivot font maintenant un pas minuté (`authoredFeet`, `Motion.STEP_LEAD`) : levé avant de partir, au-dessus de sa place avant de se poser, posé droit. Mesuré sans écran (distance des pieds le long du sol, cinq situations debout de 10 s) : Gaara 7,3 → 2,2 studs, Minato 5,7 → 1,0, Lee 5,4 → 0,7, Sasuke 5,5 → 1,0 ; en marche, course, pas latéral et arrêts : 23,7 → 22,0 / 26,0 → 16,9 / 13,6 → 7,7 / 16,9 → 9,4. Coups, réactions, bond en arrière et corps emporté à plus de 16 studs/s gardent le ressort. Suite `Film10Feet` 4 PASS (échoue sans la correction). Studio : à voir.

- evidence_addendum: 18/10 passe utilisateur R15 commun, base b445df5 : alternance corporelle en strafe et reset des appuis corrigés, sortie de course sans saut du pied, roulis latéral réduit. [Rapport et preuves](../archive/reports/r15-common-2026-10-18/REPORT.md). Trois tests nouveaux, trois builds/28 suites PASS ; sondes natives ciblées et parcours clavier/souris partiel. Pas de clôture globale MOV-001..005 ni de feel humain.

## MOV-003 — Vraie course latérale et changement de direction

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: movement
- character: CORE4
- summary: Vraie course latérale et changement de direction
- sources: [LOCOMOTION](../archive/movement/LOCOMOTION.md); [CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX](../archive/missions/CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Observer chaque direction et retournement, sans moonwalk/pivot mécanique ni glissade latérale ; comparaison native avant/après
- evidence: Animation/renderer/IK existent, aucune acceptation native actuelle
- outcome: PENDING

## MOV-004 — Continuité biomécanique des actions

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: movement
- character: CORE4
- summary: Continuité biomécanique des actions
- sources: [LOCOMOTION](../archive/movement/LOCOMOTION.md); [CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX](../archive/missions/CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Pied→hanche→torse→épaule→membre, anticipation/contact/followthrough/recovery ; aucun cut/run→attaque→run ; comparaison native avant/après
- evidence: 12/11 (M5 de l'[audit feel](../reports/feel-audit-2026-11-07/AUDIT.md), demande de l'ANIMATEUR avant les arrivées) : les jutsu de déplacement (Lightning Strike, Lightning Cut, Dynamic Entry, Dieu du tonnerre volant, pas de chakra) et les dashes signature disent d'où, où, quand ils partent et arrivent (`Combat:travelStart`, état `travel`, impacts « travel ») ; test `Travel`. Animation/renderer/IK existent, aucune acceptation native actuelle 2026-10-16 : outil de chronophotographie Studio (poses de 6–9 instants côte à côte, distances par image) ; premier usage sur la chaîne de Minato ([rapport](../archive/reports/convergence/CONTACT_AND_REACTIONS.md)) 2026-10-16 : poursuite en bond vertical après un lanceur, clips recalés sur le temps serveur, entrée des coups enchaînés adoucie et coups tournants bras serrés (pire saut de main par chaîne : Sasuke 3,1→1,8, Minato 2,9→2,1 studs/image) ; familles de mouvement pour les nouveaux combattants 2026-10-16 soir : poses d’identité (glissade du Read, retrait du Mirage, contres glissés, posture tenketsu, Curse Mark, freinage de fin de dash, arrivée aérienne Yellow Flash) ; attaques aériennes martelées qui faisaient planer au ras du sol corrigées (`885fdbc`, Regression.spec)
- outcome: PENDING
- evidence_addendum: 25/10 Combat Convergence (rapport d'étape [combat-convergence-2026-10-25](../reports/combat-convergence-2026-10-25/REPORT.md)) : réactions par zone et knockback projeté vus en planches ; réaction tenue entre deux coups, corps projetés posés au sol, écart à longueur de bras (0 frame sous 2 studs en combat IA), whiff qui emporte le corps — mesurés en Studio côté serveur, pas encore vus à l'écran. Audit des pieds non concluant.

## MOV-005 — Transitions air, landing et mur cohérentes

- status: IN_PROGRESS
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: movement
- character: CORE4
- summary: Transitions air, landing et mur cohérentes
- sources: [LOCOMOTION](../archive/movement/LOCOMOTION.md); [CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX](../archive/missions/CLAUDE_MOVEMENT_SYSTEM_FINAL_FIX.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Impulsion, ascension/apogée/chute, appui mur, rebond, poursuite, récupération et corps lisibles sans snap ; comparaison native avant/après
- evidence: 2026-10-16 NATIVE_STUDIO (debug, mesuré) : saut debout 19,6 studs/0,53 s → 16,4/0,94 s ; saut en course vitesse à l’atterrissage 36→14 avant, 36→19 après ; saut sprint 69→20 avant, 69→50 après. TECHNICAL PASS (Regression). Silhouette ([audit visuel](../archive/reports/convergence/VISUAL_AUDIT.md)) : bond en ciseaux dès la vitesse de course (avant : seulement au-delà de ~30 studs/s), sauts latéral et arrière lisibles, réception en course sans arrêt-accroupi (le bassin absorbe, la foulée continue). Anticipation encore absente. HUMAN_VISUAL PENDING
- outcome: PENDING
- update: 18/10 Codex, autorisation utilisateur ponctuelle : réceptions isolées/relâchées et mouvement mural lié à la vitesse dessinée livrés ; deux modules client, 511cas PASS par variante et trois nouveaux tests ciblés. Rejeu natif sur Debug final, clavier/souris et mur. [Preuves et limites](../archive/reports/r15-2026-10-18/REPORT.md). Pas clôture de toute la locomotion ni des vingt identités ; préserver les hooks Wave4 du brouillon Claude.
- acceptance: Saut neutre/avec élan/sprint, air control et momentum conservés, approche mur/rebond/mantle/detach, réception faible/grande hauteur et reprise sans pause ; comparer avant/après natif.
- evidence_addendum: 25/10 Movement Overhaul passes 1–4 : NATIVE_STUDIO mesuré (route §20 continue, 4 fighters ; murs course/montée, wall-jump tangentiel 62→54, Light aérien sans gel 62→57, réceptions sans arrêt). [Rapport](../reports/movement-overhaul-2026-10-25/REPORT.md). HUMAN_VISUAL/FEEL PENDING ; pas de clôture.
- evidence_addendum_19_12_auvents: 19/12 CM (NATIVE_STUDIO, prises UP_1 à UP_6, INBOX-CM-LOOKUP2) : dans BackAlley et Courtyard, l'auvent du rez-de-chaussée des maisons (machiya.Solid2, y 8,5 à 9,8, 4 studs de saillie) arrêtait la montée à la tête, et le corps retombait ; la façade Hyūga, sans auvent, marchait. DEV, TECHNICAL (WallCombat.spec 17 PASS) : un surplomb au-dessus d'un corps qui monte est contourné. Le corps sort sous son bord, monte, puis rentre dessus (`Motor.overhang`, `Motor.startLedge`, `Motor.stepLedge`), sans jamais le traverser. Sur le dessus, le stick toujours vers la maison, il repart sur la façade ; stick lâché, il y reste debout. Pas de contournement au-delà de 7 studs de profondeur (un porche) : la chute, comme avant. Pas encore vu dans Studio. Pas encore de clip à lui (il garde la pose en l'air) : à voir avec l'ANIMATEUR.
- evidence_addendum_19_12_lookup3: 19/12 CM (NATIVE_STUDIO, UP_7 à UP_11, INBOX-CM-LOOKUP3) : après un échange de coups, la course sur le mur ne repartait plus. DEV (TECHNICAL, reproduit hors de Studio) : touché, le corps faisait face à Lee, dos au mur, et la règle B1 refusait la course pendant qu'il se retournait. Un joueur qui sprinte droit dans un mur y monte désormais quel que soit son regard (`Motor.wallRefusal`) ; un pas ne traverse plus un mur où le corps est un peu enfoncé (`Motor.sweep`). WallCombat.spec 19 PASS, SceneFilm.spec 13 PASS. Pas encore vu dans Studio.
- evidence_addendum_20_12_studio: 20/12 DEV dans Studio (NATIVE_STUDIO, @79543324) : le passage de l'auvent de BackAlley marche (sous le bord, dessus, puis la façade). En haut d'une façade, le corps était renvoyé dans la rue (28 studs de chute) : `Motor.overTop` le pose sur le toit, vérifié à chaud ; WallCombat.spec 20 PASS. Un corps de duel à qui l'on retire une pièce passait au joueur : `World.keepServerOwned` écoute aussi les retraits.

## MOV-006 — Évaluer prediction si preuves de latence la justifient

- status: OPEN
- priority: P2
- dependencies: NET-001
- subsystem: network
- character: ALL
- summary: Évaluer prediction si preuves de latence la justifient
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Mesure avant/après réseau réelle, autorité/hit validation conservées ; activation après décision PvP
- evidence: 2026-10-16 DEC-012 : prédiction « là où c’est approprié » demandée par la mission ; à décider après mesures 0 / ~60 / ~100–120 ms et gigue sur le PvP réel (NET-001)
- outcome: PENDING

## COM-001 — Grammaire directionnelle et routes techniques existantes

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: combat
- character: CORE4
- summary: Grammaire directionnelle et routes techniques existantes
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Branches ground/air/launcher/chase/slam/throw/side swap/wall bornées
- evidence: Branches/Sequences/Sasuke/Preparation PASS 2026-10-16 soir (CCC2) : modèle de combo à coups confirmés et mémoire directionnelle fusionné (`c4f0466`) ; NATIVE_STUDIO : coup dans le vide puis pression = Light1, L, L, vers relâché + L = Launcher, côté + L = AngleStep (`tools/studio/probes/staged_moment.luau`)
- outcome: VERIFIED_TECHNICAL

## COM-002 — Taijutsu riche et expressif

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: Taijutsu riche et expressif
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Jab/cross/hook/uppercut/elbow/knee/kicks/sweep/spin/projection, formes adaptées au jeune personnage ; pas ajouter un bouton par brique ; preuve native
- evidence: Mécanismes Combat/Brawler/MoveGraphs partiels ; qualité et variété restent ouvertes
- outcome: PENDING
- acceptance: Boucle distance → lecture/feinte/outil → défense/angle → contact → route → décision du défenseur → conversion air/mur → retour neutral ; observer 60–90 s de jeu continu.

## COM-003 — Synchroniser corps, contact, cible et réaction

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: Synchroniser corps, contact, cible et réaction
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md) ; [DEC-026 / bibles V1](DECISIONS.md#dec-026--roster-cible-et-character-v1-combat-bibles) ; [A–E et bibles](../characters/ROSTER_20.md)
- validation: Moment d’impact coïncide visuellement avec hitbox/réaction ; zone touchée cohérente ; VFX ne masque pas défaut ; preuve native
- evidence: 12/11 (fin de l'[audit feel](../reports/feel-audit-2026-11-07/AUDIT.md), part DEV) : M2, deux corps debout jamais à moins de 2,5 studs (au lieu d'être écartés de 0,35 stud par image) et un corps debout poussé hors d'un corps couché (sa longueur, 2,8 studs de chaque côté) sans faire glisser celui qui est au sol ; M3, la victime d'un ultime tourne à 900°/s au lieu de 180° en une image, les variantes de dos et de côté de Launched, Knockback et de la saisie sont jouées dès que l'ANIMATEUR les livre (`Shared/ReactionSides`) ; tests `Spacing` et `ReactionSides` (échouent sans la correction). Studio PENDING. 07/11 (mission game feel, [audit Studio](../reports/feel-audit-2026-11-07/AUDIT.md)) : coups qui touchent de côté en caméra libre (12/min, jusqu'à 86°), victimes retournées d'un coup (176-179°), glissades 28-38/min (récupération 14-20 studs/s, garde jusqu'à 33), corps imbriqués (Sasuke dans Naruto à terre). Lot 1 (`45cffb8`) : engagé, virage fini dans la mise en garde, contact ±60° (au lieu de ±87°), saisie ramenée en 0,2 s ; Light1 de Minato 23°→4° à la sortie (NATIVE_STUDIO, IA aux deux places), Engagement.spec 5 tests. Restent glissades, imbrication, réactions de dos (ANIMATEUR). Mécanismes Combat/Brawler/MoveGraphs partiels ; 2026-10-16 : le recul redémarre à chaque nouveau contact même si le type de réaction se répète (Light1→Light2, Air1→Air2) et le début de frappe part en snapshot urgent (plus d’impact qui précède l’animation). Constat non corrigé : un coup qui ne pose que Stunned (kunai, shuriken, hazard) n’a pas de pose de recul. TECHNICAL compile + suites PASS ; NATIVE_STUDIO et HUMAN_VISUAL PENDING 2026-10-16 NATIVE_STUDIO ([contact et réactions](../archive/reports/convergence/CONTACT_AND_REACTIONS.md), chronophotographie) : les corps se chevauchaient pendant les chaînes (avancée stoppée à 2,6 studs, recul d’un coup léger ~0,5 stud ; têtes à 1,4) → distance de contact par frappe (3,6 poings, 4,0 pieds), boîte de touche des coups légers alignée, recul léger ~0,9 stud ; même scénario : bassins 3,0 → 3,65, têtes 1,44 → 2,04, 3/3 coups touchés. Réactions debout lisibles (plancher de force, flexion/hanches/tête). TECHNICAL PASS (Regression 25). HUMAN_VISUAL PENDING 14/11 (QA du CM sur 6 combats IA contre IA, planches D1 à D7) : D1, un coup en course ou lourd frais (`BanglaCombat.reaches`, liste `RUNNING`) ne touche que depuis la portée d'un corps (contact + `Config.Contact.Slack`), sauf portée dessinée (sable de Gaara, éventail de Temari : `AttackProfile` range/depth) ; un coup trop court d'un pas avance jusqu'au corps (`Brawler.lunge`, `Config.Contact.Lunge`) ; mesuré par `tests/QACombats.sim.luau` : coups touchant à plus d'un stud du corps 14 % → 8 % (reste : les coups de sable de Gaara, sans sable visible, à l'animateur ; ChidoriThrust, StepBackStrike). D4, chaque nouveau duel (paquet d'une nouvelle époque, quelle que soit sa phase) vide NinjaDuelFX et NinjaDuelBodies (`Presentation:impacts`). D5, l'IA facile avance en tournant dès le BEGIN au lieu d'attendre 2,5 s en garde. D6, un corps qui court ou porte un coup en course s'arrête au contact sans repousser l'autre (`Combat:separate`, `Combat.RUNNING`). D7, le recul part du coup vers le corps (plus vers l'attaquant), sauf les projections. D2 (Phoenix Flower) et D3 : le serveur est cohérent (la boule touche quand elle arrive à rayon + 1,2 du corps) ; à mesurer dans Studio. Suites complètes PASS (Naruto : le garde-fou des routes passe de 5 à 3, le compte varie de 3 à 8 selon les graines).
- evidence_addendum_1812: 18/12 nuit (DEV, D3 du CM / P2 du pilote) : après le K.O., le corps tombé reste un corps : le vainqueur sort de sa trajectoire puis de sa longueur (`Combat:separateFallen`) ; dans les huit ultimes, les deux corps restent à 1,7 stud au moins (`Config.Bodies.HoldFloor` ; Lion 1,0, Leaf 0,5, Legion 1,3 auparavant). TECHNICAL PASS (Spacing 6, échoue sans le changement) ; NATIVE_STUDIO PENDING.
- evidence_addendum_2612: 26/12 (DEV, NATIVE_STUDIO puis TECHNICAL ; trouvé avec ShapecastHitbox, `lab/outils-tiers/essais-dev/README.md`) : l'éclair et le son à l'endroit où le membre dessiné touche le corps dessiné (`Presentation.spotOf`), aucun coup joué deux fois (`twin`), les deux corps au bon endroit sur l'image du coup (`arrive`) : 180 coups sur 3 020 entendus trop court avant, 39 après, dont 35 des doubles de LEGION. `Arrive` 3, `GroundBlows` 8, `CombatFeel` 23. Studio de cette version PENDING.
- outcome: PENDING
- acceptance: Appui → hanche → torse → membre → impact → réaction → recovery ; pas de corps imbriqués, glissade ou root déplacé sous un corps figé ; observation en mouvement, pas particules masquantes.

## COM-004 — Conversions air/mur et branches libres

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: Conversions air/mur et branches libres
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Réaction→poursuite→conversion, drive/spike/side switch/wallpin/bounce/tech ; choisir poursuivre ou sortir ; whiff puni ; preuve native
- evidence: 2026-10-16 NATIVE_STUDIO : Motor.move intégré une seule fois quand le solveur Studio est actif (f895158) — rush scripté : sauts du corps 1,1 % jusqu’à 3–4 studs → 0,4 % ; Regression +1. Restent : à-coups de l’IA en l’air pendant ses techniques aériennes, rotations instantanées (AI.luau facing, lock au départ d’une frappe) — mesurés, non corrigés
- outcome: PENDING

## COM-005 — Transitions, cancels et décisions entre combos

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: Transitions, cancels et décisions entre combos
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Feinte/outil/esquive/angle/clash/counter/disengage ; fenêtres lisibles, pas autoroutes ni infinites ni recovery gratuite ; preuve native
- evidence: Mécanismes partiels ; 2026-10-16 : chainOpen/recoveryCancelAt ne fuient plus (f93d866). Mission 2026-10-16 : construire une vraie couche de neutral (approche, retraite, repositionnement latéral, feinte, sonde, outil, pression projectile, garde, parade, esquive, perfect dodge, contre, substitution, clash, reset) avec des phases et des échanges courts 2026-10-16 soir : réengagement unique (poursuite dans une fenêtre, dash chakra hors fenêtre) ; NATIVE_STUDIO : arrivée à 3,0 studs pour les quatre après correction du glissement post-arrivée (`6b98e28`, Regression.spec), probe `reengage.luau`
- outcome: PENDING
- acceptance: Premier hit confirmé ouvre la chaîne ; whiff/buffer ne consomme pas un pas ; double tap, intention directionnelle tardive/relâchée, rotation caméra, poursuite, cancel, substitution et garde brisée sans état fantôme.

## COM-006 — Grabs et micro-conflits physiques

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: Grabs et micro-conflits physiques
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Saisies courtes, poignet/pied retenu, projections directions/air/mur ; entrées et sorties lisibles, contre-jeu, pas cinéma 10 secondes ; preuve native
- evidence: Mécanismes Combat/Brawler/MoveGraphs partiels ; qualité et variété restent ouvertes
- outcome: PENDING

## COM-007 — États utilisables sans inventer un doublon d’enum

- status: PARTIAL
- priority: P1
- dependencies: QA-001, MOV-001
- subsystem: combat
- character: CORE4
- summary: États utilisables sans inventer un doublon d’enum
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Contact→état→transition→conversion ; vérifier offbalance/guardopen/weaponclash par comportements, existing GuardBreak/events/recovery avant nouveau state ; preuve native
- evidence: Mécanismes Combat/Brawler/MoveGraphs partiels ; qualité et variété restent ouvertes
- outcome: PENDING

## DEF-001 — Guard, parry, dodge, riposte techniques

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: defense
- character: CORE4
- summary: Guard, parry, dodge, riposte techniques
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Coûts/fenêtres/récupérations et décisions serveur bornés
- evidence: Rules/Combat/Phase4/Regression PASS ; 2026-10-16 audit : garde brisée et interruption gardent leur étourdissement complet (0,65 / 0,42 s) à travers la réaction de mêlée ; la touche de garde maintenue est relevée dès que le joueur est libre, sans nouvelle fenêtre de parade. Constats non corrigés : le gap anti-cheat Dodge (0,42 s) dépasse la fenêtre de wall tech (≈0,29 s) ; la fenêtre de perfect dodge d’Itachi éveillé ne peut dépasser les i-frames
- outcome: VERIFIED_TECHNICAL

## DEF-002 — Substitution à ressources et contre-jeu

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: defense
- character: CORE4
- summary: Substitution à ressources et contre-jeu
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Pas évasion gratuite infinie ; clarté fenêtre charge/chakra et sorties ; duel humain
- evidence: Coûts/recharge implémentés et testés ; contre-jeu humain en attente
- outcome: PENDING

## DEF-003 — Déviation/parade corporelle lisible

- status: PARTIAL
- priority: P1
- dependencies: QA-001, COM-003
- subsystem: defense
- character: CORE4
- summary: Déviation/parade corporelle lisible
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Arme ou membre agit visiblement ; récupération et riposte perceptibles
- evidence: Défense technique existe ; 2026-10-16 : une parade contre lame, flamme, hazard ou Rotation ne fait plus qu’annuler le coup (« deflect ») au lieu d’étourdir le lanceur à distance ; seul un coup de corps reste puni. TECHNICAL PASS (Regression) ; expressivité NATIVE_STUDIO et HUMAN_VISUAL PENDING
- outcome: PENDING

## DEF-004 — Clash de frappes technique

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: defense
- character: CORE4
- summary: Clash de frappes technique
- sources: [COMBAT_REQUIREMENTS](../archive/combat/COMBAT_REQUIREMENTS.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH](../archive/missions/CLAUDE_PHASE_4_GAMEFEEL_ARENA_DEPTH.md); [CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS](../archive/missions/CLAUDE_ARENA_SCALE_COMBO_FREEDOM_PASS.md)
- validation: Conflit produit recovery contrôlée et sort proprement
- evidence: Phase4/Systems/Preparation PASS ; pas collision universelle
- outcome: VERIFIED_TECHNICAL

## DEF-005 — Évaluer conflits projectile/outil généralisés

- status: OPEN
- priority: P2
- dependencies: QA-001, TOOL-001
- subsystem: tools
- character: CORE4
- summary: Évaluer conflits projectile/outil généralisés
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Prototype ciblé, règles angle/temps/chakra, contre-jeu, trajectoires ; éviter moteur générique préalable
- evidence: Geometry spécifique existe ; généralisation non démontrée
- outcome: PENDING

## TOOL-001 — Cycle technique des projectiles et maîtrise commune

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: tools
- character: CORE4
- summary: Cycle technique des projectiles et maîtrise commune
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Lancement mobile, déplacement/impact/expiration et nettoyages bornés
- evidence: Tools/Systems/Preparation PASS
- outcome: VERIFIED_TECHNICAL

## TOOL-002 — Outils physiquement persistants et interactions ciblées

- status: PARTIAL
- priority: P2
- dependencies: QA-001, TOOL-001
- subsystem: tools
- character: CORE4
- summary: Outils physiquement persistants et interactions ciblées
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Distinguer main/draw/grip/release/vol/planté/expiration ; recall/équipement si besoin prouvé ; FTG identité de marque intacte
- evidence: Minato body/surface/in-flight marks ; pas inventaire générique prouvé
- outcome: PENDING

## TOOL-003 — Fil puis DragonFlame technique

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: tools
- character: Sasuke
- summary: Fil puis DragonFlame technique
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: WireTrap/fire conversion contrôlée, cancel et cleanup sûrs
- evidence: Sasuke/Tools PASS
- outcome: VERIFIED_TECHNICAL

## TOOL-004 — Étudier smoke et explosive tags dédiés

- status: DEFERRED
- priority: P2
- dependencies: QA-001
- subsystem: tools
- character: CORE4
- summary: Étudier smoke et explosive tags dédiés
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md)
- validation: Activation après validation intérêt/inputs/contre-jeu ; smoke substitution ≠ outil ; explosion jutsu ≠ tag
- evidence: Absents ; concepts conditionnels, pas nouveaux systèmes immédiats
- outcome: PENDING

## TOOL-005 — Continuité outil ↔ corps à corps

- status: PARTIAL
- priority: P1
- dependencies: QA-001, COM-003
- subsystem: tools
- character: CORE4
- summary: Continuité outil ↔ corps à corps
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Draw/grip/release, throw pendant run/air/dodge, retour contact et conversion distincts par personnage
- evidence: Tools et routes existent ; 2026-10-16 : un lancer (outil ou kunai marqué) depuis la garde la baisse — plus de lancer en garde pleine ni de « fausse garde » ; la garde revient après le lancer si la touche est tenue. TECHNICAL PASS ; transitions corporelles NATIVE_STUDIO PENDING
- outcome: PENDING

## TOOL-006 — Prototype ciblé objet + chakra + déclencheur → résultat

- status: PARTIAL
- priority: P2
- dependencies: QA-001, SYS-001
- subsystem: chakra
- character: CORE4
- summary: Prototype ciblé objet + chakra + déclencheur → résultat
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Au moins interaction concrète lisible/contre-jeu avant abstraction ; infusion propriété/nature testée
- evidence: ChakraCombat/ChakraTuning intégrés ; 738b449 ajoute fil-objet, conduction métal et feedback des objets. Rapport convergence3/CHAKRA_PLAYER_LAYER : headless uniquement ; tailles, lisibilité, cadence et interactions réelles restent à vérifier dans Studio.
- outcome: PENDING

## ANIM-001 — Maîtrise de l'animation : étude, méthode et gate de compétence (parent)

- status: IN_PROGRESS
- priority: P0
- dependencies: EMB-001
- subsystem: animation
- character: Sasuke, Minato puis roster
- summary: apprendre le métier (mécanique du corps, timing/spacing, Graph Editor, IK/contacts) et le prouver sur le rig avant de produire à grande échelle
- sources: [DEC-028](DECISIONS.md#dec-028--animation-de-production-dans-blender-puis-maîtrise-réelle-du-métier) ; [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §1–4, §7–8, §16
- validation: six exercices (transfert d'appui ; accélération-sprint-freinage-virage ; impulsion-air-réception ; frappe engagée ; réaction directionnelle ; course-saut-attaque-raté-réception-course) lisibles sans VFX, avec pour chacun poids, initiation, retard, spacing le plus rapide, absorption, lisibilité
- evidence: méthode [ANIMATION_CRAFT](../research/ANIMATION_CRAFT.md) ; rig `tools/blender/nd_ctrl.py` + `nd_shot.py` ; six exercices répondus dans le [gate](../reports/animation-mastery-2026-10-27/GATE.md). Lisibilité sans VFX et verdict humain PENDING.
- outcome: PENDING

## ANIM-002 — Les coups naissent du déplacement (continuité moteur)

- status: IN_PROGRESS
- priority: P0
- dependencies: ANIM-001
- subsystem: animation, engine
- character: tous
- summary: transitions sans couture (la pose et la vitesse en cours sont héritées), frappes en mouvement qui gardent l'appui et l'élan, raté qui emporte le corps
- sources: [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §10, §15 ; retour utilisateur du 27/10 0 h 08
- validation: course→saut, course→attaque, saut→attaque, mur→attaque, attaque→mouvement, éjection→réception, launcher→poursuite, raté→récupération, FTG→action suivante : aucune pose remplacée d'un coup, vu en Studio aux vraies touches
- evidence: (07/11 nuit) [lot 2](../reports/anim-lot2-2026-11-07/RAPPORT.md) : courses/sprints/marches par perso avec bond ninja (clips seulement) ; glisse course ~15 % → ~5 %, sprint ~24 % → ~8 % (headless) ; Studio PENDING. (07/11) [audit + lot 1](../reports/anim-audit-2026-11-07/RAPPORT.md) : cadence des cycles réglée sur la foulée réelle, pied posé tenu au-delà de 1,8× ; glisse du pied en course 46 % → 10–14 % (`tests/Locomotion.spec.luau`) ; Studio à l'œil PENDING. `36be268` inertialisation des transitions, frappe en course sur les jambes de la course, pieds plantés verrouillés au sol ; deux tests qui échouent par mutation. Studio aux vraies touches ([gate](../reports/animation-mastery-2026-10-27/GATE.md)) : course→frappe sans couture, saut arrière→réception, Chidori formé→course→estoc, FTG→Rasengan. Mur→attaque, éjection→réception, launcher→poursuite non rejoués.
- outcome: PENDING

## ANIM-003 — Sasuke, premier terrain de preuve artistique

- status: IN_PROGRESS
- priority: P0
- dependencies: ANIM-001, ANIM-002
- subsystem: animation
- character: Sasuke
- summary: locomotion (départ, course ninja, freinage, virages, sauts, mur, chute, réception), taijutsu, lancers en mouvement, Katon (préparation→sceaux→inspiration→projection→suite), Chidori (formation, course, pilotage borné, saut, mur, plongée, touché, raté, sortie) (04/11, DEC-034 lot 3) Signature bêta : le Chidori, verticalité, lisible sans interface ni effets.
- sources: [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §11 ; références recherchées (§5)
- validation: séquence aux vraies touches avec VFX coupés puis activés ; amélioration visible par un humain
- evidence: `8e664a8` Sasuke réécrit pose par pose (`clips_lion2.py`, 60 i/s, rapport de flips). Studio : frappe en course, Chidori formé→course→estoc aux vraies touches, Phoenix Flower en duel IA, 0 erreur. VFX coupés/activés et verdict humain PENDING.
- outcome: PENDING

## ANIM-004 — Minato, un autre corps par la même méthode

- status: IN_PROGRESS
- priority: P0
- dependencies: ANIM-003
- subsystem: animation
- character: Minato
- summary: économie, appuis exacts, angles rapides, kunai en déplacement, FTG intention→disparition→arrivée cohérente→décision, Rasengan avec vraie mécanique (04/11, DEC-034 lot 3) Signature bêta : le Dieu du tonnerre volant (marque puis angle) ; Rasengan lisible, test avant / après VFX Studio.
- sources: [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §12
- validation: séquence aux vraies touches ; ne se lit pas comme un Sasuke plus rapide
- evidence: `8e664a8` Minato réécrit (`clips_flash2.py`, appuis sur la plante, foulée plus longue, FTG intention/départ/arrivée). Studio : FTG→Rasengan en course aux vraies touches, duel IA 25 s, 0 erreur. Reste : flip résiduel RightHip 122° à l'impact du Light3 ; verdict humain.
- outcome: PENDING

## ANIM-005 — Réactions et défense réévaluées, round réel Sasuke–Minato

- status: IN_PROGRESS
- priority: P1
- dependencies: ANIM-003, ANIM-004
- subsystem: animation
- character: Sasuke, Minato
- summary: garder ce qui se lit, refaire le reste (contact, direction, force, vitesse antérieure, appui, sol/air, monde) ; round libre de 60–90 s aux entrées normales
- sources: [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §13, §19–20
- validation: « je ne vois plus des états qui changent, je vois Sasuke combattre Minato » (verdict humain)
- evidence: `8b97f47` + pass 2 du 28/10 ([gate](../reports/animation-mastery-2026-10-27/GATE.md)) : réactions, garde, éjection, lancé, chute, relevé réécrits pose par pose (`clips_react2.py`, chaque côté authored, pieds plantés tenus sous la glissade) ; bug des marqueurs (contact à ~0,002 s) corrigé, le coup arrive sur la frame du serveur. Rounds réels 90 s (avant), 87 s VFX coupés, 75 s : sauts > 60°/frame 51 → 23. Mur→frappe, launcher→poursuite, réception après éjection vus. Verdict humain PENDING.
- outcome: PENDING

## ANIM-006 — Règle permanente : méthode d'animation pour les vingt fighters

- status: IN_PROGRESS
- priority: P1
- dependencies: ANIM-005
- subsystem: animation
- character: roster (ROSTER_20)
- summary: recherche personnage → apprentissage ciblé → poses fortes → mécanique → raffinement Blender → export → Studio → critique → correction, pour chaque fighter et technique. Exécuté partie par partie selon [DEC-030](DECISIONS.md#dec-030--autonomie-de-claude-et-feuille-de-route-par-parties-jusquà-la-bêta-en-ligne-2810) : Partie 0 état des lieux, puis un personnage terminé par partie (Sasuke, Itachi, Minato, Naruto, Kakashi, Gaara, Lee, Neji pour la bêta), chaque partie livrée en fichier Studio jouable
- sources: [mission](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) §6, §21
- validation: chaque fighter reconnaissable à son corps HUD masqué ; pas une famille d'animation recolorée
- evidence: —
- outcome: PENDING

## ANIM-007 — Jutsu et éveils : chaque technique se voit et a son corps

- status: IN_PROGRESS
- priority: P1
- dependencies: ANIM-006
- subsystem: animation, vfx
- character: les 8 de la bêta
- summary: chaque éveil a son aspect propre pendant tout l'état (pas seulement l'entrée) ; chaque jutsu a un corps (clip) et un effet lisibles, y compris en qualité graphique basse ; aucune technique sans animation
- sources: utilisateur 08/11 « passer aux animations visuelles des techniques jutsu, éveil ; il y a des techniques qui n'ont pas encore d'animation du tout » (consigné dans le [rapport lot 3](../reports/anim-lot3-2026-11-08/RAPPORT.md)) ; bible VFX du 06/11
- validation: Studio ND-DEV, qualité 10 puis 3, les 72 techniques et les 8 éveils revus à l'œil ; verdict du joueur
- evidence: (08/11) [lot 3](../reports/anim-lot3-2026-11-08/RAPPORT.md) : audit Studio des 72 techniques (corps et effets enregistrés) et des 8 éveils ; `Client/AwakenFX` (8 éveils refaits), queue de Naruto sans Neon ; `AwakenFX.spec` ; vu partiellement en Studio (Lee, Naruto), version finale non revue (ND-FILM occupait le Mac)
- outcome: PENDING

## EMB-001 — Ninja Embodiment — le joueur devient le ninja (parent)

- status: IN_PROGRESS
- priority: P0
- dependencies: EMB-002, EMB-003, SYS-001, SYS-002, EMB-004
- subsystem: combat
- character: ALL
- summary: Ninja Embodiment — le joueur devient le ninja (parent)
- sources: [DEC-027](DECISIONS.md#dec-027--ninja-embodiment--le-joueur-devient-le-ninja); [brief](../archive/requests/2026-10-25-ninja-embodiment-game-completion.md); [règle universelle](../archive/requests/2026-10-25-ninja-embodiment-universal-system-rule.md); [audit](../reports/ninja-embodiment-2026-10-25/AUDIT.md)
- validation: Sasuke, Minato, Kimimaro passent le test de liberté 3 min et le Boxer Test en Studio ; transfert prouvé sur Gaara, Haku/Itachi, Zabuza, Lee, Neji, Naruto ; autorité serveur, builds, online et plafonds de performance tenus.
- evidence: 25/10 audit Studio : victime verrouillée 22–49 % du temps, 68–93 % de frappes universelles, 0 usage de mur, chakra modificateur 0–8/45 s ; Boxer Test FAIL (Sasuke–Minato).
- outcome: PENDING

## EMB-002 — Résolveur d’action contextuel universel

- status: IN_PROGRESS
- priority: P0
- dependencies: QA-001
- subsystem: combat
- character: ALL
- summary: Résolveur d’action contextuel universel
- sources: [DEC-027](DECISIONS.md#dec-027--ninja-embodiment--le-joueur-devient-le-ninja); [brief](../archive/requests/2026-10-25-ninja-embodiment-game-completion.md); [règle universelle](../archive/requests/2026-10-25-ninja-embodiment-universal-system-rule.md); [audit](../reports/ninja-embodiment-2026-10-25/AUDIT.md)
- validation: La même entrée produit des frappes différentes selon vitesse, angle, support, altitude, montée/descente, forme/arme, posture adverse, monde ; déclaré en données par fighter ; la chaîne Light1→2→3 cesse d’être le squelette dominant (part mesurée en combat libre).
- evidence: 25/10 : Attack = compteur Light1→2→3 ; contexte limité à sprint>28, arrivée, mur, air, riposte. Lots 1 et 3 ([progression](../reports/ninja-embodiment-2026-10-25/PROGRESS.md)) : `Shared/ActionContext` (drop, wall, back, run, flank, close, reach) + `Server/Perception` (surface derrière lui/moi, la plus proche) ; le mur termine aussi une chaîne. Studio IA 45 s : frappes universelles 63–81 %, contextes 2–4/combat — les défauts run/reach restent DashAttack partagé ; déclarations par fighter à faire.
- outcome: PENDING

## EMB-003 — Agence du défenseur et verrous mérités

- status: IN_PROGRESS
- priority: P0
- dependencies: QA-001
- subsystem: defense
- character: ALL
- summary: Agence du défenseur et verrous mérités
- sources: [DEC-027](DECISIONS.md#dec-027--ninja-embodiment--le-joueur-devient-le-ninja); [brief](../archive/requests/2026-10-25-ninja-embodiment-game-completion.md); [règle universelle](../archive/requests/2026-10-25-ninja-embodiment-universal-system-rule.md); [audit](../reports/ninja-embodiment-2026-10-25/AUDIT.md)
- validation: Hitstun ordinaire court ; dérive aérienne hors vrai verrou ; tech sol/mur ; récupération dirigée ; whiff punissable ; verrous longs réservés aux états mérités (launcher, bind, garde brisée, piège, contre, mur, ressource). Temps verrouillé et verrous >1,2 s mesurés en combat libre.
- evidence: 25/10 : verrous de 2–4 s, victime sans choix hors substitution.
- outcome: PENDING

## EMB-004 — Monde réactif : matériaux, intégrité, mémoire du combat

- status: IN_PROGRESS
- priority: P1
- dependencies: SYS-002, ARENA-001
- subsystem: arena
- character: ALL
- summary: Monde réactif : matériaux, intégrité, mémoire du combat
- sources: [DEC-027](DECISIONS.md#dec-027--ninja-embodiment--le-joueur-devient-le-ninja); [brief](../archive/requests/2026-10-25-ninja-embodiment-game-completion.md); [règle universelle](../archive/requests/2026-10-25-ninja-embodiment-universal-system-rule.md); [audit](../reports/ninja-embodiment-2026-10-25/AUDIT.md)
- validation: Couche serveur matériau × type de contact × élément × palier d’énergie → fissure/casse/marque/encastrement ; objets cassables autorisés, traces bornées et répliquées ; aucune destruction par technique. L’arène raconte un combat de 3 min.
- evidence: 08/11 (outil F7, [constat 3](../reports/visuel-f7-2026-11-08/CONSTATS.md)) : un cratère posé à y = 33 sur le mur invisible du bord (`Courtyard.Boundary`) ; corrigé : `WorldReaction.scar` ne dessine plus de marque sur une pièce de transparence ≥ 0,95 (l'usure compte toujours : un arbre se fend et tombe) ; test `Embodiment` (échoue sans la correction). Studio PENDING. 25/10 : arène statique, wall splat seul contact. Lot 2 ([progression](../reports/ninja-embodiment-2026-10-25/PROGRESS.md#lot-2--reactive-world-emb-004)) : `Server/WorldReaction` — classe matériau × contact × élément × énergie → marque/usure/Cracked/Broken, corps, chutes, projectiles, frappes dans le vide et zones élémentaires branchés sans gestionnaire par technique ; arbres et rochers cassables, budgets 48/24/16. Studio : arbre fissuré puis traversé par un corps, rocher brisé par trois Boules de feu ; combats IA 40 s : 0–31 impacts mais l'IA n'amène jamais le combat vers le décor (perception/IA monde restent ouvertes).
- outcome: PENDING

## SYS-001 — Faire du chakra une décision contextuelle

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: chakra
- character: CORE4
- summary: Faire du chakra une décision contextuelle
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md) ; [Fiches20 / DEC-025](DECISIONS.md#dec-025--fiches-personnages-et-identité-perceptible) ; [index fiches](../characters/ROSTER_20.md) ; [DEC-026 / bibles V1](DECISIONS.md#dec-026--roster-cible-et-character-v1-combat-bibles) ; [A–E et bibles](../characters/ROSTER_20.md)
- validation: Coût, recharge, infusion, déclencheur, opportunité et contre-jeu mesurés ; éviter barre cosmétique
- evidence: 25/10 DEC-027 : devient le langage de chakra universel (mouvement, saut, mur, corps, défense, objet, élément, état soutenu, perception, construit), maîtrise par fighter ([audit](../reports/ninja-embodiment-2026-10-25/AUDIT.md)). 18/10 DEC-026 : chakra global final différé après V1corporelle ; ne pas différer pour autant os/mirage/sable/clones/forces élémentaires nécessaires aux gestes de base. Sept profils d’infusion spécifiques/treize Basic dans l’ancien roster courant ; aucun mapping ou runtime changé. Les bibles réservent tags/coûts/points de contact futurs sans système global nouveau.
- outcome: PENDING
- acceptance: Chakra + action existante ; changer un comportement (trajectoire, stabilité, garde, conduction, brûlure, persistance ou ancrage), pas seulement dégâts. Contrôler fil tenu/planté, courant puis Dragon Flame, rencontres de projectiles, lisibilité et nettoyage.

## SYS-002 — Interactions élémentaires/environnement ciblées

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: elements
- character: CORE4
- summary: Interactions élémentaires/environnement ciblées
- sources: [TOOLS_AND_CHAKRA](../archive/systems/TOOLS_AND_CHAKRA.md); [SYSTEM_INTERACTION_MATRIX](../archive/design_research/03_system_interactions/SYSTEM_INTERACTION_MATRIX.md); [CLAUDE_FINAL_PASS](../archive/missions/CLAUDE_FINAL_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Documenter interactions réellement existantes, prototypes et conditions ; pas full matrix forcée
- evidence: Elements + System interactions ; couverture non exhaustive. 25/10 DEC-027 : porté par EMB-004 (couche monde/matériaux universelle).
- outcome: PENDING

## SYS-003 — Awake modifie des règles et respecte la jeunesse

- status: PARTIAL
- priority: P2
- dependencies: QA-001, CHR-CORE-002
- subsystem: awakening
- character: CORE4
- summary: Awake modifie des règles et respecte la jeunesse
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Deux modifications de règles compréhensibles proposées/testées par kit ; labels lore ; pas boost statistique seul
- evidence: 18/10 : [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). Shisui/Haku/Clay/Nagato ont désormais ChainTeleport/ZoneFree/ChainCharges/ReflectClear-Absorb réels (137cd0a). Ne plus redonner les éveils numériques comme manquants. Lisibilité et gate native restent ouvertes ; M5 sous QA-004.
- outcome: PENDING
- acceptance: Chaque éveil change au moins une règle/route/ressource/défense avec coût et contre-jeu visibles ; pas simple multiplicateur.

## CHR-MIN-001 — Marques FTG et angles techniques

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: character
- character: Minato
- summary: Marques FTG et angles techniques
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Contrats existants passent ; scope technique uniquement
- evidence: Phase4/Tools/Preparation : body/surface/inflight, swaps et followups ; aucun verdict artistique
- outcome: VERIFIED_TECHNICAL

## CHR-ITA-001 — Geometry, ricochet et lecture techniques

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: character
- character: Itachi
- summary: Geometry, ricochet et lecture techniques
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Contrats existants passent ; scope technique uniquement
- evidence: Phase4/Tools/Preparation : shuriken geometry/fire lanes ; aucun verdict artistique
- outcome: VERIFIED_TECHNICAL

## CHR-NEJ-001 — GentleFist, Rotation et Tenketsu techniques

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: character
- character: Neji
- summary: GentleFist, Rotation et Tenketsu techniques
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Contrats existants passent ; scope technique uniquement
- evidence: Neji/Preparation PASS ; aucun verdict artistique
- outcome: VERIFIED_TECHNICAL

## CHR-SAS-001 — Lion, ShadowLeaf, fil, Chidori techniques

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: character
- character: Sasuke
- summary: Lion, ShadowLeaf, fil, Chidori techniques
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Contrats existants passent ; scope technique uniquement
- evidence: Sasuke/Preparation PASS ; aucun verdict artistique
- outcome: VERIFIED_TECHNICAL

## CHR-MIN-002 — Identité jeune, grip kunai, transfert et vitesse

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: Minato
- summary: Identité jeune, grip kunai, transfert et vitesse
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Entrée/sortie main/FTG visibles ; rapidité corporelle lisible, pas costume Hokage ; preuve native/lore pertinente
- evidence: Code et profils existent ; 2026-10-16 fiche : signature « géométrie préparée » (jusqu’à 4 destinations : 2 sceaux plantés 12 s, 1 corporel, 1 kunai en vol) ; candidat P1 recadrage jeune des noms/visuels (décision utilisateur requise). Anomalie à vérifier : clip Flashstep.Heavy construit sur la stance d’Itachi ; hint MarkedBlade « Two seals planted at once » corrigé le 2026-10-16 (« Plants a seal (two held at most) »). NATIVE_STUDIO PENDING
- outcome: PENDING

## CHR-MIN-003 — Conversions Minato recherchées

- status: OPEN
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: Minato
- summary: Conversions Minato recherchées
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Sources jeunes + angle/marque/outil/poursuite ; juger avant ajout, pas copier kit adulte ; preuve native/lore pertinente
- evidence: 2026-10-16 fiche : candidats P4 déviation au kunai revers et P5 sortie après poursuite FTG aérienne, non implémentés (à juger en natif avant ajout)
- outcome: PENDING

## CHR-ITA-002 — Calme, tromperie, geometry et feu

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: Itachi
- summary: Calme, tromperie, geometry et feu
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Lecture, précision, feintes et lanes distinctes, pas spam jutsu ni costume Akatsuki ; preuve native/lore pertinente
- evidence: Code et profils existent ; 2026-10-16 fiche : signature = l’action adverse devient l’ouverture (Geometry jugée depuis le flanc, Read, punition du whiff sous Mirage, ricochet) ; manques : CounterPalm « vers un mur » annoncé dans MoveGraphs mais non codé, Fireball/Phoenix quasi identiques à ceux de Sasuke, éveil numérique. Décision âge 13 → 12 requise. NATIVE_STUDIO PENDING
- outcome: PENDING

## CHR-NEJ-002 — Personnaliser les clips hérités air/throws

- status: OPEN
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: Neji
- summary: Personnaliser les clips hérités air/throws
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Héritage Mirage préservé adapter ; juger paumes/rotation/pression/précision et créer variante seulement si insuffisant ; preuve native/lore pertinente
- evidence: Code et profils existent ; 2026-10-16 fiche : 7 clips hérités d’Itachi confirmés (Air1, Air2, Slam, Grab, Throw, ThrowUp, WallDive) ; PalmThrust occupe les emplacements du CounterPalm d’Itachi et CircleStep laisse une image rémanente comme FeintStep ; signature drain chakra/tenketsu + 64 Paumes scellant les techniques 3,5 s. Vacuum Palm labellisée PLAUSIBLE_YOUNG provisoire (apparition Partie 1 contre Kidōmaru à vérifier). NATIVE_STUDIO PENDING
- outcome: PENDING

## CHR-SAS-002 — Agressivité jeune et transitions mix-range

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: Sasuke
- summary: Agressivité jeune et transitions mix-range
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Lion/Flashstep hérités évalués, kicks/fil/projection/poursuite/recovery distincts et lisibles ; preuve native/lore pertinente
- evidence: Code et profils existent ; 2026-10-16 fiche : signature LionKick → ShadowLeaf (chasse gratuite) → Lion Combo, fil → Dragon Flame, Chidori 34 chakra ; manques : Heavy après 2 coups lance le Launcher générique sans ShadowLeaf, counterUntil du Sharingan sans readCounter, aucune interaction murale propre (la matrice annonce Chidori/wire au mur, absent du code), Curse Mark purement numérique. NATIVE_STUDIO PENDING
- outcome: PENDING

## CHR-CORE-001 — Vingt identités corporelles V1 reconnaissables HUD masqué

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: ALL
- summary: Quatre identités reconnaissables sans jutsu
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md) ; [Fiches20 / DEC-025](DECISIONS.md#dec-025--fiches-personnages-et-identité-perceptible) ; [index fiches](../characters/ROSTER_20.md) ; [DEC-026 / bibles V1](DECISIONS.md#dec-026--roster-cible-et-character-v1-combat-bibles) ; [A–E et bibles](../characters/ROSTER_20.md)
- validation: DEC-026 : identité V1 du corps entier, pas seulement jutsus ; vingt cibles avec Light1–3 physiques propres, Heavy, branches, armes/pouvoirs fondamentaux dans les gestes, locomotion/défense/réactions distinctes. HUD masqué, reconnaissance native rapide ; conserver counterplay, manette et invariant avant hit. Réemploi des phases/hooks sans uniformiser les silhouettes. Les systèmes globaux finaux ne sont pas prérequis.
- evidence: 18/10, base41364ed (M1 inclus ; native bc7faa3) : vingt Combat Bibles écrites (12rubriques + A–E).17 cibles codées +3absentes ; ancien roster corrigé. Bee réel multi-lames et Kimimaro os vivants remplacent anciens concepts. Audit ciblé des sources/clip families, pas nouveau PASS Studio des gestes. Les premiers profils de61eb585 sont archivés, pas design à exécuter. 18/10 L7-A Zabuza : clips propres (Client/Wave1Motion : L1 manche, L2 arc horizontal, L3 revers freiné, Heavy diagonale épaule, routes ↑/↓/←→, air, Silent Killing), timings/portées de la bible (AttackProfile), riposte au manche (garde tenue), coupe basse qui recule, garde propre via hook guard du moteur, couperet tenu tout le duel dans le prolongement de l’avant-bras (Wave1FX). Headless : test Roster20 Zabuza PASS + suite complète. Studio natif (Debug, clics réels vs Lee figé) : couperet visible, pointe basse en garde, L2 lu comme arc, L3 diagonale, Heavy finit pointe au sol et projette — capture vue d’agent, pas acceptation humaine HUD masqué. 18/10 L7-B Killer Bee : clips propres (Client/Wave3Motion : L1 lame main droite en diagonale, L2 lame sous coude gauche en revers, L3 lame derrière genou droit sur coup de hanche, Heavy X à deux lames, ↑ coude rabat + lame soulève, ←→ échange de prises + pas dehors, ↓ barrage + kick à lame de genou qui recule, riposte coude, air retour + finisher X, chute de lame), timings/portées de la bible, garde deux lames croisées, sept lames dessinées (Wave3FX : configuration A mains+coude, lame coude→genou pour L3/kick, rangement complet pour Lariat/KO, trois fourreaux de réserve). Headless : test Roster20 Bee PASS + suite complète. Studio partiel (15 h 10, Debug, Bee vs Lee figé) : en garde, lame droite pointe basse vers l’avant et sept fourreaux en éventail dans le dos vus ; lame gauche/coude mal lisibles depuis la caméra ; 15 h 20, vue de profil (FilmCam) : L1 lame droite montante, L2 lame de coude levée au contact, Heavy en X (deux lames croisées au-dessus puis ouvertes bas, Lee projeté) vus ; L3/lame de genou non captés aux clics (timing de mes clics, chaîne relancée en L1). Gate native Q:Ink PASS (lights=18, route=BladeLift, E, air 2, outil, Lariat/InkMist/OctoHold, garde, KO→round 2 propre) et Q:Mist PASS (route=CleaverRise, HiddenMist/SilentKilling/WaterPrison), 0 erreur Output. 18/10 L4-A Kimimaro : clips propres (Wave1Motion : L1 direct de phalanges, L2 coude gauche en rotation de hanche, L3 circulaire court, Heavy coudes croisés + épaule ; ↑ avant-bras sous la garde, ←→ coude de flanc, ↓ fauche de jambe qui recule, riposte coude osseux, air genou/talon, Willow), timings/portées de la bible, garde avant-bras ; os vivants (Wave1FX) qui naissent au membre avant le contact et se rétractent ensuite (phalanges, coude, tibia, avant-bras), lame longue réservée à Camellia. Haku : clips propres (L1 senbon oblique, L2 paume + pic de glace au poignet, L3 senbon de sortie en reculant, Heavy poussée senbon sur pic ; ↑ pic sous le pied + paume, ←→ glisse + senbon, ↓ senbon bas puis retrait sur glace, riposte senbon, air senbon/plongée), timings/portées de la bible, garde avant-bras ; senbon aux doigts tout le duel, pics de poignet, plaque de glace sous le pied qui casse. Headless : tests Roster20 Kimimaro et Haku PASS + suite complète (28). Studio PENDING pour les deux.
- outcome: PENDING
- acceptance: Minato : marques/angles/chaînes FTG ; Itachi : lecture/leurre/shuriken/feu ; Neji : paumes/tenketsu/Rotation ; Sasuke : kicks/air/fil/Chidori/risque maudit. Vérifier quatre couches : règle, corps, feedback et conséquence de route.


### Ouverture des lots V1 après le bloc en cours

Référence des lots proposés : [ROSTER_20, E](../characters/ROSTER_20.md#e-claude-execution-batches). Ne pas les lancer tous. Un sous-lot charge1–2bibles, conserve les handlers corrects et livre corps/Light/Heavy puis routes/signature dans des commits cohérents, avec avant/après natif. Dépendances : contrats lifecycle/contact/portées avant multi-corps ; attaches de couperet avant configurations Bee ; pouvoir corporel local avant Hashirama ; les trois nouveaux après socles éprouvés. À chaque rapport, ajuster le sous-lot suivant selon résultat réel. La priorité de design (plus gros manque) n’est pas une déclaration de P0 runtime.

Sortie commune : trois Lights/Heavy physiques distincts, branche seulement après confirmation, une séquence sol→air→neutral continue, défense/réactions cohérentes, arme/pouvoir fondamental présent hors signature, manette et contre-jeu, zéro boucle de relaunch. Pas besoin de systèmes finaux. La migration17+3et le menu final appartiennent à CHR-EXT-002/L9 ; pas à la mission documentaire.

## CHR-CORE-002 — Revue lore par capacité

- status: PARTIAL
- priority: P1
- dependencies: QA-001, RES-001
- subsystem: character
- character: CORE4
- summary: Revue lore par capacité
- sources: [CORE_ROSTER](../characters/CORE_ROSTER.md); [ROSTER_MOVESETS_10_PRODIGIES](../characters/ROSTER_MOVESETS_10_PRODIGIES.md); [CLAUDE_PHASE_3_YOUTH_TOURNAMENT](../archive/missions/CLAUDE_PHASE_3_YOUTH_TOURNAMENT.md); [README](../research/README.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md) ; [Fiches20 / DEC-025](DECISIONS.md#dec-025--fiches-personnages-et-identité-perceptible) ; [index fiches](../characters/ROSTER_20.md) ; [DEC-026 / bibles V1](DECISIONS.md#dec-026--roster-cible-et-character-v1-combat-bibles) ; [A–E et bibles](../characters/ROSTER_20.md)
- validation: Lire source primaire quand disponible puis préciser médium/extrapolation. Concept12–14 raisonnable et identité impressionnante, sans kit adulte complet ; Bee multi-lames enfant et pouvoirs locaux des trois nouveaux sont extrapolations explicites autorisées par le brief, pas faits canon inventés. Les âges du runtime restent inchangés dans la préparation.
- evidence: 18/10 : sources officielles pour enfance Madara/Hashirama, Hiruzen/Enma adulte et Bee7lames tardif vérifiées ; ne prouvent pas ces arsenaux à12–14. Les bibles séparent référence, extrapolation et exclusions. Précision chorégraphique = design, pas canon automatiquement certifié.
- outcome: PENDING

## CHR-EXT-001 — Gaara — finir la validation du kit sélectionnable

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: roster
- character: Gaara
- summary: Gaara : validation native complète du kit déjà sélectionnable
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Sélection et duel Studio en mouvement : fouets, pilier, bouclier, capture, projectiles, défense, relance, éveil ; aucune représentation de kunai de repli ; garder les limites de qualité visibles.
- evidence: Serveur + 10 tests existent ; 2026-10-16 DEC-012 : Gaara fait partie de la première vague d’archétypes à rendre jouable pour éprouver le moteur (zoning défensif / sable) 2026-10-16 (DEC-015) : Gaara sélectionnable des deux côtés (`545bc3d`) avec sa propre famille de mouvement (bras croisés, pas courts sans course ninja, fouets de sable lancés de la main, pilier paume levée, aucune arme en main) au lieu des visuels de Minato ; vu en Studio (menu, chaîne de fouets). PARTIAL : pas encore d’effet de sable sur les fouets ni d’acceptation humaine 2026-10-16 soir : couche client SandFX (`4dbccbe`, `15008c9`) — les projectiles de sable n’étaient plus des kunai, bouclier/flicker/cercueil/mur du Désert/fouets/pilier/charges dessinés ; vu en Studio sur images figées. PARTIAL : pas d’acceptation humaine en mouvement
- outcome: PENDING

## CHR-EXT-002 — Roster cible V1 — 17 conservés et trois nouveaux, migration puis validation

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: roster
- character: ROSTER20
- summary: Roster cible DEC-026 :17conservés + Madara/Hashirama/Hiruzen enfants, V1 corporelle puis enrichissements ultérieurs
- sources: [Décision roster](DECISIONS.md#dec-016--20-jouables-breadth-first) ; [texte utilisateur archivé](../archive/missions/ROSTER_20_BREADTH_PASS.md) ; [DEC-026 / bibles V1](DECISIONS.md#dec-026--roster-cible-et-character-v1-combat-bibles) ; [A–E et bibles](../characters/ROSTER_20.md)
- validation: Cible DEC-026 de20bibles : garder17existants, construire3nouveaux sans moteur parallèle, puis migration atomique de sélection/IDs/tests vers20cibles. Hinata/Temari/Kabuto hors cible mais modules non effacés sans revue des consommateurs. V1 exige corps/mouvement/Light/Heavy/routes/défense/armes/signatures reconnaissables en Studio HUD masqué, pas simple badge TierA headless. Arbre/maîtrise/chakra global/armes globales/son/VFX/balance finaux exclus de cette gate.
- evidence: 18/10 : build réel toujours20anciensIDs ;17dans cible, Madara/Hashirama/Hiruzen absents des définitions/graphes/clips. Vingt bibles nouvelles disponibles, aucune migration ou implémentation par Codex. La table de lotsL2–L9 est proposition de préparation, pas20missions ouvertes.
- outcome: PENDING

## ARENA-001 — Échelle utile et exploitation murs/cover

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: arena
- character: CORE4
- summary: Échelle utile et exploitation murs/cover
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Course/range/time de réentrée, fil/teleport/projectiles, wallcarry/pin/bounce et tech utiles ; native avant/après
- evidence: Mécanismes existent ; 2026-10-16 DEC-012 : la mission autorise la refonte/mise à l’échelle de l’arène (fighters petits face au décor ; neutral long, sprint, pression d’outils, poursuite aérienne, murs utiles sans être partout) puis le retuning course/sprint/saut/projectiles/lock/caméra/IA — l’ancien tuning peut être invalidé. Observation Studio désormais possible 2026-10-16 (DEC-015) : terrasses/piliers ajoutés puis retirés sur retour utilisateur (accessoires) ; stade de l’examen Chūnin agrandi (`e54688f`) : rayon de mur 103→145 (≈58 tailles de combattant), murs 62→76, sol ouvert, grands arbres le long du mur, 5 rochers conservés (couverture/splat), balcon des participants devenu une vraie corniche. Vu en Studio (vue d’ensemble, caméra de jeu, opposition à 90 studs). L’IA n’utilise pas encore murs/corniche dans ce stade plus grand
- outcome: PENDING
- acceptance: Vrai stade Chūnin agrandi et reconnaissable, sol large, hauts murs, tribunes/corniches et lignes de poursuite ; obstacle seulement pour couverture/angle/route/splat. Ne pas réintroduire accessoires arbitraires.

## ARENA-002 — Tournoi jeune et présentation légère

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: presentation
- character: CORE4
- summary: Tournoi jeune et présentation légère
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md)
- validation: Intros/results/juges/faces/costumes/bannières/audio lisibles ; pas longs films ; native avant/après
- evidence: Mécanismes existent ; acceptation humaine finale absente
- outcome: PENDING

## ARENA-003 — Espace vertical et lignes de vue

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: arena
- character: CORE4
- summary: Espace vertical et lignes de vue
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md); [LIVE_AUTONOMY_ADDENDUM](../archive/missions/LIVE_AUTONOMY_ADDENDUM.md)
- validation: Bornes, heights/LOS/angles/obstacles influencent combat sans bloquer mouvements ; native avant/après
- evidence: Mécanismes existent ; acceptation humaine finale absente. 2026-10-16 : non modifié (observation native requise avant changement) ; à reprendre après QA-001
- outcome: PENDING

## CAM-001 — Continuité camera et swap

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: camera
- character: CORE4
- summary: Continuité camera et swap (04/11, DEC-034 lot 1) Défauts B0 2–4 : caméra coincée au bord de l'arène, perso hors cadre en reculant vers la caméra, adversaire hors écran au début d'une manche et intro de la manche 2 de dos.
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Lock/free, fade, zoom, sideswap, téléport/throw/air/wall sans snap gênant ; native avant/après
- evidence: 05/11 (v39, `4b597d1`) : l'utilisateur à la manette : « on sent qu'elle bascule entre 2 ». Le verrouillage revenait en libre à chaque manche (R3 rappuyé à chaque manche) ; libre ↔ verrouillé et les cadrages glissent désormais (lockT, cadres aériens rapprochés) ; à la manette la caméra libre garde l'adversaire dans 22° toute seule (CameraFeel.spec, l'ancien code échoue 4/5). Studio, manette simulée : rotation max 80°/s en libre. Verdict humain PENDING. Mécanismes existent ; 2026-10-16 : basculer le verrouillage convertit le yaw (plus de bascule vers le nord du monde ni de décalage au re-verrouillage) ; la secousse s’applique après le lissage (avant : ~17 % survivait et restait incrustée) ; plus de secousse pendant le drain de la marque maudite. TECHNICAL compile PASS ; NATIVE_STUDIO PENDING
- evidence_addendum: 26/12 (DEV, TECHNICAL ; F7 de la partie à l'aveugle, `docs/reports/parties/2026-12-26.md`) : un poteau ne fait plus entrer et sortir la caméra (`Camera.post`, `Camera.stops`), et elle s'écarte s'il reste devant lui ; dos à une maison, elle glisse le long de la façade au lieu de monter à la verticale (`Camera.CRANE_SWUNG`, `Camera.rise`). `CameraFeel` 21. Studio PENDING.
- outcome: PENDING

## CAM-002 — Confort haute vitesse et verticalité

- status: IN_PROGRESS
- priority: P1
- dependencies: QA-001
- subsystem: camera
- character: CORE4
- summary: Confort haute vitesse et verticalité
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Quatre personnages, caméra en poursuite et manette, ne masque pas appuis/contact ; native avant/après
- evidence: 08/11 (outil F7, [constat 7](../reports/visuel-f7-2026-11-08/CONSTATS.md)) : la caméra derrière un tronc cachait le joueur (le rayon s'arrêtait sur la boîte invisible de l'arbre, le maillage restait opaque ; le fondu décor mesurait au centre, 8 studs trop haut) ; corrigé dans `Client/Camera` (la boîte invisible fait fondre l'arbre qu'elle porte, le fondu décor teste la ligne sur toute la hauteur) ; 2 tests `CameraFeel` (le premier échoue sans la correction). Studio PENDING. 07/11 (audit Studio game feel) : foule de clones qui cache l'adversaire, combattant coupé en l'air ou caché derrière le HUD, caméra écrasée au mur derrière la tête (captures dans l'audit). Non corrigé. 2026-10-14 FOV/boom/lead pilotés par le sprint du joueur ; 2026-10-16 NATIVE_STUDIO : secousse continue amortie (au lieu d’un décalage aléatoire par image) → images avec saut de caméra en combat IA 7,8 % → 0,3–0,5 % (ancienne base 1,8–4,5 %). HUMAN_VISUAL PENDING
- outcome: PENDING

## FX-001 — Audio d’impact et feedback

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: audio
- character: CORE4
- summary: Audio d’impact et feedback
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md)
- validation: Contacts, parry/tool/wall/steps lisibles, pas effets pour cacher corps insuffisant ; native avant/après
- evidence: Mécanismes existent ; 2026-10-16 : un seul son par contact (le son serveur répliqué est retiré) ; seuls les styles de contact jouent un son de coup — cast, chase, fade, stick, afterimage n’en jouent plus, dodge/substitution/wall tech sonnent « air » ; une lame esquivée/parée/absorbée finit en silence. TECHNICAL compile + suites PASS ; écoute NATIVE_STUDIO PENDING 2026-10-16 soir : chaque son laissait un cube noir visible de 0,2 stud pour le reste du duel (ancre `anchorPart`) ; ancres invisibles et supprimées avec leur son (`15008c9`)
- outcome: PENDING

## FX-002 — Réactions par zones et usure corporelle

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: reactions
- character: CORE4
- summary: Réactions par zones et usure corporelle
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Hit bodyzone, déséquilibre, réception, knockdown/KO et recovery, usure non gênante ; native avant/après
- evidence: Mécanismes existent ; 2026-10-16 : l’usure se réinitialise quand un nouveau round rend la vie pleine (avant : round 2 démarrait usé au maximum, sans progression possible) ; le drain de la marque maudite ne crée plus de burst « -0 » à chaque snapshot. TECHNICAL compile PASS ; NATIVE_STUDIO PENDING
- outcome: PENDING

## UX-001 — Grammaire simple, tutoriel et choix contextuels

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: inputs
- character: CORE4
- summary: Grammaire simple, tutoriel et choix contextuels (04/11, DEC-034 lot 2) Première minute dès le lancement : choix du ninja en un geste, consignes dans le jeu (bouger, frapper, esquiver, signature sur une touche), premier duel direct contre l'IA facile, révélation progressive du HUD ; le tutoriel complet devient ENTRAÎNEMENT (étapes au choix, sonde QA conservée) ; mesures premier input / première technique / premier duel / refus / abandons (cibles hypothétiques < 15 s, < 45 s, < 3 min).
- sources: [ARENA_CAMERA_PRESENTATION](../archive/systems/ARENA_CAMERA_PRESENTATION.md); [CLAUDE_FINAL_TODAY_POLISH](../archive/missions/CLAUDE_FINAL_TODAY_POLISH.md); [CLAUDE_45MIN_FINAL_PLAYABLE_PASS](../archive/missions/CLAUDE_45MIN_FINAL_PLAYABLE_PASS.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md); [CORE_COMBAT_CONVERGENCE_2](../archive/missions/CORE_COMBAT_CONVERGENCE_2.md)
- validation: Toutes routes apprenables et cohérentes keyboard/manette, aucun input conflict ; native avant/après
- evidence: Mécanismes existent ; 2026-10-16 : à la manette, les cues affichées traduisent les touches clavier en boutons (E → ×, SPACE → ×, C → R1 + L1, X → D-pad →, 1 → R1 + ×, labels issus de Controls) ; les cues WIRED/BOUND (comment s’échapper du fil/sable, utiliser Dragon Flame) sont désormais affichées. TECHNICAL PASS (Regression) ; NATIVE_STUDIO PENDING 2026-10-16 soir : l’étape « interrompre le jutsu » du tutoriel montre au moins 0,75 s de signes quel que soit l’adversaire (`e0abc32`)
- outcome: PENDING

## UX-002 — Mobile, rebinding et accessibilité

- status: OPEN
- priority: P2
- dependencies: QA-005
- subsystem: inputs
- character: ALL
- summary: Mobile, rebinding et accessibilité
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md)
- validation: Prototype/contrôle plate-forme explicite sans overlay debug ; conserver simplicité
- evidence: Pas de validation cross-platform ; ancienne roadmap candidate
- outcome: PENDING

## NET-001 — Online — flow réel Roblox et duel serveur

- status: IN_PROGRESS
- priority: P0
- dependencies: QA-001
- subsystem: network
- character: ALL
- summary: Boucle de duel réellement publiée Roblox (04/11, DEC-034 lot 6) Test réel à deux comptes et deux serveurs : invitation, accepter / refuser, téléportation, sélection, manche, revanche, retour, plus les échecs (pas de réponse, refus, téléportation ratée, déconnexion) et un message clair à chacun.
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Après étape Studio à deux clients et latence mesurée : rejoindre une expérience Roblox publiée, trouver un adversaire, choisir, disputer/terminer un duel serveur, rematch ou retour en file, quitter/rejoindre sans corrompre la session. Tester avec deux comptes/clients sur Roblox réel ; consigner PlaceID, version, commit, hash, conditions réseau et résultat. Deux clients Studio seuls ne clôturent pas le produit online.
- evidence: 2026-10-16 DEC-012 : périmètre ouvert par la mission utilisateur (vrai 1v1 joueur contre joueur, autorité serveur, réactivité client, prédiction si utile, réconciliation, validation tenant compte de la latence, projectiles/substitution/FTG/air/mur/clash sous latence, sync chakra/état). Auditer d’abord les fondations Codex (`33028b2` : OnlineHost/Match/Queue/Validation/Replication) avant de reconstruire. 2026-10-16 fondation livrée ([rapport](../archive/reports/ONLINE_FOUNDATION.md), merge `560d059`) : file casual, duel privé par code, choix en face à face, deux humains dans le même moteur serveur, validation par joueur (anti-triche, débit, visée), forfait à la déconnexion, outil de latence Debug seulement ; prédiction client volontairement écartée avant mesure. TECHNICAL PASS (Online 17 cas, isolation). NATIVE_STUDIO PENDING : session deux clients et matrice 0 / ~60 / ~100–120 ms + gigue
- outcome: PENDING

## NET-002 — Robustesse réseau et entrées hostiles

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: network
- character: ALL
- summary: Robustesse réseau et entrées hostiles
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Charge/latence réelle, finite/borne/rate limits et déconnexions ; pas transfert de confiance client
- evidence: Validation serveur/anti-cheat/rate limit existants ; profil réel à compléter. 26/12 DEV, TECHNICAL : un duel envoyait environ 164 Ko/s à chaque joueur, il en envoie 4,5 (`Shared/Wire` : seulement ce qui change, les temps qui courent ne sont plus redits ; estimation avant compression, sept matchs, `tests/Wire`). Un envoi manqué fait redemander le tout, une fois par seconde au plus. Reste : la mesure dans Studio puis en ligne, avec un mauvais réseau.
- evidence_addendum: 26/12 (DEV, NATIVE_STUDIO) : sur le canal du jeu dans Studio, 99 Ko/s en tables entières, 21 à 43 avec `Shared/Wire`, dont 14 à 31 de réplication de Roblox ; 359 envois sur 359 relus à l'identique, sur une ligne simulée (150 ms, gigue 100, 0,5 % de pertes) aussi. Reste : en ligne, et ce que Roblox réplique tout seul pendant un duel d'arène.
- outcome: PENDING
- acceptance: Vérifier autorité/borne/rate limits par joueur, latence/gigue, départ pendant choix/duel/résultat et retour en file ; ne pas inférer la sécurité/persistance à partir du seul harness.

## PERF-001 — Mesurer parts, cadence, rematches et multi-lanes

- status: OPEN
- priority: P2
- dependencies: QA-001
- subsystem: performance
- character: ALL
- summary: Mesurer parts, cadence, rematches et multi-lanes
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md)
- validation: Mesures exactes device,10rematches/cleanup ; spectateurs/30players seulement si scope activé, pas promesse
- evidence: Ancien plan chiffre1300parts et lanes ; budget réel non mesuré
- evidence_addendum: 26/12 (DEV, NATIVE_STUDIO, Mac de François, 8 Go, deux autres places en jeu) : dans un duel de la place commune, les scripts prenaient 52 % du client et le jeu tournait à 25 images par seconde ; 22 % et 39 à 48 après avoir endormi l'assistant F4, les villageois et les oiseaux hors de vue, les portraits redessinés sans raison et le relevé de F7. Outil : `tools/studio/profile_by_script.py`. Téléphone et PlayStation non mesurés. 26/12, 17 h (DEV, TECHNICAL) : la place passe de 48,6 à 37,4 Mo (`build.py` n'y met plus ce que rien ne lit), les 145 fichiers de gestes se chargent par tranches, le serveur construit 900 pièces au lieu de 6 019 sous le village. Piste suivante : les gestes sont encore 17,8 Mo de nombres écrits en texte ; compressés comme les images du DESIGN (`EncodingService`, zstd), ils en feraient environ 3.
- outcome: PENDING
- acceptance: Mesurer coût des clones/copies, snapshots et multi-lanes sur appareils réels ; harness corrigé dans la passe Temari (Move cumulé, ancien biais 3,3×) : rejouer les simulations comparatives sur le nouveau harness, ne pas réutiliser les anciennes statistiques comme mesures équivalentes.

## BAL-001 — Balance humain et durée sans inflation HP

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: balance
- character: ALL
- summary: Balance humain et durée sans inflation HP (04/11, DEC-034 lot 1) IA en trois niveaux (facile / normale / difficile), facile pour un nouveau joueur, montante dans le tournoi ; défaut B0 1 (107 PV perdus en 15 s) ; temps sans contrôle sous les coups re-mesuré par niveau.
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Seeds/sim distinctes des duels humains ; diversité routes/defense, pas augmenter HP pour masquer manque de décisions
- evidence: 18/10 : [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). Grille str0.51–0.59s pour18/20 ; Sand0.82/Puppet0.76. Push et distinct-tech ne justifient aucun retuning avant M4 sous QA-004 ; comparer aux HP produit et scènes continues, aucun objectif de durée déduit des seeds.
- outcome: PENDING

## AI-001 — IA comprend les conversions tactiques utiles

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: ai
- character: ALL
- summary: IA comprend les conversions tactiques utiles
- sources: [FUTURE_SYSTEMS](../archive/systems/FUTURE_SYSTEMS.md); [ROADMAP_WEEK](../archive/plans/ROADMAP_WEEK.md); [ROSTER_ARCHETYPES_32](../archive/design_research/02_character_architecture/ROSTER_ARCHETYPES_32.md); [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Mesurer planification wall/seal/angle/outil et sorties sans triche ni spam
- evidence: 18/10 : rotation des slots de famille et opportunités InZone/Clear/Summon ajoutées par c9b5569. Grille20 seed unique : duels15–33s, compte de distincts encore non fiable ; [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). M4 puis M7 sous QA-004, synergies/contre-jeu natifs à observer.
- outcome: PENDING
- acceptance: Éprouver murs, hauteur, outils/chakra, corps secondaires, identité, éveil et disengage dans des matchs variés ; aucun accès injustifié aux intentions du joueur.

## REL-001 — Alpha publique Roblox — gates minimum, sans attendre le polish final

- status: OPEN
- priority: P1
- dependencies: CHR-EXT-002, NET-001
- subsystem: release
- character: ALL
- summary: Alpha publique Roblox dès le roster baseline et le combat online suffisamment jouables. DEC-030 (28/10) : bêta ouverte avec les huit premiers combattants terminés (Parties 1–8), socle et boucle joueur (Parties 9–10), en ligne (Partie 11) ; les douze autres rejoignent la bêta un par un (04/11, DEC-034 lot 5) Jouer seul : tournoi IA rapide, PASSER visible, récompense sans pay-to-win (sceau de champion par ninja, titres, classement) sauvegardée par ProfileRepository après correction des trous de la relecture sécurité ; entraînement libre contre un mannequin réglable.
- sources: [Décision alpha](DECISIONS.md#dec-018--alpha-publique-et-online-réel) ; [demande archivée](../archive/missions/PUBLIC_ALPHA_AFTER_ROSTER_20.md)
- validation: 20 baseline réellement jouables ; flow NET-001 ; pas de crash/verrouillage courant de session ; autorité serveur et déconnexion/forfait ; persistance non destructive ou désactivée ; canal simple de bugs/feedback ; télémétrie pratique (choix, durée/résultat, abandon, rematch, erreurs) ; permissions/auth réelles et PlaceID/version/commit/hash consignés. Ni VFX premium, ni balance finale, ni progression complète, ni monétisation requis. Passage privé/test publié puis public : pas de dépendance circulaire NET-001/REL-001.
- evidence: Au HEAD 04d6eb0 : direction alpha autorisée, publication et identifiants non prouvés. Cet audit ne publie rien.
- outcome: PENDING

## RES-001 — Banques de mouvement source → mécanique → variante

- status: PARTIAL
- priority: P1
- dependencies: RES-002
- subsystem: research
- character: CORE4
- summary: Banques de mouvement source → mécanique → variante
- sources: [SOURCE_REGISTER](../research/SOURCE_REGISTER.md); [MOVEMENT_SOURCE_PIPELINE](../archive/design_research/04_research/MOVEMENT_SOURCE_PIPELINE.md); [CLAUDE_DESIGN_LIBRARY_WORKFLOW](../archive/missions/CLAUDE_DESIGN_LIBRARY_WORKFLOW.md)
- validation: Sources scène/timecode/âge/lore, contact/réaction/résultat/followup/pieds/caméra/input ; banques détaillées dans protocole
- evidence: Pipeline et catalogue Lab existent ; banques4kits/lore non terminées
- outcome: PENDING

## RES-002 — Préserver catalogue de briques Lab

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: research
- character: ALL
- summary: Préserver catalogue de briques Lab
- sources: [SOURCE_REGISTER](../research/SOURCE_REGISTER.md); [MOVEMENT_SOURCE_PIPELINE](../archive/design_research/04_research/MOVEMENT_SOURCE_PIPELINE.md); [CLAUDE_DESIGN_LIBRARY_WORKFLOW](../archive/missions/CLAUDE_DESIGN_LIBRARY_WORKFLOW.md)
- validation: 182 anciennes briques +120 variantes, L/R et six phases, inheritance et export propres
- evidence: 45tests + UI binary smoke simulé PASS ; pas feel natif
- outcome: VERIFIED_TECHNICAL

## RES-003 — Revoir références jeux/vidéo fournies

- status: OPEN
- priority: P2
- dependencies: DOC-001
- subsystem: research
- character: ALL
- summary: Revoir références jeux/vidéo fournies
- sources: [SOURCE_REGISTER](../research/SOURCE_REGISTER.md); [MOVEMENT_SOURCE_PIPELINE](../archive/design_research/04_research/MOVEMENT_SOURCE_PIPELINE.md); [CLAUDE_DESIGN_LIBRARY_WORKFLOW](../archive/missions/CLAUDE_DESIGN_LIBRARY_WORKFLOW.md)
- validation: Consulter sources, noter observations vérifiées/timecodes vs hypothèses, transférer exigences utiles IDs
- evidence: Voie Shinobi/Shinobi Way, Ninja Fighting Arena, vidéo uomkLDU10Lo et descriptions utilisateur Combat Showcase / R15 Movement System : PROVIDED_NOT_REVIEWED ; liens de téléchargement inaccessibles via outil web, détails dans SOURCE_REGISTER
- outcome: PENDING

## LAB-001 — Lab/adapters sans dépendance runtime

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: tools
- character: CORE4
- summary: Lab/adapters sans dépendance runtime
- sources: [README](../../motion-lab/README.md); [FORGE_MOTION_LAB_CODEX_BRIEF](../archive/missions/FORGE_MOTION_LAB_CODEX_BRIEF.md)
- validation: 45cas et smoke binaire simulé,4 profils exportent données finies ordonnées/inertes et héritage réel
- evidence: build.py Lab PASS ; Ninja normal isolé
- outcome: VERIFIED_TECHNICAL

## LAB-002 — Intégrer seulement exports choisis/validés par Claude

- status: OPEN
- priority: P1
- dependencies: QA-001, LAB-001
- subsystem: tools
- character: CORE4
- summary: Intégrer seulement exports choisis/validés par Claude
- sources: [README](../../motion-lab/README.md); [FORGE_MOTION_LAB_CODEX_BRIEF](../archive/missions/FORGE_MOTION_LAB_CODEX_BRIEF.md)
- validation: Sélection variante + preuve native avant/après ; timings/contacts et identité corrects ; pas exportautointégré
- evidence: Export inert ; aucune motion remplacée pendant préparation 2026-10-16 : outils de dev Studio de Codex (`33028b2`/`7091585`) portés en Debug/QA (merge `9766017`, [DEVTOOLS](../tools/DEVTOOLS.md)) ; auto-test natif 9/9 PASS en Studio
- outcome: PENDING

## LAB-003 — QA native UI/preview du Lab final

- status: PARTIAL
- priority: P1
- dependencies: LAB-001
- subsystem: tools
- character: CORE4
- summary: QA native UI/preview du Lab final
- sources: [README](../../motion-lab/README.md); [FORGE_MOTION_LAB_CODEX_BRIEF](../archive/missions/FORGE_MOTION_LAB_CODEX_BRIEF.md)
- validation: Preview, A/B,L/R, pose/timing/sequence, persistance/restart, undo, export/import ; largeur requise et nettoyage
- evidence: Simulated UI events PASS ; final native non validé
- outcome: PENDING

## OPS-001 — Build en une commande, arrêt sur tests échoués

- status: DONE
- priority: P1
- dependencies: DOC-001
- subsystem: build
- character: ALL
- summary: Build en une commande, arrêt sur tests échoués
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: SourceEquality, suites et manifest distinct normal/debug/QA
- evidence: build.py et4tests isolation PASS
- outcome: VERIFIED_TECHNICAL

## OPS-002 — Traçabilité manifest source commit/date

- status: PARTIAL
- priority: P2
- dependencies: OPS-001
- subsystem: build
- character: ALL
- summary: Traçabilité manifest source commit/date
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: HEAD, hash artifact, source/timestamp reproductibles, aucun faux native PASS
- evidence: Hashes/fingerprint déjà présents ; builders LF/UTF-8 et clés POSIX depuis `b085d97` (rebuild Windows identique octet par octet). 07/11 (OPS-004, PR #46, `9fdc528`) : chaque manifeste porte `sourceCommit` (dernier commit des entrées du build), `headCommit`, `sourceDirty`, `profile`, `runtimeFingerprint` ; rebuild sur le Mac depuis GitHub identique octet par octet au `dist/` de `b64ce82`. Date de build non enregistrée (volontairement : elle casserait la reproductibilité)
- outcome: PENDING

## OPS-004 — Une source, quatre places, Mac rangé (issue #45)

- status: PARTIAL
- priority: P0
- dependencies: OPS-001, OPS-002
- subsystem: build
- character: ALL
- summary: Réparer l'architecture Git/Studio : GAME, DEV/QA et CAPTURE variantes d'un même commit (`runtimeFingerprint`), places du Mac rangées dans un espace unique avec archives, workflow des quatre discussions
- sources: [issue #45](https://github.com/francoisdebono8-rgb/roblox-dev/issues/45); [DEC-035](DECISIONS.md); [MAC_LOCAL_INVENTORY](../reports/mac-local-2026-11-07/MAC_LOCAL_INVENTORY.md); [MAC_CLEANUP_RESULT](../reports/mac-local-2026-11-07/MAC_CLEANUP_RESULT.md); [RUNBOOK](../tools/RUNBOOK_4_DISCUSSIONS.md)
- validation: Les 4 profils d'un commit ont le même runtimeFingerprint (test_build_isolation) ; rebuild sur une autre machine identique octet par octet ; ND-DEV et ND-FILM ouvertes et jouées dans Studio avec la ligne d'identité ; inventaire sha1 avant/après sans perte ; suppressions seulement avec accord
- evidence: 07/11 : PR #46 (`69c3159`) + `9fdc528` (profil `--capture`, outils de la fabrique portés dans tools/capture avec provenance, manifestes), build `b64ce82` ; Mac : 4 716 fichiers sha1 avant/après, 0 perte, 45 places archivées, `PLACES/` reconstruit sur le Mac = `dist/` GitHub (sha256), ND-DEV (duel Minato/Itachi par devcall) et ND-FILM (duel lancé par le canal NDFactory) jouées dans Studio, même RUNTIME `1dfa3dbc4a16` ; fichiers propres au Mac archivés sur `archive/mac-local-2026-11-07` (`23f33f3`). 07/11 après-midi : `claude/perception-sharingan` intégrée (`work/dev-45-sharingan`, `0e579bf`) : suite headless 42 PASS / 0 échec, `test_build_isolation` 11/11 ; places du Mac reconstruites à `0e579bf`, RUNTIME `aec22310b144` dans les quatre ; NATIVE_STUDIO : ND-DEV (8 interactions Sharingan), ND-JEU (sélection → PLAY → manche aux vraies touches, `release @ 0e579bf`, pas de DevHooks), ND-QA (batterie native 21/16, identique à la place construite avant l'intégration, voir QA-006) ; rushes supprimés avec accord : 12,9 Go, 11 exports finaux vérifiés ([résultat § 7](../reports/mac-local-2026-11-07/MAC_CLEANUP_RESULT.md)). Restent : revue `claude/vfx-redesign`, PR du reste de `claude/ninja-duel-tutorial-v2`, assets IDs/permissions dans le manifeste, HUMAN_FEEL (manette)
- outcome: PENDING

## OPS-003 — Mesures performance et continuité

- status: PARTIAL
- priority: P2
- dependencies: QA-001
- subsystem: diagnostics
- character: ALL
- summary: Mesures performance et continuité
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Cadence, interpolation/positionerror/drop/rematch/camera probe, protocole exact sans changer état combat
- evidence: Inspector/trace et debug opt-in existants ; métriques complètes absentes
- outcome: PENDING

## ARC-001 — Frontières game/plugins/Lab

- status: DONE
- priority: P0
- dependencies: DOC-001
- subsystem: architecture
- character: ALL
- summary: Frontières game/plugins/Lab
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Checker +9tests et isolation, sources/artifacts plugins inchangés
- evidence: check_architecture.py PASS ; Motion Lab unidirectionnel
- outcome: VERIFIED_TECHNICAL

## ARC-002 — Architecture roster — hooks démontrés, pas de branches par nom en cascade

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: architecture
- character: ALL
- summary: Hooks et familles pilotés par les besoins des 20 fighters
- sources: [PROJECT_STRUCTURE](../tools/PROJECT_STRUCTURE.md); [MAINTENANCE_BACKLOG_SOURCE](../archive/tools/MAINTENANCE_BACKLOG_SOURCE.md); [ORCHESTRATION_REFACTOR](../archive/reports/ORCHESTRATION_REFACTOR.md)
- validation: Quand plusieurs fighters forcent les mêmes conditionnels centraux, extraire le besoin démontré en hook/trait/module neutre (hit, défense, outil, route, éveil, mouvement, ressource, projectile, présentation). Préserver contrats et autorité serveur ; aucune réécriture générique anticipée ; vérifier cleanup et snapshots des corps secondaires.
- evidence: 18/10 : [audit incrémental](../archive/audits/2026-10-18-feel-preparation/AUDIT.md). Families/Bodies réutilisés correctement ; nouveau besoin démontré : corps persistant vs proxy consommable. Cleanup/composition initiaux corrigés. M1/M2 sous QA-004, aucun framework ni moteur parallèle.
- outcome: PENDING

## PROG-001 — Arbres et maîtrises — préparer la phase suivante

- status: PARTIAL
- priority: P1
- dependencies: QA-001
- subsystem: progression
- character: ALL
- summary: Arbres par personnage et maîtrises par pratique — architecture préparatoire
- sources: [DEC-024](DECISIONS.md#dec-024--progression-double-et-tournoi-standardisé) ; [Proposition à valider](../systems/PROGRESSION_MASTERY_PROPOSAL.md) ; [demande intégrale](../archive/requests/2026-10-17-progression-mastery-architecture.md) ; [fondation historique](../archive/reports/PROGRESSION_FOUNDATION.md)
- validation: Après validation produit et au bon moment de DEC-021 : identité niveau1 complète, compilation serveur bornée, acquisition/performance séparées, maîtrises qualifiées non spammables et non achetables, profils versionnés migrés sans perte. Trois pilotes Lee/Minato/Temari avant extension aux vingt ; Studio obligatoire. Le livrable architecture seul ne clôt pas le système.
- evidence: Audit Codex b3f8ffb (17/10) : 75 nodes CORE4/35 majeurs/10 stat, validation SkillBuilds et profils V1 réutilisables ; pas de mastery acquise ni host de persistance. Proposition spécialisée livrée (modèle, politiques, risques, trois mini-arbres et étapes), non approuvée. tests/run.sh tenté mais Luau/Lune absents ; aucun nouveau PASS gameplay ni Studio. 13/11 (DEC-038, décision de l’utilisateur) : les arbres deviennent réels pour les huit kits de la bêta ; les points viennent de la maîtrise du kit ; les objets de kit (gourde, poids, tanto) sont des nœuds ; le panneau de l’arbre est sur le roster ; le build du joueur s’applique en duel. Suite `Trees` 9 PASS, `Masters` 9 PASS. Studio à faire. 13/11 (DEC-039) : paliers I, II et III ouverts par la maîtrise (0, 300, 800), un `Tier` par nœud, et le panneau dessiné en paliers et en branches.
- outcome: PENDING
- acceptance: Priorité Claude inchangée : roster V1 et séquence DEC-021. Aucune implémentation autorisée par la proposition. Les chiffres historiques de branche/arbre ne fixent pas le nouveau produit ; pas de remplacement du kit de base par des nodes.

## PROG-002 — Tournoi — budget standard, droits et maîtrises à arbitrer

- status: PARTIAL
- priority: P2
- dependencies: PROG-001, NET-001
- subsystem: progression
- character: ALL
- summary: Budgets de points de compétence actifs en classé
- sources: [DEC-024](DECISIONS.md#dec-024--progression-double-et-tournoi-standardisé) ; [proposition T1/P2](../systems/PROGRESSION_MASTERY_PROPOSAL.md#tournoi-standardisé)
- validation: Même arbre, fighter possédé vérifié serveur, budget temporaire identique, presets tournoi distincts des droits permanents, snapshot verrouillé et aucune puissance payée. Avant code, USER DECISION REQUIRED T1 : catalogue de nodes et conditions de maîtrise prêtés ou gating de pratique conservé ; P2 : budget/format du lancement. Puis flow réel Online/Roblox selon NET-001.
- evidence: SkillBuilds.admit sait valider un budget et les unlocked, mais Online:fight passe aucun kit et ne vérifie pas le roster possédé. Budgets 50/80/100/150 fermé sont config existante, pas nouveau choix produit. Proposition de politique prêtée non validée ; tests headless historiques ne prouvent pas tournoi intégré.
- outcome: PENDING

## PROG-003 — IA à builds de budget cohérents

- status: PARTIAL
- priority: P2
- dependencies: PROG-001, AI-001
- subsystem: ai
- character: ALL
- summary: IA à builds de budget cohérents
- sources: [COMBAT_CONVERGENCE_ONLINE_ROSTER](../archive/missions/COMBAT_CONVERGENCE_ONLINE_ROSTER.md)
- validation: Profils d’IA par budget (débutant ~20–30 SP, moyen ~40–50, difficile ~60–70, boss de tournoi ~80+, légendaire proche du max) au lieu de tricher sur les stats ; utilisables comme outil d’équilibrage
- evidence: 2026-10-16 DEC-012 : ouvert par la mission 2026-10-16 (merge `5c6f3be`) : cinq paliers d’IA par fighter construits uniquement depuis l’arbre (débutant 23–27 SP, moyen 43–46, difficile 65–69, boss 88–95, légendaire 118–132), `Config.AI` inchangé ; `Matches:start(…, options)` validé côté serveur. TECHNICAL PASS. L’IA n’exploite pas encore les nœuds d’entrée pure (cancels, Air Exit)
- outcome: PENDING

## AVATAR-001 — Le ninja du joueur porte le kit d’un prodige

- status: PARTIAL
- priority: P2
- dependencies: PROG-001
- subsystem: progression
- character: ALL
- summary: Le joueur se bat dans son propre avatar Roblox (tout ce qu’il a acheté), avec le kit d’un prodige
- sources: [DEC-036](DECISIONS.md#dec-036--le-ninja-du-joueur-porte-le-kit-dun-prodige-1211)
- validation: (1) kit et corps séparés, chaque prodige rebâti à l’identique (fait) ; (2) pièces de kit marquées (fait) ; (3) l’avatar Roblox de l’utilisateur construit à la taille standard et posé sur le squelette du jeu (`Server/AvatarBody`, test headless), puis chacun des 8 kits joué avec lui dans Studio : animations, pieds, vêtements superposés, accessoires, objets de kit, effets des yeux, clones ; (4) choix sauvegardé dans le profil ; (5) pièces ninja du jeu par-dessus l’avatar. Aucune puissance liée à l’apparence.
- evidence: Décision utilisateur DEC-036 du 12/11. Étapes 1 et 2 dans le code (12/11, `279cc69`) : `Shared/Appearance` (un corps = le look d’un prodige + couleurs), `World.rig(…, worn)` / `World.dress(model, kit, body)` / `World.lookDef` (sans corps, le prodige est son propre def : bâti à l’identique), `World.markKitItems` (gourde et sangle de Gaara, tanto rangé de Kakashi, marque maudite de Sasuke, veines du Byakugan de Neji : attribut KitItem, aucune règle de jeu). TECHNICAL PASS (suite `Appearance`, 5). Pas encore vu dans Studio ; étapes 3 à 5 à faire.
- evidence_addendum_1812: 18/12 nuit (DEV, D1 du CM / P6 du pilote) : le look `default` de `sceneFilm` sortait la tête lisse (`Face` à 0) : il demande le visage classique (Smile, `AvatarBody.DEFAULT_FACE`) et la tête sans visage reçoit la texture de base (`AvatarBody.ensureFace`). TECHNICAL PASS (Avatar 12) ; NATIVE_STUDIO PASS 19/12 après `8e6db474` (la tête du `default` est dynamique et sans visage : le visage classique est posé quand même, vu dans la case du HUD).
- evidence_addendum: 14/11 (Studio, ND-JEU `a8d9fd0`, premier duel d'un nouveau joueur avec Naruto) : le joueur se battait dans le corps du prodige, pas dans son avatar ; console « [AvatarBody] no joint Root ». Roblox construit maintenant les articulations d'un avatar en AnimationConstraint (mise à niveau des articulations), sans Motor6D, et `AvatarBody.fit` refusait tous les avatars. `AvatarBody.motorize` (branche `claude/avatar-articulations`) remet chaque contrainte en Motor6D (pièces et repères de ses attachments) : dans Studio, l'avatar du compte de François (15 contraintes) passe `fit` avec ses 15 articulations. Suite `Avatar` 5 PASS (le nouveau test échoue sans la correction). Studio après la correction (modules poussés à chaud dans la place `a8d9fd0`) : le premier duel se joue dans l'avatar du joueur, qui court et frappe, sans « no joint Root ». Reste : le duel complet et les 8 kits avec l'avatar (pieds, vêtements, objets de kit).
- evidence_corps_1911: 19/11 au soir (François : « vérifie les tailles des persos, les bugs de bandeaux, d'affichage »). Mesuré dans Studio (place LAB, Play, son avatar) :
  - **avant** : l'avatar mesurait 5,10 studs dans Konoha et 5,96 en duel, contre 6,51 pour les prodiges ;
  - **avant, en duel** : 0,20 stud d'air au coude, les pieds 0,16 à 0,25 au-dessus du sol, la tête enfoncée dans le torse (le col de la tenue de Naruto couvrait le visage) ;
  - **avant, le bandeau** : sa plaque passait sur les yeux d'une tête dynamique ;
  - **avant, les tenues** : en Fabric, elles sortaient presque noires sous la lumière du jeu.
- Cause du duel : `AvatarBody.fit` prenait les centres du tableau `World.RIG.parts` comme place du parent. Pour les bras et les jambes, ce ne sont pas ceux que les moteurs imposent.
- Fait :
  - `AvatarBody.grow` met chaque avatar à la taille des prodiges, dans le village et en duel ;
  - `fit` place les pivots là où les moteurs du rig les mettent, et donne au corps les tailles du rig (la tête garde la sienne, posée sur le torse) ;
  - le bandeau est sur le front (entre les yeux et le haut de la tête, d'après les attachements de la tête), en anneau de 8 bandes ;
  - les tenues sont en SmoothPlastic, comme les prodiges.
- Vu après correction (à chaud, dans le même Play) :
  - Konoha : 6,50 de haut, pieds au sol ;
  - duel : 6,37 de haut, pieds au sol, joints comme ceux d'un prodige ;
  - bandeau au-dessus des yeux ;
  - tenue de Naruto orange, col sous le menton.
- Tests : Avatar 7 PASS, Outfit 5 PASS, suite complète 76 PASS.
- Reste : la place reconstruite n'a pas été rouverte dans Studio ; les bandes des avant-bras et des mains, trop épaisses, sont pour l'ANIMATEUR.
- outcome: PENDING

## MASTERS-001 — Le chemin des maîtres (départ, maîtres, maîtrise, achat)

- status: PARTIAL
- priority: P1
- dependencies: PROG-001
- subsystem: progression
- character: ALL
- summary: Un kit sur trois au départ ; chaque autre kit appris auprès de son maître (maîtrise d’un kit lié + duel gagné) ou acheté ; profil sauvegardé
- sources: [DEC-037](DECISIONS.md#dec-037--le-chemin-des-maîtres--un-kit-sur-trois-puis-chaque-maître-apprend-le-sien--on-vend-le-temps-pas-la-victoire-1211)
- validation: (1) serveur et sauvegarde (profil v2, commandes, carte, maîtrise, garde des duels, duel du maître, reçus) testés sans écran ; (2) écran du roster : choix du départ, kits appris et verrouillés, carte des maîtres et ce qui manque, « essayer » à l’entraînement, achat ; (3) écran de résultat : maîtrise gagnée, kit appris ; (4) Studio, puis en ligne avec un vrai compte (DataStore, achat test) ; (5) mesures : temps pour le 2e kit, moment d’achat. Activation sur le feu vert de l’utilisateur.
- evidence: 12/11 : étape (1) faite (`Shared/Masters`, `Server/Progression`, `ProfileSchema` v2, gardes dans `Matches`, `Tournament`, `Online`) ; suite `Masters` 8 PASS. 13/11 (boucle bêta) : étapes (2) et (3) écrites (`Shared/MastersView`, `Client/UI`) : premier kit parmi trois, kits verrouillés grisés avec ce qui manque, barre de maîtrise, bouton du duel du maître, « essayer » à l’entraînement, bouton d’achat quand Roblox vend le kit, ligne de maîtrise et kit appris sur l’écran de résultat ; le kit joué devient le choix du roster ; suite `MastersView` 6 PASS. Allumé dans la configuration (`Enabled`, `Live`), sans produit en vente ; étape (4) à faire dans Studio, publication sur autorisation.
- outcome: PENDING

## HUB-001 — Konoha : le village entre deux duels, les maîtres chez eux

- status: PARTIAL
- priority: P1
- dependencies: MASTERS-001
- subsystem: progression
- character: ALL
- summary: Entre deux duels, le joueur marche dans Konoha avec son avatar. Les maîtres l’attendent chacun chez lui, et le surveillant de la salle de l’examen ouvre le tableau des duels.
- sources: [DEC-038](DECISIONS.md#dec-038--la-boucle-dans-le-monde--konoha-et-la-salle-de-lexamen-les-maîtres-chez-eux-des-arbres-payés-par-la-maîtrise-1311)
- validation: (1) village construit et maîtres posés sur un sol solide (test sans écran) ; (2) Studio : arrivée par la porte, premiers déplacements (course, second saut, toits, échelles), marqueurs, carte du maître et ses boutons, tableau au surveillant, retour devant la salle après un duel ; (3) habillage Blender des bâtiments, de la statue et des visages ; (4) maîtres animés (attitudes propres à chacun) ; (5) mesures : temps jusqu’au premier maître, puis jusqu’au premier duel.
- evidence: 13/11 : `Shared/HubMap`, `Server/Hub` (environ 1 450 pièces, dont 391 solides), `Client/HubClient`, `MastersView.card` ; le roster devient le tableau du surveillant ; le résultat ramène « BACK TO KONOHA ». Suites `Hub` 5 PASS et `MastersView` 7 PASS. Aperçus calculés depuis le code ; pas encore vu dans Studio. 14/11 : l’habillage Blender est confié à l’ANIMATEUR (demande de François) ; contrat [HUB_DRESS](../systems/HUB_DRESS.md) : le village découpé en 34 sortes d’unités (`Server/Hub`), `Client/HubDress` pose les modèles et garde les Parts pour les collisions, `MeshKit` construit `HubMeshData` après les armes, châteaux d’eau solides sur les toits hauts. Suite `Hub` 7 PASS. Aucun modèle livré pour l’instant : le village reste en Parts. Contrôle sans Studio : `tools/hub_layout.luau` écrit la disposition (chaque copie posée comme `Client/HubDress` le fait), `tools/blender/konoha_village.py` assemble le village avec les modèles de l’animateur et en fait des rendus. 14/11 : les joueurs se croisent et se défient dans Konoha : au-dessus de chaque autre joueur, son nom, son kit et sa maîtrise (`Hub.badge`, attributs du joueur) ; E maintenu (manette X) : CHALLENGE, le défi du lobby (carte d’invitation, accepter ou refuser, le choix en ligne) ; NE PAS DÉRANGER se voit et retire l’invite ; le serveur n’accepte qu’un kit appris dans un défi ou une réponse (`Lobby:ownKit`). Suites `Hub` 9 PASS et `Lobby` 9 PASS ; à essayer à deux joueurs dans Studio (Test > Clients and Servers). 14/11 : vu assemblé en rendu, le village paraissait vide ; deux quartiers ajoutés avec les maisons déjà modélisées : les rues du marché à l’est (deux ruelles, une traverse, 24 maisons et boutiques tournées vers leur ruelle, lanternes, arbres) et les résidences de l’ouest (une ruelle, 10 maisons), nommés dans le HUD. Suite `Hub` 10 PASS (aucune maison ne chevauche une autre). 14/11 (13 h 14, François : « les têtes sont moches […] à terme ça sera les champions, on peut mettre le dev aussi et des trucs drôles pour l’instant ») : la falaise a 4 places (`HubMap.Heads`) ; place 1 = l’avatar du créateur du jeu, places 2 à 4 = les 3 derniers vainqueurs du tournoi, chacun sculpté dans la pierre par `Server/ChampionCliff` (liste commune à tous les serveurs : DataStore et MessagingService) ; une tête rigolote de l’animateur (HeadFunny1 à 4) tant qu’une place est vide. Suite `Hub` 12 PASS ; la sculpture d’un vrai avatar est à voir dans Studio, sur la place publiée (un fichier local n’a pas de créateur). 14/11 (ANIMATEUR) : les 34 modèles du contrat livrés (`tools/blender/konoha_models.py` → `HubMeshData` + 29 morceaux, ≈ 116 000 triangles de gabarits, ≈ 2,6 Mo de données) ; rendus dans [konoha-modeles-2026-11-14](../reports/konoha-modeles-2026-11-14/) ; suite `Hub` 7 PASS (chaque nom exporté est posé).  Falaise (ANIMATEUR, 14/11) : `HokageCliff` sans les têtes (contreforts, ressaut, crête cassée, montagnes) et `HeadFunny1..4` en têtes sculptées comme un monument (François : « sois moins enfant »). Pas encore vu dans Studio.
- evidence_addendum: 14/11 (branche `claude/konoha-premier-parcours`) : parcours nouveau joueur corrigé dans le code avant le passage Studio : HUD placé sous la barre Roblox et à l'échelle (`Client/HubLayout`), objectif en titre et lieux (`MastersView.goal`), premier duel signalé après le premier kit, RUN tactile, carte du maître hors des boutons tactiles, focus manette, B/Y/L3. Suites `HubLayout` 6 PASS, `MastersView` 8 PASS. Mesure (5) calculée sur la carte, en ligne droite depuis la porte : Naruto 83 studs (≈ 5 s à pied, 3 s en courant), Lee 202, Sasuke 307, le surveillant 244. Studio : à faire.
- outcome: PENDING

## HUB-002 — Konoha vivante : combattre et apprendre dans le village

- status: PARTIAL
- priority: P1
- dependencies: HUB-001
- subsystem: progression
- character: ALL
- summary: (14/11, François : « que se balader dans la ville ça soit cool, qu'il y ait plusieurs endroits dans la ville, que notre perso puisse combattre, qu'on puisse apprendre. Les maîtres ils sont peut-être pas bien en placement ») Konoha ne doit pas être un couloir entre deux menus : le combat accessible de partout, des lieux qui servent, des leçons jouées chez les maîtres.
- sources: [DEC-038](DECISIONS.md#dec-038--la-boucle-dans-le-monde--konoha-et-la-salle-de-lexamen-les-maîtres-chez-eux-des-arbres-payés-par-la-maîtrise-1311), VISION (« pas de ville ouverte vide », « les menus restent disponibles partout »)
- validation: (1) tests sans écran : les maîtres font face au joueur qui arrive, DUELS ouvre le tableau, le mannequin lance l'entraînement ; (2) Studio : DUELS (bouton, B, R1) depuis la porte, le mannequin du terrain n° 3, les maîtres vus de face en arrivant ; (3) décisions de François : duels des maîtres joués chez eux dans le village, arbre en ligne, leçons jouées ; (4) mesure : temps de la porte au premier combat.
- evidence: 14/11 (audit DEV, mesures Studio, chemins de Roblox depuis la porte) : Naruto, Gaara et Kakashi tournaient le côté ou le dos au joueur qui arrive (67°, 84°, 64°), Lee 35° ; le tableau des duels n'était qu'au surveillant (239 studs, 15 s à pied) ; on ne combat pas dans la ville ; le terrain n° 3 n'avait aucune fonction. Branche `claude/konoha-ville-vivante` : les quatre maîtres tournés vers l'arrivée (moins de 10°), un bouton DUELS en haut à droite avec B (clavier, pas pendant la saisie du chat) et R1 (manette) qui ouvrent le tableau de partout, sauf au-dessus d'une carte ou d'un panneau ; le mannequin du terrain n° 3 : E « TRAIN » lance l'entraînement avec son kit (celui de Lee pour un joueur qui n'en a pas). Suites `Hub` 13 PASS, `HubLayout` 6 PASS, suite complète verte. Vu dans Studio (ND-JEU `a8d9fd0` avec les modules poussés à chaud, clavier, 1334 × 591) : DUELS en haut à droite et « B DUELS » dans la ligne des touches ; B à la porte ouvre le tableau, BACK TO KONOHA ramène à la porte ; Naruto (au loin dans la rue) et Lee font face au joueur qui arrive ; le repère TRAINING « TRY ROCK LEE'S KIT » au-dessus du mannequin, visible sur le terrain seulement. Pas encore vu : R1 à la manette, l'invite TRAIN elle-même. Branche `claude/konoha-duels-au-village` (François : « que notre perso puisse combattre ») : `Config.Hub.VillageDuels` ; un duel demandé depuis la carte d'un maître (premier duel, entraînement avec lui, duel du maître) ou au mannequin se joue chez lui, sans stade : Lee et le mannequin au terrain n° 3 (centre (-136, 10), rayon 34), Naruto dans la rue principale (rayon 34), Neji dans la cour Hyûga (rayon 36) ; les autres maîtres restent au stade tant que leur lieu n'est pas vu (balcon, terrasse, torii, quai). Le serveur ne croit pas le client : le duel ne vient au village que si son avatar est sur place (`Matches.villageSite`) ; le tableau et le tournoi restent au stade ; la revanche et le vrai duel de la première minute restent sur place ; retour à Konoha là où il s'est battu. Suite `FirstMinute` 6 PASS. Vu dans Studio : le premier duel de Lee (consignes puis vrai duel, deux rounds) se joue sur le terrain n° 3 avec l'avatar, contre Minato, Lee qui regarde, la clôture et la salle derrière ; corps tenus à moins de 15 studs du centre ; aucune pièce du village cassée (2 859 avant et après). Restent : le bandeau du duel dit « PRODIGY TOURNAMENT », les autres joueurs qui passent ne sont pas écartés du combat, le retour sur place après le résultat n'a pas été vu (le test sans écran le couvre).
- evidence_addendum: 15/11 (branche `claude/konoha-duels-de-rue`, François : « des 1v1 vraiment comme ça sur la map », « il faudrait que la caméra s'adapte avec tous les bâtiments ») : deux joueurs qui se défient dans Konoha (défi sur le même serveur, `Lobby:pairHere`) se battent dans le lieu libre du village le plus proche d'eux (`HubMap.Streets` : rue principale, terrain n° 3, cour Hyûga ; `Matches:streetSite`, à moins de 260 studs), sans stade, puis repartent chacun de son côté ; un lieu ne tient qu'un combat (`Matches:siteFree`, aussi pour les duels des maîtres) ; loin de tout lieu, ou l'un des deux hors du village : le stade. Les passants ne gênent plus un combat (`Server/DuelQuery` : groupes de collision NinjaWalkers et NinjaDuelRays, ni les corps, ni les rayons, ni les coups ne les touchent). Caméra du duel au village : les murs des maisons et les murailles l'arrêtent comme le mur du stade (elle passe devant et glisse le long), les petits objets s'effacent avec leur modèle 3D (`Camera.solid`, `HubDress.copiesOf`). Bandeau : « STREET DUEL • lieu » ou « KONOHA • lieu » au lieu de « PRODIGY TOURNAMENT » (`UI.stageName`). Suites `Online` 20 PASS, `Hub` 14 PASS, `FirstMinute` 6 PASS, `CameraFeel` 11 PASS, `Lobby` 9 PASS. Studio à deux clients : à faire (ordinateur non relié le 15/11).
- evidence_addendum_2: 15/11 (branche `claude/village-murs-degats`, François : « les bâtiments n'ont pas de mur, pas de physique », « une vraie adaptation avec les dégâts dans les murs ») : chaque pièce solide et debout du village assez grande (murs des maisons, murailles, salle, piliers ; `Hub.forFights`) est un mur où l'on court (NinjaWall) ; les caisses, bancs, barrières, lampadaires, lanternes de pierre et souches cassent (WorldBreakable, chacun sa résistance) ; tout ce qu'un duel a marqué hors de son propre stade est remis comme avant quand le duel finit (`WorldReaction.restore`, appelé par `Matches:destroy` et `Online:teardown`) ; côté client, le modèle 3D d'un objet cassé se cache et la souche ou le tas laissés par le serveur se voient, puis le modèle revient (`HubDress.broken`). Suites `Hub` 15 PASS, `Embodiment` 20 PASS, `Stage` 5 PASS, `Online` 20 PASS, `FirstMinute` 6 PASS. Studio : à voir par François.
- evidence_addendum_3: 15/11 (branche `claude/konoha-echelle`, François : « la taille des personnages, l'échelle de la map […] s'ils sont grands, fait tout un peu plus grand aussi ») : mesure dans le code : un corps de duel fait environ 5,7 studs (prodige) ou 5,2 à 5,5 (avatar aux échelles standard), un étage du village 8 studs, une porte 6,4 × 3,6. Le village est maintenant 1,3 fois plus grand (`HubMap.Scale`) : positions, lieux, maîtres, lieux de duel et rayons (`HubMap.applyScale`), et tout le décor construit (`Hub.scaleVillage` : pièces, habillage 3D, murailles en segments, lumières, panneaux, textures) ; un étage fait 10,4 studs, une porte 8,3. Les corps gardent leur taille ; la course dans le village passe de 30 à 36. Suites `Hub` 15 PASS (maîtres sur le sol et hors des murs, à la nouvelle échelle), `FirstMinute` 6, `Online` 20, `HubLayout` 6, `Lobby` 9 PASS. Studio : à voir par François.
- evidence_addendum_4: 15/11 (branche `claude/konoha-ruelles`, François : « la carte est à refaire avec des vrais quartiers, plus de place un peu pour se battre, mais quand même dans des espaces resserrés ») : un nouveau quartier, les ruelles (`Hub.alleys`), entre le mur des Uchiha et le marché : une ruelle de 7 studs entre deux rangées de 6 petites maisons à deux étages (modèles des quartiers rétrécis à leur taille), une cour au milieu (environ 58 × 37) avec des caisses à casser et un banc, un passage derrière le marché ; lieu nommé « THE BACK ALLEYS ». Cinq nouveaux lieux de 1v1 dans la rue (`HubMap.Streets`) : la place (rayon 28), une rue du marché (26), la cour des ruelles (24), la ruelle (20), la rue des résidences (24), en plus des trois lieux des maîtres ; dans une rue, les deux combattants partent le long de la rue (`axis`, `start` ; `Matches.startOffset`, aussi entre les rounds et en ligne) et repartent par ses deux bouts. Suites `Hub` 15 PASS (chaque lieu et ses deux départs sur un sol libre, 12 maisons des ruelles qui sont des murs), `Online` 20 PASS (une rue du marché : départs le long de la rue), `FirstMinute` 6 PASS. Studio : à voir par François.
- evidence_addendum_5: 26/11, DEC-055 (François : « qu'on puisse utiliser nos attaques et tout quand on se balade, ça y est pas » ; choix : « le coup lance le duel ») : la suite de ce ticket est **un seul corps**. Le corps qui se promène est celui qui se bat. Coups, techniques et outils marchent partout dans Konoha, l'ultime seulement en combat. Mannequins, objets, voyous et prodiges se frappent, et le premier coup sur un joueur est un défi sans dégâts : s'il riposte ou accepte dans les 5 s, le 1v1 démarre sur place sans écran. Doc projet `claude/passe-commune-3-tournoi-otsutsuki-2026-11-26`.
- evidence_addendum_6: 26/11 nuit (DEV) : phase 1 faite. `Shared/HubFight` (coups : enchaînement de 3, lourd, en l'air, esquive, garde ; débit borné par le serveur ; défi : riposte dans les 5 s, 10 s entre deux défis des mêmes), `Server/HubFight` (le coup arrive sur ce qu'il y a devant lui : joueur → défi ou riposte qui lance le 1v1 sur place par le salon, voyou, prodige, bandit, Ōtsutsuki, mannequin, objets du village qui cassent et reviennent), `Client/HubFightClient` (touches clavier et manette, le clic droit glissé reste la caméra), `HubBody` (le corps joue le clip du kit, vu par tous) ; `HubFight.spec` 8 PASS. Vu en jeu : enchaînement de Lee, caisse cassée, voyou frappé → son combat (sans kit : à mains nues, corrigé). Pas vu : défi entre deux clients, esquive et garde. Reste (phase 2) : techniques et outils dans la rue, duel par le coup sans écran de choix, passants autour de l'anneau.
- evidence_addendum_7: 18/12 nuit (DEV, pilote du CM « WATCH THE WALL », INBOX-CM-PILOTE-RUELLE-20261218, [DEV.md](../reports/cm-pilote-ruelle-2026-12-18/DEV.md)) : P1, un corps projeté vers une maison à 30 studs/s ou plus (K.O. : 20) entre dans le trou qu'il ouvre, le trou grandit à 5,6 studs, le corps y reste 1,15 s puis retombe devant, un K.O. y reste (`Brawler.through`, `WorldReaction.widen`) ; P4, un coup en course dont la cible passe derrière lui (AfterImage) court au bout de sa course et perce la maison devant ; P3/P5, `sceneFilm` `say` (la bulle de manga du jeu) et places de départ `at`, `toward` en tableau JSON. TECHNICAL PASS (WallCombat 15, SceneFilm 9, planche de mesures) ; NATIVE_STUDIO PASS 19/12 (Claude, `BackAlley` : P3 bulle filmée, P4 mur percé 5/6, P1 vivant et K.O. dans le trou après ancrage de la racine `81c2135f`, P5 après `010acf32`) ; HUMAN_VISUAL PENDING.
- evidence_addendum_8: 19/12 (DEC-057, passe commune 5 ; François : « le kit à tout moment », « rien à faire ») : DEV, les techniques 1 à 4 et la charge de chakra en balade sur des cibles autorisées (mannequins, racketteurs, cibles des défis ; un joueur touché, c'est une provocation), l'ultime réservé au duel ; des activités qui s'enchaînent : poste d'entraînement chez chaque maître, route de toits nord vers un rival, bandes de racketteurs, sommet de la falaise. Références : Ninja Time (attaques, garde et jutsus partout).
- evidence_addendum_9: 19/12 (DEV, TECHNICAL, commit 246f8c21 ; Studio pas encore) : les quatre techniques du kit dans la rue (touches 1 à 4) et la charge de chakra (Z, L2). `Shared/HubFight.tech` dérive de `Shared/Fighters` ce qu'est chaque technique à l'œil (lancée loin, ruée sur la cible, coup devant lui, sur lui), sa portée, sa recharge, son prix ; l'ultime reste au duel. Le serveur accorde et paie (`Server/HubFight.technique`, réserve du kit, 4 fois plus vite chargée ; attributs `NinjaStreetChakra`, `NinjaStreetChakraMax`). Le corps joue les clips de la technique, les autres aussi ; l'éclair prend la couleur de l'élément. Un poteau d'entraînement près de chaque maître (au pied du perchoir d'Itachi et de Gaara) : quatre techniques dessus en 25 s = l'exercice, payé en maîtrise (`Solo` drill, 30, dans la part du jour). Tests : `HubFight.spec` 20 PASS, `HubLeap.spec` 7 PASS. Reste : l'écran (cases des techniques, jauge de chakra, boutons tactiles : DESIGN), l'aura de charge et les effets de technique dans la rue (ANIMATEUR), NATIVE_STUDIO, les autres activités du plan (route des toits au nord, bandes de voyous, sommet de la falaise).
- evidence_addendum_10: 25/12 (DEV, TECHNICAL et NATIVE_STUDIO ; François : « qu'on puisse déclencher un combat en patatant quelqu'un ») : un coup de poing à un rival ou à un maître lance le combat, un passant recule et finit par être défendu par un rival (`Server/HubFight.open`, `defend`). Les techniques fermées portent un cadenas dans la rue comme au combat, par une seule règle (`Hub.shut`). Détail : CURRENT_STATE, 25/12. Reste : deux vrais joueurs, et les passants au niveau du cuisinier (ANIMATEUR).
- evidence_addendum_11: 27/12 (DEV, TECHNICAL) : un duel dans la rue est vu par ceux qui passent, « spectateurs à l'écart » (DEC-047). Avant, l'écran d'un promeneur posait un seul des deux, en promeneur ; l'autre glissait sans pose, aucun coup ne se voyait. `Server/Onlookers` raconte au promeneur le duel le plus proche (`Matches:view`, `Shared/Wire`, 3 Ko/s) ; `Client/Onlooker` le donne à `Client/Presentation`, sans rien de plein écran ; `HubBody.fighters` pose les autres. `tests/Onlookers` : 8 PASS, 49 fautes voulues. Après lundi : qui laisse la carte de fin de son duel ouverte garde le lieu (`Matches:siteFree` compte « Result »), et l'Ōtsutsuki n'en a qu'un pour tout le serveur ; la ligne d'un joueur parti n'est jamais rendue (`Matches.nextLane`), les stades s'éloignent de 520 studs à chaque arrivée : sans effet avant quelques centaines d'arrivées sur un même serveur. Reste : deux clients dans Studio (tour du DEV), un téléphone.
- outcome: PENDING

## INSPI-001 — Les inspirations : le premier choisi comme un starter

- status: PARTIAL
- priority: P1
- dependencies: MASTERS-001, HUB-001
- subsystem: progression
- character: ALL
- summary: (DEC-041) Les prodiges sont des inspirations de l'âge du joueur, pas des sensei. Le premier se choisit comme un starter parmi Naruto, Sasuke et Lee, avec un trait drôle chacun. Chacun mène ensuite au suivant.
- sources: [DEC-041](DECISIONS.md#dec-041--des-inspirations-pas-des-maîtres--le-premier-choisi-comme-un-starter--larme-du-ninja-à-soi-1411)
- validation: (1) tests sans écran : textes, lieux, humeurs ; (2) Studio : les trois à la porte dans leur humeur, la carte de chacun, le choix, leur retour chez eux, puis le premier duel ; clavier, manette, téléphone ; (3) clips d'humeur de l'ANIMATEUR.
- evidence: 14/11 (branche `claude/inspirations-starter`) : `Shared/Inspirations` (titre, trait, « with him ») ; textes de Konoha, de la boutique et du résultat passés de « master » à « inspiration ». Les cartes côte à côte du premier essai sont retirées (François, 21 h 49 : « c'était pas des fiches ») : pour un nouveau joueur, les trois attendent ensemble juste après la porte (`HubMap.Welcome`), déplacés sur son seul écran (invites locales), chacun dans son humeur (`Client/HubMoods`, poses de code en attendant les clips `Mood.<kit>` de l'ANIMATEUR) ; sa carte montre le trait drôle et HE'S MY INSPIRATION ; une fois le choix fait, ils rentrent chez eux. Suites `MastersView` 8 PASS (lignes, lieux, humeurs sans membre cassé), `HubLayout` 6 PASS. Studio : à faire.
- outcome: PENDING

## WEAPON-002 — L'arme du ninja : choisie, achetée, avec ses propres coups

- status: OPEN
- priority: P1
- dependencies: INSPI-001, SHOP-001
- subsystem: combat
- character: ALL
- summary: (DEC-041) Une arme vue dans Naruto, choisie et achetée par le joueur, indépendante du kit, avec ses coups et ses animations, à puissance égale.
- sources: [DEC-041](DECISIONS.md#dec-041--des-inspirations-pas-des-maîtres--le-premier-choisi-comme-un-starter--larme-du-ninja-à-soi-1411)
- validation: (1) catalogue et équité (dégâts, portée et temps comparés aux coups du kit) ; (2) modèles et coups de l'ANIMATEUR ; (3) Studio : chaque arme sortie et utilisée en duel ; (4) produits Robux créés par l'utilisateur.
- evidence: 14/11 : décision prise ; rien de construit.
- outcome: PENDING

## VERSUS-001 — La maîtrise contre des joueurs, le build en ligne à budget égal

- status: PARTIAL
- priority: P1
- dependencies: MASTERS-001
- subsystem: progression
- character: ALL
- summary: (DEC-040) La maîtrise se gagne d'abord contre d'autres joueurs et en gagnant des tournois. En ligne, chacun choisit ses nœuds avec le même budget de points.
- sources: [DEC-040](DECISIONS.md#dec-040--la-maîtrise-se-gagne-contre-des-joueurs--en-ligne-même-budget-pour-tous--le-joueur-arrive-sans-tenue-et-shabille-en-ninja-1411)
- validation: (1) tests sans écran : un duel en ligne décidé paie chaque siège une fois, deux fois un duel contre l'IA ; champion et finaliste payés ; (2) build en ligne : budget, choix, refus au-delà ; (3) Studio à deux clients (Test > Clients and Servers) : écran de résultat de chacun ; (4) réglage du budget en jouant.
- evidence: 14/11 (branche `claude/maitrise-joueurs-tournois`) : avant, un duel en ligne ne rapportait ni maîtrise ni Ryō, et le Ryō du champion était marqué « soon ». `Masters.Gain.Versus` (×2), `Champion` 150, `Finalist` 60 ; `Progression.versusEnded` et `Progression.cupEnded` ; `Matches:roundOver` paie chaque siège présent d'un duel en ligne décidé (pas sur un abandon) et l'écran de résultat de chacun le montre ; la carte du champion affiche le bonus ; la boutique ne dit plus « soon ». Suites `Masters` 9 PASS, `Online` 19 PASS, `Tournament` 8 PASS. Build à budget égal : à faire. 27/12 DEV (TECHNICAL) : un duel que l'autre fuit paie celui qui reste comme une victoire, s'il a été joué (une manche, ou 20 s et un coup porté) ; `Online.fought`, `Matches.paySeat`, `tests/VillagePeople`.
- outcome: PENDING


## STYLE-001 — Son ninja : l'avatar sans tenue, les pièces ninja, les tenues des maîtres

- status: PARTIAL
- priority: P1
- dependencies: AVATAR-001, SHOP-001
- subsystem: progression
- character: ALL
- summary: (DEC-040) Le joueur garde le corps, le visage et les cheveux de son avatar Roblox, sans ses vêtements ni ses autres accessoires. À sa première arrivée, il choisit une tenue ninja simple. La boutique vend les tenues des maîtres sur son avatar, des tenues inventées et des sortes de kunai et de shuriken.
- sources: [DEC-040](DECISIONS.md#dec-040--la-maîtrise-se-gagne-contre-des-joueurs--en-ligne-même-budget-pour-tous--le-joueur-arrive-sans-tenue-et-shabille-en-ninja-1411)
- validation: (1) tests sans écran : retrait des vêtements, pièces soudées sans collision, carte et cycle ; (2) Studio : arrivée sans vêtements, carte YOUR NINJA à la première arrivée, chaque pièce vue sur l'avatar, tenue d'un maître achetée et portée, même tenue en duel ; (3) modèles Blender de l'ANIMATEUR (pièces et tenues des maîtres, kunai et shuriken) ; (4) maquette de la carte par la session DESIGN.
- evidence: 14/11 (branche `claude/tenue-ninja`) : `Server/Outfit` (`strip` : vêtements, chaussures et accessoires retirés, cheveux gardés ; `wear` : pièces de tissu taillées sur chaque partie du corps, soudées, jamais heurtées) ; Konoha charge l'avatar sans vêtements aux échelles standard (`LoadCharacterWithHumanoidDescription`), le duel aussi (`AvatarBody.prepare`) ; `Shared/Shop` : emplacements set/top/bottom/arms/feet, 14 pièces gratuites, 8 tenues de maîtres (6 en Ryō, Itachi et Minato en Robux « SOON ») ; `Client/OutfitPanel` (carte YOUR NINJA à gauche, caméra face à lui, s'ouvre seule tant qu'il n'a pas de haut) ; onglet STYLE avec MY NINJA. Suites `Outfit` 3 PASS, `Shop` 7 PASS. Pièces en tissu taillé en attendant les modèles de l'ANIMATEUR. Studio : à faire.
- evidence_addendum: 14/11 (branche `claude/tenue-modeles`, sur la PR #111 de l'ANIMATEUR) : les pièces modélisées remplacent le tissu sur chaque écran. `Client/OutfitDress` voit chaque tenue posée par le serveur et construit une fois chaque modèle (`MeshKit.build`, maillage cuit en contenu, rien à envoyer). Chaque pièce est mise à l'échelle de la partie du corps (taille / `Ref`), soudée au décalage mis à l'échelle et peinte par le slot de l'objet (couleurs ajoutées : Lee `Wrap`, Minato `Coat`, `Flame`, `Vest`). Les pièces de tissu du serveur sont cachées sur cet écran seulement et restent le repli (sans maillage, ou si la construction échoue). Le serveur bâtit la tenue entière avant de la poser. Suites `Outfit` 4 PASS, `OutfitMeshes` 3 PASS. Studio : à faire.
- evidence_addendum_2: 15/11 (branche `claude/tenues-calage`, François : « les tenues ne s'adaptent pas aux personnages ») : les 210 pièces modélisées ont été mesurées contre leur partie du corps. Les pans de manteau et de robe (Minato, Neji, Gaara) pendent des hanches (LowerTorso) sur environ quatre fois leur hauteur. Mis à l'échelle par les hanches seules, ils sortaient 1,5 à 2,5 fois trop longs et d'autant trop bas sur les avatars aux hanches plus épaisses que les 0,4 standard, c'est-à-dire la plupart des bundles. Désormais, la partie au-dessus du bas des hanches suit les hanches, et la partie en dessous suit les jambes (`OutfitDress.place`, `legScale`). Même règle pour le pan de tissu du serveur (`Outfit.legScale`). Suite `Outfit` 5 PASS. Le reste des pièces (manches, jambes, pieds, col) suit déjà sa partie. Studio : à voir par François sur plusieurs avatars.
- outcome: PENDING


## UIDA-004 — Le HUD de duel v3 : cases de manga, pinceau, parchemins

- status: PARTIAL
- priority: P1
- dependencies: STYLE-001, SHOP-001
- subsystem: interface
- character: ALL
- summary: (DESIGN, principe validé par François le 14/11 à 22 h 49, planches Mix-Duel et Mix-DuelPhone) Pas de bulle en plein combat ; une case par combattant en haut ; la vie en trait de pinceau (crème pour toi, rouge pour l'adversaire, traîne rose) ; le chakra en trait bleu fin ; les techniques en parchemins sur une corde qui brûlent par le bas en recharge ; l'ultime en parchemin rouge ; retirés : sous-titre kit/maîtrise, nom du tournoi, crans d'ultime en double, aide des mudras, grand compteur de combo.
- sources: [PR #117](https://github.com/francoisdebono8-rgb/roblox-dev/pull/117) ; maquettes du DESIGN dans le projet claude.ai « ninja duel », `claude/hud-duel-v3-facecam-parchemins-2026-11-14.md`
- validation: (1) test sans écran : états du HUD (sous-titres, couleurs par côté, parchemins) ; (2) Studio PC et téléphone : lisibilité sur la scène, parchemin qui brûle, R1 à la manette ; (3) avis de François.
- evidence: 15/11 (branche `claude/hud-duel-v3`) : le médaillon devient une case d'encre bordée de papier, inclinée ; plus de plaque sombre derrière ; vie crème (toi) et rouge (lui), traîne rose, sans reflets ni dégradés ; crans d'ultime retirés ; sous-titre du kit masqué (seul le nom du joueur adverse en ligne reste) ; nom du tournoi masqué en combat (l'intro garde le lieu) ; grand compteur de combo masqué ; liste des mudras visible seulement quand on tient la page des sceaux ; techniques en parchemins crème sur une corde, touche sur un sceau rouge, mots en Builder Sans encre, coût en bleu, recharge carbonisée avec une ligne de braise. Suites `Online` 19 PASS, `Identity` 57 PASS. Studio : à faire.
- evidence_addendum: 15/11 (branche `claude/face-cam-ultime`, François : « on peut pas avoir une image animée du visage ? ») : face-cam en direct (`Client/FaceCam`) : un ViewportFrame filme une copie de la tête (cheveux, accessoires, haut du torse) déplacée à chaque image là où est la vraie, depuis un objectif devant la poitrine ; le visage Roblox d'un avatar (décalque) s'affiche tel quel ; les yeux et la bouche des prodiges (SurfaceGui, que le ViewportFrame ne dessine pas) sont recopiés en 2D par-dessus, à leur place vue par l'objectif, avec leur inclinaison, et leur dessin (paupières, regard, bouche) est recopié 24 fois par seconde ; un œil tourné à l'opposé se cache ; sans tête, l'initiale revient. Parchemin rouge de l'ultime en tête de corde : sombre, il se remplit de rouge par le bas (pourcentage), puis READY avec sa touche (Y, R1 + L1) et une braise sur le bord. Suites `FaceCam` 3 PASS (parties filmées, projection, regard, inclinaison, recopie), `Online` 20 PASS (parchemin d'ultime), `Identity` 57 PASS. Studio : à voir par François.
- remaining: pictogrammes des techniques (pas de kanji, refusés par François le 14/11 : les noms restent jusqu'aux icônes du DESIGN) ; images de la PR #114 (parchemin, bord brûlé, cadre encré : envoi sur Roblox depuis Studio).
- outcome: PENDING


## SHOP-001 — La boutique et le Ryō

- status: PARTIAL
- priority: P1
- dependencies: MASTERS-001, HUB-001
- subsystem: progression
- character: ALL
- summary: Le Ryō se gagne en jouant et achète des apparences. Les Robux achètent du temps, du statut et des apparences rares. La boutique a 5 onglets. Les apparences d’armes se voient en duel, et le bandeau est porté sur l’avatar.
- sources: [DEC-039](DECISIONS.md#dec-039--la-boutique-le-ryō-et-les-paliers-de-larbre-1311)
- validation: (1) catalogue, profil v3, gains de Ryō, achats, reçus, apparences dans le duel, bandeau (test sans écran) ; (2) Studio : les 5 onglets, l’achat et le port d’une apparence, le kunai et la gourde peints en duel, le bandeau dans Konoha ; (3) produits et passes créés par l’utilisateur sur Roblox, puis achat test ; (4) prix réglés avec les mesures.
- evidence: 13/11 : `Shared/Shop`, `Client/ShopPanel`, `Server/Headband`, `ProfileSchema` v3, `Progression` (Ryō, apparences, reçus), `Effects.paint`. Suite `Shop` 6 PASS. Rien n’est encore vendu en Robux (identifiants à 0). 14/11 : signalement d’un lecteur sur la PR #84 (fenêtre étroite ou portrait, 390 × 844 : le plancher d’échelle 0,4 mettait le CLOSE de la boutique et de l’arbre hors de l’écran). Corrigé : `UI.kit.fitScale` (la carte tient toujours dans la fenêtre), grande croix de coin sous 0,6, B de la manette ferme ; même plafond pour la liste des joueurs, la feuille des contrôles, la carte du champion et le bandeau du spectateur. Suite `Shop` 7 PASS (8 tailles de fenêtre). Lisibilité en portrait : à juger dans Studio.
- evidence_addendum: 14/11 (branche `claude/konoha-premier-parcours`) : un nouveau joueur prend son premier kit depuis la boutique (TAKE IT, avec le lieu du maître) ; la boutique et l'arbre donnent le focus à la manette et le rendent à la fermeture. Suite `Shop` 7 PASS (le premier kit pris depuis l'onglet KITS). Studio : à faire.
- outcome: PENDING


## UIDA-003 — La DA v3 (planche de manga) sur les écrans du jeu

- status: PARTIAL
- priority: P1
- dependencies: STYLE-001, SHOP-001, HUB-001
- subsystem: interface
- character: ALL
- summary: (DESIGN, validée par François le 14/11 à 22 h 35) Les écrans deviennent une planche de manga : papier #FFFDF8, encre #141011, un seul rouge #C3121D. Bangers pour les titres, Builder Sans pour ce qu'on lit pour agir, Cartoon pour les voix. François, le 15/11 : « c'était toujours les cadres IA ».
- sources: [PR #115](https://github.com/francoisdebono8-rgb/roblox-dev/pull/115) ; maquettes du DESIGN dans le projet claude.ai « ninja duel », `claude/da-v3-mix-manga-registre-polices-2026-11-14.md`, `claude/konoha-boutique-style-da-v3-2026-11-14.md` (Mix-KonohaWalk, Mix-Konoha, Mix-Shop)
- validation: (1) tests sans écran : états des boutons de la boutique, Ryō manquants, figure des tenues, mise en page du HUD de Konoha ; (2) Studio, PC et iPhone 14 : HUD de Konoha sur la ville, bulle d'une inspiration, boutique (5 onglets et marché), carte de résultat ; (3) avis de François.
- evidence: 15/11 (branche `claude/da-v3-konoha-boutique`) : HUD de Konoha (étiquette papier du lieu, bande d'encre NEXT soulignée de rouge, Ryō sur papier, DUELS à l'encre avec la touche B, SHOP rouge) ; carte d'une inspiration en bulle de manga (police des voix), nom sur une étiquette noire « NOM · INSPIRATION », bouton grisé quand il ne fait rien, LATER au lieu de X ; boutique en page de papier (onglets en bande d'encre, Ryō écrits 1,250, cartes papier cerclées d'encre, WORN rouge, OWNED noir, tenues des maîtres dessinées à leurs couleurs, « You need X more Ryō — win duels to earn them. ») ; la carte de la maison (résultat, contrôles, file, tuto, joueurs, tournoi, arbre) devient une case d'encre bordée de papier avec un trait de pinceau rouge. Suites `Shop` 8 PASS, `HubLayout` 6 PASS, `Hub` 13 PASS. Studio : à faire (ordinateur non relié le 15/11).
- evidence_addendum: 15/11 (branche `claude/arbre-da-v3`) : l'arbre de maîtrise devient une page de papier comme la boutique : titre à l'encre souligné de rouge, jauge de palier rouge, points sur une étiquette papier, fiche du nœud sur papier cerclé d'encre ; un nœud actif est une bande d'encre aux mots crème, un nœud appris et éteint est cerclé d'encre, à apprendre est rouge, le reste en gris ; le nœud choisi cerclé de rouge ; un objet de kit cerclé de rouge ; bouton : apprendre en rouge, allumer à l'encre, éteindre sur papier. Suite `Shop` 8 PASS (l'arbre en papier). Le HUD de duel v3 est l'entrée UIDA-004.
- evidence_addendum_2: 15/11 (branche `claude/boutique-apercu`, maquette Mix-Shop : « à gauche, ton avatar portant la tenue survolée ») : dans l'onglet STYLE, la colonne de gauche montre une copie immobile de l'avatar du joueur (`Client/StylePreview`, sans ses scripts ni sa tenue) ; la tenue pointée dans la grille (souris sur la carte, sélection à la manette) est posée sur la copie avec les mêmes pièces modélisées qu'en jeu (`OutfitDress.wear`) ; rien n'est acheté ni porté en pointant. Suite `Shop` 9 PASS. Images de la PR #114 intégrées au dépôt (`assets/ui`).
- remaining: envoi des images de la PR #114 sur Roblox (Studio ou ordinateur relié) puis leur emploi (papier, bords d'encre, tampons) ; pictogrammes des techniques (DESIGN).
- outcome: PENDING

## METH-001 — Méthode SyphoDev installée pour toutes les discussions

- status: IN_PROGRESS
- priority: P1
- dependencies: NONE
- subsystem: outillage
- character: ALL
- summary: (François, 19/11 : « regarde ces vidéos et applique exactement ce qu'ils font ; tous les détails doivent être retenus : les animations, l'IA qui teste sans faire 8000 essais, les API, les VFX ») Les skills et agents libres de SyphoDev sont dans `.claude/`, leurs `LOCAL.md` sont remplis pour Ninja Duel, l'outillage cloud vient de `tools/syphodev`, la route d'animation joint-space tourne sur le squelette du jeu (rig.json vérifié par `tests/run.sh`) et le guide est écrit (`docs/tools/METHODE_SYPHODEV.md`, RUNBOOK § 4 bis).
- sources: [METHODE_SYPHODEV](../tools/METHODE_SYPHODEV.md) ; [vidéo animations](https://www.youtube.com/watch?v=dlx_kf6jT08) ; [vidéo jeu de capture](https://www.youtube.com/watch?v=jJtZmZ3Hz9k) ; [tutoriel complet](https://www.youtube.com/watch?v=afuKhenJldY) ; [SyphoDev-yt/roblox-ai-skills](https://github.com/SyphoDev-yt/roblox-ai-skills)
- validation: (1) contrôle d'installation du skill de setup : portes de code, prouveur de carte, vérificateur UI, Blender cloud et Mac ; (2) une animation du jeu passe toute la route (chiffres, images, GIF, export AuthoredClips) ; (3) preuve dans Studio par le MCP : clip joué à sa durée, parties à moins de 0,0001 stud du rendu, jambes ; (4) chaque discussion s'en sert sur sa prochaine tâche.
- evidence: 19/11 (branche `claude/methode-syphodev`) : 4 portes vertes sur un projet `roblox-code` neuf (Rojo 7.6.1, Lune 0.8.9, Selene 0.29.0 avec la bibliothèque Roblox portée, StyLua 2.3.1) ; `prove.py minimal` WARN (P11 seul, attendu) ; `coin_hud` 0 échec ; Blender 5.2.3 en `bpy` dans le cloud et sur le Mac par le MCP Blender. Direct du droit `examples/cross.json` en 4 passes : pieds qui glissaient de 0,41 stud → 0 ; poing passé de la poitrine (y 3,63) au menton (y 4,64) ; garde trop ouverte (x 2,12) resserrée par un balayage chiffré de 36 essais en 30 s sans rendu ; 4 triangles de main dans le torse → 0 ; rendu de 32 images en 15,3 s sur le Mac, planche et GIF relus. Constat en passant : les centres de `World.RIG.parts` ne sont pas ceux que la chaîne des Motor6D impose en jeu (bras 0,38 plus haut, pieds 0,25 plus bas), à relier au bandeau mal placé (liste du 15/11).
- evidence_addendum: 19/11, preuve dans Studio, faite par l'IA avec le MCP officiel (ND-DEV construit du commit, ouvert par File > Open from File, Play) :
  - un vrai combattant (`World.rig`) joue le direct du droit avec le décodeur du jeu (`AuthoredMotion`) ;
  - durée 0,5 s, égale à la durée d'auteur ;
  - parties à 0,000057 stud au pire du calcul sur le corps lu dans Studio (`rig_prodigy.json`), soit la même parité que la vidéo (moins de 1/10 000) ;
  - contre `World.RIG`, 0,21 stud : `Looks.form` resserre les épaules (C0 ±0,84 au lieu de ±1,05) et monte la tête (Neck 1,05 au lieu de 0,9) sur les prodiges, alors que les avatars gardent `World.RIG`. Le même clip ne tombe donc pas au même endroit sur un prodige et sur un avatar. C'est à relier au bandeau mal placé et à la taille qui change (liste du 15/11).
- evidence_jeu_actuel: 19/11 au soir (François : « tu l'intègres au jeu actuel… vérifie que tout ce qui est déjà en place… faut peut-être l'adapter »), détail au § 15 du guide :
  - #127, les 862 clips audités : boucles 89 → 1 et sauts d'une image 114 → 48 ; passes dans `clips_to_luau.py`, porte `SyphoClips` ;
  - #128, l'eau du lac remise dans son trou : vu dans Studio, état `Swimming` ;
  - #129, Selene sur `src/` : un vrai bug corrigé (vitesse de la pose du mur), porte `SyphoLint` ;
  - prouveur de carte sur Konoha (`konoha_prove.py`) : 341 toits sur 348 en marchant, 6 en courant, aucun piège, aucune pièce flottante ni face qui scintille ;
  - sonde UI (`ui_probe.luau`) sur iPhone 13 : DUELS et SHOP à 42 px, contours mélangés, demandé au DESIGN ;
  - triangles comptés : village 722 752 posés, maisons à 3 400–6 500 contre un repère de 800 ;
  - sons : tous se chargent.
- remaining: (jeu actuel) ANIMATEUR : mains dans la tête en garde, Lion.Sweep et Lion.VaultKick sous le sol, sauts sur plusieurs images, VFX à l'arrêt sur image par phase, triangles des maisons ; DESIGN : cibles tactiles et contours du HUD de Konoha ; DEV et ANIMATEUR : un ou deux squelettes (World.RIG ou Looks.form) ; test des jambes sur une garde ou un idle ; étapes de François (§ 13 du guide : permissions MCP pour Open Cloud, comptes Hugging Face et Cloudflare, packs VFX) ; premier lancement VFX sur le Mac ; usage par l'ANIMATEUR et le DESIGN.
- outcome: PENDING

## METH-002 — Moins de tokens par demande, sans perdre en qualité

- status: IN_PROGRESS
- priority: P1
- dependencies: NONE
- subsystem: outillage
- character: ALL
- summary: (François, 31/12, DEC-072) Réduire nettement ce que consomme chaque discussion et le temps des contrôles, en améliorant ce qui existe. Fait par le DEV le 31/12 : l'arrivée en une commande, la rotation des documents, les instructions allégées, les règles « Ce qui coûte », la reprise des preuves, les liens entre modules et le chemin d'un geste à la demande. Reste à chaque métier **une** amélioration, à faire quand il touche à son domaine, jamais avant la bêta (liste dans `remaining`).
- sources: [brief de François](../archive/requests/2026-12-31-optimisation-consommation-ia.md) ; [audit et mesures](../reports/optimisation-ia-2026-12-31/AUDIT.md)
- validation: (1) arriver coûte moins de 15 000 caractères et `check_project_docs` échoue si un document déborde ; (2) aucune ligne perdue dans une rotation ; (3) un essai repris n'a rien lu de changé (`tools/test_dev_outils.py`) ; (4) sur trois tâches réelles après le 31/12, le nombre d'appels et la part d'utilisation notés dans le rapport, contre celles d'avant.
- evidence: TECHNICAL, 31/12 (`f9cd0cad`) : mesures dans le rapport ; contrôle complet en 58 s au lieu de 23 min ; le jeu construit est identique (`runtimeFingerprint` `66f9bb55eb3c`) ; la suite passe aussi comme le 2/1/2027.
- remaining: ANIMATEUR : `audit_clips.py` sur les seuls gestes changés, puis les rendus gardés par empreinte (export, squelette, vue). OUTILLEUR : OutfitCheck sur le corps unique (les maillages au lieu des boîtes), et ses poses choisies par la tenue changée. DESIGN et DEV : `tools/ui/dessine.py` sur les seules pages touchées. CM : un index des prises (scène, version, instant fort) tiré des journaux de tournage. DEV : trier les 108 tickets ouverts après la bêta, beaucoup datent d'octobre.
- outcome: PENDING

## STORY-001 — Le tournoi de l'Ōtsutsuki : une petite histoire en chapitres de combat

- status: REJECTED
- priority: P1
- dependencies: HUB-002
- subsystem: progression
- character: ALL
- summary: (François, 26/11 : « une espèce de petite histoire quand même, sans en faire un jeu d'histoire, c'est clairement un jeu de baston » ; choix : le tournoi de l'Ōtsutsuki) Du bandit de la forêt à la finale contre l'Ōtsutsuki : l'invitation à la porte, les 8 sceaux (les défis de rue des prodiges), l'Examen, la finale en deux manches, puis le retour de l'Ōtsutsuki chaque week-end. Chaque chapitre est un combat ; 2 à 4 bulles de manga qu'on peut passer ; le HUD montre le chapitre et la prochaine cible.
- sources: [DEC-055](DECISIONS.md#dec-055--passe-commune-3--le-tournoi-de-lōtsutsuki-un-seul-corps-un-village-qui-sonne-2611-21-h-33), [DEC-053](DECISIONS.md#dec-053--le-cm-ne-fait-plus-quune-série--my-avatar-vs-the-8-2411-13-h-28), doc projet `claude/passe-commune-3-tournoi-otsutsuki-2026-11-26`
- validation: (1) tests sans écran : chapitres dans le profil, sceaux, finale débloquée par l'Examen ; (2) Studio : le chemin de la forêt à la finale joué sans menu qui téléporte ; (3) l'Ōtsutsuki jouable en boss, son ultime vu ; (4) François joue la finale.
- evidence: 26/11, état de départ (déduit du code) : la forêt, le bandit et la création à la porte sont jouables (passe 2) ; les 8 défis de rue et STUDENT OF THE EIGHT existent (DEC-053) ; le tournoi à 8 contre l'IA et THE RANK EXAM existent ; l'Ōtsutsuki n'existe que dans les outils de tournage (`tools/capture/studio/Sets.luau`, `Sets.HOST`), pas dans le jeu ; aucun chapitre ni sceau dans le profil.
- evidence_addendum: 26/11 nuit (DEV) : (1) fait : `Shared/Story` (chapitres 0 à 5 tirés du profil, scènes, Ōtsutsuki `Story.BOSS`), registre `p.story` et commandes `storyExam`, `storyFinal`, `storySeen` (`ProfileSchema`), `Progression.storyOf`/`storyMark` (attributs NinjaChapter, NinjaSeals, NinjaStoryNext, NinjaFinalOpen, NinjaStoryScene), le tournoi gagné ouvre la finale (`Tournament`), les défieurs viennent pour les sceaux manquants (`SoloPlay.forSeals`), `Matches:finalFight` (cour de la salle de l'Examen, 2 manches, force par semaine, musique de la finale, revanche), `Server/StoryPlay` (il attend, son invite, un coup, ses mots) ; `tests/Story.spec` 7 PASS. (2) Studio (NATIVE_STUDIO, profil neuf) : chapitres 0 → 5 parcourus, l'Ōtsutsuki dans la cour, E → carte VS, duel, victoire, son dernier mot, chapitre 5, refus « You beat me this week ». Reste : bulles et journal (DESIGN), mots (CM), modèle, arène au crépuscule et ultime (ANIMATEUR), son kit à lui (DEV avec l'ANIMATEUR), François joue la finale.
- evidence_addendum: 24/12 : remplacé par DEC-070 (« pas d'histoire, pas de quêtes »). L'Ōtsutsuki reste l'hôte du tournoi de la semaine et son dernier combat (RANK-001).
- outcome: SUPERSEDED

## AMB-001 — Konoha sonne et respire : musique, sons de rue, lumière chaude

- status: OPEN
- priority: P1
- dependencies: NONE
- subsystem: audio
- character: ALL
- summary: (François, 26/11 : « son ambiance et tout, ça y est pas » ; choix : musique douce + sons de rue ; DEC-054 : chaude et vivante, humour burlesque, lumière de fin d'après-midi) Une musique par état (forêt, Konoha, duel, finale) en fondu, des ambiances par quartier (marché, quai, terrain d'entraînement), le son de chaque coup, technique et ultime, les sons de l'interface, un réglage du volume ; la lumière chaude de fin d'après-midi, la finale au crépuscule. Sons et musiques de la bibliothèque de Roblox, licence notée, vérifiés chargés dans Studio.
- sources: [DEC-055](DECISIONS.md#dec-055--passe-commune-3--le-tournoi-de-lōtsutsuki-un-seul-corps-un-village-qui-sonne-2611-21-h-33), [DEC-054](DECISIONS.md#dec-054--passe-commune-2--un-jeu-jouable-et-filmable-2611-13-h-24), FX-001 (audio d'impact)
- validation: (1) tests sans écran : la musique suit l'état, les zones de quartier ; (2) Studio : chaque son chargé (IsLoaded, durée mesurée), écouté dans une vidéo courte ; (3) fluidité mesurée avec les sons ; (4) François joue.
- evidence: 26/11, état de départ (déduit du code) : seuls les combats ont des sons (`Effects.SOUND` : coups, chutes, électricité, feu, eau, pierre ; `VelmoraHitFeedback`) ; aucune musique, aucune ambiance de rue, aucun son d'interface, aucun réglage du volume ; la lumière chaude de fin d'après-midi de DEC-054 n'est pas faite.
- evidence_addendum: 26/11 nuit (DEV) : `Shared/SoundBank` (musiques par état et ambiances de la bibliothèque Roblox, chargées et mesurées dans Studio, volumes ramenés à un niveau par couche), `Client/Soundscape` (fondus, mélange par lieu, rue plus calme sous un duel, applaudissements à la fin d'un duel de rue, groupes réglés par NinjaMusicVolume et NinjaAmbienceVolume), `Look` (lumière de fin d'après-midi) ; `Soundscape.spec` 4 PASS, `Look.spec` vert. Vu en jeu : forêt, Konoha, finale. Reste : sons d'interface et réglage à l'écran (DESIGN), sons des coups au bon instant (ANIMATEUR), crépuscule de la finale (avec son arène), fluidité mesurée (OUTILLEUR).
- outcome: PENDING
