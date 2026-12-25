-- (DESIGN 25/12, brief V2 « L'atelier du tailleur », screen 12) The dressing room: the terrace of
-- the tailor who dresses the village's fighters, over the great street (his client's own copy of
-- nothing: the street under it is the real one). His ninja stands on the left, on the board he is
-- measured on; on the right, a pattern screen where what he can wear is pinned:
--   * a cut is the real garment, alone, always at the same angle (Client/OutfitDress's pieces on
--     his own measures), what goes on the head on the tailor's head form, nothing = a bare hanger;
--   * the colours of one cut are cuttings of its cloth, on the label;
--   * a hair colour is a hank of thread, a chakra a spool, a gesture his own outline at the moment
--     that says it (no copies of him lined up any more).
-- Over them, the kinds of looks are the tailor's patterns, cut in felt: a shape each, no list of
-- words; the name of the one he is in is written once.
-- The label sewn under them says one thing at a time, in one place: the name, whether he only
-- tries it, wears it or must buy it, and the one action. The red running stitch marks what he
-- looks at (it mends the sleeve on the clothes stand); the belt's knot, what he wears, and only
-- once the game has said yes.
-- Nothing appears in front of him: the terrace, his body and the first six choices are made out of
-- sight while the screen he comes from stays (Dressing:open_); every wait carries its number and
-- comes to nothing if he has moved on (self.ask).
-- Every decision is the server's (EquipItem); prices and states come from Shared/Shop; gestures
-- are the ANIMATEUR's clips (Client/AuthoredMotion). Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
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
local Menu=require(script.Parent.PageMenu)
local Dress=require(script.Parent.OutfitDress)
local okO,Outfits=pcall(function() return require(Shared.OutfitMeshes) end)
if not okO then Outfits=nil end
local okP,ShopPanel=pcall(function() return require(script.Parent.ShopPanel) end)
if not okP then ShopPanel=nil end

local D={}
D.__index=D
-- Where the terrace stands (his feet, facing the reader): over the great street, the bridge and
-- the village's gate behind him.
D.SITE=CFrame.new(-14,17,-3246)
D.PARK=Vector3.new(0,900,0) -- where it waits, out of any view, between two visits
D.FOV=30
D.STEP=.26 -- the board he stands on
D.FAMILIES={
	{id="outfit",name="Outfit",slots={"set","top","bottom","arms","feet","headband","mask","cape","back","hair","hairColor"}},
	{id="expression",name="Expression",slots={"victory","emote","aura","chakra"}},
	{id="identity",name="Identity",slots={"title","frame"}},
}
D.SHORT={set="Sets",top="Top",bottom="Legs",arms="Arms",feet="Feet",headband="Headband",mask="Mask",cape="Cape",back="Back",hair="Hair",hairColor="Hair colour",victory="Victory pose",emote="Emote",aura="Aura",chakra="Chakra",title="Title",frame="Frame"}
D.COLS,D.ROWS=3,2
D.NEEDS={"UiTerrasse","UiPortant","UiComptoir","UiParavent","UiParaventTel","UiPatch","UiTete","UiCintre","UiBobine","UiEcheveau","UiEtoffe","UiPatrons","UiKnotTied"}
D.GESTURE={victory=true,emote=true}
-- what is looked at from near: his bust
D.NEAR={hair=true,hairColor=true,headband=true,mask=true}
-- what is worn behind
D.BEHIND={cape=true,back=true}
D.TURN=24
-- a gesture is seen from the side that opens it (D.moment looks for it); these two, in profile
D.SIDE={["Victory.Bow"]=78,["Emote.PushUps"]=78}
D.SIDES={10,42,-34}
D.GLOW={AuraEmber=Color3.fromRGB(255,120,40),AuraStorm=Color3.fromRGB(110,150,255),AuraLegend=Color3.fromRGB(232,185,96)}
D.INK=Color3.fromRGB(37,50,55) -- the ink, as neon shows it: a shade lighter
D.CLOTH=Color3.fromRGB(44,68,128) -- the curtain's blue
D.PATIENCE=4 -- how long the game has to say yes (s)
D.LATE=.45 -- a wait longer than this is said, on the screen he still has (s)
D.GIVEUP=9
D.PAUSE=.34 -- he looks at a choice this long before he pulls his sleeve (s)

-- ------------------------------------------------------------------ pure
-- A look's place in the room: "yours" (base, owned, worn), "get" (sold now, or
-- earned with a way), "later" (not on sale yet).
function D.group(state)
	local k=state and state.kind
	if k=="equipped" or k=="owned" then return "yours" end
	if k=="ryo" or k=="robux" or k=="earn" then return "get" end
	return "later"
end
function D.sort(slot,style,ryo,products)
	local out={yours={},get={},later={}}
	for _,item in Shop.inSlot(slot) do
		local state=Shop.state(style,item,ryo,products)
		table.insert(out[D.group(state)],{item=item,state=state})
	end
	return out
end
-- (pure) The looks a slot shows: his, then what can be got; nothing that is not on sale.
function D.shelved(sorted)
	local out={}
	for _,g in {"yours","get"} do for _,e in sorted[g] do table.insert(out,e) end end
	return out
end
-- (pure) The looks by cut: one place each, its colours together, in the order they come.
-- `cutOf(id)`: the garment's model, nil where a look is no garment.
function D.cuts(list,cutOf)
	local out,by={},{}
	for _,e in list do
		local cut=cutOf(e.item.id)
		local g=cut and by[cut]
		if not g then
			g={key=cut or e.item.id,cut=cut,entries={}}
			table.insert(out,g)
			if cut then by[cut]=g end
		end
		table.insert(g.entries,e)
	end
	return out
end
-- (pure) The kinds of a family that offer a choice.
function D.kindsOf(family,style,ryo,products)
	local out={}
	for _,f in D.FAMILIES do
		if f.id==family then for _,slot in f.slots do if #D.shelved(D.sort(slot,style,ryo,products))>1 then table.insert(out,slot) end end end
	end
	return out
end
-- (pure) The kind a family opens on: the first with a real choice in it.
function D.opens(kinds,style,ryo,products)
	for _,slot in kinds do if #D.shelved(D.sort(slot,style,ryo,products))>2 then return slot end end
	return kinds[1]
end
-- (pure) The i-th place of the screen: its row (1 the highest) and its column.
function D.place(i:number):(number,number) return (i-1)//D.COLS%D.ROWS+1,(i-1)%D.COLS+1 end
function D.amount(n) return if ShopPanel and ShopPanel.amount then ShopPanel.amount(n) else tostring(n) end
-- (pure) What the label says of a look: the words under its name, the action's words (nil: none),
-- where the action goes ("wear", "market", "shop").
function D.says(entry,slot,ryo)
	if not entry then return "",nil,nil end
	local s=entry.state
	if s.kind=="equipped" then return "Worn",nil,nil end
	if s.kind=="owned" then return "Just trying",if D.familyOf(slot)=="outfit" then "Wear it" else "Use it","wear" end
	if s.kind=="ryo" then
		local short=(s.price or 0)-(ryo or 0)
		return string.format("%s Ryō%s",D.amount(s.price),if short>0 then string.format(", %s short",D.amount(short)) else ""),"To the market","market"
	end
	if s.kind=="robux" then return "Sold for Robux","To the shop","shop" end
	if s.kind=="earn" then return s.how or "Earned in duels",nil,nil end
	return "Not on sale yet",nil,nil
end
function D.familyOf(slot)
	for _,f in D.FAMILIES do if table.find(f.slots,slot) then return f.id end end
	return nil
