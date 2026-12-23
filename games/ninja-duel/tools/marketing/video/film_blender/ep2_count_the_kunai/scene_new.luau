--@@
do for k, pants in { false, true } do for _, x in foe.m:GetDescendants() do if x:IsA("SurfaceAppearance") and x.Parent:FindFirstChildOfClass("WrapLayer") and (x.Parent.Parent.Name == "SeriesPants") == pants then x.Color = S.DYE.sand[k] end end end end
-- ---------------------------------------------------------------- the blue hour
local dome = tpl.X_Dome[2]:Clone() dome.Size = tpl.X_Dome[1].h * 2 * 1000 dome.CFrame = HOME * C(tpl.X_Dome[1].c * 1000) dome.CastShadow = false dome.DoubleSided = true dome.Color = LK.dome or Color3.new(1, 1, 1) dome.Parent = stage
local stars = tpl.X_Stars[2]:Clone() stars.Size = tpl.X_Stars[1].h * 2 * 1000 stars.CFrame = HOME * C(tpl.X_Stars[1].c * 1000) stars.CastShadow = false stars.DoubleSided = true stars.Color = Color3.fromRGB(214, 214, 230) stars.Parent = stage
local moon = tpl.X_Moon[2]:Clone() moon.CastShadow = false moon.DoubleSided = true moon.Color = LK.moon or Color3.fromRGB(204, 200, 190) moon.Size = tpl.X_Moon[1].h * 2 * 118 moon.Parent = stage
local function moonAt(d) local p = HOME * (d.Unit * 900) moon.CFrame = CFrame.lookAt(p, HOME.Position) * A(0, math.pi, 0) end
--@@
local function sheetPart() local p = sheet:Clone() p.CFrame = AWAY p.Parent = stage return p end
--@@
local HOT, HOT2, SANDC, SANDD = Color3.fromRGB(255, 246, 200), Color3.fromRGB(255, 150, 50), Color3.fromRGB(240, 208, 146), Color3.fromRGB(200, 152, 92)
-- ---------------------------------------------------------------- the things: one model for the sand (a single line of ink around it), one for the steel, one for the stones
local function inked(name) local m = Instance.new("Model") m.Name = name m.Parent = stage local h = Instance.new("Highlight") h.FillTransparency, h.OutlineColor, h.OutlineTransparency, h.DepthMode = 1, Color3.fromRGB(16, 12, 22), 0.05, Enum.HighlightDepthMode.Occluded h.Adornee, h.Parent = m, m return m end
local MS, MK, MR = inked("sand"), inked("steel"), inked("stones")
local GROUP = { X_Kunai = MK, X_Post = MK, X_Slab0 = MR, X_Slab1 = MR, X_Slab2 = MR }
local things, rows = {}, {}
for i, q in D.things do local n, k = q[1], q[1] .. q[2]
	if not things[k] then
		if n == "PAPER" then things[k] = { p = sheetPart(), h = S.sheet0, c = V(0, 0, 0), paper = true }
		else local e = tpl[n] local p = e[2]:Clone() p.CFrame = AWAY p.Parent = GROUP[n] or MS if n == "X_Kunai" then p.Reflectance = 0.1 end things[k] = { p = p, h = e[1].h * 2, c = e[1].c } end
		if #rows % 30 == 0 then task.wait() end end
	rows[i] = { t = things[k], a = q[3], b = q[4], o = q[5] } end
local function setThings(i, u)
	for _, x in things do x.busy = false end
	for _, r in rows do if i >= r.a and i <= r.b then local o = r.o + (i - r.a) * 32 local w, o2 = 0, o if i < r.b then w, o2 = u, o + 32 end
		local cf = frameAt(o):Lerp(frameAt(o2), w) local s = V(lerp(f32(raw, o + 20), f32(raw, o2 + 20), w), lerp(f32(raw, o + 24), f32(raw, o2 + 24), w), lerp(f32(raw, o + 28), f32(raw, o2 + 28), w))
		local t = r.t t.busy = true t.p.Size = t.h * s t.p.CFrame = HOME * cf * C(t.c * s) t.at = cf t.s = s end end
	for _, x in things do if not x.busy and x.off ~= true then x.p.CFrame = AWAY x.off = true elseif x.busy then x.off = false end end
end
-- ---------------------------------------------------------------- sand in the air
local W = function(x, y, z) return HOME * V(x, y, z) end
local function grit(t0, t1, pos, o) S.grit(t0, t1, typeof(pos) == "Vector3" and HOME * C(pos) or function(now) local p = pos(now) return p and HOME * C(p) end, o) end
local function ring(t0, pos, r0, r1, n, size, life, only, seed, kind) local r = Random.new(seed or 9) for i = 1, n do local a = i / n * 6.283 + r:NextNumber(-0.1, 0.1) local q, b, l = puff(kind or "Smoke", i), r:NextNumber(0.75, 1.25) * size, r:NextNumber(0.85, 1.15) if not kind then q.p.Color = Color3.fromRGB(194, 167, 124) end
	table.insert(fxs, function(now) local e = (now - t0) / (life * l) if S.nm ~= only or e < 0 or e >= 1 then q:set(nil, 0) return end local d = r0 + (r1 - r0) * out3(e) q:set(HOME * C(pos + V(d * math.cos(a), size * 0.35, d * math.sin(a))) * A(a + e * 2, i, e), b * (0.35 + 0.75 * out2(e * 2)) * (1 - 0.8 * ease((e - 0.35) / 0.65)), 0.9 * ease((e - 0.55) / 0.45)) end) end end
