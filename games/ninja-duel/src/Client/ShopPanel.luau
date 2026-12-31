-- The shop (13/11, user: « on voit tout ce qui est boutique, UI, design, […]
-- les armes »; design board « Ninja Duel : boutique, arbres et armes »). Five
-- tabs down the left, the player's Ryō under them:
--   KITS     the eight kits: yours, a master who teaches you now, the way to a
--            closed one; try it, or learn it at once for Robux (when sold);
--   WEAPONS  the looks of the kunai, the shuriken, Kakashi's tanto, Gaara's
--            gourd (a look, never a number), and how weapons work in a duel;
--   STYLE    the headband over your own avatar;
--   PASSES   2x mastery, VIP, early access, more builds;
--   RYŌ      packs, and what playing pays.
-- Every decision is the server's (Matches: BuyItem, EquipItem, BuyRobux,
-- BuyPass, BuyKit, Tutorial); prices and states come from Shared/Shop over
-- the server's Progression view. Opened from Konoha's HUD and the roster.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Ranked=require(Shared.Ranked)
local MastersView=require(Shared.MastersView)
local Masters=require(Shared.Masters)
local Fighters=require(Shared.Fighters)
local Text=require(Shared.Text)
-- (DEC-043, CM) a prodigy is shown by the CM's title (Shared/KitTexts); Fighters[id].Name stays the key
local KitTexts=require(Shared.KitTexts)
local Config=require(Shared.Config)
local FirstMinute=require(Shared.FirstMinute)
-- (21/11, step 2) the shop icons (Shared/UIAssets.item)
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
if not okA then UIAssets=nil end
local HubMap=require(Shared.HubMap)
local InkLogic=require(script.Parent.InkLogic)
local Panel={}
Panel.__index=Panel
-- On the ink (Client/InkSkin): what is not picked, its words; the plate under a
-- look's drawing.
Panel.WELL=Color3.fromRGB(38,32,31)
Panel.SOFT=Color3.fromRGB(196,188,178)
Panel.PLATE=Color3.fromRGB(222,212,192)

-- (23/12, seen at 844 x 390: the page shrunk to .46, its words 6 px tall) two
-- layouts, a window's and a phone's (Panel.use).
local W,H,SIDE,PHONE
-- (DESIGN 23/11, step 3-5: « un onglet par catégorie, rien de vide ») every
-- tab there could be: the kits, one per kind of personalization (Shop.Tabs),
-- the passes, the Ryō. Each counter shows those it has something in.
local TABS={"KITS"}
for _,t in Shop.Tabs do table.insert(TABS,t.name) end
table.insert(TABS,"PASSES");table.insert(TABS,"RYŌ")
local CATEGORY={}
for _,t in Shop.Tabs do CATEGORY[t.name]=t end
Panel.CATEGORY=CATEGORY
-- The big avatar's column, right of the looks (front, turning)
Panel.PREVIEW={W=360}
Panel.SCROLL_BAR=8
-- Where the page's parts stand. BODY: the looks' and the kits' area; RIGHT: its
-- margin; CELL: a look's width, how tall, the figure's; FOOT: the last line.
local BODY,BODY_H,RIGHT
function Panel.use(phone)
	PHONE=phone==true
	if PHONE then
		W,H,SIDE=1060,500,192
		BODY={x=SIDE+16,y=66};BODY_H=H-66-30;RIGHT=14
		Panel.PREVIEW.W=212
		-- (23/12, tools/ui --lire: tabs of 31 px, WEAR IT and the prices of 25 under a
		-- finger) 40 px at least: 58 of the page's units at a phone's scale
		Panel.CLOSE={X=W-74,Y=3,W=68,H=59}
		Panel.CELL={w=192,h=172,tall=214,press=58}
		Panel.TAB_STEP=65
	else
		W,H,SIDE=1500,800,260
		BODY={x=SIDE+40,y=122};BODY_H=H-170;RIGHT=30
		Panel.PREVIEW.W=360
		Panel.CLOSE={X=W-170,Y=26,W=140,H=56}
		Panel.CELL={w=210,h=148,tall=190,press=36}
		Panel.TAB_STEP=60
	end
	Panel.W,Panel.H=W,H
end
Panel.use(false)
-- (pure) The width of the page's content.
function Panel.room():number return W-BODY.x-RIGHT end
-- (pure) A phone on its side, or a window as small.
function Panel.isPhone(viewport):boolean return viewport.Y<560 and viewport.X>viewport.Y end

local function rgb(c) return Color3.fromRGB(c[1],c[2],c[3]) end
local function upper(s) return Text.upper(s or "") end
local function nameOf(id) return KitTexts.name(id) end
-- 1250 -> "1,250"
local function amount(n)
	local s=tostring(math.floor(n or 0))
	local out=s:reverse():gsub("(%d%d%d)","%1,"):reverse()
	return (out:gsub("^,",""))
