-- The stake of the clip, seen: the avatar's purse. In his hand, knocked out of
-- it by the bandit's blow, held up by the bandit, on his belt, losing coins at
-- each of the avatar's blows, back in the avatar's hand after the K.O.
-- _G.NDPurse = { theft, belt, hits = { t, ... }, ko, toss }: scene seconds.
local RS = game:GetService("RunService")
local RED, GOLD, CORD = Color3.fromRGB(196, 38, 44), Color3.fromRGB(255, 196, 46), Color3.fromRGB(245, 224, 170)
local folder = workspace:FindFirstChild("TollPurse") if folder then folder:Destroy() end
folder = Instance.new("Folder") folder.Name = "TollPurse" folder.Parent = workspace
local function part(name, size, color, shape)
	local p = Instance.new("Part") p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	if shape then p.Shape = shape end p.Parent = folder return p
end
local function ball(p, scale) local me = Instance.new("SpecialMesh") me.MeshType = Enum.MeshType.Sphere me.Scale = scale me.Parent = p end
local bits = {}
local function bit(p, cf) table.insert(bits, { p = p, cf = cf }) end
local flat = CFrame.Angles(0, 0, math.rad(90))
local body = part("Pouch", Vector3.new(1.3, 1.25, 1.2), RED) ball(body, Vector3.one) bit(body, CFrame.identity)
bit(part("Neck", Vector3.new(0.36, 0.62, 0.62), RED, Enum.PartType.Cylinder), CFrame.new(0, 0.62, 0) * flat)
bit(part("Cord", Vector3.new(0.14, 0.74, 0.74), GOLD, Enum.PartType.Cylinder), CFrame.new(0, 0.62, 0) * flat)
local frill = part("Frill", Vector3.new(0.95, 0.34, 0.95), RED) ball(frill, Vector3.one) bit(frill, CFrame.new(0, 0.84, 0))
for k = 0, 3 do
	bit(part("Mark", Vector3.new(0.1, 0.56, 0.56), GOLD, Enum.PartType.Cylinder), CFrame.Angles(0, math.rad(90 * k), 0) * CFrame.new(0.6, -0.02, 0))
end
local coins = {}
local coinMesh = nil
do
	local mod = game.ReplicatedStorage:FindFirstChild("NDCM_TollMesh")
	local Mesh = mod and require(mod)
	if Mesh and Mesh.ready then
		for _, x in bits do x.p:Destroy() end
		table.clear(bits)
		Mesh.each(function(info, template)
			if info.name == "Purse" then
				local p = template:Clone() p.Size = p.Size * 0.9 p.Parent = folder
				bit(p, CFrame.new(info.c * 0.9 + Vector3.new(0, -0.05, 0)))
			elseif info.name == "Coin" then coinMesh = template end
		end)
		flat = CFrame.Angles(math.rad(90), 0, 0)
	end
end
local function burst(at, floor, count, seed, up)
	local r = Random.new(seed)
	for _ = 1, count do
		local c
		if coinMesh then c = coinMesh:Clone() c.Parent = folder else c = part("Coin", Vector3.new(0.12, 0.62, 0.62), GOLD, Enum.PartType.Cylinder) end
		local a = r:NextNumber(0, 2 * math.pi)
		table.insert(coins, { p = c, from = at, v = Vector3.new(math.cos(a) * r:NextNumber(3, 9), r:NextNumber(up, up + 9), math.sin(a) * r:NextNumber(3, 9)),
			t = os.clock(), floor = floor, spin = r:NextNumber(8, 16), yaw = a })
	end
end
local lastT0, done, floor
local function find(name)
	local nd = workspace:FindFirstChild("NinjaDuels") local f
	if nd then for _, d in nd:GetDescendants() do if d.Name == name and d:IsA("Model") then f = d end end end
	return f
