-- The shop's STYLE preview (DA v3, DESIGN validated 14/11, Mix-Shop: « à
-- gauche, ton avatar portant la tenue survolée »). A ViewportFrame shows a
-- copy of the player's own avatar; the outfit pointed at in the grid (mouse
-- over a card, or a pad's selection) is put on the copy with the same modelled
-- pieces as in the game (Client/OutfitDress), in place of the piece he wears in
-- that slot (the rest of his outfit stays on). Presentation only: nothing is
-- bought or worn by pointing.
local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)

local Preview={}
Preview.__index=Preview

Preview.FOV=34
Preview.DISTANCE=9

local function strip(model)
	for _,d in model:GetDescendants() do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored=true;d.CanCollide=false;d.CanQuery=false;d.CanTouch=false end
	end
	for _,c in model:GetChildren() do
		-- (23/12, the playtest, F13 and F151: a sleeveless top kept the sleeves of
		-- the tunic before it, new shoes the trousers of another look) the outfit's
		-- bending sleeves and legs stand in the body itself, not in its folder
		-- (Client/OutfitDress.skinChain): they go too
		if c.Name=="NinjaOutfit" or c.Name=="NinjaOutfitMesh" or (c:IsA("BasePart") and c:GetAttribute("Skinned")) or c:IsA("Humanoid") then
			if c:IsA("Humanoid") then c.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None else c:Destroy() end
		end
	end
end

-- (26/11, passe 2, seen in the shop and at the gate: the copy kept the pose
-- his body had when it was taken, a stride, knees bent, leaning across the
-- stage) The copy stands at rest: from the root, each part put back where its
-- joint holds it without the animation's turn (a Motor6D, an accessory's
-- weld: part1 = part0 * C0 * C1⁻¹; the avatars' new joints, an
-- AnimationConstraint or a RigidConstraint, the same by their attachments; a
-- weld constraint keeps the offset it had). Returns how many parts were placed.
function Preview.rest(model)
	local root=model and model:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then return 0 end
	local links={}
	local function link(a,b,place)
		links[a]=links[a] or {}
		table.insert(links[a],{b,place})
	end
	local function joint(p0,p1,c0,c1)
		link(p0,p1,function(cf) return cf*c0*c1:Inverse() end)
		link(p1,p0,function(cf) return cf*c1*c0:Inverse() end)
	end
	for _,j in model:GetDescendants() do
		if j:IsA("JointInstance") and j.Part0 and j.Part1 then
			joint(j.Part0,j.Part1,j.C0,j.C1)
		elseif (j:IsA("AnimationConstraint") or j:IsA("RigidConstraint")) and j.Attachment0 and j.Attachment1 then
			local a0,a1=j.Attachment0,j.Attachment1
			local p0,p1=a0.Parent,a1.Parent
			if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then joint(p0,p1,a0.CFrame,a1.CFrame) end
		elseif j:IsA("WeldConstraint") and j.Part0 and j.Part1 then
			local offset=j.Part0.CFrame:ToObjectSpace(j.Part1.CFrame)
			link(j.Part0,j.Part1,function(cf) return cf*offset end)
			link(j.Part1,j.Part0,function(cf) return cf*offset:Inverse() end)
		end
	end
	local seen={[root]=true}
	local queue={root}
	local i,n=1,0
	while queue[i] do
		local part=queue[i];i+=1
		for _,l in links[part] or {} do
			local other=l[1]
			if not seen[other] and other:IsDescendantOf(model) then
				seen[other]=true
				other.CFrame=l[2](part.CFrame)
				n+=1
				table.insert(queue,other)
			end
		end
	end
	return n
end

