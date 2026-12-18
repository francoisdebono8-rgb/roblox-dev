## BLOCKERS

17–18/12/2026 · base `17ccddbe` · [DEC-056](DECISIONS.md#dec-056) · [JOUEUR-001 à 008](MASTER_BACKLOG.md#joueur-001). Recontrôler le HEAD et les changements locaux au démarrage.
JOUEUR-004, blocage avant ouverture. Simulations sur données factices avec perte de gains pendant une sauvegarde, résultat classé asymétrique, bascule en mémoire volatile, départ pendant chargement ou sauvegarde, double crédit après éviction du reçu. Aucun test de production. Voir [audit code et reproductions](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Audit_2026-12-17.md) et son annexe.
CI isolation en échec au 17/12 sur des noms de nettoyage du HUD. Aucune preuve de livraison d’un panneau de debug. Vérifier les modules réellement livrés et la suite qui suit ce contrôle.

## REGRESSIONS

JOUEUR-002. Sur la sonde tactile, le serveur interdit les techniques mais le client propose quatre sceaux de Leaf. Le titre du HUD local est masqué. En reculant de 8 studs le duel démarre encore après 7,5 s. Voir [boucle, captures et sonde tactile](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Boucle_Joueur.html).
JOUEUR-003. François constate encore un défaut en combat. Les captures historiques et les tests de géométrie ne prouvent ni sa cause ni sa disparition après les correctifs du 27/11.

## ARCHITECTURE RISKS

Les robots forêt et progression ne suivent pas le même profil en continu. Le chronomètre de LoopBot omet la forêt. Le remplacement du personnage à la transition et la superposition tissu/maillage restent à inspecter.
JOUEUR-006. Deux registres de provocation, fenêtres de 5 et 20 s. Duel reproduit après refus suivi d’une frappe. Comparer les chemins Online et Matches.
Suivi antérieur QA-004 à garder ouvert jusqu’à preuve contraire. Vérifier faux positifs M7, assertion S20 après fermeture et S22–S24 aux vraies touches. [Revue précédente](https://github.com/francoisdebono8-rgb/roblox-dev/blob/17ccddbe07abccc1540227474448cdfb9b101feb/games/ninja-duel/docs/active/ENGINEERING_REVIEW.md).

## PLAYER-FACING FAILURES

JOUEUR-005. Pour les trois starters testés, le coach peut choisir le premier emplacement alors que le premier HUD impose le deuxième, verrouillé. Le tutoriel peut accepter le lancement sans effet réussi. Vérifier en duel équipé. Voir [direction de jeu](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_Direction_Jeu.md).
JOUEUR-006 à 008. Rejouer ruelles, toits, duel, arène, tournoi et menus du build courant. Les captures antérieures et les simulations ne mesurent pas le ressenti actuel. Voir [quatre audits illustrés](../archive/audits/2026-12-18-17ccddbe/Ninja_Duel_4_audits.html).

## NEXT 3 PRIORITIES

1. DEV au prochain message de François. Accuser l’entrée, vérifier les sources des autres métiers et commencer JOUEUR-001. Capturer avant de modifier. Corriger 002 et 003, rejouer les mêmes gestes.
2. Traiter les pertes de progression et les contrôles de 004. Isoler les tests destructifs des profils réels.
3. Enchaîner 005–008 et refaire 001. Rendre à François les changements observables, preuves avant/après, limites et tickets encore ouverts. Un ACK ne clôt aucun test.

## DO NOT TOUCH

Préserver l’unique runtime, les modifications locales et les créations validées. Respecter DEC-052, utiliser les entrées de Studio et les captures du jeu uniquement. Aucune publication, dépense ou réinitialisation de données réelles.
