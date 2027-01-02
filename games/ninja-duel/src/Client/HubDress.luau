-- Konoha dressed in its Blender models (14/11, user: « les models 3d peuvent
-- être faits par l'animateur »; docs/systems/HUB_DRESS.md). Server/Hub builds
-- the village from parts and tags each building or prop as a unit: a Model
-- with the name of its modelled mesh (Dress) and where it goes (DressAt, a
-- CFrame; DressScale; DressLength for a wall, repeated in segments of 10).
-- Once Client/MeshKit has built a mesh, this puts it in place on this client
-- and hides the unit's parts: they stay solid (the walk, the rooftops, the
-- stairs) and come back if the mesh is missing. A part tagged Keep (a sign
-- and its text, the hall's floor) stays visible; a unit inside a unit (a
-- house's lantern) is dressed on its own.
-- Presentation only, on each client: nothing here reaches the server.
local HubDress={}

-- Every name of the contract (docs/systems/HUB_DRESS.md): the ANIMATOR's
-- tools/blender/konoha_models.py exports these, Server/Hub tags with them.
HubDress.NAMES={
	-- unique, modelled where they stand (their origin is the village's)
	KonohaGate=true,GateBooth=true,Ichiraku=true,ExamHall=true,TrainingProps=true,MemorialStone=true,
	HyugaCompound=true,UchihaGate=true,UchihaPier=true,NakaShrine=true,Torii=true,HokageCliff=true,FacesTerrace=true,
	-- the cliff's four places: a funny head until the server carves the
	-- creator or a champion there (Server/ChampionCliff turns it DressOff)
	HeadSlot1=true,HeadSlot2=true,HeadSlot3=true,HeadSlot4=true,
	-- repeated, in their own frame
	HouseGable_24x20x2=true,HouseShop_24x20x2=true,HouseShop_24x20x1=true,HouseBack_22x20x2=true,HouseUchiha_26x20x2=true,
	HouseFlat_24x20x2=true,HouseFlat_22x18x3=true,WaterTank=true,TreeA=true,TreeB=true,TreeC=true,
	PaperLantern=true,LampPost=true,StoneLantern=true,Bench=true,Crate=true,Stump=true,FenceSegment=true,
	VillageWall=true,CompoundWall=true,Ladder=true,
	-- (19/12, passe 5) a master's training post (Server/Hub.placePosts)
	TrainingPost=true,
}
-- (21/11, DEC-047) the new Konoha's plan (Shared/KonohaLayout): every
-- building and backdrop of the plan is dressed by the model of its name (the
-- ANIMATEUR's, tools/blender/konoha_houses.py and konoha_models.py).
do
	local Layout=require(game:GetService("ReplicatedStorage").NinjaDuel.KonohaLayout)
	for _,b in Layout.Buildings do HubDress.NAMES[b[1]]=true end
	for _,o in Layout.Outside do HubDress.NAMES[o[1]]=true end
	-- (21/12) and the village of François's plan (Shared/VillagePlan, Server/Village)
	local ok,Village=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.VillageMap) end)
	if ok and type(Village)=="table" and Village.on then
		for model in Village.Plan.Pieces do HubDress.NAMES["V1_"..model]=true end
	end
end
-- A wall's segment is 10 studs long (along its z).
HubDress.SEGMENT=10
-- (15/11) a hidden part -> the mesh copies standing for it: the duel camera
-- fades what it really sees (Client/Camera.fadeHit).
-- (02/01/2027, counted in Studio: every tree laid five times at its place, once a pass) No weak keys here nor for `done` below: Luau drops
-- an instance nobody else names, though it is still in the world, and what was done is done again.
HubDress.copiesOf={}
-- The drawn pieces much wider than their box (a tree's trunk and crown):
-- {copy, box}, for the lenses (Camera.fadeWide).
HubDress.WIDE={Trunk=true,Leaves=true}
-- (27/11, OUTILLEUR, the human robot's capture 16: at the foot of the Hokage
-- faces the lens stayed behind the scaffold's beams and hid the body) The
-- light open frames drawn in front of a unit (the scaffold, its ropes and
-- tools): no ray stops on them (their copies are not queried) and the unit
-- under them is solid, so nothing faded. Each is listed alone (no box): it
-- fades by itself when a lens's line crosses it, the head behind stays.
HubDress.THIN={Scaffold=true,Rope=true,Tools=true}
HubDress.wide={}
-- (27/12) The sheets drying over the hospital's terrace (François's village, Server/District): two lines of them, one on
-- each side of the duel fought there. No ray stops on them; they are seen through when a lens's line crosses them.
HubDress.CLOTHS={"hopital__uni_drap"}
function HubDress.cloths(root,done)
	local n=0
	for _,name in HubDress.CLOTHS do
		local cloth=root:FindFirstChild(name,true)
		if cloth and cloth:IsA("BasePart") and not done[cloth] then
			done[cloth]=true;n+=1
			table.insert(HubDress.wide,{copy=cloth,thin=true})
		end
	end
	return n
end

-- The units under `root` (a unit inside a unit too).
function HubDress.units(root)
	local list={}
	for _,d in root:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Dress") then table.insert(list,d) end
	end
	return list
end

-- The unit's own parts: not a Keep one, not one inside another unit.
function HubDress.parts(unit)
	local list={}
	local function walk(node)
		for _,child in node:GetChildren() do
			if child:IsA("Model") and child:GetAttribute("Dress") then continue end
			if child:IsA("BasePart") and not child:GetAttribute("Keep") then table.insert(list,child) end
			walk(child)
		end
	end
	walk(unit)
	return list
end

-- Where each copy of the mesh goes: a list of {at=CFrame, scale=Vector3}.
-- A wall is cut into whole segments of about 10 that fill its length.
function HubDress.spots(unit,fallback)
	local at=unit:GetAttribute(if fallback then "DressFallbackAt" else "DressAt")
	local scale=unit:GetAttribute(if fallback then "DressFallbackScale" else "DressScale") or Vector3.one
	local length=unit:GetAttribute("DressLength")
	if typeof(at)~="CFrame" then return {} end
	if not length then return {{at=at,scale=scale}} end
	local n=math.max(1,math.round(length/HubDress.SEGMENT))
	local each=length/n
	local list={}
	for i=1,n do
		local z=-length/2+each*(i-.5)
		table.insert(list,{at=at*CFrame.new(0,0,z),scale=Vector3.new(scale.X,scale.Y,scale.Z*each/HubDress.SEGMENT)})
	end
	return list
end

-- Puts the mesh `pieces` (MeshKit.pieces: {part, o}) at every spot of the
-- unit, in `holder`; hides the unit's parts. Returns the copies.
function HubDress.dress(unit,pieces,holder,fallback)
	local made={}
	for _,spot in HubDress.spots(unit,fallback) do
		for _,entry in pieces do
			local p=entry.part:Clone()
			local s=spot.scale
			p.Size=entry.part.Size*s
			p.CFrame=spot.at*CFrame.new(entry.o*s)
			p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
			p.CastShadow=not entry.noShadow
			p.Parent=holder
			table.insert(made,p)
		end
	end
	if #made>0 then
		HubDress.solidify(unit,made)
		-- (27/11, OUTILLEUR passe 3: the duel's lens inside a Plaza tree's
		-- trunk 5 times, the fighters behind it 4 times) a tree's trunk and
		-- crown are drawn two or three times wider than the box under them:
		-- the lenses' rays miss the box and nothing fades. They are listed
		-- with their box (Camera.fadeWide fades the tree when a lens's line
		-- crosses what is drawn).
		local box=HubDress.parts(unit)[1]
		if box and not HubDress.solid(unit) then
			for _,p in made do
				if HubDress.WIDE[p.Name] then table.insert(HubDress.wide,{copy=p,box=box}) end
			end
		end
		for _,p in made do
			if HubDress.THIN[p.Name] then table.insert(HubDress.wide,{copy=p,thin=true}) end
		end
		for _,part in HubDress.parts(unit) do
			part.Transparency=1;HubDress.copiesOf[part]=made
			-- (15/11) a prop broken in a street duel: its model goes, the
			-- broken piece the server left (a stump, a mound) shows; put back
			-- after the duel, the model returns
			if part:GetAttribute("WorldBreakable") then
				pcall(function()
					part:GetAttributeChangedSignal("WorldState"):Connect(function() HubDress.broken(part,made) end)
				end)
			end
		end
	end
	return made
end

-- (23/11, François: « les murs sont intangibles, comme les toits »; seen in
-- Studio: a shop's front 3 to 6 studs out of its box, roofs, tanks and eaves
-- drawn over it) A building is solid where it is drawn: its model's pieces
-- collide and are seen by the rays (the run up a wall finds the front he
-- stands against), and the plain box under them no longer stops him where
-- nothing is drawn. Only for a building or a wall (a unit with a part to run
-- on, NinjaWall): the props keep their pieces (they break in a duel).
-- On this client only: the server's boxes stay for the duels it runs.
-- (19/12) grown with the village (HubMap.Grow), as Server/Hub's
HubDress.WALL_HEIGHT,HubDress.WALL_WIDTH=7,4
do
	local ok,HubMap=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.HubMap) end)
	local grow=if ok and type(HubMap)=="table" and HubMap.Grow then HubMap.Grow else 1
	HubDress.WALL_HEIGHT*=grow;HubDress.WALL_WIDTH*=grow