local DUSTC, DUSTD = Color3.fromRGB(238, 206, 150), Color3.fromRGB(196, 158, 112)
local function haze(t0, pos, size, n, box, up) burst(emitter(pos, SMOKE, NS({ NK(0, size * 0.6), NK(0.5, size * 1.4), NK(1, size * 1.9) }), NumberRange.new(0.5, 1.2), NumberRange.new(3, 14), DUSTC, DUSTD, NS({ NK(0, 0.42), NK(0.45, 0.62), NK(1, 1) }), 0.05, V(0, up or 3, 0), box or V(2, 1, 2)), t0, n) end
-- clones that go
local WH, WH2 = Color3.fromRGB(226, 222, 230), Color3.fromRGB(176, 170, 190)
for i, q in D.bursts do local p, s = V(q[2], q[3], q[4]), q[5] cloud("Smoke", q[1] - 0.012, p, s * 1.15, 9, q[6] < 0.9 and 1.3 or 0.8, i * 7, { flat = 0.8 })
	burst(emitter(p, SMOKE, NS({ NK(0, s * 0.9), NK(0.4, s * 2.1), NK(1, s * 2.9) }), NumberRange.new(0.4, 0.8), NumberRange.new(2, 11), WH, WH2, NS({ NK(0, 0.45), NK(0.5, 0.72), NK(1, 1) }), 0.05, V(0, 2, 0)), q[1] - 0.01, 11) end
for i, q in D.dust do S.dust = Color3.fromRGB(190, 163, 122) S.smoke(q[1], HOME * V(q[2], q[3], q[4]), q[5] * 0.7, q[6], q[7] < 0.5 and 1.4 or 0.62, i + 3) end S.dust = nil
for i, q in D.hits do local p, s = V(q[2], q[3], q[4]), q[5] rays(q[1], p, s * 0.85, s > 1.5 and 40 or 18, Color3.fromRGB(255, 238, 200), 3 + i, s > 1.5 and 0.6 or 0.32, 0.8) end
-- sand that breaks: lumps thrown, in the time of the action (they slow down with it)
do local r = Random.new(11) for g, q in D.chunks do local l = {} for i = 1, q[9] do local e = tpl["X_Chunk" .. (i % 3)] local p = e[2]:Clone() p.CastShadow = false p.CFrame = AWAY p.Parent = MS local s = r:NextNumber(0.35, 1.0) ^ 1.4 * 0.62 * q[8] ^ 0.6
			table.insert(l, { p = p, s = s, h = e[1].h * 2 * s, o = V(r:NextNumber(-1, 1), r:NextNumber(-0.8, 1), r:NextNumber(-1, 1)) * q[8] * 0.8, v = V(q[5] * r:NextNumber(0.3, 1.3) + r:NextNumber(-3, 3), math.abs(q[6]) * r:NextNumber(0.25, 1.35), q[7] * r:NextNumber(-1.1, 1.1) + r:NextNumber(-2, 2)), w = r:NextNumber(-9, 9), a = r:NextNumber(0, 6) }) end
		table.insert(fxs, function() local e = S.T - q[1] for _, x in l do if e < 0 or e > 1.15 then if x.on ~= false then x.on = false x.p.CFrame = AWAY end else x.on = true local y = q[3] + x.o.Y + x.v.Y * e - 17 * e * e local k = 1 - ease((e - 0.75) / 0.4) if y < 0.12 then y = 0.12 end x.p.Size = x.h * math.max(0.02, k) x.p.CFrame = HOME * C(q[2] + x.o.X + x.v.X * e, y, q[4] + x.o.Z + x.v.Z * e) * A(x.a + x.w * e, x.a * 2, x.w * e * 0.7) end end end) end end
