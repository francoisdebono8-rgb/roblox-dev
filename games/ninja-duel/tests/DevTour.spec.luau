-- (26/12, passe commune 6) The tour of the DESIGN's screens (Client/DevTour), in the work places only: with the real
-- screens on stand-in objects (tools/ui/gui), each one comes in its turn, whole, on his own body; nothing is sent; the
-- village comes back as it was; a real duel ends it.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
local Enum=env.Enum
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys={},{}
-- (a thread that waits comes back in its time)
local later={}
local function go(fn,...) local co=if type(fn)=="thread" then fn else coroutine.create(fn);local ok,err=coroutine.resume(co,...);if not ok then error(err) end;return co end
env.task={spawn=go,wait=function(t) if coroutine.isyieldable() then table.insert(later,{clock+(t or 0)+1/60,go,{coroutine.running()}});coroutine.yield() end;return t or 0 end,
	defer=function(fn,...) table.insert(later,{clock,go,{fn,...}}) end,delay=function(t,fn,...) table.insert(later,{clock+t,go,{fn,...}}) end,cancel=function(co) for i=#later,1,-1 do if later[i][3][1]==co then table.remove(later,i) end end end}
local before=env.game
local screens=Gui.new("PlayerGui")
local lighting=Gui.new("Frame")
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local shift=false
local player=Gui.new("Player");player.Name="ForgeStudio";player.DisplayName="ForgeStudio";player.UserId=1;screens.Name="PlayerGui";screens.Parent=player
env.workspace.CurrentCamera=Gui.new("Camera")
env.workspace.GetServerTimeNow=function() return 1000+clock end
env.workspace.WaitForChild=function() return nil end
local flags={}
env.workspace.GetAttribute=function(_,k) return flags[k] end
local bound={} -- (the lens of whoever speaks: Client/TalkLens)
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayerFromCharacter=function(_,m) return if m==player.Character then player else nil end} end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="RunService" then return {IsStudio=function() return true end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function() return {Disconnect=function() end} end},BindToRenderStep=function(_,n,_,fn) bound[n]=fn end,UnbindFromRenderStep=function(_,n) bound[n]=nil end} end
	if name=="UserInputService" then return {GamepadEnabled=false,TouchEnabled=false,InputBegan={Connect=function(_,fn) table.insert(keys,fn) end},InputChanged=Gui.signal(),InputEnded=Gui.signal(),LastInputTypeChanged=Gui.signal(),GetLastInputType=function() return {Name="Keyboard"} end,IsKeyDown=function() return shift end} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(0,0,1600,58)} end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="TweenService" then return {Create=function(_,o,_,goal) return {Play=function() for k,v in goal do pcall(function() o[k]=v end) end end,Cancel=function() end,Completed=Gui.signal()} end} end
	if name=="TextService" then return {GetTextSize=function(_,t,size) return roblox.Vector2.new(#t*size*.5,size) end,GetTextBoundsAsync=function(_,q) return roblox.Vector2.new(#q.Text*q.Size*.5,q.Size) end} end
	if name=="ContentProvider" then return {PreloadAsync=function() end} end
	if name=="CollectionService" then return {GetTags=function() return {} end,RemoveTag=function() end} end
	if name=="EncodingService" or name=="SoundService" then return {} end
	return before:GetService(name)
end}
H.load("Shared/Config").UI4=true
-- (no picture is made here)
local I=H.load("Client/Ink");I.ready=function() return true end;I.art=function(name) return "picture of "..name end;I.picture=I.art
local UI=H.load("Client/UI")
local Tour=H.load("Client/DevTour")
-- (a file read inside a thread waits for the whole run to end: read before)
for _,name in {"Curtain","CurtainInk","FightHud","InkBar","Glass","TalkInk","TalkLens","InkPan","PageMenu","DuelPage","PickInk","InkBlade","DuelWall","PageCast","FightPoster","FightEnd","FightBody","FaceCam","StylePreview"} do H.load("Client/"..name) end
local Ranked=H.load("Shared/Ranked")
local Rivals=H.load("Shared/Rivals")
Gui.view={X=1600,Y=900};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(1600,900)

-- his village, and someone in it
local function body(name)
	local m=Gui.new("Model");m.Name=name
	for _,p in {"HumanoidRootPart","Head","UpperTorso"} do local q=Gui.new("Part",m);q.Name=p;q.CFrame=roblox.CFrame.new();q.Position=roblox.Vector3.zero;q.Size=roblox.Vector3.one end
	Gui.new("Humanoid",m).Name="Humanoid"
	return m
end
player.Character=body("ForgeStudio")
local wanderer=body("Someone")
env.workspace.GetDescendants=function() return {player.Character:FindFirstChildOfClass("Humanoid"),wanderer:FindFirstChildOfClass("Humanoid")} end
local sent={}
local ui=UI.new(screens,function(...) table.insert(sent,{...}) end)
-- (the lobby, as Main.client holds it: what it would send is counted too)
pcall(function() env.workspace.CurrentCamera.GetPropertyChangedSignal=env.workspace.CurrentCamera.GetPropertyChangedSignal or function() return {Connect=function() end} end end)
ui.lobbyPanel=H.load("Client/LobbyPanel").new(ui,{OnClientEvent={Connect=function() end},FireServer=function(_,q) if q.op~="open" and q.op~="close" and q.op~="fighter" then table.insert(sent,q) end end},UI.kit)
local record=Ranked.new();record.rating=1180;record.peak=1180;record.games=12
local kits={state="ready",owned={Lion=true},selected="Lion",ranked=Ranked.view(record),ladder=Rivals.view(1,nil,record,"ForgeStudio"),story={intro=true,first=true},ninja={}}
local applied=0
local hub={active=true,kits=kits,anyPanelOwn=false}
local Hub={};Hub.__index=Hub
function Hub:anyPanel() return false end
function Hub:apply() applied+=1;self.panelOpen=self:anyPanel() end
function Hub:closePanels() end
function Hub:hideCard() end
function Hub:toggleMenu() end
setmetatable(hub,Hub)
-- (what the village tells him as he walks: the real screen of the village, the real teller)
local Ink=H.load("Client/InkHud")
local ink=Ink.new(ui.gui,{})
ink:place(H.load("Client/HubLayout").compute({X=1600,Y=900},58,false),false)
local gains=H.load("Client/GainFX").new(ink,{loud=function(on) hub.gainLoud=on end})
gains:place(H.load("Client/HubLayout").compute({X=1600,Y=900},58,false),892,nil)
gains:feed({state="ready",owned={Lion=true},selected="Lion",mastery={Lion=120},ryo=300,trees={},style={owned={}}})
hub.gains=gains
-- (the word at the gate; of the village, only its three first masters are there to be seen)
local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
for _,id in {"Legion","Leaf","Lion"} do local m=body(id);m.Parent=masters end
env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then village else nil end
hub.story=H.load("Client/StoryScene").new(UI.kit,ui.gui,function(...) table.insert(sent,{...}) end)
hub.racketPanel=H.load("Client/RacketPanel").new(UI.kit,ui.gui,function(...) table.insert(sent,{...}) end)
ui.cupScreen=H.load("Client/CupScreen").new(ui,function(...) table.insert(sent,{...}) end,UI.kit)
table.insert(frames,function() gains:step(not hub:anyPanel()) end)
local lines={}
local lobby={phase="Selection",epoch=3,kits=kits}
ui:render(lobby)
Tour.LOAD=2
local him,sends,hiskits=ui.player,ui.send,ui.kits
local tour=Tour.install({ui=ui,hub=function() return hub end,input={touch=false}},function(t) table.insert(lines,t) end)
local function known(w) local n=0;for m=1,7 do if w.known[m] then n+=1 end end return n end
local function run(seconds) for _=1,math.ceil(seconds*30) do
	clock+=1/30
	for i=#later,1,-1 do if later[i][1]<=clock then local q=table.remove(later,i);q[2](table.unpack(q[3])) end end
	for _,fn in frames do pcall(fn,1/30) end
	for _,fn in table.clone(bound) do pcall(fn,1/30) end
end end
local function press(code) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code]},false) end end

