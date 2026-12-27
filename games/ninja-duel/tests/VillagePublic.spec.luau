-- (27/12) The public game as it is without the DESIGN's screens (Config.UI4 off): the real client and the real server together
-- (tests/VillageStage). What leaves on an update day if François keeps the old screens is gone through as well: each page with
-- his keys and a pad, a duel and its card, the wait for another player.
local S=require("./VillageStage")({old=true,two=true,pad=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned=S.hub,S.ui,S.server,S.who,S.sent,S.warned
local press,run,up,sends,home,play=S.press,S.run,S.up,S.sends,S.home,S.play
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function street() return up()=="" and not hub.menuOpen and not hub.card.Visible and S.now().phase=="Selection" end
local function quiet() assert(#warned==0,warned[1]) end
assert(H.load("Client/PageKit").enabled()==false and hub.ink.menu4==nil,"these are the DESIGN's screens")

test("each page of the public game goes with B or N as with a pad's B; one press, one page",function()
	local open={duels={function() press("B") end,"old duels"},shop={function() hub:openMarket() end,"old shop"},robux={function() hub:openShop() end,"old shop"},tree={function() hub:openTree(nil,nil,true) end,"old tree"},
		settings={function() hub.openSettings() end,"old settings"},map={function() press("M") end,"map"},ranks={function() hub:openRanks() end,"old duels"}}
	for _,order in {false,true} do S.last(order);for p,q in open do for _,k in {"B","N","ButtonB"} do
		home();S.last(order);S.wait(1);q[1]();run(.3);assert(up()==q[2],p.." opens « "..up().." »")
		press(k);run(.3);assert(street(),p..", "..k.." leads to « "..up().." »"..(if hub.menuOpen then " and the menu" else ""))
	end end end
	-- (the sheet of the controls: TAB opens it over anything; it only went with TAB)
	for _,order in {false,true} do for _,k in {"B","N","ButtonB"} do
		home();S.last(order);S.wait(1);press("Tab");run(.3);assert(ui:controlsShown());press(k);run(.3);assert(not ui:controlsShown() and street(),"controls, "..k..": « "..up().." »"..(if hub.menuOpen then " and the menu" else ""))
	end end
	S.last(false);S.keys()
	press("N");run(.3);assert(hub.menuOpen);press("N");run(.3);assert(street());hub:showCard("Leaf");run(.2);press("B");run(.2);assert(street(),"a master's card stays")
	quiet()
end)
test("a pad: his menu open, somebody speaks to him, what is chosen is on his card, not in the menu; the menu has it again after",function()
	home();S.pad();press("DPadDown");run(.4);assert(hub.menuOpen,"no menu");local on=S.guiService.SelectedObject;assert(on and on:IsDescendantOf(hub.ink.panel),"nothing chosen in the menu")
	S.prompts:Fire({GetAttribute=function(_,k) return if k=="NinjaMaster" then "Leaf" else nil end})
	-- (the menu took it back two tenths of a second later: the time of a press)
	for i=1,15 do run(.1);on=S.guiService.SelectedObject;assert(hub.card.Visible and on and on:IsDescendantOf(hub.card),"on "..(on and on.Name or "nothing").." while he speaks, "..i.." tenths on") end
	press("ButtonB");run(.6);on=S.guiService.SelectedObject;assert(not hub.card.Visible and hub.menuOpen and on and on:IsDescendantOf(hub.ink.panel) and up()=="","after him: "..(on and on.Name or "nothing").." « "..up().." »")
	press("ButtonB");run(.3);assert(street());S.keys();quiet()
end)
test("a duel and its card, the one before the DESIGN's: Enter for another, N for the street; not while he fights",function()
	home();S.wait(3);server:start(who,"Lion","Leaf",nil,{level="easy"});run(.1);play(1,true)
	local n=#sent;for _,k in {"Return","B","N"} do press(k);run(.1) end;assert(sends(n)=="" and S.now().phase=="Duel","in the fight: "..sends(n))
	press("Tab");run(.2);for _,k in {"B","N"} do press(k);run(.1) end;assert(ui:controlsShown() and sends(n)=="","his fingers' keys close the controls in the fight");press("Tab");run(.2);assert(not ui:controlsShown())
	local function weak(d) local s=server.sessions[who];if s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return d.phase~="Duel" end
	assert(play(300,true,weak)<300);play(3,true);assert(ui.resultBox.Visible and ui.result.Visible,"no card");press("Return");play(.5,true);assert(sends(n)=="Rematch" and S.now().phase=="Duel",sends(n))
	assert(play(300,true,weak)<300);play(3,true);n=#sent;
	for _,order in {true,false} do
		S.last(order);press("Tab");run(.3);assert(ui:controlsShown());press("Return");run(.2);assert(ui:controlsShown() and sends(n)=="");press("N");run(.3)
		assert(sends(n)=="" and S.now().phase=="Result" and not ui:controlsShown(),"the controls over the card: "..sends(n))
	end
	press("N");play(1);assert(sends(n)=="Selection" and street(),sends(n).." « "..up().." »");quiet()
end)
test("he waits for another player: nothing opens under that page, B, N or a pad's B stops it",function()
	for _,k in {"B","N","ButtonB"} do
		home();S.wait(3);S.send("Queue",{player="Lion"});run(.2);assert(S.now().phase=="Queue" and ui.queue.Visible)
		S.wait(1);local n=#sent;press("DPadDown");press("Return");run(.2);assert(not hub.menuOpen and up()=="" and sends(n)=="");press(k);run(.2);assert(sends(n)=="Cancel" and street(),k..": "..sends(n))
	end
	quiet()
end)
test("a real player waits for his answer: Enter in the street or in a fight; on a page, in the menu, on the card of a duel's end the keys are theirs",function()
	local other,panel=S.other,ui.lobbyPanel
	local function ask() other.ask("challenge",{to=1});play(.9,true);assert(panel.invite and panel.inviteCard.Visible,"nobody asks him") end
	local function back() other.ask("cancel",{id=other.told("sent").id});play(.6,true) end
	local function weak(d) local s=server.sessions[who];if s and s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return d.phase~="Duel" end
	S.keys();home();S.wait(12);ask();local n=#sent;assert(string.find(panel.inviteSub.Text,"ENTER ACCEPTS",1,true),panel.inviteSub.Text);press("Return");play(1.4,true);assert(sends(n)=="answer" and S.now().phase=="Pick",sends(n));S.send("Cancel");play(.8,true)
	for name,q in {menu={function() press("N") end,{"Return","Backspace"}},duels={function() press("B") end,{"Return"}},shop={function() hub:openMarket() end,{"Return"}},map={function() press("M") end,{"Return"}},ranks={function() hub:openRanks() end,{"Return","ButtonB"}},settings={function() hub.openSettings() end,{"Return","ButtonB"}}} do
		for _,k in q[2] do home();S.wait(12);q[1]();run(.4);ask();assert(string.find(panel.inviteSub.Text,"BELOW",1,true) or k=="ButtonB",name..": "..panel.inviteSub.Text);n=#sent;press(k);play(.4,true);assert(not string.find(sends(n),"answer",1,true),name..", "..k.." answered the duel");S.keys();back() end
	end
	home();S.wait(12);server:start(who,"Lion","Leaf",nil,{level="easy"});play(4,true);ask();n=#sent;press("Return");play(1,true);assert(sends(n)=="answer" and S.now().phase=="Pick","in the fight: "..sends(n));S.send("Cancel");play(.8,true)
	for _,q in {{"Return","Rematch"},{"B","Selection"},{"ButtonB","Selection"}} do
		home();S.wait(12);server:start(who,"Lion","Leaf",nil,{level="easy"});assert(play(420,true,weak)<420);play(4.5,true);ask();n=#sent;press(q[1]);play(.5,true);assert(sends(n)==q[2],"on the card, "..q[1]..": "..sends(n));S.keys();back()
	end
	quiet()
end)
assert(passed==5)
print("NinjaDuel the public game's own screens: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
