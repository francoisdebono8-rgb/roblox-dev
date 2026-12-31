Ninja Duel — Optimisation globale de la consommation IA et de la production

Je souhaite ouvrir un chantier transversal d’optimisation de notre fonctionnement avec Claude, applicable au DEV, au DESIGN, à l’ANIMATEUR, à l’OUTILLEUR et au CM.

L’objectif est de réduire significativement la consommation de mon abonnement Claude, d’accélérer les réalisations et d’améliorer la compréhension du projet, sans réduire la qualité des productions.

1. Auditer l’existant avant toute création

Nous possédons déjà une infrastructure importante :

* 17 skills dans .claude/skills/.
* 7 agents spécialisés dans .claude/agents/.
* La méthode SyphoDev.
* Graphify.
* Les MCP Roblox Studio et Blender.
* Motion Lab.
* Les scripts Blender et leurs générateurs.
* Les outils de contrôle des animations et des tenues.
* Les robots de test.
* Les outils de capture et d’analyse vidéo.
* Les quatre profils GAME, DEV, QA et FILM.
* Une importante suite de tests automatisés.

Je ne veux pas de duplication, de nouveaux frameworks inutiles ou de réinstallation de ce qui fonctionne déjà.

Commence par distinguer les outils existants, réellement utilisés, obsolètes, sous-exploités et manquants.

2. Optimisation prioritaire de la mémoire et du contexte

Nos fichiers actifs représentent désormais environ 1,386 Mo, dont :

* SINCE_LAST_CLAUDE.md : 706 Ko.
* CURRENT_STATE.md : 309 Ko.
* MASTER_BACKLOG.md : 226 Ko.
* DECISIONS.md : 118 Ko.

Cette documentation ne doit pas devenir une charge systématique à chaque nouvelle requête.

Mettre en place :

* Un point d’entrée extrêmement compact, permettant d’identifier le HEAD, les priorités, les blocages et les informations indispensables.
* Des index documentaires permettant de rechercher une décision, un ticket ou une transmission sans lire l’intégralité des fichiers.
* Une rotation effective des transmissions déjà traitées.
* Un archivage contrôlé des informations historiques, sans perte de provenance ni de décision.
* Une récupération dynamique du contexte par métier, système, personnage et tâche.
* Une lecture différentielle des changements Git depuis le dernier checkpoint.
* Une séparation stricte entre connaissances permanentes, contexte courant et archives.

Ne pas créer un second système documentaire concurrent. Améliorer celui que nous possédons.

3. Navigation intelligente du code et outils externes

Le rapport Graphify enregistré dans le dépôt date du 4 novembre. Vérifier si une version locale plus récente existe.

Étudier et mettre en œuvre :

* L’actualisation incrémentale de Graphify.
* L’exploitation effective du graphe pour les recherches de dépendances.
* Serena MCP avec Luau LSP en configuration Roblox.
* RTK, Rust Token Killer, pour réduire les sorties terminal inutiles.
* Les éventuels outils natifs de Claude Code permettant de réduire le contexte, de différer le chargement des ressources et de limiter les lectures volumineuses.

Ne pas installer automatiquement des outils redondants. Comparer leur apport réel à Graphify, aux recherches existantes et à nos scripts.

Vérifier la sécurité, la compatibilité et le coût de chaque dépendance.

4. Optimisation des skills Claude

Auditer les skills existantes avant d’en créer de nouvelles.

Améliorer notamment :

* Leur déclenchement uniquement lorsque pertinent.
* La taille de leurs instructions.
* Le chargement progressif de leurs références.
* L’utilisation de scripts réutilisables plutôt que de génération répétée.
* La capitalisation sur les erreurs déjà corrigées.
* L’isolation du contexte des tâches volumineuses lorsque cela apporte un gain réel.

Créer ou enrichir les capacités manquantes pour sélectionner le contexte pertinent, analyser l’impact d’une modification, identifier les ressources disponibles, sélectionner les tests nécessaires et transmettre un delta aux autres métiers.

Ne pas multiplier artificiellement les skills si une amélioration d’une skill existante suffit.

5. Animations et VFX

Nous possédons déjà Motion Lab, les générateurs Blender, le banc des kits, les chronophotographies, les sondes Studio et audit_clips.py.

Optimiser leur utilisation :

* Indexer les animations, leurs variantes, leurs sources, leurs générateurs et leurs usages dans le runtime.
* Identifier automatiquement les clips affectés par une modification.
* Régénérer uniquement les animations concernées.
* Réutiliser les rigs, poses, mouvements et exports validés.
* Mettre en cache les résultats numériques et les rendus lorsque leurs dépendances n’ont pas changé.
* Effectuer les contrôles numériques avant les rendus visuels.
* Présenter à Claude uniquement les séquences nécessaires ou les anomalies détectées.
* Automatiser les comparaisons avant/après.
* Contrôler les raccords, les appuis, les pénétrations, la synchronisation des impacts et les interactions avec les vêtements.

Étendre les outils existants lorsque nécessaire plutôt que créer un nouveau moteur d’animation.

