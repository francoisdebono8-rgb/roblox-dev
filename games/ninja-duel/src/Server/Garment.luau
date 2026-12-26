-- (20/12, DEC-061) The layered garments of Shared/LayeredWear, put on a body
-- with Humanoid:AddAccessory: Roblox fits each one to that body's own cage
-- (its WrapTargets), any avatar, and bends it with him. Server/Outfit asks
-- for them in Outfit.wear; an item with no garment here, or whose garments
-- did not load, keeps its old pieces.
--
-- (20/12, the DEV's Studio test, NinjaDuel.rbxlx in a street duel) Roblox's
-- black leather jacket and wetsuit trousers (catalog 7192549218, 9120251003)
-- put on the player's duel body, re-pivoted to World.RIG: AddAccessory holds
-- them by a RigidConstraint, the body has its 15 WrapTargets, and both follow
-- the guard (sleeves to the wrists, arms raised) and the knock-down. But a
-- game script may not set a WrapLayer's cages: CageMeshContent,
-- ReferenceMeshContent, their Ids and origins need PluginOrOpenCloud
-- (« The current thread cannot write 'CageMeshContent' »). A garment is
-- therefore never built from its meshes here: it comes whole, as the
-- ANIMATEUR made it in Studio with the Accessory Fitting Tool (WrapLayer
-- set), uploaded as a Model and loaded with InsertService:LoadAsset (tried on
-- the catalog jacket: its cages come with it).
-- Loaded once each at the server's start (Garment.preload), kept as
-- templates; wearing one clones it (no yield in Outfit.wear).
local Garment={}
local LayeredWear=require(game:GetService("ReplicatedStorage").NinjaDuel.LayeredWear)

Garment.templates={} -- [item id] = {Accessory template, …} (built), or false (failed)
Garment.reasons={}   -- [item id] = why it failed

-- The services, swapped in the headless tests.
Garment.deps={
	load=function(id) return game:GetService("InsertService"):LoadAsset(id) end,
	storage=function() return game:GetService("ReplicatedStorage") end,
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
	if not (handle and handle:IsA("BasePart")) then return nil,"asset "..id..": no Handle" end
	if not LayeredWear.layered(garment) then
		-- (DEC-062) a rigid piece (hair, headband, gourd…): placed by its attachment
		if not handle:FindFirstChildOfClass("Attachment") then return nil,"asset "..id..": its Handle has no attachment to be placed by" end
		return accessory
	end
	local layer=handle:FindFirstChildOfClass("WrapLayer")
	if not layer then return nil,"asset "..id..": its Handle has no WrapLayer" end
	pcall(function() layer.Order=LayeredWear.order(garment) end)
	return accessory
end

function Garment.build(garment)
	local accessory,why=Garment.fromAsset(garment)
	if accessory then
		Garment.inert(accessory)
		-- AddAccessory makes its own hold on the body it is put on
		for _,d in accessory:GetDescendants() do
			if d:IsA("JointInstance") or d:IsA("RigidConstraint") or d:IsA("WeldConstraint") then d:Destroy() end
		end
	end
	return accessory,why
end

-- Every item's garments, once (yields; the server's start, in the background).
function Garment.preload()
	if LayeredWear.RETIRED then return end
	Garment.loading=true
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
			if built then Garment.publish(id,built) end
		end
	end
	Garment.loading=false
end

-- (DEC-062) The clients see the same garments: the shop's and the gate's
-- previews put them on their copy of the avatar, the village's people wear
-- them. ReplicatedStorage.NinjaWear[<item id>] = its Accessories.
function Garment.publish(id,built)
	local ok=pcall(function()
		local storage=Garment.deps.storage()
		local wear=storage:FindFirstChild("NinjaWear")
		if not wear then wear=Instance.new("Folder");wear.Name="NinjaWear";wear.Parent=storage end
		local old=wear:FindFirstChild(id)
		if old then old:Destroy() end
		local folder=Instance.new("Folder");folder.Name=id
		for _,template in built do template:Clone().Parent=folder end
		folder.Parent=wear
	end)
	return ok
end

-- Whether this item is worn as layered clothing now (its garments built).
-- (26/12, ANIMATEUR, seen in ND-A91: the avatar came out in the layered tunic and the old
-- trousers, the trousers' garment still loading) an item the server is still loading is waited for
-- a few seconds before the old pieces are worn instead.
Garment.WAIT=6
function Garment.ready(id)
	if not LayeredWear.RETIRED and Garment.templates[id]==nil and Garment.loading and LayeredWear.Items[id] then
		local t0=os.clock()
		while Garment.templates[id]==nil and Garment.loading and os.clock()-t0<Garment.WAIT do task.wait(.1) end
	end
	if LayeredWear.RETIRED then return false end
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
