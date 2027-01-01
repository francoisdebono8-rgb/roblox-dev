-- (27/12) The village as he goes through it, with the DESIGN's screens on: the real screen of the village, its real menu and
-- pages, on stand-in objects (tools/ui/gui), his real keys. Each page is opened by what opens it in the game, never by hand;
-- each one goes when he leaves it, one at a time, and the village is his again. What only the visit (Client/DevTour) opens
-- could be cut from the game and nobody would know.
local S=require("./VillageStage")({})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned=S.hub,S.ui,S.server,S.who,S.sent,S.warned
local press,run,up,sends,village,home,menu,send=S.press,S.run,S.up,S.sends,S.village,S.home,S.menu,S.send
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local Kit=H.load("Client/PageKit")
-- ------------------------------------------------------------------ the pages, as the game opens them
local open={
	street=function() end,
	menu=function() press("N");run(.2);hub.ink.menu4:select("duels",true) end,
	path=function() menu("duels") end,
	ranked=function() menu("duels");press("Q");run(.2) end,
	eight=function() menu("duels");press("Q");run(.2);ui.duelBoard:goTo("rivals");run(.1) end,
	entry=function() menu("duels");press("Q");run(.2);ui.duelBoard.leaf:turnTo("cup");run(.3) end,
	techniques=function() menu("techniques") end,
	map=function() menu("map") end,
	market=function() menu("shop") end,
	shop=function() hub:openShop();run(.2) end,
	settings=function() menu("settings") end,
	controls=function() menu("settings");press("X");run(.2) end,
	-- (31/12) a master at home, the proctor: the page of the first choice, alone on it
	master=function() hub:showCard("Leaf");run(.5) end,
	proctor=function() hub:showCard("Proctor");run(.5) end,
}
local NAME={street="",ranked="duels",eight="duels",master="model",proctor="model"}
local function is(p) return NAME[p] or p end

