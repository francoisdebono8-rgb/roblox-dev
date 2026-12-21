-- The bandit of the clips (an original character: brown coat, dark hood,
-- mustard scarf): a real Roblox body in the current layered clothing, drawn on
-- this screen in place of the duel's foe, whose joints it follows.
local RS = game:GetService("RunService")
local COAT, TROUSERS, HOOD = Color3.fromRGB(74, 52, 38), Color3.fromRGB(38, 35, 40), Color3.fromRGB(36, 33, 39)
local SCARF, SKIN, INK = Color3.fromRGB(214, 146, 34), Color3.fromRGB(226, 178, 138), Color3.fromRGB(20, 16, 20)
local state = { log = {} }
_G.NDDouble = state
local function fighters()
	local nd = workspace:FindFirstChild("NinjaDuels")
	local a, b
	if nd then for _, duel in nd:GetChildren() do
		a = duel:FindFirstChild("PlayerFighter") or a
		b = duel:FindFirstChild("AIFighter") or b
	end end
	return a, b
end
local function glue(part, to, cf)
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, false, true
	part.CFrame = to.CFrame * cf
	local w = Instance.new("Weld") w.Part0, w.Part1, w.C0 = to, part, cf w.Parent = part
	part.Parent = to.Parent
end
local function piece(to, name, size, cf, color, shape)
	local p = Instance.new("Part") p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	glue(p, to, cf) return p
end
local function build(src)
	src.Archivable = true
	local d = src:Clone() d.Name = "TollBandit"
	for _, x in d:GetDescendants() do
		if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Sound") or x:IsA("BillboardGui") or x:IsA("Highlight") or x:IsA("ParticleEmitter") then x:Destroy() end
	end
	local old = d:FindFirstChild("NinjaOutfit") if old then old:Destroy() end
	for _, x in d:GetChildren() do
		if x:IsA("Accessory") then
			local h = x:FindFirstChild("Handle")
			local layer = h and h:FindFirstChildOfClass("WrapLayer")
			if not layer then x:Destroy() else
				local sa = h:FindFirstChildOfClass("SurfaceAppearance")
				if sa then local ok = pcall(function() sa.ColorMap = "" end) if not ok then sa:Destroy() table.insert(state.log, "SA removed") end end
				pcall(function() h.TextureID = "" end)
				h.Material = Enum.Material.Fabric
				h.Color = (x.AccessoryType == Enum.AccessoryType.Pants) and TROUSERS or COAT
				table.insert(state.log, x.Name .. " layered")
			end
		end
	end
	local KEEP = { HumanoidRootPart = true, UpperTorso = true, LowerTorso = true, Head = true, LeftUpperArm = true, RightUpperArm = true, LeftLowerArm = true, RightLowerArm = true,
		LeftHand = true, RightHand = true, LeftUpperLeg = true, RightUpperLeg = true, LeftLowerLeg = true, RightLowerLeg = true, LeftFoot = true, RightFoot = true }
	for _, x in d:GetChildren() do if not (KEEP[x.Name] or x:IsA("Humanoid") or x:IsA("Accessory")) then x:Destroy() end end
	for name in KEEP do local p = d:FindFirstChild(name) if p then for _, x in p:GetChildren() do if x:IsA("BasePart") or x:IsA("Model") then x:Destroy() end end end end
	local BODY = { UpperTorso = COAT, LowerTorso = TROUSERS, LeftUpperArm = COAT, RightUpperArm = COAT, LeftLowerArm = COAT, RightLowerArm = COAT,
		LeftHand = SKIN, RightHand = SKIN, LeftUpperLeg = TROUSERS, RightUpperLeg = TROUSERS, LeftLowerLeg = TROUSERS, RightLowerLeg = TROUSERS, LeftFoot = INK, RightFoot = INK, Head = SKIN }
	local bc = d:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
	for n, c in BODY do local p = d:FindFirstChild(n) if p then p.Color = c p.Transparency = 0 if p:IsA("MeshPart") then pcall(function() p.TextureID = "" end) end end end
	local head = d:FindFirstChild("Head")
	for _, x in head:GetChildren() do if x:IsA("Decal") or x:IsA("SurfaceAppearance") or x:IsA("FaceControls") or x:IsA("SurfaceGui") then x:Destroy() end end
	-- the hood: the head's own shape, a little larger, a slit for the eyes
	local hood = head:Clone() hood:ClearAllChildren() hood.Name = "Hood" hood.Size = head.Size * 1.1 hood.Color = HOOD hood.Material = Enum.Material.SmoothPlastic
	glue(hood, head, CFrame.new(0, 0.04, 0.02))
	local z = -head.Size.Z * 0.55
	piece(head, "Slit", Vector3.new(1.06, 0.4, 0.08), CFrame.new(0, 0.12, z), SKIN)
	for _, k in { -1, 1 } do
		piece(head, "Eye", Vector3.new(0.17, 0.24, 0.05), CFrame.new(k * 0.27, 0.09, z - 0.05), INK)
		piece(head, "Brow", Vector3.new(0.42, 0.09, 0.06), CFrame.new(k * 0.28, 0.28, z - 0.06) * CFrame.Angles(0, 0, math.rad(k * 16)), INK)
	end
	local torso = d:FindFirstChild("UpperTorso")
	piece(torso, "Scarf", Vector3.new(0.46, 1.62, 1.62), CFrame.new(0, 0.72, 0) * CFrame.Angles(0, 0, math.rad(90)), SCARF, Enum.PartType.Cylinder)
	piece(torso, "ScarfTail", Vector3.new(0.42, 1.25, 0.1), CFrame.new(0.42, 0.12, 0.62) * CFrame.Angles(math.rad(-8), 0, math.rad(-10)), SCARF)
	piece(torso, "Belt", Vector3.new(2.12, 0.24, 1.14), CFrame.new(0, -0.62, 0), SCARF)
	local hum = d:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff pcall(function() hum.EvaluateStateMachine = false end) end
	local root = d:FindFirstChild("HumanoidRootPart") root.Anchored = true root.Transparency = 1
	state.motors = {}
	for _, x in d:GetDescendants() do
		if x:IsA("BasePart") then x.CanCollide = false x.CanQuery = false x.CanTouch = false end
		if x:IsA("Motor6D") and x.Part0 and x.Part1 then x.Transform = CFrame.identity table.insert(state.motors, x) end
	end
	d.Parent = workspace
	return d
