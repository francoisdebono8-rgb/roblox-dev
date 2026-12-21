-- The bandit of the clips (an original villain: the Beetle captain, violet
-- lacquer and ivory mandibles): a real Roblox body in the current layered clothing, drawn on
-- this screen in place of the duel's foe, whose joints it follows.
local RS = game:GetService("RunService")
local COAT, TROUSERS, HOOD = Color3.fromRGB(66, 40, 74), Color3.fromRGB(44, 42, 56), Color3.fromRGB(36, 33, 39)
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
		LeftHand = INK, RightHand = INK, LeftUpperLeg = TROUSERS, RightUpperLeg = TROUSERS, LeftLowerLeg = TROUSERS, RightLowerLeg = TROUSERS, LeftFoot = INK, RightFoot = INK, Head = SKIN }
	local bc = d:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
	for n, c in BODY do local p = d:FindFirstChild(n) if p then p.Color = c p.Transparency = 0 if p:IsA("MeshPart") then pcall(function() p.TextureID = "" end) end end end
	local head = d:FindFirstChild("Head")
	for _, x in head:GetChildren() do if x:IsA("Decal") or x:IsA("SurfaceAppearance") or x:IsA("FaceControls") or x:IsA("SurfaceGui") then x:Destroy() end end
	-- the Beetle captain (an original villain): a lacquered helmet with two ivory
	-- mandibles, a dark visor and lit eyes, shell plates on the shoulders, two
	-- wing cases on the back, an ivory cord at the waist
	local LACQUER, IVORY, VISOR, GLOW = Color3.fromRGB(92, 48, 140), Color3.fromRGB(238, 226, 198), Color3.fromRGB(18, 14, 24), Color3.fromRGB(190, 255, 90)
	local function shell(to, name, size, cf, color)
		local p = piece(to, name, size, cf, color) p.Reflectance = 0.08
		local me = Instance.new("SpecialMesh") me.MeshType = Enum.MeshType.Sphere me.Parent = p
		return p
	end
	local helm = head:Clone() helm:ClearAllChildren() helm.Name = "Helmet" helm.Size = head.Size * 1.14 helm.Color = LACQUER helm.Material = Enum.Material.SmoothPlastic helm.Reflectance = 0.08
	glue(helm, head, CFrame.new(0, 0.05, 0.02))
	local z = -head.Size.Z * 0.57
	piece(head, "Visor", Vector3.new(1.12, 0.42, 0.1), CFrame.new(0, 0.08, z), VISOR)
	piece(head, "Crest", Vector3.new(0.12, 0.5, 0.12), CFrame.new(0, 0.5, z + 0.02), IVORY)
	for _, k in { -1, 1 } do
		local eye = piece(head, "Eye", Vector3.new(0.34, 0.13, 0.06), CFrame.new(k * 0.28, 0.08, z - 0.05) * CFrame.Angles(0, 0, math.rad(k * 20)), GLOW)
		eye.Material = Enum.Material.Neon
		local cf = CFrame.new(k * 0.34, 0.42, z * 0.85) * CFrame.Angles(math.rad(-22), 0, math.rad(-k * 55))
		for i, seg in { { 0.46, 0, 0.22 }, { 0.42, 48, 0.18 }, { 0.36, 48, 0.12 } } do
			cf *= CFrame.Angles(0, 0, math.rad(k * seg[2]))
			piece(head, "Mandible" .. i, Vector3.new(seg[3], seg[1] + 0.06, seg[3]), cf * CFrame.new(0, seg[1] / 2, 0), IVORY)
			cf *= CFrame.new(0, seg[1], 0)
		end
		local arm = d:FindFirstChild(k < 0 and "LeftUpperArm" or "RightUpperArm")
		shell(arm, "Plate", Vector3.new(1.35, 0.8, 1.4), CFrame.new(k * 0.12, 0.42, 0), LACQUER)
		shell(arm, "PlateLow", Vector3.new(1.2, 0.62, 1.25), CFrame.new(k * 0.14, 0.02, 0), IVORY)
	end
	local torso = d:FindFirstChild("UpperTorso")
	for _, k in { -1, 1 } do
		shell(torso, "WingCase", Vector3.new(1.05, 2.3, 0.55), CFrame.new(k * 0.48, -0.15, 0.72) * CFrame.Angles(math.rad(-10), 0, math.rad(k * 9)), LACQUER)
	end
	piece(torso, "Cord", Vector3.new(2.14, 0.2, 1.16), CFrame.new(0, -0.62, 0), IVORY)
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