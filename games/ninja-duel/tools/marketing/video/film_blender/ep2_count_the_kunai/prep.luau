-- fight 2, in a Play of a COPY of PLACES/_prochaine (LAB/film/NinjaDuel-film.rbxlx, never saved). The round village (v3): no scaling of the ground any more.
-- 1. client, before the duels: keep a dressed body of the player
workspace.DescendantAdded:Connect(function(d)
	if d.Name == "PlayerFighter" and d:IsA("Model") then
		task.delay(1.2, function()
			local n = 0
			for _, x in d:GetDescendants() do
				if x:IsA("WrapLayer") then
					n += 1
				end
			end
			if n >= 2 and not _G.AvatarMaster then
				d.Archivable = true
				for _, x in d:GetDescendants() do
					x.Archivable = true
				end
				_G.AvatarMaster = d:Clone()
			end
		end)
	end
end)
-- 2. device simulator client-1: hd_1080, 544 x 968. import on the server into ReplicatedStorage: NDCM_CLANSD, NDCM_EP2M2, NDCM_Ep2Data5, NDCM_V_m5, NDCM_V_take
-- 3. client: require(NDCM_ClanMeshD).load() (47/47), require(NDCM_Ep2Mesh2).load() (39/39)
-- 4. server: require(NDCM_V_take), then _G.NDTake three times, 2.5 s apart, in "Plaza", "NorthAvenue", "Avenue" (the streets' names of the v3; "MarketLane" and "Courtyard" are gone)
-- 5. client: the rest of this file
local RS, L, P = game:GetService("RunService"), game.Lighting, game.Players.LocalPlayer
local far = Instance.new("Folder")
_G.NDFar = far
for _, k in workspace:GetChildren() do
	if
		(k:IsA("Folder") or k:IsA("Model"))
		and k.Name ~= "NinjaDuelHub"
		and k.Name ~= "HuntStage"
		and k.Name ~= "NinjaDuels"
	then
		k.Parent = nil
	end
end
local hub = workspace.NinjaDuelHub
for _, k in hub:GetChildren() do
	if k.Name ~= "District_Konoha" and k.Name ~= "Ground" then
		k.Parent = far
	end
end
for i, p in hub.District_Konoha.KonohaV2:GetDescendants() do
	if p:IsA("BasePart") then
		local q, r = p.Position, math.max(p.Size.X, p.Size.Z) / 2
		if
			(Vector3.new(q.X, 0, q.Z) - Vector3.new(0, 0, -3345)).Magnitude - r >= 420
			and not (math.abs(q.X) - r < 150 and q.Z > -3345 and q.Z < -2300)
		then
			p.Parent = far
		end
	end
	if i % 800 == 0 then
		task.wait()
	end
end
L.NinjaLookDepth.Enabled, L.NinjaLookRays.Enabled, L.NinjaLookAtmosphere.Density = false, false, 0
L.NinjaLookBloom.Intensity, L.NinjaLookBloom.Threshold = 0.25, 2.6
for _, s in P.PlayerGui:GetChildren() do
	if s:IsA("ScreenGui") then
		s.Enabled = false
	end
end
-- darker than fight 1 (0.10 and 3.3): the sand burnt out
_G.Look = {
	ExposureCompensation = -0.08,
	Brightness = 3.0,
	ClockTime = 16.5,
	GeographicLatitude = -14,
	Ambient = Color3.new(0.525, 0.471, 0.439),
	OutdoorAmbient = Color3.new(0.698, 0.635, 0.596),
	ColorShift_Top = Color3.new(1, 0.776, 0.549),
	ColorShift_Bottom = Color3.new(0.518, 0.518, 0.651),
	EnvironmentDiffuseScale = 0.8,
	EnvironmentSpecularScale = 0.4,
}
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
_G.Hold = function(t)
	_G.Slow = nil
	_G.StageT0 = nil
	_G.StageFreeze = t
end
_G.StageFreeze = 0.4
require(game.ReplicatedStorage.NDCM_V_m5)
-- then _G.Hold(film time) to look, _G.Shoot(from, to, 0.105-0.142) to record: 28 s a take, one shot's start at least inside each (edit_m.py sets its clock on it).
-- a new Play for a new version: the papers use up the mesh budget, one load of the scene per Play.
