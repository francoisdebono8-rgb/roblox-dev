-- (DESIGN 25/12, audit UI, screen 12) The dressing room, after the audit (Client/PageKit). His own
-- ninja stands on the left in a courtyard kept for trying on (Client/UiSets, modelled in
-- Blender, far above the map). Nothing is laid over it (François: « on a encore les cadres ia »):
-- what he can wear stands on a wooden shelf in the same court, little figures of himself, each
-- in the look or the pose it stands for (Client/Things); the price is written on the shelf's
-- lip, the belt's knot hangs there, and the action is a lacquered sign under the last board.
--   Three families, OUTFIT, EXPRESSION, IDENTITY, then the kinds of looks in it, in words.
--   Looking and buying are apart: what he owns comes first, with no price near it; what he can
--   still get says where once he looks at it; what is not on sale yet is not on the shelf.
--   A look chosen is tried on the real model: a pose plays its gesture once on his body and
--   holds its last frame (a second choice interrupts the first), an outfit dresses him.
--   Nothing is worn until WEAR, and the knot ties only once the game has said yes; leaving
--   without it, he is as he was.
--   The victory pose and the emote are two slots, each with its own knot.
-- Every decision is the server's (EquipItem, as Client/ShopPanel); prices and states come from
-- Shared/Shop. The pieces of the body are Client/StylePreview's and Client/OutfitDress's; the
-- gestures are the ANIMATEUR's clips (Client/AuthoredMotion). Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Config=require(Shared.Config)
local K=require(script.Parent.PageKit)
local C=K.C
local Preview=require(script.Parent.StylePreview)
local Actor=require(script.Parent.PageActor)
local Sets=require(script.Parent.UiSets)
local Move=require(script.Parent.MovePreview)
local Authored=Move.Authored
local Things=require(script.Parent.Things)
local Menu=require(script.Parent.PageMenu)
local okP,ShopPanel=pcall(function() return require(script.Parent.ShopPanel) end)
if not okP then ShopPanel=nil end

local D={}
D.__index=D
D.ORIGIN=Vector3.new(0,4600,900)
D.FOV=30
D.FAMILIES={
	{id="outfit",name="Outfit",slots={"set","top","bottom","arms","feet","headband","mask","cape","back","hair","hairColor"}},
	{id="expression",name="Expression",slots={"victory","emote","aura","chakra"}},
	{id="identity",name="Identity",slots={"title","frame"}},
}
-- the shelf (tools/design/ui_sets/props.py): its boards' heights, its columns
D.TIER={7.7,4.8,1.9}
D.COLS=3
D.WIDE=7.6
D.DOLL=.315 -- a figure's size on a shelf of scale 1
D.NEEDS={"UiCourt","UiShelf","UiSign","UiKnotTied","UiKnotPoint","UiEma","UiEmaDark"}
D.GESTURE={victory=true,emote=true}
-- the earned auras' glow (as the shop's, Client/ShopPanel.EARNED_GLOW)
D.GLOW={AuraEmber=Color3.fromRGB(255,120,40),AuraStorm=Color3.fromRGB(110,150,255),AuraLegend=Color3.fromRGB(232,185,96)}
-- how long the game has to say yes before the room says it did not (s)
D.PATIENCE=4

-- ------------------------------------------------------------------ pure
-- A look's place in the room: "yours" (base, owned, worn), "get" (sold now, or
-- earned with a way), "later" (not on sale yet).
function D.group(state)
	local k=state and state.kind
	if k=="equipped" or k=="owned" then return "yours" end
	if k=="ryo" or k=="robux" or k=="earn" then return "get" end
	return "later"
end
-- (pure) The looks of a slot, by group, in the catalogue's order.
function D.sort(slot,style,ryo,products)
	local out={yours={},get={},later={}}
	for _,item in Shop.inSlot(slot) do
		local state=Shop.state(style,item,ryo,products)
		table.insert(out[D.group(state)],{item=item,state=state})
	end
	return out
end
-- (pure) Where a look he does not own is got, in a few words (no price over a
-- look he owns: this is never called for one).
function D.where(state)
	if not state then return "" end
	if state.kind=="ryo" then return string.format("Market · %s Ryō",ShopPanel and ShopPanel.amount and ShopPanel.amount(state.price) or tostring(state.price)) end
	if state.kind=="robux" then return "Shop · Robux" end
	if state.kind=="earn" then return state.how or "Earn it in duels" end
	return "Not on sale yet"
end
-- (pure) The words of the action for a look tried: what WEAR says, or why not.
function D.action(entry)
	if not entry then return nil,"Choose a look to try it on." end
	local k=entry.state.kind
	if k=="equipped" then return nil,"You wear it." end
	if k=="owned" then return "Wear it",nil end
	return nil,D.where(entry.state)