-- 1. the wall gets up, the nine kunai knock at it
for _, z in { -3, -1, 1, 3 } do grit(K.up - 0.02, K.up + 0.34, V(D.wx, 0.4, z), { box = V(1, 0.5, 2), burst = 8, size = 0.9 }) grit(K.down, K.down + 0.32, V(D.wx, 1.2, z), { box = V(1, 2, 2), burst = 10, size = 1.1 }) end
haze(K.up, V(D.wx, 0.6, 0), 1.6, 14, V(1, 0.5, 7)) haze(K.down + 0.05, V(D.wx, 1.0, 0), 2.0, 18, V(1, 2, 7))
do local TY = { { 0.75, 0.05 }, { 2.45, -1.3 }, { 1.6, 1.3 }, { 2.65, 0.25 }, { 0.7, -1.4 }, { 1.75, -0.2 }, { 1.6, -1.55 }, { 0.6, 1.2 }, { 2.4, 1.4 } } for i, t in D.stops do local q = TY[i] local p = V(D.wx - 0.55, q[1], q[2]) grit(t - 0.005, t + 0.05, p, { box = V(0.2, 0.3, 0.3), burst = 5, size = 0.45, dust = 10, grain = 60 }) rays(t, p, 0.32, 9, HOT, 60 + i, 0.2) end end
-- 2. the brawl: fists out of the ground, the flat of a hand, the ring of spikes
grit(K.k1 - 0.05, K.k1 + 0.3, V(-3, 0.4, 0), { box = V(1.4, 0.4, 1.4), burst = 14 }) haze(K.k1, V(-3, 0.6, 0), 1.3, 9)
grit(K.k2 - 0.06, K.k2 + 0.3, V(3.4, 0.7, 0), { box = V(4, 0.4, 3), burst = 24, size = 1.2 }) haze(K.k2, V(3.4, 0.6, 0), 1.9, 14, V(4, 0.5, 3)) ring(K.k2, V(3.2, 0, 0), 1.2, 5.5, 14, 0.8, 0.5, "brawl", 31)
grit(K.spk - 0.05, K.spk + 0.35, V(0, 0.4, 0), { box = V(4.4, 0.4, 3.6), burst = 30, size = 1.2 }) ring(K.spk, V(0, 0, 0), 1.2, 7, 18, 0.9, 0.55, "brawl", 32)
-- 3. the blades form out of grains
grit(K.s_palm + 0.05, K.fire6, V(-0.8, 5, 0), { box = V(1, 5, 6), dust = 20, grain = 160, size = 0.6 })
-- 4. hand to hand
for i, q in { { K.j1, 4.75, 0.15 }, { K.j2, 3.05, 0.3 }, { K.j3, 4.95, 0.15 } } do grit(q[1] - 0.01, q[1] + (i == 3 and 0.25 or 0.09), V(-1.9, q[2], q[3]), { box = V(0.4, 1, 1), burst = i == 3 and 22 or 9, size = i == 3 and 1.0 or 0.7 }) end
haze(K.j3, V(-1.7, 4.9, 0.2), 1.3, 12, V(0.5, 1, 1)) grit(K.hg - 0.06, K.hg + 0.3, V(-2.6, 1.2, 0.2), { box = V(2, 2, 1), burst = 26, size = 1.1 }) haze(K.hg, V(-3, 3.2, 0.3), 1.6, 12)
-- 5. the giant: the street swells, sand runs off the hand
for _, z in { -4, 0, 4 } do grit(K.rise, K.s_slam - 0.02, V(10.5, 0.8, z), { box = V(5, 1, 4), dust = 60, grain = 200, burst = 20, size = 2.2, speed = 1.6 }) end haze(K.rise + 0.05, V(10, 1.5, 0), 4.6, 26, V(5, 1, 10), 6)
grit(K.rise + 0.25, K.s_slam - 0.02, function(now) return V(9.5, 12 + 6 * ease((now - K.rise) / 0.9), 0) end, { box = V(2, 8, 9), dust = 0, grain = 420, size = 1, speed = 0.3 })
for _, z in { -5, 0, 5 } do grit(K.slam - 0.01, K.slam + 0.5, V(-21, 0.8, z), { box = V(12, 0.8, 4), burst = 40, dust = 90, grain = 260, size = 2.6, speed = 2.2 }) end haze(K.slam, V(-21, 1.4, 0), 5.2, 34, V(12, 1, 12), 6) ring(K.slam, V(-21, 0, 0), 4, 17, 26, 2.2, 0.9, "slam", 33)
grit(K.s_run, K.s_leap - 0.02, V(-9, 9, 0), { box = V(16, 3, 4), dust = 26, grain = 260, size = 1.2 })
grit(K.s_leap, K.clap, V(-2, 9.6, 0), { box = V(3, 6, 14), dust = 12, grain = 300, size = 1.2 }) for _, z in { -1, 1 } do grit(K.clap - 0.01, K.clap + 0.2, V(-1.6, 8.6, z), { box = V(2, 5, 1.2), burst = 30, size = 1.5, speed = 1.8 }) end haze(K.clap, V(-1.6, 8.6, 0), 2.6, 18, V(2, 4, 2))
-- 6. chakra, far away
do local AX = D.mx local BL = Color3.fromRGB(90, 176, 255)
	local function shell(name, tr) local e = tpl[name] local p = e[2]:Clone() p.CastShadow = false p.DoubleSided = false p.Transparency = tr p.CFrame = AWAY p.Parent = stage return { p = p, h = e[1].h * 2, c = e[1].c } end
	local sh = { { shell("X_AuraA", 0.30), 3.1, 1.0 }, { shell("X_AuraB", 0.90), -4.3, 1.0 }, { shell("X_AuraA", 0.62), -2.2, 1.30 } }
	local big = Instance.new("Part") big.Anchored, big.CanCollide, big.CanQuery, big.Transparency, big.Size = true, false, false, 1, V(1, 1, 1) big.CFrame = HOME * C(AX + 2.4, 3.2, 0.6) big.Parent = stage local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = BL, 30, 0, false li.Parent = big
	local e1 = emitter(V(AX - 1.6, 0.7, 0), FLAME, NS({ NK(0, 1.5), NK(0.4, 2.2), NK(1, 0.3) }), NumberRange.new(0.45, 0.9), NumberRange.new(3, 9), Color3.fromRGB(190, 232, 255), Color3.fromRGB(30, 96, 255), NS({ NK(0, 0.8), NK(0.3, 0.72), NK(1, 1) }), 1, V(0, 15, 0), V(2.4, 0.6, 4.6)) local e2 = emitter(V(AX, 1.4, 0), STAR, NS({ NK(0, 0.26), NK(1, 0) }), NumberRange.new(0.6, 1.3), NumberRange.new(2, 7), Color3.fromRGB(220, 244, 255), Color3.fromRGB(80, 160, 255), NS(0), 1, V(0, 13, 0), V(6, 1.5, 6))
	during(e1, K.aura, K.fire0 - 0.06, 46) during(e2, K.aura, K.fire0 - 0.06, 60)
	table.insert(fxs, function(now) local nm = S.nm local on = now >= K.aura and (nm == "far" or nm == "breath" and now < K.fire0) local e = now - K.aura
		local k = on and (0.25 + 1.05 * out3(math.min(1, e / 0.16)) - 0.30 * ease((e - 0.12) / 0.3)) * (nm == "breath" and 1 - ease((now - K.s_breath) / (K.fire0 - K.s_breath)) or 1) or 0 li.Brightness = on and 1.25 * k * (0.85 + 0.15 * math.sin(now * 33)) or 0
		for i, q in sh do if not on or k < 0.05 then q[1].p.CFrame = AWAY else local w = 1 + 0.07 * math.sin(now * 19 + i * 2) local y = 1 + 0.10 * math.sin(now * 23 + i) local s = V(q[3] * k * w, q[3] * math.min(k, 1.15) * y, q[3] * k * w) q[1].p.Size = q[1].h * s q[1].p.CFrame = HOME * C(AX, 0.05, 0) * A(0, now * q[2] + i, 0) * C(q[1].c * s) end end end)
	ring(K.aura, V(AX, 0, 0), 1.6, 7.8, 16, 0.9, 0.62, "far", 9)
	local rg = Random.new(9) for i = 1, 24 do local e_ = tpl["X_Peb" .. (i % 2)] local p = e_[2]:Clone() p.CastShadow = false p.CFrame = AWAY p.Parent = stage local a, d, s, w, dl = rg:NextNumber(0, 6.283), rg:NextNumber(1.7, 5.4), rg:NextNumber(0.10, 0.30), rg:NextNumber(-4, 4), rg:NextNumber(0, 0.35) if math.cos(a) * d > 3.6 then d = 3 end p.Size = e_[1].h * 2 * s
		table.insert(fxs, function(now) local e = now - K.aura - dl if S.nm ~= "far" or e < 0 then p.CFrame = AWAY return end local y = 0.12 + 1.1 * out2(math.min(1, e / 0.5)) + 1.7 * e + 0.12 * math.sin(e * 9 + i) p.CFrame = HOME * C(AX + d * math.cos(a + e * 0.4), y, d * math.sin(a + e * 0.4)) * A(e * w, i, e * w * 0.7) end) end
	-- the chakra around his heel, above the roofs
	local fl = {} for i = 1, 9 do fl[i] = { q = puff("Blue", i % 2), a = i * 2.1, s = rg:NextNumber(0.55, 0.85), u = i / 9 } end local ef, hf = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 1.3), NK(0.4, 1.9), NK(1, 0.2) }), NumberRange.new(0.18, 0.40), NumberRange.new(1, 5), Color3.fromRGB(210, 240, 255), Color3.fromRGB(40, 110, 255), NS({ NK(0, 0.25), NK(1, 1) }), 1, V(0, 6, 0), V(0.7, 0.7, 0.7)) during(ef, K.s_sky + 0.20, K.s1 + 0.12, 110) local lf = Instance.new("PointLight") lf.Color, lf.Range, lf.Brightness, lf.Shadows = BL, 18, 0, false lf.Parent = hf
	S.heel = function(now) local on = S.nm == "sky" and now > K.s_sky + 0.20 and now < K.s1 + 0.14 lf.Brightness = on and 1.6 or 0 if not on then for _, x in fl do x.q:set(nil, 0) end return end local c, up = S.at(me, "RightFoot"), S.at(me, "RightLowerLeg") hf.CFrame = c local g = ease((now - K.s_sky - 0.20) / 0.12)
		for i, x in fl do local o = V(math.cos(x.a + now * 9), math.sin(x.a * 1.7 + now * 13), math.sin(x.a + now * 7)) * 0.34 x.q:set(CFrame.new(c.Position:Lerp(up.Position, x.u * 0.8) + o) * A(now * 9 + i, i, now * 5), x.s * g * (0.85 + 0.25 * math.sin(now * 40 + i * 2)) * (1 - 0.4 * x.u), 0.12) end end
