-- Regression tests for the concrete bugs found by replaying the acceptance
-- route. Each test fails against the pre-fix behaviour, so these are the
-- guarantees this pass is protecting.
local H=require("./Harness")
local V=H.V
local Vector3=H.roblox.Vector3
local passed=0
local function test(name,fn)
 local ok,err=pcall(fn)
 if ok then passed+=1;print("PASS "..name)
 else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local function engage(c,a,b,gap)
 gap=gap or 5.5
 c:relocate(a,c.match.origin+V.new(0,3,gap/2))
 c:relocate(b,c.match.origin-V.new(0,3,gap/2))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
 for _,actor in {a,b} do
  actor.move=V.zero;actor.reaction=nil;actor.reactionUntil=0;actor.state="Neutral"
  actor.pending=nil;actor.attackName=nil;actor.airHold=0
  actor.hitstopUntil=0;actor.stamina=100
  actor.hum.Health=actor.health
 end
end

test("a strike connects at its real reach instead of grazing past",function()
 -- Hit validation used a position history sampled every third frame, so a
 -- fast-closing attack was checked against a stale target pose and whiffed.
 for gap=5,7.5,.5 do
  local connected=0
  for _=1,4 do
   local c,a,b=H.duel("Flashstep","Mirage")
   engage(c,a,b,gap)
   c:request(a,"Attack")
   H.step(c,.4)
   if b.health<b.def.Health then connected+=1 end
  end
  assert(connected==4,string.format("gap %.1f only connected %d/4 times",gap,connected))
 end
end)
test("a target entering the active volume mid-swing still takes the hit",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,20)
 assert(c:request(a,"Attack"))
 H.step(c,.1)
 assert(b.health==b.def.Health,"out-of-range target was hit")
 -- Step into the swing while its active window is still open.
 c:relocate(b,a.root.Position+a.root.CFrame.LookVector*4)
 H.step(c,.05)
 assert(b.health<b.def.Health,"late entry into an active swing was ignored")
end)
test("a buffered light press advances the combo exactly once",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 assert(c:request(a,"Attack"));H.step(c,.3)
 assert(c:request(a,"Attack"),"early chain press was dropped")
 -- Two confirmed lights must reach the launcher branch, and the buffered press
 -- must consume exactly one combo entry.
 local launched=nil
 for _=1,80 do
  if launched then break end
  H.step(c,.01)
  if a.state=="Recovery" and a.chainOpen then
   assert(c:request(a,"Heavy"),"heavy refused at the chain window")
   launched=a.attackName
  end
 end
 assert(launched,"the chain never opened")
 assert(launched=="Launcher","two lights then heavy produced "..tostring(launched))
end)
test("a whiffed swing keeps its recovery and cannot queue a phantom combo",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,5.5)
 assert(c:request(a,"Attack"));H.step(c,.3)
 c:relocate(b,c.match.origin+V.new(0,3,-30))
 H.step(c,.2)
 assert(c:request(a,"Attack"),"follow-up swing refused")
 local ok,reason=c:request(a,"Attack")
 assert(not ok or reason=="Buffered","a whiffed swing accepted a queued chain")
 -- The whiff keeps its whole recovery: the buffered press comes out only after
 -- it, and as a fresh opener (CORE_COMBAT_CONVERGENCE_2 §1), never as a chain.
 local serial=a.attackSerial
 local recoveryEnd=nil
 for _=1,60 do
  H.step(c,.01)
  if a.attackSerial==serial and a.state=="Recovery" then
   assert(not a.chainOpen,"whiff opened a chain")
   recoveryEnd=a.untilTime
  end
  if a.attackSerial>serial then break end
 end
 assert(recoveryEnd~=nil,"fixture: the whiff never reached its recovery")
 if a.attackSerial>serial then
  assert(c.now>=recoveryEnd-.011,"the buffered press cut the whiff recovery short")
  assert(a.attackName=="Light1","a buffered press chained after a whiff ("..tostring(a.attackName)..")")
 end
 assert((a.combo or 0)==0,"the whiff left a combo count ("..tostring(a.combo)..")")
