-- « This guy just stole your money », staged (22/12): two actors on Roblox bodies
-- (the dressed avatar, the thief of tools/blender/thief_model.py) play the game's
-- own Blender clips in a plain lane. Everything is a function of the time t: the
-- same take every time. H.play(t0) runs it, H.at(t) freezes it.
local RS = game:GetService("RunService")
local R = game.ReplicatedStorage
local H = { log = {} }
local Au for _, x in game.Players.LocalPlayer:GetDescendants() do if x.Name == "AuthoredMotion" then Au = require(x) end end
local Mesh = require(R.NDCM_HuntMeshB)
local V, C, A, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
-- the lane: f along it (towards the sun), r across (the sunny houses at +16), y up
local O, F, RT, UP = V(-112, 0, -2107.5), V(-1, 0, 0), V(0, 0, -1), V(0, 1, 0)
local DECK = V(70, 25.4, -2135)
local function P(f, r, y, o) return (o or O) + F * f + RT * r + UP * y end
local function clamp(x, a, b) return math.max(a or 0, math.min(b or 1, x)) end
local function ease(x) x = clamp(x) return x * x * (3 - 2 * x) end
local function out3(x) x = clamp(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function rx(a) return A(rad(a), 0, 0) end
local function rot(x, y, z) return A(rad(x), rad(y), rad(z)) end
-- ---------------------------------------------------------------- the actors
local NAMES = { Root = "Root", Waist = "Waist", Neck = "Neck", Right = "RightShoulder", Left = "LeftShoulder", RightElbow = "RightElbow", LeftElbow = "LeftElbow", RightWrist = "RightWrist", LeftWrist = "LeftWrist",
	RightHip = "RightHip", LeftHip = "LeftHip", RightKnee = "RightKnee", LeftKnee = "LeftKnee", RightAnkle = "RightAnkle", LeftAnkle = "LeftAnkle" }
local stage = workspace:FindFirstChild("HuntStage") if stage then stage:Destroy() end
stage = Instance.new("Folder") stage.Name = "HuntStage" stage.Parent = workspace
local TUNIC, DARK = Color3.fromRGB(88, 60, 42), Color3.fromRGB(46, 42, 54)
local function glue(t, to, c, name)
	local p = t:Clone() p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	p.CFrame = to.CFrame * c
	local w = Instance.new("Weld") w.Part0, w.Part1, w.C0 = to, p, c w.Parent = p
	p.Name = name p.Parent = to.Parent return p
end
local function actor(thief)
	local d = _G.AvatarMaster:Clone() d.Name = thief and "Thief" or "Hero"
	for _, x in d:GetDescendants() do if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Sound") or x:IsA("BillboardGui") or x:IsA("Highlight") or x:IsA("ParticleEmitter") or x:IsA("Trail") or x:IsA("PointLight") or x:IsA("Animator") or x:IsA("Constraint") and not x:IsA("RigidConstraint") then x:Destroy() end end
	for _, n in { "RightHand", "LeftHand" } do for _, x in d[n]:GetChildren() do if x:IsA("Model") then x:Destroy() end end end
	local me = { m = d, root = d.HumanoidRootPart, j = {}, rest = {}, gear = {} }
	if thief then
		for _, x in d:GetChildren() do if x:IsA("Accessory") then
			local h = x.Handle
			if not h:FindFirstChildOfClass("WrapLayer") then x:Destroy() else
				local sa = h:FindFirstChildOfClass("SurfaceAppearance") if sa then sa:Destroy() end
				pcall(function() h.TextureID = "" end)
				h.Material = Enum.Material.SmoothPlastic
				h.Color = (x.AccessoryType == Enum.AccessoryType.Pants) and DARK or TUNIC
			end
		end end
		local bc = d:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
		for _, p in d:GetChildren() do if p:IsA("MeshPart") then p.Color = (p.Name == "Head") and Color3.fromRGB(236, 190, 148) or (string.find(p.Name, "Hand") or string.find(p.Name, "Foot")) and Color3.fromRGB(26, 22, 28) or string.find(p.Name, "Leg") and DARK or TUNIC end end
		pcall(function() d.Head.TextureID = "" end)
		for _, x in d.Head:GetChildren() do if x:IsA("Decal") or x:IsA("FaceControls") or x:IsA("SurfaceAppearance") then x:Destroy() end end
	end
	Mesh.each(function(info, t)
		local mine = string.sub(info.name, 1, 2) == "Av"
		local body = d:FindFirstChild(info.on)
		if body and mine ~= thief then me.gear[info.name] = glue(t, body, C(info.c), info.name) end
	end)
	local hum = d:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	pcall(function() hum.EvaluateStateMachine = false end)
	me.root.Anchored, me.root.Transparency = true, 1
	for _, x in d:GetDescendants() do
		if x:IsA("BasePart") then x.CanCollide, x.CanQuery, x.CanTouch = false, false, false end
		if x:IsA("Motor6D") then for k, n in NAMES do if x.Name == n then me.j[k] = x x.Transform = CFrame.identity me.rest[k] = _G.HuntRest and _G.HuntRest[k] or x.C0 end end end
	end
	local ink = Instance.new("Highlight") ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded
	ink.Adornee, ink.Parent = d, d
	d.Parent = stage
	if thief then for _, n in { "LeftHand", "RightHand", "LeftFoot", "RightFoot" } do d[n].Color = Color3.fromRGB(26, 22, 28) d[n].Material = Enum.Material.SmoothPlastic end end
	return me
end
local function show(me, names) for n, p in me.gear do if names[n] ~= nil then p.Transparency = names[n] and 0 or 1 end end end
-- a pose: a clip's, softened (k), under added turns
local function clip(name, t) return Au.sample(name, t) or {} end
local function pose(me, cf, p, add, k, set)
	me.root.CFrame = cf
	for n, m in me.j do
		local c = p[n] or CFrame.identity
		if k then c = CFrame.identity:Lerp(c, k) end
		if add and add[n] then c = c * add[n] end
		if set and set[n] then c = set[n] end
		m.C0 = me.rest[n] * c
	end
end
local function mix(p, q, u) local o = {} for n in NAMES do o[n] = (p[n] or CFrame.identity):Lerp(q[n] or CFrame.identity, u) end return o end
local function stand(pos, dir, lean) return CFrame.lookAt(pos + UP * 3, pos + UP * 3 + dir) * (lean or CFrame.identity) end
local hero, thief = actor(false), actor(true)
H.hero, H.thief = hero, thief
-- ---------------------------------------------------------------- purse and coins
local TP, TC = {}, nil
Mesh.each(function(info, t) if info.name == "Purse" then table.insert(TP, { t = t, c = info.c }) elseif info.name == "Coin" then TC = t end end)
local purse = {}
for _, q in TP do local p = q.t:Clone() p.Size *= 0.95 p.Anchored = true p.Parent = stage table.insert(purse, { p = p, c = C(q.c * 0.95) }) end
local function setPurse(cf) for _, q in purse do q.p.CFrame = cf and cf * q.c or C(0, -500, 0) end end
local function handOf(me, side)
	local cf = me.root.CFrame
	for _, n in { "Root", "Waist", side, side .. "Elbow", side .. "Wrist" } do local m = me.j[n] cf = cf * m.C0 * m.C1:Inverse() end
	return cf
end
local function inHand(me, side, up) return C((handOf(me, side) * V(0, -0.35, 0)) + UP * (up or 0.55)) end
local bursts = {}
local function burst(t, life, n, seed, from, dir, spread, up, floor, size)
	local b = { t = t, life = life, from = from, floor = floor, list = {} }
	local r = Random.new(seed)
	for i = 1, n do
		local p = TC:Clone() p.Size *= size or 0.8 p.Anchored = true p.CFrame = C(0, -500, 0) p.Parent = stage
		local a = r:NextNumber(0, 2 * math.pi)
		table.insert(b.list, { p = p, v = dir + V(math.cos(a), 0, math.sin(a)) * r:NextNumber(0.2, 1) * spread + UP * r:NextNumber(up * 0.6, up), s = r:NextNumber(6, 14), a = a, d = r:NextNumber(0, 1) })
	end
	table.insert(bursts, b) return b
end
local G = 42
local function coins(t)
	for _, b in bursts do
		local on = t >= b.t and t < b.t + b.life
		for _, q in b.list do
			local e = t - b.t - (b.stream and q.d * b.stream or 0)
			if not on or e < 0 then q.p.CFrame = C(0, -500, 0) else
				local from = type(b.from) == "function" and b.from(t - e) or b.from
				local pos, h = from + q.v * e - UP * (G / 2 * e * e), b.floor + 0.12
				local vy, land = q.v.Y, nil
				local fall = (vy + math.sqrt(math.max(0, vy * vy + 2 * G * (from.Y - h)))) / G
				if e > fall then -- one bounce, then flat on the ground
					local g, v2 = e - fall, G * fall * 0.0 + 7
					local y = v2 * g - G / 2 * g * g
					local flat = from + q.v * fall + V(q.v.X, 0, q.v.Z) * math.min(g, 2 * v2 / G) * 0.4
					land = y <= 0
					pos = V(flat.X, h + math.max(0, y), flat.Z)
				end
				q.p.CFrame = land and C(pos) * A(0, q.a, 0) * A(math.rad(90), 0, 0) or C(pos) * A(e * q.s, q.a, e * q.s * 0.6)
			end
		end
	end
end
-- ---------------------------------------------------------------- the scene
local RUN, RUN2 = "Lion.Run.F", "Mirage.Run.F"
local function laugh(t) local s = math.sin(t * 26) return { Waist = rot(7 + 3 * s, 0, 0), Neck = rot(12 + 5 * s, 0, 0), Left = rot(16, 0, 20 + 3 * s), LeftElbow = rot(62, 0, 0), Right = rot(150, 0, 14), RightElbow = rot(28, 0, 0), RightHip = rot(-3, 0, 9), LeftHip = rot(4, 0, -9), RightKnee = rot(-4, 0, 0), LeftKnee = rot(-6, 0, 0) } end
local LYING = { Waist = rot(4, 0, 0), Neck = rot(0, 38, 0), Right = rot(60, 0, 74), Left = rot(-20, 0, -58), RightElbow = rot(30, 0, 0), LeftElbow = rot(40, 0, 0), RightHip = rot(10, 0, 14), LeftHip = rot(34, 0, -10), LeftKnee = rot(-60, 0, 0) }
local function lie(pos, dir, roll) return CFrame.lookAt(pos + UP * 0.62, pos + UP * 0.62 + dir) * A(rad(roll or 90), 0, 0) end
local SHOTS = {}
local function shot(a, b, name, act, cam) table.insert(SHOTS, { a = a, b = b, name = name, act = act, cam = cam }) end
H.shots = SHOTS
local function look(eye, at, fov, roll) return CFrame.lookAt(eye, at) * A(0, 0, rad(roll or 0)), fov end
local AWAY = C(0, -400, 0)
local T = { hook = 0, walk = 1.7, hit = 3.0, thanks = 4.0, broke = 5.1, poster = 6.7, chase = 8.0, side = 9.05, wall = 10.1, peek = 11.75, roof = 12.45, face = 13.05, punch = 14.15, gold = 14.62, next = 16.4, stop = 19.6 }
H.T = T
-- 1. the hook: he laughs, the purse flies, the avatar lies behind him
shot(T.hook, T.walk, "hook", function(t)
	show(thief, { Cocky = true, Scared = false, Rope = false, RopeUp = false }) show(hero, { AvAngry = false, AvSad = true })
	pose(thief, stand(P(0, 0, 0), F, rot(0, 6 * math.sin(t * 6), 0)), laugh(t))
	pose(hero, lie(P(-7.4, 3.0, 0), RT * -1 + F * 0.25, 90), LYING)
	local u = (t / 0.62) % 1
	setPurse(inHand(thief, "Right", 0.6 + 4 * 1.9 * u * (1 - u)) * A(0, t * 5, 0.5 * math.sin(t * 10)))
end, function(t) local u = t / 1.7 return look(P(lerp(9.6, 7.0, ease(u)), -2.0, lerp(1.7, 2.3, u)), P(-0.6, 0.95, lerp(4.5, 5.1, u)), 60, -3) end)
burst(0.0, 1.7, 16, 3, function(t) local u = (t / 0.62) % 1 return P(-0.6, 1.4, 8.2 + 4 * 1.2 * u * (1 - u)) end, V(0, 0, 0), 5, 9, 0, 0.8).stream = 1.3
-- 2. before: the avatar walks, purse in hand, the shadow comes down
shot(T.walk, T.hit, "walk", function(t)
	local u = t - T.walk
	show(thief, { Cocky = true, Scared = false, Rope = false, RopeUp = false }) show(hero, { AvAngry = false, AvSad = false })
	local f = -8.4 + 6.2 * u
	pose(hero, stand(P(f, 0, 0), F), clip(RUN, u * 0.62), { Right = rot(26, 0, 6), RightElbow = rot(44, 0, 0) }, 0.52)
	setPurse(inHand(hero, "Right", 0.15))
	local d = clamp((u - 0.72) / 0.58)
	if d > 0 then pose(thief, CFrame.lookAt(P(lerp(-9.5, -2.3, d), 0, 3 + lerp(15, 5.2, d * d)), P(lerp(-9.5, -2.3, d) + 4, 0, 3 + lerp(15, 5.2, d * d) - 2.2)), clip("Lion.Jump.Air", 0.2), { Right = rot(70, 0, 40), Left = rot(70, 0, -40), RightHip = rot(70, 0, 0), LeftHip = rot(70, 0, 0), RightKnee = rot(-50, 0, 0), LeftKnee = rot(-50, 0, 0) }) else thief.root.CFrame = AWAY end
end, function(t) local u = (t - T.walk) / 1.3 return look(P(lerp(5.4, 7.6, u), -6.6, 2.3), P(lerp(-6.4, -2.0, u), 0.2, lerp(4.4, 5.6, ease(u))), 62) end)
-- 3. the blow, the purse in the air, his hand on it
shot(T.hit, T.thanks, "hit", function(t)
	local u = t - T.hit
	show(hero, { AvAngry = false, AvSad = true })
	local s = out3(u / 0.55)
	local fall = clamp(u / 0.42)
	local from, to = stand(P(-0.4, 0, 0), F), lie(P(4.6, -1.4, 0), F * -1, -90)
	local cf = from:Lerp(to, ease(fall)) + UP * (1.6 * math.sin(math.pi * fall)) if u < 0.42 then cf = cf + F * 0 end
	pose(hero, cf, mix(clip("Lion.Knockback", 0.2), LYING, ease(fall)))
	local v = clamp((u - 0.05) / 0.36)
	local tp = P(lerp(-2.3, -1.2, v), 0, 0) + UP * (5.2 * (1 - v) ^ 1.4)
	local reach = ease((u - 0.38) / 0.18)
	pose(thief, stand(tp, F), mix(clip("Lion.Land", u * 0.9), { Waist = rot(6, 0, 0), Neck = rot(16, 0, 0), RightHip = rot(0, 0, 10), LeftHip = rot(0, 0, -10) }, reach), { Right = rot(172 * reach, 0, 8), Left = rot(0, 0, -30 * reach) })
	local w = clamp(u / 0.56)
	local catch = (handOf(thief, "Right") * V(0, -0.35, 0)) + UP * 0.55
	setPurse(C(P(1.0, 0.4, 3.2):Lerp(catch, w) + UP * (4 * 4.2 * w * (1 - w))) * A(w * 9, w * 4, 0))
end, function(t) local u = t - T.hit local k = math.exp(-u * 9) * math.sin(u * 70) return look(P(10.6 + 0.2 * k, -8.2, 2.5 + 0.35 * k), P(1.2, 0.3, 4.0 + 0.25 * k), 60) end)
burst(T.hit + 0.02, 1.1, 14, 8, P(0.8, 0.2, 4.0), F * 3, 8, 15, 0, 0.8)
-- 4. « Thanks for the Ryō! », a salute, and up
shot(T.thanks, T.broke, "thanks", function(t)
	local u = t - T.thanks
	local up = clamp((u - 0.78) / 0.3)
	local sal = ease(u / 0.16) * (1 - ease((u - 0.5) / 0.2))
	pose(hero, lie(P(-6.0, 2.6, 0), F * -1, -90), LYING)
	local crouch = ease((u - 0.62) / 0.14) * (1 - ease(up * 3))
	pose(thief, stand(P(0, 0, 0) + UP * (26 * up * up + 8 * up) - UP * 0.75 * crouch, F), up > 0 and clip("Lion.Jump.Leap", 0.1 + up * 0.25) or {}, {
		Waist = rot(4 - 22 * crouch, 8 * sal, 0), Neck = rot(6 + 3 * math.sin(u * 20) * sal, -8 * sal, 0), Right = rot(up > 0 and 0 or 128 * sal, 0, 26 * sal), RightElbow = rot(up > 0 and 0 or 92 * sal, 0, 0),
		Left = rot(up > 0 and 60 or 34, 0, -14), LeftElbow = rot(70, 0, 0), RightHip = rot(48 * crouch, 0, 8), LeftHip = rot(48 * crouch, 0, -8), RightKnee = rot(-88 * crouch, 0, 0), LeftKnee = rot(-88 * crouch, 0, 0) })
	setPurse(inHand(thief, "Left", 0.4))
end, function(t) local u = (t - T.thanks) / 1.1 return look(P(lerp(8.6, 7.9, u), -1.8, 3.3), P(0, -0.75, 5.1), 60, 2) end)
burst(T.thanks + 0.85, 0.4, 6, 12, P(0.6, -0.8, 5.4), V(0, 4, 0), 3, 5, 0, 0.7)
-- 5. broke: he sits in the empty lane, one coin left
shot(T.broke, T.poster, "broke", function(t)
	local u = t - T.broke
	thief.root.CFrame = AWAY setPurse(nil)
	show(hero, { AvAngry = false, AvSad = true })
	local b = math.sin(u * 3)
	pose(hero, stand(P(0, 0, 0) - UP * 1.9, F), {}, { Waist = rot(-12 + 1.5 * b, 0, 0), Neck = rot(-10 - 4 * ease(u / 0.8), 0, 5), Right = rot(48, 0, 4), Left = rot(48, 0, -4), RightElbow = rot(42, 0, 0), LeftElbow = rot(42, 0, 0), RightHip = rot(118, 0, 10), LeftHip = rot(118, 0, -10), RightKnee = rot(-112, 0, 0), LeftKnee = rot(-112, 0, 0) })
end, function(t) local u = (t - T.broke) / 1.6 return look(P(lerp(11.0, 9.0, ease(u)), -1.4, 2.7), P(0, 0, lerp(3.7, 3.4, u)), 52) end)
burst(T.broke - 0.35, 2.0, 1, 5, P(3.0, -1.2, 6), V(0, 0, 0), 0.4, 1, 0, 1.0)
-- 6. the poster is laid over this wall in the edit
shot(T.poster, T.chase, "poster", function() hero.root.CFrame = AWAY thief.root.CFrame = AWAY setPurse(nil) end, function() return look(P(6, 0, 3.4), P(-20, 0.5, 7), 58) end)
-- 7. the chase: from the front, then from the side
local SPEED = 25
local function runAt(t) return -34 + SPEED * (t - T.chase) end
local function chase(t)
	local u = t - T.chase
	show(hero, { AvAngry = true, AvSad = false }) show(thief, { Cocky = u < 0.55, Scared = u >= 0.55 })
	local f, gap = runAt(t), lerp(10.5, 5.6, ease(u / 2.1))
	local back = ease((u - 0.25) / 0.2) * (1 - ease((u - 0.95) / 0.2))
	pose(thief, stand(P(f, 1.5, 0), F), clip(RUN2, u * 1.25), { Neck = rot(0, 50 * back, 0), Waist = rot(0, 20 * back, 0) }, nil, { Right = rot(72, 0, 14), RightElbow = rot(74, 0, 0) })
	pose(hero, stand(P(f - gap, -1.7, 0), F), clip(RUN, u * 1.3 + 0.2))
	setPurse(inHand(thief, "Right", 0.35))
end
shot(T.chase, T.side, "chase", chase, function(t) local f = runAt(t) local k = math.sin(t * 34) * 0.05 return look(P(f + 10.6, -0.9, 2.3 + k), P(f - 3, 0.1, 3.9 + k), 58, 2) end)
shot(T.side, T.wall, "side", chase, function(t) local f = runAt(t) return look(P(f + 7.4 - 1.6 * (t - T.side), -8.8, 1.1), P(f - 1.5, 0, 4.1), 68, -4) end)
burst(T.chase, 2.4, 22, 21, function(t) return P(runAt(t) - 0.5, 0.4, 4.4) end, F * 9, 3, 8, 0, 0.8).stream = 2.0
-- 8. up a plain sunny wall: both from below, then the avatar from above
local WX, WZ = 81.6, -2377
local function W(y, side, out) return V(WX - out, y, WZ + side) end
local function wallCF(y, side) return CFrame.fromMatrix(W(y, side, 3.0), V(0, 0, 1), V(-1, 0, 0), V(0, -1, 0)) end
local function climb(t)
	local u = t - T.wall
	show(hero, { AvAngry = true, AvSad = false }) show(thief, { Cocky = false, Scared = true })
	pose(hero, wallCF(3 + 16 * u, -1.2), clip(RUN, u * 1.35), { Neck = rot(16, 0, 0) })
	pose(thief, wallCF(13.5 + 15.5 * u, 1.8), clip(RUN2, u * 1.3), nil, nil, { Right = rot(72, 0, 14), RightElbow = rot(74, 0, 0) })
	setPurse(inHand(thief, "Right", 0) * A(0, 0, 0))
end
T.high = 10.95
shot(T.wall, T.high, "wall", climb, function(t) local u = t - T.wall return look(W(2.2 + 2 * u, -9.5, 15.5), W(9.5 + 11 * u, 0.2, 2.0), 64, -6) end)
shot(T.high, T.peek, "high", climb, function(t) local u = t - T.wall local y = 3 + 16 * u return look(W(y + 9.4, 1.4, 9.6), W(y + 0.4, -1.2, 2.0), 60, 5) end)
burst(T.wall, 1.7, 14, 31, function(t) return W(12.5 + 15.5 * (t - T.wall), 2.4, 4.6) end, V(-2, 0, 0), 2.5, 3, 0, 0.8).stream = 1.3
-- 9. the roof: he counts, a shadow falls on him
local function D(f, r, y) return P(f, r, y, DECK) end
shot(T.peek, T.roof, "count", function(t)
	local u = t - T.peek
	hero.root.CFrame = AWAY
	show(thief, { Cocky = u < 0.38, Scared = u >= 0.38 })
	local up = ease((u - 0.38) / 0.12)
	pose(thief, stand(D(0, 0, 0) - UP * lerp(1.9, 1.7, up), F), {}, { Waist = rot(lerp(-14, 6, up), 0, 0), Neck = rot(lerp(-20, 18, up), 0, 0), Right = rot(60, 0, 2), Left = rot(60, 0, -2), RightElbow = rot(38, 0, -20), LeftElbow = rot(38, 0, 20), RightHip = rot(116, 0, 16), LeftHip = rot(116, 0, -16), RightKnee = rot(-110, 0, 0), LeftKnee = rot(-110, 0, 0) })
	setPurse(C(D(1.9, 0, 2.0)))
end, function(t) local u = (t - T.peek) / 0.7 return look(D(lerp(7.4, 6.6, u), -1.6, 3.6), D(0, 0, 3.6), 56, -2) end)
burst(T.peek - 0.4, 1.2, 8, 44, D(2.0, 0, 3.0), V(0, 0, 0), 4, 6, DECK.Y, 0.8)
-- 10. found him: the landing, the plea, the punch
local function roofPair(t)
	local u = t - T.roof
	show(hero, { AvAngry = true, AvSad = false }) show(thief, { Cocky = false, Scared = true, Rope = false, RopeUp = false })
	local d = clamp(u / 0.36)
	local hp = D(lerp(10.5, 5.2, d), lerp(-2, 0, d), 0) + UP * (lerp(7, 0, d) + 4 * 2.6 * d * (1 - d))
	local wind = ease((t - T.punch + 0.34) / 0.2) * (1 - ease((t - T.punch + 0.06) / 0.06))
	local hit = ease((t - T.punch + 0.07) / 0.07)
	local step = 3.7 * hit
	if d < 1 then pose(hero, stand(hp, F * -1) * A(rad(-360 * d), 0, 0), clip("Lion.AirFlip", d * 0.4)) else
		pose(hero, stand(hp - F * step, F * -1), mix(clip("Lion.Land", u - 0.36), t > T.punch - 0.3 and clip("Lion.Heavy", math.min(0.56, 0.3 + t - T.punch)) or clip("Lion.Idle", t), ease((u - 0.7) / 0.25))) end
	local plea = ease((u - 0.40) / 0.16)
	local sh = math.sin(t * 46) * 2.2 * plea
	local fly = clamp((t - T.punch - 0.045) / 0.6)
	local base = stand(D(-0.4 - 8.5 * (1 - (1 - fly) ^ 2), 0, 0) + UP * (5 * fly * (1 - fly) + 0) + F * -0.5 * plea, F)
	pose(thief, fly > 0 and base * A(rad(150 * fly), 0, 0) or base, fly > 0 and clip("Lion.Knockback", 0.15) or {}, { Waist = rot(8 * plea + sh, 0, 0), Neck = rot(4, sh, 0), Right = rot(20 + 128 * plea, 0, 26 + sh), Left = rot(20 + 128 * plea, 0, -26 + sh), RightElbow = rot(30, 0, 0), LeftElbow = rot(30, 0, 0), RightKnee = rot(-26 * plea, 0, 0), LeftKnee = rot(-26 * plea, 0, 0), RightHip = rot(20 * plea, 0, -4), LeftHip = rot(20 * plea, 0, 4) })
	local w = clamp(u / 0.4)
	setPurse(C(D(2.0, 1.5, 0.95)) * A(0, 1, 0))
end
shot(T.roof, T.face, "land", roofPair, function(t) local u = t - T.roof local k = math.exp(-math.max(0, u - 0.36) * 10) * math.sin(u * 80) * (u > 0.36 and 1 or 0) return look(D(3.0, -13.4, 3.0 + 0.3 * k), D(2.4, 0, 3.9 + 0.2 * k), 60) end)
shot(T.face, T.punch - 0.36, "plea", roofPair, function(t) local u = (t - T.face) / 0.75 return look(D(5.6 - 0.5 * u, -5.4, 3.3), D(-0.8, -0.2, 5.1), 54, 2) end)
shot(T.punch - 0.36, T.gold, "punch", roofPair, function(t) local u = t - T.punch local k = u > 0 and math.exp(-u * 9) * math.sin(u * 75) or 0 return look(D(1.6 - 4.4 * (1 - (1 - clamp(u / 0.6)) ^ 2) + 0.3 * k, -13.6, 2.8 + 0.4 * k), D(1.0 - 5.0 * (1 - (1 - clamp(u / 0.6)) ^ 2), 0, 4.3 + 0.3 * k), 66, 3 * k) end)
burst(T.punch, 0.6, 12, 52, D(0.6, 0, 4.6), F * -9, 6, 12, DECK.Y, 0.8)
-- 11. it all comes back; he hangs behind
local function hang(t, f, r, y, s) local sw = 7 * math.sin(t * 2.5) local top = P(f, r, y + 9) return C(top) * A(0, s or 0, 0) * CFrame.lookAt(V(0, 0, 0), F) * A(0, 0, rad(sw)) * C(0, -8.2, 0) * A(0, 0, math.pi) end
local HUNG = { Waist = rot(3, 0, 0), Right = rot(0, 0, 2), Left = rot(0, 0, -2), RightHip = rot(0, 0, -5), LeftHip = rot(0, 0, 5) }
shot(T.gold, T.next, "gold", function(t)
	local u = t - T.gold
	show(hero, { AvAngry = false, AvSad = false }) show(thief, { Cocky = false, Scared = true, Rope = true, RopeUp = true })
	local w = (u / 0.7) % 1
	pose(hero, stand(P(0, -1.5, 0), F), clip("Lion.Idle", t), { Right = rot(74, 0, 10), RightElbow = rot(66, 0, 0), Neck = rot(6, 0, 0) })
	setPurse(inHand(hero, "Right", 0.6 + 4 * 1.7 * w * (1 - w)) * A(0, t * 4, 0))
	pose(thief, hang(t, -5.5, 4.3, 5.6), HUNG)
end, function(t) local u = (t - T.gold) / 1.8 return look(P(lerp(9.4, 8.2, ease(u)), -2.2, 2.6), P(-0.6, 0.15, 4.7), 62) end)
burst(T.gold, 1.8, 46, 61, P(0.5, 0, 13), V(0, 0, 0), 7, 5, 0, 0.8).stream = 1.6
-- 12. what happens to him next?
shot(T.next, T.stop, "next", function(t)
	hero.root.CFrame = AWAY setPurse(nil)
	show(thief, { Cocky = false, Scared = true, Rope = true, RopeUp = true })
	pose(thief, hang(t, 0, 0, 3.4), HUNG, { Neck = rot(8, 24 * math.sin(t * 3.1), 0) })
end, function(t) local u = (t - T.next) / 2.6 return look(P(lerp(10.4, 9.5, ease(u)), -1.5, 2.5), P(0, 0, 3.15), 58) end)
-- ---------------------------------------------------------------- clock and camera
local cam = workspace.CurrentCamera
local function clean()
	for _, x in workspace:GetDescendants() do
		if x:IsA("Model") and x:FindFirstChildOfClass("Humanoid") and not x:IsDescendantOf(stage) then pcall(function() x.Parent = nil end) end
	end
	for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
end
function H.clean()
	local folk = workspace:FindFirstChild("KonohaFolk") if folk then folk.Parent = nil end
	local masters = workspace.NinjaDuelHub:FindFirstChild("Masters") if masters then masters.Parent = nil end
	workspace.DescendantAdded:Connect(function(x) if x:IsA("Humanoid") and not x:FindFirstAncestor("HuntStage") then task.defer(function() pcall(function() x.Parent.Parent = nil end) end) end end)
	-- on this screen only: nothing of the known places of the village in the frame
	for _, x in workspace:GetDescendants() do
		local n = x.Name
		if n == "CliffHead" or n == "HokageResidence" or n == "Scaffold" or n == "GreatGate" or n == "Ichiraku" or n == "Plateau" then
			local all = x:GetDescendants() table.insert(all, x)
			for _, p in all do if p:IsA("BasePart") or p:IsA("Decal") then p.Transparency = 1 elseif p:IsA("SurfaceGui") or p:IsA("Light") then p.Enabled = false end end
		end
	end
	-- the big tree before the sunny wall
	for _, x in workspace:GetDescendants() do
		if x:IsA("BasePart") and (x.Name == "Leaves" or x.Name == "Trunk" or x.Name == "Perch") and (x.Position - V(70, x.Position.Y, -2357)).Magnitude < 30 then x.Transparency = 1 x.CastShadow = false end
	end
	clean()
end
function H.at(t)
	for _, s in SHOTS do if t >= s.a and t < s.b then
		s.act(t) coins(t)
		local cf, fov = s.cam(t)
		cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = cf cam.FieldOfView = fov or 58
		return s.name
	end end
end
pcall(function() RS:UnbindFromRenderStep("NDHunt") end)
RS:BindToRenderStep("NDHunt", Enum.RenderPriority.Last.Value + 60, function()
	local t = _G.HuntT0 and (os.clock() - _G.HuntT0) or _G.HuntFreeze or 0
	if t >= T.stop then t = T.stop - 0.01 end
	local ok, e = pcall(H.at, math.max(0, t)) if not ok and not H.log[e] then H.log[e] = true table.insert(H.log, tostring(e)) end
end)
_G.Hunt = H
return H