end
-- 7. the fire: a ball, then spread on the wall of sand
do local balls = {} for i = 1, 18 do local r = Random.new(i * 5) balls[i] = { q = puff("Fire", i), d = V(r:NextNumber(-1, 0.6), r:NextNumber(-0.7, 0.7), r:NextNumber(-0.7, 0.7)), s = r:NextNumber(0.55, 0.85), w = r:NextNumber(-5, 5), a = i / 18 * 6.283 * 2 + r:NextNumber(-0.2, 0.2), r = i % 2 == 0 and 1 or 0.55 } end
	local es, hs = {}, {} for i = 1, 3 do es[i], hs[i] = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 2.0), NK(0.4, 3.4), NK(1, 0.8) }), NumberRange.new(0.2, 0.46), NumberRange.new(1, 7), Color3.fromRGB(255, 226, 140), Color3.fromRGB(255, 90, 20), NS({ NK(0, 0.25), NK(1, 1) }), 0.95, V(0, 7, 0), V(2, 2, 2)) table.insert(ems, es[i]) end local li = Instance.new("PointLight") li.Color, li.Range, li.Brightness, li.Shadows = Color3.fromRGB(255, 140, 50), 40, 0, false li.Parent = hs[1] local BA = D.ball
	table.insert(fxs, function(now)
		local q for i, x in BA do if now >= x[1] then q = x end end if q and now > q[1] + 0.05 then q = nil end local on = q ~= nil if es[1].Enabled ~= on then for _, e in es do e.Enabled, e.Rate = on, 90 if not on then e:Clear() end end end li.Brightness = q and 1.5 or 0
		if not q then for _, x in balls do x.q:set(nil, 0) end return end
		local i = table.find(BA, q) local z = BA[i + 1] or q local u = clamp((now - q[1]) * D.fps) local c, s, h = V(lerp(q[2], z[2], u), lerp(q[3], z[3], u), lerp(q[4], z[4], u)), lerp(q[5], z[5], u), lerp(q[6], z[6], u) local cut = h > 0.05
		for k, x in balls do local o = cut and c + V(-0.35 * math.abs(x.d.X), math.sin(x.a) * h * 0.92 * x.r + 0.6, math.cos(x.a) * h * x.r) or c + x.d * s * 0.62 x.q:set(HOME * C(o) * A(now * x.w, k, now * x.w * 0.7), s * x.s * (cut and 0.72 * (0.9 + 0.2 * math.sin(now * 23 + k)) or 1), 0) end
		hs[1].CFrame = HOME * C(c) hs[2].CFrame = HOME * C(c + V(0, h * 0.8, h * 0.5)) hs[3].CFrame = HOME * C(c + V(0, h * 0.7, -h * 0.5)) S.ballAt = c S.ballS = s
	end) end
