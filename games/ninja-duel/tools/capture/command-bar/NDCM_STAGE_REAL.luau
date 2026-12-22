-- ================================================================ « FIND THE REAL ONE. »
local O, F, RT = V(-112, 0, -2107.5), V(-1, 0, 0), V(0, 0, -1)
local function P(f, r, y) return O + F * f + RT * r + UP * (y or 0) end
S.clock = 14.4
local h1, h2, h3, me, bad = actor("hero"), actor("hero"), actor("hero"), actor("hero"), actor("bandit")
S.all = { h1, h2, h3, me, bad }
local H, ROW = { h1, h2, h3 }, { 2.95, 0, -2.95 }
local logs = { prop("Log").ink(), prop("Log").ink(), prop("Log").ink() }
S.props = logs
local T = { row = 0, think = 2.7, one = 4.0, hit1 = 4.62, two = 5.35, hit2 = 5.85, got = 6.7, three = 7.75, hit3 = 8.30, none = 9.35, tap = 11.0, kick = 12.05, hit4 = 12.52, next = 13.5, stop = 17.2 }
S.T = T
local LEFT, RIGHT = RT * -1, RT              -- the bandit strikes towards -r
local function spot(i) return P(i == 2 and 1.3 or 0, ROW[i]) end
local function idle(i, t)
	local s = math.sin(t * 2.4 + i)
	if i == 1 then return { Neck = rot(3, 26 * math.sin(t * 1.9), 0), Waist = rot(2 + s, 0, 0), Right = rot(0, 0, 8), Left = rot(0, 0, -8) } end
	if i == 2 then return { Neck = rot(6 + 2 * s, 0, 5 * math.sin(t * 1.3)), Waist = rot(2, 0, 0), Right = rot(-4, 0, 40), Left = rot(-4, 0, -40), RightElbow = rot(12, 0, -82), LeftElbow = rot(12, 0, 82) } end
	return { Neck = rot(4, 0, -9), Waist = rot(1, 0, -3), Right = rot(0, 0, 9), Left = rot(158, 0, -18 + 16 * math.sin(t * 9)), LeftElbow = rot(26) }
end
local function row(t, from) for i = 1, 3 do if i >= from then pose(H[i], stand(H[i], spot(i), F), idle(i, t)) else H[i].root.CFrame = AWAY end end end
-- the log stands where he stood, and rocks
local function topple(i, t, hit)
	local e = t - hit if e < 0.02 then logs[i].set(nil) return end
	local a = -17 * math.exp(-e * 3.4) * math.cos(e * 15) * clamp(e * 12)
	logs[i].set(CFrame.lookAt(spot(i), spot(i) + F) * A(0, 0, rad(a)) * C(0, 1.97 + 0.5 * math.abs(math.sin(e * 9)) * math.exp(-e * 6), 0))
end
-- 1. three of him: pick one
shot(T.row, T.think, "row", function(t) row(t, 1) end, function(t, u) return look(P(lerp(14.8, 13.4, ease(u / 2.7)), 0, 2.7), P(0, 0, lerp(3.5, 3.7, u / 2.7)), 62) end)
-- 2. « Too easy. »
shot(T.think, T.one, "think", function(t, u)
	face(bad, "Face")
	local eye = u < 0.35 and 24 or u < 0.65 and -24 or 0
	pose(bad, stand(bad, P(0, 0), F), nil, { Neck = rot(3, eye, 0), Waist = rot(3 + math.sin(t * 5), 0, 0), Right = rot(38, 0, -26), Left = rot(36, 0, 26), RightElbow = rot(58 + 9 * math.sin(t * 15)), LeftElbow = rot(58) })
end, function(t, u) return look(P(lerp(7.4, 6.4, ease(u / 1.3)), -1.0, 3.7), P(0, 0.1, 5.0), 56, 2) end)
-- 3. the first: a log
local function strike(i, t, hit, name, contact, run, reach)
	local e = t - hit
	local r = ROW[i] + reach + run * (1 - out2((e + 0.5) / 0.44))
	pose(bad, stand(bad, P(i == 2 and 1.3 or 0, r), LEFT), e > -0.3 and clip(name, clamp(contact + e, 0, contact + 0.26)) or clip("Mirage.Run.F", t * 1.2))
