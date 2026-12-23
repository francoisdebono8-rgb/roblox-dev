-- ================================================================ « WATCH THE SMOKE. » (fight 1), read from fight.py / the Blender file
-- X = along the street, Z = toward the lens of a profile, the sun at +X. The street is François's own village (KonohaV2, his north avenue), where it stands in the game.
local D = require(R[_G.FightData or "NDCM_Ep1cData2"]) local E = require(R.NDCM_Ep1cMesh2) local K = D.key for _, q in D.shots do if q[1] == "blade" then K.blade_ = q[2] end end
local HOME = CFrame.fromMatrix(V(0, 0.46, -3345), V(0, 0, 1), V(0, 1, 0), V(-1, 0, 0))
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
local BODY, LENS = 12 + 8 * 15, 24
local cuts = {} for _, q in D.shots do cuts[math.floor(q[2] * D.fps + 0.999)] = true end
local function inShot(t) for _, q in D.shots do if t < q[3] then return q[1], q end end return "end", D.shots[#D.shots] end
local slowk = function() return _G.Slow and _G.Slow.k or 1 end
-- ---------------------------------------------------------------- the village: only what the lens can see stays
local LK = _G.Ep1bLook or {}
S.pre = function() local c = game.Players.LocalPlayer.Character if c and c.Parent then c.Parent = nil end end
-- ---------------------------------------------------------------- who
local n0 = #Mesh.Index E.each(function(info, t) if string.sub(info.name, 1, 2) == "F_" or string.sub(info.name, 1, 2) == "A_" then for _, x in Mesh.Index do if x.name == info.name then return end end n0 += 1 Mesh.Index[n0] = info Mesh.T[n0] = t end end)
local me, foe = S.actor("hero"), S.actor("storm") me.m.Name, foe.m.Name = "me", "foe" S.all, S.props = {}, {}
if me.gear.Swollen then me.gear.Swollen.Transparency = 1 end if foe.gear.Blade then foe.gear.Blade.Transparency = 1 end
local crowd = {} for i = 1, D.slots do local c = S.actor("hero") c.m.Name = "clone" .. i if c.gear.Swollen then c.gear.Swollen.Transparency = 1 end S.face(c, i % 3 == 0 and "None" or "Angry") crowd[i] = c if i % 4 == 0 then task.wait() end end
local next2 = {} for _, q in D.wait do local a = S.actor(q[1]) a.home = HOME * C(q[2], 3, q[3] * 0.84) * A(0, rad(q[4]), 0) if a.gear.Shock then a.gear.Shock.Transparency = 1 end
	for j, r in { Right = rot(10, 0, 16), Left = rot(-4, 0, -16), RightElbow = rot(20), LeftElbow = rot(22), Waist = rot(2) } do a.j[j].C0 = a.rest[j] * r end local DYE = { sand = { Color3.fromRGB(255, 206, 142), Color3.fromRGB(226, 186, 140) }, tide = { Color3.fromRGB(150, 190, 255), Color3.fromRGB(140, 170, 235) } }
	-- the first rival's cloth, tinted: an engine picture is shown for him, not for a third or a fourth body
	local function map(m, pants) for _, x in m:GetDescendants() do if x:IsA("SurfaceAppearance") and x.Parent:FindFirstChildOfClass("WrapLayer") and (x.Parent.Parent.Name == "SeriesPants") == pants then return x end end end
	for k, pants in { false, true } do local good, bad = map(foe.m, pants), map(a.m, pants) if good and bad then local h, n = bad.Parent, good:Clone() n.Color = DYE[q[1]][k] bad:Destroy() n.Parent = h end end table.insert(next2, a) end
local tpl = {} E.each(function(info, t) tpl[info.name] = { info, t } end)
local function thing(name, ink) local e = tpl[name] local p = e[2]:Clone() p.CFrame = AWAY p.Parent = stage local c = C(e[1].c)
	if ink then local m = Instance.new("Model") p.Parent = m m.Parent = stage local h = Instance.new("Highlight") h.FillTransparency, h.OutlineColor, h.OutlineTransparency, h.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded h.Adornee, h.Parent = m, m end
	return { p = p, set = function(cf) p.CFrame = cf and cf * c or AWAY end } end
local blade, knife, log = thing("X_Blade", true), thing("X_Kunai", true), thing("X_Log", true) blade.p.Reflectance = 0.12
do local k, e = 2.1, tpl.X_Kunai[1] knife.p.Size *= k knife.set = function(cf) knife.p.CFrame = cf and cf * C(e.c * k) or AWAY end end
local logA, logB = thing("X_LogA", true), thing("X_LogB", true)
-- what the blade leaves in the air
do local h = blade.p.Size.Y local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment") a0.Position, a1.Position = V(0, -h * 0.16, 0), V(0, h * 0.5, 0) a0.Parent, a1.Parent = blade.p, blade.p
	local tr = Instance.new("Trail") tr.Attachment0, tr.Attachment1, tr.LightEmission, tr.LightInfluence, tr.FaceCamera = a0, a1, 0.7, 0, false tr.Color = ColorSequence.new(Color3.fromRGB(255, 248, 230), Color3.fromRGB(255, 190, 140)) tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }) tr.MinLength = 0.02 tr.Parent = blade.p S.trails = { tr }
