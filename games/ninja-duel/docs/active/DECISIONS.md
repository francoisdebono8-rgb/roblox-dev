# Décisions en vigueur

Propriétaire unique : arbitrages produit, périmètre et responsabilités. Les faits d’implémentation sont dans [CURRENT_STATE](CURRENT_STATE.md), les tâches/critères dans [MASTER_BACKLOG](MASTER_BACKLOG.md), les protocoles dans [EXECUTION_RULES](EXECUTION_RULES.md). Priorité : demande utilisateur actuelle > décision datée applicable ; signaler un conflit non résolu, sans transformer une recherche en approbation. L’historique complet DEC-001..015 est [conservé](../archive/audits/2026-10-17/before-active/DECISIONS.md).

| ID | Disposition actuelle |
|---|---|
| DEC-001 | Ancienne limite CORE4 et Gaara caché remplacée par DEC-016. Ne pas réactiver cette restriction. |
| DEC-002 | Motion Lab sous le jeu ; adapter Lab → jeu uniquement ; exports inertes jusqu’à intégration choisie. |
| DEC-003 | Jeu et plugins Forge isolés ; aucun import croisé, même via shared. |
| DEC-004 | Répartition historique Codex/Claude remplacée et précisée par DEC-019. |
| DEC-005 | Capacités sourcées, étiquettes `CANON_YOUNG`, `PLAUSIBLE_YOUNG`, `GAMEPLAY_LIBERTY`, `REJECT_ADULT_ONLY` ; interprétation par stade DEC-013. Aucun nom dans une recherche ne prouve une capacité approuvée. |
| DEC-006 | Grammaire commune, identités distinctes et contrôles simples ; réutiliser les familles réelles, pas de frameworks anticipés ou de clones de moveset. |
| DEC-007 | Preuves techniques, Studio et jugement humain distincts ; renforcé par DEC-017. |
| DEC-008 | Exigences cumulatives et provenance conservée ; seules les sept sources actives commandent l’exécution. Une archive ne lance jamais une mission. |
| DEC-009 | Gel documentaire du 12 octobre historique, non applicable à la phase Claude déjà approuvée. Aucun nouveau gameplay autorisé à Codex par l’audit. |
| DEC-010 | Ancien report général du PvP/roster/publication remplacé par DEC-012, DEC-016 et DEC-018. League/Path complets et MMO hors jalon alpha. |
| DEC-011 | Anciens apports Codex audités/repris partiellement ; aucune fusion globale de branches historiques exigée. Conserver les fondations réellement intégrées. |
| DEC-012 | Convergence approuvée le 16 octobre : combat, PvP 1v1 serveur, progression par arbres/budgets, IA à budget et roster ouverts. Pas de réécriture gratuite. |
| DEC-013 | Stade jeune/prodige intéressant avant escalade adulte, pas limite universelle 12–14 ans. Échelle endgame exclue ; noms adultes de Minato tolérés provisoirement par l’utilisateur le 16 octobre. Ne pas bloquer la breadth sur un débat canon secondaire. |
| DEC-014 | Confirmation des combos, intentions tolérantes, relance accessible, identités visibles et chakra comportemental maintenus. Son ancien gel roster n’est plus applicable (DEC-015/016). |
| DEC-015 | Autonomie de Claude dans le périmètre approuvé ; stade Chūnin agrandi, obstacles justifiés. Ancienne limite de 1–2 fighters de stress remplacée par DEC-016. |

## DEC-016 — 20 jouables breadth-first

Décision utilisateur, commit `f23c454` (texte [préservé](../archive/missions/ROSTER_20_BREADTH_PASS.md), ancêtre du HEAD audité ; date exacte à lire dans Git) : viser **20 personnages réellement jouables au total**. Partir des six initiaux ; Claude choisit les suivants selon iconicité, diversité et besoins moteur, sauf lorsque l’utilisateur verrouille explicitement la composition du roster (voir DEC-022). Les pools 25/~32 et la cible intermédiaire 8–10 restent historiques. Ordre : Tier A pour tous → identité Tier B par familles → polish Tier C. Les gates détaillés appartiennent à CHR-EXT-002. Pas d’extension au-delà de vingt dans cette phase.

## DEC-017 — Studio obligatoire

Décision utilisateur, commit `3174e38`, [texte préservé](../archive/missions/STUDIO_VALIDATION_RULE.md) : toute fonctionnalité player-facing doit être exercée dans le build réel en Studio avant validation, y compris l’existant encore uniquement headless. Sans cette preuve, statut `IMPLEMENTED / NOT YET STUDIO-VALIDATED` ; aucune clôture globale « done ». Le protocole et les dimensions de preuve appartiennent à EXECUTION_RULES. Le ressenti humain reste une dimension distincte.

## DEC-018 — Alpha publique et online réel

Décision utilisateur, commit `c38825d`, [texte préservé](../archive/missions/PUBLIC_ALPHA_AFTER_ROSTER_20.md) : dès les vingt baseline suffisamment jouables et le combat online stable, viser **l’alpha publique Roblox / combat test**. Online signifie le vrai flow d’une expérience publiée : rejoindre, trouver un adversaire, sélectionner, combattre, finir, rematch/requeue et quitter/rejoindre proprement. Deux clients Studio sont une étape technique, pas la validation du produit online. Ne pas attendre VFX premium, équilibre final, progression complète ou monétisation. Gates minimum dans NET-001 et REL-001. Cette mission documentaire ne réalise aucune publication.

## DEC-019 — Boucle utilisateur / ChatGPT / Claude / Codex

Décision utilisateur du **17 octobre 2026**, [mandat préservé](../archive/requests/2026-10-17-documentation-brain.md) : **Utilisateur ↔ ChatGPT → décisions dans le repo → Claude implémente → Studio valide → Codex audite → Claude corrige/continue.** Claude reste l’implémenteur principal. Codex est reviewer technique, architecte et mainteneur continu du cerveau documentaire ; il audite après gros merges, dérive d’architecture, nouvelles décisions et avant roster 20/online public/alpha. Il ne crée pas de branche gameplay concurrente. L’audit courant ne change ni runtime, ni équilibrage, ni systèmes.

## DEC-020 — Une seule couche opérationnelle

Même mandat du 17 octobre : exactement VISION, DECISIONS, CURRENT_STATE, MASTER_BACKLOG, SINCE_LAST_CLAUDE, EXECUTION_RULES, ENGINEERING_REVIEW dans `docs/active`. Une information a un propriétaire unique. Les guides techniques documentent commandes/formats ; les recherches proposent ; les archives prouvent l’historique. Aucun de ces dossiers ne définit un second plan actif. ENGINEERING_REVIEW est court, remplacé à chaque audit, limité aux six rubriques demandées. Les audits précédents restent dans Git/archives, jamais empilés dans ce fichier.

## DEC-021 — Roadmap large, fenêtre d’exécution étroite après roster 20

Décision utilisateur du **17 octobre 2026** : une fois les **20 combattants Tier A réellement jouables**, arrêter l’expansion du roster et passer à une convergence horizontale sur les vingt. La roadmap globale reste visible, mais Claude ne doit exécuter qu’**un bloc principal à la fois**, avec critères de sortie explicites, puis s’arrêter pour rapport/synchronisation avant le bloc suivant. Ne pas lancer simultanément plusieurs grands chantiers sous prétexte qu’ils figurent dans la roadmap.

Ordre cible après roster 20 : **(1) stabilisation combat + combo/animation/réactions/hit feel transversaux sur les 20 ; (2) couche chakra/éléments/outils et afflictions réellement comportementales ; (3) pass identité combattant sur les 20 ; (4) structure compétitive + arène/mouvement/neutral/défense ; (5) online Roblox réel + flow d’alpha publique.** Le premier bloc post-roster est prioritaire : bugs combat, fiabilité des chaînes/routes/air/knockback/guard/dodge/substitution, dégâts/réactions/impacts/transitions, puis validation Studio sur l’ensemble du roster. Le principe est breadth-first à chaque passe : **20 stables → 20 bons en combo/animation → 20 intégrés au chakra → 20 identitaires → polish**, jamais finir un seul personnage à 100 % pendant que les autres restent au stade prototype.

## DEC-022 — Composition verrouillée des 10 prochaines places et règle « version jeune »

**Composition historique remplacée par DEC-026 pour la cible de design.** Le runtime conserve encore les anciennes entrées tant que la migration n’est pas faite. La règle de stade reste applicable avec l’extrapolation raisonnable précisée par DEC-026.

Décision utilisateur du **17 octobre 2026** : les dix places restantes du roster initial sont désormais **verrouillées** sur **Shisui, Orochimaru, Haku, Kimimaro, Nagato, Sasori, Deidara, Killer Bee, Zabuza et Kabuto**. Elles remplacent les lots prévus Sakura/Choji/Kiba/Shikamaru/Shino/Kisame et toute autre proposition non encore codée. Ne pas commencer ces anciens lots.

La sélection peut venir de **toutes les époques de Naruto**, mais chaque combattant est représenté dans une **version jeune/prodige cohérente avec ce qu’il savait réellement faire à ce stade**, pas avec l’arsenal de sa version adulte finale. Ne pas importer par défaut les pouvoirs adultes pour rendre un kit plus spectaculaire. La profondeur peut venir du corps, des armes, du mouvement, des transformations déjà acquises, des ressources et des interactions système.

Les combattants d’un même clan peuvent partager une grammaire, des assets ou des familles techniques, mais ne doivent pas devenir des clones de gameplay. Différencier au minimum plusieurs axes parmi neutral, mobilité, défense, routes, ressource, portée, tempo, outils et éveil. Enfin, **le nombre de jutsus n’a pas à être identique entre les personnages** : refléter l’arsenal jeune réellement connu et équilibrer les décisions utiles, pas le nombre de boutons. Un personnage pauvre en ninjutsu (ex. Lee) doit gagner sa profondeur par le taijutsu, le mouvement, les routes et ses mécaniques propres plutôt que par des techniques inventées.

## DEC-023 — Expérience joueur : hub-tournoi compact, combat immédiat

Décision utilisateur du **17 octobre 2026** : l’expérience finale ne doit être ni un fighter composé uniquement de menus, ni un hub Roblox ouvert rempli de quêtes/PNJ/temps mort. Le joueur arrive dans une **enceinte compacte de tournoi des jeunes prodiges**, inspirée de l’ambiance d’une salle d’examen avant l’épreuve. Cet espace physique relie entraînement, progression, tournoi, classement et statut social, mais l’accès au combat doit rester quasi immédiat.

Première session cible : courte mise en scène → choix du premier prodige parmi une sélection limitée → tutoriel court → duel IA → retour libre au hub. Ensuite, accès direct et réversible à Practice, progression, duel/tournoi et menus. Les menus restent rapides et disponibles partout ; le monde sert au contexte, à la présence des autres joueurs et à la lisibilité de la progression. Aucun grind narratif artificiel ni mission « tue X ennemis » obligatoire.

## DEC-024 — Progression double et tournoi standardisé

Décision utilisateur du **17 octobre 2026** : chaque combattant possède un **arbre de compétences propre** alimenté par des points de progression, complété par des **maîtrises gagnées par pratique réelle**. Les points représentent des choix de build ; les maîtrises représentent ce que le joueur sait réellement exécuter. Les maîtrises doivent récompenser l’usage pertinent/qualitatif d’une mécanique, pas le spam répétitif, et peuvent conditionner ou modifier certains nœuds avancés.

Le Practice permet d’essayer **les 20 combattants**, y compris ceux non débloqués, afin que l’achat/déblocage ne se fasse pas à l’aveugle. Pour le **tournoi/ranked principal**, le joueur ne peut sélectionner que parmi les combattants débloqués sur son compte, mais la puissance permanente est neutralisée : chaque combattant reçoit un **budget de points tournoi identique/standardisé**, redistribuable dans le même arbre. Plusieurs builds tournoi peuvent être sauvegardés par combattant. Des événements spéciaux peuvent ouvrir temporairement tout le roster, sans changer la règle du ranked principal.

Conséquence économique : la monétisation future peut être **pay-to-time** (débloquer plus vite des combattants/progression/confort/collection), jamais pay-to-win dans le tournoi principal. La valeur compétitive vient de la connaissance du personnage, de son arbre, des matchups et de l’exécution, pas du temps ou de l’argent investi dans des statistiques permanentes.


Précision utilisateur du 17 octobre, [demande architecture](../archive/requests/2026-10-17-progression-mastery-architecture.md), portée DEC-024 : **niveau 1 = identité complète, profondeur incomplète**. Les arbres ne réparent pas les kits et privilégient des décisions/variantes qualitatives ; les maîtrises mesurent fréquence, réussite, variété et contexte, jamais une preuve achetable ni un compteur de spam. Codex prépare l’architecture suivante, sans gameplay et sans détourner le roster V1 prioritaire. La [proposition spécialisée](../systems/PROGRESSION_MASTERY_PROPOSAL.md) reste **à valider** : taille des arbres, budgets et surtout prêt des prérequis de maîtrise/nodes en tournoi ne sont pas décidés par ce document. Les choix `USER DECISION REQUIRED` ne deviennent pas des règles par leur présence dans une spec.

## DEC-025 — Fiches personnages et identité perceptible

**Format et roster des premières fiches remplacés par DEC-026.** La demande d’identité perceptible reste valide ; les anciennes fiches sont historiques.

Demande utilisateur du **18 octobre 2026**, [texte conservé](../archive/requests/2026-10-18-character-profiles.md) : établir une fiche pour chacun des vingt personnages couvrant vêtements/silhouette, nature et usage du chakra, capacités possibles, moveset, vitesse/déplacement, réservoir, contrôle et habiletés. Le retour joueur signale combos trop similaires, dash rouge commun et identité/chakra insuffisamment perceptibles ; Shisui doit notamment évoquer mirages et mobilité particulière, pas seulement téléport/frappe.

Un kit câblé ou un effet déclenché ne valide pas cette expérience. Les fiches distinguent **code actuel**, **cible de design proposée**, **preuve de période** et **validation Studio**. Ne pas confondre nature élémentaire, forme/propriété, réserve/contrôle, source bijû ou dōjutsu. Les chiffres du code ne sont pas des statistiques canon ; les valeurs de design relatives ne modifient aucun équilibrage.

L’[index des vingt fiches](../characters/ROSTER_20.md) sert de référence spécialisée ; les missions/critères restent dans MASTER_BACKLOG. Cette demande autorise la préparation documentaire, pas vingt refontes simultanées ni un changement de séquence DEC-021. Les gestes précis, variantes et ratings proposés ne sont pas tous des arbitrages validés par l’utilisateur. Conserver les incertitudes d’âge/source sans modifier silencieusement le runtime.

## DEC-026 — Roster cible et Character V1 Combat Bibles

Décision utilisateur du **18 octobre 2026**, [brief intégral](../archive/requests/2026-10-18-character-v1-combat-bibles.md). Cible de design : **Itachi, Shisui, Sasuke, Madara enfant, Hashirama enfant, Hiruzen enfant, Minato, Kakashi, Naruto, Gaara, Rock Lee, Neji, Haku, Kimimaro, Nagato, Orochimaru, Sasori, Deidara, Killer Bee, Zabuza**. Madara/Hashirama/Hiruzen remplacent Hinata/Temari/Kabuto dans la cible ; ne pas confondre cette décision avec une migration déjà faite du runtime. Remplace la composition de DEC-022 et les premières fiches DEC-025 sur ces points.

**V1 personnage = identité complète par corps, mouvements, animations, coups/combos, réactions/défense, armes physiques/naturelles et signatures fondamentales.** HUD masqué, reconnaissance en quelques secondes. Les vingt ne doivent pas partager jab→jab→kick avec seulement des jutsus différents. Les pouvoirs dans les gestes (os, sable, clones, forces, mirages) et armes fondamentales font déjà partie de V1. En revanche arbre complet, maîtrise acquise, chakra global final, armes globales finales, sound/VFX/balance finaux ne sont pas requis. Cela précise/remplace l’ancien plancher TierA de DEC-016 et le placement de l’identité fondamentale après les systèmes finaux ; conserver de DEC-021 le travail breadth-first, un gros bloc à la fois et rapport/synchronisation.

