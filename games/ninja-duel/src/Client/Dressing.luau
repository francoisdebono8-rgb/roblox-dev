-- (DESIGN 26/12, V4 validated by François: « La V4 devient notre référence artistique commune »)
-- Screen 12, the dressing room: the tailor's workshop on the village's great street. The room is the
-- menu, and it is the very room of the picture (tools/design/atelier_v5: one set of meshes for both):
--   * the curtain in the doorway: a width of cloth for each kind of look; the one he is in is of
--     linen and hangs lower;
--   * the rail: what he can wear, on its hanger, turned on its side; the one he looks at faces him,
--     bigger. A gesture is brushed on a width of linen; what goes on the head stands on a shelf;
--   * the colours of a cut are rolls of its cloth, on the chest.
-- Over the picture, only what is read (Client/Ink): the three pages, the name in Lame, its state,
-- his purse, and one red stroke, the one thing to press. No panel, no frame, no card.
-- The lens never moves; to look at his head from near, he comes. Every move is a critically damped
-- spring, taken over from where it is (D.spring).
-- Nothing appears in front of him: the room, his body and the first things of the rail are made out
-- of sight while the screen he comes from stays (Dressing:open_); every wait carries its number and
-- comes to nothing if he has moved on (self.ask).
-- Every decision is the server's (EquipItem); prices and states come from Shared/Shop; gestures and
-- garments are the ANIMATEUR's (Client/AuthoredMotion, Shared/OutfitMeshes). Presentation only.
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
local I=require(script.Parent.Ink)
if K.enabled() then pcall(function() require(script.Parent.Cloth).wear() end) end
local okO,Outfits=pcall(function() return require(Shared.OutfitMeshes) end)
if not okO then Outfits=nil end
local okP,ShopPanel=pcall(function() return require(script.Parent.ShopPanel) end)
if not okP then ShopPanel=nil end

local D={}
D.__index=D
-- Where the room stands (its floor, facing the reader): on the great street, past a row of its lanterns,
-- the market's stalls and the people in its doorway.
D.SITE=CFrame.new(-14,15.5,-3199)
D.PARK=Vector3.new(0,900,0) -- where it waits, out of any view, between two visits
D.STEP=.16 -- the board he stands on
D.CHEST=Vector3.new(0,1.65,3.43) -- the top of the chest, where the rolls stand
-- the light of the picture (tools/design/atelier_v5: the same sides)
D.LIGHTS={
	{at=Vector3.new(-9.5,9.6,-11),to=Vector3.new(1.5,2.2,3),power=1.6,range=40,angle=70,color=Color3.fromRGB(255,236,214),shadows=true},
	{at=Vector3.new(9.5,7.5,-8),to=Vector3.new(2.5,3.2,2),power=.5,range=26,angle=80,color=Color3.fromRGB(214,226,250)},
	-- (26/12) from the lens, soft: a navy cloth keeps its folds, a face its colour
	{at=Vector3.new(0,4.8,-15),to=Vector3.new(2.2,3.2,2),power=.5,range=32,angle=58,color=Color3.fromRGB(255,244,232)},
}
D.FAMILIES={
	{id="outfit",name="Outfit",slots={"set","top","bottom","arms","feet","headband","mask","cape","back","hair","hairColor"}},
	{id="expression",name="Expression",slots={"victory","emote","aura","chakra"}},
	{id="identity",name="Identity",slots={"title","frame"}},
}
D.SHORT={set="Sets",top="Top",bottom="Legs",arms="Arms",feet="Feet",headband="Band",mask="Mask",cape="Cape",back="Back",hair="Hair",hairColor="Dye",victory="Victory",emote="Emote",aura="Aura",chakra="Chakra",title="Title",frame="Frame"}
D.NEEDS={"AtRoom","AtRod","AtPan","AtLinen","AtRoll","AtHanger","AtShelf","UiTete","UiBobine","UiEcheveau"}
D.GESTURE={victory=true,emote=true}
-- what is looked at from near: his bust
D.NEAR={hair=true,hairColor=true,headband=true,mask=true}
-- (a phone's picture stops at his thighs: for his trousers and his shoes he steps back onto the tailor's step, seen whole)
D.LOW={bottom=true,feet=true}
-- what stands on the shelf (shoes and guards do not hang)
D.SHELF={arms=true,hair=true,headband=true,mask=true,feet=true}
-- what is worn behind
D.BEHIND={cape=true,back=true}
D.TURN=24
-- a gesture is seen from the side that opens it (D.moment looks for it); these two, in profile
D.SIDE={["Victory.Bow"]=78,["Emote.PushUps"]=78}
D.SIDES={10,42,-34}
D.ROUND={10,42,-34,82,-82} -- where his face is looked for: he may turn his back and look over his shoulder
D.GLOW={AuraEmber=Color3.fromRGB(255,120,40),AuraStorm=Color3.fromRGB(110,150,255),AuraLegend=Color3.fromRGB(232,185,96)}
D.INK=Color3.fromRGB(37,50,55) -- the ink, as neon shows it: a shade lighter
D.DRAWN={["Victory.NiceGuy"]="ink_nice",["Victory.CalmSeal"]="ink_seal",["Victory.TooEasy"]="ink_easy",["Victory.ToTheSky"]="ink_sky",["Victory.NotTired"]="ink_tired",["Victory.StillHungry"]="ink_hungry",["Victory.KunaiTwirl"]="ink_twirl",["Victory.Bow"]="ink_bow",["Emote.Laugh"]="ink_laugh",["Emote.HandSeals"]="ink_signs",["Emote.Stretch"]="ink_stretch",["Emote.Meditate"]="ink_meditate",["Emote.PushUps"]="ink_pushups",["Emote.Wave"]="ink_wave"}
D.PAN=Color3.fromRGB(33,43,82) -- the curtain: the night of the menu, as this light shows it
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
		-- (31/12) what comes with a pass nobody can buy yet is not promised
		local passless=item.earned=="vip" and state.kind=="earn" and not Shop.shown(((Config.Shop or {}).Passes or {}).VIP)
		table.insert(out[if passless then "later" else D.group(state)],{item=item,state=state})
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
function D.amount(n) return if ShopPanel and ShopPanel.amount then ShopPanel.amount(n) else tostring(n) end
-- (pure) The three words of a look's place, the same everywhere (under the rail, under the name): worn,
-- his, or what it costs. The words, then the sign before them ("check", "ryo", nil).
function D.tag(state,worn:boolean,used:string?):(string,string?)
	if worn then return used or "Worn","check" end
	local k=state and state.kind
	if k=="ryo" then return D.amount(state.price),"ryo" end
	if k=="robux" then return "Robux",nil end
	if k=="earn" then return "To earn",nil end
	return "Yours",nil
end
-- (pure) What the label says of a look: the words under its name, the action's words (nil: none),
-- where the action goes ("wear", "market", "shop").
function D.says(entry,slot,ryo)
	if not entry then return "",nil,nil end
	local s=entry.state
	if s.kind=="equipped" then return if D.familyOf(slot)=="outfit" then "Worn" else "In use",nil,nil end
	if s.kind=="owned" then return if D.familyOf(slot)=="outfit" then "Yours to wear" else "Yours to use",if D.familyOf(slot)=="outfit" then "Wear it" else "Use it","wear" end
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
local function rgb(c) return if typeof(c)=="Color3" then c elseif type(c)=="table" and #c==3 then Color3.fromRGB(c[1],c[2],c[3]) else nil end
local function colorsOf(item)
	local out={}
	local cut=D.cutOf(item.id)
	for _,e in cut and Dress.template(cut) or {} do out[e.slot]=Dress.color(item,cut,e.slot) end
	for k,v in item.colors or {} do out[k]=rgb(v) or out[k] end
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
	self.sized=nil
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
-- Its origin where it hangs: the middle of its top (its foot for what stands on the shelf), its
-- turn taken once and for all.
function Pin:hang(foot,form)
	-- (`form`: how many of its parts are the head form: it is what stands, and what gives the size)
	if form then local all=self.parts;self.parts=table.move(all,1,form,1,{});self:measure();self.parts=all;self.size*=Vector3.new(1.3,1.24,1) else self:measure() end
	local R=CFrame.Angles(0,math.rad(self.turn),0)
	local o=self.centre+Vector3.new(0,if foot then -self.size.Y/2/(if form then 1.24 else 1) else self.size.Y/2,0)
	for _,e in self.parts do e.cf=CFrame.new(-o)*R*e.cf end
	self.turn=0;self.centre-=o;self.o=CFrame.identity
	return self
