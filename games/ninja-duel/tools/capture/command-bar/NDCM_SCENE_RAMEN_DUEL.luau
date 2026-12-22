-- ================================================================ real duels
-- The duel's own fighters (Server/DevSceneFilm: every blow goes through the combat
-- code) seen by our lens. The foe is drawn as another player: the avatar's Roblox body
-- in other colours, each bone turned as the duel's fighter turns it. Numbers over heads.
local rgb = Color3.fromRGB
S.LOOKS = { red = { rgb(206, 84, 72), rgb(60, 48, 46), rgb(40, 36, 44), rgb(222, 168, 128) } }
local at0 = S.at
function S.at(me, part) if me.live then return me.m[part].CFrame end return at0(me, part) end
local you = { live = true, k = 1 } local nYou = S.number(you)
local band, tail, mad = nil, S.prop("Drop", 0.01), nil                             -- the series' yellow band on the real fighter
Mesh.each(function(info, t) if info.name == "A_Band" or info.name == "A_AvAngry" then local p = t:Clone() p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false p.CFrame = AWAY p.Parent = stage
	local q = { p = p, c = C(info.c + (info.name == "A_Band" and V(0, 0.13, 0) or V(0, 0, 0))) } if info.name == "A_Band" then band = q else mad = q end end end)
local function dress(a, t)
	local h = a.Head.CFrame if band then band.p.CFrame = h * band.c end if mad then mad.p.CFrame = AWAY end
	local v = a.HumanoidRootPart.AssemblyLinearVelocity.Magnitude
	tail.set(h * C(0, 0.34, 0.80) * A(rad(6 + clamp(v / 30) * 26 + 7 * math.sin(t * 9)), rad(9 * math.sin(t * 6.3 + 1)), 0))
end
-- the crowd of the final, on the arena's floor
local mob, tint = {}, { rgb(214, 122, 60), rgb(76, 122, 190), rgb(88, 160, 112), rgb(190, 72, 96), rgb(222, 184, 74), rgb(120, 96, 170), rgb(92, 98, 112) }
local SK = { rgb(236, 190, 148), rgb(150, 98, 66), rgb(222, 168, 128), rgb(110, 72, 52), rgb(244, 208, 176) }
function S.crowd(places)                                                          -- { {position, facing}, ... }
	for i, q in places do if not mob[i] then mob[i] = S.player(tint[(i - 1) % 7 + 1], i % 2 == 0 and rgb(46, 44, 54) or rgb(92, 74, 60), ({ rgb(48, 36, 30), rgb(196, 150, 80), rgb(120, 60, 40), rgb(30, 30, 38), rgb(206, 200, 196) })[(i - 1) % 5 + 1], SK[(i * 2) % 5 + 1], true) end end
	S.places = places
end
local function cheer(t)
	for i, m in mob do local q = S.places and S.places[i] if not q then m.root.CFrame = AWAY else
		local s = i * 1.7 local h = 0.55 * math.abs(math.sin(t * 6 + s))
		S.pose(m, S.stand(m, q[1] + UP * h, q[2]), nil, nil, nil, { Neck = rot(4, 0, 6 * math.sin(t * 5 + s)), Right = rot(150 + 16 * math.sin(t * 11 + s), 0, 14), RightElbow = rot(20), Left = s % 2 < 1 and rot(150 - 16 * math.sin(t * 11 + s), 0, -14) or rot(20, 0, -10), LeftElbow = rot(24) }) end end
end
local foes = {}
local function foeOf(name)
	if not foes[name] then local q = S.LOOKS[name] local me = S.player(q[1], q[2], q[3], q[4], q[5], q[6]) S.face(me, "None") if name == "king" then S.royal(me) end foes[name] = { me = me, n = S.number(me), motors = {} }
		for _, x in me.m:GetDescendants() do if x:IsA("Motor6D") and x.Part0 and x.Part1 then table.insert(foes[name].motors, { m = x, pos = x.C0.Position, turn = x.C1.Rotation, a = x.Part0.Name, b = x.Part1.Name }) end end end
	return foes[name]
