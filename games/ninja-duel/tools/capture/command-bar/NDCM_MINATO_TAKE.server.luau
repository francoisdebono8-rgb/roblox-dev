-- CM 21/12 00 h 55, « Can my Roblox avatar beat MINATO? » (take MINATO_712):
-- the take for the server command bar of the work place in Play (DevSceneFilm
-- through NDDev), after NDCM_MINATO_LENS on the client. François: « que cela
-- fasse scène de film et que chaque élément soit cohérent : si Minato fonce
-- dessus c'est parce qu'il ne le voit pas, les plans doivent être adaptés »;
-- « plusieurs coups, vivant, mieux réalisé »; « mon perso éloigné de Minato
-- au moment du feu »; « des changements de POV ».
-- The scene is deterministic: the same spec gives the same events to the
-- hundredth (takes 708 to 712). Restart Play before each take.
--   Minato sprints (gap 20), Lightning Strike behind the avatar (0.91);
--   the avatar's three blows land (1.61-2.20), Minato's three answer (2.51-3.10);
--   the avatar charges with a heavy, Minato refilled vanishes under it and
--   strikes from behind (3.86); he backflips away (4.61, dash cooldown ~0.8 s);
--   the wire (5.66) misses as he dashes left, lands 34 studs on, stretched
--   (Tripwire 6.23); he circles to his right toward the wire's axis, « Too
--   slow. », runs: bound 15 studs from the avatar (TripwireBind 7.80); the
--   Katon (8.16) runs the wire from the stake, 17 studs, K.O. 8.83.
-- CM 21/12, « Can my Roblox avatar beat MINATO? »: the take, run in ONE command
-- (threads spawned by a command die when it returns): start the written scene,
-- keep the avatar in his series outfit, log where the bodies are every 0.1 s.
local HS = game:GetService("HttpService")
local function bodies()
	local nd = workspace:FindFirstChild("NinjaDuels")
	local a, b, am
	if nd then
		for _, d in nd:GetDescendants() do
			if d:IsA("Model") and d.Name == "PlayerFighter" then am = d a = d:FindFirstChild("HumanoidRootPart") end
			if d:IsA("Model") and d.Name == "AIFighter" then b = d:FindFirstChild("HumanoidRootPart") end
		end
	end
	return a, b, am
end
_G.NDTake = function(spec, secs, outfit)
	workspace:SetAttribute("NDDevResult", "ready")
	workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilm", spec } }))
	outfit = outfit or { set = "SetSeriesHero", headband = "HeadbandBlue" }
	local Outfit = require(game.ServerScriptService.NinjaDuelServer.Outfit)
	local want = table.concat(Outfit.items(outfit), ",")
	local started, log, worn = nil, {}, {}
	local t1 = os.clock()
	while os.clock() - t1 < 6 and not started do
		local r = workspace:GetAttribute("NDDevResult")
		if r and r ~= "ready" and r ~= "" then
			local ok, d = pcall(HS.JSONDecode, HS, r)
			if ok and d.startedAt then workspace:SetAttribute("NDThumbT0", d.startedAt + (d.startsIn or 0.6)) end
			started = r
		end
		task.wait(0.03)
	end
	if not started then return "no answer" end
	local T0 = workspace:GetAttribute("NDThumbT0")
	local nextLog = -1
	while workspace:GetServerTimeNow() - T0 < (secs or 10) do
		local t = workspace:GetServerTimeNow() - T0
		local a, b, am = bodies()
		if am and t < 4 then
			local w = am:FindFirstChild("NinjaOutfit")
			if not (w and w:GetAttribute("NinjaOutfit") == want) then
				local holder = Outfit.wear(am, outfit)
				table.insert(worn, math.floor(t * 100) / 100)
				if holder then for _, p in holder:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "NinjaFighters" end end end
				if a then pcall(function() a:SetNetworkOwner(nil) end) end
			end
		end
		if a and b and t >= nextLog then
			nextLog = t + 0.1
			table.insert(log, string.format("%.1f A(%.1f,%.1f) B(%.1f,%.1f) d=%.1f", t, a.Position.X, a.Position.Z, b.Position.X, b.Position.Z, (a.Position - b.Position).Magnitude))
		end
		task.wait()
	end
	_G.NDPos = log
	_G.NDOutfitLog = worn
	return started
