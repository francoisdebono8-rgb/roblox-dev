-- (27/12) The village with a pad and nothing else (François will try it on a PlayStation): the real client and the real server
-- (tests/VillageStage), the pad's own cursor (GuiService.SelectedObject) held by Client/PadFocus and PadPages as Client/Main does.
-- A new player's first minutes, then each page: something of that page is chosen as it opens, the stick reaches every button, B
-- goes back, and nothing that is gone stays chosen. The first time, back from the settings the pad held a line that was not there.
local S=require("./VillageStage")({new=true,pad=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,GS=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.guiService
local press,run,sends,buttons=S.press,S.run,S.sends,S.buttons
local V=require("@lune/roblox").Vector3.new
local Talk=H.load("Client/TalkInk")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function up()
	local on={};local function add(name,is) if is then table.insert(on,name) end end
	add(S.up(),S.up()~="");add("creation",ui.creator:shown());add("talk",Talk.on());add("card",hub.card.Visible)
	return table.concat(on," + ")
end
local function name(o) if o==nil then return "nothing" end;local t={};local p=o;for _=1,3 do if p and p:IsA("GuiObject") then table.insert(t,1,p.Name);p=p.Parent end end;return table.concat(t,"/") end
local Focus=H.load("Client/PadFocus")
-- (a page moves by itself under the pad, its own listener: nothing is chosen there)
local ITSELF={techniques=true,model=true,talk=true}
local function held()
	local o=GS.SelectedObject;local at=up()
	if at=="" or ITSELF[at] then assert(o==nil or Focus.alive(o),"on « "..at.." » the pad holds « "..name(o).." », which is not there") return end
	assert(o and Focus.alive(o),"on « "..at.." » the pad stands on « "..name(o).." »"..(if o then ", which is not there" else ""))
	local seen={[o]=true};local q={o}
	while #q>0 do local x=table.remove(q);for _,way in {"Left","Right","Up","Down"} do local b=S.beside(x,way);if b and not seen[b] then seen[b]=true;table.insert(q,b) end end end
	local root=o;while root.Parent and root.Parent:IsA("GuiObject") do root=root.Parent end
	for _,b in buttons() do if b.Selectable and b:IsDescendantOf(root) then assert(seen[b],"on « "..at.." » the stick never reaches « "..name(b).." »") end end
end
local function street() assert(up()=="" and S.now().phase=="Selection","« "..up().." »");assert(GS.SelectedObject==nil,"in the street A is for « "..name(GS.SelectedObject).." », not for his jump") end
local function quiet() assert(#warned==0,warned[1]) end

test("his first minutes: he makes his ninja, hears the host, chooses, fights, and is in the street, A for the red and B to go back",function()
	S.pad();server:selection(who);run(1.5);assert(up()=="creation","« "..up().." »");held()
	local was=ui.creator.picks.hair;press("DPadRight");run(.3);local tab=ui.creator.leaf.tab;press("ButtonR1");run(.3);assert(ui.creator.picks.hair~=was or ui.creator.leaf.tab~=tab,"the pad changes nothing of him")
	press("ButtonA");run(1);assert(sends(0)=="Create" and up()=="talk",sends(0).." « "..up().." »")
	for _=1,20 do if up()=="" then break end;press("ButtonA");run(.4) end;run(.5);street()
	S.stand(S.at("Leaf")+V(0,0,60));S.stand(S.at("Leaf")+V(0,0,5));assert(up()=="model","« "..up().." »");held();press("ButtonB");run(.5);street()
	S.stand(S.at("Leaf")+V(0,0,60));S.stand(S.at("Leaf")+V(0,0,5));local n=#sent;press("ButtonA");run(.6);assert(sends(n)=="ChooseStarter",sends(n));press("ButtonA");run(.6);assert(sends(n)=="ChooseStarter, First" and S.now().phase=="Duel",sends(n))
	local s=server.sessions[who]
	local function weak(d) if s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return d.phase~="Duel" end
	run(.4);assert(GS.SelectedObject==nil or Focus.alive(GS.SelectedObject),"in the duel the pad holds « "..name(GS.SelectedObject).." »")
	S.play(300,true,weak);S.play(4.5,true);n=#sent;assert(GS.SelectedObject==ui.rematchButton,"the card starts on « "..name(GS.SelectedObject).." »");press("ButtonA");S.play(1,true);assert(sends(n)=="Rematch" and S.now().phase=="Duel",sends(n))
	S.play(300,true,weak);S.play(4.5,true);n=#sent;press("ButtonB");S.play(1.5);assert(sends(n)=="Selection",sends(n));street();quiet()
end)
-- each page: how the pad opens it from the menu, and where B leads, press by press
local PAGES={
	{"path","duels",{},{"menu",""}},
	{"duels","duels",{"ButtonY"},{"path","menu",""}},
	{"duels","duels",{"ButtonY","ButtonR1","ButtonR1"},{"path","menu",""}},
	{"duels","duels",{"ButtonY","ButtonL1"},{"path","menu",""}},
	{"duels","duels",{"ButtonY","ButtonR1"},{"path","menu",""}},
	-- (31/12) « Tournament » leads to its own page: up to the words, along them, A
	{"entry","duels",{"ButtonY","DPadUp","DPadUp","DPadLeft","ButtonA"},{"menu",""}},
	{"techniques","techniques",{},{"menu",""}},
	{"map","map",{},{"menu",""}},
	{"market","shop",{},{"menu",""}},
	{"market","shop",{"ButtonR1"},{"menu",""}},
	{"settings","settings",{},{"menu",""}},
	{"controls","settings",{"ButtonX"},{"settings","menu",""}},
}
test("each page: the pad stands on something of it, the stick reaches every button, B goes back to the street, nothing gone stays chosen",function()
	S.stand(S.at("Leaf")+V(0,0,90));street()
	for _,q in PAGES do
		press("DPadDown");run(.6);assert(up()=="menu","« "..up().." »");held()
		-- (the arrows to the word, as he does)
		local cell=hub.ink.menu4.cells[q[2]].b
		for _,way in {"Right","Right","Down","Left","Left","Up"} do if GS.SelectedObject==cell then break end;press("DPad"..way);run(.2) end
		assert(GS.SelectedObject==cell and hub.ink.menu4.selected==q[2],"the arrows do not reach « "..q[2].." »: « "..name(GS.SelectedObject).." »")
		press("ButtonA");run(.8);for _,k in q[3] do press(k);run(.6) end
		assert(up()==q[1],q[2].." "..table.concat(q[3]," ").." opens « "..up().." »");held()
		for i,to in q[4] do press("ButtonB");run(.8);assert(up()==to,"B, "..i..", from « "..q[1].." » leads to « "..up().." »");if to=="" then street() else held() end end
		quiet()
	end
	for _,id in {"Leaf","Proctor"} do hub:showCard(id);run(.6);assert(up()=="model",id..": « "..up().." »");held();press("ButtonB");run(.6);street() end;quiet()
end)
assert(passed==2)
print("NinjaDuel the village with a pad: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
