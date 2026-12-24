-- L'interface sans Studio, 2/3 (DEV, 23/12) : une page du vrai code du jeu,
-- à la taille d'écran voulue, écrite en JSON pour tools/ui/dessine.py.
--   lune run tools/ui/apercu.luau SCENE LARGEUR HAUTEUR touch|clavier SORTIE.json
-- (depuis games/ninja-duel ; dessine.py l'appelle lui-même). Les scènes sont en
-- bas. Ni les corps, ni la rue, ni les images qui n'ont pas de fichier ici :
-- c'est la composition d'une page qu'on regarde, pas son rendu final.
local fs=require("@lune/fs")
local process=require("@lune/process")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
local H=require("../../tests/Harness")
local Gui=require("./gui")
local E=roblox.Enum
local scene,W,HT,input,out=process.args[1],tonumber(process.args[2]) or 1292,tonumber(process.args[3]) or 860,process.args[4] or "clavier",process.args[5]
local touch=input=="touch"
Gui.view={X=W,Y=HT}
Gui.notch=tonumber(process.env.ND_UI_ENCOCHE or "") or 0
local okM,metrics=pcall(function() return serde.decode("json",fs.readFile(process.env.ND_UI_MESURES or "/tmp/nd-ui-mesures.json")) end)
if okM then Gui.metrics=metrics end

-- ------------------------------------------------------------------ Roblox
local env=H.envBase
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
local base=typeof
env.typeof=function(v) if type(v)=="table" and Gui.is(v) then return "Instance" end return base(v) end
env.warn=function(...) end
-- time: what is spawned runs, what waits is kept with its hour
local later,now={},0
local function queue(t,fn,...) local a=table.pack(...);table.insert(later,{t=now+(t or 0),fn=function() fn(table.unpack(a,1,a.n)) end}) end
local function run(fn,...) local co=if type(fn)=="thread" then fn else coroutine.create(fn);local ok,err=coroutine.resume(co,...);if not ok and process.env.ND_UI_DIT then print("(fil) "..tostring(err)) end return co end
env.task={spawn=run,defer=function(fn,...) queue(0,run,fn,...) end,delay=function(t,fn,...) queue(t,run,fn,...) end,wait=function(t) if coroutine.isyieldable() then local co=coroutine.running();queue(t or 0,function() coroutine.resume(co,t or 0) end);return coroutine.yield() end return t or 0 end,cancel=function() end}
local frames={}
local function advance(seconds)
	local stop=now+seconds
	for _=1,20000 do
		table.sort(later,function(a,b) return a.t<b.t end)
		local e=later[1]
		if not e or e.t>stop then break end
		table.remove(later,1);now=math.max(now,e.t);pcall(e.fn)
	end
	now=stop
end
local signal=Gui.signal
local playerGui=Gui.new("PlayerGui");playerGui.Name="PlayerGui"
local player=Gui.new("Player");player.Name="ForgeStudio";player.DisplayName="ForgeStudio";player.UserId=1;playerGui.Parent=player
local mouse={Hit=roblox.CFrame.new(),X=0,Y=0};player.GetMouse=function() return mouse end
local services={
	Players={LocalPlayer=player,GetPlayers=function() return {player} end,PlayerAdded=signal(),PlayerRemoving=signal(),GetUserThumbnailAsync=function() return "" end},
	RunService={IsStudio=function() return false end,IsRunning=function() return true end,IsClient=function() return true end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function() return {Disconnect=function() end} end},PreSimulation=signal(),BindToRenderStep=function(_,_,_,fn) table.insert(frames,fn) end,UnbindFromRenderStep=function() end},
	TweenService={Create=function(_,o,_,goal) return {Play=function() for k,v in goal do pcall(function() o[k]=v end) end end,Cancel=function() end,Completed={Connect=function(_,fn) queue(0,fn) end,Once=function(_,fn) queue(0,fn) end,Wait=function() end}} end,GetValue=function(_,a) return a end},
	UserInputService={TouchEnabled=touch,KeyboardEnabled=not touch,MouseEnabled=not touch,GamepadEnabled=false,GetLastInputType=function() return if touch then E.UserInputType.Touch else E.UserInputType.Keyboard end,GetFocusedTextBox=function() end,IsKeyDown=function() return false end,IsMouseButtonPressed=function() return false end,
		GetStringForKeyCode=function(_,k) return "" end,GetMouseLocation=function() return roblox.Vector2.new() end,GetConnectedGamepads=function() return {} end,
		InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),LastInputTypeChanged=signal(),WindowFocused=signal(),WindowFocusReleased=signal(),TextBoxFocused=signal(),GamepadConnected=signal(),GamepadDisconnected=signal(),JumpRequest=signal(),MouseBehavior=E.MouseBehavior.Default,MouseIconEnabled=true,
		GetPropertyChangedSignal=function() return signal() end},
	GuiService={TopbarInset=roblox.Rect.new(if touch then 104 else 162,0,W,58),AutoSelectGuiEnabled=false,GetGuiInset=function() return roblox.Vector2.new(0,58),roblox.Vector2.new() end,GetPropertyChangedSignal=function() return signal() end,IsTenFootInterface=function() return false end},
	TextService={GetTextSize=function(_,s,size) return roblox.Vector2.new(Gui.width(s,"bold",size),size) end},
	StarterGui={SetCore=function() end,SetCoreGuiEnabled=function() end},Lighting=Gui.new("Lighting"),SoundService=Gui.new("SoundService"),CollectionService={GetTagged=function() return {} end,GetInstanceAddedSignal=function() return signal() end,HasTag=function() return false end,AddTag=function() end},
	ContentProvider={PreloadAsync=function() end},HttpService={GenerateGUID=function() return "0" end},MarketplaceService={GetProductInfo=function() error("hors ligne") end},Debris={AddItem=function() end},
}
local baseGame=env.game
services.ReplicatedStorage=setmetatable({FindFirstChild=function() return nil end},{__index=baseGame:GetService("ReplicatedStorage")})
env.game={GetService=function(_,name) return services[name] or baseGame:GetService(name) end}
local world=H.workspace
local camera=Gui.new("Camera");camera.ViewportSize=roblox.Vector2.new(W,HT);world.CurrentCamera=camera
camera.WorldToViewportPoint=function(_,p) return roblox.Vector3.new(p.X,p.Y,10),true end
world.GetAttribute=function() return nil end;world.GetServerTimeNow=function() return 1000 end
world.GetDescendants=function() return {} end;world.DescendantAdded=signal();world.ChildAdded=signal();world.GetChildren=function() return {} end
world.FindFirstChild=world.FindFirstChild or function() return nil end

