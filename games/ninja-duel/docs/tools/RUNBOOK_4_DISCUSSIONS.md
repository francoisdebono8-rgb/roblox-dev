> Guide technique. État, priorités et règles : [sources actives](../active/EXECUTION_RULES.md). Ce guide dit comment les discussions travaillent sur la même source. Version longue d'avant le 31/12, avec les raisons : [archive](../archive/tools/RUNBOOK_4_DISCUSSIONS_2026-12-27.md).

# Les discussions Claude — une branche, une place

DEV, CM (clips), ANIMATEUR (gestes, effets, tenues, carte), DESIGN (écrans, direction artistique) et OUTILLEUR. Aucune ne voit la mémoire ni le travail des autres : tout passe par Git, les documents du projet et les fichiers du Mac.

## 1. La branche commune (DEC-043)

- Chacun pousse **ses propres fichiers** sur `claude/ninja-duel-2026-10-14` : `git pull --rebase`, `python3 tools/dev.py valide` qui répond BON, puis la poussée. Jamais de force.
- **Fichiers partagés** (`Config`, `build.py`, `tests/run.sh`, `docs/active/*`) : on y ajoute seulement. Toucher les fichiers d'une autre discussion : une PR qu'elle ou le DEV relit.
- Une modification n'existe pour les autres qu'une fois poussée ici, essais verts. Une suite non lancée s'écrit « non lancée », jamais « passe ».
- **Le DEV** tient la branche, relit, intègre, et garde le moteur, le serveur, les données et la sécurité. S'il ne peut pas reproduire fidèlement un travail, la discussion qui l'a fait ajoute elle-même ses fichiers (François, 15/11).
- **Remonte à François** : publier, les produits Robux et leurs prix, supprimer ce qu'il a validé, changer l'identité du jeu. Aucune publication Roblox sans lui.

## 2. La place

- **Une seule place pour jouer et essayer** : `~/Documents/NinjaDuel/PLACES/NinjaDuel.rbxlx`. `_outils/place_commune.py` la refait tout seul après chaque poussée, si elle est fermée dans Studio. Elle porte les outils (F6, F7, tournage) et les nouveaux écrans allumés.
- `build.py` fabrique quatre profils du même commit : rien (le jeu à publier), `--debug`, `--qa`, `--capture`. Même `runtimeFingerprint` ; Studio affiche `BUILD … | RUNTIME … | profil @ commit` au Play. Détail : [tools/capture](../../tools/capture/README.md).
- Une autre version : `bash ~/Documents/NinjaDuel/_outils/actualiser_places.sh <branche|commit>`. Un bug figé : `tools/make_repro_place.py`, dans `LAB/repro/`.
- **Rien ne se corrige dans une place** : un essai à chaud remonte dans `src/` avec son essai, puis on reconstruit.

## 3. Studio

Un seul Studio à la fois (le Mac a 8 Go). On regarde s'il est libre, on ouvre sa copie, on ferme sans enregistrer, on écrit « Studio libre ». Personne ne touche la fenêtre d'un autre. Pas de prise d'écran : les outils MCP de Studio seulement.

## 4. Qui touche quoi

| Domaine | Propriétaire | Fichiers |
|---|---|---|
| Moteur du combat, IA, données, sécurité, règles du village | **DEV** | `src/Server/*`, `src/Shared/Config`, `Attacks`, `Fighters` |
| Corps, caméra, entrées, moteur de pose | **DEV** | `src/Client/Camera`, `Presentation`, `BodyViews`, `VelmoraMotionEngine`, `Input` |
| Gestes, effets, modèles, tenues, carte | **ANIMATEUR** | `src/Client/Authored*`, `*FX`, `src/Shared/StepSpeeds`, `ReactionSides`, `assets/` des modèles, `tools/blender`, `motion-lab/` |
| Écrans et direction artistique | **DESIGN** | `docs/design/`, `assets/ui` ; le DEV pose ses écrans tels quels, un écart se dit avant |
| Clips et publication | **CM** | `tools/capture`, `tools/marketing`, `MEDIA/` sur le Mac |
| Contrôles, robots, pré-vol | **OUTILLEUR** | `tools/` des contrôles, `tools/preflight` |

- **Le rythme des coups appartient au DEV** : un geste s'aligne sur la préparation, la phase active et la récupération de `Shared/Attacks`. Un autre rythme, ou une fonction dans le moteur de pose, se demande.
- Une demande entre discussions : une entrée dans [SINCE_LAST_CLAUDE](../active/SINCE_LAST_CLAUDE.md), titre `INBOX-<DE>-<SUJET>-<AAAAMMJJ> — DE → POUR : …`. `dev.py etat` la montre à qui elle est adressée.

## 5. Tournages

Les enregistrements sont temporaires. Clip terminé : on garde l'export final (`MEDIA/00_CLIPS_FINAUX/`), on montre la liste à François, puis on supprime ses rushes. Une prise ratée part dans la journée.

## 6. Remonter un bug

Une ligne : heure, la ligne `BUILD … @ commit`, personnages, ce qui a été fait, ce qui était attendu, capture ou instant de la vidéo. Corrigé, il se vérifie au `@ commit` affiché.

## 7. Publier (seulement au go de François)

1. Noter la version publiée (Creator Hub, historique des versions) : c'est elle qu'on restaure en cas de problème.
2. `python3 tools/dev.py valide --tout` sur le commit choisi (rien de repris), puis `python3 tools/preflight/preflight.py` : aucun rouge.
3. Studio : la partie complète sur cette place, puis Fichier, Publier sur la place existante (même PlaceID, même UniverseID).
4. Ouvrir le jeu en ligne tout de suite : vêtements, menu, village, une sauvegarde.
5. Écrire commit, sha256, `runtimeFingerprint` et heure dans CURRENT_STATE.

## 8. Le Mac

`~/Documents/NinjaDuel` : `PLACES`, `MEDIA`, `BLENDER`, `LAB`, `ARCHIVES`, `_outils`, `_maintenance`. Rien ne s'y supprime sans la liste exacte et l'accord de François. `Chidori_R15.blend` ne se touche pas. Le Mac n'est pas une sauvegarde : ce qui sert va dans Git.
