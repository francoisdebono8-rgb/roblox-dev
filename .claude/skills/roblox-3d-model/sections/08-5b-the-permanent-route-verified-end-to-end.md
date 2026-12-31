> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 5b. The permanent route, verified end to end

Run once when an asset is worth keeping. **Everything here is free**: the Open
Cloud key costs nothing, and Model and Image uploads cost no Robux.

```bash
python scripts/upload_asset.py --file work/out/low.glb   --name Pig_Mesh --asset-type Model
python scripts/upload_asset.py --file work/out/color.png --name Pig_Tex  --asset-type Image
```

Both returned `moderationState: Approved` immediately on a first run.

**THE TRAP THAT COSTS THE MOST TIME HERE: upload the texture as `Image`, NOT
`Decal`.** Both succeed. Both come back Approved. Only one works. A Decal asset
**wraps** an image and has a **different id** from the image inside it, so
assigning a Decal id to `MeshPart.TextureID` **silently does nothing** and the
model renders grey. There is no error anywhere. Measured: the Decal id
left the pig grey; the Image id, from the same PNG,
textured it correctly.

**A .glb uploads as a `Model`, which means there is no bare mesh id to assign.**
The Model wraps a MeshPart. To get a permanent `MeshId` you insert the Model
once and take the MeshPart out of it:

```lua
local m = game:GetObjects("rbxassetid://MODEL_ID")[1]
local p = m:IsA("MeshPart") and m or m:FindFirstChildWhichIsA("MeshPart", true)
p.Parent = workspace
p.TextureID = "rbxassetid://IMAGE_ID"
if m ~= p then m:Destroy() end
```

After this the part carries a real `MeshId` and a real `TextureID`, and survives
saving and publishing.

**IF THE MCP BRIDGE IS WEDGED, USE STUDIO'S COMMAND BAR.** It needs no plugin
and no bridge, and it takes the same Luau. Two things about it:

- **Ctrl+Enter runs it. Plain Enter inserts a newline.**
- Anything touching `CurrentCamera` raises a **"Dangerous Command Detected"**
  dialog that must be cleared before the command runs. Avoid camera calls in an
  automated path, or expect to clear the prompt.
