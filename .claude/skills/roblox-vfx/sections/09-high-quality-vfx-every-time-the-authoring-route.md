> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## HIGH-QUALITY VFX, every time (the authoring route)

The bar: an effect at the level of a pro showcase or an anime set-piece,
built ENTIRELY from your own assets. Harvested packs are a REFERENCE set to
learn from, never shipped or sampled. Blender meshes and maths-made textures
fill every role. Follow these steps in order; skipping one is how the first
attempts came out "not amazing".

1. **Tear down a reference first.** Download it, measure per-frame luma and
   saturation, cut numbered strips at native fps, and write a phase timeline
   with numbers (durations, growth curve, colour hexes per phase, layer list
   with Roblox technique each). Tools: `references/corpus/tools/` (events.py,
   strip.py, measure.py). Keep the heavy files (downloads, frames, strips) in
   your research folder from `LOCAL.md`, never in the skill. Never author a big
   effect from imagination.
2. **Textures from the measured recipes.** `sim/tex/make_textures.py` (on the
   toolkit `sim/tex/vfxtex.py`) implements the texture rules: hard ~1 px edges
   + separate halo, 2-3 cel grey levels with a darker rim, asymmetric shapes,
   4-11 % padding, flipbooks whose COVERAGE IS SOLVED to the measured template
   (frame 0 small, peak t 0.13-0.33, erode from ~0.4, gone by ~0.85). New
   category = new function there. Magic circles: `sim/tex/magic_circles.py`
   (own rune alphabet, 4 separable layers, baked bloom). Cel fire volumes:
   `sim/blender/volume_flipbook.py` (Blender, procedural).
3. **Meshes in Blender** (`sim/mesh/make_meshes.py`): U along the motion and
   tiling, V across, full 0..1 UV. Mesh textures (`mesh_*`) are laid out in
   UV space, not as radial sprites. Roblox has NO mesh UV scroll: meshes move
   by Size / CFrame / Transparency / SurfaceAppearance.Color tweens.
4. **Build the effect as a parametric builder** (`sim/effects/build_*.py`),
   every number from step 1, scaled from one size parameter (R). Layer roles:
   flash, core, body, secondary strokes, ground, residue, screen grade. Big
   moves get the camera, a 1-frame flash, a held whiteout and a cooling
   ColorCorrection; ordinary moves do not (measured: 4/4 ultimates, 0/9 moves).
   Add the effect to `sim/effects/index.json` so the workbench lists it.
5. **Judge in the sim** with ONE numbered strip at the phase times plus
   `metrics()` (flash frames by luma, peak timing). Fix, re-strip. Only then:
6. **Studio:** `node sim/studio_kit.js effects/<e>.json <out>` writes a Studio
   KIT (`<e>.luau` + `<e>.assets.json`), not the plain `toLuau()` module: a game
   script may not write MeshPart.MeshId or SurfaceAppearance.ColorMap, so the kit
   is `buildTemplate(assets, parent)` (EDIT mode, plugin/command bar: meshes via
   CreateMeshPartAsync, textures set, every property write pcall'd and reported in
   `M.PROP_FAILS`) + `spawn(origin, template)` / `play(h)` (RUNTIME LocalScript:
   clones, applies the origin to every part CFrame, moves grades into Lighting and
   removes them after). Upload textures as Image and meshes as Model (FBX from
   `sim/mesh/obj_to_fbx.py`, never the raw .obj; the Open Cloud key is read from
   the environment variable named in `LOCAL.md`), then insert each model once to
   read its inner MeshId (the kit needs the MESH id).
   Before Studio, run Lune: compile check + buildTemplate against Roblox
   reflection: `lune run sim/tools/lune/compile_check.luau <kit>` and
   `lune run sim/tools/lune/build_check.luau <kit>` (run lune from a folder whose
   `aftman.toml` or `rokit.toml` lists it).
   Not exported: the caster rig animation and ghost afterimages.

Self-review before showing anything (from the theory study): peak in the
first ~25 % of life; layers die at different times; flash 1-4 frames, hard
off; dark copy under every bright stroke; white at the peak, colour at the
rims; one dominant hue + a desaturated accent; residue outlives the event;
greyscale check still reads; nothing symmetric; no linear fades.

First full proof: `effects/explosion_crimson.json` (builder
`build_explosion.py`), a 14.5 s sky-circle detonation on a measured
anime-explosion skeleton, all own assets.

---
