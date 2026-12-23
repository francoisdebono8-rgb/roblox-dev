-- after ep1b's prep.luau, same Play, client side (v2, 23/12): the two trees behind the log go, the plates of the avatar and his clones rise off the eyes
-- (pack_c.py now has the right height: a pack made after this no longer needs the plates' part), one load of the scene per Play (the papers use up the mesh budget).
local v2 = workspace.NinjaDuelHub.District_Konoha.KonohaV2
for _, p in v2:GetDescendants() do
	if p:IsA("BasePart") and string.sub(p.Name, 1, 7) == "T_arbre" and (Vector3.new(p.Position.X, 0, p.Position.Z) - Vector3.new(90.2, 0, -3305.6)).Magnitude < 14 then
		p.Parent = _G.NDFar
	end
end
_G.Hold = function(t) _G.Slow = nil _G.StageT0 = nil _G.StageFreeze = t end
-- then _G.FightData = "NDCM_Ep1cData2", require(NDCM_V_k3), _G.Shoot(from, to, 0.16-0.2). A take stops at 30 s: five seconds of film at most at 0.2.
-- A Studio left behind the others gives almost no picture to the recorder: open a new one, it comes to the front.
