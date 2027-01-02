-- (DESIGN 26/12, V6: « enrichir celle que nous avons construite ») The village menu, « La coupe »:
-- one blow of the blade parts the picture. On one side the street and him, alive (Client/
-- MenuScene); on the other the night, with what the entry under the hand opens, drawn in ink.
--   the name       large, over the cut; its two halves come from either side and meet
--   where to go    six entries, three and three, always in the same place
--   what waits     a strip of linen at the foot of the street: his next one, and the way to him
--   one red        the stroke under the name: the thing that a press opens
-- Composition and values: tools/design/atelier_v6/menus6.py (1600 x 900; a phone 844 x 390).
-- Gestures: arrows / stick move (Menu.move), Enter / A / a click opens, N / B closes
-- (Client/HubClient); to walk closes it too. Everything that moves is a spring (K.spring), taken
-- over from where it is: he can change his mind at any moment.
-- Driven by Client/InkHud (Ink:setOpen, Ink:fill) when PageKit.enabled(). Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Text=require(Shared.Text)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local C=I.C

local Menu={}
Menu.__index=Menu
-- the grid: three and three; `way` is the linen, on its left
Menu.ROWS={
	{key="duels",title="DUELS",act="duels"},{key="techniques",title="TECHNIQUES",act="tree"},{key="dressing",title="DRESSING ROOM",act="dressing"},
	{key="map",title="MAP",act="map"},{key="shop",title="SHOP",act="shop"},{key="settings",title="SETTINGS",act="settings"},
}
-- (26/12, review of V6: « agrandir la navigation, réduire illustrations et titres de 10 à 15 % ») one table
-- for what moves: a press answers in .09 s, a choice settles in .18, the page comes in .34
Menu.TIME={press=.09,select=.18,draw=.28,open=.34,close=.24}
-- where the blade crosses the top and the foot of the picture (fractions of its width)
Menu.BLADE={.66,.42}
Menu.DESK={w=1600,h=900,cols={772,966,1254},rows={704,786},sign=44,read=32,gap=13,cell=74,art=610,at={.955,.435},way={56,752,440,92},name={.575,150,.87},porte={56,36,72},purse=56}
-- (26/12, V8: « icônes et textes encore minuscules sur téléphone ») nothing read under PageKit.LEAST
Menu.PHONE={w=844,h=390,cols={414,510,652},rows={284,337},sign=27,read=18,gap=6,cell=50,art=288,at={.97,.395},way={24,312,300,58},name={.53,60,.385},porte={24,14,40},purse=24}
-- the way each stroke is laid: its lean (degrees), and from which side (1: from the left)
Menu.BRUSH={duels={-26,1},techniques={64,1},dressing={12,-1},map={-10,1},shop={24,-1},settings={8,1}}
-- (pure) What a stroke shows and what it covers once its tip is at `d` (0..1): the offsets of the two
-- halves of the picture, along its way (the gradient's own unit: the picture's width).
function Menu.tip(d:number):number return -.62+1.24*d end
-- (pure) The next entry from `key`, one step of the grid; the linen is on the left of it.
function Menu.move(key:string?,dx:number,dy:number):string
	if key=="way" then return if dx~=0 then "map" elseif dy~=0 then "duels" else "way" end
	local i=1
	for n,r in Menu.ROWS do if r.key==key then i=n end end
	local col,row=(i-1)%3,(i-1)//3
	if dx<0 and col==0 then return "way" end
	col=math.clamp(col+dx,0,2);row=(row+dy)%2
	return Menu.ROWS[row*3+col+1].key
end
-- (pure) « BEAT ONIGIRI KEN » -> « Beat Onigiri Ken »: the words he reads are in small letters.
local SMALL={the=true,["and"]=true,of=true,to=true,a=true,["in"]=true,at=true,your=true,on=true,with=true,wants=true,meet=true,you=true,beat=true,["for"]=true,his=true,see=true,ask=true,go=true}
-- (string.lower leaves « RYŌ » its capital)
local LONG={["Ā"]="ā",["Ē"]="ē",["Ī"]="ī",["Ō"]="ō",["Ū"]="ū"}
local function low(t) return (string.gsub(string.lower(t),utf8.charpattern,LONG)) end
local function up(w) local n=utf8.offset(w,2) or 2;return Text.upper(string.sub(w,1,n-1))..string.sub(w,n) end
function Menu.words(t:string?):string
	local first=true
	return (string.gsub(low(t or ""),"[^%s]+",function(w)
		local keep=SMALL[w] and not first
		first=false
		return if keep then w else up(w)
	end))
