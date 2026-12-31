> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Read this first: five things that will bite

**0. A GLB imports as a triangle soup, and it poisons everything downstream.**
Measured while building this skill: glTF stores normals per corner, so Blender
splits every vertex on import. The test shape came in at **245,680 vertices and
welded back down to 40,962**. Nothing looks wrong, and then:

- `Decimate/Collapse` cannot collapse across disconnected faces, so it
  under-reduces while reporting success
- `Smart UV Project` gives every triangle its own island, the islands land
  sub-pixel, and the bake rasterises **nothing** - producing a valid, perfectly
  **flat** normal map

Every step exits 0. `mesh_pipeline.py` welds immediately after import (clear
custom split normals, then merge by distance) and the verifier asserts the weld
happened. If you ever write a second importer, do this first. Full account, and
the three wrong diagnoses that came before it, in `references/traps.md`.

**1. Hi3DGen returns geometry ONLY. No colour, no UVs, no texture.** Confirmed by
reading the Space's `app.py`: TRELLIS is called with `formats=["mesh"]` and is fed
the *normal* image, not the colour image. So:

- there is nothing to bake a base colour from, and a base-colour bake produces a
  flat grey PNG that looks like a bug and is not one
- `Smart UV Project` is mandatory, not optional cleanup
- **the colour has to come from somewhere else**: the concept image projected on,
  the `roblox-texture-gen` skill, or Studio's `generate_material`

Advice to "bake base colour too if there is anything to capture" does not apply
here: there is definitively nothing. Plan the colour stage separately.

**2. The ratio is 60:1, and decimation alone cannot do it.** Hi3DGen gives about
600,000 faces. Roblox's hard cap is **20,000 triangles per MeshPart**, enforced at
upload, and the number that actually governs is **under 10,000**, because 20k is a
moderation ceiling and not a performance budget, and most of Roblox is mobile.
Collapsing 600k to 10k destroys exactly the detail that made the model good.
**Bake, do not discard**: decimate to 8-10k, then bake the 600k mesh's detail into
a tangent-space normal map and let lighting carry the geometry.

**3. The upload is `assetType: Model`, never `Mesh`.** The Assets API `Mesh` type
takes Roblox-native content only; `Model` accepts .fbx/.gltf/.glb. Getting it
backwards **presents as a permissions error**, so it burns time looking like an API
key problem. `scripts/upload_asset.py` refuses `Mesh` with that explanation.

**4. 1024 is the texture cap.** `SurfaceAppearance` maps are capped at 1024x1024
and larger source art is downscaled on upload. Bake at 1024. Baking at 2048 and
hoping costs bake time and buys nothing.
