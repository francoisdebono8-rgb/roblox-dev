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
env.warn=function(...) if process.env.ND_UI_DIT then print("(avertit)",...) end end
-- time: what is spawned runs, what waits is kept with its hour
local later,now,turn={},0,0
local function queue(t,fn,...) local a=table.pack(...);turn+=1;table.insert(later,{t=now+(t or 0),n=turn,fn=function() fn(table.unpack(a,1,a.n)) end}) end
local function run(fn,...) local co=if type(fn)=="thread" then fn else coroutine.create(fn);local ok,err=coroutine.resume(co,...);if not ok and process.env.ND_UI_DIT then print("(fil) "..tostring(err)) end return co end
env.task={spawn=run,defer=function(fn,...) queue(0,run,fn,...) end,delay=function(t,fn,...) queue(t,run,fn,...) end,wait=function(t) if coroutine.isyieldable() then local co=coroutine.running();queue(math.max(t or 0,1/60),function() local ok,err=coroutine.resume(co,t or 0);if not ok and process.env.ND_UI_DIT then print("(fil) "..tostring(err)) end end);return coroutine.yield() end return t or 0 end,cancel=function() end}
local frames={}
local function advance(seconds)
	local stop=now+seconds
	for _=1,20000 do
		-- (26/12 : ce qui attend à la même heure passe dans l'ordre, sinon qui attend une image faite
		-- en mémoire pouvait passer toujours avant qui la fait)
		table.sort(later,function(a,b) if a.t~=b.t then return a.t<b.t end return a.n<b.n end)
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
	-- (ND_UI_BARRE : où finissent les boutons de Roblox ; 0 pour comparer avec une maquette, qui ne les a pas)
	GuiService={TopbarInset=roblox.Rect.new(tonumber(process.env.ND_UI_BARRE or "") or (if touch then 104 else 162),0,W,58),AutoSelectGuiEnabled=false,GetGuiInset=function() return roblox.Vector2.new(0,58),roblox.Vector2.new() end,GetPropertyChangedSignal=function() return signal() end,IsTenFootInterface=function() return false end},
	TextService={GetTextSize=function(_,s,size) return roblox.Vector2.new(Gui.width(s,"bold",size),size) end},
	StarterGui={SetCore=function() end,SetCoreGuiEnabled=function() end},Lighting=Gui.new("Lighting"),SoundService=Gui.new("SoundService"),CollectionService={GetTagged=function() return {} end,GetInstanceAddedSignal=function() return signal() end,HasTag=function() return false end,AddTag=function() end,GetTags=function() return {} end,RemoveTag=function() end},
	ContentProvider={PreloadAsync=function() end},HttpService={GenerateGUID=function() return "0" end},MarketplaceService={GetProductInfo=function() error("hors ligne") end},Debris={AddItem=function() end},
}
-- (26/12) les images faites en mémoire (Client/Ink, Client/InkArt) : le vrai code les déplie ici, avec le vrai
-- zstd ; dessine.py les reçoit en fichiers
local made={}
do
	local of={}
	for i,c in string.split("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/","") do of[string.byte(c)]=i-1 end
	services.EncodingService={
		Base64Decode=function(_,b)
			local n=buffer.len(b)
			local pad=0
			while n>0 and buffer.readu8(b,n-1-pad)==61 do pad+=1 end
			local out=buffer.create(n//4*3-pad)
			local at,size=0,n//4*3-pad
			for i=0,n-4,4 do
				local v=(of[buffer.readu8(b,i)] or 0)*262144+(of[buffer.readu8(b,i+1)] or 0)*4096+(of[buffer.readu8(b,i+2)] or 0)*64+(of[buffer.readu8(b,i+3)] or 0)
				buffer.writeu8(out,at,v//65536)
				if at+1<size then buffer.writeu8(out,at+1,v//256%256) end
				if at+2<size then buffer.writeu8(out,at+2,v%256) end
				at+=3
			end
			return out
		end,
		DecompressBuffer=function(_,b) return buffer.fromstring(serde.decompress("zstd",buffer.tostring(b))) end,
	}
	services.AssetService={
		CreateEditableImage=function(_,o)
			local im={Size=o.Size,id=#made+1};table.insert(made,im)
			function im.WritePixelsBuffer(self,_,_,px) self.px=px end
			function im.Destroy() end
			return im
		end,
		CreateDataModelContentAsync=function(_,content) return E.CreateContentResult.Success,content end,
	}
	env.Content={fromObject=function(im) return {made=im} end}
end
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
-- (26/12) un combattant et un combat inventés : ceux de la visite des écrans dans Studio (Client/DevTour)
local Tour=H.load("Client/DevTour")
local plate=Tour.plate
local function duel(h,b,extra) local d=Tour.duel(h,b,{touch=touch});for k,v in extra or {} do d[k]=v end;return d end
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
-- (26/12) les écrans du DESIGN allumés
local function new(o)
	-- (lus d'avance : un module lu depuis un fil rend la main à Lune, qui ne la redonne qu'après le dessin)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local kit=process.env.ND_UI_KIT or "Lion"
	local case=process.env.ND_UI_CAS
	local h,b=plate(kit),plate("Mirage")
	h.who="FORGESTUDIO";b.who="THE WANDERER"
	h.id,b.id="PlayerFighter","AIFighter"
	local function at(p,life,chakra,subs) p.health=p.maxHealth*life;p.chakra=p.maxChakra*chakra;p.subCharges=subs end
	at(h,.82,if o.hit then .20 else .62,2);at(b,if o.hit then .31 else .55,.8,1)
	h.ultimate=100;h.ultimateReady=true
	if o.hit then h.ultimateSay="TOO FAR";b.comboHits=7;h.techniques[1].remaining=3;h.techniques[2].remaining=4 else h.techniques[2].remaining=6 end
	local extra={wins={human=0,bot=0}}
	if case=="page" then
		h.sealReady={};for i,s in Fighters[kit].SealJutsu do h.sealReady[i]={id=s.Id,cost=s.Cost,remaining=if i==2 then 3.2 else 0} end
		extra.sealPage=true
	elseif case=="dur" then
		h.techniques[1].locked=true;h.techniques[3].condition=false;h.techniques[3].requires="Target";h.ultimateReady=false;h.ultimateSay=nil;h.ultimate=57
		h.tenketsuPoints={"a","b"};h.chakraRegen=.6;b.fighterId="GentleFist";b.awaken=7.2;b.health=b.maxHealth*.2
		h.cue="KNOCK AWAY • E TO CHASE";h.awakenReady=true;extra.wins={human=1,bot=1};extra.round=3;b.comboHits=14
		extra.bodies={{owner=b.id,kind="clone"},{owner=b.id,kind="clone"}}
	elseif case=="technique" or case=="partie" then
		-- (26/12) la manche d'une seule technique : la sienne, puis partie
		extra.lastJutsu=true;extra.round=3;extra.wins={human=1,bot=1};h.last={slot=2,used=case=="partie"};h.ultimateReady=false;h.ultimateSay=nil;h.ultimate=0
		for i,t in h.techniques do t.closed=i~=2 or case=="partie" or nil;t.remaining=0 end
	elseif case=="ecole" then
		-- (26/12) son premier combat, avec les vraies lignes de Server/Coach : ND_UI_LECON (guard, strike, escape, grab, tool,
		-- signature, move), ND_UI_SU (combien il en sait), ND_UI_FAIT=1 (elle vient d'être faite)
		local Coach=H.load("Server/Coach")
		local s={human={def=Fighters[kit],events={Hit=2}},coach={current=Coach.ById[process.env.ND_UI_LECON or "guard"],count=tonumber(process.env.ND_UI_SU or "2"),skip=tonumber(process.env.ND_UI_MOINS or "3"),base={},doneAt=if process.env.ND_UI_FAIT then 1 else nil}}
		extra.first="duel";extra.firstSlot=Coach.slotOf(s.human);extra.tutorial=Coach.snapshot(s);extra.lesson=Coach.progress(s)
		if process.env.ND_UI_NUES then extra.bare=true;h.techniques={};extra.firstSlot=nil end
	elseif case=="formation" then
		-- un kit qu'il essaie : une étape de Server/Tutorial, ND_UI_ETAPE « titre|clavier|manette|id|rang|sur »
		local p={};for v in string.gmatch((process.env.ND_UI_ETAPE or "Run up the wall, then rebound|Move into the wall, then SPACE|Push into the wall, then ×|wall|6|22").."|","([^|]*)|") do table.insert(p,v) end
		extra.tutorial={title=p[1],key=p[2],pad=p[3],id=p[4],index=tonumber(p[5]),total=tonumber(p[6]),got=tonumber(p[7] or ""),of=tonumber(p[8] or "")}
	end
	local whole=duel(h,b,extra)
	local before=table.clone(b);if o.hit then before.health=b.maxHealth*.55 end
	local mine=table.clone(h);mine.techniques={};for i,t in h.techniques do mine.techniques[i]=table.clone(t);if t.remaining>0 then mine.techniques[i].remaining=({9,9.7,9,9})[i] end end
	local first=table.clone(whole);first.human,first.bot=mine,before
	local ui=fight(first)
	-- les deux corps filmés : une tête, ses cheveux, son torse, debout face à face
	local function body(x,yaw,skin,hair,cloth)
		local m=Gui.new("Model")
		local at=roblox.CFrame.new(x,0,0)*roblox.CFrame.Angles(0,math.rad(yaw),0)
		local parts={}
		for _,p in {{"Head",{0,4.5,0},{1.2,1.2,1.2},skin},{"UpperTorso",{0,3.05,0},{2,1.6,1},cloth},{"Hair",{0,5.02,.05},{1.34,.42,1.34},hair},{"HairBack",{0,4.6,.5},{1.3,1,.34},hair},{"Headband",{0,4.78,0},{1.26,.2,1.26},roblox.Color3.fromRGB(70,84,120)}} do
			local part=Gui.new("Part",m)
			part.Name=p[1];part.Size=roblox.Vector3.new(table.unpack(p[3]));part.Color=p[4];part.CFrame=at*roblox.CFrame.new(table.unpack(p[2]));part.Position=part.CFrame.Position
			parts[p[1]]=part
			if p[1]~="Head" then local j=Gui.new("WeldConstraint",m);j.Part0=parts.Head;j.Part1=part end
		end
		local face=Gui.new("Decal",parts.Head);face.Transparency=0;face.Texture="rbxasset://face"
		m.Parent=playerGui
		return m
	end
	local rgb=roblox.Color3.fromRGB
	local me,him=body(-3,-90,rgb(236,200,160),rgb(92,62,46),rgb(214,40,40)),body(3,90,rgb(232,204,172),rgb(70,72,92),rgb(40,56,150))
	local function film(d) for _=1,8 do for _,fn in frames do pcall(fn,1/60) end;local ok,err=pcall(ui.faceCams,ui,d,me,him);if not ok then print("(visages) "..tostring(err)) end;advance(1/60) end end
	film(first)
	advance(.5)
	ui:render(whole)
	if ui.touchPad then ui.touchPad:render(whole) end
	film(whole)
	return ui
end
-- (26/12) un corps entier en blocs, articulé comme celui de Roblox (R15), pour les pages où il pose
local function figure(skin,hair,cloth,legs)
	local V,CF=roblox.Vector3.new,roblox.CFrame
	local m=Gui.new("Model");m.Name="Ninja"
	local parts={}
	local function part(name,size,color) local p=Gui.new("Part",m);p.Name=name;p.Size=V(table.unpack(size));p.Color=color;p.CFrame=CF.new();parts[name]=p;return p end
	part("HumanoidRootPart",{2,2,1},skin).Transparency=1
	part("LowerTorso",{2,.4,1},legs);part("UpperTorso",{2,1.6,1},cloth);part("Head",{1.2,1.2,1.2},skin)
	-- (27/12, DESIGN : « têtes coupées droit ») ND_UI_CHEVEUX : jusqu'où montent ses cheveux au-dessus du milieu de sa tête (studs)
	local top=tonumber(process.env.ND_UI_CHEVEUX or "") or .73
	part("Hair",{1.34,top-.31,1.34},hair);part("HairBack",{1.3,.9,.34},hair);part("Headband",{1.26,.2,1.26},roblox.Color3.fromRGB(70,84,120));part("Belt",{2.06,.3,1.06},roblox.Color3.fromRGB(226,72,60))
	for _,side in {"Left","Right"} do
		part(side.."UpperArm",{1,1.17,1},cloth);part(side.."LowerArm",{1,1.05,1},skin);part(side.."Hand",{1,.3,1},skin)
		part(side.."UpperLeg",{1,1.22,1},legs);part(side.."LowerLeg",{1,1.19,1},legs);part(side.."Foot",{1,.3,1},roblox.Color3.fromRGB(30,34,60))
	end
	local function joint(name,a,b,c0,c1) local j=Gui.new("Motor6D",parts[b]);j.Name=name;j.Part0=parts[a];j.Part1=parts[b];j.C0=CF.new(table.unpack(c0));j.C1=CF.new(table.unpack(c1)) end
	joint("Root","HumanoidRootPart","LowerTorso",{0,-1,0},{0,-.2,0});joint("Waist","LowerTorso","UpperTorso",{0,.2,0},{0,-.8,0});joint("Neck","UpperTorso","Head",{0,.8,0},{0,-.6,0})
	joint("Hair","Head","Hair",{0,.31+(top-.31)/2,.05},{0,0,0});joint("HairBack","Head","HairBack",{0,.1,.5},{0,0,0});joint("Headband","Head","Headband",{0,.28,0},{0,0,0});joint("Belt","LowerTorso","Belt",{0,.2,0},{0,0,0})
	for _,e in {{"Left",-1},{"Right",1}} do
		local s,k=e[1],e[2]
		joint(s.."Shoulder","UpperTorso",s.."UpperArm",{k,.563,0},{-.5*k,.394,0});joint(s.."Elbow",s.."UpperArm",s.."LowerArm",{0,-.334,0},{0,.259,0});joint(s.."Wrist",s.."LowerArm",s.."Hand",{0,-.501,0},{0,.125,0})
		joint(s.."Hip","LowerTorso",s.."UpperLeg",{.5*k,-.2,0},{0,.421,0});joint(s.."Knee",s.."UpperLeg",s.."LowerLeg",{0,-.401,0},{0,.379,0});joint(s.."Ankle",s.."LowerLeg",s.."Foot",{0,-.547,0},{0,.102,0})
	end
	local face=Gui.new("Decal",parts.Head);face.Transparency=0;face.Texture="rbxasset://face"
	m.Parent=playerGui
	return m
end
-- Le corps debout : chaque pièce à sa place, du bassin aux pieds (sans pose, elles sont toutes au même point).
local function stand(model)
	local joints={}
	for _,j in model:GetDescendants() do if j:IsA("Motor6D") then joints[j.Part0]=joints[j.Part0] or {};table.insert(joints[j.Part0],j) end end
	local function down(part) for _,j in joints[part] or {} do j.Part1.CFrame=part.CFrame*j.C0*j.C1:Inverse();down(j.Part1) end end
	down(model:FindFirstChild("HumanoidRootPart"))
end
-- la fin d'un combat (Client/FightEnd) : ND_UI_CAS : « classe », « adepte », « tournoi », « foret », « seul »
local function ending(won)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local case=process.env.ND_UI_CAS
	local ui=interface();ui.kits=kits
	local h,b=plate("Leaf",{health=if won then 61 else 0,who="FORGESTUDIO"}),plate("Mirage",{who="THE WANDERER"})
	h.id="PlayerFighter";b.id="AIFighter";b.health=if won then 0 else b.maxHealth*.12
	local fightOn=duel(h,b,{wins={human=1,bot=1},round=3})
	b.comboHits=7
	ui:render(fightOn)
	if ui.ending then ui.ending.seen.seconds=102 end
	b.comboHits=0
	local p={fighter="Leaf",gained=true,amount=if won then 110 else 60,mastery=520,need=300,ryo=if won then 180 else 40,ahead={node={name="Faster Lotus",mastery=0}}}
	if case=="classe" then p.ranked={before=1124,after=if won then 1146 else 1115,delta=if won then 22 else -9,rank={id="Genin",name="GENIN",from=1100}};p.rival={name="SUMI",won=won,place=20,from=22,of=33,passed=if won then {"SUMI","PAPER YUKI"} else {},next={id="jun",name="JUN THE ECHO",rating=1180},say={who="SUMI",line="Good. You watched me this time."}};b.who="SUMI" end
	if case=="adepte" then p.mastery=606;p.firstWin=won end
	if case=="rang" then p.ranked={before=1438,after=1462,delta=24,rankUp=true,purse=700,rank={id="Jonin",name="JONIN",from=1450,index=4,emblem="silver"}} end
	local over={phase="Result",epoch=1,intro=0,round=3,roundsToWin=2,wins={human=if won then 2 else 1,bot=if won then 1 else 2},human=h,bot=b,winner=if won then h.id else b.id,progress=p,touch=touch}
	if case=="seul" then over.roundsToWin=1;over.wins={human=1,bot=0} end
	if case=="tournoi" then over.cup={me=1,seats={"Leaf"},next={roundName="SEMI-FINAL",round=2}} end
	if case=="foret" then over.progress={forest={say={who="THE BANDIT",line="Fine. Keep your scroll."}}};over.roundsToWin=1 end
	local rgb=roblox.Color3.fromRGB
	local me,him=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78)),figure(rgb(232,204,172),rgb(70,72,92),rgb(120,44,58),rgb(48,54,78))
	ui:render(over)
	for _=1,3 do ui:render(over);pcall(ui.faceCams,ui,over,me,him);for _,fn in frames do pcall(fn,1/60) end;advance(1/60) end
	-- (la carte est montrée une fois posée : son horloge est la vraie)
	if ui.ending then ui.ending.shownAt=os.clock()-(tonumber(process.env.ND_UI_APRES or "") or 5);ui.ending.settled=false;local ok,err=pcall(ui.ending.step,ui.ending,1/60);if not ok then print("(fin) "..tostring(err)) end end
	for _=1,90 do for _,fn in frames do pcall(fn,1/60) end;advance(1/30) end
	ui.earningUntil=nil;ui:render(over)
	if ui.ending then pcall(ui.ending.step,ui.ending,1/60) end
	-- un rang gagné : sa page (Client/RankUp)
	if case=="rang" and ui.ending then
		local e=ui.ending
		if e.passage then e.passage:close() end
		e.risen=nil;e.shownAt=os.clock()-9;ui:render(over)
		for _=1,3 do pcall(ui.faceCams,ui,over,me,him);advance(1/60) end
		if e.passage then
			e.passage:see(me);if e.passage.body then e.passage.body.born=0 end
			e.passage.t0=os.clock()-(tonumber(process.env.ND_UI_APRES or "") or 9);local ok,err=pcall(e.passage.step,e.passage);if not ok then print("(rang) "..tostring(err)) end
		end
	end
	return ui
end
-- (26/12) ce sur quoi un duel s'ouvre (Client/FightPoster) : l'affiche ; les noms (ND_UI_CAS=autre : le second plan) ;
-- une manche (ND_UI_CAS=derniere) ; BEGIN. ND_UI_APRES : à quel instant (s)
local function opening(kind)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local case=process.env.ND_UI_CAS
	local ui=interface();ui.kits=table.clone(kits)
	ui.kits.ranked={rating=1290,rank={id="Chunin",name="CHUNIN",from=1250},games=40,wins=26,peak=1290,run=12}
	local h,b=plate("Lion",{who=process.env.ND_UI_NOM or "FORGESTUDIO"}),plate("Mirage",{who=process.env.ND_UI_AUTRE or "THE WANDERER",whoSub="WANTS YOUR HEADBAND"})
	h.id="PlayerFighter";b.id="AIFighter"
	local now=H.load("Client/UI").serverNow()
	local data=duel(h,b,{intro=2,wins={human=0,bot=0},site={place="The great bridge"}})
	if kind=="affiche" then data.dare={kit="Mirage",who="THE WANDERER",line="Give me that.",lineFor=1.6,vsFor=1.5,at=now-1.7} end
	if kind=="manche" then data.round=if case=="derniere" then 3 else 2;data.wins={human=if case=="derniere" then 1 else 0,bot=1} end
	if kind=="begin" then data.intro=.6 end
	if kind=="ko" then data.intro=.6;ui:render(data);advance(.7);data.intro=0;data.ko=true;data.bot.health=0 end
	-- (26/12) la manche d'une seule technique, annoncée (Server/LastJutsu)
	if case=="technique" then
		data.round=3;data.wins={human=1,bot=1};data.lastJutsu=true;h.last={slot=2,used=false}
		for i,t in h.techniques do if i~=2 then t.closed=true end end
	end
	ui:render(data)
	local rgb=roblox.Color3.fromRGB
	local me,him=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78)),figure(rgb(232,204,172),rgb(70,72,92),rgb(120,44,58),rgb(48,54,78))
	for _=1,4 do ui:render(data);local ok,err=pcall(ui.faceCams,ui,data,me,him);if not ok then print("(corps) "..tostring(err)) end;advance(1/60) end
	local p=ui.poster
	if p then
		p.t0=os.clock()-(tonumber(process.env.ND_UI_APRES or "") or (if case=="autre" then 1.6 else 1))
		for _,b_ in p.bodies do if b_ then b_.born=0 end end
		local ok,err=pcall(p.step,p);if not ok then print("(affiche) "..tostring(err)) end
	end
	return ui
end
local function gain(kind)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkPictures","InkFlare","InkTech","InkTech1","InkDuel"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local case=process.env.ND_UI_CAS
	local rgb=roblox.Color3.fromRGB
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78))
	stand(me)
	local ui,hub=village()
	me:FindFirstChild("HumanoidRootPart").AssemblyLinearVelocity=roblox.Vector3.new(0,0,9)
	player.Character=me
	if not (hub and hub.gains) then print("(gains) pas de village") return ui end
	local g=hub.gains
	advance(9)
	local hud=hub.ink and hub.ink.hud4
	if case=="but" and hud then hud:fill({head="CHOOSE YOUR INSPIRATION",sub="The Loudmouth, the Avenger or the Hard Worker"});hud:say();hud.clear=true end
	for _=1,40 do for _,fn in frames do pcall(fn,1/30) end;advance(1/30) end
	if case=="but" and hud then hud:say();for _=1,60 do pcall(hud.step,hud,1/30) end end
	local was={ryo=1240,mastery=538,level=6,kit="Lion",free=3};local now={ryo=1280,mastery=560,level=6,kit="Lion",free=3}
	g.picture=now
	local ok,err=pcall(function()
		g:showPurse({was=was,now=now})
		if kind=="niveau" then
			if case=="aura" then now.aura={tier=3,name="LEGEND AURA"};g:showMoment({kind="aura",name="LEGEND AURA"})
			else g:showMoment({kind="level",kit="Lion",level=if case=="dix" then 28 else 7,points=3}) end
		elseif case=="tenue" then g:showNews({kind="wear",name="Night Jacket",price=1200,slot="top",id="x",more=0})
		elseif case=="rang" then g:showNews({kind="near",name="CHUNIN"})
		else g:showNews({kind="learn",name="Learn the Wire Trap",cost=1,id="x",more=0}) end
	end)
	if not ok then print("(gains) "..tostring(err)) end
	for _=1,3 do advance(1/60) end
	local d=g.drawn
	if not d then print("(gains) pas de dessin") return ui end
	local at=tonumber(process.env.ND_UI_APRES or "") or 1.6
	-- (son corps vient une image ou deux après la page)
	for _=1,90 do if kind~="niveau" or (d.level and d.level.body) then break end;advance(1/60) end
	for _=1,3 do
		if d.p then d.p.t0=os.clock()-at end
		if d.t1 then d.t1=os.clock()-at end
		if d.level then d.level.t0=os.clock()-at;if d.level.body then d.level.body.born=0 end end
		local fine,why=pcall(d.step,d,1/60);if not fine then print("(gains) "..tostring(why)) end
		advance(1/60)
	end
	-- (l'image est prise à cet instant : ses horloges ne courent plus)
	d.step=function() end
	return ui
end
-- What the village tells him, over a screen: the DESIGN's own five examples (« annonces »).
local function says(case,where)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkPictures","InkDuel"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local Say=H.load("Client/Say")
	local none=function() end
	local all={coup={"strike","Clumsy Riku hit you. Hit back to fight",{from=os.clock()-100,long=500}},demande={"duels","Asked Sumi for a duel. Waiting",{hold=true,words="Take it back",act=none}},
		non={"players","Paper Yuki said no"},sauvegarde={"close","Nothing is being saved right now. You can play"},profil={"close","Reloading your profile. The last gains may be lost"},
		ryo={"shop","Not enough Ryō",{words="See what pays",act=none}}}
	local q=all[case] or all.ryo
	Say.say(q[1],q[2],q[3])
	for _=1,12 do for _,fn in frames do pcall(fn,1/30) end;advance(1/30) end
	Say.where=where;Say.dirty=true
	if Say.now then Say.came=os.clock()-1;local ok,err=pcall(Say.step);if not ok then print("(annonce) "..tostring(err)) end end
end
-- Someone asks him for a duel (« defi »): on its linen in the village, in one line over a page or a duel (Client/InviteInk).
-- ND_UI_CAS : « ailleurs » (il joue dans un autre village : la photo Roblox), « long » (un nom de vingt lettres)
local function invites(where)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkPictures","InkDuel"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local case=process.env.ND_UI_CAS
	local rgb=roblox.Color3.fromRGB
	local her=figure(rgb(236,200,170),rgb(196,72,66),rgb(236,232,226),rgb(214,208,200));stand(her)
	services.Players.GetPlayerByUserId=function() if case=="ailleurs" then return nil end;return {Character=her,GetAttribute=function(_,k) return if k=="NinjaRank" then "GENIN" else nil end} end
	local Say,V=H.load("Client/Say"),H.load("Client/InviteInk")
	Say.stage(where)
	local now=os.clock()
	V.tell({id="1",from=if case=="long" then "Midnight_Wanderer_Xx" else "Mimi_Lune",fromId=2,fighter="Leaf",until_=now+700,length=1000},{})
	for _=1,12 do for _,fn in frames do pcall(fn,1/30) end;advance(1/30) end
	Say.where=where
	if V.q and V.came then V.came=os.clock()-1 end
	for _=1,3 do local ok,err=pcall(V.step);if not ok then print("(invitation) "..tostring(err)) end;if Say.now then Say.came=os.clock()-1;pcall(Say.step) end;advance(1/60) end
end
-- (26/12) la page des duels (Client/DuelPage) : ND_UI_ONGLET (ladder), ND_UI_POINTS, ND_UI_CHOIX (qui il regarde), ND_UI_CAS
-- (« retour » : il vient de battre celui du dessus ; « revanche » ; « attente » ; « sans » : pas encore de maître ; « dessin » :
-- l'échelle de la maquette), ND_UI_APRES
local function duels(tab)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","MovePreview","FightBody","InkBody","FaceCam","FightPoster","FightEnd"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local Ranked,Rivals,Shop=H.load("Shared/Ranked"),H.load("Shared/Rivals"),H.load("Shared/Shop")
	local case=process.env.ND_UI_CAS
	local rgb=roblox.Color3.fromRGB
	local k=table.clone(kits)
	k.owned={Lion=true};k.selected="Lion"
	local r=Ranked.new();r.rating=tonumber(process.env.ND_UI_POINTS or "1262");r.peak=r.rating;r.games=40;r.wins=26
	local record=Rivals.new()
	if case=="revanche" then record.revenge=process.env.ND_UI_CHOIX or "ito" end
	k.ranked=Ranked.view(r);k.ladder=if case=="attente" then nil else Rivals.view("2026-12-25",record,r,"ForgeStudio")
	if case=="sans" then k.owned={};k.needStarter=true end
	if case=="dessin" then
		-- l'échelle dessinée par DESIGN, mot pour mot (tools/design/controle/comparer.py)
		r.rating=1390;k.ranked=Ranked.view(r)
		local rows={}
		for i,q in {{"riku",1310},{"sumi",1290},{false,1262},{"jun",1244},{"yuki",1231}} do
			local v=q[1] and Rivals.of(q[1]) or nil
			rows[i]={place=10+i,rating=q[2],id=v and v.id,me=v==nil or nil,name=v and v.name or "ForgeStudio",kit=v and v.kit,can=v and true or nil,win=22,loss=-9}
		end
		k.ladder={place=13,of=33,next="sumi",why="climb",rows=rows}
	end
	-- (les corps : des blocs aux couleurs de chacun)
	local Cast=H.load("Client/PageCast")
	local bodies={}
	local function tone(id,slot) local c;pcall(function() for _,v in Shop.item(id).colors do c=c or v end;c=Shop.item(id).colors[slot] or c end);return c and rgb(c[1],c[2],c[3]) or rgb(90,96,120) end
	Cast.rival=function(id)
		if not bodies[id] then local q=Rivals.of(id);bodies[id]=figure(rgb(table.unpack(Rivals.SKINS[q.skin])),tone(q.look.hairColor,"Hair"),tone(q.look.top),tone(q.look.bottom));stand(bodies[id]) end
		return bodies[id]
	end
	-- (31/12, « The eight » : ND_UI_ONGLET=rivals) les huit, chez eux ; il en a battu trois et en possède deux
	local Fighters=H.load("Shared/Fighters")
	Cast.master=function(id)
		if not bodies[id] then local c=Fighters[id] and Fighters[id].Color or {90,96,120};bodies[id]=figure(rgb(236,200,160),rgb(60,46,40),rgb(c[1],c[2],c[3]),rgb(48,54,78));stand(bodies[id]) end
		return bodies[id]
	end
	if tab=="rivals" and case~="sans" then
		k.owned={Lion=true,Leaf=true};k.mastery={Lion=310,Leaf=40};k.masters={}
		for i,id in H.load("Shared/BetaRoster") do k.masters[id]={ready=i%3==2,via="Lion",best=if i%2==0 then 310 else 40} end
		k.challenges8={beaten={Lion=true,Leaf=true,Sand=true},count=3,need=8,order=H.load("Shared/BetaRoster")}
	end
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui)
	b:show(k,tab)
	local page=b.leaf
	if not page then print("(duels) pas de page") return ui end
	if process.env.ND_UI_CHOIX and page.part.choose then page.part:choose(process.env.ND_UI_CHOIX) end
	local at=tonumber(process.env.ND_UI_APRES or "") or 9
	local function film(t,n)
		page.t0,page.t1=os.clock()-t,os.clock()-t
		for _,key in {"since","planAt","actAt"} do if page.part[key] then page.part[key]=os.clock()-t end end
		for _=1,n do local ok,err=pcall(page.step,page,1/60);if not ok then print("(duels) "..tostring(err));break end;advance(1/60) end
	end
	if case=="retour" then
		-- il battait celui du dessus : son rang d'après, la page rouverte
		film(9,20);b:hide()
		local over=nil;for i,row in k.ladder.rows do if row.me then over=k.ladder.rows[i-1] end end
		r.rating+=over.win;Rivals.record(record,"2026-12-25",over.id,true,over.win)
		k=table.clone(k);k.ranked=Ranked.view(r);k.ladder=Rivals.view("2026-12-25",record,r,"ForgeStudio")
		b:show(k,tab)
		local from,t=os.clock()+5,0
		env.os=setmetatable({clock=function() return from+t end},{__index=os})
		page.t0,page.t1=from,from;page.part.planAt=from;page.part.since=from
		while t<at do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(duels) "..tostring(err));break end;advance(1/60) end
	else film(at,90) end
	return ui
end
-- (27/12) les joueurs en ligne (Client/DuelPeople) : ND_UI_CAS : « dessin » (la maquette), « vide », « attente » (il a demandé), « occupe »,
-- « muet » (ne pas déranger, allumé), « onze » (deux pages), « longs » (longs noms, un autre alphabet), « dit » (la réponse du serveur),
-- « code », « refus » (le code d'un ami) ; ND_UI_CHOIX (le rang de celui qu'il regarde)
local function people()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","MovePreview","FightBody","InkBody","FaceCam","FightPoster","FightEnd"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local Ranked,Rivals=H.load("Shared/Ranked"),H.load("Shared/Rivals")
	local case=process.env.ND_UI_CAS or "dessin"
	local rgb=roblox.Color3.fromRGB
	local k=table.clone(kits)
	k.owned={Lion=true};k.selected="Lion"
	local r=Ranked.new();r.rating=1262;r.peak=1262;r.games=40;r.wins=26;k.ranked=Ranked.view(r);k.ladder=Rivals.view("2026-12-25",Rivals.new(),r,"ForgeStudio")
	local list={
		{id=11,name="Mimi_Lune",fighter="GentleFist",state="free",friend=true,here=true,rating=1150,run=7},{id=12,name="xX_Pogo_Xx",fighter="Leaf",state="free",here=true,rating=980,run=1},
		{id=13,name="HanaTheCat",fighter="Mirage",state="free",friend=true,here=false,rating=1320,run=2},{id=14,name="BigGoro77",fighter="Sand",state="duel",here=true,rating=1702,run=0},
		{id=15,name="nao.exe",fighter="Legion",state="free",here=true,rating=1688,run=4},{id=16,name="sleepy_nobu",fighter="Copycat",state="free",dnd=true,here=false,rating=1010,run=0}}
	if case=="attente" then list[1].pending=true end
	if case=="onze" then for i=7,11 do list[i]={id=10+i,name="Ninja_"..i,fighter="Lion",state=({"queue","training","cup","free","duel"})[i-6],here=i%2==0,rating=1000+i,run=i} end end
	if case=="longs" then list[1].name="xX_TheLegendaryNinja_Xx";list[2].name="さくらの忍者";list[3].name="Élodie_du_93";list[5].name="WWWWWWWWWWWWWWWWWWWW" end
	if case=="vide" then list={} end
	local Cast=H.load("Client/PageCast")
	local bodies={}
	local tones={{rgb(238,206,172),rgb(212,92,66),rgb(222,214,196),rgb(60,60,70)},{rgb(230,190,150),rgb(214,96,40),rgb(170,52,44),rgb(48,50,60)},{rgb(240,214,186),rgb(150,120,200),rgb(116,64,130),rgb(60,50,80)},{rgb(150,106,72),rgb(40,36,34),rgb(150,142,116),rgb(70,66,58)},{rgb(236,204,164),rgb(226,170,60),rgb(130,184,192),rgb(40,42,50)},{rgb(226,186,150),rgb(176,180,190),rgb(52,110,108),rgb(40,48,56)}}
	local function body(id) local i=(id-11)%6+1;if not bodies[id] then local c=tones[i];bodies[id]=figure(c[1],c[2],c[3],c[4]);stand(bodies[id]) end;return bodies[id] end
	Cast.player=body
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	local lobby={players=list,dnd=case=="muet",ui={player="Lion"},sentId="c1",send=function() end}
	function lobby:listen(fn) self.fn=fn end
	ui.lobbyPanel=lobby
	local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui)
	b.ui=ui
	b:show(k,"players")
	local page=b.leaf
	if not page then print("(joueurs) pas de page") return ui end
	if lobby.fn then lobby.fn("list") end
	local pick=tonumber(process.env.ND_UI_CHOIX or "")
	if case=="occupe" then pick=4 end
	if pick and list[pick] then page.part:choose(list[pick].id) end
	if case=="dit" then page.part:notice("MIMI_LUNE DOES NOT WANT TO BE DISTURBED") end
	-- (31/12) « code » : il tape le code d'un ami ; « refus » : le serveur n'en connaît pas
	if case=="code" or case=="refus" then page.part:type_(true);page.part.field.Text=if case=="refus" then "4821" else "";if case=="refus" then page.part:notice("NO PRIVATE DUEL WITH THIS CODE") end end
	local at=tonumber(process.env.ND_UI_APRES or "") or 9
	page.t0,page.t1=os.clock()-at,os.clock()-at;page.part.since=os.clock()-at;page.part.openedAt=os.clock()-at
	for _,q in page.part.cells do q.at=os.clock()-at end
	for _=1,90 do local ok,err=pcall(page.step,page,1/60);if not ok then print("(joueurs) "..tostring(err));break end;advance(1/60) end
	return ui