-- A still copy of `character`, standing at rest at the origin facing the lens
-- (-z), its own outfit taken off (Preview:show puts one back on).
function Preview.copy(character)
	if not character then return nil end
	local was=character.Archivable
	character.Archivable=true
	local ok,copy=pcall(function() return character:Clone() end)
	character.Archivable=was
	if not ok or not copy then return nil end
	strip(copy)
	pcall(function() require(game:GetService("ReplicatedStorage").NinjaDuel.Face).onSkin(copy) end)
	pcall(Preview.rest,copy)
	local root=copy:FindFirstChild("HumanoidRootPart")
	if root then
		pcall(function()
			copy.PrimaryPart=root
			-- (21/11, François: « notre personnage est à l'envers », seen from
			-- the back) The lens stands at -Z looking +Z: the body faces it
			-- (its front is -Z), turned a little for a three-quarter view.
			copy:PivotTo(CFrame.new(0,3,0)*CFrame.Angles(0,math.rad(-20),0))
		end)
	end
	return copy
end

-- (26/11, passe 2, seen in the shop: the big avatar stood in his skin, his
-- outfit taken off and only the look pointed at put back, nothing at all on
-- the tabs without clothes; DEC-054: never naked) What he wears now: the
-- server's holder on his character (Server/Outfit), its items and his hair's
-- paint.
function Preview.worn(character)
	local holder=character and character:FindFirstChild("NinjaOutfit")
	local ids={}
	local list=holder and holder:GetAttribute("NinjaOutfit")
	if type(list)=="string" then
		for _,id in string.split(list,",") do if id~="" then table.insert(ids,id) end end
	end
	local paint=holder and holder:GetAttribute("NinjaHairPaint")
	return ids,(if typeof(paint)=="Color3" then paint else nil)
end
-- (pure) His outfit `worn` with the look `itemId` in place of the one of its
-- slot: a master's outfit over the pieces (the accessories, the headband and
-- the hair stay), a piece instead of a master's outfit (the base outfit where
-- that leaves nothing, as the server does), « none » takes the slot off. A hair
-- colour gives its paint. Returns the items and the paint (nil: his own).
local PIECE={top=true,bottom=true,arms=true,feet=true}
local function slotOf(id)
	local item=Shop.item(id)
	return item and item.slot
end
function Preview.ids(worn,itemId)
	local out=table.clone(worn or {})
	local item=itemId and Shop.item(itemId)
	if not item then return out,nil end
	local slot=item.slot
	if slot=="hairColor" then
		-- (false: his own colour, the paint taken off)
		local h=item.colors and item.colors.Hair
		if not h then return out,false end
		return out,(if typeof(h)=="Color3" then h else Color3.fromRGB(h[1],h[2],h[3]))
	end
	local info=Shop.Slots[slot]
	if not (info and (info.outfit or slot=="headband" or slot=="hair")) then return out,nil end
	local keep={}
	local hadSet=false
	for _,id in out do
		local s=slotOf(id)
		if s=="set" then hadSet=true end
		local drop=s==slot or (slot=="set" and not item.none and PIECE[s]) or (PIECE[slot] and s=="set")
		if not drop then table.insert(keep,id) end
	end
	if not item.none then
		if slot=="set" then table.insert(keep,1,item.id) else table.insert(keep,item.id) end
	end
	if hadSet and (PIECE[slot] or (slot=="set" and item.none)) then
		local have={}
		for _,id in keep do local s=slotOf(id) if s then have[s]=true end end
		for _,s in Shop.OutfitSlots do
			local base=Shop.BASE and Shop.BASE[s]
			if base and not have[s] then table.insert(keep,base) end
		end
	end
	return keep,nil
end

