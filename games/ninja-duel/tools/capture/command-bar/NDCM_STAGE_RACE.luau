-- ================================================================ « DON'T LOOK DOWN. »
local O, F, RT = V(70, 25.35, -2135), V(0, 0, -1), V(1, 0, 0)         -- f: along the race; roof one -13.5..13.5, the drop, roof two 40.5..67.5
local function P(f, r, y) return O + F * f + RT * r + UP * (y or 0) end
S.clock = 16.9
local me, th = actor("hero"), actor("thief")
S.all = { me, th }
local purse, roll, tub, gate = prop("Purse", 0.9).ink(), prop("Barrel", 0.78).ink(), prop("Barrel", 1.0).ink(), prop("Finish", 1.22)
S.props = { purse, roll, tub, gate }
local T = { edge = 0, bet = 2.4, set = 3.75, run = 5.0, leap = 6.42, roll = 7.95, brag = 9.75, splash = 11.2, fin = 12.35, cross = 13.1, last = 14.3, stop = 18.6 }
S.T = T
local TUB = P(55.5, 2.4)
local LEFT, RIGHT = RT * -1, RT
local function disc(d, h, col, mat, tr) local p = Instance.new("Part") p.Shape = Enum.PartType.Cylinder p.Size = V(h, d, d) p.Color, p.Material, p.Transparency = col, mat, tr or 0 p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false p.CFrame = AWAY p.Parent = stage return p end
local lid = disc(2.3, 2.16, Color3.fromRGB(150, 100, 58), Enum.Material.WoodPlanks)
local water = disc(2.8, 0.12, Color3.fromRGB(120, 200, 232), Enum.Material.SmoothPlastic, 0.05)
table.insert(S.props, { set = function() lid.CFrame, water.CFrame = AWAY, AWAY end })
local function upright(p) return C(p + UP * 1.5) end
local function dunk(t, kick)                                          -- sat in the water, legs in the air
	local s = math.sin(t * 13) * (kick or 0)
	pose(th, CFrame.lookAt(TUB + UP * 3.15, TUB + UP * 3.15 + F) * A(rad(-14), 0, 0), nil, nil, nil, { Waist = rot(10), Neck = rot(12), Right = rot(70 + 12 * s, 0, 62), Left = rot(70 - 12 * s, 0, -62), RightElbow = rot(28), LeftElbow = rot(28), RightHip = rot(122 + 14 * s, 0, 16), LeftHip = rot(122 - 14 * s, 0, -16), RightKnee = rot(-34 - 12 * s), LeftKnee = rot(-34 + 12 * s) })
