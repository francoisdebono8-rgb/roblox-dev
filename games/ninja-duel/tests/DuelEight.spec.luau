-- (31/12, the DESIGN) « The eight » in the duels (Client/DuelEight), and « Tournament » which leads to its own page: the real client
-- and the real server (tests/VillageStage). Who hangs there and what is said of each, keys, pad and finger, the red that shows
-- where he stands, the word beside it, a player who has no kit yet or owes his first duel, how it fits in every window; the week
-- he has won, the host. How it looks: ND_UI_ONGLET=rivals python3 tools/ui/dessine.py duels@1600x900, and Studio.
local S=require("./VillageStage")({})
local H,Gui=S.H,S.Gui
local roblox=require("@lune/roblox")
local hub,ui,sent,warned=S.hub,S.ui,S.sent,S.warned
local press,run,up,sends,home=S.press,S.run,S.up,S.sends,S.home
local Roster=H.load("Shared/BetaRoster")
local KitTexts=H.load("Shared/KitTexts")
local HubMap=H.load("Shared/HubMap")
local E=H.load("Client/DuelEight")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function quiet() assert(#warned==0,warned[1]) end
local function part() return ui.duelBoard.leaf.part end
local function open(kits) home();S.wait(3);if kits then ui.duelBoard:show(kits,"rivals") else hub:openBoard("rivals") end;run(1.4);assert(up()=="duels" and ui.duelBoard.leaf.tab=="rivals","« "..up().." »");return part() end
local function copy(t) if type(t)~="table" then return t end;local out={};for k,v in t do out[k]=copy(v) end;return out end
local function text(t) return {x=t.AbsolutePosition.X,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y} end
local function crossed(a,b) return a.x<b.x+b.w-1 and b.x<a.x+a.w-1 and a.y<b.y+b.h-1 and b.y<a.y+a.h-1 end

test("the eight hang there, four and four, each with his name and where he stands; nothing of the page before",function()
	local p=open()
	assert(#Roster==8 and #p.plates==8)
	for i,id in Roster do
		local q=p.plates[i];assert(q.box.Visible and q.id==id and q.told.place=="In the street" and q.head.of.master==id,id)
		local said={};for _,r in q.rows do if r.Visible then table.insert(said,r.Text) end end;assert(string.upper(table.concat(said," "))==string.upper(KitTexts.name(id)),table.concat(said," "))
		assert(math.abs(q.box.Position.Y.Offset-(if i<=4 then 238 else 512))<1,id.." is not on his rail")
	end
	assert(p.line.Text=="None of the eight beaten yet",p.line.Text);assert(next(S.old())==nil,"in the old letters: "..tostring(next(S.old())))
	-- those he has beaten say so
	local k=copy(S.now().kits);k.challenges8={beaten={Lion=true,Sand=true,Flashstep=true},count=3,need=8,order=Roster}
	p=open(k);assert(p.line.Text=="Three of the eight beaten",p.line.Text)
	for i,id in Roster do local b=k.challenges8.beaten[id]==true;assert((p.plates[i].told.place=="Beaten")==b and p.plates[i].mine.Visible==b,id) end
	for n,want in {[0]="None of the eight beaten yet",[1]="One of the eight beaten",[7]="Seven of the eight beaten",[8]="All eight beaten"} do local st={};for i,id in Roster do st[id]=if i<=n then "beaten" else "unmet" end;assert(E.count(st)==want) end
	quiet()
end)
test("the arrows go from one to another, along a rail and down to the other; what is told is his; he is there, in his own body",function()
	local p=open()
	local function at() return table.find(Roster,p.pick) end
	while at()>1 do press(if at()>4 then "Up" else "Left");run(.1) end
	local seen={}
	for _,k in {"Left","Right","Right","Right","Right","Down","Down","Left","Left","Left","Up"} do
		local before=at();press(k);run(.9)
		local want=before+(if k=="Left" and (before-1)%4>0 then -1 elseif k=="Right" and (before-1)%4<3 then 1 elseif k=="Down" and before<=4 then 4 elseif k=="Up" and before>4 then -4 else 0)
		assert(at()==want,k.." from "..before.." leads to "..at())
		local id=p.pick;seen[id]=true
		assert(p.about_.id==id and p.cap.gui.Visible and #p.about_.words>0 and #p.about_.words<=2*24 and p.words[3]==nil,id)
		local both=p.words[1].Text..(if p.words[2].Visible then " "..p.words[2].Text else "");assert(string.find(HubMap.Masters[id].line,(string.gsub(string.gsub(both,"[“”]",""),"%p","%%%0"))),"he does not say that: "..both)
		assert(p.bodies[id] and p.bodies[id].body and p.bodies[id].holder.Visible,id.." is not there");for other,b in p.bodies do assert(other==id or not b.holder.Visible,"two of them") end
		for i,q in p.plates do assert((q.big.x>.5)==(Roster[i]==id),"the one he looks at is not the one that comes forward") end
	end
	local n=0;for _ in seen do n+=1 end;assert(n==8,n.." of the eight");quiet()
	-- a finger, a mouse: his name
	S.tap(p.plates[7].button);run(.4);assert(p.pick==Roster[7]);S.keys()
end)
test("the red shows where he stands: the map comes, his place ringed; the round one rings it until he is there",function()
	local map=hub.map
	for _,id in {"Copycat","Mirage"} do
		local p=open();p:choose(id);run(.3);assert(p.goWord.Text=="Show me where he is",p.goWord.Text)
		local n=#sent;press("Return");run(.5);assert(up()=="map" and sends(n)=="","« "..up().." » "..sends(n))
		local spot=H.load("Client/MiniMap").homeOf(id);assert(spot and map.seekRing.Visible and map.seekRing.Position==map.bigSeals[spot].Position and map.bigSeals[spot].Visible,id.." is not ringed on the map")
		press("B");run(.4);assert(up()=="","« "..up().." »")
		hub:refreshHud(HubMap.Origin);assert(map.goalId==spot and hub.sought.id==id,"the round map does not say where he is: "..tostring(map.goalId))
		hub:refreshHud(HubMap.Origin+HubMap.Masters[id].at+roblox.Vector3.new(6,0,6));assert(hub.sought==nil and not map.seekRing.Visible,"he is there, and it is still said")
	end
	-- he talks to him: he has found him
	local p=open();p:choose("Sand");press("Return");run(.4);press("B");run(.3);assert(hub.sought);hub:showCard("Sand");run(.3);assert(hub.sought==nil);press("B");run(.6);quiet()
end)
test("beside it, one word: his kit tried; one of his own kits is taken there and the page says it; the one he has: training with it",function()
	local p=open();p:choose("Copycat");run(.3);assert(p.other=="Try his kit" and ui.duelBoard.leaf.otherWord.Text=="Try his kit",tostring(p.other))
	local n=#sent;press("Q");run(.5);local asked=nil;for i=n+1,#sent do if sent[i].action=="Tutorial" then asked=sent[i] end end
	assert(asked and asked.player=="Copycat" and S.now().phase=="Duel",sends(n))
	-- one more kit is his
	local more=H.load("Shared/MastersView").leadsTo("Lion")[1]
	home();S.wait(3);assert(S.Progression.run(S.who,"learnKit",{fighter=more,via="master"}));S.server:kitsLoaded(S.who);run(.5);assert(S.now().kits.owned[more] and S.now().kits.selected=="Lion")
	p=open();p:choose(more);run(.3);assert(p.other=="Make it my kit" and string.find(p.stakes[1].Text,"His kit is yours, level",1,true),tostring(p.other).." "..p.stakes[1].Text)
	n=#sent;press("Q");run(.6);assert(sends(n)=="SelectKit" and S.now().kits.selected==more and up()=="duels" and p.pick==more and p.other=="Train with your kit",sends(n).." "..tostring(S.now().kits.selected).." "..up().." "..tostring(p.other))
	p:choose("Lion");run(.3);assert(p.other=="Make it my kit");S.wait(3);press("Q");run(.6);assert(S.now().kits.selected=="Lion");home();quiet()
end)
test("no kit yet: he is sent to one of the three at the gate; his first duel still to fight: it is the red one",function()
	local k=copy(S.now().kits);k.needStarter=true;k.owned={};k.selected=nil;k.starter=nil;k.masters={};k.challenges8=nil
	-- (from the menu, with no word asked)
	home();ui.duelBoard:show(k);run(1.2);assert(up()=="duels" and ui.duelBoard.leaf.tab=="rivals","« "..up().." »")
	local p=part();assert(H.load("Shared/Masters").isStarter(p.pick) and p.goWord.Text=="Show me where he is" and p.other==nil and not ui.duelBoard.leaf.otherWord.Visible,tostring(p.pick).." "..tostring(p.other))
	assert(p.stakes[1].Text=="He waits for you at the gate",p.stakes[1].Text);p:choose("Copycat");run(.2);assert(p.stakes[1].Text=="First, one of the three at the gate",p.stakes[1].Text)
	-- « Tournament » without a kit: the same, and it is said why
	ui.duelBoard.leaf:turnTo("cup");run(.4);assert(up()=="duels" and ui.duelBoard.leaf.tab=="rivals" and string.find(part().under.Text,"Choose your inspiration first",1,true),up().." "..part().under.Text)
	-- (the gate, for one of the three)
	local was=hub.kits;hub.kits=k;p:choose("Leaf");press("Return");run(.4);assert(up()=="map" and hub.sought.spot=="Gate",tostring(hub.sought and hub.sought.spot));press("B");run(.3)
	hub:refreshHud(HubMap.Origin+HubMap.Welcome.Leaf.at);assert(hub.sought==nil);hub.kits=was
	-- the first duel
	k=copy(S.now().kits);k.starter="Lion";k.selected="Lion";k.owned={Lion=true};k.mastery={Lion=0};k.trees={}
	assert(H.load("Shared/MastersView").firstDuel(k)=="Lion");home();ui.duelBoard:show(k);run(1.2);p=part();local rival=H.load("Shared/FirstMinute").rival("Lion")
	assert(ui.duelBoard.leaf.tab=="rivals" and p.pick==rival and p.goWord.Text=="Your first duel",tostring(p.pick).." "..p.goWord.Text)
	S.wait(3);local n=#sent;press("Return");run(.4);assert(sends(n)=="First",sends(n));home();quiet()
end)
test("« Tournament »: what he takes into it, from the word and from the menu; the week he has won, its host; a pad passes over the word",function()
	home();hub:openBoard("ladder");run(1);ui.duelBoard.leaf:turnTo("cup");run(.6);assert(up()=="entry" and next(S.old())==nil,up().." "..tostring(next(S.old())));home()
	hub:openCup();run(.6);assert(up()=="entry",up());home()
	hub:openBoard("players");run(.8);local leaf=ui.duelBoard.leaf;leaf:turn(1);run(.4);assert(leaf.tab=="ranks",leaf.tab);leaf:turn(1);run(.3);assert(leaf.tab=="ladder");leaf:turn(-1);run(.3);leaf:turn(-1);run(.3);assert(leaf.tab=="players");leaf:turn(-1);run(.3);assert(leaf.tab=="rivals",leaf.tab)
	home();local k=copy(S.now().kits);k.story=k.story or {};k.story.next={kind="final"};local was=hub.kits;hub.kits=k;hub:openBoard("cup");run(.8)
	assert(up()=="model" and hub.model:single()=="Host" and hub.model.name.Text=="The Ōtsutsuki",up().." "..hub.model.name.Text)
	local rows={};for _,r in hub.model.three.rows do if r.q then table.insert(rows,r.title.Text) end end;assert(table.concat(rows," | ")=="Face him | Later",table.concat(rows," | "))
	local n=#sent;press("E");run(.5);assert(sends(n)=="StoryFinal",sends(n));hub.kits=was;home();quiet()
end)
test("in every window: each linen in the glass, no name on where he stands, nothing told over something else, a finger's width",function()
	local was,cam=Gui.view,H.envBase.workspace.CurrentCamera
	local old=cam.ViewportSize
	local k=copy(S.now().kits);k.challenges8={beaten={Lion=true,Leaf=true,Sand=true},count=3,need=8,order=Roster};k.owned={Lion=true,Leaf=true}
	for _,s in {{1600,900},{1920,1080},{1280,720},{1024,768},{2560,1080},{844,390},{932,430},{667,375}} do
		local w,h=s[1],s[2];Gui.view={X=w,Y=h};cam.ViewportSize=roblox.Vector2.new(w,h);if h<560 then S.finger() else S.keys() end
		for _,id in Roster do
			ui.duelBoard:show(k,"rivals");run(.1);local p=part();p:choose(id);run(1.6)
			local what=w.." x "..h..", "..id
			for i,q in p.plates do
				local b=Gui.box(q.button);assert(b.x>=-1 and b.x+b.w<w and b.y>=0 and b.w>=44,what..": the linen of "..Roster[i])
				local place=text(q.place);assert(q.place.TextSize>=13)
				for _,r in q.rows do if r.Visible then local t=text(r);t.x=b.x;place.x=b.x;assert(r.TextSize>=13 and t.y+t.h*.86<=place.y+place.h*.2,what..": « "..r.Text.." » is on « "..q.place.Text.." », "..(t.y+t.h).." "..place.y) end end
			end
			local line,under=text(p.line),text(p.under);local low=0;for _,q in p.plates do local b=Gui.box(q.button);low=math.max(low,b.y+b.h) end
			assert(line.y>=low-h*.012,what..": the linen is on what is written under it: "..low.." "..line.y);assert(not crossed(line,under),what..": two lines on one another")
			if p.look.Visible then local l=text(p.look);assert(not crossed(l,line) and not crossed(l,under),what..": « "..p.look.Text.." » is on something") end
			for _,t in {p.stakes[1],p.words[1],p.words[2]} do if t.Visible then local q=text(t);assert(q.x+q.w<=w-4 and t.TextSize>=13,what..": « "..t.Text.." » runs out: "..q.x+q.w) end end
			local go=Gui.box(p.button);assert(go.h>=44 and go.x+go.w<=w+2,what);local g=text(p.goWord);assert(p.goWord.TextBounds.X<go.w*.95,what..": the red is too short for « "..p.goWord.Text.." »")
			assert(not crossed(text(p.stakes[1]),go) or text(p.stakes[1]).y+text(p.stakes[1]).h*.8<go.y+go.h*.25,what..": what he asks is on the red")
			ui.duelBoard:hide();run(.1)
		end
	end
	Gui.view=was;cam.ViewportSize=old;S.keys();home();quiet()
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
assert(passed==7)
print("NinjaDuel the eight, and the way to the tournament: "..passed.." PASS (the real client and the real server, headless)")
