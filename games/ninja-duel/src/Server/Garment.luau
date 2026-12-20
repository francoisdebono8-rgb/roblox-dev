-- (20/12, DEC-061) The layered garments of Shared/LayeredWear, built on the
-- server and put on a body with Humanoid:AddAccessory: Roblox fits each one
-- to that body's own cage (its WrapTargets), any avatar, and bends it with
-- him. Server/Outfit asks for them in Outfit.wear; an item with no garment
-- here, or whose garments are not loaded yet, keeps its old pieces.
--
-- A garment comes one of two ways (Shared/LayeredWear):
--   * `asset`: a Model the ANIMATEUR uploaded with the Accessory Fitting
--     Tool's Accessory in it, WrapLayer set (InsertService:LoadAsset). The
--     sure way: nothing of the WrapLayer is set by a script.
--   * `mesh` + `inner` + `outer`: the render mesh and its two cages, built
--     here (AssetService:CreateMeshPartAsync for the Handle, a WrapLayer with
--     its reference and cage meshes).
-- Built once each at the server's start (Garment.preload), kept as
-- templates; wearing one clones it (no yield in Outfit.wear).
local Garment={}
local LayeredWear=require(game:GetService("ReplicatedStorage").NinjaDuel.LayeredWear)

Garment.templates={} -- [item id] = {Accessory template, …} (built), or false (failed)
Garment.reasons={}   -- [item id] = why it failed

-- The services, swapped in the headless tests.
Garment.deps={
	load=function(id) return game:GetService("InsertService"):LoadAsset(id) end,
	meshPart=function(uri)
		local AssetService=game:GetService("AssetService")
		-- full detail at any distance, no physics shape (cloth never collides)
		local options=nil
		pcall(function() options={RenderFidelity=Enum.RenderFidelity.Precise,CollisionFidelity=Enum.CollisionFidelity.Box} end)
		local ok,part=pcall(function() return AssetService:CreateMeshPartAsync(Content.fromUri(uri),options) end)
		if ok and part then return part end
		return AssetService:CreateMeshPartAsync(uri,options)
	end,
}

local function number(uri) return tonumber(string.match(tostring(uri or ""),"(%d+)$")) end

-- Cloth never collides, is never hit nor touched, weighs nothing.
function Garment.inert(accessory)
	for _,p in accessory:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true
		end
	end
end

local function setContent(object,contentKey,idKey,uri)
	local ok=pcall(function() (object::any)[contentKey]=Content.fromUri(uri) end)
	if not ok then ok=pcall(function() (object::any)[idKey]=uri end) end
	return ok
end

-- The Accessory of one garment, built from its mesh and cages; nil, why.
function Garment.fromMeshes(garment)
	local ok,handle=pcall(Garment.deps.meshPart,garment.mesh)
	if not ok or not handle then return nil,"mesh "..tostring(garment.mesh)..": "..tostring(handle) end
	handle.Name="Handle"
	if garment.texture then pcall(function() (handle::any).TextureID=garment.texture end) end
	local layer=Instance.new("WrapLayer")
	if not setContent(layer,"ReferenceMeshContent","ReferenceMeshId",garment.inner) then return nil,"inner cage not settable" end
	if not setContent(layer,"CageMeshContent","CageMeshId",garment.outer) then return nil,"outer cage not settable" end
	pcall(function() layer.Order=LayeredWear.order(garment) end)
	if garment.cageOrigin then pcall(function() (layer::any).CageOrigin=garment.cageOrigin end) end
	if garment.referenceOrigin then pcall(function() (layer::any).ReferenceOrigin=garment.referenceOrigin end) end
	layer.Parent=handle
	local at=Instance.new("Attachment")
	at.Name=garment.attachment or "BodyFrontAttachment"
	if garment.at then at.CFrame=garment.at end
	at.Parent=handle
	local accessory=Instance.new("Accessory")
	accessory.Name=garment.name
	pcall(function() accessory.AccessoryType=(Enum.AccessoryType::any)[garment.type] end)
	handle.Parent=accessory
	return accessory
end

-- The Accessory in an uploaded Model; nil, why.
function Garment.fromAsset(garment)
	local id=number(garment.asset)
	if not id then return nil,"asset "..tostring(garment.asset) end
	local ok,model=pcall(Garment.deps.load,id)
	if not ok or not model then return nil,"asset "..id..": "..tostring(model) end
	local accessory=if model:IsA("Accessory") then model else model:FindFirstChildWhichIsA("Accessory",true)
	if not accessory then return nil,"asset "..id..": no Accessory in it" end
	accessory=accessory:Clone()
	accessory.Name=garment.name or accessory.Name
	pcall(function() model:Destroy() end)
	local handle=accessory:FindFirstChild("Handle")
	local layer=handle and handle:FindFirstChildOfClass("WrapLayer")
	if not layer then return nil,"asset "..id..": its Handle has no WrapLayer" end
	if garment.order or LayeredWear.ORDER[garment.type] then pcall(function() layer.Order=LayeredWear.order(garment) end) end
	return accessory
end

function Garment.build(garment)
	local accessory,why
	if garment.asset then accessory,why=Garment.fromAsset(garment) else accessory,why=Garment.fromMeshes(garment) end
	if accessory then Garment.inert(accessory) end
	return accessory,why
end

-- Every item's garments, once (yields; the server's start, in the background).
function Garment.preload()
	for id,garments in LayeredWear.Items do
		if Garment.templates[id]==nil then
			local built={}
			for _,garment in garments do
				local accessory,why=Garment.build(garment)
				if not accessory then
					built=false;Garment.reasons[id]=garment.name..": "..tostring(why)
					warn("[Garment] "..id.." "..Garment.reasons[id])
					break
				end
				accessory:SetAttribute("NinjaSlot",garment.slot)
				table.insert(built,accessory)
			end
			Garment.templates[id]=built
		end
	end
end

-- Whether this item is worn as layered clothing now (its garments built).
function Garment.ready(id)
	local built=Garment.templates[id]
	return type(built)=="table" and #built>0
end

-- Puts the item's garments on `model` (its Humanoid fits them). Returns the
-- accessories put on, or nil (not ready: wear the old pieces).
function Garment.wear(model,id,colors)
	if not Garment.ready(id) then return nil end
	local hum=model and model:FindFirstChildOfClass("Humanoid")
	local worn={}
	for _,template in Garment.templates[id] do
		local accessory=template:Clone()
		accessory:SetAttribute("NinjaOutfit","layered:"..id)
		accessory:SetAttribute("NinjaItem",id)
		local slot=accessory:GetAttribute("NinjaSlot")
		local c=slot and colors and colors[slot]
		local handle=accessory:FindFirstChild("Handle")
		if c and handle and handle:IsA("BasePart") then handle.Color=Color3.fromRGB(c[1],c[2],c[3]) end
		local ok=hum and pcall(function() hum:AddAccessory(accessory) end)
		if not ok then accessory.Parent=model end
		table.insert(worn,accessory)
	end
	return worn
end

return Garment
