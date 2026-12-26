-- (DESIGN 19/12, passe commune 5, DEC-057, HUB-002) His kit in the street,
-- in the ink identity, without a HUD that stays (consigne du 18/12: no
-- permanent information):
--   * four seals, his kit's techniques (Client/HubFightClient's
--     Fight.current:techs()): an ink disc, the technique's drawn pictogram
--     in cream, a thin ring of his chakra when it is ready; cooling, the ink
--     fills it from the bottom with the seconds left; not paid, the drawing
--     fades and a red tick says so;
--   * above them, his chakra: a thin brush line of his colour
--     (NinjaStreetChakra / NinjaStreetChakraMax);
--   * a short note over them (« Not enough chakra », the training post's
--     count) in place of Roblox's notifications.
-- On a computer they stand light while he walks, whole while he uses them
-- (a key 1-4, Z, a cooldown, his chakra not full) and three seconds after.
-- On a phone they are his buttons: an arc above the jump button, light while
-- unused, a fifth seal to hold for the charge, and his strike, his dash and
-- his guard on a wider arc.
-- (DEV 21/12, François: « on a pas accès à notre kit de mouv et d'attaque en
-- jeu ») They used to come only once a key was pressed: nobody knew they were
-- there, and a phone had no strike. A walker with a new kit is also shown his
-- moves one at a time (Street.LESSON), each gone once he has done it.
-- Pure parts headless: tests/InkStreet.spec.luau.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local Logic=require(script.Parent.InkLogic)
local Text=require(Shared.Text)
local Controls=require(Shared.Controls)

local Street={}
Street.__index=Street
Street.SEAL=46          -- a seal (px, computer)
Street.GAP=10
Street.LINGER=3         -- after the last use (s): then they fade
Street.NOTE=2.6         -- a note's time on screen (s)
Street.IDLE_TOUCH=.4    -- a phone's seals at rest (transparency)
Street.IDLE=.42         -- a computer's (light, never gone: he has a kit)

local function id(name) return okA and UIAssets.id and UIAssets.id(name) or nil end
local function create(class,parent,props)
	local x=Instance.new(class)
	for k,v in props do x[k]=v end
	x.Parent=parent
	return x
end
local TITLE=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold)
local BODY=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold)