end
local function fighters()
	local nd, a, b = workspace:FindFirstChild("NinjaDuels"), nil, nil
	if nd then for _, d in nd:GetChildren() do a = d:FindFirstChild("PlayerFighter") or a b = d:FindFirstChild("AIFighter") or b end end
	if a and not a:FindFirstChild("HumanoidRootPart") then a = nil end if b and not b:FindFirstChild("HumanoidRootPart") then b = nil end
	return a, b
end
local function flat(v) local f = V(v.X, 0, v.Z) return f.Magnitude > 1e-3 and f.Unit or V(0, 0, 1) end
local function hide(b)
	for _, p in b:GetDescendants() do
		if p:IsA("BasePart") then p.LocalTransparencyModifier = 1
		elseif p:IsA("Decal") then p.Transparency = 1 elseif p:IsA("SurfaceGui") or p:IsA("Highlight") then p.Enabled = false end
	end
end
local cur, smooth, last, gone
local RV, steel = S.rival(), { set = function() end } RV.root.CFrame = AWAY
local born = setmetatable({}, { __mode = "k" })
local function clonesOK(a)                                                          -- the clones keep a skin colour (an inert Humanoid) and wait 0.22 s for their clothes
	local box = workspace:FindFirstChild("NinjaDuelBodies") if not box then return end
	for _, m in box:GetChildren() do
		if not born[m] then born[m] = os.clock() end
		if not m:FindFirstChildOfClass("Humanoid") then local h = Instance.new("Humanoid") h.EvaluateStateMachine = false h.DisplayDistanceType, h.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff h.Parent = m end
		local bare = os.clock() - born[m] < 0.22 for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and (bare or not m:GetAttribute("NDShown")) then p.LocalTransparencyModifier = bare and 1 or 0 end end
		if not bare then m:SetAttribute("NDShown", true) end
	end
