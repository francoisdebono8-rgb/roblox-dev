-- (DESIGN 26/12, V6: « le joueur doit pouvoir profiter pleinement du paysage ») What is written over
-- the village while he walks, after the audit. At rest: the painted map and the door of the menu,
-- nothing else. The rest comes when it says something new, and goes:
--   the goal      a stroke of night ink, laid from left to right, five seconds; it comes back when
--                 he stands still a while, and goes when he walks on
--   the place     its name under the map, when he enters it
--   the map       the village painted from its own plan (Client/MiniMap:paint), in a ring of ink
--   the menu      La Porte on a pebble of ink; its key beside it on a computer
-- Values: tools/design/atelier_v6/huds6.py. Driven by Client/InkHud (place, fill, show, announce)
-- when PageKit.enabled(). Presentation only.
local RunService=game:GetService("RunService")
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local Menu=require(script.Parent.PageMenu)
local C=I.C
local H={}
H.__index=H
H.HOLD=5.2   -- a new goal's time on the screen (s)
H.STILL=7    -- he stands still that long: the goal comes back
H.PLACE=4.2  -- a place's name (s)
H.TIME={come=.34,go=.24}
-- (pure) Whether the goal shows. `s`: {now, saidAt (the new goal's), stillAt (since when he stands), head}
function H.wants(s):boolean
	if (s.head or "")=="" then return false end
	if s.saidAt and s.now-s.saidAt<H.HOLD then return true end
	return s.stillAt~=nil and s.now-s.stillAt>H.STILL
end
-- (pure) How large a capital so that a line fits in `room` (both in px): `cap`, or less, never under 60 %.
function H.cap(cap:number,wide:number,room:number):number return if wide<=room then cap else math.max(cap*.6,cap*room/math.max(wide,1)) end
local function spring() return {x=0,v=0} end
function H.new(root,actions)
	local self=setmetatable({actions=actions or {},goal=spring(),name=spring(),press=spring(),k=1},H)
	local all=K.make("Frame",root,{Name="VillageHud",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=24})
	self.root=all
	-- the goal
	local g=K.make("Frame",all,{Name="Goal",BackgroundTransparency=1,Size=UDim2.fromOffset(10,10),Visible=false,ZIndex=24})
	self.goalFrame=g
	self.stroke=I.draw(g,"stroke",C.night,{ImageTransparency=.05,ZIndex=24})
	self.sweep=K.make("UIGradient",self.stroke,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.44,0),NumberSequenceKeypoint.new(.56,1),NumberSequenceKeypoint.new(1,1)})})
	self.sign=I.sign(g,"way",40,C.ivory,{ZIndex=25})
	-- (what he reads as he walks is in Inter: the cut letters are for the great moments)
	self.head=I.text(g,"",26,"strong",C.ivory,{ZIndex=25})
	self.sub=I.text(g,"",16,"body",C.haze,{ZIndex=25})
	-- (27/12, the DESIGN's run: « l'objectif se lit mal sur un mur clair ») the ink has gaps: the letters have a line of their own
	self.halos={}
	for i,t in {self.head,self.sub} do self.halos[i]=K.make("UIStroke",t,{Color=C.night,Thickness=2,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual}) end
	-- the map's ring, the place's name on its own stroke
	local ring=K.make("Frame",all,{Name="Ring",BackgroundTransparency=1,ZIndex=26})
	self.ring=ring
	I.draw(ring,"ring",C.night,{Size=UDim2.fromScale(1,1),ZIndex=26})
	local n=K.make("Frame",ring,{Name="Place",BackgroundTransparency=1,ZIndex=27,Visible=false})
	self.nameFrame=n
	self.nameStroke=I.draw(n,"stroke",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.05,ZIndex=27})
	self.nameText=I.text(n,"",16,"half",C.ivory,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,.94),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=28})
	-- the menu
	local b=K.make("TextButton",all,{Name="Menu",AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=true,ZIndex=26})
	self.button=b
	local pebble=K.make("Frame",b,{Name="Pebble",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),ZIndex=26})
	self.pebble=pebble
	I.draw(pebble,"disc",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.04,ZIndex=26})
	self.mark=I.shape(pebble,"mark",C.ivory,{Position=UDim2.fromScale(.22,.24),Size=UDim2.fromScale(.56,.52),ZIndex=27})
	local key=K.make("TextLabel",b,{Name="Key",BackgroundColor3=C.ivory,BorderSizePixel=0,Text="N",TextColor3=C.ink,FontFace=I.FONT.strong,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.86,.84),Size=UDim2.fromOffset(20,20),TextSize=13,ZIndex=28})
	K.corner(key,4);self.key=key
	local function over(on) self.hot=on end
	b.MouseEnter:Connect(function() over(true) end);b.MouseLeave:Connect(function() over(false) end)
	b.SelectionGained:Connect(function() over(true) end);b.SelectionLost:Connect(function() over(false) end)
	b.Activated:Connect(function() self.press.x=-1;self.press.v=0;if self.actions.toggle then self.actions.toggle() end end)
	b.MouseButton1Down:Connect(function() self.down=true end)
	b.MouseButton1Up:Connect(function() self.down=nil end)
	b.MouseLeave:Connect(function() self.down=nil end)
	-- (what the village tells him comes where the goal is said: Client/Say)
	pcall(function() require(script.Parent.Say).hud=self end)
	self.conn=RunService.Heartbeat:Connect(function(dt) if self.root.Visible then pcall(self.step,self,math.min(dt,.05)) end end)
	return self
