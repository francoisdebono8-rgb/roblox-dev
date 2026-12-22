-- ================================================================ « DON'T BREAK HER WALL. »
local O, F, RT = V(81.6, 0, -2377), V(-1, 0, 0), V(0, 0, -1)          -- f: away from her wall; +r: screen left
local function P(f, r, y) return O + F * f + RT * r + UP * (y or 0) end
S.clock = 14.4
S.hide = function(x) local n = x.Name return (n == "Leaves" or n == "Trunk" or n == "Perch" or n == "Branch") and (x.Position - V(70, x.Position.Y, -2365)).Magnitude < 26 end
local me, bad, gran = actor("hero"), actor("bandit"), actor("granny", 0.9)
S.all = { me, bad, gran }
local broom, holeP, drop, seat, cup = prop("Broom", 0.92).ink(), prop("Hole", 0.86), prop("Drop", 0.62), prop("Log", 0.8).ink(), prop("Cup", 1.1).ink()
local br1, br2 = prop("Brush", 1.15).ink(), prop("Brush", 1.15).ink()
local rub = {} for i = 1, 7 do rub[i] = prop("Chunk" .. ((i - 1) % 3 + 1), 0.8 + 0.25 * (i % 3)) end
S.props = { broom, holeP, drop, seat, cup, br1, br2, table.unpack(rub) }
local T = { yard = 0, face = 2.7, duck = 3.95, stopF = 4.42, trade = 5.95, hitA = 6.32, hitB = 7.0, kick = 7.6, hitK = 8.12, wall = 8.36, legs = 9.4, gran = 11.0, run = 12.3, fix = 14.5, stop = 18.8 }
S.T = T
local LEFT, RIGHT = RT * -1, RT
local HOLEC = CFrame.lookAt(P(0.04, 0, 3.3), P(1, 0, 3.3))
local function rubble() for i, q in rub do local a = i * 2.3 q.set(C(P(0.7 + 0.45 * (i % 3), math.cos(a) * (0.8 + 0.42 * i), 0.3)) * A(0.3 * i, a, 0.2 * i)) end end
local function stuck(t, k)                                            -- head first in the wall, the legs still going
	local s = math.sin(t * 17) * k
	pose(bad, CFrame.lookAt(P(0.35, 0, 3.35), P(0.35, 0, 2.35), -F), nil, nil, nil, { Right = rot(176, 0, 2), Left = rot(176, 0, -2), RightHip = rot(14 + 34 * s, 0, 12), LeftHip = rot(14 - 34 * s, 0, -12), RightKnee = rot(-34 - 26 * s), LeftKnee = rot(-34 + 26 * s) })
