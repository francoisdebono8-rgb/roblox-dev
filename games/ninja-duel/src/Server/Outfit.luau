-- The ninja outfit over the player's own avatar (DEC-040, user 14/11: « que
-- l'utilisateur ait juste son avatar mais il arrive genre nu et on ait un petit
-- truc de customisation de personnage. Genre au début on propose des trucs
-- simples mais qui font un peu de tenue ninja »).
--
-- Two things:
--   * Outfit.strip: his Roblox avatar keeps its body, face and hair; its
--     clothes and every other accessory come off (the walk in Konoha,
--     Server/Hub; the duel's body, Server/AvatarBody).
--   * Outfit.wear: the pieces he chose (Shared/Shop, slots set/top/bottom/
--     arms/feet) are put on, welded to his body parts, never colliding nor
--     hit. A piece is cloth over the part it covers, sized on that part, so it
--     fits any avatar at the game's standard scales. The ANIMATEUR's modelled
--     pieces (OutfitMeshes, when they exist) replace these by name.
local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)
local Outfit={}

-- The rigid accessory lists of a description that come off (hair stays).
Outfit.RIGID={"HatAccessory","FaceAccessory","NeckAccessory","ShouldersAccessory","FrontAccessory","BackAccessory","WaistAccessory"}

-- (20/11, the OUTILLEUR's fitting room: Femme, Vanessa and Big Bill came out
-- bald) Many bundles' hair is filed as a hat. A hat whose name says hair is
-- kept with the hair. `info(id)` → its name (MarketplaceService by default).
Outfit.HAIR={"hair","ponytail","pony tail","braid","bun","pigtail","bangs","curl","afro","mohawk","locks","cheveux","coiffure"}
function Outfit.isHair(name)
	name=string.lower(tostring(name or ""))
	for _,word in Outfit.HAIR do if string.find(name,word,1,true) then return true end end
	return false
end
function Outfit.hairInHats(desc,info)
	info=info or function(id)
		local name=nil
		pcall(function() name=game:GetService("MarketplaceService"):GetProductInfo(id).Name end)
		return name
	end
	local hair={}
	local ok,list=pcall(function() return desc.HatAccessory end)
	if not ok or type(list)~="string" or list=="" then return hair end
	for _,part in string.split(list,",") do
		local id=tonumber(part)
		if id and id>0 then
			if Outfit.isHair(info(id)) then table.insert(hair,tostring(id)) end
		end
	end
	return hair
end