-- (26/11) His own hair on the copy: hidden under a hair style, shown without
-- one (the server hid it while he wears a style), painted his chosen colour
-- (false: his own colour, as the server keeps it aside).
function Preview.hair(model,styled,paint)
	for _,accessory in model:GetChildren() do
		local handle=accessory:IsA("Accessory") and accessory:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") and (accessory.AccessoryType==Enum.AccessoryType.Hair or handle:GetAttribute("NinjaHairHidden")~=nil) then
			if styled then handle.Transparency=1
			else
				local was=handle:GetAttribute("NinjaHairHidden")
				if type(was)=="number" then handle.Transparency=was end
				local mesh=handle:FindFirstChildOfClass("SpecialMesh")
				if paint then
					handle.Color=paint
					pcall(function() if mesh then mesh.TextureId="" elseif handle:IsA("MeshPart") then (handle::any).TextureID="" end end)
				elseif paint==false and handle:GetAttribute("NinjaHairTexture")~=nil then
					local texture=handle:GetAttribute("NinjaHairTexture")
					local color=handle:GetAttribute("NinjaHairColor")
					pcall(function() if mesh then mesh.TextureId=texture elseif handle:IsA("MeshPart") then (handle::any).TextureID=texture end end)
					if typeof(color)=="Color3" then handle.Color=color end
				end
			end
		end
	end
end

function Preview.new(parent,position,size)
	local self=setmetatable({},Preview)
	local view=Instance.new("ViewportFrame")
	view.Name="StylePreview";view.Position=position;view.Size=size
	view.BackgroundTransparency=1;view.BorderSizePixel=0
	view.Ambient=Color3.fromRGB(160,150,140);view.LightColor=Color3.fromRGB(255,244,228);view.LightDirection=Vector3.new(-.4,-1,.6)
	view.ZIndex=(parent.ZIndex or 1)+2
	view.Parent=parent
	local lens=Instance.new("Camera");lens.FieldOfView=Preview.FOV;lens.Parent=view
	lens.CFrame=CFrame.lookAt(Vector3.new(0,3.6,-Preview.DISTANCE),Vector3.new(0,2.6,0))
	view.CurrentCamera=lens
	self.view,self.lens=view,lens
	local word=Instance.new("TextLabel")
	word.Name="Coming";word.BackgroundTransparency=1;word.Text=Preview.COMING;word.TextSize=18
	word.TextColor3=Color3.fromRGB(214,204,190);word.TextTransparency=.15
	pcall(function() word.FontFace=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold) end)
	word.Size=UDim2.fromScale(1,1);word.ZIndex=view.ZIndex+1;word.Visible=false
	word.Parent=view
	self.word=word
	return self
end

-- (DESIGN 23/11) the shop's big avatar: front on, turning slowly.
Preview.SPIN=28 -- degrees per second
-- (23/12, seen in Studio: « WHO ARE YOU? » asked of a back; a hair colour, a
-- headband or a mask chosen on a neck half the time) What is worn on the face is
-- looked at from the front, a cape and what goes on the back from behind: the
-- body sways there, from one side to the other. The rest turns all the way.
Preview.SWAY=46      -- degrees, each side
Preview.SWAY_TIME=7  -- seconds, there and back
Preview.SIDES={hair="front",hairColor="front",headband="front",mask="front",cape="back",back="back"}
function Preview.side(slot) return Preview.SIDES[slot or ""] end
-- Whether a piece of a page is on the screen: it and all that holds it.
function Preview.seen(gui)
	while gui and gui:IsA("GuiObject") do
		if not gui.Visible then return false end
		gui=gui.Parent
	end
	return true
end
-- (pure) The body's angle (degrees, 0 = facing us) `dt` later, at `clock`.
function Preview.angleAt(angle,clock,dt,side)
	if side~="front" and side~="back" then return (angle+Preview.SPIN*dt)%360 end
	local want=(if side=="back" then 180 else 0)+Preview.SWAY*math.sin(clock*2*math.pi/Preview.SWAY_TIME)
	local off=(want-angle+180)%360-180
	return (angle+off*(1-math.exp(-4*dt)))%360
