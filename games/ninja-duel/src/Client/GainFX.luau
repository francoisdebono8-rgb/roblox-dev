-- What he gains and what it opens, on the village's screen (23/12, DEV,
-- François: « putain, là je prends du niveau, là j'ai plus de sous […] on
-- devrait nous le faire comprendre à l'écran visuellement, que ça soit joli »).
-- Shared/Gains says what happened; this draws it, in the ink identity of the
-- village (Client/InkHud), at three sizes and no more:
--   small   the purse: his Ryō roll up with a coin's sound, his level's bar
--           fills; under the goal, gone three seconds later;
--   medium  the news: one card under the menu's scroll (« YOU CAN LEARN… »,
--           « YOU CAN BUY… », « ONE WIN AWAY… »); a click opens the right
--           page; left alone it flies into the scroll, where a dot stays;
--   large   a level, a rank, an aura: the band of ink across the top and his
--           chakra bursting round his ninja.
-- One at a time, in that order, only while he walks the village with nothing
-- open: never in a fight, never over a page. A click or a key never waits for
-- it. EFFECTS: LOW (VfxKit.calm) keeps the words and drops the burst.
-- Nothing is ever sold here for Robux: only what he has already earned.
-- Presentation only: every number is the server's.
-- (26/12, the DESIGN's V8) While his screens are on, the same three are drawn by Client/GainInk: this still decides what
-- is told, in what order, when, and what a press opens.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Gains=require(Shared.Gains)
local Text=require(Shared.Text)
local KitTexts=require(Shared.KitTexts)

local FX={}
FX.__index=FX
FX.LEAD=.8        -- seconds of calm before the first one
FX.GAP=.3         -- and between two
FX.PURSE=3        -- how long each stays
FX.NEWS=4.2
FX.MOMENT=3
FX.ROLL=.6        -- a number's roll
FX.MOST=2         -- the news shown in a row: the others are dots

-- ------------------------------------------------------------------ words
-- The large moments: the band's three lines. Pure.
function FX.band(g)
	if g.kind=="level" then
		local sub=if (g.points or 0)>0 then string.format("+%d TREE POINTS",g.points) else "YOU ARE GETTING STRONGER"
		if g.tier then sub..=if g.tier>=3 then "   •   THE BEST TECHNIQUES OPEN" else "   •   NEW TECHNIQUES OPEN" end
		return KitTexts.name(g.kit),"LEVEL "..g.level,sub
	elseif g.kind=="rank" then return "NEW RANK",g.name,"EVERYONE IN KONOHA SEES IT OVER YOUR HEAD"
	elseif g.kind=="aura" then return "EARNED, NEVER SOLD",g.name or "A NEW AURA","IT BURNS AROUND YOU NOW" end
	return nil
end
-- How a large moment is dressed: the new number (or the rank) in his chakra's
-- colour, what it gave in gold, the light behind it. Pure.
function FX.dress(g,head,chakra,gold,calm)
	local function hex(c) return string.format("#%02X%02X%02X",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end
	local rich
	if g.kind=="level" then rich=string.format('LEVEL <font color="%s">%d</font>',hex(chakra),g.level)
	else rich=string.format('<font color="%s">%s</font>',hex(gold),Text.upper(head or "")) end
	return {rich=rich,tone=gold,shine=not calm}
end
-- The news card: {head, title, foot, icon, open}. Pure.
function FX.cardOf(n)
	local more=if (n.more or 0)>0 then string.format("  •  AND %d MORE",n.more) else ""
	if n.kind=="learn" then return {head="YOU CAN LEARN",title=Text.upper(Gains.called(n.name)),foot=string.format("%d %s%s",n.cost,if n.cost==1 then "POINT" else "POINTS",more),icon="objectif",open="tree"}
	elseif n.kind=="ninja" then return {head="YOUR NINJA CAN LEARN",title=Text.upper(n.name),foot=string.format("%d %s%s",n.cost,if n.cost==1 then "POINT" else "POINTS",more),icon="objectif",open="ninja"}
	elseif n.kind=="wear" then return {head="YOU CAN BUY",title=Text.upper(n.name),foot=string.format("%d RYŌ%s",n.price,more),icon="boutique",open="market"}
	elseif n.kind=="near" then return {head="ONE WIN AWAY",title="RANK "..Text.upper(n.name or ""),foot="BEAT ANOTHER PLAYER",icon="classement",open="duels"} end
	return nil
end
FX.LARGE={level=true,rank=true,aura=true}
FX.WAIT=6         -- how long one that takes the screen waits for him to land
-- Whether he is in the air (a leap, a fall, a run along a wall).
function FX.aloft():boolean
	local up=false
	pcall(function()
		local h=(Players.LocalPlayer.Character::any):FindFirstChildOfClass("Humanoid")
		up=h~=nil and h.FloorMaterial==Enum.Material.Air
	end)
	return up
end

-- ------------------------------------------------------------------ sound
local function play(name,pitch,stopAfter)
	pcall(function()
		local s=require(Shared.SoundBank).Gains[name]
		if not s then return end
		local SoundService=game:GetService("SoundService")
		local sound=Instance.new("Sound")
		sound.Name="NinjaGain";sound.SoundId=s.id;sound.Volume=s.volume;sound.PlaybackSpeed=pitch or 1
		sound.SoundGroup=SoundService:FindFirstChild("NinjaHits")
		sound.Parent=SoundService
		sound:Play()
		if stopAfter then TweenService:Create(sound,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,stopAfter),{Volume=0}):Play() end
		Debris:AddItem(sound,(stopAfter or 3)+1)
	end)
end
FX.play=play

-- ------------------------------------------------------------- the burst
local function sequence(...) local k={} for _,p in {...} do table.insert(k,NumberSequenceKeypoint.new(p[1],p[2])) end return NumberSequence.new(k) end
-- His chakra bursting round him: a ring on the ground, a breath of light, sparks
-- that rise. `root`: a body's HumanoidRootPart (his, or another player's).
function FX.burst(root,color,size)
	if not root or not root.Parent then return end
	local calm=false
	pcall(function() calm=require(script.Parent.VfxKit).calm==true end)
	if calm then return end
	size=size or 1
	pcall(function()
		local low=Instance.new("Attachment");low.Name="NinjaGainBurst";low.Position=Vector3.new(0,-2.7,0);low.Parent=root
		local mid=Instance.new("Attachment");mid.Name="NinjaGainBurst";mid.Parent=root
		local ring=Instance.new("ParticleEmitter")
		ring.Texture="rbxasset://textures/particles/explosion01_shockwave_main.dds"
		ring.Orientation=Enum.ParticleOrientation.VelocityPerpendicular
		ring.Speed=NumberRange.new(.02);ring.EmissionDirection=Enum.NormalId.Top;ring.Lifetime=NumberRange.new(.7);ring.Rate=0
		ring.Size=sequence({0,1.5},{1,17*size});ring.Transparency=sequence({0,.1},{.6,.4},{1,1})
		ring.Color=ColorSequence.new(color);ring.LightEmission=.9;ring.LightInfluence=0;ring.LockedToPart=false;ring.Parent=low
		local glow=Instance.new("ParticleEmitter")
		glow.Texture="rbxasset://textures/particles/forcefield_glow_main.dds"
		glow.Speed=NumberRange.new(0);glow.Lifetime=NumberRange.new(.55);glow.Rate=0
		glow.Size=sequence({0,3},{.3,9*size},{1,11*size});glow.Transparency=sequence({0,.35},{1,1})
		glow.Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.45));glow.LightEmission=1;glow.LightInfluence=0;glow.LockedToPart=true;glow.Parent=mid
		local motes=Instance.new("ParticleEmitter")
		motes.Texture="rbxasset://textures/particles/sparkles_main.dds"
		motes.EmissionDirection=Enum.NormalId.Top;motes.SpreadAngle=Vector2.new(48,48)
		motes.Speed=NumberRange.new(9*size,19*size);motes.Drag=2.4;motes.Acceleration=Vector3.new(0,5,0)
		motes.Lifetime=NumberRange.new(.8,1.5);motes.Rate=0;motes.Size=sequence({0,.55*size},{.7,.4*size},{1,0})
		motes.Transparency=sequence({0,0},{.7,.15},{1,1});motes.Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.55),color)
		motes.LightEmission=1;motes.LightInfluence=0;motes.Parent=low
		local light=Instance.new("PointLight");light.Color=color;light.Range=18*size;light.Brightness=0;light.Shadows=false;light.Parent=root
		ring:Emit(1);glow:Emit(2);motes:Emit(math.floor(26*size))
		task.delay(.16,function() if ring.Parent then ring:Emit(1);motes:Emit(math.floor(12*size)) end end)
		TweenService:Create(light,TweenInfo.new(.14),{Brightness=3.2}):Play()
		task.delay(.16,function() if light.Parent then TweenService:Create(light,TweenInfo.new(.9,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Brightness=0}):Play() end end)
		Debris:AddItem(light,1.4);Debris:AddItem(low,2.6);Debris:AddItem(mid,1.6)
	end)
