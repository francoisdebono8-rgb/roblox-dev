-- ================================================================ « A SAND NINJA BEAT ME. », v4: clean sand, round two at sunset. The film's shots
local function site(O, F) F = F.Unit local RT = V(-F.Z, 0, F.X) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end   -- r > 0: left of the picture
local G, GF, GR = site(V(0, 0, -2096), V(0, 0, 1))           -- the main street; GR = left of the picture
local H, HF, HR = site(V(487, 68.2, -2186), V(33, 0, 36))    -- on top of the water tower
local NOON, DUSK = 14.6, 17.55
-- the evening: a painted sky with a low sun, stood far behind the street and behind the tower
local skies = {}
local function backdrop(at, toward, sunX, sunY)
	local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = "NDSky", true, false, false, false, false, 1
	p.Size = V(1900, 1300, 1) p.CFrame = CFrame.lookAt(at, at + toward) p.Parent = workspace
	local g = Instance.new("SurfaceGui") g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance, g.Brightness = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(1900, 1300), 0, 0, 1.15 g.Adornee, g.Parent = p, p
	local f = Instance.new("Frame") f.Size, f.BorderSizePixel, f.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.new(1, 1, 1) f.Parent = g
	local u = Instance.new("UIGradient") u.Rotation = 90 u.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 40, 92)), ColorSequenceKeypoint.new(0.42, Color3.fromRGB(150, 60, 104)), ColorSequenceKeypoint.new(0.66, Color3.fromRGB(238, 98, 70)), ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 168, 76)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 222, 130)) }) u.Parent = f
	for i, r in { { 420, 0.86 }, { 320, 0.72 }, { 230, 0 } } do local d = Instance.new("Frame") d.AnchorPoint, d.Position, d.Size, d.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.fromOffset(sunX, sunY), UDim2.fromOffset(r[1], r[1]), 0 d.BackgroundColor3, d.BackgroundTransparency = Color3.fromRGB(255, 236, 176), r[2] d.ZIndex = i + 1 local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0.5, 0) c.Parent = d d.Parent = g end
	table.insert(skies, p)
end
for _, x in workspace:GetChildren() do if x.Name == "NDSky" then x:Destroy() end end
backdrop(G(-720, 0, 480), GF, 950 - 80, 950) backdrop(H(-720, 0, 420), HF, 950 - 120, 880)
local L = game.Lighting local air = L:FindFirstChildOfClass("Atmosphere") local was = _G.AtmoWas or { air.Density, air.Offset, air.Haze, air.Glare, air.Color, air.Decay } _G.AtmoWas = was
local tint = L:FindFirstChild("NDDusk") or Instance.new("ColorCorrectionEffect") tint.Name, tint.TintColor, tint.Saturation, tint.Contrast, tint.Parent = "NDDusk", Color3.fromRGB(255, 218, 186), 0.10, 0.10, L
local evening
local function dusk(on) if evening == on then return end evening = on tint.Enabled = on for _, p in skies do p.SurfaceGui.Enabled = on end
	if on then air.Density, air.Offset, air.Haze, air.Glare, air.Color, air.Decay = 0.22, 0, 0.8, 0, Color3.fromRGB(255, 170, 110), Color3.fromRGB(226, 96, 66) else air.Density, air.Offset, air.Haze, air.Glare, air.Color, air.Decay = table.unpack(was) end end
