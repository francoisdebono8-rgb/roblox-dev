-- (27/12) Whole duels with the DESIGN's screens on, the real client and the real server together (tests/VillageStage), the
-- computer in both corners, his keys between them: the street, the fight, its card, a new rank, the next rival, a tournament
-- to its host. What was wrong the first time it was played: the card counted his Ryō from the street (a look « 940 to go » when
-- it was 700), offered « fight again » against a host who fights once a week, wrote « The ōtsutsuki », and heard no key.
local S=require("./VillageStage")({})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,P=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.Progression
local press,run,up,sends,play,menu=S.press,S.run,S.up,S.sends,S.play,S.menu
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function phase() return S.now().phase end
local function over(d) return d.phase~="Duel" end
local function words(root)
	local said={}
	local function go(o) if o.Visible==false then return end;if (o.ClassName=="TextLabel" or o.ClassName=="TextButton") and o.Text~="" and o.TextTransparency<1 then table.insert(said,o.Text) end;for _,c in o:GetChildren() do if c:IsA("GuiObject") then go(c) end end end
	go(root);return table.concat(said," | ")
end
local function card() return words(ui.ending.root) end
local function quiet() assert(#warned==0,warned[1]) end
-- the fight, to its end; then the card, still. (the other has little left from the start: he wins, and it is short; the whole
-- ones are the first test's)
local function weak(d) local s=server.sessions[who];if s and s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return over(d) end
local function fight() assert(phase()=="Duel" and up()=="","no fight to see: "..phase().." « "..up().." »");assert(play(420,true,weak)<420,"it never ends");assert(phase()=="Result");play(4.5,true);assert(S.now().winner=="PlayerFighter","the computer lost: the test has nothing to say") end
local function purse() return P.view(who).ryo end

test("a duel from the street: nothing over it; the card, Enter for another, N for the street; his keys are not heard while he fights nor as the card falls",function()
	server:start(who,"Lion","Leaf",nil,{level="easy"});run(.1);play(1,true)
	local n=#sent;for _,k in {"Return","B","N","ButtonB"} do press(k);run(.1) end;assert(sends(n)=="" and phase()=="Duel","a key of the card in the fight: "..sends(n))
	assert(play(420,true,over)<420);run(.1);for _,k in {"Return","B","N"} do press(k) end;assert(sends(n)=="","as it falls: "..sends(n));play(3,true)
	local had=purse();local said=card();assert(string.find(said,"Fight again",1,true) and string.find(said,"Back to the village",1,true),said)
	press("Return");play(.5,true);assert(sends(n)=="Rematch" and phase()=="Duel","Enter: "..sends(n));quiet()
	assert(play(420,true,over)<420);play(4.5,true);n=#sent;press("N");play(1);assert(sends(n)=="Selection" and S.village(),"N: "..sends(n).." « "..up().." »");assert(purse()>had);quiet()
end)
test("a rival of the path: the rank he gains has its page first; Enter goes on, Enter again is the next rival; over the card, the controls keep their keys",function()
	-- (31/12) the rivals' ratings move a little every week (Rivals.drift): in the last week of the year a win gave a point too few for
	-- his new rank. Five points from it, any win gives it.
	P.handles[who].data.ranked.rating=1095
	S.home();S.wait(3);menu("duels");local n=#sent;press("Return");play(1,true);assert(sends(n)=="Rival");fight()
	local pass=ui.ending.passage;assert(pass and pass.shown and not ui.ending.root.Visible,"his new rank has no page")
	n=#sent;press("Return");run(.1);assert(not pass.shown and ui.ending.root.Visible and sends(n)=="","Enter on the new rank: "..sends(n))
	local said=card();assert(string.find(said,"Next: ",1,true),said)
	-- (Roblox does not say who hears a key first: both ways)
	for _,order in {false,true} do for _,k in {"N","B","Tab"} do S.last(order);press("Tab");run(.5);assert(up()=="controls","« "..up().." »");press(k);run(.4);assert(up()=="" and sends(n)=="" and phase()=="Result","the card heard a key of the controls, "..k..": "..sends(n).." « "..up().." »") end end
	S.last(false);press("Return");play(1,true);assert(sends(n)=="Rival" and phase()=="Duel",sends(n));fight();if pass.shown then press("Return");run(.1) end
	n=#sent;press("B");play(1);assert(sends(n)=="Selection" and S.village(),"B: "..sends(n).." « "..up().." »");quiet()
end)
test("a tournament to its host: each card counts from what he has now; the host is named; beaten, he is not fought again this week",function()
	S.home();S.wait(3);menu("duels");press("Q");run(.2);ui.duelBoard:goTo("cup");run(.1)
	for _,o in ui.duelBoard.root:GetDescendants() do if o.ClassName=="TextButton" and o.Text=="CHOOSE YOUR TECHNIQUES FIRST" then o.Activated:Fire();o.MouseButton1Click:Fire();break end end
	run(.2);assert(up()=="entry","« "..up().." »");press("Return");play(2);assert(phase()=="Bracket" and up()=="bracket","« "..up().." »")
	local price=nil;for _,item in H.load("Shared/Shop").Items do if item.name=="Shadow Veil" or item.title=="Shadow Veil" then price=item.price end end
	local counted=0
	for _=1,3 do
		press("Return");play(1,true);fight()
		local left=string.match(card(),"Shadow Veil: (%d+) Ryō to go");if left then counted+=1;assert(tonumber(left)+purse()==(price or tonumber(left)+purse()),string.format("« %s to go », he has %d of %s",left,purse(),tostring(price)));price=price or tonumber(left)+purse() end
		press("Return");play(2,true);assert(up()=="bracket","« "..up().." » "..phase())
	end
	assert(counted>=2,"no card says how far the look is");assert(phase()=="Champion",phase());quiet()
	press("Return");play(1,true);fight()
	local said=card();assert(string.find(said,"The Ōtsutsuki: “",1,true),said);assert(not string.find(said,"Fight again",1,true) and string.find(said,"Back to the village",1,true),"again: "..said)
	local n=#sent;press("Return");play(1);assert(sends(n)=="Selection" and S.village(),"Enter: "..sends(n).." « "..up().." »");quiet()
end)
assert(passed==3)
print("NinjaDuel whole duels in the village: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
