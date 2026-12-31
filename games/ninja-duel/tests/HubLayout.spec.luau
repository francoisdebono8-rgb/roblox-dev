-- Konoha's HUD at every window size (14/11, the new player's walk; Client/
-- HubLayout). Headless: the place box, the goal and the shop box under
-- Roblox's top bar and apart from each other; the master's card inside the
-- window and clear of them; with touch, a RUN button beside Roblox's jump
-- button and the card clear of both; text kept at a readable scale.
local H=require("./Harness")
-- (31/12) the screens before the DESIGN's: they stay in the code, behind the switch, until the beta is out; the new ones have their own suites
H.load("Shared/Config").UI4=false
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local L=H.load("Client/HubLayout")

local SIZES={
	{1920,1080,false},{2560,1440,false},{1600,900,false},{1366,768,false},{1280,720,false},{1024,600,false},
	{1024,768,true},{844,390,true},{932,430,true},{667,375,true},{390,844,true},{360,640,true},
}
local INSETS={36,58}
local function v(x,y) return {X=x,Y=y} end
local function fmt(r) return string.format("%.0f..%.0f x %.0f..%.0f",r.x,r.x+r.w,r.y,r.y+r.h) end
local function inside(r,X,Y,what,size)
	assert(r.x>=0 and r.y>=0 and r.x+r.w<=X+.5 and r.y+r.h<=Y+.5,string.format("%s off a %dx%d window: %s",what,X,Y,fmt(r)))
end
local function apart(a,b,what,size)
	assert(not L.overlap(a,b),string.format("%s overlap at %dx%d: %s / %s",what,size[1],size[2],fmt(a),fmt(b)))
end

test("the top row: under Roblox's bar, inside the window, nothing over anything",function()
	for _,size in SIZES do for _,inset in INSETS do
		local X,Y=size[1],size[2]
		local o=L.compute(v(X,Y),inset,size[3])
		for _,name in {"hud","shop","goal"} do
			inside(o[name],X,Y,name,size)
			assert(o[name].y>=inset,string.format("%s under Roblox's top bar at %dx%d (inset %d): y %.0f",name,X,Y,inset,o[name].y))
		end
		apart(o.hud,o.shop,"place box and shop",size)
		apart(o.hud,o.goal,"place box and goal",size)
		apart(o.shop,o.goal,"shop and goal",size)
	end end
end)

test("the goal under the place box, out of the view's middle; the minimap clear of the thumbstick",function()
	for _,size in SIZES do
		local o=L.compute(v(size[1],size[2]),58,size[3])
		assert(o.goal.x==o.hud.x and o.goal.y>o.hud.y,"the goal under the place box at "..size[1])
		if o.map then
			inside(o.map,size[1],size[2],"minimap",size)
			apart(o.map,o.goal,"minimap and goal",size)
			apart(o.map,o.shop,"minimap and shop",size)
			apart(o.map,o.hud,"minimap and place",size)
			if o.run then apart(o.map,o.run,"minimap and RUN",size) end
		else assert(size[3],"a laptop always has its minimap: "..size[1]) end
	end
end)

test("the master's card: inside the window, under the top row, clear of the keys",function()
	for _,size in SIZES do for _,inset in INSETS do
		local X,Y=size[1],size[2]
		local o=L.compute(v(X,Y),inset,size[3])
		inside(o.card,X,Y,"card",size)
		assert(o.card.y>=inset,"the card under Roblox's top bar at "..X)
		-- (with touch the place box and the shop step aside while he talks)
		if not o.card.overTop then
			apart(o.card,o.hud,"card and place box",size)
			apart(o.card,o.shop,"card and shop",size)
		else assert(size[3],"the card covers the top row without touch at "..X) end
		if o.keys then inside(o.keys,X,Y,"key line",size);apart(o.card,o.keys,"card and key line",size) end
		assert(o.card.scale>=.6,string.format("the card is unreadable at %dx%d: scale %.2f",X,Y,o.card.scale))
	end end
end)

