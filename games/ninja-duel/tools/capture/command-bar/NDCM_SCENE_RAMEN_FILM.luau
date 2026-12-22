-- ================================================================ « 1V1 FOR THE LAST RAMEN. » : the film's shots
local function site(O, F) F = F.Unit local RT = V(-F.Z, 0, F.X) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end   -- r > 0: left of the picture
local K, KF, KR = site(V(0, 0, -2092), V(0, 0, 1))          -- the main street, the cart
local N, NF, NR = site(V(-318, 0, -2107), V(1, 0, 0))       -- the west residences
local M, MF, MR = site(V(212, 0, -2291), V(-1, 0, 0))       -- the market lane
local W, WF, WR = site(V(487, 68.2, -2186), V(33, 0, 36))   -- the water tower's roof
local RZ, RY = -2136, 41.2                                  -- a roof's ridge, along x
S.clock = 14.6
local me, foe, burnt, gran = S.ours(), S.rival(), S.rival(), S.actor("granny", 0.88) me.m.Name, burnt.m.Name = "me", "burnt"
S.all = { me, foe, burnt, gran }
for _, a in { foe, burnt } do for _, p in a.hilt do p.Transparency = 1 end for _, p in a.m:GetDescendants() do if p.Name == "UpperTorso_Sheath_0" then p.Transparency = 1 end end end
for _, a in { foe, burnt } do for _, n in { "AvWide", "AvYell" } do local w = a.gear[n] and a.gear[n]:FindFirstChildOfClass("Weld") if w then w.C0 = w.C0 + V(0, 0.11, -0.03) end end end      -- his eyes over the mask
do -- roasted: everything the colour of soot
	local bc = burnt.m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
	for _, x in burnt.m:GetDescendants() do
		if x:IsA("SurfaceAppearance") then x.Color = Color3.fromRGB(34, 30, 32) elseif x:IsA("Decal") then x.Transparency = 1
		elseif x:IsA("BasePart") and not string.find(x.Name, "^Av") then x.Color = Color3.fromRGB(44, 39, 41) if x:IsA("MeshPart") then pcall(function() x.TextureID = "" end) x.Material = Enum.Material.SmoothPlastic end end
	end