end
-- Where it goes, at what size (a number, or by axis): its parts are added to one bulk move.
function Pin:put(at,parts,cfs,k)
	k=k or self.k or 1
	local base=at*(self.o or CFrame.identity)
	local axis=typeof(k)=="Vector3"
	local again=self.sized~=k
	for _,e in self.parts do
		if again then e.p.Size=e.size*k end
		table.insert(parts,e.p);table.insert(cfs,base*(CFrame.new(e.cf.Position*k)*e.cf.Rotation))
	end
	self.sized=k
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
-- The tailor's hanger in a garment's shoulders, or his hook alone over what has none.
local SHOULDERS={top=true,set=true,cape=true,back=true}
local function hung(pin,slot,body)
	local list=Sets.built.AtHanger or {}
	local bar;for _,e in list do if e.name=="Hanger" then bar=e end end
	if not bar then return pin:hang() end
	local torso=body and body:FindFirstChild("UpperTorso")
	local wide=torso and torso.Size.X/2 or 1
	local at
	if SHOULDERS[slot] and torso then at=torso.Position+Vector3.new(0,torso.Size.Y/2-.12,0)
	elseif #pin.parts>0 then pin:measure();at=Vector3.new(0,pin.centre.Y+pin.size.Y/2-.30,0);at=(CFrame.Angles(0,math.rad(pin.turn),0):Inverse()*CFrame.new(pin.centre.X,0,pin.centre.Z)).Position+at
	else at=Vector3.zero end
	for _,e in list do
		if e.name=="Hanger" and not (SHOULDERS[slot] or #pin.parts==0) then continue end
		local p=pin:add(e.part,CFrame.new(at)*CFrame.Angles(0,math.rad(-pin.turn),0)*CFrame.new(e.o-bar.o))
		if e.name=="Hanger" then p.Size*=Vector3.new(wide,1,1);pin.parts[#pin.parts].size=p.Size end
	end
	return pin:hang()
end
-- The garment of a look, alone (yields the first time a cut is asked for).
function D:garment(item,slot,g)
	local body=self:form()
	if not body then return nil end
	local cut=D.cutOf(item.id)
	local head=body:FindFirstChild("Head")
	local pin=Pin.new(if D.BEHIND[slot] then 180 else 0)
	local t=cut and Dress.template(cut)
	if D.NEAR[slot] and head then
		local s=math.max(head.Size.X,head.Size.Z)/1.2
		for _,e in Sets.built.UiTete or {} do
			local p=pin:add(e.part,head.CFrame*CFrame.new(e.o*s));p.Size*=s;pin.parts[#pin.parts].size=p.Size
		end
	end
	if not t then
		if D.SHELF[slot] and not D.NEAR[slot] then
			-- (bare feet, bare arms: the board they would stand on)
			local q=Instance.new("Part");q.Size=Vector3.new(1.7,.14,1.1);q.Color=Color3.fromRGB(196,142,88);q.Material=Enum.Material.SmoothPlastic
			pin:add(q,CFrame.new());q:Destroy()
			return pin:hang(true)
		end
		if D.NEAR[slot] then
			-- his own hair, on the form
			if item.id=="HairOwn" and head then
				for _,a in body:GetChildren() do
					local h=a:IsA("Accessory") and a:FindFirstChild("Handle")
					if h and a.AccessoryType==Enum.AccessoryType.Hair then local p=pin:add(h,h.CFrame);p.Transparency=0;for _,w in p:GetDescendants() do if w:IsA("JointInstance") or w:IsA("WeldConstraint") then w:Destroy() end end end
				end
			end
			pcall(function() game:GetService("ContentProvider"):PreloadAsync({pin.model}) end)
			return pin:hang(true,#(Sets.built.UiTete or {}))
		end
		return hung(pin,"set",nil)
	end
	for _,e in t do
		local part=body:FindFirstChild(e.on)
		if part and part:IsA("BasePart") then
			local size,cf=Dress.place(part,e.on,e.part.Size,e.o,body,e.spec)
			local above=string.find(e.on,"LowerArm") and body:FindFirstChild((string.gsub(e.on,"Lower","Upper")))
			if size and above and Outfits then
				local a,b=Outfits.Ref[above.Name],Outfits.Ref[e.on]
				local kx,ky=above.Size.X/a.X*Dress.fill(above,above.Name),above.Size.Y/a.Y
				local kz=above.Size.Z/a.Z*Dress.fill(above,above.Name)
				size=e.part.Size*Vector3.new(kx,ky,kz)
				cf=above.CFrame*CFrame.new(e.o.X*kx,(e.o.Y-(a.Y+b.Y)/2)*ky,e.o.Z*kz)
			end
			if size then
				local p=pin:add(e.part,cf,Dress.color(item,cut,e.slot))
				p.Size=size;p.Material=Dress.material(p.Material)
				local r=pin.parts[#pin.parts];r.size=size;r.slot=e.slot
			end
		end
	end
	if slot=="arms" then
		-- (a pair stands side by side, not as wide apart as his arms)
		for _,e in pin.parts do local x=e.cf.X;e.cf=CFrame.new(-math.sign(x)*(math.abs((body:FindFirstChild("LeftLowerArm") or body.Head).Position.X)-.78),0,0)*e.cf end
	end
	self:layers(pin,body,g)
	pin.cut=cut
	if D.NEAR[slot] then return pin:hang(true,#(Sets.built.UiTete or {})) end
	if D.SHELF[slot] then return pin:hang(true) end
	return hung(pin,slot,body)
end
-- (26/12) A look worn as Roblox's layered clothing (Shared/LayeredWear, the ANIMATEUR's): the same piece
-- hangs here, at his measures; seen when that very look is the one shown, its cut's own otherwise.
function D:layers(pin,body,g)
	for _,e in g and g.entries or {} do
		for _,a in Preview.published(e.item.id) or {} do
			local h=a:FindFirstChild("Handle")
			local at=h and h:FindFirstChildOfClass("Attachment")
			local on=at and body:FindFirstChild(at.Name,true)
			local torso,low=body:FindFirstChild("UpperTorso"),body:FindFirstChild("LowerTorso")
			if on and on:IsA("Attachment") and torso and low then
				local legs=string.find(at.Name,"Waist")~=nil
				local tall=if legs then low.Size.Y+(torso.Position.Y-torso.Size.Y/2)-(function() local f=body:FindFirstChild("LeftFoot");return f and f.Position.Y-f.Size.Y/2 or 0 end)() else torso.Size.Y+low.Size.Y
				local k=Vector3.new(torso.Size.X*1.10/h.Size.X,tall*(if legs then .98 else 1.12)/h.Size.Y,torso.Size.Z*1.14/h.Size.Z)
				local p=pin:add(h,CFrame.new(on.WorldPosition-at.Position*k))
				for _,d in p:GetChildren() do if not d:IsA("SurfaceAppearance") then d:Destroy() end end
				p.Size=h.Size*k
				local r=pin.parts[#pin.parts];r.size=p.Size;r.layer=e.item.id
				pin.layered=pin.layered or {};pin.layered[e.item.id]=true
			end
		end
	end
end
-- The same garment in another of its colours.
function D.dye(pin,item)
	if not pin.cut then return end
	local layer=pin.layered and pin.layered[item.id]
	for _,e in pin.parts do
		if e.slot then
			e.p.Color=Dress.color(item,pin.cut,e.slot)
			if pin.layered then e.p.Transparency=if layer then 1 else 0 end
		elseif e.layer then e.p.Transparency=if e.layer==item.id then 0 else 1 end
	end
end
-- (pure) How well a pose reads as an outline: hands away from the body or over it, a head out of line.
function D.reads(hands,head,shoulder)
	local n=1.2*math.abs(head.X)
	for _,h in hands do n+=math.max(0,math.abs(h.X)-1.15)+.8*math.max(0,h.Y-shoulder.Y)+.25*math.max(0,.6-math.abs(h.X)) end
	return n
end
-- The moment of a gesture and the side it is seen from that say it best on a body, which is left as it stood.
-- (`face`: his face is to be seen in it; an outline does not care)
function D.best(body,clip,face:boolean?)
	local out={at=Actor.peak(clip),turn=D.SIDE[clip] or D.TURN}
	local root=body and body:FindFirstChild("HumanoidRootPart")
	local head,l,r,top=body and body:FindFirstChild("Head"),body and body:FindFirstChild("LeftHand"),body and body:FindFirstChild("RightHand"),body and body:FindFirstChild("UpperTorso")
	if root and head and l and r and top and Authored and Authored.has(clip) then
		local f={model=body,root=root,home=CFrame.identity,order=Move.links(body)}
		local length,best=Authored.length(clip),-math.huge
		for i=2,12 do
			local t=length*i/13
			local T={};for name,cf in Authored.sample(clip,t) or {} do T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation else cf end
			Move.place(f,T)
			for _,turn in if D.SIDE[clip] then {D.SIDE[clip]} elseif face then D.ROUND else D.SIDES do
				local R=CFrame.Angles(0,math.rad(turn),0)
				local n=D.reads({R*l.Position,R*r.Position},R*head.Position,R*(top.Position+Vector3.new(0,.6,0)))
				if face then n-=12*math.max(0,.55+(R*head.CFrame.LookVector).Z) end
				if n>best+.05 then best=n;out={at=t,turn=turn} end
			end
		end
		Move.place(f,{})
	end
	return out
end
function D:moment(clip)
	self.moments=self.moments or {}
	self.moments[clip]=self.moments[clip] or D.best(self:form(),clip)
	return self.moments[clip]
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
local function auraColor(item) return rgb(item.colors and item.colors.Aura) or D.GLOW[item.id] end
-- A width of linen on the rail; `drawing`: what is brushed on it.
local function linen(drawing)
	local pin=Pin.new(0):made("AtLinen",nil,I.C.linen):hang()
	local picture=drawing and I.picture(drawing)
	if picture then for _,e in pin.parts do e.p.Color=Color3.new(1,1,1);local ok,err=pcall(function() e.p.TextureContent=picture end);if not ok then warn("[Dressing] linen ",err) end end end
	return pin
end
-- His own outline laid on a width of linen.
local function laid(pin,out)
	if not out then return pin end
	local s=math.min(pin.size.X*.80/out.size.X,pin.size.Y*.74/out.size.Y)
	local R=CFrame.Angles(0,math.rad(out.turn),0)
	local at=CFrame.new(0,-pin.size.Y*.52,-.10)
	for _,e in out.parts do
		local c=CFrame.new(-out.centre)*R*e.cf
		e.p.Size=e.size*s;e.p.Parent=pin.model
		table.insert(pin.parts,{p=e.p,size=e.p.Size,cf=at*(CFrame.new(c.Position*Vector3.new(s,s,s*.25))*c.Rotation)})
	end
	local rim=out.model:FindFirstChild("Rim");if rim then rim.Parent=pin.model end
	return pin
end
-- What hangs for a cut (yields the first time).
function D:thing(g,slot)
	local item=g.entries[1].item
	if D.GESTURE[slot] then
		if D.DRAWN[item.clip] then return linen(D.DRAWN[item.clip]) end
		return laid(linen(),self:outline(item.clip))
	end
	-- (review of 26/12: « leurs petits bonshommes noirs » : each aura is drawn, by what it does; an aura
	-- that has no drawing yet keeps his outline and its colour)
	if slot=="aura" then
		if I.picture(item.id) then return linen(item.id) end
		return laid(linen(),self:outline(nil,if item.none then nil else auraColor(item)))
	end
	if slot=="chakra" then return Pin.new(18):made("UiBobine",CFrame.Angles(0,0,math.rad(-14)),rgb(item.colors and item.colors.Chakra),"Thread"):hang() end
	if slot=="hairColor" then return Pin.new(0):made("UiEcheveau",CFrame.Angles(0,0,math.rad(-10)),rgb(item.colors and item.colors.Hair) or self:ownHair(),"Thread"):hang() end
	if slot=="title" then return linen() end
	if slot=="frame" then
		-- his portrait in its frame, on the linen
		local pin=linen()
		local side=pin.size.X*.66
		local at=CFrame.new(0,-pin.size.Y*.46,-.12)
		local function board(size,z,color)
			local p=Instance.new("Part");p.Size=size;p.Color=color;p.Material=Enum.Material.SmoothPlastic
			local q=pin:add(p,at*CFrame.new(0,0,z));p:Destroy();return q
		end
		board(Vector3.new(side,side,.08),0,rgb(item.colors and item.colors.Frame) or I.C.ink)
		local face=board(Vector3.new(side*.84,side*.84,.08),-.03,I.C.porcelain)
		if self.headshot then K.make("Decal",face,{Texture=self.headshot,Face=Enum.NormalId.Front}) end
		return pin
	end
	return self:garment(item,slot,g)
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
	local self=setmetatable({send=send,actions=actions or {},family="outfit",open=false,ask=0,kept={},trials={},look={},things={},items={},pans={},rolls={},fixed={}},D)
	self.gui=gui
	local root=K.make("Frame",gui,{Name="Dressing4",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=60})
	self.root=root
	-- the one line said while he waits, on the screen he still has
	self.wait=I.text(gui,"",20,"half",I.C.porcelain,{Name="DressingCover",AutomaticSize=Enum.AutomaticSize.None,AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-26),Size=UDim2.fromOffset(620,30),TextXAlignment=Enum.TextXAlignment.Center,Visible=false,ZIndex=95})
	K.make("UIStroke",self.wait,{Color=I.C.ink,Thickness=2.5,Transparency=.1})
	self:sew()
	task.spawn(function()
		local p=Players.LocalPlayer
		local ok,im=pcall(function() return Players:GetUserThumbnailAsync(p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok then self.headshot=im end
	end)
	UIS.InputBegan:Connect(function(input,processed)
		local kc=input.KeyCode
		if not K.free(self.open and self or nil) then return end
		if self.coming and (kc==Enum.KeyCode.Escape or kc==Enum.KeyCode.ButtonB) then self:cancel();return end
		if not self.open then return end
		if kc==Enum.KeyCode.ButtonB then self:close();return
		elseif kc==Enum.KeyCode.ButtonL2 then self:turnFamily(-1);return elseif kc==Enum.KeyCode.ButtonR2 then self:turnFamily(1);return
		elseif kc==Enum.KeyCode.ButtonL1 then self:turnKind(-1);return elseif kc==Enum.KeyCode.ButtonR1 then self:turnKind(1);return
		elseif kc==Enum.KeyCode.DPadLeft then self:step_(-1);return elseif kc==Enum.KeyCode.DPadRight then self:step_(1);return
		elseif kc==Enum.KeyCode.DPadUp then self:turnColour(-1);return elseif kc==Enum.KeyCode.DPadDown then self:turnColour(1);return
		elseif kc==Enum.KeyCode.ButtonA or kc==Enum.KeyCode.ButtonX then self:act();return end
		if processed then return end
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			local cam=workspace.CurrentCamera
			if cam and self.edge and input.Position.X<self.edge then self.dragging=input.Position.X;self.actor.want=nil end
		elseif kc==Enum.KeyCode.Backspace then self:close()
		elseif kc==Enum.KeyCode.Q then self:turnFamily(-1)
		elseif kc==Enum.KeyCode.E then self:turnFamily(1)
		elseif kc==Enum.KeyCode.Right then self:step_(1) elseif kc==Enum.KeyCode.Left then self:step_(-1)
		elseif kc==Enum.KeyCode.Down then self:turnKind(1) elseif kc==Enum.KeyCode.Up then self:turnKind(-1)
		elseif kc==Enum.KeyCode.Return then self:act() end
	end)
	pcall(function() UIS.LastInputTypeChanged:Connect(function() if self.open then self:padded() end end) end)
	UIS.InputChanged:Connect(function(input)
		if self.open and input.KeyCode==Enum.KeyCode.Thumbstick1 then
			-- (one push, one step)
			local x=input.Position.X
			if math.abs(x)<.35 then self.pushed=nil elseif math.abs(x)>.65 and not self.pushed then self.pushed=true;self:step_(if x>0 then 1 else -1) end
			return
		end
		if not (self.open and self.dragging) then return end
		if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
			self.actor.angle=(self.actor.angle+(input.Position.X-self.dragging)*.5)%360
			self.dragging=input.Position.X
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then self.dragging=nil end
	end)
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if self.open then self.painted=nil;self.pansFor=nil;self:layout();self:go(self.slot);self:draw();self:say();self:settle() end end) end)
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
	local c=K.make("Frame",layer,{Name="DressingCover",BackgroundColor3=I.C.indigo,BorderSizePixel=0,Size=UDim2.fromScale(1.12,1),Position=UDim2.fromScale(-1.2,0),Visible=false,ZIndex=94})
	local n=9
	for i=0,n-1 do
		-- its folds: each width of cloth from light to shade, none the same
		local w=(1+((i*5)%4-1.5)*.12)/n
		local f=K.make("Frame",c,{BackgroundColor3=I.C.indigo,BorderSizePixel=0,Position=UDim2.fromScale(i/n,0),Size=UDim2.fromScale(w*1.1,1),ZIndex=95+i%2})
		K.make("UIGradient",f,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(150,150,160)),ColorSequenceKeypoint.new(.35,Color3.new(1,1,1)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,110,125))})})
	end
	for _,x in {0,1} do K.make("Frame",c,{BackgroundColor3=I.C.linen,BorderSizePixel=0,AnchorPoint=Vector2.new(x,0),Position=UDim2.fromScale(x,0),Size=UDim2.new(0,22,1,0),ZIndex=98}) end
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

