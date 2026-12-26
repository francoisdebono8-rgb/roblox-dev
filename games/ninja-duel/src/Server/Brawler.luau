local Shared=game:GetService("ReplicatedStorage").NinjaDuel
-- (21/11, DEC-045) the ninja's tree in the fight (def.Ninja).
local NinjaArts=require(script.Parent.NinjaArts)
local Attacks=require(Shared.Attacks)
local Motor=require(script.Parent.Motor)
local DuelQuery=require(script.Parent.DuelQuery)
local Bangla=require(script.Parent.BanglaCombat)
local MoveGraphs=require(Shared.MoveGraphs)
local ActionContext=require(Shared.ActionContext)
local WorldReaction=require(script.Parent.WorldReaction)
local Perception=require(script.Parent.Perception)
local BodyState=require(script.Parent.BodyState)
local Config=require(Shared.Config)
local Rules=require(Shared.Rules)
local ReactionSides=require(Shared.ReactionSides)
-- Bodies that are not actors (Naruto's shadow clones): strikes they carry
-- out, strikes they take first, strikes aimed at them.
local Bodies=require(script.Parent.Bodies)
-- Adapter: reaction/air/grab mechanics missing from the donor; all strike hit
-- volumes/damage/feedback run through Bangla. String progression is Ninja
-- Duel's own (confirmed hits, below), no longer the donor's press counter.
local Brawler={}
-- A fighter module's own route payoffs (MoveGraphs onRoute kinds), e.g.
-- Naruto's "uzumaki" (Server/Legion).
Brawler.payoffs={}
local airReactions={Launched=true,Juggled=true,Knockback=true,Knockdown=true,WallSplat=true,Spiked=true}
local TUNE=Config.Combo
local UP=Vector3.yAxis
local function flatUnit(v)
 local f=Vector3.new(v.X,0,v.Z)
 return if f.Magnitude>.01 then f.Unit else nil
end
-- The move graph this actor fights with: its skill build's copy when it has
-- one (Combat:add), otherwise the canonical MoveGraphs entry.
function Brawler.graph(a)
 return a.graph or MoveGraphs[a.fighterId]
end
-- Ninja Embodiment (EMB-002): the body's situation for the strike input
-- (Shared/ActionContext reads it; this only gathers the server facts).
function Brawler.situation(c,a)
 local b=a.target
 if not b or not b.root or b.health<=0 then return nil end
 local vel=a.root.AssemblyLinearVelocity
 local loco=a.locomotion or Vector3.zero
 if Vector3.new(loco.X,0,loco.Z).Magnitude>Vector3.new(vel.X,0,vel.Z).Magnitude then vel=Vector3.new(loco.X,vel.Y,loco.Z) end
 -- Under an illusion the body reads the image it believes in (Itachi's
 -- Mirage): where it stands, facing this body.
 local fooled=a.decoyPosition and (a.illusionUntil or 0)>c.now
 local seen=if fooled then a.decoyPosition else b.root.Position
 local look=if fooled then (a.root.Position-seen) else b.root.CFrame.LookVector
 local x=ActionContext.read({pos=a.root.Position,look=a.root.CFrame.LookVector,vel=vel,airborne=a.airborne,
  target={pos=seen,look=look,airborne=b.airborne and not fooled,
   down=b.reaction=="Knockdown" or b.reaction=="Wakeup" or b.groundPose~=nil,guarding=b.state=="Guarding"}})
 -- How far this fighter's plain strike already reaches (its step-in plus its
 -- contact): the reach situation starts beyond it.
 local light=Attacks.Light1
 local profile=a.def.AttackProfile and a.def.AttackProfile.Light1
 -- (+1: the strike's volume lands about a stud past the contact distance.)
 x.plainReach=light.travel*(a.def.CombatTravel or 1)*(profile and profile.travel or 1)+(profile and profile.contact or light.contact or 3.6)+1
 -- The stick: what the player (or the bot) is doing with the body as it
 -- presses (moving round him, backing off), so an opener follows the body.
 x.stick=(Brawler.intent(a,c.now))
 -- The space: a surface at the target's back on this body's line (a drive
 -- puts him into it). Not under an illusion (the image has no wall behind).
 if not fooled then
  local seen=Perception.read(c,a)
  x.wallBehind=seen and seen.behindTarget and seen.behindTarget.distance or nil
 end
 return x
end
-- The strike this situation calls for (nil: the plain strike). `only`
-- limits the situations read (inside a string only the wall counts).
function Brawler.contextual(c,a,only)
 local x=Brawler.situation(c,a)
 if not x then return nil end
 return ActionContext.resolve(x,Brawler.graph(a),Attacks,only)
end
local WALL_ONLY={wall=true}
-- The strike a riposte (or a counter stance's answer) comes out as: the
-- fighter's own gesture (MoveGraphs riposte: Madara's pommel, Hashirama's
-- shoulder, Hiruzen's point), and while awake the one Awakening.Riposte
-- names for the stick held now (forward/back/side, `any` otherwise).
function Brawler.riposteMove(c,a,base)
 local graph=Brawler.graph(a) or {}
 local move=base or graph.riposte or "Riposte"
 local aw=a.def.Awakening
 if aw and aw.Riposte and (a.awakenUntil or 0)>c.now then
  local dir=Brawler.intent(a)
  local pick=(dir and aw.Riposte[dir]) or aw.Riposte.any
  if pick and Attacks[pick] then move=pick;Brawler.event(c,a,"AwakenedRiposte") end
 end
 return if Attacks[move] then move else "Riposte"
end
function Brawler.free(a,now)
 -- (Audit 29/10) A knockdown or a wall splat always becomes a wake-up
 -- (Brawler.step): a strike started at its last frame was never checked for
 -- a hit and always whiffed. The late press (Combat) fires it after.
 if a.reaction=="Knockdown" or a.reaction=="WallSplat" then return false end
 return a.reaction==nil or now>=(a.reactionUntil or 0)
end
function Brawler.event(c,a,event)
 a.events=a.events or {};a.events[event]=(a.events[event] or 0)+1
 if c.match.onCombatEvent then c.match.onCombatEvent(a,event) end
end
-- Combo model (CORE_COMBAT_CONVERGENCE_2 §1). A string is counted in
-- CONFIRMED hits: a press, a startup, a buffered input or a whiff never
-- advances it.
--   a.combo / a.airCombo   confirmed hits of the current ground / air string
--   a.stringUntil / a.airStringUntil   until then a press from neutral still
--                          continues it (chain window plus Config.Combo.Grace)
--   a.stringAt             when its last hit was confirmed (a hit taken since
--                          breaks it)
--   pending.step           the count a chain move confirms if it connects
-- Light step = confirmed hits + 1 (third light ends the string); routes ask for
-- confirmed hits; a whiff, a blocked strike or a hit taken restarts at Light1.
function Brawler.chainWindow(c,a)
 return a.state=="Recovery" and a.chainOpen==true and c.now>=(a.chainAt or 0)
end
function Brawler.stringAlive(c,a,air)
 local count=if air then a.airCombo else a.combo
 if (count or 0)<1 then return false end
 if air and not a.airborne then return false end
 if (a.lastHurt or -10)>((if air then a.airStringAt else a.stringAt) or -10) then return false end
 if Brawler.chainWindow(c,a) and (a.chainAir==true)==(air==true) then return true end
 return c.now<=((if air then a.airStringUntil else a.stringUntil) or 0)
end
function Brawler.breakString(a,air)
 if air then a.airCombo=0;a.airStringUntil=0 else a.combo=0;a.stringUntil=0 end
end
function Brawler.resetStrings(a)
 Brawler.breakString(a,false);Brawler.breakString(a,true)
end
-- The swing connected (cleanly, or into armour or a sand shield): it is the
-- string's next confirmed hit.
function Brawler.confirm(c,a,p)
 if p.spec.air then a.airCombo=p.step;a.airStringAt=c.now else a.combo=p.step;a.stringAt=c.now end
end
-- The swing's outcome is known (end of its active window): a clean chain hit
-- keeps its string alive for the chain window plus the grace; a whiff or a
-- blocked hit ends it, so the next press is an opener again.
function Brawler.settle(c,a,p)
 local air=p.spec.air==true
 if a.chainOpen then
  a.chainAir=air
  if air then a.airStringUntil=a.untilTime+TUNE.Grace else a.stringUntil=a.untilTime+TUNE.Grace end
 elseif p.spec.chain then
  Brawler.breakString(a,air)
 end
end
-- Directional intent, relative to the opponent (CORE_COMBAT_CONVERGENCE_2 §1.6):
-- "forward" (toward him), "back" (away), "side" (+1 to the right of the line to
-- him, -1 to the left), or nil for a weak push. Toward and away are wide cones
-- (Config.Combo.Toward/Away), so a camera a few degrees off still reads the
-- route the player meant.
function Brawler.classify(a,stick)
 local line=a.target and a.target.root and flatUnit(a.target.root.Position-a.root.Position)
 line=line or flatUnit(a.root.CFrame.LookVector) or Vector3.new(0,0,-1)
 -- (É7) Shared: the client's guess of its next strike reads the stick the same way.
 return ActionContext.stick(stick,line,TUNE)
end
-- The directional memory: the latest strong push, sampled every frame and at
-- every packet, so a stick released (or crossing the threshold) a moment
-- before the press still picks the route it was pushed for.
function Brawler.observe(c,a)
 a.intentAt=c.now
 local dir,sideSign=Brawler.classify(a,a.move or Vector3.zero)
 if dir then a.intentMemory={dir=dir,side=sideSign,at=c.now} end
end
-- Movement intent read when a press lands: this is what turns one string into
-- a small move graph per character. The current strong push first, else the
-- latest strong push inside Config.Combo.IntentWindow, else neutral. A
-- buffered press replays its own intent (intentOverride); the AI sets one too.
function Brawler.intent(a,now)
 if a.intentOverride then return a.intentOverride[1],a.intentOverride[2] end
 local dir,sideSign=Brawler.classify(a,a.move or Vector3.zero)
 if dir then return dir,sideSign end
 local memory=a.intentMemory
 now=now or a.intentAt or 0
 if memory and now-memory.at<=TUNE.IntentWindow then return memory.dir,memory.side end
 return "neutral",0
end
-- (04/11, user: the routes' « away, machin » were « pas facilement faisables
-- pour un humain » → « le plus simple à faire et à jouer, sans perdre de
-- mouvement ») The string's routes on buttons, no direction to hold. Inside a
-- confirmed ground string of 2 hits or more:
--   ○ (Dodge) the side route (on the stick's side when one is pushed),
--   × (Jump)  the rising route,
--   R (Tool)  hop out behind a throw;
-- after a confirmed air hit: ○ switches sides, × drives the body away.
-- (The heavy picks by the count itself, Brawler.request: 1 hit its heavy, 2
-- the launcher, 3+ the low route; in the air 1 the spike, 2+ the plunge.)
-- Returns the action the press becomes and the route intent it carries, read
-- by the same grammar as a stick (the AI and a held stick still work).
local function sideOf(a)
 local dir,sign=Brawler.classify(a,a.move or Vector3.zero)
 if dir=="side" and sign~=0 then return sign end
 return -(a.angleSide or -1)
end
function Brawler.buttonRoute(c,a,action)
 if action~="Dodge" and action~="Jump" and action~="Tool" then return nil end
 if a.reaction or a.ultimateHeld or a.wall or a.grabbing then return nil end
 -- (Audit 04/11, « sans perdre de mouvement ») the stick pushed away from him
 -- always gets out: ○ is the real dodge, × the real jump, even mid-string.
 -- (A player's stick: the bot picks its routes by their intent.)
 if action~="Tool" and a.playerInput and Brawler.classify(a,a.move or Vector3.zero)=="back" then return nil end
 -- A launched body: the jump stays a jump and the chase a chase.
 if (a.pursuitUntil or 0)>c.now then return nil end
 local graph=Brawler.graph(a) or {}
 local routes=graph.routes or {}
 local open=Brawler.chainWindow(c,a) or a.state=="Neutral"
 if not open then return nil end
 if a.airborne then
  if action=="Tool" or (a.airCombo or 0)<1 or not Brawler.stringAlive(c,a,true) then return nil end
  local route=if action=="Dodge" then routes.airSide else routes.airUp
  if not route or not Attacks[route] then return nil end
  return "Attack",(if action=="Dodge" then {"side",sideOf(a)} else {"forward",0})
 end
 if (a.combo or 0)<2 or not Brawler.stringAlive(c,a,false) then return nil end
 if action=="Tool" then
  if not graph.disengage or not a.chainOpen then return nil end
  return "Tool",{"back",0}
 end
 local route=if action=="Dodge" then routes.side else routes.up
 if not route or not Attacks[route] then return nil end
 return "Attack",(if action=="Dodge" then {"side",sideOf(a)} else {"forward",0})
end
-- Presses made while the body is committed wait for its outcome: a swing
-- before its contact is known, a chase or a dash before the arrival, a
-- teleport before it lands.
local function bufferable(a)
 local p=a.pending
 if p and p.kind=="Brawl" and (a.state=="Startup" or a.state=="Active") then return true end
 -- (User 28/10, player agent: 23 presses refused "Committed" in 45 s) A
 -- press in the first frames of a strike's recovery, before its chain window
 -- opens, is what a player mashing does: it waits for the window (or for the
 -- end of the recovery) instead of being eaten.
 if a.state=="Recovery" and a.attackName~=nil then return true end
 if a.state=="Pursuit" or a.state=="Rush" then return true end
 return p~=nil and p.kind=="Technique" and p.spec.Id=="Flashstep" and (a.state=="TechniqueChannel" or a.state=="TechniqueActive")
end
local function bufferExpiry(a)
 local p=a.pending
 local active=0
 if p and a.state=="Startup" and p.kind=="Brawl" then active=p.spec.active
 elseif p and a.state=="TechniqueChannel" then active=p.spec.Active or 0 end
 return a.untilTime+active+TUNE.Buffer
end
-- Re-engage (CORE_COMBAT_CONVERGENCE_2 §3) -----------------------------------
local REENTRY={name="dash",speed=1,arrive=3.6,angle=0,chase=.3}
function Brawler.reentry(a)
 local graph=Brawler.graph(a)
 return (graph and graph.reengage) or REENTRY
end
-- A chase is over once the body is within reach and no longer escaping faster
-- than an air strike follows (a launched body near its apex, a knocked-away
-- one, a grounded one).
function Brawler.chaseArrived(c,a)
 local b=a.target
 if not b or c.now-(a.pursuitStarted or c.now)<.1 then return false end
 if (b.root.Position-a.root.Position).Magnitude>4.6 then return false end
 local rising=if b.reaction and b.reactionVelocity then b.reactionVelocity.Y else 0
 -- (07/11, Studio + gate, Itachi: the chase "arrived" 4.5 studs under a body
 -- still rising at 25 studs/s, stopped there and both air strikes missed 6-8
 -- studs below it) a body still climbing is followed on until the chaser is
 -- level with it (its air string then follows the rise) or near its apex.
 -- (Integration 07/11: waiting for the apex alone stretched every launch
 -- chase to its full 0.5 s and the strike after it out of its window.)
 if not b.airborne or rising<=12 then return true end
 return rising<=30 and a.root.Position.Y>=b.root.Position.Y-1
end
-- The re-entry windows in which a press is the arrival strike (dash attack on
-- the ground, the air string in the air) or the arrival heavy.
function Brawler.arrival(c,a)
 if a.state=="Dodging" then return c.now>=a.untilTime-.23 end
 if a.state=="Rush" then
  local r=a.rush
  if c.now>=a.untilTime-.15 then return true end
  if r and not r.line and a.target then
   local d=a.target.root.Position-a.root.Position
   return Vector3.new(d.X,0,d.Z).Magnitude<=(r.arrive or 3.6)+1.4
  end
  return false
 end
 if a.state=="Pursuit" then return Brawler.chaseArrived(c,a) end
 if (a.rushArriveUntil or 0)>c.now then return a.state=="Neutral" or (a.state=="Recovery" and a.arrivalRecovery==true) end
 return false
end
-- (É7) What the client needs to guess its own next press the way
-- Brawler.request will read it (sent in the snapshot as `guess`; the
-- prediction test reads the same table). Windows go out as the time left (or
-- until they open), so the client reads them where they will be when its
-- press lands, one round trip after this snapshot (Presentation.viewAt).
function Brawler.guessView(c,a)
 local now=c.now
 local function left(t) return if t then t-now else nil end
 return {
  left=left(a.untilTime),
  cancelAt=left(a.recoveryCancelAt),
  chainOpen=a.state=="Recovery" and a.chainOpen==true,chainIn=(a.chainAt or 0)-now,chainAir=a.chainAir==true,
  combo=a.combo or 0,stringHurt=(a.lastHurt or -10)>(a.stringAt or -10),stringLeft=(a.stringUntil or 0)-now,
  airCombo=a.airCombo or 0,airHurt=(a.lastHurt or -10)>(a.airStringAt or -10),airLeft=(a.airStringUntil or 0)-now,
  airRecentLeft=(a.airStringAt or -10)+1-now,lionLeft=(a.lionUntil or 0)-now,
  riposteLeft=(a.riposteUntil or 0)-now,counterLeft=(a.counterUntil or 0)-now,
  -- a chase or a dash arriving (their own reading, not a timer)
  arrival=(a.state=="Rush" or a.state=="Pursuit") and Brawler.arrival(c,a)==true,
  rushArriveLeft=(a.rushArriveUntil or 0)-now,arrivalRecovery=a.arrivalRecovery==true,
  airDodgeUsed=a.airDodgeUsed==true,flash=(a.flashUntil or 0)>now,
  stance=Brawler.counterStance(a)==true,grab=a.grabVictim~=nil,
  -- a press already waiting (it fires first: the next one lands behind it)
  buffered=a.buffered~=nil,
  -- out of a blow: when the dodge steps out of it (Brawler.recoverable "stand")
  reactionLeft=if a.reaction then (a.reactionUntil or now)-now else nil,
  standIn=Brawler.standIn(c,a),
  -- held up in the air by an air string (Motor: no fall until then)
  airHoldLeft=math.max(0,(a.airHold or 0)-now),
  -- the sprint dodge at him is the chakra dash when it is available
  locked=a.locked==true,rushReadyLeft=(a.rushReadyAt or 0)-now,freeRushLeft=(a.freeRushUntil or 0)-now,
  -- (Audit 03/11) inside an ultimate's sequence (cast or held) nothing
  -- answers: no guess (the bot fires its ultimate now)
  held=a.ultimateHeld==true or a.ultimateRunning==true,
 }
end
-- The closest planted (not flying, not body) seal of Minato's near the target.
function Brawler.nearSeal(c,a,b,radius)
 local best,bestGap
 for _,seal in require(script.Parent.Techniques).seals(c,a,c.now) do
  if not seal.flying and not seal.body then
   local d=seal.position-b.root.Position
   local gap=Vector3.new(d.X,0,d.Z).Magnitude
   if gap<=(radius or 12) and (not bestGap or gap<bestGap) then best,bestGap=seal.position,gap end
  end
 end
 return best
end
-- Where a dash arrives: a step short of the body on the centre line, an angle
-- beside it (fixed in the world at the start, so it tracks the body without
-- spiralling), or a point through it for a committed line.
function Brawler.rushGoal(a,r)
 local b=a.target
 local y=a.root.Position.Y
 local there=Vector3.new(b.root.Position.X,y,b.root.Position.Z)
 if r.offset then return there+r.offset end
 local line=flatUnit(b.root.Position-a.root.Position) or flatUnit(a.root.CFrame.LookVector) or Vector3.new(0,0,-1)
 if r.past then return there+line*r.past end
 return there-line*r.arrive
end
function Brawler.rushPlan(c,a,style,line)
 local tune=Config.Rush
 local r={style=style,speed=tune.Speed*(style.speed or 1),arrive=style.arrive or 3.6,recovery=style.recovery or tune.Recovery,from=a.root.Position}
 if line then
  r.line=line;r.goal=c:clamp(a.root.Position+line*tune.Reposition)
  return r
 end
 local b=a.target
 local toward=flatUnit(b.root.Position-a.root.Position) or flatUnit(a.root.CFrame.LookVector) or Vector3.new(0,0,-1)
 local right=toward:Cross(UP)
 local angle=style.angle or 0
 local sign=nil
 if style.sealAngle then
  -- A planted seal near the target pulls the re-entry onto its side.
  local seal=Brawler.nearSeal(c,a,b)
  if seal then
   sign=if (seal-b.root.Position):Dot(right)>=0 then 1 else -1
   angle=style.sealAngle;r.speed*=style.sealPull or 1;r.sealed=true
  end
 end
 if angle>0 then
  if not sign then
   local dir,stickSide=Brawler.classify(a,a.move or Vector3.zero)
   sign=if dir=="side" then stickSide else (a.rushSide or 1)
   -- With no side asked for, the angle alternates from one dash to the next.
   a.rushSide=-sign
   -- (shuffle: Naruto) not a plain alternation: an irregular side, and every
   -- third entry a wider angle.
   if style.shuffle and dir~="side" then
    a.rushCount=(a.rushCount or 0)+1
    sign=if (a.rushCount*3+1)%5<2 then 1 else -1
    if a.rushCount%3==0 then angle*=1.5 end
   end
  end
  local rad=math.rad(angle)
  r.offset=(-toward*math.cos(rad)+right*sign*math.sin(rad))*r.arrive
  r.side=sign
 end
 if style.past then r.past=style.past;r.commitAt=c.now+(style.commit or 0) end
 r.goal=Brawler.rushGoal(a,r)
 return r
end
-- The dash is over: a short recovery that converts at once into a strike, a
-- heavy or a grab (Brawler.arrival), and into guard / dodge / jump only after
-- Config.Rush.CancelAfter. Nobody answering it leaves a punishable gap.
function Brawler.arrive(c,a)
 local r=a.rush or {}
 a.rush=nil;a.aimIntent=nil
 -- The dash stops where it arrives: the body keeps a step of momentum, not
 -- the dash speed (measured in Studio: live physics slid the root 10-25 studs
 -- past the opponent through the whole recovery).
 Brawler.brake(a,Config.Rush.Carry or 8)
 local recovery=r.recovery or Config.Rush.Recovery
 c:setState(a,"Recovery",recovery)
 a.recoveryCancelAt=c.now+math.min(Config.Rush.CancelAfter,recovery)
 a.arrivalRecovery=true
 a.rushArriveUntil=c.now+Config.Rush.Arrive
 Brawler.event(c,a,"RushArrive")
 c:travelArrive(a)
end
-- Kill a kinetic burst (dash, chase) down to `carry` studs/s along its line.
function Brawler.brake(a,carry)
 local v=a.root.AssemblyLinearVelocity
 local flat=Vector3.new(v.X,0,v.Z)
 local keep=if flat.Magnitude>.1 then flat.Unit*math.min(flat.Magnitude,carry) else Vector3.zero
 a.root.AssemblyLinearVelocity=Vector3.new(keep.X,v.Y,keep.Z)
 a.locomotion=keep
end
-- Itachi's feint: guard or dodge during his dash stops it where he is; an
-- afterimage carries on the illusion of the approach.
function Brawler.feintRush(c,a)
 a.rush=nil;a.rushArriveUntil=0;a.aimIntent=nil;a.travel=nil
 Brawler.brake(a,0)
 c:setState(a,"Neutral",0)
 c:pushImpact(a.root.Position,"afterimage",false,{owner=a.id,fighter=a.fighterId,variant="feint"})
 Brawler.event(c,a,"RushFeint")
 c:cue(a,"FEINT",.5)
end
-- Pad re-engage: sprint + dodge with the stick toward a locked opponent at
-- mid range (Combat:request turns it into the re-engage).
function Brawler.dashIntent(c,a)
 if not a.sprinting or not a.locked or a.airborne or a.wall or a.def.SandFlicker then return false end
 local b=a.target
 if not b or b.health<=0 then return false end
 -- The current push (a dodge goes where the stick is now), or the bot's own.
 local dir=if a.intentOverride then a.intentOverride[1] else (Brawler.classify(a,a.move or Vector3.zero))
 if dir~="forward" then return false end
 local d=b.root.Position-a.root.Position
 return Vector3.new(d.X,0,d.Z).Magnitude>=(Brawler.reentry(a).minRange or Config.Rush.MinRange)
end
function Brawler.releaseGrab(a)
 local b=a.grabVictim
 if b then b.grabbedBy=nil;b.reaction=nil;b.reactionUntil=0;a.grabVictim=nil end
 if a.grabbedBy then a.grabbedBy.grabVictim=nil;a.grabbedBy.carry=nil;a.grabbedBy=nil end
 a.carry=nil
end
-- (25/12, François: « pour Lee ça peut être intéressant mais il faut qu'il prenne l'adversaire avec lui et lui fasse cogner ») The
-- heavy that ends his air string takes hold of the body (MoveGraphs airCarry): it comes down in his arms, under him, and what hits
-- it is the floor. The contact is the hold; Brawler.step keeps the two together on the way down; the floor does the rest.
Brawler.CARRY={time=1.7,turn=1500}   -- the longest hold (s); how fast the body is turned to him (degrees/s)
-- What he takes the body down with, if this blow of his is a hold (`a.finisher`: the one he is about to start).
function Brawler.carry(a)
 local k=(Brawler.graph(a) or {}).airCarry
 local name=a.finisher or a.attackVariant
 return if k and not (name and k.strikes and k.strikes[name]) then k else nil
end
function Brawler.takeHold(c,a,b,p,impulse)
 local k=Brawler.carry(a)
 local as=k.as and k.as[a.attackVariant or ""]
 local cause=a.attackVariant or p.name
 Brawler.react(c,b,"Juggled",Vector3.zero,Brawler.CARRY.time,a,cause)
 b.reaction="Grabbed";b.grabbedBy=a;b.grabbedAt=-10;b.airborne=true;b.groundPose=nil     -- (-10: not a grab one breaks)
 b.hitMove=tostring(a.clips or a.fighterId).."."..(as or "Slam")
 a.grabVictim=b;a.grabUntil=c.now+Brawler.CARRY.time
 -- (he took it higher than where he started from: the way down is as long as it is from here)
 if a.state=="Active" then a.untilTime=math.max(a.untilTime,c.now+(k.hang or 0)+Brawler.fallTime(c,a)+.12) end
 -- (a grip, not a blow: the client stops on it for no longer than it takes to see it)
 local entry=Brawler.contactImpact(c,b)
 if entry then entry.hold=true;entry.style="light" end
 a.carry={serial=a.attackSerial,over=as~=nil,fallAt=c.now+(k.hang or 0),grip=k.grip,skid=k.skid,rest=p.rest or 0,reaction=p.spec.reaction,stun=p.spec.stun,impulse=impulse,cause=cause,
  gap=(Vector3.new(b.root.Position.X-a.root.Position.X,0,b.root.Position.Z-a.root.Position.Z)).Magnitude}
 Brawler.event(c,a,"Carry")
end
-- Each step of the way down: in his arms, turned to him, at his speed.
function Brawler.carried(c,a,b,dt)
 local k=a.carry
 if k.serial~=a.attackSerial or a.state~="Active" or a.reaction or a.health<=0 or b.health<=0 or c.now>=(a.grabUntil or 0) then
  -- (let go on the way: struck out of it, or no floor under them) it goes on falling by itself
  local alive=b.health>0
  local fall=a.root.AssemblyLinearVelocity
  Brawler.releaseGrab(a)
  if alive then Brawler.react(c,b,"Knockdown",Vector3.new(0,math.min(fall.Y,-20),0),k.stun or .5,a,k.cause) end
  return
 end
 local look=Motor.flatLook(a)
 k.gap+=math.clamp(k.grip-k.gap,-40*dt,40*dt)
 local at=a.root.Position+look*k.gap
 local face=Vector3.new(b.root.CFrame.LookVector.X,0,b.root.CFrame.LookVector.Z)
 face=if face.Magnitude>.05 then face.Unit else -look
 local angle=math.atan2(face:Cross(-look).Y,face:Dot(-look))
 local most=math.rad(Brawler.CARRY.turn)*dt
 face=CFrame.fromAxisAngle(Vector3.yAxis,math.clamp(angle,-most,most)):VectorToWorldSpace(face)
 b.root.CFrame=CFrame.lookAt(at,at+face)
 b.root.AssemblyLinearVelocity=a.root.AssemblyLinearVelocity;b.hum:Move(Vector3.zero)
end
-- The floor (Combat, the step he touches it): the body is under him, and takes it.
function Brawler.crash(c,a)
 local b,k=a.grabVictim,a.carry
 if not b or not k then return false end
 local look=Motor.flatLook(a)
 Brawler.releaseGrab(a)
 if b.health<=0 then return false end
 b.root.AssemblyLinearVelocity=Vector3.zero
 c.damageTag="Slam";local success=c:damage(a,b,k.rest*(a.def.CombatDamage or 1),true,false);c.damageTag=nil
 local entry=if success then Brawler.contactImpact(c,b) else nil
 if entry then entry.move="Slam";entry.variant=a.attackVariant;entry.owner=a.id;entry.fighter=a.fighterId;entry.victim=b.id;entry.floor=true;entry.style="slam" end
 c:pushImpact(b.root.Position-Vector3.new(0,2.6,0),"groundbounce",true,{victim=b.id})
 local params=c:rayParams(true);params.RespectCanCollide=true
 local floor=workspace:Raycast(b.root.Position,Vector3.new(0,-5,0),params)
 Brawler.event(c,a,"Crash")
 if b.health<=0 then
  if floor then WorldReaction.landing(c,b,floor,118) end
  return true
 end
 c:applyHitstop(a,b,"slam",false)
 b.hitMove=tostring(a.clips or a.fighterId)..(if k.over then ".CrashOver" else ".Crash")      -- (somebody on top of him, or not)
 if k.reaction=="Spiked" then
  -- (the top of his tree, the last gate) driven in so hard that it comes back up: the floor's own bounce (Brawler.step)
  Brawler.react(c,b,"Spiked",Vector3.new(0,-90,0)+look*2,k.stun,a,k.cause)
 else
  Brawler.react(c,b,"Knockdown",look*k.skid,k.stun,a,k.cause)
  b.airborne=false;b.airRecoverUsed=false;b.airStringHits=0;b.landedAt=c.now
  Brawler.event(c,b,"LandedSlam")
 end
 b.reactionSource=a
 if floor then
  b.root.CFrame=CFrame.new(Vector3.new(b.root.Position.X,floor.Position.Y+Motor.standHeight(b),b.root.Position.Z))*b.root.CFrame.Rotation
  if k.reaction~="Spiked" then WorldReaction.landing(c,b,floor,118) end
 end
 return true
end
-- (26/12) A body that comes down on the floor from `from` studs or more is hit by it: harder past `hard` studs/s; it stays down
-- `least` seconds, `low` when it was knocked down where it stood. The client is told of it (`hitMove`) `told` seconds after the blow,
-- never before.
Brawler.FLOOR={from=2.5,hard=60,least=.42,low=.34,told=.1}
function Brawler.floorHits(c,a)
 local f=a.floored
 if not f or c.now<f.at then return end
 a.floored=nil
 if a.reaction=="Knockdown" then a.hitMove=f.move;a.reactionStartedAt=c.now end
end
-- `cause` (optional): what threw the body (a move or technique name); a wall
-- the flight ends on reports it, so the client can say which blow did it.
-- (27/11, passe 4) The reactions that throw a body: off a wall it stood on
-- (a light blow's HitStun keeps it there, Combat.staysOnWall).
Brawler.THROWS={Knockback=true,Launched=true,Knockdown=true,Juggled=true,Bound=true,WallSplat=true,Spiked=true}
function Brawler.react(c,a,kind,velocity,duration,source,cause)
 local was=a.reaction
 if a.wall and Brawler.THROWS[kind] then Motor.detach(a,c.now,false) end
 Brawler.releaseGrab(a)
 -- (Audit 29/10) A hit ends the run: its hand-back threw the body on at the
 -- run's speed on the first free frame after the stun.
 a.strikeCarry=nil
 Bangla.close(a.pending)
 -- A guard break or channel interrupt already set a longer stun: the melee
 -- reaction that follows keeps it instead of shortening it to the move's own.
 duration=math.max(duration,(a.stunFloorUntil or 0)-c.now);a.stunFloorUntil=nil
 a.chainOpen=false;a.recoveryCancelAt=nil
 -- (06/11) the ground keeps the blow: torn where the feet were (before the
 -- reaction marks the body airborne)
 if (kind=="Knockback" or kind=="Launched" or kind=="Knockdown") and typeof(velocity)=="Vector3" then pcall(WorldReaction.blow,c,a,velocity,kind) end
 a.reaction=kind;a.reactionUntil=c.now+duration;a.reactionVelocity=velocity;a.reactionStartedAt=c.now
 a.fellFrom=a.root.Position.Y
 -- (27/11) a vol plané: a Knockback fast along the floor, from anything but
 -- a light string's blow (Config.Flight); it ends on the back (below, landing)
 a.flung=nil;a.koUp=nil
 -- (a body pinned to a wall is bounced off it by the heavy: not a flight)
 if kind=="Knockback" and was~="WallSplat" and typeof(velocity)=="Vector3" and Vector3.new(velocity.X,0,velocity.Z).Magnitude>=Config.Flight.Speed then
  local by=if type(source)=="table" then source.attackName else nil
  -- a wall close behind: the body splats on it (the wall's own game), no flight
  local flat=Vector3.new(velocity.X,0,velocity.Z)
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
  local skip={a.model,c.match.effects}
  if type(source)=="table" and source.model then table.insert(skip,source.model) end
  params.FilterDescendantsInstances=skip;DuelQuery.apply(params)
  local wall=workspace:Raycast(a.root.Position,flat.Unit*Config.Flight.Clear,params)
  local blocked=wall~=nil and math.abs(wall.Normal.Y)<.5
  local stringBlow=type(by)=="string" and (string.find(by,"^Light")~=nil or Config.Flight.Strings[by]==true)
  if not blocked and not stringBlow then
   a.flung=true
   if velocity.Y<Config.Flight.Lift then velocity=Vector3.new(velocity.X,Config.Flight.Lift,velocity.Z);a.reactionVelocity=velocity end
   -- held until it comes down (the landing below ends it)
   a.reactionUntil=math.max(a.reactionUntil,c.now+Config.Flight.Air)
  end
 end
	 a.reactionSource=source;a.reactionCause=cause;a.floored=nil
 a.pending=nil;a.buffered=nil;a.attackName=nil;a.guardHeld=false;a.state="Neutral";a.untilTime=c.now
 -- Hit out of it: his own strings and re-entry are over.
 Brawler.resetStrings(a);a.rush=nil;a.arrivalRecovery=nil;a.rushArriveUntil=0
 -- (12/11) A blow taken on the way ends a travel (Combat:travelStart).
 a.travel=nil
 a.locomotion=Vector3.zero
 if airReactions[kind] then a.airborne=true end
 if kind=="Knockdown" then
  -- (21/11, DEC-045) Quick Rise (the ninja's tree): less time down.
  duration=NinjaArts.downTime(a,duration);a.reactionUntil=c.now+duration
  a.invulnerableUntil=c.now+duration+.24
  a.groundPose="Knockdown"
  -- Which side the body rolls onto, taken from the incoming direction.
  local from=a.hitFrom or Vector3.zAxis
  a.groundSide=if a.root.CFrame.RightVector:Dot(from)>=0 then 1 else -1
 end
 if kind=="WallSplat" then a.groundPose="Splat" end
 if not airReactions[kind] then a.groundPose=nil end
end
-- Ninja Embodiment (EMB-003): what a struck body may do about the blow now.
-- "stand": an ordinary standing reaction past its share (Config.Agency.Stand);
-- "air": thrown up or juggled, falling, past its share (a launcher holds
-- longer); "tech": knocked down and just landed. nil: no say yet (or none:
-- grabbed, bound, spiked, pinned to a wall, guard broken).
-- (É7) How long until a grounded blow can be stepped out of (the "stand"
-- recovery below), nil when it cannot be.
function Brawler.standIn(c,a)
 local kind=a.reaction
 if not kind or a.airborne then return nil end
 if kind=="Knockback" then return 0 end
 if kind~="HitStun" and kind~="GuardStun" then return nil end
 local tune=Config.Agency
 local started=a.reactionStartedAt or c.now
 local length=math.max((a.reactionUntil or c.now)-started,.01)
 return math.max(started+tune.Stand*length,started+tune.Min)-c.now
end
function Brawler.recoverable(c,a)
 local kind=a.reaction
 if not kind then return nil end
 local tune=Config.Agency
 local started=a.reactionStartedAt or c.now
 local length=math.max((a.reactionUntil or c.now)-started,.01)
 local share=(c.now-started)/length
 if (kind=="HitStun" or kind=="GuardStun") and not a.airborne then
  if share>=tune.Stand and c.now-started>=tune.Min then return "stand" end
  return nil
 end
 if (kind=="Juggled" or kind=="Launched" or kind=="Knockback") and a.airborne and not a.airRecoverUsed then
  -- An air string keeps the body rising, so a juggled body answers past its
  -- share whatever its way; only the earned launcher also waits for its apex.
  local falling=(a.reactionVelocity and a.reactionVelocity.Y or 0)<0
  if kind=="Launched" then if falling and share>=tune.Launched then return "air" end return nil end
  if share>=tune.Air then return "air" end
  return nil
 end
 if kind=="Knockback" and not a.airborne then return "stand" end
 if kind=="Knockdown" and not a.airborne and a.landedAt and c.now-a.landedAt<=tune.Tech then return "tech" end
 return nil
end
-- Take the body back. A "stand" recovery only ends the reaction (the guard or
-- the dodge then proceeds as usual); "air" rights the body in the air; "tech"
-- rolls it out of the knockdown. The price is paid here.
function Brawler.recover(c,a,kind,action)
 local tune=Config.Agency
 if kind=="stand" then
  if action=="Guard" then
   if (a.stamina or 100)<tune.GuardCost then return false,"Exhausted" end
   a.stamina=(a.stamina or 100)-tune.GuardCost
  else
   if a.chakra<tune.StepCost then return false,"Need chakra" end
   a.chakra-=tune.StepCost
  end
 elseif kind=="air" then
  if a.chakra<tune.AirCost then return false,"Need chakra" end
  a.chakra-=tune.AirCost
 end
 local attacker=a.reactionSource or a.target
 local away=if attacker and attacker.root then a.root.Position-attacker.root.Position else -a.root.CFrame.LookVector
 away=Vector3.new(away.X,0,away.Z);away=if away.Magnitude>.05 then away.Unit else -a.root.CFrame.LookVector
 a.reaction=nil;a.reactionUntil=0;a.reactionVelocity=nil;a.groundPose=nil;a.state="Neutral";a.untilTime=c.now
 a.comboHits=0
 if kind=="air" then
  -- Righted in the air: a small lift and drift away from the striker, then
  -- the body falls under its own control (no second air recovery).
  a.airRecoverUsed=true;a.airDodgeUsed=true
  a.root.AssemblyLinearVelocity=away*tune.AirPush+Vector3.new(0,tune.AirLift,0)
  Brawler.event(c,a,"AirRecover");c:cue(a,"RECOVER",.5)
  c:pushImpact(a.root.Position,"recover",false,{owner=a.id,fighter=a.fighterId,kind="air"})
  return true,"Recovered"
 end
 if kind=="tech" then
  -- Rolled out of the fall: up and away, briefly untouchable.
  a.hop={direction=away,remaining=tune.TechDistance,speed=30}
  a.invulnerableUntil=math.max(a.invulnerableUntil or 0,c.now+.3)
  Brawler.event(c,a,"Tech");c:cue(a,"TECH",.5)
  c:pushImpact(a.root.Position,"recover",false,{owner=a.id,fighter=a.fighterId,kind="tech"})
  return true,"Recovered"
 end
 Brawler.event(c,a,"Recover")
 c:pushImpact(a.root.Position,"recover",false,{owner=a.id,fighter=a.fighterId,kind=action=="Guard" and "guard" or "step"})
 return true,"Recovered"
end
-- (25/12, François: « des enchaînements dans les airs pas cohérents, plusieurs plongeons vers le sol ») Who comes down with his
-- slam: the kit that holds the body on the way (MoveGraphs airCarry), and anyone whose body to hit is on the floor. The others
-- send it down and stay up there, then fall as after any blow. (`drop` in Brawler.start: a held jutsu let go over a body.)
function Brawler.falls(a)
 if Brawler.carry(a) then return true end
 local b=a.target
 return not (b and b.health>0 and b.airborne)
end
-- How long the plunge takes from where he is. It starts from rest and accelerates at 320 studs/s² up to 118
-- (Motor.descend): time that fall, not an instant 118, or the window ends in
-- mid-air and the recovery hovers there.
function Brawler.fallTime(c,a)
 local drop=math.max(6,a.root.Position.Y-(c.match.origin.Y+3.4))
 local reach=118*118/(2*320)
 return if drop<=reach then math.sqrt(2*drop/320) else 118/320+(drop-reach)/118
end
function Brawler.start(c,a,name,drop)
 Bangla.close(a.pending)
 -- A strike pressed out of a dash or a chase (the arrival strike) takes over
 -- from it: the burst's speed does not carry the body on through its startup
 -- (Studio: rush -> dash attack slid 1.9 studs into the opponent).
 if a.state=="Rush" or a.state=="Pursuit" then a.rush=nil;a.aimIntent=nil;Brawler.brake(a,Config.Rush.Carry or 8);c:travelArrive(a) end
 a.attackWhiffed=nil
 -- Any new strike drops a pending running-strike hand-back (it is for the
 -- run after the swing, not for the next blow of a string).
 a.strikeCarry=nil
 -- A strike another body may carry out (MoveGraphs proxy: Naruto's clones),
 -- or its solo / awakened form when there is no body for it.
 local proxy,kind
 name,proxy,kind=Bodies.route(c,a,name)
 local spec=table.clone(Attacks[name]);spec.travel*=a.def.CombatTravel or 1
	-- (Stage 6) a string's middle hits (Light4, Light5) use the tuning of the
	-- hit whose clip they borrow (Gaara's lashes keep their reach).
	local profile=a.def.AttackProfile and (a.def.AttackProfile[name] or a.def.AttackProfile[Attacks[name].clip or ""])
	if profile then
		spec.startup*=profile.startup or 1;spec.active*=profile.active or 1;spec.recovery*=profile.recovery or 1;spec.travel*=profile.travel or 1
		spec.travelTime=spec.startup+spec.active;spec.range=profile.range or spec.range;spec.angle=profile.angle
		-- (25/12) a blow from the side wound up longer goes round him as far as before, not further
		if spec.orbit then spec.orbit*=(Attacks[name].startup+Attacks[name].active)/spec.travelTime end
		spec.zone=profile.zone or spec.zone;spec.kind=profile.kind or spec.kind;spec.side=profile.side or spec.side
		spec.chainTool=profile.chainTool;spec.depth=profile.depth or spec.depth;spec.damageScale=profile.damage;spec.offset=profile.offset or spec.offset;spec.width=profile.width or spec.width;spec.impulse=Vector3.new(spec.impulse.X,profile.impulseY or spec.impulse.Y,profile.impulseZ or spec.impulse.Z)
		-- A weapon's reach: the step-in stops further out (Temari's iron fan).
		spec.contact=profile.contact or spec.contact
		-- (26/12) how far from him the body he holds is kept: the sand's hold is not in his arms
		spec.hold=profile.hold
		-- (24/12) How long it holds the body it lands on: a kit whose blows are further
		-- apart holds longer, or its own string would let go between two of them.
		spec.stun=profile.stun or spec.stun
		-- (QA 14/11, D1) A reach the fighter's profile draws (Gaara's sand
		-- lashes, Temari's fan) is not a fist's: the body-contact rules leave it.
		if profile.range or profile.depth then spec.bodyDepth=nil end
	end
 -- A drawn kunai (Combat:arm, global): the string and heavy cut with it.
 -- A fighter's own blade (def.Weapon: Kakashi's tanto) cuts further, on the
 -- moves it lists.
 local weapon=a.def.Weapon
 if a.armed and weapon and weapon.Moves[name] then
  spec.range=(spec.range or 5)+weapon.Reach;spec.contact=(spec.contact or 3.2)+weapon.Contact
  spec.damageScale=(spec.damageScale or 1)*weapon.Damage;spec.kind="slash"
 elseif a.armed and not weapon and (name=="Light1" or name=="Light2" or name=="Light3" or name=="Light4" or name=="Light5" or name=="Heavy") then
  spec.range=(spec.range or 5)+.6;spec.contact=(spec.contact or 3.2)+.4
  spec.damageScale=(spec.damageScale or 1)*1.1;spec.kind="slash"
 end
 -- A chakra load (ChakraFlow, hold the modifier): this strike takes it.
 local chakraFlow=require(script.Parent.ChakraFlow).strike(c,a,name,spec)
 -- An awakening that quickens the body (Awakening.Recovery: Naruto's cloak).
 local awake=a.def.Awakening
 if awake and awake.Recovery and (a.awakenUntil or 0)>c.now then spec.recovery*=awake.Recovery end
 -- A strike that opens (no string alive) may be pushed at an enemy body.
 local opener=not Brawler.stringAlive(c,a,spec.air==true)
 a.buffered=nil
 a.attackVariant=nil
 a.hitBlocked=false
 a.attackSerial=(a.attackSerial or 0)+1
 -- String bookkeeping: a chain move records the count it confirms if it
 -- connects (the string continues only while it is alive); a string ender
 -- (third light, route, heavy, grab, slam) closes its string now.
 local air=spec.air==true
 local up=air and (a.airCombo or 0)>=1      -- (in an air string that works: this blow, even its last, is thrown from up there)
 local step=nil
 if spec.chain then
  if not Brawler.stringAlive(c,a,air) then Brawler.breakString(a,air) end
  step=((if air then a.airCombo else a.combo) or 0)+1
 else
  Brawler.breakString(a,air or name=="Slam")
 end
 a.arrivalRecovery=nil
 a.attackName=name;a.attackStarted=c.now;a.hitConfirmed=false;a.chainOpen=false;a.chainAt=c.now+1e9;a.guardHeld=false
 -- The swing must reach the client as fast as the contact it leads to.
 c.urgent=true
 local slamWindow=0
 local falls=name=="Slam" and (drop==true or Brawler.falls(a))
 if falls then
  -- Size the descent so the active window provably ends on or near the floor.
  slamWindow=math.clamp(Brawler.fallTime(c,a)+.04,.28,1.1)
 elseif name=="WallDive" then
  -- The dive lasts as long as the flight to the opponent (92 studs/s).
  local gap=(a.target.root.Position-a.root.Position).Magnitude
  slamWindow=math.clamp(gap/88,.16,.5)
 end
 a.pending={kind="Brawl",name=name,spec=spec,hit=false,slamWindow=slamWindow,falls=falls or nil,flow=a.nextFlow==true,step=step,chakraFlow=chakraFlow}
 -- (07/11, Studio: the Chidori Nagashi's current lasted 0.23 s, the pending
 -- strike is gone in recovery) the snapshot keeps the nature to its end.
 a.flowShown=if chakraFlow then {serial=a.attackSerial,nature=chakraFlow} else nil
 if not a.nextFlow then a.flowStreak=0 end
 a.nextFlow=nil
 Bangla.begin(c,a,a.pending)
 a.travelRemaining=spec.travel
 -- (20/12, INBOX-CM-WALLRUN4: standing on a wall looking straight up it, the
 -- look laid flat was nothing and the strike's step put the body at NaN)
 local flat=Motor.flatLook(a)
 local delta=a.target.root.Position-a.root.Position;delta=delta*Vector3.new(1,0,1)
 -- (Soft lock, user 03/11: free lens, blows thrown at the air behind him)
 -- not locked on, a blow started within SoftLock.Reach steps at him too.
 local soft=a.playerInput and not a.locked and Config.SoftLock
 if delta.Magnitude>.1 and delta.Magnitude<(if soft then soft.Reach else 11) and (flat:Dot(delta.Unit)>.55 or a.locked or soft) then
  -- (the line is the one he stood on at the press: a body that moves after
  -- it is not chased round, Embodiment)
  if soft and flat:Dot(delta.Unit)<math.cos(math.rad(40)) then a.pending.softDir=delta.Unit end
  flat=delta.Unit
 end
 -- The lock stays on the real fighter, but an opener pushed at one of his
 -- bodies (a shadow clone in reach) swings at it (Bodies.aim; Combat turns
 -- and steps toward it).
 local body=opener and not spec.air and Bodies.aim(c,a)
 if body then
  a.pending.aim=body
  local to=body.position-a.root.Position
  flat=Vector3.new(to.X,0,to.Z).Unit
 end
 -- Locked on, a strike started mid-run turns into the opponent during its
 -- startup (Combat:turnToward, bounded rate) instead of snapping in one frame.
	local side=a.root.CFrame.RightVector*(spec.angle or 0)
	a.travelDirection=(flat+side).Unit;a.state="Startup";a.untilTime=c.now+spec.startup
 if proxy then Bodies.bind(c,a,a.pending,proxy,kind) end
 Brawler.lunge(c,a,spec,flat,(proxy~=nil and proxy~=false) or (body~=nil and body~=false))
 if spec.air or name=="Slam" then
  -- The air hold carries a string that works (or the first swing of a jump,
  -- and the slam): mashed whiffs used to keep a body hovering a stud above the
  -- floor indefinitely (an AI duel showed four seconds of Air1/Air2 over a
  -- knocked-down opponent).
  -- Movement overhaul (Studio, real keys): a jump-in swing with nobody in
  -- reach keeps the jump's momentum and gravity (a sprint leap's air light
  -- froze at the apex, 58 studs/s to 0); the hold is for an air string at a
  -- body in reach.
  local tgt=a.target and a.target.root
  local gap=tgt and (tgt.Position-a.root.Position)
  local inReach=gap~=nil and Vector3.new(gap.X,0,gap.Z).Magnitude<=(spec.range or 5)+4 and math.abs(gap.Y)<10
  -- (25/12, measured: the last blow of an air string closed it as it started, and lost its hold: wound up longer, he fell a stud
  -- and a half under the body he was sending away) a route's blow is held as the ones before it.
  if name=="Slam" or up or (a.airCombo or 0)>=1 or (not a.airSwingUsed and inReach) then
   -- Combat convergence (Studio: the body hung still ~0.4 s after the last
   -- air hit, a hover): the hold covers the swing itself; through the
   -- recovery gravity takes the body back (the juggled body falls with it, so
   -- the string still reaches). The slam keeps its full hold.
   a.airHold=c.now+spec.startup+math.max(spec.active,slamWindow)+(if falls then spec.recovery+.18 else .06)
  end
  a.airSwingUsed=true
 end
 -- Lateral routes leave an afterimage where the body was (a flash for Minato).
 if name=="FeintStep" or name=="AirSwitch" or name=="CircleStep" then
  c:pushImpact(a.root.Position,if a.fighterId=="Flashstep" then "quickstep" else "afterimage",false,{owner=a.id,fighter=a.fighterId})
  -- Where the afterimage stays (a skill build's echo payoff turns it into a decoy).
  a.stepFrom=a.root.Position
 end
 if name=="WallDive" then a.airborne=true;a.airHold=c.now+spec.startup end
 Brawler.event(c,a,name)
 return true
end
-- (QA 14/11, D1: « que la portée réelle soit celle qu'on voit, ou ajouter une
-- avancée visible vers la cible avant l'impact ») A body's own blow pressed
-- at a body a little past its step-in steps all the way in to its contact
-- distance (Config.Contact.Lunge studs more at most), on the line it faces:
-- the blow lands where it is seen to reach (BanglaCombat.reaches) instead of
-- landing short. A body still flying away (a knock-away, a chase's arrival)
-- is met where it will be when the blow comes out. Not a blow another body
-- carries, not an air string's (the striker does not step in the air), not a
-- volume authored longer than the body (sand, claws, a fan).
function Brawler.lunge(c,a,spec,flat,carried,scale)
 if carried or spec.air or not a.target or a.target.health<=0 or spec.bodyDepth==nil then return 0 end
 if math.abs((spec.depth or 0)-(spec.chakraReach or 0)-spec.bodyDepth)>1e-4 then return 0 end
 local b=a.target
 -- (a knock-away slows down fast, as Combat moves it: ~8 a second)
 local v=b.reactionVelocity or b.root.AssemblyLinearVelocity
 local t=spec.travelTime or ((spec.startup or 0)+(spec.active or 0))
 local ahead=b.root.Position+Vector3.new(v.X,0,v.Z)*((1-math.exp(-8*t))/8)
 -- Under a genjutsu image the body steps at what it sees (Itachi's Mirage).
 if a.decoyPosition and (a.illusionUntil or 0)>c.now then ahead=a.decoyPosition end
 local d=ahead-a.root.Position
 local gap=Vector3.new(d.X,0,d.Z)
 if math.abs(d.Y)>4 or gap.Magnitude<.1 or flat.Magnitude<.1 or flat.Unit:Dot(gap.Unit)<(if scale then .2 else .7) then return 0 end
 local contact=spec.contact or 3.6
 local need=gap.Magnitude-contact
 local extra=need-(spec.travel or 0)
 -- (a body already struck and flying away is followed further: the string's
 -- next blow, a chase's arrival; a cold press at a standing body is not)
 if extra<=0 or extra>(Config.Contact.Lunge or 1.5)*(scale or (if b.reaction then 2.5 else 1)) then return 0 end
 spec.travel=need;a.travelRemaining=need
 -- the step in is over by the time the blow comes out: it lands on its first
 -- active frame, as a blow in reach does (the string's timing is unchanged)
 spec.travelTime=math.max(spec.startup or .1,.08)
 return extra
end
-- Disengage branch: hop out of the string while a blade (Minato) or a pair of
-- shuriken (Itachi) covers the retreat. Ends the string; buys space, not damage.
-- A body high above its grounded opponent and out of an air string's reach.
-- (É7) Shared geometry: the client's guess reads the same dive.
Brawler.AirDive=ActionContext.AirDive
function Brawler.airDive(c,a)
 local b=a.target
 if not b or b.health<=0 or b.airborne or not a.airborne then return false end
 return ActionContext.airDive(a.root.Position,b.root.Position)
end
function Brawler.disengage(c,a,kind)
 Bangla.close(a.pending);a.pending=nil;a.attackName=nil;a.chainOpen=false;a.buffered=nil
 Brawler.breakString(a,false)
 local away=a.root.Position-a.target.root.Position;away=Vector3.new(away.X,0,away.Z)
 if away.Magnitude<.1 then away=-a.root.CFrame.LookVector end
 local minato=kind=="Kunai"
 a.state="Recovery";a.untilTime=c.now+(if minato then .26 else .32);a.recoveryCancelAt=a.untilTime
 a.hop={direction=away.Unit,remaining=if minato then 5 else 6,speed=if minato then 46 else 38}
 c:beginThrow(a,{kind=kind,release=if minato then .07 else .1,count=if minato then 1 else 2,interval=.07,
  fire=function(index,target)
   local spread=if minato then Vector3.zero else a.root.CFrame.RightVector*(if index==1 then -.7 else .7)
   c:projectile(a,target+spread,if minato then 96 else 84,22,2,if minato then "kunai" else "shuriken")
  end})
 Brawler.event(c,a,"Disengage")
 return true
end
function Brawler.request(c,a,action)
 local relevant=action=="Attack" or action=="Heavy" or action=="Grab" or action=="ThrowUp"
 -- (21/11, DEC-045) the tool throws a held Rasengan (BodyState.throw)
 if action=="Tool" and a.bodyState and a.bodyState.spec and a.bodyState.spec.Throw and Brawler.free(a,c.now) then
  local thrown,why=BodyState.release(c,a,action)
  if thrown~=nil then return thrown,why end
 end
 if not relevant then return nil end
 -- Throw break: grab back right as you are seized and both are thrown apart.
 if action=="Grab" and a.reaction=="Grabbed" and a.grabbedBy and c.now-(a.grabbedAt or -10)<=Config.ThrowBreak then
  local g=a.grabbedBy
  Brawler.releaseGrab(g);Brawler.releaseGrab(a)
  local away=a.root.Position-g.root.Position;away=Vector3.new(away.X,0,away.Z)
  away=if away.Magnitude>.05 then away.Unit else -a.root.CFrame.LookVector
  for _,x in {a,g} do Bangla.close(x.pending);x.pending=nil;x.attackName=nil;x.chainOpen=false;x.state="Recovery";x.untilTime=c.now+.22;x.recoveryCancelAt=c.now+.12 end
  a.hop={direction=away,remaining=3.5,speed=30};g.hop={direction=-away,remaining=3.5,speed=30}
  c:pushImpact(a.root.Position:Lerp(g.root.Position,.5),"clash",true,{direction=away})
  Brawler.event(c,a,"ThrowBreak");c:cue(a,"THROW BREAK",.7);c:cue(g,"THROW BROKEN",.7)
  return true
 end
 if not Brawler.free(a,c.now) then return false,"Reacting" end
 -- A state of the body (the Chidori held in the hand): the strike releases it.
 local released=BodyState.release(c,a,action)
 if released~=nil then return released end
 -- Riposte: right after a clean block or a perfect dodge, a strike comes out
 -- at once and opens a string (its contact is the string's first hit).
 if action=="Attack" and (a.riposteUntil or 0)>c.now and (a.state=="Guarding" or a.state=="Neutral" or a.state=="Dodging" or a.state=="Recovery") and not a.airborne then
  a.riposteUntil=0;a.guardHeld=false;a.state="Neutral";a.untilTime=c.now;a.evade=nil
  Brawler.breakString(a,false);a.lastAttack=c.now
  c:cue(a,"RIPOSTE",.6);Brawler.event(c,a,"Riposte")
  return Brawler.start(c,a,Brawler.riposteMove(c,a))
 end
 -- (27/11) Standing on the wall the strings, the heavy, the guard and the
 -- dodge are fought there (Server/Motor.stepStand keeps the body on it); a
 -- strike at an opponent far below still dives at him.
 local standing=a.wall and a.wall.mode=="stand" and not (a.target and a.target.root and a.target.health>0
  and not a.target.wall and a.root.Position.Y-a.target.root.Position.Y>9
  and (a.target.root.Position-a.root.Position).Magnitude<=Config.Wall.DiveRange)
 if a.wall and not standing then
  -- From a wall run a strike becomes a dive at the opponent: height and an
  -- angle the guard has to read.
  local wall=a.wall
  Motor.detach(a,c.now,false)
  local diving=(action=="Attack" or action=="Heavy") and a.state=="Neutral" and a.target and a.target.health>0
   and (a.target.root.Position-a.root.Position).Magnitude<=Config.Wall.DiveRange
  -- (A dive swings round off the wall over its crouched beat, Combat's
  -- WallDive step; free fights showed the one-frame turn as a 125-165 degree snap.)
  if wall.mode~="run" and (action=="Attack" or action=="Heavy") and not diving then
   -- Movement overhaul (Studio): a strike off a climb swung at the wall itself
   -- (the body still faced it). It springs off: the body turns out, toward
   -- the opponent when they are on this side of the wall.
   local out=Vector3.new(wall.normal.X,0,wall.normal.Z)
   if a.target and a.target.root then
    local to=a.target.root.Position-a.root.Position;to=Vector3.new(to.X,0,to.Z)
    if to.Magnitude>.1 and to.Unit:Dot(out)>0 then out=to end
   end
   if out.Magnitude>.05 then a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+out.Unit) end
  end
  if diving then
   return Brawler.start(c,a,"WallDive")
  end
 end
 -- (25/12) taking him down in his arms is no grab to throw from: the button hammered on the way let go of him in mid-air
 if a.grabVictim and not a.carry then
  if action=="Attack" or action=="Heavy" or action=="Grab" or action=="ThrowUp" then
   return Brawler.start(c,a,if action=="Heavy" or action=="ThrowUp" then "ThrowUp" else "Throw")
  end
 end
 local pending=a.pending
 local canChain=Brawler.chainWindow(c,a)
 -- Re-entry windows: the end of a dodge, a dash or a chase arrival.
 local canDash=Brawler.arrival(c,a)
 local reentry=canDash and a.state~="Dodging"
 local style=reentry and Brawler.reentry(a)
 -- Rhythm: a chained press made on the beat (around the moment the chain
 -- opens, not mashed early during the swing) becomes a Flow strike. A bonus
 -- only: an off-beat press chains just the same.
 local pressAt=a.pressAt or c.now;a.pressAt=nil
 a.nextFlow=canChain and pressAt>=(a.chainAt or 0)-Config.Flow.Early and pressAt<=(a.chainAt or 0)+Config.Flow.Late
 -- Flying Thunder God arrival: the technique recovery is cancelled by a strike,
 -- so the teleport flows straight into an attack from the new angle. The
 -- arrival strike opens a fresh string.
 local canFlash=(a.state=="TechniqueRecovery" or a.state=="TechniqueActive") and (a.flashUntil or 0)>c.now
  and (a.pending==nil or (a.pending.kind=="Technique" and a.pending.spec.Id=="Flashstep"))
 -- Rotation already repelled a strike and is winding down: the strike comes
 -- straight out of the spin as the counter.
 if action=="Attack" and (a.counterUntil or 0)>c.now and (a.rotationCounterUntil or 0)>c.now and (a.state=="TechniqueActive" or a.state=="TechniqueRecovery") then
  a.pending=nil;a.rotationUntil=0;c:setState(a,"Neutral",0)
  return Brawler.counterStart(c,a)
 end
 -- A strike pressed inside a counter stance (Read, Rotation) waits for the
 -- stance to pay off instead of being refused.
 if action=="Attack" and Brawler.counterStance(a) then a.counterQueued=c.now;return true,"Buffered" end
 if canFlash then
  a.flashUntil=0;a.state="Neutral";a.untilTime=c.now;a.pending=nil;pending=nil
  local gap=(a.target.root.Position-a.root.Position).Magnitude
  -- The arrival strike (Brawler.hit reads it: a chain carried through the jump).
  local function arrival(ok)
   a.flashStrike=a.attackSerial
   -- (QA 14/11, D1) a chase's arrival strike meets the body it chased, still
   -- flying away, further in than a plain press would step (Combat steers
   -- it to the body through its active frames too)
   if ok and a.pending and a.pending.kind=="Brawl" then
    local look=a.root.CFrame.LookVector
    Brawler.lunge(c,a,a.pending.spec,Vector3.new(look.X,0,look.Z),a.pending.from~=nil,3)
   end
   return ok
  end
  if action=="Heavy" then
   if a.airborne then
    local ok=Brawler.start(c,a,"Slam")
    if ok~=false then Brawler.over(c,a) end
    return arrival(ok)
   end
   return arrival(Brawler.start(c,a,"Launcher"))
  end
  if action=="Attack" then
   if a.airborne then Brawler.breakString(a,true);a.lastAirAttack=c.now;return arrival(Brawler.start(c,a,"Air1")) end
   Brawler.breakString(a,false);a.lastAttack=c.now
   -- (05/11, B1 lot 3: Minato's signature is "a mark, then an angle") At
   -- arm's length the arrival strike is his own: out of the crouch he lands
   -- in, the hips unwind and the reverse-grip blade cuts across from the new
   -- side (Flashstep.FlashStrike, on the light's timing). It hits harder and
   -- holds the body longer than a jab, for the string that follows; from
   -- behind it says so.
   if gap<=5.5 and a.fighterId=="Flashstep" then
    local to=a.root.Position-a.target.root.Position;to=Vector3.new(to.X,0,to.Z)
    local look=a.target.root.CFrame.LookVector;look=Vector3.new(look.X,0,look.Z)
    local behind=to.Magnitude>.1 and look.Magnitude>.1 and look.Unit:Dot(to.Unit)<-.2
    local ok=Brawler.start(c,a,"Light1")
    if ok and a.pending then
     local spec=table.clone(a.pending.spec)
     spec.damageScale=(spec.damageScale or 1)*1.5;spec.stun=math.max(spec.stun or .27,.42)
     a.pending.spec=spec;a.pending.fromBehind=behind
     a.attackVariant="FlashStrike"
    end
    return arrival(ok)
   end
   return arrival(Brawler.start(c,a,if gap>5.5 then "DashAttack" else "Light1"))
  end
 end
 if a.state~="Neutral" and a.state~="Guarding" and not canChain and not canDash then
  if bufferable(a) then
   -- Buffer a press made before the outcome of the committed swing, chase,
   -- dash or teleport is known: a press made a few frames early is never
   -- eaten, yet it prepares nothing. It fires when the chain opens (the swing
   -- landed cleanly), on the arrival, or, after a whiff or a block, as a fresh
   -- opener once the full recovery is over. The direction is the one it was
   -- pressed with (or pushed while it waits): Brawler.step.
   local dir,sideSign=Brawler.intent(a)
   a.buffered={action=action,at=c.now,intent={dir,sideSign},explicit=a.intentOverride~=nil,expires=bufferExpiry(a)}
   return true,"Buffered"
  end
  return false,"Committed"
 end
 if action=="Grab" then
  if a.airborne or (a.grabCooldown or 0)>c.now then return false,"Grab unavailable" end
  a.grabCooldown=c.now+1.4;return Brawler.start(c,a,"Grab")
 end
 if action=="ThrowUp" then return false,"No grab" end
 -- Running taijutsu: out of a full sprint the opening strike is the
 -- fighter's own running entry (its DashAttack: Bee's shoulder, Kimimaro's
 -- elbow, Zabuza's handle...; MoveGraphs runStrike names a kicker's flying
 -- kick) and the heavy a sliding sweep. Movement overhaul (Studio, real
 -- keys): the swing carries the run's speed and, after its recovery, hands
 -- part of it back so the run continues (the heavy pays more). Openers only:
 -- the confirmed-hit invariant is untouched.
 if not canChain and not canDash and a.state=="Neutral" and not a.airborne and a.sprinting and a.locomotion.Magnitude>28 and (action=="Attack" or action=="Heavy") then
  local runSpeed=a.locomotion.Magnitude
  local runGraph=Brawler.graph(a) or {}
  -- (User 28/10) Running in is how anyone approaches: the light out of a
  -- run is the string's first blow, carried by the run (it never ends the
  -- exchange); the fighter's running strike (a flying kick that throws the
  -- body away) is a choice, on the heavy.
  local name=if action=="Heavy" then (runGraph.runStrike or "DashAttack") else "Light1"
  if not Attacks[name] then name="FlyingKick" end
  local ok=Brawler.start(c,a,name)
  local p=a.pending
  if ok~=false and p and p.kind=="Brawl" then
   local need=runSpeed*(p.spec.travelTime or .22)*.85
   if need>p.spec.travel then p.spec.travel=need;a.travelRemaining=need end
   -- The run continues after the running strike; the light stays in the string.
   if action=="Heavy" then a.strikeCarry={dir=a.travelDirection,speed=runSpeed*.6,at=c.now} end
   Brawler.event(c,a,"RunningStrike")
  end
  return ok
 end
 local graph=Brawler.graph(a) or {}
 local routes=graph.routes or {}
 -- Inside a confirmed string: its chain window picks routes and heavy
 -- conversions; the light step alone also continues in the short grace after
 -- it (a press a moment late is still the next light, never a route).
 local alive=not a.airborne and Brawler.stringAlive(c,a,false)
 local inChain=canChain and alive
 if action=="Heavy" then
  if a.airborne then
   -- A fighter's own finisher in the same window (MoveGraphs airFinisher,
   -- Rock Lee's lotuses); Sasuke's Lion Combo below stays the default.
   if graph.airFinisher and (a.lionUntil or 0)>c.now and a.target and a.target.health>0 then return Brawler.airFinisher(c,a,graph.airFinisher) end
   -- Lion Combo: after Shadow of the Dancing Leaf, the heavy is a barrage
   -- that ends in a heel drop driving the body into the floor.
   if (a.lionUntil or 0)>c.now and a.target and a.target.health>0 then
    a.lionUntil=0
    -- The flip over the body: the heel comes down from above it.
    local b=a.target
    local look=b.root.Position-a.root.Position;look=Vector3.new(look.X,0,look.Z)
    look=if look.Magnitude>.1 then look.Unit else a.root.CFrame.LookVector
    -- (Continuity blocker) Not a teleport: the body vaults there through
    -- the barrage's startup (Combat's vault step), so the heel comes down
    -- from where the body really went.
    a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look)
    a.airborne=true
    local ok=Brawler.start(c,a,"Slam")
    -- (25/12, measured: the body he was going over still went up, and the heel came down three studs under it) over him where
    -- he is, not where he was (Combat follows `over`).
    if a.pending then a.vault={goal=b.root.Position+Vector3.new(0,2.4,0)-look*1.2,over=Vector3.new(0,2.4,0)-look*1.2,untilTime=c.now+a.pending.spec.startup,serial=a.attackSerial} end
    if a.pending then a.pending.spec.damage=17;a.pending.spec.impulse=Vector3.new(0,-90,8);a.attackVariant="LionBarrage" end
    c:cue(a,"LION COMBO",.9);Brawler.event(c,a,"LionCombo")
    return ok
   end
   -- (04/11, buttons) One air hit in, the heavy spikes him down (the route a
   -- stick pulled away picked); two or more, the plunge below.
   if (a.airCombo or 0)==1 and routes.airDown and Attacks[routes.airDown] and Brawler.stringAlive(c,a,true) then
    a.lastAirAttack=c.now
    Brawler.event(c,a,"Route")
    return Brawler.start(c,a,routes.airDown)
   end
   -- (User 28/10) The plunge ends an air string; out of a plain jump the
   -- heavy is the salto heel kick (punishable), never a safe drop.
   if (a.airCombo or 0)>=1 or c.now-(a.airStringAt or -10)<1.0 then
    local ok=Brawler.start(c,a,"Slam")
    if ok~=false then Brawler.over(c,a) end
    -- Naruto's ends with his clones driving the body down (MoveGraphs airCloneDrive).
    if ok~=false and a.pending and graph.airCloneDrive and a.target and a.target.health>0 then require(script.Parent.Legion).airDrive(c,a,a.target) end
    return ok
   end
   local move=a.def.AirHeavy or "AirFlip"
   -- (Audit 03/11, B02) From a jump's height the salto turned in the void
   -- above a standing body (15 studs over his head): high above him, it
   -- comes down on him, the heel opening over his head (the Lion Combo's arc).
   local dive=move=="AirFlip" and Brawler.airDive(c,a)
   local ok=Brawler.start(c,a,move)
   if dive and ok~=false and a.pending then
    local b=a.target
    local look=b.root.Position-a.root.Position;look=Vector3.new(look.X,0,look.Z)
    look=if look.Magnitude>.1 then look.Unit else Motor.flatLook(a)
    a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look)
    -- (25/12) level with him, an arm's length away: the salto's own leg is what comes down on him (p11_poses.py AirFlip)
    a.vault={goal=b.root.Position+Vector3.new(0,.3,0)-look*3.9,untilTime=c.now+a.pending.spec.startup,serial=a.attackSerial}
    Brawler.event(c,a,"AirDive")
   end
   return ok
  end
  if inChain and a.combo==1 and graph.heavyAfterOne then return Brawler.start(c,a,graph.heavyAfterOne) end
  -- (04/11, buttons) Three hits in, the heavy goes low: the route a stick
  -- pulled away used to pick (Brawler.buttonRoute). Past three (Lee's and
  -- Naruto's longer strings, Sasuke's cursed kick) it is the launcher again.
  if inChain and a.combo==3 and a.attackName~="Light3" and routes.down and Attacks[routes.down] then
   a.lastAttack=c.now
   Brawler.event(c,a,"Route");Brawler.event(c,a,"RouteDown")
   return Brawler.start(c,a,routes.down)
  end
  if inChain and a.combo>=2 then return Brawler.start(c,a,a.def.LauncherMove or "Launcher") end
  -- Heavy on a re-engage arrival: the prodigy's quick heavy (knee, palm),
  -- except on a body pinned to a wall, where the heavy is the wall bounce.
  if reentry and graph.heavyAfterOne and not (a.target and a.target.reaction=="WallSplat") then
   Brawler.event(c,a,"ArrivalHeavy");return Brawler.start(c,a,graph.heavyAfterOne)
  end
  return Brawler.start(c,a,a.def.HeavyMove or "Heavy")
 end
 if a.airborne then
  -- Air grammar: after a confirmed air hit the stick picks the follow-up.
  local airAlive=Brawler.stringAlive(c,a,true)
  -- Like the ground routes, an air route also takes the grace after its
  -- window: in Studio, W + a click a moment late after Air1 played Air2.
  if (canChain or a.state=="Neutral") and airAlive and (a.airCombo or 0)>=1 then
   local dir,sideSign=Brawler.intent(a)
   local route=if dir=="forward" then routes.airUp elseif dir=="back" then routes.airDown elseif dir=="side" then routes.airSide else nil
   if route then
    a.angleSide=sideSign;a.lastAirAttack=c.now
    Brawler.event(c,a,"Route");return Brawler.start(c,a,route)
   end
  end
  if not airAlive then
   Brawler.breakString(a,true)
   -- (User 28/10: "when I fight in the air it does not work": from a jump's
   -- height the first air swing passed over a body still standing below.)
   -- High above a grounded body and out of reach, the air opener is a dive:
   -- a beat held in the air, then the lunge down onto him (the wall dive's
   -- strike, Storm's jumping attack that goes to the opponent).
   if action=="Attack" and Brawler.airDive(c,a) then
    a.lastAirAttack=c.now
    Brawler.event(c,a,"AirDive")
    return Brawler.start(c,a,"WallDive")
   end
   -- An air opener reads the situation: falling onto a body below is a drop
   -- strike, not the first hit of an air string.
   local move,tag=Brawler.contextual(c,a)
   if move and tag=="drop" then
    a.lastAirAttack=c.now
    Brawler.event(c,a,"Context");Brawler.event(c,a,"Context:"..tag)
    return Brawler.start(c,a,move)
   end
  end
  a.lastAirAttack=c.now
  return Brawler.start(c,a,if (a.airCombo or 0)%2==0 then "Air1" else "Air2")
 end
 -- A successful Read (Itachi) pays off with the graph's counter on the next press.
 if action=="Attack" and graph.readCounter and (a.counterUntil or 0)>c.now and not canChain then
  return Brawler.counterStart(c,a)
 end
 -- Directional combo grammar: inside a confirmed string the stick picks the
 -- route. Toward the opponent launches, away goes low, sideways turns the
 -- angle; each fighter answers with its own move. A route also takes the
 -- grace after the window (Config.Combo.Grace), like the next light: with
 -- toward held, a press a moment late launched in Studio one time in three and
 -- played Light3 otherwise. (Heavy conversions still need the real window.)
 if action=="Attack" and (inChain or (alive and a.state=="Neutral")) then
  local dir,sideSign=Brawler.intent(a)
  local route=nil
  if dir=="forward" and a.combo>=2 then route=routes.up
  elseif dir=="back" and a.combo>=2 then route=routes.down
  elseif dir=="side" and a.combo>=2 then route=routes.side end
  if route and Attacks[route] then
   a.angleSide=sideSign;a.lastAttack=c.now
   Brawler.event(c,a,"Route");Brawler.event(c,a,if dir=="forward" then "RouteUp" elseif dir=="back" then "RouteDown" else "RouteSide")
   return Brawler.start(c,a,route)
  end
 end
 -- (EMB-002) Inside a string the wall decides when it ends: with a surface at
 -- his back, the next press is the drive that puts him into it (the string's
 -- own finisher unless the fighter declares another), not the next light.
 if action=="Attack" and inChain and (a.combo or 0)>=1 then
  local move,tag=Brawler.contextual(c,a,WALL_ONLY)
  if move then
   a.lastAttack=c.now
   Brawler.event(c,a,"Context");Brawler.event(c,a,"Context:"..tag)
   return Brawler.start(c,a,move)
  end
 end
 -- The light step follows the confirmed hits: Light1 opens, Light2 after one
 -- confirmed hit, Light3 (the string's end) after two. Out of a string (a
 -- whiff, a block, a pause, a hit taken) it is Light1 again.
 if not alive then Brawler.breakString(a,false) end
 -- Ninja Embodiment (EMB-002): out of a string (an opener, or after a whiff,
 -- a block or a hit taken), the strike is the one the body's situation calls
 -- for: from behind, from the flank, out of a run, inside arm's length, at
 -- the edge of reach. The light string is what is left when nothing does.
 if action=="Attack" and not inChain and not canDash then
  local move,tag=Brawler.contextual(c,a)
  if move then
   a.lastAttack=c.now
   Brawler.event(c,a,"Context");Brawler.event(c,a,"Context:"..tag)
   if tag=="flank" or tag=="aside" then local _,sideSign=Brawler.intent(a);a.angleSide=if sideSign~=0 then sideSign else (a.angleSide or 1) end
   local runSpeed=a.locomotion and a.locomotion.Magnitude or 0
   local ok=Brawler.start(c,a,move)
   local p=a.pending
   if tag=="away" and ok~=false and p and p.kind=="Brawl" and a.target then
    -- The step back is the move: it goes with the strike, landed or not.
    local back=a.root.Position-a.target.root.Position;back=Vector3.new(back.X,0,back.Z)
    a.hop={direction=if back.Magnitude>.1 then back.Unit else -a.root.CFrame.LookVector,remaining=1.6,speed=18}
    p.spec.travel=0;a.travelRemaining=0
   end
   if tag=="run" and ok~=false and p and p.kind=="Brawl" then
    -- Out of a run the swing carries the run (as out of a sprint, below).
    local need=runSpeed*(p.spec.travelTime or .22)*.85
    if need>p.spec.travel then p.spec.travel=need;a.travelRemaining=need end
    a.strikeCarry={dir=a.travelDirection,speed=runSpeed*.6,at=c.now}
   end
   return ok
  end
 end
 -- (Stage 6) The string's length: 4 hits (def.StringLength 5: Lee, Naruto);
 -- the last is always Light3 (it throws), the middle ones Light4, Light5.
 local index=(a.combo or 0)+1
 local length=a.def.StringLength or 4
 local name=if index>=length then "Light3" elseif index<=2 then "Light"..index else "Light"..(index+1)
 a.lastAttack=c.now
 -- Context finisher (Neji): with three chakra points closed, the third palm
 -- becomes the twin-palm thrust that throws the body away.
 if name=="Light3" and a.def.GentleFist and a.target and (a.target.tenketsuUntil or 0)>c.now and (a.target.tenketsu or 0)>=3 then
  return Brawler.start(c,a,"PalmThrust")
 end
 if canDash then
  local ok=Brawler.start(c,a,"DashAttack")
  -- Sasuke's explosive re-entry: the arrival strike lands harder.
  if reentry and style and style.dashDamage and a.pending then
   a.pending.spec.damageScale=(a.pending.spec.damageScale or 1)*style.dashDamage
  end
  return ok
 end
 return Brawler.start(c,a,name)
end
-- What a fighter's own version of a route adds on contact.
function Brawler.routePayoff(c,a,b,p)
 local graph=Brawler.graph(a)
 local kind=graph and graph.onRoute and graph.onRoute[p.name]
 if not kind or b.health<=0 then return end
 local Techniques=require(script.Parent.Techniques)
 -- A payoff a fighter's own module registered (Techniques.payoffs: Temari's updraft).
 local custom=Techniques.payoffs and Techniques.payoffs[kind]
 if custom then custom(c,a,b,p);return end
 if kind=="bodySeal" then
  -- Minato: the rising kick leaves a short seal on the body: 2 follows it up.
  local entry=Techniques.plant(c,a,b.root.Position,Vector3.yAxis,b)
  entry.expires=c.now+1.8
  c:cue(a,"SEALED • 2 TO FOLLOW UP",.8)
 elseif kind=="floorSeal" then
  -- Minato: the sweep plants a marked kunai where the opponent falls.
  local floor=Vector3.new(b.root.Position.X,c.match.origin.Y,b.root.Position.Z)
  Techniques.plant(c,a,floor,Vector3.yAxis)
 elseif kind=="coverBlades" then
  -- Itachi: two shuriken follow the body up, keeping it in the air.
  c:schedule(c.now+.2,function()
   if a.health<=0 or b.health<=0 or c.match.phase~="Duel" then return end
   c:beginThrow(a,{kind="Shuriken",release=.06,count=2,interval=.08,fire=function(index,target)
    local spread=a.root.CFrame.RightVector*(if index==1 then -.6 else .6)
    c:projectile(a,target+spread,92,30,1.5,"shuriken")
   end})
  end)
 elseif kind=="shadowLeaf" then
  -- Sasuke: Shadow of the Dancing Leaf. He shoots up after the rising body
  -- (a free chase); a heavy up there is the Lion Combo.
  a.lionUntil=c.now+2.1
  c:schedule(c.now+.12,function()
   if a.health<=0 or b.health<=0 or c.match.phase~="Duel" or not (b.reaction=="Launched" or b.reaction=="Juggled") then return end
   a.chakra+=Config.PursuitCost
   local from=a.root.Position
   if c:request(a,"Pursuit") then
    -- The shadow sticks to the rising body up to its apex, then hangs there.
    a.untilTime=c.now+.5;a.shadowUntil=a.untilTime;a.airHold=c.now+1.1
    c:pushImpact(from,"afterimage",false,{owner=a.id,fighter=a.fighterId})
    c:cue(a,"SHADOW OF THE DANCING LEAF • HEAVY = "..(if graph.airFinisher then graph.airFinisher.cue else "LION COMBO"),1)
    Brawler.event(c,a,"ShadowLeaf")
   else a.chakra-=Config.PursuitCost end
  end)
 elseif kind=="tenketsu" then
  -- Neji: the low route strikes a second chakra point.
  Brawler.gentleFist(c,a,b,false)
 elseif kind=="echo" then
  -- Itachi (skill build Feint Echo): the feint step's afterimage stays as a
  -- genjutsu decoy; a swing at it is caught (Combat: MirageCatch on a whiff).
  if b.def.Byakugan then c:cue(b,"BYAKUGAN • SEES THROUGH",.8);return end
  b.illusionUntil=c.now+1.2
  b.decoyPosition=c:clamp(a.stepFrom or a.root.Position)
  c:effect("Echo",b.decoyPosition,a.color,Vector3.new(2,5,1),1.2)
  c:pushImpact(a.root.Position,"mirage",false,{owner=a.id,fighter=a.fighterId,to=b.decoyPosition})
  c:cue(a,"ECHO LEFT",.8);c:cue(b,"MIRAGE • TRUST THE BODY",1.2)
 elseif Brawler.payoffs[kind] then
  Brawler.payoffs[kind](c,a,b,p)
 end
end
-- A fighter's own air finisher after the Shadow of the Dancing Leaf
-- (MoveGraphs[...].airFinisher, read by the heavy in its window; Sasuke keeps
-- the Lion Combo). Like the Lion Combo the body is put above the target and the
-- slam drives both down; the descriptor says what it is (name: the client clip
-- and attackVariant, cue, event, damage, impulse, reaction, stun) and what it
-- costs: healthCost from the attacker's own health, never to a KO and refused
-- at or under minHealth (then `fallback`), free in its `awakened` form.
function Brawler.airFinisher(c,a,f)
 a.lionUntil=0
 local b=a.target
 local use,cost=f,f.healthCost or 0
 if f.awakened and (a.awakenUntil or 0)>c.now then use,cost=f.awakened,0
 elseif cost>0 and a.health<=math.max(f.minHealth or 0,cost+1) then use,cost=f.fallback or {},0 end
 local look=b.root.Position-a.root.Position;look=Vector3.new(look.X,0,look.Z)
 look=if look.Magnitude>.1 then look.Unit else a.root.CFrame.LookVector
 -- Beside the body, a little above, more than a body width away and facing
 -- along the line (the dive is head first): put over its head, or turned
 -- toward it, the two bodies interpenetrated all the way down (seen in Studio).
 local side=look:Cross(Vector3.yAxis)
 -- (Continuity blocker) It vaults there through the startup (Combat's vault
 -- step), not a relocation.
 -- (25/12) The kit that takes the body down in his arms goes to it instead (Brawler.takeHold).
 a.finisher=use.name
 local hold=Brawler.carry(a)
 local goal=b.root.Position+(if hold then Vector3.new(0,.15,0)-look*(hold.grip+.2) else Vector3.new(0,1.8,0)+side*3)
 a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look)
 a.airborne=true
 local ok=Brawler.start(c,a,"Slam")
 local p=a.pending
 if not p then a.finisher=nil end
 if p then a.vault={goal=goal,over=goal-b.root.Position,untilTime=c.now+p.spec.startup,serial=a.attackSerial,hold=hold~=nil or nil} end
 if p then
  if use.damage then p.spec.damage=use.damage end
  if use.impulse then p.spec.impulse=use.impulse end
  if use.reaction then p.spec.reaction=use.reaction;p.spec.feedback=use.reaction end
  if use.stun then p.spec.stun=use.stun end
  a.attackVariant=use.name;a.finisher=nil
  -- (21/11, DEC-045) The top of Lee's tree (SkillTrees LotusEntry): the
  -- Lotus drives the body in so it bounces, and he comes back feet first on
  -- the bounce (the ground bounce below calls Brawler.lotusEntry).
  if a.def.LotusEntry and use.name=="PrimaryLotus" then
   p.spec.reaction="Spiked";p.spec.feedback="Spiked"
   a.lotusEntry={target=b,serial=a.attackSerial,untilT=c.now+2.5}
  end
 end
 if cost>0 then a.health=math.max(1,a.health-cost);a.hum.Health=math.max(1,a.health) end
 c:cue(a,use.cue or "AIR FINISHER",.9);Brawler.event(c,a,use.event or "AirFinisher")
 return ok
end
-- The Lotus into the Dynamic Entry (Lee's transformation): the bounced body
-- is met feet first, the flying kick under the ANIMATEUR's Leaf.LotusEntry.
function Brawler.lotusEntry(c,a,b)
 local entry=a.lotusEntry
 a.lotusEntry=nil
 if not entry or entry.target~=b or c.now>entry.untilT then return false end
 if a.health<=0 or b.health<=0 or c.match.phase~="Duel" or a.reaction or a.state=="Stunned" or a.state=="Defeated" then return false end
 Bangla.close(a.pending);a.pending=nil;a.attackName=nil;a.chainOpen=false;a.state="Neutral";a.untilTime=c.now;a.evade=nil
 local look=b.root.Position-a.root.Position;look=Vector3.new(look.X,0,look.Z)
 if look.Magnitude>.1 then a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+look.Unit) end
 local ok=Brawler.start(c,a,"FlyingKick")
 if a.pending then a.attackVariant="LotusEntry" end
 c:cue(a,"LOTUS • DYNAMIC ENTRY",.8);Brawler.event(c,a,"LotusEntry")
 return ok
end
-- The weight of a contact (Combat.Hitstop). By name for the shared grammar,
-- and by what the strike is (Attacks kind / reaction) for a fighter's own
-- routes and heavies (QA-004 M6): a cleaver brought down, a lariat or a
-- launcher of the roster weighed nothing before (every unnamed move was a
-- light, no stop at all).
function Brawler.stopStyle(p)
 local spec=p.spec or {}
 if p.name=="Slam" or spec.kind=="slam" or spec.kind=="spike" then return "slam" end
 if p.name=="Launcher" or p.name=="ThrowUp" or spec.kind=="launch" then return "launcher" end
 if p.name=="Heavy" or p.name=="Throw" or p.name=="Light3" or spec.kind=="heavy" or spec.reaction=="Knockdown" then return "finisher" end
 if spec.air then return "air" end
 return "light"
end
-- Surfaces a flying body can be slammed into: the stadium wall, the field
-- trees and the boulders.
-- (Server/Perception owns the rule: a broken one is a stump or a mound now.)
-- A flying body meets a prop (a crate, a post, a lantern): the whole body,
-- not only its root's line (Studio: a thrown body crossed a crate shoulders
-- first, through it). A box round the trunk and legs, ahead by this frame's
-- travel; returns a raycast-like hit on the prop.
function Brawler.propContact(c,a,velocity)
 local flat=Vector3.new(velocity.X,0,velocity.Z)
 if flat.Magnitude<8 then return nil end
 local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={a.model,c.match.effects};DuelQuery.apply(params)
 local centre=a.root.Position-Vector3.new(0,1,0)+flat.Unit*1.2
 for _,part in workspace:GetPartBoundsInBox(CFrame.lookAt(centre,centre+flat),Vector3.new(2.4,4,2.6),params) do
  if part.GetAttribute and part:GetAttribute("WorldBreakable") and part:GetAttribute("WorldState")~="Broken" then
   local toward=Vector3.new(part.Position.X-a.root.Position.X,0,part.Position.Z-a.root.Position.Z)
   local normal=if toward.Magnitude>.05 then -toward.Unit else -flat.Unit
   return {Instance=part,Position=part.Position+normal*math.min(part.Size.X,part.Size.Z)*.5,Normal=normal,Material=part.Material}
  end
 end
 return nil
end
function Brawler.splatSurface(part)
 return Perception.surface(part)
end
-- Wall splat: a body carried into a wall hard enough sticks to it for a
-- moment. The attacker chooses: pursue (E), pin it with lighter hits or
-- blades, bounce it back out with a heavy blow, or reset. The defender can
-- tech off the wall on the impact (Q), spend a substitution, or take it.
function Brawler.splat(c,a,hit)
 local tune=Config.Wall
 local normal=Vector3.new(hit.Normal.X,0,hit.Normal.Z)
 normal=if normal.Magnitude>.05 then normal.Unit else -a.root.CFrame.LookVector
 a.reaction="WallSplat";a.reactionUntil=c.now+tune.SplatTime;a.splatAt=c.now;a.splatNormal=normal;a.splatPart=hit.Instance
 a.wallSplats=(a.wallSplats or 0)+1
 a.reactionVelocity=Vector3.zero;a.groundPose="Splat";a.invulnerableUntil=c.now
 a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+normal)
 a.hitstopUntil=math.max(a.hitstopUntil or 0,c.now+.07)
 Brawler.event(c,a,"WallSplat")
 local source=a.reactionSource
 -- `cause`/`by`: the blow that drove the body into the wall (a Vacuum Palm
 -- reads as Neji's air pressure on the stone, not a generic wall hit).
 c:pushImpact(hit.Position,"wall",true,{normal=normal,owner=a.id,cause=a.reactionCause,by=source and source.fighterId})
 if source and source.health>0 then
  c.damageTag="wall";c:damage(source,a,tune.SplatDamage,false,false);c.damageTag=nil
  if c.match.phase~="Duel" then return end
  a.reaction="WallSplat";a.state="Neutral";a.untilTime=c.now
  source.pursuitUntil=math.max(source.pursuitUntil or 0,c.now+.8)
  Brawler.event(c,source,"WallConvert")
  c:cue(source,"WALL SPLAT • E PURSUE • HEAVY BOUNCE",.8)
 end
 c:cue(a,"WALL SPLAT • Q ON IMPACT TO TECH",.6)
end
-- (18/12, the CM's pilot « WATCH THE WALL »: the breach opened but « Naruto
-- reste collé au mur ») A body thrown into a house fast enough goes into the
-- hole it opened: the hole grows to its size, the body sinks Depth studs into
-- the wall (its root no longer collides there), the splat's damage and pin
-- apply, and when the pin ends it falls out in front (Brawler.unembed).
-- Knocked out, it stays in the wall: the duel's last image.
function Brawler.through(c,a,hit,hole)
 local T=Config.Wall.Through
 local normal=Vector3.new(hit.Normal.X,0,hit.Normal.Z)
 if normal.Magnitude<.05 then return false end
 normal=normal.Unit
 WorldReaction.widen(c,hole,T.Hole,-normal)
 local face=Vector3.new(hit.Position.X,a.root.Position.Y,hit.Position.Z)
 local inside=face-normal*T.Depth
 a.embedded={normal=normal,at=inside,out=face+normal*T.Out,part=hit.Instance,collide=a.root.CanCollide,anchored=a.root.Anchored,since=c.now}
 -- (18/12, Studio: the house is one solid block; the physics pushed the body
 -- back out to its face and down to the floor) held by hand in the hole:
 -- the root does not collide and is anchored until it comes out
 pcall(function() a.root.CanCollide=false;a.root.Anchored=true end)
 Brawler.splat(c,a,hit)
 a.root.CFrame=CFrame.lookAt(inside,inside+normal)
 a.root.AssemblyLinearVelocity=Vector3.zero
 a.reactionVelocity=Vector3.zero
 if a.reaction=="WallSplat" then a.reactionUntil=c.now+T.Hold end
 Brawler.event(c,a,"ThroughWall")
 if a.reactionSource then Brawler.event(c,a.reactionSource,"WorldBreak") end
 return true
end
-- Out of the wall: the root collides again; `drop` (alive, the pin over)
-- sets the body down in front of the hole, falling to the floor.
function Brawler.unembed(c,a,drop)
 local e=a.embedded
 if not e then return end
 a.embedded=nil
 pcall(function() a.root.CanCollide=e.collide~=false;a.root.Anchored=e.anchored==true end)
 if drop then
  a.root.CFrame=CFrame.lookAt(e.out,e.out+e.normal)
  a.root.AssemblyLinearVelocity=Vector3.zero
  a.airborne=true
  a.reaction="Knockdown";a.groundPose="Knockdown";a.reactionUntil=c.now+.7;a.invulnerableUntil=c.now+.95
  a.reactionVelocity=e.normal*6+Vector3.new(0,-4,0)
  Brawler.event(c,a,"OutOfWall")
 end
end
-- Wall Palm (skill build): the nearest wall the body can be driven into, within
-- steer.Range and a cone of +-acos(steer.Cone) around the attacker's facing.
-- Returns the flat direction toward it, or nil (the strike keeps its own line).
function Brawler.wallAim(c,a,b,steer)
 local look=a.root.CFrame.LookVector*Vector3.new(1,0,1)
 if look.Magnitude<.05 then return nil end
 look=look.Unit
 local half=math.acos(math.clamp(steer.Cone,-1,1))
 local params=c:rayParams(true)
 local best,bestDistance
 for k=-2,2 do
  local dir=CFrame.fromAxisAngle(Vector3.yAxis,half*k/2):VectorToWorldSpace(look)
  local hit=workspace:Raycast(b.root.Position,dir*steer.Range,params)
  if hit and math.abs(hit.Normal.Y)<.3 and Brawler.splatSurface(hit.Instance) and (not bestDistance or hit.Distance<bestDistance) then
   best,bestDistance=dir,hit.Distance
  end
 end
 if best then c:cue(a,"WALL READ",.6);Brawler.event(c,a,"WallSteer") end
 return best
end
-- Keep a splatted body on the wall a little longer (lighter hits, blades).
function Brawler.pin(c,b,duration,source)
 if b.reaction~="WallSplat" or (b.splatPins or 0)>=Config.Wall.PinMax then return false end
 b.splatPins=(b.splatPins or 0)+1
 b.reactionUntil=math.max(b.reactionUntil,c.now+duration)
 b.reactionVelocity=Vector3.zero
 c:pushImpact(b.root.Position,"pin",false,{owner=source and source.id,normal=b.splatNormal})
 if source then c:cue(source,"WALL PIN",.5) end
 return true
end
-- Hits on a pinned body: a heavy blow (heavy, launcher, Rasengan, dive) bounces
-- it off the wall back into the open for a fresh air phase; lighter hits pin
-- it for a short extension. Both are limited, so a wall is a phase, not a trap.
function Brawler.wallFollow(c,a,b,p)
 -- graph.wallBounce (skill build Trigram Rebound): extra moves that bounce too.
 local bounce=(Brawler.graph(a) or {}).wallBounce
 local heavy=p.name=="Heavy" or p.name=="Launcher" or p.name=="Slam" or p.name=="WallDive" or p.rasengan==true or (bounce~=nil and bounce[p.name]==true)
 if heavy and not b.wallBounced then
  b.wallBounced=true
  local out=b.splatNormal or -a.root.CFrame.LookVector
  Brawler.react(c,b,"Launched",out*24+Vector3.new(0,46,0),1.05,a)
  b.hitstopUntil=math.max(b.hitstopUntil or 0,c.now+.07);a.hitstopUntil=math.max(a.hitstopUntil or 0,c.now+.04)
  a.pursuitUntil=c.now+1.1
  c:pushImpact(b.root.Position-out*1.2,"wallbounce",true,{normal=out,owner=b.id})
  Brawler.event(c,a,"WallBounce");c:cue(a,"WALL BOUNCE • E TO PURSUE",.9)
  return true
 end
 if not heavy and Brawler.pin(c,b,Config.Wall.PinTime,a) then Brawler.event(c,a,"WallPin");return true end
 return false
end
-- Clash: both strikes became active together, facing, in reach. Neither
-- lands; both fighters are pushed apart into a fresh close-range neutral.
function Brawler.clash(c,a,p)
 local b=a.target
 local q=b and b.pending
 -- (A strike another body carries out, Bodies.bind, never meets a blow thrown at its owner.)
 if not q or q.kind~="Brawl" or q.from or (b.state~="Active" and b.state~="Startup") or b.target~=a or b.hitConfirmed or a.hitConfirmed then return false end
 if q.name=="Grab" or q.name=="Throw" or q.name=="ThrowUp" then return false end
 -- Simultaneous means the two active frames start within the clash window
 -- (the other swing may be a frame or two from becoming active).
 local other=if b.state=="Active" then (b.activeAt or 10) else b.untilTime
 -- (06/11, Studio) Rasengan into Chidori: two held jutsu thrown at each other
 -- meet even when their active frames do not start in the same instant (the
 -- 0.07 s window of two punches never came up in a real exchange).
 local jutsu=require(script.Parent.Interactions).jutsuPair(p,q)
 if math.abs((a.activeAt or -10)-other)>(if jutsu then Config.Clash.JutsuWindow or .35 else Config.Clash.Window) then return false end
 local delta=b.root.Position-a.root.Position
 local flat=Vector3.new(delta.X,0,delta.Z)
 if flat.Magnitude<.1 or delta.Magnitude>math.max(p.spec.range or 6,q.spec.range or 6)+1.5 then return false end
 if a.root.CFrame.LookVector:Dot(flat.Unit)<.4 or b.root.CFrame.LookVector:Dot(-flat.Unit)<.4 then return false end
 for _,x in {a,b} do
  -- (07/11, Studio: "CHIDORI MISSED • PUNISH" after a clash) a strike that
  -- met the other one did not miss.
  x.clashedAt=c.now
  Bangla.close(x.pending);x.pending=nil;x.attackName=nil;x.chainOpen=false;x.buffered=nil;x.travelRemaining=0
  -- Neither strike landed: both strings start over.
  Brawler.resetStrings(x)
  x.state="Recovery";x.untilTime=c.now+.24;x.recoveryCancelAt=c.now+.12
  x.hitstopUntil=math.max(x.hitstopUntil or 0,c.now+.08)
 end
 -- (Stage 6) Rasengan into Chidori: the two jutsu explode (Interactions).
 if require(script.Parent.Interactions).jutsuClash(c,a,b,p,q) then
  Brawler.event(c,a,"JutsuClash");Brawler.event(c,b,"JutsuClash")
  return true
 end
 a.hop={direction=-flat.Unit,remaining=Config.Clash.Push,speed=30}
 b.hop={direction=flat.Unit,remaining=Config.Clash.Push,speed=30}
 c:pushImpact(a.root.Position:Lerp(b.root.Position,.5),"clash",true,{direction=flat.Unit})
 Brawler.event(c,a,"Clash");Brawler.event(c,b,"Clash")
 c:cue(a,"CLASH",.6);c:cue(b,"CLASH",.6)
 return true
end
-- Neji's Gentle Fist: palms reach the chakra network. Every palm drains
-- chakra, even through a guard; a clean one closes a chakra point, which slows
-- the victim's chakra recovery for a few seconds (stacks up to four). Each
-- closed point is a real place on the body: the snapshot lists them
-- (tenketsuPoints) and the client lights them, so the network is seen closing.
-- Which point closes follows where the palm landed (the strike's zone).
local TENKETSU_ORDER={
 head={"throat","leftShoulder","rightShoulder","heart","solar","navel","leftHip","rightHip"},
 chin={"throat","heart","leftShoulder","rightShoulder","solar","navel","leftHip","rightHip"},
 body={"heart","solar","navel","leftShoulder","rightShoulder","throat","leftHip","rightHip"},
 legs={"navel","leftHip","rightHip","solar","heart","throat","leftShoulder","rightShoulder"},
}
Brawler.TENKETSU_ORDER=TENKETSU_ORDER
-- Close one point on b; nil when every point is already closed (the palm then
-- only keeps them closed longer).
function Brawler.closePoint(c,a,b,zone)
 local g=a.def.GentleFist
 if (b.tenketsuUntil or 0)<=c.now then b.tenketsu=0;b.tenketsuPoints={} end
 b.tenketsuPoints=b.tenketsuPoints or {}
 b.tenketsuUntil=c.now+g.Duration;b.tenketsuCut=g.RegenCut
 if #b.tenketsuPoints>=g.MaxPoints then b.tenketsu=#b.tenketsuPoints;return nil end
 local closed={}
 for _,id in b.tenketsuPoints do closed[id]=true end
 local point
 for _,id in TENKETSU_ORDER[zone or "body"] or TENKETSU_ORDER.body do if not closed[id] then point=id;break end end
 if not point then return nil end
 table.insert(b.tenketsuPoints,point)
 b.tenketsu=#b.tenketsuPoints
 local severe=b.tenketsu>=g.MaxPoints
 c:pushImpact(b.root.Position,"tenketsu",false,{owner=a.id,fighter=a.fighterId,victim=b.id,point=point,count=b.tenketsu,severe=severe})
 Brawler.event(c,a,"PointClosed")
 if severe then c:cue(b,"CHAKRA NETWORK SEALED",1);Brawler.event(c,a,"Severed") end
 return point
end
-- Every point at once (the last of the Sixty-Four Palms).
function Brawler.sealPoints(c,a,b)
 for _=1,a.def.GentleFist.MaxPoints do if not Brawler.closePoint(c,a,b,"body") then break end end
end
-- The contact entry Combat:damage pushed for a blow on `b` this very frame
-- (a hit, a block), so the blow can say what it was. nil when there is none.
local CONTACT={light=true,palm=true,finisher=true,launcher=true,slam=true,block=true}
function Brawler.contactImpact(c,b)
 local feed=c.impacts or {}
 for i=#feed,1,-1 do
  local entry=feed[i]
  if entry.at~=c.now then return nil end
  if CONTACT[entry.style] and (entry.position-b.root.Position).Magnitude<2.4 then return entry end -- (contact point, not the chest centre)
 end
 return nil
end
-- What a landed (or blocked) strike was, written on its contact: the move, its
-- variant (Rasengan, a counter...), who threw it and at whom. Each fighter's
-- client identity layer draws its own blows from it.
function Brawler.tagContact(c,a,b,p)
 local entry=Brawler.contactImpact(c,b)
 if not entry then return nil end
 entry.move=p.name;entry.variant=a.attackVariant;entry.owner=a.id;entry.fighter=a.fighterId;entry.victim=b.id
 return entry
end
-- How much of its chakra recovery a body keeps under closed points (1: all).
-- Combat regenerates with it, the snapshot shows it on the chakra bar.
function Brawler.tenketsuRegen(a,now)
 if (a.tenketsuUntil or 0)<=now then return 1 end
 return math.max(.2,1-(a.tenketsuCut or .15)*(a.tenketsu or 0))
end
-- `zone`: where the palm landed (defaults to the body's last hit zone);
-- `palm`: a melee contact whose generic hit feedback becomes the palm's.
function Brawler.gentleFist(c,a,b,guarded,zone,palm)
 local g=a.def.GentleFist
 local tune=a.def.Awakening
 local awake=(a.awakenUntil or 0)>c.now and tune
 local boost=if awake then (tune.Drain or 1) else 1
 -- Skill build (Full Field Points): awakened, the palms reach the points
 -- through a guard (full drain and a closed point).
 local through=guarded and awake and tune.GuardPoints==true
 if through then c:cue(a,"FULL FIELD • THROUGH THE GUARD",.5) end
 local drained=(if guarded and not through then g.GuardDrain else g.Drain)*boost
 b.chakra=math.max(0,b.chakra-drained)
 -- The palm's own contact: even a blocked one shows the chakra it drained.
 local entry=if palm then Brawler.contactImpact(c,b) else nil
 if entry then entry.owner=a.id;entry.drain=drained end
 if guarded and not through then return end
 -- The contact reads as a palm on the network, not a punch: the generic light
 -- hit this blow pushed takes the palm's feedback (sound, flash, camera).
 if entry and entry.style=="light" then entry.style="palm" end
 zone=zone or b.hitZone or "body"
 -- Byakugan Full Field: he sees the whole network, a clean palm closes two.
 -- The palm lands on the (first) point it closes: the client strikes there.
 for _=1,(if awake and tune.Points and not guarded then tune.Points else 1) do
  local point=Brawler.closePoint(c,a,b,zone)
  if entry and point and not entry.point then entry.point=point end
 end
 -- Full Field: a palm that breaks a jutsu being moulded cuts the flow itself.
 if awake and tune.ChannelCut and b.interruptedAt==c.now then
  b.sealedUntil=math.max(b.sealedUntil or 0,c.now+tune.ChannelCut)
  c:cue(a,"BYAKUGAN • CHAKRA FLOW CUT",.8);c:cue(b,"CHAKRA FLOW SEALED • NO JUTSU",.9)
  Brawler.event(c,a,"FlowCut")
 end
end
-- Counter stances (Itachi's Read, Neji's Rotation): a strike pressed while the
-- stance holds is kept and fires the moment the stance reads or repels.
function Brawler.counterStance(a)
 local p=a.pending
 return (a.state=="TechniqueChannel" or a.state=="TechniqueActive") and p~=nil and p.kind=="Technique" and (p.spec.Id=="Read" or p.spec.Id=="Rotation")
end
-- The graph's counter (CounterPalm, PalmThrust...) out of a read, a repel or a
-- caught genjutsu. With a reach (a caught image, a repelled body) it glides the
-- distance to the body instead of swinging at the air.
function Brawler.counterStart(c,a)
 local graph=Brawler.graph(a) or {}
 if not graph.readCounter or not a.target then return false end
 a.counterUntil=0;a.counterQueued=nil
 local reach=a.counterReach;a.counterReach=nil
 -- The counter opens a fresh string (combo model: hits, not presses).
 Brawler.breakString(a,false)
 local ok=Brawler.start(c,a,graph.readCounter)
 local p=a.pending
 if ok and p and reach and reach.expires>c.now then
  local d=a.target.root.Position-a.root.Position
  local need=math.clamp(Vector3.new(d.X,0,d.Z).Magnitude-(p.spec.contact or 3.6),0,reach.max)
  if need>p.spec.travel then p.spec.travel=need;a.travelRemaining=need end
  a.attackVariant=reach.variant
 end
 Brawler.event(c,a,"Counter")
 return ok
end
function Brawler.hit(c,a,p)
 local b=a.target;local spec=p.spec
 if p.name=="Throw" or p.name=="ThrowUp" then
  b=a.grabVictim
  if not b or b.health<=0 then return false end
  Brawler.releaseGrab(a)
  local look=a.root.CFrame.LookVector*Vector3.new(1,0,1)
  local direction=if a.move.Magnitude>.2 then a.move.Unit else a.root.CFrame.LookVector
  -- The held body is in front: a throw behind sent it through the thrower
  -- (free fights: Neji's back throw left Hinata 0.46 studs inside him). A
  -- stick pushed back throws to that side instead.
  if look.Magnitude>.1 then
   look=look.Unit
   local flat=Vector3.new(direction.X,0,direction.Z)
   if flat.Magnitude>.1 and flat.Unit:Dot(look)<0 then
    local side=flat-look*flat:Dot(look)
    direction=if side.Magnitude>.1 then side.Unit else look
   end
  end
  a.root.CFrame=CFrame.lookAt(a.root.Position,a.root.Position+direction)
 end
 local success,guarded,protected
 -- A strike carried by a body (Bodies.bind) that was dispelled on the way misses.
 if p.lost then return false end
 if p.name~="Throw" and p.name~="ThrowUp" then
	-- An enemy body in the swing takes it first and puffs away (Bodies.strike).
	if Bodies.strike(c,a,p) then return true end
	-- Two strikes meeting in the same instant cancel out (a carried strike's
	-- body is not its owner's).
	if p.name~="Grab" and not p.from and Brawler.clash(c,a,p) then return false end
	if p.spec.chainTool and not p.chainToolFired then
		p.chainToolFired=true;c:projectile(a,b.root.Position,88,11,2,"needle");Brawler.event(c,a,"ChainTool")
	end
  -- Grab has no donor damage action; donor contact volume still validates it.
  if p.name=="Grab" then
   if not c:targetValid(a,b,spec.range,Config.Contact.Facing) then return false end
   local donor=p.donor
   donor.hitbox.CFrame=a.root.CFrame*CFrame.new(0,0,-(spec.offset or 2))
   if spec.depth then donor.hitbox.Size=Vector3.new(5,5,spec.depth) end
   local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={b.model}
   if #workspace:GetPartBoundsInBox(donor.hitbox.CFrame,donor.hitbox.Size,params)==0 then return false end
  else
   -- (25/12) taken in his arms: this contact does a share of it, the floor the rest (Brawler.crash)
   local k=p.name=="Slam" and b.airborne and Brawler.carry(a)
   if k then p.whole=p.whole or p.spec.damage or 0;p.spec.damage=p.whole*k.first;p.rest=p.whole*(1-k.first) end
   success,guarded,protected=Bangla.tryHit(c,a,p)
   if not success then return false end
  end
 end
 if p.name=="Grab" then
  if b.invulnerableUntil>c.now or b.grabbedBy or b.reaction=="Wakeup" then return false end
  Brawler.releaseGrab(b);b.pending=nil;b.state="Neutral";b.guardHeld=false
  b.lastHurt=c.now; b.reaction="Grabbed";b.reactionUntil=c.now+.8;b.grabbedBy=a;a.grabVictim=b;b.grabbedAt=c.now
  a.grabUntil=c.now+.8;a.grabHold=spec.hold
  -- (26/12, « tout ce qui peut intervenir dans un duel ») and which hold it is: each kit has its own (Client/AuthoredJutsu49)
  b.hitMove=Brawler.moveName(a,"Grab");b.hitZone=spec.zone;b.hitKind=spec.kind
  Brawler.event(c,a,"GrabHit");return true
 end
 if p.name=="Throw" or p.name=="ThrowUp" then
  c.damageTag=p.name;success=c:damage(a,b,spec.damage*(a.def.CombatDamage or 1),false,true);c.damageTag=nil
 end
 -- What landed (or was blocked), written on its contact for the client.
 local contact=if success then Brawler.tagContact(c,a,b,p) else nil
 if not success or b.health<=0 then return success end
 if protected then return true end
 if p.chakraFlow then require(script.Parent.ChakraFlow).hit(c,a,b,p,guarded) end
 -- (21/11, DEC-045) the end of the basic string carries the ninja's nature
 -- (NinjaArts: burn, paralysis, cracked guard, slow; Wind pushes further below).
 local nature=if p.name=="Light3" then NinjaArts.hit(c,a,b,"blade",true,guarded,spec.stun or 0) else nil
 if b.health<=0 or c.match.phase~="Duel" then return true end
 if a.def.GentleFist then Brawler.gentleFist(c,a,b,guarded,p.spec.zone,true) end
 -- Flying Thunder God: the arrival strike lands on a body still inside the
 -- combo that led to the teleport. The chain went on through the relocation.
 if contact and not guarded and a.flashStrike==a.attackSerial and (b.comboHits or 0)>=2 then
  contact.arrival=true
  c:cue(a,"FLYING THUNDER GOD • THE CHAIN GOES ON",.8)
  Brawler.event(c,a,"FlashChain")
 elseif contact and not guarded and a.flashStrike==a.attackSerial and p.fromBehind then
  c:cue(a,"FLYING THUNDER GOD • FROM BEHIND",.8)
  Brawler.event(c,a,"FlashBehind")
 end
 if p.flow and not guarded and b.health>0 then
  a.flowStreak=(a.flowStreak or 0)+1
  b.hitstopUntil=math.max(b.hitstopUntil or 0,c.now+Config.Flow.Stop)
  c:pushImpact(b.root.Position,"flow",false,{owner=a.id,fighter=a.fighterId,count=a.flowStreak})
  c:cue(a,if a.flowStreak>1 then "FLOW ×"..a.flowStreak else "FLOW",.6)
  Brawler.event(c,a,"Flow")
 end
 if guarded then
  a.hitBlocked=true
  b.riposteUntil=c.now+.34
	 c:applyHitstop(a,b,"block",false)
  Brawler.event(c,b,"GuardHit")
  if p.name=="Heavy" or p.name=="Slam" then b.chakra=math.max(0,b.chakra-25) end
  if b.chakra<=0 then Brawler.react(c,b,"GuardStun",Vector3.zero,.6);b.guardHeld=false
	else
		b.guardImpact=c.now+.18
		local push=if p.name=="Heavy" or p.name=="Slam" or p.name=="Light3" then 1.15 else .42
		-- Skidded over a few frames (Combat step), not moved in one.
		b.guardSlide={dir=Motor.flatLook(a),remaining=push,speed=push*12}
	end
  return true
 end
 -- (A carried strike drives the body away from its carrier: a clone's kick
 -- from behind sends it toward Naruto.)
 -- (QA 14/11, D7: Sasuke struck by a Kakashi running past, then pulled
 -- toward him) The body goes away from the blow, from where it came to the
 -- body: along the striker's facing only while that faces the body.
 -- A throw keeps the direction the stick gave it.
 local frame=p.from or a.root.CFrame
 local forward=frame.LookVector
 local away=b.root.Position-frame.Position;away=Vector3.new(away.X,0,away.Z)
 if away.Magnitude>.2 and p.name~="Throw" and p.name~="ThrowUp" then
  local look=Vector3.new(forward.X,0,forward.Z)
  forward=if look.Magnitude>.1 and look.Unit:Dot(away.Unit)>.7 then look.Unit else away.Unit
 end
 -- Skill build (Wall Palm): the knockback of the listed moves aims at a wall
 -- in reach in front of the attacker, when there is one.
 local steer=a.def.WallSteer
 if steer and steer.Moves[p.name] then forward=Brawler.wallAim(c,a,b,steer) or forward end
 -- A lateral strike (Attacks lateral: Temari's pirouette) throws the body to
 -- the side the stick asked for instead of straight away.
 if spec.lateral then forward=a.root.CFrame.RightVector*(if (a.angleSide or 0)~=0 then a.angleSide else 1) end
 local impulse=forward*spec.impulse.Z+Vector3.yAxis*spec.impulse.Y
 if nature=="Wind" then impulse=NinjaArts.gust(a,impulse) end
 -- What the body took: the client answers a head snap, a fold, a swept base.
 b.hitZone=spec.zone;b.hitKind=spec.kind;b.hitTwist=(spec.side or 1)*(if (a.angleSide or 0)~=0 and spec.orbit then a.angleSide else 1)
 -- (25/12) and which blow it was: each light blow of a kit has its own answer (Client/AuthoredJutsu47).
 b.hitMove=Brawler.moveName(a,p.name)
 -- A strike that backs off as it lands (Attacks retreat, studs: Madara's heel
 -- with the blade held across, Hiruzen's heel with the point covering).
 if spec.retreat then
  local away=a.root.Position-b.root.Position;away=Vector3.new(away.X,0,away.Z)
  a.hop={direction=if away.Magnitude>.1 then away.Unit else -a.root.CFrame.LookVector,remaining=spec.retreat,speed=26}
 end
 Brawler.routePayoff(c,a,b,p)
 -- Awakening rules on a landed strike (Techniques.awakenedHit/awakenedReact).
 local Techniques=require(script.Parent.Techniques)
 Techniques.awakenedHit(c,a,b,p)
 -- Move-specific weight: a light jab must not stop the fight, a slam must land hard.
 c:applyHitstop(a,b,Brawler.stopStyle(p),false)
 if b.reaction=="WallSplat" and Brawler.wallFollow(c,a,b,p) then Brawler.event(c,a,"Hit");return true end
 -- Super armour (Families Heavy buff): a plain hit-stun strike does not stop him.
 local Families=require(script.Parent.Families)
 if not (spec.reaction=="HitStun" and Families.withstands(b,c.now,false,spec.damage or 0)) then
  if p.rest and b.airborne then Brawler.takeHold(c,a,b,p,impulse)
  else Brawler.react(c,b,spec.reaction,impulse,spec.stun,a,a.attackVariant or p.name) end
 end
 Techniques.awakenedReact(c,a,b,p)
 -- A family strike (Families Strike/Teleport) adds its contact fields; so
 -- does a fighter's own strike that declares them (Attacks `riders`).
 if p.family or p.spec.riders then Families.strikeHit(c,a,b,p,false) end
 -- A combo that runs too long drops the body out of it (with wake-up cover).
 -- Ninja Embodiment (EMB-003): an air string is a few blows, not a stay up
 -- there (free fights: four seconds and ten hits at 24 studs). Past
 -- Config.Agency.AirHits in one air time the body drops out of it.
 if b.airborne and (b.reaction=="Juggled" or b.reaction=="Launched") then
  b.airStringHits=(b.airStringHits or 0)+1
  if b.airStringHits>Config.Agency.AirHits then
   Brawler.react(c,b,"Knockdown",Vector3.new(impulse.X*.3,math.min(impulse.Y,0)-18,impulse.Z*.3),.5,a)
   Brawler.event(c,a,"AirLimit")
   return true
  end
 end
 if (b.comboHits or 0)>=Config.ComboScaling.MaxHits and b.reaction~="Knockdown" then
  Brawler.react(c,b,"Knockdown",Vector3.new(impulse.X*.3,math.min(impulse.Y,0)-18,impulse.Z*.3),.5,a)
  c:cue(a,"COMBO LIMIT",.7);Brawler.event(c,a,"ComboLimit")
  return true
 end
 if spec.reaction=="Launched" then a.pursuitUntil=c.now+1.15;Brawler.event(c,a,"LaunchHit") end
 -- Knock-away -> chase -> re-entry: a body sent flying by a strike can be
 -- chased down (E) for a fresh exchange.
 if spec.reaction=="Knockback" and b.reaction=="Knockback" then
  a.pursuitUntil=math.max(a.pursuitUntil or 0,c.now+.8)
  c:cue(a,"KNOCK AWAY • E TO CHASE",.7)
 end
 if p.name=="Air1" or p.name=="Air2" then Brawler.event(c,a,"AirHit") end
 -- (25/12) the one who falls with it is no longer held; the others stay up there the time of their gesture
 if p.name=="Slam" then Brawler.event(c,a,"SlamHit");a.airHold=if p.falls then 0 else c.now+Brawler.OVER.stay end
 if p.name=="Throw" or p.name=="ThrowUp" then
  Brawler.event(c,a,"ThrowHit")
  -- Projection -> pursuit: the thrown body can be chased to where it lands.
  if p.name=="Throw" then a.pursuitUntil=math.max(a.pursuitUntil or 0,c.now+.9);c:cue(a,"THROWN • E TO CHASE",.8) end
 end
 Brawler.event(c,a,"Hit");return true
end
-- (pure) The blow as its clips call it ("Lion.Light1"): bare-handed and not a variant, whose gesture is another one.
-- (25/12, the air) A finisher that rides on another blow answers to its own name (Taken.Lion.LionBarrage), when it has an answer.
function Brawler.moveName(a,name)
 if a.armed==true or not name then return nil end
 return tostring(a.clips or a.fighterId).."."..tostring(a.attackVariant or name)
end
-- (25/12, François: « après, vois les animes en l'air ») The slam comes from above: through its startup he goes over the body that
-- hangs there, and stays over it as it falls (measured before: he hit it from 1.5 studs under it to 3.3 over it, the same clip).
Brawler.OVER={up=1.6,back=3.9,reach=9,height=7,stay=.16}
function Brawler.over(c,a)
 local b,O=a.target,Brawler.OVER
 if not a.pending or not a.airborne or not b or b.health<=0 or not b.airborne then return end
 local to=b.root.Position-a.root.Position
 local flat=Vector3.new(to.X,0,to.Z)
 if flat.Magnitude>O.reach or math.abs(to.Y)>O.height then return end
 local look=if flat.Magnitude>.1 then flat.Unit else Motor.flatLook(a)
 -- (he who takes hold of it goes to it, chest to chest)
 local k=Brawler.carry(a)
 local from=if k then Vector3.new(0,.15,0)-look*(k.grip+.2) else Vector3.new(0,O.up,0)-look*O.back
 a.vault={goal=b.root.Position+from,over=from,untilTime=c.now+a.pending.spec.startup,serial=a.attackSerial,hold=k~=nil or nil}
end
-- On his way to take hold of the body (Combat:separate leaves the two alone).
function Brawler.holding(a)
 return a.vault~=nil and a.vault.hold==true and a.vault.serial==a.attackSerial and (a.state=="Startup" or a.state=="Active")
end
-- Degrees/s a held body turns to its grabber (07/11, game feel).
Brawler.GRAB_TURN=900
function Brawler.step(c,a,dt)
 if a.buffered and c.now>a.buffered.expires then a.buffered=nil end
 if a.grabVictim then
  local b=a.grabVictim
  if a.carry then Brawler.carried(c,a,b,dt)
  elseif c.now>=(a.grabUntil or 0) or a.health<=0 or b.health<=0 then Brawler.releaseGrab(a)
  else
   local pos=a.root.Position+a.root.CFrame.LookVector*(a.grabHold or 2.6)
   local delta=pos-b.root.Position
   local grip=b.root.Position+(if delta.Magnitude>.001 then delta.Unit*math.min(delta.Magnitude,26*dt) else Vector3.zero)
   -- (07/11, game feel: a body grabbed from behind spun 179 deg in one
   -- frame) the held body is hauled round to the grabber over ~0.2 s.
   local want=a.root.Position-grip;want=Vector3.new(want.X,0,want.Z)
   local look=Vector3.new(b.root.CFrame.LookVector.X,0,b.root.CFrame.LookVector.Z)
   -- (12/11, feel audit M3) With the hold's back and side clips in
   -- (Shared/ReactionSides.Grabbed), the held body is not hauled round at all.
   if ReactionSides.keepsFacing("Grabbed",b.fighterId) and look.Magnitude>.01 then want=look end
   if want.Magnitude>.01 and look.Magnitude>.01 then
    want=want.Unit;look=look.Unit
    local angle=math.atan2(look:Cross(want).Y,look:Dot(want))
    local step=math.clamp(angle,-math.rad(Brawler.GRAB_TURN)*dt,math.rad(Brawler.GRAB_TURN)*dt)
    look=CFrame.fromAxisAngle(Vector3.yAxis,step):VectorToWorldSpace(look)
   else look=if want.Magnitude>.01 then want.Unit else b.root.CFrame.LookVector end
   b.root.CFrame=CFrame.lookAt(grip,grip+look);b.root.AssemblyLinearVelocity=Vector3.zero;b.hum:Move(Vector3.zero)
  end
 end
 if a.reaction then
  -- (Freeze 02/11) Watchdogs: a hold whose owner is gone, or a reaction far
  -- past its end, lets go (a body must never stay held for good).
  if a.reaction=="Grabbed" and not (a.grabbedBy and a.grabbedBy.grabVictim==a and a.grabbedBy.health>0) then
   a.grabbedBy=nil;a.reaction=nil;a.reactionVelocity=nil;Brawler.event(c,a,"WatchdogGrab")
  elseif a.reaction~="Grabbed" and c.now>(a.reactionUntil or 0)+1.5 then
   a.reaction=nil;a.reactionVelocity=nil;a.groundPose=nil;Brawler.event(c,a,"WatchdogReaction")
  end
 end
 -- (18/12) never left in a wall without its pin: out, in front of the hole
 if a.embedded and not a.reaction and a.health>0 then Brawler.unembed(c,a,true) end
 if a.reaction then
  if a.reaction=="Grabbed" then return true end
  -- Bound in sand: held in place until the burial or a substitution.
  if a.reaction=="Bound" and c.now<a.reactionUntil then
   a.hum:Move(Vector3.zero);a.root.AssemblyLinearVelocity=Vector3.zero
   return true
  end
  if a.embedded and a.reaction~="WallSplat" and a.health>0 then Brawler.unembed(c,a,true) end
  if c.now>=a.reactionUntil then
   if a.reaction=="WallSplat" and a.embedded then
    -- (18/12) The pin is over: out of the wall, down in front of the hole.
    if a.health>0 then Brawler.unembed(c,a,true) else a.reactionUntil=c.now+.5 end
   elseif a.reaction=="WallSplat" and a.airborne and a.root.Position.Y>c.match.origin.Y+5 then
    -- Released high on the wall: drop to the floor, then wake up.
    local normal=a.splatNormal or Vector3.zero
    a.reaction="Knockdown";a.reactionUntil=c.now+.9;a.reactionVelocity=normal*7+Vector3.new(0,-6,0)
    a.groundPose="Knockdown";a.invulnerableUntil=c.now+1.1
   elseif a.reaction=="Knockdown" and a.airborne then
    -- (Audit 29/10) Still falling: the wake-up waits for the floor (it hung
    -- 0.24 s in the air, then slid at the fall's speed).
    -- (Freeze 02/11) ...but never forever. A body resting against the side of
    -- a prop or a wall never "landed" (only a floor below ends the fall) and
    -- stayed down for good, every key refused. Past 0.6 s it gets up there.
    if c.now>=a.reactionUntil+.6 then
     if Motor.grounded(a,c) then Motor.land(a,c,c.now) else a.airborne=false end
     a.reaction="Wakeup";a.reactionUntil=c.now+Config.Wake;a.invulnerableUntil=c.now+Config.Wake
     Brawler.event(c,a,"WatchdogWakeup")
    end
   elseif a.reaction=="Knockdown" or a.reaction=="WallSplat" then
    -- (Studio agent 29/10: 0.7 s "airborne" through a wake-up at the foot of
    -- a wall) A body that gets up from the floor is on it.
    if a.airborne and Motor.grounded(a,c) then Motor.land(a,c,c.now) end
    a.reaction="Wakeup";a.reactionUntil=c.now+Config.Wake;a.invulnerableUntil=c.now+Config.Wake
   else
    -- (Audit 29/10) A flight that ends in the air hands its speed on: the
    -- body went on with zero speed, stopped, then dropped at full gravity.
    if a.airborne and a.reactionVelocity then a.root.AssemblyLinearVelocity=a.reactionVelocity end
    a.reaction=nil;a.reactionVelocity=nil
    -- Fully recovered: drop the grounded presentation state with it.
    a.groundPose=nil
   end
  end
  if a.reaction then
   a.hum:Move(Vector3.zero);a.root.AssemblyLinearVelocity=Vector3.zero
   local velocity=a.reactionVelocity or Vector3.zero
   if a.reaction=="WallSplat" and a.embedded then
    -- (18/12) In the hole: held there, facing out, until the pin ends.
    local e=a.embedded
    a.root.CFrame=CFrame.lookAt(e.at,e.at+e.normal)
    velocity=Vector3.zero
   elseif a.reaction=="WallSplat" then
    -- Pinned: slide slowly down the wall instead of falling off it.
    velocity=Vector3.new(0,math.max(velocity.Y-30*dt,-11),0)
    local hit=Motor.flight(a,c,velocity*dt)
    if hit and hit.Normal.Y>.5 then velocity=Vector3.zero;a.airborne=false;a.landedAt=c.now end
   elseif airReactions[a.reaction] and not a.airborne and velocity.Y<=0 then
    -- Down on the floor (landed, or thrown along it): no more flight, a short
    -- skid on the back that dies out instead of gliding at standing height.
    local skid=Vector3.new(velocity.X,0,velocity.Z)
    -- A body sliding along the floor into a low prop hits it too (Studio: a
    -- knocked-down body skidded straight through a crate).
    local prop=Brawler.propContact(c,a,skid)
    if prop then
     local result=WorldReaction.body(c,a,prop,-skid:Dot(prop.Normal),skid)
     if prop.Instance:GetAttribute("WorldState")=="Broken" then skid*=Config.World.SmashCarry
     elseif result~=nil or -skid:Dot(prop.Normal)>0 then skid=Vector3.zero end
    end
    if skid.Magnitude>.05 then Motor.travel(a,c,skid,skid.Magnitude*dt);pcall(WorldReaction.skid,c,a,skid) end
    velocity=skid*math.exp(-dt*7)
   elseif airReactions[a.reaction] then
    velocity+=Vector3.new(0,-75*dt,0)
    a.fellFrom=math.max(a.fellFrom or a.root.Position.Y,a.root.Position.Y)
    local hit=Motor.flight(a,c,velocity*dt)
    -- (Studio check 28/10: a body knocked into a supply crate flew over it.)
    -- The sweep runs at the root, three studs up: a low prop (a crate, a
    -- lantern's foot) is met by the legs, so the legs sweep it too.
    if not hit then hit=Brawler.propContact(c,a,velocity) end
    -- The real floor sits three studs under the root and the swept ray only
    -- reaches 1.4 past the frame's travel: a low flight (a knockback along the
    -- ground, a spike from close above) never touched it, so the body glided
    -- at standing height for the whole reaction and a spike never bounced.
    if not hit and velocity.Y<0 then
     local params=c:rayParams(true);params.RespectCanCollide=true
     local floor=workspace:Raycast(a.root.Position,Vector3.new(0,-3.6,0),params)
     if floor and floor.Normal.Y>.5 then
      -- Set down on the floor itself, not left hanging where the probe caught it.
      -- (19/12, audit F2) the feet on it, whatever the body's height
      a.root.CFrame=CFrame.new(Vector3.new(a.root.Position.X,floor.Position.Y+Motor.standHeight(a),a.root.Position.Z))*a.root.CFrame.Rotation
      hit=floor
     end
    end
    if hit then
     if hit.Normal.Y>.5 and velocity.Y<0 and a.reaction=="Spiked" and not a.groundBounced then
      -- Ground bounce: the spike drives the body into the floor and it pops
      -- back up once, low, for a pick-up.
      a.groundBounced=true;a.reaction="Juggled";a.reactionUntil=c.now+.62
      velocity=Vector3.new(velocity.X*.3,30,velocity.Z*.3)
      a.hitMove="Floor.Bounce"      -- (26/12) (it is the floor's blow now: the first one was played over again on his way up)
      c:pushImpact(a.root.Position-Vector3.new(0,2.6,0),"groundbounce",true,{victim=a.id})
      Brawler.event(c,a,"GroundBounce")
      -- (21/11, DEC-045) Lee's Lotus into the Dynamic Entry: he meets the bounce.
      local by=a.reactionSource
      if by and by.lotusEntry and by.lotusEntry.target==a then
       local victim=a
       -- (he meets it .16 s after the bounce, however long the kick is wound up)
       local kick=by.def.AttackProfile and by.def.AttackProfile.FlyingKick
       c:schedule(c.now+math.max(0,.16-Attacks.FlyingKick.startup*(kick and kick.startup or 1)),function() Brawler.lotusEntry(c,by,victim) end)
      end
      -- The floor keeps the spike (EMB-004): a crater where the body went in.
      WorldReaction.landing(c,a,hit,-velocity.Y)
      a.reactionVelocity=velocity;return true
     end
     if hit.Normal.Y>.5 and velocity.Y<0 then
      if a.reaction=="Spiked" then a.reaction="Knockdown";a.groundPose="Knockdown";a.reactionUntil=c.now+.6;a.invulnerableUntil=c.now+.85 end
      if a.reaction=="Knockdown" then
       a.reactionUntil=math.min(a.reactionUntil,c.now+.55);Brawler.event(c,a,"LandedSlam")
       -- (26/12, François: « corriger ce qui n'est pas cohérent [...] dans l'anim elle-même ») fallen from up there: the floor hits
       -- him, and he stays on it long enough for it to be seen (a long fall outlived its own reaction: he stood up as he touched it)
       -- (26/12) and so for one knocked down where he stood: a shorter fall, the same floor
       local F=Brawler.FLOOR
       local high=(a.fellFrom or 0)-a.root.Position.Y>=F.from
       a.reactionUntil=math.max(a.reactionUntil,c.now+NinjaArts.downTime(a,if high then F.least else F.low))
       a.invulnerableUntil=math.max(a.invulnerableUntil or 0,a.reactionUntil+Config.Wake)
       -- (told once the blow itself has been: some put him down on the next frame)
       a.floored={move=if high and -velocity.Y>=F.hard then "Floor.Hard" else "Floor.Soft",at=math.max(c.now,(a.reactionStartedAt or 0)+F.told)}
      end
      if a.reaction=="Knockback" and a.flung then
       -- (27/11) the vol plané comes down on its back: it bounces, slides
       -- and lies there (Config.Flight.Down) before the usual get-up
       a.reaction="Knockdown";a.groundPose="Knockdown";a.reactionStartedAt=c.now
       local down=NinjaArts.downTime(a,Config.Flight.Down)
       a.reactionUntil=c.now+down;a.invulnerableUntil=c.now+down+Config.Wake
       local from=a.hitFrom or Vector3.zAxis
       a.groundSide=if a.root.CFrame.RightVector:Dot(from)>=0 then 1 else -1
       Brawler.event(c,a,"FlungLanded")
      end
      WorldReaction.landing(c,a,hit,-velocity.Y)
      -- The body is on the floor now: stop reporting it as airborne so the
      -- presentation plays the grounded pose instead of an air reaction.
      a.airborne=false;a.airRecoverUsed=false;a.airStringHits=0
      a.landedAt=c.now
      -- A body thrown along the floor keeps some of its run as a skid.
      velocity=Vector3.new(velocity.X,0,velocity.Z)*(if a.flung then Config.Flight.Skid else .6)
     elseif math.abs(hit.Normal.Y)<.3 and (function()
      local into=-velocity:Dot(hit.Normal)
      local result=WorldReaction.body(c,a,hit,into,velocity)
      if result and result.breach and into>=(if a.health<=0 then Config.Wall.Through.KOSpeed else Config.Wall.Through.Speed) and not a.embedded then
       -- (18/12, the CM's pilot) into the house through the hole it opened
       Brawler.through(c,a,hit,result.breach)
       velocity=a.reactionVelocity or Vector3.zero
       return true
      end
      if result and hit.Instance:GetAttribute("WorldState")=="Broken" then
       -- (EMB-004) The surface gave way under the body: the tree falls, the
       -- boulder bursts, and the body carries on through with what is left of
       -- its flight instead of sticking to it.
       velocity*=Config.World.SmashCarry
       Brawler.event(c,a,"SmashThrough")
       if a.reactionSource then Brawler.event(c,a.reactionSource,"WorldBreak") end
       return true
      end
      return false
     end)() then
      if a.embedded then a.reactionVelocity=velocity;return true end
     elseif math.abs(hit.Normal.Y)<.3 and Brawler.splatSurface(hit.Instance) and -velocity:Dot(hit.Normal)>=Config.Wall.SplatSpeed and (a.wallSplats or 0)<2 then
      Brawler.splat(c,a,hit)
      if c.match.phase~="Duel" or not a.reaction then return true end
      velocity=a.reactionVelocity or Vector3.zero
     elseif math.abs(hit.Normal.Y)<.5 then
      -- (Freeze 02/11) Against the side of something: slide down along it
      -- instead of pressing into it every frame (the flight never moved again).
      local into=velocity:Dot(hit.Normal)
      if into<0 then velocity-=hit.Normal*into end
     end
    end
   else
    -- A light hit (HitStun) slides the body back ~0.9 stud, enough for the
    -- string to drive forward instead of the attacker walking into it.
    Motor.travel(a,c,velocity,velocity.Magnitude*dt);velocity*=math.exp(-dt*(if a.reaction=="HitStun" then 8 else 14))
   end
		 Brawler.floorHits(c,a)
		 a.reactionVelocity=velocity;return true
  end
 end
 local p=a.pending
 if p and p.kind=="Brawl" then
  if a.state=="Active" and not p.hit then
   -- Re-check every active frame. A single early test used to mark the whole
   -- swing as a whiff, so a target that entered the volume one frame later
   -- took no damage from a visibly connected strike.
   -- Contact is this swing's own: a blade, a burn or a cover shuriken landing
   -- while it is out (they also set hitConfirmed) is not the strike connecting.
   a.hitConfirmed=false
   local hit=Brawler.hit(c,a,p)
   if (hit or a.hitConfirmed) and not p.contact then
    p.contact=true
    -- The string's next confirmed hit (a guarded strike confirms nothing).
    if p.step and not a.hitBlocked then Brawler.confirm(c,a,p) end
   end
   p.hit=hit or nil
   a.hitConfirmed=p.contact==true
  end
 end
 local buffered=a.buffered
 if buffered and c.now>buffered.expires then a.buffered=nil;buffered=nil end
 if buffered and not a.reaction and not (a.throwing and c.now<a.throwing.release) then
  -- Released on the chain (the swing before it landed cleanly), on a re-entry
  -- arrival, or once the body is free again: after a whiff or a block the
  -- buffered press is a fresh opener that waited out the whole recovery.
  local canFlash=(a.flashUntil or 0)>c.now and (a.state=="TechniqueRecovery" or a.state=="TechniqueActive")
   and (a.pending==nil or (a.pending.kind=="Technique" and a.pending.spec.Id=="Flashstep"))
  if Brawler.chainWindow(c,a) or Brawler.arrival(c,a) or canFlash or Rules.canAct(a,c.now) then
   a.buffered=nil;a.pressAt=buffered.at
   -- The direction: a strong push made while it waited wins (the latest
   -- intent), else the one it was pressed with.
   local memory=a.intentMemory
   a.intentOverride=if memory and memory.at>buffered.at and not buffered.explicit then {memory.dir,memory.side} else buffered.intent
   Brawler.request(c,a,buffered.action)
   a.intentOverride=nil
  end
 end
 return false
end
return Brawler
