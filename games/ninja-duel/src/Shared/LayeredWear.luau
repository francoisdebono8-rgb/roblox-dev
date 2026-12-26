-- (20/12, DEC-061, François: « je veux qu'on arrive à ce système précis pour
-- les tenues, le meilleur, parce qu'actuellement c'est vraiment très laid »)
-- The outfits as Roblox's layered clothing: one garment in one piece (a
-- jacket with its sleeves, a whole pair of trousers), skinned on the R15
-- armature, with an inner and an outer cage made on Roblox's template body
-- cage. Every Roblox avatar shares that body cage, so the garment fits any
-- avatar, bends with it and layers over what is under it. No more shells per
-- body part (Server/Outfit's boxes, Shared/OutfitMeshData*): no wing at the
-- shoulder, no bare upper arm, no cuff floating beside a forearm.
--
-- The ANIMATEUR models each garment in Blender from Roblox's
-- Clothing_Cage_Template and mannequin, imports it in Studio, makes it an
-- Accessory with the Accessory Fitting Tool (its WrapLayer and cages set
-- there: a game script may not set them, Server/Garment) and uploads that
-- Accessory as a Model to François's account; its number comes here.
-- Server/Garment loads it (InsertService:LoadAsset) and Server/Outfit puts
-- it on with Humanoid:AddAccessory, in Konoha and in duels. An item that is
-- not here yet keeps its old pieces.
--
-- Items[Shop item id] = its garments (a set: several), each:
--   name    the Accessory's name in the game
--   type    the Enum.AccessoryType's name: layered "TShirt", "Shirt",
--           "Sweater", "Jacket", "Pants", "Shorts", "DressSkirt", "LeftShoe",
--           "RightShoe"; rigid "Hair", "Hat", "Face", "Neck", "Shoulder",
--           "Front", "Back", "Waist" (RIGID, below)
--   asset   the uploaded Model with the Accessory in it (rbxassetid://…)
--   order   (optional) its layer, inner first (default by type, ORDER)
--   slot    (optional) the Shop colour slot that tints it (item.colors[slot])
local LayeredWear={}

LayeredWear.Items={
	-- (20/12, ANIMATEUR, TENUE-001) the CM series avatar's outfit: teal jacket in
	-- one piece (long sleeves, standing collar, belt sewn in, cream edges) and dark
	-- trousers with cream shin wraps and tabi feet. tools/blender/layered_wear.py
	-- from Roblox's Combined-Template (R15 armature, body cage); colours in its
	-- texture, so no slot. (21/12, v2) Textured: a SurfaceAppearance (colour,
	-- normal, roughness maps from tools/blender/layered_texture.py: weave,
	-- seams, stitching, a few folds, baked shadow), hems with a thickness, a
	-- cross-over opening.
	SetSeriesHero={
		{name="SeriesPants",type="Pants",asset="rbxassetid://89637590410774"},
		{name="SeriesJacket",type="Jacket",asset="rbxassetid://129764513141856"},
	},
	-- (26/12, ANIMATEUR, François : « oui » : the avatar's base outfit in layered clothing, on the
	-- standard block body) the navy tunic without sleeves (his choice of 25/12), its light-blue
	-- crossed edge and armholes, the red belt (tools/blender/layered_wear.py BaseTunic); the dark
	-- trousers (BasePants). Textured: weave, seams, stitching, folds (SurfaceAppearance).
	TopTunicNavy={
		{name="BaseTunic",type="Jacket",asset="rbxassetid://119343178762715"},
	},
	BottomPantsDark={
		{name="BasePants",type="Pants",asset="rbxassetid://131238913771222"},
	},
}
-- (26/12, François : « on n'utilise plus qu'une seule méthode » : the rigid pieces of
-- Shared/OutfitMeshes, on one body for everyone) retired: nothing here is loaded nor worn
-- (Server/Garment); the list stays for the record and the OUTILLEUR's batch tools.
LayeredWear.RETIRED=true

-- Inner to outer, as worn: shoes, then what is next to the skin, then over it.
LayeredWear.ORDER={LeftShoe=1,RightShoe=1,TShirt=2,Shirt=3,Pants=3,Shorts=3,Sweater=4,DressSkirt=5,Jacket=6}
-- (20/12, DEC-062: the method everywhere) What is worn but does not wrap the
-- body comes the same way: hair, headband, mask, the gourd on the back, Lee's
-- weights, a pouch at the waist. A rigid Accessory (its Handle, the body
-- attachment it is placed by, no WrapLayer), made in Blender, uploaded as a
-- Model like a garment.
LayeredWear.RIGID={Hat=true,Hair=true,Face=true,Neck=true,Shoulder=true,Front=true,Back=true,Waist=true}
-- Whether a garment wraps the body (a WrapLayer) or is held rigid.
function LayeredWear.layered(garment) return LayeredWear.ORDER[garment.type]~=nil end

function LayeredWear.garments(id)
	if LayeredWear.RETIRED then return nil end
	return id and LayeredWear.Items[id] or nil
end
function LayeredWear.order(garment)
	return garment.order or LayeredWear.ORDER[garment.type] or 3
end
-- Every garment complete (its uploaded Accessory, its type): what a test asks of the data.
function LayeredWear.complete(garment)
	return type(garment.name)=="string" and type(garment.type)=="string"
		and (LayeredWear.ORDER[garment.type]~=nil or LayeredWear.RIGID[garment.type]==true)
		and type(garment.asset)=="string" and string.match(garment.asset,"^rbxassetid://%d+$")~=nil
end

return LayeredWear
