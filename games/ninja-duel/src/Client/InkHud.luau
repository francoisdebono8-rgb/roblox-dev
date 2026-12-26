-- (DESIGN 18/12, version 2 of « Konoha en marche », validated by François:
-- « je veux qu'on mette ça en place ») The walk's ink HUD. The structure of
-- the validated proposition (nothing on the image but the goal, the round
-- map and the scroll; the menu behind N) in Ninja Duel's own identity:
--   * the Duel's Seal (two blades turning round a chakra spark),
--   * titles cut by a blade (the upper half slides 3 px, the cut lights up),
--   * ink instead of boxes: a brush stroke under the goal, a band of wash
--     for a new goal, a frayed column of ink for the menu, an ink ring round
--     the map,
--   * drawn icons with one touch of chakra each,
--   * the eight prodigies' faces on ink, in three states,
--   * the player's chakra nature colouring all of it.
-- Canvas: « Ninja Duel — les écrans actuels, à annoter », page « 1 · Version 2 ».
-- Images: assets/ui/v2 (white on transparent, tinted here), ids in
-- Shared/UIAssets under their file names; until one is imported its piece
-- draws a plain fallback. Placed by Client/HubLayout (`ink`); driven by
-- Client/HubClient.
local TweenService=game:GetService("TweenService")
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local Text=require(Shared.Text)

local Ink={}
Ink.__index=Ink

-- the pure parts (colours, states, geometry): Client/InkLogic
for k,v in require(script.Parent.InkLogic) do Ink[k]=v end

-- ------------------------------------------------------------------ build
local function id(name) return okA and UIAssets.id and UIAssets.id(name) or nil end
local function create(class,parent,props)
	local x=Instance.new(class)
	for k,v in props do x[k]=v end
	x.Parent=parent
	return x
end
local TITLE=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold)
local BODY=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold)
local STRONG=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.ExtraBold)
Ink.TITLE_FONT=TITLE
local function label(parent,text,size,color,font,props)
	local t=create("TextLabel",parent,{BackgroundTransparency=1,Text=text,TextSize=size,TextColor3=color,FontFace=font or BODY,
		TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,Size=UDim2.fromOffset(10,size+6),AutomaticSize=Enum.AutomaticSize.X})
	for k,v in props or {} do t[k]=v end
	return t
end
local QUICK=TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function tween(gui,info,props)
	local ok,t=pcall(TweenService.Create,TweenService,gui,info,props)
	if ok and t then t:Play() end
	return t
end
-- An image tinted `color`; `fallback` (a function) draws something plain
-- in its place while the image is not imported.
local function tinted(parent,name,color,props,fallback)
	local asset=id(name)
	if not asset then
		if fallback then return fallback(parent,props) end
		return create("Frame",parent,{BackgroundTransparency=1,Size=props.Size,Position=props.Position})
	end
	local img=create("ImageLabel",parent,{BackgroundTransparency=1,Image=asset,ImageColor3=color,ScaleType=Enum.ScaleType.Stretch})
	for k,v in props do img[k]=v end
	return img
end
-- (23/12) the same pieces for what the HUD holds beside its own (Client/GainFX)
Ink.create=create;Ink.label=label;Ink.tinted=tinted
Ink.BODY_FONT=BODY;Ink.STRONG_FONT=STRONG
-- A dark wash behind text, the brush stroke's stand-in: a pill fading right.
local function washFallback(alpha)
	return function(parent,props)
		local f=create("Frame",parent,{BackgroundColor3=Ink.INK,BackgroundTransparency=alpha,BorderSizePixel=0})
		for k,v in props do if k~="ImageTransparency" then f[k]=v end end
		create("UICorner",f,{CornerRadius=UDim.new(.5,0)})
		create("UIGradient",f,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.75,0),NumberSequenceKeypoint.new(1,1)})})
		return f
	end
end
-- The Duel's Seal: the blades in `color`, the spark in `spark`.
function Ink.emblem(parent,size,color,spark,props)
	local holder=create("Frame",parent,{BackgroundTransparency=1,Size=UDim2.fromOffset(size,size)})
	for k,v in props or {} do holder[k]=v end
	local full={Size=UDim2.fromScale(1,1)}
	local blades=tinted(holder,"nd_emblem_blades",color,full,function(p)
		-- (not imported yet) two arcs: a ring with a gap
		local f=create("Frame",p,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
		create("UIStroke",create("Frame",f,{BackgroundTransparency=1,Size=UDim2.fromScale(.78,.78),Position=UDim2.fromScale(.11,.11)}),{Color=color,Thickness=math.max(2,size*.08)})
		return f
	end)
	local sp=tinted(holder,"nd_emblem_spark",spark,full,function(p)
		local d=create("Frame",p,{BackgroundColor3=spark,BorderSizePixel=0,Size=UDim2.fromScale(.16,.16),Position=UDim2.fromScale(.42,.42),Rotation=45})
		return d
	end)
	sp.ZIndex=(blades.ZIndex or 1)+1
	return holder,sp,blades
end
-- A drawn icon: its line in `line`, its one touch in `chakra`.
function Ink.icon(parent,name,size,line,chakra)
	local holder=create("Frame",parent,{BackgroundTransparency=1,Size=UDim2.fromOffset(size,size)})
	local full={Size=UDim2.fromScale(1,1)}
	-- (the goal's diamond is all chakra: no line of its own)
	local l=if name=="objectif" then nil else tinted(holder,"nd_icon_"..name,line,full,function(p)
		local f=create("Frame",p,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
		local c=create("Frame",f,{BackgroundTransparency=1,Size=UDim2.fromScale(.7,.7),Position=UDim2.fromScale(.15,.15)})
		create("UICorner",c,{CornerRadius=UDim.new(.5,0)});create("UIStroke",c,{Color=line,Thickness=2})
		return f
	end)
	local k=tinted(holder,"nd_icon_"..name.."_ck",chakra,full,function(p)
		local d=create("Frame",p,{BackgroundColor3=chakra,BorderSizePixel=0,Size=UDim2.fromScale(.22,.22),Position=UDim2.fromScale(.39,.39)})
		create("UICorner",d,{CornerRadius=UDim.new(.5,0)})
		return d
	end)
	return holder,k,l
end
-- A title cut by a blade: two halves in turned clipping windows, the upper
-- slid left, the lower right, a thin line of chakra in the cut.
function Ink.cutTitle(parent,text,size,color,chakra)
	local holder=create("Frame",parent,{BackgroundTransparency=1,Size=UDim2.fromOffset(10,10)})
	local self={holder=holder,size=size,color=color,chakra=chakra,parts={}}
	-- `rich`: the same words with their colours (rich text), when one is another
	function self.set(t,rich)
		for _,p in self.parts do p:Destroy() end
		self.parts={}
		local w=math.max(10,game:GetService("TextService"):GetTextSize(t,size,Enum.Font.Oswald,Vector2.new(4000,size*2)).X*1.04+10)
		local h=size*1.2
		holder.Size=UDim2.fromOffset(w,h)
		local cs=Vector2.new(w,h)
		local cutY=h*Ink.CUT.at
		local ws=Vector2.new(w*1.3,h)
		for i,half in {"top","bottom"} do
			-- the window: its bottom (top half) or its top (bottom half) on the cut
			local wc=Vector2.new(w/2,if half=="top" then cutY-ws.Y/2 else cutY+ws.Y/2)
			local win=create("CanvasGroup",holder,{BackgroundTransparency=1,Size=UDim2.fromOffset(ws.X,ws.Y),
				Position=UDim2.fromOffset(wc.X-ws.X/2,wc.Y-ws.Y/2),Rotation=Ink.CUT.angle,GroupTransparency=0})
			local slide=Ink.CUT.slide*(if half=="top" then -1 else 1)
			local at=Ink.unturn(Vector2.new(slide,0),cs,wc,ws,Ink.CUT.angle)
			local lbl=create("TextLabel",win,{BackgroundTransparency=1,Text=rich or t,RichText=rich~=nil,TextSize=size,FontFace=TITLE,TextColor3=color,
				Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(at.X,at.Y),Rotation=-Ink.CUT.angle,TextXAlignment=Enum.TextXAlignment.Center})
			create("UIStroke",lbl,{Color=Ink.INK,Thickness=1.5,Transparency=.55,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
			table.insert(self.parts,win)
			self[half]=win;self[half.."Label"]=lbl
		end
		local line=create("Frame",holder,{BackgroundColor3=chakra,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),
			Size=UDim2.fromOffset(w*1.08,2),Position=UDim2.fromOffset(w/2,cutY),Rotation=Ink.CUT.angle,ZIndex=3})
		create("UIGradient",line,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.12,0),NumberSequenceKeypoint.new(.88,0),NumberSequenceKeypoint.new(1,1)})})
		table.insert(self.parts,line)
		self.line=line
		return w,h
	end
	function self.paint(ck) self.chakra=ck;if self.line then self.line.BackgroundColor3=ck end end
	-- (23/12, the playtest F131, F141, F179: « un trait vert en travers des
	-- lettres ») the blade shines as it cuts, then it is gone: only the cut
	-- stays, and the words are read
	function self.strike(after)
		local line=self.line
		if not line then return end
		line.BackgroundTransparency=0
		tween(line,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,after or .25),{BackgroundTransparency=1})
	end
	function self.fade(alpha)
		if self.top then self.top.GroupTransparency=alpha;self.bottom.GroupTransparency=alpha;self.line.BackgroundTransparency=alpha end
	end
	self.set(text)
	return self