end
-- ---------------------------------------------------------------- the evening
local dome = tpl.X_Dome[2]:Clone() dome.Size = V(1, 1, 1) * 0 + tpl.X_Dome[1].h * 2 * 1000 dome.CFrame = HOME * C(tpl.X_Dome[1].c * 1000) dome.CastShadow = false dome.DoubleSided = true dome.Color = LK.dome or Color3.fromRGB(150, 138, 142) dome.Parent = stage
-- ---------------------------------------------------------------- the papers: our own drawing on a thin curled sheet
local AS = game:GetService("AssetService")
local sheet do
	local px = buffer.create(D.tw * D.th * 4) local map, n = {}, 0 local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" for i = 1, 64 do map[string.byte(abc, i)] = i - 1 end
	local function put(k) if n < D.tw * D.th then local c = D.pal[k + 1] buffer.writeu8(px, n * 4, c[1]) buffer.writeu8(px, n * 4 + 1, c[2]) buffer.writeu8(px, n * 4 + 2, c[3]) buffer.writeu8(px, n * 4 + 3, 255) n += 1 end end
	local s = D.tagpx for i = 1, #s, 4 do local a, b, c, d = string.byte(s, i, i + 3) local v = map[a] * 262144 + map[b] * 4096 + (map[c] or 0) * 64 + (map[d] or 0) for _, y in { v // 65536, v // 256 % 256, v % 256 } do put(y // 16) put(y % 16) end end
	local img = AS:CreateEditableImage({ Size = Vector2.new(D.tw, D.th) }) img:WritePixelsBuffer(Vector2.zero, Vector2.new(D.tw, D.th), px) S.img = img
	local em = AS:CreateEditableMesh({})
	if not em then -- the engine's budget for built meshes is spent: a plain sheet, for the takes where no paper is seen
		sheet = Instance.new("Part") sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch, sheet.Size, sheet.Color = true, false, false, false, V(1, 2, 0.02), Color3.fromRGB(240, 226, 190) table.insert(S.log or {}, "plain papers")
	else local vs, us = {}, {}
	for i = 0, 8 do local y = -1 + i / 4 for _, x in { -0.5, 0.5 } do table.insert(vs, em:AddVertex(V(x, y, -0.13 * (1 - y * y)))) table.insert(us, em:AddUV(Vector2.new(x + 0.5, (1 - y) / 2))) end end
	for i = 0, 7 do local a, b, c, d = 2 * i + 1, 2 * i + 2, 2 * i + 4, 2 * i + 3
		for _, q in { { a, b, c }, { a, c, d } } do local f = em:AddTriangle(vs[q[1]], vs[q[2]], vs[q[3]]) em:SetFaceUVs(f, { us[q[1]], us[q[2]], us[q[3]] }) end end
	sheet = AS:CreateMeshPartAsync(Content.fromObject(em)) sheet.TextureContent = Content.fromObject(img) sheet.DoubleSided = true sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch = true, false, false, false sheet.Color, sheet.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	end
	S.sheet0 = sheet.Size
end
local PW = 0.80
local papers = {} for i, q in D.tags do local p = sheet:Clone() p.Size = S.sheet0 * PW p.CFrame = AWAY p.Parent = stage local h = Instance.new("Part") h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow, h.Material, h.Transparency, h.Size, h.CFrame = true, false, false, false, false, Enum.Material.Neon, 0.52, V(PW * 1.10, PW * 2.10, 0.02), AWAY h.Color = Color3.fromRGB(255, 96, 20) h.Parent = stage papers[i] = { h = h, p = p, cf = HOME * C(q[1], q[2] + 0.05, q[3]) * A(0, rad(q[4]), 0) * A(rad(90), 0, 0), lit = q[5] } end
local lastp = sheet:Clone() lastp.Size = S.sheet0 * PW lastp.CFrame = AWAY lastp.Parent = stage
local onme = sheet:Clone() onme.Size = S.sheet0 * 0.42 onme.CFrame = AWAY onme.Parent = stage
local glow = {} for i = 1, 9 do local a, d = i * 2.4, 1.6 + i * 0.75 local p = Instance.new("Part") p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = true, false, false, 1, V(0.2, 0.2, 0.2) p.CFrame = HOME * C(d * math.cos(a), 1.1, d * math.sin(a)) p.Parent = stage local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Shadows = Color3.fromRGB(255, 128, 44), 9, 0, false l.Parent = p glow[i] = { l = l, d = d } end
-- ---------------------------------------------------------------- smoke and fire: Blender's billows, the engine's own smoke and flames over them so that their edges melt
local pool = {}
local function puff(kind, k) local e = tpl["S" .. (k % (kind == "Blue" and 2 or 4)) .. "_" .. kind] local p = e[2]:Clone() p.CastShadow = false p.CFrame = AWAY p.Parent = stage if kind == "Smoke" then p.Color = LK.smoke or Color3.fromRGB(216, 208, 208) end return { p = p, h = e[1].h * 2, c = e[1].c, set = function(q, cf, s, tr) if not cf or s < 0.02 then if q.on ~= false then q.on = false q.p.CFrame = AWAY end return end q.on = true q.p.Size = q.h * s q.p.CFrame = cf * C(q.c * s) if tr ~= q.tr then q.tr = tr q.p.Transparency = tr or 0 end end } end
local fxs = {}
-- a cloud: n billows that swell from a place and go; life in seconds of film
local function cloud(kind, t0, pos, size, n, life, seed, o)
	o = o or {} local r, l = Random.new(seed), {}
	for i = 1, n do local a, h = r:NextNumber(0, 6.28), r:NextNumber(o.low or -0.5, 1) table.insert(l, { q = puff(kind, seed + i), d = V(math.cos(a) * r:NextNumber(0.35, 1), h * (o.flat or 1), math.sin(a) * r:NextNumber(0.35, 1)), s = r:NextNumber(0.7, 1.2), a = a, b = r:NextNumber(-1, 1), w = r:NextNumber(0, o.spread or 0) }) end
	table.insert(fxs, function(now)
		local gone = S.nm == "blade" and t0 < K.blade_ - 0.02 or S.nm == "stab" and t0 < K.stab - 0.4 or o.only and not o.only[S.nm]
		for _, x in l do local e = gone and 2 or (now - t0 - x.w) / life
			if e < 0 or e >= 1 then x.q:set(nil, 0) else
				local s = size * 0.62 * x.s * out3(math.min(1, e * (o.fast or 5))) * (1 - 0.82 * ease(clamp((e - (o.hold or 0.35)) / (1 - (o.hold or 0.35)))))
				x.q:set(C(HOME * pos + HOME:VectorToWorldSpace(x.d) * size * (0.35 + 0.95 * out3(e)) + UP * size * (o.rise or 0.5) * e) * A(x.a + e * x.b, x.a * 2, e * x.b * 1.6), s, ease(clamp((e - 0.62) / 0.38)) * 0.9) end end
	end)
