-- The bodies of the outfit check (OUTILLEUR, passe commune 2, 26/11; DEC-054:
-- « un contrôle des tenues sur plusieurs avatars Roblox : il dit quelle pièce
-- traverse ou flotte, sur quel corps »).
--
-- A server module, injected in a Play of the game's place (DEC-052):
--   python3 tools/robots/inject.py --server outfitbodies   (eval_server_runtime)
-- It builds typical Roblox avatars the way the game builds the player's
-- (Server/AvatarBody: his description at the standard scales, the armour torso
-- and arms swapped, clothes off but the hair, grown to the prodigies' height),
-- then puts each one in a duel's body with AvatarBody.rig itself (the game's
-- skeleton, the kit's pieces, the headband, Server/Outfit's cloth): the very
-- path of a duel. The client of the Play dresses them with the modelled pieces
-- (Client/OutfitDress) as it dresses a fighter; tools/outfitcheck/outfit_check
-- measures them there. They stand in a row far from the map (Bodies.ORIGIN),
-- their roots anchored; nothing is saved (a Play).
--
--   _G.NDOutfitBodies.build()          the avatars (yields in a thread: read .state())
--   _G.NDOutfitBodies.dress(looks)     the row dressed in `looks` ({set=…} or slots)
--   _G.NDOutfitBodies.state()
--   _G.NDOutfitBodies.board(options) / .boardState()   the layered-outfit board (below)
local Players=game:GetService("Players")
local AssetService=game:GetService("AssetService")
local HttpService=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local Server=game:GetService("ServerScriptService"):WaitForChild("NinjaDuelServer")
local AvatarBody=require(Server.AvatarBody)
local Outfit=require(Server.Outfit)
local Fighters=require(RS.NinjaDuel.Fighters)

local Bodies={}
Bodies.ORIGIN=Vector3.new(0,1200,9000)
Bodies.SPACING=6
-- (the bodies of tools/tenues/cabine.luau, 20/11, and why each one)
Bodies.AVATARS={
	{key="francois",label="FRANÇOIS",user=10699076432,why="l'avatar du propriétaire"},
	{key="bloc",label="BLOC R15",why="le corps par défaut",skin={204,142,105}},
	{key="femme",label="FEMME",bundle=239,hair="62234425",why="un corps mince"},
	{key="garcon",label="GARÇON ROBLOX",bundle=109,why="un corps petit, au torse étroit"},
	{key="vanessa",label="RTHRO VANESSA",bundle=551,hat="1772336109",why="un corps grand et mince (Rthro)"},
	{key="bigbill",label="RTHRO BIG BILL",bundle=363,hat="15656347831",why="un corps large et massif (Rthro)"},
	{key="korblox",label="KORBLOX",bundle=192,why="un corps à armure (torse et bras remplacés)"},
}
Bodies.KIT="Leaf" -- a kit with no piece of its own (Appearance.KitItems): only the outfit is worn
local templates={}
local status="vide"
local made={}

