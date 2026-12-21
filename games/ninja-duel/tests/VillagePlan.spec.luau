-- The village of François's « plan de jeu 01 » (21/12, 23 h 33) and what makes it
-- run through (22/12, 0 h 29: « adapte aux courses, mouvements, monde ninja »):
-- the plan's data, its solids built, everyone standing where he can, the duels
-- on open ground, the roof's duel on the roof, the race and the targets, the
-- map. Headless: the walk and the look are Studio checks. Run with
-- NINJA_VILLAGE=force (tests/run.sh): the switch is read when modules load.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim;H.envBase.Vector2=roblox.Vector2
local Instance,Vector3,Vector2,CFrame=roblox.Instance,roblox.Vector3,roblox.Vector2,roblox.CFrame
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local VillageMap=H.load("Shared/VillageMap")
local Plan=H.load("Shared/VillagePlan")
local HubMap=H.load("Shared/HubMap")
local Layout=H.load("Shared/KonohaLayout")
local BetaRoster=H.load("Shared/BetaRoster")
local O=HubMap.Origin

test("the switch: his plan only once every mesh of it is published as it is modelled now, or forced",function()
	assert(VillageMap.on==true,"run with NINJA_VILLAGE=force")
	assert(not VillageMap.decide("old") and not VillageMap.decide(nil) and VillageMap.decide("force"),"the modes")
	local all={}
	for model,pieces in Plan.Pieces do all[model]={};for _,p in pieces do all[model][p[1]]={"rbxassetid://1",p[9]} end end
	local got,total=VillageMap.published(all)
	assert(got==total and total>250 and VillageMap.decide("plan",all),"complete, and yet the old village: "..got.."/"..total)
	all.Council.Wood[2]="another shape"
	assert(not VillageMap.decide("plan",all),"a mesh of another shape stands in the village")
	assert(not VillageMap.decide("plan",{}),"a village without its meshes")
end)

test("the plan: its limits, six duels, 31 lots; every mesh within Roblox's limits, every place a model",function()
	local G=Plan.Ground
	assert(G.x1-G.x0==1130 and G.z1-G.z0==931,"the ground")
	assert(HubMap.HalfX==565 and HubMap.MinZ==-510 and HubMap.MaxZ==421,"the limits are the plan's")
	local lots,duels=0,0
	for _ in Plan.Lots do lots+=1 end
	for _ in Plan.Duels do duels+=1 end
	assert(lots==31 and duels==6,"lots "..lots..", duels "..duels)
	for model,pieces in Plan.Pieces do
		for _,p in pieces do
			local tris=tonumber(string.match(p[9],"^(%d+)/"))
			assert(tris and tris<20000,model.."/"..p[1]..": "..tostring(tris).." triangles")
			assert(math.max(p[6],p[7],p[8])<2048,model.."/"..p[1].." is too big for a part")
		end
	end
	for _,e in Plan.Place do assert(Plan.Pieces[e[1]],"no model named "..tostring(e[1])) end
end)

