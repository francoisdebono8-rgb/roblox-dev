-- The player's own Roblox avatar as his fighter's body (DEC-036, user 12/11
-- 16:49: « c'est avec mon perso Roblox personnel qu'il faut tester, c'est ça
-- le vrai délire »). His clothes, layered clothing, hair, accessories, face
-- and skin; the KIT stays the prodigy's (stats, moves, jutsu, animations,
-- effects), and the pieces of that kit which serve a technique are put on
-- him (Shared/Appearance.KitItems: Gaara's gourd, Kakashi's tanto...).
--
-- One skeleton for everyone: the avatar is built at the standard scales
-- (height, width, depth, head 1; body type and proportions 0), then its joints
-- are set on the game's own skeleton (World.RIG): every joint pivot sits where
-- the rig's does, each part keeps its own offset from its pivot. So the
-- Blender clips, the feet planted on the floor and the reach are the same for
-- every avatar, and nobody fights in a giant's or a dwarf's body.
--
-- The avatar is built once per player, in the background
-- (AvatarBody.prepare), and cloned for each duel (AvatarBody.rig). Until it
-- is ready, or if Roblox does not give it, the fighter keeps the prodigy's
-- own body (World.rig). Off by default: Matches uses it only for a session
-- with avatarBody set (DevHooks « avatar », for the Studio trial).
local Players=game:GetService("Players")
local Appearance=require(game:GetService("ReplicatedStorage").NinjaDuel.Appearance)
local Face=require(game:GetService("ReplicatedStorage").NinjaDuel.Face)
local AvatarBody={cache=setmetatable({},{__mode="k"})}
AvatarBody.SCALES={HeightScale=1,WidthScale=1,DepthScale=1,HeadScale=1,BodyTypeScale=0,ProportionScale=0}

local World -- (required late: World requires nothing of this module)
local function world()
	World=World or require(script.Parent.World)
	return World
end