end
-- A prodigy's face on ink, in its state: target (ringed with chakra),
-- beaten (his seal on it), unmet (dark ink).
function Ink.face(parent,kit,size,state,chakra)
	local holder=create("Frame",parent,{BackgroundTransparency=1,Size=UDim2.fromOffset(size,size)})
	local disc=create("Frame",holder,{BackgroundColor3=Color3.fromRGB(29,24,22),BorderSizePixel=0,Size=UDim2.fromScale(1,1)})
	create("UICorner",disc,{CornerRadius=UDim.new(.5,0)})
	local asset=id(Ink.FACES[kit] or "")
	local img=create("ImageLabel",disc,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=asset or "",ScaleType=Enum.ScaleType.Crop})
	create("UICorner",img,{CornerRadius=UDim.new(.5,0)})
	local ring
	if state=="target" then
		ring=tinted(holder,"nd_ink_ring_small",chakra,{Size=UDim2.fromScale(1.26,1.26),Position=UDim2.fromScale(-.13,-.13)},function(p,props)
			local r=create("Frame",p,{BackgroundTransparency=1,Size=props.Size,Position=props.Position})
			create("UICorner",r,{CornerRadius=UDim.new(.5,0)});create("UIStroke",r,{Color=chakra,Thickness=2})
			return r
		end)
	elseif state=="beaten" then
		Ink.emblem(holder,size*.5,Ink.SEAL,Ink.CREAM,{Position=UDim2.fromScale(.62,.62)})
	elseif state=="open" then -- (Client/DuelBoard) plain: anyone can be fought
	else
		img.ImageColor3=Color3.fromRGB(70,64,60)
	end
	return holder,ring
end

