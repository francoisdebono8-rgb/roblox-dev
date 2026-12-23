-- (23/12, DEV, the playtest of the ANIMATEUR's round village, DEC-068) Who and
-- what stands where in it. The masters, the rogues, the fights, the race and
-- the map were still those of the village it replaced: a master in a wall,
-- another 44 studs up, the start post in a house, fights starting under an
-- awning, a map of streets that are gone. Nothing here is drawn or built: the
-- buildings are Shared/KonohaKK1's and stay the ANIMATEUR's; this only says
-- which of his places the game's people and rules use (his plan.json's own
-- names: the ramen stand, the stadium for the tournament, the hospital).
--
-- Every position was read in the built village (Studio, 23/12): its ground,
-- and the room round it to the nearest house, tree or water (`free`). In
-- WORLD studs here; HubMap and the readers of the layout get them turned.
-- After a change of the village: tools/studio/probes/round_places.luau (each
-- place still on the ground, free round it, its roof still there).
local DistrictKit=require(script.Parent.DistrictKit)
local Config=require(script.Parent.Config)
local HubConfig=Config.Hub or {}

local R={}
-- Config.Hub.Round: false puts the game back on the former village's places
-- (the suite's tests of that village do).
-- (23/12, 4 h) Never in François's own village (KONOHA_V2, which leaves
-- KONOHA_KK1 at true): these places are KK1's, they are to be made again for it.
R.on=DistrictKit.KONOHA_KK1==true and not DistrictKit.KONOHA_V2 and HubConfig.Round~=false

local O=Vector3.new(0,0,-2400) -- HubMap.Origin
R.CENTRE=Vector3.new(0,0,-2898)
R.RADIUS=900
-- The village's ground stands this high (HubMap.Origin is at 0).
R.GROUND=2.5
local function at(x,z,y) return Vector3.new(x,y or R.GROUND,z)-O end
local X,Z=Vector3.xAxis,Vector3.zAxis

-- ------------------------------------------------------------------ the fights
-- `free`: studs from the centre to the nearest house, tree or water (the two
-- start inside it). `radius` holds the fighters: past `free` there are walls
-- to run on. `stand`: where a rogue of the street waits, {x,z}. `up`: a roof,
-- only from up there. `far`: beyond the hospital, no rogue nor challenger.
R.Streets={
	{key="Plaza",at=at(0,-2300),radius=40,free=34,place="THE CROSSROADS",axis=X,start=20,stand={18,-2346}},
	{key="MarketLane",at=at(245,-2320),radius=36,free=25,place="THE BACK STREET",axis=X,start=15,stand={257,-2318}},
	{key="Courtyard",at=at(330,-2370),radius=50,free=47,place="THE EAST YARD",axis=X,start=21,stand={318,-2392}},
	{key="BackAlley",at=at(0,-2465),radius=42,free=35,place="DUMPLING CORNER",axis=Z,start=20,stand={24,-2470}},
	{key="Residences",at=at(-315,-2125),radius=36,free=25,place="THE RIVER HOUSES",axis=X,start=15,stand={-300,-2150}},
	{key="Pond",at=at(248,-2236),radius=34,free=23,place="THE POND",axis=X,start=14,stand={226,-2240}},
	{key="Meadow",at=at(-365,-2475),radius=46,free=40,place="THE WEST MEADOW",axis=X,start=20,stand={-340,-2470},far=true},
	{key="NorthAvenue",at=at(10,-3100),radius=38,free=34,place="THE NORTH AVENUE",axis=X,start=18,stand={30,-3080},far=true},
	{key="Parade",at=at(-75,-3430),radius=56,free=60,place="THE PARADE GROUND",axis=X,start=22,stand={-40,-3400},far=true},
	{key="Council",at=at(-100,-3660),radius=38,free=35,place="THE COUNCIL SQUARE",axis=X,start=18,stand={-80,-3640},far=true},
	-- by a master's home
	{key="Legion",at=at(40,-2752),radius=56,free=60,place="THE RAMEN STAND",axis=X,start=22,stand={24,-2790}},
	-- (a wall to run on within the ring, for the training: Server/Tutorial)
	{key="Leaf",at=at(178,-2650),radius=52,free=44,place="THE TRAINING GROUNDS",axis=X,start=22,stand={120,-2700}},
	{key="GentleFist",at=at(-128,-2298),radius=36,free=26,place="THE MOAT HOUSE",axis=Z,start=15,stand={-112,-2316}},
	{key="Copycat",at=at(-275,-2240),radius=40,free=35,place="THE RIVER BANK",axis=X,start=18,stand={-262,-2222}},
	{key="HospitalRoof",at=at(-159,-2880,75.6),radius=27,free=27,place="THE HOSPITAL ROOF",axis=Z,start=13,up=true},
}
local function fight(key)
	for _,s in R.Streets do if s.key==key then return {key=key,at=s.at,radius=s.radius,start=s.start,axis=s.axis,up=s.up} end end
	error("no fight place "..tostring(key))