-- (26/11) A bundle lists several outfits: the body's, then its face's and its
-- head's. The cabine took the last one (tools/tenues): a description with a
-- head and no body (the Woman, Vanessa and Big Bill bundles came out in the
-- default block body, Torso 0). The body's outfit is the first that is not a
-- face or a head; the bundle's own body parts then go on by their names.
local PARTS={{"Left Arm","LeftArm"},{"Right Arm","RightArm"},{"Left Leg","LeftLeg"},{"Right Leg","RightLeg"},{"Torso","Torso"}}
local function description(spec)
	local desc
	if spec.user then
		desc=Players:GetHumanoidDescriptionFromUserId(spec.user)
	elseif spec.bundle then
		local d=AssetService:GetBundleDetailsAsync(spec.bundle)
		for _,it in d.Items do
			if it.Type=="UserOutfit" and not desc and not string.find(it.Name,"Face",1,true) and not string.find(it.Name,"Head",1,true) then
				desc=Players:GetHumanoidDescriptionFromOutfitId(it.Id)
			end
		end
		desc=desc or Instance.new("HumanoidDescription")
		for _,it in d.Items do
			if it.Type=="Asset" then
				for _,pair in PARTS do
					if string.sub(it.Name,-#pair[1])==pair[1] then (desc::any)[pair[2]]=it.Id end
				end
			end
		end
	end
	return desc or Instance.new("HumanoidDescription")
end

-- One avatar in its duel-body template (yields: web calls).
local function make(spec)
	local ok,err=pcall(function()
		local desc=description(spec)
		for key,value in AvatarBody.SCALES do pcall(function() (desc::any)[key]=value end) end
		local function add(key,id)
			local now=desc[key]
			desc[key]=if type(now)=="string" and now~="" then now..","..id else id
		end
		if spec.hair then add("HairAccessory",spec.hair) end
		if spec.hat then add("HatAccessory",spec.hat) end
		local swapped=false
		pcall(function() swapped=AvatarBody.plainTorso(desc)==true end)
		Outfit.strip(desc)
		if spec.skin then
			local c=Color3.fromRGB(spec.skin[1],spec.skin[2],spec.skin[3])
			for _,key in {"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"} do (desc::any)[key]=c end
		end
		local model=Players:CreateHumanoidModelFromDescription(desc,Enum.HumanoidRigType.R15)
		pcall(AvatarBody.motorize,model)
		local growth=AvatarBody.grow(model)
		local parts={}
		for _,name in {"UpperTorso","RightUpperArm","RightLowerArm","RightHand","RightUpperLeg","Head"} do
			local p=model:FindFirstChild(name)
			if p and p:IsA("BasePart") then parts[name]={math.floor(p.Size.X*100)/100,math.floor(p.Size.Y*100)/100,math.floor(p.Size.Z*100)/100} end
		end
		templates[spec.key]={state="ready",template=model,growth=growth,swapped=swapped,parts=parts,
			torso=desc.Torso,rightArm=desc.RightArm,head=desc.Head}
	end)
	if not ok then templates[spec.key]={state="failed",reason=tostring(err)} end
end
local function spec(key)
	for _,s in Bodies.AVATARS do if s.key==key then return s end end
	return nil
end

function Bodies.build()
	status="construction"
	task.spawn(function()
		for _,s in Bodies.AVATARS do make(s) end
		status="prêt"
	end)
	return "construction lancée"
end

local function folder()
	local f=workspace:FindFirstChild("NDOutfitBodies")
	if not f then f=Instance.new("Folder");f.Name="NDOutfitBodies";f.Parent=workspace end
	return f
end
function Bodies.centre()
	return Bodies.ORIGIN+Vector3.new((#Bodies.AVATARS-1)*Bodies.SPACING/2,0,0)
end

-- The row, each body in its duel body wearing `looks` (the client dresses them).
function Bodies.dress(looks,kit)
	kit=kit or Bodies.KIT
	local f=folder()
	f:ClearAllChildren()
	made={}
	local floor=Instance.new("Part");floor.Name="Floor";floor.Anchored=true
	floor.Size=Vector3.new(#Bodies.AVATARS*Bodies.SPACING+24,1,40)
	floor.CFrame=CFrame.new(Bodies.centre()-Vector3.new(0,.5,0))
	floor.Color=Color3.fromRGB(196,190,178);floor.Material=Enum.Material.SmoothPlastic
	floor.Parent=f
	for i,spec in Bodies.AVATARS do
		local entry=templates[spec.key]
		if entry and entry.state=="ready" then
			local fake={UserId=0,Name=spec.key}
			AvatarBody.cache[fake]=entry
			-- a body faces -Z: toward the front camera; the root 3 studs over the floor (HipHeight 2)
			local at=Bodies.ORIGIN+Vector3.new((i-1)*Bodies.SPACING,3,0)
			local ok,model=pcall(AvatarBody.rig,fake,f,kit,Fighters[kit],CFrame.new(at),"NDBody_"..spec.key,looks)
			AvatarBody.cache[fake]=nil
			if ok and model then
				model:SetAttribute("NDBodyKey",spec.key)
				model:SetAttribute("NDBodyLabel",spec.label)
				local root=model:FindFirstChild("HumanoidRootPart")
				if root then root.Anchored=true end
				local hum=model:FindFirstChildOfClass("Humanoid")
				if hum then hum.PlatformStand=true end
				made[spec.key]=true
			else
				made[spec.key]=tostring(model)
			end
		end
	end
	return HttpService:JSONEncode(made)
end
-- ------------------------------------------------------------------ the board
-- (20/12, DEC-061, the DEV: « 6 corps : bloc classique, Rthro, féminin, mince,
-- Korblox, et l'avatar de François ; chacun de face, de profil et en plein
-- coup de pied, de près, en plein soleil ; une image par tenue ») The board of
-- a layered outfit (tools/tenues/README.md). The six bodies in their duel
-- bodies, each wearing Roblox's layered garments the game's way
-- (Server/Garment.build, then Humanoid:AddAccessory, as Garment.wear does).
-- They stand apart along a line at 45° (Bodies.APART): a close-up from the
-- front, the side or three-quarters sees no other body. A body whose garments
-- did not all go on is taken away, never filmed bare.
--   _G.NDOutfitBodies.board({garments={{name,type,asset},…}} or {item=<LayeredWear id>}, looks?, keys?)
--   (21/12, DEC-063) a combination: board({name="tunique+gilet+cape", items={<id>,<id>,…}, garments=…})
--   every garment of every item at once, each at its layer (`order`), to see what
--   goes through or stands off when pieces are worn together
--   _G.NDOutfitBodies.boardState()     (JSON: status, bodies worn, why a body is missing)
Bodies.BOARD={"bloc","bigbill","femme","garcon","korblox","francois"}
Bodies.APART=30
-- (20/12) the catalog garments the DEV tried on the duel body: the board is
-- tuned on them before the ANIMATEUR's first piece
Bodies.CATALOG={
	{name="CatalogueVeste",type="Jacket",asset="rbxassetid://7192549218"},
	{name="CataloguePantalon",type="Pants",asset="rbxassetid://9120251003"},
}
-- (20/12, the first try in Studio) Empty looks put the Shop's base outfit on
-- (Shop.BASE: the navy tunic, its belt and sash over the jacket): the board's
-- bodies wear "My own pieces" (SetNone), nothing of the old outfits.
Bodies.BARE={set="SetNone"}
local boardStatus,boardOut="vide",{}

local function boardRun(options)
	local Garment=require(Server.Garment)
	local LayeredWear=require(RS.NinjaDuel.LayeredWear)
	local garments={}
	for _,id in options.items or {options.item} do
		for _,g in LayeredWear.garments(id) or {} do table.insert(garments,g) end
	end
	for _,g in options.garments or {} do table.insert(garments,g) end
	if #garments==0 then garments=Bodies.CATALOG end
	local keys=options.keys or Bodies.BOARD
	boardOut={tenue=options.name or (options.items and table.concat(options.items," + ")) or options.item or "catalogue",
		keys=keys,garments={},bodies={},missing={}}
	-- the garments, built once (InsertService:LoadAsset yields)
	local built={}
	for _,g in garments do
		local accessory,why=Garment.build(g)
		table.insert(boardOut.garments,{name=g.name,type=g.type,asset=g.asset,order=LayeredWear.order(g),ok=accessory~=nil,why=why})
		if accessory then table.insert(built,accessory) end
	end
	if #built<#garments then boardStatus="échec : vêtement non chargé";return end
	-- the bodies (the templates the row already made are kept)
	for _,key in keys do
		local s=spec(key)
		if s and not (templates[key] and templates[key].state=="ready") then make(s) end
	end
	local f=folder()
	f:ClearAllChildren()
	made={}
	local n=#keys
	local floor=Instance.new("Part");floor.Name="Floor";floor.Anchored=true
	floor.Size=Vector3.new(n*Bodies.APART+60,1,n*Bodies.APART+60)
	floor.CFrame=CFrame.new(Bodies.ORIGIN+Vector3.new((n-1)*Bodies.APART/2,-.5,-(n-1)*Bodies.APART/2))
	floor.Color=Color3.fromRGB(196,190,178);floor.Material=Enum.Material.SmoothPlastic
	floor.Parent=f
	local kit=options.kit or Bodies.KIT
	for i,key in keys do
		local s=spec(key)
		local entry=templates[key]
		if not s or not entry or entry.state~="ready" then
			boardOut.missing[key]=if entry then entry.reason or entry.state else "corps inconnu"
			continue
		end
		local fake={UserId=0,Name=key}
		AvatarBody.cache[fake]=entry
		-- faces -Z, like the row; the root 3 studs over the floor (HipHeight 2)
		local at=Bodies.ORIGIN+Vector3.new((i-1)*Bodies.APART,3,-(i-1)*Bodies.APART)
		local ok,model=pcall(AvatarBody.rig,fake,f,kit,Fighters[kit],CFrame.new(at),"NDBody_"..key,options.looks or Bodies.BARE)
		AvatarBody.cache[fake]=nil
		if not ok or not model then boardOut.missing[key]="rig : "..tostring(model);continue end
		local root=model:FindFirstChild("HumanoidRootPart")
		if root then root.Anchored=true end
		local hum=model:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand=true end
		local worn,targets=0,0
		for _,template in built do
			local accessory=template:Clone()
			accessory:SetAttribute("NinjaOutfit","layered:board")
			accessory:SetAttribute("NinjaItem",boardOut.tenue)
			if hum and pcall(function() hum:AddAccessory(accessory) end) and accessory.Parent==model then worn+=1 else accessory:Destroy() end
		end
		for _,d in model:GetDescendants() do if d:IsA("WrapTarget") then targets+=1 end end
		if worn<#built then
			-- never a bare body on the board
			model:Destroy()
			boardOut.missing[key]=string.format("%d vêtement(s) sur %d posé(s) : corps retiré",worn,#built)
			continue
		end
		model:SetAttribute("NDBodyKey",key)
		model:SetAttribute("NDBodyLabel",s.label)
		model:SetAttribute("NDBoardIndex",i)
		made[key]=true
		boardOut.bodies[key]={worn=worn,wrapTargets=targets,growth=entry.growth,label=s.label}
	end
	boardStatus="prêt"
end
function Bodies.board(options)
	options=options or {}
	boardStatus="construction"
	task.spawn(function()
		local ok,err=pcall(boardRun,options)
		if not ok then boardStatus="échec : "..tostring(err) end
	end)
	return "planche lancée"
end
function Bodies.boardState()
	local out=table.clone(boardOut)
	out.status=boardStatus
	return HttpService:JSONEncode(out)
end

function Bodies.state()
	local out={status=status,bodies={}}
	for _,spec in Bodies.AVATARS do
		local e=templates[spec.key]
		out.bodies[spec.key]=if e then {state=e.state,reason=e.reason,swapped=e.swapped,growth=e.growth,parts=e.parts,torso=e.torso,rightArm=e.rightArm} else nil
	end
	out.made=made
	return HttpService:JSONEncode(out)
end
function Bodies.clear()
	local f=workspace:FindFirstChild("NDOutfitBodies")
	if f then f:Destroy() end
	return "ok"
end
return Bodies