-- (20/11, the OUTILLEUR's fitting room) An armour body (Korblox) has an
-- UpperTorso of 3.25 x 6.30 x 3.02 studs: every piece sized on it became a
-- box. A torso past these sizes (standard R15 2 x 1.6 x 1; Rthro about
-- 2.3 x 2.1 x 1.2) is swapped for the standard torso; his legs, arms, head,
-- face and hair stay his.
AvatarBody.TORSO_MAX=Vector3.new(3,3,2)
-- (21/11, the OUTILLEUR's fitting room) Korblox's armour arms too: an
-- UpperArm of 1.53 x 3.28 x 1.58 (standard about 1 x 1.2 x 1, Rthro about
-- 1.1 x 1.5 x 1.1) put every arm piece in two blocks over the shoulders.
AvatarBody.ARM_MAX=Vector3.new(2,2.4,2)
local function past(part,m)
	return part~=nil and part:IsA("BasePart") and (part.Size.X>m.X or part.Size.Y>m.Y or part.Size.Z>m.Z)
end
function AvatarBody.oversized(model)
	return past(model and model:FindFirstChild("UpperTorso"),AvatarBody.TORSO_MAX)
end
function AvatarBody.oversizedArms(model)
	return past(model and model:FindFirstChild("RightUpperArm"),AvatarBody.ARM_MAX) or past(model and model:FindFirstChild("LeftUpperArm"),AvatarBody.ARM_MAX)
end
-- `desc` with the standard torso and arms where his own are oversized
-- (builds a test body once; yields). Returns whether anything was swapped.
function AvatarBody.plainTorso(desc,build)
	build=build or function(d) return Players:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) end
	local ok,model=pcall(build,desc)
	if not ok or not model then return false end
	local big=AvatarBody.oversized(model)
	local arms=AvatarBody.oversizedArms(model)
	pcall(function() model:Destroy() end)
	if big then pcall(function() desc.Torso=0 end) end
	if arms then pcall(function() desc.LeftArm=0;desc.RightArm=0 end) end
	return big or arms
end

-- (26/12, ANIMATEUR, François : « ça ne va pas le rendu, que ce soit le corps ou les vêtements »,
-- then « vas-y » to one body for everyone) One body for every fighter: Roblox's standard block
-- body (its torso, arms and legs at 0 in the description), the one the outfits are measured on
-- (Shared/OutfitMeshes.Ref). His skin colours, head, face, hair and accessories stay his. Seen
-- in a duel (ND-A93) on François's own bundle body: the cloth puffed out, gaped at the back, and
-- his forearm was drawn in his upper arm's colour (skinned limbs). The skeleton is World.RIG's
-- either way (AvatarBody.motorize): reach and clips do not change.
AvatarBody.STANDARD_BODY=true
function AvatarBody.standardBody(desc)
	for _,key in {"Torso","LeftArm","RightArm","LeftLeg","RightLeg"} do
		pcall(function() (desc::any)[key]=0 end)
	end
	return desc
end

-- The avatar's description at the standard scales (yields).
function AvatarBody.description(userId)
	local ok,desc=pcall(function() return Players:GetHumanoidDescriptionFromUserId(userId) end)
	if not ok or not desc then return nil,tostring(desc) end
	for key,value in AvatarBody.SCALES do pcall(function() (desc::any)[key]=value end) end
	if AvatarBody.STANDARD_BODY then AvatarBody.standardBody(desc) else AvatarBody.plainTorso(desc) end
	return desc
end

-- (27/11, the CM's series « If YOUR Roblox avatar fought… », INBOX-CM-SCENES2:
-- the viewer must see an avatar like his own, not the owner's) Another look
-- than his own, for the written scenes (Server/DevSceneFilm): "default", a
-- Roblox avatar as a new account has it (the standard head and body, the
-- classic face, one skin; no hair: Roblox gives none); or a userId, that
-- account's avatar. Either way his ninja outfit goes on in the duel
-- (Server/Outfit): never bare. Built once each, kept apart from his own.
AvatarBody.DEFAULT_SKIN=Color3.fromRGB(234,184,146)
-- (18/12, the CM's D1 / pilot P6: « la tête sort lisse, sans visage ni
-- cheveux, dans les 8 prises ») A new HumanoidDescription has no face (Face
-- 0): the default look asks for Roblox's classic face, its catalog item
-- (Smile), and the head gets the face texture every client ships with when
-- the item did not come (AvatarBody.ensureFace).
AvatarBody.DEFAULT_FACE=144075659
AvatarBody.DEFAULT_FACE_TEXTURE="rbxasset://textures/face.png"
function AvatarBody.lookKey(look)
	if look=="default" then return "default" end
	if type(look)=="number" and look>0 and look%1==0 then return tostring(look) end
	return nil
end
function AvatarBody.descriptionOf(player,look)
	if look==nil then return AvatarBody.description(player.UserId) end
	if look=="default" then
		local ok,desc=pcall(function() return Instance.new("HumanoidDescription") end)
		if not ok or not desc then return nil,tostring(desc) end
		for key,value in AvatarBody.SCALES do pcall(function() (desc::any)[key]=value end) end
		for _,key in {"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"} do
			pcall(function() (desc::any)[key]=AvatarBody.DEFAULT_SKIN end)
		end
		pcall(function() (desc::any).Face=AvatarBody.DEFAULT_FACE end)
		return desc
	end
	return AvatarBody.description(look)
end
-- (P6) A head with no face gets the classic one: a Decal "face" on its
-- front, as Roblox puts it. A face already there is left alone, and so is a
-- dynamic head (its face is its mesh, FaceControls) unless `always`: (18/12,
-- Studio) the default look comes out as a dynamic head with FaceControls and
-- no face on its mesh at all. (24/12, Studio: a rival with two mouths, one over the
-- other) Its mesh has a picture now, and that picture is its face: left alone too.
-- Returns whether it drew one.
function AvatarBody.ensureFace(model,always)
	local head=model and model:FindFirstChild("Head")
	if not head or Face.pictured(head) then return false end
	for _,child in head:GetChildren() do
		if child:IsA("Decal") and string.lower(child.Name)=="face" then return false end
	end
	if not always and head:FindFirstChildWhichIsA("FaceControls",true) then return false end
	local decal=Instance.new("Decal")
	decal.Name="face";decal.Face=Enum.NormalId.Front;decal.Texture=AvatarBody.DEFAULT_FACE_TEXTURE
	decal.Parent=head
	return true
end
-- (01/01, DESIGN, seen in Studio) The default look's head came out of Roblox with another picture, made for the whole
-- mesh: laid flat on the front it was black squares for eyes, kept on the mesh a white head. The default look takes the
-- classic face, whatever picture its mesh comes with. Returns whether it drew one.
function AvatarBody.classicFace(model)
	local head=model and model:FindFirstChild("Head")
	if head and Face.pictured(head) then head.TextureID="" end
	return AvatarBody.ensureFace(model,true)
end
AvatarBody.looks=setmetatable({},{__mode="k"})
AvatarBody.wearing=setmetatable({},{__mode="k"})

-- The body built from a description, in the background, into `entry`.
local function build(player,entry,look)
	task.spawn(function()
		local desc,why=AvatarBody.descriptionOf(player,look)
		local ok,model=false,why
		-- (DEC-040) body, face and hair: the clothes come off, the ninja
		-- outfit he chose goes on in each duel (Server/Outfit)
		if desc then pcall(function() require(script.Parent.Outfit).strip(desc) end) end
		if desc then
			ok,model=pcall(function() return Players:CreateHumanoidModelFromDescription(desc,Enum.HumanoidRigType.R15) end)
		end
		-- (14/11) Roblox's joints as AnimationConstraints: the Motor6Ds they are
		-- (25/12, ANIMATEUR) the skinned arms and legs (Server/BodySkin), before the joints are motorized
		if ok and model then pcall(function() require(script.Parent.BodySkin).apply(model) end) end
		if ok and model then pcall(AvatarBody.motorize,model) end
		-- (P6) the default look never comes out faceless
		if ok and model and look=="default" then pcall(AvatarBody.classicFace,model) end
		-- (19/11) the prodigies' height, as in the village (Hub.enter)
		if ok and model then entry.growth=AvatarBody.grow(model) end
		if ok and model then
			entry.template=model;entry.state="ready"
		else
			entry.state="failed";entry.reason=tostring(model)
			warn("[AvatarBody] "..player.Name..(if look~=nil then " ("..tostring(look)..")" else "")..": "..entry.reason)
		end
	end)
end
-- Builds the player's avatar once, in the background; `look` (optional):
-- another look than his own (AvatarBody.lookKey), built apart.
function AvatarBody.prepare(player,look)
	local key=AvatarBody.lookKey(look)
	if key then
		local all=AvatarBody.looks[player] or {}
		AvatarBody.looks[player]=all
		local entry=all[key]
		if entry and entry.state~="failed" then return entry.state end
		entry={state="loading",look=key}
		all[key]=entry
		build(player,entry,look)
		return entry.state
	end
	local entry=AvatarBody.cache[player]
	if entry and entry.state~="failed" then return entry.state end
	entry={state="loading"}
	AvatarBody.cache[player]=entry
	build(player,entry,nil)
	return entry.state
end
-- His duels in that look from now on (nil: his own again).
function AvatarBody.wear(player,look)
	AvatarBody.wearing[player]=AvatarBody.lookKey(look)
end
-- The body his next duel is built from: the look he wears, else his own.
function AvatarBody.entry(player)
	local key=AvatarBody.wearing[player]
	local other=key and AvatarBody.looks[player] and AvatarBody.looks[player][key]
	if other then return other end
	return AvatarBody.cache[player]
end
-- (19/11, measured in Studio on the owner's avatar) The avatar stood 5.10
-- studs tall in Konoha and 5.96 in a duel, while the prodigies stand 6.51: the
-- inspirations, his own age, were a head taller than him, his size changed
-- between the village and the duel, and in the duel his limbs were pulled
-- apart on the rig's pivots (0.2 stud of air at the elbow, arms off the
-- torso). Every avatar is now scaled whole, its own proportions kept, to the
-- prodigies' height (soles to the top of the head, at rest), in the village
-- and in the duel, before anything is worn on it. The skeleton the duel plays
-- on does not change (World.RIG): only how big the body drawn on it is.
AvatarBody.HEIGHT=6.5
AvatarBody.GROW={.8,1.6}
-- The model's rest pose, from its joints alone (Motor6Ds, or the
-- AnimationConstraints Roblox builds now): soles to the top of the head.
-- nil when the chain from the root to the head and a foot is incomplete.
function AvatarBody.restHeight(model)
	local links={}
	for _,d in model:GetDescendants() do
		if d:IsA("Motor6D") and d.Part0 and d.Part1 then
			links[d.Part1]={d.Part0,d.C0,d.C1}
		elseif d:IsA("AnimationConstraint") then
			local a0,a1=d.Attachment0,d.Attachment1
			if a0 and a1 and a0.Parent and a1.Parent then links[a1.Parent]={a0.Parent,a0.CFrame,a1.CFrame} end
		end
	end
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local rest={}
	local function frame(part,depth)
		if part==root then return CFrame.new() end
		if rest[part] then return rest[part] end
		local link=links[part]
		if not link or depth>24 then return nil end
		local above=frame(link[1],depth+1)
		if not above then return nil end
		rest[part]=above*link[2]*link[3]:Inverse()
		return rest[part]
	end
	local head=model:FindFirstChild("Head")
	local top=head and frame(head,0)
	if not top then return nil end
	local low
	for _,name in {"LeftFoot","RightFoot"} do
		local foot=model:FindFirstChild(name)
		local at=foot and frame(foot,0)
		if at then
			local bottom=at.Position.Y-foot.Size.Y/2
			low=if low then math.min(low,bottom) else bottom
		end
	end
	if not low then return nil end
	return top.Position.Y+head.Size.Y/2-low
end
-- How much the avatar grows to stand AvatarBody.HEIGHT tall (1 when it cannot
-- be measured).
function AvatarBody.growth(model)
	local height=AvatarBody.restHeight(model)
	if not height or height<=0 then return 1 end
	return math.clamp(AvatarBody.HEIGHT/height,AvatarBody.GROW[1],AvatarBody.GROW[2])
end
-- Scales the avatar (Model:ScaleTo: parts, joints, attachments, accessories);
-- returns the factor applied.
function AvatarBody.grow(model)
	local k=AvatarBody.growth(model)
	if math.abs(k-1)<.01 then return 1 end
	local ok=pcall(function() model:ScaleTo(model:GetScale()*k) end)
	return if ok then k else 1
end

function AvatarBody.ready(player)
	local entry=AvatarBody.entry(player)
	return entry~=nil and entry.state=="ready"
end
-- `look` (optional): that look's body, not his own.
function AvatarBody.state(player,look)
	local key=AvatarBody.lookKey(look)
	local entry=if key then AvatarBody.looks[player] and AvatarBody.looks[player][key] else AvatarBody.cache[player]
	return if entry then entry.state else "none",entry and entry.reason
end
function AvatarBody.forget(player)
	local entry=AvatarBody.cache[player]
	if entry and entry.template then entry.template:Destroy() end
	AvatarBody.cache[player]=nil
	for _,other in AvatarBody.looks[player] or {} do if other.template then pcall(function() other.template:Destroy() end) end end
	AvatarBody.looks[player]=nil;AvatarBody.wearing[player]=nil
end

-- (14/11, Studio: « [AvatarBody] no joint Root ») Roblox now builds an
-- avatar's joints as AnimationConstraints (the avatar joint upgrade), not
-- Motor6Ds: fit refused every avatar and the player fought in his prodigy's
-- body. Each constraint becomes the Motor6D it stands for: Part0 and Part1
-- are its attachments' parts, C0 and C1 their frames; the motor goes under
-- Part1 as Roblox puts its own, and the constraint goes. `make` builds the
-- motor (Instance.new; the suites pass their own). Returns how many.
function AvatarBody.motorize(model,make)
	make=make or function(class) return Instance.new(class) end
	local count=0
	for _,c in model:GetDescendants() do
		if c:IsA("AnimationConstraint") then
			local a0,a1=c.Attachment0,c.Attachment1
			local p0,p1=a0 and a0.Parent,a1 and a1.Parent
			if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
				local m=make("Motor6D")
				m.Name=c.Name;m.Part0=p0;m.Part1=p1;m.C0=a0.CFrame;m.C1=a1.CFrame
				m.Parent=p1
				c:Destroy()
				count+=1
			end
		end
	end
	return count
end

-- Puts an R15 model on the game's skeleton (World.RIG). Each part takes the
-- rig's size and offset from its pivot (19/11; the head keeps its size), and
-- each joint gets the C0 that puts the pivot where the rig's is; the motors move under their Part0, where
-- the motion engine looks for them (Client/VelmoraMotionEngine). Returns the
-- joints by name and the parts' rest frames (root space), or nil and the
-- missing joint. Pure geometry: no Roblox service.
function AvatarBody.fit(model,rig)
	rig=rig or world().RIG
	local motors={}
	for _,d in model:GetDescendants() do
		if d:IsA("Motor6D") then motors[d.Name]=d end
	end
	local rest={HumanoidRootPart=CFrame.new()}
	local chain={HumanoidRootPart=Vector3.zero}
	local joints={}
	for _,j in rig.joints do
		local name,p0,p1,c0=j[1],j[2],j[3],j[4]
		local m=motors[name]
		if not m or not m.Part0 or not m.Part1 then return nil,name end
		local parentRest=rest[p0]
		if not parentRest then return nil,name end
		-- The rig's pivot for this joint, in root space: where its motors put it
		-- (19/11: the table's part centres, which World.rig only starts the
		-- parts at, are not that for the arms and the legs; taken as the
		-- parent's place, they put the avatar's elbows 0.38 and its ankles 0.35
		-- higher than every prodigy's, hence the air at the elbow and the feet
		-- above the floor).
		local from=chain[p0]
		if not from then return nil,name end
		local pivot=from+c0
		chain[p1]=pivot-(j[5] or Vector3.zero)
		-- (19/11, seen in Studio) The avatar's own parts on the rig's pivots
		-- overlapped or left air (its torso taller than the rig's: the head sank
		-- into it and a coat's collar rose over the face; 0.2 stud of air at the
		-- elbow; feet 0.16 to 0.25 above the floor). The body is now the rig's:
		-- each part takes the rig's size and sits where the rig's does on its
		-- pivot, with the avatar's own meshes, colours, face and hair. The head
		-- keeps its own size (the hair is fitted to it: AvatarBody.grow brought
		-- it to the prodigies' height) and sits on the torso as the rig's does.
		local size,c1=rig.parts[p1] and rig.parts[p1][1],j[5]
		if p1=="Head" and size and c1 then
			local below=size.Y/2+c1.Y -- the rig's head bottom under its neck pivot
			m.C1=CFrame.new(c1.X,-(m.Part1.Size.Y/2-below),c1.Z)*m.C1.Rotation
		elseif size and c1 then
			m.Part1.Size=size
			m.C1=CFrame.new(c1)*m.C1.Rotation
		end
		local pivotCF=CFrame.new(pivot)*m.C1.Rotation
		local childRest=pivotCF*m.C1:Inverse()
		m.C0=parentRest:Inverse()*pivotCF
		rest[p1]=childRest
		if m.Parent~=m.Part0 then m.Parent=m.Part0 end
		-- (26/12, ANIMATEUR, the one body, seen in the village, ND-A95: the tunic sank and narrowed on
		-- him) the joint's rig attachments follow its motor: what reads the skeleton from them (the
		-- outfit's skinned pieces, Client/OutfitDress.skinChain) found the avatar's old joints.
		local a0=m.Part0:FindFirstChild(name.."RigAttachment")
		local a1=m.Part1:FindFirstChild(name.."RigAttachment")
		if a0 and a0:IsA("Attachment") then a0.CFrame=m.C0 end
		if a1 and a1:IsA("Attachment") then a1.CFrame=m.C1 end
		joints[name]=m
	end
	return joints,rest
end

-- (26/12, ANIMATEUR, the one body, François : « on fait le chantier avant ») The village body is
-- the duel's: his character there is put on the game's skeleton too (World.RIG, AvatarBody.fit),
-- so an outfit modelled on that body (Shared/OutfitMeshes.Ref) fits him in the street as in a
-- duel, nothing stretched. Seen before (ND-A93): the same tunic sized for one body and stretched
-- onto the other two puffed out, gaped at the back and left its sleeves behind. Returns whether
-- he was fitted; a body it cannot read keeps its own.
AvatarBody.VILLAGE_RIG=true
function AvatarBody.village(character)
	if not AvatarBody.VILLAGE_RIG or not character then return false end
	pcall(AvatarBody.motorize,character)
	local joints=AvatarBody.fit(character,world().RIG)
	if not joints then return false end
	local hum=character:FindFirstChildOfClass("Humanoid")
	local root=character:FindFirstChild("HumanoidRootPart")
	if root then root.Size=Vector3.new(2,2,1) end
	if hum then
		pcall(function() hum.AutomaticScalingEnabled=false end)
		hum.HipHeight=2
	end
	character:SetAttribute("NinjaRigBody",true)
	return true
end

-- (26/12, the one body for the village's people) The skeleton, wider or narrower: the sizes'
-- and the joints' X by `w`, their Z by `d` (heights untouched; a person's height is
-- Model:ScaleTo after). A heavy cook (w 1.25) and a slim girl (w .82) are the same body, and
-- every outfit modelled on it is scaled by a few tenths across, never stretched from another.
function AvatarBody.rigScaled(w,d)
	local R=world().RIG
	if (w or 1)==1 and (d or 1)==1 then return R end
	local function v(x) return Vector3.new(x.X*w,x.Y,x.Z*d) end
	local out={parts={},joints={}}
	for name,p in R.parts do out.parts[name]={if name=="Head" then p[1] else v(p[1]),v(p[2])} end
	for i,j in R.joints do out.joints[i]={j[1],j[2],j[3],v(j[4]),v(j[5])} end
	return out
end

-- The kit's own pieces (Appearance.KitItems) from its prodigy's Blender look,
-- welded on the avatar's body parts. Their offsets are the rig's: close
-- enough on the shared skeleton. Marked KitItem. Returns how many.
function AvatarBody.wearKit(model,kitId,def)
	local LookMeshes=require(script.Parent.LookMeshes)
	local look=LookMeshes.Data[def.Name]
	local made=LookMeshes.templates[def.Name]
	if not look or not made or not Appearance.KitItems[kitId] then return 0 end
	local n=0
	for _,piece in look.pieces do
		local body=model:FindFirstChild(piece.body)
		local template=made[piece.name]
		if body and template and Appearance.isKitItem(kitId,piece.name) then
			local p=template:Clone()
			p.Name=piece.name;p.Size=piece.size;p.Color=piece.color
			p.Material=Enum.Material[piece.material or "SmoothPlastic"] or Enum.Material.SmoothPlastic
			p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true
			p.CFrame=body.CFrame*CFrame.new(piece.offset)
			local weld=Instance.new("WeldConstraint");weld.Part0=body;weld.Part1=p;weld.Parent=p
			p:SetAttribute("KitItem",kitId)
			p.Parent=model
			n+=1
		end
	end
	return n
end

-- A fighter in the player's avatar: what World.rig returns (model, humanoid,
-- root, joints), or nil when the avatar is not ready (the caller then builds
-- the prodigy's body).
-- `looks` (optional, 13/11): the player's looks (Progression.looks): his
-- headband goes on the avatar (Server/Headband).
function AvatarBody.rig(player,parent,kitId,def,cf,name,looks)
	local entry=AvatarBody.entry(player)
	if not entry or entry.state~="ready" then return nil end
	return AvatarBody.body(entry.template,parent,kitId,def,cf,name,looks,player.UserId)
end
-- (24/12, DEC-070) The same from a template that is nobody's avatar: a rival of
-- the village (Server/Rivals). `owner`: the player's UserId, 0 for a rival.
function AvatarBody.body(template,parent,kitId,def,cf,name,looks,owner)
	local W=world()
	W.fighterGroup()
	local model=template:Clone()
	model.Name=name
	for _,d in model:GetDescendants() do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Sound") then d:Destroy() end
	end
	local joints,rest=AvatarBody.fit(model,W.RIG)
	if not joints then model:Destroy();warn("[AvatarBody] no joint "..tostring(rest));return nil end
	local hum=model:FindFirstChildOfClass("Humanoid")
	local root=model:FindFirstChild("HumanoidRootPart")
	if not hum or not root then model:Destroy();return nil end
	-- (19/11) the avatar grew to the prodigies' height (AvatarBody.grow), its
	-- root with it; the duel's root stays the rig's, which HipHeight 2 and the
	-- feet on the floor are measured on.
	root.Size=Vector3.new(2,2,1)
	pcall(function() hum.AutomaticScalingEnabled=false end)
	hum.RigType=Enum.HumanoidRigType.R15;hum.RequiresNeck=true;hum.BreakJointsOnDeath=false
	hum.MaxHealth=def.Health;hum.Health=def.Health;hum.WalkSpeed=def.Speed
	hum.UseJumpPower=true;hum.JumpPower=68;hum.HipHeight=2
	hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	if not hum:FindFirstChildOfClass("Animator") then Instance.new("Animator",hum) end
	-- The body as the rig's: only the root collides, the torso and head are hit.
	local hit={HumanoidRootPart=true,LowerTorso=true,UpperTorso=true,Head=true}
	for _,p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local own=p.Parent==model
			p.Anchored=false
			p.CanCollide=p==root
			p.CanQuery=own and hit[p.Name]==true
			p.Massless=p~=root
			if rest[p.Name] and own then p.CFrame=cf*rest[p.Name] end
		end
	end
	root.CFrame=cf;root.Transparency=1
	AvatarBody.wearKit(model,kitId,def)
	pcall(function() require(script.Parent.Headband).fromLooks(model,looks) end)
	pcall(function() require(script.Parent.Outfit).wear(model,looks) end)
	model:SetAttribute("Avatar",owner)
	-- (01/01/2027) what each screen waits for before he is seen (Client/Arrive)
	model:SetAttribute("NinjaWears",model:FindFirstChild("NinjaOutfit")~=nil)
	model.PrimaryPart=root
	model.Parent=parent
	-- (19/12, INBOX-CM-LOOKUP2) the server's body, even once dressed again later
	pcall(function() world().keepServerOwned(model,root) end)
	for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup="NinjaFighters" end end
	return model,hum,root,joints
end

return AvatarBody
