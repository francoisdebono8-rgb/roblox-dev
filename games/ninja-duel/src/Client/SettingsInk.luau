-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/reglages*.svg, ECRANS.md « Réglages ») SETTINGS: « chaque
-- réglage est une corde de cloche, la perle est là où il la laisse. Il écoute. » The street he is in at the left of the blade, him
-- in front of it with his hand to his ear; in the night four ropes (the sound, the music, the street, the camera), two pebbles
-- (a calm screen, do not disturb), and the bell, which rings as loud as he has set it.
-- Client/SettingsPanel holds this page: what is set, what that does and who is told are its own. Off (Config.UI4), it shows its card.
--   page:show(), :hide(), :shown(), :back() (a line being written, then the page), :first() (what a pad stands on)
-- A line with nothing behind it is not shown: « Do not disturb » needs the lobby, « Tell us about a problem » the test place.
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local Blade=require(script.Parent.InkBlade)
local Cast=require(script.Parent.PageCast)
local Pan=require(script.Parent.InkPan)
local C=I.C
local S={}
S.__index=S

-- ------------------------------------------------------------------ the mock-ups' places
-- (everything written in the night is held by the blade, at its own height; the ropes stay in the middle of the screen, the title
-- at its top, the ways out at its foot; the brush and the bell in the corner)
--   row    the first rope: x, y, how much further left the next one starts, how much lower
--   icon, name, sum: where they are from there (x, y, size); rope: where it starts, how long, how high, how thick; set: the same
--          for what he has set; bead: its side, and the one he holds; mark: the red on it (of its side), its thickness
--   pebble each of the two: x, y; disc: from there, its side; word, sub
--   keys, tell: the two words at the foot (x, baseline, size) and their keys (x, y, side); hint: what a key does here
--   note   what he writes to us: the linen (x, y, w, h), what is asked (y, size), the red (x, y, w, h, size)
S.WIDE={w=1600,h=900,blade={.44,.28,16},ridges={.28,.55,.74,.46},brush={1198.2,468.5,409.2,low=true},bell={1254,513.1,319.9},him={232,974,-27},title={720,54,62},
	row={664,236,14,84},icon={0,-30,34},name={52,-4,22},rope={232,500,-12,8.7},set={-11,10.2},bead={46,58},mark={.6,8},sum={38,-4,23},
	pebble={{602,578},{580,664}},disc={-32,44},word={62,-10,21},sub={62,16,17},
	keys={604,766,21,560,744,30},tell={890,766,21,846,744,30},back={560,858,20,520,836,28},hint={676,858,20},
	note={672,272,760,170,228,27,650,482,250,62,22}}
S.PHONE={w=844,h=390,blade={.36,.235,7.6},ridges={.28,.55,.74,.46},brush={697.1,237.7,149.6,low=true},bell={717.5,254,117},him={92,422,-12},title={312,16,29},
	row={296,94,5,46},icon={0,-19,23},name={34,-2,15},rope={136,300,-7,5},set={-6,6.8},bead={34,40},mark={.6,6},sum={22,-2,15.5},
	pebble={{268,280},{256,324}},disc={-22,32},word={44,-7,15},sub={44,11,13},
	keys={256,368,15},tell={446,368,15},arrow={14,8,46,25,19,24},
	note={300,100,496,100,82,17,290,214,150,48,16}}
S.CUT={gap=.5/14,shift=1.15/14}
S.TURN=-22 -- (degrees: the side of the hand he holds to his ear, his face to the ropes)
S.ROPES={{kind="volume",name="Sound",icon="settings"},{kind="music",name="Music",icon="wind"},{kind="ambience",name="Street",icon="players"},{kind="sensitivity",name="Camera",icon="here"}}
S.STEP=.05    -- (of the rope) one press of an arrow
S.HOLD={.34,.06} -- s: held that long, it is pulled on, once every so often
S.PALE,S.OFF,S.ROPE,S.INK=Color3.fromHex("#C9D3F0"),Color3.fromHex("#26315C"),Color3.fromHex("#42507F"),Color3.fromHex("#17181C")
S.VEIL=.10
S.TIME={open=.34,close=.24,bead=.12,grow=.12,turn=.16}
S.PIVOT={.57,.045} -- the bell hangs from there (parts of its picture)
S.SWING={hz=1.5,fade=2.1,least=4,most=15} -- degrees, for the lightest and the loudest
S.THANKS=3.2  -- s: « Got it. Thank you »

-- ------------------------------------------------------------------ pure
function S.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then S.PHONE else S.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- Where the bead is left: on a step of the rope.
function S.snap(at:number):number local n=math.floor(1/S.STEP+.5);return math.clamp(math.floor(at*n+.5)/n,0,1) end
-- What is written beside a rope.
function S.said(at:number):string return tostring(math.floor(at*100+.5)) end
-- How far the bell leans `t` seconds after it was struck, for a sound set at `loud` (0 to 1), degrees.
function S.swing(t:number,loud:number):number
	local q=S.SWING
	if t<0 or t>4 then return 0 end
	return (q.least+(q.most-q.least)*loud)*math.exp(-q.fade*t)*math.sin(2*math.pi*q.hz*t)