end
-- (pure) « THE LOUDMOUTH  •  THE RAMEN STAND » → « THE LOUDMOUTH, THE RAMEN STAND ». (27/12, the DESIGN's run: « the
-- Loudmouth, , , the Ramen Stand »: between the brackets of a pattern a sign that is not plain ASCII is its three bytes, and
-- each gave its comma. One sign after the other; tools/syphodev/lint_src.py looks for the next one.)
Menu.DOTS={"•","▪","·"}
function Menu.commas(t:string?):string
	local out=t or ""
	for _,dot in Menu.DOTS do out=(string.gsub(out,"%s*"..dot.."%s*",", ")) end
	return out
end
-- (pure) A sentence with names in it: « WAITS FOR YOU  •  THE SOUTH CROSSING » -> « Waits for you, the South Crossing ». What the
-- village's goal says in plain words is small, a new sentence or a new item (a wide gap) opens on a capital, the rest is a name.
-- (02/01/2027, seen in Studio: « 13 Points Above you », « Waits for You, the South Crossing »)
local PLAIN={points=true,above=true,behind=true,right=true,waits=true,he=true,three=true,duels=true,["then"]=true,lost=true,last=true,time=true,take=true,it=true,back=true,by=true,hides=true}
function Menu.phrase(t:string?):string
	local first=true
	return (string.gsub(low(Menu.commas(t)),"(%s*)([^%s]+)",function(gap,w)
		if #gap>3 then first=true end
		local bare=string.match(w,"^(.-)[,%.!?]*$") or w
		local keep=(SMALL[bare] or PLAIN[bare]) and not first
		first=string.find(w,"[%.!?]$")~=nil
		return gap..(if keep then w else up(w))
	end))
end
-- (pure) « As THE HARD WORKER, level 1 » -> « As the Hard Worker, level 1 » (02/01/2027, seen in Studio, in the menu).
function Menu.asHim(t:string):string
	return (string.gsub(t,"^As (.-), level",function(name) return "As "..(string.gsub(Menu.words(name),"^The ","the "))..", level" end))
end
-- (pure) A line in sentence case, whatever its capitals.
function Menu.line(t:string?):string
	if type(t)~="string" or t=="" then return "" end
	if Text.upper(t)==t then t=low(t) end
	return up(t)
end
-- (pure) The blade on a screen of w by h: where it is at a height, its lean (radians), the unit
-- vector out of the night towards its inside.
function Menu.edge(w:number,h:number,y:number):number return w*(Menu.BLADE[1]+(Menu.BLADE[2]-Menu.BLADE[1])*y/h) end
function Menu.lean(w:number,h:number):(number,number,number)
	local dx=w*(Menu.BLADE[1]-Menu.BLADE[2])
	local n=math.sqrt(dx*dx+h*h)
	return math.atan2(dx,h),h/n,dx/n
end