end
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local function emitter(pos, tex, size, life, speed, c0, c1, tr, light, acc, box) local p = Instance.new("Part") p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = true, false, false, 1, box or V(1.5, 1.5, 1.5) p.CFrame = HOME * C(pos) p.Parent = stage
	local e = Instance.new("ParticleEmitter") e.Enabled, e.Texture, e.LightEmission, e.LightInfluence = false, tex, light, 1 - light e.Size, e.Lifetime, e.Rate, e.Speed, e.Drag, e.Acceleration = size, life, 0, speed, 3, acc e.Color, e.Transparency, e.SpreadAngle, e.Rotation, e.RotSpeed = ColorSequence.new(c0, c1), tr, Vector2.new(180, 180), NumberRange.new(0, 360), NumberRange.new(-50, 50) e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume e.ZOffset = 0.6 e.Parent = p return e, p end
local FLAME, SMOKE, STAR = "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local ems = {}
local function burst(e, t0, n) table.insert(ems, e) table.insert(fxs, function(now) if now >= t0 and now < t0 + 0.4 then if e:GetAttribute("done") ~= true then e:SetAttribute("done", true) e:Emit(n) end elseif now < t0 and e:GetAttribute("done") then e:SetAttribute("done", false) e:Clear() end end) end
local function during(e, t0, t1, rate) table.insert(ems, e) table.insert(fxs, function(now) local on = now >= t0 and now < t1 if e.Enabled ~= on then e.Rate = rate e.Enabled = on if not on then e:Clear() end end end) end
local WH, WH2 = Color3.fromRGB(226, 212, 206), Color3.fromRGB(180, 164, 172)
for i, q in D.bursts do local p, s = V(q[2], q[3], q[4]), q[5] if q[1] > K.blade_ and q[1] < K.stab - 0.45 then p += V(1.3, 0.2, q[4] > 0 and 0.9 or -0.9) end local slow = q[6] < 0.9 local life = slow and 1.5 or 0.95 if math.abs(q[1] - K.poof) < 0.02 then life = 0.55 end
	cloud("Smoke", q[1] - 0.012, p, s * 1.15, 9, life, i * 7, { flat = 0.8 })
	burst(emitter(p, SMOKE, NS({ NK(0, s * 0.9), NK(0.4, s * 2.1), NK(1, s * 2.9) }), NumberRange.new(0.4, 0.8), NumberRange.new(2, 11), WH, WH2, NS({ NK(0, 0.45), NK(0.5, 0.72), NK(1, 1) }), 0.05, V(0, 2, 0)), q[1] - 0.01, 11)
	local pp = sheet:Clone() pp.Size = S.sheet0 * PW * 0.9 pp.CFrame = AWAY pp.Parent = stage local r = Random.new(i) local dx, dz = r:NextNumber(-1.6, 1.6), r:NextNumber(-1.6, 1.6)      -- the paper it leaves
	table.insert(fxs, function(now) local e = now - q[1] - 0.06 if q[1] > K.draw or e < 0 or e > 1.5 or not (now < K.draw) or S.nm == "blade" and q[1] < K.blade_ - 0.02 then pp.CFrame = AWAY else local y = math.max(0.1, p.Y + 1.2 * e - 3.4 * e * e) pp.CFrame = HOME * C(p.X + dx * out2(e), y, p.Z + dz * out2(e)) * A(rad(40 + 50 * math.min(1, e * 1.2)), rad(i * 70 + e * 160), rad(24 * math.sin(e * 8))) end end)
end
for i, q in D.dust do local k = i S.dust = Color3.fromRGB(226, 196, 158) S.smoke(q[1], HOME * V(q[2], q[3], q[4]), q[5] * 0.7, q[6], q[7] < 0.5 and 1.4 or 0.62, k + 3) end S.dust = nil
-- the bank of smoke he stands in; it falls when the papers show
do local r = Random.new(4) local t0, t1 = 5.2, K.papers
	for i = 1, 26 do local a, d = r:NextNumber(0, 6.28), r:NextNumber(3.4, 11) local x, z = d * math.cos(a), d * math.sin(a) if x < -3.2 then x = -x end local q, s, b = puff("Smoke", i), r:NextNumber(1.3, 2.7), r:NextNumber(-1, 1) local y = r:NextNumber(0.1, 1.8)
		table.insert(fxs, function(now) local nm = S.nm if nm ~= "alone" and nm ~= "papers" then q:set(nil, 0) return end local u = ease((now - t1 - 0.05 - d * 0.03) / 0.75) q:set(HOME * C(x * (1 + 0.5 * u) + 0.25 * math.sin(now * 0.9 + a), y - 1.4 * u, z * (1 + 0.5 * u)) * A(a + now * 0.12 * b, a * 2, now * 0.1), s * (1 - 0.75 * u), 0.9 * ease((u - 0.3) / 0.7)) end)
	end
	local e = emitter(V(3, 1.2, 0), SMOKE, NS({ NK(0, 3), NK(1, 6.5) }), NumberRange.new(1.2, 2), NumberRange.new(0.5, 2), WH, WH2, NS({ NK(0, 1), NK(0.3, 0.72), NK(1, 1) }), 0.05, V(0, 0.4, 0), V(14, 1.5, 16)) during(e, 5.86, K.papers + 0.35, 26)
