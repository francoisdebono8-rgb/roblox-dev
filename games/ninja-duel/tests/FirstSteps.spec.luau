-- (27/12) A brand new player's first minutes with the DESIGN's screens on, the real client and the real server together
-- (tests/VillageStage), with his keys: the forest and its bandit, his ninja at the foot of the gate, the host who speaks, the
-- one he wants to be like, his first duel. Each page alone has its own test; here, what goes from one to the next, and what a key of the village does
-- meanwhile.
local S=require("./VillageStage")({new=true,two=true})
-- (31/12, tests/NoMix) nothing of the screens before the DESIGN's, at any moment of his way in
for _,how in {"run","play"} do local go=S[how];S[how]=function(...) local r=go(...);local k,v=next(S.old());assert(k==nil,"still as before: "..tostring(k).." ["..tostring(v).."]");return r end end
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,player=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.player
local press,run,sends=S.press,S.run,S.sends
local roblox=require("@lune/roblox")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local V=roblox.Vector3.new
local at,stand=S.at,S.stand
local Talk=H.load("Client/TalkInk")
local function up()
	local on={};local function add(name,is) if is then table.insert(on,name) end end
	add(S.up(),S.up()~="");add("creation",ui.creator:shown());add("card",hub.card.Visible);add("talk",Talk.on())
	return table.concat(on," + ")
end
local VILLAGE={"B","N","M","Escape","Backspace","ButtonB","DPadUp","DPadDown"}

