-- (27/12) The real client and the real server on one stage, without Studio: the village's screen, its menu, its pages on
-- stand-in objects (tools/ui/gui), the server's rules on a profile kept in memory, and his real keys. What a page asks is
-- answered as in the game. tests/VillageFlow (a player who has fought already), tests/FirstSteps (his very first minutes).
--   local S=require("./VillageStage")({new=true})   new: nothing done yet, at the foot of the gate; else a life before today
--   S.tap(button)  S.buttons()  phone=true: a phone, his finger
--   pad=true: a pad, and what Roblox does with it: what is chosen takes A, the arrows go from one to another; S.beside(o,"Left")
--   old=true: the screens of the public game, the DESIGN's off
--   two=true: somebody else is in the village, a real player with his own profile: S.other.now() what his screen was told last,
--   S.other.send(action,extra), S.other.ask(op,extra) and S.other.heard: the lobby (Server/Lobby); both: led by the computer too
--   duel=true (and two): this server is a duel's own, made for the two of them (they were on two servers): he is there first,
--   S.other.arrives(); S.left(player): where he is sent back to (« home »), or nil
--   new=true: S.stand(where)  S.at("Leaf"): where the one who waits at the gate is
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
do -- (a friend's code is drawn letter by letter)
	local chance=env.Random
	env.Random={new=function(...) local r=chance.new(...);if not r.NextInteger then local at=7;r.NextInteger=function(_,a,b) at=(at*1103515245+12345)%2147483648;return a+(at//65536)%(b-a+1) end end;return r end}
end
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
local phone=opts.phone==true
local wide,tall=if phone then 844 else 1600,if phone then 390 else 900
local hand=if phone then Enum.UserInputType.Touch else Enum.UserInputType.Keyboard
local guiService
do -- (what is chosen under a pad: told when it changes, as Roblox does)
	local chosen,changed=nil,Gui.signal()
	local fixed={TopbarInset=roblox.Rect.new(if phone then 140 else 124,0,wide,58),GetGuiInset=function() return roblox.Vector2.new(0,58),roblox.Vector2.zero end,GetPropertyChangedSignal=function(_,k) return if k=="SelectedObject" then changed else Gui.signal() end}
	guiService=setmetatable({},{__index=function(_,k) if k=="SelectedObject" then return chosen end;return fixed[k] end,__newindex=function(_,k,v) if k~="SelectedObject" then fixed[k]=v return end;if chosen~=v then local was=chosen;chosen=v;if was then was.SelectionLost:Fire() end;if v then v.SelectionGained:Fire() end;changed:Fire() end end})
end
local UIS={GamepadEnabled=false,TouchEnabled=phone,KeyboardEnabled=not phone,InputBegan={Connect=function(_,fn) table.insert(keys,fn);return {Connected=true,Disconnect=function() local i=table.find(keys,fn);if i then table.remove(keys,i) end end} end},InputChanged=Gui.signal(),InputEnded=Gui.signal(),JumpRequest=Gui.signal(),LastInputTypeChanged=Gui.signal(),
	GetLastInputType=function() return hand end,IsKeyDown=function() return shift end,GetFocusedTextBox=function() return nil end}
-- (a key goes first to whoever took it, the last by its rank; what he keeps, the others hear as already taken)
local taken={}
local CAS={BindActionAtPriority=function(_,name,fn,_,rank,...) taken[name]={fn=fn,rank=rank,keys={...}} end,BindAction=function(_,name,fn,_,...) taken[name]={fn=fn,rank=2000,keys={...}} end,UnbindAction=function(_,name) taken[name]=nil end}
local guest=nil
if opts.two then guest=Gui.new("Player");guest.Name="KibaPlays";guest.DisplayName="KibaPlays";guest.UserId=2 end
local players={LocalPlayer=player,GetPlayerByUserId=function(_,id) return if id==player.UserId then player elseif guest and id==guest.UserId then guest else nil end,GetPlayerFromCharacter=function(_,m) return if m==player.Character then player elseif guest and m==guest.Character then guest else nil end,GetPlayers=function() return {player,guest} end,PlayerAdded=Gui.signal(),PlayerRemoving=Gui.signal()}
env.game={GetService=function(_,name)
	if name=="Players" then return players end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="RunService" then return {IsStudio=function() return true end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Connected=true,Disconnect=function() local i=table.find(frames,fn);if i then table.remove(frames,i) end end} end},Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Connected=true,Disconnect=function() local i=table.find(frames,fn);if i then table.remove(frames,i) end end} end},BindToRenderStep=function(_,n,_,fn) bound[n]=fn end,UnbindFromRenderStep=function(_,n) bound[n]=nil end} end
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
Config.UI4=opts.old~=true;Config.Hub=Config.Hub or {};Config.Hub.Enabled=true
local I=H.load("Client/Ink");I.ready=function() return true end;I.art=function(name) return "picture of "..name end;I.picture=I.art
local UI=H.load("Client/UI")
local Hub=H.load("Client/HubClient")
local Ranked=H.load("Shared/Ranked")
local Rivals=H.load("Shared/Rivals")
Gui.view={X=wide,Y=tall};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(wide,tall)
pcall(function() env.workspace.CurrentCamera.GetPropertyChangedSignal=function() return {Connect=function() end} end end)
local function body(name)
	local m=Gui.new("Model");m.Name=name
	for _,p in {"HumanoidRootPart","Head","UpperTorso"} do local q=Gui.new("Part",m);q.Name=p;q.CFrame=roblox.CFrame.new();q.Position=roblox.Vector3.zero;q.Size=roblox.Vector3.one end
	local hum=Gui.new("Humanoid",m);hum.Name="Humanoid";hum.GetState=function() return Enum.HumanoidStateType.Running end;hum.ChangeState=function() end
	return m