end
-- (pure) The body on its stage at that angle: 0, its face to the lens (Preview.fit: the
-- lens stands on its -Z side, where a body looks).
-- (23/12, seen in Studio: half a turn too many, « front » was his back; the page asked
-- « WHO ARE YOU? » of a neck, and showed the hair one chooses from behind)
function Preview.stance(angle:number):CFrame return CFrame.new(0,3,0)*CFrame.Angles(0,math.rad(angle),0) end
function Preview:turn(on)
	self.turning=on
	if on and not self.spinning then
		self.spinning=true
		pcall(function()
			self.angle=0
			local shown=false
			game:GetService("RunService").RenderStepped:Connect(function(dt)
				local seen=self.turning and Preview.seen(self.view)
				-- (23/12, seen: the page opened a second time on his back) his face first
				if seen and not shown then self.angle=if self.facing=="back" then 180 else 0 end
				shown=seen
				if not seen or not self.model then return end
				self.angle=Preview.angleAt(self.angle,os.clock(),dt,self.facing)
				self.model:PivotTo(Preview.stance(self.angle))
			end)
		end)
	end
end

-- (26/11, François at the gate's creation: « on ne voit pas l'avatar en
-- entier ») The lens takes in the whole body, head to feet, whatever his
-- height (an avatar grown to the prodigies', a tall hair style, a hat), with a
-- margin; the frame's shape (a tall card, a wide one) counts.
Preview.MARGIN=1.14
Preview.WINGS=600    -- how far under the stage a copy is dressed (studs)
Preview.PATIENCE=3   -- after this long he comes as he is (s)
-- (23/12, seen in Studio: the creation opened on a bare body, ten seconds) nobody
-- on the stage yet: he is waited for longer, and a word says it
Preview.FIRST=12
Preview.COMING="GETTING DRESSED…"
-- (pure) Where the lens stands and looks for a body's box (its centre and
-- size, the body facing -Z) in a frame `aspect` wide for 1 high.
function Preview.fit(center,size,aspect,fov)
	local tanV=math.tan(math.rad((fov or Preview.FOV)/2))
	local half=size.Y/2*Preview.MARGIN
	local wide=math.max(size.X,size.Z)/2*Preview.MARGIN
	local dist=math.max(half/tanV,wide/(tanV*math.max(aspect or 1,.2)))+math.max(size.X,size.Z)/2
	local eye=center+Vector3.new(0,size.Y*.04,-dist)
	return CFrame.lookAt(eye,center)
end
function Preview:frame()
	local model=self.model
	if not model then return end
	local ok,cf,size=pcall(function() return model:GetBoundingBox() end)
	if not ok or not cf then return end
	local abs=self.view.AbsoluteSize
	local aspect=if abs.Y>1 then abs.X/abs.Y else 1
	self.lens.CFrame=Preview.fit(cf.Position,size,aspect)
end