test("it waits for Shift+U (or Shift+F3), in the village only, and not for a letter he writes",function()
	run(.2);assert(not tour:on() and ui.render==UI.render)
	press("F3");press("U");assert(not tour:on(),"the key alone starts it")
	shift=true;for _,fn in keys do fn({KeyCode=Enum.KeyCode.U},true) end;assert(not tour:on(),"a U he writes starts it")
	press("U");assert(tour:on() and tour.at==1);press("U");assert(tour.at==2,"Shift+U does not go on");shift=false
	press("U");run(.3);assert(tour.at==2,"U alone goes on");press("Backspace");assert(not tour:on())
	shift=true;hub.active=false;press("F3");assert(not tour:on() and string.find(lines[#lines],"village"),"in a duel it starts");hub.active=true
	press("F3");shift=false;assert(tour:on() and tour.at==1 and tour.foe==wanderer and hub.panelOpen==true,"it does not start: "..table.concat(warned," | "))
end)
test("each screen comes in its turn, whole, and stays until he goes on",function()
	local cover=tour.cover.Next
	player:SetAttribute("NinjaVolume",.4)
	assert(tour.cover.Enabled and cover.Size==roblox.UDim2.fromScale(1,1))
	run(2)
	local seen={}
	for i,s in Tour.SCREENS do
		assert(tour.at==i,s.name.." is not the one: "..table.concat(warned," | "))
		if i>1 then run(5) end
		local n=tour.cover.Number;assert(n.Visible and n.Text==i.." / "..#Tour.SCREENS and not n.Active and n.Position.Y.Offset+n.Size.Y.Offset<=40,"it does not say which one it is")
		local state=tour.data
		if s.name=="combattants" then
			-- (the other one looks about, then he is ready; what he takes himself is answered by the tour; fifteen seconds, then all over again)
			local page=ui.chooser;local w=page and page.part
			assert(page and page:shown() and not ui.selection.Visible and page.online.opponent=="PaperFox" and page.online.me==tour.kit and page.online.them=="Mirage" and w.redWord.Text=="Fight like him","nobody chooses")
			local other=nil;for k,id in H.load("Shared/Masters").Kits do if id~=tour.kit and w:has(id) then other=k end end;assert(other and not w:has("Sand"),"he has one only");w:look(other);run(.6);assert(tour.mine.me==w.heads[other].id and page.online.me==w.heads[other].id,"nobody hears him")
			press("Return");run(.4);assert(w.redWord.Text=="Ready" and page.online.ready,"it is not heard");run(8);assert(page.online.theirReady and page.online.them=="Sand" and w.redWord.Text=="Ready");run(5);assert(w.redWord.Text=="Fight like him" and not page.online.theirReady,"it does not begin again")
			run(3);press("B");run(.2);assert(page:shown() and w:left()>=14 and #sent==0,"he leaves, or it is sent: "..w:left())
		elseif s.name=="affiche" then
			assert(not ui.chooser:shown(),"the choice stays under it")
			assert(ui.poster and ui.poster.mode=="poster" and ui.poster.root.Visible and ui.poster.ground.Visible,"the poster is not up after two seconds");run(6)
			assert(ui.poster.mode=="poster","it goes before he does")
		elseif s.name=="combat" then assert(ui.fight.on and state.phase=="Duel" and state.intro==0 and state.bot.health<state.bot.maxHealth,"no blow lands");run(12);assert(tour.data.human.ultimateReady and tour.data.human.health>0 and tour.data.bot.health>0,"the fight ends by itself")
		elseif s.name=="premier-combat" then
			-- (the five lines of the bandit's fight in turn, each done, then the next; P tells the server nothing)
			local q,told,full=ui.fight.lesson,{},0
			for _=1,95 do run(.2);if q.box.Visible then told[q.title.Text]=true end;if q.part>.98 then full+=1 end;press("P") end
			for _,say in {"Run at him","Hit him three times, he's open","Hold it when his arm goes up","Grab him, he's behind his guard","Press it as his blow lands"} do assert(told[say],"it never says: "..say) end
			assert(full>10 and q.row.Visible and not ui.coach.Visible or ui.coach.Parent==ui.fight.attic,"no line is ever done")
		elseif s.name=="nouvelle" then
			local d=gains.drawn;assert(d and d.strip.Visible and d.purseBox.Visible and d.title.TextTransparency==0 and string.find(d.title.Text,"^You can learn [%u%l]"),"no news: "..tostring(d and d.title.Text));run(9);assert(d.strip.Visible and d.purseBox.Visible,"it goes before he does")
		elseif s.name=="niveau" then
			local d=gains.drawn;assert(d and d.level and not d.strip.Visible and hub.gainLoud==true,"no level");run(9);assert(d.level,"it goes before he does")
		elseif s.name=="question" then
			local Ask=H.load("Client/PageAsk");assert(Ask.on() and Ask.word.text=="GIVE UP?" and Ask.q.him,"nothing is asked");press("Return");run(1);assert(Ask.on(),"answered, it goes before he does")
		elseif s.name=="defi" then
			local V=H.load("Client/InviteInk");assert(V.strip and V.strip.Visible and V.title.Text=="Sumi wants to fight you" and H.load("Client/Say").where=="village","nobody asks");run(22);assert(V.strip.Visible,"it goes before he does");press("E");run(.2);assert(V.strip.Visible)
		elseif s.name=="chargement" then
			-- (over everything, the click too; it lifts when the village stands, then comes again)
			local first=nil;for _=1,40 do first=screens:FindFirstChild("NinjaDuelCurtain");if first and first:FindFirstChild("CurtainInk",true) then break end;run(.1) end
			assert(first and first:FindFirstChild("CurtainInk",true) and tour.cover.DisplayOrder>first.DisplayOrder,"no first screen")
			local n=0;local was=first;for _=1,24 do run(.25);local g=screens:FindFirstChild("NinjaDuelCurtain");if g and g~=was then n+=1;was=g end end;assert(n>=1,"it is seen once and never again")
			assert(first.Parent==nil,"two of them")
		elseif s.name=="creation" then
			local panel=ui.creator;local page=panel.leaf;assert(page and page:shown() and panel:shown() and page.tab==2 and page.name.Text=="My own hair" and not ui.result.Visible,"nobody asks who he is")
			press("Right");run(.3);assert(panel.picks.hair~="" and page.name.Text~="My own hair","the arrows do nothing");press("Return");run(.5);assert(#sent==0 and not panel:shown(),"it is sent for good")
		elseif s.name=="dialogue" then
			-- (E goes on, to the end; then it is said again)
			local Talk=H.load("Client/TalkInk");for _=1,40 do if Talk.on() then break end;run(.1) end
			assert(Talk.on() and Talk.name.Text=="The Ōtsutsuki" and not hub.story.root.Visible,"nobody speaks")
			local n,was=0,false;for _=1,60 do press("E");run(.2);local on=Talk.on();if on and not was then n+=1 end;was=on end;assert(n>=2,"it is said once and never again")
		elseif s.name=="voyou" then
			-- (answered, or his stroke burnt: he comes back; the server is told nothing)
			local panel=hub.racketPanel;local page=panel.leaf
			assert(page and page:shown() and not panel.root.Visible and page.three.rows[2].sub.Text=="80 of your 1,240 Ryō","nobody bars his way")
			local n,was=0,true;for k=1,60 do if k==12 then press("Two") end;run(.25);local on=page:shown();if on and not was then n+=1 end;was=on end
			assert(n>=2 and #sent==0,"he is seen once and never again, or he is paid: "..n)
		elseif s.name=="modele" then
			-- (the server's yes comes from the tour; then his first duel; then all over again)
			local page=tour.admire;assert(page and page:shown() and page.page.Visible and page.three.rows[1].title.Text=="He's my inspiration" and #page.locks==5,"nobody waits at the gate")
			page.three.rows[1].button.Activated:Fire();run(2);assert(page:shown() and page.three.rows[1].title.Text=="Your first duel","he is never his")
			page.three.rows[3].button.Activated:Fire();run(2);assert(page:shown() and page.three.rows[1].title.Text=="He's my inspiration" and #sent==0,"it does not come back")
		elseif s.name=="techniques" then
			-- (what he learns is answered by the tour, his arts too; closed, it opens again; the game is asked nothing)
			local page=ui.dojo;assert(page and page:shown() and page.kit==tour.kit and page.nextKit,"no scrolls")
			local was=page.wall.free;assert(page.leafNow.act and page.leafNow.act.kind=="learn","nothing to learn there");page:act();run(1);assert(page.wall.free<was and page.asked==nil,"nobody answers")
			page:turn();run(1);assert(page.face=="arts" and page:artNow().status=="learn");local arts=page.arts.free;page:act();run(1);assert(page.arts.free<arts,"nobody answers for his arts")
			page:close();run(1);assert(page:shown() and page.face=="scrolls" and page.wall.free==was and #sent==0,"it does not come back as it was")
		elseif s.name=="annonces" then
			local Say=H.load("Client/Say");local told={}
			for _=1,60 do run(.25);if Say.box and Say.box.Visible then told[Say.text.Text]=true end end
			for _,q in Tour.LINES do assert(told[q[2]],"it never says: "..q[2]) end
			assert(not hub.panelOpen and Say.where=="village","the village is hidden behind it")
		elseif s.name=="duels" then
			-- (the names as they hang after his win; he goes on by himself, and a press on the red sends nothing: the cover is over it)
			local leaf=ui.duelBoard.leaf;assert(leaf and leaf:shown() and not ui.result.Visible and leaf.tab=="ladder","no wall of names")
			local w=leaf.part;assert(w.act==3 and w.rose==true and #w.rows==5 and w.about_ and w.line.Text~="","nobody has won: "..tostring(w.act))
		elseif s.name=="joueurs" then
			-- (seven stand for players; the one he asks says no after a while, and nothing is sent)
			local leaf=ui.duelBoard.leaf;local w=leaf and leaf.part;assert(leaf:shown() and leaf.tab=="players" and #w.list==7 and w.cells[6].id==-6 and w.pick==-1 and leaf.other==nil and w.other=="Six more","nobody is online")
			assert(H.load("Client/PageCast").actors[-1]=="mimi" and w.cells[1].name.Text=="Mimi No-miss",w.cells[1].name.Text)
			w:go();run(.5);assert(w.goWord.Text=="Take it back" and w.about_.pending,w.goWord.Text);run(7);assert(w.goWord.Text~="Take it back" and w.said=="Mimi No-miss said no" and #sent==0,tostring(w.said))
		elseif s.name=="classement" then
			local leaf=ui.duelBoard.leaf;local w=leaf and leaf.part;assert(leaf:shown() and leaf.tab=="ranks" and w.name=="Tables" and #w.three==3 and #w.list==5,"no table")
			assert(w.posts[2].name.Text=="Sumi" and w.posts[2].value.Text=="2,044" and w.lines[5].place.Text=="13" and w.lines[5].name.Text=="You" and w.lines[5].value.Text=="1,390" and w.lines[5].note.Text=="60 more to Jonin",w.lines[5].note.Text)
			assert(H.load("Client/PageCast").actors[-21]=="sumi");for i=2,7 do w:turn(i);run(1.3);assert(#w.three==3 and w.posts[1].name.Text~="" and w.posts[2].value.Text~="",i) end;assert(#sent==0)
		elseif s.name=="inscription" then
			-- (what he takes is taken, his mouse and his keys at once; he enters: nothing begins, it opens again; closed too)
			local entry=ui.cupEntry;local page=entry.page;local w=page and page.part
			assert(page and page:shown() and not entry.root.Visible and w.at==0 and #entry.nodes==0 and w.sum.Text=="0 of 100","no entry")
			press("Up");press("Space");run(.5);assert(#entry.nodes>0 and w.sum.Text~="0 of 100" and H.load("Client/CupEntry").last.Lion==nil,"nothing is taken")
			press("Down");for _=1,3 do press("Down") end;assert(w.at==0);press("Space");run(1);assert(page:shown() and #sent==0,"it does not come back, or it is sent")
			press("B");run(1);assert(page:shown() and #sent==0,"closed, it does not come back")
		elseif s.name=="tournoi" then
			-- (he is back from his first win, the others' matches were settled when it asked; the red wins the next one, up to the gate, and it begins again; he leaves: again)
			local screen=ui.cupScreen;local page=screen.page;local w=page and page.part
			local function at(round,n) assert(page:shown() and w.said.round==round and known(w)==n,w.said.round.." "..known(w)) end
			assert(page and page:shown() and not screen.root.Visible,"no hill");run(1);at("Semi-finals",4);assert(w.redWord.Text=="Fight "..({w.said.foe})[1]:gsub("^The ","the "),w.redWord.Text)
			press("Return");run(3);at("The final",6);press("Return");run(1.5);at("You went through the gate",7)
			assert(w.redWord.Text=="Face the Ōtsutsuki" and w.said.back=="Back to the village" and w.gains[3].word.Text=="+150 mastery")
			press("Return");run(.8);at("Semi-finals",1);press("Q");run(.8);assert(known(w)==2 and w.known[1]==1,"nobody is watched")
			press("B");local Ask=H.load("Client/PageAsk");assert(Ask.q and Ask.q.word=="GIVE UP?" and screen:shown(),"he is not asked");run(.6);press("Q");assert(known(w)==2,"it hears a key under the question")
			Ask.answer(false);run(1.2);at("Semi-finals",1);assert(#sent==0,"it is sent")
		elseif s.name=="marche" then
			-- (what he buys is answered by the tour, and it is his; closed, it opens again as it was; the game is asked nothing)
			local panel=ui.shopPanel;local page=panel.market;local w=page and page.part
			assert(page and page:shown() and not panel.root.Visible and w.item.id=="TopHaori" and page.purse.word.Text=="2,400","no market")
			press("Return");run(1.2);assert(w.scene=="ask","nothing is asked");press("Return");run(2);assert(w.scene=="done" and page.purse.word.Text=="1,800","nobody answers: "..w.scene.." "..page.purse.word.Text)
			press("Return");run(1.5);assert(w.scene=="wall" and w.price.Text=="On you" and #sent==0,w.scene.." "..w.price.Text)
			panel:hide();run(1);assert(page:shown() and page.purse.word.Text=="2,400" and w.price.Text=="600","it does not come back as it was")
		elseif s.name=="boutique" then
			-- (what he gets there is answered by the tour; nothing is asked of Roblox, nothing leaves; closed, it opens again as it was)
			local panel=ui.shopPanel;local page=panel.shop;local w=page and page.part
			assert(page and page:shown() and not panel.root.Visible and page.tab=="Ryo" and w.hung[2].price.Text=="000 Robux" and w.redWord.Text=="Get 3,000 Ryō","no shop")
			press("Return");run(1.5);assert(page.purse.word.Text=="4,240",page.purse.word.Text);page:turnTo("VIP");run(.5);press("Return");run(1);assert(page.part.hung[2].price.Text=="Yours")
			page:turnTo("Sets");run(1);local item=page.part.item;press("Return");run(1);assert(page.part.price.Text=="Yours");press("Return");run(1);assert(page.part.price.Text=="On you" and page.part.item==item)
			page:turnTo("Fighters");run(1);page.part:take(3);run(1);assert(page.part.redWord.Text=="Learn him now");press("Return");run(1);assert(page.part.price.Text=="Yours");page:turnTo("Ryo");run(.5);press("Q");page.part.field.Text="X";press("Return");run(1);assert(page.part.told.Text=="No such code")
			panel:hide();run(1);assert(page:shown() and page.purse.word.Text=="1,240" and page.part.item.red and #sent==0,"it does not come back as it was")
		elseif s.name=="reglages" then
			-- (what he sets is set; X, the keys, then the settings again; nothing leaves)
			local panel=ui.settings;local page=panel.page
			assert(page and page:shown() and not panel.root.Visible and page.rows[1].sum.Text=="40" and page:lines()==6,"no settings: "..tostring(page and page.rows[1].sum.Text))
			press("Left");assert(player:GetAttribute("NinjaVolume")==.35);press("Down");press("Left");assert(player:GetAttribute("NinjaMusicVolume")==.95)
			for _=1,3 do press("Down") end;press("Return");assert(panel:calmed()==true);press("Down");press("Return");run(.3);assert(page:is(2) and ui.lobbyPanel.dnd~=true)
			press("X");run(1);assert(ui:controlsShown() and not page:shown(),"X does not show the keys");ui:toggleControls();run(1);assert(page:shown() and page:is(2),"the settings do not come back")
			page:write(true);page.field.Text="a hole in the bridge";page:send();panel:hide();run(1);assert(page:shown() and #sent==0,"it does not come back, or it is sent")
		elseif s.name=="commandes" then
			-- (his fighter's strings, then another's; closed, it opens again)
			local page=ui.controlsSheet.page;assert(page and page:shown() and not ui.controls.Visible and page.tab=="keys" and page.kit=="Lion" and not ui.settings:shown(),"no keys")
			press("E");assert(page.part.at==2);press("Q");run(.3);assert(page.kit~="Lion" and page.part.at==1);press("B");run(.2);assert(page:shown() and page.kit=="Lion" and #sent==0,"it does not come back as it was")
		elseif s.name=="chemin" then assert(ui.duelBoard.path and ui.duelBoard.path:shown() and not ui.result.Visible,"no way of ranks");assert(ui.duelBoard.path.rival,"nobody to fight on it")
		else
			assert(ui.result.Visible and ui.ending.on and ui.ending.shownAt~=nil,s.name..": no end page")
			-- (the page of a new rank takes the place of the card)
			assert(if s.name=="rang" then ui.ending.passage.root.Visible else ui.ending.root.Visible,s.name..": nothing on the screen")
			assert((ui.ending.passage~=nil and ui.ending.passage.shown==true)==(s.name=="rang"),s.name..": the page of a new rank")
		end
		seen[s.name]=true
		assert(string.find(lines[#lines],i.."/"..#Tour.SCREENS,1,true),"he is not told where he is")
		cover.Activated:Fire()
	end
	assert(not tour:on(),"it goes round for ever")
	for _,n in {"combattants","affiche","combat","premier-combat","victoire","rang","defaite","chemin","duels","joueurs","classement","inscription","tournoi","marche","boutique","nouvelle","niveau","annonces","defi","question","reglages","commandes","chargement","creation","dialogue","voyou","modele","techniques"} do assert(seen[n],n.." is missing") end
	assert(#warned==0,table.concat(warned," | "))
end)
test("the village comes back as it was, and nothing was sent",function()
	assert(rawget(ui,"render")==nil and rawget(ui,"faceCams")==nil and rawget(hub,"anyPanel")==nil,"it keeps something of the client")
	assert(not ui.chooser:shown() and ui.player==him and ui.send==sends and ui.kits==hiskits and ui.lastLobby.phase=="Selection","the one he took in the tour is his in the village")
	assert(not ui.cupEntry:shown() and next(H.load("Client/CupEntry").last)==nil,"what he took in the tour is what he takes for real")
	ui.cupEntry.send("Probe");assert(#sent==1 and table.remove(sent)[1]=="Probe","the entry is deaf after the tour")
	assert(not ui.cupScreen:shown() and rawget(ui.cupScreen,"render")==nil);ui.shopPanel.send("Probe");assert(#sent==1 and table.remove(sent)[1]=="Probe","the shop is deaf after the tour");local Config=H.load("Shared/Config");assert(Config.Shop.RyoPacks[1].product==0 and Config.Shop.Passes.VIP==0 and next(Config.Progression.Products)==nil and Config.Shop.Products.SetNaruto==0 and H.load("Client/RobuxPrice").words(0)~="000 Robux","something is still on sale");ui.cupScreen.send("Probe");assert(#sent==1 and table.remove(sent)[1]=="Probe","the tournament is deaf after the tour")
	assert(screens:FindFirstChild("NinjaDuelCurtain")==nil and screens:FindFirstChild("NinjaDuelCurtainGlass")==nil and tour.cover.DisplayOrder==111,"the first screen stays")
	assert(not hub.story:shown() and hub.story.done==nil and rawget(hub.story,"onHide")==nil,"the word at the gate is taken for heard")
	assert(hub.panelOpen==false and not tour.cover.Enabled and not ui.result.Visible and not ui.duelBoard:shown())
	assert(ui.lastPhaseSeen=="Selection" and #sent==0,"it sent "..#sent.." things")
	assert(player:GetAttribute("NinjaVolume")==.4 and player:GetAttribute("NinjaMusicVolume")==nil and ui.settings:calmed()==false and ui.settings.volume==.4 and not ui.settings:shown() and not ui:controlsShown() and ui.settings.lobby()==ui.lobbyPanel,"his settings are not as he had them")
	assert(not gains.drawn.level and not gains.drawn.strip.Visible and not gains.drawn.purseBox.Visible and hub.gainLoud==false and gains.picture.ryo==300 and gains.busyUntil==0,"it keeps something of what he gains")
	run(1);assert(not H.load("Client/Say").box.Visible and #H.load("Client/Say").list==0 and not H.load("Client/InviteInk").strip.Visible and H.load("Client/PageAsk").q==nil,"it goes on telling him things")
	local blur=false;for _,d in lighting:GetDescendants() do if d.Enabled==true then blur=true end end
	assert(not blur,"the end page's blur stays over the village")
end)
test("Backspace leaves it, what the server says meanwhile waits, a real duel ends it at once",function()
	shift=true;press("F3");shift=false;run(.5);assert(tour.at==1)
	local later={phase="Selection",epoch=4,kits=kits};ui:render(later);assert(ui.lastPhaseSeen=="Pick" and ui.chooser:shown(),"the village shows through")
	press("Backspace");assert(not tour:on() and ui.lastPhaseSeen=="Selection" and tour.missed==later and not ui.chooser:shown() and tour.mine==nil)
	shift=true;press("F3");press("F3");shift=false;run(.5);assert(tour.at==2)
	local real=Tour.duel(Tour.plate("Lion",{id="PlayerFighter",who="FORGESTUDIO"}),Tour.plate("Leaf",{id="AIFighter",who="SUMI"}),{epoch=5})
	ui:render(real);assert(not tour:on() and ui.lastPhaseSeen=="Duel" and rawget(ui,"render")==nil and not tour.cover.Enabled,"a real duel begins behind it")
	ui:render(lobby)
end)
-- (27/12, his French Mac: « Q » on the duels' page was the key marked A, and the one marked Q did nothing)
test("on a French keyboard each key of the screens has the letter printed on it",function()
	local C=H.load("Shared/Controls")
	local kept,help,grammar=table.clone(C.KeyLabel),C.Help,C.Grammar
	local function written() -- the single letters on the screen, by what holds them
		local out={}
		for _,o in screens:GetDescendants() do
			if o.ClassName=="TextLabel" and string.match(o.Text,"^%u$") then
				local g=o;while g and g~=screens and (if g.ClassName=="ScreenGui" then g.Enabled~=false else g.Visible~=false) do g=g.Parent end
				if g==screens then out[o.Text]=(out[o.Text] or 0)+1 end
			end
		end
		return out
	end
	local function through() local out={};shift=true;press("U");shift=false;for i,s in Tour.SCREENS do run(2.5);assert(tour.at==i);out[s.name]={written(),lines[#lines]};tour.cover.Next.Activated:Fire() end;assert(not tour:on());return out end
	local here=through()
	local french={W="Z",A="Q",Q="A",Z="W",M=",",Semicolon="M"};assert(C.useLayout(function(c) return french[c.Name] or c.Name end))
	local there=through()
	C.layout=nil;C.mapKey=nil;for k,v in kept do C.KeyLabel[k]=v end;C.Help,C.Grammar=help,grammar
	local n=0
	for name,q in here do
		local a,b=q[1],there[name][1]
		-- (the arrows' letters, and the whole keyboard drawn: there Q is the way left)
		if name~="modele" and name~="commandes" then
			if a.Q then n+=1;assert(b.A==(a.A or 0)+a.Q,name..": Q was on "..a.Q.." keys, A is on "..tostring(b.A)) end
			assert(not b.Q,name.." says Q for a key marked A")
		end
		assert(not string.find(there[name][2],"[{}]") and not string.find(q[2],"[{}]"),q[2])
		if string.find(q[2],"Q : ",1,true) then assert(string.find(there[name][2],"A : ",1,true) and not string.find(there[name][2],"Q : ",1,true),there[name][2]) end
	end
	assert(n>=6,"only "..n.." screens have that key")
end)
test("in the game he publishes there is nothing of it",function()
	local build=fs.readFile("build.py")
	assert(string.find(build,"p.name.startswith('Dev')",1,true),"the release takes the Dev* sources")
	for _,f in {"UI","Main.client","HubClient","FightEnd","FightPoster","RankPath"} do assert(not string.find(fs.readFile("src/Client/"..f..".luau"),"require(script.Parent.DevTour",1,true),f.." needs a debug module") end
end)
print("NinjaDuel the tour of the screens: "..passed.." PASS")