-- ------------------------------------------------------------------ données
local Fighters=H.load("Shared/Fighters")
local function plate(id,extra)
	local def=Fighters[id]
	local techniques={}
	for _,spec in def.Techniques do table.insert(techniques,{id=spec.Id,name=spec.Name,card=spec.CardName,cost=spec.Cost,remaining=0,condition=true}) end
	local d={id=id,fighterId=id,health=def.Health,maxHealth=def.Health,chakra=def.Chakra*.8,maxChakra=def.Chakra,stamina=100,state="Neutral",subCharges=2,subRegen=0,cue="",dodge=0,pursuit=0,counter=0,seals={},techniques=techniques,tenketsuPoints={},chakraRegen=1,sealed=0,awaken=0,ultimate=57,ultimateReady=false}
	for k,v in extra or {} do d[k]=v end
	return d
end
local function duel(h,b,extra)
	local d={phase="Duel",epoch=1,intro=0,round=1,roundsToWin=2,wins={human=1,bot=0},human=h,bot=b,touch=touch}
	for k,v in extra or {} do d[k]=v end
	return d
end
local kits={state="ready",owned={Leaf=true},mastery={Leaf=520},starter="Leaf",selected="Leaf",masters={GentleFist={ready=true,via="Leaf"}},masterWins={},beaten={},
	trees={Leaf={points=52,free=22,unlocked={"Weights","LearnPrimaryLotus","EntryEconomy"},active={"Weights","LearnPrimaryLotus","EntryEconomy"},mastery=520}},ryo=640,
	style={owned={HeadbandBlue=true,TopTunicNavy=true},equipped={top="TopTunicNavy",headband="HeadbandBlue"}}}
