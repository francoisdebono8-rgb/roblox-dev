# Ninja Duel • Direction de jeu et critères de validation

17 décembre 2026 · Révision analysée [17ccddbe](https://github.com/francoisdebono8-rgb/roblox-dev/commit/17ccddbe07abccc1540227474448cdfb9b101feb) · Propositions à intégrer au backlog existant. Les seuils de test proposés ci-dessous restent à valider en jeu.

## Le parcours à réussir en premier

Depuis le marché, apercevoir un rival sur un toit, le rejoindre en courant sur une façade, échanger une provocation et une riposte, conserver son apparence et son emplacement, comprendre une défaite, travailler le contre, puis demander la revanche. Le même geste doit avoir le même sens en promenade, en arène et en tournoi.

## 1 • Apprendre et exploiter les capacités

### Problème prioritaire reproduit dans les données des trois kits de départ

Avec un arbre vide et les restrictions de progression actives, le coach propose le premier emplacement. Le HUD du premier duel avec kit conserve le deuxième et masque les autres. Le tactile applique aussi un filtre fixe sur le deuxième emplacement. Le combat à mains nues de la forêt est distinct.

| Départ | Consigne du coach | Emplacement conservé par le HUD, verrouillé |
|---|---|---|
| Lion | Phoenix Flower | Chidori |
| Legion | Shadow Clone | Rasengan |
| Leaf | Leaf Great Whirlwind | Primary Lotus |

Calculer une seule fois la technique suggérée sur le serveur et transmettre son identifiant et son emplacement. La consigne, l’icône, le bouton tactile et la commande manette doivent désigner le même geste. Si aucune technique n’est disponible, ne pas la demander. Vérifier les trois départs avec arbre vide puis après déblocage, en séparant la forêt et le premier duel équipé.

Points de contrôle dans src — Server/Coach.luau 47–74, Server/Matches.luau 838–860 et 1056–1071, Shared/FirstMinute.luau 14, Client/UI.luau 2178–2183, Client/TouchControls.luau 282–290.

Autre écart tactile — Client/TouchControls.luau 233–260 considère chaque sceau comme disponible sur sa page. Le serveur fournit déjà le coût et le délai via sealReady. Montrer le temps restant, le chakra insuffisant ou la condition manquante. Pendant la charge, afficher l’action possible ensuite. Une touche verrouillée n’a jamais l’apparence d’une touche utilisable.

### Remplacer le passage obligé par des exercices au choix

Le plan complet comprend 30 étapes pour chacun des huit kits simulés. Le robot a relevé 216 réussites sur 232 étapes mesurées avant le duel final. Les 16 blocages concernent le saut et le mur sur les huit kits. Le simulateur remplace l’arène et ne reproduit pas toute la physique Roblox. Contrôler ces deux étapes dans Studio avant de changer les mouvements.

Le catalogue comporte 32 emplacements ordinaires et 33 emplacements de sceaux en cumulant les kits. Les techniques peuvent se répéter. Server/Tutorial.luau 101–130 guide seulement le premier sceau de chaque kit et valide le lancement de la technique. Pour une téléportation, le tutoriel prépare même la marque à la place du joueur.

**Trois accès à conserver** — depuis l’arbre avec « Essayer », depuis le terrain avec un choix d’exercice, depuis le résultat avec « Travailler ce contre ». Garder le parcours intégral en option.

| Situation | Démonstration et essai | Preuve de maîtrise |
|---|---|---|
| Garde et feinte | Le partenaire alterne vrai coup lourd et feinte | Bloquer le vrai coup, éviter la saisie suivante |
| Évasion | Subir une courte série avec une ressource disponible | S’échapper puis reprendre la distance |
| Combat aérien | Projeter, poursuivre, rabattre | Toucher la cible avant sa réception puis atterrir libre |
| Technique à condition | Voir la préparation une fois puis la refaire | Créer soi-même la condition et obtenir l’effet |
| Mur | Choisir montée, course latérale ou rebond sur la même façade | Atteindre deux toits différents sans téléportation |
| Application | Le bot varie distance et moment de l’attaque | Réussir une deuxième fois sans indication |

Après chaque erreur, donner une seule cause vérifiée, par exemple « Trop tôt », « Il manque une marque » ou « Portée dépassée ». Réessai immédiat, démonstration facultative au ralenti, sortie toujours possible. Aucun gain permanent pour le simple redémarrage d’un exercice.

## 2 • Justesse des impacts et revue des techniques

Pour chaque mouvement, filmer les deux points de vue avant contact, au premier impact confirmé et pendant la récupération. Comparer position, volume de touche, réaction, son et effet. Répéter en cas de garde, esquive, interruption et échec. Aucun son de blessure sur un coup manqué. Une parade doit se reconnaître sans lire les barres. Réserver les grandes secousses et ralentis aux actions décisives, avec option de réduction.

| Technique à revoir | Ce que le joueur doit percevoir | Exercice proposé |
|---|---|---|
| Chidori | Charge interruptible, ligne d’attaque, différence entre contact et traversée | Interrompre la charge puis réussir sa propre percée |
| Rasengan | Préparation avec ou sans clone, point de collision, direction de la projection | Comparer les deux préparations sur une ouverture courte |
| Flying Thunder God | Marque active, destination, instant de réapparition | Placer le kunai puis se replacer derrière la cible |
| Sand Coffin et bouclier | Trajet du sable, dernier blocage, moment où la défense cède | Briser puis exploiter l’ouverture |
| Primary Lotus | Déclenchement de la projection, saisie, chute partagée | Distinguer une tentative hors portée d’une séquence réussie |
| 64 Palms | Portée courte, rythme des paumes, conséquence sur le chakra | Entrer à distance puis reconnaître la fin de l’effet |
| Mirage | Début et fin de l’illusion perceptibles pour la victime | Reconnaître le signal et se dégager |
| Lightning Blade | Départ et récupération distincts de Chidori | Identifier les deux attaques sans leur nom |

Ces lignes décrivent des objectifs de revue. Les défauts visuels restent à confirmer par capture. Priorité aux 33 contacts atypiques sur 439 de QACombats.sim, notamment DashAttack, les attaques de sable et ChidoriThrust. Une portée estimée à partir des corps ne suffit pas pour conclure à un coup fantôme.

## 3 • Trois contextes de combat

| Contexte | Plaisir recherché | Règles proposées |
|---|---|---|
| Village | Rencontre spontanée et improvisation | Premier contact direct si les deux ont activé le PvP libre. Sinon riposte ou acceptation. Une manche amicale, revanche rapide, cote inchangée. |
| Arène | Précision et progression | Deux manches gagnantes, espace lisible, choix explicite du classé, revanche et entraînement du dernier contre. |
| Tournoi | Tension croissante | Prochain rival visible avec une caractéristique à lire. Simuler les rencontres secondaires au choix. Conserver tenue et identité. Récompense et étape suivante visibles dès le résultat. |

Un seul registre pilote l’invitation, la riposte, le refus et l’expiration. Aujourd’hui un refus suivi d’un coup peut encore lancer le duel. Supprimer l’envoi de Pick pour le départ rapide, conserver la caméra et éviter de déplacer les deux joueurs si leur zone est sûre. Si le toit est impraticable, montrer la zone proposée. Vérifier aussi qu’un troisième joueur n’interrompt pas la rencontre.

## 4 • Une carte agréable à traverser librement

Le village possède déjà une course latérale, une montée, un appui sur le mur et un rebond. Le parcours de dix anneaux se concentre au sud-est. La limite invisible extérieure est doublée d’une enceinte. La forêt d’introduction est isolée du village. Sources — Client/HubMove.luau 40–68 et 410–431, Server/Hub.luau 885–901, Shared/Solo.luau 57–91.

- **Boucle courte permanente.** Marché, auvent, façade, toit, place, retour par une ruelle. Aucun départ de course requis. Anneaux et chrono seulement sur demande.
- **Boucle haute.** Toits, passerelle, salle d’examen, belvédère, descente vers le terrain. Chaque sortie d’un saut doit révéler le prochain appui et une solution de repli.
- **Lisière.** Rendre un chemin boisé revisitable après l’introduction, avec bifurcation et retour au village. Séparer cette promenade du scénario du débutant. Déployer relief, silhouettes lointaines et chemins qui tournent devant la limite physique.
- **Contrôle.** Longer une façade au sol ne devrait pas aspirer le joueur. Une course engagée conserve sa tangente. Un saut volontaire permet de changer de ligne. Même comportement dans les zones de duel sauf contrainte annoncée.
- **Journal.** Consultable à la demande depuis la promenade. Objectif épinglé, rival disponible, direction, entraînement et reprise de parcours. Pendant un duel, lecture compacte qui ne masque pas l’adversaire et ne suspend pas le serveur.

Tester les deux boucles en sens inverse, en course lente et rapide, au clavier, à la manette et au tactile. Noter les arrêts involontaires, les accroches non voulues, les réceptions aveugles et les pertes de caméra. Le joueur doit pouvoir improviser une sortie au milieu du trajet.

## 5 • Direction graphique

Conserver la DA approuvée. Utiliser la sobriété des interfaces Apple pour la hiérarchie, les espacements et la stabilité. Garder la personnalité anime cartoon dans les silhouettes, les portraits, les sceaux et le mouvement.

- Promenade — vue dégagée, repère de direction discret, objectif épinglé facultatif. Déployer la carte et les détails à la demande.
- Duel — silhouettes prioritaires, vie et chakra stables, gestes disponibles lisibles au pouce, un seul conseil contextuel. Donner la priorité à une défense urgente sur l’annonce d’une capacité prête.
- Arbre — un mouvement à la fois sur son propre avatar. Réutiliser MovePreview. Ajouter cible, portée et résultat, avec une comparaison avant/après pour les améliorations passives.
- Résultat — score, gain réellement enregistré et action suivante. Exemple après une défaite contre une garde répétée, si les événements le confirment, « 4 attaques bloquées · Essaie la saisie ». Actions « Revanche » et « Essayer ».
- Direction artistique — papier clair, encre sombre, vermillon réservé à l’action principale ou au danger, or pour les récompenses. États reconnaissables aussi par forme et texte. Éviter les bordures sur chaque élément.

L’intégrateur ouvre le composant ou le cadre Figma validé, récupère les ressources originales et compare la capture en jeu à la référence sur ordinateur et téléphone. Si la référence est absente, signaler le manque et préserver le composant existant. Ne pas réinventer l’écran à partir d’un résumé.

## 6 • Premier lot à livrer

1. Corriger le premier duel équipé et la disponibilité des sceaux pour les trois starters et les trois modes d’entrée.
2. Relier une seule technique à sa démonstration, à son exercice et à son contre. Commencer par Chidori. Tester aussi le point de vue du défenseur.
3. Relier marché, toit et place sans rupture puis proposer un duel amical continu sur ce trajet.
4. Rejouer le même échange en arène et tournoi. Vérifier les commandes, les impacts, le classement, la tenue et la récompense après reconnexion.
5. Montrer à trois nouveaux joueurs. Observer s’ils savent découvrir une technique, en expliquer le contre, refaire l’action et demander une revanche sans guidage oral. Étendre ensuite le modèle aux sept autres kits.

Les problèmes antérieurs de persistance et de réattribution des récompenses restent prioritaires avant ouverture publique. Document de direction, aucun changement appliqué au dépôt.
