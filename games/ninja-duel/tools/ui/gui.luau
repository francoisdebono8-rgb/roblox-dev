-- L'interface sans Studio, 1/3 (DEV, 23/12) : des objets d'interface qui se
-- comportent comme ceux de Roblox pour ce qui compte ici : leurs valeurs de
-- départ, leurs enfants, leurs signaux et leur place à l'écran (UDim2, ancre,
-- UIScale, UIPadding, listes, grilles, tailles automatiques). Le vrai code du
-- jeu construit ses pages avec (tools/ui/apercu.luau), tools/ui/dessine.py les
-- dessine. Rien ici ne va dans le jeu.
local roblox=require("@lune/roblox")
local E=roblox.Enum
local UDim2,UDim,Vector2,Color3=roblox.UDim2,roblox.UDim,roblox.Vector2,roblox.Color3
local Gui={}

-- ------------------------------------------------------------------ classes
local OBJECT={Frame=true,TextLabel=true,TextButton=true,TextBox=true,ImageLabel=true,ImageButton=true,ScrollingFrame=true,ViewportFrame=true,CanvasGroup=true,VideoFrame=true}
local TEXT={TextLabel=true,TextButton=true,TextBox=true}
local LAYER={ScreenGui=true,BillboardGui=true,SurfaceGui=true}
local PART={Part=true,MeshPart=true,WedgePart=true}
local BASES={
	JointInstance={Motor6D=true,Weld=true},
	GuiObject=OBJECT,GuiButton={TextButton=true,ImageButton=true},LayerCollector=LAYER,BasePart=PART,PVInstance={Part=true,MeshPart=true,WedgePart=true,Model=true},
}
function Gui.isA(class,query)
	if query==class or query=="Instance" then return true end
	if query=="GuiBase2d" or query=="GuiBase" then return OBJECT[class]==true or LAYER[class]==true end
	if query=="UIComponent" or query=="UIBase" then return string.sub(class,1,2)=="UI" end
	local set=BASES[query]
	return set~=nil and set[class]==true
end
local GUI={BackgroundColor3=Color3.fromRGB(163,162,165),BackgroundTransparency=0,BorderSizePixel=1,BorderColor3=Color3.fromRGB(27,42,53),
	Position=UDim2.new(),Size=UDim2.new(),AnchorPoint=Vector2.new(),Rotation=0,Visible=true,ZIndex=1,LayoutOrder=0,ClipsDescendants=false,
	AutomaticSize=E.AutomaticSize.None,Active=false,Selectable=false,Interactable=true}
local TXT={Text="",TextColor3=Color3.fromRGB(27,42,53),TextSize=14,Font=E.Font.SourceSans,TextXAlignment=E.TextXAlignment.Center,TextYAlignment=E.TextYAlignment.Center,
	TextWrapped=false,TextScaled=false,TextTransparency=0,TextStrokeTransparency=1,TextStrokeColor3=Color3.new(),RichText=false,LineHeight=1,TextTruncate=E.TextTruncate.None,MaxVisibleGraphemes=-1}
local IMG={Image="",ImageColor3=Color3.new(1,1,1),ImageTransparency=0,ScaleType=E.ScaleType.Stretch,SliceCenter=roblox.Rect.new(0,0,0,0),SliceScale=1,TileSize=UDim2.fromScale(1,1),
	ImageRectOffset=Vector2.new(),ImageRectSize=Vector2.new()}
