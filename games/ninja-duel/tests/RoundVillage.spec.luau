-- Who and what stands where in François's village v2 (23/12, DEV:
-- Shared/RoundVillage) against his own village: his houses (Shared/KonohaV2)
-- and the free ground measured in its geometry as it stands today (docs/reports/
-- village/konoha-v4-2026-12-24/, tools/village/konoha_v4_measure.py: to run again
-- each time the map changes, the first test says so).
-- Headless: what it looks like is a Studio check. Run with NINJA_ROUND=on
-- (tests/run.sh): the switch is read when modules load.
local H=require("./Harness")
local fs=require("@lune/fs")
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
local V2=H.load("Shared/KonohaV2")
local O=HubMap.Origin
local C=Round.CENTRE

-- his houses: the box that stops a body (Server/District.buildV2)
local houses={}
for _,h in V2.houses do
	-- (24/12) those under a bigger place gave way to it (Server/District.buildV2)
	if table.find(V2.clear or {},h[16]) then continue end
	local cf=CFrame.new(C.X,.3,C.Z)*CFrame.new(h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9],h[10],h[11],h[12])
	table.insert(houses,{name=h[16],cf=cf,w=h[13]/2,d=h[15]/2,top=cf.Position.Y+h[14]/2})
end
-- the ground, 4 studs a cell: # something stands there, w water, s a street, . open, o outside the wall,
-- b an arched bridge
local CELL=4
local rows={}
for _,line in string.split(fs.readFile("docs/reports/village/konoha-v4-2026-12-24/sol_libre.txt"),"\n") do
	if line~="" then
		local row={}
		for n,ch in string.gmatch(line,"(%d*)([#ws%.ob])") do for _=1,tonumber(n) or 1 do table.insert(row,ch) end end
		table.insert(rows,row)
	end
end
local function ground(x,z)
	local i,j=math.floor((x+900)/CELL)+1,math.floor((z-C.Z+900)/CELL)+1
	return rows[j] and rows[j][i] or "o"
end
local function houseAt(p,m)
	for _,h in houses do
		local l=h.cf:PointToObjectSpace(Vector3.new(p.X,h.cf.Position.Y,p.Z))
		if math.abs(l.X)<h.w+m and math.abs(l.Z)<h.d+m then return h end
	end
	return nil
end
-- What a body of half width `m` at a world point stands in, or nil (`wet`: the water will do).
local function inside(p,m,wet)
	local h=houseAt(p,m)
	if h then return h.name end
	for _,dx in {-m,0,m} do for _,dz in {-m,0,m} do
		local g=ground(p.X+dx,p.Z+dz)
		if g=="#" then return "a wall or a trunk" elseif g=="o" then return "nothing (outside the wall)" elseif g=="b" then return "an arched bridge" end
	end end
	if not wet and ground(p.X,p.Z)=="w" then return "the water" end
	return nil
end
local function clear(what,p,m,wet)
	local bad=inside(p,m or 1.5,wet)
	assert(not bad,what.." is in "..tostring(bad).." at "..tostring(p))
end

local serde=require("@lune/serde")
local Roofs=serde.decode("json",fs.readFile("docs/reports/village/konoha-v4-2026-12-24/toits.json"))
-- Three words for a circle: how much of its open ground is taken, by what is thin (a trunk, a post, a grove).
local function taken(c,r)
	local n,bad=0,0
	for x=-r,r,CELL do for z=-r,r,CELL do
		if x*x+z*z<=r*r then n+=1;if ground(c.X+x,c.Z+z)=="#" then bad+=1 end end
	end end
	return bad/n
end