-- somebody of the village tries to ask him for a duel, at each step: what he is told of him
local seen={}
local function asks(step) S.wait(11);S.other.ask("open");local list=S.other.told("list");for _,e in list and list.players or {} do if e.id==who.UserId then seen[step]=e.state end end;S.other.ask("challenge",{to=who.UserId}) end
test("the forest: the path, the bandit who falls in front of him, the fight, the gate; no key opens a page of the village on the way, nor later by itself",function()
	local HubMap,Forest,Village=H.load("Shared/HubMap"),H.load("Server/Forest"),H.load("Server/Hub")
	local clock=H.envBase.os.clock
	local function go(seconds,both) for _=1,math.ceil(seconds/.25) do S.play(.25,both);Forest.tick(clock()) end end
	local function where() local st=Forest.state[who];return st and st.stage end
	local function keys(at) for _,k in {"B","N","M","DPadUp","DPadDown","Return","N","M"} do press(k);go(.25);assert(up()=="" and not hub.menuOpen,k.." in "..at.." opens « "..up().." »"..(if hub.menuOpen then " and the menu" else "")) end;S.keys() end
	Village.bodies[who]={character=player.Character};Forest.state[who]={stage="forest",at=0};who:SetAttribute("NinjaIntro","forest")
	stand(HubMap.Origin+HubMap.Spawns.forest.at);server:selection(who);go(1);assert(where()=="forest" and up()=="");keys("the forest")
	stand(HubMap.Origin+HubMap.Forest.bandit+V(0,0,6));go(.5);assert(where()=="ambush","he does not come: "..tostring(where()));go(3);assert(where()=="fight" and S.now().phase=="Duel" and up()=="","no fight: "..tostring(where()))
	local s=server.sessions[who];assert(s.coach~=nil,"no lesson beside him")
	for _=1,200 do go(.5,true);if S.now().phase~="Duel" then break end;if s.bot and s.phase=="Duel" and not s.finishing and s.bot.health>40 then s.bot.health=40 end end
	assert(S.now().phase=="Result" and S.now().winner=="PlayerFighter");go(1);assert(string.find(ui.ending.extra[1].Text..ui.ending.extra[2].Text,"Forest Bandit: “",1,true),"his last word: "..ui.ending.extra[1].Text)
	-- (nothing to press on that card: the path comes back by itself)
	local n=#sent;press("Return");press("N");go(.25);assert(sends(n)=="","the card sends "..sends(n));go(6);assert(where()=="path" and S.now().phase=="Selection" and up()=="");Village.bodies[who]={character=player.Character};keys("the path")
	stand(HubMap.Origin+HubMap.Forest.gate);go(1);assert(where()=="create" and up()=="creation","« "..up().." » "..tostring(where()));assert(#warned==0,warned[1])
end)
test("at the foot of the gate he makes his ninja: no key of the village goes through; Enter, and Konoha has him as he chose",function()
	server:selection(who);run(1)
	assert(up()=="creation" and S.now().kits.needStarter==true,"the page does not come by itself: « "..up().." »")
	for _,order in {false,true} do for _,k in {"B","N","M","Tab","Escape","Backspace","ButtonB","DPadUp","DPadDown"} do S.last(order);press(k);run(.1);assert(up()=="creation" and sends(0)=="",k.." goes through: « "..up().." » "..sends(0)) end end
	S.last(false);S.keys()
	asks("gate");assert((S.other.told("status") or {}).text=="FORGESTUDIO IS JUST ARRIVING" and ui.lobbyPanel.invite==nil,"he is asked as he makes his ninja")
	local page=ui.creator.leaf;local was=ui.creator.picks.hair;press("Right");run(.2);assert(ui.creator.picks.hair~=was,"the arrows do nothing")
	local tab=page.tab;press("E");run(.1);assert(page.tab~=tab);press("Q");run(.1);assert(page.tab==tab,"his other words do not come");press("X");run(.2)
	local pick=ui.creator.picks.hair
	press("Return");run(.4)
	assert(sends(0)=="Create" and player:GetAttribute("NinjaIntro")==nil and not ui.creator:shown(),"he stays outside: "..sends(0))
	local kits=S.now().kits;assert(kits.needStarter and (pick=="" or kits.style.equipped.hair==pick) and kits.style.equipped.top,"he is not as he chose: "..tostring(kits.style.equipped.hair))
	assert(#warned==0,warned[1])
end)
test("the host speaks to him: every key is for the one who speaks; heard, it is never said again",function()
	stand(at("Leaf")+V(0,0,60))
	assert(up()=="talk","nobody speaks: « "..up().." »");asks("host")
	for _,order in {false,true} do for _,k in {"B","N","M","DPadUp","DPadDown"} do S.last(order);press(k);run(.1);assert(up()=="talk",k.." goes through: « "..up().." »") end end
	S.last(false);S.keys()
	local n=#sent;for _=1,20 do if up()=="" then break end;press("E");run(.3) end
	assert(up()=="" and sends(n)=="StorySeen","he never stops: « "..up().." » "..sends(n));assert(#warned==0,warned[1])
end)
test("he has chosen nobody: he is asked from afar; near one, his page; B or N is « later », the controls give it back",function()
	run(1);assert(hub.model and hub.model.asking and up()=="","he is not asked");asks("asked")
	for _,order in {false,true} do for _,k in {"B","N","ButtonB","Three"} do
		S.last(order);stand(at("Leaf")+V(0,0,60));stand(at("Leaf")+V(0,0,5));assert(up()=="model" and hub.model.id=="Leaf","near him, « "..up().." »")
		press("M");run(.1);assert(up()=="model","M goes through");press("D");run(.1);assert(up()=="model" and hub.model.id~="Leaf","the next one does not come");press("A");run(.1)
		local n=#sent;press(k);run(.2);assert(up()=="" and sends(n)=="",k.." is not « later »: « "..up().." » "..sends(n))
		run(1);assert(up()=="","he begins again at once")
	end end
	S.last(false);S.keys();stand(at("Leaf")+V(0,0,60));stand(at("Leaf")+V(0,0,5));press("Tab");run(.3);assert(up()=="controls","« "..up().." »");press("Tab");run(.6);assert(up()=="model" and hub.model.id=="Leaf","the controls took him away")
	assert(#warned==0,warned[1])
end)
test("he chooses him: the server gives his kit, the page asks for his first duel, and it begins with nothing over it",function()
	local n=#sent;press("E");run(.3);assert(sends(n)=="ChooseStarter" and S.now().kits.starter=="Leaf" and up()=="model" and hub.model.chosen,"« "..up().." » "..sends(n))
	press("Three");run(.3);assert(up()=="");hub:showCard("Leaf");run(.3);assert(up()=="model","his own does not speak to him again")
	n=#sent;press("E");run(.3);assert(sends(n)=="First" and S.now().phase=="Duel","no duel: "..sends(n));assert(up()=="" and H.load("Client/PageKit").top()==nil,"over the duel: « "..up().." »")
	assert(#warned==0,warned[1])
end)
test("he fights it, the computer in his corner, the lesson beside him: won, its card pays him, N and he is in the street, nothing left over it",function()
	local s=server.sessions[who];assert(s.coach~=nil,"no lesson beside him");asks("lesson");assert(ui.lobbyPanel.invite==nil,"he is asked in the middle of his lesson")
	local function weak(d) if s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>60 then s.bot.health=60 end;return d.phase~="Duel" end
	assert(S.play(300,true,weak)<300 and S.now().phase=="Result" and S.now().winner=="PlayerFighter","he does not win it");S.play(4.5,true)
	assert(ui.ending.root.Visible and ui.ending.items[1].word.Text=="+180","his first win pays "..ui.ending.items[1].word.Text)
	local n=#sent;press("N");S.play(2);assert(sends(n)=="Selection" and S.now().phase=="Selection" and up()=="","« "..up().." » "..sends(n))
	assert(S.now().kits.starter=="Leaf" and not S.now().kits.needStarter);assert(#warned==0,warned[1])
end)
test("nobody asks him for a duel while he is on his way in, nor in his first one; once it is over, they can",function()
	local L,other=S.lobby,S.other
	local function state() return L:stateOf(L.players[who.UserId]) end
	-- (what the tests before this one saw at each step)
	for step,said in seen do assert(said=="arriving",step..": « "..said.." »") end
	assert(seen.gate and seen.host and seen.asked and seen.lesson,"a step was not looked at")
	S.wait(12);assert(state()=="free",state());other.ask("challenge",{to=who.UserId});S.play(.6,true);assert(ui.lobbyPanel.invite~=nil,"nobody can ask him any more");assert(#warned==0,warned[1])
end)
assert(passed==7)
print("NinjaDuel his first steps: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