end
S.cams = {}
-- shot: { from, to, name, fov, d (least distance), h (eye over the look), lh (look over the hips), yaw (degrees off the side, + = from the avatar's front),
--         side (1|-1), on ("both"|"me"|"foe"), room (studs kept round them), rate, still = true (the lens stays where it was at its start) }
local function lens(s, a, b, dt, t)
	local A0, B0 = a.HumanoidRootPart.Position, b.HumanoidRootPart.Position
	if s.eye then                                                                   -- a lens that stands still and turns: w 0 = him, 1 = the foe
		local w = type(s.w) == "function" and s.w(t) or s.w or 0.5
		local want = A0:Lerp(B0, w) + UP * (s.lh or 0.8) if last ~= s or not smooth then smooth = { at = want } else smooth.at = smooth.at:Lerp(want, 1 - math.exp(-dt * (s.rate or 9))) end
		local e = t - (s.hit or 1e9) local k = shake(e, s.kick or 1) + shake(t - (s.hit2 or 1e9), (s.kick or 1) * 1.6, 60)
		return CFrame.lookAt(s.eye, smooth.at + V(0, 0.3 * k, 0)) * A(0, 0, rad(1.8 * k)), type(s.fov) == "function" and s.fov(t) or s.fov or 60
	end
	if last ~= s then smooth, gone = nil, nil end
	local l = s.axis or gone or flat(B0 - A0) if not s.live then gone = l end
	local p = V(-l.Z, 0, l.X) * (s.side or 1)
	local y = rad(s.yaw or 0) local out = p * math.cos(y) + l * math.sin(y)
	local on = s.on == "me" and { A0, A0 } or s.on == "foe" and { B0, B0 } or { A0, B0 }
	local mid = (on[1] + on[2]) / 2 local right = out:Cross(UP)
	local fov = s.fov or 56 local tv = math.tan(rad(fov / 2)) local th = tv * 0.5625
	local wide = math.abs((on[1] - on[2]):Dot(right)) / 2 + (s.room or 2.4)
	local tall = math.abs(on[1].Y - on[2].Y) / 2 + 4.2
	local near = math.abs((on[1] - on[2]):Dot(out)) / 2
	local d = math.clamp(math.max(wide / th, tall / tv) + near, s.d or 12, s.maxd or 30)
	local eyeAt = mid + UP * (s.lh or 0.8)
	local want = { at = eyeAt, d = d, out = out }
	if not smooth then smooth = want elseif not s.still then
		local k = 1 - math.exp(-dt * (s.rate or 9)) smooth = { at = smooth.at:Lerp(want.at, k), d = lerp(smooth.d, want.d, 1 - math.exp(-dt * (s.zoom or 5))), out = smooth.out:Lerp(want.out, k).Unit }
	end
	local e = t - (s.hit or 1e9) local k = shake(e, s.kick or 1) + shake(t - (s.hit2 or 1e9), s.kick or 1)
	return CFrame.lookAt(smooth.at + smooth.out * smooth.d + UP * ((s.h or 0.6) + 0.25 * k), smooth.at + V(0, 0.2 * k, 0)) * A(0, 0, rad(1.6 * k)), fov
end
function S.live(f)                                                                -- f: { foe = look, shots, me = n, him = n, up = seconds, to = n, gold }
	pcall(function() RS:UnbindFromRenderStep("NDLive") end)
	cur, last, smooth, gone = f, nil, nil, nil S.camlog = {}
	if f.crowd then f.crowd() end
	RS:BindToRenderStep("NDLive", Enum.RenderPriority.Last.Value + 60, function(dt)
		local ok, e = pcall(function()
			local t0 = workspace:GetAttribute("NDThumbT0") local t = t0 and workspace:GetServerTimeNow() - t0 or -1
			local a, b = fighters() local foe = foeOf(f.foe)
			for name, q in foes do if name ~= f.foe or not b then q.n() q.me.root.CFrame = AWAY end end
			if not (a and b) then nYou() RV.root.CFrame = AWAY steel.set(nil) return end
			for _, p in a:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end
			hide(b)
			foe.me.root.CFrame = b.HumanoidRootPart.CFrame
			for _, m in foe.motors do local p0, p1 = b:FindFirstChild(m.a), b:FindFirstChild(m.b)
				if p0 and p1 then local r = p0.CFrame:ToObjectSpace(p1.CFrame) m.m.C0 = C(m.a == "HumanoidRootPart" and (r * m.m.C1).Position or m.pos) * r.Rotation * m.turn end end
			you.m, you.root = a, a.HumanoidRootPart
			clonesOK(a) if band then band.p.CFrame = AWAY end if mad then mad.p.CFrame = a.Head.CFrame * mad.c end if S.places then cheer(t) end
			local won = f.up and t >= f.up
			nYou(won and f.to or f.me, won and math.exp(-(t - f.up) * 6) * math.cos((t - f.up) * 16) or 0, won and f.gold, f.size or 0.86) if won then foe.n() else foe.n(f.him, 0, f.himGold, f.size or 0.86) end
			if f.tick then f.tick(t, a, b) end
			local s for _, q in f.shots do if t >= q.from and t < q.to then s = q end end
			s = s or f.shots[1]
			local cf, fov = lens(s, a, b, dt, t)
			if last ~= s then table.insert(S.camlog, string.format("%.2f %s gap %.1f", t, s.name or "?", (a.HumanoidRootPart.Position - b.HumanoidRootPart.Position).Magnitude)) end last = s
			local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = cf cam.FieldOfView = fov
			local r = cf.RightVector local g = (at0(foe.me, "Head").Position - a.Head.Position):Dot(r) local k = f.size or 0.86
			local push = math.max(0, 2.6 * k - math.abs(g)) / 2 * (g >= 0 and 1 or -1) if math.abs(a.Head.Position.Y - b.Head.Position.Y) > 2.2 then push = 0 end
			you.shift, foe.me.shift = r * -push, r * push
			S.tags(cf.Position) Lighting.ClockTime = f.clock or 14.4 if f.light then Lighting.ExposureCompensation = f.light end
		end)
		if not ok and not S.log[e] then S.log[e] = true table.insert(S.log, tostring(e)) end
	end)
end
function S.tidy()                                                                 -- known places out of the picture; the fighters stay
	local folk = workspace:FindFirstChild("KonohaFolk") if folk then folk.Parent = nil end
	local hub = workspace:FindFirstChild("NinjaDuelHub") local masters = hub and hub:FindFirstChild("Masters") if masters then masters.Parent = nil end
	local HIDE = { CliffHead = true, HokageResidence = true, Scaffold = true, GreatGate = true, Ichiraku = true }
	for _, x in workspace:GetDescendants() do if HIDE[x.Name] then local all = x:GetDescendants() table.insert(all, x)
		for _, p in all do if p:IsA("BasePart") or p:IsA("Decal") then p.Transparency = 1 if p:IsA("BasePart") then p.CastShadow = false end elseif p:IsA("SurfaceGui") or p:IsA("Light") then p.Enabled = false end end end end
	for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
	local dress0 = workspace:FindFirstChild("NinjaDuelArenaDress") for _, d in dress0 and dress0:GetDescendants() or {} do if d:IsA("TextLabel") and d:FindFirstAncestor("Banner") then d.Text = #d.Text > 4 and "最\n強\n決\n定" or "闘" end end
	local dof = Lighting:FindFirstChild("NinjaLookDepth") if dof then dof.Enabled = false end
end
-- ================================================================ « 1V1 FOR THE LAST RAMEN. »: the two real duels, the bowl on a head
for _, p in RV.hilt do p.Transparency = 1 end for _, p in RV.m:GetDescendants() do if p.Name == "UpperTorso_Sheath_0" then p.Transparency = 1 end end
local RM = {} for _, x in RV.m:GetDescendants() do if x:IsA("Motor6D") and x.Part0 and x.Part1 then table.insert(RM, { m = x, pos = x.C0.Position, turn = x.C1.Rotation, a = x.Part0.Name, b = x.Part1.Name }) end end
local bowl, tilt = S.prop("Bowl").ink(), CFrame.identity
local st = {} for i = 1, 4 do st[i] = S.prop("Puff") for _, q in st[i].list do q.p.Transparency = 0.35 q.p.CastShadow = false end end
local function rival(b)                                                            -- the masked ninja, each bone turned as the duel's foe turns it
	S.foeAway() S.face(RV, "Angry") RV.root.CFrame = b.HumanoidRootPart.CFrame
	for _, m in RM do local p0, p1 = b:FindFirstChild(m.a), b:FindFirstChild(m.b)
		if p0 and p1 then local r = p0.CFrame:ToObjectSpace(p1.CFrame) m.m.C0 = C(m.a == "HumanoidRootPart" and (r * m.m.C1).Position or m.pos) * r.Rotation * m.turn end end
end
local was
local function carry(head, t)                                                       -- the bowl stays level whatever the head does
	local p = head.Position + UP * 1.26 local v = was and (p - was) or V(0, 0, 0) was = p
	local want = rot(clamp(v.Z * 40, -16, 16) + 5 * math.sin(t * 13), 0, clamp(-v.X * 40, -16, 16) + 5 * math.sin(t * 9 + 1)) tilt = tilt:Lerp(want, 0.25)
	bowl.set(C(p) * tilt)
	for i, o in st do local e = (t * 0.9 + i * 0.25) % 1 o.set(C(p + V(0.3 * math.sin(i * 2.1 + e * 3), 0.55 + 1.4 * e, 0.26 * math.cos(i * 3.3 + e * 2))) * A(i, e, i), 0.26 * math.sin(math.pi * math.min(1, e * 1.15)) + 0.01) end
end
function S.foeAway() for _, q in foes do q.me.root.CFrame = AWAY end end
S.cams[1] = { foe = "red", tick = function(t, a, b) rival(b) carry(a.Head.CFrame, t) end, shots = { { from = -9, to = 9, name = "guard", side = 1, yaw = 0, fov = 46, d = 11.5, room = 1.75, lh = 1.35, h = -0.3, zoom = 3 } } }
S.cams[2] = { foe = "red", tick = function(t, a, b) rival(b) carry(at0(RV, "Head"), t) end, shots = { { from = -9, to = 9, name = "fire", side = 1, yaw = -6, fov = 54, d = 13, room = 1.9, lh = 1.5, h = -0.4, still = true } } }
workspace:GetAttributeChangedSignal("LiveCfg"):Connect(function() local n = workspace:GetAttribute("LiveCfg") if n and S.cams[n] then S.live(S.cams[n]) end end)
_G.Live = S
return S