end
-- (pure) Where the camera's focus stands so the body sits at `f` of the
-- screen's width (body at `at`, camera `dist` before it, `aspect` wide).
function D.focus(at:Vector3,dist:number,aspect:number,f:number,fov:number):Vector3
	local hw=dist*math.tan(math.rad(fov)/2)*aspect
	return at-Vector3.new((.5-f)*2*hw,0,0)
end
-- (pure) A slot's family.
function D.familyOf(slot)
	for _,f in D.FAMILIES do if table.find(f.slots,slot) then return f.id end end
	return nil
end

-- ------------------------------------------------------------------ the set
-- The court (Client/UiSets, modelled in Blender): the deck he stands on, the clothes stand
-- beside him, a stone lantern, the wall and the trees behind; a warm key, a soft fill.
D.COURT=Vector3.new(-1.9,0,1.2) -- the set's origin from his feet
local function lamp(folder,name,at,class,props)
	local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
	p.Transparency=1;p.Size=Vector3.one*.2;p.CFrame=at;p.Parent=folder
	local l=Instance.new(class);for k,v in props do (l::any)[k]=v end;l.Parent=p
end
function D:buildSet()
	if not self.set then
		local folder=Instance.new("Folder");folder.Name="NinjaDuelDressingRoom";folder.Parent=workspace
		self.set=folder
		local O=D.ORIGIN
		lamp(folder,"Key",CFrame.lookAt(O+Vector3.new(7,9,-10),O+Vector3.new(0,3,0)),"SpotLight",{Brightness=1.6,Range=30,Angle=50,Color=Color3.fromRGB(255,232,200),Shadows=false,Face=Enum.NormalId.Front})
		lamp(folder,"Fill",CFrame.new(O+Vector3.new(-5,3.5,-7)),"PointLight",{Brightness=.5,Range=16,Color=Color3.fromRGB(196,214,232),Shadows=false})
		self.actor=Actor.new(folder,CFrame.new(O))
	end
	if not self.court then self.court=Sets.stand("UiCourt",self.set,CFrame.new(D.ORIGIN+D.COURT)) end
	return self.court~=nil
end

-- ------------------------------------------------------------------ the body (Client/PageActor)
function D:dress(ids,paint,done)
	self.actor:dress(ids,paint,function(copy)
		self.model=copy
		self:decorate()
		if done then done(copy) end
	end)
end
function D:play(clip) self.actor:play({clip}) end
function D:still() self.actor:still() end

-- ------------------------------------------------------------------ decoration
-- What a title, a frame, an aura or a chakra tried shows on the body.
function D:decorate()
	local m=self.model
	if not m then return end
	local shown=self.look or {}
	local head=m:FindFirstChild("Head")
	local old=m:FindFirstChild("DressingTitle");if old then old:Destroy() end
	local title=shown.title and Shop.item(shown.title)
	if head and title and not title.none then
		local bb=K.make("BillboardGui",m,{Name="DressingTitle",Adornee=head,Size=UDim2.fromOffset(260,40),StudsOffsetWorldSpace=Vector3.new(0,2.6,0),AlwaysOnTop=true,LightInfluence=0})
		local t=K.text(bb,title.name,"title",C.gain,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,TextSize=22})
		K.make("UIStroke",t,{Color=C.ink3,Thickness=3})
	end
	local hl=m:FindFirstChild("DressingAura");if hl then hl:Destroy() end
	local aura=shown.aura and Shop.item(shown.aura)
	if aura and not aura.none then
		local c=(aura.colors and typeof(aura.colors.Aura)=="Color3" and aura.colors.Aura) or D.GLOW[aura.id] or C.gain
		K.make("Highlight",m,{Name="DressingAura",FillColor=c,FillTransparency=.88,OutlineColor=c,OutlineTransparency=.15,DepthMode=Enum.HighlightDepthMode.Occluded})
	end
	local glow=m:FindFirstChild("DressingChakra",true);if glow then glow:Destroy() end
	local chakra=shown.chakra and Shop.item(shown.chakra)
	local torso=m:FindFirstChild("UpperTorso")
	if chakra and torso and chakra.colors and typeof(chakra.colors.Chakra)=="Color3" then
		K.make("PointLight",torso,{Name="DressingChakra",Color=chakra.colors.Chakra,Brightness=2.4,Range=7,Shadows=false})
	end
end

