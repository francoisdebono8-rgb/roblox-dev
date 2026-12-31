> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Run a whole set

One manifest, eight stages, all resumable: an asset whose output exists is
skipped unless `--force`.

```bash
python scripts/batch.py concepts --outdir work/farm   # 1-2  text -> concept png
python scripts/batch.py sheet    --outdir work/farm   #      LOOK at the gate sheet
# 3  Kaggle is OFF: image_to_3d.py per asset (the Space), or Kiln for hard surface
python scripts/batch.py meshes   --outdir work/farm   # 4    -> low.glb + normal
python scripts/batch.py orient   --outdir work/farm   #      LOOK once, whole set
python scripts/batch.py paint    --outdir work/farm   # 4b   spec + colour map
python scripts/batch.py publish  --outdir work/farm   # 5    Open Cloud upload
python scripts/batch.py studio   --outdir work/farm   # 6    emits _studio_wire.lua
```

Then run `_studio_wire.lua` through the Studio MCP's `execute_luau` in edit mode.

**Proven end to end on 2026-08-26** with a cow and a pig, and again on
2026-08-31 with a coin and a trophy: painted, uploaded, inserted, textured,
standing in a place, permanent.

### THERE ARE TWO IDS PER ASSET AND THEY ARE NOT INTERCHANGEABLE

Open Cloud cannot upload a raw **Mesh**, so stage 5 uploads a **Model**, and that
model *wraps* a MeshPart whose `MeshId` points at an inner Mesh asset Roblox
mints on ingest. `_assets.json` records the **model** id. Measured 2026-08-31:

```
AssetService:CreateMeshPartAsync(model_id) -> "Failed to load mesh asset"
AssetService:CreateMeshPartAsync(mesh_id)  -> OK, exact size
```

Two consequences, and the first one costs an hour if you meet it cold:

**A MeshPart cannot be expressed in a Rojo `.model.json`.** `MeshId` is not
settable by property assignment. Rojo will build the part, apply `TextureID`,
`Size` and `CFrame`, and leave the geometry blank - and the only symptom is the
plugin saying *"Synced, but 1 change failed to apply"* next to a part that looks
like an untextured cube. Do not try to ship meshes through Rojo.

**So there are two real routes, and they suit different jobs:**

| Route | Needs | Use it for |
|---|---|---|
| `game:GetObjects(model_id)` | Studio (plugin/`execute_luau`) | **shipping.** Bakes the mesh into the place, so the running game needs no network and no moderation round trip. This is what `_studio_wire.lua` does. |
| `AssetService:CreateMeshPartAsync(mesh_id)` | the INNER mesh id | runtime creation in a live server. Yields. |

The inner `mesh_id` is only discoverable by inserting the model once and reading
`.MeshId` off the result, so **record it** alongside the model id rather than
rediscovering it. In a game project that belongs in a `MeshBank.luau` next to the
`SoundBank`, with a `work/meshes/install.lua` doing the insert - the same shape
as the sfx stage, for the same reason: the ids live on disk, the instances live
in the place.

**And re-check orientation when a mesh replaces a primitive.** A Roblox
`Cylinder`'s flat faces are on its LOCAL X and need a 90 degree roll to read as a
coin; a generated coin mesh is already upright on Z, so the same roll lays it
flat on the floor. Carry the corrective CFrame with the part, not in the caller.

**Uploading was never the fragile part.** The pig, the cow, the coin and the
trophy all uploaded first time. Everything above is about getting an uploaded
asset *into the tree*.

### The two stages that need eyes, and why that is not a human clicking

`sheet` and `orient` both produce ONE image for the WHOLE set. The agent reads
them. Nobody has to click anything, and neither is skippable:

- **`sheet`** is the 2D concept gate. It has already caught a bee that generated
  as three bees and a chicken that generated as a grid of seven.
- **`orient`** answers which end of each body axis is the head. **Geometry
  cannot decide this.** The cross-section heuristic is right on a pig (11.3x)
  and **wrong on a cow** (2.3x), because a cow's rump out-bulks its head. Width
  contradicts too, in the opposite direction: the pig's head region is wider
  than its rump, the cow's is narrower. Two animals, two contradictions.
  `make_paint_spec.py` therefore **refuses** to guess below 5x and `batch.py
  paint` **skips** any asset still marked `UNKNOWN` in `_orientation.json`.

Read the orient sheet like this: a **green sphere marks the MAX end** of the
body axis. Head opposite it means `min`; head on the same side means `max`.

### Speed: what is worth optimising, measured

Timed on a desktop CPU with the pig, 2026-08-26. Optimise what is
actually slow, not what feels slow.

| Step | Cost | Verdict |
|---|---|---|
| `mesh_pipeline` (600k -> 6k + normal bake) | **14.7 s** | the local floor. Cost is welding and decimating 600k faces |
| the same with a **512** bake instead of 1024 | 13.4 s | **not worth it.** Saves 1.3 s and costs texture quality |
| `make_paint_spec` + `paint_texture` | **3.7 s** | painting is nearly free |
| `render_check`, 6 views, **Cycles** | **16.8 s** | was costing 4x the actual work |
| `render_check`, 6 views, **EEVEE** | **6.5 s** | **now the default.** Reads identically for judging placement |
| `render_check`, 6 views, **Workbench** | 3.9 s | fastest, flatter. `--engine WORKBENCH` when you only need placement |

**Two changes came out of this, both real:**

- **EEVEE is the default render engine.** The sheet exists to answer "did the
  colour land in the right place", and EEVEE answers it identically 2.6x faster.
  Cycles is still there with `--engine CYCLES` for a presentable render.
- **`batch.py --jobs N` runs per-asset work in parallel** for `meshes` and
  `paint`. The jobs are genuinely independent. Default is `cores // 3`, because
  Blender is itself multi-threaded and more than that thrashes. Measured on two
  assets: 15.4 s serial, 9.4 s at `--jobs 4`; the gain scales with set size.

**What NOT to touch:**

- **Hi3DGen sampler steps.** That is the quality knob, not a speed knob.
- **Bake resolution.** Measured above: 1.3 s.
- On a real sixteen-asset run the **Kaggle round trip dominates everything
  local** - ~102 GPU-seconds per asset plus kernel boot and dependency install.
  Local Blender work is minutes; the GPU stage is tens of minutes. Push all
  sixteen in ONE kernel run and do the local stages while it is queued.

### The spec generator

`make_paint_spec.py` writes a first-pass paint spec from measured landmarks plus
the concept's palette, so a set of sixteen is not sixteen hand-authored specs.
It reproduced the hand-tuned pig closely enough to be indistinguishable at
gameplay distance.

- **Patterned animals get a patch scatter.** If the palette holds a second
  common colour far from the base in luminance, a deterministic set of patch
  blobs is added. Without it the cow came out **entirely white** - a clean model
  of the wrong animal.
- The scatter is fixed, not random, so a set regenerates identically.
- The generated spec is plain JSON. Move a stamp, change a colour, delete the
  patches - then rerun `paint` with `--force`.

**Always render after painting.** `scripts/render_check.py` gives six views on a
plain ground. The spec generator is a first pass, not an oracle.
