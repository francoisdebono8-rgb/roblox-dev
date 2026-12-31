> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 5 and 6. Into Studio, with no upload

**This is the finding that unblocked both stages.** The Open Cloud upload needs
`ROBLOX_API_KEY` and the Studio MCP's `upload_decal` needs that or a
`ROBLOSECURITY` cookie. With **neither set**, there is still a complete path:
`AssetService` builds an `EditableMesh` and an `EditableImage` from raw data in
process and hands back a real `MeshPart`.

```bash
# 1. pack the mesh and texture as binary blobs
"$BLENDER" --background \
  --python scripts/export_for_studio.py -- \
  --mesh work/out/low.glb --color work/out/color.png \
  --outdir work/serve --name pig

# 2. serve them to localhost only
python scripts/serve_assets.py --dir work/serve
```

Then run `references/studio_import.lua` through the MCP's `execute_luau`, in
**edit mode**. Measured on the pig: **0.05s** for 5,378 verts, 5,378 UVs, 5,998
triangles and a 1024x1024 texture.

**Three things that were unknown and are now measured:**

- **`HttpService:GetAsync` works from plugin context with
  `HttpService.HttpEnabled = false`.** That setting governs game scripts, not
  plugins. This is what makes the whole route possible.
- **`GetAsync` is byte-exact on a binary body.** A 251,532-byte blob arrived
  intact, so `buffer.fromstring(body)` reads it directly: no base64, no JSON,
  and no giant literal pasted into a script.
- **`CreateMeshPartAsync` is permitted from plugin context in edit mode.** That
  had been an open question here for weeks. It is not.

**THE LIMIT, and it is real.** `MeshContent` and `TextureContent` both come back
as `Enum.ContentSourceType.Object` with a **nil `Uri`**. They are session-local
objects, not asset URIs, so **they will not survive saving or publishing the
place.** This route is for building, iterating and looking at the thing in
engine. Making an asset permanent still needs an upload, or Studio's own
right-click **Save to Roblox** on the resulting MeshPart.

**Two traps, both of which produce a confidently wrong model:**

- **Do not flip the winding when converting axes.** Blender Z-up to Roblox Y-up
  is `(x, y, z) -> (x, z, -y)`, whose determinant is **+1**, so it is a rotation
  and preserves winding. Flipping it "because an axis was negated" renders every
  face backwards: the model looks **hollow and see-through with dark patches**,
  which reads as a texture alpha bug and is not one.
- **Do not flip the texture rows.** Blender's row 0 is the bottom of the image
  and Roblox's buffer row 0 is the top, **but Roblox's UV v also runs from the
  top while Blender's runs from the bottom**. The two conventions cancel, so the
  array is written as-is. Flipping it sends UV islands into the atlas gutter and
  the model comes back **covered in black blotches**. That one cost two wrong
  diagnoses first: texture resolution, then the UV dedupe. Both were fine.

**Diagnosing this class of bug:** the same mesh and the same texture render
correctly in Blender, so when Studio disagrees, the export is wrong, not the
asset. `paint_texture.py`'s `uv_coverage` matching stage 4's `report.json` is the
cheap proof that the UVs themselves are sound.
