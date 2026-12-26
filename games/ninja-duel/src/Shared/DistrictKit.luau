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
-- François's account, models 78876808718948 (hospital v2: balconies, sheets over the rails, the
-- canopy) / 100901258879067 (academy v2: the muted slate) / 108583242126560 (gate);
-- one palette image per upload, the faces mapped to their colour's cell: the
-- gate keeps the first one, the hospital and academy the second). Each
-- piece is placed by its bounding-box centre (docs/reports/village/
-- kit_vague1_pieces.json; Roblox = (-bx, bz, by)), turned to face +Z: the
-- street, the gate's forest side. Our own design (DEC-064): no emblem, no sign.
-- (22/12, 3 h, consigne DESIGN INBOX-DESIGN-CARTE-OEUVRE-20261222, planche KK2) The hospital and
-- the academy redone after the work's Konoha, in our render (tools/blender/konoha_wave1.py, models
-- 100908151379770 / 83624002678362, one palette 115058992495118): the long white hospital with
-- its yellow awnings, pale blue roof skirt, fence, tank and kiosk; the round academy ringed with
-- orange eaves, its red door, the tree and the swing. They stand at the old village's spots until
-- the DEV's plan of the map (KK1) places them. No emblem, no lettering.
DistrictKit.Pieces.KAcad_Drum={mesh="rbxassetid://110443399857392",texture="rbxassetid://115058992495118",solid="mesh",wall=true}
DistrictKit.Pieces.KAcad_Eaves={mesh="rbxassetid://120431699143183",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KAcad_Porch={mesh="rbxassetid://85063882665592",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KAcad_Posts={mesh="rbxassetid://90195799161918",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KAcad_Swing={mesh="rbxassetid://99268752480891",texture="rbxassetid://115058992495118",solid="none"}
DistrictKit.Pieces.KAcad_Tree={mesh="rbxassetid://122906895973929",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KAcad_Wall={mesh="rbxassetid://102507191583969",texture="rbxassetid://115058992495118",solid="mesh",wall=true}
DistrictKit.Pieces.KAcad_Wings={mesh="rbxassetid://133932619876130",texture="rbxassetid://115058992495118",solid="mesh",wall=true}
DistrictKit.Pieces.KAcad_Yard={mesh="rbxassetid://84008159543760",texture="rbxassetid://115058992495118",solid="box"}
DistrictKit.Pieces.KHosp_Body={mesh="rbxassetid://95951902346899",texture="rbxassetid://115058992495118",solid="box",wall=true}
DistrictKit.Pieces.KHosp_Fence={mesh="rbxassetid://114840002027169",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KHosp_Front={mesh="rbxassetid://123071026653739",texture="rbxassetid://115058992495118",solid="none"}
DistrictKit.Pieces.KHosp_Porch={mesh="rbxassetid://103266797989928",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.KHosp_Roof={mesh="rbxassetid://138181872752345",texture="rbxassetid://115058992495118",solid="mesh"}
DistrictKit.Pieces.Gate_Beam={mesh="rbxassetid://84352949563418",texture="rbxassetid://106368566097502",solid="mesh"}
DistrictKit.Pieces.Gate_Lanterns={mesh="rbxassetid://113366242973658",texture="rbxassetid://106368566097502",solid="none"}
DistrictKit.Pieces.Gate_Pillars={mesh="rbxassetid://78017387025390",texture="rbxassetid://106368566097502",solid="mesh",wall=true}

-- The pilot (DEC-061): the back alleys and Ichiraku's street, empty until the
-- ANIMATEUR's first pieces are uploaded.
DistrictKit.Districts={
	{id="HospitalRoof",name="THE HOSPITAL ROOF",area={-192,-2782,-90,-2640},enabled=true,placed={
		{piece="KHosp_Body",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,24.0,-2.25)},
		{piece="KHosp_Fence",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,46.263,0.0)},
		{piece="KHosp_Front",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(0.002,27.473,-8.555)},
		{piece="KHosp_Porch",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,4.9,-26.0)},
		{piece="KHosp_Roof",at=CFrame.new(-141,0,-2725)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,50.053,0.0)},
	}},
	{id="Academy",name="THE ACADEMY",area={86,-2782,198,-2640},enabled=true,placed={
		{piece="KAcad_Drum",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,22.5,-0.397)},
		{piece="KAcad_Eaves",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,23.05,0.0)},
		{piece="KAcad_Porch",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,7.3,-22.6)},
		{piece="KAcad_Posts",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-24.0,2.8,-60.0)},
		{piece="KAcad_Swing",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(33.5,9.212,-60.0)},
		{piece="KAcad_Tree",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(39.256,11.312,-60.05)},
		{piece="KAcad_Wall",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,2.5,-48.25)},
		{piece="KAcad_Wings",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,12.0,6.0)},
		{piece="KAcad_Yard",at=CFrame.new(142,0,-2762)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,0.05,-48.0)},
	}},
	{id="GreatGate",name="THE GREAT GATE",area={-47,-2010,47,-1986},enabled=true,placed={
		{piece="Gate_Beam",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,99.62,0.0)},
		{piece="Gate_Lanterns",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,73.7,0.0)},
		{piece="Gate_Pillars",at=CFrame.new(0,0,-1998.3)*CFrame.Angles(0,math.pi,0)*CFrame.new(-0.0,54.137,0.0)},
	}},
}

