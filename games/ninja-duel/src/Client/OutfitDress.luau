-- The ninja outfit's modelled pieces on every avatar this screen sees (DEC-040;
-- the ANIMATEUR's models, Shared/OutfitMeshes, PR #111). The server dresses an
-- avatar with cloth pieces (Server/Outfit: a holder "NinjaOutfit" whose
-- attribute lists the items); here each piece the item has a model for is
-- built once (Client/MeshKit, an EditableMesh baked into content: nothing to
-- upload), then put on: scaled by the body part's size over the standard
-- R15 part's (Ref), welded at body.CFrame * (o scaled), painted with the
-- item's colour slot (the vertex colours are shading). The server's cloth
-- pieces then hide on this screen only. No model, or no AssetService
-- (headless, a failed build): the cloth pieces stay.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local okMeshes,OutfitMeshes=pcall(require,Shared.OutfitMeshes)
local MeshKit=require(script.Parent.MeshKit)
local Dress={templates={},building={},dressed=setmetatable({},{__mode="k"})}

local function rgb(c) return Color3.fromRGB(c[1],c[2],c[3]) end

-- (19/11, seen in Studio) Under the game's darker light (12/11) the Fabric
-- material reads near-black whatever its colour: a sand tunic, a green one and
-- Naruto's orange all came out as dark knit, beside prodigies dressed in
-- SmoothPlastic. A cloth piece wears the prodigies' material, its colour shows.
Dress.MATERIAL={[Enum.Material.Fabric]=Enum.Material.SmoothPlastic}
function Dress.material(m) return Dress.MATERIAL[m] or m end
-- An item's colour for a slot: the Shop's, else the model's new slot.
function Dress.color(item,model,slot)
	local c=item and item.colors and item.colors[slot]
	if not c and okMeshes and OutfitMeshes.NewSlots[model] then c=OutfitMeshes.NewSlots[model][slot] end
	return c and rgb(c) or Color3.fromRGB(128,128,128)
end