local DEFAULT={
	ScreenGui={Enabled=true,DisplayOrder=0,ResetOnSpawn=true,IgnoreGuiInset=false,ScreenInsets=E.ScreenInsets.CoreUISafeInsets,ClipToDeviceSafeArea=true,ZIndexBehavior=E.ZIndexBehavior.Global},
	BillboardGui={Enabled=true,Size=UDim2.new(),StudsOffset=roblox.Vector3.zero,AlwaysOnTop=false},
	ScrollingFrame={CanvasSize=UDim2.fromScale(0,2),CanvasPosition=Vector2.new(),ScrollBarThickness=12,AutomaticCanvasSize=E.AutomaticSize.None,ScrollBarImageColor3=Color3.new(),ScrollBarImageTransparency=0,ScrollingEnabled=true,ScrollingDirection=E.ScrollingDirection.XY,ClipsDescendants=true},
	ViewportFrame={Ambient=Color3.fromRGB(200,200,200),LightColor=Color3.fromRGB(140,140,140),ImageColor3=Color3.new(1,1,1),ImageTransparency=0,ClipsDescendants=true},
	CanvasGroup={GroupTransparency=0,GroupColor3=Color3.new(1,1,1),ClipsDescendants=true},
	-- (27/12: a button takes the press and a pad stands on it unless it is told not to)
	TextButton={Active=true,Selectable=true,AutoButtonColor=true},ImageButton={Active=true,Selectable=true,AutoButtonColor=true},
	TextBox={PlaceholderText="",PlaceholderColor3=Color3.fromRGB(178,178,178),ClearTextOnFocus=true,Active=true,Selectable=true},
	UICorner={CornerRadius=UDim.new(0,8)},UIScale={Scale=1},
	UIStroke={Color=Color3.new(),Thickness=1,Transparency=0,Enabled=true,ApplyStrokeMode=E.ApplyStrokeMode.Contextual,LineJoinMode=E.LineJoinMode.Round},
	UIPadding={PaddingLeft=UDim.new(),PaddingRight=UDim.new(),PaddingTop=UDim.new(),PaddingBottom=UDim.new()},
	UIListLayout={Padding=UDim.new(),FillDirection=E.FillDirection.Vertical,HorizontalAlignment=E.HorizontalAlignment.Left,VerticalAlignment=E.VerticalAlignment.Top,SortOrder=E.SortOrder.Name,Wraps=false},
	UIGridLayout={CellSize=UDim2.fromOffset(100,100),CellPadding=UDim2.fromOffset(5,5),FillDirection=E.FillDirection.Horizontal,FillDirectionMaxCells=0,HorizontalAlignment=E.HorizontalAlignment.Left,VerticalAlignment=E.VerticalAlignment.Top,SortOrder=E.SortOrder.Name},
	UIAspectRatioConstraint={AspectRatio=1,AspectType=E.AspectType.FitWithinMaxSize,DominantAxis=E.DominantAxis.Width},
	UISizeConstraint={MinSize=Vector2.new(),MaxSize=Vector2.new(math.huge,math.huge)},UITextSizeConstraint={MinTextSize=1,MaxTextSize=100},
	UIGradient={Rotation=0,Offset=Vector2.new(),Enabled=true,Color=roblox.ColorSequence.new(Color3.new(1,1,1)),Transparency=roblox.NumberSequence.new(0)},
	Part={Transparency=0,Color=Color3.fromRGB(163,162,165),Size=roblox.Vector3.new(4,1,2),CFrame=roblox.CFrame.new(),Position=roblox.Vector3.zero,Anchored=false},
	Camera={CFrame=roblox.CFrame.new(),FieldOfView=70,ViewportSize=Vector2.new(1292,860)},
}
local EVENTS={}
for _,n in {"Activated","MouseButton1Click","MouseButton1Down","MouseButton1Up","MouseButton2Click","MouseEnter","MouseLeave","MouseMoved","InputBegan","InputEnded","InputChanged","SelectionGained","SelectionLost","FocusLost","Focused",
	"ChildAdded","ChildRemoved","DescendantAdded","DescendantRemoving","AncestryChanged","Destroying","Changed","TouchTap","Event","OnClientEvent","Died","CharacterAdded","AttributeChanged","Ended","Loaded","Touched"} do EVENTS[n]=true end

-- ------------------------------------------------------------------ signals
local Signal={};Signal.__index=Signal
function Gui.signal() return setmetatable({list={}},Signal) end
function Signal:Connect(fn) local c={fn=fn,Connected=true};table.insert(self.list,c);function c.Disconnect() c.Connected=false;local i=table.find(self.list,c);if i then table.remove(self.list,i) end end;return c end
function Signal:Once(fn) local c;c=self:Connect(function(...) c.Disconnect();fn(...) end);return c end
function Signal:Wait() return 0 end
function Signal:Fire(...) for _,c in table.clone(self.list) do if c.Connected then c.fn(...) end end end

