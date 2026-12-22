-- The packed meshes (tools/blender/nd_raw.py) into .rbxm files Studio's import_rbxm can bring in:
--   lune run tools/envoi/mesh_rbxm.luau IN_DIR OUT_DIR
-- One Folder a file, « NDMesh_<file> »; in it a Folder a piece (attribute « size », the bytes once
-- unpacked) with its text in StringValues 1, 2, 3… Nothing here is a mesh yet: envoi_mesh.luau draws them.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local from, out = process.args[1], process.args[2]
assert(from and out, "IN_DIR OUT_DIR")
if not fs.isDir(out) then
	fs.writeDir(out)
end
for _, name in fs.readDir(from) do
	local stem = string.match(name, "^(%a+%d%d)%.json$")
	if stem then
		local data = serde.decode("json", fs.readFile(from .. "/" .. name))
		local root = roblox.Instance.new("Folder")
		root.Name = "NDMesh_" .. stem
		local n = 0
		for full, row in data do
			local f = roblox.Instance.new("Folder")
			f.Name = full
			f:SetAttribute("size", row[1])
			for i = 2, #row do
				local v = roblox.Instance.new("StringValue")
				v.Name = tostring(i - 1)
				v.Value = row[i]
				v.Parent = f
			end
			f.Parent = root
			n += 1
		end
		fs.writeFile(out .. "/" .. stem .. ".rbxm", roblox.serializeModel({ root }))
		print(stem, n, "pieces")
	end
end
