# Ninja Duel — commencer ici

Do not depend on prior chat history. The repository is the source of truth.

Verify the current HEAD and authoritative Ninja Duel branch before working.
Do not assume main or any historical branch is current.

## Arriver : une commande

Depuis `games/ninja-duel` :

```sh
python3 tools/dev.py etat --metier DEV      # ou CM, ANIMATEUR, DESIGN, OUTILLEUR
```

Espace neuf : `bash tests/install_tools.sh` d'abord (luau, lune) ; le premier contrôle complet y prend dix minutes, les suivants reprennent ses preuves.

`etat` donne le HEAD, l'état en une page, ce qui a changé depuis ton passage et les transmissions pour toi (4 000 caractères environ). Ensuite, seulement ce que la tâche demande :

| Tu cherches | Commande |
|---|---|
| une décision, un ticket, une transmission | `python3 tools/dev.py doc DEC-071` |
| où une chose est écrite, archives comprises | `python3 tools/dev.py doc mots`, puis `-n 1` pour lire |
| le travail ouvert | `python3 tools/dev.py tickets P0` |
| qui charge un module, quels essais l'ouvrent | `python3 tools/dev.py qui Client/HubClient` |
| ce que ton changement a pu casser | `python3 tools/dev.py impact` |
| le contrôle complet d'un commit | `python3 tools/dev.py valide` |

**Ne pas lire en entier** SINCE_LAST_CLAUDE, CURRENT_STATE, MASTER_BACKLOG ni DECISIONS : ensemble, ils dépassent ce qu'une discussion peut tenir. `doc` en sort la section voulue.

## Qui possède quoi

[VISION](docs/active/VISION.md) la finalité · [DECISIONS](docs/active/DECISIONS.md) ce qui est autorisé · [CURRENT_STATE](docs/active/CURRENT_STATE.md) les faits et leurs preuves · [MASTER_BACKLOG](docs/active/MASTER_BACKLOG.md) le travail · [SINCE_LAST_CLAUDE](docs/active/SINCE_LAST_CLAUDE.md) les transmissions · [EXECUTION_RULES](docs/active/EXECUTION_RULES.md) la méthode, dont « Ce qui coûte » · [ENGINEERING_REVIEW](docs/active/ENGINEERING_REVIEW.md) le diagnostic Codex. Les [archives](docs/archive/README.md) sont de l'histoire, jamais un ordre.

## À lire une fois, selon le travail

- Tous : [RUNBOOK](docs/tools/RUNBOOK_4_DISCUSSIONS.md) (qui touche quoi, la place, Studio) ; EXECUTION_RULES avant de pousser.
- Un personnage : DEC-026, puis sa bible par [ROSTER_20](docs/characters/ROSTER_20.md).
- Les écrans : `docs/design/systeme/ECRANS.md`. Un clip : `tools/capture/README.md`. Un geste : `tools/syphodev/README.md`. Une tenue : `tools/tenues/README.md`.