end
local bowl, empty, cart, stool, c1, c2, stick = prop("Bowl").ink(), prop("Empty").ink(), prop("Cart").ink(), prop("Stool").ink(), prop("Crater"), prop("Crater"), prop("Sticks").ink()
S.props = { bowl, empty, cart, stool, c1, c2, stick }
local T = { grab = 0, steal = 3, roast = 5, roof = 7, tower = 9, fall = 12, gran = 14, stop = 19.4 } S.T = T
local function up(a, y) return at(a, "Head").Position + UP * (y or 1.26) end                                  -- on top of the hair
local function onHead(a, t, k) local w = (k or 1) * 5 bowl.set(C(up(a)) * rot(w * math.sin(t * 13), 0, w * math.sin(t * 9 + 1))) end
-- steam: small puffs that rise and go
local st = {} for i = 1, 5 do st[i] = prop("Puff") for _, q in st[i].list do q.p.Transparency = 0.35 q.p.CastShadow = false end end
local function steam(t, p, k) for i, o in st do local e = (t * 0.9 + i * 0.2) % 1 if not p then o.set(nil) else o.set(C(p + V(0.32 * math.sin(i * 2.1 + e * 3), 0.55 + 1.5 * e, 0.28 * math.cos(i * 3.3 + e * 2))) * A(i, e, i), (k or 1) * 0.30 * math.sin(math.pi * math.min(1, e * 1.15)) + 0.01) end end end
local function plus(a, b) local o = table.clone(a) for k, v in b do o[k] = v end return o end
local LEGS = { RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
-- 1. two hands on the last bowl
shot(T.grab, T.grab + 2.4, "grab", function(t, u)
	local g, h = ease(u / 0.16), ease((u - 0.52) / 0.12) local jerk = u > 0.80 and math.sin((u - 0.80) * 21) * math.min(1, (u - 0.80) * 2) or 0
	local fly = clamp((u - 1.62) / 0.34) face(me, h > 0.5 and "Angry" or "None") face(foe, "Angry")
	cart.set(C(K(0, 0)))
	local r = 0.38 * jerk * (1 - ease((u - 1.56) / 0.06))
	local b = K(0.35, r, 3.33)
	for i, a in { me, foe } do local s = i == 1 and 1 or -1
		local lean = (i == 1 and -jerk or jerk) * 5
		local down = i == 1 and ease((u - 1.60) / 0.10) or 0
		pose(a, stand(a, K(-2.35, 1.72 * s, -0.10), (KF - KR * 0.30 * s).Unit), nil, nil, nil, { Waist = rot(-13 + 8 * down, 0, lean), Neck = rot(lerp(-10, 4, h) + 14 * (i == 1 and fly or 0), 50 * h * s, 0), Right = rot(12, 0, 16), RightElbow = rot(30), Left = rot(12, 0, -16), LeftElbow = rot(30), RightHip = rot(4, 0, 5), LeftHip = rot(4, 0, -5) })
		if i == 2 or fly <= 0 then S.reach(a, i == 1 and "L" or "R", b + KR * 0.80 * s * lerp(1.9, 1, g) + KF * -0.1, { 70, 0, i == 1 and -10 or 10, 24 }) else a.j.Left.C0 = a.rest.Left * rot(lerp(80, 40, fly), 0, -30) end
	end
	if fly > 0 then local p = b:Lerp(up(me), fly) + UP * 2.2 * math.sin(math.pi * fly) if fly >= 1 then p = up(me) - UP * 0.12 * math.exp(-(u - 1.96) * 12) end bowl.set(C(p) * rot(0, 0, 14 * math.sin(math.pi * fly)))
	else bowl.set(C(b) * rot(0, 0, -7 * jerk)) end
	steam(t, b, fly > 0 and 0.01 or 1)
end, function(t, u) local z = ease((u - 0.5) / 0.9) local k = shake(u - 0.16, 0.5) return look(K(lerp(8.2, 7.3, z), 0, 5.3 + 0.2 * k), K(-1.5, 0, lerp(4.35, 4.75, z) + 0.15 * k), 58, k) end)
-- 2. proud, then robbed from above
shot(T.steal, T.steal + 1.7, "steal", function(t, u)
	local grab, off = ease((u - 0.30) / 0.14), ease((u - 0.56) / 0.18) local feel = ease((u - 0.86) / 0.16) local mad = u > 1.16
	face(me, mad and "Angry" or feel > 0.5 and "Wide" or "None")
	pose(me, stand(me, N(0, 0), NF), nil, nil, nil, plus(LEGS, { Waist = rot(4 - 6 * feel, 0, 0), Neck = rot(lerp(8, 26, feel) - (mad and 10 or 0), 0, 0), Right = rot(34, 0, -36), RightElbow = rot(98), Left = rot(34, 0, 36), LeftElbow = rot(98) }))
	if feel > 0 then local pat = math.abs(math.sin(u * 13)) * 0.45 me.j.Right.C0 = me.rest.Right * rot(lerp(34, -8, feel), 0, lerp(-36, 128 + 10 * pat, feel)) me.j.RightElbow.C0 = me.rest.RightElbow * rot(lerp(98, 20, feel)) S.reach(me, "R", N(0.9, 1.0, 3.6):Lerp(at(me, "Head").Position + NR * 0.62 + NF * 0.10 + UP * (1.18 + pat), feel), { 0, -60, 130, 70 }) end
	local y = lerp(lerp(16.4, 11.6, grab), 18.6, off)                                                             -- he hangs head down
	face(foe, "Angry") local p = N(-0.2, 0, y) pose(foe, CFrame.lookAt(p, p + NF) * A(0, 0, math.pi), nil, nil, nil, { Neck = rot(14), Right = rot(150, 0, 8), RightElbow = rot(10), Left = rot(150, 0, -8), LeftElbow = rot(10), RightHip = rot(30, 0, 14), LeftHip = rot(30, 0, -14), RightKnee = rot(-90), LeftKnee = rot(-90) })
	local b = up(me):Lerp(up(me) + UP * 7, off) bowl.set(C(b))
	for _, q in { { "R", -1 }, { "L", 1 } } do S.reach(foe, q[1], b + NR * 0.86 * q[2] + NF * 0.15 + UP * lerp(2.4, 0.15, grab), { 165, 0, -6 * q[2], 10 }) end
	steam(t, b, 0.8)
end, function(t, u) return look(N(lerp(12.6, 11.8, ease(u / 1.6)), 0.3, 4.6), N(0, 0, 5.2), 54) end)
-- 3. roasted. The soup is warm now
shot(T.roast, T.roast + 1.7, "roast", function(t, u)
	face(burnt, "Wide") local j = 1.2 * math.sin(t * 34) * math.max(0, 1 - u * 1.2) local th = ease((u - 0.62) / 0.16)
	pose(burnt, stand(burnt, M(0, 0), MF), nil, nil, nil, plus(LEGS, { Waist = rot(2, 0, j), Neck = rot(2, 0, -j), Right = rot(10 + 3 * j, 0, lerp(56, 34, th)), RightElbow = rot(16), Left = rot(10 - 3 * j, 0, lerp(-56, -34, th)), LeftElbow = rot(16) }))
	onHead(burnt, t, 0.4) steam(t * 1.8, up(burnt), 1.5)
end, function(t, u) return look(M(lerp(12.0, 11.2, ease(u / 1.5)), 0, 4.6), M(0, 0, 5.2), 50) end)
S.smoke(T.roast - 0.28, function() return M(-0.3, 0, 3.6) end, 2.0, 12, 0.85, 31) S.smoke(T.roast + 0.30, function() return M(0.3, 0.8, 5.4) end, 0.45, 4, 0.7, 32) S.smoke(T.roast + 0.66, function() return M(0.2, -0.8, 5.6) end, 0.4, 4, 0.7, 33)
-- 4. over the roofs
shot(T.roof, T.roof + 1.5, "roof", function(t, u)
	local x = 121 + 21 * u
	face(foe, "Angry") face(me, "Angry")
	pose(foe, stand(foe, V(x + 5.2, RY, RZ), V(1, 0, 0.30)), clip("Lion.Run.F", (t * 1.15) % 0.55), { Neck = rot(0, 24 * math.sin(u * 5), 0) })
	pose(me, stand(me, V(x - 0.6, RY, RZ), V(1, 0, 0.22)), clip("Copycat.Sprint", (t * 1.1) % 0.5)) S.reach(me, "R", V(x + 2.3, RY + 4.8, RZ + 0.9), { 84, 0, 0, 10 }) S.reach(me, "L", V(x + 2.3, RY + 5.0, RZ - 0.7), { 84, 0, 0, 10 })
	onHead(foe, t, 1.6) steam(t, up(foe) - V(0.9, 0.1, 0), 0.8)
end, function(t, u) local x = 121 + 21 * u return look(V(x + 17.5, RY + 5.6, RZ + 9.0), V(x + 3.4, RY + 3.7, RZ + 0.4), 47) end)
-- 5. on top of the village: one blow each, and the bowl leaves
local function cone(r) return -0.30 * math.abs(r) end
S.cone = cone
shot(T.tower, T.tower + 2.3, "tower", function(t, u)
	local run, e = clamp((u - 0.06) / 0.34), u - 0.42 local r = lerp(5.9, 1.95, run) local lookup, dn, eye = ease((e - 0.46) / 0.12), ease((e - 1.06) / 0.10), ease((e - 1.34) / 0.12)
	for i, a in { me, foe } do local s = i == 1 and 1 or -1 local d = -WR * s
		local q = W(0, r * s, cone(r))
		face(a, eye > 0.5 and "Yell" or lookup > 0.5 and "Wide" or "Angry")
		if e < 0 then pose(a, stand(a, q, (d + WF * 0.2).Unit), clip(i == 1 and "Copycat.Sprint" or "Lion.Run.F", (t * 1.1 + i * 0.2) % 0.5)) if i == 2 then onHead(foe, t, 1.4) steam(t, nil) end
		else
			local j = 1.6 * math.sin(t * 70) * math.exp(-e * 5) + 2.2 * math.sin(t * 44 + i) * eye local rel = lookup
			pose(a, stand(a, q - UP * 0.35 * (1 - rel), (d + WF * lerp(0.34, 0.95, rel)).Unit), nil, nil, nil, { Waist = rot(lerp(-14, 4, rel), lerp(i == 1 and 20 or -20, 0, rel), j), Neck = rot(lerp(6, 30, rel) - 62 * dn + 34 * eye + 3 * math.sin(t * 38 + i) * eye, (10 * rel - 8 * dn + 16 * eye) * s, 0), Right = rot(lerp(-30, 10, rel), 0, 24), RightElbow = rot(lerp(90, 20, rel)), Left = rot(lerp(-30, 10, rel), 0, -24), LeftElbow = rot(lerp(90, 20, rel)), RightHip = rot(lerp(i == 1 and 52 or -30, 6, rel), 0, 7), LeftHip = rot(lerp(i == 1 and -30 or 52, 6, rel), 0, -7), RightKnee = rot(lerp(i == 1 and -58 or -18, -6, rel)), LeftKnee = rot(lerp(i == 1 and -18 or -58, -6, rel)) })
			if rel < 1 then S.reach(a, i == 1 and "L" or "R", W(0.3, 0.16 * s, 3.9 + cone(2)):Lerp(W(1.2, 2.4 * s, 2.6), rel), { 84, 0, 0, 8 }) end
		end
	end
	if e >= 0 then
		if e < 0.95 then bowl.set(C(W(0.2, -1.9 * math.max(0, 1 - e * 3), 6.4 + 40 * e)) * rot(200 * e, 0, 60 * e)) else local v = e - 0.95 bowl.set(C(W(3.4, 0.1, 14 - 26 * v - 40 * v * v)) * rot(20 * math.sin(v * 9), 0, 160 * v)) end
		steam(t, nil)
	end
end, function(t, u) local k = shake(u - 0.42, 2.2, 62) local z = ease((u - 0.8) / 0.6) return look(W(lerp(17.0, 14.6, z), 0.3 * k, lerp(5.6, 5.0, z) + 0.4 * k), W(0, 0, lerp(3.5, 3.9, z) + 0.4 * k), 52, 2.4 * k) end)
S.power(T.tower + 0.42, "Lightning", W(0.4, 0, 3.6), WR) S.power(T.tower + 0.44, "Wind", W(0.4, 0, 3.4), -WR)
for i = -1, 1, 2 do S.smoke(T.tower + 0.42, W(-0.2, 3.4 * i, -0.6), 1.3, 6, 0.6, 51 + i) end
-- 6. after it, from the sky
local cl = {} for i = 1, 9 do cl[i] = prop("Puff") for _, q in cl[i].list do q.p.CastShadow = false end end
shot(T.fall, T.fall + 1.6, "fall", function(t, u) local cam = S.fallcam(t, u)
	for i, a in { me, foe } do local s = i == 1 and -1 or 1 face(a, i == 1 and "Yell" or "Wide")
		local p = V(2.40 * s + 0.12 * math.sin(t * 11 + i), 1.15 + 0.22 * math.sin(t * 7 + i * 2), -8.6 + 0.5 * ease(u)) local U = V(-0.46 * s, -0.30, 0.84).Unit local B = V(0, -1, 0) B = (B - U * B:Dot(U)).Unit
		local cf = cam * CFrame.fromMatrix(p, U:Cross(-B), U, -B)
		pose(a, cf, nil, nil, nil, { Waist = rot(14 + 4 * math.sin(t * 17 + i)), Neck = rot(46, 14 * s, 5 * math.sin(t * 23 + i)), RightHip = rot(-14 + 24 * math.sin(t * 15 + i), 0, 12), LeftHip = rot(-14 - 24 * math.sin(t * 15 + i), 0, -12), RightKnee = rot(-40 - 26 * math.sin(t * 15)), LeftKnee = rot(-40 + 26 * math.sin(t * 15)) })
		local b = cam * V(0.05 * math.sin(t * 9), -1.55, -5.6) local w = 0.22 * math.sin(t * 27 + i) S.reach(a, s < 0 and "L" or "R", b + cam.RightVector * (s * 1.05 + w * 0.5) + UP * (0.55 + w), { 150, 0, 0, 14 }) S.reach(a, s < 0 and "R" or "L", b + cam.RightVector * s * 1.9 + UP * (1.0 - w), { 150, 0, 0, 20 })
	end
	bowl.set(cam * C(0.05 * math.sin(t * 9), -1.62, -5.5) * rot(52 + 5 * math.sin(t * 6), 0, 9 * math.sin(t * 5)) * C(0, 0, 0))
	for i, o in cl do local e = (u * 1.5 + i * 0.37) % 1 local x = (i % 2 == 0 and 1 or -1) * (4.4 + 3.0 * ((i * 0.61) % 1)) o.set(cam * C(x, lerp(-20, 26, e), -26 - (i % 3) * 5) * A(i, i, 0), 1.5 + 1.2 * ((i * 0.37) % 1)) end
end, function(t, u) return S.fallcam(t, u), 62 end)
function S.fallcam(t, u) local p = W(27, 0, 34 - 46 * u) local s = 0.10 * math.sin(t * 47) return CFrame.lookAt(p, p - WF * 10 + UP * (7.4 + s)) * A(0, 0, rad(1.4 * math.sin(t * 31))) end
-- 7. the old lady was hungry
local LAND, A1, A2, EAT, DONE, OUT = 0.30, 0.58, 0.70, 1.55, 2.55, 3.35 S.G = { LAND, A1, A2, EAT, DONE, OUT }
local SPOT = { K(-0.9, 2.95), K(-0.9, -2.95) }
shot(T.gran, T.stop, "granny", function(t, u)
	cart.set(C(K(-6.2, 0))) stool.set(C(K(0, 0)), 0.94)
	local hit = u - LAND local calm = ease((u - 1.0) / 0.2) local eat = u >= EAT and u < DONE - 0.1 local q = (u - EAT) / 0.42 local bite = eat and 0.5 - 0.5 * math.cos(2 * math.pi * (q % 1)) or 0
	local done = ease((u - DONE) / 0.18)
	face(gran, "Happy")
	local lk = u > 0.62 and u < EAT and 34 * ease((u - 0.84) / 0.12) - 68 * ease((u - 1.14) / 0.14) + 34 * ease((u - 1.42) / 0.12) or 0
	local sit = K(0, 0, 2.36) pose(gran, CFrame.lookAt(sit, sit + KF), nil, nil, nil, plus(S.SIT, { Waist = rot(-3 - 5 * bite, 0, 0), Neck = rot(-4 - 12 * calm * (1 - done) + 6 * done - 5 * bite, lk, 0) }))
	local by = lerp(3.05, 3.25, done) - (hit > 0 and 0.34 * math.exp(-hit * 11) * math.cos(hit * 26) or 0) local b = K(1.30, 0, by) if hit < 0 then b = K(1.30, 0, 3.05 - hit * 62) end
	local cf = C(b) * rot(lerp(12, 74, done), 0, 0)
	if u < DONE then bowl.set(cf) empty.set(nil) else bowl.set(nil) empty.set(cf) end
	local hold = K(1.30, 0, hit < 0 and 2.75 or by) S.reach(gran, "L", hold - KR * 0.66 + KF * -0.12, { 50, 0, 6, 60 })
	if eat then local h = (hold - KR * -0.2 + UP * 0.9 + KF * -0.1):Lerp(at(gran, "Head").Position + KF * 1.15 - UP * 0.62 + KR * 0.35, bite) S.reach(gran, "R", h, { 60, 0, -6, 90 }) local hd = at(gran, "RightHand") stick.set(CFrame.lookAt(h + KF * 0.1, h - KR * 0.75 + UP * lerp(-0.5, 0.05, bite) + KF * 0.12), 0.8)
	else S.reach(gran, "R", hold + KR * 0.66 + KF * -0.12, { 50, 0, -6, 60 }) stick.set(nil) end
	steam(t, hit > 0 and u < DONE and b or nil, 0.8)
	for i, a in { me, foe } do local h = u - (i == 1 and A1 or A2) local c = i == 1 and c1 or c2 local p, s = SPOT[i], i == 1 and 1 or -1 local o = u - OUT - 0.10 * i
		if h < -0.12 then a.root.CFrame = AWAY c.set(nil)
		elseif o < 0 then
			local y = h < 0 and 1.55 - h * 90 or 1.55 local tw = h > 0 and 16 * math.exp(-h * 5) * math.sin(h * 46) or 0 local kick = h > 0.9 and 12 * math.max(0, math.sin((h - 0.9) * 9 + i * 2)) or 0
			face(a, "None") local f = V(p.X, p.Y + y, p.Z) pose(a, CFrame.lookAt(f, f + (KF * 0.9 + KR * 0.5 * s)) * A(0, 0, math.pi), nil, nil, nil, { Waist = rot(tw * 0.4, 0, 0), Right = rot(6 + kick, 0, 26 + tw), RightElbow = rot(16), Left = rot(6 - kick, 0, -26 - tw), LeftElbow = rot(16), RightHip = rot(-6 + tw + kick, 0, 14), LeftHip = rot(24 - tw, 0, -12), RightKnee = rot(-24 - kick), LeftKnee = rot(-58) })
			c.set(h >= 0 and C(p) * A(0, i * 2, 0) or nil, h >= 0 and lerp(0.6, 1.15, out3(h / 0.10)) or nil)
		else                                                                                              -- they come out of the ground, sitting
			local e = out2(o / 0.18) local back = p + KF * 0.2 local ty = ease((o - 0.72) / 0.14) face(a, ty > 0.5 and "Angry" or "Sad") local f = back + UP * (1.10 + 1.2 * math.sin(math.pi * e) * (1 - e))
			pose(a, CFrame.lookAt(f, f + (KF - KR * 0.35 * s)), nil, nil, nil, plus(S.SIT, { Waist = rot(-4), Neck = rot(2, lerp(38, 58, ty) * s, 0), RightKnee = rot(-26), LeftKnee = rot(-40), Right = rot(24, 0, 22), Left = rot(24, 0, -22), RightElbow = rot(12), LeftElbow = rot(12) })) c.set(C(p) * A(0, i * 2, 0), 1.15)
		end
	end
end, function(t, u) local k = shake(u - A1, 1.5) + shake(u - A2, 1.6) local z = ease((u - 1.1) / 0.9) local y = ease((u - OUT + 0.15) / 0.4) z = z * (1 - y) return look(K(lerp(17.0, 12.8, z), 0.25 * k, lerp(4.8, 4.6, z) + 0.3 * k), K(0, 0, lerp(3.5, 3.75, z) + 0.3 * k), lerp(46, 44, z), 2 * k) end)
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.gran + A1, 1.0, 9, 61, SPOT[1] + UP * 0.3, KF * 1.5, 5, 13, 0, 0.34) S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.gran + A2, 1.0, 9, 62, SPOT[2] + UP * 0.3, KF * 1.5, 5, 13, 0, 0.34)
S.smoke(T.gran + A1, SPOT[1] + UP * 0.6, 1.5, 7, 0.55, 63) S.smoke(T.gran + A2, SPOT[2] + UP * 0.6, 1.5, 7, 0.55, 64) S.smoke(T.gran + OUT + 0.08, SPOT[1] + UP * 1, 1.0, 5, 0.45, 65) S.smoke(T.gran + OUT + 0.18, SPOT[2] + UP * 1, 1.0, 5, 0.45, 66)
return S.go(T.stop)
