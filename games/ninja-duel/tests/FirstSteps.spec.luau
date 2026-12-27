-- (27/12) A brand new player's first minutes with the DESIGN's screens on, the real client and the real server together
-- (tests/VillageStage), with his keys: his ninja at the foot of the gate, the host who speaks, the one he wants to be like,
-- his first duel. Each page alone has its own test; here, what goes from one to the next, and what a key of the village does
-- meanwhile.
local S=require("./VillageStage")({new=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,player=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.player
local press,run,sends=S.press,S.run,S.sends
local roblox=require("@lune/roblox")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
-- the three who wait at the gate, where the village has them
local HubMap=H.load("Shared/HubMap")
local V=roblox.Vector3.new
local function at(id) return HubMap.Origin+HubMap.Welcome[id].at end
local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
for id in HubMap.Welcome do local m=S.body(id);m.Parent=masters;for _,p in m:GetChildren() do if p.ClassName=="Part" then p.Position=at(id);p.CFrame=roblox.CFrame.new(at(id)) end end end
H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then village else nil end
local root=player.Character:FindFirstChild("HumanoidRootPart");root.AssemblyLinearVelocity=roblox.Vector3.zero
local function stand(p) root.Position=p;root.CFrame=roblox.CFrame.new(p);run(1) end
local Talk=H.load("Client/TalkInk")
local function up()
	local on={};local function add(name,is) if is then table.insert(on,name) end end
	add(S.up(),S.up()~="");add("creation",ui.creator:shown());add("model",hub.model and hub.model:shown());add("card",hub.card.Visible);add("talk",Talk.on())
	return table.concat(on," + ")
end
local VILLAGE={"B","N","M","Escape","Backspace","ButtonB","DPadUp","DPadDown"}
local Forest=H.load("Server/Forest")
Forest.matches=server;Forest.state[who]={stage="create",at=0};who:SetAttribute("NinjaIntro","create")

test("at the foot of the gate he makes his ninja: no key of the village goes through; Enter, and Konoha has him as he chose",function()
	server:selection(who);run(1)
	assert(up()=="creation" and S.now().kits.needStarter==true,"the page does not come by itself: « "..up().." »")
	for _,order in {false,true} do for _,k in {"B","N","M","Tab","Escape","Backspace","ButtonB","DPadUp","DPadDown"} do S.last(order);press(k);run(.1);assert(up()=="creation" and sends(0)=="",k.." goes through: « "..up().." » "..sends(0)) end end
	S.last(false);S.keys()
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
	assert(up()=="talk","nobody speaks: « "..up().." »")
	for _,order in {false,true} do for _,k in {"B","N","M","DPadUp","DPadDown"} do S.last(order);press(k);run(.1);assert(up()=="talk",k.." goes through: « "..up().." »") end end
	S.last(false);S.keys()
	local n=#sent;for _=1,20 do if up()=="" then break end;press("E");run(.3) end
	assert(up()=="" and sends(n)=="StorySeen","he never stops: « "..up().." » "..sends(n));assert(#warned==0,warned[1])
end)
test("he has chosen nobody: he is asked from afar; near one, his page; B or N is « later », the controls give it back",function()
	run(1);assert(hub.model and hub.model.asking and up()=="","he is not asked")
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
	local s=server.sessions[who];assert(s.coach~=nil,"no lesson beside him")
	local function weak(d) if s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>60 then s.bot.health=60 end;return d.phase~="Duel" end
	assert(S.play(300,true,weak)<300 and S.now().phase=="Result" and S.now().winner=="PlayerFighter","he does not win it");S.play(4.5,true)
	assert(ui.ending.root.Visible and ui.ending.items[1].word.Text=="+180","his first win pays "..ui.ending.items[1].word.Text)
	local n=#sent;press("N");S.play(2);assert(sends(n)=="Selection" and S.now().phase=="Selection" and up()=="","« "..up().." » "..sends(n))
	assert(S.now().kits.starter=="Leaf" and not S.now().kits.needStarter);assert(#warned==0,warned[1])
end)
assert(passed==5)
print("NinjaDuel his first steps: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