end
local function holdBroom(tilt, swing) broom.set(C(at(gran, "RightHand").Position) * CFrame.lookAt(V(), F) * A(rad(swing or 0), 0, rad(tilt or 0)) * C(0, 0.25, -0.12)) end
-- 1. she tells them
shot(T.yard, T.face, "yard", function(t, u)
	face(gran, "Happy") face(bad, "Face") face(me, "None")
	local wag = math.sin(t * 13)
	local nod = 9 * math.max(0, math.sin((t - 0.9) * 9)) * clamp((t - 0.9) * 5)
	pose(gran, stand(gran, P(3.6, 0), F), nil, { Neck = rot(6, 16 * math.sin(t * 2.6), 0), Waist = rot(2 + 2 * wag, 0, 0), Right = rot(52, 0, 14), RightElbow = rot(44), Left = rot(104 + 9 * wag, 0, 8), LeftElbow = rot(38 + 12 * wag) })
	holdBroom(-4 + 3 * wag)
	pose(me, stand(me, P(2.4, 2.6), (F * 1.0 + LEFT * 0.5).Unit), nil, { Neck = rot(-6 - nod, -10, 0), Right = rot(-4, 0, 40), Left = rot(-4, 0, -40), RightElbow = rot(12, 0, -82), LeftElbow = rot(12, 0, 82) })
	pose(bad, stand(bad, P(2.4, -2.6), (F * 1.0 + RIGHT * 0.5).Unit), nil, { Neck = rot(-6 - nod, 10, 0), Right = rot(48, 0, 26), RightElbow = rot(88, 0, 0), Left = rot(48, 0, -26), LeftElbow = rot(88, 0, 0) })
end, function(t, u) return look(P(lerp(17.0, 16.0, ease(u / 2.7)), 0, 3.0), P(0, 0, lerp(3.7, 3.8, u / 2.7)), 58) end)
-- 2. she is gone. they look at each other
shot(T.face, T.duck, "face", function(t, u)
	face(bad, "Face") face(me, "Angry")
	local g = ease((u - 0.25) / 0.3) local b = math.sin(t * 7) * 2
	pose(me, stand(me, P(2.8, 2.35), (LEFT + F * lerp(1.4, 0.45, g)).Unit), nil, { Neck = rot(0, lerp(-24, 8, g), 0), Waist = rot(-8 * g + b, 0, 0), Right = rot(lerp(0, 34, g), 0, 12), RightElbow = rot(lerp(10, 96, g)), Left = rot(lerp(0, 48, g), 0, -10), LeftElbow = rot(lerp(10, 84, g)) })
	pose(bad, stand(bad, P(2.8, -2.35), (RIGHT + F * lerp(1.4, 0.45, g)).Unit), nil, { Neck = rot(0, lerp(24, -8, g), 0), Waist = rot(-8 * g - b, 0, 0), Left = rot(lerp(0, 34, g), 0, -12), LeftElbow = rot(lerp(10, 96, g)), Right = rot(lerp(0, 48, g), 0, 10), RightElbow = rot(lerp(10, 84, g)) })
end, function(t, u) return look(P(lerp(14.6, 13.2, ease(u / 1.2)), 0, 3.4), P(2.4, 0, 3.8), 56) end)
-- 3. the fist stops a hair from the plaster
shot(T.duck, T.trade, "duck", function(t, u)
	local e = t - T.stopF local go = e >= 0 and 1 or out3((e + 0.24) / 0.24)
	face(me, "None") face(bad, e > 0.1 and "Shock" or "Face")
	local d = ease((e + 0.2) / 0.16) local sh = e > 0 and 2.5 * math.exp(-e * 5) * math.sin(e * 70) or 0
	pose(me, stand(me, P(1.5, 0.35, -2.05 * d), (F + LEFT * lerp(0.75, 0.45, d)).Unit), nil, nil, nil, { Waist = rot(-4 * d, 6 * d, 0), Neck = rot(lerp(0, 16 * (1 - ease((e - 0.7) / 0.2)), d), lerp(-20, 14, d), 0), Right = rot(24 * d, 0, 30), Left = rot(24 * d, 0, -30), RightElbow = rot(20 * d), LeftElbow = rot(20 * d), RightHip = rot(88 * d, 0, 16 * d), LeftHip = rot(88 * d, 0, -16 * d), RightKnee = rot(-26 * d), LeftKnee = rot(-26 * d) })
	local set = { Waist = rot(-4 * go, lerp(-22, 4, go), 0), Neck = rot(4 * go, lerp(-6, -44, go), 0), Right = rot(lerp(20, 102, go) + sh, 0, 2), RightElbow = rot(lerp(122, 2, go)), Left = rot(38, 0, -18), LeftElbow = rot(98), RightHip = rot(-26 * go, 0, 6), LeftHip = rot(38 * go, 0, -4), RightKnee = rot(-10), LeftKnee = rot(-36 * go) }
	local fb = lerp(7.4, 3.3, go)
	pose(bad, stand(bad, P(fb, 0.3), -F), nil, nil, nil, set)
	if go > 0.99 then local gap = (at(bad, "RightHand").Position - O):Dot(F) - 0.66 pose(bad, stand(bad, P(fb - gap, 0.3), -F), nil, nil, nil, set) end
	if e > 0.35 then local q = e - 0.35 local h = at(bad, "Head") drop.set(C(h.Position + RT * -0.85 + F * 0.55 + UP * (0.55 - 0.5 * clamp(q)))) end
end, function(t, u) local e = t - T.stopF return look(P(lerp(3.4, 2.7, ease(e / 0.9)), lerp(-13.4, -11.4, ease(e / 0.9)), 3.6), P(lerp(3.2, 1.9, ease(e / 0.9)), 0, lerp(3.4, 3.7, ease(e / 0.9))), 54) end)
-- 4. two clean hits, away from it
shot(T.trade, T.kick, "trade", function(t, u)
	local a, b = t - T.hitA, t - T.hitB
	face(me, "Angry") face(bad, a > 0 and a < 0.4 and "Shock" or "Face")
	local sa, sb = out2(a / 0.3), out2(b / 0.3)
	local rm, rb = 1.7 + 0.8 * (1 - out2((a + 0.3) / 0.25)) + 1.1 * (b > 0 and sb or 0), -1.3 - 1.2 * (a > 0 and sa or 0) + 1.1 * ease((b + 0.34) / 0.26)
	local pm = b > -0.02 and mix(clip("Lion.Knockback", 0.08), {}, clamp(b / 0.4)) or a > -0.28 and clip("Lion.Light3", clamp(0.2667 + a, 0, 0.5)) or clip("Mirage.Run.F", t)
	local pb = b > 0.2 and mix(clip("Lion.Light3", 0.46), {}, clamp((b - 0.2) / 0.25)) or b > -0.26 and clip("Lion.Light3", clamp(0.2667 + b, 0, 0.46)) or a > 0 and mix(clip("Lion.Knockback", 0.1), {}, clamp((a - 0.12) / 0.25)) or {}
	local guard = b > -0.12 and { Right = rot(84, 0, -26), Left = rot(80, 0, 26), RightElbow = rot(96), LeftElbow = rot(96), Waist = rot(-6), RightHip = rot(-18, 0, 6), LeftHip = rot(30, 0, -6), LeftKnee = rot(-34) } or nil
	pose(me, stand(me, P(5.4, rm), (LEFT + F * 0.22).Unit), pm, nil, nil, guard)
	local up = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
	pose(bad, stand(bad, P(5.4, rb), (RIGHT + F * 0.3).Unit), pb, nil, nil, (a < 0 or a > 0.3 and b < -0.26 or b > 0.36) and up or nil)
end, function(t, u) local k = shake(t - T.hitA) + shake(t - T.hitB) return look(P(19.4, -0.4 + 0.3 * k, 3.0 + 0.3 * k), P(3, lerp(0, 0.35, ease(u / 1.4)), 3.6 + 0.2 * k), 50, 2 * k) end)
S.smoke(T.hitA, P(6.0, 0.1, 4.2), 0.8, 5, 0.35, 5)
S.smoke(T.hitB, P(6.0, 0.9, 3.8), 0.9, 5, 0.35, 6)
-- 5. the kick, and the wall
shot(T.kick, T.legs, "kick", function(t, u)
	local e, w = t - T.hitK, t - T.wall
	face(me, "Angry") face(bad, "Shock")
	local d = clamp((e + 0.42) / 0.42) local land = clamp((e - 0.04) / 0.3)
	pose(me, stand(me, P(lerp(14.0, 7.6, d) - 0.7 * land, 0, e < 0 and 3.4 * 1.9 * d * (1 - d * 0.70) or lerp(1.95, 0, land * land)), -F), e > 0.34 and clip("Lion.Land", e - 0.34) or clip("Lion.FlyingKick", clamp(0.1 + e * 0.5, 0, 0.2)))
	if e < 0.03 then pose(bad, stand(bad, P(5.3, 0), (F + LEFT * 0.7).Unit), nil, { Waist = rot(8, 10, 0), Neck = rot(4, 14, 0), Right = rot(20, 0, 44), Left = rot(20, 0, -44), RightElbow = rot(66), LeftElbow = rot(66) })
	elseif w < 0 then local q = clamp((e - 0.03) / (T.wall - T.hitK - 0.03))
		local a0, a1 = stand(bad, P(5.3, 0), (F + LEFT * 0.7).Unit), CFrame.lookAt(P(0.35, 0, 3.35), P(0.35, 0, 4.35), -F)
		pose(bad, a0:Lerp(a1, q), nil, { Right = rot(lerp(60, 176, q), 0, lerp(40, 2, q)), Left = rot(lerp(60, 176, q), 0, lerp(-40, -2, q)), RightHip = rot(40, 0, 10), LeftHip = rot(24, 0, -10) })
	else stuck(t, clamp((w - 0.25) * 4)) holeP.set(HOLEC) end
end, function(t, u) local w = t - T.wall local k = shake(t - T.hitK, 0.7) + shake(w, 1.8, 60) local pan = ease((t - T.hitK) / 0.34) return look(P(lerp(9.6, 6.4, pan), lerp(-13.6, -11.6, pan) + 0.3 * k, 3.4 + 0.3 * k), P(lerp(7.6, 2.4, pan), 0, 3.7 + 0.3 * k), 58, 2.2 * k) end)
S.smoke(T.hitK, P(6.1, 0, 3.6), 1.2, 6, 0.4, 7)
S.smoke(T.wall, P(0.9, 0, 3.2), 2.2, 10, 0.72, 9)
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.wall, 1.02, 22, 4, P(0.4, 0, 3.6), F * 7, 5, 13, 0, 1.0)
-- 6. silence
shot(T.legs, T.gran, "legs", function(t, u)
	face(me, "Sad") holeP.set(HOLEC) rubble() stuck(t, u < 0.9 and 1 or math.max(0, math.sin(u * 9)) * 0.7)
	local lookw = ease((u - 0.75) / 0.18)
	pose(me, stand(me, P(3.4, 2.9), F), nil, nil, nil, { Neck = rot(4, lerp(50, 4, lookw), 0), Waist = rot(2, lerp(14, 0, lookw), 0), Right = rot(158, 0, 40), Left = rot(158, 0, -40), RightElbow = rot(104, 0, 0), LeftElbow = rot(104, 0, 0) })
end, function(t, u) return look(P(lerp(15.6, 14.4, ease(u / 1.6)), -3.4, 4.4), P(1, 1.15, 3.5), 55) end)
S.throw({ "Chunk2" }, T.legs + 0.62, 0.98, 1, 11, P(0.5, -1.5, 5.6), F * 0.8, 0.2, 0.5, 0, 0.9)
-- 7. she saw
shot(T.gran, T.run, "gran", function(t, u)
	face(gran, u > 0.12 and "Angry" or "Happy")
	local tr = clamp((u - 0.3) * 2) * math.sin(t * 46)
	pose(gran, stand(gran, P(3.4, 6.4), F), nil, { Neck = rot(-8 + tr, 0, 1.5 * tr), Waist = rot(-6 + tr, 0, 0), Right = rot(58, 0, -6 + 2 * tr), RightElbow = rot(56), Left = rot(58, 0, 6 - 2 * tr), LeftElbow = rot(56) })
	broom.set(C(at(gran, "RightHand").Position:Lerp(at(gran, "LeftHand").Position, 0.5)) * CFrame.lookAt(V(), F) * A(0, 0, rad(82 + 2 * tr)) * C(0, 0, -0.2))
end, function(t, u) local z = ease((u - 0.12) / 0.2) return look(P(lerp(11.4, 9.0, z) - 0.4 * u, 6.4, lerp(3.4, 3.1, z)), P(3.0, 6.4, lerp(3.5, 4.35, z)), 50, lerp(0, -4, z)) end)
-- 8. run
shot(T.run, T.fix, "run", function(t, u)
	face(gran, "Angry") face(bad, "Shock") face(me, "Sad") holeP.set(HOLEC)
	local x = 7 + 13.5 * u
	local r = clip("Lion.Run.F", t * 1.25) local r2 = clip("Lion.Run.F", t * 1.25 + 0.21)
	local function flail(q, s) return { Neck = rot(6, 14 * math.sin(t * 6 + s), 0), Right = rot(150 + 20 * math.sin(t * 24 + s), 0, 24), Left = rot(150 - 20 * math.sin(t * 24 + s), 0, -24), RightElbow = rot(30), LeftElbow = rot(30) } end
	pose(me, stand(me, P(x + 3.6, 2.2 + 0.2 * math.sin(t * 5)), F), r, nil, nil, flail(r, 0))
	pose(bad, stand(bad, P(x + 2.7, -2.2 - 0.2 * math.sin(t * 5)), F), r2, nil, nil, flail(r2, 2))
	local g = math.sin(t * 15)
	pose(gran, stand(gran, P(x - 0.6 + 1.4 * ease(u / 2), 0.1, 0.9 + 1.4 * math.abs(math.sin(t * 7.5))), F), clip("Lion.Run.F", t * 1.5), nil, nil, { Neck = rot(0, 0, 4 * g), Right = rot(140 + 34 * g, 0, 6), RightElbow = rot(24), Left = rot(60, 0, -30), LeftElbow = rot(70) })
	broom.set(C(at(gran, "RightHand").Position) * CFrame.lookAt(V(), F) * A(rad(200 + 34 * g), 0, 0) * C(0, 0.7, 0))
end, function(t, u) local x = 7 + 13.5 * u local b = math.abs(math.sin(t * 9)) * 0.12 return look(P(x + 17.4, 0, 3.4 + b), P(x, 0, 4.0), 55, 1.5 * math.sin(t * 9)) end)
-- 9. they pay
shot(T.fix, T.stop, "fix", function(t, u)
	face(gran, "Happy") face(me, "Sad") face(bad, "Dizzy")
	local turn = ease((u - 1.7) / 0.18) * (1 - ease((u - 2.7) / 0.2)) local sp = u < 1.85 and 5 or 15
	local ph = u < 1.85 and u * 5 or 1.85 * 5 + (u - 1.85) * 15 if u > 3.0 then ph = 1.85 * 5 + 1.15 * 15 + (u - 3) * 5 end
	local s1, s2 = math.sin(ph), math.sin(ph + 1.8)
	pose(me, stand(me, P(1.75, 2.9), (LEFT + F * 0.35).Unit), nil, { Neck = rot(4, 0, 0), Waist = rot(-2, 0, 0) }, nil, { Left = rot(146 + 20 * s1, 24, 0), LeftElbow = rot(12), Right = rot(0, 0, 10), Neck = rot(4 - 6 * s1, lerp(-14, -30, turn), 0) })
	pose(bad, stand(bad, P(1.75, -2.9), (RIGHT + F * 0.35).Unit), nil, nil, nil, { Right = rot(146 + 20 * s2, -24, 0), RightElbow = rot(12), Left = rot(0, 0, -10), Neck = rot(4 - 6 * s2, lerp(14, 30, turn), 0) })
	br1.set(C(at(me, "LeftHand").Position) * CFrame.lookAt(V(), F) * A(0, 0, rad(-150 - 24 * s1)) * C(0, -0.1, 0))
	br2.set(C(at(bad, "RightHand").Position) * CFrame.lookAt(V(), F) * A(0, 0, rad(150 + 24 * s2)) * C(0, -0.1, 0))
	seat.set(C(P(4.9, 0, 0.72)) * CFrame.lookAt(V(), F) * A(0, 0, rad(90)))
	local sip = ease((u - 0.35) / 0.3) * (1 - ease((u - 1.2) / 0.3)) + ease((u - 3.0) / 0.3)
	local g = P(4.9, 0, 1.36 + 1.02)
	pose(gran, CFrame.lookAt(g, g + F), S.SIT, nil, nil, { Waist = rot(-2), Neck = rot(6 * sip, 0, 0) * rot(0, 62 * turn, 0), Right = rot(lerp(42, 74, sip), 0, -12), RightElbow = rot(lerp(62, 92, sip)), Left = rot(40, 0, 8), LeftElbow = rot(52) })
	cup.set(C(at(gran, "RightHand").Position + F * 0.25 + UP * 0.34) * A(0, 0, 0))
	rubble()
end, function(t, u) return look(P(lerp(15.6, 14.2, ease(u / 4)), 0, 3.0), P(0, 0, 3.3), 58) end)
return S.go(T.stop)