-- ------------------------------------------------------------------ pure
-- A seal's look from a technique's state (Fight.techState): {shade (0..1,
-- the cooling's ink from the bottom), seconds (text), faded, ready, tick}.
function Street.seal(t:any)
	if not t then return {shade=0,seconds="",faded=true,ready=false,tick=false} end
	-- (DEV 25/12) not learned yet: a padlock over its drawing, as on a duel's card
	if t.locked then return {shade=0,seconds="",faded=true,ready=false,tick=false,lock=true} end
	local gap=math.max(.01,t.gap or 1)
	local cooling=(t.left or 0)>0
	return {
		shade=if cooling then math.clamp(t.left/gap,0,1) else 0,
		seconds=if cooling then (if t.left>=1 then string.format("%d",math.ceil(t.left)) else string.format("%.1f",t.left)) else "",
		faded=cooling or not t.paid,ready=t.ready==true,tick=not t.paid and not cooling,
	}
end
-- Whether the seals show (computer): something is going on, or he used them
-- within LINGER seconds. `s`: {now, usedAt, charging, chakra, max, techs}.
function Street.wanted(s:any):boolean
	if s.charging then return true end
	if s.usedAt and s.now-s.usedAt<Street.LINGER then return true end
	if s.chakra and s.max and s.chakra<s.max-.5 then return true end
	for _,t in s.techs or {} do if (t.left or 0)>0 then return true end end
	return false
end
-- The phone's arc: the four seals and the charge round the jump button
-- (`jump` {x,y,w,h}, window px). Returns {[1..4]={x,y}, charge={x,y}, size}
-- (centres), clear of the RUN button on the jump's left (Client/HubLayout).
Street.ARC={90,110,130,150}
Street.ARC_CHARGE=75
function Street.arc(jump)
	local cx,cy=jump.x+jump.w/2,jump.y+jump.h/2
	local r=jump.w*1.72
	local size=math.floor(jump.w*.56)
	local out={size=size}
	for i,a in Street.ARC do
		local rad=math.rad(a)
		out[i]={x=cx+math.cos(rad)*r,y=cy-math.sin(rad)*r}
	end
	local rad=math.rad(Street.ARC_CHARGE)
	out.charge={x=cx+math.cos(rad)*jump.w,y=cy-math.sin(rad)*jump.w}
	return out
end

-- A phone's own strike, dash and guard, on a wider arc than the seals.
-- (23/12: the guard's stood under the map) lower and further out
Street.ARC_MOVES={Guard=121,Light=138,Dodge=157}
function Street.moves(jump)
	local cx,cy=jump.x+jump.w/2,jump.y+jump.h/2
	local r=jump.w*2.5
	local out={size=math.floor(jump.w*.68)}
	for name,a in Street.ARC_MOVES do
		local rad=math.rad(a)
		out[name]={x=cx+math.cos(rad)*r,y=cy-math.sin(rad)*r}
	end
	return out
end
-- (pure) The first line the arcs use: what comes over them ends above it.
function Street.top(jump)
	local arc,moves=Street.arc(jump),Street.moves(jump)
	return math.min(arc[1].y-arc.size*.5-20,moves.Guard.y-moves.size*.5)-6
end
-- (pure) And the first column they use.
function Street.left(jump) local moves=Street.moves(jump);return moves.Dodge.x-moves.size*.5-8 end
-- His moves, one at a time, in the order they are worth learning: the key (a
-- computer's, nil on a phone: the button is there) and the word.
Street.LESSON={
	{id="Light",key="CLICK",pad="□",word="STRIKE"},
	{id="Flip",key="SPACE x2",pad="×  ×",word="FLIP IN THE AIR",touch="JUMP TWICE"},
	{id="Tech",key="1  2  3  4",pad="R1 + □△○×",word="YOUR JUTSU",touch="A SEAL"},
	{id="Dodge",key="Q",pad="○",word="DASH"},
	{id="Leap",key="HOLD SPACE",pad="HOLD ×",word="LEAP TO A ROOF",touch="HOLD JUMP"},
	{id="Charge",key="HOLD Z",pad="HOLD L2",word="GATHER CHAKRA",touch="HOLD CHAKRA",touchWord="FILL YOUR LINE"},
}
-- (24/12) The key of a lesson for what he has in hand: a phone, a pad (its own names,
-- Shared/Controls), a keyboard (its own letters).
function Street.keyOf(lesson,touch,pad)
	if touch then return lesson.touch or "TAP" end
	return if pad then Controls.padText(lesson.pad) else Controls.localize(lesson.key)
end
Street.LESSON_UNTIL=10 -- his kit's mastery: past it he knows his moves
-- (pure) The next move to show: the first of LESSON not in `done`; nil when he
-- has done them all, or knows his kit.
function Street.lesson(done,mastery)
	if (mastery or 0)>=Street.LESSON_UNTIL then return nil end
	for i,step in Street.LESSON do if not done[step.id] then return step,i end end
	return nil
end

-- ------------------------------------------------------------------ build
-- (23/12, seen: the pictograms are drawn in black, on an ink disc they could not
-- be read) `paper`: a disc of paper under them, as the duel's own tags.
Street.PAPER=Color3.fromRGB(236,227,209)
-- (DESIGN 26/12, V6) behind the switch: a pebble of night ink (Client/InkArt), an ivory one for a
-- technique's drawing; the phone's moves by their pictogram, no word on them.
local V6=false
pcall(function() V6=require(script.Parent.PageKit).enabled() end)
Street.SIGNS={Light="strike",Dodge="dash",Guard="guard"}
local function sealFrame(parent,size,chakra,paper)
	local holder=create("Frame",parent,{BackgroundTransparency=1,Size=UDim2.fromOffset(size,size),AnchorPoint=Vector2.new(.5,.5)})
	local discId=id("nd_ink_disc")
	local disc
	if V6 then
		local I=require(script.Parent.Ink)
		disc=I.draw(holder,"disc",I.C.night,{Size=UDim2.fromScale(1.14,1.14),Position=UDim2.fromScale(-.07,-.07),ImageTransparency=.05})
		if paper then I.draw(holder,"disc",I.C.ivory,{Size=UDim2.fromScale(.92,.92),Position=UDim2.fromScale(.04,.04),Rotation=70}) end
	elseif discId then
		disc=create("ImageLabel",holder,{Image=discId,ImageColor3=Logic.INK,ImageTransparency=.12,BackgroundTransparency=1,Size=UDim2.fromScale(1.08,1.08),Position=UDim2.fromScale(-.04,-.04)})
		if paper then
			local p=create("Frame",holder,{BackgroundColor3=Street.PAPER,BorderSizePixel=0,Size=UDim2.fromScale(.84,.84),Position=UDim2.fromScale(.08,.08)})
			create("UICorner",p,{CornerRadius=UDim.new(.5,0)})
		end
	else
		disc=create("Frame",holder,{BackgroundColor3=if paper then Street.PAPER else Logic.INK,BackgroundTransparency=.15,BorderSizePixel=0,Size=UDim2.fromScale(1,1)})
		create("UICorner",disc,{CornerRadius=UDim.new(.5,0)})
	end
	-- the cooling's ink: it fills from the bottom inside a round clip
	local clip=create("CanvasGroup",holder,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=3})
	create("UICorner",clip,{CornerRadius=UDim.new(.5,0)})
	local shade=create("Frame",clip,{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.35,BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,0)})
	local pic=create("ImageLabel",holder,{BackgroundTransparency=1,ImageColor3=if paper then Color3.new(1,1,1) else Logic.CREAM,Size=UDim2.fromScale(.62,.62),Position=UDim2.fromScale(.19,.19),ZIndex=2})
	local word=create("TextLabel",holder,{BackgroundTransparency=1,Text="",TextColor3=if paper then Logic.INK else Logic.CREAM,FontFace=TITLE,TextScaled=true,Size=UDim2.fromScale(.8,.36),Position=UDim2.fromScale(.1,.32),ZIndex=2,Visible=false})
	local secs=create("TextLabel",holder,{BackgroundTransparency=1,Text="",TextColor3=Logic.CREAM,FontFace=TITLE,TextSize=math.floor(size*.42),Size=UDim2.fromScale(1,1),ZIndex=4})
	create("UIStroke",secs,{Color=Logic.INK,Thickness=2,Transparency=.2})
	local ringId=id("nd_ink_ring_small")
	local ring
	if ringId then
		ring=create("ImageLabel",holder,{Image=ringId,ImageColor3=chakra,BackgroundTransparency=1,Size=UDim2.fromScale(1.22,1.22),Position=UDim2.fromScale(-.11,-.11),ZIndex=5})
	else
		ring=create("Frame",holder,{BackgroundTransparency=1,Size=UDim2.fromScale(1.12,1.12),Position=UDim2.fromScale(-.06,-.06),ZIndex=5})
		create("UICorner",ring,{CornerRadius=UDim.new(.5,0)});create("UIStroke",ring,{Color=chakra,Thickness=2})
	end
	local key=create("TextLabel",holder,{BackgroundTransparency=1,Text="",TextColor3=Logic.CREAM,FontFace=BODY,TextSize=13,Size=UDim2.fromOffset(16,16),Position=UDim2.new(0,-4,0,-4),ZIndex=6})
	create("UIStroke",key,{Color=Logic.INK,Thickness=2})
	local tick=create("Frame",holder,{BackgroundColor3=Logic.SEAL,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,1,3),Size=UDim2.new(.42,0,0,3),ZIndex=6,Visible=false})
	create("UICorner",tick,{CornerRadius=UDim.new(.5,0)})
	return {holder=holder,disc=disc,shade=shade,pic=pic,word=word,secs=secs,ring=ring,key=key,tick=tick,wasReady=false}
end
local function setRing(ring,color,alpha)
	if ring:IsA("ImageLabel") then ring.ImageColor3=color;ring.ImageTransparency=alpha
	else local s=ring:FindFirstChildOfClass("UIStroke");if s then s.Color=color;s.Transparency=alpha end end
end

-- (DEV 26/12, after the DESIGN's check: « 1 2 3 4 » in the letters of before) With the switch, the letters of the new
-- screens: a key as it is on a keyboard, a line as it is said (Client/FightHud), no capitals.
local function inked(self)
	local I=require(script.Parent.Ink)
	local C,FONT=I.C,I.FONT
	local function stroke(label,thick)
		local s=label:FindFirstChildOfClass("UIStroke") or create("UIStroke",label,{})
		s.Color=C.night;s.Thickness=thick;s.Transparency=0;s.LineJoinMode=Enum.LineJoinMode.Round
	end
	-- (27/12, the DESIGN's run: « boutons blancs d'avant mêlés aux boutons encrés ») his four techniques are the duel's own seals
	-- (Client/FightHud.seal): blue ink, an ivory sign, a padlock, the ink that fills it again
	local Seal=require(script.Parent.FightHud)
	for i,s in self.seals do
		for _,g in s.holder:GetChildren() do if g:IsA("GuiObject") and g~=s.key then g.Visible=false end end
		local q=Seal.seal(s.holder,i,true)
		q.box.Position=UDim2.fromScale(.5,.5);q.box.Visible=true
		s.q=q
		local k=s.key
		k.BackgroundTransparency=0;k.BackgroundColor3=C.ivory;k.TextColor3=C.ink;k.FontFace=FONT.strong;k.TextSize=14
		k.Size=UDim2.fromOffset(18,18);k.Position=UDim2.fromOffset(-5,-5)
		local line=k:FindFirstChildOfClass("UIStroke");if line then line:Destroy() end
		create("UICorner",k,{CornerRadius=UDim.new(0,4)})
	end
	self.noteTitle.FontFace=FONT.strong;self.noteText.FontFace=FONT.half
	for _,g in self.note:GetChildren() do if not g:IsA("TextLabel") then g:Destroy() end end
	-- (its words are on the right: the stroke is drawn from there)
	require(script.Parent.FightHud).mirror(I.draw(self.note,"stroke",C.night,{Size=UDim2.new(1,40,1,34),Position=UDim2.fromOffset(-24,-17),ImageTransparency=.08,ZIndex=1}),720,132)
	self.lessonKey.FontFace=FONT.strong;self.lessonKey.BackgroundColor3=C.ivory;self.lessonKey.TextColor3=C.ink
	self.lessonWord.FontFace=FONT.strong;self.lessonWord.TextColor3=C.ivory;stroke(self.lessonWord,2)
	self.plain=Seal.plain
end
-- (pure) What the duel's seal shows of a technique of the street (Client/HubFightClient's techState).
function Street.view(t:any):any
	local left=t.left or 0
	return {left=left,part=if left>0 then 1-math.clamp(left/math.max(.01,t.gap or 1),0,1) else 1,ready=t.ready==true,poor=not t.paid,shut=t.locked==true,closed=false}
end
-- (pure) The new look's lesson: the key alone for its cap (none under a finger), and one sentence.
function Street.told(lesson,touch,key:string,plain):(string?,string)
	local does=string.gsub(plain(if touch then lesson.touchWord or lesson.word else lesson.word),"^%u",function(c) return string.char(string.byte(c)+32) end)
	local join=if lesson.id=="Tech" then ": " else " to "
	if touch then return nil,plain(key)..join..does end
	local raw=string.gsub(key,"^HOLD ","Hold ")
	local cap,how=require(script.Parent.CoachInk).split(raw)
	if how=="Two times" or raw=="×  ×" then cap,how=if raw=="×  ×" then "×" else cap,"Twice" end
	if not cap then cap,how=key,"" end
	return cap,if how=="" then plain(lesson.word) else (if how=="Hold it" then "Hold it" else how)..join..does
end

function Street.new(parent,getFight)
	local self=setmetatable({getFight=getFight,chakra=Logic.chakraOf(nil),usedAt=nil,touch=false,shown=0,noteUntil=0},Street)
	local root=create("CanvasGroup",parent,{Name="InkStreet",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),GroupTransparency=1,ZIndex=22})
	self.root=root
	self.seals={}
	for i=1,4 do
		local s=sealFrame(root,Street.SEAL,self.chakra,true)
		s.key.Text=tostring(i)
		s.button=create("TextButton",s.holder,{BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1.1,1.1),Position=UDim2.fromScale(-.05,-.05),ZIndex=8,Active=false})
		s.button.MouseButton1Down:Connect(function()
			if not self.touch then return end
			local f=self.getFight();if f then self.usedAt=os.clock();pcall(f.technique,f,i) end
		end)
		self.seals[i]=s
	end
	-- the charge (phone): hold it
	local c=sealFrame(root,Street.SEAL,self.chakra)
	c.key.Visible=false
	-- (23/12, seen at a phone's size: his emblem's spark, a speck on a grey disc) its word,
	-- the one of the duel's own button (Client/TouchControls)
	c.pic.Visible=false;c.word.Visible=true;c.word.Text="CHAKRA"
	if V6 then c.word.Visible=false;pcall(function() local I=require(script.Parent.Ink);task.spawn(function() I.ready();I.icon(c.holder,"chakra",10,I.C.ivory,{Size=UDim2.fromScale(.54,.54),Position=UDim2.fromScale(.23,.23),ZIndex=3}).Size=UDim2.fromScale(.54,.54) end) end) end
	c.word.Size=UDim2.fromScale(.84,.4);c.word.Position=UDim2.fromScale(.08,.3)
	c.button=create("TextButton",c.holder,{BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1.1,1.1),Position=UDim2.fromScale(-.05,-.05),ZIndex=8})
	c.button.MouseButton1Down:Connect(function() local f=self.getFight();if f then self.usedAt=os.clock();pcall(f.charge,f,true) end end)
	c.button.MouseButton1Up:Connect(function() local f=self.getFight();if f then pcall(f.charge,f,false) end end)
	c.button.MouseLeave:Connect(function() local f=self.getFight();if f and self.touch then pcall(f.charge,f,false) end end)
	c.holder.Visible=false
	self.chargeSeal=c
	-- a phone's strike, dash and guard
	self.moveSeals={}
	for name,word in {Light="STRIKE",Dodge="DASH",Guard="GUARD"} do
		local m=sealFrame(root,Street.SEAL,self.chakra)
		m.key.Visible=false;m.pic.Visible=false;m.word.Visible=true;m.word.Text=word
		if V6 then m.word.Visible=false;local I=require(script.Parent.Ink);I.sign(m.holder,Street.SIGNS[name],10,I.C.ivory,{ZIndex=3,Position=UDim2.fromScale(.22,.22)}).Size=UDim2.fromScale(.56,.56) end
		m.button=create("TextButton",m.holder,{BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1.1,1.1),Position=UDim2.fromScale(-.05,-.05),ZIndex=8})
		m.button.MouseButton1Down:Connect(function() local f=self.getFight();if f then self.usedAt=os.clock();if name=="Guard" then pcall(f.holdGuard,f,true) else pcall(f.press,f,name) end end end)
		if name=="Guard" then
			local function off() local f=self.getFight();if f then pcall(f.holdGuard,f,false) end end
			m.button.MouseButton1Up:Connect(off);m.button.MouseLeave:Connect(off)
		end
		m.holder.Visible=false
		self.moveSeals[name]=m
	end
	-- his chakra: a brush line over the seals
	local track=create("Frame",root,{Name="Chakra",BackgroundColor3=Logic.INK,BackgroundTransparency=.35,BorderSizePixel=0,Size=UDim2.fromOffset(200,5)})
	create("UICorner",track,{CornerRadius=UDim.new(.5,0)})
	local fill=create("Frame",track,{BackgroundColor3=self.chakra,BorderSizePixel=0,Size=UDim2.fromScale(1,1)})
	create("UICorner",fill,{CornerRadius=UDim.new(.5,0)})
	self.track,self.fill=track,fill
	-- the note: two lines on a smear of ink
	local note=create("Frame",root,{Name="Note",BackgroundTransparency=1,Size=UDim2.fromOffset(300,46),AnchorPoint=Vector2.new(1,1),Visible=false})
	local smearId=id("nd_ink_smear")
	if smearId then create("ImageLabel",note,{Image=smearId,ImageColor3=Logic.INK,ImageTransparency=.18,BackgroundTransparency=1,Size=UDim2.new(1,40,1,14),Position=UDim2.fromOffset(-20,-7),ScaleType=Enum.ScaleType.Stretch})
	else local w=create("Frame",note,{BackgroundColor3=Logic.INK,BackgroundTransparency=.25,BorderSizePixel=0,Size=UDim2.fromScale(1,1)});create("UICorner",w,{CornerRadius=UDim.new(0,10)}) end
	self.noteTitle=create("TextLabel",note,{BackgroundTransparency=1,Text="",TextColor3=self.chakra,FontFace=TITLE,TextSize=17,TextXAlignment=Enum.TextXAlignment.Right,Size=UDim2.new(1,-16,0,20),Position=UDim2.fromOffset(0,3),ZIndex=2})
	self.noteText=create("TextLabel",note,{BackgroundTransparency=1,Text="",TextColor3=Logic.CREAM,FontFace=BODY,TextSize=14,TextXAlignment=Enum.TextXAlignment.Right,Size=UDim2.new(1,-16,0,20),Position=UDim2.fromOffset(0,23),ZIndex=2,TextTruncate=Enum.TextTruncate.AtEnd})
	self.note=note
	-- the lesson: the key on its slip of paper, the move's word
	local lesson=create("Frame",root,{Name="Lesson",BackgroundTransparency=1,Size=UDim2.fromOffset(300,30),AnchorPoint=Vector2.new(1,1),Visible=false})
	local row=create("UIListLayout",lesson,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Right,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
	self.lessonRow=row
	self.lessonKey=create("TextLabel",lesson,{BackgroundColor3=Logic.CREAM,BorderSizePixel=0,Text="",TextColor3=Logic.INK,FontFace=TITLE,TextSize=16,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,26),LayoutOrder=1})
	create("UIPadding",self.lessonKey,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
	create("UICorner",self.lessonKey,{CornerRadius=UDim.new(0,3)})
	self.lessonWord=create("TextLabel",lesson,{BackgroundTransparency=1,Text="",TextColor3=Logic.CREAM,FontFace=TITLE,TextSize=19,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,26),LayoutOrder=2})
	create("UIStroke",self.lessonWord,{Color=Logic.INK,Thickness=2,Transparency=.1})
	self.lessonBox=lesson
	if V6 then pcall(inked,self) end
	Street.current=self
	self.conn=RunService.Heartbeat:Connect(function() pcall(self.step,self) end)
	return self