S.pre = function() dusk(S.clock == DUSK) local c = game.Players.LocalPlayer.Character if c and c.Parent then c.Parent = nil end end
local me, foe, tide, storm = S.actor("hero"), S.actor("sand"), S.actor("tide"), S.actor("storm") me.m.Name = "me" S.all = { me, foe, tide, storm }
if me.gear.Swollen then me.gear.Swollen.Transparency = 1 end
local shield, garden, wave, rake, web = prop("Shield"), prop("Garden"), prop("Wave"), prop("Rake").ink(), prop("Crack")
local core, fire, flame = prop("BallCore"), prop("BallFire"), prop("BallFlame")
S.props = { shield, garden, wave, rake, web, core, fire, flame }
local T = { lose = 0, crash = 2, face = 4, rise = 5.6, eyes = 7.4, run = 8.2, air = 10.2, hit = 11.4, glass = 12.4, blow = 13.8, fist = 16, nxt = 18.6, stop = 21.4 } S.T = T
local function plus(a, b) local o = table.clone(a) for k, v in b do o[k] = v end return o end
local EASY = { Left = rot(20, 0, -40), LeftElbow = rot(96), RightHip = rot(-6, 0, 8), LeftHip = rot(12, 0, -8), LeftKnee = rot(-12) }
local GUARD = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
local HANG = { Right = rot(8, 0, 16), RightElbow = rot(20), Left = rot(8, 0, -16), LeftElbow = rot(20), RightHip = rot(-4, 0, 8), LeftHip = rot(6, 0, -8) }
-- his rake: a staff at his side, or a tool held at its end
local function staff(base, dir) local side = dir:Cross(UP).Unit local top = base + side * 1.45 + dir * 0.7 + UP * 6.6 rake.set(CFrame.lookAt(top, top + UP, -dir)) S.reach(foe, "R", base + side * 1.45 + dir * 0.7 + UP * 3.5, { 60, 0, 10, 50 }) end
local function swung(tip, hand) rake.set(CFrame.lookAt(tip, tip * 2 - hand)) S.reach(foe, "R", tip:Lerp(hand, 0.98), { 80, 0, 0, 40 }) S.reach(foe, "L", tip:Lerp(hand, 0.70), { 80, 0, 0, 30 }) end
-- what the wave is made of: sand, then sand red with heat, then glass
local state local look0 = {} for _, q in wave.list do local ok, tx = pcall(function() return q.p.TextureContent end) look0[q.p] = { q.p.Color, q.p.Material, ok and tx or nil, q.p:FindFirstChildOfClass("SurfaceAppearance") } end
local function map(p, on) local l = look0[p] if l[3] then pcall(function() p.TextureContent = on and l[3] or Content.none end) end if l[4] then l[4].Parent = on and p or nil end end
local function made(of, heat)
	for _, q in wave.list do
		if of == "sand" then if state ~= "sand" then q.p.Color, q.p.Material, q.p.Transparency, q.p.Reflectance = look0[q.p][1], look0[q.p][2], 0, 0 map(q.p, true) end
		elseif of == "hot" then q.p.Material, q.p.Transparency = Enum.Material.Neon, 0 q.p.Color = Color3.fromRGB(255, 150, 60):Lerp(Color3.fromRGB(255, 236, 200), heat or 0)
		else if state ~= "glass" then map(q.p, false) end q.p.Material, q.p.Color, q.p.Transparency, q.p.Reflectance = Enum.Material.Glass, Color3.fromRGB(150, 236, 226), 0.34, 0.18 end
	end state = of
