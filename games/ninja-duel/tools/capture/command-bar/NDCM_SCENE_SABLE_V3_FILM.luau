-- ================================================================ « A SAND NINJA BEAT ME. » : the film's shots
local function site(O, F) F = F.Unit local RT = V(-F.Z, 0, F.X) return function(f, r, y) return O + F * f + RT * r + UP * (y or 0) end, F, RT end   -- r > 0: left of the picture
local G, GF, GR = site(V(0, 0, -2096), V(0, 0, 1))           -- the main street, the cliff behind
local X, XF, XR = site(V(-258, 0, -2352), V(0, 0, 1))        -- the training ground
local Y, YF, YR = site(V(330, 0, -2456), V(1, 0, 0))         -- a stone wall, seen along it: the wall is on the right, its face at r = -2
local L, LF, LR = site(V(398, 0, -2406), V(-1, 0, 0))        -- the back alley, seen along it: the houses' wall is on the left, at r = 14.2
local H, HF, HR = site(V(487, 68.2, -2186), V(33, 0, 36))    -- on top of the water tower, the village behind
for _, x in workspace:GetDescendants() do if x.Name == "LampPost" and x:IsA("Model") then local p = x:GetPivot().Position if p.X > 380 and p.X < 430 and p.Z < -2380 and p.Z > -2430 then for _, q in x:GetDescendants() do if q:IsA("BasePart") then q.Transparency = 1 q.CastShadow = false elseif q:IsA("Light") then q.Enabled = false end end end end end
S.clock = 14.6
local SAND, SAND2 = Color3.fromRGB(230, 190, 124), Color3.fromRGB(200, 156, 98)
for _, m in workspace:GetChildren() do if m:IsA("Model") and game.Players:GetPlayerFromCharacter(m) then for _, q in m:GetDescendants() do if q:IsA("BasePart") or q:IsA("Decal") then q.Transparency = 1 elseif q:IsA("SurfaceGui") or q:IsA("BillboardGui") or q:IsA("ParticleEmitter") or q:IsA("Highlight") then q.Enabled = false end end m.Parent = nil end end
S.pre = function() local c = game.Players.LocalPlayer.Character if c and c.Parent then c.Parent = nil end end
local me, foe, mist, storm = S.actor("hero"), S.actor("sand"), S.actor("tide"), S.actor("storm") me.m.Name = "me"
S.all = { me, foe, mist, storm }
local function swell(on) if me.gear.Swollen then me.gear.Swollen.Transparency = on and 0 or 1 end end
local mound, dune, wall, holed = prop("Heap"), prop("Dune"), prop("Rampart"), prop("Pierced") local post, pa, pb = prop("Post").ink(), prop("PostA").ink(), prop("PostB").ink()
S.props = { mound, dune, wall, holed, post, pa, pb }
local CLODS = { "Clod1", "Clod2", "Clod3" }
local T = { lose = 0, post1 = 2, wall1 = 4, sign1 = 6, post2 = 8, wall2 = 9.2, face = 11, punch = 13, climb = 14.2, behind = 16.2, bow = 17.4, nxt = 19.4, crash = 22, stop = 23.2 } S.T = T
local function plus(a, b) local o = table.clone(a) for k, v in b do o[k] = v end return o end
local CROSSED = { Right = rot(34, 0, -36), RightElbow = rot(98), Left = rot(34, 0, 36), LeftElbow = rot(98), RightHip = rot(-6, 0, 7), LeftHip = rot(8, 0, -7) }
local GUARD = { Right = rot(50, 0, 10), RightElbow = rot(94), Left = rot(62, 0, -8), LeftElbow = rot(84), Waist = rot(-6), RightHip = rot(-14, 0, 6), LeftHip = rot(26, 0, -6), LeftKnee = rot(-30) }
-- 1. buried to the neck
S.grit(T.lose + 0.02, T.lose + 0.10, G(2.6, 0.80, 1.2), { burst = 26, box = V(4, 1, 3), speed = 1.2 }) S.grit(T.lose, T.lose + 1.9, G(-0.6, -1.15, 0.6), { box = V(4, 0.6, 4), dust = 9, grain = 60, speed = 0.5, size = 0.7 })
shot(T.lose, T.lose + 1.9, "lose", function(t, u) face(foe, "Calm") face(me, u < 1.05 and "Dizzy" or "Sad") swell(false)
	mound.set(C(G(2.6, 0.80)) * A(0, 1, 0), 0.95)
	local w = 5 * math.sin(t * 6) pose(me, stand(me, G(2.6, 0.80, -3.62), GF), nil, nil, nil, { Neck = rot(-4 + 2 * math.sin(t * 9), 10 * math.sin(t * 4), w), Right = rot(10, 0, 6), Left = rot(10, 0, -6) })
	local lk = ease((u - 0.5) / 0.2)
	pose(foe, stand(foe, G(-0.6, -1.15), GF), nil, nil, nil, plus(CROSSED, { Waist = rot(-4 * lk, 0, 0), Neck = rot(lerp(4, -20, lk), 0, 4 * lk) }))
end, function(t, u) return look(G(lerp(15.0, 14.0, ease(u / 1.7)), 0.3, 2.6), G(0, 0.05, 3.5), 46) end)
-- 2. day one: the post
local HIT1 = 0.24
shot(T.post1, T.post1 + 1.7, "post1", function(t, u)
	post.set(C(X(0, -1.75))) local w, h, back = ease(u / 0.16), ease((u - 0.17) / 0.06), ease((u - 0.66) / 0.14) local hurt = u > HIT1
	face(me, back > 0.4 and "Sad" or hurt and "Wide" or "Angry") swell(back > 0.3)
	local j = hurt and 2.4 * math.sin(t * 62) * (back < 0.5 and 1 or 0.6) or 0
	local dir = (-XR + XF * lerp(0.55, 1.5, back)).Unit
	pose(me, stand(me, X(0.1, lerp(1.30, 1.55, back), -0.12), dir), nil, nil, nil, { Waist = rot(lerp(-4, -10, h) + 8 * back, lerp(-26 * w, 20, h) * (1 - back) + j * 0.4, j), Neck = rot(4 - 12 * back, lerp(20, -12, h) * (1 - back), j), Right = rot(lerp(20, 80, h), 0, 6), RightElbow = rot(lerp(110, 6, h)), Left = rot(50, 0, -10), LeftElbow = rot(96), RightHip = rot(-20, 0, 8), LeftHip = rot(30, 0, -6), LeftKnee = rot(-34) })
	if h > 0 and back < 1 then S.reach(me, "R", X(0.45, -1.05, 4.15):Lerp(X(1.9, 2.45, 4.25), back), { 80, 0, 0, 8 }) elseif back >= 1 then S.reach(me, "R", X(1.9, 2.45, 4.25 + 0.20 * math.sin(t * 40)), { 80, 0, 0, 60 }) S.reach(me, "L", X(1.6, 2.05, 3.5), { 60, 0, -10, 60 }) end
end, function(t, u) local k = shake(u - HIT1, 0.8) local z = ease((u - 0.7) / 0.5) return look(X(lerp(12.6, 11.8, z), lerp(0.4, 1.2, z) + 0.2 * k, 4.0), X(0, lerp(-0.1, 1.25, z), lerp(3.7, 4.2, z) + 0.2 * k), 46, k) end)
-- 3. day one: the wall
local function onWall(y, lean, out) local p = Y(0, -2 + 3 + (out or 0), y) return CFrame.fromMatrix(p, YF, YR, -UP) * A(rad(lean or 0), 0, 0) end    -- feet on the wall, face up the wall
local function runTo(a, r, name, t) pose(a, stand(a, Y(0, r), (-YR + YF * 0.16).Unit), clip(name, (t * 1.15) % 0.5)) end
shot(T.wall1, T.wall1 + 1.7, "wall1", function(t, u) swell(false)
	local fall = (u - 0.86) / 0.30
	if u < 0.32 then face(me, "Angry") runTo(me, lerp(8.4, -0.4, u / 0.32), "Copycat.Sprint", t)
	elseif fall < 0 then local e = u - 0.32 local y = 2.4 + 4.6 * out2(e / 0.36) face(me, e > 0.30 and "Wide" or "Angry")
		pose(me, onWall(y), clip("Lion.Parkour.WallRun", (t * (e > 0.30 and 2.6 or 1.2)) % 0.5), e > 0.30 and { Neck = rot(-10, -62, 0) } or nil)
	elseif fall < 1 then face(me, "Wide") local p = Y(0, lerp(1.0, 2.6, fall), 7.0 + 1.0 * fall - 5.1 * fall * fall) pose(me, CFrame.lookAt(p, p + (YF + YR * 0.5)) * A(0, 0, rad(lerp(-60, -180, fall))), nil, nil, nil, { Right = rot(150, 0, 40), Left = rot(150, 0, -40), RightHip = rot(40, 0, 10), LeftHip = rot(10, 0, -10), RightKnee = rot(-60), LeftKnee = rot(-30) })
	else local h = u - 1.16 local tw = 16 * math.exp(-h * 5) * math.sin(h * 46) face(me, "Dizzy") local p = Y(0, 2.6, 2.98) pose(me, CFrame.lookAt(p, p + (YF + YR * 0.5)) * A(0, 0, math.pi), nil, nil, nil, { Neck = rot(0), Right = rot(150, 0, 50), Left = rot(150, 0, -50), RightHip = rot(20 + tw, 0, 22), LeftHip = rot(30 - tw, 0, -24), RightKnee = rot(-40), LeftKnee = rot(-70) }) end
end, function(t, u) local k = shake(u - 1.16, 1.2) return look(Y(17.5, 2.0 + 0.2 * k, 4.6), Y(0, 2.0, 4.6 + 0.25 * k), 50, 1.5 * k) end)
S.smoke(T.wall1 + 1.15, Y(0, 2.6, 0.5), 1.4, 7, 0.5, 21)
-- 4. day one: the signs, and... a cough
shot(T.sign1, T.sign1 + 1.6, "sign1", function(t, u)
	local out = ease((u - 0.52) / 0.10) local p = S.sign(t, 0.115) local cough = u > 0.66 and math.exp(-(u - 0.66) * 6) * math.sin((u - 0.66) * 40) or 0 local sad = u > 1.02
	face(me, sad and "Sad" or u > 0.72 and "Wide" or "Angry")
	local g = plus({}, { RightHip = rot(-14, 0, 8), LeftHip = rot(26, 0, -8), LeftKnee = rot(-30) })
	if out < 0.5 then pose(me, stand(me, X(0, 0), XF), nil, nil, nil, plus(p, g)) else pose(me, stand(me, X(0, 0), XF), nil, nil, nil, plus(g, { Waist = rot(-14 + 8 * cough + (sad and 6 or 0), 0, 0), Neck = rot(8 + 8 * cough - (sad and 16 or 0), 0, 0), Right = rot(sad and 14 or 66, 0, sad and 8 or -26), RightElbow = rot(sad and 14 or 112), Left = rot(24, 0, -24), LeftElbow = rot(30) })) end
end, function(t, u) return look(X(lerp(11.2, 10.0, ease(u / 1.4)), 0, 4.6), X(0, 0, 4.35), 46) end)
S.smoke(T.sign1 + 0.62, function() return X(1.7, 0.1, 4.95) end, 0.36, 4, 0.9, 22)
-- 5. day thirty: the post breaks
local HIT2 = 0.20
shot(T.post2, T.post2 + 1.2, "post2", function(t, u) swell(false) face(me, "Angry") local w, h = ease(u / 0.12), ease((u - 0.15) / 0.05) local e = u - HIT2
	if e < 0 then post.set(C(X(0, -1.75))) else post.set(nil) pb.set(C(X(0, -1.75))) pa.set(C(X(0.3 * e, -1.75 - 13 * e, 5.0 + 7 * e - 16 * e * e)) * rot(0, 0, -330 * e) * C(0, -5.0, 0)) end
	pose(me, stand(me, X(0.1, 1.30, -0.30 * h - 0.1), (-XR + XF * 0.55).Unit), nil, nil, nil, { Waist = rot(lerp(-4, -16, h), lerp(-34 * w, 30, h), 0), Neck = rot(8, lerp(26, -22, h), 0), Right = rot(80, 0, 6), RightElbow = rot(6), Left = rot(lerp(60, -20, h), 0, -20), LeftElbow = rot(100), RightHip = rot(lerp(-14, -34, h), 0, 8), LeftHip = rot(lerp(26, 52, h), 0, -6), LeftKnee = rot(lerp(-30, -58, h)), RightKnee = rot(-10) })
	if h > 0 then S.reach(me, "R", X(0.45, -1.05 - 0.5 * h, 4.10), { 80, 0, 0, 8 }) else me.j.Right.C0 = me.rest.Right * rot(20, 0, 10) me.j.RightElbow.C0 = me.rest.RightElbow * rot(116) end
end, function(t, u) local k = shake(u - HIT2, 1.8) return look(X(12.2, 0.4 + 0.3 * k, 3.7), X(0, -0.5, 3.8 + 0.3 * k), 48, 2 * k) end)
S.chunk = Color3.fromRGB(206, 158, 100) S.throw({ "Chunk1", "Chunk2", "Chunk3" }, T.post2 + HIT2, 1.0, 16, 31, X(0.2, -1.6, 4.1), XR * -8 + XF * 3, 4, 10, 0, 0.34) S.chunk = nil S.smoke(T.post2 + HIT2, X(0.1, -1.7, 4.1), 1.0, 6, 0.4, 32)
-- 6. day thirty: all the way up
shot(T.wall2, T.wall2 + 1.5, "wall2", function(t, u) face(me, "Angry") local top = 20.6
	if u < 0.18 then runTo(me, lerp(5.4, -0.4, u / 0.18), "Copycat.Sprint", t)
	elseif u < 0.74 then local e = (u - 0.18) / 0.56 pose(me, onWall(lerp(2.4, top - 1, e)), clip("Lion.Parkour.WallRun", (t * 1.5) % 0.5))
	elseif u < 1.02 then local e = (u - 0.74) / 0.28 local p = Y(0, lerp(1.2, -3.0, e), top + 2 + 5.4 * math.sin(math.pi * lerp(0.12, 0.93, e))) pose(me, CFrame.lookAt(p, p + (-YR + YF * 0.4)) * A(rad(-360 * e + 60 * (1 - e)), 0, 0), clip("Copycat.AirFlip", clamp(e, 0, 0.4)))
	else local e = u - 1.02 face(me, "None") pose(me, stand(me, Y(0, -3.0, top - 0.32 * math.exp(-e * 12)), (YF + YR * 0.35).Unit), nil, nil, nil, plus(CROSSED, { Neck = rot(6, 0, 0) })) end
end, function(t, u) local y = u < 0.18 and 3.6 or lerp(3.6, 23.2, ease((u - 0.18) / 0.66)) local z = ease((u - 0.7) / 0.3) return look(Y(lerp(17.0, 14.5, z), lerp(3.4, 0.4, z), y * 0.86 + 1.0), Y(0, lerp(0.6, -2.5, z), y + 0.9), 52) end)
S.smoke(T.wall2 + 1.02, Y(0, -3.0, 20.7), 0.8, 5, 0.4, 41)
-- 7. round two: they face each other from a distance, then he runs in
shot(T.face, T.face + 1.8, "face", function(t, u) face(me, "Angry") face(foe, "Calm") local go = clamp((u - 1.05) / 0.42)
	if go <= 0 then pose(me, stand(me, L(0, -3.55), (LR + LF * 0.55).Unit), nil, nil, nil, plus(GUARD, { Waist = rot(-6 + 1.5 * math.sin(t * 7) - 8 * ease((u - 0.86) / 0.18), 0, 0), Neck = rot(6, 8, 0) }))
	else pose(me, stand(me, L(0, lerp(-3.55, -0.2, go)), (LR + LF * 0.18).Unit), clip("Copycat.Sprint", (t * 1.25) % 0.5)) end
	pose(foe, stand(foe, L(0, 3.55), (-LR + LF * 0.55).Unit), nil, nil, nil, plus(CROSSED, { Neck = rot(6, -10, 0) }))
end, function(t, u) return look(L(lerp(16.6, 15.8, ease(u / 1.4)), 0, 3.6), L(0, 0, 4.4), 60) end)
S.smoke(T.face + 1.06, L(0, -4.0, 0.3), 0.8, 5, 0.4, 47)
-- 8. what the post taught him: through the sand
local HIT3 = 0.34
S.throw(CLODS, T.punch + HIT3, 1.0, 22, 51, L(0.4, 0.9, 3.8), LR * 9 + LF * 5, 7, 12, 0, 0.42)
S.grit(T.punch, T.punch + 0.20, L(-0.2, 0.7, 0.4), { box = V(4, 0.6, 3), dust = 90, grain = 420, burst = 10 }) S.grit(T.punch + HIT3, T.punch + HIT3 + 0.10, L(0.2, 1.0, 3.8), { box = V(2, 2, 2), burst = 34, speed = 1.7 }) S.grit(T.punch + HIT3 + 0.22, T.punch + HIT3 + 0.62, L(-0.2, 0.7, 2.0), { box = V(4, 3, 3), dust = 90, grain = 520 })
shot(T.punch, T.punch + 1.1, "punch", function(t, u) face(me, "Angry") local w, h = ease((u - 0.12) / 0.10), ease((u - 0.27) / 0.06) local e = u - HIT3
	face(foe, e > 0.02 and "Shock" or "Calm") local up = out3(u / 0.16)
	local base = CFrame.lookAt(L(-0.5, 0.55), L(-0.5, 0.55) - LR + LF * 1.05) wall.set(e < 0 and base * C(0.05 * math.sin(t * 60) * (up < 1 and 1 or 0), -6.7 * (1 - up), 0) or nil) holed.set(e >= 0 and e < 0.62 and base * C(0.04 * math.sin(t * 90), -7.2 * math.max(0, (e - 0.20) / 0.42) ^ 2, 0) or nil)
	pose(me, stand(me, L(0, -lerp(3.3, 1.95, h), -0.2), (LR + LF * 0.5).Unit), nil, nil, nil, { Waist = rot(lerp(-4, -16, h), lerp(34 * w, -30, h), 0), Neck = rot(8, lerp(-26, 22, h), 0), Left = rot(20, 0, -10), LeftElbow = rot(116), Right = rot(lerp(60, -20, h), 0, 20), RightElbow = rot(100), RightHip = rot(-34, 0, 8), LeftHip = rot(52, 0, -6), LeftKnee = rot(-58), RightKnee = rot(-10) })
	if h > 0 then S.reach(me, "L", L(0.5, -lerp(1.2, -0.45, h), 4.1), { 80, 0, 0, 8 }) end
	pose(foe, stand(foe, L(-0.3, 2.75 + 1.7 * out2(e / 0.42)), (-LR + LF * 0.6).Unit), nil, nil, nil, e < 0.02 and CROSSED or { Waist = rot(12), Neck = rot(10, 0, 0), Right = rot(60, 0, 40), RightElbow = rot(40), Left = rot(60, 0, -40), LeftElbow = rot(40), RightHip = rot(-20, 0, 8), LeftHip = rot(24, 0, -8), LeftKnee = rot(-20) })
end, function(t, u) local k = shake(u - HIT3, 2.0) return look(L(18.6, 0.5 + 0.3 * k, 3.7), L(0, 0.5, 4.1 + 0.3 * k), 50, 2.2 * k) end)
-- 9. what the wall taught him: over the wave
local WR = 14.2
local function onHouse(y) local p = L(0, WR - 3, y) return CFrame.fromMatrix(p, LF, -LR, -UP) end
S.grit(T.climb, T.climb + 0.60, function(now) return L(-0.2, lerp(4.4, WR - 2.4, clamp((now - T.climb) / 0.56)) - 0.5, 0.6) end, { box = V(5, 0.8, 7), dust = 90, grain = 380 }) S.grit(T.climb + 0.57, T.climb + 0.68, L(-0.2, WR - 1.6, 3.4), { box = V(2.4, 5, 7), burst = 46, speed = 1.9, size = 1.2 })
S.throw(CLODS, T.climb + 0.58, 1.1, 18, 61, L(0.5, WR - 2.2, 4.2), LR * -9 + LF * 5, 8, 12, 0, 0.55)
shot(T.climb, T.climb + 1.8, "climb", function(t, u) face(me, "Angry") face(foe, "Calm")
	pose(foe, stand(foe, L(-0.5, 1.7), (LR + LF * 0.3).Unit), nil, nil, nil, { Waist = rot(-4), Right = rot(86, 0, -4), RightElbow = rot(6), Left = rot(20, 0, -14), LeftElbow = rot(30), Neck = rot(2 + 18 * ease((u - 0.5) / 0.3), 0, 0), RightHip = rot(-10, 0, 8), LeftHip = rot(18, 0, -8) })
	local hit = 0.56 local e = clamp(u / hit) local w = lerp(4.4, WR - 2.4, e) if u < hit + 0.05 then dune.set(CFrame.lookAt(L(-0.6, w, -2.6 * (1 - ease(e * 2.2))), L(-0.6, 40, -2.6 * (1 - ease(e * 2.2)))), lerp(0.62, 0.98, ease(e * 1.5)) + 0.012 * math.sin(t * 40)) else local d = (u - hit - 0.05) / 0.34 dune.set(d < 1 and CFrame.lookAt(L(-0.6, WR - 2.4, -8 * d * d), L(-0.6, 40, -8 * d * d)) or nil, 0.98) end
	if u < 0.24 then pose(me, stand(me, L(0.6, lerp(8.2, WR - 1.4, u / 0.24)), (LR + LF * 0.2).Unit), clip("Copycat.Sprint", (t * 1.2) % 0.5))
	elseif u < 0.80 then pose(me, onHouse(lerp(2.4, 14.6, (u - 0.24) / 0.56)), clip("Lion.Parkour.WallRun", (t * 1.5) % 0.5))
	else local q = clamp((u - 0.80) / 0.80) local p = L(-1.5 * q, lerp(WR - 3, -1.6, q), 14.6 + 4.4 * math.sin(math.pi * math.min(1, q * 1.15) * 0.62) - 9.5 * q * q) pose(me, CFrame.lookAt(p, p + (-LR + LF * 0.5)) * A(rad(80 * (1 - q) - 360 * ease(q * 1.1)), 0, 0), clip("Copycat.AirFlip", clamp(q * 0.4, 0, 0.4))) end
end, function(t, u) local z = ease((u - 0.25) / 0.6) local k = shake(u - 0.58, 1.2) return look(L(18.5, lerp(7.4, 6.4, z) + 0.2 * k, lerp(3.6, 5.6, z)), L(0, lerp(7.2, 6.2, z), lerp(4.6, 8.0, z) + 0.3 * k), 64, 1.6 * k) end)
-- 10. he lands far behind, hops back once more, then his signs
shot(T.behind, T.behind + 1.18, "behind", function(t, u) local land = ease(u / 0.10) local turn = ease((u - 0.62) / 0.13) face(me, "Angry") face(foe, turn > 0.3 and "Shock" or "Calm") local hop = clamp((u - 0.20) / 0.30) local far = lerp(-5.2, -11.5, hop)
	pose(foe, stand(foe, L(2.0, -1.25), (LF + LR * 0.5 - LF * 1.0 * turn).Unit), nil, nil, nil, { Waist = rot(-2, 26 * turn, 0), Neck = rot(4, lerp(24, 52, turn) - 40 * ease(u / 0.2) * (1 - turn), 0), Right = rot(18, 0, 14), RightElbow = rot(30), Left = rot(18 + 40 * turn, 0, -14), LeftElbow = rot(30), RightHip = rot(-8, 0, 8), LeftHip = rot(12, 0, -8) })
	local y = u < 0.10 and 2.6 * (1 - land) or 1.7 * math.sin(math.pi * hop) local crouch = math.max(1 - clamp((u - 0.08) / 0.12), ease((hop - 0.8) / 0.2)) local p = hop >= 1 and S.sign(t, 0.095) or { Right = rot(20, 0, 34), RightElbow = rot(40), Left = rot(20, 0, -34), LeftElbow = rot(40) }
	pose(me, stand(me, L(far, 1.75, y - 0.55 * crouch), (LF - LR * 0.10).Unit), nil, nil, nil, plus(p, { Waist = rot(-12), Neck = rot(12), RightHip = rot(48 * crouch, 0, 12), LeftHip = rot(30 * crouch, 0, -14), RightKnee = rot(-70 * crouch), LeftKnee = rot(-54 * crouch) }))
end, function(t, u) return look(L(lerp(12.8, 12.0, ease(u)), 0.2, 4.2), L(0, 0.25, 4.0), 48) end)
S.smoke(T.behind + 0.06, L(-5.2, 1.75, 0.3), 1.0, 6, 0.4, 71) S.smoke(T.behind + 0.50, L(-11.4, 1.75, 0.3), 1.2, 7, 0.5, 72)
-- 11. respect
shot(T.bow, T.bow + 1.9, "bow", function(t, u) local b = ease((u - 0.34) / 0.16) local g = ease((u - 0.62) / 0.12) face(me, "None") face(foe, "Calm")
	pose(me, stand(me, L(0, -1.80), (LR + LF * 0.75).Unit), nil, nil, nil, { Neck = rot(4, 6, 0), Right = rot(10, 0, 8), RightElbow = rot(20), Left = rot(10, 0, -8), LeftElbow = rot(20), RightHip = rot(-4, 0, 6), LeftHip = rot(6, 0, -6) })
	pose(foe, stand(foe, L(0, 1.80), (-LR + LF * 0.75).Unit), nil, nil, nil, { Waist = rot(-6 * b), Neck = rot(4 - 14 * b * (1 - g), -8, 0), Right = rot(10, 0, 8), RightElbow = rot(20), Left = rot(10, 0, -8), LeftElbow = rot(20), RightHip = rot(-4, 0, 6), LeftHip = rot(6, 0, -6) })
	local k = 0.16 * math.exp(-math.max(0, u - 0.74) * 9) * math.sin(math.max(0, u - 0.74) * 50) local mid = L(1.35, 0, 4.15)
	S.reach(foe, "L", L(0.6, 1.2, 2.9):Lerp(mid + LR * (0.40 + k), b), { 60, 0, 0, 40 }) S.reach(me, "R", L(0.6, -1.2, 2.9):Lerp(mid - LR * (0.40 + k), g), { 60, 0, 0, 40 })
end, function(t, u) return look(L(lerp(14.2, 12.8, ease(u / 1.6)), 0, 4.1), L(0, 0, 4.25), 46) end)
S.smoke(T.bow - 0.35, L(-0.5, 2.2, 0.8), 1.4, 8, 0.8, 81) S.smoke(T.bow + 0.74, L(1.35, 0, 4.15), 0.26, 4, 0.3, 82)
-- 12. and there are other villages
shot(T.nxt, T.crash, "next", function(t, u)
	for i, a in { mist, storm } do local s = i == 1 and 1 or -1 local e = u - (i == 1 and 0.20 or 0.34) face(a, "Calm")
		if e < -0.16 then a.root.CFrame = AWAY else local y = e < 0 and -e * 70 or 0 local dip = e > 0 and math.exp(-e * 9) or 1
			pose(a, stand(a, H(0, 2.05 * s, y - 0.62 - 0.75 * dip), (HF - HR * 0.18 * s).Unit), nil, nil, nil, e < 0.16 and { Waist = rot(-20 * dip), Neck = rot(14 * dip), Right = rot(30, 0, 40), Left = rot(30, 0, -40), RightElbow = rot(40), LeftElbow = rot(40), RightHip = rot(50 * dip, 0, 12), LeftHip = rot(50 * dip, 0, -12), RightKnee = rot(-80 * dip), LeftKnee = rot(-80 * dip) }
				or plus(i == 1 and CROSSED or { Right = rot(26, 0, 30), RightElbow = rot(96), Left = rot(26, 0, -30), LeftElbow = rot(96), RightHip = rot(-6, 0, 12), LeftHip = rot(8, 0, -12) }, { Neck = rot(-8 + 2 * math.sin(t * 3 + i), 0, 0), Waist = rot(1.5 * math.sin(t * 4 + i * 2), 0, 0) })) end end
end, function(t, u) local k = shake(u - 0.20, 1.0) + shake(u - 0.34, 1.2) local z = ease((u - 0.5) / 1.4) return look(H(lerp(17.0, 14.0, z), 0.2 * k, lerp(4.4, 3.6, z)), H(0, 0, lerp(3.2, 3.6, z) + 0.3 * k), 48, 1.6 * k) end)
S.smoke(T.nxt + 0.20, H(0.4, 2.05, -0.4), 1.0, 6, 0.5, 91) S.smoke(T.nxt + 0.34, H(0.4, -2.05, -0.4), 1.0, 6, 0.5, 92)
-- 13. (first in the edit) the dune that comes down on him
S.grit(T.crash, T.crash + 1.1, function(now) return G(-1.0, lerp(-2.0, 1.6, clamp((now - T.crash) / 0.7)), 0.5) end, { box = V(6, 0.8, 4), dust = 70, grain = 420 }) S.grit(T.crash + 0.74, T.crash + 0.90, G(1.2, 1.9, 1.6), { box = V(3, 3, 4), burst = 60, speed = 2, size = 1.3 }) S.throw(CLODS, T.crash + 0.76, 0.5, 16, 131, G(1.6, 1.8, 2.6), GF * 6, 9, 12, 0, 0.4)
shot(T.crash, T.stop, "crash", function(t, u) face(me, "Wide") swell(false) face(foe, "Calm") local e = ease(u / 0.55) local fall = ease((u - 0.58) / 0.26)
	local back = 0.5 * ease(u / 0.5) local duck = ease((u - 0.50) / 0.2) pose(me, u > 0.84 and AWAY or stand(me, G(1.0, 1.75 + back, -0.9 * duck), (-GR + GF * 0.9).Unit), nil, nil, nil, { Waist = rot(14 * e), Neck = rot(30 * e, 0, 0), Right = rot(30 + 80 * e, 0, 26), RightElbow = rot(60), Left = rot(30 + 80 * e, 0, -26), LeftElbow = rot(60), RightHip = rot(-20 + 60 * duck, 0, 8), LeftHip = rot(20 + 40 * duck, 0, -8), RightKnee = rot(-20 - 70 * duck), LeftKnee = rot(-80 * duck) })
	pose(foe, stand(foe, G(0.4, -3.2), (GR + GF * 0.7).Unit), nil, nil, nil, { Waist = rot(-6), Right = rot(100 * e, 0, -4), RightElbow = rot(10), Left = rot(100 * e, 0, 4), LeftElbow = rot(10), Neck = rot(4), RightHip = rot(-14, 0, 8), LeftHip = rot(20, 0, -8) })
	local p = G(-4.9 + 4.4 * fall, lerp(-2.2, 0.2, e) + 1.7 * fall, -5.2 * (1 - e) - 1.6 * fall) dune.set(CFrame.lookAt(p, p + GR) * A(rad(-20 * fall), 0, 0), lerp(0.62, 1.12, e) + 0.012 * math.sin(t * 40))
end, function(t, u) local k = shake(u - 0.85, 1.6) return look(G(lerp(19.0, 17.6, ease(u / 0.9)), 0.4, 3.2 + 0.2 * k), G(0, 0.1, 4.3 + 0.2 * k), 50, 1.4 * k) end)
return S.go(T.stop)
