-- The chakra leap in Konoha (19/12, passe commune 5, DEC-057, JOUEUR-007;
-- François: « le jeu en lui même, je le trouve encore faible au niveau du
-- village des déplacements en son sein »). Client/HubLeap: the target where
-- he looks (a roof's point along the aim, a tree's top), its flight; the
-- village (Server/Hub) has a perch on every tree's top; the leap's reach
-- crosses the village by its roofs and the forest by its trees, never over
-- an edge. Headless (Lune's Roblox instances): the feel and the camera are
-- Studio checks.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim;H.envBase.Vector2=roblox.Vector2
local Vector3=roblox.Vector3
local Instance=roblox.Instance
local HubMap=H.load("Shared/HubMap")
local Config=H.load("Shared/Config")
local Leap=H.load("Client/HubLeap")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local O=HubMap.Origin
local function near(a,b,e) return (a-b).Magnitude<=(e or 1e-3) end

test("a roof's target: the aim's first point inside its edges; a roof passed close by; not the roof he stands on",function()
	local roof={kind="roof",at=O+Vector3.new(20,10,0),right=Vector3.xAxis,back=Vector3.zAxis,hx=5,hz=5}
	local p=Leap.roofPoint(roof,O,Vector3.xAxis)
	assert(p and near(p,O+Vector3.new(15+Leap.INSET,10,0),.6),"not the roof's near edge along the aim: "..tostring(p))
	-- the aim passes beside it, within ASSIST: its nearest point
	local beside={kind="roof",at=O+Vector3.new(20,10,6),right=Vector3.xAxis,back=Vector3.zAxis,hx=5,hz=3}
	p=Leap.roofPoint(beside,O,Vector3.xAxis)
	assert(p and math.abs(p.Z-O.Z-(6-3+Leap.INSET))<.01,"a roof passed close by is not a target")
	local far={kind="roof",at=O+Vector3.new(20,10,14),right=Vector3.xAxis,back=Vector3.zAxis,hx=5,hz=3}
	assert(Leap.roofPoint(far,O,Vector3.xAxis)==nil,"a roof well off the aim is a target")
	-- standing on it: no target on it
	assert(Leap.roofPoint(roof,O+Vector3.new(18,11,0),Vector3.xAxis)==nil,"the roof he stands on is a target")
	-- out of reach
	local beyond={kind="roof",at=O+Vector3.new(80,10,0),right=Vector3.xAxis,back=Vector3.zAxis,hx=5,hz=5}
	assert(Leap.roofPoint(beyond,O,Vector3.xAxis)==nil,"a roof out of reach is a target")
end)

test("the targets ranked: in reach, in the cone, not too high, the same side of the edges; the nearest the aim first",function()
	local from=O+Vector3.new(0,0,100)
	local pts={
		{kind="tree",at=from+Vector3.new(30,18,0)},  -- ahead
		{kind="tree",at=from+Vector3.new(20,18,9)},  -- ahead, 24° off
		{kind="tree",at=from+Vector3.new(-30,18,0)}, -- behind
		{kind="tree",at=from+Vector3.new(30,Leap.UP+5,0)}, -- too high
		{kind="tree",at=from+Vector3.new(Leap.REACH+4,10,0)}, -- too far
		{kind="tree",at=from+Vector3.new(3,4,0)}, -- too near
	}
	local r=Leap.rank(pts,from,Vector3.xAxis)
	assert(#r==2,"ranked: "..#r)
	assert(near(r[1].at,pts[1].at) and near(r[2].at,pts[2].at),"the one on the aim is not first")
	-- a tree of the forest is not a target from the village
	local village=O+HubMap.Spawns.gate.at
	local forest=O+HubMap.Spawns.forest.at
	assert(Leap.zone(village)=="village" and Leap.zone(forest)=="forest","the zones")
	local over=Leap.rank({{kind="tree",at=village+Vector3.new(0,10,30)}},village,Vector3.zAxis)
	assert(Leap.zone(village+Vector3.new(0,10,30))=="village" or #over==0,"a leap crosses the village's edge")
end)

test("the flight: on the arc from where he is to the target in its time, higher than both ends",function()
	local g=196.2
	for _,case in {{Vector3.new(0,0,0),Vector3.new(40,20,10)},{Vector3.new(0,20,0),Vector3.new(30,0,-20)},{Vector3.new(0,0,0),Vector3.new(8,1,0)}} do
		local from,to=O+case[1],O+case[2]
		local v0,time=Leap.flight(from,to,g)
		assert(time>=Leap.TIME[1]-1e-9 and time<=Leap.TIME[2]+1e-9,"its time "..time)
		local at=Leap.along(from,v0,g,time)
		assert(near(at,to,1e-3),"the flight does not end on the target")
		local top=math.max(from.Y,to.Y)
		local apex=-math.huge
		for k=0,20 do apex=math.max(apex,(Leap.along(from,v0,g,time*k/20)).Y) end
		assert(apex>top,"the arc is not over its ends")
	end
	-- the longest flight: a little over a second, the shortest a long blink
	assert(Leap.TIME[2]<=1.5 and Leap.TIME[1]>=.35,"the flight's times")
	-- (25/12, François: « je saute très haut façon ninja ») a high arc: a body's
	-- height over the higher end, never faster along the ground than FAST
	for _,case in {{30,30},{60,0},{Leap.REACH,Leap.UP},{12,40},{50,-40},{8,2}} do
		local from,to=O,O+Vector3.new(case[1],case[2],0)
		local v0,time=Leap.flight(from,to,g)
		local apex=v0.Y*v0.Y/(2*g)
		assert(apex-math.max(0,case[2])>=Leap.OVER[1]*.8,string.format("it skims the roof: %.1f over, %d along %d up",apex-math.max(0,case[2]),case[1],case[2]))
		assert(case[1]/time<=Leap.FAST+1,string.format("%.0f studs a second along the ground",case[1]/time))
	end
	-- a three-storey roof of the plan is in reach upward
	assert(Leap.UP>=8*3*(HubMap.Scale or 1)-1,"three storeys are out of reach")
end)

-- (25/12, François: « que ce saut, il soit possible à maintenir en courant. Ça,
-- je cours, j'appuie sur la touche, ça charge et d'un coup je lâche et je saute
-- très haut ») the ground: a tap is the jump, held it charges while he runs
test("the charge: a tap is the jump; held, it opens the near roofs then the high ones; let go with nothing ahead, the great leap",function()
	assert(Leap.charge(0)==0 and Leap.charge(Leap.TAP)==0 and Leap.charge(Leap.FULL)==1 and Leap.charge(9)==1,"the charge's two ends")
	assert(Leap.TAP<=.15,"a tap waits too long for its jump")
	local near_,low=Leap.reach(0);local far,high=Leap.reach(1)
	assert(near_<far and low<high and far==Leap.REACH and high==Leap.UP,"the charge does not open the targets")
	-- behind a low roof, a high one: the low one first, held longer the high one
	local from=O+Vector3.new(0,0,100)
	local pts={{kind="roof",at=from+Vector3.new(22,12,0)},{kind="roof",at=from+Vector3.new(44,Leap.UP-2,0)}}
	local first=Leap.rank(pts,from,Vector3.xAxis,.05)
	assert(#first==1 and first[1].at==pts[1].at,"a small charge reaches the high roof")
	assert(Leap.rank(pts,from,Vector3.xAxis,1)[1].at==pts[2].at,"charged full, the low roof wins")
	-- the great leap: higher with the charge, his run carried on
	local small,big=Leap.free(Vector3.xAxis,36,0),Leap.free(Vector3.xAxis,36,1)
	local g=140 -- (the village's: Server/Main)
	assert(small.Y^2/(2*g)>16 and big.Y^2/(2*g)>=40,string.format("the great leap: %.0f to %.0f studs high",small.Y^2/(2*g),big.Y^2/(2*g)))
	assert(small.X>=36 and big.X>small.X and Leap.free(nil,0,1).X==0,"his run is not carried")
end)

-- The frames of a leap, with a body of stand-ins (no roof about: the village's
-- folder is not there): what each press and release gives.
test("frame by frame: pressed he gathers, running or not; a tap: jump; held and let go: the great leap; pressed in the air, he lands charging",function()
	local l=Leap.new()
	l.showMark=function() end;l.watch=function(self) self.perches=self.perches or {} end
	local hum={HipHeight=2,ChangeState=function() end}
	local root={Size=Vector3.new(2,2,1),Position=O+Vector3.new(0,3,0),AssemblyLinearVelocity=Vector3.new(36,0,0),CFrame=H.C and H.C.new(0,3,0) or nil}
	local function frame(now,held,grounded,more)
		local f={now=now,held=held,grounded=grounded,move=Vector3.xAxis,speed=36,gather=true}
		for k,v in more or {} do f[k]=v end
		return l:step(1/60,"body",hum,root,f)
	end
	-- a tap
	assert(select(2,frame(1,true,true))==0,"pressed: nothing yet")
	assert(frame(1.05,true,true)=="gather","he does not gather at once")
	assert(frame(1.08,false,true)=="jump","a tap is not the jump")
	assert(frame(1.1,false,true)==nil,"twice")
	-- held while he runs
	frame(2,true,true)
	local what,c1=frame(2.3,true,true);local _,c2=frame(2.5,true,true);local _,c3=frame(4,true,true)
	assert(what=="gather" and c1>0 and c2>c1 and c3==1,"it does not charge while he runs")
	local done,v=frame(4.02,false,true)
	assert(done=="free" and v.Y==Leap.RISE[2] and v.X>36,"let go, no great leap")
	assert(l.last.rise>30 and l.last.time>1.1,"what the figure needs to know of it")
	-- once per time off the ground
	frame(4.1,true,false);assert(frame(4.6,false,false)==nil,"a second great leap in the air")
	-- pressed in the air before he lands: charging as he lands
	frame(5,true,false);frame(5.3,true,false)
	local w2,c=frame(5.35,true,true)
	assert(w2=="gather" and c>.4,"what he held in the air is lost on landing")
	-- off a roof's edge with the key held: the leap is still his
	frame(5.5,true,false)
	assert(frame(5.6,false,false)=="free","run off an edge, the leap he held is lost")
	-- struck: what he held is gone
	frame(6,false,true);frame(7,true,true);frame(7.4,true,true)
	assert(frame(7.41,true,true,{gather=false})==nil and frame(7.42,false,true)==nil,"struck, he keeps his charge")
end)

-- (Client/HubBody) the flight is the parkour leap stretched over it; the
-- landing a crouch on a tree's top, a roll on a roof he runs on; the others
-- see it by his pose (Server/Hub: lunge)
test("the body in the flight: the leap over its time, the crouch or the roll on landing, the others see it",function()
	local Authored=H.load("Client/AuthoredMotion")
	local Body=H.load("Client/HubBody")
	local b=Body.new(Authored);b.kit="Leaf"
	local function frame(f)
		f.dt=f.dt or 1/60;f.kit="Leaf";f.vy=f.vy or 0
		if f.grounded==nil then f.grounded=true end
		return Body.choose(b,f)
	end
	frame({now=1,speed=0})
	local mid=frame({now=1.4,speed=40,vy=10,grounded=false,lungeAt=1,lungeTime=.8})
	assert(mid.move=="Parkour.Leap","in the flight: "..tostring(mid.move))
	assert(math.abs(mid.t-.5*Authored.length(Body.clipName(Authored,"Leaf","Parkour.Leap")))<.05,"the leap is not stretched over the flight")
	local land=frame({now=1.81,speed=0,vy=-2,grounded=true,lungeAt=1,lungeTime=.8})
	assert(land.move=="Parkour.Fly.LandSquat","on a tree's top: "..tostring(land.move))
	frame({now=3,speed=0});frame({now=3.4,speed=40,vy=5,grounded=false,lungeAt=3,lungeTime=.6})
	assert(frame({now=3.61,speed=Body.ROLL_MOVING+2,vy=-2,grounded=true,lungeAt=3,lungeTime=.6}).move=="Parkour.Fly.Roll","on a roof, running: no roll")
	local w={}
	local facts=Body.crowdFacts(w,5,1/60,Vector3.new(30,8,0),false,"lunge",1,"Leaf")
	assert(facts.lungeAt==5,"the others do not see the leap")
	local Hub=H.load("Server/Hub")
	assert(Hub.POSES.lunge,"the server does not pass the leap on")
end)

-- The village of the plan, built headless (Server/Hub), and the targets the
-- leap finds in it.
local Hub=H.load("Server/Hub")
local folder
test("every tree has a perch at its crown's top, unseen and solid; the leap finds every roof and every tree's top",function()
	local mode=Config.Hub.Layout
	Config.Hub.Layout="konoha2"
	Hub.folder=nil;Hub.built=false
	local root=Instance.new("Folder")
	folder=Hub.build(root)
	Config.Hub.Layout=mode
	local trees,perches=0,0
	-- (21/12) the high road's own: each giant's lookout and each branch
	local giants=0
	for _,d in folder:GetDescendants() do
		if d:IsA("BasePart") and d.Name=="Tree" then
			trees+=1
			local perch=d.Parent:FindFirstChild("Perch")
			assert(perch and perch:GetAttribute("NinjaPerch")=="tree","a tree without its perch")
			assert(perch.Transparency==1 and perch.CanCollide and perch.CanQuery,"the perch is seen or not solid")
			local trunkTop=d.CFrame.Position.Y+d.Size.Y/2
			local perchTop=perch.CFrame.Position.Y+perch.Size.Y/2
			-- the crown's top: a little over a third higher than the trunk
			assert(math.abs(perchTop-(d.CFrame.Position.Y-d.Size.Y/2+d.Size.Y*Hub.PERCH_TOP))<.3*(HubMap.Scale or 1)+.01,"the perch is not at the crown's top")
			assert(perchTop>trunkTop,"the perch under the trunk's top")
		end
		if d:GetAttribute("NinjaPerch")=="giant" then giants+=1 elseif d:GetAttribute("NinjaPerch")~=nil then perches+=1 end
	end
	assert(trees>100 and perches==trees,"trees "..trees..", perches "..perches)
	assert(giants==#Hub.GIANTS+#Hub.GIANT_BRANCHES,"the high road's landings: "..giants)
	local targets=Leap.collect(folder)
	local roofs,tops=0,0
	for _,t in targets do if t.kind=="roof" then roofs+=1 else tops+=1 end end
	local buildings=#folder:FindFirstChild("Buildings"):GetChildren()
	assert(roofs>=buildings,"roofs "..roofs.." of "..buildings.." buildings")
	assert(tops==trees+giants,"tree tops "..tops.." for "..trees.." trees and "..giants.." landings of the high road")
	print(string.format("  %d roofs, %d tree tops",roofs,tops))
end)

-- (pure) a roof's corners and the gap between two targets (flat studs).
local function corners(r)
	local out={}
	for _,s in {{1,1},{1,-1},{-1,-1},{-1,1}} do table.insert(out,r.at+r.right*(s[1]*r.hx)+r.back*(s[2]*r.hz)) end
	return out
end
local function toRect(p,r)
	local d=p-r.at
	local x,z=d:Dot(r.right),d:Dot(r.back)
	local cx,cz=math.clamp(x,-r.hx,r.hx),math.clamp(z,-r.hz,r.hz)
	return math.sqrt((x-cx)^2+(z-cz)^2)
end
local function gap(a,b)
	if a.kind~="roof" and b.kind~="roof" then return Vector3.new(a.at.X-b.at.X,0,a.at.Z-b.at.Z).Magnitude end
	if a.kind~="roof" then return toRect(a.at,b) end
	if b.kind~="roof" then return toRect(b.at,a) end
	local best=math.huge
	for _,c in corners(a) do best=math.min(best,toRect(c,b)) end
	for _,c in corners(b) do best=math.min(best,toRect(c,a)) end
	return best
end
-- The targets joined by a leap: in reach (landing INSET inside a roof), not
-- higher than UP, not lower than DOWN, the same side of the edges.
local function graph(targets)
	local links={}
	for i,a in targets do
		links[i]={}
		for j,b in targets do
			if i~=j and Leap.zone(a.at)==Leap.zone(b.at) then
				local up=b.at.Y-a.at.Y
				local need=gap(a,b)+(if b.kind=="roof" then Leap.INSET else 0)
				if need<=Leap.REACH and up<=Leap.UP and up>=-Leap.DOWN then table.insert(links[i],j) end
			end
		end
	end
	return links
end
local function reach(links,from)
	local seen={[from]=0}
	local queue={from}
	while #queue>0 do
		local i=table.remove(queue,1)
		for _,j in links[i] do if seen[j]==nil then seen[j]=seen[i]+1;table.insert(queue,j) end end
	end
	return seen
end
local function nearest(targets,at,kind)
	local best,bestD=nil,math.huge
	for i,t in targets do
		if (kind==nil or t.kind==kind) then
			local d=Vector3.new(t.at.X-at.X,0,t.at.Z-at.Z).Magnitude
			if d<bestD then best,bestD=i,d end
		end
	end
	return best,bestD
end

test("by the leap: across Konoha from the gate to the Hokage faces on its roofs, through the forest on its trees, without the ground",function()
	local targets=Leap.collect(folder)
	local links=graph(targets)
	local S=HubMap.Scale or 1
	-- the village: the roof nearest the gate, to the roof nearest the faces
	local gate=nearest(targets,O+HubMap.Spawns.gate.at,"roof")
	local facesAt
	for _,p in HubMap.Places do if p.id=="Faces" then facesAt=O+p.at end end
	local faces=nearest(targets,facesAt,"roof")
	local seen=reach(links,gate)
	assert(seen[faces],"no way by the roofs from the gate to the Hokage faces")
	-- most of the village's roofs are on the way
	local roofs,joined=0,0
	for i,t in targets do if t.kind=="roof" and Leap.zone(t.at)=="village" then roofs+=1;if seen[i] then joined+=1 end end end
	assert(joined>=roofs*.85,string.format("the leaps join %d of the village's %d roofs",joined,roofs))
	-- the forest: from the tree nearest where a new player appears to the one nearest the gate
	local first=nearest(targets,O+HubMap.Spawns.forest.at,"tree")
	local last=nearest(targets,O+HubMap.Forest.gate,"tree")
	local woods=reach(links,first)
	assert(Leap.zone(targets[first].at)=="forest" and seen[first]==nil,"the forest's trees joined to the village's roofs")
	assert(woods[last],"no way through the forest on its trees")
	print(string.format("  village: %d of %d roofs joined, %d leaps from the gate to the faces; forest: %d leaps through the trees (scale %.1f)",
		joined,roofs,seen[faces],woods[last],S))
end)

-- (19/12, passe 5, HUB-002; François: « rien à faire ») by each master, his
-- training post: his four techniques on it in the drill's time pay his kit
test("a training post by each master, on his floor, in nothing solid; the drill: four techniques, each once, in time",function()
	local holder=Instance.new("Folder");holder.Name="Masters";holder.Parent=folder
	Hub.folder=folder
	local n=Hub.placePosts(holder)
	local masters=0
	for _ in HubMap.Masters do masters+=1 end
	assert(n==masters,"posts "..n.." for "..masters.." masters")
	local solids={}
	for _,d in folder:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d.Size.Magnitude>1 and d.Name~="Dummy" then table.insert(solids,d) end
	end
	local S=HubMap.Scale or 1
	for id,spot in HubMap.Masters do
		local model=holder.Posts:FindFirstChild("TrainingPost_"..id)
		local log=model and model:FindFirstChild("Dummy")
		assert(log and log:GetAttribute("NinjaPost")==id and log.CanCollide,id..": no post to strike")
		local foot=log.CFrame.Position-Vector3.new(0,log.Size.Y/2,0)
		local from=O+spot.at
		local high=math.abs(foot.Y-from.Y)>=.7
		-- a master up on a deck: his post at its foot
		if high then assert(spot.at.Y>4 and math.abs(foot.Y-O.Y)<.7,id..": the post is not on his floor nor at its foot") end
		assert(Vector3.new(foot.X-from.X,0,foot.Z-from.Z).Magnitude<=(if high then 17 else 10)*S,id..": the post is far from him")
		for _,p in solids do
			local l=p.CFrame:PointToObjectSpace(foot+Vector3.new(0,3,0))
			assert(not (math.abs(l.X)<p.Size.X/2 and math.abs(l.Y)<p.Size.Y/2 and math.abs(l.Z)<p.Size.Z/2),id..": the post stands in "..p:GetFullName())
		end
	end
	-- the drill
	local Solo=H.load("Shared/Solo")
	local d,what=Solo.drillHit(nil,"Leaf","Tech1",0)
	assert(what=="start" and d.count==1,"the first")
	d,what=Solo.drillHit(d,"Leaf","Tech1",1);assert(what=="again" and d.count==1,"the same twice counts")
	d,what=Solo.drillHit(d,"Leaf","Tech2",2);assert(what=="hit" and d.count==2,"the second")
	d,what=Solo.drillHit(d,"Lion","Tech3",3);assert(what=="start" and d.count==1,"another post goes on with this one's")
	d=Solo.drillHit(nil,"Leaf","Tech1",0);d=Solo.drillHit(d,"Leaf","Tech2",1);d=Solo.drillHit(d,"Leaf","Tech3",2)
	assert(Solo.drillLeft(d,2)==Solo.Drill.time-2,"its time")
	local late
	late,what=Solo.drillHit(d,"Leaf","Tech4",Solo.Drill.time+1);assert(what=="start" and late.count==1,"done after its time")
	local done
	done,what=Solo.drillHit(d,"Leaf","Tech4",3);assert(what=="done" and done==nil,"four in time are not the drill")
	local r=Solo.new()
	local out=Solo.record(r,10,"drill",{})
	assert(out.paid==Solo.Gain.Drill and r.earned==Solo.Gain.Drill,"the drill does not pay")
	assert(Solo.valid(r),"the record after a drill")
	local Schema=H.load("Server/ProfileSchema")
	local profile={}
	assert(pcall(Schema.Commands.soloRecord,profile,{day=10,kind="drill"}),"the profile refuses a drill")
end)

-- (19/12, audit F5) the flight swept with the body's box: a top met coming
-- down is landed on, a side stops him; a small house's ridge (6.8 over its
-- box) is a roof; the box is the body's, feet to head
test("the flight's contacts: a top coming down is a landing, a side or a top going up stops him; the ridge counts",function()
	local up={Normal=Vector3.new(0,1,0)}
	local side={Normal=Vector3.new(1,0,0)}
	assert(Leap.contact(nil,-5)==nil,"nothing met")
	assert(Leap.contact(up,-3)=="land","a roof coming down")
	assert(Leap.contact(up,4)=="stop","a top met going up (under an eave)")
	assert(Leap.contact(side,-3)=="stop","a wall")
	assert(Leap.ROOF_ABOVE>=6.8+.5,"a small house's ridge is refused: "..Leap.ROOF_ABOVE)
	local centre,size=Leap.box(Vector3.new(0,13,0),3)
	assert(math.abs(centre.Y-size.Y/2-10.3)<1e-6 and math.abs(centre.Y+size.Y/2-(13+Leap.HEAD))<1e-6,"feet to head")
end)

print(string.format("NinjaDuel chakra leap in Konoha: %d PASS",passed))