-- His avatar without its clothes: body, face and hair. Changes `desc` (a
-- HumanoidDescription) and returns it. `info`: see Outfit.hairInHats.
function Outfit.strip(desc,info)
	if not desc then return nil end
	pcall(function() desc.Shirt=0;desc.Pants=0;desc.GraphicTShirt=0 end)
	local hair=Outfit.hairInHats(desc,info)
	for _,key in Outfit.RIGID do pcall(function() (desc::any)[key]="" end) end
	-- (21/11, the OUTILLEUR's fitting room: Big Bill still bald) A hair filed
	-- as a hat stays in HatAccessory: moved to HairAccessory, Roblox built
	-- nothing for it (0 accessory, against 1 from HatAccessory, same object).
	if #hair>0 then pcall(function() desc.HatAccessory=table.concat(hair,",") end) end
	-- Layered clothing and shoes go; layered hair stays.
	pcall(function()
		local keep={}
		for _,a in desc:GetAccessories(false) do
			if a.AccessoryType==Enum.AccessoryType.Hair then table.insert(keep,a) end
		end
		desc:SetAccessories(keep,false)
	end)
	return desc
end

local function rgb(c) return Color3.fromRGB(c[1],c[2],c[3]) end
-- `on` → the body parts it names (UpperArm: both sides).
local SIDES={UpperArm=true,LowerArm=true,Hand=true,UpperLeg=true,LowerLeg=true,Foot=true}
function Outfit.parts(model,on)
	local out={}
	local names=if SIDES[on] then {"Left"..on,"Right"..on} else {on}
	for _,name in names do
		local p=model:FindFirstChild(name)
		if p and p:IsA("BasePart") then table.insert(out,p) end
	end
	return out
end

local function cloth(holder,body,name,size,offset,color,material)
	local p=Instance.new("Part")
	p.Name=name;p.Size=size;p.Color=color;p.Material=material
	p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=false
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	p.CFrame=body.CFrame*offset
	local weld=Instance.new("WeldConstraint");weld.Part0=body;weld.Part1=p;weld.Parent=p
	p.Parent=holder
	return p
end

-- One piece on one body part. The kinds:
--   shell (default): cloth round the part, `h` of its height from `y0`;
--   band: a thin wrap round it (bandages, ties, belts);
--   collar: a raised collar on the torso's top; shoulders: across the top;
--   vest: a thicker shell on the torso with two pockets in front;
--   sash: a band across the chest; tail: cloth hanging down from the hips.
-- (15/11) The legs' length against the standard R15's (2.41), for what hangs
-- from the hips (a tail): its length follows the legs, not the hips' height
-- (0.4 standard, often 0.6 to 1 on a bundle).
-- (26/12, the one body) the legs the pieces are modelled on (Shared/OutfitMeshes.Ref)
Outfit.LEGS=1.217+1.193
pcall(function()
	local R=require(game:GetService("ReplicatedStorage").NinjaDuel.OutfitMeshes).Ref
	Outfit.LEGS=R.RightUpperLeg.Y+R.RightLowerLeg.Y
end)
function Outfit.legScale(model)
	local up,low=model and model:FindFirstChild("RightUpperLeg"),model and model:FindFirstChild("RightLowerLeg")
	if not (up and low) then return 1 end
	return (up.Size.Y+low.Size.Y)/Outfit.LEGS
end
function Outfit.piece(holder,body,spec,colors,legs)
	local s=body.Size
	local color=rgb((colors and colors[spec.c]) or {120,120,120})
	-- (19/11, seen in Studio) Fabric reads near-black under the game's light:
	-- the cloth wears the prodigies' SmoothPlastic (Client/OutfitDress does the same).
	local material=Enum.Material[spec.mat or "SmoothPlastic"] or Enum.Material.SmoothPlastic
	if material==Enum.Material.Fabric then material=Enum.Material.SmoothPlastic end
	local pad=spec.pad or .06
	local kind=spec.kind or "shell"
	local y0,h=spec.y0 or 0,spec.h or 1
	-- (y0, h) as a box's centre and height along the part (its top is +Y/2)
	local function along(top,height) return s.Y/2-top*s.Y-height*s.Y/2 end
	if kind=="shell" or kind=="band" then
		local grow=if kind=="band" then pad+.04 else pad
		return cloth(holder,body,"Cloth",Vector3.new(s.X+2*grow,math.max(.05,h*s.Y),s.Z+2*grow),CFrame.new(0,along(y0,h),0),color,material)
	elseif kind=="collar" then
		local hh=(spec.h or .2)*s.Y
		return cloth(holder,body,"Collar",Vector3.new(s.X*.62,hh,s.Z+2*pad),CFrame.new(0,s.Y/2+hh/2-.02,0),color,material)
	elseif kind=="shoulders" then
		return cloth(holder,body,"Shoulders",Vector3.new(s.X+2*pad+.04,s.Y*.22,s.Z+2*pad+.04),CFrame.new(0,s.Y/2-s.Y*.11,0),color,material)
	elseif kind=="vest" then
		local v=cloth(holder,body,"Vest",Vector3.new(s.X+2*pad+.14,s.Y*.86,s.Z+2*pad+.16),CFrame.new(0,-s.Y*.05,0),color,material)
		for _,side in {-1,1} do
			cloth(holder,body,"Pocket",Vector3.new(s.X*.26,s.Y*.22,.12),CFrame.new(side*s.X*.24,-s.Y*.18,-(s.Z/2+pad+.14)),color,material)
		end
		return v
	elseif kind=="sash" then
		return cloth(holder,body,"Sash",Vector3.new(s.X*1.25,s.Y*.18,s.Z+2*pad+.06),CFrame.new(0,0,0)*CFrame.Angles(0,0,math.rad(-38)),color,material)
	elseif kind=="cape" then
		-- (19/11, vague 2) a cape off the shoulders, down the back to the knees
		local len=s.Y*2.3*(legs or 1)
		local cape=cloth(holder,body,"Cape",Vector3.new(s.X*1.08,len,.1),CFrame.new(0,s.Y/2-len/2+.02,s.Z/2+pad+.08)*CFrame.Angles(math.rad(-4),0,0),color,material)
		cloth(holder,body,"Shoulders",Vector3.new(s.X+2*pad+.04,s.Y*.14,s.Z+2*pad+.04),CFrame.new(0,s.Y/2-s.Y*.07,0),color,material)
		return cape
	elseif kind=="scroll" then
		-- (19/11, vague 2) a big scroll across the back, its two caps
		local len=s.Y*1.5
		local cap=colors and colors.Cap and rgb(colors.Cap) or color
		local at=CFrame.new(0,0,s.Z/2+pad+.32)*CFrame.Angles(0,0,math.rad(38))
		local roll=cloth(holder,body,"Scroll",Vector3.new(.5,len,.5),at,color,material)
		for _,side in {-1,1} do cloth(holder,body,"ScrollCap",Vector3.new(.56,.14,.56),at*CFrame.new(0,side*(len/2+.05),0),cap,material) end
		return roll
	elseif kind=="tail" then
		-- the standard hips (0.4) times 1.6, along the legs
		local hh=h*.4*1.6*(legs or 1)
		return cloth(holder,body,"Tail",Vector3.new(s.X+2*pad+.1,hh,s.Z+2*pad+.1),CFrame.new(0,-s.Y/2-hh/2+s.Y*.3,0),color,material)
	end
	return nil
end

-- What he wears, from his looks (Progression.looks): a master's outfit
-- covers the four slots; else each slot's piece; then the accessories (mask,
-- cape, back). Item ids, in order.
-- (26/11, the OUTILLEUR's duel robot: « un profil neuf se bat avec le bandeau
-- seul », his avatar without clothes; DEC-054, François: « je veux plus qu'il
-- apparaisse nu ») No top and no master's outfit (a new profile, a profile not
-- loaded, a player who never dressed): the base outfit, in Konoha and in every
-- duel, in what he left empty.
Outfit.BASE=Shop.BASE
function Outfit.items(looks)
	looks=looks or {}
	local out={}
	if looks.set then
		table.insert(out,looks.set)
	else
		local bare=looks.top==nil
		for _,slot in Shop.OutfitSlots do
			local id=looks[slot] or (if bare then Outfit.BASE[slot] else nil)
			if id then table.insert(out,id) end
		end
	end
	-- (19/11, vague 2) the accessories go over either: a mask, a cape, what
	-- he carries on his back
	for _,slot in Shop.AccessorySlots or {} do if looks[slot] then table.insert(out,looks[slot]) end end
	-- (20/11, DEC-044) a headband with the ANIMATEUR's model goes with the
	-- outfit (the client puts the model on); not over a set with its own
	local Headband=require(script.Parent.Headband)
	local band=Headband.worn(looks)
	if band and Headband.modelled(band) then table.insert(out,band) end
	-- (22/11, the ANIMATEUR's seven hair styles, slot "hair") a style on his head
	local style=Outfit.hairStyle(looks)
	if style then table.insert(out,style.id) end
	return out
end
-- The hair style he wears (an item of the slot "hair" with its pieces), or nil:
-- his own hair.
function Outfit.hairStyle(looks)
	local item=looks and looks.hair and Shop.item(looks.hair)
	if item and item.slot=="hair" and item.pieces and not item.none then return item end
	return nil
end

-- Dresses `model` (an R15 body) in `looks`; an older outfit comes off first.
-- Returns the outfit's holder (nil: nothing to wear).
-- (21/11, DEC-047) His hair painted (looks.hairColor, Shared/CatalogStyle):
-- the hair's texture set aside (kept on the part, put back with his own
-- colour) and the part painted flat, the anime way.
-- (22/11) A hair style worn hides his own hair (the ANIMATEUR: « quand une
-- coiffure est portée, il faut cacher les cheveux de l'avatar »); taken off,
-- his hair comes back as it was.
function Outfit.hairColor(model,looks)
	if not model then return end
	local item=looks and looks.hairColor and Shop.item(looks.hairColor)
	local c=item and item.colors and item.colors.Hair
	local color=c and Color3.fromRGB(c[1],c[2],c[3])
	local styled=Outfit.hairStyle(looks)~=nil
	for _,accessory in model:GetChildren() do
		if accessory:IsA("Accessory") and (accessory.AccessoryType==Enum.AccessoryType.Hair or Outfit.isHair(accessory.Name)) then
			local handle=accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				if styled and handle:GetAttribute("NinjaHairHidden")==nil then
					handle:SetAttribute("NinjaHairHidden",handle.Transparency);handle.Transparency=1
				elseif not styled and handle:GetAttribute("NinjaHairHidden")~=nil then
					handle.Transparency=handle:GetAttribute("NinjaHairHidden");handle:SetAttribute("NinjaHairHidden",nil)
				end
				local mesh=handle:FindFirstChildOfClass("SpecialMesh")
				local textured=if mesh then mesh else (if handle:IsA("MeshPart") then handle else nil)
				local key=if mesh then "TextureId" else "TextureID"
				if color then
					if textured and handle:GetAttribute("NinjaHairTexture")==nil then handle:SetAttribute("NinjaHairTexture",(textured::any)[key] or "");handle:SetAttribute("NinjaHairColor",handle.Color) end
					if textured then pcall(function() (textured::any)[key]="" end) end
					handle.Color=color
				elseif handle:GetAttribute("NinjaHairTexture")~=nil then
					if textured then pcall(function() (textured::any)[key]=handle:GetAttribute("NinjaHairTexture") end) end
					local was=handle:GetAttribute("NinjaHairColor")
					if typeof(was)=="Color3" then handle.Color=was end
					handle:SetAttribute("NinjaHairTexture",nil);handle:SetAttribute("NinjaHairColor",nil)
				end
			end
		end
	end
end
function Outfit.wear(model,looks)
	if not model then return nil end
	looks=looks or {}
	pcall(Outfit.hairColor,model,looks)
	for _,old in model:GetChildren() do if old:GetAttribute("NinjaOutfit") then old:Destroy() end end
	local ids=Outfit.items(looks)
	if #ids==0 then return nil end
	local holder=Instance.new("Model");holder.Name="NinjaOutfit";holder:SetAttribute("NinjaOutfit",table.concat(ids,","))
	-- (22/11) the hair style painted his chosen hair colour (Client/OutfitDress
	-- paints the modelled style's Hair with it)
	local paint=looks.hairColor and Shop.item(looks.hairColor)
	local hairPaint=paint and paint.colors and paint.colors.Hair
	if hairPaint and Outfit.hairStyle(looks) then holder:SetAttribute("NinjaHairPaint",Color3.fromRGB(hairPaint[1],hairPaint[2],hairPaint[3])) end
	-- (built whole before it is parented: the client's OutfitDress sees it
	-- once, with all its pieces)
	for _,id in ids do
		local item=Shop.item(id)
		if item and require(script.Parent.Garment).ready(id) then
			-- (20/12, DEC-061/062) what the ANIMATEUR made and uploaded for it,
			-- first: layered garments fitted to this body by Roblox, or a rigid
			-- piece (hair, headband…) held by its attachment (Server/Garment).
			-- The old ways only for what has none yet; the client's OutfitDress
			-- puts no rigid model over them.
			local paint=if item.slot=="hair" and hairPaint then {Hair=hairPaint} else nil
			require(script.Parent.Garment).wear(model,id,paint or item.colors)
			local layered=holder:GetAttribute("NinjaLayered")
			holder:SetAttribute("NinjaLayered",if layered then layered..","..id else id)
		elseif item and item.slot=="headband" then
			-- its cloth band, hidden by the client once the model is on
			require(script.Parent.Headband).build(holder,model,item)
			for _,p in holder:GetChildren() do if p:GetAttribute("NinjaItem")==nil then p:SetAttribute("NinjaItem",id) end end
		elseif item and item.pieces and not item.none then
			local colors=item.colors
			if item.slot=="hair" and hairPaint then colors=table.clone(colors or {});colors.Hair=hairPaint end
			for _,spec in item.pieces do
				for _,body in Outfit.parts(model,spec.on) do Outfit.piece(holder,body,spec,colors,Outfit.legScale(model)) end
			end
			-- (19/11) each cloth piece knows its look: the client hides only the
			-- pieces of the looks it has a model for (a cape stays over a
			-- modelled tunic)
			for _,p in holder:GetChildren() do if p:GetAttribute("NinjaItem")==nil then p:SetAttribute("NinjaItem",id) end end
		end
	end
	holder.Parent=model
	return holder
end

return Outfit
