-- (19/12 21 h 10, CM, series « YOUR AVATAR CAN DO THIS ») Client command bar,
-- once per Play, before NDCM_SHOTS: the image for filming in one paste.
--   1. F4 (docs/tools/OUTIL_TOURNAGE_F4.md): the HUD off, the graphics set, the
--      panel hidden;
--   2. the damage numbers off: Client/VelmoraHitFeedback draws "-22" in a
--      BillboardGui over each blow; the series shows the blows, not numbers.
-- Then NDCM_SHOTS (client), NDCM_SERIES_TAKE once (server), and each take is
-- `return _G.NDCM_TAKE("sand2", 1)` on the server.
local P = game.Players.LocalPlayer
local panel = P:WaitForChild("PlayerGui"):WaitForChild("ClipAssistPanel", 10)
assert(panel, "F4 panel (ClipAssistPanel) not in this place")
local r = panel:WaitForChild("Report")
r:Invoke("preset", false)
r:Invoke("prepare")
r:Invoke("show", false)

if _G.NDDmgConn then _G.NDDmgConn:Disconnect() end
local function damageNumber(d)
	if not d:IsA("BillboardGui") then return end
	task.defer(function()
		local label = d:FindFirstChildOfClass("TextLabel")
		if label and string.match(label.Text, "^%-%d+$") then d.Enabled = false end
	end)
end
_G.NDDmgConn = workspace.DescendantAdded:Connect(damageNumber)
return "F4 ready, damage numbers off"
