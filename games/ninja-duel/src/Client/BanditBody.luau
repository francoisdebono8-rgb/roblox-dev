-- (22/12, François: « tenue du bandit par-dessus Lee, on abandonne ces tenues »)
-- The forest's bandit in his own body: one mesh a bone, his head, his hair, his
-- jacket, his gloves (tools/blender/bandit_game.py, Shared/BanditLook), worn by
-- a rig or a duel's body in place of the parts under them, which are hidden.
-- Nothing of another fighter is left on him. Client/KonohaRogueFX calls it for
-- the bandit and the village's rogues; until his meshes are published
-- (Shared/BanditMeshes, same prints) it says no and the old look stays.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local MeshKit=require(script.Parent.MeshKit)

local Bandit={}
local okLook,Look=pcall(function() return require(Shared.BanditLook) end)
local okIds,Meshes=pcall(function() return require(Shared.BanditMeshes) end)
Bandit.Look=okLook and Look or nil

-- (pure) His pieces as MeshKit loads them, or nil while one is missing or old.
function Bandit.specs(look,meshes)
	if type(look)~="table" or type(meshes)~="table" then return nil end
	return MeshKit.published(look,meshes).V1_Bandit
end
Bandit.list=okLook and okIds and Bandit.specs(Look,Meshes) or nil
function Bandit.on() return Bandit.list~=nil end
Bandit.build=MeshKit.build

local built=nil      -- piece -> its template
local building=false
-- Every piece loaded once on this screen (yields). Returns the templates or nil.
function Bandit.prepare()
	if not Bandit.list then return nil end
	while building do task.wait(.1) end
	if built then return built end
	building=true
	local out,n,left={},0,#Bandit.list
	-- (01/01/2027) all at once: one after the other, his sixteen pieces were as many waits
	for _,spec in Bandit.list do
		task.spawn(function()
			local ok,part=pcall(Bandit.build,spec)
			if ok and part then out[spec.name]=part;n+=1 end
			left-=1
		end)
	end
	while left>0 do task.wait() end
	building=false
	if n==#Bandit.list then built=out end
	return built
end

-- A part kept hidden on this screen, whatever writes it again.
function Bandit.hide(part)
	if part.Transparency~=1 then part.Transparency=1 end
	pcall(function()
		part:GetPropertyChangedSignal("Transparency"):Connect(function()
			if part.Transparency~=1 then part.Transparency=1 end
		end)
	end)
end
-- Every bone his pieces go on is there (a duel's body may still be on its way to this screen).
function Bandit.whole(model):boolean
	for _,spec in Bandit.list or {} do
		local on=model:FindFirstChild(Bandit.Look.On[spec.name] or spec.name)
		if not (on and on:IsA("BasePart")) then return false end
	end
	return Bandit.list~=nil
end
-- Puts him on a body (R15 parts named as the duel's): each piece on its bone,
-- all of them or none. Returns how many.
function Bandit.wear(model)
	local t=Bandit.prepare()
	if not t or not model.Parent then return 0 end
	if not Bandit.whole(model) then return 0 end
	local worn={}
	for _,spec in Bandit.list do
		local on=model:FindFirstChild(Bandit.Look.On[spec.name] or spec.name)
		local p=t[spec.name]:Clone()
		p.Name="Bandit"..spec.name
		p.CFrame=on.CFrame*CFrame.new(spec.o[1],spec.o[2],spec.o[3])
		p.Anchored=false;p.Massless=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
		p.CastShadow=spec.name~="Face"
		local w=Instance.new("WeldConstraint");w.Part0=on;w.Part1=p;w.Parent=p
		table.insert(worn,p)
	end
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name~="HumanoidRootPart" then Bandit.hide(d)
		elseif d:IsA("SurfaceGui") then d.Enabled=false
		elseif d:IsA("Decal") then d.Transparency=1 end
	end
	for _,p in worn do p.Parent=model end
	-- (his face is his own: no page lays another on it, Client/FaceCam.keeps)
	model:SetAttribute("NinjaOwnFace",true)
	return #worn
end

return Bandit