end

-- ------------------------------------------------------------------ the people
-- Each faces the way a walker comes from. `roof`: he stands on a building
-- (no deck of planks is made under him, Server/Hub).
R.Masters={
	Legion={place="THE RAMEN STAND",at=at(-22,-2756),face=Vector3.new(.55,0,.84),duel=fight("Legion")},
	Leaf={place="THE TRAINING GROUNDS",at=at(122,-2670),face=Vector3.new(-1,0,.25),duel=fight("Leaf")},
	Lion={place="THE POND",at=at(225,-2212),face=Vector3.new(-.35,0,-.94),duel=fight("Pond")},
	GentleFist={place="THE MOAT HOUSE",at=at(-118,-2250),face=Vector3.new(.5,0,-.87),duel=fight("GentleFist")},
	Copycat={place="THE RIVER BANK",at=at(-321,-2259),face=Vector3.new(.82,0,.57),duel=fight("Copycat")},
	-- on the second step of the stands, across from the way in
	Sand={place="THE STADIUM'S STANDS",at=at(-314,-2927,20),face=Vector3.new(1,0,.27),roof=true},
	-- over the avenue, on the flat roofs by the towers
	Mirage={place="THE ROOFS OVER THE AVENUE",at=at(36,-2592,55.4),face=Vector3.new(-1,0,.2),roof=true},
	Flashstep={place="THE HOSPITAL ROOF",at=at(-159,-2928,75.6),face=Vector3.new(.12,0,1),roof=true,
		duel=fight("HospitalRoof")},
}
R.Proctor={at=at(-258,-2848),face=Vector3.new(.45,0,.9),place="THE STADIUM",line="Duels, the tournament, players from everywhere: it all starts in this ring."}
R.Training={at=at(120,-2644),place="THE TRAINING GROUNDS",duel=R.Masters.Leaf.duel}
R.Market={at=at(64,-2294),place="THE SHOPPING STREET",face=Vector3.new(-.8,0,-.6)}
R.Welcome={
	Legion={at=at(-13,-2076),face=Vector3.new(.25,0,1)},
	Leaf={at=at(2,-2092),face=Vector3.new(0,0,1)},
	Lion={at=at(12,-2070),face=Vector3.new(-.75,0,.66)},
}
-- The tournament's final (Shared/Story): in the stadium; its host waits at the
-- far end of the ring, facing the south way in.
R.Final={at=at(-271,-2946),face=Vector3.new(0,0,1),
	duel={key="Final",at=at(-271,-2915),radius=37,place="THE STADIUM",axis=X,start=18,final=true}}

