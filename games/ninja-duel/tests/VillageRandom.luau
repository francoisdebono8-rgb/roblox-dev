-- (27/12) A player who presses anything, for as long as one wants: the real client and the real server (tests/VillageStage), the
-- computer in his corner in the duels. Looked at after each press: an error or a warning, two pages one over the other, a page
-- over a duel, a pad that holds what is gone. Not one of the suite's: before an update, or after a new page.
--   lune run tests/VillageRandom.luau 12 keys 2000     a draw, his hands (keys, pad, phone; new-keys, new-pad, new-phone: a new
--   player, from the foot of the gate; old-keys, old-new-keys…: the public game's screens; two-keys, two-phone, old-two-keys…:
--   another player in the village, who asks, answers, fights, leaves and comes back as he likes), how many presses
-- What is wrong is said once, with the fourteen presses before it; the same draw gives the same game again.
local process=require("@lune/process");local args=process.args;if args[1]=="--" then args=table.move(args,2,#args,1,{}) end
local seed=tonumber(args[1] or "1");local mode=args[2] or "keys"
local old=string.sub(mode,1,4)=="old-";if old then mode=string.sub(mode,5) end
local new=string.sub(mode,1,4)=="new-";if new then mode=string.sub(mode,5) end
local two=string.sub(mode,1,4)=="two-";if two then mode=string.sub(mode,5) end
local S=require("./VillageStage")({phone=mode=="phone",pad=mode=="pad",new=if new then true else nil,old=old,two=two})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,sent,warned,GS=S.hub,S.ui,S.server,S.who,S.sent,S.warned,S.guiService
local press,run,up,sends,play,tap,buttons=S.press,S.run,S.up,S.sends,S.play,S.tap,S.buttons
local state=seed*7919+13
local function rand(n) state=(state*1103515245+12345)%2147483648;return (state//65536)%n+1 end
local KEYS={"Return","B","N","M","Q","E","X","Y","Tab","Up","Down","Left","Right","A","D","W","S","One","Two","Three","F","R","Space","Escape","Backspace"}
local PAD={"ButtonA","ButtonB","ButtonX","ButtonY","ButtonR1","ButtonL1","DPadUp","DPadDown","DPadLeft","DPadRight","ButtonA","ButtonB"}
local log={}
local w=0
local function name(o) local t={};local p=o;for _=1,4 do if p and p:IsA("GuiObject") then table.insert(t,1,p.Name);p=p.Parent end end;return table.concat(t,"/")..(if o.ClassName=="TextButton" and o.Text~="" then " « "..o.Text:sub(1,20).." »" else "") end
local function over() -- pages one over another, the controls apart
	local at=up();local n=0;for part in string.gmatch(at,"[^+]+") do local p=string.match(part,"^%s*(.-)%s*$");if p~="" and p~="controls" and p~="lobby" then n+=1 end end;return n>1 and not string.find(at,"path + duels",1,true) and at~="outfits + wardrobe" -- (the wardrobe is the outfits' own page)
end
local bad=0
local oldSeen={} -- (ND_LOOK=1: what is still in the letters of before)
local last={}
S.last(seed%2==0)
if mode=="pad" then S.pad() end
local V=require("@lune/roblox").Vector3.new
if new then server:selection(who);run(1) end
local steps=tonumber(args[3] or "900")
-- the other player: what he does next, of what he can where he is
local other,lobby=S.other,S.lobby
local done={}
local function his():string?
	local d=other.now()
	local function say(t) done[t]=(done[t] or 0)+1;table.insert(log,"    he "..t);return t end
	if other.gone then if rand(12)==1 then other.comes();return say("comes back") end return nil end
	if rand(150)==1 then other.leaves();return say("leaves the game") end
	if d.phase=="Pick" then local n=rand(6);if n<=3 then other.send("Confirm");return say("is ready") elseif n==4 then other.send("Pick",{player=({"Leaf","Lion","Sand"})[rand(3)]});return say("looks at another") elseif n==5 then other.send("Cancel");return say("leaves the choice") end return nil end
	if d.phase=="Result" then local n=rand(6);if n<=2 then other.send("Rematch");return say("wants another") elseif n==3 then other.send("Selection");return say("goes back to the village") end return nil end
	if d.phase=="Queue" then if rand(6)==1 then other.send("Cancel");return say("waits no more") end return nil end
	if d.phase~="Selection" then return nil end
	for id,rec in lobby.incoming do if rec.to==other.who.UserId and rand(3)==1 then local yes=rand(3)>1;other.ask("answer",{id=id,accept=yes});return say(if yes then "says yes" else "says no") end end
	for id,rec in lobby.outgoing do if rec.from==other.who.UserId and rand(12)==1 then other.ask("cancel",{id=id});return say("takes it back") end end
	local n=rand(20)
	if n<=5 then other.ask("challenge",{to=who.UserId});return say("asks") elseif n==6 then other.send("Queue",{player="Leaf"});return say("waits for anyone") elseif n==7 then local on=rand(4)==1;other.ask("dnd",{on=on});return say(if on then "wants peace" else "is there for all") end
	return nil
end
-- what must hold between them, whatever they do
local function amiss():string?
	local mine,theirs=server.sessions[who],server.sessions[other.who]
	local n=0;for _ in server.online.duels do n+=1 end
	local together=0;for _,s in {mine or false,theirs or false} do if s and s.online and s.online.kind=="duel" then together+=1;if s.online.duel.phase~=s.phase then return "a session is not where its duel is: "..s.phase.." "..s.online.duel.phase end end end
	if (n>0)~=(together>0) then return n.." duels, "..together.." in one" end
	local now=lobby.svc.now()
	for _,list in {lobby.outgoing,lobby.incoming} do for _,rec in list do
		if now>rec.expires+3 then return "a question that never ends" end
		if other.gone and (rec.from==other.who.UserId or rec.to==other.who.UserId) then return "a question of someone who has left" end
	end end
	for _,s in {mine or false,theirs or false} do if s and s.online and s.online.kind=="duel" then for _,rec in lobby.incoming do if rec.to==(if s==mine then who else other.who).UserId then return "he is asked in the middle of a duel between two" end end end end
	local panel=ui.lobbyPanel
	if panel.invite and mine and mine.online and mine.online.kind=="duel" then return "« wants to fight you » over their duel" end
	return nil
end
-- a rogue of the street (Server/Thugs, his page: Client/RacketPanel): he comes now and then, stops him, and has his answer or not
local Thugs=H.load("Server/Thugs")
local shared=setmetatable({FindFirstChild=function(_,n) return if n=="Racket" then {FireClient=function(_,to,r) if to==who then hub:racket(if type(r)=="table" then r else nil) end end} else nil end},{__index=H.envBase.game:GetService("ReplicatedStorage").NinjaDuel})
do
	-- (its own remote, without the rest of the village)
	local service,spawn=H.envBase.game.GetService,H.envBase.task.spawn
	H.envBase.game.GetService=function(self,n) return if n=="ReplicatedStorage" then {NinjaDuel=shared,WaitForChild=function() return shared end} else service(self,n) end
	H.envBase.task.spawn=function() end
	Thugs.start(Gui.new("Folder"),nil,server)
	H.envBase.game.GetService,H.envBase.task.spawn=service,spawn
	Thugs.fill=function() end
end
local met=0
local function rogue()
	local s=server.sessions[who]
	if s and s.phase=="Selection" and next(Thugs.live)==nil and rand(25)==1 then
		who.Character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then {Position=V(0,0,0)} else nil end}
		Thugs.live.Avenue={root={Position=V(0,0,0)},street={key="Avenue"},kit="Leaf",name="KAZU THE CROW"};Thugs.racked[who]=nil;met+=1
		table.insert(log,"    a rogue comes back beside him")
	end
	local ok,err=pcall(Thugs.tick,H.envBase.os.clock(),{who},function(p) local q=server.sessions[p];return q~=nil and q.phase=="Selection" and not q.finishing end,function(p) local q=server.sessions[p];return q~=nil and q.clientScreen~=nil end)
	if not ok then table.insert(warned,"rogue: "..tostring(err)) end
end
-- somebody or something of the street beside him, and the E of Roblox's own sign over it (it is there only while the game leaves it)
local talked=0
local SIGNS={{"NinjaMaster","Leaf"},{"NinjaMaster","Lion"},{"NinjaMaster","Copycat"},{"NinjaMaster","Sand"},{"NinjaBoard",true},{"NinjaTrain",true},{"NinjaMarket",true}}
local function sign()
	if S.now().phase~="Selection" or S.PPS.Enabled~=true or rand(12)~=1 then return end
	local q=SIGNS[rand(#SIGNS)];talked+=1;table.insert(log,"    E on "..q[1].." "..tostring(q[2]))
	S.prompts:Fire({GetAttribute=function(_,k) return if k==q[1] then q[2] else nil end});run(.2)
end
for i=1,steps do
	local what
	local d=S.now()
	if not new then rogue();sign() end
	if two and rand(3)==1 then his() end
	-- (his keys seldom find the page of who is online: he asks from there now and then all the same)
	if two and not other.gone and d.phase=="Selection" and rand(20)==1 then ui.lobbyPanel:send({op="challenge",to=other.who.UserId,fighter=ui.player});table.insert(log,"asks him") end
	-- (a new player walks: from one who waits at the gate to another, or away)
	if new and d.phase=="Selection" and rand(6)==1 then local to=({"Leaf","Lion","Legion"})[rand(3)];local ok=pcall(function() S.stand(S.at(to)+V(0,0,({5,60,90})[rand(3)])) end);if ok then table.insert(log,"walks to "..to) end end
	if d.phase=="Duel" then
		-- the fight goes on; now and then a key of the pages is hit in it
		local s=server.sessions[who];if s and s.bot and rand(3)==1 and s.bot.health>30 then s.bot.health=30 end
		if s and s.tutorial and rand(8)==1 then S.send("TutorialSkip") end -- (the computer in his corner does not follow a lesson)
		if rand(2)==1 and mode~="phone" then what=(if mode=="pad" then PAD else KEYS)[rand(if mode=="pad" then #PAD else #KEYS)];press(what) end
		play(rand(20)/10,true)
	elseif mode=="phone" then
		local l=buttons();if #l>0 then local o=l[rand(#l)];what="tap "..name(o);tap(o) end;play(rand(8)/10,true)
	else what=(if mode=="pad" then PAD else KEYS)[rand(if mode=="pad" then #PAD else #KEYS)];press(what);play(rand(8)/10,true) end
	table.insert(log,(what or "-").." -> "..S.now().phase.." « "..up().." »");if #log>14 then table.remove(log,1) end
	if process.env.ND_LOOK then for k,v in S.old() do if not oldSeen[k] then oldSeen[k]=true;print("OLD "..S.now().phase.." « "..up().." » "..k.." ["..v.."]") end end end
	local wrong=nil
	if #warned>w then wrong="warned: "..warned[w+1]:sub(1,300);w=#warned end
	if over() then wrong="two pages: "..up() end
	if two then wrong=amiss() or wrong end
	if S.now().phase=="Duel" and up()~="" and up()~="controls" then wrong="over a duel: "..up() end
	local thief=hub.racketPanel~=nil and hub.racketPanel:shown()
	if thief and S.now().phase~="Selection" then wrong="the rogue's page over "..S.now().phase end
	if hub.card.Visible and S.now().phase~="Selection" then wrong="somebody's card over "..S.now().phase end
	-- (the public tree is over his card, and goes back to it)
	if hub.card.Visible and up()~="" and up()~="controls" and not string.find(up(),"old tree",1,true) then wrong="somebody's card and « "..up().." »" end
	if hub.card.Visible and thief then wrong="somebody's card and the rogue's page" end
	if thief and up()~="" and up()~="controls" then wrong="the rogue's page and « "..up().." »" end
	local chosen=GS.SelectedObject
	if mode=="pad" and chosen and not H.load("Client/PadFocus").alive(chosen) then S.play(.4,true);chosen=GS.SelectedObject;if chosen and not H.load("Client/PadFocus").alive(chosen) then wrong="the pad holds what is gone: "..name(chosen) end end
	if wrong and not last[wrong:sub(1,60)] then last[wrong:sub(1,60)]=true;bad+=1;print(string.format("#%d seed %d %s",i,seed,wrong));for _,l in log do print("      ",l) end;if bad>4 then break end end
end
-- and at the end, whatever is up, he gets back to the street by himself
if mode~="phone" then
	local back=if mode=="pad" then "ButtonB" else "B"
	for _=1,14 do
		local d=S.now()
		if (d.phase=="Selection" or d.phase=="Queue") and up()=="" and not (ui.creator and ui.creator:shown()) then break end
		if d.phase=="Duel" and server.sessions[who].tutorial then S.send("TutorialSkip");play(1,true)
		elseif d.phase=="Duel" then play(300,true,function(x) local s=server.sessions[who];if s and s.bot and s.phase=="Duel" and s.bot.health>30 then s.bot.health=30 end;return x.phase~="Duel" end);play(4,true)
		else press(if ui.creator and ui.creator:shown() then (if mode=="pad" then "ButtonA" else "Return") else back);play(1.2,true) end
	end
	if (S.now().phase~="Selection" and S.now().phase~="Queue") or up()~="" then bad+=1;print("he does not get back to the street: "..S.now().phase.." « "..up().." »");for _,l in log do print("      ",l) end end
end
if two then
	local t={};for k,n in done do table.insert(t,k.." "..n) end;table.sort(t);print("the other: "..table.concat(t,", "))
	-- (they still fight: he goes, and it is over)
	if S.now().phase=="Duel" and not other.gone then other.leaves();play(1,true) end
	if not other.gone then other.send("Selection");other.send("Cancel");play(1,true) end;if S.now().phase~="Selection" then S.send("Selection");S.send("Cancel");play(1,true) end;S.wait(30);play(2,true)
	local n=0;for _ in lobby.outgoing do n+=1 end;for _ in lobby.incoming do n+=1 end;for _ in server.online.duels do n+=1 end
	if n>0 or #server.online.queue>0 then bad+=1;print("something is left between them: "..n.." "..#server.online.queue) end
end
print("draw",seed,args[2] or "keys","done; asked",#sent,"rogues",met,"signs",talked,"warned",#warned,"wrong",bad)
if bad>0 then process.exit(1) end