end
function HubDress.solid(unit)
	for _,part in HubDress.parts(unit) do
		if part:GetAttribute("NinjaWall") and not part:GetAttribute("WorldBreakable") then return part end
	end
	return nil
end
function HubDress.solidify(unit,made)
	-- (23/11) a house with its own solids from the server (Server/Hub, the
	-- ANIMATEUR's Shared/HubSolids): they stop the body; the copies stay light
	if unit:GetAttribute("Solids") then return false end
	local wall=HubDress.solid(unit)
	if not wall then return false end
	local noClimb=wall:GetAttribute("NinjaNoClimb")
	for _,p in made do
		p.CanCollide=true;p.CanQuery=true
		local size=p.Size
		if size.Y>=HubDress.WALL_HEIGHT and math.max(size.X,size.Z)>=HubDress.WALL_WIDTH then
			p:SetAttribute("NinjaWall",true)
			if noClimb then p:SetAttribute("NinjaNoClimb",true) end
		end
	end
	for _,part in HubDress.parts(unit) do part.CanCollide=false end
	return true
end

-- A dressed prop's piece broken (or put back): its model hides (or shows).
function HubDress.broken(part,made)
	local broken=part:GetAttribute("WorldState")=="Broken"
	part.Transparency=if broken then 0 else 1
	for _,copy in made do
		if copy.Parent then
			if broken then
				if copy:GetAttribute("DressTransparency")==nil then copy:SetAttribute("DressTransparency",copy.Transparency) end
				copy.Transparency=1
			else
				copy.Transparency=copy:GetAttribute("DressTransparency") or 0
			end
		end
	end
	return broken
end

-- A unit the server turned DressOff (a cliff place where a face is carved):
-- its mesh copies go, its parts are the server's (hidden there). Turned
-- back on, it is dressed again. Returns true when the unit is dressed now.
function HubDress.sync(unit,kit,holder,done)
	local off=unit:GetAttribute("DressOff")==true
	if off then
		if done[unit] then
			for _,p in done[unit] do p:Destroy() end
			done[unit]=nil
			for _,part in HubDress.parts(unit) do HubDress.copiesOf[part]=nil end
		end
		return false
	end
	if done[unit] then return true end
	local name=unit:GetAttribute("Dress")
	-- (21/11, DEC-047) a house of the new Konoha's plan whose model does not
	-- exist yet wears the old village's house of its kind (DressFallback)
	local fallback=false
	if not kit.has(name) then
		name=unit:GetAttribute("DressFallback")
		if not name or not kit.has(name) then return false end
		fallback=true
	end
	done[unit]=HubDress.dress(unit,kit.pieces(name),holder,fallback)
	return true
end

-- (23/12) The models the village asks for that are not built (names, sorted):
-- what stands there (Dress) and its stand-in (DressFallback).
function HubDress.asked(root,kit)
	local seen,list={},{}
	for _,unit in HubDress.units(root) do
		for _,key in {"Dress","DressFallback"} do
			local name=unit:GetAttribute(key)
			if type(name)=="string" and not seen[name] then
				seen[name]=true
				if not kit.has(name) and kit.Data[name] then table.insert(list,name) end
			end
		end
	end
	table.sort(list)
	return list
end

-- (21/12) A building of the plan's village whose meshes are not there (not
-- published, not loaded): its solids shown, plain, rather than a wall nobody
-- sees. Returns how many units it showed.
function HubDress.bare(root,done)
	local n=0
	for _,unit in HubDress.units(root) do
		if not done[unit] and string.sub(tostring(unit:GetAttribute("Dress")),1,3)=="V1_" then
			local shown=false
			for _,p in unit:GetChildren() do
				if p:IsA("BasePart") and (p.Name=="Walls" or p.Name=="Solid") then p.Transparency=0;shown=true end
			end
			if shown then n+=1 end
		end
	end
	return n
