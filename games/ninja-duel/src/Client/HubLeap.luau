-- The chakra leap in Konoha (DEV, 19/12, passe commune 5, DEC-057, JOUEUR-007;
-- François: « le jeu en lui même, je le trouve encore faible au niveau du
-- village des déplacements en son sein » ; his references: Ninja Time, every
-- Roblox Naruto game). Shindo Life's tree jump, Shinto's tree-to-tree leap:
-- the jump held, the leap's target shows where he looks (a roof, a tree's
-- top); released, he flies there in one arc and lands on it, ready for the
-- next. From roof to roof across a street, from tree to tree through the
-- forest, without touching the ground.
--
--   * hold the jump (Space, the pad's A, the touch jump button) for HOLD
--     seconds: the mark on the target turns from pale to chakra blue; a tap
--     is the jump and the second jump as before;
--   * the targets: the top of every building (its roof, where the ray finds
--     it) and the top of every tree (Server/Hub: its Perch, NinjaPerch), in
--     REACH studs flat, CONE degrees of where the camera looks, at most UP
--     higher, never on the other side of the village's edge (the forest, the
--     village, the plain: Shared/HubMap);
--   * released ready with a target: the flight, the body carried on the arc
--     (the stick does not steer it), stopped by anything solid on the way;
--     the landing is the roll (moving) or the crouch (on a tree's top).
-- One leap per time off the ground: landing gives it back.
-- Client/HubMove steps it with the walk; Client/HubBody plays the flight.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)

local Leap={}
Leap.__index=Leap
Leap.HOLD=.35          -- the jump held this long: the leap is ready
Leap.SHOW=.12          -- held this long: the mark shows (a tap shows nothing)
-- (19/12, François: « le monde est petit ») the village 1.5 times bigger
-- (HubMap.Grow): the leap reaches as much further, its pace the root of it
local G=HubMap.Grow or 1
local R=math.sqrt(G)
Leap.REACH=46*G        -- flat studs to the target, at most
Leap.NEAR=7            -- and at least
Leap.UP=34*G           -- at most this much higher (three storeys of the plan, scaled)
Leap.DOWN=44*G         -- at most this much lower
Leap.CONE=30           -- degrees off where he looks (flat)
Leap.INSET=2.5         -- a roof's target this far inside its edges
Leap.ASSIST=6*R        -- a roof the aim passes this close by still counts
Leap.TIME={.42,math.min(1,.85*R)} -- the flight's shortest and longest (seconds): a second at most
Leap.PACE=95*R         -- the flight's time grows by its length over PACE
Leap.CARRY=16*R        -- landing on a roof: the run kept (studs/s)
Leap.ROOF_BELOW=14*G   -- a roof's surface found this far under its box's top...
-- (19/12, audit F5: the ridge of a small house stands 6.8 over its box: its
-- roof was refused) ...or this far above: else not a roof (a court, a void)
Leap.ROOF_ABOVE=8*G
-- (19/12, audit F5) the body as the flight sweeps it: a box this wide, from
-- the feet (`lift` under the root) to the head (HEAD over it)
Leap.BODY_W=2
Leap.HEAD=2.4
Leap.REFRESH=20        -- the targets looked for again after this long (streaming)
Leap.MARK_SIZE=4.2