-- (22/12, 14 h, François: « prends vraiment la map et refais pareil », « nouveau village 1800 studs »;
-- DEC-068: the map is the ANIMATEUR's) His map KK1 in full, 1800 studs across, the gate in the east, the
-- cliff in the west: every street, block, river, wood and place read off his picture
-- (tools/blender/konoha_kk1_city.py). It replaces the old village's houses, forest and giant trees inside
-- the circle; the great gate stays (GreatGate). The DEV places the game in it (masters, posts, spawns,
-- duels): INBOX-ANIM-KK1-VILLAGE-20261222.
-- (22/12, 15 h 17, second pass; François: « trop rectangulaire, sans âme… l'ambiance était plus chaleureuse
-- avant ») Kit 2 (tools/blender/konoha_kk1_kit2.py): every house, tree and prop in sub-parts of their own
-- Roblox material (plaster, wood, clay tiles, cloth, metal, leaves), the walls, roofs, cloth and leaves
-- recoloured house by house; lanterns and little flags strung across the streets; the rows of houses
-- closed up along their streets (stretched to their lots, sx and sy). The ground is smooth terrain read
-- off the map (Shared/KonohaKK1Ground). Placed by tools/blender/konoha_kk1_place2.py (Shared/KonohaKK1).
-- Models on François's account: houses 128511407789715 (+75973364554877, the outside stairs), trees
-- 134355759899951, props 135403229219911, wall 103931298119743, and the great places 88934594103249
-- academy, 128313311609116 cliff, 119881116968681 hospital, 132703029321158 Kage, 73783351916822 stadium,
-- 126232442527268 ramen, shops and police (docs/reports/village/kk1-2026-12-22/kit2_ids.json).
-- 15 h 17, François: « la prochaine fois que j'ouvre le jeu je dois sentir le village qu'on a établi »: on.
-- (23/12, 02 h 29) KONOHA_V2: François's own village stands in the maquette's place (below).
-- (26/12) And then the maquette's pieces (600 KB) are not even read, by the server nor by any screen: they
-- were unpacked at every start to be thrown away. build.py leaves both files out of the place meanwhile.
DistrictKit.KONOHA_V2=true
local placedKK1,groundKK1={},nil
if not DistrictKit.KONOHA_V2 then
	local KK1=require(script.Parent.KonohaKK1)
	groundKK1=require(script.Parent.KonohaKK1Ground)
	for name,piece in KK1.Subs do DistrictKit.Pieces[name]=piece end
	for _,pl in KK1.placed do
		local name,at,sx,sy,cols=pl[1],pl[2],pl[3] or 1,pl[4] or 1,pl[5]
		local scale=if sx~=1 or sy~=1 then Vector3.new(sx,1,sy) else nil
		for _,sub in KK1.Groups[name] or {} do
			local role=sub[5]
			table.insert(placedKK1,{piece=sub[1],at=at*CFrame.new(sub[2]*sx,sub[3],sub[4]*sy),scale=scale,
				color=role and cols and cols[role] or nil})
		end
	end
end
DistrictKit.KONOHA_KK1=true
table.insert(DistrictKit.Districts,1,{id="Konoha",name="KONOHA",area={-910,-3860,910,-1990},enabled=DistrictKit.KONOHA_KK1,
	sweep={"Forest","Giants"},placed=placedKK1,ground=groundKK1::any,
	-- (22/12) the old village's square edge goes; the round wall's own (open at the great gate, east)
	unkeep={"Edge"},edgeRing={centre=Vector3.new(0,0,-2898),radius=908,height=176,gaps={{90,6}}}})
for _,d in DistrictKit.Districts do
	if d.id=="HospitalRoof" or d.id=="Academy" then d.enabled=not DistrictKit.KONOHA_KK1 end
end
-- (23/12, 02 h 29, François sends kit_village_konoha_v2, his whole village built in Blender at R15 size:
-- « dans le jeu tel quel », his forest replaced by our lighter trees.) The Konoha district now raises HIS
-- village (Shared/KonohaV2, tools/blender/konoha_v2_export.py + konoha_v2_luau.py): his houses, places,
-- cliff, wall, streets and trees, each surface in his kit's textures (assets/KonohaV2Surfaces.rbxmx), in
-- place of the KK1 maquette. His wall is 857 studs round, inside our circle (908); his south gate stands
-- where the great gate was, so the great gate district gives way to his. His cliff runs north past the
-- old square, so the district's area reaches it.
if DistrictKit.KONOHA_V2 then
	for _,d in DistrictKit.Districts do
		if d.id=="Konoha" then
			d.placed={};d.ground=nil
			d.v2=require(script.Parent.KonohaV2)
			d.v2at=CFrame.new(0,0.3,-2898)
			d.area={-1200,-4260,1200,-1960}   -- (ND-A58: the old square edge, a palisade at z -1967, stood in front of his gate)
			-- (23/12, DEV, seen in Studio) the first village's paths and lake bed showed through his ground
			d.unkeep={"Edge","Path","LakeBed"}
			-- (26/12, the OUTILLEUR's reckoning of every jump of the village, docs/reports/parties/2026-12-26-parkour.md)
			-- P1: between this circle's ends at the great gate and the forest's own walls (Hub.forestOutside), 48 studs
			-- were open on both sides: a body walked out there, along the ramparts, to the end of the ground, and fell.
			-- P2: at 176 it stood lower than the cliff (299), whose top led over it
			-- (the forest's walls start at x 193, z -1971, HubMap.Forest; plain numbers: HubMap itself reads this module,
			-- and tests/District.spec holds the two together)
			local E=d.edgeRing
			E.height=340
			local a=math.rad(80) -- the gap's half, by whole segments of 5 degrees
			local gx,gz=E.radius*math.cos(a),E.centre.Z+E.radius*math.sin(a)
			local fx,fz=193,-1970
			E.wings={{Vector3.new(gx,0,gz),Vector3.new(fx,0,fz)},{Vector3.new(-gx,0,gz),Vector3.new(-fx,0,fz)}}
		elseif d.id=="GreatGate" then
			d.enabled=false
		end
	end
end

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
