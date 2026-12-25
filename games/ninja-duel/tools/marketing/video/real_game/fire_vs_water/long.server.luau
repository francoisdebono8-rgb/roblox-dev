-- « FIRE VS WATER. » v3 (server), 25/12: the duel in long takes, from the names to the K.O., so that the scenes follow each other for real.
-- After duels.server.luau (its _G.Spec, _G.Bodies, _G.FIGHT): require(...)() in Play, then _G.A(), _G.Bt(), _G.Ct(), each inside its own video_capture.
-- Shot at 6 to 16 pictures a second (other Studios in Play on the Mac): only the still pictures of A (names, line) are in v3. B and C are ready to be shot again.
return function()
local HS, CS = game:GetService("HttpService"), game:GetService("CollectionService")
local S = game.ServerScriptService.NinjaDuelServer
local OUTFIT = { set = "SetSeriesHero", headband = "HeadbandBlue" }
local function ask(args) workspace:SetAttribute("NDDevResult", "ready") workspace:SetAttribute("NDDev", HS:JSONEncode({ args = args }))
	local t = os.clock() while os.clock() - t < 6 do local r = workspace:GetAttribute("NDDevResult") if r and r ~= "ready" and r ~= "" then return r end task.wait(.03) end end
-- says = { {t, "foe" | "avatar", line or false}, ... }, t before 0 too (the duel's own `say` starts at 0)
function _G.Long(spec, secs, says)
	local w = os.clock() while os.clock() - w < 9 do if not _G.Bodies() then break end task.wait(.1) end task.wait(2)
	local Outfit = require(S.Outfit) require(S.Garment).preload()
	local want = table.concat(Outfit.items(OUTFIT), ",")
	local started = ask({ "sceneFilm", spec }) if not started then return "no answer" end
	if not string.find(started, "startedAt") then return started end
	local d = HS:JSONDecode(started) local T0 = d.startedAt + (d.startsIn or 0.6)
	local n, shot, trace, last, said = 0, false, {}, -99, {}
	while workspace:GetServerTimeNow() - T0 < secs do
		local t = workspace:GetServerTimeNow() - T0 local a, b = _G.Bodies()
		if a and t < secs - .5 then local o = a:FindFirstChild("NinjaOutfit")
			if not (o and o:GetAttribute("NinjaOutfit") == want) then n += 1
				local h = Outfit.wear(a, OUTFIT) if h then for _, p in h:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "NinjaFighters" end end end
				local r = a:FindFirstChild("HumanoidRootPart") if r then pcall(function() r:SetNetworkOwner(nil) end) end end end
		if b and b:GetAttribute("NinjaRogueLook") ~= true then b:SetAttribute("NinjaRogueLook", true) end
		if not shot and a and b then shot = true workspace:SetAttribute("NDShotAt", T0) workspace:SetAttribute("NDShot", spec.shot .. "#" .. tostring(os.clock())) end
		for i, e in says or {} do local m = if e[2] == "foe" then b else a if not said[i] and m and t >= e[1] then said[i] = true
			if e[3] then CS:AddTag(m, "NinjaSay") m:SetAttribute("NinjaSay", e[3]) m:SetAttribute("NinjaSayAt", 900 + i) else m:SetAttribute("NinjaSay", nil) end end end
		local ra, rb = a and a:FindFirstChild("HumanoidRootPart"), b and b:FindFirstChild("HumanoidRootPart")
		if ra and rb and t - last >= .2 then last = t local p, q = ra.Position, rb.Position
			table.insert(trace, string.format("%.1f:%.0f,%.0f,%.0f/%.0f,%.0f,%.0f", t, p.X, p.Y, p.Z, q.X, q.Y, q.Z)) end
		task.wait()
	end
	_G.Trace = trace
	return string.format("%s starts in %.2f, dressed x%d :: %s", spec.shot, d.startsIn or -1, n, tostring(_G.Result()))
end
-- « look », every beat in one go, showed that a duel cannot hold them all: the foe's kit copies the first fireball (his second dragon would be a fireball too),
-- and the steam of the clash hides the bodies for 5 s. So three takes, joined in the steam and in the fire:
local function off(l, o, keep) local r = {} for _, b in l do if not keep or b.t <= keep then local c = table.clone(b) c.t += o table.insert(r, c) end end return r end
local function by(l) table.sort(l, function(x, y) return x.t < y.t end) return l end
-- A: the names, BEGIN!, his line, his dragon, the fire that falls on him
function _G.A() return _G.Long(_G.Spec("A", { 7, 0, 0 }, { -7, 0, 0 }, { { t = .02, who = "foe", act = "WaterDragon" }, { t = .62, who = "avatar", act = "leap" }, { t = .95, who = "avatar", act = "FireBloom", hold = .22 } }, 1.6, false, { intro = true, lead = 1.35 }), 2.9,
	{ { -1.25, "foe", "SHOW ME YOUR JUTSU." }, { -.02, "foe", false } }) end
-- B: fire against water
function _G.Bt() return _G.Long(_G.Spec("B", { 7, 0, 0 }, { -7, 0, 0 }, { { t = .02, who = "foe", act = "WaterDragon" }, { t = .13, who = "avatar", act = "FireBloom", hold = .46 }, { t = 2.4, who = "foe", act = "run", toward = "foe", hold = .4 } }, 1.2, false), 3.6, {}) end
-- C: he charges, the log, the blows, thrown; he jumps back; the last ball, K.O.
_G.CC = off(_G.FIGHT, .60, 2.5)
for _, b in { { t = .02, who = "foe", act = "run", toward = "foe", hold = .55 }, { t = 3.6, who = "avatar", act = "refill" }, { t = 4.70, who = "foe", act = "dash", toward = "away", hold = .3 }, { t = 4.78, who = "avatar", act = "FireBloom", hold = .8 } } do table.insert(_G.CC, b) end by(_G.CC)
function _G.Ct() return _G.Long(_G.Spec("C", { 4, 0, 0 }, { -14, 0, 0 }, _G.CC, 3, true), 10.6, {}) end
return "one take"
end
