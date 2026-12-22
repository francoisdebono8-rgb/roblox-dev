-- (22/12, CM, clip « WATCH THE NUMBER », real duels) Server command bar, Studio Play,
-- after NDCM_TOLL_TAKE (_G.NDTake). Four duels of DevSceneFilm: the presses are written,
-- every blow, parry, throw and broken wall is the combat code's. _G.Go(n, seconds).
-- Always wait for the last duel to be over (_G.Idle): a take started before that has no
-- dressed avatar and its blows miss.
local A, F = "avatar", "foe"
_G.D1 = function(take) return { street = "BackAlley", intro = false, flash = false, take = take, lead = 1.4, avatar = { kit = "Leaf", at = { 0, 0, 13 } }, foe = { kit = "Legion", at = { 0, 0, 1 } }, koAtEnd = true, koAt = 0.2, koHold = 4,
	beats = { { t = 0.3, who = A, act = "DynamicEntry", toward = { 0, 0, -1 } } } } end -- through the wall at 1.85
_G.D2 = function(take) return { street = "MarketLane", intro = false, flash = false, take = take, lead = 1.4, gap = 5, avatar = { kit = "Lion" }, foe = { kit = "Leaf" }, koAtEnd = true, koHold = 4,
	beats = { { t = 0.05, who = A, act = "guard", hold = 0.85 }, { t = 0.1, who = F, act = "light" }, { t = 0.42, who = F, act = "light" }, { t = 0.74, who = F, act = "light" }, { t = 1.15, who = A, act = "WireTrap" }, { t = 1.75, who = A, act = "FireBloom" } } } end
_G.D3 = function(take) return { street = "Courtyard", intro = false, flash = false, take = take, lead = 1.4, gap = 8, avatar = { kit = "Legion" }, foe = { kit = "Lion" }, koAtEnd = true, koAt = 2.9, koHold = 4,
	beats = { { t = 0.05, who = A, act = "MassShadowClone" }, { t = 0.6, who = F, act = "light" }, { t = 0.95, who = F, act = "light" }, { t = 2.0, who = A, act = "NarutoRendan" } } } end
_G.D4 = function(take) return { street = "Plaza", intro = false, flash = false, take = take, lead = 1.4, gap = 5, avatar = { kit = "Copycat" }, foe = { kit = "Leaf" }, koAtEnd = true, koAt = 3.75, koHold = 4,
	beats = { { t = 0.05, who = F, act = "light" }, { t = 0.4, who = F, act = "light" }, { t = 0.75, who = F, act = "light" }, { t = 1.0, who = A, act = "substitute" }, { t = 1.9, who = A, act = "dash" }, { t = 2.35, who = A, act = "light" },
		{ t = 2.65, who = A, act = "light" }, { t = 2.95, who = A, act = "heavy" }, { t = 3.4, who = A, act = "jump" }, { t = 3.85, who = A, act = "light", toward = "foe" } } } end -- 3.85: the dive (3.7 gives a plain air blow)
_G.Idle = function()
	local t = os.clock()
	while os.clock() - t < 14 do local busy = false for _, d in workspace.NinjaDuels:GetDescendants() do if d.Name == "AIFighter" then busy = true end end if not busy then break end task.wait(0.2) end
	task.wait(4)
end
_G.TakeN = _G.TakeN or 1000
_G.Go = function(n, secs) _G.Idle() _G.TakeN += 1 workspace:SetAttribute("NDThumbT0", nil) workspace:SetAttribute("LiveCfg", nil) task.wait() workspace:SetAttribute("LiveCfg", n) _G.NDTake(_G["D" .. n](_G.TakeN), secs, { set = "SetSeriesHero" }) return _G.NDCopyResult() end
return true