end
-- the street goes up
local B_ = { { 0, 9, 0, 6.8 }, { 0.05, 12, 7.5, 5.8 }, { 0.09, 12, -7.8, 6.0 }, { 0.16, 18, 2, 9.5 }, { 0.22, 6.5, -6.6, 3.8 }, { 0.26, 6.8, 6.8, 3.6 }, { 0.62, 11, -3, 6.0 }, { 0.85, 13, 5, 6.4 }, { 1.2, 10, 1, 5.6 }, { 1.55, 13, -5, 6.2 } }
for i, q in B_ do local p, s = V(q[2], 1.4, q[3]), q[4]
	cloud("Fire", K.boom + q[1], p, s, 9, 1.05, i * 11, { low = 0, rise = 0.55, fast = 6, hold = 0.3 }) cloud("Dark", K.boom + q[1] + 0.10, p + V(1.2, s * 0.35, 0), s * 1.12, 10, 2.6, i * 13, { low = 0, rise = 1.0, fast = 3.4, hold = 0.5 })
	burst(emitter(p + V(0, 1, 0), FLAME, NS({ NK(0, s * 0.5), NK(0.4, s * 0.95), NK(1, s * 0.4) }), NumberRange.new(0.35, 0.8), NumberRange.new(8, 30), Color3.fromRGB(255, 224, 140), Color3.fromRGB(255, 88, 20), NS({ NK(0, 0.1), NK(0.6, 0.35), NK(1, 1) }), 0.9, V(0, 10, 0), V(s, 1, s)), K.boom + q[1], 26)
	burst(emitter(p + V(0, 2, 0), SMOKE, NS({ NK(0, s * 0.6), NK(0.5, s * 1.3), NK(1, s * 1.8) }), NumberRange.new(1.2, 2.4), NumberRange.new(5, 20), Color3.fromRGB(104, 70, 58), Color3.fromRGB(70, 60, 66), NS({ NK(0, 0.45), NK(0.4, 0.5), NK(1, 1) }), 0.1, V(0, 7, 0), V(s, 1, s)), K.boom + q[1] + 0.12, 20)
end
-- the fire that stays behind him, and in the street for the rest of the fight
local walls = { { 9, 0, 4.6 }, { 8, 6.4, 3.2 }, { 8, -6.6, 3.4 }, { 15, 3, 6 }, { 15, -5, 5.4 } }
for i, q in walls do for j = 1, 8 do local r = Random.new(i * 31 + j) local d, s, a, w = V(r:NextNumber(-0.8, 0.8), r:NextNumber(0, 0.75), r:NextNumber(-0.9, 0.9)) * q[3], q[3] * r:NextNumber(0.28, 0.46), r:NextNumber(0, 6), r:NextNumber(0.7, 1.3) local p = puff(j <= 4 and "Fire" or "Dark", i + j) if j > 4 then d += V(1, q[3] * 0.75, 0) s *= 1.3 end
	table.insert(fxs, function(now) local late = S.nm == "boom" and now > K.boom + 0.7 if S.nm ~= "back" and not late then p:set(nil, 0) return end local u = (now * w + a) % 1 p:set(HOME * C(q[1] + d.X, 0.4 + d.Y + u * q[3] * 0.5, q[2] + d.Z) * A(a + now * w, a * 2, now * 0.7), s * (math.sin(math.pi * u) ^ 0.5), 0) end) end
	local e = emitter(V(q[1] - 0.5, 1.2, q[2]), FLAME, NS({ NK(0, q[3] * 0.5), NK(0.5, q[3] * 0.62), NK(1, q[3] * 0.2) }), NumberRange.new(0.4, 0.8), NumberRange.new(3, 9), Color3.fromRGB(255, 214, 120), Color3.fromRGB(255, 84, 20), NS({ NK(0, 0.5), NK(0.3, 0.2), NK(1, 1) }), 0.9, V(0, 9, 0), V(q[3] * 0.8, 0.5, q[3] * 1.4)) during(e, K.boom + 0.8, K.rush, 34) end
local ember = emitter(V(-1, 5, 0), STAR, NS({ NK(0, 0.22), NK(1, 0) }), NumberRange.new(0.8, 1.8), NumberRange.new(2, 7), Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 104, 26), NS(0), 1, V(-3, 3, 0), V(16, 10, 16)) ember.Drag = 0.6 during(ember, K.boom + 0.05, K.stop, 46)
-- rays of a blow, and a light
local function rays(t0, pos, size, n, col, seed, life, flat) local r, l = Random.new(seed), {}
	for i = 1, n do local d = V(r:NextNumber(-1, 1) * (flat or 1), r:NextNumber(-1, 1), r:NextNumber(-0.6, 0.6)) if d.Magnitude < 0.1 then d = UP end local p = Instance.new("Part") p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow, p.Material, p.Color, p.Size = true, false, false, false, Enum.Material.Neon, col, V(0.05, 0.05, 1) p.CFrame = AWAY p.Parent = stage table.insert(l, { p = p, d = d.Unit, k = r:NextNumber(0.5, 1.4) }) end
	local lp = Instance.new("Part") lp.Anchored, lp.CanCollide, lp.CanQuery, lp.Transparency, lp.Size = true, false, false, 1, V(0.2, 0.2, 0.2) lp.CFrame = HOME * C(pos + V(0, 0, 1.4)) lp.Parent = stage local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = Color3.fromRGB(255, 226, 170), 20, 0, false li.Parent = lp
	table.insert(fxs, function(now) local e = (now - t0) / life li.Brightness = e >= 0 and e < 1 and 2.4 * (1 - e) ^ 2 or 0
		for _, q in l do if e < 0 or e >= 1 then q.p.CFrame = AWAY else local a, b = size * q.k * (0.25 + 1.9 * out3(e)), size * q.k * 0.9 * (1 - e) ^ 1.3 local c = HOME * (pos + q.d * a) q.p.Size = V(0.07 * (1 - e) + 0.015, 0.07 * (1 - e) + 0.015, math.max(0.02, b)) q.p.CFrame = CFrame.lookAt(c, c + HOME:VectorToWorldSpace(q.d)) end end end) end
local HOT, HOT2 = Color3.fromRGB(255, 246, 200), Color3.fromRGB(255, 150, 50)
for i, q in D.sparks do local p = V(q[2], q[3], q[4] + 0.2) rays(q[1], p, i == 1 and 0.9 or 0.8, 22, Color3.fromRGB(255, 226, 160), 3 + i, 0.40)
	burst(emitter(p, STAR, NS({ NK(0, 0.34), NK(1, 0) }), NumberRange.new(0.25, 0.7), NumberRange.new(12, 34), HOT, HOT2, NS(0), 1, V(0, -34, 0), V(0.2, 0.2, 0.2)), q[1], 34) end