-- ------------------------------------------------------------------ the page
function D.new(gui,send,actions)
	local self=setmetatable({send=send,actions=actions or {},family="outfit",look={},cells={},open=false,share=.43,page=1,kept={}},D)
	local root=K.make("Frame",gui,{Name="Dressing4",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=60})
	self.root=root
	self.cover=K.make("Frame",gui,{Name="DressingCover",BackgroundColor3=C.ink3,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=90})
	-- where the figures and the sign are pressed: over them, unseen
	self.press_=K.make("Frame",root,{Name="Touch",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=61})
	local g=K.make("Frame",root,{Name="Words",BackgroundTransparency=1,ZIndex=62})
	self.words=g;self.scale=K.scaled(g)
	-- a soft shade behind the words up there, nothing round it
	local shade=K.make("Frame",K.glassOf(gui),{Name="Dressing4",BackgroundColor3=C.ink3,BorderSizePixel=0,Size=UDim2.new(1,0,0,230),Visible=false})
	self.shade=shade
	K.make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(.6,.55),NumberSequenceKeypoint.new(1,1)})})
	local function lined(t) K.make("UIStroke",t,{Color=C.ink3,Thickness=2.5,Transparency=.1});return t end
	self.lined=lined
	local side=K.make("Frame",g,{Name="Side",BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-40,0,22),Size=UDim2.fromOffset(560,170),ZIndex=62})
	self.side=side
	lined(K.text(side,"Dressing room","title",C.rice,{Size=UDim2.new(1,-90,0,50),ZIndex=62}))
	local _,bw=K.word(side,"Back",function() self:close() end,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,4),Size=UDim2.fromOffset(70,44),ZIndex=64});bw.TextXAlignment=Enum.TextXAlignment.Right
	-- his Ryō and where they are spent, on the other side, away from the looks
	local wallet=K.make("Frame",g,{BackgroundTransparency=1,Position=UDim2.fromOffset(40,30),Size=UDim2.fromOffset(420,34),ZIndex=62})
	K.make("UIListLayout",wallet,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,22),SortOrder=Enum.SortOrder.LayoutOrder})
	self.ryo=lined(K.text(wallet,"0 Ryō","action",C.gain,{Size=UDim2.fromOffset(10,34),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=1,ZIndex=62}))
	for i,w in {{"Market","market",66},{"Shop","shop",44}} do
		local b,t=K.word(wallet,w[1],function() if self.actions[w[2]] then self.actions[w[2]]() end end,{Size=UDim2.fromOffset(w[3],34),LayoutOrder=1+i,ZIndex=62});t.TextSize=19;t.TextXAlignment=Enum.TextXAlignment.Left
	end
	-- the families, the belt's end under the one he is in; under them, its kinds of looks
	local tabs=K.make("Frame",side,{Name="Families",BackgroundTransparency=1,Position=UDim2.fromOffset(-14,54),Size=UDim2.new(1,0,0,46),ZIndex=62})
	K.make("UIListLayout",tabs,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
	self.tabMarker=K.marker(side,{ZIndex=61},"x")
	self.tabs={}
	for i,f in D.FAMILIES do
		local b=K.make("TextButton",tabs,{Name=f.id,AutoButtonColor=false,BackgroundTransparency=1,Text="",Selectable=true,Size=UDim2.fromOffset(10,46),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=i,ZIndex=62})
		K.pad(b,14,0)
		lined(K.text(b,f.name,"action",C.rice,{Size=UDim2.fromOffset(10,42),AutomaticSize=Enum.AutomaticSize.X,ZIndex=63}))
		K.press(b)
		b.Activated:Connect(function() self:setFamily(f.id) end)
		self.tabs[f.id]=b
	end
	self.kinds=K.make("ScrollingFrame",side,{Name="Kinds",ScrollBarImageTransparency=1,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),Position=UDim2.fromOffset(0,112),Size=UDim2.new(1,0,0,40),ZIndex=62})
	K.make("UIListLayout",self.kinds,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,20),SortOrder=Enum.SortOrder.LayoutOrder})
	-- what he looks at, under his feet
	local cap=K.make("Frame",g,{Name="Caption",BackgroundTransparency=1,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,40,1,-24),Size=UDim2.fromOffset(560,78),ZIndex=62})
	self.caption=cap
	self.lookName=lined(K.text(cap,"","title",C.rice,{Size=UDim2.new(1,0,0,42),TextSize=34,ZIndex=62}))
	self.status=lined(K.text(cap,"","strong",C.rice,{Position=UDim2.fromOffset(0,44),Size=UDim2.new(1,0,0,30),TextSize=20,ZIndex=62}))
	-- the shelf's other pages
	self.turnWord=K.word(g,"More",function() self:turnPage(1) end,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-40,1,-24),Size=UDim2.fromOffset(130,40),ZIndex=64})
	self.turnText=self.turnWord:FindFirstChildOfClass("TextLabel");self.turnText.TextXAlignment=Enum.TextXAlignment.Right
	self.wearTouch=self:touch(function() self:wear() end)
	task.spawn(function()
		local p=Players.LocalPlayer
		local ok,im=pcall(function() return Players:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then self.headshot=im end
	end)
	-- the turn: drag on the court, or the right stick
	UIS.InputBegan:Connect(function(input,processed)
		if not self.open then return end
		local kc=input.KeyCode
		if kc==Enum.KeyCode.Escape or kc==Enum.KeyCode.ButtonB then self:close();return end
		if processed then return end
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			local x=input.Position.X
			local cam=workspace.CurrentCamera
			if cam and x<cam.ViewportSize.X*(1-self.share) then self.dragging=input.Position.X;self.actor.want=nil end
		elseif kc==Enum.KeyCode.Q or kc==Enum.KeyCode.ButtonL1 then self:turnFamily(-1)
		elseif kc==Enum.KeyCode.E or kc==Enum.KeyCode.ButtonR1 then self:turnFamily(1)
		elseif kc==Enum.KeyCode.Right or kc==Enum.KeyCode.Left then self:step_(if kc==Enum.KeyCode.Right then 1 else -1)
		elseif kc==Enum.KeyCode.Return or kc==Enum.KeyCode.ButtonX then self:wear() end
	end)
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if self.open then self:layout();self:draw();self:say() end end) end)
	UIS.InputChanged:Connect(function(input)
		if not (self.open and self.dragging) then return end
		if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
			self.actor.angle=(self.actor.angle+(input.Position.X-self.dragging)*.5)%360
			self.dragging=input.Position.X
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then self.dragging=nil end
	end)
	return self
