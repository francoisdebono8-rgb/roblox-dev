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
-- Clothing_Cage_Template and mannequin; its render mesh and cages go up to
-- François's account; the numbers come here. Server/LayeredWear builds the
-- Accessory from them (a Handle MeshPart, a WrapLayer, the attachment it is
-- placed by) and Server/Outfit puts it on with Humanoid:AddAccessory, in
-- Konoha and in duels. An item that is not here yet keeps its old pieces.
--
-- Items[Shop item id] = its garments (a set: several), each:
--   name        the Accessory's name
--   type        the Enum.AccessoryType's name: "TShirt", "Shirt", "Sweater",
--               "Jacket", "Pants", "Shorts", "DressSkirt", "LeftShoe", "RightShoe"
--   mesh        the render mesh (rbxassetid://…), skinned
--   inner       the inner cage (rbxassetid://…): WrapLayer's reference mesh
--   outer       the outer cage (rbxassetid://…): WrapLayer's cage mesh
--   texture     (optional) its colour map (rbxassetid://…)
--   attachment  (optional) the body attachment it is placed by
--               (default "BodyFrontAttachment"), `at` its CFrame on the Handle
--   cageOrigin, referenceOrigin  (optional) the WrapLayer's origins, as imported
--   order       (optional) its layer, inner first (default by type, ORDER)
--   slot        (optional) the Shop colour slot that tints it (item.colors[slot])
local LayeredWear={}

LayeredWear.Items={}

-- Inner to outer, as worn: shoes, then what is next to the skin, then over it.
LayeredWear.ORDER={LeftShoe=1,RightShoe=1,TShirt=2,Shirt=3,Pants=3,Shorts=3,Sweater=4,DressSkirt=5,Jacket=6}

function LayeredWear.garments(id)
	return id and LayeredWear.Items[id] or nil
end
function LayeredWear.order(garment)
	return garment.order or LayeredWear.ORDER[garment.type] or 3
end
-- Every garment complete (its mesh and both cages): what a test asks of the data.
function LayeredWear.complete(garment)
	local function id(v) return type(v)=="string" and string.match(v,"^rbxassetid://%d+$")~=nil end
	return type(garment.name)=="string" and type(garment.type)=="string" and LayeredWear.ORDER[garment.type]~=nil
		and id(garment.mesh) and id(garment.inner) and id(garment.outer)
		and (garment.texture==nil or id(garment.texture))
end

return LayeredWear
