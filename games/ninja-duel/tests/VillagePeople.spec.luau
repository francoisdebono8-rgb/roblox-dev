-- (27/12) Two real players in the same village: the real client of one, the real server and the lobby between them
-- (tests/VillageStage, two=true), the other's answers sent as his own screen would. What was wrong the first time: with someone
-- waiting for his answer, Enter in the menu, E to the one who was speaking to him, « fight again » on the card of a duel's end
-- took the duel as well; what is said at the foot of a page was written over its « Back »; the red said « They left » and did
-- nothing; the one who stayed won nothing when the other ran; someone still in the forest could be asked; and the two of them
-- fought as two masters of the village, each with a master's name over his life.
local S=require("./VillageStage")({two=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,P,other,lobby=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.Progression,S.other,S.lobby
local press,run,up,sends,play,menu=S.press,S.run,S.up,S.sends,S.play,S.menu
local Say,Invite=H.load("Client/Say"),H.load("Client/InviteInk")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function phase() return S.now().phase end
local function quiet() assert(#warned==0,warned[1]) end
local function words(root)
	local said={}
	local function go(o) if o.Visible==false then return end;if (o.ClassName=="TextLabel" or o.ClassName=="TextButton") and o.Text~="" and o.TextTransparency<1 then table.insert(said,o.Text) end;for _,c in o:GetChildren() do if c:IsA("GuiObject") then go(c) end end end
	go(root);return table.concat(said," | ")
end
-- all that is read on the screen, but what the village says
local function seen() local out={};for _,g in S.player:FindFirstChild("PlayerGui"):GetChildren() do if g.ClassName=="ScreenGui" and g.Enabled and not Say.OWN[g.Name] then for _,c in g:GetChildren() do if c:IsA("GuiObject") then table.insert(out,words(c)) end end end end;return table.concat(out," | ") end
local function said() return if Say.box and Say.box.Visible and Say.now then Say.text.Text else nil end
local function street() S.home();S.wait(12);play(.4,true) end
-- the other asks him; and takes it back
local function ask() other.ask("challenge",{to=1});play(.9,true);assert(ui.lobbyPanel.invite,"nobody asks him: "..tostring((other.told("status") or {}).text)) end
local function back() local rec=other.told("sent");if rec then other.ask("cancel",{id=rec.id}) end;play(.6,true);Say.clear();play(.4,true) end
local function duel() local s=server.sessions[who];return s and s.online and s.online.duel end
-- the one of that seat has little left: it is short
local function weak(seat) return function(d) local q=duel();local a=q and q.phase=="Duel" and not q.finishing and q.seats[seat].actor;if a and a.health>30 then a.health=30 end;return d.phase~="Duel" end end
local function seatOf(me) for i,seat in duel().seats do if (seat.player==who)==me then return i end end return 0 end
-- every word of the pages, and what is pressed there: nothing said may be over them
local function covers():string?
	local a,b=Gui.box(Say.text),Gui.box(Say.sign);local at={x=b.x,y=a.y,w=a.x+a.w-b.x,h=a.h}
	if Say.word.Visible then local w=Gui.box(Say.word);at.w=w.x+w.w-at.x end
	return S.over(at,Say.OWN)
end

test("he is asked in the street: E or Enter takes it, X or Backspace does not; the choice, for both",function()
	for _,q in {{"X",false},{"Backspace",false},{"E",true},{"Return",true}} do
		street();ask();assert(Invite.strip.Visible and Invite.yesKey.text.Text=="E","it is not on its linen")
		local n=#sent;press(q[1]);play(1.4,true);assert(sends(n)=="answer" and (phase()=="Pick")==q[2],q[1]..": "..sends(n).." "..phase())
		if q[2] then assert(other.now().phase=="Pick");n=#sent;press("B");play(.8,true);assert(sends(n)=="Cancel" and S.village() and other.now().notice=="OPPONENT LEFT","he leaves the choice: "..sends(n)) else assert(string.find((other.told("status") or {}).text or "","DECLINED",1,true)) end
	end
	-- he has not answered, and they meet another way: nothing is asked over their duel
	street();ask();S.send("Queue",{player="Lion"});other.send("Queue",{player="Leaf"});play(.6,true);assert(phase()=="Pick" and ui.lobbyPanel.invite==nil and not Invite.strip.Visible,"he is still asked: "..phase());S.send("Cancel");play(.8,true)
	quiet()
end)
test("with someone waiting for his answer, each page keeps its keys; what is said there is over no word and no button of it",function()
	local pages={menu={function() press("N") end,{"Return","B","N"}},path={function() menu("duels") end,{"B","Q","Return"}},techniques={function() menu("techniques") end,{"B","Return"}},market={function() menu("shop") end,{"B","Return"}},
		settings={function() ui.settings:show() end,{"B","Return"}},controls={function() press("Tab") end,{"Tab","Return"}},map={function() press("M") end,{"M","Return"}},players={function() menu("duels");press("Q");run(.2);ui.duelBoard:goTo("players") end,{"B","Down"}}}
	for name,q in pages do for _,k in q[2] do
		street();q[1]();play(1,true);assert(up()~="",name.." does not open");ask()
		assert(said()=="KibaPlays wants to fight you" and not Say.key.cap.Visible,name..": « "..tostring(said()).." »");assert(covers()==nil,name..": what is said is over "..tostring(covers()))
		local n=#sent;press(k);play(.5,true);assert(not string.find(sends(n),"answer",1,true) and phase()~="Pick",name..", "..k.." took the duel")
		if phase()=="Duel" then S.send("Selection");play(.5,true) end;back()
	end end
	quiet()
end)
test("someone speaks to him: E is « go on », and not yet the duel's a moment after his last word",function()
	local Talk=H.load("Client/TalkInk")
	for _,k in {"E","Return"} do
		street();assert(Talk.play({{who="Old Tekka",line="The gate opens at dawn."},{who="Old Tekka",line="Go on, then."}},function() end));play(1,true);ask()
		local n=#sent;assert(Invite.keys()==nil,"its key is written under someone's words")
		for _=1,8 do press(k);play(.2,true);if not Talk.on() then break end end;assert(not Talk.on());press(k);play(.3,true);assert(sends(n)=="",k.." took the duel: "..sends(n))
		play(1,true);assert(Invite.keys()=="E");press("E");play(1,true);assert(sends(n)=="answer" and phase()=="Pick",sends(n));press("B");play(.8,true)
	end
	quiet()
end)
test("in a fight Enter takes it; on the card of its end Enter is « fight again » and nothing else, B the street",function()
	local function easy(d) local s=server.sessions[who];if s and s.phase=="Duel" and s.bot and not s.finishing and s.bot.health>40 then s.bot.health=40 end;return d.phase~="Duel" end
	street();server:start(who,"Lion","Leaf",nil,{level="easy"});play(4,true);ask();assert(Say.key.cap.Visible and Say.key.text.Text=="Enter")
	local n=#sent;press("Return");play(1,true);assert(sends(n)=="answer" and phase()=="Pick",sends(n));press("B");play(.8,true)
	for _,q in {{"Return","Rematch"},{"B","Selection"}} do
		street();server:start(who,"Lion","Leaf",nil,{level="easy"});assert(play(420,true,easy)<420);play(4.5,true);ask()
		assert(said()=="KibaPlays wants to fight you" and not Say.key.cap.Visible,"the card shares its Enter");assert(covers()==nil,"over the card: "..tostring(covers()))
		n=#sent;press(q[1]);play(.5,true);assert(sends(n)==q[2],q[1]..": "..sends(n));back()
	end
	quiet()
end)
test("he asks, from the page of who is online: each answer is said once; out of the page the village says it",function()
	local function page() street();menu("duels");press("Q");run(.3);ui.duelBoard:goTo("players");play(1.4,true) end
	local function answers(yes) other.ask("answer",{id=other.told("invite").id,accept=yes});play(.8,true) end
	page();press("Return");play(.6,true);assert(string.find(seen(),"Waiting for an answer",1,true) and said()==nil,"said twice: "..tostring(said()))
	answers(false);assert(string.find(seen(),"KibaPlays said no",1,true) and said()==nil,"« no » is said twice: "..tostring(said()))
	page();press("Return");play(.6,true);press("Return");play(.6,true);assert((other.told("closed") or {}).text=="CHALLENGE CANCELLED","he cannot take it back")
	page();press("Return");play(.6,true);S.home();play(.5,true);assert(said()=="Asked KibaPlays for a duel. Waiting","in the street: "..tostring(said()));answers(false);assert(said()=="KibaPlays said no",tostring(said()))
	page();press("Return");play(.6,true);answers(true);assert(phase()=="Pick" and up()=="" and other.now().phase=="Pick","« "..up().." » "..phase());press("B");play(.8,true);quiet()
end)
test("a thief asks for his Ryō when the other one says yes: his page goes, 1, 2 and 3 are his again",function()
	street();S.lobby:request(who,{op="challenge",to=other.who.UserId,fighter="Lion"});play(.6,true);local invite=other.told("invite");assert(invite,"the other is not asked")
	S.hub:racket({id="Avenue",name="KAZU THE CROW",line="YOUR RYŌ OR A FIGHT",ask=30,purse=60,win=60,lose=40,ryo=500,seconds=8});play(.6,true);assert(S.hub:barred(),"no thief")
	other.ask("answer",{id=invite.id,accept=true});play(.8,true)
	assert(phase()=="Pick" and not S.hub:barred() and not string.find(string.upper(seen()),"KAZU",1,true),"the thief stays over the choice: "..seen());press("B");play(.8,true);quiet()
end)
test("whole duels between two: paid, again, and when the other goes Enter goes home; who runs from a fought duel loses it to the one who stays",function()
	local function fight() street();play(9,true);ask();press("E");play(1.5,true);press("Return");play(.4,true);other.send("Confirm");play(1.5,true);assert(phase()=="Duel" and other.now().phase=="Duel",phase()) end
	local function card() local pass=ui.ending.passage;if pass and pass.shown then press("Return");play(.4,true) end;return words(ui.ending.root) end
	local function people(where,text) assert(string.find(text,"KibaPlays",1,true) and not string.find(text,"The Hard Worker",1,true) and not string.find(text,"THE HARD WORKER",1,true),where..": "..text) end
	fight();local had=P.view(who).ryo;local mine=seatOf(false)
	-- (the poster's names are cut in Lame, a letter a piece: what it was given to write)
	assert(string.find(ui.poster.saidFor,"|FORGESTUDIO|KIBAPLAYS|THE AVENGER|THE HARD WORKER",1,true),"the duel opens on "..tostring(ui.poster.saidFor))
	play(4,true);people("the fight's screen",seen())
	assert(string.find(seen(),"ForgeStudio",1,true) and other.now().human.who=="KIBAPLAYS" and other.now().bot.who=="FORGESTUDIO",seen())
	assert(play(420,true,weak(mine))<420);play(4.5,true)
	assert(S.now().winner=="PlayerFighter" and other.now().winner=="AIFighter" and P.view(who).ryo>had and P.view(other.who).ryo>5000,"a duel between two pays nobody")
	local n=#sent;press("Return");play(.5,true);if sends(n)=="" then press("Return");play(.5,true) end;assert(sends(n)=="Rematch" and string.find(card(),"Waiting for them",1,true),sends(n).." "..card())
	other.send("Rematch");play(1.5,true);assert(phase()=="Duel");assert(play(420,true,weak(3-mine))<420);play(4.5,true);people("the card of a lost duel",card());assert(S.now().winner=="AIFighter");play(.4,true)
	-- the other goes back to the village: said, no red under it, and no key that does nothing
	other.send("Selection");play(1,true);assert(string.find(card(),"They left",1,true) and not ui.ending.go.Visible and ui:endButton()==ui.rosterButton,card())
	n=#sent;ui.rematchButton.MouseButton1Click:Fire();ui.rematchButton.Activated:Fire();play(.3,true);assert(sends(n)=="","a press on what is only said: "..sends(n))
	press("Return");play(.8,true);assert(sends(n)=="Selection" and S.village(),"Enter: "..sends(n));quiet()
	-- he runs: at once, his rank only; once a round is played, all that a win pays
	for _,late in {false,true} do
		fight();mine=seatOf(false);local v=P.view(who);local ryo,rating=v.ryo,v.ranked.rating
		if late then local w=weak(mine);assert(play(300,true,function(d) w(d);local q=duel();return q==nil or q.round>1 end)<300) end
		other.leaves();play(1.2,true);v=P.view(who);assert(phase()=="Result" and S.now().winner=="PlayerFighter" and v.ranked.rating>rating)
		local rank=S.now().progress.ranked;local paid=v.ryo-ryo-((rank and rank.purse) or 0);assert((paid>=60)==late,(if late then "after a round" else "at once")..": "..paid.." Ryō");play(3.5,true)
		assert(string.find(card(),"They ran. You win.",1,true),card());press("Return");play(.8,true);assert(S.village());quiet()
		if not late then other.comes() end
	end
end)
assert(passed==7)
print("NinjaDuel two real players in the village: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
