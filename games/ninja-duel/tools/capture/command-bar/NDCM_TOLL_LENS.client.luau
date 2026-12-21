-- CM 21/12 22 h, « He wants ALL my money. »: the lens of NDCM_MINATO_LENS (same
-- kinds of shots, 60 i/s) with this scene's shots. Client command bar, in Play,
-- before NDCM_TOLL_TAKE on the server. Whoever acts is seen from the front.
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
-- the stretched wire (Client/Effects FX:planted: Model "Tripwire", Root at the stake, an invisible tip at the far end)
local function wireLine()
	for _, d in workspace:GetDescendants() do
		if d:IsA("Model") and d.Name == "Tripwire" then
			local root = d:FindFirstChild("Root")
			local tip
			for _, p in d:GetChildren() do if p:IsA("BasePart") and p ~= root and p.Transparency >= 1 then tip = p end end
			if root and tip then return root.Position, tip.Position end
		end
	end
	return nil
end
_G.NDWireLine = wireLine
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
	local function at(v) return o + x * v[1] + Y * v[2] + z * v[3] end
	local look, eye
	local who = s.track == "foe" and bot or ch
	local other = (who == bot) and ch or bot
	if s.track == "both" then look = (headOf(ch) + headOf(bot)) / 2 elseif s.track then look = headOf(who) elseif s.look then look = at(s.look) else look = headOf(ch) end
	look += Vector3.new(0, s.lh or 0, 0)
	if s.pair then
		local l = flat(headOf(bot) - headOf(ch))
		local p = Vector3.new(-l.Z, 0, l.X)
		if s.fixedSide then
			if not frozen[si] then frozen[si] = { ref = (p:Dot(x) >= 0) and p or -p } end
			if p:Dot(frozen[si].ref) < 0 then p = -p end
			frozen[si].ref = p
		elseif p:Dot(x) < 0 then p = -p end
		local d = s.pair[1]
		if s.fit then d = math.max(d, (headOf(bot) - headOf(ch)).Magnitude * s.fit) end
		eye = look + p * d + Y * s.pair[2] + l * s.pair[3]
	elseif s.front then
		local root = who.HumanoidRootPart
		local f = s.toOther and flat(headOf(other) - headOf(who)) or flat(root.CFrame.LookVector)
		local rt = Vector3.new(-f.Z, 0, f.X)
		if s.lockFront and frozen[si] then f, rt = frozen[si].f, frozen[si].rt elseif s.lockFront then frozen[si] = { f = f, rt = rt } end
		eye = headOf(who) + f * s.front[1] + rt * s.front[2] + Y * s.front[3]
	elseif s.over then
		local d = flat(headOf(other) - headOf(who))
		if frozen[si] then d = frozen[si].d else frozen[si] = { d = d } end
		local sideV = Vector3.new(-d.Z, 0, d.X)
		if sideV:Dot(x) < 0 then sideV = -sideV end
		eye = headOf(who) - d * s.over[1] + Y * s.over[2] + sideV * (s.over[3] or 0)
		look = (headOf(who) + headOf(other)) / 2 + Y * (s.lh or 0)
	elseif s.pov then
		local f = flat(headOf(other) - headOf(who))
		eye = headOf(who) + f * s.pov[1] + Y * s.pov[2]
		look = headOf(other) + Y * (s.lh or 0)
	elseif s.wire then
		if not frozen[si] then
			local R, T = wireLine()
			if R then
				local u = flat(T - R)
				local n = Vector3.new(-u.Z, 0, u.X)
				local av, fo = headOf(ch), headOf(bot)
				if (av - R):Dot(n) < 0 then n = -n end
				local dA, dF = (av - R):Dot(n), (fo - R):Dot(n)
				local k = (dF ~= dA) and dF / (dF - dA) or 0.5
				local cross = fo:Lerp(av, math.clamp(k, 0, 1))
				local onWire = R + u * (cross - R):Dot(u)
				frozen[si] = { e = Vector3.new(onWire.X, R.Y, onWire.Z) + n * s.wire[1] + u * (s.wire[3] or 0) }
			else
				frozen[si] = { e = headOf(ch) + Vector3.new(0, -2, 0) }
			end
		end
		eye = frozen[si].e + Y * s.wire[2]
	elseif s.drone then
		if not frozen[si] then
			local a, f = ch.HumanoidRootPart.Position, bot.HumanoidRootPart.Position
			local d = flat(f - a)
			local sv = Vector3.new(-d.Z, 0, d.X)
			frozen[si] = { e = a + d * s.drone[1] + sv * s.drone[2] + Y * s.drone[3], l = a + d * s.drone[4] }
		end
		eye, look = frozen[si].e, frozen[si].l
	elseif s.rel then
		eye = look + x * s.eye[1] + Y * s.eye[2] + z * s.eye[3]
	else
		eye = at(s.eye)
	end
	local target = CFrame.lookAt(eye, look)
	if lastName ~= s.name or not smooth or not s.rate then smooth = target else smooth = smooth:Lerp(target, math.clamp(dt * s.rate, 0, 1)) end
	if lastName ~= s.name then
		local function side(m)
			local rr = m.HumanoidRootPart
			return math.floor(flat(rr.CFrame.LookVector):Dot(flat(eye - rr.Position)) * 100) / 100
		end
		table.insert(_G.NDCamLog, string.format("%.2f %s avFront=%.2f foeFront=%.2f gap=%.1f", t, s.name, side(ch), side(bot), (A.Position - B.Position).Magnitude))
	end
	lastName = s.name
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = smooth
	cam.FieldOfView = s.fov or 50
end)
-- the shots (scene seconds; X as in NDTollSpec)
local X = 2.2
_G.NDThumbShots = {
	{ name = "T1_charge", from = -1, to = 1.2, track = "foe", lh = -1.2, eye = { 6, 2.5, -7 }, fov = 34 },
	{ name = "T2_toll", from = 1.2, to = 2.45, track = "foe", lh = 0.7, front = { 7.5, 1.4, 0.2 }, toOther = true, lockFront = true, fov = 52 },
	{ name = "T3_no", from = 2.45, to = X + 0.95, track = "avatar", lh = 0.6, front = { 6, -1.4, 0.2 }, toOther = true, lockFront = true, fov = 50 },
	{ name = "T4_avatar", from = X + 0.95, to = X + 1.85, track = "avatar", lh = -0.6, front = { 4, 6.5, 0.4 }, lockFront = true, fov = 55 },
	{ name = "T5_bandit", from = X + 1.85, to = X + 2.7, track = "foe", lh = -0.6, front = { 4, -6.5, 0.4 }, lockFront = true, fov = 55 },
	{ name = "T6_side", from = X + 2.7, to = X + 5.0, track = "both", lh = -0.8, pair = { 11, 3, 0 }, fixedSide = true, fit = 1.1, fov = 60, rate = 10 },
	{ name = "T7_line", from = X + 5.0, to = 16, track = "avatar", lh = 1.0, front = { 10, 2, 1.0 }, lockFront = true, fov = 55 },
}
return "armed " .. tostring(cam.ViewportSize)