end
-- How he takes it: his face, and what his hands do.
function S.hears(kind:string,at:number):(string,{any}?)
	if kind=="volume" then
		if at<=0 then return "look",nil end
		return if at>=.9 then "focus" elseif at>=.6 then "joy" else "smug",{{"ListenOn",.16},{"ListenOn",1.1},{"Listen",1.5}}
	end
	return "smug",nil
end
-- What the key of the hand does on this line.
function S.told_(line:number,on:boolean?,hand:string):string
	if hand=="touch" then return "" end
	if line<=#S.ROPES then return "Left and right pull the rope" end
	return (if hand=="pad" then Controls.face("A") else "Enter")..(if on then " turns it off" else " turns it on")
end
local function ease(t,from,long) return Page.ease(t,from,long) end

-- ------------------------------------------------------------------ making
function S.new(panel)
	local gui=panel.root.Parent
	local self=setmetatable({panel=panel,gui=gui,open=false,writing=false,at=1,rows={},pebbles={},struck=-99,loud=1},S)
	local glass=K.glassOf(gui)
	local ground=K.make("Frame",glass,{Name="SettingsGround",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if glass~=gui then 50 else 77})
	self.ground=ground
	self.veil=K.make("Frame",ground,{Name="Veil",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=1})
	self.cut=Blade.new(ground,{brush="sp_settings",ink=.1,dots=true})
	-- the bell hangs from its knot: a frame whose middle is that knot turns, and it with it
	self.hang=K.make("Frame",self.cut.hold,{Name="Bell",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),ZIndex=5})
	self.bell=I.draw(self.hang,"settings",Color3.new(1,1,1),{Name="Drawing",ZIndex=5})
	-- (every click stops here: none reaches the village behind)
	local root=K.make("TextButton",gui,{Name="SettingsPage",Text="",AutoButtonColor=false,Selectable=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true,ZIndex=78})
	self.root=root
	self.stage=K.make("Frame",root,{Name="Him",BackgroundTransparency=1,ZIndex=2})
	for i,r in S.ROPES do
		local q={kind=r.kind,icon=I.sign(root,r.icon,20,C.ivory,{ZIndex=6}),name=F.words(root,22,"strong",C.ivory,{Name=r.kind,Text=r.name,ZIndex=6}),
			rope=I.shape(root,"ligne",S.ROPE,{Name="Rope",ZIndex=6}),set=I.shape(root,"ligne",C.ivory,{Name="Set",ZIndex=7}),bead=I.draw(root,"disc",C.ivory,{Name="Bead",AnchorPoint=Vector2.new(.5,.5),ZIndex=8}),
			mark=I.shape(root,"ligne",C.red,{Name="Mark",AnchorPoint=Vector2.new(.5,.5),ZIndex=9}),sum=F.words(root,23,"strong",C.ivory,{Name="Sum",ZIndex=6}),x={x=0,v=0},near={x=0,v=0}}
		q.button=self:press("Rope"..i.."_",function() end);q.button.Selectable=false
		self:pulls(q.button,i)
		self.rows[i]=q
	end
	for i,p in {{name="Calm screen",sub="No shake, no wide camera moves"},{name="Do not disturb",sub="No one asks you for a duel"}} do
		local q={disc=I.draw(root,"disc",S.OFF,{Name="Pebble",AnchorPoint=Vector2.new(.5,.5),ZIndex=6}),tick=I.icon(root,"check",20,S.INK,{Name="Tick",AnchorPoint=Vector2.new(.5,.5),ZIndex=7}),
			name=F.words(root,21,"strong",C.ivory,{Name="Pebble"..i,Text=p.name,ZIndex=6}),sub=F.words(root,17,"body",S.PALE,{Name="Sub",Text=p.sub,ZIndex=6}),on={x=0,v=0},near={x=0,v=0}}
		q.button=self:press("Pebble"..i.."_",function() self.at=#S.ROPES+i;self:turn() end);q.button.Selectable=false
		self.pebbles[i]=q
	end
	local function way(name,words,act)
		local q={word=F.words(root,21,"strong",C.ivory,{Name=name,Text=words,ZIndex=6}),key=F.key(root,C.ivory,C.ink)}
		q.button=self:press(name.."_",act);q.button.Selectable=false
		return q
	end
	self.keys=way("Keys","What each key does",function() self:controls() end)
	self.tell=way("Tell","Tell us about a problem",function() self:write(true) end)
	self.home=way("Home","Back",function() self:back() end)
	self.home.word.FontFace=I.FONT.half
	self.arrow={disc=I.draw(root,"disc",C.night,{Name="BackDisc",ImageTransparency=.05,ZIndex=9}),icon=I.icon(root,"chevron",20,C.ivory,{ZIndex=10})}
	self.hint=F.words(root,20,"half",S.PALE,{Name="Hint",ZIndex=6})
	-- what a pad stands on: nothing of it is seen, it is the line he is at
	self.button=self:press("Line",function() self:act() end)
	-- a line to us (the test place)
	local note=K.make("Frame",root,{Name="Note",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=12});self.note=note
	self.asks=F.words(note,27,"strong",C.ivory,{Name="Asks",Text="What happened?",ZIndex=13})
	self.shade=Pan.new(note,Color3.fromHex("#0B0F1E"),12);self.linen=Pan.new(note,C.linen,13)
	self.field=K.make("TextBox",note,{Name="Field",BackgroundTransparency=1,Text="",PlaceholderText="One line. We will know where you were",PlaceholderColor3=C.soft,TextColor3=C.ink,FontFace=I.FONT.half,TextSize=22,
		ClearTextOnFocus=false,TextWrapped=true,MultiLine=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=15})
	self.red=I.shape(note,"trait",C.red,{Name="Send",ZIndex=13})
	self.redWord=F.words(note,22,"strong",Color3.new(1,1,1),{Name="SendWord",Text="Send it",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=14})
	self.sendButton=self:press("Send_",function() self:send() end,note)
	self.no=F.words(note,20,"half",C.ivory,{Name="No",Text="Not now",ZIndex=13});self.noButton=self:press("No_",function() self:write(false) end,note)
	UIS.InputBegan:Connect(function(input,processed) if self.open and K.free(self) then self:key(input.KeyCode,processed) end end)
	pcall(function()
		UIS.InputChanged:Connect(function(input) if self.open then self:moved(input) end end)
		UIS.InputEnded:Connect(function(input) if self.open then self:let(input) end end)
	end)
	self.conn=RunService.RenderStepped:Connect(function(dt)
		if not (self.open or self.leaving) then return end
		local ok,err=pcall(self.step,self,math.min(dt,.05))
		if not ok and self.told~=err then self.told=err;warn("[SettingsInk] "..tostring(err)) end
	end)
	return self
end
function S:press(name:string,act,parent)
	local b=K.make("TextButton",parent or self.root,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=20})
	b.Activated:Connect(act)
	return b