local function spring(x) return {x=x,v=0} end
function Menu.new(gui,actions)
	-- the drawings are made, the workshop's cloth cut, once the arrival's rush is over
	task.delay(1,function()
		pcall(I.ready)
		for _,n in {"stroke","disc","ring","linen","ridges","dots"} do pcall(I.art,n);task.wait() end
		for _,r in Menu.ROWS do pcall(I.art,"sp_"..r.key);task.wait();pcall(I.art,r.key);task.wait();pcall(I.art,"w_"..r.key.."_a");pcall(I.art,"w_"..r.key.."_b");task.wait() end
		pcall(function() require(script.Parent.Dressing).warm() end)
	end)
	local self=setmetatable({gui=gui,actions=actions or {},selected="duels",open=false,cells={},lines={},way=spring(0),opened=spring(0),named=spring(1),drawn=spring(1),over=spring(0),wayPress=spring(0)},Menu)
	-- its own sheet, to the glass's edges, just under the HUD
	local layer=nil
	pcall(function() layer=require(script.Parent.Glass).sheet(gui,"NinjaMenu",-1) end)
	self.layer=layer or gui
	local root=K.make("Frame",self.layer,{Name="PageMenu",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=40})
	self.root=root
	self.sheet={group=root} -- (Client/HubClient hides it in the frame of the dressing room's cut)
	local okS,Scene=pcall(function() return require(script.Parent.MenuScene) end)
	if okS then self.scene=Scene.new() else warn("[MenuScene] ",Scene) end
	self:build()
	-- (seen in Studio: the camera's new size is told before the page has it) the page's own size is followed
	pcall(function() root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(function() self:build();if self.open then self:select(self.selected,true) end end) end) end)
	UIS.InputBegan:Connect(function(input,processed)
		if not self.open or processed or not K.free(self) then return end
		local kc=input.KeyCode
		if kc==Enum.KeyCode.Down then self:go(0,1) elseif kc==Enum.KeyCode.Up then self:go(0,-1)
		elseif kc==Enum.KeyCode.Left then self:go(-1,0) elseif kc==Enum.KeyCode.Right then self:go(1,0)
		elseif kc==Enum.KeyCode.DPadLeft then self:go(-1,0) elseif kc==Enum.KeyCode.DPadRight then self:go(1,0) elseif kc==Enum.KeyCode.DPadUp then self:go(0,-1)
		-- (the same button opens the menu: not that press)
		elseif kc==Enum.KeyCode.DPadDown then if os.clock()-(self.openedAt or 0)>.12 then self:go(0,1) end
		elseif kc==Enum.KeyCode.Return or kc==Enum.KeyCode.KeypadEnter or kc==Enum.KeyCode.ButtonA then self:activate(self.selected)
		-- he walks: the menu lets him go
		elseif (kc==Enum.KeyCode.W or kc==Enum.KeyCode.A or kc==Enum.KeyCode.S or kc==Enum.KeyCode.D) and self.actions.toggle then self.actions.toggle() end
	end)
	UIS.InputChanged:Connect(function(input)
		if self.open and input.KeyCode==Enum.KeyCode.Thumbstick1 then
			local x,y=input.Position.X,input.Position.Y
			if math.max(math.abs(x),math.abs(y))<.35 then self.pushed=nil
			elseif math.max(math.abs(x),math.abs(y))>.65 and not self.pushed then
				self.pushed=true
				if math.abs(x)>math.abs(y) then self:go(if x>0 then 1 else -1,0) else self:go(0,if y>0 then -1 else 1) end
			end
		end
	end)
	return self
end

-- ------------------------------------------------------------------ what is on the picture
function Menu:build()
	local cam=workspace.CurrentCamera
	local view=if self.root.AbsoluteSize.X>10 then self.root.AbsoluteSize else (cam and cam.ViewportSize or Vector2.new(1600,900))
	if self.view==view then return end
	self.view=view
	for _,g in self.root:GetChildren() do g:Destroy() end
	if self.named then self.named.key=nil end -- (its name and its drawing are to be laid again)
	local phone=K.isPhone(view)
	self.phone=phone
	local L=if phone then Menu.PHONE else Menu.DESK
	local u=math.min(view.X/L.w,view.Y/L.h)
	self.L,self.u=L,u
	local root=self.root
	-- (a phone's notch: what is read keeps off it)
	local notch=0
	pcall(function() notch=math.max(0,self.gui.AbsolutePosition.X-self.root.AbsolutePosition.X) end)
	notch=math.min(notch,60)
	local W,H=view.X,view.Y
	local ox=(W-L.w*u) -- the night's side is held by the right edge
	local function R(x) return ox+x*u end
	local function B(y) return H-(L.h-y)*u end
	local function px(n) return math.floor(n*u+.5) end
	local function fs(n) return K.read(n*u) end -- (words)
	-- (27/12, the whole village gone through with a finger, tests/VillagePhone) a finger had no way out of here, only keys: the
	-- street, this side of the blade, is the way back to it. Two pieces, for the blade leans; what is read there keeps its press
	self.streets={}
	for i=1,2 do
		local s=K.make("TextButton",root,{Name="Street",Visible=self.open,AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=false,Position=UDim2.fromOffset(0,(i-1)*H/2),Size=UDim2.fromOffset(math.max(0,Menu.edge(W,H,i*H/2)-px(10)),H/2),ZIndex=1})
		s.InputBegan:Connect(function(input)
			local U=Enum.UserInputType
			if (input.UserInputType==U.Touch or input.UserInputType==U.MouseButton1) and self.open and K.free(self) and self.actions.toggle then self.actions.toggle() end
		end)
		self.streets[i]=s
	end
	-- the night: a sheet turned as the blade, its light edge before it
	local lean,nx,ny=Menu.lean(W,H)
	local long=math.sqrt(W*W+H*H)*1.3
	local mid=Vector2.new(Menu.edge(W,H,H/2),H/2)
	self.normal=Vector2.new(nx,ny)
	local function turned(name,color,from,wide,z)
		local at=mid+self.normal*(from+wide/2)
		local f=K.make("Frame",root,{Name=name,BackgroundColor3=color,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(wide,long),Rotation=math.deg(lean),Position=UDim2.fromOffset(at.X,at.Y),ZIndex=z})
		return {f,at}
	end
	self.slide={turned("Edge",C.ivory,-px(if phone then 7 else 15),px(if phone then 16 else 30),40),turned("Night",C.night,0,W*1.2,41)}
	-- what the night holds: it comes with it
	local hold=K.make("Frame",root,{Name="Hold",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=42})
	self.hold=hold
	I.draw(hold,"ridges",C.far,{Position=UDim2.fromOffset(W*.44,H*.50),Size=UDim2.fromOffset(W*.60,H*.52),ImageTransparency=.70,ZIndex=42})
	I.draw(hold,"dots",C.ivory,{Position=UDim2.fromOffset(W-px(L.h*1.05),0),Size=UDim2.fromOffset(px(L.h*1.05),px(L.h*.82)),ImageTransparency=.89,ZIndex=42})
	-- the drawing of the entry: its brush stroke, then the thing itself. Two of each: one comes, one goes
	self.arts={}
	local z=px(L.art)
	self.artAt=Vector2.new(W-z*L.at[1],H*L.at[2]-z*.5)
	for i=1,2 do
		local sp=I.draw(hold,"stroke",C.blue,{Size=UDim2.fromOffset(z,z),ImageTransparency=1,ZIndex=43})
		local im=I.draw(hold,"stroke",nil,{Size=UDim2.fromOffset(z,z),ImageTransparency=1,ZIndex=44})
		self.arts[i]={sp=sp,im=im,sweep={K.make("UIGradient",sp,{}),K.make("UIGradient",im,{})},key=nil}
	end
	self.art=1
	-- where his hand is: one wash of blue ink that glides from an entry to the next
	self.mark=I.draw(hold,"stroke",C.blue,{AnchorPoint=Vector2.new(.5,.5),ImageTransparency=1,ZIndex=45})
	self.glide={x=spring(0),y=spring(0),w=spring(0),a=spring(0)}
	-- where to go
	for i,r in Menu.ROWS do
		local col,row=(i-1)%3,(i-1)//3
		local x,y=R(L.cols[col+1]),B(L.rows[row+1])
		local wide=(L.cols[col+2] or L.w-(if phone then 8 else 20))-L.cols[col+1]
		local b=K.make("TextButton",hold,{Name=r.key,AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=true,Position=UDim2.fromOffset(x-px(10),y+px(L.read/2)-px(L.cell/2)),Size=UDim2.fromOffset(px(wide-4),px(L.cell)),ZIndex=47})
		b.SelectionImageObject=K.make("Frame",nil,{BackgroundTransparency=1})
		local sign=I.sign(hold,r.key,px(L.sign),C.ivory,{AnchorPoint=Vector2.new(.5,.5),ZIndex=46})
		-- (what is read is in Inter: the cut letters are kept for the name)
		local word=I.text(hold,Menu.words(r.title),px(L.read),"strong",C.ivory,{AnchorPoint=Vector2.new(0,.5),ZIndex=46})
		self.cells[r.key]={b=b,sign=sign,word=word,x=x,y=y+px(L.read)*.5,lit=spring(0),press=spring(0)}
		b.MouseButton1Down:Connect(function() self:down(r.key,true) end)
		b.MouseButton1Up:Connect(function() self:down(r.key,false) end)
		b.MouseLeave:Connect(function() self:down(r.key,false) end)
		b.MouseEnter:Connect(function() self:select(r.key) end)
		b.SelectionGained:Connect(function() self:select(r.key) end)
		-- (27/12, a finger: it goes out, and its words with it; one pressed then opened its page all the same)
		b.Activated:Connect(function() if not self.open then return end;self:select(r.key);self:activate(r.key) end)
	end
	-- the name over the cut
	local over=K.make("Frame",root,{Name="Name",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=48})
	self.nameHold=over
	self.halves={I.draw(over,"disc",nil,{ImageTransparency=1,ZIndex=49}),I.draw(over,"disc",nil,{ImageTransparency=1,ZIndex=49})}
	self.trait=I.shape(over,"ligne",C.red,{AnchorPoint=Vector2.new(0,.5),Size=UDim2.fromOffset(0,px(if phone then 8 else 15)),Rotation=-4,ZIndex=50})
	self.sub=I.text(over,"",fs(if phone then 15 else 21),"half",C.ivory,{Rotation=-4,ZIndex=50})
	K.make("UIStroke",self.sub,{Color=C.night,Thickness=math.max(1.5,u*3),LineJoinMode=Enum.LineJoinMode.Round})
	-- what waits for him, and the way there: a strip of the lookout's linen
	local w=L.way
	local strip=K.make("TextButton",root,{Name="way",AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=true,Position=UDim2.fromOffset(notch+px(w[1]),B(w[2])),Size=UDim2.fromOffset(px(w[3]),px(w[4])),ZIndex=48})
	strip.SelectionImageObject=K.make("Frame",nil,{BackgroundTransparency=1})
	self.strip=strip;self.stripAt=Vector2.new(notch+px(w[1]),B(w[2]))
	I.draw(strip,"linen",Color3.fromHex("#0B0F1E"),{Position=UDim2.fromOffset(px(3),px(6)),Size=UDim2.fromScale(1,1),Rotation=-1.4,ZIndex=48})
	I.draw(strip,"linen",C.linen,{Size=UDim2.fromScale(1,1),Rotation=-1.4,ZIndex=49})
	I.sign(strip,"way",px(if phone then 32 else 46),C.ink,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,px(if phone then 11 else 22),.5,0),ZIndex=50})
	self.head=I.text(strip,"",fs(if phone then 15 else 21),"strong",C.ink,{Position=UDim2.fromOffset(px(if phone then 52 else 84),px(if phone then 8 else 17)),AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromOffset(px(w[3]-(if phone then 62 else 104)),math.max(px(28),20)),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=50})
	self.next=I.text(strip,"",fs(if phone then 13 else 16),"body",C.soft,{Position=UDim2.fromOffset(px(if phone then 52 else 84),px(if phone then 29 else 46)),AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromOffset(px(w[3]-(if phone then 62 else 104)),math.max(px(24),18)),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=50})
	self.stripLine=I.shape(strip,"ligne",C.ink,{Position=UDim2.new(0,px(if phone then 51 else 82),1,-px(if phone then 7 else 15)),Size=UDim2.fromOffset(0,px(if phone then 6 else 10)),Rotation=-1.4,ZIndex=50})
	strip.MouseEnter:Connect(function() self:select("way") end)
	strip.SelectionGained:Connect(function() self:select("way") end)
	strip.MouseButton1Down:Connect(function() self:down("way",true) end)
	strip.MouseButton1Up:Connect(function() self:down("way",false) end)
	strip.MouseLeave:Connect(function() self:down("way",false) end)
	strip.Activated:Connect(function() if not self.open then return end;self:select("way");self:activate("way") end)
	-- La Porte, and who he is
	local p=L.porte
	local who=K.make("TextButton",root,{Name="Rank",AutoButtonColor=false,Text="",BackgroundTransparency=1,Position=UDim2.fromOffset(notch+math.max(px(p[1])-px(6),K.bar()+px(if phone then 8 else 12)),px(p[2])),Size=UDim2.fromOffset(px(if phone then 170 else 320),px(p[3]+4)),ZIndex=48})
	self.who=who
	I.draw(who,"disc",C.night,{Size=UDim2.fromOffset(px(p[3]*1.18),px(p[3]*1.18)),Position=UDim2.fromOffset(-px(p[3]*.09),-px(p[3]*.09)),ImageTransparency=.06,ZIndex=48})
	I.shape(who,"mark",C.ivory,{Position=UDim2.fromOffset(px(p[3]*.22),px(p[3]*.24)),Size=UDim2.fromOffset(px(p[3]*.56),px(p[3]*.52)),ZIndex=49})
	local function edged(t) K.make("UIStroke",t,{Color=C.night,Thickness=math.max(1.5,u*2.4),LineJoinMode=Enum.LineJoinMode.Round,Transparency=.05});return t end
	edged(I.text(who,(Players.LocalPlayer and Players.LocalPlayer.DisplayName) or "",fs(if phone then 15 else 22),"strong",C.ivory,{Position=UDim2.fromOffset(px(p[3]*1.24),px(p[3]*.12)),ZIndex=49}))
	self.rank=edged(I.text(who,"",fs(if phone then 13 else 16),"half",C.haze,{Position=UDim2.fromOffset(px(p[3]*1.24),px(p[3]*(if phone then .58 else .54))),ZIndex=49}))
	who.Activated:Connect(function() if self.actions.ranks then self.actions.ranks() end end)
	-- (31/12, the DESIGN: « le torii en haut à gauche ») a finger's way out: the gate, back to the street
	if phone then
		local g=math.max(px(p[3]*1.18),K.LEAST.touch)
		local gate=K.make("TextButton",who,{Name="Gate",AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=false,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(px(p[3]/2),px(p[3]/2)),Size=UDim2.fromOffset(g,g),ZIndex=51})
		gate.Activated:Connect(function() if self.open and self.actions.toggle then self.actions.toggle() end end)
	end
	-- his purse
	self.purse=I.text(hold,"",fs(if phone then 16 else 23),"strong",C.ivory,{AnchorPoint=Vector2.new(1,0),TextXAlignment=Enum.TextXAlignment.Right,Position=UDim2.fromOffset(W-px(L.purse),px(if phone then 17 else 41)),ZIndex=46})
	self.coin=I.sign(hold,"shop",px(if phone then 21 else 28),C.ivory,{AnchorPoint=Vector2.new(1,0),ZIndex=46})
	self:said()
	self:place()
