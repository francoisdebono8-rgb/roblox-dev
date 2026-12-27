-- (27/12) The village as he goes through it, with the DESIGN's screens on: the real screen of the village, its real menu and
-- pages, on stand-in objects (tools/ui/gui), his real keys. Each page is opened by what opens it in the game, never by hand;
-- each one goes when he leaves it, one at a time, and the village is his again. What only the visit (Client/DevTour) opens
-- could be cut from the game and nobody would know.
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
	if name=="TweenService" then return {Create=function(_,o,_,goal) return {Play=function() for k,v in goal do pcall(function() o[k]=v end) end end,Cancel=function() end,Completed=Gui.signal()} end} end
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
local who={UserId=1,Name="ForgeStudio",DisplayName="ForgeStudio",Parent=players,GetAttribute=function(_,k) return attributes[k] end,SetAttribute=function(_,k,v) attributes[k]=v end,Character=nil}
local current={epoch=0,phase="Selection"}
local hub,ui
local function hear(data)
	if data.epoch<(current.epoch or 0) then return end
	current=data
	if hub then hub:render(data) end
	if ui then ui:render(data);ui.lobbyPanel:render(data);ui.cupScreen:render(data) end
end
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
do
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
-- a life before today: his first duel done, a few rungs climbed
for _=1,6 do assert(Progression.run(who,"gainMastery",{fighter="Lion",amount=80})) end
server:selection(who)
do local n=0;for _,row in (current.kits.ladder and current.kits.ladder.rows) or {} do if row.id and not row.me and n<3 then n+=1;Progression.rivalDuel(who,row.id,true) end end end
hub.move.step=function() end -- (his walk is tests/Hub's: he stands there)
clock+=5;server:selection(who);run(12)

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
local function menu(name) press("N");run(.3);assert(up()=="menu","no menu: « "..up().." »");hub.ink.menu4:select(name,true);press("Return");run(.4) end
local Kit=H.load("Client/PageKit")
-- ------------------------------------------------------------------ the pages, as the game opens them
local function cupWords() for _,o in ui.duelBoard.root:GetDescendants() do if o.ClassName=="TextButton" and o.Text=="CHOOSE YOUR TECHNIQUES FIRST" then o.Activated:Fire();o.MouseButton1Click:Fire();return end end;error("nothing leads to the entry") end
local open={
	street=function() end,
	menu=function() press("N");run(.2);hub.ink.menu4:select("duels",true) end,
	path=function() menu("duels") end,
	ranked=function() menu("duels");press("Q");run(.2) end,
	eight=function() menu("duels");press("Q");run(.2);ui.duelBoard:goTo("rivals");run(.1) end,
	entry=function() menu("duels");press("Q");run(.2);ui.duelBoard:goTo("cup");run(.1);cupWords();run(.2) end,
	techniques=function() menu("techniques") end,
	map=function() menu("map") end,
	market=function() menu("shop") end,
	shop=function() hub:openShop();run(.2) end,
	settings=function() menu("settings") end,
	controls=function() menu("settings");press("X");run(.2) end,
	card=function() hub:showCard("Leaf");run(.1) end,
}
local NAME={street="",ranked="duels",eight="old duels",card=""}
local function is(p) return NAME[p] or p end

test("the six words of his menu open their pages; B, N or Escape goes back to it, on the word he had",function()
	for word,page in {duels="path",techniques="techniques",map="map",shop="market",settings="settings"} do
		for _,k in {"B","N","Escape","ButtonB"} do
			if word=="techniques" and k=="N" then continue end -- (there, his arts: the DESIGN's own key)
			menu(word);assert(up()==page,word.." opens « "..up().." »")
			press(k);run(.2);assert(up()=="menu" and hub.ink.menu4.selected==word,k.." on « "..page.." » leads to « "..up().." »")
			home()
		end
	end
	-- the dressing room is cut behind the menu: it stays and answers meanwhile (tests/Dressing has the rest)
	menu("dressing");assert(up()=="menu" or up()=="dressing",up());home()
	assert(#warned==0,warned[1])
end)
-- What a key does on a page: the page it leads to, « ! » and what it asks of the game; not said: nothing at all.
local DOES={
	street={B="path",N="menu",M="map",Tab="controls",DPadUp="path",DPadDown="menu"},
	menu={B="",N="",M="map",Return="path",Tab="controls",ButtonB=""},
	path={Q="duels",ButtonY="duels",B="menu",N="menu",Escape="menu",ButtonB="menu",Return="! Rival",Tab="path + controls"},
	ranked={Q="! Queue",ButtonY="! Queue",B="path",N="path",Escape="path",ButtonB="path",Return="! Rival",Tab="duels + controls"},
	eight={B="path",N="path",ButtonB="path",Tab="old duels + controls"},
	entry={B="menu",N="menu",Escape="menu",ButtonB="menu",Return="! CupStart",Tab="controls + entry"},
	techniques={B="menu",Escape="menu",ButtonB="menu",Return="techniques ! LearnNode",Tab="techniques + controls"},
	map={B="menu",N="menu",M="menu",Escape="menu",ButtonB="menu",Tab="controls + map"},
	market={B="menu",N="menu",Escape="menu",ButtonB="menu",Tab="market + controls"},
	shop={B="",N="",Escape="",ButtonB="",Return="! Tutorial",Tab="shop + controls"},
	settings={B="menu",N="menu",Escape="menu",ButtonB="menu",X="controls",ButtonX="controls",Tab="settings + controls"},
	controls={B="settings",N="settings",Escape="settings",ButtonB="settings",Tab="menu"},
	card={Tab="controls"},
}
local function after(page,k,order)
	hand=if string.find(k,"^Button") or string.find(k,"^DPad") then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard
	last=order
	open[page]();assert(up()==is(page),"« "..page.." » is « "..up().." »")
	local n=#sent
	press(k);run(.1)
	local asks=sends(n)
	local got=(if current.phase~="Selection" then "" else up())..(if asks~="" then (if current.phase~="Selection" then "" else " ").."! "..asks else "")
	hand=Enum.UserInputType.Keyboard
	return got
end
test("one press, one page: whoever hears it first, a key does one thing, and what the DESIGN wrote",function()
	local wrong={}
	for page,does in DOES do
		for _,k in {"Q","B","N","M","X","Return","Escape","Tab","ButtonB","ButtonX","ButtonY","DPadUp","DPadDown"} do
			local want=does[k] or is(page)
			-- (the other way round: what does something, and the two that go on)
			for _,order in if does[k] or k=="Q" or k=="Return" then {false,true} else {false} do
				local got=after(page,k,order)
				if got~=want then table.insert(wrong,string.format("%s, %s (%s first): « %s », not « %s »",page,k,if order then "the last" else "the first",got,want)) end
				if page=="card" and k=="B" and hub.card.Visible then table.insert(wrong,"B leaves the card") end
				home()
			end
		end
	end
	assert(#wrong==0,"\n  "..table.concat(wrong,"\n  "));assert(#warned==0,warned[1])
end)
test("the controls over a page: the keys are theirs, the page under them hears nothing and is found again",function()
	for _,page in {"path","ranked","eight","techniques","map","market","shop","settings"} do
		for _,k in {"Q","Return","X","B","Tab","ButtonB","ButtonY"} do
			last=k=="Q" or k=="B"
			open[page]();press("Tab");run(.1);assert(string.find(up(),"controls",1,true),page)
			local n=#sent;press(k);run(.1)
			local goes=k=="B" or k=="N" or k=="Escape" or k=="Tab" or k=="ButtonB"
			assert(sends(n)=="" and current.phase=="Selection",page..", under the controls, hears "..k..": "..sends(n))
			assert(if goes then up()==is(page) else string.find(up(),"controls",1,true)~=nil and string.find(up(),is(page),1,true)~=nil,page..", "..k..": « "..up().." »")
			hand=Enum.UserInputType.Keyboard;home()
		end
	end
	assert(#warned==0,warned[1])
end)
test("what he asks on a page the game grants, and the page says it",function()
	local tree=current.kits.trees.Lion;menu("techniques");press("Return");run(.3);assert(current.kits.trees.Lion.free<tree.free and ui.dojo.wall.free==current.kits.trees.Lion.free,"nothing learned");home()
	-- the market: the question, then the thing; his purse goes down
	local ryo=current.kits.ryo;menu("shop");local m=ui.shopPanel.market;local tries=0
	while current.kits.ryo==ryo and tries<12 do tries+=1;press("Right");run(.3);press("Return");run(.4);if m.part.scene=="ask" then press("Return");run(.4) end end
	assert(current.kits.ryo<ryo and m.part.scene=="done" and m.part.item and current.kits.style.owned[m.part.item.id],"nothing bought in twelve posters: "..tostring(m.part.scene));home()
	assert(#warned==0,warned[1])
end)
test("he looks for a player from his menu: he is in the street while he waits, and the menu opens when he asks",function()
	open.ranked();press("Q");run(.2);assert(current.phase=="Queue" and up()=="" and not hub.menuOpen,"« "..up().." » while he waits")
	press("N");run(.2);assert(up()=="menu" and current.phase=="Queue");press("N");run(.2);assert(up()=="");clock+=3;send("Cancel");run(.2);assert(village(),current.phase.." « "..up().." »")
	assert(#warned==0,warned[1])
end)
test("a duel that begins closes whatever is open; back in the street, nothing comes by itself",function()
	for _,page in {"menu","path","ranked","eight","entry","techniques","map","market","shop","settings","controls","card"} do
		open[page]();server:start(who,"Lion","Leaf",true);run(.2)
		assert(current.phase=="Duel","no duel from « "..page.." »")
		assert(up()=="" and not hub.card.Visible and not hub.menuOpen and Kit.top()==nil,"« "..page.." » stays over the duel: « "..up().." »")
		clock+=3;server:selection(who);run(.3);assert(village(),"after « "..page.." », in the street: « "..up().." »")
	end
	assert(#warned==0,warned[1])
end)
assert(passed==6)
print("NinjaDuel the village, its pages and his keys: "..passed.." PASS (the real client and the real server, headless)")
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
