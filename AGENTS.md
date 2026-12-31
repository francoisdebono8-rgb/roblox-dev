# Instructions pour les agents

- Lire uniquement les fichiers pertinents pour la tâche. Ne pas parcourir tout le dépôt sans nécessité.
- Privilégier la simplicité, la robustesse et la vitesse de mise en vente.
- En Luau/Roblox, séparer le client du serveur et valider les données côté serveur.
- Ne jamais ajouter de secrets, de code obfusqué ou de dépendances douteuses.
- Chaque produit doit être simple à installer, documenté et testable.
- Ne pas construire de framework générique avant qu'un produit réel ne l'exige.
- Réutiliser `shared` uniquement lorsqu'au moins deux produits ont réellement besoin du même composant.

## Où aller

- **Ninja Duel** : commencer par `games/ninja-duel/CLAUDE_START_HERE.md` (une commande : `python3 tools/dev.py etat --metier …`). Le backlog est cumulatif ; la dernière mission historique n’est pas un ordre autonome. Distinguer essais techniques et acceptation Studio/humaine.
- **Forge** (créer, publier ou améliorer un produit, Forge Studio UI) : lire d’abord `plugins/AGENTS.md`.

## Frontières d’architecture

- `games/ninja-duel` contient uniquement Ninja Duel et son laboratoire.
- Ninja Duel ne doit importer ni embarquer de code de `plugins`, directement ou via `shared`.
- `plugins/*` (y compris Forge Playground) ne doit importer ni embarquer de code de Ninja Duel ou Motion Lab.
- Motion Lab reste exclusivement sous `games/ninja-duel/motion-lab`. Son adapter peut dépendre de Ninja Duel ; le runtime Ninja Duel ne dépend jamais de Motion Lab.
- `shared` reste réservé aux composants dont l’usage transversal est démontré. Ne pas déplacer un composant sur la seule base de son âge.
- Les documents Forge sont sous `docs/forge`. Missions, rapports, briefs archivés et suivi courant Ninja Duel sont sous `games/ninja-duel/docs/{active,combat,movement,characters,systems,research,tools,reports,archive,current}/`.
- Avant tout déplacement/suppression, rechercher les références et identifier tous les consommateurs. Conserver et signaler les usages ambigus. Aucune suppression sans preuve.
- Vérifier les frontières avec `python3 tools/check_architecture.py`, puis les builds/tests des consommateurs concernés. Les imports calculés nécessitent une revue humaine.
