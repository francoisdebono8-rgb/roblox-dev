# Outils tiers installés le 26/12/2026 (OUTILLEUR)

Demande de François (26/12, 1 h 47) : « je veux que tu installes tout, et que chaque discussion me dise ce qu'elle en a tiré ». Liste et prix : doc projet `claude/outilleur-outils-par-partie-2026-12-26.md`.

## Ce que ce dossier est, et n'est pas

- Ce sont les **sources telles quelles**, prises sur le dépôt officiel de chaque outil, à la version indiquée, avec leur licence.
- **Rien n'est branché dans le jeu.** Ce dossier n'entre pas dans le build : `build.py` ne lit que `src`, `assets`, `vendor` et `tools/capture`.
- Pour s'en servir dans le jeu, le DEV choisit le module, l'adapte, le déclare dans `THIRD_PARTY.md` et `vendor/manifest.json`, puis le teste dans Studio (règle des modules externes).
- On peut aussi l'essayer d'abord dans une place à soi du LAB, en copiant le dossier dans Studio.

## Les outils

| Dossier | Outil | Pour qui | À quoi il sert ici | Licence | Source (version) |
|---|---|---|---|---|---|
| `shapecasthitbox/` | ShapecastHitbox | DEV | Contacts par volume balayé (bloc, sphère, rayon) pour les coups. Son auteur dit qu'il est récent et peu éprouvé. | MIT | github.com/TeamSwordphin/ShapecastHitbox @ `ac5c0e0` (12/08/2025) |
| `springshaker/` | SpringShaker | DEV | Tremblements de caméra sur un ressort amorti, pour les impacts. Ses dépendances Promise et Janitor sont dans `src/Packages`. | Apache-2.0 | github.com/nilleniumrust/SpringShaker @ `737912a` (03/04/2026) |
| `rbxcamerashaker/` | RbxCameraShaker | DEV | Le module de tremblements le plus utilisé, avec des réglages tout prêts. | MIT | github.com/Sleitnick/RbxCameraShaker @ `1541209` (15/12/2019) |
| `profilestore/` | ProfileStore | DEV | Sauvegarde des profils avec verrou de session, à comparer avec `Server/ProfileRepository`. | Apache-2.0 | github.com/MadStudioRoblox/ProfileStore @ `45c9847` (31/07/2025) |
| `gameanalytics/` | SDK GameAnalytics | DEV | Rétention, entonnoir, tests A/B. Il faut un compte GameAnalytics (le oui de François) et des clés, qui ne vont jamais dans le dépôt. | MIT | github.com/GameAnalytics/GA-SDK-ROBLOX @ `ecf9557` (07/10/2026) |
| `blinkblox-99f72e6.zip` | BlinkBlox (suite de Blink) | DEV | Messages client-serveur compacts, décrits dans un fichier `.blink`. Dans l'archive, `src/` contient le compilateur (il tourne avec Lune, hors de Studio) et `plugin/` le plugin Studio (à construire avec darklua). Il est en archive, car le contrôle des frontières lit une chaîne `"./"` de son code comme un lien vers tout le dépôt. | MIT | github.com/XopoIII/BlinkBlox @ `99f72e6` (25/12/2026) |

Ce qui n'a pas été copié :
- le script de construction Windows du plugin BlinkBlox (`plugin/build.bat`) ;
- les mesures de SpringShaker (`__benchmarking`) ;
- dans le Promise fourni avec SpringShaker, ses propres tests et leurs dépendances (`modules/`, `docs/`, `runTests.server.lua`, `test.project.json`, `testez.toml`). Le code qui sert (`lib/`) et sa licence sont là.

Les docs d'origine de ces dossiers gardent leurs liens vers leurs propres sites. `tools/check_project_docs.py` ne contrôle donc que ce README-ci.

## Ailleurs que dans ce dossier

- **Les références** (sites, vidéos, conférences) : `docs/tools/REFERENCES.md`.
- **AnimAide** (extension Blender) : déposée dans `LAB/animaide-d247d71.zip` sur le Mac et installée dans Blender 5.2.3. **Elle ne s'active pas.** Elle s'appuie sur des fonctions que Blender 5 a retirées (`TIME_MT_editor_menus`, `action.fcurves`, 55 usages). Son dossier reste dans les extensions de Blender, désactivé. Dans Blender 5, le menu Clé (Key) de l'éditeur de courbes fait déjà une partie de ce qu'elle faisait (fondus et adoucissements).

## Pas installé ici, et pourquoi

| Outil | Pourquoi | Ce qu'il faut |
|---|---|---|
| **UI Labs** (plugin Studio, gratuit) | Il est écrit en TypeScript, et son fichier tout prêt est sur la page des versions de GitHub, que mon accès réseau refuse. | Un clic de François sur « Install » dans le Creator Store, ou une version construite plus tard. |
| **Plugin Studio de BlinkBlox** | Pour le construire, il faut darklua, un programme à télécharger, ce que mon accès ne permet pas. | Le plugin Blink du Creator Store (un clic), ou darklua sur le Mac. |
| **Jest Lua** | Il dépend d'autres paquets qu'on installe avec Wally ; les copier seuls ne marcherait pas. | Le DEV l'ajoute avec Wally (`jsdotlua/jest`) le jour où il en a besoin. |
| **Moon Animator 2**, **CDP**, **Animation Layers** | Ils sont payants. | Le oui de François : 19,99 $, prix à voir, 30 $. |
| **EmberGen** | Il ne tourne ni sur Mac ni sur macOS. | Un PC Windows ou Linux. |
| **Pack Sonniss GDC 2026** | Il pèse 7,47 Go. | Le oui de François pour ce téléchargement. |
| **Machines à états des Animation Graphs** (bêta) | Elles s'activent dans Studio (File > Beta Features), ce qui touche l'écran de François. | Un clic de François. |
