-- ================================================================ « HE BROUGHT A SWORD. » : the film's shots
local function site(O, F, RT) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end
local Q, QF, QR = site(V(2, 0, -2381), V(0.22, 0, 0.975).Unit, V(-0.975, 0, 0.22).Unit)      -- the village square, the lit houses behind
S.clock = 14.6
local me, foe = S.ours(), S.rival() local cl = {} for i = 1, 10 do cl[i] = S.ours() cl[i].m.Name = "clone" .. i end
S.all = { me, foe, table.unpack(cl) }
local blade = S.sword() local la, lb, drop = prop("LogA"), prop("LogB"), prop("Drop", 0.2) S.props = { la, lb, drop, blade }
local DRAWN, SHOULDER = C(0, -0.2, -0.05) * rot(0, 38, 0) * rot(-14, 0, 0), C(0, -0.2, -0.05) * rot(-34, 0, 0)
local T = { draw = 0, me = 1.60, cut = 2.50, look = 3.90, ten = 4.90, all = 6.50, hit = 7.95, after = 8.30, stick = 8.90, stop = 11.60 } S.T = T
local GUARD = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
local function plus(a, b) local o = table.clone(a) for k, v in b do o[k] = v end return o end
local function hilt(on) for _, p in foe.hilt do p.Transparency = on and 0 or 1 end end
local function toLens(dir) return clamp(math.deg(math.atan2(dir:Cross(QF).Y, dir:Dot(QF))), -84, 84) end
-- 1. he draws, at the lens
shot(T.draw, T.me, "draw", function(t, u) face(foe, "Angry") hilt(u < 0.50)
	local q, w = out3((u - 0.48) / 0.20), ease((u - 0.30) / 0.18) local tr = u < 0.48 and 0.8 * math.sin(t * 46) * w or 0 local up = ease((u - 0.48) / 0.24)
	pose(foe, stand(foe, Q(0.9 * up, 0, lerp(-0.62 - 0.2 * w, -0.30, up)), QF), nil, nil, nil, { Waist = rot(lerp(-16 - 8 * w, -10, q), lerp(22 + 10 * w, -14, q), 0), Neck = rot(14, lerp(-20 - 10 * w, 12, q), 0), Right = rot(lerp(190, 66, q) + tr, 0, lerp(24, -30, q)), RightElbow = rot(lerp(74, 22, q)), Left = rot(lerp(58, -34, q), 0, lerp(-22, -40, q)), LeftElbow = rot(lerp(62, 40, q)), RightHip = rot(62, 0, 12), RightKnee = rot(-74), LeftHip = rot(-22, 0, -14), LeftKnee = rot(-40) })
	if u < 0.50 then blade.set(nil) else blade.hold(foe, DRAWN) end
end, function(t, u) local k = shake(t - 0.62, 0.9) return look(Q(lerp(10.4, 9.4, ease(u / 1.6)), -1.1 + 0.2 * k, 1.8 + 0.3 * k), Q(0, 0.15, 4.35 + 0.2 * k), 52, 1.6 * k) end)
-- 2. his answer: come on
shot(T.me, T.cut, "me", function(t, u) face(me, "Angry")
	local g, b = ease((u - 0.10) / 0.16), ease((u - 0.34) / 0.10) local bk = b * (0.5 + 0.5 * math.sin((u - 0.40) * 22))
	pose(me, stand(me, Q(0, 0, -0.14 * g), (QF + QR * 0.45 * g).Unit), nil, nil, nil, { Waist = rot(-6 * g, -10 * g, 0), Neck = rot(5, -8 * g, 0), Right = rot(lerp(6, 40, g), 0, 10), RightElbow = rot(lerp(14, 100, g)), Left = rot(lerp(6, 46, g), 0, lerp(-10, -16, g)), LeftElbow = rot(lerp(14, 34, g) + 44 * bk), LeftWrist = rot(26 * bk), RightHip = rot(-16 * g, 0, 8), LeftHip = rot(30 * g, 0, -6), LeftKnee = rot(-34 * g) })
end, function(t, u) return look(Q(lerp(11.0, 10.4, ease(u)), 0.4, 3.2), Q(0, 0, 4.15), 44) end)
-- 3. through the log
shot(T.cut, T.look, "cut", function(t, u) face(foe, "Angry") hilt(false)
	local s = math.max(0, u - 0.16) local d, k = 1.5 * s, s * 0.62
	local c = out3((u - 0.06) / 0.14) local st = out2(u / 0.22)
	pose(foe, stand(foe, Q(0.7, lerp(4.4, 3.0, st), -0.42 * st), (-QR + QF * lerp(0.9, 0.62, c)).Unit), nil, nil, nil, { Waist = rot(lerp(6, -18, c), lerp(34, -22, c), 0), Neck = rot(lerp(0, 12, c), lerp(-30, 26, c), 0), Right = rot(lerp(150, 66, c), 0, lerp(46, -12, c)), RightElbow = rot(lerp(70, 4, c)), Left = rot(lerp(60, -40, c), 0, lerp(-10, -36, c)), LeftElbow = rot(40), RightHip = rot(lerp(20, 58, c), 0, 8), RightKnee = rot(lerp(-20, -66, c)), LeftHip = rot(lerp(-10, -36, c), 0, -10), LeftKnee = rot(-24) }) blade.hold(foe)
	local base = CFrame.lookAt(Q(0.2, -0.75), Q(9, -0.75)) * C(0, 1.97, 0)
	lb.set(base * rot(0, 0, -5 * clamp(s * 2)))
	local fy = math.max(-1.55, -0.62 * d - 17 * k * k) la.set(base * C(-d * 1.15, fy, 0.3 * s) * rot(14 * s, 0, -84 * clamp(k * 1.7)))
end, function(t, u) local k = shake(u - 0.16, 1.1) return look(Q(lerp(13.8, 12.6, ease(u)), 0.6 + 0.3 * k, 3.4 + 0.3 * k), Q(0, 0.95, 3.85 + 0.3 * k), 48, 2 * k) end)
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.cut + 0.16, 1.2, 12, 5, Q(0.6, -0.6, 2.4), QR * -5 + QF * 2, 4, 11, 0, 0.42)
-- 4. nobody. Then smoke, everywhere
shot(T.look, T.ten, "look", function(t, u) face(foe, "None") hilt(false)
	local l, r = ease((u - 0.12) / 0.12), ease((u - 0.48) / 0.14)
	pose(foe, stand(foe, Q(0, 0), QF), nil, nil, nil, { Waist = rot(-2, 12 * l - 24 * r, 0), Neck = rot(4, 58 * l - 112 * r, 0), Right = rot(22, 0, 16), RightElbow = rot(18), Left = rot(20, 0, -18), LeftElbow = rot(34), RightHip = rot(6, 0, 6), LeftHip = rot(6, 0, -6) }) blade.hold(foe)
	local lay = CFrame.lookAt(Q(1.6, -3.0), Q(9, -5)) la.set(lay * C(0, 0.9, 0) * rot(0, 0, -96)) lb.set(CFrame.lookAt(Q(0.2, -2.9), Q(9, -2.9)) * C(0, 1.97, 0) * rot(0, 0, -4))
end, function(t, u) return look(Q(lerp(14.4, 13.6, ease(u)), 0, 3.4), Q(0, -0.35, 4.1), 46) end)
-- 5. ten of him: every head to the lens at once, the rival's last
local RING = { { 86, 3.5 }, { -86, 3.5 }, { 118, 3.8 }, { -118, 3.8 }, { 150, 4.0 }, { -150, 4.0 }, { 180, 4.3 }, { 102, 6.3 }, { -102, 6.3 }, { 138, 6.9 } }
local function spot(i, k) local a, r = rad(RING[i][1]), RING[i][2] * (k or 1) return Q(r * math.cos(a), r * math.sin(a)), Q(math.cos(a), math.sin(a)) - Q(0, 0) end
shot(T.ten, T.all, "ten", function(t, u) hilt(false)
	local q, b = ease((u - 0.46) / 0.09), ease((u - 0.98) / 0.12) face(foe, b > 0.5 and "Sad" or "Angry")
	for i, c in cl do local p, o = spot(i) local dir = (-o + QF * 0.9).Unit local y = toLens(dir) face(c, "Angry") local s = i * 1.9
		pose(c, stand(c, p, dir), nil, nil, nil, plus(GUARD, { Neck = rot(3, y * q, 0), Waist = rot(-5 + 1.5 * math.sin(t * 6 + s), y * 0.12 * q, 0) })) end
	pose(foe, stand(foe, Q(0, 0), QF), nil, nil, nil, { Waist = rot(-4, -10 * (1 - b), 0), Neck = rot(4, 56 * ease((u - 0.05) / 0.12) - 112 * ease((u - 0.50) / 0.14) + 56 * b, 0), Right = rot(52, 0, -6), RightElbow = rot(40), Left = rot(40, 0, -14), LeftElbow = rot(70), RightHip = rot(10, 0, 8), LeftHip = rot(8, 0, -8) }) blade.hold(foe)
	if b > 0.5 then local h = at(foe, "Head") drop.set(C(h.Position + QF * 0.66 + QR * 0.56 + UP * (0.40 - 0.4 * clamp((u - 1.05) / 1.0)))) else drop.set(nil) end
end, function(t, u) return look(Q(lerp(18.4, 17.2, ease(u / 1.6)), 0, 7.2), Q(0, 0, 4.2), 48) end)
for i = 1, 10 do S.smoke(T.ten - 0.12 + 0.014 * i, function() return (spot(i)) + UP * 3 end, 1.7, 6, 0.55, 60 + i) end
-- 6. ten techniques at once: slow, then all of it
local MOVES = { -- clip, from, to (its time), start r, f, height ; end r, f, height
	{ "Lion.FlyingKick", 0.06, 0.22, -8.6, 1.4, 4.6, -1.7, 0.4, 2.2 }, { "Leaf.LeafHurricane", 0.04, 0.24, 8.6, 1.2, 3.6, 1.8, 0.4, 1.9 }, { "Lion.Slam", 0.04, 0.24, -4.6, -2.0, 11.0, -0.9, -0.4, 4.4 }, { "Leaf.LeafHeel", 0.05, 0.26, 4.6, -1.8, 11.4, 1.0, -0.4, 4.6 }, { "Legion.HeadDive", 0.05, 0.28, 0.0, -4.0, 14.2, 0, -0.5, 5.4 },
	{ "Copycat.DashAttack", 0.02, 0.16, -8.0, 4.6, 0, -2.0, 1.2, 0 }, { "Legion.CloneKick", 0.03, 0.20, 8.2, 4.4, 0.3, 2.1, 1.2, 0.2 }, { "Leaf.LeafWhirlwind", 0.03, 0.22, -7.4, -4.0, 7.6, -1.6, -1.2, 3.4 }, { "Legion.AirSpike", 0.03, 0.20, 7.4, -4.0, 8.0, 1.6, -1.2, 3.6 }, { "Copycat.Heavy", 0.06, 0.26, 2.2, -8.0, 0, 0.8, -1.9, 0 } }
