-- The CM's duels (client), 25/12: every exchange with both bodies in the picture, who throws, on whom, the blow that lands.
-- N.shots[name] = { {from, cam}, ... }: the cuts of one take; cam(t, a, b, s, dt) -> from, to, fov. s: the axis at the start.
return function()
local RSv, lp = game:GetService("RunService"), game.Players.LocalPlayer
local V = Vector3.new
local N = { shots = {} } _G.ND = N
local g = game.SoundService:FindFirstChild("NinjaMusic") if g then g.Volume = 0 g:GetPropertyChangedSignal("Volume"):Connect(function() if g.Volume ~= 0 then g.Volume = 0 end end) end
local function T() return workspace:GetServerTimeNow() - (N.at or 0) end N.T = T
local function sm(path, t) for i = 2, #path do if t <= path[i][1] then local a, b = path[i - 1], path[i] local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) u = u * u * (3 - 2 * u) return a[2]:Lerp(b[2], u) end end return path[#path][2] end N.sm = sm
function N.pair()
	local a, b local nd = workspace:FindFirstChild("NinjaDuels") if not nd then return end
	for _, d in nd:GetDescendants() do if d:IsA("Model") then if d.Name == "PlayerFighter" then a = d:FindFirstChild("HumanoidRootPart") or a elseif d.Name == "AIFighter" then b = d:FindFirstChild("HumanoidRootPart") or b end end end
	return a, b
end
-- the camera on the side `dir`, just far enough for every point of pts to be in the picture; o: fov, mx, my (share of the picture), up (the subjects above the middle), k (how fast it follows), min
function N.fit(s, key, pts, dir, o, dt)
	local f = -dir.Unit local r = f:Cross(V(0, 1, 0)).Unit local u = r:Cross(f)
	local vs = workspace.CurrentCamera.ViewportSize local tv = math.tan(math.rad(o.fov / 2)) local th = tv * vs.X / vs.Y
	local x0, x1, y0, y1, zs = math.huge, -math.huge, math.huge, -math.huge, 0
	for _, p in pts do local x, y = p:Dot(r), p:Dot(u) x0 = math.min(x0, x) x1 = math.max(x1, x) y0 = math.min(y0, y) y1 = math.max(y1, y) zs += p:Dot(f) end
	local cx, cy, cz = (x0 + x1) / 2, (y0 + y1) / 2, zs / #pts
	local D = o.min or 8 for _, p in pts do local z = cz - p:Dot(f) D = math.max(D, math.abs(p:Dot(r) - cx) / (o.mx * th) + z, math.abs(p:Dot(u) - cy) / (o.my * tv) + z) end
	local st, c = s[key], V(cx, cy, cz) if not st then st = { c = c, D = D } s[key] = st else local k = 1 - math.exp(-dt * (o.k or 8)) st.c = st.c:Lerp(c, k) st.D += (D - st.D) * (D > st.D and math.min(1, k * 1.6) or k) end
	local m = r * st.c.X + u * (st.c.Y - (o.up or 0) * tv * st.D) + f * st.c.Z local p = m - f * st.D
	if p.Y < 1.7 then local l = 1.7 - p.Y p += V(0, l, 0) m += V(0, l * .6, 0) end
	return p, m, o.fov
