-- Combat convergence breakthrough (docs/archive/requests/2026-10-25-combat-convergence-breakthrough.md):
-- the systemic fixes found in Studio frame-by-frame strips, held headless.
-- The look itself is judged in Studio; these guard the mechanics under it.
local H=require("./Harness")
local V=H.V
local Vector3=H.roblox.Vector3
local passed=0
local function test(name,fn)
 local ok,err=pcall(fn)
 if ok then passed+=1;print("PASS "..name)
 else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local Motion=H.load("Client/VelmoraMotionEngine")
local AXIS_Y=H.roblox.CFrame.identity.UpVector
local function frame(model,actor,dt)
 Motion.tick(dt or 1/60)
 return Motion.present(model,actor,{},dt or 1/60)
end
local function body(a,over)
 local out={fighterId=a.fighterId,state="Neutral",health=100,attackElapsed=0,reactionElapsed=0,airborne=false,
  velocity=Vector3.zero,speed=0,landing=false}
 for k,v in over or {} do out[k]=v end
 return out
end
local function deg(cf,axis) return math.deg(math.acos(math.clamp(cf:VectorToObjectSpace(AXIS_Y):Dot(axis or AXIS_Y),-1,1))) end

test("a jab to the body folds the whole body, not just the head (it reads at game speed)",function()
 -- (É9, 03/11) Measured from the fighter's own stance: the trunk (waist and
 -- hips) turned away from where it stood. The old bar read the absolute tilt
 -- (> 24 degrees from vertical, stance lean included), which only a leaning
 -- stance could meet once the reactions were drawn: Itachi stands upright
 -- (5 degrees), Sasuke leans 19. The bar is now Sasuke's drawn jab, the one
 -- filmed in Studio (12 degrees from his stance), for every fighter.
 local function turned(from,to) local _,an=(from:Inverse()*to):ToAxisAngle() return math.deg(math.abs(an)) end
 for _,id in {"Lion","Mirage","Legion","Copycat","Sand","Leaf","GentleFist"} do
  local c,a=H.duel(id,"Leaf")
  Motion.reset(a.model)
  for _=1,10 do frame(a.model,body(a)) end
  local waist0=a.model.joints.Waist and a.model.joints.Waist.Transform or CFrame.identity
  local root0=a.model.joints.Root.Transform
  local most=0
  for i=1,14 do
   frame(a.model,body(a,{reaction="HitStun",reactionElapsed=i/60,hitStrength=5/26,hitAngle=0,hitZone="body",hitKind="strike"}))
   local waist=a.model.joints.Waist and a.model.joints.Waist.Transform or CFrame.identity
   most=math.max(most,turned(waist0,waist)+turned(root0,a.model.joints.Root.Transform))
  end
  assert(most>=12,string.format("%s: a jab still barely moves the body (%.0f degrees from his stance)",id,most))
 end
end)

test("between two blows of a string the struck body does not flash back to its stance",function()
 local c,a=H.duel("Mirage","Leaf")
 Motion.reset(a.model)
 for _=1,10 do frame(a.model,body(a)) end
 for i=1,6 do frame(a.model,body(a,{reaction="HitStun",reactionElapsed=i/60,hitStrength=.3,hitAngle=0,hitZone="body",hitKind="strike"})) end
 local folded=deg(a.model.joints.Root.Transform)
 -- The server lets the stun lapse for two frames before the next hit.
 for _=1,2 do frame(a.model,body(a)) end
 local between=deg(a.model.joints.Root.Transform)
 assert(between>folded*.7,string.format("the body snapped back between hits (%.0f -> %.0f degrees)",folded,between))
end)

test("a knockback takes the body off its feet: thrown back nearly flat while it flies",function()
 local c,a=H.duel("Mirage","Leaf")
 Motion.reset(a.model)
 for _=1,10 do frame(a.model,body(a)) end
 local lowest=1
 for i=1,20 do
  frame(a.model,body(a,{reaction="Knockback",reactionElapsed=i/60,airborne=true,velocity=V.new(0,8,30),hitStrength=12/26,hitAngle=0,hitKind="strike"}))
  lowest=math.min(lowest,a.model.joints.Root.Transform:VectorToObjectSpace(AXIS_Y).Y)
 end
 assert(lowest<.75,string.format("the knocked-back body stays upright (up.y %.2f)",lowest))
end)

