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

-- (23/12) François's village v2: his models, loaded once (yields). His nine
-- models are asked for side by side, as the pieces below.
District.v2models={}
function District.preloadV2(district)
	local loaded,missing={},{}
	local groups={}
	for group in district.v2.models do table.insert(groups,group) end
	table.sort(groups)
	local nextGroup,done=0,0
	local function worker()
		while nextGroup<#groups do
			nextGroup+=1
			local group=groups[nextGroup]
			local id=district.v2.models[group]
			local ok,model=pcall(District.deps.load,id)
			if ok and model then District.cleaned(model);loaded[group]=model
			else table.insert(missing,"v2 "..group.." ("..tostring(id).."): "..tostring(model)) end
			done+=1
		end
	end
	for _=2,#groups do task.spawn(worker) end
	-- (this one too: where task.spawn runs nothing, headless, it does them all)
	worker()
	while done<#groups do task.wait() end
	District.v2models[district.id]=loaded
	return #missing==0,missing
end

-- Every piece a district places, once (yields). (23/12, DEV, the playtest: the
-- round village stood only a minute and a half after the player, the former one
-- under his feet until then) Its 370 meshes were asked for one after the
-- other; WORKERS at a time now.
District.WORKERS=16
function District.preload(district)
	if district.v2 then
		local ok,missing=District.preloadV2(district)
		if not ok then return false,missing end
	end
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
	local big=#(district.placed or {})>1500 or district.v2~=nil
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
	if district.v2 then District.buildV2(folder,district) end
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

