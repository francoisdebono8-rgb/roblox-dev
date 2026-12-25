-- (DESIGN 25/12, audit UI, screen 06; the second pass, François: « il ne suit pas le cahier
-- des charges ») The village menu, the reference of the screens after the audit (Client/PageKit).
-- The street stays: a shade of ink from the left edge, 30 % of a wide screen, that fades into
-- it, no box. Three things in it, no more:
--   who he is       his face, his rank, his Ryō, on one line
--   who waits       the next one to fight, his own body leaning out over the street, his
--                   name large, where he stands, and the way to him
--   where to go     a line each (the way there; Duels, Techniques, Dressing room, Map); the end of the blue
--                   ninja's red belt lies under the chosen one and slides from line to line;
--                   only the chosen line says more
-- The rest is one press away: the tournament, the eight and the boards are pages of Duels;
-- the shop and the settings at the foot.
-- Gestures, the same in every screen after it: arrows / stick move the belt, Enter / A / a
-- click opens, N / B closes (Client/HubClient). Opened again: the same line, the same view.
-- Driven by Client/InkHud (Ink:setOpen, Ink:fill) when PageKit.enabled(). Presentation only.
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local Text=require(Shared.Text)
local K=require(script.Parent.PageKit)
local C=K.C

local Menu={}
Menu.__index=Menu
Menu.ROWS={
	{key="way",draw="arrow",title="Show me the way"},
	{key="duels",icon="nd_icon_duels",title="Duels"},
	{key="tree",icon="nd_icon_missions",title="Techniques"},
	{key="dressing",draw="tunic",title="Dressing room"},
	{key="map",icon="nd_icon_carte",title="Map"},
}
Menu.EDGE=40 -- the column's margin from the screen
-- (pure) The sheet's width for a screen (reference pixels, before the scale):
-- 30 % of a wide screen, 46 % of a phone held flat, never under 400.
function Menu.width(view:Vector2,scale:number):number
	local share=if K.isPhone(view) then .46 else .30
	return math.max(400,math.floor(view.X*share/math.max(scale,.01)+.5))