-- ------------------------------------------------------------------ springs
-- Everything that moves here is one of these: critically damped (no overshoot), taken over from
-- where it is. `time`: when 95 % of the way is done.
function D.spring(s,goal,time,dt)
	local w=4.744/time
	local e=s.x-goal
	local k=math.exp(-w*dt)
	local v=s.v+w*e
	s.x=goal+(e+v*dt)*k
	s.v=(s.v-w*v*dt)*k
	if math.abs(s.x-goal)<2e-4 and math.abs(s.v)<2e-3 then s.x=goal;s.v=0;return false end
	return true
end
D.TIME={press=.09,select=.18,kind=.22,near=.40,land=.36}

-- ------------------------------------------------------------------ the workshop
function D:build()
	if self.set then return true end
	for _,n in D.NEEDS do if not Sets.ready(n) then return false end end
	local folder=Instance.new("Folder");folder.Name="NinjaDuelDressingRoom"
	self.set=folder;self.at=D.SITE+D.PARK
	self.fixed={} -- what the layout alone moves
	self.lamps={}
	local function fixed(name,color,only) local p=Pin.new(0):made(name,nil,color,only);p:show(folder);table.insert(self.fixed,p);return p end
	self.room=fixed("AtRoom");self.rod=fixed("AtRod"):measure();self.bar=fixed("AtRod"):measure();self.shelf=fixed("AtShelf"):measure()
	-- a roof he never sees (the sky's light stays outside), and the light of the picture: warm, from
	-- his right, with his shadow; a little of it on the other side
	local function fixedPart(size,at,make)
		local q=K.make("Part",folder,{Name="Light",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Material=Enum.Material.SmoothPlastic,Size=size})
		local p=Pin.new(0);p.parts={{p=q,cf=at,size=size}};p.o=CFrame.identity;table.insert(self.fixed,p)
		make(q)
	end
	fixedPart(Vector3.new(34,.6,21.5),CFrame.new(-3,11.4,-5.9),function(q) q.Name="Roof";q.Color=Color3.fromRGB(120,84,60) end)
	-- (and a wall behind the reader: come near, he would stand in the low sun, his clothes gone grey)
	fixedPart(Vector3.new(44,34,.6),CFrame.new(0,8,-17.8),function(q) q.Name="Behind";q.Color=Color3.fromRGB(233,220,199) end)
	for _,l in D.LIGHTS do
		-- (they stay where the room comes, dark while it is away: moved with it, the engine lit it seconds late)
		local q=K.make("Part",folder,{Name="Light",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1,CastShadow=false,Size=Vector3.one*.2,CFrame=D.SITE*CFrame.lookAt(l.at,l.to)})
		local lamp=K.make("SpotLight",q,{Brightness=0,Range=l.range,Angle=l.angle,Color=l.color,Shadows=l.shadows==true,Face=Enum.NormalId.Front})
		table.insert(self.lamps,{lamp,l.power})
		if l.shadows then self.key={lamp,l.power} end
	end
	self.pans={};self.items={};self.rolls={}
	self.veil={x=0,v=0};self.flame={x=0,v=0};self:hangVeil()
	self.nearer={x=0,v=0}
	self.risen={x=0,v=0};self.stool=Pin.new(0):made("AtShelf")
	pcall(function() Actor.extend(require(script.Parent.MenuPoses)) end)
	self.actor=Actor.new(folder,D.SITE)
	self.actor.stance=true;self.actor.ground=true
	folder.Parent=workspace
	return true
end
-- The room goes to its place over the street, or out of sight; kept between two visits.
function D:park(away)
	self.away=away
	self.at=if away then D.SITE+D.PARK else D.SITE
	for _,l in self.lamps do l[1].Brightness=if away then 0 else l[2] end
	if self.eye then self:settle() end
end
-- Everything where it must be now, at once.
function D:settle()
	local parts,cfs={},{}
	for _,pin in self.fixed do pin:put(self.at,parts,cfs) end
	for _,r in self.rolls do if r.at then r.pin:put(self.at*CFrame.new(r.at),parts,cfs) end end
	workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged)
	for _,list in {self.pans,self.items} do for _,e in list do e.fresh=true end end
	self.moving=true;self:move(1/60);self.actor:step()
end
-- The day is the village's (and its light, kept by the village's own look); only its grade and its
-- bloom are put aside: they took the room's blues to violet and lit its whites.
function D:day(on)
	if on and not self.grade then
		self.grade={}
		for _,e in game:GetService("Lighting"):GetChildren() do if (e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect")) and e.Enabled then e.Enabled=false;table.insert(self.grade,e) end end
	elseif not on and self.grade then
		for _,e in self.grade do if e.Parent then e.Enabled=true end end
		self.grade=nil
	end
end

-- ------------------------------------------------------------------ the lens
-- It never moves: what is written over the picture stays on what it speaks of. To look at him from
-- near (hair, a band, a mask), he is the one who comes. (`him`: his feet, where the board of the
-- picture is. The eye is the picture's own, tools/design/atelier_v5/bake5.py: a phone looks through
-- the same place, closer.)
D.LOOK={
	desk={eye=Vector3.new(0,4.46,-15.6),pitch=-1,fov=27.1,him=Vector3.new(4.18,0,2.9),near=1.58,rod={.015,.462,.075,4.4},pan=1.40,rail={.524,.990,.108,3.5},big=.170,tall=.335,n=4},
	phone={eye=Vector3.new(0,4.46,-15.6),pitch=0,fov=20.9,him=Vector3.new(4.18,0,2.9),near=1.30,rod={.335,.992,-.022,4.4},pan=1.24,rail={.490,.992,.195,3.5},big=.215,tall=.355,n=3,low=Vector3.new(.90,.95,4)},
}
-- (pure) The ray through a point of the picture (fractions from its top left corner) and the plane z.
function D.unproj(look,aspect,fx,fy,z)
	local t=math.tan(math.rad(look.fov/2));local p=math.rad(look.pitch)
	local u,r=(.5-fy)*2*t,(.5-fx)*2*t*aspect
	local dy,dz=math.sin(p)+u*math.cos(p),math.cos(p)-u*math.sin(p)
	local s=(z-look.eye.Z)/dz
	return Vector3.new(look.eye.X+r*s,look.eye.Y+dy*s,z)
end
-- (pure) Where a point of the room falls in the picture.
function D.proj(look,aspect,at)
	local t=math.tan(math.rad(look.fov/2));local p=math.rad(look.pitch)
	local x,y,z=at.X-look.eye.X,at.Y-look.eye.Y,at.Z-look.eye.Z
	local f=y*math.sin(p)+z*math.cos(p)
	return .5-x/(2*f*t*aspect),.5-(y*math.cos(p)-z*math.sin(p))/(2*f*t)
end
function D:un(fx,fy,z) return D.unproj(self.L,self.aspect,fx,fy,z) end
-- (pure) Which of the `m` widths of the rod the `n` kinds hang on, from the left; `head`: where his head is
-- (a fraction of the picture), that width is left to him when there is one to spare.
function D.places(n,m,f0,f1,head)
	local out,i={},0
	for k=1,n do
		i+=1
		if head and n<m and math.abs(f0+(f1-f0)*(i-.5)/m-head)<.55*(f1-f0)/m then i+=1 end
		out[k]=i
	end
	return out
end
-- (pure) The places of the rail: the middle of each of the `m` in the window (fractions), the one he
-- looks at wider than the others (`sel`: its rank in the window, nil: none).
function D.slots(m,sel,f0,f1,wide,n)
	local r=(f1-f0-wide)/(n-1)
	if not sel then r=math.min((f1-f0)/math.max(m,1),r*1.25) end
	local x,out=f0,{}
	for i=1,m do local w=if i==sel then wide else r;out[i]={x+w/2,w};x+=w end
	return out
end
-- (pure) How a thing `wide` by `deep` (studs) hangs in a place `room` wide at the size `k`: turned from
-- `from` as far as it must be so that it touches none beside it (never past `most`: it would be a line),
-- then smaller if that was not enough. (26/12, review: « les vêtements se chevauchent »)
function D.fit(wide:number,deep:number,k:number,room:number,from:number,most:number):(number,number)
	local function span(a) local q=math.rad(a);return wide*math.cos(q)+deep*math.sin(q) end
	local a=from
	while a<most and k*span(a)>room do a+=2 end
	a=math.min(a,math.max(most,from))
	return a,math.min(k,room/math.max(span(a),1e-3))
end
-- (pure) The window that keeps `at` in it, moved as little as can be.
function D.window(first,at,count,n)
	if at then first=math.clamp(first,at-n+1,at) end
	return math.clamp(first,1,math.max(1,count-n+1))
end
-- Where he stands: on the board, or come near.
function D:standing()
	local u=self.nearer.x
	local a,b=self.homeFar,self.homeNear
	if a then self.actor.home=self.at*CFrame.new(a:Lerp(b,u)+(self.L.low or Vector3.zero)*self.risen.x) end
end
function D:lens(dt)
	local cam=workspace.CurrentCamera
	if not cam then return end
	if cam.CameraType~=Enum.CameraType.Scriptable then
		self.camType=self.camType or cam.CameraType;self.camWas=self.camWas or {cam.CFrame,cam.Focus,cam.FieldOfView}
		cam.CameraType=Enum.CameraType.Scriptable
	end
	-- (26/12) it lands: from a little further back, what is written with it (a zoom keeps every word on
	-- the thing it speaks of: the page grows by the same measure)
	local arrive=self.arrive
	local fov=self.L.fov
	if arrive and (arrive.x~=0 or arrive.v~=0) then
		if K.reduced() then arrive.x=0;arrive.v=0 end
		D.spring(arrive,0,D.TIME.land,dt or 1/60)
		fov*=1+arrive.x
	end
	cam.FieldOfView=fov
	local grown=math.tan(math.rad(self.L.fov/2))/math.tan(math.rad(fov/2))
	if self.pageScale and self.pageScale.Scale~=grown then self.pageScale.Scale=grown end
	local world=self.at*self.eye
	if cam.CFrame~=world then cam.CFrame=world end
	self:move(dt or 1/60)
end
function D:go(slot) self.near=if D.NEAR[slot] then 1 else 0;self.rise=if D.LOW[slot] and self.L.low then 1 else 0;self.moving=true end

-- ------------------------------------------------------------------ what moves
function D:move(dt)
	if not self.moving then return end
	if K.reduced() then dt=10 end
	local parts,cfs={},{}
	self:draw_veil(dt)
	local busy=D.spring(self.nearer,self.near or 0,D.TIME.near,dt)
	busy=D.spring(self.risen,self.rise or 0,D.TIME.near,dt) or busy
	self:standing()
	local up=self.risen.x
	self.stool:show(if up>0 then self.set else nil)
	if up>0 then
		local him=self.L.him
		self.stool:put(self.at*CFrame.new(Vector3.new(him.X,D.STEP,him.Z)+(self.L.low or Vector3.zero)*up),parts,cfs,Vector3.new(3.1,6,3.6))
	end
	-- (come near, he comes nearer the light too: it gives way)
	if busy and self.key then self.key[1].Brightness=self.key[2]*(1+.15*self.nearer.x) end
	for _,p in self.pans do
		local a=D.spring(p.drop,if p.on then 1 else 0,D.TIME.kind,dt)
		local b=D.spring(p.sway,if p.over then 1 else 0,D.TIME.kind,dt)
		if a or b or p.fresh then
			busy=true;p.fresh=nil
			p.pin:put(self.at*CFrame.new(p.at)*CFrame.Angles(math.rad(-9*p.sway.x),0,0),parts,cfs,Vector3.new(p.sx,p.sy*(1+.16*p.drop.x),1))
			local c=D.PAN:Lerp(I.C.linen,math.clamp(p.drop.x,0,1));for _,e in p.pin.parts do e.p.Color=c end
			local ink=I.C.pale:Lerp(I.C.ink,math.clamp(p.drop.x,0,1));p.icon.ImageColor3=ink;if p.word then p.word.TextColor3=ink end
			p.hold.Position=UDim2.fromOffset(p.px,p.py+(p.drop.x*.008+p.sway.x*.004)*self.v.Y)
		end
	end
	for _,e in self.items do
		if not e.goal then continue end
		local a=D.spring(e.x,e.goal[1],D.TIME.select,dt)
		local b=D.spring(e.s,e.goal[2],D.TIME.select,dt)
		local c=D.spring(e.a,e.goal[3],D.TIME.select,dt)
		if a or b or c or e.fresh then
			busy=true;e.fresh=nil
			local seen=e.goal[4] or a
			if e.pin then
				e.pin:show(if seen then self.set else nil)
				if seen then
					local z=self.L.rail[4]-.55*math.clamp(1-e.a.x/45,0,1)
					local p=self:un(e.x.x,self.L.rail[3],self.L.rail[4])
					e.pin:put(self.at*CFrame.new(p.X,if e.shelf then self.shelfY else self.barY,z)*CFrame.Angles(0,math.rad(-e.a.x),0),parts,cfs,if (e.flat or 1)<1 then Vector3.new(e.s.x,e.s.x,e.s.x*e.flat) else e.s.x)
				end
			end
			e.tag.Visible=seen and not e.on
			e.tag.Position=UDim2.fromOffset(e.x.x*self.v.X,self.tagY)
			if e.word then e.word.gui.Visible=seen;e.word.gui.Position=UDim2.fromOffset(e.x.x*self.v.X-e.word.gui.Size.X.Offset/2,self.wordY-e.word.gui.Size.Y.Offset/2) end
		end
	end
	if #parts>0 then workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged) end
	self.moving=busy or self.veilBusy
end

-- ------------------------------------------------------------------ the page over the picture
function D:px(size) return math.floor(size*self.k+.5) end
function D:read(size) return K.read(size*self.k) end -- (words: never under PageKit.LEAST)
function D:touchOf(parent,x,y,w,h,act,name)
	local b=K.make("TextButton",parent,{Name=name or "Touch",AutoButtonColor=false,Text="",BackgroundTransparency=1,Selectable=false,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),ZIndex=70})
	if act then b.Activated:Connect(act) end
	return b
