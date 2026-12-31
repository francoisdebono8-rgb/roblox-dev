> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Files

| File | Role |
|---|---|
| `scripts/spec.py` | load, validate and resolve a spec into one tree; the slab-ground and mesh-first gates; built-in stairs |
| `scripts/prove.py` | P1-P9, plus the design checks (`checks_design.py`), budget (`checks_budget.py`) and terrain checks (`checks_terrain.py`) |
| `scripts/reach.py`, `geom.py`, `outline.py` | reachability envelopes, raycasts, the shared lake outline |
| `scripts/plan.py`, `preview.py` | the annotated plan PNG; a quick 3D look |
| `scripts/terrain.py` | heightfield, materials, caves, preview |
| `scripts/emit.py`, `serve_map.py`, `build_map.py` | Luau / rbxmx emitters, the HTTP server for Studio, the runbook |
| `scripts/blockout.py` | a playable placeholder from a game's `layout` block |
| `scripts/theme.py`, `lighting.py` | palettes from reference images; lighting presets |
| `scripts/capture_receiver.py` | receives screenshots from `luau/capture_views.lua` |
| `scripts/verify_map.py` | prover self-test (11 sabotages) |
| `scripts/luau/build.lua` | THE builder (bootstrap) |
| `scripts/luau/build_terrain.lua`, `tide.lua`, `horizon_ocean.lua` | terrain voxels, tides, the ocean ring |
| `scripts/luau/verify_build.lua`, `verify_placement.lua`, `verify_ground.lua`, `verify_terrain.lua` | verify the place |
| `scripts/luau/spawn_probe.server.lua`, `calibrate.lua` | playtest probes |
| `scripts/luau/ambient.lua`, `install_dressing.lua`, `sample_view.lua`, `capture_views.lua` | ambient motion, edit-mode mesh install, rendered-colour sampling, screenshot tour |