-- ------------------------------------------------------------------ the HUD
function Ink.new(gui,actions)
	local self=setmetatable({gui=gui,actions=actions or {},chakra=Ink.chakraOf(nil),open=false,collapsed=false,chakraParts={}},Ink)
	local root=create("Frame",gui,{Name="InkHud",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=20})
	self.root=root
	local function paintable(gui2,prop) table.insert(self.chakraParts,{gui2,prop}) end
	-- the goal on a brush stroke, top left
	local pill=create("Frame",root,{Name="Goal",BackgroundTransparency=1,Size=UDim2.fromOffset(470,78),Visible=false})
	self.pill=pill;self.pillScale=create("UIScale",pill,{})
	self.pillWash=tinted(pill,"nd_ink_smear",Ink.INK,{Size=UDim2.fromScale(1,1),ImageTransparency=.36},washFallback(.42))
	local pillRow=create("Frame",pill,{BackgroundTransparency=1,Position=UDim2.fromOffset(24,0),Size=UDim2.new(1,-24,1,0)})
	create("UIListLayout",pillRow,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
	local diamond,dk=Ink.icon(pillRow,"objectif",24,self.chakra,self.chakra);diamond.LayoutOrder=1;paintable(dk,"ImageColor3")
	local words=create("Frame",pillRow,{BackgroundTransparency=1,Size=UDim2.fromOffset(10,46),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=2})
	create("UIListLayout",words,{FillDirection=Enum.FillDirection.Vertical,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,3)})
	self.pillHead=label(words,"",19,Ink.CREAM,STRONG)
	-- (23/12, drawn at a phone's size: 8 px high, and it is the place to go)
	self.pillSub=label(words,"",16,Ink.CREAM,BODY,{TextTransparency=.2})
	self.pillFold=create("TextButton",pillRow,{BackgroundTransparency=1,Text="‹",TextSize=26,TextColor3=Ink.CREAM,FontFace=STRONG,Size=UDim2.fromOffset(64,66),LayoutOrder=3,AutoButtonColor=false})
	self.pillFold.Activated:Connect(function() self:fold(not self.collapsed) end)
	self.words=words
	-- the place's name, a moment when he enters a district
	local title=create("Frame",root,{Name="Place",BackgroundTransparency=1,Size=UDim2.fromOffset(720,110),Visible=false})
	self.title=title;self.titleScale=create("UIScale",title,{})
	-- (23/12, the playtest F9, F43, F145: cream letters on a cream front, on the
	-- sky) the goal's own band of ink, small, under the name
	self.titleWash=tinted(title,"nd_ink_band",Ink.INK,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,58),Size=UDim2.fromOffset(620,150),ImageTransparency=.34,ZIndex=0},washFallback(.4))
	self.titleKonoha=label(title,"KONOHA",15,Ink.CREAM,BODY,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,-2),TextXAlignment=Enum.TextXAlignment.Center})
	create("UIStroke",self.titleKonoha,{Color=Ink.INK,Transparency=.5,Thickness=1.5})
	self.titleCut=Ink.cutTitle(title,"",54,Ink.CREAM,self.chakra)
	self.titleCut.holder.AnchorPoint=Vector2.new(.5,0);self.titleCut.holder.Position=UDim2.new(.5,0,0,22)
	self.titleUnder=tinted(title,"nd_ink_underline",Ink.CREAM,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,94),Size=UDim2.fromOffset(230,14),ImageTransparency=.3})
	-- the round map's ring (Client/MiniMap draws the map; Ink:placeMap rings it)
	self.ring=create("Frame",root,{Name="MapRing",BackgroundTransparency=1,Size=UDim2.fromOffset(176,176),Visible=false,ZIndex=24})
	tinted(self.ring,"nd_ink_ring",Ink.CREAM,{Size=UDim2.fromScale(1.04,1.04),Position=UDim2.fromScale(-.02,-.02),ImageTransparency=.55,ZIndex=24})
	tinted(self.ring,"nd_ink_ring",Ink.INK,{Size=UDim2.fromScale(1,1),ImageTransparency=.08,ZIndex=25},function(p)
		local r=create("Frame",p,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=25})
		create("UICorner",r,{CornerRadius=UDim.new(.5,0)});create("UIStroke",r,{Color=Ink.INK,Thickness=4})
		return r
	end)
	self.north=label(self.ring,"N",13,Ink.CREAM,STRONG,{Position=UDim2.fromScale(.7,-.02),ZIndex=26})
	create("UIStroke",self.north,{Color=Ink.INK,Thickness=1.5,Transparency=.3})
	self.mapName=label(self.ring,"",14,Ink.CREAM,BODY,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,1,6),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=26})
	create("UIStroke",self.mapName,{Color=Ink.INK,Thickness=1.5,Transparency=.35})
	-- the scroll: the menu
	local menu=create("TextButton",root,{Name="MenuScroll",BackgroundColor3=Ink.INK,BackgroundTransparency=.5,Text="",AutoButtonColor=false,Size=UDim2.fromOffset(52,52),Visible=false,ZIndex=24})
	create("UICorner",menu,{CornerRadius=UDim.new(.5,0)})
	self.menuButton=menu;self.menuScale=create("UIScale",menu,{})
	local mi,mk,ml=Ink.icon(menu,"menu",34,Ink.CREAM,self.chakra)
	mi.AnchorPoint=Vector2.new(.5,.5);mi.Position=UDim2.fromScale(.5,.5);mi.ZIndex=25
	self.menuLine=ml;paintable(mk,"ImageColor3")
	self.menuKey=label(menu,"N",12,Ink.INK,STRONG,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(1,6,.5,0),BackgroundTransparency=.08,BackgroundColor3=Ink.CREAM,AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromOffset(20,20),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=25})
	create("UICorner",self.menuKey,{CornerRadius=UDim.new(0,6)})
	menu.Activated:Connect(function() if self.actions.toggle then self.actions.toggle() end end)
	self:buildBand()
	self:buildPanel()
	-- (DESIGN 26/12, V6) the village's HUD after the audit, behind its switch: it takes the place of the
	-- goal, the ring, the scroll, the place's name; the band stays for what he gains (Client/GainFX)
	pcall(function()
		if not require(script.Parent.PageKit).enabled() then return end
		self.hud4=require(script.Parent.VillageHud).new(root,self.actions)
		task.delay(3,function() pcall(self.make4,self) end)
	end)
	return self
end

-- The new goal: a band of ink across the top, a word over it (`chapter`: a gain's,
-- Client/GainFX), the cut title.
function Ink:buildBand()
	local band=create("Frame",self.root,{Name="NewGoal",BackgroundTransparency=1,Size=UDim2.fromOffset(1460,330),Visible=false,ZIndex=22})
	self.band=band;self.bandScale=create("UIScale",band,{})
	local clip=create("Frame",band,{BackgroundTransparency=1,ClipsDescendants=true,Size=UDim2.fromScale(1,1),ZIndex=22})
	self.bandClip=clip
	self.bandWash=tinted(clip,"nd_ink_band",Ink.INK,{Size=UDim2.fromOffset(1460,330),ImageTransparency=.3,ZIndex=22},function(p)
		local f=create("Frame",p,{BackgroundColor3=Ink.INK,BackgroundTransparency=.45,BorderSizePixel=0,Size=UDim2.fromOffset(1460,260),Position=UDim2.fromOffset(0,35),ZIndex=22})
		create("UIGradient",f,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.2,0),NumberSequenceKeypoint.new(.8,0),NumberSequenceKeypoint.new(1,1)})})
		return f
	end)
	local col=create("Frame",band,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,52),ZIndex=23})
	create("UIListLayout",col,{FillDirection=Enum.FillDirection.Vertical,HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
	local chap=create("Frame",col,{BackgroundTransparency=1,Size=UDim2.fromOffset(10,30),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=1})
	create("UIListLayout",chap,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,12)})
	local _,spark=Ink.emblem(chap,30,Ink.CREAM,self.chakra)
	table.insert(self.chakraParts,{spark,"ImageColor3"})
	self.bandChapter=label(chap,"",14,Ink.CREAM,BODY,{TextTransparency=.15})
	self.bandChapterSpacing=true
	local holder=create("Frame",col,{BackgroundTransparency=1,Size=UDim2.fromOffset(10,110),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=2})
	self.bandTitle=Ink.cutTitle(holder,"",92,Ink.CREAM,self.chakra)
	self.bandSub=label(col,"",21,Ink.CREAM,BODY,{TextTransparency=.1,LayoutOrder=3})
	-- (23/12) a level, a rank (Client/GainFX): the title springs, light behind it
	self.bandPop=create("UIScale",self.bandTitle.holder,{Scale=1})
	local rays=create("Frame",band,{Name="Rays",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,146),Size=UDim2.fromOffset(2,2),Visible=false,ZIndex=22})
	self.rays=rays;self.rayList={}
	for i=1,Ink.RAYS do
		local long=i%2==1
		local a=(i-1)/Ink.RAYS*math.pi*2
		local length=if long then 430 else 300
		-- (a GUI object turns round its own middle: each ray's is half its length away)
		local ray=create("Frame",rays,{BorderSizePixel=0,BackgroundColor3=self.chakra,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.new(.5,math.cos(a)*length/2,.5,math.sin(a)*length/2),Size=UDim2.fromOffset(length,if long then 26 else 12),Rotation=math.deg(a),ZIndex=22})
		create("UIGradient",ray,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(.35,.55),NumberSequenceKeypoint.new(1,1)})})
		table.insert(self.rayList,ray)
	end
