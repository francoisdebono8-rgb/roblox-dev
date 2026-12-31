> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The checks

`prove.py` runs every P check on every map, and the T checks on any spec with a
`terrain` block.

| | Check | Catches |
|---|---|---|
| P1 | Grounding | a platform declared grounded that floats |
| P2 | Standable surface | a top face with nowhere to actually stand |
| P2b | Recovery margin | a return climb that spends the whole wall budget |
| P3 | Intent match | unreachable high ground, **reachable-but-undeclared**, pockets with no way out |
| P4 | Anchor legitimacy | anchors that are invisible, non-solid, or out of range |
| P5 | Sightlines | an arena too enclosed to duel in or too open to hide in |
| P6 | Overlap | interpenetrating parts |
| P7 | Role coverage | a shipped movement tech with nowhere to use it |
| P8 | Symmetry | a ring of congruent parts that is not evenly spaced |
| P9 | Ring-out counterplay | a fall shorter than the ragdoll it is supposed to allow you to recover from |
| P10 | Coplanar surfaces | two overlapping faces at one height (they flicker) |
| P11 | Empty space | too much of the map with nothing within reach |
| P12 | Entrances | a door that faces nothing you can walk to |
| P13 | Feature dressing | a landmark or water body with a bare edge |
| P14 | Props in water | a prop standing in a lake |
| P15 | Clear routes | a prop blocking a declared route |
| P16 | Enclosure | a boundary with a gap, a barrier you can hop, or no boundary and no `open_edges` reason |
| P21 | Performance budget | too many unique meshes or textures per biome, a mesh over its triangle class budget, too many instances or shadow casters |

**Reachability is tri-state and must stay that way.** Any envelope model is an
approximation, and the two questions want the error to point opposite ways:
"can I reach the ledge" wants a conservative envelope, "can I reach outside the
map" wants a generous one. So both are run. `DEFINITE` means the conservative
envelope gets there, `MAYBE` means only the generous one does, `NO` means
neither. Never collapse MAYBE into either neighbour.

**On `--res`.** Surface sampling defaults to 4 studs (the duel arena: 1376
nodes, 0.9s; at 2.5 studs, 3552 nodes and 2.0s). Verdicts are stable across 5.0
down to 2.5, but a *marginal* surface can move `NO` -> `MAYBE` as resolution
rises, because a finer grid puts a node slightly nearer the edge it is jumping
from. On the duel arena the posts do exactly this: the nearest deck node is 20.0
studs away at res 4 and 19.25 at res 2.5, against a 19.75-stud slide-speed
envelope. That is information, not noise - a surface whose reachability depends
on where you stand to within a stud is one a player will fail half the time.
Re-run at a finer resolution before trusting any `NO` you were hoping would be
`MAYBE`.

**P21 needs triangle counts.** Give them in the spec's `"meshes"` table (or a
JSON file named by `"meshesFile"`), keyed by mesh name:
`{"tree_oak": {"tris": 812, "kind": "tree", "textures": ["oak_atlas"]}}`.
Class budgets: grass 120, rock 300, building 800, palm 1200, cliff 1500, tree
2500, landmark 3000-8000; at most 40 unique meshes and 12 unique textures per
biome. A placed mesh with no measured triangle count is UNVERIFIABLE, never
PASS. Raise a budget per map in `"budget"`, with a reason.

---