-- steel against steel: the sparks keep running while they push
do local q = D.sparks[1] local e, h = emitter(V(q[2], q[3], q[4] + 0.25), STAR, NS({ NK(0, 0.22), NK(0.6, 0.14), NK(1, 0) }), NumberRange.new(0.22, 0.6), NumberRange.new(9, 26), HOT, HOT2, NS(0), 1, V(0, -30, 0), V(0.15, 0.15, 0.15)) e.SpreadAngle = Vector2.new(70, 70) during(e, K.lock + 0.02, K.brk, 120)
	local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = Color3.fromRGB(255, 208, 130), 12, 0, false li.Parent = h table.insert(fxs, function(now) li.Brightness = now > K.lock and now < K.brk and 1.1 + 0.7 * math.sin(now * 91) * math.sin(now * 47) or 0 end) end
rays(K.hit, V(D.hx + 0.35, 3.5, 0.5), 2.8, 60, Color3.fromRGB(214, 238, 255), 5, 0.70, 0.55)
burst(emitter(V(D.hx + 0.1, 3.5, 0.2), SMOKE, NS({ NK(0, 1.2), NK(1, 4.2) }), NumberRange.new(0.3, 0.7), NumberRange.new(10, 26), Color3.fromRGB(150, 206, 255), Color3.fromRGB(196, 196, 214), NS({ NK(0, 0.5), NK(1, 1) }), 0.4, V(0, 1, 0), V(0.4, 0.4, 0.4)), K.hit, 30)
cloud("Blue", K.hit - 0.01, V(D.hx + 0.2, 3.4, 0.4), 0.9, 7, 0.42, 41, { fast = 7, hold = 0.2, rise = 0.1 })
-- ---------------------------------------------------------------- the log: whole while it holds his blade, then in two behind him
table.insert(fxs, function(now)
	local e = now - K.free if S.nm ~= "cut" then logA.set(nil) logB.set(nil) return end e = math.max(0, e) local f = ease(math.min(1, e / 0.42)) local dx = D.logx + 1.0
	logA.set(HOME * C(dx, 0, 0.1 + 0.4 * f) * A(rad(82 * f * f), 0, 0) * C(0, 1.95, 0)) logB.set(HOME * C(dx, 0, -0.1 - 0.4 * f) * A(rad(-82 * f * f), 0, 0) * C(0, 1.95, 0)) end)
-- ---------------------------------------------------------------- chakra: it comes up around him, lifts the dust and the stones
do local AX = D.mx local BL = Color3.fromRGB(90, 176, 255)
	local function shell(name, tr) local e = tpl[name] local p = e[2]:Clone() p.CastShadow = false p.DoubleSided = false p.Transparency = tr p.CFrame = AWAY p.Parent = stage return { p = p, h = e[1].h * 2, c = e[1].c } end
	local sh = { { shell("X_AuraA", 0.30), 3.1, 1.0 }, { shell("X_AuraB", 0.90), -4.3, 1.0 }, { shell("X_AuraA", 0.62), -2.2, 1.30 } }
	local big = Instance.new("Part") big.Anchored, big.CanCollide, big.CanQuery, big.Transparency, big.Size = true, false, false, 1, V(1, 1, 1) big.CFrame = HOME * C(AX - 2.4, 3.2, 0.6) big.Parent = stage local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = BL, 30, 0, false li.Parent = big
	local e1 = emitter(V(AX + 1.6, 0.7, 0), FLAME, NS({ NK(0, 1.5), NK(0.4, 2.2), NK(1, 0.3) }), NumberRange.new(0.45, 0.9), NumberRange.new(3, 9), Color3.fromRGB(190, 232, 255), Color3.fromRGB(30, 96, 255), NS({ NK(0, 0.8), NK(0.3, 0.72), NK(1, 1) }), 1, V(0, 15, 0), V(2.4, 0.6, 4.6)) local e2 = emitter(V(AX, 1.4, 0), STAR, NS({ NK(0, 0.26), NK(1, 0) }), NumberRange.new(0.6, 1.3), NumberRange.new(2, 7), Color3.fromRGB(220, 244, 255), Color3.fromRGB(80, 160, 255), NS(0), 1, V(0, 13, 0), V(6, 1.5, 6))
	during(e1, K.aura, K.breath + 0.22, 46) during(e2, K.aura, K.breath + 0.22, 60)
	table.insert(fxs, function(now) local nm = S.nm local on = now >= K.aura and (nm == "chakra" or nm == "seals" or nm == "breath" and now < K.fire0) local e = now - K.aura
		local k = on and (0.25 + 1.05 * out3(math.min(1, e / 0.16)) - 0.30 * ease((e - 0.12) / 0.3)) * (nm == "breath" and 1 - ease((now - K.breath) / (K.fire0 - K.breath)) or 1) or 0 li.Brightness = on and 1.25 * k * (0.85 + 0.15 * math.sin(now * 33)) or 0
		for i, q in sh do if not on or k < 0.05 then q[1].p.CFrame = AWAY else local w = 1 + 0.07 * math.sin(now * 19 + i * 2) local y = (1 + 0.10 * math.sin(now * 23 + i)) * (nm == "seals" and 1.15 or 1) local s = V(q[3] * k * w, q[3] * math.min(k, 1.15) * y, q[3] * k * w) q[1].p.Size = q[1].h * s q[1].p.CFrame = HOME * C(AX, 0.05, 0) * A(0, now * q[2] + i, 0) * C(q[1].c * s) end end end)
	-- a ring of dust pushed away, and stones that rise
	local rg = Random.new(9) for i = 1, 16 do local a = i / 16 * 6.283 local q = puff("Smoke", i) local b = rg:NextNumber(0.8, 1.3) table.insert(fxs, function(now) local e = (now - K.aura) / 0.62 if S.nm ~= "chakra" or e < 0 or e >= 1 then q:set(nil, 0) return end local d = 1.6 + 6.2 * out3(e) q:set(HOME * C(AX + d * math.cos(a), 0.35, d * math.sin(a)) * A(a + e * 2, i, e), b * (0.35 + 0.75 * out2(e)) * (1 - 0.7 * ease((e - 0.4) / 0.6)), 0.35 + 0.6 * ease((e - 0.5) / 0.5)) end) end
	for i = 1, 26 do local e_ = tpl["X_Peb" .. (i % 2)] local p = e_[2]:Clone() p.CastShadow = false p.CFrame = AWAY p.Parent = stage local a, d, s, w, dl = rg:NextNumber(0, 6.283), rg:NextNumber(1.7, 5.4), rg:NextNumber(0.10, 0.30), rg:NextNumber(-4, 4), rg:NextNumber(0, 0.45) if math.cos(a) * d < -3.6 then d = 3 end p.Size = e_[1].h * 2 * s
		table.insert(fxs, function(now) local e = now - K.aura - dl if S.nm ~= "chakra" or e < 0 then p.CFrame = AWAY return end local y = 0.12 + 1.1 * out2(math.min(1, e / 0.5)) + 1.7 * e + 0.12 * math.sin(e * 9 + i) p.CFrame = HOME * C(AX + d * math.cos(a + e * 0.4), y, d * math.sin(a + e * 0.4)) * A(e * w, i, e * w * 0.7) end) end
	-- the chakra he keeps in his fist
	local fl, h = {}, nil for i = 1, 7 do fl[i] = { q = puff("Blue", i % 2), a = i * 2.1, s = rg:NextNumber(0.46, 0.66) } end local ef, hf = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 0.9), NK(0.4, 1.3), NK(1, 0.2) }), NumberRange.new(0.16, 0.36), NumberRange.new(1, 5), Color3.fromRGB(210, 240, 255), Color3.fromRGB(40, 110, 255), NS({ NK(0, 0.3), NK(1, 1) }), 1, V(0, 6, 0), V(0.5, 0.5, 0.5)) during(ef, K.slip, K.hit + 0.2, 90) local lf = Instance.new("PointLight") lf.Color, lf.Range, lf.Brightness, lf.Shadows = BL, 14, 0, false lf.Parent = hf
	S.fist = function(now) local on = S.nm == "slip" or S.nm == "hit" and now < K.hit + 0.22 lf.Brightness = on and 1.2 or 0 if not on then for _, x in fl do x.q:set(nil, 0) end return end local c = S.at(me, "LeftHand") * C(0, -0.2, 0) hf.CFrame = c
		for i, x in fl do local o = V(math.cos(x.a + now * 9), math.sin(x.a * 1.7 + now * 13), math.sin(x.a + now * 7)) * 0.30 x.q:set(CFrame.new(c.Position + o) * A(now * 9 + i, i, now * 5), x.s * (0.85 + 0.25 * math.sin(now * 40 + i * 2)), 0.12) end end