end
-- (pure) The lens on him: his body `tall` studs from the floor takes `fill` of the picture's
-- height, his soles at `foot` of it, his middle at `at` of its width (the screen's right is -x).
function D.frame(tall,fill,foot,at,aspect,fov)
	local tan=math.tan(math.rad(fov)/2)
	local dist=tall/(2*tan*fill)
	local eye=tall*.72
	local down=math.atan(eye/dist)-math.atan((foot-.5)*2*tan)
	local side=(.5-at)*2*dist*tan*aspect
	return Vector3.new(-side,eye,-dist),down
end
-- (pure) A cubic ease out.
function D.ease(u) u=math.clamp(u,0,1);return 1-(1-u)^3 end

-- ------------------------------------------------------------------ the garments
-- The cut of a look (Shared/OutfitMeshes), nil for what is no garment.
function D.cutOf(id) return Outfits and Outfits.Items[id] or nil end
local MAIN={"Cloth","Cape","Coat","Hair","Scarf","Band","Mask","Leather","Pad","Wrap","Wraps","Pants","Sandal","Wood","Paper","Sheath","Metal"}
local SECOND={"Trim","Vest","Belt","Sash","Weights","Strap","Under","Plate","Paint"}
-- (pure) The two dyes of a look's cutting.
function D.dyes(colors)
	local function pick(list) for _,k in list do if colors[k] then return colors[k] end end return nil end
	local a=pick(MAIN)
	if not a then local names={};for k in colors do table.insert(names,k) end;table.sort(names);a=colors[names[1]] end
	return a,pick(SECOND) or a
end
local function colorsOf(item)
	local out={}
	local cut=D.cutOf(item.id)
	for _,e in cut and Dress.template(cut) or {} do out[e.slot]=Dress.color(item,cut,e.slot) end
	for k,v in item.colors or {} do if typeof(v)=="Color3" then out[k]=v end end
	return out
end
-- A thing pinned on the screen: its parts and where each is from its middle (studs), in a Model of
-- its own. `turn`: the angle it is shown at.
local Pin={}
Pin.__index=Pin
function Pin.new(turn) return setmetatable({parts={},turn=turn or 0,model=Instance.new("Model"),size=Vector3.one,centre=Vector3.zero},Pin) end
function Pin:add(template,cf,color)
	local p=template:Clone()
	p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
	if color then p.Color=color end
	p.Parent=self.model
	table.insert(self.parts,{p=p,cf=cf,size=p.Size})
	return p
end
function Pin:made(name,cf,color,only)
	for _,e in Sets.built[name] or {} do self:add(e.part,(cf or CFrame.identity)*CFrame.new(e.o),if color and (only==nil or only==e.name) then color else nil) end
	return self
end
-- Its box once turned, so that every one fills its place the same way.
function Pin:measure()
	local R=CFrame.Angles(0,math.rad(self.turn),0)
	local lo,hi=Vector3.one*1e6,-Vector3.one*1e6
	for _,e in self.parts do
		local c=R*e.cf
		local h=e.size/2
		local x=math.abs(c.RightVector.X)*h.X+math.abs(c.UpVector.X)*h.Y+math.abs(c.LookVector.X)*h.Z
		local y=math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z
		local z=math.abs(c.RightVector.Z)*h.X+math.abs(c.UpVector.Z)*h.Y+math.abs(c.LookVector.Z)*h.Z
		local r=Vector3.new(x,y,z)
		lo=lo:Min(c.Position-r);hi=hi:Max(c.Position+r)
	end
	self.size=hi-lo;self.centre=(lo+hi)/2
	return self
end
-- Its size (studs a stud) and where its middle is on the screen; `Dressing:hold` puts it there.
function Pin:place(scale,at)
	local base=CFrame.new(at)*CFrame.new(-self.centre*scale)*CFrame.Angles(0,math.rad(self.turn),0)
	for _,e in self.parts do
		e.p.Size=e.size*scale
		e.o=base*(CFrame.new(e.cf.Position*scale)*e.cf.Rotation)
	end
end
function Pin:show(parent) if self.model.Parent~=parent then self.model.Parent=parent end end
function Pin:gone() self.model:Destroy() end

-- His measures: a copy of him, bare, at rest, kept out of sight; the garments are cut on it.
function D:form()
	if self.body then return self.body end
	local copy=Preview.copy(Players.LocalPlayer.Character)
	if not copy then return nil end
	local root=copy:FindFirstChild("HumanoidRootPart")
	if root then copy:PivotTo(CFrame.identity) end
	self.body=copy
	return copy
end
-- The garment of a look, alone (yields the first time a cut is asked for).
function D:garment(item,slot)
	local body=self:form()
	if not body then return nil end
	local cut=D.cutOf(item.id)
	local head=body:FindFirstChild("Head")
	local pin=Pin.new(if D.BEHIND[slot] then 180+D.TURN else D.TURN)
	local t=cut and Dress.template(cut)
	if D.NEAR[slot] and head then
		local s=math.max(head.Size.X,head.Size.Z)/1.2
		for _,e in Sets.built.UiTete or {} do
			local p=pin:add(e.part,head.CFrame*CFrame.new(e.o*s));p.Size*=s;pin.parts[#pin.parts].size=p.Size
		end
	end
	if not t then
		if D.NEAR[slot] then
			-- his own hair, on the form
			if item.id=="HairOwn" and head then
				for _,a in body:GetChildren() do
					local h=a:IsA("Accessory") and a:FindFirstChild("Handle")
					if h and a.AccessoryType==Enum.AccessoryType.Hair then local p=pin:add(h,h.CFrame);p.Transparency=0;for _,w in p:GetDescendants() do if w:IsA("JointInstance") or w:IsA("WeldConstraint") then w:Destroy() end end end
				end
			end
			pcall(function() game:GetService("ContentProvider"):PreloadAsync({pin.model}) end)
			return pin:measure()
		end
		return pin:made("UiCintre"):measure()
	end
	for _,e in t do
		local part=body:FindFirstChild(e.on)
		if part and part:IsA("BasePart") then
			local size,cf=Dress.place(part,e.on,e.part.Size,e.o,body)
			if size then
				local p=pin:add(e.part,cf,Dress.color(item,cut,e.slot))
				p.Size=size;p.Material=Dress.material(p.Material)
				local r=pin.parts[#pin.parts];r.size=size;r.slot=e.slot
			end
		end
	end
	pin.cut=cut
	return pin:measure()
end
-- The same garment in another of its colours.
function D.dye(pin,item)
	if not pin.cut then return end
	for _,e in pin.parts do if e.slot then e.p.Color=Dress.color(item,pin.cut,e.slot) end end
end
-- (pure) How well a pose reads as an outline: hands away from the body or over it, a head out of line.
function D.reads(hands,head,shoulder)
	local n=1.2*math.abs(head.X)
	for _,h in hands do n+=math.max(0,math.abs(h.X)-1.15)+.8*math.max(0,h.Y-shoulder.Y)+.25*math.max(0,.6-math.abs(h.X)) end
	return n
end
-- The moment of a gesture and the side it is seen from that say it best on his own body.
function D:moment(clip)
	self.moments=self.moments or {}
	if self.moments[clip] then return self.moments[clip] end
	local body=self:form()
	local out={at=Actor.peak(clip),turn=D.SIDE[clip] or D.TURN}
	local root=body and body:FindFirstChild("HumanoidRootPart")
	local head,l,r,top=body and body:FindFirstChild("Head"),body and body:FindFirstChild("LeftHand"),body and body:FindFirstChild("RightHand"),body and body:FindFirstChild("UpperTorso")
	if root and head and l and r and top and Authored and Authored.has(clip) then
		local f={model=body,root=root,home=CFrame.identity,order=Move.links(body)}
		local length,best=Authored.length(clip),-1
		for i=2,12 do
			local t=length*i/13
			local T={};for name,cf in Authored.sample(clip,t) or {} do T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation else cf end
			Move.place(f,T)
			for _,turn in if D.SIDE[clip] then {D.SIDE[clip]} else D.SIDES do
				local R=CFrame.Angles(0,math.rad(turn),0)
				local n=D.reads({R*l.Position,R*r.Position},R*head.Position,R*(top.Position+Vector3.new(0,.6,0)))
				if n>best+.05 then best=n;out={at=t,turn=turn} end
			end
		end
		Move.place(f,{})
	end
	self.moments[clip]=out
	return out
end
-- His outline in a gesture (or standing), flat ink: the shape is what is read.
function D:outline(clip,rim)
	-- (his bare body and his own hair: a puffed sleeve hides where the arm goes)
	local body=self:form()
	if not body then return nil end
	local copy=body:Clone()
	local root=copy:FindFirstChild("HumanoidRootPart")
	if not root then copy:Destroy();return nil end
	for _,d in copy:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("Highlight") or d:IsA("Light") or d:IsA("Decal") then d:Destroy() end end
	local m=clip and self:moment(clip)
	local pin=Pin.new(if m then m.turn else 16)
	local f={model=copy,root=root,home=CFrame.identity,order=Move.links(copy)}
	local T={}
	if clip and Authored and Authored.has(clip) then
		for name,cf in Authored.sample(clip,m.at) or {} do T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation else cf end
	elseif self.actor then T=self.actor:rest() end
	Move.place(f,T)
	-- a pose held on straight legs is cut at the hips: the hands are read twice as big
	local cut=-math.huge
	local thigh,hips=copy:FindFirstChild("LeftUpperLeg"),copy:FindFirstChild("LowerTorso")
	if clip and not D.SIDE[clip] and thigh and hips and math.abs(thigh.CFrame.UpVector.Y)>.8 and hips.CFrame.UpVector.Y>.8 then cut=hips.Position.Y-hips.Size.Y/2-.05 end
	for _,d in copy:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency<.9 and d~=root and d.Position.Y>cut then
			for _,c in d:GetChildren() do if not (c:IsA("SpecialMesh")) then c:Destroy() end end
			local p=pin:add(d,d.CFrame,D.INK)
			-- (dark neon: flat, unlit, its edges as smooth as the picture; a Highlight's fill was ragged)
			p.Material=Enum.Material.Neon;p.CastShadow=false;p.LocalTransparencyModifier=0;p.Transparency=0
			pcall(function() if p:IsA("MeshPart") then p.TextureID="" end end)
			local sm=p:FindFirstChildOfClass("SpecialMesh");if sm then sm.TextureId="" end
		end
	end
	copy:Destroy()
	if rim then K.make("Highlight",pin.model,{Name="Rim",FillTransparency=1,OutlineColor=rim,OutlineTransparency=0,DepthMode=Enum.HighlightDepthMode.Occluded}) end
	return pin:measure()
end
local function auraColor(item) return (item.colors and typeof(item.colors.Aura)=="Color3" and item.colors.Aura) or D.GLOW[item.id] end
-- What is pinned for a cut (yields the first time).
function D:thing(g,slot)
	local item=g.entries[1].item
	if D.GESTURE[slot] then return self:outline(item.clip) end
	if slot=="aura" then return self:outline(nil,if item.none then nil else auraColor(item)) end
	if slot=="chakra" then return Pin.new(18):made("UiBobine",CFrame.Angles(0,0,math.rad(-14)),item.colors and item.colors.Chakra,"Thread"):measure() end
	if slot=="hairColor" then return Pin.new(0):made("UiEcheveau",CFrame.Angles(0,0,math.rad(-10)),(item.colors and typeof(item.colors.Hair)=="Color3" and item.colors.Hair) or self:ownHair(),"Thread"):measure() end
	if slot=="title" or slot=="frame" then return nil end -- (words, a portrait: on the screen's own face)
	return self:garment(item,slot)
end
function D:ownHair()
	for _,a in (self:form() or Instance.new("Model")):GetChildren() do
		local h=a:IsA("Accessory") and a.AccessoryType==Enum.AccessoryType.Hair and a:FindFirstChild("Handle")
		if h then local c=h:GetAttribute("NinjaHairColor") or h.Color;if typeof(c)=="Color3" and c~=Color3.fromRGB(163,162,165) then return c end end
	end
	return Color3.fromRGB(104,74,52)
end

-- ------------------------------------------------------------------ the page
function D.new(gui,send,actions)
	local self=setmetatable({send=send,actions=actions or {},family="outfit",open=false,ask=0,kept={},pages={},trials={},look={},pins={},things={},cells={},swatches={},view=0,goal=0},D)
	self.gui=gui
	local root=K.make("Frame",gui,{Name="Dressing4",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=60})
	self.root=root
	-- the one line said while he waits, on the screen he still has
	self.wait=K.text(gui,"","strong",C.rice,{Name="DressingCover",AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-26),Size=UDim2.fromOffset(620,30),TextXAlignment=Enum.TextXAlignment.Center,Visible=false,ZIndex=95})
	K.make("UIStroke",self.wait,{Color=C.ink3,Thickness=2.5,Transparency=.1})
	self:sew()
	task.spawn(function()
		local p=Players.LocalPlayer
		local ok,im=pcall(function() return Players:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then self.headshot=im end
	end)
	UIS.InputBegan:Connect(function(input,processed)
		local kc=input.KeyCode
		if self.coming and (kc==Enum.KeyCode.Escape or kc==Enum.KeyCode.ButtonB) then self:cancel();return end
		if not self.open then return end
		if kc==Enum.KeyCode.ButtonB then self:close();return end
		if kc==Enum.KeyCode.ButtonL1 then self:turnFamily(-1);return elseif kc==Enum.KeyCode.ButtonR1 then self:turnFamily(1);return
		elseif kc==Enum.KeyCode.ButtonX then self:act();return end
		if processed then return end
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			local cam=workspace.CurrentCamera
			if cam and self.edge and input.Position.X<self.edge then self.dragging=input.Position.X;self.actor.want=nil end
		elseif kc==Enum.KeyCode.Backspace then self:close()
		elseif kc==Enum.KeyCode.Q then self:turnFamily(-1)
		elseif kc==Enum.KeyCode.E then self:turnFamily(1)
		elseif kc==Enum.KeyCode.Right then self:step_(1) elseif kc==Enum.KeyCode.Left then self:step_(-1)
		elseif kc==Enum.KeyCode.Down then self:step_(D.COLS) elseif kc==Enum.KeyCode.Up then self:step_(-D.COLS)
		elseif kc==Enum.KeyCode.Return then self:act() end
	end)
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
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if self.open then self:layout();self:draw();self:say() end end) end)
	return self
end

-- ------------------------------------------------------------------ the curtain
-- From the village to the terrace, the tailor's curtain is drawn across the picture and aside
-- (.28 s in all; none in reduced motion). It is there for a reason: the engine lights a place it
-- was not drawing for a frame or two with no shadow (seen on film, a white flash at the cut).
D.DRAW,D.OPEN=.11,.17
function D:sew()
	-- (its own layer, over the map and the village's keys)
	local layer=K.make("ScreenGui",self.gui.Parent,{Name="NinjaCurtain",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=900,Enabled=false})
	pcall(function() layer.ScreenInsets=Enum.ScreenInsets.None end)
	self.layer=layer
	local c=K.make("Frame",layer,{Name="DressingCover",BackgroundColor3=D.CLOTH,BorderSizePixel=0,Size=UDim2.fromScale(1.12,1),Position=UDim2.fromScale(-1.2,0),Visible=false,ZIndex=94})
	local n=9
	for i=0,n-1 do
		-- its folds: each width of cloth from light to shade, none the same
		local w=(1+((i*5)%4-1.5)*.12)/n
		local f=K.make("Frame",c,{BackgroundColor3=D.CLOTH,BorderSizePixel=0,Position=UDim2.fromScale(i/n,0),Size=UDim2.fromScale(w*1.1,1),ZIndex=95+i%2})
		K.make("UIGradient",f,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(150,150,160)),ColorSequenceKeypoint.new(.35,Color3.new(1,1,1)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,110,125))})})
	end
	for _,x in {0,1} do K.make("Frame",c,{BackgroundColor3=C.rice,BorderSizePixel=0,AnchorPoint=Vector2.new(x,0),Position=UDim2.fromScale(x,0),Size=UDim2.new(0,22,1,0),ZIndex=98}) end
	self.curtain=c
