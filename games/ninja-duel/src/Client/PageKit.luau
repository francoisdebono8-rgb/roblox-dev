-- (DESIGN 25/12, the audit's choices: 1D 2D 3D 4E 5B 6D 7A 8B 9D 10D) The common
-- parts of the screens that follow the audit: the village menu (Client/PageMenu),
-- the dressing room (Client/Dressing), then the kit's tree and the duel's HUD.
-- One set of words, colours, surfaces and gestures for all of them:
--   tokens     ink, rice, jade, belt, gain; Nunito (thick titles, open body);
--              a grid of 8 at 1440 x 900 (margins 32, gaps 16, radius 16)
--   glass      smoked glass under what floats (a gradient and a light edge, no
--              blur that hides the game); `opaque` when it must be read
--   paper      warm paper for what is read
--   marker     the one mark that slides to the chosen line (150-180 ms, eased
--              out, a new press takes it from where it is)
--   knot       the belt's knot of the blue ninja: one tail points at the active
--              choice, both tails tied when the server says it is worn. This
--              mark is for that and nothing else.
--   press      80-100 ms: 98 %, back without overshoot
--   sheet      a panel 12 units away and invisible -> in place in 200-240 ms,
--              out in 150 ms, reversed from wherever it is
-- Reduced motion (the player's attribute NinjaReducedMotion, or the setting
-- when the engine has it): no move, no zoom, the states swap at once.
-- Presentation only. Behind the switch PageKit.enabled(): Config.UI4, or in
-- Studio the workspace attribute NinjaUI4 (the lab's copy); off, the screens
-- before it stay exactly as they were.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local AssetService=game:GetService("AssetService")

local K={}

-- ------------------------------------------------------------------ the switch
-- (26/12, passe commune 6) in Studio the attribute decides, on or off, when it is there: build.py sets it in
-- the work places, F3 turns it (Client/DevPages). `part`: "fight", the duel's screen (Client/FightHud), can stay
-- with the ones before while the menu and the village go out (Config.UI4Fight).
-- These screens are drawn: their titles, their buttons are pictures made in memory (Client/Ink). Where Roblox refuses
-- one (the setting of the experience's page turned off, a device without the room), he would have words on nothing:
-- asked once, with four points, and every screen stays the one before for the whole session.
local can:boolean?=nil
function K.draws():boolean
	if can==nil then
		local ok,im=pcall(function()
			local im=AssetService:CreateEditableImage({Size=Vector2.new(4,4)})
			im:WritePixelsBuffer(Vector2.zero,im.Size,buffer.create(64))
			return im
		end)
		can=ok and im~=nil
		if can then pcall(function() (im::any):Destroy() end) else warn("[PageKit] no picture can be made here, the screens before stay: "..tostring(im)) end
	end
	return can==true
end
function K.enabled(part:string?):boolean
	local on,fight=false,true
	pcall(function()
		local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)
		on=Config.UI4==true;fight=Config.UI4Fight~=false
	end)
	if part=="fight" and not fight then return false end
	pcall(function()
		if not RunService:IsStudio() then return end
		local set=workspace:GetAttribute("NinjaUI4")
		if type(set)=="boolean" then on=set end
	end)
	return on and K.draws()
end

-- ------------------------------------------------------------------ one press, one page
-- (27/12, tests/VillageFlow: every key on every page) Roblox calls all the listeners of a press, in an order it does not
-- say: a page heard the press that had just opened it. From the menu, Enter opened the market, which asked at once whether
-- he buys; Q on his path opened the duels, which put him in the queue. The same when one goes: B left the tournament, and
-- the village under it opened the duels. And the controls (Tab) come over any page: Q was heard by both. So a page that comes
-- or goes says `turned`, and answers a key only while it is `free`: nothing came or went in this frame, nobody is over it.
K.frame,K.turnedAt=0,-1
pcall(function() RunService.RenderStepped:Connect(function() K.frame+=1 end) end)
local there:{any}={} -- the pages that are up, the last one over the others
local function up(page:any):boolean
	if page.shown then return page:shown()==true end
	return page.on~=nil and page.on()==true
end
-- `on`: it comes; false: it goes. Nothing said of a page: something of the village moved, no more.
function K.turned(page:any?,on:boolean?)
	K.turnedAt=K.frame
	if page==nil then return end
	K.turnedTime=os.clock()
	local i=table.find(there,page);if i then table.remove(there,i) end
	if on then table.insert(there,page) end
end
-- The one over the others, if there is one.
function K.top():any?
	while #there>0 and not up(there[#there]) do table.remove(there) end
	return there[#there]
end
function K.free(page:any?):boolean
	if K.turnedAt==K.frame then return false end
	local top=if page then K.top() else nil
	return top==nil or top==page
end

-- ------------------------------------------------------------------ tokens
K.C={
	ink=Color3.fromHex("#192932"),
	rice=Color3.fromHex("#F0E6D0"),
	jade=Color3.fromHex("#17695C"),
	belt=Color3.fromHex("#B73C2F"),
	gain=Color3.fromHex("#EDB95C"),
	-- the ink's lighter and darker steps, the rice's shade (derived, not new hues)
	ink2=Color3.fromHex("#22363F"),
	ink3=Color3.fromHex("#0F1B21"),
	riceDim=Color3.fromHex("#B9B09C"),
	riceShade=Color3.fromHex("#DCCFB4"),
	jadeLit=Color3.fromHex("#1F8A79"),
}
-- (pure) WCAG contrast of two colours.
function K.contrast(a:Color3,b:Color3):number
	local function lum(c:Color3)
		local function ch(v) return if v<=.03928 then v/12.92 else ((v+.055)/1.055)^2.4 end
		return .2126*ch(c.R)+.7152*ch(c.G)+.0722*ch(c.B)
	end
	local la,lb=lum(a),lum(b)
	return (math.max(la,lb)+.05)/(math.min(la,lb)+.05)
end
K.FAMILY="rbxasset://fonts/families/Nunito.json"
K.FONT={
	title=Font.new(K.FAMILY,Enum.FontWeight.Heavy),
	action=Font.new(K.FAMILY,Enum.FontWeight.ExtraBold),
	strong=Font.new(K.FAMILY,Enum.FontWeight.Bold),
	body=Font.new(K.FAMILY,Enum.FontWeight.SemiBold),
}
-- sizes at the reference 1440 x 900
K.SIZE={title=40,head=28,action=22,body=18,small=15}
K.REF=Vector2.new(1440,900)
K.GRID={unit=8,margin=32,gap=16,radius=16,small=10}
-- (pure) The reference's scale on a screen; a phone held flat keeps its words
-- readable (never under .7).
function K.scaleFor(view:Vector2):number
	if view.X<=0 or view.Y<=0 then return 1 end
	local k=math.min(view.X/K.REF.X,view.Y/K.REF.Y)
	if K.isPhone(view) then return math.clamp(view.Y/560,.7,1) end
	return math.clamp(k,.62,1.35)
end
function K.isPhone(view:Vector2):boolean return view.Y<560 and view.X>view.Y end
-- (26/12, V8: « icônes et textes encore minuscules sur téléphone ») Nothing smaller, on any screen: what is
-- read, a pictogram, what a thumb presses (px). A small phone keeps these when the page shrinks with it.
K.LEAST={read=13,sign=20,touch=44}
-- (pure) A size of words once its page is scaled: never under what is read.
function K.read(size:number):number return math.max(K.LEAST.read,math.floor(size+.5)) end

-- ------------------------------------------------------------------ motion
K.T={press=.09,select=.165,open=.22,close=.15,scene=.28}
function K.reduced():boolean
	local r=false
	pcall(function()
		local p=Players.LocalPlayer
		r=p~=nil and p:GetAttribute("NinjaReducedMotion")==true
	end)
	if r then return true end
	pcall(function()
		local gs=UserSettings():GetService("UserGameSettings")
		r=(gs::any).ReducedMotion==true
	end)
	return r
end
local running=setmetatable({},{__mode="k"})
-- A tween on `gui`'s `props`, the one before it on the same object cancelled
-- (the next press takes it from where it is). Reduced motion: set at once.
function K.tween(gui,time,props,style,dir)
	local old=running[gui]
	if old then old:Cancel() end
	if K.reduced() or time<=0 then
		for k,v in props do (gui::any)[k]=v end
		running[gui]=nil
		return nil
	end
	local tw=TweenService:Create(gui,TweenInfo.new(time,style or Enum.EasingStyle.Quint,dir or Enum.EasingDirection.Out),props)
	running[gui]=tw
	tw:Play()
	return tw
end

-- ------------------------------------------------------------------ making
function K.make(class,parent,props)
	local o=Instance.new(class)
	for k,v in props or {} do (o::any)[k]=v end
	o.Parent=parent
	return o
end
function K.corner(o,r) return K.make("UICorner",o,{CornerRadius=UDim.new(0,r or K.GRID.radius)}) end
function K.pad(o,l,t,r,b)
	return K.make("UIPadding",o,{PaddingLeft=UDim.new(0,l or 0),PaddingTop=UDim.new(0,t or l or 0),PaddingRight=UDim.new(0,r or l or 0),PaddingBottom=UDim.new(0,b or t or l or 0)})
end
-- A line of words. `kind`: title, head, action, body, small.
function K.text(parent,words,kind,color,props)
	kind=kind or "body"
	local t=K.make("TextLabel",parent,{BackgroundTransparency=1,Text=words or "",TextColor3=color or K.C.rice,
		TextSize=K.SIZE[kind] or 18,FontFace=K.FONT[if kind=="head" then "title" elseif kind=="small" then "strong" else kind] or K.FONT.body,
		TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,
		Size=UDim2.new(1,0,0,math.ceil((K.SIZE[kind] or 18)*1.3)),RichText=false,TextWrapped=false})
	for k,v in props or {} do (t::any)[k]=v end
	return t
end
-- Smoked glass: the ink, a gradient from the top, a light edge. `opaque`: the
-- same ink, solid (for what must be read over a busy street).
function K.glass(parent,props,opaque)
	local g=K.make("Frame",parent,{BackgroundColor3=K.C.ink,BackgroundTransparency=if opaque then 0 else .16,BorderSizePixel=0})
	K.corner(g)
	K.make("UIGradient",g,{Rotation=90,Color=ColorSequence.new(K.C.ink2,K.C.ink3),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,if opaque then 0 else .1)})})
	K.make("UIStroke",g,{Color=K.C.rice,Transparency=.86,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	for k,v in props or {} do (g::any)[k]=v end
	return g
end
-- Warm paper.
function K.paper(parent,props)
	local p=K.make("Frame",parent,{BackgroundColor3=K.C.rice,BorderSizePixel=0})
	K.corner(p,K.GRID.small)
	K.make("UIGradient",p,{Rotation=90,Color=ColorSequence.new(K.C.rice,K.C.riceShade)})
	for k,v in props or {} do (p::any)[k]=v end
	return p
end

-- ------------------------------------------------------------------ press
-- A button's answer to the finger: 98 % at once, back without overshoot.
function K.press(button)
	local s=button:FindFirstChildOfClass("UIScale") or K.make("UIScale",button,{Scale=1})
	button.MouseButton1Down:Connect(function() K.tween(s,K.T.press*.5,{Scale=.98},Enum.EasingStyle.Quad) end)
	local function up() K.tween(s,K.T.press,{Scale=1},Enum.EasingStyle.Quad) end
	button.MouseButton1Up:Connect(up);button.MouseLeave:Connect(up)
	return s
end
-- A button with its words. `kind`: "primary" (jade, the one action with a
-- label), "quiet" (glass), "paper".
function K.button(parent,words,kind,onPress,props)
	local primary=kind=="primary"
	local b=K.make("TextButton",parent,{AutoButtonColor=false,Text="",BorderSizePixel=0,Selectable=true,
		BackgroundColor3=if primary then K.C.jade elseif kind=="paper" then K.C.rice else K.C.ink2,
		BackgroundTransparency=if primary or kind=="paper" then 0 else .2,Size=UDim2.fromOffset(200,56)})
	K.corner(b,K.GRID.small+2)
	if not primary and kind~="paper" then K.make("UIStroke",b,{Color=K.C.rice,Transparency=.8,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	local t=K.text(b,words,"action",if kind=="paper" then K.C.ink else K.C.rice,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
	K.pad(t,16,0)
	b:SetAttribute("PageKit",kind or "quiet")
	K.press(b)
	if onPress then b.Activated:Connect(onPress) end
	for k,v in props or {} do (b::any)[k]=v end
	return b,t
end

-- The sheet under the page that goes out to the glass's edges, a phone's notch included
-- (Client/Glass); the page itself where there is none.
function K.glassOf(gui)
	local ok,g=pcall(function() return require(script.Parent.Glass).of(gui) end)
	return ok and g or gui
end
-- A bare word that is pressed: no box, no frame; the drawn line round its letters keeps it
-- readable on any place. Returns the button and its words.
function K.word(parent,words,onPress,props)
	local b=K.make("TextButton",parent,{AutoButtonColor=false,BackgroundTransparency=1,Text="",Selectable=true})
	for k,v in props or {} do (b::any)[k]=v end
	local t=K.text(b,words,"action",K.C.rice,{Size=UDim2.fromScale(1,1),ZIndex=(b.ZIndex or 1)+1})
	K.make("UIStroke",t,{Color=K.C.ink3,Thickness=2.5,Transparency=.1})
	b.MouseEnter:Connect(function() K.tween(t,K.T.press,{TextColor3=K.C.gain}) end)
	b.MouseLeave:Connect(function() K.tween(t,K.T.press,{TextColor3=K.C.rice}) end)
	K.press(b)
	if onPress then b.Activated:Connect(onPress) end
	return b,t
end

-- ------------------------------------------------------------------ marker
-- The one mark of the chosen line: an end of the blue ninja's belt. It lies under the line
-- (its words stay on it, rice on red), comes from the sheet's own edge and ends in two cut
-- tails; it slides from where it is. `axis` "y": a column (the belt from the left edge);
-- "x": a row of tabs (the belt under the word, thin).
local Marker={}
Marker.__index=Marker
function K.marker(parent,props,axis)
	local m=setmetatable({axis=axis or "y"},Marker)
	local z=(props and props.ZIndex) or parent.ZIndex or 1
	m.frame=K.make("Frame",parent,{Name="Belt",BackgroundTransparency=1,BorderSizePixel=0,ZIndex=z})
	for k,v in props or {} do (m.frame::any)[k]=v end
	if m.axis=="y" then
		m.cloth=K.make("Frame",m.frame,{BackgroundColor3=K.C.belt,BorderSizePixel=0,Size=UDim2.new(1,-22,1,0),ZIndex=z})
		K.make("UIGradient",m.cloth,{Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.52,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.56,Color3.fromRGB(214,206,206)),ColorSequenceKeypoint.new(1,Color3.fromRGB(214,206,206))})})
		-- the two tails, cut on the slant
		for i,t in {{y=0,h=.56,w=46,r=-5},{y=.44,h=.56,w=34,r=6}} do
			local tail=K.make("Frame",m.frame,{BackgroundColor3=if i==1 then K.C.belt else K.C.belt:Lerp(K.C.ink3,.2),BorderSizePixel=0,AnchorPoint=Vector2.new(0,0),Position=UDim2.new(1,-26,t.y,0),Size=UDim2.new(0,t.w,t.h,0),Rotation=t.r,ZIndex=z-(i-1)})
			tail.Name="Tail"..i
		end
	else
		m.cloth=K.make("Frame",m.frame,{BackgroundColor3=K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,6,1,0),Size=UDim2.new(1,-12,0,6),ZIndex=z})
		K.corner(m.cloth,2)
		K.make("Frame",m.frame,{Name="Tail1",BackgroundColor3=K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(1,-14,1,7),Size=UDim2.fromOffset(6,13),Rotation=-18,ZIndex=z})
	end
	m.frame.Visible=false
	return m
end
-- (pure) Where the mark goes for a target: its position and size inside the
-- parent (pixels, the parent's own coordinates).
function K.markFor(target:GuiObject,parent:GuiObject,scale:number)
	local k=if scale and scale>0 then scale else 1
	local p=(target.AbsolutePosition-parent.AbsolutePosition)/k
	return UDim2.fromOffset(math.floor(p.X+.5),math.floor(p.Y+.5)),UDim2.fromOffset(math.floor(target.AbsoluteSize.X/k+.5),math.floor(target.AbsoluteSize.Y/k+.5))
end
function Marker:to(target,scale,instant)
	if not target then self.frame.Visible=false;return end
	local pos,size=K.markFor(target,self.frame.Parent,scale)
	-- (a column: the belt comes from the sheet's own edge)
	if self.axis=="y" then size=UDim2.fromOffset(size.X.Offset+pos.X.Offset,size.Y.Offset);pos=UDim2.fromOffset(0,pos.Y.Offset) end
	if instant or not self.frame.Visible then
		self.frame.Visible=true
		K.tween(self.frame,0,{Position=pos,Size=size})
	else
		K.tween(self.frame,K.T.select,{Position=pos,Size=size})
	end
	self.target=target
end

-- ------------------------------------------------------------------ stitch
-- The mark of what he looks at in the workshop (brief V2): a running stitch in red thread, the
-- one that mends the sleeve on the clothes stand. It lies under the choice and slides from where
-- it is; its loose end hangs. `n` stitches; :to(x,y,w) in the parent's own units (its middle, its
-- width), :off().
local Stitch={}
Stitch.__index=Stitch
-- (pure) A stitch's own small lean and drop: a hand's, never a rule's, the same every time.
function K.stitchLean(i:number):(number,number) return ((i*37)%11-5)*.9,((i*23)%7-3)*.05 end
function K.stitch(parent,n,thick,props)
	local s=setmetatable({},Stitch)
	s.frame=K.make("Frame",parent,{Name="Stitch",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(100,thick),Visible=false})
	for k,v in props or {} do (s.frame::any)[k]=v end
	local z=s.frame.ZIndex
	for i=1,n do
		local lean,drop=K.stitchLean(i)
		local d=K.make("Frame",s.frame,{BackgroundColor3=if i%3==0 then K.C.belt:Lerp(K.C.ink3,.12) else K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale((i-.5)/n,.5+drop),Size=UDim2.fromScale(.66/n,1),Rotation=lean,ZIndex=z})
		K.make("UICorner",d,{CornerRadius=UDim.new(1,0)})
	end
	local tail=K.make("Frame",s.frame,{BackgroundColor3=K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(1,thick*.6,.5,0),Size=UDim2.fromOffset(math.max(2,thick*.5),thick*4),Rotation=-24,ZIndex=z})
	K.make("UICorner",tail,{CornerRadius=UDim.new(1,0)})
	return s
end
function Stitch:to(x,y,w,instant)
	local goal={Position=UDim2.fromOffset(x,y),Size=UDim2.new(0,w,0,self.frame.Size.Y.Offset)}
	if instant or not self.frame.Visible then self.frame.Visible=true;K.tween(self.frame,0,goal) else K.tween(self.frame,K.T.select,goal) end
end
function Stitch:off() self.frame.Visible=false end

-- ------------------------------------------------------------------ knot
-- The belt's knot: a centre and two tails. "point": one tail out, toward the
-- line it is on (the choice being looked at); "tied": both tails crossed under
-- the centre (worn, said by the server); "off": hidden. Tied plays only after
-- the game said yes (Knot:tie), never on a press.
local Knot={}
Knot.__index=Knot
K.KNOT={w=26,h=22}
function K.knot(parent,props)
	local k=setmetatable({},Knot)
	local f=K.make("Frame",parent,{Name="Knot",BackgroundTransparency=1,Size=UDim2.fromOffset(K.KNOT.w,K.KNOT.h)})
	for key,v in props or {} do (f::any)[key]=v end
	local z=f.ZIndex
	local function tail(x,rot)
		local t=K.make("Frame",f,{BackgroundColor3=K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,0),
			Position=UDim2.fromOffset(x,9),Size=UDim2.fromOffset(6,13),Rotation=rot,ZIndex=z})
		K.corner(t,2)
		return t
	end
	k.left=tail(10,22)
	k.right=tail(16,-22)
	k.core=K.make("Frame",f,{BackgroundColor3=K.C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromOffset(13,8),Size=UDim2.fromOffset(12,9),ZIndex=z+1})
	K.corner(k.core,3)
	-- the knot reads in one colour too: a dark edge around its centre
	K.make("UIStroke",k.core,{Color=K.C.ink3,Thickness=1.5,Transparency=.2})
	k.frame=f
	k.state="off"
	f.Visible=false
	return k
end
-- (pure) The tails' angles for a state.
function K.knotAngles(state:string)
	if state=="tied" then return 22,-22 end
	if state=="point" then return 22,-78 end
	return 0,0
end
function Knot:set(state,instant)
	if state==self.state then return end
	self.state=state
	self.frame.Visible=state~="off"
	if state=="off" then return end
	local l,r=K.knotAngles(state)
	local t=if instant then 0 else K.T.select
	K.tween(self.left,t,{Rotation=l})
	K.tween(self.right,t,{Rotation=r,Position=UDim2.fromOffset(if state=="point" then 20 else 16,if state=="point" then 7 else 9)})
end
function Knot:tie() self:set("tied") end

-- ------------------------------------------------------------------ sheet
-- A panel that comes 12 units from `side` ("left", "right") and goes back the
-- same way, from wherever it is. Its group's transparency carries the fade
-- (a CanvasGroup), its position the 12 units.
local Sheet={}
Sheet.__index=Sheet
function K.sheet(parent,side,props)
	local s=setmetatable({side=side or "left",open=false},Sheet)
	s.group=K.make("CanvasGroup",parent,{BackgroundTransparency=1,GroupTransparency=1,Visible=false,BorderSizePixel=0})
	for k,v in props or {} do (s.group::any)[k]=v end
	s.home=s.group.Position
	return s
end
function Sheet:place(pos) self.home=pos;if self.open then self.group.Position=pos end end
function Sheet:show(on)
	on=on==true
	self.open=on
	local away=UDim2.new(self.home.X.Scale,self.home.X.Offset+(if self.side=="left" then -12 else 12),self.home.Y.Scale,self.home.Y.Offset)
	if on then
		if not self.group.Visible then self.group.Position=away;self.group.GroupTransparency=1 end
		self.group.Visible=true
		K.tween(self.group,K.T.open,{Position=self.home,GroupTransparency=0})
	else
		local tw=K.tween(self.group,K.T.close,{Position=away,GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		local function gone() if not self.open then self.group.Visible=false end end
		if tw then tw.Completed:Connect(gone) else gone() end
	end
end

-- ------------------------------------------------------------------ sound
-- Soft sounds of what the pages are made of: ink, paper, wood, cloth, a blade (Pro Sound Effects, the
-- engine's own library; loaded and measured in Studio 25/12 and 26/12). One for each thing done, never on
-- a mere hover; the screen reads without them.
--   brush  another entry of the menu         open, close  the blade parts the picture, and shuts it
--   paper  another kind, another page        wood         the rail slides
--   cloth  a sleeve pulled straight          tie          the game confirmed
--   bell   the settings: how loud it is now
-- `from` where it starts in the file (s), `long` how long it is heard, `speed` its pitch.
K.SOUND={
	tie={id="rbxassetid://9119079222",volume=.35,long=1.2},
	cloth={id="rbxassetid://9113837381",volume=.22,long=.55},
	brush={id="rbxassetid://9118768952",volume=.10,long=.17,from=.12,speed=1.4},
	paper={id="rbxassetid://9118835637",volume=.20,long=.42,from=.10,speed=1.1},
	wood={id="rbxassetid://9119200720",volume=.16,long=.35,speed=1.15},
	open={id="rbxassetid://9126284094",volume=.16,long=.5,speed=.82},
	close={id="rbxassetid://9126284094",volume=.09,long=.4,speed=1.12},
	-- (27/12) the settings' bell: the finger cymbal of the news (Shared/SoundBank, APM), slower
	bell={id="rbxassetid://1842361193",volume=.60,long=1.9,speed=.62},
}
local lastSound
function K.sound(kind)
	local q=K.SOUND[kind]
	if not q then return end
	pcall(function()
		-- (one at a time: the next choice cuts the one before)
		if lastSound and lastSound.Parent then lastSound:Destroy() end
		local s=Instance.new("Sound")
		s.Name="Cloth";s.SoundId=q.id;s.Volume=q.volume;s.PlaybackSpeed=(q.speed or 1)*(.96+math.random()*.08);s.TimePosition=q.from or 0
		s.SoundGroup=require(script.Parent.Mixer).group("NinjaSounds")
		s.Parent=game:GetService("SoundService")
		lastSound=s
		s:Play()
		task.delay(q.long,function() if s.Parent then TweenService:Create(s,TweenInfo.new(.12),{Volume=0}):Play();task.wait(.14);s:Destroy() end end)
	end)
end
function K.tieSound() K.sound("tie") end

-- ------------------------------------------------------------------ scale
-- A root frame scaled to the reference (UIScale), kept up to date.
function K.scaled(frame)
	local s=frame:FindFirstChildOfClass("UIScale") or K.make("UIScale",frame,{})
	local function fit()
		local cam=workspace.CurrentCamera
		s.Scale=K.scaleFor(cam and cam.ViewportSize or K.REF)
	end
	fit()
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end)
	return s
end

-- Where the engine's own buttons end, at the top left (its menu, its chat; they stand over everything
-- and no picture taken in Studio shows them): nothing to press or to read goes under them.
function K.bar():number
	local x=0
	pcall(function() x=game:GetService("GuiService").TopbarInset.Min.X end)
	return x
end
-- ------------------------------------------------------------------ rows
-- (pure) A name in rows, as the DESIGN's `wrap` cuts it on a piece of linen; a word too long for it is cut at its dash
-- (« Nine-Finger »).
function K.wrap(t:string,n:number):{string}
	local out={""}
	for w in string.gmatch(t,"%S+") do
		local last=out[#out]
		local head,tail=string.match(w,"^(.-%-)(.+)$")
		if head and (utf8.len(w) or #w)>n then
			if last=="" then out[#out]=head else table.insert(out,head) end
			table.insert(out,tail)
		elseif last~="" and (utf8.len(last) or #last)+(utf8.len(w) or #w)>=n then table.insert(out,w)
		else out[#out]=if last=="" then w else last.." "..w end
	end
	return out
end
-- (pure) A sentence in rows of at most `n` letters: the fewest rows; among those, all about as long, and rather cut where the
-- sentence breathes (« Kick off the air itself: / a second jump before you land. »).
K.BREATH=8 -- letters: what a row's end after a comma, a colon or a full stop is worth
function K.even(t:string,n:number):{string}
	local words={}
	for w in string.gmatch(t,"%S+") do table.insert(words,w) end
	if #words==0 then return {} end
	local function len(s) return utf8.len(s) or #s end
	-- the fewest rows
	local rows,row=1,""
	for _,w in words do local both=if row=="" then w else row.." "..w;if row~="" and len(both)>n then rows+=1;row=w else row=both end end
	local best,cost=nil,math.huge
	local function cut(from:number,left:number,out:{string},long:number,breaths:number)
		if left==1 then
			local last=table.concat(words," ",from)
			local most=math.max(long,len(last))
			local c=most-breaths*K.BREATH+(if most>n then 1000 else 0)
			if c<cost then best=table.clone(out);table.insert(best,last);cost=c end
			return
		end
		for i=from,#words-left+1 do
			local piece=table.concat(words," ",from,i)
			if i>from and len(piece)>n then break end
			table.insert(out,piece)
			cut(i+1,left-1,out,math.max(long,len(piece)),breaths+(if string.find(words[i],"[%.,:;!%?]$") then 1 else 0))
			table.remove(out)
		end
	end
	cut(1,math.min(rows,#words),{},0,0)
	return best
end
-- (pure) A name in `n` rows, the longest as short as it can be; `wide(text)`: how long one is. Nil: it has fewer words.
function K.split(name:string,n:number,wide:(string)->number):({string}?,number)
	local words={};for w in string.gmatch(name,"%S+") do table.insert(words,w) end
	if #words<n then return nil,0 end
	local best,least=nil,math.huge
	local function cut(from:number,left:number,rows:{string},most:number)
		if left==1 then
			local t=table.concat(words," ",from);local m=math.max(most,wide(t))
			if m<least then best=table.clone(rows);table.insert(best,t);least=m end
			return
		end
		for to=from,#words-left+1 do
			local t=table.concat(words," ",from,to)
			table.insert(rows,t);cut(to+1,left-1,rows,math.max(most,wide(t)));table.remove(rows)
		end
	end
	cut(1,n,{},0)
	return best,least
end
-- A word in its room (px): smaller when it must, down to what can be read, then cut. What a label measures is true a frame
-- after it is written: written whole first, then fitted, then measured again as it is drawn (small letters are a little wider
-- than their share). True: ask again on the next frame. `k`: the UIScale it stands in: what it measures is multiplied by it.
local fitted:any=setmetatable({},{__mode="k"})
function K.fit(t,words:string,z:number,room:number,k:number?):boolean
	local by=k or 1
	local q=fitted[t]
	local key=words.."|"..math.floor(z*100+.5)
	if not q or q.key~=key then
		fitted[t]={key=key}
		t.Text=words;t.TextSize=z
		return true
	end
	q.wide=q.wide or t.TextBounds.X/by
	local again=false
	if q.room~=room then
		q.room,q.size,q.keep=room,z,nil
		if q.wide>room then
			q.size=math.max(K.LEAST.read,math.floor(z*room/q.wide)) -- (a letter is drawn at a whole size)
			local wide=q.wide*q.size/z
			if wide>room+.5 then q.keep=math.max(1,math.floor((utf8.len(words) or #words)*room/wide)-2) end
			again=true
		end
	elseif (q.size~=z or q.keep) and q.sure~=room then
		if t.TextBounds.X/by<=room+.5 then q.sure=room
		else
			again=true
			if q.keep then q.keep=math.max(1,q.keep-1) elseif q.size>K.LEAST.read then q.size=math.max(K.LEAST.read,q.size-1) else q.keep=(utf8.len(words) or #words)-2 end
			if q.keep==1 then q.sure=room end
		end
	end
	local said=if q.keep then string.sub(words,1,(utf8.offset(words,q.keep+1) or q.keep+1)-1).."…" else words
	if t.TextSize~=q.size then t.TextSize=q.size end
	if t.Text~=said then t.Text=said end
	return again
end
-- ------------------------------------------------------------------ spring
-- What moves by itself (V5, V6): critically damped, never past its goal, taken over from where it
-- is. `s`: {x,v}; `time`: when 95 % of the way is done. False once it is there.
function K.spring(s,goal,time,dt)
	if K.still or time<=0 then s.x=goal;s.v=0;return false end
	local w=4.744/time
	local e=s.x-goal
	local k=math.exp(-w*dt)
	local v=s.v+w*e
	s.x=goal+(e+v*dt)*k
	s.v=(s.v-w*v*dt)*k
	if math.abs(s.x-goal)<2e-4 and math.abs(s.v)<2e-3 then s.x=goal;s.v=0;return false end
	return true
end
K.Marker,K.Knot,K.Sheet,K.Stitch=Marker,Knot,Sheet,Stitch
return K