end
-- (27/12) les classements (Client/DuelTables) : ND_UI_CAS : « dessin » (la maquette), « vide », « deux » (deux noms, pas lui), « premier », « milieu »
-- (il est cinquième), « dixieme », « loin » (au-delà des cent), « longs » (longs noms, grands nombres), « toits » (les temps de la course), « attente » (le tableau n'est pas encore lu) ;
-- ND_UI_COMPTE (le mot choisi, 1 à 7), ND_UI_SEMAINE, ND_UI_APRES
local function tables()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","MovePreview","FightBody","InkBody","FaceCam","FightPoster","FightEnd"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local Ranked,Rivals,Shop=H.load("Shared/Ranked"),H.load("Shared/Rivals"),H.load("Shared/Shop")
	local case=process.env.ND_UI_CAS or "dessin"
	local rgb=roblox.Color3.fromRGB
	local k=table.clone(kits)
	k.owned={Lion=true};k.selected="Lion"
	local r=Ranked.new();r.rating=if case=="dessin" then 1390 else 1262;r.peak=r.rating;r.games=40;r.wins=26;r.run=2;r.best=5;k.ranked=Ranked.view(r)
	if case=="vide" then k.ranked=Ranked.view(Ranked.new()) end
	k.mastery={Lion=340};k.merit={points=61}
	local MOI=999
	player.UserId=MOI
	-- (les noms de la maquette ; ceux du village ont leur tête)
	local who={{21,"Sumi",2044,"sumi"},{22,"Paper Yuki",1912,"yuki"},{23,"Clumsy Riku",1870,"riku"},{24,"Jun the Echo",1801,"jun"},{11,"Mimi_Lune",1766},{14,"BigGoro77",1702},{15,"nao.exe",1688},{12,"xX_Pogo_Xx",1650},{13,"HanaTheCat",1612},{16,"sleepy_nobu",1590}}
	local rows={}
	local function put(list) for i,q in list do rows[i]={rank=i,id=q[1],name=q[2],value=q[3]} end end
	if case=="longs" then who[1][2]="xX_TheLegendaryNinja_Xx";who[2][2]="さくらの忍者";who[3][2]="WWWWWWWWWWWWWWWWWWWW";who[4][2]="WWWWWWWWWWWWWWWWWWWW";who[1][3]=1234567;who[4][3]=987654 end
	if case=="premier" then table.insert(who,1,{MOI,"ForgeStudio",2101});table.remove(who) elseif case=="milieu" then table.insert(who,5,{MOI,"ForgeStudio",1790});table.remove(who) elseif case=="dixieme" then who[10]={MOI,"ForgeStudio",1590} end
	if case=="deux" then while #who>2 do table.remove(who) end end
	if case=="toits" then for i,q in who do q[3]=4000+i*137 end end
	if case~="vide" then put(who) end
	if case=="toits" then for _,row in rows do row.text=H.load("Shared/Solo").clock(row.value) end end
	local board={rows=rows,places=if case=="dessin" then {["999"]={13,1390}} else nil}
	local T=H.load("Client/DuelTables")
	T.read=function() return setmetatable({},{__index=function() return if case=="attente" then nil else board end}) end
	T.raw=function() return "x" end
	local Cast=H.load("Client/PageCast")
	local bodies={}
	local function tone(id,slot) local c;pcall(function() for _,v in Shop.item(id).colors do c=c or v end;c=Shop.item(id).colors[slot] or c end);return c and rgb(c[1],c[2],c[3]) or rgb(90,96,120) end
	local tones={{rgb(238,206,172),rgb(212,92,66),rgb(222,214,196),rgb(60,60,70)},{rgb(230,190,150),rgb(214,96,40),rgb(170,52,44),rgb(48,50,60)},{rgb(240,214,186),rgb(150,120,200),rgb(116,64,130),rgb(60,50,80)},{rgb(150,106,72),rgb(40,36,34),rgb(150,142,116),rgb(70,66,58)},{rgb(236,204,164),rgb(226,170,60),rgb(130,184,192),rgb(40,42,50)},{rgb(226,186,150),rgb(176,180,190),rgb(52,110,108),rgb(40,48,56)}}
	Cast.player=function(id)
		if not bodies[id] then
			local v=nil;for _,q in who do if q[1]==id then v=q[4] end end
			local q=v and Rivals.of(v)
			if q then bodies[id]=figure(rgb(table.unpack(Rivals.SKINS[q.skin])),tone(q.look.hairColor,"Hair"),tone(q.look.top),tone(q.look.bottom)) else local c=tones[(id-11)%6+1];bodies[id]=figure(c[1],c[2],c[3],c[4]) end
			stand(bodies[id])
		end
		return bodies[id]
	end
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui)
	b:show(k,"ranks")
	local page=b.leaf
	if not page then print("(classement) pas de page") return ui end
	local at=tonumber(process.env.ND_UI_COMPTE or "")
	if at then page.part:turn(at) end
	if process.env.ND_UI_SEMAINE then page.part:second() end
	local after=tonumber(process.env.ND_UI_APRES or "") or 9
	page.t0,page.t1=os.clock()-math.max(after,9),os.clock()-after;page.part.since=os.clock()-after
	for _=1,90 do local ok,err=pcall(page.step,page,1/60);if not ok then print("(classement) "..tostring(err));break end;advance(1/60);if after<9 then page.t1=os.clock()-after;page.part.since=os.clock()-after end end
	return ui
