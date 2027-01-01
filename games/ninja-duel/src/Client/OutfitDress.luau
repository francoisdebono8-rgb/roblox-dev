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
local Dressed=require(script.Parent.Dressed)
local Dress={templates={},cut={},building={},dressed=setmetatable({},{__mode="k"}),geo=setmetatable({},{__mode="k"})}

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

-- (26/12, the one body) The box a piece was modelled on: the fighters' body (OutfitMeshes.Ref),
-- or Roblox's standard one for a piece marked `std` (Client/Cloth, the DESIGN's sewn garments).
function Dress.refOf(on,spec)
	if not okMeshes then return nil end
	if spec and spec.std and OutfitMeshes.RefStd then return OutfitMeshes.RefStd[on] end
	return OutfitMeshes.Ref[on]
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
-- (27/12, ANIMATEUR, the creases check in a duel, ND-A99: skin in a line across the back above
-- the sash, in the guard and even at rest) The DESIGN's sewn tunic (Client/Cloth, `std`) was cut
-- on Roblox's standard torso, where the chest's bottom IS the hips' top: its chest half ends
-- there, its hips' half starts there. On the fighters' body the two parts stand 0.15 apart round
-- the waist joint: the halves met edge to edge and the back opened as soon as he leaned. Such a
-- half is drawn on over the seam: the chest's down, the hips' up (studs), the other end in place.
Dress.SEAM={UpperTorso=-.24,LowerTorso=.2}
-- (DESIGN 31/12, seen in Studio from the player's own camera, village, forest and duel) The trousers and
-- the long sleeves « skinned in one piece » (Dress.CHAINS) were drawn off the limb, down and forward, as the
-- torso had been (ND-A95): bare thighs from behind, a jacket's sleeves under the shoulders. The limbs keep
-- their rigid pieces, one a part. So that a bent knee (elbow) does not open between the two, each is drawn on
-- over the joint (studs: the upper's down, the lower's up), the other end in place: only what is sewn of two
-- pieces that meet there. The eight masters' clothes are not touched: they stay as they were.
Dress.LAP={UpperLeg=-.22,LowerLeg=.22,UpperArm=-.2,LowerArm=.2}
Dress.LAP_NEAR=.07   -- the piece's edge is this near the joint (on the body it was modelled on)
Dress.LAP_MIN=.2     -- shorter, it is a band, a cuff
Dress.MASTERS={Naruto=true,Sasuke=true,Kakashi=true,Lee=true,Neji=true,Gaara=true,Minato=true,Itachi=true}
local function lapOf(entry)
	local limb=entry.on:gsub("^Left",""):gsub("^Right","")
	local lap=Dress.LAP[limb]
	local ref=lap and Dress.refOf(entry.on,entry.spec)
	if not ref then return nil end
	local h=entry.part.Size.Y
	if h<Dress.LAP_MIN then return nil end
	local edge=if lap<0 then entry.o.Y-h/2+ref.Y/2 else entry.o.Y+h/2-ref.Y/2
	if math.abs(edge)>=Dress.LAP_NEAR then return nil end
	return lap,limb
end
-- The pieces of a garment to draw on over a joint: {[entry]=studs}.
function Dress.laps(model,entries)
	local laps,at={},{}
	if Dress.MASTERS[model] then return laps end
	for _,e in entries do
		local lap,limb=lapOf(e)
		if lap then laps[e]=lap;at[limb]=true end
	end
	for e in laps do
		local other=if e.on:find("Upper") then e.on:gsub("^Left",""):gsub("^Right",""):gsub("Upper","Lower") else e.on:gsub("^Left",""):gsub("^Right",""):gsub("Lower","Upper")
		if not at[other] then laps[e]=nil end
	end
	return laps
end
function Dress.lap(body,lap,s,cf)
	local rel=body.CFrame:ToObjectSpace(cf)
	return s+Vector3.new(0,math.abs(lap),0),body.CFrame*CFrame.new(rel.X,rel.Y+lap/2,rel.Z)
end
local placeBox
function Dress.place(body,on,size,o,character,spec)
	local s,cf=placeBox(body,on,size,o,character,spec)
	local seam=s and spec and spec.std and Dress.SEAM[on]
	if not seam then return s,cf end
	local rel=body.CFrame:ToObjectSpace(cf)
	local half=body.Size.Y/2
	local top,bottom=rel.Y+s.Y/2,rel.Y-s.Y/2
	if seam<0 and math.abs(bottom+half)<.04 then bottom+=seam
	elseif seam>0 and math.abs(top-half)<.04 then top+=seam
	else return s,cf end
	return Vector3.new(s.X,top-bottom,s.Z),body.CFrame*CFrame.new(rel.X,(top+bottom)/2,rel.Z)
end
function placeBox(body,on,size,o,character,spec)
	local ref=Dress.refOf(on,spec)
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
	local ref=Dress.refOf(entry.on,entry.spec)
	if not ref then return nil end
	-- (27/12) a sewn torso half goes on the box, drawn over the waist's seam (Dress.SEAM)
	if entry.spec.std and Dress.SEAM[entry.on] then return nil end
	-- (26/12, the one body, seen in the village, ND-A95: the tunic pulled in off the shoulders) a
	-- body of the very size the piece was modelled on needs no fitting: the piece goes as modelled
	local bs=body.Size
	if math.abs(bs.X-ref.X)<.02 and math.abs(bs.Y-ref.Y)<.02 and math.abs(bs.Z-ref.Z)<.02 then return nil end
	local size=entry.part.Size
	if entry.on=="LowerTorso" and entry.o.Y-size.Y/2+ref.Y/2<-.05 then return nil end
	local ok,made=pcall(OutfitFit.piece,entry.spec,entry.o,body,ref,entry.model..":"..tostring(entry.index)..(if entry.spec.precise then "*" else ""),onlyCached)
	if not ok or not made then return nil end
	local p=made.part:Clone()
	p.CFrame=body.CFrame*made.offset
	p:SetAttribute("Fitted",true)  -- (read by the checks: a plugin's require is another module)
	if made.pos then Dress.geo[p]={spec=entry.spec,pos=made.pos} end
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
-- (25/12, the profiler: 45 ms in one frame as a duel begins, a dozen pieces built one after
-- the other) one piece a frame: a build that took its time leaves the next to the next frame.
Dress.BUILD=.003
function Dress.refit(folder,body,later)
	for _,it in later do
		local part=it.p.Parent==folder and Dress.limbOf(it.p)
		if part and part.Parent==body then
			local t0=os.clock()
			pcall(Dress.fitted,it.entry,part)
			if os.clock()-t0>Dress.BUILD then task.wait() end
		end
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

local function listOf(model) return if okMeshes and OutfitMeshes.Models then OutfitMeshes.Models[model] else nil end
-- The templates of a model, built once (yields): {part, on, slot, o}, or nil. `hurry` (01/01/2027, his own clothes as the game
-- starts): all its pieces asked at once, before anything else this screen builds (MeshKit.hurry); one after the other else, a
-- rival's or a passer-by's: a dozen pieces in the same frames are felt.
-- (timed in Studio that night: a villager in the same tunic had asked for it two seconds before him, a piece after the other behind
-- the weapons and the village: he stood ten seconds without it) What somebody else has begun goes on in a hurry for him.
function Dress.template(model,hurry:boolean?)
	local t=Dress.templates[model]
	-- (DESIGN 26/12, seen in the menu: the old tunic on him) the model's cloth can be replaced while its
	-- pieces are being built (Client/Cloth): pieces of the list it no longer has are built again
	if t~=nil and Dress.cut[model]~=listOf(model) then Dress.templates[model]=nil;t=nil end
	if t~=nil then return t or nil end
	local of=listOf(model)
	local begun=Dress.building[model]
	if begun and (begun.hurry or not hurry) then
		while Dress.building[model]==begun do task.wait() end
		return Dress.template(model)
	end
	local job={hurry=hurry==true and of~=nil,of=of,made=if begun and begun.of==of then begun.made else {}}
	Dress.building[model]=job
	local function piece(i,spec)
		if job.made[i] then return end
		local part=MeshKit.build(spec)
		job.made[i]=job.made[i] or {part=part,on=spec.on,slot=spec.slot,o=Vector3.new(spec.o[1],spec.o[2],spec.o[3]),spec=spec,model=model,index=i}
	end
	local ok=true
	if job.hurry then
		local left=#of
		for i,spec in of do
			task.spawn(function()
				if not MeshKit.hurry(piece,i,spec) then ok=false end
				left-=1
			end)
		end
		while left>0 do task.wait() end
	else
		ok=pcall(function() for i,spec in of do if Dress.building[model]==job then piece(i,spec) end end end)
		-- (he asked for it meanwhile: it is his to finish)
		if Dress.building[model]~=job then return Dress.template(model) end
	end
	Dress.templates[model]=if ok and #job.made>0 then job.made else false
	Dress.cut[model]=of
	Dress.building[model]=nil
	return Dress.template(model)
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
-- (24/12, Studio: on the page DUELS, a rival dressed, then his sleeves and his tunic
-- twisted off him a second later; « Failed to create empty EditableMesh » at every duel)
-- Who gets the sleeves that bend (Dress.skin): a body that moves. A ViewportFrame does
-- not drive their bones, and each keeps a live EditableMesh, of which a client has a
-- handful: not for a page's still body, nor for a rival who waits in the street.
function Dress.bends(holder,body)
	-- (DESIGN 26/12) unless the page keeps his joints alive (Client/PageActor, `jointed`)
	return holder:GetAttribute("NinjaAlive")==true or not (holder:GetAttribute("NinjaPreview")==true or body:GetAttribute("NinjaRival")~=nil)
end
-- Whether this body is the player's own, on his screen.
function Dress.his(body):boolean
	local ok,his=pcall(function()
		local me=game:GetService("Players").LocalPlayer
		return me~=nil and (me.Character==body or (body.Parent==workspace and body.Name==me.Name))
	end)
	return ok and his==true
end
-- Who is dressed before everything else: him; and a page's figure while the street is being built (what he chooses does not wait for
-- the lanterns, nor for thirty villagers).
function Dress.first(holder,body):boolean return Dress.his(body) or (holder:GetAttribute("NinjaPreview")==true and MeshKit.busy>=MeshKit.SLOTS) end
function Dress.wear(holder)
	if not okMeshes then return 0 end
	local body=holder.Parent
	if not body then return 0 end
	local ids=string.split(holder:GetAttribute("NinjaOutfit") or "",",")
	local folder=Instance.new("Folder");folder.Name="NinjaOutfitMesh"
	local n=0
	local modelled={}
	local later={}  -- pieces on the box for now, fitted once built (Dress.refit)
	-- (20/12, DEC-061) an item worn as layered clothing (Server/Garment) is on
	-- the body already, fitted by Roblox: no rigid model over it
	local layered=string.split(holder:GetAttribute("NinjaLayered") or "",",")
	-- (01/01/2027) every garment at once, before the rest
	local first=Dress.first(holder,body)
	if first then for _,id in ids do local model=OutfitMeshes.Items[id];if model and not table.find(layered,id) then task.spawn(Dress.template,model,true) end end end
	for _,id in ids do
		local model=if table.find(layered,id) then nil else OutfitMeshes.Items[id]
		local item=Shop.item(id)
		local t=model and Dress.template(model,first)
		if t and holder.Parent==body then
			modelled[id]=true
			if Dress.MASTERS[model] then folder:SetAttribute("Master",true) end
			local laps=Dress.laps(model,t)
			for _,entry in t do
				local part=body:FindFirstChild(entry.on)
				if part and part:IsA("BasePart") then
					local p=Dress.fitted(entry,part,true)
					local size,cf
					if not p then size,cf=Dress.place(part,entry.on,entry.part.Size,entry.o,body,entry.spec) end
					if size and laps[entry] then size,cf=Dress.lap(part,laps[entry],size,cf) end
					if p or size then
						if not p then
							p=entry.part:Clone();p.Size=size;p.CFrame=cf
							local ps=entry.part.Size
							Dress.geo[p]={spec=entry.spec,scale=Vector3.new(size.X/ps.X,size.Y/ps.Y,size.Z/ps.Z)}
						end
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
	local bends=Dress.bends(holder,body)
	if #later>0 and okFit and OutfitFit.enabled then
		-- (`Settled`: every piece is cut to this body, nothing moves on him any more; a page waits for it)
		task.spawn(function() Dress.refit(folder,body,later);folder:SetAttribute("Settled",true);if bends then pcall(Dress.skin,folder,body) end end)
	elseif bends then
		folder:SetAttribute("Settled",true)
		task.spawn(function() pcall(Dress.skin,folder,body) end)
	else folder:SetAttribute("Settled",true) end
	-- re-dressed by the server (the old holder goes): this one goes too
	holder.Destroying:Connect(function() if folder.Parent then folder:Destroy() end end)
	holder.AncestryChanged:Connect(function(_,parent) if parent==nil and folder.Parent then folder:Destroy() end end)
	return n
end

-- (19/12, François, after the CM's « les bras bizarres » : « Vraie correction : un bras d'un
-- seul tenant qui se déforme au pli (maillage skinné) ; ça touche tous les avatars ».) A
-- sleeve was two rigid pieces, one on the upper arm, one on the forearm: at the elbow they
-- parted or crossed, at the shoulder the sleeve's top stood out over the arm like a fin when
-- the arm moved. Once the body is dressed (and its pieces fitted), the pieces of each arm
-- and each leg become ONE skinned mesh per material: an EditableMesh with bones named after
-- the body's parts (the engine drives a bone by the part of the same name in the model, any
-- avatar, any rig), each vertex weighted between the limb it sat on and the next one, in a
-- band round the joint; the sleeve's top shares the torso's weight (the hips' for the
-- trousers), so it stays on the shoulder. The vertices are the pieces' own (the Blender
-- models of tools/blender/outfit_models.py, fitted to this body): only how they bend changes.
-- Seen in the game (ND-A28 to A32, 19/12): a sleeve made this way bends with the elbow when its
-- EditableMesh stays live (not baked) and the part is a child of the body's model itself.
Dress.CHAINS={
	{root="LeftUpperArm",low="LeftLowerArm",up="UpperTorso",upAtt="LeftShoulderRigAttachment",midAtt="LeftElbowRigAttachment",name="LeftArm"},
	{root="RightUpperArm",low="RightLowerArm",up="UpperTorso",upAtt="RightShoulderRigAttachment",midAtt="RightElbowRigAttachment",name="RightArm"},
	{root="LeftUpperLeg",low="LeftLowerLeg",up="LowerTorso",upAtt="LeftHipRigAttachment",midAtt="LeftKneeRigAttachment",name="LeftLeg"},
	{root="RightUpperLeg",low="RightLowerLeg",up="LowerTorso",upAtt="RightHipRigAttachment",midAtt="RightKneeRigAttachment",name="RightLeg"},
	-- (26/12, ANIMATEUR, the creases check on the Gi in a duel: the back opened above the belt in the
	-- heavy blow) the jacket's body bends at the waist in one piece, the hips' half and the chest's
	-- half sharing the joint, as a sleeve at the elbow. `above`: the second part is over the joint.
	-- (seen in the village, ND-A95: skinned so, the tunic sank half a stud on the chest, its top
	-- off the shoulders; rigid, it sits right) not yet: the torso keeps its rigid pieces
	-- {root="LowerTorso",low="UpperTorso",midAtt="WaistRigAttachment",name="Torso",above=true},
}
-- the blend round a joint: over this fraction of the limb's length on each side, the weight
-- goes from the limb's alone to half each at the joint.
-- (seen in a duel, ND-A34, Kakashi's long sleeve on an upper arm of 1.1 stud with its elbow
-- 0.27 above its end: at .3 the sleeve's lower half followed the forearm and the arm's top
-- came out of it) a narrow band, like a real elbow's fold
Dress.SKIN_BAND=.1
-- the shoulder (the hips): the sleeve's top takes up to this much of the torso's motion.
-- (seen in a duel, ND-A31, Kakashi's set: at .2 the sleeve's top stayed behind when the arm
-- swung forward and the arm's top showed bare) none: the sleeve stays whole on the arm
Dress.SKIN_UP=.3
Dress.SKIN_UP_BAND=.1
Dress.skinEnabled=true
local unpacked={}
local function geometryOf(spec)
	local g=unpacked[spec]
	if g==nil then
		local ok,pos,col,tri=pcall(MeshKit.unpack,spec)
		g=if ok and pos and #pos>0 then {pos=pos,col=col,tri=tri} else false
		unpacked[spec]=g
	end
	return g or nil
end
-- A limb's rest pose in another's space, through their shared joint's attachments.
local function rest(from,to,attName)
	local a=from:FindFirstChild(attName);local b=to:FindFirstChild(attName)
	if not (a and b and a:IsA("Attachment") and b:IsA("Attachment")) then return nil end
	return a.CFrame*b.CFrame:Inverse()
end
local function clamp01(x) return if x<0 then 0 elseif x>1 then 1 else x end
local function smooth(x) x=clamp01(x) return x*x*(3-2*x) end

function Dress.skinChain(folder,body,chain)
	local root=body:FindFirstChild(chain.root);local low=body:FindFirstChild(chain.low)
	-- (26/12, the torso's chain) no third part: the waist bends the hips and the chest alone
	local up=chain.up and body:FindFirstChild(chain.up)
	if not (root and low and root:IsA("BasePart") and low:IsA("BasePart")) then return 0 end
	if chain.up and not (up and up:IsA("BasePart")) then return 0 end
	local lowRest=rest(root,low,chain.midAtt)
	local upRest=if up then rest(root,up,chain.upAtt) else CFrame.identity
	if not (lowRest and upRest) then return 0 end
	local yMid=root[chain.midAtt].Position.Y        -- the elbow (knee) on the upper limb
	local yTop=if up then root[chain.upAtt].Position.Y else math.huge         -- the shoulder (hip)
	local yMidLow=low[chain.midAtt].Position.Y      -- the elbow on the forearm
	local band=math.max(Dress.SKIN_BAND*root.Size.Y,.08)
	local bandLow=math.max(Dress.SKIN_BAND*low.Size.Y,.08)
	local bandUp=math.max(Dress.SKIN_UP_BAND*root.Size.Y,.15)
	-- the pieces, by look (one mesh per material: the colours go into the vertices)
	local groups,order={},{}
	for _,p in folder:GetChildren() do
		local g=p:IsA("MeshPart") and not p:GetAttribute("Skinned") and Dress.geo[p]
		local limb=g and Dress.limbOf(p)
		if g and (limb==root or limb==low) then
			local geom=geometryOf(g.spec)
			local w=p:FindFirstChild("NinjaOutfitWeld")
			if geom and w and (not g.pos or #g.pos==#geom.pos) then
				local k=string.format("%s|%.2f|%.2f",p.Material.Name,p.Transparency,p.Reflectance)
				if not groups[k] then groups[k]={};table.insert(order,k) end
				table.insert(groups[k],{p=p,g=g,geom=geom,limb=limb,c0=w.C0})
			end
		end
	end
	-- (25/12, François : « les bras de mon avatar, on dirait qu'ils sont coupés » ; seen on his avatar
	-- in ND-A71, tunic: the skinned sleeve stayed on the shoulder in its rest pose while the arm went
	-- up into the guard, the arm came out of it bare, the sleeve read as a puff on the shoulder; the
	-- same pieces welded rigid on the upper arm followed it and covered the shoulder) an arm whose
	-- cloth stops above the elbow (a short sleeve) has nothing to bend: it keeps its rigid pieces.
	-- Only a sleeve that goes past the elbow is skinned.
	if chain.name:find("Arm") then
		local crosses=false
		for _,k in order do
			for _,it in groups[k] do
				if it.limb==root then
					for i=1,#it.geom.pos do
						local q=if it.g.pos then it.g.pos[i] else it.geom.pos[i]*it.g.scale
						if (it.c0*q).Y<yMid then crosses=true;break end
					end
				end
				if crosses then break end
			end
			if crosses then break end
		end
		if not crosses then return 0 end
	end
	local AssetService=game:GetService("AssetService")
	local made=0
	for gi,k in order do
		local list=groups[k]
		local em=MeshKit.editable(function() return AssetService:CreateEditableMesh({}) end)
		if not em then break end
		local ok,err=pcall(function()
			-- (seen in a duel, ND-A33: the sleeve hung beside the arm, offset by its bounds'
			-- centre) the mesh is re-centred on its bounds by the engine, its bones are not: the
			-- vertices and the bones are both written round the bounds' centre
			local lo,hi=Vector3.new(math.huge,math.huge,math.huge),Vector3.new(-math.huge,-math.huge,-math.huge)
			for _,it in list do
				local toMesh=(if it.limb==low then lowRest else CFrame.identity)*it.c0
				for i=1,#it.geom.pos do
					local q=if it.g.pos then it.g.pos[i] else it.geom.pos[i]*it.g.scale
					local m=toMesh*q
					lo=lo:Min(m);hi=hi:Max(m)
				end
			end
			local centre=(lo+hi)/2
			local shift=CFrame.new(-centre)
			local bRoot=em:AddBone({Name=chain.root,CFrame=shift,Virtual=false})
			local bLow=em:AddBone({Name=chain.low,CFrame=shift*lowRest,Virtual=false})
			local bUp=if up then em:AddBone({Name=chain.up,CFrame=shift*upRest,Virtual=false}) else nil
			for _,it in list do
				local geom,g=it.geom,it.g
				local onLow=it.limb==low
				local toMesh=(if onLow then lowRest else CFrame.identity)*it.c0
				local tint=it.p.Color
				local n=#geom.pos
				local ids,cols,mpos=table.create(n),table.create(n),table.create(n)
				for i=1,n do
					local q=if g.pos then g.pos[i] else geom.pos[i]*g.scale
					local inLimb=it.c0*q               -- the vertex in its own limb's space
					local m=toMesh*q-centre
					mpos[i]=m
					local v=em:AddVertex(m)
					ids[i]=v
					local wRoot,wLow,wUp
					if onLow then
						-- below the elbow: the forearm's, blending to half-half at the joint; what
						-- of the forearm's cloth rises above the joint goes with the upper arm
						local d=if chain.above then inLimb.Y-yMidLow else yMidLow-inLimb.Y
						wRoot=if d>=0 then .5*(1-smooth(d/bandLow)) else .5+.5*smooth(-d/bandLow)
						wLow=1-wRoot;wUp=0
					else
						local d=if chain.above then yMid-inLimb.Y else inLimb.Y-yMid          -- above the elbow
						wLow=if d>=0 then .5*(1-smooth(d/band)) else .5+.5*smooth(-d/band)
						if up then
							local u=yTop-inLimb.Y           -- below the shoulder
							wUp=Dress.SKIN_UP*(1-smooth(u/bandUp))
							if wLow+wUp>.95 then wUp=math.max(0,.95-wLow) end
						else wUp=0 end
						wRoot=1-wLow-wUp
					end
					if bUp then
						em:SetVertexBones(v,{bRoot,bLow,bUp})
						em:SetVertexBoneWeights(v,{wRoot,wLow,wUp})
					else
						em:SetVertexBones(v,{bRoot,bLow})
						em:SetVertexBoneWeights(v,{wRoot,wLow})
					end
					local c=geom.col[i]
					cols[i]=em:AddColor(Color3.new(c.R*tint.R,c.G*tint.G,c.B*tint.B),1)
				end
				local spec=g.spec
				local tri=geom.tri
				local acc
				if not spec.flat then
					acc=table.create(n,Vector3.zero)
					for t=1,#tri,3 do
						local a,b,c=tri[t],tri[t+1],tri[t+2]
						if spec.flip then b,c=c,b end
						local nrm=(mpos[b]-mpos[a]):Cross(mpos[c]-mpos[a])
						acc[a]+=nrm;acc[b]+=nrm;acc[c]+=nrm
					end
				end
				local nid={}
				for t=1,#tri,3 do
					local a,b,c=tri[t],tri[t+1],tri[t+2]
					if spec.flip then b,c=c,b end
					local f=em:AddTriangle(ids[a],ids[b],ids[c])
					em:SetFaceColors(f,{cols[a],cols[b],cols[c]})
					if spec.flat then
						local nrm=(mpos[b]-mpos[a]):Cross(mpos[c]-mpos[a])
						local id=em:AddNormal(if nrm.Magnitude>1e-9 then nrm.Unit else Vector3.yAxis)
						em:SetFaceNormals(f,{id,id,id})
					else
						local l={}
						for j,i in {a,b,c} do
							if not nid[i] then
								local nrm=acc[i]
								nid[i]=em:AddNormal(if nrm.Magnitude>1e-9 then nrm.Unit else Vector3.yAxis)
							end
							l[j]=nid[i]
						end
						em:SetFaceNormals(f,l)
					end
				end
			end
			-- the bounds' centre: where the MeshPart stands on the upper limb
			-- (seen in a duel, ND-A30) baked into static content (CreateDataModelContentAsync) the
			-- mesh kept its bones but they were no longer driven: the sleeve hung in its rest pose
			-- while the arm punched. The skinned piece keeps its live EditableMesh (freed with
			-- the piece).
			local part=AssetService:CreateMeshPartAsync(Content.fromObject(em),{RenderFidelity=list[1].p.RenderFidelity})
			local live=em;em=nil
			part.Destroying:Connect(function() pcall(function() live:Destroy() end) end)
			if folder.Parent~=body or root.Parent~=body then part:Destroy();return end
			local first=list[1].p
			part.Name=chain.name.."_Skin_"..gi
			part.Material=first.Material;part.Transparency=first.Transparency;part.Reflectance=first.Reflectance
			part.DoubleSided=first.DoubleSided -- (a cloth of one sheet, Client/Cloth)
			part.Color=Color3.new(1,1,1);part.CastShadow=first.CastShadow
			part.Anchored=false;part.Massless=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false
			part.LocalTransparencyModifier=first.LocalTransparencyModifier
			part:SetAttribute("Skinned",true)
			part.CFrame=root.CFrame*CFrame.new(centre)
			local w=Instance.new("Weld");w.Name="NinjaOutfitWeld"
			w.Part0=root;w.Part1=part;w.C0=CFrame.new(centre);w.C1=CFrame.identity
			w.Parent=part
			-- (seen in a duel, ND-A32: a skinned sleeve inside the outfit's Folder stayed in its rest
			-- pose, the same one straight in the body's model bent with the arm) the engine drives
			-- its bones only from the model it is a child of: it goes in the body itself, and goes
			-- with the outfit's folder
			part.Parent=body
			local function gone() if part.Parent then part:Destroy() end end
			folder.Destroying:Connect(gone)
			folder.AncestryChanged:Connect(function(_,parent) if parent==nil then gone() end end)
			for _,it in list do it.p:Destroy() end
			made+=1
		end)
		if em then pcall(function() em:Destroy() end) end
		if not ok then Dress.skinError=tostring(err) end
	end
	return made
end

function Dress.skin(folder,body)
	if not Dress.skinEnabled or not folder.Parent then return 0 end
	local n=0
	-- (DESIGN 31/12) only a master's clothes still bend in one piece (Dress.LAP, above)
	if not folder:GetAttribute("Master") then folder:SetAttribute("Skinned",0) return 0 end
	for _,chain in Dress.CHAINS do
		-- (25/12) an arm, a leg a frame
		if not folder.Parent then break end
		local ok,m=pcall(Dress.skinChain,folder,body,chain)
		if ok then n+=m else Dress.skinError=tostring(m) end
		if ok and m>0 then task.wait() end
	end
	folder:SetAttribute("Skinned",n)
	return n
end

-- Watches the world: every outfit holder the server makes is dressed.
function Dress.start()
	if not okMeshes then return end
	-- (DESIGN 26/12, behind the pages' switch) the clothes sewn for the pages are on him in the street too:
	-- the menu's copy of him wears what he wears
	pcall(function() if require(script.Parent.PageKit).enabled() then require(script.Parent.Cloth).wear() end end)
	local function seen(d)
		if d.Name=="NinjaOutfit" and d:IsA("Model") and d:GetAttribute("NinjaOutfit") and not Dress.dressed[d] then
			Dress.dressed[d]=true
			-- (said when it is done, for the pages that take his picture: Client/Dressed)
			task.spawn(function() pcall(Dress.wear,d);Dressed.done(d) end)
		end
	end
	workspace.DescendantAdded:Connect(seen)
	for _,d in workspace:GetDescendants() do seen(d) end
end

return Dress
