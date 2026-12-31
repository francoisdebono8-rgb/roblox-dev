> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 4. Blender: decimate, unwrap, bake

One command, runs headless, no live connection:

```bash
"$BLENDER" --background \
  --python scripts/mesh_pipeline.py -- \
  --input work/high.glb --outdir work/out --target-tris 9000 --texture-size 1024 \
  --decimate-mode collapse --target-studs 4.0
```

It writes `low.glb`, `normal.png` and `report.json` with the real triangle counts.

- **`--decimate-mode` matters.** `collapse` for organic shapes, `planar` for hard
  surface. On a gun or a crate, `collapse` rounds off exactly the edges that should
  stay crisp.
- **The UV unwrap is the weak link**, not the decimation, and the dial is
  `--uv-margin`. It is charged **per island** and a generated mesh has many, so a
  margin that looks small eats the texture. Measured on the test shape at 1024px:
  margin 0.02 used **29%** of the UV square, 0.003 used **49%**, 0.001 used 51%.
  Default is 0.003. Raise it only if islands visibly bleed into each other; lower
  it and you gain almost nothing. `report.json` carries `uv_coverage`, and under
  0.25 means the padding is the problem, not the decimation.
- **The cage matters.** Too small and the bake misses geometry (black patches), too
  large and it picks up the wrong surface (smeared detail). `--cage-extrusion`
  auto-scales from the model size; only override it if the bake is visibly wrong.
