-- client side, once, in a Play of the work place: only the street of the film stays, the evening's picture, the slow clock of the takes.
-- before: watch workspace for "PlayerFighter" (two WrapLayer) and clone it into _G.AvatarMaster, then NDTake x3 (NDCM_V_take). after: _G.FightData, require(NDCM_V_h7), _G.Shoot(from, to, speed)
local RS, L, P = game:GetService("RunService"), game.Lighting, game.Players.LocalPlayer
local far = Instance.new("Folder")
_G.NDFar = far
for _, k in workspace:GetChildren() do
	if (k:IsA("Folder") or k:IsA("Model")) and k.Name ~= "NinjaDuelHub" and k.Name ~= "HuntStage" and k.Name ~= "NinjaDuels" then
		k.Parent = nil
	end
end
local hub = workspace.NinjaDuelHub
for _, k in hub:GetChildren() do
	if k.Name ~= "District_Konoha" and k.Name ~= "Ground" then
		k.Parent = far
	end
end
local v2 = hub.District_Konoha.KonohaV2
for i, p in v2:GetDescendants() do
	if p:IsA("BasePart") then
		local q, r = p.Position, math.max(p.Size.X, p.Size.Z) / 2
		local near = (Vector3.new(q.X, 0, q.Z) - Vector3.new(0, 0, -3345)).Magnitude - r < 420 or (math.abs(q.X) - r < 150 and q.Z > -3345 and q.Z < -2300)
		if p:FindFirstAncestor("houses") or not near then
			p.Parent = far
		end
	end
	if i % 800 == 0 then
		task.wait()
	end
end
-- the ground group is imported at 0.704 of its size (engine limit of 2048 studs): put back for the film only
local k, c = 384 / 545.7, Vector3.new(0, 0, -2898)
for _, p in v2:GetDescendants() do
	if p:IsA("BasePart") and (string.sub(p.Name, 1, 4) == "rue_" or string.sub(p.Name, 1, 11) == "sol_village" or string.find(p.Name, "place_du")) then
		local d = p.Position - c
		p.Size = Vector3.new(p.Size.X / k, p.Size.Y, p.Size.Z / k)
		p.CFrame = CFrame.new(c.X + d.X / k, p.Position.Y, c.Z + d.Z / k) * p.CFrame.Rotation
	end
end
L.NinjaLookDepth.Enabled, L.NinjaLookRays.Enabled, L.NinjaLookAtmosphere.Density = false, false, 0
L.NinjaLookBloom.Intensity, L.NinjaLookBloom.Threshold = 0.25, 2.6
for _, s in P.PlayerGui:GetChildren() do
	if s:IsA("ScreenGui") then
		s.Enabled = false
	end
end
_G.Look = { ExposureCompensation = 0.10, Brightness = 3.3, ClockTime = 16.5, GeographicLatitude = -14, Ambient = Color3.new(0.525, 0.471, 0.439), OutdoorAmbient = Color3.new(0.698, 0.635, 0.596), ColorShift_Top = Color3.new(1, 0.776, 0.549), ColorShift_Bottom = Color3.new(0.518, 0.518, 0.651), EnvironmentDiffuseScale = 0.8, EnvironmentSpecularScale = 0.4 }
RS:BindToRenderStep("NDSlow", Enum.RenderPriority.Last.Value + 50, function()
	local s = _G.Slow
	if s then
		_G.StageT0 = nil
		_G.StageFreeze = math.min(s.a + math.max(0, os.clock() - s.c) * s.k, s.b)
	end
end)
_G.Shoot = function(a, b, q)
	_G.Slow = { a = a, b = b, k = q, c = os.clock() + 0.6 }
	return (b - a) / q + 0.6
end