end

-- (V6) The engine's jump button, the walk's run: the same pebbles.
function Street.pebble(button,sign,lit)
	if not V6 or not button then return end
	local I=require(script.Parent.Ink)
	local p=button:FindFirstChild("Pebble")
	if not p then
		p=create("Frame",button,{Name="Pebble",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=button.ZIndex+1})
		I.draw(p,"disc",I.C.night,{Size=UDim2.fromScale(1.06,1.06),Position=UDim2.fromScale(-.03,-.03),ImageTransparency=.05,ZIndex=button.ZIndex+1})
		I.sign(p,sign,10,I.C.ivory,{Position=UDim2.fromScale(.23,.23),ZIndex=button.ZIndex+2}).Size=UDim2.fromScale(.54,.54)
		if button:IsA("ImageButton") then button.ImageTransparency=1;button:GetPropertyChangedSignal("ImageTransparency"):Connect(function() if button.ImageTransparency~=1 then button.ImageTransparency=1 end end) end
		if button:IsA("TextButton") then button.TextTransparency=1;button.BackgroundTransparency=1;for _,st in button:GetChildren() do if st:IsA("UIStroke") then st.Enabled=false end end end
	end
	p.disc.ImageColor3=if lit then I.C.red else I.C.night
end
function Street.touchSkin()
	if not V6 then return end
	pcall(function()
		local g=Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
		local jump=g and g:FindFirstChild("JumpButton",true)
		if jump then Street.pebble(jump,"jump") end
	end)