end
pcall(function() RS:UnbindFromRenderStep("NDTollDouble") end)
local hidden = setmetatable({}, { __mode = "k" })
RS:BindToRenderStep("NDTollDouble", Enum.RenderPriority.Last.Value + 10, function()
	local a, b = fighters()
	if not b then if state.model then state.model:Destroy() state.model, state.foe = nil, nil end return end
	if b ~= state.foe then if state.model then state.model:Destroy() end state.model, state.foe = nil, b end
	for _, p in b:GetDescendants() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = 1
			if not hidden[p] then hidden[p] = true for _, x in p:GetChildren() do if x:IsA("Decal") or x:IsA("SurfaceGui") then pcall(function() if x:IsA("Decal") then x.Transparency = 1 else x.Enabled = false end end) end end end
		elseif p:IsA("Highlight") then p.Enabled = false end
	end
	if not state.model and a then
		local layers = 0
		for _, x in a:GetChildren() do if x:IsA("Accessory") then local h = x:FindFirstChild("Handle") if h and h:FindFirstChildOfClass("WrapLayer") then layers += 1 end end end
		if layers >= 2 then local ok, r = pcall(build, a) if ok then state.model = r else table.insert(state.log, "ERR " .. tostring(r)) state.model = nil end end
	end
	local d = state.model
	if not d then return end
	d.HumanoidRootPart.CFrame = b.HumanoidRootPart.CFrame
	for _, m in state.motors do
		local p0, p1 = b:FindFirstChild(m.Part0.Name), b:FindFirstChild(m.Part1.Name)
		if p0 and p1 then m.C0 = p0.CFrame:ToObjectSpace(p1.CFrame) * m.C1 end
	end
end)
return true