-- ------------------------------------------------------------------ objects
local M={}
local raw=setmetatable({},{__mode="k"})
-- (a page is laid out again only after a change that moves something)
local STILL={ImageContent=true,ImageRectOffset=true,ImageRectSize=true,BackgroundColor3=true,BackgroundTransparency=true,TextColor3=true,TextTransparency=true,ImageColor3=true,ImageTransparency=true,Color=true,Transparency=true,ZIndex=true,Rotation=true,Name=true,Image=true,Active=true,Thickness=true}
local version,kept=0,setmetatable({},{__mode="k"})
-- What Roblox would refuse: a property its class does not have, read only, or a value of
-- another type (Roblox's own list, from Lune). {["TextLabel.Foo: …"]=true}
Gui.refused={}
local TYPES={Bool="boolean",Float32="number",Float64="number",Int32="number",Int64="number",String="string",ContentId="string",Content="string",BinaryString="string"}
local dbOk,db=pcall(function() return roblox.getReflectionDatabase() end)
local known={}
local function propertyOf(class,k)
	local at=class.."."..k
	if known[at]==nil then
		known[at]=false
		local c=db:GetClass(class)
		while c do
			local p=c.Properties[k]
			if p then known[at]={type=p.Datatype,how=p.Scriptability};break end
			c=if c.Superclass and c.Superclass~="" then db:GetClass(c.Superclass) else nil
		end
	end
	return known[at]
end
local function check(class,k,v)
	if not dbOk or not (OBJECT[class] or LAYER[class] or string.sub(class,1,2)=="UI") then return end
	local p=propertyOf(class,k)
	if not p then Gui.refused[class.."."..k..": no such property"]=true return end
	if p.how=="Read" or p.how=="None" then Gui.refused[class.."."..k..": read only"]=true return end
	if v==nil then return end
	local want,have=TYPES[p.type] or p.type,typeof(v)
	if string.sub(want,1,5)=="Enum:" or string.sub(want,1,4)=="Enum" then want="EnumItem" end
	if have=="table" or have=="userdata" then return end
	if want~=have and not (want=="Ref" or want=="Instance") then Gui.refused[class.."."..k..": wants "..tostring(p.type)..", given "..have]=true end
end
local function set(o,k,v)
	local r=raw[o]
	check(r.class,k,v)
	if r.props[k]==v then return end
	r.props[k]=v
	if not STILL[k] then version+=1 end
	-- (mesuré dans Studio le 23/12 : les deux vont ensemble, couper le retour à la ligne
	-- arrête aussi la mise à l'échelle)
	if k=="TextScaled" and v==true then r.props.TextWrapped=true end
	-- (une police donnée par FontFace : Font ne nomme plus l'ancienne)
	if k=="FontFace" then r.props.Font=E.Font.Unknown end
	if k=="TextWrapped" and v==false then r.props.TextScaled=false end
	local s=r.changed[k];if s then s:Fire() end
	-- (a value's object says what it holds now, the others which of their properties moved)
	if r.events.Changed then if string.sub(r.class,-5)=="Value" then if k=="Value" then r.events.Changed:Fire(v) end else r.events.Changed:Fire(k) end end
end
local function reparent(o,parent)
	local r=raw[o]
	local old=r.parent
	if old==parent then return end
	if old and raw[old] then local list=raw[old].children;local i=table.find(list,o);if i then table.remove(list,i) end end
	r.parent=parent;version+=1
	if parent and raw[parent] then
		table.insert(raw[parent].children,o)
		local up=parent
		while up and raw[up] do
			local ev=raw[up].events.DescendantAdded
			if ev then ev:Fire(o);for _,d in o:GetDescendants() do ev:Fire(d) end end
			up=raw[up].parent
		end
		local ev=raw[parent].events.ChildAdded;if ev then ev:Fire(o) end
	end
end
local meta={}
meta.__index=function(o,k)
	local r=raw[o]
	if k=="Parent" then return r.parent elseif k=="ClassName" then return r.class end
	if M[k] then return M[k] end
	local v=r.props[k]
	if v~=nil then return v end
	if EVENTS[k] then local s=r.events[k];if not s then s=Gui.signal();r.events[k]=s end;return s end
	if k=="AbsoluteSize" or k=="AbsolutePosition" then local b=Gui.box(o);return if k=="AbsoluteSize" then Vector2.new(b.w,b.h) else Vector2.new(b.x,b.y) end
	-- (a list's own content, from its last layout)
	if k=="AbsoluteContentSize" then local b=Gui.box(o);return Vector2.new(b.w,b.h) end
	if k=="AbsoluteWindowSize" or k=="AbsoluteCanvasSize" then local b=Gui.box(o);return Vector2.new(b.w,b.h) end
	if k=="TextBounds" then local w,h=Gui.textSize(o,if o.TextWrapped then Gui.box(o).w else nil,Gui.scaleOf(o));return Vector2.new(w,h) end
	local d=DEFAULT[r.class];if d and d[k]~=nil then return d[k] end
	if OBJECT[r.class] and GUI[k]~=nil then return GUI[k] end
	if TEXT[r.class] and TXT[k]~=nil then return TXT[k] end
	if (r.class=="ImageLabel" or r.class=="ImageButton") and IMG[k]~=nil then return IMG[k] end
	if k=="Archivable" then return true end
	-- a child by its name, as in Roblox
	for _,c in r.children do if raw[c].props.Name==k then return c end end
	return nil
end
meta.__newindex=function(o,k,v)
	if k=="Parent" then reparent(o,v)
	elseif (k=="CFrame" or k=="Position") and PART[raw[o].class] and v~=nil then
		-- (26/12) une pièce n'a qu'une place, qu'on l'écrive par l'une ou par l'autre
		local cf=if k=="CFrame" then v else roblox.CFrame.new(v)*(raw[o].props.CFrame or roblox.CFrame.new()).Rotation
		set(o,"CFrame",cf);set(o,"Position",cf.Position)
	else set(o,k,v) end
end
meta.__tostring=function(o) return raw[o].props.Name end
function Gui.new(class,parent)
	local o=setmetatable({},meta)
	raw[o]={class=class,props={Name=class},children={},attributes={},changed={},attrChanged={},events={},parent=nil}
	if parent then reparent(o,parent) end
	return o
end
function Gui.is(o) return raw[o]~=nil end
function M:IsA(q) return Gui.isA(raw[self].class,q) end
function M:GetChildren() return table.clone(raw[self].children) end
function M:GetDescendants() local out={};local function walk(x) for _,c in raw[x].children do table.insert(out,c);walk(c) end end;walk(self);return out end
function M:FindFirstChild(name,deep) for _,c in raw[self].children do if raw[c].props.Name==name then return c end end if deep then for _,c in raw[self].children do local f=c:FindFirstChild(name,true);if f then return f end end end return nil end
function M:WaitForChild(name) return self:FindFirstChild(name) end
function M:FindFirstChildOfClass(cl) for _,c in raw[self].children do if raw[c].class==cl then return c end end return nil end
function M:FindFirstChildWhichIsA(cl,deep) for _,c in raw[self].children do if c:IsA(cl) then return c end end if deep then for _,d in self:GetDescendants() do if d:IsA(cl) then return d end end end return nil end
function M:FindFirstAncestor(name) local p=raw[self].parent;while p and raw[p] do if raw[p].props.Name==name then return p end p=raw[p].parent end return nil end
function M:FindFirstAncestorOfClass(cl) local p=raw[self].parent;while p and raw[p] do if raw[p].class==cl then return p end p=raw[p].parent end return nil end
function M:FindFirstAncestorWhichIsA(cl) local p=raw[self].parent;while p and raw[p] do if p:IsA(cl) then return p end p=raw[p].parent end return nil end
function M:IsDescendantOf(o) local p=raw[self].parent;while p do if p==o then return true end p=raw[p] and raw[p].parent end return false end
function M:IsAncestorOf(o) return o:IsDescendantOf(self) end
function M:GetFullName() local p=raw[self].parent;return (if p and raw[p] then p:GetFullName().."." else "")..raw[self].props.Name end
function M:Destroy() local ev=raw[self].events.Destroying;if ev then ev:Fire() end;for _,c in self:GetChildren() do c:Destroy() end reparent(self,nil) end
function M:ClearAllChildren() for _,c in self:GetChildren() do c:Destroy() end end
function M:GetAttribute(k) return raw[self].attributes[k] end
function M:GetAttributes() return table.clone(raw[self].attributes) end
function M:SetAttribute(k,v) raw[self].attributes[k]=v;local s=raw[self].attrChanged[k];if s then s:Fire() end end
function M:GetAttributeChangedSignal(k) local r=raw[self];r.attrChanged[k]=r.attrChanged[k] or Gui.signal();return r.attrChanged[k] end
function M:GetPropertyChangedSignal(k) local r=raw[self];r.changed[k]=r.changed[k] or Gui.signal();return r.changed[k] end
-- (26/12 : ce qui vise une pièce de l'original vise la sienne dans la copie, comme dans Roblox : une articulation)
local function copied(o,map)
	local r=raw[o];local c=Gui.new(r.class);map[o]=c
	for k,v in r.props do raw[c].props[k]=v end
	for k,v in r.attributes do raw[c].attributes[k]=v end
	for _,ch in r.children do reparent(copied(ch,map),c) end
	return c
end
function M:Clone()
	local map={}
	local c=copied(self,map)
	for _,n in map do for k,v in raw[n].props do if type(v)=="table" and map[v] then raw[n].props[k]=map[v] end end end
	return c
end
function M:PivotTo() end
function M:GetPivot() return roblox.CFrame.new() end
-- (26/12 : la vraie, si ses pièces ont une place)
function M:GetBoundingBox()
	local lo,hi
	for _,d in self:GetDescendants() do
		local cf=raw[d].props.CFrame
		if PART[raw[d].class] and cf and d.Transparency<1 then
			local s=d.Size
			for i=0,7 do
				local p=(cf*roblox.CFrame.new((if i%2==0 then -.5 else .5)*s.X,(if i//2%2==0 then -.5 else .5)*s.Y,(if i//4==0 then -.5 else .5)*s.Z)).Position
				lo=if lo then roblox.Vector3.new(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z)) else p
				hi=if hi then roblox.Vector3.new(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z)) else p
			end
		end
	end
	if not lo then return roblox.CFrame.new(0,3,0),roblox.Vector3.new(4,6,2) end
	return roblox.CFrame.new((lo+hi)/2),hi-lo
end
function M:CaptureFocus() end
function M:ReleaseFocus() end
function M:GetFocusedTextBox() return nil end
function M:Play() end
function M:Stop() end
function M:Emit() end
function M:FireServer() end
function M:ApplyDescription() end
-- (the test presses it)
function M:press() local r=raw[self];for _,n in {"Activated","MouseButton1Click"} do if r.events[n] then r.events[n]:Fire() end end end

-- ------------------------------------------------------------------ text
-- The letters' widths (px at 1 px of TextSize), written by dessine.py --mesures.
Gui.metrics={}
Gui.FONT={Bangers="title",Oswald="title",BuilderSansExtraBold="extrabold",BuilderSansBold="bold",BuilderSansMedium="medium",BuilderSans="medium",Cartoon="voice",GothamBlack="extrabold",GothamBold="bold",Gotham="medium",PermanentMarker="voice"}
function Gui.fontOf(o)
	local r=raw[o]
	local face=r.props.FontFace
	if face then
		local f=tostring(face.Family)
		-- (26/12) Inter, la police de lecture du DESIGN (Client/Ink.FONT)
		if string.find(f,"12187365364") then
			local w=tostring(face.Weight)
			return if string.find(w,"SemiBold") then "interhalf" elseif string.find(w,"Bold") then "inter" else "interbody"
		end
		if string.find(f,"Oswald") then return "title" end
		if string.find(f,"Comic") or string.find(f,"Cartoon") then return "voice" end
		local w=tostring(face.Weight)
		return if string.find(w,"ExtraBold") or string.find(w,"Heavy") then "extrabold" elseif string.find(w,"Bold") then "bold" else "medium"
	end
	return Gui.FONT[o.Font.Name] or "medium"
end
local function plain(s) return (string.gsub(string.gsub(s,"<br%s*/?>","\n"),"<[^>]+>","")) end
function Gui.width(s,font,size)
	local m=Gui.metrics[font] or {}
	local w=0
	for _,c in utf8.codes(s) do w+=(m[tostring(c)] or m["110"] or .5) end
	-- (mesuré dans Studio : les petites lettres prennent 3 à 4,5 % de plus)
	return w*size*(if size<16 then 1.04 else 1)
end
-- The lines of a text in a width (px), at a size.
function Gui.lines(s,font,size,width)
	local out={}
	for _,para in string.split(s,"\n") do
		if not width then table.insert(out,para) continue end
		local line=""
		for _,word in string.split(para," ") do
			local try=if line=="" then word else line.." "..word
			if line~="" and Gui.width(try,font,size)>width+.5 then table.insert(out,line);line=word else line=try end
		end
		table.insert(out,line)
	end
	return out
end
-- The size its letters take (TextScaled, its constraint) and its bounds, in screen px.
function Gui.textSize(o,width,scale)
	local font=Gui.fontOf(o)
	local s=if o.RichText then plain(o.Text) else o.Text
	if o.ClassName=="TextBox" and s=="" then s=o.PlaceholderText end
	local size=o.TextSize*scale
	if o.TextScaled then
		local b=Gui.box(o)
		local pl,pr,pt,pb=Gui.pads(o,scale,b.w,b.h)
		local w,h=b.w-pl-pr,b.h-pt-pb
		local c=o:FindFirstChildOfClass("UITextSizeConstraint")
		-- (Roblox: the constraint counts after UIScale, in screen px; measured in Studio 23/12)
		local lo,hi=(if c then c.MinTextSize else 1),(if c then c.MaxTextSize else 100)
		size=hi
		while size>lo do
			local lines=Gui.lines(s,font,size,w)
			local widest=0
			for _,l in lines do widest=math.max(widest,Gui.width(l,font,size)) end
			if widest<=w+.5 and #lines*size*o.LineHeight<=h+.5 then break end
			size-=.5
		end
		size=math.max(size,lo)
		width=w
	end
	local lines=Gui.lines(s,font,size,if o.TextWrapped or o.TextScaled then width else nil)
	local widest=0
	for _,l in lines do widest=math.max(widest,Gui.width(l,font,size)) end
	return widest,#lines*size*o.LineHeight,size,lines
end

-- ------------------------------------------------------------------ places
Gui.view={X=1292,Y=860}
-- L'encoche d'un téléphone couché : ce que l'écran a de plus que la fenêtre du jeu, de
-- chaque côté. Une feuille `ScreenInsets.None` va jusqu'au bord, les autres s'y arrêtent.
Gui.notch=0
function Gui.scaleOf(o)
	local s=1
	local p=o
	while p and raw[p] do local u=p:FindFirstChildOfClass("UIScale");if u then s*=u.Scale end p=raw[p].parent end
	return s
end
function Gui.pads(o,s,w,h)
	local p=o:FindFirstChildOfClass("UIPadding")
	if not p then return 0,0,0,0 end
	return p.PaddingLeft.Offset*s+p.PaddingLeft.Scale*w,p.PaddingRight.Offset*s+p.PaddingRight.Scale*w,p.PaddingTop.Offset*s+p.PaddingTop.Scale*h,p.PaddingBottom.Offset*s+p.PaddingBottom.Scale*h
end
local pads=Gui.pads
local function ordered(list,by)
	local out={}
	for i,c in list do if OBJECT[raw[c].class] and c.Visible then table.insert(out,{c=c,i=i}) end end
	table.sort(out,function(a,b)
		if by==E.SortOrder.LayoutOrder then if a.c.LayoutOrder~=b.c.LayoutOrder then return a.c.LayoutOrder<b.c.LayoutOrder end
		else if a.c.Name~=b.c.Name then return a.c.Name<b.c.Name end end
		return a.i<b.i
	end)
	return out
end
-- The size of an object whose parent's room is pw x ph at scale s (its own UIScale
-- not in s), before its place.
local function measure(o,pw,ph,s)
	local u=o:FindFirstChildOfClass("UIScale");local own=if u then u.Scale else 1
	local z=o.Size
	local w,h=(pw*z.X.Scale+z.X.Offset*s)*own,(ph*z.Y.Scale+z.Y.Offset*s)*own
	local auto=o.AutomaticSize
	if auto~=E.AutomaticSize.None then
		local ax=auto==E.AutomaticSize.X or auto==E.AutomaticSize.XY
		local ay=auto==E.AutomaticSize.Y or auto==E.AutomaticSize.XY
		local l,r,t,b=pads(o,s*own,w,h)
		local cw,ch=0,0
		if TEXT[raw[o].class] then
			if not o.TextScaled then cw,ch=Gui.textSize(o,if o.TextWrapped and not ax then w-l-r else nil,s*own) end
		end
		local list=o:FindFirstChildOfClass("UIListLayout")
		if list then
			local across,n=0,0
			local pad=0
			local vertical=list.FillDirection==E.FillDirection.Vertical
			for _,e in ordered(raw[o].children,list.SortOrder) do
				local kw,kh=measure(e.c,math.max(0,w-l-r),math.max(0,h-t-b),s*own)
				if vertical then across=math.max(across,kw);pad+=kh else across=math.max(across,kh);pad+=kw end
				n+=1
			end
			pad+=math.max(0,n-1)*list.Padding.Offset*s*own
			if vertical then cw=math.max(cw,across);ch=math.max(ch,pad) else cw=math.max(cw,pad);ch=math.max(ch,across) end
		else
			for _,c in raw[o].children do
				if OBJECT[raw[c].class] and c.Visible then
					local kw,kh=measure(c,math.max(0,w-l-r),math.max(0,h-t-b),s*own)
					cw=math.max(cw,c.Position.X.Offset*s*own-c.AnchorPoint.X*kw+kw);ch=math.max(ch,c.Position.Y.Offset*s*own-c.AnchorPoint.Y*kh+kh)
				end
			end
		end
		if ax then w=math.max(w,cw+l+r) end
		if ay then h=math.max(h,ch+t+b) end
	end
	local lim=o:FindFirstChildOfClass("UISizeConstraint")
	if lim then w=math.clamp(w,lim.MinSize.X*s*own,math.max(lim.MinSize.X*s*own,lim.MaxSize.X*s*own));h=math.clamp(h,lim.MinSize.Y*s*own,math.max(lim.MinSize.Y*s*own,lim.MaxSize.Y*s*own)) end
	local ratio=o:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ratio then
		local k=ratio.AspectRatio
		if ratio.AspectType==E.AspectType.ScaleWithParentSize then if ratio.DominantAxis==E.DominantAxis.Width then w=math.min(pw,ph*k);h=w/k else h=math.min(ph,pw/k);w=h*k end
		elseif w>h*k then w=h*k else h=w/k end
	end
	return w,h,s*own
end
function Gui.onGlass(root):boolean return raw[root].class=="ScreenGui" and root.ScreenInsets==E.ScreenInsets.None end
-- What an object leaves to its children, once it is placed: x, y, w, h (its padding off, its canvas in).
local function room(o,b)
	local x,y,w,h,s=b.x,b.y,b.w,b.h,b.s
	local class=raw[o].class
	if OBJECT[class] then local l,r,t,d=pads(o,s,w,h);x+=l;y+=t;w-=l+r;h-=t+d end
	if class=="ScrollingFrame" then
		local cs=o.CanvasSize
		local fullW,fullH=w,h
		w=math.max(w,fullW*cs.X.Scale+cs.X.Offset*s);h=math.max(h,fullH*cs.Y.Scale+cs.Y.Offset*s)
		x-=o.CanvasPosition.X;y-=o.CanvasPosition.Y
		b.canvas={w=w,h=h}
	end
	return x,y,w,h
end
-- (27/12) The children of one object, once it is placed: all of them, when a list or a grid sets them out or `only` is nil; else that
-- one alone. A page is asked for one place at a time, sixty times a second: it is no longer laid out whole for each.
local function open(out,o,only)
	local b=out[o]
	if b.open then return end
	local s=b.s
	local list=o:FindFirstChildOfClass("UIListLayout")
	local grid=if list then nil else o:FindFirstChildOfClass("UIGridLayout")
	local cx,cy,cw,ch=room(o,b)
	local function put(c,x,y,w,h,k) out[c]={x=x,y=y,w=w,h=h,s=k} end
	if list then
		b.open=true
		local vertical=list.FillDirection==E.FillDirection.Vertical
		local kids,total={},0
		for _,e in ordered(raw[o].children,list.SortOrder) do
			local kw,kh,ks=measure(e.c,cw,ch,s)
			table.insert(kids,{c=e.c,w=kw,h=kh,s=ks});total+=if vertical then kh else kw
		end
		local pad=list.Padding.Offset*s+list.Padding.Scale*(if vertical then ch else cw)
		total+=math.max(0,#kids-1)*pad
		do
			local across=0
			for _,k in kids do across=math.max(across,if vertical then k.w else k.h) end
			put(list,cx,cy,if vertical then across else total,if vertical then total else across,s)
		end
		local HA,VA=list.HorizontalAlignment,list.VerticalAlignment
		local at=if vertical then (if VA==E.VerticalAlignment.Center then (ch-total)/2 elseif VA==E.VerticalAlignment.Bottom then ch-total else 0)
			else (if HA==E.HorizontalAlignment.Center then (cw-total)/2 elseif HA==E.HorizontalAlignment.Right then cw-total else 0)
		for _,k in kids do
			local kx,ky
			if vertical then kx=if HA==E.HorizontalAlignment.Center then (cw-k.w)/2 elseif HA==E.HorizontalAlignment.Right then cw-k.w else 0;ky=at;at+=k.h+pad
			else ky=if VA==E.VerticalAlignment.Center then (ch-k.h)/2 elseif VA==E.VerticalAlignment.Bottom then ch-k.h else 0;kx=at;at+=k.w+pad end
			put(k.c,cx+kx,cy+ky,k.w,k.h,k.s)
		end
		for _,c in raw[o].children do if OBJECT[raw[c].class] and not out[c] then put(c,cx,cy,0,0,s) end end
		return
	elseif grid then
		b.open=true
		local gw,gh=grid.CellSize.X.Scale*cw+grid.CellSize.X.Offset*s,grid.CellSize.Y.Scale*ch+grid.CellSize.Y.Offset*s
		local px,py=grid.CellPadding.X.Scale*cw+grid.CellPadding.X.Offset*s,grid.CellPadding.Y.Scale*ch+grid.CellPadding.Y.Offset*s
		local per=math.max(1,math.floor((cw+px)/(gw+px)+1e-4))
		if grid.FillDirectionMaxCells>0 then per=math.min(per,grid.FillDirectionMaxCells) end
		local kids=ordered(raw[o].children,grid.SortOrder)
		local used=math.min(per,#kids)*(gw+px)-px
		local x0=if grid.HorizontalAlignment==E.HorizontalAlignment.Center then (cw-used)/2 elseif grid.HorizontalAlignment==E.HorizontalAlignment.Right then cw-used else 0
		for i,e in kids do put(e.c,cx+x0+((i-1)%per)*(gw+px),cy+math.floor((i-1)/per)*(gh+py),gw,gh,s) end
		put(grid,cx,cy,math.max(0,used),math.max(0,math.ceil(#kids/per)*(gh+py)-py),s)
		return
	end
	for _,c in if only then {only} else raw[o].children do
		if OBJECT[raw[c].class] and not out[c] then
			local kw,kh,ks=measure(c,cw,ch,s)
			local p,a=c.Position,c.AnchorPoint
			put(c,cx+cw*p.X.Scale+p.X.Offset*s-a.X*kw,cy+ch*p.Y.Scale+p.Y.Offset*s-a.Y*kh,kw,kh,ks)
		end
	end
	if not only then b.open=true end
end
local function ground(root)
	local v=Gui.view
	local side=if Gui.onGlass(root) then Gui.notch else 0
	local u=root:FindFirstChildOfClass("UIScale")
	return {x=-side,y=0,w=v.X+2*side,h=v.Y,s=if u then u.Scale else 1}
end
-- The place of every object under `root` for a screen: {[object]={x,y,w,h,s}}.
function Gui.layout(root)
	local out={[root]=ground(root)}
	local function all(o)
		open(out,o,nil)
		for _,c in raw[o].children do if out[c] and OBJECT[raw[c].class] then all(c) end end
	end
	all(root)
	return out
end
-- The place of one object: what it stands in is placed, down to it.
local NOWHERE={x=0,y=0,w=0,h=0,s=1}
function Gui.box(o)
	local way,n={o},1
	local top=o
	while raw[top].parent and raw[raw[top].parent] and not LAYER[raw[top].class] do top=raw[top].parent;n+=1;way[n]=top end
	if not LAYER[raw[top].class] then return NOWHERE end
	local k=kept[top]
	if not k or k.version~=version or k.view~=Gui.view or k.notch~=Gui.notch then k={version=version,view=Gui.view,notch=Gui.notch,at={[top]=ground(top)}};kept[top]=k end
	local at=k.at
	if at[o] then return at[o] end
	for i=n,2,-1 do
		local c=way[i-1]
		if not at[c] then
			-- (what is not a thing on the page, a list's own content, comes with its neighbours)
			open(at,way[i],if OBJECT[raw[c].class] then c else nil)
			if not at[c] then return NOWHERE end
		end
	end
	return at[o] or NOWHERE
end

-- A page that follows its own size (a column fitted to its lines): told its sizes,
-- as Roblox does after each frame.
function Gui.settle(root)
	for _,d in root:GetDescendants() do
		for _,k in {"AbsoluteContentSize","AbsoluteSize","TextBounds"} do
			local s=raw[d] and raw[d].changed[k];if s then pcall(function() s:Fire() end) end
		end
	end
end

-- ------------------------------------------------------------------ out
local function c3(c) return {math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)} end
-- The tree to draw, in the order Roblox draws it.
function Gui.dump(root)
	local places=Gui.layout(root)
	local sibling=root.ZIndexBehavior~=E.ZIndexBehavior.Global
	local function one(o)
		local r=raw[o]
		local b=places[o]
		if not b or not o.Visible then return nil end
		local n={name=o.Name,class=r.class,x=b.x,y=b.y,w=b.w,h=b.h,rot=o.Rotation,clip=o.ClipsDescendants,z=o.ZIndex,bg=c3(o.BackgroundColor3),bga=1-o.BackgroundTransparency,kids={}}
		local corner=o:FindFirstChildOfClass("UICorner")
		if corner then n.radius=math.min(corner.CornerRadius.Scale*math.min(b.w,b.h)+corner.CornerRadius.Offset*b.s,math.min(b.w,b.h)/2) end
		n.strokes={}
		for _,c in r.children do
			local cl=raw[c].class
			if cl=="UIStroke" and c.Enabled and c.Transparency<1 and c.Thickness>0 then table.insert(n.strokes,{c=c3(c.Color),a=1-c.Transparency,t=c.Thickness*b.s,border=c.ApplyStrokeMode==E.ApplyStrokeMode.Border or not TEXT[r.class]})
			elseif cl=="UIGradient" and c.Enabled then
				local ks={}
				for _,k in c.Color.Keypoints do table.insert(ks,{k.Time,c3(k.Value)}) end
				local ts={}
				for _,k in c.Transparency.Keypoints do table.insert(ts,{k.Time,1-k.Value}) end
				n.gradient={c=ks,a=ts,rot=c.Rotation,off={c.Offset.X,c.Offset.Y}}
			end
		end
		if TEXT[r.class] then
			local l,rr,t,bb=pads(o,b.s,b.w,b.h)
			local w,h,size,lines=Gui.textSize(o,b.w-l-rr,b.s)
			local hint=r.class=="TextBox" and o.Text==""
			n.text={lines=lines,size=size,font=Gui.fontOf(o),c=c3(if hint then o.PlaceholderColor3 else o.TextColor3),a=1-o.TextTransparency,ax=o.TextXAlignment.Name,ay=o.TextYAlignment.Name,l=l,r=rr,t=t,b=bb,w=w,h=h,lh=o.LineHeight,
				rich=if o.RichText then o.Text else nil}
			-- (la vieille police penchée : Client/InkSkin la remplace partout où il passe)
			n.text.old=not r.props.FontFace and o.Font==E.Font.Bangers or nil
			if o.TextStrokeTransparency<1 then table.insert(n.strokes,{c=c3(o.TextStrokeColor3),a=1-o.TextStrokeTransparency,t=1,border=false}) end
		elseif r.class=="ImageLabel" or r.class=="ImageButton" then
			-- (26/12) une image faite en mémoire (Client/Ink) : son numéro, écrite à côté par apercu.luau
			local made=r.props.ImageContent
			n.image={id=if type(made)=="table" and made.made then "mem:"..made.made.id else o.Image,c=c3(o.ImageColor3),a=1-o.ImageTransparency,mode=o.ScaleType.Name,slice={o.SliceCenter.Min.X,o.SliceCenter.Min.Y,o.SliceCenter.Max.X,o.SliceCenter.Max.Y},ss=o.SliceScale*b.s,
				tile={o.TileSize.X.Offset*b.s+o.TileSize.X.Scale*b.w,o.TileSize.Y.Offset*b.s+o.TileSize.Y.Scale*b.h},rect={o.ImageRectOffset.X,o.ImageRectOffset.Y,o.ImageRectSize.X,o.ImageRectSize.Y}}
		elseif r.class=="ViewportFrame" then
			-- (27/12) ses copies noires, son trait (Client/InkBody), ne sont pas d'autres corps : elles ne se dessinent pas ici
			n.viewport=o.Name~="Line" or nil
			-- (26/12) un corps qui arrive ou s'en va
			n.efface=o.ImageTransparency
			-- (26/12) la tête filmée du combat (Client/FaceCam) : ses pièces et sa caméra, pour la voir où elle est vraiment
			local lens=o.CurrentCamera
			if (o.Name=="FaceCam" or o.Name=="Him" or o.Name=="Piece") and lens then
				n.world={cam={lens.CFrame:GetComponents()},fov=lens.FieldOfView,parts={}}
				for _,d in o:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency<1 then table.insert(n.world.parts,{cf={d.CFrame:GetComponents()},s={d.Size.X,d.Size.Y,d.Size.Z},c=c3(d.Color)}) end
				end
			end
		elseif r.class=="CanvasGroup" then n.group=1-o.GroupTransparency
		elseif r.class=="ScrollingFrame" and b.canvas then n.scroll={th=o.ScrollBarThickness,ch=b.canvas.h,cw=b.canvas.w,at=o.CanvasPosition.Y,c=c3(o.ScrollBarImageColor3),a=1-o.ScrollBarImageTransparency} end
		local kids={}
		for i,c in r.children do if OBJECT[raw[c].class] then table.insert(kids,{c=c,i=i,z=if sibling then c.ZIndex else 0}) end end
		table.sort(kids,function(a,bk) if a.z~=bk.z then return a.z<bk.z end return a.i<bk.i end)
		for _,k in kids do local d=one(k.c);if d then table.insert(n.kids,d) end end
		return n
	end
	local out={name=root.Name,order=root.DisplayOrder,global=not sibling,glass=Gui.onGlass(root),kids={}}
	local kids={}
	for i,c in raw[root].children do if OBJECT[raw[c].class] then table.insert(kids,{c=c,i=i,z=if sibling then c.ZIndex else 0}) end end
	table.sort(kids,function(a,b) if a.z~=b.z then return a.z<b.z end return a.i<b.i end)
	for _,k in kids do local d=one(k.c);if d then table.insert(out.kids,d) end end
	return out
end
return Gui