end
-- (27/12) lui dans d'autres habits (Client/PageCast, Cast.look), en blocs : chaque coiffure a sa hauteur et sa carrure, chaque pièce sa couleur
local function wardrobe(Cast,Shop)
	local rgb=roblox.Color3.fromRGB
	local function tone(id,slot,other) local c;pcall(function() local all=Shop.item(id).colors;for _,v in all do c=c or v end;c=all[slot] or c end);return c and rgb(c[1],c[2],c[3]) or other end
	local bodies={}
	Cast.look=function(key,ids,paint)
		if not bodies[key] then
			local by,n={},0
			for id in string.gmatch(ids,"[^,]+") do local it=Shop.item(id);if it then by[it.slot]=it end end
			local hair=by.hair
			if hair then for i=1,#hair.id do n+=string.byte(hair.id,i)*i end end
			local env_=process.env.ND_UI_CHEVEUX;process.env.ND_UI_CHEVEUX=if hair then tostring(.6+(n%9)*.1) else "0.73"
			local top,legs,feet=by.top and tone(by.top.id,"Cloth",rgb(44,56,110)) or rgb(236,200,160),by.bottom and tone(by.bottom.id,"Cloth",rgb(48,54,78)) or rgb(236,200,160),by.feet
			local m=figure(rgb(236,200,160),paint or (hair and tone(hair.id,"Hair",rgb(92,62,46))) or rgb(92,62,46),top,legs)
			process.env.ND_UI_CHEVEUX=env_
			for _,p in m:GetChildren() do
				if p.Name=="Headband" and (by.headband==nil or by.headband.none) then p.Transparency=1 end
				if p.Name=="HairBack" and hair then p.Size=roblox.Vector3.new(1.2+(n%4)*.15,.7+(n%5)*.22,.34) end
				if string.find(p.Name,"Foot",1,true) then p.Color=if feet and feet.none then rgb(236,200,160) else tone(feet and feet.id,"Sandal",rgb(30,34,60)) end
			end
			stand(m);bodies[key]=m
		end
		return bodies[key]
	end