test("a body knocked along the floor lands and skids to a stop (no glide at standing height)",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,3,4));c:relocate(b,V.new(0,3,0))
 local Brawler=H.load("Server/Brawler")
 b.hitFrom=V.new(0,0,1)
 Brawler.react(c,b,"Knockback",V.new(0,4,-30),.6,a)
 local start=b.root.Position
 local last,lastStep=start,0
 for _=1,36 do H.step(c,1/60);lastStep=(b.root.Position-last).Magnitude;last=b.root.Position end
 assert(b.airborne==false,"the thrown body never touched the floor")
 local went=(b.root.Position-start).Magnitude
 assert(went<12,string.format("the body glided %.1f studs along the floor",went))
 assert(lastStep<30/60*.5,"the body still slides at full speed at the end of the throw")
end)

-- Studio's solver also moves every root by the velocity left on it; the
-- harness does not. Kinetic carry-over (a dash's speed after it ended) only
-- shows with it, so these cases step it by hand.
local function physicsStep(c,dt)
 H.step(c,dt)
 for _,actor in c.actors do
  local v=actor.root.AssemblyLinearVelocity
  if V.new(v.X,0,v.Z).Magnitude>.01 then
   actor.root.CFrame=H.C.new(actor.root.Position+V.new(v.X,0,v.Z)*dt)*actor.root.CFrame.Rotation
  end
 end
end

test("two dashes meeting stop at arm's length instead of merging the bodies",function()
 local c,a,b=H.duel("Leaf","Mist")
 c:relocate(a,V.new(0,3,9));c:relocate(b,V.new(0,3,-9))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
 a.locked=true;b.locked=true;a.chakra=100;b.chakra=100
 assert(c:rush(a),"setup: no dash");assert(c:rush(b),"setup: no second dash")
 local closest=99
 for _=1,40 do
  physicsStep(c,1/60)
  local d=a.root.Position-b.root.Position
  closest=math.min(closest,V.new(d.X,0,d.Z).Magnitude)
 end
 assert(closest>=2.4,string.format("the two bodies merged (%.2f studs root to root)",closest))
end)

test("a strike pressed out of a dash does not slide on into the opponent",function()
 local c,a,b=H.duel("Mist","Leaf")
 c:relocate(a,V.new(0,3,14));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 a.locked=true;a.chakra=100
 assert(c:rush(a),"setup: no dash")
 local n=0
 repeat physicsStep(c,1/60);n+=1 until n>60 or (V.new(a.root.Position.X,0,a.root.Position.Z)-V.new(0,0,0)).Magnitude<7
 local Brawler=H.load("Server/Brawler")
 assert(Brawler.start(c,a,"DashAttack")~=false,"setup: no strike")
 local closest=99
 for _=1,20 do
  physicsStep(c,1/60)
  local d=a.root.Position-b.root.Position
  closest=math.min(closest,V.new(d.X,0,d.Z).Magnitude)
 end
 assert(closest>=2.4,string.format("the dash speed carried the strike into the body (%.2f studs)",closest))
end)

test("a whiff over-reaches: the swing that met nothing carries the body past the contact",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,3,30));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 assert(c:request(a,"Attack"))
 local n=0
 repeat H.step(c,.01);n+=1 until a.state=="Recovery" or n>80
 assert(a.state=="Recovery" and a.attackWhiffed==true,"the empty swing was not flagged as a whiff")
 -- The look: the same recovery frame, landed vs whiffed.
 local function lean(whiffed)
  local c2,x=H.duel("Leaf","Mirage")
  Motion.reset(x.model)
  for _=1,10 do frame(x.model,body(x)) end
  for i=1,24 do frame(x.model,body(x,{state="Recovery",attackName="Light1",attackElapsed=.2+math.min(i,8)/100,whiffed=whiffed})) end
  local root=x.model.joints.Root.Transform
  return -root.Position.Z
 end
 local landedZ=lean(nil)
 local whiffZ=lean(true)
 assert(whiffZ>landedZ+.25,string.format("the whiffed body does not carry forward (%.2f vs %.2f)",whiffZ,landedZ))
