-- ================================================================ « WATCH THE SCROLL. » (episode 1), read from the Blender file (NinjaDuel_Ep1_WatchTheScroll.blend -> NDCM_Ep1Data)
-- X = right of the picture, Z = toward the lens. The forest, the gate and the village behind it are the game's own Blender models (tools/blender/plan01_*).
local D = require(R[_G.FightData or "NDCM_Ep1Data"]) local E = require(R.NDCM_Ep1Mesh)
local HOME = _G.EpHome or C(6000, 0, 0) * A(0, math.rad(-114.4), 0)   -- turned so that the game's own sun comes over the lens's right shoulder
local raw do
	local s, map, n = D.data, {}, 0 local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do map[string.byte(abc, i)] = i - 1 end
	raw = buffer.create(#s // 4 * 3)
	for i = 1, #s, 4 do local a, b, c, d = string.byte(s, i, i + 3) local v = map[a] * 262144 + map[b] * 4096 + (map[c] or 0) * 64 + (map[d] or 0)
		buffer.writeu8(raw, n, v // 65536) buffer.writeu8(raw, n + 1, v // 256 % 256) buffer.writeu8(raw, n + 2, v % 256) n += 3 end
end
local f32, i16 = buffer.readf32, buffer.readi16
local function turn(o) return i16(raw, o) / 32767, i16(raw, o + 2) / 32767, i16(raw, o + 4) / 32767, i16(raw, o + 6) / 32767 end
local function frameAt(o) return CFrame.new(f32(raw, o), f32(raw, o + 4), f32(raw, o + 8), turn(o + 12)) end
local BODY, LENS, PROP = 12 + 8 * 15, 24, 28
local cuts = {} for _, q in D.shots do cuts[math.floor(q[2] * D.fps + 0.999)] = true end
S.clock = 15.6
-- ---------------------------------------------------------------- the place, once
local tpl = {} E.each(function(info, t) tpl[info.name] = tpl[info.name] or {} table.insert(tpl[info.name], { info, t }) end)
local set = workspace:FindFirstChild("NDSet") if set and set:GetAttribute("v") ~= _G.EpSet then set:Destroy() set = nil end
if not set then
	set = Instance.new("Folder") set.Name = "NDSet" set:SetAttribute("v", _G.EpSet) local PLAN = HOME * C(0, 0, -640) local n = 0
	for _, q in E.Put do for _, key in { "S_" .. q[1], "S_" .. q[1] .. "*" } do for _, e in tpl[key] or {} do
		local k = V(q[6], q[7], q[8]) local p = e[2]:Clone() p.Size = e[1].h * 2 * k p.CFrame = PLAN * C(q[2], q[3], q[4]) * A(0, math.rad(q[5]), 0) * C(e[1].c * k) p.CastShadow = not (string.find(q[1], "^Wood") or string.find(q[1], "^Tree") or string.find(q[1], "^Garland") or string.find(q[1], "^Rope")) p.Parent = set n += 1
		if n % 60 == 0 then task.wait() end end end end
	for _, key in { "X_Bark", "X_Leaves" } do for _, e in tpl[key] do local p = e[2]:Clone() p.CFrame = HOME * C(-16.8, 0, -1) * C(e[1].c) p.CastShadow = false p.Parent = set end end
	local g = Instance.new("Part") g.Anchored, g.CanCollide, g.CanQuery, g.Size, g.Color, g.Material = true, false, false, V(2048, 1, 2048), Color3.fromRGB(74, 104, 52), Enum.Material.SmoothPlastic g.CFrame = HOME * C(0, -0.62, -500) g.Parent = set
	set.Parent = workspace
end
for _, m in workspace:GetChildren() do if m:IsA("Model") and game.Players:GetPlayerFromCharacter(m) then m.Parent = nil end end
S.pre = function() local c = game.Players.LocalPlayer.Character if c and c.Parent then c.Parent = nil end end
-- ---------------------------------------------------------------- who, and what they hold
local n0 = #Mesh.Index if not _G.EpWear then _G.EpWear = true E.each(function(info, t) if string.sub(info.name, 1, 2) == "B_" then n0 += 1 Mesh.Index[n0] = info Mesh.T[n0] = t end end) end
local me, foe = S.actor("hero"), S.actor("brigand") me.m.Name = "me" S.all = { me, foe } S.props = {}
if me.gear.Swollen then me.gear.Swollen.Transparency = 1 end
local things = {}
for i, name in D.props do local l = {} for _, e in tpl[name] do local p = e[2]:Clone() p.Parent = stage table.insert(l, { p, e[1] }) end things[i] = l end
local three = {}
for _, q in D.wait do local a = S.actor(q.kind) a.home = HOME * C(q.x, 3, q.z) * A(0, math.rad(q.face), 0) for j, r in q.pose do if a.j[j] then a.j[j].C0 = a.rest[j] * A(math.rad(r[1]), math.rad(r[2]), math.rad(r[3])) end end
	if a.gear.Shock then a.gear.Shock.Transparency = 1 end table.insert(three, a) end
S.dust = Color3.fromRGB(214, 194, 158)
for i, q in D.dust do S.smoke(q[1], HOME * V(q[2], q[3], q[4]), q[5] * (q[7] < 0.5 and 0.42 or 0.62), q[6], 0.62, i + 3) end
S.dust = nil
-- the paper bomb goes off: a white-hot heart, fire, then smoke
local FIRE = { hot = { Color3.fromRGB(255, 196, 96), Enum.Material.Neon }, fire = { Color3.fromRGB(226, 84, 16), Enum.Material.Neon }, smoke = { Color3.fromRGB(112, 102, 104), Enum.Material.Sand } }
local puffs = {} for _, q in D.blast do local o = S.prop("Puff") table.insert(puffs, { o = o, t = q[1], kind = FIRE[q[2]], p = HOME * V(q[3], q[4], q[5]), s = q[6], d = HOME:VectorToWorldSpace(V(q[7], q[8], q[9])), z = q[10], life = q[11], a = q[1] * 7 + q[7] * 9 }) end
for _, x in stage:GetDescendants() do if x:IsA("BasePart") and x.Name == "Puff" then x:SetAttribute("dusty", true) end end
table.insert(S.fx, function(now)
	for _, q in puffs do local e = (now - q.t) / q.life
		if e < 0 or e >= 1 then if q.on ~= false then q.on = false q.o.set(nil) end else
			if not q.dyed then q.dyed = true for _, l in q.o.list or {} do l.p.Color, l.p.Material = q.kind[1], q.kind[2] end end
			q.on = true q.o.set(C(q.p + q.d * q.s * (0.35 + 1.05 * out3(e)) + UP * q.s * 0.7 * e) * A(q.a + e, q.a * 2, e * 1.4), q.s * 0.55 * q.z * (out3(math.min(1, e * 5)) * (1 - ease(clamp((e - 0.35) / 0.65, 0, 1))))) end end
end)
-- over the puffs, the engine's own fire and smoke, so that their edges melt
local heart = Instance.new("Part") heart.Anchored, heart.CanCollide, heart.CanQuery, heart.Transparency, heart.Size = true, false, false, 1, V(1.5, 1.5, 1.5) heart.CFrame = C(HOME * V(D.blast[1][3], D.blast[1][4], D.blast[1][5])) heart.Parent = stage
local function burst(tex, n, size, life, speed, c0, c1, tr, light, acc) local e = Instance.new("ParticleEmitter") e.Enabled, e.Texture, e.LightEmission, e.LightInfluence = false, tex, light, 1 - light e.Size, e.Lifetime, e.Rate, e.Speed, e.Drag, e.Acceleration = size, life, 0, speed, 4, acc e.Color, e.Transparency, e.SpreadAngle, e.Rotation, e.RotSpeed = ColorSequence.new(c0, c1), tr, Vector2.new(180, 180), NumberRange.new(0, 360), NumberRange.new(-50, 50) e.ZOffset = 1.5 e.Parent = heart return { e = e, n = n } end
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local bursts = { { 0, burst("rbxasset://textures/particles/fire_main.dds", 46, NS({ NK(0, 2.2), NK(0.4, 5.2), NK(1, 2) }), NumberRange.new(0.25, 0.5), NumberRange.new(6, 22), Color3.fromRGB(255, 232, 150), Color3.fromRGB(255, 96, 24), NS({ NK(0, 0.1), NK(0.6, 0.35), NK(1, 1) }), 0.9, V(0, 6, 0)) },
	{ 0.10, burst("rbxasset://textures/particles/smoke_main.dds", 44, NS({ NK(0, 2.5), NK(0.4, 6), NK(1, 8.5) }), NumberRange.new(0.8, 1.6), NumberRange.new(4, 18), Color3.fromRGB(96, 84, 82), Color3.fromRGB(150, 140, 136), NS({ NK(0, 0.35), NK(0.4, 0.5), NK(1, 1) }), 0.05, V(0, 5, 0)) },
	{ 0, burst("rbxasset://textures/particles/sparkles_main.dds", 60, NS({ NK(0, 0.7), NK(1, 0) }), NumberRange.new(0.4, 0.9), NumberRange.new(20, 46), Color3.fromRGB(255, 246, 200), Color3.fromRGB(255, 140, 40), NS(0), 1, V(0, -30, 0)) } }
local blaze = Instance.new("PointLight") blaze.Color, blaze.Range, blaze.Brightness, blaze.Enabled = Color3.fromRGB(255, 170, 80), 34, 0, true blaze.Parent = heart
table.insert(S.fx, function(now)
	local slow = _G.Slow and _G.Slow.k or 1
	for _, q in bursts do local e = q[2].e e.TimeScale = slow local at = D.boom + q[1] if now >= at and now < at + 0.5 then if not q.done then q.done = true e:Emit(q[2].n) end elseif q.done and now < at then q.done = false e:Clear() end end
	local u = now - D.boom blaze.Brightness = u >= 0 and u < 0.7 and 3.4 * (1 - u / 0.7) ^ 2 or 0
end)
-- its fuse: a flame that eats the paper from below, sparks
local fuse = Instance.new("Part") fuse.Anchored, fuse.CanCollide, fuse.CanQuery, fuse.Transparency, fuse.Size = true, false, false, 1, V(0.7, 0.1, 0.1) fuse.Parent = stage
local function emit(tex, size, life, rate, speed, c0, c1) local e = Instance.new("ParticleEmitter") e.Enabled, e.Texture, e.LightEmission, e.LightInfluence = false, tex, 1, 0 e.Size, e.Lifetime, e.Rate, e.Speed = size, life, rate, speed e.Color = ColorSequence.new(c0, c1) e.SpreadAngle, e.Rotation = Vector2.new(60, 60), NumberRange.new(0, 360) e.EmissionDirection = Enum.NormalId.Top e.Parent = fuse return e end
local flame = emit("rbxasset://textures/particles/fire_main.dds", NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0.1) }), NumberRange.new(0.12, 0.26), 60, NumberRange.new(1, 2.5), Color3.fromRGB(255, 226, 140), Color3.fromRGB(255, 104, 30))
local spark = emit("rbxasset://textures/particles/sparkles_main.dds", NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(1, 0) }), NumberRange.new(0.2, 0.5), 70, NumberRange.new(4, 9), Color3.fromRGB(255, 244, 190), Color3.fromRGB(255, 140, 40)) spark.Acceleration, spark.SpreadAngle = V(0, -14, 0), Vector2.new(180, 180)
local glow = Instance.new("PointLight") glow.Color, glow.Range, glow.Brightness, glow.Enabled = Color3.fromRGB(255, 160, 70), 7, 2, false glow.Parent = fuse
-- a soft light on the side of the lens, that nobody sees
for _, x in workspace:GetChildren() do if x.Name == "NDFill" then x:Destroy() end end
for _, q in { { -12, 5, 10, 26, 0.55 }, { -4, 6, 13, 34, 0.45 }, { 7, 6, 12, 34, 0.45 }, { 3, 7, -11, 26, 0.5 } } do local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = "NDFill", true, false, false, 1, V(1, 1, 1) p.CFrame = HOME * C(q[1], q[2], q[3]) p.Parent = workspace
	local l = Instance.new("PointLight") l.Range, l.Brightness, l.Color, l.Shadows = q[4], q[5] * (_G.EpFill or 0.3), Color3.fromRGB(255, 236, 214), false l.Parent = p end
