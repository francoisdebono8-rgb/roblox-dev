-- (27/12) Two real players who were on two servers: each has said yes on his own, both are sent to a server made for their duel
-- (Server/Lobby). The real client of one and that server's real rules (tests/VillageStage, duel=true): he is there first, the
-- other comes, they choose, fight, fight again, and each goes home. What was wrong the first time: the choice took all eight
-- fighters for his (who is his was only told in the street), and sending him home spoke of a « lobby ».
local S=require("./VillageStage")({two=true,duel=true})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,P,other,lobby=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.Progression,S.other,S.lobby
local press,run,up,sends,play=S.press,S.run,S.up,S.sends,S.play
local Say=H.load("Client/Say")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local function phase() return S.now().phase end
local function quiet() assert(#warned==0,warned[1]) end
local function said() return if Say.box and Say.box.Visible and Say.now then Say.text.Text else nil end
local function words(root)
	local out={}
	local function go(o) if o.Visible==false then return end;if (o.ClassName=="TextLabel" or o.ClassName=="TextButton") and o.Text~="" and o.TextTransparency<1 then table.insert(out,o.Text) end;for _,c in o:GetChildren() do if c:IsA("GuiObject") then go(c) end end end
	go(root);return table.concat(out," | ")
end
local function weak(d) local s=server.sessions[who];local q=s and s.online and s.online.duel;if q and q.phase=="Duel" and not q.finishing then for _,seat in q.seats do if seat.player~=who and seat.actor and seat.actor.health>30 then seat.actor.health=30 end end end;return d.phase~="Duel" end

test("he is there first: he waits; B or N sends him home; the other never comes: he is told, and goes home",function()
	for _,k in {"B","N"} do
		Say.clear();S.arrives();play(.6,true);assert(phase()=="Queue" and not ui.queue.Visible and ui.waitNight.Visible and said()=="Waiting for your opponent" and next(S.old())==nil,phase().." « "..tostring(said()).." » "..tostring(next(S.old())))
		table.clear(S.sentTo);S.wait(1);local n=#sent;press(k);play(.4,true);assert(sends(n)=="Cancel" and S.left(who)=="home",k..": "..sends(n).." "..tostring(S.left(who)));assert(said()=="Back to the village",tostring(said()))
	end
	S.arrives();table.clear(S.sentTo);play(.5,true);S.wait(46);play(1,true);assert(S.left(who)=="home" and string.find(tostring(said()),"never came",1,true),tostring(S.left(who)).." "..tostring(said()));quiet()
	-- (that server is over; the next test has a new one)
	lobby.duel={arrived={},seated={},startedAt=lobby.svc.now()};lobby:loadDuel();table.clear(S.sentTo);Say.clear();play(.4,true)
end)
test("the other comes, his own profile still on its way: they choose; what is his is known as soon as it is there",function()
	S.arrives(function() other.arrives();play(.8,true);assert(phase()=="Pick" and other.now().phase=="Pick","they do not choose: "..phase()) end)
	play(1.2,true);assert(ui.kits and ui.kits.state=="ready" and ui.kits.owned.Lion and not ui.kits.owned.Leaf,"who is his is not told")
	local n=#sent;press("Right");play(.4,true);local t=words(ui.chooser.root);assert(string.find(t,"Not yours yet",1,true),"he may take someone who is not his: "..t);press("Return");play(.4,true);assert(sends(n)=="","he takes someone who is not his: "..sends(n))
	press("Left");play(.4,true);press("Return");play(.4,true);assert(sends(n)=="Confirm",sends(n));other.send("Confirm");play(1.4,true);assert(phase()=="Duel" and other.now().phase=="Duel");quiet()
end)
test("they fight, and again; N sends him home, the other is told, and goes home when he wants",function()
	assert(play(420,true,weak)<420);play(4.5,true);assert(S.now().winner=="PlayerFighter" and S.left(who)==nil)
	local n=#sent;press("Return");play(.4,true);assert(sends(n)=="Rematch",sends(n));other.send("Rematch");play(1.4,true);assert(phase()=="Duel");assert(play(420,true,weak)<420);play(4.5,true)
	if ui.ending.passage and ui.ending.passage.shown then press("Return");play(.4,true) end
	n=#sent;press("N");play(.6,true);assert(sends(n)=="Selection" and S.left(who)=="home" and said()=="Back to the village",sends(n).." "..tostring(S.left(who)).." "..tostring(said()))
	assert(other.now().phase=="Result" and other.now().online.opponentLeft and S.left(other.who)==nil,"the other is not told");other.send("Selection");play(.4,true);assert(S.left(other.who)=="home");quiet()
end)
assert(passed==3)
print("NinjaDuel two real players, a server for their duel: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
