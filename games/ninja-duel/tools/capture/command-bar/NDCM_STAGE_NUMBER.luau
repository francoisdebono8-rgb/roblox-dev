-- ================================================================ « WATCH THE NUMBER. »
local function site(O, F, RT) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end
local W, WF, WR = site(V(81.6, 0, -2377), V(-1, 0, 0), V(0, 0, -1))       -- the street wall
local R2, RF, RR = site(V(70, 25.35, -2135), V(0, 0, -1), V(1, 0, 0))     -- the roof
local L, LF, LR = site(V(-112, 0, -2107.5), V(-1, 0, 0), V(0, 0, -1))     -- the lane
local Q, QF, QR = site(V(0, 0, 0), V(-1, 0, 0), V(0, 0, -1))              -- the arena
S.clock = 14.4
for _, d in workspace.NinjaDuelArenaDress:GetDescendants() do if d:IsA("TextLabel") and d:FindFirstAncestor("Banner") then d.Text = #d.Text > 4 and "最\n強\n決\n定" or "闘" end end   -- the banners: "who is the strongest"
S.hide = function(x) local n = x.Name return (n == "Leaves" or n == "Trunk" or n == "Perch" or n == "Branch") and (x.Position - V(70, x.Position.Y, -2365)).Magnitude < 26 end
local rgb = Color3.fromRGB
local SK = { rgb(236, 190, 148), rgb(150, 98, 66), rgb(222, 168, 128), rgb(110, 72, 52), rgb(244, 208, 176) }
local me = actor("hero")
local r1 = S.player(rgb(214, 96, 150), rgb(52, 50, 58), rgb(64, 42, 32), SK[1])
local r2 = S.player(rgb(134, 92, 178), rgb(44, 40, 60), rgb(226, 214, 190), SK[2])
local r3 = S.player(rgb(206, 84, 72), rgb(60, 48, 46), rgb(40, 36, 44), SK[3])
local top = S.player(rgb(226, 170, 52), rgb(34, 32, 42), rgb(44, 34, 40), SK[5], false, true)
local mob, tint = {}, { rgb(214, 122, 60), rgb(76, 122, 190), rgb(88, 160, 112), rgb(190, 72, 96), rgb(222, 184, 74), rgb(120, 96, 170), rgb(92, 98, 112) }
for i = 1, 14 do mob[i] = S.player(tint[(i - 1) % 7 + 1], i % 2 == 0 and rgb(46, 44, 54) or rgb(92, 74, 60), ({ rgb(48, 36, 30), rgb(196, 150, 80), rgb(120, 60, 40), rgb(30, 30, 38), rgb(206, 200, 196) })[(i - 1) % 5 + 1], SK[(i * 2) % 5 + 1], true) end
S.all = { me, r1, r2, r3, top, table.unpack(mob) }
local nMe, n1, n2, n3, nT = S.number(me), S.number(r1), S.number(r2), S.number(r3), S.number(top)
local nMob = {} for i, m in mob do nMob[i] = S.number(m) end
local band, holeP, log, drop = prop("TailA", 0.9), prop("Hole", 0.86), prop("Log").ink(), prop("Drop", 0.21)
local rub = {} for i = 1, 6 do rub[i] = prop("Chunk" .. ((i - 1) % 3 + 1), 0.9) end
S.props = { band, holeP, log, drop, table.unpack(rub) }
local T = { a = 0, hit1 = 0.62, wall = 0.86, a2 = 1.75, up1 = 2.05, b = 2.95, stomp = 3.35, up2 = 4.25, c = 4.75, hit3 = 5.38, up3 = 6.05, d = 6.6, e = 7.7, x1 = 8.05, x2 = 8.55, x3 = 9.05, f = 9.55, swap = 9.85, slam = 10.62, g = 11.35, up4 = 11.65, h = 12.7, look = 14.0, stop = 16.4 }
S.T = T
local home = me.m.Parent                                              -- the crowd is only there when a shot shows it
S.pre = function(t) for _, m in mob do local want = (_G.StageCrowd and t >= T.d) and home or nil if m.m.Parent ~= want then m.m.Parent = want end end end
local function pop(t, at0) local e = t - at0 return e > 0 and math.exp(-e * 6) * math.cos(e * 16) or 0 end
local function quiet() n1() n2() n3() nT() for _, n in nMob do n() end end
local GUARD = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
local function cheer(m, t, s) local h = math.abs(math.sin(t * 6 + s)) return { Neck = rot(4, 0, 6 * math.sin(t * 5 + s)), Right = rot(150 + 16 * math.sin(t * 11 + s), 0, 14), RightElbow = rot(20), Left = s % 2 < 1 and rot(150 - 16 * math.sin(t * 11 + s), 0, -14) or rot(20, 0, -10), LeftElbow = rot(24) }, 0.55 * h end
local function crowd(t, list) for i, q in list do local set, h = cheer(mob[i], t, i * 1.7) pose(mob[i], stand(mob[i], q[1] + UP * h, q[2]), nil, nil, nil, set) end end
local function stuck(who, t) local s = math.sin(t * 17) pose(who, CFrame.lookAt(W(0.35, 0, 3.35), W(0.35, 0, 2.35), -WF), nil, nil, nil, { Right = rot(176, 0, 2), Left = rot(176, 0, -2), RightHip = rot(14 + 30 * s, 0, 12), LeftHip = rot(14 - 30 * s, 0, -12), RightKnee = rot(-34 - 22 * s), LeftKnee = rot(-34 + 22 * s) }) end
-- 1. fire: straight through a wall
shot(T.a, T.a2, "fire", function(t, u)
	quiet() face(me, "Angry") nMe(99) n1(50)
	local e, w = t - T.hit1, t - T.wall
	local d = clamp((e + 0.52) / 0.52) local land = clamp((e - 0.04) / 0.3)
	pose(me, stand(me, W(lerp(14.2, 7.6, d) - 0.7 * land, 0, e < 0 and 3.4 * 1.9 * d * (1 - d * 0.70) or lerp(1.95, 0, land * land)), -WF), e > 0.34 and clip("Lion.Land", e - 0.34) or clip("Lion.FlyingKick", clamp(0.1 + e * 0.5, 0, 0.2)))
	S.tail(me, band, t, 0, 14)
	local a0 = stand(r1, W(5.3, 0), (WF - WR * 0.7).Unit)
	if e < 0.03 then pose(r1, a0, nil, nil, nil, GUARD)
	elseif w < 0 then local q = clamp((e - 0.03) / (T.wall - T.hit1 - 0.03)) pose(r1, a0:Lerp(CFrame.lookAt(W(0.35, 0, 3.35), W(0.35, 0, 4.35), -WF), q), nil, nil, nil, { Right = rot(lerp(60, 176, q), 0, lerp(40, 2, q)), Left = rot(lerp(60, 176, q), 0, lerp(-40, -2, q)), RightHip = rot(40, 0, 10), LeftHip = rot(24, 0, -10) })
	else n1() stuck(r1, t) holeP.set(CFrame.lookAt(W(0.04, 0, 3.3), W(1, 0, 3.3))) end
end, function(t, u) local w = t - T.wall local k = shake(t - T.hit1, 0.9) + shake(w, 1.8, 60) local pan = ease((t - T.hit1) / 0.34) return look(W(lerp(9.8, 6.4, pan), lerp(-13.4, -11.6, pan) + 0.3 * k, 3.4 + 0.3 * k), W(lerp(7.8, 2.6, pan), 0, 4.1 + 0.3 * k), 60, 2.2 * k) end)
S.power(T.hit1, "Fire", W(6.0, -0.3, 3.7), -WF) S.power(T.wall, "Fire", W(1.2, -0.4, 3.5), WF)
S.smoke(T.wall, W(0.9, 0, 3.2), 2.0, 9, 0.66, 9)
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.wall, 0.95, 20, 4, W(0.4, 0, 3.6), WF * 7, 5, 13, 0, 1.0)
-- 1b. his number is yours
shot(T.a2, T.b, "take1", function(t, u)
	quiet() face(me, "Angry") nMe(t < T.up1 and 99 or 50, pop(t, T.up1))
	holeP.set(CFrame.lookAt(W(0.04, 0, 3.3), W(1, 0, 3.3))) stuck(r1, t)
	for i, q in rub do local a = i * 2.3 q.set(C(W(0.8 + 0.4 * (i % 3), math.cos(a) * (0.8 + 0.4 * i), 0.3)) * A(0.3 * i, a, 0.2 * i)) end
	pose(me, stand(me, W(5.6, 1.35), WF), nil, nil, nil, { Neck = rot(6, -10, 0), Waist = rot(-4 + 2 * math.sin(t * 6)), Right = rot(46 + 4 * math.sin(t * 9), 0, -16), RightElbow = rot(84), Left = rot(-4, 0, -26), LeftElbow = rot(26) }) S.tail(me, band, t, 46, 10)
	for i, w in { r2, r3 } do local set, h = cheer(w, t, i * 1.7) pose(w, stand(w, W(2.2, i == 1 and -2.9 or 4.7, h), (WF + WR * (i == 1 and 0.4 or -0.4)).Unit), nil, nil, nil, set) end
end, function(t, u) return look(W(lerp(17.6, 16.2, ease(u / 1.2)), 0.7, 3.4), W(3, 0.75, 4.9), 56) end)
-- 2. earth: the roof throws him out
shot(T.b, T.c, "earth", function(t, u)
	quiet() face(me, "Angry") nMe(t < T.up2 and 50 or 12, pop(t, T.up2)) n2(t < T.up2 and 12 or nil)
	local e = t - T.stomp local lift = clamp((e + 0.34) / 0.2) * (1 - clamp((e + 0.07) / 0.07))
	pose(me, stand(me, R2(-4.1, -1.0, e < 0 and 0.5 * lift or -0.38 * math.exp(-e * 2.2)), (RF - RR * 0.5).Unit), nil, nil, nil, { Waist = rot(e < 0 and 6 or -20 * math.exp(-e * 1.5)), Neck = rot(4, 14, 0), Right = rot(lerp(30, 116, lift) * (e < 0 and 1 or 0.5), 0, 26), Left = rot(lerp(30, 116, lift) * (e < 0 and 1 or 0.5), 0, -26), RightElbow = rot(40), LeftElbow = rot(40), RightHip = rot(e < 0 and 96 * lift or 40 * math.exp(-e * 2)), RightKnee = rot(e < 0 and -104 * lift or -52 * math.exp(-e * 2)), LeftHip = rot(e < 0 and -4 or 22 * math.exp(-e * 2)), LeftKnee = rot(e < 0 and -8 or -46 * math.exp(-e * 2)) }) S.tail(me, band, t, 10, 12)
	local f = e - 0.50
	if f < 0 then pose(r2, stand(r2, R2(4.0, -1.0), (-RF - RR * 0.6).Unit), nil, nil, nil, GUARD)
	else pose(r2, stand(r2, R2(4.0 - 2.2 * f, -1.0, 22 * f - 15 * f * f), (-RF - RR * 0.4).Unit) * A(rad(300 * f), 0, rad(80 * f)), clip("Lion.Knockback", 0.15), { Right = rot(0, 0, 60), Left = rot(0, 0, -60) }) end
end, function(t, u) local e = t - T.stomp local k = shake(e, 0.8) + shake(e - 0.18, 0.8) + shake(e - 0.5, 1.5) return look(R2(-0.2, lerp(-22.6, -21.2, ease(u / 1.6)) + 0.3 * k, 7.8 + 0.3 * k), R2(-0.1, 0, 4.7 + 0.3 * k), 54, 2 * k) end)
for i, q in { { 0.04, -1.9 }, { 0.20, 0.1 }, { 0.36, 2.1 }, { 0.50, 4.0 } } do S.power(T.stomp + q[1], "Earth", R2(q[2], -1.0, 0.1), RF, { sig = "EarthSpike" }) S.smoke(T.stomp + q[1], R2(q[2], -1.6, 0.5), 0.8, 4, 0.4, 20 + i) end
-- 3. lightning: past him before he moves
shot(T.c, T.d, "bolt", function(t, u)
	quiet() face(me, "Angry") nMe(t < T.up3 and 12 or 2, pop(t, T.up3)) n3(t < T.up3 and 2 or nil)
	local e = t - T.hit3 local d = clamp((e + 0.16) / 0.26)
	if e < -0.16 then pose(me, stand(me, L(1.2, 3.6, -0.5), (-LR + LF * 0.7).Unit), nil, nil, nil, { Waist = rot(-36), Neck = rot(34, 6, 0), Right = rot(-40, 0, 14), RightElbow = rot(20), Left = rot(48, 0, -10), LeftElbow = rot(70), RightHip = rot(70, 0, 6), RightKnee = rot(-84), LeftHip = rot(-20, 0, -6), LeftKnee = rot(-28) })
	elseif d < 1 then pose(me, stand(me, L(1.6, lerp(3.6, -2.9, d), -0.25), -LR), clip("Lion.DashAttack", 0.16))
	else local h = clamp((e - 0.55) / 0.2) pose(me, stand(me, L(1.8, -2.9, -0.45 * (1 - h)), (-LR * lerp(1, 0.25, h) + LF * lerp(0.35, 1, h)).Unit), nil, nil, nil, { Waist = rot(lerp(-26, 0, h)), Neck = rot(lerp(24, 4, h)), Right = rot(lerp(96, 6, h), 0, lerp(10, 16, h)), RightElbow = rot(lerp(6, 20, h)), Left = rot(lerp(-50, 4, h), 0, -16), LeftElbow = rot(20), RightHip = rot(lerp(62, 0, h)), RightKnee = rot(lerp(-70, 0, h)), LeftHip = rot(lerp(-34, 0, h)), LeftKnee = rot(lerp(-16, 0, h)) }) end
	S.tail(me, band, t, d > 0 and d < 1 and 0 or 44, 12)
	local z = clamp((e - 0.42) / 0.34) local j = e > 0 and e < 0.5 and 7 * math.sin(t * 95) or 0
	if z <= 0 then pose(r3, stand(r3, L(0.2, 0), (LR + LF * 0.6).Unit), nil, nil, nil, e < 0 and GUARD or { Waist = rot(6, 0, j), Neck = rot(14, 0, -j), Right = rot(30 + j, 0, 60), Left = rot(30 - j, 0, -60), RightElbow = rot(30), LeftElbow = rot(30), RightKnee = rot(-10 - j), LeftKnee = rot(-10 + j) })
	else local s0, s1 = stand(r3, L(0.2, 0), (LR + LF * 0.6).Unit), S.lie(L(-0.4, 0.8), (LF - LR * 0.6).Unit, 90) pose(r3, s0:Lerp(s1, z * z), nil, nil, nil, { Right = rot(20, 0, 70), Left = rot(20, 0, -70), RightHip = rot(8, 0, 12), LeftHip = rot(8, 0, -12) }) end
end, function(t, u) local k = shake(t - T.hit3, 1.4) local z = ease((t - T.hit3 - 0.5) / 0.3) return look(L(lerp(17.4, 14.4, z), lerp(0.5, -1.6, z) + 0.3 * k, 3.2 + 0.3 * k), L(0, lerp(0.25, -1.7, z), lerp(4.1, 4.5, z) + 0.2 * k), 56, 2 * k) end)
S.power(T.hit3, "Lightning", L(1.0, 0, 3.6), -LR) S.power(T.hit3 + 0.24, "Lightning", L(0.9, 0, 3.8), -LR, { heavy = false })
-- 4. the final: number two against number one
local STANDS = {} for i = 1, 14 do local row = i <= 7 and 0 or 1 local c = ((i - 1) % 7) - 3 STANDS[i] = { Q(-9 - 3.0 * row, c * 2.7 + row * 1.3, 1.1 * row), QF } end
shot(T.d, T.e, "versus", function(t, u)
	quiet() face(me, "Angry") nMe(2) nT(1, 0, true)
	local b = 2 * math.sin(t * 6)
	pose(me, stand(me, Q(0, 2.5), (-QR + QF * lerp(1.3, 0.55, ease(u / 0.5))).Unit), nil, nil, nil, GUARD, nil) S.tail(me, band, t, 44, 12)
	pose(top, stand(top, Q(0, -2.5), (QR + QF * 1.1).Unit), nil, nil, nil, { Neck = rot(8, -6, 0), Waist = rot(b * 0.4), Right = rot(46, 0, -26), Left = rot(42, 0, 26), RightElbow = rot(100), LeftElbow = rot(100) }) crowd(t, STANDS)
end, function(t, u) return look(Q(lerp(17.2, 15.0, ease(u / 1.1)), 0, 2.6), Q(0, 0, 4.2), 50) end)
local function trade(t, k, a, b) return end
shot(T.e, T.f, "trade", function(t, u)
	quiet() face(me, "Angry") nMe(2) nT(1, 0, true) crowd(t, STANDS)
	local a, b, c = t - T.x1, t - T.x2, t - T.x3
	local sa, sb, sc = out2(a / 0.26), out2(b / 0.26), out2(c / 0.3)
	local rm = 1.75 + (a > 0 and 0.35 * sa or 0) + (c > 0 and 1.0 * sc or 0) - (b > -0.3 and 0.5 * ease((b + 0.3) / 0.24) or 0)
	local rt = -1.75 - (b > 0 and 1.3 * sb or 0) + (c > -0.32 and 1.3 * ease((c + 0.32) / 0.26) or 0)
	local pm = a > -0.24 and a < 0.3 and clip("Lion.Light1", clamp(0.2 + a, 0, 0.45)) or b > -0.26 and b < 0.3 and clip("Lion.Light3", clamp(0.2667 + b, 0, 0.5)) or c > 0 and clip("Lion.Knockback", clamp(0.05 + c * 0.4, 0, 0.2)) or nil
	local pt = b > 0 and b < 0.3 and clip("Lion.Knockback", 0.1) or c > -0.26 and clip("Lion.Light3", clamp(0.2667 + c, 0, 0.46)) or nil
	pose(me, stand(me, Q(0.4, rm), (-QR + QF * 0.35).Unit), pm, nil, nil, not pm and GUARD or nil) S.tail(me, band, t, 20, 14)
	pose(top, stand(top, Q(0.4, rt), (QR + QF * 0.35).Unit), pt, nil, nil, not pt and (a > -0.1 and a < 0.3 and { Right = rot(84, 0, -26), Left = rot(80, 0, 26), RightElbow = rot(96), LeftElbow = rot(96), Waist = rot(-6), RightHip = rot(-18, 0, 6), LeftHip = rot(30, 0, -6), LeftKnee = rot(-34) } or GUARD) or nil)
end, function(t, u) local k = shake(t - T.x1, 0.6) + shake(t - T.x2) + shake(t - T.x3, 1.2) return look(Q(17.4, 0.3 * k, 2.9 + 0.3 * k), Q(0, 0.2, 4.1 + 0.2 * k), 48, 2 * k) end)
S.smoke(T.x1, Q(1.0, 0, 4.3), 0.7, 5, 0.32, 41) S.power(T.x2, "Fire", Q(1.2, -1.2, 3.8), -QR) S.power(T.x3, "Wind", Q(1.2, 1.2, 3.8), QR)
-- 5. a log, then the sky falls on him
shot(T.f, T.g, "slam", function(t, u)
	quiet() crowd(t, STANDS)
	local s, e = t - T.swap, t - T.slam
	face(me, "Angry") nT(e < 0.03 and 1 or nil, 0, true)
	if s < 0.02 then nMe(2) pose(me, stand(me, Q(0.4, 1.6), (-QR + QF * 0.5).Unit), nil, nil, nil, GUARD) S.tail(me, band, t, 30, 14) log.set(nil)
	else local a = -16 * math.exp(-s * 3.4) * math.cos(s * 15) * clamp(s * 12) if e < 0.02 then log.set(CFrame.lookAt(Q(0.4, 1.8), Q(9, 1.8)) * A(0, 0, rad(a)) * C(0, 1.97, 0)) else log.set(nil) end
		if e > -0.42 then local d = clamp((e + 0.42) / 0.42) nMe(2) pose(me, stand(me, Q(0.6, lerp(1.6, 0.1, d), e < 0 and 15 * (1 - d * d) + 0.2 or -0.5 * math.exp(-e * 2)), (-QR * 0.6 + QF).Unit), e < 0 and clip("Lion.Slam", clamp(0.05 + d * 0.2, 0, 0.25)) or nil, nil, nil, e < 0 and { Waist = rot(-24), Right = rot(lerp(170, 60, d), 0, 6), RightElbow = rot(10), Left = rot(-30, 0, -40), RightHip = rot(70), RightKnee = rot(-90), LeftHip = rot(20), LeftKnee = rot(-60) } or { Waist = rot(-34 * math.exp(-e * 1.6)), Neck = rot(20), Right = rot(58, 0, 4), RightElbow = rot(6), Left = rot(-46, 0, -34), RightHip = rot(76 * math.exp(-e)), RightKnee = rot(-92 * math.exp(-e)), LeftHip = rot(-14), LeftKnee = rot(-60 * math.exp(-e)) }) S.tail(me, band, t, 20, e < 0 and 60 or 14) else nMe() pose(me, stand(me, Q(0.6, 1.6, 70), QF)) S.tail(me, band, t, 0, 14) end end
	local q = out2((s + 0.26) / 0.26)
	if e < 0.02 then pose(top, stand(top, Q(0.4, lerp(-4.6, -0.7, q)), (QR + QF * lerp(0.25, 0.7, ease((s - 0.25) / 0.15))).Unit), s < 0.24 and clip("Lion.Light3", clamp(0.2667 + s, 0, 0.4)) or nil, s > 0.24 and { Neck = rot(lerp(0, 44, ease((s - 0.34) / 0.14))) } or nil, nil, s > 0.24 and { Right = rot(20, 0, 34), Left = rot(20, 0, -34), RightElbow = rot(60), LeftElbow = rot(60), Neck = rot(lerp(0, 44, ease((s - 0.34) / 0.14))) } or nil)
	else pose(top, S.lie(Q(0.4 - 0.4 * e, -2.6 - 2.2 * out2(e / 0.4), 2.0 * math.max(0, math.sin(clamp(e / 0.36) * math.pi)) ), (QF - QR * 0.4).Unit, 90), nil, nil, nil, { Right = rot(20, 0, 72), Left = rot(20, 0, -72), RightHip = rot(20, 0, 14), LeftHip = rot(8, 0, -14), LeftKnee = rot(-30) }) end
end, function(t, u) local e = t - T.slam local k = shake(t - T.swap, 0.5) + shake(e, 2.2, 62) local up = ease((t - T.swap - 0.2) / 0.2) * (1 - ease((e + 0.2) / 0.16)) return look(Q(16.4, 0.3 * k, 2.8 + 0.3 * k), Q(0, 0, 4.0 + 3.0 * up + 0.3 * k), lerp(51, 62, up), 2.4 * k) end)
S.smoke(T.swap, Q(0.8, 1.6, 3.2), 2.0, 9, 0.55, 45)
S.power(T.slam, "Fire", Q(1.2, -0.3, 2.4), -UP) S.power(T.slam, "Fire", Q(0.6, 0, 0.3), -QR, { style = "chakraleap" }) S.power(T.slam + 0.05, "Earth", Q(-2.2, 2.4, 0.1), QF, { sig = "EarthSpike" }) S.power(T.slam + 0.08, "Earth", Q(-2.4, -2.8, 0.1), QF, { sig = "EarthSpike" })
S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.slam, 0.72, 22, 14, Q(0.6, -0.4, 0.5), QF * 1.5, 7, 15, 0, 0.8)
-- 6. number one
shot(T.g, T.h, "one", function(t, u)
	quiet() face(me, "None") nMe(t < T.up4 and 2 or 1, 1.3 * pop(t, T.up4), t >= T.up4) crowd(t, STANDS)
	local up = ease((t - T.up4 + 0.1) / 0.2)
	pose(me, stand(me, Q(4.6, 0, 1.4 * math.max(0, math.sin(clamp((t - T.up4) / 0.42) * math.pi))), QF), nil, nil, nil, { Neck = rot(lerp(-10, 12, up)), Waist = rot(lerp(-10, 4, up)), Right = rot(lerp(10, 172, up), 0, 14), RightElbow = rot(lerp(30, 6, up)), Left = rot(lerp(10, 20, up), 0, -24), LeftElbow = rot(lerp(30, 70, up)) }) S.tail(me, band, t, 44, 12)
end, function(t, u) return look(Q(lerp(14.6, 13.2, ease(u / 1.3)), -0.2, 3.0), Q(2, 0, 4.9), 56) end)
-- 7. everybody wants it
local LINE = { { 5.4, -1.5 }, { 3.0, -3.7 }, { -0.2, -4.9 }, { -3.4, -3.0 }, { -4.6, -0.2 }, { -5.8, 2.6 }, { -7.4, 5.3 }, { -10.6, 6.2 }, { -13.2, 3.8 }, { -14.2, 0.8 }, { -15.2, -2.2 }, { -16.4, -5.2 }, { -19.4, -7.2 }, { -22.2, -4.8 }, { -23.2, -1.6 }, { -24.2, 1.6 }, { -25.2, 4.8 }, { -26.2, 8.0 } }
shot(T.h, T.stop, "queue", function(t, u)
	quiet() local tr = ease((u - 0.45) / 0.18) local bk = ease((t - T.look) / 0.16)
	face(me, bk > 0.4 and "Sad" or "None") nMe(1, 0, true)
	pose(me, stand(me, Q(9.0, 2.1), QF), nil, nil, nil, { Neck = rot(4, -64 * tr * (1 - bk), 0), Waist = rot(2, -26 * tr * (1 - bk), 0), Right = rot(6, 0, 12), Left = rot(6, 0, -12), RightElbow = rot(16), LeftElbow = rot(16) }) S.tail(me, band, t, 44, 8)
	if bk > 0.5 then local q = t - T.look - 0.08 local h = at(me, "Head") drop.set(C(h.Position + QF * 0.66 + QR * 0.56 + UP * (0.34 - 0.5 * clamp(q / 1.3)))) end
	local list = { top, r3, r2, r1, table.unpack(mob) } local num = { nT, n3, n2, n1, table.unpack(nMob) }
	for i, w in list do local k = (i - 1) local pos = Q(LINE[i][1], LINE[i][2]) local s = i * 1.3 local h = 0.35 * math.abs(math.sin(t * 7 + s)) num[i](i + 1, 0, false, 0.8)
		pose(w, stand(w, pos + UP * h, (QF + QR * 0.35).Unit), nil, nil, nil, i % 3 == 0 and { Right = rot(120 + 20 * math.sin(t * 12 + s), 0, 8), RightElbow = rot(50), Left = rot(10, 0, -12), LeftElbow = rot(20), Neck = rot(2, 10, 0) } or i % 3 == 1 and { Right = rot(56, 0, -18 + 5 * math.sin(t * 14 + s)), RightElbow = rot(84), Left = rot(56, 0, 18), LeftElbow = rot(84), Neck = rot(-4, 10, 0) } or GUARD) end
end, function(t, u) return look(Q(lerp(24.0, 22.4, ease(u / 3.4)), 1.5, 10.4), Q(2, -0.3, 3.9), 54) end)
return S.go(T.stop)
