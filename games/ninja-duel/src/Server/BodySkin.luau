--!nonstrict
-- (25/12, ANIMATEUR, François : « peu importe la tenue, le corps doit être entier », « fais juste
-- un modèle toi-même ») Every avatar's arms and legs in the game are the ANIMATEUR's skinned limbs
-- (tools/blender/body_skinned.py): Roblox's blocky body at the standard sizes, but each arm and
-- each leg one mesh weighted across its joints, cut into the R15 parts at shared rings. Bent, the
-- elbow and the knee stay whole, where two rigid blocks opened a notch (seen on his avatar, bundle
-- 86500008, in the guard). Each part keeps the body's own size, colour and rig attachments, so the
-- skeleton, the clips and the outfits (fitted to the standard sizes) are unchanged.
local InsertService=game:GetService("InsertService")
local BodySkin={}
BodySkin.ASSET=86070032305372   -- the Model of the 12 skinned limb parts (ids.json: corps_skinne)
BodySkin.PARTS={"RightUpperArm","RightLowerArm","RightHand","LeftUpperArm","LeftLowerArm","LeftHand",
	"RightUpperLeg","RightLowerLeg","RightFoot","LeftUpperLeg","LeftLowerLeg","LeftFoot"}
-- (26/12, François : « notre corps doit être logique, on a beaucoup de problèmes avec le corps chelou
-- partout dans le jeu » ; « celui qui casse le moins notre moteur de combat ») Off: every body is
-- Roblox's standard block body again, the one the combat engine and the layered clothes are made on.
BodySkin.enabled=false
local source=nil
local loading=false

-- the asset, loaded once (yields)
function BodySkin.source()
	if source~=nil then return source or nil end
	while loading do task.wait() end
	if source~=nil then return source or nil end
	loading=true
	local ok,m=pcall(function() return InsertService:LoadAsset(BodySkin.ASSET) end)
	loading=false
	source=if ok and m then m else false
	return source or nil
end

-- The skinned limbs on `model` (an R15 body with its Humanoid); returns how many parts were put on.
function BodySkin.apply(model)
	if not BodySkin.enabled or not model then return 0 end
	local hum=model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.RigType~=Enum.HumanoidRigType.R15 then return 0 end
	local src=BodySkin.source()
	if not src then return 0 end
	local n=0
	for _,name in BodySkin.PARTS do
		local old=model:FindFirstChild(name)
		local new=src:FindFirstChild(name,true)
		if old and old:IsA("BasePart") and new and not old:GetAttribute("NinjaSkinned") then
			local p=new:Clone()
			for _,ch in p:GetChildren() do if ch:IsA("Attachment") or ch:IsA("JointInstance") then ch:Destroy() end end
			for _,ch in old:GetChildren() do if ch:IsA("Attachment") then ch:Clone().Parent=p end end
			p.Name=name
			p.Size=old.Size
			p.Color=old.Color
			p.Material=old.Material
			p.CanCollide=old.CanCollide;p.CanQuery=old.CanQuery;p.CanTouch=old.CanTouch;p.Massless=old.Massless
			p:SetAttribute("NinjaSkinned",true)
			local ok=pcall(function() hum:ReplaceBodyPartR15(Enum.BodyPartR15[name],p) end)
			if ok then n+=1 end
		end
	end
	-- (seen in Studio: ReplaceBodyPartR15 left the new parts without their joints; loose, they fell
	-- out of the world) the joints rebuilt from the attachments
	if n>0 then pcall(function() hum:BuildRigFromAttachments() end) end
	return n
end

return BodySkin
