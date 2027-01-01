-- The face-cam of the duel's HUD (HUD v3, DESIGN validated 14/11: « chaque
-- combattant a une case en haut qui filme en direct la tête de son perso »;
-- François 15/11: « on peut pas avoir une image animée du visage ? »).
--
-- A ViewportFrame films a copy of the fighter's head (with its hair, its
-- accessories and the top of the torso), moved every frame to where the real
-- one is, from a lens set in front of his chest: a blow that snaps the head,
-- a guard broken, a K.O., all show. A ViewportFrame draws parts, meshes and
-- decals (a Roblox avatar's own face is a decal: it shows as is) but not the
-- SurfaceGuis that draw the prodigies' cartoon eyes and mouth (Shared/Face).
-- Those are drawn again over the picture: each eye and the mouth is copied
-- once into a 2D frame laid where its plate is seen through the lens, and its
-- drawing (the lids, the look, the mouth's shape: Face.set) is mirrored from
-- the real one several times a second. A plate turned away from the lens is
-- hidden. Presentation only, on this client.
--
-- (DESIGN 20/11, step 1) v2: the lens closes in on the head, and the duel
-- changes the face itself, live (François 20/11: « c'est des têtes… des images
-- en live », the face that changes, no picture laid on it). HIT, GUARD BREAK,
-- KO, VICTORY, FOCUS, RAGE each set a mood of Shared/Face (FaceCam.MOOD) on
-- the face-cam's own copy of the drawn eyes and mouth; the fighter's real face
-- in the arena is left to its own moods. When it ends, the copy follows the
-- real face again.
local okF,Face=pcall(function() return require((game:GetService("ReplicatedStorage")::any).NinjaDuel.Face) end)
if not okF then Face=nil end
local Dressed=require(script.Parent.Dressed)
local FaceCam={}
FaceCam.__index=FaceCam

FaceCam.FOV=30
-- The lens: in front of the chest, a little above the eyes.
-- (v2) closer: the head fills the case
-- (DESIGN 26/11, seen in the game: a skin-coloured square) head and neck,
-- the hair's outline readable
FaceCam.DISTANCE=3.7
FaceCam.LIFT=.14
-- How much of the head's own tilt the lens takes (0: none, 1: all of it).
FaceCam.WITH_HEAD=.8
-- (23/12, seen in Studio: one of the two faces always in the shade, and each in
-- turn as they went round one another) The light of the case comes from its lens,
-- over its left shoulder, whichever way the fighter stands in the world.
FaceCam.LIGHT=Vector3.new(.4,-.75,-1)
-- How often the eyes and the mouth are copied from the real face.
FaceCam.MIRROR=1/24
-- Parts further than this from the head are not filmed (a long weapon, a
-- cape: they would fill the case).
FaceCam.REACH=3.2
FaceCam.PLATES={FaceEye=true,FaceMouth=true}

-- ------------------------------------------------------------------ pure
-- (v2) The expression a fighter's view calls for, or nil (his own face).
-- `outcome`: "won" / "lost" at the result. The strongest first.
FaceCam.EXPRESSIONS={"hit","guardbreak","ko","victory","focus","rage"}
FaceCam.MOOD={hit="hurt",guardbreak="stun",ko="ko",victory="win",focus="focus",rage="shout"}
function FaceCam.expression(actor,outcome)
	if type(actor)~="table" then return nil end
	if outcome=="won" then return "victory" end
	if (actor.health or 1)<=0 or actor.state=="Defeated" or actor.state=="Lost" or outcome=="lost" then return "ko" end
	if actor.state=="Stunned" or actor.guardBroken then return "guardbreak" end
	if actor.reaction=="HitStun" or actor.reaction=="Knockback" or actor.reaction=="Knockdown" or actor.reaction=="Juggled" or actor.reaction=="WallSplat" then return "hit" end
	if (actor.awaken or 0)>0 or ((actor.maxHealth or 0)>0 and (actor.health or 0)<=actor.maxHealth*.25) then return "rage" end
	if actor.techCharge or actor.sealing then return "focus" end
	return nil
end

-- Hidden on this screen alone (a copy of it would show).
local function unseen(part) local ok,out=pcall(function() return (part::any).LocalTransparencyModifier>=1 end);return ok and out end
-- The parts that make the head seen: the head, everything joined to it (hair,
-- accessories, the face's own pieces but its drawing plates), what is joined
-- to those (a hair band on a hair base), and the upper torso under it (`alone`: no torso, the head by itself).
function FaceCam.collect(model,alone)
	local head=model and model:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return {} end
	local links={}
	local function link(a,b)
		if not (a and b) then return end
		links[a]=links[a] or {};table.insert(links[a],b)
		links[b]=links[b] or {};table.insert(links[b],a)
	end
	for _,d in model:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then link(d.Part0,d.Part1)
		-- (26/11, passe 2, seen in the game: the player's body has no Motor6D but
		-- AnimationConstraints, its hair a RigidConstraint) joined by attachments
		elseif (d:IsA("AnimationConstraint") or d:IsA("RigidConstraint")) and d.Attachment0 and d.Attachment1 then
			link(d.Attachment0.Parent,d.Attachment1.Parent)
		end
	end
	local torso=model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	local seen={[head]=true}
	local list={head}
	local queue={head}
	while #queue>0 do
		local part=table.remove(queue,1)
		for _,other in links[part] or {} do
			if not seen[other] and other:IsA("BasePart") then
				seen[other]=true
				local near=(other.CFrame.Position-head.CFrame.Position).Magnitude<=FaceCam.REACH
				-- the torso shows, but what hangs from it (the arms) does not
				if other==torso then if not alone then table.insert(list,other) end
				elseif near and other.Name~="HumanoidRootPart" and not FaceCam.PLATES[other.Name] then
					table.insert(list,other);table.insert(queue,other)
				end
			end
		end
	end
	-- (27/12, the DESIGN's run: « cou et épaules nus » on an invitation) his tunic is pieces of its own, joined to his chest
	-- (Server/Outfit, Client/OutfitDress, which hides on this screen those it has a model for): it is filmed with it
	if torso and not alone then
		for _,other in links[torso] or {} do
			if not seen[other] and other:IsA("BasePart") and other.Transparency<1 and not unseen(other)
				-- (01/01/2027, his bust in the duel: shoulders bare) the pieces this screen models for it too
				and (other:FindFirstAncestor("NinjaOutfit") or other:FindFirstAncestor("NinjaOutfitMesh"))
				and (other.CFrame.Position-head.CFrame.Position).Magnitude<=FaceCam.REACH then
				seen[other]=true;table.insert(list,other)
			end
		end
	end
	-- (23/12) a torso hidden under pieces of its own (Client/BanditBody): those
	-- pieces are his chest
	if torso and torso.Transparency>=1 and not alone then
		for _,other in links[torso] or {} do
			if not seen[other] and other:IsA("BasePart") and other.Transparency<1 and (other.Name==torso.Name or string.find(other.Name,"Torso",1,true)~=nil)
				and string.find(other.Name,"Lower",1,true)==nil then
				seen[other]=true;table.insert(list,other)
			end
		end
	end
	return list
end

-- The lens for a head: in front of the face, looking at it. (DESIGN 27/11,
-- François's capture: the face seen from the side) it follows where the head
-- looks, not the chest: running, the torso leans and turns up to 40° away
-- and the lens filmed the cheek. The torso is the fallback when the head
-- looks straight up or down.
-- (26/12, the DESIGN's V7) `turn`: the lens goes round him, degrees; under zero it stands off his right
-- shoulder, and he looks to the right of the picture. `far`: that many times further (1.5: his shoulders too).
function FaceCam.lens(head,torso,turn,far)
	local front=head.CFrame.LookVector
	front=Vector3.new(front.X,0,front.Z)
	if front.Magnitude<.25 and torso then front=torso.CFrame.LookVector;front=Vector3.new(front.X,0,front.Z) end
	if front.Magnitude<1e-3 then front=Vector3.new(0,0,-1) end
	front=front.Unit
	local target=head.CFrame.Position
	-- (23/12, the playtest F167: a blow threw the head back and the case showed
	-- a chin, a neck, a collar) the lens goes most of the way with the head: it
	-- still snaps and tilts, its face stays in the case
	local k=FaceCam.WITH_HEAD
	local look,up=head.CFrame.LookVector,head.CFrame.UpVector
	local toward=front*(1-k)+look*k
	toward=if toward.Magnitude>.2 then toward.Unit else look
	local above=Vector3.yAxis*(1-k)+up*k
	above=if above.Magnitude>.2 and math.abs(above.Unit:Dot(toward))<.96 then above.Unit else up
	if turn and turn~=0 then toward=CFrame.fromAxisAngle(above,math.rad(turn)):VectorToWorldSpace(toward) end
	local at=target+toward*FaceCam.DISTANCE*(far or 1)+above*FaceCam.LIFT
	return CFrame.lookAt(at,target-above*.08,above)
end

-- (27/12, the DESIGN's run: « têtes coupées droit », on two pages, computer and phone) Hair stands higher than a head: the
-- picture goes on above its case, by `over` of the case's height at most (what the page has free up there), and the lens
-- steps back for what is still missing, BACK times at most. `tall`: the top of what is filmed over the middle of his head
-- (studs). Returns how much higher than its case the picture is (a share of it), and how many times further the lens. (pure)
FaceCam.CLEAR=.1 -- air over the last hair (studs)
FaceCam.BACK=1.4
function FaceCam.room(tall:number,far:number?,over:number):(number,number)
	local half=math.rad(FaceCam.FOV/2)
	local f=far or 1
	local most=f*FaceCam.BACK
	local top,span
	local function see()
		local d=FaceCam.DISTANCE*f
		top,span=FaceCam.LIFT+d*math.tan(half-math.atan((FaceCam.LIFT+.08)/d)),2*d*math.tan(half)
	end
	see()
	while top+span*over<tall+FaceCam.CLEAR and f<most do f=math.min(most,f+.02);see() end
	return math.clamp((tall+FaceCam.CLEAR-top)/span,0,over),f
end
-- (pure) The top of `parts` over the middle of the head, along it (studs): the corners of their boxes.
function FaceCam.top(head,parts):number
	local top=head.Size.Y/2
	for _,p in parts do
		local h=p.Size/2
		for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
			top=math.max(top,head.CFrame:PointToObjectSpace(p.CFrame*Vector3.new(h.X*x,h.Y*y,h.Z*z)).Y)
		end end end
	end
	return top
end
-- (pure) The lens of a picture `extra` higher than its case: the same scale, the same place for everything in the case.
function FaceCam.higher(lens,extra:number)
	local t=math.tan(math.rad(FaceCam.FOV/2))
	return lens*CFrame.Angles(math.atan(extra*t),0,0),math.deg(math.atan((1+extra)*t))*2
end

-- Where a point of the world is seen in a picture of `size` (pixels) filmed
-- by `lens` with a vertical field of view `fov` (degrees): x, y in pixels from
-- the top left, the pixels per stud at its depth, and whether it is in front.
function FaceCam.project(lens,fov,size,point)
	local local_=lens:PointToObjectSpace(point)
	local depth=-local_.Z
	if depth<=1e-3 then return 0,0,0,false end
	local tanH=math.tan(math.rad(fov)/2)
	local aspect=size.X/math.max(size.Y,1)
	local x=(.5+.5*(local_.X/depth)/(tanH*aspect))*size.X
	local y=(.5-.5*(local_.Y/depth)/tanH)*size.Y
	local perStud=size.Y/(2*depth*tanH)
	return x,y,perStud,true
end

-- Whether a face plate looks toward the lens (its drawing is on its front).
function FaceCam.facing(plate,lens)
	local toLens=(lens.Position-plate.CFrame.Position)
	if toLens.Magnitude<1e-3 then return false end
	return plate.CFrame.LookVector:Dot(toLens.Unit)>.2
end

-- The head's roll as the lens sees it, in degrees for a GUI's Rotation. A
-- drawing on a plate's front reads left to right along the plate's -X seen
-- from in front of it.
function FaceCam.roll(plate,lens)
	local right=lens:VectorToObjectSpace(-plate.CFrame.RightVector)
	return -math.deg(math.atan2(right.Y,right.X))
end

-- How wide and how tall a plate's drawing is seen (1: full face), once it is turned from the lens. (pure)
function FaceCam.flat(plate,lens)
	local r=lens:VectorToObjectSpace(plate.CFrame.RightVector)
	local u=lens:VectorToObjectSpace(plate.CFrame.UpVector)
	return math.sqrt(r.X*r.X+r.Y*r.Y),math.sqrt(u.X*u.X+u.Y*u.Y)
end

-- Lays a drawn face (`im`, in a frame as large as the picture) on the front of a head, where `lens` sees it: turned and
-- narrowed with it. False: its front is turned away.
function FaceCam.lay(im,head,lens,fov,size)
	if not head then return false end
	local front=head.CFrame*CFrame.new(0,0,-head.Size.Z*.5)
	local x,y,perStud,seen=FaceCam.project(lens,fov,size,front.Position)
	if not seen or head.CFrame.LookVector:Dot((lens.Position-front.Position).Unit)<=.15 then return false end
	local wide,tall=FaceCam.flat(head,lens)
	local side=head.Size.X*FaceCam.SKETCH*perStud
	local w,h=math.max(size.X,1),math.max(size.Y,1)
	im.Position=UDim2.fromScale(x/w,y/h)
	im.Size=UDim2.fromScale(side*wide/w,side*tall/h)
	im.Rotation=FaceCam.roll(head,lens)
	return true
end

-- What is copied from a drawing to its copy, by class.
local PROPS={
	Frame={"Visible","Size","Position","Rotation","AnchorPoint","BackgroundColor3","BackgroundTransparency"},
	CanvasGroup={"Visible","Size","Position","Rotation","AnchorPoint","BackgroundColor3","BackgroundTransparency","GroupTransparency","GroupColor3"},
	ImageLabel={"Visible","Size","Position","Rotation","AnchorPoint","BackgroundTransparency","ImageColor3","ImageTransparency"},
	TextLabel={"Visible","Size","Position","Rotation","Text","TextColor3","TextTransparency"},
	UIGradient={"Color","Rotation","Offset","Transparency","Enabled"},
	UIStroke={"Color","Transparency","Thickness","Enabled"},
	UICorner={"CornerRadius"},
}
FaceCam.PROPS=PROPS
-- (23/12, the playtest: the Yellow Flash's and the Loudmouth's mouth a brown
-- ring) A smile is an arc seen through a box that hides the rest of its circle
-- (ClipsDescendants), and Roblox stops hiding once a drawing is turned: with
-- the head tilted the whole circle showed. In the copy such a box is a
-- CanvasGroup, which cuts its content however it is turned.
-- (26/12, seen in Studio: the mouth drawn again 13 times a second, a hundredth of the whole client) The engine does not give a
-- CanvasGroup back in the place it was put in: followed by rank, the copy never matched its source. `pairs` keeps who is whose.
local function drawn(source,parent,inBox,pairs)
	for _,child in source:GetChildren() do
		local copy
		if child:IsA("Frame") and child.ClipsDescendants then
			copy=Instance.new("CanvasGroup");copy.Name=child.Name;copy.BorderSizePixel=0;copy.ZIndex=child.ZIndex
			for _,prop in PROPS.Frame do copy[prop]=child[prop] end
			for k,v in child:GetAttributes() do copy:SetAttribute(k,v) end
		else
			copy=child:Clone()
			copy:ClearAllChildren()
			-- the arc's line sits on the box's own edge: drawn inside its circle,
			-- or the cut would take the whole bottom of the smile
			if inBox and copy:IsA("UIStroke") then pcall(function() copy.BorderStrokePosition=Enum.BorderStrokePosition.Inner end) end
		end
		if pairs then table.insert(pairs,{child,copy}) end
		drawn(child,copy,inBox or copy:IsA("CanvasGroup"),pairs)
		copy.Parent=parent
	end
	return pairs
end
FaceCam.drawn=drawn
-- (31/12, seen in Studio: a brown snout on the small round heads) A drawing's lines are in pixels of its own plate, 320 to a
-- stud (Shared/Face): kept as they are on a head of fifty pixels, the lip was wider than the mouth. `k`: how many pixels of the
-- copy one of them is.
local function px(v:number,k:number):number return if v==0 then 0 else math.sign(v)*math.max(1,math.round(math.abs(v)*k)) end
function FaceCam.sized(prop:string,value:any,k:number):any
	if prop=="Thickness" then return value*k end
	if (prop=="Size" or prop=="Position") and (value.X.Offset~=0 or value.Y.Offset~=0) then
		return UDim2.new(value.X.Scale,px(value.X.Offset,k),value.Y.Scale,px(value.Y.Offset,k))
	end
	return value
end
-- The lines of a copy as thin as it is small (what a mood has changed on it stays).
function FaceCam.thin(pairs,k:number)
	for _,p in pairs do
		local from,to=p[1],p[2]
		if from.ClassName=="UIStroke" then to.Thickness=FaceCam.sized("Thickness",from.Thickness,k)
		else
			for _,prop in PROPS[from.ClassName] or {} do
				local v=if prop=="Size" or prop=="Position" then from[prop] else nil
				if v and (v.X.Offset~=0 or v.Y.Offset~=0) then
					local small,now=FaceCam.sized(prop,v,k),to[prop]
					to[prop]=UDim2.new(now.X.Scale,small.X.Offset,now.Y.Scale,small.Y.Offset)
				end
			end
		end
	end
end
-- How much the page it stands in is scaled (UIScale, on it and over it): a line's pixels are scaled with it.
function FaceCam.unit(gui:any):number
	local k=1
	while gui do
		local s=gui:FindFirstChildOfClass("UIScale")
		if s then k*=math.max(s.Scale,.01) end
		gui=gui.Parent
		if gui and not gui:IsA("GuiObject") then break end
	end
	return k
end
FaceCam.PER=320 -- (a plate's pixels to a stud, when it does not say)
function FaceCam.per(drawing:any):number
	local ok,n=pcall(function() return drawing.PixelsPerStud end)
	return if ok and type(n)=="number" and n>0 then n else FaceCam.PER
end
-- Copies the drawing `source` onto its copy, piece by piece (`pairs`: {{of the source, its copy}, ...}, from FaceCam.drawn).
-- Returns false when the drawing has changed since (a Sharingan drawn on it, a piece taken out): copy it again.
function FaceCam.mirror(source,pairs,k:number?)
	if #source:GetDescendants()~=#pairs then return false end
	for _,p in pairs do
		local from,to=p[1],p[2]
		if from.Parent==nil or to.Parent==nil then return false end
		for _,prop in PROPS[from.ClassName] or {} do
			local value=(from::any)[prop]
			if k then value=FaceCam.sized(prop,value,k) end
			local now=(to::any)[prop]
			if now~=value and not (k and prop=="Thickness" and math.abs(now-value)<.001) then (to::any)[prop]=value end
		end
	end
	return true
end

-- ------------------------------------------------------------------ the case
-- (DEV 26/12, the DESIGN's V7: « la tête du vrai personnage, avec un de nos visages posé devant ») `options`:
--   turn     where the lens stands round him (FaceCam.lens): each of the two looks to the middle of the screen
--   sketch   function(mood) -> one of the DESIGN's drawn faces (Client/Ink.picture; it may yield), laid on the
--            front of his head in place of his own; `express` then takes its names (calm, focus, hurt…). Someone
--            masked, or who has a face of his own drawn on him (Shared/Face), keeps it: `sketched` says which.
--   alone    his head by itself, without the shoulders under it (Client/RankPath)
--   over     how far his hair may stand over the case (a share of its height: FaceCam.room); none: it is cut there
FaceCam.SKETCH=.93 -- its side, of the head's width (Client/PageActor.PLATE)
function FaceCam.masked(model)
	for _,d in model:GetDescendants() do if d:IsA("BasePart") and string.sub(d.Name,1,4)=="Mask" and d.Transparency<1 then return true end end
	return false
end
-- The drawing a face plate shows, or nil: switched off, it is not his (the kit's under a rogue: Server/World.unseen).
function FaceCam.drawing(p)
	local drawing=FaceCam.PLATES[p.Name] and p:IsA("BasePart") and p:FindFirstChild("Drawing")
	return if drawing and drawing.Enabled~=false then drawing else nil
end
-- (31/12, seen in Studio: in a duel the masters all had the walker's own round eyes) A face of his own is drawn on him, or modelled
-- (Client/BanditBody).
function FaceCam.faced(model)
	if model:GetAttribute("NinjaOwnFace")==true then return true end
	for _,p in model:GetChildren() do if FaceCam.drawing(p) then return true end end
	return false
end
function FaceCam.keeps(model):boolean return FaceCam.masked(model) or FaceCam.faced(model) end
function FaceCam.new(parent,options)
	local self=setmetatable({},FaceCam)
	self.turn=options and options.turn or nil
	self.far=options and options.far or nil
	self.sketchOf=options and options.sketch or nil
	self.alone=options and options.alone or nil
	self.over=options and options.over or nil
	self.extra=0
	local view=Instance.new("ViewportFrame")
	view.Name="FaceCam";view.Size=UDim2.fromScale(1,1);view.BackgroundTransparency=1;view.BorderSizePixel=0
	view.Ambient=Color3.fromRGB(205,195,185);view.LightColor=Color3.fromRGB(255,244,228);view.LightDirection=FaceCam.LIGHT
	view.ZIndex=(parent.ZIndex or 1)+1
	view.Parent=parent
	local lens=Instance.new("Camera");lens.FieldOfView=FaceCam.FOV;lens.Parent=view
	view.CurrentCamera=lens
	local overlay=Instance.new("Frame")
	overlay.Name="FaceDrawing";overlay.Size=UDim2.fromScale(1,1);overlay.BackgroundTransparency=1;overlay.ClipsDescendants=true
	overlay.ZIndex=view.ZIndex+1
	overlay.Parent=parent
	self.view,self.lens,self.overlay,self.parent=view,lens,overlay,parent
	if self.sketchOf then
		local im=Instance.new("ImageLabel")
		im.Name="Sketch";im.BackgroundTransparency=1;im.BorderSizePixel=0;im.AnchorPoint=Vector2.new(.5,.5);im.Visible=false
		im.ZIndex=overlay.ZIndex+1;im.Parent=overlay
		self.sketch=im
	end
	self.copies={};self.plates={}
	self.mirrorAt=0
	return self
end

-- (DESIGN 26/11, seen in the game) A Roblox head whose face the ViewportFrame
-- does not draw (a dynamic head: its face is in its SurfaceAppearance, a
-- smooth skin in the case) gets a manga face in ink over it — eyes, brows,
-- mouth — that takes the six expressions. A classic face (a Decal) is drawn
-- by Roblox and left alone, and so are the prodigies' plates.
function FaceCam.needsCartoon(head)
	if not head then return false end
	for _,d in head:GetChildren() do
		if d:IsA("Decal") and d.Transparency<1 and d.Texture~="" then return false end
	end
	return head:IsA("MeshPart") or head:FindFirstChildOfClass("FaceControls")~=nil
end
-- The cartoon's shapes for an expression (pure): eye ("dot", "closed", "x",
-- "wide", "happy", "narrow"), brow tilt (degrees, + = angry), mouth ("line",
-- "smile", "open", "o", "wave", "grit").
FaceCam.CARTOON={
	none={eye="dot",brow=0,mouth="line"},
	hit={eye="closed",brow=-12,mouth="wave"},
	guardbreak={eye="wide",brow=-18,mouth="o"},
	ko={eye="x",brow=0,mouth="wave"},
	victory={eye="happy",brow=-6,mouth="smile"},
	focus={eye="narrow",brow=16,mouth="line"},
	rage={eye="narrow",brow=26,mouth="grit"},
}
local INK=Color3.fromRGB(20,16,17)
local function bar(parent,name,size,pos,rot,color)
	local f=Instance.new("Frame");f.Name=name;f.BorderSizePixel=0;f.BackgroundColor3=color or INK;f.AnchorPoint=Vector2.new(.5,.5)
	f.Size=size;f.Position=pos;f.Rotation=rot or 0;f.Parent=parent
	return f
end
local function round(f) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=f;return f end
-- Draws the face (in a holder sized to the head's front) for a shape set.
function FaceCam.drawCartoon(holder,shape)
	holder:ClearAllChildren()
	for side=-1,1,2 do
		local cx=.5+side*.2
		local eye=shape.eye
		if eye=="dot" or eye=="wide" then
			local w=if eye=="wide" then .2 else .14
			local white=round(bar(holder,"Eye",UDim2.fromScale(w,w*1.5),UDim2.fromScale(cx,.46),0,Color3.new(1,1,1)))
			local st=Instance.new("UIStroke");st.Thickness=3;st.Color=INK;st.Parent=white
			round(bar(white,"Pupil",UDim2.fromScale(.5,.5),UDim2.fromScale(.5,.55)))
		elseif eye=="closed" then
			bar(holder,"Eye",UDim2.fromScale(.13,.035),UDim2.fromScale(cx,.47),side*-18)
			bar(holder,"Eye",UDim2.fromScale(.13,.035),UDim2.fromScale(cx,.51),side*18)
		elseif eye=="x" then
			bar(holder,"Eye",UDim2.fromScale(.14,.035),UDim2.fromScale(cx,.48),45)
			bar(holder,"Eye",UDim2.fromScale(.14,.035),UDim2.fromScale(cx,.48),-45)
		elseif eye=="happy" then
			bar(holder,"Eye",UDim2.fromScale(.08,.035),UDim2.fromScale(cx-.03,.48),-35)
			bar(holder,"Eye",UDim2.fromScale(.08,.035),UDim2.fromScale(cx+.03,.48),35)
		else -- narrow
			bar(holder,"Eye",UDim2.fromScale(.17,.07),UDim2.fromScale(cx,.49),0)
		end
		-- (23/12, seen in Studio: the challenged one « in a rage » with a worried look) angry,
		-- a brow comes down towards the nose: \ on the picture's left, / on its right
		bar(holder,"Brow",UDim2.fromScale(.21,.065),UDim2.fromScale(cx,.33),-side*shape.brow)
	end
	local m=shape.mouth
	if m=="line" then bar(holder,"Mouth",UDim2.fromScale(.24,.05),UDim2.fromScale(.5,.72))
	elseif m=="smile" then
		local o=round(bar(holder,"Mouth",UDim2.fromScale(.26,.12),UDim2.fromScale(.5,.72),0,Color3.fromRGB(120,20,24)))
		round(bar(o,"Tongue",UDim2.fromScale(.5,.4),UDim2.fromScale(.5,.75),0,Color3.fromRGB(230,90,90)))
	elseif m=="open" or m=="grit" then
		local o=bar(holder,"Mouth",UDim2.fromScale(.3,.14),UDim2.fromScale(.5,.72),0,if m=="grit" then Color3.new(1,1,1) else Color3.fromRGB(120,20,24))
		local st=Instance.new("UIStroke");st.Thickness=2;st.Color=INK;st.Parent=o
		if m=="grit" then bar(o,"Teeth",UDim2.new(1,0,0,2),UDim2.fromScale(.5,.5)) end
	elseif m=="o" then
		local o=round(bar(holder,"Mouth",UDim2.fromScale(.1,.12),UDim2.fromScale(.5,.73),0,Color3.fromRGB(120,20,24)))
		local st=Instance.new("UIStroke");st.Thickness=2;st.Color=INK;st.Parent=o
	else -- wave
		bar(holder,"Mouth",UDim2.fromScale(.09,.03),UDim2.fromScale(.45,.72),20)
		bar(holder,"Mouth",UDim2.fromScale(.09,.03),UDim2.fromScale(.55,.72),-20)
	end
end

-- (23/12, the playtest: the bandit, then the thief, two eyes and a mouth on
-- black) A body can get its pieces after its case began to film it (the
-- bandit's own head, a mesh come late): when parts are added to it, the list is
-- read again, once a second at most, and the case filmed again if it changed.
FaceCam.RECHECK=1
function FaceCam:recheck(now)
	if not self.added or now<(self.recheckAt or 0) then return false end
	self.added=false;self.recheckAt=now+FaceCam.RECHECK
	local model=self.model
	if not model or not model.Parent then return false end
	local have={}
	for _,c in self.copies do have[c.part]=true end
	local list=FaceCam.collect(model,self.alone)
	local same=#list==#self.copies
	for _,p in list do if not have[p] then same=false end end
	-- (his own face comes after his head)
	if self.sketchOf and self.sketched==FaceCam.keeps(model) then same=false end
	if same then return false end
	self:clear();self:watch(model)
	return true
end
function FaceCam:clear()
	if self.addedConn then pcall(function() self.addedConn:Disconnect() end);self.addedConn=nil end
	self.added=false
	for _,c in self.copies do if c.copy then c.copy:Destroy() end end
	for _,p in self.plates do if p.holder then p.holder:Destroy() end end
	if self.cartoon then self.cartoon:Destroy();self.cartoon=nil end
	if self.sketch then self.sketch.Visible=false end -- (a drawn face with no head under it)
	self.copies={};self.plates={};self.model=nil
end

-- A part's copy for the picture: no joints, no scripts, no drawings, anchored.
local function still(part)
	local copy=part:Clone()
	for _,d in copy:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Script") or d:IsA("LocalScript") or d:IsA("SurfaceGui") or d:IsA("BillboardGui")
			or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Attachment") then d:Destroy() end
	end
	copy.Anchored=true;copy.CanCollide=false;copy.CanQuery=false;copy.CanTouch=false
	return copy
end

-- (23/12, the playtest: his picture replaced by a letter as the K.O. is called)
-- The body is taken away and built again between two rounds: for a moment
-- there is no head to film. The last picture stays up to HOLD seconds.
FaceCam.HOLD=3
function FaceCam:holding(now)
	return #self.copies>0 and self.liveAt~=nil and (now or os.clock())-self.liveAt<FaceCam.HOLD
end
-- The model filmed (nil: nothing). Rebuilt when it changes.
-- (25/12, the profiler: 60 ms in the frame a duel begins, four portraits built at once)
-- `now` (the frame's time): one portrait built a frame, the others wait their turn.
FaceCam.builtAt=nil
function FaceCam:watch(model,now)
	if model==self.model and model~=nil and model.Parent then return end
	if (model==nil or model:FindFirstChild("Head")==nil) and self:holding() then return end
	-- (01/01/2027: Lee's head over the bandit's life for a second) not before he is as he is to be seen; the last one's picture goes
	if model~=nil and not Dressed.ready(model,now) then
		if self.model~=nil and not self:holding(now) then self:clear() end
		return
	end
	if now~=nil and model~=nil then
		if FaceCam.builtAt==now then return end
		FaceCam.builtAt=now
	end
	self:clear()
	self.model=model
	if not model then return end
	pcall(function()
		self.addedConn=model.DescendantAdded:Connect(function(d) if d:IsA("BasePart") or d:IsA("WeldConstraint") then self.added=true end end)
	end)
	local bare=FaceCam.needsCartoon(model:FindFirstChild("Head"))
	self.sketched=self.sketchOf~=nil and not FaceCam.keeps(model)
	local list=FaceCam.collect(model,self.alone)
	if self.over then self:fit(model,list) end
	for _,part in list do
		local ok,copy=pcall(still,part)
		-- (DESIGN 27/11, seen in the game: a white head) the dynamic head's
		-- texture draws white in a ViewportFrame: its skin colour instead, the
		-- manga face goes over it
		if ok and copy and bare and part.Name=="Head" and copy:IsA("MeshPart") then pcall(function() copy.TextureID="" end) end
		if ok and copy and self.sketched and part.Name=="Head" then for _,d in copy:GetDescendants() do if d:IsA("Decal") then d:Destroy() end end end
		if ok and copy then copy.Parent=self.view;table.insert(self.copies,{part=part,copy=copy}) end
	end
	if self.sketched then return end -- (his face is the drawing, FaceCam:step lays it)
	for _,p in model:GetChildren() do
		local drawing=FaceCam.drawing(p)
		if drawing then table.insert(self.plates,{part=p,drawing=drawing}) end
	end
	for _,plate in self.plates do self:draw(plate) end
	-- (26/11) no plates and a face Roblox won't draw: the manga face
	local head=model:FindFirstChild("Head")
	if #self.plates==0 and FaceCam.needsCartoon(head) then
		local holder=Instance.new("Frame")
		holder.Name="Cartoon";holder.BackgroundTransparency=1;holder.AnchorPoint=Vector2.new(.5,.5)
		holder.ZIndex=self.overlay.ZIndex+1;holder.Parent=self.overlay
		self.cartoon=holder;self.cartoonShape=nil
	end
end

-- The picture as high as his hair asks (FaceCam.room). The chest and what is on it have no say in it.
function FaceCam:fit(model,list)
	local head=model:FindFirstChild("Head")
	if not head then return end
	local crown={}
	for _,p in list do if p.CFrame.Position.Y>=head.CFrame.Position.Y-head.Size.Y/2 or p==head then table.insert(crown,p) end end
	self.extra,self.back=FaceCam.room(FaceCam.top(head,crown),self.far,self.over)
	for _,f in {self.view,self.overlay} do f.Size=UDim2.fromScale(1,1+self.extra);f.Position=UDim2.fromScale(0,-self.extra) end
end
-- One plate's drawing, copied into a frame of the overlay.
function FaceCam:draw(plate)
	if plate.holder then plate.holder:Destroy() end
	local holder=Instance.new("Frame")
	holder.Name="Plate";holder.BackgroundTransparency=1;holder.AnchorPoint=Vector2.new(.5,.5)
	holder.ZIndex=self.overlay.ZIndex+1
	plate.pairs={}
	pcall(drawn,plate.drawing,holder,nil,plate.pairs)
	holder.Parent=self.overlay
	plate.holder=holder
	plate.k=nil -- (its lines are thinned where it is laid: FaceCam:step)
end

-- (v2) The face-cam's copy of the drawn face, as a Shared/Face face.
function FaceCam:copyFace()
	local face={eyes={},spec={}}
	local head=self.model and self.model:FindFirstChild("Head")
	for _,plate in self.plates do
		local gui=plate.holder
		if plate.part.Name=="FaceEye" then
			local white=gui:FindFirstChild("White")
			local iris=white and white:FindFirstChild("Iris")
			local e={part=plate.part,gui=gui,white=white,iris=iris,pupil=iris and iris:FindFirstChild("Pupil"),lid=white and white:FindFirstChild("Lid"),
				lash=gui:FindFirstChild("Lash"),flick=gui:FindFirstChild("Flick"),brow=gui:FindFirstChild("Brow"),ring=gui:FindFirstChild("Ring"),closed={},tomoe={}}
			for _,c in gui:GetChildren() do if c.Name=="Closed" then table.insert(e.closed,c) end end
			e.side=if head and head.CFrame:PointToObjectSpace(plate.part.Position).X>0 then 1 else -1
			table.insert(face.eyes,e)
		else
			local curveBox=gui:FindFirstChild("Curve")
			local open=gui:FindFirstChild("Open")
			face.mouth={part=plate.part,gui=gui,line=gui:FindFirstChild("Line"),curveBox=curveBox,curve=curveBox and curveBox:FindFirstChild("Arc"),
				open=open,tongue=open and open:FindFirstChild("Tongue"),upper=open and open:FindFirstChild("Teeth"),teeth=gui:FindFirstChild("Grit")}
		end
	end
	return face
end

-- (v2) The expression shown (nil: his own face). Held at least .45 s so a
-- quick flicker reads.
function FaceCam:express(name,now)
	now=now or os.clock()
	if self.sketched then
		-- (the one he has stays until the new one is made)
		if name==self.drawnMood then return end
		self.drawnMood=name
		task.spawn(function()
			local picture=self.sketchOf(name)
			if picture and self.drawnMood==name and self.sketch then self.sketch.ImageContent=picture end
		end)
		return
	end
	if name==nil and self.mood and now<(self.expressionUntil or 0) then return end
	if name==self.mood then return end
	self.mood=name
	self.expressionUntil=now+.45
	for _,plate in self.plates do self:draw(plate) end -- back to the real face's drawing
	if name and Face and #self.plates>0 then
		pcall(Face.set,self:copyFace(),FaceCam.MOOD[name])
	end
end

-- Every frame: the copies where the real parts are, the lens, the drawings.
function FaceCam:step(now)
	local model=self.model
	local head=model and model:FindFirstChild("Head")
	if not head and self:holding(now) then return true end
	if not head then self.view.Visible=false;self.overlay.Visible=false;return false end
	self.liveAt=now
	if self.added then self:recheck(now) end
	self.view.Visible=true;self.overlay.Visible=true
	for _,c in self.copies do
		if c.part.Parent then c.copy.CFrame=c.part.CFrame;c.copy.Transparency=c.part.Transparency end
	end
	local torso=model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	local lens,fov=FaceCam.lens(head,torso,self.turn,self.back or self.far),FaceCam.FOV
	if (self.extra or 0)>0 then lens,fov=FaceCam.higher(lens,self.extra) end
	self.lens.CFrame=lens;self.lens.FieldOfView=fov
	self.view.LightDirection=lens:VectorToWorldSpace(FaceCam.LIGHT)
	local size=self.view.AbsoluteSize
	-- (23/12, seen in Studio on a phone: the eyes on the headband, the mouth where the
	-- nose is) The fight's page is scaled to the screen (UIScale), and with it every
	-- offset in it: the drawings are laid in parts of the case, not in pixels.
	local w,h=math.max(size.X,1),math.max(size.Y,1)
	-- the manga face on the head's front, turned with it
	if self.cartoon then
		local front=head.CFrame*CFrame.new(0,0,-head.Size.Z*.5)
		local x,y,perStud,seen=FaceCam.project(lens,fov,size,front.Position)
		local toLens=(lens.Position-head.CFrame.Position)
		seen=seen and head.CFrame.LookVector:Dot(toLens.Unit)>.15
		self.cartoon.Visible=seen
		if seen then
			self.cartoon.Position=UDim2.fromScale(x/w,y/h)
			self.cartoon.Size=UDim2.fromScale(head.Size.X*perStud/w,head.Size.Y*perStud/h)
			self.cartoon.Rotation=FaceCam.roll(head,lens)
			local shape=self.mood or "none"
			if shape~=self.cartoonShape then
				self.cartoonShape=shape
				FaceCam.drawCartoon(self.cartoon,FaceCam.CARTOON[shape] or FaceCam.CARTOON.none)
			end
		end
	end
	-- (V7) the DESIGN's drawn face on the head's front, turned and narrowed with it
	if self.sketch then self.sketch.Visible=self.sketched==true and FaceCam.lay(self.sketch,head,lens,fov,size) end
	local mirror=now>=self.mirrorAt
	if mirror then self.mirrorAt=now+FaceCam.MIRROR end
	if #self.plates>0 and (self.scaledFor==nil or self.scaledFor~=size) then self.scaledFor=size;self.pageScale=FaceCam.unit(self.overlay) end
	for _,plate in self.plates do
		local part=plate.part
		local x,y,perStud,front=FaceCam.project(lens,fov,size,part.CFrame.Position)
		local shown=front and part.Parent~=nil and FaceCam.facing(part,lens)
		plate.holder.Visible=shown
		if shown then
			plate.holder.Position=UDim2.fromScale(x/w,y/h)
			plate.holder.Size=UDim2.fromScale(part.Size.X*perStud/w,part.Size.Y*perStud/h)
			plate.holder.Rotation=FaceCam.roll(part,lens)
			local k=perStud/FaceCam.per(plate.drawing)/(self.pageScale or 1)
			if mirror and not self.mood then
				local ok,same=pcall(FaceCam.mirror,plate.drawing,plate.pairs,plate.k)
				if ok and not same then self:draw(plate) end
			end
			if not plate.k or math.abs(plate.k-k)>k*.04 then plate.k=k;FaceCam.thin(plate.pairs or {},k) end
		end
	end
	return true
end

return FaceCam
