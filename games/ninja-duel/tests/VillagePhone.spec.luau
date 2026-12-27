-- (27/12) The village on a phone, with a finger and nothing else: the real client and the real server (tests/VillageStage), each
-- press given to whatever is on top at that place. A new player's first minutes, then every page of the menu: each button is as
-- wide as a thumb and nothing covers it, and each page has its way back, down to the street. The first time, he could open the
-- menu and never leave it: only keys closed it.
local S=require("./VillageStage")({new=true,phone=true,two=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned=S.hub,S.ui,S.server,S.who,S.sent,S.warned
local run,sends,tap,buttons,under=S.run,S.sends,S.tap,S.buttons,S.under
local V=require("@lune/roblox").Vector3.new
local Talk=H.load("Client/TalkInk")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function up()
	local on={};local function add(name,is) if is then table.insert(on,name) end end
	add(S.up(),S.up()~="");add("creation",ui.creator:shown());add("model",hub.model and hub.model:shown());add("talk",Talk.on())
	return table.concat(on," + ")
end
-- a button by its name and those it stands in: « DuelPage/Back »; one of the old pages by what it says: « ~X »
local function name(o) local t={};local p=o;for _=1,4 do if p and p:IsA("GuiObject") then table.insert(t,1,p.Name);p=p.Parent end end;return table.concat(t,"/") end
local function find(n) for _,o in buttons() do if (string.sub(n,1,1)=="~" and o.ClassName=="TextButton" and o.Text==string.sub(n,2)) or name(o)==n then return o end end end
local function press(n,t)
	local o=find(n);assert(o,"« "..up().." » has no « "..n.." »");local had=tap(o)
	assert(had==o,"« "..n.." » is under « "..(had and name(had) or "nothing").." », on « "..up().." »");run(t or .6)
end
-- (a ground: the whole page, a wall behind it, a sheet under its own lines; it takes a press beside everything else)
local WHOLE=Gui.view.X*Gui.view.Y*.15
local function thumb()
	for _,o in buttons() do local b=Gui.box(o)
		if b.w*b.h<WHOLE and o.Name~="Street" then
			assert(math.min(b.w,b.h)>=43.5,string.format("« %s » on « %s » is %.0f by %.0f",name(o),up(),b.w,b.h))
			local x,y=math.clamp(b.x+b.w/2,1,Gui.view.X-1),math.clamp(b.y+b.h/2,1,Gui.view.Y-1);local t=under(x,y)
			assert(t==o,string.format("« %s » on « %s » is under « %s »",name(o),up(),t and name(t) or "nothing"))
		end
	end
end
local function quiet() assert(#warned==0,warned[1]) end

test("his first minutes: his ninja, the host who speaks, the one he chooses, his first duel, its card, the street",function()
	server:selection(who);run(1);assert(up()=="creation","« "..up().." »");thumb()
	for _,n in {"Go_hair","Choice2","Go_color","Choice2","Go_headband","Choice2","Go_outfit","Choice3","Surprise"} do press("CreatorPage/"..n);thumb() end
	press("CreatorPage/Me",1);assert(sends(0)=="Create" and up()=="talk",sends(0).." « "..up().." »")
	for _=1,20 do if up()=="" then break end;tap(buttons()[1]);run(.4) end;assert(up()=="" and find("InkHud/VillageHud/Menu"),"the host never stops: « "..up().." »")
	S.stand(S.at("Leaf")+V(0,0,60));S.stand(S.at("Leaf")+V(0,0,5));assert(up()=="model","« "..up().." »");thumb()
	press("Page/Choice3/Press");assert(up()=="","« later » leaves « "..up().." »")
	S.stand(S.at("Leaf")+V(0,0,60));S.stand(S.at("Leaf")+V(0,0,5));press("Page/After");press("Page/Before");thumb()
	local n=#sent;press("Page/Choice1/Press");thumb();press("Page/Choice1/Press");assert(sends(n)=="ChooseStarter, First" and S.now().phase=="Duel" and up()=="",sends(n).." « "..up().." »")
	local s=server.sessions[who]
	local function weak(d) if s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return d.phase~="Duel" end
	assert(S.play(300,true,weak)<300 and S.now().winner=="PlayerFighter");S.play(4.5,true);thumb()
	n=#sent;press("Frame/FightEnd/TextButton");S.play(1,true);assert(sends(n)=="Rematch" and S.now().phase=="Duel","again: "..sends(n))
	S.play(300,true,weak);S.play(4.5,true);n=#sent;press("~BACK TO KONOHA");S.play(1.5);assert(sends(n)=="Selection" and up()=="" and S.now().phase=="Selection",sends(n).." « "..up().." »");quiet()
end)
-- each page by what a finger presses from the street, then the way back, press by press, and where each leads
local MENU="InkHud/VillageHud/Menu"
local PAGES={
	{"menu",{MENU},{{"PageMenu/Street",""}}},
	{"map",{"MiniMap"},{{"~X",""}}},
	{"map",{MENU,"PageMenu/Hold/map"},{{"~X","menu"}}},
	{"path",{MENU,"PageMenu/Hold/duels"},{{"RankPath/Back","menu"}}},
	{"duels",{MENU,"PageMenu/Hold/duels","RankPath/Other"},{{"DuelPage/Back","path"},{"RankPath/Back","menu"}}},
	{"duels",{MENU,"PageMenu/Rank"},{{"DuelPage/Back","menu"}}},
	{"duels",{MENU,"PageMenu/Rank","DuelPage/Go_ladder"},{{"DuelPage/Back","menu"}}},
	{"duels",{MENU,"PageMenu/Rank","DuelPage/Go_players"},{{"DuelPage/Back","menu"}}},
	{"old duels",{MENU,"PageMenu/Rank","DuelPage/Go_rivals"},{{"~X","menu"}}},
	{"entry",{MENU,"PageMenu/Rank","DuelPage/Go_cup","~CHOOSE YOUR TECHNIQUES FIRST"},{{"EntryPage/Back","menu"}}},
	{"techniques",{MENU,"PageMenu/Hold/techniques"},{{"DojoInk/Back_","menu"}}},
	{"market",{MENU,"PageMenu/Hold/shop"},{{"MarketPage/Back","menu"}}},
	{"settings",{MENU,"PageMenu/Hold/settings"},{{"SettingsPage/Home_","menu"}}},
	{"controls",{MENU,"PageMenu/Hold/settings","SettingsPage/Keys_"},{{"ControlsPage/Back","settings"},{"SettingsPage/Home_","menu"}}},
}
test("each page of the menu: a thumb is enough for each button, nothing covers one; its way back, press by press, to the street",function()
	S.stand(S.at("Leaf")+V(0,0,90))
	for _,q in PAGES do
		assert(up()=="","before « "..q[1].." »: « "..up().." »")
		for _,n in q[2] do press(n,.8) end
		assert(up()==q[1],table.concat(q[2]," > ").." opens « "..up().." »")
		if not string.find(q[1],"old",1,true) then thumb() end -- (the old page's levels are its own: the DESIGN's pages replace it)
		for _,b in q[3] do press(b[1],.8);assert(up()==b[2],"« "..b[1].." » leads to « "..up().." »") end
		if up()=="menu" then press("PageMenu/Street",.8) end
		quiet()
	end
end)
test("the street closes the menu at once and has his thumb at once; it does so still on a phone turned to another size",function()
	press(MENU);assert(up()=="menu");press("PageMenu/Street",.1);assert(up()=="","« "..up().." »");assert(not find("PageMenu/Street"),"it goes on taking his thumb");run(.8)
	-- (it takes a moment to go out: a word of it pressed meanwhile opens nothing, nor the name of his way at its foot)
	for _,n in {"PageMenu/Hold/shop","PageMenu/way"} do press(MENU);press("PageMenu/Street",.1);local o=find(n);if o then tap(o);run(.6) end;assert(o and up()=="",(o and "" or "no ").."« "..n.." » while it goes: « "..up().." »");run(.6) end
	press(MENU);assert(up()=="menu")
	local was=Gui.view;Gui.view={X=932,Y=430};H.envBase.workspace.CurrentCamera.ViewportSize=require("@lune/roblox").Vector2.new(932,430);local root=hub.ink.menu4.root;Gui.settle(root.Parent);run(.4)
	assert(up()=="menu" and hub.ink.menu4.view.X==932,"it is not laid again");press("PageMenu/Street",.6);assert(up()=="","« "..up().." »");Gui.view=was;quiet()
end)
test("a real player asks him: his finger takes it, or leaves it; on every page what is said is over no word and no button, and his finger takes it there too",function()
	local other,Say=S.other,H.load("Client/Say")
	local function ask() S.finger();S.wait(12);other.ask("challenge",{to=1});S.play(.9,true);assert(ui.lobbyPanel.invite,"nobody asks him") end
	local function covers():string?
		local t,b,w=Gui.box(Say.text),Gui.box(Say.sign),Gui.box(Say.word)
		return S.over({x=b.x,y=t.y,w=w.x+w.w-b.x,h=t.h},Say.OWN)
	end
	local function leaves() if S.now().phase=="Pick" then S.send("Cancel");S.play(.8,true) end;assert(S.now().phase=="Selection") end
	S.play(3,true);ask();local n=#sent;press("Invite/Refuse",1);assert(sends(n)=="answer" and S.now().phase=="Selection");ask();n=#sent;press("Invite/Accept",1.2);assert(sends(n)=="answer" and S.now().phase=="Pick",sends(n));leaves()
	for _,q in PAGES do if not string.find(q[1],"old",1,true) then
		for _,m in q[2] do press(m,.8) end;assert(up()==q[1],"« "..up().." »");ask()
		assert(Say.box.Visible and Say.text.Text=="KibaPlays wants to fight you",q[1]..": "..tostring(Say.box.Visible));assert(covers()==nil,q[1]..": over "..tostring(covers()))
		local b=Gui.box(Say.button);assert(math.min(b.w,b.h)>=43.5,q[1]..": "..b.w.." by "..b.h);n=#sent;assert(tap(Say.button)==Say.button,q[1]..": « Fight » is under something");S.play(.8,true)
		assert(sends(n)=="answer" and S.now().phase=="Pick",q[1]..": "..sends(n));leaves();S.home();S.play(.4,true);quiet()
	end end
end)
assert(passed==4)
print("NinjaDuel the village on a phone: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
