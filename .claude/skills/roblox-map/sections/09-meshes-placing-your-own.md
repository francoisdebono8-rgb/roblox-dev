> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Meshes: placing your own

A mesh placement is a part that names a `mesh`. **It is still a Box in the
resolved tree** - it has to be, or the prover goes blind and a forest stops
blocking sightlines. Give it the model's MEASURED size; the builder clones the
model, scales it by `meshScale`, and puts its base on the box's bottom face.

```json
{ "id": "Oak1", "mesh": "tree_oak", "size": [14, 22, 14], "pos": [40, 11, -30],
  "yaw": 35, "roles": ["prop"], "decor": true }
```

Mesh ids come from your own `{name: assetId}` JSON: `build_map.py --asset-ids`,
`serve_map.py --asset-ids`, or the spec's `"assetIdsFile"` (relative to the
spec). A mesh with no id is reported as MISSING at build time, never silently
skipped. `build.lua` loads each asset once into a `ServerStorage` cache keyed by
its `AssetId` attribute and clones per placement (176 props from 12 `LoadAsset`
calls); a regenerated mesh gets a new id, which is what invalidates the cache.
For meshes installed in edit mode from your own placement list, use
`luau/install_dressing.lua` and save the place.

What the builder depends on, all measured:

| Fact | Why it matters |
|---|---|
| Stud scale: 1 Blender unit imports as exactly 1 stud | sizes in the spec are the model's real size |
| Origin at the **base centre** | an asset drops at a ground position with no per-asset offset |
| **The front of an imported asset is Roblox -Z** | a door modelled on Blender -Y lands at local -Z. Measure a new model's front before trusting it: clone, `PivotTo(CFrame.new())`, print the door part's offset |
| Parts named `asset__role` (`cottage__stone_light`) | the theme colours each part by role on arrival. Match the role with `"__([%a_]+)"` - `%a+` stops at the underscore, the palette lookup misses SILENTLY and the mesh keeps default grey (that shipped 361 grey parts) |
| **Roblox names an imported MeshPart after the glTF MESH DATA, not the object** | set `obj.data.name = obj.name` before export, or every part arrives as `Cube.114` and no role resolves |
| Upload as `Model`, never `Mesh`; textures as `Image`, never `Decal` | both wrong choices succeed and come back Approved, and only one of each works |

**NEVER TYPE AN ASSET BOUND.** A bounds table carried a comment saying the
numbers were "measured from the generated glbs". They were not - they were typed
from the generator's parameters. An audit against the real exports found:

| asset | declared | measured | drift |
|---|---|---|---|
| mound | 60 x 6.2 x 60 | 53 x 11.7 x 52.7 | **47%** |
| cliff | 40 x 34 x 16 | 42.3 x 53.8 x 17.4 | **37%** |
| lilypad | 4.1 x 0.3 x 4.3 | 4.1 x 0.25 x 4.3 | 20% |

The mound had been REGENERATED taller and nobody updated the table, so every
placement, overlap test and density sample had been reasoning about a shape that
no longer existed. Measure the exported file. **A guessed bound is a wrong
position.**

**MESH COLLISION IS ON BY DEFAULT, WITH A NAMED EXCEPTION LIST.** The asset
cache once set `CanCollide = false` on every part of every mesh, so a player
walked through every tree, house, market stall and the entire boundary cliff.
Nothing errored, nothing looked wrong in any screenshot, and no check covered
it - it is only discoverable by walking into something. `build.lua` sets
collision **per instance**, hardcoded rather than a spec option:

```lua
local WALK_THROUGH = {lilypad = true, veg_patch = true, crop = true,
                      grass = true, flower = true}
```

Everything not named there collides, with `CollisionFidelity.Box`. Wrong in the
permissive direction makes a map unplayable; wrong in the strict direction just
trips someone on a lilypad. `verify_build.lua` fails on any collidable-class
mesh part with collision off.

**Static scenery lives in the place, not in a runtime script.** A map's 336
meshes cloned by a server service at boot worked and passed every gate, but the
world was empty in edit mode and nothing was in the saved place. And never put
runtime-made instances inside a Rojo-managed subtree: a runtime dresser placed
897 meshes perfectly, then Rojo reconnected and every tree vanished, because
Rojo reconciles `Workspace.Map` against its source and deletes what is not
there. That is Rojo working correctly, and it reads exactly like Rojo being
broken. `MeshId` is not settable from a Rojo `.model.json`; in an `.rbxmx` it is
an ordinary `<Content>` property, so bake meshes into the map's `.rbxmx` (edit
it with an XML parser, never a regex: a part carrying a PointLight has a nested
`<Item>`), or install them in edit mode and save.

---