-- ------------------------------------------------------------------ the places
-- `id`: also the ambience it sounds like (Client/Soundscape.Mix).
R.Places={
	{id="Gate",name="THE GREAT GATE",at=at(0,-2010),radius=78},
	{id="Street",name="MAIN STREET",at=at(0,-2170),radius=110},
	{id="Plaza",name="THE CROSSROADS",at=at(0,-2300),radius=52},
	{id="Market",name="THE SHOPPING STREET",at=at(112,-2302),radius=92},
	{id="Dumplings",name="DUMPLING CORNER",at=at(24,-2470),radius=66},
	{id="Sweets",name="THE SWEET SHOP",at=at(-44,-2570),radius=52},
	{id="Ichiraku",name="THE RAMEN STAND",at=at(-34,-2748),radius=60},
	{id="Training",name="THE TRAINING GROUNDS",at=at(160,-2700),radius=100},
	{id="Hall",name="THE STADIUM",at=at(-271,-2915),radius=92},
	{id="Hospital",name="THE HOSPITAL",at=at(-130,-2884),radius=92},
	{id="Rooftops",name="THE HOSPITAL ROOF",at=at(-159,-2884,75.6),radius=92,up=true},
	{id="Police",name="THE NORTH AVENUE",at=at(0,-3080),radius=120},
	{id="Academy",name="THE ACADEMY",at=at(64,-3490),radius=105},
	{id="Parade",name="THE PARADE GROUND",at=at(-80,-3420),radius=105},
	{id="Council",name="THE COUNCIL HALL",at=at(0,-3660),radius=120},
	{id="Faces",name="THE GREAT CLIFF",at=at(0,-3790),radius=120},
	{id="Uchiha",name="THE POND",at=at(232,-2196),radius=82},
	{id="Hyuga",name="THE MOAT HOUSE",at=at(-150,-2235),radius=78},
	{id="Memorial",name="THE RIVER BANK",at=at(-310,-2250),radius=72},
	{id="Residences",name="THE RIVER HOUSES",at=at(-315,-2125),radius=80},
	{id="Alleys",name="THE EAST YARD",at=at(330,-2370),radius=92},
	{id="Meadow",name="THE WEST MEADOW",at=at(-360,-2490),radius=105},
	{id="Woods",name="THE EAST WOODS",at=at(330,-2620),radius=135},
}

