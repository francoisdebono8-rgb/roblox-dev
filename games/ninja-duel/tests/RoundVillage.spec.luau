-- The round village's people, fights and things to do (23/12, DEV, the
-- playtest: masters in the walls, one 44 studs up, fights starting under an
-- awning, a map of streets that are gone): Shared/RoundVillage against the
-- houses, trees and water of the ANIMATEUR's own data (Shared/KonohaKK1,
-- KonohaKK1Ground). Headless: what it looks like is a Studio check. Run with
-- NINJA_ROUND=on (tests/run.sh): the switch is read when modules load.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim;H.envBase.Vector2=roblox.Vector2
local Vector3,Vector2,CFrame=roblox.Vector3,roblox.Vector2,roblox.CFrame
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local Round=H.load("Shared/RoundVillage")
local HubMap=H.load("Shared/HubMap")
local KK1=H.load("Shared/KonohaKK1")
local Ground=H.load("Shared/KonohaKK1Ground")
local O=HubMap.Origin

-- the houses (their boxes' sizes read in Studio), the trunks, the buildings
local BASE={KH0={29,24},KH1={31,24},KH2={27,24},KH3={32,26},KH4={33,26},KH5={32,26},KShop0={31,27},KShop1={31,27},
	KPolice={69,49},KKHosp_Body={150,60},KKAcad_Drum={72,72},KKAcad_Wings={156,34},KKage_Drum={136,136}}
local houses,trunks={}, {}
for _,p in KK1.placed do
	local name,cf,sx,sy=p[1],p[2],p[3] or 1,p[4] or 1
	local base=BASE[name] or BASE[string.match(name,"^KH%d") or ""]
	if base then table.insert(houses,{name=name,cf=cf,w=base[1]*sx/2,d=base[2]*sy/2,levels=tonumber(string.match(name,"_(%d)$"))}) end
	if string.sub(name,1,5)=="KTree" then table.insert(trunks,cf.Position) end
end
local rows={}
for i,row in Ground.rows do rows[i]=Ground.decode(row) end
local function ground(x,z)
	local i=math.floor((x-Ground.X0)/Ground.CELL)+1
	local j=math.floor((z-Ground.Z0)/Ground.CELL)+1
	return rows[i] and rows[i][j] or "."
end
-- What a body of half width `m` at a world point stands in, or nil.
local function inside(p,m)
	for _,h in houses do
		local l=h.cf:PointToObjectSpace(Vector3.new(p.X,h.cf.Position.Y,p.Z))
		if math.abs(l.X)<h.w+m and math.abs(l.Z)<h.d+m then return h.name end
	end
	for _,t in trunks do if (Vector3.new(t.X,0,t.Z)-Vector3.new(p.X,0,p.Z)).Magnitude<1.6+m then return "a tree" end end
	local g=ground(p.X,p.Z)
	if g=="w" then return "the water" elseif g=="." then return "nothing (off the ground)" end
	return nil
end
local function clear(what,p,m)
	local bad=inside(p,m or 1.5)
	assert(not bad,what.." is in "..tostring(bad).." at "..tostring(p))
end

test("the switch and the data: the round village is on, its houses, trees and ground are read",function()
	assert(Round.on==true and HubMap.Round==true,"run with NINJA_ROUND=on")
	assert(#houses>500 and #trunks>1300,#houses.." houses, "..#trunks.." trees")
	assert(ground(0,-2300)~="w" and ground(230,-2174)~="g","the ground's grid is not the village's")
end)

test("everyone stands on free ground at his own place: the masters, the proctor, the dummy, the market, the welcome, the residents",function()
	local seen={}
	for _,id in H.load("Shared/BetaRoster") do
		local spot=HubMap.Masters[id]
		assert(spot and spot.place and spot.line~="" and not seen[spot.place],id.." has no place of his own")
		seen[spot.place]=true
		local p=O+spot.at
		assert(math.abs(Vector3.new(spot.face.X,0,spot.face.Z).Magnitude-1)<.25,id.." faces nowhere")
		if spot.roof then
			assert(spot.at.Y>8,id.." is said to be on a roof at "..spot.at.Y)
		else
			assert(math.abs(spot.at.Y-Round.GROUND)<.1,id.." is not on the ground")
			clear(id,p,3)
		end
	end
	-- on the flat roof of a house of five levels, and on the hospital's
	local up=inside(O+HubMap.Masters.Mirage.at,0)
	assert(up and string.sub(up,1,2)=="KH","the Mirage's roof is "..tostring(up))
	assert(inside(O+HubMap.Masters.Flashstep.at,0)=="KKHosp_Body","the Yellow Flash is not over the hospital")
	-- on a step of the stands (rings 41 to 58 studs from the middle, 10 studs a step)
	local g=O+HubMap.Masters.Sand.at
	local r=(Vector3.new(g.X+271,0,g.Z+2915)).Magnitude
	assert(r>43.5 and r<47 and HubMap.Masters.Sand.at.Y==20,"the Sand is not on the second step: "..r)
	clear("the proctor",O+HubMap.Proctor.at,3);clear("the dummy",O+HubMap.Training.at,3);clear("the market",O+HubMap.Market.at,1)
	for id,spot in HubMap.Welcome do clear("the welcome of "..id,O+spot.at,3) end
	for k,spot in HubMap.Spawns do if k~="forest" then clear("the arrival "..k,O+spot.at,3) end end
	for i,q in Round.Residents do clear("resident "..i,Vector3.new(q[1],0,q[2]),.6) end
end)

test("the fights: each place is free where the two start, holds them inside the wall, and says where a rogue waits",function()
	local keys={}
	assert(#HubMap.Streets>=14,"only "..#HubMap.Streets.." places")
	for _,s in HubMap.Streets do
		assert(not keys[s.key],"two places are "..s.key);keys[s.key]=s
		local c=O+s.at
		if not s.up then
			for _,side in {-1,1} do clear(s.key.."'s start",c+s.axis*side*s.start,2) end
			assert(s.start+2<=s.free and s.radius<=s.free*1.55,s.key.." starts past its open ground")
			-- its open ground really is (a sample every 15 degrees; the tree tops hang a little)
			for deg=0,345,15 do
				local a=math.rad(deg)
				for _,k in {.35,.7} do clear(s.key.." at "..deg,c+Vector3.new(math.cos(a),0,math.sin(a))*s.free*k,.5) end
			end
			assert(s.stand,s.key.." has no spot for a rogue");clear(s.key.."'s rogue",Vector3.new(s.stand[1],0,s.stand[2]),1)
		else
			assert(s.at.Y>40,"a roof at "..s.at.Y)
		end
		assert((Vector3.new(c.X,0,c.Z)-Round.CENTRE*Vector3.new(1,0,1)).Magnitude+s.radius<Round.RADIUS,s.key.." runs through the wall")
	end
	-- two fights at once never share their ground
	for a,s in keys do for b,t in keys do
		if a<b and s.up==t.up then
			local d=(Vector3.new(s.at.X,0,s.at.Z)-Vector3.new(t.at.X,0,t.at.Z)).Magnitude
			assert(d>=(s.free+t.free)*.9,a.." and "..b.." share their ground: "..d)
		end
	end end
	-- a master's own fight is one of them: the same key, so one at a time
	for id,spot in HubMap.Masters do if spot.duel then assert(keys[spot.duel.key] and keys[spot.duel.key].at==spot.duel.at,id.."'s place is not a place") end end
	assert(HubMap.Masters.Flashstep.duel.up==true,"the roof's fight can start from the street")
end)

test("the server's rules on them: a master's home, the rogues and thieves near where people walk, the final in the stadium",function()
	local Matches=H.load("Server/Matches")
	local Hub=H.load("Server/Hub")
	local Thugs=H.load("Server/Thugs")
	local Thieves=H.load("Server/Thieves")
	local player={UserId=5}
	local root={Position=O+HubMap.Masters.Legion.at+Vector3.new(4,3,0)}
	local was,built=Hub.bodies,Hub.built
	Hub.built=true
	Hub.bodies={[player]={character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end}}}
	local site=Matches.villageSite(player,"Legion")
	assert(site and site.key=="Legion" and site.start==22,"no fight at the ramen stand")
	root.Position=O+Vector3.new(-159,3,-2928+2400)
	assert(Matches.villageSite(player,"Flashstep")==nil,"the roof's fight from the street")
	root.Position=O+HubMap.Masters.Flashstep.at+Vector3.new(0,3,6)
	site=Matches.villageSite(player,"Flashstep")
	assert(site and site.key=="HospitalRoof" and math.abs(site.origin.Y-75.6)<.1,"no fight on the roof")
	Hub.bodies,Hub.built=was,built
	local spots=Thugs.spots(HubMap.Streets,20)
	for _,s in spots do assert(not s.far and not s.up,"a rogue waits at "..s.key) end
	assert(#spots>=8,"only "..#spots.." places for rogues")
	local cf=Thugs.standAt(spots[1])
	assert(math.abs(cf.Position.X-spots[1].stand[1])<.01,"a rogue out of his spot")
	for k=1,12 do
		local s=Thieves.hideout(HubMap.Streets,nil,{},Thieves.FAR,function(n) return (k-1)%n+1 end)
		assert(s and not s.far and not s.up,"a thief hides at "..tostring(s and s.key))
	end
	local Story=H.load("Shared/Story")
	local at,face=Story.spot(HubMap.Scale)
	local d=Story.site(HubMap.Scale)
	assert(d.place=="THE STADIUM" and d.radius<=38 and d.final==true,"the final is not in the stadium")
	assert((at-d.at).Magnitude<d.radius and face:Dot(d.at-at)>0,"its host is not in his ring, facing it")
	assert(Matches.grounded({key="x",origin=O}).origin==O,"a site moved with no ground to read")
end)

test("the things to do: the race on the real roofs, its post in the street; the boards across the training grounds",function()
	local Solo=H.load("Shared/Solo")
	assert(#Solo.Race.rings==10,"ten rings")
	for i,r in Round.Race.rings do
		local p=Vector3.new(r[1],0,r[3])
		local over=nil
		for _,h in houses do
			local l=h.cf:PointToObjectSpace(Vector3.new(p.X,h.cf.Position.Y,p.Z))
			if math.abs(l.X)<h.w-1 and math.abs(l.Z)<h.d-1 then over=h end
		end
		assert(over,"ring "..i.." is over no house")
		assert(over.levels and math.abs(over.levels*11-r[2])<1.5,"ring "..i.." at "..r[2].." over "..over.name)
		local w=Solo.ring(i)
		assert(math.abs(w.X-r[1])<.05 and math.abs(w.Z-r[3])<.05 and w.Y>r[2]+2,"ring "..i.." lost its place")
		if i>1 then
			local q=Round.Race.rings[i-1]
			assert(Vector2.new(q[1]-r[1],q[3]-r[3]).Magnitude<90,"ring "..i.." is too far")
		end
	end
	clear("the start post",Solo.startPost(),4)
	assert(math.abs(Solo.startPost().Y-Round.GROUND)<.1,"the post is not on the ground")
	clear("the targets' mark",Solo.targetsMark(),3)
	for i=1,#Solo.Targets.boards do
		local b=Solo.board(i);clear("board "..i,b,1)
		local d=(Vector3.new(b.X,0,b.Z)-Solo.targetsMark()*Vector3.new(1,0,1)).Magnitude
		assert(d>20 and d<Solo.Targets.range,"board "..i.." at "..d)
	end
end)

test("the passers-by: every walk on open ground from end to end; the ones who stay; a fight sends them back",function()
	local Folk=H.load("Client/KonohaFolkFX")
	local routes=Folk.lanes(Round.Lanes,Folk.ROUND_WALKERS)
	assert(#routes==Folk.ROUND_WALKERS and #routes>30,#routes.." walks")
	for _,r in routes do
		local n=math.ceil((r.b-r.a).Magnitude/4)
		assert(n>=12,r.street.." is too short")
		for k=0,n do clear(r.street,r.a:Lerp(r.b,k/n),1) end
		local at,dir,moving=Folk.at(r,3,7.8)
		assert(at and math.abs(dir.Magnitude-1)<1e-3 and type(moving)=="boolean")
	end
	local still=Folk.residents(Round.Residents)
	assert(#still==#Round.Residents)
	for _,r in still do local at,dir,moving=Folk.at(r,12,7.8);assert(at==r.a and moving==false and math.abs(dir.Magnitude-1)<1e-3) end
	local at,look=Folk.giveWay(Vector3.new(3,0,0),{Vector3.new(0,5,0)})
	assert(at and math.abs(at.X-Folk.CLEAR)<1e-3 and look.X<-.99,"a passer-by stays in the blows")
	assert(Folk.giveWay(Vector3.new(40,0,0),{Vector3.new(0,5,0)})==nil,"a passer-by far away moved")
end)

test("the map: the whole village in its frame, each master and thing to do on it, a name wherever he is",function()
	local Map=H.load("Client/MiniMap")
	local L=Round.layout({})
	local ids,masters={}, {}
	for _,p in L.Pois do
		assert(not ids[p.id],"two places are "..p.id);ids[p.id]=true
		local q=L.toMap(p.at.X,p.at.Y)
		assert(q.X>0 and q.X<1 and q.Y>0 and q.Y<1,p.id.." off the map")
		if p.master then masters[p.master]=p end
	end
	for id,spot in HubMap.Masters do
		local p=masters[id]
		assert(p and (Vector2.new(spot.at.X,spot.at.Z)-p.at).Magnitude<12,id.." is not where the map says")
	end
	local todo=Map.todoList()
	assert(#todo==4,"things to do: "..#todo)
	assert(Map.nearest(-22,-356,60).id=="Ichiraku","the nearest place to the ramen stand")
	assert(L.districtAt(0,100).name=="THE CROSSROADS","no name at the crossroads")
	for _,place in HubMap.Places do assert(place.name==string.upper(place.name),place.name) end
	assert(HubMap.placeAt(O+HubMap.Masters.Flashstep.at+Vector3.new(0,3,0)).id=="Rooftops","the roof has no name of its own")
	assert(HubMap.placeAt(Vector3.new(-159,3,-2884)).id=="Hospital","the roof's name in the street")
end)

test("a body on its floor: sunk, floating, right",function()
	local F=H.load("Shared/Footing")
	assert(F.shift(3,2.5)==2.5 and F.shift(47.1,2.5)==-41.6 and F.shift(5.5,2.5)==0 and F.shift(5.4,2.5)==0,"the shift")
	assert(F.shift(3,nil)==0,"a body moved with no floor read")
end)
print("NinjaDuel round village: "..passed.." PASS")