test("touch: RUN beside the jump button, the card clear of both, no key line",function()
	for _,size in SIZES do if size[3] then for _,inset in INSETS do
		local X,Y=size[1],size[2]
		local o=L.compute(v(X,Y),inset,true)
		assert(o.run and o.jump and not o.keys,"touch controls missing at "..X)
		inside(o.run,X,Y,"RUN",size)
		apart(o.run,o.jump,"RUN and jump",size)
		assert(math.abs(o.run.y-o.jump.y)<1 and o.run.w==o.jump.w,"RUN not beside the jump button at "..X)
		apart(o.card,o.jump,"card and jump button",size)
		apart(o.card,o.run,"card and RUN",size)
		for _,name in {"hud","shop","goal"} do apart(o[name],o.run,name.." and RUN",size) end
		assert(o.scale>=.7,"touch text below a readable scale at "..X)
	end end end
	-- Roblox's own jump button, as PlayerModule places it
	local small=L.jump(v(844,390));assert(small.w==70 and small.x==749 and small.y==300,"small jump "..fmt(small))
	local big=L.jump(v(1024,768));assert(big.w==120 and big.x==1024-170 and big.y==768-210,"big jump "..fmt(big))
end)

test("narrow: the goal's places one a line",function()
	local o=L.compute(v(390,844),58,true)
	assert(o.goal.stack,"a portrait phone keeps the places on one line")
	assert(o.shop.y>o.hud.y,"the shop box stays beside the place box on a portrait phone")
end)

