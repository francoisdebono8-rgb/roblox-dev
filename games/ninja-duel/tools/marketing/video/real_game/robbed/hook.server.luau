-- Put by the CM in the FILM copy only (ServerScriptService, Edit mode, before Play; never in the game):
-- a Script shares the game's module cache, the command bar does not. BindableFunction ServerStorage.NDCMHook.
local S = game.ServerScriptService:WaitForChild("NinjaDuelServer")
local hook = game.ServerStorage:WaitForChild("NDCMHook")
local function P() return game.Players:GetPlayers()[1] end
hook.OnInvoke = function(op, a, b, ...)
	local rest = { ... }
	local ok, r = pcall(function()
		if op == "call" then return require(S[a])[b](table.unpack(rest))
		elseif op == "set" then require(S[a])[b] = rest[1] return true
		elseif op == "intro" then -- past the forest and the creation card
			local F = require(S.Forest)
			F.state[P()] = { stage = "create", at = os.clock() }
			F.dress(P())
			return F.create(P(), a or {})
		elseif op == "starter" then return require(S.Progression).chooseStarter(P(), a)
		elseif op == "ryo" then return require(S.Progression).run(P(), "earnRyo", { amount = a })
		elseif op == "hide" then -- the thief's hideout: a street's key
			local T, M = require(S.Thieves), require(game.ReplicatedStorage.NinjaDuel.HubMap)
			T.hideout = function() for _, st in M.Streets do if st.key == a then return st end end end
			return true
		elseif op == "kit" then require(S.Thugs).KITS = { a } return true
		elseif op == "name" then require(S.Thugs).nameFor = function() return a end return true
		elseif op == "snatch" then return require(S.Thieves).snatch(P()) -- the game's own theft, now
		elseif op == "hunt" then
			local h = require(S.Thieves).hunts[P()]
			return h and { key = h.key, ryo = h.ryo, fighting = h.fighting, name = h.name } or "none"
		elseif op == "retry" then require(S.Thieves).hunts[P()].retry = os.clock() + a return true
		elseif op == "wanted" then return require(S.Thieves).wanted(P(), a) ~= nil
		end
		return "unknown"
	end)
	return ok, r
end
