-- (27/12) A player who presses anything, for as long as one wants: the real client and the real server (tests/VillageStage), the
-- computer in his corner in the duels. Looked at after each press: an error or a warning, two pages one over the other, a page
-- over a duel, a pad that holds what is gone. Not one of the suite's: before an update, or after a new page.
--   lune run tests/VillageRandom.luau 12 keys 2000     a draw, his hands (keys, pad, phone; new-keys, new-pad, new-phone: a new
--   player, from the foot of the gate; old-keys, old-new-keys…: the public game's screens), how many presses
-- What is wrong is said once, with the fourteen presses before it; the same draw gives the same game again.
local process=require("@lune/process");local args=process.args;if args[1]=="--" then args=table.move(args,2,#args,1,{}) end
local seed=tonumber(args[1] or "1");local mode=args[2] or "keys"
local old=string.sub(mode,1,4)=="old-";if old then mode=string.sub(mode,5) end
local new=string.sub(mode,1,4)=="new-";if new then mode=string.sub(mode,5) end
local S=require("./VillageStage")({phone=mode=="phone",pad=mode=="pad",new=if new then true else nil,old=old})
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
local last={}
S.last(seed%2==0)
if mode=="pad" then S.pad() end
local V=require("@lune/roblox").Vector3.new
if new then server:selection(who);run(1) end
local steps=tonumber(args[3] or "900")
for i=1,steps do
	local what
	local d=S.now()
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
	local wrong=nil
	if #warned>w then wrong="warned: "..warned[w+1]:sub(1,300);w=#warned end
	if over() then wrong="two pages: "..up() end
	if S.now().phase=="Duel" and up()~="" and up()~="controls" then wrong="over a duel: "..up() end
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
print("draw",seed,args[2] or "keys","done; asked",#sent,"warned",#warned,"wrong",bad)
if bad>0 then process.exit(1) end
