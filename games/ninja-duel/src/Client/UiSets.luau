-- (DESIGN 25/12, audit UI: 2D, « un décor dédié, construit à partir du jeu ») The sets of
-- the pages that have one: the tailor's workshop (Client/Dressing), the scroll room (Client/Dojo),
-- what he strikes there, a shuriken, and the things his hands choose (Client/Things). Modelled in Blender (tools/design/ui_sets/), packed
-- like the game's props (Client/MeshKit), built on this client only, far above the village.
--   UiSets.prepare(names)          builds them (yields; ask in the background, ahead)
--   UiSets.ready(name)             true once every piece of it is built
--   UiSets.stand(name,parent,cf)   its pieces at `cf` (a Folder), or nil
-- A piece with `pic` wears a picture of Client/Ink (the workshop, lit by Blender, on its own meshes).
-- A piece with `tex` wears that surface of the village's own kit (Shared KonohaV2Surfaces): the
-- same wood, the same tiles as the houses under it.
-- Nothing stands in for a set that is not built: no box, no plank of the engine's own.
local MeshKit=require(script.Parent.MeshKit)
local Sets={built={},asked={}}
Sets.QUIET={Deck=true,Gravel=true,Floor=true,Mats=true,Hems=true,Ground=true,Glow=true,Shoji=true,Under=true,Paper=true,Label=true,Sewn=true,Pin=true,RoomL=true,RoomR=true} -- what lies flat throws no shadow
local data
local function dress(part,tex)
	local kit=game:GetService("ReplicatedStorage").NinjaDuel:FindFirstChild("KonohaV2Surfaces")
	local look=kit and kit:FindFirstChild(tex)
	if look then local l=look:Clone();l.Parent=part end
end
function Sets.data()
	if data then return data end
	data={}
	-- (UiSetData1, 2, ...: as many as the exporter wrote; AtelierData: the tailor's workshop,
	-- tools/design/atelier_v5)
	for _,file in {"UiSetData","AtelierData"} do
		for i=1,99 do
			local module=script.Parent:FindFirstChild(file..i)
			if not module then break end
			local ok,list=pcall(function() return require(module) end)
			if ok then for _,pair in list do data[pair[1]]=data[pair[1]] or {};table.insert(data[pair[1]],pair[2]) end end
		end
	end
	return data
end
function Sets.ready(name) return Sets.built[name]~=nil end
function Sets.prepare(names)
	for _,name in names do
		if Sets.built[name] then continue end
		if Sets.asked[name] then
			while Sets.asked[name] and not Sets.built[name] do task.wait(.1) end
			continue
		end
		Sets.asked[name]=true
		local out,whole={},true
		for _,spec in Sets.data()[name] or {} do
			local ok,part=pcall(MeshKit.build,spec)
			if ok and part then
				if spec.tex then pcall(dress,part,spec.tex) end
				if spec.pic then
					local ok2,err=pcall(function() part.TextureContent=require(script.Parent.Ink).picture(spec.pic) end)
					if not ok2 then warn("[UiSets] ",spec.name,err) end
				end
				part.CastShadow=not Sets.QUIET[spec.name]
				table.insert(out,{part=part,o=Vector3.new(spec.o[1],spec.o[2],spec.o[3]),name=spec.name})
			else whole=false;warn("[UiSets] ",name,spec.name,part) end
			task.wait()
		end
		if whole and #out>0 then Sets.built[name]=out else Sets.asked[name]=nil end
	end
end
function Sets.stand(name,parent,cf)
	local list=Sets.built[name]
	if not list then return nil end
	local folder=Instance.new("Folder");folder.Name=name
	for _,e in list do
		local p=e.part:Clone()
		if e.name=="Glow" then p.Material=Enum.Material.Neon end
		p.CFrame=cf*CFrame.new(e.o)
		p.Parent=folder
	end
	folder.Parent=parent
	return folder
end
return Sets
