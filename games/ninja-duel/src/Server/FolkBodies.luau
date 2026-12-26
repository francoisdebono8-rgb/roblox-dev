-- (27/11 late) The village's people on real R15 bodies (Shared/FolkLooks): one body per
-- archetype, built once from its HumanoidDescription as a player's avatar is
-- (Server/AvatarBody: the joints made Motor6Ds, the body grown to its height), its classic
-- face taken off (the Blender face goes on, Client/KonohaFolkFX), anchored, and put in
-- ReplicatedStorage.NinjaDuel.FolkBodies for every client to clone. Presentation only:
-- no Humanoid logic runs on them (the clients pose their joints).
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local FolkLooks=require(Shared.FolkLooks)
local AvatarBody=require(script.Parent.AvatarBody)
local FolkBodies={}

-- The root's height over the soles at rest, from the joints alone (seen in the game: the
-- parts of a body out of the world are not where its joints put them, and the village's cook
-- walked sunk to the knees).
function FolkBodies.lift(model)
	local links={}
	for _,d in model:GetDescendants() do
		if d:IsA("Motor6D") and d.Part0 and d.Part1 then links[d.Part1]={d.Part0,d.C0,d.C1} end
	end
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root then return 3 end
	local rest={}
	local function frame(part,depth)
		if part==root then return CFrame.new() end
		if rest[part] then return rest[part] end
		local link=links[part]
		if not link or depth>24 then return nil end
		local above=frame(link[1],depth+1)
		if not above then return nil end
		rest[part]=above*link[2]*link[3]:Inverse()
		return rest[part]
	end
	local low
	for _,name in {"LeftFoot","RightFoot"} do
		local foot=model:FindFirstChild(name)
		local at=foot and frame(foot,0)
		if at then
			local b=at.Position.Y-foot.Size.Y/2
			low=if low then math.min(low,b) else b
		end
	end
	return if low then -low else 3
end

function FolkBodies.build(id)
	local desc=FolkLooks.describe(id)
	if not desc then return nil,"no archetype" end
	local ok,model=pcall(function() return Players:CreateHumanoidModelFromDescription(desc,Enum.HumanoidRigType.R15) end)
	if not ok or not model then return nil,tostring(model) end
	-- (25/12, ANIMATEUR) the village's people get the same whole arms and legs as the players (Server/BodySkin;
	-- off since 26/12: the standard block body, Server/BodySkin.enabled)
	pcall(function() require(script.Parent.BodySkin).apply(model) end)
	pcall(AvatarBody.motorize,model)
	-- (26/12) his layered clothes (FolkLooks `wear`): on the body before it is grown, so they grow with it
	local wear=FolkLooks.ARCHETYPES[id].wear
	local hum0=model:FindFirstChildOfClass("Humanoid")
	if wear and hum0 then
		for _,asset in wear do
			local okA,acc=pcall(function()
				local m=game:GetService("InsertService"):LoadAsset(asset)
				return m:FindFirstChildWhichIsA("Accessory",true)
			end)
			if okA and acc then pcall(function() hum0:AddAccessory(acc) end) else warn("[FolkBodies] "..id..": wear "..tostring(asset)) end
		end
		model:SetAttribute("Layered",true)
	end
	-- (26/12, ANIMATEUR, the one body) on the fighters' skeleton, at his own width and depth: the
	-- village's outfits are modelled on that body (Shared/OutfitMeshes.Ref), as the players'
	if not wear then
		local sc=FolkLooks.ARCHETYPES[id].scales or {}
		local okF,joints=pcall(AvatarBody.fit,model,AvatarBody.rigScaled(sc.WidthScale or 1,sc.DepthScale or 1))
		if okF and joints then
			local root=model:FindFirstChild("HumanoidRootPart")
			if root then root.Size=Vector3.new(2,2,1) end
			model:SetAttribute("NinjaRigBody",true)
		end
	end
	-- his height (soles to the top of the head, at rest)
	local want=FolkLooks.ARCHETYPES[id].height or AvatarBody.HEIGHT
	local h=AvatarBody.restHeight(model)
	if h and h>0 then pcall(function() model:ScaleTo(model:GetScale()*want/h) end) end
	local head=model:FindFirstChild("Head")
	if head then
		-- (seen in Studio) Head 0 is now Roblox's default dynamic head: its face is painted in
		-- its texture (white skin), which hid the skin colour. The texture and the face rig go:
		-- the head takes the skin colour, the Blender face is worn over it.
		for _,d in head:GetChildren() do if d:IsA("Decal") or d:IsA("FaceControls") then d:Destroy() end end
		if head:IsA("MeshPart") then pcall(function() head.TextureID="" end) end
	end
	local hum=model:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
	for _,p in model:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored=p.Name=="HumanoidRootPart";p.CanCollide=false;p.CanQuery=false;p.CanTouch=false end
	end
	model.Name=id
	model:SetAttribute("FolkArchetype",id)
	model:SetAttribute("Lift",FolkBodies.lift(model))
	return model
end

function FolkBodies.start()
	local folder=Shared:FindFirstChild("FolkBodies")
	if folder then return folder end
	folder=Instance.new("Folder");folder.Name="FolkBodies";folder.Parent=Shared
	task.spawn(function()
		local ids=table.clone(FolkLooks.BODIES or FolkLooks.ORDER)
		for _,id in FolkLooks.PREVIEW or {} do table.insert(ids,id) end
		for _,id in ids do
			local model,why=FolkBodies.build(id)
			if model then model.Parent=folder else warn("[FolkBodies] "..id..": "..tostring(why)) end
		end
		folder:SetAttribute("Ready",true)
	end)
	return folder
end

return FolkBodies