end
shot(T.one, T.two, "one", function(t, u)
	face(bad, u < 0.95 and "Face" or "Shock")
	row(t, t < T.hit1 + 0.02 and 1 or 2) topple(1, t, T.hit1)
	strike(1, t, T.hit1, "Lion.Heavy", 0.3, 6.5, 2.4)
end, function(t, u) local k = shake(t - T.hit1) return look(P(11.4, 2.6 + 0.3 * k, 2.4 + 0.3 * k), P(0, 2.5, 3.5 + 0.2 * k), 60, 2 * k) end)
S.smoke(T.hit1, spot(1) + UP * 3, 2.5, 11, 0.85, 3)
-- 4. the second: a log
shot(T.two, T.got, "two", function(t, u)
	face(bad, u < 0.72 and "Face" or "Shock")
	row(t, t < T.hit2 + 0.02 and 2 or 3) topple(1, 99, 0) topple(2, t, T.hit2)
	strike(2, t, T.hit2, "Lion.Light3", 0.2667, 3.2, 2.2)
end, function(t, u) local k = shake(t - T.hit2) return look(P(11.0, -0.3 + 0.3 * k, 2.2 + 0.3 * k), P(0, -0.1, 3.4 + 0.2 * k), 62, -2 * k) end)
S.smoke(T.hit2, spot(2) + UP * 3, 2.5, 11, 0.85, 8)
-- 5. only one left
shot(T.got, T.three, "got", function(t, u)
	face(bad, "Face")
	pose(h3, stand(h3, P(0, -1.7), F), nil, { Neck = rot(4 + 2 * math.sin(t * 3), 14, 0), Right = rot(0, 0, 8), Left = rot(0, 0, -8) })
	pose(bad, stand(bad, P(-0.6, 2.0), (F * 0.95 + LEFT * 0.5).Unit), nil, { Neck = rot(4, 0, 6), Waist = rot(4 + 2 * math.sin(t * 9), 0, 0), Left = rot(84 + 5 * math.sin(t * 12), -38, 0), LeftElbow = rot(8), Right = rot(-4, 0, 40), RightElbow = rot(12, 0, -82) })
end, function(t, u) return look(P(lerp(8.6, 7.6, ease(u)), 0.2, 3.9), P(0, 0.1, 4.6), 56) end)
-- 6. the third: a log too
shot(T.three, T.none, "three", function(t, u)
	face(bad, t < T.hit3 + 0.35 and "Face" or "Shock")
	row(t, t < T.hit3 + 0.02 and 3 or 4) topple(1, 99, 0) topple(2, 99, 0) topple(3, t, T.hit3)
	local e = t - T.hit3 local d = clamp((e + 0.42) / 0.42)
	local r = ROW[3] + 2.3 + 6.2 * (1 - d) local land = clamp((e - 0.05) / 0.3)
	local y = e < 0 and 4 * 1.9 * d * (1 - d * 0.62) or lerp(2.9, 0, land * land)
	pose(bad, stand(bad, P(0, r, y), LEFT), e > 0.34 and clip("Lion.Land", e - 0.34) or clip("Lion.FlyingKick", clamp(0.1 + e * 0.5, 0, 0.2)))
end, function(t, u) local k = shake(t - T.hit3, 1.3) return look(P(12.0, -1.0 + 0.3 * k, 1.8 + 0.3 * k), P(0, -1.0, 3.6 + 0.3 * k), 63, 2 * k) end)
S.smoke(T.hit3, spot(3) + UP * 3.2, 3.0, 13, 0.95, 12)
-- 7. none of them: he lands behind
shot(T.none, T.tap, "none", function(t, u)
	face(bad, "Shock")
	for i = 1, 3 do local q = ({ { 3.4, -4.4, 14 }, { 0.2, -5.4, 0 }, { -3.6, -5.0, -12 } })[i] logs[i].set(C(P(q[2], q[1], 1.97)) * A(0, rad(q[3]), 0) * CFrame.lookAt(V(), F)) end
	local s = math.sin(u * 4.4)
	pose(bad, stand(bad, P(0, 0.5), F), nil, { Neck = rot(2, 40 * s, 0), Waist = rot(2, 12 * s, 0), Right = rot(16, 0, 14), Left = rot(16, 0, -14), RightElbow = rot(62, 0, 16), LeftElbow = rot(62, 0, -16) })
	local d = clamp((u - 0.42) / 0.36)
	face(me, "None")
	local walk = clamp((u - 0.95) / 0.7)
	if u > 0.42 then pose(me, stand(me, P(lerp(-8.8, -3.0, walk), -1.9, 17 * (1 - d) ^ 1.5), F), d < 1 and clip("Lion.Jump.Air", 0.2) or walk > 0 and walk < 1 and clip("Lion.Run.F", u * 0.7) or clip("Lion.Land", u - 0.78), nil, walk > 0 and 0.45 or 1) end
end, function(t, u) return look(P(lerp(8.8, 7.8, ease(u / 1.6)), -0.4, 3.3), P(-0.4, -0.1, 4.5), 58) end)
-- 8. « Psst. »
shot(T.tap, T.kick, "tap", function(t, u)
	face(me, "None") face(bad, "Shock")
	local tapn = math.max(0, math.sin(clamp((u - 0.12) / 0.4) * math.pi * 2)) 
	local turn = ease((u - 0.56) / 0.16)
	pose(me, stand(me, P(-2.2, -2.0), F), nil, { Neck = rot(2, 16, -4), Waist = rot(-4, 14, 0), Right = rot(92 + 16 * tapn, 0, 2), RightElbow = rot(12), Left = rot(0, 0, -8) })
	pose(bad, stand(bad, P(0, 0.5), F), nil, { Neck = rot(0, 56 * turn, 0), Waist = rot(4 * turn, 14 * turn, 0), Right = rot(14 + 22 * turn, 0, 14 + 20 * turn), Left = rot(14 + 22 * turn, 0, -14 - 20 * turn), RightElbow = rot(40), LeftElbow = rot(40) })
end, function(t, u) return look(P(lerp(7.0, 6.2, ease(u)), -0.7, 4.1), P(-0.6, -0.3, 5.1), 54, -2) end)
-- 9. up he goes
shot(T.kick, T.next, "kick", function(t, u)
	local e = t - T.hit4
	face(me, "Angry") face(bad, e > 0 and "Dizzy" or "Shock")
	pose(me, stand(me, P(0, 2.6 - 0.9 * ease((e + 0.2) / 0.2)), LEFT), e > -0.2 and clip("Lion.Launcher", clamp(0.1833 + e, 0, 0.5)) or clip("Lion.Idle", t))
	local f = clamp((e - 0.04) / 0.95)
	pose(bad, stand(bad, P(-14 * f, -0.7 - 3.5 * f, 44 * out2(f)), RIGHT) * A(rad(-620 * f), rad(200 * f), 0), e > 0.04 and clip("Lion.Knockback", 0.15) or nil, e > 0.04 and { Right = rot(0, 0, 70), Left = rot(0, 0, -70) } or { Right = rot(30, 0, 24), Left = rot(30, 0, -24), RightElbow = rot(50), LeftElbow = rot(50) })
end, function(t, u) local e = t - T.hit4 local k = shake(e, 1.4) local f = out2((e - 0.06) / 0.9) return look(P(12.4, -0.6 + 0.3 * k, 1.5 + 0.3 * k), P(-9 * f, -0.2 - 2.2 * f, 3.7 + 24 * f + 0.3 * k), 62, 2 * k) end)
S.smoke(T.hit4, P(0, 0.3, 3.4), 1.3, 6, 0.4, 31)
-- 10. he sits on one of them
shot(T.next, T.stop, "next", function(t, u)
	face(me, "None")
	logs[1].set(C(P(0.4, -0.2, 0.88)) * CFrame.lookAt(V(), F) * A(0, 0, rad(-90)))
	logs[2].set(C(P(-1.6, 3.2, 1.96)) * A(0, rad(-12), 0) * CFrame.lookAt(V(), F))
	local lean = 9 * ease((u - 1.5) / 0.25) * (1 - ease((u - 2.6) / 0.3)) + 1.2 * math.sin(u * 22) * clamp(1 - math.abs(u - 1.75) * 3)
	logs[3].set(C(P(-1.6, -3.2, 0)) * A(0, rad(12), 0) * CFrame.lookAt(V(), F) * A(0, 0, rad(-lean)) * C(0, 1.96, 0))
	local see = ease((u - 1.7) / 0.2) * (1 - ease((u - 2.6) / 0.25))
	pose(me, CFrame.lookAt(P(0.4, 0.1, 2.72), P(8, 0.1, 2.72)), S.SIT, nil, nil, { Waist = rot(-10 + math.sin(t * 2.2), 0, 0), Neck = rot(2, -52 * see, 0), Left = rot(62, 0, 16), LeftElbow = rot(92), Right = rot(34, 0, 6), RightElbow = rot(30) })
end, function(t, u) return look(P(lerp(13.6, 11.8, ease(u / 3.4)), 0, 2.5), P(0, 0, 3.0), 60) end)
return S.go(T.stop)