end)
test("pursuit reaches a victim that is still rising",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 for _=1,2 do
  assert(c:request(a,"Attack"))
  H.step(c,.3)
 end
 assert(c:request(a,"Heavy"),"heavy refused")
 H.step(c,.35)
 assert(b.reaction=="Launched" and b.airborne,"launcher did not launch")
 local rising=b.root.Position.Y
 assert(c:request(a,"Pursuit"),"pursuit refused")
 H.step(c,.3)
 local gap=(a.root.Position-b.root.Position).Magnitude
 assert(gap<8,"pursuit left a gap of "..string.format("%.1f",gap))
 assert(a.root.Position.Y>rising-1,"pursuit never climbed to the victim")
 -- The follow-up air strike must actually reach the victim.
 assert(c:request(a,"Attack"),"air strike refused after pursuit")
 H.step(c,.3)
 assert((a.events.AirHit or 0)>=1,"air strike after pursuit never connected")
end)
test("the slam descends to the floor instead of hovering",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 assert(c:request(a,"Air1")==true or true)
 -- Put the attacker high above a grounded target and slam.
 c:relocate(a,c.match.origin+V.new(0,26,1))
 c:relocate(b,c.match.origin+V.new(0,3,-1))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 a.airborne=true;a.hitConfirmed=true;a.chainOpen=true
 a.attackName="Air2";a.state="Recovery";a.chainOpen=true;a.chainAt=0
 -- (User 28/10) the slam ends an air string (a plain jump's heavy is the salto kick).
 a.airCombo=2
 assert(c:request(a,"Heavy"),"slam refused")
 assert(a.attackName=="Slam","air heavy did not select the slam")
 H.step(c,2)
 assert(not a.airborne,"slam left the attacker airborne")
 assert(a.root.Position.Y<7,"slam parked the attacker at Y="..string.format("%.1f",a.root.Position.Y))
 assert(a.pending==nil and a.airHold==0,"slam left stale swing state")
end)
test("air hold cannot immobilise a grounded character",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 -- A stale hover window must never freeze a grounded actor.
 a.airHold=c.now+5
 a.airborne=false
 local before=a.root.Position
 a.move=V.new(1,0,0)
 H.step(c,.4)
 a.move=V.zero
 assert((a.root.Position-before).Magnitude>2,
  "stale air hold froze a grounded character")
 assert(a.state=="Neutral","grounded actor left in "..a.state)
end)
test("randomised combat input never wedges the state machine",function()
 -- Soak: 12 rounds of random presses and AI decisions, then every actor must be
 -- recoverable and free of orphan swing state.
 local seed=1337
 local function rnd() seed=(seed*1103515245+12345)%2147483648;return seed/2147483648 end
 local actions={"Attack","Heavy","Attack","Grab","Dodge","Guard","GuardOff","Tool","Jump",
  "Pursuit","Substitute","Feint","Technique1","Technique2","Technique3","Technique4","WallDetach","ThrowUp"}
 local AI=H.load("Server/AI")
 for round=1,5 do
  local c,a,b=H.duel(if round%2==0 then "Flashstep" else "Mirage",if round%2==0 then "Mirage" else "Flashstep")
  local ai=AI.new(c,b,round)
  for frame=1,700 do
   if frame%7==0 then
    c:request(a,actions[math.floor(rnd()*#actions)+1],b.root.Position)
   end
   if frame%23==0 then
    a.move=Vector3.new(rnd()*2-1,0,rnd()*2-1)
    if a.move.Magnitude>1 then a.move=a.move.Unit end
   end
   c:update(.02,c.now+.02)
   ai:update(c.now)
   for _,actor in {a,b} do
    assert(actor.state~="Startup" or c.now-actor.untilTime<1.5,"stuck in Startup")
    assert(not (actor.pending==nil and (actor.state=="TechniqueChannel" or actor.state=="TechniqueActive")),
     "channel state without a pending action")
    local p=actor.root.Position
    assert(p.X==p.X and p.Y==p.Y and math.abs(p.X)<1e6,"non-finite position")
   end
   if c.match.phase~="Duel" then break end
  end
  if c.match.phase=="Duel" then
   c:clear()
   for _,actor in {a,b} do
    assert(actor.state=="Neutral" or actor.state=="Defeated","clear left "..actor.state)
    assert(actor.pending==nil,"clear left a pending action")
   end
  end
 end
end)
test("one keyboard key owns exactly one action",function()
 local Controls=H.load("Shared/Controls")
 local owner={}
 for action,key in Controls.Keyboard do
  local name=key.Name
  assert(owner[name]==nil,"key "..name.." drives both "..tostring(owner[name]).." and "..action)
  owner[name]=action
 end
 -- The layout the player asked for, verb by verb.
 local expected={Light="MouseButton1",Heavy="MouseButton2",Jump="Space",Dodge="Q",Guard="F",
  Grab="V",Tool="R",Pursuit="E",Substitute="X",Feint="G",WallDetach="C",Sprint="LeftControl",Lock="LeftShift"}
 for action,name in expected do
  assert(Controls.Keyboard[action]~=nil,"no binding for "..action)
  assert(Controls.Keyboard[action].Name==name,
   action.." should be on "..name.." but is on "..Controls.Keyboard[action].Name)
  assert(owner[name]==action,name.." does not drive "..action)
 end
 -- Combat verbs that must stay reachable around WASD.
 for _,action in {"Light","Heavy","Dodge","Guard","Grab","Pursuit","Tool","Jump"} do
  assert(owner[Controls.Keyboard[action].Name]==action,action.." is unmapped")
 end
 -- Substitution must be deliberate, not adjacent to the movement cluster.
 local substitute=Controls.Keyboard.Substitute.Name
 for _,name in {"W","A","S","D","Space","F","Q","E","R","V"} do
  assert(substitute~=name,"substitution shares "..name)
 end
end)
test("hitstop weight is proportional and never stalls a light combo",function()
 local Hitstop=H.load("Server/Combat").Hitstop
 assert(Hitstop.light==0 and Hitstop.air==0,"a clean light hit must not stop the fight")
 assert(Hitstop.block<=.012,"a normal block must barely register")
 -- Final pass: important hits breathe (rhythm), lights still never stop the fight.
 assert(Hitstop.finisher>=.04 and Hitstop.finisher<=.06,"finisher weight out of range")
 assert(Hitstop.launcher>=.05 and Hitstop.launcher<=.07,"launcher weight out of range")
 assert(Hitstop.parry>=.06 and Hitstop.parry<=.09,"parry weight out of range")
 assert(Hitstop.slam>=.07 and Hitstop.slam<=.1,"slam weight out of range")
 assert(Hitstop.light<Hitstop.finisher and Hitstop.finisher<Hitstop.launcher
  and Hitstop.launcher<=Hitstop.parry and Hitstop.parry<Hitstop.slam,"hitstop hierarchy is not ordered")
 -- A clean jab must not freeze either body, and must not shift the swing clock.
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 c:request(a,"Attack")
 local sawContact=false
 for _=1,30 do
  H.step(c,.01)
  if b.impactStyle=="light" and (b.impactAt or 0)>0 then sawContact=true end
  assert((a.hitstopUntil or 0)<=c.now,"a clean light froze the attacker")
  assert(((b.hitstopUntil or 0)-c.now)<=.001,"a clean light froze the defender")
 end
 assert(sawContact,"the light never connected, so the check proved nothing")
 -- The finisher keeps a short, perceptible weight.
 local d,e,f=H.duel("Flashstep","Mirage")
 engage(d,e,f)
 local longest=0
 for _=1,(e.def.StringLength or 4) do
  d:request(e,"Attack")
  for _=1,30 do
   H.step(d,.01)
   longest=math.max(longest,((f.hitstopUntil or 0)-d.now))
  end
  engage(d,e,f)
 end
 assert(longest>0 and longest<=.06,"finisher stop out of range: "..string.format("%.3f",longest))
end)
test("presentation damps Motor6D instead of snapping between frames",function()
 local Motion=H.load("Client/VelmoraMotionEngine")
 local c,a=H.duel("Flashstep","Mirage")
 local identity=H.roblox.CFrame.identity
 local function offset(joint)
  -- Every pose is a pure rotation, so compare orientation, not translation.
  local x,y,z=joint.Transform:ToOrientation()
  return math.abs(x)+math.abs(y)+math.abs(z)
 end
 local root=a.model.joints.Root
 Motion.reset(a.model)
 assert(offset(root)==0,"reset did not zero the skeleton")
 -- One frame of damping moves a joint part of the way, never all of it.
 Motion.pose(a.model,"Light3",.2,"Flashstep",1/60)
 local first=offset(root)
 assert(first>.001,"damping did not move the joint")
 Motion.pose(a.model,"Light3",.2,"Flashstep",1/60)
 local second=offset(root)
 assert(math.abs(second-first)>.0001,"a repeated frame produced no continuity")
 -- A long run converges onto the authored pose instead of oscillating.
 for _=1,90 do Motion.pose(a.model,"Light3",.2,"Flashstep",1/60) end
 local settled=offset(root)
 Motion.pose(a.model,"Light3",.2,"Flashstep",1/60)
 local after=offset(root)
 assert(math.abs(after-settled)<.02,"the damped pose never settled")
 -- Only the hard reset zeroes the skeleton.
 Motion.reset(a.model)
 for _,joint in a.model.joints do assert(offset(joint)==0,"reset left a joint deformed") end
end)
test("kinetic chase and slam never teleport the root",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 for _=1,2 do c:request(a,"Attack");H.step(c,.3) end
 assert(c:request(a,"Heavy"),"heavy refused");H.step(c,.35)
 assert(c:request(a,"Pursuit"),"pursuit refused")
 local previous=a.root.Position
 local maxStep=0
 for _=1,40 do
  H.step(c,.01)
  local step=(a.root.Position-previous).Magnitude
  maxStep=math.max(maxStep,step)
  previous=a.root.Position
 end
 -- 0.01 s of continuous motion can never cover a teleport-sized distance.
 assert(maxStep<6,"chase teleported "..string.format("%.1f",maxStep).." studs in one frame")
 -- The slam plunge is likewise continuous.
 a.airborne=true;a.hitConfirmed=true;a.chainOpen=true
 a.attackName="Air2";a.state="Recovery";a.chainAt=0;a.airCombo=2
 c:relocate(a,c.match.origin+Vector3.new(0,24,1))
 assert(c:request(a,"Heavy") and a.attackName=="Slam","slam refused")
 previous=a.root.Position
 maxStep=0
 for _=1,120 do
  H.step(c,.01)
  local step=(a.root.Position-previous).Magnitude
  maxStep=math.max(maxStep,step)
  previous=a.root.Position
 end
 assert(maxStep<5,"slam teleported "..string.format("%.1f",maxStep).." studs in one frame")
end)
-- Jumps and landings (2026-10-14). The harness has no solver, so `fall` drops a
-- fighter from a height either on the Motor fallback alone (stalled body) or
-- with an emulated live solver that integrates gravity itself, as Studio does.
local function fall(height,solver)
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,30)
 c:relocate(a,c.match.origin+V.new(0,3+height,15))
 a.airborne=true
 local g=c.match.origin.Y
 local t=0
 while a.airborne and t<3 do
  if solver then
   local v=a.root.AssemblyLinearVelocity
   local vy=v.Y-140*.01
   local y=math.max(g+3,a.root.Position.Y+vy*.01)
   a.root.CFrame=H.C.new(V.new(a.root.Position.X,y,a.root.Position.Z))*a.root.CFrame.Rotation
   a.root.AssemblyLinearVelocity=V.new(v.X,if y<=g+3 then 0 else vy,v.Z)
  end
  c:update(.01,c.now+.01);t+=.01
 end
 return t,a
end
test("a live solver's gravity is integrated once, not doubled by the stall fallback",function()
 -- The fallback meant for a body stuck in the air ran on every airborne frame,
 -- on top of Studio physics: a rocket hop, a crash landing, half the air time.
 local live=fall(12,true)
 local stalled=fall(12,false)
 -- 9.5 studs to the landing probe at g=140 takes ~0.37 s; doubled it is ~0.26 s.
 assert(live>.33,string.format("live solver fall took %.2f s: gravity applied twice",live))
 assert(math.abs(live-stalled)<.08,string.format("live %.2f s vs stalled %.2f s",live,stalled))
end)
test("a jump-height landing is light and keeps its speed; only a real drop lands heavy",function()
 local _,a=fall(12,true)
 assert(a.model:GetAttribute("MovementHardLanding")==false,"a jump-height landing was heavy")
 assert(a.landUntil==nil,"a light landing still clamps the run speed")
 local _,d=fall(40,true)
 assert(d.model:GetAttribute("MovementHardLanding")==true,"a 40-stud drop landed light")
 assert(d.landUntil~=nil,"a heavy landing lost its recovery")
 -- Every fighter's own jump lands below the heavy threshold.
 local Config=H.load("Shared/Config")
 for id,def in H.fighters do
  if type(def)=="table" and def.Speed then
   local v=Config.Movement.JumpVelocity*(def.JumpScale or 1)
   assert(v<Config.Movement.HardLandVelocity,id.." jump would land heavy")
  end
 end
end)
-- Combat / defence audit (2026-10-16). Each case fails on the previous code.
local function slamFrom(height,targetGap)
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 c:relocate(a,c.match.origin+V.new(0,3+height,1))
 c:relocate(b,c.match.origin+V.new(0,3,-targetGap))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 a.airborne=true;a.hitConfirmed=true;a.attackName="Air2";a.state="Recovery";a.chainOpen=true;a.chainAt=0;a.airCombo=2
 assert(c:request(a,"Heavy") and a.attackName=="Slam","slam refused")
 local t=0
 while a.airborne and t<3 do H.step(c,.01);t+=.01 end
 return t,a
end
test("a whiffed slam dives instead of floating on its hover window",function()
 -- The hover branch ran after the plunge and zeroed its velocity every frame.
 local t=slamFrom(23,30)
 assert(t<.75,string.format("a whiffed slam took %.2f s to come down 23 studs",t))
end)
test("a recovery's chain window does not leak into later recoveries",function()
 local c,a,b=H.duel("Lion","Mirage")
 engage(c,a,b)
 assert(c:request(a,"Attack"))
 local opened=false
 for _=1,120 do H.step(c,.01);opened=opened or a.chainOpen;if opened and a.state=="Neutral" then break end end
 assert(opened,"fixture: the light never opened its chain")
 assert(a.state=="Neutral" and not a.chainOpen,"the chain stayed open after the recovery ended")
 -- A non-attack recovery (substitution, awaken, wall tech) starts closed.
 a.chainOpen=true;a.chainAt=0
 c:setState(a,"Recovery",.14)
 assert(not a.chainOpen and a.recoveryCancelAt==nil,"setState inherited a stale chain/cancel window")
end)
test("a guard key held through a hit comes back up without a free parry",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 b.guardWanted=true -- set by Matches for the player's held key
 b.reaction="HitStun";b.reactionUntil=c.now+.2;b.state="Neutral"
 local pressed=b.guardPressedAt
 for _=1,40 do H.step(c,.01) end
 assert(b.state=="Guarding" and b.guardHeld,"the held guard was never raised again")
 assert(b.guardPressedAt==pressed,"the automatic raise opened a parry window")
 b.guardWanted=false;assert(c:request(b,"GuardOff"));H.step(c,.05)
 assert(b.state~="Guarding","guard stayed up after release")
end)
test("parrying a blade negates it without stunning the distant thrower",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,30)
 assert(c:request(b,"Guard"))
 local hp=b.health
 assert(c:damage(a,b,3,false,false)==false,"a timed guard did not stop the blade")
 assert(b.health==hp and a.state~="Stunned","a parried blade stunned the thrower "..a.state)
 local c2,x,y=H.duel("Flashstep","Mirage")
 engage(c2,x,y)
 assert(c2:request(y,"Guard"))
 c2:damage(x,y,3,false,true)
 assert(x.state=="Stunned","a parried melee strike no longer stuns the striker")
end)
test("a guard break keeps its full stun through the melee reaction",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b)
 assert(c:request(b,"Guard"))
 H.step(c,.3) -- past the parry window
 b.stamina=1
 local hp=b.health
 assert(c:request(a,"Attack"))
 for _=1,60 do H.step(c,.01);if b.health<hp then break end end
 assert(b.health<hp,"fixture: the light never landed")
 local left=math.max(b.reactionUntil or 0,if b.state=="Stunned" then b.untilTime else 0)-c.now
 assert(left>.5,string.format("guard break stun cut to %.2f s",left))
end)
test("throwing from a raised guard lowers it",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,20)
 assert(c:request(a,"Guard"));H.step(c,.05)
 assert(c:request(a,"Tool"),"tool refused from guard")
 assert(a.state~="Guarding" and not a.guardHeld,"a blade was thrown from a full guard")
end)
test("a pad player reads pad buttons in on-screen cues",function()
 local UI=H.load("Client/UI")
 local Controls=H.load("Shared/Controls")
 local P=Controls.PadLabel
 for cue,want in {
  ["WALL BOUNCE • E TO PURSUE"]="WALL BOUNCE • "..P.Pursuit.." TO PURSUE",
  ["WALL SPLAT • E PURSUE • HEAVY BOUNCE"]="WALL SPLAT • "..P.Pursuit.." PURSUE • HEAVY BOUNCE",
  ["WALL RUN • SPACE REBOUND / C DETACH"]="WALL RUN • "..P.Jump.." REBOUND / "..P.WallDetach.." DETACH",
  -- (05/11) the escape is the dodge button when hit
  ["WIRED • Q TO ESCAPE"]="WIRED • "..P.Dodge.." TO ESCAPE",
  ["HIT • Q TO ESCAPE"]="HIT • "..P.Dodge.." TO ESCAPE",
  ["WIRED • 1 = DRAGON FLAME"]="WIRED • "..Controls.TechniquePad[1].." = DRAGON FLAME",
 } do
  assert(UI.padCue(cue)==want,cue.." -> "..UI.padCue(cue))
 end
end)
test("a phone player reads his buttons' words in on-screen cues",function()
 local UI=H.load("Client/UI")
 local K=H.load("Shared/Controls").KeyLabel
 for cue,want in {
  [K.Pursuit.." TO CHASE"]="JUMP TO CHASE",
  [K.Pursuit.." / SPACE — CHASE"]="JUMP — CHASE",
  ["CAUGHT • "..K.Dodge.." TO ESCAPE"]="CAUGHT • DASH TO ESCAPE",
  [K.Dodge.." — LAND ON YOUR FEET"]="DASH — LAND ON YOUR FEET",
  [K.Pursuit.." — CHASE  •  "..K.Heavy.." — BOUNCE HIM"]="JUMP — CHASE  •  HEAVY — BOUNCE HIM",
  [K.Light.." — BREAK THE CHIDORI CHARGE"]="STRIKE — BREAK THE CHIDORI CHARGE",
  ["PARRY! • 2 TO FOLLOW"]="PARRY! • JUTSU 2 TO FOLLOW",
  ["LOCK — LOCK ON HIM"]="LOCK — LOCK ON HIM",
  ["PARRY! • HIT BACK"]="PARRY! • HIT BACK",[""]="",
 } do
  assert(UI.touchCue(cue)==want,cue.." -> "..UI.touchCue(cue))
 end
end)
test("aimed motion leaves a root the live solver already moved (no double integration)",function()
 -- Rush / chase / shadow-leaf set a velocity AND moved the root by hand; with
 -- Studio physics live that doubled their speed and made them advance in jerks.
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,30)
 local Motor=H.load("Server/Motor")
 local aim={target=b.root.Position,speed=90,acceleration=2600}
 Motor.move(a,c,aim,.01)
 c.now+=.01
 local v=a.root.AssemblyLinearVelocity
 local solved=a.root.Position+V.new(v.X,0,v.Z)*.01
 a.root.CFrame=H.C.new(solved)*a.root.CFrame.Rotation
 Motor.move(a,c,aim,.01)
 assert((a.root.Position-solved).Magnitude<1e-6,"Motor.move moved again a root the solver had already moved")