end

-- ------------------------------------------------------------------ build
-- `ink`: the village's HUD (Client/InkHud); `actions`: tree(), ninja(),
-- market(), duels().
function FX.new(ink,actions)
	local self=setmetatable({ink=ink,actions=actions or {},queue={},told={},picture=nil,ready=0,busyUntil=0,shown=0,dots={}},FX)
	local I=ink
	local create,label,tinted=I.create,I.label,I.tinted
	local root=ink.root
	-- the purse
	local purse=create("Frame",root,{Name="GainPurse",BackgroundTransparency=1,Size=UDim2.fromOffset(FX.PURSE_SIZE.w,FX.PURSE_SIZE.h),Visible=false,ZIndex=22})
	self.purse=purse;self.purseScale=create("UIScale",purse,{})
	self.purseWash=tinted(purse,"nd_ink_smear",I.INK,{Size=UDim2.fromScale(1,1),ImageTransparency=.28,ZIndex=22},function(p)
		local f=create("Frame",p,{BackgroundColor3=I.INK,BackgroundTransparency=.35,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=22})
		create("UICorner",f,{CornerRadius=UDim.new(0,12)});return f
	end)
	-- (a round coin with its square hole)
	local coin=create("Frame",purse,{BackgroundColor3=I.GOLD,BorderSizePixel=0,Size=UDim2.fromOffset(28,28),Position=UDim2.fromOffset(24,12),ZIndex=23})
	create("UICorner",coin,{CornerRadius=UDim.new(.5,0)})
	create("UIStroke",coin,{Color=Color3.fromRGB(142,96,38),Thickness=2.5})
	create("Frame",coin,{BackgroundColor3=Color3.fromRGB(74,48,22),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(8,8),ZIndex=24})
	self.coin=coin;self.coinScale=create("UIScale",coin,{})
	self.ryo=label(purse,"0",28,I.GOLD,I.STRONG_FONT,{Position=UDim2.fromOffset(62,9),ZIndex=23})
	self.plus=label(purse,"",20,I.CREAM,I.STRONG_FONT,{Position=UDim2.fromOffset(170,13),ZIndex=23})
	self.levelWord=label(purse,"",16,I.CREAM,I.STRONG_FONT,{Position=UDim2.fromOffset(24,53),ZIndex=23})
	local track=create("Frame",purse,{BackgroundColor3=Color3.fromRGB(70,60,56),BorderSizePixel=0,Position=UDim2.fromOffset(106,60),Size=UDim2.fromOffset(118,9),ZIndex=23})
	create("UICorner",track,{CornerRadius=UDim.new(.5,0)})
	self.track=track
	self.fill=create("Frame",track,{BackgroundColor3=ink.chakra,BorderSizePixel=0,Size=UDim2.fromScale(0,1),ZIndex=24})
	create("UICorner",self.fill,{CornerRadius=UDim.new(.5,0)})
	-- the news card
	local card=create("TextButton",root,{Name="GainNews",Text="",AutoButtonColor=false,BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Size=UDim2.fromOffset(FX.CARD_SIZE.w,FX.CARD_SIZE.h),Visible=false,ZIndex=30,Selectable=false})
	self.card=card;self.cardScale=create("UIScale",card,{})
	local body=create("CanvasGroup",card,{BackgroundColor3=I.INK,BackgroundTransparency=.1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=30})
	create("UICorner",body,{CornerRadius=UDim.new(0,10)})
	self.cardBody=body
	self.cardStroke=create("UIStroke",body,{Color=ink.chakra,Thickness=2,Transparency=.3})
	self.cardEdge=create("Frame",body,{BackgroundColor3=ink.chakra,BorderSizePixel=0,Size=UDim2.new(0,6,1,0),ZIndex=31})
	self.cardIcon=create("Frame",body,{BackgroundTransparency=1,Position=UDim2.fromOffset(22,26),Size=UDim2.fromOffset(46,46),ZIndex=31})
	self.cardHead=label(body,"",16,ink.chakra,I.STRONG_FONT,{Position=UDim2.fromOffset(84,11),ZIndex=31})
	self.cardTitle=create("TextLabel",body,{BackgroundTransparency=1,Text="",FontFace=I.TITLE_FONT,TextColor3=I.CREAM,TextXAlignment=Enum.TextXAlignment.Left,TextScaled=true,Position=UDim2.fromOffset(84,34),Size=UDim2.new(1,-100,0,32),ZIndex=31})
	create("UITextSizeConstraint",self.cardTitle,{MaxTextSize=28,MinTextSize=14})
	self.cardFoot=label(body,"",16,I.CREAM,I.BODY_FONT,{Position=UDim2.fromOffset(84,69),TextTransparency=.15,ZIndex=31})
	self.glint=create("Frame",body,{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(0,-70,.5,0),Size=UDim2.fromOffset(46,220),Rotation=18,ZIndex=33})
	create("UIGradient",self.glint,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.72),NumberSequenceKeypoint.new(1,1)})})
	card.Activated:Connect(function() self:take() end)
	-- the dot on the scroll (23/12, seen: at its top it covered the place's
	-- name; no number: « 9+ » says nothing, the pages say what waits)
	self.dot=self:makeDot(ink.menuButton,UDim2.new(1,-5,1,-5),16,28)
	-- and on the menu's icons (23/12: at the rows' end they stood on the ground)
	self.dots.tree=self:makeDot(ink.rows.tree.row,UDim2.fromOffset(32,17),15,45)
	self.dots.shop=self:makeDot(ink.rows.shop.row,UDim2.fromOffset(32,17),15,45)
	return self
