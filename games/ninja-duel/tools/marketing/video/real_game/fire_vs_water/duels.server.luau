-- The CM's duels (server), 25/12. require(...)() in Play, then _G.Setup(), _G.Take(_G.Spec(...), secs).
return function()
local HS = game:GetService("HttpService")
local S, H = game.ServerScriptService.NinjaDuelServer, game.ServerStorage.NDCMHook
local P = game.Players:GetPlayers()[1]
local OUTFIT = { set = "SetSeriesHero", headband = "HeadbandBlue" }
function _G.Bodies()
	local a, b local nd = workspace:FindFirstChild("NinjaDuels") if not nd then return end
	for _, d in nd:GetDescendants() do if d:IsA("Model") then if d.Name == "PlayerFighter" then a = d elseif d.Name == "AIFighter" then b = d end end end
	return a, b
end
local function ask(args) workspace:SetAttribute("NDDevResult", "ready") workspace:SetAttribute("NDDev", HS:JSONEncode({ args = args }))
	local t = os.clock() while os.clock() - t < 6 do local r = workspace:GetAttribute("NDDevResult") if r and r ~= "ready" and r ~= "" then return r end task.wait(.03) end end
function _G.Spec(shot, a, f, beats, tail, ko, o) local s = { shot = shot, street = "Lake", intro = false, flash = false, lead = 1.8, avatar = { kit = "Lion", at = a }, foe = { kit = "Copycat", at = f }, koAtEnd = ko == true, tail = tail or 3, koHold = 5, beats = beats } for k, v in o or {} do s[k] = v end return s end
function _G.Result()
	local raw = ask({ "sceneFilmResult" }) if not raw then return "no answer" end
	local ok, d = pcall(HS.JSONDecode, HS, raw) if not ok then return raw end
	local s = {} for _, b in d.beats or {} do if not b.ok then table.insert(s, "FAIL " .. b.act .. "@" .. b.t .. ":" .. tostring(b.why)) end end
	local ev = d.events or {} table.sort(ev, function(x, y) return x.since < y.since end)
	for _, e in ev do if not string.find(e.event, "Body") then table.insert(s, string.format("%.2f %s %s", e.since, e.who, e.event)) end end
	if #(d.stalls or {}) > 0 then table.insert(s, "STALLS " .. #d.stalls) end
	return table.concat(s, " | ")
end
function _G.Take(spec, secs)
	local w = os.clock() while os.clock() - w < 9 do if not _G.Bodies() then break end task.wait(.1) end task.wait(2)
	local Outfit = require(S.Outfit) require(S.Garment).preload()
	local want = table.concat(Outfit.items(OUTFIT), ",")
	local started = ask({ "sceneFilm", spec }) if not started then return "no answer" end
	if not string.find(started, "startedAt") then return started end
	local d = HS:JSONDecode(started) local T0 = d.startedAt + (d.startsIn or 0.6)
	local shot, n, seen, lost = false, 0, false, nil
	while workspace:GetServerTimeNow() - T0 < secs do
		local t = workspace:GetServerTimeNow() - T0 local a, b = _G.Bodies()
		if a then seen = true elseif seen and not lost then lost = t end
		if a and t > -1.2 and t < secs - .5 then local o = a:FindFirstChild("NinjaOutfit")
			if not (o and o:GetAttribute("NinjaOutfit") == want) then n += 1
				local h = Outfit.wear(a, OUTFIT) if h then for _, p in h:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "NinjaFighters" end end end
				local r = a:FindFirstChild("HumanoidRootPart") if r then pcall(function() r:SetNetworkOwner(nil) end) end end end
		if b and b:GetAttribute("NinjaRogueLook") ~= true then b:SetAttribute("NinjaRogueLook", true) end
		if not shot and t > -.5 then shot = true workspace:SetAttribute("NDShotAt", T0) workspace:SetAttribute("NDShot", spec.shot .. "#" .. tostring(os.clock())) end
		task.wait()
	end
	return string.format("%s wear x%d%s :: %s", spec.shot, n, lost and string.format(" LOST at %.2f", lost) or "", tostring(_G.Result()))
end
function _G.Setup()
	local out = {} local function L(n, ok, r) table.insert(out, n .. " " .. tostring(ok) .. " " .. tostring(type(r) == "table" and "table" or r)) end
	L("intro", H:Invoke("intro", {})) task.wait(2) L("starter", H:Invoke("starter", "Lion")) H:Invoke("set", "Thugs", "live", {})
	require(S.Garment).preload() require(S.Outfit).wear(P.Character, OUTFIT) return table.concat(out, " | ")
end
_G.FIGHT = { { t = 0.05, who = "foe", act = "heavy" }, { t = 0.44, who = "avatar", act = "substitute" },
	{ t = 1.0, who = "avatar", act = "light" }, { t = 1.4, who = "avatar", act = "light" }, { t = 1.8, who = "avatar", act = "light" }, { t = 2.25, who = "avatar", act = "heavy", toward = "foe" },
	{ t = 2.8, who = "avatar", act = "run", toward = "foe", hold = .22 }, { t = 3.30, who = "avatar", act = "FireBloom", hold = .8 } }
_G.DODGE = { { t = 0.02, who = "foe", act = "WaterDragon" }, { t = 0.62, who = "avatar", act = "leap" }, { t = 0.95, who = "avatar", act = "FireBloom", hold = .22 } }
_G.CLASH = { { t = 0.02, who = "foe", act = "WaterDragon" }, { t = .13, who = "avatar", act = "FireBloom", hold = .46 } }
function _G.fight(shot) return _G.Take(_G.Spec(shot or "fight", { 3, 0, 0 }, { -3, 0, 0 }, _G.FIGHT, 3, true), 7.6) end
function _G.dodge(shot) return _G.Take(_G.Spec(shot or "dodge", { 7, 0, 0 }, { -7, 0, 0 }, _G.DODGE, 1.6), 2.8) end
function _G.clash(shot, g) return _G.Take(_G.Spec(shot, { g or 7, 0, 0 }, { -(g or 7), 0, 0 }, _G.CLASH, 1.8), 2.2) end
return "server rig"
end
