> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## The standard (a 100-move anime-style showcase, verified in Studio 2026-10-29)

The bar this skill was tuned to: 20 characters and 100 moves, built with this skill, recorded and
verified in Studio. Judge every new effect against that level, never below it.

**What made it that standard. Do all of these:**
1. **Every element is the real thing** (RULE ZERO below). Weapons, creatures and a coffin are meshes, and
   a slam leaves a real crater with debris.
2. **Ultimates get the anime set-piece layer:** impact frames, an FOV punch, focus lines, letterbox and
   camera cuts (sim actions `fov`, `overlay`, `bloom`, below).
3. **Run the polish pass on every effect, last:** `sim/effects/fxpolish.py`, `polish(d)`.
   - An energy dome becomes a ForceField shell in the most saturated colour, around a Neon core at 0.6x
     size that goes out first.
   - Crater rims take the arena's stone colour.
   - Aura flames and sparks go on the Part, not an Attachment.
   - Coloured afterimages are at least 0.6 transparent.
   - Lingering smoke is smaller and see-through.
4. **Saturated colour, never a pale mix.** A pale dome draws as clear glass, and a pale core blooms to
   white. For a darkness move, make the world pale and let the darkness be the black, with no additive
   glow on the black.
5. **The target reacts like a body** (next section). A hit on a body that floats upright reads as
   broken, however good the particles are.
6. **The camera frames the whole action.** Check the first and last frame of every cut, keep end
   close-ups at 4-5 studs, and never put the lens inside the caster.

**The gate before a recording.** Every check must pass, judged on numbers, not by eye:

| Check | Pass |
|---|---|
| `python sim/tools/sa_parent_check.py` | 0 SurfaceAppearances off a MeshPart |
| `lune run sim/tools/lune/build_check.luau <kits/*.luau>` (run from a folder whose `aftman.toml` or `rokit.toml` lists Lune) | every kit OK |
| `lune run sim/tools/lune/compile_check.luau <scripts>` | every script OK |
| `node sim/tools/phys_audit.js [prefix]` | no gap, sink, hover or STILL DOWN line |
| A sim snap of every move at its beats (`sim/snap.js`), tiled into one sheet per character | looked at once |
| One full warm play of every move in Studio before the real take | without it, fresh MeshPart + SurfaceAppearance pairs show "being generated" |
| The take itself | 0 "being generated" warnings; 0 effect or caster touches on the target; the get-up's lowest point at least -0.05; worst frame about 40 ms |