end
-- One of the duel's seals, `z` px wide.
function Street.fit(q,z:number)
	local F=require(script.Parent.FightHud)
	F.fitSeal(q,z,function(v) return v end,function(v) return math.max(v*F.EM,11) end)
end
-- Placement: the window `viewport`, Client/HubLayout's `jump` on a phone.
function Street:place(viewport,touch,jump,scale)
	self.touch=touch==true
	local k=scale or 1
	if self.touch and jump then
		task.delay(1,Street.touchSkin)
		local arc=Street.arc(jump)
		for i,s in self.seals do
			s.holder.Size=UDim2.fromOffset(arc.size,arc.size);s.holder.Position=UDim2.fromOffset(arc[i].x,arc[i].y)
			s.button.Active=true;s.button.Visible=true;s.key.Visible=false
			if s.q then
				Street.fit(s.q,arc.size)
				-- (a thumb asks for 44 px, whatever is drawn: Client/PageKit.LEAST)
				local b=math.max(arc.size*1.1,44)
				s.button.Size=UDim2.fromOffset(b,b);s.button.Position=UDim2.fromOffset((arc.size-b)/2,(arc.size-b)/2)
			end
		end
		local c=self.chargeSeal
		c.holder.Visible=true;c.holder.Size=UDim2.fromOffset(arc.size,arc.size);c.holder.Position=UDim2.fromOffset(arc.charge.x,arc.charge.y)
		-- his chakra: a short line over the arc's top
		local top=arc[1]
		self.track.Size=UDim2.fromOffset(arc.size*2.4,4);self.track.Position=UDim2.fromOffset(top.x-arc.size*1.2,top.y-arc.size*.5-14)
		local moves=Street.moves(jump)
		for name,m in self.moveSeals do
			m.holder.Visible=true;m.holder.Size=UDim2.fromOffset(moves.size,moves.size);m.holder.Position=UDim2.fromOffset(moves[name].x,moves[name].y)
		end
		-- (left of the arcs: over them stands the map)
		local at=UDim2.fromOffset(moves.Light.x-moves.size*.5-12,moves.Light.y+15)
		self.note.Position=at;self.lessonBox.Position=at
	else
		for _,m in self.moveSeals do m.holder.Visible=false end
		local size=math.floor(Street.SEAL*k)
		local gap=math.floor(Street.GAP*k)
		local right=viewport.X-28*k
		local y=viewport.Y-34*k-size/2
		for i,s in self.seals do
			s.holder.Size=UDim2.fromOffset(size,size)
			s.holder.Position=UDim2.fromOffset(right-size/2-(4-i)*(size+gap),y)
			s.button.Active=false;s.key.Visible=true
			if s.q then Street.fit(s.q,size) end
		end
		self.chargeSeal.holder.Visible=false
		local width=4*size+3*gap
		self.track.Size=UDim2.fromOffset(width,5);self.track.Position=UDim2.fromOffset(right-width,y-size/2-16*k)
		self.note.Position=UDim2.fromOffset(right,y-size/2-26*k)
		self.lessonBox.Position=UDim2.fromOffset(right,y-size/2-26*k)
	end