-- (21/12) His leap in the air is `arc`, not `flight`: Leap.flight is the
-- function above, and a field of that name left nil gave the function back.
-- Every frame of the leap stopped there, silently (HubMove's pcall): the
-- chakra leap never left the ground in the game.
function Leap.new()
	return setmetatable({heldAt=nil,used=false,arc=nil,target=nil,perches=nil,collectedAt=-math.huge,mark=nil},Leap)
end

-- ------------------------------------------------------------------ pure
-- (pure) Which side of the village's edges a point is on: the forest, the
-- village, the plain. A leap never crosses an edge (the gate is the way in).
function Leap.zone(at)
	local rel=at-HubMap.Origin
	if HubMap.inForest and HubMap.inForest(rel) then return "forest" end
	if HubMap.inside and HubMap.inside(rel) then return "village" end
	return "out"
end

-- (pure) A roof's target for someone at `from` looking `aim` (flat unit):
-- the first point of the aim's line inside the roof (INSET from its edges),
-- else the roof's point nearest that line when it passes within ASSIST.
-- `roof`: {at = its top's centre, right, back (flat units), hx, hz}.
function Leap.roofPoint(roof,from,aim)
	local d=from-roof.at
	local px,pz=d:Dot(roof.right),d:Dot(roof.back)
	local dx,dz=aim:Dot(roof.right),aim:Dot(roof.back)
	local ix,iz=roof.hx-Leap.INSET,roof.hz-Leap.INSET
	if ix<=0 or iz<=0 then ix,iz=roof.hx*.5,roof.hz*.5 end
	-- standing on it: not a target
	if math.abs(px)<=roof.hx+1 and math.abs(pz)<=roof.hz+1 and from.Y>=roof.at.Y-3 then return nil end
	-- the aim's line into the roof (the slabs of its two axes)
	local lo,hi=Leap.NEAR,Leap.REACH
	for _,axis in {{px,dx,ix},{pz,dz,iz}} do
		local p0,d0,half=axis[1],axis[2],axis[3]
		if math.abs(d0)<1e-6 then
			if math.abs(p0)>half then lo,hi=1,0 end
		else
			local a,b=(-half-p0)/d0,(half-p0)/d0
			lo,hi=math.max(lo,math.min(a,b)),math.min(hi,math.max(a,b))
		end
	end
	if lo<=hi then return roof.at+roof.right*(px+dx*lo)+roof.back*(pz+dz*lo) end
	-- passing by: its point nearest the line
	local bx,bz,bestGap=nil,nil,math.huge
	local t=Leap.NEAR
	while t<=Leap.REACH do
		local qx,qz=px+dx*t,pz+dz*t
		local cx,cz=math.clamp(qx,-ix,ix),math.clamp(qz,-iz,iz)
		local gap=math.sqrt((qx-cx)^2+(qz-cz)^2)
		if gap<1e-6 then bx,bz,bestGap=cx,cz,0;break end
		if gap<bestGap then bx,bz,bestGap=cx,cz,gap end
		t+=2
	end
	if not bx or bestGap>Leap.ASSIST then return nil end
	return roof.at+roof.right*bx+roof.back*bz
end

-- (pure) The targets in reach of `from` looking `aim`, best first: `points`
-- ({at, kind}) scored by how far off the aim they are (degrees), then how
-- far (a quarter of a degree a stud).
function Leap.rank(points,from,aim)
	local flatAim=Vector3.new(aim.X,0,aim.Z)
	if flatAim.Magnitude<.05 then return {} end
	flatAim=flatAim.Unit
	local cos=math.cos(math.rad(Leap.CONE))
	local zone=Leap.zone(from)
	local out={}
	for _,p in points do
		local d=p.at-from
		local flat=Vector3.new(d.X,0,d.Z)
		local m=flat.Magnitude
		if m>=Leap.NEAR and m<=Leap.REACH and d.Y<=Leap.UP and d.Y>=-Leap.DOWN then
			local c=flat.Unit:Dot(flatAim)
			if c>=cos and Leap.zone(p.at)==zone then
				table.insert(out,{at=p.at,kind=p.kind,part=p.part,score=math.deg(math.acos(math.clamp(c,-1,1)))+m*.25})
			end
		end
	end
	table.sort(out,function(a,b) return a.score<b.score end)
	return out
end

-- (pure) The candidates of a frame: every tree's top, and every roof's
-- point along the aim (Leap.roofPoint).
function Leap.candidates(perches,from,aim)
	local flatAim=Vector3.new(aim.X,0,aim.Z)
	if flatAim.Magnitude<.05 then return {} end
	flatAim=flatAim.Unit
	local out={}
	for _,p in perches do
		if p.kind=="roof" then
			local at=Leap.roofPoint(p,from,flatAim)
			if at then table.insert(out,{at=at,kind="roof",part=p.part,roof=p}) end
		else
			table.insert(out,p)
		end
	end
	return out
end

-- (pure) The flight from `from` to `to` under gravity `g`: its start
-- velocity and its time (longer as it is longer, between TIME's two).
function Leap.flight(from,to,g)
	local d=to-from
	local time=math.clamp(.28+d.Magnitude/Leap.PACE,Leap.TIME[1],Leap.TIME[2])
	local v0=d/time+Vector3.new(0,.5*g*time,0)
	return v0,time
end
-- (pure) Where the flight is after `t` seconds, and its velocity there.
function Leap.along(from,v0,g,t)
	return from+v0*t+Vector3.new(0,-.5*g*t*t,0),v0+Vector3.new(0,-g*t,0)
end

-- ------------------------------------------------------------ the village
-- The targets in the village's folder (NinjaDuelHub): every building's box
-- (a Model with its Walls: the top of it), every tree's top (NinjaPerch).
-- The village's own wall (NinjaNoClimb) is not one.
function Leap.collect(folder)
	local out={}
	if not folder then return out end
	for _,d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("NinjaPerch")~=nil then
				table.insert(out,{kind="tree",at=d.CFrame.Position+Vector3.new(0,d.Size.Y/2,0),part=d})
			elseif ((d.Name=="Walls" and d.Parent and d.Parent:IsA("Model")) or d:GetAttribute("NinjaRoof")==true) and d:GetAttribute("NinjaNoClimb")~=true then
				-- (22/12) NinjaRoof: a house of the ANIMATEUR's KK1 village (its invisible box, Server/District)
				local cf=d.CFrame
				local right=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z)
				local back=Vector3.new(-cf.LookVector.X,0,-cf.LookVector.Z)
				if right.Magnitude>.5 and back.Magnitude>.5 then
					table.insert(out,{kind="roof",at=cf.Position+Vector3.new(0,d.Size.Y/2,0),right=right.Unit,back=back.Unit,hx=d.Size.X/2,hz=d.Size.Z/2,part=d})
				end
			end
		end
	end
	return out
end

local params
local function rays(character)
	if not params then
		params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
		pcall(function() params.RespectCanCollide=true end)
	end
	local ignore={character}
	if workspace.CurrentCamera then table.insert(ignore,workspace.CurrentCamera) end
	params.FilterDescendantsInstances=ignore
	return params
end
-- The surface under a target (a roof's slope, a tree's top), or nil.
function Leap.surface(character,c)
	local p=rays(character)
	local top=c.at.Y
	local hit=workspace:Raycast(c.at+Vector3.new(0,Leap.ROOF_ABOVE+2,0),Vector3.new(0,-(Leap.ROOF_ABOVE+Leap.ROOF_BELOW+4),0),p)
	if not hit or hit.Normal.Y<.55 then return nil end
	local y=hit.Position.Y
	if y>top+Leap.ROOF_ABOVE or y<top-Leap.ROOF_BELOW then return nil end
	-- someone's body there is not a roof
	local model=hit.Instance:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return nil end
	return hit.Position
end
-- (pure, 19/12, audit F5) What the body's box met on its flight means: a
-- surface facing up met coming down ("land" there, the feet on it), else
-- something in the way ("stop": he falls from there). `vy`: his speed up.
function Leap.contact(hit,vy)
	if not hit then return nil end
	if hit.Normal.Y>=.55 and vy<=0 then return "land" end
	return "stop"
end
-- (pure) The body's box for a root at `at`, its feet `lift` under it: centre, size.
function Leap.box(at,lift)
	local bottom,top=at.Y-lift+.3,at.Y+Leap.HEAD
	return Vector3.new(at.X,(bottom+top)/2,at.Z),Vector3.new(Leap.BODY_W,top-bottom,Leap.BODY_W)
end
-- The body's box swept from the root `at` along `delta` (a ray from the centre
-- where shape casts are missing).
function Leap.sweep(character,at,lift,delta)
	local p=rays(character)
	local centre,size=Leap.box(at,lift)
	local ok,hit=pcall(function() return workspace:Blockcast(CFrame.new(centre),size,delta,p) end)
	if ok then return hit end
	return workspace:Raycast(at,delta,p)
end
-- (19/12, audit F5) Where he stands on landing: the feet on the surface under
-- `to` (swept down from over it), or nil when his box there would be inside
-- something (a wall, a chimney): then he is left to fall.
function Leap.standAt(character,to,lift)
	local from=to+Vector3.new(0,lift+2,0)
	local hit=Leap.sweep(character,from,lift,Vector3.new(0,-6,0))
	local stand=if hit and hit.Normal.Y>=.55 then Vector3.new(to.X,from.Y-hit.Distance,to.Z) else to+Vector3.new(0,lift,0)
	local centre,size=Leap.box(stand,lift)
	local ok,parts=pcall(function() return workspace:GetPartBoundsInBox(CFrame.new(centre+Vector3.new(0,.2,0)),size-Vector3.new(.4,.6,.4),Leap.overlap(character)) end)
	if ok and type(parts)=="table" then
		for _,part in parts do if part.CanCollide then return nil end end
	end
	return stand
end
local overlap=nil
function Leap.overlap(character)
	if not overlap then
		overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude
		pcall(function() overlap.RespectCanCollide=true end)
	end
	local ignore={character}
	if workspace.CurrentCamera then table.insert(ignore,workspace.CurrentCamera) end
	overlap.FilterDescendantsInstances=ignore
	return overlap
end
-- Whether the arc from `from` to `to` is clear (a few chords along it).
function Leap.clear(character,from,to,g)
	local p=rays(character)
	local v0,time=Leap.flight(from,to,g)
	local last=from
	for k=1,5 do
		local at=Leap.along(from,v0,g,time*k/5)
		if k==5 then at=to+Vector3.new(0,1.5,0) end
		local hit=workspace:Raycast(last,at-last,p)
		if hit and (hit.Position-to).Magnitude>3 then return false end
		last=at
	end
	return true
end

-- The best target of this frame (the first of the best few that has a
-- surface and a clear arc), or nil.
function Leap:pick(character,root,aim,g)
	local folder=workspace:FindFirstChild("NinjaDuelHub")
	local now=os.clock()
	if not self.perches or (now-self.collectedAt>Leap.REFRESH and not self.heldAt) then
		self.perches=Leap.collect(folder);self.collectedAt=now
	end
	local from=root.Position
	local ranked=Leap.rank(Leap.candidates(self.perches,from,aim),from,aim)
	for k=1,math.min(3,#ranked) do
		local c=ranked[k]
		local at=Leap.surface(character,c)
		if at and Leap.clear(character,from,at+Vector3.new(0,self.lift or 3,0),g) then
			return {at=at,kind=c.kind,part=c.part}
		end
	end
	return nil
end

-- The mark on the target (this screen only, under the camera).
-- (DESIGN 19/12, passe 5) drawn by Client/InkMarks: an ink ring closing in
-- while the jump is held (`progress`, held over HOLD), his chakra once ready;
-- the plain disc below only if InkMarks cannot load.
local okMarks,InkMarks=pcall(function() return require(script.Parent.InkMarks) end)
function Leap:showMark(target,ready,progress)
	if okMarks and InkMarks then
		local ok=pcall(InkMarks.leap,target,progress or (if ready then 1 else 0))
		if ok then return end
	end
	if not target then
		if self.mark then self.mark.Parent=nil end
		return
	end
	if not self.mark then
		local m=Instance.new("Part")
		m.Name="NinjaLeapMark";m.Shape=Enum.PartType.Cylinder;m.Material=Enum.Material.Neon
		m.Anchored=true;m.CanCollide=false;m.CanQuery=false;m.CanTouch=false;m.CastShadow=false
		self.mark=m
	end
	local m=self.mark
	local pulse=1+.12*math.sin(os.clock()*12)
	m.Size=Vector3.new(.15,Leap.MARK_SIZE*(if ready then pulse else .8),Leap.MARK_SIZE*(if ready then pulse else .8))
	m.Color=if ready then Color3.fromRGB(110,200,255) else Color3.fromRGB(225,235,245)
	m.Transparency=if ready then .2 else .55
	m.CFrame=CFrame.new(target.at+Vector3.new(0,.12,0))*CFrame.Angles(0,0,math.pi/2)
	m.Parent=workspace.CurrentCamera
end

-- One frame. `f`: {held (the jump held), grounded, now, dashing}. Returns
-- "start" (the flight begins), "fly", "land", or nil, and the flight's time.
function Leap:step(dt,character,hum,root,f)
	-- (21/12) a new body (a duel between): the leap begun with the old one is
	-- over, it would have pulled him back to where it was going
	if self.of~=character then self.of=character;self.arc=nil;self.used=false;self.heldAt=nil;self.target=nil end
	local now=f.now or os.clock()
	local g=workspace.Gravity
	if g<=0 then g=196.2 end
	if f.grounded and not self.arc then self.used=false end
	-- in flight: carried on the arc
	local fl=self.arc
	if fl then
		if f.dashing then self.arc=nil;return nil end
		local t=now-fl.at
		if t>=fl.time then
			self.arc=nil
			-- (19/12, audit F5) the feet on the surface found there, never inside a wall
			local lift=hum.HipHeight+root.Size.Y/2
			local stand=Leap.standAt(character,fl.to,lift)
			if not stand then
				root.AssemblyLinearVelocity=Vector3.new(0,-4,0)
				return nil
			end
			root.CFrame=CFrame.lookAt(stand,stand+fl.dir)
			root.AssemblyLinearVelocity=if fl.kind=="tree" then Vector3.new(0,-2,0) else fl.dir*Leap.CARRY+Vector3.new(0,-2,0)
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
			self.used=false
			return "land",fl.time
		end
		local at,v=Leap.along(fl.from,fl.v0,g,t)
		-- (19/12, audit F5: one thin ray from the centre, what stood within 3
		-- studs of the target ignored) the body's box swept to its next place:
		-- a roof or a top met coming down is landed on, anything else stops him
		local lift=hum.HipHeight+root.Size.Y/2
		local step=at-root.Position
		local hit=Leap.sweep(character,root.Position,lift,step)
		local what=Leap.contact(hit,v.Y)
		-- the edge of the roof he lands on, met by his box's side just before
		-- its top: the landing, if he can stand there
		if what=="stop" and (hit.Position-fl.to).Magnitude<=3 and hit.Position.Y>=fl.to.Y-1.2 then
			local stand=Leap.standAt(character,fl.to,lift)
			if stand then
				self.arc=nil
				root.CFrame=CFrame.lookAt(stand,stand+fl.dir)
				root.AssemblyLinearVelocity=Vector3.new(0,-2,0)
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
				self.used=false
				return "land",fl.time
			end
		end
		if what=="land" then
			self.arc=nil
			local stand=root.Position+step.Unit*math.max(0,hit.Distance-.05)
			root.CFrame=CFrame.lookAt(stand,stand+fl.dir)
			root.AssemblyLinearVelocity=Vector3.new(0,-2,0)
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
			self.used=false
			return "land",fl.time
		elseif what=="stop" then
			-- something solid on the way: the flight ends there, he falls
			self.arc=nil
			local stand=root.Position+step.Unit*math.max(0,hit.Distance-.1)
			root.CFrame=CFrame.lookAt(stand,stand+fl.dir)
			root.AssemblyLinearVelocity=v*.3
			return nil
		end
		root.CFrame=CFrame.lookAt(at,at+fl.dir)
		root.AssemblyLinearVelocity=v
		root.AssemblyAngularVelocity=Vector3.zero
		return "fly",fl.time
	end
	-- the jump held: the target shows, ready after HOLD
	if f.held then
		self.heldAt=self.heldAt or now
		local held=now-self.heldAt
		if held>=Leap.SHOW and not self.used then
			local cam=workspace.CurrentCamera
			local aim=if cam then cam.CFrame.LookVector else root.CFrame.LookVector
			self.lift=hum.HipHeight+root.Size.Y/2
			self.target=self:pick(character,root,aim,g)
		else
			self.target=nil
		end
		self:showMark(self.target,held>=Leap.HOLD,(held-Leap.SHOW)/math.max(.01,Leap.HOLD-Leap.SHOW))
		-- (19/12, ANIMATEUR) a target shown: the body gathers for the leap (Parkour.ChakraCrouch)
		if self.target then return "aim" end
		return nil
	end
	-- released
	local heldFor=if self.heldAt then now-self.heldAt else 0
	self.heldAt=nil
	local target=self.target
	self.target=nil
	self:showMark(nil)
	if heldFor<Leap.HOLD or not target or self.used then return nil end
	local lift=hum.HipHeight+root.Size.Y/2
	local from=root.Position
	local to=target.at
	local v0,time=Leap.flight(from,to+Vector3.new(0,lift,0),g)
	local dir=Vector3.new(to.X-from.X,0,to.Z-from.Z)
	dir=if dir.Magnitude>.1 then dir.Unit else Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z).Unit
	self.arc={at=now,from=from,to=to,v0=v0,time=time,dir=dir,kind=target.kind}
	self.used=true
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
	root.AssemblyLinearVelocity=v0
	return "start",time
end

return Leap
