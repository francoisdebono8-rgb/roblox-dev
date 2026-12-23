-- The stage of the staged clips (22/12): actors on the avatar's Roblox body play the
-- game's own Blender clips; props from tools/blender/cast_model.py. Everything is a
-- function of the time t, so a take is the same every time. A scene is written under
-- this text (one module). _G.StageT0 runs it, _G.StageFreeze holds it at a time.
local RS, Lighting = game:GetService("RunService"), game:GetService("Lighting")
local R = game.ReplicatedStorage
local S = { log = {}, shots = {}, T = {} }
local Au for _, x in game.Players.LocalPlayer:GetDescendants() do if x.Name == "AuthoredMotion" then Au = require(x) end end
local Mesh = require(R.NDCM_FilmMesh)
local V, C, A, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local UP, AWAY = V(0, 1, 0), C(0, -400, 0)
local function clamp(x, a, b) return math.max(a or 0, math.min(b or 1, x)) end
local function ease(x) x = clamp(x) return x * x * (3 - 2 * x) end
local function out2(x) x = clamp(x) return 1 - (1 - x) ^ 2 end
local function out3(x) x = clamp(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function rot(x, y, z) return A(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function shake(u, amp, freq) return u > 0 and (amp or 1) * math.exp(-u * 9) * math.sin(u * (freq or 75)) or 0 end
local stage = workspace:FindFirstChild("HuntStage") if stage then stage:Destroy() end
stage = Instance.new("Folder") stage.Name = "HuntStage" stage.Parent = workspace
-- ---------------------------------------------------------------- actors
local NAMES = { Root = "Root", Waist = "Waist", Neck = "Neck", Right = "RightShoulder", Left = "LeftShoulder", RightElbow = "RightElbow", LeftElbow = "LeftElbow", RightWrist = "RightWrist", LeftWrist = "LeftWrist",
	RightHip = "RightHip", LeftHip = "LeftHip", RightKnee = "RightKnee", LeftKnee = "LeftKnee", RightAnkle = "RightAnkle", LeftAnkle = "LeftAnkle" }
local INK = Color3.fromRGB(26, 22, 28)
local WEAR = { hero = { gear = "A_" }, bandit = { gear = "B_", dye = true, skin = Color3.fromRGB(226, 178, 138), hands = INK, faces = { "Face", "Shock", "Dizzy" } },
	thief = { gear = "T_", top = Color3.fromRGB(88, 60, 42), legs = Color3.fromRGB(46, 42, 54), skin = Color3.fromRGB(236, 190, 148), hands = INK, faces = { "Cocky", "Scared" } },
	granny = { gear = "G_", top = Color3.fromRGB(132, 88, 112), legs = Color3.fromRGB(92, 66, 88), skin = Color3.fromRGB(230, 184, 150), hands = Color3.fromRGB(230, 184, 150), faces = { "Happy", "Angry" } } }
function S.actor(kind, scale)
	local w, k = WEAR[kind], scale or 1
	local d = _G.AvatarMaster:Clone() d.Name = kind
	for _, x in d:GetDescendants() do if x:IsA("Script") or x:IsA("LocalScript") or x:IsA("Sound") or x:IsA("BillboardGui") or x:IsA("Highlight") or x:IsA("ParticleEmitter") or x:IsA("Trail") or x:IsA("PointLight") or x:IsA("Animator") or x:IsA("Constraint") and not x:IsA("RigidConstraint") then x:Destroy() end end
	for _, n in { "RightHand", "LeftHand" } do for _, x in d[n]:GetChildren() do if x:IsA("Model") then x:Destroy() end end end
	local me = { m = d, root = d.HumanoidRootPart, j = {}, rest = {}, gear = {}, k = k, w = w }
	if kind ~= "hero" then
		for _, x in d:GetChildren() do if x:IsA("Accessory") then
			local h = x.Handle local pants = x.AccessoryType == Enum.AccessoryType.Pants
			if not h:FindFirstChildOfClass("WrapLayer") then x:Destroy() else
				local sa = h:FindFirstChildOfClass("SurfaceAppearance")
				if w.dye then if sa then sa.Color = pants and Color3.fromRGB(150, 60, 64) or Color3.fromRGB(190, 40, 44) end else
					if sa then sa:Destroy() end pcall(function() h.TextureID = "" end)
					h.Material, h.Color = Enum.Material.SmoothPlastic, pants and w.legs or w.top
				end
			end
		end end
		local bc = d:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
		pcall(function() d.Head.TextureID = "" end)
		for _, x in d.Head:GetChildren() do if x:IsA("Decal") or x:IsA("FaceControls") or x:IsA("SurfaceAppearance") then x:Destroy() end end
	end
	for _, x in d:GetDescendants() do if x:IsA("Motor6D") then x.Transform = CFrame.identity end end
	if k ~= 1 then d:ScaleTo(k) end
	Mesh.each(function(info, t)
		local body = d:FindFirstChild(info.on)
		if body and string.sub(info.name, 1, 2) == w.gear then
			local n = string.sub(info.name, 3)
			local p = t:Clone() p.Size *= k p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			local c = C(info.c * k) if kind == "hero" and n == "Band" then c = c + V(0, 0.13, 0) end p.CFrame = body.CFrame * c
			local wd = Instance.new("Weld") wd.Part0, wd.Part1, wd.C0 = body, p, c wd.Parent = p
			p.Name = n p.Parent = d me.gear[n] = p
		end
	end)
	local hum = d:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	pcall(function() hum.EvaluateStateMachine = false end)
	me.root.Anchored, me.root.Transparency = true, 1
	for _, x in d:GetDescendants() do
		if x:IsA("BasePart") then x.CanCollide, x.CanQuery, x.CanTouch = false, false, false end
		if x:IsA("Motor6D") then for j, n in NAMES do if x.Name == n then me.j[j] = x me.rest[j] = x.C0 end end end
	end
	local ink = Instance.new("Highlight") ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded
	ink.Adornee, ink.Parent = d, d
	d.Parent = stage
	if kind ~= "hero" then for _, p in d:GetChildren() do if p:IsA("MeshPart") and not me.gear[p.Name] then
		p.Color = p.Name == "Head" and w.skin or string.find(p.Name, "Hand") and w.hands or string.find(p.Name, "Foot") and INK or w.dye and INK or string.find(p.Name, "Leg") and w.legs or w.top
		p.Material = Enum.Material.SmoothPlastic
	end end end
	if me.gear.Rope then me.gear.Rope.Transparency = 1 me.gear.RopeUp.Transparency = 1 end
	if kind == "hero" and me.gear.AvAngry then me.gear.AvAngry.Transparency = 1 me.gear.AvSad.Transparency = 1 end
	if kind == "granny" and me.gear.Band then me.gear.Band.Transparency = 1 end
	return me
end
-- another player: the avatar's own body with other colours. light=true drops the cloth layers (crowds)
function S.player(top, legs, hair, skin, light, flat)
	local me = S.actor("hero") me.m.Name = "player"
	if me.gear.Band then me.gear.Band.Transparency = 1 end
	for _, x in me.m:GetChildren() do if x:IsA("Accessory") then
		local h = x:FindFirstChild("Handle") local cloth = h and h:FindFirstChildOfClass("WrapLayer") local sa = h and h:FindFirstChildOfClass("SurfaceAppearance")
		if cloth and light then x:Destroy() elseif h then
			local col = cloth and (x.AccessoryType == Enum.AccessoryType.Pants and legs or top) or hair
			if sa and cloth and not flat then sa.Color = col else if sa then sa:Destroy() end pcall(function() h.TextureID = "" end) h.Material, h.Color = Enum.Material.SmoothPlastic, col end
		end
	end end
	local bc = me.m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
	for _, p in me.m:GetChildren() do if p:IsA("MeshPart") and not me.gear[p.Name] then
		local n = p.Name p.Color = (n == "Head" or string.find(n, "Hand")) and skin or string.find(n, "Foot") and INK or (string.find(n, "Leg") or n == "LowerTorso") and legs or top
		if light and n ~= "Head" then pcall(function() p.TextureID = "" end) p.Material = Enum.Material.SmoothPlastic end
	end end
	return me
end
-- our own two ninjas: the avatar in the series' outfit and the game's headband; the rival in the same cut in night
-- blue with the game's SHADOW SCOUT mask, sword, sash and wraps
function S.ours() local n = S.actor("hero") if n.gear.Band then n.gear.Band.Transparency = 1 end return n end
local PIECES = { Head_Cloth_0 = 1, UpperTorso_Sheath_0 = 1, UpperTorso_Strap_3 = 1, UpperTorso_Grip_2 = 2, UpperTorso_Metal_1 = 2, UpperTorso_Sash_4 = 1, LowerTorso_Sash_3 = 1, RightLowerLeg_Wrap_5 = 1, LeftLowerLeg_Wrap_6 = 1, RightFoot_Wrap_0 = 1, LeftFoot_Wrap_1 = 1 }
function S.rival()
	local r = S.ours() r.m.Name = "rival" r.hilt = {}
	for _, n in { "NinjaOutfit", "NinjaOutfitMesh" } do local x = r.m:FindFirstChild(n, true) while x do x:Destroy() x = r.m:FindFirstChild(n, true) end end
	for _, w in r.m:GetDescendants() do if w:IsA("WrapLayer") then local sa = w.Parent:FindFirstChildOfClass("SurfaceAppearance") if sa then sa.Color = Color3.fromRGB(92, 82, 128) end end end
	for _, p in _G.ScoutMaster:GetDescendants() do if p:IsA("MeshPart") and PIECES[p.Name] and p.Parent.Name == "NinjaOutfitMesh" then
		local on for _, w in p:GetChildren() do if w:IsA("Weld") then on = w.Part0 end end local body = on and r.m:FindFirstChild(on.Name)
		if body then local c = on.CFrame:ToObjectSpace(p.CFrame) local q = p:Clone() for _, w in q:GetChildren() do if w:IsA("JointInstance") or w:IsA("Constraint") then w:Destroy() end end
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, false, true q.LocalTransparencyModifier = 0 if string.find(p.Name, "Sash") then q.Color = Color3.fromRGB(196, 34, 52) end q.CFrame = body.CFrame * c
			local wd = Instance.new("Weld") wd.Part0, wd.Part1, wd.C0 = body, q, c wd.Parent = q q.Parent = r.m if PIECES[p.Name] == 2 then table.insert(r.hilt, q) end end
	end end
	return r
end
-- the game's blade, long: set(cf) with the tip at -Z; hold(who, grip) in a right hand (GRIP goes on from the arm, CUT is the cuts' own grip)
S.GRIP, S.CUT, S.UPGRIP = C(0, -0.2, -0.05) * rot(-90, 0, 0), C(0, -0.12, -0.12) * rot(-50.3, 0, 0), C(0, -0.2, -0.05) * rot(62, 0, 0)
function S.sword()
	local FXK for _, x in game.Players.LocalPlayer:GetDescendants() do if x.Name == "Effects" and x:IsA("ModuleScript") then FXK = require(x) break end end
	local m = FXK.buildTanto() for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false end end m:ScaleTo(1.7) m.Parent = stage
	local h = Instance.new("Highlight") h.FillTransparency, h.OutlineColor, h.OutlineTransparency, h.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded h.Adornee, h.Parent = m, m
	local o = {} function o.set(cf) m:PivotTo(cf or AWAY) end function o.hold(who, grip) m:PivotTo(S.at(who, "RightHand") * (grip or S.GRIP)) end return o
end
-- the number over a head
local tags, WIDE = {}, { ["1"] = 0.62, ["#"] = 1.30, ["4"] = 1.06 }
function S.number(me)
	local q = { me = me, made = {} } table.insert(tags, q)
	return function(n, pop, gold, k) q.s, q.pop, q.gold, q.k = n and ("#" .. n) or nil, pop or 0, gold, k or 1 end
end
function S.tags(eye)                                                  -- real 3D digits, turned to the lens
	for _, q in tags do
		local used = {}
		if q.s and q.me.root.Position.Y > -200 and q.me.m.Parent then
			local k = q.k * (1 + 0.5 * q.pop) * 0.92 local w = 0 for i = 1, #q.s do w += WIDE[string.sub(q.s, i, i)] or 1.0 end
			local h = S.at(q.me, "Head").Position + UP * 1.18 * q.me.k + (q.me.shift or V(0, 0, 0)) local d = eye - h
			local cf = CFrame.lookAt(h, h + V(d.X, 0, d.Z)) local x = w / 2
			for i = 1, #q.s do local c = string.sub(q.s, i, i) local a = WIDE[c] or 1.0 local key = i .. c
				if not q.made[key] then q.made[key] = S.prop("N" .. (c == "#" and "H" or c)) for _, o in q.made[key].list do o.p.CastShadow = false o.p.Material = Enum.Material.SmoothPlastic end end
				used[key] = true for _, o in q.made[key].list do o.p.Color = q.gold and Color3.fromRGB(255, 196, 52) or Color3.new(1, 1, 1) end
				q.made[key].set(cf * C((x - a / 2) * k, 0, 0), k) x -= a end
		end
		for key, o in q.made do if not used[key] then o.set(nil) end end
	end
end
-- the game's own power effects, fired once each time the scene passes t (a still frame fires nothing)
local shots, FXC, fx1 = {}, nil, nil
function S.power(t, nature, pos, dir, more) table.insert(shots, { t = t, d = nature, p = pos, v = dir, m = more or {} }) end
function S.fire(nature, pos, dir, more)
	if not FXC then for _, x in game.Players.LocalPlayer:GetDescendants() do if x.Name == "Effects" and x:IsA("ModuleScript") then FXC = require(x) break end end fx1 = FXC.new() end
	local data = { style = "chakrahit", nature = nature, position = pos, direction = dir or V(0, 0, 1), heavy = true, owner = "stage" }
	for k, v in more or {} do data[k] = v end
	for _, l in FXC.layers do if l.name == "ChakraFlow" and l.impact then return l.impact(fx1, data, stage) end end
end
function S.powers(prev, now) if not _G.StageT0 or now < prev then return end for _, q in shots do if q.t > prev and q.t <= now then local ok, e = pcall(S.fire, q.d, type(q.p) == "function" and q.p() or q.p, q.v, q.m) if not ok then table.insert(S.log, tostring(e)) end end end end
function S.face(me, name)
	if me.now == name then return end me.now = name
	if me.w.faces then for _, n in me.w.faces do me.gear[n].Transparency = n == name and 0 or 1 end
	elseif me.gear.AvAngry then me.gear.AvAngry.Transparency = name == "Angry" and 0 or 1 me.gear.AvSad.Transparency = name == "Sad" and 0 or 1 end
end
function S.clip(name, t) return Au.sample(name, t) or {} end
function S.mix(p, q, u) local o = {} for n in NAMES do o[n] = (p[n] or CFrame.identity):Lerp(q[n] or CFrame.identity, u) end return o end
-- cf: the body's middle; add: turns on top; set: turns instead; soft: 0..1 of the clip
function S.pose(me, cf, p, add, soft, set)
	me.root.CFrame = cf
	for n, m in me.j do
		local c = p and p[n] or CFrame.identity
		if soft then c = CFrame.identity:Lerp(c, soft) end
		if me.k ~= 1 then c = C(c.Position * me.k) * c.Rotation end
		if add and add[n] then c = c * add[n] end
		if set and set[n] then c = set[n] end
		m.C0 = me.rest[n] * c
	end
end
function S.away(...) for _, me in { ... } do me.root.CFrame = AWAY end end
function S.stand(me, pos, dir) local p = pos + UP * 3 * me.k return CFrame.lookAt(p, p + dir) end
function S.lie(pos, dir, roll) return CFrame.lookAt(pos + UP * 0.62, pos + UP * 0.62 + dir) * A(rad(roll or 90), 0, 0) end
local CHAIN = { RightHand = { "Root", "Waist", "Right", "RightElbow", "RightWrist" }, LeftHand = { "Root", "Waist", "Left", "LeftElbow", "LeftWrist" }, Head = { "Root", "Waist", "Neck" }, UpperTorso = { "Root", "Waist" } }
function S.at(me, part) local cf = me.root.CFrame for _, n in CHAIN[part] do local m = me.j[n] cf = cf * m.C0 * m.C1:Inverse() end return cf end
S.LYING = { Waist = rot(4), Neck = rot(0, 38), Right = rot(60, 0, 74), Left = rot(-20, 0, -58), RightElbow = rot(30), LeftElbow = rot(40), RightHip = rot(10, 0, 14), LeftHip = rot(34, 0, -10), LeftKnee = rot(-60) }
S.SIT = { Waist = rot(-8), RightHip = rot(86, 0, 8), LeftHip = rot(86, 0, -8), RightKnee = rot(-84), LeftKnee = rot(-84), Right = rot(40, 0, 2), Left = rot(40, 0, -2), RightElbow = rot(40), LeftElbow = rot(40) }
-- hand signs of our own: four shapes, one every `beat` seconds, the hands snap from one to the next
local SIGN = { { 44, 92, 44, 92 }, { 62, 68, 36, 106 }, { 36, 106, 62, 68 }, { 72, 84, 72, 84 } }
function S.sign(t, beat)
	local n = math.floor(t / beat) local q = out3((t / beat - n) * 2.4)
	local a, b = SIGN[n % 4 + 1], SIGN[(n + 1) % 4 + 1]
	local function m(i) return lerp(a[i], b[i], q) end
	return { Right = rot(m(1), 0, -30), RightElbow = rot(m(2), 0, -16), Left = rot(m(3), 0, 30), LeftElbow = rot(m(4), 0, 16), Waist = rot(-3 + 2 * math.sin(t * 40)), Neck = rot(3) }
end
-- loose cloth behind a head: yaw turns it with the wind, low puts it at the scarf
function S.tail(me, o, t, yaw, lift, low)
	local h = S.at(me, "Head") local k = me.k
	o.set(h * C(0, (low and -0.52 or 0.34) * k, (low and 0.62 or 0.80) * k) * A(rad((lift or 6) + 7 * math.sin(t * 9)), rad((yaw or 0) + 9 * math.sin(t * 6.3 + 1)), 0))
end
-- ---------------------------------------------------------------- props
function S.prop(name, scale)
	local k, list = scale or 1, {}
	Mesh.each(function(info, t) if info.name == "P_" .. name then local p = t:Clone() p.Size *= k p.Anchored = true p.CanCollide, p.CanQuery, p.CanTouch = false, false, false p.CFrame = AWAY p.Parent = stage if string.sub(name, 1, 5) == "Chunk" then pcall(function() p.TextureID = "" end) p.Color, p.Material = Color3.fromRGB(214, 224, 255), Enum.Material.Concrete end table.insert(list, { p = p, c = info.c, s = p.Size / k }) end end)
	if name == "Barrel" then for _, q in list do pcall(function() q.p.DoubleSided = true end) end end
	local o = { k = k, list = list }
	function o.set(cf, s) for _, q in list do if s then q.p.Size = q.s * math.max(0.01, s) end q.p.CFrame = cf and cf * C(q.c * (s or k)) or AWAY end end
	function o.ink() local m = Instance.new("Model") for _, q in list do q.p.Parent = m end m.Parent = stage local h = Instance.new("Highlight") h.FillTransparency, h.OutlineColor, h.OutlineTransparency, h.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded h.Adornee, h.Parent = m, m return o end
	return o
end
-- things thrown: smoke that swells and goes, chunks and coins that fall and lie
local fx, G = {}, 42
function S.smoke(t, pos, size, n, life, seed)
	local r, l = Random.new(seed or 1), {}
	for i = 1, n or 9 do local a, h = r:NextNumber(0, 6.28), r:NextNumber(-0.7, 1) table.insert(l, { o = S.prop("Puff"), d = V(math.cos(a) * r:NextNumber(0.4, 1), h, math.sin(a) * r:NextNumber(0.4, 1)), s = r:NextNumber(0.75, 1.25), a = a }) end
	table.insert(fx, function(now)
		local e = (now - t) / (life or 0.75)
		for _, q in l do if e < 0 or e >= 1 then if q.on ~= false then q.on = false q.o.set(nil) end else q.on = true
			q.o.set(C((type(pos) == "function" and pos(t) or pos) + q.d * size * (0.35 + 1.05 * out3(e)) + UP * size * 0.7 * e) * A(q.a + e, q.a * 2, e * 1.4), size * 0.62 * q.s * (out3(e * 5) * (1 - ease((e - 0.35) / 0.65)))) end end
	end)
end
function S.throw(names, t, life, n, seed, from, dir, spread, up, floor, size, stream)
	local r, l = Random.new(seed), {}
	for i = 1, n do local a = r:NextNumber(0, 6.28) local k = (size or 1) * r:NextNumber(0.6, 1.25)
		table.insert(l, { o = S.prop(names[(i - 1) % #names + 1], k), v = dir + V(math.cos(a), 0, math.sin(a)) * r:NextNumber(0.2, 1) * spread + UP * r:NextNumber(up * 0.45, up), w = r:NextNumber(5, 14), a = a, d = stream and r:NextNumber(0, stream) or 0, h = 0.3 * k, flat = names[1] == "Coin" }) end
	table.insert(fx, function(now)
		for _, q in l do
			local e = now - t - q.d
			if e < 0 or now >= t + life then if q.on ~= false then q.on = false q.o.set(nil) end else q.on = true
				local p0 = type(from) == "function" and from(t + q.d) or from
				local fall = (q.v.Y + math.sqrt(math.max(0, q.v.Y ^ 2 + 2 * G * (p0.Y - floor - q.h)))) / G
				if e < fall then q.o.set(C(p0 + q.v * e - UP * (G / 2 * e * e)) * A(e * q.w, q.a, e * q.w * 0.6)) else
					local g = e - fall local y = math.max(0, 7 * g - G / 2 * g * g) local s = math.min(g, 0.34) * 0.4
					local x = p0 + V(q.v.X, 0, q.v.Z) * (fall + s)
					q.o.set(C(x.X, floor + q.h + y, x.Z) * A(0, q.a, 0) * (q.flat and A(math.pi / 2, 0, 0) or A(fall * q.w, 0, fall * q.w * 0.6)))
				end
			end
		end
	end)
end
-- ---------------------------------------------------------------- shots, clock, camera
function S.shot(a, b, name, act, cam) table.insert(S.shots, { a = a, b = b, name = name, act = act, cam = cam }) end
function S.look(eye, at, fov, roll) return CFrame.lookAt(eye, at) * A(0, 0, rad(roll or 0)), fov end
S.all = {}
function S.frame(t)
	if S.pre then S.pre(t) end
	S.powers(S.prev or 0, t) S.prev = t
	for _, s in S.shots do if t >= s.a and t < s.b then
		if S.last ~= s then S.last = s for _, me in S.all do me.root.CFrame = AWAY end for _, o in S.props or {} do o.set(nil) end end
		s.act(t, t - s.a) for _, f in fx do f(t) end
		local cam, cf, fov = workspace.CurrentCamera, s.cam(t, t - s.a)
		cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = cf cam.FieldOfView = fov or 58
		S.tags(cf.Position)
		if S.clock then Lighting.ClockTime = S.clock end
		local folk = workspace:FindFirstChild("KonohaFolk") if folk then folk.Parent = nil end
		return
	end end
end
function S.clean()
	local folk = workspace:FindFirstChild("KonohaFolk") if folk then folk.Parent = nil end
	local hub = workspace.NinjaDuelHub
	local masters = hub:FindFirstChild("Masters") if masters then masters.Parent = nil end
	local HIDE = { CliffHead = true, HokageResidence = true, Scaffold = true, GreatGate = true, Ichiraku = true }
	for _, x in workspace:GetDescendants() do
		if HIDE[x.Name] or S.hide and x:IsA("BasePart") and S.hide(x) then
			local all = x:GetDescendants() table.insert(all, x)
			for _, p in all do if p:IsA("BasePart") or p:IsA("Decal") then p.Transparency = 1 if p:IsA("BasePart") then p.CastShadow = false end elseif p:IsA("SurfaceGui") or p:IsA("Light") then p.Enabled = false end end
		end
		if x:IsA("Model") and x:FindFirstChildOfClass("Humanoid") and not x:IsDescendantOf(stage) then pcall(function() x.Parent = nil end) end
	end
	if not _G.StageGuard then _G.StageGuard = workspace.DescendantAdded:Connect(function(x) if x:IsA("Humanoid") and not x:FindFirstAncestor("HuntStage") then task.defer(function() pcall(function() x.Parent.Parent = nil end) end) end end) end
	for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
end
function S.go(stop)
	S.stop = stop
	pcall(function() RS:UnbindFromRenderStep("NDHunt") end)
	RS:BindToRenderStep("NDHunt", Enum.RenderPriority.Last.Value + 60, function()
		local t = _G.StageT0 and (os.clock() - _G.StageT0) or _G.StageFreeze or 0
		local ok, e = pcall(S.frame, clamp(t, 0, S.stop - 0.01)) if not ok and not S.log[e] then S.log[e] = true table.insert(S.log, tostring(e)) end
	end)
	_G.Stage = S
	return S
end
local actor, face, clip, mix, pose, stand, lie, prop, shot, look, at = S.actor, S.face, S.clip, S.mix, S.pose, S.stand, S.lie, S.prop, S.shot, S.look, S.at