end

-- ------------------------------------------------------------------ on, off
function S:shown():boolean return self.open end
function S:show()
	if self.open then return end
	self.open=true;self.leaving=nil;K.turned(self,true)
	self.t0=os.clock();self.still=K.reduced()
	self.at=1;self.held,self.pushed=nil,nil;self.thanked=nil
	self.ground.Visible=true;self.root.Visible=true
	-- (the beads run to where he left them)
	for _,q in self.rows do q.x.x,q.x.v=0,0;q.near.x,q.near.v=0,0 end
	for i,q in self.pebbles do q.on.x=if self:is(i) then 1 else 0;q.on.v=0;q.near.x,q.near.v=0,0 end
	Cast.unseen(true)
	self:body()
	self.rest=false;self.laid=nil
	if Page.hand()=="pad" then task.defer(function() pcall(function() if self.open then game:GetService("GuiService").SelectedObject=self.button end end) end) end
	K.sound("open")
end
function S:hide()
	if not self.open then return end
	self.open=false;K.turned(self,false)
	self.leaving=os.clock()
	self.held,self.pushed=nil,nil
	if self.writing then self:write(false) end
	pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.root) then GS.SelectedObject=nil end end)
	K.sound("close")
	Cast.unseen(false)
	if self.still then self:gone() end
end
function S:gone()
	self.leaving=nil
	self.root.Visible=false;self.ground.Visible=false
	if self.him then pcall(function() self.him:gone() end);self.him=nil end
end
function S:back()
	if self.writing then self:write(false);K.sound("paper") return end
	self.panel:hide()
end
function S:first() return if self.writing then self.sendButton else self.button end
function S:controls() if self.panel.onControls then self.panel:hide();self.panel.onControls() end end

-- ------------------------------------------------------------------ him
function S:body()
	if self.him then pcall(function() self.him:gone() end);self.him=nil end
	local me=Players.LocalPlayer
	local model=me and me.Character
	if not (model and model:FindFirstChild("HumanoidRootPart")) then return end
	local ok,body=pcall(function()
		return require(script.Parent.FightBody).new(self.stage,model,{moves={{"Listen",.34},{"ListenOn",1.1},{"Listen",1.7}},face="look",z=3,lens=function(m) local low,top=Cast.stature(m);return Cast.whole(low,top,S.TURN) end})
	end)
	if not ok or not body then if not ok then warn("[SettingsInk] "..tostring(body)) end return end
	self.him=body;self.since=os.clock()
