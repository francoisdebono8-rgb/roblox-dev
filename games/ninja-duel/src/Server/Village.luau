-- (21/12, François's « plan de jeu 01 ») The village of his plan, built from
-- Shared/VillagePlan in the plan's own studs, from HubMap.Origin (never through
-- HubMap.Scale: its rule 2). What is here is what stops a body: the ground,
-- every building's and prop's solids, the trees' tops, the lamps' light, the
-- edges. What is seen is Client/HubDress's (the meshes of tools/blender/
-- plan01_*.py, Shared/VillageMeshes): each building or prop is one of its
-- units (`Dress`, `DressAt`, `DressScale`), its solids unseen under it.
-- Server/Hub.build calls it once the forest and the land around are built.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)
local Plan=require(Shared.VillagePlan)

local Village={}
-- The units' names in the dressing's contract (Client/HubDress, MeshKit).
Village.PREFIX="V1_"
local O=HubMap.Origin
local C={
	grass=Color3.fromRGB(116,142,82),street=Color3.fromRGB(205,180,140),wood=Color3.fromRGB(120,84,56),
	plaster=Color3.fromRGB(214,196,166),stone=Color3.fromRGB(142,136,124),leaf=Color3.fromRGB(88,128,62),
	lamp=Color3.fromRGB(255,196,130),bed=Color3.fromRGB(78,84,66),
}
Village.COLORS=C

local function part(parent,class,name,size,cf,color,material)
	local p=Instance.new(class)
	p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.CanTouch=false
	p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end

-- (pure) One solid of a model ({kind, centre, size, turn}: VillagePlan.Solids)
-- at the unit's scale: {class, size, cframe} in the model's frame.
function Village.solid(s,scale)
	local kind,turn=s[1],s[8] or 0
	local at=CFrame.new(s[2]*scale.X,s[3]*scale.Y,s[4]*scale.Z)
	local size=Vector3.new(s[5],s[6],s[7])
	if kind=="L" then
		-- a limb, a rope, a plank: turned, then pitched (its models keep one scale)
		return {class="Part",size=size*scale.X,cframe=at*CFrame.Angles(0,math.rad(turn),0)*CFrame.Angles(math.rad(s[9] or 0),0,0)}
	end
	local quarter=math.floor((turn%360)/90+.5)%2==1
	size=Vector3.new(size.X*(if quarter then scale.Z else scale.X),size.Y*scale.Y,size.Z*(if quarter then scale.X else scale.Z))
	return {class=if kind=="W" then "WedgePart" else "Part",size=size,cframe=at*CFrame.Angles(0,math.rad(turn),0)}
end
-- A block this big and high is a house's body: its top is a roof the chakra
-- leap reaches (Client/HubLeap reads the parts named Walls).
Village.BODY={wide=10,high=8}
function Village.isBody(s)
	return s[1]=="B" and s[5]>=Village.BODY.wide and s[7]>=Village.BODY.wide and s[6]>=Village.BODY.high
end

-- (22/12, 0 h 54, François: « pas de rampe on est des ninjas ») A runway (kind
-- U): a wall whose whole height is run up in one breath (Client/HubMove gives
-- the run this much longer on it): the hospital's roof, the stones' terrace.
Village.RUNWAY=1.4

