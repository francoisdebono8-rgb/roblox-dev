-- (27/12, out of Client/Main, so that the pages and a pad are tried together without Studio: tests/VillagePad) Which button a pad
-- starts on, on each page, and what its L1 and R1 turn (Client/PadFocus). The pages that move by themselves under a pad
-- (Client/PageMenu, Dressing, DojoInk, ModelInk, RacketInk, TalkInk, PageAsk) are not here.
local Focus=require(script.Parent.PadFocus)
local Pages={}
-- `get()` the page; `main()` where a pad starts on it (none: its first button); `tabs(step)`.
-- (a page that is going is still seen: it took the pad back from the one that came, and kept it, hidden, once gone)
local function of(get,main,tabs) Focus.page(function() local p=get();return p and p.root and p.root.Visible and (type(p.shown)~="function" or p:shown()) and p.root or nil end,main,tabs) end
-- The screens (Client/UI and what it holds), the tournament's.
function Pages.screens(ui,cupScreen)
	of(function() return ui.duelBoard end,function() return ui.duelBoard.mainButton or ui.duelBoard.close end,function(step) ui.duelBoard:turn(step) end)
	of(function() return ui.duelBoard and ui.duelBoard.path or nil end,function() return ui.duelBoard.path.button end)
	of(function() return ui.duelBoard and ui.duelBoard.leaf or nil end,function() local part=ui.duelBoard.leaf.part;return part and part.button end,function(step) ui.duelBoard:turn(step) end)
	of(function() return ui.shopPanel end,nil,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.shopPanel and ui.shopPanel.market or nil end,function() return ui.shopPanel.market:first() end,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.shopPanel and ui.shopPanel.shop or nil end,function() return ui.shopPanel.shop:first() end,function(step) ui.shopPanel:turn(step) end)
	of(function() return ui.treePanel end,nil,function(step) ui.treePanel:turn(step) end)
	of(function() return ui.wardrobe end)
	of(function() return ui.outfitPanel end)
	of(function() return ui.creator end)
	of(function() return ui.creator and ui.creator.leaf or nil end,function() return ui.creator.leaf.button end,function(step) ui.creator.leaf:turn(step) end)
	of(function() return ui.leaderboard end,function() return ui.leaderboard.close end)
	of(function() return ui.settings end)
	of(function() return ui.settings and ui.settings.page or nil end,function() return ui.settings.page:first() end)
	of(function() return ui.cupEntry end)
	of(function() return ui.cupEntry and ui.cupEntry.page or nil end,function() local part=ui.cupEntry.page.part;return part and part.button end,function(step) ui.cupEntry.page:turn(step) end)
	of(function() return ui.controlsSheet end,function() return ui.controlsSheet.close end)
	of(function() return ui.controlsSheet and ui.controlsSheet.page or nil end,function() local part=ui.controlsSheet.page.part;return part and part.button end,function(step) local part=ui.controlsSheet.page.part;if part and part.next then part:next(step) end end)
	of(function() return cupScreen end,function() return if cupScreen.championCard.Visible then cupScreen.championAgain else cupScreen.primary end)
	of(function() return cupScreen.page or nil end,function() local part=cupScreen.page.part;return part and part.button end)
	of(function() return ui.chooser or nil end,function() local part=ui.chooser.part;return part and part.button end)
	Focus.page(function() return if ui.lobbyPanel and ui.lobbyPanel:shown() then ui.lobbyPanel.overlay else nil end,function() return ui.lobbyPanel.closeButton end)
	Focus.page(function() return if ui.result.Visible then ui.result else nil end,function() return ui:endButton() end)
end
-- The village's own (Client/HubClient).
function Pages.village(hub)
	of(function() return hub.eight end,function() return hub.eight.close end)
	of(function() return hub.map end,function() return hub.map.closeBig end)
	of(function() return hub.racketPanel end,function() return hub.racketPanel.buttons.fight end)
	of(function() return hub.story end,function() return hub.story.nextButton end)
	Focus.page(function() return if hub.card and hub.card.Visible then hub.card else nil end,function() return hub.primary end)
	-- (27/12) not beside the one who speaks to him: the menu kept what is chosen, and A opened the map over his card
	Focus.page(function() return if hub.ink and hub.menuOpen and hub.ink.panel.Visible and not (hub.card and hub.card.Visible) then hub.ink.panel else nil end,function() return hub.ink.rows.duels.row end)
end
return Pages