-- Where a piece goes on `body`: its size and its CFrame (the contract of
-- Shared/OutfitMeshes).
-- (15/11, François: « les tenues ne s'adaptent pas aux personnages », the
-- pieces measured against their parts) A coat's tails, a robe's skirt hang
-- from the hips (LowerTorso) down along the legs, about four times the hips'
-- own height: scaled by the hips alone, they came out one and a half to two
-- and a half times too long on the avatars whose hips are thicker than the
-- standard 0.4 (most bundles), and that far too low. The part of such a piece
-- above the hips' bottom still follows the hips; the part below follows the
-- legs (upper + lower leg against the standard's). `character`: the body's
-- model (its legs); without it, the hips alone, as before.
local LEGS={"RightUpperLeg","RightLowerLeg"}
function Dress.legScale(character)
	if not character or not okMeshes then return nil end
	local have,want=0,0
	for _,name in LEGS do
		local leg=character:FindFirstChild(name)
		local ref=OutfitMeshes.Ref[name]
		if not (leg and leg:IsA("BasePart") and ref) then return nil end
		have+=leg.Size.Y;want+=ref.Y
	end
	return have/want
end
-- (26/11, passe 2, ANIMATEUR, measured in the game on François's avatar and 5 others: the
-- hands' boxes are 3 to 3.7 times as tall as the standard's, the feet's 2.7 to 3.3, for a
-- width under 1) A piece on a hand or a foot is not stretched as tall as the box: its height
-- follows the box's width and depth (at most 1.2 times them), and it keeps its place from the
-- end it was modelled at (the wrist for a hand's wrap, the sole for a sandal).
Dress.ENDS={LeftHand=true,RightHand=true,LeftFoot=true,RightFoot=true}
Dress.SOLE={LeftFoot=true,RightFoot=true}
-- (26/11, passe 2: « les protège-bras flottent aux poignets ») A modern avatar's arm is a round
-- mesh inside its box: measured on François's body (its EditableMesh, mid-height), the forearm
-- fills .84 of its box across and the upper arm .83; the legs and the hands fill theirs. A piece
-- sized to the box stood off the arm all round. On those arms the pieces come in to the mesh;
-- the blocky body (the R15 block meshes, 7430070991-7430071119) fills its box and keeps them.
-- (26/11, seen on six bodies) The hand is round too, narrower at the wrist than its box (.55 of
-- it at the top): a band at the wrist stood out as a flat plate beside the hand.
Dress.FILL={LeftUpperArm=.86,RightUpperArm=.86,LeftLowerArm=.88,RightLowerArm=.88,LeftHand=.8,RightHand=.8}
-- The arm and hand pieces are round now (tools/blender/outfit_models.ROUND): on the blocky body's
-- square arm they open up this much so the arm's corners stay inside.
Dress.BLOCKY_OPEN=1.15
Dress.BLOCKY={["7430071044"]=true,["7430071041"]=true,["7430071005"]=true,["7430071013"]=true,
	["7430070991"]=true,["7430070997"]=true}
function Dress.fill(body,on)
	local f=Dress.FILL[on]
	if not f then return 1 end
	if not body:IsA("MeshPart") then return Dress.BLOCKY_OPEN end   -- a plain block arm
	local okId,mesh=pcall(function() return body.MeshId end)
	local id=okId and string.match(tostring(mesh),"(%d+)%s*$")
	if id and Dress.BLOCKY[id] then return Dress.BLOCKY_OPEN end
	return f
end
function Dress.place(body,on,size,o,character)
	local ref=okMeshes and OutfitMeshes.Ref[on]
	if not ref then return nil end
	local k=Vector3.new(body.Size.X/ref.X,body.Size.Y/ref.Y,body.Size.Z/ref.Z)
	local k0=k
	local fill=Dress.fill(body,on)
	if fill~=1 then k=Vector3.new(k.X*fill,k.Y,k.Z*fill) end
	if Dress.ENDS[on] then
		local ky=math.min(k.Y,math.max(k0.X,k0.Z)*1.2)
		if ky<k.Y-1e-6 then
			local h=size.Y*ky
			local y
			-- (26/11, seen on six bodies) a foot's pieces all stand on the sole: a boot or a strap placed
			-- from the box's top (the ankle) hung off the foot on a modern avatar
			if o.Y>=0 and not Dress.SOLE[on] then   -- from the top: the wrist
				local fromTop=ref.Y/2-(o.Y+size.Y/2)
				y=body.Size.Y/2-fromTop*ky-h/2
			else             -- from the bottom: the sole
				local fromBottom=(o.Y-size.Y/2)+ref.Y/2
				y=-body.Size.Y/2+fromBottom*ky+h/2
			end
			return Vector3.new(size.X*k.X,h,size.Z*k.Z),body.CFrame*CFrame.new(o.X*k.X,y,o.Z*k.Z)
		end
	end
	local bottom=o.Y-size.Y/2+ref.Y/2
	local legs=if bottom<-.05 and on=="LowerTorso" then Dress.legScale(character) else nil
	if not legs then return size*k,body.CFrame*CFrame.new(o*k) end
	-- heights from the hips' bottom (standard units), then on this body
	local top=o.Y+size.Y/2+ref.Y/2
	local newTop=if top>0 then top*k.Y else top*legs
	local newBottom=bottom*legs
	local height=newTop-newBottom
	local y=-body.Size.Y/2+(newTop+newBottom)/2
	return Vector3.new(size.X*k.X,height,size.Z*k.Z),body.CFrame*CFrame.new(o.X*k.X,y,o.Z*k.Z)
end

-- (18/12) A piece fitted to this body's own shape (Client/OutfitFit): its part, a clone
-- placed on the body, or nil (the box placement then, Dress.place). Not for what hangs below
-- the hips (its legs' scale, Dress.place) nor the head, the hands and the feet.
local okFit,OutfitFit=pcall(require,script.Parent.OutfitFit)
function Dress.fitted(entry,body,onlyCached)
	if not okFit or not entry.spec or not okMeshes then return nil end
	local ref=OutfitMeshes.Ref[entry.on]
	if not ref then return nil end
	local size=entry.part.Size
	if entry.on=="LowerTorso" and entry.o.Y-size.Y/2+ref.Y/2<-.05 then return nil end
	local ok,made=pcall(OutfitFit.piece,entry.spec,entry.o,body,ref,entry.model..":"..tostring(entry.index),onlyCached)
	if not ok or not made then return nil end
	local p=made.part:Clone()
	p.CFrame=body.CFrame*made.offset
	p:SetAttribute("Fitted",true)  -- (read by the checks: a plugin's require is another module)
	return p
end

-- (19/12, INBOX-DEV-DEBUT, François: « des vêtements qui s'attachent mal au
-- personnage ») A WeldConstraint keeps the offset its parts have when it comes
-- into the world, not when it is made. The pieces were placed one item after
-- another, the next item's templates built in between (yields), and the folder
-- went into the body at the end: by then the limbs had moved on (walking,
-- the guard), and each piece kept the wrong offset for good (a sleeve behind
-- the arm, a trouser leg beside the knee). A Weld with its offset written at
-- the instant the piece is placed holds it whenever it comes in.
function Dress.attach(part,p)
	local w=Instance.new("Weld");w.Name="NinjaOutfitWeld"
	w.Part0=part;w.Part1=p
	w.C0=part.CFrame:ToObjectSpace(p.CFrame);w.C1=CFrame.identity
	w.Parent=p
	return w
end
function Dress.limbOf(p)
	local w=p:FindFirstChild("NinjaOutfitWeld") or p:FindFirstChildOfClass("WeldConstraint")
	return w and w.Part0
end

-- (seen in a duel, 18/12) Fitting a piece yields (the limb's mesh is read, the piece
-- built: seconds on a loaded machine, once 70 s): he stood undressed meanwhile, and a
-- piece placed from a CFrame read before that wait lay on the ground beside him. He is
-- dressed at once on the box; each piece is then built fitted here, out of the way, and
-- put in its place in one step, at its limb's CFrame of that instant, without a wait.
function Dress.refit(folder,body,later)
	for _,it in later do
		local part=it.p.Parent==folder and Dress.limbOf(it.p)
		if part and part.Parent==body then pcall(Dress.fitted,it.entry,part) end
	end
	if folder.Parent~=body then return end
	for _,it in later do
		local old=it.p
		local part=old.Parent==folder and Dress.limbOf(old)
		if part and part.Parent==body then
			local p=Dress.fitted(it.entry,part,true)
			if p then
				p.Anchored=false;p.Massless=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
				p.Color=old.Color;p.Material=old.Material
				p.LocalTransparencyModifier=old.LocalTransparencyModifier;p.Transparency=old.Transparency
				Dress.attach(part,p)
				p.Parent=folder
				old:Destroy()
			end
		end
	end
end

-- The templates of a model, built once (yields): {part, on, slot, o}, or nil.
function Dress.template(model)
	local t=Dress.templates[model]
	if t then return if t==false then nil else t end
	if Dress.building[model] then
		while Dress.building[model] do task.wait() end
		return Dress.templates[model] or nil
	end
	Dress.building[model]=true
	local made={}
	local ok=pcall(function()
		for _,spec in OutfitMeshes.Models[model] do
			local part=MeshKit.build(spec)
			table.insert(made,{part=part,on=spec.on,slot=spec.slot,o=Vector3.new(spec.o[1],spec.o[2],spec.o[3]),spec=spec,model=model,index=#made+1})
		end
	end)
	Dress.templates[model]=if ok and #made>0 then made else false
	Dress.building[model]=nil
	return Dress.templates[model] or nil
end

-- A server cloth piece hidden on this screen: its own Transparency (no other
-- system writes it here), its drawings off; held hidden if the server writes
-- it again (a duel's body hidden and shown back).
Dress.held=setmetatable({},{__mode="k"})
function Dress.hideCloth(piece)
	piece.LocalTransparencyModifier=1
	if piece.Transparency<1 then piece.Transparency=1 end
	for _,d in piece:GetDescendants() do
		if (d:IsA("Decal") or d:IsA("Texture")) and d.Transparency<1 then d.Transparency=1
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then d.Enabled=false end
	end
	if Dress.held[piece] then return end
	Dress.held[piece]=true
	pcall(function()
		piece:GetPropertyChangedSignal("Transparency"):Connect(function()
			if piece.Transparency<1 then piece.Transparency=1 end
		end)
	end)
end

-- Dresses the body that holds `holder` (a server "NinjaOutfit"); returns the
-- number of pieces put on.
function Dress.wear(holder)
	if not okMeshes then return 0 end
	local body=holder.Parent
	if not body then return 0 end
	local ids=string.split(holder:GetAttribute("NinjaOutfit") or "",",")
	local folder=Instance.new("Folder");folder.Name="NinjaOutfitMesh"
	local n=0
	local modelled={}
	local later={}  -- pieces on the box for now, fitted once built (Dress.refit)
	for _,id in ids do
		local model=OutfitMeshes.Items[id]
		local item=Shop.item(id)
		local t=model and Dress.template(model)
		if t and holder.Parent==body then
			modelled[id]=true
			for _,entry in t do
				local part=body:FindFirstChild(entry.on)
				if part and part:IsA("BasePart") then
					local p=Dress.fitted(entry,part,true)
					local size,cf
					if not p then size,cf=Dress.place(part,entry.on,entry.part.Size,entry.o,body) end
					if p or size then
						if not p then p=entry.part:Clone();p.Size=size;p.CFrame=cf end
						p.Anchored=false;p.Massless=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
						p.Color=Dress.color(item,model,entry.slot)
						-- (22/11) a hair style in his chosen hair colour (Server/Outfit)
						local paint=entry.slot=="Hair" and holder:GetAttribute("NinjaHairPaint")
						if typeof(paint)=="Color3" then p.Color=paint end
						p.Material=Dress.material(p.Material)
						Dress.attach(part,p)
						p.Parent=folder
						if not p:GetAttribute("Fitted") then table.insert(later,{p=p,entry=entry}) end
						n+=1
					end
				end
			end
		end
	end
	if n==0 or holder.Parent~=body then folder:Destroy() return 0 end
	folder.Parent=body
	-- the server's cloth pieces of the items now modelled: hidden here (19/11:
	-- only those; a look without a model, a cape, a scroll, stays in cloth)
	-- (27/11, François: « la tenue est buggée quand on arrive », seen in his
	-- Play: on the duel's body the server's cloth boxes of the tunic, the
	-- trousers, the sandals and the headband stood visible over their models,
	-- two outfits one inside the other) The body's other systems set every
	-- piece's LocalTransparencyModifier (BodyViews' fade, the lenses' fades,
	-- the perception's hiding) and gave them back 0. A hidden cloth piece is
	-- hidden by its own Transparency on this screen, held there when the
	-- server writes it again.
	local function hide(piece)
		local of=piece:GetAttribute("NinjaItem")
		if not (piece:IsA("BasePart") and (of==nil or modelled[of])) then return end
		Dress.hideCloth(piece)
	end
	for _,piece in holder:GetChildren() do hide(piece) end
	holder.ChildAdded:Connect(hide)
	Dress.dressed[holder]=folder
	if #later>0 and okFit and OutfitFit.enabled then task.spawn(Dress.refit,folder,body,later) end
	-- re-dressed by the server (the old holder goes): this one goes too
	holder.Destroying:Connect(function() if folder.Parent then folder:Destroy() end end)
	holder.AncestryChanged:Connect(function(_,parent) if parent==nil and folder.Parent then folder:Destroy() end end)
	return n
end

-- Watches the world: every outfit holder the server makes is dressed.
function Dress.start()
	if not okMeshes then return end
	local function seen(d)
		if d.Name=="NinjaOutfit" and d:IsA("Model") and d:GetAttribute("NinjaOutfit") and not Dress.dressed[d] then
			Dress.dressed[d]=true
			task.spawn(function() pcall(Dress.wear,d) end)
		end
	end
	workspace.DescendantAdded:Connect(seen)
	for _,d in workspace:GetDescendants() do seen(d) end
end

return Dress