-- One place of the plan: {model, x, y, z, yaw, scale x y z}.
function Village.place(parent,e,index)
	local model=e[1]
	local scale=Vector3.new(e[6] or 1,e[7] or 1,e[8] or 1)
	local at=CFrame.new(O+Vector3.new(e[2],e[3],e[4]))*CFrame.Angles(0,math.rad(e[5] or 0),0)
	local m=Instance.new("Model");m.Name=model
	m:SetAttribute("Dress",Village.PREFIX..model);m:SetAttribute("DressAt",at)
	if scale~=Vector3.one then m:SetAttribute("DressScale",scale) end
	local prop=Plan.Breakable[model]~=nil
	local tree=Plan.Perch[model]
	if Plan.Houses[model] then m:SetAttribute("LayoutModel",model) end
	m.Parent=parent
	local n=0
	for _,s in Plan.Solids[model] or {} do
		local spec=Village.solid(s,scale)
		local body=not prop and not tree and Village.isBody(s)
		local p=part(m,spec.class,if body then "Walls" else "Solid",spec.size,at*spec.cframe,
			if prop then C.wood elseif tree then C.wood elseif body then C.plaster else C.stone,
			if prop or tree then Enum.Material.Wood else Enum.Material.Concrete)
		p.Transparency=1;p.CastShadow=false
		-- a building's solids stay as they are (Keep: the dresser leaves them);
		-- a prop's and a tree's are its box: they fade and break with its mesh
		if not prop and not tree then p:SetAttribute("Keep",true) end
		if s[1]=="U" then p.Name="Runway";p:SetAttribute("NinjaRun",Village.RUNWAY) end
		n+=1
	end
	if n>0 and not prop then m:SetAttribute("Solids",n) end
	if tree then
		local w=tree[4]*math.min(scale.X,scale.Z)
		local perch=part(m,"Part","Perch",Vector3.new(w,.6,w),at*CFrame.new(tree[1]*scale.X,tree[2]*scale.Y,tree[3]*scale.Z),C.leaf,Enum.Material.Grass)
		perch.Transparency=1;perch.CastShadow=false
		perch:SetAttribute("NinjaPerch","tree");perch:SetAttribute("Keep",true)
	end
	-- a real light for some of its lanterns
	for k,l in Plan.Lights[model] or {} do
		if k>2 or (Village.LIGHT_EVERY[model] and index%Village.LIGHT_EVERY[model]~=0) then break end
		local glow=part(m,"Part","Glow",Vector3.one*.2,at*CFrame.new(l[1]*scale.X,l[2]*scale.Y,l[3]*scale.Z),C.lamp)
		glow.Transparency=1;glow.CanCollide=false;glow.CanQuery=false;glow.CastShadow=false
		glow:SetAttribute("Keep",true)
		local light=Instance.new("PointLight")
		light.Color=C.lamp;light.Range=l[4];light.Brightness=.8;light.Shadows=false;light.Parent=glow
	end
	return m
end
-- One street lamp in this many carries a real light (the paper glows on all).
Village.LIGHT_EVERY={Lamp=3}

-- (pure) A rectangle of ground around the holes the water fills
-- (VillagePlan.Water): bands along z, each cut where a hole is.
function Village.floors(x0,z0,x1,z1,holes)
	local cuts={z0,z1}
	for _,h in holes do for _,z in {h[2],h[4]} do if z>z0 and z<z1 and not table.find(cuts,z) then table.insert(cuts,z) end end end
	table.sort(cuts)
	local out={}
	for i=1,#cuts-1 do
		local a,b=cuts[i],cuts[i+1]
		local row={}
		for _,h in holes do if h[2]<b and h[4]>a then table.insert(row,h) end end
		table.sort(row,function(p,q) return p[1]<q[1] end)
		local x=x0
		for _,h in row do
			if h[1]>x then table.insert(out,{x,a,h[1],b}) end
			x=math.max(x,h[3])
		end
		if x<x1 then table.insert(out,{x,a,x1,b}) end
	end
	return out