end
-- (27/12) la création à la porte (Client/CreatorInk) : ND_UI_ONGLET (outfit, hair, color, headband), ND_UI_CHOIX (l'objet choisi),
-- ND_UI_SIX (les six suivants), ND_UI_APRES ; ND_UI_CAS : « dessin » (la maquette : la coupe au bol, sa phrase)
local function making()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightPoster","FightEnd","DuelPage"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local Shop,Cast,C=H.load("Shared/Shop"),H.load("Client/PageCast"),H.load("Client/CreatorPanel")
	local rgb=roblox.Color3.fromRGB
	wardrobe(Cast,Shop)
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	local panel=C.new(UI.kit,ui.gui,function() end)
	local case=process.env.ND_UI_CAS
	if case=="dessin" then panel.picks.hair="HairBowl" end
	panel:show()
	local page=panel.leaf
	if not page then print("(creation) pas de page") return ui end
	for i,step in C.STEPS do if step.id==process.env.ND_UI_ONGLET then page:turnTo(i,true) end end
	if process.env.ND_UI_CHOIX then for _,row in page.rows_ do for _,q in row do if q.id==process.env.ND_UI_CHOIX then page:pick(q.slot,q.id) end end end end
	for _=1,tonumber(process.env.ND_UI_SIX or "0") do page:leaf(1) end
	if case=="dessin" then page.said_=C.WORDS.quips[2];page.saidAt=0;page.sayAt=nil end
	local t=0
	local from=os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	page.t0,page.came=from,from
	if page.next then page.next.born=from end
	local at=tonumber(process.env.ND_UI_APRES or "") or 4
	while t<at do t+=1/30;local ok,err=pcall(page.step,page,1/30);if not ok then print("(creation) "..tostring(err));break end;advance(1/60) end
	page.step=function() end
	return ui
end
-- (27/12) le marché (Client/MarketInk) : ND_UI_CAS : « dessin » (la maquette : le haori court, 1 240 Ryō), « pauvre » (il lui en manque), « a » (il l'a),
-- « porte » (il le porte) ; ND_UI_MOT (Outfit, Hair, Chakra, Victory, Aura, Weapons, Frames), ND_UI_OBJET (l'affiche qu'il regarde), ND_UI_MURS (les murs d'après),
-- ND_UI_RYO, ND_UI_ETAPE (« achat », la question ; « fait », c'est à lui), ND_UI_APRES
local function market()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","InkAura","InkFlare","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightPoster","FightEnd","DuelPage","Dressing","CreatorInk","StylePreview"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local Shop,Cast=H.load("Shared/Shop"),H.load("Client/PageCast")
	local rgb=roblox.Color3.fromRGB
	wardrobe(Cast,Shop)
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me)
	local worn=Gui.new("Model",me);worn.Name="NinjaOutfit";worn:SetAttribute("NinjaOutfit","TopTunicNavy,BottomPantsDark,FeetSandals,HeadbandBlue")
	player.Character=me
	local case=process.env.ND_UI_CAS or "dessin"
	local look=process.env.ND_UI_OBJET or (if process.env.ND_UI_MOT then nil else "TopHaori")
	local k=table.clone(kits)
	k.ryo=tonumber(process.env.ND_UI_RYO or "") or (if case=="pauvre" then 240 else 1240)
	k.style={owned={},equipped={}}
	if case=="a" or case=="porte" then k.style.owned[look]=true end
	if case=="porte" then k.style.equipped[Shop.item(look).slot]=look end
	local panel=H.load("Client/ShopPanel").new(UI.kit,ui.gui,function() end)
	local tab=nil;for _,t in Shop.Tabs do if t.id==process.env.ND_UI_MOT then tab=t.name end end
	panel:show(k,tab,"market",look)
	local page=panel.market
	if not page then print("(marche) pas de page") return ui end
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	page.t0,page.t1=from,from;page.part.came,page.part.since=from,from
	local at=tonumber(process.env.ND_UI_APRES or "") or 3
	local function run(s) local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(marche) "..tostring(err));break end;advance(1/60) end end
	local step=process.env.ND_UI_ETAPE
	run(if step or process.env.ND_UI_MURS then 2 else at)
	for _=1,tonumber(process.env.ND_UI_MURS or "0") do page.part:second();run(if step then 2 else at) end
	if step then
		page.part:go();run(if step=="achat" then at else 1)
		if step=="fait" then
			page.part:go();run(.2)
			k=table.clone(k);k.ryo-=page.part.till.price;k.style={owned=table.clone(k.style.owned),equipped=k.style.equipped};k.style.owned[page.part.item.id]=true
			panel:refresh(k);run(at)
		end
	end
	page.step=function() end
	return ui
end
-- (27/12) la boutique en Robux (Client/ShopInk) : ND_UI_MOT : Fighters, Sets, Rare, VIP, Ryo (par défaut, le dessin) ; ND_UI_CAS : « dessin » (en vente, le prix
-- pas encore lu : « 000 »), « vente » (des prix), « ferme » (rien n'est encore en vente, comme aujourd'hui) ; ND_UI_CHOIX, ND_UI_CODE (« tape », « oui », « non »), ND_UI_MURS, ND_UI_APRES
local function shop()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","InkAura","InkFlare","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightPoster","ShopInk","ShopGoods","ShopPurses","RobuxPrice","FightEnd","DuelPage","Dressing","CreatorInk","StylePreview"} do H.load("Client/"..n) end
	local Config=H.load("Shared/Config");Config.UI4=true
	local ui,UI=interface()
	local Shop,Cast,Price=H.load("Shared/Shop"),H.load("Client/PageCast"),H.load("Client/RobuxPrice")
	local rgb=roblox.Color3.fromRGB
	wardrobe(Cast,Shop)
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me)
	local worn=Gui.new("Model",me);worn.Name="NinjaOutfit";worn:SetAttribute("NinjaOutfit","TopTunicNavy,BottomPantsDark,FeetSandals,HeadbandBlue")
	player.Character=me
	-- (les huit : des silhouettes de travail, une couleur chacune)
	local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
	local find=env.workspace.FindFirstChild
	env.workspace.FindFirstChild=function(o,n) if n=="NinjaDuelHub" then return village end return find(o,n) end
	local skins={{rgb(238,206,168),rgb(214,170,70),rgb(214,120,50)},{rgb(236,214,190),rgb(70,50,44),rgb(222,214,200)},{rgb(240,214,190),rgb(48,44,66),rgb(66,84,140)},{rgb(236,206,178),rgb(150,60,50),rgb(120,60,50)}}
	for i,id in H.load("Shared/Masters").Kits do local l=skins[(i-1)%4+1];local m=figure(l[1],l[2],l[3],l[3]);m.Name=id;m.Parent=masters;stand(m) end
	local case=process.env.ND_UI_CAS or "dessin"
	if case~="ferme" then
		local n=100
		local function sold(t,k) n+=1;t[k]=n;Price.known["product"..n]=if case=="vente" then ({80,240,560,120,95})[n%5+1] else 0;Price.known["pass"..n]=Price.known["product"..n] end
		for k in Config.Shop.Products do sold(Config.Shop.Products,k) end;for _,p in Config.Shop.RyoPacks do sold(p,"product") end;sold(Config.Shop.Passes,"VIP");sold(Config.Progression,"MasteryPass")
		if case=="vente" then for _,id in H.load("Shared/Masters").Kits do sold(Config.Progression.Products,id) end
		else Price.words=function() return "000 Robux" end end
	end
	local k=table.clone(kits);k.ryo=1240;k.style={owned={SetLeafMedic=true},equipped={}}
	k.owned={Lion=true};k.mastery={Lion=140};k.masters={Legion={ready=true,via="Lion"}};k.trees=k.trees or {}
	local R=H.load("Shared/Ranked");local r=R.new();r.rating=1240;r.peak=1240;r.games=40;k.ranked=R.view(r)
	local panel=H.load("Client/ShopPanel").new(UI.kit,ui.gui,function(a) print("(boutique) demande "..tostring(a)) end)
	local tab=({Fighters="KITS",Sets="OUTFIT",Rare="HAIR",VIP="PASSES",Ryo="RYŌ"})[process.env.ND_UI_MOT or "Ryo"]
	panel:show(k,tab,"shop")
	local page=panel.shop
	if not page then print("(boutique) pas de page") return ui end
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	page.t0,page.t1=from,from;page.part.came,page.part.since=from,from
	local function run(q) local to=t+q;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(boutique) "..tostring(err));break end;advance(1/60) end end
	local after=tonumber(process.env.ND_UI_APRES or "") or 3
	run(after)
	for _=1,tonumber(process.env.ND_UI_MURS or "0") do page.part:second();run(after) end
	local pick=tonumber(process.env.ND_UI_CHOIX or "");if pick then page.part:take(pick);run(after) end
	local code=process.env.ND_UI_CODE
	if code then page.part:second();run(1);page.part.field.Text="KONOHA";if code~="tape" then page.part:go();run(.3);page.part:answered(if code=="oui" then {ok=true,text="CODE KONOHA: +200 RYŌ"} else {ok=false,text="CODE NOT FOUND"});run(1) end end
	page.step=function() end
	return ui
end
-- (27/12) les commandes (Client/ControlsInk) : ND_UI_KIT (Lion), ND_UI_MANETTE, ND_UI_SUITE (combien de fois « More strings »), ND_UI_MOT : « strings »
-- (sous un doigt), ND_UI_CAS : « rue » (dans le village et non pendant un duel), ND_UI_APRES
local function keysPage(fight,duel,plate)
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","PageMenu","FightHud","FightTouch","DuelPage","ControlsSheet","ControlsInk","ControlsKeys","ControlsThumbs"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local kit=process.env.ND_UI_KIT or "Lion"
	local ui=if process.env.ND_UI_CAS=="rue" then interface() else fight(duel(plate(kit),plate("Mirage")))
	for _,g in playerGui:GetChildren() do if g.Name=="NinjaTouch" then g.Enabled=false end end
	if process.env.ND_UI_MANETTE then H.load("Client/Say").hand=function() return "pad" end end
	local sheet=ui.controlsSheet
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	sheet:show("keys",kit,H.load("Shared/Fighters")[kit],H.load("Shared/MoveGraphs")[kit])
	local page=sheet.page
	if not page then print("(commandes) pas de page") return ui end
	local function run(s) local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(commandes) "..tostring(err));break end;advance(1/60) end end
	run(1.2)
	if process.env.ND_UI_MOT then page:turnTo(process.env.ND_UI_MOT);run(1.2) end
	for _=1,tonumber(process.env.ND_UI_SUITE or "0") do page.part:next(1);run(1) end
	for _=1,tonumber(process.env.ND_UI_AUTRE or "0") do page:second();run(1) end
	run(tonumber(process.env.ND_UI_APRES or "") or .6)
	page.step=function() end
	return ui
end
-- (27/12) les réglages (Client/SettingsInk) : ND_UI_CAS : « dessin » (la maquette : 80, 50, 65, 45, ne pas déranger), « muet » (tout à zéro), « essai »
-- (la place de test : écrire un problème), « ecrit » (il l'écrit), « seul » (pas de salon) ; ND_UI_LIGNE (1 à 6), ND_UI_MANETTE, ND_UI_APRES
local function set()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightEnd","DuelPage"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui=interface()
	local rgb=roblox.Color3.fromRGB
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	local case=process.env.ND_UI_CAS or "dessin"
	local panel=ui.settings
	local lobby={dnd=case=="dessin",send=function(self,q) self.dnd=q.on end}
	panel.lobby=function() return if case~="seul" then lobby else nil end
	panel.testing=function() return case=="essai" or case=="ecrit" or case=="dessin" end
	for k,v in if case=="muet" then {volume=0,music=0,ambience=0,sensitivity=.4} else {volume=.8,music=.5,ambience=.65,sensitivity=.94} do panel:put(k,v) end
	panel:show("KONOHA")
	local page=panel.page
	if not page then print("(reglages) pas de page") return ui end
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	page.t0,page.since=from,from
	local function run(s) local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(reglages) "..tostring(err));break end;advance(1/60) end end
	run(1.5)
	for _=2,tonumber(process.env.ND_UI_LIGNE or "1") do page:move(1) end
	if case=="ecrit" then page:write(true);page.field.Text="The cat on the roof of the ramen shop follows me into the duel" end
	run(tonumber(process.env.ND_UI_APRES or "") or 2)
	page.step=function() end
	return ui
end
-- (27/12) l'inscription au tournoi (Client/EntryInk) : ND_UI_KIT (Lion), ND_UI_CAS : « dessin » (le meilleur choix, puis un refus), « ouvre » (comme
-- elle s'ouvre), « vide », « maquette » (ses pièces à elle) ; ND_UI_MUR (1), ND_UI_ICI, la pièce où il se tient, ND_UI_PRENDRE, celle qu'il prend, ND_UI_MANETTE, ND_UI_APRES
local function entering()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightEnd","DuelPage","CupEntry","EntryInk","EntryPack"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui=interface()
	local rgb=roblox.Color3.fromRGB
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	if process.env.ND_UI_MANETTE then H.load("Client/Say").hand=function() return "pad" end end
	local kit=process.env.ND_UI_KIT or "Lion"
	local case=process.env.ND_UI_CAS or "dessin"
	local entry=ui.cupEntry
	local best=H.load("Server/Tournament").defaultBuild(kit,nil)
	H.load("Client/CupEntry").last={}
	entry:show(kit,{active={},best=best})
	local page=entry.page
	if not page then print("(inscription) pas de page") return ui end
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	page.t0,page.t1=from,from;page.part.s0,page.part.since,page.part.tried=from,from,from
	local function run(s) local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(inscription) "..tostring(err));break end;advance(1/60) end end
	local part=page.part
	if process.env.ND_UI_POSE then local q=string.split(process.env.ND_UI_POSE,",");part.him.moves={{q[1],0},{q[2] or q[1],.5}} end
	run(1.5)
	if case=="maquette" then
		-- (les pièces de la maquette, à leur place : pour tools/design/controle/comparer.py)
		local wall,kept={},{}
		for i,c in {{"Fire","Phoenix Flower",10,true,"Great Fireball",15,true,"Dragon Flame",20,false},{"Lightning","Chidori",25,true,"Chidori Stream",15,false,"From a wall run",10,true},
			{"Wire","Wire Trap",10,true,"Wire Pin",10,true,"Wire Cancel",10,false},{"Body","Lion Combo",15,true,"Air fan",10,false,"Quick hands",10,false}} do
			local items={};for r=0,2 do local n=c[2+r*3];table.insert(items,{id=n,name=n,cost=c[3+r*3],says=""});kept[n]=c[4+r*3] end
			wall[i]={name=c[1],kind="tech",first=true,items=items}
		end
		part.walls={wall};part.tell=function(self) for _,p in self.pieces do p.taken=p.item~=nil and kept[p.item.id]==true end;self.spent=95;self.rest=false end
		part.look=function(self) self:say({"5 points left. Wire Cancel needs 10"}) end
		part:hang(1,0,0);run(2);page.step=function() end;return ui
	end
	if case=="vide" then part:empty() end
	for _=2,tonumber(process.env.ND_UI_MUR or "1") do part:turn(1) end
	run(1)
	local take=tonumber(process.env.ND_UI_PRENDRE or "")
	if case=="dessin" and not take then for k,p in part.pieces do if p.item and not p.taken then take=k;break end end end
	if take then part:take(take) end
	local here=tonumber(process.env.ND_UI_ICI or "");if here then part:stand(here) end
	run(tonumber(process.env.ND_UI_APRES or "") or 1.6)
	page.step=function() end
	return ui
end
-- (27/12) le tournoi entre deux duels (Client/CupInk, CupHill) : ND_UI_CAS : « dessin » (les demi-finales de la maquette), « maquette » (avec ses noms), « depart », « gagne » (il revient de sa
-- victoire, les autres se règlent), « finale », « perdu », « champion » ; ND_UI_MANETTE ; ND_UI_APRES, à quel instant
local function hill()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightEnd","DuelPage","CupScreen","CupInk","CupHill","PageAsk"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui,UI=interface()
	local rgb,V3,CF=roblox.Color3.fromRGB,roblox.Vector3.new,roblox.CFrame
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	if process.env.ND_UI_MANETTE then H.load("Client/Say").hand=function() return "pad" end end
	-- (les huit : des silhouettes de travail, une couleur chacune)
	local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
	local find=env.workspace.FindFirstChild
	env.workspace.FindFirstChild=function(o,n) if n=="NinjaDuelHub" then return village end return find(o,n) end
	local looks={{rgb(238,206,168),rgb(214,170,70),rgb(214,120,50)},{rgb(236,214,190),rgb(70,50,44),rgb(222,214,200)},{rgb(240,214,190),rgb(48,44,66),rgb(66,84,140)},{rgb(236,206,178),rgb(150,60,50),rgb(120,60,50)},
		{rgb(214,164,124),rgb(34,32,36),rgb(60,120,76)},{rgb(238,206,168),rgb(222,190,90),rgb(70,96,150)},{rgb(232,206,186),rgb(30,30,40),rgb(52,50,66)},{rgb(236,210,186),rgb(190,194,206),rgb(80,104,90)}}
	local seats=H.load("Client/CupHill").SEATS
	for i,id in seats do local l=looks[i];local m=figure(l[1],l[2],l[3],l[3]);m.Name=id;m.Parent=masters;stand(m) end
	local case=process.env.ND_UI_CAS or "dessin"
	local T=H.load("Server/Tournament")
	local lines=setmetatable({odds={}},T)
	local function view(cup) cup.seats=seats;cup.skipped={};cup.build={nodes={},spent=95,budget=100};cup.match=T.following(cup);return T.view(lines,cup) end
	local sent={}
	local screen=H.load("Client/CupScreen").new(ui,function(a,p) table.insert(sent,{a,p}) end,UI.kit)
	ui.kits={exam={enabled=true,open=case~="depart",["in"]=tonumber(process.env.ND_UI_RESTE or "") or 200000}}
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	local function run(s) local page=screen.page;local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(tournoi) "..tostring(err));break end;advance(1/60) end end
	local after=tonumber(process.env.ND_UI_APRES or "") or 3
	-- (« maquette » : les noms et l'heure du dessin, pour le contrôle du DESIGN)
	if case=="maquette" then
		local Hill=H.load("Client/CupHill")
		local names={Legion="Ken",GentleFist="You",Lion="Hana",Sand="Sumi",Leaf="Goro",Flashstep="Jun",Mirage="Mimi",Copycat="Wataru"}
		Hill.name=function(id,how) return if id=="Sand" and how==nil then "Sumi, in the great street" else names[id] end
		Hill.week=function() return {"It closes on Sunday at 9 pm","closes Sunday at 9 pm","Closes Sunday at 9 pm"} end
		lines.line=function() return nil,nil end
	end
	local cups={maquette={me=2,winners={2,4,6,7}},dessin={me=2,winners={2,4,6,7}},depart={me=5,winners={}},finale={me=5,winners={1,4,5,8,[5]=4,[6]=5}},perdu={me=5,winners={1,4,5,8,4,8,8},out=true,over=true,champion=8,eliminatedIn="SEMI-FINAL"},
		champion={me=5,winners={1,4,5,8,4,5,5},over=true,champion=5,reward={amount=150,ryo=300},host=true}}
	if case=="gagne" then
		screen:render({phase="Bracket",cup=view({me=5,winners={[3]=5}})});run(after)
		if after>1.6 then screen:render({phase="Bracket",cup=view({me=5,winners={1,4,5,8}})});run(process.env.ND_UI_PUIS and tonumber(process.env.ND_UI_PUIS) or 2) end
	else screen:render({phase=if case=="champion" then "Champion" else "Bracket",cup=view(cups[case])});if screen.page then run(after) else print("(tournoi) pas de page") end end
	for _,q in sent do print("(tournoi) demande "..q[1]) end
	if screen.page then screen.page.step=function() end end
	return ui
end
-- (27/12) avec qui il se bat, avant un duel entre deux joueurs (Client/PickInk) : ND_UI_KIT, celui qu'il regarde (Lion) ; ND_UI_LUI, celui de l'autre (Mirage, « rien ») ;
-- ND_UI_CAS : « dessin » (trois à lui, comme la maquette), « pret » (il l'est), « luipret », « tous » (les huit à lui) ; ND_UI_MANETTE ; ND_UI_APRES, à quel instant ; ND_UI_NOM, le nom de l'autre
local function choosing()
	for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","InkWidths","InkPan","InkBar","InkBlade","MenuPoses","PageActor","PagePoses","MovePreview","FightBody","InkBody","FaceCam","FightEnd","DuelPage","PageCast","PickInk"} do H.load("Client/"..n) end
	H.load("Shared/Config").UI4=true
	local ui=interface()
	local rgb=roblox.Color3.fromRGB
	local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
	if process.env.ND_UI_MANETTE then H.load("Client/Say").hand=function() return "pad" end end
	local village,masters=Gui.new("Folder"),Gui.new("Folder");village.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=village
	local find=env.workspace.FindFirstChild
	env.workspace.FindFirstChild=function(o,n) if n=="NinjaDuelHub" then return village end return find(o,n) end
	-- (les huit : des silhouettes de travail, une couleur chacune ; dans le jeu, ceux du village)
	local looks={Legion={rgb(238,206,168),rgb(222,190,90),rgb(214,120,50)},Lion={rgb(240,214,190),rgb(48,44,66),rgb(66,84,140)},Leaf={rgb(214,164,124),rgb(34,32,36),rgb(60,120,76)},GentleFist={rgb(236,214,190),rgb(70,50,44),rgb(222,214,200)},
		Sand={rgb(236,206,178),rgb(150,60,50),rgb(120,60,50)},Mirage={rgb(232,206,186),rgb(30,30,40),rgb(52,50,66)},Copycat={rgb(236,210,186),rgb(190,194,206),rgb(80,104,90)},Flashstep={rgb(238,206,168),rgb(214,170,70),rgb(70,96,150)}}
	for id,l in looks do local m=figure(l[1],l[2],l[3],l[3]);m.Name=id;m.Parent=masters;stand(m) end
	local case=process.env.ND_UI_CAS or "dessin"
	local owned={Legion=true,Lion=true,Leaf=true}
	if case=="tous" then for id in looks do owned[id]=true end end
	ui.kits={state="ready",owned=owned,selected="Lion",mastery={}}
	local kit=process.env.ND_UI_KIT or "Lion"
	local him=process.env.ND_UI_LUI or "Mirage"
	local t,from=0,os.clock()+5
	env.os=setmetatable({clock=function() return from+t end},{__index=os})
	local online={mode="challenge",me="Lion",them=if him=="rien" then nil else him,opponent=process.env.ND_UI_NOM or "PaperFox",ready=case=="pret",theirReady=case=="luipret",remaining=12}
	if not ui:chooses({phase="Pick",online=online}) then print("(combattants) pas de page") return ui end
	local page=ui.chooser
	local function run(s) local to=t+s;while t<to do t+=1/60;local ok,err=pcall(page.step,page,1/60);if not ok then print("(combattants) "..tostring(err));break end;advance(1/60) end end
	run(1.4)
	if kit~="Lion" then online.ready=false;page.part:look(table.find(H.load("Shared/Masters").Kits,kit) or 1);run(tonumber(process.env.ND_UI_PUIS or "") or 1.2);online.ready=case=="pret" end
	online.remaining=12;page:tell(online,ui.kits)
	run(tonumber(process.env.ND_UI_APRES or "") or .8)
	page.step=function() end
	return ui
end
local SCENES={
	creation=making,
	combattants=choosing,
	reglages=set,
	marche=market,
	boutique=shop,
	duels=function() return duels(process.env.ND_UI_ONGLET or "ladder") end,
	enligne=people,
	classement=tables,
	-- (26/12) son chemin de rang en rang (Client/RankPath) : ND_UI_POINTS, ses points ; ND_UI_APRES, à quel instant
	chemin=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		local ui,UI=interface()
		local Ranked=H.load("Shared/Ranked")
		local k=table.clone(kits)
		local r=Ranked.new();r.rating=tonumber(process.env.ND_UI_POINTS or "1390");r.peak=r.rating;r.games=40;r.wins=26
		k.ranked=Ranked.view(r)
		local seen=H.load("Shared/Rivals").view(1,nil,r,"ForgeStudio");k.ladder=if process.env.ND_UI_CAS=="attente" then nil else seen
		k.owned={Lion=true};k.selected="Lion"
		local rgb=roblox.Color3.fromRGB
		local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78))
		stand(me)
		player.Character=me
		local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui)
		b:show(k)
		if not b.path then print("(chemin) pas de page") return ui end
		for _=1,5 do pcall(b.path.step,b.path);advance(1/60) end
		b.path.t0=os.clock()-(tonumber(process.env.ND_UI_APRES or "") or 9);b.path.rested=nil
		local ok,err=pcall(b.path.step,b.path);if not ok then print("(chemin) "..tostring(err)) end
		return ui
	end,
	affiche=function() return opening("affiche") end,
	entree=function() return opening("noms") end,
	manche=function() return opening("manche") end,
	begin=function() return opening("begin") end,
	ko=function() return opening("ko") end,
	victoire=function() return ending(true) end,
	perdu=function() return ending(false) end,
	resultat=function() return (result(true)) end,
	defaite=function() return (result(false)) end,
	-- (24/12) un combat classé : gagné contre un rival (deux dépassés), un rang gagné, perdu
	montee=function() return (result(true,{ryo=50,firstWin=false,amount=58,ranked={before=1124,after=1148,delta=24,rank={id="Genin",name="GENIN",from=1100}},rival={name="SUMI",won=true,place=20,from=22,of=33,passed={"SUMI","PAPER YUKI"},next={id="jun",name="JUN THE ECHO",rating=1180},say={who="SUMI",line="Good. You watched me this time."}}})) end,
	rang=function() return (result(true,{ryo=50,firstWin=false,amount=58,ranked={before=1238,after=1262,delta=24,rankUp=true,purse=400,rank={id="Chunin",name="CHUNIN",from=1250}},rival={name="COPPER TETSU",won=true,place=15,from=17,of=33,passed={"COPPER TETSU"},next={id="ito",name="NINE-FINGER ITO",rating=1265},say={who="COPPER TETSU",line="Ow. That was great."}}})) end,
	chute=function() return (result(false,{ryo=20,amount=30,ranked={before=1148,after=1133,delta=-15,rank={id="Genin",name="GENIN",from=1100}},rival={name="JUN THE ECHO",won=false,place=21,from=20,of=33,passed={},next={id="jun",name="JUN THE ECHO",rating=1195,why="revenge"},say={who="JUN THE ECHO",line="You fell really nicely."}}})) end,
	reglages_avant=function() local ui=interface();local p=ui.settings or ui.settingsPanel;if p then p:show("village") end;return ui end,
	coupe=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,"cup");return ui end,
	huit=function() local ui,UI=interface();H.load("Client/EightBoard").new(UI.kit,ui.gui):show({beaten={Legion=true,Lion=true},count=2,need=8});return ui end,
	tableau_avant=function() local ui,UI=interface();local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render({phase="Bracket",cup={seats={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"},me=5,winners={[1]=2,[2]=3},next={match=4,a=7,b=8,roundName="QUARTER-FINAL",lineA="You see the blow. You do not see the one behind it.",lineB="The outcome was decided before you stepped in."},build={spent=100,budget=100}}});return ui end,
	histoire=function() local ui,UI=interface();local s=H.load("Client/StoryScene").new(UI.kit,ui.gui,function() end);local ids={};for k in H.load("Shared/Story").Scenes or {} do table.insert(ids,k) end table.sort(ids);s:play(process.env.ND_UI_SCENE or ids[1],"Chapter 1  •  The invitation");return ui end,
	village=function() local ui=village();advance(tonumber(process.env.ND_UI_APRES or "8"));return ui end,
	-- (26/12) dans la rue, son kit en main (Client/InkStreet) : ND_UI_MONTRE (la leçon montrée : 1 à 6), ND_UI_DITLE
	-- « titre|texte » (la note), ND_UI_MANETTE=1
	rue=function()
		H.load("Shared/Config").UI4=true
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","FightHud","CoachInk"} do H.load("Client/"..n) end
		local ui,hub=village()
		local Street=H.load("Client/InkStreet")
		local s=hub and hub.street;if not s then print("(rue) pas de rangée") return ui end
		local n=tonumber(process.env.ND_UI_MONTRE or "0")
		local done={};for i,l in Street.LESSON do if i<n or n==0 then done[l.id]=true end end
		local t={};for i,x in Fighters.Lion.Techniques do if i<5 then t[i]={id=x.Id,name=x.Name,cost=x.Cost,left=if i==3 then 4.2 else 0,gap=8,paid=i~=4,ready=i<3} end end
		s.getFight=function() return {techs=function() return t end,done=done,move={}} end
		s:setWalking(true)
		local said=process.env.ND_UI_DITLE
		advance(1);if said then local a,b=string.match(said,"^(.-)|(.*)$");s:say(a,b,30) end
		for _=1,40 do advance(.05);local ok,err=pcall(s.step,s);if not ok then print("(rue) "..tostring(err));break end end
		return ui end,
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
	-- (26/12) ce que le village lui dit (Client/Say) : ND_UI_CAS, « coup », « demande », « non », « sauvegarde », « ryo » ;
	-- ND_UI_DIRE=ryo le dit par-dessus n'importe quelle autre scène
	annonce=function() H.load("Shared/Config").UI4=true;local ui=village();advance(4);says(process.env.ND_UI_CAS or "ryo","village");return ui end,
	-- quelqu'un le défie (Client/InviteInk) ; ND_UI_INVITE=page le dit par-dessus n'importe quelle autre scène
	invitation=function() H.load("Shared/Config").UI4=true;local ui=village();advance(4);invites("village");return ui end,
	-- une question, une erreur, ce qui n'est pas encore à lui (Client/PageAsk) ; ND_UI_CAS : « tournoi », « erreur », « verrou »,
	-- « signe » (une technique sans dessin) ; sinon, quitter le duel
	-- (26/12) quelqu'un parle, dans la rue (Client/TalkInk) ; ND_UI_CAS : vrai (les phrases du jeu, ND_UI_PAGE), long ;
	-- ND_UI_APRES : secondes depuis la première lettre
	dialogue=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","Glass","InkPan","InkBar","TalkLens","StoryScene"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		local Talk=H.load("Client/TalkInk")
		local case=process.env.ND_UI_CAS
		local pages={{who="The Gatekeeper",line="New face. Good. You look like you can fall down stairs.",sub="Three ninja are waiting past the gate. Pick the one you want to be like."}}
		if case=="long" then pages={{who="The Gentle Fist of the Eight Trigrams",line="You walked the whole forest with those weights on, and you still have the nerve to stand here and ask me for more.",sub="Go and find the hard worker by the bridge, he will be so happy that he may cry, and then he will make you run."}} end
		if case=="vrai" then
			local S=H.load("Client/StoryScene")
			pages=S.pages(H.load("Shared/Story").lines("invitation",H.load("Shared/Banter"),{}))
			for _,p in pages do p.who=H.load("Client/FightHud").named(p.who) end
			for _=2,tonumber(process.env.ND_UI_PAGE or "") or 1 do table.remove(pages,1) end
		end
		-- (la rue : un sol plat, personne ; lui, de dos, et celui qui parle, un corps en boîtes devant la vraie caméra)
		local rgb,CF,V3=roblox.Color3.fromRGB,H.C,roblox.Vector3.new -- (CFrame.lookAt de Lune regarde à l'envers)
		for _,n in {"MovePreview","MenuPoses","PagePoses","PageActor","MenuScene","StylePreview"} do pcall(H.load,"Client/"..n) end
		local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));me.HumanoidRootPart.CFrame=CF.new(0,2.85,0);stand(me);player.Character=me
		local him=figure(rgb(214,164,124),rgb(52,44,48),rgb(122,104,82),rgb(70,60,78));stand(him)
		world.Raycast=function(_,from,dir) if dir.Y<0 and from.Y+dir.Y<=0 then return {Position=V3(from.X,0,from.Z),Distance=from.Y,Instance=me} end end
		camera.CFrame=CF.lookAt(V3(0,8,17),V3(0,4,0));camera.FieldOfView=70
		if case~="seul" then for i,p in pages do p.model=him;p.moves={{"Cross",.2}} end end
		Talk.play(pages)
		local Lens=H.load("Client/TalkLens")
		local t0=os.clock();while os.clock()-t0<.5 do pcall(Lens.step,1/60) end
		if Lens.at then
			local g=Gui.new("ScreenGui");g.Name="Rue";g.IgnoreGuiInset=true;g.DisplayOrder=1;g.Parent=playerGui
			local v=Gui.new("ViewportFrame",g);v.Name="Him";v.Size=roblox.UDim2.fromScale(1,1);v.BackgroundTransparency=1;v.CurrentCamera=camera
			Lens.at.actor.model.Parent=v
			if process.env.ND_UI_DIT then print("(la caméra)",Lens.at.his,Lens.at.far,camera.FieldOfView,camera.CFrame.Position,Lens.at.floor) end
		elseif case~="seul" then print("(dialogue) personne devant la caméra") end
		local at=tonumber(process.env.ND_UI_APRES or "") or 9
		for _=1,4 do Talk.t0=os.clock()-9;Talk.named=os.clock()-9;Talk.from=os.clock()-at;if Talk.ended then Talk.ended=os.clock()-1.848 end;local ok,err=pcall(Talk.step);if not ok then print("(dialogue) "..tostring(err)) end;advance(1/60) end
	end,
	question=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkPictures","InkTech","InkTech1","InkDuel"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		local case=process.env.ND_UI_CAS
		local rgb=roblox.Color3.fromRGB
		local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));stand(me);player.Character=me
		for _,n in {"MovePreview","MenuPoses","PageActor","FaceCam","FightBody"} do H.load("Client/"..n) end
		local Ask=H.load("Client/PageAsk")
		local all={erreur={word="NO ANSWER",lines={"The village did not hear you. Nothing was paid","Your Ryō and your clothes are as they were"},yes="Ask again",no="Back to the village",brush="settings",drawing="settings"},
			verrou={word="NOT YET",lines={"The Curse Mark comes at level 9","You are level 6. A duel against a player counts twice"},yes="Find a duel",no="Back",brush="techniques",shade="tech_curse_mark",part=.66,of="6 of 9"},
			signe={word="NOT YET",lines={"The Eight Gates come at level 9","You are level 6. A duel against a player counts twice"},yes="Find a duel",no="Back",brush="techniques",sign="awaken",part=.66,of="6 of 9"},
			tournoi={word="GIVE UP?",lines={"You leave the tournament and lose your place","You can enter again whenever you like"},yes="Stay",no="Leave",brush="duels",him=true}}
		Ask.show(all[case or ""] or {word="LEAVE THE DUEL?",lines={"It counts as a loss: 9 points of your rank","Sumi keeps the round she won"},yes="Stay and fight",no="Leave",brush="duels",him=true},{})
		local at=tonumber(process.env.ND_UI_APRES or "") or 9
		for _=1,900 do if Ask.body or not (Ask.q and Ask.q.him) then break end;advance(1/60) end
		if Ask.body then Ask.body.born=0 end
		for _=1,3 do Ask.t0=os.clock()-at;local ok,err=pcall(Ask.step);if not ok then print("(question) "..tostring(err)) end;advance(1/60) end
		Ask.step=function() end
	end,
	-- (27/12) un voleur barre la route (Client/RacketInk), aux valeurs de la maquette ; ND_UI_CAS : « pauvre » (il ne peut pas
	-- payer), « vide » (rien en poche), « long » (la plus longue phrase, de gros nombres) ; ND_UI_APRES : secondes depuis l'arrivée
	choix=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPan","InkBar","Glass","MovePreview","MenuPoses","PageActor","FaceCam","FightBody","ChoiceInk","GainInk"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		local ui,UI=interface()
		local case=process.env.ND_UI_CAS
		local rgb=roblox.Color3.fromRGB
		local him=figure(rgb(214,164,124),rgb(52,44,48),rgb(122,104,82),rgb(70,60,78));stand(him);him.Name="Rogue"
		local Page=H.load("Client/RacketInk")
		Page.model=function() return him end
		local names=H.load("Server/Thugs").NAMES
		local r={id="Avenue",name="SLY TANUKI",line="",ask=80,win=120,lose=60,ryo=1240,seconds=8}
		if case=="pauvre" then r.ryo,r.lose=52,52 elseif case=="vide" then r.ryo,r.lose=0,0
		elseif case=="long" then r.ask,r.win,r.lose,r.ryo=1200,2400,1800,98765;for _,n in names do if #Page.line(n)>#Page.line(r.name) then r.name=n end end end
		local panel=H.load("Client/RacketPanel").new(UI.kit,ui.gui,function() end)
		panel:show(r)
		local page=panel.leaf
		if not page then print("(choix) la page n'est pas là") return ui end
		for _=1,900 do if page.body then break end;advance(1/60) end
		if page.body then page.body.born=0 else print("(choix) il n'y a personne") end
		-- (at the mock-up's own moment: five seconds and a half of his eight are left)
		local at=tonumber(process.env.ND_UI_APRES or "") or 2.5
		for _=1,3 do page.t0=os.clock()-at;panel.started=os.clock()-at;local ok,err=pcall(page.step,page,1/60);if not ok then print("(choix) "..tostring(err)) end;advance(1/60) end
		for _=1,40 do page.t0=os.clock()-at;panel.started=os.clock()-at;pcall(page.step,page,1/60) end
		page.step=function() end
		return ui
	end,
	-- (27/12) à qui il veut ressembler (Client/ModelInk) : trois corps en boîtes à la place des trois de la porte ; ND_UI_CAS :
	-- « arrivee » (la question, dans la rue), « deux », « trois » (les suivants), « choisi » (le serveur a dit oui), « seul » (un maître chez lui) ; ND_UI_APRES
	modele=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPan","InkBar","Glass","MovePreview","MenuPoses","PagePoses","PageActor","MenuScene","StylePreview","FaceCam","PageCast","TalkLens","ChoiceInk"} do pcall(H.load,"Client/"..n) end
		H.load("Shared/Config").UI4=true
		local ui=interface()
		local case=process.env.ND_UI_CAS
		local rgb,CF,V3=roblox.Color3.fromRGB,H.C,roblox.Vector3.new
		local me=figure(rgb(236,200,160),rgb(92,62,46),rgb(44,56,110),rgb(48,54,78));player.Character=me
		local hub,holder=Gui.new("Folder"),Gui.new("Folder");hub.Name="NinjaDuelHub";holder.Name="Masters";holder.Parent=hub
		local find=world.FindFirstChild
		world.FindFirstChild=function(o,n) if n=="NinjaDuelHub" then return hub end return find(o,n) end
		-- (où ils attendent dans le village d'aujourd'hui)
		local Map=setmetatable({Welcome=H.load("Shared/RoundVillage").Welcome},{__index=H.load("Shared/HubMap")})
		local Masters,View=H.load("Shared/Masters"),H.load("Shared/MastersView")
		local ids,far={},0
		for id in Map.Welcome do table.insert(ids,id) end
		table.sort(ids,function(x,y) return Map.Welcome[x].at.X<Map.Welcome[y].at.X end)
		local looks={{rgb(238,206,168),rgb(196,150,70),rgb(190,110,60),rgb(150,90,54)},{rgb(214,164,124),rgb(40,36,40),rgb(70,120,84),rgb(60,96,72)},{rgb(240,214,190),rgb(48,44,66),rgb(66,84,140),rgb(196,196,206)}}
		for i,id in ids do
			local w=Map.Welcome[id]
			local m=figure(table.unpack(looks[i]));m.Name=id;m.Parent=holder
			m.HumanoidRootPart.CFrame=CF.lookAt(V3(w.at.X,2.85,w.at.Z),V3(w.at.X+w.face.X,2.85,w.at.Z+w.face.Z));stand(m)
			m.GetPivot=function() return m.HumanoidRootPart.CFrame end
			far=if far==0 then w.at.Z else math.max(far,w.at.Z)
		end
		local mid=Map.Welcome[ids[2]].at
		me.HumanoidRootPart.CFrame=CF.new(mid.X,2.85,far+15);stand(me)
		world.Raycast=function(_,from,dir) if dir.Y<0 and from.Y+dir.Y<=0 then return {Position=V3(from.X,0,from.Z),Distance=from.Y,Instance=me} end end
		camera.CFrame=CF.lookAt(V3(mid.X,8,far+27),V3(mid.X,3.5,far-8));camera.FieldOfView=70
		local theirs={state="ready",needStarter=case~="choisi",owned={},mastery={},trees={},starter=nil}
		if case=="choisi" then theirs.owned[ids[1]]=true;theirs.starter=ids[1];theirs.selected=ids[1];theirs.mastery[ids[1]]=0;theirs.trees[ids[1]]={points=0,free=0,unlocked={},active={}} end
		if case=="seul" then theirs.needStarter=false;theirs.owned.Lion=true;theirs.starter="Lion";theirs.selected="Lion";theirs.mastery.Lion=700;theirs.trees.Lion={points=7,free=0,unlocked={},active={}} end
		local page=H.load("Client/ModelInk").new({order=function() return ids end,model=function(id) return holder:FindFirstChild(id) end,card=function(id) return View.card(theirs,id) end,act=function() end,says=function(id) return {name=H.load("Shared/KitTexts").name(id),line="You came all this way to my door. Good. Show me what the Avenger taught you.",note=View.asks(theirs,id)} end,
			wants=function() return theirs.needStarter end,free=function() return true end,place=function(id) return Map.Masters[id] and Map.Masters[id].place end,later=#Masters.Kits-#Masters.Starters,changed=function() end})
		local Lens=H.load("Client/TalkLens")
		if case=="arrivee" then page:walk(me.HumanoidRootPart);if not page:asks() then print("(modele) il ne lui demande rien") end
		elseif case=="seul" then page:show("Legion",true) -- (31/12) un maître chez lui : seul, sa phrase, ce qu'il demande
		else page:show(ids[if case=="deux" then 2 elseif case=="trois" then 3 else 1]) end
		local at=tonumber(process.env.ND_UI_APRES or "") or 9
		for _=1,900 do local all=true;for _,h in page.heads do if h.of and not h.cam then all=false end end;if all and page.open then break end;if not page.open then break end;page.t0=os.clock()-9;pcall(page.step,page,1/60);advance(1/60) end
		local t0=os.clock();while os.clock()-t0<.5 do pcall(Lens.step,1/60) end
		for _=1,40 do page.t0=os.clock()-at;page.turned=os.clock()-at;if page.open then for _,h in page.heads do h.at=0 end end;local ok,err=pcall(page.step,page,1/60);if not ok then print("(modele) "..tostring(err));break end;if _%8==0 then advance(1/60) end end
		page.step=function() end
		local g=Gui.new("ScreenGui");g.Name="Rue";g.IgnoreGuiInset=true;g.DisplayOrder=1;g.Parent=playerGui
		local v=Gui.new("ViewportFrame",g);v.Name="Him";v.Size=roblox.UDim2.fromScale(1,1);v.BackgroundTransparency=1;v.CurrentCamera=camera
		for _,m in holder:GetChildren() do m.Parent=v end
		if process.env.ND_UI_DIT then print("(la caméra)",Lens.at and Lens.at.his,Lens.at and Lens.at.far,camera.FieldOfView,camera.CFrame.Position) end
		return ui
	end,
	-- (27/12) les techniques, dessinées par le DESIGN (Client/DojoInk). ND_UI_CAS : « apprise » (Rasengan, niveau 9), « style »
	-- (le Copieur, onze lignes), « neuve » (le Piège de fil, pas encore appris), « arts », « nature », « fermee » (le niveau
	-- manque), « long » (le nom le plus long), « corps », « vide » (rien à dépenser, niveau 1) ; ND_UI_KIT, ND_UI_CHOIX (le
	-- parchemin, 1 à 7), ND_UI_LIGNE (son nom dans l'arbre, ou son rang) ; ND_UI_APRES (s depuis l'ouverture), ND_UI_GESTE (s du geste entre les deux pages)
	techniques=function()
		for _,n in {"PageKit","Glass","Ink","FightHud","FightEnd","InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPan","PageMenu","ScrollInk","DojoSheet"} do pcall(H.load,"Client/"..n) end
		H.load("Shared/Config").UI4=true
		local ui=interface()
		local case=process.env.ND_UI_CAS or "apprise"
		local Ninja=H.load("Shared/NinjaTree")
		local function tree(level,free,on,off) local all=table.clone(on or {});for _,id in off or {} do table.insert(all,id) end;return {points=free,free=free,mastery=(level-1)*100,unlocked=all,active=on or {}} end
		local told={
			apprise={"Legion",tree(9,9,{"LearnCloneRasengan","LearnMassShadowClone","RasenganFocus","RasenganEconomy","CloneCraft","KunaiChain","KunaiFan","SwapRush","Stamina"},{"RasenganTempo"}),2,"RasenganThrow"},
			style={"Copycat",tree(6,6,{"LearnWaterDragon","Tanto","TantoReach","FangCancel","SharperEyes","PackTempo","Stamina","Reserves"},{"CutCancel"}),6,"CutCancel"},
			neuve={"Lion",tree(6,6,{"PhoenixTempo","WiredFlames","FireMastery"}),3,0},
			fermee={"Lion",tree(6,6,{"PhoenixTempo","WiredFlames","FireMastery"}),2,0},
			long={"Leaf",tree(4,3,{"WhirlwindTempo"}),1,2},
			corps={"Legion",tree(9,9,{"Stamina","ChakraFlow"}),7,1},
			vide={"Lion",tree(1,0),1,1},
			arts={"Legion",tree(9,9),1,1},nature={"Legion",tree(9,9),1,1},
		}
		local q=told[case] or told.apprise
		local kit=process.env.ND_UI_KIT or q[1]
		local rec=Ninja.new()
		if case~="vide" then rec={learned={"NatureLightning","InfusedKunai","WallRunner","QuickRise"},active={"NatureLightning","InfusedKunai","WallRunner"}} end
		local mine={state="ready",owned={Legion=true,Lion=true,Copycat=true,Leaf=true},selected=kit,trees={},mastery={},ninja=Ninja.view(rec,if case=="vide" then 0 elseif case=="arts" then 36 else 28)}
		mine.owned[kit]=true;mine.trees[kit]=q[2]
		local page=H.load("Client/DojoInk").new(ui.gui,function() end,{})
		page:openAt(kit,mine)
		local pick=tonumber(process.env.ND_UI_CHOIX or "") or q[3]
		page.pick=0;page:look(pick)
		-- (une ligne : son nom dans l'arbre, ou son rang)
		local line=process.env.ND_UI_LIGNE or q[4]
		for i,l in page.wall.rolls[page.pick].lines do if l.id==line then line=i end end
		line=tonumber(line) or 1
		if line>0 then page.line=0;page:toLine(line) end
		if case=="arts" then page:turn();page.art={0,0};page:toArt(2,1) elseif case=="nature" then page:turn();page.art={0,0};page:toArt(0,1) end
		local at=tonumber(process.env.ND_UI_APRES or "") or 9
		local gesture=tonumber(process.env.ND_UI_GESTE or "")
		if gesture then page.turnS=gesture end
		page.t0=os.clock()-at;page.told_=os.clock()-at;page.sheet.markAt=os.clock()-at
		local from=os.clock()+20
		local t=0
		env.os=setmetatable({clock=function() return from+t end},{__index=os})
		page.t0=from-at;page.told_=from-at;page.sheet.markAt=from-at
		for i=1,(if gesture then 1 else 90) do
			page.rested=nil
			if gesture then page.face="arts";page.turnS=gesture-1/60 end
			local ok,err=pcall(page.step,page,1/60);if not ok then print("(techniques) "..tostring(err));break end
			advance(1/60)
			if at>=1 then t+=1/60 end
		end
		return ui
	end,
	-- (26/12) les gains, dessinés par le DESIGN (Client/GainInk), aux valeurs de ses maquettes ; ND_UI_CAS : « tenue »,
	-- « rang », « but » (la nouvelle avec l'objectif au-dessus de la bourse) ; pour le niveau « dix », « aura »
	nouvelle=function() return gain("nouvelle") end,
	niveau=function() return gain("niveau") end,
	-- (31/12) dans l'identité du DESIGN ; ND_UI_AVANT=1 : le jeu public
	cibles=function() if not process.env.ND_UI_AVANT then for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPictures","PageMenu","FightHud"} do H.load("Client/"..n) end;H.load("Shared/Config").UI4=true end;local ui,UI=interface();local v=H.load("Client/SoloView").new(UI.kit,ui.gui,function() end);local kind=process.env.ND_UI_SOLO or "targets"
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
	champion_avant=function() local ui,UI=interface();local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render({phase="Champion",cup={seats={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"},me=5,champion=5,winners={[1]=2,[2]=3,[3]=5,[4]=7,[5]=2,[6]=5,[7]=5},over=true,reward={amount=150,ryo=300}}});return ui end,
	suivi=function() local ui,UI=interface();local d=duel(plate("GentleFist"),plate("Lion"),{spectate=true,cup={next={roundName="QUARTER-FINAL"}}});ui:render(d);local c=H.load("Client/CupScreen").new(ui,function() end,UI.kit);c:render(d);return ui end,
	rideau=function() local ui=interface();H.load("Client/Curtain").start(playerGui,{loading=true,progress=.6});return ui end,
	-- (26/12) le chargement, dessiné par le DESIGN (Client/CurtainInk) ; ND_UI_PART : ce qui est prêt (0 à 1)
	chargement=function()
		-- (un fichier lu dans un fil attend que tout le reste ait fini : tout est lu avant)
		for _,n in {"PageKit","Glass","Ink","FightHud","InkBar","InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		math.randomseed(1)
		local V=H.load("Client/CurtainInk");V.TIPS={V.TIPS[1]}
		H.load("Client/Curtain").start(playerGui,{loading=true,hub=true,progress=(tonumber(process.env.ND_UI_PART or "") or .62)/.75})
		-- (ses horloges sont les vraies)
		local t0=os.clock()
		local function painted() local g=playerGui:FindFirstChild("map",true);return g and g.ImageTransparency<.02 end
		while os.clock()-t0<20 and not painted() do advance(1/60) end
		if not painted() then print("(le rideau) la Porte n'est pas venue") end
	end,
	touches=function() local ui=fight(duel(plate("Leaf"),plate("Mirage")));ui:toggleControls()
		-- (Main.client: his buttons go under a sheet)
		for _,g in playerGui:GetChildren() do if g.Name=="NinjaTouch" then g.Enabled=false end end
		if process.env.ND_UI_MANETTE then ui:buildControls("pad") end
		return ui end,
	commandes=function() return keysPage(fight,duel,plate) end,
	attente=function() local ui=interface();ui:render({phase="Queue",queue={since=12,fighter="Leaf",code=process.env.ND_UI_CODE}});return ui end,
	entrainement=function() return fight(duel(plate("Leaf"),plate("Mirage"),{tutorial={index=3,total=9,title="Break his guard",key="RMB",pad="△",touch="HEAVY",id="break"}})) end,
	voyou=function() local ui,UI=interface();H.load("Client/RacketPanel").new(UI.kit,ui.gui,function() end):show({id=7,name="Ryoji",line="Your Ryō or we fight.",ask=120,win=200,lose=60,ryo=640},0);return ui end,
	duel=function() return fight(duel(plate("Leaf",{health=96,ultimate=100,ultimateReady=true}),plate("Mirage",{health=70}),{})) end,
	-- (26/12) l'écran de combat du DESIGN (Client/FightHud), aux valeurs de ses deux maquettes ; ND_UI_KIT : un autre
	-- combattant, ND_UI_CAS : « page » (la seconde page), « dur » (tout ce que la maquette ne montre pas), « ecole »
	-- (la leçon du premier combat), « formation » (celle d'un kit)
	combat=function() return new({}) end,
	impact=function() return new({hit=true}) end,
	noms=function() return fight(duel(plate("Leaf",{health=140}),plate("Mirage",{subCharges=1}),{round=3,wins={human=1,bot=1}})) end,
	lecon=function() return fight(duel(plate("Leaf"),plate("GentleFist"),{tutorial={index=3,total=9,title="Run up the wall, then rebound",key="MOVE INTO THE WALL, THEN SPACE",pad="× AT THE WALL",touch="Push into the wall, then JUMP",id="wall"}})) end,
	coach=function() return fight(duel(plate("Leaf"),plate("GentleFist"),{first={title="WATCH OUT!",line=""},tutorial={index=1,total=6,title="He's attacking: guard",key="HOLD F",pad="L1",touch="Hold GUARD",id="guard",first=true,coach=true}})) end,
	-- (27/12) ce que quelqu'un dit au-dessus de sa tête, sur le lin de DESIGN (Client/SpokenInk) : ND_UI_DITLE « nom|phrase »,
	-- ND_UI_TETE « x|y » : où est sa tête (px)
	parle=function()
		for _,n in {"InkData","InkArt","InkArt1","InkArt2","InkArt3","InkArt4","InkArt5","InkDuel","InkPan","FightHud","SpokenInk"} do H.load("Client/"..n) end
		H.load("Shared/Config").UI4=true
		local ui=interface()
		local who,line=string.match(process.env.ND_UI_DITLE or "ONIGIRI KEN|Loser buys the rice balls.","^(.-)|(.*)$")
		local x,y=string.match(process.env.ND_UI_TETE or "","^(%d+)|(%d+)$")
		local camera=workspace_ and workspace_.CurrentCamera or env.workspace.CurrentCamera
		local V=roblox.Vector3
		local view=camera.ViewportSize
		camera.WorldToViewportPoint=function() return V.new(tonumber(x) or view.X/2,tonumber(y) or view.Y*.52,20),true end
		local head=Gui.new("Part");head.Name="Head"
		local him=Gui.new("Model");head.Parent=him
		ui:openScreen()
		local now=H.load("Client/UI").serverNow()
		local d={phase="Duel",epoch=1,intro=3,dare={kit="Legion",who=who,line=line,lineFor=9,vsFor=1.5,at=now}}
		local ok,err=pcall(ui.dare,ui,d,nil,him,nil,now);if not ok then print("(parle) "..tostring(err)) end
		advance(.5);pcall(ui.dare,ui,d,nil,him,nil,now)
		return ui end,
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
	-- (31/12 : dans les lettres du DESIGN, par-dessus son combat ; ND_UI_AVANT : celui d'avant)
	ultime=function() local ui=if process.env.ND_UI_AVANT then interface() else new({})
		pcall(H.load,"Client/Effects") -- (it hands UltimateFX its tools)
		local FX=H.load("Client/UltimateFX");local fx={}
		FX.banner(fx,process.env.ND_UI_ULTIME or "128 PALMS",roblox.Color3.fromRGB(196,200,255),30)
		FX.textPop(fx,process.env.ND_UI_MOT or "64 PALMS",roblox.Color3.fromRGB(230,234,255),if process.env.ND_UI_GRAND then "big" else nil,30)
		return ui end,
	arbre=function() local ui=interface();ui.treePanel:show("Leaf",kits);local b=tonumber(process.env.ND_UI_BRANCHE or "");if b then ui.treePanel.branch=b;ui.treePanel.selected=nil;ui.treePanel:draw() end return ui end,
	ninja=function() local ui=interface();ui.treePanel:show("Leaf",kits);ui.treePanel.tab="ninja";ui.treePanel.branch=nil;ui.treePanel.selected=nil;ui.treePanel:draw();return ui end,
	boutique_avant=function() local ui=interface();ui.shopPanel:show(kits,"KITS","shop");return ui end,
	marche_avant=function() local ui=interface();ui.shopPanel:show(kits,"OUTFIT","market");return ui end,
	capes=function() local ui=interface();ui.shopPanel:show(kits,"OUTFIT","market");advance(.2);local b=ui.shopPanel.body;ui.shopPanel.hold.Size=ui.shopPanel.hold.Size;b.CanvasPosition=roblox.Vector2.new(0,tonumber(process.env.ND_UI_BAS or "2200"));return ui end,
	creation_avant=function() local ui,UI=interface();local C=H.load("Client/CreatorPanel");local c=C.new(UI.kit,ui.gui,function() end);c.step=tonumber(process.env.ND_UI_ETAPE or "1");c:show();return ui end,
	inscription_avant=function() local ui,UI=interface();local Cup=H.load("Client/CupEntry");local c=Cup.new(UI.kit,ui.gui,function() end);c:show("Leaf",{active=kits.trees.Leaf.active});return ui end,
	inscription=entering,
	tournoi=hill,
	rivaux=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,process.env.ND_UI_ONGLET or "rivals");return ui end,
	classe=function() local ui,UI=interface();local b=ui.duelBoard or H.load("Client/DuelBoard").new(UI.kit,ui.gui,function() end,ui);b:show(kits,"ladder");return ui end,
}
if not scene or not SCENES[scene] then local l={};for k in SCENES do table.insert(l,k) end table.sort(l);print("scènes : "..table.concat(l,", "));process.exit(1) end
SCENES[scene]()
advance(1.2)
if process.env.ND_UI_INVITE and process.env.ND_UI_INVITE~="" then invites(process.env.ND_UI_INVITE) end
if process.env.ND_UI_DIRE and process.env.ND_UI_DIRE~="" then says(process.env.ND_UI_DIRE,process.env.ND_UI_OU or "page") end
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
local memory={}
for _,im in made do if im.px then local path=string.format("%s.%d.rgba",out,im.id);fs.writeFile(path,buffer.tostring(im.px));memory["mem:"..im.id]={im.Size.X,im.Size.Y,path} end end
fs.writeFile(out,serde.encode("json",{memory=memory,w=W,h=HT,notch=Gui.notch,scene=scene,screens=list,images=images,bar={services.GuiService.TopbarInset.Min.X,services.GuiService.TopbarInset.Max.Y}}))
for line in Gui.refused do print("(Roblox refuserait) "..line) end
print("écrit "..out)
