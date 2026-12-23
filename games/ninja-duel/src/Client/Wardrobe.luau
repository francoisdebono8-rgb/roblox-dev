-- MY NINJA, the wardrobe (DESIGN 19/11, plan « vrai jeu » § 4 DESIGN 4: « tout
-- ce qu'on possède par emplacement, avec ton avatar qui tourne »). A page of
-- the manga (DA v3): on the left his own avatar turning in a case; in the
-- middle the slots, one band per slot (the slot open is the ink band); on the
-- right every piece of that slot as a card: the ones he can wear first (free
-- or owned), then the ones still to get, with where to get them (MARKET in
-- Ryō, SHOP in Robux). Wearing is the server's (EquipItem, as OutfitPanel);
-- nothing is bought here. The slots the catalogue does not have yet (mask,
-- cape, back, weapon, victory pose: DEV, Shared/Catalog) show greyed with
-- SOON, so the shape of the collection is visible from day one.
-- Presentation only. Opened by MY NINJA (the shop, OutfitPanel's ALL MY
-- THINGS); closed by X, B or Esc.
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local okShop,ShopPanel=pcall(function() return require(script.Parent.ShopPanel) end)

local W={}
W.__index=W
-- The slots, in the order they are read (the future ones after).
W.SLOTS={"set","top","bottom","arms","feet","mask","cape","back","headband","kunai","shuriken","tanto","gourd"}
-- (19/11, DEV: the catalogue has mask, cape and back now; they leave W.FUTURE by themselves)
W.FUTURE={{id="mask",name="MASK"},{id="cape",name="CAPE"},{id="back",name="ON THE BACK"},{id="weapon",name="NINJA WEAPON"},{id="pose",name="VICTORY POSE"}}
-- Two layouts (23/12, drawn at a phone's size, tools/ui: the page shrunk to .58, its
-- words 6 to 8 px high), a window's and a phone's, as the shop's: the page, his case,
-- the slot bands' column (its height the case's; a band's pitch), the pieces' cells.
function W.use(phone)
	W.PHONE=phone==true
	if W.PHONE then
		W.W,W.H=1060,500
		W.CASE={x=14,y=66,w=212}
		W.LIST={x=236,w=212}
		W.LIST_H,W.PITCH=420,{max=68,min=66}
		W.GRID={x=456,w=590,cw=184,ch=178,draw=88}
		W.CLOSE={x=1060-74,y=3,w=68,h=59}
		W.WORDS={title=38,sub=19,band=20,count=18,name=21,tag=18,worn=19}
	else
		W.W,W.H=1180,660
		W.CASE={x=28,y=96,w=330}
		W.LIST={x=372,w=244}
		W.LIST_H,W.PITCH=536,{max=50,min=42}
		-- (23/12, drawn: four columns asked for, three fitted, the fourth's place empty)
		W.GRID={x=618,w=534,cw=166,ch=186,draw=90}
		W.CLOSE={x=1180-92,y=14,w=72,h=72}
		W.WORDS={title=64,sub=18,band=18,count=16,name=18,tag=17,worn=20}
	end
end
W.use(false)
function W.pitch(n) return math.clamp(math.floor((W.LIST_H-8)/math.max(1,n)),W.PITCH.min,W.PITCH.max) end

-- Where an item is had: "worn", "owned" (free or bought), "market" (Ryō),
-- "shop" (Robux), or "earned" (a kit's tree, a master).
function W.state(style,item)
	local worn=style and style.equipped and style.equipped[item.slot]
	if worn==item.id then return "worn" end
	if item.base or (style and style.owned and style.owned[item.id]) then return "owned" end
	if item.ryo then return "market" end
	if item.robux then return "shop" end
	return "earned"
end

-- The items of a slot: what he can wear first, then the rest, catalogue order kept.
function W.items(style,slot)
	local mine,rest={},{}
	for _,item in Shop.inSlot(slot) do
		local s=W.state(style,item)
		table.insert(if s=="worn" or s=="owned" then mine else rest,item)
	end
	for _,item in rest do table.insert(mine,item) end
	return mine
end

-- How many of a slot he has (for the band: « TOP  3/5 »).
function W.count(style,slot)
	local have,all=0,0
	for _,item in Shop.inSlot(slot) do
		all+=1
		local s=W.state(style,item)
		if s=="worn" or s=="owned" then have+=1 end
	end
	return have,all
end

local function rgb(t) return Color3.fromRGB(t[1] or 0,t[2] or 0,t[3] or 0) end

function W.new(kit,gui,send,ui)
	local self=setmetatable({kit=kit,send=send,ui=ui,slot="top",tabs={},cards={}},W)
	local M=kit.MANGA
	self.M=M
	self.root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	-- (OUTILLEUR 27/11, robot humain) the page swallows clicks: none reach the screen behind
	self.root.Active=true
	self.root.ZIndex=74;self.root.Visible=false;self.root.Active=true
	local function fit()
		local v=workspace.CurrentCamera.ViewportSize
		local phone=if kit.isPhone then kit.isPhone(v) else false
		if self.phone~=phone then
			self.phone=phone
			W.use(phone);self:build()
			if self.root.Visible then self:draw() end
		end
		-- under Roblox's top bar (a phone gives the page its whole window, his name's
		-- place clear of Roblox's buttons); the whole card always in the window
		local s=if phone then kit.fitScale(v,W.W+16,W.H+14,1.15) else kit.fitScale(Vector2.new(v.X,v.Y-58),W.W+24,W.H+24,1.15)
		self.scale.Scale=s
		if phone then
			local x=if kit.clearBar then kit.clearBar((v.X-W.W*s)/2,(v.Y-W.H*s)/2,s,18,6) else 18
			self.title.Position=UDim2.fromOffset(x,6);self.stroke.Position=UDim2.fromOffset(x+2,51)
		end
	end
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end);fit()
	pcall(function()
		UIS.InputBegan:Connect(function(input,processed)
			if not self.root.Visible then return end
			if input.KeyCode==Enum.KeyCode.ButtonB or (input.KeyCode==Enum.KeyCode.Escape and not processed) then self:hide() end
		end)
	end)
	return self
end
-- The page for the layout in use (W.use): built once, and again when the window goes
-- from one to the other.
function W:build()
	local kit,M=self.kit,self.M
	local T=W.WORDS
	if self.card then self.card:Destroy() end
	self.tabs={};self.cards={};self.preview=nil
	local card=kit.frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(W.W,W.H),M.paper,0)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=75
	kit.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.card=card
	self.scale=kit.create("UIScale",card,{Scale=1})
	local function z(o,d) o.ZIndex=76+(d or 0);return o end
	self.title=z(kit.text(card,"MY NINJA",UDim2.fromOffset(28,14),UDim2.fromOffset(420,T.title),T.title,M.ink,kit.TITLE_FONT))
	self.stroke=z(kit.frame(card,UDim2.fromOffset(28,74),UDim2.fromOffset(if W.PHONE then 120 else 220,if W.PHONE then 5 else 6),M.red,0))
	self.sub=z(kit.text(card,"",UDim2.fromOffset(W.CLOSE.x-618,if W.PHONE then 14 else 30),UDim2.fromOffset(600,40),T.sub,M.mid or M.ink,kit.BODY_FONT,Enum.TextXAlignment.Right))
	-- close: big, in the corner
	self.close=z(kit.button(card,"X",UDim2.fromOffset(W.CLOSE.x,W.CLOSE.y),UDim2.fromOffset(W.CLOSE.w,W.CLOSE.h),function() self:hide() end,M.ink),2)
	self.close.TextColor3=M.cream;self.close.TextSize=if W.PHONE then 28 else 36
	-- the avatar's case, turning
	local case=z(kit.frame(card,UDim2.fromOffset(W.CASE.x,W.CASE.y),UDim2.fromOffset(W.CASE.w,W.LIST_H),M.cream,0))
	kit.create("UIStroke",case,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.case=case
	self.wornName=z(kit.text(case,"",UDim2.new(0,8,1,-58),UDim2.new(1,-16,0,48),T.worn,M.ink,kit.STRONG_FONT,Enum.TextXAlignment.Center),3)
	self.wornName.TextWrapped=true
	local okP,Preview=pcall(function() return require(script.Parent.StylePreview) end)
	if okP and Preview then
		local made,preview=pcall(Preview.new,case,UDim2.fromOffset(0,0),UDim2.new(1,0,1,-60))
		if made then self.preview=preview;preview.slot=self.slot;preview:turn(true) end
	end
	-- the slot bands
	-- (26/11, passe 2, seen in the game: fifteen bands of 50 from the top ran
	-- 190 studs under the card, TANTO cut, GOURD and the slots to come off the
	-- window) As many as fit in the case's height, smaller down to a size a
	-- finger still takes, the rest by scrolling the column.
	local bands={}
	for _,slot in W.SLOTS do if Shop.Slots[slot] then table.insert(bands,{slot,Shop.Slots[slot].name}) end end
	for _,f in W.FUTURE do if not Shop.Slots[f.id] then table.insert(bands,{f.id,f.name,true}) end end
	local pitch=W.pitch(#bands)
	local column=kit.create("ScrollingFrame",card,{Position=UDim2.fromOffset(W.LIST.x,W.CASE.y),Size=UDim2.fromOffset(W.LIST.w,W.LIST_H),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=6,ScrollBarImageColor3=M.ink,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=76})
	self.column=column
	local y=4
	local function tab(id,name,future)
		local b=z(kit.button(column,"",UDim2.fromOffset(6,y),UDim2.fromOffset(W.LIST.w-(if W.PHONE then 16 else 24),pitch-(if W.PHONE then 8 else 4)),function() if not future then self:open(id) end end,M.paper),1)
		b.AutoButtonColor=not future
		kit.create("UIStroke",b,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local label=z(kit.text(b,name,UDim2.fromOffset(12,2),UDim2.new(1,-(if W.PHONE then 66 else 80),1,-4),T.band,M.ink,kit.STRONG_FONT),2)
		label.TextScaled=true;kit.create("UITextSizeConstraint",label,{MaxTextSize=T.band,MinTextSize=12})
		local count=z(kit.text(b,"",UDim2.new(1,-74,0,0),UDim2.new(0,64,1,0),T.count,M.mid or M.ink,kit.BODY_FONT,Enum.TextXAlignment.Right),2)
		if future then b.BackgroundColor3=M.back or M.paper;label.TextColor3=M.off or M.ink;count.Text="SOON" end
		self.tabs[id]={button=b,label=label,count=count,future=future}
		y+=pitch
	end
	for _,band in bands do tab(band[1],band[2],band[3]) end
	-- the pieces: a scrolling grid
	local grid=kit.create("ScrollingFrame",card,{Position=UDim2.fromOffset(W.GRID.x,W.CASE.y),Size=UDim2.fromOffset(W.GRID.w,W.LIST_H),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=8,ScrollBarImageColor3=M.ink,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=76})
	kit.create("UIGridLayout",grid,{CellSize=UDim2.fromOffset(W.GRID.cw,W.GRID.ch),CellPadding=UDim2.fromOffset(10,10),SortOrder=Enum.SortOrder.LayoutOrder})
	kit.create("UIPadding",grid,{PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4)})
	self.grid=grid
	-- (26/11, passe 2) the look pointed at is worn by the turning copy; out of
	-- the looks, he is shown as he is
	pcall(function()
		grid.MouseLeave:Connect(function()
			if self.root.Visible and self.preview then pcall(function() self.preview:show(nil,Players.LocalPlayer.Character) end) end
		end)
	end)
end

function W:shown() return self.root.Visible end

function W:show(kits)
	if kits then self.kits=kits end
	if self.ui and self.ui.shopPanel and self.ui.shopPanel:shown() then self.ui.shopPanel:hide() end
	if self.ui and self.ui.outfitPanel and self.ui.outfitPanel.root and self.ui.outfitPanel.root.Visible then self.ui.outfitPanel:hide() end
	self.root.Visible=true
	if self.preview then pcall(function() self.preview:refresh(Players.LocalPlayer.Character) end) end
	self:draw()
	if UIS:GetLastInputType().Name:sub(1,7)=="Gamepad" then
		task.defer(function() pcall(function() GuiService.SelectedObject=self.tabs[self.slot].button end) end)
	end
end

function W:hide()
	if not self.root.Visible then return end
	self.root.Visible=false
	pcall(function()
		local selected=GuiService.SelectedObject
		if selected and selected:IsDescendantOf(self.card) then GuiService.SelectedObject=nil end
	end)
end

function W:refresh(kits)
	self.kits=kits
	if self.root.Visible then
		-- the server dressed him: the turning copy follows a moment later
		task.delay(.3,function() if self.preview and self.root.Visible then pcall(function() self.preview:refresh(Players.LocalPlayer.Character) end) end end)
		self:draw()
	end
end

function W:open(slot)
	self.slot=slot
	if self.preview then self.preview.slot=slot;self.preview.facing=self.preview.side(slot) end
	self:draw()
end

-- (pure) The keys of a look's colours, the one it is known by first.
local FIRST={Hair=1,Cloth=2,Band=3,Blade=4,Body=5}
function W.colourKeys(colors)
	local out={}
	for k in colors or {} do table.insert(out,k) end
	table.sort(out,function(a,b)
		local x,y=FIRST[a] or 9,FIRST[b] or 9
		if x~=y then return x<y end
		return tostring(a)<tostring(b)
	end)
	return out
end

local SAY={worn="WORN",owned="WEAR IT",market="MARKET",shop="SHOP",earned="EARNED"}

function W:makeCard(item)
	local kit,M=self.kit,self.M
	local style=self.kits and self.kits.style
	local s=W.state(style,item)
	local mine=s=="worn" or s=="owned"
	local b=kit.button(self.grid,"",UDim2.new(),UDim2.new(),function()
		if s=="owned" then self.send("EquipItem",{item=item.id}) end
		if item.slot=="set" and self.preview then pcall(function() self.preview:show(item.id,Players.LocalPlayer.Character) end) end
	end,if s=="worn" then M.ink else M.paper)
	b.ZIndex=77;b.AutoButtonColor=mine
	-- (26/11, passe 2: the same as the shop) a look on the body pointed at (the
	-- mouse, a pad's selection) is worn by the turning copy over his outfit
	local info=Shop.Slots[item.slot]
	if self.preview and info and (info.outfit or item.slot=="headband") then
		pcall(function()
			local function point() pcall(function() self.preview:show(item.id,Players.LocalPlayer.Character) end) end
			b.MouseEnter:Connect(point)
			b.SelectionGained:Connect(point)
		end)
	end
	kit.create("UIStroke",b,{Color=if s=="worn" then M.red else M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	-- the swatch: its colours as two blocks (the item's icon once rendered)
	local sw=kit.frame(b,UDim2.fromOffset(10,10),UDim2.new(1,-20,0,W.GRID.draw),M.cream,0)
	sw.ZIndex=78
	-- (23/12, seen in Studio: a pale hair in ink like the page, a black one lost on
	-- it) what it is known by first, its own colours whatever the page's, a thin edge
	local colours={}
	for _,k in W.colourKeys(item.colors) do table.insert(colours,item.colors[k]) end
	sw:SetAttribute("OwnColors",true)
	if #colours==0 then sw.BackgroundColor3=M.back or M.cream end
	-- (23/12, drawn, tools/ui: three blocks of colour for a tunic, NONE for bare feet)
	-- the piece on the little figure, near, on a pale plate, as in the shop
	local drawn=info and info.outfit and (item.pieces or item.none) and okShop and ShopPanel.figure
	if drawn then
		sw.BackgroundColor3=ShopPanel.PLATE;sw:SetAttribute("OwnColors",true);kit.corner(sw,4)
		drawn(kit,b,item,UDim2.fromOffset(0,0),UDim2.fromOffset(60,74),{UDim2.fromOffset(10,10),UDim2.new(1,-20,0,W.GRID.draw)})
		for _,d in b:GetChildren() do if d.Name=="Near" then d.ZIndex=79 end end
	end
	for i,c in if drawn then {} else colours do
		if i>3 then break end
		local part=kit.frame(sw,UDim2.fromScale((i-1)/math.min(#colours,3),0),UDim2.fromScale(1/math.min(#colours,3),1),rgb(c),0)
		part.ZIndex=79;part:SetAttribute("OwnColors",true)
	end
	if not drawn then kit.create("UIStroke",sw,{Color=M.cream,Transparency=.7,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	if item.none and not drawn then kit.text(sw,"NONE",UDim2.fromScale(0,0),UDim2.fromScale(1,1),20,M.off or M.ink,kit.STRONG_FONT,Enum.TextXAlignment.Center).ZIndex=80 end
	local T=W.WORDS
	local name=kit.text(b,item.name or item.id,UDim2.fromOffset(6,W.GRID.draw+13),UDim2.new(1,-12,0,if W.PHONE then 42 else 42),T.name,if s=="worn" then M.cream else M.ink,kit.STRONG_FONT,Enum.TextXAlignment.Center)
	name.ZIndex=78;name.TextScaled=true;name.TextWrapped=true
	kit.create("UITextSizeConstraint",name,{MaxTextSize=T.name,MinTextSize=11})
	local tag=kit.text(b,SAY[s],UDim2.new(0,8,1,-34),UDim2.new(1,-16,0,26),T.tag,M.cream,kit.STRONG_FONT,Enum.TextXAlignment.Center)
	tag.ZIndex=78;tag.BackgroundTransparency=0
	tag.BackgroundColor3=if s=="worn" then M.red elseif s=="owned" then M.ink else (okShop and ShopPanel.DULL or M.off or M.ink)
	-- (a phone: his price alone, « MARKET 600 RYŌ » was 6 px high)
	if s=="market" then tag.Text=string.format(if W.PHONE then "%s RYŌ" else "MARKET  %s RYŌ",tostring(item.ryo)) end
	tag.TextScaled=true;kit.create("UITextSizeConstraint",tag,{MaxTextSize=T.tag,MinTextSize=9})
	kit.create("UIPadding",tag,{PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3)})
	if not mine then b.BackgroundColor3=M.back or M.paper;name.TextColor3=M.mid or M.ink end
	return b,s
end

function W:draw()
	local style=self.kits and self.kits.style
	for id,t in self.tabs do
		if not t.future then
			local have,all=W.count(style,id)
			t.count.Text=string.format("%d/%d",have,all)
			local open=id==self.slot
			t.button.BackgroundColor3=if open then self.M.ink else self.M.paper
			t.label.TextColor3=if open then self.M.cream else self.M.ink
			t.count.TextColor3=if open then (self.M.redSoft or self.M.cream) else (self.M.mid or self.M.ink)
		end
	end
	for _,c in self.cards do c:Destroy() end
	table.clear(self.cards)
	local states={}
	for i,item in W.items(style,self.slot) do
		local b,s=self:makeCard(item)
		b.LayoutOrder=i
		table.insert(self.cards,b);states[item.id]=s
	end
	local worn=style and style.equipped and style.equipped[self.slot]
	local item=worn and Shop.item and Shop.item(worn)
	self.wornName.Text=if item then "WEARING  •  "..(item.name or worn) else "NOTHING IN THIS SLOT"
	local have,all=W.count(style,self.slot)
	self.sub.Text=string.format("%s  •  you have %d of %d",Shop.Slots[self.slot] and Shop.Slots[self.slot].name or self.slot,have,all)
	return states
end

return W
