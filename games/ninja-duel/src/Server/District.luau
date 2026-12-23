-- (20/12, DEC-061, KONOHA-002) A district of the village built from the
-- ANIMATEUR's modular kit (Shared/DistrictKit) in place of what the
-- generator put there (Server/Hub). Each piece is made once from its
-- uploaded mesh, its collision from that mesh (what is drawn is what stops a
-- body: no box beside the drawing), and placed by hand; the kit says which
-- pieces are walls to run on and which break in a street duel.
--
-- District.start(f) after the village is built (Server/Hub): the pieces load
-- in the background; a district whose pieces all loaded replaces its area,
-- one that did not keeps the generated houses (and says why).
local District={}
local DistrictKit=require(game:GetService("ReplicatedStorage").NinjaDuel.DistrictKit)

District.templates={} -- [piece name] = MeshPart, or false
District.reasons={}
District.built={}     -- [district id] = its folder

-- What stays in a district's area: the ground under it (Server/Hub's ground,
-- paths, lake bed, the map's edges, the spawn).
District.KEEP={Ground=true,Path=true,LakeBed=true,Edge=true,HubSpawn=true,
	-- (22/12, the KK1 village) a master waits on his perch (Server/Hub): it stays where a district sweeps
	PerchDeck=true,PerchPost=true}

District.deps={
	load=function(id) return game:GetService("InsertService"):LoadAsset(id) end,
	meshPart=function(uri,solid)
		local AssetService=game:GetService("AssetService")
		local options=nil
		pcall(function()
			options={RenderFidelity=Enum.RenderFidelity.Automatic,
				CollisionFidelity=if solid=="mesh" then Enum.CollisionFidelity.PreciseConvexDecomposition else Enum.CollisionFidelity.Box}
		end)
		local ok,part=pcall(function() return AssetService:CreateMeshPartAsync(Content.fromUri(uri),options) end)
		if ok and part then return part end
		return AssetService:CreateMeshPartAsync(uri,options)
	end,
}

-- (21/12) What an imported model may keep: its shapes, its looks, its tree.
-- Anything else (scripts, remotes, sounds, prompts, joints, values) goes.
District.IMPORT={Model=true,Folder=true,Part=true,MeshPart=true,WedgePart=true,CornerWedgePart=true,UnionOperation=true,
	SpecialMesh=true,BlockMesh=true,CylinderMesh=true,Decal=true,Texture=true,SurfaceAppearance=true}
function District.cleaned(model)
	local thrown=0
	local function pass(x)
		for _,c in x:GetChildren() do
			if District.IMPORT[c.ClassName] then pass(c) else c:Destroy();thrown+=1 end
		end
	end
	pass(model)
	return thrown
end
local function marks(part,piece)
	local solid=piece.solid or "mesh"
	part.Anchored=true;part.CanCollide=solid~="none";part.CanQuery=solid~="none";part.CanTouch=false
	if piece.wall then part:SetAttribute("NinjaWall",true) end
	if piece.breakable then part:SetAttribute("WorldBreakable",true);part:SetAttribute("WorldToughness",piece.breakable) end
end
function District.import(name,piece)
	local id=tonumber(string.match(piece.asset,"(%d+)$"))
	local ok,model=pcall(District.deps.load,id)
	if not ok or not model then return nil,"asset "..tostring(id)..": "..tostring(model) end
	District.cleaned(model)
	local parts=0
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") then marks(d,piece);parts+=1 end
	end
	if parts==0 then return nil,"asset "..id..": nothing to see in it" end
	model.Name=name;model:SetAttribute("KitPiece",name);model:SetAttribute("Source",piece.source)
	return model
