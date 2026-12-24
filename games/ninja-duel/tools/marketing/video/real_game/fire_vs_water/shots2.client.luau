-- The CM's shots (client): the walk, the foe, the camera. ReplicatedStorage.NDCMRigC in the FILM copy, require(...)() in Play, after hook.client.luau.
-- _G.ND: N.shots[name] = { stop, move, acts, foe(t, p), cam(t, p) -> from, to, fov, free }. The server starts one with _G.Go / _G.Take (shots2.server.luau).
return function()
local RSv, lp = game:GetService("RunService"), game.Players.LocalPlayer
local H, V = game.ReplicatedStorage.NDCMHookC, Vector3.new
local N = { shots = {} } _G.ND = N
local g = game.SoundService.NinjaMusic g.Volume = 0
g:GetPropertyChangedSignal("Volume"):Connect(function() if g.Volume ~= 0 then g.Volume = 0 end end)
local function T() return workspace:GetServerTimeNow() - (N.at or 0) end N.T = T
local function sm(path, t) for i = 2, #path do if t <= path[i][1] then local a, b = path[i - 1], path[i] local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) u = u * u * (3 - 2 * u) if typeof(b[2]) == "number" then return a[2] + (b[2] - a[2]) * u end return a[2]:Lerp(b[2], u) end end return path[#path][2] end N.sm = sm
local lag, lagAt function N.follow(r, k) if lagAt ~= N.at then lagAt = N.at lag = nil end lag = lag and lag:Lerp(r, k) or r return lag end
local la, laAt local function lagA(p, k) if laAt ~= N.at then laAt = N.at la = nil end la = la and la:Lerp(p, k) or p return la end
function N.jump() H:Invoke("jump") end
function N.jj(gap) return function() N.jump() task.wait(gap or .32) N.jump() end end
RSv:BindToRenderStep("NDMove", Enum.RenderPriority.Input.Value + 20, function()
	local s = N.cur if not s then return end
	local t = T() if t < -1.3 then return end
	if s.stop and t > s.stop then N.cur = nil if not s.free then H:Invoke("run", false) end return end
	if s.free then return end
	local ch = lp.Character local hum = ch and ch:FindFirstChildOfClass("Humanoid") if not hum then return end
	local dir, p = Vector3.zero, ch:GetPivot().Position
	for _, m in s.move or {} do if t >= m[1] then dir = m[2] s.runNow = m[3] end end
	if s.runNow ~= s.runWas then s.runWas = s.runNow H:Invoke("run", s.runNow == true) end
	hum:Move(dir, false)
	for i, e in s.acts or {} do if not s.done[i] and t > 0 and e[1](p, t) then s.done[i] = true task.spawn(e[2]) end end
end)
RSv:BindToRenderStep("NDFoe", Enum.RenderPriority.Camera.Value - 10, function()
	local s = N.cur or N.hold if s and s.foe and N.fr then local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if root then local ok, e = pcall(s.foe, T(), root.Position) if not ok then N.err = e end end end
end)
RSv:BindToRenderStep("NDCam", Enum.RenderPriority.Last.Value + 5, function()
	local s = N.cur or N.hold if not s or not s.cam then return end
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not root and not s.free then return end
	local ok, p, l, f = pcall(s.cam, T(), root and root.Position, root) if not ok then N.err = p return end if not p then N.miss = (N.miss or 0) + 1 return end
	local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(p, l) if f then cam.FieldOfView = f end
end)
workspace:GetAttributeChangedSignal("NDShot"):Connect(function()
	local s = N.shots[string.split(workspace:GetAttribute("NDShot"), "#")[1]]
	if s then s.done = {} s.runWas = nil s.runNow = nil N.pa, N.pb = nil, nil N.at = workspace:GetAttribute("NDShotAt") N.cur = s N.hold = s end
end)
function N.free() N.cur = nil N.hold = nil workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
-- the goal strip and the passers-by out of the picture
function N.clean()
	local ink = lp.PlayerGui.NinjaDuelHUD:FindFirstChild("InkHud") if not ink then return "no ink" end
	for _, n in { "Goal", "NewGoal" } do local f = ink:FindFirstChild(n) if f then f.Visible = false f:GetPropertyChangedSignal("Visible"):Connect(function() if f.Visible then f.Visible = false end end) end end
	local folk = workspace:FindFirstChild("KonohaFolk") if folk then N.folk = folk folk.Parent = nil end
	return "clean"