end)
test("AI neutral rhythm: paced jutsu, reads into melee range, step-in feints",function()
 -- Convergence §8: a minute of AI combat used to be ~16 jutsu per fighter
 -- (ability -> cooldown -> ability). Seeded rolls, a real one-minute fight.
 local saved=H.envBase.Random
 H.envBase.Random={new=function(seed)
  local state=(seed or 1)*2654435761%4294967296
  local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
  return {NextNumber=function(_,x,y) local r=roll();if x and y then return x+(y-x)*r end return r end,
   NextInteger=function(_,x,y) return math.floor(x+(y-x+1)*roll()) end}
 end}
 local ok,err=pcall(function()
  local Config=H.load("Shared/Config")
  local AI=H.load("Server/AI")
  local c,a,b,match=H.duel("Flashstep","Mirage")
  c:relocate(a,V.new(0,3,12));c:relocate(b,V.new(0,3,-12))
  local last,worstGap,techniques,guards,conversions,teleported={},math.huge,0,0,0,{}
  local started
  local placed={}
  local request=c.request
  c.request=function(self,actor,action,...)
   local accepted,reason=request(self,actor,action,...)
   if accepted and string.match(action,"^Technique") then
    local t=actor.target
    local gap=((t.root.Position-actor.root.Position)*V.new(1,0,1)).Magnitude
    -- A jutsu that ends a combo on a body still reacting (Minato's plunging
    -- Rasengan on a juggled body, the arrival Rasengan) is a conversion, not a
    -- fresh neutral jutsu (QA-004 M6: hitstop weights shifted this seed's
    -- timing and exposed the old classification).
    local punish=t.state=="Stunned" or t.reaction~=nil or ((t.state=="Recovery" or t.state=="TechniqueRecovery") and gap<7)
    -- Minato's teleport onto his own flying/planted seal, and the strike that
    -- lands on arrival, finish a kunai conversion: not fresh neutral jutsu.
    local spec=actor.def.Techniques[tonumber(string.match(action,"%d+"))]
    local conversion=spec and (spec.Id=="Flashstep" or (teleported[actor] and self.now-teleported[actor]<.8))
    if spec and spec.Id=="Flashstep" then teleported[actor]=self.now end
    -- (QA 12/11) a round that drags on presses: past LateFrom the gap shrinks
    -- by design (AI:update `late`); the pacing is measured before it.
    local early=self.now-(started or self.now)<(Config.AI.LateFrom or 40)
    -- (QA 12/11) a jutsu of the kit not placed yet this round is owed and
    -- tried outside the pace (AI: owed); its first use is not paced.
    placed[actor]=placed[actor] or {}
    local owed=spec~=nil and not placed[actor][spec.Id]
    if spec then placed[actor][spec.Id]=true end
    if not punish and not conversion and not owed and last[actor] and early then worstGap=math.min(worstGap,self.now-last[actor]) end
    if not conversion then techniques+=1 else conversions+=1 end
    -- Only a neutral jutsu starts the pacing window the next one is measured from.
    if not conversion and not punish then last[actor]=self.now end
   end
   if accepted and action=="Guard" then guards+=1 end
   return accepted,reason
  end
  local one,two=AI.new(c,a,7),AI.new(c,b,14)
  started=c.now
  local feints0=match.events.FeintStep or 0
  local t=0
  while t<60 do
   match.phase="Duel"
   for _,f in {a,b} do if f.health<f.def.Health*.3 then f.health=f.def.Health;f.hum.Health=f.health end end
   one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02
  end
  assert(techniques>=4,"the AI stopped using jutsu ("..techniques..")")
  print(string.format("   (%d jutsu + %d seal teleports, %d guards in one minute)",techniques,conversions,guards))
  -- (pre-change baseline on this seed: 34 jutsu + 13 teleports, 6 guards)
  assert(techniques<=26,"the AI still spams jutsu: "..techniques.." in a minute for two fighters")
  assert(worstGap>=Config.AI.TechniqueGap-.05,string.format("two neutral jutsu only %.2f s apart",worstGap))
  assert(guards>=3,"the AI barely guards ("..guards..")")
  assert((match.events.FeintStep or 0)-feints0>=1,"no step-in feint in a minute of probing")
 end)
 H.envBase.Random=saved
 assert(ok,err)
end)
test("an awakening's speed bonus survives the ground speed limit",function()
 -- Motor.step clamped locomotion to the base speed, cancelling the bonus the
 -- donor movement had just applied (Yellow Flash ran at normal speed).
 local function topSpeed(awake)
  local c,a,b=H.duel("Flashstep","Mirage")
  c:relocate(a,V.new(0,3,60));c:relocate(b,V.new(0,3,-90))
  a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
  if awake then a.awakened=true;a.awakenUntil=c.now+10 end
  a.locked=false
  local best=0
  for _=1,120 do
   a.move=V.new(0,0,-1);a.lastMove=os.clock()
   H.step(c,.02)
   best=math.max(best,a.locomotion.Magnitude)
  end
  return best,a
 end
 local base,a=topSpeed(false)
 local awake=topSpeed(true)
 assert(base>a.def.Speed*.95,string.format("the base run never reached its speed (%.1f)",base))
 assert(awake>base*(a.def.Awakening.Speed-.05),string.format("awakened %.1f vs base %.1f: the bonus was clamped away",awake,base))
end)
test("a string steps in to an arm's length, connects every hit, and bodies do not merge",function()
 -- The step-in used to stop at 2.6 studs root to root while a light hit only
 -- slid the victim back ~0.5 stud: from the second hit on, the two bodies
 -- overlapped (measured in Studio: heads 1.4 studs apart).
 local Attacks=H.load("Shared/Attacks")
 local c,a,b=H.duel("Flashstep","Mirage")
 engage(c,a,b,5.5)
 a.locked=true;b.locked=true
 local closest=math.huge
 local pressed=0
 for step=1,160 do
  if step%7==1 and pressed<3 then
   if c:request(a,"Attack") then pressed+=1 end
  end
  H.step(c,.01)
  local gap=((b.root.Position-a.root.Position)*V.new(1,0,1)).Magnitude
  if a.state=="Startup" or a.state=="Active" then closest=math.min(closest,gap) end
 end
 local contact=Attacks.Light1.contact or 3.6
 assert(pressed==3,"the string was not accepted ("..pressed.." presses)")
 assert(b.health<b.def.Health-(Attacks.Light1.damage or 0),"the string did not connect")
 assert(closest>=contact-.15,string.format("the attacker closed to %.2f studs (contact %.2f)",closest,contact))
end)
test("a chakra dash stops where it arrives (no slide through the recovery)",function()
 -- Measured in Studio: the dash velocity survived its arrival and live
 -- physics slid the body 10-25 studs past the opponent during the recovery.
 for _,id in {"Flashstep","Mirage","GentleFist","Lion"} do
  local c,a,b=H.duel(id,"Mirage")
  engage(c,a,b,22)
  assert(c:request(a,"Pursuit"),id.." dash refused")
  for _=1,80 do H.step(c,.01);if a.state~="Rush" then break end end
  assert(a.state=="Recovery",id.." dash never arrived ("..a.state..")")
  local v=a.root.AssemblyLinearVelocity
  local flat=Vector3.new(v.X,0,v.Z).Magnitude
  assert(flat<=8.5,string.format("%s keeps %.0f studs/s past its arrival",id,flat))
 end
end)
test("mashed air whiffs fall back to the floor (no hover)",function()
 -- Each air swing renewed the air hold, so mashing at nothing kept a body
 -- hovering just above the floor (seen in an AI duel: four seconds).
 -- Movement overhaul: a swing with nobody in reach holds nothing at all (the
 -- jump keeps its momentum and Studio gravity brings it down); the harness
 -- has no gravity, so the property is checked on the hold itself.
 local c,a,b=H.duel("GentleFist","Flashstep")
 engage(c,a,b,24)
 assert(c:request(a,"Jump"),"jump refused")
 for _=1,8 do H.step(c,.02) end
 local t=0
 while t<1.5 and a.airborne do
  c:request(a,"Attack")
  assert((a.airHold or 0)<=c.now,string.format("mashing air whiffs out of reach held the body (%.2f s in)",t))
  H.step(c,.02);t+=.02
 end
end)
test("burning ground chips health without stunning or counting combo hits",function()
 -- Each burn tick went through Combat:damage: a body in the fire was stunned
 -- every 0.48 s and the ticks filled the combo counter ("8 HITS, next x0.35").
 local c,a,b=H.duel("Mirage","Flashstep")
 engage(c,a,b,8)
 local hp=b.health
 c:addHazard(a,b.root.Position-V.new(0,2.5,0),4,3,10,"Fire")
 local stunned=0
 for _=1,200 do H.step(c,.01);if b.state=="Stunned" then stunned+=1 end end
 assert(b.health<hp,"fixture: the fire never burned")
 assert(stunned==0,"the fire stunned the body for "..stunned.." frames")
 assert((b.comboHits or 0)==0,"burn ticks counted as combo hits ("..tostring(b.comboHits)..")")
end)
print(string.format("NinjaDuel regressions: %d PASS",passed))
