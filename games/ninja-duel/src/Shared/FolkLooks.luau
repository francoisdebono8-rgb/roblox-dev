-- (27/11 late, François: « on reprend tout sur de nouvelles bonnes bases ») The village's
-- people after his reference sheets N04-N10 (REFERENCES/2026-11-27-modeles-originaux/pnj):
-- each one a REAL R15 body (a HumanoidDescription, as a player's avatar; Server/FolkBodies
-- builds it once and puts it in ReplicatedStorage.NinjaDuel.FolkBodies), dressed on each
-- screen by Client/KonohaFolkFX with the Blender pieces of its set (Shared/OutfitMeshes,
-- tools/blender/wardrobe_models.py) and its Blender face, never a block mannequin.
--
-- Bodies: Roblox's blocky R15 body (the sheets' body) by default; "Robloxian 2.0" (bundle 311)
-- and "Little Robloxian 2.0" (bundle 77336398006098) are there for those drawn otherwise;
-- always the classic head (Head 0), so the face drawn in Blender sits on a known shape
-- (outfit_models.REF.Head). Ids read from the bundles in Studio (AvatarEditorService).
local FolkLooks={}

-- (27/11, the sheets: every figure is drawn on Roblox's blocky R15 body, its volumes shown on
-- R00 « volumes R15 ») the blocky body is the default: all its part ids 0
FolkLooks.ADULT_BLOCK={}
FolkLooks.ADULT={Torso=27112025,RightArm=27112039,LeftArm=27112052,LeftLeg=27112056,RightLeg=27112068}
FolkLooks.CHILD={Torso=140674997007803,RightArm=126631147058529,LeftArm=102083731350487,LeftLeg=111045109426386,RightLeg=89173041382808}