end
-- His chakra's colour (NinjaNature).
function Street:paint(nature)
	local ck=Logic.chakraOf(nature)
	if ck==self.chakra then return end
	self.chakra=ck
	self.fill.BackgroundColor3=ck;self.noteTitle.TextColor3=ck
	for _,s in self.seals do setRing(s.ring,ck,1) end
end
-- A short word over the seals, in place of a notification.
function Street:say(title,text,hold)
	self.noteTitle.Text=if self.plain then self.plain(tostring(title or "")) else Text.upper(tostring(title or ""))
	self.noteText.Text=tostring(text or "")
	self.noteUntil=os.clock()+(hold or Street.NOTE)
	self.usedAt=os.clock()
end
-- He used one (a key, Z): the seals come.
function Street:used() self.usedAt=os.clock() end
-- Whether the street's walk is on (set by Client/HubClient's showHud).
function Street:setWalking(on) self.walking=on==true end

-- (DEV 25/12) The padlock of a seal (Client/UI.padlock, the one of a duel's cards), made the
-- first time a technique is not learned yet.
function Street:lock(s,on)
	if on and s.padlock==nil then
		s.padlock=false
		pcall(function()
			local lock=require(script.Parent.UI).padlock(s.holder,UDim2.fromScale(.5,.5),Logic.INK,Street.PAPER,4)
			create("UIScale",lock,{Scale=.62})
			s.padlock=lock
		end)
	end
	if s.padlock then s.padlock.Visible=on end
end

function Street:step()
	local me=Players.LocalPlayer
	local f=self.getFight()
	local now=os.clock()
	local techs=(f and f.techs and f:techs()) or {}
	local chakra=me:GetAttribute("NinjaStreetChakra")
	local max=me:GetAttribute("NinjaStreetChakraMax")
	self:paint(me:GetAttribute("NinjaNature"))
	local hasKit=techs[1]~=nil
	local note=now<self.noteUntil
	-- what he has done of his kit since he came (Fight.done, the walk's flip and leap)
	local move=f and f.move
	local done=(f and f.done) or {}
	if move then if move.leapAt then done.Flip=true end;if move.lungeAt then done.Leap=true end end
	local lesson=if hasKit and self.walking then Street.lesson(done,me:GetAttribute("NinjaMastery")) else nil
	-- (24/12) a pad in hand: his jutsu's face buttons, the lesson's own
	local okPad,pad=pcall(function() return Controls.isGamepad(game:GetService("UserInputService"):GetLastInputType()) end)
	pad=okPad and pad and not self.touch
	if pad~=self.pad then
		self.pad=pad;self.lessonShown=nil
		for i,s in self.seals do s.key.Text=if pad then Controls.PadFace[i] or tostring(i) else tostring(i) end
	end
	if lesson~=self.lessonShown then
		self.lessonShown=lesson
		if lesson then
			self.lessonKey.Text=Street.keyOf(lesson,self.touch,pad)
			self.lessonWord.Text=if self.touch then lesson.touchWord or lesson.word else lesson.word
			if self.plain then
				local cap,line=Street.told(lesson,self.touch,self.lessonKey.Text,self.plain)
				self.lessonKey.Visible=cap~=nil;self.lessonKey.Text=cap or "";self.lessonWord.Text=line
			end
		end
	end
	self.lessonBox.Visible=lesson~=nil and not note
	local want=self.walking and (hasKit or note)
	local busy=note or lesson~=nil or Street.wanted({now=now,usedAt=self.usedAt,charging=f and f.charging,chakra=chakra,max=max,techs=techs})
	-- fade in fast, out slowly; light at rest
	local target=if not want then 1 elseif busy then 0 elseif self.touch then Street.IDLE_TOUCH else Street.IDLE
	local cur=self.root.GroupTransparency
	local d=target-cur
	cur+=d*(if d<0 then .25 else .06)
	if math.abs(target-cur)<.02 then cur=target end
	self.root.GroupTransparency=cur
	self.root.Visible=self.root.GroupTransparency<.99
	if not self.root.Visible then return end
	for i,s in self.seals do
		local t=techs[i]
		s.holder.Visible=t~=nil
		if t and s.q then
			local F=require(script.Parent.FightHud)
			local K=require(script.Parent.PageKit)
			F.fill(s.q,t.id,Street.view(t),F.sign(t.id),nil)
			K.spring(s.q.pop,0,.24,math.min(now-(s.seenAt or now),.05));s.seenAt=now
			s.q.scale.Scale=1+s.q.pop.x
		elseif t then
			local look=Street.seal(t)
			local picto=okA and UIAssets.iconName and id(UIAssets.iconName(t.id)) or nil
			s.pic.Image=picto or "";s.pic.Visible=picto~=nil
			s.word.Visible=picto==nil;s.word.Text=Text.upper(string.sub(t.name or t.id or "",1,6))
			s.pic.ImageTransparency=if look.lock then .82 elseif look.faded then .55 else 0
			s.word.TextTransparency=if look.lock then .82 elseif look.faded then .55 else 0
			self:lock(s,look.lock==true)
			s.shade.Size=UDim2.fromScale(1,look.shade)
			s.secs.Text=look.seconds
			s.tick.Visible=look.tick
			-- ready: his chakra's thin ring; the moment it comes back, a pop
			if look.ready and not s.wasReady then
				s.popAt=now
			end
			s.wasReady=look.ready
			local pop=s.popAt and now-s.popAt<.18
			setRing(s.ring,self.chakra,if look.ready then (if pop then 0 else .3) else 1)
			s.ring.Size=UDim2.fromScale(if pop then 1.34 else 1.22,if pop then 1.34 else 1.22)
			s.ring.Position=UDim2.fromScale(if pop then -.17 else -.11,if pop then -.17 else -.11)
		end
	end
	-- (the new look's have no ring at rest: the one he holds is lit)
	for _,m in self.moveSeals do setRing(m.ring,self.chakra,if self.plain then 1 else .7) end
	local c=self.chargeSeal
	if c.holder.Visible then setRing(c.ring,self.chakra,if f and f.charging then 0 elseif self.plain then 1 else .7) end
	local frac=if chakra and max and max>0 then math.clamp(chakra/max,0,1) else 1
	self.fill.Size=UDim2.fromScale(frac,1)
	self.track.Visible=hasKit and chakra~=nil
	self.note.Visible=note
end

return Street