end
Ink.RAYS=16
-- The light behind the title: it opens, turns a little, fades.
function Ink:shine()
	local rays=self.rays
	if not rays then return end
	rays.Visible=true;rays.Rotation=-14
	tween(rays,TweenInfo.new(1.9,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Rotation=16})
	for i,ray in self.rayList do
		ray.BackgroundColor3=self.chakra:Lerp(Color3.new(1,1,1),if i%2==1 then .2 else .5)
		ray.BackgroundTransparency=1
		tween(ray,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.3),{BackgroundTransparency=.35})
	end
	task.delay(.62,function() for _,ray in self.rayList do tween(ray,TweenInfo.new(1.3,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{BackgroundTransparency=1}) end end)
	task.delay(2.1,function() rays.Visible=false end)
end
-- The wash behind the band's words: as wide as they need (pure).
Ink.WASH={room=560,min=860,max=1460}
-- The title's scale in the room it has (pure): never under .45.
function Ink.titleFit(width,room) return if room and width>0 then math.clamp(room/width,.45,1) else 1 end
function Ink.washWidth(title,sub) return math.clamp(math.max(title or 0,sub or 0)+Ink.WASH.room,Ink.WASH.min,Ink.WASH.max) end

-- The menu: a frayed column of ink on the left, the game blurred behind it.
local ROWS={
	{key="duels",icon="duels",title="Duels"},
	{key="tree",icon="objectif",title="Skill tree"},
	-- (24/12, DEC-070: no quests; the week's tournament in their place)
	{key="cup",icon="classement",title="Tournament"},
	{key="eight",icon="huit",title="The 8"},
	{key="shop",icon="boutique",title="Shop"},
	{key="map",icon="carte",title="Map"},
}
Ink.ROWS=ROWS
function Ink:buildPanel()
	local panel=create("Frame",self.root,{Name="InkMenu",BackgroundTransparency=1,Size=UDim2.new(0,560,1,0),Visible=false,ZIndex=40,ClipsDescendants=true})
	self.panel=panel
	-- (23/12, seen on a phone: the ink stopped square at the notch, a strip of the
	-- street beside it) The ink is a sheet of its own just under the HUD, from the
	-- glass's own edge; it slides with the column.
	pcall(function()
		local under=self.gui:IsA("ScreenGui") and self.gui.Parent
		if not under then return end
		self.washGui=create("ScreenGui",under,{Name="InkHud",ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false,
			DisplayOrder=self.gui.DisplayOrder-1,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false})
	end)
	self.panelWash=tinted(self.washGui or panel,"nd_ink_edge",Ink.INK,{Size=UDim2.fromScale(1,1),ImageTransparency=.34,ZIndex=40},function(p)
		local f=create("Frame",p,{BackgroundColor3=Ink.INK,BackgroundTransparency=.4,BorderSizePixel=0,Size=UDim2.new(0,560,1,0),ZIndex=40})
		create("UIGradient",f,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.78,0),NumberSequenceKeypoint.new(1,1)})})
		return f
	end)
	-- (a short window, a phone: the column scrolls)
	local scroller=create("ScrollingFrame",panel,{BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.Y,
		Position=UDim2.fromOffset(44,34),Size=UDim2.new(0,470,1,-60),CanvasSize=UDim2.new(),ZIndex=41,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable})
	self.scroller=scroller
	local col=create("Frame",scroller,{BackgroundTransparency=1,Size=UDim2.fromOffset(446,2000),ZIndex=41})
	self.panelCol=col;self.panelScale=create("UIScale",col,{})
	self.colLayout=create("UIListLayout",col,{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
	-- the seal and the name
	local head=create("Frame",col,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,56),LayoutOrder=1,ZIndex=41})
	self.panelHead=head
	create("UIListLayout",head,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,12)})
	local _,hs=Ink.emblem(head,40,Ink.CREAM,self.chakra)
	table.insert(self.chakraParts,{hs,"ImageColor3"})
	label(head,"NINJA DUEL",24,Ink.CREAM,TITLE,{TextStrokeTransparency=1})
	-- him: his face, his Ryō, his chakra
	local me=create("Frame",col,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,74),LayoutOrder=2,ZIndex=41})
	local face=create("ImageLabel",me,{BackgroundColor3=Color3.fromRGB(29,24,22),Size=UDim2.fromOffset(62,62),Position=UDim2.fromOffset(0,4),Image=""})
	create("UICorner",face,{CornerRadius=UDim.new(.5,0)})
	self.meFace=face
	task.spawn(function()
		local p=Players.LocalPlayer
		local ok,img=pcall(function() return Players:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then face.Image=img end
	end)
	local who=create("Frame",me,{BackgroundTransparency=1,Position=UDim2.fromOffset(76,2),Size=UDim2.fromOffset(10,36),AutomaticSize=Enum.AutomaticSize.X,ZIndex=43})
	create("UIListLayout",who,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
	self.meName=label(who,(Players.LocalPlayer and Players.LocalPlayer.DisplayName) or "",21,Ink.CREAM,STRONG,{LayoutOrder=1})
	-- his rank beside his name: it opens the tables (23/12: an icon without a
	-- word stood far right of the duels' row, on the pale ground)
	local ranks=create("TextButton",who,{Name="Rank",BackgroundTransparency=1,Text="",AutoButtonColor=false,Size=UDim2.fromOffset(10,70),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=2,ZIndex=44})
	create("UIListLayout",ranks,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
	self.meRankIcon=create("ImageLabel",ranks,{BackgroundTransparency=1,Size=UDim2.fromOffset(28,28),Image="",LayoutOrder=1,ZIndex=44})
	self.meRank=label(ranks,"",14,Ink.CREAM,STRONG,{LayoutOrder=2,ZIndex=44})
	ranks.Activated:Connect(function() if self.actions.ranks then self.actions.ranks() end end)
	self.ranksButton=ranks
	self.meRyo=label(me,"0 Ryō",15,Ink.GOLD,STRONG,{Position=UDim2.fromOffset(76,40)})
	self.meChakra=label(me,"",14,self.chakra,STRONG,{Position=UDim2.fromOffset(170,40)})
	table.insert(self.chakraParts,{self.meChakra,"TextColor3"})
	tinted(col,"nd_ink_underline",Ink.CREAM,{Size=UDim2.fromOffset(330,10),ImageTransparency=.78,LayoutOrder=3})
	-- the rows: one column; two on a phone (23/12, seen at 844 x 390: half the
	-- menu under the screen's edge), Ink:columns
	local body=create("Frame",col,{Name="Rows",BackgroundTransparency=1,Size=UDim2.fromScale(1,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=10,ZIndex=41})
	self.rowCols={}
	for i=1,2 do
		local c=create("Frame",body,{BackgroundTransparency=1,Size=UDim2.fromScale(1,0),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=41})
		create("UIListLayout",c,{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
		self.rowCols[i]=c
	end
	self.rows={}
	for i,r in ROWS do
		self.rows[r.key]=self:buildRow(self.rowCols[1],r,10+i)
	end
	-- the eight's faces, under the row's title
	local faces=create("Frame",self.rows.eight.words,{BackgroundTransparency=1,Size=UDim2.fromOffset(8*42,42),LayoutOrder=3})
	create("UIListLayout",faces,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),VerticalAlignment=Enum.VerticalAlignment.Center})
	self.faces=faces
	-- settings, after a line, and how to close: the column's end
	local foot=create("Frame",col,{BackgroundTransparency=1,Size=UDim2.fromOffset(330,88),LayoutOrder=90,ZIndex=41})
	self.panelFoot=foot
	tinted(foot,"nd_ink_underline",Ink.CREAM,{Position=UDim2.fromOffset(0,8),Size=UDim2.fromOffset(330,10),ImageTransparency=.78})
	-- (23/12: 26 px tall under a finger) the button is taller than what it shows
	local set=create("TextButton",foot,{BackgroundTransparency=1,Text="",AutoButtonColor=false,Position=UDim2.fromOffset(0,12),Size=UDim2.fromOffset(200,54),ZIndex=42})
	local si=Ink.icon(set,"reglages",24,Color3.fromRGB(190,184,176),self.chakra);si.Position=UDim2.fromOffset(0,16)
	label(set,"Settings",16,Color3.fromRGB(205,199,190),BODY,{Position=UDim2.fromOffset(34,15)})
	set.Activated:Connect(function() if self.actions.settings then self.actions.settings() end end)
	self.settingsButton=set
	self.closeHint=label(foot,"",14,Color3.fromRGB(190,184,176),BODY,{Position=UDim2.fromOffset(0,62)})
end
-- One column of rows (a window), or two without the head and the eight's faces
-- (a phone): the whole menu in the screen.
Ink.PHONE={w=520,col=250}
function Ink:columns(two)
	if self.twoCols==two then return end
	self.twoCols=two
	local P=Ink.PHONE
	self.panelCol.Size=UDim2.fromOffset(if two then P.w else 446,2000)
	self.panelHead.Visible=not two
	self.faces.Visible=not two
	self.panelFoot.Size=UDim2.fromOffset(if two then P.w else 330,if two then 64 else 88)
	self.closeHint.Position=if two then UDim2.fromOffset(P.w-P.col,29) else UDim2.fromOffset(0,62)
	for i,c in self.rowCols do
		c.Position=UDim2.fromOffset((i-1)*(P.w-P.col),0)
		c.Size=if two then UDim2.fromOffset(P.col,0) else UDim2.fromScale(1,0)
		c.Visible=i==1 or two
	end
	for i,r in ROWS do
		local row=self.rows[r.key]
		row.row.Parent=self.rowCols[if two and i>#ROWS/2 then 2 else 1]
		row.words.Size=UDim2.new(1,if two then -50 else -110,0,40)
		row.hl.Size=UDim2.fromOffset(if two then P.col-10 else 400,62)
	end
end
function Ink:buildRow(col,r,order)
	local row=create("TextButton",col,{Name=r.key,BackgroundTransparency=1,Text="",AutoButtonColor=false,Size=UDim2.new(1,0,0,62),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=order,ZIndex=42,Selectable=true})
	local hl=tinted(row,"nd_ink_smear",self.chakra,{Position=UDim2.fromOffset(-10,2),Size=UDim2.fromOffset(400,62),ImageTransparency=1,ZIndex=41},function(p,props)
		local f=create("Frame",p,{BackgroundColor3=self.chakra,BackgroundTransparency=1,BorderSizePixel=0,Position=props.Position,Size=props.Size,ZIndex=41})
		create("UICorner",f,{CornerRadius=UDim.new(.5,0)})
		return f
	end)
	local blade=create("Frame",row,{BackgroundColor3=self.chakra,BorderSizePixel=0,Position=UDim2.fromOffset(-16,14),Size=UDim2.fromOffset(3,34),BackgroundTransparency=1,ZIndex=43})
	table.insert(self.chakraParts,{blade,"BackgroundColor3"})
	local ic,ick=Ink.icon(row,r.icon,32,Ink.CREAM,self.chakra);ic.Position=UDim2.fromOffset(0,15);ic.ZIndex=43
	table.insert(self.chakraParts,{ick,"ImageColor3"})
	local words=create("Frame",row,{BackgroundTransparency=1,Position=UDim2.fromOffset(46,10),Size=UDim2.new(1,-110,0,40),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=43})
	create("UIListLayout",words,{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
	create("UIPadding",row,{PaddingBottom=UDim.new(0,8)})
	local titleRow=create("Frame",words,{BackgroundTransparency=1,Size=UDim2.fromOffset(10,26),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=1})
	create("UIListLayout",titleRow,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Bottom,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
	local t=label(titleRow,r.title,21,Ink.CREAM,STRONG,{LayoutOrder=1})
	local count=label(titleRow,"",14,Ink.CREAM,BODY,{TextTransparency=.3,LayoutOrder=2})
	local under=tinted(row,"nd_ink_underline",self.chakra,{Position=UDim2.fromOffset(42,34),Size=UDim2.fromOffset(110,10),ZIndex=42},function(p,props)
		return create("Frame",p,{BackgroundColor3=self.chakra,BorderSizePixel=0,Position=props.Position,Size=UDim2.fromOffset(110,2),ZIndex=42})
	end)
	table.insert(self.chakraParts,{under,if under:IsA("ImageLabel") then "ImageColor3" else "BackgroundColor3"})
	local sub=label(words,"",14,Ink.CREAM,BODY,{TextTransparency=.28,LayoutOrder=2,TextWrapped=true,AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(1,0,0,16)})
	sub.AutomaticSize=Enum.AutomaticSize.Y
	local self2={row=row,hl=hl,blade=blade,under=under,title=t,count=count,sub=sub,words=words}
	row.Activated:Connect(function() local a=self.actions[r.key];if a then a() end end)
	local function on() self:select(r.key) end
	row.MouseEnter:Connect(on);row.SelectionGained:Connect(on)
	return self2
end

-- ------------------------------------------------------------------ state
-- One row lit: a wash of his chakra, the brush line under the word, the blade.
function Ink:select(key)
	self.selected=key
	for k,r in self.rows do
		local on=k==key
		local hlProp=if r.hl:IsA("ImageLabel") then "ImageTransparency" else "BackgroundTransparency"
		-- (23/12, drawn, tools/ui: its second line pale on the wash)
		tween(r.hl,QUICK,{[hlProp]=if on then .8 else 1})
		tween(r.sub,QUICK,{TextTransparency=if on then 0 else .28})
		tween(r.blade,QUICK,{BackgroundTransparency=if on then 0 else 1})
		r.under.Visible=on
		if on and r.under:IsA("ImageLabel") then
			r.under.Size=UDim2.fromOffset(0,10)
			tween(r.under,QUICK,{Size=UDim2.fromOffset(math.max(60,r.title.AbsoluteSize.X/(self.k or 1)+8),10)})
		end
	end
end
-- His chakra on every touch of colour.
function Ink:paint(nature)
	local ck=Ink.chakraOf(nature)
	self.nature=nature
	self.meChakra.Text=Ink.natureLine(nature)
	if ck==self.chakra then return end
	self.chakra=ck
	for _,p in self.chakraParts do pcall(function() p[1][p[2]]=ck end) end
	for _,r in self.rows do pcall(function() if r.hl:IsA("ImageLabel") then r.hl.ImageColor3=ck else r.hl.BackgroundColor3=ck end end) end
	self.titleCut.paint(ck);self.bandTitle.paint(ck)
	if self.arrow then pcall(function() self.arrow.BackgroundColor3=ck end) end
end
-- Placement (Client/HubLayout's `ink`).
function Ink:place(L,touch)
	local I=L.ink
	if not I then return end
	self.lastPlace={L,touch}
	-- (26/12, review of V6) the painted map, larger on a computer: its streets and its names are read
	if self.hud4 and not touch and not I.grown then
		I.grown=true
		local d=math.floor(I.map.w*.16+.5)
		I.map={x=I.map.x-d,y=I.map.y,w=I.map.w+d,h=I.map.h+d}
	end
	local k=I.scale
	self.k=k
	local function at(gui,r) gui.Position=UDim2.fromOffset(math.floor(r.x+.5),math.floor(r.y+.5)) end
	at(self.pill,I.pill);self.pillScale.Scale=k
	self.pillW=I.pill.w/k
	self.pillRoom=(math.min(I.map.x,I.menu.x)-I.pill.x-8)/k
	self:stroke()
	at(self.title,I.title);self.titleScale.Scale=k
	at(self.ring,I.map);self.ring.Size=UDim2.fromOffset(I.map.w,I.map.h)
	at(self.menuButton,I.menu);self.menuButton.Size=UDim2.fromOffset(I.menu.w,I.menu.h)
	at(self.band,I.band);self.bandScale.Scale=k;self.band.Size=UDim2.fromOffset(I.band.w/k,330)
	self.bandWash.Size=UDim2.fromOffset(I.band.w/k,330)
	-- (centred: as far from the middle as the scroll or the map, whichever is nearer)
	local middle=I.band.x+I.band.w/2
	self.bandRoom=2*(math.min(I.map.x,if touch then I.menu.x else I.map.x)-14-middle)/k
	self.touch=touch==true
	local two=self.touch and I.panel.two==true
	self:columns(two)
	-- (the drawing frays from six tenths of its width: wide enough for both
	-- columns to stand on its full ink)
	self.panel.Size=UDim2.new(0,if two then math.floor(I.panel.w/.6) else I.panel.w,1,0)
	self:placeWash()
	self.scroller.Position=UDim2.fromOffset(math.floor((if two then 24 else 44)*k),math.floor(I.panel.top+(if two then 2 else 12)*k))
	self.scroller.Size=UDim2.fromOffset(if two then I.panel.w-20 else math.floor(470*k+20),math.max(100,I.panel.h-I.panel.top-(if two then 6 else 24)*k))
	self.panelK=k;self.panelH=I.panel.h;self.panelTop=I.panel.top
	self:fitPanel()
	self.menuKey.Visible=not touch
	-- (a phone: the arc of his moves stands where the name was)
	self.mapName.Visible=not touch
	self.mapRect=I.map
	if self.hud4 then pcall(self.hud4.place,self.hud4,L,touch) end
end
-- The ink's sheet: from the glass's edge to the column's (the notch's width
-- more than the column where there is one).
function Ink:placeWash()
	if not self.washGui then return end
	local notch=0
	pcall(function() notch=math.max(0,self.root.AbsolutePosition.X-self.washGui.AbsolutePosition.X) end)
	self.panelWash.Size=UDim2.new(0,self.panel.Size.X.Offset+notch,1,0)
end
-- The menu's column fits the window's height (a short window shrinks it,
-- the settings stay clear under it).
function Ink:fitPanel()
	local k=self.panelK or 1
	local content=self.colLayout.AbsoluteContentSize.Y/math.max(.01,self.panelScale.Scale)
	local room=(self.panelH or 720)-(self.panelTop or 0)-24*k
	local fit=if content>0 then math.min(if self.twoCols then .9 else k,room/content) else k
	-- (never smaller than readable: past that, the column scrolls)
	local scale=math.max(if self.twoCols then .72 elseif self.touch then .85 else .62,fit)
	self.panelScale.Scale=scale
	self.scroller.CanvasSize=UDim2.fromOffset(0,math.ceil(content*scale)+8)
end
-- The words: the goal, the place, his Ryō, the rows' lines.
function Ink:fill(d)
	self.lastFill=d
	if self.menu4 then pcall(self.menu4.fill,self.menu4,d) end
	if self.hud4 then pcall(self.hud4.fill,self.hud4,d) end
	self.pillHead.Text=d.head or ""
	self.pillSub.Text=d.sub or ""
	self.pillSub.Visible=(d.sub or "")~=""
	local said=self.pillHead.Text.."|"..self.pillSub.Text
	if said~=self.pillSaid then self.pillSaid=said;self:stroke() end
	self.meRyo.Text=string.format("%d Ryō",tonumber(d.ryo) or 0)
	self.mapName.Text=d.place or ""
	local r=self.rows
	r.duels.sub.Text=d.duelsLine or ""
	r.tree.sub.Text=d.treeLine or ""
	r.cup.sub.Text=d.cupLine or ""
	r.eight.count.Text=d.eightCount or ""
	r.eight.sub.Text=d.eightLine or ""
	r.shop.sub.Text="Outfits, weapons, Ryō"
	r.map.sub.Text=d.place or "Konoha"
	if d.rank then
		self.meRank.Text=(d.rank.name or "").."  ›"
		self.meRankIcon.Image=id("rank_"..string.lower(d.rank.id or "")) or ""
	end
	self.closeHint.Text=d.closeHint or ""
	self.menuKey.Text=d.menuKey or "N"
	if d.eight then self:fillFaces(d.eight) end
end
function Ink:fillFaces(states)
	local key=""
	for _,kit in Ink.ORDER or {} do key..=kit..(states[kit] or "") end
	key..=tostring(self.chakra)
	if key==self.facesKey then return end
	self.facesKey=key
	for _,c in self.faces:GetChildren() do if not c:IsA("UIListLayout") then c:Destroy() end end
	for i,kit in Ink.ORDER or {} do
		local f=Ink.face(self.faces,kit,38,states[kit] or "unmet",self.chakra)
		f.LayoutOrder=i
	end
end
-- The goal's brush stroke folded to its diamond (‹), or open.
function Ink:fold(on)
	self.collapsed=on==true
	self.words.Visible=not self.collapsed
	self.pillFold.Text=if self.collapsed then "›" else "‹"
	self:stroke()
end
-- How far the goal goes on the screen (px): its words and the arrow that folds it.
function Ink:goalReach()
	return if self.collapsed then 110*(self.k or 1) else ((self.wordsW or 0)+44)*(self.k or 1)
end
-- The stroke under the goal, as long as its words (Client/InkLogic).
Ink.PILL_WORDS=60 -- where they start: the margin, the diamond, a gap
function Ink:stroke()
	local width=self.pillW or 470
	self.pill.Size=UDim2.fromOffset(if self.collapsed then 110 else width,78)
	if self.collapsed then self.pillWash.Size=UDim2.fromScale(1,1) return end
	local T=game:GetService("TextService")
	local head=T:GetTextSize(self.pillHead.Text,19,Enum.Font.GothamBold,Vector2.new(4000,40)).X
	local sub=if self.pillSub.Visible then T:GetTextSize(self.pillSub.Text,16,Enum.Font.GothamBold,Vector2.new(4000,40)).X else 0
	self.wordsW=Ink.PILL_WORDS+math.max(head,sub)
	self.pillWash.Size=UDim2.new(0,Ink.strokeWidth(Ink.PILL_WORDS+math.max(head,sub),width,self.pillRoom),1,0)
end
-- A new goal: the band of ink sweeps in, the halves of the title meet, the
-- cut lights up; after `hold` seconds it folds back into the brush stroke.
-- `style` (a level, a rank): rich (the title's words with their colours), tone
-- (the line under it), shine (it springs, light behind it).
function Ink:announce(chapter,head,sub,hold,style)
	-- (V6) a new goal is a stroke in the corner, not a band across the street
	if self.hud4 and style==nil and chapter==nil then self.hud4:say();return end
	self.lastBand={chapter,head,sub,hold,style}
	style=style or {}
	self.bandChapter.Text=chapter and Text.upper(chapter) or ""
	self.bandChapter.Visible=(chapter or "")~=""
	self.bandTitle.set(Text.upper(head or ""),style.rich)
	self.bandSub.Text=sub or "";self.bandSub.TextColor3=style.tone or Ink.CREAM
	do
		local under=game:GetService("TextService"):GetTextSize(sub or "",21,Enum.Font.GothamBold,Vector2.new(4000,60)).X
		-- (23/12, seen on a phone: a long goal ran under the scroll and the map, the
		-- wash cut square at the band's ends) the title fits between them, the wash
		-- never wider than its band
		self.bandFit=Ink.titleFit(self.bandTitle.holder.Size.X.Offset,self.bandRoom)
		local w=math.min(Ink.washWidth(self.bandTitle.holder.Size.X.Offset*self.bandFit,under),self.band.Size.X.Offset)
		self.bandWash.Size=UDim2.fromOffset(w,self.bandWash.Size.Y.Offset)
		self.bandWash.Position=UDim2.fromOffset((self.band.Size.X.Offset-w)/2,self.bandWash.Position.Y.Offset)
	end
	local fit=self.bandFit or 1
	self.bandPop.Scale=if style.shine then 1.7*fit else fit
	if style.shine then
		tween(self.bandPop,TweenInfo.new(.42,Enum.EasingStyle.Back,Enum.EasingDirection.Out,0,false,.06),{Scale=fit})
		self:shine()
	end
	self.announcing=os.clock()+(hold or 5)
	self.band.Visible=true
	local W=self.band.Size.X.Offset
	-- the wash: a sweep from the left
	self.bandClip.Size=UDim2.new(0,0,1,0)
	tween(self.bandClip,TweenInfo.new(.28,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.new(0,W,1,0)})
	-- the halves: from either side, then together
	local T=self.bandTitle
	if T.topLabel then
		local tp,bp=T.topLabel.Position,T.bottomLabel.Position
		T.topLabel.Position=tp+UDim2.fromOffset(-60,0);T.bottomLabel.Position=bp+UDim2.fromOffset(60,0)
		T.fade(1)
		local info=TweenInfo.new(.3,Enum.EasingStyle.Quart,Enum.EasingDirection.Out,0,false,.08)
		tween(T.topLabel,info,{Position=tp});tween(T.bottomLabel,info,{Position=bp})
		tween(T.top,info,{GroupTransparency=0});tween(T.bottom,info,{GroupTransparency=0})
		T.line.Size=UDim2.fromOffset(T.line.Size.X.Offset,5)
		tween(T.line,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.3),{Size=UDim2.fromOffset(T.line.Size.X.Offset,2)})
		task.delay(.3,function() if self.announcing then T.strike(.35) end end)
	end
	self.bandSub.TextTransparency=1
	tween(self.bandSub,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.35),{TextTransparency=.1})
end
-- The band folds away (into the brush stroke top left).
function Ink:fold_band()
	self.announcing=nil
	if not self.band.Visible then return end
	local info=TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	tween(self.bandClip,info,{Size=UDim2.new(0,0,1,0)})
	self.bandTitle.fade(1);self.bandSub.TextTransparency=1;self.bandChapter.TextTransparency=1
	task.delay(.32,function() if not self.announcing then self.band.Visible=false;self.bandChapter.TextTransparency=.15 end end)
end
-- The place's name for a moment.
function Ink:showPlace(name)
	if not name or name=="" or name==self.placeShown then return end
	self.placeShown=name
	if self.hud4 then self.hud4:entered(name);return end
	self.titleCut.set(Text.upper(name))
	self.placeUntil=os.clock()+2.6
	self.title.Visible=true
	self.titleCut.fade(1)
	tween(self.titleCut.top,QUICK,{GroupTransparency=0});tween(self.titleCut.bottom,QUICK,{GroupTransparency=0})
	self.titleCut.strike(.3)
	local wash=self.titleWash
	if wash then
		local w=self.titleCut.holder.Size.X.Offset+240
		wash.Size=UDim2.fromOffset(w,150)
		if wash:IsA("ImageLabel") then wash.ImageTransparency=1;tween(wash,QUICK,{ImageTransparency=.34}) end
	end
end
-- (DESIGN 26/12, V6) The menu after the audit, made once: ahead of the first press, so that it opens
-- whole (its drawings, his copy).
function Ink:make4()
	if self.menu4 then return end
	local okM,PageMenu=pcall(function() return require(script.Parent.PageMenu) end)
	if not okM then return end
	local made,m=pcall(PageMenu.new,self.gui,self.actions)
	if made then self.menu4=m;if self.lastFill then pcall(m.fill,m,self.lastFill) end else warn("[PageMenu] ",m) end
end
-- (26/12, the work places' key F3, Client/DevPages) The screens after the audit or those before them, on
-- the spot, to compare. Both are kept; nothing calls this in the release.
function Ink:swap4(on)
	if on==(self.hud4~=nil) then return end
	if self.open then self:setOpen(false) end
	if on then
		local kept=self.kept4 or {}
		self.kept4=nil
		self.menu4,self.hud4=kept.menu,kept.hud
		if not self.hud4 then
			local made,h=pcall(function() return require(script.Parent.VillageHud).new(self.root,self.actions) end)
			if not made then warn("[VillageHud] ",h) return end
			self.hud4=h
		end
		pcall(function() require(script.Parent.Say).hud=self.hud4 end)
		if self.lastPlace then pcall(self.hud4.place,self.hud4,self.lastPlace[1],self.lastPlace[2]) end
		if self.lastFill then pcall(self.hud4.fill,self.hud4,self.lastFill) end
		self.title.Visible=false
		task.defer(function() if self.hud4 then pcall(self.make4,self) end end)
	else
		self.kept4={hud=self.hud4,menu=self.menu4}
		self.hud4.root.Visible=false
		self.hud4,self.menu4=nil,nil
	end
end
-- The menu: the ink column slides in from the left, the game blurs behind.
function Ink:setOpen(on,village)
	on=on==true and village==true
	if on==self.open then return end
	self.open=on
	-- (DESIGN 25/12, audit UI 06) the menu after the audit, behind its switch
	local okK,PageKit=pcall(function() return require(script.Parent.PageKit) end)
	if okK and PageKit.enabled() then
		self:make4()
		if self.menu4 then
			self.menu4:show(on)
			pcall(function() self.menuLine.ImageColor3=if on then self.chakra else Ink.CREAM end)
			return
		end
	end
	local cam=workspace.CurrentCamera
	local blur=cam and cam:FindFirstChild("NinjaMenuBlur")
	if cam and not blur then blur=create("BlurEffect",cam,{Name="NinjaMenuBlur",Size=0}) end
	if blur then tween(blur,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=if on then 8 else 0}) end
	if on then
		self.panel.Visible=true
		self:placeWash()
		if self.washGui then self.washGui.Enabled=true end
		for _,g in {self.panel,if self.washGui then self.panelWash else nil} do
			g.Position=UDim2.fromOffset(-self.panel.AbsoluteSize.X*.35,0)
			tween(g,TweenInfo.new(.3,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(0,0)})
		end
		for i,r in ROWS do
			local row=self.rows[r.key].row
			row.Visible=true
		end
		self:select(self.selected or "duels")
		task.defer(function() pcall(self.fitPanel,self) end)
		pcall(function()
			local GS=game:GetService("GuiService")
			if game:GetService("UserInputService"):GetLastInputType().Name:sub(1,7)=="Gamepad" then GS.SelectedObject=self.rows[self.selected or "duels"].row end
		end)
	else
		local away=TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		tween(self.panel,away,{Position=UDim2.fromOffset(-self.panel.AbsoluteSize.X,0)})
		if self.washGui then tween(self.panelWash,away,{Position=UDim2.new(0,-self.panelWash.Size.X.Offset,0,0)}) end
		task.delay(.23,function()
			if self.open then return end
			self.panel.Visible=false
			if self.washGui then self.washGui.Enabled=false end
		end)
		pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.panel) then GS.SelectedObject=nil end end)
	end
	pcall(function() self.menuLine.ImageColor3=if on then self.chakra else Ink.CREAM end)
end
-- What shows: `s` {village, panel, talking, menu, goal}.
function Ink:show(s)
	local walk=s.village and not s.talking
	-- (`busy`: a race, the targets: their own clock has the top of the screen)
	local clear=walk and not s.panel and not s.menu and not s.busy
	self.root.Visible=s.village==true
	if self.washGui and not s.village then self.washGui.Enabled=false end
	local now=os.clock()
	-- the new goal's band: its five seconds run even behind a page; over,
	-- it folds into the brush stroke
	if self.announcing and now>self.announcing then self:fold_band() end
	-- (a page over it: the band waits, and plays in full once it closes)
	if self.announcing and not clear then
		self.pendingBand=self.lastBand;self.announcing=nil;self.band.Visible=false
	elseif clear and self.pendingBand and s.village then
		local b=self.pendingBand;self.pendingBand=nil
		if not Ink.stale(b,s.goal) then self:announce(b[1],b[2],b[3],b[4],b[5]) end
	end
	if self.announcing then self.band.Visible=clear end
	self.pill.Visible=clear and (s.goal or "")~="" and not self.announcing
	self.ring.Visible=walk and not s.panel and s.map==true
	self.menuButton.Visible=walk and not s.panel
	if self.hud4 then
		self.pill.Visible=false;self.ring.Visible=false;self.menuButton.Visible=false
		self.hud4:show(s,walk,clear and not self.announcing)
	end
	-- the district's name: its moment, then it fades
	if self.placeUntil and now>self.placeUntil then
		self.placeUntil=nil
		self.titleCut.fade(1)
		if self.titleWash and self.titleWash:IsA("ImageLabel") then tween(self.titleWash,QUICK,{ImageTransparency=1}) end
		task.delay(.25,function() if not self.placeUntil then self.title.Visible=false end end)
	end
	if self.placeUntil then self.title.Visible=clear and not self.announcing end
	self:setOpen(s.menu and not s.panel,walk)
end
return Ink