end
function District.make(name)
	local piece=DistrictKit.piece(name)
	if not DistrictKit.complete(piece) then return nil,"no such piece, or incomplete" end
	if piece.asset then return District.import(name,piece) end
	local ok,part=pcall(District.deps.meshPart,piece.mesh,piece.solid or "mesh")
	if not ok or not part then return nil,"mesh "..tostring(piece.mesh)..": "..tostring(part) end
	part.Name=name;part.Anchored=true
	local solid=piece.solid or "mesh"
	part.CanCollide=solid~="none";part.CanQuery=solid~="none";part.CanTouch=false
	if piece.texture then pcall(function() (part::any).TextureID=piece.texture end) end
	-- (22/12, the KK1 village's second pass) a part in a Roblox material and a colour of its own, no
	-- texture: plaster, wood, clay tiles, cloth (the material's own grain does the detail)
	if piece.material then pcall(function() part.Material=(Enum.Material::any)[piece.material] end) end
	if piece.color then part.Color=piece.color end
	if piece.material=="Neon" or piece.solid=="none" then part.CastShadow=piece.material~="Neon" end
	-- (22/12) a house's wall: a heavy blow breaks a hole through it (Server/WorldReaction.breach)
	if piece.worldMaterial then part:SetAttribute("WorldMaterial",piece.worldMaterial) end
	-- (22/12) an invisible solid: what stops a body where the seen parts do not (a house's box, its roof)
	if piece.invisible then part.Transparency=1;part.CastShadow=false end
	-- (22/12) the village's own wall: not climbed (the way out is the gate), as Server/Hub's was
	if piece.noClimb then part:SetAttribute("NinjaNoClimb",true) end
	-- (22/12) a house's box: its top is a roof the leap aims at (Client/HubLeap)
	if piece.roof then part:SetAttribute("NinjaRoof",true) end
	if piece.wall then part:SetAttribute("NinjaWall",true) end
	if piece.breakable then part:SetAttribute("WorldBreakable",true);part:SetAttribute("WorldToughness",piece.breakable) end
	part:SetAttribute("KitPiece",name)
	return part
end

-- Every piece a district places, once (yields). (23/12, DEV, the playtest: the
-- round village stood only a minute and a half after the player, the former one
-- under his feet until then) Its 370 meshes were asked for one after the
-- other; WORKERS at a time now.
District.WORKERS=16
function District.preload(district)
	local names,asked={},{}
	for _,p in district.placed or {} do
		if District.templates[p.piece]==nil and not asked[p.piece] then asked[p.piece]=true;table.insert(names,p.piece) end
	end
	local nextName,done=0,0
	local function worker()
		while nextName<#names do
			nextName+=1
			local name=names[nextName]
			local ok,part,why=pcall(District.make,name)
			if not ok then part,why=nil,part end
			District.templates[name]=part or false
			if not part then District.reasons[name]=why;warn("[District] "..name..": "..tostring(why)) end
			done+=1
		end
	end
	for _=2,math.min(District.WORKERS,#names) do task.spawn(worker) end
	worker()
	while done<#names do task.wait() end
	local missing,told={},{}
	for _,p in district.placed or {} do
		if not District.templates[p.piece] and not told[p.piece] then told[p.piece]=true;table.insert(missing,p.piece) end
	end
	return #missing==0,missing
end

local function centre(x)
	if x:IsA("BasePart") then return x.CFrame.Position end
	if x:IsA("Model") then
		local ok,cf=pcall(function() return x:GetPivot() end)
		if ok and cf then return cf.Position end
		local p=x.PrimaryPart or x:FindFirstChildWhichIsA("BasePart",true)
		if p then return p.CFrame.Position end
	end
	return nil
end
-- What the generator put in the district's area comes off: the houses
-- (Buildings), the village's walls, fills, roof decks, bridges and props.
-- Returns how many things went.
function District.clear(f,district)
	local gone=0
	local function sweep(holder)
		for _,x in holder:GetChildren() do
			-- (what the game needs there, a bandit's camp, a trigger, says so: NinjaKeep)
			if (District.KEEP[x.Name] and not (district.unkeep and table.find(district.unkeep,x.Name))) or x:GetAttribute("KitPiece") or x:GetAttribute("NinjaKeep") or x:IsA("Folder") then continue end
			-- never a living body (the bandit, a villager, a player)
			if x:IsA("Model") and x:FindFirstChildOfClass("Humanoid") then continue end
			local at=centre(x)
			if at and DistrictKit.inside(district,at.X,at.Z) then x:Destroy();gone+=1 end
		end
	end
	sweep(f)
	-- the houses, and (DEC-062) whatever other folder of the village the zone
	-- names: a kit zone outside the streets (the forest, the great gate, the
	-- Hokage cliff) says what it replaces there (`sweep = {"Forest"}`)
	for _,name in {"Buildings",table.unpack(district.sweep or {})} do
		local folder=f:FindFirstChild(name)
		if folder then sweep(folder) end
	end
	return gone
end

function District.build(f,district)
	local folder=Instance.new("Folder");folder.Name="District_"..district.id
	folder:SetAttribute("District",district.id)
	-- (22/12) a big district (the whole village: thousands of parts) goes in by batches, the server
	-- breathing between them; a small one at once, as before
	local big=#(district.placed or {})>1500
	if big then folder.Parent=f end
	local n=0
	for _,p in district.placed or {} do
		local template=District.templates[p.piece]
		if template then
			local part=template:Clone()
			if p.scale and part:IsA("BasePart") then part.Size=part.Size*p.scale end
			if part:IsA("BasePart") then part.CFrame=p.at else part:PivotTo(p.at) end
			if p.color and part:IsA("BasePart") then part.Color=p.color end
			part.Parent=folder
			n+=1
			if big and n%400==0 then task.wait() end
		end
	end
	if district.ground then pcall(district.ground.write) end
	-- (22/12) the village's edge where the district has its own (the round wall): tall unseen walls on
	-- its circle, open at its gates; the old village's square edge (Edge, swept by `unkeep`) cut it in two
	if district.edgeRing then
		local E=district.edgeRing
		local seg=E.segments or 72
		for k=0,seg-1 do
			local a0,a1=k/seg*360,(k+1)/seg*360
			local open=false
			for _,g in E.gaps or {} do if a1>g[1]-g[2] and a0<g[1]+g[2] then open=true end end
			if not open then
				local am=math.rad((a0+a1)/2)
				local len=2*E.radius*math.sin(math.rad(a1-a0)/2)+1
				local at=E.centre+Vector3.new(-E.radius*math.cos(am),E.height/2,E.radius*math.sin(am))
				local edge=Instance.new("Part");edge.Name="Edge";edge.Anchored=true;edge.CanQuery=false;edge.CanTouch=false
				edge.Transparency=1;edge.CastShadow=false;edge.Size=Vector3.new(2,E.height,len)
				edge.CFrame=CFrame.lookAt(at,Vector3.new(E.centre.X,at.Y,E.centre.Z))*CFrame.Angles(0,math.pi/2,0)
				edge:SetAttribute("NinjaNoClimb",true);edge:SetAttribute("KitPiece","Edge")
				edge.Parent=folder
			end
		end
	end
	folder.Parent=f
	District.built[district.id]=folder
	return folder
end

-- Loads and builds every district François said yes to. Returns the ids built.
function District.apply(f)
	local done={}
	for _,district in DistrictKit.Districts do
		if district.enabled and not District.built[district.id] then
			local t0=os.clock()
			local ok,missing=District.preload(district)
			if ok then
				District.clear(f,district)
				District.build(f,district)
				table.insert(done,district.id)
				print(string.format("[District] %s stands after %.1f s",district.id,os.clock()-t0))
			else
				warn("[District] "..district.id.." keeps the generated village: "..table.concat(missing,", "))
			end
		end
	end
	return done
end

-- (23/12) Whether the village stands (its districts built, or none to build):
-- who and what is placed in it waits for its ground and its houses
-- (Server/Hub.start), instead of being set over the old one.
District.ready=false
function District.start(f)
	if #DistrictKit.Districts==0 then District.ready=true return end
	task.spawn(function() pcall(District.apply,f);District.ready=true end)
end

return District
