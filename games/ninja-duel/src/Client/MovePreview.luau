-- (DESIGN 27/11, passe commune 4: « l'arbre où l'on voit ce que fait chaque
-- nœud ») The move a node gives, played by the player's own avatar: a still
-- of its key frame on the seal, the whole move in a loop in the panel. No
-- uploaded picture (the uploads are blocked): a ViewportFrame with a copy of
-- his character, its parts placed joint by joint from the kits' authored
-- clips (Client/AuthoredMotion; the joints' Transform as Client/HubBody).
-- Pure helpers first (the suite checks them headless), then the frames.
local Preview={}

Preview.PARTS={"Channel","Hold","Release","Recover"}
-- a node with no technique of its own shows the kind of thing it changes
Preview.KIND={counter={"Guard.Impact","Guard"},substitution={"Flip","Handspring"},airwall={"AirFlip","AirJump"},
	route={"Chase","Dash.F","DashAttack"},stat={"Light3","Heavy"},property={"Heavy","Light3"},awakening={"Awaken"},
	jutsu={"Heavy"},tool={"Throw","Heavy"}}
-- the ninja tree's branches (Shared/NinjaTree): one move each
Preview.BRANCH={Nature={"Heavy"},Body={"Light3"},Mind={"Guard"},Tools={"Throw"},Way={"Chase"}}

-- an item named apart from the technique that plays it (Lee's weights)
Preview.ALIAS={Weights="RemoveWeights"}

-- (pure) The technique ids a node names, most telling first: what it
-- unlocks, its item, the techniques its effects touch, the clone body.
function Preview.techs(node)
	local out,seen={}, {}
	local function add(id)
		id=Preview.ALIAS[id] or id
		if type(id)=="string" and id~="" and not seen[id] then seen[id]=true;table.insert(out,id) end
	end
	if not node then return out end
	add(node.Unlock);add(node.Item)
	for _,e in node.Effects or {} do
		local path=type(e)=="table" and e[1]
		if type(path)=="string" then
			add(string.match(path,"^tech%.([^%.]+)"))
			add(string.match(path,"^def%.Items%.([^%.]+)"))
			if string.match(path,"^def%.Bodies%.clone") then add("ShadowClone") end
			add(string.match(path,"^graph%.stringCancels%.([^%.]+)"))
		end
	end
	return out
end

-- (pure) The clips that play the node's move for `kitId`, in order (a
-- technique's Channel, Hold, Release, Recover; or one clip), given `has`
-- (AuthoredMotion.has). Empty: nothing authored, the seal keeps its icon.
function Preview.clips(kitId,node,has)
	if not kitId or not node or type(has)~="function" then return {} end
	for _,tech in Preview.techs(node) do
		if tech=="Awakening" then tech="Awaken" end
		local parts={}
		for _,part in Preview.PARTS do
			local name=kitId.."."..tech.."."..part
			if has(name) then table.insert(parts,name) end
		end
		if #parts>0 then return parts end
		if has(kitId.."."..tech) then return {kitId.."."..tech} end
	end
	for _,move in Preview.KIND[node.Kind or ""] or Preview.BRANCH[node.Branch or ""] or {"Heavy"} do
		local name=kitId.."."..move
		if has(name) then return {name} end
	end
	return {}
end

-- (pure) The still for the seal: the release's middle (the blow, the jutsu
-- out), else 45 % into the one clip. `length` is AuthoredMotion.length.
function Preview.still(clips,length)
	if #clips==0 then return nil,0 end
	for _,name in clips do
		if string.sub(name,-8)==".Release" then return name,(length(name) or 0)*.5 end
	end
	local name=clips[#clips==1 and 1 or math.min(2,#clips)]
	return name,(length(name) or 0)*.45
end

-- (pure) Where the loop is at `t` seconds: the clip and its time; a short
-- breath after the last one before it starts again.
Preview.BREATH=.5
function Preview.at(clips,length,t)
	local total=Preview.BREATH
	for _,name in clips do total+=math.max(length(name) or 0,.05) end
	if #clips==0 or total<=0 then return nil,0 end
	t=t%total
	for _,name in clips do
		local l=math.max(length(name) or 0,.05)
		if t<l then return name,t end
		t-=l
	end
	return clips[#clips],length(clips[#clips]) or 0
end

-- ------------------------------------------------------------------ frames
local okA,Authored=pcall(function() return require(script.Parent.AuthoredMotion) end)
if not okA then Authored=nil end
Preview.Authored=Authored

-- A copy of the player's character, still and quiet (no scripts, no name).
local template,templateFrom
function Preview.body()
	local Players=game:GetService("Players")
	local me=Players.LocalPlayer
	local char=me and me.Character
	if not char then return nil end
	if template and templateFrom==char then return template end
	local ok,copy=pcall(function()
		local was=char.Archivable
		char.Archivable=true
		local c=char:Clone()
		char.Archivable=was
		return c
	end)
	if not ok or not copy then return nil end
	for _,d in copy:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("ForceField") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
			d:Destroy()
		end
	end
	local hum=copy:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;pcall(function() hum.EvaluateStateMachine=false end) end
	local root=copy:FindFirstChild("HumanoidRootPart")
	if not root then copy:Destroy();return nil end
	for _,p in copy:GetDescendants() do if p:IsA("BasePart") then p.Anchored=p==root;p.CanCollide=false end end
	copy:PivotTo(CFrame.new(0,0,0))
	template,templateFrom=copy,char
	return copy
end

-- (27/11, seen in the game: his avatar is joined by AnimationConstraints,
-- which a ViewportFrame never solves) The copy's parts are placed here, from
-- the root out, each by its joint (Motor6D: part1 = part0 * C0 * T * C1^-1;
-- an AnimationConstraint or a RigidConstraint the same by its attachments; a
-- weld keeps its offset), every part anchored. Pure placement, no physics.
local function links(model)
	local root=model:FindFirstChild("HumanoidRootPart")
	local adj={}
	local function add(a,b,e) adj[a]=adj[a] or {};table.insert(adj[a],{b,e}) end
	for _,j in model:GetDescendants() do
		local p0,p1,c0,c1
		-- (a portrait is posed through its joints' C0: Server/Portraits keeps the
		-- joint's own as « Rest »)
		if j:IsA("JointInstance") and j.Part0 and j.Part1 then p0,p1,c0,c1=j.Part0,j.Part1,j:GetAttribute("Rest") or j.C0,j.C1
		elseif (j:IsA("AnimationConstraint") or j:IsA("RigidConstraint")) and j.Attachment0 and j.Attachment1 then
			local a0,a1=j.Attachment0,j.Attachment1
			if a0.Parent and a1.Parent and a0.Parent:IsA("BasePart") and a1.Parent:IsA("BasePart") then p0,p1,c0,c1=a0.Parent,a1.Parent,a0.CFrame,a1.CFrame end
		elseif j:IsA("WeldConstraint") and j.Part0 and j.Part1 then
			p0,p1,c0,c1=j.Part0,j.Part1,j.Part0.CFrame:ToObjectSpace(j.Part1.CFrame),CFrame.identity
		end
		if p0 and p1 then
			local e={name=j.Name,c0=c0,c1=c1,moves=j:IsA("Motor6D") or j:IsA("AnimationConstraint")}
			add(p0,p1,{e=e,forward=true});add(p1,p0,{e=e,forward=false})
		end
	end
	-- from the root out: each part once, by the joint that reaches it first
	local order,seen,queue,i={}, {[root]=true},{root},1
	while queue[i] do
		local part=queue[i];i+=1
		for _,l in adj[part] or {} do
			local other,info=l[1],l[2]
			if not seen[other] and other:IsDescendantOf(model) then
				seen[other]=true
				table.insert(order,{from=part,to=other,e=info.e,forward=info.forward})
				table.insert(queue,other)
			end
		end
	end
	return order
end

-- A frame with the avatar in it: {vp, model, order, root}. `full`: the
-- panel's (the whole body and room for the move); else a seal's (tighter).
function Preview.frame(parent,full) return Preview.shot(parent,Preview.body(),full) end
-- (23/12) another's body in a frame, the whole of it (a prodigy's portrait,
-- ReplicatedStorage.NinjaDuelPortraits: Client/DuelBoard).
function Preview.frameOf(parent,source)
	local ok,f=pcall(function()
		local root=source:FindFirstChild("HumanoidRootPart") or source.PrimaryPart
		if not root then return nil end
		return Preview.shot(parent,source,true)
	end)
	return if ok then f else nil
end
-- (24/12) A body another page dressed on its own stage (Client/StylePreview: its frame,
-- its lens, the copy), to be moved here. Asked again when its pieces change.
function Preview.hold(vp,cam,model)
	local root=model and model:FindFirstChild("HumanoidRootPart")
	if not Authored or not root or not vp or not cam then return nil end
	return {vp=vp,cam=cam,model=model,root=root,home=CFrame.identity,order=links(model),centre=Vector3.zero,full=true}
end
function Preview.shot(parent,body,full)
	if not body or not Authored then return nil end
	local vp=Instance.new("ViewportFrame")
	vp.BackgroundTransparency=1;vp.BorderSizePixel=0;vp.Ambient=Color3.fromRGB(215,206,196);vp.LightColor=Color3.fromRGB(255,250,242)
	-- (27/11, « peu lisible ») lit from the front and above, as the lens sees it
	vp.LightDirection=Vector3.new(.3,-.8,.6)
	-- (DESIGN 26/12, seen in Studio: nobody on his side of the poster) his own character cannot be copied unless it is asked
	local was=body.Archivable
	body.Archivable=true
	local model=body:Clone()
	body.Archivable=was
	pcall(function() require(game:GetService("ReplicatedStorage").NinjaDuel.Face).onSkin(model) end)
	for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true end end
	pcall(function()
		local at=model:FindFirstChild("HumanoidRootPart")
		if at and not model.PrimaryPart then model.PrimaryPart=at end
		if at and at.Position.Magnitude>.01 then model:PivotTo(CFrame.new()) end
	end)
	model.Parent=vp
	local cam=Instance.new("Camera");cam.FieldOfView=if full then 30 else 28;cam.Parent=vp
	vp.CurrentCamera=cam
	-- three quarters from the front, the body's middle in the middle
	local root=model:FindFirstChild("HumanoidRootPart")
	local centre=(root and root.Position or Vector3.zero)+Vector3.new(0,if full then -.3 else .1,0)
	local dist=if full then 14 else 10
	cam.CFrame=CFrame.lookAt(centre+Vector3.new(-.5,.15,-1).Unit*dist,centre)
	vp.Parent=parent
	local f={vp=vp,cam=cam,model=model,root=root,home=root and root.CFrame or CFrame.identity,order=links(model),centre=centre,full=full}
	if full then pcall(Preview.face,f) end
	return f
end
-- (23/12, seen: the Yellow Flash without eyes nor mouth) A ViewportFrame does
-- not draw the SurfaceGuis that make a prodigy's face, nor the face of a
-- dynamic Roblox head: as the duel's portraits do (Client/FaceCam), they are
-- copied into frames over the picture, where the lens sees them.
function Preview.face(f)
	local okC,FaceCam=pcall(function() return require(script.Parent.FaceCam) end)
	if not okC then return end
	f.FaceCam=FaceCam;f.plates={}
	local overlay=Instance.new("Frame");overlay.Name="Face";overlay.BackgroundTransparency=1;overlay.Size=UDim2.fromScale(1,1);overlay.ClipsDescendants=true;overlay.ZIndex=(f.vp.ZIndex or 1)+1;overlay.Parent=f.vp
	f.overlay=overlay
	local function holder(name)
		local h=Instance.new("Frame");h.Name=name;h.BackgroundTransparency=1;h.AnchorPoint=Vector2.new(.5,.5);h.ZIndex=overlay.ZIndex+1;h.Parent=overlay
		return h
	end
	for _,p in f.model:GetChildren() do
		local drawing=FaceCam.PLATES[p.Name] and p:IsA("BasePart") and p:FindFirstChild("Drawing")
		if drawing then
			local h=holder("Plate")
			local pairs={}
			pcall(FaceCam.drawn,drawing,h,nil,pairs)
			table.insert(f.plates,{part=p,holder=h,size=p.Size,pairs=pairs,per=FaceCam.per(drawing)})
		end
	end
	local head=f.model:FindFirstChild("Head")
	-- (a dynamic head whose face is its own texture shows as it is: only one
	-- drawn by a SurfaceAppearance, or without any, gets the drawn face)
	local bare=head and head:IsA("MeshPart") and (head.TextureID=="" or head:FindFirstChildOfClass("SurfaceAppearance")~=nil)
	if head and #f.plates==0 and bare and FaceCam.needsCartoon(head) then
		if head:IsA("MeshPart") then pcall(function() head.TextureID="" end) end
		local h=holder("Cartoon")
		FaceCam.drawCartoon(h,FaceCam.CARTOON.none)
		table.insert(f.plates,{part=head,holder=h,size=head.Size,front=true})
	end
end
-- The face's frames where the lens sees them now (in parts of the picture: the
-- page's own scale does not matter).
function Preview.faceAt(f)
	if not f.plates or #f.plates==0 then return end
	local size=f.vp.AbsoluteSize
	if size.X<2 or size.Y<2 then return end
	local lens,fov=f.cam.CFrame,f.cam.FieldOfView
	for _,p in f.plates do
		local at=if p.front then p.part.CFrame*CFrame.new(0,0,-p.size.Z*.5) else p.part.CFrame
		local x,y,perStud,seen=f.FaceCam.project(lens,fov,size,at.Position)
		seen=seen and f.FaceCam.facing(p.part,lens)
		p.holder.Visible=seen
		if seen then
			p.holder.Position=UDim2.fromScale(x/size.X,y/size.Y)
			p.holder.Size=UDim2.fromScale(p.size.X*perStud/size.X,p.size.Y*perStud/size.Y)
			p.holder.Rotation=f.FaceCam.roll(p.part,lens)
			-- (31/12) its lines are as thin as it is small (Client/FaceCam)
			local k=if p.pairs then perStud/p.per/f.FaceCam.unit(f.vp) else nil
			if k and (not p.k or math.abs(p.k-k)>k*.04) then p.k=k;f.FaceCam.thin(p.pairs,k) end
		end
	end
end
-- (23/12) The lens as far as the whole body asks, in a frame `aspect` wide for
-- one high; `room`: the air round him.
function Preview.fit(f,aspect,room)
	local ok,cf,size=pcall(function() return f.model:GetBoundingBox() end)
	if not ok or not cf then return end
	local tan=math.tan(math.rad(f.cam.FieldOfView)/2)
	local wide=math.max(size.X,size.Z)
	local d=math.max(size.Y/2/tan,wide/2/(tan*math.max(aspect or 1,.1)))*(room or 1.08)+wide*.3
	-- (his feet near the frame's foot, the air over his head)
	f.centre=Vector3.new(cf.Position.X,cf.Position.Y-size.Y/2+2*d*tan*.45,cf.Position.Z)
	f.cam.CFrame=CFrame.lookAt(f.centre+Vector3.new(-.5,.12,-1).Unit*d,f.centre)
end

local NAME={Right="RightShoulder",Left="LeftShoulder"}
Preview.NAME=NAME
-- (DESIGN 25/12) The body's parts put by its joints' turns `T` (joint's name ->
-- CFrame), from its root at `f.home` (Client/PageActor blends two poses into it).
function Preview.place(f,T)
	f.root.CFrame=f.home
	for _,l in f.order do
		local e=l.e
		local tr=(e.moves and T[e.name]) or CFrame.identity
		l.to.CFrame=if l.forward then l.from.CFrame*e.c0*tr*e.c1:Inverse() else l.from.CFrame*e.c1*tr:Inverse()*e.c0:Inverse()
	end
end
Preview.links=links
function Preview.pose(f,clip,t)
	if not f or not clip or not Authored or not f.root then return end
	local p=Authored.sample(clip,t)
	if not p then return end
	local T={}
	-- (the root's travel stays home, its rise and fall kept small: a leap or
	-- the Lotus's dive plays on the spot, in the frame)
	for name,cf in p do T[NAME[name] or name]=if name=="Root" then cf.Rotation+Vector3.new(0,math.clamp(cf.Y,-1.2,1.2),0) else cf end
	Preview.place(f,T)
	-- (seen in the game: the Lotus's dive hung the body under the frame) the
	-- body stays in the frame: a seal's still centred on it, the panel's loop
	-- brought back only by what passes a stud and a half
	local ok,box=pcall(function() return (f.model:GetBoundingBox()) end)
	if ok and box and f.centre then
		local d=box.Position-f.centre
		local function over(v) local m=if f.full then 1.5 else 0 return if v>m then v-m elseif v<-m then v+m else 0 end
		local shift=Vector3.new(over(d.X),over(d.Y),over(d.Z))
		if shift.Magnitude>1e-3 then
			for _,l in f.order do l.to.CFrame=l.to.CFrame-shift end
			f.root.CFrame=f.root.CFrame-shift
		end
	end
	Preview.faceAt(f)
end

-- A seal's still: the node's key frame, or nil when nothing is authored.
function Preview.thumb(parent,kitId,node)
	if not Authored then return nil end
	local clips=Preview.clips(kitId,node,Authored.has)
	if #clips==0 then return nil end
	local f=Preview.frame(parent,false)
	if not f then return nil end
	local clip,t=Preview.still(clips,Authored.length)
	Preview.pose(f,clip,t)
	return f
end

return Preview