end
-- (pure) The next line from `key`, `step` lines away, wrapping.
function Menu.step(key:string?,step:number):string
	local i=1
	for n,r in Menu.ROWS do if r.key==key then i=n end end
	return Menu.ROWS[(i-1+step)%#Menu.ROWS+1].key
end
-- (pure) « BEAT ONIGIRI KEN » -> « Beat Onigiri Ken »: the thick round letters read better so.
local SMALL={the=true,["and"]=true,of=true,to=true,a=true,["in"]=true,at=true,your=true,on=true,with=true,wants=true,meet=true,you=true,beat=true,["for"]=true,his=true,see=true,ask=true,go=true}
function Menu.words(t:string?):string
	local first=true
	return (string.gsub(string.lower(t or ""),"[^%s]+",function(w)
		local keep=SMALL[w] and not first
		first=false
		return if keep then w else Text.upper(string.sub(w,1,1))..string.sub(w,2)
	end))
end

function Menu.new(gui,actions)
	-- (25/12) the workshop's cloth is cut once the arrival's rush is over, before he opens anything
	task.delay(8,function() pcall(function() require(script.Parent.Dressing).warm() end) end)
	local self=setmetatable({actions=actions or {},rows={},selected="way",open=false},Menu)
	local root=K.make("Frame",gui,{Name="PageMenu",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=40})
	self.root=root
	-- wider than its shade: the rival leans out of it
	local sheet=K.sheet(root,"left",{Name="Sheet",Size=UDim2.new(0,640,1,0),ZIndex=40})
	self.sheet=sheet
	local g=sheet.group
	self.scale=K.scaled(g)
	local shade=K.make("Frame",g,{Name="Shade",BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.new(0,432,1,0),ZIndex=40})
	K.make("UIGradient",shade,{Color=ColorSequence.new(C.ink3,C.ink),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.06),NumberSequenceKeypoint.new(.5,.1),NumberSequenceKeypoint.new(.76,.3),NumberSequenceKeypoint.new(1,1)})})
	self.shade=shade
	-- (a phone: the same ink out to the glass's edge, under the notch)
	local edge=K.make("Frame",K.glassOf(gui),{Name="PageMenu",BackgroundColor3=C.ink3,BackgroundTransparency=.06,BorderSizePixel=0,Size=UDim2.new(0,0,1,0),Visible=false})
	self.edge=edge
	self.belt=K.marker(g,{ZIndex=42},"y")
	-- who he is
	local me=K.make("Frame",g,{Name="Me",BackgroundTransparency=1,Position=UDim2.fromOffset(Menu.EDGE,36),Size=UDim2.fromOffset(340,48),ZIndex=43})
	self.me=me
	local face=K.make("ImageLabel",me,{BackgroundColor3=C.ink2,Size=UDim2.fromOffset(48,48),Image="",ZIndex=43})
	K.corner(face,24)
	task.spawn(function()
		local p=Players.LocalPlayer
		local ok,img=pcall(function() return Players:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then face.Image=img end
	end)
	K.text(me,(Players.LocalPlayer and Players.LocalPlayer.DisplayName) or "","strong",C.rice,{Position=UDim2.fromOffset(60,1),Size=UDim2.fromOffset(190,25),TextSize=19,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=43})
	local rank=K.make("TextButton",me,{Name="Rank",AutoButtonColor=false,Text="",BackgroundTransparency=1,Position=UDim2.fromOffset(60,24),Size=UDim2.fromOffset(150,24),ZIndex=43})
	self.rankIcon=K.make("ImageLabel",rank,{BackgroundTransparency=1,Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(0,2),Image="",ZIndex=43})
	self.rankWord=K.text(rank,"","small",C.riceDim,{Position=UDim2.fromOffset(26,0),Size=UDim2.new(1,-26,1,0),ZIndex=43})
	rank.Activated:Connect(function() if self.actions.ranks then self.actions.ranks() end end)
	self.ryo=K.text(me,"","strong",C.gain,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,1),Size=UDim2.fromOffset(110,25),TextSize=19,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=43})
	-- who waits
	local next=K.make("Frame",g,{Name="Next",BackgroundTransparency=1,Position=UDim2.fromOffset(Menu.EDGE,128),Size=UDim2.fromOffset(560,250),ZIndex=43})
	self.next=next
	self.stage=K.make("Frame",next,{Name="Rival",BackgroundTransparency=1,Position=UDim2.fromOffset(250,-46),Size=UDim2.fromOffset(280,300),ZIndex=41})
	self.kicker=K.text(next,"Next","strong",C.gain,{Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(260,22),TextSize=17,ZIndex=44})
	self.nextHead=K.text(next,"","title",C.rice,{Position=UDim2.fromOffset(0,24),Size=UDim2.fromOffset(272,92),TextSize=40,LineHeight=.94,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=44})
	self.headCap=K.make("UITextSizeConstraint",self.nextHead,{MaxTextSize=40,MinTextSize=20});self.nextHead.TextScaled=true
	self.nextSub=K.text(next,"","body",C.riceDim,{Position=UDim2.fromOffset(0,122),Size=UDim2.fromOffset(264,46),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=44})
	-- (François: « on a encore les cadres ia ») no button: the way there is a line like the
	-- others, right under who waits, and the belt lies under it first
	self.actions.way=self.actions.way or self.actions.map
	-- where to go
	local list=K.make("Frame",g,{Name="Rows",BackgroundTransparency=1,Position=UDim2.fromOffset(Menu.EDGE,416),Size=UDim2.fromOffset(330,10),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=43})
	self.list=list
	K.make("UIListLayout",list,{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
	for i,r in Menu.ROWS do self.rows[r.key]=self:row(r,i,if r.key=="way" then next else list) end
	self.go=self.rows.way.button;self.go.Position=UDim2.fromOffset(0,176)
	-- the foot
	local foot=K.make("Frame",g,{Name="Foot",BackgroundTransparency=1,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,Menu.EDGE,1,-28),Size=UDim2.fromOffset(340,44),ZIndex=43})
	self.foot=foot
	local function quiet(words,icon,x,w,act)
		local b=K.make("TextButton",foot,{AutoButtonColor=false,BackgroundTransparency=1,Text="",Position=UDim2.fromOffset(x,0),Size=UDim2.fromOffset(w,44),Selectable=true,ZIndex=43})
		local id=okA and UIAssets.id and UIAssets.id(icon)
		if id then K.make("ImageLabel",b,{BackgroundTransparency=1,Position=UDim2.fromOffset(0,10),Size=UDim2.fromOffset(24,24),Image=id,ImageColor3=C.riceDim,ZIndex=43}) end
		local t=K.text(b,words,"strong",C.riceDim,{Position=UDim2.fromOffset(if id then 32 else 0,0),Size=UDim2.new(1,-32,1,0),TextSize=18,ZIndex=43})
		b.MouseEnter:Connect(function() K.tween(t,K.T.press,{TextColor3=C.rice}) end);b.MouseLeave:Connect(function() K.tween(t,K.T.press,{TextColor3=C.riceDim}) end)
		K.press(b);b.Activated:Connect(function() if self.actions[act] then self.actions[act]() end end)
		return b
	end
	quiet("Shop","nd_icon_boutique",0,96,"shop")
	quiet("Settings","nd_icon_reglages",112,130,"settings")
	self.hint=K.text(foot,"","small",C.riceDim,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(90,44),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=43})
	self:layout()
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:layout() end) end)
	UIS.InputBegan:Connect(function(input,processed)
		if not self.open or processed then return end
		local kc=input.KeyCode
		if kc==Enum.KeyCode.Down then self:select(Menu.step(self.selected,1),true)
		elseif kc==Enum.KeyCode.Up then self:select(Menu.step(self.selected,-1),true)
		elseif kc==Enum.KeyCode.Return or kc==Enum.KeyCode.KeypadEnter then self:activate(self.selected) end
	end)
	-- his rival breathes in his own stance while the menu is open
	pcall(function()
		game:GetService("RunService").RenderStepped:Connect(function()
			if self.open and self.portrait and self.portrait.clip then
				local M=self.Move
				M.pose(self.portrait.f,self.portrait.clip,(os.clock()-self.portrait.at)%math.max(M.Authored.length(self.portrait.clip),.1))
			end
		end)
	end)
	return self
