-- The CM's shots (server): ServerStorage/ReplicatedStorage.NDCMRigS in the FILM copy, require(...)() in Play, after hook.server.luau.
--   _G.Setup()                          into the village, the foe's statue made, the avatar dressed
--   _G.Go(shot, at, look, wait, lead)   a shot of the village; _G.Fall(from) = the robbed player's fall
--   _G.Take(_G.Spec(shot, avatarAt, foeAt, beats, tail, ko), secs)   a duel on the lake through sceneFilm
-- « WATCH THE ROOF. » (24/12):
--   Go("perch", V(20,4,-2674), V(0,0,-1), 2.2, 1.3) + Fall(V(23.6,3,-2714)) at 3.26 s; Go("hit", V(20,4,-2691.5), V(0,0,-1), 3.4, 1.2)
--   Go("wall", V(4,4,-2712), V(1,0,0), 1.7); Go("edge", V(6,4,-2712), V(1,0,0), 2.2); Go("roofs", V(-146,58,-2806), V(-1,0,0), 4); Go("water", V(-70,5,-2665), V(-1,0,0), 2.8)
--   rush   {9} {-9}      foe WaterDragon .02 · avatar leap .64, FireBloom .95 hold .25     (the dragon aims at .59: he leaps after, it passes under him)
--   juggle {4} {-4}      foe heavy .05 · avatar substitute .44 (just after the hit), light 1.05 1.37, heavy 1.75
--   juggle {3} {-3}      foe light .05 · avatar light .75 1.07, heavy toward foe 1.45       (the launcher)
--   clash  {8.5} {-8.5}  foe WaterDragon .02 · avatar FireBloom .13 hold .46                (they meet in the middle: STEAM)
--   fire   {8} {-8}      avatar FireBloom .05 hold .9, ko                                   (film it first: a fresh Play runs smooth)
return function()
local HS, V = game:GetService("HttpService"), Vector3.new
local S, H = game.ServerScriptService.NinjaDuelServer, game.ServerStorage.NDCMHook
local P = game.Players:GetPlayers()[1]
local OUTFIT = { set = "SetSeriesHero", headband = "HeadbandBlue" }
function _G.Wear() require(S.Garment).preload() return require(S.Outfit).wear(P.Character, OUTFIT) end
function _G.Under()
	local kits, n = { Legion = 1, Leaf = 1, Lion = 1, GentleFist = 1, Copycat = 1, Sand = 1, Mirage = 1, Flashstep = 1 }, 0
	for _, d in workspace:GetDescendants() do if d:IsA("Model") and (kits[d.Name] or d.Name:sub(1, 5) == "Thug_") and d:FindFirstChild("HumanoidRootPart") and d:GetPivot().Position.Y > -100 then n += 1 d:PivotTo(d:GetPivot() - V(0, 300, 0)) end end
	return n
end
function _G.Go(shot, at, look, wait, lead)
	P.Character:PivotTo(CFrame.lookAt(at, at + look)) task.wait(0.8)
	workspace:SetAttribute("NDShotAt", workspace:GetServerTimeNow() + (lead or 0.6)) workspace:SetAttribute("NDShot", shot .. "#" .. tostring(os.clock()))
	task.wait((lead or 0.6) + wait)
end
function _G.Fall(from) local c = P.Character c:SetAttribute("NinjaRobbedFrom", from) c:SetAttribute("NinjaAct", "Robbed") c:SetAttribute("NinjaActSeq", (c:GetAttribute("NinjaActSeq") or 0) + 1) end
function _G.Bodies()
	local a, b local nd = workspace:FindFirstChild("NinjaDuels") if not nd then return end
	for _, d in nd:GetDescendants() do if d:IsA("Model") then if d.Name == "PlayerFighter" then a = d elseif d.Name == "AIFighter" then b = d end end end
	return a, b
end
local function ask(args) workspace:SetAttribute("NDDevResult", "ready") workspace:SetAttribute("NDDev", HS:JSONEncode({ args = args }))
	local t = os.clock() while os.clock() - t < 6 do local r = workspace:GetAttribute("NDDevResult") if r and r ~= "ready" and r ~= "" then return r end task.wait(.03) end end
function _G.Spec(shot, a, f, beats, tail, ko) return { shot = shot, street = "Lake", intro = false, flash = false, lead = 1.8, avatar = { kit = "Lion", at = a }, foe = { kit = "Copycat", at = f }, koAtEnd = ko == true, tail = tail or 3, koHold = 5, beats = beats } end
-- one duel at a time: the next waits for the last one's bodies to be gone, then 2 s (started too soon, the server took the new bodies away with the old ones:
-- the avatar undressed, the game's own camera). LOST = the body gone before the end. The first pictures (before t = -.5) show him being dressed: never used.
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
function _G.Result()
	local raw = ask({ "sceneFilmResult" }) if not raw then return "no answer" end
	local ok, d = pcall(HS.JSONDecode, HS, raw) if not ok then return raw end
	local s = {} for _, b in d.beats or {} do if not b.ok then table.insert(s, "FAIL " .. b.act .. "@" .. b.t .. ":" .. tostring(b.why)) end end
	local ev = d.events or {} table.sort(ev, function(x, y) return x.since < y.since end)
	for _, e in ev do if not string.find(e.event, "Body") then table.insert(s, string.format("%.2f %s %s", e.since, e.who, e.event)) end end
	return table.concat(s, " | ")
end
function _G.Setup()
	local out = {} local function L(n, ok, r) table.insert(out, n .. " " .. tostring(ok) .. " " .. tostring(type(r) == "table" and "table" or r)) end
	L("intro", H:Invoke("intro", {})) task.wait(2) L("starter", H:Invoke("starter", "Lion")) H:Invoke("set", "Thugs", "live", {})
	H:Invoke("hide", "Lake") L("wanted", H:Invoke("wanted", { name = "SLY TANUKI", kit = "Lion", ryo = 250, from = V(20, 3, -2716) })) H:Invoke("retry", 100000)
	_G.Wear() _G.Under() return table.concat(out, " | ")
end
return "server rig"
end