shot(T.all, T.after, "all", function(t, u) hilt(false) face(foe, "Sad")
	local slow = T.hit - T.all - 0.13 local q = u < slow and 0.16 + 0.44 * (u / slow) or 0.60 + 0.40 * clamp((u - slow) / 0.13) local e = t - T.hit
	for i, c in cl do local m = MOVES[i] face(c, "Angry") local a, b = Q(m[5], m[4], m[6]), Q(m[8], m[7], m[9]) local p = a:Lerp(b, q) + UP * (m[6] > 1 and 1.1 * math.sin(math.pi * q) or 0)
		if e > 0 then p += (b - a) * 0.10 * out2(e / 0.3) end
		local d = V(b.X - a.X, 0, b.Z - a.Z) pose(c, stand(c, p, (d.Unit + QF * 0.30).Unit), clip(m[1], lerp(m[2], m[3], q) + math.max(0, e) * 0.5)) end
	local s = 4 * math.sin(t * 60) if e < 0 then local lk = ease(u / 0.35)
		pose(foe, stand(foe, Q(0, 0, -0.45 * lk), QF), nil, nil, nil, { Waist = rot(6 * lk, 0, s * 0.3), Neck = rot(30 * lk, s, 0), Right = rot(lerp(52, 132, lk), 0, -8), RightElbow = rot(40), Left = rot(lerp(40, 128, lk), 0, 14), LeftElbow = rot(70), RightHip = rot(32 * lk, 0, 8), LeftHip = rot(32 * lk, 0, -8), RightKnee = rot(-54 * lk), LeftKnee = rot(-54 * lk) }) blade.hold(foe)
	else pose(foe, stand(foe, Q(0, 0, -0.5 + 3 * e), QF) * rot(-20 * e, 40 * e, 0), clip("Copycat.Knockdown", clamp(e, 0, 0.3))) blade.set(C(Q(0.4, 0.4, 6 + 40 * e)) * rot(700 * e, 0, 0)) end
end, function(t, u) local k = shake(t - T.hit, 2.4, 60) local z = ease(u / 1.4) return look(Q(lerp(20.0, 17.6, z), 0.4 * k, 2.6 + 0.4 * k), Q(0, 0, lerp(6.4, 5.2, z) + 0.4 * k), 58, 2.6 * k) end)
S.power(T.hit, "Fire", Q(0.6, -0.9, 3.6), -QR) S.power(T.hit + 0.02, "Lightning", Q(0.7, 0.9, 4.2), QR) S.power(T.hit + 0.05, "Wind", Q(0.4, 0, 5.6), -UP)
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.hit, 0.9, 22, 14, Q(0.6, 0, 0.6), QF * 1.5, 8, 17, 0, 0.8) S.smoke(T.hit + 0.02, Q(0.2, 0, 0.5), 2.2, 9, 0.6, 44)
-- 7. the sword comes back down; he takes it
local SW, back = Q(3.4, 0.45), {} for i = 1, 10 do local row = i <= 5 and 0 or 1 back[i] = { Q(-3.2 - 2.6 * row, (((i - 1) % 5) - 2) * 2.6 + row * 1.2), 1.25 + 0.085 * ((i * 7) % 10) } end
shot(T.after, T.stop, "after", function(t, u) hilt(false) face(foe, "None")
	pose(foe, S.lie(Q(0.4, 4.0), (QF * 0.4 - QR).Unit, 90), nil, nil, nil, S.LYING)
	local e = t - T.stick local take = ease((u - 1.55) / 0.22) local up = ease((u - 1.78) / 0.24)
	local w = 9 * math.exp(-math.max(0, e) * 6) * math.sin(math.max(0, e) * 50)
	local walk = clamp((u - 0.80) / 0.62) local p = Q(3.0, lerp(-7.6, -1.05, walk)) face(me, "None")
	local face1 = walk < 1 and (QR + QF * 0.7).Unit or (QR * lerp(0.5, 0.0, up) + QF).Unit
	pose(me, stand(me, p, face1), walk < 1 and clip("Copycat.Walk.F", (u * 0.9) % 0.7) or nil, nil, nil, walk >= 1 and { Waist = rot(-14 * take * (1 - up), 0, 0), Neck = rot(4 - 8 * take * (1 - up), 0, 6 * up), Right = rot(lerp(lerp(6, 62, take), 58, up), 0, lerp(lerp(10, 6, take), 20, up)), RightElbow = rot(lerp(14, 104, up)), Left = rot(lerp(6, 24, up), 0, lerp(-10, -34, up)), LeftElbow = rot(lerp(14, 84, up)), LeftHip = rot(8, 0, -6), RightHip = rot(0, 0, 6) } or nil)
	if e < 0 then blade.set(CFrame.lookAt(SW + UP * (2.35 + 46 * -e), SW - UP * 9 + QF * 0.01) * rot(0, 0, 900 * e)) elseif up < 0.05 then blade.set(CFrame.lookAt(SW + UP * 2.35, SW - UP * 9 + QF * 0.01) * rot(w, w * 0.6, 0)) else blade.hold(me, SHOULDER) end
	for i, c in cl do if u < back[i][2] then face(c, "Angry") pose(c, stand(c, back[i][1], QF), nil, nil, nil, i % 2 == 0 and plus(GUARD, { Neck = rot(4) }) or { Right = rot(30, 0, -34), RightElbow = rot(98), Left = rot(30, 0, 34), LeftElbow = rot(98), Neck = rot(5) }) else S.away(c) end end
end, function(t, u) local k = shake(t - T.stick, 0.9) return (function() local z = ease((u - 1.5) / 0.7) return look(Q(lerp(16.8, 14.0, z), lerp(0.2, -0.5, z), 3.0 + 0.3 * k), Q(0, lerp(0.4, -0.55, z), lerp(3.9, 4.25, z) + 0.2 * k), 48, 1.2 * k) end)() end)
for i = 1, 10 do S.smoke(T.after + back[i][2] - 0.04, back[i][1] + UP * 3, 1.5, 5, 0.5, 90 + i) end S.smoke(T.after - 0.12, Q(0.2, 2.4, 0.3), 1.5, 8, 0.7, 47) S.smoke(T.stick, SW + UP * 0.2, 0.8, 5, 0.4, 48)
return S.go(T.stop)