end
local function body(p, w) w = w or 1.5 return { p + V(w, 2.8, 0), p + V(-w, 2.8, 0), p + V(0, 2.8, w), p + V(0, 2.8, -w), p - V(0, 3, 0) } end
local function all(...) local o = {} for _, l in { ... } do for _, p in l do table.insert(o, p) end end return o end
N.body, N.all = body, all
local S = {}
local last = os.clock()
RSv:BindToRenderStep("NDCam", Enum.RenderPriority.Last.Value + 5, function()
	local dt = math.min(.1, os.clock() - last) last = os.clock()
	local cuts = N.cur if not cuts then return end
	if not N.pa or not N.pa.Parent or not N.pb or not N.pb.Parent then N.pa, N.pb = N.pair() end
	local a, b = N.pa and N.pa.Position, N.pb and N.pb.Position if not a or not b then N.miss = (N.miss or 0) + 1 return end
	if S.at ~= N.at then S = { at = N.at } local d = V(b.X - a.X, 0, b.Z - a.Z) S.g = d.Magnitude S.d = d.Unit local q = S.d:Cross(V(0, 1, 0)) S.q = q:Dot(V(-.6, 0, -.8)) < 0 and -q or q S.A = V(a.X, 0, a.Z) S.B = V(b.X, 0, b.Z) end
	local t = T() local c = cuts[1] for _, e in cuts do if t >= e[1] then c = e end end
	local ok, p, l, f = pcall(c[2], t, a, b, S, dt) if not ok then N.err = p return end
	local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = CFrame.lookAt(p, l) cam.FieldOfView = f or 60
end)
workspace:GetAttributeChangedSignal("NDShot"):Connect(function()
	local s = N.shots[string.split(workspace:GetAttribute("NDShot"), "#")[1]] if s then N.pa, N.pb = nil, nil N.at = workspace:GetAttribute("NDShotAt") N.cur = s end
end)
function N.free() N.cur = nil workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
function N.clean() local hud = lp.PlayerGui:FindFirstChild("NinjaDuelHUD") local ink = hud and hud:FindFirstChild("InkHud") if ink then for _, n in { "Goal", "NewGoal" } do local f = ink:FindFirstChild(n) if f then f.Visible = false f:GetPropertyChangedSignal("Visible"):Connect(function() if f.Visible then f.Visible = false end end) end end end local folk = workspace:FindFirstChild("KonohaFolk") if folk then folk.Parent = nil end return "clean" end
-- ------------------------------------------------------------ the pictures
local Y = V(0, 1, 0)
local function axis(a, b, s) local d = V(b.X - a.X, 0, b.Z - a.Z) d = d.Magnitude > .5 and d.Unit or s.d local q = d:Cross(Y) if q:Dot(s.q) < 0 then q = -q end return d, q end
-- the foe weaves, his dragon leaves him: 3/4 front, he looks to the left
local function foeCast(t, a, b, s, dt) return N.fit(s, "fc", all(body(s.B + Y * 4.1, 2), { s.B + Y * 9.5 }), -s.d * .75 + s.q * .8 + Y * .02, { fov = 58, mx = .62, my = .62, up = .1, k = 5, min = 9 }, dt) end
-- the avatar draws his breath, the fire at his mouth: 3/4 front, he looks to the right
local function cast(s, a, dt) return N.fit(s, "mc", all(body(a, 1.6), { a + s.md * 4.5 }), s.md * .72 + s.mq * .8 + Y * .02, { fov = 52, mx = .76, my = .52, up = .06, k = 6, min = 8 }, dt) end
local function meCast(t, a, b, s, dt) if not s.md then s.md, s.mq = axis(a, b, s) end return cast(s, a, dt) end
-- the same from where he LOOKS, not from where the foe is: thrown in the air, the foe can be behind him, and meCast then films his back
-- (written again from the one used live on 25/12, not played since)
local function meCast2(t, a, b, s, dt) if not s.md then local l = N.pa.CFrame.LookVector s.md = V(l.X, 0, l.Z).Unit local q = s.md:Cross(Y) s.mq = q:Dot(s.q) < 0 and -q or q end return cast(s, a, dt) end
-- his face, a slow push in
local function face(t, a, b, s, dt) local l = N.pa.CFrame.LookVector l = V(l.X, 0, l.Z).Unit local r = l:Cross(Y) return N.fit(s, "face", body(a, 1.2), l * .95 + r * .3 + Y * .02, { fov = 50, mx = .9, my = math.clamp(.36 + (t - 5.4) * .13, .36, .62), up = -.05, k = 12, min = 5 }, dt) end
-- the pair from the side, both always whole
local function side(key, o) return function(t, a, b, s, dt) return N.fit(s, key, all(body(a), body(b), o.pts and o.pts(t, a, b, s) or {}), s.q + s.d * (o.d or 0) + Y * (o.h or .04), o, dt) end end
-- the dragon goes from the foe to the avatar, who leaps over it (the camera beside the foe)
local function rush(t, a, b, s, dt)
	s.y = s.y and s.y + (a.Y - s.y) * (1 - math.exp(-dt * 20)) or a.Y
	return sm({ { .5, s.B + s.d * 5.5 + s.q * 4.2 + Y * 3 }, { 1.0, s.A + s.d * 11.5 + s.q * 4.2 + Y * 1.8 } }, t), V(a.X, 3.6 + (s.y - 4) * .72, a.Z), 66 end
local ft = side("ft", { fov = 56, mx = .88, my = .66, up = .05, k = 9, d = .22, h = .02, min = 9 })
local fin = side("fin", { fov = 62, mx = .80, my = .62, up = .02, k = 5, d = .45, h = .06 })
local clash = side("cl", { fov = 84, mx = .95, my = .8, up = .0, k = 3, d = .45, h = .02 })
N.shots.dodge = { { -9, foeCast }, { .68, rush }, { 1.0, side("dn", { fov = 60, mx = .78, my = .70, up = .02, k = 6, d = .5, h = .10 }) } }
N.shots.clashFoe = { { -9, foeCast }, { .74, clash } }
N.shots.clashMe = { { -9, meCast }, { .64, clash } }
N.shots.fight = { { -9, ft }, { 3.30, meCast2 }, { 4.06, fin }, { 5.4, face } }
N.shots.fightWide = { { -9, ft }, { 3.30, fin }, { 5.4, face } }
return "client rig " .. N.clean()
end
