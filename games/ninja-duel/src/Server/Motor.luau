-- Server movement authority. This module owns locomotion, landing and safe
-- action travel; AI and human actors use the same movement profile.
local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)
local StepSpeeds=require(game:GetService("ReplicatedStorage").NinjaDuel.StepSpeeds)
local Place1Movement=require(script.Parent.Place1Movement)
local Place1Parkour=require(script.Parent.Place1Parkour)
local DuelQuery=require(script.Parent.DuelQuery)
-- This adapter retains swept action travel and the NinjaWall extension only.
-- Place1 owns free locomotion/jump/air steering/mantle/wall-hop at runtime.
local Motor={}
local function donor(a,c)
 if not a.movementDonor then a.movementDonor=Place1Movement.new(a,c);a.parkourDonor=Place1Parkour.new(a,c) end
 return a.movementDonor,a.parkourDonor
end
function Motor.reset(a)
 a.ledge=nil
 if a.parkourDonor then a.parkourDonor.reset() end
 a.movementDonor=nil;a.parkourDonor=nil
end
local UP=Vector3.yAxis
local function flat(v) return Vector3.new(v.X,0,v.Z) end
function Motor.grounded(a,c)
	local p=RaycastParams.new(); p.FilterType=Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances={a.model,c.match.effects};DuelQuery.apply(p)
	p.RespectCanCollide=true
	return workspace:Raycast(a.root.Position,Vector3.new(0,-3.6,0),p)~=nil
end
function Motor.jump(a,c,now)
 local movement,parkour=donor(a,c)
 if parkour.jump() then return true end
 local grounded=Motor.grounded(a,c)
 if movement.jump(grounded) then return true end
 return Motor.airJump(a,c,now,grounded)
end
-- (21/11, DEC-045) Cloud Step (the ninja's tree, def.Ninja.AirJump): one more
-- jump in the air, until the feet touch a floor or a wall again. It rises a
-- little less than a jump and turns the run toward the stick.
function Motor.airJump(a,c,now,grounded)
 local ninja=a.def.Ninja
 if not ninja or not ninja.AirJump or grounded or not a.airborne or a.airJumpUsed or a.wall or a.reaction or a.state~="Neutral" then return false end
 a.airJumpUsed=true;a.airJumpAt=now
 local v=a.root.AssemblyLinearVelocity
 local up=Config.Movement.JumpVelocity*(a.def.JumpScale or 1)*(ninja.AirJumpScale or .85)
 local horizontal=flat(v)
 local stick=flat(a.move)
 if stick.Magnitude>.25 then horizontal=stick.Unit*math.max(horizontal.Magnitude,16) end
 a.root.AssemblyLinearVelocity=Vector3.new(horizontal.X,math.max(v.Y,up),horizontal.Z)
 a.locomotion=horizontal;a.takeoffUntil=now+.12
 return true
end
-- ---------------------------------------------------------------- the wall stand
-- (27/11, François: « qu'on puisse combattre sur les murs à la
-- perpendiculaire ») The body stands on the wall: its up is the wall's
-- normal, its feet on the surface, its look along it (to the opponent). The
-- root itself is turned (not only the drawn pose), so everything the duel
-- reads off it (the blow's volume in front, the guard's front, the facing)
-- is on the wall too, and the clips play at a right angle to it.

-- (pure) The wall's own axes: "up the wall" (the world's up laid on it) and
-- "along" it (right-handed with the normal).
function Motor.wallAxes(normal)
	local up=UP-normal*UP:Dot(normal)
	if up.Magnitude<.05 then up=Vector3.zAxis-normal*normal.Z end
	up=up.Unit
	return up,up:Cross(normal).Unit
end
-- (pure) The stick on a wall: into it climbs, away from it comes down,
-- sideways runs along it. Returns a direction on the wall (length <= 1).
function Motor.wallStick(move,normal)
	local m=flat(move)
	if m.Magnitude<.2 then return Vector3.zero end
	local up,along=Motor.wallAxes(normal)
	local v=up*m:Dot(-normal)+along*m:Dot(along)
	return if v.Magnitude>1 then v.Unit else v
end
-- (pure) Where the standing body looks: toward `to` laid on the wall when it
-- is given, else up the wall.
function Motor.wallLook(normal,from,to)
	local up=Motor.wallAxes(normal)
	if to then
		local d=to-from
		d-=normal*d:Dot(normal)
		if d.Magnitude>.3 then return d.Unit end
	end
	return up
end
-- (pure) The frame of a body standing on a wall at `at`: up the wall's
-- normal, looking `look` (on the wall). Built from its axes (lookAt's up
-- argument is not everywhere).
function Motor.wallFrame(at,look,normal)
	local up=normal.Unit
	local l=look-up*look:Dot(up)
	l=if l.Magnitude>.05 then l.Unit else Motor.wallAxes(normal)
	return CFrame.fromMatrix(at,l:Cross(up),up,-l)
end
-- How far the root stands off the wall: the hips' height (its feet on it).
function Motor.standHeight(a)
	local hip=a.hum and a.hum.HipHeight or 2
	return math.max(1.5,hip+a.root.Size.Y/2)
end
function Motor.stand(a,c,now,hit)
	local wall=a.wall
	if not wall then return false end
	-- (27/11, the OUTILLEUR's robot: a body stood on a wall at the ground's
	-- height, y ≈ 3.5, for 8 s) standing on a wall is up it: not at the foot
	if a.root.Position.Y<c.match.origin.Y+3+Config.Wall.StandMin then return false end
	wall.mode="stand";wall.startAt=now
	wall.untilTime=now+Config.Wall.StandTime*(wall.long or 1)
	wall.part=hit.Instance;wall.normal=hit.Normal;wall.tangent=nil;wall.side=nil
	wall.height=Motor.standHeight(a)
	-- standing: the ground strings and the guard, not the air ones
	a.airborne=false
	pcall(function() a.hum.PlatformStand=true end)
	c:cue(a,"ON THE WALL • SPACE LEAP / C DROP",0.8)
	return true
end
-- (pure) The upright frame the body leaves the wall with: where it stands,
-- looking out from the wall (or along its last look when it was not into it).
function Motor.uprightFrom(position,look,normal)
	local l=flat(look)
	if l.Magnitude<.1 or l.Unit:Dot(-flat(normal).Unit)>.7 then l=flat(normal) end
	if l.Magnitude<.1 then l=Vector3.new(0,0,-1) end
	return CFrame.lookAt(position,position+l.Unit)