burst(emitter(V(D.fw - 1.5, 5, 0), FLAME, NS({ NK(0, 2.4), NK(0.4, 5), NK(1, 1.6) }), NumberRange.new(0.3, 0.7), NumberRange.new(12, 34), Color3.fromRGB(255, 230, 150), Color3.fromRGB(255, 88, 20), NS({ NK(0, 0.1), NK(0.6, 0.35), NK(1, 1) }), 0.95, V(-6, 16, 0), V(1, 7, 7)), K.crash, 60)
do local e = emitter(V(D.fw - 1.2, 8.6, 0), FLAME, NS({ NK(0, 1.6), NK(0.5, 3.4), NK(1, 0.8) }), NumberRange.new(0.3, 0.6), NumberRange.new(4, 12), Color3.fromRGB(255, 224, 140), Color3.fromRGB(255, 84, 20), NS({ NK(0, 0.4), NK(0.3, 0.2), NK(1, 1) }), 0.95, V(5, 14, 0), V(1, 1.5, 12)) during(e, K.crash + 0.02, K.s_hold, 90) end
for _, z in { -3, 0, 3 } do grit(K.upf - 0.02, K.upf + 0.3, V(D.fw, 0.8, z), { box = V(2, 1, 3), burst = 24, size = 1.8 }) end
do local jet = {} for i = 1, 11 do local r = Random.new(70 + i) jet[i] = { q = puff("Fire", i), u = i / 11, a = r:NextNumber(0, 6.28), w = r:NextNumber(-6, 6), s = r:NextNumber(0.8, 1.2) } end
	local ej, hj = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 0.7), NK(0.5, 2.2), NK(1, 0.8) }), NumberRange.new(0.14, 0.30), NumberRange.new(20, 34), Color3.fromRGB(255, 236, 160), Color3.fromRGB(255, 96, 20), NS({ NK(0, 0.15), NK(1, 1) }), 1, V(0, 4, 0), V(0.3, 0.3, 0.3)) ej.SpreadAngle = Vector2.new(9, 9) ej.EmissionDirection = Enum.NormalId.Front during(ej, K.fire0, K.off, 150)
	S.jet = function(now) local on = S.nm == "breath" and now >= K.fire0 and now < K.off + 0.10 if not on or not S.ballAt then for _, x in jet do x.q:set(nil, 0) end return end
		local m = (S.at(me, "Head") * C(0, -0.32, -0.95)).Position local b = (HOME * C(S.ballAt)).Position hj.CFrame = CFrame.lookAt(m, b) local fade = 1 - ease((now - K.off + 0.10) / 0.2) local far = ease((now - K.off + 0.10) / 0.2)
		for _, x in jet do local u = far + (1 - far) * ((x.u + now * 3.4) % 1) local p = m:Lerp(b, u) x.q:set(CFrame.new(p + V(0, 0.18 * u * math.sin(now * 30 + x.a), 0.18 * u * math.cos(now * 27 + x.a))) * A(x.a + now * x.w, x.a, now * x.w), x.s * (0.16 + 0.62 * u) * fade * math.min(1, (S.ballS or 1) * 0.9), 0) end end end
