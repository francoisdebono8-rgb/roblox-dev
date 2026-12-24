-- The same on the client (LocalScript in StarterPlayerScripts, FILM copy only): ReplicatedStorage.NDCMHookC.
-- It drives the walk of the game itself (Client/HubMove): the run latched, the jump pressed.
local C = game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("NinjaDuelClient")
local hook = game.ReplicatedStorage:WaitForChild("NDCMHookC")
hook.OnInvoke = function(op, a)
	return pcall(function()
		local M = require(C:FindFirstChild("HubFightClient", true)).current.move
		if op == "run" then M.runLatch = a == true return M.runLatch
		elseif op == "jump" then
			local hum = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			M.released = true
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping or M.climb or M.side or M.stand then return M:jump() end
			M:jump() hum.Jump = true return "ground"
		end
		return "unknown"
	end)
end
