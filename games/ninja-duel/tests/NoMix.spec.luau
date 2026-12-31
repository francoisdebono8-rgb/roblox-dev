-- (31/12, François: « je veux pas de mix entre l'ancien style de menu et le nouveau », « tous les écrans … y compris pour les
-- conversations ») With the DESIGN's screens on, nothing of the ones before is ever seen: no old frame, no word in other letters than
-- his, on every page, in every conversation, while he waits, chooses, fights, watches, wins, loses, races, over the heads in the
-- street; then a player who presses anything, keys, pad and finger. The real client and the real server (tests/VillageStage).
-- After a new page: here first. What it cannot see: how it looks (Studio).
local roblox=require("@lune/roblox")
local V=roblox.Vector3.new
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local S=require("./VillageStage")({})
local H,Gui=S.H,S.Gui
local hub,ui,server,who,warned=S.hub,S.ui,S.server,S.who,S.warned
local press,run,up,home,menu,play=S.press,S.run,S.up,S.home,S.menu,S.play
local function clean(where) local t={};for k,v in S.old() do table.insert(t,k.." ["..v.."]") end;assert(#t==0,where..", still as before:\n  "..table.concat(t,"\n  ")) end
local function quiet() assert(#warned==0,warned[1]) end

assert(H.load("Shared/Config").UI4==true)
test("the street, his menu, each of its pages, each word of the duels, of the market, of the shop, of the settings",function()
	home();clean("the street");press("N");run(.6);clean("his menu");home()
	for _,word in {"duels","techniques","dressing","map","shop","settings"} do menu(word);run(1.2);clean(word);home() end
	hub:openBoard("ladder");run(1);for _,q in ui.duelBoard.leaf.tabWords do if q.id~="cup" then ui.duelBoard.leaf:turnTo(q.id);run(1);clean("the duels, "..q.id) end end
	ui.duelBoard.leaf:turnTo("players");run(.4);ui.duelBoard.leaf.part.code.button.Activated:Fire();run(.6);clean("a friend's code");home()
	hub:openCup();run(1);assert(up()=="entry");clean("the tournament's entry");home()
	hub:openMarket();run(.8);for _,q in ui.shopPanel.market.tabWords do ui.shopPanel.market:turnTo(q.id);run(.8);clean("the market, "..q.id) end;ui.shopPanel.market.purse.button.Activated:Fire();run(.8);assert(up()=="shop","his purse opens « "..up().." »");clean("the shop from his purse")
	for _,q in ui.shopPanel.shop.tabWords do ui.shopPanel.shop:turnTo(q.id);run(.8);clean("the shop, "..q.id) end;ui.shopPanel.shop.part:second();run(.4);clean("a code of ours");press("B");run(.3)
	assert(up()=="shop");press("B");run(.6);assert(up()=="market","from the shop, back to « "..up().." »");press("B");run(.4);home()
	press("Tab");run(1);clean("the controls");press("Tab");home();quiet()
end)
test("whoever he talks to: the eight at home, the proctor, the host; his kits on their way or not; someone who asks for his Ryō",function()
	for id in H.load("Shared/HubMap").Masters do hub:showCard(id);run(1);assert(up()=="model" and hub.model:single()==id,id..": « "..up().." »");clean(id);press("B");run(.6);assert(up()=="") end
	for _,id in {"Proctor","Host"} do hub:showCard(id);run(1);assert(up()=="model",id);clean(id);press("B");run(.6) end
	local was=hub.kits;hub.kits=nil;hub:showCard("Sand");run(1);clean("Sand, his kits on their way");press("B");run(.6);hub.kits=was
	hub:racket({name="KAZU THE CROW",line="Your purse. Now.",ask=40,left=8,actions={"pay","fight","run"}});run(.8);clean("a rogue");hub:racket(nil);run(.4);home();quiet()
end)
test("he waits for a player; a duel, its end won and lost; training; the tournament: its table, a fight he watches, his own",function()
	S.wait(3);hub:openBoard("ladder");run(.8);press("Q");run(.8);assert(S.now().phase=="Queue");clean("he waits");press("B");run(.6);home()
	local seen={}
	local function watch(limit,till) local t=0;while t<limit and not till() do play(.4,true);t+=.4;clean(S.now().phase..(if S.now().spectate then ", watching" else ""));seen[S.now().phase..(if S.now().spectate then " watched" else "")]=true end;assert(till(),"« "..S.now().phase.." » does not end") end
	for _,side in {"bot","human"} do
		S.wait(3);server:start(who,"Lion","Leaf",false);run(.4)
		watch(240,function() local s=server.sessions[who];if s and s.phase=="Duel" and s[side] and s[side].health>25 then s[side].health=25 end;return S.now().phase=="Result" end);for _=1,12 do run(.5);clean("the end of a duel") end;S.wait(3);server:selection(who);run(.6);home()
	end
	S.wait(3);server:start(who,"Lion","Leaf",true);for _=1,10 do run(.5);clean("training") end;S.wait(3);server:selection(who);run(.4);home()
	S.wait(3);S.send("CupStart",{player="Lion"});run(1);assert(S.now().phase=="Bracket" or S.now().phase=="Duel",S.now().phase)
	local t=0
	while t<420 and S.now().phase~="Champion" and S.now().phase~="Selection" do
		local s=server.sessions[who];if s and s.phase=="Duel" and s.bot and s.bot.health>25 and not S.now().spectate then s.bot.health=25 end
		-- (one of the others' fights is watched first: Q)
		if S.now().phase=="Bracket" then S.wait(1);press(if seen.watched then "Return" else "Q");run(.3);if S.now().phase=="Bracket" and not seen.watched then S.wait(1);press("Return") end elseif S.now().spectate and seen.watched then S.wait(1);S.send("CupSkip") end
		if S.now().spectate and not S.now().ko and (S.now().intro or 0)<=0 then seen.watched=true;local Say=H.load("Client/Say");run(.5);clean("a fight he watches")
			assert(Say.box.Visible and string.find(Say.text.Text," against the ",1,true) and Say.now and Say.now.words=="Skip" and not string.find(Say.text.Text,"%u%u"),"what he watches is not said: « "..tostring(Say.text.Text).." »") end
		play(.5,true);t+=.5;clean("the tournament, "..S.now().phase)
	end
	for _,want in {"Duel","Result","watched"} do assert(seen[want],"never seen: "..want) end
	for _=1,10 do run(.5);clean("the tournament's end") end;S.wait(3);server:selection(who);run(.6);home();quiet()
end)
test("the server's tags over a rogue, a thief, the bandit; the screen hidden and back: his letters, no capitals",function()
	local Street=H.load("Client/StreetInk")
	local Thugs=H.load("Server/Thugs")
	local was=H.envBase.Instance;H.envBase.Instance={new=Gui.new}
	local root=Gui.new("Part");local ok,err=pcall(function()
		for _,q in {{"KAZU THE CROW",nil,"Kazu the Crow","Your Ryō or a fight"},{"JIN THE QUICK","WANTED","Jin the Quick","Wanted"}} do
			local tag=Thugs.label(root,q[1],q[2]);Street.tag(tag);Street.tag(tag)
			local said={};for _,t in tag:GetChildren() do if t.ClassName=="TextLabel" then table.insert(said,t);assert(string.find(tostring(t.FontFace.Family),"12187365364",1,true),"old letters: "..t.Text) end end
			assert(said[1].Text==q[3] and said[2].Text==q[4],"« "..said[1].Text.." », « "..said[2].Text.." »")
			said[2].Text="HAS YOUR RYŌ";assert(said[2].Text=="HAS YOUR RYŌ" or said[2].Text=="Has your Ryō",said[2].Text)
		end
	end)
	H.envBase.Instance=was;assert(ok,err)
	home();press("H");run(.3);local toast=S.player:FindFirstChildOfClass("PlayerGui"):FindFirstChild("NinjaCleanToast");assert(toast and toast.Enabled and toast.Line.Text=="Nothing on the screen. H brings it back",toast and toast.Line.Text)
	clean("the screen hidden");press("H");run(.3);assert(toast.Line.Text=="Everything is back");clean("the screen back");run(3);quiet()
end)
test("an ultimate: its name in its band, the words of its blows over it, in his cut letters, whole at every size; the one before with the switch off",function()
	local U=H.load("Client/UltimateFX")
	local kit=setmetatable({new=function(class,props,parent) local o=Gui.new(class);for k,v in props do o[k]=v end;o.Parent=parent;return o end,tween=function(o,_,props) for k,v in props do o[k]=v end end},{__index=function() return function() end end})
	U.install({layers={}},kit)
	local pg=S.player:FindFirstChildOfClass("PlayerGui")
	local names={};for name in string.gmatch(require("@lune/fs").readFile("src/Server/Ultimates.luau"),'Name="([^"]+)",Reach') do table.insert(names,name) end;assert(#names==8,#names)
	local lens=H.envBase.workspace.CurrentCamera;local was={Gui.view,lens.ViewportSize}
	local ok,err=pcall(function()
		for _,at in {{1600,900},{844,390},{568,320},{1024,768}} do
			Gui.view={X=at[1],Y=at[2]};lens.ViewportSize=require("@lune/roblox").Vector2.new(at[1],at[2])
			for _,name in names do
				local fx={};local screen=U.banner(fx,name,H.envBase.Color3.fromRGB(200,210,255),3,"3 of 4");for _,w in {"64 PALMS","U!","FRONT LOTUS"} do
					local box=U.textPop(fx,w,H.envBase.Color3.fromRGB(230,234,255),if w=="U!" then "big" else nil,.5)
					Gui.settle(pg);assert(next(S.old(pg))==nil,"old letters in an ultimate: "..tostring(next(S.old(pg))))
					local b=Gui.box(box);assert(b.x>=0 and b.x+b.w<=at[1] and b.y>0 and b.y+b.h<=at[2]*(1-U.BAR)+1,w.." at "..at[1].."x"..at[2]);assert(#box:GetDescendants()>4,"nothing is cut: "..w)
				end
				local t=Gui.box(fx.ultimateScreen.cut);local band=Gui.box(fx.ultimateScreen.bottom)
				assert(t.x>=at[1]*.05 and t.x+t.w<=at[1]*.95 and t.y>=band.y and t.y+t.h<=at[2] and t.h>=14,string.format("« %s » at %dx%d: %.0f..%.0f, %.0f high",name,at[1],at[2],t.x,t.x+t.w,t.h))
				assert(U.saidBy(fx.ultimateScreen.said,"RAIKIRI")==(string.find(name,"RAIKIRI",1,true)~=nil));screen:Destroy();local words=pg:FindFirstChild("NinjaUltimateFX");if words then words:Destroy() end
			end
		end
		assert(U.cutName("CHIDORI: RAIKIRI")=="CHIDORI, RAIKIRI")
		local Config=H.load("Shared/Config");Config.UI4Fight=false;local fx={};local screen=U.banner(fx,names[1],H.envBase.Color3.fromRGB(1,1,1),3);Config.UI4Fight=true;assert(fx.ultimateScreen.title and fx.ultimateScreen.title.Text==names[1]);screen:Destroy()
	end)
	Gui.view=was[1];lens.ViewportSize=was[2];assert(ok,err);quiet()
end)
-- (François, the same day: the players' chat, yes in the village, off in a fight; the DESIGN: never over a page)
test("the players' chat: in the street only, never over his menu, a page, somebody who speaks to him, a duel",function()
	local Chat=H.load("Client/VillageChat")
	-- (what he has just gained is said first: a few seconds of quiet)
	local function is(on,where) run(.5);local t=0;while on and not Chat.on and t<4 do run(.5);t+=.5 end;assert((Chat.on==true)==on,(if on then "no chat " else "the chat is there ")..where) end
	home();is(true,"in the street");press("N");is(false,"over his menu");home();is(true,"in the street, his menu closed")
	for _,word in {"duels","techniques","map","shop","settings"} do menu(word);is(false,"over « "..word.." »");home();is(true,"after « "..word.." »") end
	hub:showCard("Leaf");is(false,"over who speaks to him");press("B");is(true,"once he has spoken")
	S.wait(3);server:start(who,"Lion","Leaf",false);is(false,"over a duel");S.wait(3);server:selection(who);run(.6);home();is(true,"back from the duel");quiet()
end)
test("over the heads and on the posts: another player, a rival of the ladder, who has just been dared, the race and the targets",function()
	local K=ui.kit or H.load("Client/UI").kit
	local function none(root,what) local t={};for k,v in S.old(root) do table.insert(t,k.." ["..v.."]") end;assert(#t==0,what..", still as before:\n  "..table.concat(t,"\n  ")) end
	local holder=Gui.new("Folder")
	-- another player: his name as he writes it, his kit in a sentence
	local People=H.load("Client/HubPlayers");local tags=People.new(K,function() end,nil,{LocalPlayer=S.player,GetPlayers=function() return {} end},holder)
	local at={NinjaKit="Leaf",NinjaMastery=310,NinjaRank="CHUNIN",NinjaTitle="EXAM PASSED"}
	local other={Name="Kiba_Plays",DisplayName="KibaPlays",UserId=77,GetAttribute=function(_,k) return at[k] end}
	local t=tags:tag(other,S.body("KibaPlays"));t.line.Text=t.say(People.line(other));t.title.Text=t.say("EXAM PASSED")
	local texts={};for _,d in t.gui:GetDescendants() do if d.ClassName=="TextLabel" then table.insert(texts,d.Text) end end;table.sort(texts);assert(table.find(texts,"KibaPlays") and table.find(texts,"Exam passed") and string.find(t.line.Text,"^Chunin, the Hard Worker, level %d$"),table.concat(texts," | "));none(t.gui,"another player")
	-- a rival
	local Tags=H.load("Client/RivalTags");local rivals=Tags.new(K,holder,nil,nil,nil,nil)
	local model=S.body("Rival");local gui,name,line=rivals:build(model,{name="Clumsy Riku",rank="Chunin",rating=1290,next=true});line.Text="Next, 1290";none(gui,"a rival");assert(name.Text=="Clumsy Riku" and gui:FindFirstChild("Plate"))
	-- the race, the targets, and how each ends
	local View=H.load("Client/SoloView");local me=H.envBase.game:GetService("Players").LocalPlayer
	local solo=View.new(K,ui.gui,function() end)
	for _,kind in {"race","targets"} do
		me:SetAttribute("NinjaSolo",kind);me:SetAttribute("NinjaSoloAt",H.envBase.workspace.GetServerTimeNow()-11.6);me:SetAttribute("NinjaSoloUp","11001101");me:SetAttribute("NinjaSoloMisses",1);me:SetAttribute("NinjaSoloNext",1)
		solo:frame(.02);assert(solo.case.Visible,kind);clean(kind);if solo.world then none(solo.world,kind.." in the street") end
		for _,q in {{"finish",2583,2790,60,true},{"finish",9120,4390,0},{"fail:teleport"},{"won",nil,nil,20},{"lost",nil,nil,8}} do solo:stampShow(View.endLines(table.unpack(q,1,5)));clean(kind..", "..q[1]);assert(not string.find(solo.stampTitle.Text..solo.stampSub.Text,"%u%u%u"),solo.stampTitle.Text.." / "..solo.stampSub.Text) end
	end
	me:SetAttribute("NinjaSolo",nil);solo.stampUntil=0;solo:frame(.02);solo.case.Visible=false;home();quiet()
end)
-- anything pressed, by anyone: a short walk here, a long one with ND_LOOK=1 lune run tests/VillageRandom.luau
test("whatever he presses, with keys, a pad and a finger",function()
	local KEYS={"Return","B","N","M","Q","E","X","Y","Tab","Up","Down","Left","Right","One","Two","Three","F","R","Space","Escape"}
	local PAD={"ButtonA","ButtonB","ButtonX","ButtonY","ButtonR1","ButtonL1","DPadUp","DPadDown","DPadLeft","DPadRight","ButtonA","ButtonB"}
	local SIGNS={{"NinjaMaster","Leaf"},{"NinjaMaster","Lion"},{"NinjaMaster","Copycat"},{"NinjaMaster","Sand"},{"NinjaBoard",true},{"NinjaTrain",true},{"NinjaMarket",true}}
	local state=4711;local function rand(n) state=(state*1103515245+12345)%2147483648;return (state//65536)%n+1 end
	for _,hand in {"keys","pad","finger"} do
		home();local log={}
		for i=1,130 do
			local what
			if S.now().phase=="Selection" and S.PPS.Enabled and rand(9)==1 then local q=SIGNS[rand(#SIGNS)];what="E on "..tostring(q[2]);S.prompts:Fire({GetAttribute=function(_,k) return if k==q[1] then q[2] else nil end})
			elseif hand=="finger" then S.finger();local l=S.buttons();if #l>0 and S.now().phase~="Duel" then local o=l[rand(#l)];what="tap "..o.Name;S.tap(o) else what="-" end
			else (if hand=="pad" then S.pad else S.keys)();what=(if hand=="pad" then PAD else KEYS)[rand(if hand=="pad" then #PAD else #KEYS)];press(what) end
			local s=server.sessions[who];if s and s.bot and s.bot.health and s.bot.health>25 then s.bot.health=25 end;if s and s.tutorial and rand(5)==1 then S.send("TutorialSkip") end
			play(rand(8)/10,true);table.insert(log,what.." -> "..S.now().phase.." « "..up().." »");if #log>8 then table.remove(log,1) end
			clean(hand..", press "..i.." ("..table.concat(log,"; ")..")")
		end
	end
	S.keys();home();quiet()
end)
assert(passed==8)
print("NinjaDuel no old screen beside the new ones: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