end

-- A pictogram drawn by its line (Path2D), at the weight of the others: points in a 32 square.
Menu.LINES={arrow={{{4,16},{27,16}},{{18,7},{27,16},{18,25}}},tunic={
	{closed=true,{11,5},{3,10},{6,16},{9,14.5},{9,28},{23,28},{23,14.5},{26,16},{29,10},{21,5}},
	{{11,5},{18.5,15},{9,20.5}},{{21,5},{17,12.5}},
}}
function Menu.draw(parent,lines)
	for _,l in lines do
		pcall(function()
			local p=Instance.new("Path2D")
			p.Color3=C.rice;p.Thickness=2.4;p.Closed=l.closed==true;p.ZIndex=(parent.ZIndex or 1)+1
			p.Parent=parent
			local pts={}
			for _,q in ipairs(l) do table.insert(pts,Path2DControlPoint.new(UDim2.fromScale(q[1]/32,q[2]/32))) end
			p:SetControlPoints(pts)
		end)
	end
end
function Menu:row(r,order,parent)
	local b=K.make("TextButton",parent,{Name=r.key,AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=true,Size=UDim2.new(1,0,0,60),LayoutOrder=order,ZIndex=43})
	local id=nil
	if okA and r.icon then id=UIAssets.id(r.icon) end
	local ic=K.make("ImageLabel",b,{BackgroundTransparency=1,Position=UDim2.fromOffset(0,14),Size=UDim2.fromOffset(32,32),Image=id or "",ScaleType=Enum.ScaleType.Fit,ImageColor3=if r.icon then C.rice else Color3.new(1,1,1),ZIndex=44})
	if r.draw then Menu.draw(ic,Menu.LINES[r.draw]) end
	local title=K.text(b,r.title,"title",C.rice,{Position=UDim2.fromOffset(48,0),Size=UDim2.new(1,-48,1,0),TextSize=26,ZIndex=44})
	local sub=K.text(b,"","small",C.rice,{Position=UDim2.fromOffset(48,34),Size=UDim2.new(1,-52,0,20),TextTransparency=1,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=44})
	K.press(b)
	b.Activated:Connect(function() self:select(r.key);self:activate(r.key) end)
	b.MouseEnter:Connect(function() self:select(r.key) end)
	b.SelectionGained:Connect(function() self:select(r.key) end)
	return {button=b,title=title,sub=sub,icon=ic}
end
function Menu:activate(key) local a=self.actions[key];if a then a() end end
function Menu:select(key,fromKeys)
	if not self.rows[key] then return end
	self.selected=key
	for k,r in self.rows do
		local on=k==key
		local says=on and r.sub.Text~="" and not self.phone
		K.tween(r.sub,K.T.select,{TextTransparency=if says then 0 else 1})
		K.tween(r.title,K.T.select,{Position=UDim2.fromOffset(48,if says then -9 else 0)})
	end
	self.belt:to(self.rows[key].button,self.scale.Scale)
	if fromKeys then pcall(function() if GuiService.SelectedObject then GuiService.SelectedObject=self.rows[key].button end end) end
end
function Menu:layout()
	local cam=workspace.CurrentCamera
	local view=cam and cam.ViewportSize or K.REF
	local k=K.scaleFor(view)
	self.scale.Scale=k
	local phone=K.isPhone(view)
	self.phone=phone
	local w=Menu.width(view,k)
	local h=view.Y/k
	self.sheet.group.Size=UDim2.new(0,w+210,0,h)
	self.shade.Size=UDim2.new(0,w+72,1,0)
	pcall(function() self.edge.Size=UDim2.new(0,math.max(0,self.root.AbsolutePosition.X-self.edge.Parent.AbsolutePosition.X),1,0) end)
	if phone then
		-- the same three things, on the height of a phone held flat
		self.me.Visible=false
		self.next.Position=UDim2.fromOffset(Menu.EDGE,18);self.nextSub.Visible=false
		self.nextHead.Size=UDim2.fromOffset(360,56);self.headCap.MinTextSize=14;self.go.Position=UDim2.fromOffset(0,82)
		self.stage.Position=UDim2.fromOffset(240,-20);self.stage.Size=UDim2.fromOffset(200,220)
		self.list.Position=UDim2.fromOffset(Menu.EDGE,150)
	else
		-- a short window: the lines come nearer to who waits
		local top=math.clamp(h-28-44-24-4*64,376,416)
		self.list.Position=UDim2.fromOffset(Menu.EDGE,top);self.go.Position=UDim2.fromOffset(0,176)
	end
	for key,r in self.rows do r.button.Size=if key=="way" then UDim2.fromOffset(330,if phone then 46 else 60) else UDim2.new(1,0,0,if phone then 46 else 60);r.icon.Position=UDim2.fromOffset(0,if phone then 8 else 14) end
	self.hint.Visible=not phone
	if self.open then task.defer(function() self:select(self.selected) end) end