end
function Motor.detach(a,now,rebound)
	local wall=a.wall
	if not wall then return false end
	a.wall=nil; a.wallNext=now+Config.Wall.ReattachDelay
	if wall.mode=="stand" then
		-- off the wall the body stands up again (its feet first: it drops on them)
		pcall(function() a.hum.PlatformStand=false;a.hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
		a.root.CFrame=Motor.uprightFrom(a.root.Position,a.root.CFrame.LookVector,wall.normal)
		if not rebound then
			a.root.AssemblyLinearVelocity=wall.normal*10+UP*4
			a.airborne=true
			return true
		end
	end
	if rebound then a.wallJumpUntil=now+0.22 end
	-- Movement overhaul (Studio): the wall step pins the velocity to zero, so
	-- the hop's tangential carry was always nothing. Hand it the wall motion
	-- first: a wall jump keeps the run along the wall.
	if rebound and wall.motion then a.root.AssemblyLinearVelocity=wall.motion end
	if rebound and a.parkourDonor then
		local hopped=a.parkourDonor.rebound(wall.normal)
		if hopped and wall.mode=="run" and wall.motion then
			-- Off a run (Studio): the donor hop keeps a capped ~15 studs/s along
			-- the wall; the ninja jump keeps most of the run's own speed instead.
			local v=a.root.AssemblyLinearVelocity
			local run=Vector3.new(wall.motion.X,0,wall.motion.Z)*.85
			local flatV=Vector3.new(v.X,0,v.Z)
			local tangential=flatV-wall.normal*flatV:Dot(wall.normal)
			if run.Magnitude>tangential.Magnitude then a.root.AssemblyLinearVelocity=v-tangential+run end
		end
	elseif wall.mode=="run" and wall.motion then
		-- Running off the end of a wall run: the stride continues along it.
		local along=Vector3.new(wall.motion.X,0,wall.motion.Z)
		a.root.AssemblyLinearVelocity=along+wall.normal*6+UP*math.max(0,wall.motion.Y)
		a.locomotion=along
	else a.root.AssemblyLinearVelocity=wall.normal*12+UP*8 end
	a.airborne=true
	return true
end
-- (19/12, INBOX-CM-LOOKUP3: after an exchange of blows the avatar ran to the
-- wall and stayed against it, no wall run) Why a body does not go onto the
-- wall it is pressed toward: nil and the wall's hit when it can, else a word
-- (the scene's log says it: Server/DevSceneFilm).
function Motor.wallRefusal(a,c,now)
	if a.wall then return "on a wall already" end
	if a.ledge then return "on a ledge" end
	if a.state~="Neutral" then return "state "..tostring(a.state) end
	if now<(a.wallNext or 0) then return string.format("wallNext in %.2f s",(a.wallNext or 0)-now) end
	local heading=flat(a.move)
	if a.move.Magnitude<0.25 or heading.Magnitude<0.25 then return "no stick" end
	local _,parkour=donor(a,c)
	local hit=parkour.wallSurface()
	if not hit then return "no wall within reach" end
	if not hit.Instance:GetAttribute("NinjaWall") then return "not a NinjaWall: "..hit.Instance.Name end
	if math.abs(hit.Normal.Y)>0.18 then return "not upright: "..hit.Instance.Name end
	local into=heading.Unit:Dot(-hit.Normal)
	if into<0.45 then return string.format("not into it (%.2f)",into) end
	-- (B1, Studio 04/11 v37: backing into the arena's wall, the body climbed
	-- it, dropped, turned back to its look and climbed again, flipping between
	-- the wall and the opponent every second) Backing into a wall is being
	-- cornered, not a wall run: the body must not face away from the wall.
	-- (19/12, INBOX-CM-LOOKUP3: hit by Lee, the avatar faced him, his back to
	-- the wall; the run toward it was refused while he turned round, and the
	-- run went on against the wall) A player sprinting into it wants it: he
	-- goes onto it whichever way he faced.
	local facing=flat(a.root.CFrame.LookVector)
	local sprint=a.playerInput and a.sprinting and into>=.8
	if not sprint and facing.Magnitude>.1 and facing.Unit:Dot(-hit.Normal)<-.25 then return "facing away from it" end
	return nil,hit,into,heading
end
function Motor.tryWall(a,c,now)
	local refused,hit,into,heading=Motor.wallRefusal(a,c,now)
	if refused then return false end
	-- (19/12, INBOX-CM-LOOKUP3) a climb started his back to the wall: he turns
	-- to it at once (a run along it faces the run: stepWall)
	if into>=.8 then
		local facing=flat(a.root.CFrame.LookVector)
		if facing.Magnitude<.1 or facing.Unit:Dot(-hit.Normal)<.5 then
			local at=a.root.Position
			a.root.CFrame=CFrame.lookAt(at,at-flat(hit.Normal))
		end
	end
	-- Movement overhaul: the entry decides the run. A shallow entry runs
	-- along the wall from its own speed (losing it gradually); a steep one
	-- runs up it, as high as the entry speed carries (brief §9).
	local v=a.root.AssemblyLinearVelocity
	local entry=math.max(Vector3.new(v.X,0,v.Z).Magnitude,(a.locomotion or Vector3.zero).Magnitude)
	local mode=if into<0.8 then "run" else "climb"
	local along=heading-hit.Normal*heading:Dot(hit.Normal)
	-- (21/11, DEC-045) Wall Runner (the ninja's tree): the run lasts longer.
	local long=(a.def.Ninja and a.def.Ninja.WallRun) or 1
	a.wall={part=hit.Instance,normal=hit.Normal,untilTime=now+Config.Wall.MaxTime*long,mode=mode,startAt=now,long=long,
		speed=math.max(entry,Config.Wall.SideSpeed),tangent=if along.Magnitude>.05 then along.Unit else nil,
		rise=math.clamp(entry*.55,12,34)}
	a.airborne=true;a.airDodgeUsed=false;a.airJumpUsed=false
	c:cue(a,"WALL RUN • SPACE REBOUND / C DETACH",0.8)
	return true
end
-- Whether a wall run that runs out sticks to the wall: the player's stick
-- still into it; the AI when its opponent is up there (on a wall, or above).
function Motor.wantsStand(a,normal)
	if a.state~="Neutral" and a.state~="Guarding" then return false end
	if flat(a.move):Dot(-normal)>=Config.Wall.StandEnter then return true end
	local b=a.target
	return not a.playerInput and b~=nil and b.root~=nil and b.health>0 and (b.wall~=nil or b.root.Position.Y>a.root.Position.Y+4)
end
-- An AI running up to an opponent standing on the wall stands once level with him.
function Motor.levelWith(a)
	local b=a.target
	return not a.playerInput and b~=nil and b.wall~=nil and b.root~=nil and a.root.Position.Y>=b.root.Position.Y-1.5
end
-- (pure) The walk on the wall for an AI body: toward its opponent laid on
-- the wall (it has no stick), slowing as it arrives.
function Motor.wallChase(normal,from,to,near)
	local d=to-from
	d-=normal*d:Dot(normal)
	if d.Magnitude<(near or 3) then return Vector3.zero end
	return d.Unit
end
-- One frame on the wall, standing. `p` the frame's ray params.
function Motor.stepStand(a,c,dt,now,p)
	local wall=a.wall
	local W=Config.Wall
	local height=wall.height or Motor.standHeight(a)
	-- What the duel did to the root this frame (a strike's step, a guard
	-- pushed back, a dodge): kept along the wall, never off it.
	local drift=a.root.Position-(wall.at or a.root.Position)
	drift-=wall.normal*drift:Dot(wall.normal)
	-- (gravity pulls the body a little between two frames: not a step down)
	local wallUp=Motor.wallAxes(wall.normal)
	drift-=wallUp*math.min(0,drift:Dot(wallUp))
	if drift.Magnitude>40*dt then drift=drift.Unit*40*dt end
	local origin=(wall.at or a.root.Position)+drift
	local hit=workspace:Raycast(origin,-wall.normal*(height+1.6),p)
	if not hit or hit.Normal:Dot(wall.normal)<.72 or math.abs(hit.Normal.Y)>.3
		or (hit.Instance~=wall.part and not hit.Instance:GetAttribute("NinjaWall")) then
		Motor.detach(a,now,false);return false
	end
	if hit.Instance~=wall.part then wall.part=hit.Instance end
	wall.normal=hit.Normal
	local n=hit.Normal
	local up=Motor.wallAxes(n)
	-- the walk: the player's stick laid on the wall; the AI toward its opponent
	local walk
	if a.playerInput then walk=Motor.wallStick(a.move,n)
	elseif a.target and a.target.root and a.target.health>0 then
		walk=if a.state=="Neutral" then Motor.wallChase(n,a.root.Position,a.target.root.Position) else Vector3.zero
	else walk=Vector3.zero end
	local speed=if a.state=="Neutral" then W.StandSpeed elseif a.state=="Guarding" then Config.GuardSpeed else 0
	local motion=walk*speed
	wall.motion=motion
	local foot=hit.Position+motion*dt
	-- down at the foot of the wall: the body steps off onto the ground
	local floor=workspace:Raycast(foot+n*.6,Vector3.new(0,-2.2,0),p)
	if walk:Dot(up)<-.3 and floor and floor.Normal.Y>.6 then
		Motor.detach(a,now,false)
		a.root.CFrame=CFrame.new(floor.Position+n*1.2+UP*height)*a.root.CFrame.Rotation
		a.root.AssemblyLinearVelocity=Vector3.zero
		return false
	end
	-- the top of the wall: over it, onto the roof (Motor.overTop); a wall with
	-- no roof behind it, a jump off it
	local top=wall.part.Position.Y+wall.part.Size.Y*.5
	if foot.Y>top-.4 then
		local path=Motor.overTop(a,c,n,top,p)
		if path then
			pcall(function() a.hum.PlatformStand=false end)
			Motor.startLedge(a,c,now,path);return false
		end
		Motor.detach(a,now,true);return false
	end
	if now>=wall.untilTime then Motor.detach(a,now,false);return false end
	local at=c:clamp(foot+n*height)
	-- (20/12, INBOX-CM-WALLRUN4: the walk on the wall now takes over lower, under
	-- the houses' awnings) walking up into an overhang: round its edge and onto
	-- it, as the climb does (Motor.overhang)
	if motion:Dot(UP)>.5 then
		local path=Motor.overhang(a,c,n,p)
		if path then
			pcall(function() a.hum.PlatformStand=false end)
			Motor.startLedge(a,c,now,path);return false
		end
	end
	-- nothing else in the way of the body along the wall
	-- (20/12: walking up under a porch too deep to get round, the root alone was
	-- checked and the body's side went 1 stud into the ceiling) the body's half
	-- width ahead of it too
	local step=at-a.root.Position
	local reach=if step.Magnitude>1e-4 then step+step.Unit*(Motor.BODY_W*.5) else step
	local obstacle=workspace:Raycast(a.root.Position,reach,p)
	if obstacle and obstacle.Instance~=wall.part and not obstacle.Instance:GetAttribute("NinjaWall") then at=a.root.Position end
	-- its look: the opponent near enough (laid on the wall), else where it walks, else up
	local to=nil
	if a.target and a.target.root and a.target.health>0 and (a.target.root.Position-at).Magnitude<=W.StandFace then to=a.target.root.Position
	elseif motion.Magnitude>1 then to=at+motion end
	local look=Motor.wallLook(n,at,to)
	-- turned at a bounded rate: the body pivots on its feet, not snapped round
	local old=a.root.CFrame.LookVector-n*a.root.CFrame.LookVector:Dot(n)
	if wall.looked and old.Magnitude>.1 then
		old=old.Unit
		local angle=math.atan2(old:Cross(look):Dot(n),old:Dot(look))
		local step=math.clamp(angle,-math.rad(720)*dt,math.rad(720)*dt)
		look=CFrame.fromAxisAngle(n,step):VectorToWorldSpace(old)
	end
	wall.looked=true
	a.root.CFrame=Motor.wallFrame(at,look,n)
	a.root.AssemblyLinearVelocity=Vector3.zero
	a.hum.AutoRotate=false;a.hum:Move(Vector3.zero,false)
	wall.at=at
	a.airborne=false
	a.locomotion=motion
	return true
end
function Motor.stepWall(a,c,dt,now)
	local wall=a.wall
	if not wall then return false end
	-- (27/11, passe 4) a body standing on the wall stays there stunned by a
	-- light blow (Combat.staysOnWall); a run up or along it ends
	if now>=wall.untilTime or not wall.part.Parent or (a.state=="Stunned" and wall.mode~="stand") or a.state=="Defeated" then
		Motor.detach(a,now,false);return false
	end
	local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances={a.model,c.match.effects};p.RespectCanCollide=true;DuelQuery.apply(p)
	if wall.mode=="stand" then return Motor.stepStand(a,c,dt,now,p) end
	local hit=workspace:Raycast(a.root.Position, -wall.normal*Config.Wall.Detect,p)
	if not hit or hit.Normal:Dot(wall.normal)<0.72 or (hit.Instance~=wall.part and not hit.Instance:GetAttribute("NinjaWall")) then
		Motor.detach(a,now,false);return false
	end
	-- Studio: the courtyard wall is a ring of segments. Running along it crosses
	-- seams; the next segment (same family, a few degrees off) is the same wall.
	if hit.Instance~=wall.part then wall.part=hit.Instance;wall.normal=hit.Normal end
	local into=math.max(0,flat(a.move):Dot(-wall.normal))
	local side=flat(a.move)+wall.normal*into
	local motion=side*Config.Wall.SideSpeed+UP*Config.Wall.RiseSpeed*math.max(0.2,into)
	local t=now-(wall.startAt or now)
	if wall.mode=="run" and wall.tangent then
		-- Along the wall (re-projected on its surface: the arena wall curves),
		-- the speed fading, a small arc up then down; spent, the body drops.
		local n=hit.Normal
		local tangent=wall.tangent-n*wall.tangent:Dot(n)
		tangent=if tangent.Magnitude>.05 then tangent.Unit else wall.tangent
		wall.tangent=tangent
		local speed=wall.speed*math.exp(-.9*t/(wall.long or 1))
		-- (27/11) the run spent with the stick still into the wall: it stands on it
		if (speed<14 or Motor.levelWith(a)) and Motor.wantsStand(a,wall.normal) then return Motor.stand(a,c,now,hit) end
		if speed<14 or (t>.35 and Motor.grounded(a,c)) then Motor.detach(a,now,false);return false end
		-- Studio: from a ground entry the old +8 arc never left the floor (a lean
		-- along the ground; the humanoid snaps back near the floor). A real arc up,
		-- then down as the speed runs out.
		motion=tangent*speed+UP*math.max(-12,26-28*t)
	elseif wall.mode=="climb" then
		-- Up the wall as high as the entry carried it, sideways a little;
		-- out of speed, the body falls off.
		local rise=(wall.rise or Config.Wall.RiseSpeed)-20*t/(wall.long or 1)
		-- (27/11) the climb's speed spent, the stick still into the wall: it
		-- stands on it instead of falling off
		-- (20/12, INBOX-CM-WALLRUN4, measured by the CM in HallAlley: the climb
		-- slowed from 20 to under 2 studs/s at 16 studs before the walk on the
		-- wall took over at 17, a 0.3 s halt mid-run) the walk takes over as
		-- soon as the climb is no faster than it (Config.Wall.StandSpeed); too
		-- low on the wall to stand yet, the climb goes on
		-- (and its first step on the wall is this frame's: no frame stands still)
		if (rise<Config.Wall.StandSpeed or Motor.levelWith(a)) and Motor.wantsStand(a,wall.normal) and Motor.stand(a,c,now,hit) then
			Motor.stepStand(a,c,dt,now,p)
			return true
		end
		if rise<-6 then Motor.detach(a,now,false);return false end
		motion=side*Config.Wall.SideSpeed*.5+UP*rise
	end
	wall.motion=motion
	-- (19/12, INBOX-CM-LOOKUP2, the CM's takes UP_1 to UP_6 in BackAlley: a
	-- house's awning, 4 studs out of its front, stopped the climb at the head
	-- and the body fell; nobody could go up those houses) an overhang over the
	-- climber: he swings out round its edge and up onto it (Motor.ledge)
	if wall.mode=="climb" and motion.Y>0 then
		local path=Motor.overhang(a,c,wall.normal,p)
		if path then Motor.startLedge(a,c,now,path);return true end
	end
	local target=hit.Position+wall.normal*Config.Wall.Clearance+motion*dt
	if target.Y>wall.part.Position.Y+wall.part.Size.Y*0.5+1 then
		-- (20/12) over the top onto the roof when there is one (Motor.overTop)
		local path=if wall.mode=="climb" then Motor.overTop(a,c,wall.normal,wall.part.Position.Y+wall.part.Size.Y*.5,p) else nil
		if path then Motor.startLedge(a,c,now,path);return true end
		Motor.detach(a,now,true);return false
	end
	local obstacle=workspace:Raycast(a.root.Position,target-a.root.Position,p)
	if obstacle and obstacle.Instance~=wall.part and not obstacle.Instance:GetAttribute("NinjaWall") then Motor.detach(a,now,false);return false end
	if wall.mode=="run" and wall.tangent then
		-- Running along it: the body faces the run, its side to the wall.
		local at=c:clamp(target)
		a.root.CFrame=CFrame.lookAt(at,at+wall.tangent)
		wall.side=if hit.Normal:Dot(a.root.CFrame.RightVector)<0 then 1 else -1
	else
		a.root.CFrame=CFrame.lookAt(c:clamp(target),c:clamp(target)-wall.normal)
	end
	a.root.AssemblyLinearVelocity=Vector3.zero
	a.hum.AutoRotate=false;a.hum:Move(Vector3.zero,false)
	a.locomotion=Vector3.new(motion.X,0,motion.Z)
	return true
end
-- (20/12, INBOX-CM-WALLRUN4: the walk on the wall now starts lower and looks up
-- the wall; a strike there flattened that look, nothing left, and put the body
-- at NaN) The body's look laid flat on the ground: lying on a wall, looking
-- straight up or down it, the way its top points (out from the wall).
function Motor.flatLook(a)
	local frame=a.root.CFrame
	local look=Vector3.new(frame.LookVector.X,0,frame.LookVector.Z)
	if look.Magnitude>.05 then return look.Unit end
	local top=Vector3.new(frame.UpVector.X,0,frame.UpVector.Z)
	if top.Magnitude>.05 then return top.Unit end
	return Vector3.new(0,0,-1)
end
-- ---------------------------------------------------------------- the ledge
-- (19/12, INBOX-CM-LOOKUP2) What is over the climber's head and how he gets on
-- top of it: nil when nothing is there, or when it is not a ledge he can
-- stand on (a ceiling, a roof too deep to reach round, no room on top).
-- Otherwise the path: out under its edge, up past it, in onto its top.
Motor.LEDGE_REACH=.5      -- how far over the head an overhang is caught
Motor.LEDGE_DEPTH=7       -- the deepest overhang a hand reaches round
Motor.LEDGE_SPEED=36      -- studs a second along the path
function Motor.overhang(a,c,normal,p)
	local root=a.root.Position
	local over=workspace:Raycast(root,UP*(Motor.HEAD+Motor.LEDGE_REACH),p)
	if not over or over.Normal.Y>-.5 then return nil end
	local n=flat(normal)
	if n.Magnitude<.5 then return nil end
	n=n.Unit
	local stand=Motor.standHeight(a)
	-- its top, straight over the body: a floor he can stand on, room above it
	local room=stand+Motor.HEAD+.5
	local from=Vector3.new(root.X,over.Position.Y+4+room,root.Z)
	local top=workspace:Raycast(from,Vector3.new(0,-(4+room+.2),0),p)
	if not top or top.Normal.Y<.72 or top.Position.Y<over.Position.Y-.05 or top.Position.Y-over.Position.Y>4 then return nil end
	-- its edge: the first step out from the wall with nothing over the head
	local half=Motor.BODY_W*.5+.3
	local edge
	for d=1,Motor.LEDGE_DEPTH do
		local probe=root+n*d
		if not workspace:Raycast(probe,UP*(top.Position.Y-root.Y+stand+.6),p) then edge=d;break end
	end
	if not edge then return nil end
	local out=root+n*(edge+half)
	local up=Vector3.new(out.X,top.Position.Y+stand+.6,out.Z)
	local on=Vector3.new(root.X,top.Position.Y+stand,root.Z)
	-- the way is free: out, up, in
	if workspace:Raycast(root,out-root,p) or workspace:Raycast(out,up-out,p) or workspace:Raycast(up,on-up,p) then return nil end
	return {points={root,out,up,on},face=-n,top=top}
end
function Motor.startLedge(a,c,now,path)
	local length=0
	for i=2,#path.points do length+=(path.points[i]-path.points[i-1]).Magnitude end
	a.wall=nil;a.wallNext=now+Config.Wall.ReattachDelay
	a.ledge={points=path.points,face=path.face,length=length,startAt=now,duration=math.clamp(length/Motor.LEDGE_SPEED,.3,.6)}
	a.airborne=true;a.locomotion=Vector3.zero
	pcall(function() a.hum.PlatformStand=false end)
	c:cue(a,"LEDGE",0.5)
end
-- (20/12, DEV in Studio, NATIVE_STUDIO: walking up a house's front in
-- BackAlley, the body reached its top at 28 studs and the « over it, onto the
-- roof » was a wall jump back into the street, a fall of 28 studs) The top of
-- the wall a body has reached: up past its edge, in over the roof, standing
-- on it; nil when there is no roof to stand on (a lone wall, a fence).
Motor.OVER_IN=1.8 -- studs in over the roof, past the wall's face
function Motor.overTop(a,c,normal,top,p)
	local n=flat(normal)
	if n.Magnitude<.5 then return nil end
	n=n.Unit
	local root=a.root.Position
	local stand=Motor.standHeight(a)
	local face=root-n*(Config.Wall.Clearance)
	local over=Vector3.new(face.X,0,face.Z)-n*Motor.OVER_IN
	local span=stand+Motor.HEAD+4
	local roof=workspace:Raycast(Vector3.new(over.X,top+span,over.Z),Vector3.new(0,-(span+1.5),0),p)
	if not roof or roof.Normal.Y<.6 or roof.Position.Y<top-1.2 or roof.Position.Y>top+3 then return nil end
	local up=Vector3.new(root.X,roof.Position.Y+stand+.6,root.Z)
	local on=Vector3.new(over.X,roof.Position.Y+stand,over.Z)
	if up.Y<root.Y then up=Vector3.new(root.X,root.Y,root.Z) end
	if workspace:Raycast(root,up-root,p) or workspace:Raycast(up,on-up,p) then return nil end
	return {points={root,up,on},face=-n,top=roof}
end
-- Where the ledge is at `u` (0 to 1 of its length).
function Motor.ledgeAt(v,u)
	local left=u*v.length
	for i=2,#v.points do
		local from,to=v.points[i-1],v.points[i]
		local leg=(to-from).Magnitude
		if left<=leg or i==#v.points then return from:Lerp(to,if leg>0 then math.clamp(left/leg,0,1) else 1) end
		left-=leg
	end
	return v.points[#v.points]
end
-- One frame of the ledge; false once it is over (on top, or let go).
function Motor.stepLedge(a,c,now)
	local v=a.ledge
	if not v then return false end
	-- a blow, a K.O., a frame the duel did not step: he lets go and falls
	if a.state~="Neutral" or a.health<=0 or a.reaction or now-v.startAt>v.duration+.15 then
		a.ledge=nil;a.airborne=true;return false
	end
	local t=math.clamp((now-v.startAt)/v.duration,0,1)
	local at=Motor.ledgeAt(v,t*t*(3-2*t))
	a.root.CFrame=CFrame.lookAt(at,at+v.face)
	a.root.AssemblyLinearVelocity=Vector3.zero
	a.hum.AutoRotate=false;a.hum:Move(Vector3.zero,false)
	if t>=1 then
		-- on top: standing, the wall in front of him to run up again
		a.ledge=nil;a.airborne=false;a.airSince=nil;a.fallSpeed=0
		a.wallNext=math.min(a.wallNext or now,now+.15)
		pcall(function() a.hum:ChangeState(Enum.HumanoidStateType.Running) end)
		return false
	end
	return true
end
local function paramsFor(a,c)
	local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances={a.model,c.match.effects};params.RespectCanCollide=true;DuelQuery.apply(params)
	return params
end
local function approach(current,target,delta)
	if target>current then return math.min(target,current+delta) end
	return math.max(target,current-delta)
end
-- ----------------------------------------------------------------- the sweep
-- (19/12, audit of the code F2/F3, François: « des corps qui se rentrent
-- dedans ») A duel's body was teleported along ONE thin ray from its centre:
-- the feet, the head and the shoulders were never tested. The feet went 1.6
-- stud into a roof or a step (the centre stopped 1.4 short of it, the feet are
-- 3 under the centre), a corner crossed on a diagonal or anything lower than
-- the centre (a bench, a lantern) was passed through, and the arena's clamp
-- was applied after the ray. Every move now sweeps the body's box (BODY_W wide
-- and deep, from its feet to the top of its head) along the move made inside
-- the arena first: across, then up or down. A wall or a corner stops it at its
-- side, a floor or a roof stops its feet ON the surface (the root at the
-- surface + standHeight), a ceiling stops its head. The duel's bodies are not
-- obstacles to it (Combat:separate keeps them apart).
Motor.BODY_W=2        -- the box's width and depth
Motor.HEAD=2.4        -- the top of the head over the root
Motor.STEP=1.1        -- a walk steps onto what is lower than this (a kerb, a stair)
Motor.LIFT=.3         -- otherwise the box's foot rides this high over the feet
Motor.SKIN=.1         -- stopped this short of what it meets
Motor.SNAP=.6         -- a walk follows the ground down this far (a step); deeper is a fall
-- (pure) The box of a body whose root is at `at` (its feet `stand` under it),
-- its foot `lift` over the feet: centre and size.
function Motor.box(at,stand,lift)
	local bottom=at.Y-stand+(lift or 0)
	local top=at.Y+Motor.HEAD
	if top-bottom<.5 then bottom=top-.5 end
	return Vector3.new(at.X,(bottom+top)/2,at.Z),Vector3.new(Motor.BODY_W,top-bottom,Motor.BODY_W)
end
local function blockcast(centre,size,delta,params)
	local ok,hit=pcall(function() return workspace:Blockcast(CFrame.new(centre),size,delta,params) end)
	if ok then return hit end
	return workspace:Raycast(centre,delta,params)
end
-- One leg of a sweep: the box from the root `at` along `delta`. Returns how
-- far it went (a vector) and what it met.
function Motor.cast(at,stand,lift,delta,params)
	if delta.Magnitude<1e-4 then return Vector3.zero,nil end
	local centre,size=Motor.box(at,stand,lift)
	local hit=blockcast(centre,size,delta,params)
	if not hit then return delta,nil end
	return delta.Unit*math.max(0,hit.Distance-Motor.SKIN),hit
end
local function sweepParams(a,c)
	if c.rayParams then
		local p=c:rayParams(true);p.RespectCanCollide=true
		return p
	end
	return paramsFor(a,c)
end
-- The body moved by `delta`, swept (see above). opts.walk: a walk on the
-- ground: it steps over STEP and follows the ground down SNAP. Returns the
-- root's new position, what stopped it across, what stopped it up or down.
function Motor.sweep(a,c,delta,opts)
	opts=opts or {}
	local start=a.root.Position
	local goal=c:clamp(start+delta)
	delta=goal-start
	local params=opts.params or sweepParams(a,c)
	local stand=Motor.standHeight(a)
	local across=Vector3.new(delta.X,0,delta.Z)
	local moved,side=Motor.cast(start,stand,if opts.walk then Motor.STEP else Motor.LIFT,across,params)
	-- (19/12, INBOX-CM-LOOKUP3: a body pressed a little into a wall, pinned
	-- there by a splat, was not met by its own box, which starts inside it:
	-- the next step went through the wall) the wall is met from the body's
	-- centre too, and never crossed
	if across.Magnitude>1e-4 then
		local half=Motor.BODY_W*.5
		local ray=workspace:Raycast(start,across.Unit*(across.Magnitude+half),params)
		if ray and math.abs(ray.Normal.Y)<.5 then
			local most=math.max(0,ray.Distance-half-Motor.SKIN)
			if moved.Magnitude>most then moved=across.Unit*most;side=side or ray end
		end
	end
	local at=start+moved
	local vertical=nil
	local dy=delta.Y
	if dy<-1e-4 then
		-- down: the box's foot from LIFT over the feet, the feet stop on what is under them
		local _,hit=Motor.cast(at,stand,Motor.LIFT,Vector3.new(0,dy-Motor.LIFT,0),params)
		if hit then at=Vector3.new(at.X,at.Y+Motor.LIFT-hit.Distance,at.Z);vertical=hit
		else at+=Vector3.new(0,dy,0) end
	elseif dy>1e-4 then
		local went,hit=Motor.cast(at,stand,Motor.LIFT,Vector3.new(0,dy,0),params)
		at+=went;vertical=hit
	elseif opts.walk and math.abs(a.root.AssemblyLinearVelocity.Y)<2 then
		-- a walk on its feet (not rising, not falling): onto a step, or down a
		-- small one; deeper is a fall its physics makes
		local _,hit=Motor.cast(at,stand,Motor.STEP,Vector3.new(0,-(Motor.STEP+Motor.SNAP),0),params)
		local rise=if hit and hit.Normal.Y>.5 then Motor.STEP-hit.Distance else nil
		if rise and rise>-Motor.SNAP then at=Vector3.new(at.X,at.Y+rise,at.Z) end
	end
	at=c:clamp(at)
	a.root.CFrame=CFrame.new(at)*a.root.CFrame.Rotation
	return at,side,vertical
end
-- (19/12) Where a body stands under `at` (a roof, a step, the floor): the
-- root's height on the surface found down from `at`, at least the arena's
-- floor (origin + 3).
function Motor.standY(a,c,at)
	local floor=c.match and c.match.origin and c.match.origin.Y+3 or at.Y
	local params=sweepParams(a,c)
	local stand=Motor.standHeight(a)
	local _,hit=Motor.cast(at+Vector3.new(0,1,0),stand,Motor.LIFT,Vector3.new(0,-(at.Y+1-floor+stand+4),0),params)
	if hit and hit.Normal.Y>.5 then return math.max(floor,at.Y+1+Motor.LIFT-hit.Distance) end
	return floor
end
function Motor.travel(a,c,direction,distance)
	local v=flat(direction)
	if v.Magnitude<0.01 or distance<=0 then return 0 end
	local start=a.root.Position
	-- (19/12, F3) the body's box, not a ray from its centre; on the ground, a walk
	local at=Motor.sweep(a,c,v.Unit*distance,{walk=not a.airborne})
	return flat(at-start).Magnitude
end
-- Full 3D swept travel used by chase and controlled victim trajectories.
-- (19/12, F2) The feet stop on a floor or a roof; a floor met on the way
-- down is what it returns before a wall beside it (the body lands).
function Motor.flight(a,c,delta)
	if delta.Magnitude<.001 then return nil end
	local _,side,vertical=Motor.sweep(a,c,delta)
	a.root.AssemblyLinearVelocity=Vector3.zero
	if vertical and vertical.Normal.Y>.5 then return vertical end
	return side or vertical
end
-- Continuous aimed motion in three dimensions. The swept helper above teleports
-- the root along a line, which made chase and slam read as
-- advance -> correction -> advance. Kinetic motion instead accelerates a real
-- velocity towards the target and integrates it, so the server position and the
-- replicated velocity never disagree.
function Motor.move(a,c,aim,dt)
	local velocity=a.root.AssemblyLinearVelocity
	local offset=aim.target-a.root.Position
	if offset.Magnitude<.02 then return 0 end
	local desired=offset.Unit*aim.speed
	local accel=aim.acceleration or 200
	local target=Vector3.new(
		approach(velocity.X,desired.X,accel*dt),
		approach(velocity.Y,desired.Y,accel*dt),
		approach(velocity.Z,desired.Z,accel*dt))
	local floor=c.match and c.match.origin.Y+3 or -math.huge
	-- With Studio physics live, the velocity set last frame has already moved the
	-- root; integrating it by hand as well doubled rush/chase speed and made them
	-- advance in visible jerks (measured natively). Hand integration is kept for a
	-- body nothing else steps (headless harness, a stalled root).
	local here=a.root.Position
	local last=a.kineticLast
	local live=last~=nil and c.now-last.at<.1 and (here-last.position).Magnitude>math.max(.01,last.speed*dt*.25)
	if live then
		local vy=if here.Y+target.Y*dt<floor then 0 else target.Y
		a.root.AssemblyLinearVelocity=Vector3.new(target.X,vy,target.Z)
		a.fallSpeed=if vy<0 then math.max(a.fallSpeed or 0,-vy) else 0
		a.kineticLast={at=c.now,position=here,speed=target.Magnitude}
		return Vector3.new(target.X*dt,0,target.Z*dt).Magnitude
	end
	-- Integrate the horizontal part by hand: server-owned actors must move even
	-- when no physics solver is stepping them. Vertical follows the same velocity
	-- unless the floor stops it, which also keeps grounded actors on the ground.
	-- (19/12, F3) swept with the body's box: walls, corners, low props, roofs
	local before=a.root.Position
	local nextY=before.Y+target.Y*dt
	local nextPosition,_,vertical=Motor.sweep(a,c,Vector3.new(target.X*dt,target.Y*dt,target.Z*dt),
		{params=paramsFor(a,c),walk=not a.airborne and math.abs(target.Y)<1e-3})
	local blockedFloor=nextY<floor or (vertical~=nil and target.Y<0)
	local advance=Vector3.new(nextPosition.X-before.X,0,nextPosition.Z-before.Z)
	a.root.AssemblyLinearVelocity=Vector3.new(target.X,if blockedFloor then 0 else target.Y,target.Z)
	a.fallSpeed=if target.Y<0 then math.max(a.fallSpeed or 0,-target.Y) else 0
	a.kineticLast={at=c.now,position=nextPosition,speed=target.Magnitude}
	return advance.Magnitude
end
-- Vertical partner of Motor.move, used by the slam plunge.
-- (19/12, F2) The feet stop on the floor or the roof under them (the centre
-- used to stop 1.9 over what a ray from it met: the feet 1.1 into it).
function Motor.descend(a,c,speed,dt)
	local velocity=a.root.AssemblyLinearVelocity
	local vertical=approach(velocity.Y,-math.abs(speed),320*dt)
	local _,_,hit=Motor.sweep(a,c,Vector3.new(0,vertical*dt,0),{params=paramsFor(a,c)})
	if hit then
		a.root.AssemblyLinearVelocity=Vector3.new(velocity.X,0,velocity.Z)
		return true
	end
	a.root.AssemblyLinearVelocity=Vector3.new(velocity.X,vertical,velocity.Z)
	return false
end
-- How close a walk may bring one body to the other (root to root).
Motor.SURFACE=3.4
-- The body is back on the floor: every air flag ends with it.
function Motor.land(a,c,now)
	local profile=Config.Movement
	a.airborne=false; a.airDodgeUsed=false; a.airJumpUsed=false; a.airHold=0; a.airSwingUsed=false; a.airRecoverUsed=false; a.airStringHits=0
	local falling=a.fallSpeed or 0;a.fallSpeed=0
	-- Only a real drop costs speed. A standard or sprint jump lands below
	-- HardLandVelocity and keeps its momentum straight into the next step.
	local hard=falling>profile.HardLandVelocity
	a.landUntil=if hard then now+profile.HardLandRecovery else nil
	a.model:SetAttribute("MovementLandedAt",now)
	a.model:SetAttribute("MovementHardLanding",hard)
	c:effect("Land dust",a.root.Position-Vector3.new(0,2.8,0),a.color,Vector3.new(3,0.15,3),0.15)
end
-- (User 29/10, recorded match: "quand on saute et qu'on redescend avec un
-- coup".) Motor.step was the only place a landing was seen, and it does not
-- run while the body strikes, dodges, is stunned or takes a ground reaction:
-- a body that came down in one of those stayed "airborne" on the floor for up
-- to 1.7 s (air strikes thrown standing, air reactions on the ground). Every
-- frame, whatever the state, a body resting on the floor has landed - except
-- a thrown body (its flight lands itself), a wall, a plunging slam and the
-- first instants of a jump.
function Motor.settle(a,c,now)
	-- (Audit 29/10) Every way into the air gets a moment before it can be
	-- settled, whether or not it set takeoffUntil (a chase, an air channel and
	-- a vault set airborne on the floor and were landed on their first frame).
	if not a.airborne then a.airSince=nil;return false end
	a.airSince=a.airSince or now
	if a.wall or now<=(a.takeoffUntil or 0) or now-a.airSince<.15 then return false end
	local kind=a.reaction
	if kind=="Launched" or kind=="Juggled" or kind=="Knockback" or kind=="Knockdown" or kind=="WallSplat" or kind=="Spiked" or kind=="Grabbed" then return false end
	if a.state=="Active" and a.attackName=="Slam" then return false end
	if a.root.AssemblyLinearVelocity.Y>5 or not Motor.grounded(a,c) then return false end
	Motor.land(a,c,now)
	return true
end
function Motor.step(a,c,dt,now)
	local profile=Config.Movement
 donor(a,c)
	if a.ledge and Motor.stepLedge(a,c,now) then return false end
	if not a.wall then Motor.tryWall(a,c,now) end
	if Motor.stepWall(a,c,dt,now) then return false end
	-- (27/11) a body that left a wall it stood on any other way (a reset, a
	-- teleport): its own physics back
	if not a.wall and a.hum.PlatformStand then pcall(function() a.hum.PlatformStand=false end) end
	local vertical=a.root.AssemblyLinearVelocity.Y
	if vertical<0 then a.fallSpeed=math.max(a.fallSpeed or 0,-vertical) end
	local grounded=Motor.grounded(a,c)
	if grounded and a.airborne and now>(a.takeoffUntil or 0) and a.root.AssemblyLinearVelocity.Y<=5 then
		Motor.land(a,c,now)
	end
	-- (User 28/10, recorded match: 15 airborne flickers of 0.1-0.2 s under a
	-- stud while running.) Coyote time: an uneven floor (a grass patch, a
	-- stone, a step) that misses the ground ray for a frame or two does not
	-- make the body airborne; a real drop (falling past 10 studs/s) or a
	-- jump (which sets airborne itself) does.
	if grounded then a.ungroundedAt=nil
	elseif not a.airborne then
		a.ungroundedAt=a.ungroundedAt or now
		-- (Player agent: a light blow's small vertical push, 4-5 studs/s, lifted
		-- the body 0.3-0.4 stud for 0.2 s: it is a stagger, not a flight.)
		if now-a.ungroundedAt>.25 or math.abs(vertical)>14 then a.airborne=true;a.ungroundedAt=nil end
	end
 local movement,parkour=donor(a,c)
 a.grounded=grounded
 if parkour.step() then return false end
 local sprinting=movement.step(dt,grounded)
 -- Gravity fallback for server-owned actors with no client simulation. Real
 -- physics owns a falling root; this only pulls back a body that has stalled in
 -- the air, which is what used to leave a fighter hovering after a slam. When
 -- the solver already moved the root since the last step, applying it too would
 -- integrate gravity twice: a rocket hop, a crash landing, half the air time.
 local airY=a.root.Position.Y
 if not grounded and a.reaction==nil and not a.wall then
  local velocity=a.root.AssemblyLinearVelocity
  -- First airborne step only records: the solver gets one frame to show it is live.
  local stalled=a.fallbackAirY~=nil and math.abs(airY-a.fallbackAirY)<math.max(.005,math.abs(a.fallbackAirVY or 0)*dt*.25)
  if stalled then
   local fall=math.min(70,velocity.Y-Config.Movement.FallbackGravity*dt)
   -- (19/12, F2) swept: the feet stop on a roof as on the floor
   local _,_,under=Motor.sweep(a,c,Vector3.new(0,fall*dt,0),{params=paramsFor(a,c)})
   a.root.AssemblyLinearVelocity=Vector3.new(velocity.X,if under and fall<0 then 0 else fall,velocity.Z)
  end
  a.fallbackAirY=a.root.Position.Y;a.fallbackAirVY=a.root.AssemblyLinearVelocity.Y
 else
  a.fallbackAirY=nil;a.fallbackAirVY=nil
 end
 local locomotion=a.locomotion
 -- The awakening's speed bonus (speedScale) is part of the limit: the donor
 -- movement already asks for it, and clamping it back here cancelled it.
 local limit=(if sprinting then profile.SprintSpeed*(a.def.SprintScale or 1) else a.def.Speed)*(a.speedScale or 1)
 if a.state=="Guarding" then limit=Config.GuardSpeed
 elseif a.state=="TechniqueChannel" then limit=Config.ChannelSpeed
 elseif a.state=="Stunned" or a.state=="Defeated" or a.state=="Dodging" or a.state=="Pursuit" or a.state=="Rush" then limit=0
 -- (12/11, feel audit M1) The end of a blow walks no faster than the legs
 -- the ANIMATEUR gives it (Shared/StepSpeeds); AttackWalkSpeed until then.
 elseif a.state~="Neutral" then limit=StepSpeeds.recovery(a.fighterId,profile.AttackWalkSpeed) end
 -- Movement overhaul (Studio, real keys): a jump-in air strike with no air
 -- hold (nobody in reach) rides the leap: the attack walk cap braked a
 -- sprint leap from ~52 to ~12 studs/s mid-swing. It keeps its speed, never
 -- gains any.
 if a.airborne and (a.airHold or 0)<=now and ((a.pending and a.pending.spec and a.pending.spec.air) or (a.state=="Recovery" and a.airSwingUsed)) then
  limit=math.max(limit,(a.locomotion or Vector3.zero).Magnitude)
 end
 if a.aimIntent then
  -- Chase and slam supply their own continuous motion for this frame.
  Motor.move(a,c,a.aimIntent,dt)
  a.locomotion=Vector3.new(a.root.AssemblyLinearVelocity.X,0,a.root.AssemblyLinearVelocity.Z)
  a.hum.WalkSpeed=a.locomotion.Magnitude
  a.hum:Move(if a.locomotion.Magnitude>.01 then a.locomotion.Unit else Vector3.zero)
  a.model:SetAttribute("MovementBase","Kinetic")
  return grounded
 end
 if a.grabVictim then limit=math.min(limit,5) end
 if now<(a.landUntil or 0) then limit=math.min(limit,profile.HardLandSpeed) end
 -- Bodies do not collide (Combat:separate eases them apart): walking into the
 -- opponent stops at his surface instead of sliding round to his side, which
 -- also kept turning a held "toward" into "side" in the middle of a string.
 local other=a.target
 if other and other.health>0 and other.root and not a.airborne then
  local d=other.root.Position-a.root.Position
  local flat=Vector3.new(d.X,0,d.Z)
  if flat.Magnitude>.05 and flat.Magnitude<Motor.SURFACE and math.abs(d.Y)<4 then
   local n=flat.Unit
   local inward=locomotion:Dot(n)
   -- (User 29/10 playtest, flight recorder: 7 s of "free, stick held, not
   -- moving", 2.3 s at once, walking into a guarding opponent.) Walking into
   -- a body standing on its feet pushes it, as a fighting game's push boxes
   -- do: the walker keeps Config.Push.Share of its inward speed and the other
   -- body is carried along (Combat:separate keeps them apart). A body in a
   -- reaction, a throw or the air is still a wall.
   local pushable=other.reaction==nil and not other.airborne and not other.grabbedBy and not a.grabVictim
   local keep=if pushable then Config.Push.Share else 0
   if inward>0 then locomotion-=n*inward*(1-keep)*math.clamp((Motor.SURFACE-flat.Magnitude)/.6,0,1) end
  end
 end
	 if locomotion.Magnitude>limit then
	  if a.state~="Neutral" and limit==StepSpeeds.recovery(a.fighterId,profile.AttackWalkSpeed) and not a.airborne then
	   -- (Fluidity pass, user reference 28/10) A strike thrown on the move
	   -- does not brake the body to a walk in one frame: the run carries into
	   -- it and settles to the attack walk over ~0.1 s, the body keeps moving
	   -- under the blow instead of planting.
	   -- (12/11, feel audit M1) The excess is what the body really had last
	   -- frame, fading: the walk asks for its full speed again every frame, so
	   -- a fade worked out from this frame's ask held the body at the cap + 85 %
	   -- of the excess for the whole recovery (Sasuke 18 studs/s for a cap of
	   -- 14), and a body starting from rest got a run it never had.
	   local had=math.max(0,(a.walkGiven or 0)-limit)
	   locomotion=locomotion.Unit*(limit+math.min(locomotion.Magnitude-limit,had*math.exp(-dt/.06)))
	  else
	   locomotion=locomotion.Unit*limit
	  end
	 end
	 a.walkGiven=locomotion.Magnitude
	 a.locomotion=locomotion
	 a.hum.WalkSpeed=locomotion.Magnitude
	 a.hum:Move(if locomotion.Magnitude>.01 then locomotion.Unit else Vector3.zero,false)
 a.model:SetAttribute("MovementBase","Place1")
	return grounded
end
return Motor
