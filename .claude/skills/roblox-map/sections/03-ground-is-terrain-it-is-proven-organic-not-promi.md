> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## GROUND IS TERRAIN. IT IS PROVEN ORGANIC, NOT PROMISED.

"A ground plane level for more than 120 studs is a bug" sat in bold in this
file while three maps in a row shipped on flat Part slabs. Prose does not stop a
flat map, so this is code:

- **`spec.py` refuses slab ground.** A ground-role part 64+ studs on a side is
  rejected unless the spec states `"ground_is_parts": "<reason>"` (a floating
  sky arena is the legitimate case; `sky_citadel` and `duel_arena` say so).
- **`scripts/terrain.py`** builds ground as Roblox SMOOTH VOXEL TERRAIN from a
  heightfield. A spec's `terrain` block declares LANDFORMS - a shape (lobed,
  domain-warped ellipse or polyline), a PROFILE of `[inside-distance, height]`
  points and an op (`smax` rise, `smin` cut, `set`, `terrace`) - plus graded
  PATHS, flattened building PADS, 3D CAVES, ZONES with an access rule (`always`,
  `swim`, `lowTideOnly`), and TIDE levels and gates. Output: heightfield,
  material map, masks, `terrain.json` and a preview PNG, all from one spec.
  `specs/meadow_island.json` is a worked example. **Outside a landform's first
  profile point it does not exist** (np.interp clamps; the first smoke run lifted
  the whole sea to 90 studs).
- **`scripts/checks_terrain.py`** runs inside `prove.py`, and each check FAILS
  the map it was written for (`--selftest` proves it on a flat map, a boxy map
  and an organic one):

  | | Check | Fails |
  |---|---|---|
  | T1 | Flatness | a plain over 120 studs across outside pads/paths, >10% flat land, pads over 25% of land |
  | T2 | Relief | under 48 studs of land relief, or fewer than 3 gentle ground LEVELS (beaches, shelves, terrace treads, plateau tops) |
  | T3 | Boxiness | any cliff REGION more than 50% aligned to the X/Z axes - the fingerprint of a rectangle |
  | T4 | Tides | a zone not reachable (or still reachable) as declared at LOW and HIGH tide; anyone stranded when the tide rises |
  | T5 | Caves | radius under 1.6x character height, grades over the design slope, a mouth that never meets daylight, a tide-gated cave the tide does not gate |
  | T6 | Coast | WARNs on a coastline without both cliffs and beaches |
  | T7 | Earthworks | a road needing more than 32 studs of fill or cut |
  | T8 | Cliff cover | WARNs on a lot of bare steep voxel cliff (see fact 2 below) |
  | T9 | Empty land | once the map is dressed (any part with a `mesh` or the `prop` role), over 35% of 64-stud dry land cells with nothing within 56 studs. P11 samples parts, so on a terrain map it defers here |
  | T10 | Spawn | no spawn, or one under water at high tide, on ground over 20 degrees, buried in the terrain, or dropped from high above it |

  T2 and T3 were each wrong on first contact and the reasons are in their
  docstrings: a histogram of all heights has no peak on a steady slope, and a
  map-wide average dilutes a local box below any limit.
- **Studio:** `serve_map.py` serves the heightfield as 3-byte-per-column binary
  chunks; `scripts/luau/build_terrain.lua` writes them with WriteVoxels (partial
  top-voxel occupancy is what makes it smooth), carves caves with Air, then fills
  water below the tide line. It runs as a BACKGROUND task and reports through
  `workspace.Terrain` attributes, because a big map outlasts an execute_luau call.
  `scripts/luau/tide.lua` moves the water between the tide levels one voxel band
  at a time and turns every `TideGate`-tagged volume into an undertow at high
  tide - the same rule T4 proves with. `scripts/luau/verify_terrain.lua` checks
  the BUILT voxels against the heightfield by numbers (on a real island build:
  484 columns, worst error 2.31 studs, every sea column wet, both caves carved) -
  it needs no screenshot, so it works with Studio in the background.

**Studio facts about terrain, all measured:**

1. **Smooth terrain's surface sits about 2 studs ABOVE heightfield + lift**
   (half a voxel; 1.9-2.3 at 11 probed points). Anything placed at the raw
   heightfield value is buried 2 studs deep. T10 checks spawns against it; give
   a part or a mesh standing on terrain the same 2 studs.
2. **Detail noise on a cliff becomes a field of tiny triangles.** Roblox meshes
   the heightfield at 4-stud voxels, so roughness on steep ground reads as
   crushed crystal, never as a clean rock face. `terrain.py` smooths steep
   ground instead of roughening it. To get faceted cliffs, cover them with your
   own cliff models.
3. **Terrain water ends in a hard square at the map edge.** Filling voxels to
   the horizon is millions of voxels; `horizon_ocean.lua` rings the map with a
   shallow band of real terrain water over a dark floor, so it matches by
   construction, and `tide.lua` moves it with the tide.
4. **An inland map has no water.** With the tide below every column the water
   fill region inverted and failed with "Region is too large" after the ground
   was built; `build_terrain.lua` now skips water when the tide is below the
   lowest ground.
5. `Terrain.Decoration` is not a scriptable member from plugin context.

---