end
-- Who waits, his own body from the street (Client/RivalTags), from the chest up.
function Menu:drawRival(id,body)
	if self.rivalId==id and (self.portrait or not body) then return end
	if self.portrait then self.portrait.f.vp:Destroy();self.portrait=nil end
	self.rivalId=id
	if not body then return end
	local ok,M=pcall(function() return require(script.Parent.MovePreview) end)
	if not ok or not M.Authored then return end
	local f=M.frameOf(self.stage,body)
	if not f then self.rivalId=nil;return end
	f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=41
	-- turned towards the words, close: his head and shoulders
	local at=(f.root and f.root.Position or Vector3.zero)+Vector3.new(0,1.15,0)
	f.cam.FieldOfView=26
	f.cam.CFrame=CFrame.lookAt(at+Vector3.new(-.62,.10,-1).Unit*11,at)
	f.centre=nil
	local clip=nil
	for _,c in {"Rogue.Idle","Rogue.Taunt","Novice.Idle"} do if not clip and M.Authored.has(c) then clip=c end end
	self.Move=M
	self.portrait={f=f,clip=clip,at=os.clock()}
	local fade=K.make("UIGradient",f.vp,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.78,0),NumberSequenceKeypoint.new(1,1)})})
	fade.Name="Foot"
end
-- The words (Client/InkHud's `d`).
function Menu:fill(d)
	d=d or {}
	self.nextHead.Text=if (d.head or "")~="" then Menu.words(d.head) else "Walk the village"
	self.nextSub.Text=(string.gsub(Menu.words(d.sub),"%s*[•▪]%s*","\n"))
	self.kicker.Text=if d.rival then "Waits for you" else "Next"
	pcall(self.drawRival,self,d.rival,d.rivalBody)
	self.ryo.Text=string.format("%d Ryō",tonumber(d.ryo) or 0)
	local rows=self.rows
	rows.duels.sub.Text=d.duelsLine and string.find(d.duelsLine,"^As ") and (string.gsub(d.duelsLine,"%u%u[%u ]+",Menu.words)) or d.duelsLine and (string.sub(d.duelsLine,1,1)..(if Text.upper(d.duelsLine)==d.duelsLine then string.lower(string.sub(d.duelsLine,2)) else string.sub(d.duelsLine,2))) or ""
	rows.tree.sub.Text=d.treeLine or ""
	rows.dressing.sub.Text="Try on what you own"
	rows.map.sub.Text=d.place or ""
	if d.rank then
		self.rankWord.Text=Menu.words(d.rank.name)
		self.rankIcon.Image=okA and UIAssets.id and UIAssets.id("rank_"..string.lower(d.rank.id or "")) or ""
	end
	if d.menuKey then self.hint.Text=d.menuKey.."  close" end
	if self.open then self:select(self.selected) end
end
function Menu:show(on)
	on=on==true
	if on==self.open then return end
	self.open=on
	self.sheet:show(on)
	self.edge.Visible=on
	if on then
		self:layout()
		task.defer(function() self.belt.frame.Visible=false;self:select(self.selected) end)
		-- the court he may go to next is built while he reads
		task.spawn(function() pcall(function() require(script.Parent.UiSets).prepare({"UiTerrasse","UiPortant","UiComptoir","UiParavent","UiParaventTel","UiPatch","UiTete","UiCintre","UiBobine","UiEcheveau","UiEtoffe","UiPatrons","UiKnotTied","UiSign","UiKnotPoint","UiSalle","UiPost","UiLamp","UiRoll","UiRollShut","UiTie","UiScroll","UiMakimono","UiShuriken"}) end) end)
		pcall(function()
			if UIS:GetLastInputType().Name:sub(1,7)=="Gamepad" then GuiService.SelectedObject=self.rows[self.selected].button end
		end)
	else
		pcall(function() if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.root) then GuiService.SelectedObject=nil end end)
	end
end
function Menu:shown() return self.open end
return Menu