test("the switch and the data: his village's places are on, his houses and his ground are read, as the map stands today",function()
	assert(Round.on==true and HubMap.Round==true,"run with NINJA_ROUND=on")
	assert(#houses>=240 and #rows==450 and #rows[1]==450,#houses.." houses, "..#rows.." rows")
	-- (27/12: two duels stood in a building and in a tree for three days, this test read the ground of the 23rd)
	for file,was in Roofs.measured do
		assert(serde.hash("sha256",fs.readFile(file))==was,file.." has changed: run python3 tools/village/konoha_v4_measure.py, then this test")
	end
	assert(ground(0,-2700)=="s" and ground(-293,-2640)=="w" and ground(0,-3624)=="#" and ground(-880,-3780)=="o","the ground's grid is not his village's")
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
			assert(spot.at.Y>20,id.." is said to be on a roof at "..spot.at.Y)
		else
			assert(math.abs(spot.at.Y-Round.GROUND)<.1,id.." is not on the ground")
			clear(id,p,3)
		end
	end
	-- on the flat roof of a house by the crossroads, and on the hospital's terrace (what is under him there and the
	-- room he has: toits.json)
	local M=HubMap.Masters
	local up=houseAt(O+M.Mirage.at,-8)
	assert(up and math.abs(up.top+.3-M.Mirage.at.Y)<.5,"the Mirage is on no flat roof")
	local his,ring=Roofs.roofs.Flashstep,Roofs.roofs.HospitalRoof
	assert(his and math.abs(his.y-M.Flashstep.at.Y)<.05 and his.free>=5,"the Yellow Flash does not stand on the hospital's roof")
	assert(ring and math.abs(ring.y-M.Flashstep.duel.at.Y)<.05 and ring.free>=M.Flashstep.duel.radius,"his ring is not on that roof, or something stands in it")
	-- out of their own fights' rings: one of them on screen, not two
	for id,spot in M do
		if spot.duel then
			local d=Vector3.new(spot.at.X-spot.duel.at.X,0,spot.at.Z-spot.duel.at.Z).Magnitude
			assert(d>spot.duel.radius,id.." stands in his ring: "..d)
			assert(d<spot.duel.radius+48,id.." is too far from his ring to start it: "..d)
		end
	end
	clear("the proctor",O+HubMap.Proctor.at,3);clear("the dummy",O+HubMap.Training.at,3);clear("the market",O+HubMap.Market.at,1)
	for id,spot in HubMap.Welcome do clear("the welcome of "..id,O+spot.at,3) end
	clear("the arrival from a duel",O+HubMap.Spawns.hall.at,8)
	-- those at a counter or a door stand right by it: in no house, inside the wall
	for i,q in Round.Residents do
		local p=Vector3.new(q[1],0,q[2])
		assert(not houseAt(p,0),"resident "..i.." is in a house")
		assert(ground(q[1]-q[3]*4,q[2]-q[4]*4)~="#" or ground(q[1]+q[3]*4,q[2]+q[4]*4)~="#" or ground(q[1],q[2])~="#","resident "..i.." is in a wall")
	end
	-- no house of his gives way to anyone (Server/District.buildV2)
	for id,spot in M do if not spot.roof then assert(not houseAt(O+spot.at,3),id.." makes a house give way") end end
end)