end
pcall(function() RS:UnbindFromRenderStep("NDTollPurse") end)
RS:BindToRenderStep("NDTollPurse", Enum.RenderPriority.Last.Value + 15, function()
	local P, t0 = _G.NDPurse, workspace:GetAttribute("NDThumbT0")
	if not (P and t0) then return end
	if t0 ~= lastT0 then lastT0, done, floor = t0, {}, nil for _, c in coins do c.p:Destroy() end table.clear(coins) end
	local t = workspace:GetServerTimeNow() - t0
	local a, b = find("PlayerFighter"), find("AIFighter")
	if not (a and b and a:FindFirstChild("LeftHand") and b:FindFirstChild("RightHand")) then return end
	floor = floor or (a.HumanoidRootPart.Position.Y - 2.95)
	local function hand(m, side) return m[side].Position + Vector3.new(0, -0.62, 0) end
	local mine, his = hand(a, "LeftHand"), b.RightHand.Position + b.HumanoidRootPart.CFrame.RightVector * (_G.NDLook == "rogue" and 0.35 or 0.8) + Vector3.new(0, 0.7, 0)
	local lt = b.LowerTorso.CFrame
	local belt = (lt * CFrame.new(P.beltSide or 1.15, -0.25, -0.2)).Position
	-- the rover has his own arms and hips
	local own = _G.NDLook == "rover" and _G.NDDouble and _G.NDDouble.at
	if own then
		his = (own.RightHand * CFrame.new(0, -0.2, 0)).Position + b.HumanoidRootPart.CFrame.RightVector * 0.45 + Vector3.new(0, 0.75, 0)
		belt = (own.LowerTorso * CFrame.new((P.beltSide or 1.15) * 0.82, -0.3, -0.25)).Position
	end
	local pos, spin = mine, 0
	local function arc(p, q, u, h) return p:Lerp(q, u) + Vector3.new(0, 4 * h * u * (1 - u), 0) end
	if t < P.theft then pos = mine
	elseif t < P.theft + 0.5 then
		done.from = done.from or mine
		local u = (t - P.theft) / 0.5 pos, spin = arc(done.from, his, u, 3.2), u * 12
	elseif t < P.belt then pos = his
	elseif t < P.ko + 0.12 then pos = belt
	elseif t < P.ko + 1.15 then
		done.back = done.back or belt
		local u = (t - P.ko - 0.12) / 1.03 pos, spin = arc(done.back, mine, u, 5.5), u * 18
	else
		pos = mine
		if P.toss and t > P.toss then local u = ((t - P.toss) % 0.8) / 0.8 pos += Vector3.new(0, 0.7 + 4 * 1.7 * u * (1 - u), 0) spin = u * 6.28 else pos += Vector3.new(0, 0.7, 0) end
	end
	local cf = CFrame.new(pos) * CFrame.Angles(spin * 0.7, 0, spin)
	for _, x in bits do x.p.CFrame = cf * x.cf end
	if t >= P.theft and t < P.theft + 1 and not done.theft then done.theft = true burst(mine, floor, 6, 11, 10) end
	for i, h in P.hits do if t >= h and t < h + 1 and not done[i] then done[i] = true burst(belt, floor, 7, 20 + i, 11) end end
	if t >= P.ko and t < P.ko + 1 and not done.ko then done.ko = true burst(belt, floor, 16, 40, 15) end
	for _, c in coins do
		local e = os.clock() - c.t
		local p = c.from + c.v * e + Vector3.new(0, -38 * e * e, 0)
		if p.Y <= c.floor + 0.08 and e > 0.1 then
			c.rest = c.rest or CFrame.new(p.X, c.floor + 0.08, p.Z) * CFrame.Angles(0, c.yaw, 0) * flat
			c.p.CFrame = c.rest
		elseif not c.rest then c.p.CFrame = CFrame.new(p) * CFrame.Angles(e * c.spin, c.yaw, e * c.spin * 0.6) end
	end
end)
return true