end
-- (pure) A line with its last item off ("a, b, c" → "a, b…"); nil: nothing to take off.
function Menu.shorter(t:string):string?
	local head=string.match((string.gsub(t,"…$","")),"^(.+),[^,]+$")
	return if head then head.."…" else nil
end
-- The words that change.
function Menu:said()
	local d=self.d or {}
	self.head.Text=if (d.head or "")~="" then Menu.words(d.head) else "Walk the village"
	local sub=(string.gsub(Menu.phrase(d.sub),"%s+"," "))
	self.next.Text=if sub~="" then sub else "Show me the way"
	-- (V8: "the Hard…", seen on both screens) too long for its linen, it stops at a whole name
	task.defer(function()
		local t=self.next
		for _=1,4 do
			local short=if t.Parent and not t.TextFits then Menu.shorter(t.Text) else nil
			if not short then return end
			t.Text=short
		end
	end)
	self.rank.Text=if d.rank then Menu.words(d.rank.name) else ""
	local n=tostring(math.floor(tonumber(d.ryo) or 0))
	repeat local m,k=string.gsub(n,"^(%d+)(%d%d%d)","%1,%2");n=m until k==0
	self.purse.Text=n
	task.defer(function() if self.purse.Parent then self.coin.Position=UDim2.fromOffset(self.view.X-math.floor(self.L.purse*self.u+.5)-self.purse.TextBounds.X-math.floor(self.u*(if self.phone then 5 else 9)),self.purse.Position.Y.Offset-math.floor(self.u*(if self.phone then 0 else 1))) end end)
	self.lines={
		duels=if d.duelsLine=="NO KIT YET" then "Choose an inspiration first" elseif (d.duelsLine or "")~="" then Menu.line(Menu.asHim(d.duelsLine)) else "Challenge a master or a player",
		techniques=if (d.treeLine or "")~="" then Menu.line(d.treeLine) else "What you know, what comes next",
		dressing="Try on what you own",map=d.place or "Konoha",shop="Outfits, weapons, Ryō",settings="Sound, keys, comfort",
	}
	if self.sub and self.selected~="way" then self.sub.Text=self.lines[self.selected] or "" end
