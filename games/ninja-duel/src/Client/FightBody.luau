-- (DEV 26/12, for the DESIGN's V7) One of the two, whole, in a small scene of his own over a page: the end of a fight
-- (Client/FightEnd), the duel's poster (Client/FightPoster). A copy of the body he fights with, in his clothes, put in a
-- pose by hand (Client/MenuPoses), one of our faces on his head unless he wears a mask, the lens where all of him is seen.
--   (DESIGN 26/12) inked: a line round him, a light made for a picture, twelve images a second (Client/InkBody)
--   B.new(holder,model,{moves,face,turn,z,px,near,bust,foot})   `moves`: {{"Win",.3},{"WinOn",.6}}, a pose (its name, or
--                                             itself: joint -> its turn) and when he is in it;
--                                             `face`: a drawn face; `turn`: degrees, how much of his side is seen;
--                                             `bust`: the part of him that fills the picture, from the top of his head;
--                                             `foot`: where in the picture (0..1, from its top) he begins to go out;
--                                             `lens`: function(model) -> CFrame, the page's own way to look at him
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
function B.new(holder,model,o)
	if not model or not model:FindFirstChild("HumanoidRootPart") then return nil end
	local Move=require(script.Parent.MovePreview)
	local FaceCam=require(script.Parent.FaceCam)
	local f=Move.shot(holder,model,true)
	if not f or not f.root then return nil end
	local z=o.z or 4
	local self=setmetatable({f=f,moves=o.moves,Move=Move,FaceCam=FaceCam,born=os.clock(),seen=1},B)
	f.vp.Name="Him";f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=z
	f.home=CFrame.identity
	f.cam.FieldOfView=B.FOV
	local head=f.model:FindFirstChild("Head")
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
	-- (framed as he will end)
	self:pose(99)
	local cf,size=f.model:GetBoundingBox()
	local mid=cf.Position
	if o.bust then mid,size=B.bust(mid,size,o.bust) end
	f.cam.CFrame=if o.lens then o.lens(f.model) else B.lens(mid,size,o.turn,o.near)
	local ok,ink=pcall(Ink.new,f,{px=o.px,z=z})
	if ok then self.ink=ink else warn("[FightBody] "..tostring(ink)) end
	if o.foot then
		-- (his line goes out with him)
		local function out(vp) K.make("UIGradient",vp,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(o.foot,0),NumberSequenceKeypoint.new(1,1)})}) end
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