test("the six words of his menu open their pages; B, N or Escape goes back to it, on the word he had",function()
	for word,page in {duels="path",techniques="techniques",map="map",shop="market",settings="settings"} do
		for _,k in {"B","N","Escape","ButtonB"} do
			if word=="techniques" and k=="N" then continue end -- (there, his arts: the DESIGN's own key)
			menu(word);assert(up()==page,word.." opens « "..up().." »")
			press(k);run(.2);assert(up()=="menu" and hub.ink.menu4.selected==word,k.." on « "..page.." » leads to « "..up().." »")
			home()
		end
	end
	-- the dressing room is cut behind the menu: it stays and answers meanwhile (tests/Dressing has the rest)
	menu("dressing");assert(up()=="menu" or up()=="dressing",up());home()
	assert(#warned==0,warned[1])
end)
-- (27/12) a rogue or a thief (Server/Thugs, Server/Thieves) lets alone who reads a page: his screen names it, the menu too
test("the server knows he is reading, the menu included, and that he walks again",function()
	local function read() run(.6);return server.sessions[who].clientScreen end
	home();assert(read()==nil,"in the street he reads "..tostring(read()))
	press("N");assert(read()=="Menu","in his menu: "..tostring(read()));press("N");assert(read()==nil,"the menu is closed: "..tostring(read()))
	for word,name in {duels="Duels",techniques="Dojo",map="Map",shop="Market",settings="Settings",dressing="Dressing"} do menu(word);assert(read()==name or (word=="dressing" and read()=="Menu"),word..": "..tostring(read()));home() end
	press("Tab");assert(read()=="Controls","the keys: "..tostring(read()));press("Tab")
	assert(read()==nil,"back in the street: "..tostring(read()));assert(#warned==0,warned[1])
end)
-- What a key does on a page: the page it leads to, « ! » and what it asks of the game; not said: nothing at all.
local DOES={
	street={B="path",N="menu",M="map",Tab="controls",DPadUp="path",DPadDown="menu"},
	menu={B="",N="",M="map",Return="path",Tab="controls",ButtonB=""},
	path={Q="duels",ButtonY="duels",B="menu",N="menu",Escape="menu",ButtonB="menu",Return="! Rival",Tab="path + controls"},
	ranked={Q="! Queue",ButtonY="! Queue",B="path",N="path",Escape="path",ButtonB="path",Return="! Rival",Tab="duels + controls"},
	eight={Q="! Tutorial",ButtonY="! Tutorial",Return="map",B="path",N="path",Escape="path",ButtonB="path",Tab="duels + controls"},
	entry={B="menu",N="menu",Escape="menu",ButtonB="menu",Return="! CupStart",Tab="controls + entry"},
	techniques={B="menu",Escape="menu",ButtonB="menu",Return="techniques ! LearnNode",Tab="techniques + controls"},
	map={B="menu",N="menu",M="menu",Escape="menu",ButtonB="menu",Tab="controls + map"},
	market={B="menu",N="menu",Escape="menu",ButtonB="menu",Tab="market + controls"},
	shop={B="",N="",Escape="",ButtonB="",Return="! Tutorial",Tab="shop + controls"},
	settings={B="menu",N="menu",Escape="menu",ButtonB="menu",X="controls",ButtonX="controls",Tab="settings + controls"},
	controls={B="settings",N="settings",Escape="settings",ButtonB="settings",Tab="menu"},
	-- (the controls over it: he stops speaking as soon as he is looked at again, Client/ModelInk.walk; on this stage he does not walk)
	master={B="",N="",ButtonB="",Return="! Tutorial",ButtonX="",Tab="controls + model"},
	proctor={B="",N="",ButtonB="",Return="! CupStart",ButtonX="path",Tab="controls + model"},
}
local function after(page,k,order)
	if string.find(k,"^Button") or string.find(k,"^DPad") then S.pad() else S.keys() end
	S.last(order)
	open[page]();assert(up()==is(page),"« "..page.." » is « "..up().." »")
	local n=#sent
	press(k);run(.1)
	local asks=sends(n)
	local got=(if S.now().phase~="Selection" then "" else up())..(if asks~="" then (if S.now().phase~="Selection" then "" else " ").."! "..asks else "")
	S.keys()
	return got
end
test("one press, one page: whoever hears it first, a key does one thing, and what the DESIGN wrote",function()
	local wrong={}
	for page,does in DOES do
		for _,k in {"Q","B","N","M","X","Return","Escape","Tab","ButtonB","ButtonX","ButtonY","DPadUp","DPadDown"} do
			local want=does[k] or is(page)
			-- (the other way round: what does something, and the two that go on)
			for _,order in if does[k] or k=="Q" or k=="Return" then {false,true} else {false} do
				local got=after(page,k,order)
				if got~=want then table.insert(wrong,string.format("%s, %s (%s first): « %s », not « %s »",page,k,if order then "the last" else "the first",got,want)) end
				home()
			end
		end
	end
	assert(#wrong==0,"\n  "..table.concat(wrong,"\n  "));assert(#warned==0,warned[1])
end)
-- (01/01/2027, seen in Studio: a keyboard's B and N did nothing there. Its workshop is not built on this stage: who stands for it says
-- only whether it is open)
test("the Dressing Room is left as every page is: B or N, once, and the village hears nothing of it",function()
	home();local was=ui.dressing;local on,left=false,0
	ui.dressing={shown=function() return on end,close=function() left+=1;on=false end,hide=function() on=false end,refresh=function() end,coming=nil}
	for _,k in {"B","N"} do
		on=true;left=0;run(.1);local n=#sent;press(k);run(.1)
		assert(left==1 and not on and not hub.menuOpen and sends(n)=="" and up()=="",k..": left "..left..", « "..up().." »")
		home()
	end
	-- it is still being laid out behind the menu: N is the menu's
	ui.dressing.coming=true;press("N");run(.2);assert(up()=="menu" and left<=1,"the menu: « "..up().." »");press("N");run(.2)
	ui.dressing=was;home();assert(#warned==0,warned[1])
end)
test("the controls over a page: the keys are theirs, the page under them hears nothing and is found again",function()
	for _,page in {"path","ranked","eight","techniques","map","market","shop","settings"} do
		for _,k in {"Q","Return","X","B","Tab","ButtonB","ButtonY"} do
			S.last(k=="Q" or k=="B")
			open[page]();press("Tab");run(.1);assert(string.find(up(),"controls",1,true),page)
			local n=#sent;press(k);run(.1)
			local goes=k=="B" or k=="N" or k=="Escape" or k=="Tab" or k=="ButtonB"
			assert(sends(n)=="" and S.now().phase=="Selection",page..", under the controls, hears "..k..": "..sends(n))
			assert(if goes then up()==is(page) else string.find(up(),"controls",1,true)~=nil and string.find(up(),is(page),1,true)~=nil,page..", "..k..": « "..up().." »")
			S.keys();home()
		end
	end
	assert(#warned==0,warned[1])
end)
test("what he asks on a page the game grants, and the page says it",function()
	local tree=S.now().kits.trees.Lion;menu("techniques");press("Return");run(.3);assert(S.now().kits.trees.Lion.free<tree.free and ui.dojo.wall.free==S.now().kits.trees.Lion.free,"nothing learned");home()
	-- the market: the question, then the thing; his purse goes down
	local ryo=S.now().kits.ryo;menu("shop");local m=ui.shopPanel.market;local tries=0
	while S.now().kits.ryo==ryo and tries<12 do tries+=1;press("Right");run(.3);press("Return");run(.4);if m.part.scene=="ask" then press("Return");run(.4) end end
	assert(S.now().kits.ryo<ryo and m.part.scene=="done" and m.part.item and S.now().kits.style.owned[m.part.item.id],"nothing bought in twelve posters: "..tostring(m.part.scene));home()
	assert(#warned==0,warned[1])
end)
test("he looks for a player: he walks meanwhile, one line says it, nothing opens, B or N stops it, and he is in the street",function()
	local Say=H.load("Client/Say")
	local function told() return if Say.box and Say.box.Visible and Say.now then Say.text.Text..(if Say.now.act then " + "..Say.now.words else "") else nil end
	for _,order in {false,true} do for _,k in {"B","N","ButtonB"} do
		home();S.wait(3);open.ranked();press("Q");run(.2);assert(S.now().phase=="Queue" and not ui.queue.Visible and up()=="" and not hub.menuOpen,"« "..up().." » while he waits");run(.6)
		assert(told()=="Looking for a player + Stop" and hub.active and not S.PPS.Enabled and not hub:quiet() and next(S.old())==nil,"he waits: « "..tostring(told()).." » "..tostring(next(S.old())))
		S.last(order);S.wait(1);local n=#sent
		for _,other in {"Return","DPadDown","DPadUp","ButtonY"} do press(other);run(.1);hub:render(S.now());run(.1);assert(up()=="" and sends(n)=="" and not hub.menuOpen,other.." while he waits: « "..up().." » "..sends(n)) end
		press(k);run(.2);assert(sends(n)=="Cancel" and village(),k..": "..sends(n)..", "..S.now().phase.." « "..up().." »")
	end end
	-- the word itself; a code for a friend; someone of the street, his menu, a page asked from elsewhere: not while he waits
	S.keys();home();S.wait(3);open.ranked();press("Q");run(.8);local n=#sent;S.wait(1);Say.press();run(.5);assert(sends(n)=="Cancel" and village() and S.PPS.Enabled and told()~="Looking for a player + Stop","« Stop »: "..sends(n));n=#sent
	S.wait(3);S.send("Host",{player="Lion"});run(.8);local code=S.now().online.code;assert(told()=="Private duel, code "..code..". Waiting for your friend + Stop",tostring(told()))
	for _,go in {function() hub:openBoard() end,function() hub:openMarket() end,function() hub:openShop() end,function() hub:openTree() end,function() hub:toggleMenu(true) end} do go();run(.2);assert(up()=="" and not hub.menuOpen,"« "..up().." » while he waits") end
	press("B");run(.4);assert(village() and told()==nil,tostring(told()))
	S.last(false);S.keys();assert(#warned==0,warned[1])
end)
test("a duel that begins closes whatever is open; back in the street, nothing comes by itself",function()
	for _,page in {"menu","path","ranked","eight","entry","techniques","map","market","shop","settings","controls","master","proctor"} do
		open[page]();server:start(who,"Lion","Leaf",true);run(.2)
		assert(S.now().phase=="Duel","no duel from « "..page.." »")
		assert(up()=="" and not hub.card.Visible and not hub.menuOpen and Kit.top()==nil,"« "..page.." » stays over the duel: « "..up().." »")
		S.wait(3);server:selection(who);run(.3);assert(village(),"after « "..page.." », in the street: « "..up().." »")
	end
	-- (27/12: E twice on somebody, right after a gain: his techniques opened over the fight) what he has just gained goes with
	-- the street, and its key and its words with it
	local seen={}
	for _=1,6 do
		S.Progression.run(who,"gainMastery",{fighter="Lion",amount=120});server:kitsLoaded(who)
		local drawn=nil;for _=1,60 do run(.1);drawn=hub.gains.drawn;if drawn and (drawn.level or (drawn.strip.Visible and not drawn.going)) then break end end
		if not (drawn and (drawn.level or drawn.strip.Visible)) then continue end
		seen[if drawn.level then "level" else "news"]=true
		server:start(who,"Lion","Leaf",true);press("E");run(.1)
		assert(S.now().phase=="Duel" and up()=="" and not drawn.level and not drawn.strip.Visible,"what he gained over the duel: « "..up().." »")
		press("E");press("DPadRight");S.keys();hub.gains.actions.tree();run(.1);assert(up()=="","its key in the duel opens « "..up().." »")
		S.wait(3);server:selection(who);run(.3)
	end
	assert(seen.level or seen.news,"nothing gained");home()
	assert(#warned==0,warned[1])
end)
-- (27/12, a player who presses anything, a rogue about: tests/VillageRandom)
test("a thief bars his way: what he had just opened goes, nothing of the street opens a page, by a key or a finger; his answer gives it back",function()
	local offer={id="Avenue",name="KAZU THE CROW",line="YOUR RYŌ OR A FIGHT",ask=30,purse=60,win=60,lose=40,ryo=500,seconds=8}
	local function alone() return hub.racketPanel:shown() and up()=="" and not hub.card.Visible and not hub.menuOpen end
	for _,page in {"menu","path","ranked","eight","entry","techniques","map","market","shop","settings","master","proctor"} do
		open[page]();hub:racket(offer);run(.3);assert(alone(),"« "..page.." » stays with him: « "..up().." »")
		hub:racket(nil);run(.6);assert(not hub:barred());home()
	end
	hub:racket(offer);assert(S.PPS.Enabled==false,"E, the moment he comes, opens over him");run(.4)
	for _,k in {"N","B","M","DPadUp","DPadDown"} do press(k);run(.1);assert(alone(),k.." opens « "..up().." »") end;S.keys()
	for name,door in hub.ink.actions do door();run(.1);assert(alone(),"« "..name.." » opens « "..up().." »") end
	for _,name in {"tree","ninja","market","duels"} do hub.gains.actions[name]({});run(.1);assert(alone(),"what he gained opens « "..up().." » ("..name..")") end
	hub.map:openBig();run(.1);assert(alone(),"the map opens")
	assert(S.PPS.Enabled==false,"E beside a master opens over him")
	local n=#sent;press("One");run(.8);assert(sends(n)=="Racket" and not hub:barred(),"his answer: "..sends(n))
	assert(S.PPS.Enabled==true,"nobody has his sign back")
	press("N");run(.3);assert(up()=="menu","the street is not his again: « "..up().." »");home()
	for _,door in {"map","settings"} do hub.ink.actions[door]();run(.2);assert(up()==door,"« "..door.." » is shut for good: "..up());home() end
	assert(#warned==0,warned[1])
end)
assert(passed==9)
print("NinjaDuel the village, its pages and his keys: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
