-- (DESIGN 26/12, V5) A proposal for the ANIMATEUR's garments, seen only with the new pages
-- (Client/PageKit.enabled): the six tops of the validated pictures, their cloth simulated in
-- Blender (tools/design/v4/wear.py), made light (tools/design/atelier_v5/cloth5.py). They stand in
-- for the models of the same name (Shared/OutfitMeshes.Models), same parts, same colour slots, so
-- that everything that dresses a body or hangs a garment takes them. His files are not touched;
-- if he takes them into his own generator, this module and ClothData go.
local Cloth={put=false}
Cloth.LIFT={Trim="auto",Collar="auto",Belt="auto"}
function Cloth.wear()
	if Cloth.put then return end
	Cloth.put=true
	local ok,Outfits=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.OutfitMeshes) end)
	if not ok then return end
	local made={}
	for i=1,99 do
		local module=script.Parent:FindFirstChild("ClothData"..i)
		if not module then break end
		for _,row in require(module) do
			-- (seen in the workshop: a ring of cloth beside the elbow) its short sleeve stops at the elbow
			if row[1]=="HighCollar" and string.find(row[2],"LowerArm") then continue end
			made[row[1]]=made[row[1]] or {}
			-- (26/12, the one body) sewn on Roblox's standard sizes: placed by those (OutfitDress.refOf)
			local piece=row[4];piece.on=row[2];piece.slot=row[3];piece.std=true
			-- (27/12, ANIMATEUR, seen in a duel, ND-A99: the tunic's cream edge read grey) a top's second
			-- colours (its edges, its collar, its sash) came out of the sewing with their shading at 0.42
			-- (107 of 255, every vertex; its cloth's are near 1): lifted back to the cloth's light, only
			-- while they are dark (MeshKit `gain="auto"`): a sewing with the right shading is left as it is
			if Cloth.LIFT[piece.slot] then piece.gain=Cloth.LIFT[piece.slot] end
			table.insert(made[row[1]],piece)
		end
	end
	for model,list in made do if Outfits.Models[model] then Outfits.Models[model]=list end end
	-- Seen from near, every garment is drawn whole (Client/MeshKit, `precise`); what was built before
	-- for the bodies of the street is built again when it is next asked for.
	for _,list in Outfits.Models do for _,piece in list do piece.precise=true end end
	-- (a garment being built while this runs is built again: OutfitDress.template sees its list changed)
	pcall(function() table.clear(require(script.Parent.OutfitDress).templates) end)
	pcall(function() table.clear(require(script.Parent.OutfitFit).pieces) end)
end
return Cloth