end)

test("a substitution hop is a cut for the client (warp), not an 8-stud slide",function()
 local c,a,b=H.duel("Leaf","Mist")
 c:relocate(a,V.new(0,3,3));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 assert(c:request(a,"Attack"))
 local n=0
 repeat H.step(c,.01);n+=1 until b.reaction or n>60
 assert(b.reaction,"setup: the jab never landed")
 local warp=b.warpSerial or 0
 local from=b.root.Position
 assert(c:request(b,"Substitute"),"no substitution")
 assert((b.root.Position-from).Magnitude>4,"setup: the substitution did not hop")
 assert((b.warpSerial or 0)>warp,"the hop is not marked as a cut")
end)

test("a wall dive turns off the wall at a bounded rate (no 160 degree snap)",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 local wall=H.addWall(14)
 c:relocate(a,V.new(12,16,0));c:relocate(b,V.new(-8,3,0))
 -- Facing the wall, as during a wall run.
 a.root.CFrame=H.C.lookAt(a.root.Position,a.root.Position+V.new(1,0,0))
 a.wall={part=wall,normal=-V.xAxis,untilTime=c.now+1};a.airborne=true
 local before=a.root.CFrame.LookVector
 assert(c:request(a,"Attack"),"dive refused")
 assert(a.attackName=="WallDive","setup: not a dive")
 local most=0
 for _=1,10 do
  H.step(c,.01)
  most=math.max(most,math.deg(math.acos(math.clamp(a.root.CFrame.LookVector:Dot(before),-1,1))))
  before=a.root.CFrame.LookVector
 end
 local final=a.root.CFrame.LookVector
 H.clearWalls()
 assert(most<=2400*.01+1,string.format("the dive snapped %.0f degrees in 10 ms",most))
 assert(final.X<0,"the dive never turned toward the opponent")
end)

test("an air string keeps arm's length: the bodies (and a held blade) do not interpenetrate",function()
 local c,a,b=H.duel("Leaf","Mist")
 c:relocate(a,V.new(0,14,5.5));c:relocate(b,V.new(0,14,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 a.airborne=true
 local Brawler=H.load("Server/Brawler")
 Brawler.react(c,b,"Juggled",V.new(0,2,0),1.2,a)
 assert(c:request(a,"Attack"),"setup: no air swing")
 local closest=99
 for _=1,30 do
  H.step(c,.01)
  b.reactionVelocity=V.new(0,0,0)
  local d=a.root.Position-b.root.Position
  if math.abs(d.Y)<3 then closest=math.min(closest,V.new(d.X,0,d.Z).Magnitude) end
 end
 assert(closest>=3.2,string.format("the air swing pulled the body to %.2f studs root to root",closest))
end)

test("a punch at a body that stepped inside arm's length gives way instead of going through it",function()
 local function reach(gap)
  local c,x=H.duel("Flashstep","Mirage")
  Motion.reset(x.model)
  local root=x.model:FindFirstChild("HumanoidRootPart")
  local at=root.Position+root.CFrame.LookVector*gap
  for _=1,10 do frame(x.model,body(x,{lookAt=at})) end
  for i=1,10 do frame(x.model,body(x,{state="Active",attackName="Light1",attackElapsed=.1+i/200,lookAt=at})) end
  return x.model.joints.Root.Transform.Position.Z
 end
 local far,close=reach(5),reach(2.4)
 assert(close>far+.4,string.format("the hips do not give way at close range (%.2f vs %.2f)",close,far))
end)

test("a throw with the stick pushed back does not pass the held body through the thrower",function()
 local c,a,b=H.duel("GentleFist","Lavender")
 c:relocate(a,V.new(0,3,2.4));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
 assert(c:request(a,"Grab"),"setup: no grab")
 local n=0
 repeat H.step(c,.01);n+=1 until a.grabVictim or n>60
 assert(a.grabVictim,"setup: the grab did not hold")
 -- Stick pushed straight back (away from the held body).
 a.move=V.new(0,0,1)
 assert(c:request(a,"Attack"),"setup: no throw")
 local closest=99
 for _=1,60 do
  H.step(c,.01)
  local d=a.root.Position-b.root.Position
  if math.abs(d.Y)<3 then closest=math.min(closest,V.new(d.X,0,d.Z).Magnitude) end
 end
 assert(closest>=1.8,string.format("the thrown body went through the thrower (%.2f studs)",closest))
end)

test("a strike already out is committed: it does not steer onto a body that slipped aside",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,3,7));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 assert(c:request(a,"Heavy"))
 local n=0
 repeat H.step(c,.01);n+=1 until a.state=="Active" or n>80
 assert(a.state=="Active","the heavy never came out")
 local dir=a.travelDirection
 -- The body steps aside as the blow comes out.
 c:relocate(b,V.new(5,3,0))
 for _=1,6 do H.step(c,.01) end
 assert(a.travelDirection:Dot(dir)>.99,"the committed strike steered onto the moved body")
end)