end
-- the smoke of the fire he cut: he charges out of it
cloud("Smoke", K.slip - 0.30, V(D.hx - 7.5, 2.6, 0), 3.6, 12, 1.0, 51, { flat = 0.8, only = { slip = true } })
burst(emitter(V(D.hx - 6.5, 2.6, 0), SMOKE, NS({ NK(0, 2.4), NK(1, 6.5) }), NumberRange.new(0.5, 1.0), NumberRange.new(3, 12), Color3.fromRGB(236, 206, 190), Color3.fromRGB(170, 140, 140), NS({ NK(0, 0.4), NK(1, 1) }), 0.15, V(3, 3, 0), V(3, 3, 3)), K.slip - 0.02, 26)
-- the ball of fire
do local balls = {} for i = 1, 12 do local r = Random.new(i * 5) balls[i] = { q = puff("Fire", i), d = V(r:NextNumber(-1, 0.6), r:NextNumber(-0.7, 0.7), r:NextNumber(-0.7, 0.7)), s = r:NextNumber(0.55, 0.85), w = r:NextNumber(-5, 5), up = i % 2 == 0 and 1 or -1 } end
	local e1, h1 = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 1.6), NK(0.4, 2.6), NK(1, 0.6) }), NumberRange.new(0.18, 0.42), NumberRange.new(1, 6), Color3.fromRGB(255, 226, 140), Color3.fromRGB(255, 90, 20), NS({ NK(0, 0.25), NK(1, 1) }), 0.95, V(0, 5, 0), V(1.6, 1.6, 1.6)) local e2, h2 = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 1.6), NK(0.4, 2.4), NK(1, 0.6) }), NumberRange.new(0.18, 0.42), NumberRange.new(1, 6), Color3.fromRGB(255, 226, 140), Color3.fromRGB(255, 90, 20), NS({ NK(0, 0.25), NK(1, 1) }), 0.95, V(0, 5, 0), V(1.6, 1.6, 1.6))
	table.insert(ems, e1) table.insert(ems, e2) local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = Color3.fromRGB(255, 140, 50), 26, 0, false li.Parent = h1 local B = D.ball
	table.insert(fxs, function(now)
		local q for i, x in B do if now >= x[1] then q = x end end if q and now > q[1] + 0.05 then q = nil end local on = q ~= nil if e1.Enabled ~= on then e1.Enabled, e2.Enabled, e1.Rate, e2.Rate = on, on, 90, 90 if not on then e1:Clear() e2:Clear() end end li.Brightness = q and 2.0 or 0
		if not q then for _, x in balls do x.q:set(nil, 0) end return end
		local i = table.find(B, q) local z = B[i + 1] or q local u = clamp((now - q[1]) * D.fps) local c, s, h = V(lerp(q[2], z[2], u), lerp(q[3], z[3], u), lerp(q[4], z[4], u)), lerp(q[5], z[5], u), lerp(q[6], z[6], u)
		for k, x in balls do local cut = h > 0.05 local o = c + (cut and V(-0.5 * h * (k % 3) * 0.3, 0, x.up * h) or V(0, 0, 0)) + x.d * s * (cut and V(0.9, 0.8, 0.42) or V(0.62, 0.62, 0.62)) x.q:set(HOME * C(o) * A(now * x.w, k, now * x.w * 0.7), s * x.s * (cut and 0.72 or 1), 0) end
		h1.CFrame = HOME * C(c + V(0, 0, h)) h2.CFrame = HOME * C(c - V(0, 0, h)) S.ballAt = c S.ballS = s
	end) end
