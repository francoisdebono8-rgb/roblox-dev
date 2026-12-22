-- ================================================================ real duels
-- The duel's own fighters (Server/DevSceneFilm: every blow goes through the combat
-- code) seen by our lens. The foe is drawn as another player: the avatar's Roblox body
-- in other colours, each bone turned as the duel's fighter turns it. Numbers over heads.
local rgb = Color3.fromRGB
S.LOOKS = { red = { rgb(206, 84, 72), rgb(60, 48, 46), rgb(40, 36, 44), rgb(222, 168, 128) } }
local at0 = S.at
function S.at(me, part) if me.live then return me.m[part].CFrame end return at0(me, part) end
local you = { live = true, k = 1 } local nYou = S.number(you)
local band, tail, mad = nil, S.prop("Chunk1", 0.01), nil                             -- the series' yellow band on the real fighter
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
local RV, steel = S.actor("sand"), { set = function() end } RV.root.CFrame = AWAY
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
	local A0, B0 = a.HumanoidRootPart.Position, b.HumanoidRootPart.Position if cur and cur.push then B0 += flat(B0 - A0) * cur.push end
	if s.depth then
		local q = s.depth if last ~= s or not smooth or not smooth.l then smooth = { l = flat(B0 - A0), b = B0 } end
		local l = smooth.l local p = V(-l.Z, 0, l.X) * (s.side or 1) local e = t - (s.hit or 1e9) local k = shake(e, s.kick or 1)
		return CFrame.lookAt(smooth.b + l * q.back + p * q.out + UP * (q.up + 0.2 * k), A0:Lerp(smooth.b, q.w or 0.35) + p * (q.aim or 0) + UP * (q.lh or 0.6)) * A(0, 0, rad(1.6 * k)), s.fov or 50
	end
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
-- ================================================================ « A SAND NINJA BEAT ME. »: the real duels, the foe drawn as the ninja of the sand
local RM = {} for _, x in RV.m:GetDescendants() do if x:IsA("Motor6D") and x.Part0 and x.Part1 then table.insert(RM, { m = x, pos = x.C0.Position, turn = x.C1.Rotation, a = x.Part0.Name, b = x.Part1.Name }) end end
function S.foeAway() for _, q in foes do q.me.root.CFrame = AWAY end end
local wall, seen, found = S.prop("Rampart"), {}, {} S.seen = seen
workspace.DescendantAdded:Connect(function(m) if (m:IsA("Model") or m:IsA("Folder")) and (string.sub(m.Name, 1, 4) == "Sand" or m.Name == "DesertWave") then seen[m.Name] = (seen[m.Name] or 0) + 1 found[m] = true end end)
local function rampart(a, b, turn)                                                   -- the engine decides when it blocks, how high and how long; only the model changes
	local nd, best = nil, nil
	for m in found do if not m.Parent then found[m] = nil else
		for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 elseif p:IsA("Beam") or p:IsA("Trail") then p.Enabled = false end end
		if m.Name == "SandShield" and m:FindFirstChild("Root") then best = m end end end
	if not (best and b) then wall.set(nil) return end
	local ra, rb = a.HumanoidRootPart.Position, b.HumanoidRootPart.Position local l = flat(ra - rb) local y0 = rb.Y - 3 local dy = math.min(0, best.Root.Position.Y - y0) local side = V(-l.Z, 0, l.X) * (turn or 0)
	local p = V(rb.X, y0, rb.Z) + l * (cur and cur.wall or -0.2) wall.set(CFrame.lookAt(p, p + l + side) * C(0, dy * 0.9, 0), 0.80)
end
local function draw(a, b, shock)
	S.foeAway() if band then band.p.CFrame = a.Head.CFrame * band.c end
	if not b then RV.root.CFrame = AWAY wall.set(nil) return end
	rampart(a, b, S.turn or 0.62)
	S.face(RV, shock and "Shock" or "Calm") local rb, ra = b.HumanoidRootPart, a.HumanoidRootPart RV.root.CFrame = rb.CFrame
	if cur and cur.push then local l = flat(ra.Position - rb.Position) local out = flat(workspace.CurrentCamera.CFrame.Position - rb.Position) local pos = rb.Position - l * cur.push RV.root.CFrame = CFrame.lookAt(pos, pos + (l + out * 0.75)) end
	for _, m in RM do local p0, p1 = b:FindFirstChild(m.a), b:FindFirstChild(m.b)
		if p0 and p1 then local r = p0.CFrame:ToObjectSpace(p1.CFrame) m.m.C0 = C(m.a == "HumanoidRootPart" and (r * m.m.C1).Position or m.pos) * r.Rotation * m.turn end end
end
S.cams[1] = { foe = "red", push = 2.5, wall = -0.1, tick = function(t, a, b) draw(a, b) end, shots = { { from = -9, to = 9, name = "loss", side = S.side1 or 1, yaw = 4, fov = 46, d = 12, room = 1.7, lh = 1.1, h = -0.2, zoom = 3 } } }
S.cams[2] = { foe = "red", push = 2.2, wall = -0.1, tick = function(t, a, b) draw(a, b) end, shots = { { from = -9, to = 9, name = "again", side = -1, yaw = 4, fov = 70, d = 11.6, maxd = 12, room = 1.6, lh = 1.1, h = -0.2, zoom = 3 } } }
S.HIT = { 9, 9 }                                                                     -- seconds of the two blasts (set after a trial)
S.cams[3] = { foe = "red", tick = function(t, a, b) draw(a, b, t > 0.5) end, shots = { { from = -9, to = 9, name = "away", side = -1, depth = { back = 6.2, out = 2.3, up = 1.5, w = 0.30, aim = -0.2, lh = 0.4 }, fov = 52 } } }
S.cams[5] = { foe = "red", tick = function(t, a, b) draw(a, b, true) end, shots = { { from = -9, to = 9, name = "boom", on = "foe", side = -1, yaw = 8, fov = 72, d = 11.8, maxd = 12.4, room = 3.4, lh = 1.6, h = -0.4, still = true } } }
local logs = S.prop("Post").ink()
local function training(t, a, b) draw(a, nil) local p = b and b.HumanoidRootPart.Position logs.set(p and t < S.HIT[2] and C(p.X, p.Y - 3, p.Z) or nil) end
S.cams[4] = { foe = "red", tick = training, shots = { { from = -9, to = 9, name = "learnt", side = -1, depth = { back = 7.5, out = 3.0, up = 1.8, w = 0.35, aim = -0.6, lh = 0.6 }, fov = 50 } } }
workspace:GetAttributeChangedSignal("LiveCfg"):Connect(function() local n = workspace:GetAttribute("LiveCfg") if n and S.cams[n] then S.live(S.cams[n]) end end)
_G.Live = S
return S