-- ------------------------------------------------------------------ alone
-- The rooftop race: up the east side of the main street, along its roofs, down
-- to the low row behind and home by the middle row. {x, the roof's top, z}.
-- `side`: the post against the houses on his right (+x), the avenue left free.
R.Race={start={15,R.GROUND,-2122},side=1,place="MAIN STREET",rings={
	{34,55,-2130},{39,55,-2209},{42,55,-2262},{110,55,-2267},{145,33,-2238},
	{144,33,-2174},{109,44,-2173},{75,55,-2170},{72,44,-2142},{38,55,-2103},
}}
-- The kunai targets: across the training grounds, north of the dummy.
R.Targets={mark={128,R.GROUND,-2745},place="THE TRAINING GROUNDS",boards={
	{159,12,-2744},{170,18,-2748},{180,10.5,-2742},{191,20,-2747},
	{201,14,-2743},{212,9.5,-2748},{222,22,-2745},{231,14,-2746},
}}

-- ------------------------------------------------------------------ the passers-by
-- A villager's walk, from one end to the other and back: open ground all along
-- (no house, tree nor water), clear of every place above. {x0,z0,x1,z1}.
R.Lanes={
	{10,-2535,10,-2415},{-70,-3470,-70,-3345},{-10,-3125,-10,-3010},{-55,-2315,35,-2315},{35,-3450,35,-3370},
	{10,-2770,10,-2655},{100,-2690,220,-2690},{-20,-2740,105,-2740},{-160,-2320,-100,-2260},{285,-2375,430,-2375},
	{-15,-2255,45,-2315},{-10,-2415,-10,-2300},{-370,-2125,-280,-2125},{215,-2310,280,-2310},{-335,-2835,-190,-2835},
	{-35,-2795,55,-2705},{80,-2290,125,-2335},{-30,-3130,20,-3080},{-50,-3445,85,-3445},{-105,-2315,-105,-2195},
	{120,-2420,120,-2295},{35,-2715,115,-2795},{15,-2700,120,-2700},{-30,-2540,25,-2485},{-10,-3010,-10,-2890},
	{-20,-2790,115,-2790},{-125,-3345,-60,-3410},{-55,-2315,10,-2250},{-25,-2530,100,-2530},{-10,-2300,-10,-2180},
	{15,-2310,120,-2310},{-155,-2795,-45,-2795},{270,-2310,365,-2405},{-15,-2900,-15,-2780},{-340,-2160,-240,-2060},
	{-95,-2365,-95,-2285},{-20,-2680,100,-2680},{65,-2775,150,-2690},{-60,-3590,-5,-3535},{15,-3585,60,-3540},
}

-- Those who stay where they are: a shopkeeper, two at the ramen counter, a
-- watchman under the gate, a crowd at the stadium's door. {x, z, dx, dz}.
R.Residents={
	{64,-2289,0,-1},{-46,-2752,.1,1},{-38,-2754,.2,1},{26,-2040,-.8,-.6},{46,-2499,-.1,1},{40,-2502,.8,.6},
	{-46,-2580,0,1},{-240,-2850,-.9,.2},{-236,-2858,-.6,.8},{-120,-2826,.7,-.7},{88,-2310,-.2,1},{-30,-2790,.9,.4},
}

-- Steam, smoke, birds, leaves (Client/KonohaLifeFX), {x, y, z, size}.
R.Life={
	steam={{-47,16,-2746,1.5},{49,11,-2492,1},{-46,11,-2572,1}},
	smoke={{42,62,-2262,1},{110,62,-2267,.9},{-43,52,-2200,1},{71,66,-2588,1},{-60,40,-3088,1}},
	birds={{0,130,-2300},{160,110,-2700},{-200,150,-2900},{0,170,-3560}},
	leaves={{-112,20,-2520},{-120,20,-2700},{128,16,-2600},{-300,18,-2240},{250,18,-2150},{-90,18,-3380}},
}

-- ------------------------------------------------------------------ the readers
-- (pure) HubMap turned to this village (Shared/HubMap calls it once it is
-- scaled): its places, people and fights, relative to HubMap.Origin.
function R.map(M)
	M.Round=true
	local forest
	for _,p in M.Places do if p.id=="Forest" then forest=p end end
	M.Places=table.clone(R.Places)
	if forest then table.insert(M.Places,forest) end
	M.Spawns.hall={at=at(0,-2395),face=Vector3.new(0,0,1)}
	for key,value in R.Proctor do M.Proctor[key]=value end
	for id,spot in R.Masters do
		local old=M.Masters[id]
		local new=table.clone(spot);new.line=old and old.line or ""
		M.Masters[id]=new
	end
	M.Welcome,M.Training,M.Market=R.Welcome,R.Training,R.Market
	M.Streets=table.clone(R.Streets)
	M.Stadium="THE STADIUM"
	-- the champions' heads (Server/ChampionCliff), on the great cliff's plates
	-- instead of in the air where the former cliff was: 40 studs wide each
	M.Heads={Vector3.new(-30,92,-1365.6),Vector3.new(-90,92,-1365.6),Vector3.new(30,92,-1365.6),Vector3.new(90,92,-1365.6)}
	M.HeadScale=Vector3.new(1.45,1.3,1.6)
	return M
end

-- (pure) What the readers of Shared/KonohaLayout that draw or walk the village
-- get (the minimap, the passers-by, the life effects): the same fields, in the
-- world's studs (Scale 1). `L`: the old layout. The generator of the old
-- village keeps the old one (Server/Hub, Client/HubDress).
R.Pois={
	{id="Gate",name="THE GREAT GATE",at={0,-2010},icon="gate",tier=1,place="Gate"},
	{id="Rooftops",name="THE MAIN STREET ROOFS",at={8,-2118},icon="rooftops",tier=1},
	{id="Market",name="THE SHOPPING STREET",at={64,-2294},icon="shop",tier=1,place="Market"},
	{id="Dumplings",name="DUMPLING CORNER",at={50,-2482},icon="food",tier=2},
	{id="Sweets",name="THE SWEET SHOP",at={-48,-2563},icon="food",tier=2},
	{id="Ichiraku",name="THE RAMEN STAND",at={-22,-2756},icon="food",tier=1,place="Ichiraku",master="Legion"},
	{id="Lee",name="THE TRAINING GROUNDS",at={122,-2670},icon="master",tier=2,master="Leaf"},
	{id="Training",name="THE DUMMY",at={120,-2644},icon="training",tier=1,place="Training"},
	{id="Targets",name="THE TARGET BOARDS",at={150,-2752},icon="training",tier=2},
	{id="Uchiha",name="THE POND",at={225,-2212},icon="master",tier=2,master="Lion"},
	{id="Hyuga",name="THE MOAT HOUSE",at={-118,-2250},icon="master",tier=2,master="GentleFist"},
	{id="Memorial",name="THE RIVER BANK",at={-321,-2259},icon="master",tier=2,master="Copycat"},
	{id="Roofs",name="THE ROOFS OVER THE AVENUE",at={36,-2592},icon="master",tier=2,master="Mirage"},
	{id="Hall",name="THE STADIUM",at={-258,-2848},icon="duel",tier=1,place="Hall"},
	{id="Stands",name="THE STADIUM'S STANDS",at={-314,-2927},icon="master",tier=2,master="Sand"},
	{id="Hospital",name="THE HOSPITAL ROOF",at={-159,-2928},icon="master",tier=1,place="Hospital",master="Flashstep"},
	{id="Police",name="THE POLICE POST",at={-59,-3088},icon="landmark",tier=2},
	{id="Academy",name="THE ACADEMY",at={64,-3493},icon="landmark",tier=1},
	{id="Parade",name="THE PARADE GROUND",at={-80,-3420},icon="square",tier=2},
	{id="Council",name="THE COUNCIL HALL",at={0,-3668},icon="landmark",tier=1},
	{id="Faces",name="THE GREAT CLIFF",at={0,-3790},icon="landmark",tier=2},
	{id="Alleys",name="THE EAST YARD",at={330,-2370},icon="district",tier=3},
	{id="Meadow",name="THE WEST MEADOW",at={-360,-2490},icon="district",tier=3},
	{id="Residences",name="THE RIVER HOUSES",at={-315,-2125},icon="district",tier=3},
	{id="Woods",name="THE EAST WOODS",at={330,-2620},icon="district",tier=3},
}
-- The drawn map's frame (assets/ui/generate_map_round.py): a square round the wall.
R.HALF=930
function R.layout(L)
	local out={Round=true,Scale=1,HalfX=R.HALF,MinZ=R.CENTRE.Z-O.Z-R.HALF,MaxZ=R.CENTRE.Z-O.Z+R.HALF,
		Districts={},Streets={},Open={},Houses={},Buildings={},Outside={},Walls={},RoofDecks={},Props={},Pois={},Bridges={},Fills={},Life=nil}
	for _,p in R.Pois do
		local q=table.clone(p);q.at=Vector2.new(p.at[1]-O.X,p.at[2]-O.Z)
		table.insert(out.Pois,q)
	end
	-- a quarter: the nearest place's name (no rectangles on a round map)
	function out.districtAt(x:number,z:number)
		local best,score=nil,math.huge
		for _,p in R.Places do
			if not p.up then
				local d=math.sqrt((p.at.X-x)^2+(p.at.Z-z)^2)-p.radius
				if d<score then best,score=p,d end
			end
		end
		return best and {id=best.id,name=best.name,color=Color3.fromRGB(206,182,140)} or nil
	end
	function out.toMap(x:number,z:number):Vector2
		return Vector2.new((x+out.HalfX)/(2*out.HalfX),(z-out.MinZ)/(out.MaxZ-out.MinZ))
	end
	function out.poisFor(tier:number)
		local list={}
		for _,p in out.Pois do if p.tier<=tier then table.insert(list,p) end end
		return list
	end
	local life={}
	for key,list in R.Life do
		life[key]={}
		for i,p in list do life[key][i]={p[1]-O.X,p[2],p[3]-O.Z,p[4]} end
	end
	out.Life=life
	return out
end

return R