local Hub=H.load("Server/Hub")
local folder
local solids={}
test("built: every place a unit of the dressing, its solids, the water's holes, the edges, the arrival",function()
	local root=Instance.new("Folder")
	folder=Hub.build(root)
	assert(folder:GetAttribute("Layout")=="plan01" and Hub.layoutMode()=="plan01","not the plan's village")
	local village=folder:FindFirstChild("Village")
	assert(village and #village:GetChildren()==#Plan.Place,"places")
	local parts,lights,walls=0,0,0
	for _,d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			parts+=1
			assert(d.Size.X<=2048 and d.Size.Y<=2048 and d.Size.Z<=2048,d:GetFullName().." is over 2048")
			if d.CanCollide then table.insert(solids,d) end
			if d:GetAttribute("NinjaWall") then walls+=1 end
		elseif d:IsA("PointLight") then lights+=1 end
	end
	print(string.format("  %d parts, %d solid, %d walls to run on, %d lights",parts,#solids,walls,lights))
	assert(parts<4000,"too many parts: "..parts)
	assert(walls>250,"walls to run on: "..walls)
	assert(lights>20 and lights<220,"lights: "..lights)
	for _,m in village:GetChildren() do
		assert(m:GetAttribute("Dress")=="V1_"..m.Name and typeof(m:GetAttribute("DressAt"))=="CFrame",m.Name.." is no unit")
	end
	assert(folder:FindFirstChild("HubSpawn",true) and folder:FindFirstChild("Forest") and folder:FindFirstChild("Horizon"),"the forest, the land, the spawn")
end)

-- The tops of the solids over a point (a ray straight down, in each box's frame).
local function hit(p,x,z)
	local cf=p.CFrame
	local o=cf:PointToObjectSpace(Vector3.new(x,O.Y+500,z))
	local d=cf:VectorToObjectSpace(Vector3.new(0,-1,0))
	local s=p.Size/2
	if p:IsA("WedgePart") then
		if math.abs(o.X)>s.X or math.abs(o.Z)>s.Z then return nil end
		return cf.Position.Y-s.Y+2*s.Y*(o.Z/s.Z+1)/2
	end
	local lo,hi=-math.huge,math.huge
	for _,k in {"X","Y","Z"} do
		if math.abs(d[k])<1e-6 then
			if math.abs(o[k])>s[k] then return nil end
		else
			local a,b=(-s[k]-o[k])/d[k],(s[k]-o[k])/d[k]
			lo,hi=math.max(lo,math.min(a,b)),math.min(hi,math.max(a,b))
		end
	end
	return if lo<=hi then O.Y+500-lo else nil
end
local function tops(at)
	local out={}
	for _,p in solids do
		local d=p.CFrame.Position-at
		if d.X*d.X+d.Z*d.Z<(p.Size.Magnitude/2+1)^2 then
			local y=hit(p,at.X,at.Z)
			if y then table.insert(out,y-O.Y) end
		end
	end
	return out
end
local function inside(p,at,grow)
	local l=p.CFrame:PointToObjectSpace(at)
	return math.abs(l.X)<=p.Size.X/2+grow and math.abs(l.Y)<=p.Size.Y/2+grow and math.abs(l.Z)<=p.Size.Z/2+grow
end
local function stands(name,at)
	local best=math.huge
	for _,y in tops(O+at) do best=math.min(best,math.abs(y-at.Y)) end
	assert(best<=.4,name.." stands on nothing at "..tostring(at).." ("..best.." off)")
	for _,p in solids do
		assert(not inside(p,O+at+Vector3.new(0,2.6,0),-.2),name.." stands inside "..p:GetFullName())
	end
end

test("everyone at home: the eight, the proctor, the trio at the gate, the arrivals, on solid ground and out of every wall",function()
	for _,id in BetaRoster do
		local spot=HubMap.Masters[id]
		assert(spot and spot.place and #spot.line>20,id.." has no home or no word")
		assert(HubMap.inside(spot.at) and spot.face.Magnitude>.5,id.." out of the village")
		stands(id,spot.at)
	end
	stands("the proctor",HubMap.Proctor.at)
	for id,spot in HubMap.Welcome do stands("welcome "..id,spot.at) end
	stands("the arrival",HubMap.Spawns.gate.at);stands("the return",HubMap.Spawns.hall.at)
	stands("the ryō market",HubMap.Market.at)
	assert(HubMap.placeAt(O+HubMap.Spawns.gate.at).id=="Gate","he does not arrive at the gate")
	assert(HubMap.placeAt(O+HubMap.Masters.Lion.at).id=="Rooftops","the roof is not the roof up there")
	assert(HubMap.placeAt(O+Vector3.new(-320,0,-20)).id=="Hospital","at its foot, the hospital")
	assert(HubMap.inForest(HubMap.Spawns.forest.at) and not HubMap.inside(HubMap.Spawns.forest.at),"the forest is still the way in")
end)

test("the duels: the plan's six circles, the ground open in each (the roof's on the roof), one key a circle",function()
	assert(#HubMap.Streets==6,"streets "..#HubMap.Streets)
	for _,s in HubMap.Streets do
		local d=Plan.Duels[s.key]
		assert(d and s.at==Vector3.new(d.x,d.y,d.z) and s.radius==d.radius and s.start==d.start,s.key.." is not the plan's")
		assert((s.up==true)==(d.y>4),s.key..": up")
		for _,off in {0,s.start,-s.start,s.radius-4,4-s.radius} do
			local at=s.at+s.axis*off
			stands(s.key.." at "..off,at)
		end
		-- nothing solid over the floor in the circle
		for _,p in solids do
			local size=p.Size.Magnitude/2
			local flat=Vector3.new(p.CFrame.Position.X-(O.X+s.at.X),0,p.CFrame.Position.Z-(O.Z+s.at.Z))
			if flat.Magnitude-size<s.radius and p.Size.Y<150 then
				for k=0,15 do
					for _,q in {.35,.7,.96} do
						local a=k/16*math.pi*2
						local at=O+s.at+Vector3.new(math.cos(a)*s.radius*q,3,math.sin(a)*s.radius*q)
						assert(not inside(p,at,0),s.key..": "..p:GetFullName().." stands in the circle")
					end
				end
			end
		end
	end
	for id,spot in HubMap.Masters do if spot.duel then assert(Plan.Duels[spot.duel.key],id.."'s duel has no circle") end end
	local Matches=H.load("Server/Matches")
	local roof=HubMap.Streets[6]
	assert(roof.key=="Hospital" and roof.up,"the roof")
	local centre=O+roof.at
	assert(Matches.sameFloor(centre+Vector3.new(0,3,0),centre,true) and not Matches.sameFloor(centre-Vector3.new(0,57,0),centre,true),"a duel on the roof from the street")
	assert(Matches.sameFloor(centre-Vector3.new(0,57,0),centre,nil),"the ground's circles ask nothing")
end)

test("the way up: both ramps climbed without a step, the crest's stairs, the arena's stands",function()
	for _,x in {-448,-192} do
		local last=0
		for z=38,-78,-4 do
			local best=0
			for _,y in tops(O+Vector3.new(x,0,z)) do if y<=last+3.2 then best=math.max(best,y) end end
			assert(best>=last-.3 and best-last<=3.2,"the ramp at "..x..", "..z..": "..last.." to "..best)
			last=best
		end
		assert(last>56,"the ramp stops at "..last)
	end
	local last=0
	for x=-94,-30,2 do
		local best=0
		for _,y in tops(O+Vector3.new(x,0,-445+62-12+5)) do if y<=last+2 then best=math.max(best,y) end end
		last=best
	end
	assert(math.abs(last-27)<1,"the terrace's stairs stop at "..last)
end)

test("run through: roofs and tree tops a leap apart, ropes on the perches they start from",function()
	local Leap=H.load("Client/HubLeap")
	local list={}
	local perches=0
	for _,d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("NinjaPerch") then perches+=1;table.insert(list,d.CFrame.Position+Vector3.new(0,d.Size.Y/2,0))
			elseif d.Name=="Walls" then table.insert(list,d.CFrame.Position+Vector3.new(0,d.Size.Y/2,0)) end
		end
	end
	assert(perches>50 and #list-perches>80,"perches "..perches..", roofs "..(#list-perches))
	-- each mast's perch has another place to leap to
	for _,m in folder.Village:GetChildren() do
		if string.sub(m.Name,1,4)=="Mast" then
			local from=m:FindFirstChild("Perch").CFrame.Position
			local near=0
			for _,at in list do
				local d=at-from
				local flat=Vector3.new(d.X,0,d.Z).Magnitude
				if flat>Leap.NEAR and flat<=Leap.REACH+12 and d.Y<=Leap.UP and d.Y>=-Leap.DOWN then near+=1 end
			end
			assert(near>=2,m.Name.." at "..tostring(from-O).." leads nowhere ("..near..")")
		end
	end
	-- a rope is walked from one end to the other
	for _,m in folder.Village:GetChildren() do
		if string.sub(m.Name,1,4)=="Rope" then
			local n=0
			for _,p in m:GetChildren() do if p:IsA("BasePart") and p.CanCollide then n+=1;assert(p.Size.X>=2,"a thread, not a rope") end end
			assert(n>=4,m.Name.." has "..n.." lengths")
		end
	end
end)

test("the race: ten rings on what a foot stands on; the targets face the mark; the final in the arena",function()
	local Solo=H.load("Shared/Solo")
	local Story=H.load("Shared/Story")
	assert(#Solo.Race.rings==10,"rings")
	for i,r in VillageMap.Race.rings do
		local at=Solo.ring(i)-Vector3.new(0,3*HubMap.Scale,0)-O
		assert(math.abs(at.X-r[1])<.05 and math.abs(at.Z-r[3])<.05 and math.abs(at.Y-r[2])<.05,"ring "..i.." moved: "..tostring(at))
		local best=math.huge
		for _,y in tops(O+Vector3.new(r[1],0,r[3])) do best=math.min(best,math.abs(y-r[2])) end
		assert(best<=1.2,"ring "..i.." hangs "..best.." off its roof")
	end
	assert(#Solo.Targets.boards==8,"boards")
	for i in Solo.Targets.boards do
		local d=Solo.board(i)-Solo.targetsMark()
		assert(d.Magnitude<=Solo.Targets.range and d.Y>3,"board "..i.." out of a throw's reach")
	end
	local at,face=Story.spot(HubMap.Scale)
	local site=Story.site(HubMap.Scale)
	assert(site.key=="Arena" and site.final and (at-site.at).Magnitude<site.radius and (face-at).Magnitude>10,"the final is not in the arena")
	stands("the final's host",at)
end)

test("the map: every master and thing to do on it, inside its frame, in a named quarter",function()
	local Map=H.load("Client/MiniMap")
	local seen={}
	for _,p in Layout.Pois do
		if p.master then seen[p.master]=true end
		if not p.far then
			local q=Layout.toMap(p.at.X,p.at.Y)
			assert(q.X>=0 and q.X<=1 and q.Y>=0 and q.Y<=1,p.id.." off the map")
			assert(Layout.districtAt(p.at.X,p.at.Y),p.id.." in no quarter")
		end
	end
	for _,id in BetaRoster do assert(seen[id],id.." is not on the map") end
	assert(#Map.todoList()==4,"things to do: "..#Map.todoList())
	assert(Map.DRAWN==nil,"the old village's drawing under the new one")
	-- the passers-by keep to the streets
	local Folk=H.load("Client/KonohaFolkFX")
	for _,r in Folk.routes(Layout,O,HubMap.Scale,16) do
		assert(table.find(VillageMap.Walks,r.street),"a walker in "..r.street)
	end
end)

test("the champions' stones: a portrait and a name on each plate, an invitation on an empty one",function()
	local Cliff=H.load("Server/ChampionCliff")
	assert(Cliff.STONES and Cliff.COUNT==4,"four stones")
	local holder=Instance.new("Folder")
	local c=Cliff.new(holder,{devId=function() return 77 end,spawn=function(fn,...) fn(...) end,now=function() return 1 end})
	c.list={{id=12,name="Mina",at=1},{id=13,name="Kou",at=1,rank=2}}
	c.devId=77;c:apply()
	local function plate(k) return holder.CliffHeads:FindFirstChild("Stone"..k).Plate end
	assert(string.find(plate(1).Portrait.Image,"id=77",1,true) and plate(1).Rank.Text=="THE CREATOR","the creator")
	assert(plate(2).Who.Text=="MINA" and plate(3).Rank.Text=="No 2 OF THE WEEK","the champions")
	assert(plate(4).Who.Text==Cliff.FREE and plate(4).Portrait.Image=="","an empty stone")
end)

print(string.format("NinjaDuel the village of the plan (21/12): %d PASS",passed))