end

-- (22/12, the whole KK1 village, DEC-068) A unit the server takes away for a kit district
-- (Server/District.clear: the hub's own children, its Buildings and the district's sweep
-- folders, by the centre of what stands there) is not dressed here: the client dressed the old
-- village before the server had cleared the circle, and its copies stayed when the units went.
-- Same rule as the server, read from Shared/DistrictKit.
local okKit,DistrictKit=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.DistrictKit) end)
function HubDress.cleared(root,unit,kit)
	kit=kit or (okKit and DistrictKit) or nil
	if not kit then return false end
	for _,district in kit.Districts do
		if not district.enabled then continue end
		local holders={[root]=true}
		for _,name in {"Buildings",table.unpack(district.sweep or {})} do
			local h=root:FindFirstChild(name)
			if h then holders[h]=true end
		end
		local top=unit
		while top.Parent and not holders[top.Parent] do top=top.Parent end
		if not top.Parent or top:GetAttribute("NinjaKeep") or top:GetAttribute("KitPiece") or top:IsA("Folder") then continue end
		local ok,cf=pcall(function() return top:GetPivot() end)
		if ok and cf and kit.inside(district,cf.Position.X,cf.Position.Z) then return true end
	end
	return false
end

-- Dresses every unit of the village whose mesh is ready. `kit`: MeshKit (or
-- a stand-in with has/pieces). Returns how many units were dressed now.
-- `watch(unit)` (optional): called once per unit, to follow its DressOff.
function HubDress.apply(root,kit,holder,done,watch)
	done=done or {}
	local count=0
	for _,unit in HubDress.units(root) do
		if watch then watch(unit) end
		if done[unit] then continue end
		if HubDress.cleared(root,unit) then continue end
		if HubDress.sync(unit,kit,holder,done) then count+=1 end
	end
	return count