test("the fights: each place is free where the two start, holds them inside the wall, and says where a rogue waits",function()
	local keys={}
	assert(#HubMap.Streets>=20,"only "..#HubMap.Streets.." places")
	for _,s in HubMap.Streets do
		assert(not keys[s.key],"two places are "..s.key);keys[s.key]=s
		local c=O+s.at
		if not s.up then
			for _,side in {-1,1} do clear(s.key.."'s start",c+s.axis*side*s.start,3,s.water) end
			-- nothing between the two of them, a body's width on each side
			for k=-10,10 do clear("between the two at "..s.key,c+s.axis*s.start*k/10,3,true) end
			assert(s.start+2<=s.free and s.radius<=s.free*1.6,s.key.." starts past its open ground")
			-- its open ground really is: no house in it, and what is thin takes little of it
			for deg=0,345,15 do
				local a=math.rad(deg)
				for _,k in {.35,.7,.95} do
					local p=c+Vector3.new(math.cos(a),0,math.sin(a))*s.free*k
					assert(not houseAt(p,0),s.key.." has a house at "..deg)
				end
			end
			assert(taken(c,s.free)<.1,string.format("%s: %d %% of its ground is taken",s.key,taken(c,s.free)*100))
			assert(s.stand,s.key.." has no spot for a rogue");clear(s.key.."'s rogue",Vector3.new(s.stand[1],0,s.stand[2]),1)
			assert((Vector3.new(s.stand[1],0,s.stand[2])-c*Vector3.new(1,0,1)).Magnitude<s.radius+12,s.key.."'s rogue waits far from it")
		else
			local roof=Roofs.roofs[s.key]
			assert(s.at.Y>40 and roof and math.abs(roof.y-s.at.Y)<.05 and roof.free>=s.radius and s.start+4<=s.radius,s.key.." is on no roof, or something stands in it")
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
	assert(site and site.key=="Legion" and site.start==20,"no fight at the ramen stand")
	root.Position=Vector3.new(O.X+HubMap.Masters.Flashstep.at.X+20,3,-3420)
	assert(Matches.villageSite(player,"Flashstep")==nil,"the roof's fight from the street")
	root.Position=O+HubMap.Masters.Flashstep.at+Vector3.new(0,3,6)
	site=Matches.villageSite(player,"Flashstep")
	assert(site and site.key=="HospitalRoof" and math.abs(site.origin.Y-81.5)<.1,"no fight on the hospital's roof")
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
	assert(d.place=="THE STADIUM" and d.radius<=52 and d.final==true,"the final is not in the stadium")
	-- the duel arena stands there (Server/District.arenaV4, KonohaV2.arena: 79.8 studs round inside at .55): the ring
	-- in its middle, on its floor (.95), the host and the way back out by its gate, the two who fight set down inside
	local c=O+d.at
	local A=V2.arena
	assert(math.abs(c.X-A.x)<1 and math.abs(c.Z-(C.Z-A.y))<1 and d.radius<145*A.scale-10 and math.abs(d.at.Y-.95)<.01,"the ring is not in the arena's middle")
	clear("the final",c,3);clear("the final's host",O+at,2);clear("the way back from the final",O+d.back.at,3)
	assert((O+at-c).Magnitude>145*A.scale+2+18*A.scale+5 and (d.back.at-at).Magnitude<30,"its host is in the arena's wall, or the way back is far from him")
	assert((face-at).Magnitude>5 and (face-at).Magnitude<80,"he looks at nothing near")
	assert(Matches.grounded({key="x",origin=O}).origin==O,"a site moved with no ground to read")
	-- a ring with a pond in a corner stays on its street; in the lake it stands on the water
	local function pond(cx,r) return function(p) return if (p.X-cx)^2+p.Z^2<r*r then 1.1 else .3 end end
	assert(Matches.level(Vector3.new(0,.3,0),50,pond(20,26))==.3 and Matches.level(Vector3.new(0,.3,0),50,pond(0,40))==1.1,"the height of a ring")
	assert(Matches.level(Vector3.new(0,.3,0),50,function() return nil end)==nil and Matches.level(Vector3.new(0,56.3,0),21,function() return .3 end)==nil,"a height made up")
end)

test("the training's wall to run up: a house inside the ring, never one of the clearing's trees",function()
	local Tutorial=H.load("Server/Tutorial")
	local wall={GetAttribute=function(_,n) return n=="NinjaWall" end}
	-- trunks {x, z, radius} and one house's front, a plane at x from z0 to z1
	local function world(trunks,front)
		return function(_,from,reach)
			local len=reach.Magnitude
			local dir,best=reach/len,nil
			local function hit(d,n) if d>0 and d<=len and (not best or d<best.Distance) then best={Instance=wall,Distance=d,Normal=n} end end
			for _,t in trunks do
				local o=Vector3.new(t[1]-from.X,0,t[2]-from.Z)
				local along=o:Dot(dir)
				local off=(o-dir*along).Magnitude
				if along>0 and off<t[3] then
					local d=along-math.sqrt(t[3]^2-off^2)
					hit(d,(from+dir*d-Vector3.new(t[1],from.Y,t[2])).Unit)
				end
			end
			if front and dir.X>1e-6 then
				local d=(front[1]-from.X)/dir.X
				local z=from.Z+dir.Z*d
				if z>=front[2] and z<=front[3] then hit(d,Vector3.new(-1,0,0)) end
			end
			return best
		end
	end
	local s={origin=Vector3.new(0,0,0),radius=46,combat={rayParams=function() return {} end}}
	local was=H.workspace.Raycast
	local ok,err=pcall(function()
		H.workspace.Raycast=world({{27,0,3.3},{0,30,3.3},{-20,-20,3.3}},{38,-40,40})
		local w=Tutorial.wallNear(s)
		assert(w and w.dir.X>.7 and w.distance>30,"the lesson's wall is a tree")
		-- in the open, with trees alone, the lesson is left out
		H.workspace.Raycast=world({{27,0,3.3},{0,30,3.3},{-20,-20,3.3}},nil)
		assert(Tutorial.wallNear(s)==nil,"a tree for a wall")
		-- a wall too near to stand before, and one past the ring, are not it
		H.workspace.Raycast=world({},{12,-40,40});local close=Tutorial.wallNear(s)
		H.workspace.Raycast=world({},{60,-80,80});local far=Tutorial.wallNear(s)
		assert(close==nil or close.distance>=Tutorial.WALL_NEAR,"a wall at his nose");assert(far==nil,"a wall out of the ring")
	end)
	H.workspace.Raycast=was
	assert(ok,tostring(err))
	-- the training's own place has that house in its ring
	local site=HubMap.Training.duel
	local c,found=O+site.at,false
	for deg=0,350,10 do
		local d=Vector3.new(math.cos(math.rad(deg)),0,math.sin(math.rad(deg)))
		for r=Tutorial.WALL_NEAR,site.radius do if houseAt(c+d*r,0) then found=true end end
	end
	assert(found,"no wall in the training's ring")
end)

test("the things to do: the race on the real roofs, its post in the street; the boards over the river",function()
	local Solo=H.load("Shared/Solo")
	assert(#Solo.Race.rings==10,"ten rings")
	for i,r in Round.Race.rings do
		local p=Vector3.new(r[1],0,r[3])
		local over=houseAt(p,-1)
		-- the last one over the dumpling shop, no house of his list
		if i<10 then
			assert(over,"ring "..i.." is over no house")
			assert(r[2]>=over.top-.5 and r[2]<=over.top+20,"ring "..i.." at "..r[2].." over a roof of "..over.top)
		else assert(ground(p.X,p.Z)=="#" and r[2]>12,"the last ring is over nothing") end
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
		local b=Solo.board(i);clear("board "..i,b,1,true)
		local d=(Vector3.new(b.X,0,b.Z)-Solo.targetsMark()*Vector3.new(1,0,1)).Magnitude
		assert(d>20 and d<Solo.Targets.range,"board "..i.." at "..d)
	end
end)

test("the floor under the soles: over his whole village, at the height each street is seen",function()
	-- the highest of the unseen floors at a point (Server/District.floors)
	local function floor(x,z)
		local best=nil
		for _,f in Round.Floors do
			local a=math.rad(f[5])
			local dx,dz=x-f[1],z-f[2]
			local lx,lz=dx*math.cos(a)+dz*math.sin(a),-dx*math.sin(a)+dz*math.cos(a)
			local on=if f.round then math.sqrt(dx*dx+dz*dz)<=f[3]/2 else math.abs(lx)<=f[3]/2 and math.abs(lz)<=f[4]/2
			if on and (not best or f[6]>best) then best=f[6] end
		end
		return best
	end
	for x=-840,840,60 do for z=-840,840,60 do
		if x*x+z*z<850*850 then assert(floor(x,C.Z+z),"no floor at "..x..", "..(C.Z+z)) end
	end end
	for _,p in {{0,-2200},{6,-2450},{0,-2700},{0,-3200},{-400,-2898},{300,-2898}} do assert(floor(p[1],p[2])==.52,"the avenue at "..p[1]..", "..p[2]..": "..tostring(floor(p[1],p[2]))) end
	-- (02/01/2027) the road through the forest, from the gate to past where a new player comes; not the grass on both sides of it
	for z=-2060,-1190,30 do
		local mid=6.9+(z+2066.7)/883*7.4
		for _,x in {-21,0,21} do local y=floor(mid+x,z);assert(y and y>=.37 and y<=.52,"his feet under the road at "..(mid+x)..", "..z..": "..tostring(y)) end
		if z>-2000 then assert(floor(mid+26,z)==nil and floor(mid-26,z)==nil,"in the air over the grass at "..z) end
	end
	-- the river and the ponds: on the water, all along
	local P=V2.river.points
	for i=1,#P-1 do for k=0,4 do
		local x,y=P[i][1]+(P[i+1][1]-P[i][1])*k/4,P[i][2]+(P[i+1][2]-P[i][2])*k/4
		if math.sqrt(x*x+y*y)<840 then assert(floor(x,C.Z-y)==Round.WATER,"no floor on the river at "..x..", "..(C.Z-y)) end
	end end
	for _,p in V2.ponds do assert(floor(p[1],C.Z-p[2])==Round.WATER and floor(p[1]+p[3]*.8,C.Z-p[2])==Round.WATER,"a pond without its floor") end
	-- (the duel arena has its own floor, seen, over this one: nothing unseen higher in it)
	assert(floor(-393,-3444)==.3 and floor(V2.arena.x,C.Z-V2.arena.y)==.3 and floor(-150,-2540)==.3,"the arena, the training grounds")
end)

test("the passers-by: every walk on open ground from end to end; the ones who stay; a fight sends them back",function()
	local Folk=H.load("Client/KonohaFolkFX")
	local routes=Folk.lanes(Round.Lanes,Folk.ROUND_WALKERS)
	assert(#routes==Folk.ROUND_WALKERS and #routes>30,#routes.." walks")
	for _,r in routes do
		local n=math.ceil((r.b-r.a).Magnitude/4)
		assert(n>=12,r.street.." is too short")
		for k=0,n do clear(r.street,r.a:Lerp(r.b,k/n),1,true) end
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
	assert(Map.nearest(-75,-812,60).id=="Ichiraku","the nearest place to the ramen stand")
	assert(L.districtAt(0,-493).name=="THE GREAT CROSSROADS","no name at the crossroads")
	for _,place in HubMap.Places do assert(place.name==string.upper(place.name),place.name) end
	assert(HubMap.placeAt(O+HubMap.Masters.Flashstep.at+Vector3.new(0,3,0)).id=="Rooftops","the hospital's roof has no name of its own")
	assert(HubMap.placeAt(Vector3.new(0,3,-3560)).id=="Council","the roof's name in the street")
	-- the drawing itself: his houses, streets, river and places, all inside his wall
	local Shapes=H.load("Shared/RoundMap")
	assert(#Shapes.Roofs==#V2.houses-#V2.clear and #Shapes.Streets>150 and #Shapes.River>15 and #Shapes.Halls>30,"the map's shapes")
	for _,list in {Shapes.Roofs,Shapes.Halls,Shapes.Streets,Shapes.River,Shapes.Ponds,Shapes.Woods} do
		for _,r in list do assert(Vector2.new(r[1]-C.X,r[2]-C.Z).Magnitude<Shapes.Wall+4,"drawn outside the wall: "..r[1]..", "..r[2]) end
	end
end)

test("a body on its floor: sunk, floating, right",function()
	local F=H.load("Shared/Footing")
	assert(F.shift(3,2.5)==2.5 and F.shift(47.1,2.5)==-41.6 and F.shift(5.5,2.5)==0 and F.shift(5.4,2.5)==0,"the shift")
	assert(F.shift(3,nil)==0,"a body moved with no floor read")
end)
-- (23/12, seen in Studio: Roblox fills whole cells of 4 studs, his lake stood 3.7 over its banks)
test("the water of the village is brought down under the soles of who runs on it, all of it, once",function()
	H.envBase.Region3={new=function(a,b) return {lo=a,hi=b} end}
	local District=H.load("Server/District")
	-- a pond of 5 x 5 cells round (300, -2420): full to the top of its cell, one cell half empty already
	local filled,writes={},0
	for x=0,4 do for z=0,4 do filled[(292+x*4)..","..(-2432+z*4)]=1 end end
	filled["292,-2432"]=.1
	local T={}
	function T:ReadVoxelChannels(r)
		assert(r.lo.Y==0 and r.hi.Y==4,"the layer over the ground")
		assert(r.lo.X%4==0 and r.lo.Z%4==0,"on the grid")
		local L,M,S={},{},{}
		for x=1,(r.hi.X-r.lo.X)/4 do
			L[x],M[x],S[x]={{}},{{}},{{}}
			for z=1,(r.hi.Z-r.lo.Z)/4 do
				L[x][1][z]=filled[(r.lo.X+(x-1)*4)..","..(r.lo.Z+(z-1)*4)] or 0;M[x][1][z]="Air";S[x][1][z]=0
			end
		end
		return {SolidMaterial=M,SolidOccupancy=S,LiquidOccupancy=L}
	end
	function T:WriteVoxelChannels(r,_,ch)
		writes+=1
		for x,row in ch.LiquidOccupancy do for z,v in row[1] do
			local k=(r.lo.X+(x-1)*4)..","..(r.lo.Z+(z-1)*4)
			if v>0 then filled[k]=v end
		end end
	end
	local was=H.workspace.Terrain
	H.workspace.Terrain=T
	local n=District.lowerWater(C)
	assert(n==24 and writes>=1 and writes<=4,"cells lowered: "..n.." in "..writes.." writes")
	for k,v in filled do assert(v*4<=Round.WATER+1e-6,k.." still at "..v*4) end
	assert(filled["292,-2432"]==.1,"what was low stays")
	assert(District.lowerWater(C)==0,"nothing left to lower")
	H.workspace.Terrain=was
end)
-- (26/12) the village before his was built whole at every start (6 019 parts) and taken away a moment later
test("the server builds what stays round his village, nothing of the one before; every model it asks for is one the place carries",function()
	local Hub=H.load("Server/Hub")
	local District=H.load("Server/District")
	local DistrictKit=H.load("Shared/DistrictKit")
	local konoha;for _,d in DistrictKit.Districts do if d.id=="Konoha" then konoha=d end end
	Hub.folder=nil;Hub.built=false
	local f=Hub.build(roblox.Instance.new("Folder"))
	local stays={Ground=true,HubSpawn=true,Forest=true,Horizon=true,Buildings=true}
	for _,x in f:GetChildren() do assert(stays[x.Name],x.Name.." of the village before is built") end
	for name in stays do assert(f:FindFirstChild(name),"no "..name) end
	assert(#f.Buildings:GetChildren()==0,"a house of the village before")
	local parts=0;for _,d in f:GetDescendants() do if d:IsA("BasePart") then parts+=1 end end
	assert(parts>400 and parts<1200,parts.." parts")
	-- one ground under all of his village's middle, under the soles: no bed of the old river in it
	local g=f.Ground
	assert(math.abs(g.CFrame.Position.Y+g.Size.Y/2)<.01 and g.Size.X>1000 and g.Size.Z>900 and math.max(g.Size.X,g.Size.Z)<2048,"the ground: "..tostring(g.Size))
	assert(Hub.lake==nil,"the old river's water under his streets")
	local spawn=f.HubSpawn.CFrame.Position
	assert(math.abs(spawn.X)<1 and spawn.Z>C.Z+Round.RADIUS and spawn.Z<C.Z+Round.RADIUS+80,"the spawn is not before his gate: "..tostring(spawn))
	-- nobody waits up on planks: those above the street stand on his roofs
	for id,spot in HubMap.Masters do assert(spot.at.Y<2*HubMap.Scale or spot.roof,id.." would stand on nothing") end
	-- his village comes: what the forest puts inside its circle goes, the rest stays
	local gone=District.clear(f,konoha)
	assert(gone<60,gone.." things were built to be taken away")
	for name in stays do assert(f:FindFirstChild(name),name.." went with it") end
	-- (his floors, as Server/District lays them) the posts of the masters, then every model asked for by who dresses the village (Client/HubDress)
	District.floors(f,Round.Floors)
	local holder=roblox.Instance.new("Folder");holder.Name="Masters";holder.Parent=f
	assert(Hub.placePosts(holder)>=6,"no post by the masters")
	local Data=H.load("Client/HubMeshData")
	local asked={}
	for _,d in f:GetDescendants() do
		if d:IsA("Model") then
			for _,key in {"Dress","DressFallback"} do
				local name=d:GetAttribute(key)
				if name then asked[name]=true;assert(Round.Models[name],name.." is asked for, and Shared/RoundVillage.Models does not name it: build.py leaves it out of the place") end
			end
		end
	end
	for name in Round.Models do
		assert(asked[name],name.." is named and nobody asks for it")
		assert(Data[name] and #Data[name]>0,name.." is not modelled")
	end
	-- and the screens read no other
	local MeshKit=H.load("Client/MeshKit")
	for name in Data do assert((MeshKit.Data[name]~=nil)==(Round.Models[name]==true),name.." on the screens") end
	assert(MeshKit.Data.Kunai and not MeshKit.Late.Kunai,"the weapons went too")
	Hub.folder=nil;Hub.built=false
end)
-- (26/12, the OUTILLEUR's check of the week, N1: « le bandit se bat à moitié dans un tronc d'arbre », in the
-- very first fight of the game) every place of the forest where he can meet the bandit, on the forest itself
test("the first fight: wherever he meets the bandit, neither stands in a trunk, a root, a log or a rock, nothing is between them, the ring keeps clear of the giants; he is where he was",function()
	local Hub=H.load("Server/Hub")
	local Forest=H.load("Server/Forest")
	Hub.folder=nil;Hub.built=false
	local f=Hub.build(roblox.Instance.new("Folder"))
	local forest=f:FindFirstChild("Forest")
	local F=HubMap.Forest
	local bandit,gate=O+F.bandit,O+F.gate
	local all=Forest.around(forest,O+F.clearing.at,1e4)
	assert(#all>150,"only "..#all.." things stand in the forest")
	local giants={}
	for _,s in all do if s.giant then table.insert(giants,s) end end
	assert(#giants==#Hub.GIANTS*9,"the giants' trunks and roots: "..#giants)
	local Matches=H.load("Server/Matches")
	local met,before_,roots,moved,on,often,onOften,held,heldOften=0,0,0,0,0,0,0,0,0
	local roomy,small,least=0,0,math.huge
	-- (what is drawn of a tree at the floor is wider than what stops a body: its roots)
	local drawn=0;for _,s in all do if s.seen then drawn+=1;assert(s.seen.X>s.size.X and s.seen.X<18 and not s.giant,"a tree drawn "..s.seen.X.." wide") end end
	assert(drawn>=80,"the trees' roots: "..drawn)
	for x=F.x0+4,F.x1-4,10 do for z=F.z0+30,F.z1-10,10 do
		local at=O+Vector3.new(x,3,z)
		local ground=Vector3.new(at.X,O.Y,at.Z)
		if not Forest.meets(at,bandit,gate) then continue end
		local near=Forest.around(forest,at,90)
		if not Forest.free(ground,near,1.2) then continue end -- (a body cannot be there)
		met+=1
		local spot=if Forest.past(at,bandit,gate) then gate else bandit
		local landing=Forest.landingFor(at,spot,spot,O.Y+3)
		-- how it was: he landed there whatever stood there
		local was=Vector3.new(landing.X,O.Y,landing.Z)
		if not Forest.free(was,near,1.2) or not Forest.between(ground,was,near) then before_+=1 end
		if Forest.free(was,near,1.2) and not Forest.free(was,near,1.2,true) then roots+=1 end
		local set=Forest.setting(at,landing,spot,O.Y,F.clearing,near)
		assert((set.me-ground).Magnitude<.01,"carried "..(set.me-ground).Magnitude.." studs from "..tostring(at))
		assert(Forest.free(set.him,near,1.8,true),"the bandit in a trunk, or its roots, at "..tostring(set.him)..", the walker at "..tostring(at))
		assert(Forest.between(set.me,set.him,near),"something between them at "..tostring(at))
		local d=(set.me-set.him).Magnitude
		assert(d>=Forest.CLOSE-.01 and d<=F.clearing.start*2+.01,"they are "..d.." apart")
		-- the two bodies are put exactly there (Server/Matches.start), well inside the ring
		local a,b=Matches.startOffset({site={origin=set.origin,radius=set.radius,axis=set.axis,start=set.start,spots={set.me-set.origin,set.him-set.origin}}})
		assert((set.origin+a-set.me).Magnitude<.01 and (set.origin+b-set.him).Magnitude<.01,"the fight is not where they stand")
		assert(math.max(a.Magnitude,b.Magnitude)<=set.radius-6,"one of them starts on the ring's line at "..tostring(at))
		assert(math.abs(set.start*2-d)<.01 and (set.axis-(set.me-set.him).Unit).Magnitude<1e-3,"their distance")
		-- in front of him: on the way he was going, or as near to it as the trees let him
		local turn=math.deg(math.acos(math.clamp((set.him-set.me).Unit:Dot(Vector3.new(spot.X-at.X,0,spot.Z-at.Z).Unit),-1,1)))
		if turn>45 then moved+=1 end
		assert(set.radius>=Forest.RING and set.radius<=F.clearing.radius+.01,"a ring of "..set.radius)
		-- (01/01/2027: fought among a giant's roots, past the line) as far as a body may go, no trunk nor root
		local edge=math.huge
		for _,line in Forest.outlines(giants) do for i=1,#line,2 do edge=math.min(edge,math.sqrt((line[i]-set.origin.X)^2+(line[i+1]-set.origin.Z)^2)) end end
		assert(set.over>=0 and set.over<=H.load("Shared/Config").World.StreetOverflow,"past the line: "..tostring(set.over))
		local usualPlace=math.abs(x)<=26 and at.Z>=bandit.Z-32
		if edge>set.radius then
			assert(set.radius+set.over<=math.max(set.radius,edge-Forest.CLEAR)+.01,"a body reaches a giant at "..tostring(at))
			if usualPlace then roomy+=1;least=math.min(least,edge-set.radius-set.over);if set.radius<=Forest.WIDE+.01 then small+=1 end end
			-- where a walker on the path is stopped (TRIGGER before the bandit): room behind the line for the lens too
			if math.abs(x)<=12 and at.Z>=bandit.Z then assert(set.radius>=Forest.WIDE-.01 and edge-set.radius>=10,"on the path: a ring of "..set.radius..", a giant "..edge-set.radius.." past it") end
		end
		-- the line of the ring and the giants
		local crossed=false
		for k=0,71 do
			local w=k/72*math.pi*2
			local p=set.origin+Vector3.new(math.cos(w),0,math.sin(w))*set.radius
			for _,s in giants do
				local l=s.cf:PointToObjectSpace(p+Vector3.new(0,1,0))
				if math.abs(l.X)<s.size.X/2 and math.abs(l.Y)<s.size.Y/2 and math.abs(l.Z)<s.size.Z/2 then crossed=true break end
			end
			if crossed then break end
		end
		-- (where he usually is: on the path or beside it, a second past the bandit at most)
		local usual=math.abs(x)<=26 and at.Z>=bandit.Z-32
		if usual then often+=1 end
		if crossed then on+=1;if usual then onOften+=1 end end
		-- (31/12: « le combat du bandit traverse les arbres ») a giant in the middle of the fight: only where they leave no way
		local round_=false
		for _,s in giants do local g=s.cf.Position;if Vector3.new(g.X-set.origin.X,0,g.Z-set.origin.Z).Magnitude<set.radius then round_=true break end end
		if round_ then held+=1;if usual then heldOften+=1 end end
	end end
	print(("     %d places: %d had him in a trunk or behind one, %d more in a tree's roots, now none; the ring under a giant at %d (%d of the %d usual ones); turned more than 45 degrees at %d"):format(met,before_,roots,on,onOften,often,moved))
	assert(met>250 and before_>20,"the test does not see what the check saw: "..met..", "..before_)
	assert(on<=met*.1 and often>=20 and onOften<=often*.06,"the ring still runs through the giants")
	-- (205 of them had one before 31/12)
	print(("     a giant stands in the ring at %d (%d of the usual ones); past the line, at the usual ones, a giant is %.1f studs further than a body goes, at least"):format(held,heldOften,least))
	assert(held<=met*.32 and heldOften<=1,"the fight goes round a giant: "..held..", "..heldOften)
	assert(roomy>=often-1 and small>=often-1,"at "..(often-roomy).." usual places a body reaches a giant; a wide ring at "..(often-small))
	-- who comes down from a giant's ledge (he stood over its trunk): beside it, free
	local g=Hub.GIANTS[5]
	local over=O+Vector3.new(g[1],22,g[2])*HubMap.Scale
	local near=Forest.around(forest,over,90)
	local set=Forest.setting(over,nil,gate,O.Y,F.clearing,near)
	assert(Forest.free(set.me,near,1.8,true) and Forest.free(set.him,near,1.8,true) and (set.me-Vector3.new(over.X,O.Y,over.Z)).Magnitude<30,"set down in the giant")
	-- and on the path itself, by the clearing, nothing changes: he lands in front, on the path
	local at=O+F.bandit+Vector3.new(0,3,Forest.TRIGGER-2)
	set=Forest.setting(at,Forest.landingFor(at,bandit,bandit,O.Y+3),bandit,O.Y,F.clearing,Forest.around(forest,at,90))
	assert(math.abs(set.him.X-bandit.X)<.5 and set.him.Z<at.Z and math.abs(set.radius-Forest.WIDE)<.01,"moved for nothing")
	Hub.folder=nil;Hub.built=false
end)
print("NinjaDuel round village: "..passed.." PASS")