end
player.Character=body("ForgeStudio")
-- (31/12) the village's own: the eight at home and the proctor, as the server puts them there. None on a duel's own server.
if not opts.new and not opts.duel then
	local HubMap=H.load("Shared/HubMap")
	local folder,masters=Gui.new("Folder"),Gui.new("Folder");folder.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=folder
	-- (31/12: named as the server names them, so his name stands over his head as in the game)
	local function home(id,at) local m=body(id);m.Parent=masters;m:SetAttribute(if id=="Proctor" then "NinjaBoard" else "NinjaMaster",if id=="Proctor" then true else id);for _,p in m:GetChildren() do if p.ClassName=="Part" then p.CFrame=roblox.CFrame.new(HubMap.Origin+at);p.Position=HubMap.Origin+at end end end
	for id,spot in HubMap.Masters do home(id,spot.at) end
	home("Proctor",HubMap.Proctor.at)
	local before=env.workspace.FindFirstChild
	env.workspace.FindFirstChild=function(o,n,...) if n=="NinjaDuelHub" then return folder end;return if before then before(o,n,...) else nil end
end
if guest then guest.Character=body("KibaPlays") end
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
	-- (what Client/Main adds to it: what is in his hand)
	data.touch=hand==Enum.UserInputType.Touch;data.gamepad=hand==Enum.UserInputType.Gamepad1
	current=data
	if hub then hub:render(data) end
	if ui then ui:render(data);ui.lobbyPanel:render(data);ui.cupScreen:render(data) end