end

-- (01/01/2027) What he sees as he comes, before the weapons and behind the curtain (MeshKit.first): what the village asks for, and what
-- it is known to be made of (Shared/RoundVillage.Models) while it is still on its way; `place` puts it there, again until the village stands.
function HubDress.early(root,kit)
	local list=HubDress.asked(root,kit)
	local ok,Round=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage) end)
	for name in ok and Round.Models or {} do if not kit.has(name) and kit.Data[name] and not table.find(list,name) then table.insert(list,name) end end
	return list
end
HubDress.around=nil -- false until it is there (the curtain waits for it, Client/Curtain)
function HubDress.arrive(root,kit,place,wait)
	kit.first(HubDress.early(root,kit))
	while root.Parent do
		place();HubDress.around=true
		if root:GetAttribute("NinjaStands")==true or kit.state=="ready" or kit.state=="failed" then return end
		wait(.5)
	end
end

-- In the game: waits for the village, then dresses it as the meshes come
-- (MeshKit builds them in the background after the weapons).
function HubDress.start()
	local MeshKit=require(script.Parent.MeshKit)
	local hasAny=false
	for name in HubDress.NAMES do if MeshKit.Data[name] then hasAny=true;break end end
	-- (the plan's village forced on before its meshes are published still shows)
	if not hasAny and not HubDress.NAMES.V1_Council then HubDress.dressed=true return end
	if MeshKit.onDemand then HubDress.around=false end
	task.spawn(function()
		local root=workspace:WaitForChild("NinjaDuelHub",120)
		if not root then HubDress.dressed=true return end
		local holder=Instance.new("Folder");holder.Name="NinjaDuelHubDress";holder.Parent=workspace
		local done={}
		local watched={}
		-- the cliff's places change while the game runs (a new champion)
		local function watch(unit)
			if watched[unit] or unit:GetAttribute("HeadSlot")==nil then return end
			watched[unit]=true
			unit:GetAttributeChangedSignal("DressOff"):Connect(function() HubDress.sync(unit,MeshKit,holder,done) end)
		end
		if MeshKit.onDemand then HubDress.arrive(root,MeshKit,function() HubDress.apply(root,MeshKit,holder,done,watch) end,task.wait) end
		-- (14/11, François: « les textures n'apparaissent pas au même moment »)
		-- The village is dressed in one go once every model is built: it was
		-- dressed once a second as they came, in waves for 12 s.
		while root.Parent and MeshKit.state~="ready" and MeshKit.state~="failed" do task.wait(.1) end
		-- (23/12) in François's village: only the models it asks for
		if root.Parent and MeshKit.onDemand then MeshKit.late(HubDress.asked(root,MeshKit)) end
		if root.Parent then
			HubDress.apply(root,MeshKit,holder,done,watch)
			local bare=HubDress.bare(root,done)
			if bare>0 then warn("[NinjaDuel] the village: "..bare.." buildings and props without their meshes") end
		end
		HubDress.dressed=true
		local hung={}
		HubDress.cloths(root,hung)
		-- what came into the village after (still on its way when it was read)
		if MeshKit.onDemand then
			for _,pause in {4,12,40} do
				task.wait(pause)
				if not root.Parent then return end
				MeshKit.late(HubDress.asked(root,MeshKit))
				HubDress.apply(root,MeshKit,holder,done,watch)
				HubDress.cloths(root,hung)
			end
		end
	end)
end

return HubDress
