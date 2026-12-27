-- (DEV 26/12, for the DESIGN's V7) One of the two, whole, in a small scene of his own over a page: the end of a fight
-- (Client/FightEnd), the duel's poster (Client/FightPoster). A copy of the body he fights with, in his clothes, put in a
-- pose by hand (Client/MenuPoses), one of our faces on his head unless he wears a mask, the lens where all of him is seen.
--   (DESIGN 26/12) inked: a line round him, a light made for a picture, twelve images a second (Client/InkBody)
--   B.new(holder,model,{moves,face,turn,z,px,near,bust,foot})   `moves`: {{"Win",.3},{"WinOn",.6}}, a pose (its name, or
--                                             itself: joint -> its turn) and when he is in it;
--                                             `face`: a drawn face, false: his head is not in the picture; `turn`: degrees, how
--                                             much of his side is seen;
--                                             `bust`: the part of him that fills the picture, from the top of his head;
--                                             `foot`: where in the picture (0..1, from its top) he begins to go out;
--                                             `lens`: function(model) -> CFrame, the page's own way to look at him
--                                             (27/12) `clip`: a gesture of the catalogue (« Victory.TooEasy ») in place of `moves`:
--                                             played, held a breath, played again, `at`: where it is when it stands still (its
--                                             widest moment otherwise); `loop`: it goes round without a breath; `room`: how much of its picture's width he may take
--                                             there, seen from further back otherwise; `rise`: from its top, where he is whole (he comes
--                                             out of nothing above); `around`: how many copies make his line (Client/InkBody)
--   body:pose(t)        where he is `t` seconds after the page came (99: at rest in the last one)
--   body:show(v)        0..1, how much of him is seen
--   body:mood(face)     another of our faces
--   body:look(cf)       the lens elsewhere (he is turned round by hand), taken with his next image
--   body:gone()
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local Ink=require(script.Parent.InkBody)
local B={}
B.__index=B
B.FOV=18
-- (the DESIGN's own finding) a layered cloth takes a few frames to sit on a new body, and he is bare until then: he is
-- drawn meanwhile, which it asks for, but nothing of him can be seen
B.FRESH=.24
B.FAINT=.985
B.AGAIN=1.15 -- s he holds the end of a gesture (Client/Dressing, D.AGAIN)
-- (pure) Where the lens stands so that a body of that size, its middle there, is whole in a square picture.
-- `near`: how much closer than that (a body on one knee is small in the picture of one who stands).
function B.lens(mid:Vector3,size:Vector3,turn:number?,near:number?):CFrame
	local tan=math.tan(math.rad(B.FOV)/2)
	local d=math.max(size.X,size.Y)/2/tan+math.max(size.X,size.Z)/2
	d*=1-(near or 0)
	local a=math.rad(turn or 14)
	return CFrame.lookAt(mid+Vector3.new(-math.sin(a),.03,-math.cos(a)).Unit*d,mid)
end
-- (pure) The upper part of a body of that size: its middle, its size.
function B.bust(mid:Vector3,size:Vector3,part:number):(Vector3,Vector3)
	local tall=size.Y*part
	return Vector3.new(mid.X,mid.Y+(size.Y-tall)/2,mid.Z),Vector3.new(math.min(size.X,tall),tall,size.Z)
end
-- The corners of everything he is made of.
function B.corners(model):{Vector3}
	local out={}
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency<.9 and d.Name~="HumanoidRootPart" then
			local h=d.Size/2
			for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do table.insert(out,d.CFrame*Vector3.new(h.X*x,h.Y*y,h.Z*z)) end end end
		end
	end
	return out
end
-- (pure) The same lens where these points take `room` of its picture's width at most: beside him, further back, his ground where
-- it was and never under B.GROUND. As it was when they already do.
B.GROUND=.433 -- (of the picture, under its middle: Client/PageCast, Cast.SOLE)
function B.wide(cam:CFrame,points:{Vector3},room:number):CFrame
	local lo,hi,low,deep,n=math.huge,-math.huge,math.huge,0,0
	local half=math.tan(math.rad(B.FOV)/2)
	for _,p in points do
		local q=cam:PointToObjectSpace(p)
		local z=math.max(.5,-q.Z)
		lo=math.min(lo,q.X/z/half);hi=math.max(hi,q.X/z/half);low=math.min(low,q.Y/z);deep+=z;n+=1
	end
	if n==0 or (lo>=-room and hi<=room) then return cam end
	deep/=n
	local k=math.max(1,(hi-lo)/2/room)
	return cam*CFrame.new((lo+hi)/2*half*deep,(low-k*math.max(low,-2*B.GROUND*half))*deep,deep*(k-1))
end
function B.new(holder,model,o)
	if not model or not model:FindFirstChild("HumanoidRootPart") then return nil end
	local Move=require(script.Parent.MovePreview)
	local FaceCam=require(script.Parent.FaceCam)
	local f=Move.shot(holder,model,true)
	if not f or not f.root then return nil end
	local z=o.z or 4
	local self=setmetatable({f=f,moves=o.moves,Move=Move,FaceCam=FaceCam,born=os.clock(),seen=1},B)
	if o.clip and Move.Authored then self.clip,self.long,self.best,self.hold=o.clip,math.max(Move.Authored.length(o.clip) or 0,.1),o.at or require(script.Parent.PageActor).peak(o.clip),if o.loop then 0 else B.AGAIN end
	f.vp.Name="Him";f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=z
	f.home=CFrame.identity
	f.cam.FieldOfView=B.FOV
	local head=f.model:FindFirstChild("Head")
	if o.face==false then
		if f.overlay then f.overlay:Destroy();f.overlay=nil end
		f.plates={}
	end
	if head and o.face and not FaceCam.masked(f.model) then
		for _,d in head:GetChildren() do if d:IsA("Decal") then d:Destroy() end end
		-- (DESIGN 26/12, seen in Studio: two pairs of eyebrows) what a villager's own face is made of goes, ours takes its place
		for _,d in f.model:GetDescendants() do if d:IsA("BasePart") and d.Name:sub(1,9)=="Head_Ink_" then d:Destroy() end end
		if f.overlay then f.overlay:Destroy();f.overlay=nil end
		f.plates={}
		self.over=K.make("Frame",holder,{Name="Face",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=z+1})
		self.face=K.make("ImageLabel",self.over,{Name="Sketch",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Visible=false,ZIndex=z+1})
		self:mood(o.face)
	end
	-- (framed as he will end; in a gesture, as he stands before it; in one that goes round, his guard, as he is in it)
	local first=if self.clip and o.lens and not o.loop then o.lens(f.model) else nil
	self:pose(99)
	local cf,size=f.model:GetBoundingBox()
	local mid=cf.Position
	if o.bust then mid,size=B.bust(mid,size,o.bust) end
	f.cam.CFrame=first or (if o.lens then o.lens(f.model) else B.lens(mid,size,o.turn,o.near))
	if o.room then f.cam.CFrame=B.wide(f.cam.CFrame,B.corners(f.model),o.room) end
	local ok,ink=pcall(Ink.new,f,{px=o.px,z=z,around=o.around})
	if ok then self.ink=ink else warn("[FightBody] "..tostring(ink)) end
	if o.foot or o.rise then
		-- (his line goes out with him)
		local keys={}
		if o.rise then table.insert(keys,NumberSequenceKeypoint.new(0,1));table.insert(keys,NumberSequenceKeypoint.new(o.rise,0)) else table.insert(keys,NumberSequenceKeypoint.new(0,0)) end
		if o.foot then table.insert(keys,NumberSequenceKeypoint.new(o.foot,0));table.insert(keys,NumberSequenceKeypoint.new(1,1)) else table.insert(keys,NumberSequenceKeypoint.new(1,0)) end
		local function out(vp) K.make("UIGradient",vp,{Rotation=90,Transparency=NumberSequence.new(keys)}) end
		out(f.vp)
		if ok then for _,l in ink.lines do out(l.vp) end end
	end
	self:show(1)
	return self
end
-- Another of our faces.
function B:mood(name:string)
	local im=self.face
	if not im or self.moodIs==name then return end
	self.moodIs=name
	task.spawn(function() local p=I.picture("face_"..name);if p and im.Parent and self.moodIs==name then im.ImageContent=p end end)
end
function B:pose(t:number)
	local f=self.f
	-- (drawn by twelve images a second: between two of them he holds)
	local now=os.clock()
	if self.ink then
		if not Ink.due(self.drawn or 0,now) then self:fade();return end
		self.drawn=now
	end
	if self.sight then
		f.cam.CFrame=self.sight
		if self.ink then f.vp.LightDirection=self.sight:VectorToWorldSpace(Ink.FROM) end
		self.sight=nil
	end
	if self.clip then
		-- (`Move.pose` lays his face too, when it is his own)
		self.Move.pose(f,self.clip,if t>=90 then self.best else math.min(t%(self.long+self.hold),self.long))
		self:drawn_()
		return
	end
	local Poses=require(script.Parent.MenuPoses)
	local Actor=require(script.Parent.PageActor)
	local a,b,u=Actor.between(self.moves,t)
	-- (a pose by its name, or the pose itself: joint -> its turn)
	local function of(p) return if type(p)=="table" then p else Poses[p] end
	local pa,pb=a and of(a) or {},of(b)
	local T={}
	for name,cf in pb do T[name]=if u<1 then (pa[name] or CFrame.identity):Lerp(cf,u) else cf end
	if t>.9 and t<90 then Actor.breathe(T,os.clock()) end
	Ink.shrug(T)
	self.Move.place(f,T)
	self:drawn_()
end
-- His body has moved: the line, the face and what is seen of them follow.
function B:drawn_()
	local f=self.f
	if self.ink then self.ink:follow() end
	if self.face then self.face.Visible=self.FaceCam.lay(self.face,f.model:FindFirstChild("Head"),f.cam.CFrame,B.FOV,f.vp.AbsoluteSize) end
	self:fade()
end
function B:look(cf:CFrame) self.sight=cf end
function B:show(v:number) self.seen=v;self:fade() end
function B:fade()
	local f=self.f
	local faint=1-self.seen
	if os.clock()-self.born<B.FRESH then faint=math.max(faint,B.FAINT) end
	f.vp.ImageTransparency=faint
	if self.ink then self.ink:fade(faint) end
	if self.face then self.face.ImageTransparency=if faint>=B.FAINT then 1 else faint end
	if f.overlay then f.overlay.Visible=faint<.5 end
end
function B:gone()
	pcall(function() self.f.vp:Destroy();if self.f.overlay then self.f.overlay:Destroy() end end)
	if self.ink then self.ink:gone() end
	if self.over then self.over:Destroy() end
end
return B
