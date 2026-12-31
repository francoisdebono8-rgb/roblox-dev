> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 4b. Colour. Paint it, do not project it

Hi3DGen returns no colour, so colour has to come from somewhere. There are two
routes here and **the painter is the default**.

#### The painter (default)

```bash
# once per mesh: which way does it face in object space
"$BLENDER" --background \
  --python scripts/axes_probe.py -- --mesh work/out/low.glb --out axes.png

# read landmarks and the concept's real palette
"$BLENDER" --background \
  --python scripts/paint_texture.py -- --mesh work/out/low.glb \
  --concept work/concept.png --describe

# paint
"$BLENDER" --background \
  --python scripts/paint_texture.py -- --mesh work/out/low.glb \
  --spec work/pig.paint.json --outdir work/out
```

Every texel of the mesh's own UV layout is rasterised back to the 3D point it
belongs to, normalised into the bounding box, and coloured by a short stack of
stamps. **There is no camera anywhere in it**, so there is nothing to align,
nothing to smear, and no mirror-pair view to choose. Working example in
`references/example-pig.paint.json`.

- **`--describe` first, always.** It prints the bounding box, a ten-slice Y
  profile with the z and x extent of each slice, the nose-most vertex, the
  footprint of the lowest 5% of Z, and a six-colour k-means palette of the
  concept. That is enough to place a snout, eyes, ears and hooves without
  guessing, and it takes seconds.
- **`axes_probe.py` before that**, once per mesh. Three markers at known
  normalised positions, four views. It answers "which end is the head" from a
  picture rather than from a guess. On the pig: head at **y=0**, tail at y=1,
  z up, x across.
- **`mirror: "x"`** gives two eyes, two ears and two of anything from one entry.
- **`facing`** restricts a stamp to surfaces pointing a given way, which is how
  eyes stay on the sides of the head instead of wrapping around it.
- **The palette must come from `--describe`, not from looking at the concept.**
  A chroma test is not enough to drop the background: the pig concept's grey
  backdrop carries a pink cast off the subject, so a saturation threshold kept
  85% of it and the palette came back as three greys. The flood-fill mask fixes
  it (subject 29.4% of frame).
- **Colours are pure albedo.** They carry no baked light, so they read flatter
  and darker in a dim preview than the projected maps did, which had the
  concept's highlights baked in. Verified: `#F2A8C4` in, `#F1A6C2` back out of
  the atlas. Do not brighten the palette to compensate for preview lighting;
  brighten the preview.
- `uv_coverage` in the report should match `report.json` from stage 4. On the
  pig both read 0.525, which is the cheap proof that the rasteriser and Blender
  agree about the layout.

**It took three passes on the pig**, each about two minutes: colours too dark
under a dim preview, then the snout too small and the pupils sitting outboard of
the whites, then the brow landing on the ear. That loop is the method, not a
failure of it: paint, render six views, look, adjust three numbers.

#### Projection (`texture_bake.py`, kept, not the default)

Camera-projects the concept onto the mesh. Rebuilt once and it works far better
than it did, but **it still smears** and the failure is structural, not a bug:

- a photograph has to be wrapped around geometry it was never taken of, so
  surfaces edge-on to the projector get colour stretched along the view axis
- only 81% of the pig and 76% of the cow land on the subject at all
- a silhouette cannot tell a view from its mirror, so the last call is always
  yours

Use it when the asset needs the concept's actual markings and a flat palette
would lose them - a specific cow's patches, a decal, a logo. For anything
stylised, paint.