end
-- Where each piece is (Client/HubLayout's `ink`).
function H:place(L,touch)
	local N=L.ink
	if not N then return end
	local k=N.scale
	self.k,self.touch=k,touch==true
	pcall(function() require(script.Parent.Say).place(N) end)
	local function px(v) return math.floor(v*k+.5) end
	self.px=px
	self.ring.Position=UDim2.fromOffset(math.floor(N.map.x),math.floor(N.map.y));self.ring.Size=UDim2.fromOffset(N.map.w,N.map.h)
	local fs=math.max(if touch then 13 else 14,px(19))
	self.nameText.TextSize=fs
	self.nameFrame.AnchorPoint=Vector2.new(.5,0);self.nameFrame.Position=UDim2.new(.5,0,1,-px(6))
	local size=math.max(touch and 48 or 40,px(66))
	-- beside the map: under it there is only the landscape
	local x=N.map.x-size-px(12)
	self.button.Position=UDim2.fromOffset(math.floor(x),math.floor(N.map.y+px(4)));self.button.Size=UDim2.fromOffset(size,size)
	self.key.Visible=not touch
	self.at=Vector2.new(N.pill.x,N.pill.y);self.room=x-N.pill.x-px(20)
	self.wordFor=nil;self:words()
end
function H:words()
	local px=self.px
	if not px or not self.d then return end
	local head=if (self.d.head or "")~="" then self.d.head else ""
	local sub=Menu.words(Menu.commas(self.d.sub))
	local key=head.."|"..sub.."|"..self.k.."|"..tostring(self.room)
	if key==self.wordFor then return end
	self.wordFor=key
	local small=self.touch
	local fs=math.max(17,px(29))
	local left=px(68)
	local room=math.max(160,(self.room or 500)-left-px(40))
	self.head.Text=Menu.words(head);self.head.TextSize=fs
	local fit=H.cap(fs,self.head.TextBounds.X,room)
	if fit<fs then self.head.TextSize=math.floor(fit);fs=math.floor(fit) end
	self.head.Position=UDim2.fromOffset(left,px(18));self.head.Size=UDim2.fromOffset(0,math.ceil(fs*1.2))
	self.sub.Text=sub;self.sub.Visible=sub~=""
	local fine=math.max(14,px(19))
	self.sub.TextSize=fine;self.sub.Size=UDim2.fromOffset(0,math.ceil(fine*1.3));self.sub.Position=UDim2.fromOffset(left,px(18)+math.ceil(fs*1.2)+px(3))
	local w=math.max(self.head.TextBounds.X,self.sub.TextBounds.X,px(120))
	self.goalFrame.Size=UDim2.fromOffset(left+w+px(90),px(94))
	-- (its ink is full to .72 of its length, dry after: every word stays on what is full)
	self.stroke.Position=UDim2.fromOffset(-px(54),-px(12));self.stroke.Size=UDim2.fromOffset(math.ceil((left+w+px(54+10))/.72),px(122))
	self.sign.Position=UDim2.fromOffset(px(8),px(22));self.sign.Size=UDim2.fromOffset(px(48),px(48))
	self.fresh=true
end
function H:fill(d)
	self.d=d
	if d.menuKey then self.key.Text=d.menuKey end
	self:words()
end
-- Another line is read where the goal is (Client/Say), or where a phone has room for one of the two (Client/GainInk): it waits.
function H:hush(who:string,on:boolean)
	self.quiet=self.quiet or {}
	self.quiet[who]=on or nil
end
-- A new goal: it is laid; it goes by itself.
function H:say() self.saidAt=os.clock();self.stillAt=nil end
function H:entered(name)
	if not name or name=="" or name==self.placed then return end
	self.placed=name
	self.nameText.Text=Menu.line(name)
	task.defer(function() self.nameFrame.Size=UDim2.fromOffset(self.nameText.TextBounds.X+(self.px and self.px(56) or 40),math.floor(self.nameText.TextSize*2)) end)
	self.placeAt=os.clock()
end
-- `s`: Client/InkHud:show's.
function H:show(s,walk,clear)
	self.root.Visible=walk and not s.panel and not s.menu
	self.clear=clear
	self.mapOn=s.map==true
	self.ring.Visible=self.mapOn
end
function H:step(dt)
	local now=os.clock()
	-- does he stand?
	local char=game:GetService("Players").LocalPlayer.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local v=root and (root.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude or 0
	if v>2 then self.stillAt=nil elseif not self.stillAt then self.stillAt=now end
	K.still=K.reduced()
	local want=self.clear and not (self.quiet and next(self.quiet)) and H.wants({now=now,saidAt=self.saidAt,stillAt=self.stillAt,head=self.d and self.d.head})
	local a=K.spring(self.goal,if want then 1 else 0,if want then H.TIME.come else H.TIME.go,dt)
	local named=self.placeAt~=nil and now-self.placeAt<H.PLACE
	local b=K.spring(self.name,if named then 1 else 0,if named then .26 else .4,dt)
	local c=K.spring(self.press,if self.down then -1 elseif self.hot then 1 else 0,if self.down then .09 else .17,dt)
	K.still=nil
	if a or self.fresh then
		self.fresh=nil
		local u=self.goal.x
		local px=self.px or function(n) return n end
		self.goalFrame.Visible=u>.01
		self.goalFrame.Position=UDim2.fromOffset((self.at and self.at.X or 16)-px(26)*(1-u),self.at and self.at.Y or 40)
		-- laid from the left when it comes; it fades whole when it goes
		self.sweep.Offset=Vector2.new(if want then -1.1+1.7*u else .6,0)
		self.stroke.ImageTransparency=if want then .05 else 1-.95*u
		local t=1-math.clamp(u*1.9-.9,0,1)
		self.sign.ImageTransparency=t;self.sub.TextTransparency=t;self.head.TextTransparency=t
		for _,h in self.halos do h.Transparency=t end
	end
	if b then
		local u=self.name.x
		self.nameFrame.Visible=u>.01
		self.nameStroke.ImageTransparency=1-.95*u;self.nameText.TextTransparency=1-u
	end
	if c then local s=1+.09*self.press.x;self.pebble.Size=UDim2.fromScale(s,s);self.mark.ImageColor3=C.ivory:Lerp(Color3.new(1,1,1),math.max(0,self.press.x)) end
end
return H
