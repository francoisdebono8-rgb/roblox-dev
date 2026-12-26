-- (DESIGN 25/12, audit UI: 8B) His own ninja on a page's set (Client/Dressing, Client/Dojo):
-- a copy of his body, dressed as asked, that plays the ANIMATEUR's gestures. Its parts are
-- put by its joints (Client/MovePreview: Motor6D or AnimationConstraint, no physics).
--   Actor.new(parent,home)         `home`: where he stands (a CFrame, his root's floor)
--   actor:dress(ids,paint,done)    a new copy in these clothes; the one shown stays until ready
--   actor:take(model)              someone else of the village instead, dressed as he is there
--   actor:play(clips,again)        the gesture once, then its last pose held; another one takes
--                                  it from the pose he is in (BLEND)
--   actor:still()                  back to rest
--   actor:settle()                 his weight goes from one leg to the other, once (Client/PagePoses)
--   actor:sleeve()                 he pulls his sleeve straight, once (.45 s; same poses)
--   actor.stance=true              he rests in his stance (a page's set), not at attention
--   actor.jointed=true             his joints stay alive (Motor6D turns, his root held): his sleeves and
--                                  his trousers are the game's own, one cloth that bends
--                                  (Client/OutfitDress.skin), not two pieces that part at the elbow
--   actor:pose({{"Guard",.2},…})   a list of poses and when he is in each (s); A.extend adds poses
--   actor.ground=true              his soles stay on the floor in any of them; actor.breath=true: he
--                                  breathes in the last one
--   actor:face(mood)               one of the drawn faces (Client/InkPictures), nil: his own
--   actor:step()                   every frame while the page is open
--   actor:peak(clip)               the moment of a clip that says it best (the stills)
local Players=game:GetService("Players")
local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)
local Preview=require(script.Parent.StylePreview)
local Move=require(script.Parent.MovePreview)
local Authored=Move.Authored
local okPoses,Poses=pcall(function() return require(script.Parent.PagePoses) end)
if not okPoses then Poses=nil end
local A={}
A.__index=A
A.BLEND=.12
A.HEIGHT=3
A.CUT=.8 -- how long a cloth being cut to him is waited for (s)
-- the gestures of the room: a pose and when he is in it (s), the last one his stance
A.SETTLE={{"A",0},{"B",.46}}
A.SLEEVE={{"Grip",.17},{"Tug",.30},{"B",.47}}
-- (pure) Where a list of poses is at `t`: the two around it and how far between them, eased.
function A.between(moves,t)
	local before,at0=nil,0
	for _,m in moves do
		if t<m[2] then
			local u=(t-at0)/math.max(m[2]-at0,1e-3)
			return before,m[1],u*u*(3-2*u)
		end
		before,at0=m[1],m[2]
	end
	return before,before,1
end
function A.extend(poses) if Poses then for name,p in poses do Poses[name]=p end end end
function A.new(parent,home)
	return setmetatable({parent=parent,home=home,angle=18,serial=0,last={}},A)
end
-- The height of his lowest sole.
function A.sole(model)
	local low=math.huge
	for _,name in {"LeftFoot","RightFoot"} do
		local p=model:FindFirstChild(name)
		if p and p:IsA("BasePart") then
			local c=p.CFrame;local h=p.Size/2
			low=math.min(low,c.Position.Y-math.abs(c.RightVector.Y)*h.X-math.abs(c.UpVector.Y)*h.Y-math.abs(c.LookVector.Y)*h.Z)
		end
	end
	return low
end
function A:frameOf(model)
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	-- (read in Studio, 26/12: the menu threw the player three studs aside each time it opened. A Humanoid
	-- gives its limbs their collisions back at every step: this one thinks no more)
	local hum=model:FindFirstChildOfClass("Humanoid")
	if hum then hum.EvaluateStateMachine=false end
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored=true;d.CanCollide=false;d.CanQuery=false;d.CanTouch=false end
	end
	local f={model=model,root=root,home=CFrame.identity,order=Move.links(model)}
	-- (seen in the workshop: an avatar with long legs stood three quarters of a stud in the
	-- floor) where his soles are, from his root, as he rests
	Move.place(f,self:rest())
	local low=A.sole(model)
	self.height=if low<math.huge then math.clamp(-low,1.5,7) else A.HEIGHT
	f.home=self:stand()
	if self.jointed then self:alive(f) end
	return f
end
-- His joints alive again: what bends on him follows them (seen in the workshop: put part by part, the
-- engine left every sleeve in its rest pose).
function A:alive(f)
	local model=f.model
	f.joints={}
	for _,j in model:GetDescendants() do if j:IsA("BallSocketConstraint") or j:IsA("NoCollisionConstraint") then j:Destroy() end end
	for _,j in model:GetDescendants() do
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			local k=Instance.new("Motor6D")
			k.Name=j.Name;k.Part0=j.Attachment0.Parent;k.Part1=j.Attachment1.Parent;k.C0=j.Attachment0.CFrame;k.C1=j.Attachment1.CFrame
			j:Destroy();k.Parent=k.Part1;f.joints[k.Name]=k
		elseif j:IsA("Motor6D") then f.joints[j.Name]=j end
	end
	local hum=model:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand=true;hum.EvaluateStateMachine=false;hum.RequiresNeck=false;hum.BreakJointsOnDeath=false end
	for _,p in model:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored=p==f.root;p.Massless=p~=f.root;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false end
	end
end
-- In this pose: by his joints when they live, else part by part.
function A:put(f,T)
	if not f.joints then Move.place(f,T);return end
	for name,k in f.joints do
		local t=T[name] or CFrame.identity
		if k.Transform~=t then k.Transform=t end
	end
	if f.root.CFrame~=f.home then f.root.CFrame=f.home end
end
function A:stand() return self.home*CFrame.new(0,self.height or A.HEIGHT,0)*CFrame.Angles(0,math.rad(self.angle),0) end
function A:dress(ids,paint,done)
	local copy=Preview.copy(Players.LocalPlayer.Character)
	if not copy then return false end
	self.serial+=1
	local mine=self.serial
	pcall(function() copy:PivotTo(self.home*CFrame.new(0,-300,0)) end)
	copy.Name="PageNinja";copy.Parent=self.parent
	-- (a whole mask, the fox's, the cat's: what he feels stays under it)
	local masked=false
	for _,id in ids do local it=Shop.item(id);if it and it.slot=="mask" and it.colors and it.colors.Mask then masked=true end end
	local styled=false
	for _,id in ids do local it=Shop.item(id);if it and it.slot=="hair" then styled=true end end
	pcall(Preview.hair,copy,styled,paint)
	local okL,layered=pcall(Preview.layered,copy,ids,Preview.published)
	local finished=false
	local function enter()
		if finished then return end
		finished=true
		if self.serial~=mine or not self.parent.Parent then copy:Destroy();return end
		local f=self:frameOf(copy)
		if not f then copy:Destroy();return end
		local old=self.frame
		self.frame=f;self.model=copy;self.masked=masked
		self:step()
		-- (seen on film, 26/12: his legs bare for a fifth of a second, and no face for a frame) Roblox cuts
		-- layered clothes to a new body a few frames after it is seen: the one he was stays over it until then
		self:left()
		if old then self.leaving={frame=old,plate=self.plate,till=os.clock()+A.FRESH};self.plate=nil end
		if self.mood then self:face(self.mood) end
		if done then done(copy) end
	end
	if #ids==0 then enter();return true end
	local holder=Instance.new("Model")
	holder.Name="NinjaOutfit";holder:SetAttribute("NinjaOutfit",table.concat(ids,","));holder:SetAttribute("NinjaPreview",true);if self.jointed then holder:SetAttribute("NinjaAlive",true) end
	if okL and #layered>0 then holder:SetAttribute("NinjaLayered",table.concat(layered,",")) end
	if typeof(paint)=="Color3" then holder:SetAttribute("NinjaHairPaint",paint) end
	-- (seen in the workshop: dressed twice, by the page and by the street's own watch) he is dressed here
	pcall(function() require(script.Parent.OutfitDress).dressed[holder]=true end)
	holder.Parent=copy
	task.spawn(function()
		pcall(function() require(script.Parent.OutfitDress).wear(holder) end)
		-- (seen on film: a belt half inside the trousers, then in its place a quarter of a second
		-- later) he comes once every piece is cut to him
		local cloth=copy:FindFirstChild("NinjaOutfitMesh")
		local t0=os.clock()
		while self.stance and cloth and (cloth:GetAttribute("Settled")~=true or (self.jointed and cloth:GetAttribute("Skinned")==nil)) and self.serial==mine and os.clock()-t0<(if self.jointed then A.CUT*2 else A.CUT) do task.wait() end
		enter()
	end)
	task.delay(Preview.PATIENCE,enter)
	return true
end
-- (DEV 26/12, Client/TalkLens) Someone else of the village instead of him, dressed as he is there: a copy of `model` that stands
-- at `home` and is posed like him. Nothing of the village's own comes with it (its watchers, its prompt, its voice).
A.LEFT_OUT={"Script","LocalScript","ModuleScript","Sound","BillboardGui","ProximityPrompt","ParticleEmitter","Highlight"}
function A:take(model):boolean
	local was=model.Archivable
	model.Archivable=true
	local ok,copy=pcall(function() return model:Clone() end)
	model.Archivable=was
	if not ok or not copy or not copy:FindFirstChild("HumanoidRootPart") then return false end
	copy.Name="Speaker"
	local CS=game:GetService("CollectionService")
	for _,d in copy:GetDescendants() do
		if table.find(A.LEFT_OUT,d.ClassName) then d:Destroy() else for _,tag in CS:GetTags(d) do CS:RemoveTag(d,tag) end end
	end
	for _,tag in CS:GetTags(copy) do CS:RemoveTag(copy,tag) end
	for name in copy:GetAttributes() do copy:SetAttribute(name,nil) end
	local hum=copy:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
	pcall(function() copy:PivotTo(self.home*CFrame.new(0,3,0)) end)
	copy.Parent=self.parent
	local f=self:frameOf(copy)
	if not f then copy:Destroy();return false end
	self.frame,self.model=f,copy
	self:step()
	return true
end
-- (pure) Where a list of clips is at `t`: the clip and its time, the last held; and whether it is over.
function A.at(clips,length,t)
	for i,name in clips do
		local l=math.max(length(name) or 0,.05)
		if t<l then return name,t,false end
		if i==#clips then return name,l,true end
		t-=l
	end
	return nil,0,true
end
-- (pure) How far a pose is from standing: the sum of its joints' turns.
function A.reach(pose)
	local n=0
	for name,cf in pose or {} do
		local _,angle=cf:ToAxisAngle()
		n+=math.abs(angle)*(if name=="Waist" or name=="Root" then 2 else 1)
	end
	return n
end
function A.peak(clip)
	if not (Authored and Authored.has(clip)) then return 0 end
	local l=Authored.length(clip)
	local best,at=-1,l*.5
	for i=1,11 do
		local t=l*i/12
		local r=A.reach(Authored.sample(clip,t))
		if r>best+.02 then best,at=r,t end
	end
	return at
end
function A:play(clips)
	local list={}
	for _,c in clips or {} do if Authored and Authored.has(c) then table.insert(list,c) end end
	self.from=self.last;self.at0=os.clock()
	self.clips=if #list>0 then list else nil;self.moves=nil
	return #list>0
end
function A:still() self.from=self.last;self.at0=os.clock();self.clips=nil;self.moves=nil end
-- His resting pose, joint by joint.
function A:rest() return if self.stance and Poses then table.clone(Poses.B) else {} end
function A:pose(moves)
	if not Poses then return end
	self.from=self.last;self.at0=os.clock();self.clips=nil;self.moves=moves
end
function A:settle(instant) self:pose(if instant then nil else A.SETTLE);if instant then self.last={};self.from=nil else self.from=nil end end
function A:sleeve() self:pose(A.SLEEVE) end
function A:playing()
	if not self.clips then return false end
	local _,_,over=A.at(self.clips,Authored.length,os.clock()-self.at0)
	return not over
end
-- He breathes: his chest and his head, a little, never twice the same.
function A.breathe(T,t)
	local b=math.sin(t*1.9)+.3*math.sin(t*.73)
	T.Waist=(T.Waist or CFrame.identity)*CFrame.Angles(math.rad(1.1*b),math.rad(.5*math.sin(t*.61)),0)
	T.Neck=(T.Neck or CFrame.identity)*CFrame.Angles(math.rad(-.8*b),math.rad(1.4*math.sin(t*.47)),0)
end
-- His lowest sole on the floor, whatever he does with his knees.
function A:grounded(f,T)
	if not self.ground then return end
	local off=self.home.Position.Y-A.sole(f.model)
	if math.abs(off)>.015 and math.abs(off)<3 then f.home+=Vector3.new(0,off,0);if f.joints then self:put(f,T) else Move.place(f,T) end end
end
A.MOODS={joy={LeftLipCornerPuller=1,RightLipCornerPuller=1,JawDrop=.45},focus={LeftBrowLowerer=1,RightBrowLowerer=1,LipPresser=.6},shut={LeftEyeClosed=1,RightEyeClosed=1},look={EyesLookDown=.6},look_far={EyesLookLeft=.6},wow={JawDrop=.8,LeftInnerBrowRaiser=1,RightInnerBrowRaiser=1},calm={}}
-- (26/12, seen in Studio: a head can carry FaceControls that move nothing, beside the drawn face that is
-- seen; and a picture made in memory does not show through its Decal) The mood is drawn on a plate laid
-- on the front of his head, his own face put aside the while.
A.PLATE=.93 -- the plate's side, of the head's width
function A:face(mood)
	self.mood=mood
	local head=self.model and self.model:FindFirstChild("Head")
	if not head then return end
	local decal=head:FindFirstChildOfClass("Decal")
	if not decal then
		local controls=head:FindFirstChildWhichIsA("FaceControls")
		local to=A.MOODS[mood or "calm"] or {}
		if controls then for _,all in A.MOODS do for k in all do pcall(function() (controls::any)[k]=to[k] or 0 end) end end end
		return
	end
	local plate=self.plate
	if plate and plate.head~=head then plate.part:Destroy();plate=nil;self.plate=nil end
	if not mood or self.masked then
		if plate then plate.part.Parent=nil end
		decal.Transparency=0
		return
	end
	task.spawn(function()
		local picture=require(script.Parent.Ink).picture("face_"..mood)
		if not picture or self.mood~=mood or self.masked or not decal.Parent then return end
		local q=self.plate
		if not q then
			local side=head.Size.X*A.PLATE
			local part=Instance.new("Part")
			part.Name="FacePlate";part.Size=Vector3.new(side,side,.02);part.Transparency=1;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
			local gui=Instance.new("SurfaceGui")
			gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.CanvasSize=Vector2.new(256,256);gui.LightInfluence=1;gui.Brightness=1;gui.ResetOnSpawn=false;gui.Parent=part
			local im=Instance.new("ImageLabel")
			im.BackgroundTransparency=1;im.Size=UDim2.fromScale(1,1);im.Parent=gui
			q={part=part,im=im,head=head};self.plate=q
		end
		if q.mood==mood then decal.Transparency=1;self:lay();q.part.Parent=self.model;return end
		-- (seen on film: no face for a frame at each change of mood) the new face is laid over the one he
		-- has, which goes once the new one is drawn
		local was=q.im
		if q.mood then
			local im=was:Clone()
			im.ZIndex=was.ZIndex+1;im.ImageContent=picture;im.Parent=was.Parent
			q.im=im
			task.delay(.1,function() was:Destroy() end)
		else was.ImageContent=picture end
		q.mood=mood
		decal.Transparency=1
		self:lay()
		q.part.Parent=self.model
	end)
end
-- The plate where his head is.
function A:lay()
	local q=self.plate
	if q and q.head.Parent then q.part.CFrame=q.head.CFrame*CFrame.new(0,0,-q.head.Size.Z/2+.004) end
end
-- One frame of him: his pose, then what is laid on him.
A.FRESH=.22
function A:step()
	self:step_()
	if self.plate and self.mood then self:lay() end
	local was,f=self.leaving,self.frame
	if not was then return end
	if not f or os.clock()>was.till or was.frame.model.Parent==nil then self:left();return end
	was.frame.home=f.home
	self:put(was.frame,self.last or {})
	local q=was.plate
	if q and q.head.Parent then q.part.CFrame=q.head.CFrame*CFrame.new(0,0,-q.head.Size.Z/2+.004) end
end
-- The one he was goes.
function A:left()
	local was=self.leaving
	self.leaving=nil
	if was then was.frame.model:Destroy() end
end
function A:step_()
	local f=self.frame
	if not f then return end
	-- (turned to the side a gesture is best seen from; a hand on him takes over)
	if self.want then
		local off=(self.want-self.angle+180)%360-180
		self.angle+=off*.18
		if math.abs(off)<.5 then self.want=nil end
	end
	f.home=self:stand()
	local t=os.clock()-(self.at0 or 0)
	local T={}
	if self.clips then
		local clip,ct=A.at(self.clips,Authored.length,t)
		for name,cf in Authored.sample(clip,ct) or {} do
			T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation+Vector3.new(0,math.clamp(cf.Y,-1.6,2.4),0) else cf
		end
	end
	if not self.clips and self.stance and Poses then
		if self.moves then
			local a,b,u=A.between(self.moves,t)
			local pa,pb=a and Poses[a] or self.from,Poses[b]
			if pa and u<1 then for name,cf in pb do T[name]=(pa[name] or CFrame.identity):Lerp(cf,u) end else for name,cf in pb do T[name]=cf end end
			if self.breath then A.breathe(T,os.clock()) end
			-- (the first pose is reached from the one he was in: no second blend over it)
			if a==nil and t<self.moves[1][2] then self.last=T;self:put(f,T);self:grounded(f,T);return end
		else for name,cf in Poses.B do T[name]=cf end;if self.breath then A.breathe(T,os.clock()) end end
	end
	local w=math.clamp(t/(if self.clips then A.BLEND else A.BLEND*1.6),0,1)
	if self.moves then w=1 end
	if w<1 and self.from then
		local out={}
		for name,cf in self.from do out[name]=cf:Lerp(T[name] or CFrame.identity,w) end
		for name,cf in T do if not out[name] then out[name]=CFrame.identity:Lerp(cf,w) end end
		T=out
	end
	self.last=T
	if self.ground and self.moves then self:put(f,T);self:grounded(f,T);return end
	if f.joints and self.stance and self.clips then
		-- (where his soles are in this pose, from his root, as the last frame drew it)
		local rel=A.sole(f.model)-f.root.Position.Y
		local under=self.home.Position.Y-(f.home.Position.Y+rel)
		if under>.02 and under<2.5 then f.home+=Vector3.new(0,under,0) end
		self:put(f,T)
		return
	end
	self:put(f,T)
	-- (seen in the workshop: a victory pose put his front foot through the board) the clips are
	-- made on standard legs: his soles stay above the floor
	if self.stance and self.clips then
		local under=self.home.Position.Y-A.sole(f.model)
		if under>.02 and under<2.5 then f.home+=Vector3.new(0,under,0);Move.place(f,T) end
	end
end
function A:gone()
	self.serial+=1
	self:left()
	if self.frame then self.frame.model:Destroy() end
	self.frame=nil;self.model=nil;self.clips=nil;self.last={}
end
return A
