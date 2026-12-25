-- « FIRE VS WATER. » v4 (client), 25/12: the village's side of the film: the dive onto the lake, the run, the ninja who stops and turns round.
-- After hook.client.luau (NDCMHookC). _G.NH: shots[name] = { stop, move, acts, foe(t, p), cam(t, p) }; the server starts one with NHShot / NHShotAt.
return function()
local RSv, lp = game:GetService("RunService"), game.Players.LocalPlayer
local H, V = game.ReplicatedStorage.NDCMHookC, Vector3.new
local N = { shots = {} } _G.NH = N
local function T() return workspace:GetServerTimeNow() - (N.at or 0) end N.T = T
local function ez(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end
RSv:BindToRenderStep("NHMove", Enum.RenderPriority.Input.Value + 20, function()
	local s = N.cur if not s then return end local t = T() if t < -.6 then return end
	if t > s.stop then N.cur = nil N.hold = nil H:Invoke("run", false) workspace.CurrentCamera.CameraType = Enum.CameraType.Custom return end
	local ch = lp.Character local hum = ch and ch:FindFirstChildOfClass("Humanoid") if not hum then return end
	local p = ch:GetPivot().Position local dir, run = s.move(t, p) if run ~= s.was then s.was = run H:Invoke("run", run) end hum:Move(dir, false)
	for i, e in s.acts or {} do if not s.done[i] and e[1](p, t) then s.done[i] = true e[2](ch) end end
end)
RSv:BindToRenderStep("NHFoe", Enum.RenderPriority.Camera.Value - 10, function() local s = N.cur if s and s.foe and N.fr then local r = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if r then local ok, e = pcall(s.foe, T(), r.Position) if not ok then N.err = e end end end end)
RSv:BindToRenderStep("NHCam", Enum.RenderPriority.Last.Value + 6, function(dt) local s = N.cur if not s then return end local r = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if not r then return end
	local ok, p, l, f = pcall(s.cam, T(), r.Position, dt) if not ok then N.err = p return end local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable cam.CFrame = CFrame.lookAt(p, l) cam.FieldOfView = f end)
workspace:GetAttributeChangedSignal("NHShot"):Connect(function() local s = N.shots[string.split(workspace:GetAttribute("NHShot"), "#")[1]] if s then s.done = {} s.was = nil s.m = {} N.at = workspace:GetAttribute("NHShotAt") N.cur = s end end)
-- the ninja in the village: his statue (Wanted_<id>), moved here, its clips by NinjaSnatch*
function N.actor()
	for _, d in workspace:GetDescendants() do if d:IsA("Model") and d.Name:sub(1, 7) == "Wanted_" then N.fm = d end end
	N.fr = N.fm:FindFirstChild("HumanoidRootPart") for _, d in N.fm:GetDescendants() do if d:IsA("BillboardGui") then d.Enabled = false end end return N.fm.Name
end
function N.F(at, look, leap, u, flee)
	N.fr.CFrame = CFrame.lookAt(at, at + V(look.X, 0, look.Z)) if not leap then N.fm:SetAttribute("NinjaSnatchAt", nil) return end
	N.fm:SetAttribute("NinjaSnatchDrop", .84) N.fm:SetAttribute("NinjaSnatchHit", .67) N.fm:SetAttribute("NinjaSnatchFlee", flee) N.fm:SetAttribute("NinjaSnatchAt", workspace:GetServerTimeNow() - (1.51 + math.clamp(u, 0, .99) * flee))
end
local function arc(a, b, u, h) return a:Lerp(b, u) + V(0, 4 * h * u * (1 - u), 0) end
-- arrive: he falls from a roof onto the lake, runs on it after the ninja; the ninja lands, turns round; both stop, face to face, where the duel starts
local Z, XA, XB, X0, GY = -2635, -286, -300, -176, 4.1
N.W = { X0 = X0, dx = 13, hop = 24, top = 34 }
N.shots.arrive = { stop = 7, move = function(t, p) if t > 0 and p.X > XA + 4.5 then return V(-1, 0, math.clamp((Z - p.Z) * .1, -.4, .4)), true end return Vector3.zero, false end,
	acts = { { function(_, t) return t >= -.5 end, function(ch) ch:PivotTo(CFrame.lookAt(V(N.W.X0 + 14, GY + N.W.top, Z), V(0, GY + N.W.top, Z) - V(1000, 0, 0))) ch.HumanoidRootPart.Anchored = true end },
		{ function(_, t) return t >= 0 end, function(ch) local r = ch.HumanoidRootPart r.Anchored = false r.AssemblyLinearVelocity = V(-34, 8, 0) end } },
	foe = function(t, p)
		local x = p.X - N.W.dx local n = math.floor((XB - x) / N.W.hop) local b = XB - n * N.W.hop local a = b + N.W.hop -- his landings: XB, XB + 24, ...
		if x <= XB then N.F(V(XB, GY, Z), V(1, 0, 0)) return end
		if x > N.W.X0 - 2 then N.F(V(x, math.max(GY, p.Y - 6), Z), V(-1, 0, 0), true, .5, .6) return end
		a = XB + math.ceil((x - XB) / N.W.hop) * N.W.hop b = a - N.W.hop local u = (a - x) / N.W.hop N.F(arc(V(a, GY, Z), V(b, GY, Z), u, 4), V(-1, 0, 0), true, u, .57)
	end,
	cam = function(t, p, dt) local m = N.cur.m local w = N.W m.x = m.x and m.x + (p.X - m.x) * (1 - math.exp(-dt * 12)) or p.X m.y = m.y and m.y + (p.Y - m.y) * (1 - math.exp(-dt * 14)) or p.Y
		local x = math.min(m.x, w.X0 + 6) local c, l = V(x - 27, 3.2, Z - 9), V(x - 4, 5.6 + math.max(0, m.y - GY) * .55, Z + .5) -- in front of him, low, going back as fast as he comes
		local e = ez((XA + 34 - m.x) / 30) local C, D = N.P[1], N.P[2] -- then round to their side: the duel's own first picture
		return c:Lerp(C, e), l:Lerp(D, e), 62 + (N.P[3] - 62) * e
	end }
N.P = { V(-297.52, 3.61, -2672.63), V(-292.75, 3.02, -2632.92), 54 }
return "hub"
end
