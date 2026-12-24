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

test("K in Studio: the rhythm before and the new one, in the very tables the fight reads",function()
 local R=H.load("Shared/DevRhythm")
 local Fighters=H.load("Shared/Fighters")
 local t=Fighters.Lion.AttackProfile
 local now=t.Light1
 R.set(Fighters,true)
 assert(Fighters.Lion.AttackProfile==t and t.Light1.startup==.9 and t.Light4==nil,"the old rhythm")
 R.set(Fighters,false)
 assert(t.Light1==now and t.Light4 and t.Light1.stun==.7,"the new rhythm is not given back")
end)

print(string.format("NinjaDuel combat feel (convergence): %d PASS (headless; the look is a Studio check)",passed))
