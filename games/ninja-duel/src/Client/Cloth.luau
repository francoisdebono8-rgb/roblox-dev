-- (DESIGN 26/12, V5) A proposal for the ANIMATEUR's garments, seen only with the new pages
-- (Client/PageKit.enabled): the six tops of the validated pictures, their cloth simulated in
-- Blender on the one body (tools/design/tenues/coudre.py), made light (alleger.py). They stand in
-- for the models of the same name (Shared/OutfitMeshes.Models), same parts, same colour slots, so
-- that everything that dresses a body or hangs a garment takes them. His files are not touched;
-- if he takes them into his own generator, this module and ClothData go.
local Cloth={put=false}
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
			made[row[1]]=made[row[1]] or {}
			-- (27/12, the one body) sewn on the fighters' own body (tools/design/tenues): placed by OutfitMeshes.Ref
			local piece=row[4];piece.on=row[2];piece.slot=row[3]
			table.insert(made[row[1]],piece)
		end
	end
	for model,list in made do if Outfits.Models[model] then Outfits.Models[model]=list end end
	-- (27/12) A whole outfit (Shared/OutfitMeshes.Sets) is made of the same garments, copied before this ran:
	-- its gi is this gi too, on the rail, in the street and on the screens.
	for set,models in Outfits.Sets or {} do
		local touched=false
		for _,model in models do if made[model] then touched=true;break end end
		if touched and Outfits.Models[set] then
			local list={}
			for _,model in models do
				for _,piece in Outfits.Models[model] or {} do
					local copy=table.clone(piece);copy.slot=model..piece.slot
					table.insert(list,copy)
				end
			end
			Outfits.Models[set]=list
		end
	end
	-- Seen from near, every garment is drawn whole (Client/MeshKit, `precise`); what was built before
	-- for the bodies of the street is built again when it is next asked for.
	for _,list in Outfits.Models do for _,piece in list do piece.precise=true end end
	-- (a garment being built while this runs is built again: OutfitDress.template sees its list changed)
	pcall(function() table.clear(require(script.Parent.OutfitDress).templates) end)
	pcall(function() table.clear(require(script.Parent.OutfitFit).pieces) end)
end
return Cloth
