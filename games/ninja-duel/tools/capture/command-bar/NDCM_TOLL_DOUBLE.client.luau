-- The bandit of the clips (original villains: _G.NDLook "broken", bone white
-- mended in gold, or "lantern", a deep blue hood and a lit lantern): a real Roblox body in the current layered clothing, drawn on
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
-- "rover": the Tollkeeper, an original adult ninja modelled in Blender
-- (tools/blender/rodeur_model.py). He has his own proportions: each bone takes the
-- turn of the fighter's bone, the joints are his, his feet stay at the fighter's.
local ROVER = 0.93
local function buildRover()
	local Mesh = require(game.ReplicatedStorage.NDCM_TollMesh)
	local d = Instance.new("Model") d.Name = "TollBandit"
	local bones, own = {}, {}
	for _, q in Mesh.Bones do bones[q[1]] = true end
	Mesh.each(function(info, template)
		if not bones[info.on] then return end
		local p = template:Clone()
		p.Size, p.Anchored = p.Size * ROVER, true
		p.Parent = d
		table.insert(own, { p = p, on = info.on, cf = CFrame.new(info.c * ROVER) })
	end)
	local ink = Instance.new("Highlight")
	ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.1, Enum.HighlightDepthMode.Occluded
	ink.Adornee, ink.Parent = d, d
	d.Parent = workspace
	state.rover = { own = own, bones = Mesh.Bones }
	table.insert(state.log, "rover " .. #own)
	return d
end
local function low(cf, size)
	local y = math.huge
	for _, x in { -0.5, 0.5 } do for _, z in { -0.5, 0.5 } do y = math.min(y, (cf * Vector3.new(0, -size.Y / 2, z * size.Z)).Y, (cf * Vector3.new(x * size.X, -size.Y / 2, 0)).Y) end end
	return y
end
local function poseRover(b)
	local lt = b:FindFirstChild("LowerTorso") if not lt then return end
	local at = {}
	for _, q in state.rover.bones do
		local src = b:FindFirstChild(q[1]) if not src then return end
		local rot = src.CFrame.Rotation
		at[q[1]] = q[2] and CFrame.new((at[q[2]] * CFrame.new(q[3] * ROVER)).Position) * rot or CFrame.new(lt.Position) * rot
	end
	local theirs, mine = math.huge, math.huge
	for _, s in { "LeftFoot", "RightFoot" } do
		theirs = math.min(theirs, low(b[s].CFrame, b[s].Size))
		for _, z in { 0.2, -0.55 } do mine = math.min(mine, (at[s] * Vector3.new(0, -0.39 * ROVER, z * ROVER)).Y) end
	end
	local up = math.clamp((lt.CFrame.UpVector.Y - 0.25) / 0.45, 0, 1)
	local lift = Vector3.new(0, (theirs - mine) * up, 0)
	for k, cf in at do at[k] = cf + lift end
	for _, x in state.rover.own do x.p.CFrame = at[x.on] * x.cf end
	state.at = at
end
local function build(src)
	local rogue = _G.NDLook == "rogue"
	if rogue then COAT, TROUSERS = INK, INK elseif _G.NDLook == "keeper" then COAT, TROUSERS = Color3.fromRGB(44, 47, 60), Color3.fromRGB(34, 34, 46) elseif _G.NDLook == "lantern" then COAT, TROUSERS = Color3.fromRGB(28, 38, 70), Color3.fromRGB(30, 30, 42) else COAT, TROUSERS = Color3.fromRGB(226, 220, 206), Color3.fromRGB(40, 38, 46) end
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
			if not layer then x:Destroy() elseif rogue then
				-- the avatar's garments under another dye: teal turns black, white turns red
				local sa = h:FindFirstChildOfClass("SurfaceAppearance")
				if sa then sa.Color = (x.AccessoryType == Enum.AccessoryType.Pants) and Color3.fromRGB(150, 60, 64) or Color3.fromRGB(190, 40, 44) end
				table.insert(state.log, x.Name .. " dyed")
			else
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
	if _G.NDLook ~= "lantern" then d.LowerTorso.Color = COAT end
	local head = d:FindFirstChild("Head")
	for _, x in head:GetChildren() do if x:IsA("Decal") or x:IsA("SurfaceAppearance") or x:IsA("FaceControls") or x:IsA("SurfaceGui") then x:Destroy() end end
	local torso = d:FindFirstChild("UpperTorso")
	local z = -head.Size.Z * 0.52
	local function shell(to, name, size, cf, color)
		local p = piece(to, name, size, cf, color)
		local me = Instance.new("SpecialMesh") me.MeshType = Enum.MeshType.Sphere me.Parent = p
		return p
	end
	if rogue then
		-- the toll bandit (original, tools/blender/bandit_model.py): the avatar's own
		-- body, his face, hair and gear on it
		local Mesh = require(game.ReplicatedStorage.NDCM_TollMesh)
		Mesh.each(function(info, template)
			local body = d:FindFirstChild(info.on)
			if body then glue(template:Clone(), body, CFrame.new(info.c)) end
		end)
		local ink = Instance.new("Highlight")
		ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.1, Enum.HighlightDepthMode.Occluded
		ink.Adornee, ink.Parent = d, d
	elseif _G.NDLook == "keeper" then
		-- the Tollkeeper (an original villain modelled in Blender, tools/blender/
		-- percepteur_model.py): its meshes come from NDCM_TollMesh
		local Mesh = require(game.ReplicatedStorage.NDCM_TollMesh)
		head.Transparency = 1
		Mesh.each(function(info, template)
			local body = d:FindFirstChild(info.on)
			if not body then return end
			local k = body.Size / Mesh.Ref[info.on]
			local p = template:Clone()
			p.Size = p.Size * k
			glue(p, body, CFrame.new(info.c * k))
		end)
		-- the ink line round him, as on the avatar
		local ink = Instance.new("Highlight")
		ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.1, Enum.HighlightDepthMode.Occluded
		ink.Adornee, ink.Parent = d, d
		table.insert(state.log, "head " .. tostring(head.Size) .. " torso " .. tostring(torso.Size) .. " arm " .. tostring(d.LeftUpperArm.Size) .. " low " .. tostring(d.LowerTorso.Size))
	elseif _G.NDLook == "lantern" then
		-- the Drowned Lanterns (an original clan): a deep blue hood, no face but
		-- two pale eyes, a torn mantle edged in sea green, a lit lantern at the hip
		local NIGHT, EDGE, VOID, PALE, AMBER = Color3.fromRGB(34, 48, 92), Color3.fromRGB(96, 206, 178), Color3.fromRGB(8, 9, 16), Color3.fromRGB(214, 255, 244), Color3.fromRGB(255, 176, 64)
		local hood = head:Clone() hood:ClearAllChildren() hood.Name = "Hood" hood.Size = head.Size * 1.26 hood.Color = NIGHT hood.Material = Enum.Material.SmoothPlastic
		glue(hood, head, CFrame.new(0, 0.1, 0.1))
		shell(head, "Peak", Vector3.new(0.9, 0.8, 1.1), CFrame.new(0, 0.62, 0.45) * CFrame.Angles(math.rad(35), 0, 0), NIGHT)
		shell(head, "Void", Vector3.new(1.08, 1.12, 0.5), CFrame.new(0, -0.02, z), VOID)
		for _, k in { -1, 1 } do
			local eye = piece(head, "Eye", Vector3.new(0.3, 0.08, 0.05), CFrame.new(k * 0.24, 0.06, z - 0.25) * CFrame.Angles(0, 0, math.rad(k * 14)), PALE)
			eye.Material = Enum.Material.Neon
		end
		shell(torso, "Mantle", Vector3.new(3.0, 1.25, 2.1), CFrame.new(0, 0.62, 0), NIGHT)
		for i, q in { { -1.05, 0.95 }, { -0.62, 0.6 }, { -0.2, 1.1 }, { 0.24, 0.7 }, { 0.66, 1.0 }, { 1.06, 0.62 } } do
			for _, side in { -1, 1 } do
				local len = side < 0 and q[2] or q[2] + 0.45
				local cf = CFrame.new(q[1], 0.42 - len / 2, side * (0.86 - math.abs(q[1]) * 0.18)) * CFrame.Angles(math.rad(side * 6), 0, 0)
				piece(torso, "Strip" .. i, Vector3.new(0.4, len, 0.1), cf, NIGHT)
				piece(torso, "Edge" .. i, Vector3.new(0.4, 0.09, 0.12), cf * CFrame.new(0, -len / 2, 0), EDGE)
			end
		end
		piece(torso, "Sash", Vector3.new(2.12, 0.2, 1.16), CFrame.new(0, -0.62, 0), EDGE)
		local lamp = piece(torso, "Lamp", Vector3.new(0.4, 0.5, 0.4), CFrame.new(-0.62, -1.1, -0.82), AMBER) lamp.Material = Enum.Material.Neon
		piece(torso, "LampTop", Vector3.new(0.54, 0.1, 0.54), CFrame.new(-0.62, -0.82, -0.82), VOID)
		piece(torso, "LampFoot", Vector3.new(0.54, 0.1, 0.54), CFrame.new(-0.62, -1.38, -0.82), VOID)
		local glow = Instance.new("PointLight") glow.Color, glow.Range, glow.Brightness = AMBER, 7, 1.6 glow.Parent = lamp
	elseif _G.NDLook == "chief" then
		-- the chief of the Broken (an original character): an open white coat mended
		-- in gold over slate armour, a bare face with a gold scar, a copper braid, a
		-- short beard, a broad blade broken in three and mended in gold
		local GOLD, HAIR, SLATE, STEEL = Color3.fromRGB(214, 160, 56), Color3.fromRGB(96, 54, 36), Color3.fromRGB(40, 44, 50), Color3.fromRGB(198, 206, 214)
		local lower = d:FindFirstChild("LowerTorso")
		d.LeftHand.Color, d.RightHand.Color = SKIN, SKIN
		local function crack(to, pts, depth, w)
			for k = 1, #pts - 1 do
				local p, q = pts[k], pts[k + 1]
				local dx, dy = q[1] - p[1], q[2] - p[2]
				piece(to, "Crack", Vector3.new(w or 0.075, math.sqrt(dx * dx + dy * dy) + 0.04, 0.05), CFrame.new((p[1] + q[1]) / 2, (p[2] + q[2]) / 2, depth) * CFrame.Angles(0, 0, -math.atan2(dx, dy)), GOLD)
			end
		end
		-- the head: skin in front, copper hair behind, a low braid
		shell(head, "HairTop", Vector3.new(1.82, 1.04, 1.8), CFrame.new(0, 0.74, 0.02), HAIR)
		shell(head, "HairBack", Vector3.new(1.76, 1.8, 1.2), CFrame.new(0, 0.18, 0.46), HAIR)
		shell(head, "Knot", Vector3.new(0.56, 0.5, 0.56), CFrame.new(0, 0.5, 1.02), HAIR)
		for _, k in { -1, 1 } do
			shell(head, "Fringe", Vector3.new(1.0, 0.34, 0.4), CFrame.new(k * 0.38, 0.55, -0.66) * CFrame.Angles(0, math.rad(k * -16), math.rad(k * -20)), HAIR)
		end
		local face = head:Clone() face:ClearAllChildren() face.Name = "FaceSkin" face.Size = head.Size * 1.06 face.Color = SKIN face.Transparency = 0 face.Material = Enum.Material.SmoothPlastic
		glue(face, head, CFrame.new(0, -0.05, -0.02))
		z = -head.Size.Z * 0.53 - 0.04
		for _, k in { -1, 1 } do
			shell(head, "Side", Vector3.new(0.34, 1.3, 0.56), CFrame.new(k * 0.76, 0.06, -0.3), HAIR)
			piece(head, "EyeWhite", Vector3.new(0.27, 0.15, 0.04), CFrame.new(k * 0.27, 0.1, z - 0.01), Color3.fromRGB(246, 242, 232))
			piece(head, "Iris", Vector3.new(0.12, 0.15, 0.04), CFrame.new(k * 0.25, 0.1, z - 0.03), Color3.fromRGB(46, 26, 18))
			piece(head, "Brow", Vector3.new(0.4, 0.1, 0.07), CFrame.new(k * 0.28, 0.25, z - 0.02) * CFrame.Angles(0, 0, math.rad(k * 17)), HAIR)
		end
		piece(head, "Mouth", Vector3.new(0.34, 0.05, 0.04), CFrame.new(0.02, -0.28, z - 0.01) * CFrame.Angles(0, 0, math.rad(4)), Color3.fromRGB(92, 44, 36))
		piece(head, "Beard", Vector3.new(0.56, 0.2, 0.14), CFrame.new(0, -0.5, z + 0.03), HAIR)
		piece(head, "BeardTip", Vector3.new(0.26, 0.2, 0.12), CFrame.new(0, -0.64, z + 0.04), HAIR)
		crack(head, { { -0.46, 0.44 }, { -0.36, 0.2 }, { -0.42, 0.0 }, { -0.28, -0.16 }, { -0.34, -0.36 } }, z - 0.05, 0.06)
		for k, q in { { 0.46, 0.4 }, { 0.42, 0.36 }, { 0.38, 0.32 }, { 0.32, 0.28 }, { 0.24, 0.26 } } do
			shell(torso, "Braid" .. k, Vector3.new(q[1], 0.52, q[2]), CFrame.new(0, 1.0 - k * 0.38, 0.86), HAIR)
		end
		piece(torso, "BraidTie", Vector3.new(0.26, 0.1, 0.26), CFrame.new(0, -0.98, 0.86), GOLD)
		-- the armour in the opening of the coat: four plates, gold rivets
		for k = 0, 3 do
			piece(torso, "Plate" .. k, Vector3.new(1.16 - k * 0.05, 0.34, 0.16), CFrame.new(0, 0.62 - k * 0.32, -0.62 - k * 0.012) * CFrame.Angles(math.rad(-7), 0, 0), SLATE)
		end
		crack(torso, { { -0.5, 0.76 }, { -0.2, 0.46 }, { -0.28, 0.2 }, { 0.1, 0.0 }, { 0.04, -0.24 }, { 0.4, -0.5 } }, -0.76)
		for _, k in { -1, 1 } do
			piece(torso, "Lapel", Vector3.new(0.34, 1.6, 0.16), CFrame.new(k * 0.76, 0.14, -0.66) * CFrame.Angles(0, 0, math.rad(k * -5)), COAT)
			piece(torso, "LapelEdge", Vector3.new(0.05, 1.6, 0.18), CFrame.new(k * 0.6, 0.14, -0.67) * CFrame.Angles(0, 0, math.rad(k * -5)), GOLD)
			local arm = d:FindFirstChild(k < 0 and "LeftUpperArm" or "RightUpperArm")
			crack(arm, { { -0.3, 0.45 }, { 0.05, 0.15 }, { -0.1, -0.05 }, { 0.25, -0.4 } }, -0.62)
		end
		-- one shoulder armoured, the other bare
		local arm = d.RightUpperArm
		-- the belt, three hanging plates, the coat's tails
		piece(torso, "Sash", Vector3.new(2.14, 0.3, 1.22), CFrame.new(0, -0.68, 0), SLATE)
		piece(torso, "Buckle", Vector3.new(0.4, 0.4, 0.1), CFrame.new(0, -0.68, -0.66) * CFrame.Angles(0, 0, math.rad(45)), GOLD)
		for k = -1, 1 do
			piece(lower, "Tasset", Vector3.new(0.62, 0.92, 0.12), CFrame.new(k * 0.68, -0.22, -0.66) * CFrame.Angles(math.rad(8), 0, math.rad(k * 5)), SLATE)
			piece(lower, "TassetEdge", Vector3.new(0.62, 0.08, 0.14), CFrame.new(k * 0.68, -0.22, -0.66) * CFrame.Angles(math.rad(8), 0, math.rad(k * 5)) * CFrame.new(0, -0.44, 0), GOLD)
			local tail = CFrame.new(k * 0.72, -0.72, 0.74) * CFrame.Angles(math.rad(-12), 0, math.rad(k * 6))
			piece(lower, "Tail", Vector3.new(0.74, 1.9, 0.1), tail, COAT)
			piece(lower, "TailEdge", Vector3.new(0.74, 0.08, 0.12), tail * CFrame.new(0, -0.94, 0), GOLD)
		end
		-- the broken blade across the back
		local cf = CFrame.new(0, 0.15, 1.12) * CFrame.Angles(0, 0, math.rad(-42))
		piece(torso, "Grip", Vector3.new(0.2, 0.8, 0.2), cf * CFrame.new(0, 1.62, 0), HAIR)
		piece(torso, "GuardBar", Vector3.new(0.7, 0.12, 0.26), cf * CFrame.new(0, 1.18, 0), GOLD)
		for k, q in { { 0.72, 0.03, 3 }, { -0.08, -0.05, -4 }, { -0.9, 0.04, 5 } } do
			piece(torso, "Shard" .. k, Vector3.new(0.46, 0.74, 0.1), cf * CFrame.new(q[2], q[1], 0) * CFrame.Angles(0, 0, math.rad(q[3])), STEEL)
			if k > 1 then piece(torso, "Mend", Vector3.new(0.52, 0.08, 0.13), cf * CFrame.new(0, q[1] + 0.4, 0) * CFrame.Angles(0, 0, math.rad(14)), GOLD) end
		end
	else
		-- the Broken (an original clan): a bone white jacket whose cracks are
		-- mended in gold, a black half mask cracked the same way, a topknot, two
		-- short sickles on the back
		local GOLD, HAIR, MASK = Color3.fromRGB(232, 176, 58), Color3.fromRGB(26, 22, 30), Color3.fromRGB(24, 22, 28)
		local function crack(to, pts, depth)
			for i = 1, #pts - 1 do
				local p, q = pts[i], pts[i + 1]
				local dx, dy = q[1] - p[1], q[2] - p[2]
				local c = piece(to, "Crack", Vector3.new(0.075, math.sqrt(dx * dx + dy * dy) + 0.04, 0.05), CFrame.new((p[1] + q[1]) / 2, (p[2] + q[2]) / 2, depth) * CFrame.Angles(0, 0, -math.atan2(dx, dy)), GOLD)
				c.Reflectance = 0.1
			end
		end
		local cap = head:Clone() cap:ClearAllChildren() cap.Name = "Hair" cap.Size = head.Size * 1.1 cap.Color = HAIR cap.Material = Enum.Material.SmoothPlastic
		glue(cap, head, CFrame.new(0, 0.2, 0.26))
		local face = head:Clone() face:ClearAllChildren() face.Name = "FaceSkin" face.Size = head.Size * 1.08 face.Color = SKIN face.Transparency = 0 face.Material = Enum.Material.SmoothPlastic
		glue(face, head, CFrame.new(0, -0.05, -0.04))
		z = -head.Size.Z * 0.54 - 0.06
		-- a widow's peak, so the hairline reads from the front
		piece(head, "Peak", Vector3.new(1.02, 0.2, 0.12), CFrame.new(0, 0.5, z + 0.03), HAIR)
		piece(head, "PeakTip", Vector3.new(0.26, 0.26, 0.1), CFrame.new(0, 0.4, z + 0.03) * CFrame.Angles(0, 0, math.rad(45)), HAIR)
		-- a dark band of paint across the eyes
		piece(head, "Paint", Vector3.new(1.06, 0.2, 0.05), CFrame.new(0, 0.1, z + 0.03), Color3.fromRGB(120, 34, 40))
		shell(head, "Knot", Vector3.new(0.52, 0.6, 0.52), CFrame.new(0, 0.95, 0.3), HAIR)
		piece(head, "KnotTie", Vector3.new(0.4, 0.1, 0.4), CFrame.new(0, 0.72, 0.28), GOLD)
		shell(head, "Tail", Vector3.new(0.4, 1.5, 0.34), CFrame.new(0, 0.42, 0.92) * CFrame.Angles(math.rad(-14), 0, 0), HAIR)
		for _, k in { -1, 1 } do
			piece(head, "Lock", Vector3.new(0.14, 0.72, 0.12), CFrame.new(k * 0.55, 0.12, z + 0.02) * CFrame.Angles(0, 0, math.rad(k * 5)), HAIR)
			piece(head, "Eye", Vector3.new(0.26, 0.13, 0.05), CFrame.new(k * 0.25, 0.1, z - 0.01) * CFrame.Angles(0, 0, math.rad(k * 14)), Color3.fromRGB(255, 226, 130)).Material = Enum.Material.Neon
			piece(head, "Brow", Vector3.new(0.36, 0.08, 0.06), CFrame.new(k * 0.27, 0.26, z - 0.02) * CFrame.Angles(0, 0, math.rad(k * 20)), HAIR)
		end
		piece(head, "Mask", Vector3.new(1.08, 0.5, 0.14), CFrame.new(0, -0.28, z - 0.02), MASK)
		crack(head, { { -0.5, -0.12 }, { -0.28, -0.26 }, { -0.12, -0.18 }, { 0.06, -0.4 }, { 0.2, -0.5 } }, z - 0.1)
		crack(torso, { { -0.85, 0.7 }, { -0.5, 0.42 }, { -0.3, 0.5 }, { 0.02, 0.1 }, { 0.3, 0.16 }, { 0.62, -0.35 } }, -0.64)
		crack(torso, { { -0.3, 0.5 }, { -0.16, 0.8 } }, -0.64)
		crack(torso, { { 0.02, 0.1 }, { -0.2, -0.4 } }, -0.64)
		crack(torso, { { 0.8, 0.7 }, { 0.4, 0.3 }, { 0.1, 0.36 }, { -0.3, -0.2 }, { -0.7, -0.3 } }, 0.64)
		for _, k in { -1, 1 } do
			local arm = d:FindFirstChild(k < 0 and "LeftUpperArm" or "RightUpperArm")
			crack(arm, { { -0.3, 0.45 }, { 0.05, 0.15 }, { -0.1, -0.05 }, { 0.25, -0.4 } }, -0.6)
			local cf = CFrame.new(0, 0.2, 1.0) * CFrame.Angles(0, 0, math.rad(k * 38))
			piece(torso, "Handle", Vector3.new(0.16, 1.9, 0.16), cf, MASK)
			piece(torso, "Sickle", Vector3.new(0.7, 0.18, 0.08), cf * CFrame.new(k * -0.3, 0.92, 0) * CFrame.Angles(0, 0, math.rad(k * 24)), Color3.fromRGB(196, 204, 212))
		end
		piece(torso, "Sash", Vector3.new(2.12, 0.32, 1.16), CFrame.new(0, -0.62, 0), MASK)
		piece(torso, "SashLine", Vector3.new(2.14, 0.07, 1.18), CFrame.new(0, -0.62, 0), GOLD)
		-- a wrap under the sash: the trousers no longer show through the jacket
		local lower = d:FindFirstChild("LowerTorso")
		piece(lower, "Wrap", Vector3.new(2.16, 0.72, 1.3), CFrame.new(0, 0.02, 0), COAT).Material = Enum.Material.Fabric
		piece(lower, "WrapEdge", Vector3.new(2.18, 0.07, 1.32), CFrame.new(0, -0.33, 0), GOLD)
	end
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
	if _G.NDLook == "rover" then
		if not state.model then local ok, r = pcall(buildRover) if ok then state.model = r else table.insert(state.log, "ERR " .. tostring(r)) end end
		if state.model then poseRover(b) end
		return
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