end
function S:feel(mood:string,moves)
	local b=self.him
	if not b then return end
	b:mood(mood);self.feltTill=os.clock()+2.2
	if moves and not self.still then b.moves=moves;self.since=os.clock() end
end

-- ------------------------------------------------------------------ what he sets
-- The lines there are: four ropes, the pebbles that have something behind them.
function S:lines():number return #S.ROPES+(if self.panel:quiet()~=nil then 2 else 1) end
function S:is(i:number):boolean return if i==1 then self.panel:calmed() else self.panel:quiet()==true end
function S:value(i:number):number local k=S.ROPES[i].kind;return self.panel.place(k,self.panel[k]) end
function S:move(step:number)
	local to=math.clamp(self.at+step,1,self:lines())
	if to==self.at then return end
	self.at=to;self.rest=false;self.laid=nil
	K.sound("wood")
end
-- The bead of the i-th rope goes there. `quietly`: it is still in his hand.
function S:pull(i:number,at:number,quietly:boolean?)
	local k=S.ROPES[i].kind
	at=S.snap(at)
	if math.abs(at-self:value(i))>.001 then
		self.panel:put(k,self.panel.placed(k,at))
		self.rest=false;self.laid=nil
	end
	if not quietly then self:rings(i) end
end
-- He let it go: the bell says how loud it is; the music and the street are heard by themselves.
function S:rings(i:number)
	local k=S.ROPES[i].kind
	local at=self:value(i)
	if k=="volume" then
		self.struck=os.clock();self.loud=at;self.rest=false
		if at>0 then K.sound("bell") end
	end
	local mood,moves=S.hears(k,at)
	self:feel(mood,moves)
end
-- What Enter does on this line: a pebble is turned, the bell is rung again.
function S:act()
	if self.writing then return end
	if self.at>#S.ROPES then self:turn() else self:rings(self.at) end
end
function S:turn(to:boolean?)
	local i=self.at-#S.ROPES
	if i<1 or i>2 then return end
	local on=self:is(i)
	if to==nil then to=not on end
	if to==on then return end
	if i==1 then self.panel:calm(to::boolean) else self.panel:hush(to::boolean) end
	K.sound("wood")
	self.rest=false;self.laid=nil
	self:feel(if to then "shut" else "smug")
end
-- Left or right, once.
function S:push(x:number)
	if self.at<=#S.ROPES then self:pull(self.at,self:value(self.at)+x*S.STEP,true) else self:turn(x>0) end
end

function S:key(key,processed:boolean?)
	local E=Enum.KeyCode
	if key==E.Escape or key==E.ButtonB then self:back();return end
	if self.writing then return end -- (what he types, or a key pressed beside the line: nothing of the page moves, nothing he wrote goes)
	if key==E.ButtonX then self:controls();return end
	if key==E.ButtonY then if self.tell.on then self:write(true) end return end
	local x=if key==E.DPadLeft then -1 elseif key==E.DPadRight then 1 else 0
	local y=if key==E.DPadUp then -1 elseif key==E.DPadDown then 1 else 0
	if x==0 and y==0 and not processed then
		if key==E.Return or key==E.KeypadEnter then self:act();return end
		if key==E.X then self:controls();return end
		-- (over a duel nobody else hears it: Client/HubClient)
		if key==E.B or key==E.N then self:back();return end
		if key==E.Y then if self.tell.on then self:write(true) end return end
		x=if key==E.Left or key==E.A then -1 elseif key==E.Right or key==E.D then 1 else 0
		y=if key==E.Up or key==E.W then -1 elseif key==E.Down or key==E.S then 1 else 0
	end
	if y~=0 then self:move(y) end
	-- (held, it is pulled on)
	if x~=0 then self:push(x);self.pushed={x=x,key=key,at=os.clock(),n=0} end
end
-- A finger, a mouse on a rope: the bead is where it is pressed, and follows.
function S:pulls(b,i:number)
	pcall(function()
		b.InputBegan:Connect(function(input)
			local T=Enum.UserInputType
			if self.writing or (input.UserInputType~=T.Touch and input.UserInputType~=T.MouseButton1) then return end
			if self.at~=i then self.at=i;self.rest=false;self.laid=nil end
			self.held=i
			self:drag(input.Position.X)
		end)
	end)
end
function S:drag(x:number)
	local q=self.rows[self.held]
	if q and q.from then self:pull(self.held,(x-q.from)/q.long,true) end
end
function S:moved(input)
	local T=Enum.UserInputType
	local kind,at=input.UserInputType,input.Position
	if self.held and (kind==T.MouseMovement or kind==T.Touch) then self:drag(at.X)
	elseif input.KeyCode==Enum.KeyCode.Thumbstick1 and not self.writing then
		local x,y=at.X,at.Y
		if math.max(math.abs(x),math.abs(y))<.35 then self:loose()
		elseif math.abs(y)>.65 and math.abs(y)>math.abs(x) and not self.stuck then self.stuck=true;self:move(if y>0 then -1 else 1)
		elseif math.abs(x)>.65 and not self.pushed and not self.stuck then self.stuck=true;local s=if x>0 then 1 else -1;self:push(s);self.pushed={x=s,at=os.clock(),n=0} end
	end