Claude doit concentrer son intelligence sur la qualité du mouvement, l’identité artistique, les transitions et le ressenti joueur.

Les analyses numériques ne remplacent jamais l’observation en mouvement du build final.

6. Tenues, personnages et assets

Nous possédons déjà la cabine d’essayage, OutfitCheck, les planches de vêtements superposés et les outils de modélisation.

Les améliorer avec :

* Un catalogue interrogeable des ressources réellement disponibles.
* Des métadonnées sur leurs sources, variantes, compatibilités et dépendances.
* La génération automatisée des variantes qui ne nécessitent pas de nouvelle réflexion artistique.
* Des tests incrémentaux sur les tenues ou corps modifiés.
* La réutilisation des planches et rendus non affectés.
* Une sélection automatique des poses et situations pertinentes.
* Des rapports concentrés sur les défauts de superposition, de flottement et de déformation.

OutfitCheck présente des limites liées aux boîtes de collision et à certaines poses testées. Étudier comment améliorer sa précision avec les données et le corps actuellement utilisés, sans confondre mesure approximative et défaut visuel confirmé.

Préserver les vêtements, silhouettes et choix artistiques validés.

7. Tests automatiques et QA

Nous possédons déjà une suite très développée, avec des robots pour les duels, le village, les nouveaux joueurs, les collisions, les performances, le vestiaire, les entraînements et les écrans.

Ne pas recréer ces robots.

Le principal chantier consiste à améliorer leur orchestration :

* Construire une correspondance entre modules modifiés, risques et tests associés.
* Prévoir des tests rapides pendant l’itération.
* Conserver les suites complètes aux étapes de convergence et de livraison.
* Réutiliser les preuves uniquement lorsque le runtime et les dépendances concernés sont identiques.
* Conserver les résultats détaillés localement et transmettre des synthèses compactes à Claude.
* Capturer automatiquement les anomalies avec leurs conditions de reproduction.
* Regrouper les actions Studio réalisables dans un même appel.
* Éviter les captures répétitives sans nouvelle information.
* Réserver les vidéos à l’analyse des problèmes de mouvement, de fluidité et de temporalité.
* Étudier la parallélisation des tests véritablement indépendants.

Maintenir la distinction entre TECHNICAL, NATIVE_STUDIO, HUMAN_VISUAL/FEEL et LIVE_ROBLOX.

Les économies ne doivent pas conduire à déclarer PASS une situation insuffisamment testée, affaiblir un test ou supprimer le parcours joueur obligatoire.

8. Production graphique et communication

Appliquer la même logique au DESIGN et au CM :

* Réutiliser les maquettes, assets et ressources validés.
* Identifier les écrans réellement concernés par une modification.
* Automatiser les comparaisons visuelles et contrôles de lisibilité.
* Exploiter les outils de tournage, ClipJudge, F4 et les scripts de contrôle vidéo existants.
* Indexer les prises vidéo par scène, version et moment fort.
* Éviter de revoir intégralement des vidéos dont seuls quelques passages doivent être examinés.
* Générer automatiquement les planches et aperçus utiles aux validations.

Ne pas automatiser les décisions artistiques importantes au détriment de notre identité.

9. Optimisation de l’utilisation de Claude Code

Étudier et appliquer intelligemment :

* Progressive Disclosure.
* Context Engineering.
* Hooks déterministes.
* Navigation symbolique.
* Prompt caching.
* Sessions spécialisées.
* Sélection du modèle et du niveau d’effort selon la tâche.
* Contextes isolés pour les recherches volumineuses.
* Compression des sorties d’outils.
* Réutilisation des connaissances entre sessions.

Ne pas supposer que multiplier les sous-agents améliore systématiquement la consommation. Mesurer leur coût total.

10. Mesure des résultats

Avant de généraliser cette infrastructure, établir une mesure comparative sur des tâches représentatives :

* Correction d’un bug de combat.
* Modification d’une animation.
* Création ou adaptation d’une tenue.
* Contrôle d’un écran.
* Campagne de tests du jeu.
* Production d’un clip.
* Reprise d’une session après interruption.

Mesurer, lorsque disponible :

* Tokens consommés.
* Temps d’exécution.
* Nombre de requêtes et d’appels d’outils.
* Volume de contexte chargé.
* Nombre de fichiers analysés.
* Nombre de corrections nécessaires.
* Qualité et couverture des vérifications finales.

Proposer ensuite les optimisations par ordre de rentabilité, à partir de résultats observés et non de pourcentages théoriques.

11. Règle fondamentale

Je veux que Claude utilise son intelligence pour les tâches qui nécessitent réellement de l’intelligence.

Tout travail déterministe, répétitif, mesurable ou déjà réalisé doit autant que possible être confié à nos scripts, index, outils, caches et automatismes existants.

Ce chantier doit améliorer notre fonctionnement actuel, pas provoquer une réécriture du jeu ni une nouvelle période de développement d’outils sans bénéfice démontré.

Ne pas perturber la préparation de la bêta ni publier de nouvelle version sans mon accord.

Commence par l’audit, identifie les optimisations immédiates et peu risquées, puis organise le travail avec les métiers concernés.