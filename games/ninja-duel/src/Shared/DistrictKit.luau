-- (20/12, DEC-061, KONOHA-002; François: « pour les quartiers je n'ai pas la
-- prétention de pouvoir en créer un, mais il existe des piliers de référence
-- j'imagine ») The village district by district, as the beautiful places of
-- Roblox are made: a modular kit of pieces drawn in Blender at the game's
-- scale (DEC-060), checked by eye on the reference boards, uploaded once,
-- placed by hand. Not generated: where a district is done, the houses and
-- props the generator put there (Server/Hub) go, and its own pieces stand
-- in their place; they stop a body by their own mesh (no box beside the
-- drawing) and a fighter runs on the walls the kit says are walls.
--
-- The ANIMATEUR draws the pieces (docs/reports/konoha-kit/: the boards, the
-- three pillars of DEC-061); their numbers come here once uploaded. A
-- district is built only once François has seen its fixed views (the
-- OUTILLEUR's planches) and said yes: `enabled`.
--
-- Pieces[name]:
--   mesh       its render mesh (rbxassetid://…), at the game's size
--   asset      instead of mesh (21/12, François: « je suis d'accord qu'on en
--              importe », trees first): a whole Model from the Creator Store,
--              taken on his account. Everything in it but its shapes and looks
--              is thrown away (Server/District: no script of anyone runs here).
--   source     with asset: its page and its author, to know what we use
--   texture    (optional) its colour map (rbxassetid://…)
--   solid      "mesh": stops a body by its own shape (precise convex
--              decomposition); "box": by its bounding box (a crate); "none":
--              walked through (a curtain, a hanging sign)
--   wall       (optional) a fighter runs and stands on it (NinjaWall)
--   breakable  (optional) its toughness: a street duel breaks it
--              (WorldBreakable), the duel's end puts it back
-- Districts[i]:
--   id, name   its id (the street's key in HubMap.Streets where it has one)
--   area       {x0, z0, x1, z1}: the world rectangle it owns (after the
--              village's scale); what the generator put inside goes
--   placed     {{piece=name, at=CFrame (world)}, …}
--   enabled    built in the game (François's yes on its planches)
--   sweep      (optional, DEC-062) the village's other folders it replaces
--              in its area, beyond the houses: {"Forest"} for a forest zone.
--              What the game needs there (a camp, a trigger) is marked
--              NinjaKeep and stays.
-- (DEC-062) A "district" is any zone made by hand from the kit: a street, the
-- forest outside the great gate, the gate itself, the Hokage cliff.
local DistrictKit={}

DistrictKit.SOLIDS={mesh=true,box=true,none=true}

DistrictKit.Pieces={}

-- (22/12, DEC-064, VILLAGE-001; François 00 h 52 « ajoute ») The first wave's
-- three places, drawn in Blender by the ANIMATEUR from the silhouettes
-- (docs/reports/village/silhouettes/vague1_lieux_2026-12-21.jpg) at the game's
-- size: tools/blender/village_kit.py (one FBX per place, uploaded once on
-- François's account, models 74458891386338 / 87330214316999 / 108583242126560;
-- one palette image for all, the faces mapped to their colour's cell). Each
-- piece is placed by its bounding-box centre (docs/reports/village/
-- kit_vague1_pieces.json; Roblox = (-bx, bz, by)), turned to face +Z: the
-- street, the gate's forest side. Our own design (DEC-064): no emblem, no sign.
DistrictKit.Pieces.Acad_Belfry={mesh="rbxassetid://118587136620329",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Acad_Body={mesh="rbxassetid://127854596671503",texture="rbxassetid://106368566097502",solid="box",wall=true}
DistrictKit.Pieces.Acad_Posts={mesh="rbxassetid://84563294829864",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Acad_Roof={mesh="rbxassetid://91621104483184",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Acad_Step={mesh="rbxassetid://138070635611569",texture="rbxassetid://106368566097502",solid="box"}
DistrictKit.Pieces.Acad_Targets={mesh="rbxassetid://110465986775846",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Acad_Yard={mesh="rbxassetid://84651648019928",texture="rbxassetid://106368566097502",solid="box"}
DistrictKit.Pieces.Acad_YardWall={mesh="rbxassetid://90913738008809",texture="rbxassetid://106368566097502",solid="mesh",wall=true}
DistrictKit.Pieces.Gate_Beam={mesh="rbxassetid://84352949563418",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Gate_Lanterns={mesh="rbxassetid://113366242973658",texture="rbxassetid://106368566097502",solid="none"}
DistrictKit.Pieces.Gate_Pillars={mesh="rbxassetid://78017387025390",texture="rbxassetid://106368566097502",solid="mesh",wall=true}
DistrictKit.Pieces.Hosp_Body={mesh="rbxassetid://106458551972526",texture="rbxassetid://106368566097502",solid="box",wall=true}
DistrictKit.Pieces.Hosp_Porch={mesh="rbxassetid://110983223584499",texture="rbxassetid://106368566097502",solid="box"}
DistrictKit.Pieces.Hosp_Roof={mesh="rbxassetid://71225574629191",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Hosp_Sheets={mesh="rbxassetid://103392929691563",texture="rbxassetid://106368566097502",solid="none"}
DistrictKit.Pieces.Hosp_Tanks={mesh="rbxassetid://107955775275307",texture="rbxassetid://106368566097502",solid="mesh"}

-- The pilot (DEC-061): the back alleys and Ichiraku's street, empty until the
-- ANIMATEUR's first pieces are uploaded.
DistrictKit.Districts={
	{id="HospitalRoof",name="THE HOSPITAL ROOF",area={-192,-2782,-90,-2640},enabled=true,placed={
		{piece="Hosp_Body",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,26.0,-0.13)},
		{piece="Hosp_Porch",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,12.48,-27.3)},
		{piece="Hosp_Roof",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,59.15,-0.13)},
		{piece="Hosp_Sheets",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-20.8,57.2,-2.983)},
		{piece="Hosp_Tanks",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(10.4,60.905,-10.4)},
	}},
	{id="Academy",name="THE ACADEMY",area={90,-2782,194,-2640},enabled=true,placed={
		{piece="Acad_Belfry",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-40.8,12.84,-62.4)},
		{piece="Acad_Body",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,13.2,0.0)},
		{piece="Acad_Posts",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-12.0,3.36,-48.0)},
		{piece="Acad_Roof",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,33.0,0.0)},
		{piece="Acad_Step",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,0.72,-17.4)},
		{piece="Acad_Targets",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(26.4,5.76,-67.231)},
		{piece="Acad_Yard",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,0.06,-45.6)},
		{piece="Acad_YardWall",at=CFrame.new(142,0,-2764)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,2.4,-45.9)},
	}},
	{id="GreatGate",name="THE GREAT GATE",area={-47,-2010,47,-1986},enabled=true,placed={
		{piece="Gate_Beam",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,99.62,0.0)},
		{piece="Gate_Lanterns",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,73.7,0.0)},
		{piece="Gate_Pillars",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,54.137,0.0)},
	}},
}

function DistrictKit.piece(name) return name and DistrictKit.Pieces[name] or nil end
local function id(v) return type(v)=="string" and string.match(v,"^rbxassetid://%d+$")~=nil end
-- A piece the builder can make: what a test asks of the data.
function DistrictKit.complete(piece)
	if type(piece)=="table" and piece.asset~=nil then
		return piece.mesh==nil and id(piece.asset) and type(piece.source)=="string" and #piece.source>0
			and DistrictKit.SOLIDS[piece.solid or "mesh"]==true
			and (piece.breakable==nil or (type(piece.breakable)=="number" and piece.breakable>0))
	end
	return type(piece)=="table" and id(piece.mesh) and (piece.texture==nil or id(piece.texture))
		and DistrictKit.SOLIDS[piece.solid or "mesh"]==true
		and (piece.breakable==nil or (type(piece.breakable)=="number" and piece.breakable>0))
end
-- Whether (x, z) is inside a district's area.
function DistrictKit.inside(district,x,z)
	local a=district.area
	return a~=nil and x>=math.min(a[1],a[3]) and x<=math.max(a[1],a[3]) and z>=math.min(a[2],a[4]) and z<=math.max(a[2],a[4])
end

return DistrictKit