end
local ink = Instance.new("Highlight") ink.FillTransparency, ink.OutlineColor, ink.OutlineTransparency, ink.DepthMode = 1, Color3.fromRGB(60, 32, 16), 0.1, Enum.HighlightDepthMode.Occluded
do local m = Instance.new("Model") for _, o in { wave, shield, garden } do for _, q in o.list do q.p.Parent = m end end m.Parent = me.m.Parent ink.Adornee, ink.Parent = m, m end
local glow = Instance.new("PointLight") glow.Color, glow.Range, glow.Brightness, glow.Enabled = Color3.fromRGB(255, 150, 60), 26, 3, false local lampPart = Instance.new("Part") lampPart.Anchored, lampPart.Transparency, lampPart.CanCollide, lampPart.Size = true, 1, false, V(1, 1, 1) lampPart.Parent = me.m.Parent glow.Parent = lampPart
local function ball(cf, k, t) for i, o in { core, fire, flame } do o.set(cf and cf * A(0, 0, t * (7 + i * 3)) or nil, cf and k * (1 + 0.05 * math.sin(t * 40 + i * 2)) or nil) end glow.Enabled = cf ~= nil if cf then lampPart.CFrame = cf glow.Range = 14 + 10 * k end end
-- the wave seen from the side comes from the right; k is its size; its crest carries him
local function sea(r, k, y, tilt) local cf = CFrame.lookAt(G(-1, r, y or 0), G(-1, r + 5, y or 0)) * A(rad(tilt or 0), 0, 0) wave.set(cf, k) return cf end
local function onCrest(cf, k) return (cf * C(0, 9.95 * k + 0.55, -2.5 * k)).Position end
-- the hollow of the wave, as a path to run up: height and way out, for a size of 1 (z is toward the runner)
local PATH = { { 6.5, 0 }, { 4.6, 0.35 }, { 3.1, 1.3 }, { 2.2, 2.7 }, { 1.95, 4.4 }, { 2.4, 6.1 }, { 3.3, 7.3 } }
local function climb(cf, k, u) local n = (#PATH - 1) * clamp(u, 0, 0.999) local i = math.floor(n) + 1 local f = n % 1 local a, b = PATH[i], PATH[math.min(#PATH, i + 1)]
	local z, y = lerp(a[1], b[1], f), lerp(a[2], b[2], f) local tz, ty = b[1] - a[1], b[2] - a[2] local p = (cf * C(1.0, y * k, -z * k)).Position local along = cf:VectorToWorldSpace(V(0, ty, -tz)).Unit local out = cf:VectorToWorldSpace(V(0, tz, ty)).Unit if out:Dot(cf.LookVector) + out.Y < 0 then out = -out end
	return p, along, out end
local function feet(p, along, out) local q = p + out * 2.95 local x = along:Cross(out) return CFrame.fromMatrix(q, x, out, -along) end
-- 1. a garden round his head
S.grit(T.lose + 0.02, T.lose + 0.08, G(2.4, 0.9, 1.0), { burst = 12, box = V(5, 0.6, 5), speed = 0.8, size = 0.7 })
shot(T.lose, T.lose + 1.9, "lose", function(t, u) S.clock = NOON made("sand") face(foe, "Calm") face(me, u < 0.85 and "Dizzy" or "Sad") glow.Enabled = false
	garden.set(C(G(2.2, 0.9)), 1) pose(me, stand(me, G(2.2, 0.9, -3.66), GF), nil, nil, nil, { Neck = rot(-4 + 2 * math.sin(t * 9), u < 0.85 and 10 * math.sin(t * 4) or -14 * math.sin((u - 0.85) * 5.5), 4 * math.sin(t * 6)), Right = rot(10, 0, 6), Left = rot(10, 0, -6) })
	local sw = math.sin(u * 5.5) local tip = G(1.1 + 0.5 * math.cos(u * 5.5), -2.3 + 1.5 * sw, 0.62) local hand = G(-1.0, -2.1 + 0.5 * sw, 4.3) pose(foe, stand(foe, G(-1.9, -2.2), (GF + GR * 0.35).Unit), nil, nil, nil, { Waist = rot(-12, 10 * sw, 0), Neck = rot(-10, 8, 0), RightHip = rot(-10, 0, 8), LeftHip = rot(16, 0, -8), Right = rot(60), Left = rot(60) })
	local cf = CFrame.lookAt(tip, tip * 2 - hand) rake.set(cf) S.reach(foe, "R", tip:Lerp(hand, 0.98), { 60, 0, 0, 50 }) S.reach(foe, "L", tip:Lerp(hand, 0.66), { 70, 0, 0, 30 })
end, function(t, u) return look(G(lerp(15.2, 14.4, ease(u / 1.7)), 0.1, 6.4), G(0, -0.3, 2.9), 46) end)
-- 2. (first in the film) the first wave
S.grit(T.crash, T.crash + 1.0, function(now) return G(0.4, lerp(-2.0, 1.6, clamp((now - T.crash) / 0.7)), 0.4) end, { box = V(6, 0.5, 4), dust = 26, grain = 260 })
shot(T.crash, T.crash + 1.3, "crash", function(t, u) S.clock = NOON made("sand") face(me, "Wide") face(foe, "Calm") local e, fall, duck = ease(u / 0.55), 0, ease((u - 0.50) / 0.2)
	pose(me, u > 0.86 and C(0, -400, 0) or stand(me, G(1.4, 1.9 + 0.5 * ease(u / 0.5), -0.9 * duck), (-GR + GF * 0.9).Unit), nil, nil, nil, { Waist = rot(14 * e), Neck = rot(30 * e, 0, 0), Right = rot(30 + 80 * e, 0, 26), RightElbow = rot(60), Left = rot(30 + 80 * e, 0, -26), LeftElbow = rot(60), RightHip = rot(-20 + 60 * duck, 0, 8), LeftHip = rot(20 + 40 * duck, 0, -8), RightKnee = rot(-20 - 70 * duck), LeftKnee = rot(-80 * duck) })
	do local d, base, sl = (GR + GF * 0.7).Unit, G(1.6, -3.3), ease((u - 0.02) / 0.16) pose(foe, stand(foe, base + UP * -0.4 * sl, d), nil, nil, nil, { Waist = rot(lerp(10, -26, sl)), Neck = rot(12 * sl), RightHip = rot(40 * sl, 0, 10), LeftHip = rot(6 - 16 * sl, 0, -10), RightKnee = rot(-56 * sl), LeftKnee = rot(-16 * sl) }) swung(base + d * lerp(-0.4, 4.6, sl) + UP * lerp(9.4, 0.55, sl), base + d * lerp(1.0, 1.4, sl) + UP * lerp(5.4, 2.6, sl)) end
	local k = lerp(0.45, 0.86, e) sea(lerp(-4.2, -1.4, e) + 3.4 * fall, k, -5.5 * (1 - e) - 1.8 * fall, -18 * fall)
end, function(t, u) local k = shake(u - 0.85, 1.4) return look(G(lerp(19.0, 17.8, ease(u / 0.9)), 0.3, 3.2 + 0.2 * k), G(0, 0.1, 4.4 + 0.2 * k), 50, 1.2 * k) end)
-- 3. round two, at sunset
S.grit(T.face, T.face + 1.6, G(-2, 0, 0.5), { box = V(26, 0.5, 10), dust = 14, grain = 120, speed = 0.8 })
shot(T.face, T.face + 1.6, "face", function(t, u) S.clock = DUSK made("sand") face(me, "Angry") face(foe, "Calm")
	pose(me, stand(me, G(0, 5.0), (-GR + GF * 0.45).Unit), nil, nil, nil, plus(GUARD, { Waist = rot(-6 + 1.5 * math.sin(t * 7), 0, 0), Neck = rot(6, 8, 0) })) pose(foe, stand(foe, G(0, -5.0), (GR + GF * 0.45).Unit), nil, nil, nil, plus(EASY, { Neck = rot(6, -8, 0) })) staff(G(0, -5.0), (GR + GF * 0.45).Unit)
end, function(t, u) return look(G(lerp(29.5, 28, ease(u / 1.5)), 0, 1.6), G(0, 0, 6.6), 46) end)
-- 4. he strikes the ground: the wave lifts him over the roofs
S.grit(T.rise + 0.22, T.rise + 1.7, G(-1, -7, 0.5), { box = V(16, 1, 14), dust = 60, grain = 520, speed = 1.6, burst = 30, size = 1.3 })
local function lifted(u) local e = ease((u - 0.30) / 1.05) local k = lerp(0.9, 1.75, e) local cf = sea(-10.5, k, -17.5 * (1 - e)) return cf, k, e end
shot(T.rise, T.rise + 1.8, "rise", function(t, u) S.clock = DUSK made("sand") face(foe, "Calm") face(me, "Wide") local cf, k, e = lifted(u) local slam = ease((u - 0.08) / 0.12)
	local p = u < 0.34 and G(0, -5.0) or onCrest(cf, k) p = V(p.X, math.max(0, p.Y), p.Z) local d = (GR + GF * 0.5).Unit
	pose(foe, stand(foe, p + UP * (-0.7 * slam * (1 - ease((u - 0.5) / 0.4))), d), nil, nil, nil, u < 0.6 and { Waist = rot(lerp(12, -34, slam)), Neck = rot(14 * slam), RightHip = rot(50 * slam, 0, 10), LeftHip = rot(6 - 20 * slam, 0, -10), RightKnee = rot(-70 * slam), LeftKnee = rot(-20 * slam) } or plus(EASY, { Neck = rot(-16) }))
	if u < 0.6 then local base = V(p.X, p.Y, p.Z) swung(base + d * lerp(-0.6, 5.2, slam) + UP * lerp(9.6, 0.55, slam), base + d * lerp(1.0, 1.5, slam) + UP * lerp(5.4, 2.5, slam)) else staff(p, d) end
	pose(me, stand(me, G(2.5, 8.6), (-GR + GF * 0.2).Unit), nil, nil, nil, plus(GUARD, { Neck = rot(lerp(6, 34, e), 0, 0), Waist = rot(8 * e) }))
end, function(t, u) local e = ease((u - 0.34) / 1.1) local k = shake(u - 0.20, 2.2) + 0.35 * math.sin(u * 70) * (u > 0.3 and u < 1.4 and 0.35 or 0) return look(G(lerp(20, 33, e), lerp(-1.0, 3.2, e), lerp(1.8, 1.5, e) + 0.2 * k), G(0, lerp(-3.0, 1.2, e), lerp(2.6, 11.6, e) + 0.3 * k), lerp(50, 58, e), 1.4 * k) end)
-- 5. his eyes, and the shadow that covers him
shot(T.eyes, T.eyes + 0.8, "eyes", function(t, u) S.clock = DUSK made("sand") face(me, "Angry") sea(-8.0, 1.75) pose(foe, C(0, -400, 0)) local e = ease(u / 0.5)
	pose(me, stand(me, G(0, 5.0), (GF - GR * 0.35).Unit), nil, nil, nil, plus(GUARD, { Neck = rot(lerp(14, 2, e), -6, 0), Waist = rot(-8 * e) })) game.Lighting.ExposureCompensation = (S.expo or 0) - 0.5 * e
end, function(t, u) return look(G(lerp(7.6, 6.6, ease(u / 0.8)), 4.6, 4.5), G(0, 5.0, 4.75), 40) end)
-- 6. he runs up the wave itself
S.grit(T.run, T.run + 2.0, G(-1, 2, 0.4), { box = V(14, 0.6, 12), dust = 40, grain = 380, speed = 1.4, size = 1.2 })
local function big(t) local u = t - T.run return -10.5 + 1.7 * u, 1.75 + 0.06 * u end
shot(T.run, T.run + 2.0, "run", function(t, u) S.clock = DUSK made("sand") face(me, "Angry") face(foe, u > 1.1 and "Shock" or "Calm") local r, k = big(t) local cf = sea(r, k) pose(foe, stand(foe, onCrest(cf, k), (GR + GF * 0.5).Unit), nil, nil, nil, u > 1.1 and { Waist = rot(-20), Neck = rot(-24), Left = rot(60, 0, -40), LeftElbow = rot(40), RightHip = rot(30, 0, 12), LeftHip = rot(10, 0, -12), RightKnee = rot(-40) } or plus(EASY, { Neck = rot(-20) })) staff(onCrest(cf, k), (GR + GF * 0.5).Unit)
	if u < 0.42 then pose(me, stand(me, G(-1 + 1.0 * -1 + 2, lerp(8.0, r + 6.5 * k, u / 0.42)), (-GR + GF * 0.12).Unit), clip("Copycat.Sprint", (t * 1.25) % 0.5))
	elseif u < 1.18 then local p, along, out = climb(cf, k, (u - 0.42) / 0.76) pose(me, feet(p, along, out), clip("Lion.Parkour.WallRun", (t * 1.6) % 0.5))
	else local q = clamp((u - 1.18) / 0.75) local p0 = climb(cf, k, 0.99) local p = p0 + GR * lerp(1.5, 9.5, q) + UP * (1.5 + 8.5 * q - 3.6 * q * q) pose(me, CFrame.lookAt(p, p + (-GR + GF * 0.4)) * A(rad(150 - 360 * ease(q)), 0, 0), clip("Copycat.AirFlip", clamp(q * 0.5, 0, 0.4))) end
end, function(t, u) local e = ease((u - 0.3) / 1.1) return look(G(lerp(33, 35, e), 2.0, lerp(1.6, 4.0, e)), G(0, lerp(1.4, 1.6, e), lerp(9.6, 12.2, e)), 56, -2 * e) end)
S.grit(T.run + 1.16, T.run + 1.24, function() local r, k = big(T.run + 1.18) return (climb(CFrame.lookAt(G(-1, r, 0), G(-1, r + 5, 0)), k, 0.99)) end, { burst = 34, box = V(4, 2, 4), speed = 2.2, size = 1.4 })
-- 7. in the air: his signs, and the fire
shot(T.air, T.air + 1.2, "air", function(t, u) S.clock = DUSK made("sand") face(me, "Angry") sea(-9.5, 1.9) pose(foe, C(0, -400, 0)) local p = G(2, 6.0, 20.5 + 1.0 * math.sin(u * 1.6)) local d = (-GR * 0.90 + GF * 0.44).Unit local breath = u > 0.62
	pose(me, CFrame.lookAt(p, p + d) * A(rad(-14 + 10 * u), 0, rad(8 - 10 * u)), nil, nil, nil, plus(breath and { Right = rot(78, 0, -26), RightElbow = rot(104), Left = rot(30, 0, -50), LeftElbow = rot(50) } or S.sign(t, 0.10), { Waist = rot(breath and lerp(10, -10, ease((u - 0.95) / 0.15)) or -6), Neck = rot(breath and 6 or 8), RightHip = rot(60, 0, 10), RightKnee = rot(-90), LeftHip = rot(14, 0, -10), LeftKnee = rot(-60) }))
	local h = S.at(me, "Head") local g = ease((u - 0.66) / 0.4) if g > 0 then ball(CFrame.lookAt(h.Position + d * (1.3 + 3.9 * g) - UP * 0.35, h.Position + d * 12 - UP * 0.35), 0.12 + 1.10 * g, t) else ball(nil) end
end, function(t, u) return look(G(lerp(11.0, 16.5, ease(u / 1.1)), lerp(4.6, 3.0, ease(u)), 18.8), G(2, lerp(5.8, 3.4, ease((u - 0.55) / 0.4)), 21.5), 50, -4) end)
-- 8. down into the hollow of the wave
shot(T.hit, T.hit + 1.0, "hit", function(t, u) S.clock = DUSK face(me, "Angry") face(foe, "Shock") local cf = sea(-7.2, 1.88) local k = 1.88 pose(foe, stand(foe, onCrest(cf, k), (GR + GF * 0.5).Unit), nil, nil, nil, { Waist = rot(-24), Neck = rot(-24), Left = rot(60, 0, -40), LeftElbow = rot(40), RightHip = rot(30, 0, 12), LeftHip = rot(10, 0, -12), RightKnee = rot(-40) }) staff(onCrest(cf, k), (GR + GF * 0.5).Unit)
	local from, to = G(1, 7.0, 21.5), (cf * C(0.6, 4.2 * k, -2.6 * k)).Position local e = clamp(u / 0.36) local p = from:Lerp(to, e ^ 1.3) pose(me, CFrame.lookAt(from + UP * 1.4 - UP * 3 * u, to) * A(rad(20), 0, 0), nil, nil, nil, { Right = rot(78, 0, -26), RightElbow = rot(104), Left = rot(20, 0, -70), RightHip = rot(60, 0, 10), RightKnee = rot(-90), LeftHip = rot(10, 0, -10), LeftKnee = rot(-60) })
	if e < 1 then made("sand") ball(CFrame.lookAt(p, to + (to - from)), lerp(1.7, 3.0, e), t) else ball(nil) made("hot", ease((u - 0.36) / 0.5)) end
end, function(t, u) local k = shake(u - 0.36, 3.2) return look(G(36, 1.5, 3.4 + 0.3 * k), G(0, 0.8, 12.0 + 0.5 * k), 56, 2 * k) end)
S.grit(T.hit + 0.36, T.hit + 0.46, G(1, -2, 8), { box = V(6, 8, 6), burst = 40, speed = 2.6, size = 1.6 })
-- 9. silence: the sand is glass
shot(T.glass, T.glass + 1.4, "glass", function(t, u) S.clock = DUSK ball(nil) local hot = 1 - ease(u / 0.34) if hot > 0.4 then made("hot", 1 - hot) else made("glass") end local cf = sea(-7.2, 1.88) local k = 1.88 face(foe, "Shock") local slip = ease((u - 0.85) / 0.2) * 9 * math.sin(u * 34)
	pose(foe, stand(foe, onCrest(cf, k), (GR + GF * 0.7).Unit), nil, nil, nil, { Waist = rot(-30), Neck = rot(-34 + 30 * ease((u - 0.95) / 0.15), 0, 0), Right = rot(70, 0, 60 + slip), Left = rot(70, 0, -60 + slip), RightElbow = rot(20), LeftElbow = rot(20), RightHip = rot(10 + slip, 0, 14), LeftHip = rot(10 - slip, 0, -14), RightKnee = rot(-30), LeftKnee = rot(-30) }) staff(onCrest(cf, k), (GR + GF * 0.7).Unit)
	local l = ease(u / 0.22) pose(me, stand(me, G(1.5, 8.2, 6 * (1 - l) - 1.2 * l * (1 - ease((u - 0.8) / 0.3))), (-GR + GF * 0.3).Unit), nil, nil, nil, { Waist = rot(-26), Neck = rot(24), RightHip = rot(80, 0, 10), RightKnee = rot(-90), LeftHip = rot(20, 0, -10), LeftKnee = rot(-90), Right = rot(40, 0, 20), RightElbow = rot(30), Left = rot(-20, 0, -40), LeftElbow = rot(30) }) face(me, "Angry")
end, function(t, u) return look(G(lerp(34, 32, ease(u / 1.2)), lerp(2.0, 1.2, ease(u)), 2.6), G(0, 0.6, 11.4), 56) end)
-- 10. the fist
local FOOT = (function() local cf = CFrame.lookAt(G(-1, -7.2), G(-1, 0)) return (cf * C(1.4, 2.5, -6.2)).Position end)()
local SHARDS = {} do local rn = Random.new(77) for i = 1, 90 do local o = prop("Shard" .. (i % 4 + 1), rn:NextNumber(0.6, 1.9)) for _, q in o.list do q.p.Color, q.p.Transparency, q.p.Reflectance = Color3.fromRGB(226, 255, 244), 0.2, 0.25 end
	local a = rn:NextNumber() local z, y = lerp(-7, 5, a), rn:NextNumber(0.4, 9.4) * (1 - 0.45 * math.abs(a - 0.4)) SHARDS[i] = { o = o, p = V(rn:NextNumber(-6, 6), y, z), v = V(rn:NextNumber(-7, 7), rn:NextNumber(2, 13), rn:NextNumber(-16, -2)), w = rn:NextNumber(2, 7), a = rn:NextNumber(0, 6) } end end
local BREAK = 1.12
table.insert(S.fx, function(now) local e = now - (T.blow + BREAK) local cf = CFrame.lookAt(G(-1, -7.2), G(-1, 0)) for _, q in SHARDS do if e < 0 or now > T.fist + 1.7 then if q.on ~= false then q.on = false q.o.set(nil) end else q.on = true local s = e < 0.5 and e * 0.45 or 0.225 + (e - 0.5) local p = cf * (q.p * 1.88) + cf:VectorToWorldSpace(q.v) * s - UP * (20 * s * s) p = V(p.X, math.max(0.15, p.Y), p.Z) if now >= T.fist and ((p - G(0, 0)):Dot(GF) > 2.2 or p.Y > 0.6) then p = V(0, -300, 0) end q.o.set(C(p) * A(q.a + (p.Y > 0.2 and s * q.w or 0), q.a * 2, s * q.w * 0.6)) end end end)
shot(T.blow, T.blow + 2.2, "blow", function(t, u) S.clock = DUSK local cf = CFrame.lookAt(G(-1, -7.2), G(-1, 0)) local k = 1.88 local w, h = ease((u - 0.10) / 0.35), ease((u - 0.56) / 0.07) face(me, "Angry") face(foe, "Shock") local gone = u - BREAK
	made("glass") wave.set(gone < 0 and cf or nil, k) web.set(gone < 0 and h >= 1 and CFrame.lookAt(FOOT + GR * 0.35, FOOT + GR * 6 + UP * 1.5) or nil, lerp(0.35, 1.7, ease((u - 0.63) / 0.4)))
	local x = FOOT:Dot(GR) - G(0, 0):Dot(GR) pose(me, stand(me, G(0.4, x + lerp(4.8, 2.75, h), 0.15), (-GR + GF * 0.42).Unit), nil, nil, nil, { Waist = rot(lerp(-4, -18, h), lerp(-34 * w, 30, h), 0), Neck = rot(8, lerp(26, -22, h), 0), Right = rot(lerp(20, 66, h), 0, 8), RightElbow = rot(lerp(120, 4, h)), Left = rot(lerp(66, -20, h), 0, -20), LeftElbow = rot(96), RightHip = rot(lerp(-14, -34, h), 0, 8), LeftHip = rot(lerp(26, 52, h), 0, -6), LeftKnee = rot(lerp(-30, -58, h)), RightKnee = rot(-10) })
	local fy = gone < 0 and onCrest(cf, k).Y or math.max(0, onCrest(cf, k).Y - 34 * math.max(0, gone - 0.22) ^ 2) local p = onCrest(cf, k) pose(foe, C(V(p.X, fy + 3, p.Z)) * CFrame.lookAt(V(0, 0, 0), GR + GF * 0.5) * A(rad(gone > 0.22 and -14 or 0), 0, 0), nil, nil, nil, { Right = rot(120, 0, 50), Left = rot(120, 0, -50), RightElbow = rot(30), LeftElbow = rot(30), RightHip = rot(50, 0, 12), LeftHip = rot(20, 0, -12), RightKnee = rot(-40), LeftKnee = rot(-20) })
	if gone < 0 then staff(p, (GR + GF * 0.5).Unit) else local r = p + UP * (6 + 26 * gone) + GR * 2 * gone rake.set(CFrame.lookAt(r, r + UP) * A(gone * 9, 0, 0)) end
end, function(t, u) local k = shake(u - 0.62, 1.6) + shake(u - BREAK, 3) local e = ease((u - BREAK + 0.05) / 0.3) return look(G(lerp(17, 31, e), lerp(3.6, 2.2, e), lerp(2.6, 2.4, e) + 0.2 * k), G(0, lerp(0.6, 0.4, e), lerp(5.6, 10.2, e) + 0.4 * k), lerp(54, 56, e), 1.8 * k) end)
-- 11. the fist stops before his face
S.grit(T.fist + 0.10, T.fist + 0.30, G(1.2, -0.5, 2.8), { box = V(1, 2, 2), dust = 60, grain = 300, speed = 2.4, burst = 10 })
local BONK = 1.32
shot(T.fist, T.nxt, "fist", function(t, u) S.clock = DUSK made("sand") local h = ease((u - 0.02) / 0.08) local safe = ease((u - 0.62) / 0.25) local hit = clamp((u - BONK) / 0.30) local out = ease((u - BONK - 0.12) / 0.34)
	face(foe, (u < 0.7 or u > BONK) and "Shock" or "Calm") face(me, u < 0.7 and "Angry" or u < BONK and "None" or "Wide")
	pose(foe, stand(foe, G(0, -2.2 - 1.2 * out, -1.75 - 0.55 * out), (GR + GF * 0.55).Unit) * A(rad(74 * out), 0, 0), nil, nil, nil, { Waist = rot(lerp(10, 4, safe) - 8 * math.sin(hit * 3.14)), Neck = rot(lerp(14, 2, safe) - 34 * math.sin(math.min(1, hit * 1.4) * 3.14), 0, 0), Right = rot(-40, 0, 24 + 50 * out), RightElbow = rot(10), Left = rot(-40, 0, -24 - 50 * out), LeftElbow = rot(10), RightHip = rot(84, 0, 10), LeftHip = rot(76, 0, -14), RightKnee = rot(-20), LeftKnee = rot(-34) })
	local back = ease((u - 0.70) / 0.3) pose(me, stand(me, G(0, lerp(4.2, 2.0, h) + 0.5 * back), (-GR + GF * 0.5).Unit), nil, nil, nil, { Waist = rot(lerp(-22, 0, back), 14 * (1 - back), 0), Neck = rot(10, -10, 0), Left = rot(-20 * (1 - back), 0, -14), LeftElbow = rot(lerp(90, 20, back)), RightHip = rot(-30 * (1 - back), 0, 8), LeftHip = rot(46 * (1 - back), 0, -6), LeftKnee = rot(-56 * (1 - back)), RightKnee = rot(-10), Right = rot(lerp(70, 6, back), 0, 8 * back), RightElbow = rot(lerp(4, 16, back)) })
	local hd = S.at(foe, "Head").Position if back <= 0 then S.reach(me, "R", hd + GR * 1.35 + GF * 0.55 + UP * 0.1, { 70, 0, 0, 10 }) end
	local top = G(0.2, -2.3, 5.1) if u < BONK then local e = (BONK - u) rake.set(e < 0.42 and CFrame.lookAt(top + UP * (58 * e), top + UP * (58 * e) - GF) * A(0, 0, rad(200 * e)) or nil) else local e = u - BONK local r = top + GR * 2.6 * e * 1.4 + UP * (5.5 * e - 17 * e * e) r = V(r.X, math.max(0.35, r.Y), r.Z) rake.set(CFrame.lookAt(r, r - GF) * A(0, 0, rad(-250 * math.min(e, 0.62)))) end
end, function(t, u) local k = shake(u - 0.10, 1.2) + shake(u - BONK, 1.6) local w = ease((u - 0.75) / 0.4) return look(G(lerp(12.6, 20.0, w), lerp(0, -0.6, w), 3.0 + 0.1 * k), G(0, lerp(0, -0.9, w), lerp(3.5, 4.7, w) + 0.2 * k), 48, 1.2 * k) end)
S.grit(T.fist + BONK + 0.4, T.fist + BONK + 0.46, G(0.4, -4.2, 0.5), { burst = 10, box = V(3, 0.4, 3), grain = 60 })
-- 12. there are other clans
shot(T.nxt, T.stop, "next", function(t, u) S.clock = DUSK
	for i, a in { tide, storm } do local s = i == 1 and 1 or -1 local e = u - (i == 1 and 0.20 or 0.34) face(a, "Calm") if e < -0.16 then a.root.CFrame = C(0, -400, 0) else local y = e < 0 and -e * 70 or 0 local dip = e > 0 and math.exp(-e * 9) or 1
		pose(a, stand(a, H(0, 2.05 * s, y - 0.62 - 0.75 * dip), (HF - HR * 0.18 * s).Unit), nil, nil, nil, e < 0.16 and { Waist = rot(-20 * dip), Neck = rot(14 * dip), Right = rot(30, 0, 40), Left = rot(30, 0, -40), RightElbow = rot(40), LeftElbow = rot(40), RightHip = rot(50 * dip, 0, 12), LeftHip = rot(50 * dip, 0, -12), RightKnee = rot(-80 * dip), LeftKnee = rot(-80 * dip) }
			or plus(HANG, { Neck = rot(-8 + 2 * math.sin(t * 3 + i), 0, 0), Waist = rot(1.5 * math.sin(t * 4 + i * 2), 0, 0) })) end end
end, function(t, u) local k = shake(u - 0.20, 1.0) + shake(u - 0.34, 1.2) local z = ease((u - 0.5) / 1.4) return look(H(lerp(17.0, 14.0, z), 0.2 * k, lerp(4.4, 3.6, z)), H(0, 0, lerp(3.2, 3.6, z) + 0.3 * k), 48, 1.6 * k) end)
S.grit(T.nxt + 0.20, T.nxt + 0.28, H(0.4, 2.05, -0.2), { burst = 8, box = V(2, 0.4, 2), grain = 60 }) S.grit(T.nxt + 0.34, T.nxt + 0.42, H(0.4, -2.05, -0.2), { burst = 8, box = V(2, 0.4, 2), grain = 60 })
return S.go(T.stop)