end
function D:layout()
	local cam=workspace.CurrentCamera
	local v=cam.ViewportSize
	self.v=v;self.aspect=v.X/math.max(v.Y,1)
	self.phone=K.isPhone(v)
	self.L=if self.phone then D.LOOK.phone else D.LOOK.desk
	local L=self.L
	if not self.phone and self.aspect<1.5 then
		-- (narrower than 3 to 2, a tablet: as wide a view, a little more of it above and below)
		L=table.clone(L);L.fov=math.deg(2*math.atan(math.tan(math.rad(L.fov/2))*math.min(1.5/self.aspect,1.17)));L.him=Vector3.new(3.95,0,L.him.Z);self.L=L
	end
	-- the words' scale: the picture's own height (900 the reference), a phone's words its own
	self.k=if self.phone then math.clamp(v.Y/390,.85,1.35) else math.clamp(math.min(v.Y/900,v.X/1500),.62,1.6)
	self.eye=CFrame.new(L.eye)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(math.rad(L.pitch),0,0)
	self.edge=.5*v.X
	-- him: on the board; come near, his eyes where they were
	local tall=self.tall or D.TALL
	self.homeFar=Vector3.new(L.him.X,D.STEP,L.him.Z)
	local hx=D.proj(L,self.aspect,Vector3.new(L.him.X,3,L.him.Z));self.hx=hx
	local zn=L.eye.Z+(L.him.Z-L.eye.Z)/L.near
	local top=self:un(hx,if self.phone then .235 else .215,zn)
	self.nearTop=top;self.homeNear=Vector3.new(top.X,top.Y-tall,zn)
	self.room.o=CFrame.identity
	-- the curtain's rod, the garments' rail
	local a,b=self:un(L.rod[1],L.rod[3],L.rod[4]),self:un(L.rod[2],L.rod[3],L.rod[4])
	self.rodAt={a.X,b.X,a.Y,L.rod[4]}
	self.rod.o=CFrame.new((a.X+b.X)/2,a.Y+.10,L.rod[4]);self.rod.k=Vector3.new((a.X-b.X+.7)/self.rod.size.X,1,1)
	local r0,r1=self:un(L.rail[1]-.012,L.rail[3],L.rail[4]),self:un(1.06,L.rail[3],L.rail[4])
	self.barY=r0.Y
	self.bar.o=CFrame.new((r0.X+r1.X)/2,r0.Y+.085,L.rail[4]);self.bar.k=Vector3.new((r0.X-r1.X)/self.bar.size.X,.85,.85)
	self.shelfY=self:un(.7,L.rail[3]+L.tall-.012,L.rail[4]).Y
	self.shelf.o=CFrame.new((r0.X+r1.X)/2,self.shelfY,L.rail[4]);self.shelf.k=Vector3.new((r0.X-r1.X)/self.shelf.size.X,1,1.5)
	self.tagY=(L.rail[3]+L.tall+.010)*v.Y
	-- the page
	for _,list in {self.pans,self.rolls} do for _,e in list do e.pin:gone() end;table.clear(list) end
	for _,e in self.items do if e.pin then e.pin:show(nil) end end
	table.clear(self.items)
	if self.page then self.page:Destroy() end
	self.page=K.make("Frame",self.root,{Name="Page",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),ZIndex=61})
	self.pageScale=K.make("UIScale",self.page,{})
	self:furnish()
	self.moving=true
end
-- What is always there: the way back, the three pages, his purse, the name, the one action.
function D:furnish()
	local g,v,phone=self.page,self.v,self.phone
	local function p(n) return self:px(n) end
	-- back: a Porte, his thumb's size
	local bs=p(if phone then 40 else 46)
	local back=I.shape(g,"clef",I.C.porcelain,{Position=UDim2.fromOffset(math.max(p(if phone then 4 else 20),K.bar()+p(8)),if phone then p(10) else math.max(4,math.floor(v.Y*.062)-bs)),Size=UDim2.fromOffset(bs,bs),ZIndex=64})
	I.icon(back,"chevron",bs*.5,I.C.ink,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),ZIndex=65})
	self:pressed(self:touchOf(g,back.Position.X.Offset-p(4),back.Position.Y.Offset-p(4),bs+p(8),bs+p(8),function() self:close() end,"Back"),back)
	g.Back.ZIndex=76 -- (seen with a mouse: the first pan, under it, took the press)
	-- the pages
	self.tabs={}
	local fs=self:read(if phone then 15 else 18)
	local x,y=if phone then .516*v.X else .632*v.X,if phone then .885*v.Y else p(26)
	for _,f in D.FAMILIES do
		local t=I.text(g,f.name,fs,"strong",I.C.ink,{Position=UDim2.fromOffset(x,y),ZIndex=64,TextTransparency=0})
		local w=self:wide(f.name,fs,"strong")
		self.tabs[f.id]={t=t,x=x,w=w}
		self:touchOf(g,x-p(14),y-p(12),w+p(28),math.max(p(44),fs+p(26)),function() self:setFamily(f.id) end,f.id)
		x+=w+p(if phone then 24 else 34)
	end
	self.cursor=I.shape(g,"ligne",I.C.red,{Position=UDim2.fromOffset(0,y+fs*1.35),Size=UDim2.fromOffset(10,p(6)),ZIndex=64});self.cursorSet=nil
	-- his purse
	self.purse=I.text(g,"",self:read(if phone then 16 else 18),"strong",I.C.ink,{AnchorPoint=Vector2.new(1,0),TextXAlignment=Enum.TextXAlignment.Right,Position=UDim2.fromOffset(v.X-p(if phone then 14 else 34),if phone then p(11) else y),ZIndex=64}) -- (a phone: over the rail; beside the pages, ten thousand Ryō ran into « Identity »)
	self.coin=I.icon(g,"ryo",p(if phone then 21 else 22),I.C.ink,{AnchorPoint=Vector2.new(1,.5),ZIndex=64})
	-- the name and the one action: a line under the rail
	local ny=if phone then .652*v.Y else .540*v.Y
	local nx=if phone then .516*v.X else .526*v.X
	self.nx,self.ny=nx,ny
	self.name=I.word(g,p(if phone then 27 else 46),I.C.ink,{Position=UDim2.fromOffset(nx,ny),ZIndex=64})
	self.tick=I.icon(g,"check",p(if phone then 20 else 22),I.C.ink,{Position=UDim2.fromOffset(nx-p(2),ny+self.name.cap+p(if phone then 9 else 14)),ZIndex=64,Visible=false})
	self.status=I.text(g,"",self:read(if phone then 15 else 18),"half",I.C.soft,{Position=UDim2.fromOffset(nx,ny+self.name.cap+p(if phone then 7 else 13)),ZIndex=64})
	self.actW,self.actH=p(if phone then 172 else 236),p(if phone then 54 else 64)
	local ax,ay=v.X-self.actW-p(if phone then 14 else 26),ny-p(if phone then 8 else 6)
	self.stroke=I.shape(g,"trait",I.C.red,{Position=UDim2.fromOffset(ax,ay),Size=UDim2.fromOffset(self.actW,self.actH),ZIndex=63,Visible=false})
	self.actText=I.text(self.stroke,"",self:read(if phone then 16 else 19),"strong",I.C.porcelain,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.new(.90,0,.92,0),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=65})
	self.actTouch=self:touchOf(g,ax,ay-p(4),self.actW,self.actH+p(8),function() self:act() end,"Action")
	self:pressed(self.actTouch,self.stroke)
	-- the rail under his finger: a press chooses, a drag or the wheel slides it
	local L=self.L
	local t=self:touchOf(g,(L.rail[1]-.01)*v.X,(L.rail[3]-.05)*v.Y,(1.01-L.rail[1])*v.X,(L.tall+.10)*v.Y,nil,"Rail")
	t.ZIndex=69
	local from,at0,slid
	t.InputBegan:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then from=input.Position.X;at0=self.first or 1;slid=false end
	end)
	t.InputChanged:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseWheel then self:slide((self.first or 1)-(if input.Position.Z>0 then 1 else -1));return end
		if from and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
			local d=(from-input.Position.X)/v.X
			if math.abs(d)>.018 then slid=true end
			if slid then self:slide(math.floor(at0+d/.105+.5)) end
		end
	end)
	t.InputEnded:Connect(function(input)
		if not from or not (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then return end
		from=nil
		if slid then return end
		local best,near=nil,math.huge
		for _,e in self.items do
			if e.goal and e.goal[4] then local d=math.abs(e.goal[1]-input.Position.X/v.X)/e.goal[5];if d<near then best,near=e,d end end
		end
		if best and near<.75 then self:pick(best.g) end
	end)
	t.MouseLeave:Connect(function() if from and not slid then from=nil end end)
	-- what he says
	self.bubble=I.shape(g,"bulle",I.C.porcelain,{ZIndex=66,Visible=false})
	self.bubbleText=I.text(self.bubble,"",self:read(if phone then 15 else 19),"half",I.C.ink,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,.68),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=67})
	-- a pad's own keys, once one is in hand
	self.keys=I.text(g,"",self:read(15),"half",I.C.soft,{AnchorPoint=Vector2.new(1,0),TextXAlignment=Enum.TextXAlignment.Right,Position=UDim2.fromOffset(v.X-p(34),ny+self.actH+p(8)),ZIndex=64,Visible=false})
	self:padded()
