# Les pièces du monde (DESIGN, 27/12)

Des modèles d'essai pour montrer une direction, dans une place à part. **Rien d'ici n'est dans le jeu.** L'ANIMATEUR peut les prendre, les refaire ou s'en servir d'exemple. La direction est dans `docs/design/systeme/MONDE.md`.

| Fichier | Rôle |
|---|---|
| `forme.py` | formes de base, signes, laque, pierre, lampion |
| `foret.py`, `pieces_foret.py` | 31 pièces de forêt, 65 883 triangles |
| `village.py`, `pieces_village.py` | 76 pièces de village, 116 706 triangles |
| `export.py` | Blender (`pip install bpy`) vers un `.rbxm` au format de `Client/MeshKit` ; demande `lune` |
| `pose.luau` | construit un kit dans une place en jeu. **Réécrit après la passe, pas relancé** : à essayer avant de s'y fier |
| `pose_foret.luau`, `pose_village.luau` | la place exacte de chaque pièce ; `_G.avant(true)` et `_G.avantV(true)` remontrent le jeu tel qu'il est |
| `planches/` | les planches du rapport |

`python3 export.py <sortie.rbxm> KitForet foret pose_foret.luau`, puis importer dans ReplicatedStorage d'une place de test, jouer, et dans le client `task.spawn(function() _G.charger("KitForet") end)` (60 à 100 secondes).

**Connu** : les feuilles doivent rester mates (la surface brillante brûle au soleil bas). Le chemin de la forêt s'arrête avant la porte. La toile du camp est floue de près. La barque et le bas des séchoirs de l'est sont dans le cercle `EastBank` ; un ponton et des caisses touchent `Lake`, `Plaza`, `Avenue`, `Dumplings`, `NorthAvenue` par le bord : à vérifier avec `Shared/RoundVillage` avant de poser quoi que ce soit. Aucune collision n'a été donnée à ces pièces.
