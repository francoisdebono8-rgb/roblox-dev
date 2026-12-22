-- ================================================================ the end of the climb: everybody lines up behind number one
local function site(O, F, RT) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end
local Q, QF, QR = site(V(-1, 0, -2388), V(0.57, 0, -0.82).Unit, V(0.82, 0, 0.57).Unit)      -- the village square, towards the houses
S.clock = 14.4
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
local function quiet() n1() n2() n3() nT() for _, n in nMob do n() end end
local GUARD = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
local band, drop = prop("TailA", 0.9), prop("Drop", 0.21)
S.props = { band, drop }
local T = { h = 0, look = 1.3, stop = 4.2 } S.T = T
local LINE = { { 5.4, -1.5 }, { 3.0, -3.7 }, { -0.2, -4.9 }, { -3.4, -3.0 }, { -4.6, -0.2 }, { -5.8, 2.6 }, { -7.4, 5.3 }, { -10.6, 6.2 }, { -13.2, 3.8 }, { -14.2, 0.8 }, { -15.2, -2.2 }, { -16.4, -5.2 }, { -19.4, -7.2 }, { -22.2, -4.8 }, { -23.2, -1.6 }, { -24.2, 1.6 }, { -25.2, 4.8 }, { -26.2, 8.0 } }
shot(T.h, T.stop, "queue", function(t, u)
	quiet() local tr = ease((u - 0.45) / 0.18) local bk = ease((t - T.look) / 0.16)
	face(me, bk > 0.4 and "Sad" or "None") nMe(1, 0, true)
	pose(me, stand(me, Q(9.0, 2.1), QF), nil, nil, nil, { Neck = rot(4, -64 * tr * (1 - bk), 0), Waist = rot(2, -26 * tr * (1 - bk), 0), Right = rot(6, 0, 12), Left = rot(6, 0, -12), RightElbow = rot(16), LeftElbow = rot(16) }) S.tail(me, band, t, 44, 8)
	if bk > 0.5 then local q = t - T.look - 0.08 local h = at(me, "Head") drop.set(C(h.Position + QF * 0.66 + QR * 0.56 + UP * (0.34 - 0.5 * clamp(q / 1.3)))) else drop.set(nil) end
	local list = { top, r3, r2, r1, table.unpack(mob) } local num = { nT, n3, n2, n1, table.unpack(nMob) }
	for i, w in list do local k = (i - 1) local pos = Q(LINE[i][1], LINE[i][2]) local s = i * 1.3 local h = 0.35 * math.abs(math.sin(t * 7 + s)) num[i](i + 1, 0, false, 0.8)
		pose(w, stand(w, pos + UP * h, (QF + QR * 0.35).Unit), nil, nil, nil, i % 3 == 0 and { Right = rot(120 + 20 * math.sin(t * 12 + s), 0, 8), RightElbow = rot(50), Left = rot(10, 0, -12), LeftElbow = rot(20), Neck = rot(2, 10, 0) } or i % 3 == 1 and { Right = rot(56, 0, -18 + 5 * math.sin(t * 14 + s)), RightElbow = rot(84), Left = rot(56, 0, 18), LeftElbow = rot(84), Neck = rot(-4, 10, 0) } or GUARD) end
end, function(t, u) return look(Q(lerp(24.0, 22.4, ease(u / 3.4)), 1.5, 10.4), Q(2, -0.3, 3.9), 54) end)
return S.go(T.stop)
