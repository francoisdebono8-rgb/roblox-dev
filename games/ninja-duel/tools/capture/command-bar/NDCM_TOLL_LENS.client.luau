task.wait(1)
local RS = game:GetService("RunService")
local P = game.Players.LocalPlayer
local panel = P:WaitForChild("PlayerGui"):WaitForChild("ClipAssistPanel", 10)
local r = panel:WaitForChild("Report")
r:Invoke("preset", false) r:Invoke("prepare") r:Invoke("show", false)
local dof = game:GetService("Lighting"):FindFirstChild("NinjaLookDepth") if dof then dof.Enabled = false end
settings().Rendering.QualityLevel = Enum.QualityLevel.Level12
if _G.NDDmgConn then _G.NDDmgConn:Disconnect() end
_G.NDDmgConn = workspace.DescendantAdded:Connect(function(d)
	if not d:IsA("BillboardGui") then return end
	task.defer(function()
		local label = d:FindFirstChildOfClass("TextLabel")
		if label and string.match(label.Text, "^%-%d+$") then d.Enabled = false end
	end)
end)
local cam = workspace.CurrentCamera
local function find(name)
	local nd = workspace:FindFirstChild("NinjaDuels")
	if not nd then return nil end
	local found
	for _, d in nd:GetDescendants() do if d.Name == name and d:IsA("Model") then found = d end end
	return found
end
local function flat(v) local f = Vector3.new(v.X, 0, v.Z) return f.Magnitude > 1e-3 and f.Unit or Vector3.new(0, 0, 1) end
local lastT0, anchor, smooth, lastName, frozen
_G.NDFps = { n = 0 }
pcall(function() RS:UnbindFromRenderStep("NDThumbCam") end)
RS:BindToRenderStep("NDThumbCam", Enum.RenderPriority.Last.Value + 20, function(dt)
	local t0 = workspace:GetAttribute("NDThumbT0")
	if not t0 then return end
	if t0 ~= lastT0 then lastT0, anchor, smooth, lastName, frozen = t0, nil, nil, nil, {} _G.NDFps = { n = 0 } _G.NDCamLog = {} end
	local t = workspace:GetServerTimeNow() - t0
	if t > 0 and t < 10 then _G.NDFps.n += 1 end
	local ch, bot = find("PlayerFighter"), find("AIFighter")
	if not (ch and bot and ch:FindFirstChild("HumanoidRootPart") and bot:FindFirstChild("HumanoidRootPart")) then return end
	for _, p in ch:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = 0 end end
	local A, B = ch.HumanoidRootPart, bot.HumanoidRootPart
	if not anchor and t >= 0.05 then
		local z = flat(B.Position - A.Position)
		anchor = { o = (A.Position + B.Position) / 2 * Vector3.new(1, 0, 1) + Vector3.new(0, A.Position.Y - 3, 0), z = z, x = Vector3.new(-z.Z, 0, z.X) }
	end
	if not anchor then return end
	local o, x, z, Y = anchor.o, anchor.x, anchor.z, Vector3.yAxis
	local s, si
	for i, sh in _G.NDThumbShots do if t >= sh.from and t < sh.to then s, si = sh, i end end
	if not s then return end
	local function headOf(m) local h = m:FindFirstChild("Head") return h and h.Position or m.HumanoidRootPart.Position end
	local who = s.track == "foe" and bot or ch
	local other = (who == bot) and ch or bot
	local look = s.track == "both" and headOf(ch):Lerp(headOf(bot), s.bias or 0.5) or headOf(who)
	if s.body then look = who.HumanoidRootPart.Position end
	look += Vector3.new(0, s.lh or 0, 0)
	local eye
	if s.pair then
		local l = flat(headOf(bot) - headOf(ch))
		local p = Vector3.new(-l.Z, 0, l.X)
		if not frozen[si] then frozen[si] = { ref = (p:Dot(x) >= 0) and p or -p } end
		if p:Dot(frozen[si].ref) < 0 then p = -p end
		frozen[si].ref = p
		if s.fixed then p, l = x * (s.sgn or 1), z end
		local d = s.pair[1]
		if s.fit then d = math.min(math.max(d, (headOf(bot) - headOf(ch)).Magnitude * s.fit), s.maxd or 1e3) end
		eye = look + p * d + Y * s.pair[2] + l * s.pair[3]
	elseif s.beside then
		eye = (s.body and who.HumanoidRootPart.Position or headOf(who)) + x * s.beside[1] + Y * s.beside[2] + z * s.beside[3]
	elseif s.front then
		local f = s.toOther and flat(headOf(other) - headOf(who)) or flat(who.HumanoidRootPart.CFrame.LookVector)
		local rt = Vector3.new(-f.Z, 0, f.X)
		if s.lockFront and frozen[si] then f, rt = frozen[si].f, frozen[si].rt elseif s.lockFront then frozen[si] = { f = f, rt = rt } end
		eye = headOf(who) + f * s.front[1] + rt * s.front[2] + Y * s.front[3]
	else
		eye = o + x * s.eye[1] + Y * s.eye[2] + z * s.eye[3]
	end
	local target = CFrame.lookAt(eye, look)
	if lastName ~= s.name or not smooth or not s.rate then smooth = target else smooth = smooth:Lerp(target, math.clamp(dt * s.rate, 0, 1)) end
	if lastName ~= s.name then
		local function side(m) local rr = m.HumanoidRootPart return math.floor(flat(rr.CFrame.LookVector):Dot(flat(eye - rr.Position)) * 100) / 100 end
		table.insert(_G.NDCamLog, string.format("%.2f %s av=%.2f foe=%.2f gap=%.1f", t, s.name, side(ch), side(bot), (A.Position - B.Position).Magnitude))
	end
	lastName = s.name
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = smooth
	cam.FieldOfView = s.fov or 50
end)
_G.NDThumbShots = _G.NDThumbShots or {}
return true