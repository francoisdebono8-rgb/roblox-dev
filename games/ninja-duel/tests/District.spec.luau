-- (20/12, DEC-061, KONOHA-002) A district of the village from the
-- ANIMATEUR's modular kit (Shared/DistrictKit), built by Server/District in
-- place of the generated houses: the pieces from their uploaded meshes,
-- their collision from the mesh, the walls a fighter runs on and the props
-- that break as the kit says; built only once François said yes on its
-- planches; a district missing a piece keeps the generated village.
-- Headless (Lune's Roblox instances, the mesh service faked); the look is
-- the planches and the Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
local Instance=roblox.Instance
local Vector3=roblox.Vector3
local CFrame=roblox.CFrame
local DistrictKit=H.load("Shared/DistrictKit")
local District=H.load("Server/District")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local asked={}
District.deps.meshPart=function(uri,solid)
	table.insert(asked,{uri=uri,solid=solid})
	if uri=="rbxassetid://999" then error("not your asset") end
	return Instance.new("MeshPart")
end
-- A village: ground, a path, a house in the area and one outside, a prop, a wall.
local function village()
	local f=Instance.new("Folder")
	local function part(name,at,size,parent)
		local p=Instance.new("Part");p.Name=name;p.Size=size or Vector3.new(4,4,4);p.CFrame=CFrame.new(at);p.Parent=parent or f
		return p
	end
	part("Ground",Vector3.new(0,-4,0),Vector3.new(400,8,400))
	part("Path",Vector3.new(10,0,10),Vector3.new(6,.12,40))
	local buildings=Instance.new("Folder");buildings.Name="Buildings";buildings.Parent=f
	for _,spec in {{"InHouse",Vector3.new(20,7,20)},{"OutHouse",Vector3.new(120,7,0)}} do
		local m=Instance.new("Model");m.Name=spec[1];m.Parent=buildings
		local p=part("Wall",spec[2],Vector3.new(14,14,1),m);m.PrimaryPart=p
	end
	local crate=Instance.new("Model");crate.Name="Crate";crate.Parent=f
	part("Box",Vector3.new(5,1,25),Vector3.new(2,2,2),crate).Parent=crate;crate.PrimaryPart=crate:FindFirstChild("Box")
	part("VillageWall",Vector3.new(-200,8,0),Vector3.new(1,16,60))
	return f
end
local PIECES={
	AlleyWall={mesh="rbxassetid://11",wall=true},
	Crate={mesh="rbxassetid://12",solid="box",breakable=40},
	Noren={mesh="rbxassetid://13",texture="rbxassetid://14",solid="none"},
}
local ALLEY={id="BackAlley",name="THE BACK ALLEYS",area={0,-30,60,30},enabled=true,
	placed={{piece="AlleyWall",at=CFrame.new(30,7,-10)},{piece="Crate",at=CFrame.new(12,1,4)},{piece="Noren",at=CFrame.new(40,9,0)}}}

test("data: every piece is whole (its mesh, a known solid, a toughness that is a number) and every placed piece exists",function()
	for name,piece in DistrictKit.Pieces do assert(DistrictKit.complete(piece),name.." incomplete") end
	for _,d in DistrictKit.Districts do
		assert(type(d.id)=="string" and d.area and #d.area==4,"a district without id or area")
		for _,p in d.placed or {} do
			assert(DistrictKit.Pieces[p.piece],d.id.." places "..tostring(p.piece).." which is not in the kit")
			assert(typeof(p.at)=="CFrame",d.id.." "..p.piece..": no CFrame")
			assert(DistrictKit.inside(d,p.at.Position.X,p.at.Position.Z),d.id.." "..p.piece.." outside its own area")
		end
	end
	assert(not DistrictKit.complete({mesh="rbxassetid://1",solid="glass"}),"an unknown solid passed")
	assert(not DistrictKit.complete({mesh="12"}),"a bare number passed as a mesh")
end)

test("a piece: its mesh, collision from its shape, a wall to run on, a prop that breaks, a curtain walked through",function()
	for k,v in PIECES do DistrictKit.Pieces[k]=v end
	District.templates={}
	local wall=District.make("AlleyWall")
	assert(wall.Anchored and wall.CanCollide and wall.CanQuery and not wall.CanTouch,"the wall does not stop a body")
	assert(wall:GetAttribute("NinjaWall")==true,"a fighter cannot run on the kit's wall")
	assert(asked[#asked].uri=="rbxassetid://11" and asked[#asked].solid=="mesh","not its own shape")
	local crate=District.make("Crate")
	assert(crate:GetAttribute("WorldBreakable")==true and crate:GetAttribute("WorldToughness")==40,"the crate does not break")
	assert(asked[#asked].solid=="box","the crate's collision")
	local noren=District.make("Noren")
	assert(not noren.CanCollide and not noren.CanQuery,"the curtain stops a body")
	assert(noren.TextureID=="rbxassetid://14","its colour map")
end)

-- (22/12) The game's own districts are checked as data above; the build tests
-- below run on the test's own kit, apart from them.
local konoha -- the village itself, before the list is emptied for the tests below
for _,d in DistrictKit.Districts do if d.id=="Konoha" then konoha=d end end
DistrictKit.Districts={}

test("built: what the generator put in the area goes (houses, props), the ground and what is outside stay, the pieces stand",function()
	District.templates={};District.built={}
	local f=village()
	local done=District.apply(f)
	-- (the game's districts set aside: only the test's own)
	assert(#done==0,"a district of the game's data was built")
	table.insert(DistrictKit.Districts,ALLEY)
	done=District.apply(f)
	assert(#done==1 and done[1]=="BackAlley","not built: "..table.concat(done,","))
	assert(f.Buildings:FindFirstChild("InHouse")==nil,"the generated house stayed under the kit")
	assert(f.Buildings:FindFirstChild("OutHouse"),"a house outside the district went")
	assert(f:FindFirstChild("Crate")==nil,"the generated prop stayed")
	assert(f:FindFirstChild("Ground") and f:FindFirstChild("Path") and f:FindFirstChild("VillageWall"),"the ground, the path or the far wall went")
	local folder=f:FindFirstChild("District_BackAlley")
	assert(folder and #folder:GetChildren()==3,"the pieces")
	assert(folder.AlleyWall.CFrame.Position==Vector3.new(30,7,-10),"a piece not where it was placed")
	-- built once
	assert(#District.apply(f)==0,"built twice")
	table.remove(DistrictKit.Districts)
end)

test("not yet: a district without François's yes is not built; one missing a piece keeps the generated village",function()
	District.templates={};District.built={}
	local f=village()
	local waiting=table.clone(ALLEY);waiting.enabled=false
	table.insert(DistrictKit.Districts,waiting)
	assert(#District.apply(f)==0 and f.Buildings:FindFirstChild("InHouse"),"built without its yes")
	table.remove(DistrictKit.Districts)
	DistrictKit.Pieces.Broken={mesh="rbxassetid://999"}
	local broken=table.clone(ALLEY);broken.placed=table.clone(ALLEY.placed)
	table.insert(broken.placed,{piece="Broken",at=CFrame.new(50,0,0)})
	table.insert(DistrictKit.Districts,broken)
	assert(#District.apply(f)==0,"built with a piece missing")
	assert(f.Buildings:FindFirstChild("InHouse") and f:FindFirstChild("District_BackAlley")==nil,"half a district")
	assert(string.find(District.reasons.Broken,"not your asset",1,true),"no reason: "..tostring(District.reasons.Broken))
	table.remove(DistrictKit.Districts)
	DistrictKit.Pieces.Broken=nil
	for k in PIECES do DistrictKit.Pieces[k]=nil end
end)

test("a zone outside the streets (DEC-062): the forest's trees in its area go, what the game marked NinjaKeep stays",function()
	District.templates={};District.built={}
	for k,v in PIECES do DistrictKit.Pieces[k]=v end
	local f=village()
	local forest=Instance.new("Folder");forest.Name="Forest";forest.Parent=f
	local tree=Instance.new("Part");tree.Name="Tree";tree.CFrame=CFrame.new(20,6,0);tree.Parent=forest
	local camp=Instance.new("Part");camp.Name="BanditCamp";camp.CFrame=CFrame.new(25,1,5);camp:SetAttribute("NinjaKeep",true);camp.Parent=forest
	local far=Instance.new("Part");far.Name="FarTree";far.CFrame=CFrame.new(300,6,0);far.Parent=forest
	local bandit=Instance.new("Model");bandit.Name="ForestBandit";bandit.Parent=forest
	local torso=Instance.new("Part");torso.CFrame=CFrame.new(22,3,2);torso.Parent=bandit;bandit.PrimaryPart=torso
	Instance.new("Humanoid").Parent=bandit
	local zone=table.clone(ALLEY);zone.id="ForestEdge";zone.sweep={"Forest"}
	table.insert(DistrictKit.Districts,zone)
	assert(#District.apply(f)==1,"the zone not built")
	assert(forest:FindFirstChild("Tree")==nil,"the generated tree stayed under the kit")
	assert(forest:FindFirstChild("BanditCamp"),"the bandit's camp went")
	assert(forest:FindFirstChild("FarTree"),"a tree outside the zone went")
	assert(forest:FindFirstChild("ForestBandit"),"the bandit himself was swept away")
	table.remove(DistrictKit.Districts)
	for k in PIECES do DistrictKit.Pieces[k]=nil end
end)

test("an imported model (21/12): its shapes and looks kept, every script and the rest thrown away, its source written",function()
	local piece={asset="rbxassetid://77",source="Creator Store 77, someone",wall=true}
	assert(DistrictKit.complete(piece),"an imported piece refused")
	assert(not DistrictKit.complete({asset="rbxassetid://77"}),"imported with no source")
	assert(not DistrictKit.complete({asset="rbxassetid://77",mesh="rbxassetid://1",source="x"}),"both a mesh and a model")
	District.deps.load=function(id)
		assert(id==77,"asked "..tostring(id))
		local m=Instance.new("Model")
		local inner=Instance.new("Model");inner.Parent=m
		local trunk=Instance.new("Part");trunk.Name="Trunk";trunk.Parent=inner
		Instance.new("SurfaceAppearance").Parent=Instance.new("MeshPart")
		for _,class in {"Script","LocalScript","ModuleScript","RemoteEvent","Sound","ClickDetector"} do Instance.new(class).Parent=trunk end
		return m
	end
	DistrictKit.Pieces.StoreTree=piece
	local model,why=District.make("StoreTree")
	assert(model,"not made: "..tostring(why))
	local trunk
	for _,d in model:GetDescendants() do
		assert(District.IMPORT[d.ClassName],"kept a "..d.ClassName)
		if d.Name=="Trunk" then trunk=d end
	end
	assert(trunk and trunk.Anchored and trunk.CanCollide and trunk:GetAttribute("NinjaWall")==true,"the trunk is not a wall to run on")
	assert(model:GetAttribute("Source")==piece.source,"its source lost")
	District.deps.load=function() local m=Instance.new("Model");Instance.new("Script").Parent=m;return m end
	local none=District.make("StoreTree")
	assert(none==nil,"an empty shell taken")
	DistrictKit.Pieces.StoreTree=nil
end)

-- (23/12, DEV) François's village v2: its nine models, the scale Roblox took from two of them, its floors
test("his village's models: all asked for even where nothing runs beside; one missing is said, and asked for alone the next time",function()
	local asked_={}
	District.deps.load=function(id) table.insert(asked_,id);local m=Instance.new("Model");Instance.new("MeshPart").Parent=m;return m end
	local ok,missing=District.preloadV2({id="V2",v2={models={sol=1,lieux=2,mur=3}}})
	assert(ok and #missing==0 and #asked_==3,"asked for "..#asked_)
	assert(District.v2models.V2.sol and District.v2models.V2.lieux and District.v2models.V2.mur,"a model lost")
	District.deps.load=function(id) if id==2 then error("not here") end return Instance.new("Model") end
	District.v2models={}
	ok,missing=District.preloadV2({id="V2",v2={models={sol=1,lieux=2,mur=3}}})
	assert(not ok and #missing==1 and string.find(missing[1],"lieux",1,true),"nothing said of the missing one")
	-- (26/12) the two that came are kept
	asked_={}
	District.deps.load=function(id) table.insert(asked_,id);return Instance.new("Model") end
	ok,missing=District.preloadV2({id="V2",v2={models={sol=1,lieux=2,mur=3}}})
	assert(ok and #missing==0 and #asked_==1 and asked_[1]==2,"asked again for what it had: "..table.concat(asked_,","))
	District.v2models={}
end)

-- (26/12) the village before his is no longer built under it: one model refused by Roblox left a server
-- without a village for its whole life
test("a model Roblox refuses: the ground holds, nobody waits, it is asked for again until the village stands, once, then everyone is set right",function()
	District.templates={};District.built={};District.v2models={};District.ready=false
	local saved=H.envBase.task
	local waits,refusals={},3
	local f=village();f.Parent=Instance.new("Folder")
	local during={}
	H.envBase.task={spawn=function(fn,...) fn(...) end,wait=function(t)
		table.insert(waits,t or 0)
		during={ready=District.ready,stands=f:GetAttribute("NinjaStands"),floors=f:FindFirstChild("Waiting_V2")~=nil,half=f:FindFirstChild("District_V2")~=nil}
	end}
	District.deps.load=function(id) if id==2 and refusals>0 then refusals-=1;error("HTTP 500") end return Instance.new("Model") end
	local builds,was=0,District.build
	District.build=function(hub,district) builds+=1;local folder=Instance.new("Folder");folder.Name="District_"..district.id;folder.Parent=hub;District.built[district.id]=folder;return folder end
	table.insert(DistrictKit.Districts,{id="V2",name="HIS",area={-200,-200,200,200},enabled=true,placed={},v2={models={sol=1,lieux=2,mur=3}},edgeRing={centre=Vector3.zero,radius=100,height=40,gaps={}}})
	local settled=0
	District.start(f,function() settled+=1 end)
	District.build=was;H.envBase.task=saved
	table.remove(DistrictKit.Districts)
	assert(during.ready==true and during.stands==nil and during.floors and not during.half,"while it is missing: who is there waits, or stands on nothing: ready "..tostring(during.ready)..", stands "..tostring(during.stands)..", floors "..tostring(during.floors)..", half "..tostring(during.half))
	assert(builds==1 and refusals==0,"built "..builds.." times")
	assert(#waits>=3 and waits[1]==District.AGAIN[1] and waits[2]>waits[1],"no pause, or never longer: "..table.concat(waits,","))
	assert(f:GetAttribute("NinjaStands")==true and f:FindFirstChild("Waiting_V2")==nil and f:FindFirstChild("District_V2"),"it never stood, or the floors stayed twice")
	assert(settled==1,"nobody was set back on the ground")
	District.v2models={};District.built={}
end)

test("a file Roblox shrank at the import is put back to its true size; one it did not is left alone",function()
	-- (measured in Studio: the ground 1206.6 studs wide for 1714.3, the cliff's grass 2048 for 2367.6)
	assert(math.abs(District.v2scale(1206.6,1714.286)-1.42076)<1e-3,"the streets")
	assert(math.abs(District.v2scale(2048,2367.56)-1.15604)<1e-3,"the places")
	assert(District.v2scale(1728.636,1728.636)==1 and District.v2scale(1727.5,1728.636)==1,"the wall was right")
	assert(District.v2scale(0,1700)==1 and District.v2scale(nil,1700)==1,"a scale from nothing")
	for group,w in District.V2WIDE do assert(type(w[1])=="string" and w[2]>1000,group) end
	local d=Instance.new("MeshPart");d.Size=Vector3.new(100,10,40)
	assert(District.v2sized(d,1)==d and d.Size==Vector3.new(100,10,40),"touched for nothing")
	assert(District.v2sized(d,1.5)==d and d.Size==Vector3.new(150,15,60),"not put back")
end)

test("(26/12) the world is closed: from the gate, the forest, the village, the ramparts' foot, no way leads out between two unseen walls; they stand over the cliff",function()
	H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim;H.envBase.Vector2=roblox.Vector2
	local Hub=H.load("Server/Hub")
	assert(DistrictKit.KONOHA_V2 and konoha and konoha.edgeRing,"the village has no circle")
	local folder=Hub.build(Instance.new("Folder"))
	local ring=Instance.new("Folder");District.edges(ring,konoha.edgeRing)
	-- the walls seen from above: the circle's, its wings, the forest's own (plain numbers: ten thousand looks)
	local walls={}
	local function add(p)
		local along=if p.Size.Z>=p.Size.X then p.CFrame.LookVector*(p.Size.Z/2) else p.CFrame.RightVector*(p.Size.X/2)
		local at=p.CFrame.Position
		table.insert(walls,{at.X-along.X,at.Z-along.Z,2*along.X,2*along.Z})
	end
	for _,p in ring:GetChildren() do
		add(p)
		assert(p.Size.Y>=330 and p.CanCollide and p.Anchored and p.Transparency==1 and not p.CanQuery and p:GetAttribute("NinjaNoClimb"),"a wall of the circle, "..p.Size.Y.." high")
	end
	for _,p in folder:FindFirstChild("Forest"):GetChildren() do if p.Name=="Edge" then add(p) end end
	assert(#walls>=71,"walls: "..#walls)
	local function crosses(px,pz,dx,dz)
		for _,w in walls do
			local den=dx*w[4]-dz*w[3]
			if den>1e-9 or den<-1e-9 then
				local ax,az=w[1]-px,w[2]-pz
				local t,u=(ax*w[4]-az*w[3])/den,(ax*dz-az*dx)/den
				if t>0 and u>=0 and u<=1 then return true end
			end
		end
		return false
	end
	for name,p in {gate={0,-1990},["beside the gate"]={150,-1995},["the other side"]={-150,-1995},["the forest"]={0,-1700},
		["the forest's corner"]={180,-1965},["the village"]={0,-2898},["the cliff"]={0,-3780}} do
		for i=0,1439 do
			local a=i/1440*math.pi*2
			assert(crosses(p[1],p[2],math.cos(a),math.sin(a)),string.format("from %s a body walks out of the world at %.2f degrees",name,i/4))
		end
	end
end)

test("the unseen floors: each at its height, a disc lies flat, nothing seen",function()
	local f=Instance.new("Folder")
	local holder=District.floors(f,{{0,0,100,40,0,.3},{10,0,60,60,0,1.8,round=true},{0,50,30,10,-30,.87}})
	local list=holder:GetChildren()
	assert(#list==3)
	for _,p in list do assert(p.Transparency==1 and p.CanCollide and p.Anchored and not p.CanTouch,"a floor seen, or fallen through") end
	assert(math.abs(list[1].CFrame.Position.Y+.5-.3)<1e-4 and list[1].Size==Vector3.new(100,1,40),"the ground")
	assert(list[2].Shape==roblox.Enum.PartType.Cylinder and math.abs(list[2].CFrame.RightVector.Y)>.99 and math.abs(list[2].CFrame.Position.Y+.5-1.8)<1e-4,"the disc stands on its edge")
	-- turned clockwise on the map (x right, z down) by -30 degrees
	local r=list[3].CFrame.RightVector
	assert(math.abs(r.X-math.cos(math.rad(30)))<1e-3 and math.abs(r.Z+.5)<1e-3,"turned the other way")
end)
test("(31/12) what throws no shadow one would see is not paid for: the panes, the ground; what has body keeps its own",function()
	local V=H.load("Shared/KonohaV2")
	local function shadow(name,group)
		local p=Instance.new("MeshPart");p.Name=name;p.CastShadow=true
		District.dressV2(p,group,V,nil)
		return p.CastShadow
	end
	for _,q in {{"maison_12__uni_vitre","maisons_1"},{"hopital_0__uni_vitre","v3"},{"sol_village__terre_battue","sol"},{"rue_avenue_est__uni_rue_terre","sol"},{"cable__uni_fer","rues"},{"tour__encre","v3"}} do
		assert(not shadow(q[1],q[2]),q[1].." is drawn again for its shadow")
	end
	for _,q in {{"maison_12__bois_sombre","maisons_1"},{"maison_12__enduit_creme","maisons_1"},{"maison_12__tuile_ocre","maisons_1"},{"hopital_0__enduit_creme","v3"},{"T_arbre_0__feuillage","templates"},{"mur_0__dallage","mur"},{"falaise__roche_falaise","lieux"}} do
		assert(shadow(q[1],q[2]),q[1].." lost its shadow")
	end
	local known=0
	for mat in V.materials do if mat=="uni_vitre" then known+=1 end end
	assert(known==1,"the panes' material has another name now")
end)
print(("District: %d PASS"):format(passed))