end
-- The stick is back, the key is up: what was pulled is let go.
function S:loose()
	self.stuck=nil
	if self.pushed then self.pushed=nil;if self.at<=#S.ROPES then self:rings(self.at) end end
end
function S:let(input)
	local T=Enum.UserInputType
	if self.held and (input.UserInputType==T.Touch or input.UserInputType==T.MouseButton1) then local i=self.held;self.held=nil;self:rings(i) end
	if self.pushed and self.pushed.key and input.KeyCode==self.pushed.key then self:loose() end
end

-- ------------------------------------------------------------------ a line to us
function S:write(on:boolean)
	self.writing=on
	self.note.Visible=on
	self.rest=false;self.laid=nil
	if on then
		self.field.Text=""
		K.sound("paper")
		if Page.hand()~="pad" then pcall(function() self.field:CaptureFocus() end) end
	else pcall(function() self.field:ReleaseFocus(false) end) end
	if self.open and Page.hand()=="pad" then pcall(function() game:GetService("GuiService").SelectedObject=if on then self.field else self.button end) end
end
function S:send()
	local r=self.panel.report(self.field.Text,self.panel.where)
	if not r then K.sound("wood") return end
	self.panel.send("Report",r)
	K.sound("tie")
	self:write(false)
	self.thanked=os.clock()
	self:feel("joy")
end

-- ------------------------------------------------------------------ places
function S:seal():string
	local v=self.gui.AbsoluteSize
	return table.concat({math.floor(v.X),math.floor(v.Y),math.floor(self.ground.AbsoluteSize.X),math.floor(K.bar()),Page.hand(),self.at,tostring(self.writing),tostring(self.panel:quiet()~=nil),tostring(self:is(1)),tostring(self:is(2)),tostring(self.panel.testing()),
		math.floor(self.rows[1].name.TextBounds.X),math.floor(self.keys.word.TextBounds.X),math.floor(self.tell.word.TextBounds.X),math.floor(self.home.word.TextBounds.X),math.floor(self.redWord.TextBounds.X),tostring(self.thanked~=nil)},"|")