end
-- The water itself (Terrain): each hole's bed, the water up to a hand under the
-- grass, and on it an unseen sheet that carries a body: here one runs on the
-- water (NinjaWater: Client/WaterRunFX draws the rings under his feet).
-- Returns the blocks {cframe, size}.
Village.WATER_TOP=-.55
function Village.water(f)
	local out={}
	for _,w in Plan.Water do
		local cx,cz,sx,sz,deep=(w[1]+w[3])/2,(w[2]+w[4])/2,w[3]-w[1],w[4]-w[2],w[5]
		part(f,"Part","WaterBed",Vector3.new(sx,2,sz),CFrame.new(O+Vector3.new(cx,-deep-1,cz)),C.bed,Enum.Material.Mud)
		local h=deep+Village.WATER_TOP
		local cf,size=CFrame.new(O+Vector3.new(cx,Village.WATER_TOP-h/2,cz)),Vector3.new(sx,h,sz)
		pcall(function() workspace.Terrain:FillBlock(cf,size,Enum.Material.Water) end)
		local sheet=part(f,"Part","WaterSheet",Vector3.new(sx,1.2,sz),CFrame.new(O+Vector3.new(cx,Village.WATER_TOP-.55,cz)),C.bed)
		sheet.Transparency=1;sheet.CastShadow=false;sheet:AddTag("NinjaWater")
		table.insert(out,{cframe=cf,size=size})
	end
	return out
end

-- The ground, the streets on it, the invisible edges, the arrival.
Village.EDGE=200 -- how high the edges stand: over the crest and a leap from the hospital's roof
function Village.ground(f)
	local G=Plan.Ground
	local x0,x1,z0,z1=G.x0-40,G.x1+40,G.z0-40,G.z1
	local function floor(ax,az,bx,bz)
		return part(f,"Part","Ground",Vector3.new(bx-ax,8,bz-az),CFrame.new(O+Vector3.new((ax+bx)/2,-4,(az+bz)/2)),C.grass,Enum.Material.Grass)
	end
	for _,r in Village.floors(x0,z0,x1,z1,Plan.Water) do floor(r[1],r[2],r[3],r[4]) end
	Village.water(f)
	-- beside the forest's own ground (Hub.forestOutside), south of the wall
	local S=HubMap.Scale or 1
	local forest=(HubMap.Forest.x1/S+40)*S
	floor(x0,z1,-forest,z1+47);floor(forest,z1,x1,z1+47)
	for i,s in Plan.Streets do
		-- (a hair apart: two streets that cross never share a height)
		local p=part(f,"Part","Street",Vector3.new(s.x1-s.x0,.12,s.z1-s.z0),CFrame.new(O+Vector3.new((s.x0+s.x1)/2,-.03+i*.0025,(s.z0+s.z1)/2)),C.street,Enum.Material.Sand)
		p.CanCollide=false;p.CanQuery=false;p.CastShadow=false
	end
	local h=Village.EDGE
	for _,e in {{0,G.z0-6,x1-x0,1},{0,G.z1+6,x1-x0,1},{G.x0-14,(z0+z1)/2,1,z1-z0},{G.x1+14,(z0+z1)/2,1,z1-z0}} do
		local edge=part(f,"Part","Edge",Vector3.new(e[3],h,e[4]),CFrame.new(O+Vector3.new(e[1],h/2,e[2])),C.stone)
		edge.Transparency=1;edge.CanQuery=false;edge.CastShadow=false
	end
	local gate=HubMap.Spawns.gate
	local spawn=Instance.new("SpawnLocation")
	spawn.Name="HubSpawn";spawn.Anchored=true;spawn.CanCollide=false;spawn.CanQuery=false;spawn.Transparency=1
	spawn.Size=Vector3.new(6,1,6);spawn.CFrame=CFrame.new(O+gate.at+Vector3.new(0,.5,0));spawn.Neutral=true;spawn.Duration=0;spawn.Enabled=true
	local decal=spawn:FindFirstChildOfClass("Decal");if decal then decal:Destroy() end
	spawn.Parent=f
end

-- What a street duel can break, by the unit's name (Server/Hub.BREAKABLE).
function Village.breakables(into)
	for model,toughness in Plan.Breakable do into[Village.PREFIX..model]=toughness end
	return into
end

function Village.build(f)
	Village.ground(f)
	local places=Instance.new("Folder");places.Name="Village"
	for i,e in Plan.Place do Village.place(places,e,i) end
	places:SetAttribute("Places",#Plan.Place)
	places.Parent=f
	return places
end

return Village