end
Panel.amount=amount
local OFF=Color3.fromRGB(138,124,112)
-- (23/12, drawn, tools/ui: cream words on the grey brown, 3 for 1) a button one
-- cannot press yet, a tag that says where a piece is had: darker under cream words
Panel.DULL=Color3.fromRGB(92,80,72)
local function mangaOf(kit) return kit.MANGA or {paper=Color3.fromRGB(255,253,248),back=Color3.fromRGB(242,235,221),ink=Color3.fromRGB(20,16,17),red=Color3.fromRGB(195,18,29),cream=Color3.fromRGB(246,238,222),redSoft=Color3.fromRGB(255,156,138),brown=Color3.fromRGB(94,79,67),mid=Color3.fromRGB(58,47,40),off=OFF} end
-- (DA v3, DESIGN, validated 14/11: Mix-Shop) one ink ring around a paper case
local function ring(kit,gui,thick) return kit.create("UIStroke",gui,{Color=mangaOf(kit).ink,Thickness=thick or 3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
-- A button of the page: "red" (the action), "ink", "paper" (ringed in ink) or
-- "off" (what cannot be pressed yet: grey, never red).
local function press(kit,parent,label,position,size,callback,kind)
	local M=mangaOf(kit)
	local back=if kind=="red" then M.red elseif kind=="ink" then M.ink elseif kind=="off" then Panel.DULL else M.paper
	local b=kit.button(parent,label,position,size,callback,back)
	b.Font=kit.STRONG_FONT or kit.BODY_FONT;b.TextSize=20
	b.TextColor3=if kind=="paper" then M.ink else M.cream
	if kind=="paper" then ring(kit,b,3) end
	if kind=="off" then b.AutoButtonColor=false end
	return b
end
Panel.press=press
-- A tag on a card's corner: WORN (red), OWNED (ink).
local function tagOn(kit,parent,label,color)
	local M=mangaOf(kit)
	local t=kit.text(parent,label,UDim2.new(1,-102,0,-12),UDim2.fromOffset(94,27),17,M.cream,kit.STRONG_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	t.BackgroundTransparency=0;t.BackgroundColor3=color;t.Rotation=3;t.ZIndex=(parent.ZIndex or 1)+3
	return t
end
-- (DA v3, Mix-Shop) a master's outfit drawn as a little figure in its colours:
-- the cloth where the set dresses a part, ink where it leaves the body bare.
local FIGURE={
	Head={.5,.02,.26,.16},UpperTorso={.5,.2,.4,.2},LowerTorso={.5,.4,.36,.1},
	LeftUpperArm={.22,.2,.12,.16},RightUpperArm={.78,.2,.12,.16},LeftLowerArm={.22,.36,.12,.14},RightLowerArm={.78,.36,.12,.14},
	LeftUpperLeg={.4,.5,.15,.2},RightUpperLeg={.6,.5,.15,.2},LeftLowerLeg={.4,.7,.15,.2},RightLowerLeg={.6,.7,.15,.2},
	LeftFoot={.38,.9,.19,.07},RightFoot={.62,.9,.19,.07},
}
local function dressedOf(item)
	local by={}
	for _,piece in item and item.pieces or {} do
		local color=item.colors and item.colors[piece.c]
		if color and not by[piece.on] and (piece.kind==nil or piece.kind=="vest" or piece.kind=="tail") then by[piece.on]=color end
	end
	return by
end
Panel.dressedOf=dressedOf
-- (23/12, the playtest F156: nothing on a mask's, a cape's or a back's card, it had to
-- be bought to be seen) What an accessory adds to the little figure: its middle, its
-- top, its width and height (shares of the figure's box), its colours by preference;
-- `back` behind the body, `turn` in degrees, `round` in px.
local function face(ear) return {{.5-ear,-.025,.1,.08,{"Mask"},turn=45},{.5+ear,-.025,.1,.08,{"Mask"},turn=45},{.5,.012,.3,.175,{"Mask"},round=6},
	{.42,.07,.075,.022,{"Paint"}},{.58,.07,.075,.022,{"Paint"}},{.5,.125,.06,.022,{"Paint"}}} end
local function cloth(down) return {{.5,.19,.68,down,{"Cape","Cloth"},back=true,round=4},{.5,.155+down,.68,.035,{"Trim"},back=true},{.5,.172,.36,.045,{"Trim","Cape","Cloth"},round=3}} end
Panel.EXTRA={
	MaskCloth={{.5,.1,.29,.09,{"Cloth"},round=3}},
	MaskFox=face(.12),MaskCat=face(.09),
	MaskRespirator={{.5,.06,.29,.022,{"Strap"}},{.5,.1,.21,.09,{"Metal"},round=4},{.39,.115,.08,.055,{"Strap"},round=6},{.61,.115,.08,.055,{"Strap"},round=6}},
	CapeTravel=cloth(.55),CapeShortRed=cloth(.3),CapeLongWhite=cloth(.68),CapeVIP=cloth(.68),
	CloakHooded={{.5,-.015,.42,.23,{"Cape"},back=true,round=10},{.5,.19,.68,.68,{"Cape"},back=true,round=4},{.5,.172,.36,.05,{"Cape"},round=3}},
	ScarfRed={{.5,.165,.38,.06,{"Scarf"},round=4},{.7,.2,.1,.38,{"Scarf"},turn=-8,round=2}},
	BackScroll={{.5,.3,.78,.1,{"Paper","Roll"},back=true,turn=-18,round=4},{.87,.187,.08,.13,{"Cap"},back=true,turn=-18,round=2},{.13,.382,.08,.13,{"Cap"},back=true,turn=-18,round=2}},
	BackSword={{.5,.3,.9,.06,{"Sheath"},back=true,turn=-40,round=2},{.93,0,.2,.06,{"Grip"},back=true,turn=-40,round=2}},
	BackFuma={{.5,.29,.86,.065,{"Metal"},back=true,turn=45},{.5,.29,.86,.065,{"Metal"},back=true,turn=-45}},
	BackPouch={{.73,.4,.22,.13,{"Leather"},round=3},{.73,.4,.22,.035,{"Metal"}}},
}
-- (pure) what is drawn for `item`, each with its colour ({r,g,b})
function Panel.extras(item)
	local out={}
	for _,e in Panel.EXTRA[item and item.id or ""] or {} do
		for _,key in e[5] do
			local color=item.colors and item.colors[key]
			if color then table.insert(out,{e=e,color=color}) break end
		end
	end
	return out
end
-- (23/12, drawn at the card's size: a pair of sandals, two dark points at the foot of a
-- whole body) The figure stands nearer to what the piece dresses: {how many times
-- larger, the height of the body in the middle of the window, 0..1}.
Panel.NEAR={top={1.55,.29},bottom={1.55,.7},feet={2.7,.86},arms={1.7,.34},mask={2.5,.12},cape={1.12,.48},back={1.35,.36}}
local function figure(kit,parent,item,position,size,window)
	local M=mangaOf(kit)
	local near=Panel.NEAR[item.slot]
	if near and window then
		-- (`window`: the plate it is seen in; what goes past it is cut)
		local clip=kit.frame(parent,window[1],window[2],M.paper,1)
		clip.ClipsDescendants=true;clip.ZIndex=(parent.ZIndex or 1)+2;clip.Name="Near"
		size=UDim2.fromOffset(size.X.Offset*near[1],size.Y.Offset*near[1])
		position=UDim2.new(.5,-size.X.Offset/2,.5,-size.Y.Offset*near[2])
		parent=clip
	end
	local box=kit.frame(parent,position,size,M.paper,1)
	local by=dressedOf(item)
	for _,d in Panel.extras(item) do
		local e=d.e
		local f=kit.frame(box,UDim2.fromScale(e[1],e[2]),UDim2.fromScale(e[3],e[4]),Color3.fromRGB(d.color[1],d.color[2],d.color[3]),0)
		f.AnchorPoint=Vector2.new(.5,0);f.Rotation=e.turn or 0;f.Name="Extra"
		f:SetAttribute("OwnColors",true)
		if e.round then kit.corner(f,e.round) end
		f.ZIndex=(box.ZIndex or 1)+(if e.back then 0 else 6)
		kit.create("UIStroke",f,{Color=Color3.fromRGB(30,26,30),Transparency=.45,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	end
	for part,r in FIGURE do
		local key=part:gsub("^Left",""):gsub("^Right","")
		local color=by[key]
		local f=kit.frame(box,UDim2.fromScale(r[1],r[2]),UDim2.fromScale(r[3],r[4]),if color then Color3.fromRGB(color[1],color[2],color[3]) else M.ink,0)
		f.AnchorPoint=Vector2.new(.5,0);f.ZIndex=(box.ZIndex or 1)+3
		if part=="Head" then kit.corner(f,40) else kit.corner(f,3) end
	end
	return box
end

-- (the wardrobe draws his pieces the same way, Client/Wardrobe)
Panel.figure=figure
function Panel.new(kit,gui,send,onTree)
	local self=setmetatable({kit=kit,send=send,onTree=onTree,tab="KITS",drawn={}},Panel)
	local P,frame=kit.palette,kit.frame
	self.P=P
	local M=mangaOf(kit)
	self.M=M
	self.root=frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	-- (OUTILLEUR 27/11, robot humain) the page swallows clicks: none reach the screen behind
	self.root.Active=true
	self.root.ZIndex=73;self.root.Visible=false;self.root.Active=true
	-- (14/11, a reader's report on PR #84) the card fits any window: no floor
	-- that pushes CLOSE off a narrow or portrait one (Panel.fit); small, a
	-- close mark anchored in the window's corner, and the pad's B closes.
	self.corner=kit.cornerClose(self.root,function() self:hide() end)
	local function fit()
		local v=workspace.CurrentCamera.ViewportSize
		local phone=Panel.isPhone(v)
		if self.phone~=phone then
			self.phone=phone
			Panel.use(phone)
			self:build()
			if self.root.Visible then self:draw() end
		end
		self.scale.Scale=Panel.fit(v,kit)
		if not phone and kit.underBar then
			local s,down=kit.underBar(v,W,H,self.scale.Scale)
			self.scale.Scale=s;self.card.Position=UDim2.new(.5,0,.5,math.floor(down+.5))
		end
		-- (a phone's page has its own large mark)
		self.corner.Visible=not phone and self.scale.Scale<kit.SMALL
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit);fit()
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input)
			if input.KeyCode==Enum.KeyCode.ButtonB and self:shown() and (not self.kit.free or self.kit.free(self:page())) then self:back() end
		end)
	end)
	return self
end
-- The page for the layout in use (Panel.use): built once, and again when the
-- window goes from one to the other.
function Panel:build()
	local kit,M=self.kit,self.M
	local create,frame,text,button,corner=kit.create,kit.frame,kit.text,kit.button,kit.corner
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	if self.card then self.card:Destroy() end
	self.drawn={};self.drawnTab=nil;self.stylePreview=nil;self.stage=nil
	-- (DA v3, DESIGN, validated 14/11: Mix-Shop) a page of the manga, not a
	-- dark frame: paper, an ink edge, one red for what you can do.
	local card=frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(W,H),M.back,0)
	corner(card,6);ring(kit,card,4)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=74
	self.card=card
	self.scale=create("UIScale",card,{Scale=1})
	-- The side: the tabs and the Ryō.
	local side=frame(card,UDim2.fromOffset(0,0),UDim2.fromOffset(SIDE,H),M.paper,0)
	corner(side,6)
	self.side=side
	local seam=frame(card,UDim2.fromOffset(SIDE-2,0),UDim2.fromOffset(4,H),M.ink,0)
	seam.ZIndex=75
	self.title=text(side,"SHOP",if PHONE then UDim2.fromOffset(16,4) else UDim2.fromOffset(22,10),UDim2.fromOffset(SIDE-(if PHONE then 24 else 40),if PHONE then 42 else 92),if PHONE then 38 else 88,M.ink,kit.TITLE_FONT)
	local brush=frame(side,if PHONE then UDim2.fromOffset(18,46) else UDim2.fromOffset(26,94),if PHONE then UDim2.fromOffset(90,5) else UDim2.fromOffset(150,8),M.red,0);corner(brush,4);brush.Rotation=-2
	-- (23/12, drawn with Roblox's own buttons, tools/ui: they cover this corner of a
	-- phone) no name there: the two counters under it say it
	self.title.Visible=not PHONE;brush.Visible=not PHONE
	-- (DESIGN 19/11, vague 2 § DESIGN 4: « la SHOP en Robux et le marché en
	-- Ryō bien séparés ») each counter says what it takes, on a band under
	-- its name: red for Robux (the SHOP), ink for Ryō (the market)
	-- (23/12, the playtest F94: « les objets à Ryō ne sont pas ici », said by one
	-- small line at the foot) the band is the switch between the two counters
	self.pays={}
	local pad=if PHONE then 10 else 16
	local half=math.floor((SIDE-pad*2-6)/2)
	for i,c in {{id="market",word="RYŌ"},{id="shop",word="ROBUX"}} do
		local b=button(side,c.word,UDim2.fromOffset(pad+(i-1)*(half+6),if PHONE then 68 else 108),UDim2.fromOffset(half,if PHONE then 58 else 38),function()
			if self.counter~=c.id then self:show(self.kits,nil,c.id) end
		end,M.paper)
		b.Font=STRONG;b.TextSize=if PHONE then 17 else 18;b.Name="Pay_"..c.id
		b:SetAttribute("OwnColors",true) -- (Client/InkSkin leaves it: Panel:draw paints it)
		self.pays[c.id]=b
	end
	self.tabs={}
	self.tabMarks={}
	-- (a phone: the list scrolls under the finger, its tabs a finger tall)
	self.tabTop=if PHONE then 134 else 156
	local list=create("ScrollingFrame",side,{Name="Tabs",Position=UDim2.fromOffset(0,self.tabTop),Size=UDim2.fromOffset(SIDE-4,H-self.tabTop-(if PHONE then 60 else 122)),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=if PHONE then 3 else 0,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new()})
	self.tabList=list
	for i,name in TABS do
		local b=button(list,Panel.TAB_LABEL[name] or name,UDim2.fromOffset(pad,(i-1)*Panel.TAB_STEP),UDim2.fromOffset(SIDE-pad*2,Panel.TAB_STEP-6),function() self.tab=name;self:draw() end,M.paper)
		b.TextSize=if PHONE then 19 else 24;b.Font=STRONG;b.TextColor3=M.ink;b.TextXAlignment=Enum.TextXAlignment.Left
		create("UIPadding",b,{PaddingLeft=UDim.new(0,if PHONE then 14 else 20)})
		b:SetAttribute("OwnColors",true)
		-- the open tab: a band of ink, its name in cream, a red mark at its edge
		-- (the padding moves what the button holds: seen on the word's first letter)
		local mark=frame(b,UDim2.fromOffset(-(if PHONE then 14 else 20),6),UDim2.new(0,5,1,-12),M.red,0)
		mark.Visible=false
		self.tabs[name]=b
		self.tabMarks[name]=mark
	end
	local wallet=frame(side,if PHONE then UDim2.new(0,10,1,-54) else UDim2.new(0,20,1,-110),if PHONE then UDim2.new(1,-20,0,46) else UDim2.new(1,-40,0,84),M.paper,0)
	wallet.Rotation=if PHONE then 0 else 2;ring(kit,wallet,3)
	text(wallet,if PHONE then "RYŌ" else "YOUR RYŌ",if PHONE then UDim2.fromOffset(12,0) else UDim2.fromOffset(16,10),if PHONE then UDim2.new(0,50,1,0) else UDim2.fromOffset(180,20),if PHONE then 16 else 17,M.brown or M.ink,STRONG)
	self.ryo=text(wallet,"0",if PHONE then UDim2.fromOffset(56,0) else UDim2.fromOffset(16,30),if PHONE then UDim2.new(1,-66,1,0) else UDim2.new(1,-32,0,44),if PHONE then 28 else 40,M.ink,STRONG)
	-- The content.
	self.heading=text(card,"",UDim2.fromOffset(BODY.x,if PHONE then 6 else 18),UDim2.fromOffset(if PHONE then 420 else 800,if PHONE then 42 else 62),if PHONE then 38 else 60,M.ink,kit.TITLE_FONT)
	self.headLine=frame(card,UDim2.fromOffset(BODY.x+2,if PHONE then 50 else 78),UDim2.fromOffset(if PHONE then 110 else 180,if PHONE then 5 else 7),M.red,0);corner(self.headLine,4);self.headLine.Rotation=-1
	self.subheading=text(card,"",UDim2.fromOffset(BODY.x+2,88),UDim2.fromOffset(900,22),17,M.brown or M.ink,STRONG);self.subheading.Visible=not PHONE
	press(kit,card,if PHONE then "X" else "CLOSE",UDim2.fromOffset(Panel.CLOSE.X,Panel.CLOSE.Y),UDim2.fromOffset(Panel.CLOSE.W,Panel.CLOSE.H),function() self:hide() end,"paper").TextSize=24
	-- (26/11, passe 2, seen in the shop: OUTFIT has nine slots of looks, the
	-- grid ran out under the card and off the screen, the tops, the bottoms and
	-- the feet out of reach) The page scrolls (the wheel, a finger, a pad's
	-- selection), its bar beside the looks, never under the avatar.
	self.body=create("ScrollingFrame",card,{Position=UDim2.fromOffset(BODY.x,BODY.y),Size=UDim2.fromOffset(Panel.room(),BODY_H),
		BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=Panel.SCROLL_BAR,ScrollBarImageColor3=M.ink,
		ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
	-- (23/12, the playtest: after each WEAR IT the page went back to its top) as
	-- tall as the page was, kept while it is drawn again: the bar stays put
	self.hold=frame(self.body,UDim2.fromOffset(0,0),UDim2.fromOffset(1,0),M.paper,1);self.hold.Name="Hold"
	-- out of the looks, the big avatar is him as he is again
	pcall(function()
		self.body.MouseLeave:Connect(function()
			if self.root.Visible and self.stylePreview and self.stylePreview.item~=nil and CATEGORY[self.tab] then self:preview(nil) end
		end)
	end)
	self.footer=text(card,"",UDim2.fromOffset(BODY.x,H-(if PHONE then 26 else 42)),UDim2.fromOffset(Panel.room(),if PHONE then 20 else 24),if PHONE then 15 else 16,M.mid or M.ink,kit.BODY_FONT)
end

-- The card's scale in a window of `viewport` pixels (it always fits).
function Panel.fit(viewport,kit) return kit.fitScale(viewport,W+(if PHONE then 16 else 60),H+(if PHONE then 14 else 40),1.2) end
-- Where CLOSE sits in the window, for the suites: {x, y, w, h} in pixels.
function Panel.closeRect(viewport,kit)
	local s=Panel.fit(viewport,kit)
	local left,top=viewport.X/2-W*s/2,viewport.Y/2-H*s/2
	return {x=left+Panel.CLOSE.X*s,y=top+Panel.CLOSE.Y*s,w=Panel.CLOSE.W*s,h=Panel.CLOSE.H*s,scale=s}
end
function Panel:shown() return self.root.Visible or self:page()~=nil end
-- The one of his pages that is on, if there is one: the market, the shop.
function Panel:page()
	for _,p in {self.market or nil,self.shop or nil} do if p and p:shown() then return p end end
	return nil
end
-- (27/12, DEV, the DESIGN's V8) With his screens on, the market is a page of its own (Client/MarketInk), held here: whoever opens,
-- closes, refreshes or turns this counter speaks to both. The shop is another one, the same way (Client/ShopInk).
Panel.WORD={}
for _,t in Shop.Tabs do Panel.WORD[t.name]=t.id end
function Panel:marketOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.market==nil then
		local ok,made=pcall(function()
			local gui=self.root.Parent
			return require(script.Parent.MarketInk).new(gui,require(script.Parent.Glass).of(gui),{back=function() self:hide() end,
				-- (31/12) his purse: the shop, on its Ryō; from there, back is the market again
				purse=function() self:show(self.kits,"RYŌ","shop");self.fromMarket=true end,send=function(action,payload) self.send(action,payload) end})
		end)
		if not ok then warn("[MarketInk] "..tostring(made)) end
		self.market=ok and made or false
	end
	return if on and self.market then self.market else nil
end
function Panel:shopOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.shop==nil then
		local ok,made=pcall(function()
			local gui=self.root.Parent
			return require(script.Parent.ShopInk).new(gui,require(script.Parent.Glass).of(gui),{back=function() if self.fromMarket then self:show(self.kits,nil,"market") else self:hide() end end,send=function(action,payload) self.send(action,payload) end,tree=function(id) if self.onTree then self.onTree(id) end end})
		end)
		if not ok then warn("[ShopInk] "..tostring(made)) end
		self.shop=ok and made or false
	end
	return if on and self.shop then self.shop else nil
end
-- What closes first closes: a question over the market, then the market.
function Panel:back() local p=self:page();if p then p:back() else self:hide() end end
-- The server has read a code (Client/UI, « codeNotice »).
function Panel:heard() if self.shop then self.shop:answered(self.codeNotice) end end
-- (14/11) A pad gets the focus on the open tab (no button of the shop could
-- be reached with a pad before) and gives it back when the shop closes.
function Panel.padFocus(target)
	pcall(function()
		if game:GetService("UserInputService"):GetLastInputType().Name:sub(1,7)~="Gamepad" then return end
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=target end) end)
	end)
end
function Panel.dropFocus(root)
	pcall(function()
		local GuiService=game:GetService("GuiService")
		local selected=GuiService.SelectedObject
		if selected and selected:IsDescendantOf(root) then GuiService.SelectedObject=nil end
	end)
end
function Panel:hide()
	self.root.Visible=false;Panel.dropFocus(self.root)
	self.fromMarket=nil
	local p=self:page()
	if p then p:hide() end
end
-- (14/11, François: « tout ce qu'il y a dans la boutique, c'est des Robux. Et
-- on va créer une boutique propre au jeu avec des Ryō ») `counter`: "shop"
-- (the SHOP: kits, looks, passes and Ryō for Robux) or "market" (Konoha's
-- market: looks for Ryō, Server/Hub.placeMarket).
-- The tabs of a counter, in order: only those with something in them.
function Panel.tabsFor(counter,style)
	local out={}
	if counter~="market" then table.insert(out,"KITS") end
	for _,t in Shop.Tabs do
		local any=false
		for _,slot in t.slots do
			if Shop.Slots[slot] and #Shop.atCounter(slot,counter,style)>0 then any=true break end
		end
		if any then table.insert(out,t.name) end
	end
	if counter~="market" then table.insert(out,"PASSES");table.insert(out,"RYŌ") end
	return out
end
Panel.TABS={shop=TABS,market={}}
-- (DESIGN 19/11) what a tab says: the passes page is VIP & PASSES
Panel.TAB_LABEL={PASSES="VIP & PASSES",["RYŌ"]="BUY RYŌ"}
-- (`look`: the thing he wants to see: « You can buy… », Client/HubClient.openMarket)
function Panel:show(kits,tab,counter,look)
	self.kits=kits
	self.counter=counter or "shop"
	self.fromMarket=nil
	local page=if self.counter=="market" then self:marketOf() else self:shopOf()
	local open=self:page()
	if open and open~=page then open:hide() end
	if page then
		self.root.Visible=false
		page:show(kits,if self.counter=="market" then Panel.WORD[tab or ""] elseif tab then require(script.Parent.ShopInk).WORD[tab] or require(script.Parent.ShopInk).WORD[Panel.WORD[tab] or ""] or "Rare" else nil,look)
		return
	end
	if tab then self.tab=tab end
	self.visibleTabs=Panel.tabsFor(self.counter,kits and kits.style)
	if not table.find(self.visibleTabs,self.tab) then self.tab=self.visibleTabs[1] end
	self:draw()
	self.root.Visible=true
	Panel.padFocus(self.tabs[self.tab])
end
-- (24/12) The next tab, or the one before: a pad's R1 and L1 (Client/PadFocus).
function Panel:turn(step)
	local p=self:page()
	if p then p:turn(step) return end
	local list=self.visibleTabs or {}
	if #list==0 then return end
	self.tab=list[((table.find(list,self.tab) or 1)-1+step)%#list+1]
	self:draw()
	Panel.padFocus(self.tabs[self.tab])
end
function Panel:refresh(kits)
	self.kits=kits
	local p=self:page()
	if p then p:refresh(kits) return end
	if self.root.Visible then self:draw() end
	-- (26/11) a look worn: the server dresses his body just after; the big
	-- avatar is taken again then (StylePreview: what he wears is in its key)
	pcall(function()
		task.delay(Panel.REDRESS,function()
			if self.root.Visible and self.stylePreview and self.stylePreview.item==nil and CATEGORY[self.tab] then self:preview(nil) end
		end)
	end)
end
Panel.REDRESS=.6

function Panel:add(item) table.insert(self.drawn,item);return item end
function Panel:draw()
	for _,item in self.drawn do item:Destroy() end
	self.drawn={}
	local P=self.P
	local counter=self.counter or "shop"
	self.title.Text=if counter=="market" then "MARKET" else "SHOP"
	for id,b in self.pays do
		local on=id==counter
		b.BackgroundColor3=if not on then Panel.WELL elseif id=="market" then InkLogic.GOLD else self.M.red
		b.TextColor3=if not on then Panel.SOFT elseif id=="market" then self.M.ink else self.M.cream
	end
	self.side.BackgroundColor3=if counter=="market" then (self.M.back or self.M.paper) else self.M.paper
	local slot=0
	local visible=self.visibleTabs or Panel.tabsFor(counter,self.kits and self.kits.style)
	-- as many as there are, between the counters' switch and the wallet (a
	-- phone's list scrolls)
	local step=if PHONE then Panel.TAB_STEP else math.min(Panel.TAB_STEP,math.floor((H-120-self.tabTop)/math.max(1,#visible)))
	local pad=if PHONE then 10 else 16
	local chakra=InkLogic.chakraOf(self.kits and self.kits.ninja and self.kits.ninja.nature)
	for _,name in TABS do
		local b=self.tabs[name]
		local on=name==self.tab
		b.Visible=table.find(visible,name)~=nil
		if b.Visible then b.Position=UDim2.fromOffset(pad,slot*step);b.Size=UDim2.fromOffset(SIDE-pad*2,math.max(44,step-6));slot+=1 end
		-- (23/12, seen: the open tab and the others the same black) his chakra on it
		b.BackgroundColor3=if on then chakra else Panel.WELL
		b.BackgroundTransparency=if on then .68 else 1
		b.TextColor3=if on then self.M.cream else Panel.SOFT
		self.tabMarks[name].Visible=on
	end
	self.tabList.CanvasSize=UDim2.fromOffset(0,slot*step)
	self.ryo.Text=amount(self.kits and self.kits.ryo or 0)
	self.footer.TextColor3=self.M.mid or self.M.ink
	local category=CATEGORY[self.tab]
	self.bodyW=if category then Panel.room()-Panel.PREVIEW.W-20 else Panel.room()
	-- a new page starts at its top; the bar right of the looks (the avatar's column after)
	if self.drawnTab~=self.tab then
		self.hold.Size=UDim2.fromOffset(1,0)
		pcall(function() self.body.CanvasPosition=Vector2.new(0,0) end)
	end
	self.drawnTab=self.tab
	self.body.Size=UDim2.fromOffset(if category then self.bodyW+Panel.SCROLL_BAR+4 else Panel.room(),BODY_H)
	if self.tab=="KITS" then self:drawKits()
	elseif category then
		self:drawLooks(category.slots,category.name,Panel.SUB[category.id] or "")
		-- (DESIGN 23/11) his avatar, big, front, turning, wearing what is pointed at
		self:preview(nil)
		if self.onOutfit then
			local nw=if PHONE then 150 else 210
			local b=self:add(press(self.kit,self.card,"MY NINJA",UDim2.fromOffset(Panel.CLOSE.X-nw-(if PHONE then 10 else 20),Panel.CLOSE.Y),UDim2.fromOffset(nw,Panel.CLOSE.H),function() self:hide();self.onOutfit() end,"ink"))
			b.TextSize=if PHONE then 20 else 24
		end
	elseif self.tab=="PASSES" then self:drawPasses()
	else self:drawRyo() end
	if self.stylePreview and not category then self.stylePreview.view.Visible=false;if self.stage then self.stage.Visible=false end end
end

-- ------------------------------------------------------------------ kits
function Panel:drawKits()
	local K,M=self.kit,self.M
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	self.heading.Text="THE KITS"
	self.subheading.Text="Free in Konoha. Here you skip the wait."
	self.footer.Text="A kit bought comes with no tree points: its tree grows as you play it. Never a random draw."
	local kits=self.kits
	local products=Config.Progression and Config.Progression.Products or {}
	local cols=if PHONE then 3 else 4
	local cw,ch=(Panel.room()-(if PHONE then 14 else 0)-(cols-1)*16)/cols,296
	-- (23/12, drawn: the scroll cut YOURS and READY in two on the first row)
	local TOP=14
	for i,id in Masters.Kits do
		local col,row=(i-1)%cols,math.floor((i-1)/cols)
		local def=Fighters[id]
		local status=MastersView.status(kits,id)
		local act=MastersView.action(kits,id)
		local mine=status=="owned"
		local card=self:add(K.frame(self.body,UDim2.fromOffset(col*(cw+16),TOP+row*(ch+16)),UDim2.fromOffset(cw,ch),M.paper,0))
		K.corner(card,4)
		local edge=ring(K,card,if status=="master" then 4 else 3)
		if status=="master" then edge.Color=M.red end
		-- the kit in its own colour, the one colour a case keeps (like the avatar)
		local banner=K.frame(card,UDim2.fromOffset(6,6),UDim2.new(1,-12,0,108),rgb(def and def.Color or {120,120,120}),0);K.corner(banner,3)
		-- (F90: a flat of colour) his face on it, as on the page of duels; the name on
		-- one line or two beside it, never cut
		local face=InkLogic.FACES[id] and UIAssets and UIAssets.id and UIAssets.id(InkLogic.FACES[id])
		if face then
			local head=K.create("ImageLabel",banner,{Name="Face",Image=face,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-4,1,0),Size=UDim2.fromOffset(100,100),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,ZIndex=(banner.ZIndex or 1)+1})
			head:SetAttribute("OwnColors",true)
		end
		local name=K.text(banner,nameOf(id),UDim2.fromOffset(12,8),UDim2.new(1,if face then -112 else -24,1,-14),34,M.ink,K.TITLE_FONT)
		name.TextWrapped=true;name.TextScaled=true;name.TextYAlignment=Enum.TextYAlignment.Bottom
		K.create("UITextSizeConstraint",name,{MaxTextSize=34,MinTextSize=16})
		if mine then tagOn(K,card,"YOURS",M.ink) elseif status=="master" then tagOn(K,card,"READY",M.red) end
		local tag=if status=="owned" then (if kits and kits.starter==id then "YOUR FIRST KIT" else "YOURS")
			elseif status=="master" then "READY FOR YOU" elseif status=="starter" then "A FIRST KIT" elseif status=="loading" then "…" elseif status=="open" then "OPEN" else "STILL CLOSED"
		K.text(card,tag,UDim2.fromOffset(14,124),UDim2.new(1,-28,0,20),15,if mine or status=="master" then M.red else (M.brown or M.ink),STRONG)
		local line=""
		if status=="owned" then
			local tree=kits.trees and kits.trees[id]
			line=string.format("LEVEL %d  •  %d points to spend",Masters.level(kits.mastery and kits.mastery[id] or 0),tree and tree.free or 0)
		elseif status=="master" then line="Free: beat him in his duel, at his home in Konoha, with "..nameOf(act.via).."."
		elseif status=="locked" or status=="starterLocked" then
			local rule=Masters.Map[id]
			local from={}
			for _,other in rule and rule.from or {} do table.insert(from,nameOf(other)) end
			line=if status=="starterLocked" then "Take a first kit first." else "His master comes to you at LEVEL "..Masters.levelFor(Masters.Need).." with "..table.concat(from," or ").."."
		elseif status=="starter" then
			-- (14/11) a new player looking here learns he can take it now, or
			-- meet its master in Konoha
			local spot=HubMap.Masters[id]
			line="Free: one of the three first kits. Take it here, or meet him: "..(if spot then Text.upper(spot.place) else "IN KONOHA").."."
		end
		local body=K.text(card,line,UDim2.fromOffset(14,148),UDim2.new(1,-28,0,74),16,M.mid or M.ink,K.BODY_FONT)
		body.TextYAlignment=Enum.TextYAlignment.Top
		-- The buttons.
		local rival=FirstMinute.rival(id) or "Lion"
		if status=="owned" then
			press(K,card,"SKILL TREE",UDim2.new(0,14,1,-72),UDim2.new(1,-28,0,60),function() if self.onTree then self.onTree(id) end end,"ink")
		elseif status=="starter" then
			-- (14/11) the first kit, taken in one press (DECISIONS: the first
			-- minute, the ninja chosen in one gesture); TRY beside it
			local take=press(K,card,"TAKE IT",UDim2.new(0,14,1,-72),UDim2.new(.58,-18,0,60),function() self.send("ChooseStarter",{player=id}) end,"red")
			take.Name="TakeStarter"
			press(K,card,"TRY",UDim2.new(.58,4,1,-72),UDim2.new(.42,-18,0,60),function()
				self.send("Tutorial",{player=id,bot=rival});self:hide()
			end,"paper")
		elseif status~="loading" and status~="open" then
			local product=products[id]
			local tryW=if product and product>0 then .42 else 1
			press(K,card,"TRY",UDim2.new(0,14,1,-72),UDim2.new(tryW,-(if tryW<1 then 18 else 28),0,60),function()
				self.send("Tutorial",{player=id,bot=rival});self:hide()
			end,"paper")
			if tryW<1 then
				press(K,card,"LEARN NOW",UDim2.new(.42,4,1,-72),UDim2.new(.58,-18,0,60),function() self.send("BuyKit",{player=id}) end,"red")
			end
		end
	end
end

-- ------------------------------------------------------------------ looks
-- (DA v3, Mix-Shop) what a look's button says and how it looks; `short`: the
-- Ryō it still lacks.
function Panel.lookButton(state,ryo)
	if state.kind=="equipped" then return "WORN","off" end
	if state.kind=="owned" then return "WEAR IT","paper" end
	if state.kind=="ryo" then
		if state.afford then return amount(state.price).." RYŌ","red" end
		return "NEED "..amount(state.price-(ryo or 0)).." MORE","off",state.price-(ryo or 0)
	end
	if state.kind=="robux" then return "BUY · ROBUX","red" end
	-- (DESIGN 25/12, audit UI 13-17: « les SOON ressemblent à des boutons ») a look
	-- to earn says how, one not sold yet says so: neither is a button
	if state.kind=="earn" then return upper(state.how or "EARN IT IN DUELS"),"note" end
	return "NOT ON SALE YET","note"
end
-- (23/11, DEC-049) passes not sold: what is already given (MORE BUILDS),
-- what does not exist yet (EARLY ACCESS)
Panel.RETIRED={EarlyAccess=true,BuildSlots=true}
Panel.VIP_PERKS={"A GOLDEN NAME, IN KONOHA AND IN DUELS","THE VIP CAPE, WORN IN KONOHA","THE VIP TAG OVER YOUR HEAD"}
-- (passe 2: « les sous-textes ne doivent pas faire IA ») a player's words, or nothing
Panel.SUB={
	Outfit="On you, in Konoha and in every duel.",
	Hair="",
	Chakra="Your jutsu, your colour.",
	Victory="For when you win.",
	Aura="Earned ones aren't for sale.",
	Weapons="Looks only. Never stats.",
	Titles="Over your head.",
	Frames="Round your face-cam.",
}
-- (pure, 23/12, the playtest F91: « THE AVENGER'S HIGH », « THE LOUDMOUTH'S »,
-- the end cut) Whose look it is stands on the line above: the name says the rest.
function Panel.shortName(item):string
	if not item.kit then return item.name end
	local name=string.gsub(item.name,"’","'")
	local rest=string.match(name,"^THE .-'S? (.+)$") or string.match(name,"^.-'S? (.+)$")
	return rest or item.name
end
-- (DESIGN 25/12, audit UI) The little drawing of a look that is no cloth: its pose
-- (a figure in the gesture), its aura (the figure in its glow), its face-cam frame
-- (a face in the border) or its title (the plate as read over a head). Nil for
-- the rest (cloth keeps its swatch). Drawn in `plate`, the card's pale box.
Panel.POSES={
	-- arms: left, right (degrees from hanging down, + forward/out); lean of the body; legs apart
	Bow={l=20,r=20,lean=35},Wave={l=0,r=160},NiceGuy={l=0,r=150,lean=-5},CalmSeal={l=60,r=-60,join=true},
	TooEasy={l=80,r=-80,join=true},ToTheSky={l=0,r=180},NotTired={l=-35,r=35},StillHungry={l=50,r=-50},
	KunaiTwirl={l=0,r=95},Meditate={l=40,r=-40,sit=true},PushUps={flat=true},Laugh={l=45,r=-45,lean=-12},
	Stretch={l=170,r=-170},HandSeals={l=70,r=-70,join=true},
}
Panel.EARNED_GLOW={AuraEmber={255,120,40},AuraStorm={110,150,255},AuraLegend={232,185,96}}
function Panel.thumb(K,M,plate,item)
	local slot=item.slot
	if not (slot=="victory" or slot=="emote" or slot=="aura" or slot=="frame" or slot=="title") then return nil end
	local z=(plate.ZIndex or 1)+1
	local function box(parent,x,y,w,h,color,round)
		local f=K.frame(parent,UDim2.new(x,0,y,0),UDim2.fromOffset(w,h),color,0)
		f.AnchorPoint=Vector2.new(.5,.5);f.ZIndex=z+1;f:SetAttribute("OwnColors",true)
		if round then K.corner(f,round) end
		return f
	end
	local ink=Color3.fromRGB(34,30,34)
	local function body(x,pose,glow)
		pose=pose or {}
		local g=K.frame(plate,UDim2.new(x,0,.5,0),UDim2.fromOffset(30,52),ink,1)
		g.AnchorPoint=Vector2.new(.5,.5);g.ZIndex=z;g.Name="Figure"
		if pose.flat then g.Rotation=80 elseif pose.lean then g.Rotation=pose.lean end
		local parts={}
		table.insert(parts,box(g,.5,.13,12,12,ink,6))
		table.insert(parts,box(g,.5,.43,12,20,ink,2))
		for side,angle in {l=pose.l or 8,r=-(pose.r or 8)} do
			local a=box(g,if side=="l" then .26 else .74,.33,4,17,ink,2)
			a.AnchorPoint=Vector2.new(.5,0);a.Rotation=if side=="l" then -angle else -angle
			if pose.join then a.Position=UDim2.new(if side=="l" then .36 else .64,0,.33,0) end
			table.insert(parts,a)
		end
		for _,lx in {.4,.6} do
			local l=box(g,lx,.8,5,19,ink,2)
			if pose.sit then l.Rotation=if lx<.5 then 70 else -70;l.Position=UDim2.new(lx,0,.74,0) end
			table.insert(parts,l)
		end
		if glow then
			for _,f in parts do K.create("UIStroke",f,{Color=glow,Thickness=3,Transparency=.15}) end
			local halo=K.frame(plate,UDim2.new(x,0,.5,0),UDim2.fromOffset(46,58),glow,.72)
			halo.AnchorPoint=Vector2.new(.5,.5);halo.ZIndex=z-1;K.corner(halo,23);halo:SetAttribute("OwnColors",true)
		end
		return g
	end
	if slot=="victory" or slot=="emote" then
		local clip=tostring(item.clip or ""):match("%.(.+)$") or ""
		body(.5,Panel.POSES[clip] or {})
		return true
	end
	if slot=="aura" then
		local c=item.colors and item.colors.Aura or Panel.EARNED_GLOW[item.id]
		body(.5,{},if c then Color3.fromRGB(c[1],c[2],c[3]) else nil)
		return true
	end
	if slot=="frame" then
		local c=item.colors and item.colors.Frame
		local color=if typeof(c)=="Color3" then c elseif type(c)=="table" then Color3.fromRGB(c[1],c[2],c[3]) else ink
		local f=box(plate,.5,.5,48,48,Color3.fromRGB(236,198,150),6)
		K.create("UIStroke",f,{Color=color,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		box(f,.34,.42,6,8,ink,3);box(f,.66,.42,6,8,ink,3);box(f,.5,.72,14,3,ink,1)
		return true
	end
	-- a title: the plate over a head, as it is read in Konoha
	local words=if item.none then "—" else item.name
	local t=K.text(plate,words,UDim2.new(.5,0,.5,0),UDim2.new(1,-16,0,26),18,Color3.fromRGB(242,237,228),K.TITLE_FONT or K.STRONG_FONT,Enum.TextXAlignment.Center)
	t.AnchorPoint=Vector2.new(.5,.5);t.BackgroundTransparency=0;t.BackgroundColor3=ink;t.ZIndex=z+1;t.TextScaled=true
	t:SetAttribute("OwnColors",true);K.corner(t,4)
	K.create("UITextSizeConstraint",t,{MaxTextSize=18,MinTextSize=9})
	K.create("UIPadding",t,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)})
	return true
end
function Panel:drawLooks(slots,title,sub)
	local K,M=self.kit,self.M
	local STRONG=K.STRONG_FONT or K.BODY_FONT
	self.heading.Text=title
	self.subheading.Text=sub
	self.footer.Text=if self.counter=="market" then "Win duels to earn Ryō. First win of the day: ×"..tostring(Shop.Ryo.FirstWinOfDay).."."
		else "Ryō looks are at the market."
	local kits=self.kits
	local ryo=kits and kits.ryo or 0
	local style=kits and kits.style
	local products=Config.Shop and Config.Shop.Products or {}
	local y=0
	local cw=Panel.CELL.w
	local shortest
	for _,slot in slots do
		local info=Shop.Slots[slot]
		local label=info.name..(if info.kit then "  •  "..nameOf(info.kit) else "")
		self:add(K.text(self.body,label,UDim2.fromOffset(0,y),UDim2.fromOffset(600,28),24,M.ink,K.TITLE_FONT))
		-- (the tag of a card, OWNED or WORN, stands 12 over it: clear of the title,
		-- seen in Studio on « INSPIRATION'S OUTFIT »)
		y+=44
		-- (DEC-040) a slot of many looks (the masters' outfits) wraps; an outfit
		-- shows its figure in the set's colours (Mix-Shop)
		local tall=info.outfit==true
		local ch=if tall then Panel.CELL.tall else Panel.CELL.h
		local perRow=math.max(1,math.floor(((self.bodyW or Panel.room())+14)/(cw+14)))
		for k,item in Shop.atCounter(slot,self.counter or "shop",style) do
			local state=Shop.state(style,item,ryo,products)
			local x=((k-1)%perRow)*(cw+14)
			if (k-1)%perRow==0 and k>1 then y+=ch+14 end
			local cell=self:add(K.frame(self.body,UDim2.fromOffset(x,y),UDim2.fromOffset(cw,ch),if state.kind=="equipped" then M.ink else M.paper,0))
			K.corner(cell,4)
			local edge=ring(K,cell,3)
			if state.kind=="equipped" then edge.Color=M.red;tagOn(K,cell,"WORN",M.red)
			elseif state.kind=="owned" then tagOn(K,cell,"OWNED",M.ink) end
			local ink=if state.kind=="equipped" then M.cream else M.ink
			local top=10
			-- (23/12, the playtest F153: gloves, sandals and boots drawn dark on a
			-- dark card) a pale plate under the drawing
			local plate=K.frame(cell,UDim2.fromOffset(8,8),UDim2.new(1,-16,0,if tall and (item.pieces or item.none) then 86 else 60),Panel.PLATE,0)
			K.corner(plate,4);plate:SetAttribute("OwnColors",true);plate.Name="Plate"
			-- (23/12: « NO CAPE » over a dark bar) nothing worn there: the bare figure
			if tall and (item.pieces or item.none) then
				figure(K,cell,item,UDim2.fromOffset(cw/2-34,8),UDim2.fromOffset(68,84),{UDim2.fromOffset(8,8),UDim2.new(1,-16,0,86)})
				top=98
			else
				-- (DESIGN 25/12, audit UI 12, 13, 15, 16: dark empty bars) a pose, an aura,
				-- a frame or a title drawn as what the player will see
				local drawn=Panel.thumb(K,M,plate,item)
				local icon=not drawn and UIAssets and UIAssets.item(item.id)
				local sx=12
				if icon then
					K.create("ImageLabel",cell,{Name="Icon",Image=icon,Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(60,60),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,ZIndex=(cell.ZIndex or 1)+2})
					sx=82
				end
				if drawn then top=72 end
				-- the swatch: the look's colours side by side
				local swatch=if drawn then nil else K.frame(cell,UDim2.fromOffset(sx+(if icon then 0 else 6),if icon then 25 else 21),UDim2.new(1,-sx-20,0,if icon then 26 else 34),M.ink,0);K.corner(swatch,3)
				if swatch then
				swatch.ZIndex=(cell.ZIndex or 1)+2
				local colors={}
				for _,key in {"Blade","Body","Band","Grip","Ring","Plate"} do if item.colors and item.colors[key] then table.insert(colors,item.colors[key]) end end
				if #colors==0 and item.colors then
					-- (an outfit piece: its cloth colours, in a stable order)
					local keys={}
					for key in item.colors do table.insert(keys,key) end
					table.sort(keys)
					for _,key in keys do table.insert(colors,item.colors[key]) end
				end
				if #colors==0 then colors={{40,38,44}} end
				for c,color in colors do
					K.frame(swatch,UDim2.new((c-1)/#colors,2,0,2),UDim2.new(1/#colors,-4,1,-4),rgb(color),0)
				end
				end
				top=72
			end
			-- (26/11, seen in the shop: « THE PERFECT BROTHER · » and « THE
			-- PERFECT BROTHER'S » cut) one line for whose it is, made smaller to
			-- fit; the name on up to two lines down to the button
			if item.kit then
				local whose=K.text(cell,nameOf(item.kit),UDim2.fromOffset(12,top),UDim2.new(1,-24,0,16),13,if state.kind=="equipped" then (M.redSoft or M.cream) else (M.brown or M.ink),STRONG)
				whose.TextWrapped=false;whose.TextScaled=true
				K.create("UITextSizeConstraint",whose,{MaxTextSize=13,MinTextSize=8})
				top+=16
			end
			local name=K.text(cell,Panel.shortName(item),UDim2.fromOffset(12,top),UDim2.new(1,-24,0,math.max(24,ch-(Panel.CELL.press+12)-top)),17,ink,STRONG)
			name.TextScaled=true;name.TextYAlignment=Enum.TextYAlignment.Top
			K.create("UITextSizeConstraint",name,{MaxTextSize=17,MinTextSize=10})
			local text,kind,short=Panel.lookButton(state,ryo)
			if short and (shortest==nil or short<shortest) then shortest=short end
			if kind=="note" then
				local note=K.text(cell,(if state.kind=="earn" then "🔒 " else "")..text,UDim2.new(0,12,1,-(Panel.CELL.press+(if PHONE then 8 else 10))),UDim2.new(1,-24,0,Panel.CELL.press),15,M.mid or M.ink,K.BODY_FONT,Enum.TextXAlignment.Center)
				note.TextWrapped=true;note.TextScaled=true;note.Name="Note"
				K.create("UITextSizeConstraint",note,{MaxTextSize=15,MinTextSize=9})
				if info.outfit or info.kind=="style" then pcall(function() cell.MouseEnter:Connect(function() self:preview(item.id) end) end) end
				continue
			end
			local b=press(K,cell,text,UDim2.new(0,12,1,-(Panel.CELL.press+(if PHONE then 8 else 10))),UDim2.new(1,-24,0,Panel.CELL.press),function()
				if state.kind=="owned" then self.send("EquipItem",{item=item.id})
				elseif state.kind=="ryo" and state.afford then
					-- (DESIGN 23/11, step 5) a Ryō spend is confirmed first (a Robux one by Roblox's own prompt)
					self:confirm(item.name,state.price,ryo,function() self.send("BuyItem",{item=item.id}) end)
				elseif state.kind=="robux" then self.send("BuyRobux",{product=state.product}) end
			end,kind)
			b.TextSize=17
			-- (Mix-Shop) a look pointed at (the mouse, a pad's selection) is
			-- worn by the big avatar
			if info.outfit or info.kind=="style" then
				pcall(function()
					cell.MouseEnter:Connect(function() self:preview(item.id) end)
					b.SelectionGained:Connect(function() self:preview(item.id) end)
				end)
			end
		end
		y+=ch+20
	end
	self.hold.Size=UDim2.fromOffset(1,y)
	-- (Mix-Shop) what is missing, said once, with how to get it
	if shortest then
		self.footer.Text="You need "..amount(shortest).." more Ryō — win duels to earn them."
		self.footer.TextColor3=M.red
	end
	if title=="WEAPONS" then
		local how=self:add(K.frame(self.body,UDim2.fromOffset(0,y),UDim2.new(1,0,0,100),M.paper,0))
		K.corner(how,4);ring(K,how,3)
		local t=K.text(how,"IN A DUEL: every ninja carries a kunai (draw it, throw it; with chakra each kit makes something else of it). Sasuke and Itachi throw shuriken, Minato plants his marked kunai, Lee deflects blades. Gaara's gourd, Lee's weights and Kakashi's tanto are kit objects, earned on their tree.",
			UDim2.fromOffset(16,12),UDim2.new(1,-32,1,-24),16,M.mid or M.ink,K.BODY_FONT)
		t.TextYAlignment=Enum.TextYAlignment.Top
	end
end

-- (DA v3, Mix-Shop) the avatar in the side column of STYLE: `itemId` worn
-- (nil: his own outfit). Built the first time; no character, nothing shown.
function Panel:preview(itemId)
	local K0=self.kit
	local ok,err=pcall(function()
		local player=game:GetService("Players").LocalPlayer
		local character=player and player.Character
		if not self.stylePreview then
			local Preview=require(script.Parent.StylePreview)
			-- (DESIGN 23/11) big, right of the looks, on a paper stage
			local stage=K0.frame(self.card,UDim2.fromOffset(W-RIGHT-Panel.PREVIEW.W,BODY.y),UDim2.fromOffset(Panel.PREVIEW.W,BODY_H),self.M.back or self.M.paper,0)
			ring(K0,stage,3);K0.corner(stage,6);stage.Name="Stage"
			self.stage=stage
			self.stylePreview=Preview.new(stage,UDim2.fromOffset(0,0),UDim2.fromScale(1,1))
			self.stylePreview:turn(true)
			-- (23/12, F151: a piece tried on, still on him after, « changed by itself »)
			-- what he sees said under him: a try, or himself
			local said=K0.text(stage,"",UDim2.new(0,8,1,-(if PHONE then 26 else 34)),UDim2.new(1,-16,0,if PHONE then 22 else 28),if PHONE then 15 else 18,self.M.ink,K0.STRONG_FONT or K0.BODY_FONT,Enum.TextXAlignment.Center)
			said.ZIndex=(stage.ZIndex or 1)+6;said.TextScaled=true
			K0.create("UITextSizeConstraint",said,{MaxTextSize=if PHONE then 15 else 18,MinTextSize=9})
			self.stageSaid=said
		end
		self.stylePreview.view.Visible=character~=nil
		if self.stage then self.stage.Visible=true end
		if character then self.stylePreview:show(itemId,character) end
		if self.stageSaid then
			local item=itemId and Shop.item(itemId)
			self.stageSaid.Text=if item then "TRYING: "..item.name else "YOU, NOW"
		end
	end)
	return ok,err
end

-- ------------------------------------------------------------------ confirm
-- (DESIGN 23/11, step 5) « BUY X? » over the shop: what it costs, what is
-- left after, CANCEL and BUY. Robux purchases get Roblox's own prompt.
function Panel.confirmLines(name,price,ryo)
	return "BUY "..Text.upper(name).."?",string.format("%s RYŌ  •  %s LEFT AFTER",amount(price),amount(math.max(0,(ryo or 0)-price)))
end
function Panel:confirm(name,price,ryo,yes)
	local K,M=self.kit,self.M
	if self.confirmRoot then self.confirmRoot:Destroy() end
	-- (OUTILLEUR 27/11: the second click of BUY fell on the case behind) over
	-- the whole page, on the root, above the card: a click never reaches it
	local veil=K.frame(self.root,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.4)
	veil.ZIndex=90;veil.Active=true;veil.Name="Confirm"
	self.confirmRoot=veil
	local box=K.frame(veil,UDim2.fromScale(.5,.5),UDim2.fromOffset(600,280),M.paper,0)
	pcall(function() K.create("UIScale",box,{Scale=self.card:FindFirstChildOfClass("UIScale") and self.card:FindFirstChildOfClass("UIScale").Scale or 1}) end)
	box.AnchorPoint=Vector2.new(.5,.5);box.ZIndex=91;box.Rotation=-1
	K.create("UIStroke",box,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local title,line=Panel.confirmLines(name,price,ryo)
	local t=K.text(box,title,UDim2.fromOffset(28,20),UDim2.new(1,-56,0,64),48,M.ink,K.TITLE_FONT);t.ZIndex=92;t.TextScaled=true
	K.create("UITextSizeConstraint",t,{MaxTextSize=48,MinTextSize=20})
	K.frame(box,UDim2.fromOffset(30,86),UDim2.fromOffset(160,6),M.red,0).ZIndex=92
	local l=K.text(box,line,UDim2.fromOffset(28,104),UDim2.new(1,-56,0,30),22,M.ink,K.STRONG_FONT or K.BODY_FONT);l.ZIndex=92
	local function close() if self.confirmRoot then self.confirmRoot:Destroy();self.confirmRoot=nil end end
	local no=press(K,box,"CANCEL",UDim2.fromOffset(28,180),UDim2.fromOffset(240,64),close,"paper");no.ZIndex=93;no.TextSize=26
	local go=press(K,box,"BUY",UDim2.new(1,-268,0,180),UDim2.fromOffset(240,64),function() close();yes() end,"red");go.ZIndex=93;go.TextSize=30
	self.confirmYes,self.confirmNo=go,no
	Panel.padFocus(go)
	return veil
end

-- ------------------------------------------------------------------ passes
function Panel:drawPasses()
	local K,M=self.kit,self.M
	self.heading.Text="VIP & PASSES"
	self.subheading.Text="Yours for good. Never a win."
	self.footer.Text="In ranked and tournaments, everyone gets the full kit."
	local ids=Config.Shop and Config.Shop.Passes or {}
	-- (DESIGN 19/11) VIP first and largest, the others under it
	local order={}
	for _,pass in Shop.Passes do
		if Panel.RETIRED[pass.id] then continue end
		if pass.id=="VIP" then table.insert(order,1,pass) else table.insert(order,pass) end
	end
	for i,pass in order do
		local id=if pass.id=="MasteryPass" then (Config.Progression and Config.Progression.MasteryPass or 0) else (ids[pass.id] or 0)
		local owned=(pass.id=="MasteryPass" and self.kits and self.kits.boost) or (pass.id=="VIP" and self.kits and self.kits.vip) or false
		local vip=i==1 and pass.id=="VIP"
		local top=if i==1 then 0 else (if vip or order[1].id=="VIP" then 236 else 150)+(i-2)*108
		local cell=self:add(K.frame(self.body,UDim2.fromOffset(0,top),UDim2.new(1,-8,0,if vip then 220 elseif i==1 then 136 else 96),if i==1 then M.ink else M.paper,0))
		if vip then
			-- (DESIGN 23/11, step 5) the VIP page: what you get, in three lines, gold on ink
			local gold=M.gold or Color3.fromRGB(232,178,48)
			for k,perk in Panel.VIP_PERKS do
				local y=100+(k-1)*36
				local mark=K.frame(cell,UDim2.fromOffset(22,y+8),UDim2.fromOffset(14,14),gold,0);mark.Rotation=45
				K.text(cell,perk,UDim2.fromOffset(48,y),UDim2.new(1,-300,0,30),22,M.cream,K.STRONG_FONT or K.BODY_FONT)
			end
		end
		K.corner(cell,4)
		local edge=ring(K,cell,if i==1 then 4 else 3)
		if i==1 then edge.Color=M.red end
		K.text(cell,pass.name,UDim2.fromOffset(18,10),UDim2.fromOffset(600,if i==1 then 56 else 38),if i==1 then 52 else 34,if i==1 then M.cream else M.ink,K.TITLE_FONT)
		local note=K.text(cell,if vip then "TIME AND STATUS, NEVER A WIN." else pass.note,UDim2.fromOffset(18,if i==1 then 70 else 50),UDim2.new(1,-260,0,if i==1 then 56 else 42),if i==1 then 19 else 17,if i==1 then M.cream else (M.mid or M.ink),K.BODY_FONT)
		note.TextYAlignment=Enum.TextYAlignment.Top
		if owned then tagOn(K,cell,"OWNED",M.ink) end
		-- (DESIGN 25/12, audit UI 17) a pass not on sale yet: a note, not a grey button
		if owned or id>0 then
			press(K,cell,if owned then "YOURS" else "BUY",UDim2.new(1,-220,.5,-30),UDim2.fromOffset(200,60),function()
				if not owned and id>0 then self.send("BuyPass",{pass=pass.id}) end
			end,if id>0 and not owned then "red" else "off").TextSize=22
		else
			local soon=K.text(cell,"NOT ON SALE YET",UDim2.new(1,-230,.5,-15),UDim2.fromOffset(210,30),18,if i==1 then M.cream else (M.mid or M.ink),K.STRONG_FONT or K.BODY_FONT,Enum.TextXAlignment.Center)
			soon.TextTransparency=.25
		end
	end
end

-- ------------------------------------------------------------------ Ryō
function Panel.ryoW():number return if PHONE then math.min(700,Panel.room()-14) else 560 end
function Panel:drawRyo()
	local K,M=self.kit,self.M
	self.heading.Text="RYŌ"
	self.subheading.Text="For looks. Nothing else."
	self.footer.Text=""
	local packs=Config.Shop and Config.Shop.RyoPacks or {}
	for i,pack in packs do
		local cell=self:add(K.frame(self.body,UDim2.fromOffset(0,(i-1)*98),UDim2.fromOffset(Panel.ryoW(),84),M.paper,0))
		K.corner(cell,4);ring(K,cell,3)
		K.text(cell,amount(pack.amount).." RYŌ",UDim2.fromOffset(18,20),UDim2.fromOffset(300,44),38,M.ink,K.TITLE_FONT)
		local on=(pack.product or 0)>0
		if on then
			press(K,cell,"BUY",UDim2.new(1,-180,.5,-24),UDim2.fromOffset(160,48),function()
				self.send("BuyRobux",{product=pack.product})
			end,"red").TextSize=22
		else
			-- (DESIGN 25/12, audit UI 18) a pack not sold yet: said, not a button
			local soon=K.text(cell,"NOT ON SALE YET",UDim2.new(1,-200,.5,-14),UDim2.fromOffset(184,28),17,M.mid or M.ink,K.STRONG_FONT or K.BODY_FONT,Enum.TextXAlignment.Center)
			soon.TextTransparency=.25
		end
	end
	local R=Shop.Ryo
	-- (a phone's page is one column: what playing pays, then the code)
	local under=#packs*98
	local earn=self:add(K.frame(self.body,if PHONE then UDim2.fromOffset(0,under) else UDim2.fromOffset(600,0),UDim2.fromOffset(Panel.ryoW(),300),M.ink,0))
	K.corner(earn,4);earn.Rotation=if PHONE then 0 else -1
	K.text(earn,"EARNED BY PLAYING",UDim2.fromOffset(18,14),UDim2.fromOffset(500,38),32,M.cream,K.TITLE_FONT)
	local lines={
		string.format("A duel finished: %d  •  won: +%d",R.Finished,R.Won),
		string.format("The day's first win: ×%d",R.FirstWinOfDay),
		string.format("His duel won (a new inspiration): +%d",R.MasterWon),
		string.format("Tournament: %d to the champion, %d to the finalist",R.Champion,R.Finalist),
		-- (24/12, DEC-070) no quests: the week's host, the ranks
		string.format("The Ōtsutsuki beaten, once a week: %d",R.Host),
		string.format("A ranked win: +%d to +%d more, by his rank",Ranked.Ranks[1].win,Ranked.Ranks[#Ranked.Ranks].win),
		string.format("A new rank: %d (GENIN) up to %d (KAGE)",Ranked.Ranks[2].ryo,Ranked.Ranks[#Ranked.Ranks].ryo),
	}
	for k,line in lines do K.text(earn,line,UDim2.fromOffset(18,60+(k-1)*32),UDim2.new(1,-36,0,26),17,M.cream,K.STRONG_FONT or K.BODY_FONT) end
	-- (19/11, the CM's codes: Shared/Codes) HAVE A CODE? The server checks it
	-- (RedeemCode) and says what it gave, or why not, in the notice. A plain
	-- field for now: the DESIGN's own (vague 2) will replace it.
	local codes=self:add(K.frame(self.body,UDim2.fromOffset(0,if PHONE then under+314 else 316),UDim2.fromOffset(560,120),M.paper,0))
	K.corner(codes,4);ring(K,codes,3)
	K.text(codes,"HAVE A CODE?",UDim2.fromOffset(18,10),UDim2.fromOffset(400,30),26,M.ink,K.TITLE_FONT)
	local field=K.create("TextBox",codes,{Position=UDim2.fromOffset(18,52),Size=UDim2.fromOffset(330,52),BackgroundColor3=M.cream,
		Text="",PlaceholderText="TYPE IT HERE",PlaceholderColor3=M.brown or M.ink,TextColor3=M.ink,TextSize=24,
		Font=K.STRONG_FONT or K.BODY_FONT,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left})
	K.create("UIPadding",field,{PaddingLeft=UDim.new(0,12)})
	ring(K,field,2)
	self.codeField=field
	local function redeem()
		local text=field.Text
		if #text>0 then self.send("RedeemCode",{code=text}) end
	end
	-- Enter sends it too (the suites' fake TextBox has no signal)
	pcall(function() field.FocusLost:Connect(function(enter) if enter then redeem() end end) end)
	press(K,codes,"REDEEM",UDim2.fromOffset(364,52),UDim2.fromOffset(178,52),redeem,"red").TextSize=22
	local said=self.codeNotice
	if type(said)=="table" and type(said.text)=="string" then
		local answer=K.text(codes,said.text,UDim2.fromOffset(200,14),UDim2.fromOffset(342,26),15,if said.ok then M.ink else M.red,K.STRONG_FONT or K.BODY_FONT,Enum.TextXAlignment.Right)
		answer.TextScaled=true;K.create("UITextSizeConstraint",answer,{MaxTextSize=15,MinTextSize=10})
	end
end

return Panel