-- (24/12, DEC-070) son rang et l'échelle des rivaux autour de lui (ND_UI_COTE : sa cote)
do
	local Ranked,Rivals=H.load("Shared/Ranked"),H.load("Shared/Rivals")
	local r={rating=tonumber(process.env.ND_UI_COTE) or 1124,games=14,wins=9,peak=1124}
	kits.ranked=Ranked.view(r)
	-- la semaine du tournoi (ND_UI_COUPE : « final », « free » ; sinon à gagner)
	local Story=H.load("Shared/Story")
	local record=Story.new()
	if process.env.ND_UI_COUPE then record.cupWeek="2026-12-25" end
	if process.env.ND_UI_COUPE=="free" then record.final=1;record.finalWeek="2026-12-25" end
	kits.story=Story.of({intro=true,starter="Leaf",record=record,week="2026-12-25"})
	kits.exam=H.load("Shared/Exam").view(nil,if process.env.ND_UI_OUVERT then 1798394400 else 1798102800)
	kits.ladder=Rivals.view("2026-12-25",{week="2026-12-25",d={},won={hana=2,katsu=1,sumi=1},lost={sumi=2},last="sumi",revenge=if process.env.ND_UI_REVANCHE then "sumi" else nil},r,"ForgeStudio")
end

-- ------------------------------------------------------------------ scènes
-- (l'ancienne salle derrière les pages : au village elle est cachée)
local function interface() local UI=H.load("Client/UI");local ui=UI.new(playerGui,function() end);for _,k in {"shell","selection","menu"} do if type(ui[k])=="table" and Gui.is(ui[k]) then ui[k].Visible=false end end return ui,UI end
local function fight(data) local ui=interface();ui:render(data);if touch then
	local T=H.load("Client/TouchControls")
	local ok,t=pcall(T.new,{},function() end,function() return data end,function() end,{locked=true,look=roblox.Vector2.zero})
	if ok then ui.touchPad=t;t.input.touch=true;t.hudOff=ui.hud.Visible==false;pcall(t.render,t,data) else print("(boutons du téléphone) "..tostring(t)) end
end return ui end
local function result(won,extra)
	local ui,UI=interface()
	kits.mastery.Leaf=520
	ui.kits=kits
	local me,him=plate("Leaf",{health=if won then 61 else 0}),plate("Mirage",{health=if won then 0 else 38})
	me.id="PlayerFighter";him.id="AIFighter"
	local p={fighter="Leaf",amount=if won then 110 else 60,mastery=520,need=300,ryo=if won then 235 else 20,firstWin=won or nil,ahead={node={name="Faster Lotus",mastery=0}}}
	for k,v in extra or {} do p[k]=v end
	if p.rival then him.who=p.rival.name end
	ui:render({phase="Result",epoch=2,intro=0,round=3,roundsToWin=2,wins={human=if won then 2 else 1,bot=if won then 1 else 2},human=me,bot=him,winner=if won then me.id else him.id,progress=p,touch=touch})
	return ui,UI
end
-- the village's walk (Client/HubClient over the map), its own screens
local function village()
	local ui=interface()
	local pp={PromptTriggered=signal(),PromptShown=signal(),PromptHidden=signal()}
	services.ProximityPromptService=pp
	local Config=H.load("Shared/Config");Config.Hub=Config.Hub or {};Config.Hub.Enabled=true
	local Hub=H.load("Client/HubClient")
	local ok,hub=pcall(Hub.new,ui,{},function() end,{Enable=function() end,Disable=function() end})
	if not ok then print("(village) "..tostring(hub));return ui end
	kits.challenges8={count=2,need=8,beaten={Legion=true,Lion=true}}
	local good,err=pcall(hub.render,hub,{phase="Selection",kits=kits})
	if not good then print("(village) "..tostring(err)) end
	return ui,hub
end
local SCENES={
	resultat=function() return (result(true)) end,
	defaite=function() return (result(false)) end,
	-- (24/12) un combat classé : gagné contre un rival (deux dépassés), un rang gagné, perdu
	montee=function() return (result(true,{ryo=50,firstWin=false,amount=58,ranked={before=1124,after=1148,delta=24,rank={id="Genin",name="GENIN",from=1100}},rival={name="SUMI",won=true,place=20,from=22,of=33,passed={"SUMI","PAPER YUKI"},next={id="jun",name="JUN THE ECHO",rating=1180},say={who="SUMI",line="Good. You watched me this time."}}})) end,
	rang=function() return (result(true,{ryo=50,firstWin=false,amount=58,ranked={before=1238,after=1262,delta=24,rankUp=true,purse=400,rank={id="Chunin",name="CHUNIN",from=1250}},rival={name="COPPER TETSU",won=true,place=15,from=17,of=33,passed={"COPPER TETSU"},next={id="ito",name="NINE-FINGER ITO",rating=1265},say={who="COPPER TETSU",line="Ow. That was great."}}})) end,
	chute=function() return (result(false,{ryo=20,amount=30,ranked={before=1148,after=1133,delta=-15,rank={id="Genin",name="GENIN",from=1100}},rival={name="JUN THE ECHO",won=false,place=21,from=20,of=33,passed={},next={id="jun",name="JUN THE ECHO",rating=1195,why="revenge"},say={who="JUN THE ECHO",line="You fell really nicely."}}})) end,
	reglages=function() local ui=interface();local p=ui.settings or ui.settingsPanel;if p then p:show("village") end;return ui end,
	coupe=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,"cup");return ui end,
	huit=function() local ui,UI=interface();H.load("Client/EightBoard").new(UI.kit,ui.gui):show({beaten={Legion=true,Lion=true},count=2,need=8});return ui end,
	tableau=function() local ui,UI=interface();local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render({phase="Bracket",cup={seats={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"},me=5,winners={[1]=2,[2]=3},next={match=4,a=7,b=8,roundName="QUARTER-FINAL",lineA="You see the blow. You do not see the one behind it.",lineB="The outcome was decided before you stepped in."},build={spent=100,budget=100}}});return ui end,
	histoire=function() local ui,UI=interface();local s=H.load("Client/StoryScene").new(UI.kit,ui.gui,function() end);local ids={};for k in H.load("Shared/Story").Scenes or {} do table.insert(ids,k) end table.sort(ids);s:play(process.env.ND_UI_SCENE or ids[1],"Chapter 1  •  The invitation");return ui end,
	village=function() local ui=village();advance(tonumber(process.env.ND_UI_APRES or "8"));return ui end,
	menu=function() local ui,hub=village();if hub then hub:toggleMenu(true) end;advance(1);return ui end,
	carte=function() local ui,hub=village();if hub and hub.map then hub.map:openBig() end;return ui end,
	maitre=function() local ui,hub=village();if hub then advance(8);local ok,err=pcall(hub.showCard,hub,process.env.ND_UI_MAITRE or "GentleFist");if not ok then print("(fiche) "..tostring(err)) end;advance(.5);pcall(hub.showHud,hub) end;return ui end,
	vestiaire=function() local ui=interface();if ui.wardrobe then ui.wardrobe:show(kits) end;return ui end,
	foret=function() local ui=fight(duel(plate("Leaf",{name="FORGESTUDIO",subCharges=0}),plate("Lion",{name="FOREST BANDIT",cue="HIT = Q TO ESCAPE"}),{first={title="WATCH OUT!",line="He's faster than he looks."},firstSlot=nil,tutorial={index=2,total=6,title="He's open: hit him",key="LMB X3",pad="□ ×3",touch="STRIKE three times",id="hit",first=true,coach=true}}));return ui end,
	mots=function() return fight(duel(plate("Leaf",{awakenReady=true,cue="PARRY • HIT BACK",ultimate=100,ultimateReady=true,health=30}),plate("Mirage",{health=88,awaken=7.2}),{round=2,wins={human=1,bot=1},bodies={{owner="Leaf",kind="clone"},{owner="Leaf",kind="clone"},{owner="Mirage",kind="clone"},{owner="Mirage",kind="clone"},{owner="Mirage",kind="clone"}}})) end,
	joueurs=function() local ui,UI=interface();local remote={OnClientEvent=signal(),FireServer=function() end}
		local L=H.load("Client/LobbyPanel").new(ui,remote,UI.kit);L:toggle(true)
		L:receive({kind="list",players={{id=2,name="Kaito_88",state="free",fighter="Legion",friend=true,here=true},{id=3,name="MinaTheStorm",state="duel",fighter="Lion"},{id=4,name="x_Renji_x",state="training",fighter="Sand",here=true},{id=5,name="Yumi",state="free",fighter="Copycat",dnd=true}}})
		if process.env.ND_UI_DEFI then L:receive({kind="invite",id=9,from="Kaito_88",fromId=2,fighter="Legion",remaining=20}) end
		return ui end,
	gains=function() local ui,hub=village();if hub and hub.gains then advance(8)
		local a={ryo=405,mastery=92,level=2,kit="Leaf"};local b={ryo=640,mastery=128,level=3,kit="Leaf"}
		local ok,err=pcall(function() hub.gains:showPurse({was=a,now=b});if process.env.ND_UI_GAIN=="niveau" then hub.gains:showMoment({kind="level",kit="Leaf",level=3,points=11}) else hub.gains:showNews({kind="learn",name="Faster Lotus",cost=5,id="x",more=1}) end end);if not ok then print("(gains) "..tostring(err)) end end return ui end,
	cibles=function() local ui,UI=interface();local v=H.load("Client/SoloView").new(UI.kit,ui.gui,function() end);local kind=process.env.ND_UI_SOLO or "targets"
		player:SetAttribute("NinjaSolo",kind);player:SetAttribute("NinjaSoloAt",988.4);player:SetAttribute("NinjaSoloUp",if process.env.ND_UI_DEBUT then "11111111" else "11001101");player:SetAttribute("NinjaSoloMisses",1);player:SetAttribute("NinjaSoloNext",if process.env.ND_UI_DEBUT then 1 else 4)
		local ok,err=pcall(v.frame,v,.02);if not ok then print("(cibles) "..tostring(err)) end
		-- ND_UI_FIN: the end's card. "or", "argent", "bronze", "fini", "rate", "gagne", "perdu"
		local fin=process.env.ND_UI_FIN
		if fin then
			local E=H.load("Client/SoloView").endLines
			local ends={["or"]={"finish",2583,2790,60,true},argent={"finish",3310,2790,12},bronze={"finish",4210,4390,12,true},fini={"finish",9120,4390,0},rate={"fail:teleport"},gagne={"won",nil,nil,20},perdu={"lost",nil,nil,8}}
			v:stampShow(E(table.unpack(ends[fin] or ends["or"],1,5)))
		end
		return ui end,
	champion=function() local ui,UI=interface();local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render({phase="Champion",cup={seats={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"},me=5,champion=5,winners={[1]=2,[2]=3,[3]=5,[4]=7,[5]=2,[6]=5,[7]=5},over=true,reward={amount=150,ryo=300}}});return ui end,
	suivi=function() local ui,UI=interface();local d=duel(plate("GentleFist"),plate("Lion"),{spectate=true,cup={next={roundName="QUARTER-FINAL"}}});ui:render(d);local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render(d);return ui end,
	rideau=function() local ui=interface();H.load("Client/Curtain").start(playerGui,{loading=true,progress=.6});return ui end,
	touches=function() local ui=fight(duel(plate("Leaf"),plate("Mirage")));ui:toggleControls()
		-- (Main.client: his buttons go under a sheet)
		for _,g in playerGui:GetChildren() do if g.Name=="NinjaTouch" then g.Enabled=false end end
		if process.env.ND_UI_MANETTE then ui:buildControls("pad") end
		return ui end,
	attente=function() local ui=interface();ui:render({phase="Queue",queue={since=12,fighter="Leaf",code=process.env.ND_UI_CODE}});return ui end,
	entrainement=function() return fight(duel(plate("Leaf"),plate("Mirage"),{tutorial={index=3,total=9,title="Break his guard",key="RMB",pad="△",touch="HEAVY",id="break"}})) end,
	voyou=function() local ui,UI=interface();H.load("Client/RacketPanel").new(UI.kit,ui.gui,function() end):show({id=7,name="Ryoji",line="Your Ryō or we fight.",ask=120,win=200,lose=60,ryo=640},0);return ui end,
	duel=function() return fight(duel(plate("Leaf",{health=96,ultimate=100,ultimateReady=true}),plate("Mirage",{health=70}),{})) end,
	noms=function() return fight(duel(plate("Leaf",{health=140}),plate("Mirage",{subCharges=1}),{round=3,wins={human=1,bot=1}})) end,
	lecon=function() return fight(duel(plate("Leaf"),plate("GentleFist"),{tutorial={index=3,total=9,title="Run up the wall, then rebound",key="MOVE INTO THE WALL, THEN SPACE",pad="× AT THE WALL",touch="Push into the wall, then JUMP",id="wall"}})) end,
	coach=function() return fight(duel(plate("Leaf"),plate("GentleFist"),{first={title="WATCH OUT!",line=""},tutorial={index=1,total=6,title="He's attacking: guard",key="HOLD F",pad="L1",touch="Hold GUARD",id="guard",first=true,coach=true}})) end,
	defi=function() local ui=fight(duel(plate("Leaf"),plate("Legion"),{intro=2}))
		local FaceCam={new=function() return {watch=function() end,step=function() end,update=function() end} end}
		local head=Gui.new("Part");head.Name="Head";head.Position=roblox.Vector3.new(W*.5,HT*.37,0);head.Size=roblox.Vector3.new(0,0,0)
		local rival=Gui.new("Model");head.Parent=rival
		ui.intro.Visible=true
		ui.dareOver=0
		ui:dare(duel(plate("Leaf"),plate("Legion"),{dare={kit="Legion",line="Hey! You! Fight me, right here, right now!",lineFor=1.6,vsFor=1.5,at=999.5}}),nil,rival,FaceCam,0)
		return ui end,
	vs=function() local ui=fight(duel(plate("Leaf"),plate("Mirage"),{intro=2}))
		local FaceCam={new=function() return {watch=function() end,step=function() end,update=function() end} end}
		ui:dare(duel(plate("Leaf"),plate("Mirage"),{dare={kit="Mirage",line="Show me.",lineFor=.4,vsFor=1.5,at=999.4}}),nil,nil,FaceCam,0)
		return ui end,
	ultime=function() local ui=interface()
		pcall(H.load,"Client/Effects") -- (it hands UltimateFX its tools)
		local FX=H.load("Client/UltimateFX");local fx={}
		FX.banner(fx,process.env.ND_UI_ULTIME or "128 PALMS",roblox.Color3.fromRGB(196,200,255),30)
		FX.textPop(fx,process.env.ND_UI_MOT or "64 PALMS",roblox.Color3.fromRGB(230,234,255),if process.env.ND_UI_GRAND then "big" else nil,30)
		return ui end,
	arbre=function() local ui=interface();ui.treePanel:show("Leaf",kits);local b=tonumber(process.env.ND_UI_BRANCHE or "");if b then ui.treePanel.branch=b;ui.treePanel.selected=nil;ui.treePanel:draw() end return ui end,
	ninja=function() local ui=interface();ui.treePanel:show("Leaf",kits);ui.treePanel.tab="ninja";ui.treePanel.branch=nil;ui.treePanel.selected=nil;ui.treePanel:draw();return ui end,
	boutique=function() local ui=interface();ui.shopPanel:show(kits,"KITS","shop");return ui end,
	marche=function() local ui=interface();ui.shopPanel:show(kits,"OUTFIT","market");return ui end,
	capes=function() local ui=interface();ui.shopPanel:show(kits,"OUTFIT","market");advance(.2);local b=ui.shopPanel.body;ui.shopPanel.hold.Size=ui.shopPanel.hold.Size;b.CanvasPosition=roblox.Vector2.new(0,tonumber(process.env.ND_UI_BAS or "2200"));return ui end,
	creation=function() local ui,UI=interface();local C=H.load("Client/CreatorPanel");local c=C.new(UI.kit,ui.gui,function() end);c.step=tonumber(process.env.ND_UI_ETAPE or "1");c:show();return ui end,
	inscription=function() local ui,UI=interface();local Cup=H.load("Client/CupEntry");local c=Cup.new(UI.kit,ui.gui,function() end);c:show("Leaf",{active=kits.trees.Leaf.active});return ui end,
	rivaux=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,process.env.ND_UI_ONGLET or "rivals");return ui end,
	classe=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,"ladder");return ui end,
}
if not scene or not SCENES[scene] then local l={};for k in SCENES do table.insert(l,k) end table.sort(l);print("scènes : "..table.concat(l,", "));process.exit(1) end
SCENES[scene]()
advance(1.2)
for _=1,2 do Gui.settle(playerGui) end
-- the ink over the pages (Client/InkSkin), as in the game
local Skin=H.load("Client/InkSkin")
local skin=Skin.new()
for _,d in playerGui:GetDescendants() do local ok,err=pcall(skin.visit,skin,d);if not ok and process.env.ND_UI_DIT then print("(encre) "..tostring(err)) end end
-- the largest sizes in step with their page (Client/TextFit), as in the game
do
	local Fit=H.load("Client/TextFit")
	for _,d in playerGui:GetDescendants() do
		if d.ClassName=="UITextSizeConstraint" then d.MaxTextSize=Fit.cap(d.MaxTextSize,Fit.product(Fit.scalesOver(d,playerGui))) end
	end
end
Gui.settle(playerGui)
advance(.1)

local screens={}
for i,g in playerGui:GetChildren() do if g.ClassName=="ScreenGui" and g.Enabled then table.insert(screens,{g=g,i=i}) end end
table.sort(screens,function(a,b) if a.g.DisplayOrder~=b.g.DisplayOrder then return a.g.DisplayOrder<b.g.DisplayOrder end return a.i<b.i end)
local list={}
for _,s in screens do table.insert(list,Gui.dump(s.g)) end
local images={}
local okU,Assets=pcall(H.load,"Shared/UIAssets")
if okU then
	local function walk(t,depth) for k,v in t do if type(v)=="string" and string.find(v,"rbxassetid") then images[v]=k elseif type(v)=="number" and v>1e6 and type(k)=="string" then images["rbxassetid://"..string.format("%d",v)]=k elseif type(v)=="table" and depth<4 then walk(v,depth+1) end end end
	walk(Assets,0)
end
fs.writeFile(out,serde.encode("json",{w=W,h=HT,notch=Gui.notch,scene=scene,screens=list,images=images,bar={services.GuiService.TopbarInset.Min.X,services.GuiService.TopbarInset.Max.Y}}))
for line in Gui.refused do print("(Roblox refuserait) "..line) end
print("écrit "..out)