-- id -> {body, scales, skin, height (studs, soles to the top of the head, the prodigies
-- stand 6.5), set (Shared/OutfitMeshes.Catalog), name}
FolkLooks.ARCHETYPES={
	N04={name="Ramen Cook",body="ADULT_BLOCK",skin={232,186,140},height=6.4,scales={WidthScale=1.08,DepthScale=1.1},set="PnjN04"},
}
-- (25/12, ANIMATEUR, François : « tous les gens du village au niveau du cuisinier », « au moins un de
-- chaque sorte ») the new villagers of tools/blender/folk_models2.py
FolkLooks.ARCHETYPES.V01={name="Grandmother",body="ADULT_BLOCK",skin={226,184,150},height=5.9,scales={WidthScale=.95,DepthScale=.95},set="PnjV01"}
FolkLooks.ARCHETYPES.V02={name="Chunin",body="ADULT_BLOCK",skin={222,176,130},height=6.6,set="PnjV02"}
FolkLooks.ARCHETYPES.V03={name="Merchant",body="ADULT_BLOCK",skin={214,164,118},height=6.3,scales={WidthScale=1.1,DepthScale=1.1},set="PnjV03"}
FolkLooks.ARCHETYPES.V04={name="Village Boy",body="ADULT_BLOCK",skin={228,182,138},height=4.9,scales={WidthScale=.85,DepthScale=.85},set="PnjV04"}
FolkLooks.ARCHETYPES.V05={name="Village Girl",body="ADULT_BLOCK",skin={234,192,156},height=4.7,scales={WidthScale=.82,DepthScale=.82},set="PnjV05"}
FolkLooks.ARCHETYPES.V06={name="Gate Guard",body="ADULT_BLOCK",skin={212,164,120},height=6.6,set="PnjV06"}
FolkLooks.ARCHETYPES.V07={name="Hyuga",body="ADULT_BLOCK",skin={236,206,180},height=6.5,set="PnjV07"}
FolkLooks.ARCHETYPES.V08={name="Akimichi",body="ADULT_BLOCK",skin={224,176,130},height=6.6,scales={WidthScale=1.25,DepthScale=1.2},set="PnjV08"}
FolkLooks.ARCHETYPES.V09={name="Aburame",body="ADULT_BLOCK",skin={218,180,146},height=6.6,set="PnjV09"}
FolkLooks.ARCHETYPES.V10={name="Inuzuka",body="ADULT_BLOCK",skin={206,156,112},height=6.4,set="PnjV10"}
FolkLooks.ARCHETYPES.V11={name="Nara",body="ADULT_BLOCK",skin={222,176,130},height=6.6,set="PnjV11"}
FolkLooks.ARCHETYPES.V12={name="Yamanaka",body="ADULT_BLOCK",skin={238,204,170},height=6.2,scales={WidthScale=.92,DepthScale=.92},set="PnjV12"}
FolkLooks.ARCHETYPES.V13={name="Fruit Seller",body="ADULT_BLOCK",skin={224,180,140},height=6.0,set="PnjV13"}
FolkLooks.ARCHETYPES.V14={name="Uchiha",body="ADULT_BLOCK",skin={234,200,168},height=6.5,set="PnjV14"}
FolkLooks.ARCHETYPES.V15={name="Uchiha Police",body="ADULT_BLOCK",skin={228,190,156},height=6.7,set="PnjV15"}
FolkLooks.ARCHETYPES.V16={name="Uchiha Woman",body="ADULT_BLOCK",skin={238,206,176},height=6.1,scales={WidthScale=.92,DepthScale=.92},set="PnjV16"}
FolkLooks.ARCHETYPES.V17={name="Uchiha Kid",body="ADULT_BLOCK",skin={236,204,172},height=4.9,scales={WidthScale=.85,DepthScale=.85},set="PnjV17"}
-- (25/12, 23 h 39, François : « vieux, jeune, emmenés de l'académie, ANBU, jônin, maître de classe »)
FolkLooks.ARCHETYPES.V18={name="Old Man",body="ADULT_BLOCK",skin={226,186,152},height=5.9,scales={WidthScale=.95,DepthScale=.95},set="PnjV18"}
FolkLooks.ARCHETYPES.V19={name="Young Woman",body="ADULT_BLOCK",skin={238,204,170},height=6.0,scales={WidthScale=.88,DepthScale=.88},set="PnjV19"}
FolkLooks.ARCHETYPES.V20={name="Academy Teacher",body="ADULT_BLOCK",skin={214,166,122},height=6.6,set="PnjV20"}
FolkLooks.ARCHETYPES.V21={name="Academy Pupil",body="ADULT_BLOCK",skin={230,186,144},height=4.6,scales={WidthScale=.82,DepthScale=.82},set="PnjV21"}
FolkLooks.ARCHETYPES.V22={name="ANBU",body="ADULT_BLOCK",skin={226,190,160},height=6.7,set="PnjV22"}
FolkLooks.ARCHETYPES.V23={name="Jonin",body="ADULT_BLOCK",skin={218,172,128},height=6.7,set="PnjV23"}
FolkLooks.ARCHETYPES.V24={name="Young Man",body="ADULT_BLOCK",skin={226,180,136},height=6.1,scales={WidthScale=.9,DepthScale=.9},set="PnjV24"}
-- (26/12, ANIMATEUR, François : « des vêtements beaux, avec de la texture, qui s'adaptent au corps ;
-- un corps logique ») These clans wear Roblox layered clothing on the standard block body: `wear`,
-- the uploaded Accessories (tools/blender/layered_wear.py: jacket and trousers, texture, the
-- house crest on the back), put on by Server/FolkBodies; their set is then the head alone.
-- FolkLooks.ARCHETYPES.V07.wear={125486997234740,109377048538190};FolkLooks.ARCHETYPES.V07.set="PnjV07H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
-- FolkLooks.ARCHETYPES.V08.wear={93405407308153,94195693185307};FolkLooks.ARCHETYPES.V08.set="PnjV08H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
-- FolkLooks.ARCHETYPES.V09.wear={90148960596449,89471143905537};FolkLooks.ARCHETYPES.V09.set="PnjV09H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
-- FolkLooks.ARCHETYPES.V10.wear={77526269714309,87772851949369};FolkLooks.ARCHETYPES.V10.set="PnjV10H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
-- FolkLooks.ARCHETYPES.V11.wear={121312995370217,94188295477705};FolkLooks.ARCHETYPES.V11.set="PnjV11H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
-- FolkLooks.ARCHETYPES.V14.wear={101681923053137,100922325119916};FolkLooks.ARCHETYPES.V14.set="PnjV14H"  -- (26/12, the one method: back to its rigid set, PnjVxx)
FolkLooks.ORDER={"N04","V01","V02","V03","V04","V05","V06","V07","V08","V09","V10","V11","V12","V13","V14","V15","V16","V17","V18","V19","V20","V21","V22","V23","V24"}
-- (25/12, « une multitude ») each type in three more colourings (tools/blender/folk_models2 _PALETTES:
-- sets PnjV01a..c), on its type's body (`base`: Server/FolkBodies builds one body per type)
FolkLooks.BODIES=table.clone(FolkLooks.ORDER)
-- (round by round: a street sees every type before it sees a type twice)
for _,v in {"a","b","c"} do
	for _,id in FolkLooks.BODIES do
		local a=FolkLooks.ARCHETYPES[id]
		if id:sub(1,1)=="V" then
			FolkLooks.ARCHETYPES[id..v]={name=a.name,body=a.body,skin=a.skin,height=a.height,scales=a.scales,set=a.set..v,base=id}
			table.insert(FolkLooks.ORDER,id..v)
		end
	end
end
-- (the avatar's base outfit R00: a body to see it on, never a walker; DEV: the starting look)
FolkLooks.ARCHETYPES.R00={name="Base Outfit",body="ADULT_BLOCK",skin={226,170,120},height=6.5,set="PnjR00"}
FolkLooks.PREVIEW={"R00"}

-- The description of one archetype (a HumanoidDescription; Server only builds it).
function FolkLooks.describe(id,make)
	local a=FolkLooks.ARCHETYPES[id]
	if not a then return nil end
	local d=(make or function() return Instance.new("HumanoidDescription") end)()
	for key,value in FolkLooks[a.body] or {} do d[key]=value end
	d.Head=0;d.Face=0
	local skin=Color3.fromRGB(a.skin[1],a.skin[2],a.skin[3])
	for _,key in {"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"} do d[key]=skin end
	d.HeightScale=1;d.WidthScale=1;d.DepthScale=1;d.HeadScale=1;d.BodyTypeScale=0;d.ProportionScale=0
	for key,value in a.scales or {} do d[key]=value end
	return d
end

return FolkLooks
