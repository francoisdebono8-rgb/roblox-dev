-- (21/12, François's « plan de jeu 01 », 23 h 33) Who and what stands where in
-- the village of his plan (Shared/VillagePlan: its buildings, streets and
-- duels). HubMap, KonohaLayout, Solo and Story give these instead of the old
-- village's once it is on (V.on): « replacer les maîtres, la carte, les
-- apparitions et les quêtes ». Everything here is in FINAL studs from
-- HubMap.Origin (the plan's rule 2: never through HubMap.Scale again);
-- V.layout gives the readers of the old layout their base studs.
local V={}
local Plan=require(script.Parent.VillagePlan)
local Meshes=require(script.Parent.VillageMeshes)
local Config=require(script.Parent.Config)
V.Plan=Plan

-- (pure) How many of the plan's meshes are published as they are modelled now
-- (the same print), and how many there are.
function V.published(meshes)
	meshes=meshes or Meshes
	local got,all=0,0
	for model,pieces in Plan.Pieces do
		for _,piece in pieces do
			all+=1
			local entry=meshes[model] and meshes[model][piece[1]]
			if entry and entry[2]==piece[9] then got+=1 end
		end
	end
	return got,all
end
-- Config.Hub.Village: "plan" (his plan, once every mesh is on Roblox: never a
-- village half drawn), "force" (now, the missing meshes as plain blocks: to try
-- the walk), anything else: the old village.
function V.decide(mode,meshes)
	if mode=="force" then return true end
	if mode~="plan" then return false end
	local got,all=V.published(meshes)
	return all>0 and got==all
end
V.on=V.decide(Config.Hub and Config.Hub.Village)

local function v(x,y,z) return Vector3.new(x,y,z) end
local SOUTH,NORTH=Vector3.new(0,0,1),Vector3.new(0,0,-1)

-- One of the plan's six duels as the game's places read it.
local function duel(id)
	local d=Plan.Duels[id]
	return {key=id,at=v(d.x,d.y,d.z),radius=d.radius,axis=if d.axis=="x" then Vector3.xAxis else Vector3.zAxis,start=d.start,up=d.y>4 or nil}
end
V.duel=duel

V.Spawns={
	-- under the great gate: the avenue ahead, the council at its end
	gate={at=v(0,0,398),face=NORTH},
	-- back from the stadium: the square's south side, between two circles
	hall={at=v(0,0,171),face=NORTH},
}
-- `up`: a place on a roof or a terrace; only who stands up there is in it.
V.Places={
	{id="Gate",name="THE GREAT GATE",at=v(0,0,398),radius=62},
	{id="Street",name="THE LANTERN AVENUE",at=v(0,0,278),radius=92},
	{id="Noodles",name="HOTARU NOODLES",at=v(-122,0,184),radius=46},
	{id="Plaza",name="THE PLAZA",at=v(0,0,100),radius=74},
	{id="Council",name="THE COUNCIL HALL",at=v(0,0,-160),radius=150},
	{id="Hall",name="THE ACADEMY",at=v(316,0,-160),radius=150},
	{id="Training",name="THE TARGET POSTS",at=v(240,0,-112),radius=24},
	{id="Arena",name="THE ARENA",at=v(322,0,264),radius=150},
	{id="Hospital",name="THE HOSPITAL",at=v(-320,0,-20),radius=150},
	{id="Rooftops",name="THE HOSPITAL ROOF",at=v(-320,60,-200),radius=175,up=true},
	{id="Market",name="THE MARKET",at=v(-310,0,100),radius=108},
	{id="Residences",name="THE GARDENS",at=v(-370,0,290),radius=130},
	{id="Memorial",name="THE QUIET STONE",at=v(-310,0,398),radius=32},
	{id="Faces",name="THE FOUR STONES",at=v(0,27,-402),radius=100,up=true},
	{id="Shrine",name="THE LANTERN SHRINE",at=v(-166,0,-398),radius=36},
	{id="NorthRow",name="THE NORTH ROW",at=v(320,0,-380),radius=170},
	{id="EastRow",name="THE EAST ROW",at=v(512,0,-120),radius=130},
	{id="Warehouses",name="WAREHOUSE LANE",at=v(-509,0,-110),radius=110},
	-- (22/12, « adapte aux courses, mouvements, monde ninja ») the water and the giants
	{id="Canal",name="THE LANTERN CANAL",at=v(0,0,-313),radius=44},
	{id="Pond",name="THE WATCHER'S POND",at=v(-515,0,-420),radius=60},
	{id="Watcher",name="THE OLD WATCHER",at=v(-189,0,242),radius=30},
}
-- The proctor under the academy's north gallery, out of the fighters' axis
-- (the plan: « près de X 260, Z -260 »).
V.Proctor={kit="Professor",at=v(260,0,-260),face=v(.35,0,1),
	name="THE PROCTOR",place="THE ACADEMY",line="Duels, the tournament, players from everywhere: it all starts in this court."}
-- Each master at home; his lines stay HubMap's.
V.Masters={
	Legion={place="HOTARU NOODLES",at=v(-94,0,196),face=v(1,0,.25),duel=duel("Street")},
	Lion={place="THE HOSPITAL ROOF",at=v(-222,60,-104),face=v(.8,0,.6),duel=duel("Hospital")},
	Leaf={place="THE ACADEMY COURT",at=v(266,0,-92),face=v(.35,0,1),duel=duel("Academy")},
	GentleFist={place="THE EAST DOJO",at=v(410,0,-100),face=v(-.7,0,.7),duel=duel("Academy")},
	Sand={place="THE ARENA'S STANDS",at=v(190,16,226),face=v(1,0,.2),duel=duel("Arena")},
	Copycat={place="THE QUIET STONE",at=v(-303,0,382),face=NORTH},
	Mirage={place="THE SHRINE'S GATE",at=v(-166,19.9,-392),face=v(.2,0,1)},
	Flashstep={place="THE FOUR STONES",at=v(0,27,-404),face=SOUTH},
}
-- The first three, met together inside the gate, before the avenue's circle.
V.Welcome={
	Legion={at=v(-15,0,361),face=v(.25,0,1)},
	Leaf={at=v(2,0,352),face=SOUTH},
	Lion={at=v(21,0,368),face=v(-.75,0,.66)},
}
V.Training={at=v(240,0,-112),place="THE TARGET POSTS",duel=duel("Academy")}
V.Market={at=v(-330,0,50),place="THE MARKET"}
-- Where a 1v1 is fought: the plan's six circles.
V.StreetNames={Street="THE LANTERN AVENUE",Plaza="THE PLAZA",Market="THE MARKET",Academy="THE ACADEMY COURT",Arena="THE ARENA",Hospital="THE HOSPITAL ROOF"}

-- The champions' four standing stones (Server/ChampionCliff engraves them):
-- each its plate's centre and size (tools/blender/plan01_places.champion_stone).
V.Stones={}
for k,x in {-72,-45,45,72} do
	local h=({17,21,19,16})[k]
	V.Stones[k]={at=v(x,27+h*.48,-405.24),size=Vector2.new(5,h*.38)}
end

-- (pure) HubMap turned to this village (Shared/HubMap calls it once it is scaled).
function V.map(M)
	M.Plan=true
	local G=Plan.Ground
	M.HalfX,M.MinZ,M.MaxZ=G.x1,G.z0,G.z1
	M.Spawns.gate,M.Spawns.hall=V.Spawns.gate,V.Spawns.hall
	local forest
	for _,p in M.Places do if p.id=="Forest" then forest=p end end
	M.Places=table.clone(V.Places)
	if forest then table.insert(M.Places,forest) end
	M.Proctor=V.Proctor
	for id,spot in V.Masters do
		local old=M.Masters[id]
		M.Masters[id]={place=spot.place,at=spot.at,face=spot.face,duel=spot.duel,line=old and old.line or ""}
	end
	M.Welcome=V.Welcome
	M.Training,M.Market=V.Training,V.Market
	M.Streets={}
	for _,id in {"Street","Plaza","Market","Academy","Arena","Hospital"} do
		local d=duel(id)
		d.place=V.StreetNames[id]
		table.insert(M.Streets,d)
	end
	M.Heads,M.HeadScale=nil,nil
	M.Stones=V.Stones
	return M
end

-- ------------------------------------------------------------------ the readers of the layout
local C=Color3.fromRGB
V.Districts={
	{id="Avenue",name="THE LANTERN AVENUE",x0=-104,z0=176,x1=104,z1=421,color=C(224,196,150)},
	{id="Centre",name="THE PLAZA",x0=-108,z0=24,x1=108,z1=176,color=C(206,182,140)},
	{id="Council",name="THE COUNCIL",x0=-108,z0=-330,x1=108,z1=24,color=C(196,122,96)},
	{id="Crest",name="THE CREST",x0=-565,z0=-510,x1=565,z1=-372,color=C(126,132,92)},
	{id="NorthRow",name="THE NORTH ROW",x0=-565,z0=-446,x1=565,z1=-330,color=C(176,168,132)},
	{id="Hospital",name="THE HOSPITAL",x0=-490,z0=-330,x1=-108,z1=52,color=C(150,190,178)},
	{id="Market",name="THE MARKET",x0=-565,z0=52,x1=-108,z1=248,color=C(220,164,108)},
	{id="Gardens",name="THE GARDENS",x0=-565,z0=248,x1=-104,z1=421,color=C(150,176,112)},
	{id="Academy",name="THE ACADEMY",x0=108,z0=-332,x1=484,z1=52,color=C(178,190,206)},
	{id="Arena",name="THE ARENA",x0=104,z0=52,x1=565,z1=421,color=C(214,170,124)},
	{id="EastRow",name="THE EAST ROW",x0=484,z0=-330,x1=565,z1=52,color=C(196,140,116)},
	{id="WestRow",name="WAREHOUSE LANE",x0=-565,z0=-330,x1=-490,z1=52,color=C(168,146,120)},
}
-- The streets people walk (the plan's, without the courts and the arena's floor).
V.Walks={"NorthRoad","WestRoad","CouncilRoad","EastRoad","CouncilWay","CrossStreet","GardenWay","GardenLane","Avenue"}
-- The landmarks' roofs on the map: {name, x, z, width, depth, district}.
V.Landmarks={
	{"Hospital",-320,-200,320,240,"Hospital"},{"Council",0,-219,140,110,"Council"},{"School",316,-300,288,64,"Academy"},
	{"DojoWest",188,-176,48,176,"Academy"},{"DojoEast",444,-176,48,176,"Academy"},{"Arena",322,264,208,208,"Arena"},{"Gate",0,406,206,14,"Avenue"},
}
V.Pois={
	{id="Gate",name="THE GREAT GATE",at={0,398},icon="gate",tier=1,place="Gate"},
	{id="Street",name="THE LANTERN AVENUE",at={0,278},icon="street",tier=2,place="Street"},
	{id="Noodles",name="HOTARU NOODLES",at={-94,196},icon="food",tier=1,place="Noodles",master="Legion"},
	{id="Plaza",name="THE PLAZA",at={0,100},icon="square",tier=1,place="Plaza"},
	{id="Council",name="THE COUNCIL HALL",at={0,-219},icon="landmark",tier=1,place="Council"},
	{id="Hall",name="THE ACADEMY",at={260,-260},icon="duel",tier=1,place="Hall"},
	{id="Court",name="THE ACADEMY COURT",at={266,-92},icon="master",tier=2,master="Leaf"},
	{id="Dojo",name="THE EAST DOJO",at={410,-100},icon="master",tier=2,master="GentleFist"},
	{id="Training",name="THE TARGET POSTS",at={240,-122},icon="training",tier=1,place="Training"},
	{id="Arena",name="THE ARENA",at={322,264},icon="duel",tier=1,place="Arena"},
	{id="Stands",name="THE ARENA'S STANDS",at={190,226},icon="master",tier=2,master="Sand"},
	{id="Hospital",name="THE HOSPITAL",at={-320,-90},icon="landmark",tier=2,place="Hospital"},
	{id="Roof",name="THE HOSPITAL ROOF",at={-222,-104},icon="rooftops",tier=1,place="Rooftops",master="Lion"},
	{id="Market",name="THE RYŌ MARKET",at={-330,50},icon="shop",tier=1,place="Market"},
	{id="Rooftops",name="THE GARDEN ROOFS",at={-72,168},icon="rooftops",tier=2},
	{id="Targets",name="WAREHOUSE LANE",at={-509,18},icon="training",tier=2,place="Warehouses"},
	{id="Gardens",name="THE GARDENS",at={-370,290},icon="district",tier=2,place="Residences"},
	{id="Memorial",name="THE QUIET STONE",at={-303,382},icon="landmark",tier=2,place="Memorial",master="Copycat"},
	{id="Shrine",name="THE LANTERN SHRINE",at={-166,-392},icon="landmark",tier=2,place="Shrine",master="Mirage"},
	{id="Faces",name="THE FOUR STONES",at={0,-404},icon="landmark",tier=1,place="Faces",master="Flashstep"},
	{id="Canal",name="THE LANTERN CANAL",at={0,-313},icon="landmark",tier=2,place="Canal"},
	{id="Pond",name="THE WATCHER'S POND",at={-528,-430},icon="landmark",tier=2,place="Pond"},
	{id="Watcher",name="THE OLD WATCHER",at={-189,242},icon="landmark",tier=2,place="Watcher"},
	{id="NorthRow",name="THE NORTH ROW",at={300,-380},icon="district",tier=3,place="NorthRow"},
	{id="EastRow",name="THE EAST ROW",at={512,-120},icon="district",tier=3,place="EastRow"},
	{id="Forest",name="THE FOREST",at={0,585},icon="far",tier=3,place="Forest",far=true},
}
-- The things to do alone (Shared/Solo). The race: from the plaza's corner up
-- the noodle house, through the old watcher's limbs (the great tree of the
-- gardens), over the west quarter's roofs and back: ten rings {x, top, z}.
V.Race={start={-72,0,168},medals={gold=38,silver=48,bronze=62},place="THE GARDEN ROOFS",rings={
	{-122,11,184},{-142,22.8,205},{-172,27,225},{-206,43,225},{-246,17.7,202},
	{-372,27.2,186},{-481,27.9,176},{-495,17.5,355},{-413,29.7,362},{-219,20.1,340},
}}
-- The kunai targets, up the quiet lane between the warehouses and the hospital.
V.Targets={mark={-509,0,18},place="WAREHOUSE LANE",boards={
	{-515,9,-14},{-503,14,-28},{-512,7,-42},{-502,17,-56},{-516,11,-70},{-507,6,-84},{-514,18,-98},{-504,10,-110},
}}
-- Smoke, steam, birds (Client/KonohaLifeFX): {x, y, z, size}.
V.Life={
	steam={{-122,17,178,1.6},{-104,9,176,1},{119,24,-160,1.4}},
	smoke={{-157,46,170,1.1},{143,47,-181,1.8},{142,48,176,1.3},{-350,24,216,1.1}},
	birds={{0,110,70},{438,96,-18},{-320,150,-120},{322,120,264}},
	leaves={{-98,40,362},{94,36,266},{-272,40,322},{316,44,-20},{-100,40,-130}},
}

-- (pure) What the readers of Shared/KonohaLayout get: the same fields, in the
-- base studs they multiply by HubMap.Scale (`L`: the old layout, for its
-- functions).
function V.layout(L)
	local S=L.Scale or 1
	local G=Plan.Ground
	local out={Plan=true,Scale=S,HalfX=G.x1/S,MinZ=G.z0/S,MaxZ=G.z1/S,Districts={},Streets={},Open={},Houses={},Buildings={},Outside={},Walls={},RoofDecks={},Props={},Pois={},Bridges={},Fills={}}
	for _,d in V.Districts do
		table.insert(out.Districts,{id=d.id,name=d.name,x0=d.x0/S,z0=d.z0/S,x1=d.x1/S,z1=d.z1/S,color=d.color})
	end
	for _,s in Plan.Streets do
		local w,l=s.x1-s.x0,s.z1-s.z0
		local a,b,width
		if l>=w then a,b,width=Vector2.new((s.x0+s.x1)/2,s.z0),Vector2.new((s.x0+s.x1)/2,s.z1),w
		else a,b,width=Vector2.new(s.x0,(s.z0+s.z1)/2),Vector2.new(s.x1,(s.z0+s.z1)/2),l end
		table.insert(out.Streets,{id=s.id,name="",a=a/S,b=b/S,width=width/S,walk=table.find(V.Walks,s.id)~=nil})
	end
	for id,d in Plan.Duels do
		if d.y<4 then table.insert(out.Open,{shape="circle",at=Vector2.new(d.x,d.z)/S,radius=d.radius/S,why=id}) end
	end
	local names={}
	for id in Plan.Lots do table.insert(names,id) end
	table.sort(names)
	for _,id in names do
		local l=Plan.Lots[id]
		table.insert(out.Buildings,{id,l[1]/S,l[2]/S,l[3]*.86/S,l[4]*.86/S,14,0,"",nil})
	end
	for _,l in V.Landmarks do table.insert(out.Buildings,{l[1],l[2]/S,l[3]/S,l[4]/S,l[5]/S,20,0,l[6],l[1]}) end
	for _,p in V.Pois do
		local q=table.clone(p);q.at=Vector2.new(p.at[1],p.at[2])/S
		table.insert(out.Pois,q)
	end
	local rings={}
	for i,r in V.Race.rings do rings[i]={r[1]/S,r[2]/S,r[3]/S} end
	out.Race={medals=V.Race.medals,rings=rings}
	local boards={}
	for i,b in V.Targets.boards do boards[i]={b[1]/S,b[2]/S,b[3]/S} end
	out.Solo={start={V.Race.start[1]/S,V.Race.start[2]/S,V.Race.start[3]/S},racePlace=V.Race.place,
		mark={V.Targets.mark[1]/S,V.Targets.mark[2]/S,V.Targets.mark[3]/S},targetsPlace=V.Targets.place,boards=boards}
	out.Life=V.Life
	function out.toMap(x:number,z:number):Vector2
		return Vector2.new((x+out.HalfX)/(2*out.HalfX),(z-out.MinZ)/(out.MaxZ-out.MinZ))
	end
	function out.districtAt(x:number,z:number)
		local best,area=nil,math.huge
		for _,d in out.Districts do
			if x>=d.x0 and x<=d.x1 and z>=d.z0 and z<=d.z1 then
				local a=(d.x1-d.x0)*(d.z1-d.z0)
				if a<area then best,area=d,a end
			end
		end
		return best
	end
	function out.poisFor(tier:number)
		local list={}
		for _,p in out.Pois do if p.tier<=tier then table.insert(list,p) end end
		return list
	end
	return out
end

-- The tournament's final (Shared/Story): in the arena; its host waits on the
-- sand before the south stands, facing the way in.
V.Final={at=v(322,0,318),face=v(322,0,200),duel={key="Arena",at=v(322,0,264),radius=88,place="THE ARENA",axis=Vector3.xAxis,start=24,final=true}}

return V