-- (20/12, DEC-061/062) The garments the server publishes
-- (ReplicatedStorage.NinjaWear[<item id>], Server/Garment): what the copy
-- wears of them follows `ids` - the ones not in it come off (the piece being
-- tried replaces his), the ones in it are put on. Returns the ids worn this
-- way, which OutfitDress then leaves alone (the holder's NinjaLayered).
-- `templates(id)` -> the item's Accessory templates or nil.
function Preview.layered(copy,ids,templates)
	local want={}
	for _,id in ids do want[id]=true end
	local have={}
	for _,c in copy:GetChildren() do
		local item=c:IsA("Accessory") and c:GetAttribute("NinjaItem")
		if item then
			if want[item] then have[item]=true else c:Destroy() end
		end
	end
	local hum=copy:FindFirstChildOfClass("Humanoid")
	local done={}
	for _,id in ids do
		local list=templates(id)
		if list and #list>0 then
			table.insert(done,id)
			if not have[id] then
				for _,template in list do
					local a=template:Clone()
					a:SetAttribute("NinjaItem",id)
					a:SetAttribute("NinjaOutfit","layered:"..id)
					local ok=hum and pcall(function() hum:AddAccessory(a) end)
					if not ok then a.Parent=copy end
				end
			end
		end
	end
	return done
end
function Preview.published(id)
	local wear=game:GetService("ReplicatedStorage"):FindFirstChild("NinjaWear")
	local folder=wear and wear:FindFirstChild(id)
	return folder and folder:GetChildren() or nil
end

-- The avatar shown again as he is now (his own outfit), from his character.
function Preview:refresh(character)
	self.key=nil
	return self:show(nil,character)
end

-- The look `itemId` on the copy, over the rest of his outfit (nil: his own
-- outfit, as he is). `whole`: `itemId` is a whole outfit (a comma list, the
-- gate's card), worn as it is; `paint`: the hair's colour.
function Preview:show(itemId,character,paint,whole)
	-- (what he wears counts: re-dressed by the server, his copy is taken again)
	local worn,wornPaint=Preview.worn(character)
	-- (nothing pointed at: the slot his page has open, `self.slot`)
	if not whole then self.facing=Preview.side(if itemId then slotOf(itemId) else self.slot) end
	local key=(if whole then "=" else "")..tostring(itemId)..tostring(paint).."|"..table.concat(worn,",")..tostring(wornPaint)
	if key==self.key and (self.model or self.coming) then return true end
	local copy=Preview.copy(character)
	if not copy then
		self.key=nil;self.item=nil;self.coming=nil
		if self.model then self.model:Destroy();self.model=nil end
		return false
	end
	-- (23/12, the playtest F150 F155: naked and bald with one sleeve each time a card
	-- was pointed at, two bodies in one after a purchase) The new copy is dressed out
	-- of the lens's sight; the one on show stays until it is ready.
	self.serial=(self.serial or 0)+1
	local mine=self.serial
	if self.coming then self.coming:Destroy() end
	self.coming=copy
	self.word.Visible=self.model==nil
	pcall(function() copy:PivotTo(CFrame.new(0,-Preview.WINGS,0)) end)
	copy.Parent=self.view
	local function enter()
		if self.serial~=mine or self.coming~=copy then return end
		self.coming=nil
		self.word.Visible=false
		local old=self.model
		self.model=copy
		pcall(function() copy:PivotTo(Preview.stance(if self.turning then self.angle or 0 else -20)) end)
		if old then old:Destroy() end
		self:frame()
	end
	self.key=key
	self.item=itemId
	local ids,itemPaint
	if whole then
		ids={}
		for _,id in string.split(tostring(itemId or ""),",") do if id~="" then table.insert(ids,id) end end
	else
		ids,itemPaint=Preview.ids(worn,itemId)
	end
	if itemPaint==false then paint=paint or false else paint=paint or itemPaint or wornPaint end
	local styled=false
	for _,id in ids do if slotOf(id)=="hair" then styled=true end end
	pcall(Preview.hair,copy,styled,paint)
	local okLayered,layered=pcall(Preview.layered,copy,ids,Preview.published)
	if #ids==0 then enter();return true end
	local holder=Instance.new("Model")
	holder.Name="NinjaOutfit";holder:SetAttribute("NinjaOutfit",table.concat(ids,","));holder:SetAttribute("NinjaPreview",true)
	if okLayered and #layered>0 then holder:SetAttribute("NinjaLayered",table.concat(layered,",")) end
	-- (DESIGN 26/11) the gate's creation: several pieces (a comma list) and the hair's paint
	if typeof(paint)=="Color3" then holder:SetAttribute("NinjaHairPaint",paint) end
	holder.Parent=copy
	task.spawn(function()
		pcall(function() require(script.Parent.OutfitDress).wear(holder) end)
		-- the copy is still: its new pieces too; the lens takes them in
		if self.coming==copy or self.model==copy then
			for _,d in copy:GetDescendants() do if d:IsA("BasePart") then d.Anchored=true end end
			if self.model==copy then self:frame() else enter() end
		end
	end)
	-- (a piece that never comes does not leave the stage empty)
	pcall(function() task.delay(if self.model then Preview.PATIENCE else Preview.FIRST,enter) end)
	return true
end

return Preview
