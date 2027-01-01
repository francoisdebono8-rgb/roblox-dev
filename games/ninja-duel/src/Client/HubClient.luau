-- Konoha on the client (DEC-038, user 13/11: « le décor, les scènes, où est-ce
-- qu'on va choisir le maître, […] les premiers déplacements »). Between duels
-- the player walks the village as his own avatar with the default controls,
-- a run (Shift / L3) and a ninja's second jump. Over each master a marker
-- says who he is and what he is to the player (START, TEACHES YOU, YOURS,
-- LOCKED) and how far; the HUD names the place and the kit, and what to do
-- next (a new player: choose your first master). E at a master opens his card
-- (take his kit, your first duel, spar, his duel, try his kit, buy it, his
-- tree); E at the proctor in the exam hall opens the board of duels (the
-- roster). Every decision is the server's (Matches); this only asks.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local PPS=game:GetService("ProximityPromptService")
local GuiService=game:GetService("GuiService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local HubMap=require(Shared.HubMap)
local MastersView=require(Shared.MastersView)
local Masters=require(Shared.Masters)
local Fighters=require(Shared.Fighters)
local Text=require(Shared.Text)
-- (DEC-043, CM) a prodigy is shown by the CM's title (Shared/KitTexts); Fighters[id].Name stays the key
local KitTexts=require(Shared.KitTexts)
local HubLayout=require(script.Parent.HubLayout)
local HubMoods=require(script.Parent.HubMoods)
local Inspirations=require(Shared.Inspirations)
-- (19/11, vague 2 DEV 1) The walk itself (run, second jump, fall to the gate)
-- is Client/HubMove (DEV); this module is the village's screen (DESIGN).
local HubMove=require(script.Parent.HubMove)
local SoloView=require(script.Parent.SoloView)
local WorldWords=require(script.Parent.WorldWords)
local Controls=require(Shared.Controls)
local Hub={}
Hub.__index=Hub
-- The walk's numbers, read from HubMove (tools and older tests read them here).
Hub.REST,Hub.WALK,Hub.RUN,Hub.JUMP,Hub.LEAP=HubMove.REST,HubMove.WALK,HubMove.RUN,HubMove.JUMP,HubMove.LEAP

local function upper(s) return Text.upper(s or "") end
local function nameOf(id) return KitTexts.name(id) end

function Hub.enabled() return Config.Hub~=nil and Config.Hub.Enabled==true end

function Hub.new(ui,camera,send,controls)
	local self=setmetatable({ui=ui,camera=camera,send=send,controls=controls,active=false,board=false,markers={},kits=nil,move=HubMove.new()},Hub)
	ui.walks=Hub.enabled() -- (between two duels he walks Konoha: UI.comesBack)
	-- (27/12) whether a page, the menu or someone's card is over the street, or over his duel: Enter is theirs (Client/LobbyPanel)
	-- (31/12) from a page of the duels: where one of the eight stands; the tournament's host, the week he has won it
	ui.showWhere=function(id) self:showWhere(id) end
	ui.talkTo=function(id) self:showCard(id) end
	ui.pageOver=function() return self:anyPanel() or self.menuOpen==true or self.card.Visible==true or (self.model~=nil and self.model:holds()==true) or require(script.Parent.PageKit).top()~=nil end
	-- (24/12) no blow behind a page; nor, with a pad, behind the menu or a card (its ○
	-- closes them, its stick goes from button to button)
	self.move.fightBlocked=function() return self.panelOpen==true or self:barred() or (self:input()=="pad" and ((self.card~=nil and self.card.Visible) or self.menuOpen==true)) end
	-- (26/11, DEC-054) a new player's first steps in the forest, the creation at the gate
	self.intro=require(script.Parent.ForestIntro).new(self)
	ui.walkKit=function() return if self.active then Hub.treeKit(self.kits) else nil end
	-- (27/12) a fighter's techniques from the shop: his scrolls, while the DESIGN's screens are on (Client/UI)
	ui.techniques=function(id) if not self.active then return false end;self:closePanels();return self:openDojo(id) end
	-- (26/11, the CM) an inspiration's dare: the avatar walks up, filmed from the front
	self.encounter=require(script.Parent.Encounter).new(self)
	-- (26/11, passe 3) the walk's lens: what stands in its way fades
	self.sight=require(script.Parent.HubSight).new()
	local K=ui.kit or require(script.Parent.UI).kit
	self.K=K
	local P=K.palette
	-- (DA v3, DESIGN, validated 14/11: « Konoha — PC, en balade ») A manga page
	-- over the village: paper labels ringed with ink, the next goal on a band
	-- of ink underlined in red, one red for the action. Placed and scaled by
	-- Client/HubLayout (Hub:layout) under Roblox's top bar.
	local M=K.MANGA or {paper=Color3.fromRGB(255,253,248),ink=Color3.fromRGB(20,16,17),red=Color3.fromRGB(195,18,29),cream=Color3.fromRGB(246,238,222),redSoft=Color3.fromRGB(240,120,110)}
	self.M=M
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	local BROWN=Color3.fromRGB(94,79,67)
	local function inkRing(gui,thick) return K.create("UIStroke",gui,{Color=M.ink,Thickness=thick or 3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	-- a keycap: the key to press, drawn as on the keyboard
	local function keycap(parent,key,position)
		local cap=K.text(parent,key,position,UDim2.fromOffset(30,24),15,M.ink,STRONG,Enum.TextXAlignment.Center)
		cap.BackgroundColor3=M.paper;cap.BackgroundTransparency=0;cap.ZIndex=(parent.ZIndex or 1)+2
		K.corner(cap,5);inkRing(cap,2)
		return cap
	end
	self.hud=K.frame(ui.gui,UDim2.fromOffset(18,18),UDim2.fromOffset(HubLayout.HUD.w,HubLayout.HUD.h),M.paper,0)
	self.hud.Visible=false;self.hud.ZIndex=20;self.hud.Rotation=-1.5
	inkRing(self.hud,3)
	self.hudScale=K.create("UIScale",self.hud,{Scale=1})
	self.placeLabel=K.text(self.hud,"",UDim2.fromOffset(16,8),UDim2.fromOffset(400,28),24,M.ink,STRONG)
	self.kitLabel=K.text(self.hud,"",UDim2.fromOffset(16,40),UDim2.fromOffset(400,24),16,Color3.fromRGB(58,47,40),K.BODY_FONT)
	self.kitLabel.TextScaled=true
	K.create("UITextSizeConstraint",self.kitLabel,{MaxTextSize=16,MinTextSize=10})
	-- The goal: « NEXT » and where to go, cream on a band of ink, a red brush
	-- stroke under it; never under the shop or Roblox's buttons.
	self.goal=K.frame(ui.gui,UDim2.fromOffset(0,18),UDim2.fromOffset(HubLayout.GOAL.w,HubLayout.GOAL.h),M.ink,0)
	self.goal.Visible=false;self.goal.ZIndex=20
	self.goalScale=K.create("UIScale",self.goal,{Scale=1})
	local brush=K.frame(self.goal,UDim2.new(0,0,0,0),UDim2.new(0,6,1,0),M.red,0)
	-- (small phones: no room for the minimap) MAP in the goal's corner
	self.mapButton=K.button(self.goal,"MAP",UDim2.new(1,-62,0,6),UDim2.fromOffset(56,44),function() if self.map then self.map:openBig() end end,M.red)
	self.mapButton.TextColor3=M.cream;self.mapButton.TextSize=20;self.mapButton.Visible=false
	brush.ZIndex=19;K.corner(brush,4)
	self.goalHead=K.text(self.goal,"",UDim2.fromOffset(14,12),UDim2.new(1,-28,0,24),18,M.redSoft,STRONG)
	self.goalSub=K.text(self.goal,"",UDim2.fromOffset(14,38),UDim2.new(1,-28,0,24),18,M.cream,STRONG)
	self.goalSub.TextWrapped=false;self.goalSub.TextScaled=true
	K.create("UITextSizeConstraint",self.goalSub,{MaxTextSize=20,MinTextSize=10})
	-- (DESIGN 27/11, passe commune 4: « l'interface ne gêne plus l'image ») In a
	-- walk, one thin ink bar top left (Ryō, next target) and the MENU
	-- button that brings back the boxes (N, the pad's down). The new goal shows
	-- big for a few seconds under it, then only in the bar.
	self.menuOpen=false;self.goalUntil=0
	self.bar=K.frame(ui.gui,UDim2.fromOffset(16,44),UDim2.fromOffset(HubLayout.BAR.w,HubLayout.BAR.h),M.ink,.12)
	self.bar.Visible=false;self.bar.ZIndex=20;K.corner(self.bar,6)
	self.barScale=K.create("UIScale",self.bar,{Scale=1})
	local barBrush=K.frame(self.bar,UDim2.fromOffset(0,0),UDim2.new(0,5,1,0),M.red,0);barBrush.ZIndex=21
	self.barText=K.text(self.bar,"",UDim2.fromOffset(14,0),UDim2.new(1,-132,1,0),17,M.cream,STRONG)
	self.barText.ZIndex=21;self.barText.TextScaled=true;self.barText.RichText=true
	K.create("UITextSizeConstraint",self.barText,{MaxTextSize=17,MinTextSize=9})
	self.menuButton=K.button(self.bar,"MENU  N",UDim2.new(1,-112,0,3),UDim2.new(0,108,1,-6),function() self:toggleMenu() end,M.red)
	self.menuButton.TextColor3=M.cream;self.menuButton.TextSize=16;self.menuButton.Font=STRONG;self.menuButton.ZIndex=22
	-- The Ryō on paper, DUELS in ink, SHOP in red, top right.
	self.shopBox=K.frame(ui.gui,UDim2.new(1,-300,0,18),UDim2.fromOffset(HubLayout.SHOP.w,HubLayout.SHOP.h),M.paper,1)
	self.shopBox.Visible=false;self.shopBox.ZIndex=20
	self.shopScale=K.create("UIScale",self.shopBox,{Scale=1})
	local wallet=K.frame(self.shopBox,UDim2.fromOffset(0,4),UDim2.fromOffset(120,52),M.paper,0)
	wallet.Rotation=2;inkRing(wallet,3)
	K.text(wallet,"RYŌ",UDim2.fromOffset(10,4),UDim2.fromOffset(100,14),12,BROWN,STRONG,Enum.TextXAlignment.Right)
	self.ryoLabel=K.text(wallet,"0",UDim2.fromOffset(10,18),UDim2.fromOffset(100,30),28,M.ink,STRONG,Enum.TextXAlignment.Right)
	-- (14/11, audit: the board of duels was only at the proctor's, 15 s from
	-- the gate; VISION: « les menus restent disponibles partout ») DUELS opens
	-- it from anywhere in the village (B, the pad's up).
	self.duelsButton=K.button(self.shopBox,"DUELS",UDim2.fromOffset(132,0),UDim2.fromOffset(140,60),function() self:openBoard() end,M.ink)
	self.duelsButton.TextSize=32;self.duelsButton.TextColor3=M.cream;self.duelsButton.Rotation=-1.5
	self.duelsKey=keycap(self.duelsButton,"B",UDim2.new(1,-24,0,-10))
	local shop=K.button(self.shopBox,"SHOP",UDim2.fromOffset(284,0),UDim2.fromOffset(140,60),function() self:openShop() end,M.red)
	shop.TextSize=34;shop.TextColor3=M.cream;shop.Rotation=-2
	-- (DESIGN 21/11; 24/12, DEC-070: no quests) the second row: the week's
	-- tournament and the leaderboards, from anywhere in the village
	self.cupButton=K.button(self.shopBox,"TOURNAMENT",UDim2.fromOffset(132,68),UDim2.fromOffset(140,48),function() self:openCup() end,M.paper)
	self.cupButton.TextSize=20;self.cupButton.TextColor3=M.ink;self.cupButton.Font=STRONG;inkRing(self.cupButton,3)
	local ranks=K.button(self.shopBox,"RANKS",UDim2.fromOffset(284,68),UDim2.fromOffset(140,48),function() self:openRanks() end,M.paper)
	ranks.TextSize=24;ranks.TextColor3=M.ink;ranks.Font=STRONG;inkRing(ranks,3)
	self.ranksButton=ranks
	-- (DESIGN 23/11, step 5) SETTINGS, left of the tournament
	local function openSettings()
		self:closePanels()
		self:hideCard()
		if self.ui.settings then
			self.ui.settings.onHide=function() self:apply() end
			self.ui.settings:show("KONOHA")
		end
		self:apply()
	end
	self.openSettings=openSettings
	local gear=K.button(self.shopBox,"SETTINGS",UDim2.fromOffset(0,68),UDim2.fromOffset(120,48),openSettings,M.paper)
	gear.TextSize=18;gear.TextColor3=M.ink;gear.Font=STRONG;inkRing(gear,3)
	self.settingsButton=gear
	-- (DESIGN 26/11, DEC-053) THE 8: the prodigies beaten in the street
	self.eightButton=K.button(self.shopBox,"THE 8",UDim2.fromOffset(0,124),UDim2.fromOffset(424,48),function()
		self:closePanels()
		self:hideCard()
		if self.eight then self.eight.onHide=function() self:apply() end;self.eight:show(self.kits and self.kits.challenges8) end
		self:apply()
	end,M.ink)
	self.eightButton.TextSize=26;self.eightButton.TextColor3=M.cream;self.eightButton.Font=Enum.Font.Bangers;inkRing(self.eightButton,3)
	do
		local ok,EightBoard=pcall(function() return require(script.Parent.EightBoard) end)
		if ok and EightBoard then
			local made,b=pcall(EightBoard.new,ui.kit or K,ui.gui)
			if made then self.eight=b end
		end
	end
	-- (DESIGN 24/11) the test's screens
	self.send=self.send or send
	self.screen=""
	task.spawn(function()
		while true do
			task.wait(.25)
			pcall(self.trackScreen,self)
		end
	end)
	-- (DESIGN 26/11, passe 3) the host's word at the gate, in bubbles
	do
		local ok,StoryScene=pcall(function() return require(script.Parent.StoryScene) end)
		if ok and StoryScene then
			local made,sc=pcall(StoryScene.new,ui.kit or K,ui.gui,send)
			if made then
				self.story=sc
				-- (31/12) someone answers him where he stands: when nothing of the village is open
				sc.may=function() return self:quiet() end
				sc.onHide=function() self:apply() end
			end
		end
	end
	-- (DESIGN 23/11, passe 1) the racket: PAY, RUN or FIGHT (Hub:racket(r))
	do
		local ok,RacketPanel=pcall(function() return require(script.Parent.RacketPanel) end)
		if ok and RacketPanel then
			local made,panel=pcall(RacketPanel.new,ui.kit or K,ui.gui,send)
			if made then self.racketPanel=panel end
		end
	end
	-- (DESIGN 21/11, step 3) the minimap under the place box, M for the big map
	do
		local ok,MiniMap=pcall(function() return require(script.Parent.MiniMap) end)
		if ok and MiniMap then
			local made,map=pcall(MiniMap.new,ui.kit or K,ui.gui)
			if made then
				self.map=map;map.onChange=function() self:apply() end
				map.asked=function() return self.active and self.menuOpen and not self.panelOpen and not self.card.Visible end
				map.may=function() return not self:barred() end
			end
		end
	end
	-- (DESIGN 18/12, version 2, François: « je veux qu'on mette ça en place »)
	-- the walk's ink HUD (Client/InkHud): the goal on a brush stroke, the round
	-- map, the scroll, the new goal on a band of ink, the menu a column of
	-- ink; the boxes above stay for the way in (the forest) only.
	do
		local ok,InkHud=pcall(function() return require(script.Parent.InkHud) end)
		-- (27/12) nothing of the street opens a page while a thief bars his way or one of the three speaks to him (Hub:barred): his
		-- keys knew it, his finger did not; nor in a duel (E twice on somebody, right after a gain: his techniques over the fight)
		local function doors(list) local out={};for k,fn in list do out[k]=function(...) if self.active and not self:barred() then return fn(...) end end end return out end
		if ok and InkHud then
			local made,ink=pcall(InkHud.new,ui.gui,doors({
				toggle=function() self:toggleMenu() end,
				-- (27/12) on the DESIGN's menu one goes back to it from the duels too, as from its five other words
				duels=function() if not (self.ink and self.ink.menu4) then self:toggleMenu(false) end;self:openBoard() end,
				ranks=function() self:openRanks() end,
				-- (no inspiration yet: the menu stays, its line says so)
				tree=function() if Hub.treeKit(self.kits) then self:toggleMenu(false);self:openTree(nil,nil,true) end end,
				cup=function() self:toggleMenu(false);self:openCup() end,
				eight=function()
					self:closePanels();self:hideCard()
					if self.eight then self.eight.onHide=function() self:apply() end;self.eight:show(self.kits and self.kits.challenges8) end
					self:apply()
				end,
				-- (23/12) on the counter of what he earns; the other is one press away
				shop=function() self:openMarket() end,
				-- (DESIGN 25/12, audit UI 12) the dressing room (Client/Dressing)
				dressing=function() self:openDressing() end,
				map=function() if self.map then self.map:openBig() end end,
				settings=function() self.openSettings() end,
			}))
			if made then
				self.ink=ink;self.Ink=InkHud
				ink.root.ZIndex=21
				if self.map then pcall(self.map.inkStyle,self.map,true,ink.chakra) end
				-- (DESIGN 26/12, V6) the painted village, and the words over the people, behind the switch
				if ink.hud4 then
					if self.map then pcall(self.map.paint,self.map) end
					pcall(function() self.tag=require(script.Parent.TalkTag);self.tag.changed=function() self:refreshMarkers() end;self.tag.start() end)
				end
				-- (DESIGN 19/12, passe 5) his kit in the street: four seals and
				-- his chakra (Client/InkStreet), in the ink HUD's root
				pcall(function()
					local Street=require(script.Parent.InkStreet)
					self.street=Street.new(ink.root,function()
						local okF,F=pcall(function() return require(script.Parent.HubFightClient) end)
						return okF and F.current or nil
					end)
				end)
				-- (23/12, François) what he gains and what it opens, one moment at
				-- a time (Client/GainFX)
				local okG,gains=pcall(function()
					local opens=doors({
						tree=function() self:openTree(nil,"kit") end,
						ninja=function() self:openTree(nil,"ninja") end,
						market=function(news) self:openMarket(news and news.slot and require(Shared.Shop).tabOf(news.slot),news and news.id) end,
						duels=function() self:openBoard() end,
					})
					-- (26/12) a level takes the screen: the map, the menu, the goal and his moves wait
					opens.loud=function(on) self.gainLoud=on or nil;self:showHud() end
					return require(script.Parent.GainFX).new(ink,opens)
				end)
				if okG then self.gains=gains else warn("[NinjaDuel] GainFX: "..tostring(gains)) end
			else
				warn("[NinjaDuel] InkHud: "..tostring(ink))
			end
		end
	end
	self.keys=K.text(ui.gui,"",UDim2.new(.5,-360,1,-34),UDim2.fromOffset(720,22),16,M.cream,K.BODY_FONT,Enum.TextXAlignment.Center)
	K.create("UIStroke",self.keys,{Color=M.ink,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.keys.Visible=false
	-- (14/11) Touch: Roblox gives a thumbstick and a jump button, no run; a
	-- RUN button left of the jump button latches the run (Hub:step).
	self.runButton=K.button(ui.gui,"RUN",UDim2.fromOffset(0,0),UDim2.fromOffset(70,70),function()
		self.move:toggleRun();self:paintRun()
	end,P.ink)
	self.runButton.TextSize=20;self.runButton.Visible=false;self.runButton.ZIndex=25
	-- round (the kit's button already has its corner: a second one is ignored)
	local round=self.runButton:FindFirstChildOfClass("UICorner") or K.corner(self.runButton,6)
	round.CornerRadius=UDim.new(.5,0)
	K.create("UIStroke",self.runButton,{Color=P.paper,Transparency=.3,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	-- (DA v3, DESIGN, validated 14/11: « Konoha — PC, en parlant à un maître »)
	-- The inspiration speaks in a manga bubble (the voice font), his name on a
	-- black tag; red for the duel, paper for the rest. Right of the screen,
	-- centred on a narrow one (Client/HubLayout).
	local card=K.frame(ui.gui,UDim2.new(1,-520,.5,-190),UDim2.fromOffset(HubLayout.CARD.w,HubLayout.CARD.h),M.paper,1)
	card.Visible=false;card.ZIndex=30
	self.card=card
	self.cardScale=K.create("UIScale",card,{Scale=1})
	local bubble=K.frame(card,UDim2.fromOffset(0,24),UDim2.fromOffset(490,176),M.paper,0)
	bubble.ZIndex=30;K.corner(bubble,46);inkRing(bubble,4)
	-- (23/12, seen in the game, F29b: on the ink its tail was a lozenge across the
	-- bubble's edge, under the button) no tail: his name is on it
	self.cardBubble=bubble
	local tag=K.frame(card,UDim2.fromOffset(6,6),UDim2.fromOffset(300,36),M.ink,0)
	tag.Rotation=-3;tag.ZIndex=33
	self.cardName=K.text(tag,"",UDim2.fromOffset(12,2),UDim2.fromOffset(276,32),24,M.cream,STRONG)
	self.cardName.ZIndex=34;self.cardName.RichText=true
	self.cardName.TextScaled=true
	K.create("UITextSizeConstraint",self.cardName,{MaxTextSize=24,MinTextSize=12})
	self.cardPlace=K.text(bubble,"",UDim2.fromOffset(30,22),UDim2.fromOffset(430,18),13,BROWN,STRONG,Enum.TextXAlignment.Center)
	self.cardLine=K.text(bubble,"",UDim2.fromOffset(30,44),UDim2.fromOffset(430,74),22,M.ink,K.VOICE_FONT or K.BODY_FONT,Enum.TextXAlignment.Center)
	self.cardLine.TextYAlignment=Enum.TextYAlignment.Top
	-- (DEC-041) an inspiration's funny line runs three lines: it shrinks to fit
	self.cardLine.TextWrapped=true;self.cardLine.TextScaled=true
	K.create("UITextSizeConstraint",self.cardLine,{MaxTextSize=22,MinTextSize=12})
	self.cardNote=K.text(bubble,"",UDim2.fromOffset(30,120),UDim2.fromOffset(430,44),14,M.red,STRONG,Enum.TextXAlignment.Center)
	self.cardNote.TextYAlignment=Enum.TextYAlignment.Top
	self.cardNote.TextWrapped=true;self.cardNote.TextScaled=true
	K.create("UITextSizeConstraint",self.cardNote,{MaxTextSize=14,MinTextSize=10})
	for _,g in {self.cardPlace,self.cardLine,self.cardNote} do g.ZIndex=31 end
	self.primary=K.button(card,"",UDim2.fromOffset(24,218),UDim2.fromOffset(442,56),function() self:press("primary") end,M.red)
	self.primary.TextSize=26;self.primary.TextColor3=M.cream;self.primary.Font=STRONG
	self.second=K.button(card,"",UDim2.fromOffset(24,284),UDim2.fromOffset(216,46),function() self:press("second") end,M.paper)
	self.third=K.button(card,"",UDim2.fromOffset(250,284),UDim2.fromOffset(216,46),function() self:press("third") end,M.paper)
	for _,b in {self.second,self.third} do b.TextColor3=M.ink;b.Font=STRONG;b.TextSize=18;inkRing(b,3) end
	-- (the mock-up's « Later »: B on a pad, or walk away) In the row under the
	-- first button (Hub.cardButtons), not astride the bubble's corner.
	self.closeCard=K.button(card,"LATER",UDim2.fromOffset(250,284),UDim2.fromOffset(216,46),function() self:hideCard() end,M.paper)
	self.closeCard.TextColor3=M.ink;self.closeCard.Font=STRONG;self.closeCard.TextSize=18;inkRing(self.closeCard,3)
	-- Prompts: a master, the proctor.
	PPS.PromptTriggered:Connect(function(prompt)
		if not self.active then return end
		local master=prompt:GetAttribute("NinjaMaster")
		if master then self:showCard(master) return end
		if prompt:GetAttribute("NinjaBoard") then
			-- this week's tournament to win: his card first (Shared/MastersView.proctor)
			if MastersView.proctor(self.kits) then self:showCard("Proctor") else self:openBoard() end
		end
		if prompt:GetAttribute("NinjaTrain") then self:train() end
		-- (14/11) the market: the looks sold for Ryō
		if prompt:GetAttribute("NinjaMarket") then self:openMarket("WEAPONS") end
	end)
	-- The run and the second jump (Client/HubMove).
	UIS.JumpRequest:Connect(function() self:jumpRequest() end)
	pcall(function() WorldWords.start({Players.LocalPlayer:WaitForChild("PlayerGui"),workspace}) end)
	RunService.RenderStepped:Connect(function(dt) self:step(dt) end)
	-- (14/11) The pad: L3 latches the run (held, it was a strain on the thumb
	-- for every street), B closes a master's card. (24/12, DEC-070: one button, one
	-- meaning, the duel's) Y struck a heavy blow and opened the shop, R1 is the jutsu's
	-- (Client/HubFightClient): up opens the page of duels (the keyboard's B; not while
	-- he types in the chat), down the menu, where the shop is.
	UIS.InputBegan:Connect(function(input,processed)
		if not self.active or self.board then return end
		-- (27/12) a page came or went with this same press: it was for that page; the controls are over the others
		local free=true;pcall(function() free=require(script.Parent.PageKit).free() end)
		if not free or (self.ui.controlsShown and self.ui:controlsShown()) then return end
		local key=input.KeyCode
		-- (the DESIGN's rule for every page: B or N goes back; on his menu too, where B opened the duels)
		-- (27/12) he waits for another player: that page holds the screen. Only the mouse left it, and N opened the menu under it
		-- (31/12) with the DESIGN's screens he walks meanwhile, one line says it; everything else waits with him
		local waits=self:waiting() or (self.ui.queue~=nil and self.ui.queue.Visible)
		if (key==Enum.KeyCode.B or key==Enum.KeyCode.N) and not processed then
			if self:leavePage() then return end
			if waits then self.send("Cancel") return end
			local menu=self.ink and self.ink.menu4
			if menu and menu.open and self.menuOpen then self:toggleMenu(false) return end
			if key==Enum.KeyCode.B and self.card.Visible and not self.panelOpen then self:hideCard() return end
		end
		if waits then if key==Enum.KeyCode.ButtonB then self.send("Cancel") end return end
		if ((key==Enum.KeyCode.DPadUp and not (self.menuOpen and self.ink)) or (key==Enum.KeyCode.B and not processed)) and not self.panelOpen and not self:barred() and not self.card.Visible then
			self:openBoard()
		elseif key==Enum.KeyCode.ButtonB and self.menuOpen and not self.panelOpen and not self.card.Visible and self.ink then
			-- (24/12) the menu open, a pad's down goes to the next row: B closes it
			self:toggleMenu(false)
		elseif (key==Enum.KeyCode.N and not processed or (key==Enum.KeyCode.DPadDown and not (self.menuOpen and self.ink))) and not self.panelOpen and not self:barred() and not self.card.Visible then
			self:toggleMenu()
		elseif key==Enum.KeyCode.ButtonL3 and not self.panelOpen then
			self.move:toggleRun();self:paintRun()
		elseif key==Enum.KeyCode.ButtonA and not processed and not self.panelOpen and not self.card.Visible then
			-- (his second jump, whether or not Roblox asks it for a pad: asked twice it is one)
			self:jumpRequest()
		elseif key==Enum.KeyCode.ButtonB and self.card.Visible and not self.panelOpen then
			-- (a panel open over the card closes first: panelOpen is last frame's)
			self:hideCard()
		end
	end)
	-- (DESIGN 27/11, François: « un travail d'ombre doit être fait ») every box
	-- sits on the image: a soft ink shadow under each (UI.kit.shadow)
	if K.shadow then
		for _,g in {self.bar,self.hud,self.goal,wallet,self.duelsButton,shop,self.cupButton,ranks,gear,self.eightButton,bubble} do pcall(K.shadow,g) end
		if self.map and self.map.mini then pcall(K.shadow,self.map.mini) end
	end
	-- The layout follows the window and the way he plays (touch, pad, keys).
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:layout() end) end)
	-- (only when the way changes: mouse and keys alternate all the time)
	pcall(function() UIS.LastInputTypeChanged:Connect(function()
		local now=self:input()
		if now~=self.lastInput then self.lastInput=now;self:layout();self:refreshHud() end
	end) end)
	self.lastInput=self:input()
	self:layout()
	return self
end

-- ------------------------------------------------------------------ layout
-- The way he plays now: "touch", "pad" or "keys".
function Hub:input()
	local last=UIS:GetLastInputType()
	if last==Enum.UserInputType.Touch then return "touch" end
	if last.Name:sub(1,7)=="Gamepad" then return "pad" end
	if UIS.TouchEnabled and not UIS.KeyboardEnabled and not UIS.GamepadEnabled then return "touch" end
	return "keys"
end
-- Places the HUD, the goal, the shop box, the card and the RUN button
-- (Client/HubLayout) under Roblox's top bar, for this window.
function Hub:layout()
	local camera=workspace.CurrentCamera
	if not camera then return end
	local inset=0
	pcall(function() inset=GuiService:GetGuiInset().Y end)
	local touch=self:input()=="touch"
	local L=HubLayout.compute(camera.ViewportSize,inset,touch)
	self.lay=L
	local function at(gui,r) gui.Position=UDim2.fromOffset(math.floor(r.x+.5),math.floor(r.y+.5)) end
	at(self.hud,L.hud);self.hudScale.Scale=L.scale
	at(self.shopBox,L.shop);self.shopScale.Scale=L.scale
	self.goalScale.Scale=L.scale
	-- narrow: the places one a line under the head (Hub:refreshHud)
	self.goalSub.Size=UDim2.new(1,0,0,if L.goal.stack then HubLayout.GOAL.stackH-34 else 22)
	self.goalSub.TextWrapped=L.goal.stack==true
	if self.goalSubText then self:refreshHud() end
	if L.bar then
		at(self.bar,L.bar);self.barScale.Scale=L.scale
		self.bar.Size=UDim2.fromOffset(L.bar.w/L.scale,L.bar.h/L.scale)
	end
	if self.ink then pcall(self.ink.place,self.ink,L,touch) end
	-- (F122: a master's line ran under the round map and the scroll)
	if L.ink then require(script.Parent.SayBubble).keep={L.ink.map,L.ink.menu} end
	-- (a phone: his moves own the right side under the map, the card goes left)
	if self.gains then
		local Street=require(script.Parent.InkStreet)
		pcall(self.gains.place,self.gains,L,if L.jump then Street.top(L.jump) else workspace.CurrentCamera.ViewportSize.Y-8,if L.jump then Street.left(L.jump) else nil)
	end
	if self.street then pcall(function()
		local v=workspace.CurrentCamera.ViewportSize
		self.street:place(v,touch,if touch then require(script.Parent.HubLayout).jump(v) else nil,L.ink and L.ink.scale or 1)
	end) end
	self:placeTop()
	at(self.card,L.card);self.cardScale.Scale=L.card.scale
	if L.keys then
		at(self.keys,L.keys);self.keys.Size=UDim2.fromOffset(L.keys.w,L.keys.h);self.keys.TextSize=math.max(11,math.floor(14*L.scale+.5))
	end
	if L.run then
		at(self.runButton,L.run);self.runButton.Size=UDim2.fromOffset(L.run.w,L.run.h)
		self.runButton.TextSize=math.floor(L.run.w*.28+.5)
	end
	self:paintRun()
	self:apply()
end
function Hub:paintRun()
	local M=self.M
	self.runButton.BackgroundColor3=if self.move.runLatch then M.red else M.ink
	self.runButton.TextColor3=M.cream
	self.runButton.BackgroundTransparency=if self.move.runLatch then 0 else .25
	pcall(function()
		local P=require(script.Parent.PageKit)
		if P.enabled() then require(script.Parent.InkStreet).pebble(self.runButton,"run",self.move.runLatch);self.runButton.TextTransparency=1;self.runButton.BackgroundTransparency=1 end
	end)
end
-- (DESIGN 25/12, audit UI 12) The dressing room (Client/Dressing), from the
-- menu; back from it, the menu again on the same line.
function Hub:openDressing()
	if Hub.inIntro() then return end
	local ui=self.ui
	if not ui.dressing then
		local ok,Dressing=pcall(function() return require(script.Parent.Dressing) end)
		if not ok then warn("[Dressing] ",Dressing) return end
		local made,d=pcall(Dressing.new,ui.gui,self.send,{
			market=function() ui.dressing.onHide=function() self:apply();self:openMarket() end;ui.dressing:close() end,
			shop=function() ui.dressing.onHide=function() self:apply();self:openShop() end;ui.dressing:close() end,
		})
		if not made then warn("[Dressing] ",d) return end
		ui.dressing=d
	end
	-- (brief V2 §5) the menu stays, and answers, until the workshop is whole; he leaves it: the
	-- workshop is not opened behind his back
	local from=self.menuOpen
	ui.dressing.actions.still=function() return self.menuOpen==from end
	ui.dressing.actions.enter=function()
		self:toggleMenu(false)
		-- (seen on film: the menu faded over the terrace) the cut takes it in the same frame
		pcall(function() self.ink.menu4.sheet.group.Visible=false;self.ink.menu4.opened.x=0;self.ink.menu4.scene:cut() end)
		self:closePanels()
		self:hideCard()
		self:apply()
	end
	ui.dressing.onHide=function() self:apply();self:toggleMenu(true) end
	ui.dressing:openAt(self.kits)
end
function Hub:openShop()
	if not self.ui.shopPanel or Hub.inIntro() or self:waiting() then return end
	self:closePanels()
	self:hideCard()
	self.ui.shopPanel:show(self.kits)
end

-- The looks sold for Ryō: at the merchant's, or from the card that says he can
-- afford one (Client/GainFX).
function Hub:openMarket(tab,look)
	if not self.ui.shopPanel or Hub.inIntro() or self:waiting() then return end
	self:closePanels()
	self:hideCard()
	self.ui.shopPanel:show(self.kits,tab or "OUTFIT","market",look)
	if self.gains then pcall(self.gains.seen,self.gains,"market") end
end

-- (23/12, the playtest: « is ready to learn » after each fight, « 76 points to
-- spend » on the row that opens the duels, the tree only at one's own master)
-- His tree, from the walk's menu: the kit he plays, else one he owns.
function Hub.treeKit(kits)
	if not (kits and kits.owned) then return nil end
	if kits.selected and kits.owned[kits.selected] then return kits.selected end
	if kits.starter and kits.owned[kits.starter] then return kits.starter end
	for _,id in Masters.Kits do if kits.owned[id] then return id end end
	return (next(kits.owned))
end
-- `kit`: another than the one he plays; `face`: "kit" or "ninja", his own arts; `menu`: asked from the menu, he comes back to it.
function Hub:openTree(kit:string?,face:string?,menu:boolean?)
	local id=kit or Hub.treeKit(self.kits)
	if not id or not self.ui.treePanel or Hub.inIntro() or self:waiting() then return false end
	self:closePanels()
	self:hideCard()
	if self:openDojo(id,face,menu) then return true end
	self.ui.treePanel:show(id,self.kits)
	if face then self.ui.treePanel:setTab(face) end
	return true
end
-- (27/12, the DESIGN's V8) the techniques on their scrolls (Client/DojoInk), behind the switch. False: the tree's panel.
function Hub:openDojo(id,face:string?,menu:boolean?)
	local okK,PageKit=pcall(function() return require(script.Parent.PageKit) end)
	if not okK or not PageKit.enabled() then return false end
	local ui=self.ui
	if not ui.dojo then
		local ok,Dojo=pcall(function() return require(script.Parent.DojoInk) end)
		if not ok then warn("[DojoInk] ",Dojo) return false end
		local made,d=pcall(Dojo.new,ui.gui,self.send,{})
		if not made then warn("[DojoInk] ",d) return false end
		ui.dojo=d
	end
	ui.dojo.onHide=function() self:apply();if menu then self:toggleMenu(true) end end
	ui.dojo:openAt(id,self.kits)
	if face=="ninja" then ui.dojo:turn() end
	self:apply()
	return true
end
-- (pure) The menu's line under « Skill tree ».
function Hub.treeLine(kits)
	local id=Hub.treeKit(kits)
	if not id then return "Choose an inspiration first" end
	local tree=kits.trees and kits.trees[id]
	local free=tree and tree.free or 0
	return if free>0 then string.format("%d %s to spend",free,if free==1 then "point" else "points") else "1 point every 10 XP"
end

-- ------------------------------------------------------------------ state
function Hub:render(data)
	self.phase=data.phase
	if data.kits~=nil or data.phase=="Selection" then
		if data.kits~=nil then
			self.kits=data.kits
			if self.gains then
				local ok,err=pcall(self.gains.feed,self.gains,data.kits)
				if not ok then warn("[NinjaDuel] GainFX: "..tostring(err)) end
			end
		end
	end
	local walk=Hub.enabled() and (data.phase=="Selection" or data.phase=="Queue")
	-- (27/12) he looks for a player from the duels of his menu: he walks while he waits, the menu does not come back over it
	local waits=data.phase=="Queue"
	if waits and not self.waits then self.menuOpen=false end
	self.waits=waits
	if walk~=self.active then
		self.active=walk
		-- (the walk ends: what its lens faded comes back)
		if not walk and self.sight then pcall(self.sight.clear,self.sight) end
		if not walk then
			-- (25/12) Roblox's own jump is his again (Client/HubMove)
			if self.move and self.move.rest then pcall(self.move.rest,self.move) end
			self.board=false;self:hideCard()
			-- (27/12) no page of the village over the fight that begins: he was in the settings, in the tables, when the other one
			-- said yes, and they stayed over it
			self:closeAll()
			-- (nor what he had just gained: Hub:step no longer runs it)
			if self.gains then pcall(self.gains.step,self.gains,false) end
			-- (23/12, seen: back from a duel the menu stood open over the village)
			self.menuOpen=false
		end
	end
	self:apply()
	if self.cardId then self:fillCard() end
	-- (31/12) what the server says of him now, while he talks to one of them
	if data.kits~=nil and self.model and self.model:single() then self.model:read() end
	self:sayWait(data)
	if walk and type(data.notice)=="string" and data.notice~="" and not self:toldByShop(data) then self:say(data.notice) end
	self:refreshMarkers()
	self:refreshHud()
end
-- (31/12, the DESIGN: « pas de page : la ligne des annonces, tenue ») He waits for another player: he walks the village
-- meanwhile, one line says what he waits for and how to stop. What the server would not take from him then (it answers a player
-- who stands in the village only) is not offered: nobody speaks to him, no page opens.
function Hub:waiting():boolean
	if self.waits~=true then return false end
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	return on
end
-- (pure) What is said of it: the phrase, and whether he can stop it.
function Hub.waitWords(online:any):(string,boolean)
	local mode=online and online.mode
	if mode=="private" then return "Private duel, code "..tostring(online.code or "")..". Waiting for your friend",true end
	if mode=="travel" then return "Your duel begins",false end
	if mode=="challenge" then return "Waiting for your opponent",true end
	return "Looking for a player",true
end
function Hub:sayWait(data)
	if data.phase~="Queue" or not self:waiting() then
		if self.waitSaid then self.waitSaid=nil;require(script.Parent.Say).clear("wait") end
		return
	end
	local Say=require(script.Parent.Say)
	local phrase,stops=Hub.waitWords(data.online)
	if phrase==self.waitSaid then return end
	self.waitSaid=phrase
	Say.say("duels",phrase,{key="wait",hold=true,words=if stops then "Stop" else nil,act=if stops then function() self.waitSaid=nil;self.send("Cancel") end else nil})
end
-- (21/12, François: « bug sur les kits ») What the server answers when it
-- refuses (« KIT NOT LEARNED YET… », « NOT ENOUGH POINTS »): it was written on
-- the roster only, hidden while he walks, so a button did nothing and said
-- nothing. A line over the card's place, for a few seconds.
Hub.SAY_FOR=3.5
-- (01/01/2027, the OUTILLEUR: « No such code » laid on the title SHOP) What a code gave, or why not (Matches, RedeemCode: `codeOk`),
-- is written under its field on the shop's page: not said twice.
function Hub:toldByShop(data):boolean
	local shop=self.ui and self.ui.shopPanel
	return data.codeOk~=nil and shop~=nil and shop:shown()==true
end
function Hub:say(text)
	-- (27/12) said on the page he is reading, when it answers there
	local page=self.ui and self.ui.dojo
	if page and page.notice and page:shown() then page:notice(text) return end
	-- (26/12, the DESIGN's V8) in the one form of the village, while his screens are on (Client/Say)
	local okS,told=pcall(function() return require(script.Parent.Say).notice(text,{duels=function() self:openBoard() end}) end)
	if okS and told then if self.said then self.said.Visible=false end;return end
	local gui=self.ui and self.ui.gui
	if not gui then return end
	if not self.said then
		local label=Instance.new("TextLabel")
		label.Name="VillageNotice";label.AnchorPoint=Vector2.new(.5,0)
		label.Position=UDim2.new(.5,0,0,128);label.Size=UDim2.fromOffset(560,34)
		label.BackgroundColor3=Color3.fromRGB(28,24,22);label.BackgroundTransparency=.25;label.BorderSizePixel=0
		label.Font=Enum.Font.GothamBold;label.TextScaled=true;label.TextColor3=Color3.fromRGB(246,238,220);label.ZIndex=60
		local limit=Instance.new("UITextSizeConstraint");limit.MaxTextSize=18;limit.MinTextSize=11;limit.Parent=label
		local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,8);round.Parent=label
		local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,14);pad.PaddingRight=UDim.new(0,14);pad.Parent=label
		label.Parent=gui
		self.said=label
	end
	self.said.Text=text;self.said.Visible=true
	local stamp={};self.saidStamp=stamp
	task.delay(Hub.SAY_FOR,function() if self.saidStamp==stamp and self.said then self.said.Visible=false end end)
end
-- (DESIGN 24/11, DEC-052: the test's « screens ») The screen open over the
-- game, for the test's log: letters only, "" when back in the game.
function Hub:screenName()
	local ui=self.ui
	local function on(p) return p~=nil and p:shown() end
	if self.racketPanel and on(self.racketPanel) then return "Racket" end
	if on(ui.duelBoard) then return "Duels" end
	if on(self.story) then return "Story" end
	if on(ui.settings) then return "Settings" end
	if on(ui.creator) then return "Creator" end
	if on(ui.cupEntry) then return "CupEntry" end
	if on(ui.shopPanel) then return if ui.shopPanel.counter=="market" then "Market" else "Shop" end
	if on(ui.treePanel) then return "Tree" end
	if on(ui.outfitPanel) then return "Outfit" end
	if on(ui.dressing) then return "Dressing" end
	if on(ui.dojo) then return "Dojo" end
	if on(ui.leaderboard) then return "Ranks" end
	if on(self.map) then return "Map" end
	if on(self.eight) then return "TheEight" end
	if (self.card and self.card.Visible) or (self.model and self.model:shown()) then return "Card" end
	-- (23/12) the board of duels is a screen too (a thief robbed who was
	-- reading it, Server/Thieves)
	if self.board then return "Duels" end
	-- (27/12) nor under the DESIGN's menu, which holds the walk, nor any other page
	if self.menuOpen==true and self.ink~=nil and self.ink.menu4~=nil then return "Menu" end
	if on(ui.controlsSheet) then return "Controls" end
	if on(ui.wardrobe) then return "Wardrobe" end
	if on(ui.lobbyPanel) then return "Players" end
	return ""
end
-- Sends "Screen" {name} when it changes (checked 4 times a second).
function Hub:trackScreen()
	local name=self:screenName()
	if name~=self.screen then
		self.screen=name
		self.send("Screen",{name=name})
	end
	return name
end
-- (DESIGN 26/11, passe 3; 24/12, DEC-070: no chapters, no seals) The host's word
-- at the gate, once.
function Hub:invitation()
	local player=Players.LocalPlayer
	if not player or not player.GetAttribute then return end
	-- never in a fight: only while he walks, nothing open
	-- (passe commune 4: the walk shows the thin bar, the goal only for a moment)
	local scene=player:GetAttribute("NinjaStoryScene")
	-- (31/12, seen in Studio: the first scene of the game told over an empty street) His body is made again as he comes in, and
	-- the page at the gate has the lens a moment more: the host waits for both.
	local body=player.Character
	if not (body and body:FindFirstChild("HumanoidRootPart")) or self:menuHolds() then return end
	if scene and scene~="" and self.story and not self.story:shown() and self.story.done~=scene
		and (self.goal.Visible or self.bar.Visible or (self.ink~=nil and self.ink.root.Visible)) and not self:anyPanel() and not self:barred() then
		self.story.onHide=function() self:apply() end
		self.story:play(scene)
	end
end
-- (DESIGN 26/12, V6) The menu goes round him with the lens (Client/MenuScene): it is its own until it
-- has given it back.
function Hub:menuHolds()
	local m=self.ink and self.ink.menu4
	-- (26/12, V8) whoever speaks in the street has it too (Client/TalkLens)
	-- (27/12) and the page at the gate, which looks down the street (Client/CreatorInk)
	local maker=self.ui and self.ui.creator
	return (m~=nil and m.holds~=nil and m:holds()) or (self.story~=nil and self.story.holds~=nil and self.story:holds()) or (maker~=nil and maker.holds~=nil and maker:holds())
		or (self.model and (self.model:holds() or require(script.Parent.TalkLens).holds())) or false
end
-- The page over the village goes, as its own « Back » does it. False: there is none that goes with a key of the village.
function Hub:leavePage():boolean
	local ui=self.ui
	if ui.duelBoard and ui.duelBoard:shown() then if ui.duelBoard.back then ui.duelBoard:back() else ui.duelBoard:hide() end return true end
	local market=ui.shopPanel and ui.shopPanel.page and ui.shopPanel:page()
	if market then market:back() return true end
	if ui.settings and ui.settings.page and ui.settings.page:shown() then ui.settings:back() return true end
	if self.map and self.map.root and self.map.root.Visible then self.map:closeBigMap() return true end
	-- (01/01/2027, seen in Studio: a keyboard's B and N did nothing in the Dressing Room) as on every page. (The techniques'
	-- page, Client/DojoInk, hears its own B: its N is another key.)
	if ui.dressing and ui.dressing:shown() then ui.dressing:close() return true end
	-- (27/12, the public game's own pages: a pad's B left them, a keyboard had only the cross)
	for _,p in {ui.settings or false,ui.shopPanel or false,ui.treePanel or false,ui.leaderboard or false,ui.wardrobe or false,ui.outfitPanel or false,ui.cupEntry or false,self.eight or false} do
		if p and p.root and p.root.Visible then
			if type(p.back)=="function" then p:back() else p:hide() end
			return true
		end
	end
	return false
end
-- A page over the village (the walk waits behind it).
function Hub:anyPanel()
	local ui=self.ui
	return (ui.duelBoard and ui.duelBoard:shown()) or (ui.treePanel and ui.treePanel:shown()) or (ui.shopPanel and ui.shopPanel:shown()) or (ui.outfitPanel and ui.outfitPanel:shown())
		or (self.map and self.map:shown()) or (ui.leaderboard and ui.leaderboard:shown())
		or (self.story and self.story:shown()) or (ui.settings and ui.settings:shown()) or (ui.creator and ui.creator:shown()) or (self.eight and self.eight:shown())
		-- (23/12, seen in Studio: PLAYERS ONLINE over the goal, the map and the scroll)
		or (ui.lobbyPanel and ui.lobbyPanel:shown()) or (ui.wardrobe and ui.wardrobe:shown()) or (ui.cupEntry and ui.cupEntry:shown())
		or (ui.dressing and ui.dressing:shown()) or (ui.dojo and ui.dojo:shown())
		or (ui.controlsSheet and ui.controlsSheet:shown()) or false
end
-- (01/01/2027, François, in the wardrobe: « ça aussi on voit les écrits derrière ») Something is over the village: a page, the menu, someone who
-- speaks to him, the end of a duel. What is written in the streets is not seen then (Client/WorldWords).
function Hub:covered():boolean
	if not self.active then return self.phase~="Duel" end
	return (self.board==true or (self.menuOpen==true and self.ink~=nil and self.ink.menu4~=nil) or self:anyPanel() or self:barred() or self:menuHolds()) and true or false
end
-- Controls and lens: the village walk, or the board (the roster) over it.
function Hub:apply()
	local walking=self.active and not self.board
	-- The tree panel or the shop over the village: the walk waits behind it.
	local panel=self:anyPanel()
	self.panelOpen=panel
	self.ui.hubWalk=walking
	self.camera.hubWalk=walking
	if not walking then self.card.Visible=false end
	if not walking and self.model then self.model:hide(true) end
	if not walking and self.story and self.story.close then self.story:close() end
	-- (27/12, two real players tried) a thief was asking for his Ryō when the other one said yes: his page stayed over the choice
	-- of the fighters and the first seconds of the fight, and took 1, 2 and 3
	if not self.active and self.racketPanel and self.racketPanel.shown and self.racketPanel:shown() then self.racketPanel:hide() end
	self:showHud()
	pcall(function()
		-- (DESIGN 18/12) on a phone the ink menu sits where the thumbstick is:
		-- while it is open the walk waits (the scroll closes it); (24/12) and with a
		-- pad, whose stick goes from row to row
		-- (26/12, V6) and with keys too once the lens is the menu's: to walk closes it
		local inkMenu=self.menuOpen==true and self.ink~=nil and (self:input()~="keys" or self.ink.menu4~=nil)
		if walking and not panel and not inkMenu then self.controls:Enable() else self.controls:Disable() end
	end)
	-- (19/11, OUTILLEUR's two-player test: a TALK bubble over a street duel)
	-- the village's prompts (TALK, the dummy, the market, CHALLENGE) only
	-- while he walks it, nothing over a duel, the board or a panel
	-- (27/12) nor while a thief bars his way: E beside a master or the market opened over his page
	pcall(function() PPS.Enabled=walking and not panel and not self:waiting() and not self:barred() and not (self.model and self.model:holds()) and not (self.menuOpen==true and self.ink~=nil and self.ink.menu4~=nil) end)
	if walking and not self:menuHolds() then
		local camera=workspace.CurrentCamera
		local character=Players.LocalPlayer.Character
		local hum=character and character:FindFirstChildOfClass("Humanoid")
		if camera.CameraType~=Enum.CameraType.Custom then camera.CameraType=Enum.CameraType.Custom end
		if hum and camera.CameraSubject~=hum then camera.CameraSubject=hum end
		camera.FieldOfView=70
		Hub.walkLens(Players.LocalPlayer)
	end
end
-- (23/12, the playtest, F148: in the streets he took a third of the screen and
-- hid where he was going) The walk opens with the lens this far behind him; the
-- wheel does the rest (build.py's limits come back at once). Once a session: his
-- own distance is his.
Hub.LENS=18
function Hub.walkLens(player)
	if Hub.lensSet or not player then return end
	Hub.lensSet=true
	pcall(function()
		local near,far=player.CameraMinZoomDistance,player.CameraMaxZoomDistance
		player.CameraMaxZoomDistance=math.max(Hub.LENS,near)
		player.CameraMinZoomDistance=math.min(Hub.LENS,far)
		task.delay(.4,function() player.CameraMinZoomDistance=near;player.CameraMaxZoomDistance=far end)
	end)
end
-- (DESIGN 27/11, passe commune 4) Where the goal and the minimap sit: the
-- menu open, the full stack (Client/HubLayout); closed, the goal's flash under
-- the thin bar and the small minimap top right.
function Hub:placeTop()
	local L=self.lay
	if not L then return end
	local open=self.menuOpen==true
	local g=if open or not L.flash then L.goal else L.flash
	self.goal.Position=UDim2.fromOffset(math.floor(g.x+.5),math.floor(g.y+.5))
	self.goal.Size=UDim2.fromOffset(g.w/L.scale,g.h/L.scale)
	local m=if open or not L.mapSmall then L.map else L.mapSmall
	self.mapRoom=m~=nil
	if self:inked() and L.ink then
		-- (version 2) the round map inside its ink ring, menu open or not
		self.mapRoom=true
		if self.map then pcall(self.map.inkStyle,self.map,true,self.ink.chakra);self.map:placeRound(L.ink.map) end
		return
	end
	if self.map then pcall(self.map.inkStyle,self.map,false) end
	if self.map and m then self.map:place(m.x,m.y,m.scale or L.scale) end
	if self.mapButton then self.mapButton.Visible=open and L.map==nil end
end
-- (DESIGN 18/12) the ink HUD runs the village; the way in keeps the boxes
function Hub:inked()
	return self.ink~=nil and not Hub.inIntro()
end
function Hub:toggleMenu(on)
	if on==nil then on=not self.menuOpen end
	-- (27/12, the way in played whole, tests/FirstSteps) N in the forest showed nothing, and the menu came up by itself later
	if on and (Hub.inIntro() or self:waiting()) then on=false end
	self.menuOpen=on==true
	-- (DESIGN 25/12) what the menu's pages show is cut while he reads it
	if self.menuOpen and self.ink and self.ink.menu4 then pcall(function() require(script.Parent.Dressing).warm() end) end
	self:placeTop()
	self:showHud()
	if self.ink then self:apply() end
	if self.ink and self.ink.menu4 then pcall(self.refreshMarkers,self) end
end
-- (pure) Where he is, for what the village tells him (Client/Say): his walk, a page over it, or a duel and its end.
function Hub.stage(walks:any,page:any):string return if not walks then "duel" elseif page then "page" else "village" end
-- (pure, 27/12, the DESIGN's run: « SHIFT RUN • SPACE TWICE: LEAP » over every page of the way in) Whether the line of the keys
-- shows: under no page; with his pages on (`told`), the way in says them one at a time (Client/ForestIntro).
function Hub.keysLine(w:any):boolean
	return (w.walking and not w.touch and not w.panel and ((w.intro and not w.told) or (w.menu and not w.inked))) and true or false
end
-- What of the HUD shows (no controls, no camera: Hub:refreshHud calls it
-- four times a second).
function Hub:showHud()
	local walking=self.active and not self.board
	local thief=self.racketPanel and self.racketPanel.leaf
	local model=self.model
	local panel=self.panelOpen or (thief and thief.holds and thief:holds()) or (model and model:holds()) or false
	local touch=self.lay~=nil and self.lay.touch
	-- (a phone's card takes the top row: the place box and the shop step aside)
	local talking=self.card.Visible and self.lay~=nil and self.lay.card.overTop==true
	-- (26/11, seen in the game: the shop, the duels, the map and
	-- « CHOOSE YOUR INSPIRATION » over the forest, before he even has a ninja)
	-- the way in (NinjaIntro, Client/ForestIntro) shows the way and the keys only
	local intro=false
	pcall(function() intro=Players.LocalPlayer:GetAttribute("NinjaIntro")~=nil end)
	local village=walking and not intro
	-- (DESIGN 27/11, passe commune 4) the boxes behind the menu; the thin bar
	-- otherwise; the goal while the menu is open or for a few seconds when new
	local menu=self.menuOpen==true
	local inked=self.ink~=nil and not intro
	-- (23/12, the playtest: the round map beside its ring from the gate on,
	-- until the menu was opened once) the way in done, the HUD takes its places
	if self.inkedLast~=inked then self.inkedLast=inked;self:placeTop() end
	self.hud.Visible=village and not talking and menu and not inked;
	local told=false
	pcall(function() told=require(script.Parent.Say).on() end)
	self.keys.Visible=Hub.keysLine({walking=walking,touch=touch,panel=panel,intro=intro,told=told,menu=menu,inked=inked})
	self.bar.Visible=village and not talking and not panel and not menu and not inked
	self.goal.Visible=village and self.goalHead.Text~="" and not self.card.Visible and (menu or intro or os.clock()<(self.goalUntil or 0)) and not inked
	if self.ink then
		-- (23/12, drawn, tools/ui: the scroll and its dot through his words) a master who
		-- talks has the screen: the map, the scroll and the goal wait
		local heard=talking or (self.card.Visible and inked) or self.gainLoud==true
		pcall(self.ink.show,self.ink,{village=village and inked,talking=heard,panel=panel,menu=menu,busy=Hub.soloOn(),goal=if model and model:asks() then "" else self.goalHead.Text,map=self.mapRoom~=false and self.map~=nil})
		if self.street then self.street:setWalking(village and inked and not heard and not panel and not menu) end
	end
	pcall(function() local Say=require(script.Parent.Say);Say.loud=self.gainLoud==true;Say.stage(Hub.stage(self.active,self.board or panel or menu),self.phase=="Duel") end)
	-- (31/12) the players' chat, while he walks and nothing else has the screen (Client/VillageChat)
	pcall(function()
		local night=self.ui.waitNight
		require(script.Parent.VillageChat).follow({walking=walking,panel=panel,menu=menu,intro=intro,busy=self.gainLoud==true or self.card.Visible or Hub.soloOn(),clean=self.ui.cleanHidden~=nil and self.ui.cleanHidden~=false,
			night=night~=nil and night.Visible==true,touch=touch==true})
	end)
	self.runButton.Visible=walking and touch and not panel and not self.gainLoud and not (self.menuOpen==true and self.ink~=nil and self.ink.menu4~=nil)
	self.shopBox.Visible=village and not talking and menu and self.kits~=nil and self.ui.shopPanel~=nil and not inked
	if self.map then self.map:setVisible(village and not talking and not self.gainLoud and not (inked and self.card.Visible) and not panel and self.mapRoom~=false and not (menu and self.ink~=nil and self.ink.menu4~=nil)) end
	local c8=self.kits and self.kits.challenges8
	self.eightButton.Text=if c8 then string.format("THE 8   %d / %d BEATEN",c8.count or 0,c8.need or 8) else "THE 8"
end
-- (DESIGN 23/11) A thug's racket on screen (the DEV calls it with his r,
-- see Client/RacketPanel's contract); nil closes it.
function Hub:racket(r)
	if not self.racketPanel then return end
	if r then
		-- (27/12) a page opened in the half second before the server knew of it goes: he bars his way
		self:hideCard();self:closeAll();if self.menuOpen then self:toggleMenu(false) end
		if self.model then self.model:hide() end
		self.racketPanel:show(r)
	else self.racketPanel:hide() end
	self.barredLast=self:barred()
	self:apply()
end
-- (27/12) A thief bars his way, or one of the three at the gate speaks to him: 1, 2, 3 (□, ○, △) are the answers, not blows;
-- the map, the goal and the scroll wait behind the DESIGN's pages (Client/RacketInk, Client/ModelInk). He can still walk off.
function Hub:barred():boolean
	local p,m=self.racketPanel,self.model
	return (p~=nil and p.shown~=nil and p:shown()==true) or (m and m:shown()==true) or false
end
-- (27/12, the DESIGN's « choix-maitre ») Which one he wants to be like: the page that takes the place of a first master's card
-- while his screens are on (Client/PageKit). Made when he has to choose, or when his first duel is asked.
function Hub:modelPage()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if not on then return nil end
	if self.model==nil then
		local function where(id)
			local village=workspace:FindFirstChild("NinjaDuelHub")
			local holder=village and village:FindFirstChild("Masters")
			return holder and holder:FindFirstChild(id) or nil
		end
		local ok,page=pcall(function() return require(script.Parent.ModelInk).new({
			order=function()
				local ids={}
				for id in HubMap.Welcome do table.insert(ids,id) end
				table.sort(ids,function(a,b) return HubMap.Welcome[a].at.X<HubMap.Welcome[b].at.X end)
				return ids
			end,
			model=where,
			card=function(id) return self:cardActions(id) end,
			says=function(id) return self:words(id) end,
			act=function(id,which) self.cardId=id;self.actions=self:cardActions(id);self:press(which);self.cardId=nil;self.actions=nil end,
			wants=function() return self.kits~=nil and self.kits.state=="ready" and self.kits.needStarter==true end,
			free=function() return self:quiet() end,
			place=function(id) local spot=if id=="Proctor" then HubMap.Proctor else HubMap.Masters[id];return spot and spot.place or nil end,
			later=#Masters.Kits-#Masters.Starters,
			changed=function() self:modelChanged() end,
		}) end)
		if not ok then warn("[NinjaDuel] ModelInk: "..tostring(page)) end
		self.model=ok and page or false
	end
	return self.model or nil
end
-- Nothing of the village is open, nobody speaks: one of the three may.
function Hub:quiet():boolean
	if self:waiting() or not self.active or self.board or self.menuOpen==true or self.gainLoud==true or Hub.inIntro() then return false end
	if self:anyPanel() or self.card.Visible then return false end
	local thief=self.racketPanel
	if thief and thief.shown and thief:shown() then return false end
	local said=false
	pcall(function() said=require(script.Parent.TalkInk).on() end)
	return not said
end
function Hub:modelChanged()
	self:showHud()
	pcall(self.refreshMarkers,self)
	pcall(function() PPS.Enabled=self.active==true and not self:waiting() and not self.board and not self:anyPanel() and not self:barred() and not (self.model and self.model:holds()) end)
end
-- The week's tournament: its tab of the page DUELS.
function Hub:openCup()
	if Hub.inIntro() then return end
	if self.ui.duelBoard and self.ui.duelBoard:shown() then self.ui.duelBoard:hide() end
	self:openBoard("cup")
end
function Hub:openRanks()
	if Hub.inIntro() then return end
	-- (23/12) the duels page's fourth tab: his rank and the tables
	if self.ui.duelBoard then
		if self.ui.duelBoard:shown() then self.ui.duelBoard:hide() end
		self:openBoard("ranks")
		return
	end
	self:closePanels()
	self:hideCard()
	if self.ui.leaderboard then self.ui.leaderboard.onHide=function() self:apply() end end
	if self.ui.showLeaderboard then self.ui:showLeaderboard() end
	self:apply()
end
-- (27/11, the OUTILLEUR's human robot: B in the forest opened the board,
-- and ENTER THE STAGE there chose a starter before the gate) The way in
-- (NinjaIntro, Client/ForestIntro): no board, no shop, no menu of the
-- village until he walks out of it.
function Hub.inIntro()
	local intro=false
	pcall(function() intro=Players.LocalPlayer:GetAttribute("NinjaIntro")~=nil end)
	return intro
end
-- (27/11, the human robot: DUELS, SHOP, RANKS and THE 8 stayed
-- clickable beside an open menu, three of them open at once) One menu at a
-- time: opening one closes the others (the board, the pages, the big map).
function Hub:closePanels()
	local ui=self.ui
	for _,p in {ui.treePanel,ui.shopPanel,ui.outfitPanel,ui.leaderboard,ui.settings,self.eight,ui.duelBoard} do
		if p then pcall(function() if p:shown() then p:hide() end end) end
	end
	if self.map then pcall(function() if self.map:shown() then self.map:closeBigMap() end end) end
	if self.board then self.board=false end
end
-- Those, and the pages that are not of the menus.
function Hub:closeAll()
	self:closePanels()
	for _,name in {"dojo","dressing","cupEntry","wardrobe"} do
		local p=self.ui[name]
		-- (`close` is the button of some of them)
		if p and p:shown() then p.onHide=nil;pcall(if type(p.close)=="function" then p.close else p.hide,p) end
	end
end
function Hub:openBoard(tab)
	if Hub.inIntro() or self:waiting() then return end
	-- (23/12, F83–F88) the page of duels over the village; the old roster only
	-- where the page could not be built
	local page=self.ui.duelBoard
	if page then
		if page:shown() then page:hide() return end
		self:closePanels();self:hideCard()
		page:show(self.kits,tab);self:apply()
		return
	end
	self:closePanels()
	self.board=true;self:hideCard();self:apply()
	if self.ui.lastLobby then self.ui:render(self.ui.lastLobby) end
end
function Hub:closeBoard()
	self.board=false;self:apply()
	if self.ui.lastLobby then self.ui:render(self.ui.lastLobby) end
end

-- ------------------------------------------------------------------ the walk
function Hub:jumpRequest()
	if not self.active or self.board then return end
	self.move:jump()
end
-- (27/11, the OUTILLEUR's human robot: « après l'intro, on peut ressortir par
-- la porte dans la forêt, où la mini-carte est vide ») The forest is the way
-- in only: once he is in the village with the way in done, the great gate's
-- opening is closed behind him, on this screen (his body is his to move),
-- across the forest's width between the village's edge and the forest.
-- (pure) The wall: its centre (relative to HubMap.Origin) and its size.
function Hub.gateWall(map)
	local F=map.Forest
	local z=(map.MaxZ+F.z0)/2
	return Vector3.new((F.x0+F.x1)/2,30,z),Vector3.new(F.x1-F.x0,80,math.max(2,F.z0-map.MaxZ))
end
function Hub:closeGate(root)
	-- (the way in set after his body came into the village, on joining: the
	-- gate opens again for it)
	if Hub.inIntro() then
		if self.gateClosed then self.gateClosed:Destroy();self.gateClosed=nil end
		return
	end
	if self.gateClosed or not root then return end
	local rel=root.Position-HubMap.Origin
	if not HubMap.inside(rel) then return end
	local at,size=Hub.gateWall(HubMap)
	local wall=Instance.new("Part")
	wall.Name="NinjaGateClosed";wall.Anchored=true;wall.CanCollide=true;wall.CanQuery=false;wall.CanTouch=false
	wall.Transparency=1;wall.CastShadow=false;wall.Size=size;wall.CFrame=CFrame.new(HubMap.Origin+at)
	wall.Parent=workspace
	self.gateClosed=wall
end
-- (23/12, seen in Studio) a race, the kunai targets, then the card of their end: the top of
-- the screen is theirs. The street's name, the goal and what he gained wait for them.
function Hub.soloOn():boolean
	return Players.LocalPlayer:GetAttribute("NinjaSolo")~=nil or SoloView.cardUp()
end
function Hub:step(dt)
	-- (in his own duel too: it may be fought at a master's home)
	self.asideClock=(self.asideClock or 0)+dt
	if self.asideClock>.25 then self.asideClock=0;pcall(self.stepAside,self) end
	WorldWords.cover(self:covered())
	if not self.active then return end
	-- (his page comes, and goes, by itself: the signs of the street with it)
	local barred=self:barred()
	if self:anyPanel()~=self.panelOpen or barred~=(self.barredLast==true) then self.barredLast=barred;self:apply() end
	if self.gains then
		pcall(self.gains.step,self.gains,not self.board and not self.panelOpen and not self.menuOpen and not self.card.Visible and not Hub.inIntro() and not Hub.soloOn()
			and not (self.racketPanel and self.racketPanel.shown and self.racketPanel:shown()))
	end
	local character=Players.LocalPlayer.Character
	pcall(self.closeGate,self,character and character:FindFirstChild("HumanoidRootPart"))
	-- (DESIGN 21/11) the minimap follows him
	if self.map and self.map.mini.Visible then
		local root=character and character:FindFirstChild("HumanoidRootPart")
		local camera=workspace.CurrentCamera
		if root then self.map:update(root.Position,camera and camera.CFrame.LookVector) end
	end
	local hum=character and character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if not self.board then
		local camera=workspace.CurrentCamera
		if camera.CameraSubject~=hum then if not self:menuHolds() then camera.CameraType=Enum.CameraType.Custom end;camera.CameraSubject=hum end
	end
	pcall(self.intro.step,self.intro,dt)
	-- The walk (Client/HubMove): the run, the second jump, the fall to the gate.
	local root,ended=self.move:step(dt)
	if ended then self:paintRun() end
	if not root then return end
	pcall(self.stepTalk,self,dt,hum,root)
	pcall(self.encounter.step,self.encounter,dt,hum,root)
	pcall(self.sight.step,self.sight,dt,character,character:FindFirstChild("Head"))
	local model=if self.model then self.model elseif self.model==nil and self.kits and self.kits.needStarter then self:modelPage() else nil
	if model then pcall(model.walk,model,root) end
	-- The card closes when he walks away from the master.
	if self.cardId and self.cardAt and (root.Position-self.cardAt).Magnitude>26 then self:hideCard() end
	-- (DEC-041) the first three inspirations in their moods, when he is near
	self.moodClock=(self.moodClock or 0)+dt
	self:moods(root.Position)
	self.clock=(self.clock or 0)+dt
	if self.clock>.25 then
		self.clock=0
		-- The masters arrive after the village (their portraits first): the
		-- masters, the proctor, the training dummy and the market.
		local count,want=0,3
		for _ in self.markers do count+=1 end
		for _ in HubMap.Masters do want+=1 end
		if count<want then self:refreshMarkers()
		elseif self.homes and next(self.homes) and not (self.kits and self.kits.needStarter) then
			-- (the gate's three go home once he is far: `welcome`)
			local village=workspace:FindFirstChild("NinjaDuelHub")
			local holder=village and village:FindFirstChild("Masters")
			if holder then self:welcome(holder) end
		end
		self:refreshHud(root.Position)
		for _,marker in self.markers do
			if marker.model and marker.model.Parent and marker.distance then
				local at=marker.model:GetPivot().Position
				marker.distance.Text=string.format("%d m",math.floor((at-root.Position).Magnitude/3.5+.5))
			end
		end
	end
end

-- ------------------------------------------------------------------ guidance
function Hub:status(id)
	return MastersView.status(self.kits,id)
end
function Hub:refreshHud(position)
	local K,P=self.K,self.K.palette
	-- (31/12) he was looking for one of them, and here he is
	if self.sought and position then
		local id=self.sought.id
		local spot=self.kits and self.kits.needStarter and HubMap.Welcome[id] or HubMap.Masters[id]
		if spot and ((HubMap.Origin+spot.at-position)*Vector3.new(1,0,1)).Magnitude<Hub.HERE_AT then self:found() end
	end
	if position then
		local place=HubMap.placeAt(position)
		self.placeLabel.Text="KONOHA  •  "..(place and place.name or "")
	elseif self.placeLabel.Text=="" then self.placeLabel.Text="KONOHA"
	end
	local kits=self.kits
	local kitLine="EVERY KIT IS OPEN"
	if kits and kits.state=="ready" then
		local selected=kits.selected
		if selected and kits.owned[selected] then
			-- (23/12: « YOUR KIT: … • » left its dot at the line's end on a phone) under DUELS
			kitLine=string.format("As %s, level %d",nameOf(selected),Masters.level(kits.mastery and kits.mastery[selected] or 0))
		else
			kitLine="NO KIT YET"
		end
	elseif kits and kits.state~="ready" then
		kitLine="YOUR KITS ARE ON THEIR WAY…"
	end
	-- (14/11) The goal: a head and where to go (Shared/MastersView.goal).
	local goal=MastersView.goal(kits)
	-- (24/12) the next one on his ladder stands in a street: which one
	local at=goal.rival and self.rivalAt and self.rivalAt(goal.rival)
	local street=at and HubMap.placeAt(at)
	if street and street.name then goal.items={"WAITS FOR YOU  •  "..Text.upper(street.name)};goal.sub=goal.items[1] end
	self.kitLabel.Text=kitLine
	self.ryoLabel.Text=tostring(kits and kits.ryo or 0)
	self.goalSubText=goal.sub
	-- (passe commune 4) a new goal: big for five seconds, then in the bar
	if goal.head~=self.goalHead.Text and goal.head~="" then self.goalUntil=os.clock()+5 end
	self.goalHead.Text=goal.head
	self.goalSub.Text=if self.lay and self.lay.goal.stack then table.concat(goal.items,"\n") else goal.sub
	self:invitation()
	local input=self:input()
	self.barText.Text=Hub.barText(kits and kits.ryo or 0,goal.head,input)
	self.menuButton.Text=if input=="pad" then "MENU  ↓" elseif input=="touch" then "MENU" else "MENU  N"
	self:showHud()
	self.keys.Text=Hub.keysText(input,Hub.inIntro())
	if self.ink then pcall(self.fillInk,self,goal,kitLine,input,position) end
	-- (DESIGN 19/12, passe 5) the round map rings the place the goal points at
	if self.ink and self.map and self.map.setGoal then
		pcall(function() self.map:setGoal(self.sought and self.sought.spot or require(script.Parent.MiniMap).goalSpot(kits)) end)
	end
	self.closeCard.Text=if input=="pad" then "LATER  ("..Controls.face("B")..")" else "LATER"
end

-- (DESIGN 18/12, version 2) The ink HUD's words, its chakra, a new goal
-- announced on the band, the district's name when he enters it.
function Hub:fillInk(goal,kitLine,input,position)
	local ink,I=self.ink,self.Ink
	local player=Players.LocalPlayer
	ink:paint(player and player:GetAttribute("NinjaNature"))
	if self.map then pcall(self.map.inkStyle,self.map,not Hub.inIntro(),ink.chakra) end
	local kits=self.kits
	local c8=kits and kits.challenges8
	local states=I.eightStates(c8,I.ORDER)
	local targets={}
	for _,kit in I.ORDER do if states[kit]=="target" then table.insert(targets,kit) end end
	local nextName=if #targets==1 then KitTexts.name(targets[1]) else nil
	local place=nil
	if position then
		local p=HubMap.placeAt(position)
		place=p and p.name
	end
	place=place or self.inkPlace
	self.inkPlace=place
	local sub=Hub.goalLine(goal)
	ink:fill({
		-- (DESIGN 25/12) who waits, for the menu's portrait (Client/PageMenu)
		rival=goal.rival,rivalBody=goal.rival and self.rivalBody and self.rivalBody(goal.rival) or nil,
		head=goal.head,sub=sub,ryo=kits and kits.ryo or 0,place=place and Hub.title(place) or "Konoha",
		duelsLine=kitLine,
		treeLine=Hub.treeLine(kits),
		cupLine=Hub.cupLine(kits),
		rank=if kits and type(kits.ranked)=="table" then kits.ranked.rank else nil,
		eightCount=string.format("%d / %d",(c8 and c8.count) or 0,(c8 and c8.need) or 8),
		eightLine=if nextName then "Next: "..nextName else (if ((c8 and c8.count) or 0)==0 then "Next: one of the three, at the gate" else ""),
		eight=states,
		closeHint=if input=="pad" then Controls.face("B").." to close" elseif input=="touch" then "Tap the scroll to close" else "N to close",
		menuKey=if input=="pad" then "↓" else "N",
	})
	-- a new goal: the band, five seconds
	-- (not behind a page: the arrival's goal waits for the creation to close)
	-- (23/12) nor over a level or a rank he has just gained: after it
	if goal.head~="" and goal.head~=self.inkGoal and not Hub.inIntro() and not self:anyPanel() and not (self.gains and self.gains:loud()) and not (self.model and (self.model:asks() or self.model:holds())) then
		self.inkGoal=goal.head
		ink:announce(nil,goal.head,sub,5)
	end
	if place and not Hub.inIntro() then ink:showPlace(place) end
end
-- (pure, 23/12) The line under the goal, as much of it as fits. A long one was
-- dropped whole: « YOUR FIRST DUEL » said neither with whom nor where, and the
-- thief's hunt hid his place. All of it, else its first item, else who.
Hub.SUB=48
function Hub.goalLine(goal)
	local function fits(t) return type(t)=="string" and t~="" and (utf8.len(t) or #t)<=Hub.SUB end
	if type(goal)~="table" then return nil end
	if fits(goal.sub) then return goal.sub end
	local first=type(goal.items)=="table" and goal.items[1] or nil
	if fits(first) then return first end
	local who=type(first)=="string" and string.match(first,"^(.-)%s+•") or nil
	return if fits(who) then who else nil
end
-- (pure) A district's name in sentence case for the map's caption
-- (« MAIN STREET » reads « Main street »; the cut titles stay in capitals).
function Hub.title(t)
	if type(t)~="string" or t=="" then return t end
	local lower=string.lower(t)
	return Text.upper(string.sub(lower,1,1))..string.sub(lower,2)
end
-- (pure, 24/12) The tournament's row of the menu: where he stands this week.
function Hub.cupLine(kits)
	local kind=MastersView.week(kits)
	if kind=="final" then return "The Ōtsutsuki is waiting for you" end
	if kind=="free" then return "Won. A new one on Sunday evening" end
	local exam=type(kits)=="table" and type(kits.exam)=="table" and kits.exam or nil
	if exam and exam.open then return "Its best three until Sunday evening" end
	return "Three duels, then the Ōtsutsuki"
end
-- (pure, passe commune 4) The thin bar's line: the Ryō, the next target; with
-- keys, how to clear the screen.
function Hub.barText(ryo,head,input)
	local parts={string.format("RYŌ <font color=\"#F0786E\">%d</font>",tonumber(ryo) or 0)}
	if head and head~="" then table.insert(parts,"NEXT: "..Text.upper(head)) end
	if input=="keys" then table.insert(parts,"H HIDE") end
	return table.concat(parts,"   •   ")
end
-- (pure) The keys' banner: in the way in (the forest), no shop, no duels.
function Hub.keysText(input,intro)
	-- (24/12: in the pad in hand's own names, as the duel's: × twice, □, △ on a
	-- PlayStation)
	if input=="pad" then
		return Controls.padText(if intro then "L3 RUN  •  × TWICE: LEAP  •  □ TALK" else "L3 RUN  •  × TWICE: LEAP  •  □ TALK  •  R1 JUTSU  •  ↑ DUELS  •  ↓ MENU")
	end
	return if intro then "SHIFT RUN  •  SPACE TWICE: LEAP  •  E TALK" else "SHIFT RUN  •  SPACE TWICE: LEAP  •  E TALK  •  B DUELS  •  N MENU  •  H HIDE"
end
local TAG={open={"",nil},loading={"…",nil},starter={"START HERE","gold"},starterLocked={"LATER","muted"},
	owned={"YOUR KIT","paper"},master={"READY FOR YOU","gold"},locked={"LOCKED","muted"}}
function Hub:marker(model,id,title,place)
	local K,P=self.K,self.K.palette
	local head=model:FindFirstChild("Head",true) or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
	if not head then return nil end
	local gui=Instance.new("BillboardGui")
	gui.Name="NinjaHubMarker";gui.Adornee=head;gui.Size=UDim2.fromOffset(220,74)
	-- (23/12, seen in Studio: from afar the words slid down over his face) the words
	-- stand on a point over his hair: their foot is there, near or far
	gui.StudsOffset=Vector3.new(0,1.7,0);gui.SizeOffset=Vector2.new(0,.5)
	gui.LightInfluence=0;gui.MaxDistance=1000;gui.ResetOnSpawn=false
	gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
	local name=K.text(gui,title,UDim2.fromOffset(0,0),UDim2.fromOffset(220,30),26,P.paper,K.TITLE_FONT,Enum.TextXAlignment.Center)
	K.create("UIStroke",name,{Color=P.ink,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	local tag=K.text(gui,"",UDim2.fromOffset(0,30),UDim2.fromOffset(220,20),15,P.gold,K.TITLE_FONT,Enum.TextXAlignment.Center)
	K.create("UIStroke",tag,{Color=P.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	local distance=K.text(gui,"",UDim2.fromOffset(0,50),UDim2.fromOffset(220,18),13,P.muted,K.BODY_FONT,Enum.TextXAlignment.Center)
	-- (DESIGN 26/12, V7, behind the switch) what is read in the street is in the reading letters
	local ink=require(script.Parent.PageKit).enabled()
	if ink then
		local I=require(script.Parent.Ink)
		name.FontFace=I.FONT.strong;name.TextSize=20;name.TextColor3=I.C.ivory;name.Text=require(script.Parent.PageMenu).words(title)
		tag.FontFace=I.FONT.half;tag.TextSize=15;distance.FontFace=I.FONT.half;distance.TextColor3=I.C.haze
	end
	return {gui=gui,model=model,id=id,name=name,tag=tag,distance=distance,place=place,ink=ink}
end
-- (27/12, the DESIGN's « choix-maitre-arrivee ») The three at the gate: their name alone, on a stroke of night. `small`: a phone.
Hub.GATE={{letter=14.2,more=70,h=50,size=20,base=33},{letter=9.8,more=40,h=30,size=13.5,base=20}}
function Hub.gateName(marker,on,small)
	local as=if not on then "street" elseif small then "small" else "wide"
	if (marker.as or "street")==as then return end
	marker.as=as
	local I=require(script.Parent.Ink)
	if not marker.stroke then marker.stroke=I.draw(marker.gui,"stroke",I.C.night,{Name="Stroke",ImageTransparency=.05,ZIndex=0}) end
	marker.stroke.Visible=on;marker.tag.Visible=not on;marker.distance.Visible=not on
	local line=marker.name:FindFirstChildOfClass("UIStroke");if line then line.Enabled=not on end
	if on then
		local q=Hub.GATE[if small then 2 else 1]
		local w=(utf8.len(marker.name.Text) or #marker.name.Text)*q.letter+q.more
		local z=q.size*1.21
		marker.gui.Size=UDim2.fromOffset(w,q.h);marker.stroke.Size=UDim2.fromOffset(w,q.h)
		marker.name.TextSize=z;marker.name.Size=UDim2.fromOffset(w*.86,z);marker.name.Position=UDim2.fromOffset(0,q.base-z*.8)
	else
		marker.gui.Size=UDim2.fromOffset(220,74)
		marker.name.TextSize=20;marker.name.Size=UDim2.fromOffset(220,30);marker.name.Position=UDim2.fromOffset(0,0)
	end
end
-- (DEC-041, user 14/11: « tu vas vraiment les rencontrer avec ton personnage
-- […] ensemble près de la porte ») A new player meets the three first
-- inspirations together just inside the gate (HubMap.Welcome); once he has
-- chosen, they are back home. On his screen only: the models move here, their
-- server prompt sleeps and a prompt of this screen takes its place (a prompt
-- the server still places at home could not be reached at the gate).
-- (23/12, seen in Studio: « HE'S MY INSPIRATION », and he was gone from the
-- street while his card still said « I'm watching ») The three at the gate go home
-- when nobody looks: no card of his open, and he is far, or behind the curtain of
-- a duel.
Hub.WELCOME_LEAVE=70 -- studs
-- (pure) `want`: a new player still has to choose; `talking`: his card is open.
function Hub.welcomeOver(want,talking,active,distance)
	if want or talking then return false end
	return not active or distance==nil or distance>Hub.WELCOME_LEAVE
end
-- (27/12) A master whose place is being fought on steps aside while it lasts (he was in the ring and beside it at once), on this
-- screen only: moved out of sight, the pages still find his body. Not one who waits for a new player at the gate, nor the
-- one who is speaking to him. (Server/Hub.stepOut: the server took him away from everybody.)
Hub.ASIDE=Vector3.new(0,-220,0)
function Hub:stepAside()
	local folder=workspace:FindFirstChild("NinjaDuelHub")
	local holder=folder and folder:FindFirstChild("Masters")
	if not holder then return end
	self.aside=self.aside or {}
	local waited=self.kits~=nil and self.kits.needStarter==true
	for id,spot in HubMap.Masters do
		local model=holder:FindFirstChild(id)
		if not model or model:GetAttribute("NinjaMaster")~=id then self.aside[id]=nil;continue end
		local ring=spot.duel~=nil and folder:FindFirstChild("DuelRing_"..tostring(spot.duel.key or id))~=nil
		local stays=(self.homes~=nil and self.homes[id]~=nil) or (waited and HubMap.Welcome[id]~=nil) or self.cardId==id
		local was=self.aside[id]
		-- (another body in his place: it came at home)
		if was and was.model~=model then was=nil;self.aside[id]=nil end
		if ring and not was and not stays then
			self.aside[id]={model=model,pivot=model:GetPivot()}
			model:PivotTo(model:GetPivot()+Hub.ASIDE)
		elseif was and (not ring or stays) then self:bringBack(id) end
	end
end
function Hub:bringBack(id)
	local was=self.aside and self.aside[id]
	if not was then return end
	self.aside[id]=nil
	if was.model.Parent then was.model:PivotTo(was.pivot) end
end
function Hub:welcome(holder)
	local character=Players.LocalPlayer.Character
	local mine=character and character:FindFirstChild("HumanoidRootPart")
	local want=self.kits~=nil and self.kits.state=="ready" and self.kits.needStarter==true
	self.homes=self.homes or {}
	for id,spot in HubMap.Welcome do
		local model=holder:FindFirstChild(id)
		local root=model and (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart"))
		if model and root and model:GetAttribute("NinjaMaster")==id then
			local entry=self.homes[id]
			if want and not entry then
				self:bringBack(id)
				entry={pivot=model:GetPivot()}
				self.homes[id]=entry
				local at=HubMap.Origin+spot.at+Vector3.new(0,3,0)
				local target=CFrame.lookAt(at,at+Vector3.new(spot.face.X,0,spot.face.Z))
				model:PivotTo(target*root.CFrame:Inverse()*model:GetPivot())
				local server=model:FindFirstChild("Talk",true)
				if server then server.Enabled=false end
				local prompt=Instance.new("ProximityPrompt")
				prompt.Name="WelcomeTalk";prompt.ActionText="TALK";prompt.ObjectText=(Inspirations.of(id) or {}).title or ""
				prompt.HoldDuration=0;prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false
				prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
				prompt:SetAttribute("NinjaMaster",id)
				prompt.Parent=root
				entry.prompt=prompt
			elseif entry and Hub.welcomeOver(want,self.cardId==id or (self.model and self.model:holds() and self.model.id==id) or false,self.active,mine and (mine.Position-root.Position).Magnitude) then
				if entry.prompt then entry.prompt:Destroy() end
				local server=model:FindFirstChild("Talk",true)
				if server then server.Enabled=true end
				HubMoods.clear(model)
				model:PivotTo(entry.pivot)
				self.homes[id]=nil
			end
		end
	end
end
-- The three's moods (Client/HubMoods): while they wait for a new player at
-- the gate, within sight of him.
function Hub:moods(position)
	if not self.homes then return end
	local folder=workspace:FindFirstChild("NinjaDuelHub")
	local holder=folder and folder:FindFirstChild("Masters")
	if not holder then return end
	for id in self.homes do
		local model=holder:FindFirstChild(id)
		if model and (model:GetPivot().Position-position).Magnitude<160 then
			pcall(HubMoods.apply,model,id,self.moodClock+#id)
		end
	end
end
function Hub:refreshMarkers()
	local folder=workspace:FindFirstChild("NinjaDuelHub")
	local holder=folder and folder:FindFirstChild("Masters")
	if not holder then return end
	self:welcome(holder)
	local P=self.K.palette
	for _,model in holder:GetChildren() do
		local id=model:GetAttribute("NinjaMaster")
		local key=id or (model:GetAttribute("NinjaBoard") and "Proctor") or (model:GetAttribute("NinjaTrain") and "Training") or (model:GetAttribute("NinjaMarket") and "Market")
		if key and (not self.markers[key] or self.markers[key].model~=model) then
			if self.markers[key] then self.markers[key].gui:Destroy() end
			local title=if id then nameOf(id) elseif key=="Training" then "TRAINING" elseif key=="Market" then "THE MARKET" else HubMap.Proctor.name or "THE PROCTOR"
			local place=if id then HubMap.Masters[id] and HubMap.Masters[id].place elseif key=="Training" then HubMap.Training.place elseif key=="Market" then HubMap.Market.place else HubMap.Proctor.place
			self.markers[key]=self:marker(model,id,title,place)
			if self.markers[key] then self.markers[key].key=key end
		end
	end
	for key,marker in self.markers do
		if marker then
			marker.gui.Enabled=self.active and not self.board and not self.ui.cleanHidden and not (self.menuOpen==true and self.ink~=nil and self.ink.menu4~=nil) and not (self.tag~=nil and self.tag.speaks(marker.gui.Adornee)) and not (self.model and self.model:holds())
			if marker.id then
				local status=self:status(marker.id)
				local tag=TAG[status] or TAG.locked
				-- (14/11) his first kit taken, its master waits for his first duel
				local first=MastersView.firstDuel(self.kits)==marker.id
				if first then tag={"YOUR FIRST DUEL","gold"} end
				marker.tag.Text=tag[1]
				marker.tag.TextColor3=P[tag[2] or "gold"] or P.gold
				-- What matters now is seen through the walls: a new player's
				-- three masters, a master who teaches him now, the first duel.
				local loud=status=="starter" or status=="master" or first
				marker.gui.AlwaysOnTop=loud
				marker.gui.MaxDistance=if loud then 2000 else 140
			elseif marker.key=="Training" then
				-- seen on the ground only (the masters guide a new player)
				local kit=self:trainingKit()
				marker.tag.Text=if kit then "TRY "..nameOf(kit).."'S KIT" else "YOUR KIT"
				marker.gui.AlwaysOnTop=false;marker.gui.MaxDistance=140
			elseif marker.key=="Market" then
				-- seen in the market's lanes only
				marker.tag.Text="LOOKS FOR RYŌ"
				marker.gui.AlwaysOnTop=false;marker.gui.MaxDistance=120
			else
				marker.tag.Text="DUELS  •  TOURNAMENT"
				-- (14/11, Studio: from the gate the proctor's marker sat on
				-- Naruto's, through the walls) while a new player has a master
				-- to find or a first duel to fight, the proctor stays quiet
				local busy=self.kits~=nil and (self.kits.needStarter==true or MastersView.firstDuel(self.kits)~=nil)
				marker.gui.AlwaysOnTop=not busy;marker.gui.MaxDistance=if busy then 140 else 2000
			end
			if marker.ink then
				if marker.id then Hub.gateName(marker,self.homes~=nil and self.homes[marker.id]~=nil and self.kits~=nil and self.kits.needStarter==true,self.lay~=nil and self.lay.touch==true) end
				-- (31/12: a phrase, not a title: « Ready for you », « Your first duel »)
				marker.tag.Text=require(script.Parent.StreetInk).say(marker.tag.Text)
				marker.tag.TextColor3=require(script.Parent.Ink).C.haze
			end
		end
	end
end

-- ------------------------------------------------------------------ training
-- The kit he trains with at the dummy: his own (owned and chosen), else Lee's
-- (it is Lee's ground: TRY LEE'S KIT, as on Lee's card). nil = his own.
function Hub:trainingKit()
	local kits=self.kits
	local selected=kits and kits.selected
	if selected and kits.owned and kits.owned[selected] then return nil end
	return "Leaf"
end
function Hub:train()
	local kits=self.kits
	if not kits or kits.state~="ready" then return end
	local FirstMinute=require(Shared.FirstMinute)
	local kit=self:trainingKit() or kits.selected
	self:hideCard()
	self.send("Tutorial",{player=kit,bot=FirstMinute.rival(kit) or "Lion",here="Training"})
end

-- ------------------------------------------------------------------ the card
-- (pure) The buttons under the first one, two a row: what else he offers, then
-- LATER; the last one alone takes its whole row.
function Hub.cardButtons(second,third)
	local list={}
	if second then table.insert(list,"second") end
	if third then table.insert(list,"third") end
	table.insert(list,"later")
	local out={}
	-- (23/12, tools/ui --lire: 37 px under a finger) one row stands taller
	local one=#list<=2
	for i,name in list do
		local row,col=math.floor((i-1)/2),(i-1)%2
		out[name]={x=24+col*226,y=284+row*48,w=if i==#list and col==0 then 442 else 216,h=if one then 58 else 43}
	end
	return out
end
function Hub:placeButtons()
	local places=Hub.cardButtons(self.second.Visible,self.third.Visible)
	for name,b in {second=self.second,third=self.third,later=self.closeCard} do
		local p=places[name]
		if p then b.Position=UDim2.fromOffset(p.x,p.y);b.Size=UDim2.fromOffset(p.w,p.h) end
	end
end
-- (pure, 23/12, F29b: the card stood on the two who talk) How far the lens steps
-- to its right (studs), `dist` behind him, so both stand in what the card leaves.
Hub.SHIFT=8
function Hub.talkShift(view,card,dist,fov)
	if not (card and card.beside) then return 0 end
	local studs=2*dist*math.tan(math.rad(fov or 70)/2)/math.max(1,view.Y)
	return math.clamp((view.X-card.x)/2*studs,0,Hub.SHIFT)
end
-- Each frame of the walk: the lens slides aside with the card, and back.
function Hub:stepTalk(dt,hum,root)
	local camera=workspace.CurrentCamera
	local want=if self.card.Visible and self.cardId then Hub.talkShift(camera.ViewportSize,self.lay and self.lay.card,(camera.CFrame.Position-root.Position).Magnitude,camera.FieldOfView) else 0
	local now=self.shift or 0
	now+=(want-now)*math.min(1,dt*7)
	self.shift=now
	if now>.03 then
		local right=camera.CFrame.RightVector*Vector3.new(1,0,1)
		if right.Magnitude>.01 then hum.CameraOffset=root.CFrame:VectorToObjectSpace(right.Unit*now);self.shifted=true end
	elseif self.shifted then
		self.shifted=false;self.shift=0;hum.CameraOffset=Vector3.zero
	end
end
function Hub:showCard(id)
	-- (27/12) the first choice and the first duel have the DESIGN's page; (31/12) so has whoever else he talks to, alone on it
	local page=self:modelPage()
	if self.sought and self.sought.id==id then self:found() end
	if page then
		local a=self.kits and HubMap.Welcome[id] and self:cardActions(id)
		local among=a and (a.kind=="choose" or MastersView.firstDuel(self.kits)==id)
		if among and page:show(id) or page:show(id,true) then return end
	end
	self.cardId=id
	local character=Players.LocalPlayer.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	self.cardAt=root and root.Position
	self:fillCard()
	self.card.Visible=self.active and not self.board
	-- (14/11) While he talks, the goal steps aside (on a laptop or a phone
	-- the card covers its row). With a pad the card's first button takes the
	-- focus: without it no pad could press TAKE HIS KIT.
	self:showHud()
	if self.card.Visible and self:input()=="pad" then
		local target=if self.primary.Visible then self.primary elseif self.second.Visible then self.second else self.closeCard
		task.defer(function() pcall(function() GuiService.SelectedObject=target end) end)
	end
end
function Hub:hideCard()
	self.cardId=nil;self.card.Visible=false;self.actions=nil
	pcall(function()
		local selected=GuiService.SelectedObject
		if selected and selected:IsDescendantOf(self.card) then GuiService.SelectedObject=nil end
	end)
	self:showHud()
end
-- What the three buttons do for this master (Shared/MastersView.card).
function Hub:cardActions(id)
	if id=="Host" then return MastersView.host(self.kits) or {kind="host"} end
	if id=="Proctor" then return MastersView.proctor(self.kits) or {kind="proctor",primary={label="OTHER DUELS",board=true}} end
	return MastersView.card(self.kits,id)
end
-- Who he is, what he says, what he asks (Client/ModelInk, someone alone).
function Hub:words(id)
	local card=self:cardActions(id)
	if id=="Host" then return {name="The Ōtsutsuki",line=card.line or "",note=card.note or ""} end
	local spot=if id=="Proctor" then HubMap.Proctor else HubMap.Masters[id]
	return {name=if id=="Proctor" then HubMap.Proctor.name or "THE PROCTOR" else nameOf(id),line=card.line or (spot and spot.line) or "",note=MastersView.asks(self.kits,id)}
end
-- (31/12) « Show me where he is » (Client/DuelEight): the big map, his place ringed on it; the round one rings it too until he is
-- there. One of the three who wait at the gate for a new player: the gate.
function Hub:showWhere(id)
	if not self.map or Hub.inIntro() or self:waiting() then return end
	local spot=require(script.Parent.MiniMap).homeOf(if self.kits and self.kits.needStarter and HubMap.Welcome[id] then "Gate" else id)
	self.sought=spot and {id=id,spot=spot} or nil
	self.map:seek(spot)
	self.map:openBig()
	self:refreshHud()
end
Hub.HERE_AT=24 -- studs
function Hub:found() if self.sought then self.sought=nil;if self.map then self.map:seek(nil) end end end
Hub.CARD_TAG="INSPIRATION"
function Hub:fillCard()
	self:fillWords()
	if self.cardId then self:placeButtons() end
end
function Hub:fillWords()
	local id=self.cardId
	if not id then return end
	if id=="Proctor" then self:fillProctor() return end
	local spot=HubMap.Masters[id]
	local def=Fighters[id]
	-- the black tag: « NAME · INSPIRATION », the suffix in soft red
	local function tag(suffix) self.cardName.Text=nameOf(id)..(if suffix~="" then ' <font color="#FF9C8A">· '..suffix..'</font>' else "") end
	-- (18/12, seen in Studio: the Avenger said « · INSPIRATION » before the
	-- choice and « · MASTER » the second after; DEC-041: inspirations, not
	-- masters) the same word on every card
	tag(Hub.CARD_TAG)
	self.cardPlace.Text=(if def then KitTexts.tag(id) else "").."  •  "..(spot and spot.place or "")
	self.cardLine.Text="« "..(spot and spot.line or "").." »"
	local a=self:cardActions(id)
	self.actions=a
	-- (23/12, the playtest F53: « one honest fight, right now! », and it was
	-- against another) who he will face is said before he presses
	if a.line then self.cardLine.Text="« "..a.line.." »" end
	-- (DEC-041) a first inspiration, met by the gate: who he is, in a funny
	-- line, and what fighting like him means
	local about=Inspirations.of(id)
	if a.kind=="choose" and about then
		tag("INSPIRATION")
		self.cardPlace.Text="LIVES AT "..(spot and spot.place or "")
		self.cardLine.Text=about.line
		self.cardNote.Text=about.with
		self.primary.Text=a.primary and a.primary.label or ""
		self.primary.Visible=a.primary~=nil
		self.primary.AutoButtonColor=true;self.primary.BackgroundColor3=self.M.red
		for _,pair in {{self.second,a.second},{self.third,a.third}} do
			pair[1].Visible=pair[2]~=nil
			pair[1].Text=pair[2] and pair[2].label or ""
		end
		return
	end
	local owned=self.kits and self.kits.owned and self.kits.owned[id]
	local note=a.note or ""
	if owned and self.kits.mastery then
		local tree=self.kits.trees and self.kits.trees[id]
		note=string.format("LEVEL %d  •  %d POINTS EARNED",Masters.level(self.kits.mastery[id] or 0),tree and tree.points or Masters.points(self.kits.mastery[id] or 0))
		local leads=MastersView.leadsTo(id)
		if #leads>0 then
			local names={}
			for _,other in leads do table.insert(names,nameOf(other)) end
			-- (26/12, a first evening played blind: « show me on THE FATED GENIUS first », and under it « at level 4,
			-- THE FATED GENIUS wants to meet you ») what level 4 opens is his kit to win, not the man
			note..="  •  AT LEVEL "..Masters.levelFor(Masters.Need)..": WIN THE KIT"..(if #names>1 then "S" else "").." OF "..table.concat(names,", ")
		end
	end
	self.cardNote.Text=note
	self.primary.Text=a.primary and a.primary.label or ""
	self.primary.Visible=a.primary~=nil
	self.primary.AutoButtonColor=a.primary~=nil and a.primary.send~=nil
	-- (DA v3) what cannot be pressed yet is grey, not red
	self.primary.BackgroundColor3=if self.primary.AutoButtonColor or (a.primary and a.primary.tree) then self.M.red else Color3.fromRGB(138,124,112)
	for _,pair in {{self.second,a.second},{self.third,a.third}} do
		pair[1].Visible=pair[2]~=nil
		pair[1].Text=pair[2] and pair[2].label or ""
	end
end
-- The proctor's card (the story's exam), in the master's.
function Hub:fillProctor()
	local a=MastersView.proctor(self.kits)
	if not a then self:hideCard() return end
	self.actions=a
	self.cardName.Text=(HubMap.Proctor.name or "THE PROCTOR")..' <font color="#FF9C8A">· '..a.tag..'</font>'
	self.cardPlace.Text=a.place;self.cardLine.Text="« "..a.line.." »";self.cardNote.Text=a.note
	self.primary.Text=a.primary.label;self.primary.Visible=true
	self.primary.AutoButtonColor=true;self.primary.BackgroundColor3=self.M.red
	self.second.Text=a.second.label;self.second.Visible=true;self.third.Visible=false
end
function Hub:press(which)
	local a=self.actions
	local item=a and a[which]
	if not item then return end
	if item.board then self:openBoard() return end
	if item.tree then
		if self:openDojo(item.tree) then self:hideCard() elseif self.ui.treePanel then self.ui.treePanel:show(item.tree,self.kits) end
		return
	end
	if item.send then
		-- (14/11) a duel asked at the master's home is fought there, when the
		-- server finds him there (Matches.villageSite)
		local payload=item.send[2]
		if type(payload)=="table" and Hub.HERE[item.send[1]] then
			payload=table.clone(payload);payload.here=self.cardId
		end
		self:request(item.send[1],payload)
	end
end
-- (21/12) The requests fought at the place of the one he talks to (the try of
-- a kit too: it left for the nearest street, or the stadium).
Hub.HERE={Start=true,First=true,MasterTrial=true,Tutorial=true}
-- The server takes one kit request every .8 s and drops the others without a
-- word: « HE'S MY INSPIRATION » then « YOUR FIRST DUEL » pressed right after
-- did nothing. The second one waits its turn (the last press wins).
Hub.REQUEST_GAP=.9
function Hub.waitFor(last,now) return math.max(0,(last or -10)+Hub.REQUEST_GAP-now) end
function Hub:request(action,payload)
	local now=os.clock()
	local wait=Hub.waitFor(self.requestAt,now)
	local stamp={};self.requestStamp=stamp
	if wait<=0 then self.requestAt=now;self.send(action,payload);return end
	task.delay(wait,function()
		if self.requestStamp~=stamp or not self.active then return end
		self.requestAt=os.clock();self.send(action,payload)
	end)
end

return Hub