-- The Konoha client itself (Client/HubClient) over the real UI: the layout
-- applied, the goal of a new player then of his first duel, the phone's RUN
-- button and the card over the top row, the pad's focus and B.
test("Konoha's HUD: placed by the layout, the goal follows the player, touch and pad",function()
	local roblox=H.roblox
	H.envBase.UDim2=roblox.UDim2;H.envBase.UDim=roblox.UDim;H.envBase.Vector2=roblox.Vector2
	H.workspace.GetAttribute=function() return nil end
	local Enum=roblox.Enum
	local last=Enum.UserInputType.Keyboard
	local began={}
	local selected={value=nil}
	local baseGet=H.envBase.game.GetService
	local gui={GetGuiInset=function() return roblox.Vector2.new(0,58),roblox.Vector2.zero end}
	setmetatable(gui,{__index=function(_,k) if k=="SelectedObject" then return selected.value end end,
		__newindex=function(_,k,v) if k=="SelectedObject" then selected.value=v else rawset(gui,k,v) end end})
	H.envBase.game.GetService=function(g,name)
		if name=="ProximityPromptService" then return {PromptTriggered={Connect=function() end}} end
		if name=="GuiService" then return gui end
		if name=="UserInputService" then
			local u=baseGet(g,name)
			u.JumpRequest={Connect=function() end}
			u.InputBegan={Connect=function(_,fn) table.insert(began,fn) end}
			u.GetLastInputType=function() return last end
			u.TouchEnabled=false;u.KeyboardEnabled=true;u.GamepadEnabled=true
			u.IsKeyDown=function() return false end
			return u
		end
		return baseGet(g,name)
	end
	local deferred={}
	local savedTask=H.envBase.task
	H.envBase.task={spawn=function() end,delay=function() end,wait=function() return 0 end,defer=function(fn) table.insert(deferred,fn) end}
	local camera={ViewportSize=roblox.Vector2.new(1280,720),GetPropertyChangedSignal=function() return {Connect=function() end} end}
	H.workspace.CurrentCamera=camera
	local baseNew=H.envBase.Instance.new
	local savedInstance=H.envBase.Instance
	H.envBase.Instance={new=function(class)
		local x=baseNew(class)
		x.Activated={Connect=function(_,fn) x.click=fn end}
		function x:IsDescendantOf(root)
			local node=rawget(self,"Parent")
			while type(node)=="table" do if node==root then return true end node=rawget(node,"Parent") end
			return false
		end
		return x
	end}
	local ok,err=pcall(function()
		local Config=H.load("Shared/Config")
		local hubWas=Config.Hub;Config.Hub={Enabled=true}
		local UI=H.load("Client/UI")
		local sent={}
		local ui=UI.new(H.envBase.Instance.new("PlayerGui"),function(action,payload) table.insert(sent,{action,payload}) end)
		local Hub=H.load("Client/HubClient")
		-- (24/12, DEC-070) the tournament's row of the menu
		assert(string.find(Hub.cupLine({story={next={kind="final"}}}),"waiting for you",1,true),"the host waits")
		assert(string.find(Hub.cupLine({story={next={kind="free"}}}),"Sunday",1,true),"won: when the next one comes")
		assert(string.find(Hub.cupLine({story={next={kind="cup"}},exam={open=true}}),"Sunday",1,true) and string.find(Hub.cupLine(nil),"Three duels",1,true),"to win")
		-- (its own drawings are not this test's: a stand-in that hears where he is)
		local Say={notice=function() end};Say.stage=function(where) Say.where=where end;H.cached["Client/Say"]=Say
		local hub=Hub.new(ui,{},function(action,payload) table.insert(sent,{action,payload}) end,{Enable=function() end,Disable=function() end})
		-- (27/11, the OUTILLEUR's human robot) in the way in, the keys' banner
		-- has no shop nor duels; one menu at a time; the controls' sheet frees
		-- the cursor and does not open under the creation card
		assert(not string.find(Hub.keysText("keys",true),"DUELS",1,true) and not string.find(Hub.keysText("pad",true),"SHOP",1,true),"the way in shows the village's menus")
		assert(string.find(Hub.keysText("keys",false),"B DUELS",1,true) and string.find(Hub.keysText("pad",false),"↑ DUELS",1,true),"the village lost its keys")
		-- (24/12) a pad's button says and does one thing: the duel's
		assert(string.find(Hub.keysText("pad",false),"R1 JUTSU",1,true) and not string.find(Hub.keysText("pad",false),"SHOP",1,true),"R1 or △ has two meanings")
		hub:closePanels()
		assert(ui:overDuel()==false and ui:controlsAllowed()==true,"nothing open: the cursor held, the controls allowed")
		-- (27/11, the human robot: back out through the gate after the way in)
		-- the great gate's opening is closed behind him: across the forest's
		-- width, between the village's edge and the forest, taller than a leap
		local HubMap=H.load("Shared/HubMap")
		local at,size=Hub.gateWall(HubMap)
		assert(math.abs(size.X-(HubMap.Forest.x1-HubMap.Forest.x0))<.01 and size.Y>=60,"the wall does not close the gate: "..tostring(size))
		assert(at.Z>HubMap.MaxZ and at.Z<HubMap.Forest.z0,"the wall is not between the village and the forest: z="..at.Z)
		assert(HubMap.inside(H.envBase.Vector3.new(0,0,at.Z-size.Z/2-1)) and HubMap.inForest(H.envBase.Vector3.new(0,0,at.Z+size.Z/2+1)),"the wall leaves a gap at the gate")
		local Matches=H.load("Server/Matches")
		local walker={GetAttribute=function(_,k) if k=="NinjaIntro" then return "forest" end return nil end}
		local inside={GetAttribute=function() return nil end}
		assert(Matches.inIntro(walker) and not Matches.inIntro(inside),"the way in")
		for _,a in {"ChooseStarter","Start","Tutorial","First","SelectKit"} do assert(Matches.INTRO_REFUSED[a],"the way in lets "..a.." through") end
		local new={state="ready",owned={},mastery={},masters={},needStarter=true,trees={},ryo=0,style={owned={},equipped={}}}
		hub:render({phase="Selection",kits=new})
		-- (passe commune 4) the walk: the thin bar only, the new goal's flash
		-- under it; N brings back the boxes, N again clears them
		assert(hub.bar.Visible and not hub.hud.Visible and not hub.shopBox.Visible,"the walk shows more than the thin bar")
		assert(hub.goal.Visible and hub.goal.Position.Y.Offset<hub.bar.Position.Y.Offset+80,"the new goal's flash under the bar")
		assert(string.find(hub.barText.Text,"NEXT: CHOOSE YOUR INSPIRATION",1,true),"the bar's target: "..hub.barText.Text)
		hub.goalUntil=0;hub:showHud()
		assert(not hub.goal.Visible,"the goal's flash stays")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.N},false) end
		assert(hub.menuOpen and hub.hud.Visible and hub.shopBox.Visible and not hub.bar.Visible,"N opens the menu")
		-- (26/12) what the village tells him knows where he is (Client/Say): a page, his walk, a duel
		assert(Say.where=="page","the menu is open: "..Say.where)
		for _,fn in began do fn({KeyCode=Enum.KeyCode.N},false) end
		assert(not hub.menuOpen and not hub.hud.Visible and hub.bar.Visible,"N closes the menu");assert(Say.where=="village")
		hub.active=false;hub:apply();assert(Say.where=="duel","a duel: "..Say.where);hub.active=true;hub:apply();assert(Say.where=="village" and Say.loud==false)
		hub.gainLoud=true;hub:showHud();assert(Say.loud==true);hub.gainLoud=nil;hub:showHud()
		hub.menuButton.click()
		assert(hub.menuOpen,"the MENU button opens the menu")
		-- a laptop: the place box under Roblox's bar, the goal under the top row
		assert(hub.hud.Visible and hub.hud.Position.Y.Offset==66 and hub.hud.Position.X.Offset==16,"the place box: "..tostring(hub.hud.Position))
		assert(hub.goal.Visible and hub.goalHead.Text=="CHOOSE YOUR INSPIRATION","a new player's goal: "..hub.goalHead.Text)
		assert(hub.goalSub.Text~="" and hub.goal.Position.X.Offset<40,"the goal's places, under the place box: "..hub.goalSub.Text)
		assert(not hub.runButton.Visible and hub.keys.Visible,"keys: no RUN button, the key line")
		-- (14/11) the training dummy: no kit yet, Lee's (his ground)
		hub:train()
		assert(#sent==1 and sent[1][1]=="Tutorial" and sent[1][2].player=="Leaf","a new player trains with Lee's kit")
		-- his first kit taken: the goal points at the first duel
		local mine={state="ready",owned={Leaf=true},mastery={Leaf=0},starter="Leaf",selected="Leaf",masters={},trees={Leaf={points=0,free=0}},ryo=0,style={owned={},equipped={}}}
		hub:render({phase="Selection",kits=mine})
		-- (27/12) a duel is agreed on while he reads a page: none stays over it, and none opens another
		local kept,closed={},{}
		for _,name in {"settings","leaderboard","shopPanel","treePanel","duelBoard","outfitPanel","cupEntry","wardrobe","dojo","dressing"} do
			kept[name]={rawget(ui,name)};local p={on=true,onHide=if name=="dojo" or name=="dressing" then function() closed.opens=true end else nil}
			function p:shown() return self.on end
			function p:hide() closed[name]=(closed[name] or 0)+1;self.on=false;if self.onHide then self.onHide() end end
			ui[name]=p
		end
		local eight=hub.eight;hub.eight={on=true,shown=function(s) return s.on end,hide=function(s) s.on=false end}
		hub:render({phase="Pick",online={}})
		for name in kept do assert(closed[name]==1 and not ui[name].on,name.." stays over the duel, or is closed twice: "..tostring(closed[name])) end
		assert(not hub.eight.on and not closed.opens and not hub.active and not hub.menuOpen,"a page opens another over the duel")
		for name,q in kept do ui[name]=q[1] end;hub.eight=eight
		hub:render({phase="Selection",kits=mine});assert(hub.active);hub.menuButton.click();assert(hub.menuOpen)
		-- (18/12, seen in Studio) his inspiration's card says INSPIRATION after
		-- the choice as before it, never MASTER (DEC-041)
		hub.kits=mine;hub.cardId="Leaf";hub:fillCard()
		assert(string.find(hub.cardName.Text,"INSPIRATION",1,true) and not string.find(hub.cardName.Text,"MASTER",1,true),"the card's tag: "..hub.cardName.Text)
		assert(hub.goalHead.Text=="YOUR FIRST DUEL" and string.find(hub.goalSub.Text,"THE HARD WORKER",1,true),"after the first kit: "..hub.goalHead.Text)
		mine.selected="Lion";mine.owned.Lion=true
		hub:train()
		assert(sent[2][2].player=="Lion" and sent[2][2].bot~=nil,"he trains with his own kit: "..tostring(sent[2][2].player))
		mine.selected="Leaf";mine.owned.Lion=nil
		-- talking to a master: the goal steps aside, the card is on screen
		hub:showCard("Leaf")
		assert(hub.card.Visible and not hub.goal.Visible,"the card and the goal")
		assert(hub.primary.Text=="YOUR FIRST DUEL","the card's first duel")
		-- (DESIGN 24/11) the test's screens: "Card" while he talks, "" after
		local n=#sent
		assert(hub:trackScreen()=="Card" and sent[n+1][1]=="Screen" and sent[n+1][2].name=="Card","the screen sent")
		assert(hub:trackScreen()=="Card" and #sent==n+1,"sent once")
		hub:hideCard()
		assert(hub:trackScreen()=="" and sent[n+2][2].name=="","back in the game")
		assert(hub.goal.Visible,"the goal is back")
		-- a phone: RUN beside the jump button, no key line; the card takes the top row
		last=Enum.UserInputType.Touch
		camera.ViewportSize=roblox.Vector2.new(844,390)
		hub:layout();hub:refreshHud()
		assert(hub.runButton.Visible and not hub.keys.Visible,"touch: the RUN button")
		assert(hub.runButton.Position.X.Offset==665 and hub.runButton.Position.Y.Offset==300,"RUN beside the jump button: "..tostring(hub.runButton.Position))
		hub.runButton.click()
		assert(hub.move.runLatch,"RUN latches the run (Client/HubMove)")
		hub:showCard("Leaf")
		assert(hub.card.Visible and not hub.hud.Visible and not hub.shopBox.Visible,"a phone's card takes the top row")
		assert(hub.cardScale.Scale>=.75,"the phone's card scale: "..hub.cardScale.Scale)
		hub:hideCard()
		assert(hub.hud.Visible and hub.shopBox.Visible,"the top row is back")
		-- a pad: the card's first button takes the focus, B closes; (24/12) Y is the
		-- heavy blow, it no longer opens the shop on top of it
		last=Enum.UserInputType.Gamepad1
		camera.ViewportSize=roblox.Vector2.new(1920,1080)
		hub:layout()
		hub:showCard("Leaf")
		for _,fn in deferred do fn() end
		assert(selected.value==hub.primary,"the pad's focus on TAKE / FIRST DUEL")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.ButtonB}) end
		assert(not hub.card.Visible and selected.value==nil,"B closes the card and gives the focus back")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.ButtonY}) end
		assert(not ui.shopPanel:shown(),"Y strikes and opens the shop")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.ButtonL3}) end
		assert(hub.move.runLatch==false,"L3 toggles the latch (it was on)")
		assert(string.find(hub.keys.Text,"↑ DUELS",1,true) and string.find(hub.keys.Text,"↓ MENU",1,true),"the pad's key line: "..hub.keys.Text)
		-- (14/11) the board of duels from anywhere: the pad's up, the keyboard's B (not
		-- while typing), the DUELS button; never over a master's card
		for _,fn in began do fn({KeyCode=Enum.KeyCode.ButtonR1}) end
		assert(not hub.board,"R1, the jutsu's, opens the board of duels")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.DPadUp}) end
		assert(hub.board,"up opens the board of duels")
		hub:closeBoard()
		for _,fn in began do fn({KeyCode=Enum.KeyCode.B},true) end
		assert(not hub.board,"B typed in the chat opened the board")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.B},false) end
		assert(hub.board,"B opens the board of duels")
		hub:closeBoard()
		hub:showCard("Leaf")
		for _,fn in began do fn({KeyCode=Enum.KeyCode.DPadUp}) end
		assert(not hub.board,"up opened the board over the card")
		hub:hideCard()
		hub.duelsButton.click()
		assert(hub.board and not hub.shopBox.Visible,"the DUELS button opens the board")
		hub:closeBoard()
		assert(hub.shopBox.Visible and hub.duelsButton.Text=="DUELS","the top right is back")
		Config.Hub=hubWas
	end)
	H.envBase.game.GetService=baseGet
	H.envBase.task=savedTask
	H.envBase.Instance=savedInstance
	H.workspace.CurrentCamera={ViewportSize=roblox.Vector2.new(1600,900),GetPropertyChangedSignal=function() return {Connect=function() end} end}
	assert(ok,err)
