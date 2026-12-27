-- The gate's creation (DESIGN, passe 2, 26/11, DEC-054): at Konoha's great
-- gate he makes his ninja — outfit, hair, its colour, headband — on his own
-- Roblox avatar, big in the middle, turning. A manga spread: the four steps
-- as tabs on the left (one done → the next), the choices as cards on the
-- right, ENTER KONOHA at the bottom. Nothing is bought here: the starter
-- pieces (Catalog `base`) and one hair style and one colour, given at the gate.
--
-- (27/12, the DESIGN's V8) With his pages on, Client/CreatorInk is what he sees: this one still
-- knows what can be chosen, keeps what he chose and sends it.
--
-- Contract with the DEV: the client calls CreatorPanel:show() at the gate;
-- ENTER KONOHA sends "Create" {top, bottom, feet, headband, hair, hairColor}
-- (item ids; hair "" = his own Roblox hair). The server equips them, gives
-- the chosen hair and colour, then opens the gate.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Text=require(Shared.Text)
-- (CM 26/11) the words: Shared/Banter.Creation
local okB,Banter=pcall(function() return require(Shared.Banter) end)
local W=(okB and Banter.Creation) or {title="WHO ARE YOU?",sub="",random="RANDOM",confirm="THAT'S ME",quips={}}

local C={}
C.__index=C
C.WORDS=W
-- Where everything stands, {x, y, width, height, text}: on a window, on a phone
-- on its side (23/12: the page shrank whole, its words at 7 px). `tab`'s last is
-- the step from one to the next; `room`, the margin round the page.
C.LAYOUT={
	wide={W=1240,H=700,room=24,bar=58,title={28,8,560,72,68},line={28,76,220,7},sub={600,34,600,30,20},
		tab={28,112,250,58,30,70},stage={300,96,400,580},body={724,96,488,502},random={28,614,250,66,34},
		next={724,614,200,66,34},enter={936,614,276,66,40},cols=4,cell={84,100},word=15,said=22},
	-- (the title right of Roblox's own buttons)
	phone={W=1000,H=470,room=14,bar=0,title={168,2,300,50,42},line={168,50,130,5},sub={470,16,510,26,18},
		tab={18,66,200,62,26,68},stage={230,64,260,390},body={504,64,482,318},random={18,392,200,64,30},
		next={504,392,160,64,30},enter={676,392,310,64,36},cols=4,cell={84,92},word=16,said=20},
}
-- (pure) A phone on its side, or a window as small.
function C.layout(viewport) return C.LAYOUT[if viewport.Y<560 and viewport.X>viewport.Y then "phone" else "wide"] end
C.STEPS={
	{id="outfit",name="OUTFIT",slots={"top","bottom","feet"}},
	{id="hair",name="HAIR",slots={"hair"}},
	{id="color",name="COLOUR",slots={"hairColor"}},
	{id="headband",name="HEADBAND",slots={"headband"}},
}

-- ------------------------------------------------------------------ pure
-- The choices of a slot at the gate: the starter pieces; every hair style and
-- colour (one given here); hair also offers his own.
-- (pure) The colour a piece is known by: its hair, cloth or band, else its first in
-- the alphabet (23/12: « NINJA SANDALS: NONE », their colour is named Sandal).
function C.colorOf(item)
	local c=item.colors
	if not c then return nil end
	if c.Hair or c.Cloth or c.Band then return c.Hair or c.Cloth or c.Band end
	local keys={}
	for k in c do table.insert(keys,k) end
	table.sort(keys)
	return c[keys[1] or ""]
end
-- (27/12: only what the server gives there (Server/Progression.createPicks). « ANBU SILVER » and « VOID PURPLE », sold
-- for Robux, could be chosen, and he came into the village with his own colour; « YOUR OWN HAIR », the shop's way to
-- take a style off, was a second « MY OWN HAIR »)
function C.given(item):boolean
	if item.hidden then return false end
	if item.slot=="hair" then return item.ryo~=nil end
	return item.base==true or (item.slot=="hairColor" and item.ryo~=nil)
end
function C.options(slot)
	local out={}
	if slot=="hair" then table.insert(out,{id="",name="MY OWN HAIR"}) end
	for _,item in Shop.Items do
		if item.slot==slot and C.given(item) then
			table.insert(out,{id=item.id,name=Text.upper(item.name),color=C.colorOf(item)})
		end
	end
	return out
end
-- The first choice of each slot (his default).
function C.defaults()
	local out={}
	for _,step in C.STEPS do
		for _,slot in step.slots do
			local o=C.options(slot)
			out[slot]=o[1] and o[1].id or ""
		end
	end
	return out
end
-- RANDOM: one of each (pure; rng a Random).
function C.random(rng)
	local out={}
	for _,step in C.STEPS do
		for _,slot in step.slots do
			local o=C.options(slot)
			local n=if #o>0 then (if rng and rng.NextInteger then rng:NextInteger(1,#o) else math.random(1,#o)) else 0
			out[slot]=if n>0 then o[n].id else ""
		end
	end
	return out
end
-- What the preview wears (comma list) and the hair's paint. `slots`: only these.
function C.wearing(picks,slots)
	local ids={}
	for _,slot in slots or {"top","bottom","feet","headband","hair"} do
		local id=picks[slot]
		if id and id~="" then table.insert(ids,id) end
	end
	local paint=nil
	local c=picks.hairColor and Shop.item(picks.hairColor)
	if c and c.colors and c.colors.Hair then
		local h=c.colors.Hair
		paint=if typeof(h)=="Color3" then h else Color3.fromRGB(h[1],h[2],h[3])
	end
	return table.concat(ids,","),paint
end

-- (pure) What stands where a choice has no colour of its own: his own hair and
-- colour, or nothing at all.
function C.blank(slot):string return if slot=="hair" or slot=="hairColor" then "YOURS" else "NONE" end
-- (pure) The name of what he picked at a step (its first slot), under its name.
function C.picked(picks,step):string
	local slot=step.slots[1]
	for _,o in C.options(slot) do if o.id==picks[slot] then return o.name end end
	return ""
end

-- ------------------------------------------------------------------ page
function C.new(kit,gui,send)
	local self=setmetatable({kit=kit,gui=gui,send=send,drawn={},picks=C.defaults(),step=1},C)
	self.M=kit.MANGA
	self:build()
	return self
end
-- The page at the size of this screen (built again if a window changes class).
function C:build()
	local v=workspace.CurrentCamera.ViewportSize
	local L=C.layout(v)
	if self.L==L then return end
	local open=self.root~=nil and self.root.Visible
	if self.root then self.root:Destroy();table.clear(self.drawn);self.preview=nil end
	self.L=L
	local kit,gui,M=self.kit,self.gui,self.M
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	local function at(r) return UDim2.fromOffset(r[1],r[2]),UDim2.fromOffset(r[3],r[4]) end
	self.root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.2)
	self.root.ZIndex=78;self.root.Visible=open;self.root.Active=true;self.root.Name="Creator"
	local card=kit.frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(L.W,L.H),M.paper,0)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=79
	kit.create("UIStroke",card,{Color=M.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local scale=kit.create("UIScale",card,{Scale=1})
	self.scale=scale
	if not self.watching then
		self.watching=true
		pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:fit() end) end)
	end
	self:fit()
	self.card=card
	local function z(o,d) o.ZIndex=80+(d or 0);return o end
	local p,s=at(L.title);z(kit.text(card,W.title,p,s,L.title[5],M.ink,kit.TITLE_FONT))
	p,s=at(L.line);z(kit.frame(card,p,s,M.red,0))
	p,s=at(L.sub);z(kit.text(card,W.sub or "",p,s,L.sub[5],M.mid or M.ink,kit.VOICE_FONT or kit.BODY_FONT))
	-- the steps
	-- (23/12, F16: the open one hardly showed) the open one in his chakra (the red
	-- of a button: Client/InkSkin), each with what he picked under its name
	self.tabs,self.tabPick={},{}
	for i,step in C.STEPS do
		local T=L.tab
		local b=z(kit.button(card,"",UDim2.fromOffset(T[1],T[2]+(i-1)*T[6]),UDim2.fromOffset(T[3],T[4]),function() self.step=i;self:draw() end,M.paper),1)
		kit.create("UIStroke",b,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local name=z(kit.text(b,i.."  "..step.name,UDim2.fromOffset(16,2),UDim2.new(1,-22,0,T[4]*.6),T[5],M.ink,kit.TITLE_FONT),2)
		local pick=z(kit.text(b,"",UDim2.new(0,16,0,T[4]*.6),UDim2.new(1,-22,0,T[4]*.32),L.word,M.mid or M.ink,STRONG),2)
		pick.TextTruncate=Enum.TextTruncate.AtEnd
		self.tabs[i]=b;self.tabPick[i]={name=name,pick=pick}
	end
	-- the avatar, big, turning, on a paper stage
	p,s=at(L.stage)
	local stage=z(kit.frame(card,p,s,M.back or M.paper,0))
	kit.create("UIStroke",stage,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.stage=stage
	pcall(function()
		local Preview=require(script.Parent.StylePreview)
		self.preview=Preview.new(stage,UDim2.fromOffset(0,0),UDim2.fromScale(1,1))
		self.preview:turn(true)
	end)
	-- the choices
	-- (OUTILLEUR 27/11: the 5th row under NEXT, HAIR and COLOUR off the screen)
	-- the choices scroll, in four columns that fit, above the buttons
	-- (23/12, F17: its bar was ink on ink, and the first row's edges were cut)
	p,s=at(L.body)
	self.body=kit.create("ScrollingFrame",card,{Position=p,Size=s,BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=6,ScrollBarImageColor3=M.cream,ScrollBarImageTransparency=.35,CanvasSize=UDim2.fromOffset(0,0),ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=80})
	-- RANDOM, and its quip under the avatar
	p,s=at(L.random)
	self.randomButton=z(kit.button(card,W.random,p,s,function() self:randomize() end,M.paper),1)
	self.randomButton.Font=kit.TITLE_FONT;self.randomButton.TextSize=L.random[5];self.randomButton.TextColor3=M.ink
	kit.create("UIStroke",self.randomButton,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.quip=z(kit.text(stage,"",UDim2.new(0,8,1,-50),UDim2.new(1,-16,0,46),L.said,M.ink,kit.VOICE_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center),3)
	self.quip.TextWrapped=true;self.quip.TextScaled=true
	kit.create("UITextSizeConstraint",self.quip,{MaxTextSize=L.said,MinTextSize=12})
	-- (DEV 26/11, seen in the game: NEXT, at 724 and 200 wide, covered the
	-- start of THAT'S ME) side by side, 12 apart
	p,s=at(L.enter)
	self.enter=z(kit.button(card,W.confirm,p,s,function() self:finish() end,M.red),1)
	self.enter.Font=kit.TITLE_FONT;self.enter.TextSize=L.enter[5];self.enter.TextColor3=M.cream
	p,s=at(L.next)
	self.next=z(kit.button(card,"NEXT",p,s,function() self.step=math.min(#C.STEPS,self.step+1);self:draw() end,M.ink),1)
	self.next.Font=kit.TITLE_FONT;self.next.TextSize=L.next[5];self.next.TextColor3=M.cream
	if open then self:draw() end
end
function C:fit()
	local v=workspace.CurrentCamera.ViewportSize
	if self.card and C.layout(v)~=self.L then self:build();return end
	local L=self.L
	self.scale.Scale=self.kit.fitScale(Vector2.new(v.X,v.Y-L.bar),L.W+L.room,L.H+L.room,1.1)
end

-- The DESIGN's page, when his pages are on (Client/PageKit); made the first time.
function C:page()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if not on then return nil end
	if self.leaf==nil then
		local ok,page=pcall(function() return require(script.Parent.CreatorInk).new(self) end)
		if not ok then warn("[CreatorPanel] "..tostring(page)) end
		self.leaf=ok and page or false
	end
	return self.leaf or nil
end
function C:shown() return self.root.Visible or (self.leaf~=nil and self.leaf~=false and self.leaf:shown()) end
-- The lens is that page's own (Client/HubClient leaves it alone).
function C:holds():boolean return self.leaf~=nil and self.leaf~=false and self.leaf:holds() end
-- (DEV 26/11, seen at the gate: the card opens while he still runs, and the
-- copy kept his stride, leaning across the stage) The copy stands at rest
-- whatever his body was doing (Client/StylePreview.rest): drawn once.
function C:show()
	local page=self:page()
	if page then self.root.Visible=false;page:show() return end
	self:fit()
	self.root.Visible=true;self:draw()
end
function C:hide()
	self.root.Visible=false
	if self.leaf then self.leaf:hide() end
end
function C:pick(slot,id) self.picks[slot]=id;self.quip.Text="";self:draw() end
-- One of each, by chance.
function C:roll(rng)
	if not rng then pcall(function() rng=Random.new() end) end
	if rng and not rng.NextInteger then rng=nil end
	self.picks=C.random(rng)
	return rng
end
function C:randomize(rng)
	rng=self:roll(rng)
	local q=W.quips or {}
	local line=if rng and okB and Banter.pick then Banter.pick(q,self.lastQuip,rng) else q[math.random(1,math.max(1,#q))]
	self.lastQuip=line
	self.quip.Text=line or ""
	self:draw()
end
function C:finish()
	self.send("Create",{top=self.picks.top,bottom=self.picks.bottom,feet=self.picks.feet,headband=self.picks.headband,hair=self.picks.hair or "",hairColor=self.picks.hairColor})
	self:hide()
end
function C:draw()
	local kit,M,L=self.kit,self.M,self.L
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	for i,b in self.tabs do
		b.BackgroundColor3=if i==self.step then M.red else M.paper
		local T=self.tabPick[i]
		T.name.TextColor3=if i==self.step then M.cream else M.ink
		T.pick.TextColor3=if i==self.step then M.cream else (M.mid or M.ink)
		T.pick.Text=C.picked(self.picks,C.STEPS[i])
	end
	self.next.Visible=self.step<#C.STEPS
	for _,d in self.drawn do d:Destroy() end
	table.clear(self.drawn)
	local step=C.STEPS[self.step]
	-- (his face in sight while he picks what goes round it)
	if self.preview then pcall(function() self.preview.facing=require(script.Parent.StylePreview).side(step.slots[1]) end) end
	-- (4 px in: the frame cut the edges of the first row and column)
	local IN=4
	local y=IN
	for _,slot in step.slots do
		if #step.slots>1 then
			local head=kit.text(self.body,Text.upper((Shop.Slots[slot] and Shop.Slots[slot].name) or slot),UDim2.fromOffset(IN,y),UDim2.new(1,-IN,0,24),20,M.red,STRONG)
			head.ZIndex=81;table.insert(self.drawn,head);y+=28
		end
		local opts=C.options(slot)
		local per=L.cols
		local cw=math.floor((L.body[3]-IN-14-(per-1)*10)/per)
		local ch=if #step.slots>1 then L.cell[1] else L.cell[2]
		for i,o in opts do
			local col,row=(i-1)%per,(i-1)//per
			local on=self.picks[slot]==o.id
			local cell=kit.button(self.body,"",UDim2.fromOffset(IN+col*(cw+10),y+row*(ch+10)),UDim2.fromOffset(cw,ch),function() self:pick(slot,o.id) end,if on then M.ink else M.paper)
			cell.ZIndex=81;table.insert(self.drawn,cell)
			kit.create("UIStroke",cell,{Color=if on then M.red else M.ink,Thickness=if on then 4 else 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			-- (23/12, F14: a white swatch was painted ink with the pages, a black one
			-- was lost on them) its own colour whatever the page's, a cream edge; an
			-- empty one says what it is
			local c=o.color
			local sw=kit.frame(cell,UDim2.fromOffset(10,10),UDim2.new(1,-20,0,ch-58),if not c then M.ink elseif typeof(c)=="Color3" then c else Color3.fromRGB(c[1],c[2],c[3]),if c then 0 else 1)
			sw.Name="Swatch";sw:SetAttribute("OwnColors",true)
			sw.ZIndex=82;kit.corner(sw,4)
			kit.create("UIStroke",sw,{Color=M.cream,Transparency=if c then .7 else .55,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			if not c then
				local none=kit.text(sw,C.blank(slot),UDim2.fromScale(0,0),UDim2.fromScale(1,1),13,M.ink,STRONG,Enum.TextXAlignment.Center)
				none.ZIndex=83
			end
			-- (« GENIN TUNIC • NAVY »: the piece on a line, its colour under it, no dot
			-- alone at the start of a line)
			local t=kit.text(cell,(string.gsub(o.name,"%s*•%s*","\n")),UDim2.new(0,6,1,-44),UDim2.new(1,-12,0,38),L.word,if on then M.cream else M.ink,STRONG,Enum.TextXAlignment.Center)
			t.ZIndex=82;t.TextWrapped=true;t.TextScaled=true
			kit.create("UITextSizeConstraint",t,{MaxTextSize=L.word,MinTextSize=9})
		end
		y+=math.ceil(#opts/per)*(ch+10)+8
	end
	self.body.CanvasSize=UDim2.fromOffset(0,y)
	-- the avatar wears it
	pcall(function()
		local player=game:GetService("Players").LocalPlayer
		local ids,paint=C.wearing(self.picks)
		if self.preview and player.Character then
			self.preview:show(ids,player.Character,paint,true)
		end
	end)
	return step
end

return C