end
function S:lay()
	if self.laid==self:seal() then return end
	local view=self.gui.AbsoluteSize
	local M,u=S.measures(view.X,view.Y)
	local phone=M==S.PHONE
	local hand=Page.hand()
	local off=self.gui.AbsolutePosition-self.ground.AbsolutePosition
	local W,H=view.X,view.Y
	self.M,self.u=M,u
	local function px(v) return v*u end
	local function low(y) return H-(M.h-y)*u end
	local function mid(y) return H/2+(y-M.h/2)*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,x,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(if t.AutomaticSize==Enum.AutomaticSize.None then t.Size.X.Offset else 0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM) end
	self.cut:lay(M,view,u,off,self.ground.AbsoluteSize)
	-- (what is drawn at x, y: as far from the blade, at the height where it is now)
	local function by(x,y,now) return self.cut.edge(now)+(x-M.w*(M.blade[1]-(M.blade[1]-M.blade[2])*y/M.h))*u end
	local b=M.bell
	local bx,by_=off.X+W-(M.w-b[1])*u,off.Y+low(b[2])
	local z=px(b[3])
	self.hang.Size=UDim2.fromOffset(z*2,z*2);self.hang.Position=UDim2.fromOffset(bx+z*S.PIVOT[1],by_+z*S.PIVOT[2])
	self.bell.Size=UDim2.fromOffset(z,z);self.bell.Position=UDim2.fromOffset(z-z*S.PIVOT[1],z-z*S.PIVOT[2])
	b=M.him;self.stage.Size=UDim2.fromOffset(px(b[2]),px(b[2]));self.stageAt=Vector2.new(px(b[1]-b[2]/2),low(b[3]))
	-- where each line is. On a phone smaller than the drawing its lines are a thumb apart, as far as the title and the ways out let them
	local writing=self.writing
	local two=self.panel:quiet()~=nil
	local R=M.row
	local heart,lines={},self:lines()
	for i=1,#S.ROPES do heart[i]=R[2]+(i-1)*R[4]+M.set[1] end
	for i,P in M.pebble do heart[#S.ROPES+i]=P[2]+M.disc[1]+M.disc[2]/2 end
	local tall=math.max(math.min(px(R[4]),64),K.LEAST.touch)
	local thumb,first,head,cap=nil,0,px(M.title[2]),px(M.title[3])
	if phone and px(R[4])<K.LEAST.touch-1 then
		-- (the smallest: its title goes up for them, a little smaller)
		local way,most=low(M.keys[2])-size(M.keys[3])*.36,K.LEAST.touch+.5
		local free=way-most*lines-14
		cap=math.clamp(free-5,14,cap);head=math.clamp(free-cap,5,head)
		local top=head+cap+14
		thumb=math.min(most,(way-top)/lines);tall=thumb
		first=math.clamp(mid((heart[1]+heart[lines])/2)-thumb*(lines-1)/2,top,way-thumb*lines)
	end
	local function line(i,y) return if thumb then first+(i-1)*thumb+px(y-heart[i]) else mid(y) end
	if self.titleFor~=cap then
		self.titleFor=cap
		if self.title then self.title.gui:Destroy() end
		self.title=I.word(self.root,self.titleFor,C.ivory,{Name="Title",ZIndex=6},S.CUT);self.title.set("SETTINGS",true)
	end
	self.title.gui.Position=UDim2.fromOffset(by(M.title[1],M.title[2],head),head)
	-- the ropes
	for i,q in self.rows do
		local y0=R[2]+(i-1)*R[4]
		local y=line(i,y0)
		local x=by(R[1]-(i-1)*R[3],y0,y)
		q.icon.Size=UDim2.fromOffset(math.max(px(M.icon[3]),K.LEAST.sign),math.max(px(M.icon[3]),K.LEAST.sign));q.icon.Position=UDim2.fromOffset(x+px(M.icon[1]),y+px(M.icon[2]))
		put(q.name,x+px(M.name[1]),y+px(M.name[2]),size(M.name[3]))
		q.from,q.long,q.y=x+px(M.rope[1]),px(M.rope[2]),y+px(M.set[1])
		q.rope.Position=UDim2.fromOffset(q.from,y+px(M.rope[3]-M.rope[4]*.25));q.rope.Size=UDim2.fromOffset(q.long+px(4),px(M.rope[4]))
		put(q.sum,q.from+q.long+px(M.sum[1]),y+px(M.sum[2]),size(M.sum[3]))
		q.button.Position=UDim2.fromOffset(x-px(8),q.y-tall/2);q.button.Size=UDim2.fromOffset(q.from+q.long+px(M.sum[1])*.7-x,tall)
		q.button.Visible=not writing
	end
	-- the pebbles
	for i,q in self.pebbles do
		local P=M.pebble[i]
		local y=line(#S.ROPES+i,P[2]);local x=by(P[1],P[2],y)
		local side=px(M.disc[2])
		q.here=i==1 or two
		for _,g in {q.disc,q.tick,q.name,q.sub} do g.Visible=q.here end
		q.disc.Size=UDim2.fromOffset(side,side);q.disc.Position=UDim2.fromOffset(x+side/2,y+px(M.disc[1])+side/2);q.side=side
		local t=math.max(side*.56,16);q.tick.Size=UDim2.fromOffset(t,t);q.tick.Position=q.disc.Position
		put(q.name,x+px(M.word[1]),y+px(M.word[2]),size(M.word[3]));put(q.sub,x+px(M.sub[1]),y+px(M.sub[2]),size(M.sub[3]))
		local h=thumb or math.max(px(M.pebble[2][2]-M.pebble[1][2])*.8,K.LEAST.touch)
		q.button.Position=UDim2.fromOffset(x-px(6),y+px(M.disc[1])+side/2-h/2);q.button.Size=UDim2.fromOffset(px(M.word[1])+math.max(q.name.TextBounds.X,q.sub.TextBounds.X)+px(20),h)
		q.button.Visible=q.here and not writing
	end
	-- the ways out
	local keyed=not phone and hand~="touch"
	local letters={self.keys,if hand=="pad" then Controls.face("X") else Controls.cap("X"),self.tell,if hand=="pad" then Controls.face("Y") else Controls.cap("Y"),self.home,if hand=="pad" then Controls.face("B") else Controls.cap("B")}
	self.keys.word.Text=if hand=="keys" then "What each key does" else "What each button does"
	self.tell.on=self.panel.testing()
	for n=1,3 do
		local q,letter=letters[n*2-1],letters[n*2]
		local P=if n==1 then M.keys elseif n==2 then M.tell else M.back
		-- (while he types, B is a letter: « Not now » closes the line)
		local on=P~=nil and (n~=2 or self.tell.on) and not (n==3 and writing and hand=="keys")
		q.word.Visible=on;q.key.cap.Visible=on and keyed;q.button.Visible=on and (n==3 or not writing)
		if on then
			local y=low(P[2]);local x=by(P[1],P[2],y)
			local from=x
			if keyed then
				from=by(P[4],P[5],low(P[5]));q.key.z=math.max(px(P[6]),Page.KEY);q.key.for_=nil;F.write(q.key,letter)
				from=math.min(from,x-px(14)-q.key.cap.Size.X.Offset);q.key.cap.Position=UDim2.fromOffset(from,low(P[5]+P[6]/2)-q.key.z/2)
			elseif not phone then x=by(P[4],P[2],y);from=x end
			-- (the second one after the first, however long that is)
			if n==2 then local w=self.keys.word;local after=w.Position.X.Offset+w.TextBounds.X+px(if phone then 18 else 30);if from<after then x+=after-from;q.key.cap.Position+=UDim2.fromOffset(after-from,0);from=after end end
			put(q.word,x,y,size(P[3]))
			local h=math.max(px(44),K.LEAST.touch)
			q.button.Position=UDim2.fromOffset(from-px(8),y-size(P[3])*.36-h/2);q.button.Size=UDim2.fromOffset(math.max(x-from+q.word.TextBounds.X+px(16),K.LEAST.touch),h)
		end
	end
	self.arrow.disc.Visible=phone;self.arrow.icon.Visible=phone
	if phone then
		local A=M.arrow
		local bar=K.bar()
		local push=if bar>0 then math.max(0,bar+12-px(A[1])) else 0
		self.arrow.disc.Size=UDim2.fromOffset(px(A[3]),px(A[3]));self.arrow.disc.Position=UDim2.fromOffset(px(A[1])+push,px(A[2]))
		self.arrow.icon.Size=UDim2.fromOffset(px(A[6]),px(A[6]));self.arrow.icon.Position=UDim2.fromOffset(px(A[4])+push,px(A[5]))
		local k=math.max(px(A[3]),48);self.home.button.Visible=true
		self.home.button.Size=UDim2.fromOffset(k,k);self.home.button.Position=UDim2.fromOffset(px(A[1]+A[3]/2)+push-k/2,math.max(0,px(A[2]+A[3]/2)-k/2))
	end
	self.hint.Visible=M.hint~=nil or self.thanked~=nil
	self.hint.Text=if self.thanked then "Got it. Thank you!" elseif writing then "" else S.told_(self.at,self.at>#S.ROPES and self:is(self.at-#S.ROPES),hand)
	if M.hint then
		local y=low(M.hint[2]);put(self.hint,by(M.hint[1],M.hint[2],y),y,size(M.hint[3]))
	else local P=M.pebble[2];local y=mid(P[2]);put(self.hint,by(P[1]+210,P[2],y),y,size(M.sub[3])) end
	-- what a pad stands on
	local line=if self.at<=#S.ROPES then self.rows[self.at].button else self.pebbles[self.at-#S.ROPES].button
	self.button.Position=line.Position;self.button.Size=line.Size;self.button.Visible=hand=="pad" and not writing;self.button.ZIndex=19
	-- what he writes
	if writing then
		local N=M.note
		local y=mid(N[2]);local x=by(N[1],N[2],y)
		put(self.asks,x+px(4),mid(N[5]),size(N[6]))
		local w,h=px(N[3]),px(N[4])
		self.shade:lay(x+px(5),y+px(8),w,h);self.linen:lay(x,y,w,h);self.shade:see(.9);self.linen:see(1)
		local in_=px(if phone then 14 else 24)
		self.field.TextSize=size(if phone then 15 else 21);self.field.Position=UDim2.fromOffset(x+in_,y+in_);self.field.Size=UDim2.fromOffset(w-in_*2,h-in_*2)
		local gy=mid(N[8]);local gx=by(N[7],N[8],gy)
		local gz=size(N[11]);self.redWord.TextSize=gz
		local gw,x0,m=require(script.Parent.FightEnd).stroke(self.redWord.TextBounds.X,{right=0,w=px(N[9]),at=.455})
		self.red.Position=UDim2.fromOffset(gx,gy);self.red.Size=UDim2.fromOffset(gw,px(N[10]))
		self.redWord.Size=UDim2.fromOffset(gw,gz);self.redWord.Position=UDim2.fromOffset(gx+m-x0,gy+px(N[10]*.63)-gz*F.BASE/F.EM)
		local t=math.max(px(N[10]),48);self.sendButton.Position=UDim2.fromOffset(gx,gy+px(N[10])/2-t/2);self.sendButton.Size=UDim2.fromOffset(gw,t)
		local nx=gx+gw+px(24);put(self.no,nx,gy+px(N[10]*.63),size(if phone then 15 else 20))
		self.noButton.Position=UDim2.fromOffset(nx-px(10),gy+px(N[10])/2-t/2);self.noButton.Size=UDim2.fromOffset(math.max(self.no.TextBounds.X+px(20),K.LEAST.touch),t)
	end
	self.rest=false
	self.laid=self:seal()
end

-- ------------------------------------------------------------------ what moves
S.LATE=1.2 -- s after which everything has come
function S:step(dt:number)
	local now=os.clock()
	if self.leaving and now-self.leaving>=S.TIME.close then self:gone() return end
	if self.thanked and now-self.thanked>S.THANKS then self.thanked=nil end
	-- a key that is held
	local p=self.pushed
	if p and self.at<=#S.ROPES and now-p.at>S.HOLD[1]+p.n*S.HOLD[2] then p.n+=1;self:pull(self.at,self:value(self.at)+p.x*S.STEP,true) end
	self:lay()
	local t=if self.still then 99 else now-self.t0
	local out=if self.leaving then math.clamp((now-self.leaving)/S.TIME.close,0,1) else 0
	local stay=1-math.clamp(out*2.2,0,1)
	-- him: he goes on
	local come=ease(t,0,S.TIME.open)
	local seen=ease(t,.02,.2)*stay
	local b=self.him
	if b then
		if self.feltTill and now>self.feltTill then self.feltTill=nil;b:mood("look") end
		if self.seen~=seen then self.seen=seen;b:show(seen) end
		b:pose(if self.still then 99 else now-self.since)
	end
	if self.rest and t>S.LATE and not self.leaving then return end
	self.stage.Position=UDim2.fromOffset(self.stageAt.X-(1-come+out*out)*self.u*60,self.stageAt.Y)
	self.veil.BackgroundTransparency=1-S.VEIL*come*(1-out)
	self.cut:come(come-out*out)
	self.title.gui.Visible=t>.10 and stay>.5
	local moving=t<=S.LATE or self.leaving~=nil
	-- the bell
	local ring=now-self.struck
	local lean=if self.still then 0 else S.swing(ring,self.loud)
	self.hang.Rotation=lean
	if ring<4 and not self.still then moving=true end
	local d=ease(t,.12,.24)*stay;self.bell.ImageTransparency=1-d;self.cut.brush.ImageTransparency=1-.9*d
	local M,u=self.M,self.u
	local away=if self.writing then 0 else 1
	-- the ropes: what is set goes to its place, the one he holds is the larger
	for i,q in self.rows do
		local on=i==self.at and away==1
		if K.spring(q.x,if t>.16+i*.04 then self:value(i) else 0,if self.still then 0 else S.TIME.bead,dt) then moving=true end
		if K.spring(q.near,if on then 1 else 0,if self.still then 0 else S.TIME.grow,dt) then moving=true end
		local v=ease(t,.12+i*.04,.18)*stay*away
		local g=1-v
		q.icon.ImageTransparency=g;q.name.TextTransparency=g;q.rope.ImageTransparency=g;q.set.ImageTransparency=g;q.bead.ImageTransparency=1-.95*v;q.sum.TextTransparency=g
		local at=math.clamp(q.x.x,0,1)
		q.set.Position=UDim2.fromOffset(q.from-u,q.y-M.set[2]*.35*u);q.set.Size=UDim2.fromOffset(math.max(1,q.long*at),M.set[2]*u)
		local side=(M.bead[1]+(M.bead[2]-M.bead[1])*q.near.x)*u
		q.bead.Size=UDim2.fromOffset(side,side);q.bead.Position=UDim2.fromOffset(q.from+q.long*at,q.y)
		q.mark.Size=UDim2.fromOffset(side*M.mark[1],M.mark[2]*u);q.mark.Position=UDim2.fromOffset(q.from+q.long*at,q.y+u*2);q.mark.ImageTransparency=1-v*q.near.x
		-- (the number runs with the bead)
		local said=S.said(at)
		if q.sum.Text~=said then q.sum.Text=said end
	end
	for i,q in self.pebbles do
		local on=self.at==#S.ROPES+i and away==1
		if K.spring(q.on,if self:is(i) then 1 else 0,if self.still then 0 else S.TIME.turn,dt) then moving=true end
		if K.spring(q.near,if on then 1 else 0,if self.still then 0 else S.TIME.grow,dt) then moving=true end
		local v=ease(t,.30+i*.04,.18)*stay*away
		q.disc.ImageTransparency=1-v;q.disc.ImageColor3=S.OFF:Lerp(C.ivory,q.on.x);q.tick.ImageTransparency=1-v*q.on.x
		local side=q.side*(1+.14*q.near.x);q.disc.Size=UDim2.fromOffset(side,side)
		q.name.TextTransparency=1-v;q.sub.TextTransparency=1-v
		-- (the one he is at is said in ivory)
		q.sub.TextColor3=S.PALE:Lerp(C.ivory,q.near.x)
	end
	local g=1-ease(t,.38,.18)*stay*away
	for _,q in {self.keys,self.tell} do q.word.TextTransparency=g;q.key.cap.BackgroundTransparency=g;q.key.text.TextTransparency=g end
	local h=1-ease(t,.38,.18)*stay
	self.home.word.TextTransparency=h;self.home.key.cap.BackgroundTransparency=h;self.home.key.text.TextTransparency=h;self.hint.TextTransparency=h
	self.arrow.disc.ImageTransparency=1-.95*(1-h);self.arrow.icon.ImageTransparency=h
	self.rest=not moving and self.laid==self:seal()
end
return S