end
function D:padded()
	local on=false
	pcall(function() on=UIS:GetLastInputType().Name:sub(1,7)=="Gamepad" end)
	if self.keys and not self.phone then self.keys.Visible=on;self.keys.Text="LB RB  looks     LT RT  pages     A  choose" end
end
local wides={}
function D:wide(text,size,weight)
	local key=text..size..(weight or "")
	if not wides[key] then
		local ok,r=pcall(function()
			local q=Instance.new("GetTextBoundsParams");q.Text=text;q.Size=size;q.Font=I.FONT[weight or "body"];q.Width=2000
			return game:GetService("TextService"):GetTextBoundsAsync(q).X
		end)
		wides[key]=if ok then r else #text*size*.56
	end
	return wides[key]
end
-- 90 ms: what is pressed gives under the finger, and comes back without a bounce.
function D:pressed(touch,what)
	local s=K.make("UIScale",what,{Scale=1})
	local function to(n) return function() K.tween(s,D.TIME.press,{Scale=n}) end end
	touch.MouseButton1Down:Connect(to(.96));touch.MouseButton1Up:Connect(to(1));touch.MouseLeave:Connect(to(1));touch.MouseEnter:Connect(to(1.03))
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
-- The look the page speaks of: what he tries in this slot, else what he wears there.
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
-- The rank of that look on the rail.
function D:rank(list,slot)
	local cur=self:current(slot)
	for i,g in list do for _,e in g.entries do if cur and e.item.id==cur.item.id then return i end end end
	return nil
