-- (27/12) The real client and the real server on one stage, without Studio: the village's screen, its menu, its pages on
-- stand-in objects (tools/ui/gui), the server's rules on a profile kept in memory, and his real keys. What a page asks is
-- answered as in the game. tests/VillageFlow (a player who has fought already), tests/FirstSteps (his very first minutes).
--   local S=require("./VillageStage")({new=true})   new: nothing done yet, at the foot of the gate; else a life before today
--   S.press("Q")  S.run(.3)  S.play(60,true,till)  S.up()  S.sends(n)  S.menu("shop")  S.home()  S.now().phase  S.last(true)  S.wait(3)
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
H.readAll()
local env=H.envBase
local Enum=env.Enum
return function(opts)
opts=opts or {}
local S={H=H,Gui=Gui}
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
local warned={}
env.warn=function(...) local t={...};for i,v in t do t[i]=tostring(v) end;table.insert(warned,table.concat(t," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys={},{}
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
local bound={}
local prompts=Gui.signal()
local PPS={Enabled=true,PromptTriggered=prompts}
local hand=Enum.UserInputType.Keyboard
local guiService={TopbarInset=roblox.Rect.new(124,0,1600,58),GetGuiInset=function() return roblox.Vector2.new(0,58),roblox.Vector2.zero end}
local UIS={GamepadEnabled=false,TouchEnabled=false,KeyboardEnabled=true,InputBegan={Connect=function(_,fn) table.insert(keys,fn);return {Disconnect=function() end} end},InputChanged=Gui.signal(),InputEnded=Gui.signal(),JumpRequest=Gui.signal(),LastInputTypeChanged=Gui.signal(),
	GetLastInputType=function() return hand end,IsKeyDown=function() return shift end,GetFocusedTextBox=function() return nil end}
-- (a key goes first to whoever took it, the last by its rank; what he keeps, the others hear as already taken)
local taken={}
local CAS={BindActionAtPriority=function(_,name,fn,_,rank,...) taken[name]={fn=fn,rank=rank,keys={...}} end,BindAction=function(_,name,fn,_,...) taken[name]={fn=fn,rank=2000,keys={...}} end,UnbindAction=function(_,name) taken[name]=nil end}
local players={LocalPlayer=player,GetPlayerFromCharacter=function(_,m) return if m==player.Character then player else nil end,GetPlayers=function() return {player} end,PlayerAdded=Gui.signal(),PlayerRemoving=Gui.signal()}
env.game={GetService=function(_,name)
	if name=="Players" then return players end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="RunService" then return {IsStudio=function() return true end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},BindToRenderStep=function(_,n,_,fn) bound[n]=fn end,UnbindFromRenderStep=function(_,n) bound[n]=nil end} end
	if name=="UserInputService" then return UIS end
	if name=="GuiService" then return guiService end
	if name=="ProximityPromptService" then return PPS end
	if name=="ContextActionService" then return CAS end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	-- (a move is at its end at once, and says so when it would have been)
	if name=="TweenService" then return {Create=function(_,o,how,goal) local t={Completed=Gui.signal()}
		local n=0
		function t.Play() n+=1;local mine=n;for k,v in goal do pcall(function() o[k]=v end) end;
			local turns=(how and how[4]) or 0
			if turns>=0 then table.insert(later,{clock+((how and how[1]) or 1)*(turns+1)+((how and how[6]) or 0),function() if n==mine then t.Completed:Fire(Enum.PlaybackState.Completed) end end,{}}) end
		end
		function t.Cancel() n+=1 end
		return t end} end
	if name=="TextService" then return {GetTextSize=function(_,t,size) return roblox.Vector2.new(#t*size*.5,size) end,GetTextBoundsAsync=function(_,q) return roblox.Vector2.new(#q.Text*q.Size*.5,q.Size) end} end
	if name=="ContentProvider" then return {PreloadAsync=function() end} end
	if name=="CollectionService" then return {GetTags=function() return {} end,GetTagged=function() return {} end,RemoveTag=function() end,GetInstanceAddedSignal=function() return Gui.signal() end,GetInstanceRemovedSignal=function() return Gui.signal() end} end
	if name=="EncodingService" or name=="SoundService" then return {} end
	if name=="HttpService" then return {GenerateGUID=function() return "server-1" end,JSONEncode=function() return "{}" end} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
Config.UI4=true;Config.Hub=Config.Hub or {};Config.Hub.Enabled=true
local I=H.load("Client/Ink");I.ready=function() return true end;I.art=function(name) return "picture of "..name end;I.picture=I.art
local UI=H.load("Client/UI")
local Hub=H.load("Client/HubClient")
local Ranked=H.load("Shared/Ranked")
local Rivals=H.load("Shared/Rivals")
Gui.view={X=1600,Y=900};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(1600,900)
pcall(function() env.workspace.CurrentCamera.GetPropertyChangedSignal=function() return {Connect=function() end} end end)
local function body(name)
	local m=Gui.new("Model");m.Name=name
	for _,p in {"HumanoidRootPart","Head","UpperTorso"} do local q=Gui.new("Part",m);q.Name=p;q.CFrame=roblox.CFrame.new();q.Position=roblox.Vector3.zero;q.Size=roblox.Vector3.one end
	Gui.new("Humanoid",m).Name="Humanoid"
	return m
end
player.Character=body("ForgeStudio")
-- the real server, on a profile kept in memory: what a page asks is answered as in the game
local Progression=H.load("Server/Progression")
local Repo=H.load("Server/ProfileRepository")
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
Config.Progression.Enabled=true
Progression.repo=nil;Progression.init(Repo.memoryStore())
local attributes={}
local who={UserId=1,Name="ForgeStudio",DisplayName="ForgeStudio",Parent=players,GetAttribute=function(_,k) return attributes[k] end,SetAttribute=function(_,k,v) attributes[k]=v;player:SetAttribute(k,v) end,Character=nil}
local current={epoch=0,phase="Selection"}
local hub,ui
local function hear(data)
	if data.epoch<(current.epoch or 0) then return end
	current=data
	if hub then hub:render(data) end
	if ui then ui:render(data);ui.lobbyPanel:render(data);ui.cupScreen:render(data) end
end
-- (the village is there: its duels are fought in its places, its own bodies and walls are tests/Hub's)
local Village=H.load("Server/Hub");Village.built=true;Village.enter=function() end;Village.bodies=Village.bodies or {}
local server=Matches.new({FireClient=function(_,_,data) hear(data) end})
local sent={}
local function send(action,extra)
	local payload={action=action,epoch=current.epoch}
	if type(extra)=="table" then for k,v in extra do payload[k]=v end end
	table.insert(sent,payload)
	server:request(who,payload)
end
server:selection(who)
assert(Progression.load(who),"his profile is not read")
if not opts.new then
	local Shop=H.load("Shared/Shop")
	local picks={hair=""};for _,slot in {"top","bottom","feet"} do for _,item in Shop.inSlot(slot) do if item.base and not item.hidden then picks[slot]=item.id;break end end end
	assert(Progression.create(who,picks) and Progression.chooseStarter(who,"Lion") and Progression.run(who,"earnRyo",{amount=5000}),"he has no life before today")
end
ui=UI.new(screens,send)
ui.lobbyPanel=H.load("Client/LobbyPanel").new(ui,{OnClientEvent={Connect=function() end},FireServer=function(_,q) if q.op~="open" and q.op~="close" and q.op~="fighter" then table.insert(sent,q) end end},UI.kit)
ui.cupScreen=H.load("Client/CupScreen").new(ui,send,UI.kit)
local made
made,hub=pcall(Hub.new,ui,{},send,{Enable=function() end,Disable=function() end})
assert(made,"the village's screen is not made: "..tostring(hub))
local function run(seconds) for _=1,math.ceil(seconds*10) do -- (ten images a second: each page lives by its clock)
	clock+=1/10
	for i=#later,1,-1 do if later[i][1]<=clock then local q=table.remove(later,i);q[2](table.unpack(q[3])) end end
	for _,fn in frames do local ok,err=pcall(fn,1/10);if not ok then table.insert(warned,"frame: "..tostring(err)) end end
	for _,fn in table.clone(bound) do local ok,err=pcall(fn,1/10);if not ok then table.insert(warned,"bound: "..tostring(err)) end end
end end
local last=false -- (the last listener first)
local function press(code)
	hand=if string.find(code,"^Button") or string.find(code,"^DPad") then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard
	local input={KeyCode=Enum.KeyCode[code],UserInputType=hand,Position=roblox.Vector3.zero}
	local first={};for name,q in taken do if table.find(q.keys,input.KeyCode) then table.insert(first,{name,q}) end end
	table.sort(first,function(x,y) return x[2].rank>y[2].rank end)
	local kept=false
	for _,q in first do if q[2].fn(q[1],Enum.UserInputState.Begin,input)~=Enum.ContextActionResult.Pass then kept=true;break end end
	-- (Roblox does not say in which order: the first to have asked, or the last)
	local all=table.clone(keys);if last then local r={};for i=#all,1,-1 do table.insert(r,all[i]) end;all=r end
	for _,fn in all do fn(input,kept) end
	for _,q in first do if taken[q[1]] then q[2].fn(q[1],Enum.UserInputState.End,input) end end
end
hub.move.step=function() local c=player.Character;return if opts.new then c and c:FindFirstChild("HumanoidRootPart") else nil end -- (his walk is tests/Hub's: he stands where he is put)
if not opts.new then
	-- a life before today: his first duel done, a few rungs climbed
	for _=1,6 do assert(Progression.run(who,"gainMastery",{fighter="Lion",amount=80})) end
	server:selection(who)
	local n=0;for _,row in (current.kits.ladder and current.kits.ladder.rows) or {} do if row.id and not row.me and n<3 then n+=1;Progression.rivalDuel(who,row.id,true) end end
	clock+=5;server:selection(who);run(12)
end

local function up() -- the pages that are there
	local on={}
	local function at(name,p,vis) if p and (if vis~=nil then vis else p:shown()) then table.insert(on,name) end end
	local b=ui.duelBoard
	at("path",b.path);at("duels",b.leaf);at("old duels",b,b.root.Visible)
	at("techniques",ui.dojo);at("old tree",ui.treePanel);at("dressing",ui.dressing)
	at("market",ui.shopPanel.market);at("shop",ui.shopPanel.shop);at("old shop",ui.shopPanel,ui.shopPanel.root.Visible)
	at("settings",ui.settings.page);at("old settings",ui.settings,ui.settings.root.Visible)
	at("controls",ui.controlsSheet and ui.controlsSheet.page);at("entry",ui.cupEntry and ui.cupEntry.page);at("old entry",ui.cupEntry,ui.cupEntry~=nil and ui.cupEntry.root.Visible)
	at("bracket",ui.cupScreen.page);at("lobby",ui.lobbyPanel);at("tables",ui.leaderboard);at("eight",hub.eight)
	at("map",hub.map,hub.map.root.Visible);at("outfits",ui.outfitPanel);at("wardrobe",ui.wardrobe);at("menu",hub.ink.menu4,hub.ink.menu4~=nil and hub.ink.menu4.open)
	return table.concat(on," + ")
end
local function sends(n) local said={};for i=n+1,#sent do local a=tostring(sent[i].action or sent[i].op);if a~="Screen" then table.insert(said,a) end end;return table.concat(said,", ") end
local function village() return up()=="" and not hub.card.Visible and not hub.menuOpen and not hub.board and current.phase=="Selection" end
-- back to the street, by whatever closes: between two of the tests' own steps, not what is tested
local function home()
	last=false
	if current.phase~="Selection" then clock+=3;server:selection(who);run(.3) end
	hub:hideCard()
	for _=1,8 do
		if village() then return end
		if ui.dressing and ui.dressing:shown() then ui.dressing:close();run(1.5) end;if ui.dojo and ui.dojo:shown() then ui.dojo:close() end
		hub:closePanels();if ui.cupScreen.page and ui.cupScreen.page:shown() then ui.cupScreen.page:hide() end;if ui.cupEntry then ui.cupEntry:hide() end;if hub.map.root.Visible then hub.map:closeBigMap() end;if ui.controlsShown and ui:controlsShown() then press("Tab") end
		hub:toggleMenu(false);hub:apply();run(.3)
	end
	assert(village(),"he cannot be brought back to the street from « "..up().." »")
end
-- the game goes on: the server's rules thirty times a second, the screen ten. both: the computer leads his fighter too (as
-- the work places do, Server/DevHooks); till: stops when it says so. Gives how long it was.
local AI=H.load("Server/AI")
local pilot
local function play(limit,both,till)
	local t=0
	while t<limit and not (till and till(current)) do
		for _=1,3 do
			clock+=1/30
			local s=server.sessions[who]
			if both and s and s.phase=="Duel" and s.combat and s.human then
				if not pilot or pilot.actor~=s.human then pilot=AI.new(s.combat,s.human,99) end
				local ok,err=pcall(pilot.update,pilot,s.combat.now);if not ok then table.insert(warned,"pilot: "..tostring(err)) end
				s.human.lastMove=env.os.clock() -- (his stick is not stale; `autopilot` would do it, and pay nothing)
			end
			local ok,err=pcall(server.update,server,1/30,env.workspace.GetServerTimeNow());if not ok then table.insert(warned,"server: "..tostring(err)) end
		end
		clock-=1/10;run(.1);t+=.1
	end
	return t
end
local function menu(name) press("N");run(.3);assert(up()=="menu","no menu: « "..up().." »");hub.ink.menu4:select(name,true);press("Return");run(.4) end
S.hub,S.ui,S.server,S.who,S.player,S.sent,S.warned,S.Progression,S.guiService,S.lighting=hub,ui,server,who,player,sent,warned,Progression,guiService,lighting
S.press,S.run,S.up,S.sends,S.village,S.home,S.menu,S.send,S.body,S.PPS,S.prompts,S.play=press,run,up,sends,village,home,menu,send,body,PPS,prompts,play
function S.now() return current end
function S.last(on) last=on end
function S.keys() hand=Enum.UserInputType.Keyboard end
function S.pad() hand=Enum.UserInputType.Gamepad1 end
function S.wait(t) clock+=t end
return S
end
