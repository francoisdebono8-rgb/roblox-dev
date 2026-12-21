# La planche d'un quartier, avant / après (OUTILLEUR, 20/12/2026, DEC-061, KONOHA-002)

La demande du DEV : « un quartier : des angles fixes au sol et depuis les toits, les mêmes avant et après ». Elle sert pour BackAlley et la rue d'Ichiraku, les premiers quartiers faits du kit de l'ANIMATEUR (`Shared/DistrictKit`, `Server/District`). Un quartier ne s'allume (`enabled`) qu'après le oui de François sur sa planche.

| Fichier | Rôle |
|---|---|
| `planche_quartier.luau` | Le client du Play, `NDDistrictBoard`. Il pose la caméra sur un angle et cache l'interface et le corps du joueur. Il garde la lumière du jeu (`Shared/Look`), la même aux deux dates |
| `planche_quartier.py` | Monte la planche : une ligne par angle (le sol d'abord, puis les toits), l'avant à gauche, l'après à droite |
| `test_planche_quartier.py` | Ses tests, sans Studio |
| `planche_imports.luau` | (21/12, DEC-064) Le serveur du Play, `NDImportBoard` : des modèles importés posés en file à côté d'un géant de la route haute, chacun avec un corps de 6,5 studs, le plus grand mis à la hauteur d'un géant sur le géant d'en face. Il donne leurs tailles et les vues |
| `planche_imports.py` | Monte la planche des modèles importés : ce que le jeu en a chargé, leur taille en corps, puis les vues de près et depuis le chemin |
| `test_planche_imports.py` | Ses tests, sans Studio |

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

## Les lieux forts de DEC-064 (21/12)

La demande du DEV (INBOX-DEV-VILLAGE-20261221) : « les vues fixes "avant" de ces trois lieux, dont une depuis la forêt et une depuis un toit voisin ». Les lieux sont à leur point du plan de DEC-064 (`Board.DISTRICTS`, champ `plan`). Quatre angles chacun, figés dans `Board.FROZEN` :

| Lieu | Au sol | D'en haut |
|---|---|---|
| GreatGate, la grande porte | depuis la forêt, sur le chemin, entre deux géants ; depuis la rue principale, la porte de dos | depuis la route haute, le palier du géant 6, à travers la porte ; depuis les toits du village |
| HospitalRoof, le toit de l'hôpital | au bout de la ruelle, sa façade ; son angle ouest | depuis la tour voisine, au-dessus de son toit ; depuis les toits, au pied de la falaise |
| Academy, l'académie | la ruelle de derrière, côté falaise ; depuis l'avenue, derrière l'immeuble | depuis le toit de l'immeuble voisin ; depuis les toits, au pied de la falaise |

**Les angles proposés par la carte ne voyaient rien.** Aux deux points du plan, le village a déjà un bâtiment généré : `Hospital` et `Archive`, 71 × 49 × 59 studs chacun. Ils sont enfermés entre des immeubles. Un rayon a cherché d'où on les voit : l'hôpital, seulement du bout de sa ruelle ou de son angle ouest ; l'académie, seulement de la ruelle de derrière. Les angles ont été posés à la main d'après lui.

Planches « avant » : `docs/reports/quartiers/GreatGate_2026-12-21.jpg`, `HospitalRoof_2026-12-21.jpg`, `Academy_2026-12-21.jpg`. Captures et `angles.json` : `docs/reports/quartiers/avant-2026-12-21/`.

## La planche des modèles importés (21/12)

La demande du DEV : « une planche des trois candidats gratuits à côté d'un géant, à l'échelle, de près et depuis le chemin ».

```sh
# dans une Studio à soi : d'abord, en Édition, insérer les candidats comme la Boîte à outils
#   (game:GetObjects("rbxassetid://<id>")) dans ServerStorage.NDImportBoardSource.A<id>, sans enregistrer
# puis Play :
python3 tools/robots/inject.py --server importboard   # Serveur : _G.NDImportBoard.setup({giant=6, dress=7})
                                                      #   attendre state() « prêt » ; la réponse donne les vues
python3 tools/robots/inject.py quartier               # Client : pour chaque vue, _G.NDDistrictBoard.look(eye, at, fov),
                                                      #   puis Roblox_Studio screen_capture (Client) sous <vue>.jpg
# etat.json = la réponse de state() ; à la fin _G.NDImportBoard.clear() et _G.NDDistrictBoard.done()
python3 tools/quartiers/planche_imports.py <dossier> --commit <sha>
```

**Le jeu ne charge pas un modèle gratuit d'un autre créateur.** `Server/District.import` passe par `InsertService:LoadAsset`. Pour les trois candidats, la réponse est « Requester does not have permission for Asset », en Play comme en Édition. C'est pourquoi la planche les prend dans une copie insérée en Édition (`game:GetObjects`, comme la Boîte à outils), nettoyée comme le kit.

La planche : `docs/reports/quartiers/imports_geant6_2026-12-21.jpg`, ses captures et `etat.json` dans `imports-2026-12-21/`.

