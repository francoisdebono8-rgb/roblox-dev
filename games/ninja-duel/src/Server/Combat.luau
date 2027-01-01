local Shared = game:GetService("ReplicatedStorage").NinjaDuel
local Config = require(Shared.Config)
local StepSpeeds = require(Shared.StepSpeeds)
local Fighters = require(Shared.Fighters)
local SealJutsu = require(Shared.SealJutsu)
local Rules = require(Shared.Rules)
local World = require(script.Parent.World)
local Motor = require(script.Parent.Motor)
local DuelQuery = require(script.Parent.DuelQuery)
local Animation = require(script.Parent.Animation)
local Techniques = require(script.Parent.Techniques)
-- Reusable technique families and fighter traits (roster breadth pass).
local Families = require(script.Parent.Families)
local SealKits = require(script.Parent.SealKits)
-- (06/11) Kakashi's Sharingan copy: the jutsu cast in front of him.
local Copy = require(script.Parent.Copy)
local Ultimates = require(script.Parent.Ultimates)
local LastJutsu = require(script.Parent.LastJutsu)
local Interactions = require(script.Parent.Interactions)
local Looks = require(Shared.Looks)
local Brawler = require(script.Parent.Brawler)
local WorldReaction = require(script.Parent.WorldReaction)
local BodyState = require(script.Parent.BodyState)
-- Bodies that are not actors (Naruto's shadow clones): stepped, struck,
-- cleared and sent with the duel (Server/Bodies).
local Bodies = require(script.Parent.Bodies)
local Bangla = require(script.Parent.BanglaCombat)
local Evade = require(script.Parent.BanglaEvade)
local HitDetection = require(script.Parent.VelmoraHitDetection)
local Defense = require(script.Parent.VelmoraDefense)
-- Persistent typed zones (wind lanes, updrafts) beside the burning hazards.
local Zones = require(script.Parent.Zones)
-- (21/11, DEC-045) the ninja's tree in the fight (def.Ninja): infusions, tools.
local NinjaArts = require(script.Parent.NinjaArts)
local Combat = {}; Combat.__index = Combat
function Combat.new(match)
	return setmetatable({match=match,now=0,actors={},effects={},projectiles={},hazards={},historyAt=0,impacts={},impactSerial=0,projectileSerial=0},Combat)
end
-- Where a thrown or breathed object physically leaves the body. Server-side
-- approximation of the animated hand/mouth so the projectile's first frame is
-- where the throwing arm actually is, not the middle of the chest.
local LAUNCH={
	Kunai={side=1.15,up=.95,forward=1.1},MarkedKunai={side=1.15,up=1.05,forward=1.1},Palm={side=.2,up=.9,forward=1.9},Ground={side=0,up=-2.2,forward=2.2},
	Shuriken={side=-1.1,up=.9,forward=1.2},Fireball={side=0,up=2.1,forward=2.6},Wind={side=.6,up=1,forward=2.2},
}
function Combat.launchPoint(a,kind)
	local spec=LAUNCH[kind] or {side=0,up=.6,forward=1.4}
	local cf=a.root.CFrame
	return cf.Position+cf.RightVector*spec.side+Vector3.yAxis*spec.up+cf.LookVector*spec.forward
end
-- `kit` (optional) is a validated skill build from SkillBuilds: its own copy
-- of the definition and move graph with the active nodes applied. Without one
-- the actor reads Fighters/MoveGraphs directly: today's fighter, unchanged.
function Combat:add(id,model,hum,root,joints,definition,kit)
	assert(kit==nil or kit.fighterId==definition,"Skill build does not belong to "..tostring(definition))
	local def = if kit then kit.def else Fighters[definition]
	if kit then hum.MaxHealth=def.Health;hum.Health=def.Health;hum.WalkSpeed=def.Speed end
	local a = { id=id,fighterId=definition,model=model,hum=hum,root=root,joints=joints,def=def,health=def.Health,
		graph=kit and kit.graph,build=kit and {nodes=table.clone(kit.nodes),spent=kit.spent,bracket=kit.bracket},
		chakra=def.Chakra or Config.Chakra,state="Neutral",untilTime=0,lockUntil=0,cooldowns={},move=Vector3.zero,
		combo=0,lastAttack=-10,readUntil=0,illusionUntil=0,bonusUntil=0,dodgeUntil=0,invulnerableUntil=0,
		color=Color3.fromRGB(table.unpack(def.Color)),guardHeld=false,lastMove=0, cue="",cueUntil=0,
		locomotion=Vector3.zero,sprinting=false,airborne=false,airDodgeUsed=false,landUntil=0,
		pursuitUntil=0,travelRemaining=0,travelDirection=Vector3.zero,chainOpen=false,hitConfirmed=false,airHold=0,
		subCharges=Config.Substitution.Charges,subCooldown=0,subRegenAt=math.huge,lastHurt=-10,neutralToolAt=0,wall=nil,wallNext=0,
		comboHits=0,comboDamage=0,anchors={},
		shieldCharges=def.SandShield and def.SandShield.Charges or 0,shieldRegenAt=0 }
	table.insert(self.actors,a)
	Defense.init(a)
	-- The client motion engine owns every pose. Server Animator tracks (Roblox
	-- default walk/run/idle, donor punches) replicate to clients and overwrote
	-- that motion, so they only play when explicitly enabled.
	if Config.DonorAnimations then Animation.attach(a) end
	return a
end
-- The tournament stage is round: positions are held inside a circle so no
-- corner of the old square limit reaches into the stands.
-- (27/11, passe 4: « les dégâts, ça doit être visuel »; the OUTILLEUR's
-- bodies held in mid-air at the edge of a street's ring) How far a body goes
-- from the duel's centre: in a street, a little past the ring, so a body
-- thrown out reaches the houses round it and breaks in (WorldReaction.breach)
-- instead of stopping on an unseen wall; the ring stays the fight's ground.
function Combat:reach()
	local r=self.match.radius or Config.ArenaRadius
	local site=self.match.site
	-- (01/01/2027) `over`: a place where less than that is free round the ring (Server/Forest: giants' trunks)
	if self.match.radius and site and site.street then r+=site.over or Config.World.StreetOverflow end
	return r
end
function Combat:clamp(p)
	-- (14/11, a duel in Konoha) a master's ground has its own radius.
	local o=self.match.origin; local r=self:reach()
	local flat=Vector3.new(p.X-o.X,0,p.Z-o.Z)
	if flat.Magnitude>r then flat=flat.Unit*r end
	return Vector3.new(o.X+flat.X,math.clamp(p.Y,o.Y+3,o.Y+Config.ArenaHeight),o.Z+flat.Z)
end
-- (12/11, feel audit M5; the ANIMATEUR's arrivals) A body that travels on its
-- own - a teleport jutsu (Lightning Strike, Lightning Cut, Dynamic Entry, the
-- Flying Thunder God, a chakra-flow step), a signature dash (the re-entry rush
-- of each fighter, Temari's wind step) - says where from, where to, when it
-- left and when it arrived:
--   a.travel = {serial, kind = "teleport" | "dash", id (the jutsu's Id or the
--     dash style's name), from, to, t0, t1 (planned arrival), arrivedAt}
--   sent in the duel state (`travel`, Combat:travelView) while it runs and for
--   Config.Travel.Show s after the arrival, and as impacts "travel" (phase
--   "depart", then "arrive"). A blow taken on the way ends it (Brawler.react).
function Combat:travelStart(a,kind,id,from,to,duration)
	a.travelSerial=(a.travelSerial or 0)+1
	duration=math.max(0,duration or 0)
	a.travel={serial=a.travelSerial,kind=kind,id=id,from=from,to=to,t0=self.now,t1=self.now+duration}
	self:pushImpact(from,"travel",false,{owner=a.id,fighter=a.fighterId,phase="depart",kind=kind,id=id,from=from,to=to,duration=duration,serial=a.travelSerial})
	if duration<=0 then self:travelArrive(a) end
end
function Combat:travelArrive(a)
	local t=a.travel
	if not t or t.arrivedAt then return end
	t.arrivedAt=self.now;t.to=a.root.Position
	self:pushImpact(a.root.Position,"travel",false,{owner=a.id,fighter=a.fighterId,phase="arrive",kind=t.kind,id=t.id,from=t.from,to=t.to,serial=t.serial})
end
-- What the client gets: nil when nothing travels (or arrived long ago).
function Combat:travelView(a)
	local t=a.travel
	if not t then return nil end
	-- (a dash cut short some way the arrival did not see: it arrived where it is)
	if not t.arrivedAt and self.now>t.t1+.5 then self:travelArrive(a) end
	if t.arrivedAt and self.now-t.arrivedAt>Config.Travel.Show then a.travel=nil;return nil end
	return {serial=t.serial,kind=t.kind,id=t.id,from=t.from,to=t.to,elapsed=self.now-t.t0,
		arriveIn=if t.arrivedAt then 0 else math.max(0,t.t1-self.now),arrived=if t.arrivedAt then self.now-t.arrivedAt else nil}
end
function Combat:relocate(a,p)
	-- A real teleport (seal, substitution, setup): the client snaps on it and
	-- smooths everything else.
	a.warpSerial=(a.warpSerial or 0)+1
	a.ledge=nil -- (a teleport ends a climb onto a ledge: Motor.stepLedge)
	local look=a.root.CFrame.LookVector
	a.model:PivotTo(CFrame.lookAt(self:clamp(p),self:clamp(p)+Vector3.new(look.X,0,look.Z)))
	a.root.AssemblyLinearVelocity=Vector3.zero
end
-- (19/11, OUTILLEUR's two-player test in Studio: after Minato's blows a body
-- stayed more than 30 s on the roof of Ichiraku's stand, every direction
-- refused, the other unable to reach it) A living body that asks to move,
-- stands above the duel's floor and has not moved for UNSTICK_AFTER seconds
-- is put back on the floor: the first spot toward the centre of the duel's
-- ground whose ground is the floor itself, else the centre. Duels in the
-- village only (Combat:updateActor), where roofs and stalls are in reach.
Combat.UNSTICK_AFTER=2.5
Combat.UNSTICK_ABOVE=4.2
Combat.UNSTICK_MOVED=1
function Combat:unstick(a,now)
	local p=a.root.Position
	local o=self.match.origin
	local asks=a.move~=nil and Vector3.new(a.move.X,0,a.move.Z).Magnitude>.5
	if a.health<=0 or a.wall or not asks or p.Y<o.Y+Combat.UNSTICK_ABOVE then a.stuckAt=nil;a.stuckSince=nil;return false end
	if not a.stuckAt or (p-a.stuckAt).Magnitude>Combat.UNSTICK_MOVED then a.stuckAt=p;a.stuckSince=now;return false end
	if now-a.stuckSince<Combat.UNSTICK_AFTER then return false end
	local params=self:rayParams(true)
	local flat=Vector3.new(o.X-p.X,0,o.Z-p.Z)
	local dir=if flat.Magnitude>.1 then flat.Unit else Vector3.xAxis
	local spot=nil
	for k=0,math.ceil(flat.Magnitude/2) do
		local q=Vector3.new(p.X,o.Y,p.Z)+dir*math.min(k*2,flat.Magnitude)
		local hit=workspace:Raycast(q+Vector3.new(0,40,0),Vector3.new(0,-50,0),params)
		if hit and hit.Position.Y<=o.Y+1.5 then spot=Vector3.new(q.X,o.Y+3,q.Z);break end
	end
	self:relocate(a,spot or o+Vector3.new(0,3,0))
	a.airborne=false;a.airHold=0;a.reaction=nil;a.reactionVelocity=nil;a.groundPose=nil
	a.stuckAt=nil;a.stuckSince=nil
	a.model:SetAttribute("Unstuck",now)
	return true
end
function Combat:rayParams(excludeActors)
	local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
	local exclude={self.match.effects}
	if excludeActors then for _,a in self.actors do table.insert(exclude,a.model) end end
	params.FilterDescendantsInstances=exclude
	return DuelQuery.apply(params)
end
function Combat:overlapParams()
	local p=OverlapParams.new(); p.FilterType=Enum.RaycastFilterType.Exclude
	local exclude={self.match.effects}; for _,a in self.actors do table.insert(exclude,a.model) end
	p.FilterDescendantsInstances=exclude; return DuelQuery.apply(p)
end
function Combat:lineOfSight(a,b)
	local delta=b.root.Position-a.root.Position
	return workspace:Raycast(a.root.Position,delta,self:rayParams(true)) == nil
end
-- `from` (optional): the frame a strike is thrown from when another body
-- carries it out (Bodies.bind); the attacker's own root otherwise.
function Combat:targetValid(a,b,range,facing,from)
	if not b or b.health<=0 then return false end
	local roots={};for _,candidate in self.actors do table.insert(roots,candidate.root) end
	local angle=math.deg(math.acos(math.clamp(facing,-1,1)))
	-- Resolve each active-window sample against the newest recorded pose; the short
	-- history keeps interpolation stable without freezing a target at button-down.
	local root=HitDetection.resolve(a.root,range,angle,if from then from.Position else a.root.Position,if from then from.LookVector else a.root.CFrame.LookVector,self.now,roots,self.match.effects)
	return root==b.root
end
-- Server effects are logical markers only (anchor, echo, hitbox lifetimes).
-- Everything the player sees is drawn by the client from the snapshot and the
-- contact feed; the old translucent neon blocks read as debug geometry.
function Combat:effect(name,p,color,size,lifetime)
	local v=World.part(self.match.effects,name,size,CFrame.new(p),color,Enum.Material.Neon)
	v.CanCollide=false; v.CanQuery=false; v.CanTouch=false; v.Transparency=1; v.CastShadow=false
	table.insert(self.effects,{part=v,expires=self.now+lifetime})
	return v
end
function Combat:addHazard(a,position,radius,duration,damage,kind)
	local hazard={a=a,position=position,radius=radius,expires=self.now+duration,damage=damage,kind=kind,lastHit={}}
	table.insert(self.hazards,hazard)
	return hazard
end
-- Hitstop budget by impact weight. Only the defender stops, and only briefly:
-- freezing both actors on every light made a normal combo read as
-- move -> stop -> move -> stop.
local HITSTOP={light=0,air=0,block=.01,finisher=.05,launcher=.06,parry=.075,slam=.09,jutsu=.065,default=.025}
Combat.Hitstop=HITSTOP
-- Studs/s the stick drifts a body through the end of a recovery (DEC-031).
Combat.RECOVERY_DRIFT=8
function Combat:applyHitstop(attacker,victim,style,heavy)
	local stop=HITSTOP[style] or (if heavy then HITSTOP.default else 0)
	if stop<=0 then return stop end
	victim.hitstopUntil=math.max(victim.hitstopUntil or 0,self.now+stop)
	-- The attacker only joins on a genuinely heavy contact.
	if heavy then attacker.hitstopUntil=math.max(attacker.hitstopUntil or 0,self.now+stop*.5) end
	return stop
end
-- Short feed of contacts that actually happened. Snapshots carry it so the
-- client can layer sound and VFX on the real contact frame, never on the press.
-- Shortest channel the tutorial's interrupt step shows.
Combat.TRAINING_CHANNEL=.75
function Combat:pushImpact(position,style,heavy,extra)
	local feed=self.impacts or {}
	self.impacts=feed
	self.impactSerial=(self.impactSerial or 0)+1
	local role="neutral"
	for _,actor in self.actors do
		if actor.root and (actor.root.Position-position).Magnitude<4.5 then
			role=if actor.health>0 then "victim" else "neutral"
			break
		end
	end
	local entry={style=style,at=self.now,position=position,heavy=heavy==true,serial=self.impactSerial,role=role}
	-- Optional context (projectile id, surface normal, teleport endpoints, owner)
	-- so the client can finish the exact object it was drawing.
	if extra then for k,v in extra do entry[k]=v end end
	-- (06/11) the ground under a contact that weighs something keeps it
	pcall(WorldReaction.contact,self,entry)
	table.insert(feed,entry)
	while #feed>12 do table.remove(feed,1) end
	-- Contacts are worth a snapshot now rather than at the next 50 ms tick.
	self.urgent=true
	return self.impactSerial
end
function Combat:cue(a,message,duration)
	a.cue=message; a.cueUntil=self.now+(duration or 1.1)
	if self.match.onCue then self.match.onCue(a,message) end
end
-- (FEEL 05/11, AVANT defect 3) A quiet line for presses that did nothing:
-- the loud cue band keeps the decisive moments, this one says why a button
-- was not answered (the client shows it small, under the band, for half a
-- second). It never replaces the loud cue.
function Combat:quiet(a,message,duration)
	a.quiet=message;a.quietUntil=self.now+(duration or .6);a.quietSerial=(a.quietSerial or 0)+1
end
function Combat:setState(a,state,duration)
	a.state=state; a.untilTime=self.now+duration
	if state=="Stunned" then a.strikeCarry=nil end
	-- Chain and cancel windows belong to the attack recovery that computes them
	-- right after this call; any other state change must not inherit stale ones
	-- (a substitution or awaken recovery used to open a string-cancel). The
	-- same holds for a re-engage arrival (Brawler.arrive sets it after this).
	a.chainOpen=false; a.recoveryCancelAt=nil; a.arrivalRecovery=nil
end
-- (03/11) Gaara's shield comes back on a clock: with every blow scaled down
-- (Config.DamageScale, longer rounds) it would come back more often per blow
-- and he won 82 % of the AI matrix. It slows by the same factor.
function Combat.shieldRegen(shield)
	return shield.Regen/(Config.DamageScale or 1)
end
-- Strikes that crack Gaara's sand shield outright (the rest each cost a charge).
local SHIELD_BREAKERS={SandHand=true,SandFist=true,Heavy=true,Launcher=true,Light3=true,Slam=true,KneeStrike=true,FlyingKick=true,PalmThrust=true,CounterPalm=true,WallDive=true,SandPillar=true}
-- Damage over time (burning ground, a burning wire): chip damage that never
-- stuns, interrupts, scales or confirms anything. Through Combat:damage a body
-- standing in fire was re-stunned every 0.48 s (its action cancelled), every
-- tick filled the combo counter and its scaling (one fire shuriken read
-- "8 HITS, next x0.35" in Studio) and Gaara's shield spent itself on flames.
function Combat:chip(attacker,victim,amount)
	if self.match.phase~="Duel" or self.match.finishing or victim.health<=0 or attacker.health<=0 then return false end
	if (victim.rotationUntil or 0)>self.now or victim.invulnerableUntil>self.now then return false end
	if (attacker.awakenUntil or 0)>self.now then amount*=Combat.awakeScale(attacker,"Damage",self.now) end
	amount*=Config.DamageScale or 1
	-- (21/11, DEC-047) the first combat's novice hits softer (Server/Coach).
	amount*=attacker.outScale or 1
	victim.health=math.max(victim.healthFloor or 0,victim.health-amount); victim.hum.Health=math.max(1,victim.health)
	if self.damageLog then table.insert(self.damageLog,{t=self.now,by=attacker.fighterId,amount=amount,tag=self.damageTag or "chip",hits=victim.comboHits}) end
	if victim.health<=0 then
		Brawler.releaseGrab(victim); victim.reaction=nil
		victim.state="Defeated"; victim.pending=nil; victim.move=Vector3.zero
		victim.koStyle="light";victim.koAirborne=victim.airborne==true
		self.match.finish(attacker,victim)
	end
	return true
end
-- (pure) Whether a body on a wall stays on it under a blow: standing on it
-- (not running), and a light blow.
function Combat.staysOnWall(victim,heavy)
	return victim.wall~=nil and victim.wall.mode=="stand" and not heavy
end
function Combat:damage(attacker,victim,amount,heavy,readEligible)
	if self.match.phase~="Duel" or self.match.finishing or victim.health<=0 or attacker.health<=0 then return false end
	-- Inside Rotation nothing reaches Neji; the dome answers on its own step.
	if (victim.rotationUntil or 0)>self.now then return false end
	-- A buff that takes blows (Families Buff Hits: Gaara's Sand Armor).
	local armour=victim.buff
	if armour and self.now<armour.untilT and armour.spec.Hits and (victim.buffHits or 0)>0 then
		victim.buffHits-=1
		if victim.buffHits<=0 then armour.untilT=self.now end
		attacker.hitConfirmed=true
		local face=(attacker.root.Position-victim.root.Position)*Vector3.new(1,0,1)
		face=if face.Magnitude>.1 then face.Unit else victim.root.CFrame.LookVector
		self:pushImpact(victim.root.Position+face*1.6,"sandshield",victim.buffHits<=0,{owner=victim.id,direction=face})
		self:cue(victim,string.upper(armour.spec.Name)..(if victim.buffHits>0 then " • 1 LEFT" else " • GONE"),.5)
		Brawler.event(self,victim,"ArmorAbsorb")
		return false
	end
	-- A counter stance (Families Counter) answers the blow before any defence.
	if Families.beforeHit(self,attacker,victim,readEligible) then return false end
	-- (27/11, passe 4, François: « les combats au mur, on doit pouvoir vraiment
	-- se fighter et continuer le combat sur un mur ») a body standing on a wall
	-- takes a light blow there and stays on it; what throws (the heavy, and
	-- Brawler.react's Knockback, Launched, Knockdown...) takes it off.
	if victim.wall and not Combat.staysOnWall(victim,heavy) then Motor.detach(victim,self.now,false) end
	-- A blade is judged from where it came from (a redirected shuriken reaches
	-- the flank even when the thrower stands in front).
	local delta=(self.hitOrigin or attacker.root.Position)-victim.root.Position
	local frontal=delta.Magnitude<0.1 or victim.root.CFrame.LookVector:Dot(delta.Unit)>0.15
	-- Byakugan: the guard covers every side but a narrow blind spot behind.
	if victim.def.Byakugan and delta.Magnitude>=0.1 then
		local full=(victim.awakenUntil or 0)>self.now and victim.def.Awakening and victim.def.Awakening.NoBlindSpot
		frontal=full or victim.root.CFrame.LookVector:Dot(delta.Unit)>-victim.def.Byakugan.BlindSpot
	end
	-- Sharingan tracking: a raised guard follows a teleport instead of being crossed up.
	local eye=victim.def.Sharingan
	if eye and victim.def.SharinganAwake and (victim.awakenUntil or 0)<=self.now then eye=nil end
	if not frontal and eye and victim.guardHeld and attacker.teleportAt and self.now-attacker.teleportAt<.7 then
		frontal=true
		local flat=Vector3.new(delta.X,0,delta.Z)
		if flat.Magnitude>.1 then victim.root.CFrame=CFrame.lookAt(victim.root.Position,victim.root.Position+flat) end
		self:cue(victim,"SHARINGAN • TRACKED",.7)
	end
	-- Sharingan Read: the blow is seen coming (VelmoraDefense.read).
	if readEligible and frontal and victim.readUntil>self.now then return Defense.read(self,attacker,victim) end
	-- Gaara's sand shield stops the hit by itself while it has charges.
	local shield=victim.def.SandShield
	-- Not while he is attacking or recovering from it: a whiffed lash is the opening.
	-- The sand covers his front and flanks, not his back: a blow that gets
	-- round him (a teleport, an angle, a clone) is the way past it, so he is
	-- punishable when bypassed instead of absorbing every basic string.
	local covered=delta.Magnitude<0.1 or victim.root.CFrame.LookVector:Dot(delta.Unit)>(shield and shield.Cover or -1)
	if shield and covered and (victim.shieldCharges or 0)>0 and victim.state~="Startup" and victim.state~="Active" and victim.state~="Recovery" and victim.state~="Stunned"
		and not victim.reaction and not victim.grabbedBy and victim.invulnerableUntil<=self.now then
		local breaking=heavy or amount>=shield.Break or SHIELD_BREAKERS[attacker.attackName or ""]==true
		-- A new fighter's strike carries the flag in its own data (Attacks
		-- breaksShield: Rock Lee's rising kick and spinning dash kick).
		breaking=breaking or (attacker.pending~=nil and attacker.pending.kind=="Brawl" and attacker.pending.spec.breaksShield==true)
		-- Wind scatters sand (TEMARI.md §11): a contact flagged by its source
		-- (Combat.shieldBreak, set around the damage: Temari's scythe and gust).
		breaking=breaking or self.shieldBreak==true
		victim.shieldCharges=if breaking then 0 else victim.shieldCharges-1
		victim.shieldRegenAt=self.now+Combat.shieldRegen(shield)
		-- The sand absorbs the blow but the string keeps its rhythm: pressing on
		-- (light, light, third hit) is how the shield is cracked.
		attacker.hitConfirmed=true
		local face=if delta.Magnitude>.1 then delta.Unit else victim.root.CFrame.LookVector
		-- (14/11, FILM10 F10-2) the thrown thing the sand caught (a kunai stays planted in it)
		self:pushImpact(victim.root.Position+face*1.6,"sandshield",breaking,{owner=victim.id,direction=face,thrown=self.thrownHit and self.thrownHit.kind or nil})
		Brawler.event(self,victim,"SandShield")
		if breaking then
			self:setState(victim,"Stunned",.5)
			self:cue(victim,"SAND SHIELD BROKEN",.8);self:cue(attacker,"SAND SHIELD BROKEN",.8)
		else self:cue(victim,"SAND SHIELD",.4) end
		return false
	end
	local counterBefore=victim.counterUntil
	local outcome,resolved=Defense.resolve(self,attacker,victim,amount,frontal,readEligible)
	-- Skill build (Mirage Reflex): the read that just opened a Sharingan counter
	-- also leaves a genjutsu decoy while awakened.
	if (outcome=="Evaded" or outcome=="Parried") and victim.counterUntil~=counterBefore then self:reflexEcho(victim,attacker) end
	-- A guard break keeps its full stun through the melee reaction that follows.
	if outcome=="GuardBreak" then victim.stunFloorUntil=victim.untilTime end
	if outcome=="Evaded" then Brawler.event(self,victim,"Evaded");self:cue(victim,"EVADED");return false end
	if outcome=="Parried" then
		Brawler.event(self,victim,"Parry")
		if readEligible then Brawler.event(self,attacker,"Parried") end
		local style=if readEligible then "parry" else "deflect"
		victim.impactStyle=style;victim.impactAt=self.now
		self:pushImpact(victim.root.Position,style,false)
		self:effect("Parry",victim.root.Position,Color3.fromRGB(255,236,145),Vector3.new(3.8,3.8,3.8),.16)
		if readEligible then self:parryRider(victim,attacker) end
		return false
	end
	amount=resolved
	local guarded=outcome=="Blocked"
	-- (Stage 6) lightning into a body standing in the water: harder, and the
	-- current holds it a moment (Interactions).
	local conducted=false
	if not guarded then amount,conducted=Interactions.damage(self,attacker,victim,amount) end
	if conducted then victim.stunFloorUntil=math.max(victim.stunFloorUntil or 0,self.now+Interactions.CONDUCT.Stun) end
	if guarded then
		self:cue(victim,"GUARDED")
	else
		local interrupted=Rules.interruptible(victim)
		local protected= victim.state=="TechniqueChannel" and victim.pending and not victim.pending.spec.Interruptible
		-- (User 29/10 playtest, flight recorder: Itachi's shuriken volleys, 5-6
		-- blades of 2 HP, re-stunned the body on every blade: 0.8-2.9 s without
		-- control, "je peux plus bouger".) Thrown objects share a stun budget:
		-- the first blade flinches, the blades after it inside
		-- Config.ProjectileStun.Window only add damage (no stun, nothing
		-- cancelled), so a volley is one flinch, not a lock. A channel
		-- interrupt still interrupts; a heavy thrown object is a real blow.
		local stun=if interrupted then Config.InterruptStun else Config.HitStun
		local thrown=self.thrownHit
		if thrown and not heavy and not interrupted and (thrown.damage or 0)<Config.ProjectileStun.Heavy then
			local tune=Config.ProjectileStun
			if self.now-(victim.projectileStunAt or -10)<tune.Window then protected=true
			else victim.projectileStunAt=self.now;stun=math.min(stun,tune.Stun) end
		end
		-- Super armour (a Heavy buff): a light blow lands but does not stop him.
		protected=protected or Families.withstands(victim,self.now,heavy,amount)
		if not protected then
			Brawler.releaseGrab(victim)
			victim.pending=nil; victim.readUntil=0; victim.guardHeld=false
			if outcome~="GuardBreak" then self:setState(victim,"Stunned",stun) end
			if interrupted then victim.stunFloorUntil=victim.untilTime end
			if interrupted then victim.interruptedAt=self.now; Brawler.event(self,attacker,"Interrupt"); self:cue(victim,"INTERRUPTED"); self:cue(attacker,"CHANNEL INTERRUPTED") end
		end
	end
	if attacker.bonusUntil>self.now then amount*=1.35; attacker.bonusUntil=0 end
	if (attacker.awakenUntil or 0)>self.now then amount*=Combat.awakeScale(attacker,"Damage",self.now) end
	-- Buffs and armour (Families): outgoing and incoming.
	amount*=Families.damageScale(attacker,victim,self.now)
	-- An awakening with a price (the Curse Mark): the body that carries it takes more.
	if (victim.awakenUntil or 0)>self.now and victim.def.Awakening then amount*=1+(victim.def.Awakening.Vulnerability or 0) end
	-- Combo scaling: the opening hits of a combo land in full, every later hit
	-- is worth less. Long routes stay possible; they just stop being lethal.
	if not guarded then
		local tune=Config.ComboScaling
		local n=victim.comboHits or 0
		if n>=tune.Free then amount*=math.max(tune.Floor,1-tune.Step*(n-tune.Free+1)) end
	end
	-- The blow's own weight, for its look (impact style, heavy flag) below.
	local weight=amount
	amount*=Config.DamageScale or 1
	if not guarded then victim.comboHits=(victim.comboHits or 0)+1;victim.comboDamage=(victim.comboDamage or 0)+amount;victim.comboBy=attacker end
	victim.lastHurt=self.now
	-- Both bodies fill their ultimate bar (Server/Ultimates).
	Ultimates.gain(self,attacker,victim,amount)
	-- (21/11, DEC-047) the first combat: the novice hits softer, and the
	-- player keeps a share of his health whatever happens (Server/Coach).
	amount*=attacker.outScale or 1
	victim.health=math.max(victim.healthFloor or 0,victim.health-amount); victim.hum.Health=math.max(1,victim.health)
	-- The attacker's on-hit trait (def.OnHit: a drain, a slow).
	Families.afterHit(self,attacker,victim,amount,guarded)
	-- Studio tooling only: where damage comes from, to tune fight length.
	if self.damageLog then table.insert(self.damageLog,{t=self.now,by=attacker.fighterId,amount=amount,tag=self.damageTag or "other",hits=victim.comboHits}) end
	victim.impactSerial=(victim.impactSerial or 0)+1; victim.impactHeavy=heavy or weight>=12
	victim.hitMove=nil -- (Brawler names a blow of a string)
	-- (25/12) the blow that ends a string is one whatever it takes: deep in a combo its
	-- damage is scaled down and it was drawn, heard and held as a light one
	local pending=attacker.pending
	-- (a palm has its own contact: Brawler names it, from a light one)
	local ends=pending and pending.kind=="Brawl" and not attacker.def.GentleFist and pending.spec and (pending.spec.reaction=="Knockback" or pending.spec.reaction=="Knockdown")
	local style=(if guarded then "block" elseif heavy and weight>=16 then "slam" elseif heavy then "launcher" elseif weight>=20 or ends then "finisher" else "light")
	victim.impactStyle=style
	victim.impactAt=self.now
	-- Direction and weight of the contact so the victim's body can answer the
	-- hit it actually took instead of playing one generic recoil.
	local toward=Vector3.new(delta.X,0,delta.Z)
	if toward.Magnitude>.05 then
		victim.hitFrom=toward.Unit
		local facing=Vector3.new(victim.root.CFrame.LookVector.X,0,victim.root.CFrame.LookVector.Z)
		if facing.Magnitude>.05 then
			facing=facing.Unit
			victim.hitAngle=math.deg(math.atan2(facing:Cross(victim.hitFrom).Y,facing:Dot(victim.hitFrom)))
		else
			victim.hitAngle=0
		end
	else
		victim.hitFrom=Vector3.zAxis
		victim.hitAngle=0
	end
	victim.hitStrength=math.clamp(weight/26,0,1)
	-- Seed the stop; Brawler adds the exact per-move weight once it knows the move.
	self:applyHitstop(attacker,victim,style,heavy)
	-- Combat convergence: the spark sits where the blow met the body (the
	-- side facing the striker, at the struck height), not in the chest centre.
	local contactZone=attacker.pending and attacker.pending.kind=="Brawl" and attacker.pending.spec and attacker.pending.spec.zone
	local contactAt=victim.root.Position+(victim.hitFrom or Vector3.zero)*.7
		+Vector3.new(0,if contactZone=="head" or contactZone=="chin" then 1.55 elseif contactZone=="legs" then -1.4 else .45,0)
	-- (Reference quality) the client draws the blow along its strike and tints
	-- the body it struck: who, which way, how hard.
	self:pushImpact(if self.hitOrigin then victim.root.Position else contactAt,style,victim.impactHeavy,
		{victim=victim.id,direction=-(victim.hitFrom or Vector3.zero),amount=weight,guarded=guarded,name=if attacker.pending and attacker.pending.kind=="Brawl" then attacker.attackName else nil})
	Brawler.event(self,attacker,"Damage"); if guarded then Brawler.event(self,victim,"GuardHit") end
	self:effect("Impact",if self.hitOrigin then victim.root.Position else contactAt,if guarded then Color3.fromRGB(221,203,152) else attacker.color,Vector3.new(2,2,2),0.12)
	if heavy and not guarded and victim.health>0 then
		attacker.pursuitUntil=self.now+Config.PursuitWindow
		self:cue(attacker,"LAUNCH • E TO PURSUE",Config.PursuitWindow)
		local push=Vector3.new(-delta.X,0,-delta.Z)
		if push.Magnitude>0.1 then Brawler.react(self,victim,"Launched",push.Unit*22+Vector3.new(0,42,0),.9) end
	end
	if victim.health<=0 then
		Brawler.releaseGrab(victim); victim.reaction=nil
		victim.state="Defeated"; victim.pending=nil; victim.move=Vector3.zero
		-- Remember the blow that ended it so the KO body matches the final hit.
		victim.koStyle=style
		victim.koAirborne=victim.airborne==true
		-- The last blow freezes for a beat on both bodies.
		attacker.hitstopUntil=self.now+.22;victim.hitstopUntil=self.now+.22
		-- (Final blow, user 28/10 "innovate") The body used to drop into the
		-- lying pose on the spot. Fighting-anime finish instead: after the
		-- freeze the last blow throws it - in slow motion first (updateActor,
		-- Config.FinalBlow), then at full speed - through whatever is in the way
		-- (a crate, a trunk), and it settles where it lands.
		local away=Vector3.new(victim.root.Position.X-attacker.root.Position.X,0,victim.root.Position.Z-attacker.root.Position.Z)
		away=if away.Magnitude>.1 then away.Unit else -victim.root.CFrame.LookVector
		local F=Config.FinalBlow
		-- A blow driving down (a slam, a spike) pins the body where it is.
		local spec=attacker.pending and attacker.pending.spec
		local down=spec and spec.impulse and spec.impulse.Y<0
		local power=if down then 0 elseif heavy or style=="finisher" or style=="jutsu" then 1 else F.Light
		if power>0 then
			-- (Studio films: thrown as a knockdown it slid along the floor from
			-- the first frame.) Flies thrown back (Knockback); on the floor it
			-- becomes a knockdown, lying, and the KO pose takes it from there.
			victim.reaction="Knockback";victim.reactionStartedAt=self.now
			victim.reactionUntil=self.now+F.Settle
			victim.reactionVelocity=away*F.Speed*power+Vector3.new(0,F.Lift*(.6+.4*power),0)
			-- (27/11, the CM's Naruto vs Neji) a blow from under him (Naruto's
			-- clone out of the floor: self.koUp) throws him UP, not back: he
			-- falls where he was kicked, the K.O. on the way down
			-- (18/12, ANIMATEUR, episode 2) and it reads as UP: the client plays the rising
			-- launched pose, the head thrown back, not the flight thrown backwards
			if self.koUp then victim.reactionVelocity=away*F.Speed*F.UpCarry+Vector3.new(0,F.UpLift,0);victim.koUp=true;victim.flung=nil end
			victim.airborne=true;victim.reactionSource=attacker
			victim.koFlight={at=self.now+.22}
			-- (Studio: the slow first part rose 0.15 stud for 2 of lift) a
			-- live Humanoid pulls a body a stud or two off the floor back to
			-- its hip height every physics step; the flight is driven by hand,
			-- so the root is anchored for it (the next round unanchors it).
			victim.root.Anchored=true
		end
		attacker.pending=nil;attacker.move=Vector3.zero
		self.match.finish(attacker,victim)
	end
	attacker.hitConfirmed=true
	return true
end
function Combat:strike(a,damage,range,facing,heavy)
	if self:targetValid(a,a.target,range,facing) then return self:damage(a,a.target,damage,heavy,true) end
	return false
end
-- Skill-build hooks (SkillBuilds.OPTIONAL). Each reads one optional field of
-- the actor's definition; canonical kits never carry these fields.
-- Parry riders: ParrySeal (Minato) seals the stunned attacker for a teleport;
-- ParryRedirect (Neji) turns him aside, closes a point and opens a counter.
function Combat:parryRider(victim,attacker)
	if attacker.health<=0 then return end
	local seal=victim.def.ParrySeal
	if seal then
		local entry=Techniques.plant(self,victim,attacker.root.Position,Vector3.yAxis,attacker)
		entry.expires=self.now+seal
		self:cue(victim,"PARRY • SEALED • 2 TO FOLLOW",.8)
		Brawler.event(self,victim,"ParrySeal")
	end
	local redirect=victim.def.ParryRedirect
	if redirect then
		local away=attacker.root.Position-victim.root.Position;away=Vector3.new(away.X,0,away.Z)
		if away.Magnitude>.1 then
			-- A quarter turn aside: his chest no longer faces the palm that follows.
			local aside=Vector3.new(-away.Z,0,away.X).Unit
			attacker.root.CFrame=CFrame.lookAt(attacker.root.Position,attacker.root.Position+aside)
		end
		if victim.def.GentleFist then for _=1,redirect.Points or 1 do Brawler.gentleFist(self,victim,attacker,false) end end
		if redirect.Counter then victim.counterUntil=math.max(victim.counterUntil or 0,self.now+redirect.Counter) end
		self:pushImpact(attacker.root.Position,"deflect",false,{owner=victim.id})
		self:cue(victim,"REDIRECTED • COUNTER",.8);self:cue(attacker,"REDIRECTED",.6)
		Brawler.event(self,victim,"Redirect")
	end
end
-- Mirage Reflex (Itachi's awakening): the clean read that just opened a
-- Sharingan counter leaves a genjutsu decoy on the attacker.
function Combat:reflexEcho(victim,attacker)
	local tune=victim.def.Awakening
	local reflex=tune and tune.Reflex
	if not reflex or (victim.awakenUntil or 0)<=self.now or attacker==victim or attacker.health<=0 or attacker.def.Byakugan then return end
	attacker.illusionUntil=self.now+reflex
	attacker.decoyPosition=self:clamp(victim.root.Position+victim.root.CFrame.RightVector*5)
	self:effect("Echo",attacker.decoyPosition,victim.color,Vector3.new(2,5,1),reflex)
	self:pushImpact(victim.root.Position,"mirage",false,{owner=victim.id,fighter=victim.fighterId,to=attacker.decoyPosition})
	self:cue(victim,"FOCUS • MIRAGE REFLEX",.8);self:cue(attacker,"MIRAGE • TRUST THE BODY",reflex)
	Brawler.event(self,victim,"MirageReflex")
end
-- Blood for Chakra (Sasuke's Curse Mark): awakened, the chakra a technique
-- lacks is paid with health, never down to a KO.
function Combat:curseBlood(a,spec)
	local tune=a.def.Awakening
	if not (tune and tune.BloodChakra) or (a.awakenUntil or 0)<=self.now or a.chakra>=spec.Cost then return false end
	if (a.cooldowns[spec.Id] or 0)>self.now or (a.sealedUntil or 0)>self.now or self.match.techniquesDisabled then return false end
	local debt=spec.Cost-a.chakra
	if a.health<=debt+1 then return false end
	a.health-=debt;a.hum.Health=math.max(1,a.health);a.chakra=spec.Cost
	self:cue(a,"CURSE MARK • BLOOD FOR CHAKRA",.8)
	Brawler.event(self,a,"BloodChakra")
	return true
end
-- Air Exit (Minato): Tool during a teleport arrival in the air throws a marked
-- kunai straight down; where it lands becomes a seal. nil when not applicable.
function Combat:arrivalThrow(a)
	local throw=a.def.ArrivalThrow
	if not throw or (a.flashUntil or 0)<=self.now or not a.airborne or a.throwing
		or (a.state~="TechniqueRecovery" and a.state~="TechniqueActive") then return nil end
	if a.chakra<Config.ToolCost then return false,"Need chakra" end
	a.chakra-=Config.ToolCost
	a.flashUntil=0;a.pending=nil;self:setState(a,"Neutral",0)
	a.neutralToolAt=self.now+((a.def.ToolMastery and a.def.ToolMastery.Recover) or .55)
	local below=Vector3.new(a.root.Position.X,self.match.origin.Y,a.root.Position.Z)
	self:beginThrow(a,{kind="MarkedKunai",release=.08,count=1,aim=below,fire=function(_,target)
		self:projectile(a,target,96,40,throw.Damage or 2,"marked",function(position,normal,victim)
			if a.health<=0 or self.match.phase~="Duel" then return end
			Techniques.plant(self,a,position,normal,victim)
		end)
	end})
	self:cue(a,"SEAL BELOW",.6)
	Brawler.event(self,a,"ArrivalThrow")
	return true
end
-- Chakra infusion and projectile interactions (ChakraCombat over the rules
-- Codex prepared): infused throws, meetings in flight, planted points, wire.
local Chakra=require(script.Parent.ChakraCombat)
-- Chakra into the next action (hold the modifier alone): ChakraFlow.
local ChakraFlow=require(script.Parent.ChakraFlow)
-- Projectile kinds: "kunai", "marked" (Minato's seal kunai), "shuriken",
-- "fireball" and "wind". Legacy names ("blade", "needle", "tool") still work.
local KIND_ALIAS={blade="marked",needle="shuriken",tool="kunai"}
local LAUNCH_FOR={kunai="Kunai",marked="MarkedKunai",shuriken="Shuriken",fireball="Fireball",wind="Wind"}
-- Straight, constant-speed flights: the client reproduces the exact path from
-- (origin, direction, speed, born) and only needs the end event from the feed.
function Combat:projectile(a,aim,speed,range,damage,kind,onSurface,opts)
	opts=opts or {}
	kind=KIND_ALIAS[kind] or kind
	local start=opts.origin or Combat.launchPoint(a,LAUNCH_FOR[kind] or "Kunai")
	local delta=aim-start
	if delta.Magnitude<0.1 then delta=a.root.CFrame.LookVector end
	self.projectileSerial=(self.projectileSerial or 0)+1
	local p={id=self.projectileSerial,a=a,origin=start,position=start,direction=delta.Unit,speed=speed,range=range,remaining=range,
		damage=damage,onSurface=onSurface,kind=kind,born=self.now,radius=opts.radius or 0,growth=opts.growth or 0,
		reaction=opts.reaction,impulse=opts.impulse,explode=opts.explode,heavy=opts.heavy,
		-- A flight that names its own contact (style, and reaction/impulse/stun:
		-- Temari's wind scythe knocks away; breaksShield: wind scatters sand)
		-- instead of its kind's.
		style=opts.style,stun=opts.stun,breaksShield=opts.breaksShield,
		-- Skill-build riders (chase, chakra point, wall pin, bind): see projectileRiders.
		riders=opts.riders,
		-- A tool that turns into a body near its target (Bodies.transform).
		transform=opts.transform}
	-- A chakra plan (Chakra.plan / Chakra.innate) changes how this object flies
	-- and what it does on contact; without one the throw is the plain one.
	if opts.chakra then Chakra.arm(self,p,opts.chakra) end
	-- A blade the player throws (the tool, a drawn kunai) carries his ninja's
	-- nature and tag (NinjaArts; nothing without def.Ninja).
	if opts.ninja then NinjaArts.armThrow(self,a,p) end
	table.insert(self.projectiles,p)
	self.urgent=true
	return p
end
function Combat:removeProjectile(p)
	for i=#self.projectiles,1,-1 do
		if self.projectiles[i]==p then table.remove(self.projectiles,i) end
	end
end
-- A flight changed in the air (a wind lane turns it aside, speeds it up or
-- feeds it): the client rebuilds every flight as origin + direction x speed x
-- (t - born), so the change starts a new leg here and now (origin, born and
-- range re-based, a volume's growth folded into its radius) and goes out in
-- the next snapshot. Changing direction or speed in place drew it on the old line.
function Combat:redirect(p,direction,speed)
	p.radius=(p.radius or 0)+(p.growth or 0)*math.max(0,self.now-p.born)
	p.origin=p.position;p.born=self.now;p.range=p.remaining
	if direction and direction.Magnitude>.01 then p.direction=direction.Unit end
	if speed then p.speed=speed end
	p.leg=(p.leg or 0)+1
	self.urgent=true
	return p
end
-- The marked kunai that is still travelling, if any: Minato can relocate onto
-- it mid-flight, which is the whole point of the seal.
function Combat:markedInFlight(a)
	for _,p in self.projectiles do
		if p.a==a and p.kind=="marked" then return p end
	end
	return nil
end
-- Throws keep the thrower in Neutral so locomotion continues: the arm releases
-- on its authored frame while the legs keep running.
function Combat:beginThrow(a,spec)
	a.throwSerial=(a.throwSerial or 0)+1
	a.throwing={kind=spec.kind,started=self.now,release=self.now+spec.release,nextRelease=self.now+spec.release,
		count=spec.count or 1,fired=0,interval=spec.interval or .07,aim=spec.aim,fire=spec.fire,serial=a.throwSerial}
	a.throwKind=spec.kind;a.throwStarted=self.now;a.throwRelease=spec.release
	self.urgent=true
end
function Combat:stepThrow(a)
	local throw=a.throwing
	if not throw then return end
	if a.health<=0 or a.reaction or a.state=="Stunned" or a.state=="Defeated" or a.state=="Dodging" then
		a.throwing=nil;return
	end
	while a.throwing==throw and self.now>=throw.nextRelease and throw.fired<throw.count do
		throw.fired+=1
		-- Re-aim at release against the live target, unless an explicit point was
		-- chosen: a throw tracks the opponent the arm is actually throwing at.
		-- A point picked on or near the opponent (the mouse on his body or the
		-- floor at his feet) means him: the blade goes to where he is now.
		local aim=throw.aim
		local b=a.target
		if b and b.health>0 and not Families.shrouded(self,a) and (not aim or Vector3.new(aim.X-b.root.Position.X,0,aim.Z-b.root.Position.Z).Magnitude<=Families.AIM_SNAP) then aim=b.root.Position end
		aim=aim or (a.root.Position+a.root.CFrame.LookVector*20)
		throw.fire(throw.fired,aim)
		throw.nextRelease+=throw.interval
	end
	if a.throwing==throw and throw.fired>=throw.count then a.throwing=nil end
end
-- Facing while locked on. Small moves around the opponent are strafes with
-- the chest on them; a committed run (held away from them, sprinting, or from
-- far) turns the body into the run, three-quarters toward the opponent, so a
-- fighter never slides around a point like a mannequin. The turn is
-- progressive; guarding always squares up.
-- Turn the root toward a flat direction at a bounded angular speed (deg/s).
-- Instant lookAt writes read as the body teleporting its facing (measured up
-- to 175 degrees in one frame) and drag the planted feet with them.
function Combat:turnToward(a,direction,dt,rate)
	local want=Vector3.new(direction.X,0,direction.Z)
	if want.Magnitude<.01 then return end
	want=want.Unit
	local current=Vector3.new(a.root.CFrame.LookVector.X,0,a.root.CFrame.LookVector.Z)
	current=if current.Magnitude>.01 then current.Unit else want
	local angle=math.atan2(current:Cross(want).Y,current:Dot(want))
	local step=math.clamp(angle,-math.rad(rate)*dt,math.rad(rate)*dt)
	local look=CFrame.fromAxisAngle(Vector3.yAxis,step):VectorToWorldSpace(current)
	a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look)
end
-- (07/11, mission game feel) A free body in an exchange with its opponent:
-- close (SoftLock.Face), not running, and either just out of its own blow or
-- reaction (Engaged.Hold) or watching the opponent wind one up at it.
function Combat.engaged(c,a)
	local b=a.target
	if not b or b.health<=0 or not b.root or a.sprinting then return false end
	local d=b.root.Position-a.root.Position
	if Vector3.new(d.X,0,d.Z).Magnitude>=Config.SoftLock.Face or math.abs(d.Y)>6 then return false end
	if (a.engagedUntil or 0)>c.now then return true end
	return b.pending~=nil and (b.state=="Startup" or b.state=="Active" or b.state=="TechniqueChannel")
end
-- (07/11, mission game feel) The turn a free player's strike needs to face
-- its line by the end of its startup: never slower than `floor`, never
-- faster than Engaged.Turn (a 180 deg turn in a 0.1 s startup is a whip).
function Combat.finishTurn(a,direction,now,dt,floor)
	local want=Vector3.new(direction.X,0,direction.Z)
	local look=Vector3.new(a.root.CFrame.LookVector.X,0,a.root.CFrame.LookVector.Z)
	if want.Magnitude<.01 or look.Magnitude<.01 then return floor end
	local need=math.deg(math.acos(math.clamp(want.Unit:Dot(look.Unit),-1,1)))
	local left=math.max((a.untilTime or now)-now,dt)
	return math.clamp(need/left,floor,math.max(floor,Config.Engaged.Turn))
end
function Combat:faceLocked(a,dt)
	-- Lost in the opponent's shroud: no auto-facing on a body he cannot see.
	if Families.shrouded(self,a) then return end
	if not a.airborne then a.airFace=nil end
	local toward=a.target.root.Position-a.root.Position;toward=Vector3.new(toward.X,0,toward.Z)
	if toward.Magnitude<.1 then return end
	local target=toward.Unit
	local distance=toward.Magnitude
	local intent=Vector3.new(a.move.X,0,a.move.Z)
	local desired=target
	local committed=false
	if a.state=="Neutral" and intent.Magnitude>.4 then
		local moveDir=intent.Unit
		local along=target:Dot(moveDir) -- 1 toward, -1 away, 0 around
		if along<.55 then a.awayHeld=(a.awayHeld or 0)+dt else a.awayHeld=0 end
		committed=a.sprinting or (a.awayHeld or 0)>.3 or (distance>16 and along<.55)
		-- Close in and retreating a step: a backpedal keeps the chest on them.
		if along<-.5 and distance<10 and not a.sprinting then committed=false end
		-- Movement overhaul (Studio, real keys): a jump away from or around a
		-- close opponent keeps the chest on them through the air, so the back
		-- flip / side flip leaving contact does not twist round mid-air.
		-- Decided near the opponent, held for the whole airtime.
		if a.airborne and along<.55 and distance<16 and not a.sprinting then a.airFace=true end
		if a.airFace and along<.55 then committed=false end
		if committed then
			local look=if distance<12 then .45 else .2
			desired=(moveDir+target*look).Unit
		end
	else a.awayHeld=0 end
	local current=Vector3.new(a.root.CFrame.LookVector.X,0,a.root.CFrame.LookVector.Z)
	if current.Magnitude<.01 then current=desired end
	current=current.Unit
	local angle=math.atan2(current:Cross(desired).Y,current:Dot(desired))
	-- (Continuity blocker: magnetic facing) A turn the hips and feet can
	-- carry: a body whipping 180 degrees in under a quarter second read as the
	-- lock, not the fighter (Config.Facing.Neutral / Committed).
	local rate=math.rad(if committed then Config.Facing.Committed else Config.Facing.Neutral)*dt
	local turn=math.clamp(angle,-rate,rate)
	local look=CFrame.fromAxisAngle(Vector3.yAxis,turn):VectorToWorldSpace(current)
	a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look)
	a.facingCommitted=committed
end
-- Kawarimi. A limited escape from a combo: two charges that come back one at a
-- time, a chakra cost, and a short tracking window for the attacker so a
-- predictable substitution can still be punished. Each prodigy reappears in
-- his own way: Minato on a planted seal if he has one, Itachi as a crow clone
-- behind the attacker, otherwise a short hop away.
function Combat:substitute(a)
	local tune=Config.Substitution
	if a.subCharges<=0 then return false,"No substitution" end
	if self.now<a.subCooldown then return false,"Substitution recovering" end
	if a.chakra<tune.Cost then return false,"Need chakra" end
	local hurt=(a.reaction~=nil and a.reaction~="Wakeup" and not (a.reaction=="Knockdown" and not a.airborne))
		or a.state=="Stunned" or self.now-a.lastHurt<=tune.Window
	if not hurt then return false,"No escape window" end
	local attacker=a.target
	local departure=a.root.Position
	local destination,mode,swap=nil,"hop",nil
	-- Skill-build twist (SkillBuilds def.Substitution); nil for canonical kits.
	local twist=a.def.Substitution
	local seal=a.fighterId=="Flashstep" and Techniques.escapeSeal(self,a,self.now)
	if seal then
		destination=self:clamp(seal.position);mode="seal"
	elseif a.fighterId=="Mirage" and attacker and attacker.health>0 then
		local back=-attacker.root.CFrame.LookVector*Vector3.new(1,0,1)
		if back.Magnitude>.1 then
			local spot=self:clamp(Vector3.new(attacker.root.Position.X,self.match.origin.Y+3,attacker.root.Position.Z)+back.Unit*5.5)
			if self:openSpot(attacker,spot) then destination=spot;mode="crow" end
		end
	elseif twist and twist.Mode=="flank" and attacker and attacker.health>0 then
		-- Neji's outside step: reappear on the attacker's flank, on the side he
		-- was already on, else the other one.
		local right=attacker.root.CFrame.RightVector*Vector3.new(1,0,1)
		if right.Magnitude>.1 then
			right=right.Unit
			local first=if (a.root.Position-attacker.root.Position):Dot(right)>=0 then 1 else -1
			for _,sign in {first,-first} do
				local spot=self:clamp(Vector3.new(attacker.root.Position.X,self.match.origin.Y+3,attacker.root.Position.Z)+right*sign*5)
				if self:openSpot(attacker,spot) then destination=spot;mode="flank";break end
			end
		end
	elseif twist and twist.Mode=="clone" then
		-- Naruto: "it was a clone!" He trades places with one of his clones
		-- (Bodies); the body that was being hit puffs away where he stood.
		swap=Bodies.swapWith(self,a)
		if swap then destination=swap.position;mode="clone" end
	end
	if destination then
		self:relocate(a,destination)
		if swap then Bodies.swapped(self,swap,departure) end
	elseif twist and twist.Mode=="burst" then
		-- Rock Lee's Rupture: no ninjutsu, so no body swap. He stays where he is;
		-- the kick that throws the attacker off is Techniques.rupture (below).
	else
		local away=a.root.Position-(if attacker then attacker.root.Position else a.root.Position-a.root.CFrame.LookVector)
		away=Vector3.new(away.X,0,away.Z)
		if away.Magnitude<0.1 then away=a.root.CFrame.RightVector end
		-- Pinned against a wall the straight escape is blocked: slide along it.
		-- (A twist may jump further: Temari's wind retreat.)
		local hop=(twist and twist.Distance) or tune.Distance
		local moved=Motor.travel(a,self,away,hop)
		if moved<2 then
			local side=Vector3.new(-away.Z,0,away.X)
			moved=Motor.travel(a,self,side,hop)
			if moved<2 then moved=Motor.travel(a,self,-side,hop) end
		end
		if moved<2 then return false,"Escape blocked" end
		-- The hop is a substitution, not a run: the client cuts to the new spot
		-- (free fights in Studio: drawn as an 8-stud slide with a 180 degree spin
		-- over three frames).
		a.warpSerial=(a.warpSerial or 0)+1
	end
	if attacker then
		local face=attacker.root.Position-a.root.Position;face=Vector3.new(face.X,0,face.Z)
		if face.Magnitude>.1 then a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+face) end
	end
	if a.subCharges>=tune.Charges then a.subRegenAt=self.now+tune.Recharge end
	a.subCharges-=1; a.chakra-=tune.Cost; a.subCooldown=self.now+tune.Cooldown
	a.subUntil=self.now+0.17
	Brawler.releaseGrab(a); a.reaction=nil; a.reactionVelocity=nil; a.airHold=0; a.throwing=nil;a.groundPose=nil
	a.airborne=a.root.Position.Y>self.match.origin.Y+4.2
	if seal then Techniques.consumeSeal(self,a,seal) end
	-- Skill-build twist riders: a seal left where he stood (Return Seal), a
	-- counter window (Crow Counter, Outside Step), a free counter-rush.
	local extra=""
	if twist then
		if twist.PlantDeparture then
			Techniques.plant(self,a,Vector3.new(departure.X,self.match.origin.Y,departure.Z),Vector3.yAxis)
			extra=" • SEAL LEFT"
		end
		if twist.Counter then a.counterUntil=self.now+twist.Counter;extra=extra.." • COUNTER" end
		if twist.FreeRush then a.freeRushUntil=self.now+twist.FreeRush;extra=extra.." • E: COUNTER-RUSH" end
	end
	Brawler.event(self,a,"Substitute"); a.pending=nil; a.guardHeld=false; a.invulnerableUntil=self.now+0.24
	a.comboHits=0;a.comboDamage=0
	self:setState(a,"Recovery",0.14)
	-- The attacker may read the reappearance: a short chase window.
	if attacker and attacker.health>0 then
		attacker.pursuitUntil=math.max(attacker.pursuitUntil,self.now+tune.Track)
		self:cue(attacker,"SUBSTITUTION • E TO TRACK",tune.Track)
	end
	-- (21/11, DEC-045) the water's slow washes off; the smoke bomb hides him.
	NinjaArts.substitute(self,a,attacker,departure)
	if twist and twist.Mode=="burst" then return Techniques.rupture(self,a,attacker,twist) end
	self:pushImpact(departure,"substitute",false,{owner=a.id,fighter=a.fighterId,to=a.root.Position,mode=mode})
	self:effect("Afterimage",departure,a.color,Vector3.new(2,4,2),0.35)
	self:effect("Substitution",a.root.Position,a.color,Vector3.new(3,4,3),0.25)
	self:cue(a,(if mode=="seal" then "SUBSTITUTION • TO THE SEAL" elseif mode=="crow" then "SUBSTITUTION • CROW CLONE" elseif mode=="flank" then "SUBSTITUTION • OUTSIDE STEP"
		elseif mode=="clone" then "SUBSTITUTION • IT WAS A CLONE!" else "SUBSTITUTION • REPOSITIONED")..extra)
	return true
end
-- Whether a substitution would come out now (Combat:substitute's own checks,
-- without the escape blocked by a wall that only the attempt finds).
Combat.BARE_REFUSED=Config.Bare.Refused
function Combat.canSubstitute(c,a)
	if c.match and c.match.bare then return false end
	local tune=Config.Substitution
	if a.subCharges<=0 or c.now<a.subCooldown or a.chakra<tune.Cost or a.ultimateHeld then return false end
	return (a.reaction~=nil and a.reaction~="Wakeup" and a.reaction~="WallSplat" and not (a.reaction=="Knockdown" and not a.airborne))
		or a.state=="Stunned" or c.now-a.lastHurt<=tune.Window
end
-- (05/11: "REACTING" was the cue of 147 refused presses in one evening's play)
-- Whether the dodge button would get the body out now: a substitution, or the
-- body's own recovery past its share of the stun (Brawler.recoverable).
function Combat.escapeOpen(c,a)
	if not a.reaction or a.ultimateHeld then return false end
	if Combat.canSubstitute(c,a) then return true end
	local kind=Brawler.recoverable(c,a)
	return kind~=nil and kind~="tech" and a.chakra>=(if kind=="air" then Config.Agency.AirCost else Config.Agency.StepCost)
end
-- A reappearance point next to `attacker` is usable when nothing solid fills it
-- and the attacker has a clear line to it.
function Combat:openSpot(attacker,spot)
	-- (23/12, Shared/Room) a wide mesh by its shape, not by its box
	for _,part in require(Shared.Room).inBox(CFrame.new(spot),Vector3.new(2.6,4.6,2.6),self:overlapParams()) do
		if part.CanCollide then return false end
	end
	return workspace:Raycast(attacker.root.Position,spot-attacker.root.Position,self:rayParams(true))==nil
end
-- (31/12, seen in Studio: in a street, his back to a house, Minato's flash behind him went into its wall) Where a body that
-- vanishes comes back beside `who`: the spot it wanted when nothing solid is there and nothing stands between `who` and it;
-- else as near him, turned round him a little more each time, then nearer; nil: nowhere (it stays where it is).
Combat.ROUND={0,25,-25,50,-50,80,-80,110,-110,145,-145,180}
function Combat:beside(who,spot)
	if self:openSpot(who,spot) then return spot end
	local at=who.root.Position
	local off=Vector3.new(spot.X-at.X,0,spot.Z-at.Z)
	if off.Magnitude<.1 then return nil end
	for _,part in {1,.75} do
		for _,turn in Combat.ROUND do
			if part~=1 or turn~=0 then
				local r=math.rad(turn)
				local x,z=off.X*math.cos(r)-off.Z*math.sin(r),off.X*math.sin(r)+off.Z*math.cos(r)
				local p=self:clamp(Vector3.new(at.X+x*part,spot.Y,at.Z+z*part))
				if self:openSpot(who,p) then return p end
			end
		end
	end
	return nil
end
-- Wall tech: pinned against a wall, a well-timed dodge kicks off it. Too early
-- (before the impact settles) or too late and the pin holds.
-- Re-engage (CORE_COMBAT_CONVERGENCE_2 §3): ONE contextual action — keyboard
-- E; on a pad × inside a chase window, sprint + ○ toward outside one. Inside a
-- chase window (knock-away, launch, throw, wall splat or bounce, a substitution
-- to track) it is the chase; outside it is the chakra dash at a locked
-- opponent. Same chakra either way; each prodigy re-enters his own way
-- (MoveGraphs[...].reengage, Brawler.rushPlan).
function Combat:reengage(a)
	if a.pursuitUntil>self.now and a.target.health>0 then return self:chase(a) end
	return self:rush(a)
end
-- The chase: reach the knocked-away / launched / thrown body in three
-- dimensions (motion in updateActor). The strike that connected and opened the
-- window (a launcher, the third light, a palm thrust...) may be cancelled into
-- it at once: E pressed on the knock-away is never eaten by its active frames.
-- (Continuity blocker: magnetic pursuit) The chase heads for where the body
-- was going when it set off; that point only follows the body's real path at
-- Config.Chase.Steer studs/s. A chase that re-solved the body's position every
-- frame read as the chaser glued to it (constant spacing all through the air).
function Combat.steerChase(a,want,dt)
	local p=a.chasePoint
	if not p or a.chaseSerial~=a.pursuitStarted then a.chasePoint=want;a.chaseSerial=a.pursuitStarted;return want end
	local delta=want-p
	local step=Config.Chase.Steer*dt
	if delta.Magnitude>step then p+=delta.Unit*step else p=want end
	a.chasePoint=p
	return p
end
function Combat:chase(a)
	if a.chakra<Config.PursuitCost then return false,"Need chakra" end
	if (a.target.root.Position-a.root.Position).Magnitude>Config.PursuitRange then return false,"Too far" end
	local launchCancel=a.hitConfirmed and (a.state=="Active" or a.state=="Recovery")
		and a.pending~=nil and a.pending.kind=="Brawl"
	if a.state~="Neutral" and a.state~="Recovery" and a.state~="TechniqueRecovery" and not launchCancel then return false,"Committed" end
	if launchCancel then Bangla.close(a.pending);a.pending=nil;a.hitstopUntil=0 end
	local style=Brawler.reentry(a)
	a.chakra-=Config.PursuitCost; a.pursuitUntil=0
	a.reaction=nil; a.airborne=true
	-- (Audit 29/10) Motor.settle lands any grounded body: a chase starting
	-- from the floor was landed on its first frame (dust, landing pose).
	a.takeoffUntil=math.max(a.takeoffUntil or 0,self.now+.15)
	a.pursuitStarted=self.now
	-- A body still rising fast (a chase pressed on the launch itself) is
	-- followed up to where an air strike can catch it, not dropped at 0.24 s.
	local b=a.target
	local rising=if b.reaction and b.reactionVelocity then math.max(0,b.reactionVelocity.Y) else 0
	local duration=(style.chase or .3)+math.clamp((rising-30)/75,0,.3)
	a.pursuitDuration=duration
	-- The side of the body the chase arrives on: the attacker's own.
	local line=Vector3.new(b.root.Position.X-a.root.Position.X,0,b.root.Position.Z-a.root.Position.Z)
	a.pursuitLine=if line.Magnitude>.2 then line.Unit else Motor.flatLook(a)
	a.airHold=self.now+duration+.45
	Brawler.breakString(a,false)
	Brawler.event(self,a,"Chase");Brawler.event(self,a,"Reengage")
	self:setState(a,"Pursuit",duration)
	self:effect("Pursuit",a.root.Position,a.color,Vector3.new(2,4,2),0.35)
	self:pushImpact(a.root.Position,"chase",false,{owner=a.id,fighter=a.fighterId,variant=style.name,mode="chase"})
	return true
end
-- Chakra dash. A committed burst at a locked opponent from neutral (or out of
-- a recovery's cancel point), a straight reposition when unlocked. It is not
-- armoured: a blade, a guard or a read answers it. The arrival (Brawler.arrive)
-- converts at once into the dash attack, the quick heavy or a grab, but guards
-- only after Config.Rush.CancelAfter: a predictable dash is punished.
function Combat:rush(a)
	local tune=Config.Rush
	local style=Brawler.reentry(a)
	-- A re-entry at range instead of into melee (Temari's wind step, Gale.reposition).
	if style.reposition and Techniques.reposition then return Techniques.reposition(self,a,style) end
	local cancel=a.state=="Recovery" and self.now>=(a.recoveryCancelAt or math.huge)
	if not Rules.canAct(a,self.now) and not cancel then return false,"Committed" end
	if a.airborne or a.wall or a.reaction then return false,"No chakra dash" end
	-- Skill build (Counter-Rush): right after a substitution the dash is free.
	local free=(a.freeRushUntil or 0)>self.now
	if a.chakra<Config.PursuitCost and not free then return false,"Need chakra" end
	if self.now<(a.rushReadyAt or 0) then return false,"Cooldown" end
	local gap=(a.target.root.Position-a.root.Position).Magnitude
	local line=nil
	if a.locked==false or Families.shrouded(self,a) then
		-- Unlocked (or lost in a shroud): no homing, a straight burst along the stick (or the facing).
		local stick=Vector3.new(a.move.X,0,a.move.Z)
		local look=a.root.CFrame.LookVector
		line=if stick.Magnitude>.2 then stick.Unit else Vector3.new(look.X,0,look.Z).Unit
	else
		if gap<(style.minRange or tune.MinRange) then return false,"Too close" end
		if gap>tune.Range then return false,"Too far" end
	end
	if cancel then Bangla.close(a.pending) end
	if free then a.freeRushUntil=nil;self:cue(a,"COUNTER-RUSH",.5) else a.chakra-=Config.PursuitCost end
	a.rushReadyAt=self.now+tune.Cooldown
	a.pending=nil;a.attackName=nil;a.guardHeld=false;a.chainOpen=false
	-- A re-entry opens a fresh string on arrival.
	Brawler.breakString(a,false)
	local departure=a.root.Position
	local plan=Brawler.rushPlan(self,a,style,line)
	local travel=if line then tune.Reposition else gap
	local duration=math.clamp(travel/plan.speed+.12,.12,tune.MaxTime*(style.time or 1))
	self:setState(a,"Rush",duration)
	a.rush=plan
	a.rushArriveUntil=self.now+duration+tune.Arrive
	Brawler.event(self,a,"Rush");Brawler.event(self,a,"Reengage")
	-- Itachi: the approach starts from an afterimage left where he stood.
	if style.afterimage then self:pushImpact(departure,"afterimage",false,{owner=a.id,fighter=a.fighterId,variant="reengage"}) end
	self:pushImpact(departure,"chase",false,{owner=a.id,fighter=a.fighterId,variant=style.name,mode="dash",to=plan.goal,sealed=plan.sealed})
	self:travelStart(a,"dash",style.name or "Rush",departure,plan.goal,duration)
	return true
end
-- Awakening: once per match, below a third of health. A shockwave buys space,
-- chakra comes back, and each prodigy's own strength is pushed for a while.
-- Lee's gates (Awakening.Gates): which one is open, 1 at the awakening, one
-- more every Step seconds, up to Max.
function Combat.gateOf(a,now)
	local tune=a.def.Awakening
	local g=tune and tune.Gates
	if not g then return nil end
	return math.min(g.Max or 5,1+math.floor((now-(a.awakenedAt or now))/(g.Step or 4)))
end
-- An awakening's multiplier (Speed, Damage): whole at once, or grown gate by
-- gate up to its full value at the last one.
function Combat.awakeScale(a,key,now)
	local tune=a.def.Awakening
	local full=(tune and tune[key]) or 1
	local gate=Combat.gateOf(a,now)
	if not gate then return full end
	return 1+(full-1)*gate/(tune.Gates.Max or 5)
end
-- (26/12, Server/LastJutsu) A press the round of one jutsu does not take: said over his plate, to him only.
function Combat:lastRefused(a,why)
	if a.playerInput then self:cue(a,LastJutsu.WORDS[why],.9) end
	return false,why
end
function Combat:awaken(a)
	local tune=a.def.Awakening
	if not tune or a.awakened then return false,"No awakening" end
	-- (21/11, DEC-045) a player's kit earns its awakening on the tree
	if a.def.AwakeningLocked then self:cue(a,string.upper(tune.Name or "AWAKENING").." • LEARN IT ON THE TREE",.8);return false,"Locked" end
	if a.health>a.def.Health*Config.Awaken.Threshold then return false,"Not yet" end
	if not Brawler.free(a,self.now) then return false,"Reacting" end
	a.awakened=true;a.awakenUntil=self.now+(tune.Duration or Config.Awaken.Duration);a.awakenedAt=self.now;a.curseLanded=self.now;a.curseFedUntil=0
	a.chakra=math.min(a.def.Chakra or Config.Chakra,a.chakra+40)
	a.cooldowns={}
	a.invulnerableUntil=math.max(a.invulnerableUntil,self.now+.45)
	a.pending=nil;a.guardHeld=false;self:setState(a,"Recovery",.3)
	local b=a.target
	if b and b.health>0 then
		local away=b.root.Position-a.root.Position;away=Vector3.new(away.X,0,away.Z)
		if away.Magnitude<9 and away.Magnitude>.05 then Brawler.react(self,b,"Knockback",away.Unit*34+Vector3.new(0,12,0),.45,a) end
	end
	-- The shockwave also blows away the enemy bodies close by (shadow clones).
	Bodies.area(self,a,a.root.Position,9)
	a.hitstopUntil=self.now+.12
	self:pushImpact(a.root.Position,"awaken",true,{owner=a.id,fighter=a.fighterId})
	self:cue(a,"AWAKENING • "..tune.Name,1.4)
	if b then self:cue(b,"OPPONENT AWAKENED",1) end
	Brawler.event(self,a,"Awaken")
	-- Itachi's Tsukuyomi: the body in front of him, in reach and in sight, is held.
	if tune.Tsukuyomi and b and b.health>0 then
		local gap=b.root.Position-a.root.Position
		if gap.Magnitude<=22 and self:lineOfSight(a,b) and (b.invulnerableUntil or 0)<=self.now then
			b.invulnerableUntil=0
			Families.bind(self,a,b,{Bind=tune.Tsukuyomi,Kind="tsukuyomi",Name="Tsukuyomi"})
			self:pushImpact(b.root.Position,"tsukuyomi",true,{owner=a.id,victim=b.id,time=tune.Tsukuyomi})
		end
	end
	-- What an awakening sets off on entry (Techniques.awakenHooks: Kamatari).
	for _,hook in Techniques.awakenHooks or {} do hook(self,a) end
	return true
end
-- Awakened techniques recover faster (and Itachi's cost less).
function Combat:awakenTechnique(a,spec)
	if (a.awakenUntil or 0)<=self.now then return end
	local tune=a.def.Awakening
	a.cooldowns[spec.Id]=self.now+spec.Cooldown*(tune.Cooldown or 1)
	if tune.CostScale then a.chakra=math.min(a.def.Chakra or Config.Chakra,a.chakra+spec.Cost*(1-tune.CostScale)) end
end
function Combat:wallTech(a)
	local tune=Config.Wall
	local elapsed=self.now-(a.splatAt or -10)
	if elapsed<tune.TechFrom or elapsed>tune.TechUntil or (a.hitstopUntil or 0)>self.now then
		a.techLockUntil=self.now+.25
		return false,"Tech missed"
	end
	if (a.techLockUntil or 0)>self.now then return false,"Tech missed" end
	if a.chakra<tune.TechCost then return false,"Need chakra" end
	local normal=a.splatNormal or -a.root.CFrame.LookVector
	normal=Vector3.new(normal.X,0,normal.Z)
	normal=if normal.Magnitude>.05 then normal.Unit else -a.root.CFrame.LookVector
	a.chakra-=tune.TechCost
	a.reaction=nil;a.reactionVelocity=nil;a.groundPose=nil;a.comboHits=0;a.comboDamage=0
	-- Kick off along the stick (sideways along the wall or straight out).
	local stick=Vector3.new(a.move.X,0,a.move.Z)
	local along=stick-normal*stick:Dot(normal)
	local out=normal*30+(if along.Magnitude>.3 then along.Unit*18 else Vector3.zero)
	a.root.AssemblyLinearVelocity=out+Vector3.new(0,36,0)
	a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+normal)
	a.airborne=true;a.airDodgeUsed=false;a.takeoffUntil=self.now+.12;a.wallNext=self.now+.35
	a.invulnerableUntil=self.now+.28
	self:setState(a,"Recovery",.16)
	Brawler.event(self,a,"WallTech")
	self:pushImpact(a.root.Position-normal*1.2,"walltech",false,{owner=a.id,fighter=a.fighterId,normal=normal})
	self:cue(a,"WALL TECH")
	if a.target then self:cue(a.target,"WALL TECH • RESET",.7) end
	return true
end
-- Global kunai (DEC-030): any fighter may draw a kunai and fight with it.
-- Drawn, his lights and heavy cut with the blade (Brawler.start: a little more
-- reach and damage, slash contacts, the shared Kunai.* clips on the client);
-- the tool button throws that blade, which is then gone until drawn again.
-- Reference: Naruto Shippuden fights where every ninja draws a kunai to parry
-- and slash (Sasuke vs Itachi, Kakashi vs Obito), and Shinobi Striker / Storm
-- where the kunai is a common stance, not a character's move.
function Combat:arm(a)
	-- (DEC-038) Kakashi's tanto not earned yet on a player's tree: sheathed.
	if a.def.WeaponLocked then self:cue(a,(if a.def.Weapon then a.def.Weapon.Name else "BLADE").." • LEARN IT ON THE TREE",.8);return false,"Locked" end
	if a.airborne or not Rules.canAct(a,self.now) then return false,"Busy" end
	if self.now<(a.armAt or 0) then return false,"Too soon" end
	a.armed=not a.armed;a.armAt=self.now+.25
	Brawler.event(self,a,if a.armed then "Draw" else "Sheathe")
	local blade=if a.def.Weapon then a.def.Weapon.Name else "KUNAI"
	self:cue(a,if a.armed then blade.." DRAWN" else blade.." SHEATHED",.45)
	return true
end
function Combat:throwDrawn(a,aim)
	-- The drawn blade may end a string that is alive (a thrown finisher).
	local cancel=a.state=="Recovery" and a.chainOpen and self.now>=(a.chainAt or 0)
	if (not cancel and not Rules.canAct(a,self.now)) or self.now<a.neutralToolAt then return false,"Tool recovering" end
	if a.throwing then return false,"Throwing" end
	if cancel then a.pending=nil;a.attackName=nil;a.chainOpen=false;self:setState(a,"Neutral",0);Brawler.event(self,a,"ChainTool") end
	if a.state=="Guarding" then Defense.guard(a,false,self.now);self:setState(a,"Neutral",0) end
	if a.wall then Motor.detach(a,self.now,false) end
	a.armed=false;a.armAt=self.now+.3
	a.neutralToolAt=self.now+(if cancel then .42 else .6)
	self:beginThrow(a,{kind="Kunai",release=.08,count=1,interval=.08,aim=aim,fire=function(_,target)
		self:projectile(a,target,100,if cancel then 24 else 62,5,"kunai",nil,{ninja=true})
	end})
	self:cue(a,if cancel then "KUNAI • FINISHER" else "KUNAI THROWN",.5)
	return true
end
-- (User 29/10: "des fois je pouvais plus bouger".) Every press and its
-- answer is kept (last 40) so a recorded match shows what was asked and why
-- it was refused (DevHooks summary: presses).
-- Presses that wait for the body to be free (Config.Late): the verbs a player
-- presses to get out of a moment, never the held ones (Guard, ChakraLoad).
local LATE={Attack=true,Heavy=true,Jump=true,Dodge=true,Grab=true,Tool=true,
	Technique1=true,Technique2=true,Technique3=true,Technique4=true,Technique5=true,
	Seal1=true,Seal2=true,Seal3=true,Seal4=true,Seal5=true}
-- Actions the chakra button infuses (user 29/10: the infusion on its own
-- button, L2 / Z held with the press): the press loads the body's nature for
-- itself (ChakraFlow), the strike, jump or dodge spends it.
local INFUSED={Attack=true,Heavy=true,Jump=true,Dodge=true}
-- (DEC-032 §3) The weave of hand seals (Shared/SealJutsu).
function Combat:openSeals(a)
	if not a.def.SealJutsu then return false,"No seals" end
	if self.match.techniquesDisabled then return false,"Techniques disabled" end
	if (a.sealedUntil or 0)>self.now then return false,"Chakra points sealed" end
	a.sealing={seq={},untilT=self.now+Config.Seals.Open,at=self.now}
	self:pushImpact(a.root.Position,"seals",false,{owner=a.id,fighter=a.fighterId,step=0})
	self:cue(a,"HAND SEALS",.5)
	Brawler.event(self,a,"SealsOpen")
	return true
end
-- One seal (1..4). true: the weave goes on; false: broken; nil: the press is
-- a cast (a.sealCast is the jutsu) or the weave was over (a slot press).
function Combat:seal(a,n)
	local w=a.sealing
	if not w or self.now>w.untilT then a.sealing=nil;return nil end
	table.insert(w.seq,n)
	w.untilT=self.now+Config.Seals.Gap
	a.sealPressed=true
	self:pushImpact(a.root.Position,"seals",false,{owner=a.id,fighter=a.fighterId,step=#w.seq,seal=n})
	Brawler.event(self,a,"Seal")
	if #w.seq<SealJutsu.Length then self:cue(a,SealJutsu.Names[n].." …",.5);return true end
	a.sealing=nil
	local spec=SealJutsu.find(a.def.SealJutsu,w.seq)
	if not spec then Brawler.event(self,a,"SealsBroken");return false,"Seals broken" end
	a.sealCast=spec;a.sealResolved=spec
	return nil
end
-- (DEC-032 §2) A press that follows a clean hit as a free link.
function Combat.linkable(c,a,action)
	local L=Config.FreeCombo
	if not L or not a.playerInput or not Brawler.chainWindow(c,a) then return false end
	if c.now-(a.linkAt or -math.huge)<=L.Reset and (a.links or 0)>=L.Links then return false end
	if action=="Dodge" or action=="Jump" or action=="Grab" then return true end
	local spec=a.sealCast
	local slot=tonumber(string.match(action,"^Technique([1-5])$"))
	if not spec and slot then spec=a.def.Techniques[slot] end
	if not spec or spec.Locked then return false end
	-- A listed string cancel keeps its own shortened wind-up (Combat:requestInner).
	local graph=Brawler.graph(a) or {}
	if not a.sealCast and graph.stringCancels and graph.stringCancels[spec.Id] then return false end
	if c.match.techniquesDisabled or (a.sealedUntil or 0)>c.now then return false end
	local technique=Techniques[spec.Id]
	if not technique or (a.cooldowns[spec.Id] or 0)>c.now or a.chakra<spec.Cost then return false end
	return technique.check(c,a,spec,c.now)==true
end
function Combat:request(a,action,aim,clientTime,opts)
	if type(action)~="string" then return false,"Bad action" end
	-- (04/11) Inside a string ○ × R pick its routes (Brawler.buttonRoute); the
	-- route rides with the press, so a late press replays the same one.
	local route=opts and opts.route
	if not route then
		local routed,intent=Brawler.buttonRoute(self,a,action)
		if routed then action=routed;route=intent;opts=table.clone(opts or {});opts.route=intent end
	end
	local loaded=false
	if opts and opts.chakra==true and INFUSED[action] and not ChakraFlow.active(self,a) then
		loaded=ChakraFlow.load(self,a)==true
	end
	local saved=a.intentOverride
	if route then a.intentOverride=route end
	local ok,reason=self:requestInner(a,action,aim,clientTime,opts)
	if route then a.intentOverride=saved end
	-- A refused press does not leave its load for a later one (a late press
	-- loads again when it comes out).
	if loaded and ok==false then a.chakraLoad=nil end
	-- Players only (Matches:act marks them): the AI plans its own timing.
	if ok==false and a.playerInput and (reason=="Committed" or reason=="Reacting") and LATE[action] and not (opts and opts.late) then
		local L=Config.Late
		local down=a.reaction=="Knockdown" or a.reaction=="WallSplat" or a.reaction=="Wakeup"
		-- (DEC-032) the second seal of a weave comes back as that jutsu, not its slot
		if a.sealResolved then opts=table.clone(opts or {});opts.sealCast=a.sealResolved end
		a.latePress={action=action,aim=aim,opts=opts,at=self.now,window=if down then L.Hit+Config.Wake elseif reason=="Reacting" then L.Hit else L.Own}
	elseif ok~=false and action~="GuardOff" then a.latePress=nil end
	-- (26/12) an ultimate's press that waits (Ultimates.press) gives way to what he does next; the guard is not a change of mind
	if ok~=false and a.ultimateWant and action~="Ultimate" and action~="Guard" and action~="GuardOff" then a.ultimateWant=nil end
	-- (Audit 29/10) An air dodge leaves the hover: its speed was zeroed by the
	-- remaining air hold on the next frame.
	if ok~=false and action=="Dodge" and a.state=="Dodging" then a.airHold=0 end
	-- (Audit 29/10) A jutsu is the next action too: it spends a load (R1 held
	-- while choosing it loaded one, and the next ○ became a dash at him).
	if ok~=false and (string.match(action,"^Technique%d$") or string.match(action,"^Seal%d$")) and not a.sealPressed then a.chakraLoad=nil end
	a.sealResolved=nil;a.sealPressed=nil;a.sealCast=nil
	if action~="GuardOff" then
		local log=a.pressLog or {};a.pressLog=log
		table.insert(log,{t=self.now,action=action,ok=ok~=false,reason=reason,state=a.state,air=a.airborne==true,reaction=a.reaction})
		if #log>40 then table.remove(log,1) end
	end
	return ok,reason
end
function Combat:requestInner(a,action,aim,clientTime,opts)
	if self.match.phase~="Duel" or a.health<=0 then return false,"No duel" end
	if self.match.introUntil and self.now<self.match.introUntil then
		-- (26/12, Server/LastJutsu) the round of one jutsu is announced: his keys choose it
		if self.match.lastJutsu then LastJutsu.pick(self,a,action) end
		return false,"Intro"
	end
	if self.match.finishing then return false,"Intro" end
	-- The press carries its own stick (Matches:act): remember it as intent.
	Brawler.observe(self,a)
	-- A bot lost in a shroud aims where it last saw the body (set by AI).
	if a.fogAim and aim and (action=="Tool" or string.sub(action,1,9)=="Technique") then aim=a.fogAim end
	if action=="GuardOff" then
		Defense.guard(a,false,self.now)
		if a.state=="Guarding" then self:setState(a,"Neutral",0) end
		return true
	end
	-- The jump key held (Jump ... JumpOff): Temari's glide reads it.
	if action=="Jump" then a.jumpHeld=true end
	if action=="JumpOff" then
		a.jumpHeld=false
		-- (A pad × that became a chase sends its release too: the chase is not a jump.)
		if a.airborne and a.state~="Pursuit" and a.root.AssemblyLinearVelocity.Y>22 and self.now<(a.takeoffUntil or 0)+0.18 then
			local v=a.root.AssemblyLinearVelocity
			a.root.AssemblyLinearVelocity=Vector3.new(v.X,v.Y*0.66,v.Z)
		end
		return true
	end
	-- (26/11, DEC-054) the forest's first fight, « sans compétence »: strikes,
	-- guard, dodge, jump and grab; no technique, seal, tool, awakening,
	-- ultimate, chakra load or substitution (Matches.forestFight)
	if self.match.bare and (Combat.BARE_REFUSED[action] or string.match(action,"^Technique") or string.match(action,"^Seal") or (opts~=nil and opts.chakra==true)) then
		return false,"Not yet"
	end
	-- (DEC-032 §3) Hand seals: the seal key opens the weave (keyboard C off a
	-- wall, pad R1 + L3), then two jutsu keys are seals instead of slots; the
	-- seal jutsu goes on the second one, through the same cast as a slot.
	a.sealCast=opts and opts.sealCast or nil
	-- (04/11, user: « une 2e page de jutsu ») Seal1-5: the fighter's seal jutsu
	-- by its place in his list, one press (keyboard C held + 1-5, pad L2 + R1
	-- held + □ △ ○ ×, D-pad ↑; 05/11). The signs are woven by the cast itself: they
	-- show on the hands and in the HUD while the jutsu is moulded.
	local page=tonumber(string.match(action,"^Seal([1-5])$"))
	if page then
		-- (a late press replays with its jutsu already resolved: opts.sealCast)
		if not a.sealCast then
			local spec=a.def.SealJutsu and a.def.SealJutsu[page]
			if not spec then return false,"No seal jutsu" end
			if self.match.techniquesDisabled then return false,"Techniques disabled" end
			if (a.sealedUntil or 0)>self.now then return false,"Chakra points sealed" end
			a.sealing=nil
			a.sealCast=spec;a.sealResolved=spec
		end
		-- (Audit 04/11) the signs only for a cast that will go: a press its own
		-- check refuses ("Nothing to copy", "Launch him first") wove them for
		-- nothing.
		local spec=a.sealCast
		local technique=Techniques[spec.Id]
		local follows=spec.FollowsLaunch and a.target and (a.target.reaction=="Launched" or a.target.reaction=="Juggled")
		if (a.cooldowns[spec.Id] or 0)<=self.now and a.chakra>=(spec.Cost or 0) and (follows or Rules.canAct(a,self.now))
			and (not technique or not technique.check or technique.check(self,a,spec,self.now)) then
			for i,n in spec.Signs or {} do
				self:pushImpact(a.root.Position,"seals",false,{owner=a.id,fighter=a.fighterId,step=i,seal=n})
			end
		end
		action="Technique1"
	end
	if a.last and (action=="Seals" or a.sealCast) then return self:lastRefused(a,"Closed") end
	if action=="Seals" then return self:openSeals(a) end
	-- Off a wall the seal key only holds the page open (the client's), nothing to do here.
	if action=="WallDetach" and not a.wall then return true end
	local sealSlot=not a.sealCast and a.sealing and tonumber(string.match(action,"^Technique([1-4])$"))
	if sealSlot then
		local done,why=self:seal(a,sealSlot)
		if done~=nil then return done,why end
	end
	if action=="WallDetach" then Motor.detach(a,self.now,false); return true end
	-- R1 + L1 (Y): the ultimate; on a wall the same chord still lets go of it.
	if action=="Ultimate" then
		if a.wall then Motor.detach(a,self.now,false); return true end
		if a.last then return self:lastRefused(a,"Closed") end
		return Ultimates.press(self,a)
	end
	-- Held in an ultimate, nothing answers (no substitution out of it).
	if a.ultimateHeld then return false,"Held" end
	-- Pinned against a wall, the dodge button is a timed wall tech, never a
	-- substitution: a mistimed tech must not silently spend a charge.
	if action=="Dodge" and a.reaction=="WallSplat" then return self:wallTech(a) end
	-- Ninja Embodiment (EMB-003): past its share of an ordinary blow the body
	-- answers it (Brawler.recoverable): guard or step out standing, right
	-- itself in the air, roll out of a knockdown. Earlier, the dodge is still
	-- the substitution.
	-- (05/11, user on the pad: 13 presses of ○ before the tutorial's escape
	-- came out) That "earlier" was the first 45 % of the stun: 0.16 s on a
	-- light blow, shorter than a human reaction, and a later ○ only stepped
	-- out. On the ground, a dodge that can pay for the substitution is the
	-- substitution for its first Config.Substitution.Grace after the contact,
	-- whatever the stun's share; the cheap step out stays for later presses
	-- and for a body without a charge (the air keeps EMB-003's righting).
	-- Players only (Matches:act marks them): the AI times its own answers.
	local substituteFirst=action=="Dodge" and a.playerInput==true and a.reaction=="HitStun" and not a.airborne and Combat.canSubstitute(self,a)
		and self.now-(a.reactionStartedAt or -math.huge)<=Config.Substitution.Grace
	if (action=="Guard" or action=="Dodge") and a.reaction and not substituteFirst then
		local kind=Brawler.recoverable(self,a)
		if kind then
			local ok,why=Brawler.recover(self,a,kind,action)
			if not ok or kind~="stand" then return ok,why end
		end
	end
	-- (Audit 29/10) Down on the floor or getting up, a dodge is not an escape
	-- (Combat:substitute refuses it "No escape window"): it waits for the
	-- body to be up (Config.Late) and comes out as the dodge it was.
	if action=="Dodge" and not Brawler.free(a,self.now) and (a.reaction=="Wakeup" or (a.reaction=="Knockdown" and not a.airborne)) then return false,"Reacting" end
	if action=="Dodge" and not Brawler.free(a,self.now) then action="Substitute" end
	if action=="Substitute" then
		if self.match.bare then return false,"Not yet" end
		return self:substitute(a)
	end
	if action=="Awaken" and a.last then return self:lastRefused(a,"Closed") end
	if action=="Awaken" then return self:awaken(a) end
	if action=="Arm" then return self:arm(a) end
	-- The chakra modifier held alone: the next action is infused (ChakraFlow).
	if action=="ChakraLoad" then return ChakraFlow.load(self,a) end
	if action=="Feint" then
		local pending=a.pending
		if a.state=="Startup" and pending and pending.kind=="Brawl" and pending.name=="Heavy" and self.now-a.attackStarted<=pending.spec.startup*.62 then
			Bangla.close(pending);a.pending=nil;a.attackName=nil;a.travelRemaining=0;a.chakra=math.max(0,a.chakra-4)
			self:setState(a,"Recovery",.09);self:cue(a,"HEAVY FEINT • MOVE");Brawler.event(self,a,"Feint")
			return true
		end
		if a.state~="TechniqueChannel" or not pending or not pending.spec.Feintable then return false,"No feint window" end
		if self.now>a.untilTime-pending.spec.Channel*0.5 then return false,"Feint too late" end
		a.chakra=math.min(a.def.Chakra or Config.Chakra,a.chakra+pending.spec.Cost*0.35)
		a.pending=nil; self:setState(a,"Recovery",0.24); self:cue(a,"FEINT • CHAKRA PARTIAL")
		return true
	end
	-- The throwing arm owns the body until the blade leaves the hand; after the
	-- release the follow-up is free, which is what lets a kunai lead a rush.
	local throwHeld=a.throwing and self.now<a.throwing.release
	if throwHeld and (action=="Attack" or action=="Heavy" or action=="Grab" or action=="Tool" or string.match(action,"^Technique")) then
		return false,"Committed"
	end
	-- (DEC-032 §2, free combos) A clean hit is a link: a dodge, a jump, a grab
	-- or any jutsu (a quick slot or a seal jutsu) may follow it, in any order,
	-- not only the fighter's listed string cancels. A few links a combo
	-- (Config.FreeCombo); the combo's own scaling and cap still apply.
	if Combat.linkable(self,a,action) then
		Bangla.close(a.pending);a.pending=nil;a.attackName=nil;a.chainOpen=false;a.state="Neutral";a.untilTime=self.now
		a.links=(if self.now-(a.linkAt or -math.huge)<=Config.FreeCombo.Reset then (a.links or 0) else 0)+1;a.linkAt=self.now
		Brawler.event(self,a,"Link")
	end
	-- (The light step is no longer resolved here: Brawler.request reads it from
	-- the confirmed hits when the press actually starts a strike.)
	if action=="Attack" or action=="Heavy" or action=="Grab" then a.attackCommitTime=clientTime or self.now end
	local handled,reason=Brawler.request(self,a,action)
	if handled~=nil then return handled,reason end
	if not Brawler.free(a,self.now) then return false,"Reacting" end
	-- Itachi's re-entry is a feint he can abort: guard or dodge stops the dash.
	if (action=="Guard" or action=="Dodge") and a.state=="Rush" and Brawler.reentry(a).feint then Brawler.feintRush(self,a) end
	if (action=="Guard" or action=="Dodge") and (a.state=="Recovery" or a.state=="TechniqueRecovery") and self.now>=(a.recoveryCancelAt or math.huge) then
		a.pending=nil;self:setState(a,"Neutral",0)
	end
	-- Pad re-engage: sprint + dodge toward a locked opponent at mid range is the
	-- re-engage (chase in a window, chakra dash outside); anything else, or a
	-- re-engage that is not available (cooldown, chakra), stays a dodge.
	-- Loaded, the dodge is a chakra dash at him, on the ground or in the air.
	if action=="Dodge" and ChakraFlow.active(self,a) then
		local ok,why=ChakraFlow.dash(self,a)
		if ok then return ok,why end
	end
	if action=="Dodge" and Brawler.dashIntent(self,a) then
		local ok,why=self:reengage(a)
		if ok then return ok,why end
	end
	if action=="Pursuit" then return self:reengage(a) end
	if action=="Jump" then
		if a.wall then Motor.detach(a,self.now,true); return true end
		if a.state~="Neutral" and a.state~="Recovery" then return false,"Committed" end
		-- Like a guard or a dodge, a jump leaves a recovery only at its cancel
		-- point: a whiff (or an unanswered dash) cannot hop out of its punish.
		if a.state=="Recovery" and self.now<(a.recoveryCancelAt or 0) then return false,"Committed" end
		-- (Audit 29/10) Past the cancel point the jump leaves the recovery, as a
		-- guard or a dodge does: the ground jump only starts from Neutral, so it
		-- was refused "Airborne" with the body standing still.
		if a.state=="Recovery" and not a.airborne then a.pending=nil;self:setState(a,"Neutral",0) end
		local jumped=Motor.jump(a,self,self.now)
		-- (21/11, DEC-045) Cloud Step: the second jump, in the air (Motor.jump).
		if jumped and a.airJumpAt==self.now then Brawler.event(self,a,"AirJump");self:cue(a,"CLOUD STEP",.4) end
		if jumped then ChakraFlow.leap(self,a) end
		return jumped,"Airborne"
	end
	-- Loaded, the tool is the chakra throw without the chord (Lee has none).
	if action=="Tool" and a.def.Tool~="Deflect" and ChakraFlow.active(self,a) then
		a.chakraLoad=nil
		opts=table.clone(opts or {});opts.chakra=true
	end
	-- (A blade that is not thrown, Kakashi's tanto: R stays the tool.)
	-- (Audit 04/11) R inside a string is its retreat route (Brawler.buttonRoute),
	-- kunai drawn or not: the hop out comes before the drawn throw.
	local retreat=action=="Tool" and a.intentOverride~=nil and a.intentOverride[1]=="back" and a.chainOpen==true
	if action=="Tool" and a.armed and not retreat and not (a.def.Weapon and a.def.Weapon.Throwable==false) and not (opts~=nil and opts.chakra==true) then return self:throwDrawn(a,aim) end
	if action=="Tool" then
		-- No blade to throw (Rock Lee): the tool button is his deflecting kick, and
		-- his chakra profile (ChakraTuning Taijutsu) infuses nothing: the chakra
		-- modifier is refused with the usual fizzle, before any cost.
		if a.def.Tool=="Deflect" then
			if opts~=nil and opts.chakra==true then Chakra.refuse(self,a);return false,"No chakra tool" end
			return Techniques.deflectKick(self,a)
		end
		-- A tool that is not thrown, registered by its fighter's module
		-- (Techniques.Tools: Temari's fan gust); it owns its chakra rule too.
		local custom=Techniques.Tools and Techniques.Tools[a.def.Tool]
		if custom then return custom(self,a,opts~=nil and opts.chakra==true,aim) end
		if a.def.ArrivalThrow then
			local thrown,refusal=self:arrivalThrow(a)
			if thrown~=nil then return thrown,refusal end
		end
		local graph=Brawler.graph(a) or {}
		local chainCancel=a.def.ComboToolCancel and a.state=="Recovery" and (a.chainOpen or (a.hitBlocked and graph.blockCancels and graph.blockCancels.Tool)) and self.now>=(a.chainAt or 0)
		-- Chakra modifier held (keyboard Z + R, pad R1 + R2). With the wire still on
		-- a bound body, the current may leave the jutsu recovery, like Dragon Flame.
		local chakra=opts~=nil and opts.chakra==true
		local wired=chakra and a.state=="TechniqueRecovery" and a.wireVictim~=nil and a.wireVictim.reaction=="Bound" and a.wireVictim.boundBy==a
		if (not chainCancel and not wired and not Rules.canAct(a,self.now)) or self.now<a.neutralToolAt then return false,"Tool recovering" end
		if a.throwing then return false,"Throwing" end
		-- The fighter's mastery decides what the chakra does to this tool (server
		-- side only); a reserve that cannot pay refuses with a visible fizzle.
		local mastery=a.def.ToolMastery or {Kind="kunai",Count=1,Speed=90,Damage=3,Recover=.75}
		local infused=nil
		-- A tool that turns into a body (ToolMastery.Transform: Naruto's kunai
		-- into a shadow clone, Bodies.transform): the chakra chord pays for the
		-- body instead of an infusion, while one can still be made.
		local transform=if chakra and not wired then Bodies.transformCost(self,a,mastery) else nil
		if chakra and not transform then
			local why
			infused,why=Chakra.plan(self,a,if a.def.Tool=="Sand" then "Sand" elseif mastery.Kind=="kunai" then "Kunai" else "Shuriken")
			if not infused then Chakra.refuse(self,a);return false,why end
			if wired and infused.mode~="conduct" then return false,"Tool recovering" end
			if a.chakra<Chakra.cost(infused,chainCancel) then Chakra.refuse(self,a);return false,"Need chakra" end
		end
		if transform and a.chakra<transform+(if chainCancel then 0 else Config.ToolCost) then Chakra.refuse(self,a);return false,"Need chakra" end
		-- A neutral throw costs a little chakra so blades pressure, not spam;
		-- the throw that cancels a confirmed string stays free.
		if not infused and not transform and not chainCancel and a.chakra<Config.ToolCost then return false,"Need chakra" end
		if transform then a.chakra-=transform end
		if infused then a.chakra-=Chakra.cost(infused,chainCancel) elseif not chainCancel then a.chakra-=Config.ToolCost end
		if wired then a.pending=nil;self:setState(a,"Neutral",0) end
		-- Stick away + tool inside a string: hop out of it behind the throw.
		local disengage=graph.disengage
		if chainCancel and a.chainOpen and disengage and Brawler.intent(a)=="back" and not infused and not transform then
			a.neutralToolAt=self.now+.5
			return Brawler.disengage(self,a,disengage)
		end
		if chainCancel then a.pending=nil;a.attackName=nil;a.chainOpen=false;self:setState(a,"Neutral",0);Brawler.event(self,a,"ChainTool") end
		-- Throwing lowers the guard: a blade never leaves a fully blocking body.
		if a.state=="Guarding" then Defense.guard(a,false,self.now);self:setState(a,"Neutral",0) end
		if a.wall then Motor.detach(a,self.now,false) end
		-- Chakra without a throw: down the wire (Sasuke) or through the palm (Neji).
		if infused and infused.mode=="conduct" then
			a.neutralToolAt=self.now+.35
			return Chakra.conduct(self,a,infused)
		end
		if infused and infused.mode=="body" then
			a.neutralToolAt=self.now+mastery.Recover
			return Chakra.palm(self,a,infused)
		end
		if a.def.Tool=="Sand" then
			a.neutralToolAt=self.now+(if chainCancel then .42 else .6)
			self:beginThrow(a,{kind="Sand",release=.12,count=1,aim=aim,fire=function(_,target)
				self:projectile(a,target,90,if chainCancel then 20 else 56,3,"sand",nil,{origin=self.launchPoint(a,"Palm"),radius=.6,chakra=infused})
			end})
			self:cue(a,if infused then Chakra.label(infused) else "SAND BULLET",.5)
			return true
		end
		local blade=mastery.Kind=="kunai"
		a.neutralToolAt=self.now+(if chainCancel then .42 else mastery.Recover)
		local range=if chainCancel then 20 else 62
		-- Shuriken Geometry (mastery): side + tool throws one blade wide and a
		-- second that strikes it beside the opponent; both fly into the flank.
		local dir,sideSign=Brawler.intent(a)
		if mastery.Geometry and dir=="side" and not chainCancel and a.target and a.target.health>0 then
			return self:shurikenGeometry(a,sideSign,infused)
		end
		-- In the air a master fans several blades down at the opponent.
		local count=if a.airborne and mastery.AirSpread then mastery.AirSpread else mastery.Count
		self:beginThrow(a,{kind=if blade then "Kunai" else "Shuriken",release=if blade then .1 else .13,
			count=count,interval=if count>2 then .05 else .08,aim=aim,
			fire=function(index,target)
				local spread=Vector3.zero
				if count>1 then spread=a.root.CFrame.RightVector*((index-(count+1)/2)*(if count>2 then 1.6 else 1.8)) end
				-- A mastery may throw its own object (ToolMastery.Projectile: a Looks
				-- kind such as Haku's senbon) with family contact riders (Contact).
				local p=self:projectile(a,target+spread,mastery.Speed,range,mastery.Damage,mastery.Projectile or (if blade then "kunai" else "shuriken"),nil,{chakra=infused,transform=if transform then mastery.Transform else nil,ninja=true})
				if p and mastery.Contact and not infused then p.family=mastery.Contact end
			end})
		self:cue(a,if infused then Chakra.label(infused) elseif transform then "KUNAI • TRANSFORMATION" elseif chainCancel then "CHAIN TOOL • KEEP PRESSURE" else (if blade then "KUNAI" else "SHURIKEN"))
		return true
	end
	-- Melee -> technique: Minato may spend a confirmed string on Rasengan with
	-- a shortened wind-up. It is a read/finisher, not a neutral button.
	a.stringCancel=nil
	local cancelSlot=tonumber(string.match(action,"^Technique([1-5])$"))
	local cancelSpec=if a.sealCast then nil else cancelSlot and a.def.Techniques[cancelSlot]
	-- Skill build (Blood for Chakra): the Curse Mark pays what the reserve lacks
	-- before the usual checks, for a cancel or a neutral cast alike.
	if cancelSpec and a.def.Awakening and a.def.Awakening.BloodChakra and ((a.state=="Recovery" and a.chainOpen) or Rules.canAct(a,self.now))
		and Techniques[cancelSpec.Id].check(self,a,cancelSpec,self.now) then self:curseBlood(a,cancelSpec) end
	local cancelGraph=Brawler.graph(a) or {}
	-- The technique's own condition is checked before the string is spent (a
	-- teleport cancel needs a seal); the original cancels have none.
	if cancelSpec and not cancelSpec.Locked and cancelGraph.stringCancels and cancelGraph.stringCancels[cancelSpec.Id] and a.state=="Recovery" and a.chainOpen and self.now>=(a.chainAt or 0)
		and (a.cooldowns[cancelSpec.Id] or 0)<=self.now and a.chakra>=cancelSpec.Cost and Techniques[cancelSpec.Id].check(self,a,cancelSpec,self.now) then
		Bangla.close(a.pending);a.pending=nil;a.attackName=nil;a.chainOpen=false;a.state="Neutral";a.untilTime=self.now
		a.stringCancel=cancelSpec.Id
	end
	-- Flying Thunder God arrival: the Rasengan is already forming in the hand,
	-- so it cancels the teleport recovery with almost no wind-up.
	a.flashCancel=nil
	local arriving=(a.flashUntil or 0)>self.now and (a.state=="TechniqueRecovery" or a.state=="TechniqueActive")
		and (a.pending==nil or a.pending.spec.Id=="Flashstep")
	-- (Stage 6) at 13 the arrival is cashed in with the Lightning Strike.
	-- (Audit 04/11) the seal page's Rasengan too (Minato's: "instant after a
	-- teleport"; the press was refused "Committed").
	local arrivalSpec=a.sealCast or cancelSpec
	if arrivalSpec and (arrivalSpec.Id=="BurstStrike" or arrivalSpec.Id=="LightningStrike") and arriving
		and (a.cooldowns[arrivalSpec.Id] or 0)<=self.now and a.chakra>=(arrivalSpec.Cost or 0) then
		a.flashUntil=0;a.state="Neutral";a.untilTime=self.now;a.pending=nil
		a.flashCancel=true
	end
	-- Dragon Flame: with the wire still holding the body, the fire runs along
	-- it at once (the wire throw's recovery is cancelled, the signs are short).
	a.wireCancel=nil
	local wired=a.wireVictim and a.wireVictim.reaction=="Bound" and a.wireVictim.boundBy==a
	-- (06/11) either Katon on the bar (Techniques.dragonFlame), once per run.
	if cancelSpec and (cancelSpec.Id=="FireBloom" or cancelSpec.Id=="PhoenixFlower") and wired and (a.wireBurnUntil or 0)<=self.now and (a.state=="TechniqueRecovery" or a.state=="Neutral" or a.state=="Recovery")
		and (a.cooldowns[cancelSpec.Id] or 0)<=self.now and a.chakra>=cancelSpec.Cost then
		a.state="Neutral";a.untilTime=self.now;a.pending=nil
		a.wireCancel=true
	end
	-- (04/11) Lee's Shadow of the Dancing Leaf follows a body he has just
	-- launched straight out of the blow's recovery (that is the technique).
	local follow=a.sealCast
	-- (Audit 04/11) the jutsu's own check first: a refused press ("Out of
	-- range") cleared his recovery for free.
	if follow and follow.FollowsLaunch and a.target and (a.target.reaction=="Launched" or a.target.reaction=="Juggled")
		and (a.state=="Recovery" or a.state=="TechniqueRecovery" or (a.state=="Active" and a.hitConfirmed)) and (a.cooldowns[follow.Id] or 0)<=self.now and a.chakra>=(follow.Cost or 0)
		and Techniques[follow.Id] and Techniques[follow.Id].check(self,a,follow,self.now) then
		if a.pending and a.pending.kind=="Brawl" then Bangla.close(a.pending) end
		a.pending=nil;a.attackName=nil;a.chainOpen=false;a.state="Neutral";a.untilTime=self.now
	end
	local chain=action=="Attack" and a.state=="Recovery" and a.chainOpen and self.now>a.chainAt
	if not chain and not Rules.canAct(a,self.now) then return false,"Committed" end
	if action=="Guard" then Brawler.event(self,a,"Guard");Defense.guard(a,true,self.now);self:setState(a,"Guarding",0);return true end
	if action=="Dodge" and a.def.SandFlicker and not a.airborne then
		-- Gaara's dodge: a sand body-flicker, an instant reposition.
		if a.chakra<Config.DodgeCost then return false,"Need chakra" end
		if a.dodgeUntil>self.now then return false,"Cooldown" end
		a.chakra-=Config.DodgeCost;a.dodgeUntil=self.now+Config.DodgeCooldown
		local direction=if a.move.Magnitude>.1 then a.move.Unit else -a.root.CFrame.LookVector
		local from=a.root.Position
		Motor.travel(a,self,direction,a.def.SandFlicker.Distance)
		a.warpSerial=(a.warpSerial or 0)+1
		a.invulnerableUntil=self.now+.24;Defense.guard(a,false,self.now);Defense.dodge(a,self.now)
		self:setState(a,"Recovery",.14)
		self:pushImpact(from,"sandflicker",false,{owner=a.id,fighter=a.fighterId,to=a.root.Position})
		Brawler.event(self,a,"Dodge")
		return true
	end
	if action=="Dodge" then
		if a.chakra<Config.DodgeCost then return false,"Need chakra" end
		if a.airborne and a.airDodgeUsed then return false,"Air dodge used" end
		if a.dodgeUntil>self.now then return false,"Cooldown" end
		a.chakra-=Config.DodgeCost; a.dodgeUntil=self.now+Config.DodgeCooldown
		if a.wall then Motor.detach(a,self.now,false) end
		if a.airborne then a.airDodgeUsed=true end
		a.dodgeDirection=if a.move.Magnitude>0.1 then a.move.Unit else a.root.CFrame.RightVector
		a.invulnerableUntil=self.now+Config.DodgeIFrames;Defense.guard(a,false,self.now);Defense.dodge(a,self.now)
		Evade.begin(a,self)
		self:pushImpact(a.root.Position,"dodge",false)
		Brawler.event(self,a,"Dodge"); self:setState(a,"Dodging",Config.DodgeTime); self:effect("Dodge",a.root.Position,a.color,Vector3.new(2,4,1),0.2)
		return true
	end
	if self.match.techniquesDisabled then return false,"Techniques disabled" end
	if string.match(action,"^Technique") and (a.sealedUntil or 0)>self.now then return false,"Chakra points sealed" end
	local slot=tonumber(string.match(action,"^Technique([1-5])$"))
	-- (06/11) Kakashi's copy slot casts the jutsu his Sharingan copied (Copy).
	local spec=a.sealCast or (slot and (Copy.slotSpec(self,a,slot) or a.def.Techniques[slot]))
 if spec and (a.trainingChannelScale or 1)~=1 then
  -- Tutorial (interrupt step): the signs last long enough to be read and hit,
  -- whoever the bot is (Rock Lee's only jutsu channels 0.08 s).
  spec=table.clone(spec);spec.Channel=math.max(spec.Channel*a.trainingChannelScale,Combat.TRAINING_CHANNEL)
 end
	-- (Audit 03/11, B04) Key 5 with a fighter of four techniques: nothing
	-- happens, quietly (the press came back as "UNKNOWN ACTION" on screen).
	if not spec then return false,if slot then "Empty slot" else "Unknown action" end
	-- (DEC-038) A kit object not earned yet on a player's tree (Lee's weights).
	-- (25/12) and its card says so (Client/UI: the padlock, shaken by the press)
	if spec.Locked then
		a.lockedPress=(a.lockedPress or 0)+1;a.lockedSlot=slot
		self:cue(a,string.upper(spec.Name).." • LEARN IT ON THE TREE",1.4);return false,"Locked"
	end
	local technique=Techniques[spec.Id]
	-- (06/11) A technique whose work is out answers its key again itself
	-- (Naruto's crowd: the press takes a clone's body), before its cooldown
	-- and its cost; nil when it has nothing out.
	if technique and technique.recast and not a.sealCast then
		local handled,why=technique.recast(self,a,spec)
		if handled~=nil then return handled,why end
	end
	-- (26/12) one jutsu left, once (what it left out answers its key above)
	local shut=LastJutsu.refuses(a,action,slot,a.sealCast~=nil)
	if shut then return self:lastRefused(a,shut) end
	-- (Stage 6) A blade technique draws the blade itself (Kakashi's Lightning
	-- Cut): the tanto comes out with the signs, it stays out after.
	if spec.Armed and not a.armed and not a.def.WeaponLocked then
		a.armed=true;a.armAt=self.now+.25
		Brawler.event(self,a,"Draw")
	end
	-- A string cancel shortens the wind-up to .14 s; a technique that is already
	-- quicker (a teleport, the Read, Rotation) keeps its own.
	local cancelled=a.stringCancel==spec.Id
	if cancelled then spec=table.clone(spec);spec.Channel=math.min(spec.Channel,.14) end
	a.stringCancel=nil
	if a.wireCancel and (spec.Id=="FireBloom" or spec.Id=="PhoenixFlower") then spec=table.clone(spec);spec.Channel=.16 end
	a.wireCancel=nil
	-- Context: the same Rasengan is a different tool after a teleport (instant
	-- thrust) and in the air (a plunge that ends the air phase).
	local variant=nil
	if spec.Id=="BurstStrike" then
		if a.flashCancel then spec=table.clone(spec);spec.Channel=.05;variant="FlashRasengan"
		elseif a.airborne then spec=table.clone(spec);spec.Channel=math.min(spec.Channel,.12);variant="RasenganDrop" end
	end
	-- Skill build (Wall Chidori): charged from a wall run, he hangs on the wall
	-- for a shorter charge, then the thrust dives at the opponent.
	if spec.Id=="Chidori" and spec.WallCharge and a.wall then spec=table.clone(spec);spec.Channel=math.min(spec.Channel,spec.WallCharge);variant="WallChidori" end
	a.flashCancel=nil
	local ready,why=technique.check(self,a,spec,self.now)
	local ok,reason=Rules.technique(a,spec,self.now,ready,why)
	if not ok then return false,reason end
	if a.wall then Motor.detach(a,self.now,false) end
	if spec.Mobile then
		-- A thrown technique (Minato's marked kunai): chakra and cooldown are
		-- committed now, but the body stays in Neutral so the legs keep moving
		-- while the arm throws; the payoff fires on the release frame.
		Brawler.event(self,a,"Technique"); Brawler.event(self,a,"Cast:"..spec.Id); a.chakra-=spec.Cost; a.cooldowns[spec.Id]=self.now+spec.Cooldown; a.guardHeld=false
		LastJutsu.spend(a,spec,self.now)
		SealKits.noteCast(self,a,spec)
		Copy.cast(self,a,spec)
		-- Same for a thrown technique: no guard pose (and guard speed) without a guard.
		if a.state=="Guarding" then self:setState(a,"Neutral",0) end
		self:awakenTechnique(a,spec)
		a.castId=spec.Id;a.castStarted=self.now
		local pending={kind="Technique",spec=spec,implementation=technique,aim=aim}
		self:beginThrow(a,{kind=spec.Throw or "MarkedKunai",release=spec.Channel,count=1,aim=aim,fire=function(_,target)
			pending.aim=target
			technique.execute(self,a,pending,self.now)
			Brawler.event(self,a,"TechniqueResolved")
		end})
		self:cue(a,spec.Name,.6)
		return true
	end
	Brawler.event(self,a,"Technique"); Brawler.event(self,a,"Cast:"..spec.Id); Rules.reserve(a,spec,self.now); a.guardHeld=false
	LastJutsu.spend(a,spec,self.now)
	SealKits.noteCast(self,a,spec)
	-- The Sharingan across the field may copy it; a copied one is spent.
	Copy.cast(self,a,spec)
	self:awakenTechnique(a,spec)
	a.pending={kind="Technique",spec=spec,implementation=technique,aim=aim or a.target.root.Position,variant=variant,cancelled=cancelled,
		-- (13/11, #72) a copied held jutsu goes as big as the eye saw it
		charge=if spec.Copied then spec.SeenCharge else nil}
	-- A technique may set itself up as its channel begins (Naruto's Rasengan
	-- calls the clone that shapes it, and its channel follows).
	if technique.start then technique.start(self,a,a.pending);spec=a.pending.spec end
	a.castId=spec.Id;a.castStarted=self.now
	local offset=a.pending.aim-a.root.Position
	local flat=Vector3.new(offset.X,0,offset.Z)
	a.castFace=nil
	if flat.Magnitude>0.1 then
		-- A small correction snaps (unseen); a large one turns through the
		-- channel instead of teleporting the facing on the first frame.
		local look=Vector3.new(a.root.CFrame.LookVector.X,0,a.root.CFrame.LookVector.Z)
		if look.Magnitude<.01 or look.Unit:Dot(flat.Unit)>=.82 then a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+flat)
		else a.castFace=flat.Unit end
	end
	self:cue(a,spec.Name.." • PREPARING",spec.Channel)
	if variant=="WallChidori" then
		-- Held off the wall for the whole charge (the hover window zeroes the fall).
		a.airborne=true;a.airHold=self.now+spec.Channel+.05
		self:cue(a,"CHIDORI • FROM THE WALL",spec.Channel)
	end
	self:effect("Channel",a.root.Position-Vector3.new(0,2.8,0),a.color,Vector3.new(4,0.12,4),spec.Channel)
	self:pushImpact(a.root.Position,"cast",false,{owner=a.id,fighter=a.fighterId,technique=spec.Id,channel=spec.Channel})
	return true
end
-- (Reference quality) A held technique (spec.Hold = {Time, Cost}): while its
-- key stays down past the channel it keeps gathering, up to Hold.Time more
-- seconds; pending.charge (0..1) is what it gathered. Released, out of time
-- or out of chakra, it goes. The body stays in the channel the whole time
-- (a blow taken interrupts it like any channel).
function Combat.charging(c,a,pending,now)
	local hold=pending.spec.Hold
	local key=a.techHold
	if not hold or not key or not key.down then return false end
	local slotSpec=a.def.Techniques and a.def.Techniques[key.slot]
	-- (13/11, #72) Kakashi's copy slot holds a copied jutsu the way its owner
	-- holds it (the slot's own spec is his Water Dragon).
	local copied=pending.spec.Copied and a.def.Copy and key.slot==(a.def.Copy.Slot or 1)
	if not copied and (not slotSpec or slotSpec.Id~=pending.spec.Id) then return false end
	-- A copy starts from what the eye saw gathered (Copy.released).
	pending.chargeStart=pending.chargeStart or now-(pending.charge or 0)*(hold.Time or 1)
	local held=now-pending.chargeStart
	local cost=(hold.Cost or 0)/(hold.Time or 1)*(1/30)
	if held>=(hold.Time or 1) or a.chakra<cost then pending.charge=math.min(1,held/(hold.Time or 1));return false end
	if not pending.gathering then
		pending.gathering=true
		c:cue(a,string.upper(pending.spec.Name).." • HOLD TO GATHER",hold.Time)
		require(script.Parent.Brawler).event(c,a,"Hold:"..pending.spec.Id)
	end
	a.chakra-=cost
	pending.charge=held/(hold.Time or 1)
	a.techCharge=pending.charge
	return true
end
-- Where a melee swing goes: the locked target, or the enemy body it was
-- pushed at (Bodies.aim) while that body lives.
function Combat.swingAt(a)
	local body=a.pending and a.pending.aim
	return if body and body.alive then body.position else a.target.root.Position
end
function Combat:updateActor(a,dt)
	local now=self.now
	if a.health<=0 then
		a.hum:Move(Vector3.zero)
		local flight=a.koFlight
		if flight and a.reaction and now>=(a.hitstopUntil or 0) then
			-- The final blow in slow motion: the flight runs at SlowScale for
			-- SlowFor seconds, then eases back to full speed (Ease).
			local F=Config.FinalBlow
			local t=now-flight.at
			-- (24/11) the decisive blow's own hold (Matches.roundOver)
			local slowFor,slowScale=flight.slowFor or F.SlowFor,flight.slowScale or F.SlowScale
			local scale=if t<slowFor then slowScale else math.min(1,slowScale+(t-slowFor)/F.Ease*(1-slowScale))
			Brawler.step(self,a,dt*scale)
			if a.reaction=="Knockback" and not a.airborne then
				a.reaction="Knockdown";a.groundPose="Knockdown";a.reactionStartedAt=now;a.reactionUntil=now+F.Settle
			end
			local v=a.reactionVelocity or Vector3.zero
			if a.reaction=="Wakeup" or not a.reaction or (not a.airborne and Vector3.new(v.X,0,v.Z).Magnitude<1.5 and t>slowFor) then
				-- Down for good: the KO pose takes the body where it came to rest.
				a.reaction=nil;a.reactionVelocity=nil;a.koFlight=nil;a.groundPose=nil
				a.root.AssemblyLinearVelocity=Vector3.zero
			end
			World.pose(a,now,dt)
		end
		return
	end
	-- Movement intents last exactly one frame; each control block re-declares its own.
	a.aimIntent=nil
	-- Directional memory for routes: the latest strong push, every frame.
	Brawler.observe(self,a)
	Defense.step(self,a,dt,now)
	-- A body resting on the floor has landed, whatever it is doing (Motor.settle).
	Motor.settle(a,self,now)
	-- A press made just before the body was free comes out now (Config.Late).
	local late=a.latePress
	if late then
		if now-late.at>late.window then
			a.latePress=nil
			-- (FEEL 05/11) buffered, never played: the body was not free in time.
			if a.playerInput then
				self:quiet(a,"BUSY")
				local stats=a.pressStats or {late=0,gate=0,refused=0,lost=0,reasons={}}
				a.pressStats=stats;stats.lost+=1
			end
		elseif a.state=="Neutral" and not a.reaction and now>=(a.hitstopUntil or 0) then
			a.latePress=nil
			local opts=table.clone(late.opts or {});opts.late=true
			self:request(a,late.action,late.aim,nil,opts)
		end
	end
	Techniques.expireSeals(self,a,now)
	-- A combo ends once the victim has been free to act for a moment.
	if a.reaction or a.state=="Stunned" then a.freeSince=nil elseif not a.freeSince then a.freeSince=now end
	if a.freeSince and now-a.freeSince>=Config.ComboScaling.Reset and (a.comboHits>0 or (a.wallSplats or 0)>0) then a.comboHits=0;a.comboDamage=0;a.wallSplats=0;a.splatPins=0;a.wallBounced=false;a.groundBounced=false end
	-- Substitution charges come back one at a time.
	if a.subCharges<Config.Substitution.Charges and now>=a.subRegenAt then
		a.subCharges+=1
		a.subRegenAt=if a.subCharges<Config.Substitution.Charges then now+Config.Substitution.Recharge else math.huge
		self:cue(a,"SUBSTITUTION READY",.6)
	end
	Techniques.stepIllusion(self,a,now)
	if a.state~="TechniqueChannel" and a.state~="Stunned" then
		local regen=a.def.ChakraRegen or Config.ChakraRegen
		-- Closed chakra points (Gentle Fist) slow the recovery.
		regen*=Brawler.tenketsuRegen(a,now)
		if (a.awakenUntil or 0)>now then regen*=a.def.Awakening.Regen or 1 end
		regen*=Families.regenScale(a,now)
		a.chakra=math.min(a.def.Chakra or Config.Chakra,a.chakra+regen*dt)
	end
	if (a.rotationUntil or 0)>now then self:stepRotation(a) end
	-- (22/11) the novice of the first fight has no sand shield (Server/Coach)
	if a.def.SandShield and not a.noSandShield and a.shieldCharges<a.def.SandShield.Charges and now>=(a.shieldRegenAt or 0) then
		a.shieldCharges+=1
		local rate=if (a.awakenUntil or 0)>now then (a.def.Awakening.ShieldRegen or 1) else 1
		a.shieldRegenAt=now+Combat.shieldRegen(a.def.SandShield)/rate
	end
	-- (x the wind: walking into a lane is slower, with it faster, Zones.speedScale;
	-- x buffs and slows, Families.speedScale)
	a.speedScale=(if (a.awakenUntil or 0)>now then Combat.awakeScale(a,"Speed",now) else 1)*Zones.speedScale(self,a)*Families.speedScale(a,now)
	-- Lee's gates open one by one while he is awakened (Combat.gateOf); each
	-- opening is announced once, by Techniques.gateStep (called from curseDrain
	-- below). (Integration 07/11: this older announcement and gateStep both
	-- pushed a "gate" contact, so every gate drew twice and the first one also
	-- drew on top of the awakening.)
	-- Family traits that act every frame (an Absorb buff drinking blades).
	Families.step(self,a,now)
	-- The curse mark burns the body that carries it (never to a KO), faster
	-- while it goes hungry (Techniques.curseDrain).
	Techniques.curseDrain(self,a,dt,now)
	BodyState.step(self,a,dt)
	-- Per-fighter steps registered by a fighter's module (Temari's glide).
	for _,step in Techniques.actorSteps or {} do step(self,a,dt,now) end
	-- Rooted while spinning or striking the sixty-four palms.
	if (a.rotationUntil or 0)>now or (a.flurryUntil or 0)>now then a.move=Vector3.zero end
	if now<(a.hitstopUntil or 0) then
		-- Weight, not a pause: the swing clock keeps running so the animation never
		-- drifts behind the hitbox, and only the frozen body is held still.
		a.hum:Move(Vector3.zero)
		if a.reaction then a.root.AssemblyLinearVelocity=Vector3.zero end
		World.pose(a,now,dt);return
	end
	if a.state~="Neutral" and a.state~="Guarding" and a.untilTime<=now then
		local pending=a.pending
		if a.state=="Startup" and pending then
			-- The slam's active window is its sized descent; everything else uses
			-- the authored active duration.
			self:setState(a,"Active",if pending.slamWindow and pending.slamWindow>0 then pending.slamWindow else pending.spec.active)
			a.activeAt=now
		elseif a.state=="Active" then
			Bangla.close(pending)
			-- The swing's own contact (Brawler.step), never a blade or a burn that
			-- landed while it was out.
			local brawl=pending~=nil and pending.kind=="Brawl"
			a.hitConfirmed=brawl and pending.contact==true
			-- A committed swing that never touched anything: report the whiff so
			-- the client can answer with air movement instead of silence.
			a.attackWhiffed=brawl and not a.hitConfirmed or nil
			if brawl and not a.hitConfirmed then
				self:pushImpact(a.root.Position+a.root.CFrame.LookVector*2.2,"whiff",false,{owner=a.id,fighter=a.fighterId,move=pending.name,variant=a.attackVariant})
				-- Genjutsu image / Sharingan Focus: a swing at the wrong place is read.
				Techniques.whiffRead(self,a,pending,now)
				-- A swing that met the world instead of a body marks it (EMB-004).
				WorldReaction.strike(self,a,pending)
			end
			local recovery=if pending then pending.spec.recovery else .22
			a.pending=nil; self:setState(a,"Recovery",recovery)
			-- Cancel philosophy: a string continues only on a clean hit. On block the
			-- attacker keeps a dodge cancel (and Itachi a shuriken cancel); a whiff
			-- keeps its full recovery.
			a.chainOpen=a.hitConfirmed and not a.hitBlocked and brawl and pending.spec.chain==true
			a.chainAt=now
			-- Combo model: a clean chain hit keeps its string for the chain window
			-- plus the grace; a whiff or a block ends it (the next press opens).
			if brawl then Brawler.settle(self,a,pending) end
			local whiffHeavy=brawl and pending.name=="Heavy" and not a.hitConfirmed
			a.recoveryCancelAt=if whiffHeavy then a.untilTime else now+recovery*(if a.hitConfirmed then .36 else .72)
		elseif a.state=="Rush" then
			-- The dash is over: its arrival (Brawler.arrive).
			Brawler.arrive(self,a)
		elseif a.state=="Pursuit" then
			-- The chase arrived: a short window in which a press is the arrival
			-- strike (air string up there, dash attack on the ground) or heavy.
			a.pending=nil;a.attackName=nil;self:setState(a,"Neutral",0)
			a.rushArriveUntil=now+Config.Rush.Arrive
			-- The chase stops where it arrives (Studio: its speed carried the
			-- body on into the one it reached).
			a.aimIntent=nil;Brawler.brake(a,Config.Rush.Carry or 8)
			-- (User 29/10 match: Gaara, Naruto chased a launched body and went on
			-- rising 10-13 studs past it.) The brake kept the climb: up there the
			-- body stops where it arrived and hangs for the follow-up.
			if a.airborne then
				local v=a.root.AssemblyLinearVelocity
				a.root.AssemblyLinearVelocity=Vector3.new(v.X,math.min(v.Y,0),v.Z)
				-- (Audit 29/10) .45 from the arrival: an early arrival kept the
				-- whole chase's hold and hung up to a second.
				a.airHold=now+.45
			end
		elseif a.state=="TechniqueChannel" and pending and Combat.charging(self,a,pending,now) then
			-- (Reference quality) Held: the technique keeps gathering (spec.Hold).
			a.untilTime=now+1/30
		elseif a.state=="TechniqueChannel" and pending then
			a.techCharge=nil
			-- What a held jutsu gathered, for the Sharingan that copied it.
			Copy.released(self,a,pending)
			-- State changes before payoff so simultaneous channels resolve deterministically.
			self:setState(a,"TechniqueActive",pending.spec.Active)
			-- (Embodiment) A technique that is a state of the body forms it
			-- here; the next strike releases it (Server/BodyState).
			-- A HoldState technique is held when cast in the open (not as a
			-- string's end, a teleport arrival or a plunge, not with its shaping
			-- clone struck down): BodyState then carries it.
			local hold=pending.spec.State or (pending.spec.HoldState and not pending.variant and not pending.cancelled and not pending.cloak
				and not (pending.shaper and not pending.shaper.alive) and pending.spec.HoldState)
			if hold then BodyState.enter(self,a,pending.spec,hold)
			else pending.implementation.execute(self,a,pending,now) end
			Brawler.event(self,a,"TechniqueResolved")
		elseif a.state=="TechniqueActive" and pending then
			a.pending=nil; self:setState(a,"TechniqueRecovery",pending.spec.Recovery)
			-- A utility jutsu (Flow) yields the second half of its recovery to a
			-- guard or a dodge: it flows back into movement instead of freezing.
			if pending.spec.Flow then a.recoveryCancelAt=now+pending.spec.Recovery*.5 end
		else
			a.pending=nil;a.attackName=nil; self:setState(a,"Neutral",0)
		end
	end
	if self.match.phase~="Duel" then a.hum:Move(Vector3.zero); return end
 -- A dodge that ends free hands its speed back (Evade.finish); one cut by a
 -- hit, an attack or a technique simply stops.
 if a.state~="Dodging" and a.evade then
  if a.state=="Neutral" and not a.reaction then Evade.finish(a) else a.evade=nil end
 end
	self:stepThrow(a)
	-- A guard key still held through a hit, a recovery or a throw comes back up
	-- as soon as the fighter is free. The automatic raise leaves guardPressedAt
	-- alone, so it never grants a fresh parry window.
	-- (Audit 29/10) Not on an empty tank: at 8 stamina it broke again 0.67 s
	-- later, a guard / stun loop the held key could not get out of.
	if a.guardWanted and a.state=="Neutral" and not a.guardHeld and not a.throwing and not a.reaction
		and not a.grabbedBy and not a.pending and Rules.canAct(a,now) and (a.stamina or 100)>=30 then
		a.guardHeld=true;self:setState(a,"Guarding",0)
	end
	-- Movement overhaul (Studio): out of a running strike the body slides on
	-- through its recovery, the speed fading, instead of standing dead still;
	-- the recovery's commitment (no new action) is unchanged.
	-- Combat convergence (Studio): a blocked blow used to move the guard in one
	-- frame (a 0.4-1.15 stud pop); the guard now skids back over a few frames.
	if a.guardSlide then
		local g=a.guardSlide
		-- (12/11, feel audit M1) No faster than the guard's skid clip slides its
		-- feet (Shared/StepSpeeds, from the ANIMATEUR): same distance, longer.
		local cap=StepSpeeds.guardSkid(a.fighterId)
		local step=math.min(g.remaining,math.min(g.speed,cap or math.huge)*dt)
		if step>0 and not a.reaction then g.remaining-=Motor.travel(a,self,g.dir,step) end
		g.speed=math.max(g.speed*math.exp(-dt*6),4)
		if g.remaining<=.01 or a.reaction then a.guardSlide=nil end
	end
	-- (Studio, §20 route: the sweep's travel ran out early in its active window,
	-- 112 -> 12 studs/s in one frame; the slide starts as soon as it is spent.)
	if a.strikeCarry and (a.state=="Recovery" or (a.state=="Active" and (a.travelRemaining or 0)<=.05)) and not a.reaction and a.strikeCarry.dir then
		local carry=a.strikeCarry
		carry.slide=(carry.slide or carry.speed)*math.exp(-dt*3) -- (real keys: at 6 the slide was ~3 studs/s by the end of the recovery, a visible stop before the hand-back)
		-- (12/11, feel audit M1) What is left of the run is a walk the end-of-blow
		-- legs can show (Shared/StepSpeeds), when the ANIMATEUR has given it.
		local legs=StepSpeeds.recovery(a.fighterId,nil)
		if legs then carry.slide=math.min(carry.slide,legs) end
		-- Never into the opponent: the slide stops short of a body ahead.
		local ahead=a.target and a.target.root and (a.target.root.Position-a.root.Position)
		local blocked=ahead and Vector3.new(ahead.X,0,ahead.Z).Magnitude<4.5 and ahead:Dot(carry.dir)>0
		if not blocked then Motor.travel(a,self,carry.dir,carry.slide*dt) end
	end
	if a.hop then
		local step=math.min(a.hop.remaining,a.hop.speed*dt)
		a.hop.remaining-=step
		Motor.travel(a,self,a.hop.direction,step)
		if a.hop.remaining<=.01 or a.reaction then a.hop=nil end
	end
	if a.castId and not a.pending and not a.throwing and a.state~="TechniqueRecovery" then a.castId=nil end
	-- A cast that started off-line turns into its aim through the channel.
	if a.castFace then
		if (a.state=="TechniqueChannel" or a.state=="TechniqueActive") and (a.rotationUntil or 0)<=now then self:turnToward(a,a.castFace,dt,1440)
		elseif a.state~="TechniqueChannel" and a.state~="TechniqueActive" then a.castFace=nil end
	end
	if Brawler.step(self,a,dt) then World.pose(a,now,dt); return end
	-- (07/11, game feel) In an exchange: one's own blow or a reaction keeps the
	-- free body engaged on the opponent a moment after it (Combat.engaged).
	if a.reaction or (a.pending and a.pending.kind=="Brawl") then a.engagedUntil=now+Config.Engaged.Hold end
	if a.target and a.target.health<=0 and (a.state=="Neutral" or a.state=="Guarding") then
		-- (19/12, the CM's W2: « toujours tourné vers le vaincu, même en
		-- marchant ») The fight is over: the winner's chest leaves the fallen
		-- body; walking, he faces where he walks (a scene's walk away turns
		-- his back on the hole), standing, he stays as he is.
		a.hum.AutoRotate=false
		local m=Vector3.new(a.move.X,0,a.move.Z)
		if m.Magnitude>.3 then self:turnToward(a,m,dt,Config.Facing.Won) end
	elseif a.locked and (a.state=="Neutral" or a.state=="Guarding") then
		a.hum.AutoRotate=false
		self:faceLocked(a,dt)
	elseif not a.locked and a.look and (a.state=="Neutral" or a.state=="Guarding") and not a.airborne then
		-- (DEC-031, user 03/11: "Storm total") Free: the body faces where the
		-- player looks (the mouse turns the lens, as Roblox's shift lock); the
		-- stick strafes. Strikes and jutsu then go where he looks.
		-- (07/11, game feel) Engaged in an exchange up close, the chest stays
		-- on the opponent (Combat.engaged): the body no longer swings back to
		-- the lens between two blows, and it faces a blow coming at it.
		a.hum.AutoRotate=false
		if Combat.engaged(self,a) then self:turnToward(a,a.target.root.Position-a.root.Position,dt,Config.Facing.Neutral)
		else self:turnToward(a,a.look,dt,1080) end
	elseif a.playerInput and not a.locked and not a.look and a.state=="Neutral" and not a.airborne and a.target
		and (not a.move or Vector3.new(a.move.X,0,a.move.Z).Magnitude<.3)
		and (a.target.root.Position-a.root.Position).Magnitude<Config.SoftLock.Face then
		-- (Soft lock, free lens on the pad) standing near him, the body
		-- faces him: the next blow starts at him; moving, it faces its way.
		a.hum.AutoRotate=false
		self:turnToward(a,a.target.root.Position-a.root.Position,dt,Config.Facing.Neutral)
	else a.hum.AutoRotate=not a.locked end
	-- (DEC-031, the user's own play 03/11: his own recoveries were most of
	-- his "freezes", the stick held and the body planted) Past the cancel
	-- point the stick drifts the body at a walk's fraction; the string, its
	-- routes and the punish window before the cancel point stay as they were.
	if (a.state=="Recovery" or a.state=="TechniqueRecovery") and not a.airborne and not a.reaction and not a.wall
		and now>=(a.recoveryCancelAt or math.huge) and a.move and Vector3.new(a.move.X,0,a.move.Z).Magnitude>.5 then
		Motor.travel(a,self,a.move,Combat.RECOVERY_DRIFT*dt)
	end
	if a.state=="Dodging" then
		Evade.step(a,self,Motor.travel)
	elseif a.state=="Pursuit" and (a.shadowUntil or 0)>now then
		-- Shadow of the Dancing Leaf: glued just behind and below the rising
		-- body, closing the gap in proportion to it (no overshoot, no bobbing).
		local b=a.target
		local back=a.root.Position-b.root.Position;back=Vector3.new(back.X,0,back.Z)
		back=if back.Magnitude>.1 then back.Unit else -b.root.CFrame.LookVector
		-- Where the rising body will be when the follow ends (not where it is).
		local ahead=math.max(0,(a.shadowUntil or now)-now)
		local rise=if b.reaction and b.reactionVelocity then b.reactionVelocity else Vector3.zero
		local fall=if b.reaction and b.airborne then 37.5*ahead*ahead else 0
		local point=Combat.steerChase(a,b.root.Position+rise*ahead-Vector3.new(0,fall,0)+back*2.1-Vector3.new(0,1.1,0),dt)
		local offset=point-a.root.Position
		a.airborne=true
		a.aimIntent={target=point,speed=math.clamp(offset.Magnitude*16,0,140),acceleration=3200}
		local flat=Vector3.new(-back.X,0,-back.Z)
		a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+flat)
	elseif a.state=="Pursuit" then
		-- Reach the victim in three dimensions, but kinetically: the chase keeps
		-- a continuous velocity instead of being teleported frame by frame. A
		-- body in a reaction flies on its reactionVelocity (its root velocity is
		-- held at zero), so that is what the chase leads. It arrives on its own
		-- side of the body, a step short and a little below, facing it, and ends
		-- as soon as the body is within reach and an air strike can follow it.
		local b=a.target
		local elapsed=now-(a.pursuitStarted or now)
		local remaining=math.max(.04,(a.pursuitDuration or .24)-elapsed)
		local velocity=if b.reaction and b.reactionVelocity then b.reactionVelocity else b.root.AssemblyLinearVelocity
		-- Lead to the end of the chase: it sets off for the intercept.
		local lead=remaining
		local fall=if b.reaction and b.airborne then 37.5*lead*lead else 0
		local predicted=b.root.Position+velocity*lead-Vector3.new(0,fall,0)
		local line=a.pursuitLine or Motor.flatLook(a)
		local point=Combat.steerChase(a,predicted-line*2.6-Vector3.new(0,.6,0),dt)
		local toward=point-a.root.Position
		local distance=(b.root.Position-a.root.Position).Magnitude
		local face=Vector3.new(b.root.Position.X-a.root.Position.X,0,b.root.Position.Z-a.root.Position.Z)
		-- (Combat convergence: bounded, a chase no longer snaps the body round.)
		if face.Magnitude>.3 then self:turnToward(a,face,dt,Config.Chase.Turn) end
		if Brawler.chaseArrived(self,a) then
			a.untilTime=math.min(a.untilTime,now)
		elseif toward.Magnitude>.2 then
			-- Reach the window in time, then ease in on approach so the chaser
			-- never overshoots its own target and snaps back.
			local speed=math.clamp(toward.Magnitude/math.max(remaining,.06),70,420)
			if distance<7 then speed=math.min(speed,60+distance*distance*3) end
			a.aimIntent={target=point,speed=speed,acceleration=1600}
		end
	elseif a.state=="Rush" then
		-- Chakra dash toward its arrival point (Brawler.rushPlan): a step short of
		-- the body, an angle beside it, or a committed line through it.
		local r=a.rush
		if not r then a.untilTime=math.min(a.untilTime,now)
		else
			local b=a.target
			if not r.line and (not r.commitAt or now<r.commitAt) then r.goal=Brawler.rushGoal(a,r) end
			local toTarget=Vector3.new(b.root.Position.X-a.root.Position.X,0,b.root.Position.Z-a.root.Position.Z)
			local toGoal=Vector3.new(r.goal.X-a.root.Position.X,0,r.goal.Z-a.root.Position.Z)
			local committed=r.line~=nil or (r.commitAt~=nil and now>=r.commitAt)
			local face=if committed then toGoal elseif toTarget.Magnitude>.1 then toTarget else toGoal
			-- (Combat convergence, Studio: 3000 deg/s snaps when the dash committed
			-- to its line; the body now swings onto it.)
			if face.Magnitude>.1 then self:turnToward(a,face,dt,1440) end
			-- Combat convergence (Studio: two dashes meeting closed 5.8 -> 1.4 studs
			-- in one frame and the bodies merged): the arrival reads the closing
			-- speed of both bodies, so it stops a frame early rather than inside.
			local closing=if toTarget.Magnitude>.1 then math.max(0,(a.root.AssemblyLinearVelocity-b.root.AssemblyLinearVelocity):Dot(toTarget.Unit)) else 0
			if toGoal.Magnitude<.6 or (not r.line and toTarget.Magnitude-closing*dt<=r.arrive) then
				-- Stopped this frame, not on the next state change: the solver would
				-- carry the dash speed one more step.
				a.untilTime=math.min(a.untilTime,now)
				if not r.line then a.aimIntent=nil;Brawler.brake(a,Config.Rush.Carry or 8) end
			else a.aimIntent={target=a.root.Position+toGoal,speed=r.speed,acceleration=1100} end
		end
	elseif (a.state=="Startup" or a.state=="Active") and a.pending and a.pending.kind=="Brawl" and a.attackName=="WallDive" then
		-- Wall dive: a beat crouched against the wall (held by airHold), then a
		-- straight lunge at the opponent's body.
		local delta=a.target.root.Position-a.root.Position
		local flat=Vector3.new(delta.X,0,delta.Z)
		-- (Free fights: the dive snapped 125-165 degrees off the wall in one
		-- frame; the crouched beat now swings the body round.)
		if flat.Magnitude>.1 then self:turnToward(a,flat,dt,2400) end
		if a.state=="Active" and delta.Magnitude>2.8 then
			-- (Audit 03/11, B02) From straight above, the lunge ends beside him
			-- on this side, not on top of his head.
			local goal=a.target.root.Position-delta.Unit*2.4
			if flat.Magnitude<2.4 then
				local side=if flat.Magnitude>.1 then flat.Unit else Motor.flatLook(a)
				goal=a.target.root.Position-side*2.4
			end
			a.aimIntent={target=goal,speed=92,acceleration=2600}
		end
	elseif a.state=="Startup" and a.vault and a.vault.serial==a.attackSerial and now<a.vault.untilTime+.05 then
		-- (Continuity blocker) A vault over the body (the Lion Combo's flip):
		-- a short kinetic arc to its point, never a relocation.
		if a.vault.over and a.target then a.vault.goal=a.target.root.Position+a.vault.over end
		local to=a.vault.goal-a.root.Position
		local left=math.max(.03,a.vault.untilTime-now)
		a.aimIntent={target=a.vault.goal,speed=math.clamp(to.Magnitude/left,20,160),acceleration=4000}
	elseif a.state=="Active" and a.pending and a.pending.kind=="Brawl" and a.attackName=="Slam" and a.pending.falls then
  -- The slam owns a continuous plunge: a constant downward velocity with bounded
  -- acceleration, plus a gentle drift onto the victim. No per-frame correction.
  local delta=a.target.root.Position-a.root.Position
  local horizontal=Vector3.new(delta.X,0,delta.Z)
  if horizontal.Magnitude>2.7 then
   -- Horizontal only: an aimed move toward a point at the same height braked
   -- the plunge (vertical velocity pulled toward 0) and moved it twice.
   Motor.travel(a,self,horizontal,math.min(horizontal.Magnitude-2.7,42*dt))
  end
  if a.airborne and a.carry and now<a.carry.fallAt then
   -- (25/12) he has just taken hold of it: the two of them tip over before they go down
   a.root.AssemblyLinearVelocity=Vector3.zero
  elseif a.airborne then
   local landed=Motor.descend(a,self,118,dt)
   if landed or a.root.Position.Y<=self.match.origin.Y+3.6 then
    a.hum:ChangeState(Enum.HumanoidStateType.Landed)
    a.airborne=false;a.airHold=0
    a.root.AssemblyLinearVelocity=Vector3.zero
    if a.carry then Brawler.crash(self,a) end
   end
  end
	elseif (a.state=="Startup" or a.state=="Active") and a.pending and a.pending.kind=="Brawl" and a.pending.spec.air and not a.pending.spec.orbit then
  local delta=a.target.root.Position-a.root.Position
  if delta.Magnitude<10 and self:lineOfSight(a,a.target) then
		 local horizontal=Vector3.new(delta.X,0,delta.Z)
		 -- Arm's length, as on the ground (free fights: an air string held the
		 -- bodies 2.7 studs apart, inside a juggled body and its held blade).
		 local reach=a.pending.spec.contact or 3.6
		 local planar=if horizontal.Magnitude>reach then horizontal.Unit*math.min(horizontal.Magnitude-reach,30*dt) else Vector3.zero
		 local vertical=math.clamp(delta.Y,-48*dt,48*dt)
		 if math.abs(delta.Y)<.45 then vertical=0 end
		 local correction=planar+Vector3.new(0,vertical,0)
   -- (Audit 29/10, user: "quand on saute et qu'on redescend avec un coup")
   -- Held in an air string (airHold) the body is placed; a jump-in strike
   -- with no hold keeps falling on its arc and is only drawn to arm's length
   -- (Motor.flight zeroed its speed every frame: it hovered while swinging).
   if (a.airHold or 0)>now then Motor.flight(a,self,correction)
   else
    local v=a.root.AssemblyLinearVelocity
    Motor.flight(a,self,planar)
    a.root.AssemblyLinearVelocity=v
   end
  end
 elseif (a.state=="Startup" or a.state=="Active") and a.pending and a.pending.kind=="Brawl" and a.travelRemaining>0 then
		local toTarget=Combat.swingAt(a)-a.root.Position
		local flatTarget=Vector3.new(toTarget.X,0,toTarget.Z)
		local gap=a.pending.spec.contact or 3.6
		-- Combat convergence: the step-in steers during the startup only. Once
		-- the strike is out it is committed: a body that slipped aside is
		-- overshot (a whiff that reads), not followed by a magnet.
		-- (QA 14/11, D1) a chase's arrival strike follows the body it chased
		-- through its active frames (Brawler.lunge sized its reach).
		local arrival=a.flashStrike~=nil and a.flashStrike==a.attackSerial
		local committed=a.state=="Active" and not arrival
		-- How far the step-in may still go: to the contact with the body.
		-- (18/12, the CM's pilot P4: the Rasengan dodged by the AfterImage
		-- stopped dead, its body 3 studs behind him) A committed running blow
		-- (a dash strike, a flying kick, a held jutsu let go: Combat.RUNNING,
		-- spec.world) whose body is behind it now is overshot: its momentum
		-- runs on to the end of its travel, into the wall behind if there is
		-- one (WorldReaction.strike). A string's jab still stops short.
		local room=flatTarget.Magnitude-gap
		local p=a.pending
		local running=p.rasengan==true or p.spec.world~=nil or Combat.RUNNING[p.name]==true
		if committed and running and a.travelDirection.Magnitude>.5 and flatTarget:Dot(a.travelDirection)<=0 then room=math.huge end
		if room>0 then
			local elapsed=now-(a.attackStarted or now)
			local progress=math.clamp(elapsed/a.pending.spec.travelTime,0,1)
			local drive=.32+1.18*math.sin(progress*math.pi)
			if flatTarget.Magnitude>.1 and (a.state=="Startup" or arrival) then a.travelDirection=(a.travelDirection:Lerp(flatTarget.Unit,math.min(1,dt*10))).Unit end
			local distance=math.min(a.travelRemaining,a.pending.spec.travel*drive*dt/a.pending.spec.travelTime,room)
			a.travelRemaining-=Motor.travel(a,self,a.travelDirection,distance)
		end
	end
 local attack=a.pending
 if attack and attack.kind=="Brawl" and (a.state=="Startup" or a.state=="Active") then
  local delta=Combat.swingAt(a)-a.root.Position
  local flat=Vector3.new(delta.X,0,delta.Z)
  -- A locked strike starting up to 11 studs out turns into the opponent here
  -- (Brawler.start no longer snaps the body round in one frame).
  -- (The wall dive owns its own turn, above.)
  -- (Soft lock, user 03/11, his own play in the free lens: Light1 thrown
  -- 164-179 deg away from Itachi, four strikes in five in the air) Not
  -- locked on, a strike starting within SoftLock.Reach turns to him, even
  -- from behind, over its startup.
  if not a.locked and a.state=="Startup" and attack.softDir then
   -- (07/11, game feel: blows out at 50-86 deg off the body they hit) the
   -- turn is done by the time the blow comes out.
   self:turnToward(a,attack.softDir,dt,Combat.finishTurn(a,attack.softDir,now,dt,Config.SoftLock.Rate))
  end
  if flat.Magnitude>2 and flat.Magnitude<(if a.state=="Startup" and a.locked then 11 else 9) and attack.name~="WallDive" and not (attack.softDir and a.state=="Startup") then
   local tangent=Vector3.new(-flat.Z,0,flat.X).Unit
   local spec=attack.spec
   if spec.orbit and a.state~="Recovery" then
    -- Lateral routes: swing around the opponent's guard while striking (an
    -- air switch vaults all the way to the other side).
    if spec.air then
     -- (25/12, measured on the drawn fight: he ended the turn 5.1 studs off and up to 2.3 under him, his heel in the
     -- void) at arm's length all the way round, and level with him, as every other blow of the air.
     local to=a.target.root.Position-a.root.Position
     local out=Vector3.new(to.X,0,to.Z)
     local over=out.Magnitude-(spec.contact or 3.6)
     local near=if over>0 and over<8 then out.Unit*math.min(over,34*dt) else Vector3.zero
     Motor.flight(a,self,tangent*(a.angleSide or 1)*dt*spec.orbit+near+Vector3.new(0,if math.abs(to.Y)<.3 then 0 else math.clamp(to.Y,-48*dt,48*dt),0))
    else Motor.travel(a,self,tangent*(a.angleSide or 1),dt*spec.orbit) end
   elseif a.fighterId=="Flashstep" and spec.angle then
    Motor.travel(a,self,tangent*(if spec.angle<0 then -1 else 1),dt*(if a.airborne then 9 else 7))
   elseif a.fighterId=="Mirage" and a.state=="Active" and a.hitConfirmed and (attack.name=="Light3" or attack.name=="Air2") then
    Motor.travel(a,self,-flat,dt*9)
   end
   -- Combat convergence (Studio: 1400-1900 deg/s root snaps at strike
   -- starts): a bounded turn in the startup; a strike already out only
   -- adjusts slowly (a body that slipped away is not chased round by the
   -- swing); lateral routes still track it.
   -- (A fighter's own weight in the turn, StrikeTurnScale: Zabuza's cleaver
   -- swings round slower, Itachi's economy turns a little sharper.)
   -- (Continuity blocker: magnetic facing) A strike turns little once it
   -- has started and barely while it is out: a body that slipped aside is
   -- missed, not tracked; one that went past behind is not turned to at all
   -- (the overshoot reads; the next action turns round).
   local look=Vector3.new(a.root.CFrame.LookVector.X,0,a.root.CFrame.LookVector.Z)
   local behind=not attack.aim and look.Magnitude>.01 and look.Unit:Dot(flat.Unit)<math.cos(math.rad(115))
   -- (A strike pushed at another body, a clone at his side, turns to it.)
   -- (07/11, game feel) A free player's strike faces him by its first
   -- active frame (Combat.finishTurn); the lock keeps its bounded turn.
   local turn=if spec.orbit or spec.angle then 1080 elseif attack.aim then 900
    elseif a.state=="Startup" and not a.locked and a.playerInput then Combat.finishTurn(a,flat,now,dt,Config.Facing.Startup)
    elseif a.state=="Startup" then Config.Facing.Startup else Config.Facing.Active
   if not behind then self:turnToward(a,flat,dt,turn*(a.def.StrikeTurnScale or 1)) end
  end
 end
	if a.landedAtSerial~=a.model:GetAttribute("MovementLandedAt") then
		a.landedAtSerial=a.model:GetAttribute("MovementLandedAt")
		-- Only a real drop shakes the lens and throws debris; a ninja jump lands
		-- light (Motor still leaves its small dust ring).
		if a.landedAtSerial and a.model:GetAttribute("MovementHardLanding")==true then self:pushImpact(a.root.Position,"landing",false) end
	end
	if a.aimIntent then
		-- Chase, slam drift and any other aimed motion outrank the hover window;
		-- hovering exists to hold a fighter still, never to cancel their movement.
		Motor.step(a,self,dt,now)
	elseif a.state=="Active" and a.attackName=="Slam" and a.airborne and a.pending and a.pending.falls then
		-- The slam branch above already drove this frame's plunge; holding the
		-- body here would zero it every frame (a ~5 studs/s float, not a dive).
	elseif now<(a.airHold or 0) and a.airborne then
		a.root.AssemblyLinearVelocity=Vector3.zero; a.hum:Move(Vector3.zero)
	else Motor.step(a,self,dt,now) end
	-- (19/11) a body stuck above the floor of a duel in Konoha: back on it
	if self.match.radius then self:unstick(a,now) end
	-- Server-owned humanoids + server-clamped arena coordinates.
	local p=a.root.Position
	if Vector3.new(p.X-self.match.origin.X,0,p.Z-self.match.origin.Z).Magnitude>self:reach() or p.Y<self.match.origin.Y-3 then
		-- (Fluidity audit 05/11) A body pressed against the arena's edge is held
		-- on it every frame: that is not a teleport. Declared as one (a new warp
		-- serial each frame: 53 in 41 s of Studio duel, mostly through Wall
		-- Dives), the client dropped its smoothing on that body for as long as
		-- it stayed there. Only a real jump (a fall under the floor) still is.
		local q=self:clamp(p)
		if (q-p).Magnitude>4 then self:relocate(a,p)
		else
			local look=a.root.CFrame.LookVector
			a.model:PivotTo(CFrame.lookAt(q,q+Vector3.new(look.X,0,look.Z)))
			a.root.AssemblyLinearVelocity=Vector3.zero
		end
	end
	World.pose(a,now,dt)
end
local IMPACT_STYLE={wire="shuriken",kunai="kunai",marked="kunai",shuriken="shuriken",wind="jutsu",fireball="fire",phoenix="ember",palm="palmburst",sand="sandhit",sandwave="sandburst"}
-- Eight Trigrams Rotation: blades and fire near the dome are deflected, and an
-- opponent inside it is thrown out once. Repelling a strike opens a counter.
local REFLECTED={kunai="kunai",shuriken="shuriken",marked="kunai"}
function Combat:stepRotation(a)
	-- Skill builds: a wider dome (rotationReach) and blades sent back at their
	-- thrower (rotationReflect), both set by Techniques.Rotation from the spec.
	local reach=a.rotationReach or Techniques.ROTATION_REACH or 7
	-- The dome sweeps away the enemy bodies inside it (shadow clones): thrown
	-- out of it, then gone (27/11, the CM's Naruto vs Neji)
	Bodies.area(self,a,a.root.Position,reach,Techniques.ROTATION_THROW or 44)
	for i=#self.projectiles,1,-1 do
		local p=self.projectiles[i]
		if p.a~=a and (p.position-a.root.Position).Magnitude<=reach+1.5 then
			table.remove(self.projectiles,i)
			self:pushImpact(p.position,"deflect",false,{projectile=p.id,kind=p.kind,owner=p.a.id,direction=-p.direction})
			Brawler.event(self,a,"Deflect")
			local thrower=p.a
			if a.rotationReflect and REFLECTED[p.kind] and thrower.health>0 and a.target==thrower then
				local gap=(thrower.root.Position-p.position).Magnitude
				local back=self:projectile(a,thrower.root.Position,p.speed,gap+8,p.damage,REFLECTED[p.kind],nil,{origin=p.position})
				back.bounced=true
				Brawler.event(self,a,"Reflect")
			end
		end
	end
	local b=a.target
	a.rotationHit=a.rotationHit or {}
	if b and b.health>0 and not a.rotationHit[b] and (b.root.Position-a.root.Position).Magnitude<=reach then
		a.rotationHit[b]=true
		local attacking=b.state=="Startup" or b.state=="Active" or b.state=="Pursuit"
		local away=b.root.Position-a.root.Position;away=Vector3.new(away.X,0,away.Z)
		away=if away.Magnitude>.1 then away.Unit else a.root.CFrame.LookVector
		self.damageTag="Rotation"
		local hit=self:damage(a,b,a.rotationDamage or 6,false,false)
		self.damageTag=nil
		if self.match.phase~="Duel" then return end
		-- The dome throws a body that was only standing in it out, even through a
		-- guard; a strike it turns aside staggers out of the dome instead, still
		-- inside the palm that answers (Techniques.rotationCounter).
		if hit then
			if attacking and b.airborne then Brawler.react(self,b,"Juggled",away*16+Vector3.new(0,14,0),.6,a)
			elseif attacking then Brawler.react(self,b,"HitStun",away*20,.6,a)
			else Brawler.react(self,b,"Knockback",away*48+Vector3.new(0,18,0),.55,a) end
		end
		self:pushImpact(b.root.Position,"repel",true,{owner=a.id,direction=away})
		if attacking then
			a.counterUntil=self.now+.9
			a.counterReach={expires=self.now+.9,max=7,variant="TrigramCounter"}
			Brawler.event(self,a,"Repel")
			self:cue(a,"ROTATION • REPELLED • COUNTER",.8);self:cue(b,"REPELLED",.6)
			Techniques.rotationCounter(self,a)
		end
	end
end
-- Delayed releases (hidden shuriken, the Phoenix Flower volley). Each entry
-- re-checks its owner when it fires, so a hit fighter never keeps throwing.
function Combat:schedule(at,fn)
	self.scheduled=self.scheduled or {}
	table.insert(self.scheduled,{at=at,fn=fn})
end
function Combat:runScheduled()
	local list=self.scheduled
	if not list or #list==0 then return end
	local due={}
	for i=#list,1,-1 do if list[i].at<=self.now then table.insert(due,1,list[i]);table.remove(list,i) end end
	for _,entry in due do
		if self.match.phase~="Duel" then return end
		entry.fn()
	end
end
local function closestOnSegment(a,b,point)
	local ab=b-a
	local length=ab:Dot(ab)
	if length<1e-6 then return a end
	return a+ab*math.clamp((point-a):Dot(ab)/length,0,1)
end
-- A Katon blast: the impact flash, a short splash, then flames that keep the
-- ground dangerous for a moment.
function Combat:fireExplosion(p,position,direct)
	local target=p.a.target
	-- A blast that misses the body becomes space denial: a wider patch of
	-- burning ground that holds the lane for a few seconds.
	if direct then self:addHazard(p.a,position,5.5,1.5,p.damage*.6,"Fire")
	else self:addHazard(p.a,position,7.5,3.2,p.damage*.45,"Fire") end
	if not direct and target and target.health>0 then
		local delta=target.root.Position-position
		if delta.Magnitude<=7.5 and workspace:Raycast(position,delta,self:rayParams(true))==nil then
			self.damageTag="splash"
			self:damage(p.a,target,p.damage*.5,false,false)
			self.damageTag=nil
		end
	end
end
-- Skill-build riders (SkillBuilds) on a clean projectile hit: a chase window
-- (Wind Cut, or a ricochet/Geometry blade with ToolMastery.Chase), a closed
-- chakra point (Vacuum Palm) and the fire patch of a blade that crossed the
-- thrower's burning ground. Inert for canonical kits.
function Combat:projectileRiders(p,target)
	local riders=p.riders or {}
	local owner=p.a
	local mastery=owner.def.ToolMastery
	local chase=riders.chase
	if not chase and p.bounced and p.kind=="shuriken" and mastery and mastery.Chase then chase=mastery.Chase end
	if chase then
		owner.pursuitUntil=math.max(owner.pursuitUntil or 0,self.now+chase)
		self:cue(owner,if p.kind=="wind" then "GUST • E TO CHASE" else "BLADE • E TO PURSUE",chase)
		Brawler.event(self,owner,"RiderChase")
	end
	if riders.tenketsu and owner.def.GentleFist and target.health>0 then
		Brawler.gentleFist(self,owner,target,false)
		self:cue(owner,"VACUUM PALM • POINT CLOSED",.6)
	end
	if p.ignited and mastery and mastery.FireBlades then
		self:addHazard(owner,Vector3.new(target.root.Position.X,self.match.origin.Y+.5,target.root.Position.Z),2.5,mastery.FireBlades.Patch,p.damage,"Fire")
	end
end
-- Fire Geometry (skill build): a thrower's shuriken that crosses his own
-- burning ground catches fire once (+damage, an ember on the client).
function Combat:igniteBlade(p)
	local fire=p.a.def.ToolMastery.FireBlades
	for _,h in self.hazards do
		if h.a==p.a and h.kind=="Fire" then
			local d=p.position-h.position
			if Vector3.new(d.X,0,d.Z).Magnitude<=h.radius and math.abs(d.Y)<6 then
				p.ignited=true;p.damage+=fire.Damage
				self:pushImpact(p.position,"ember",false,{projectile=p.id,kind=p.kind,owner=p.a.id,direction=p.direction})
				Brawler.event(self,p.a,"BladeIgnited")
				return true
			end
		end
	end
	return false
end
function Combat:projectileHit(p,target,position,normal)
	-- (04/11) Minato's space-time barrier takes the thrown thing into its seal.
	if Families.warpsProjectile(self,p,target,position) then return end
	local style=p.style or IMPACT_STYLE[p.kind] or (if Looks[p.kind] then "look" else "shuriken")
	self:pushImpact(position,style,p.kind=="fireball",{projectile=p.id,kind=p.kind,normal=normal,owner=p.a.id,victim=target.id,direction=p.direction,charge=p.charge})
	-- The entry still finishes the blade on the client; it only reads as a body
	-- hit once the defence has resolved. A blade that was evaded, parried or
	-- absorbed ends silently ("spent"): the defence pushed its own effect.
	local entry=self.impacts[#self.impacts]
	-- (Stage 6) where a Water Dragon ends the ground stays wet; fire reaching
	-- Gaara melts a charge of his sand.
	Interactions.ended(self,p,position)
	-- (06/11) the water reached him: soaked, lightning runs through him.
	Interactions.soak(self,p,target)
	Interactions.fireOnSand(self,p,target)
	self.damageTag=p.kind
	self.hitOrigin=position-p.direction*4
	self.shieldBreak=p.breaksShield
	self.thrownHit=p
	local damaged=self:damage(p.a,target,p.damage,false,false)
	-- (06/11) the ground under the body takes a big flight's blow too
	pcall(WorldReaction.projectileOnBody,self,p,target.root.Position)
	self.thrownHit=nil
	if not damaged and entry and entry.projectile==p.id then entry.style="spent";entry.heavy=false end
	self.hitOrigin=nil
	self.shieldBreak=nil
	self.damageTag=nil
	if self.match.phase~="Duel" then return end
	-- Infused objects add their own consequence (guard crush, shock, ignition,
	-- gust, current through a wire) once the defence has resolved.
	if p.chakra then
		if entry and entry.projectile==p.id then entry.infusion=p.infusion end
		Chakra.contact(self,p,target,damaged)
		if self.match.phase~="Duel" then return end
	end
	-- (Audit 04/11) this blow's guard (impactStyle is the last blow's: an
	-- absorbed wave read a stale block and broke a guard that was never up).
	local guarded=damaged and target.impactStyle=="block"
	-- (21/11, DEC-045) the ninja's nature on the blade, his tag where it fell.
	if p.ninja then NinjaArts.hit(self,p.a,target,"kunai",damaged,guarded) end
	if p.tag then NinjaArts.tagEnd(self,p,target.root.Position) end
	if self.match.phase~="Duel" then return end
	-- A family object's contact fields (Families.contact): bind, drain, slow...
	if p.family then
		Families.projectileHit(self,p,target,damaged,guarded,position)
		if self.match.phase~="Duel" then return end
	end
	if damaged and not guarded then
		if p.kind=="sandwave" then
			Techniques.bindInSand(self,p.a,target,p.wet)
		elseif p.kind=="wire" then
			Techniques.wireBind(self,p.a,target,p.riders,p.direction)
		elseif p.kind=="palm" then
			-- Vacuum Palm: a wall of air that carries the body away.
			local push=Vector3.new(p.direction.X,0,p.direction.Z)
			if push.Magnitude<.05 then push=p.a.root.CFrame.LookVector end
			Brawler.react(self,target,"Knockback",push.Unit*54+Vector3.new(0,12,0),.5,p.a,"VacuumPalm")
		elseif p.kind=="wind" then
			target.root.AssemblyLinearVelocity=p.direction*37+Vector3.new(0,14,0)
		elseif p.kind=="fireball" then
			local push=Vector3.new(p.direction.X,0,p.direction.Z)
			if push.Magnitude<.05 then push=p.a.root.CFrame.LookVector end
			-- (Reference quality) a held breath throws the body down and away.
			local charge=p.charge or 0
			if charge>=.5 then Brawler.react(self,target,"Knockdown",push.Unit*(46+20*charge)+Vector3.new(0,26+8*charge,0),.8,p.a)
			else Brawler.react(self,target,"Knockback",push.Unit*44+Vector3.new(0,20,0),.55,p.a) end
		elseif p.reaction then
			-- A flight that names its reaction (impulse: lift, push along its line):
			-- a real Knockback, so the wind can splat a body on a wall at range.
			local push=Vector3.new(p.direction.X,0,p.direction.Z)
			if push.Magnitude<.05 then push=p.a.root.CFrame.LookVector end
			local impulse=p.impulse or Vector3.new(0,12,40)
			Brawler.react(self,target,p.reaction,push.Unit*impulse.Z+Vector3.new(0,impulse.Y,0),p.stun or .5,p.a)
		end
		if p.riders or p.bounced or p.ignited then self:projectileRiders(p,target) end
	end
	-- Blades thrown at a body pinned against a wall nail it there a little longer
	-- (Itachi's precision): the wall phase is extended, never restarted.
	if damaged and not guarded and (p.kind=="shuriken" or p.kind=="kunai" or p.kind=="marked") and target.reaction=="WallSplat" then
		Brawler.pin(self,target,.34,p.a)
	end
	-- A guarded blast is absorbed whole: no burning ground under a raised guard.
	if p.kind=="fireball" and not guarded then self:fireExplosion(p,position,true) end
	-- A marked blade that connects leaves its seal on the body; a guarded one
	-- drops at the guard's feet.
	if p.onSurface then
		if damaged and not guarded and target.health>0 then p.onSurface(position,normal or Vector3.yAxis,target)
		else
			local floor=workspace:Raycast(target.root.Position,Vector3.new(0,-8,0),self:rayParams(true))
			p.onSurface(if floor then floor.Position else position,if floor then floor.Normal else Vector3.yAxis)
		end
	end
end
function Combat:projectileSurface(p,hit)
	Interactions.ended(self,p,hit.Position)
	if p.tag and hit.Instance.CanCollide then NinjaArts.tagEnd(self,p,hit.Position+hit.Normal*.4) end
	local style=if p.kind=="fireball" then "fire" elseif p.kind=="phoenix" then "ember" elseif p.kind=="wind" then "jutsu" elseif p.kind=="palm" then "palmburst" elseif Looks[p.kind] and not IMPACT_STYLE[p.kind] then "look" else "stick"
	-- A family object that leaves a zone where it lands (an explosive tag).
	if p.family and p.family.Charge and hit.Instance.CanCollide then Families.projectileEnd(self,p,hit.Position+hit.Normal*.4) end
	if p.family and p.family.Zone and hit.Instance.CanCollide then
		local z=p.family.Zone
		local h=self:addHazard(p.a,hit.Position+hit.Normal*.6,z.Radius or 6,z.Time or 3,z.Damage or 4,z.Kind or "Fire")
		h.effects=z;h.look=z.Look or p.kind
	end
	local mastery=p.a.def.ToolMastery
	local target=p.a.target
	-- Itachi's ricochet is decided first: a blade that bounces does not also stay.
	local bounceFrom=nil
	if mastery and mastery.Ricochet and p.kind=="shuriken" and not p.bounced and hit.Instance.CanCollide and math.abs(hit.Normal.Y)<.7
		and target and target.health>0 and (target.root.Position-hit.Position).Magnitude<36 then
		local from=hit.Position+hit.Normal*.8
		local clear=workspace:Raycast(from,target.root.Position-from,self:rayParams(true))
		if not clear or clear.Instance:IsDescendantOf(target.model) then bounceFrom=from end
	end
	-- A chakra blade stays planted (a contestable point), a fire blade leaves a
	-- burning point, a missed wire stays stretched: decided before the impact
	-- so the client draws the object that stays instead of a plain stuck blade.
	local stayed=(p.chakra or p.kind=="wire") and not bounceFrom and Chakra.surface(self,p,hit.Position,hit.Normal,hit.Instance)
	local marker=if stayed and stayed.wire then "stretch" elseif stayed and stayed.point then "plant" else nil
	self:pushImpact(hit.Position,style,p.kind=="fireball",{projectile=p.id,kind=p.kind,normal=hit.Normal,owner=p.a.id,direction=p.direction,chakra=marker,infusion=p.infusion,charge=p.charge})
	-- The surface keeps it (EMB-004): a hole in the trunk, a scorch on the stone.
	if hit.Instance.CanCollide and not bounceFrom then WorldReaction.projectile(self,p,hit) end
	if p.kind=="fireball" then self:fireExplosion(p,hit.Position+hit.Normal*1.5,false) end
	if p.kind=="phoenix" then self:addHazard(p.a,hit.Position+hit.Normal*1.2,3.4,1.8,p.damage*.6,"Fire") end
	if self.match.phase~="Duel" then return end
	if p.onSurface and hit.Instance.CanCollide then p.onSurface(hit.Position,hit.Normal) end
	if bounceFrom then
		local bounce=self:projectile(p.a,target.root.Position,p.speed*.9,40,p.damage,"shuriken",nil,{origin=bounceFrom})
		bounce.bounced=true
		-- An infused blade keeps its chakra through the bounce (no second scaling).
		Chakra.inherit(bounce,p)
		-- The new path is shown (ricochet, to): the geometry is the threat.
		self:pushImpact(hit.Position,"deflect",false,{owner=p.a.id,fighter=p.a.fighterId,ricochet=true,to=target.root.Position,direction=bounce.direction})
		Brawler.event(self,p.a,"Ricochet")
	end
end
-- Itachi's Shuriken Geometry: a blade thrown wide of the opponent, a second
-- thrown to strike it beside them; the collision sends both into the flank.
function Combat:shurikenGeometry(a,sideSign,infused)
	local b=a.target
	local start=Combat.launchPoint(a,"Shuriken")
	local toward=Vector3.new(b.root.Position.X-start.X,0,b.root.Position.Z-start.Z)
	if toward.Magnitude<.1 then toward=a.root.CFrame.LookVector end
	local forward=toward.Unit
	local right=forward:Cross(Vector3.yAxis).Unit*-(sideSign~=0 and sideSign or 1)
	-- The meeting point: beside the opponent and a little past them.
	local meet=b.root.Position+right*-6+forward*1.5
	meet=Vector3.new(meet.X,start.Y,meet.Z)
	local flight=(meet-start).Magnitude
	local arrive=flight/70
	a.neutralToolAt=self.now+.8
	self:beginThrow(a,{kind="Shuriken",release=.12,count=2,interval=.1,fire=function(index)
		local from=Combat.launchPoint(a,"Shuriken")
		local gap=(meet-from).Magnitude
		-- The second blade is thrown later and faster: both reach the point together.
		local speed=if index==1 then 70 else math.max(70,gap/math.max(.08,arrive-.1))
		local p=self:projectile(a,meet,speed,gap,0,"shuriken",nil,{origin=from})
		p.geometry=index==1 and {meet=meet,chakra=infused}
	end})
	self:cue(a,"SHURIKEN GEOMETRY",.7)
	Brawler.event(self,a,"Geometry")
	return true
end
function Combat:projectileExpire(p)
	-- (A Water Dragon that ends in the air still wets the ground under it.)
	if Interactions.isWater(p) then
		local floor=workspace:Raycast(p.position,Vector3.new(0,-30,0),self:rayParams(true))
		Interactions.ended(self,p,if floor then floor.Position else p.position)
	end
	-- A family object that ends without a body may stay as a charge.
	Families.projectileEnd(self,p,p.position)
	NinjaArts.tagEnd(self,p,p.position)
	if p.geometry and p.a.target and p.a.target.health>0 then
		local b=p.a.target
		self:pushImpact(p.position,"clash",false,{owner=p.a.id,fighter=p.a.fighterId,direction=p.direction,geometry=true,to=b.root.Position})
		for k=1,2 do
			local aim=b.root.Position+Vector3.new(0,(k-1.5)*.8,0)
			local redirected=self:projectile(p.a,aim,88,18,2.5,"shuriken",nil,{origin=p.position,chakra=p.geometry.chakra})
			redirected.bounced=true
		end
		Brawler.event(self,p.a,"GeometryHit")
		return
	end
	if p.kind=="fireball" then
		self:pushImpact(p.position,"fire",true,{projectile=p.id,kind=p.kind,normal=Vector3.yAxis,owner=p.a.id,direction=p.direction,charge=p.charge})
		self:fireExplosion(p,p.position,false)
		return
	end
	if p.kind=="phoenix" then
		self:pushImpact(p.position,"ember",false,{projectile=p.id,kind=p.kind,normal=Vector3.yAxis,owner=p.a.id,direction=p.direction})
		return
	end
	-- A chakra blade (or a wire) at the end of its flight drops and stays there.
	if Chakra.expire(self,p) then return end
	-- A marked kunai that reaches the end of its flight drops to the ground and
	-- still plants its seal there: a long throw is a long-range anchor.
	if p.kind=="marked" and p.onSurface then
		local floor=workspace:Raycast(p.position,Vector3.new(0,-80,0),self:rayParams(true))
		if floor then
			self:pushImpact(floor.Position,"stick",false,{projectile=p.id,kind=p.kind,normal=floor.Normal,owner=p.a.id,direction=p.direction})
			p.onSurface(floor.Position,floor.Normal)
			return
		end
	end
	self:pushImpact(p.position,"fade",false,{projectile=p.id,kind=p.kind,owner=p.a.id})
end
function Combat:updateProjectiles(dt)
	-- Meetings in flight, planted points and stretched wires (ChakraCombat).
	Chakra.step(self,dt)
	if self.match.phase~="Duel" then return end
	for i=#self.projectiles,1,-1 do
		local p=self.projectiles[i]
		if not p or self.match.phase~="Duel" then return end
		-- Removed by a meeting, or planted: never moved here. A projectile without
		-- speed (a reflection of something planted) cannot fly either.
		if p.dead or p.planted or (p.speed or 0)<=0 then
			if p.dead or not p.planted then
				local index=table.find(self.projectiles,p)
				if index then table.remove(self.projectiles,index) end
			end
			continue
		end
		if p.kind=="shuriken" and not p.ignited and p.a.def.ToolMastery and p.a.def.ToolMastery.FireBlades then self:igniteBlade(p) end
		local travel=math.min(p.speed*dt,p.remaining)
		local step=p.direction*travel
		-- Bodies (Naruto's clones): a transforming tool becomes one near its
		-- target; an enemy body on the path puffs away and stops a blade (a
		-- jutsu volume carries on through it).
		if (p.transform and Bodies.transform(self,p,step)) or Bodies.projectile(self,p,step) then
			local index=table.find(self.projectiles,p)
			if index then table.remove(self.projectiles,index) end
			if self.match.phase~="Duel" then return end
			continue
		end
		local target=p.a.target
		local done=false
		-- Volumetric techniques test the body against the swept sphere, so a
		-- fireball that visibly engulfs the fighter always connects.
		local radius=p.radius+p.growth*(self.now-p.born)
		if radius>0 and target and target.health>0 then
			local closest=closestOnSegment(p.position,p.position+step,target.root.Position)
			if (target.root.Position-closest).Magnitude<=radius+1.2 then
				self:projectileHit(p,target,closest,-p.direction)
				if self.match.phase~="Duel" then return end
				done=true
			end
		end
		if not done then
			local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude
			local exclude={self.match.effects,p.a.model}
			if radius>0 and target then table.insert(exclude,target.model) end
			ray.FilterDescendantsInstances=exclude;DuelQuery.apply(ray)
			local hit=workspace:Raycast(p.position,step,ray)
			if hit then
				if target and hit.Instance:IsDescendantOf(target.model) then
					self:projectileHit(p,target,hit.Position,hit.Normal)
				else
					self:projectileSurface(p,hit)
				end
				if self.match.phase~="Duel" then return end
				done=true
			end
		end
		p.position+=step; p.remaining-=travel
		if not done and p.remaining<=0 then
			self:projectileExpire(p)
			if self.match.phase~="Duel" then return end
		end
		if done or p.remaining<=0 or p.a.health<=0 or p.dead then
			local index=table.find(self.projectiles,p)
			if index then table.remove(self.projectiles,index) end
		end
	end
end
function Combat:updateHazards()
	for i=#self.hazards,1,-1 do
		local h=self.hazards[i]
		if not h.worldMarked then
			-- An elemental zone marks the ground under it once (EMB-004). "Fire"
			-- is also the default kind of a generic family zone: a family zone
			-- marks by its declared Element (or an explicit Fire kind) only.
			h.worldMarked=true
			local fx=h.effects
			local element=if fx then (fx.Element and string.lower(fx.Element)) or (fx.Kind=="Fire" and "fire") or nil
				elseif h.kind=="Fire" then "fire" else nil
			if element then WorldReaction.zone(self,h.position,h.radius,element) end
		end
		if self.now>=h.expires or h.a.health<=0 then table.remove(self.hazards,i)
		else
			local target=h.a.target
			local delta=target.root.Position-h.position
			local flat=Vector3.new(delta.X,0,delta.Z)
			if target.health>0 and flat.Magnitude<=h.radius and math.abs(delta.Y)<6 and self.now-(h.lastHit[target] or -10)>0.48 then
				local ray=workspace:Raycast(h.position,target.root.Position-h.position,self:rayParams(true))
				if not ray then
					h.lastHit[target]=self.now
					self.damageTag="burn"
					-- Seen burning while the ticks land (snapshot `burning`); still no stun, no hit.
					if h.damage>0 and self:chip(h.a,target,h.damage*0.34) and h.kind=="Fire" then target.burnUntil=self.now+.55 end
					-- A family zone's riders (Families.zoneTick): slow, drain, seal.
					if h.effects and target.health>0 then Families.zoneTick(self,h,target) end
					self.damageTag=nil
					-- A burn that ends the duel may clear the hazard list (Combat:clear).
					if self.match.phase~="Duel" then return end
				end
			end
		end
	end
end
-- Bodies do not collide physically (that made fighters climb each other);
-- two grounded fighters closer than a body width are eased apart instead.
-- (12/11, feel audit M2) On the floor (thrown down, lying, getting up): the
-- body is a line along its facing, not a point at its root.
function Combat.lying(a)
	return not a.airborne and (a.reaction=="Knockdown" or a.reaction=="Wakeup" or a.reaction=="Down" or a.groundPose~=nil)
end
-- Going through the other body on purpose: a dodge, a rush line.
local function passing(a) return a.state=="Dodging" or (a.rush~=nil and a.rush.line~=nil) end
-- The running blows (D6/D7, QA 14/11): they arrive at the body, they do not
-- push it (Combat:separate) and they land only from a body's reach
-- (BanglaCombat.reaches).
Combat.RUNNING={DashAttack=true,FlyingKick=true,HeadDive=true,Tackle=true}
-- A standing body `up` moved off the length of a lying one `down` (its facing
-- is its length); the lying body does not slide.
local function offLying(self,down,up)
	local B=Config.Bodies
	local look=down.root.CFrame.LookVector
	local axis=Vector3.new(look.X,0,look.Z)
	axis=if axis.Magnitude>.05 then axis.Unit else Vector3.new(0,0,-1)
	local rel=up.root.Position-down.root.Position
	rel=Vector3.new(rel.X,0,rel.Z)
	local along=math.clamp(rel:Dot(axis),-B.LyingHalf,B.LyingHalf)
	local off=rel-axis*along
	local dist=off.Magnitude
	if dist>=B.LyingGap then return end
	-- Out to the nearer side; dead on the line, to the side he faces away from.
	local out=if dist>.05 then off.Unit else Vector3.new(-axis.Z,0,axis.X)
	Motor.travel(up,self,out,B.LyingGap-dist)
end
-- (18/12, the CM's D3 / P2: the episode's last 2.7 s, « corps superposés »)
-- After the K.O. the fallen body is still a body: the winner steps out of
-- where its flight comes down, and off its length once it lies there.
function Combat:separateFallen(fallen,standing)
	local B=Config.Bodies
	if standing.grabVictim or standing.ultimateRunning then return end
	local rel=standing.root.Position-fallen.root.Position
	if math.abs(rel.Y)>B.Above then return end
	if fallen.airborne then
		local flatRel=Vector3.new(rel.X,0,rel.Z)
		local gap=flatRel.Magnitude
		if gap>=B.Gap then return end
		local look=standing.root.CFrame.LookVector
		local out=if gap>.05 then flatRel.Unit else -Vector3.new(look.X,0,look.Z)
		Motor.travel(standing,self,out,math.min(B.Gap-gap,.6))
	elseif math.abs(rel.Y)<=4 then
		offLying(self,fallen,standing)
	end
end
-- (pure, 19/12, audit F1) How much two bodies overlap in height: their boxes
-- from the feet (standHeight under the root) to the top of the head
-- (Motor.HEAD over it); 0 or less when one is clear over the other.
function Combat.overlapY(ya,standA,yb,standB)
	local top=math.min(ya,yb)+Motor.HEAD
	local bottom=math.max(ya-standA,yb-standB)
	return top-bottom
end
function Combat:separate()
	local a,b=self.actors[1],self.actors[2]
	if not a or not b or a.grabVictim or b.grabVictim then return end
	-- (25/12) nor when one goes to the other to take hold of him in the air (Brawler.takeHold)
	if Brawler.holding(a) or Brawler.holding(b) then return end
	if a.ultimateRunning or b.ultimateRunning then return end
	if a.health<=0 and b.health<=0 then return end
	if a.health<=0 then return self:separateFallen(a,b) end
	if b.health<=0 then return self:separateFallen(b,a) end
	local B=Config.Bodies
	local delta=b.root.Position-a.root.Position
	-- (19/12, audit F1: « un corps qui retombe sur l'autre reste dedans ») the
	-- bodies are apart only when their boxes are; past 4 studs over the other
	-- (coming down on him), the one above is the one moved off
	local over=Combat.overlapY(a.root.Position.Y,Motor.standHeight(a),b.root.Position.Y,Motor.standHeight(b))
	if over<=.1 then return end
	local above=if delta.Y>4 then b elseif delta.Y<-4 then a else nil
	-- (12/11, M2: Sasuke standing in Naruto on the floor) A standing body is
	-- moved off the length of a lying one; the lying body does not slide.
	local la,lb=Combat.lying(a),Combat.lying(b)
	if la~=lb then
		local down,up=if la then a else b,if la then b else a
		if passing(up) then return end
		offLying(self,down,up)
		return
	end
	if la and lb then return end
	local flat=Vector3.new(delta.X,0,delta.Z)
	local gap=flat.Magnitude
	if gap>=B.Gap then return end
	local dir=if gap>.05 then flat.Unit else a.root.CFrame.RightVector
	-- Eased apart toward Gap; and never left inside Floor (a lunge into a lunge
	-- closed 1 to 2 studs in a frame, the ease opened 0.35). A wall behind one
	-- body sends the rest of the correction to the other.
	local push=math.min(B.Gap-gap,.35)*.5
	local hard=if passing(a) or passing(b) then 0 else math.max(0,B.Floor-gap)*.5
	-- (QA 14/11, D6: a running blow went into the body, then both flew apart
	-- like magnets; D7: a body struck then pulled back) A body driving into
	-- the other (a blow's step-in, a run, a chase) stops at the contact: it
	-- takes the whole correction, the struck one is not shoved back at it.
	-- (A string's step-in still nudges the body it strikes: the routes of the
	-- AI duels need it, Lee's and Naruto's fell from 8 to 4 without.)
	local driving=function(x)
		if x.reaction then return false end
		if x.state=="Rush" or x.state=="Pursuit" then return true end
		local q=x.pending
		return (x.state=="Startup" or x.state=="Active") and q~=nil and q.kind=="Brawl" and Combat.RUNNING[q.name]==true
	end
	local da,db=driving(a),driving(b)
	local shareA,shareB=1,1
	if da and not db then shareA,shareB=2,0 elseif db and not da then shareA,shareB=0,2 end
	-- (19/12, F1) one on top of the other: the one above slides off, at least
	-- MinPush a frame even through a dodge or a rush line
	if above then
		shareA,shareB=if above==a then 2 else 0,if above==b then 2 else 0
		hard=math.max(hard,(B.MinPush or .25)*.5)
	end
	local movedA=Motor.travel(a,self,-dir,(push+hard)*shareA)
	local movedB=Motor.travel(b,self,dir,(push+hard)*shareB)
	local short=(push+hard)*2-movedA-movedB
	if hard>0 and short>.01 then
		if movedA<(push+hard)*shareA-.01 then Motor.travel(b,self,dir,short) else Motor.travel(a,self,-dir,short) end
	end
	-- Combat convergence (Studio: kinetic bursts carried one body into the
	-- other): inside a body width neither root keeps velocity into the other,
	-- the contact a physical collision would have made. A dodge passes.
	if gap<2.6 then
		for _,pair in {{a,dir},{b,-dir}} do
			local body,n=pair[1],pair[2]
			-- A walk into a standing body is a push (Motor.step, Config.Push):
			-- only bursts (a chase, a strike's lunge, a knockback) are stopped.
			local walking=(body.state=="Neutral" or body.state=="Guarding") and not body.reaction and not body.airborne
			if body.state~="Dodging" and not (body.rush and body.rush.line) and not walking then
				local v=body.root.AssemblyLinearVelocity
				local inward=v:Dot(n)
				if inward>0 then body.root.AssemblyLinearVelocity=v-n*inward end
			end
		end
	end
end
-- (27/12, the DESIGN's run) While the two are presented (a face filmed close, the round's word on the screen), both keep
-- their place: the one who held his stick ran into the lens that films him, and stood on the other before BEGIN. From BEGIN
-- on (the last Config.IntroBegin of the intro) they move. (pure)
function Combat.presented(match,now):boolean
	return match.introUntil~=nil and now<match.introUntil-(Config.IntroBegin or .75)
end
function Combat:update(dt,now)
	self.now=now
	if self.match.phase~="Duel" then return end
	-- Record every frame. Sampling at 1/30 used to validate contact against a
	-- position up to a third of a second stale while the attacker closed in,
	-- so visibly connected strikes were rejected as out of range.
	for _,a in self.actors do HitDetection.record(a.root,now) end
	local held=Combat.presented(self.match,now)
	for _,a in self.actors do
		if self.match.phase~="Duel" then break end
		local move,sprint=a.move,a.sprinting
		if held then a.move=Vector3.zero;a.sprinting=false end
		self:updateActor(a,dt)
		-- (the stick he holds takes him on from the first image of BEGIN)
		if held then a.move=move;a.sprinting=sprint end
	end
	-- (Stage 6) an ultimate carries its bodies along its own lines.
	if self.match.phase=="Duel" then Ultimates.step(self) end
	if self.match.phase=="Duel" then self:separate() end
	if self.match.phase=="Duel" then self:runScheduled() end
	if self.match.phase=="Duel" then Bodies.step(self,dt) end
	-- (06/11) a lightning jutsu charged or cast standing in the water runs into it.
	if self.match.phase=="Duel" then Interactions.step(self) end
	-- Zones act before the flights move (a blade entering a lane turns this frame).
	if self.match.phase=="Duel" then Zones.step(self,dt) end
	if self.match.phase=="Duel" then self:updateProjectiles(dt); self:updateHazards() end
	WorldReaction.step(self)
	-- (Fluidity audit 05/11) Each body's turn rate this frame (rad/s about the
	-- vertical, + = toward its left), sent with the snapshot so the client
	-- carries the facing between two packets the way it carries the position
	-- with the velocity. A facing written at once reads as a huge rate: the
	-- client does not carry those.
	if dt>0 then
		for _,a in self.actors do
			local look=a.root.CFrame.LookVector
			local flat=Vector3.new(look.X,0,look.Z)
			local last=a.facingLast
			if flat.Magnitude>.01 then
				flat=flat.Unit
				a.turnRate=if last then math.atan2(last:Cross(flat).Y,last:Dot(flat))/dt else 0
				a.facingLast=flat
			else a.turnRate=0 end
		end
	end
	for i=#self.effects,1,-1 do
		local e=self.effects[i]
		if e.expires<=now or not e.part.Parent then e.part:Destroy(); table.remove(self.effects,i) end
	end
end
function Combat:clear(preserveAnimations)
	Interactions.clear(self)
	for _,x in self.actors do x.wetUntil=nil end
	-- (Freeze 02/11) An ultimate cut by the end of a round: its scheduled finish
	-- is cleared below, so it is aborted here (the victim stayed "Held", every
	-- key refused, and pinned on its path for the rest of the match).
	for _,a in self.actors do Ultimates.abort(self,a) end
	for _,a in self.actors do
		HitDetection.clear(a.root)
		if not preserveAnimations then Animation.clear(a) end
		Bangla.close(a.pending); Motor.reset(a);
		Brawler.releaseGrab(a); a.reaction=nil; a.reactionVelocity=nil; a.buffered=nil; a.airHold=0; a.pursuitUntil=0; a.chainOpen=false
		a.state=if a.health>0 then "Neutral" else "Defeated";Defense.guard(a,false,self.now);a.readUntil=0;a.bonusUntil=0;a.dodgeUntil=0;a.invulnerableUntil=0;a.travelRemaining=0
		a.evade=nil;a.evadeCarry=nil;a.strikeCarry=nil;a.donorHitCount=0;a.donorLastHit=nil; a.combo=0;a.lastAttack=-10;a.throwing=nil;a.castId=nil;a.flashUntil=0;a.hop=nil;a.counterUntil=0;a.hitBlocked=false;
		a.anchors={};a.comboHits=0;a.comboDamage=0;a.splatAt=nil;a.splatPins=0;a.flashCancel=nil
		a.rotationUntil=0;a.flurryUntil=0;a.sealedUntil=0;a.tenketsu=0;a.tenketsuUntil=0
		a.rushArriveUntil=0;a.awakenUntil=0;a.flowStreak=0;a.nextFlow=nil;a.grabbedAt=nil;a.boundBy=nil
		Brawler.resetStrings(a);a.intentMemory=nil;a.intentOverride=nil;a.rush=nil;a.arrivalRecovery=nil;a.pursuitDuration=nil;a.rushReadyAt=0
		a.shieldCharges=a.def.SandShield and a.def.SandShield.Charges or 0
		a.bodyState=nil
		a.attackName=nil; a.attackStarted=0; a.pending=nil; a.anchor=nil; a.illusionUntil=0; a.decoyPosition=nil; a.move=Vector3.zero; a.wall=nil
		-- (27/11) off a wall it stood on (Server/Motor.stepStand): its own physics back
		pcall(function() a.hum.PlatformStand=false end)
		a.hum:Move(Vector3.zero); a.root.AssemblyLinearVelocity=Vector3.zero; a.locomotion=Vector3.zero; a.airborne=false
		-- Every other temporary state (buffs, stances, slows, poison, windows).
		Families.clearState(a)
	end
	self.match.effects:ClearAllChildren(); table.clear(self.effects); table.clear(self.projectiles); table.clear(self.hazards)
	Zones.clear(self)
	if self.scheduled then table.clear(self.scheduled) end
	Bodies.clear(self)
	self.impacts={}; self.impactSerial=0
end
return Combat