-- 8. close to him: the glow of the fire he holds; behind him, a paper that burns
local heat do local p = Instance.new("Part") p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = true, false, false, 1, V(1, 1, 1) p.CFrame = HOME * C(-4.6, 4.2, 0.6) p.Parent = stage heat = Instance.new("PointLight") heat.Color, heat.Range, heat.Brightness, heat.Shadows = Color3.fromRGB(255, 124, 44), 13, 0, false heat.Parent = p end
do local e = emitter(V(-3.4, 2.6, 0), STAR, NS({ NK(0, 0.16), NK(1, 0) }), NumberRange.new(0.5, 1.0), NumberRange.new(2, 7), HOT, HOT2, NS(0), 1, V(5, 5, 0), V(1, 5, 5)) during(e, K.s_hold, K.s_tenth, 40) end
local fuse, fuseAt = emitter(V(0, 0, 0), FLAME, NS({ NK(0, 0.28), NK(0.4, 0.5), NK(1, 0.06) }), NumberRange.new(0.16, 0.34), NumberRange.new(0.5, 2), Color3.fromRGB(255, 236, 170), Color3.fromRGB(255, 96, 20), NS({ NK(0, 0.1), NK(1, 1) }), 1, V(0, 6, 0), V(0.35, 0.1, 0.35)) fuse.LightEmission = 0.55 during(fuse, K.burn, K.boom, 26)
local spit, spitAt = emitter(V(0, 0, 0), STAR, NS({ NK(0, 0.20), NK(1, 0) }), NumberRange.new(0.2, 0.5), NumberRange.new(3, 11), HOT, HOT2, NS(0), 1, V(0, -16, 0), V(0.3, 0.1, 0.3)) during(spit, K.burn, K.boom, 90)
local wisp, wispAt = emitter(V(0, 0, 0), SMOKE, NS({ NK(0, 0.3), NK(1, 1.5) }), NumberRange.new(0.6, 1.2), NumberRange.new(0.5, 1.5), Color3.fromRGB(214, 206, 214), Color3.fromRGB(150, 140, 156), NS({ NK(0, 0.6), NK(1, 1) }), 0.1, V(0, 4, 0), V(0.2, 0.1, 0.2)) during(wisp, K.burn, K.boom, 24)
local flick = Instance.new("PointLight") flick.Color, flick.Range, flick.Brightness, flick.Shadows = Color3.fromRGB(255, 150, 60), 12, 0, false flick.Parent = fuseAt
local coal = Instance.new("Part") coal.Anchored, coal.CanCollide, coal.CanQuery, coal.CastShadow, coal.Material, coal.Color, coal.Size = true, false, false, false, Enum.Material.Neon, Color3.fromRGB(255, 120, 30), V(0.8, 0.09, 0.09) coal.CFrame = AWAY coal.Parent = stage
S.fuse = function(now) local x = things.PAPER1 if not x or not x.busy or now < K.burn then for n, y in things do if y.paper and y.busy then x = y end end end
	if not x or not x.busy or now < K.burn or now > K.boom + 0.02 then coal.CFrame = AWAY flick.Brightness = 0 return end
	local g = 0.8 * ease((now - K.burn) / (K.boom - K.burn)) local h = x.h * x.s local full = h.Y local cf = HOME * x.at -- it burns from its foot: the sheet gets shorter
	x.p.Size = V(h.X, full * (1 - g), h.Z) x.p.CFrame = cf * C(0, full * 0.5 * g, 0) local e = cf * C(0, -full * 0.5 + full * g, 0) coal.Size = V(h.X * 1.04, 0.10, 0.10) coal.CFrame = e * C(0, 0.02 * math.sin(now * 40), 0) for _, q in { fuseAt, spitAt, wispAt } do q.CFrame = e end flick.Brightness = 0.9 + 0.5 * math.sin(now * 43) * math.sin(now * 29) end