test("a strike's startup turns the body at a bounded rate (no root snap)",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,3,0));c:relocate(b,V.new(5,3,0))
 -- Facing 90 degrees away from the opponent.
 a.root.CFrame=H.C.lookAt(a.root.Position,a.root.Position+V.new(0,0,-1))
 assert(c:request(a,"Attack"))
 local before=a.root.CFrame.LookVector
 H.step(c,.02)
 local turned=math.deg(math.acos(math.clamp(a.root.CFrame.LookVector:Dot(before),-1,1)))
 assert(turned<=900*.02+1,string.format("the startup snapped %.0f degrees in 20 ms",turned))
end)

test("an air swing holds the body for the swing, not through its recovery (no hover)",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,12,3));c:relocate(b,V.new(0,12,0))
 a.airborne=true
 assert(c:request(a,"Attack"))
 local spec=a.pending and a.pending.spec
 assert(spec and spec.air,"no air swing ("..tostring(a.attackName)..")")
 local hold=a.airHold-c.now
 assert(hold<=spec.startup+spec.active+.07,string.format("the air hold runs into the recovery (%.2f s)",hold))
end)

test("a blocked blow skids the guard back over several frames instead of moving it in one",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 c:relocate(a,V.new(0,3,2.25));c:relocate(b,V.new(0,3,-2.25))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
 assert(c:request(b,"Guard"));H.step(c,.3)
 assert(c:request(a,"Attack"))
 local start=b.root.Position
 local biggest,moved=0,0
 local last=b.root.Position
 for _=1,80 do
  H.step(c,.01)
  local step=(b.root.Position-last).Magnitude;last=b.root.Position
  biggest=math.max(biggest,step)
 end
 moved=(b.root.Position-start).Magnitude
 assert(moved>.2,"setup: the guard was not pushed (state "..tostring(b.state)..", blocked "..tostring(a.hitBlocked)..")")
 assert(biggest<moved*.6,string.format("the guard moved %.2f of %.2f studs in one frame",biggest,moved))
end)

test("a landed blow's spark sits on the struck side and height, not in the chest centre",function()
 local c,a,b=H.duel("Leaf","Mirage")
 c:relocate(a,V.new(0,3,3.6));c:relocate(b,V.new(0,3,0))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 local serial=c.impactSerial or 0
 assert(c:request(a,"Attack"))
 local hit
 for _=1,60 do
  H.step(c,.01)
  for _,impact in c.impacts or {} do if impact.serial>serial and impact.style=="light" then hit=impact end end
  if hit then break end
 end
 assert(hit,"setup: the jab never landed")
 local off=hit.position-b.root.Position
 assert(off.Z>.3,"the spark is not on the side facing the striker")
end)

test("identity in the exchange: Itachi's evasions are shorter, Zabuza's cleaver turns slower than Lee",function()
 local Fighters=H.load("Shared/Fighters")
 local all=Fighters
 assert((all.Mirage.DashScale or 1)<(all.Leaf.DashScale or 1)*.9,"Itachi's dodge is not more economical than Lee's")
 local c,z=H.duel("Mist","Leaf")
 local c2,l=H.duel("Leaf","Mirage")
 assert((z.def.StrikeTurnScale or 1)<(l.def.StrikeTurnScale or 1)*.8,"Zabuza's strikes swing round as fast as Lee's")
end)

