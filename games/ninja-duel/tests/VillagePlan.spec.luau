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

test("the way up, no ramp and no stairs (22/12): no slope on the ground, runways to the top in one breath, posts and stones a hop apart",function()
	local Move=H.load("Client/HubMove")
	-- a slope that starts on the ground is a ramp: none in any model
	for model,list in Plan.Solids do
		for _,s in list do
			assert(s[1]=="B" or s[1]=="U" or s[1]=="W" or s[1]=="L",model..": a solid of kind "..tostring(s[1]))
			assert(s[1]~="W" or s[3]-s[6]/2>4,model.." has a ramp at its foot")
		end
	end
	-- the hop: how high, and how far it carries onto something `rise` higher
	local g=196.2
	local up=Move.JUMP^2/(2*g)
	local function far(rise) return if rise>up then 0 else Move.AIR_RUN*(Move.JUMP+math.sqrt(Move.JUMP^2-2*g*rise))/g end
	-- the runways: two to the roof's openings, two to the stones' terrace
	local ways=0
	for _,d in folder.Village:GetDescendants() do
		if d.Name=="Runway" and d:IsA("BasePart") then
			ways+=1
			assert(d:GetAttribute("NinjaWall") and Move.breath(d)>1,"a runway that is not run")
			local top=d.CFrame.Position.Y+d.Size.Y/2-O.Y
			local m=Move.new()
			local y,now,what=3,0,nil
			local wall={normal=Vector3.new(0,0,1),part=d}
			_,what=Move.climbStep(m,now,{wall=wall,into=1,air=false,run=true,scale=Move.breath(d)})
			assert(what=="start","he does not take it")
			while now<4 and m.climb do
				now+=1/60;y+=Move.CLIMB/60
				_,what=Move.climbStep(m,now,{wall=if y<top then wall else nil,into=1,air=true,run=true})
			end
			assert(what=="top","the breath of a runway of "..top.." runs out at "..y)
			-- and the floor is there, level with its top
			local floor=false
			for _,off in {Vector3.new(0,0,-6),Vector3.new(0,0,6)} do for _,t in tops(d.CFrame.Position+off) do if math.abs(t-top)<.3 then floor=true end end end
			assert(floor,"a runway of "..top.." leads to no floor")
		end
	end
	assert(ways==4,"runways: "..ways)
	assert(Move.breath(nil)==1,"a plain wall")
	-- the posts: seven a side, each a hop higher than the last, the last a hop and a bound from the roof
	for _,west in {true,false} do
		local row={}
		for _,m in folder.Village:GetChildren() do
			local k=tonumber(string.match(m.Name,"^Post(%d)$"))
			local at=m:GetAttribute("DressAt").Position-O
			if k and (at.X<-320)==west then row[k]=Vector3.new(at.X,m.Perch.CFrame.Position.Y+.3-O.Y,at.Z) end
		end
		assert(#row==7,"posts: "..#row)
		for k=2,7 do
			local d=row[k]-row[k-1]
			local flat=Vector3.new(d.X,0,d.Z).Magnitude
			assert(d.Y>4 and d.Y<up-1,"post "..k.." is "..d.Y.." higher")
			assert(flat-6<far(d.Y) and flat+3.5>far(d.Y),"post "..k..": "..flat.." away, a hop goes "..far(d.Y))
		end
		assert(row[1].Y<up-1 and 60-row[7].Y<up,"the first step or the last")
	end
	-- the council's terrace: two hops
	local last=0
	for _,z in {-219+64.4,-219+53} do
		local best=0
		for _,y in tops(O+Vector3.new(0,0,z)) do if y<12 then best=math.max(best,y) end end
		assert(best-last>2 and best-last<up-1,"a step of "..(best-last).." before the council")
		last=best
	end
	assert(math.abs(last-9)<.2,"the council's terrace is at "..last)
	-- the stones by the terrace: nine, nine, nine
	for _,s in {-1,1} do
		for _,q in {{87.5,9,9.5},{77,18,5.6}} do
			local best=0
			for _,y in tops(O+Vector3.new(s*q[1],0,-445+62-12+q[3])) do best=math.max(best,y) end
			assert(math.abs(best-q[2])<.2,"a stone at "..best)
		end
	end
end)

test("the water: a sheet that carries a runner over every hole, a ring of his steps on it",function()
	local sheets=0
	for _,d in folder:GetChildren() do
		if d.Name=="WaterSheet" then
			sheets+=1
			local top=d.CFrame.Position.Y+d.Size.Y/2-O.Y
			assert(d.CanCollide and d:HasTag("NinjaWater") and top<0 and top>-1,"the water at "..top)
		end
	end
	assert(sheets==#Plan.Water and sheets>5,"sheets: "..sheets)
	stands("on the pond",Vector3.new(-528,-.5,-436))
	stands("on the canal",Vector3.new(-30,-.5,-313))
	local Water=H.load("Client/WaterRunFX")
	assert(Water.move(40,0)=="run" and Water.move(16,.1)=="walk" and Water.move(0,0)=="still" and Water.move(40,.5)=="land","how he moves on it")
	for _,m in Water.MOVES do assert(m.every>.1 and m.ring[2]>m.ring[1] and m.ring[3]<2,"a ring") end
	local Wall=H.load("Client/WallRunFX")
	local house=folder.Village.Hospital
	assert(Wall.dressed(house.Walls) and not Wall.dressed(folder:FindFirstChild("Edge")),"the chakra under his feet on a wall of the plan")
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

test("the forest before the gate (22/12): giants over their road, a path nothing stands on, a tree for the bandit",function()
	local F,S=HubMap.Forest,HubMap.Scale
	local forest=folder:FindFirstChild("Forest")
	local giants=forest and forest:FindFirstChild("Giants")
	assert(giants and not forest:FindFirstChild("Clearing"),"the old forest is still there")
	local n=0
	for _,d in giants:GetDescendants() do if d:IsA("BasePart") then n+=1;assert(d.Transparency==1 and d.CanCollide,"a giant's box is seen: "..d.Name) end end
	assert(n>60,"what stops a body on the giants: "..n)
	-- each giant's mesh stands on its boxes
	local at={}
	for _,m in folder.Village:GetChildren() do at[m.Name]=at[m.Name] or {};table.insert(at[m.Name],m:GetAttribute("DressAt").Position-O) end
	for i,t in Hub.GIANTS do
		local w=at["Wood"..i]
		assert(w and #w==1 and math.abs(w[1].X-t[1]*S)<.1 and math.abs(w[1].Z-t[2]*S)<.1,"giant "..i.." is not on its boxes")
	end
	assert(#at.ForestPath==1 and #at.ForestClearing==1 and math.abs(at.ForestClearing[1].Z-F.clearing.at.Z)<1,"the path, the clearing")
	-- nothing that stops a walker on the path, from his first step to the gate's foot, nor in the clearing
	for z=F.gate.Z,HubMap.Spawns.forest.at.Z+6,2 do
		for _,x in {-3,0,3} do
			local p0=O+Vector3.new(x,3,z)
			for _,p in solids do assert(not inside(p,p0,0),p:GetFullName().." on the path at "..x..", "..z) end
		end
	end
	for k=0,31 do
		for _,q in {.4,.85} do
			local a=k/32*math.pi*2
			local p0=O+F.clearing.at+Vector3.new(math.cos(a)*F.clearing.radius*q,3,math.sin(a)*F.clearing.radius*q)
			for _,p in solids do assert(not inside(p,p0,0),p:GetFullName().." in the clearing") end
		end
	end
	-- the bandit waits up a tree by the path
	local Forest=H.load("Server/Forest")
	local perch=Forest.perchNear(folder,O+F.bandit)
	assert(perch and perch.Y-O.Y>12,"no tree for the bandit: "..tostring(perch))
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