-- 9. the tenth
local PX, PZ = D.post[1], D.post[3]
local B_ = { { 0, 0, 0, 6.4 }, { 0.04, 2.5, 4, 5.4 }, { 0.07, 1.5, -5, 5.6 }, { 0.12, 6, 1, 7.5 }, { 0.20, 5, -8, 5.2 }, { 0.42, 3, -3, 5.4 }, { 0.62, 5, 4, 5.8 } }
for i, q in B_ do local p, s = V(PX + q[2], 2.0, PZ + q[3]), q[4]
	cloud("Fire", K.boom + q[1], p, s, 9, 0.95, i * 11, { low = 0, rise = 0.55, fast = 7, hold = 0.3, only = { boom = true } }) cloud("Dark", K.boom + q[1] + 0.10, p + V(0.6, s * 0.35, 0), s * 1.1, 9, 2.0, i * 13, { low = 0, rise = 1.0, fast = 3.6, hold = 0.5, only = { boom = true } })
	burst(emitter(p + V(0, 1, 0), FLAME, NS({ NK(0, s * 0.5), NK(0.4, s * 0.95), NK(1, s * 0.4) }), NumberRange.new(0.35, 0.8), NumberRange.new(8, 32), Color3.fromRGB(255, 224, 140), Color3.fromRGB(255, 88, 20), NS({ NK(0, 0.1), NK(0.6, 0.35), NK(1, 1) }), 0.9, V(-6, 10, 0), V(s, 1, s)), K.boom + q[1], 26) end