do local jet = {} for i = 1, 11 do local r = Random.new(70 + i) jet[i] = { q = puff("Fire", i), u = i / 11, a = r:NextNumber(0, 6.28), w = r:NextNumber(-6, 6), s = r:NextNumber(0.8, 1.2) } end
	local ej, hj = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 0.7), NK(0.5, 2.2), NK(1, 0.8) }), NumberRange.new(0.14, 0.30), NumberRange.new(20, 34), Color3.fromRGB(255, 236, 160), Color3.fromRGB(255, 96, 20), NS({ NK(0, 0.15), NK(1, 1) }), 1, V(0, 4, 0), V(0.3, 0.3, 0.3)) ej.SpreadAngle = Vector2.new(9, 9) ej.EmissionDirection = Enum.NormalId.Front during(ej, K.fire0, K.off, 150)
	S.jet = function(now) local on = S.nm == "breath" and now >= K.fire0 and now < K.off + 0.10 if not on or not S.ballAt then for _, x in jet do x.q:set(nil, 0) end return end
		local m = (S.at(me, "Head") * C(0, -0.32, -0.95)).Position local b = (HOME * C(S.ballAt)).Position hj.CFrame = CFrame.lookAt(m, b) local fade = 1 - ease((now - K.off + 0.10) / 0.2) local far = ease((now - K.off + 0.10) / 0.2)
		for _, x in jet do local u = far + (1 - far) * ((x.u + now * 3.4) % 1) local p = m:Lerp(b, u) x.q:set(CFrame.new(p + V(0, 0.18 * u * math.sin(now * 30 + x.a), 0.18 * u * math.cos(now * 27 + x.a))) * A(x.a + now * x.w, x.a, now * x.w), x.s * (0.16 + 0.62 * u) * fade * math.min(1, (S.ballS or 1) * 0.9), 0) end end
end
-- the two halves go up behind him
for i, z in { -5.2, 5.2 } do cloud("Fire", K.cut + 0.40, V(-10.5, 1.6, z), 5.0, 9, 1.0, 120 + i * 11, { low = 0, rise = 0.5, fast = 6, hold = 0.3, only = { cut = true } }) cloud("Dark", K.cut + 0.50, V(-11.5, 4, z), 5.4, 8, 1.8, 140 + i * 9, { low = 0, rise = 0.8, fast = 4, hold = 0.5, only = { cut = true } })
	burst(emitter(V(-10, 2.4, z), FLAME, NS({ NK(0, 2.4), NK(0.4, 4.8), NK(1, 1.8) }), NumberRange.new(0.3, 0.7), NumberRange.new(8, 24), Color3.fromRGB(255, 224, 140), Color3.fromRGB(255, 88, 20), NS({ NK(0, 0.1), NK(0.6, 0.35), NK(1, 1) }), 0.9, V(0, 10, 0), V(3, 1, 3)), K.cut + 0.40, 26) end
do local sl = Instance.new("Part") sl.Anchored, sl.CanCollide, sl.CanQuery, sl.CastShadow, sl.Material, sl.Color = true, false, false, false, Enum.Material.Neon, Color3.fromRGB(255, 250, 236) sl.CFrame = AWAY sl.Parent = stage table.insert(fxs, function(now) local e = (now - K.cut) / 0.20 if e < 0 or e >= 1 then sl.CFrame = AWAY return end sl.Size = V(0.05, 11 * (0.5 + 0.5 * out3(e * 3)), 0.34 * (1 - e) ^ 1.5) sl.CFrame = HOME * C(4.4, 4.7, 0) * A(rad(4), 0, 0) end) end
-- the two who come next, out of a puff
for i, a in next2 do local q = D.wait[i] cloud("Smoke", K.wait - 0.02, V(q[2] + 0.8, 2.6, q[3] * 0.84), 2.2, 9, 0.75, 90 + i * 9, { flat = 0.9 }) end
-- the lamps of the street and a soft light on the side of the lens
for _, x in workspace:GetChildren() do if x.Name == "NDFill" then x:Destroy() end end
local fills = {} for i = 1, 2 do local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = "NDFill", true, false, false, 1, V(1, 1, 1) p.Parent = workspace local l = Instance.new("PointLight") l.Range, l.Brightness, l.Color, l.Shadows = 46, 0, Color3.fromRGB(255, 222, 196), false l.Parent = p fills[i] = { p = p, l = l } end
local fl = Instance.new("Part") fl.Anchored, fl.CanCollide, fl.CanQuery, fl.Transparency, fl.Size = true, false, false, 1, V(1, 1, 1) fl.CFrame = HOME * C(7, 7, 0) fl.Parent = stage local blaze = Instance.new("PointLight") blaze.Color, blaze.Range, blaze.Brightness, blaze.Shadows = Color3.fromRGB(255, 134, 52), 60, 0, false blaze.Parent = fl
-- ---------------------------------------------------------------- one frame of film
local function pose_(who, oa, ob, u) who.root.CFrame = HOME * frameAt(oa):Lerp(frameAt(ob), u)
	for j = 2, 15 do local name = D.joints[j] local m = who.j[name] if m then local o = 12 + 8 * (j - 1) m.C0 = who.rest[name] * CFrame.new(0, 0, 0, turn(oa + o)):Lerp(CFrame.new(0, 0, 0, turn(ob + o)), u) end end who.j.Root.C0 = who.rest.Root end