-- (24/12, François: « un moteur de combat jouissif ») THE AVENGER first, the model for the
-- seven others: the button hammered, his four blows land far enough apart to be read
-- (they were .16 to .22 s apart), a body that guards as soon as it may takes the first
-- three and can still guard the finisher.
test("THE AVENGER's string: four blows one can read, true up to the third, the finisher can be guarded",function()
 local Brawler=H.load("Server/Brawler")
 local function hammer(guards)
  local c,a,b=H.duel("Lion","Leaf")
  c:relocate(a,V.new(0,3,2.2));c:relocate(b,V.new(0,3,-2.2))
  a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
  for _=1,10 do H.step(c,.02) end
  local t0,health,press=c.now,b.health,0
  local hits={}
  while c.now-t0<1.5 do
   if c.now-t0>=press then c:request(a,"Attack",a.root.CFrame.LookVector);press+=.06 end
   if guards and Brawler.recoverable(c,b) then c:request(b,"Guard",b.root.CFrame.LookVector) end
   H.step(c,1/60)
   if b.health<health-.01 then table.insert(hits,{at=c.now-t0,move=a.attackName,lost=health-b.health});health=b.health end
  end
  return hits
 end
 local free=hammer(false)
 assert(#free>=4 and free[4].move=="Light3","the four blows did not land: "..#free)
 for i=2,4 do
  local gap=free[i].at-free[i-1].at
  assert(gap>=.24 and gap<=.5,string.format("blow %d comes %.2f s after the one before",i,gap))
 end
 assert(free[4].at-free[3].at>free[3].at-free[2].at,"the finisher is not wound up longer")
 local held=hammer(true)
 assert(#held>=3 and held[3].move=="Light4","he was out of the string after "..#held.." blow(s)")
 assert(not held[4] or held[4].lost<free[4].lost*.5,"the finisher could not be guarded")
end)

-- (25/12, DEC-070: « les sept autres sur ce modèle ») The same promise for the eight kits,
-- each at its own pace: the quickest is still read, the slowest still holds.
test("the eight kits' strings: every blow read, none let go before the last, the last can be guarded, no two alike",function()
 local Brawler=H.load("Server/Brawler")
 local Fighters=H.load("Shared/Fighters")
 local paces={}
 for _,kit in H.load("Shared/BetaRoster") do
  local function hammer(guards)
   local c,a,b=H.duel(kit,if kit=="Leaf" then "Lion" else "Leaf")
   c:relocate(a,V.new(0,3,2.2));c:relocate(b,V.new(0,3,-2.2))
   a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
   for _=1,10 do H.step(c,.02) end
   local t0,health,press=c.now,b.health,0
   local hits={}
   while c.now-t0<1.7 do
    if c.now-t0>=press then c:request(a,"Attack",a.root.CFrame.LookVector);press+=.06 end
    if guards and Brawler.recoverable(c,b) then c:request(b,"Guard",b.root.CFrame.LookVector) end
    H.step(c,1/60)
    if b.health<health-.01 then table.insert(hits,{at=c.now-t0,lost=health-b.health});health=b.health end
   end
   return hits
  end
  local n=Fighters[kit].StringLength or 4
  local free,held=hammer(false),hammer(true)
  assert(#free>=n,kit..": "..#free.." blows out of "..n)
  local pace={}
  for i=2,n do
   local gap=free[i].at-free[i-1].at
   table.insert(pace,string.format("%.2f",gap))
   assert(gap>=.2 and gap<=.5,string.format("%s: blow %d comes %.2f s after the one before",kit,i,gap))
   if i<n then assert(held[i] and math.abs(held[i].at-free[i].at)<.05 and held[i].lost>free[i].lost*.8,kit..": he is let go before blow "..i) end
  end
  assert(free[n].at-free[n-1].at>=free[2].at-free[1].at+.05,kit..": the last blow is not wound up")
  assert(not held[n] or held[n].at>free[n].at+.05 or held[n].lost<free[n].lost*.5,kit..": the last blow cannot be guarded")
  local key=table.concat(pace," ")
  assert(not paces[key],kit.." has the rhythm of "..tostring(paces[key])..": "..key)
  paces[key]=kit
 end
end)

-- (25/12, François: « je ne vois pas du tout la différence entre nouveau et ancien rythme »)
test("a string climbs: each blow holds, kicks and sounds more than the one before, the last one for good",function()
 local P=H.load("Client/Presentation")
 local Camera=H.load("Client/Camera")
 assert(P.stepOf("Light1","light")==1 and P.stepOf("Light2","light")==2 and P.stepOf("Light4","light")==3,"the steps")
 assert(P.stepOf("Light3","light")=="last" and P.stepOf("Heavy","launcher")=="last" and P.stepOf(nil,"light")==1,"the last one")
 -- the client guesses the end of a string as what it is (it was played as a light blow)
 assert(P.guessStyle("Light1")=="light" and P.guessStyle("Light3")=="finisher" and P.guessStyle("Heavy")=="launcher" and P.guessStyle("nothing")=="light","the guess")
 -- the stop of both bodies
 local p={freeze={},hitstop=P.hitstop}
 local last=0
 for _,step in {1,2,3,"last"} do
  p.freeze={}
  local stop=p:hitstop({human=false,bot=true},if step=="last" then "finisher" else "light",nil,10,step)
  assert(stop>last,"blow "..tostring(step).." holds no longer than the one before");last=stop
 end
 assert(last<=.2,"the fight stands still")
 p.freeze={};assert(p:hitstop({bot=true},"block",nil,10,nil)==P.STOP.block,"a guard climbs")
 -- the lens: on the very frame, held with the bodies, back to rest, never upside down
 local before=0
 for _,step in {1,2,3,"last"} do
  local b=Camera.BEATS[step]
  assert(b.push>before and b.fov>=1.5 and b.roll<=3,"the beat of blow "..tostring(step));before=b.push
  assert(Camera.beat(b,0)==1 and Camera.beat(b,b.hold)==1 and Camera.beat(b,b.hold+b.time)==0 and Camera.beat(b,-1)==0,"its shape")
  for i=0,40 do local k=Camera.beat(b,i/40);assert(k<=1 and k>=-.25,"the rebound throws the lens") end
 end
 assert(Camera.draw(0,.2)==0 and Camera.draw(.2,.2)==1 and Camera.draw(.2+Camera.DRAW.over,.2)==0,"the draw back before the last one")
 local cam=setmetatable({},{__index=Camera})
 cam:strike(1,false,5);local s1=cam.beatNow.side;cam:strike(2,false,5.2)
 assert(cam.beatNow.side==-s1,"it leans to the same side twice")
 local into=cam:beating(5.2);cam:strike(2,true,6);local away=cam:beating(6)
 assert(into>0 and away<0,"struck, the lens is thrown back")
 cam.calm=true;cam:strike("last",false,7);local push,roll=cam:beating(7)
 assert(push<Camera.BEATS.last.push*.4 and roll==0,"EFFECTS: LOW keeps the lens calm")
 cam:windup(8,.2);assert(cam.drawNow==nil,"nor drawn back")
end)

test("a fast click waits behind the blow on its way: no contact drawn for one that never was",function()
 local P=H.load("Client/Presentation")
 local p={at=10,serial=4,busy=.3}
 assert(P.waits(p,4,10.18),"the same blow guessed twice")
 assert(not P.waits(p,5,10.18),"the server has shown it: the next one is free")
 assert(not P.waits(p,4,10.31) and not P.waits(nil,4,10),"over, or nothing on its way")
 -- the server: the end of a string is one, however deep in a combo
 local src=require("@lune/fs").readFile("src/Server/Combat.luau")
 assert(string.find(src,'elseif weight>=20 or ends then "finisher"',1,true),"a last blow scaled down is a light one again")
end)

-- (25/12, measured in Studio on fast clicks, the computer loaded) the last blow of a string was
-- heard and seen twice: the server's contact came first, then the one the screen had guessed;
-- and the lens did not draw back when the server had started the blow before the screen.
test("a blow is played once, whether the screen or the server is first; the last one draws the lens back either way",function()
 local P=H.load("Client/Presentation")
 local function screen()
  local got={beats={},draws={}}
  local p=setmetatable({clocks={},last={},freeze={},smooth={},impactSerial=0,impactEpoch=1,packetEpoch=1,
   fx={sync=function() end,impact=function() end,reset=function() end},bodies={reset=function() end}},{__index=P})
  local camera={strike=function(_,step) table.insert(got.beats,step) end,windup=function(_,at,contact) table.insert(got.draws,contact) end}
  p.camera=camera
  return p,camera,got
 end
 local me,them=H.V.new(0,3,0),H.V.new(0,3,-4)
 local function packet(serial,name,style)
  return {phase="Duel",epoch=1,impactSerial=serial,human={id="me",fighterId="Lion",state="Active",health=100},bot={id="him",state="Neutral",health=100},
   impacts={{serial=serial,style=style,name=name,victim="him",position=them}}}
 end
 -- the server first: its contact plays, the one on its way here is spent
 local p,camera,got=screen()
 p.strikeGuess={name="Light3",at=os.clock(),contact=.2,reach=9}
 P.impacts(p,packet(1,"Light3","finisher"),camera)
 assert(#got.beats==1 and got.beats[1]=="last","the server's contact is not played: "..#got.beats)
 assert(P.localContact(p,packet(1,"Light3","finisher"),me,them,os.clock()+.21)==nil,"and it is played again here")
 -- the screen first: the server's contact, even held back by the network, adds nothing
 for _,late in {.05,.7} do
  p,camera,got=screen()
  p.localHit={at=os.clock()-late,name="Light1",style="light",position=them,step=1}
  P.impacts(p,packet(1,"Light1","light"),camera)
  assert(#got.beats==0 and p.localHit.used,"heard twice, "..late.." s late")
 end
 -- (26/12, seen in Studio) a palm is a blow too: GentleFist's first one was seen and heard twice, a tenth of a second apart
 p,camera,got=screen()
 p.localHit={at=os.clock()-.08,name="Light1",style="light",position=H.V.new(0,4,-3),step=1,seen=true}
 local palm=packet(1,"Light1","palm")
 P.impacts(p,palm,camera)
 assert(p.localHit.used and palm.impacts[1].position.Y==4,"a palm is played over the blow already seen")
 -- and a move that lets go of something as it lands (Mirage's needle) is one blow; at another moment it is another one
 for _,later in {0,.2} do
  p,camera,got=screen()
  local two=packet(2,"Light2","light")
  two.impacts={{serial=1,at=5,style="light",name="Light2",victim="him",owner="me",position=them},{serial=2,at=5+later,style="light",name="Light2",victim="him",position=them}}
  P.impacts(p,two,camera)
  assert(#got.beats==(if later==0 then 1 else 2),"one blow heard "..#got.beats.." times")
 end
 -- another blow is another blow
 p,camera,got=screen()
 p.localHit={at=os.clock()-.7,name="Light1",style="light",position=them,step=1}
 p.strikeGuess={name="Light4",at=os.clock(),contact=.1,reach=9}
 P.impacts(p,packet(1,"Light2","light"),camera)
 assert(#got.beats==1 and got.beats[1]==2 and not p.strikeGuess.checked,"the next blow is taken for the last one")
 -- the lens draws back for the last one only, and never without the time to see it
 p,camera,got=screen()
 assert(not P.drawBack(p,"Light1",0,.2) and not P.drawBack(p,"Light3",0,.08) and #got.draws==0,"drawn back for nothing")
 assert(P.drawBack(p,"Light3",0,P.contactOf("Light3","Lion")) and got.draws[1]>=.12,"the last one is not wound up")
 local source=require("@lune/fs").readFile("src/Client/Presentation.luau")
 assert(string.find(source,"self:drawBack(actor.attackName,clock.attackAt,",1,true),"the server's own start does not draw it back")
end)

print(string.format("NinjaDuel combat feel (convergence): %d PASS (headless; the look is a Studio check)",passed))