end
-- (the village is there: its duels are fought in its places, its own bodies and walls are tests/Hub's)
local Village=H.load("Server/Hub");Village.built=true;Village.enter=function() end;Village.bodies=Village.bodies or {}
local other=nil
local server=Matches.new({FireClient=function(_,to,data) if other and to==other.who then if data.epoch>=(other.current.epoch or 0) then other.current=data end else hear(data) end end})
local sent={}
local function send(action,extra)
	local payload={action=action,epoch=current.epoch}
	if type(extra)=="table" then for k,v in extra do payload[k]=v end end
	table.insert(sent,payload)
	server:request(who,payload)
end
server:selection(who)
assert(Progression.load(who),"his profile is not read")
-- somebody else, and the lobby between them, on this server alone (two servers are tests/Lobby's)
local lobbyTells=Gui.signal()
local lobby=nil
if guest then
	local his={}
	local q={UserId=guest.UserId,Name=guest.Name,DisplayName=guest.DisplayName,Parent=players,GetAttribute=function(_,k) return his[k] end,SetAttribute=function(_,k,v) his[k]=v;guest:SetAttribute(k,v) end,Character=nil}
	other={who=q,player=guest,current={epoch=0,phase="Selection"},heard={}}
	server:selection(q)
	assert(Progression.load(q),"the other's profile is not read")
	local Shop=H.load("Shared/Shop")
	local picks={hair=""};for _,slot in {"top","bottom","feet"} do for _,item in Shop.inSlot(slot) do if item.base and not item.hidden then picks[slot]=item.id;break end end end
	assert(Progression.create(q,picks) and Progression.chooseStarter(q,"Leaf") and Progression.run(q,"earnRyo",{amount=5000}),"the other has no life before today")
	server:selection(q)
	local Lobby=H.load("Server/Lobby")
	local svc=Lobby.defaultServices()
	svc.store,svc.messaging,svc.teleport=nil,nil,nil
	svc.players,svc.jobId,svc.placeId,svc.privateServerId=players,"server-1",0,""
	S.sentTo={}
	if opts.duel then
		svc.privateServerId,svc.privateServerOwnerId="duel-1",0
		svc.store={GetSortedMap=function() return {SetAsync=function() end,RemoveAsync=function() end,GetRangeAsync=function() return {} end} end,
			GetHashMap=function() return {GetAsync=function(_,id) return if id=="duel-1" then {a=2,b=1,fa="Leaf",fb="Lion"} else nil end,SetAsync=function() end} end}
		svc.teleport={TeleportAsync=function(_,_,list,options) for _,p in list do S.sentTo[p]=if options and options.ReservedServerAccessCode then "a duel" else "home" end end}
		svc.teleportOptions=function(code) return {ReservedServerAccessCode=code} end
	end
	svc.now=function() return clock end;svc.spawn=go;svc.friends=function() return {} end
	local n=0;svc.guid=function() n+=1;return "challenge-"..n end
	svc.remote={FireClient=function(_,to,data) if to==q then table.insert(other.heard,data) else lobbyTells:Fire(data) end end}
	lobby=Lobby.new(server,svc);server.lobby=lobby
	if not opts.duel then lobby:track(who);lobby:track(q) end
	function other.arrives() server:selection(q);lobby:track(q) end
	function S.left(p) return S.sentTo[p] end
	function other.now() return other.current end
	function other.send(action,extra)
		local payload={action=action,epoch=other.current.epoch}
		if type(extra)=="table" then for k,v in extra do payload[k]=v end end
		server:request(q,payload)
	end
	function other.ask(op,extra) local payload={op=op};if type(extra)=="table" then for k,v in extra do payload[k]=v end end;lobby:request(q,payload) end
	-- what the lobby told him last of that kind
	function other.told(kind) for i=#other.heard,1,-1 do if other.heard[i].kind==kind then return other.heard[i] end end return nil end
	-- he leaves the game
	function other.leaves() lobby:untrack(q);server:remove(q);other.gone=true end
	-- … and comes back
	function other.comes() other.gone=nil;other.current={epoch=0,phase="Selection"};server:selection(q);lobby:track(q) end
end
if not opts.new then
	local Shop=H.load("Shared/Shop")
	local picks={hair=""};for _,slot in {"top","bottom","feet"} do for _,item in Shop.inSlot(slot) do if item.base and not item.hidden then picks[slot]=item.id;break end end end
	assert(Progression.create(who,picks) and Progression.chooseStarter(who,"Lion") and Progression.run(who,"earnRyo",{amount=5000}),"he has no life before today")
end
ui=UI.new(screens,send)
ui.lobbyPanel=H.load("Client/LobbyPanel").new(ui,{OnClientEvent=lobbyTells,FireServer=function(_,q) if q.op~="open" and q.op~="close" and q.op~="fighter" then table.insert(sent,q) end;if lobby then lobby:request(who,q) end end},UI.kit)
ui.cupScreen=H.load("Client/CupScreen").new(ui,send,UI.kit)
local made
made,hub=pcall(Hub.new,ui,{},send,{Enable=function() end,Disable=function() end})
assert(made,"the village's screen is not made: "..tostring(hub))
local function run(seconds) for _=1,math.ceil(seconds*10) do -- (ten images a second: each page lives by its clock)
	clock+=1/10
	for i=#later,1,-1 do if later[i][1]<=clock then local q=table.remove(later,i);q[2](table.unpack(q[3])) end end
	for _,fn in table.clone(frames) do local ok,err=pcall(fn,1/10);if not ok then table.insert(warned,"frame: "..tostring(err)) end end
	for _,fn in table.clone(bound) do local ok,err=pcall(fn,1/10);if not ok then table.insert(warned,"bound: "..tostring(err)) end end
end end
local last=false -- (the last listener first)
local function UISelected(o) while o and o:IsA("GuiObject") do if not o.Visible then return false end;o=o.Parent end;return o~=nil and o.ClassName=="ScreenGui" and o.Enabled end
local function takes(type_) if hand~=type_ then hand=type_;UIS.LastInputTypeChanged:Fire(type_) end end
local function press(code)
	takes(if string.find(code,"^Button") or string.find(code,"^DPad") then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard)
	local input={KeyCode=Enum.KeyCode[code],UserInputType=hand,Position=roblox.Vector3.zero}
	local first={};for name,q in taken do if table.find(q.keys,input.KeyCode) then table.insert(first,{name,q}) end end
	table.sort(first,function(x,y) return x[2].rank>y[2].rank end)
	local kept=false
	-- (a pad: what is chosen takes A, and the arrows go from one to another: nobody else has them)
	local on=guiService.SelectedObject
	if opts.pad and on and UISelected(on) and (code=="ButtonA" or string.find(code,"^DPad")) then
		if code=="ButtonA" then on.MouseButton1Click:Fire();on.Activated:Fire(input,1) else local to=S.beside(on,string.sub(code,5));if to then guiService.SelectedObject=to end end
		for _,fn in table.clone(keys) do fn(input,true) end
		return
	end
	for _,q in first do if q[2].fn(q[1],Enum.UserInputState.Begin,input)~=Enum.ContextActionResult.Pass then kept=true;break end end
	-- (Roblox does not say in which order: the first to have asked, or the last)
	local all=table.clone(keys);if last then local r={};for i=#all,1,-1 do table.insert(r,all[i]) end;all=r end
	for _,fn in all do fn(input,kept) end
	for _,q in first do if taken[q[1]] then q[2].fn(q[1],Enum.UserInputState.End,input) end end
end
hub.move.step=function() local c=player.Character;return if opts.new then c and c:FindFirstChild("HumanoidRootPart") else nil end -- (his walk is tests/Hub's: he stands where he is put)
if opts.pad then -- (as Client/Main does)
	UIS.GamepadEnabled=true
	H.load("Client/PadFocus").start()
	local Pads=H.load("Client/PadPages");Pads.screens(ui,ui.cupScreen);Pads.village(hub)
end
if opts.duel then
	-- he has just left another server for this one: his screen is new, and his profile comes after him, `meanwhile` over
	function S.arrives(meanwhile)
		server:remove(who);current={epoch=0,phase="Selection"}
		local was=Progression.states[who];Progression.states[who]="loading"
		server:selection(who);lobby:track(who);run(.5)
		if meanwhile then meanwhile() end
		Progression.states[who]=was;server:kitsLoaded(who);run(.5)
	end
elseif not opts.new then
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
	at("model",hub.model);at("bracket",ui.cupScreen.page);at("lobby",ui.lobbyPanel);at("tables",ui.leaderboard);at("eight",hub.eight)
	at("map",hub.map,hub.map.root.Visible);at("outfits",ui.outfitPanel);at("wardrobe",ui.wardrobe);at("menu",hub.ink.menu4,hub.ink.menu4~=nil and hub.ink.menu4.open)
	return table.concat(on," + ")
end
local function sends(n) local said={};for i=n+1,#sent do local a=tostring(sent[i].action or sent[i].op);if a~="Screen" then table.insert(said,a) end end;return table.concat(said,", ") end
local function village() return up()=="" and not hub.card.Visible and not hub.menuOpen and not hub.board and current.phase=="Selection" end
-- back to the street, by whatever closes: between two of the tests' own steps, not what is tested
local function home()
	last=false
	if current.phase~="Selection" then clock+=3;server:selection(who);run(.3) end
	hub:hideCard();if hub.model and hub.model:holds() then hub.model:hide(true);run(.1) end
	for _=1,8 do
		if village() then return end
		if ui.dressing and ui.dressing:shown() then ui.dressing:close();run(1.5) end;if ui.dojo and ui.dojo:shown() then ui.dojo:close() end
		hub:closePanels();if ui.cupScreen.page and ui.cupScreen.page:shown() then ui.cupScreen.page:hide() end;if ui.cupEntry then ui.cupEntry:hide() end;if hub.map.root.Visible then hub.map:closeBigMap() end;if ui.controlsShown and ui:controlsShown() then press("Tab") end
		hub:toggleMenu(false);hub:apply();run(.3)
	end
	assert(village(),"he cannot be brought back to the street from « "..up().." »")
end
-- his finger, or his mouse. What is at a place: the last drawn there that takes a press (a button, or what holds the hand:
-- Active); each page's own turn is not counted.
local BUTTON={TextButton=true,ImageButton=true}
local function under(x,y)
	local found=nil
	local function go(o)
		local kids={};for i,c in o:GetChildren() do if c:IsA("GuiObject") and c.Visible then table.insert(kids,{c,c.ZIndex,i}) end end
		table.sort(kids,function(a,b) if a[2]~=b[2] then return a[2]<b[2] end return a[3]<b[3] end)
		for _,k in kids do
			local c=k[1];local b=Gui.box(c);local inside=x>=b.x and x<=b.x+b.w and y>=b.y and y<=b.y+b.h
			if inside and (BUTTON[c.ClassName] or c.Active==true) then found=c end
			if inside or not c.ClipsDescendants then go(c) end
		end
	end
	local layers={};for i,g in screens:GetChildren() do if g.ClassName=="ScreenGui" and g.Enabled then table.insert(layers,{g,g.DisplayOrder,i}) end end
	table.sort(layers,function(a,b) if a[2]~=b[2] then return a[2]<b[2] end return a[3]<b[3] end)
	for _,l in layers do go(l[1]) end
	return found
end
local function shown(o) while o and o:IsA("GuiObject") do if not o.Visible then return false end;o=o.Parent end;return o~=nil and o.ClassName=="ScreenGui" and o.Enabled end
-- every button he can see, from the top
local function buttons()
	local out={}
	for _,g in screens:GetChildren() do if g.ClassName=="ScreenGui" and g.Enabled then for _,o in g:GetDescendants() do if BUTTON[o.ClassName] and shown(o) then
		local b=Gui.box(o);if b.w>1 and b.h>1 and b.x<wide and b.y<tall and b.x+b.w>0 and b.y+b.h>0 then table.insert(out,o) end end end end end
	table.sort(out,function(a,b) local p,q=Gui.box(a),Gui.box(b);if math.abs(p.y-q.y)>4 then return p.y<q.y end return p.x<q.x end)
	return out
end
-- a press where that button is: whoever is on top of it there has it, and is given back
local function tap(o)
	local b=Gui.box(o);local x,y=math.clamp(b.x+b.w/2,1,wide-1),math.clamp(b.y+b.h/2,1,tall-1)
	local target=under(x,y)
	local input={KeyCode=Enum.KeyCode.Unknown,UserInputType=if phone then Enum.UserInputType.Touch else Enum.UserInputType.MouseButton1,UserInputState=Enum.UserInputState.Begin,Position=roblox.Vector3.new(x,y,0)}
	takes(if phone then Enum.UserInputType.Touch else Enum.UserInputType.MouseMovement)
	for _,fn in table.clone(keys) do fn(input,target~=nil) end
	if target then target.InputBegan:Fire(input);if BUTTON[target.ClassName] then target.MouseButton1Down:Fire(x,y);target.InputEnded:Fire(input);target.MouseButton1Up:Fire(x,y);target.MouseButton1Click:Fire();target.Activated:Fire(input,1) else target.InputEnded:Fire(input) end end
	return target
end
-- the game goes on: the server's rules thirty times a second, the screen ten. both: the computer leads his fighter too (as
-- the work places do, Server/DevHooks); till: stops when it says so. Gives how long it was.
local AI=H.load("Server/AI")
local pilot
local seats={} -- (a duel between two players: both are led)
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
			local d=s and s.online and s.online.duel
			if both and d and d.phase=="Duel" and d.combat then for i,seat in d.seats do if seat.actor then
				if not seats[i] or seats[i].actor~=seat.actor then seats[i]=AI.new(d.combat,seat.actor,98+i) end
				local ok,err=pcall(seats[i].update,seats[i],d.combat.now);if not ok then table.insert(warned,"pilot "..i..": "..tostring(err)) end
				seat.actor.lastMove=env.os.clock()
			end end end
			local ok,err=pcall(server.update,server,1/30,env.workspace.GetServerTimeNow());if not ok then table.insert(warned,"server: "..tostring(err)) end
		end
		if lobby then local ok,err=pcall(lobby.update,lobby);if not ok then table.insert(warned,"lobby: "..tostring(err)) end end
		clock-=1/10;run(.1);t+=.1
	end
	return t
end
local function menu(name) press("N");run(.3);assert(up()=="menu","no menu: « "..up().." »");hub.ink.menu4:select(name,true);press("Return");run(.4) end
S.hub,S.ui,S.server,S.who,S.player,S.sent,S.warned,S.Progression,S.guiService,S.lighting=hub,ui,server,who,player,sent,warned,Progression,guiService,lighting
S.other,S.lobby=other,lobby
-- a brand new player: the foot of the gate, the three who wait there where the village has them, and where he stands
if opts.new then
	local HubMap=H.load("Shared/HubMap")
	local folder,masters=Gui.new("Folder"),Gui.new("Folder");folder.Name="NinjaDuelHub";masters.Name="Masters";masters.Parent=folder
	function S.at(id) return HubMap.Origin+HubMap.Welcome[id].at end
	for id in HubMap.Welcome do local m=body(id);m.Parent=masters;m:SetAttribute("NinjaMaster",id);for _,p in m:GetChildren() do if p.ClassName=="Part" then p.Position=S.at(id);p.CFrame=roblox.CFrame.new(S.at(id)) end end end
	H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then folder else nil end
	local root=player.Character:FindFirstChild("HumanoidRootPart");root.AssemblyLinearVelocity=roblox.Vector3.zero
	function S.stand(p) root.Position=p;root.CFrame=roblox.CFrame.new(p);run(1) end
	local Forest=H.load("Server/Forest")
	Forest.matches=server;Forest.state[who]={stage="create",at=0};who:SetAttribute("NinjaIntro","create")
end
-- the one the stick goes to from `o`: the nearest that way, inside the page that holds it (Roblox's own rule is not published: this
-- is close to it, the far ones aside)
function S.beside(o,way)
	local group=nil;local p=o.Parent;while p and p:IsA("GuiObject") do if p.SelectionGroup==true then group=p end;p=p.Parent end
	local from=Gui.box(o);local x,y=from.x+from.w/2,from.y+from.h/2
	local dx,dy=if way=="Left" then -1 elseif way=="Right" then 1 else 0,if way=="Up" then -1 elseif way=="Down" then 1 else 0
	local best,far=nil,math.huge
	for _,b in buttons() do if b~=o and b.Selectable and (group==nil or b:IsDescendantOf(group)) then
		local q=Gui.box(b);local ax,ay=q.x+q.w/2-x,q.y+q.h/2-y;local along=ax*dx+ay*dy;local aside=math.abs(ax*dy)+math.abs(ay*dx)
		if along>2 and aside<=along*2 then local d=along+aside*2;if d<far then best,far=b,d end end
	end end
	return best
end
-- What is read or pressed under a box of the screen (measured here, not by the page itself): its words, or nil. `skip`: the
-- screens left out; a button larger than half the screen both ways is a page's own ground.
function S.over(box,skip):string?
	local out=nil
	local function hit(x,y,w,h,what) if not out and w>1 and h>1 and x<box.x+box.w-.5 and box.x<x+w-.5 and y<box.y+box.h-.5 and box.y<y+h-.5 then out=string.format("« %s » (%d,%d %dx%d)",what,x,y,w,h) end end
	local function go(o)
		for _,c in o:GetChildren() do if c:IsA("GuiObject") and c.Visible then
			local b=Gui.box(c)
			if (c.ClassName=="TextLabel" or c.ClassName=="TextButton") and c.Text~="" and c.TextTransparency<.8 then
				local w,h=c.TextBounds.X,c.TextBounds.Y;local a,v=c.TextXAlignment.Name,c.TextYAlignment.Name
				hit(if a=="Left" then b.x elseif a=="Right" then b.x+b.w-w else b.x+(b.w-w)/2,if v=="Top" then b.y elseif v=="Bottom" then b.y+b.h-h else b.y+(b.h-h)/2,w,h,c.Text)
			end
			if BUTTON[c.ClassName] and not (b.w>wide*.5 and b.h>tall*.5) then hit(b.x,b.y,b.w,b.h,c.Name) end
			if not (c.ClipsDescendants and (b.x>=box.x+box.w or b.y>=box.y+box.h or b.x+b.w<=box.x or b.y+b.h<=box.y)) then go(c) end
		end end
	end
	for _,g in screens:GetChildren() do if g.ClassName=="ScreenGui" and g.Enabled and not skip[g.Name] then go(g) end end
	return out
end
-- (31/12, François : « je veux pas de mix entre l'ancien style de menu et le nouveau ») What is read on the screen in other letters
-- than the DESIGN's (Inter, Client/Ink): {["Page/Part « words »"]=the letters}.
-- `root`: something else than his screen (what is written in the street); and the frames of the screens before, which may show with
-- no word in them.
local BEFORE={treePanel="root",outfitPanel="root",wardrobe="root",leaderboard="root",duelBoard="root",shopPanel="root",settings="root",cupEntry="root",selection="",queue="",lobbyPanel="overlay"}
function S.old(root:any?):{[string]:string}
	local out={}
	if not root then
		for name,part in BEFORE do local p=ui[name];local o=if p and part~="" then p[part] else p;if o and o.Visible and shown(o) then out["the "..name.." of before"]="frame" end end
		for name,o in {card=hub.card,eight=hub.eight and hub.eight.root,racket=hub.racketPanel and hub.racketPanel.root,hud=hub.hud,goal=hub.goal,bar=hub.bar,shopBox=hub.shopBox} do if o and o.Visible and shown(o) then out["the village's "..name.." of before"]="frame" end end
	end
	local function go(o,path)
		for _,c in o:GetChildren() do if c:IsA("GuiObject") and c.Visible then
			local at=path.."/"..c.Name
			if (c.ClassName=="TextLabel" or c.ClassName=="TextButton" or c.ClassName=="TextBox") and c.Text~="" and c.TextTransparency<.9 then
				local face=c.FontFace;local family=if face then tostring(face.Family) else nil
				if not (family and string.find(family,"12187365364",1,true)) then out[(string.gsub(at,"%d+","#")).." « "..string.gsub(string.sub(c.Text,1,40),"%d+","#").." »"]=family or c.Font.Name end
			end
			go(c,at)
		end end
	end
	if root then go({GetChildren=function() return {root} end},"")
		for _,g in root:GetDescendants() do if (g.ClassName=="BillboardGui" or g.ClassName=="SurfaceGui") and g.Enabled~=false then go(g,g.Name) end end
		if root.ClassName=="BillboardGui" then go(root,root.Name) end
		return out
	end
	for _,g in screens:GetChildren() do if (g.ClassName=="ScreenGui" or g.ClassName=="BillboardGui") and g.Enabled then go(g,g.Name) end end
	return out
end
S.under,S.buttons,S.tap=under,buttons,tap
S.press,S.run,S.up,S.sends,S.village,S.home,S.menu,S.send,S.body,S.PPS,S.prompts,S.play=press,run,up,sends,village,home,menu,send,body,PPS,prompts,play
function S.now() return current end
function S.last(on) last=on end
function S.keys() takes(Enum.UserInputType.Keyboard) end
function S.pad() takes(Enum.UserInputType.Gamepad1) end
function S.finger() takes(Enum.UserInputType.Touch) end
function S.wait(t) clock+=t end
return S
end