Concept : grands prodiges de générations différentes vers12–14ans ; canon principal d’abord, puis anime/romans/databooks/statements, puis extrapolation fan cohérente déclarée quand l’enfance est peu documentée. Pas d’arsenal adulte importé, mais ne pas dépouiller les prodiges de leur identité. Madara n’est pas EMS/Rinnegan, Hashirama n’est pas sa prime, Hiruzen n’a pas tous les jutsus. **Bee multi-sabres** est exigé par le brief malgré l’ancienne exclusion documentaire ; **Kimimaro squelette qui fabrique ses armes dans les gestes**, pas Jedi à lame blanche. Sasori alterne maître/puppet, Deidara pose/repousse, Nagato minimise ses gestes, Shisui porte Shunshin dans le corps entier, Gaara reste calme et Naruto intègre ses clones aux routes.

Livrable documentaire : vingt [Combat Bibles](../characters/ROSTER_20.md), douze rubriques de chorégraphie et appendices A–E (réemploi, unités uniques, priorité de design, actuel→cible, lots proposés). Moteurs/hooks restent communs ; aucune branche spéciale avant premier hit confirmé ; contre-jeu, anti-infini et manette obligatoires. Viser réemploi réel sans uniformiser le rendu, pas300animations uniques. Les temps/portées/chorégraphies proposés sont des cibles de production à tester, pas équilibre final ni faits canon.

**Mission Codex = design uniquement.** Ne pas interrompre le bloc Claude en cours, coder les fighters, migrer les IDs/menu, reconstruire les builds ou lancer les hooks futurs. Audit initial code sur le vrai HEAD ; les trois nouveaux absents sont marqués absents. Tâches/ordre d’ouverture dans MASTER_BACKLOG, état/proof dans CURRENT_STATE ; les lots de design ne deviennent pas tous actifs simultanément.

## DEC-027 — Ninja Embodiment : le joueur devient le ninja

Demande utilisateur du **25 octobre 2026** (commits `e72cd9c`, `072831c`, `cd92301`), textes intégraux conservés : [mission](../archive/requests/2026-10-25-ninja-embodiment-game-completion.md) et [règle universelle normative](../archive/requests/2026-10-25-ninja-embodiment-universal-system-rule.md). Remplace toute petite passe de convergence comme bloc courant ; le travail de convergence (`e3b2932`…`84119ea`) est conservé.

Thèse : le combat n'est plus un moveset (Light1→2→3, routes, Heavy/Launcher, Pursuit, Air1/2, Slam + slots) mais un corps, une réserve de chakra, une perception, des objets et un monde réactif avec lesquels le joueur improvise. **Construire l'univers une fois, décrire ce que chaque ninja sait y faire** : résolveur d'action contextuel universel, agence du défenseur globale, langage de chakra commun, couche monde/matériaux autoritaire serveur, primitives persistantes et perception partagées ; pas de switch `fighterId`, pas de destruction par technique, pas plus de boutons de cooldown, pas de cinématiques. Sasuke/Minato/Kimimaro sont trois tests d'architecture, pas le périmètre ; le transfert doit être prouvé sur Gaara, Haku ou Itachi, Zabuza, Lee, Neji, Naruto. Gates : Boxer Test et test de liberté de 3 minutes en Studio ; autorité serveur, builds et online préservés ; plafonds de performance documentés. Le dépôt `izzyfrm/roblox-ai` est une bibliothèque de références visuelles facultative, jamais une source d'assets copiés.

Ordre : audit (fait le 25/10, [rapport](../reports/ninja-embodiment-2026-10-25/AUDIT.md)) → blockers → résolveur → défenseur → chakra → monde → tranches verticales → généralisation → portage → tests 3 min/Boxer → online/perf → polish → docs. Travail et critères dans MASTER_BACKLOG (EMB-001…).

## DEC-028 — Animation de production dans Blender, puis maîtrise réelle du métier

Demandes utilisateur des **26 et 27 octobre 2026**, textes intégraux : [Blender-first](../archive/requests/2026-10-26-blender-first-production-pipeline.md) (`72054c1`) et [maîtrise de l'animation](../archive/requests/2026-10-27-animation-mastery-combat-breakthrough.md) (`6b6fe95`), **activée le 27/10 à 22 h 22** (« fais intégralement le dernier commit poussé par ChatGPT »). Retour de jeu du 27/10 à 0 h 08 : les coups paraissent pensés seuls, pas comme le geste d'un joueur qui se déplace et attaque.

Blender produit le corps (locomotion, sauts, frappes, réactions, préparations, sorties) ; Roblox/Luau garde le déplacement réel, l'intention, la direction, l'élan, les collisions, les touches, le chakra, les annulations et l'agence du défenseur (§10 : jamais de cinématique verrouillée). Python sert au pipeline (export, cuisson, films), pas d'animateur principal : les poses clés, intermédiaires, contacts et courbes sont posés dans Blender sur un rig de contrôle et le .blend est la source. Aucun effet visuel n'est ajouté pour sauver un mouvement faible (test sans maquillage, §14). Gate de compétence en six exercices avant production de masse ; Sasuke puis Minato comme preuves ; la méthode (§21) devient une règle permanente pour les vingt fighters. Travail et critères : ANIM-001…ANIM-006 dans MASTER_BACKLOG.


## DEC-029 — Cible de fluidité : la vidéo de référence de l'utilisateur (28/10)

Demande utilisateur du **28 octobre 2026, 2 h 09** : « je veux que l'animation en général soit comme la vidéo Itachi de référence » puis, vidéo jointe (démo « 1 Tomoe Sharingan », TikTok @piercevile, tags deepwoken/rintama) : « regarde la fluidité, tout est smooth ; l'autre vidéo c'était surtout pour les techniques ». La copie `reference/itachi-quality-benchmark.mp4` du dépôt est tronquée (15 Ko, illisible) ; la vidéo des techniques est la vitrine Itachi de Shonen Unleashed (jointe le 26/10).

Décision : la fluidité de cette vidéo est la cible du corps pour tout le roster. Elle se traduit en règles mesurables :
- aucun membre ne saute : une articulation authored tourne au plus à 1 500°/s (≈ 25° par image à 60 Hz), et les transitions sont inertialisées sur 0,05 à 0,15 s ;
- au-delà d'un sprint (55 studs/s) et sur toute téléportation, le corps laisse des copies sombres translucides et des traits de vitesse, comme dans la référence ;
- des arcs fins suivent les mains et les pieds pendant une frappe ;
- une frappe lancée en mouvement garde l'élan (vitesse ramenée en 0,1 s vers 14 studs/s au lieu d'un freinage à 12 en une image) ;
- la caméra se tient près, derrière l'épaule (distance ≈ 10,5, hauteur 3,4).

La règle de la mission ChatGPT « ne pas cacher un corps faible derrière des effets » reste valable : les traînées n'apparaissent que là où l'œil ne peut pas suivre le corps. Le corps lui-même doit être fluide (premier point).