end
function D:touch(act)
	local b=K.make("TextButton",self.press_,{AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=false,Visible=false,ZIndex=61})
	b.Activated:Connect(act)
	return b
end

-- ------------------------------------------------------------------ the shelf
-- (pure) The looks a shelf shows: his, then what can be got; nothing that is not on sale.
function D.shelved(sorted)
	local out={}
	for _,g in {"yours","get"} do for _,e in sorted[g] do table.insert(out,e) end end
	return out
end
-- (pure) A family's kinds that have something to show.
function D.kindsOf(family,style,ryo,products)
	local out={}
	for _,f in D.FAMILIES do
		if f.id==family then for _,slot in f.slots do if #D.shelved(D.sort(slot,style,ryo,products))>0 then table.insert(out,slot) end end end
	end
	return out
end
-- (pure) The kind a family opens on: the first with a choice in it.
function D.opens(kinds,style,ryo,products)
	for _,slot in kinds do if #D.shelved(D.sort(slot,style,ryo,products))>2 then return slot end end
	return kinds[1]
end
-- (pure) The i-th place of a shelf: its board (1 the highest) and its column.
function D.place(i:number,rows:number):(number,number) return (i-1)//D.COLS%rows+1,(i-1)%D.COLS+1 end
function D:rows() return if self.phone then 2 else 3 end
function D:buildShelf()
	if self.shelf then self.shelf:gone();self.shelf=nil end
	if self.sign then self.sign:gone();self.sign=nil end
	self.shelf=Things.new("UiShelf",self.set)
	self.sign=Things.new("UiSign",self.set)
	if not (self.shelf and self.sign) then return end
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	local depth=(D.ORIGIN.Z+1.6)-cam.CFrame.Position.Z
	local px=Things.stud(cam,depth)
	local floor=D.ORIGIN.Y
	local size,at
	if self.phone then
		-- its two high boards, near: the third is under the picture
		size=math.min(.74*v.Y/(7.0*px),.52*v.X/(9.2*px))
		local p=Things.put(cam,1-(4.75*size*px)/v.X,.96,depth)
		at=Vector3.new(p.X,p.Y-(D.TIER[2]-.75)*size,p.Z)
	else
		size=math.min(.605*v.Y/(10.8*px),.43*v.X/(9.2*px))
		at=Vector3.new(Things.put(cam,1-(4.75*size*px)/v.X-.012,.5,depth).X,floor,D.ORIGIN.Z+1.6)
	end
	self.shelfAt,self.shelfSize=at,size
	self.shelf:at(CFrame.new(at),size)
	self.lips={}
	for t=1,3 do
		self.lips[t]=self.shelf:face("Lip"..t,D.WIDE,.56,Vector3.new(0,D.TIER[t]-.38,-1.16))
	end
	local s=self.sign:face("Action",3.3,.8,Vector3.new(0,-.96,-.2))
	self.wearWords=K.text(s,"Wear it","title",C.rice,{Size=UDim2.fromScale(1,1),TextSize=44,TextXAlignment=Enum.TextXAlignment.Center})
	if self.phone then
		self.sign:at(CFrame.new(Things.put(cam,.30,.80,depth-3)),size*.62)
	else
		self.sign:at(CFrame.new(at+Vector3.new(0,(D.TIER[3]-.62)*size,-1.0*size)),size*.80)
	end
	self.shelf:step(0);self.sign:step(0)
	self.sign.folder.Parent=nil
	local a,b=self.sign:rect(cam)
	self.wearTouch.Position=UDim2.fromOffset(a.X,a.Y);self.wearTouch.Size=UDim2.fromOffset(b.X-a.X,b.Y-a.Y)
