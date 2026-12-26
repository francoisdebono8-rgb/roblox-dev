-- Ninja Embodiment (DEC-027, SYS-001 sustained chakra): a technique that is a
-- state of the body, not a packet that plays itself.
--
--   prepare (the technique's channel) -> the state holds on the body (chakra
--   drains while it is kept) -> the body moves freely with it -> the next
--   strike releases it, shaped by the situation it is pressed in -> the world
--   or the opponent takes the consequence.
--
-- A technique opts in with data: `State = {...}` on its spec.
--   Time     seconds the state can be held
--   Drain    chakra per second while held (it ends when the chakra runs out)
--   Strike   the strike it releases into on the ground
--   Air      the strike out of the air (default: the shared drop strike)
--   Wall     the strike off a wall run (default: the shared wall dive)
--   AirVariant / WallVariant   the clip the client draws for those strikes
--   Dive     the air / wall strike ends in the floor: it marks it, hit or miss
--   Teach    a second cue while it is held (how the situation shapes it)
--   Damage   the released strike's damage
--   World    {contact, element}: how the world takes it (Server/WorldReaction)
--   Style    the contact style pushed to the client on release
--   Name     the cue
-- The state ends on release, on a blow taken, on a guard, when its time or
-- the chakra runs out (a fizzle). Nothing here names a fighter.
local BodyState={}

local function brawler() return require(script.Parent.Brawler) end

function BodyState.active(a,now)
	local s=a.bodyState
	return s~=nil and now<s.untilTime and s or nil
end

function BodyState.enter(c,a,spec,held)
	local st=held or spec.State
	a.bodyState={id=spec.Id,spec=spec,state=st,at=c.now,untilTime=c.now+(st.Time or 2)}
	c:cue(a,string.upper(st.Name or spec.Name or spec.Id).." • ATTACK TO RELEASE"..(if spec.Throw then " • TOOL TO THROW" else ""),.9)
	if st.Teach then
		local at=c.now
		c:schedule(c.now+.95,function()
			local s=a.bodyState
			if s and s.at==at and a.health>0 then c:cue(a,string.upper(st.Name or spec.Id).." • "..st.Teach,1.1) end
		end)
	end
	brawler().event(c,a,"State:"..spec.Id)
	c:pushImpact(a.root.Position,st.Style or "chidori",false,{owner=a.id,state=spec.Id,phase="form"})
end

function BodyState.finish(c,a,why)
	local s=a.bodyState
	if not s then return end
	a.bodyState=nil
	if why~="release" then
		brawler().event(c,a,"StateEnd:"..why)
		if why=="fizzle" then c:cue(a,string.upper(s.state.Name or s.id).." • FADED",.6) end
	end
end

-- Per frame: the drain, the time limit, and what breaks the state.
function BodyState.step(c,a,dt)
	local s=a.bodyState
	if not s then return end
	if a.health<=0 or c.match.phase~="Duel" then a.bodyState=nil;return end
	if a.reaction or a.state=="Stunned" then BodyState.finish(c,a,"broken");return end
	if a.state=="Guarding" then BodyState.finish(c,a,"guard");return end
	a.chakra=math.max(0,a.chakra-(s.state.Drain or 0)*dt)
	if c.now>=s.untilTime or a.chakra<=0 then BodyState.finish(c,a,"fizzle") end
end