end)

-- (19/11, vague 2 DEV 1) The screen (HubClient, DESIGN) and the walk
-- (HubMove, DEV) in their own files: the screen never drives the body.
-- (27/11, the OUTILLEUR's human robot) the masters to come, on the result
-- screen, by their titles: no prodigy's real name on screen
test("the result screen names the masters to come by their titles",function()
	local fs=require("@lune/fs")
	local ui=fs.readFile("src/Client/UI.luau")
	assert(string.find(ui,"then KitTexts.name(master) else master)",1,true) and not string.find(ui,"m.Name else master",1,true),"the masters to come are not named by KitTexts")
	local KitTexts=H.load("Shared/KitTexts")
	local Fighters=H.load("Shared/Fighters")
	for id,line in KitTexts.Lines do assert(KitTexts.name(id)==line.title and line.title~=Fighters[id].Name,id.."'s title is his name") end
end)

test("the village's screen and the walk are two files: HubClient draws, HubMove moves",function()
	local fs=require("@lune/fs")
	local screen=fs.readFile("src/Client/HubClient.luau")
	-- (the inspirations' moods still pose their own models: model:PivotTo)
	for _,word in {"WalkSpeed","JumpPower","AssemblyLinearVelocity","character:PivotTo"} do
		assert(not string.find(screen,word,1,true),"HubClient still moves the body ("..word..")")
	end
	local walk=fs.readFile("src/Client/HubMove.luau")
	for _,word in {"WalkSpeed","JumpPower","AssemblyLinearVelocity","character:PivotTo"} do
		assert(string.find(walk,word,1,true),"HubMove does not do "..word)
	end
	assert(not string.find(walk,"Instance.new",1,true),"HubMove draws something")
end)

test("the walk's screen (passe commune 4): a thin bar, a small minimap, the goal's flash, nothing in the middle",function()
	for _,size in SIZES do for _,inset in INSETS do
		local X,Y=size[1],size[2]
		local o=L.compute(v(X,Y),inset,size[3])
		inside(o.bar,X,Y,"bar",size);inside(o.flash,X,Y,"goal's flash",size)
		assert(o.bar.y>=inset,"the bar under Roblox's top bar at "..X)
		assert(o.bar.h<=L.BAR.h+.5,"the bar is not thin at "..X)
		apart(o.bar,o.flash,"bar and goal's flash",size)
		if o.mapSmall then
			inside(o.mapSmall,X,Y,"small minimap",size)
			apart(o.mapSmall,o.bar,"small minimap and bar",size)
			apart(o.mapSmall,o.flash,"small minimap and goal's flash",size)
			if o.run then apart(o.mapSmall,o.run,"small minimap and RUN",size) end
			assert(o.mapSmall.w<(L.MAP-30)*o.scale,"the minimap is not smaller at "..X)
		end
		-- the view's middle third is the village's: no bar, no map, no flash in it
		local mid={x=X/3+4,y=Y/3+4,w=X/3-8,h=Y/3-8}
		for name,r in {bar=o.bar,flash=o.flash,map=o.mapSmall} do
			if r then apart(r,mid,name.." and the view's middle",size) end
		end
	end end
end)

test("the bar's line and the clean screen (passe commune 4)",function()
	local Hub=H.load("Client/HubClient")
	local line=Hub.barText(240,"Find Rock Lee","keys")
	assert(string.find(line,"240",1,true) and string.find(line,"NEXT: FIND ROCK LEE",1,true),line)
	assert(string.find(line,"H HIDE",1,true),"the keys' bar says how to clear the screen")
	assert(not string.find(Hub.barText(0,"","touch"),"NEXT",1,true),"no target, no NEXT")
	-- (23/12) the line under the goal: what fits, never nothing
	assert(Hub.goalLine({sub="THE PROCTOR  •  THE EXAM HALL",items={"THE PROCTOR  •  THE EXAM HALL"}})=="THE PROCTOR  •  THE EXAM HALL","a short one whole")
	local long="TALK TO THE YELLOW FLASH  •  UNDER THE GREAT STONE FACES"
	assert(Hub.goalLine({sub=long,items={long}})=="TALK TO THE YELLOW FLASH","a long one: with whom")
	local thief="THE THIEF HIDES  •  THE MARKET STREETS"
	assert(Hub.goalLine({sub=thief.."      THEN  •  WIN THE EXAM",items={thief,"THEN  •  WIN THE EXAM"}})==thief,"two items: the first, whole")
	assert(Hub.goalLine(nil)==nil and Hub.goalLine({sub="",items={}})==nil,"no goal, no line")
	local UI=H.load("Client/UI")
	local kids={{ClassName="ScreenGui",Name="NinjaDuelUI",Enabled=true},{ClassName="BillboardGui",Name="NinjaHubMarker",Enabled=true},
		{ClassName="ScreenGui",Name="ClipAssistPanel",Enabled=true,GetAttribute=function(_,k) return k=="CleanKeep" end},{ClassName="ScreenGui",Name="Off",Enabled=false},{ClassName="Folder",Name="X"}}
	local hidden=UI.cleanTargets(kids)
	assert(#hidden==2 and hidden[1].Name=="NinjaDuelUI" and hidden[2].Name=="NinjaHubMarker","the clean screen hides the game's screens, not F4's: "..#hidden)
	-- the duel: the coach and the seals at the bottom, never at the bodies' height
	local src=require("@lune/fs").readFile("src/Client/UI.luau")
	assert(not string.find(src,"UDim2.new(.5,0,.66,0)",1,true),"the coach still sits on the fighters")
	assert(UI.COACH_BOTTOM and UI.COACH_BOTTOM<=200,"the coach's caption sits at the bottom")
end)

test("the paper is an aged one and the boxes have a shadow (François 27/11)",function()
	local UI=H.load("Client/UI")
	local M=UI.kit.MANGA
	for _,k in {"paper","back","cream"} do
		local c=M[k]
		local lum=.2126*c.R+.7152*c.G+.0722*c.B
		assert(lum<.9,k.." is still a screen white: "..string.format("%.2f",lum))
	end
	assert(type(UI.kit.shadow)=="function","no shadow in the kit")
	local src=require("@lune/fs").readFile("src/Client/HubClient.luau")..require("@lune/fs").readFile("src/Client/TreePanel.luau")
	assert(select(2,string.gsub(src,"shadow%(",""))>=4,"the boxes have no shadow")
end)

-- (18/12, JOUEUR-001, seen in Studio) the rooftop race's board is a sign in the
-- street, sized in studs: from the gate's scene (118 studs) it is gone, near
-- the post it reads; never a 300 x 250 px card at any distance
test("the rooftop race's board: in studs, seen near its post, not from the gate",function()
	local Instance=require("@lune/roblox").Instance
	local V=H.load("Client/SoloView")
	local UI=H.load("Client/UI")
	local hub=Instance.new("Folder");hub.Name="NinjaDuelHub"
	local race=Instance.new("Model");race.Name="RooftopRace";race.Parent=hub
	local anchor=Instance.new("Part");anchor.Name="Anchor";anchor.Parent=race
	local ws=H.workspace
	local before=ws.FindFirstChild
	ws.FindFirstChild=function(_,name) if name=="NinjaDuelHub" then return hub end return nil end
	local self=setmetatable({kit=UI.kit,M=UI.kit.MANGA,bubbles={}},{__index=V})
	local ok,err=pcall(V.extras,self,3)
	ws.FindFirstChild=before
	assert(ok,tostring(err))
	local bill=self.board
	assert(bill and bill.Name=="SoloBoard" and bill.Parent==anchor,"no board over the post")
	assert(bill.Size.X.Offset==0 and bill.Size.Y.Offset==0 and bill.Size.X.Scale>=8 and bill.Size.X.Scale<=16,"the board in pixels: "..tostring(bill.Size))
	assert(bill.MaxDistance>0 and bill.MaxDistance<118,"seen from the gate's scene: "..bill.MaxDistance)
	assert(self.boardRows.TextScaled and self.boardMine.TextScaled,"a fixed text size on the board")
end)

-- (23/12, seen in the game, F29b) the card stood on the two who talk, LATER astride its corner
test("the master's card stands beside the two who talk: on the right, the lens steps aside, its buttons in rows",function()
	local Hub=H.load("Client/HubClient")
	for _,size in SIZES do
		local X,Y=size[1],size[2]
		local card=L.compute(v(X,Y),58,size[3]).card
		if X>Y and (X>=L.BESIDE or size[3]) then
			assert(card.beside,"the card is over them at "..X.."x"..Y)
			if not size[3] then assert(card.x>=X*.5,"the card past the middle at "..X.."x"..Y..": "..fmt(card)) end
			local shift=Hub.talkShift(v(X,Y),card,18,70)
			assert(shift>2 and shift<=Hub.SHIFT,"the lens steps "..shift.." at "..X)
		end
	end
	assert(Hub.talkShift(v(390,844),L.compute(v(390,844),58,true).card,18,70)==0 and Hub.talkShift(v(1280,720),nil,18)==0,"a step with nothing beside")
	-- one, two, three buttons under the first: apart, inside the card, none half a row alone
	for _,case in {{false,false},{true,false},{true,true}} do
		local b=Hub.cardButtons(case[1],case[2])
		assert(b.later and (b.second~=nil)==case[1] and (b.third~=nil)==case[2])
		for n,p in b do
			assert(p.x>=24 and p.x+p.w<=466 and p.y>=284 and p.y+p.h<=L.CARD.h,n.." out of the card")
			for m,q in b do if n<m then assert(not L.overlap(p,q),n.." over "..m) end end
		end
	end
	assert(Hub.cardButtons(false,false).later.w==442 and Hub.cardButtons(true,false).later.w==216 and Hub.cardButtons(true,true).later.w==442)
end)

-- (F122) a line said at the screen's edge ran under the round map and the scroll
test("a speech bubble keeps clear of the map, the scroll and the screen's edges",function()
	local Say=H.load("Client/SayBubble")
	local keep={{x=850,y=60,w=130,h=130},{x=900,y=200,w=52,h=52}}
	assert(Say.aside(400,120,212,60,keep,978)==0,"moved with nothing near")
	local left=Say.aside(880,120,212,60,keep,978)
	assert(880-left+106<=850-7,"still under the map")
	left=Say.aside(880,226,212,60,keep,978)
	assert(880-left+106<=900-7,"still under the scroll")
	assert(Say.aside(60,400,212,60,keep,978)<0 and 60-Say.aside(60,400,212,60,keep,978)-106>=7.9,"off the left edge")
	assert(Say.aside(950,500,212,60,keep,978)==950+106-970,"off the right edge")
end)

-- (27/12, the DESIGN's run of the real game) « SHIFT RUN • SPACE TWICE: LEAP » stood over the poster, the question, the dialogue
test("the line of the keys: on the way in, in the menu before; under no page, never beside what says them one at a time",function()
	local Hub=H.load("Client/HubClient")
	local function shows(w) local q={walking=true,touch=false,panel=false,intro=false,told=false,menu=false,inked=false};for k,v in w do q[k]=v end;return Hub.keysLine(q) end
	assert(shows({intro=true}) and shows({menu=true}),"it is gone where it was wanted")
	assert(not shows({}) and not shows({intro=true,walking=false}) and not shows({intro=true,touch=true}))
	assert(not shows({intro=true,panel=true}) and not shows({menu=true,panel=true}),"over a page")
	assert(not shows({intro=true,told=true}) and not shows({menu=true,inked=true}),"said twice")
	assert(string.find(require("@lune/fs").readFile("src/Client/HubClient.luau"),"self.keys.Visible=Hub.keysLine(",1,true),"the village does not ask it")
end)

print(string.format("NinjaDuel Konoha HUD layout: %d PASS",passed))