end
function D:stepThings()
	local now=os.clock()
	for _,c in self.cells do if c.knot then c.knot:step(now) end end
	if self.sign then self.sign:step(now) end
end
function D:clearShelf()
	self.filling=(self.filling or 0)+1
	for _,c in self.cells do
		if c.model then c.model:Destroy() end
		if c.board then c.board:gone() end
		if c.knot then c.knot:gone() end
		if c.words then c.words:Destroy() end
		c.touch:Destroy()
	end
	self.cells={}
end
-- Where a place's figure stands.
function D:spot(i)
	local row,col=D.place(i,self:rows())
	local s=self.shelfSize
	return self.shelfAt+Vector3.new(-(col-2)*(D.WIDE/D.COLS)*s,D.TIER[row]*s,-.1*s),row,col
end
-- A figure of him in these clothes, in this pose, standing there.
function D:figure(cell,ids,paint,clip,turn)
	local mine=self.filling
	local maker=Actor.new(self.set,CFrame.new(cell.at))
	maker:dress(ids,paint,function(copy)
		if self.filling~=mine or not self.open then copy:Destroy();return end
		maker.frame=nil
		copy.Name="Figure"
		self:stand(cell,copy,clip,turn)
	end)
end
function D:stand(cell,copy,clip,turn)
	local s=D.DOLL*self.shelfSize
	for _,d in copy:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored=true;d.CanQuery=false elseif d:IsA("BillboardGui") or d:IsA("Highlight") or d:IsA("Light") then d:Destroy() end
	end
	copy.Parent=self.set
	pcall(function() copy:ScaleTo(copy:GetScale()*s) end)
	local root=copy:FindFirstChild("HumanoidRootPart")
	if not root then copy:Destroy();return end
	local f={model=copy,root=root,order=Move.links(copy)}
	f.home=CFrame.new(cell.at+Vector3.new(0,Actor.HEIGHT*s,0))*CFrame.Angles(0,math.rad(turn or 14),0)
	local T={}
	if clip and Authored and Authored.has(clip) then
		for name,cf in Authored.sample(clip,Actor.peak(clip)) or {} do T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation else cf.Rotation+cf.Position*s end
	end
	Move.place(f,T)
	-- his feet on the board, whatever the pose
	local low=math.huge
	for _,p in copy:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency<1 then
			local h=p.Size/2;local c=p.CFrame
			low=math.min(low,c.Position.Y-math.abs(c.RightVector.Y)*h.X-math.abs(c.UpVector.Y)*h.Y-math.abs(c.LookVector.Y)*h.Z)
		end
	end
	if low<math.huge then f.home+=Vector3.new(0,cell.at.Y-low,0);Move.place(f,T) end
	cell.model=copy;cell.f=f;cell.T=T
end
-- What stands for a look: a figure of him wearing or doing it; for a title or a frame, a board.
function D:show(cell,entry,slot)
	local item=entry.item
	local t0=os.clock()
	while not self.model and self.open and os.clock()-t0<4 do task.wait(.05) end
	if slot=="title" or slot=="frame" then
		local s=self.shelfSize
		local board=Things.new(if D.group(entry.state)=="yours" then "UiEma" else "UiEmaDark",self.set)
		if not board then return end
		board:at(CFrame.new(cell.at+Vector3.new(0,2.42*.62*s,0)),.62*s)
		local ink=if D.group(entry.state)=="yours" then C.ink else C.gain
		local f=board:face("Look",2.9,1.5,Vector3.new(0,-1.42,-.2))
		if slot=="title" then
			local t=K.text(f,if item.none then "No title" else Menu.words(item.name),"title",ink,{Size=UDim2.fromScale(1,1),TextWrapped=true,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Center})
			K.make("UITextSizeConstraint",t,{MaxTextSize=46,MinTextSize=20})
		else
			local c=item.colors and typeof(item.colors.Frame)=="Color3" and item.colors.Frame or C.ink
			local face=K.make("ImageLabel",f,{BackgroundColor3=c,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(136,136),Image=self.headshot or ""})
			K.make("UIStroke",face,{Color=c,Thickness=11})
		end
		board:step(0);cell.board=board
		return
	end
	if D.GESTURE[slot] then
		-- (the same clothes on every one: his own body, copied)
		if self.model then self:stand(cell,self.model:Clone(),item.clip,if item.clip=="Victory.Bow" then 58 else 14) end
		return
	end
	if slot=="aura" or slot=="chakra" then
		if not self.model then return end
		self:stand(cell,self.model:Clone(),nil,14)
		local c=if slot=="aura" then (item.colors and typeof(item.colors.Aura)=="Color3" and item.colors.Aura) or D.GLOW[item.id] else item.colors and item.colors.Chakra
		if cell.model and typeof(c)=="Color3" and not item.none then
			K.make("Highlight",cell.model,{Name="Glow",FillColor=c,FillTransparency=if slot=="aura" then .8 else .92,OutlineColor=c,OutlineTransparency=0,DepthMode=Enum.HighlightDepthMode.Occluded})
		end
		return
	end
	local ids,paint=Preview.ids(self.worn or {},item.id)
	self:figure(cell,ids,if paint~=nil then paint else self.wornPaint,nil,14)
