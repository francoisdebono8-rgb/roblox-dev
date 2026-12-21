-- CM 21/12 22 h, « He wants ALL my money. »: the avatar against the village's
-- own bandit (an original character), a street fight with a small story; it
-- leads to the thief clip of the same night. Server command bar, in Play,
-- after NDCM_TOLL_LENS on the client. NOT YET PLAYED IN STUDIO (the Mac was
-- offline): the exchange 1.6-3.1 keeps the beats seen to land in MINATO_712;
-- the bandit's rush, the last heavy and the look are to check first.
--   0-1.3 he charges; 1.4 « The toll is everything you own. »; 2.6 « No. »;
--   3.2 three blows land, three come back; 4.9 his big swing, the avatar
--   sidesteps; 5.6 the avatar's heavy: K.O.; 7.6 « Toll's closed. »
local HS = game:GetService("HttpService")
local function bodies()
	local nd = workspace:FindFirstChild("NinjaDuels")
	local a, b, am
	if nd then
		for _, d in nd:GetDescendants() do
			if d:IsA("Model") and d.Name == "PlayerFighter" then am = d a = d:FindFirstChild("HumanoidRootPart") end
			if d:IsA("Model") and d.Name == "AIFighter" then
				b = d:FindFirstChild("HumanoidRootPart")
				if not d:GetAttribute("NinjaRogueLook") then d:SetAttribute("NinjaRogueLook", true) end
			end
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

_G.NDTollSpec = function(n)
	local X = 2.2 -- where the exchange starts
	return {
		street = "Legion", intro = false, gap = 20, take = 800 + (n or 1),
		avatar = { kit = "Lion" }, foe = { kit = "Flashstep" },
		koAt = X + 3.3, koHold = 4.5,
		beats = {
			{ t = 0.1, who = "foe", act = "run", toward = "foe", hold = 0.8 },
			{ t = 1.3, who = "foe", act = "say", line = "The toll is everything you own.", hold = 1.3 },
			{ t = 2.5, who = "avatar", act = "say", line = "No.", hold = 0.7 },
			{ t = X + 1.0, who = "avatar", act = "light" },
			{ t = X + 1.25, who = "avatar", act = "light" },
			{ t = X + 1.5, who = "avatar", act = "light" },
			{ t = X + 1.9, who = "foe", act = "light" },
			{ t = X + 2.15, who = "foe", act = "light" },
			{ t = X + 2.4, who = "foe", act = "light" },
			{ t = X + 2.95, who = "foe", act = "heavy" },
			{ t = X + 3.0, who = "avatar", act = "dash", toward = "left" },
			{ t = X + 3.5, who = "avatar", act = "run", toward = "foe", hold = 0.3 },
			{ t = X + 3.8, who = "avatar", act = "heavy" },
			{ t = X + 5.6, who = "avatar", act = "say", line = "Toll's closed.", hold = 2.5 },
		},
	}
end
-- the take (blocks ~11 s): _G.NDTake(_G.NDTollSpec(1), 10.5); _G.NDCopyResult()
return "toll take ready"
