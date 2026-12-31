-- (20/12, DEC-061, KONOHA-002) A district of the village built from the
-- ANIMATEUR's modular kit (Shared/DistrictKit) in place of what the
-- generator put there (Server/Hub). Each piece is made once from its
-- uploaded mesh, its collision from that mesh (what is drawn is what stops a
-- body: no box beside the drawing), and placed by hand; the kit says which
-- pieces are walls to run on and which break in a street duel.
--
-- District.start(f) after the village is built (Server/Hub): the pieces load
-- in the background; a district whose pieces all loaded replaces its area,
-- one that did not is not built by halves (it says why, and asks again).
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
-- (26/12) Those that came are kept: a new try asks only for the ones that did not.
District.v2models={}
function District.preloadV2(district)
	local loaded,missing=District.v2models[district.id] or {},{}
	local groups={}
	for group in district.v2.models do if not loaded[group] then table.insert(groups,group) end end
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

-- The unseen walls of a village: its circle, open at its gates (`gaps`: {degrees, half width}, by whole
-- segments), and the straight ones that join a gate to what lies outside (`wings`: {from, to} on the floor).
function District.edges(folder,E)
	local function wall(a,b)
		local at=(a+b)/2+Vector3.new(0,E.height/2,0)
		local edge=Instance.new("Part");edge.Name="Edge";edge.Anchored=true;edge.CanQuery=false;edge.CanTouch=false
		edge.Transparency=1;edge.CastShadow=false;edge.Size=Vector3.new(2,E.height,(b-a).Magnitude+1)
		edge.CFrame=CFrame.lookAt(at,at+(b-a))
		edge:SetAttribute("NinjaNoClimb",true);edge:SetAttribute("KitPiece","Edge")
		edge.Parent=folder
	end
	local seg=E.segments or 72
	local function on(k) local a=math.rad(k/seg*360);return E.centre+Vector3.new(-E.radius*math.cos(a),0,E.radius*math.sin(a)) end
	for k=0,seg-1 do
		local a0,a1=k/seg*360,(k+1)/seg*360
		local open=false
		for _,g in E.gaps or {} do if a1>g[1]-g[2] and a0<g[1]+g[2] then open=true end end
		if not open then wall(on(k),on(k+1)) end
	end
	for _,w in E.wings or {} do wall(w[1],w[2]) end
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
	if district.edgeRing then District.edges(folder,district.edgeRing) end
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
	if mat=="uni_eau" then part.Transparency=1;part.CanCollide=false;part.CanQuery=false;return end
	-- (25/12, the quarters' review: the street cables threw long black lines down his avenues) no shadow
	if group=="rues" then part.CastShadow=false end
	-- (31/12, DEV, the OUTILLEUR's line 33: shadows are two triangles in three of a street duel) nor from what can throw none one
	-- would see: a pane lies flat on the wall that throws its own (443 of them), the ground is the ground
	if mat=="uni_vitre" or group=="sol" then part.CastShadow=false end
	-- (24/12, « notre patte, animé, cartoon ») konoha_v4.py's ink: a shell round each volume, its faces
	-- turned in; Roblox culls the near ones and only the rim round the silhouette shows. It is a line:
	-- no shadow (it would shade its own building), nothing to stand on or to hit
	if mat=="encre" then part.CastShadow=false;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;return end
	if group=="v3" then
		-- (23/12, 14 h) the wall, the gates and the landmarks of konoha_v3.py: what has body is solid
		local wall=string.sub(part.Name,1,4)=="mur_"
		local roof=starts(mat,V2ROOF)
		local solid=roof or starts(mat,V2WALL) or starts(mat,{"uni_laque","uni_disque","tuile"})
		part.CanCollide=solid;part.CanQuery=solid
		if solid and not roof then part:SetAttribute(wall and "NinjaNoClimb" or "NinjaWall",true) end
		if roof and solid then part:SetAttribute("NinjaRoof",true) end
		return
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
-- (23/12, DEV, seen in Studio) Roblox shrinks a whole imported file until its widest mesh holds in
-- 2048 studs. Two of his nine had one wider (the cliff's grass, 2368; the river and its banks, 2910):
-- his streets, his ground and his bridges stood at 70 % of their size, his places (the council hall,
-- the stadium, the hospital, the gates, the cliff) at 86 %, among houses, trees and a wall at 100 %:
-- the streets under the houses, the gates inside the wall, the shops in one another. One part of each
-- file, its true width in his .blend: what was imported smaller is put back to it, size and place.
District.V2WIDE={lieux={"LIEU_01_falaise__herbe",2367.56},sol={"sol_village__terre_battue",1714.286},mur={"mur_exterieur__tuile_ocre",1728.636}}
District.WIDEST=2048
-- the colour pictures of the two materials drawn that way (assets/KonohaV2Surfaces.rbxmx: a script
-- cannot read a SurfaceAppearance's own)
District.V2SKIN={herbe="rbxassetid://85285589477119",dallage="rbxassetid://138105118359144"}
-- (pure) How many times bigger than imported a file is: `width` its part's in the game, `true_` in his
-- file (1: imported whole, or near enough).
function District.v2scale(width,true_)
	if not (type(width)=="number" and width>1 and true_) then return 1 end
	local k=true_/width
	return if math.abs(k-1)<.002 then 1 else k
end
-- A mesh put back to `k` times its imported size. Wider than a part can be, it is drawn by the same
-- mesh under a part (a mesh's own scale has no such limit); nobody stands on those two.
function District.v2sized(d,k)
	if k==1 then return d end
	local size=d.Size*k
	if math.max(size.X,size.Y,size.Z)<=District.WIDEST then d.Size=size;return d end
	local whole=d.MeshSize
	local p=Instance.new("Part")
	p.Name=d.Name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
	local W=District.WIDEST
	p.Size=Vector3.new(math.min(size.X,W),math.clamp(size.Y,.05,W),math.min(size.Z,W))
	p.Color=d.Color;p.Material=d.Material;p.Transparency=d.Transparency
	local m=Instance.new("SpecialMesh");m.MeshType=Enum.MeshType.FileMesh;m.MeshId=d.MeshId
	m.Scale=Vector3.new(size.X/whole.X,if whole.Y>.001 then size.Y/whole.Y else 1,size.Z/whole.Z)
	-- (a mesh under a part wears no SurfaceAppearance: its colour picture alone)
	local skin=District.V2SKIN[string.match(d.Name,"__([%w_]+)") or ""]
	if skin then m.TextureId=skin end
	m.Parent=p
	p.CFrame=d.CFrame
	d:Destroy()
	return p
end
-- (23/12, DEV, seen in Studio) An imported mesh is solid by a rough shape: the stadium's round wall
-- closed in on its sand (37 studs free in the middle instead of 54), the estates' walls had no way
-- in. What is drawn is what stops a body, as the kit's own pieces: his places' and his wall's solid
-- parts take their exact shape, one after the other, once the village stands (a third of a second
-- each; the stadium first). Returns how many took it.
-- (23/12, 16 h) And the pieces of konoha_v3.py: its gate would be a closed block, a bridge's two
-- rails a wall across it, the hospital's roof three studs too high.
District.V2EXACT={lieux=true,mur=true,v3=true}
District.EXACT_FIRST={"porte_sud","pont_v3","LIEU_12","hopital","LIEU_19","academie","hokage"}
District.EXACT_AT_ONCE=4
function District.exact(list)
	local function rank(d)
		for i,p in District.EXACT_FIRST do if string.sub(d.Name,1,#p)==p then return i end end
		return #District.EXACT_FIRST+1
	end
	table.sort(list,function(a,b)
		local x,y=rank(a),rank(b)
		return if x~=y then x<y else a.Name<b.Name
	end)
	local nextOne,done,took=0,0,0
	local function worker()
		while nextOne<#list do
			nextOne+=1
			local d=list[nextOne]
			local ok,made=pcall(District.deps.meshPart,d.MeshId,"mesh")
			if ok and made and d.Parent then
				local size,cf=d.Size,d.CFrame
				if pcall(function() d:ApplyMesh(made) end) then took+=1 end
				d.Size=size;d.CFrame=cf
			end
			done+=1
		end
	end
	for _=2,math.min(District.EXACT_AT_ONCE,#list) do task.spawn(worker) end
	worker()
	while done<#list do task.wait() end
	return took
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
		-- (one runs on the water: Client/WaterRunFX draws the rings under his feet)
		if f.water then p.Name="WaterSheet";pcall(function() p:AddTag("NinjaWater") end) end
		p.Parent=holder
	end
	return holder
end
-- (23/12, 14 h) his pieces that the landmarks of konoha_v3.py replace (Hokage, academy, hospital, gates,
-- wall, flat bridges)
function District.hiddenV2(name,V)
	for _,p in V.hide or {} do if string.sub(name,1,#p)==p then return true end end
	return false
end
-- (24/12, « on en avait fait une déjà d'arène… celle qu'on avait était plutôt pas mal ») the Chûnin
-- stadium of the village is the duel arena's (Server/ArenaMeshes, tools/blender/arena_assets.py, 29/10):
-- its bowl, its smooth wall to run on, its hall and wings, its trees, at V.arena.scale, where his plan puts
-- the stadium. The meshes are visual (ArenaMeshes.place); the wall you run on is a ring of unseen parts
-- (as World's Boundary), the field is earth. Built when the meshes are ready (they load once).
function District.arenaV4(V,at,root)
	local A=V.arena
	if not A then return end
	local ok,ArenaMeshes=pcall(require,script.Parent.ArenaMeshes)
	if not ok or not ArenaMeshes then return end
	local s=A.scale or 1
	local origin=(at*CFrame.new(A.x,0,-A.y)).Position
	local R,wallH=145*s,40*s
	local folder=Instance.new("Folder");folder.Name="arene";folder.Parent=root
	local floor=Instance.new("Part");floor.Name="Arena floor";floor.Anchored=true;floor.Shape=Enum.PartType.Cylinder
	floor.Size=Vector3.new(1,2*R+4,2*R+4);floor.CFrame=CFrame.new(origin+Vector3.new(0,.15,0))*CFrame.Angles(0,0,math.pi/2)
	floor.Color=Color3.fromRGB(196,170,124);floor.Material=Enum.Material.SmoothPlastic;   -- (ND-A61: Ground read dark brown)
	floor.TopSurface=Enum.SurfaceType.Smooth
	floor:SetAttribute("WorldMaterial","earth");floor.Parent=folder
	local segments=72
	local width=2*math.pi*(R+1)/segments+.3
	for k=0,segments-1 do
		local a=k/segments*math.pi*2
		if k<=1 or k==segments-1 then continue end   -- the gate, south (+Z): the way in on foot
		local dir=Vector3.new(math.sin(a),0,math.cos(a))
		local mid=origin+dir*(R+1+9*s)+Vector3.new(0,wallH/2,0)
		local w=Instance.new("Part");w.Name="Boundary";w.Anchored=true;w.Transparency=1;w.CastShadow=false;w.CanTouch=false
		w.Size=Vector3.new(width,wallH,2+18*s);w.CFrame=CFrame.lookAt(mid,origin+Vector3.new(0,wallH/2,0))
		w:SetAttribute("NinjaWall",true);w.Parent=folder
	end
	local decor=Instance.new("Folder");decor.Name="Decor";decor.Parent=folder
	task.spawn(function()
		ArenaMeshes.preload()
		local t0=os.clock()
		while not ArenaMeshes.ready() and os.clock()-t0<90 do task.wait(.5) end
		if not ArenaMeshes.ready() then root:SetAttribute("Arena","meshes not ready");return end
		local function asset(name,cf,sc) return ArenaMeshes.place(decor,name,cf,(sc or 1)*s) end
		for k=0,7 do
			local slice=CFrame.new(origin)*CFrame.Angles(0,k*math.pi/4,0)
			asset("WallSector",slice);asset("ShellSector",slice)
		end
		local HS=1.35
		local kage=origin+Vector3.new(0,(40+16*HS)*s,-(145-.5+11*HS)*s)
		asset("Hall",CFrame.lookAt(kage,Vector3.new(origin.X,kage.Y,origin.Z)),HS)
		for _,w in {{.34,1},{.7,.8}} do
			for _,sg in {-1,1} do
				local az=math.pi+sg*w[1]
				local p=origin+Vector3.new(math.sin(az)*(145+9)*s,41.2*s,math.cos(az)*(145+9)*s)
				asset("Wing",CFrame.lookAt(p,Vector3.new(origin.X,p.Y,origin.Z)),w[2])
			end
		end
		asset("Gate",CFrame.new(origin+Vector3.new(0,8*s,(145-.4)*s)))
		for k=0,35 do
			local a=k/36*math.pi*2
			asset("Bush",CFrame.new(origin+Vector3.new(math.sin(a),0,math.cos(a))*(R-4))*CFrame.Angles(0,a*7,0),1+(k%3)*.2)
		end
		for _,sp in {{.55,112,.9},{1.6,104,.8},{2.4,110,.85},{3.3,98,.75},{3.9,116,.95},{5.3,106,.85},{6.0,92,.75}} do
			asset("Tree",CFrame.new(origin+Vector3.new(math.sin(sp[1])*sp[2]*s,0,math.cos(sp[1])*sp[2]*s))*CFrame.Angles(0,sp[1]*3,0),sp[3])
		end
		root:SetAttribute("Arena",#decor:GetChildren())
	end)
end

-- his river and ponds as Roblox water (« pas les textures d'eau »): a shallow band over the ground
function District.waterV2(V,at)
	local T=workspace.Terrain
	local function w(x,y) return (at*CFrame.new(x,0,-y)).Position end
	local pts=V.river and V.river.points or {}
	for i=1,#pts-1 do
		local a,b=pts[i],pts[i+1]
		local ra,rb=math.sqrt(a[1]*a[1]+a[2]*a[2]),math.sqrt(b[1]*b[1]+b[2]*b[2])
		if math.min(ra,rb)<860 then
			local pa,pb=w(a[1],a[2]),w(b[1],b[2])
			local mid=(pa+pb)/2
			local len=(pb-pa).Magnitude+V.river.width*.6
			pcall(function() T:FillBlock(CFrame.lookAt(Vector3.new(mid.X,-.8,mid.Z),Vector3.new(pb.X,-.8,pb.Z)),Vector3.new(V.river.width,4,len),Enum.Material.Water) end)
		end
	end
	for _,p in V.ponds or {} do
		local c=w(p[1],p[2])
		pcall(function() T:FillCylinder(CFrame.new(c.X,-.8,c.Z),4,p[3],Enum.Material.Water) end)
	end
	pcall(District.lowerWater,at.Position)
end
-- (23/12, DEV, seen in Studio: the lake stood 3.7 studs over its banks like a block of glass, and a
-- walker swam in it to the waist) Whatever the height asked, Roblox fills whole cells of 4 studs with
-- water. The layer from 0 to 4 keeps only the height meant: the unseen floor's (RoundVillage.WATER),
-- under the soles of who runs on it. 21 ms for the whole village.
function District.lowerWater(centre)
	local T=workspace.Terrain
	local full=require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage).WATER/4
	local x1,z1=math.floor(centre.X/4)*4,math.floor(centre.Z/4)*4
	local lowered=0
	for x0=x1-896,x1+768,128 do
		for z0=z1-896,z1+768,128 do
			local region=Region3.new(Vector3.new(x0,0,z0),Vector3.new(x0+128,4,z0+128))
			local ch=T:ReadVoxelChannels(region,4,{"SolidMaterial","SolidOccupancy","LiquidOccupancy"})
			local liquid,any=ch.LiquidOccupancy,false
			for x=1,#liquid do
				local row=liquid[x][1]
				for z=1,#row do if row[z]>full then row[z]=full;any=true;lowered+=1 end end
			end
			if any then
				T:WriteVoxelChannels(region,4,{SolidMaterial=ch.SolidMaterial,SolidOccupancy=ch.SolidOccupancy,LiquidOccupancy=liquid})
			end
		end
	end
	return lowered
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
	-- (24/12) the houses under konoha_v4.py's bigger places give way too (Shared/KonohaV2.clear)
	for _,h in V.houses do
		if table.find(V.clear or {},h[16]) and not gone[h[16]] then
			gone[h[16]]=true
			table.insert(goneBoxes,{cf=at*CFrame.new(h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9],h[10],h[11],h[12]),size=Vector3.new(h[13],h[14],h[15])})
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
	local exact={}
	for group,model in District.v2models[district.id] or {} do
		local holder=Instance.new("Folder");holder.Name=group;holder.Parent=root
		local k=1
		local wide=District.V2WIDE[group]
		local measure=wide and model:FindFirstChild(wide[1],true)
		if measure then k=District.v2scale(math.max(measure.Size.X,measure.Size.Y,measure.Size.Z),wide[2])
		-- (23/12, the ANIMATEUR measured the same shrinking: Shared/KonohaV2.importScale; once only,
		-- measured in the model itself where it can be: a file imported whole tomorrow stays as it is)
		elseif V.importScale and V.importScale[group] then k=V.importScale[group] end
		root:SetAttribute("Scale_"..group,k)
		for _,d in model:GetDescendants() do
			if d:IsA("MeshPart") then
				District.dressV2(d,group,V,surfaces)
				if group=="templates" then
					templates[d.Name]=d
				elseif gone[string.match(d.Name,"^(.-)__") or ""] or (group~="v3" and District.hiddenV2(d.Name,V)) or (group=="v3" and table.find(V.hideV3 or {},d.Name)) then
					d:Destroy()
				else
					local cf=d.CFrame
					d=District.v2sized(d,k)
					d.CFrame=at*FLIP*CFrame.new(cf.Position*k)*cf.Rotation
					put(d,holder)
					if District.V2EXACT[group] and d.CanCollide and d:IsA("MeshPart") then table.insert(exact,d) end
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
	District.waterV2(V,at)
	District.arenaV4(V,at,root)
	local g=0 for _ in gone do g+=1 end
	root:SetAttribute("HousesGivenWay",g)
	task.spawn(function() root:SetAttribute("Exact",District.exact(exact)) end)
	root:SetAttribute("Parts",n)
	return root
end

-- (26/12) The village before his no longer stands under his (Server/Hub.buildRound): while his models are
-- on their way, or when Roblox does not give one, who is there stands on the village's own unseen floors,
-- inside its edge; both go when it stands.
function District.hold(f,district)
	local name="Waiting_"..district.id
	if not district.v2 or f:FindFirstChild(name) then return end
	local folder=Instance.new("Folder");folder.Name=name
	District.floors(folder,require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage).Floors)
	if district.edgeRing then District.edges(folder,district.edgeRing) end
	folder.Parent=f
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
				local whole,err=pcall(District.build,f,district)
				local waiting=f:FindFirstChild("Waiting_"..district.id)
				if waiting then waiting:Destroy() end
				if whole then
					table.insert(done,district.id)
					print(string.format("[District] %s stands after %.1f s",district.id,os.clock()-t0))
				else
					-- (what is up stays; building it twice would lay one over the other)
					District.built[district.id]=f:FindFirstChild("District_"..district.id) or f
					warn("[District] "..district.id.." stands in part: "..tostring(err))
				end
			else
				District.hold(f,district)
				-- (a piece that failed is asked for again too)
				for name,template in District.templates do if template==false then District.templates[name]=nil end end
				warn("[District] "..district.id.." does not stand yet: "..table.concat(missing,", "))
			end
		end
	end
	return done
end
-- What is left to build (pure).
function District.left()
	local n=0
	for _,d in DistrictKit.Districts do if d.enabled and not District.built[d.id] then n+=1 end end
	return n
end

-- (23/12) Whether the village stands (its districts built, or none to build):
-- who and what is placed in it waits for its ground and its houses
-- (Server/Hub.start), instead of being set over the old one.
District.ready=false
-- (26/12) One of nine models refused once by Roblox left a whole server without his village, for its whole
-- life. It is asked for again, AGAIN s after each refusal (the last pause for ever); `settle` then sets
-- everyone on his ground. The hub's attribute NinjaStands tells the screens (Client/Curtain).
District.AGAIN={3,6,12,25,60}
function District.start(f,settle)
	local function stands() District.ready=true;f:SetAttribute("NinjaStands",true) end
	if #DistrictKit.Districts==0 then stands() return end
	task.spawn(function()
		local ok,err=pcall(District.apply,f)
		if not ok then warn("[District] "..tostring(err)) end
		if District.left()==0 then stands() return end
		-- (nobody waits for a refusal: they are placed on its floors, set right once it stands)
		District.ready=true
		local try=0
		while District.left()>0 and f.Parent do
			try+=1
			task.wait(District.AGAIN[math.min(try,#District.AGAIN)])
			pcall(District.apply,f)
		end
		if District.left()==0 then
			stands()
			if settle then pcall(settle) end
		end
	end)
end

return District
