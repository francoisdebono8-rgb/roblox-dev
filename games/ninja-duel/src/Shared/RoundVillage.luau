-- (23/12, DEV) Who and what stands where in François's village v2
-- (Shared/KonohaV2, his kit_village_konoha_v2): the masters, the rogues, the
-- fights, the race, the villagers, the names of the places, the map. The
-- places it had were those of the village before it: five of his houses had to
-- give way to a master who stood in them, another floated 50 studs up, the map
-- showed streets that are gone. Nothing here is drawn or built: the village
-- stays his; this only says which of his places the game's people and rules
-- use.
--
-- Every position was measured in his own geometry (tools/village/
-- konoha_v4_measure.py: docs/reports/village/konoha-v4-2026-12-24/
-- sol_libre.txt, the free ground cell by cell; to run again each time the map
-- changes, tests/RoundVillage reads it), then looked at in Studio
-- (tools/studio/probes/round_places.luau: each place on the floor, free round
-- it). In WORLD studs here; HubMap and the readers of the layout get them
-- turned. (Until 23/12 this file held the ANIMATEUR's KK1 village's places.)
local DistrictKit=require(script.Parent.DistrictKit)
local Config=require(script.Parent.Config)
local HubConfig=Config.Hub or {}

local R={}
-- Config.Hub.Round: false puts the game back on the first village's places
-- (the suite's tests of that village do).
R.on=DistrictKit.KONOHA_V2==true and HubConfig.Round~=false

-- (26/12) The models of the village before his (Client/HubMeshData, 64 of them, 4.3 MB) that still stand
-- round it: the forest's trees and the masters' posts (Server/Hub). Client/MeshKit reads no other, and
-- build.py leaves the others out of the place; tests/RoundVillage builds what the server builds and says so
-- when something asks for one that is not here.
R.Models={TreeA=true,TreeB=true,TreeC=true,TrainingPost=true}

local O=Vector3.new(0,0,-2400) -- HubMap.Origin
R.CENTRE=Vector3.new(0,0,-2898)
R.RADIUS=850
-- His open ground is seen at .19, his lanes of earth at .37 to .49, his paved
-- avenues at .52 (his village stands at .3): what a body walks on is unseen
-- (R.Floors, laid by Server/District), at .3 everywhere, at the paving's own
-- height on the avenues, at the water's on the river.
R.GROUND=.3
local function at(x,z,y) return Vector3.new(x,y or R.GROUND,z)-O end
local X,Z=Vector3.xAxis,Vector3.zAxis

-- ------------------------------------------------------------------ the floor
-- His ground, streets, bridges and river are thin drawn sheets: nobody stands
-- on them. The unseen floor under the soles, {x, z, width, depth, turn, top}
-- (`turn`: degrees, clockwise on the map; `round`: a disc of that width).
R.Floors={
	{0,-2898,1752,1752,0,.3},
	-- the four avenues, the great crossroads, the council's square
	{0,-3231.5,53.6,545.6,0,.52},{2,-2655.3,53.6,364,-.62,.52},{7,-2281.5,53.6,384,-.91,.52},
	{-453,-2898,796.4,46.4,0,.52},{453,-2898,796.4,46.4,0,.52},
	-- (earth in the middle of both: between the two heights)
	{0,-2898,167.6,167.6,0,.38,round=true},{0,-3623,264,264,0,.4,round=true},
	-- (27/12: his stadium's sand is gone, the duel arena stands there on its own floor, District.arenaV4)
	-- (02/01/2027, seen in Studio: the first steps of every new player, his sandals under the road up to the ankle) his road out of the
	-- south gate, through the forest: drawn .37 over the grass, a little askew
	{10.6,-1625.1,46.4,883,-.48,.37},
}
-- (23/12, the village v3) His eight bridges are arches a body walks over
-- (tools/blender/konoha_v3.py, solid as drawn: Server/District.exact) and his
-- river and ponds are water of the terrain (District.waterV2): a ninja walks on
-- it. The unseen floor just under the water's face, along the river and round
-- each pond.
R.WATER=1.1
do
	local V=require(script.Parent.KonohaV2)
	local points=V.river and V.river.points or {}
	for i=1,#points-1 do
		local a,b=points[i],points[i+1]
		if math.min(math.sqrt(a[1]^2+a[2]^2),math.sqrt(b[1]^2+b[2]^2))<860 then
			local dx,dz=b[1]-a[1],a[2]-b[2]
			table.insert(R.Floors,{(a[1]+b[1])/2,R.CENTRE.Z-(a[2]+b[2])/2,math.sqrt(dx*dx+dz*dz)+V.river.width*.6,V.river.width,math.deg(math.atan2(dz,dx)),R.WATER,water=true})
		end
	end
	for _,p in V.ponds or {} do table.insert(R.Floors,{p[1],R.CENTRE.Z-p[2],p[3]*2,p[3]*2,0,R.WATER,round=true,water=true}) end
end

-- ------------------------------------------------------------------ the fights
-- `free`: studs from the centre to the nearest house or wall (the two start
-- inside it); a trunk, a post, a lamp may stand nearer, never on a start nor
-- between the two. `radius` holds the fighters: past `free` there are walls
-- to run on. `stand`: where a rogue of the street waits, {x,z}. `up`: a roof,
-- only from up there. `far`: no rogue nor challenger (beyond the walks of the
-- first hours). `water`: some of it is on the water (a ninja stands on it).
R.Streets={
	-- (27/12, François: the fight moves, the great tree of the market stays: it had been planted between the two.
	-- South of the square, along the avenue: he looks at the tree, the stalls and the cliff)
	{key="Plaza",at=at(0,-2800),radius=44,free=42,place="THE GREAT CROSSROADS",axis=Z,start=20,stand={22,-2818}},
	{key="Avenue",at=at(4,-2284),radius=46,free=32,place="MAIN STREET",axis=X,start=20,stand={24,-2300}},
	{key="SouthCrossing",at=at(14,-2487),radius=50,free=45,place="THE SOUTH CROSSING",axis=X,start=20,stand={-14,-2470}},
	-- (at the foot of the arched bridge, in the avenue)
	{key="Bridge",at=at(2,-2580),radius=44,free=33,place="THE SOUTH BRIDGE",axis=X,start=20,stand={-14,-2566}},
	{key="Dumplings",at=at(0,-3102),radius=46,free=35,place="DUMPLING CORNER",axis=Z,start=20,stand={-20,-3090}},
	{key="NorthAvenue",at=at(6,-3338),radius=46,free=36,place="THE NORTH AVENUE",axis=X,start=20,stand={22,-3324}},
	-- (the street between the hospital's end and the shops: two walls to run on)
	{key="Hospital",at=at(10,-3434),radius=40,free=28,place="THE HOSPITAL CORNER",axis=X,start=18,stand={0,-3452}},
	-- (27/12: the hall has grown, 12 studs further from it)
	{key="Council",at=at(80,-3530),radius=54,free=41,place="THE COUNCIL SQUARE",axis=X,start=21,stand={62,-3512}},
	-- (between the academy and the hospital's back; 27/12: 16 studs west, off the bamboos)
	{key="AcademyYard",at=at(-158,-3504),radius=44,free=32,place="THE ACADEMY YARD",axis=X,start=20,stand={-130,-3500}},
	{key="WestCrossing",at=at(-475,-3191),radius=48,free=43,place="THE WEST CROSSING",axis=X,start=20,stand={-450,-3178}},
	-- (27/12: a grove of bamboos grew on one of its starts; beside it)
	{key="BackStreet",at=at(247,-2963),radius=46,free=39,place="THE BACK STREET",axis=Z,start=20,stand={263,-2958}},
	{key="PondGarden",at=at(287,-2423),radius=48,free=44,place="THE POND GARDEN",axis=X,start=20,stand={296,-2450},water=true},
	{key="SouthYard",at=at(219,-2311),radius=48,free=46,place="THE SOUTH YARD",axis=X,start=20,stand={240,-2300}},
	{key="WestRoad",at=at(-545,-2645),radius=46,free=42,place="THE WEST ROAD",axis=X,start=20,stand={-560,-2630},far=true},
	{key="EastBank",at=at(396,-2870),radius=54,free=47,place="THE EAST BANK",axis=X,start=21,stand={400,-2890},far=true,water=true},
	{key="EastCrossing",at=at(579,-3131),radius=54,free=48,place="THE EAST CROSSING",axis=X,start=21,stand={556,-3110},far=true},
	{key="EastMeadow",at=at(666,-2464),radius=50,free=43,place="THE EAST MEADOW",axis=X,start=21,stand={690,-2440},far=true},
	-- by a master's home
	{key="Legion",at=at(0,-3186),radius=50,free=45,place="THE RAMEN STAND",axis=X,start=20,stand={24,-3170}},
	-- (a wall to run on within the ring, for the training: Server/Tutorial; 27/12: the clearing's great trees
	-- stood on a start and between the two: along the posts, the trees round them)
	{key="Leaf",at=at(-107,-2536),radius=46,free=36,place="THE TRAINING GROUNDS",axis=Z,start=16,stand={-122,-2524}},
	{key="Lake",at=at(-293,-2635),radius=58,free=63,place="THE LAKE",axis=X,start=22,stand={-300,-2704},water=true},
	-- (inside his walls: the ring is the yard)
	{key="GentleFist",at=at(445,-3493),radius=38,free=24,place="THE WALLED ESTATE",axis=X,start=16,stand={466,-3510},far=true},
	{key="Copycat",at=at(152,-2596),radius=46,free=34,place="THE RIVER BANK",axis=X,start=20,stand={160,-2576},water=true},
	{key="Sand",at=at(-305,-3323),radius=54,free=52,place="THE STADIUM YARD",axis=X,start=21,stand={-280,-3310}},
	-- (27/12, the DESIGN found it INSIDE the hospital rebuilt on 24/12) the terrace of its tall back block, behind the
	-- rail: between the blue dome and the stairs, along the two lines of sheets
	{key="HospitalRoof",at=at(-108,-3429.5,81.5),radius=21,free=21,place="THE HOSPITAL ROOF",axis=X,start=11,up=true},
}
local function fight(key)
	for _,s in R.Streets do if s.key==key then return {key=key,at=s.at,radius=s.radius,start=s.start,axis=s.axis,up=s.up} end end
	error("no fight place "..tostring(key))
end

-- ------------------------------------------------------------------ the people
-- Each faces the way a walker comes from, out of his own fight's ring. `roof`:
-- he stands on a building (no deck of planks is made under him, Server/Hub).
R.Masters={
	Legion={place="THE RAMEN STAND",at=at(-81,-3214),face=Vector3.new(.94,0,.34),duel=fight("Legion")},
	Leaf={place="THE TRAINING GROUNDS",at=at(-164,-2534),face=Vector3.new(.85,0,.53),duel=fight("Leaf")},
	Lion={place="THE LAKE",at=at(-274,-2716),face=Vector3.new(.98,0,.2),duel=fight("Lake")},
	GentleFist={place="THE WALLED ESTATE",at=at(481,-3527),face=Vector3.new(.6,0,-.8),duel=fight("GentleFist")},
	Copycat={place="THE RIVER BANK",at=at(78,-2620),face=Vector3.new(-1,0,-.1),duel=fight("Copycat")},
	-- (27/12: a well and its bench came before his feet, he stands beside them)
	Sand={place="THE STADIUM YARD",at=at(-344,-3376),face=Vector3.new(.59,0,.81),duel=fight("Sand")},
	-- on the flat roof by the great crossroads
	Mirage={place="THE ROOFS OVER THE CROSSROADS",at=at(-148,-2854,27.1),face=Vector3.new(.97,0,-.25),roof=true},
	-- by the rail over the avenue, the whole south of the village behind him
	Flashstep={place="THE HOSPITAL ROOF",at=at(-62,-3418,81.5),face=Vector3.new(-.8,0,.6),roof=true,duel=fight("HospitalRoof")},
}
-- (01/01, François: « genre le délégué de classe ») his name
R.Proctor={name="THE CLASS REP",at=at(-424,-3366),face=Vector3.new(-.34,0,.94),place="THE STADIUM",line="Duels, the tournament, players from everywhere: it all starts at this door."}
-- (27/12: at the three posts of the clearing; it stood in a tree of 24/12)
R.Training={at=at(-139.6,-2545),place="THE TRAINING GROUNDS",duel=R.Masters.Leaf.duel}
R.Market={at=at(-19,-3031),place="THE OUTFIT SHOP",face=Vector3.new(1,0,0)}
R.Welcome={
	Legion={at=at(-8,-2084),face=Vector3.new(.25,0,1)},
	Leaf={at=at(7,-2100),face=Vector3.new(0,0,1)},
	Lion={at=at(20,-2080),face=Vector3.new(-.6,0,.8)},
}
-- The tournament's final (Shared/Story): in the middle of the duel arena that
-- stands for his stadium since 24/12. The host waits by its gate, the two are
-- set down inside, and the player comes out where he went in (`back`). `face`: the point
-- he looks at (Server/StoryPlay).
R.Final={at=at(-399,-3361),face=at(-408,-3330),
	duel={key="Final",at=at(-423.2,-3464.4,.95),radius=52,place="THE STADIUM",axis=X,start=22,final=true,
		back={at=at(-408,-3344),face=Vector3.new(.2,0,-.98)}}}

-- ------------------------------------------------------------------ the places
-- `id`: also the ambience it sounds like (Client/Soundscape.Mix).
R.Places={
	{id="Gate",name="THE GREAT GATE",at=at(7,-2030),radius=78},
	{id="Street",name="MAIN STREET",at=at(5,-2230),radius=110},
	{id="South",name="THE SOUTH CROSSING",at=at(14,-2487),radius=62},
	{id="Bridge",name="THE SOUTH BRIDGE",at=at(4,-2652),radius=54},
	{id="Training",name="THE TRAINING GROUNDS",at=at(-140,-2540),radius=80},
	{id="Uchiha",name="THE LAKE",at=at(-285,-2650),radius=92},
	{id="Memorial",name="THE RIVER BANK",at=at(120,-2622),radius=66},
	{id="Plaza",name="THE GREAT CROSSROADS",at=at(0,-2893),radius=94},
	{id="Market",name="THE OUTFIT SHOP",at=at(-24,-3031),radius=44},
	{id="Dumplings",name="DUMPLING CORNER",at=at(-26,-3098),radius=46},
	{id="Ichiraku",name="THE RAMEN STAND",at=at(-58,-3198),radius=60},
	{id="Police",name="THE NORTH AVENUE",at=at(0,-3340),radius=72},
	{id="Hospital",name="THE HOSPITAL",at=at(-105,-3394),radius=92},
	{id="Rooftops",name="THE HOSPITAL ROOF",at=at(-105,-3434,81.5),radius=94,up=true},
	{id="Council",name="THE COUNCIL HALL",at=at(0,-3606),radius=130},
	{id="Academy",name="THE ACADEMY",at=at(-220,-3540),radius=104},
	{id="Hall",name="THE STADIUM",at=at(-393,-3424),radius=112},
	{id="Yard",name="THE STADIUM YARD",at=at(-300,-3320),radius=62},
	{id="Faces",name="THE GREAT CLIFF",at=at(0,-3790),radius=110},
	{id="Hyuga",name="THE WALLED ESTATE",at=at(431,-3477),radius=116},
	{id="Baths",name="THE BATHS",at=at(-532,-3327),radius=84},
	{id="Shrine",name="THE OLD SHRINE",at=at(-726,-3095),radius=74},
	{id="Alleys",name="THE BACK STREET",at=at(238,-2960),radius=90},
	{id="Pond",name="THE POND GARDEN",at=at(272,-2400),radius=104},
	{id="Residences",name="THE EAST QUARTER",at=at(400,-2640),radius=130},
	{id="West",name="THE WEST CROSSING",at=at(-475,-3191),radius=96},
	{id="Meadow",name="THE WEST ROAD",at=at(-545,-2660),radius=110},
	{id="Canal",name="THE EAST BRIDGE",at=at(500,-2890),radius=100},
	{id="Woods",name="THE EAST MEADOW",at=at(671,-2463),radius=116},
	{id="Stones",name="THE CEMETERY",at=at(-433,-2312),radius=90},
}

-- ------------------------------------------------------------------ alone
-- The rooftop race: from the great crossroads over the quarter behind the
-- outfit shop, down the last roof to the dumpling shop. {x, the roof's top, z}.
-- `side`: the post against the houses on his left (-x), the avenue left free.
R.Race={start={-46,R.GROUND,-2972},side=-1,place="THE GREAT CROSSROADS",rings={
	{-96,43.9,-2980},{-105,59.9,-2942},{-148,43.9,-2942},{-191,47.4,-2942},{-148,59.8,-2991},
	{-192,59.8,-3060},{-211,33.4,-3104},{-181,33.4,-3133},{-117,41,-3135},{-59,15.9,-3085},
}}
-- The kunai targets: from the lawn by the south bridge, over the river.
R.Targets={mark={-46,R.GROUND,-2698},place="THE SOUTH BRIDGE",boards={
	{-78,8,-2694},{-89,14,-2698},{-99,6.5,-2691},{-110,16,-2696},
	{-120,10,-2692},{-131,6,-2698},{-141,18,-2694},{-150,10,-2696},
}}

-- ------------------------------------------------------------------ the passers-by
-- A villager's walk, from one end to the other and back: along his streets,
-- clear of every post above. {x0,z0,x1,z1}.
R.Lanes={
	{16,-2150,16,-2262},{-10,-2170,-8,-2290},{18,-2300,18,-2420},{-8,-2330,-8,-2440},{20,-2500,20,-2610},
	{-8,-2520,-8,-2612},{16,-2702,16,-2806},{-14,-2700,-14,-2805},{-60,-2838,60,-2838},{-64,-2958,66,-2958},
	{-58,-2880,-58,-2940},{58,-2930,58,-2860},{16,-2970,16,-3070},{-6,-2980,-6,-3088},{14,-3090,14,-3180},
	{-12,-3110,-12,-3180},{18,-3210,18,-3310},{-6,-3215,-6,-3330},{14,-3345,14,-3440},{-12,-3370,-12,-3470},
	{-16,-3500,40,-3500},{42,-3514,134,-3560},{-44,-3514,-134,-3556},{-90,-2905,-200,-2905},{-110,-2890,-230,-2890},
	{90,-2905,200,-2905},{110,-2890,230,-2890},{-240,-2906,-330,-2906},{300,-2890,400,-2890},{-30,-2466,-140,-2470},
	{40,-2464,150,-2474},{-48,-3199,-102,-3249},{-120,-3240,-210,-3278},{40,-3205,130,-3243},{-250,-3300,-320,-3360},
	{-290,-3300,-370,-3340},{148,-2619,184,-2565},{-40,-3130,-95,-3078},{38,-3144,101,-3081},{-430,-2735,-370,-2820},
}

-- Those who stay where they are: the outfit shop's keeper at his door, two at
-- the ramen counter, a watchman under the gate, two at the dumpling shop, a
-- crowd at the stadium's door, two who talk at the crossroads. {x, z, dx, dz}.
R.Residents={
	{-23.5,-3031,1,0},{-97,-3209,-.32,.95},{-88,-3206,-.32,.95},{-12,-2052,.7,.7},{-74,-3098,.75,.66},{-70,-3101,.75,.66},
	{-438,-3360,.5,-.86},{-434,-3353,.4,-.9},{-96,-3334,-.3,.95},{-22,-3538,.2,1},{34,-2966,.8,.6},{39,-2962,-.8,-.6},
	{-22,-2692,.3,.95},
}

-- Steam, smoke, birds, leaves (Client/KonohaLifeFX), {x, y, z, size}.
R.Life={
	steam={{-95,17,-3192,1.5},{-58,17,-3084,1},{-532,46,-3327,2.2}},
	smoke={{59,34,-3302,1},{-48,62,-3031,1},{127,62,-2942,.9},{-105,62,-2942,1},{97,62,-2722,1}},
	birds={{0,130,-2300},{160,120,-2660},{-240,140,-2760},{0,190,-3480}},
	leaves={{-60,18,-2740},{-112,18,-2700},{50,18,-2800},{-240,18,-3060},{70,18,-2560},{-130,18,-2420}},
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
	-- back from a duel: before the great crossroads, the tree of the market, the
	-- council hall and the cliff ahead of him; out of the crossroads' own fight
	M.Spawns.hall={at=at(0,-2742),face=Vector3.new(0,0,-1)}
	for key,value in R.Proctor do M.Proctor[key]=value end
	for id,spot in R.Masters do
		local old=M.Masters[id]
		local new=table.clone(spot);new.line=old and old.line or ""
		M.Masters[id]=new
	end
	M.Welcome,M.Training,M.Market=R.Welcome,R.Training,R.Market
	M.Streets=table.clone(R.Streets)
	M.Stadium="THE STADIUM"
	-- the champions' heads (Server/ChampionCliff), on his cliff's rock, over the
	-- council hall: seen from the great crossroads
	M.Heads={at(-42,-3831,214),at(-124,-3818,206),at(42,-3820,214),at(124,-3822,206)}
	M.HeadScale=Vector3.new(2.3,2.1,2.3)
	return M
end

-- (pure) What the readers of Shared/KonohaLayout that draw or walk the village
-- get (the minimap, the passers-by, the life effects): the same fields, in the
-- world's studs (Scale 1). `L`: the old layout. The generator of the old
-- village keeps the old one (Server/Hub, Client/HubDress).
R.Pois={
	{id="Gate",name="THE GREAT GATE",at={7,-2030},icon="gate",tier=1,place="Gate"},
	{id="Lee",name="THE TRAINING GROUNDS",at={-164,-2534},icon="master",tier=2,master="Leaf",left=true},
	{id="Training",name="THE DUMMY",at={-139.6,-2545},icon="training",tier=1,place="Training"},
	{id="Targets",name="THE TARGET BOARDS",at={-60,-2698},icon="training",tier=2},
	{id="Uchiha",name="THE LAKE",at={-274,-2716},icon="master",tier=2,master="Lion"},
	{id="Memorial",name="THE RIVER BANK",at={78,-2620},icon="master",tier=2,master="Copycat"},
	{id="Roofs",name="THE ROOFS OVER THE CROSSROADS",at={-148,-2854},icon="master",tier=2,master="Mirage"},
	{id="Rooftops",name="THE CROSSROADS ROOFS",at={-46,-2972},icon="rooftops",tier=1},
	{id="Market",name="THE OUTFIT SHOP",at={-24,-3031},icon="shop",tier=1,place="Market"},
	{id="Dumplings",name="DUMPLING CORNER",at={-56,-3084},icon="food",tier=2},
	{id="Ichiraku",name="THE RAMEN STAND",at={-81,-3214},icon="food",tier=1,place="Ichiraku",master="Legion"},
	{id="Hospital",name="THE HOSPITAL ROOF",at={-62,-3418},icon="master",tier=1,master="Flashstep",place="Hospital"},
	{id="Hall",name="THE STADIUM",at={-424,-3366},icon="duel",tier=1,place="Hall",left=true},
	{id="Yard",name="STADIUM YARD",at={-344,-3376},icon="master",tier=2,master="Sand"},
	{id="Hyuga",name="THE WALLED ESTATE",at={481,-3527},icon="master",tier=2,master="GentleFist"},
	{id="Academy",name="THE ACADEMY",at={-231,-3577},icon="landmark",tier=2},
	{id="Council",name="THE COUNCIL HALL",at={0,-3556},icon="landmark",tier=2},
	{id="Baths",name="THE BATHS",at={-532,-3327},icon="district",tier=3},
	{id="Shrine",name="THE OLD SHRINE",at={-726,-3095},icon="district",tier=3},
	{id="Residences",name="THE EAST QUARTER",at={400,-2640},icon="district",tier=3},
	{id="Pond",name="THE POND GARDEN",at={272,-2400},icon="district",tier=3},
	{id="Canal",name="THE EAST BRIDGE",at={530,-2898},icon="district",tier=3},
	{id="Stones",name="THE CEMETERY",at={-433,-2312},icon="district",tier=3},
	{id="West",name="THE WEST GATE",at={-840,-2898},icon="gate",tier=3},
	{id="East",name="THE EAST GATE",at={840,-2898},icon="gate",tier=3},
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
