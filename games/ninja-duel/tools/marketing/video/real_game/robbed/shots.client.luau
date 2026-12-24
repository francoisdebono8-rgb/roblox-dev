-- The shots (command bar, client, in Play). A shot = {stop, move = {{t, direction, run}}, acts = {{t or condition, fn}}, cam = f(t, root) -> eye, look, fov}.
-- The server starts one: workspace NDShotAt (server time) then NDShot = "name#n". HUD on: that is what says « a game ».
local RSv, lp = game:GetService("RunService"), game.Players.LocalPlayer
local H, V = game.ReplicatedStorage.NDCMHookC, Vector3.new
_G.ND = _G.ND or {} local N = _G.ND N.shots = N.shots or {}
local function T() return workspace:GetServerTimeNow() - (N.at or 0) end
local function sm(path, t) for i = 2, #path do if t <= path[i][1] then local a, b = path[i - 1], path[i] local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) u = u * u * (3 - 2 * u) return a[2]:Lerp(b[2], u) end end return path[#path][2] end
local lag function N.follow(r, k) lag = (lag and (lag - r).Magnitude < 60) and lag:Lerp(r, k) or r return lag end
function N.jump() H:Invoke("jump") end
function N.jj(gap) return function() N.jump() task.wait(gap or .32) N.jump() end end
RSv:BindToRenderStep("NDMove", Enum.RenderPriority.Input.Value + 20, function()
	local s = N.cur if not s then return end
	local t = T() if t < -1 then return end
	if s.stop and t > s.stop then N.cur = nil if not s.free then H:Invoke("run", false) end return end
	if s.free then return end
	local ch = lp.Character local hum = ch and ch:FindFirstChildOfClass("Humanoid") if not hum then return end
	local dir, p = Vector3.zero, ch:GetPivot().Position
	for _, m in s.move or {} do if t >= m[1] then dir = m[2] s.runNow = m[3] end end
	if typeof(dir) == "function" then dir = dir(t, p) end
	if s.runNow ~= s.runWas then s.runWas = s.runNow H:Invoke("run", s.runNow == true) end
	hum:Move(dir, false)
	for i, e in s.acts or {} do if not s.done[i] and ((type(e[1]) == "number" and t >= e[1]) or (type(e[1]) == "function" and t > 0 and e[1](p, t))) then s.done[i] = true task.spawn(e[2]) end end
end)
RSv:BindToRenderStep("NDCam", Enum.RenderPriority.Last.Value + 5, function()
	local s = N.cur or N.hold if not s or not s.cam then return end
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if not root then return end
	local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable
	local p, l, f = s.cam(T(), root.Position, root) cam.CFrame = CFrame.lookAt(p, l) if f then cam.FieldOfView = f end
end)
workspace:GetAttributeChangedSignal("NDShot"):Connect(function()
	local s = N.shots[string.split(workspace:GetAttribute("NDShot"), "#")[1]]
	if s then s.done = {} s.runWas = nil s.runNow = nil N.at = workspace:GetAttribute("NDShotAt") N.cur = s N.hold = s end
end)
function N.free() N.cur = nil N.hold = nil workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
-- he walks north on the avenue, the thief drops from the roof on his right (start (22, 4, -2692.5); snatch at t = .05)
N.shots.rob = { stop = 6, move = { { -1, V(0, 0, -1), false }, { .2, V(0, 0, 0), false } }, cam = function(t)
	local a = V(22, 0, -2716)
	return sm({ { -1, a + V(3, 2.9, -18.5) }, { 1, a + V(3.2, 2.9, -16) }, { 1.5, a + V(3.8, 3.2, -12.8) }, { 3, a + V(3.4, 3.4, -11.5) } }, t),
		sm({ { 0, a + V(3.6, 9.5, 0) }, { .7, a + V(3.2, 8.4, 0) }, { 1.15, a + V(1.6, 4.9, 0) }, { 1.75, a + V(1.9, 5, 0) }, { 2.3, a + V(3, 7.6, 0) }, { 3.1, a + V(.4, 4.7, 0) } }, t), 67
end }
local east, west = { { -.05, V(1, 0, 0), true } }, { { -.05, V(-1, 0, 0), true } }
-- up the wall (start (4, 4, -2712)), over its edge (start (6, 4, -2712))
N.shots.wall1 = { stop = 2, move = east, cam = function(t, r) return sm({ { 0, V(15.5, 3.2, -2727) }, { .65, V(16, 3.6, -2727) }, { 1.35, V(17, 16, -2728) } }, t), N.follow(r, .7) + V(0, 1.6, 0), 74 end }
N.shots.roof1 = { stop = 2.6, move = east, cam = function(t, r) local l = N.follow(r, .5) return sm({ { 0, V(54, 35.5, -2722) }, { 1, V(56, 36, -2721) }, { 2.2, V(76, 37.5, -2719) } }, t), V(l.X, math.max(l.Y, 26), l.Z) + V(0, 1.4, 0), 68 end }
-- roof to roof (start (-146, 58, -2806)), on the water (start (-70, 5, -2665))
N.shots.roofs = { stop = 6.5, move = west, acts = { { function(p) return p.X < -159 end, N.jj(.3) }, { function(p) return p.X < -207 end, N.jj(.3) }, { function(p) return p.X < -254 end, N.jj(.3) } },
	cam = function(_, r) local l = N.follow(r, .3) return l + V(-15, 3.5, -13), l + V(1, 1.2, 0), 72 end }
N.shots.water = { stop = 5, move = west, cam = function(_, r) local l = N.follow(r, .3) return V(l.X - 12.5, 3.6, l.Z - 6.5), l + V(1.2, 1.5, 0), 74 end }
-- the thief on the shore (start (-254, 5, -2680)); then the game's own camera for the VS card
N.shots.found = { stop = 2.6, move = { { -.05, function(_, p) local d = V(-294.6, 0, -2700.9) - V(p.X, 0, p.Z) return d.Magnitude > 1.8 and d.Unit or Vector3.zero end, true } },
	cam = function(t) return sm({ { 0, V(-289.2, 4.4, -2720.5) }, { 2, V(-289.8, 4.2, -2718.5) } }, t), V(-297.4, 5.2, -2702.4), 60 end }