end
function Menu:fill(d) self.d=d or {};self:said() end

-- ------------------------------------------------------------------ the entry under the hand
function Menu:go(dx,dy)
	local key=Menu.move(self.selected,dx,dy)
	self:select(key)
	pcall(function() if GuiService.SelectedObject then GuiService.SelectedObject=if key=="way" then self.strip else self.cells[key].b end end)
end
-- What is pressed gives, at once: the entry under a finger, or for a beat with a key.
function Menu:down(key,on)
	self.held=if on then key elseif self.held==key then nil else self.held
	self.moving=true
end
function Menu:activate(key)
	local cell=if key=="way" then self.wayPress else self.cells[key] and self.cells[key].press
	if cell then cell.x=1;cell.v=0;self.moving=true end
	K.sound("open")
	local a=if key=="way" then (self.actions.way or self.actions.map) else nil
	for _,r in Menu.ROWS do if r.key==key then a=self.actions[r.act] end end
	if a then a() end
end
function Menu:select(key,instant)
	if key==self.selected and not instant and self.named.key==key then return end
	if key~=self.selected and self.open and not instant then K.sound(if key=="way" then "paper" else "brush") end
	self.selected=key
	if self.scene then pcall(self.scene.act,self.scene,key) end
	-- (the linen has its own stroke: the name that was there stays, dimmed)
	if key~="way" then
		local last=self.arts[self.art]
		if last.key~=key then
			-- the stroke before covers what was there; stopped on its way by a third, it stays as far as it
			-- went and goes out under it: he never waits for a drawing
			last.cut=self.drawn.x<.8
			self.art=3-self.art
			local a=self.arts[self.art]
			a.key=key;a.cut=nil;a.sp.ImageTransparency=1;a.im.ImageTransparency=1
			I.show(a.sp,"sp_"..key);I.show(a.im,key)
			local way=Menu.BRUSH[key]
			self.brush=way
			local bare,full=NumberSequenceKeypoint.new,NumberSequence.new
			-- (its tip is not a ruler's: two steps, a dry one before the full one)
			local laid=if way[2]>0 then full({bare(0,0),bare(.455,0),bare(.49,.55),bare(.50,.35),bare(.535,1),bare(1,1)}) else full({bare(0,1),bare(.465,1),bare(.50,.35),bare(.51,.55),bare(.545,0),bare(1,0)})
			local left=if way[2]>0 then full({bare(0,1),bare(.47,1),bare(.53,0),bare(1,0)}) else full({bare(0,0),bare(.47,0),bare(.53,1),bare(1,1)})
			for _,g in a.sweep do g.Rotation=way[1];g.Transparency=laid end
			if not last.cut then for _,g in last.sweep do g.Rotation=way[1];g.Transparency=left end end
			self.drawn.x=0;self.drawn.v=0
			self.named.x=0;self.named.v=0;self.named.key=key
			local at=require(script.Parent.InkArt).words[key]
			self.word=at
			for i,h in self.halves do I.show(h,"w_"..key.."_"..(if i==1 then "a" else "b"));h.Size=UDim2.fromOffset(at[1]*self:nk(),at[2]*self:nk()) end
			self.sub.Text=self.lines[key] or ""
		end
	end
	if instant or K.reduced() then self.drawn.x=1;self.named.x=1 end
	self.moving=true
end
-- The baked names are drawn for 1600 x 900.
function Menu:nk() return self.u*self.L.name[3] end
-- Everything where its springs say.
function Menu:place()
	local L,u,W,H=self.L,self.u,self.view.X,self.view.Y
	local o=self.opened.x
	local off=self.normal*((1-o)*W*.72)
	for i,s in self.slide do local at=s[2]+off*(if i==1 then .92 else 1);s[1].Position=UDim2.fromOffset(at.X,at.Y) end
	self.hold.Position=UDim2.fromOffset(off.X,off.Y*.4)
	-- the drawing: the brush first, the thing laid on it
	local d=self.drawn.x
	local z=L.art*u
	local way=self.brush or {14,1}
	local rad0=math.rad(way[1])
	local tip=Menu.tip(d)*way[2]
	local offset=Vector2.new(tip*math.cos(rad0),tip*math.sin(rad0))
	for i,a in self.arts do
		local mine=i==self.art
		if a.key then
			if mine then
				a.sp.ImageTransparency=.05;a.im.ImageTransparency=0
				-- the wash runs ahead of the drawing laid on it
				a.sweep[1].Offset=offset
				local late=Menu.tip(math.clamp(d*1.12-.12,0,1))*way[2]
				a.sweep[2].Offset=Vector2.new(late*math.cos(rad0),late*math.sin(rad0))
				local s=1.06-.06*d
				a.im.Size=UDim2.fromOffset(z*s,z*s)
				a.im.Position=UDim2.fromOffset(self.artAt.X-z*(s-1)/2,self.artAt.Y-z*(s-1)/2)
				a.sp.Position=UDim2.fromOffset(self.artAt.X,self.artAt.Y)
			elseif a.cut then
				a.sp.ImageTransparency=math.max(a.sp.ImageTransparency,math.min(1,d*3.4))
				a.im.ImageTransparency=math.max(a.im.ImageTransparency,math.min(1,d*3.4))
			else
				for _,g in a.sweep do g.Offset=offset end
				if d>=1 then a.sp.ImageTransparency=1;a.im.ImageTransparency=1 end
			end
		else a.sp.ImageTransparency=1;a.im.ImageTransparency=1 end
	end
	-- the name: its halves meet on the cut
	local at=self.word
	if at then
		local k=self:nk()
		local cap=at[5]*k
		local y=H*L.name[1]-cap*.5
		local x=math.min(Menu.edge(W,H,y+cap)-L.name[2]*u*(if at[1]>800 then 1.30 elseif at[1]>700 then 1.10 else .95),W-at[1]*k-6*u)
		local n=self.named.x
		local far=(1-n)*W*.10
		local rad=math.rad(-4)
		local cx,cy=math.cos(rad),math.sin(rad)
		local dim=if self.selected=="way" then .45 else 0
		self.dim=self.dim or spring(0)
		for i,h in self.halves do
			local s=if i==1 then -1 else 1
			h.Position=UDim2.fromOffset(x-at[3]*k+s*far*cx,y-at[4]*k+s*far*cy+(1-o)*H*.05)
			h.ImageTransparency=1-math.clamp(n*2.4,0,1)*math.clamp(o*1.6-.6,0,1)*(1-self.dim.x)
		end
		-- (a turned object turns round its own middle)
		local w=(at[6]+30*u)*k*math.clamp(n*1.5-.5,0,1)
		local lx,ly=x+cap*.05-cap*1.12*cy,y+cap*1.14*cx
		self.trait.AnchorPoint=Vector2.new(.5,.5)
		self.trait.Size=UDim2.fromOffset(w,self.trait.Size.Y.Offset)
		self.trait.Position=UDim2.fromOffset(lx+w/2*cx,ly+w/2*cy)
		self.trait.ImageTransparency=if self.selected=="way" then 1 else 1-math.clamp(o*2-1,0,1)
		local bw=self.sub.TextBounds.X
		self.sub.AnchorPoint=Vector2.new(.5,.5)
		local sy=ly+(if self.phone then 17 else 34)*u
		self.sub.Position=UDim2.fromOffset(lx+cap*.06+bw/2*cx,sy+bw/2*cy)
		self.sub.TextTransparency=1-math.clamp(n*2-1,0,1)*math.clamp(o*2-1,0,1)*(1-self.dim.x)
		self.sub.UIStroke.Transparency=self.sub.TextTransparency
	end
	for _,c in self.cells do
		local lit=c.lit.x
		local a=.30*(1-lit)
		local give=1-.06*c.press.x
		c.sign.ImageTransparency=a;c.word.TextTransparency=a
		c.sign.Size=UDim2.fromOffset(L.sign*u*give,L.sign*u*give);c.word.TextSize=math.max(8,math.floor(L.read*u*(1-.04*c.press.x)+.5))
		c.sign.Position=UDim2.fromOffset(c.x+L.sign*u*.5,c.y);c.word.Position=UDim2.fromOffset(c.x+(L.sign+L.gap)*u,c.y)
	end
	local g=self.glide
	self.mark.Position=UDim2.fromOffset(g.x.x,g.y.x);self.mark.Size=UDim2.fromOffset(g.w.x,L.cell*u*1.04)
	self.mark.ImageTransparency=1-.62*g.a.x
	local s=self.way.x
	self.strip.Position=UDim2.fromOffset(self.stripAt.X-(1-o)*W*.22,self.stripAt.Y-s*4*u+self.wayPress.x*3*u)
	self.stripLine.Size=UDim2.fromOffset(s*(L.way[3]*.62)*u,self.stripLine.Size.Y.Offset)
	self.stripLine.Visible=s>.02
	self.who.Position=UDim2.fromOffset(self.who.Position.X.Offset,L.porte[2]*u-(1-o)*90*u)
end
function Menu:step(dt)
	K.still=K.reduced()
	local T=Menu.TIME
	local a=K.spring(self.opened,if self.open then 1 else 0,if self.open then T.open else T.close,dt)
	local b=K.spring(self.drawn,1,T.draw,dt)
	local c=K.spring(self.named,1,T.select*1.25,dt)
	local d=K.spring(self.way,if self.selected=="way" then 1 else 0,T.select,dt)
	self.dim=self.dim or spring(0)
	local e=K.spring(self.dim,if self.selected=="way" then .6 else 0,T.select,dt)
	local f=false
	for key,cell in self.cells do
		if K.spring(cell.lit,if self.selected==key then 1 else 0,T.select,dt) then f=true end
		if K.spring(cell.press,if self.held==key then 1 else 0,T.press,dt) then f=true end
	end
	if K.spring(self.wayPress,if self.held=="way" then 1 else 0,T.press,dt) then f=true end
	-- the wash under the entry: it leaves from the one before
	local on=self.cells[self.selected]
	local gl=self.glide
	if on then
		local L,u=self.L,self.u
		local wide=(L.sign+L.gap)*u+on.word.TextBounds.X
		local x,y,w=on.x+wide*.5,on.y,wide+(if self.phone then 42 else 84)*u
		if gl.a.x<.02 then gl.x.x,gl.y.x,gl.w.x=x,y,w;gl.x.v=0;gl.y.v=0;gl.w.v=0 end
		if K.spring(gl.x,x,T.select,dt) then f=true end
		if K.spring(gl.y,y,T.select,dt) then f=true end
		if K.spring(gl.w,w,T.select,dt) then f=true end
	end
	if K.spring(gl.a,if on then 1 else 0,T.select,dt) then f=true end
	K.still=nil
	if a or b or c or d or e or f or self.moving then self.moving=nil;self:place() end
	if not self.open and self.opened.x<.01 then self.root.Visible=false;self:rest() end
end
function Menu:rest() if self.conn then self.conn:Disconnect();self.conn=nil end end

-- ------------------------------------------------------------------ in, out
function Menu:show(on)
	on=on==true
	if on==self.open then return end
	self.open=on;K.turned(self,on)
	if not on then self.held=nil;K.sound("close") else K.sound("open") end
	for _,s in self.streets or {} do s.Visible=on end -- (it goes, and the street under it has his thumb at once)
	if on then
		self.openedAt=os.clock()
		self.root.Visible=true
		self:build()
		self:select(self.selected,self.opened.x>.5)
		if not self.conn then self.conn=RunService.RenderStepped:Connect(function(dt) local ok,err=pcall(self.step,self,math.min(dt,.05));if not ok and not self.told then self.told=true;warn("[PageMenu] ",err) end end) end
		self.moving=true
		pcall(function() if UIS:GetLastInputType().Name:sub(1,7)=="Gamepad" then GuiService.SelectedObject=if self.selected=="way" then self.strip else self.cells[self.selected].b end end)
	else
		pcall(function() if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.root) then GuiService.SelectedObject=nil end end)
	end
	if self.scene then pcall(self.scene.show,self.scene,on,self.selected) end
end
function Menu:shown() return self.open end
-- Whether the lens is the menu's (Client/HubClient leaves it alone then).
function Menu:holds() return self.scene~=nil and self.scene.holding==true end
return Menu
