> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## NEVER LET ANYTHING SIT ON y=0

**This bug has shipped twice. Verify it after every single build.**

Studio draws its editor grid at exactly `y = 0`. Any surface landing there gets
the grid painted across it - the "weird square pattern". It is editor-only and
never appears in a published game, but it makes finished work look broken.
Run `scripts/luau/verify_ground.lua` (paste into execute_luau) after every build.

**Occurrence 1:** a 470-stud ground slab had its top at y=0. Fixed by lifting
the whole map 0.5 studs.

**Occurrence 2:** every PART was correctly above zero and the LAKE was not. A
part-only check passed. The cause:

> **TERRAIN QUANTISES TO A 4-STUD VOXEL GRID.** A 0.5 stud lift is rounded away
> entirely. Terrain cannot be nudged by fractions of a stud.

**Occurrence 3:** the lift was only ever applied on the serve route, so maps
built with `emit.py` sat on the grid whatever the spec said (a farm map declared
lift 8 and verify_ground found 30 surfaces at exactly y=0.00). The lift is now
applied to the resolved tree, spawns included, so every transport agrees.

Rules, all needed:

1. **`volume.lift` must exceed one voxel (4 studs).** Default is **8** in every
   builder, and it should stay a multiple of 4 so parts and terrain agree. The
   spec stays authored around y=0; the map is raised at build time.
2. **Plan every terrain surface on an exact multiple of 4.** Not "about 2 studs
   down" - exactly 4, or 8. `terrain.py` refuses tide levels that are not.
3. **Two materials must never share a voxel band.** They do not blend, they
   fight, and the solid one wins whole voxels. A rock basin and its water
   overlapping by less than a voxel put grey slabs through the lake surface, and
   later flattened the whole lake to rock. The working layout is:

   | Band | Content |
   |---|---|
   | -4 .. 4 | rock basin |
   | 4 .. 8 | water, surface at 8 |
   | 8 | ground plane top (`lift`) |

`verify_ground.lua` reads the terrain voxels as well as the parts, because the
second occurrence was invisible to a part-only check.

---