end
-- 1. the edge
shot(T.edge, T.bet, "edge", function(t, u)
	face(th, "Cocky") face(me, "Sad")
	local w = t * 9 local tip = 5 * math.sin(t * 3.1)
	pose(me, stand(me, P(12.9, -1.9), F) * A(rad(-3 - tip), 0, 0), nil, nil, nil, { Waist = rot(4 + tip), Neck = rot(-9 - tip), Right = rot(90 + 46 * math.sin(w), 0, 42 + 18 * math.cos(w)), Left = rot(90 + 46 * math.sin(w + 2), 0, -42 - 18 * math.cos(w + 2)), RightElbow = rot(12), LeftElbow = rot(12), RightHip = rot(-4), LeftHip = rot(6) })
	pose(th, stand(th, P(12.7, 1.9), F), nil, nil, nil, { Waist = rot(-4), Neck = rot(-5, -30 * ease((t - 0.9) / 0.3), 0), Right = rot(-4, 0, 40), Left = rot(-4, 0, -40), RightElbow = rot(12, 0, -82), LeftElbow = rot(12, 0, 82) })
end, function(t, u) local z = ease(u / 2.3) return look(P(lerp(25.0, 21.6, z), -0.6, lerp(8.0, 9.4, z)), P(lerp(13.0, 13.4, z), 0, lerp(1.5, -0.1, z)), lerp(52, 72, z), 2.5 * math.sin(t * 1.5)) end)
S.throw({ "Chunk1", "Chunk2" }, 0.35, 2.0, 5, 3, P(13.3, -1.9, 0.2), F * 1.6, 0.8, 1.2, -25, 0.45, 0.7)
-- 2. « Loser pays. »
shot(T.bet, T.set, "bet", function(t, u)
	face(th, "Cocky") face(me, u > 0.55 and "Angry" or "None")
	local toss = math.abs(math.sin(u * 5.2))
	pose(th, stand(th, P(0, 1.85), (F + LEFT * 0.45).Unit), nil, nil, nil, { Neck = rot(2, 16, -4), Waist = rot(3, 0, 0), Left = rot(-4, 0, -38), LeftElbow = rot(12, 0, 80), Right = rot(46, 0, 10), RightElbow = rot(54) })
	purse.set(C(at(th, "RightHand").Position + F * 0.25 + UP * (0.75 + 1.5 * toss)) * A(0, t * 2, 0))
	pose(me, stand(me, P(0, -1.85), (F + RIGHT * 0.45).Unit), nil, nil, nil, { Neck = rot(2 - 10 * math.max(0, math.sin((u - 0.6) * 12)) * clamp((u - 0.6) * 9) * clamp((1.15 - u) * 9), -18, 0), Waist = rot(1), Right = rot(4, 0, 10), Left = rot(4, 0, -10), RightElbow = rot(14), LeftElbow = rot(14) })
end, function(t, u) return look(P(lerp(13.4, 12.2, ease(u / 1.3)), 0.2, 3.0), P(0, 0.2, 4.0), 54) end)
-- 3. three, two, one
local function ready(q) return { Waist = rot(-34 - 6 * q), Neck = rot(36 + 4 * q), Right = rot(-34, 0, 12), RightElbow = rot(76), Left = rot(62, 0, -10), LeftElbow = rot(70), RightHip = rot(66 + 8 * q, 0, 4), RightKnee = rot(-78 - 8 * q), LeftHip = rot(-18, 0, -4), LeftKnee = rot(-28), RightAnkle = rot(12) } end
shot(T.set, T.run, "set", function(t, u)
	face(th, "Cocky") face(me, "Angry")
	local q = ease(u / 1.1) local eye = u > 0.42 and u < 0.95 and 1 or 0
	local a, b = ready(q), ready(q) a.Neck = rot(38, 26 * eye * ease((u - 0.42) / 0.12), 0) b.Neck = rot(38, -26 * eye * ease((u - 0.42) / 0.12), 0)
	pose(me, stand(me, P(-10, -2.1, -0.62 - 0.1 * q), F), nil, nil, nil, a) pose(th, stand(th, P(-10, 2.1, -0.62 - 0.1 * q), F), nil, nil, nil, b)
end, function(t, u) return look(P(lerp(4.6, 2.8, u / 1.25), 0, 1.7), P(-10, 0, 3.4), 52) end)
-- 4. they go
local function runner(who, t, f, r, s) pose(who, stand(who, P(f, r), F), clip(who == me and "Lion.Run.F" or "Mirage.Run.F", t * 1.15 + s)) end
shot(T.run, T.leap, "run", function(t, u)
	face(th, "Cocky") face(me, "Angry")
	local f = -10 + 16.6 * u * clamp(0.55 + u)
	runner(me, t, f, -2.1, 0) runner(th, t, f + 1.5 * ease(u / 0.8), 2.1, 0.2)
end, function(t, u) local f = -10 + 16.6 * u * clamp(0.55 + u) local b = 0.1 * math.abs(math.sin(t * 9)) return look(P(f + 12.2, -0.4, 2.0 + b), P(f, 0, 3.6), 57, 1.6 * math.sin(t * 9)) end)
S.smoke(T.run + 0.04, P(-11, -2.1, 0.5), 0.8, 5, 0.45, 2)
S.smoke(T.run + 0.04, P(-11, 2.1, 0.5), 0.8, 5, 0.45, 4)
-- 5. over the drop
local J0, J1 = T.leap + 0.10, T.leap + 1.36
local function over(t, d, h) local q = clamp((t - J0 - d) / (J1 - J0)) return lerp(12.9, 43.2, q), h * 4 * q * (1 - q), q end
shot(T.leap, T.roll, "leap", function(t, u)
	face(th, "Cocky") face(me, "Angry")
	local f1, y1, q1 = over(t, 0.1, 7.4) local f2, y2, q2 = over(t, 0, 6.2)
	if q1 <= 0 then runner(me, t, 12.9 - (J0 + 0.1 - t) * 17, -2.1, 0) elseif q1 < 1 then pose(me, stand(me, P(f1, -2.1, y1), F) * A(rad(-360 * ease((q1 - 0.28) / 0.44)), 0, 0), clip("Lion.Jump.Leap", clamp(q1 * 0.6, 0, 0.5)), nil, nil, q1 > 0.25 and q1 < 0.75 and { Waist = rot(-30), RightHip = rot(104), LeftHip = rot(104), RightKnee = rot(-118), LeftKnee = rot(-118), Right = rot(70, 0, 10), Left = rot(70, 0, -10), RightElbow = rot(50), LeftElbow = rot(50) } or nil) else runner(me, t, 43.2 + (t - J1 - 0.1) * 15, -2.1, 0) end
	if q2 <= 0 then runner(th, t, 12.9 - (J0 - t) * 17, 2.1, 0.2) elseif q2 < 1 then pose(th, stand(th, P(f2, 2.1, y2), F), nil, nil, nil, { Waist = rot(6), Neck = rot(-4), Right = rot(150, 0, 34), Left = rot(150, 0, -34), RightHip = rot(76), RightKnee = rot(-30), LeftHip = rot(-42), LeftKnee = rot(-46) }) else runner(th, t, 43.2 + (t - J1) * 15, 2.1, 0.2) end
end, function(t, u) local q = clamp((t - J0) / (J1 - J0)) return look(P(lerp(17, 40, q), -18.5, lerp(11.5, 10.5, q)), P(lerp(13.6, 41.9, q), 0, 2.2 + 3.4 * 4 * q * (1 - q)), 60, lerp(4, -4, q)) end)
S.smoke(J1 + 0.02, P(43.2, 2.1, 0.4), 0.9, 6, 0.5, 14)
S.smoke(T.roll + 0.16, P(42, -1.6, 0.4), 0.9, 6, 0.5, 15)
-- 6. he plays dirty
shot(T.roll, T.brag, "roll", function(t, u)
	face(th, "Cocky") face(me, u > 0.45 and u < 0.95 and "Sad" or "Angry")
	local push = ease((u - 0.16) / 0.2)
	local bf = 50.0 - 12 * math.max(0, u - 0.3) local br = lerp(0.8, -1.6, ease((u - 0.3) / 0.35))
	local bc = C(P(bf, br, 1.29)) * A(0, 0, math.pi / 2) * A(0, (bf - 50) / 1.29, 0)
	roll.set(bc) lid.CFrame = bc * A(0, 0, math.pi / 2)
	local back = 7 * math.max(0, u - 1.15)
	pose(th, stand(th, P(52.4 - 0.5 * push + back, 0.8, back > 0 and 0.5 * math.abs(math.sin(t * 9)) or 0), (-F + LEFT * 0.35).Unit), nil, nil, nil, u < 0.75 and { Waist = rot(-22 * push), Neck = rot(18 * push, 0, 0), Right = rot(lerp(30, 88, push), 0, 0), Left = rot(lerp(30, 88, push), 0, 0), RightElbow = rot(lerp(90, 6, push)), LeftElbow = rot(lerp(90, 6, push)), RightHip = rot(36 * push), RightKnee = rot(-40 * push), LeftHip = rot(-24 * push), LeftKnee = rot(-12) } or { Waist = rot(6 + 4 * math.sin(t * 20)), Neck = rot(12), Right = rot(150, 0, 26), RightElbow = rot(30), Left = rot(150, 0, -26), LeftElbow = rot(30) })
	local f = 41.2 + 4.6 * u local q = clamp((u - 0.45) / 0.6) local fall = clamp(1 - u / 0.16)
	if q > 0 and q < 1 then pose(me, stand(me, P(f, -1.6, 4.4 * 4 * q * (1 - q)), (F + LEFT * 0.3).Unit), nil, nil, nil, { Waist = rot(-8), Neck = rot(4, 12, 0), Right = rot(64, 0, 62), Left = rot(64, 0, -62), RightElbow = rot(16), LeftElbow = rot(16), RightHip = rot(96, 0, 24), LeftHip = rot(96, 0, -24), RightKnee = rot(-36), LeftKnee = rot(-36) }) else pose(me, stand(me, P(f, -1.6, 2.4 * fall), (F + LEFT * 0.2).Unit), clip("Lion.Run.F", t * 1.05)) end
end, function(t, u) return look(P(lerp(47.0, 47.6, ease(u / 1.7)), -24, 4.0), P(lerp(47.0, 47.6, ease(u / 1.7)), 0, 4.0), 54) end)
S.smoke(T.roll + 0.32, P(50.6, 0.2, 0.6), 0.7, 5, 0.4, 21)
-- 7. he wins too early
shot(T.brag, T.splash, "brag", function(t, u)
	face(th, "Cocky") tub.set(upright(TUB)) water.CFrame = C(TUB + UP * 2.62) * A(0, 0, math.pi / 2)
	gate.set(CFrame.lookAt(P(59, 0), P(58, 0)))
	local f = lerp(47.4, 53.4, u / 1.45) local h = math.abs(math.sin(t * 9))
	pose(th, stand(th, P(f, 2.4, 0.7 * h), -F), nil, nil, nil, { Waist = rot(6, 8 * math.sin(t * 9), 0), Neck = rot(6, 0, 8 * math.sin(t * 9)), Right = rot(162 + 12 * math.sin(t * 18), 0, 26), Left = rot(162 - 12 * math.sin(t * 18), 0, -26), RightElbow = rot(26), LeftElbow = rot(26), RightHip = rot(20 + 40 * math.sin(t * 9), 0, 6), LeftHip = rot(20 - 40 * math.sin(t * 9), 0, -6), RightKnee = rot(-46), LeftKnee = rot(-46) })
end, function(t, u) return look(P(lerp(36.5, 41.1, u / 1.45), 1.4, 3.6), P(54.5, 1.9, 3.6), 52) end)
-- 8. splash
shot(T.splash, T.fin, "splash", function(t, u)
	tub.set(upright(TUB)) water.CFrame = C(TUB + UP * 2.62) * A(0, 0, math.pi / 2) gate.set(CFrame.lookAt(P(59, 0), P(58, 0)))
	local q = clamp(u / 0.26) face(th, "Scared")
	local a = stand(th, P(53.4, 2.4, 0.4), -F) local b = CFrame.lookAt(TUB + UP * 3.15, TUB + UP * 3.15 - F) * A(rad(24), 0, 0)
	local s = math.sin(t * 24) * clamp((u - 0.3) * 4) * math.exp(-(u - 0.3) * 1.4)
	pose(th, a:Lerp(b, q) + UP * 2.4 * 4 * q * (1 - q) * 0.5, nil, nil, nil, { Waist = rot(8 * q), Neck = rot(14 * q), Right = rot(lerp(160, 92, q) + 26 * s, 0, lerp(26, 64, q)), Left = rot(lerp(160, 92, q) - 26 * s, 0, -lerp(26, 64, q)), RightElbow = rot(20), LeftElbow = rot(20), RightHip = rot(122 * q + 20 * s, 0, 18), LeftHip = rot(122 * q - 20 * s, 0, -18), RightKnee = rot(-30 * q), LeftKnee = rot(-30 * q) })
end, function(t, u) local k = shake(u - 0.26, 1.2) return look(P(43.6, -1.0 + 0.3 * k, 5.4 + 0.3 * k), P(55.5, 2.1, 3.9 + 0.2 * k), 48, 2 * k) end)
S.throw({ "Drop" }, T.splash + 0.26, 0.88, 34, 8, TUB + UP * 3.2, V(0, 0, 0), 6.5, 17, 25.35, 0.5)
S.smoke(T.splash + 0.27, TUB + UP * 3.4, 1.3, 7, 0.4, 25)
-- 9. the line
shot(T.fin, T.last, "fin", function(t, u)
	face(me, "Angry") face(th, "Scared") tub.set(upright(TUB)) water.CFrame = C(TUB + UP * 2.62) * A(0, 0, math.pi / 2) dunk(t, 0.5)
	gate.set(CFrame.lookAt(P(59, 0), P(60, 0)))
	local e = t - T.cross local f = e < 0 and 59 + e * 15 or 59 + 2.6 * out2(e / 0.42)
	if e < 0.14 then runner(me, t, f, -1.3, 0) else local j = clamp((e - 0.2) / 0.5) face(me, "None") pose(me, stand(me, P(f, -1.3, 2.0 * 4 * j * (1 - j)), F), nil, nil, nil, { Waist = rot(8), Neck = rot(8), Right = rot(166, 0, 30), Left = rot(166, 0, -30), RightElbow = rot(10), LeftElbow = rot(10), RightHip = rot(14, 0, 14), LeftHip = rot(14, 0, -14), RightKnee = rot(-24 * (j < 1 and 1 or 0)), LeftKnee = rot(-24 * (j < 1 and 1 or 0)) }) end
end, function(t, u) local e = t - T.cross local k = shake(e, 0.7) return look(P(71.0, -0.4 + 0.3 * k, 2.7), P(58, 0.1, lerp(4.3, 4.6, ease(u / 1.9)) + 0.2 * k), lerp(62, 58, ease(u / 1.9)), k) end)
S.throw({ "Coin" }, T.cross, 1.2, 26, 17, P(59.4, 0, 7.6), F * 2, 5, 9, 25.35, 0.8)
-- 10. « Best of three? »
shot(T.last, T.stop, "last", function(t, u)
	face(me, "None") face(th, u > 0.5 and "Cocky" or "Scared") tub.set(upright(TUB)) water.CFrame = C(TUB + UP * 2.62) * A(0, 0, math.pi / 2) dunk(t, u < 0.6 and 0.3 or 0.12)
	local toss = math.abs(math.sin(u * 4.4)) local no = clamp((u - 1.5) * 6) * clamp((2.5 - u) * 6) * math.sin((u - 1.5) * 15)
	pose(me, stand(me, P(56.7, -1.75), (F + RIGHT * 0.3).Unit), nil, nil, nil, { Neck = rot(4, -12 + 24 * no, 0), Waist = rot(3 + 1.5 * math.sin(t * 2.4)), Right = rot(48, 0, 8), RightElbow = rot(54), Left = rot(-4, 0, -40), LeftElbow = rot(12, 0, 82) })
	purse.set(C(at(me, "RightHand").Position + F * 0.25 + UP * (0.75 + 1.7 * toss)) * A(0, t * 2, 0))
end, function(t, u) return look(P(lerp(71.0, 69.6, ease(u / 4)), 0.3, 3.4), P(55.5, 0.35, 3.9), 52) end)
for i = 0, 5 do S.throw({ "Drop" }, T.last + 0.3 + i * 0.7, 0.6, 2, 40 + i, TUB + F * 0.9 + UP * 3.0, F * 1.2, 0.6, 1.5, 25.35, 0.28) end
return S.go(T.stop)