end
function D:draw()
	self:lens() -- (the places are read through it: a page drawn by the game's answer, between two frames, saw another view)
	local style=self.kits and self.kits.style
	local ryo=self.kits and self.kits.ryo or 0
	local products=Config.Shop and Config.Shop.Products or {}
	if not self.shelf then return end
	local kinds=D.kindsOf(self.family,style,ryo,products)
	if not table.find(kinds,self.slot or "") then self.slot=self.kept[self.family] or D.opens(kinds,style,ryo,products);if not table.find(kinds,self.slot or "") then self.slot=kinds[1] end;self.page=1 end
	self.kept[self.family]=self.slot
	for _,c in self.kinds:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
	for i,slot in kinds do
		local info=Shop.Slots[slot]
		local b=K.make("TextButton",self.kinds,{Name=slot,AutoButtonColor=false,BackgroundTransparency=1,Text="",Selectable=true,Size=UDim2.fromOffset(10,36),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=i,ZIndex=62})
		local on=slot==self.slot
		self.lined(K.text(b,info.name:sub(1,1)..info.name:sub(2):lower(),if on then "action" else "strong",if on then C.gain else C.rice,{Size=UDim2.fromOffset(10,34),AutomaticSize=Enum.AutomaticSize.X,TextSize=19,ZIndex=63}))
		K.press(b)
		b.Activated:Connect(function() self:setSlot(slot) end)
	end
	self:clearShelf()
	local list=D.shelved(D.sort(self.slot,style,ryo,products))
	local n=self:rows()*D.COLS
	local pages=math.max(1,math.ceil(#list/n))
	self.pages=pages
	self.page=math.clamp(self.page,1,pages)
	self.turnWord.Visible=pages>1
	self.turnText.Text=string.format("More  %d/%d",self.page,pages)
	local cam=workspace.CurrentCamera
	local cells={}
	for i=1,n do
		local entry=list[(self.page-1)*n+i]
		if not entry then break end
		local at,row,col=self:spot(i)
		local cell={at=at,item=entry.item,entry=entry,slot=self.slot,row=row,col=col}
		cell.touch=self:touch(function() self:try(entry,cell.slot) end)
		cell.touch.Visible=true;cell.touch.Selectable=true
		local s=self.shelfSize
		local w=D.WIDE/D.COLS*s
		local a=cam:WorldToViewportPoint(at+Vector3.new(w/2,2.5*s,0));local b=cam:WorldToViewportPoint(at+Vector3.new(-w/2,-.66*s,0))
		cell.touch.Position=UDim2.fromOffset(a.X,a.Y);cell.touch.Size=UDim2.fromOffset(b.X-a.X,b.Y-a.Y)
		-- the lip: what it costs, never over a look he has
		if D.group(entry.state)~="yours" then
			local words=if entry.state.kind=="ryo" then (string.gsub(D.where(entry.state),"^Market · ","")) elseif entry.state.kind=="robux" then "Robux" else "To earn"
			local lip=self.lips[row]
			cell.words=K.text(lip,words,"action",C.gain,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale((col-.5)/D.COLS,.5),Size=UDim2.fromScale(1/D.COLS,1),TextSize=36,TextXAlignment=Enum.TextXAlignment.Center})
		end
		cells[i]=cell
	end
	self.cells=cells
	self:paintKnots()
	local mine=self.filling
	task.spawn(function()
		for _,cell in cells do
			if self.filling~=mine or not self.open then return end
			local ok,err=pcall(self.show,self,cell,cell.entry,cell.slot)
			if not ok then warn("[Dressing] figure: ",err) end
			task.wait()
		end
	end)
	task.defer(function() if self.tabs[self.family] then self.tabMarker:to(self.tabs[self.family],self.scale.Scale) end end)
end
-- The next look on the shelf, with the keys.
function D:step_(step)
	local at=0
	for i,c in self.cells do if self.trying and c.item.id==self.trying.item.id then at=i end end
	local n=#self.cells
	if n==0 then return end
	local c=self.cells[(math.max(at,if step>0 then 0 else 1)-1+step)%n+1]
	self:try(c.entry,c.slot)
end
function D:setSlot(slot)
	if self.slot==slot then return end
	self.slot=slot;self.page=1
	if not D.GESTURE[slot] then self:still() end
	self:draw()
end
function D:turnPage(step)
	if (self.pages or 1)<2 then return end
	self.page=(self.page-1+step)%self.pages+1
	self:draw()
end
-- Every knot from what the server says is worn and what is being tried.
function D:paintKnots()
	local e=self.kits and self.kits.style and self.kits.style.equipped or {}
	for _,c in self.cells do
		local id=c.item.id
		local worn=e[c.slot]==id or (e[c.slot]==nil and Shop.default(c.slot)~=nil and Shop.default(c.slot).id==id)
		local trying=self.trying and self.trying.item.id==id
		local want=if worn then "UiKnotTied" elseif trying then "UiKnotPoint" else nil
		if c.knotSet~=want then
			local before=c.knotSet
			c.knotSet=want
			if c.knot then c.knot:gone();c.knot=nil end
			if want then
				local s=self.shelfSize
				c.knot=Things.new(want,self.set)
				if c.knot then
					c.knot:at(CFrame.new(c.at+Vector3.new((if D.group(c.entry.state)=="yours" then 0 else 1.2*s),-.30*s,-1.25*s)),.52*s)
					if before or trying then c.knot:swing(12) end
				end
			end
		end
	end
end

-- A look chosen: tried on his body.
function D:try(entry,slot)
	self.trying={item=entry.item,state=entry.state,slot=slot}
	self.pending=nil
	local item=entry.item
	if D.GESTURE[slot] then
		self:play(item.clip)
		self.actor.want=if item.clip=="Victory.Bow" then 52 else 18
	elseif slot=="title" or slot=="frame" or slot=="aura" or slot=="chakra" then
		self.look[slot]=item.id
		self:decorate()
	elseif Shop.Slots[slot] and (Shop.Slots[slot].outfit or slot=="headband" or slot=="hair" or slot=="hairColor") then
		local ids,paint=Preview.ids(self.ids or {},item.id)
		self.ids=ids
		-- (a gesture he was holding would hide the clothes: he stands again)
		self:still();self.actor.want=18
		if paint~=nil then self.paint=paint end
		self:dress(ids,self.paint)
	end
	self:paintKnots()
	self:say()
end
function D:say()
	local act,why=D.action(self.trying)
	if self.sign then
		local was=self.sign.folder.Parent~=nil
		self.sign.folder.Parent=if act then self.set else nil
		if act and not was then self.sign:swing(6) end
	end
	self.wearTouch.Visible=act~=nil
	local item=self.trying and self.trying.item
	self.lookName.Text=if item then Menu.words(ShopPanel and ShopPanel.shortName and ShopPanel.shortName(item) or item.name) else ""
	if self.pending then return end
	self.status.Text=why or (if item then "Yours" else "")
	self.status.TextColor3=C.rice
end
-- WEAR: the server decides; the knot ties when it says yes.
function D:wear()
	local t=self.trying
	if not (t and t.state.kind=="owned") or self.pending then return end
	self.pending={id=t.item.id,slot=t.slot,at=os.clock()}
	self.status.Text="…";self.status.TextColor3=C.riceDim
	self.send("EquipItem",{item=t.item.id})
	local mine=self.pending
	task.delay(D.PATIENCE,function()
		if self.pending==mine then
			self.pending=nil
			self.status.Text="Not worn: the game did not answer. Try Wear again."
			self.status.TextColor3=C.gain
		end
	end)
end
function D:refresh(kits)
	if kits then self.kits=kits end
	if not self.open then return end
	self.ryo.Text=string.format("%s Ryō",ShopPanel and ShopPanel.amount and ShopPanel.amount(kits and kits.ryo or 0) or tostring(kits and kits.ryo or 0))
	local p=self.pending
	local e=kits and kits.style and kits.style.equipped or {}
	if p and e[p.slot]==p.id then
		self.pending=nil
		K.tieSound()
		if self.trying and self.trying.item.id==p.id then self.trying.state={kind="equipped"} end
		self:paintKnots()
		self:say()
		self.status.Text="Worn";self.status.TextColor3=C.rice
		-- what he goes on trying starts from what he now wears
		if Shop.Slots[p.slot] and not D.GESTURE[p.slot] then self.worn,self.wornPaint=self.ids,self.paint end
	end
end

function D:setFamily(id)
	if id==self.family and self.drawnOnce then return end
	self.family=id
	self.drawnOnce=true
	self.slot=nil
	self:still()
	self:draw()
end
function D:turnFamily(step)
	local i=1
	for n,f in D.FAMILIES do if f.id==self.family then i=n end end
	self:setFamily(D.FAMILIES[(i-1+step)%#D.FAMILIES+1].id)
end

-- ------------------------------------------------------------------ the lens
function D:lens()
	local cam=workspace.CurrentCamera
	if not cam then return end
	local view=cam.ViewportSize
	local aspect=if view.Y>0 then view.X/view.Y else 16/9
	local phone=K.isPhone(view)
	self.share=if phone then .56 else .43
	local f=(1-self.share)/2
	local at=D.ORIGIN+Vector3.new(0,3.1,0)
	local dist=if phone then 14 else 16.5
	local focus=D.focus(at,dist,aspect,f,D.FOV)
	-- (seen in Studio: left on Custom, the engine drew its own view, a bare sky, over ours)
	if cam.CameraType~=Enum.CameraType.Scriptable then self.camType=self.camType or cam.CameraType;self.camWas=self.camWas or {cam.CFrame,cam.Focus};cam.CameraType=Enum.CameraType.Scriptable end
	cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,.7,-dist),focus)
	cam.FieldOfView=D.FOV
end
function D:layout()
	local cam=workspace.CurrentCamera
	local view=cam and cam.ViewportSize or K.REF
	local k=K.scaleFor(view)
	self.scale.Scale=k
	self.phone=K.isPhone(view)
	self.words.Size=UDim2.fromOffset(view.X/k,view.Y/k)
	self.shade.Size=UDim2.new(1,0,0,math.floor((if self.phone then 170 else 230)*k+.5))
	self.side.Position=UDim2.new(1,-40,0,if self.phone then 4 else 22)
	self.side.Size=UDim2.fromOffset(math.min(560,view.X/k*.52),170)
	self:lens()
	self:clearShelf()
	self:buildShelf()
end

-- ------------------------------------------------------------------ open, close
-- A short cut through ink (the scene is ready before it), the action stays
-- possible: nothing waits for it.
function D:cut(between)
	local t=K.T.scene/2
	if K.reduced() then between();return end
	self.cover.Visible=true
	local tw=K.tween(self.cover,t,{BackgroundTransparency=0},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	-- (once: a cut taken over by another one ends too)
	local done=false
	local function mid()
		if done then return end
		done=true
		between()
		local tw2=K.tween(self.cover,t,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		local function gone() if self.cover.BackgroundTransparency>=.99 then self.cover.Visible=false end end
		if tw2 then tw2.Completed:Connect(gone) else gone() end
	end
	if tw then tw.Completed:Connect(mid) else mid() end
end
function D:open_(kits)
	if self.open or self.coming then return end
	self.kits=kits or self.kits
	-- the court is ready before the cut; late, the screen he has stays (and N closes it)
	local ready=true
	for _,n in D.NEEDS do if not Sets.ready(n) then ready=false end end
	if not ready then
		self.coming=true
		task.spawn(function()
			pcall(Sets.prepare,D.NEEDS)
			self.coming=nil
			for _,n in D.NEEDS do if not Sets.ready(n) then return end end
			self:open_(kits)
		end)
		return
	end
	self:buildSet()
	-- his body as he is now, before the cut
	local worn,paint=Preview.worn(Players.LocalPlayer.Character)
	self.ids,self.paint=worn,paint
	self.worn,self.wornPaint=worn,paint
	local e=self.kits and self.kits.style and self.kits.style.equipped or {}
	self.look={title=e.title,frame=e.frame,aura=e.aura,chakra=e.chakra}
	self.trying=nil;self.pending=nil;self.actor.angle=18
	self:dress(worn,paint)
	self:cut(function()
		self.open=true
		self.root.Visible=true;self.shade.Visible=true
		self:layout()
		pcall(function() RunService:UnbindFromRenderStep("NinjaDressingLens") end)
		RunService:BindToRenderStep("NinjaDressingLens",Enum.RenderPriority.Camera.Value+5,function()
			pcall(self.lens,self)
			pcall(self.actor.step,self.actor)
			pcall(self.stepThings,self)
		end)
		self.drawnOnce=false
		self:setFamily(self.family)
		self:refresh(self.kits)
		self:say()
	end)
end
function D:openAt(kits) self:open_(kits) end
function D:close()
	if not self.open then return end
	self.open=false
	self:cut(function()
		RunService:UnbindFromRenderStep("NinjaDressingLens")
		self.root.Visible=false;self.shade.Visible=false
		self:clearShelf()
		if self.shelf then self.shelf:gone();self.shelf=nil end
		if self.sign then self.sign:gone();self.sign=nil end
		self.actor:gone();self.model=nil
		local cam=workspace.CurrentCamera
		if cam then cam.FieldOfView=70;if self.camType then cam.CFrame=self.camWas[1];cam.Focus=self.camWas[2];cam.CameraType=self.camType;self.camType=nil;self.camWas=nil end end
		if self.onHide then pcall(self.onHide) end
	end)
end
function D:shown() return self.open end
function D:hide() self:close() end
return D