**Révision du 28/10, 12 h 08** (retour utilisateur : « je ne vois pas de différence… anime sur Blender… les mouvements doivent être amplifiés… on ne peut pas sortir de kunai, salto et slash pas fluides ») :
- les coups se dessinent d'abord comme des POSES amplifiées dans Blender (hanches qui tournent de 60 à 90°, buste qui dépasse, bras en dernier, arcs larges, overshoot tenu), vérifiées sur les rendus de la caméra de jeu et d'une caméra latérale ; le fichier `NinjaDuel_Sasuke_v3.blend` est la source ;
- Sasuke frappe au kunai (prise directe, même soudure dans Blender et dans le jeu) ; son Heavy est un salto avant suivi d'un coup de taille vers le bas ;
- le plafond de vitesse authored passe à 2 200°/s pour les membres et 3 600°/s pour le Root (un salto n'est pas un « pop ») ; un pied posé par un clip authored est exact (la jambe suit les hanches sans plafond), sinon il glissait vers le sol à l'atterrissage.

## DEC-030 — Autonomie de Claude et feuille de route par parties jusqu'à la bêta en ligne (28/10)

Demande utilisateur du **28 octobre 2026, 13 h 18** : « pour la suite du projet, tu travailles en autonomie avec pour but l'objectif final visé du jeu. Mais tu choisis, toi, tout ce qu'il faudrait faire pour atteindre ça. Parce que j'ai l'impression qu'on ne travaille pas de la bonne méthode. Donc peut-être qu'il te faut plus de liberté. Tu constituerais partie par partie, puis tu me ferais voir à chaque partie. […] On parle de la globalité du jeu : revoir chaque perso un par un, chaque animation, chaque attaque, chaque jutsu, chaque taijutsu, etc. Plus après, avec l'idée d'un mode en ligne, d'une bêta jouable, d'abord ça. »

Décision. Claude choisit le contenu, l'ordre et la méthode, sans redemander d'autorisation par bloc. Il présente une partie terminée à la fois, que l'utilisateur joue lui-même. La cible finale est une **bêta jouable en ligne** : DEC-018, REL-001 et NET-001 restent les critères de publication.

Diagnostic de méthode (pourquoi « on ne voit pas de différence ») :
- les dernières passes ont amélioré des mesures (degrés par image, glissements de pied) que le joueur ne voit pas ;
- elles ont touché tout le roster en surface au lieu d'amener un personnage au niveau de la référence ;
- dix-huit des vingt combattants bougent encore par code procédural (`Wave*Motion`, `VelmoraMotionEngine`) plutôt que par des clips dessinés.

Méthode retenue :
- **un personnage à la fois**, terminé de bout en bout avant de passer au suivant ;
- tout son corps est dessiné dans Blender : locomotion, chaîne, Heavy, routes, air, lancers, chaque jutsu, garde, esquive, réactions, intro et victoire ;
- ses effets sont revus sur ce corps, et son IA sait utiliser ce qu'il a ;
- Claude juge d'abord le résultat **comme un joueur**, sur des images du jeu en mouvement (Studio). Les tests et les mesures restent des garde-fous, pas la preuve.

À chaque partie, Claude remet :
- un fichier Studio jouable `Documents/Roblox/ND-PartieN.rbxlx` ;
- des planches Blender ou des captures de jeu ;
- une courte liste « quoi essayer, avec quelles touches ».

Feuille de route (ordre choisi par Claude, révisable selon les retours) :
- **Partie 0** — état des lieux joueur : chacun des vingt joué en Studio et capturé, défauts visibles listés par personnage ; outils de capture et de rendu prêts.
- **Parties 1 à 8** — les huit combattants de la bêta, dans cet ordre : Sasuke, Itachi, Minato, Naruto, Kakashi, Gaara, Rock Lee, Neji.
- **Partie 9** — socle commun revu en jeu : caméra, déplacement, garde et esquive, réactions, HUD, son, arène.
- **Partie 10** — boucle du joueur : écran d'accueil ou hub compact, sélection, tutoriel court, duel IA, rounds et revanche.
- **Partie 11** — en ligne : deux vrais clients, file d'attente et codes, latence, déconnexion. Publication privée, puis bêta.
- **Parties 12 et suivantes** — les douze autres combattants un par un, ajoutés à la bêta au fur et à mesure, au même niveau.

Le choix des huit de la bêta est fait sur deux critères : les plus iconiques, et ceux dont le runtime est le plus avancé. Les autres ne sont pas abandonnés : ils restent hors de la sélection de la bêta tant qu'ils n'ont pas atteint le niveau.

**Révision du même jour (15 h 01 – 15 h 12).**

Retours de l'utilisateur après la Partie 1a :
- « pas d'amélioration dingue » ;
- la fluidité des personnages et des mouvements reste le problème ;
- le kunai doit être un système pour tous, pas un coup de Sasuke : « tu ne penses pas assez en global » ;
- les animations actuelles sont « au rang de test » ;
- « finis les 10 parties, puis je corrigerai » ;
- toujours se référer aux références : autres jeux, vrais combats de Naruto, animation.

Ce qui change :
- **Le socle commun passe en tête (Partie 1).** Il comprend :
  - la réactivité, parce que le perso du joueur attendait le serveur 0,1 à 0,17 s : déplacement envoyé toutes les 80 ms, état à 15 Hz, lissage de 45 ms ;
  - le kunai pour tous ;
  - la locomotion et les impacts.
- **Les huit personnages viennent ensuite**, puis la boucle de jeu et le mode en ligne.
- **Les retours de l'utilisateur sont attendus à la fin des 10 parties**, pas entre chacune.
- **Codex sert d'assistant** à travers [CODEX_QUEUE](../tools/CODEX_QUEUE.md), sur des tâches qui ne touchent pas les fichiers en cours de Claude.

**Révision du même jour (16 h 55 – 17 h 13), après un vrai match observé.** [Rapport](../reports/observation-2026-10-28/REPORT.md).

L'utilisateur a joué deux rounds pendant que Claude enregistrait le match. Ses retours :
- approcher en courant envoyait toujours le coup de pied sauté, et l'adversaire loin ;
- en l'air, le coup lourd était une « pierre » qu'on peut répéter sans risque ;
- la liberté manque : infusions de chakra, techniques utilisables dans toutes les positions, Rasengan ou Chidori qu'on garde en main en courant ;
- pas de destruction ;
- les sols fissurés ressemblent à des décalcomanies, et tous les Katon se ressemblent ;
- la fluidité, c'est le suivi du mouvement ;
- « tu ne testes pas comme un joueur » ;
- garder les 10 parties, ajuster sans repartir de zéro, Claude choisit l'ordre.

Méthode désormais :
- chaque livraison passe par l'agent joueur (`tools/studio/probes/player_agent.luau`), qui joue comme un humain à la manette et mesure les répétitions, les coups qui ne s'enchaînent pas, les pressions refusées, les décollages et les blocages ;
- au fil des parties, un vrai match enregistré avec l'utilisateur.

Ordre ajusté :
- **Socle 2 (fait le 28/10)** : la course ouvre l'enchaînement ; le sprint de la manette s'arrête au repos ; saut + lourd = salto et coup de talon ; pressions gardées en mémoire au début de la récupération ; bot qui varie ; Rasengan et Lame de foudre tenus en main.
- **Partie 10, la boucle joueur**, reçoit en plus :
  - la destruction du décor et des fissures en relief ;
  - un Katon propre à chaque perso ;
  - les infusions de chakra généralisées ;
  - les techniques depuis toutes les positions ;
  - le combat aérien vivant.
- **Partie 11, en ligne** : inchangée.
- **Parties 2 à 9 (les persos)** : elles restent livrées ; chacune sera reprise sur match enregistré.


## DEC-031 — La liberté avant tout ; l'ultime reste la seule cinématique (03/11)

Utilisateur, 03/11 à 15 h 25 : « et aussi la liberté, parce que là pour l'instant on est sur du Storm total ». À la question sur les ultimes : « ça me dérange pas si c'est ponctuel, mais il faut que tout le reste soit libre ».

- **Les ultimes restent des cinématiques** (3,4 à 4 s), parce que c'est ponctuel : barre pleine, ouverture qu'on peut esquiver, une ou deux par match. Raté, l'ultime laisse une ouverture et vide la barre. Pas de raccourcissement : il faudrait refaire les clips.
- **Tout le reste devient libre** (priorité en tête de la feuille de route, avec la caméra et les freezes) :
  - plus de séquences qui bloquent les deux corps : Lotus, Rendan et les réveils deviennent des coups joués dans le combat ;
  - le corps ne se tourne vers l'adversaire que si le joueur verrouille ;
  - le dash, la poursuite et les plongées partent seulement si le joueur les demande ;
  - on sort d'une fin de coup en bougeant, en sautant ou en esquivant ;
  - les techniques marchent en l'air, en courant, depuis un mur.

## DEC-032 — Un jeu libre et vivant : Blender partout, chakra propre à chacun, combos libres, signes des mains (03/11)

Utilisateur, 03/11 à 17 h 15 : « ce qui manque au jeu, c'est beaucoup plus d'animation passée dans Blender, pour quasiment chaque situation [...] l'utilité du chakra, pour l'instant c'est nul [...] les combos sont très génériques [...] on devrait pouvoir varier plus qu'avoir 4 cases d'attaque comme dans Storm [...] il faudrait que ce soit libre [...] sois plus créatif et plus ambitieux, tu as les pleins pouvoirs ; si je ne suis pas d'accord, je te dis non ».

Plan (détail : document de projet `claude/plan-arene-des-prodiges-2026-11-03.md`) :
1. **Le corps** : pour les 8, déplacement (avec pas de côté et en arrière depuis la caméra libre), sauts (petit, normal, grand, super saut et double saut au chakra), réceptions et murs, dessinés dans Blender. Coups redessinés, avec un clip propre au coup chargé ; le piqué depuis un saut refait.
2. **Le chakra change le coup selon le perso** : foudre et feu de Sasuke, clones de Naruto, sable de Gaara, portes de Lee, points de chakra de Neji, corbeaux d'Itachi, marques de Minato, copie de Kakashi.
3. **Des combos libres** : léger, lourd, chargé, saut, dash et jutsu s'enchaînent dans tous les ordres pendant leurs fenêtres, avec des variantes de direction à chaque coup. Le rythme, la réduction des dégâts et la substitution gardent la défense possible.
4. **Plus que 4 cases** : des signes des mains (8 à 12 jutsu par perso), en gardant les 4 cases rapides et les variantes de situation.
5. **L'arène des prodiges** : répliques des rivaux, jury, arène qui réagit, tournoi, défis de maîtrise.

Ordre : 1 pour les 8 ; 2 et 3 sur Sasuke d'abord, testés par l'utilisateur ; puis 4, les 7 autres, 5.

## DEC-033 — Bêta d'abord : le lot B0 de l'audit produit, la v35 publiée après (04/11)

Décision utilisateur du **04/11 à 22 h 45**, sur l'[audit produit bêta → lancement](../archive/requests/2026-11-04-beta-to-launch-product-growth-audit.md) (commit `26f8623`, §9) : **premier lot = B0**, puis décision sur B1 avec ses résultats ; **la v35 est publiée après B0** si le passage dans Studio ne montre aucun bloquant.

B0 (Claude) : le build exact v35 rejoué dans Studio en six scènes (arrivée, premier coup, course → saut → mur → attaque → atterrissage, signature, duel complet, KO et revanche), au clavier, à la manette et en émulation téléphone, effets allumés puis éteints ; tableau de preuves TECHNICAL / NATIVE_STUDIO / HUMAN_VISUAL_FEEL / LIVE_ROBLOX et dix pires défauts (sévérité, fréquence, impact). B0 (utilisateur) : testeurs débutants non guidés et défi en ligne réel entre deux comptes et deux serveurs. Suivi dans [QA-001](MASTER_BACKLOG.md#qa-001--validation-studio--artefact-courant-roster-réel-et-manette) et NET-001. Pas de B1, de nouveau mode ni de publicité sans nouvelle décision.

## DEC-034 — Bêta : B1 (premier plaisir et feel) puis B2 (jouer seul, en ligne prouvé), un lot à la fois (04/11)

Décision utilisateur du **04/11 à 23 h 07**, après B0 (DEC-033) et la publication de la v36 : **« Both et intègre ça à B1 »** (relectures Roblox et animations dans B1). **Revue à 23 h 10** sur sa remarque : « ça me semble pas couvrir l'ensemble de ce que t'as demandé codex pr la bêta, le fun jouable même si y'a personne directement en lancement l'appli, le tuto etc. ». Le plan relit l'[audit](../archive/requests/2026-11-04-beta-to-launch-product-growth-audit.md) (`26f8623`, §2–§7) et la [revue bêta / V1](../reports/beta-v1-strategy-2026-11-04/REVIEW.md) en entier ; plan détaillé et correspondance point par point dans le doc projet `plan-beta-b1-b2-2026-11-04`.

Règle (revue, §4) : un lot à la fois ; chaque lot part d'une scène jouée et finit par la même scène rejouée sur le nouveau build ; preuves TECHNICAL / NATIVE_STUDIO / HUMAN_VISUAL_FEEL / LIVE_ROBLOX séparées ; ni feature décorative, ni nouveau perso, ni publicité.

**B1 — premier plaisir et feel**

1. **Le jeu répond** : IA en trois niveaux (facile pour un nouveau joueur et par défaut hors tournoi, montante dans le tournoi, sélecteur au roster ; défaut B0 1) ; temps sans contrôle sous les coups re-mesuré par niveau (sim du 03/11 : 16–27 %, ultime 4,5 s) ; caméra (défauts B0 2–4) ; scène air / mur / impacts rejouée jusqu'au bout. Tickets : BAL-001, CAM-001, QA-004.
2. **La première minute, seul, dès le lancement** : choix du ninja en un geste, 30 s de consignes dans le jeu (bouger, frapper, esquiver, signature sur une touche), premier duel direct contre l'IA facile, REVANCHE en grand ; révélation progressive du HUD ; le tutoriel complet devient ENTRAÎNEMENT (étapes au choix, sonde QA conservée) ; mesures du premier input, de la première technique, du premier duel, des refus et des abandons. Cibles hypothétiques de l'audit : < 15 s, < 45 s, < 3 min. Ticket : UX-001.
3. **Deux signatures exceptionnelles** : Chidori de Sasuke (verticalité), Dieu du tonnerre volant de Minato (marque puis angle), lisibles sans interface ni effets ; test avant / après VFX Studio sur le Rasengan (défaut B0 7) ; interrupteur d'effets (défaut B0 8). Tickets : ANIM-003, ANIM-004.
4. **Travail déjà lancé** : les trois relectures Roblox (sécurité, performance, interface / mobile) et leurs corrections confirmées ; les animations Blender des sept autres, intégrées seulement si elles rendent mieux dans la scène jouée ; défauts B0 9–10.

Sortie B1 (audit §6–§7) : les six scènes rejouées sur le même build, effets allumés et éteints, PC / manette / téléphone émulé ; l'utilisateur puis des débutants non briefés (objectif proposé : 70 % finissent le premier duel) ; un débutant finit son premier duel et veut rejouer ; défauts restants consignés ; version publiée avec le feu vert de l'utilisateur.

**B2 — jouer seul, en ligne prouvé**

5. **Tournoi IA et entraînement, vrais modes seuls** : tournoi rapide (aujourd'hui 15–20 min), PASSER visible partout, récompense sans pay-to-win (décision du 04/11 : classement, titre, monnaie ; sceau de champion par ninja), sauvegarde par `ProfileRepository` après correction des trous de la relecture sécurité (propriété réseau du corps en duel local, actions du tournoi sans limite) ; entraînement libre contre un mannequin réglable. Ticket : REL-001.
6. **En ligne prouvé** : défi entre deux serveurs joué en vrai avec deux comptes (parcours et échecs), messages d'erreur utiles. Ticket : NET-001.

Sortie B2 (audit §6) : un joueur seul a un objectif ; deux joueurs se trouvent, se battent, rejouent et sortent.

Hors bêta (audit §4–§6, gates L1 / F1) : file « duel rapide » sur tout le jeu (seulement si le test en ligne la montre nécessaire), entonnoir par source, page Roblox et publicité, hub, progression, classé, boutique, nouveaux persos, tournoi entre joueurs ; risque de droits Naruto à trancher avant toute promotion payante. Restent à l'utilisateur : testeurs débutants, vrai téléphone, deux comptes, vidéos des trois premières minutes. Questions ouvertes (lot 5) : format du tournoi rapide ; monnaie dès la bêta ou avec la boutique.


## DEC-035 — Une source, quatre places ; le Mac rangé sous `~/Documents/NinjaDuel` (07/11)

Décision utilisateur ([issue #45](https://github.com/francoisdebono8-rgb/roblox-dev/issues/45), complétée le **07/11 à 13 h 25** : « auditer et réorganiser les fichiers Ninja Duel présents sur mon Mac… un espace de travail propre et unique, avec des archives… demande-moi mon accord avant toute suppression définitive »).

- Branche d'intégration : `claude/ninja-duel-2026-10-14` ; branches courtes `work/<rôle>-<sujet>` et PR testées. Les quatre discussions (DEV, CLIPS, ANIMATION/VFX, OUTILLAGE) se transmettent le travail par Git, les fichiers et les issues ([RUNBOOK](../tools/RUNBOOK_4_DISCUSSIONS.md)).
- GAME, DEV, QA et FILM sont **quatre profils du même commit** (`build.py`, `--debug`, `--qa`, `--capture`), avec le même `runtimeFingerprint`. Plus de place copiée à la main ni de `ND-Test-vNN` : une ancienne version se reconstruit par son commit.
- Sur le Mac : `~/Documents/NinjaDuel/PLACES/` contient les quatre places actives (`ND-JEU`, `ND-DEV`, `ND-QA`, `ND-FILM`), mises à jour par `_outils/actualiser_places.sh` ; `MEDIA`, `BLENDER`, `LAB`, `ARCHIVES`, `_maintenance` à côté ; anciens dossiers en alias.
- Réorganiser sans détruire est autorisé ; **supprimer demande l'accord explicite** du propriétaire sur une liste de chemins exacts (DELETED WITH APPROVAL). Publication Roblox : toujours sur son feu vert.

Résultat : [MAC_CLEANUP_RESULT](../reports/mac-local-2026-11-07/MAC_CLEANUP_RESULT.md).

## DEC-036 — Le ninja du joueur porte le kit d’un prodige (12/11)

Décision utilisateur du **12/11 à 16 h 29**, en réponse à la question « les prodiges seulement, son propre ninja seulement, ou les deux ? » : l’option des deux, précisée ainsi : on garde toutes les attaques et on continue de faire les prodiges ; le joueur peut les jouer avec son propre perso ; les modifications sont très légères (le build), l’essentiel porte sur les tenues ; au début, un perso a un build, comme si on clonait les capacités du prodige sur lui. Ainsi tout ce qui est fait pour la bêta puis pour les 20 prodiges reste utilisable. Remplace la phrase de VISION « le shinobi personnel à créer est abandonné ».

- **Deux couches.** Le **kit** est le prodige : stats (cohérentes avec l’histoire), déplacements, coups, combos, jutsu, signes, ultime, éveil, animations Blender, effets. Le **corps** est le ninja du joueur : visage, cheveux, peau, tenue, couleurs, accessoires sans effet.
- **Un objet qui sert à une technique appartient au kit** et apparaît sur le ninja qui le porte : la gourde de Gaara, le sabre de Kakashi, les kunai marqués de Minato, les poids de Lee ; les yeux (Sharingan, Byakugan) s’allument sur les yeux du ninja ; les clones sont des copies du ninja.
- **À préciser : l’usage des objets de kit et l’arbre.** Précision de l’utilisateur (12/11, 16 h 34) : les objets ne seront peut-être pas utilisables au début, puis utilisables selon les niveaux de l’arbre ; la forme de l’arbre et ce à quoi il sert restent à définir. D’ici là, les objets de kit sont seulement repérés (ce qu’ils sont, à quel kit ils appartiennent), sans règle de jeu nouvelle.
- **Le corps, c’est l’avatar Roblox du joueur.** Précisions de l’utilisateur (12/11, 16 h 49 et 16 h 54) : l’essai se fait avec son propre avatar Roblox, « c’est ça le vrai délire », pas avec l’Ōtsutsuki ; et un joueur garde tout ce qu’il a acheté pour son avatar. Le corps est donc l’avatar complet (vêtements, vêtements superposés, accessoires, cheveux, visages et têtes, packs de corps) ; seuls les curseurs de taille (hauteur, largeur, profondeur, tête, type de corps, proportions) sont remis à la normale, et les articulations sont posées sur le squelette du jeu. Ses animations et emotes Roblox ne servent pas en combat. L’Ōtsutsuki reste l’hôte des devlogs.
- **Un seul squelette R15**, aux proportions pour lesquelles les animations sont faites (`World.RIG`) : chaque pivot d’articulation de l’avatar est placé là où est celui du rig, chaque pièce garde son propre décalage. Mêmes clips, mêmes pieds au sol, même portée pour tous.
- **Modifications légères seulement** : les variantes de build (arbres DEC-024), jamais un autre moveset ; budgets standardisés en tournoi inchangés. Au départ, un build par ninja = un kit cloné.
- **Les prodiges restent** : adversaires IA, tableau du tournoi, fiches et vidéos ; leur apparence d’origine reste jouable.
- **Ordre** : séparer kit et corps dans le code sans changement visible (fait) ; marquer les pièces de kit (fait) ; jouer chaque kit avec l’avatar Roblox de l’utilisateur dans Studio ; sauvegarde du profil (kit, build, corps choisi : son avatar ou l’apparence du prodige) ; pièces ninja du jeu à porter par-dessus l’avatar (bandeau, gilet…) au lieu d’un créateur de perso ; puis hub, tenues à gagner, boutique cosmétique.

## DEC-037 — Le chemin des maîtres : un kit sur trois, puis chaque maître apprend le sien ; on vend le temps, pas la victoire (12/11)

Décisions utilisateur du **12/11, 17 h 02 à 17 h 21** : au début, le joueur choisit un kit parmi trois et doit ensuite débloquer tous les autres ; une fois débloqués, il choisit son kit entre deux matchs ; pas de mélange de kits ; « un maître qui t’apprend son kit et qui t’emmène à débloquer un autre kit » ; « on veut que les gens paient », pas de tirage au sort pour les kits, mais une attente qui pousse à payer est assumée ; « lance les premiers travaux… dès qu’on aura les premières bases, on pourra l’intégrer à la bêta ».

- **Départ** : un kit parmi Naruto, Sasuke et Lee (`Shared/Masters.Starters`, proposition par défaut, à confirmer).
- **Maîtres** : chaque kit a son maître, le prodige lui-même ; il enseigne quand le joueur a `Masters.Need` de maîtrise dans un kit lié (carte `Masters.Map`, d’après l’histoire ; depuis chaque départ, tous les kits sont atteignables) et qu’il gagne son duel (IA `hard`). Les épreuves d’entraînement du maître viendront ensuite.
- **Maîtrise** : gagnée par un duel décidé avec un kit appris (finir, gagner, chaque jutsu différent une fois, moins contre l’IA facile) ; jamais en entraînement, match regardé, pilote automatique ou en ligne pour l’instant.
- **Kits en pratique** : l’entraînement et le tutoriel prennent n’importe quel kit ; un duel qui compte (roster, tournoi, en ligne) exige un kit appris.
- **Argent** : un kit peut s’acheter tout de suite (produit développeur par kit, accordé une seule fois par reçu, sauvegardé avant de répondre à Roblox) ; passe 2x maîtrise ; cosmétiques, accès anticipé, abonnement, serveurs privés à venir. Jamais de tirage au sort ; le classé et le tournoi gardent un budget égal (DEC-024). Les points de compétence ne s’achètent toujours pas.
- **Sauvegarde** : profil v2 (`kits` : appris, départ, kit choisi, maîtrise, reçus), chargé à l’arrivée, sauvegardé toutes les 30 s, au départ et à l’arrêt du serveur.
- **Interrupteur** : `Config.Progression.Enabled` reste à `false` jusqu’à l’écran du roster (choix du départ, carte des maîtres, achat) ; `Live` ouvre le DataStore réel ; les identifiants de produits sont créés par l’utilisateur sur Roblox.
- **Allumé dans la bêta (13/11)**, sur la demande de l’utilisateur « avance maintenant sur la bêta qu’on soit proche de la vraie boucle du jeu » : `Enabled` et `Live` passent à `true` avec l’écran du roster (`Shared/MastersView`) ; le serveur ne l’applique que si le magasin des profils a démarré, sinon tous les kits restent ouverts. Le corps du joueur est son avatar Roblox dans ses propres duels (`Config.AvatarBody`, DEC-036). Rien n’est vendu tant que `Products` est vide. Le jeu publié ne change qu’à la prochaine publication, qui reste soumise à l’autorisation de l’utilisateur.
- **Risque** : les noms et personnages de Naruto dans un jeu qui encaisse ; à trancher avant d’activer les achats (déjà noté dans le plan bêta).

## DEC-038 — La boucle dans le monde : Konoha et la salle de l’examen, les maîtres chez eux, des arbres payés par la maîtrise (13/11)

Demande de l’utilisateur du **13/11 à 17 h 11** : « il faut vraiment que je travaille la boucle en mode le décor, les scènes, où est-ce qu’on va choisir le maître, […] les premiers déplacements. Du coup, il faut faire les arbres de compétences réelles ». Les quatre choix suivants ont été faits par l’utilisateur à 17 h 14, chacun étant l’option recommandée.

- **Le décor** : un village de Konoha compact. On y trouve la porte d’arrivée, une rue, le terrain d’entraînement, le quartier Uchiha, la maison Hyûga, les toits et les visages des Hokage. Au centre se trouve la salle des préliminaires de l’examen Chûnin : c’est de là que partent les duels et le tournoi. L’avatar du joueur arrive par la porte.
- **Les maîtres** : chacun attend chez lui, et le joueur marche jusqu’à eux. Il y prend son premier kit, se fait enseigner les autres, affronte le duel du maître et consulte l’arbre. Ceux qui n’enseignent pas encore sont visibles et disent ce qui manque.
- **Les arbres** : chaque kit de la bêta a son arbre réel (`Shared/SkillTrees`, de 120 à 150 points au maximum). Les points viennent de la maîtrise du kit : un point pour 10 de maîtrise (`Masters.points`). Jouer un kit fait donc grandir son arbre. Un kit acheté n’apporte aucun point, et les points ne s’achètent pas. Un nœud appris entre aussitôt dans le build du kit ; on l’allume ou on l’éteint entre deux matchs.
- **Les objets de kit sont des nœuds** : la gourde de Gaara, les poids de Lee et le tanto de Kakashi. L’objet est porté dès le départ, mais le ninja **du joueur** ne s’en sert qu’une fois le nœud acquis : sans lui, pas de bouclier de sable, pas de « Remove the Weights », un tanto qui reste au fourreau. Les prodiges eux-mêmes gardent tout : l’IA, les maîtres, le tournoi vu et les films. Exception : le kunai marqué de Minato est le cœur de son kit ; son nœud d’objet reste « Kunai Recall », qui ramasse un kunai planté.
- **Où l’arbre s’applique** : dans les duels qui comptent avec un kit appris, dans le duel du maître et en entraînement avec un kit appris. Un kit seulement essayé, le tournoi et le 1v1 en ligne gardent le kit entier du prodige, à budget égal (DEC-024).

## DEC-039 — La boutique, le Ryō et les paliers de l’arbre (13/11)

Demande de l’utilisateur du **13/11 à 18 h 03** : « Continue et on voit tout ce qui est boutique, UI, design, aussi vraiment les arbres de compétences, vraiment comment ça va marcher, les armes ». Les écrans ont été posés dans la planche de design « Ninja Duel : boutique, arbres et armes », puis construits dans le jeu. Les prix en Robux et les identifiants Roblox restent à fixer par l’utilisateur.

- **Deux monnaies.**
  - Le **Ryō** se gagne en jouant. Duel fini : 20 ; gagné : +30 ; la première victoire du jour compte double ; duel du maître gagné : +150. Il achète des apparences seulement, jamais un kit ni un point (`Shared/Shop`).
  - Les **Robux** achètent :
    - du temps : un kit tout de suite, la maîtrise ×2 ;
    - du statut : VIP ;
    - l’accès anticipé au prochain prodige ;
    - les apparences rares ;
    - des paquets de Ryō.
  - Les identifiants sont dans `Config.Shop`. Tant qu’ils valent 0, l’offre s’affiche « SOON » et rien n’est vendu.
- **La boutique** a cinq onglets : KITS, WEAPONS, STYLE, PASSES, RYŌ. On l’ouvre depuis le HUD de Konoha (bouton SHOP, avec le Ryō affiché) et depuis le roster.
- **Les armes.** Tout ninja porte un kunai. Les objets de kit (gourde, poids, tanto) se gagnent dans l’arbre (DEC-038). La boutique vend leur **apparence**, jamais un chiffre :
  - kunai et shuriken, peints en main, en vol et une fois plantés ;
  - le tanto de Kakashi ;
  - la gourde de Gaara.

  Les poids de Lee auront leur apparence quand leur modèle Blender existera.
- **Le style** : un bandeau de Konoha sur l’avatar du joueur (`Server/Headband`), en duel comme à Konoha (bleu de base, noir, rouge, ou aucun).
- **Les paliers de l’arbre** (`Shared/TreeTiers`). Chaque nœud a son palier (`Tier`) :
  - **palier I** dès le départ : l’objet du kit et les petits nœuds ;
  - **palier II** à 300 de maîtrise, quand le maître suivant ouvre sa porte : les routes, les esquives, les murs ;
  - **palier III** à 800 : les coups signature.

  Un nœud n’attend jamais un nœud d’un palier plus haut. Chaque palier contient assez de points pour qu’il reste un vrai choix. Le panneau de l’arbre dessine les paliers en lignes et les branches en colonnes.
- **Profil v3** : un portefeuille (Ryō, jour de la dernière première victoire) et les apparences (possédées, portées). Le passage depuis la v2 se fait sans perte. Un achat en Robux est accordé une seule fois par reçu, et seulement une fois le profil sauvegardé.


## DEC-040 — La maîtrise se gagne contre des joueurs ; en ligne, même budget pour tous ; le joueur arrive sans tenue et s’habille en ninja (14/11)

Demande de l’utilisateur du **14/11 à 21 h 09** : « la maîtrise, t’es censé la gagner en affrontant des gens, en gagnant des tournois, et peut-être pour des trucs spécifiques, avoir des leçons […] que l’utilisateur ait juste son avatar mais il arrive genre nu et on ait un petit truc de customisation de personnage […] on aura la boutique qui permettra d’acheter les skins des mentors, plus on en inventera, on va créer plusieurs sortes d’armes, plusieurs types de kunai ou de shuriken ». Ses deux choix, faits dans la foulée : « Même budget pour tous » et « Corps, visage, cheveux ».

- **La maîtrise vient d’abord des autres joueurs.**
  - Un duel en ligne décidé rapporte de la maîtrise au kit avec lequel on s’est battu, s’il est appris. Il en rapporte deux fois plus qu’un duel contre l’IA (`Masters.Gain.Versus`), et donne aussi le Ryō d’un duel.
  - Gagner un tournoi donne un bonus de maîtrise au kit du champion, en plus des matchs, et un bonus de Ryō (`Masters.Gain.Champion`, `Shop.Ryo.Champion`).
  - Les duels contre l’IA continuent de rapporter, pour qu’un joueur seul progresse aussi.
- **Les leçons des maîtres** : une leçon jouée chez le maître, pour une chose précise de son kit (par exemple le premier clone de Naruto, les poids de Lee). Elle rapporte de la maîtrise ou ouvre un nœud. Le contenu se décide leçon par leçon.
- **En ligne et dans les tournois entre joueurs, même budget pour tous.** Chaque joueur choisit ses nœuds avec le même nombre de points (`Config.Versus.Budget`), quel que soit son niveau. Tous les paliers sont ouverts dans ce build. La progression sert contre l’IA, chez les maîtres et pour les apparences. Contre un joueur, c’est le choix du build qui compte. DEC-038 est remplacée sur ce point : le kit entier du prodige ne sert plus en ligne.
- **L’arrivée sans tenue.** Le joueur garde le corps, le visage et les cheveux de son avatar Roblox. Ses vêtements et ses autres accessoires sont retirés, dans Konoha comme en duel. À la première arrivée, un petit écran de personnalisation lui fait choisir une tenue ninja simple parmi des pièces gratuites : haut, bas, bandeau et couleurs.
- **La boutique habille.**
  - Tenues des maîtres sur son propre avatar (les « skins des mentors ») ;
  - tenues inventées ;
  - plusieurs sortes de kunai et de shuriken.

  Ce sont des apparences seulement, jamais un chiffre (DEC-039). Les modèles sont faits par l’ANIMATEUR et les écrans par la discussion DESIGN.
- **Deux comptoirs** (14/11, 21 h 31 : « tout ce qu’il y a dans la boutique, c’est des Robux. Et on va créer une boutique propre au jeu avec des Ryō. Mais en soi, la boutique, c’est vraiment pour que je gagne de l’argent »).
  - La **SHOP** ne vend qu’en Robux : les kits, les tenues des maîtres, les apparences rares, les passes et les paquets de Ryō. Son but est de faire gagner de l’argent au jeu.
  - Le **marché de Konoha** vend en Ryō, la monnaie gagnée en jouant : des apparences simples (kunai, shuriken, bandeaux, pièces de tenue). On y va à pied, au croisement des rues du marché.
  - Une apparence a un seul prix, donc un seul comptoir. Ce qu’on possède se porte depuis les deux.

## DEC-041 — Des inspirations, pas des maîtres ; le premier choisi comme un starter ; l’arme du ninja, à soi (14/11)

Demande de l’utilisateur du **14/11 à 21 h 35** : « le choix du premier maître, qu’on va plutôt appeler modèle ou inspiration, parce qu’ils ont 13-14 ans, c’est pas des sensei. Moi, j’imaginais plus un choix comme un choix de starter. Et on donne […] un peu des traits humoristiques […] On choisit parmi ces trois-là dès le début pour tout le monde […] Et après, un en amène l’autre […] On n’a pas assez poussé les armes dans le jeu, mais qu’on puisse acheter genre une arme qu’on choisit, petite épée, grande épée… que des armes vues déjà dans Naruto. Et qu’on attribuera au personnage. Ça, c’est un peu indépendant du kit […] parce que c’est toi le ninja ». Il a choisi ensuite : l’arme « a ses propres coups ».

- **Des inspirations.** Naruto, Sasuke, Lee et les autres ont l’âge du joueur. Ce sont des modèles qu’il imite, pas des sensei. Le jeu les appelle des **inspirations** à l’écran : CHOOSE YOUR INSPIRATION, DUEL HIM, WANTS TO MEET YOU. Dans le code, le module s’appelle toujours `Masters`.
- **Le premier, comme un starter, rencontré en vrai** (21 h 49 : « c’était pas des fiches et tu vas vraiment les rencontrer avec ton personnage. Et tu vois, avec des petites animations, tu comprends leur état d’esprit, plus une description si tu veux » ; puis son choix : « ensemble près de la porte »).
  - Pour un nouveau joueur, Naruto, Sasuke et Lee l’attendent ensemble juste après la porte, chacun dans son humeur (`HubMap.Welcome`, `Client/HubMoods`) :
    - Naruto ne tient pas en place, mains derrière la tête ;
    - Lee s’entraîne et boxe dans le vide ;
    - Sasuke se tient à l’écart, bras croisés, et détourne la tête.
  - Le joueur va de l’un à l’autre. Sa carte (E) donne son trait drôle et ce que veut dire se battre comme lui (`Shared/Inspirations`), avec le bouton HE’S MY INSPIRATION.
  - Le choix donne le kit, et chacun rentre chez lui. Le joueur va retrouver son inspiration pour son premier duel. Chaque inspiration mène ensuite à la suivante (DEC-037).
  - Les humeurs sont des poses de code en attendant les clips Blender de l’ANIMATEUR (`Mood.<kit>`).
- **L’arme du ninja, à soi.** Indépendante du kit, elle est choisie et achetée par le joueur, parce que c’est lui le ninja. On ne prend que des armes vues dans Naruto : tanto, katana, grande épée de type Kubikiribōchō, lames de chakra, kusarigama, fūma shuriken, éventail de combat, bâton.
  - Elle a **ses propres coups** et ses animations, à puissance égale : c’est un autre style, pas une arme plus forte.
  - Son modèle et ses coups sont faits par l’ANIMATEUR. Le DEV les branche sur le bouton d’outil du combat.
  - L’arme se vend en Robux à la SHOP, et certaines peut-être en Ryō au marché (DEC-040, les deux comptoirs).

## DEC-042 — Le plan du nouveau Konoha est validé (19/11)

Réponse de l’utilisateur du **19/11 à 22 h 06** à la planche `docs/reports/konoha-plan-2026-11-19/plan_a_valider.png` (PR #134 de l’ANIMATEUR) : « intègre et ça me va ».

- **Le plan** est `Shared/KonohaLayout.luau`, généré par `tools/blender/konoha_layout.py`. Il contient :
  - les quartiers et les rues ;
  - 154 maisons de six modèles, entre 800 et 2 000 triangles chacun ;
  - les repères de Naruto, première partie ;
  - les points d’intérêt de la minicarte (`Pois`).
- **Ce qu’il garde de HubMap** : les arrivées, les 8 maîtres, l’examinateur, les duels de rue et le trio d’accueil restent à leur place.
- **Les chiffres du prouveur de carte** :
  - 18 % de vide, contre 64 % pour le village actuel ;
  - chaque surface est atteignable comme déclaré ;
  - le mur de 42 studs empêche de sortir depuis un toit.
- **Suite, dans l’ordre** :
  1. L’ANIMATEUR modélise les six maisons, à leurs budgets.
  2. Le DEV fait construire `Server/Hub` à partir de `KonohaLayout`.
  3. La DESIGN dessine la minicarte à partir de `KonohaLayout.Pois`.

## DEC-043 — Un vrai jeu, une branche commune, le DEV développeur du projet (20/11)

François, **20/11 à 21 h 36 et 21 h 47** : « ce n'est même pas une bêta, en vrai, c'est un jeu […] le pousser le plus loin possible » ; « tu n'es plus le seul commandant des places […] toutes les parties agissent sur la même place sans se marcher dessus » ; « pour la 8, t'as 90 % de liberté […] Tu es le développeur du projet. C'est toi le dev. »

- **Le but** : un jeu minimum fini, qui avance et qui se montre. Il contient les 8 prodiges complets et désirables, le nouveau Konoha (parcours ninja, 1v1 ouvert, spectateurs à l'écart), le classé et la boutique ouverte. Plan : projet `claude/jeu-fini-vision-etapes-regles-2026-11-20`, 5 étapes, chacune avec une version jouable, une page « ce qui a changé » et un Short.
- **Ses choix (questions du 20/11)** :
  - organisation : une branche et une place communes ;
  - arbres : un départ réduit et des nœuds qui transforment, plus un arbre « ninja » commun (natures de chakra, infusions sur les armes) ;
  - se comparer : un rang classé visible, des classements, des cosmétiques gagnés au mérite ;
  - vente : l'apparence, le temps, le VIP et le serveur privé+, les paquets de Ryō. Jamais de puissance ni de tirage payant au hasard.
- **Organisation** :
  - chaque discussion pousse directement sur `claude/ninja-duel-2026-10-14` ses commits sur ses propres fichiers, après `git pull --rebase`, la suite et les builds verts, sans force push (RUNBOOK § 0) ;
  - le DEV vérifie la branche chaque jour, répare, reconstruit la place commune et écrit la page de l'étape ;
  - un changement qui touche les fichiers d'une autre discussion passe par une PR relue par le DEV.
- **Les décisions** : le DEV décide de tout ce qui est dans la vision. Remontent à François :
  - publier sur Roblox ;
  - créer les produits en Robux et fixer leurs prix ;
  - supprimer une fonctionnalité qu'il a validée ;
  - changer l'identité du jeu : le combat libre, la DA mix manga/anime, l'avatar comme héros.
- **Décisions du DEV le 20/11** :
  - les prodiges s'affichent avec les titres du CM, et les rangs suivent l'échelle ninja (Academy, Genin, Chunin, Jonin, ANBU, Kage) ;
  - le jeu redevient plus clair (fin du réglage sombre du 12/11) ;
  - le classé compte tout duel entre deux joueurs, sans file d'attente ;
  - les images de la DESIGN sont envoyées sur le compte de François depuis Studio (« fais ce que tu veux », 20/11) ;
  - le DEV prépare la liste des produits, François les crée.

## DEC-044 — Les réponses du DEV à l'étape 1 : lumière de jour, un seul bandeau, les places plus dans Git, la suite sur GitHub (20/11)

Décisions du DEV (DEC-043, ses 90 %), sur les questions de l'OUTILLEUR et de l'ANIMATEUR et sur le « trop sombre » de François (20/11, 21 h 47).

- **Lumière** : le réglage sombre du 12/11 est remplacé par une lumière de jour franche (`Shared/Look`). Soleil à 14 h, exposition neutre, ambiances relevées, air plus clair. Les ombres restent pour le relief. Le bloom ne prend que ce qui brille vraiment, pour ne pas revenir à l'image brûlée du 12/11.
- **Un seul bandeau par ninja.** Un set qui porte déjà le sien (Lee, Gaara, Ember Monk, Storm Courier, Leaf Medic) prend la place du bandeau choisi. La règle se lit dans les données (`Server/Headband.owned`). Un bandeau qui a son modèle est posé par le client avec la tenue, et le bandeau de tissu disparaît.
- **Gaara court bien plus vite qu'il ne marche** : 45 × 0,85 = 38 studs/s, contre 16,5 en marche. Le comparateur calculait la course comme la marche × `SprintScale` ; le jeu, lui, fait `Movement.SprintSpeed` × `SprintScale`. Rien ne change dans le jeu ; le comparateur est à corriger.
- **Corps à armure (Korblox)** : un torse plus grand que 3 × 3 × 2 studs est remplacé par le torse standard. Ses jambes, ses bras, sa tête et ses cheveux restent les siens (`AvatarBody.plainTorso`).
- **Cheveux** : une coiffure que Roblox range parmi les chapeaux est gardée au déshabillage si son nom dit « cheveux » (`Outfit.hairInHats`). C'est à vérifier dans la cabine de l'OUTILLEUR.
- **Bandeau bleu** : plus clair, pour se lire bleu à distance de duel (fait par l'ANIMATEUR en même temps : 56, 86, 168).
- **`dist/` n'est plus dans Git.** L'agent du Mac reconstruit les 4 places depuis les sources à chaque lot, ce qui économise environ 80 Mo par reconstruction. On construit toujours avant les tests de build.
- **La suite Luau tourne sur GitHub** à chaque poussée sur la branche commune (`.github/workflows/ninja-duel-suite.yml`). Une session sans luau ni lune peut aussi lancer `tests/install_tools.sh`.

## DEC-045 — Étape 2 : le départ réduit des kits et l'arbre du ninja (21/11)

Décision du DEV (DEC-043). Plan et tâches : projet, `claude/etape2-deux-arbres-taches-2026-11-21.md`.

- **Le départ réduit.** Un joueur commence un kit avec les coups de base et 2 techniques :
  - Naruto : ShadowClone, NarutoRendan ;
  - Sasuke : PhoenixFlower, FireBloom ;
  - Lee : LeafGreatWhirlwind, DynamicEntry.

  Les autres techniques, l'objet et l'éveil se débloquent par des nœuds `Unlock`, aux paliers II et III. On commence par ces 3 kits ; les 5 autres suivent à l'étape 4.
- **Le kit complet reste** pour l'IA, les maîtres, les films, le classé et le tournoi (même budget pour tous, DEC-039).
- **L'arbre du ninja** est commun aux 8 kits. Il rapporte 1 point pour 15 de maîtrise, tous kits confondus. Ses branches :
  - la nature, une seule parmi Feu, Vent, Foudre, Terre et Eau ;
  - l'infusion : le kunai, la lame, la maîtrise ;
  - la mobilité : le mur, le second saut, le relevé ;
  - les outils : le parchemin explosif, la fumée.
- **Les infusions** ont de petits effets lisibles, auxquels l'adversaire peut toujours répondre, et au plus un toutes les 4 s. Rien de tout cela ne se vend.

## DEC-046 — Des duels courts : 2 manches gagnantes de 30 à 40 s (21/11)

François a joué l'étape 2 (21/11, 15 h 38) : « des combats trop longs, pas assez dynamiques et variés ». À la question du DEV, il répond (15 h 43) : **2 manches gagnantes de 30 à 40 s chacune**.

- `Config.DamageScale` passe de 0,6 à 1 : les coups font leurs dégâts d'origine. Cela défait le rallongement du 03/11, fait quand François trouvait les combats trop courts ; le combat a changé depuis (réduction des combos).
- **Mesuré par simulation IA contre IA**, 56 duels, une graine :
  - à 1 : 37 s par manche en moyenne (15 sous 30 s, 20 au-dessus de 40 s) ;
  - à 0,6 : environ 70 s ;
  - à 1,25 : 29 s ;
  - à 1,5 : 24 s.
- `RoundsToWin` reste à 2.
- **Gaara** fait encore les manches les plus longues (50 à 66 s), à cause de son bouclier de sable : c'est à revoir à l'étape 4.
- Contre un vrai joueur, la manche sera un peu plus longue que la simulation : on ajuste d'un cran quand François aura joué.
- **Le rythme et la variété** (situations, environnement, IA qui change de plan) font partie de l'étape 3 refondue.
- **L'IA place ses techniques plus tôt** : une technique pas encore jouée est « due » après 12 s au lieu de 14 (`AI.Variety.OweAfter`). Une manche courte montre quand même la signature du kit.

**Les autres réponses de François (21/11, 15 h 47) :**
- **Le premier combat** : un combat facile, avec les consignes au bon moment. Pas de leçon sur un mannequin avant.
- **La personnalisation** : il veut tout ce que le DEV proposait :
  - coiffures et couleurs ;
  - couleur du chakra et des jutsu ;
  - poses et émotes de victoire ;
  - auras ;
  - armes ;
  - titres ;
  - cadres de face-cam.

  La boutique doit donner envie d'acheter, et rien ne doit y rester vide.
- **La boutique montrait l'avatar de dos** (`Client/StylePreview` le tournait de 180°) : corrigé par le DEV le 21/11, le corps fait face, de trois quarts.

## DEC-047 — Étape 3 : « Konoha vit, et on s'y amuse seul » (21/11)

François (21/11, 16 h 32) : « passe étape 3, n'attends pas CM ». Plan et tâches : doc projet `claude/etape3-konoha-vit-taches-2026-11-21`.

**L'étape 3 du plan général est élargie** avec les points de DEC-046 :
- le premier combat refait (le DEV le livre en premier) ;
- des choses à faire seul dans le village ;
- le nouveau Konoha (DEC-042) et le parcours ninja ;
- le 1v1 ouvert ;
- une IA qui change de plan ;
- une boutique qui donne envie, avec toute la personnalisation demandée.

**Le premier combat** :
- un vrai combat, en une seule manche, contre un niveau d'IA `first` (le novice) ;
- un coach serveur qui envoie une consigne quand la situation se présente.

Les consignes sur un partenaire immobile disparaissent du premier lancement. Le tutoriel complet reste en ENTRAÎNEMENT.

**La règle de DEC-046 s'applique à toutes les discussions** : une tâche est finie quand elle est belle et donne envie.

**Décisions du DEV en route (21/11, DEC-043)** :
- **le village du plan partout, ND-JEU compris** (`Config.Hub.Layout = "konoha2"`) : la minicarte de la DESIGN et les choses à faire seul sont sur le plan. Les maisons de l'ancien village habillent les lots tant que les modèles du plan manquent. `"classic"` reste comme marche arrière ;
- **un duel demandé en se promenant se joue près de soi** (`Matches.nearSite`), dans la place libre la plus proche ; le stade garde le tournoi et les duels demandés hors de Konoha ;
- **l'IA presse par défaut** et coupe par de courts moments à distance ou en attente : les plans ne doivent pas rallonger les duels.
- (22/11) **`DamageScale` 0,9** : d'après le joueur simulé de l'OUTILLEUR, environ 31 s par manche contre normal dans Studio ;
- (22/11) **titres** : la boutique ne montre que les titres que le profil sait compter ; une seule ligne de titre (le choisi, sinon celui de l'Examen) ;
- (22/11) **médailles de la course des toits** : or 27 s, argent 34 s, bronze 45 s.
- (23/11) **le tissu de Konoha est généré pour la course sur les toits** (`tools/village`, méthode de l'ANIMATEUR) : les repères, les rues et les places restent ceux de `konoha_layout.py` ; les maisons, les passerelles et la course des toits sont générés, et un candidat n'entre dans le jeu que s'il bat le plan d'avant. La course des toits suit le plan (`KonohaLayout.Race`).


## DEC-048 — Étape 4 : « Les 8 complets », et se déplacer en ninja (23/11)

François (23/11, 1 h 02) : « ajoute animateur push et passe à l'étape 4 réellement ». Plan et tâches : doc projet `claude/etape4-les-8-complets-taches-2026-11-23`.

**L'étape 4 du plan général** (§ 3) amène Neji, Gaara, Kakashi, Itachi et Minato au niveau des trois premiers : départ réduit, arbre, transformation, animations refaites. Elle ajoute le tournoi où l'on entre avec son kit et ses points, et des classements par kit. **Elle est élargie** au déplacement ninja dans Konoha, après la remarque de François sur l'étape 3 : « pas du tout ninja feel », « tout doit être dans cet esprit ».

**Décisions du DEV (DEC-043)** :
- **Départ réduit des 5** (comme DEC-045) :
  - Minato : Marked Kunai et Flying Thunder God ;
  - Itachi : Shadow Shuriken et Sharingan Read ;
  - Neji : Vacuum Palm et Rotation ;
  - Gaara : Sand Shuriken et Sand Armor ;
  - Kakashi : Tracking Fang et Lightning Cut.

  Le reste s'apprend au palier II (300) et au palier III (800) avec l'éveil. Chaque arbre reste dans ses 150 points.
- **Transformations** :
  - Minato : Cut and Flash ;
  - Itachi : Fire Geometry ;
  - Neji : Palm Barrage ;

  - Gaara : Desert Funeral. Le Cercueil de sable part en trois vagues en éventail, et chaque corps touché est lié puis enseveli une seule fois.

  Celle de Kakashi viendra avec son comportement en combat et les clips de l'ANIMATEUR : un nœud qui ne fait que changer un nombre n'en est pas une.
  - **Kakashi (DEV, 23/11 soir, sur la proposition de l'ANIMATEUR) : RAIKIRI: TRACKED.** Quand ses chiens (`TrackingFang`) tiennent un corps, sa Lame de foudre lâchée dans les 3 s part en ligne droite sur ce corps et traverse une esquive ; la garde la tient toujours. Réplique « RAIKIRI ». Choisie plutôt que COPY TWICE : elle se lit d'un regard (les chiens marquent, l'éclair suit la marque) et tout existe déjà. Le serveur vient avec le clip `Copycat.Raikiri` et l'effet `raikiri_trail` de l'ANIMATEUR.
- **Tournoi** : une construction de 100 points (bracket Advanced), la même pour tous, avec tout l'arbre ouvert. Les techniques et l'éveil (`Learn*`) sont des nœuds comme les autres. Sans choix, le jeu prend sa construction si elle tient dans le budget, sinon il la complète jusqu'au budget.
- **Classements par kit** : un tableau par kit, celui de sa maîtrise, mis à jour à chaque gain.
- **Le promeneur** est posé par les clips du kit (`Client/HubBody`), sans publication d'Animation :
  - la course sur le mur à la manière de l'anime ;
  - le second saut est un bond ;
  - la roulade à la réception.

## DEC-049 — Étape 5 : « Ouverture » (23/11)

François (23/11, 18 h 21) : « maintenant étape 5, avec les messages à envoyer à toutes les autres parties ». Plan, tâches et messages : doc projet `claude/etape5-ouverture-taches-2026-11-23`.

**Décisions du DEV (DEC-043)** :
- **L'ouverture se fait en trois temps** :
  1. une place de test privée « Ninja Duel – TEST », séparée du vrai jeu, pour 3 à 5 joueurs invités par François (sa permission pour publier cette place) ;
  2. on corrige ;
  3. François publie le vrai jeu quand la liste « prêt à publier » est verte.
- **Les offres** :
  - **ajoutées** : VIP (nom doré, cape, étiquette, rien qui fasse gagner), le lot des 8 tenues des prodiges, SERVEUR PRIVÉ+ (le propriétaire lance un tournoi entre amis) ;
  - **retirées** : MORE BUILDS (8 constructions par kit sont déjà gratuites) et EARLY ACCESS (pas de 9e prodige à vendre avant qu'il existe).
- **La section de l'étape 4 de chaque discussion passe avant son étape 5** : on n'ouvre pas avec 5 kits pas finis.
- **La priorité n° 1 du DEV** : que les autres joueurs voient le corps ninja du promeneur. Aujourd'hui, seul son propre écran le pose ; ce que le client écrit sur les articulations ne se transmet pas.
- **Les auras ne se vendent pas en Robux** (la règle du 20/11 : les auras se gagnent au mérite). THUNDER HALO et SHADOW VEIL, ajoutées en Robux à l'étape 3, restent à 0 dans `Config.Shop.Products`. L'ANIMATEUR en fait des récompenses ou des achats en Ryō.
- **Les offres que le jeu sait donner** : 2 passes et 33 produits. La liste pour François est dans les docs projet `claude/produits-passes-a-creer-2026-11-20` et `claude/produits-passes-maj-etape5-2026-11-23`.

## DEC-050 — Rien ne reste à côté du jeu (23/11)

François (23/11, 21 h) : « tout ce qui a été fait doit être ajouté » ; « comment se fait-il que tu n'aies pas tous les ajouts alors que la méthode de travail est censée éviter ces problèmes ? »

Ce qui manquait venait de deux trous de la méthode :
- **le travail d'avant DEC-043** (03–14/11), resté sur des branches à côté. Il était noté « non intégré » le 07/11, et personne ne l'a repris ;
- **une PR qui attend** : le CM a mis ses codes dans une PR parce qu'elle touchait un test du DEV, et le DEV ne regardait pas les branches.

Les règles :
- **Chaque discussion pousse sur la branche commune**, même quand elle touche un fichier d'une autre discussion, si la suite et les builds sont verts. Elle le dit dans `SINCE_LAST_CLAUDE`. Pas de PR ni de branche qui attend.
- **Le DEV lance `python3 tools/branches/unmerged.py` à chaque passe**, avant d'annoncer quoi que ce soit. Le script liste toute branche qui a du travail absent de la branche commune (code 1 s'il en reste). Ce qu'il liste est intégré dans la passe, ou jugé avec sa raison dans la liste `ALREADY_JUDGED` du script.
- **Les branches `work/*`** restent des brouillons (« wip », « scratch ») ; le script les ignore. Une livraison n'existe que sur la branche commune.
- **`main` suit la branche commune** (avance rapide), à chaque poussée du DEV. Ça ne publie rien sur Roblox.

## DEC-051 — Plus d'étapes : des passes communes, François chef opérationnel (23/11)

François (23/11, 22 h 22–22 h 30) : « rien ne va » (la ville, les murs et les toits qu'on traverse, TRY THIS KIT, les habits du départ, son kit à tout moment, des PNJ à combattre, les bugs, les écrans), puis : « tu oublies ces étapes, je vais repasser en chef opérationnel et te dire ce qui va pas après chaque grosse passe commune de travail ».

- **Les étapes du plan du 20/11 s'arrêtent là.** Le travail se fait en passes communes : le DEV et les autres discussions, une liste de tâches chacun. À la fin de chaque passe, François joue et dit ce qui ne va pas.
- **La passe 1** est dans le doc projet `claude/passe-commune-1-remise-a-plat-2026-11-23` : collisions qui suivent les modèles, une nouvelle ville (du vrai et du généré, d'après des villages japonais réels, la falaise, la porte, la rue principale et Ichiraku gardées), les jutsus à tout moment dans Konoha, des PNJ qui rackettent, TRY THIS KIT, les habits du départ, les écrans.
- **Claude reprend Studio quand François le lui laisse.** Il joue comme un joueur avant de dire qu'une passe est finie. Les tests seuls ne voient ni ce qu'on traverse, ni ce qui est laid.

## DEC-052 — Un seul jeu, une seule place, et on teste dans le jeu (23/11, 23 h 30)

François (23/11) : « je veux qu'on arrête de faire 10 000 places, on doit avoir 10-12 grand max, on perd de l'info sinon » ; « ne prends pas l'écran, utilise des skills pour utiliser ton œil sans l'ordi » ; « tout doit être pensé comme un seul jeu et pouvoir tester dans le jeu, c'est beaucoup plus logique ».

- **Une seule place de travail : `~/Documents/NinjaDuel/PLACES/NinjaDuel.rbxlx`.** C'est le jeu, avec ses outils de dev (F6, F7), de tournage et les robots qu'on y lance. La place commune (`tools/mac/place_commune.py`) la reconstruit après chaque lot (profil `--capture`). ND-JEU, ND-DEV, ND-QA et ND-FILM n'existent plus.
- **On teste dans le jeu**, pas dans des copies. Les robots de l'OUTILLEUR, le tournage du CM, les vérifications de chaque discussion tournent dans cette place, pendant un Play. On ne fabrique plus de place par commit ni par outil.
- **Le profil release** ne se construit que pour publier (`dist/`, le pré-vol). On ne l'ouvre pas pour travailler.
- **Au plus 10 à 12 places** sur le Mac, toutes discussions confondues. Les 13 copies du LAB et l'essai de tournage du 19/11 sont rangés dans `NinjaDuel/_a_supprimer/places-2026-11-23`, à supprimer avec l'accord de François.
- **L'œil de Claude, sans prendre l'écran** : les outils de Roblox Studio (captures, lecture de l'état et de la sortie, robots), et les rendus et preuves sans Studio (`tools/syphodev`, `tools/village`). Jamais la souris ni le clavier de François.
- **À la fin de chaque passe commune**, le DEV joue 10 à 15 minutes dans la place, de cette façon, et relève ce qui ne va pas avant de livrer la passe.

## DEC-053 — Le CM ne fait plus qu'une série : « MY AVATAR VS THE 8 » (24/11, 13 h 28)

François (24/11) : « À partir de ce soir, le CM ne fait plus qu'une série de Shorts, MY AVATAR VS THE 8 : l'avatar du joueur bat les 8 prodiges un par un, dans des défis de rue, en combats IA contre IA cadrés mais pas scriptés. Le CM filme dans la seule place du jeu, sans prendre l'écran, sur un créneau d'environ 30 min par jour vers 17 h. » Le détail est dans le doc projet `claude/cm-serie-my-avatar-vs-the-8-2026-11-24`.

- **Une série, un épisode par jour.** C'est l'objectif réel du jeu : battre le défi de rue de chaque inspiration, jusqu'à STUDENT OF THE EIGHT. Les vidéos isolées s'arrêtent.
- **On ne montre que ce que le jeu fait.** Aujourd'hui, un défi gagné donne de la maîtrise, compte le prodige comme battu, et les 8 donnent le titre. Il ne donne ni jutsu ni kit.
- **Le tournage se fait dans la place du jeu (DEC-052), pendant un Play, sans l'écran de François.** Le défi est lancé par l'op `challengeFilm` (`Server/DevChallengeFilm`). Le CM annonce quand il prend la place et quand il la rend. Pendant son créneau, les autres discussions ne lancent rien dedans.
- **Les quatre ajouts servent aussi le joueur :**
  1. le défi en bulle, puis la carte VS ;
  2. le coup final au ralenti ;
  3. les têtes de la face-cam qui réagissent ;
  4. le tableau des 8 dans Konoha.

  Ils sont répartis entre DEV, DESIGN et ANIMATEUR (SINCE_LAST_CLAUDE, INBOX-DEV-SERIE8).
- **Les 8 inspirations peuvent défier le joueur,** celle de son propre kit comprise. Avant, il devait changer de kit pour avoir STUDENT OF THE EIGHT.

## DEC-054 — Passe commune 2 : un jeu jouable et filmable (26/11, 13 h 24)

François (26/11) : « je veux que tu travailles en autonomie sur le jeu comme un humain, en testant ce que tu crées en jeu ». Le détail est dans le doc projet `claude/passe-commune-2-jouable-filmable-2026-11-26`. But de la passe : que le CM puisse faire des clips superbes, donc pas de bug en combat, pas d'incohérence, des vêtements bien posés, un HUD propre.

- **L'intro.** Le joueur apparaît dans une clairière de la forêt, hors du mur, avec une tenue de base. « Je veux plus qu'il apparaisse nu » : la règle du 14/11 (arriver sans vêtements) est remplacée. Un PNJ lui barre la route, pour un combat d'une manche très court, sans technique. Un chemin mène à la grande porte, où il crée son perso (tenue, cheveux, bandeau). Ensuite seulement vient Konoha.
- **Le déplacement dans le village.** Chaque situation a sa vraie animation : marche, course, sprint, saut, double saut, mur, réception, arrêt. Chaque situation a trois stades, qui suivent la progression du joueur : débutant maladroit, entraîné, ninja.
- **Les tenues et les armes se font pièce par pièce,** vérifiées dans le jeu sur de vrais avatars Roblox de plusieurs corps. Ce qui ne va pas sur l'avatar n'est pas vendu.
- **L'ambiance de Konoha** est chaude et vivante, avec un humour burlesque : lumière de fin d'après-midi, couleurs chaudes, passants drôles, sons de rue.
- **Le suivi.** Chaque discussion teste dans le jeu par les outils de Studio, sans l'écran de François (DEC-052), et lui envoie des captures et de courtes vidéos au fil de l'eau.

## DEC-055 — Passe commune 3 : le tournoi de l'Ōtsutsuki, un seul corps, un village qui sonne (26/11, 21 h 33)

François (26/11) : passer à la suite et « se rapprocher de la fin » du jeu ; « une espèce de petite histoire quand même, sans en faire un jeu d'histoire, c'est clairement un jeu de baston » ; que les animations, les ultimes et les kits paraissent bien ; le déplacement ninja et la ville ne sont pas au point ; « qu'on puisse utiliser nos attaques et tout quand on se balade, ça y est pas » ; le son et l'ambiance non plus. Le détail est dans le doc projet `claude/passe-commune-3-tournoi-otsutsuki-2026-11-26`.

- **L'histoire, en chapitres de combat** (choix de François) : son Ōtsutsuki organise un tournoi mystérieux. Inconnu sorti de la forêt, le joueur bat les 8 prodiges (un sceau chacun), puis l'Examen, puis l'Ōtsutsuki en finale, qui revient ensuite chaque week-end. Chaque chapitre est un combat ; l'histoire tient en 2 à 4 bulles de manga qu'on peut passer, jamais un film.
- **Un seul corps** : le corps qui se promène dans Konoha est celui qui se bat. Coups, techniques et outils marchent partout. L'ultime reste réservé aux combats. Mannequins, objets, voyous et prodiges se frappent. **Le premier coup sur un joueur est un défi** (choix de François) : s'il riposte ou accepte, le 1v1 démarre sur place, sans écran, et les autres regardent.
- **Le son** (choix de François) : une musique douce, japonisante, prise dans la bibliothèque de Roblox, qui change en duel et en finale, plus les sons de la rue par quartier. Chaque coup, chaque technique et chaque ultime a son son.
- **Les 8 kits et leurs ultimes** se montrent au niveau de la référence (la vidéo TikTok d'Itachi). Chaque ultime est une cinématique courte, de 2 à 3 s.
- **La méthode reste DEC-052** : un seul jeu, on teste dans le jeu, avec des captures avant/après, sans l'écran de François.

<a id="dec-073"></a>
## DEC-073 — La bêta : huit combattants, les nouveaux écrans partout et rien de l'ancien style, pas de produits Robux (François, 31/12, 14 h 51 à 15 h 15)

François, 14 h 53, à mes six questions : « Oui, oui il faut que ts les écrans aient le même niveau de finition, y compris pr les conversations etc, oui, c quoi manche one juteux legt, et pr la boutique on refera une passe uniquement comme ça mais je veux pas de mix antre l'ancien style de menu et le nouveau ». À l'OUTILLEUR, 15 h 03 : « avec les nouveaux écrans ». À l'OUTILLEUR, 15 h 15 : « pour les produits Roblox de la boutique. On va les créer plus tard. »

Le cadre est son message de 14 h 51 (« NINJA DUEL — CONVERGENCE FINALE BÊTA — 1er/2 janvier 2027 ») : une seule version candidate, un seul commit identifié, un seul verdict collectif. **Aucune publication sans son GO explicite.**

- **Huit combattants** à la sortie. Les douze autres viennent après.
- **Les nouveaux écrans sont allumés pour tous** (`Config.UI4 = true`), conversations comprises, au même niveau de finition. **Aucun ancien écran, aucune ancienne lettre à côté.** `tests/NoMix` le vérifie. Les anciens restent dans le code tant que la bêta n'est pas sortie (retour possible par `Config.UI4`).
- **Le chat de Roblox** est ouvert au village et fermé en combat (`Config.VillageChat`).
- **Aucun produit Robux dans la bêta.** Ce qui n'a pas de produit ne s'affiche pas (`Config.Shop.Unsold = false`) ; un numéro donné dans `Shared/Config` le fait revenir. La boutique en Robux aura sa propre passe, dans le nouveau style.
- **La manche ONE JUTSU LEFT** reste éteinte : il a demandé ce que c'est, il ne l'a pas demandée pour cette sortie.

<a id="dec-072"></a>
## DEC-072 — L'intelligence de Claude pour ce qui en demande ; le reste aux scripts, aux index et aux preuves reprises (François, 31/12, 13 h 50)

François : « Je veux que Claude utilise son intelligence pour les tâches qui nécessitent réellement de l'intelligence. » Le brief complet : [archive](../archive/requests/2026-12-31-optimisation-consommation-ia.md). L'audit et ses mesures : [rapport](../reports/optimisation-ia-2026-12-31/AUDIT.md). Le travail : [METH-002](MASTER_BACKLOG.md#meth-002--moins-de-tokens-par-demande-sans-perdre-en-qualité).

- **On améliore ce qui existe.** Pas de nouveau système de documents, pas de nouveau moteur, pas d'outil sans bénéfice mesuré. Les sept documents actifs restent les seuls propriétaires.
- **Un skill se charge quand la demande le concerne.** Remplace « à chaque demande tu les utilises » (14/11).
- **Une preuve se reprend seulement si le jeu et tout ce que l'essai a lu sont identiques.** On n'affaiblit aucun essai, on ne supprime ni la suite complète avant une livraison, ni le parcours joueur, ni l'observation du build final en mouvement.
- **Les chiffres ne remplacent pas l'œil** : une mesure approximative n'est pas un défaut confirmé, et les choix artistiques validés ne s'automatisent pas.
- **Ça ne passe jamais devant la bêta** : aucune publication, aucune réécriture du jeu pour ce chantier.

<a id="dec-071"></a>
## DEC-071 — Une grosse mise à jour par semaine sur Roblox, avec ou sans joueurs ; la pub quand le jeu est fini (François, 26/12, 1 h 18)

François, à l'OUTILLEUR : « moi je suis d'avis que maintenant chaque grosse maj soit faite direct sur roblox peu importe si on a des joueurs ou pas, on va dire une/semaine, et quand on a un jeu fini on le pub mais là de toutes façons on a pas les moins de 16 ».

- **Remplace** la décision du 19/12 de ne pas publier la version du moment, et la partie de DEC-070 qui attendait un jeu fini pour sortir. Les sept points de DEC-070 restent la définition du jeu fini.
- **Une fois par semaine**, la dernière grosse mise à jour part sur le jeu public (univers 10774567237). Elle part même si personne n'y joue encore.
- **La pub Roblox** (Ads Manager) attend le jeu fini.
- **Le jeu reste pour les 16 ans et plus.** Les moins de 16 ans ne sont pas visés pour l'instant (DEC-070, Kids & Select : il faut 100 joueurs de 16 ans et plus).
- **Restent à décider avec François** : le jour de la semaine, qui publie (DEV ou CM), et le mot qui accompagne chaque mise à jour (CM). Chaque publication garde son go de François tant qu'il n'a pas dit le contraire.
- **Son avis sur la sensation** (même message) : « pour l'instant j'ai pas encore totalement cette impression mais y a du mieux ». La phrase visée est « j'ai l'impression d'être ce ninja ».

<a id="dec-070"></a>
## DEC-070 — Le jeu fini, selon François ; pas d'histoire, pas de quêtes, un tournoi par semaine (François, 24/12, 0 h 25 et 0 h 35)

François, 0 h 35 : « Il n'y aura pas de réel testeur au jeu, à part moi, peut-être je le testerai une fois sur la Play de mon frère. Mais avant ça, il faut que le jeu soit fini et qu'on soit déjà dans l'état de le sortir, ce qui n'est pas le cas. Pour moi, le jeu fini, ce serait un village esthétique, une intro cohérente, un moteur de combat jouissif, des animations jouissives aussi, un déplacement dans le village vraiment libre et ninja. L'obtention de tous les [maîtres], je te rappelle que de base on en a 20. L'envie de faire plus de matchs, de jouer en ranked, etc. »

(Il dicte : « tous les matchs » est lu « tous les maîtres », il a été prévenu de cette lecture.)

François au CM, 0 h 25 (rapporté dans le doc projet `claude/stats-clips-et-cap-2026-12-24`) : on se tape dans un petit village ; pas d'open world, pas d'histoire, pas de quêtes ; des tournois toutes les semaines.

**Fini veut dire ces sept points, jugés par François en jouant.** Rien d'autre ne passe avant.

| Point | Porté par | C'est fini quand |
|---|---|---|
| 1. Un village esthétique | ANIMATEUR | il dit oui, quartier par quartier |
| 2. Une intro cohérente | ANIMATEUR (la scène), DEV (les règles), CM (les mots) | il la regarde sans la passer et sait pourquoi il est là |
| 3. Un moteur de combat jouissif | DEV | il relance un duel sans qu'on le lui demande |
| 4. Des animations jouissives | ANIMATEUR | THE AVENGER lui plaît d'abord, puis les autres sur ce modèle |
| 5. Un déplacement vraiment libre et ninja | DEV | il monte partout, rien ne l'arrête |
| 6. Les 20 maîtres à obtenir | DEV (règles, arbre, accès), ANIMATEUR (clips, tenue), DESIGN (visage), CM (mots) | chacun arrive complet, jamais à moitié |
| 7. L'envie d'enchaîner et de monter en ranked | DEV | le rang bouge quand il joue seul, et le combat suivant est à un bouton |

**Ce que ça change.**
- **Aucun test avec des inconnus, aucune copie privée.** Le duel à deux joueurs reste vérifié par les robots. La copie privée proposée le 24/12 est abandonnée.
- **La PlayStation compte** : tout le jeu se joue et se quitte à la manette.
- **Plus de petite histoire en chapitres** (remplace STORY-001 et la partie « histoire » de DEC-055) : ni chapitres, ni sceaux qui ouvrent la suite, ni bulles d'histoire. L'Ōtsutsuki reste l'hôte du tournoi et son dernier combat.
- **Plus de quêtes du jour ni de jours d'affilée** (remplace DailyQuests). Les Ryō viennent des combats et des rangs.
- **Le classé se joue seul** (corrige DEC-043 : « un duel contre l'IA ne bouge jamais la cote »). Des rivaux du village, joués par l'ordinateur et annoncés comme tels, ont une cote vraie : leur force est mesurée par des combats simulés.
- **Les 12 maîtres qui manquent**, mesurés par `tools/kits/les_vingt.luau` : ils ont 2 à 4 techniques et leurs règles, mais aucun clip Blender (les 8 en ont de 139 à 161), aucun jutsu de signes, aucun arbre, aucune tenue, aucune place au village.

**L'ordre** : THE AVENGER seul jusqu'à ce que François soit content (3 et 4) ; les sept autres sur ce modèle ; les douze ensuite, trois par trois. Le village et l'intro avancent en même temps. Le DEV fait d'abord le point 7.

<a id="dec-069"></a>
## DEC-069 — Le DEV ne touche plus aux plans, aux tenues ni aux bâtiments (François, 22/12, 13 h 51)

François : « je ne veux plus que tu touches aux plans, aux tenues ou aux bâtiments, ta vision n'est plus celle que je veux ».

- **Abandonnés** : le village du plan 01 (DEC-066) et le plan 02 (DEC-068), avec leurs maisons et leur forêt. Aucun de leurs modèles n'est publié, rien n'en est en jeu. Leurs fichiers restent dans le dépôt, personne ne s'en sert sans que François le demande.
- **Le DEV ne fait plus aucun plan du village**, donc pas non plus le plan de données demandé par le DESIGN et attendu par l'ANIMATEUR.
- **Les tenues** (bandit compris), les bâtiments, la forêt et tout ce qui se voit sur la map : ANIMATEUR, avec les planches du DESIGN et le oui de François.
- **Le DEV garde les règles du jeu** : combats, kits, arbres, déplacements, duels dans la rue, classement, bugs, collisions, intégration.

## DEC-068 — La map à l'ANIMATEUR seul ; les consignes du DESIGN suivies ; un plan à nous (François, 22/12, 2 h 05 et 3 h 10)

- **2 h 05**, à la question de l'ANIMATEUR, François choisit « ANIMATEUR seul » : tout ce qui se voit sur la map passe par lui, en Blender, quartier par quartier (planche, oui de François, jeu). Le DEV garde les règles : duels, chutes, ce qui casse, collisions.
- **3 h 10** : « consigne design suis les ». L'envoi des 537 meshes du plan 01 est arrêté : ce village reste éteint, l'ancien reste en jeu.
- **Ce que le DEV fait pour le DESIGN** :
  - la lumière de sa planche KK3, dans le village et la forêt seulement (`Shared/Look.VILLAGE`) ; le stade garde son soleil haut (14/11) ;
  - le nouveau plan de données : `tools/blender/plan02_data.py`.
- **Le plan 02 est à nous.** Le DEV ne recopie ni la carte ni les bâtiments de l'œuvre, même modifiés. Il reprend ce qui sert au jeu (1 800 studs, trois vagues, pas de rampe, maisons du plan 01, une règle écrite par maison) avec notre forme, nos places et nos noms : un village en gradins autour de son stade.
- ~~À valider par François : ce plan, puis le nom du village.~~ Plan abandonné le 22/12 (DEC-069).

## DEC-067 — Rien n'est fini tant que ce n'est pas dans sa place ; retour au cahier des charges du 20/11 (François, 22/12 2 h 05)

François : « ça ne va pas du tout », puis « déjà j'ai l'impression que tout ce qu'on fait n'est pas dans le jeu depuis hier, et par rapport au cahier des charges de base on s'éloigne ».

**Ce qui est vrai (vérifié le 22/12 à 2 h 15).**
- `PLACES/NinjaDuel.rbxlx` datait du 21/12, 23 h 19 : ouverte dans Studio, elle n'est pas remplacée. Tout le reste attendait dans `_prochaine`.
- Le cahier des charges (`claude/jeu-fini-vision-etapes-regles-2026-11-20.md`, VISION.md) parle d'abord de l'avatar, des duels dans la rue, de kits et d'arbres qui changent la façon de jouer, et veut « que ça avance et que ça se voie ». Depuis le 19/12, le DEV n'a fait que du décor.

**La règle, pour toutes les discussions.**
- Une livraison se montre par une **capture du jeu**, prise dans la place à jour. Un rendu Blender reste une étape et se présente comme tel.
- Une chose qui ne peut pas entrer dans le jeu le jour même (envoi bloqué, place ouverte) se dit tout de suite, avec ce qui bloque.
- Quand une discussion a fini avec la place commune, elle ferme sa fenêtre, pour que la version suivante se pose.

**L'ordre du DEV (à corriger par François si besoin).**
1. Plus de nouveau décor : mettre en jeu ce qui est prêt (DEC-066).
2. Jouer le début en entier dans Studio (forêt, bandit, porte, village, premier duel de rue) et corriger ce qui casse.
3. Revenir aux kits et aux deux arbres (étape 2 du cahier des charges).

## DEC-066 — Le village suit le plan de François, sans rampe : on monte en ninja (François, 21/12 23 h 33 et 22/12 0 h 29, 0 h 54, 1 h 19)

Le plan « plan de jeu 01 » (21/12, 23 h 33) est la base du nouveau village : `docs/reports/village/plan-2026-12-22/plan_de_jeu_01.pdf`. François, 0 h 29 : « rends ça joli et adapté aux courses, mouvements, monde ninja ». 0 h 54 : « pas de rampe on est des ninjas ». 1 h 19, sur l'hôpital : « prends anim » (la planche de l'ANIMATEUR).

**La règle.**
- **Aucune rampe ni escalier** pour monter quelque part. On court sur les murs, on saute, on bondit. Une pente ne se trouve que sur un toit.
- **Une voie** (`plan01_places.runway`, solide de type `U`, attribut `NinjaRun`) : planches bleu nuit entre deux poteaux rouges, un coup de pinceau, des empreintes, une cloche en haut. Partout où on la voit, on court jusqu'en haut d'une traite.
- **Des empreintes de pas** sur un mur ou un tronc disent « ça se court ». Pas d'échelle.
- **Des appuis à un saut l'un de l'autre** : 7 studs de plus à chaque poteau (le saut monte à 9,8).
- **On court sur l'eau** (`WaterSheet`, `Client/WaterRunFX`).
- **L'hôpital, l'académie et la porte** suivent la planche de l'ANIMATEUR (volumes et couleurs), aux tailles du plan.
- Studs finaux partout : le plan ne passe jamais par le facteur 1,95. Les règles du plan (cercles de duel vides, avenue libre, rue du marché libre) sont vérifiées par `plan01_village.py check`.
- DEC-064 reste valable : formes, noms et couleurs à nous.

**Qui** : DEV pour le village, ses règles et ses modèles (`tools/blender/plan01*.py`). Un nouveau lieu passe par ces fichiers, pas par `DistrictKit`, qui reste celui de l'ancien village.

<a id="dec-065"></a>
## DEC-065 — Tout ce qui est dans le jeu passe par Blender (François, 21/12 23 h 03)

François : « il faut que tt ce qui est dans le jeu passe par blender et dis ça a ttes les conv ». Dit en refusant un personnage et une bourse assemblés avec des formes de Roblox.

**La règle.** Tout ce qui se voit en 3D est modélisé ou repris dans Blender avant d'entrer dans le jeu : personnages, tenues, cheveux, armes, objets, décor, formes des techniques, animations. Elle vaut aussi pour les clips.
- **Plus d'assemblage de Parts** comme rendu final. Un essai en Parts reste un essai et n'est pas montré comme un résultat.
- **Un modèle importé** (arbres, etc.) passe par Blender : échelle, nettoyage, couleurs, ombres.
- **Chaque modèle garde sa source** : le `.blend` dans `~/Documents/NinjaDuel/BLENDER/`, le script dans `tools/blender/` s'il est généré.
- **Sans toucher à l'écran de François** : Blender se lance en arrière-plan (`execute_blender_code_for_cli`).
- La règle de création de DEC-064 reste valable : formes, motifs et couleurs à nous.

Lecture du CM, à corriger par François si besoin : les images d'interface, les sons et les réglages de lumière ne sont pas concernés.

**Qui** : ANIMATEUR pour les modèles ; DEV, OUTILLEUR, DESIGN et CM lui passent leurs besoins ou suivent la même chaîne. Exemple complet : `tools/blender/percepteur_model.py` (formes), `percepteur_blender.py` (ombres, `.blend`, FBX, rendus), `percepteur_pack.py` (vers Studio).

<a id="dec-064"></a>
## DEC-064 — Le village refait lieu par lieu, avec des lieux forts à nous (François, 21/12 21 h 51)

François : passer à toute la création du village, « avec notamment des endroits iconiques comme le haut de l'hôpital, l'académie » ; et corriger les bugs du début (les poids sur son avatar, la scène d'entrée).

**La règle de création (DEV).** Ce qu'on modélise à partir d'ici est une création à nous : le nom du village, ses emblèmes, ses bâtiments, leurs formes et leurs couleurs. On garde les idées de lieux (un toit d'hôpital où l'on se bat, une académie, une grande porte, une falaise sculptée), pas le dessin d'une série existante. Même règle pour les tenues : silhouettes, motifs et couleurs à nous. Cela change le choix « iconiques de l'anime » de DEC-063 : à confirmer avec François. Ce qui est déjà dans le jeu n'est pas touché par cette décision. **Précision de François (21/12, 23 h 03, au DESIGN) : le village garde le nom Konoha** ; l'emblème, les bâtiments, leurs formes et leurs couleurs sont à nous.

**Un lieu fort, c'est** : une silhouette qu'on reconnaît de loin, une chose à y faire, un duel qui ne se joue que là.

| Vague | Lieu | Où (plan) | Ce qu'on voit de loin | Ce qu'on y fait |
|---|---|---|---|---|
| 1 | **Le toit de l'hôpital** | (-66, -160) | Des draps blancs qui claquent au vent, deux citernes de cuivre, une verrière | Duel sur le toit : les draps cachent et se déchirent, une citerne crevée inonde le sol, on peut tomber dans la rue |
| 1 | **L'académie et sa cour** | (66, -160) | Un long toit bleu ardoise, une cloche, un mur de cibles peintes | Les leçons courtes, le mur de cibles à battre, la cloche qui lance un défi |
| 1 | **La grande porte** | (0, 200) | Deux piliers penchés, une poutre en vague, des lanternes ambrées | L'arrivée, la première vue sur le village |
| 2 | **La falaise des champions** | (0, -214) | Les têtes des derniers vainqueurs du tournoi (elles changent) | Monter tout en haut, voir son visage quand on gagne |
| 2 | **Les bains et la rivière** | à placer, bord ouest | Vapeur, pont courbe, roue à eau | Courir sur l'eau, duel sur le pont |
| 2 | **Les ruelles et le comptoir de nouilles** | (180, -3) et (-26, 112) | Auvents, fils, enseignes, vapeur du comptoir | Duel resserré, courses de murs, un bonus à manger |
| 3 | **La tour de guet, la colline aux cerfs-volants, le sanctuaire de la forêt** | à placer | Une silhouette haute par côté du village | Repères pour s'orienter, défis de parcours |

(Coordonnées du plan : ×1,95, puis z − 2400 pour le monde.)

**La manière**, la même que pour les tenues : une planche de silhouettes que François valide, puis le kit (20 à 40 pièces), la pose à la main (`DistrictKit`), la planche avant et après, le oui de François (`enabled`).

**Qui** : ANIMATEUR, silhouettes puis kit. OUTILLEUR, envoi en série et planches. DESIGN, l'emblème du village, les enseignes, la carte. DEV, les règles de chaque lieu (duel du toit, chute, cloche, draps et citernes cassables) et le remplacement des maisons générées.

Suivi : [VILLAGE-001](MASTER_BACKLOG.md#village-001), [KONOHA-002](MASTER_BACKLOG.md#konoha-002).

<a id="dec-063"></a>
## DEC-063 — La garde-robe refaite entièrement : pièces à superposer, deux sources de style, rendu anime avec plis (François, 21/12 00 h 17)

François : « toutes ces tenues sont à revoir, et la manière dont on va les aborder ». Ses choix (questions du DEV, 00 h 20) :
- **Style : les deux.** Les tenues des inspirations, en boutique, sont iconiques et reconnaissables comme dans l'anime. La base et les pièces à combiner sont originales, dans l'esprit de Konoha.
- **Structure : des pièces à superposer**, comme les ninjas de l'anime.
  - Les couches, de l'intérieur vers l'extérieur :
    - sous-couche (résille, col roulé) ;
    - haut (tunique, haut à col, kimono croisé, sans manches) ;
    - gilet (gilet de chûnin, plastron ANBU) ;
    - manteau ou cape (manteau de voyage, cape à capuche, haori) ;
    - bas (pantalon, short) ;
    - jambes (bandages, jambières) ;
    - pieds (sandales ninja, tabi, bottes).
  - Les pièces rigides par-dessus : protège-bras, masque, ce qui se porte dans le dos (sacoche, rouleau, gourde).
  - **Le bandeau se porte où l'on veut** : front, cou, bras ou ceinture, comme dans l'anime.
  - Les tenues des inspirations sont vendues en ensembles de pièces, que le joueur peut ensuite mélanger.
- **Obtention : par le rang, en boutique (Robux), en Ryō.**
  - Le rang se voit sur soi : le gilet de chûnin quand on gagne l'examen, le masque et le plastron ANBU au haut du classement.
  - La boutique en Robux vend les tenues des inspirations et leurs variantes.
  - Les Ryō achètent les pièces simples et les couleurs.
- **Rendu : entre les deux.** Une base anime (couleurs franches, ombres peintes dans la texture, silhouette lisible de loin en combat), avec des plis et des coutures discrets. Ni aplat de plastique, ni tissu réaliste.

**La manière de les aborder, par tenue** (au lieu de modéliser directement) :
1. **La fiche** (ANIMATEUR) : des références de l'anime (3 à 6 images) pour une tenue iconique, ou 3 références et une intention pour une pièce originale. Puis la couche, le rang ou le prix, les couleurs que le joueur peut changer.
2. **La silhouette d'abord** : un premier jet dans Blender, rendu de face, de profil et de dos sur le mannequin. **François valide ou corrige sur cette image, avant toute modélisation finale.**
3. **La modélisation finale**, au rendu décidé, envoyée sur Roblox par la chaîne de DEC-062.
4. **La planche** (OUTILLEUR) : les 6 corps ; plus, pour une pièce à superposer, ses combinaisons avec les autres couches (gilet sur tunique, cape sur gilet). Rien ne doit percer ni flotter.
5. **En jeu**, puis le oui de François.

**La première vague, qui fixe le niveau** :
- la base originale du nouveau venu, en 3 pièces : un haut, un bas et des sandales ;
- les 3 tenues des inspirations de départ (Naruto, Sasuke, Lee), iconiques ;
- le gilet de chûnin, pour le rang ;
- le bandeau aux quatre emplacements.
- Le reste de la garde-robe suivra ce niveau, une famille à la fois.

Les tenues actuelles (`Catalog`, coques et modèles rigides) restent en secours jusqu'à leur remplacement, puis disparaissent (DEC-062, lot 4).

Suivi : [TENUE-002](MASTER_BACKLOG.md#tenue-002), [TENUE-001](MASTER_BACKLOG.md#tenue-001).

<a id="dec-062"></a>
## DEC-062 — La méthode de DEC-061 partout : un jeu qui fait fini (François, 20/12 23 h 53)

François, après l'essai des vêtements superposés et les planches de l'OUTILLEUR : « Je veux qu'on passe au gros, adapte cette méthode partout et avoir un jeu qui fait fini ».

**La méthode, pour tout ce qui se voit** :
1. **Fait à la main pour une cible connue.** Dans Blender, par l'ANIMATEUR, d'après les trois piliers de DEC-061 (le Konoha de l'anime, le niveau de Ninja Time et Shindo Life, la méthode des kits pros). Plus rien de visible n'est généré par un script qui devine sa cible.
2. **Envoyé une fois sur Roblox, chargé par son numéro.** Meshes, textures, accessoires. Aucune géométrie visible n'est plus construite sur l'ordinateur du joueur (plus d'EditableMesh pour ce qui se voit).
3. **Branché sur le système de Roblox fait pour ça** :
   - les tenues en vêtements superposés ;
   - ce qui se porte sans envelopper le corps (cheveux, bandeau, masque, gourde, poids, sacoche) en `Accessory` rigide ;
   - les objets, armes et décors en `MeshPart` texturé ;
   - les rues, la forêt, la grande porte et la falaise en kit posé à la main ;
   - les animations en clips Blender ;
   - les interfaces en images envoyées (DESIGN).
4. **Passé sur sa planche avant d'entrer.** L'OUTILLEUR en a une par famille : 6 corps pour ce qui se porte, angles fixes pour une zone, la même lumière. Puis le oui de François (`enabled` pour une zone). Rien de visible n'entre sans planche.
5. **Le code ne dessine plus** (DEV). Il pose, équipe, vérifie, garde l'ancien en secours jusqu'au remplacement, puis le supprime.

**« Un jeu qui fait fini », le critère** : les 15 premières minutes d'un nouveau joueur ne montrent plus rien de généré.
- Le parcours : l'arrivée en forêt et le bandit, la grande porte, les rues principales (BackAlley, la rue d'Ichiraku, la place de l'examen), le hall et les duels, la boutique et la garde-robe, les 8 prodiges et leurs objets.
- Ensuite, le reste du village.

**L'ordre, selon ce que voit le joueur** :
- **Lot 1 (P0)** :
  - les tenues : la tenue de base, SetSeriesHero, celles de la boutique (TENUE-001) ;
  - BackAlley et la rue d'Ichiraku (KONOHA-002) ;
  - la chaîne d'envoi en série (OUTILLEUR) : un lot de fichiers Blender envoyé d'un coup, les numéros écrits dans les données du jeu, la planche lancée.
- **Lot 2 (P0)** :
  - le chemin d'arrivée : la forêt et le camp du bandit, la grande porte, la place de l'examen ;
  - les villageois, les voyous et le bandit, habillés comme le joueur (vêtements superposés, cheveux) ;
  - cheveux, bandeaux et objets de kit portés (gourde, poids, tanto…) en `Accessory` rigide.
- **Lot 3 (P1)** : les armes et objets tenus (kunai, shuriken, armes personnelles), les objets de la rue (étals, lanternes, tonneaux), les autres quartiers, la falaise des Hokage.
- **Lot 4 (P1)** :
  - les modèles des effets (dragons, sable…) et l'Ōtsutsuki, envoyés comme meshes ;
  - le nettoyage : suppression des données de géométrie (`OutfitMeshData` 3,5 Mo, `HubMeshData` 4,3 Mo, `MeshData` 1 Mo, `BossMeshData` 0,4 Mo, `PropMeshData`) et du code qui ajuste par calcul (`OutfitFit`, les coques de `Outfit`). C'est la fin des refus EditableMesh (une trentaine par Play).
- **En parallèle** : les interfaces (DESIGN, déjà cette méthode : maquette validée, puis images envoyées), la lumière et l'ambiance (une planche « lumière » de l'OUTILLEUR, réglage DEV).

**Qui fait quoi** :
- ANIMATEUR : tout ce qui se voit en 3D, envoyé.
- OUTILLEUR : l'envoi en série et les planches de chaque famille.
- DEV : les contrats de données et les bâtisseurs (`LayeredWear`/`Garment` pour tout ce qui se porte, `DistrictKit`/`District` pour toute zone), le secours, le nettoyage et la fusion.
- DESIGN : les interfaces.
- CM : un avant/après par lot validé, rien d'autre de nouveau avant.

**Le seul verrou** : l'envoi sur Roblox. Il passe par l'assistant de Studio, avec les droits que François lui donne dans Studio, sans clé.

Suivi : [FINI-001](MASTER_BACKLOG.md#fini-001), [TENUE-001](MASTER_BACKLOG.md#tenue-001), [KONOHA-002](MASTER_BACKLOG.md#konoha-002).

<a id="dec-061"></a>
## DEC-061 — Tenues en vêtements superposés Roblox, décor en kit modulaire par quartier, envois sur Roblox ouverts (François, 20/12 21 h 18)

François, 21 h 13 : « pourquoi le jeu est laid encore, énormément de bugs sur les habits et le décor, alors que le costume des avatars et l'arène centrale ont été faits parfaitement ». 21 h 18, après l'analyse du DEV : « J'accepte tout. Je veux qu'on arrive à ce système précis pour les tenues, le meilleur, parce qu'actuellement c'est vraiment très laid. Pour les quartiers, je n'ai pas la prétention de pouvoir en créer un, mais il existe des piliers de référence, j'imagine. »

**Le constat (DEV, 20/12)** :
- Ce qui est beau, les 8 prodiges et l'arène, a été modélisé dans Blender pour une seule chose connue : le corps du prodige ou le stade. Ce sont de vrais meshes importés (`rbxassetid`), vérifiés par François sur photos de référence.
- Ce qui bugue, les tenues du joueur et le village, est généré par des scripts et reconstruit sur chaque client (EditableMesh), sans envoi sur Roblox.
- Ce code doit habiller ce qu'il ne connaît pas : n'importe quel corps d'avatar, des maisons tirées au hasard.
- Le visible et le solide y sont deux couches. On l'a vérifié par des tests qui ne voient pas l'image.

**Les tenues : vêtements superposés (layered clothing) de Roblox.**
- C'est le système officiel : un vêtement 3D d'un seul tenant, skinné sur l'armature R15 et pourvu de deux cages, intérieure et extérieure.
- Tous les avatars Roblox partagent la même cage de corps : le vêtement s'ajuste donc à n'importe quel corps, plie avec lui et se superpose (tee-shirt sous veste sous manteau).
- Plus de coques par partie du corps, donc plus d'épaules en ailes, de haut du bras nu, de manchettes qui flottent ni de ceinture en jupe.
- Fabrication (ANIMATEUR) : les modèles officiels de Roblox (`Clothing_Cage_Template.blend`, mannequin et armature R15), une pièce par vêtement.
- Le joueur garde son corps, son visage et ses cheveux (DEC-040).
- Envoi des meshes et des cages sur le compte de François (`VNM08080`), sans clé demandée.
- Le jeu construit l'accessoire (`Accessory`, `WrapLayer`) à partir de ces numéros et le pose par `Humanoid:AddAccessory`, en balade et en duel (DEV).
- Les coques (`OutfitMeshData*`, `Server/Outfit` en boîtes) restent en secours, le temps que chaque tenue passe au nouveau système, puis disparaissent.
- Le premier essai du DEV, à faire dans Studio, vérifie que les vêtements plient bien sur le corps de duel, recalé sur `World.RIG`.

**Le décor : un kit modulaire, quartier par quartier, comme l'arène.** Trois piliers de référence :
1. **Le contenu : le Konoha de l'anime.** Une planche de références par quartier, avant de modéliser : ruelles crépies et auvents, fils et poteaux, enseignes, réservoirs sur les toits, tours rondes, toits rouges et bleus, le mur, la grande porte, la tour du Hokage, Ichiraku.
2. **Le niveau : les jeux Naruto de Roblox que François cite** (Ninja Time, Shindo Life). On compare nos images aux leurs, aux mêmes endroits.
3. **La méthode : celle des kits pros.** Un jeu de 20 à 40 pièces sur une grille fixe (façades, étages, toits, auvents, escaliers, poteaux, enseignes), une texture commune, assemblées à la main. Ordre : un tracé en blocs d'abord (routes, places de combat, toits), puis le kit, puis l'habillage, puis la lumière.
- Exemple de kit pro étudié : « Japan Street Modular Pack » (AlleyBits) et sa ruelle gratuite en L avec un restaurant de ramen, du moderne bas. Il sert de modèle de construction ; on ne l'importe pas tel quel, sa licence ne parle pas de Roblox.
- Les pièces du kit sont de vrais meshes envoyés sur Roblox. Ce qu'on voit est ce qu'on touche : la collision vient du mesh, plus de bloc invisible sous un habillage étiré.
- Premier quartier : les ruelles où l'on se bat et où l'on tourne (BackAlley, la rue d'Ichiraku), fini et validé avant le suivant.

**Le contrôle (OUTILLEUR, puis toute discussion).** Rien de visible n'est livré sans sa planche d'images :
- une tenue : sur 6 corps (bloc classique, Rthro, femme, mince, Korblox, l'avatar de François), de face, de profil et en coup de pied, de près en plein soleil ;
- un quartier : sous des angles fixes, au sol et depuis les toits.

**Les envois sur Roblox** (meshes, cages, textures du décor et des tenues) sont ouverts. La publication du jeu reste soumise à l'accord de François.

Suivi : [TENUE-001](MASTER_BACKLOG.md#tenue-001), [KONOHA-002](MASTER_BACKLOG.md#konoha-002).

<a id="dec-060"></a>
## DEC-060 — Le village agrandi par rapport aux joueurs : échelle 1,95 (François, 19/12 19 h 20)

François : « je pense qu'il faudrait agrandir bâtiments etc par rapport aux joueurs, le monde est petit ».

- `HubMap.Scale` et `KonohaLayout.Scale` passent de 1,3 à 1,95 (×1,5) : un étage de 15,6 studs, une porte de 12,5, pour des corps qui gardent leur taille (avant : 10,4 et 8,3). Maisons, rues, monuments, arbres, accessoires, places de duel et forêt grandissent ensemble.
- `HubMap.Grow` (= 1,5) dit de combien le village a grandi depuis le réglage du déplacement. Ce qui atteint (course sur les murs, course le long d'un mur, rebond, bond de chakra, portée du kunai) va 1,5 fois plus loin. La vitesse et la durée prennent chacune la racine (×1,22), pour que traverser le village ne prenne pas 1,5 fois plus de temps. Le saut est à peine plus haut. Les passants gardent un pas de marche.
- Les seuils qui dépendent de la taille des choses grandissent aussi : ce qui est un mur à courir, ce qu'est un bâtiment pour la caméra, les médailles de la course des toits.
- Un seul réglage, à affiner après que François a joué.

Suivi : [HUB-003](MASTER_BACKLOG.md#hub-003).

<a id="dec-059"></a>
## DEC-059 — L'économie de la rue : défaites plafonnées, racket qui coûte, vols, traque du voleur (François, 19/12 18 h 19)

François, en réponse à l'audit (« économie des duels perdus ») : « Tu peux supprimer. Pour l'économie, faut plafonner, il faut aussi qu'on puisse se faire racketter, etc. Qu'on perde vraiment de l'argent. Qu'on puisse se prendre des attaques, on n'a rien pu y faire. Et qu'on aille chercher le bandit qui nous a fait ça, des trucs comme ça. »

- **Les défaites plafonnées** : un duel perdu (contre l'IA ou un joueur) paie ses Ryō et sa maîtrise 5 fois par jour (UTC), puis plus rien jusqu'au lendemain (`Shop.LossesPaid`, `wallet.lossDay/losses`, commande `countLoss`). Les victoires paient toujours. L'écran de fin le dit.
- **Le racket coûte** : le péage est une part de la bourse (15 %, au moins 30, au plus 200) ; un combat de racket perdu en prend une plus grosse (30 %, au moins 40, au plus 400). Chaque voyou a un nom.
- **Le vol à l'arraché** : en balade dans le village, avec une bourse d'au moins 40 Ryō, un voleur tombe parfois d'un toit derrière le joueur, frappe, le joueur tombe sans rien pouvoir faire, 20 % de sa bourse part (au moins 30, au plus 250), le voleur s'enfuit par les toits. Pas avant 150 s de balade, puis pas plus d'une fois toutes les 7 minutes. Ni en forêt, ni avant le choix de l'inspiration.
- **La traque** : quiconque a pris des Ryō au joueur (vol, péage payé, racket perdu) se cache à une place de rue loin de là, 10 minutes. L'objectif du joueur et la mini-carte montrent où. Arrivé près de lui, le combat part : gagné, les Ryō reviennent plus une prime (50 %, au moins 20, au plus 150) ; perdu, il se cache ailleurs. Une traque à la fois ; les voyous laissent tranquille un joueur qui traque.
- Les chiffres sont des premiers réglages à éprouver en jeu, pas des valeurs définitives.
- Le code mort de l'audit est supprimé (VfxDesign, NinjaWeapons et son test), avec l'accord de François.

Suivi : [ECO-001](MASTER_BACKLOG.md#eco-001).

<a id="dec-058"></a>
## DEC-058 — Pas de plugins Forge dans Ninja Duel (audit du code, 19/12 ; DEV d'accord)

Ne pas intégrer les plugins Forge (PresetForge, JointForge, CurveForge, AccessForge, SchemaForge) dans Ninja Duel :
- AGENTS.md et `docs/ARCHITECTURE.md` interdisent d'importer ou d'embarquer du code de `plugins/` dans le jeu ;
- ce sont des outils d'édition Studio, alors que le monde de Ninja Duel est généré par le code et la place reconstruite à chaque build (RUNBOOK § 1 : « rien ne se corrige dans une place ») ;
- passer par `assets/*.rbxmx` désynchroniserait la géométrie des données serveur (collisions, parkour, mini-carte).

<a id="dec-056"></a>
## DEC-056 — L’expérience du joueur avant le lancement (François, 17–18 décembre 2026)

Précise DEC-054 et DEC-055. Claude DEV porte l’intégration dès la prochaine relance. Un voyageur déjà habillé marche en forêt. Une courte mise en scène fait comprendre l’embuscade et rend la main avant le premier coup. Le joueur se défend sans kit, sans identité de Lee, jusqu’à son véritable choix. Même personnage et tenue cohérente en mouvement et entre les modes.

Le joueur doit pouvoir découvrir, comprendre et exploiter ses capacités. L’impact visuel, sonore et mécanique reflète le résultat réel du geste. L’entraînement sert à corriger une difficulté vécue. Combat spontané dans le village, arène et tournoi doivent être plaisants chacun à leur manière. Promenade libre, parcours ninja fluides, horizon ouvert. Interface épurée, lisibilité inspirée d’Apple, identité Kina anime/cartoon et DA validée. Intégrer le travail des autres métiers à partir de leurs vrais fichiers.

Les durées, seuils, réglages d’équilibrage et variantes de consentement proposés dans les audits sont des pistes à éprouver. Aucun feu vert de publication ou d’achat réel. Suivi dans [JOUEUR-001 à 008](MASTER_BACKLOG.md#joueur-001).

## DEC-057 — Passe commune 5 : un Konoha au niveau des jeux Naruto de Roblox, et des clips comme le pilote (François, 19/12, 13 h 23)

François : « en dehors des clips, le jeu en lui-même, je le trouve encore faible au niveau du village, des déplacements en son sein, du kit à tout moment, la forêt, les portes, les maisons, les pierres de Kage etc. » ; et « je veux que le CM soit capable de produire des clips similaires à celui-là » (le pilote WATCH THE WALL). Ses réponses : tout est faible (décor, déplacement, kit en balade, rien à faire) ; tout en parallèle ; références Ninja Time et les jeux Naruto de Roblox.

Décidé (DEV, DEC-043) :
- **DEV** : saut de chakra, bond ciblé (toits, arbres, poteaux), roulade et ruée partout ; techniques 1 à 4 et charge de chakra en balade sur des cibles autorisées, l'ultime restant au duel ; des activités qui s'enchaînent (postes d'entraînement chez les maîtres, route de toits nord, bandes de racketteurs, sommet de la falaise) ; W1 et W2 du CM.
- **ANIMATEUR** : maisons, grande porte, forêt, falaise des Kage, d'après l'anime ; animations des nouveaux mouvements ; W3 et W4.
- **DESIGN** : identité de Konoha dans le village, repère du bond ciblé, mini-carte illustrée.
- **OUTILLEUR** : l'outil « clip comme le pilote » (scène et plans en JSON, gabarit de montage) ; le robot de parcours.
- **CM** : la recette écrite du pilote, trois clips suivants proposés, tournés après validation du pilote.

Plan complet : document du projet `claude/passe-commune-5-konoha-qui-donne-envie-2026-12-19`. Suivi : [JOUEUR-007](MASTER_BACKLOG.md#joueur-007--traverser-librement-le-village), [HUB-002](MASTER_BACKLOG.md#hub-002--konoha-vivante--combattre-et-apprendre-dans-le-village), [JOUEUR-009](MASTER_BACKLOG.md#joueur-009--un-konoha-reconnaissable--maisons-porte-forêt-falaise), [JOUEUR-010](MASTER_BACKLOG.md#joueur-010--des-clips-comme-le-pilote-à-la-demande). Aucune publication.