local awayT, sealT = 0, D.seals for _, q in D.shots do if q[1] == "away" then awayT = q[2] end end
local function shown(g, on) if g then local v = on and 0 or 1 if g.Transparency ~= v then g.Transparency = v end end end
local function act(t)
	local x = math.clamp(t * D.fps, 0, D.n - 1.001) local i = math.floor(x) local u = x - i if cuts[i + 1] then u = 0 end
	local a, b = i * D.stride, (i + 1) * D.stride
	for k, who in { me, foe } do
		local oa, ob = a + (k - 1) * BODY, b + (k - 1) * BODY
		who.root.CFrame = HOME * frameAt(oa):Lerp(frameAt(ob), u)
		for j = 2, 15 do local name = D.joints[j] local m = who.j[name] if m then local o = 12 + 8 * (j - 1)
			m.C0 = who.rest[name] * CFrame.new(0, 0, 0, turn(oa + o)):Lerp(CFrame.new(0, 0, 0, turn(ob + o)), u) end end
		who.j.Root.C0 = who.rest.Root
	end
	for k, l in things do
		local oa, ob = a + 2 * BODY + LENS + (k - 1) * PROP, b + 2 * BODY + LENS + (k - 1) * PROP local s0, s1 = f32(raw, oa + 20), f32(raw, ob + 20) local on = s0 > 0
		for _, e in l do shown(e[1], on) if on then
			local w = s1 > 0 and u or 0 local cf = frameAt(oa):Lerp(frameAt(ob), w) local kx, ky = lerp(s0, s1, w), lerp(f32(raw, oa + 24), f32(raw, ob + 24), w) local s = V(kx, ky, kx)
			e[1].Size = e[2].h * 2 * s e[1].CFrame = HOME * cf * C(e[2].c * s)
			if D.props[k] == "X_Tag" then fuse.CFrame = HOME * cf * C(0, -1.24 * ky, 0) end
		else e[1].CFrame = HOME * C(0, -60, 0) end end
	end
	local burn = t >= awayT and t < D.boom and not (S.memory and S.memory(t)) flame.Enabled, spark.Enabled, glow.Enabled = burn, burn, burn
	local slow = _G.Slow and _G.Slow.k or 1 flame.TimeScale, spark.TimeScale = slow, slow if not burn and t < awayT - 0.2 or t > D.boom + 0.02 then flame:Clear() spark:Clear() end
	local f = "None" for _, q in D.faces do if t >= q[1] then f = q[2] end end S.face(me, f)
	local g = "Face" for _, q in D.foeFaces do if t >= q[1] then g = q[2] end end
	shown(foe.gear.Face, g == "Face") shown(foe.gear.Shock, g == "Shock") shown(foe.gear.Dizzy, g == "Dizzy") shown(foe.gear.Soot, g == "Dizzy") shown(foe.gear.bHead, g ~= "Dizzy")
	for _, w in three do w.root.CFrame = t >= sealT + 0.014 and w.home or HOME * C(0, -300, 0) end
	local L = a + 2 * BODY local M = b + 2 * BODY
	S.lens = HOME * frameAt(L):Lerp(frameAt(M), u) S.fov = lerp(f32(raw, L + 20), f32(raw, M + 20), u)
end
S.memory = function(t) for i, q in D.shots do if (q[1] == "p1" or q[1] == "p2") and t >= q[2] and t < (D.shots[i + 1] and D.shots[i + 1][2] or 99) then return true end end return false end
local stop = D.n / D.fps
shot(0, stop, "fight", act, function() return S.lens, S.fov end)
S.clean()
-- the sun stands in front of them here: the picture is stopped down
pcall(function() game:GetService("RunService"):UnbindFromRenderStep("NDExpo") end) _G.Expo = _G.Expo or { -0.32, 2.5 }
game:GetService("RunService"):BindToRenderStep("NDExpo", Enum.RenderPriority.Last.Value + 90, function() game.Lighting.ExposureCompensation = _G.Expo[1] game.Lighting.Brightness = _G.Expo[2] game.Lighting.NinjaLookDepth.Enabled = false end)
return S.go(stop)