end
_G.NDCopyResult = function()
	workspace:SetAttribute("NDDevResult", "ready")
	workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilmResult" } }))
	local t = os.clock()
	local raw
	while os.clock() - t < 4 do
		local r = workspace:GetAttribute("NDDevResult")
		if r and r ~= "ready" and r ~= "" then raw = r break end
		task.wait(0.05)
	end
	if not raw then return "no answer" end
	_G.NDLastRaw = raw
	local d = HS:JSONDecode(raw)
	local bad = {}
	for _, b in d.beats do if not b.ok then table.insert(bad, b.act .. "@" .. b.t .. ":" .. tostring(b.why)) end end
	local ev = {}
	for _, e in d.events do table.insert(ev, e) end
	table.sort(ev, function(a, b) return a.since < b.since end)
	local s = {}
	for _, e in ev do if not string.find(e.event, "Body") then table.insert(s, string.format("%.2f %s %s", e.since, e.who, e.event)) end end
	return HS:JSONEncode({ ko = d.ko and d.ko.since, failed = bad, outfit = _G.NDOutfitLog, stalls = d.stalls, events = table.concat(s, " | ") })
end

_G.NDMinatoSpec = function(n)
	local S = 0.6
	return {
		street = "Legion", intro = false, gap = 20, take = 700 + (n or 12),
		avatar = { kit = "Lion", nodes = { "LearnWireTrap" } }, foe = { kit = "Flashstep" },
		koAt = 7.9 + S, koHold = 4.5,
		beats = {
			{ t = 0.3, who = "foe", act = "run", toward = "foe", hold = 0.7 },
			{ t = 0.3 + S, who = "foe", act = "LightningStrike" },
			{ t = 1.0 + S, who = "avatar", act = "light" },
			{ t = 1.25 + S, who = "avatar", act = "light" },
			{ t = 1.5 + S, who = "avatar", act = "light" },
			{ t = 1.9 + S, who = "foe", act = "light" },
			{ t = 2.15 + S, who = "foe", act = "light" },
			{ t = 2.4 + S, who = "foe", act = "light" },
			{ t = 3.0 + S, who = "avatar", act = "run", toward = "foe", hold = 0.35 },
			{ t = 3.15 + S, who = "foe", act = "refill" },
			{ t = 3.2 + S, who = "avatar", act = "heavy" },
			{ t = 3.25 + S, who = "foe", act = "LightningStrike" },
			{ t = 4.0 + S, who = "foe", act = "dash", toward = "away" },
			{ t = 4.1 + S, who = "foe", act = "refill" },
			{ t = 5.05 + S, who = "avatar", act = "WireTrap" },
			{ t = 5.13 + S, who = "foe", act = "dash", toward = "left" },
			{ t = 5.75 + S, who = "avatar", act = "walk", toward = "left", hold = 0.2 },
			{ t = 5.75 + S, who = "foe", act = "walk", toward = "right", hold = 0.8 },
			{ t = 5.85 + S, who = "foe", act = "say", line = "Too slow.", hold = 1.0 },
			{ t = 6.75 + S, who = "foe", act = "run", toward = "foe", hold = 1.5 },
			{ t = 7.55 + S, who = "avatar", act = "PhoenixFlower" },
			{ t = 9.2 + S, who = "avatar", act = "say", line = "Watch your step.", hold = 3 },
		},
	}
end
-- the take (blocks ~13 s): _G.NDTake(_G.NDMinatoSpec(12), 12.5); _G.NDCopyResult()
return "minato take ready"
