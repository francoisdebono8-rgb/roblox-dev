-- Client: the creases check (26/12, François : « rendre la 3D plus fiable aux pliures, on
-- n'utilise plus qu'une seule méthode »). Paints the parts a garment must hide in pure
-- magenta (255,0,255), keeps the head, hands and feet in skin, and points a scripted camera
-- at the human from one of 4 sides. tools/tenues/pliures.py then counts the magenta
-- pixels in the capture: every one is skin seen through the outfit, at a crease or a gap.
-- Run with tools/studio/probes/poses.luau (server) holding a combat pose.
-- SIDE and COVER are replaced per call.
local SIDE = "left" -- front | back | left | right | top3q
-- (26/12, seen in ND-A93) paint the WHOLE body but the head: on an avatar body whose parts are
-- skinned meshes, a part's colour is not drawn where the part stands (François's avatar: his
-- forearm is drawn in his upper arm's colour). The verdict compares a pose with the rest pose
-- seen from the same side: what is bare by design (a short sleeve, the shins) is bare in both.
local COVER = "*"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local cam = workspace.CurrentCamera
local MAG = Color3.fromRGB(255, 0, 255)

local function human(): Model?
	local lp = Players.LocalPlayer
	return lp and lp.Character
end
local ch = human()
if not ch then return "no character" end

-- hide the HUD so it does not cover the body
for _, g in Players.LocalPlayer.PlayerGui:GetChildren() do
	if g:IsA("ScreenGui") and g.Name ~= "PliuresTag" then g.Enabled = false end
end

local cover = {}
for name in string.gmatch(COVER, "[^,]+") do
	cover[name] = true
end
local painted = 0
for _, p in ch:GetChildren() do
	if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
		local base = p.Name:gsub("^Left", ""):gsub("^Right", "")
		if (COVER == "*" and p.Name ~= "Head") or cover[base] or cover[p.Name] then
			p.Color = MAG
			p.Material = Enum.Material.SmoothPlastic -- (Neon glowed over the cloth's edges)
			painted += 1
		end
	end
end
-- a neon glow would bleed magenta over the garment's edges: no bloom, no post effects
for _, e in game:GetService("Lighting"):GetDescendants() do
	if e:IsA("PostEffect") then e.Enabled = false end
end
for _, e in cam:GetChildren() do
	if e:IsA("PostEffect") then e.Enabled = false end
end
-- the body's own BodyColors would paint it back
local bc = ch:FindFirstChildOfClass("BodyColors")
if bc then bc:Destroy() end

if _G.PliuresCam then _G.PliuresCam:Disconnect() end
local dirs = {
	front = Vector3.new(0, 0.15, -1), back = Vector3.new(0, 0.15, 1),
	left = Vector3.new(-1, 0.15, 0), right = Vector3.new(1, 0.15, 0), top3q = Vector3.new(0.7, 0.6, -0.7),
}
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 30
_G.PliuresCam = RunService.RenderStepped:Connect(function()
	local root = ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local d = dirs[SIDE] or dirs.front
	local look = root.CFrame:VectorToWorldSpace(d).Unit
	local at = root.Position + Vector3.new(0, 0.2, 0)
	cam.CFrame = CFrame.lookAt(at + look * 8, at)
end)
return "painted " .. painted .. " parts, side " .. SIDE