end
-- The things of the window, made if they are not yet (yields); false if he has moved on.
function D:ready(slot,mine,slow,all)
	local list=self:list(slot)
	local n=(self.L or D.LOOK.desk).n
	local first=D.window(1,self:rank(list,slot),#list,n)
	for i=if all then 1 else first,if all then #list else math.min(first+n-1,#list) do
		local g=list[i]
		local key=slot..":"..g.key
		if not self.things[key] then
			if slow then task.wait() end
			local ok,pin=pcall(self.thing,self,g,slot)
			if mine and mine~=self.ask then if ok and pin then pin:gone() end;return false end
			if ok and pin then
				if pin.layered then D.dye(pin,g.entries[1].item) end
				if self.things[key] then pin:gone() else self.things[key]=pin;self:joined(key,pin) end
			elseif not ok then warn("[Dressing] ",slot,g.key,pin) end
		end
	end
	return true
end
-- A thing that comes while its rail is already shown takes its place on it.
function D:joined(key,pin)
	for _,e in self.items or {} do if e.key==key and not e.pin then e.pin=pin;e.fit=nil;e.fresh=true;self:aim() end end
end
function D:kinds() return D.kindsOf(self.family,self:style()) end
-- The curtain in the doorway: a width of cloth for each kind of look.
function D:drawKinds(kinds)
	local key=table.concat(kinds,",")
	if self.pansFor~=key or #self.pans~=#kinds then
		self.pansFor=key
		for _,p in self.pans do p.pin:gone();p.hold:Destroy();p.touch:Destroy() end
		table.clear(self.pans)
		local L,v,q=self.L,self.v,self.rodAt
		local n=#kinds
		-- (few kinds: their widths stay a width of cloth, from the left)
		local m=math.max(n,if self.phone then 7 else 6)
		-- (V8: ten kinds went under the purse of a phone) a phone's kinds stop before it, 44 px each at least
		local upto=if self.phone then .885 else L.rod[2]
		local w=(q[1]-q[2])/m*(upto-L.rod[1])/(L.rod[2]-L.rod[1])
		local fw=(upto-L.rod[1])*v.X/m
		-- (V8: his hair was over the word of the fourth) few kinds: none is hung just behind his head
		local places=D.places(n,m,L.rod[1],upto,if self.phone then nil else (D.proj(L,self.aspect,Vector3.new(L.him.X,D.STEP+5.4,L.him.Z))))
		for k,slot in kinds do
			local i=places[k]
			local pin=Pin.new(0):made("AtPan"):hang(false);pin:show(self.set)
			local p={pin=pin,slot=slot,drop={x=0,v=0},sway={x=if self.open then 1 else 0,v=0},fresh=true,at=Vector3.new(q[1]-w*(i-.5),q[3]+.14,q[4]-.10),sx=w*.955/pin.size.X,sy=L.pan/pin.size.Y,px=L.rod[1]*v.X+fw*(i-.5)}
			local size=self:px(30)
			-- from the rod to the cloth's own foot, as the picture shows them
			local _,y0=D.proj(L,self.aspect,Vector3.new(0,q[3]+.1,q[4]));local _,y1=D.proj(L,self.aspect,Vector3.new(0,q[3]+.14-L.pan,q[4]))
			local fs=self:read(14)
			local tallest=if self.phone then size else size+fs*1.6
			p.py=math.max(self:px(7),(y0+(y1-y0)*(if self.phone then .56 else .50))*v.Y-tallest/2)
			p.hold=K.make("Frame",self.page,{Name="Kind",BackgroundTransparency=1,Size=UDim2.fromOffset(1,1),ZIndex=63})
			p.icon=I.icon(p.hold,slot,size,I.C.pale,{Position=UDim2.fromOffset(-size/2,0),ZIndex=64})
			if not self.phone then p.word=I.text(p.hold,D.SHORT[slot] or slot,fs,"half",I.C.pale,{AnchorPoint=Vector2.new(.5,0),TextXAlignment=Enum.TextXAlignment.Center,Position=UDim2.fromOffset(0,size+self:px(3)),ZIndex=64}) end
			p.touch=self:touchOf(self.page,p.px-fw/2,0,fw,math.max(self:px(48),y1*v.Y+self:px(6)),function() self:setSlot(slot) end,slot)
			p.touch.MouseEnter:Connect(function() p.over=true;self.moving=true end)
			p.touch.MouseLeave:Connect(function() p.over=false;self.moving=true end)
			table.insert(self.pans,p)
		end
	end
	for _,p in self.pans do p.on=p.slot==self.slot end
	for id,t in self.tabs do
		local on=id==self.family
		t.t.TextTransparency=if on then 0 else .28
		if on then
			local to={Position=UDim2.fromOffset(t.x-self:px(3),self.cursor.Position.Y.Offset),Size=UDim2.fromOffset(t.w+self:px(8),self.cursor.Size.Y.Offset)}
			if self.cursorSet then K.tween(self.cursor,D.TIME.select,to) else for k,x in to do self.cursor[k]=x end;self.cursorSet=true end
		end
	end
	self.moving=true
end
-- The rail as it is now: what hangs on it was made before (Dressing:ready).
function D:draw()
	self:drawKinds(self:kinds())
	for _,e in self.items do if e.pin then e.pin:show(nil) end;e.tag:Destroy();if e.word then e.word.gui:Destroy() end end
	table.clear(self.items)
	local list=self:list(self.slot)
	local shelf=D.SHELF[self.slot]==true
	self.shelved_=shelf
	self.shelf:show(if shelf then self.set else nil);self.bar:show(if shelf then nil else self.set)
	local v=self.v
	self.wordY=(self.L.rail[3]+self.L.tall*.42)*v.Y
	for i,g in list do
		local key=self.slot..":"..g.key
		local first=g.entries[1]
		local e={g=g,key=key,pin=self.things[key],shelf=shelf,x={x=0,v=0},s={x=0,v=0},a={x=0,v=0},fresh=true,new=true}
		-- its price, or that it is his: under it, small
		local st=first.state
		local worn=self:wornIn(self.slot)
		local on=st.kind=="equipped"
		for _,q in g.entries do if q.item.id==worn or (worn==nil and q.item.none) then on=true end end
		local words,sign=D.tag(st,on,if D.familyOf(self.slot)=="outfit" then nil else "In use")
		local fs=self:read(if self.phone then 14 else 17)
		local w=self:wide(words,fs,"half")
		e.tag=K.make("Frame",self.page,{Name="Tag",BackgroundTransparency=1,Size=UDim2.fromOffset(1,fs*1.3),ZIndex=64,Visible=false})
		I.text(e.tag,words,fs,if on then "strong" else "half",if on then I.C.ink else I.C.soft,{Position=UDim2.fromOffset(-w/2+(if sign then fs*.75 else 0),0),ZIndex=64})
		if sign then I.icon(e.tag,sign,fs*1.25,if on then I.C.ink else I.C.soft,{Position=UDim2.fromOffset(-w/2-fs*.75,fs*.03),ZIndex=64}) end
		if self.slot=="title" then
			-- (a word a line, as it is brushed on the linen, no wider than it)
			local wide=(if self.phone then .060 else .048)*v.X
			local cap=self:px(if self.phone then 15 else 22)
			local lines={}
			local gui=K.make("Frame",self.page,{Name="Title",BackgroundTransparency=1,ZIndex=64,Visible=false})
			for word in string.gmatch(if first.item.none then "None" else Menu.words(first.item.name),"%S+") do
				local l=I.word(gui,cap,I.C.ink,{ZIndex=64});l.set(word,false)
				if l.width>wide then l.gui:Destroy();l=I.word(gui,cap*wide/l.width,I.C.ink,{ZIndex=64});l.set(word,false) end
				table.insert(lines,l)
			end
			local y=0
			for _,l in lines do l.gui.Position=UDim2.fromOffset((wide-l.width)/2,y);y+=l.cap*1.32 end
			gui.Size=UDim2.fromOffset(wide,y)
			e.word={gui=gui}
		end
		table.insert(self.items,e)
	end
	self.first=D.window(1,self:rank(list),#list,self.L.n)
	self:aim()
	self:colours()
end
-- Where each thing of the rail goes.
function D:aim()
	local L,items=self.L,self.items
	local n=#items
	local sel
	local cur=self:current()
	for i,e in items do e.on=false;for _,q in e.g.entries do if cur and q.item.id==cur.item.id then sel=i;e.on=true;if e.pin and e.pin.cut then D.dye(e.pin,cur.item) end end end end
	local first=self.first or 1
	local m=math.min(L.n,n-first+1)
	local inside=sel and sel>=first and sel<first+m
	local at=D.slots(m,if inside then sel-first+1 else nil,L.rail[1],L.rail[2],L.big,L.n)
	-- a stud there, in the picture
	local one=self:un(0,L.rail[3],L.rail[4]).X-self:un(1,L.rail[3],L.rail[4]).X
	local down=self:un(.7,L.rail[3],L.rail[4]).Y-self:un(.7,L.rail[3]+L.tall,L.rail[4]).Y
	for i,e in items do
		local k=i-first+1
		local slot=at[k]
		local big,small=1,1
		if e.pin then
			local s=e.pin.size
			local room=if e.shelf then down*.80 else down
			-- (hung, nothing fills it: it is flatter than on him)
			e.flat=if e.shelf or not e.pin.cut then 1 else .46
			big=math.min(L.big*one*.94/(s.X*.995+s.Z*e.flat*.105),room/s.Y);small=math.min(big*.88,room*.84/s.Y)
			if e.shelf then small=big*.84 end
		end
		local turned=if e.shelf then 14 elseif self.slot=="title" or self.slot=="frame" or not (e.pin and e.pin.cut) then 0 else 34
		if slot and e.pin and not e.on then
			local flat=e.shelf or self.slot=="title" or self.slot=="frame"
			turned,small=D.fit(e.pin.size.X,e.pin.size.Z*e.flat,small,slot[2]*one*.88,turned,if flat then turned else 64)
		end
		if slot then e.goal={slot[1],if e.on then big else small,if e.on then 6 else turned,true,slot[2]}
		elseif k<1 then e.goal={L.rail[1]-.006,small*.9,86,false,.1}
		else e.goal={1.09,small,turned,false,.1} end
		-- (new on the rail: they swing to their place from edge on)
		if e.new then e.new=nil;e.x.x=e.goal[1]+(if self.open then .02 else 0);e.s.x=e.goal[2];e.a.x=if self.open and not e.shelf then 84 else e.goal[3] end
		e.fresh=true
	end
	self.moving=true
end
function D:slide(to)
	local n=math.clamp(to,1,math.max(1,#self.items-self.L.n+1))
	if n==self.first then return end
	self.first=n;self:aim();K.sound("wood")
end
-- The colours of the cut he looks at: rolls of its cloth on the chest (ink dots on a phone).
function D:colours()
	local cur=self:current()
	local g
	for _,e in self.items do if e.on then g=e.g end end
	local many=g and g.cut and #g.entries>1 and g or nil
	local key=many and self.slot..many.key or ""
	if self.painted~=key or (many and #self.rolls==0) then
		self.painted=key
		for _,r in self.rolls do if r.pin then r.pin:gone() end;if r.dot then r.dot:Destroy() end;r.touch:Destroy() end
		table.clear(self.rolls)
		if many then
			local parts,cfs={},{}
			for i,e in many.entries do
				local a=D.dyes(colorsOf(e.item))
				local r={id=e.item.id}
				local x,y,w
				if self.phone then
					w=self:px(26);x=self.nx+self:px(13)+(i-1)*self:px(44);y=self.ny+self.name.cap+self:px(45)
					r.dot=K.make("Frame",self.page,{BackgroundColor3=a,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,w),ZIndex=64});K.corner(r.dot,w)
					r.ring=K.make("UIStroke",r.dot,{Color=I.C.ink,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Enabled=false})
					r.touch=self:touchOf(self.page,x-self:px(22),y-self:px(22),self:px(44),math.max(self:px(44),K.LEAST.touch),function() self:try(e,self.slot) end,"Colour"..i)
					r.pin=Pin.new(0)
				else
					-- (the chest is in the full light: his orange went yellow there)
					r.pin=Pin.new(0):made("AtRoll",nil,Color3.new(a.R*.62,a.G*.62,a.B*.62),"Roll"):hang(false);r.pin:show(self.set)
					local z=D.CHEST.Z
					local at=self:un(.545+(i-1)*.052,.7,z)
					r.at=Vector3.new(at.X,D.CHEST.Y+r.pin.size.Y,z)
					r.pin:put(self.at*CFrame.new(r.at),parts,cfs)
					local fx,fy=D.proj(self.L,self.aspect,Vector3.new(at.X,D.CHEST.Y+.36,z-.7))
					w=.052*self.v.X;x,y=fx*self.v.X,fy*self.v.Y
					r.touch=self:touchOf(self.page,x-w/2,y-w/2,w,w*1.1,function() self:try(e,self.slot) end,"Colour"..i)
					r.x,r.y,r.w=x,y+w*.50,w
				end
				table.insert(self.rolls,r)
			end
			if #parts>0 then workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged) end
		end
	end
	if self.under then self.under.Visible=false end
	for _,r in self.rolls do
		local on=cur and r.id==cur.item.id
		if r.ring then r.ring.Enabled=on
		elseif on then
			if not self.under or not self.under.Parent then self.under=I.shape(self.page,"ligne",I.C.red,{ZIndex=64});self.under.Size=UDim2.fromOffset(r.w*.86,self:px(7));self.under.Position=UDim2.fromOffset(r.x-r.w*.43,r.y) end
			self.under.Visible=true
			K.tween(self.under,D.TIME.select,{Position=UDim2.fromOffset(r.x-r.w*.43,r.y),Size=UDim2.fromOffset(r.w*.86,self:px(7))})
		end
	end
end
function D:mark() self.first=D.window(self.first or 1,self:rank(self:list(self.slot)),#self.items,self.L.n);self:aim();self:colours() end
-- What the page says, from what is tried and what the game says.
function D:say(note)
	local entry,trying=self:current()
	local _,ryo=self:style()
	local item=entry and entry.item
	-- one line, whatever its name: it gives a little before it meets the action
	local called,colour=nil,nil
	if item then called,colour=self:nameOf(item) end
	local text=if called then Menu.words(called) else ""
	self.name.set(text)
	local words,act,go=D.says(entry,self.slot,ryo)
	local room=self.v.X-self.nx-(if act then self.actW else 0)-self:px(48)
	if not self.nameScale or self.nameScale.Parent~=self.name.gui then self.nameScale=K.make("UIScale",self.name.gui,{}) end
	self.nameScale.Scale=math.min(1,room/math.max(self.name.width,1))
	local worn=item~=nil and entry.state.kind=="equipped"
	if worn and item.none and self.slot~="hair" and self.slot~="hairColor" then words="Nothing worn here" end
	if colour and words~="" then words=Menu.line(colour)..", "..(if string.find(words,"^%d") then words else string.lower(string.sub(words,1,1))..string.sub(words,2)) end
	if self.pending then words,act="Asking the tailor…",nil end
	self.status.Text=note or words
	self.status.TextColor3=if note then I.C.ink else I.C.soft
	self.tick.Visible=worn and not note and not self.pending
	self.status.Position=UDim2.fromOffset(self.nx+(if self.tick.Visible then self:px(if self.phone then 20 else 26) else 0),self.status.Position.Y.Offset)
	self.acting=if self.pending then nil else go
	self.actText.Text=act or ""
	self.actTouch.Visible=act~=nil
	local seen=self.stroke.Visible
	self.stroke.Visible=act~=nil
	if act and not seen then
		-- the stroke is drawn, from its first bristle to its last
		self.stroke.Size=UDim2.fromOffset(self.actW*.55,self.actH);K.tween(self.stroke,D.TIME.select,{Size=UDim2.fromOffset(self.actW,self.actH)})
	end
	self.purse.Text=D.amount(ryo)
	local w=self:wide(self.purse.Text,self.purse.TextSize,"strong")
	self.coin.Position=UDim2.fromOffset(self.purse.Position.X.Offset-w-self:px(7),self.purse.Position.Y.Offset+self.purse.Size.Y.Offset/2)
end
function D:nameOf(item)
	local n=ShopPanel and ShopPanel.shortName and ShopPanel.shortName(item) or item.name
	-- (a cut's colours are its rolls: the name keeps the cut, the line under it says the colour)
	local cut,colour=string.match(n,"^(.-)%s*•%s*(.+)$")
	return cut or n,colour
end
-- His word on what he tries: near his head, a breath, once.
function D:tell(line,mood)
	self.told=(self.told or 0)+1
	local mine=self.told
	self:face(mood)
	if not line then self.bubble.Visible=false;return end
	local fs=self.bubbleText.TextSize
	local w=self:wide(line,fs,"half")+self:px(if self.phone then 34 else 48)
	local h=fs*3.7
	local L=self.L
	local fx=self.hx+(if self.near==1 then .175 else .125)*(if self.phone then .8 else 1)
	self.bubbleText.Text=line
	local x,y=math.min(fx*self.v.X,(if self.phone then .49 else .495)*self.v.X-w),(if self.phone then .20 else .245)*self.v.Y
	self.bubble.Size=UDim2.fromOffset(w*.9,h*.9);self.bubble.Position=UDim2.fromOffset(x,y+h*.1);self.bubble.Visible=true
	K.tween(self.bubble,D.TIME.select,{Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y)})
	task.delay(2.4,function() if mine==self.told and self.bubble then self.bubble.Visible=false;self:face(if D.GESTURE[self.slot] and self.actor.clips then mood else nil) end end) -- (a gesture held: so is the face)
end
-- His face says it too: on a classic head, one of the drawn faces (Client/InkPictures) for as long as
-- he speaks, then his own again; a head with face controls moves its own.
D.FACES={"calm","joy","smug","wink","wow","focus","shut","look","look_far","rage"}
D.CALM="calm" -- the face he keeps between two words
D.MOODS={
	top={"joy","smug","look"},bottom={"look","smug","focus"},arms={"focus","look","smug"},feet={"look","joy","focus"},headband={"smug","focus","joy"},mask={"wink","smug","focus"},
	cape={"smug","look_far","wow"},back={"joy","look_far","focus"},hair={"wink","shut","joy"},hairColor={"wow","wink","joy"},set={"wow","joy","smug"},aura={"focus","rage","smug"},chakra={"focus","rage","smug"},title={"smug","joy"},frame={"smug","wink","joy"},
}
D.PLAYED={["Victory.NiceGuy"]="wink",["Victory.CalmSeal"]="shut",["Victory.TooEasy"]="smug",["Victory.ToTheSky"]="joy",["Victory.NotTired"]="smug",["Victory.StillHungry"]="focus",["Victory.KunaiTwirl"]="smug",["Victory.Bow"]="shut",["Emote.Meditate"]="shut",["Emote.PushUps"]="focus",["Emote.Laugh"]="joy",["Emote.Stretch"]="shut",["Emote.HandSeals"]="focus",["Emote.Wave"]="joy"}
function D.mood(item,slot,turn)
	if item.none then return nil end
	if item.clip then return D.PLAYED[item.clip] end
	local l=D.MOODS[slot]
	return l and l[(turn-1)%#l+1] or nil
end
function D:face(mood) if self.actor then self.actor:face(mood or D.CALM) end end
-- What he does with what he tries (Client/MenuPoses): he looks at the thing where it is on him. Only for
-- the look he stops at; another choice takes him over from where he is.
D.REACT={
	bottom={{"Down",.24},{"DownOn",.60},{"DownOn",.95},{"B",1.30}},
	feet={{"Down",.22},{"Heel",.48},{"Heel",.86},{"B",1.18}},
	arms={{"Fist",.22},{"FistOn",.42},{"FistOn",.95},{"B",1.26}},
	cape={{"Over",.30},{"Over",1.05},{"B",1.42}},back={{"Over",.30},{"Over",1.05},{"B",1.42}},
	hair={{"SideA",.28},{"SideA",.80},{"SideB",1.18},{"SideB",1.70},{"B",2.05}},
	hairColor={{"SideA",.28},{"SideA",.80},{"SideB",1.18},{"SideB",1.70},{"B",2.05}},
	headband={{"SideB",.26},{"SideB",.80},{"B",1.10}},mask={{"SideA",.26},{"SideA",.72},{"B",1.05}},
	set={{"Down",.24},{"Fist",.58},{"FistOn",.78},{"B",1.25}},
	-- (V8) he calls it up from the ground, then holds it; a title is claimed, a frame is posed for
	aura={{"Gather",.24},{"Power",.46},{"PowerOn",1.1}},chakra={{"Gather",.22},{"Power",.42},{"PowerOn",1.0}},
	title={{"Win",.30},{"WinOn",.80},{"Cross",1.25},{"CrossOn",1.8},{"Cross",2.4}},frame={{"SideA",.24},{"SideA",.85},{"SideB",1.15},{"SideB",1.8},{"Cross",2.2}},
}
-- What he goes on doing while he is looked at in these pages (a gesture is played again, with a rest).
D.KEEP={aura={{"Power",1.1},{"PowerOn",2.2}},chakra={{"Power",1.0},{"PowerOn",2.0}},title={{"CrossOn",1.4},{"Cross",3.0}},frame={{"Cross",1.6},{"SideA",2.0},{"SideA",3.4},{"Cross",3.8}}}
D.AGAIN=1.15 -- a gesture is over: he holds it this long, then does it again (s)
-- (pure) What is due now: "play" the gesture again, "keep" on with what he does, or nothing.
function D.due(gesture,playing,over,still,length,since)
	if still then return nil end
	if gesture then return if not playing and over>D.AGAIN then "play" else nil end
	return if length and since>length then "keep" else nil
end
function D:live()
	local a,slot=self.actor,self.slot
	if not a or not slot then return end
	local now=os.clock()
	local playing=a:playing()
	if playing or not a.clips then self.overAt=now end
	local cur=self:current(slot)
	local keep=if cur and D.nothing(slot,cur.item) then nil else D.KEEP[slot]
	local last=a.moves and a.moves[#a.moves]
	local due=D.due(a.clips~=nil,playing,now-(self.overAt or now),K.reduced(),keep and last and last[2],now-(a.at0 or now))
	if due=="play" then a:play(a.clips);self.overAt=now elseif due=="keep" then a:pose(keep) end
end
D.LINES={
	top={"This one fits.","Light. I can move in this.","The sleeves are just right."},bottom={"Good for running.","I can kick in these."},arms={"My hands are ready.","Nice and tight."},feet={"Quiet steps.","I could run all night."},
	headband={"Now I look the part.","Not too tight."},mask={"Guess who.","They will never know."},cape={"It moves with me.","A bit dramatic. I like it."},back={"Not even heavy.","Ready for the road."},hair={"New hair, new me.","It stays up by itself."},hairColor={"They will see me coming.","Bold."},
	set={"Head to toe.","Now we are talking."},aura={"Feel that?","Stand back a little.","They will feel me coming."},chakra={"My chakra, my colour.","It answers to me.","Now it looks like mine."},title={"Say it when I walk in.","I earned the stare."},frame={"My good side.","Hang it straight."},
}
D.SPOKEN={["Victory.NiceGuy"]="Easy win!",["Victory.CalmSeal"]="It was never close.",["Victory.TooEasy"]="Too easy.",["Victory.ToTheSky"]="Did you see that?",["Victory.NotTired"]="Not even tired.",["Victory.StillHungry"]="Who is next?",["Victory.KunaiTwirl"]="Watch the hand.",["Victory.Bow"]="Good fight.",["Emote.Meditate"]="One moment.",["Emote.PushUps"]="Ninety eight, ninety nine.",["Emote.Laugh"]="Stop, it hurts!",["Emote.Stretch"]="Warming up.",["Emote.HandSeals"]="Quick hands.",["Emote.Wave"]="Over here!"}
-- (pure) What he says of a look: a gesture has its line, a garment one of its kind's in turn.
function D.line(item,slot,turn)
	if item.none then return nil end
	if item.clip then return D.SPOKEN[item.clip] end
	local l=D.LINES[slot]
	return l and l[(turn-1)%#l+1] or nil
end

-- ------------------------------------------------------------------ choosing
-- A cut picked: in the colour he tries or wears of it, else the first.
function D:pick(g)
	local cur=self:current()
	for _,e in g.entries do if cur and e.item.id==cur.item.id then self:try(e,self.slot);return end end
	self:try(g.entries[1],self.slot)
end
function D:step_(step)
	local n=#self.items
	if n==0 then return end
	local at=0
	local cur=self:current()
	for i,c in self.items do for _,e in c.g.entries do if cur and e.item.id==cur.item.id then at=i end end end
	local to=at+step
	if at==0 then to=1 elseif to<1 or to>n then return end
	self:pick(self.items[to].g)
end
-- Another kind of the curtain, another colour of the cut.
function D:turnKind(step)
	local kinds=self:kinds()
	local i=table.find(kinds,self.slot) or 1
	self:setSlot(kinds[(i-1+step)%#kinds+1])
end
function D:turnColour(step)
	local cur=self:current()
	for _,c in self.items do
		if c.on and #c.g.entries>1 then
			for i,e in c.g.entries do if cur and e.item.id==cur.item.id then self:try(c.g.entries[(i-1+step)%#c.g.entries+1],self.slot);return end end
		end
	end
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
		self:tell(D.line(item,slot,self.picked),D.mood(item,slot,self.picked))
		self.actor:play({item.clip})
		self.actor.want=if D.SIDE[item.clip] then 56 else 14
	elseif slot=="title" or slot=="frame" or slot=="aura" or slot=="chakra" then
		self.look[slot]=item.id
		self:decorate()
		self:answer()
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
				if self.open then pcall(self.tallness,self) end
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
-- (V8) An aura, a chakra, a title, a frame: he answers those too, for the one he stops at.
function D:answer()
	self.glad=(self.glad or 0)+1
	local mine,slot=self.glad,self.slot
	task.delay(D.PAUSE*.5,function()
		if mine~=self.glad or not self.open or self.slot~=slot then return end
		local cur=self:current(slot)
		local item=cur and cur.item
		if not item then return end
		self.actor.want=16
		if D.nothing(slot,item) then self.actor:still();self:tell(nil);self:face(nil);return end
		self:tell(D.line(item,slot,self.picked),D.mood(item,slot,self.picked))
		if K.reduced() then self.actor:still() else self.actor:pose(D.REACT[slot]) end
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
	local t=self.trials[slot];if t then self:tell(D.line(t.item,slot,self.picked),D.mood(t.item,slot,self.picked)) end
	if K.reduced() then self.actor:still() elseif D.REACT[slot] then self.actor:pose(D.REACT[slot]) else self.actor:sleeve() end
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
		local t=I.text(bb,Menu.words(title.name),20,"strong",I.C.porcelain,{AutomaticSize=Enum.AutomaticSize.None,Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
		K.make("UIStroke",t,{Color=I.C.ink,Thickness=2.5})
	end
	-- (V8) the aura he will really wear, the game's own (it was an outline of its colour): what he sees
	-- here is what the others see in the street
	local aura=shown.aura and Shop.item(shown.aura)
	local want=D.auraOf(aura)
	if m:GetAttribute("DressingAura")~=want then
		m:SetAttribute("DressingAura",want)
		pcall(function() require(script.Parent.MeritAuraFX).remove(m) end)
		pcall(function() require(script.Parent.ShopAuraFX).remove(m) end)
		if aura and want then
			if aura.tier then pcall(function() require(script.Parent.MeritAuraFX).wear(m,aura.tier) end)
			else pcall(function() require(script.Parent.ShopAuraFX).wear(m,aura.id) end) end
		end
	end
	-- (what he has shows as what he tries: the page opens on it)
	local cur=self.slot=="chakra" and self:current("chakra") or nil
	local chakra=cur and cur.item or nil
	self:charge(m,chakra and rgb(chakra.colors and chakra.colors.Chakra) or nil)
	self:shine()
end
-- ------------------------------------------------------------------ what shines
-- (V8, seen in Studio: by day, before the street, an aura and a chakra were all but unseen) For these two
-- pages the tailor lets a night cloth down behind him, and what he tries is drawn on it, rising from his
-- feet: the drawing of its linen without him (Client/InkFlare), under the game's own aura, which he wears.
-- What is dark (ink, shadows, a black chakra) has a plain linen behind it instead.
D.SHINES={aura=true,chakra=true}
D.PALEBEHIND={AuraInk=true,AuraShadow=true}
-- A flame is drawn twice and turned over so many times a second, as a drawn film; the rest only drifts.
D.FLICKER={AuraEmber=6,AuraStorm=5,AuraLegend=5,AuraInk=3,AuraThunder=6,AuraShadow=3,chakra=6}
D.VEIL={w=9.6,h=8.2,x=5.4,top=8.55,back=2.8}
D.FLARE={w=6.5,h=9.75,foot=.893,up=.42,back=2.0} -- (a drawing is 600 x 900, its feet at 804; behind the rod's cloths)
-- (pure) What is behind him for a look of `slot`: the cloth ("night", "linen", nil: the street) and the
-- drawing, with the colour it is told (nil: its own).
function D.behind(slot,item,color)
	if not D.SHINES[slot] then return nil end
	if slot=="aura" then
		if not D.auraOf(item) then return "night" end
		return if D.PALEBEHIND[item.id] then "linen" else "night","Flare"..string.sub(item.id,5)
	end
	if not color then return "night" end
	local _,_,light=color:ToHSV()
	return if light<.35 then "linen" else "night","FlareChakra",color
end
function D:hangVeil()
	local function board(name,size,ppi)
		local q=K.make("Part",self.set,{Name=name,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Transparency=1,Material=Enum.Material.SmoothPlastic,Size=size,CFrame=D.SITE+D.PARK})
		local g=K.make("SurfaceGui",q,{Face=Enum.NormalId.Front,LightInfluence=0,SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud,PixelsPerStud=ppi,Enabled=false,ClipsDescendants=false})
		return {p=q,g=g}
	end
	local v=board("Veil",Vector3.new(D.VEIL.w,D.VEIL.h,.08),30)
	v.folds={}
	for i=0,6 do
		local f=K.make("Frame",v.g,{BorderSizePixel=0,Position=UDim2.fromScale(i/7,0),Size=UDim2.fromScale(1/7+.003,1)})
		table.insert(v.folds,{f=f,g=K.make("UIGradient",f),k={((i*5)%3)*.03,((i*3)%4)*.025}})
	end
	K.make("Frame",v.g,{BorderSizePixel=0,BackgroundColor3=I.C.indigo:Lerp(I.C.linen,.18),Position=UDim2.new(0,0,1,-14),Size=UDim2.new(1,0,0,5),ZIndex=3})
	self.cloth=v
	local f=board("Flare",Vector3.new(D.FLARE.w,D.FLARE.h,.05),60)
	f.hold=K.make("Frame",f.g,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,D.FLARE.foot),Position=UDim2.fromScale(.5,D.FLARE.foot),Size=UDim2.fromScale(1,0)})
	f.two={}
	for i=1,2 do f.two[i]=K.make("ImageLabel",f.hold,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ImageRectSize=Vector2.new(if i==1 then 288 else -288,432),ImageRectOffset=Vector2.new(if i==1 then 0 else 288,0)}) end
	self.flare=f
end
function D:shine()
	local cur=D.SHINES[self.slot] and self:current(self.slot) or nil
	local item=cur and cur.item or nil
	local cloth,drawing,color=D.behind(self.slot,item,item and rgb(item.colors and item.colors.Chakra) or nil)
	if cloth then
		-- (a fold is as deep as its cloth is dark: a linen's shade stays light)
		local deep=if cloth=="night" then .5 else .22
		for _,f in self.cloth.folds do
			f.f.BackgroundColor3=if cloth=="night" then Color3.fromRGB(34,43,84) else I.C.porcelain:Lerp(I.C.linen,.6)
			local function shade(k) return Color3.new(1-k,1-k,1-k*.88) end
			f.g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,shade(deep+f.k[1])),ColorSequenceKeypoint.new(.3,Color3.new(1,1,1)),ColorSequenceKeypoint.new(1,shade(deep+f.k[2]))})
		end
	end
	self.veiled=cloth~=nil
	local key=if drawing then drawing..(if color then color:ToHex() else "") else nil
	if key~=self.flareKey then
		self.flareKey=key
		self.flame.x=0;self.flame.v=0
		self.flicker=item and (if self.slot=="chakra" then D.FLICKER.chakra else D.FLICKER[item.id]) or nil
		if drawing then
			task.spawn(function()
				local picture=I.picture(drawing)
				if self.flareKey~=key then return end
				for _,l in self.flare.two do
					if picture then pcall(function() (l::any).ImageContent=picture end) end
					l.ImageColor3=color or Color3.new(1,1,1);l.Visible=picture~=nil
				end
				self.flame.x=0;self.flame.v=0;self.flaming=picture~=nil;self.moving=true
			end)
		else self.flaming=false end
	end
	self.moving=true
end
-- (the cloth and the drawing where they are now; `move` calls it while something moves)
function D:draw_veil(dt)
	local v,f=self.veil,self.flame
	local a=D.spring(v,if self.veiled then 1 else 0,D.TIME.land,dt)
	local b=D.spring(f,if self.veiled and self.flaming then 1 else 0,D.TIME.near,dt)
	local him=self.L.him
	local c,h=self.cloth,math.max(.05,D.VEIL.h*v.x)
	c.g.Enabled=v.x>.01;c.p.Transparency=1
	c.p.Size=Vector3.new(D.VEIL.w,h,.08);c.p.CFrame=self.at*CFrame.new(D.VEIL.x,D.VEIL.top-h/2,him.Z+D.VEIL.back)
	local g=self.flare
	g.g.Enabled=f.x>.01
	g.p.CFrame=self.at*CFrame.new(him.X,D.FLARE.up+D.FLARE.h*(D.FLARE.foot-.5),him.Z+D.FLARE.back)
	g.hold.Size=UDim2.fromScale(.72+.28*f.x,f.x)
	self.veilBusy=a or b
end
-- What is drawn goes on living (still when he has asked for less motion).
function D:burn()
	local g=self.flare
	if not g or not g.g.Enabled or K.reduced() then return end
	local t=os.clock()
	local turn=if self.flicker then math.floor(t*self.flicker)%2 else 0
	g.two[1].ImageTransparency=turn;g.two[2].ImageTransparency=1-turn
	if self.flicker then
		local x=self.flame.x;g.hold.Size=UDim2.fromScale(.72+.28*x,x*(1+.018*math.sin(t*5)))
	else
		g.hold.Position=UDim2.fromScale(.5,D.FLARE.foot+.010*math.sin(t*1.3));g.two[1].Rotation=1.6*math.sin(t*.8)
	end
end
-- (pure) Is this look « nothing »? (the catalogue's « no aura » is not marked `none`, it has no effect)
function D.nothing(slot,item) return item.none==true or (slot=="aura" and D.auraOf(item)==nil) end
-- (pure) The aura a look puts on him, nil: none.
function D.auraOf(item) return if item and not item.none and (item.tier or item.fx) then item.id else nil end
-- His chakra in his hands, in the colour he tries: it climbs from his fists and lights his chest.
-- (a dark one does not shine: it smokes)
function D:charge(m,color)
	local key=if color then color:ToHex() else nil
	if m:GetAttribute("DressingChakra")==key then return end
	m:SetAttribute("DressingChakra",key)
	for _,d in m:GetDescendants() do if d.Name=="DressingChakra" then d:Destroy() end end
	if not color then return end
	local _,_,light=color:ToHSV()
	local dark=light<.35
	pcall(function()
		local emitter=require(script.Parent.AwakenFX).emitter
		for _,name in {"RightHand","LeftHand"} do
			local hand=m:FindFirstChild(name)
			if hand then
				local e=emitter(hand,"flame",{Rate=22,Lifetime=NumberRange.new(.35,.6),Speed=NumberRange.new(.5,1.3),Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,
					Acceleration=Vector3.new(0,5,0),Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),if dark then .12 else .35),color),LightEmission=if dark then 0 else .6,
					Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.6,.38),NumberSequenceKeypoint.new(1,0)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(.6,.5),NumberSequenceKeypoint.new(1,1)}),ZOffset=.2})
				e.Name="DressingChakra";e.Enabled=true
			end
		end
	end)
	local torso=m:FindFirstChild("UpperTorso")
	if torso and not dark then K.make("PointLight",torso,{Name="DressingChakra",Color=color,Brightness=1.6,Range=8,Shadows=false}) end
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
		self:draw();self:say();self:tell("All mine.","joy")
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
	self:go(slot);self:tell(nil)
	self:drawKinds(self:kinds())
	if not D.GESTURE[slot] then self.actor.want=if D.BEHIND[slot] then 205 else 24 end
	self:decorate()
	task.spawn(function()
		if self:ready(slot,mine) and self.open and mine==self.ask then
			self:draw();self:say()
			self:present()
			self:fetch(mine)
		end
	end)
end
-- (V8) A page of gestures or of chakra opens on him doing what he already has, not on him waiting.
function D:present()
	local slot=self.slot
	local cur=self:current(slot)
	local item=cur and cur.item
	if not item or D.nothing(slot,item) then return end
	if D.GESTURE[slot] then self.actor:play({item.clip});self.actor.want=if D.SIDE[item.clip] then 56 else 14;self:face(D.mood(item,slot,1))
	elseif (slot=="aura" or slot=="chakra") and not K.reduced() then self.actor.want=16;self.actor:pose(D.REACT[slot]) end
end
-- The rest of this rail, then the kinds he may open next, made while he looks (one at a time, given
-- up when he moves).
function D:fetch(mine)
	self:ready(self.slot,mine,true,true)
	for _,slot in self:kinds() do
		if mine~=self.ask or not self.open then return end
		self:ready(slot,mine,true)
	end
end
function D:setFamily(id)
	if id==self.family then return end
	self.family=id
	if self.open then self.arrive={x=.022,v=0} end
	K.sound("paper")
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
	K.sound("paper")
	self:show()
end
-- ------------------------------------------------------------------ in, out
-- While he reads the menu: the workshop's pieces, then the cut garments, one a frame. Nothing is
-- put in the world.
function D.warm()
	if D.warming then return end
	D.warming=true
	task.spawn(function()
		pcall(I.ready)
		pcall(Sets.prepare,D.NEEDS)
		for _,name in D.DRAWN do pcall(I.picture,name);task.wait() end
		for _,name in D.FACES do pcall(I.picture,"face_"..name);task.wait() end
		for _,slot in D.FAMILIES[1].slots do
			local seen={}
			for _,item in Shop.inSlot(slot) do
				local cut=slot~="set" and D.cutOf(item.id)
				if cut and not seen[cut] then seen[cut]=true;pcall(Dress.template,cut);task.wait() end
			end
		end
	end)
end
-- What he is told on the screen he still has: at its foot, unless something is read there (a phone: the menu's own words).
function D:cover(text:string)
	local w=self.wait
	w.Text=text;w.AnchorPoint=Vector2.new(.5,1);w.Position=UDim2.new(.5,0,1,-26);w.Size=UDim2.fromOffset(620,30)
	pcall(function()
		local Place=require(script.Parent.SayPlace)
		local view,z=self.gui.AbsoluteSize,w.TextBounds
		local busy=Place.busy(self.gui.Parent,{},self.gui)
		local at={x=(view.X-z.X)/2,y=view.Y-41-z.Y/2,w=z.X,h=z.Y}
		for _,b in busy do if Place.touches(at,b) then
			local to=Place.find(z,view,1,K.bar(),view.Y<560 and view.X>view.Y,busy)
			w.AnchorPoint=Vector2.zero;w.Position=UDim2.fromOffset(to.X-10,to.Y);w.Size=UDim2.fromOffset(z.X+20,z.Y)
			break
		end end
	end)
	w.Visible=true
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
	-- (made: the wait is over, even while the cloth passes; else the words stay on the workshop)
	local made=false
	-- (27/12: he left the menu, and the words stayed in the street until all was made) they are there while he is
	task.delay(D.LATE,function()
		while self.coming and not made and mine==self.ask do
			local here=self.actions.still==nil or self.actions.still()
			if here~=self.wait.Visible then if here then self:cover("The tailor is laying out your clothes…") else self.wait.Visible=false end end
			task.wait(.1)
		end
	end)
	task.spawn(function()
		local function gone() return mine~=self.ask or not (self.actions.still==nil or self.actions.still()) end
		local ok,err=pcall(function()
			I.ready();Sets.prepare(D.NEEDS)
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
			self:tallness();self:face(nil)
			self.log.body=os.clock()-t0
			-- the first page
			local kinds=self:kinds()
			if not (self.slot and table.find(kinds,self.slot)) then
				local k=self.kept[self.family]
				self.slot=if k and table.find(kinds,k) then k else D.opens(kinds,self:style())
			end
			self:layout()
			self:go(self.slot);self.nearer.x,self.nearer.v=self.near,0;self.risen.x,self.risen.v=self.rise,0
			if not self:ready(self.slot,mine) or gone() then return end
			self.log.page=os.clock()-t0
			self:draw();self:say();self:move(1/60);self:settle()
			-- drawn twice where nobody looks: it is on the graphics card when it is seen
			RunService.RenderStepped:Wait();RunService.RenderStepped:Wait()
		end)
		local left=gone()
		made=true
		self.coming=nil;self.wait.Visible=false
		if left then self:rest();return end
		if not ok then
			warn("[Dressing] ",err)
			self:rest()
			self:cover("The workshop did not open. Try again")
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
			if self.open and D.familyOf(self.slot)=="expression" then self:present() elseif self.open and not K.reduced() then self.actor:settle() end
		end)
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
	-- (seen with the WILD SPIKES: over the curtain's names) near, the top of his hair stays under the curtain
	if self.nearTop then self.homeNear=Vector3.new(self.nearTop.X,self.nearTop.Y-self.tall,self.nearTop.Z);self.moving=true end
end
-- The cut: one frame, from the village to the terrace.
function D:enter()
	if self.actions.enter then pcall(self.actions.enter) end
	self.open=true;K.turned(self,true)
	self:day(true)
	self:park(false)
	self.arrive={x=.085,v=0}
	if K.reduced() then self.actor:settle(true) else self.actor:pose({{"A",0}}) end
	self:lens()
	self.root.Visible=true
	pcall(function() RunService:UnbindFromRenderStep("NinjaDressingLens") end)
	RunService:BindToRenderStep("NinjaDressingLens",Enum.RenderPriority.Camera.Value+5,function(dt)
		local ok,err=pcall(self.lens,self,dt)
		if not ok and not self.told_ then self.told_=true;warn("[Dressing] ",err) end
		pcall(self.live,self)
		pcall(self.burn,self)
		pcall(self.actor.step,self.actor)
	end)
	self:refresh(self.kits)
	task.spawn(self.fetch,self,self.ask)
end
-- Out of sight, kept for the next time; nothing asked before counts any more.
function D:rest()
	self.root.Visible=false
	if self.set and self.actor and self.eye then self:park(true) end
end
function D:cancel()
	self.ask+=1
	self.wait.Visible=false
end
function D:openAt(kits) self:open_(kits) end
function D:close()
	if self.coming then self:cancel();return end
	if not self.open then return end
	self.open=false;K.turned(self,false)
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
	self:day(false)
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