-- (23/12) How a part of François's village behaves, by its material (the name's "__<material>") and
-- its group: what a body stands on and climbs is solid, the rest is only seen. His houses climb and
-- break on a box of their walls (as the KK1 houses did: the body climbs a straight face, the breach
-- cuts it), their roofs are their own meshes to run over; his places and his cliff are their meshes.
local V2ROOF={"tuile","tole","toit_planches"}
local V2WALL={"enduit","bois","brique","roche","dallage"}
local function starts(s,list) for _,p in list do if string.sub(s,1,#p)==p then return true end end return false end
function District.dressV2(part,group,V,surfaces)
	local mat=string.match(part.Name,"__([%w_]+)") or ""
	local m=V.materials[mat]
	part.Anchored=true;part.CanTouch=false
	if m then
		local sa=m.tex and surfaces and surfaces:FindFirstChild(mat)
		if sa then sa:Clone().Parent=part
		else part.Color=Color3.fromRGB(m.rgb[1],m.rgb[2],m.rgb[3]) end
		part.Material=if mat=="uni_eau" then Enum.Material.Glass else Enum.Material.SmoothPlastic
		if mat=="uni_eau" then part.Transparency=.15 end
		if mat=="uni_lanterne" then part.Material=Enum.Material.Neon;part.CastShadow=false end
	end
	local house=string.sub(group,1,7)=="maisons" or string.find(part.Name,"^T_maison")~=nil
	local roof=starts(mat,V2ROOF)
	local solid=false
	if group=="mur" then solid=true;part:SetAttribute("NinjaNoClimb",true)
	elseif group=="sol" then solid=false
	elseif house then solid=roof
	elseif group=="templates" then solid=starts(mat,{"bois","feuillage"})
		if starts(mat,{"bois"}) then part:SetAttribute("NinjaWall",true) end
	elseif group=="rues" then solid=starts(mat,{"bois"})
	else solid=roof or starts(mat,V2WALL)
		if solid and not roof then part:SetAttribute("NinjaWall",true) end
	end
	if roof and solid then part:SetAttribute("NinjaRoof",true) end
	part.CanCollide=solid;part.CanQuery=solid
end
-- (23/12, DEV) His ground, his streets and his bridges are drawn sheets a body goes through: the soles
-- stood on the bare floor under them, up to .9 stud down. The unseen floors at their own heights
-- (Shared/RoundVillage.Floors, {x, z, width, depth, turn, top, round}).
function District.floors(folder,list)
	local holder=Instance.new("Folder");holder.Name="floors";holder.Parent=folder
	for i,f in list or {} do
		local p=Instance.new("Part");p.Name="VillageFloor";p.Anchored=true;p.CanTouch=false
		p.Transparency=1;p.CastShadow=false
		p.Material=if f[6]>.5 then Enum.Material.Cobblestone else Enum.Material.Ground
		if f.round then
			p.Shape=Enum.PartType.Cylinder
			p.Size=Vector3.new(1,f[3],f[4])
			p.CFrame=CFrame.new(f[1],f[6]-.5,f[2])*CFrame.Angles(0,0,math.pi/2)
		else
			p.Size=Vector3.new(f[3],1,f[4])
			p.CFrame=CFrame.new(f[1],f[6]-.5,f[2])*CFrame.Angles(0,-math.rad(f[5]),0)
		end
		p:SetAttribute("KitPiece","VillageFloor")
		p.Parent=holder
	end
	return holder
end
function District.buildV2(folder,district)
	local V,at=district.v2,district.v2at
	local surfaces=game:GetService("ReplicatedStorage").NinjaDuel:FindFirstChild("KonohaV2Surfaces")
	local root=Instance.new("Folder");root.Name="KonohaV2";root.Parent=folder
	local n=0
	local function put(part,parent)
		part.Parent=parent
		n+=1
		if n%300==0 then task.wait() end
	end
	-- (the importer reads his file as (-x, z, y): half a turn makes it (x, z, -y), the axes the house
	-- boxes and placements are written in; seen in ND-A56, the cliff stood at the gate)
	local FLIP=CFrame.Angles(0,math.pi,0)
	-- (ND-A56: five masters, a perch and the bandit's thugs stood inside his houses) a house that stands
	-- on a place the game needs (a master, a perch, the spawn) gives way; the DEV places them in his
	-- village afterwards (INBOX-ANIM-KONOHA-V2-20261223)
	-- (23/12, DEV) they are placed in it now (Shared/RoundVillage): none gives way unless someone stands
	-- INSIDE a house; on its roof is not in it
	local need={}
	local hub=folder.Parent
	if hub then
		for _,x in hub:GetDescendants() do
			if x:IsA("BasePart") and (x.Name=="HubSpawn" or x.Name=="PerchDeck" or x.Name=="PerchPost" or (x.Name=="HumanoidRootPart" and x.Parent and x.Parent.Parent and x.Parent.Parent.Name=="Masters")) then
				table.insert(need,x.Position)
			end
		end
	end
	local gone,goneBoxes={},{}
	for _,h in V.houses do
		local cf=at*CFrame.new(h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9],h[10],h[11],h[12])
		for _,p in need do
			local l=cf:PointToObjectSpace(p)
			if math.abs(l.X)<h[13]/2+3 and math.abs(l.Z)<h[15]/2+3 and l.Y<h[14]/2-1 then
				gone[h[16] or ""]=true;table.insert(goneBoxes,{cf=cf,size=Vector3.new(h[13],h[14],h[15])});break
			end
		end
	end
	local function inGone(pos)
		for _,b in goneBoxes do
			local l=b.cf:PointToObjectSpace(pos)
			if math.abs(l.X)<b.size.X/2 and math.abs(l.Z)<b.size.Z/2 then return true end
		end
		return false
	end
	local templates={}
	for group,model in District.v2models[district.id] or {} do
		local holder=Instance.new("Folder");holder.Name=group;holder.Parent=root
		for _,d in model:GetDescendants() do
			if d:IsA("MeshPart") then
				District.dressV2(d,group,V,surfaces)
				if group=="templates" then
					templates[d.Name]=d
				elseif gone[string.match(d.Name,"^(.-)__") or ""] then
					d:Destroy()
				else
					d.CFrame=at*FLIP*d.CFrame
					put(d,holder)
				end
			end
		end
	end
	-- the shared meshes where his file puts them (his trees, two house types, the poles, the lanterns)
	local shared=Instance.new("Folder");shared.Name="shared";shared.Parent=root
	for _,p in V.placements do
		local where=at*CFrame.new(p[2],p[3],p[4],p[5],p[6],p[7],p[8],p[9],p[10],p[11],p[12],p[13])
		local s=p[14] or 1
		if string.sub(p[1],1,6)=="maison" and inGone(where.Position) then continue end
		for _,name in V.templates[p[1]] or {} do
			local t=templates[name]
			if t then
				local c=t:Clone()
				if s~=1 then c.Size=c.Size*s end
				local local_=FLIP*t.CFrame
				c.CFrame=where*CFrame.new(local_.Position*s)*local_.Rotation
				put(c,shared)
			end
		end
	end
	-- each house's box: its walls (to its eaves), unseen; a wall to climb and to break, a roof to land on
	local boxes=Instance.new("Folder");boxes.Name="houses";boxes.Parent=root
	for i,h in V.houses do
		if gone[h[16] or ""] then continue end
		local b=Instance.new("Part");b.Name="HouseBox";b.Anchored=true;b.CanTouch=false
		b.Transparency=1;b.CastShadow=false
		-- (23/12, DEV) up to the slab of his flat roofs, seen .3 over the walls: the soles sank in it
		b.Size=Vector3.new(h[13],h[14]+.6,h[15])
		b.CFrame=at*CFrame.new(h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9],h[10],h[11],h[12])
		b:SetAttribute("NinjaWall",true);b:SetAttribute("NinjaRoof",true);b:SetAttribute("WorldMaterial","house")
		b:SetAttribute("KitPiece","HouseBox")
		put(b,boxes)
	end
	District.floors(folder,require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage).Floors)
	local g=0 for _ in gone do g+=1 end
	root:SetAttribute("HousesGivenWay",g)
	root:SetAttribute("Parts",n)
	return root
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
