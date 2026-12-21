local HS = game:GetService("HttpService")
local function bodies()
	local nd = workspace:FindFirstChild("NinjaDuels")
	local a, b, am
	if nd then
		for _, d in nd:GetDescendants() do
			if d:IsA("Model") and d.Name == "PlayerFighter" then am = d a = d:FindFirstChild("HumanoidRootPart") end
			if d:IsA("Model") and d.Name == "AIFighter" then
				b = d:FindFirstChild("HumanoidRootPart")
				
			end
		end
	end
	return a, b, am
end
_G.NDTake = function(spec, secs, outfit)
	require(game.ServerScriptService.NinjaDuelServer.Garment).preload()
	workspace:SetAttribute("NDDevResult", "ready")
	workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilm", spec } }))
	outfit = outfit or { set = "SetSeriesHero", headband = "HeadbandBlue" }
	local Outfit = require(game.ServerScriptService.NinjaDuelServer.Outfit)
	-- a command has its own module cache: the layered garments must be loaded here too
	require(game.ServerScriptService.NinjaDuelServer.Garment).preload()
	local want = table.concat(Outfit.items(outfit), ",")
	local started, log = nil, {}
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
	if not string.find(started, "startedAt") then return started end
	local T0 = workspace:GetAttribute("NDThumbT0")
	local nextLog = -1
	while workspace:GetServerTimeNow() - T0 < (secs or 10) do
		local t = workspace:GetServerTimeNow() - T0
		local a, b, am = bodies()
		if am and t < 4 then
			local w = am:FindFirstChild("NinjaOutfit")
			if not (w and w:GetAttribute("NinjaOutfit") == want) then
				local holder = Outfit.wear(am, outfit)
				if holder then for _, p in holder:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "NinjaFighters" end end end
				if a then pcall(function() a:SetNetworkOwner(nil) end) end
			end
		end
		if a and b and t >= nextLog then
			nextLog = t + 0.3
			table.insert(log, string.format("%.1f A(%.1f,%.1f) B(%.1f,%.1f) d=%.1f", t, a.Position.X, a.Position.Z, b.Position.X, b.Position.Z, (a.Position - b.Position).Magnitude))
		end
		task.wait()
	end
	_G.NDPos = log
	return started
end
_G.NDCopyResult = function()
	workspace:SetAttribute("NDDevResult", "ready")
	workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilmResult" } }))
	local t, raw = os.clock(), nil
	while os.clock() - t < 4 do
		local r = workspace:GetAttribute("NDDevResult")
		if r and r ~= "ready" and r ~= "" then raw = r break end
		task.wait(0.05)
	end
	if not raw then return "no answer" end
	_G.NDLastRaw = raw
	local d = HS:JSONDecode(raw)
	local bad, ev, s = {}, {}, {}
	for _, b in d.beats do if not b.ok then table.insert(bad, b.act .. "@" .. b.t .. ":" .. tostring(b.why)) end end
	for _, e in d.events do table.insert(ev, e) end
	table.sort(ev, function(a, b) return a.since < b.since end)
	for _, e in ev do if not string.find(e.event, "Body") then table.insert(s, string.format("%.2f %s %s", e.since, e.who, e.event)) end end
	return HS:JSONEncode({ ko = d.ko and d.ko.since, failed = bad, events = table.concat(s, " | ") })
end
return true