end
-- ------------------------------------------------------------ the foe in the village: his statue (Wanted_<id>), moved here, its clips by NinjaSnatch*
local DROP, HIT = .84, .67
function N.actor()
	for _, d in workspace:GetDescendants() do if d:IsA("Model") and d.Name:sub(1, 7) == "Wanted_" then N.fm = d end end
	N.fr = N.fm:FindFirstChild("HumanoidRootPart")
	for _, d in N.fm:GetDescendants() do if d:IsA("BillboardGui") then d.Enabled = false end end
	return N.fm.Name
end
function N.F(at, look, kind, x, flee)
	local flat = V(look.X, 0, look.Z) if flat.Magnitude < .01 then flat = V(0, 0, 1) end
	N.fr.CFrame = CFrame.lookAt(at, at + flat)
	if not kind then N.fm:SetAttribute("NinjaSnatchAt", nil) return end
	flee = flee or .8
	local since if kind == "drop" then since = x * DROP elseif kind == "hit" then since = DROP + x else since = DROP + HIT + math.clamp(x, 0, .99) * flee end
	N.fm:SetAttribute("NinjaSnatchDrop", DROP) N.fm:SetAttribute("NinjaSnatchHit", HIT) N.fm:SetAttribute("NinjaSnatchFlee", flee)
	N.fm:SetAttribute("NinjaSnatchAt", workspace:GetServerTimeNow() - since)
end
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude
function N.roof(x, z) rp.FilterDescendantsInstances = { lp.Character } local h = workspace:Raycast(V(x, 110, z), V(0, -130, 0), rp) return h and h.Position.Y or 0 end
local function arc(a, b, u, h) return a:Lerp(b, u) + V(0, 4 * h * u * (1 - u), 0) end
local PERCH, A = V(30.6, 28.8, -2718), V(20, 0, -2716) local LAND = A + V(3.6, 3.3, 2.2)
local function amb(t)
	if t < 0 then N.F(PERCH, V(-1, 0, .25))
	elseif t < DROP then N.F(arc(PERCH, LAND, t / DROP, 3), V(-.8, 0, -.4), "drop", t / DROP)
	elseif t < DROP + HIT then N.F(LAND, A - LAND, "hit", t - DROP)
	else local u = math.min(1, (t - DROP - HIT) / .75) N.F(arc(LAND, V(33, 29.5, -2706), u, 7), V(1, 0, .4), "leap", u, .75) end
end
N.shots.perch = { stop = 3, move = { { -1.3, V(0, 0, -1), false }, { 1.05, V(0, 0, 0), false } }, foe = function(t) amb(t - 1) end,
	cam = function(t) return sm({ { 0, V(33.2, 35.6, -2731.5) }, { 1.2, V(32.8, 34.8, -2730) } }, t), sm({ { 0, V(26.6, 22.5, -2715.5) }, { 1, V(26.2, 22, -2715.5) }, { 1.55, V(22, 9, -2714) } }, t), 64 end }
N.shots.hit = { stop = 4.5, move = { { -1.2, V(0, 0, -1), false }, { .25, V(0, 0, 0), false } }, foe = function(t) amb(t - .15) end,
	cam = function(t) return sm({ { -1, A + V(.8, 2.6, -15) }, { .8, A + V(1.0, 2.5, -12.2) }, { 1.3, A + V(1.2, 2.6, -12.6) }, { 2.4, A + V(.2, 2.8, -13) } }, t), sm({ { .2, A + V(1.2, 6.6, 0) }, { .95, A + V(1.2, 4.6, 0) }, { 1.4, A + V(-.2, 4.4, 0) }, { 2.0, A + V(.9, 6.4, 0) }, { 3, A + V(-1.4, 4.4, 0) } }, t), 64 end }