local function act(t)
	local x = math.clamp(t * D.fps, 0, D.n - 1.001) local i = math.floor(x) local u = x - i if cuts[i + 1] then u = 0 end
	local a, b = i * D.stride, (i + 1) * D.stride local nm, sh = inShot(i / D.fps + 1e-4) if S.nm ~= nm then S.nm = nm for _, x in S.trails or {} do x:Clear() end end
	if sh[4] then pose_(me, a + LENS, b + LENS, u) else me.root.CFrame = AWAY end
	if sh[5] then pose_(foe, a + LENS + BODY, b + LENS + BODY, u) else foe.root.CFrame = AWAY end
	S.ballAt = nil for k, o in { blade, knife } do local q = LENS + 2 * BODY + (k - 1) * 20 if f32(raw, a + q) < 1e5 and (k == 2 or sh[5]) then o.set(HOME * frameAt(a + q):Lerp(frameAt(f32(raw, b + q) < 1e5 and b + q or a + q), u)) else o.set(nil) end end
	do local q = LENS + 2 * BODY + 60 if f32(raw, a + q) < 1e5 then log.set(HOME * frameAt(a + q):Lerp(frameAt(f32(raw, b + q) < 1e5 and b + q or a + q), u)) else log.set(nil) end end
	do local q = LENS + 2 * BODY + 40 if f32(raw, a + q) < 1e5 then lastp.CFrame = HOME * frameAt(a + q):Lerp(frameAt(f32(raw, b + q) < 1e5 and b + q or a + q), u) else lastp.CFrame = AWAY end end
	local busy = {}
	for _, q in D.clones do if i >= q[2] and i <= q[3] then local c = crowd[q[1]] local o = q[4] + (i - q[2]) * BODY local w = i < q[3] and u or 0 pose_(c, o, i < q[3] and o + BODY or o, w) busy[q[1]] = true end end
	for k, c in crowd do if not busy[k] and c.out ~= true then c.root.CFrame = AWAY c.out = true elseif busy[k] then c.out = false end end
	local pap = nm == "papers" or nm == "alone"
	for _, q in papers do local on = nm == "papers" local want = on and q.cf or AWAY if q.at ~= want then q.at = want q.p.CFrame = want end
		if on then local e = t - q.lit local lit = e > 0 q.h.CFrame = lit and q.cf * C(0, 0, -0.16) or AWAY if lit then local f = 0.5 + 0.5 * math.sin(t * 27 + q.lit * 90) q.h.Transparency = lerp(0.40, 0.58, f) + 0.35 * (1 - clamp(e / 0.12)) q.h.Color = Color3.fromRGB(255, 84 + 40 * f, 16) end if q.on ~= lit then q.on = lit q.p.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic end if lit then local f = 0.75 + 0.25 * math.sin(t * 31 + q.lit * 90) q.p.Color = Color3.fromRGB(255, 104 + 60 * f, 22 + 40 * f) else q.p.Color = Color3.new(1, 1, 1) end elseif q.on then q.on = false q.h.CFrame = AWAY q.p.Material = Enum.Material.SmoothPlastic q.p.Color = Color3.new(1, 1, 1) end end
	for _, g in glow do g.l.Brightness = nm == "papers" and t > K.lit + 0.045 * g.d and 0.42 * (0.85 + 0.15 * math.sin(t * 23 + g.d)) or 0 end
	if nm == "papers" then onme.CFrame = S.at(foe, "UpperTorso") * C(0.1, -0.05, 0.72) * A(0, 0, rad(14)) else onme.CFrame = AWAY end
	S.ev = nm == "papers" and -0.95 * ease((t - K.lit) / 0.35) or nm == "sign" and -0.1 or nm == "chakra" and -0.55 * ease((t - K.aura) / 0.12) or nm == "seals" and -0.45 or nm == "breath" and t < K.fire0 and -0.3 or 0
	S.face(me, nm == "lock" and t > K.lock + 0.35 and "Yell" or nm == "clang" and t > K.thr and "Wide" or "Angry") S.face(foe, (t > K.papers - 0.42 and t < K.sign - 0.5 or nm == "log" and t > K.log_ + 0.10 or t > K.hit and t < K.end_) and "Shock" or "Calm")
	for _, w in next2 do w.root.CFrame = t >= K.wait and w.home or AWAY end
	local L, M = a, b S.lens = HOME * frameAt(L):Lerp(frameAt(M), u) S.fov = lerp(f32(raw, L + 20), f32(raw, M + 20), u)
	-- the lens shakes at the heavy moments
	local q = 0 for _, z in { { K.boom, 0.9, 5 }, { K.land, 0.30, 9 }, { K.stab, 0.10, 9 }, { K.lock, 0.26, 8 }, { K.ca, 0.14, 10 }, { K.cb, 0.14, 10 }, { K.thr, 0.18, 9 }, { K.down, 0.22, 9 }, { K.aura, 0.42, 5 }, { K.fire0, 0.24, 7 }, { K.cut, 0.30, 7 }, { K.hit, 0.45, 5 }, { K.fall, 0.35, 9 } } do local e = t - z[1] if e > 0 and e < 1 then q += z[2] * math.exp(-e * z[3]) end end
	if nm == "lock" and t > K.lock then q += 0.035 elseif nm == "chakra" and t > K.aura then q += 0.03 end if q > 0.004 then S.lens *= C(q * 0.5 * math.sin(t * 83), q * 0.5 * math.sin(t * 97 + 1), 0) * A(rad(q * 1.1 * math.sin(t * 71)), 0, rad(q * 1.4 * math.sin(t * 61))) end
	local cf = S.lens fills[1].p.CFrame = cf * C(-7, 5, 2) fills[2].p.CFrame = cf * C(6, 1, -2) local fk_ = LK.fill or 0.38 fills[1].l.Brightness, fills[2].l.Brightness = fk_, fk_ * 0.6
	blaze.Brightness = t >= K.boom and t < K.back and 3.6 * (0.45 + 0.55 * math.exp(-(t - K.boom) * 1.3)) * (0.9 + 0.1 * math.sin(t * 27)) or t >= K.back and t < K.rush and 3.0 * (0.9 + 0.1 * math.sin(t * 27)) or 0
	local k = slowk() for _, e in ems do e.TimeScale = k end
	for _, x in S.trails do x.Lifetime = 0.11 / k local on = nm == "brawl" and t > 2.4 or nm == "blade" or nm == "lock" and t < K.lock + 0.02 or nm == "clang" and t < K.thr + 0.02 or nm == "cut" and t > K.cut - 0.14 and t < K.cut + 0.2 or nm == "slip" and t > K.sl - 0.16 if x.Enabled ~= on then x.Enabled = on end end
	for _, f in fxs do f(t) end S.fist(t) S.jet(t)
end
shot(0, D.len, "fight", act, function() return S.lens, S.fov end)
S.clean()
pcall(function() RS:UnbindFromRenderStep("NDExpo") end) _G.Look = _G.Look or {} pcall(function() RS:UnbindFromRenderStep("NDTune") end)
RS:BindToRenderStep("NDExpo", Enum.RenderPriority.Last.Value + 90, function() for k, v in _G.Look do pcall(function() Lighting[k] = k == "ExposureCompensation" and v + (S.ev or 0) or v end) end end)
return S.go(D.len)