burst(emitter(V(PX, 4, PZ), STAR, NS({ NK(0, 0.36), NK(1, 0) }), NumberRange.new(0.4, 1.0), NumberRange.new(16, 60), HOT, HOT2, NS(0), 1, V(-14, -10, 0), V(2, 4, 4)), K.boom, 90) rays(K.boom, V(PX, 5, PZ), 5.5, 46, HOT, 77, 0.5)
haze(K.brk, V(D.fw - 1, 4, 0), 4.0, 34, V(2, 8, 10), 2) for _, y in { 2, 6 } do grit(K.brk - 0.01, K.brk + 0.4, V(D.fw - 1, y, 0), { box = V(2, 3, 11), burst = 60, dust = 60, grain = 420, size = 2.0, speed = 2.4 }) end
-- 10. his foot, his heel, the street
haze(K.r1, V(-1.6, 3.4, 0), 1.6, 12) ring(K.r1, V(-2.6, 0, 0), 1, 6, 14, 0.8, 0.5, "kick", 35)
do local p = V(0, 1.0, 0) ring(K.ground, p * 0, 2, 15, 26, 2.0, 0.9, "crater", 36) haze(K.ground, p, 4.4, 30, V(5, 1, 5), 8) for _, z in { -3, 3 } do grit(K.ground, K.ground + 0.3, V(0, 0.8, z), { box = V(7, 1, 4), burst = 40, size = 2.0, speed = 2.6 }) end end
-- 11. sand falls like rain on the end; what is left of the fire at the far end of the street
grit(K.s_crater + 0.35, K.stop, V(1, 15, 0), { box = V(20, 1, 18), dust = 0, grain = 150, size = 1, speed = 0.3 })
for i, q in { { 13, -4.6, 1.5 }, { 16, -1.5, 2.0 }, { 15, 3.5, 1.4 } } do local e = emitter(V(q[1], 0.6, q[2]), FLAME, NS({ NK(0, q[3] * 0.7), NK(0.5, q[3]), NK(1, q[3] * 0.3) }), NumberRange.new(0.4, 0.8), NumberRange.new(2, 6), Color3.fromRGB(255, 214, 120), Color3.fromRGB(255, 84, 20), NS({ NK(0, 0.5), NK(0.3, 0.2), NK(1, 1) }), 0.9, V(0, 7, 0), V(q[3], 0.4, q[3])) during(e, K.s_end, K.stop, 24) end
local ember = emitter(V(-1, 5, 0), STAR, NS({ NK(0, 0.20), NK(1, 0) }), NumberRange.new(0.8, 1.8), NumberRange.new(2, 7), Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 104, 26), NS(0), 1, V(-3, 3, 0), V(18, 10, 16)) ember.Drag = 0.6 during(ember, K.boom + 0.05, K.stop, 40)
for i, a in next2 do local q = D.wait[i] cloud("Smoke", K.wait - 0.02, V(q[2] + 0.8, 2.6, q[3] * 0.84), 2.2, 9, 0.75, 90 + i * 9, { flat = 0.9 }) end
--@@
S.trails = {}
-- ---------------------------------------------------------------- one frame of film
--@@
local WHERE = { giant = V(1, 0.60, -0.10), sky = V(-0.52, 0.50, -0.68) }
local function act(t)
	local x = math.clamp(t * D.fps, 0, D.n - 1.001) local i = math.floor(x) local u = x - i if cuts[i + 1] then u = 0 end
	local a, b = i * D.stride, (i + 1) * D.stride local nm, sh = inShot(i / D.fps + 1e-4) if S.nm ~= nm then S.nm = nm moonAt(WHERE[nm] or V(1, 0.60, -0.10)) end
	S.T = lerp(f32(raw, a + 24), f32(raw, b + 24), u)
	if sh[4] then pose_(me, a + LENS, b + LENS, u) else me.root.CFrame = AWAY end
	if sh[5] then pose_(foe, a + LENS + BODY, b + LENS + BODY, u) else foe.root.CFrame = AWAY end
	setThings(i, u) S.ballAt = nil
	local busy = {}
	for _, q in D.clones do if i >= q[2] and i <= q[3] then local c = crowd[q[1]] local o = q[4] + (i - q[2]) * BODY pose_(c, o, i < q[3] and o + BODY or o, i < q[3] and u or 0) busy[q[1]] = true end end
	for k, c in crowd do if not busy[k] and c.out ~= true then c.root.CFrame = AWAY c.out = true elseif busy[k] then c.out = false end end
	S.ev = nm == "far" and -0.45 * ease((t - K.aura) / 0.12) or nm == "breath" and (t < K.fire0 and -0.3 or -0.12) or nm == "wall" and -0.08 or 0
	S.face(me, (nm == "land" and t > K.fell + 0.55 or nm == "slam" and t < K.slam - 0.1) and "Wide" or nm == "melee" and t > K.j3 and "Yell" or nm == "catch" and t > K.j4 + 0.3 and "Yell" or "Angry")
	S.face(foe, (nm == "melee" and t > K.j3 or nm == "hold" and t > K.hear or t > K.s_tenth and t < K.s_end + 9) and "Shock" or "Calm")
	for _, w in next2 do w.root.CFrame = t >= K.wait and w.home or AWAY end
	S.lens = HOME * frameAt(a):Lerp(frameAt(b), u) S.fov = lerp(f32(raw, a + 20), f32(raw, b + 20), u)
	local q = 0 for _, z in { { K.up, 0.12, 8 }, { K.k1, 0.10, 9 }, { K.k2, 0.24, 9 }, { K.tr, 0.12, 10 }, { K.spk, 0.24, 8 }, { K.j1, 0.12, 10 }, { K.j2, 0.12, 10 }, { K.j3, 0.24, 9 }, { K.j4, 0.18, 9 }, { K.hg, 0.34, 7 }, { K.fell, 0.20, 9 }, { K.slam, 0.8, 5 }, { K.clap, 0.42, 7 }, { K.aura, 0.36, 5 }, { K.fire0, 0.24, 7 }, { K.crash, 0.6, 5 }, { K.boom, 0.9, 5 }, { K.brk, 0.4, 7 }, { K.r1, 0.4, 6 }, { K.s1, 0.45, 6 }, { K.ground, 0.9, 5 }, { K.lnd, 0.25, 9 } } do local e = t - z[1] if e > 0 and e < 1 then q += z[2] * math.exp(-e * z[3]) end end
	if nm == "giant" then q += 0.10 elseif nm == "hold" then q += 0.035 elseif nm == "far" and t > K.aura then q += 0.03 end if q > 0.004 then S.lens *= C(q * 0.5 * math.sin(t * 83), q * 0.5 * math.sin(t * 97 + 1), 0) * A(rad(q * 1.1 * math.sin(t * 71)), 0, rad(q * 1.4 * math.sin(t * 61))) end
	local cf = S.lens fills[1].p.CFrame = cf * C(-7, 5, 2) fills[2].p.CFrame = cf * C(6, 1, -2) local fk_ = LK.fill or 0.42 fills[1].l.Brightness, fills[2].l.Brightness = fk_, fk_ * 0.6
	fl.CFrame = HOME * C(nm == "end" and 13 or PX, 7, nm == "end" and -2 or PZ - 2) blaze.Brightness = nm == "boom" and t >= K.boom and 3.6 * (0.5 + 0.5 * math.exp(-(t - K.boom) * 1.3)) * (0.9 + 0.1 * math.sin(t * 27)) or nm == "end" and 1.0 or 0
	heat.Brightness = nm == "hold" and 1.5 + 0.35 * math.sin(t * 31) * math.sin(t * 19) or 0
	local k = slowk() for _, e in ems do e.TimeScale = k end
	for _, f in fxs do f(t) end S.heel(t) S.jet(t) S.fuse(t)
end
shot(0, D.len, "fight", act, function() return S.lens, S.fov end)
S.clean()
pcall(function() RS:UnbindFromRenderStep("NDExpo") end) _G.Look = _G.Look or {} pcall(function() RS:UnbindFromRenderStep("NDTune") end)
RS:BindToRenderStep("NDExpo", Enum.RenderPriority.Last.Value + 90, function() for k, v in _G.Look do pcall(function() Lighting[k] = k == "ExposureCompensation" and v + (S.ev or 0) or v end) end end)
return S.go(D.len)