local east, west = { { -.05, V(1, 0, 0), true } }, { { -.05, V(-1, 0, 0), true } }
local function hops(list, h) return function(t)
	if t <= list[1][1] then return list[1][2], nil, list[2][2] - list[1][2] end
	for i = 2, #list do if t < list[i][1] then local a, b = list[i - 1], list[i] local u = (t - a[1]) / (b[1] - a[1]) return arc(a[2], b[2], u, h or 5), u, b[2] - a[2], b[1] - a[1] end end
	local n = #list return list[n][2], nil, list[n][2] - list[n - 1][2]
end end
local function up(x) return V(x, N.roof(x, -2712) + 3.1, -2712) end
local wf = hops({ { 0, V(23, 3.3, -2712) }, { .6, up(33) }, { 1.15, up(50) }, { 1.7, up(68) }, { 2.4, up(92) } }, 5)
local function put(t) local p, u, d, k = wf(t) N.F(p, d, u and "leap" or nil, u, k) end
N.shots.wall = { stop = 2, move = east, foe = put, cam = function(t, r) return sm({ { 0, V(14.5, 3.2, -2729) }, { .55, V(15, 3.6, -2729) }, { 1.35, V(17, 17, -2730) } }, t), sm({ { 0, r + V(5, 5, 0) }, { .5, r + V(3, 5, 0) }, { 1.1, r + V(.5, 1.5, 0) } }, t), 78 end }
N.shots.edge = { stop = 2.6, move = east, foe = put, cam = function(t, r) local l = N.follow(r, .5) return sm({ { 0, V(60, 36, -2724) }, { 1, V(62, 36.6, -2723) }, { 2.2, V(84, 39, -2720) } }, t), V(l.X + 2, math.max(l.Y, 27), l.Z) + V(0, 2, 0), 70 end }
-- the foe always `dx` studs ahead of the avatar, from roof to roof (or on the water: base, h)
local function ahead(list, z, dx, base, h) return function(t, p)
	local x = p.X - dx local a, b for i = 1, #list - 1 do if x <= list[i] and x > list[i + 1] then a, b = list[i], list[i + 1] end end
	if not a then if x > list[1] then a, b = list[1], list[2] else a, b = list[#list - 1], list[#list] end end
	local u = math.clamp((x - a) / (b - a), 0, 1)
	N.F(arc(V(a, base or N.roof(a, z) + 3.1, z), V(b, base or N.roof(b, z) + 3.1, z), u, h), V(-1, 0, 0), t > 0 and "leap" or nil, u, math.abs(b - a) / 42)
end end
N.shots.roofs = { stop = 6.5, move = west, foe = ahead({ -128, -150, -180, -203, -226, -252, -284, -306 }, -2805, 11, nil, 5),
	acts = { { function(p) return p.X < -159 end, N.jj(.3) }, { function(p) return p.X < -207 end, N.jj(.3) }, { function(p) return p.X < -254 end, N.jj(.3) } },
	cam = function(_, r) local l = N.follow(r, .3) return l + V(-26, 4.5, -12), l + V(-5, 2.4, 0), 66 end }
N.shots.water = { stop = 5, move = west, foe = ahead({ -60, -84, -108, -132, -156, -180, -204, -228, -252, -276 }, -2664, 10, 4, 4),
	cam = function(_, r) local l = N.follow(r, .3) return V(l.X - 24, 3.4, l.Z - 8), V(l.X - 3, 6.2, l.Z + 1), 62 end }
-- ------------------------------------------------------------ the duel: duel(fn), fn(t, a, b, s): a the avatar, b the foe, s the axis at the start (A, B on the ground, d from a to b, q to the side, g the gap)
function N.pair()
	local a, b local nd = workspace:FindFirstChild("NinjaDuels") if not nd then return end
	for _, d in nd:GetDescendants() do if d:IsA("Model") then if d.Name == "PlayerFighter" then a = d:FindFirstChild("HumanoidRootPart") or a elseif d.Name == "AIFighter" then b = d:FindFirstChild("HumanoidRootPart") or b end end end
	return a, b
end
local S1 = {}
function N.duel(fn) return { stop = 30, free = true, cam = function(t)
	if not N.pa or not N.pa.Parent or not N.pb or not N.pb.Parent then N.pa, N.pb = N.pair() end
	local a, b = N.pa and N.pa.Position, N.pb and N.pb.Position if not a or not b then return end
	if S1.at ~= N.at then S1 = { at = N.at } local d = V(b.X - a.X, 0, b.Z - a.Z) S1.g = d.Magnitude S1.d = d.Unit local q = S1.d:Cross(V(0, 1, 0)) S1.q = q:Dot(V(-.6, 0, -.8)) < 0 and -q or q S1.A = V(a.X, 0, a.Z) S1.B = V(b.X, 0, b.Z) end
	return fn(t, a, b, S1) end } end
-- over the foe's shoulder; the dragon leaves him, the camera flies with it to the avatar, who leaps over it and spits the fire down at us
N.shots.rush = N.duel(function(t, a, b, s)
	s.y = s.y and s.y + (a.Y - s.y) * .3 or a.Y
	local p = sm({ { -.3, s.B + s.d * 9.5 + s.q * 3.8 + V(0, 3.4, 0) }, { .5, s.B + s.d * 8 + s.q * 3.6 + V(0, 3.2, 0) }, { 1.0, s.A + s.d * 11 + s.q * 4 + V(0, 1.6, 0) }, { 2.4, s.A + s.d * 10.5 + s.q * 3 + V(0, 1.6, 0) } }, t)
	local look = V(a.X, 3.6 + (s.y - 4) * .72, a.Z)
	local l = sm({ { .1, s.A:Lerp(s.B, .3) + s.q * .6 + V(0, 5, 0) }, { .7, look } }, t) if t > .7 then l = look end
	return p, l, 66 end)
-- the blows, from the side, both always in the picture
N.shots.juggle = N.duel(function(t, a, b, s)
	local flat = V(a.X - b.X, 0, a.Z - b.Z).Magnitude local top = math.max(a.Y, b.Y) local want = math.clamp(math.max(flat * 1.55 + 5.5, (top - 1) * 1.05 + 5), 11, 36)
	local mid = V((a.X + b.X) / 2, 0, (a.Z + b.Z) / 2)
	s.m = s.m and s.m:Lerp(mid, .25) or mid s.k = s.k and s.k + (want - s.k) * .2 or want s.t = s.t and s.t + (top - s.t) * .22 or top
	return s.m + s.q * s.k * .93 + s.d * s.k * .30 + V(0, 1.7, 0), s.m + V(0, 3.4 + (s.t - 4) * .42, 0), 62 end)
-- water against fire: from the side, low, wide; then the steam rolls over us
N.shots.clash = N.duel(function(t, a, b, s)
	local m = s.A:Lerp(s.B, .5)
	return sm({ { -.3, m + s.q * 17.5 + s.d * 5 + V(0, 1.5, 0) }, { .9, m + s.q * 16 + s.d * 4 + V(0, 1.5, 0) }, { 2, m + s.q * 14.5 + s.d * 3.4 + V(0, 1.6, 0) } }, t), m + V(0, 5.4, 0), 88 end)
-- the last fireball, over the foe's shoulder, into the lens; then a push in on the avatar's face
N.shots.fire = N.duel(function(t, a, b, s)
	local l = lagA(V(a.X, 5.2, a.Z) + s.d * (t < 1.6 and s.g * .12 or 0), .12)
	return sm({ { 0, s.B + s.d * 7 + s.q * 4.6 + V(0, 3.2, 0) }, { 1.2, s.B + s.d * 6 + s.q * 4.6 + V(0, 3.4, 0) }, { 2.2, s.B + s.d * 7.5 + s.q * 4.2 + V(0, 3.6, 0) }, { 4.6, s.A + s.d * 9 + s.q * 2.4 + V(0, 3.4, 0) } }, t), l, 60 end)
-- the black fan of the Water Dragon's landing and its puddle (told to the DEV) out of the picture
workspace.DescendantAdded:Connect(function(d) if N.noPlane and (d.Name == "FXPlane" or d.Name == "Puddle") then task.defer(function() pcall(function() d:Destroy() end) end) end end)
N.noPlane = true
return "client rig " .. N.clean() .. " " .. N.actor()
end
