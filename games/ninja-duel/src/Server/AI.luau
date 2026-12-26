local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)
local Techniques=require(script.Parent.Techniques)
local Brawler=require(script.Parent.Brawler)
local Chakra=require(script.Parent.ChakraCombat)
local Bodies=require(script.Parent.Bodies)
local Copy=require(script.Parent.Copy)
local Zones=require(script.Parent.Zones)
local Families=require(script.Parent.Families)
local Perception=require(script.Parent.Perception)
local Ultimates=require(script.Parent.Ultimates)
-- (06/11) What these eyes can read of a speed jutsu (the Sharingan reads it).
local Sight=require(game:GetService("ReplicatedStorage").NinjaDuel.Sight)
-- Family techniques (roster breadth pass): when one is worth using is read
-- from its family and its own spec.AI band, never from the fighter's name.
local function familyWants(self,c,a,target,spec,distance,danger)
	local rule=spec.AI or {}
	-- (04/11) a bespoke seal jutsu says which family the bot should read it as
	local family=spec.Family or spec.AIAs
	-- (Audit 04/11) a jutsu that follows a launched body (Lee's Dancing Leaf):
	-- only then (it was pressed into a refusal every time).
	if spec.FollowsLaunch and not (target.reaction=="Launched" or target.reaction=="Juggled") then return false end
	-- a jutsu with its own check (the copy, the paralysis...): asked first
	local own=Techniques[spec.Id]
	if own and own.check and spec.AIAs then
		local ok=own.check(c,a,spec,c.now)
		if not ok then return false end
	end
	local range=spec.Range or 30
	local opening=target.state=="Recovery" or target.state=="TechniqueRecovery" or target.state=="Stunned" or target.reaction=="Bound"
	local lo,hi,chance
	if family=="Projectile" then lo,hi,chance=8,math.min(range*.85,40),.45
	elseif family=="Strike" then lo,hi,chance=3.5,math.min(range,16),if opening then .9 else .3
	elseif family=="Burst" then lo,hi,chance=0,(spec.Radius or 7)-.5,if danger or target.state=="Rush" then .8 else .25
	elseif family=="Zone" then
		if spec.At=="Self" then lo,hi,chance=0,(spec.Radius or 8)+4,.35 else lo,hi,chance=6,math.min(range,34),.35 end
	elseif family=="Buff" then lo,hi,chance=0,24,.5
	elseif family=="Teleport" then
		if spec.To=="Back" then lo,hi,chance=0,6,if danger then .6 else 0 else lo,hi,chance=8,math.min(range,34),if opening then .7 else .25 end
	elseif family=="Counter" then lo,hi,chance=0,8,if danger then .7 else 0
	-- (Stage 6) a scripted sequence (Lee's Primary Lotus, the Uzumaki
	-- barrage): an opener at contact range, taken on an opening.
	elseif family=="Sequence" then lo,hi,chance=0,math.min(spec.Range or 4,8)+1,if opening then .85 else .2 -- (the bot keeps it for close range: the dash-in is the player's reach)
	elseif family=="Summon" then
		-- Out first; once out, a lunge now and then.
		if Bodies.count(c,a,spec.Body or "puppet")==0 then lo,hi,chance=0,40,.8 else lo,hi,chance=0,30,.25 end
	else return false end
	lo=rule.Min or lo;hi=rule.Max or hi;chance=rule.Chance or chance
	-- Synergies read from data, not names: a strike that is stronger inside
	-- his own zone is taken while the body stands in it; a burst that clears
	-- blades answers blades flying at him; a detonation answers his own
	-- objects lying near the body.
	if spec.InZone and Families.inOwnZone(c,a,target) then chance=math.max(chance,.85) end
	if family=="Burst" and spec.Clear then
		for _,p in c.projectiles do
			if p.a==target and (p.position-a.root.Position).Magnitude<(spec.Radius or 7)+10 then lo,hi,chance=0,math.huge,math.max(chance,.7);break end
		end
	end
	if rule.Punish and not opening then return false end
	if distance<lo or distance>hi then return false end
	if (family=="Projectile" or family=="Strike" or family=="Teleport" or family=="Sequence") and not c:lineOfSight(a,target) then return false end
	return self.rng:NextNumber()<chance
end
local AI={}; AI.__index=AI
-- (B1, 04/11: in B0 an idle player lost 107 of 125 health in 15 s, Itachi
-- casting Needle Fan seven times in 30 s) Levels over Config.AI: "easy" thinks
-- slower, reads less, keeps its jutsu for openings and gives a beat at the
-- start of each round; "normal" is the tuning so far; "hard" answers sooner.
-- (24/12, DEC-070, measured: tests/RivalLevels.sim.luau, the same kit on both sides,
-- 64 rounds) « hard » won 47 % of its rounds against « normal »: reading a little more
-- (Defense, ReadGuard, ReadDodge, Aggression) changes nothing the computer can win
-- with. What does: seeing sooner (Reaction, Tick: 75 %) and its jutsu more often
-- (61 %). Together 83 %: that is « hard » now; « top », 89 %, is for the head of the
-- ladder (Shared/Rivals). « master » keeps the old numbers for the masters' own duels
-- (Masters.DuelLevel): a player meets them early.
AI.LEVELS={
	easy={Tick=.3,Reaction=.62,Aggression=.42,Defense=.32,Technique=.16,TechniqueGap=6.5,TechniqueJitter=3.5,StrategyHold=1.4,
		ReadGuard=.12,ReadDodge=.05,ReadPoke=.1,GuardRead=.02,Feint=0,Recover=.25,Plan=.35,
		BreakOff1=.7,BreakOff2=.92,RepositionTime=1.5,RepositionJitter=.9,Disengage=.72,Opening=2.5,UltimateBelow=.4},
	normal={},
	-- (21/11, DEC-047) The novice of the first combat (Server/Coach): slow to
	-- think, his strikes seen coming, never a string past the first hit, a
	-- rare guard, his jutsu late and seldom, no ultimate.
	first={Tick=.5,Reaction=.95,Aggression=.3,Defense=.1,Technique=.06,TechniqueGap=14,TechniqueJitter=4,
		ReadGuard=.03,ReadDodge=0,ReadPoke=.04,GuardRead=0,Feint=0,Recover=.1,Plan=.2,
		BreakOff1=1,BreakOff2=1,RepositionTime=2,RepositionJitter=1,Disengage=.85,Opening=3,UltimateBelow=0,Strategy=false},
	master={Tick=.15,Reaction=.3,Aggression=.8,Defense=.66,TechniqueGap=2,ReadGuard=.36,ReadDodge=.2},
	hard={Tick=.1,Reaction=.2,Technique=.5,TechniqueGap=1.2,TechniqueJitter=1.2,Recover=.85},
	top={Tick=.08,Reaction=.16,Technique=.5,TechniqueGap=1.2,TechniqueJitter=1.2,Recover=.85,ReadGuard=.5,ReadDodge=.3},
}
-- (24/12, DEC-070) A strength between two levels, for the rivals of the ladder
-- (Shared/Rivals.strength) and the tournament (Matches.cupStrength): 0 the novice, 1
-- easy, 2 normal, 3 hard, 4 the top; in between, each number of the tuning on the way
-- from one to the other. The rounds the stronger one wins, measured: 0 to .5, 92 %; .5
-- to 1, 98 %; 1 to 1.5, 88 %; 1.5 to 2, 77 %; 2 to 2.5, 77 %; 2 to 3, 83 %; 3 to 4, 61 %.
AI.STEPS={"first","easy","normal","hard","top"}
-- (what a level leaves out: no beat before the first blow, the ultimate at any health)
AI.LEFT_OUT={Opening=0,UltimateBelow=1,StrategyHold=1}
function AI.between(x)
	x=math.clamp(tonumber(x) or 1,0,#AI.STEPS-1)
	local low=math.floor(x)
	local share=x-low
	local a,b=table.clone(Config.AI),table.clone(Config.AI)
	for k,v in AI.LEFT_OUT do a[k]=v;b[k]=v end
	for k,v in AI.LEVELS[AI.STEPS[low+1]] do a[k]=v end
	for k,v in AI.LEVELS[AI.STEPS[math.min(low+2,#AI.STEPS)]] do b[k]=v end
	for k,v in a do if type(v)=="number" and type(b[k])=="number" then a[k]=v+(b[k]-v)*share end end
	-- the novice keeps one quiet way; past him, the plans of a fight
	if x>=.75 and a.Strategy==false then a.Strategy=true end
	return a
end
function AI.new(combat,actor,seed,level)
	local tune=table.clone(Config.AI)
	for k,v in (if type(level)=="table" then level elseif type(level)=="string" then AI.LEVELS[level] or {} else {}) do tune[k]=v end
	return setmetatable({combat=combat,actor=actor,nextTick=0,observed=nil,observedAt=0,guardUntil=0,rng=Random.new(seed or 23),tune=tune,baseTune=tune},AI)
end
-- (21/11, étape 3 DEV 6, DEC-047; François: « des combats trop longs, pas
-- assez dynamiques et variés ») The plan of a fight: the AI changes plan
-- during a round, so a duel has turns to read and answer.
--   pressure  it stays on him: no probing, keener dashes, quick jutsu
--   distance  it keeps away for a few seconds: its tool and its long jutsu,
--             backs off when he closes in
--   trap      it waits at mid range for a few seconds, guard up, and
--             punishes what he throws
-- Pressure is the fight's ground (the duels must not get longer: François
-- found them too long); a short turn of distance or trap breaks it, then it
-- presses again. A plan holds its `hold` s; a beating (Shift of its health
-- within Window s) changes it at once. Each plan moves
-- the level's tuning: added to a chance (kept within 0..1), multiplied for a
-- gap or a scale (`*`). The opponent's snapshot says it (`strategy`, the
-- client shows it), so the turn is seen. The novice (level "first") keeps one
-- quiet way (Strategy = false).
AI.Strategy={
	-- (22/11, with DamageScale 0.9: turns of 4 to 6 s made the rounds 16 %
	-- longer; shorter turns, longer pressing)
	pressure={hold={10,15},Aggression=.2,Defense=-.08,Disengage=-.3,["*TechniqueGap"]=.75},
	distance={hold={3,4.5},Aggression=-.1,Disengage=.15,["*TechniqueGap"]=.65,["*ProbeTool"]=1.35},
	trap={hold={2.5,4},Aggression=-.2,Defense=.2,ReadGuard=.15,ReadDodge=.12,GuardRead=.08},
	Shift=.2,Window=4,
}
-- The first plan of a kit: a long reach opens at range, the others press.
function AI.firstStrategy(def)
	if (def.PreferredRange or 7)>=12 or def.Zoner then return "distance" end
	return "pressure"
end
-- The tuning under plan `name` (pure).
function AI.strategyTune(base,name)
	local out=table.clone(base)
	for key,delta in AI.Strategy[name] or {} do
		if key=="hold" then continue end
		if string.sub(key,1,1)=="*" then
			local k=string.sub(key,2)
			if type(out[k])=="number" then out[k]*=delta end
		elseif type(out[key])=="number" then
			out[key]=math.clamp(out[key]+delta,0,1)
		end
	end
	return out
end
function AI:setStrategy(name,now)
	local a=self.actor
	self.strategy=name;self.strategySince=now
	local hold=AI.Strategy[name].hold
	self.strategyUntil=now+(hold[1]+self.rng:NextNumber()*(hold[2]-hold[1]))*(self.baseTune.StrategyHold or 1)
	self.tune=AI.strategyTune(self.baseTune,name)
	a.strategy=name;a.strategyAt=now
	self.healthMark={at=now,health=a.health}
end
-- The plans are on for the duels the game runs (Server/Matches); a bot made
-- on its own (the suites' pairs, the tools) keeps the base behaviour.
function AI:withStrategy()
	self.strategyOn=true
	return self
end
-- Once a decision: the plan held, changed when its time is up or when it is
-- losing (a beating within the window).
function AI:strategyStep(now)
	if not self.strategyOn or self.baseTune.Strategy==false then return end
	local a=self.actor
	if not self.strategy then self:setStrategy(AI.firstStrategy(a.def),now);return end
	local mark=self.healthMark
	local beaten=mark and mark.health-a.health>=AI.Strategy.Shift*(a.def.Health or 100)
	if mark and now-mark.at>AI.Strategy.Window then self.healthMark={at=now,health=a.health} end
	if now<self.strategyUntil and not beaten then return end
	-- a short turn after pressing (and when pressing costs it), pressing after a turn
	if self.strategy=="pressure" then
		self:setStrategy(if self.rng:NextNumber()<.5 then "distance" else "trap",now)
	else
		self:setStrategy("pressure",now)
	end
end
local function slotOf(a,id)
	for slot,spec in a.def.Techniques do if spec.Id==id then return "Technique"..slot,spec end end
	return nil
end
-- A press with an explicit route intent. The stick memory (Brawler.observe)
-- keeps the latest strong push for a moment; the bot's approach must never
-- turn into a route it did not choose, so it declares the one it wants.
local function press(c,a,action,dir,sideSign,aim)
	a.intentOverride={dir or "neutral",sideSign or 0}
	local ok,reason=c:request(a,action,aim)
	a.intentOverride=nil
	return ok,reason
end
-- How keen each prodigy is to re-engage (chakra dash from mid range, chase in
-- a window): Sasuke presses after the body, Itachi waits for it.
local DASH={Flashstep=1.1,Mirage=.75,GentleFist=1,Lion=1.45}
local CHASE={Flashstep=.62,Mirage=.5,GentleFist=.58,Lion=.74}
-- Rock Lee (stress-test wave) is the keenest of all: he never lets the body go.
DASH.Leaf=1.6;CHASE.Leaf=.8
-- Naruto (roster wave): rushes in almost as eagerly, from any angle, and
-- chases every launch (his barrage needs it).
DASH.Legion=1.5;CHASE.Legion=.8
-- Temari (roster wave) re-enters at her range (the wind step) and rarely
-- chases: her conversions are at range (AI:zone).
DASH.Gale=.35;CHASE.Gale=.25
-- A wind lane (Zones) the body stands in that blows against its way to the
-- opponent: the side to step out of it, else nil.
local function laneAgainst(c,a,toward)
	for _,z in c.zones or {} do
		if z.owner~=a and z.tune.headwind and z.direction:Dot(toward)<-.4 and Zones.inside(z,a.root.Position) then
			local d=a.root.Position-z.origin
			local across=Vector3.new(d.X,0,d.Z)-z.direction*(d.X*z.direction.X+d.Z*z.direction.Z)
			return if across.Magnitude>.3 then across.Unit else z.direction:Cross(Vector3.yAxis).Unit
		end
	end
	return nil
end
-- A straight dash at the opponent would run up an enemy lane (it breaks there).
local function laneOnPath(c,a,target)
	if not c.zones or #c.zones==0 then return false end
	local from,to=a.root.Position,target.root.Position
	local way=Vector3.new(to.X-from.X,0,to.Z-from.Z)
	if way.Magnitude<1 then return false end
	for _,z in c.zones do
		if z.owner~=a and z.tune.headwind and z.direction:Dot(way.Unit)<-.35 then
			for k=1,6 do if Zones.inside(z,from:Lerp(to,k/7)) then return true end end
		end
	end
	return false
end
-- (Audit 03/11, the user's own play: Itachi parried 4 strikes, each one
-- 0.5 s frozen then the counter palm) A guard the bot raises on reflex, as
-- it sees a strike coming, blocks; only now and then is it timed into a
-- parry (own dice: the fight's decisions keep their sequence).
AI.ReflexParry=.2
local function reflexGuard(self,c,a,hold)
	if not c:request(a,"Guard") then return false end
	self.parryRng=self.parryRng or Random.new(17)
	if self.parryRng:NextNumber()>=AI.ReflexParry then a.guardPressedAt=-math.huge end
	if hold then self.guardUntil=c.now+hold end
	return true
end
local function plantedSeals(a)
	local count=0
	for _,entry in a.anchors or {} do if not entry.actor then count+=1 end end
	return count
end
-- Defence first: wall tech on the impact, and a substitution decided once per
-- combo (like a player choosing when to spend it), not rolled every tick.
function AI:defend(now)
	local c,a=self.combat,self.actor
	if a.reaction=="WallSplat" then
		local elapsed=now-(a.splatAt or now)
		if self.techPlan==nil then self.techPlan=self.rng:NextNumber()<.5 end
		if self.techPlan and elapsed>=Config.Wall.TechFrom+.03 and elapsed<=Config.Wall.TechUntil then
			if c:request(a,"Dodge") then self.techPlan=nil;return true end
		end
	else self.techPlan=nil end
	-- Incoming blades or fire: guard or sidestep once, at reaction speed.
	if a.state=="Neutral" and not a.reaction and not a.wall and now>=(self.projectileReact or 0) then
		for _,p in c.projectiles do
			if p.a~=a then
				local offset=a.root.Position-p.position
				local gap=offset.Magnitude
				if gap<16 and gap>2 and p.direction:Dot(offset.Unit)>.92 then
					self.projectileReact=now+.6
					-- Neji answers blades and fire with Rotation when it is ready.
					local rotation=slotOf(a,"Rotation")
					if rotation and gap<11 and self.rng:NextNumber()<.55 and c:request(a,rotation) then return true end
					-- Rock Lee kicks a blade out of the air (his tool is the deflecting kick).
					if a.def.Tool=="Deflect" and Techniques.DEFLECTABLE[p.kind] and gap<12 and self.rng:NextNumber()<.6 and c:request(a,"Tool",p.position) then return true end
					local roll=self.rng:NextNumber()
					if roll<.35 then
						c:request(a,"Guard");self.guardUntil=now+.35;return true
					elseif roll<.6 and a.dodgeUntil<=now then
						a.move=Vector3.new(-p.direction.Z,0,p.direction.X)*(if self.rng:NextNumber()<.5 then 1 else -1)
						if c:request(a,"Dodge") then return true end
					end
					break
				end
			end
		end
	end
	-- Grabbed: try to break the throw on reaction. (Taken down in his arms, Brawler.takeHold: nothing to break, grabbedAt below zero.)
	if a.reaction=="Grabbed" and a.grabbedAt and now-a.grabbedAt>.12 and a.grabbedAt>=0 and self.rng:NextNumber()<.45 then
		if c:request(a,"Grab") then return true end
	end
	-- Low on health: awaken (once per match).
	if not a.awakened and a.def.Awakening and a.health<=a.def.Health*Config.Awaken.Threshold and not a.reaction and self.rng:NextNumber()<.4 then
		if c:request(a,"Awaken") then return true end
	end
	-- (Audit 03/11, B03) The bot's bar filled and its HUD read ULTIMATE READY,
	-- but it never fired it. Bar full, the target inside the opener's reach
	-- and not dodging: it fires it, mostly on an opening, and the longer the
	-- bar has been full the likelier (own dice, like the kunai: the fight's
	-- decisions keep their sequence).
	-- (Same day, the user's own play: two Tsukuyomi in 2-3 minutes, 4 s each
	-- without a hand on the fight; "ponctuel", he said.) Once per round at
	-- most, and only on a real opening: his own recovery (a whiff, a jutsu
	-- ending), never a stun the bot just dealt (a string into the ultimate
	-- cannot be answered).
	local round=c.match.round or c.match.epoch or 0
	if not Ultimates.ready(a) then self.ultFullSince=nil
	-- (B1, Studio 04/11 v37: the easy AI opened round 2 with its ultimate, 48
	-- of 130 health on a beginner) easy keeps it for when it is losing.
	elseif self.tune.UltimateBelow and a.health>a.def.Health*self.tune.UltimateBelow then self.ultFullSince=nil
	elseif self.ultRound~=round and a.state=="Neutral" and not a.reaction and not a.airborne and a.target and a.target.root and a.target.health>0 and now>=(self.ultThought or 0) then
		self.ultFullSince=self.ultFullSince or now
		self.ultRng=self.ultRng or Random.new(13)
		local roll=self.ultRng:NextNumber()
		self.ultThought=now+.6+roll*.9
		local t=a.target
		local gap=(t.root.Position-a.root.Position).Magnitude
		local open=(t.state=="Recovery" or t.state=="TechniqueRecovery") and not t.reaction
		if open and gap<=Ultimates.def(a).Reach*.8 and roll<.6 then
			if c:request(a,"Ultimate") then self.ultRound=round;return true end
		end
	end
	-- Global kunai (DEC-030): the bot draws a blade now and then for the close
	-- fight (and puts it away again), so the player meets the system too.
	-- Only fighters whose own tool is a thrown blade: a bot keeps his identity
	-- (Lee's bare hands, Temari's fan, Gaara's sand); the player may draw with anyone.
	if (a.def.Tool=="Kunai" or a.def.Tool=="Shuriken") and not a.reaction and not a.airborne and a.target and a.target.root and now>=(self.armThought or 0) then
		-- its own dice: the fight's decisions keep their sequence
		self.armRng=self.armRng or Random.new(7)
		local roll=self.armRng:NextNumber()
		self.armThought=now+2.5+roll*3
		local gap=(a.target.root.Position-a.root.Position).Magnitude
		if not a.armed and gap<14 and roll<.3 then
			if c:request(a,"Arm") then return true end
		elseif a.armed and roll>.88 then
			if c:request(a,"Arm") then return true end
		end
	end
	-- (Freedom) The bot loads its chakra now and then (ChakraFlow): its next
	-- strike, leap or dash comes out infused, so the player meets it too. Own
	-- dice, like the kunai: the fight's decisions keep their sequence.
	if not a.reaction and a.target and a.target.root and now>=(self.loadThought or 0) and a.chakra>=30 then
		self.loadRng=self.loadRng or Random.new(11)
		local roll=self.loadRng:NextNumber()
		self.loadThought=now+3+roll*4
		local gap=(a.target.root.Position-a.root.Position).Magnitude
		if roll<.5 and gap>4 and gap<30 and not a.chakraLoad and c:request(a,"ChakraLoad") then
			-- At range it spends the load on a chakra dash in (the Storm games'
			-- chakra dash), a beat later so the glow reads first.
			self.loadDashAt=if gap>=10 then now+.35 else nil
		end
	end
	if self.loadDashAt and now>=self.loadDashAt then
		self.loadDashAt=nil
		if a.chakraLoad and not a.reaction and (a.state=="Neutral" or a.state=="Guarding") and a.target and a.target.root then
			local to=a.target.root.Position-a.root.Position
			local flat=Vector3.new(to.X,0,to.Z)
			if flat.Magnitude>=8 then
				a.move=flat.Unit
				if c:request(a,"Dodge") then return true end
			end
		end
	end
	local hits=a.comboHits or 0
	if hits==0 then self.subPlan=nil end
	if hits>0 and self.subPlan==nil then
		self.subPlan=if self.rng:NextNumber()<.5 then 3+math.floor(self.rng:NextNumber()*3) else false
	end
	local hurt=a.state=="Stunned" or (a.reaction~=nil and a.reaction~="Wakeup")
	if hurt and self.subPlan and hits>=self.subPlan and a.subCharges>0 and a.chakra>=Config.Substitution.Cost then
		if c:request(a,"Substitute") then self.subPlan=false;return true end
	end
	-- Ninja Embodiment (EMB-003): the blow's own window to answer it, decided
	-- once per reaction: guard back up or step out (away or to a side) on the
	-- ground, right itself in the air, roll out of a knockdown.
	if a.reaction and self.recoverFor~=a.reactionStartedAt then
		local kind=Brawler.recoverable(c,a)
		if kind then
			self.recoverFor=a.reactionStartedAt
			if self.rng:NextNumber()<(self.tune.Recover or .5) then
				local away=a.root.Position-a.target.root.Position;away=Vector3.new(away.X,0,away.Z)
				away=if away.Magnitude>.1 then away.Unit else -a.root.CFrame.LookVector
				local side=Vector3.new(-away.Z,0,away.X)*(if self.rng:NextNumber()<.5 then 1 else -1)
				if kind=="stand" and self.rng:NextNumber()<.55 then
					if c:request(a,"Guard") then self.guardUntil=now+.3;return true end
				else
					a.move=if self.rng:NextNumber()<.5 then away else (side+away*.4).Unit
					if c:request(a,"Dodge") then return true end
				end
			end
		end
	end
	return false
end
-- A zoner (def.Zoner: Temari). The distance is hers: too close, the fan pushes
-- the body out or she steps back on the wind (else the fan string makes the
-- distance); a body thrown or held up in the air is converted at range, never
-- chased; at range the scythe, a whirlwind where the body is going, the Great
-- Gust at an approach or at blades, and no walking into melee. Same costs and
-- windows as the player. True when it decided this tick.
function AI:zone(now,distance,toward,tangent,target)
	local c,a=self.combat,self.actor
	local tune=a.def.Zoner
	if a.state=="Rush" then return true end
	if a.reaction or a.airborne or a.state~="Neutral" then return false end
	local function cast(id,aim)
		local slot=slotOf(a,id)
		if slot and c:request(a,slot,aim or target.root.Position) then self.techReadyAt=now+.5+self.rng:NextNumber()*.9;return true end
		return false
	end
	local tool=now>=(a.neutralToolAt or 0) and a.chakra>=Config.ToolCost and not self:bladed(now)
	local closing=(target.locomotion or Vector3.zero):Dot(-toward)
	local threat=target.state=="Rush" or target.state=="Pursuit" or closing>6
	local hurt=target.reaction~=nil or target.state=="Stunned"
	-- Where the body will be when the wind gets there (a scythe at ~74 studs/s).
	local lead=target.root.Position+(target.locomotion or Vector3.zero)*math.min(.5,distance/74)*.8
	-- A dash or a chase at her: the gust stops it in the air (it is not
	-- armoured); already on her, the guard takes the arrival strike.
	if target.state=="Rush" or target.state=="Pursuit" then
		if distance<7 and self.rng:NextNumber()<.6 then reflexGuard(self,c,a,.4);return true end
		if distance<(a.def.Gust and a.def.Gust.Range or 18)+2 and tool and self.rng:NextNumber()<.75 then
			a.move=Vector3.zero
			if press(c,a,"Tool","neutral",0,target.root.Position) then return true end
		end
	end
	if distance<tune.Close then
		if hurt then return false end
		-- A strike already coming: the guard (her fan string or a gust answers after).
		if (target.state=="Startup" or target.state=="Active") and distance<8 and self.rng:NextNumber()<.55 then
			reflexGuard(self,c,a,.35);return true
		end
		-- Walking into the fan's length: the tip first (it out-reaches a fist),
		-- the string then throws the body back out.
		if distance>4.6 and distance<7.6 and target.state~="Startup" and target.state~="Active" and self.rng:NextNumber()<.45 then
			a.move=Vector3.zero
			if press(c,a,"Attack") then return true end
		end
		if distance<tune.Push and tool and self.rng:NextNumber()<.55 and press(c,a,"Tool","neutral",0,target.root.Position) then return true end
		if a.pursuitUntil<=now and self.rng:NextNumber()<.45 then
			a.move=-toward
			if press(c,a,"Pursuit","back",0) then return true end
		end
		return false
	end
	local floating=target.reaction=="Launched" or target.reaction=="Juggled" or (target.reaction=="Knockback" and target.airborne)
	local sight=c:lineOfSight(a,target)
	if floating and sight and distance<32 then
		if cast("Kamaitachi") then return true end
		if distance<17 and tool and press(c,a,"Tool","neutral",0,target.root.Position) then return true end
	end
	-- Blades coming at her: the gust sends them back.
	if tool and Techniques.bladeIncoming(c,a,{Radius=6,Reach=16}) and self.rng:NextNumber()<.55 then
		if press(c,a,"Tool","neutral",0,target.root.Position) then return true end
	end
	-- Coming in fast inside her band: out on the wind before the body arrives.
	if threat and distance<tune.Close+5 and a.pursuitUntil<=now and self.rng:NextNumber()<.35 then
		a.move=-toward
		if press(c,a,"Pursuit","back",0) then return true end
	end
	if now>=(self.techReadyAt or 0) and sight and target.state~="Defeated" then
		local roll=self.rng:NextNumber()
		if distance<24 and threat and roll<.3 and cast("GreatGust") then return true end
		if distance>12 and distance<34 and closing>3 and roll<.5 then
			-- (where the body will be when the column rises: the signs, then the beat)
			if cast("Cyclone",target.root.Position+(target.locomotion or Vector3.zero)*.69) then return true end
		end
		-- (against a body coming in fast, from far enough that a dash into the
		-- channel meets the scythe)
		if distance>(if threat then 15 else 10) and distance<42 and roll<.7 and cast("Kamaitachi",lead) then return true end
	end
	-- Hold the band: inside it she backs off at an angle (a straight backpedal
	-- is slower than any approach), never walks into melee.
	if distance<(tune.Keep or tune.Close+6) then
		a.move=(-toward*.75+tangent*(self.strafeSign or 1)*.66).Unit;a.sprinting=distance<tune.Close+3
	end
	return true
end
-- (Rupture) Break off an exchange: a hop away, an arc, a jump out; a blade
-- may fly on the way. The next approach is a fresh decision.
function AI:breakOff(now,tangent,toward)
	local c,a=self.combat,self.actor
	local tune=self.tune
	local roll=self.rng:NextNumber()
	self.reposKind=if roll<.4 then "arc" elseif roll<.75 then "out" else "jump"
	self.reposSide=if self.rng:NextNumber()<.5 then 1 else -1
	self.reposUntil=now+(tune.RepositionTime or .9)+self.rng:NextNumber()*(tune.RepositionJitter or .6)
	self.reposThrown=false
	Brawler.event(c,a,"BreakOff:"..self.reposKind)
	if self.reposKind=="jump" then
		a.move=(-toward+tangent*self.reposSide*.6).Unit;c:request(a,"Jump")
	elseif self.reposKind=="out" then
		a.move=(-toward+tangent*self.reposSide*.4).Unit;c:request(a,"Dodge")
	end
end
-- True when `move` is already two of the bot's last five: vary instead.
function AI:habit(move)
	local n=0
	for _,m in self.recent or {} do if m==move then n+=1 end end
	return n>=2
end
-- (QA test of b822ee5, 12/11: AI against AI, Sasuke 9 Wall Dives in 95 s,
-- Itachi 20 blades, Naruto 12 Multi Shadow Clone; Neji never placed his 64
-- Palms or his Rotation.) What the bot did lately, by move: a move it has
-- used `limit` times in the last `window` seconds waits; a technique it has
-- not placed yet this round is owed one, and taken on a looser condition.
-- (21/11, DEC-046: rounds of 30 to 40 s) owed after 12 s, not 14: a round
-- shows the kit's signature before it ends.
AI.Variety={Tool={2,10},WallRun={1,16},Flashstep={1,6},Technique={2,30},OweAfter=12,OweChance=.35}
function AI:used(key,now)
	local uses=self.uses or {}
	self.uses=uses
	table.insert(uses,{key=key,at=now})
	while #uses>0 and now-uses[1].at>30 do table.remove(uses,1) end
	self.placed=self.placed or {}
	self.placed[key]=true
end
-- (26/12) All his blades, whoever decided to throw them (a string's end, a body pinned on a wall, a scythe): four in ten
-- seconds and no more. Only some of them were counted; seen once the simulated fighters faced each other as in a match.
AI.BLADES={4,10}
function AI:bladed(now)
	local n=0
	for _,press in self.actor.pressLog or {} do if press.action=="Tool" and press.ok and now-press.t<=AI.BLADES[2] then n+=1 end end
	return n>=AI.BLADES[1]
end
function AI:tired(key,now,rule)
	if key=="Tool" and self:bladed(now) then return true end
	rule=rule or AI.Variety[key]
	if not rule then return false end
	local n=0
	for _,u in self.uses or {} do if u.key==key and now-u.at<=rule[2] then n+=1 end end
	return n>=rule[1]
end
-- (27/11, the sprint slower) A held-state jutsu formed in the open (the
-- Chidori) keeps the others' variety: not a third time in Technique[2] s, and
-- never more than half of the jutsu he has thrown (three allowed). Sasuke's
-- Chidori came out 4 times of 7 once the fights ran a little longer.
-- (27/11) how long the bot stays standing on a wall while its opponent is not
AI.WALL_LEAVE=.5
function AI:hogs(id)
	local n=(self.techCounts and self.techCounts[id]) or 0
	return n>=3 and n+1>((self.techTotal or 0)+1)*.5
end
function AI:countTech(id)
	self.techCounts=self.techCounts or {}
	self.techCounts[id]=(self.techCounts[id] or 0)+1
	self.techTotal=(self.techTotal or 0)+1
end
-- A technique of the kit not placed yet, once the round has run a while.
function AI:owed(id,now)
	return not (self.placed and self.placed[id]) and now-(self.roundStart or now)>=AI.Variety.OweAfter
end
-- He pays one of the jutsu he owes (above), if one can be paid from here. Of several, the one with the shortest reach first: he is
-- seldom that close, and the long ones can wait (26/12: the turning guard of the open hand was left for last, and some rounds
-- ended without it). `reach`: only one that reaches no further than that. True when it is thrown.
function AI:settle(now,distance,reach)
	local c,a=self.combat,self.actor
	if now<(self.oweTryAt or 0) then return false end
	local slot,spec
	for i,t in a.def.Techniques do
		local r=t.Range or 20
		if not t.Copied and not t.Hold and not t.State and t.Id~="Read" and t.Id~="Flashstep" and r<=(reach or 1e9)
			and self:owed(t.Id,now) and distance<r+1 and (a.cooldowns[t.Id] or 0)<=now and a.chakra>=(t.Cost or 0)
			and (not spec or r<(spec.Range or 20)) then slot,spec=i,t end
	end
	if not spec then return false end
	self.oweTryAt=now+1.2+self.rng:NextNumber()*1.2
	if self.rng:NextNumber()>=.5 or not c:request(a,"Technique"..slot,a.target.root.Position) then return false end
	self:used(spec.Id,now);self.lastTech=spec.Id;self:countTech(spec.Id)
	self.techReadyAt=now+(self.tune.TechniqueGap or 0)+self.rng:NextNumber()*(self.tune.TechniqueJitter or 0)
	return true
end
function AI:update(now)
	local c,a=self.combat,self.actor; local target=a.target; local tune=self.tune
	if c.match.phase~="Duel" or a.health<=0 or target.health<=0 then a.move=Vector3.zero; return end
	if now<self.nextTick then return end
	self.nextTick=now+tune.Tick
	self.roundStart=self.roundStart or now
	-- (DEC-047) the plan of the fight
	self:strategyStep(now);tune=self.tune
	local plan=self.strategy
	-- (QA 12/11: Sasuke-Gaara had no K.O. in 95 s) A round that drags on
	-- (LateFrom s, full at +LateSpan) presses: no more probing or breathing,
	-- keener dashes, jutsu sooner.
	local late=math.clamp((now-self.roundStart-(tune.LateFrom or 40))/(tune.LateSpan or 25),0,1)
	-- (easy) a beat at the start of the round: it lets him come.
	-- (QA 14/11, D5: after the 2.6 s BEGIN the easy bot stood 2.5 s more in
	-- guard, « comme si le jeu était bloqué ») It comes in at a walk, circling,
	-- from the first second; it still throws nothing in that beat.
	if tune.Opening then
		self.openedAt=self.openedAt or now
		if now-self.openedAt<tune.Opening then
			local d=target.root.Position-a.root.Position;d=Vector3.new(d.X,0,d.Z)
			local toward=if d.Magnitude>.1 then d.Unit else Vector3.zAxis
			local around=Vector3.new(-toward.Z,0,toward.X)
			self.openSide=self.openSide or (if self.rng:NextNumber()<.5 then 1 else -1)
			local move=(if d.Magnitude>9 then toward*.8 else Vector3.zero)+around*self.openSide*.6
			a.move=if move.Magnitude>1 then move.Unit else move
			a.sprinting=false
			return
		end
	end
	-- No exemption from a shroud: lost in it, the bot aims at where it last saw him.
	if Families.shrouded(c,a) then a.fogAim=self.lastSeen or target.root.Position
	else a.fogAim=nil;self.lastSeen=target.root.Position end
	if a.state~="Rush" then self.feinted=nil end
	-- (User 28/10: "the bot repeats itself", recorded match and player agent:
	-- DashAttack 40 % of its moves.) It remembers its last moves; an entry it
	-- has just used twice is set aside for another (Bot:habit).
	self.recent=self.recent or {}
	if a.attackName and a.attackName~=self.lastMove then
		table.insert(self.recent,a.attackName);if #self.recent>5 then table.remove(self.recent,1) end
	end
	self.lastMove=a.attackName
	-- (27/11, François: « qu'on puisse combattre sur les murs ») The opponent
	-- stands on a wall: the bot goes up after him (most of the time: now and
	-- then it waits for him below). At the foot of the wall under him, into
	-- it: the run up it, and it stands level with him (Server/Motor.levelWith).
	if target.wall and target.wall.mode=="stand" and not a.wall and a.state=="Neutral" and not a.reaction then
		self.wallChase=self.wallChase or {at=now,go=self.rng:NextNumber()<.8}
		if self.wallChase.go then
			local n=Vector3.new(target.wall.normal.X,0,target.wall.normal.Z)
			n=if n.Magnitude>.05 then n.Unit else Vector3.zAxis
			local foot=target.root.Position+n*1.5
			local d=Vector3.new(foot.X-a.root.Position.X,0,foot.Z-a.root.Position.Z)
			a.sprinting=true
			a.move=if d.Magnitude>3 then d.Unit else -n
			return
		end
	else self.wallChase=nil end
	if self:defend(now) then return end
	-- Genjutsu: sometimes the bot sees through the decoy, sometimes it does not.
	if a.illusionUntil>now then
		if self.illusionSeen==nil then self.illusionSeen=self.rng:NextNumber()<.35 end
	else self.illusionSeen=nil end
	local fooled=a.decoyPosition and a.illusionUntil>now and not self.illusionSeen
	local position=if fooled then a.decoyPosition else target.root.Position
	local delta=position-a.root.Position; delta=Vector3.new(delta.X,0,delta.Z)
	local distance=delta.Magnitude; local toward=if distance>0.1 then delta.Unit else Vector3.zAxis
	-- Facing is Combat:faceLocked's job (the bot is locked like the player): a
	-- lookAt snap on every 0.18 s decision made the body pivot in visible jerks.
	local tangent=Vector3.new(-toward.Z,0,toward.X);local minato=a.def.Name=="Minato"
	local desired=a.def.PreferredRange or 7
	-- Rhythm: press for a while, then probe at range (spacing, reading), and
	-- breathe after a combo lands instead of restarting at once.
	if now>=(self.modeUntil or 0) then
		local wasProbing=self.probing
		self.probing=not self.probing and self.rng:NextNumber()<.55
		self.modeUntil=now+(if self.probing then 1.6+self.rng:NextNumber()*2 else 2.2+self.rng:NextNumber()*2.6)
		self.probeRange=8+self.rng:NextNumber()*12
		-- A probe often resolves into an entry: the press opens with a dash.
		if wasProbing and not self.probing then self.entryUntil=now+1.2 end
	end
	-- Against a zoner (a far longer preferred range than ours: Temari) waiting
	-- at range is losing: no probing, weave on the way in, dash from further,
	-- step out of a wind lane that blows against the approach (below).
	local zoner=(target.def.PreferredRange or 7)>=14 and (a.def.PreferredRange or 7)<12 and not a.def.Zoner
	if zoner then self.probing=false end
	-- (DEC-047) the plan: pressing never probes; keeping away always does, far
	if plan=="pressure" then self.probing=false
	elseif plan=="distance" and not zoner then self.probing=true;self.probeRange=math.max(self.probeRange or 0,14) end
	local downed=target.reaction=="Knockdown" or target.reaction=="Wakeup" or (target.reaction=="Knockback" and target.airborne==false)
	if downed and not self.wasDowned and a.pursuitUntil<=now then self.breathUntil=now+.35+self.rng:NextNumber()*.5 end
	self.wasDowned=downed
	-- Got hit and out of it: back off into neutral (reset, tools, reads)
	-- instead of mashing straight back in.
	local hurt=a.reaction~=nil or a.state=="Stunned"
	if self.wasHurt and not hurt and self.rng:NextNumber()<tune.Disengage then
		self.probing=true;self.modeUntil=now+1.2+self.rng:NextNumber()*1.4;self.probeRange=10+self.rng:NextNumber()*8
	end
	self.wasHurt=hurt
	if late>=.5 then self.probing=false;self.breathUntil=nil end
	local calm=self.probing or now<(self.breathUntil or 0)
	-- (DEC-047) the trap: it waits at mid range, no dash in (calm), guard up
	if plan=="trap" and late<1 then calm=true end
	-- Probing happens at tool range: spacing, throws and reads before running in.
	if self.probing then desired+=self.probeRange or 14 elseif calm then desired+=4 end
	-- Genjutsu image (Itachi's Mirage): hold the line behind the image while it
	-- stands; the opponent has to come to it (blades still fly through it).
	local holding=target.illusionBy==a and (target.illusionUntil or 0)>now
	if holding then desired=distance end
	local radial=if distance>desired+2 then 1 elseif distance<desired-2 then -0.6 else 0
	-- Lateral movement is committed for a beat, then changes side: readable
	-- repositioning, not a sine-wave drift around the opponent.
	if now>=(self.strafeUntil or 0) then
		self.strafeSign=if self.rng:NextNumber()<.5 then 1 else -1
		self.strafeUntil=now+.6+self.rng:NextNumber()*(if minato then .7 else 1.1)
		self.strafeAmount=if self.rng:NextNumber()<.2 then 0 else (if minato then .95 else .6)
	end
	-- Pressing in from range: straight at them, angling only on the last
	-- steps. Two sprinting fighters offset the same way (velocity turns at a
	-- bounded rate) orbit each other forever instead of meeting.
	local lateral=self.strafeAmount or .5
	if radial>0 and not calm then lateral*=if zoner then .8 elseif distance>desired+8 then 0 else .35 end
	if holding then lateral=0 end
	a.move=(toward*radial+tangent*(self.strafeSign or 1)*lateral)
	-- Standing in a wind lane that blows against the way in: out of it sideways.
	local outOfLane=radial>0 and laneAgainst(c,a,toward)
	if outOfLane then a.move=outOfLane+toward*.25;Brawler.event(c,a,"LaneAvoid") end
	-- Space is a resource: backing off drifts toward the open middle, so the
	-- wall is a choice (wall run, splat) and not where every retreat ends.
	-- (QA 12/11: the fights slid to the edge, against the trees and bushes,
	-- the camera behind a trunk) The drift starts at CentreFrom studs from
	-- the middle (it began 98 out, among the trees) and holds while pressing
	-- in too, weaker.
	local centre=(a.root.Position-c.match.origin)*Vector3.new(1,0,1)
	local edge=math.clamp((centre.Magnitude-(tune.CentreFrom or 40))/(tune.CentreSpan or 40),0,1)
	if edge>0 and centre.Magnitude>.1 then a.move-=centre.Unit*edge*(if radial<.5 then .9 else .7) end
	-- (Embodiment) A ninja moves through the terrain: spacing at range, it
	-- drifts to the scenery (a boulder to stand behind, a trunk, the wall),
	-- so the exchanges that follow happen where the space can be used.
	if self.probing and not holding and not fooled then
		local spot=Perception.nearest(c,a.root.Position,tune.Terrain or 50)
		-- (QA 12/11) not to the trees and the wall's foot: the fight stays in the open.
		local inside=spot and spot.position and ((spot.position-c.match.origin)*Vector3.new(1,0,1)).Magnitude<=(tune.CentreFrom or 40)+25
		if spot and spot.distance>5 and (inside or not spot.position) then
			a.move+=spot.direction*(tune.TerrainPull or .9)
			if (self.terrainAt or -9)<now-3 then self.terrainAt=now;Brawler.event(c,a,"Perceive:terrain:"..spot.kind) end
		end
	end
	a.sprinting=distance>desired+6 and not calm
	if calm then a.move*=.7 end
	-- Step-in feint at probing range: two quick steps in, then out of reach,
	-- often with a blade on the way out.
	if self.feintOut then
		if now<self.feintOut then
			a.move=-toward+tangent*(self.strafeSign or 1)*.4;a.sprinting=false
			if edge>0 and centre.Magnitude>.1 then a.move-=centre.Unit*edge end
			if self.feintThrow and now>=self.feintThrow then
				self.feintThrow=nil
				if not self:tired("Tool",now) and c:request(a,"Tool",target.root.Position) then self:used("Tool",now) end
			end
		else self.feintOut=nil end
	elseif self.feintIn then
		if now<self.feintIn then a.move=toward;a.sprinting=true
		else self.feintIn=nil;self.feintOut=now+.35+self.rng:NextNumber()*.2
			self.feintThrow=if self.rng:NextNumber()<.45 then now+.12 else nil
			Brawler.event(c,a,"FeintStep")
		end
	elseif self.probing and a.state=="Neutral" and not a.airborne and distance>9 and distance<19 and self.rng:NextNumber()<tune.Feint then
		self.feintIn=now+.22+self.rng:NextNumber()*.12
	end
	if a.move.Magnitude>1 then a.move=a.move.Unit end
	-- A guard can walk now (Place1Movement: steerable); the bot's guard is a
	-- short planted answer, as it was tuned.
	if a.state=="Guarding" and now<self.guardUntil then a.move=Vector3.zero end
	if now>=self.guardUntil and a.state=="Guarding" then c:request(a,"GuardOff") end
	-- Wall run: rise along the wall, then dive at the opponent.
	local fromCenter=(a.root.Position-c.match.origin)*Vector3.new(1,0,1)
	local outward=if fromCenter.Magnitude>.1 then fromCenter.Unit else Vector3.xAxis
	if a.wall and a.wall.mode=="stand" then
		-- (27/11) Standing on the wall (Server/Motor.stepStand walks it to the
		-- opponent): the fight goes on there. Near him: the string, a heavy
		-- now and then, the guard against his swing; him far below on the
		-- ground for a while: a dive at him or a leap off.
		self.wallSince=self.wallSince or now
		a.move=Vector3.zero
		local gap=(target.root.Position-a.root.Position).Magnitude
		local swinging=target.state=="Startup" or target.state=="Active"
		-- (27/11, the OUTILLEUR's robot on the walls: the bot stood on a wall
		-- at the ground's height up to 8 s, striking the air at a body below
		-- or on an awning) the string up there only at an opponent who stands
		-- on the wall too; him elsewhere, it comes down soon: a dive at him
		-- far below, else it drops off the wall and fights where he is
		if a.state=="Neutral" and target.wall and gap<=5.5 then
			if swinging and self.rng:NextNumber()<.35 then
				c:request(a,"Guard");self.guardUntil=now+.35
			elseif self.rng:NextNumber()<.5 then
				c:request(a,if self.rng:NextNumber()<.2 then "Heavy" else "Attack")
			end
		elseif a.state=="Neutral" and not target.wall then
			self.wallLeaveAt=self.wallLeaveAt or (now+AI.WALL_LEAVE+self.rng:NextNumber()*.5)
			if now>=self.wallLeaveAt then
				local below=a.root.Position.Y-target.root.Position.Y
				if below>9 and gap<=Config.Wall.DiveRange then c:request(a,"Attack") else c:request(a,"WallDetach") end
			end
		end
		if target.wall then self.wallLeaveAt=nil end
		if now>=self.guardUntil and a.state=="Guarding" then c:request(a,"GuardOff") end
		return
	end
	if a.wall and target.wall and target.wall.mode=="stand" then
		-- (27/11) running up to an opponent who stands on the wall: up to him,
		-- to stand there too (Server/Motor.wantsStand), no dive past him
		self.wallSince=self.wallSince or now
		a.move=-a.wall.normal
		return
	end
	if a.wall then
		self.wallSince=self.wallSince or now
		local along=Vector3.new(-a.wall.normal.Z,0,a.wall.normal.X)
		a.move=(-a.wall.normal*.7+along*(self.wallSide or 1)*.7).Unit
		if now-self.wallSince>.3 and (target.root.Position-a.root.Position).Magnitude<=Config.Wall.DiveRange and self.rng:NextNumber()<.55 then
			c:request(a,"Attack")
		end
		return
	end
	self.wallSince=nil;self.wallLeaveAt=nil
	if self.wallRun and now<self.wallRun and a.state=="Neutral" and not a.reaction then
		a.move=(outward+tangent*.25).Unit;a.sprinting=true
		return
	end
	if fromCenter.Magnitude>Config.ArenaRadius-22 and distance>11 and distance<44 and a.state=="Neutral" and not a.airborne and self.rng:NextNumber()<tune.WallRun
		and not self:tired("WallRun",now) then
		self.wallRun=now+1.1;self.wallSide=if self.rng:NextNumber()<.5 then 1 else -1
		self:used("WallRun",now)
		return
	end
	-- (06/11) A speed jutsu (Shared/Sight): eyes without the Sharingan do not
	-- see the wind-up at all and read the entry far less; the Sharingan reads
	-- it, and sooner than an ordinary strike.
	local unreadable=Sight.unreadable(target,now)
	local blind=unreadable and not Sight.reads(a,now)
	local readScale=if blind then .3 else 1
	local latency=tune.Reaction*(if unreadable and not blind then .6 else 1)
	if target.state~=self.observed then
  if (target.state=="Startup" or target.state=="TechniqueChannel") and not blind then self.threatAt=now end
  self.observed=target.state;self.observedAt=now
 end
	-- Reads: an opponent stepping into melee range is answered before the
	-- strike lands. Not a reaction (no latency): a guess, taken once per entry
	-- - guard (a parry when the timing lands), sidestep or counter-poke.
	local closing=(target.locomotion or Vector3.zero):Dot(-toward)
	local entering=distance<8.5 and (self.lastDistance or 99)>=8.5 and closing>4
	self.lastDistance=distance
	local free=a.state=="Neutral" and not a.reaction and not a.airborne
	-- (Rupture) An ordinary exchange is short: after it the bot breaks off and
	-- moves (a hop away and a blade, an arc round him, a jump, a technique)
	-- instead of standing toe to toe trading the next string.
	-- Each confirmed hit of its string is a decision: carry on, or end it
	-- here and move.
	local combo=a.combo or 0
	if combo~=(self.comboSeen or 0) then
		if combo>(self.comboSeen or 0) and not a.airborne
			and self.rng:NextNumber()<(if combo>=2 then (tune.BreakOff2 or .55) else (tune.BreakOff1 or .3)) then
			self:breakOff(now,tangent,toward)
		end
		self.comboSeen=combo
	end
	if (self.reposUntil or 0)>now and not a.reaction then
		local kind=self.reposKind
		local away=-toward
		if kind=="arc" then a.move=(tangent*(self.reposSide or 1)+away*.35).Unit;a.sprinting=true
		elseif kind=="out" then a.move=(away+tangent*(self.reposSide or 1)*.5).Unit;a.sprinting=true
		else a.move=(away*.6+tangent*(self.reposSide or 1)).Unit;a.sprinting=distance<10 end
		if not self.reposThrown and distance>7 and free and self.rng:NextNumber()<.5 and not self:tired("Tool",now) then
			self.reposThrown=true
			if press(c,a,"Tool","neutral",0,target.root.Position) then self:used("Tool",now);return end
		end
		return
	end
	-- (Embodiment) A state held in the body (the Chidori in the hand): run it
	-- in and release it, sometimes from a jump (the release reads the air).
	if a.bodyState then
		a.move=toward;a.sprinting=distance>7
		-- (05/11, lot 3) a state that dives out of the air reaches further from a jump
		local reach=if a.airborne and a.bodyState.state.AirVariant then 22 else (a.bodyState.state.Reach or 9)
		if distance<reach then c:request(a,"Attack")
		elseif distance>11 and not a.airborne and self.rng:NextNumber()<.12 then c:request(a,"Jump") end
		return
	end
	-- A zoner plays her own range game (AI:zone) before any melee logic.
	if a.def.Zoner and self:zone(now,distance,toward,tangent,target) then return end
	if entering and free then
		local roll=self.rng:NextNumber()
		local guardRead,dodgeRead,pokeRead=tune.ReadGuard*readScale,tune.ReadDodge*readScale,tune.ReadPoke*readScale
		if roll<guardRead then
			reflexGuard(self,c,a,.42);return
		elseif roll<guardRead+dodgeRead and a.dodgeUntil<=now then
			a.move=tangent*(self.strafeSign or 1)
			if c:request(a,"Dodge") then return end
		elseif roll<guardRead+dodgeRead+pokeRead and distance<7.5 then
			if c:request(a,"Attack") then return end
		end
	end
	-- Toe to toe with a fighter who is not swinging yet: sometimes hold a
	-- guard in anticipation (a parry if the strike comes right then).
	if free and distance<7 and target.state=="Neutral" and not target.reaction and self.rng:NextNumber()<tune.GuardRead*readScale then
		c:request(a,"Guard");self.guardUntil=now+.28+self.rng:NextNumber()*.22;return
	end
	local reacted=now-self.observedAt>=latency and not (blind and target.state=="Startup")
	local danger=target.state=="Startup" or target.state=="TechniqueChannel"
	local reactedThreat=reacted and (target.state=="Startup" or target.state=="Active")
 -- Remember the wind-up through Active/Recovery: short attacks used to erase
 -- the observation before reaction latency elapsed, so defense never fired.
 local remembered=self.threatAt and now-self.threatAt>=latency and now-self.threatAt<.9
 if remembered and distance<9 and a.state=="Neutral" and not a.reaction then
  self.threatAt=nil
  -- (QA 12/11) Neji answers a strike he saw coming with his Rotation now and
  -- then (this read came first and always raised the guard: no Kaiten in a match).
  local spin=slotOf(a,"Rotation")
  if spin and distance<6.5 and target.state~="Recovery" and self.rng:NextNumber()<(if self:owed("Rotation",now) then .6 else .3) and c:request(a,spin) then
   self:used("Rotation",now);return
  end
  if target.state=="Recovery" then
   a.move=toward;a.sprinting=true
   if distance<6 then c:request(a,"Attack") else c:request(a,"Dodge") end
  elseif minato then
   a.move=tangent;c:request(a,"Dodge")
  else
   reflexGuard(self,c,a,.36)
  end
  return
 end
	-- Neji: a strike about to land at close range is a Rotation read.
	if reactedThreat and a.state=="Neutral" and distance<6.5 and slotOf(a,"Rotation") and self.rng:NextNumber()<.3 then
		if c:request(a,(slotOf(a,"Rotation"))) then self:used("Rotation",now);return end
	end
	if a.state=="Startup" and a.attackName=="Heavy" and now-a.attackStarted>.08 and self.rng:NextNumber()<(if minato then .18 else .3) then c:request(a,"Feint");return end
	-- A newly observed telegraph may alter movement, but cannot trigger an
	-- instant defensive action or coincidental interrupt before reaction latency.
	if danger and not reacted then return end
	if reacted and danger and distance<9 then
		if target.state=="TechniqueChannel" and distance<=6.8 and self.rng:NextNumber()<tune.Aggression then
			c:request(a,"Attack"); return
		end
		if self.rng:NextNumber()<tune.Defense then
			if self.rng:NextNumber()<0.45 then c:request(a,"Dodge")
			else reflexGuard(self,c,a,.5) end
			return
		end
	end
	if a.grabVictim then c:request(a,if self.rng:NextNumber()<.4 then "Heavy" else "Attack");return end
	-- Re-engage: Itachi sometimes turns his dash into a feint (a guard and a
	-- read) instead of arriving; on arrival the bot converts with the dash
	-- strike, the quick heavy or, close to a guard, a grab.
	if a.state=="Rush" then
		if a.fighterId=="Mirage" and not self.feinted and distance<10 then
			self.feinted=true
			if self.rng:NextNumber()<.3 and c:request(a,"Guard") then self.guardUntil=now+.3;return end
		end
		-- (Player agent: DashAttack four times in a row, every dash ended the
		-- same way.) Having just used it, the bot lets the dash arrive and opens
		-- a string from close instead.
		if self:habit("DashAttack") and distance>5 then return end
		press(c,a,"Attack");return
	end
	if (a.rushArriveUntil or 0)>now and not a.airborne then
		if self:habit("DashAttack") and distance>5.5 then a.move=toward;return end
		local roll=self.rng:NextNumber()
		if target.state=="Guarding" and distance<4.5 and roll<.45 then press(c,a,"Grab")
		elseif roll<.2 then press(c,a,"Heavy")
		else press(c,a,"Attack") end
		return
	end
	-- Sasuke under the rising body: one strike, then the Lion Combo.
	if (a.lionUntil or 0)>now and a.airborne and a.state=="Neutral" then
		press(c,a,if (a.airCombo or 0)>=1 and self.rng:NextNumber()<.7 then "Heavy" else "Attack");return
	end
	-- Wired opponent: the current down the wire first when the reserve pays
	-- for both (it holds the body longer, ChakraCombat.conduct), then the
	-- Dragon Flame along it. The current is a tool action, not a jutsu.
	local wired=a.wireVictim
	if wired and wired.reaction=="Bound" and wired.boundBy==a and (a.state=="Neutral" or a.state=="TechniqueRecovery") then
		local fire,spec=slotOf(a,"FireBloom")
		local current=Chakra.plan(c,a,"Shuriken")
		if current and current.mode=="conduct" and (wired.wireConducts or 0)==0 and a.chakra>=Chakra.cost(current,false)+(spec and spec.Cost or 0)
			and c:request(a,"Tool",nil,nil,{chakra=true}) then return end
		if fire and c:request(a,fire,target.root.Position) then return end
	end
	-- His stretched wire with the opponent standing by it: lightning thrown
	-- at the wire charges it (and the trap is live), once per wire.
	if a.state=="Neutral" and not target.airborne then
		for _,w in c.projectiles do
			if w.a==a and w.planted=="wire" and not w.dead and not w.charged then
				self.armed=self.armed or {}
				local far=w.origin+w.direction*w.range
				local ab=far-w.origin
				local k=math.clamp((target.root.Position-w.origin):Dot(ab)/math.max(ab:Dot(ab),1e-6),0,1)
				local spot=w.origin+ab*k
				local gap=(target.root.Position-spot)*Vector3.new(1,0,1)
				if not self.armed[w.id] and gap.Magnitude<8 then
					self.armed[w.id]=true
					local plan=Chakra.plan(c,a,"Shuriken")
					if plan and plan.mode=="throw" and plan.tags.lightning and a.chakra>=Chakra.cost(plan,false)+10
						and c:request(a,"Tool",spot,nil,{chakra=true}) then return end
				end
			end
		end
	end
	-- A read that landed (Read or a caught genjutsu): cash it in.
	-- A counter with a reach (a caught genjutsu image, a repelled strike) glides to the body.
	local counterRange=8+(if a.counterReach and a.counterReach.expires>now then a.counterReach.max else 0)
	if (a.counterUntil or 0)>now and distance<counterRange then a.move=toward;c:request(a,"Attack");return end
	-- Flying Thunder God arrival: strike from the new angle, or the Lightning
	-- Strike at once (stage 6: at 13 he has no Rasengan).
	if (a.flashUntil or 0)>now then
		local rasengan=slotOf(a,"LightningStrike") or slotOf(a,"BurstStrike")
		if rasengan and self.rng:NextNumber()<.35 and c:request(a,rasengan) then return end
		c:request(a,if self.rng:NextNumber()<.3 then "Heavy" else "Attack");return
	end
	-- The opponent is pinned against a wall: pursue, extend, bounce or pin it.
	if target.reaction=="WallSplat" then
		local gap=(target.root.Position-a.root.Position).Magnitude
		if gap<7 then a.move=toward;c:request(a,if self.rng:NextNumber()<.45 then "Heavy" else "Attack");return end
		if a.pursuitUntil>now and gap<Config.PursuitRange and c:request(a,"Pursuit") then return end
		if not minato and gap<32 and not self:bladed(now) and c:request(a,"Tool",target.root.Position) then return end
		a.move=toward;a.sprinting=true;return
	end
	-- A marked kunai that is about to pass the opponent is a teleport cue.
	if minato and a.state=="Neutral" then
		local seal=Techniques.sealOf(c,a,now)
		if seal and (seal-target.root.Position).Magnitude<7 and (c:markedInFlight(a) or self.rng:NextNumber()<.5) and not self:tired("Flashstep",now) then
			local slot=slotOf(a,"Flashstep")
			if slot and c:request(a,slot) then self:used("Flashstep",now);return end
		end
	end
	-- A body launched straight up above him is out of reach too: the flat
	-- distance stays short while it rises (Naruto's barrage, a pillar).
	local above=target.airborne and target.root.Position.Y-a.root.Position.Y>4
	if a.pursuitUntil>now and (distance>8 or above) and distance<Config.PursuitRange and self.rng:NextNumber()<(CHASE[a.fighterId] or .58) and not self:habit("DashAttack") then
		c:request(a,"Pursuit"); return
	end
	-- (26/12) up close his fists always came first: what only reaches this far is paid before them
	if distance<8 and a.state=="Neutral" and not a.airborne and not above and self:settle(now,distance,8) then return end
	if a.state=="Recovery" and a.chainOpen then
		-- In the air Minato may finish with a plunging Rasengan instead of the slam.
		if a.airborne and minato and (a.airCombo or 0)>=1 and self.rng:NextNumber()<.25 then
			local rasengan=slotOf(a,"BurstStrike")
			if rasengan and c:request(a,rasengan) then return end
		end
		-- The directional grammar: the stick picks the route, so the bot sets it
		-- explicitly (an approach held by accident must not pick a launcher).
		local roll=self.rng:NextNumber()
		if a.airborne then
			-- A fighter with its own air finisher (Rock Lee's lotuses) cashes it in
			-- after one confirmed hit inside the Shadow of the Dancing Leaf window.
			if (a.lionUntil or 0)>now and (a.airCombo or 0)>=1 and (Brawler.graph(a) or {}).airFinisher and roll<.75 then a.move=Vector3.zero;press(c,a,"Heavy");return end
			if (a.airCombo or 0)>=2 and roll<.4 then a.move=Vector3.zero;press(c,a,"Heavy");return end
			if (a.airCombo or 0)>=1 then
				if roll<.22 then a.move=-toward;press(c,a,"Attack","back");return
				elseif roll<.42 then a.move=toward;press(c,a,"Attack","forward");return
				elseif roll<.54 then
					local sign=if self.rng:NextNumber()<.5 then 1 else -1
					a.move=tangent*sign;press(c,a,"Attack","side",sign);return
				end
			end
			a.move=Vector3.zero;press(c,a,"Attack");return
		end
		-- Neji: end a string with Vacuum Palm, or (QA 12/11) close the points
		-- with the 64 Palms while the body is still within reach.
		if a.fighterId=="GentleFist" and a.combo>=2 and roll<.18 then
			local palm=slotOf(a,"VacuumPalm")
			if palm and c:request(a,palm,target.root.Position) then self:used("VacuumPalm",now);return end
		end
		-- (25/12: his taps are further apart, fewer of his strings reach three) owed, one tap is enough
		local due=a.fighterId=="GentleFist" and self:owed("SixtyFourPalms",now)
		if a.fighterId=="GentleFist" and a.combo>=(if due then 1 else 2) and roll>=.18 and roll<(if due then .6 else .34) and distance<5 then
			local palms=slotOf(a,"SixtyFourPalms")
			if palms and c:request(a,palms,target.root.Position) then self:used("SixtyFourPalms",now);return end
		end
		local nearWall=fromCenter.Magnitude>Config.ArenaRadius-22
		if a.combo>=2 then
			-- (Rupture) the launcher is a choice now and then, not the default end.
			if roll<.12 then a.move=toward;press(c,a,"Attack","forward");return end -- launcher
			if roll<.46 then a.move=-toward;press(c,a,"Attack","back");return end -- low route
			if roll<.56 then a.move=Vector3.zero;press(c,a,"Heavy");return end
		elseif a.combo==1 and roll<.2 then a.move=Vector3.zero;press(c,a,"Heavy");return end
		-- (Stage 6) the flank, like every route, comes after □□.
		if a.combo>=2 and roll<.7 and roll>=.56 then
			local sign=if self.rng:NextNumber()<.5 then 1 else -1
			a.move=tangent*sign;press(c,a,"Attack","side",sign);return
		end
		if roll>=.92 and not self:bladed(now) then
			-- Tool inside the string; away + tool hops out behind it.
			local away=not nearWall and self.rng:NextNumber()>=.5
			a.move=if away then -toward else Vector3.zero
			press(c,a,"Tool",if away then "back" else "neutral",0,target.root.Position);return
		end
		a.move=Vector3.zero;press(c,a,"Attack");return
	end
	if a.state~="Neutral" or a.reaction then return end
	-- (06/11) Naruto with his crowd out: now and then he takes the body of
	-- the clone most behind the opponent (the same key again) and strikes from
	-- there, so the real one is never where he was.
	-- (QA 12/11: 12 presses of that key in 95 s) A switch is a press of the
	-- Multi Shadow Clone: it counts with the casts (twice in 22 s at most).
	if a.crowd and now>=(self.switchAt or 0) and #Bodies.crowd(c,a,"clone")>0 then
		self.switchAt=now+2.6+self.rng:NextNumber()*2.4
		if self.rng:NextNumber()<.5 and not self:tired("MassShadowClone",now,AI.Variety.Technique) then
			for slot,spec in a.def.Techniques do
				if spec.Id=="MassShadowClone" then
					a.move=Vector3.zero
					if c:request(a,"Technique"..slot,target.root.Position) then self:used("MassShadowClone",now);self:countTech("MassShadowClone");return end
				end
			end
		end
	end
	-- Bodies (Naruto's clones): a clone winding up a jab close by is struck
	-- first (the stick aims the opener at it), one merely close now and then.
	local body=not a.airborne and Bodies.threat(c,a,6.5)
	if body and self.rng:NextNumber()<(if body.state=="Startup" then .8 else .3) then
		local to=Vector3.new(body.position.X-a.root.Position.X,0,body.position.Z-a.root.Position.Z)
		-- (The push at the clone is aim, not the stick's opener: neutral intent.)
		if to.Magnitude>.5 then a.move=to.Unit;if press(c,a,"Attack","neutral",0) then return end end
	end
	if a.chakra<18 then a.move=-toward+tangent*0.2; return end
	-- (QA 12/11: Neji never placed his 64 Palms or his Rotation in a match)
	-- A jutsu of the kit not placed yet this round is tried in its range,
	-- outside the jutsu pace, every couple of seconds until it is placed.
	-- (Not the ones that only answer something: a read, a teleport to a seal,
	-- a held or formed jutsu, which keep their own rules.)
	if self:settle(now,distance) then return end
	-- (Rock Lee has no blade to probe with: his tool is the deflecting kick.)
	if distance>7 and distance<46 and a.def.Tool~="Deflect" and self.rng:NextNumber()<(if a.def.Name=="Itachi" then 0.11 else 0.09)*(if self.probing then tune.ProbeTool else 1) and target.state~="Guarding"
		and not self:tired("Tool",now) then
		-- A tool master sometimes throws the geometry instead (side + tool).
		if a.def.ToolMastery and a.def.ToolMastery.Geometry and self.rng:NextNumber()<.4 then
			a.move=tangent*(if self.rng:NextNumber()<.5 then 1 else -1)
		end
		-- Chakra tool (isolated, no extra roll): every third probing throw with a
		-- comfortable reserve is infused; a body-chakra fighter (Neji) keeps the blade.
		self.probeThrows=(self.probeThrows or 0)+1
		local infuse=self.probeThrows%3==0 and not a.def.GentleFist and a.chakra>=(a.def.Chakra or Config.Chakra)*.6
		if c:request(a,"Tool",target.root.Position,nil,if infuse then {chakra=true} else nil) then self:used("Tool",now);return end
	end
	-- Choose by capabilities/technique identifiers, never by a second bot combat engine.
	-- Jutsu are paced: after one, a few seconds of movement, tools and reads
	-- before the next. A close punish (stunned, bound, or recovering within
	-- reach) is not; a recovery seen from range is still neutral.
	local punish=target.state=="Stunned" or target.reaction=="Bound"
		or ((target.state=="Recovery" or target.state=="TechniqueRecovery") and distance<7)
	if self.rng:NextNumber()<tune.Technique*(1+late) and (now>=(self.techReadyAt or 0)-late*(tune.TechniqueGap or 0)*.5 or punish) then
		-- A kit made only of family techniques is scanned from a rotating slot
		-- (the whole kit gets used, not slot 1 first); a kit with bespoke
		-- techniques keeps its authored priority order.
		-- (Rupture) A technique that is a held state (the Chidori) is formed
		-- first when it can be: in the open, at range, the threat is what the
		-- body does with it next.
		for slot,spec in a.def.Techniques do
			if spec.State and not a.bodyState and distance>7 and distance<(spec.Range or 20) and self.rng:NextNumber()<(tune.StateForm or .35)
				and not self:hogs(spec.Id) and not self:tired(spec.Id,now,AI.Variety.Technique) and c:request(a,"Technique"..slot,target.root.Position) then
				self:used(spec.Id,now);self.lastTech=spec.Id;self:countTech(spec.Id)
				self.techReadyAt=now+(tune.TechniqueGap or 0)+self.rng:NextNumber()*(tune.TechniqueJitter or 0);return
			end
		end
		local count=#a.def.Techniques
		local rotate=true
		for _,spec in a.def.Techniques do if not spec.Family then rotate=false end end
		self.techStart=if rotate then ((self.techStart or 0)%math.max(count,1))+1 else 1
		for k=0,count-1 do
			local slot=((self.techStart+k-1)%count)+1
			-- (06/11) Kakashi's copy slot: the jutsu his Sharingan copied.
			local spec=Copy.slotSpec(c,a,slot) or a.def.Techniques[slot]
			local use=false; local aim=target.root.Position
			if spec.Id=="MarkedBlade" then use=plantedSeals(a)<2 and not c:markedInFlight(a) and distance>8; aim=position+target.hum.MoveDirection*3
			elseif spec.Id=="Flashstep" then local seal=Techniques.sealOf(c,a,now);use=seal~=nil and (distance>14 or (seal-target.root.Position).Magnitude<7)
			elseif spec.Id=="BurstStrike" then use=distance<7 and (target.state=="Recovery" or target.state=="Stunned" or target.state=="TechniqueRecovery")
			elseif spec.Id=="Read" then use=distance<8 and danger and reacted
			-- (QA 12/11: Itachi, 20 blades in 95 s) the fan is one choice among his jutsu, not the default.
			elseif spec.Id=="NeedleFan" then use=distance>8 and distance<36 and self.rng:NextNumber()<.45
			elseif spec.Id=="MirageCast" then use=distance>10 and distance<21 and (target.state=="Recovery" or target.state=="Guarding" or self.rng:NextNumber()<0.18) end
			if spec.Id=="FireBloom" then use=distance>6 and distance<46 and c:lineOfSight(a,target) and (target.state=="Recovery" or target.state=="TechniqueChannel" or self.rng:NextNumber()<0.32) end
			if spec.Id=="WireTrap" then use=distance>7 and distance<28 and c:lineOfSight(a,target) and self.rng:NextNumber()<.4 end
			if spec.Id=="Chidori" then use=distance>4 and distance<16 and (target.state=="Recovery" or target.state=="TechniqueRecovery" or target.state=="Stunned" or target.reaction=="Bound" or self.rng:NextNumber()<.06) end
			if spec.Id=="FireBloom" and a.wireVictim and a.wireVictim.reaction=="Bound" then use=true end
			if spec.Id=="SandCoffin" then use=distance>7 and distance<28 and c:lineOfSight(a,target) and self.rng:NextNumber()<.45 end
			if spec.Id=="SandShuriken" then use=distance>9 and distance<34 and self.rng:NextNumber()<.5 end
			if spec.Id=="DesertWave" then use=distance<8 and (target.state=="Startup" or target.state=="Rush" or target.state=="Active" or self.rng:NextNumber()<.25) end
			if spec.Id=="VacuumPalm" then use=distance>7 and distance<24 and c:lineOfSight(a,target) and self.rng:NextNumber()<.45 end
			if spec.Id=="SixtyFourPalms" then use=distance<4.6 and (target.state=="Recovery" or target.state=="Stunned" or target.state=="TechniqueRecovery" or target.state=="TechniqueChannel") end
			if spec.Id=="Rotation" then use=false end
			if spec.Id=="PhoenixFlower" then use=distance>9 and distance<34 and c:lineOfSight(a,target) and self.rng:NextNumber()<.5 end
			if spec.Id=="WindCut" then use=distance>8 and distance<28 end
			if spec.Id=="Quickstep" then use=distance>9 and distance<20 and self.rng:NextNumber()<0.25 end
			-- Rock Lee (stress-test wave): the spinning kick crosses a gap or
			-- punishes a recovery, in line of sight; nothing he has is thrown.
			if spec.Id=="LeafGreatWhirlwind" then use=distance>5 and distance<16 and c:lineOfSight(a,target)
				and (target.state=="Recovery" or target.state=="TechniqueChannel" or target.state=="TechniqueRecovery" or self.rng:NextNumber()<.4) end
			-- Naruto (roster wave): clones out in neutral (two at most), a pair
			-- charging from mid range, the Rasengan on an opening or with a clone
			-- out to shape it.
			-- (With none out, now and then he holds the single clone for the pair.)
			if spec.Id=="ShadowClone" then local out=Bodies.count(c,a,"clone");use=distance>4 and distance<26 and out<2 and a.chakra>=36 and (out>0 or self.rng:NextNumber()<.6)
				-- (06/11) With the crowd ready, half the time he keeps his chakra for it.
				if use and (a.cooldowns.MassShadowClone or 0)<=now and a.chakra>=60 and distance>5 and distance<24 and self.rng:NextNumber()<.5 then use=false end
			end
			-- (06/11) The crowd from mid range (two single clones join it); with
			-- the crowd out the key is his body switch (above), not this.
			if spec.Id=="MassShadowClone" then use=distance>5 and distance<24 and #Bodies.crowd(c,a,"clone")==0 and a.chakra>=60 and self.rng:NextNumber()<.7 end
			if spec.Id=="CloneRasengan" then use=distance<9 and (target.state=="Recovery" or target.state=="Stunned" or target.state=="TechniqueRecovery"
				or (Bodies.count(c,a,"clone")>0 and self.rng:NextNumber()<.35)) end
			if spec.Family and not use then use=familyWants(self,c,a,target,spec,distance,danger) end
			-- A copied jutsu with no rule of its own: used while it is his, in its range.
			if spec.Copied and not use and not spec.Family then use=distance<(spec.Range or 20) and self.rng:NextNumber()<.4 end
			-- (QA 12/11) Variety: the same jutsu twice in a row mostly waits for
			-- another (4 times in 5), a third one within Technique[2] s waits;
			-- a jutsu of the kit not placed yet this round is taken in its range.
			if use and (self.lastTech==spec.Id and self.rng:NextNumber()<.8 or self:tired(spec.Id,now,AI.Variety.Technique)) and not punish then use=false end
			if not use and not spec.Copied and spec.Id~="Read" and spec.Id~="Flashstep" and self:owed(spec.Id,now) then
				use=distance<(spec.Range or 20)+1 and self.rng:NextNumber()<AI.Variety.OweChance
			end
			if use and c:request(a,"Technique"..slot,aim) then
				self:used(spec.Id,now);self.lastTech=spec.Id;self:countTech(spec.Id)
				-- A held technique (spec.Hold): the bot holds it for a while of its
				-- choosing, longer when the opponent is far (more time to see it).
				if spec.Hold then
					a.techHold={slot=slot,down=true}
					local want=if distance>18 then self.rng:NextNumber() else self.rng:NextNumber()*.35
					local hold=a.techHold
					c:schedule(now+spec.Channel+want*(spec.Hold.Time or 1),function() hold.down=false end)
				end
				self.techReadyAt=now+(tune.TechniqueGap or 0)+self.rng:NextNumber()*(tune.TechniqueJitter or 0);return
			end
		end
		-- (DEC-032) No quick slot taken: now and then a jutsu of the hand seals,
		-- from the second page like a player's (04/11: one press, Seal1-5).
		local seals=a.def.SealJutsu
		if seals and #seals>0 and not self.noSeals and not punish and self.rng:NextNumber()<(tune.Seals or .2) then
			self.sealStart=((self.sealStart or 0)%#seals)+1
			local spec=seals[self.sealStart]
			if (a.cooldowns[spec.Id] or 0)<=now and a.chakra>=spec.Cost and familyWants(self,c,a,target,spec,distance,danger) then
				local ok=c:request(a,"Seal"..self.sealStart,target.root.Position)
				if ok and (a.cooldowns[spec.Id] or 0)>now then
					self.techReadyAt=now+(tune.TechniqueGap or 0)+self.rng:NextNumber()*(tune.TechniqueJitter or 0);return
				end
			end
		end
	end
	local whiff=target.state=="Recovery" and (target.attackName=="Heavy" or not target.hitConfirmed)
	if whiff and distance<10 then a.move=toward;a.sprinting=true;c:request(a,"Attack");return end
	-- Probing or breathing: no fresh melee initiation, only punishes and reads.
	if calm then return end
	local reach=(a.def.AttackProfile and a.def.AttackProfile.Light1 and a.def.AttackProfile.Light1.range or 6)+1.5
	-- A body on the floor with wake-up cover cannot be hit: no swings at it.
	local covered=target.groundPose~=nil and (target.invulnerableUntil or 0)>now
	if covered then return end
	-- Ninja Embodiment: the space. A body on a wall is finished there (light
	-- blows pin, a heavy bounces him back out); a body with its own back to a
	-- surface gets out of the corner; and with a surface near the opponent
	-- the bot circles to put him between itself and it, so the strike that
	-- follows (the resolver's wall situation) drives him into it.
	local seen=if fooled then nil else Perception.read(c,a)
	if seen and free and not self.plan then
		if target.reaction=="WallSplat" and distance<6.5 then
			c:request(a,if self.rng:NextNumber()<.35 then "Heavy" else "Attack");return
		end
		local corner=seen.behindSelf
		if corner and corner.distance<(tune.Corner or 4.5) and distance<9 then
			a.move=(tangent*(self.strafeSign or 1)+toward*.15).Unit
			if (self.cornerAt or -9)<now-1 then self.cornerAt=now;Brawler.event(c,a,"Perceive:corner") end
			if self.rng:NextNumber()<.2 then c:request(a,"Dodge") end
			return
		end
		local near=seen.nearest
		local driven=seen.behindTarget and seen.behindTarget.distance<=12
		if near and not driven and near.distance<(tune.Herd or 16) and distance>2.5 and distance<14 then
			if not self.herdUntil and now>(self.herdNext or 0) then
				self.herdUntil=now+(tune.HerdTime or 1.6);self.herdNext=now+(tune.HerdTime or 1.6)+(tune.HerdGap or 2.5)
				Brawler.event(c,a,"Perceive:herd:"..near.kind)
			end
			if self.herdUntil and now<self.herdUntil then
				-- Where to stand: on the far side of him from the surface.
				local want=-near.direction
				local have=-seen.line
				if have:Dot(want)<.85 then
					local cross=have.X*want.Z-have.Z*want.X
					local s=if cross<0 then 1 else -1
					a.move=(tangent*s+toward*(if distance>5 then .35 else -.15)).Unit
					a.sprinting=distance>8
					return
				end
				self.herdUntil=nil
			end
		end
		if self.herdUntil and now>=self.herdUntil then self.herdUntil=nil end
	end
	-- Ninja Embodiment (EMB-002): an entry is a plan, not a walk into the
	-- string. Out of a run (the running strike), over the top (the drop
	-- strike on the way down), round a committed body to its side, or
	-- straight in. The strike then reads the situation the plan made.
	if not self.plan and free and distance>6.5 and distance<13 and self.rng:NextNumber()<(tune.Plan or 0) then
		local roll=self.rng:NextNumber()
		local committed=target.state=="Recovery" or target.state=="TechniqueChannel" or target.state=="TechniqueRecovery" or target.state=="Startup"
		self.plan=if committed and roll<.45 then "flank" elseif roll<.45 then "run" elseif roll<.75 then "jump" else "straight"
		self.planUntil=now+1.4;self.planSide=self.strafeSign or 1
		Brawler.event(c,a,"Plan:"..self.plan)
		if self.plan=="jump" then a.move=toward;c:request(a,"Jump") end
	end
	if self.plan and (now>(self.planUntil or 0) or a.reaction) then self.plan=nil end
	if self.plan=="run" then
		a.move=toward;a.sprinting=false
		if distance<9 and distance>3.5 and c:request(a,"Attack") then self.plan=nil end
		return
	elseif self.plan=="jump" then
		a.move=toward
		local vy=a.root.AssemblyLinearVelocity.Y
		local above=a.root.Position.Y-target.root.Position.Y
		if a.airborne and vy<-6 and distance<6.5 and above>1.5 and above<=6 then
			if c:request(a,"Attack") then self.plan=nil end
		elseif not a.airborne and now>(self.planUntil or 0)-1.1 then self.plan=nil end
		return
	elseif self.plan=="flank" then
		a.move=(tangent*(self.planSide or 1)+toward*.45).Unit
		if distance<5.5 and c:request(a,"Attack") then self.plan=nil end
		return
	elseif self.plan=="straight" then self.plan=nil end
	if distance<math.max(8,reach) and self.rng:NextNumber()<math.min(.95,tune.Aggression+late*.2) then
		c:request(a,if a.grabVictim then "Attack" elseif distance<5 and self.rng:NextNumber()<.12 then "Grab" elseif self.rng:NextNumber()<.16 then "Heavy" else "Attack")
	end
	-- Out-ranged (sand lashes): close the gap instead of waiting at its edge.
	local theirs=(target.def.AttackProfile and target.def.AttackProfile.Light1 and target.def.AttackProfile.Light1.range or 6)
	if theirs>reach and distance>reach-1 and distance<theirs+3 and target.state~="Startup" then
		a.move=toward;a.sprinting=true
		if distance>Config.Rush.MinRange+.5 and self.rng:NextNumber()<.3 and not laneOnPath(c,a,target) and c:request(a,"Pursuit") then return end
		if self.rng:NextNumber()<.2 then c:request(a,"Dodge");return end
	end
	if distance>6 and distance<17 and self.rng:NextNumber()<0.1 then c:request(a,"Jump") end
	-- Chakra dash in from mid range when the opponent is not attacking (nor
	-- holding a guard the arrival would run into); Neji closes in from closer.
	local dashFrom=if a.fighterId=="GentleFist" then 7.5 else 11
	-- Keener at the start of a press and from far away (walking twenty studs
	-- into a zoner is the slow answer).
	local keen=.1*(DASH[a.fighterId] or 1)
	if (self.entryUntil or 0)>now then keen*=4 elseif distance>desired+10 then keen*=2 end
	if zoner then keen*=1.3 end
	keen*=1+late*1.5
	if not calm and distance>dashFrom and distance<44 and target.state~="Startup" and target.state~="TechniqueChannel" and target.state~="Guarding"
		and self.rng:NextNumber()<keen and not laneOnPath(c,a,target) then
		if c:request(a,"Pursuit") then self.entryUntil=nil;return end
	end
	-- Sidestep cover when the direct route is obstructed.
	local block=workspace:Raycast(a.root.Position,toward*6,c:rayParams(true))
	if block then a.move=tangent; c:request(a,"Jump") end
end
return AI