-- The strike press while the state holds: the state's strike, shaped by the
-- situation (off a wall: a dive; out of the air: a drop; running: it carries
-- the run). Returns the request's result, or nil when the state does not
-- answer this press.
function BodyState.release(c,a,action)
	local s=BodyState.active(a,c.now)
	if s and action=="Tool" and s.spec.Throw and not a.wall then return BodyState.throw(c,a,s) end
	if not s or (action~="Attack" and action~="Heavy") then return nil end
	if a.state~="Neutral" and a.state~="Recovery" and a.state~="Dodging" and a.state~="TechniqueRecovery" and a.state~="TechniqueActive" then return nil end
	local Brawler=brawler()
	local st=s.state
	local Motor=require(script.Parent.Motor)
	local move,shape=st.Strike or "Light3","ground"
	if a.wall then
		Motor.detach(a,c.now,false)
		move,shape=st.Wall or "WallDive","wall"
	elseif a.airborne then
		move,shape=st.Air or "DropStrike","air"
	end
	local runSpeed=a.locomotion and a.locomotion.Magnitude or 0
	a.state="Neutral";a.untilTime=c.now;a.evade=nil
	Brawler.breakString(a,a.airborne==true)
	BodyState.finish(c,a,"release")
	local ok=Brawler.start(c,a,move,true)      -- (out of the air: he comes down with it, whoever he is)
	local p=a.pending
	if ok==false or not p then return ok end
	p.spec.damage=st.Damage or p.spec.damage
	p.spec.world=st.World
	p.state=s.id
	-- A held Rasengan releases as the Rasengan (its own reaction, impulse and
	-- look); a held Chidori as the thrust it names.
	if st.Reaction then p.spec.reaction=st.Reaction end
	if st.Impulse then p.spec.impulse=if shape=="air" then Vector3.new(0,-70,16) else st.Impulse end
	if st.Stun then p.spec.stun=st.Stun end
	if st.Rasengan then
		p.rasengan=true
		if shape=="ground" then p.spec.travel=math.max(p.spec.travel,10);a.travelRemaining=math.max(a.travelRemaining or 0,p.spec.travel) end
	end
	a.attackVariant=(shape=="air" and st.AirVariant) or (shape=="wall" and st.WallVariant) or st.Variant or s.id
	a.lastAttack=c.now
	if shape=="ground" and runSpeed>8 then
		-- Released out of a run: the run is in the thrust.
		local need=runSpeed*(p.spec.travelTime or .3)*.9
		if need>p.spec.travel then p.spec.travel=need;a.travelRemaining=need end
	end
	-- (05/11, lot 3) A dive ends in the floor: when the lunge is over the
	-- ground under the body takes it (a lightning crater), hit or miss.
	if st.Dive and shape~="ground" then
		local serial=a.attackSerial
		c:schedule(c.now+p.spec.startup+math.max(p.slamWindow or 0,.16)+.03,function()
			if a.health<=0 or a.attackSerial~=serial then return end
			local hit=workspace:Raycast(a.root.Position,Vector3.new(0,-7,0),c:rayParams(true))
			if not hit then return end
			c:pushImpact(hit.Position+Vector3.new(0,.4,0),st.Style or "chidori",true,{owner=a.id,state=s.id,phase="land"})
			require(script.Parent.WorldReaction).impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=(st.Damage or 20)*3,
				contact=(st.World and st.World.contact) or "energy",element=st.World and st.World.element,direction=Vector3.new(0,-1,0),source=a.id})
			Brawler.event(c,a,"Dive:"..s.id)
		end)
	end
	Brawler.event(c,a,"Release:"..s.id);Brawler.event(c,a,"Release:"..shape)
	if st.Event then Brawler.event(c,a,st.Event) end
	c:pushImpact(a.root.Position,st.Style or "chidori",true,{owner=a.id,state=s.id,phase="release",shape=shape})
	c:cue(a,string.upper(st.Name or s.id),.6)
	-- The risk, said to both: a release that touched nothing (not even a
	-- guard) leaves the body open for its whole recovery.
	local serial=a.attackSerial
	c:schedule(c.now+p.spec.startup+p.spec.active+.02,function()
		if a.health<=0 or a.attackSerial~=serial or a.hitConfirmed or a.state~="Recovery" or (a.clashedAt or -10)>c.now-1 then return end
		c:cue(a,string.upper(st.Name or s.id).." • MISSED • OPEN",.8)
		if a.target and a.target.health>0 then c:cue(a.target,string.upper(st.Name or s.id).." MISSED • PUNISH",.8) end
		Brawler.event(c,a,"StateMissed:"..s.id)
	end)
	return ok
end

-- (21/11, DEC-045) The top of Naruto's tree (SkillTrees RasenganThrow, the
-- technique's Throw): the state held in the hand is thrown with the tool. It
-- flies (projectile kind "rasengan", drawn by the ANIMATEUR's TransformFX;
-- the arm plays <fighter>.RasenganThrow as a throw) and lands as the strike
-- would: its damage, reaction, impulse and stun.
BodyState.THROW={Speed=72,Range=44,Radius=1.3,Release=.22}
function BodyState.throw(c,a,s)
	if a.state~="Neutral" and a.state~="Recovery" and a.state~="Dodging" and a.state~="TechniqueRecovery" and a.state~="TechniqueActive" then return nil end
	if a.throwing then return false,"Throwing" end
	local st=s.state
	local T=BodyState.THROW
	a.state="Neutral";a.untilTime=c.now;a.evade=nil
	BodyState.finish(c,a,"release")
	a.neutralToolAt=c.now+.6
	c:beginThrow(a,{kind="Rasengan",release=T.Release,count=1,aim=a.target and a.target.root.Position,fire=function(_,aim)
		local p=c:projectile(a,aim,T.Speed,T.Range,st.Damage or 20,"rasengan",nil,{radius=T.Radius,reaction=st.Reaction or "Knockback",
			impulse=st.Impulse or Vector3.new(0,22,74),stun=st.Stun or .6,style=st.Style})
		p.state=s.id
	end})
	local Brawler=brawler()
	Brawler.event(c,a,"Release:"..s.id);Brawler.event(c,a,"Release:throw")
	c:cue(a,string.upper(st.Name or s.id).." • THROWN",.6)
	return true
end

function BodyState.snapshot(a,now)
	local s=a.bodyState
	if not s or now>=s.untilTime then return nil end
	return {id=s.id,remaining=s.untilTime-now}
end

return BodyState
