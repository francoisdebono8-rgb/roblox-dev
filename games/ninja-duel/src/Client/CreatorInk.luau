-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/creation*.svg, ECRANS.md « Création du ninja ») WHO ARE
-- YOU? The guard at the great gate wants a face. The street he is about to enter, out of focus; him in front of it, whole, in
-- what he tries; the blade; in the night at its right, heads to choose from, and they are his own: with each hair, in each
-- colour, with the headband or not. A piece of clothing is looked at on him too, from near, in the same discs.
-- Client/CreatorPanel holds this page: what can be chosen, what he has chosen and what is sent are its own. Behind the DESIGN's
-- switch: off, that panel shows its card.
--   page:show(), :hide(), :shown(), :holds() (the lens is this page's own: Client/HubClient), :turn(step) (another word)
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Menu=require(script.Parent.PageMenu)
local Page=require(script.Parent.DuelPage)
local Cast=require(script.Parent.PageCast)
local C=I.C
local Q={}
Q.__index=Q

-- ------------------------------------------------------------------ the mock-ups' places
-- (he is held by the left edge, what is chosen by the right one, the title and its words by the top, the actions by the foot;
-- the heads and what is said of them stay in the middle)
--   blade  where it is at the head and at the foot of the screen (parts of its width), its own width
--   him    where his body stands (its middle), the side of his picture, its top
--   disc   the first one's corner, its side, the steps to the next one and to the next row, how much a row goes left
--   turn   the two chevrons: their middles, their side; marks: where the last one is, their middle, their step, their side
Q.WIDE={w=1600,h=900,blade={.62,.44,12.8},him={534,996,-49},stroke={46,72,520,96},say={96,126,25},title={980,58,58},tabs={944,170,21,38,8,9},
	disc={960,216,150,178,172,26},under={.2,1.02,.6,9},name={904,606,26},line={904,638,19},turn={894,1530,377,30},marks={1432,597,26,10},
	chance={912,744,20,872,722,28},go={1240,790,318,66,1384.7,831.6,23,1202,810,28},ridges={.42,.56,.60,.46},brush={952,-108,666}}
Q.PHONE={w=844,h=390,blade={.56,.42,6.3},him={228,432,-21},stroke={-6,40,268,50},say={14,69,14.5},title={472,16,28},tabs={468,76,15,24,6,6},
	disc={476,92,82,104,92,6},under={.2,1.02,.6,6},name={468,302,17},line={468,321,13.5},turn={437,806,179,22},marks={816,298,17,7},
	chance={468,358,15},go={640,330,192,50,727.4,361.5,16},ridges={.42,.56,.60,.46},brush={563.2,-46.8,288.6}}
Q.CUT={gap=.5/14,shift=1.15/14}
Q.SLICES=14 -- the ridges stop at the blade: cut in as many
Q.TURN=20   -- how much of his side is seen (degrees)
Q.HANGS=1   -- the disc under which he puts his clothes on: always one that is on the screen
Q.HEAD,Q.SOLE=.2,.933 -- in his picture, from its top: his skull, his soles. What stands on his head has the rest
Q.FOV=18
Q.TIME={open=.34,close=.24,lift=.22,change=.18}
Q.PAUSE=.16 -- he has stopped choosing: the clothes are put on him (s)
Q.SIT=.2    -- they sit on the copy before it is copied again
Q.SWAP=.3   -- the new one is drawn that long under the one he was
Q.QUIET=.6  -- he stays on a choice: a word on it
Q.PULL=46   -- px of a finger that slides: another six
Q.WHEEL=.16 -- s between two turns of a wheel
Q.VEIL=.12
Q.BLUR=9
Q.EYE=Vector3.new(0,7.2,-8) -- the lens, from where one comes in (the street is ahead of it)
Q.PALE,Q.DIM,Q.RIDGES,Q.BRUSH=Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#5E79C4"),Color3.fromHex("#4A66B8")
-- what a disc shows of a slot: a piece of clothing from near, else his head
Q.PIECE={top=true,bottom=true,feet=true}
-- what is on him in a disc: only what is seen there
Q.SEEN={top={"top","bottom"},bottom={"top","bottom","feet"},feet={"bottom","feet"}}
Q.BUST={"top","headband","hair"}

-- ------------------------------------------------------------------ pure
function Q.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then Q.PHONE else Q.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- The blade is held by the right edge with what is written there, and goes on at its own slant in a taller window: where it is
-- at a height of the screen (px), and its slant (radians).
function Q.edge(M,w:number,u:number,y:number):number return w-M.w*u*(1-M.blade[1])-M.w*(M.blade[1]-M.blade[2])*y/M.h end
function Q.lean(M):number return math.atan(M.w*(M.blade[1]-M.blade[2])/M.h) end
-- What a word shows, three by three: a kind of clothing starts its own row.
function Q.rows(step,options):{{any}}
	local out={}
	for _,slot in step.slots do
		for i,o in options(slot) do
			if (i-1)%3==0 then table.insert(out,{}) end
			table.insert(out[#out],{slot=slot,id=o.id,name=o.name})
		end
	end
	return out
end
-- Where a choice is: its row, its place in it.
function Q.find(rows,slot:string,id:string?):(number,number)
	for r,row in rows do for c,q in row do if q.slot==slot and q.id==(id or "") then return r,c end end end
	for r,row in rows do if row[1].slot==slot then return r,1 end end
	return 1,1
end
-- One step from there: {slot, id, pick}. Along a row it goes on to the next one of the same kind; another kind is only looked
-- at (what he wears of it stays).
function Q.beside(rows,picks,slot:string,x:number,y:number):any?
	local r,c=Q.find(rows,slot,picks[slot])
	if y~=0 then
		local row=rows[r+y]
		if not row then return nil end
		if row[1].slot~=slot then return {slot=row[1].slot,id=picks[row[1].slot]} end
		local q=row[math.min(c,#row)]
		return {slot=q.slot,id=q.id,pick=true}
	end
	local row,at=rows[r],c+x
	if at<1 then row=rows[r-1];at=row and #row or 0 elseif at>#row then row=rows[r+1];at=1 end
	local q=row and row[at]
	if not q or q.slot~=slot then return nil end
	return {slot=q.slot,id=q.id,pick=true}
end
-- « GENIN TUNIC • NAVY » → « Genin tunic, navy ». He speaks for himself here: « My own colour ».
function Q.written(name:string?):string return (string.gsub(F.plain(Menu.commas(name)),"^Your own","My own")) end
-- What he does with what he tries: he looks at it where it is on him (Client/Dressing, D.REACT), then holds his hand out again.
Q.REST="PalmOn"
Q.DOWN={{"Down",.24},{"DownOn",.62},{"DownOn",.92},{"B",1.26}} -- (a tunic: there he pulls its sleeve; his hand is held out here)
function Q.moves(react):{any}
	local out={{Q.REST,0}}
	for _,m in react or {} do table.insert(out,{if m[1]=="B" then Q.REST else m[1],m[2]}) end
	if out[#out][1]~=Q.REST then table.insert(out,{Q.REST,out[#out][2]+.4}) end
	return out
end
-- The lens for his picture: his soles and his skull where the page wants them, whatever stands on his head.
function Q.lens(low:number,top:number,turn:number):CFrame
	local span=(top-low)/(Q.SOLE-Q.HEAD)
	local mid=Vector3.new(0,top-span*(.5-Q.HEAD),0)
	local a=math.rad(turn)
	return CFrame.lookAt(mid+Vector3.new(-math.sin(a),.03,-math.cos(a)).Unit*(span/2/math.tan(math.rad(Q.FOV)/2)),mid)
end
-- The first sentence of a line.
function Q.sentence(line:string?):string return if line then (string.match(line,"^[^%.!%?]+[%.!%?]") or line) else "" end
local function quoted(line:string?):string return if line and line~="" then "“"..line.."”" else "" end
local function ease(t:number,from:number,long:number):number return Page.ease(t,from,long) end

-- ------------------------------------------------------------------ making
function Q.new(panel)
	local gui=panel.gui
	local self=setmetatable({panel=panel,gui=gui,open=false,tab=2,slot="hair",at=1,heads={},turned={x=0,v=0},want=0,quips={}},Q)
	local glass=K.glassOf(gui)
	local ground=K.make("Frame",glass,{Name="CreatorGround",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if glass~=gui then 50 else 77})
	self.ground=ground
	self.veil=K.make("Frame",ground,{Name="Veil",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=1})
	-- the night, held by the blade: they come together
	local hold=K.make("Frame",ground,{Name="Hold",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2})
	self.hold=hold
	self.night=K.make("Frame",hold,{Name="Night",BackgroundColor3=C.night,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=2})
	self.ridges={};for i=1,Q.SLICES do self.ridges[i]=I.draw(hold,"ridges",Q.RIDGES,{ImageTransparency=.74,ZIndex=3}) end
	self.brush=I.draw(hold,"sp_dressing",Q.BRUSH,{ImageTransparency=.45,ZIndex=4})
	self.blade=K.make("Frame",hold,{Name="Blade",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=5})
	-- (every click stops here: none reaches the gate behind)
	local root=K.make("TextButton",gui,{Name="CreatorPage",Text="",AutoButtonColor=false,Selectable=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true,ZIndex=78})
	self.root=root
	self.stage=K.make("Frame",root,{Name="Him",BackgroundTransparency=1,ZIndex=2})
	self.stroke=I.draw(root,"stroke",C.night,{Name="Stroke",ImageTransparency=1,ZIndex=3})
	self.guard=F.words(root,25,"strong",C.ivory,{Name="Guard",ZIndex=4})
	self.words={}
	for i,step in panel.STEPS do
		local w=F.words(root,21,"strong",Q.DIM,{Name="Tab_"..step.id,Text=Menu.words(step.name),ZIndex=6})
		self.words[i]={word=w,button=self:press("Go_"..step.id,function() self:turnTo(i) end)}
	end
	self.under=I.shape(root,"ligne",C.ivory,{Name="Under",ZIndex=6})
	for i=1,6 do
		local h=Cast.head(root,6,{})
		h.line=I.shape(h.box,"ligne",C.ivory,{Name="Chosen",ZIndex=12})
		h.on,h.near={x=0,v=0},{x=0,v=0}
		h.button=self:press("Choice"..i,function() self:choose(i) end)
		h.button.Selectable=false
		self:slides(h.button)
		self.heads[i]=h
	end
	self.name=F.words(root,26,"strong",C.ivory,{Name="Choice",ZIndex=6});self.line=F.words(root,19,"body",Q.PALE,{Name="Said",ZIndex=6})
	self.turns={}
	for i,step in {-1,1} do
		self.turns[i]={icon=I.icon(root,"chevron",10,C.ivory,{Name="Turn",AnchorPoint=Vector2.new(.5,.5),Rotation=if step>0 then 180 else 0,ZIndex=6}),button=self:press(if step>0 then "More" else "Less",function() self:leaf(step) end)}
		self.turns[i].button.Selectable=false
	end
	self.marks={}
	self.chance=F.words(root,20,"half",C.ivory,{Name="Chance",Text="Surprise me",ZIndex=6});self.chanceKey=F.key(root,C.ivory,C.ink)
	self.chanceButton=self:press("Surprise",function() self:surprise() end);self.chanceButton.Selectable=false
	self.red=I.shape(root,"trait",C.red,{Name="Red",ZIndex=9})
	self.redWord=F.words(root,23,"strong",Color3.new(1,1,1),{Name="ThatsMe",Text="That's me",AutomaticSize=Enum.AutomaticSize.None,AnchorPoint=Vector2.new(.5,0),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=10})
	self.redKey=F.key(root,C.ivory,C.ink)
	self.button=self:press("Me",function() self:go() end)
	-- he is turned round by hand
	self:slides(root)
	UIS.InputBegan:Connect(function(input,processed) if self.open then self:key(input.KeyCode,processed) end end)
	pcall(function()
		UIS.InputChanged:Connect(function(input) if self.open then self:moved(input) end end)
		UIS.InputEnded:Connect(function(input) if self.open then self:let(input) end end)
	end)
	self.conn=RunService.RenderStepped:Connect(function(dt)
		if not (self.open or self.leaving or self.lifting) then return end
		local ok,err=pcall(self.step,self,math.min(dt,.05))
		if not ok and self.told~=err then self.told=err;warn("[CreatorInk] "..tostring(err)) end
	end)
	return self
end
function Q:press(name:string,act)
	local b=K.make("TextButton",self.root,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=20})
	b.Activated:Connect(act)
	return b
end

-- ------------------------------------------------------------------ on, off
function Q:shown():boolean return self.open end
function Q:holds():boolean return self.open or self.leaving~=nil end
function Q:show()
	if self.open then return end
	self.open=true;self.leaving,self.lifting=nil,nil
	self.t0=os.clock();self.still=K.reduced()
	self.seen=nil;self.want=0;self.turned.x,self.turned.v=0,0
	self.wanted,self.asked=nil,nil
	self.said_,self.sayAt,self.saidAt=nil,nil,nil
	self.ground.Visible=true;self.root.Visible=true;self.hold.Visible=true
	self:street(true)
	-- (as he is, at once: what he tries comes over him)
	local me=Players.LocalPlayer
	self:body(me and me.Character,{{"Palm",.30},{Q.REST,.62}})
	self:turnTo(2,true)
	self:focus()
	K.sound("open")
end
function Q:hide()
	if not self.open then return end
	self.open=false
	self.leaving=os.clock()
	self.held,self.drag=nil,nil
	K.sound("close")
	pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.root) then GS.SelectedObject=nil end end)
	if self.still then self:gone() end
end
-- All of it has left: the lens is his again, the copies are let go. (The night is whole at that moment, and lifts then: the
-- engine lights a place it was not drawing for a frame or two without a shadow, a white flash at the cut.)
function Q:gone()
	self.leaving=nil
	self.root.Visible=false;self.hold.Visible=false
	self.lifting=if self.still then nil else os.clock()
	self.ground.Visible=self.lifting~=nil
	self:street(false)
	for _,b in {self.him,self.next} do pcall(function() b.body:gone() end);b.holder:Destroy() end
	self.him,self.next=nil,nil
	for _,h in self.heads do h:who(nil);h:gone() end
	Cast.drop()
end
-- The street behind him: from where one comes in, looking at what is ahead.
function Q:street(on:boolean)
	pcall(function()
		local cam=workspace.CurrentCamera
		if on then
			local Map=require(Shared.HubMap)
			local gate=Map.Spawns.gate
			local face=gate.face.Unit
			local eye=Map.Origin+gate.at+Vector3.new(0,Q.EYE.Y,0)-face*Q.EYE.Z
			self.was={at=cam.CFrame,fov=cam.FieldOfView}
			cam.CameraType=Enum.CameraType.Scriptable
			cam.CFrame=CFrame.lookAt(eye,eye+face*40+Vector3.new(0,3.5,0));cam.FieldOfView=58
			self.blur=self.blur or K.make("BlurEffect",game:GetService("Lighting"),{Name="NinjaCreatorBlur",Size=0,Enabled=false})
			self.blur.Size=Q.BLUR;self.blur.Enabled=true
		elseif self.was then
			cam.CFrame=self.was.at;cam.FieldOfView=self.was.fov
			cam.CameraType=Enum.CameraType.Custom
			self.was=nil
			if self.blur then self.blur.Enabled=false end
		end
	end)
end
function Q:focus()
	if Page.hand()~="pad" then return end
	task.defer(function() pcall(function() if self.open then game:GetService("GuiService").SelectedObject=self.button end end) end)
end

-- ------------------------------------------------------------------ choosing
function Q:step_() return self.panel.STEPS[self.tab] end
function Q:turnTo(i:number,fresh:boolean?)
	if not self.panel.STEPS[i] or (i==self.tab and not fresh) then return end
	self.tab=i
	local step=self:step_()
	self.rows_=Q.rows(step,self.panel.options)
	self.slot=step.slots[1]
	self.at=nil
	self:look(true)
	if not fresh then K.sound("brush") end
end
function Q:turn(step:number) local n=#self.panel.STEPS;self:turnTo((self.tab-1+step)%n+1) end
function Q:leaves():number return math.ceil(#self.rows_/2) end
-- The six he sees: the ones with what he looks at, or the next six.
function Q:look(come:boolean?)
	local r=Q.find(self.rows_,self.slot,self.panel.picks[self.slot])
	local at=(r-1)//2+1
	if at~=self.at then self.at=at;come=true end
	self:fill(come)
end
function Q:leaf(step:number)
	local to=math.clamp(self.at+step,1,self:leaves())
	if to==self.at then return end
	self.at=to
	-- (another kind of clothing: what he wears of it is what is looked at)
	local here,other=false,nil
	for r=to*2-1,to*2 do local row=self.rows_[r];if row then other=other or row[1].slot;here=here or row[1].slot==self.slot end end
	if not here and other then self.slot=other end
	self:fill(true,step)
	K.sound("paper")
end
-- Who hangs in each disc. `come`: they are new there.
function Q:fill(come:boolean?,way:number?)
	local picks=self.panel.picks
	self.shown_={}
	for i,h in self.heads do
		local row=self.rows_[(self.at-1)*2+(i-1)//3+1]
		local q=row and row[(i-1)%3+1] or nil
		self.shown_[i]=q or false
		h.choice=q
		if q then
			local wears=table.clone(picks);wears[q.slot]=q.id
			local ids,paint=self.panel.wearing(wears,Q.SEEN[q.slot] or Q.BUST)
			h:who({look=ids.."|"..(if paint then paint:ToHex() else ""),ids=ids,paint=paint,part=if Q.PIECE[q.slot] then q.slot else nil})
			h.mood=if picks[q.slot]==q.id then "joy" else "calm"
		else h:who(nil) end
	end
	if come then self.came=os.clock();self.way=way or 0 end
	self.laid=nil
end
function Q:pick(slot:string,id:string?)
	local picks=self.panel.picks
	local same=picks[slot]==id
	self.slot=slot
	if not same then
		picks[slot]=id
		self.trying=slot
		self.said_=nil;self.sayAt=os.clock()+Q.QUIET
		K.sound(if Q.PIECE[slot] then "cloth" else "brush")
	end
	self:look()
end
function Q:choose(i:number)
	-- (a finger that slid is no choice)
	if self.slid then return end
	local h=self.heads[i]
	if h and h.choice then self:pick(h.choice.slot,h.choice.id) end
end
function Q:move(x:number,y:number)
	local to=Q.beside(self.rows_,self.panel.picks,self.slot,x,y)
	if not to then return end
	if to.pick then self:pick(to.slot,to.id) else self.slot=to.slot;self:look() end
end
function Q:surprise()
	self.panel:roll()
	self.trying="set"
	self.said_=self:quip();self.sayAt=nil;self.saidAt=os.clock()
	K.sound("cloth")
	self:look()
end
-- A word on what he tries: all of them in turn, none twice in a row.
function Q:quip():string?
	local all=self.panel.WORDS.quips or {}
	if #self.quips==0 then
		for i,q in all do self.quips[i]=q end
		for i=#self.quips,2,-1 do local j=math.random(1,i);self.quips[i],self.quips[j]=self.quips[j],self.quips[i] end
		if self.quips[#self.quips]==self.lastQuip and #self.quips>1 then self.quips[#self.quips],self.quips[1]=self.quips[1],self.quips[#self.quips] end
	end
	self.lastQuip=table.remove(self.quips)
	return self.lastQuip
end
function Q:go() if self.open then self.panel:finish() end end

function Q:key(key,processed:boolean?)
	local E=Enum.KeyCode
	-- (a pad's A presses what is selected, the red; L1 and R1 are Client/PadFocus's)
	if key==E.ButtonX then self:surprise();return end
	local x=if key==E.DPadLeft then -1 elseif key==E.DPadRight then 1 else 0
	local y=if key==E.DPadUp then -1 elseif key==E.DPadDown then 1 else 0
	if x==0 and y==0 and not processed then
		if key==E.Return or key==E.KeypadEnter then self:go();return end
		if key==E.X then self:surprise();return end
		if key==E.Q then self:turn(-1);return elseif key==E.E then self:turn(1);return end
		x=if key==E.Left then -1 elseif key==E.Right then 1 else 0
		y=if key==E.Up then -1 elseif key==E.Down then 1 else 0
	end
	if x~=0 or y~=0 then self:move(x,y) end
end
-- A finger that slides over the heads, a hand that turns him, a wheel, a stick.
function Q:slides(b)
	pcall(function()
		b.InputBegan:Connect(function(input)
			local T=Enum.UserInputType
			if input.UserInputType~=T.Touch and input.UserInputType~=T.MouseButton1 then return end
			local at=input.Position
			self.slid=false
			if self.edgeAt and at.X<self.edgeAt(at.Y) then self.drag=at.X elseif input.UserInputType==T.Touch then self.held=at end
		end)
	end)
end
function Q:moved(input)
	local T=Enum.UserInputType
	local kind,at=input.UserInputType,input.Position
	if input.KeyCode==Enum.KeyCode.Thumbstick1 then
		local x,y=at.X,at.Y
		local most=math.max(math.abs(x),math.abs(y))
		if most<.35 then self.pushed=nil
		elseif most>.65 and not self.pushed then
			self.pushed=true
			if math.abs(x)>math.abs(y) then self:move(if x>0 then 1 else -1,0) else self:move(0,if y>0 then -1 else 1) end
		end
	elseif input.KeyCode==Enum.KeyCode.Thumbstick2 then self.want=if math.abs(at.X)>.2 then at.X*150 else 0
	elseif kind==T.MouseWheel then
		local now=os.clock()
		if now-(self.wheeled or 0)>Q.WHEEL then self.wheeled=now;self:leaf(if at.Z>0 then -1 else 1) end
	elseif kind==T.MouseMovement or kind==T.Touch then
		if self.drag then self.want=math.clamp((at.X-self.drag)*.6,-180,180)
		elseif self.held and not self.slid and math.abs(at.X-self.held.X)>Q.PULL then self.slid=true;self:leaf(if at.X<self.held.X then 1 else -1) end
	end
end
function Q:let(input)
	local T=Enum.UserInputType
	if input.UserInputType~=T.Touch and input.UserInputType~=T.MouseButton1 then return end
	-- (let go, he faces us again)
	if self.drag then self.want=0 end
	self.drag,self.held=nil,nil
end

-- ------------------------------------------------------------------ places
function Q:seal():string
	local v=self.gui.AbsoluteSize
	return table.concat({math.floor(v.X),math.floor(v.Y),math.floor(self.ground.AbsoluteSize.X),math.floor(K.bar()),Page.hand(),self.tab,self.at,self.slot,tostring(self.panel.picks[self.slot]),
		math.floor(self.words[1].word.TextBounds.X),math.floor(self.name.TextBounds.X),math.floor(self.redWord.TextBounds.X),math.floor(self.chance.TextBounds.X)},"|")
end
function Q:lay()
	if self.laid==self:seal() then return end
	local view=self.gui.AbsoluteSize
	local M,u=Q.measures(view.X,view.Y)
	local phone=M==Q.PHONE
	local hand=Page.hand()
	local off=self.gui.AbsolutePosition-self.ground.AbsolutePosition
	local glass=self.ground.AbsoluteSize
	local W,H=view.X,view.Y
	self.M,self.u=M,u
	local function px(v) return v*u end
	local function right(x) return W-(M.w-x)*u end
	local function low(y) return H-(M.h-y)*u end
	local function mid(y) return H/2+(y-M.h/2)*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,x,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(if t.AutomaticSize==Enum.AutomaticSize.None then t.Size.X.Offset else 0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM) end
	-- the blade, the night at its right
	local lean=Q.lean(M)
	local nx,ny=math.cos(lean),math.sin(lean)
	local function edge(y) return Q.edge(M,W,u,y) end
	local thick=math.max(2,px(M.blade[3])*math.cos(lean))
	self.edgeAt=edge
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3
	local at=Vector2.new(edge(H/2),H/2)+off
	local wide=glass.X*1.2
	self.night.Size=UDim2.fromOffset(wide,long);self.night.Rotation=math.deg(lean)
	local c=at+Vector2.new(nx,ny)*(wide/2);self.night.Position=UDim2.fromOffset(c.X,c.Y)
	self.blade.Size=UDim2.fromOffset(thick,long);self.blade.Rotation=math.deg(lean)
	c=at-Vector2.new(nx,ny)*(thick/2);self.blade.Position=UDim2.fromOffset(c.X,c.Y)
	self.away=glass.X-math.min(edge(0),edge(H))-off.X+px(40)
	-- the ridges stop at the blade, which hides their steps
	local g=M.ridges
	local x0,y0,w,h=glass.X-(1-g[1])*M.w*u,off.Y+low(g[2]*M.h),g[3]*M.w*u,g[4]*M.h*u
	-- (they go on as far as the blade's foot on a wide window)
	local reach=glass.X-(off.X+edge(H))
	if reach>(1-g[1])*M.w*u then local k=reach/((1-g[1])*M.w*u);x0=glass.X-reach;w*=k end
	for i,s in self.ridges do
		local a,b=math.floor(h*(i-1)/Q.SLICES),math.floor(h*i/Q.SLICES)
		local from=math.max(0,off.X+edge(y0-off.Y+(a+b)/2)-thick*.5-x0)
		s.Position=UDim2.fromOffset(x0+from,y0+a);s.Size=UDim2.fromOffset(math.max(0,w-from),b-a)
		s.ImageRectOffset=Vector2.new(800*from/w,320*a/h);s.ImageRectSize=Vector2.new(math.max(1,800*(1-from/w)),320*(b-a)/h)
	end
	local b=M.brush;self.brush.Size=UDim2.fromOffset(px(b[3]),px(b[3]));self.brush.Position=UDim2.fromOffset(off.X+right(b[1]),off.Y+px(b[2]))
	-- him
	b=M.him;self.stage.Size=UDim2.fromOffset(px(b[2]),px(b[2]));self.stageAt=Vector2.new(px(b[1]-b[2]/2),low(b[3]));self.stage.Position=UDim2.fromOffset(self.stageAt.X,self.stageAt.Y)
	-- the guard's word, under Roblox's own buttons
	local z=size(M.say[3])
	local down=if K.bar()>0 then math.max(0,60-(px(M.say[2])-z*.8)) else 0
	b=M.stroke;self.stroke.Size=UDim2.fromOffset(px(b[3]),px(b[4]));self.stroke.Position=UDim2.fromOffset(px(b[1]),px(b[2])+down)
	self.guard.Text=quoted(Q.sentence(self.panel.WORDS.sub));put(self.guard,px(M.say[1]),px(M.say[2])+down,z)
	-- the title, its four words
	if self.titleFor~=px(M.title[3]) then
		self.titleFor=px(M.title[3])
		if self.title then self.title.gui:Destroy() end
		self.title=I.word(self.root,self.titleFor,C.ivory,{Name="Title",ZIndex=6},Q.CUT);self.title.set(self.panel.WORDS.title,true)
	end
	self.title.gui.Position=UDim2.fromOffset(right(M.title[1]),px(M.title[2]))
	local T=M.tabs
	local ts=size(T[3])
	local x=right(T[1])
	for i,q in self.words do
		local on=i==self.tab
		local n=#q.word.Text
		put(q.word,x,px(T[2]),ts);q.word.TextColor3=if on then C.ivory else Q.DIM
		if on then self.under.Position=UDim2.fromOffset(x-px(3),px(T[2]+T[6]));self.under.Size=UDim2.fromOffset(px(n*T[3]*.56+8),px(T[5])) end
		local step=math.max(px(n*T[3]*.56+T[4]),q.word.TextBounds.X+10)
		-- (each is pressed as far as the middle of what separates it from the next)
		local tall=math.max(px(44),K.LEAST.touch)
		local gap=(step-q.word.TextBounds.X)/2
		q.button.Position=UDim2.fromOffset(x-gap,px(T[2])-ts*.4-tall/2);q.button.Size=UDim2.fromOffset(step,tall)
		x+=step
	end
	-- the six discs, and what is said of the one he looks at
	local D=M.disc
	local s=px(D[3])
	for i,h in self.heads do
		local col,row=(i-1)%3,(i-1)//3
		h:place(right(D[1]+col*D[4]-row*D[6])+s/2,mid(D[2]+row*D[5])+s/2,s)
		local q=h.choice
		local L=M.under
		h.line.Position=UDim2.fromOffset(-s/2+s*L[1],-s/2+s*L[2]);h.lineAt=Vector2.new(s*L[3],px(L[4]))
		h.button.Visible=q~=nil
		local t=math.max(s,K.LEAST.touch);h.button.Size=UDim2.fromOffset(t,t);h.button.Position=UDim2.fromOffset(h.box.Position.X.Offset-t/2,h.box.Position.Y.Offset-t/2)
	end
	local rows=self.rows_
	local r,n=Q.find(rows,self.slot,self.panel.picks[self.slot])
	local chosen=rows[r][n]
	self.name.Text=Q.written(chosen.name)
	-- how many sixes there are, and which one this is
	local leaves=self:leaves()
	local m=M.marks
	for i=1,math.max(leaves,#self.marks) do
		local d=self.marks[i]
		if not d then d=K.make("Frame",self.root,{Name="Mark",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=45,ZIndex=6});self.marks[i]=d end
		d.Visible=leaves>1 and i<=leaves
		d.Size=UDim2.fromOffset(px(m[4]),px(m[4]));d.Position=UDim2.fromOffset(right(m[1]-(leaves-i)*m[3]),mid(m[2]))
	end
	-- (a long name is written smaller: it stops before them)
	local room=(if leaves>1 then right(m[1]-(leaves-1)*m[3]) else W)-right(M.name[1])-px(22)
	z=size(M.name[3]);put(self.name,right(M.name[1]),mid(M.name[2]),z)
	if self.name.TextBounds.X>room then put(self.name,right(M.name[1]),mid(M.name[2]),math.max(K.LEAST.read,z*room/self.name.TextBounds.X)) end
	put(self.line,right(M.line[1]),mid(M.line[2]),size(M.line[3]))
	local t=M.turn
	for i,q in self.turns do
		local can=if i==1 then self.at>1 else self.at<leaves
		q.icon.Visible=can;q.button.Visible=can
		local cx,cy=right(t[i]),mid(t[3])
		q.icon.Size=UDim2.fromOffset(math.max(px(t[4]),20),math.max(px(t[4]),20));q.icon.Position=UDim2.fromOffset(cx,cy)
		local k=math.max(px(48),K.LEAST.touch);q.button.Size=UDim2.fromOffset(k,k*1.6);q.button.Position=UDim2.fromOffset(cx-k/2,cy-k*.8)
	end
	-- a throw of the dice, and the red
	local keyed=not phone and hand~="touch"
	local function cap(k,on,words,at)
		k.cap.Visible=on
		if on then k.z=px(at[3]);k.for_=nil;F.write(k,words);k.cap.Position=UDim2.fromOffset(at[1],at[2]) end
	end
	local A=M.chance
	local ax=right(A[1])
	cap(self.chanceKey,keyed,if hand=="pad" then Controls.face("X") else "X",{right(A[4] or 0),low(A[5] or 0),A[6] or 0})
	if keyed then ax=math.max(ax,self.chanceKey.cap.Position.X.Offset+self.chanceKey.cap.Size.X.Offset+px(12)) elseif not phone then ax=right(A[4]) end
	put(self.chance,ax,low(A[2]),size(A[3]))
	local from=if keyed then self.chanceKey.cap.Position.X.Offset else ax
	local tall=math.max(px(48),48)
	self.chanceButton.Position=UDim2.fromOffset(from-px(8),low(A[2])-size(A[3])*.35-tall/2);self.chanceButton.Size=UDim2.fromOffset(math.max(ax+self.chance.TextBounds.X-from+px(20),48),tall)
	local G=M.go
	z=size(G[7]);self.redWord.TextSize=z
	local E=require(script.Parent.FightEnd)
	local gw,gx,gm=E.stroke(self.redWord.TextBounds.X,{right=right(G[1]+G[3]),w=px(G[3]),at=(G[5]-G[1])/G[3]})
	self.red.Position=UDim2.fromOffset(gx,low(G[2]));self.red.Size=UDim2.fromOffset(gw,px(G[4]))
	self.redWord.Size=UDim2.fromOffset(gw,z);self.redWord.Position=UDim2.fromOffset(gm,low(G[6])-z*F.BASE/F.EM)
	tall=math.max(px(G[4]),48)
	self.button.Position=UDim2.fromOffset(gx,low(G[2])-(tall-px(G[4]))/2);self.button.Size=UDim2.fromOffset(gw,tall)
	cap(self.redKey,keyed,if hand=="pad" then Controls.face("A") else "Enter",{0,low(G[9] or 0),G[10] or 0})
	if keyed then self.redKey.cap.Position=UDim2.fromOffset(gx-px(10)-self.redKey.cap.Size.X.Offset,low(G[9])) end
	self.rested=nil
	self.laid=self:seal()
end

-- ------------------------------------------------------------------ him
-- A copy of `model` on the stage, unseen until its cloth sits; then it takes the place of the one before.
function Q:body(model,moves)
	if not (model and model:FindFirstChild("HumanoidRootPart")) then return end
	if self.next then pcall(function() self.next.body:gone() end);self.next.holder:Destroy();self.next=nil end
	local holder=K.make("Frame",self.stage,{Name="Body",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=if self.him then 1 else 2})
	local stature=nil
	local ok,body=pcall(function()
		return require(script.Parent.FightBody).new(holder,model,{moves=moves,face="look",z=3,lens=function(m)
			local low,top=Cast.stature(m)
			stature={low,top}
			return Q.lens(low,top,Q.TURN+self.turned.x)
		end})
	end)
	if not ok or not body then if not ok then warn("[CreatorInk] "..tostring(body)) end;holder:Destroy() return end
	self.next={body=body,holder=holder,stature=stature,born=os.clock()}
end
function Q:dressed(now:number)
	local ids,paint=self.panel.wearing(self.panel.picks)
	local key="him|"..ids.."|"..(if paint then paint:ToHex() else "")
	if key~=self.wanted then self.wanted,self.wantedAt,self.askedAt=key,now,nil end
	if self.asked==key or now-self.wantedAt<(if self.asked then Q.PAUSE else 0) then return end
	-- (a cloth sits on a body once it is drawn, however small: under a disc, not at the corner of his own picture, which is
	-- over the edge of the screen)
	local model=Cast.look(key,ids,paint,self.heads[Q.HANGS].box)
	if not model then return end
	self.askedAt=self.askedAt or now
	if now-self.askedAt<Q.SIT then return end
	self.asked=key
	local react=nil
	if self.trying and not self.still then react=Q.DOWN;pcall(function() react=require(script.Parent.Dressing).REACT[self.trying] or react end) end
	self:body(model,Q.moves(react))
	if self.next then self.next.trying=self.trying end
	self.trying=nil
end
-- One face for each thing he tries, in turn; then he looks at who looks at him.
function Q:feel(slot:string?,now:number)
	local mood=nil
	pcall(function() local l=require(script.Parent.Dressing).MOODS[slot];self.felt=(self.felt or 0)+1;mood=l and l[(self.felt-1)%#l+1] end)
	if mood and self.him then self.him.body:mood(mood);self.feltTill=now+1.7 end
end
function Q:play(now:number,dt:number,seen:number)
	self:dressed(now)
	local q=self.next
	if q then
		q.body:show(1);q.body:pose(0)
		if now-q.born>=(if self.him then Q.SWAP else 0) then
			if self.him then pcall(function() self.him.body:gone() end);self.him.holder:Destroy() end
			self.him,self.next=q,nil
			q.since=now;q.holder.ZIndex=2
			if q.trying then self:feel(q.trying,now) end
		end
	end
	local b=self.him
	if not b then return end
	if self.feltTill and now>self.feltTill then self.feltTill=nil;b.body:mood("look") end
	if K.spring(self.turned,self.want,if self.drag then .12 else .34,dt) or b.turn~=self.turned.x then
		b.turn=self.turned.x
		if b.stature then b.body:look(Q.lens(b.stature[1],b.stature[2],Q.TURN+self.turned.x)) end
	end
	if b.seen~=seen then b.seen=seen;b.body:show(seen) end
	b.body:pose(if self.still then 99 else now-b.since)
end

-- ------------------------------------------------------------------ what moves
Q.LATE=1 -- s after which everything has come
function Q:step(dt:number)
	local now=os.clock()
	if self.leaving and now-self.leaving>=Q.TIME.close then self:gone() end
	if self.lifting then
		local k=(now-self.lifting)/Q.TIME.lift
		self.veil.BackgroundTransparency=math.clamp(k,0,1)
		if k>=1 then self.lifting=nil;self.ground.Visible=false end
		return
	end
	self:lay()
	local t=if self.still then 99 else now-self.t0
	local out=if self.leaving then math.clamp((now-self.leaving)/Q.TIME.close,0,1) else 0
	local stay=1-math.clamp(out*2.2,0,1)
	local come=ease(t,0,Q.TIME.open)
	-- him first, then the blade and its night, then what is written in it
	self.stage.Position=UDim2.fromOffset(self.stageAt.X-(1-come+out*out)*self.u*60,self.stageAt.Y)
	self:play(now,dt,ease(t,.02,.2)*stay)
	local c=if self.still then 99 else now-self.came
	for i,h in self.heads do
		local q=h.choice
		local on=q~=nil and self.panel.picks[q.slot]==q.id
		local near=on and q.slot==self.slot
		local a=K.spring(h.on,if on then 1 else 0,if self.still then 0 else Q.TIME.change,dt)
		local b=K.spring(h.near,if near then 1 else 0,if self.still then 0 else Q.TIME.change,dt)
		if q then
			local k=ease(t,.20+i*.03,.18)*ease(c,(i-1)*.022,.16)*stay
			local key=k*4096+h.on.x*64+h.near.x+(self.way or 0)*(1-ease(c,(i-1)*.022,.2))
			h:see(k)
			if a or b or h.drawn~=key then
				h.drawn=key
				h:ringed(h.on.x*k)
				h.line.Visible=h.near.x>.02
				h.line.Size=UDim2.fromOffset(h.lineAt.X*h.near.x,h.lineAt.Y);h.line.ImageTransparency=1-k
				-- (another six come from the side they were called from)
				h.case.Position=UDim2.fromOffset(-h.case.Size.X.Offset/2+(self.way or 0)*(1-ease(c,(i-1)*.022,.2))*self.u*26,h.case.Position.Y.Offset)
			end
			h.box.Visible=true
			h:step(now)
		else h.box.Visible=false end
	end
	-- a word on it, when he stays there
	if self.sayAt and now>=self.sayAt then self.sayAt=nil;self.said_=self:quip();self.saidAt=now end
	local line=if self.said_ then quoted(self.said_) else ""
	if self.line.Text~=line then self.line.Text=line end
	self.line.TextTransparency=1-ease(if self.still then 99 else now-(self.saidAt or now),0,.18)*stay
	if t>Q.LATE and out==0 and self.rested==self.laid then return end
	self.rested=if t>Q.LATE and out==0 then self.laid else nil
	-- (it comes out of the night, and goes back into it)
	self.veil.BackgroundTransparency=(1-Q.VEIL)*ease(t,.02,.3)*(1-out)
	self.hold.Position=UDim2.fromOffset((1-come+out*out)*self.away,0)
	local function see(from,long) return 1-ease(t,from,long)*stay end
	local g=see(.22,.2);self.stroke.ImageTransparency=.06+.94*g;self.guard.TextTransparency=g
	self.title.gui.Visible=t>.16 and out<.3
	for i,q in self.words do q.word.TextTransparency=see(.18+i*.03,.18) end
	self.under.ImageTransparency=see(.24,.18)
	self.name.TextTransparency=see(.34,.18)
	for i,d in self.marks do d.BackgroundTransparency=1-(1-see(.34,.18))*(if i==self.at then 1 else .35) end
	for _,q in self.turns do q.icon.ImageTransparency=see(.38,.18) end
	g=see(.36,.2);self.chance.TextTransparency=g;self.chanceKey.cap.BackgroundTransparency=g;self.chanceKey.text.TextTransparency=g
	g=see(.28,.2);self.red.ImageTransparency=g;self.redWord.TextTransparency=g;self.redKey.cap.BackgroundTransparency=g;self.redKey.text.TextTransparency=g
end
return Q
