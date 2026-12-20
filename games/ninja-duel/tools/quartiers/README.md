# La planche d'un quartier, avant / après (OUTILLEUR, 20/12/2026, DEC-061, KONOHA-002)

La demande du DEV : « un quartier : des angles fixes au sol et depuis les toits, les mêmes avant et après ». Elle sert pour BackAlley et la rue d'Ichiraku, les premiers quartiers faits du kit de l'ANIMATEUR (`Shared/DistrictKit`, `Server/District`). Un quartier ne s'allume (`enabled`) qu'après le oui de François sur sa planche.

| Fichier | Rôle |
|---|---|
| `planche_quartier.luau` | Le client du Play, `NDDistrictBoard`. Il pose la caméra sur un angle et cache l'interface et le corps du joueur. Il garde la lumière du jeu (`Shared/Look`), la même aux deux dates |
| `planche_quartier.py` | Monte la planche : une ligne par angle (le sol d'abord, puis les toits), l'avant à gauche, l'après à droite |
| `test_planche_quartier.py` | Ses tests, sans Studio |

## Les angles

Ils sont figés dans `planche_quartier.luau` (`Board.FROZEN`), en coordonnées du monde, village agrandi (DEC-060). Ils ont été proposés d'après la carte (`Board.propose` : le centre, l'axe et le rayon de la rue dans `Shared/HubMap`), regardés dans Studio le 20/12, puis figés. Deux angles ont été déplacés à la main : le toit en trois quarts des ruelles (la caméra était dans une poutre) et le toit d'en face d'Ichiraku (un arbre devant).

**On ne les change plus** : l'après se prend avec les mêmes chiffres. Un nouveau quartier commence par `Board.propose`, un regard dans Studio, puis `Board.freeze(<quartier>)`, qui rend les lignes à recopier.

| Quartier | Au sol | Depuis les toits |
|---|---|---|
| BackAlley | l'enfilade dans un sens, puis dans l'autre ; les façades et les avant-toits vus d'en bas | le long de la ruelle ; le quartier de trois quarts |
| Ichiraku | Ichiraku de face depuis l'autre trottoir ; l'enfilade de la rue vers le sud, puis vers le nord | Ichiraku et sa rue depuis les toits d'en face ; la rue en plongée |

## Refaire une planche (dans une Studio à soi, `tools/robots/README.md`)

```sh
python3 tools/robots/inject.py quartier        # Client : _G.NDDistrictBoard.list()
# pour chaque angle : _G.NDDistrictBoard.shot("<quartier>","<angle>"), puis Roblox_Studio screen_capture (Client),
# image gardée sous <quartier>_<angle>.jpg ; à la fin _G.NDDistrictBoard.done()
python3 tools/quartiers/planche_quartier.py docs/reports/quartiers/avant-2026-12-20 <dossier après> --quartier BackAlley \
    --mots "AVANT (20/12, maisons générées)" "APRÈS (le kit, <commit>)"
```

Les captures « avant » du 20/12 sont gardées dans `docs/reports/quartiers/avant-2026-12-20/` (1280 px de large), avec `angles.json`. Les planches « avant » : `docs/reports/quartiers/BackAlley_2026-12-20.jpg` et `Ichiraku_2026-12-20.jpg`. Leur colonne « après » attend le kit.

## Limites

- Des villageois passent dans certains angles : ils ne seront pas au même endroit dans l'après.
- La caméra du jeu remet sa vue à chaque image. La planche reprend la sienne en dernier, avec son `Focus` sur le point visé : Studio ne dessine en détail qu'autour du `Focus`.