end
function FX:makeDot(parent,at,size,z)
	local I=self.ink
	local d=I.label(parent,"",14,I.INK,I.STRONG_FONT,{AnchorPoint=Vector2.new(.5,.5),Position=at,BackgroundColor3=I.GOLD,BackgroundTransparency=0,
		AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromOffset(size,size),TextXAlignment=Enum.TextXAlignment.Center,Visible=false,ZIndex=z})
	I.create("UICorner",d,{CornerRadius=UDim.new(.5,0)})
	I.create("UIStroke",d,{Color=I.INK,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	return {label=d,scale=I.create("UIScale",d,{}),n=0}
end

-- ------------------------------------------------------------------- state
FX.PURSE_SIZE={w=300,h=92}
FX.CARD_SIZE={w=356,h=98}
-- (pure) Where the purse and the card stand, in pixels, from the HUD's places
-- (Client/HubLayout's `ink`): the purse under the goal, the card under the
-- scroll; left of the map when there is no room under it (a phone).
-- `left`: on a phone, where his moves' arcs begin: below `bottom`, left of it.
-- `reach`: how far the goal's words go, when they run past their place.
function FX.places(I,bottom,left,reach)
	local k=I.scale
	local card={w=FX.CARD_SIZE.w*k,h=FX.CARD_SIZE.h*k}
	card.x=I.map.x+I.map.w-card.w;card.y=math.max(I.map.y+I.map.h,I.menu.y+I.menu.h)+18*k
	if card.y+card.h>bottom then
		card.x=math.min(I.map.x,I.menu.x)-14*k-card.w;card.y=I.map.y
		-- (never over the goal's brush stroke: under it)
		if card.x<I.pill.x+math.max(I.pill.w,reach or 0) then card.y=I.pill.y+I.pill.h+8*k end
	end
	if left and card.y+card.h>bottom then card.x=math.min(card.x,left-card.w) end
	local purse={w=FX.PURSE_SIZE.w*k,h=FX.PURSE_SIZE.h*k,x=I.pill.x,y=I.pill.y+I.pill.h+8*k}
	return {k=k,card=card,purse=purse}
end
-- The DESIGN's drawing of the three (Client/GainInk), while his village screen is on; nil: the ones below. F3 turns it
-- in the work places (Client/DevPages): what it was showing goes with it.
function FX:inked()
	if not self.ink.hud4 then
		if self.drawn then
			if self.drawn.strip.Visible then self.showing=nil;self.newsToken=nil end
			self.drawn:hush()
		end
		return nil
	end
	if self.drawn==nil then
		local ok,made=pcall(function()
			local Glass=require(script.Parent.Glass)
			return require(script.Parent.GainInk).new(self.ink,function(what) self:opened(what) end,self.ink.gui and Glass.of(self.ink.gui),self.actions.loud)
		end)
		self.drawn=ok and made or false
		if not ok then warn("[NinjaDuel] GainInk: "..tostring(made)) end
		local at=self.placedFrom
		if self.drawn and at then self.drawn:place(at[1].ink,at[2],at[3]) end
	end
	return self.drawn or nil
end
-- What he pressed there: the news' page; what a level gave him, on his tree; an aura, on him.
function FX:opened(what)
	if what=="news" then self:take() return end
	self.busyUntil=0;self.momentUntil=nil
	local g=self.moment
	local go=if g and g.kind=="aura" then self.actions.market else self.actions.tree
	if go then go({slot="aura"}) end
end
-- Where the HUD's pieces stand now. `bottom`: the last line the card may use
-- (over the jump button on a touch screen).
function FX:place(L,bottom,left)
	local I=L and L.ink
	if not I then return end
	self.placedFrom={L,bottom,left}
	if self.drawn then self.drawn:place(I,bottom,left) end
	local at=FX.places(I,bottom or math.huge,left,self.ink.goalReach and self.ink:goalReach() or nil)
	self.k=at.k
	self.purseScale.Scale=at.k;self.cardScale.Scale=at.k
	self.purseAt=UDim2.fromOffset(math.floor(at.purse.x+.5),math.floor(at.purse.y+.5))
	self.cardAt=UDim2.fromOffset(math.floor(at.card.x+at.card.w+.5),math.floor(at.card.y+.5))
	self.menuAt=UDim2.fromOffset(math.floor(I.menu.x+I.menu.w/2+.5),math.floor(I.menu.y+I.menu.h/2+.5))
end
-- A new view of his progress (Progression.view).
function FX:feed(kits)
	local now=Gains.picture(kits)
	if not now then return end
	local was=self.picture
	self.picture=now
	local d=Gains.compare(was,now,self.wish)
	local large,small={},{}
	for _,g in d.gains do table.insert(if FX.LARGE[g.kind] then large else small,g) end
	-- the purse first (it says where the rest comes from), then the moments
	if #small>0 or #large>0 then table.insert(self.queue,{kind="purse",was=was,now=now}) end
	for _,g in large do table.insert(self.queue,g) end
	for _,n in d.news do
		local key=n.kind..":"..tostring(n.id or n.name)
		if not self.told[key] then self.told[key]=true;table.insert(self.queue,n) end
		if n.kind=="wear" then self.newLook=n end
	end
	if #self.queue>0 and self:inked() then for i,q in self.queue do if i<=4 then require(script.Parent.GainInk).prepare(q,now) end end end
	self:countDots(true)
end
-- A large moment waits or runs: the goal's own band lets it pass.
function FX:loud():boolean
	if self.momentUntil and os.clock()<self.momentUntil then return true end
	for _,q in self.queue do if FX.LARGE[q.kind] then return true end end
	return false
end
function FX:countDots(quiet)
	local w=Gains.waiting(self.picture)
	local tree=w.tree+w.ninja
	local shop=if self.newLook then 1 else 0
	self:setDot(self.dots.tree,tree,true)
	self:setDot(self.dots.shop,shop,true)
	-- (the scroll's own dot grows when a card flies into it, not before)
	if not (quiet and #self.queue>0) then self:setDot(self.dot,tree+shop) end
end
function FX:setDot(d,n,still)
	local grew=n>d.n
	d.n=n
	d.label.Visible=n>0
	if grew and not still then
		d.scale.Scale=.2
		TweenService:Create(d.scale,TweenInfo.new(.34,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
	end
end
-- He opened the tree or the market: its news is read.
function FX:seen(what)
	if what=="market" then self.newLook=nil end
	self:countDots()
end

-- ------------------------------------------------------------------- shows
local function roll(set,from,to,seconds)
	local v=Instance.new("NumberValue");v.Value=from
	v.Changed:Connect(function(x) set(x) end)
	local t=TweenService:Create(v,TweenInfo.new(seconds,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Value=to})
	t.Completed:Once(function() set(to);v:Destroy() end)
	set(from);t:Play()
end
FX.roll=roll
local function comma(n) local s=tostring(math.floor(n+.5));local out=string.reverse(s);out=string.gsub(out,"(%d%d%d)","%1 ");out=string.reverse(out);return (string.gsub(out,"^ ","")) end
FX.comma=comma
function FX:showPurse(q)
	local was,now=q.was,q.now
	local gained=now.ryo-was.ryo
	local ink=self:inked()
	if ink then
		local a,b=Gains.within(was.mastery),Gains.within(now.mastery)
		local up=now.kit==was.kit and now.level>was.level
		if now.kit~=was.kit then a=b end
		ink:purse({was=was,now=now,a=a,b=b,up=up})
		if gained>0 then
			task.delay(.35,play,"coin",1+math.random()*.08)
			task.delay(.35+FX.ROLL*.8,play,"coin",1.12+math.random()*.08)
		end
		return if up then 1.5 else 1.2
	end
	self.fill.BackgroundColor3=self.ink.chakra
	self.purse.Visible=true
	self.purse.Position=self.purseAt-UDim2.fromOffset(40,0)
	TweenService:Create(self.purse,TweenInfo.new(.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=self.purseAt}):Play()
	self.plus.Text=if gained>0 then "+"..comma(gained) else ""
	self.plus.TextTransparency=0
	self.ryo.Text=comma(was.ryo)
	if gained>0 then
		task.delay(.35,function()
			play("coin",1+math.random()*.08)
			roll(function(v)
				self.ryo.Text=comma(v)
				self.plus.Position=UDim2.fromOffset(62+self.ryo.TextBounds.X/math.max(.01,self.k or 1)+14,13)
			end,was.ryo,now.ryo,FX.ROLL)
			self.coinScale.Scale=1.35
			TweenService:Create(self.coinScale,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
			task.delay(FX.ROLL*.8,function() play("coin",1.12+math.random()*.08) end)
			TweenService:Create(self.plus,TweenInfo.new(.5,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,1.5),{TextTransparency=1}):Play()
		end)
	end
	-- his level's bar: to its end when a level was gained, then from its start
	local a,b=Gains.within(was.mastery),Gains.within(now.mastery)
	local up=now.kit==was.kit and now.level>was.level
	if now.kit~=was.kit then a=b end
	self.levelWord.Text="LEVEL "..(if up then was.level else now.level)
	self.fill.Size=UDim2.fromScale(a,1)
	task.delay(.45,function()
		if up then
			TweenService:Create(self.fill,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=UDim2.fromScale(1,1)}):Play()
			task.delay(.45,function()
				self.levelWord.Text="LEVEL "..now.level
				self.fill.Size=UDim2.fromScale(0,1)
				TweenService:Create(self.fill,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromScale(b,1)}):Play()
			end)
		else TweenService:Create(self.fill,TweenInfo.new(FX.ROLL,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromScale(b,1)}):Play() end
	end)
	local token={};self.purseToken=token
	task.delay(FX.PURSE,function()
		if self.purseToken~=token then return end
		local t=TweenService:Create(self.purse,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=self.purseAt-UDim2.fromOffset(360*(self.k or 1),0)})
		t.Completed:Once(function() if self.purseToken==token then self.purse.Visible=false end end)
		t:Play()
	end)
	return if up then 1.5 else 1.2
end
function FX:showMoment(g)
	local chapter,head,sub=FX.band(g)
	if not head then return 0 end
	local ink=self:inked()
	if ink then
		-- (a new rank had its page at the end of its fight, Client/RankUp)
		if g.kind=="rank" and require(script.Parent.PageKit).enabled("fight") then return 0 end
		if ink:rise(g,self.picture) then
			local hold=require(script.Parent.GainInk).HOLD.level+.4
			self.moment=g;self.momentUntil=os.clock()+hold
			play("rise",if g.kind=="level" then 1 else .92,2)
			return hold
		end
	end
	self.momentUntil=os.clock()+FX.MOMENT+.5
	local calm=false
	pcall(function() calm=require(script.Parent.VfxKit).calm==true end)
	self.ink:announce(chapter,head,sub,FX.MOMENT,FX.dress(g,head,self.ink.chakra,self.ink.GOLD,calm))
	play("rise",if g.kind=="level" then 1 else .92,2)
	local character=Players.LocalPlayer and Players.LocalPlayer.Character
	FX.burst(character and character:FindFirstChild("HumanoidRootPart"),self.ink.chakra,if g.kind=="level" and not g.tier then 1 else 1.3)
	return FX.MOMENT+.4
end
function FX:showNews(n)
	local c=FX.cardOf(n)
	if not c then return 0 end
	self.showing=c;self.news=n
	local ink=self:inked()
	if ink and ink:tell(n,self.picture) then
		play("news",1)
		local hold=require(script.Parent.GainInk).HOLD.news
		local token={};self.newsToken=token
		task.delay(hold,function() if self.newsToken==token then self:tuck() end end)
		return hold+.5
	end
	-- (the goal may have changed since: a longer line moves the card under it)
	if self.placedFrom then self:place(self.placedFrom[1],self.placedFrom[2],self.placedFrom[3]) end
	local I=self.ink
	for _,x in self.cardIcon:GetChildren() do x:Destroy() end
	local icon=I.icon(self.cardIcon,c.icon,46,I.CREAM,I.chakra)
	pcall(function() for _,x in icon:GetDescendants() do if x:IsA("GuiObject") then x.ZIndex=32 end end end)
	self.cardHead.Text=c.head;self.cardHead.TextColor3=I.chakra
	self.cardTitle.Text=c.title;self.cardFoot.Text=c.foot
	self.cardStroke.Color=I.chakra;self.cardEdge.BackgroundColor3=I.chakra
	self.card.Visible=true
	self.cardBody.GroupTransparency=0
	self.cardScale.Scale=self.k or 1
	self.card.AnchorPoint=Vector2.new(1,0)
	self.card.Position=self.cardAt+UDim2.fromOffset(420*(self.k or 1),0)
	TweenService:Create(self.card,TweenInfo.new(.42,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=self.cardAt}):Play()
	play("news",1)
	self.glint.Position=UDim2.new(0,-70,.5,0)
	TweenService:Create(self.glint,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut,0,false,.45),{Position=UDim2.new(1,70,.5,0)}):Play()
	local token={};self.newsToken=token
	task.delay(FX.NEWS,function() if self.newsToken==token then self:tuck() end end)
	return FX.NEWS+.5
end
-- The card flies into the scroll, whose dot counts it.
function FX:tuck()
	self.newsToken=nil;self.showing=nil
	if self.ink.hud4 and self.drawn then self.drawn:tuck();self:countDots() return end
	local info=TweenInfo.new(.32,Enum.EasingStyle.Quart,Enum.EasingDirection.In)
	TweenService:Create(self.card,info,{Position=self.menuAt}):Play()
	TweenService:Create(self.cardScale,info,{Scale=.08}):Play()
	TweenService:Create(self.cardBody,info,{GroupTransparency=.5}):Play()
	task.delay(.33,function() if not self.newsToken then self.card.Visible=false;self:countDots() end end)
end
-- He clicked it: the page it speaks of.
function FX:take()
	local c,n=self.showing,self.news
	if not c then return end
	self:tuck()
	self.busyUntil=0
	local go=self.actions[c.open]
	if go then go(n) end
end

-- ------------------------------------------------------------------- the run
-- Every frame; `clear`: he walks the village and nothing is open.
function FX:step(clear)
	local now=os.clock()
	if not clear then
		self.ready=nil
		-- (a page opened over it: the card is tucked away, not lost)
		if self.showing then self:tuck();self.busyUntil=0 end
		if self.purse.Visible then self.purseToken=nil;self.purse.Visible=false end
		if self.drawn then
			-- (the level he was reading is over with it)
			if self.drawn.level then self.busyUntil=0;self.momentUntil=nil end
			self.drawn:hush()
		end
		return
	end
	-- (the DESIGN's screens turned off while one was there)
	if self.drawn and not self.ink.hud4 then self:inked() end
	self.ready=self.ready or now+FX.LEAD
	if now<self.ready or now<self.busyUntil or #self.queue==0 then
		if #self.queue==0 then self.shown=0 end
		return
	end
	-- the goal's band speaks: after it
	if self.ink.announcing and not (self.momentUntil and now<self.momentUntil) then return end
	-- what takes the whole screen waits for his feet, never in the middle of a leap; on a phone the news waits until the
	-- goal has been read (six seconds at most, for either)
	local ink=self:inked()
	if ink then
		local kind=self.queue[1].kind
		local held=if kind=="purse" then false elseif FX.LARGE[kind] then FX.aloft() else ink:crowded()
		if held then
			self.heldAt=self.heldAt or now
			if now-self.heldAt<FX.WAIT then return end
		end
	end
	self.heldAt=nil
	local q=table.remove(self.queue,1)
	local seconds=0
	if q.kind=="purse" then seconds=self:showPurse(q)
	elseif FX.LARGE[q.kind] then seconds=self:showMoment(q)
	elseif self.shown<FX.MOST then self.shown+=1;seconds=self:showNews(q) end
	self.busyUntil=now+seconds+FX.GAP
	if #self.queue==0 then self:countDots(true) end
end
return FX
