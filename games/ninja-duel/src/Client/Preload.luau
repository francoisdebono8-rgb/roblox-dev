-- The client's heavy data, loaded in slices behind the curtain (23/12, DEV,
-- F231). A hundred files of authored clips (17 MB of numbers), the meshes' and
-- the outfits' were required in one go by the first module that asked for them.
-- Seen in Studio on a busy machine: past Roblox's limit the script is stopped
-- (« Script timeout: exhausted allowed execution time »), and the game had no
-- interface, no village, nothing, before any curtain; a weak computer or a
-- phone gets the same. Here each file is required on its own and the frame is
-- given back every SLICE seconds; the indexes that merge them (AuthoredClips,
-- AuthoredJutsu, MeshData, HubMeshData, OutfitMeshes) then find them loaded.
-- A clip's rows are packed on the way (a buffer of f32 in place of a table of
-- numbers: a quarter of the memory); Client/AuthoredMotion reads both.
local Preload={}
Preload.SLICE=.014 -- s of work before a frame is given back
-- The split files, in the order of their indexes: `name`1, `name`2…
Preload.GROUPS={
	{name="AuthoredClips",clips=true},
	{name="AuthoredJutsu",clips=true},
	{name="MeshData"},
	{name="HubMeshData"},
	{name="BossMeshData"},
	{name="UiSetData"}, -- (DESIGN 25/12) the sets and the things of the pages (Client/UiSets)
	{name="AtelierData"}, -- (DESIGN 26/12) the tailor's workshop, from Blender
	{name="InkArt"}, -- (DESIGN 26/12) the drawings of the menu and the village's HUD (Client/Ink)
	{name="ClothData"}, -- (DESIGN 26/12) the six tops sewn for it (Client/Cloth)
	{name="OutfitMeshData",shared=true},
}
-- A joint's rows (numbers) in a buffer.
function Preload.pack(rows)
	local n=#rows
	local b=buffer.create(n*4)
	for i=1,n do buffer.writef32(b,(i-1)*4,rows[i]) end
	return b
end
-- Every clip of a file, packed in place (the indexes share these tables).
function Preload.packClips(part)
	if type(part)~="table" then return 0 end
	local n=0
	for _,clip in part do
		local joints=type(clip)=="table" and clip.joints
		if type(joints)=="table" then
			for joint,rows in joints do
				if type(rows)=="table" then joints[joint]=Preload.pack(rows);n+=1 end
			end
		end
	end
	return n
end
-- The files to load: {module, clips}. `client`, `shared`: their folders.
function Preload.list(client,shared)
	local out={}
	for _,group in Preload.GROUPS do
		local folder=if group.shared then shared else client
		local i=1
		while folder do
			local module=folder:FindFirstChild(group.name..i)
			if not module then break end
			table.insert(out,{module=module,clips=group.clips==true})
			i+=1
		end
	end
	return out
end
-- Loads them all; `options`: breathe (task.wait), clock, load (require),
-- progress(0..1). A file that fails is said and left to its index.
function Preload.run(client,shared,options)
	options=options or {}
	local breathe=options.breathe or task.wait
	local clock=options.clock or os.clock
	local load=options.load or require
	local list=Preload.list(client,shared)
	local since=clock()
	local failed=0
	for i,entry in list do
		local ok,part=pcall(load,entry.module)
		if not ok then failed+=1;warn("[NinjaDuel] Preload: "..tostring(entry.module)..": "..tostring(part))
		elseif entry.clips then Preload.packClips(part) end
		if clock()-since>Preload.SLICE then
			if options.progress then options.progress(i/#list) end
			breathe();since=clock()
		end
	end
	if options.progress then options.progress(1) end
	return #list-failed,failed
end
return Preload