end
-- `between` runs once, when the picture is covered (it must not wait); `after` as it opens again.
function D:drawn(between,after)
	if K.reduced() then between();if after then after() end;return end
	local c=self.curtain
	self.pull=(self.pull or 0)+1
	local mine=self.pull
	c.Position=UDim2.fromScale(-1.14,0);c.Visible=true;self.layer.Enabled=true
	K.tween(c,D.DRAW,{Position=UDim2.fromScale(-.06,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	task.delay(D.DRAW,function()
		between()
		-- two frames for the light to settle, then aside
		RunService.RenderStepped:Wait();RunService.RenderStepped:Wait();RunService.RenderStepped:Wait()
		if after then after() end
		if self.pull~=mine then return end
		K.tween(c,D.OPEN,{Position=UDim2.fromScale(1.02,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		task.delay(D.OPEN+.02,function() if self.pull==mine then c.Visible=false;self.layer.Enabled=false end end)
	end)
end

-- ------------------------------------------------------------------ the terrace
function D:build()
	if self.set then return true end
	for _,n in D.NEEDS do if not Sets.ready(n) then return false end end
	local folder=Instance.new("Folder");folder.Name="NinjaDuelDressingRoom"
	self.set=folder;self.scene={}
	local function stand(name,cf)
		local f=Sets.stand(name,folder,cf)
		for _,p in f:GetChildren() do table.insert(self.scene,{p=p,cf=p.CFrame}) end
	end
	stand("UiTerrasse",CFrame.new(0,-D.STEP,0))
	stand("UiPortant",CFrame.new(4.9,-D.STEP,3.0)*CFrame.Angles(0,math.rad(-9),0))
	stand("UiComptoir",CFrame.new(5.5,-D.STEP,-1.5)*CFrame.Angles(0,math.rad(18),0))
	-- a little of the sky's light on his shaded side: the sun does the rest
	local lamp=Instance.new("Part");lamp.Name="Fill";lamp.Anchored=true;lamp.CanCollide=false;lamp.CanQuery=false;lamp.CanTouch=false;lamp.CastShadow=false;lamp.Transparency=1;lamp.Size=Vector3.one*.2;lamp.Parent=folder
	K.make("PointLight",lamp,{Brightness=.55,Range=18,Color=Color3.fromRGB(214,224,236),Shadows=false})
	table.insert(self.scene,{p=lamp,cf=CFrame.new(3.5,3.6,-8)})
	self.actor=Actor.new(folder,D.SITE)
	self.actor.stance=true
	self:park(true)
	folder.Parent=workspace
	return true
end
-- The terrace goes to its place over the street, or out of sight; kept between two visits.
function D:park(away)
	self.away=away
	self.at=if away then D.SITE+D.PARK else D.SITE
	local parts,cfs={},{}
	for i,e in self.scene do parts[i]=e.p;cfs[i]=self.at*e.cf end
	workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged)
	self.actor.home=self.at
	self.actor:step()
end

-- ------------------------------------------------------------------ the lens
D.TALL=5.75 -- his height, hair and all (measured on him at each opening)
function D:frames()
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	local aspect=v.X/math.max(v.Y,1)
	local mid=if self.phone then .25 else .5*(self.edgeAt or .62)
	local e,d=D.frame(self.tall or D.TALL,if self.phone then .80 else .75,.915,mid,aspect,D.FOV)
	local full=CFrame.new(e)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(-d,0,0)
	-- his bust: the same place on the screen, near enough to tell two hairs apart
	local tall=self.tall or D.TALL
	local e2=D.frame(2.9,.62,.86,mid,aspect,D.FOV)
	local bust=CFrame.new(e2.X,tall-1.05,e2.Z)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(math.rad(1.5),0,0)
	return full,bust
end
function D:lens()
	local cam=workspace.CurrentCamera
	if not cam then return end
	if cam.CameraType~=Enum.CameraType.Scriptable then
		self.camType=self.camType or cam.CameraType;self.camWas=self.camWas or {cam.CFrame,cam.Focus,cam.FieldOfView}
		cam.CameraType=Enum.CameraType.Scriptable
	end
	-- from where the lens is now: another choice takes the move over
	if self.view~=self.goal then
		local u=(os.clock()-self.moveAt)/K.T.scene
		self.view=if u>=1 then self.goal else self.viewFrom+(self.goal-self.viewFrom)*D.ease(u)
	end
	local cf=self.full:Lerp(self.bust,self.view)
	-- the last step of the way in
	local a=self.arrive and (os.clock()-self.arrive)/.34
	if a and a<1 then cf*=CFrame.new(0,.10*(1-D.ease(a)),1.1*(1-D.ease(a))) elseif a then self.arrive=nil end
	cam.FieldOfView=D.FOV
	local world=D.SITE*cf
	if cam.CFrame~=world then cam.CFrame=world end
	self:lifts()
	if self.eye~=world or self.moved then self.eye=world;self:hold() end
end
function D:go(near)
	local goal=if near then 1 else 0
	if goal==self.goal then return end
	self.viewFrom=self.view;self.goal=goal;self.moveAt=os.clock()
	if K.reduced() then self.view=goal end
end

-- ------------------------------------------------------------------ the pattern screen
-- It keeps its place in the picture whatever the lens does; all that is pinned on it follows.
function D:hold()
	self.moved=nil
	local parts,cfs={},{}
	local board=(self.eye or workspace.CurrentCamera.CFrame)*self.board
	for _,pin in self.pins do
		if pin.model.Parent then
			local b=if pin.near and pin.near~=0 then board*CFrame.new(0,(pin.drop or 0)*pin.near,-(pin.reach or .55)*self.bs*pin.near) else board
			for _,e in pin.parts do if e.o then table.insert(parts,e.p);table.insert(cfs,b*e.o) end end
		end
	end
	table.insert(parts,self.face);table.insert(cfs,board*CFrame.new(0,self.H/2*self.bs,-.17*self.bs))
	workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged)
end
-- What he chooses comes a hand nearer, what he leaves goes back (.165 s, from where it is); the
-- knot falls into place once the game has said yes.
function D:lifts()
	local now=os.clock()
	for _,pin in self.pins do
		local goal=pin.goal or 0
		if pin.near~=goal and (pin.near~=nil or goal~=0) then
			if pin.towards~=goal then pin.towards=goal;pin.from=pin.near or 0;pin.since=now end
			local u=if K.reduced() then 1 else (now-pin.since)/(pin.time or K.T.select)
			pin.near=if u>=1 then goal else pin.from+(goal-pin.from)*D.ease(u)
			self.moved=true
		end
	end
end
-- A rectangle of the screen (its own studs: x from its left edge, y from its foot up) as the finger sees it.
function D:area(x,y,w,h,act,name)
	local b=K.make("TextButton",self.touch,{Name=name or "Touch",AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=true,ZIndex=61})
	local a=self:onScreen(x,y+h);local c=self:onScreen(x+w,y)
	b.Position=UDim2.fromOffset(a.X,a.Y);b.Size=UDim2.fromOffset(c.X-a.X,c.Y-a.Y)
	b.SelectionImageObject=self.ring
	if act then b.Activated:Connect(act) end
	return b
end
function D:onScreen(x,y)
	local v=workspace.CurrentCamera.ViewportSize
	local p=self.board*Vector3.new((self.W/2-x)*self.bs,y*self.bs,-.17*self.bs)
	local k=v.Y/2/math.tan(math.rad(D.FOV)/2)
	return Vector2.new(v.X/2+p.X*k/-p.Z,v.Y/2-p.Y*k/-p.Z)
end
-- Words on its face, in its own studs.
function D:words(text,kind,size,x,y,w,h,props)
	local t=K.text(self.paper,text,kind,C.ink,{Position=UDim2.fromOffset(x*100,(self.H-y-h)*100),Size=UDim2.fromOffset(w*100,h*100),TextSize=size*100,ZIndex=3})
	for k,v in props or {} do (t::any)[k]=v end
	return t
end
function D:layout()
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	local aspect=v.X/math.max(v.Y,1)
	self.phone=K.isPhone(v)
	local tel=self.phone or aspect<1.42
	local set=if self.phone then "UiParaventTel" else "UiParavent"
	self.W,self.H=if self.phone then 10.4 else 7.2,if self.phone then 10.0 else 10.4
	self.LABEL=if self.phone then 2.35 else 2.75
	-- how big, how far: its foot on the boards, its head in the picture
	local tan=math.tan(math.rad(D.FOV)/2)
	local fill=if self.phone then .97 else .955
	local share=fill*(self.W+.9)/(self.H+.35)/aspect
	if share>.47 and not self.phone then fill*=.47/share;share=.47 end
	local margin=if self.phone then .015 else math.min(.035,(1-share)*.05)
	self.edgeAt=1-share-margin
	self.edge=self.edgeAt*v.X
	self.full,self.bust=self:frames()
	local depth=12.6
	local bs=fill*2*depth*tan/(self.H+.35)
	self.bs=bs
	local hw=depth*tan*aspect
	self.board=CFrame.new(hw*(1-2*margin-share)-0,-(depth*tan)+(1-fill)*depth*tan*1.0-.0*bs,-depth)*CFrame.Angles(0,math.pi+math.rad(-4),0)
	-- its pieces, its face
	for _,p in self.pins do p.model.Parent=nil end
	self.pins={}
	if self.screen then self.screen:gone() end
	self.screen=Pin.new(0):made(set);self.screen:place(bs,Vector3.zero);self.screen:show(self.set)
	table.insert(self.pins,self.screen)
	if not self.face then
		self.face=K.make("Part",self.set,{Name="Words",Transparency=1,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false})
		self.sheet=K.make("SurfaceGui",Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"),{Name="NinjaThing_Tailor",Face=Enum.NormalId.Front,ResetOnSpawn=false,LightInfluence=0,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,Adornee=self.face})
	end
	self.face.Size=Vector3.new(self.W*bs,self.H*bs,.02)
	self.sheet.CanvasSize=Vector2.new(self.W,self.H)*200
	self.sheet:ClearAllChildren()
	self.paper=K.make("Frame",self.sheet,{Name="Dressing4",BackgroundTransparency=1,Size=UDim2.fromOffset(self.W*100,self.H*100)})
	K.make("UIScale",self.paper,{Scale=2})
	if self.touch then self.touch:Destroy() end
	self.touch=K.make("Frame",self.root,{Name="Touch",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=61})
	self.ring=K.make("Frame",self.touch,{Name="Ring",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
	K.corner(self.ring,8);K.make("UIStroke",self.ring,{Color=C.belt,Thickness=2.5})
	self.cells={};self.swatches={}
	self:header()
	self:label()
	self.moved=true
end
-- The top: the families and the way back; the kinds of looks, cut in felt; the name of the one he is in.
function D:header()
	local W,H,p=self.W,self.H,self.phone
	local top=H-(if p then .98 else .96)
	local bw=if p then 1.5 else 1.1
	self:words("Back","action",if p then .42 else .33,W-bw-.46,top,bw,.66,{TextXAlignment=Enum.TextXAlignment.Right})
	self:area(W-bw-.8,top-.12,bw+.7,if p then 1.06 else .86,function() self:close() end,"Back")
	self.tabs={}
	local x=.50
	for i,f in D.FAMILIES do
		local w=(if p then {1.95,2.75,2.1} else {1.45,2.05,1.55})[i]
		self.tabs[f.id]=self:words(f.name,"strong",if p then .42 else .34,x,top,w,.66)
		self:area(x-.14,top-.12,w,if p then 1.06 else .86,function() self:setFamily(f.id) end,f.id)
		x+=w
	end
	self.kindsAt=H-(if p then 1.68 else 1.62)
	self.kindTouches={}
	self.kindPins={}
	self.kindName=self:words("","title",if p then .52 else .46,.50,H-(if p then 2.88 else 2.78),4.6,.62)
	self.more=self:words("","action",if p then .40 else .30,W-3.5,H-(if p then 2.88 else 2.78),3.04,.62,{TextXAlignment=Enum.TextXAlignment.Right})
	self.moreTouch=self:area(W-3.0,H-(if p then 3.0 else 2.86),2.7,if p then .9 else .78,function() self:turnPage(1) end,"More")
	self.hint=self:words("","strong",if p then .32 else .24,0,0,2.2,.34,{TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),Visible=false,ZIndex=6})
	self.kindStitch=K.stitch(self.paper,3,if p then 10 else 8,{ZIndex=5})
end
-- The label: one name, one state, one action.
function D:label()
	local W,p=self.W,self.phone
	local x,y,w,h=.42,.62,W-.84,self.LABEL
	self.lx,self.ly=x+.24,y
	local big=if p then .54 else .50
	self.name=self:words("","title",big,self.lx,y+h-(if p then .98 else .98),w-.4,.66)
	self.status=self:words("","strong",if p then .40 else .31,self.lx,y+h-(if p then 1.50 else 1.42),w-.4,.46)
	local pw,ph=if p then 3.9 else 3.0,if p then .98 else .80
	local px,py=W-.42-.24-pw/2,y+.36+ph/2
	if p then py=y+.24+ph/2 end
	self.patch=Pin.new(0):made("UiPatch",nil,C.jade,"Cloth"):measure()
	self.patch:place(self.bs*pw/2.5,Vector3.new((W/2-px)*self.bs,py*self.bs,-.16*self.bs))
	table.insert(self.pins,self.patch)
	self.patchAt=Vector2.new(px,py)
	self.actText=self:words("","action",if p then .44 else .36,px-pw/2,py-ph/2,pw,ph,{TextColor3=C.rice,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=6})
	self.actTouch=self:area(px-pw/2-.1,py-ph/2-.1,pw+.2,ph+.2,function() self:act() end,"Action")
	-- his purse and where it is spent: small, last
	self.purse=self:words("","strong",if p then .36 else .27,self.lx,y+.24,if p then 3 else 2.4,.4,{TextTransparency=.15})
	if not p then self.purse.Position=UDim2.fromOffset(self.lx*100,(self.H-y-.66)*100) end
	self.swatchY=if p then y+h-.66 else y+.72
	-- the marks, over the paper
	self.stitch=K.stitch(self.paper,7,if p then 11 else 9,{ZIndex=5})
	self.dyeStitch=K.stitch(self.paper,3,if p then 9 else 7.5,{ZIndex=5})
	self.knot=Pin.new(0):made("UiKnotTied"):measure()
	table.insert(self.pins,self.knot)
	self.painted=nil
end

-- ------------------------------------------------------------------ the choices
function D:style() return self.kits and self.kits.style,self.kits and self.kits.ryo or 0,Config.Shop and Config.Shop.Products or {} end
-- What the game says he wears in a slot.
function D:wornIn(slot)
	local e=self.kits and self.kits.style and self.kits.style.equipped or {}
	local d=Shop.default(slot)
	return e[slot] or (d and d.id)
end
function D:list(slot)
	local style,ryo,products=self:style()
	return D.cuts(D.shelved(D.sort(slot,style,ryo,products)),D.cutOf)
end
-- The look the label speaks of: what he tries in this slot, else what he wears there.
function D:current(slot)
	slot=slot or self.slot
	if self.trials[slot] then return self.trials[slot],true end
	local id=self:wornIn(slot)
	local item=id and Shop.item(id)
	if not item then
		-- (nothing on: the slot's own « none »)
		for _,it in Shop.inSlot(slot) do if it.none then item=it end end
	end
	return item and {item=item,state={kind="equipped"}} or nil,false
end
function D:grid()
	local p=self.phone
	local top=self.H-(if p then 2.90 else 2.84)
	local low=.62+self.LABEL+.06
	local x0,x1=.40,self.W-.40
	return x0,low,(x1-x0)/D.COLS,(top-low)/D.ROWS
end
-- The things of a page, made if they are not yet (yields); false if he has moved on.
function D:ready(slot,page,mine,slow)
	local list=self:list(slot)
	local n=D.COLS*D.ROWS
	for i=(page-1)*n+1,math.min(page*n,#list) do
		local g=list[i]
		local key=slot..":"..g.key
		if not self.things[key] and slot~="title" and slot~="frame" then
			if slow then task.wait() end
			local ok,pin=pcall(self.thing,self,g,slot)
			if mine and mine~=self.ask then if ok and pin then pin:gone() end;return false end
			if ok and pin then
				if self.things[key] then pin:gone() else self.things[key]=pin end
			elseif not ok then warn("[Dressing] ",slot,g.key,pin) end
		end
	end
	return true
end
function D:drawKinds(kinds)
	for _,t in self.kindTouches do t:Destroy() end
	for _,k in self.kindPins do k.pin:gone();if k.dot then k.dot:Destroy() end end
	local keep={};for _,p in self.pins do if not p.kind then table.insert(keep,p) end end;self.pins=keep
	self.kindTouches,self.kindPins={},{}
	local p=self.phone
	local pitch=math.min(if p then 1.30 else .92,(self.W-.84)/#kinds)
	local size=math.min(if p then .74 else .56,pitch*.84)
	for i,slot in kinds do
		local piece
		for _,e in Sets.built.UiPatrons or {} do if e.name==slot then piece=e end end
		local x=.42+pitch*(i-.5)
		if piece then
			local pin=Pin.new(0);pin:add(piece.part,CFrame.new(piece.o))
			pin.kind=slot;pin.goal=if slot==self.slot then 1 else 0;pin.near=if self.kindWas==self.family and slot==self.slotWas then 1 else 0;pin.reach=.5
			pin:place(size*self.bs,Vector3.new((self.W/2-x)*self.bs,self.kindsAt*self.bs,-.12*self.bs))
			pin:show(self.set);table.insert(self.pins,pin)
			local k={pin=pin,x=x}
			-- tried and not worn: a red stitch in its corner
			if self.trials[slot] then
				k.dot=K.make("Frame",self.paper,{BackgroundColor3=C.belt,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=-32,Position=UDim2.fromOffset((x+size*.46)*100,(self.H-self.kindsAt-size*.5)*100),Size=UDim2.fromOffset(if p then 22 else 17,if p then 7 else 5.5),ZIndex=5})
				K.corner(k.dot,3)
			end
			self.kindPins[slot]=k
		end
		local t=self:area(x-pitch/2,self.kindsAt-(if p then .58 else .44),pitch,if p then 1.16 else .88,function() self:setSlot(slot) end,slot)
		-- a hand over a pattern names it, under it (the title stays the name of the page he sees)
		local function name()
			if slot==self.slot then return end
			self.hint.Text=D.SHORT[slot] or slot
			self.hint.Position=UDim2.fromOffset(math.clamp(x,1.1,self.W-1.1)*100,(self.H-self.kindsAt+size*.5+.04)*100);self.hint.Visible=true
		end
		local function back() self.hint.Visible=false end
		t.MouseEnter:Connect(name);t.MouseLeave:Connect(back);t.SelectionGained:Connect(name);t.SelectionLost:Connect(back)
		table.insert(self.kindTouches,t)
		if slot==self.slot then self.kindStitch:to(x*100,(self.H-self.kindsAt+size*.5+(if p then .15 else .12))*100,size*88,self.kindWas~=self.family) end
	end
	self.kindWas,self.slotWas=self.family,self.slot
	self.hint.Visible=false
	self.kindName.Text=D.SHORT[self.slot] or ""
	for id,t in self.tabs do
		local on=id==self.family
		t.FontFace=if on then K.FONT.title else K.FONT.body;t.TextTransparency=if on then 0 else .30
	end
end
function D:kinds() return D.kindsOf(self.family,self:style()) end
-- The page as it is now: the things are there already (Dressing:ready).
function D:draw()
	local kinds=self:kinds()
	self:drawKinds(kinds)
	-- (seen on film: taken out and put back, the garments were gone for a frame and the light on
	-- everything jumped) what stays on the page is not touched
	local before={}
	for _,c in self.cells do if c.pin then before[c.pin]=true end;c.touch:Destroy();for _,w in c.words do w:Destroy() end end
	self.cells={}
	local keep={}
	for _,p in self.pins do if not p.choice then table.insert(keep,p) else before[p]=true end end
	self.pins=keep
	local list=self:list(self.slot)
	local n=D.COLS*D.ROWS
	local pages=math.max(1,math.ceil(#list/n))
	self.count=pages
	local page=math.clamp(self.pages[self.slot] or 1,1,pages);self.pages[self.slot]=page
	self.more.Text=if pages>1 then string.format("%d of %d   Next",page,pages) else ""
	self.moreTouch.Visible=pages>1
	local x0,y0,cw,ch=self:grid()
	for i=1,n do
		local g=list[(page-1)*n+i]
		if not g then break end
		local row,col=D.place(i)
		local x,y=x0+(col-1)*cw,y0+(D.ROWS-row)*ch
		local cell={g=g,x=x,y=y,w=cw,h=ch,words={}}
		local first=g.entries[1]
		if D.group(first.state)~="yours" then
			-- not his: the tailor's little tag hangs on it, the price alone (the label says the rest)
			local st=first.state
			local words=if st.kind=="ryo" then D.amount(st.price) elseif st.kind=="robux" then "R$" else "Earn"
			local th=if self.phone then .44 else .34
			local tw=#words*th*.52+(if self.phone then .46 else .36)
			local tag=K.make("Frame",self.paper,{BackgroundColor3=C.rice,BorderSizePixel=0,Rotation=-4,AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromOffset((x+cw/2)*100,(self.H-y-.28)*100),Size=UDim2.fromOffset(tw*100,th*100),ZIndex=3})
			K.corner(tag,4)
			local hole=K.make("Frame",tag,{BackgroundColor3=C.ink,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(0,th*24,.5,0),Size=UDim2.fromOffset(th*18,th*18),ZIndex=4});K.corner(hole,20)
			K.text(tag,words,"strong",C.ink,{Position=UDim2.fromOffset(th*42,0),Size=UDim2.new(1,-th*42,1,0),TextSize=th*76,ZIndex=4})
			table.insert(cell.words,tag)
		end
		local pin=self.things[self.slot..":"..g.key]
		local priced=if D.group(first.state)~="yours" then (if self.phone then .40 else .30) else 0
		local bw,bh=cw-.44,ch-.50-priced
		cell.cx,cell.cy=x+cw/2,y+.36+priced+bh/2
		if pin then
			pin.choice=true
			local s=math.min(bw/pin.size.X,bh/pin.size.Y)*self.bs
			pin:place(s,Vector3.new((self.W/2-cell.cx)*self.bs,cell.cy*self.bs,-(.2*self.bs+pin.size.Z/2*s)))
			if not before[pin] then pin.near=0 end
			pin.goal=0;before[pin]=nil
			pin:show(self.set)
			table.insert(self.pins,pin);cell.pin=pin
		elseif self.slot=="title" then
			local t=self:words(if first.item.none then "No title" else Menu.words(first.item.name),"title",.4,x+.14,cell.cy-bh/2,cw-.28,bh,{TextWrapped=true,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Center})
			K.make("UITextSizeConstraint",t,{MaxTextSize=if self.phone then 46 else 36,MinTextSize=16})
			table.insert(cell.words,t)
		elseif self.slot=="frame" then
			local c=first.item.colors and typeof(first.item.colors.Frame)=="Color3" and first.item.colors.Frame or C.ink
			local side=math.min(bw,bh)*.8*100
			local f=K.make("ImageLabel",self.paper,{BackgroundColor3=C.riceShade,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(cell.cx*100,(self.H-cell.cy)*100),Size=UDim2.fromOffset(side,side),Image=self.headshot or "",ZIndex=3})
			K.make("UIStroke",f,{Color=c,Thickness=10})
			table.insert(cell.words,f)
		end
		cell.touch=self:area(x+.04,y+.04,cw-.08,ch-.08,function() self:pick(g) end,"Choice"..i)
		self.cells[i]=cell
	end
	for p in before do p:show(nil) end
	self:mark(true)
	self.moved=true
end
-- The stitch under what he looks at, the knot on what he wears, the colours of the cut.
function D:mark(instant)
	local cur=self:current()
	local id=cur and cur.item.id
	local worn=self:wornIn(self.slot)
	local at,tied
	for _,c in self.cells do
		for _,e in c.g.entries do
			if e.item.id==id then at=c end
			if e.item.id==worn or (worn==nil and e.item.none) then tied=c end
		end
	end
	if at then
		if at.pin and at.pin.cut then D.dye(at.pin,cur.item) end
		self.stitch:to(at.cx*100,(self.H-at.y-.16)*100+(if self.phone then 6 else 4),at.w*62,instant or self.stitchSlot~=self.slot)
	else self.stitch:off() end
	self.stitchSlot=self.slot
	for _,c in self.cells do if c.pin then c.pin.goal=if c==at then 1 else 0;if instant then c.pin.near=c.pin.goal end end end
	if tied then
		local s=(if self.phone then .62 else .54)*self.bs
		self.knot:place(s,Vector3.new((self.W/2-tied.x-tied.w+.30)*self.bs,(tied.y+tied.h-.62)*self.bs,-2.3*self.bs))
		self.knot:show(self.set)
	else self.knot:show(nil) end
	self.moved=true
	self:dyesOf(at and at.g,cur)
end
function D:dyesOf(g,cur)
	local many=g and g.cut and #g.entries>1 and g or nil
	local key=many and self.slot..many.key or ""
	if self.painted~=key then
		self.painted=key
		for _,s in self.swatches do s.pin:gone();s.touch:Destroy() end
		self.swatches={}
		local keep={};for _,p in self.pins do if not p.swatch then table.insert(keep,p) end end;self.pins=keep
		if many then
			local side=if self.phone then .74 else .60
			local step=side+(if self.phone then .30 else .22)
			local x0=if self.phone then self.W-.80-side/2-(#many.entries-1)*step else self.lx+.30
			for i,e in many.entries do
				local a,b=D.dyes(colorsOf(e.item))
				local pin=Pin.new(0):made("UiEtoffe",CFrame.Angles(0,0,math.rad(({3,-4,2,-2})[(i-1)%4+1])),a)
				for _,q in pin.parts do if q.size.Y<.35 then q.p.Color=b end end
				pin:measure();pin.swatch=true
				local x=x0+(i-1)*step
				local y=self.swatchY
				pin:place(side*self.bs,Vector3.new((self.W/2-x)*self.bs,y*self.bs,-.19*self.bs))
				pin:show(self.set);table.insert(self.pins,pin)
				local t=self:area(x-side/2-.08,y-side/2-.1,side+.16,side+.2,function() self:try(e,self.slot) end,"Colour"..i)
				table.insert(self.swatches,{pin=pin,touch=t,id=e.item.id,x=x,y=y,side=side})
			end
		end
	end
	local on
	for _,s in self.swatches do if cur and s.id==cur.item.id then on=s end end
	if on then self.dyeStitch:to(on.x*100,(self.H-on.y+on.side/2+.10)*100,on.side*92,self.dyeKey~=key) else self.dyeStitch:off() end
	self.dyeKey=key
	self.purse.Visible=not many or self.phone
end
-- What the label says, from what is tried and what the game says.
function D:say(note)
	local entry,trying=self:current()
	local _,ryo=self:style()
	local item=entry and entry.item
	self.name.Text=if item then Menu.words(self:nameOf(item)) else ""
	local words,act,go=D.says(entry,self.slot,ryo)
	if item and item.none and entry.state.kind=="equipped" and self.slot~="hair" then words="Nothing worn here" end
	if self.pending then words,act="Asking the tailor…",nil end
	self.status.Text=note or words
	self.status.TextColor3=if note then C.belt else C.ink
	self.status.TextTransparency=if trying or note then 0 else .2
	self.acting=if self.pending then nil else go
	self.actText.Text=act or ""
	self.actTouch.Visible=act~=nil
	for _,e in self.patch.parts do if e.p.Name=="Cloth" then e.p.Color=if go=="wear" then C.jade else C.ink2 end end
	self.patch:show(if act then self.set else nil)
	self.purse.Text=string.format("You have %s Ryō",D.amount(ryo))
	self.moved=true
end
function D:nameOf(item)
	local n=ShopPanel and ShopPanel.shortName and ShopPanel.shortName(item) or item.name
	-- (a cut's colours are on their cuttings: the name keeps the cut and the colour, in two words)
	return (string.gsub(n,"%s*•%s*",", "))
end

-- ------------------------------------------------------------------ choosing
-- A cut picked: in the colour he tries or wears of it, else the first.
function D:pick(g)
	local cur=self:current()
	for _,e in g.entries do if cur and e.item.id==cur.item.id then self:try(e,self.slot);return end end
	self:try(g.entries[1],self.slot)
end
function D:step_(step)
	local n=#self.cells
	if n==0 then return end
	local at=0
	local cur=self:current()
	for i,c in self.cells do for _,e in c.g.entries do if cur and e.item.id==cur.item.id then at=i end end end
	local to=at+step
	if at==0 then to=1 elseif to<1 or to>n then return end
	self:pick(self.cells[to].g)
end
-- A look tried: the mark and the name at once, his body as soon as it is dressed.
function D:try(entry,slot)
	local worn=self:wornIn(slot)
	local same=entry.item.id==worn or (worn==nil and entry.item.none)
	self.trials[slot]=if same then nil else entry
	self.pending=nil
	self.picked=(self.picked or 0)+1;self.pickedAt=os.clock()
	self:mark()
	self:say()
	local item=entry.item
	if D.GESTURE[slot] then
		self.actor:play({item.clip})
		self.actor.want=if D.SIDE[item.clip] then 56 else 14
	elseif slot=="title" or slot=="frame" or slot=="aura" or slot=="chakra" then
		self.look[slot]=item.id
		self:decorate()
	else
		self:wearing(true)
	end
end
-- (pure) What he shows: what he wears, with every look he tries over it.
function D.over(worn,paint,trials,ids)
	local out,p=table.clone(worn),paint
	for _,f in D.FAMILIES do
		for _,slot in f.slots do
			local t=trials[slot]
			if t and f.id=="outfit" then
				local a,b=ids(out,t.item.id)
				out=a
				if b~=nil then p=b end
			end
		end
	end
	return out,p
end
-- His body in these clothes. One at a time; while one is being cut, only the last one asked for is
-- kept: he turns his shoulder and pulls his sleeve for that one alone.
function D:wearing(gesture)
	local ids,paint=D.over(self.worn or {},self.wornPaint,self.trials,Preview.ids)
	local key=table.concat(ids,",").."|"..tostring(paint)
	self.next={ids=ids,paint=paint,key=key,gesture=gesture}
	if self.cutting then return end
	self.cutting=true
	task.spawn(function()
		while self.next do
			local n=self.next;self.next=nil
			if n.key==self.dressedAs and self.model and self.model.Parent then
				if n.gesture then self:please() end
				continue
			end
			local done=false
			local ok=self.actor:dress(n.ids,n.paint,function(copy)
				self.model=copy;self.dressedAs=n.key
				self:decorate()
				if n.gesture then self:please() end
				done=true
			end)
			local t0=os.clock()
			while ok and not done and os.clock()-t0<Preview.PATIENCE+1 do task.wait() end
		end
		self.cutting=false
	end)
end
-- (only for the look he stops at: going fast from one to the next, he keeps still)
function D:please()
	self.glad=(self.glad or 0)+1
	local mine,chosen=self.glad,self.picked
	task.delay(math.max(0,D.PAUSE-(os.clock()-(self.pickedAt or 0))),function()
		if mine==self.glad and chosen==self.picked and self.open and not self.next then self:pleased() end
	end)
end
function D:pleased()
	local slot=self.slot
	self.actor.want=if D.BEHIND[slot] then 205 else 24
	K.sound("cloth")
	if D.NEAR[slot] or D.BEHIND[slot] or K.reduced() then self.actor:still() else self.actor:sleeve() end
end
function D:decorate()
	local m=self.model
	if not m then return end
	local shown=self.look or {}
	local head=m:FindFirstChild("Head")
	local old=m:FindFirstChild("DressingTitle");if old then old:Destroy() end
	local title=shown.title and Shop.item(shown.title)
	if head and title and not title.none then
		local bb=K.make("BillboardGui",m,{Name="DressingTitle",Adornee=head,Size=UDim2.fromOffset(260,40),StudsOffsetWorldSpace=Vector3.new(0,1.75,0),AlwaysOnTop=true,LightInfluence=0})
		local t=K.text(bb,Menu.words(title.name),"title",C.gain,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,TextSize=22})
		K.make("UIStroke",t,{Color=C.ink3,Thickness=3})
	end
	local hl=m:FindFirstChild("DressingAura");if hl then hl:Destroy() end
	local aura=shown.aura and Shop.item(shown.aura)
	if aura and not aura.none then
		local c=auraColor(aura) or C.gain
		K.make("Highlight",m,{Name="DressingAura",FillColor=c,FillTransparency=.9,OutlineColor=c,OutlineTransparency=.1,DepthMode=Enum.HighlightDepthMode.Occluded})
	end
	local glow=m:FindFirstChild("DressingChakra",true);if glow then glow:Destroy() end
	local chakra=shown.chakra and Shop.item(shown.chakra)
	local torso=m:FindFirstChild("UpperTorso")
	if self.slot=="chakra" and chakra and torso and chakra.colors and typeof(chakra.colors.Chakra)=="Color3" then
		K.make("PointLight",torso,{Name="DressingChakra",Color=chakra.colors.Chakra,Brightness=3,Range=7,Shadows=false})
	end
end

-- The one action.
function D:act()
	if self.acting=="market" or self.acting=="shop" then
		local go=self.actions[self.acting]
		if go then go() end
	elseif self.acting=="wear" then self:wear() end
end
-- WEAR: the server decides; the knot ties when it says yes.
function D:wear()
	local slot=self.slot
	local t=self.trials[slot]
	if not (t and t.state.kind=="owned") or self.pending then return end
	local mine={id=t.item.id,slot=slot}
	self.pending=mine
	self:say()
	self.send("EquipItem",{item=t.item.id})
	task.delay(D.PATIENCE,function()
		if self.pending~=mine then return end
		self.pending=nil
		if self.open and self.slot==slot then self:say("The village said no. Nothing changed") end
	end)
end
function D:refresh(kits)
	if kits then self.kits=kits end
	if not self.open then return end
	local p=self.pending
	if p and self:wornIn(p.slot)==p.id then
		self.pending=nil;self.trials[p.slot]=nil
		K.tieSound()
		-- what he goes on trying starts from what he now wears
		if D.familyOf(p.slot)=="outfit" then self.worn,self.wornPaint=Preview.ids(self.worn or {},p.id);if self.wornPaint==nil then self.wornPaint=self.paintWas else self.paintWas=self.wornPaint end end
		self:draw();self:say()
		-- the knot falls and holds
		self.knot.near=1;self.knot.goal=0;self.knot.towards=nil;self.knot.reach=1.4;self.knot.drop=.5*self.bs;self.knot.time=.22
	else self:say() end
end

-- ------------------------------------------------------------------ moving about
-- Another kind: its things, then the page. A thing not made yet leaves the page he has.
function D:show()
	self.ask+=1
	self.picked=(self.picked or 0)+1
	local mine=self.ask
	local slot=self.slot
	-- the gesture he was in belongs to the page he leaves, and its name with it
	for s in D.GESTURE do if s~=slot then self.trials[s]=nil end end
	if self.actor.clips or (self.actor.moves and not D.GESTURE[slot]) then self.actor:still() end
	self.pending=nil
	self:go(D.NEAR[slot])
	if not D.GESTURE[slot] then self.actor.want=if D.BEHIND[slot] then 205 else 24 end
	self:decorate()
	task.spawn(function()
		if self:ready(slot,self.pages[slot] or 1,mine) and self.open and mine==self.ask then
			self:draw();self:say();self:focus()
			self:fetch(mine)
		end
	end)
end
-- The kinds he may open next, made while he looks (one at a time, given up when he moves).
function D:fetch(mine)
	for _,slot in self:kinds() do
		if mine~=self.ask or not self.open then return end
		self:ready(slot,self.pages[slot] or 1,mine,true)
	end
	local pages=self.count or 1
	for p=1,math.min(pages,3) do if mine==self.ask and self.open then self:ready(self.slot,p,mine,true) end end
end
function D:setFamily(id)
	if id==self.family then return end
	self.family=id
	local kinds=self:kinds()
	local k=self.kept[id]
	self.slot=if k and table.find(kinds,k) then k else D.opens(kinds,self:style())
	self:show()
end
function D:turnFamily(step)
	local i=1
	for n,f in D.FAMILIES do if f.id==self.family then i=n end end
	self:setFamily(D.FAMILIES[(i-1+step)%#D.FAMILIES+1].id)
end
function D:setSlot(slot)
	if self.slot==slot then return end
	self.slot=slot;self.kept[self.family]=slot
	self:show()
end
function D:turnPage(step)
	if (self.count or 1)<2 then return end
	self.pages[self.slot]=((self.pages[self.slot] or 1)-1+step)%self.count+1
	self:show()
end

-- ------------------------------------------------------------------ in, out
-- While he reads the menu: the workshop's pieces, then the cut garments, one a frame. Nothing is
-- put in the world.
function D.warm()
	if D.warming then return end
	D.warming=true
	task.spawn(function()
		pcall(Sets.prepare,D.NEEDS)
		for _,slot in D.FAMILIES[1].slots do
			local seen={}
			for _,item in Shop.inSlot(slot) do
				local cut=slot~="set" and D.cutOf(item.id)
				if cut and not seen[cut] then seen[cut]=true;pcall(Dress.template,cut);task.wait() end
			end
		end
	end)
end
-- In: everything he will see is made first; the screen he has stays until then.
function D:open_(kits)
	if self.open or self.coming or self.leaving then return end
	self.kits=kits or self.kits
	self.ask+=1
	local mine=self.ask
	self.coming=true
	local t0=os.clock()
	self.log={at=t0}
	task.delay(D.LATE,function() if self.coming and mine==self.ask then self.wait.Text="The tailor is laying out your clothes…";self.wait.Visible=true end end)
	task.spawn(function()
		local function gone() return mine~=self.ask or not (self.actions.still==nil or self.actions.still()) end
		local ok,err=pcall(function()
			Sets.prepare(D.NEEDS)
			if gone() then return end
			if not self:build() then error("the workshop's pieces are not built",0) end
			self.log.set=os.clock()-t0
			-- his body as he is now
			self.worn,self.wornPaint=Preview.worn(Players.LocalPlayer.Character)
			self.paintWas=self.wornPaint
			self.trials={};self.pending=nil
			local e=self.kits and self.kits.style and self.kits.style.equipped or {}
			self.look={title=e.title,frame=e.frame,aura=e.aura,chakra=e.chakra}
			if self.model and self.model.Parent==nil then self.dressedAs=nil end
			self.actor.angle=24;self.actor.want=nil
			self:park(true)
			self:wearing(false)
			while (self.cutting or not self.model) and not gone() and os.clock()-t0<D.GIVEUP do task.wait() end
			if gone() then return end
			if not self.model then error("his body did not come",0) end
			self:tallness()
			self.log.body=os.clock()-t0
			-- the first page
			local kinds=self:kinds()
			if not (self.slot and table.find(kinds,self.slot)) then
				local k=self.kept[self.family]
				self.slot=if k and table.find(kinds,k) then k else D.opens(kinds,self:style())
			end
			self.goal=if D.NEAR[self.slot] then 1 else 0;self.view=self.goal
			self:layout()
			if not self:ready(self.slot,self.pages[self.slot] or 1,mine) or gone() then return end
			self.log.page=os.clock()-t0
			self.eye=(D.SITE+D.PARK)*self.full:Lerp(self.bust,self.view)
			self:draw();self:say();self:hold()
			-- drawn twice where nobody looks: it is on the graphics card when it is seen
			RunService.RenderStepped:Wait();RunService.RenderStepped:Wait()
		end)
		local left=gone()
		self.coming=nil;self.wait.Visible=false
		if left then self:rest();return end
		if not ok then
			warn("[Dressing] ",err)
			self:rest()
			self.wait.Text="The workshop did not open. Try again";self.wait.Visible=true
			task.delay(3,function() if not self.coming and not self.open then self.wait.Visible=false end end)
			return
		end
		self.log.shown=os.clock()-t0
		self.coming=true
		self:drawn(function()
			self.coming=nil
			if gone() then self:rest();return end
			self:enter()
		end,function()
			-- the last step of the way in, his weight from one leg to the other: seen, not under the cloth
			if self.open and not K.reduced() then self.arrive=os.clock();self.actor:settle() end
		end)
	end)
end
-- With a pad, a choice is always in hand: the one the stitch is under.
function D:focus()
	pcall(function()
		if UIS:GetLastInputType().Name:sub(1,7)~="Gamepad" or not self.cells[1] then return end
		local cur=self:current()
		local to=self.cells[1]
		for _,c in self.cells do for _,e in c.g.entries do if cur and e.item.id==cur.item.id then to=c end end end
		GuiService.SelectedObject=to.touch
	end)
end
-- His height as he is dressed, hair and all.
function D:tallness()
	local top=-math.huge
	local base=self.actor.home.Position.Y
	for _,p in self.model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency<.9 and p.Name~="HumanoidRootPart" then
			local c=p.CFrame;local h=p.Size/2
			top=math.max(top,c.Position.Y+math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z)
		end
	end
	self.tall=if top>-math.huge then math.clamp(top-base,4.8,7.4) else D.TALL
end
-- The cut: one frame, from the village to the terrace.
function D:enter()
	if self.actions.enter then pcall(self.actions.enter) end
	self.open=true
	self:park(false)
	self.arrive=nil
	self.eye=nil;self.moved=true
	if K.reduced() then self.actor:settle(true) else self.actor:pose({{"A",0}}) end
	self:lens()
	self.root.Visible=true;self.sheet.Enabled=true
	pcall(function() RunService:UnbindFromRenderStep("NinjaDressingLens") end)
	RunService:BindToRenderStep("NinjaDressingLens",Enum.RenderPriority.Camera.Value+5,function()
		pcall(self.lens,self)
		pcall(self.actor.step,self.actor)
	end)
	self:refresh(self.kits)
	self:focus()
	task.spawn(self.fetch,self,self.ask)
end
-- Out of sight, kept for the next time; nothing asked before counts any more.
function D:rest()
	self.root.Visible=false
	if self.sheet then self.sheet.Enabled=false end
	if self.set and self.actor then
		self:park(true)
		self.eye=(D.SITE+D.PARK)*(self.full or CFrame.identity)
		if self.board and self.face then self:hold() end
	end
end
function D:cancel()
	self.ask+=1
	self.wait.Visible=false
end
function D:openAt(kits) self:open_(kits) end
function D:close()
	if self.coming then self:cancel();return end
	if not self.open then return end
	self.open=false
	self.ask+=1
	self.pending=nil;self.trials={};self.next=nil
	-- (the picture he leaves stays while the curtain is drawn)
	-- (still « shown » until it covers: the village's own lens would take the terrace from its place)
	self.leaving=true
	self:drawn(function() self.leaving=nil;self:leave() end)
end
function D:leave()
	pcall(function() RunService:UnbindFromRenderStep("NinjaDressingLens") end)
	self.actor:still()
	self:rest()
	local cam=workspace.CurrentCamera
	if cam and self.camType then
		cam.FieldOfView=self.camWas[3];cam.CFrame=self.camWas[1];cam.Focus=self.camWas[2];cam.CameraType=self.camType
	end
	self.camType=nil;self.camWas=nil
	pcall(function() if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.root) then GuiService.SelectedObject=nil end end)
	if self.onHide then pcall(self.onHide) end
end
function D:shown() return self.open or self.leaving==true end
function D:hide() self:close() end
return D
