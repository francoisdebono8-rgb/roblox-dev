> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## First decide the shape class. This pipeline is for ORGANIC

Route by what the object **is**, before touching a single stage.

| Object | Route |
|---|---|
| animals, creatures, plants, cloth, anything whose silhouette you would call *grown* | **this pipeline** |
| guns, crates, lockers, vehicles, machinery, buildings, furniture, anything with flat faces and hard edges | **Kiln** (code-authored GLB), see `references/kiln-route.md`. Not this pipeline. |

The fork is structural, not a preference:

- **The 60:1 reduction only pays for itself on organic shapes.** Hi3DGen gives
  600k faces of detail and stage 4 throws almost all of it away, which is correct
  on a cow because it comes back as a normal map. On a gun there was no organic
  detail to bake in the first place, so you pay the GPU, the decimation and the
  UV unwrap and receive a rounded-off version of a shape that code could have
  drawn crisp, cheap and already inside budget.
- **Decimation actively fights hard surface.** `--decimate-mode collapse` rounds
  off exactly the edges a gun needs to keep. `planar` mitigates it. Neither fixes
  having generated the shape the wrong way.
- **Colour is broken here and is not broken there.** Stage 4b produces unusable
  maps (see above). Parametric geometry carries colour per part in its material
  names, so it arrives correct.
- **Hard surface is where variants live.** Skins, attachments, compact vs long
  barrel. Parametric geometry regenerates a variant in one turn; this pipeline
  reruns the full ~102-GPU-second chain per variant.

**Where this pipeline wins and nothing else does:** organic shapes, turning an
existing reference image into a mesh, and volume. Sixteen assets headless is
about 27 minutes of GPU. Nobody hand-downloads sixteen GLBs.
