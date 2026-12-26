-- Animation presentation contract. These checks are what "looks like a fighting
-- game" reduces to mechanically: distinct stances per fighter, direction-aware
-- reactions, no impossible joint angles, and — the important one — no visible
-- snap between any two states across a whole fight.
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
-- Rotation measurement. This host runtime mirrors one CFrame basis axis, so
-- matrix traces and ToOrientation are both unreliable; transforming a fixed
-- reference axis with VectorToObjectSpace is exact. Each joint is measured on two
-- independent axes, which removes the ambiguity of a single axis.
local AXIS_X=H.roblox.CFrame.identity.RightVector
local AXIS_Y=H.roblox.CFrame.identity.UpVector
local function axisAngles(c)
 local x=c:VectorToObjectSpace(AXIS_X)
 local y=c:VectorToObjectSpace(AXIS_Y)
 return math.acos(math.clamp(x.X,-1,1)),math.acos(math.clamp(y.Y,-1,1))
end
local function angle(joint) return axisAngles(joint.Transform) end
local function tiltOf(joint)
 local x,y=axisAngles(joint.Transform)
 return math.abs(x)+math.abs(y)
end
-- A frozen copy of every joint transform, used to diff two presented frames.
local function snapshot(model)
 local out={}
 for key,joint in model.joints do out[key]=joint.Transform end
 return out
end
-- Largest single-frame change over every joint, in degrees.
local function maxDelta(a,b)
 local worst=0
 for key,transform in a do
  local other=b[key]
  if other then
   local x1,y1=axisAngles(transform)
   local x2,y2=axisAngles(other)
   local d=math.max(math.abs(x1-x2),math.abs(y1-y2))
   worst=math.max(worst,math.deg(d))
  end
 end
 return worst
end
-- Mirrors Presentation:update: one clock tick, then one presented frame.
local function frame(model,actor,clock,dt)
 Motion.tick(dt or 1/60)
 return Motion.present(model,actor,clock,dt or 1/60)
end
local function body(actor,overrides)
 local out={fighterId=actor.fighterId,state=actor.state,reaction=actor.reaction,health=actor.health,
  attackName=actor.attackName,attackElapsed=0,reactionElapsed=0,airborne=actor.airborne,
  velocity=actor.velocity or Vector3.zero,hitAngle=0,hitStrength=.5,groundPose=nil,
  speed=actor.speed or (actor.velocity and actor.velocity.Magnitude) or 0,landing=false}
 for k,v in overrides or {} do out[k]=v end
 return out
end

test("every pose stays inside human joint limits",function()
 for _,fighter in {"Flashstep","Mirage","GentleFist","Lion","Sand","Leaf","Gale"} do
  local c,a=H.duel(fighter,if fighter=="Flashstep" then "Mirage" else "Flashstep")
  local actors={
   body(a,{}),
   body(a,{velocity=V.new(0,0,30)}),
   body(a,{velocity=V.new(0,0,-30)}),
   body(a,{velocity=V.new(26,0,0)}),
   body(a,{airborne=true,velocity=V.new(0,60,0)}),
   body(a,{airborne=true,velocity=V.new(0,-60,0)}),
   body(a,{airborne=true,velocity=V.new(0,0,0)}),
   body(a,{reaction="Launched",airborne=true,reactionElapsed=.2}),
   body(a,{reaction="Knockback",airborne=true,reactionElapsed=.2}),
   body(a,{reaction="Juggled",airborne=true,reactionElapsed=.15}),
   body(a,{reaction="HitStun",reactionElapsed=.05,hitStrength=1}),
   body(a,{reaction="HitStun",reactionElapsed=.04,hitStrength=1,hitZone="head",hitTwist=-1}),
   body(a,{reaction="HitStun",reactionElapsed=.04,hitStrength=1,hitZone="legs",hitTwist=1}),
   body(a,{reaction="HitStun",reactionElapsed=.04,hitStrength=1,hitZone="body",hitAngle=180}),
   body(a,{reaction="Knockdown",airborne=true,reactionElapsed=.12,hitKind="sweep"}),
   body(a,{reaction="Knockdown",airborne=true,reactionElapsed=.3,hitKind="heavy",hitTwist=-1}),
   body(a,{reaction="Spiked",airborne=true,reactionElapsed=.1}),
   body(a,{reaction="Launched",airborne=true,reactionElapsed=.05,hitZone="chin",hitKind="launch"}),
   body(a,{reaction="WallSplat",reactionElapsed=.02}),
   body(a,{reaction="WallSplat",reactionElapsed=.1}),
   body(a,{state="Dodging",velocity=V.new(0,0,20)}),
   body(a,{state="Dodging",velocity=V.new(20,0,0)}),
   body(a,{state="Dodging",velocity=V.new(0,0,-20)}),
   body(a,{groundPose="Knockdown",reaction="Knockdown"}),
   body(a,{groundPose="Splat",reaction="WallSplat"}),
   body(a,{groundPose="Wakeup",reaction="Wakeup",reactionElapsed=.1}),
  }
  for index,actor in actors do
   Motion.reset(a.model)
   for tick=1,40 do
    if actor.state=="Dodging" then
     Motion.defense(a.model,actor,1/60)
    elseif actor.groundPose then
     Motion.defense(a.model,actor,1/60)
    elseif actor.reaction then
     Motion.defense(a.model,actor,1/60)
    elseif actor.airborne then
     Motion.locomotion(a.model,0,true,actor.velocity,fighter,1/60,actor)
    else
     Motion.locomotion(a.model,actor.velocity.Magnitude,false,actor.velocity,fighter,1/60,actor)
    end
    for key,joint in a.model.joints do
     local x,y,z=joint.Transform:ToOrientation()
     assert(x==x and y==y and z==z,"non-finite rotation in pose "..index)
    end
   end
   -- No joint may end up folded past a right angle against its rest direction.
   for key,joint in a.model.joints do
    assert(tiltOf(joint)<math.pi*1.4,"pose "..index.." left "..key.." at "..string.format("%.0f",math.deg(tiltOf(joint))).." deg")
   end
  end
  for _,style in {"light","finisher","launcher","slam"} do
   Motion.reset(a.model)
   for _=1,60 do Motion.ko(a.model,style,1/60) end
   for key,joint in a.model.joints do
    assert(tiltOf(joint)<math.pi*1.4,"KO "..style.." left "..key.." over-rotated")
   end
  end
 end
end)
test("every strike of every fighter stays finite and inside joint limits through its timeline",function()
 local names={"LionBarrage","Rasengan","RasenganDrop","PrimaryLotus","HiddenLotus","LeafHeel"}
 for name in H.Attacks do table.insert(names,name) end
 for _,fighter in {"Flashstep","Mirage","GentleFist","Lion","Sand","Leaf","Gale"} do
  local c,a=H.duel(fighter,"Mirage")
  for _,name in names do
   Motion.reset(a.model)
   for step=0,40 do
    Motion.pose(a.model,name,step*.03,fighter,1/60)
    for key,joint in a.model.joints do
     local x,y,z=joint.Transform:ToOrientation()
     assert(x==x and y==y and z==z,fighter.." "..name.." non-finite at "..step)
    end
   end
   for key,joint in a.model.joints do
    assert(tiltOf(joint)<math.pi*1.4,fighter.." "..name.." left "..key.." at "..string.format("%.0f",math.deg(tiltOf(joint))).." deg")
   end
  end
 end
end)
test("idle stances differ per fighter and read as combat stances",function()
 local poses={}
 for _,fighter in {"Flashstep","Mirage"} do
  local c,a=H.duel(fighter,if fighter=="Flashstep" then "Mirage" else "Flashstep")
  Motion.reset(a.model)
  local clock={attackElapsed=0,reactionElapsed=0}
  for _=1,60 do
   frame(a.model,body(a,{velocity=Vector3.zero,speed=0}),clock,1/60)
  end
  poses[fighter]=snapshot(a.model)
  -- A combat stance is not a T-pose or a neutral skeleton.
  local posed=0
  for _,transform in poses[fighter] do
   local x,y=axisAngles(transform)
   if math.max(x,y)>.06 then posed+=1 end
  end
  assert(posed>=4,fighter.." idle stance barely poses the body ("..posed.." joints)")
 end
 local different=0
 for key,transform in poses.Flashstep do
  if not transform:FuzzyEq(poses.Mirage[key],.02) then different+=1 end
 end
 assert(different>=4,"the two fighters idle near-identically ("..different.." joints differ)")
end)
test("forward, backward and strafe locomotion are visibly different",function()
 local c,a=H.duel("Flashstep","Mirage")
 -- Drive the public entry point so the simulated stride clock advances exactly
 -- as it does in a real frame loop.
 local function settle(velocity)
  Motion.reset(a.model)
  local clock={attackElapsed=0,reactionElapsed=0}
  for _=1,60 do
   local actor=body(a,{velocity=velocity,speed=velocity.Magnitude})
   frame(a.model,actor,clock,1/60)
  end
  return snapshot(a.model)
 end
 local forward=settle(V.new(0,0,30))
 local backward=settle(V.new(0,0,-18))
 local strafe=settle(V.new(24,0,0))
 local idle=settle(Vector3.zero)
 local function diff(x,y)
  local n=0
  for key,t in x do if not t:FuzzyEq(y[key],.03) then n+=1 end end
  return n
 end
 assert(diff(forward,backward)>=3,"forward and backward movement share a pose")
 assert(diff(forward,strafe)>=3,"forward and strafe share a pose")
 assert(diff(idle,forward)>=3,"idle and running share a pose")
 assert(diff(backward,idle)>=3,"backing off looks identical to standing still")
end)
test("hit reactions answer the incoming direction",function()
 local c,a=H.duel("Flashstep","Mirage")
 local function reaction(angle,strength,kind)
  Motion.reset(a.model)
  local actor=body(a,{reaction=kind or "HitStun",hitAngle=angle,hitStrength=strength or .8,reactionElapsed=.06})
  for _=1,10 do Motion.defense(a.model,actor,1/60) end
  return snapshot(a.model)
 end
 local front=reaction(0)
 local back=reaction(180)
 local right=reaction(90)
 local left=reaction(-90)
 local function diff(x,y)
  local n=0
  for key,t in x do if not t:FuzzyEq(y[key],.02) then n+=1 end end
  return n
 end
 assert(diff(front,back)>=3,"a hit from behind looks like a hit from the front")
 assert(diff(right,left)>=2,"left and right hits are indistinguishable")
 local light=reaction(0,.15)
 local heavy=reaction(0,1)
 assert(diff(light,heavy)>=2,"a heavy hit is not more violent than a light one")
 -- Air reactions must not share the ground stance.
 local launch=reaction(0,.9,"Launched")
 Motion.reset(a.model)
 local airborne=body(a,{airborne=true,velocity=V.new(0,40,0)})
 for _=1,10 do Motion.locomotion(a.model,0,true,airborne.velocity,"Flashstep",1/60,airborne) end
 assert(diff(launch,snapshot(a.model))>=3,"a launched body looks like a neutral airborne body")
end)
test("the whole fight presents without a single snap between states",function()
 -- Drive the real presentation contract through the real state machine and
 -- measure the largest per-frame joint change. This is the automated form of
 -- "no visible snap between transitions".
 for _,fighter in {"Flashstep","Mirage"} do
  local other=if fighter=="Flashstep" then "Mirage" else "Flashstep"
  local c,a,b=H.duel(fighter,other)
  local clock={attackAt=0,reactionAt=0,attackElapsed=0,reactionElapsed=0}
  local previous=nil
  local worst=0
  local worstAt=""
  local seen={}
  local function present()
   local velocity=a.root.AssemblyLinearVelocity
   local visual=body(a,{velocity=velocity,speed=velocity.Magnitude,attackName=a.attackName,state=a.state,
    reaction=a.reaction,hitAngle=a.hitAngle or 0,hitStrength=a.hitStrength or .4,groundPose=a.groundPose,
    koStyle=a.koStyle,landStrong=a.model:GetAttribute("MovementHardLanding")==true,landing=false})
   local phase=frame(a.model,visual,clock,1/60)
   seen[phase]=(seen[phase] or 0)+1
   local current=snapshot(a.model)
   if previous then
    local delta=maxDelta(previous,current)
    if delta>worst then
     worst=delta;worstAt=phase.." @"..a.state.."/"..tostring(a.reaction).."/"..tostring(a.attackName)
     if delta>34 then
      for key,transform in previous do
       local x1,y1=axisAngles(transform)
       local x2,y2=axisAngles(current[key])
       local d=math.deg(math.max(math.abs(x1-x2),math.abs(y1-y2)))
       if d>15 then print(string.format("   >%s %.1f deg  el=%.3f",key,d,clock.attackElapsed or 0)) end
      end
     end
     local worstJoint,wj="",0
     for key,transform in previous do
      local x1,y1=axisAngles(transform)
      local x2,y2=axisAngles(current[key])
      local d=math.deg(math.max(math.abs(x1-x2),math.abs(y1-y2)))
      if d>wj then wj=d;worstJoint=key end
     end
    end
   end
   previous=current
  end
  local function advance(seconds)
   for _=1,math.ceil(seconds/0.01) do
    c:update(.01,c.now+.01)
    if clock.attackName~=a.attackName then clock.attackName=a.attackName;clock.attackAt=c.now end
    clock.attackElapsed=if a.attackName then c.now-clock.attackAt else 0
    if clock.reaction~=a.reaction then clock.reaction=a.reaction;clock.reactionAt=c.now end
    clock.reactionElapsed=if a.reaction then c.now-clock.reactionAt else 0
    present()
   end
  end
  -- Locomotion, direction changes, a combo, a dodge, a launcher, pursuit, air,
  -- slam, knockdown, wakeup and finally a KO.
  a.move=V.new(1,0,0);advance(.4)
  a.move=V.new(0,0,-1);advance(.4)
  a.move=V.new(-1,0,0);advance(.4)
  a.move=Vector3.zero;advance(.2)
  c:request(a,"Attack");advance(.4)
  c:request(a,"Dodge");advance(.6)
  c:relocate(a,c.match.origin+V.new(0,3,3));c:relocate(b,c.match.origin+V.new(0,3,-3))
  a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
  c:request(a,"Attack");advance(.4)
  c:request(a,"Attack");advance(.4)
  c:request(a,"Heavy");advance(.6)
  c:request(a,"Pursuit");advance(.5)
  c:request(a,"Attack");advance(.4)
  c:request(a,"Heavy");advance(1.4)
  c:damage(a,b,999,false,true);advance(1.8)
  assert(seen.attack and seen.locomotion,"the fight never presented an attack or locomotion")
  -- Strikes may whip at up to 38 deg per 60 Hz frame (2280 deg/s: a fast kick,
  -- not a teleport); anything above that is a pose snapping into place.
  assert(worst<39,"a snap of "..string.format("%.1f",worst).." deg/frame at "..worstAt)
 end
end)
test("knockdown, wakeup and reset leave no broken animation state",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 c:relocate(a,c.match.origin+V.new(0,3,3));c:relocate(b,c.match.origin+V.new(0,3,-3))
 a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
 b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
 local clock={attackElapsed=0,reactionElapsed=0}
 local branch
 local function present()
  local velocity=b.root.AssemblyLinearVelocity
  branch=frame(b.model,body(b,{velocity=velocity,speed=velocity.Magnitude,
   attackName=b.attackName,state=b.state,reaction=b.reaction,groundPose=b.groundPose,
   hitAngle=b.hitAngle or 0,hitStrength=b.hitStrength or .5}),clock,1/60)
 end
 local Brawler=H.load("Server/Brawler")
 Brawler.react(c,b,"Knockdown",Vector3.zero,.5,a)
 assert(b.groundPose=="Knockdown","knockdown did not declare a ground pose")
 assert(b.groundSide==1 or b.groundSide==-1,"knockdown did not pick a roll side")
 -- While knocked down the presentation must choose the grounded branch, never
 -- the air reaction: a body on the floor is not an airborne body.
 for _=1,30 do c:update(.01,c.now+.01);present() end
 assert(b.reaction=="Knockdown","the knockdown ended early")
 assert(b.airborne==false,"a landed knockdown was still reported airborne")
 assert(branch=="ground","a knocked-down body presented as "..tostring(branch))
 -- Wake-up resolves back into a playable state and drops its ground pose.
 for _=1,60 do c:update(.01,c.now+.01);present() end
 assert(b.reaction==nil or b.reaction=="Wakeup","wakeup never resolved: "..tostring(b.reaction))
 if b.reaction==nil then assert(b.groundPose==nil,"a recovered body kept its ground pose") end
 assert(b.health>0 and b.state~="Defeated","the knockdown left the body in a broken state")
 -- Hard reset clears every joint and leaves no orphaned swing state.
 Motion.reset(a.model)
 Motion.reset(b.model)
 for _,actor in {a,b} do
  for key,joint in actor.model.joints do
   local x,y=axisAngles(joint.Transform)
   assert(math.max(x,y)<1e-4,"reset left "..key.." deformed on "..actor.id)
  end
  assert(actor.pending==nil and actor.reaction==nil,"reset left "..actor.id.." reactive")
 end
end)
test("a KO settles by the blow that ended it",function()
 local c,a,b=H.duel("Flashstep","Mirage")
 local function koPose(style)
  Motion.reset(a.model)
  for _=1,90 do frame(a.model,body(a,{health=0,koStyle=style,velocity=Vector3.zero}),
   {attackElapsed=0,reactionElapsed=0},1/60) end
  return snapshot(a.model)
 end
 local light=koPose("light")
 local slam=koPose("slam")
 local launcher=koPose("launcher")
 local finisher=koPose("finisher")
 local function diff(x,y)
  local n=0
  for key,transform in x do
   local x1,y1=axisAngles(transform)
   local x2,y2=axisAngles(y[key])
   if math.max(math.abs(x1-x2),math.abs(y1-y2))>.03 then n+=1 end
  end
  return n
 end
 assert(diff(light,finisher)>=3,"a light KO and a finisher KO are the same collapse")
 assert(diff(slam,launcher)>=3,"a slam KO and a launcher KO are the same collapse")
 -- A defeated body must not hold a neutral standing pose.
 for _,pose in {light,slam,launcher,finisher} do
  local upright=0
  for key,transform in pose do
   local x,y=axisAngles(transform)
   if math.max(x,y)<.05 then upright+=1 end
  end
  assert(upright<8,"a KO pose leaves most of the body upright ("..upright.." joints at rest)")
 end
end)
test("weapons follow the hand and only appear for their own moves",function()
 local c,a=H.duel("Flashstep","Mirage")
 local function state(actor)
  Motion.weapon(a.model,body(a,actor))
  return Motion.weaponState(a.model)
 end
 local idle=state({attackName=nil,state="Neutral",attackElapsed=0})
 assert(idle.count>0,"no weapon was ever created for the fighter")
 assert(not idle.visible,"the weapon stayed out while idle")
 local cut=state({attackName="Light1",state="Active",attackElapsed=.12})
 assert(cut.visible,"no kunai visible during a kunai attack")
 local kick=state({attackName="Light3",state="Active",attackElapsed=.12})
 assert(not kick.visible,"the weapon appeared for a move that does not use it")
 -- Released after the follow-through, not clipped away mid-swing.
 local late=state({attackName="Light1",state="Recovery",attackElapsed=.9})
 assert(not late.visible,"the weapon stayed out past its swing")
 -- The other fighter uses the other hand and its own move list.
 local d,b=H.duel("Mirage","Flashstep")
 Motion.weapon(b.model,body(b,{attackName="Light2",state="Active",attackElapsed=.14}))
 local shuriken=Motion.weaponState(b.model)
 assert(shuriken.visible,"no shuriken visible during Itachi's throw")
 -- A move that is not a throw must not leave the shuriken hanging in the hand.
 -- Slam is a body move for both fighters.
 Motion.weapon(b.model,body(b,{attackName="Slam",state="Active",attackElapsed=.14}))
 assert(not Motion.weaponState(b.model).visible,"a body move kept the shuriken out")
end)
test("planted feet stay put in the world while walking, strafing, stopping and turning; a sprint stance never flickers",function()
 local root={CFrame=H.C.lookAt(V.new(0,3,0),V.new(1,3,0))}
 local char={FindFirstChild=function(_,name) if name=="HumanoidRootPart" then return root end return nil end}
 local base={rf={x=.2,z=.7},lf={x=-.1,z=-.7}}
 local dt=1/60
 local lastWorld={}
 local planted={}
 local steps=0
 local worstSlide=0
 local worstReach=0
 local worstGlide=0
 local stanceFrames={}
 local shortestStance=math.huge
 local segments={{V.new(18,0,0),1.5,0},{V.new(38,0,0),1,0},{V.new(0,0,15),1,0},{V.new(-12,0,0),.8,0},{V.zero,.8,0},{V.zero,1,2.5}}
 for _,seg in segments do
  local velocity,duration,turn=seg[1],seg[2],seg[3]
  for _=1,math.floor(duration/dt) do
   Motion.tick(dt)
   local look=root.CFrame.LookVector
   local yaw=math.atan2(-look.X,-look.Z)+turn*dt
   local pos=root.CFrame.Position+velocity*dt
   root.CFrame=H.C.new(pos)*H.C.Angles(0,yaw,0)
   local rf,lf=Motion._stepFeet(char,base,velocity,dt)
   for side,f in {R=rf,L=lf} do
    local sign=if side=="R" then 1 else -1
    local world=root.CFrame:PointToWorldSpace(V.new(.5*sign+f.x,Motion._ankleY+f.y,f.z))
    local isPlanted=f.toe==0
    if isPlanted and planted[side] and lastWorld[side] then
     local slide=(world-lastWorld[side]).Magnitude
     if velocity.Magnitude<28 then worstSlide=math.max(worstSlide,slide)
     else worstGlide=math.max(worstGlide,slide/(velocity.Magnitude*dt)) end
    end
    -- Sprint: count how many frames each stance lasts.
    -- (Only stances that begin at sprint speed: one already under way when the
    -- speed changed is not a sprint stance.)
    if velocity.Magnitude>=28 then
     if isPlanted and not planted[side] then stanceFrames[side]=1
     elseif isPlanted and stanceFrames[side] then stanceFrames[side]+=1
     elseif not isPlanted and stanceFrames[side] then shortestStance=math.min(shortestStance,stanceFrames[side]);stanceFrames[side]=nil end
    else stanceFrames[side]=nil end
    if not isPlanted and planted[side] then steps+=1 end
    planted[side]=isPlanted;lastWorld[side]=world
    worstReach=math.max(worstReach,math.sqrt(f.x*f.x+f.z*f.z))
   end
  end
 end
 assert(worstSlide<.05,string.format("a planted foot slid %.3f studs in one frame",worstSlide))
 -- At sprint speed a world-locked foot would sweep under the body in 2-3
 -- frames (read as a teleport); it stays down >= 4 frames and glides slower
 -- than half the body speed instead.
 assert(shortestStance>=4 and shortestStance<math.huge,"a sprint stance lasted only "..tostring(shortestStance).." frames")
 assert(worstGlide<.5,string.format("a sprint stance foot glided at %.2f of the body speed",worstGlide))
 assert(steps>=10,"the feet barely stepped ("..steps..")")
 assert(worstReach<2.2,string.format("a foot was left %.2f studs from its hip",worstReach))
end)

test("lateral steps carry alternating upper-body counter-motion",function()
 local root={CFrame=H.C.new(0,3,0),FindFirstChild=function() return nil end}
 local char={FindFirstChild=function(_,name) return if name=="HumanoidRootPart" then root else nil end}
 local low,high=math.huge,-math.huge
 for _=1,180 do
  local velocity=V.new(12,0,0)
  root.CFrame+=velocity/60
  Motion.tick(1/60)
  local _,_,_,swing=Motion._stepFeet(char,{rf={},lf={}},velocity,1/60)
  low=math.min(low,swing);high=math.max(high,swing)
 end
 assert(low<-.1 and high>.1,"strafe has no alternating counter-motion: "..low.." / "..high)
end)

test("leaving a run preserves the airborne foot before settling",function()
 local root={CFrame=H.C.new(0,3,0)}
 local char={FindFirstChild=function(_,name) return if name=="HumanoidRootPart" then root else nil end}
 local base={rf={},lf={}}
 local before
 for _=1,120 do
  root.CFrame+=V.new(0,0,-30/60)
  Motion.tick(1/60)
  local r,l=Motion._stepFeet(char,base,V.new(0,0,-30),1/60)
  if r.y>.6 or l.y>.6 then before={r,l};break end
 end
 assert(before,"run never lifted a foot")
 local r,l=Motion._stepFeet(char,base,V.zero,0,"attack")
 for index,f in {r,l} do
  local prev=before[index]
  assert((V.new(f.x,f.y,f.z)-V.new(prev.x,prev.y,prev.z)).Magnitude<.001,"run exit snapped the foot to the floor")
 end
 for _=1,30 do Motion.tick(1/60);r,l=Motion._stepFeet(char,base,V.zero,1/60) end
 assert(math.abs(r.y)<.001 and math.abs(l.y)<.001,"feet did not settle after stopping")
end)

test("a hard reset forgets old foot anchors and swing progress",function()
 local root={CFrame=H.C.new(0,3,0),FindFirstChild=function() return nil end}
 local char={FindFirstChild=function(_,name) return if name=="HumanoidRootPart" then root else nil end}
 local base={rf={x=.2,z=.7},lf={x=-.1,z=-.7}}
 for _=1,35 do
  root.CFrame+=V.new(20/60,0,0)
  Motion.tick(1/60);Motion._stepFeet(char,base,V.new(20,0,0),1/60)
 end
 Motion.reset(char)
 local r,l=Motion._stepFeet(char,base,V.zero,1/60)
 for side,f in {rf=r,lf=l} do
  assert(math.abs(f.x-base[side].x)<.001 and math.abs(f.z-base[side].z)<.001,"reset kept an old foot anchor")
  assert(math.abs(f.y)<.001 and f.toe==0,"reset kept a foot in flight")
 end
end)

test("a palm, a chakra-point hit and a side kick each land differently on the body",function()
 -- Convergence 2 (phase 7): every standing hit used to answer with the same
 -- fold whatever struck it (a Gentle Fist palm read as a jab to the face).
 -- (DEC-030) Every fighter now plays the shared authored reactions (chosen by
 -- zone); the kind of blow still modulates them (authoredReaction).
 local c,a=H.duel("Mirage","GentleFist")
 local function reaction(kind,angle)
  Motion.reset(a.model)
  local actor=body(a,{reaction="HitStun",hitAngle=angle or 0,hitStrength=.3,hitKind=kind,hitZone="body",hitTwist=1,reactionElapsed=.06})
  for _=1,10 do Motion.defense(a.model,actor,1/60) end
  return snapshot(a.model)
 end
 local function diff(x,y)
  local n=0
  for key,t in x do if not t:FuzzyEq(y[key],.02) then n+=1 end end
  return n
 end
 local strike=reaction("strike")
 local palm=reaction("palm")
 local point=reaction("tenketsu")
 local kick=reaction("kick",90)
 assert(diff(strike,palm)>=3,"a palm reads like an ordinary strike")
 assert(diff(strike,point)>=3,"a chakra-point hit reads like an ordinary strike")
 assert(diff(palm,point)>=3,"a palm push and a chakra-point jolt look alike")
 assert(diff(strike,kick)>=3,"a kick from the side folds the body like a punch")
end)
test("a pursuit after a launched body is a rising leap, a level pursuit a dash",function()
 local c,a=H.duel("Flashstep","Mirage")
 local function chase(velocity)
  Motion.reset(a.model)
  local clock={attackElapsed=0,reactionElapsed=0}
  for _=1,30 do frame(a.model,body(a,{state="Pursuit",velocity=velocity,speed=velocity.Magnitude}),clock,1/60) end
  return snapshot(a.model)
 end
 local level=chase(V.new(0,0,-70))
 local rising=chase(V.new(0,60,-12))
 local function pitchOf(transform) local x=transform:ToEulerAnglesXYZ();return math.deg(x) end
 local n=0
 for key,t in level do if not t:FuzzyEq(rising[key],.05) then n+=1 end end
 assert(n>=4,"chasing upward uses the floor-level dive pose")
 -- The dash leans the root far forward; the leap stays near upright.
 assert(math.abs(pitchOf(rising.Root))<math.abs(pitchOf(level.Root))-.3,"the rising chase leans like a dive")
end)
test("a fighter is built from its motion family, never silently from Minato",function()
 -- Character production framework (DEC-015): Gaara used to inherit Minato's
 -- stance, clips, kunai and kunai-twirl intro.
 assert(Motion.familyOf("Sand").weapons=="none","Gaara's family carries a weapon")
 assert(Motion.familyOf("Flashstep").weapons=="kunai","Minato lost his kunai family")
 local c,a,b=H.duel("Sand","Flashstep")
 local function idle(model,actor)
  Motion.reset(model)
  local clock={attackElapsed=0,reactionElapsed=0}
  for _=1,30 do frame(model,body(actor,{velocity=Vector3.zero,speed=0}),clock,1/60) end
  return snapshot(model)
 end
 local sand=idle(a.model,a)
 local minato=idle(b.model,b)
 local differ=0
 for key,t in sand do if not t:FuzzyEq(minato[key],.03) then differ+=1 end end
 assert(differ>=4,"Gaara stands like Minato ("..differ.." joints differ)")
 -- A sand lash never brings a blade out.
 Motion.weapon(a.model,body(a,{attackName="Light1",state="Active",attackElapsed=.1}))
 assert(not Motion.weaponState(a.model).visible,"Gaara drew a kunai for a sand lash")
end)
test("identity poses: tenketsu weight, exposed swing, dash brake, counter glide, Wind Cut slash",function()
 local c,a=H.duel("Mirage","Flashstep")
 local function settle(actor,clock,n)
  local mode
  -- (DEC-032) the idles are captures that breathe: every pose is read at the
  -- same moment of the idle
  Motion._setClock(10)
  for _=1,n or 40 do mode=frame(a.model,actor,clock or {attackElapsed=0,reactionElapsed=0},1/60) end
  return mode,snapshot(a.model)
 end
 local function pitchOf(t) local x,y=axisAngles(t);return math.deg(y) end
 -- Closed points fold the spine further, point by point.
 Motion.reset(a.model)
 local _,free=settle(body(a,{state="Neutral"}))
 Motion.reset(a.model)
 local _,two=settle(body(a,{state="Neutral",tenketsu=2}))
 Motion.reset(a.model)
 local _,four=settle(body(a,{state="Neutral",tenketsu=4,tenketsuSevere=true}))
 local w0,w2,w4=pitchOf(free.Waist),pitchOf(two.Waist),pitchOf(four.Waist)
 assert(w2>w0+1.5 and w4>w2+3,string.format("the spine does not fold with the points (%.1f, %.1f, %.1f)",w0,w2,w4))
 -- A swing that bit an image: overextended, not standing in the idle stance.
 Motion.reset(a.model)
 local mode=settle(body(a,{state="Stunned",cue="GENJUTSU • EXPOSED"}))
 assert(mode=="exposed","the exposed victim is presented as "..tostring(mode))
 Motion.reset(a.model)
 assert(settle(body(a,{state="Stunned",cue=""}))~="exposed","every stun became the exposed pose")
 -- The end of a dash brakes low for a moment.
 Motion.reset(a.model)
 settle(body(a,{state="Rush",velocity=V.new(0,0,-60),speed=60}),nil,6)
 local _,braking=settle(body(a,{state="Recovery"}),nil,6)
 Motion.reset(a.model)
 local _,walking=settle(body(a,{state="Recovery"}),nil,6)
 assert(braking.Root.Position.Y<walking.Root.Position.Y-.15,"the dash arrival does not brake")
 -- Counter palms glide low through the image / past the read blow.
 Motion.reset(a.model)
 local plainClock={attackElapsed=.05,reactionElapsed=0}
 local _,plain=settle(body(a,{state="Startup",attackName="CounterPalm",attackSerial=1}),plainClock,8)
 Motion.reset(a.model)
 local _,glide=settle(body(a,{state="Startup",attackName="CounterPalm",attackVariant="MirageCounter",attackSerial=2}),plainClock,8)
 assert(glide.Root.Position.Y<plain.Root.Position.Y-.3,"the counter does not glide low")
 -- Wind Cut is a horizontal slash, not Minato's overhand kunai throw.
 local c2,m=H.duel("Flashstep","Mirage")
 local function armAt(over)
  Motion.reset(m.model)
  local clock={attackElapsed=0,reactionElapsed=0}
  for _=1,30 do frame(m.model,body(m,over),clock,1/60) end
  return snapshot(m.model).RightShoulder
 end
 local throw=armAt({state="Neutral",throwKind="Kunai",throwElapsed=.17,throwRelease=.16})
 local slash=armAt({state="Neutral",throwKind="Kunai",throwElapsed=.17,throwRelease=.16,castId="WindCut",castElapsed=.17})
 local tx,ty=axisAngles(throw);local sx,sy=axisAngles(slash)
 assert(math.deg(math.abs(tx-sx)+math.abs(ty-sy))>15,"Wind Cut is still the overhand throw")
end)

test("landing clocks belong to each fighter and release on expiry, takeoff and epoch",function()
 local P=H.load("Client/Presentation")
 local p={landings={}}
 local air={airborne=true};local floor={airborne=false,landStrong=true}
 local on,phase,strong=P.landing(p,"bot",floor,air,10)
 assert(on and phase==0 and strong,"hard landing was not captured")
 assert(not P.landing(p,"human",floor,floor,10.02),"opponent landing bent the grounded player")
 local active,u=P.landing(p,"bot",floor,floor,10.11)
 assert(active and math.abs(u-.5)<.001,"landing recovery does not advance")
 assert(not P.landing(p,"bot",floor,floor,10.23),"landing outlived its compression")
 P.landing(p,"human",floor,air,11)
 assert(not P.landing(p,"human",air,floor,11.02),"a new jump retained grounded compression")
 P.landing(p,"bot",floor,air,12);table.clear(p.landings)
 assert(not P.landing(p,"bot",floor,floor,12.01),"round reset retained a landing")
end)

-- (FEEL 05/11, user: the blows that land feel like nothing) A contact holds
-- both drawn bodies a few frames (the struck one shakes), longer for heavier
-- blows; a second contact extends the stop, never stacks it; the fight's own
-- clock is untouched (presentation only).
test("hit stop: both bodies hold on a contact, heavier blows longer, no stacking",function()
 local P=H.load("Client/Presentation")
 local p=setmetatable({freeze={}},P)
 local stop=p:hitstop({human=false,bot=true},"light",V.new(1,0,0),10)
 assert(stop>=.05 and stop<=.1,("light stop %.3f"):format(stop))
 assert(p:frozen("human",10.03) and p:frozen("bot",10.03),"a light contact did not hold both bodies")
 assert(not p:frozen("bot",10+stop+.01),"the stop outlived its time")
 assert(p.freeze.bot.struck and not p.freeze.human.struck,"the struck body is not the one that shakes")
 assert(P.STOP.launcher>P.STOP.light and P.STOP.slam>P.STOP.finisher,"heavier blows do not stop longer")
 p:hitstop({human=false,bot=true},"light",nil,20)
 p:hitstop({human=false,bot=true},"light",nil,20.03)
 assert(p.freeze.bot.untilT-20<=stop+.031,"a second contact stacked the stop")
 assert(p:hitstop({human=true},"whiff",nil,30)==0,"a whiff stopped the bodies")
end)

test("the landing crouch waits for the drawn body to reach the floor (audit 29/10)",function()
 local P=H.load("Client/Presentation")
 local drawnY=5
 local p={landings={},visualRoot=function() return V.new(0,drawnY,0) end}
 local air={airborne=true};local floor={airborne=false,position=V.new(0,3,0)}
 assert(not P.landing(p,"bot",floor,air,10),"the crouch started with the drawn body two studs up")
 drawnY=3.1
 local on,phase=P.landing(p,"bot",floor,floor,10.04)
 assert(on and phase==0,"the crouch did not start on the floor")
 -- never more than 0.12 s late, whatever the track says
 drawnY=5;local q={landings={},visualRoot=p.visualRoot}
 P.landing(q,"bot",floor,air,20)
 assert(P.landing(q,"bot",floor,floor,20.13),"a stuck track held the landing back")
end)

test("a landing unloads the hips progressively before the flag ends",function()
 local c,a=H.duel("Flashstep","Mirage")
 local function height(phase)
  Motion.reset(a.model)
  for _=1,35 do frame(a.model,body(a,{landing=true,landStrong=true,landingPhase=phase,velocity=V.zero}),{},1/60) end
  return a.model.joints.Root.Transform.Position.Y
 end
 local impact,recover=height(.25),height(.95)
 assert(recover-impact>.5,"the deepest landing is still held until neutral")
end)

test("wall support freezes without travel and cycles when the body climbs",function()
 local c,a=H.duel("Flashstep","Mirage")
 local actor=body(a,{wall=true,velocity=V.zero})
 for _=1,50 do frame(a.model,actor,{},1/60) end
 local before=snapshot(a.model)
 for _=1,30 do frame(a.model,actor,{},1/60) end
 assert(maxDelta(before,snapshot(a.model))<.1,"stationary wall feet still pedal")
 actor.velocity=V.new(0,12,0)
 for _=1,8 do frame(a.model,actor,{},1/60) end
 assert(maxDelta(before,snapshot(a.model))>5,"climbing has no knee drive")
end)

-- (ANIM-002) The strikes come out of the movement.
local function ankleWorld(model,side)
 local pose={}
 for _,k in {"Root","RightHip","RightKnee","RightAnkle","LeftHip","LeftKnee","LeftAnkle"} do pose[k]=model.joints[k].Transform end
 return model.root.CFrame:PointToWorldSpace(Motion._ankleFrame(pose,side).Position)
end
test("an authored strike keeps its planted feet on the floor while the server carries the body",function()
 -- `held`: the images on which a foot is held; `worst`: how far a held foot creeps in one image, past the two it takes to land
 local function lunge(kit,move)
  local c,a=H.duel(kit,"Flashstep")
  local root=a.model.root
  root.CFrame=H.C.new(0,3,0)
  for _=1,30 do frame(a.model,body(a,{state="Neutral",velocity=V.zero}),{},1/60) end
  local planted,since={}, {R=0,L=0}
  local worst,held=0,0
  for i=1,40 do
   -- The lunge: the server moves the root 3 studs forward over the swing.
   root.CFrame=root.CFrame*H.C.new(0,0,-.075)
   frame(a.model,body(a,{state="Active",attackName=move,velocity=V.zero}),{attackElapsed=i/60},1/60)
   for _,side in {"R","L"} do
    local w=ankleWorld(a.model,side)
    -- A foot the engine holds planted on two frames must not move.
    local on=(Motion._feetState(a.model) or {})[side]
    on=on and on.planted
    since[side]=if on then since[side]+1 else 0
    if on then held+=1;if planted[side] and since[side]>2 then worst=math.max(worst,(w-planted[side]).Magnitude) end end
    planted[side]=w
   end
  end
  return held,worst
 end
 -- (26/12: THE AVENGER's heavy, the example until then, now leaves the ground)
 assert(Motion.Authored and Motion.Authored.has("Lion.Light1"),"fixture: Lion's authored first blow is gone")
 local held,worst=lunge("Lion","Light1")
 assert(held>30,"the strike never held a foot on the floor ("..held..")")
 -- A locked foot does not creep with the body (a glide would move it .075 a frame).
 assert(worst<.03,string.format("a planted foot glided %.3f studs in a frame",worst))
 -- and the heavy of each of the eight has a foot on the floor for some of it
 for _,x in {"Lion Heavy","Leaf Heavy","Flashstep Heavy","Mirage Heavy","GentleFist Heavy","Sand SandHand","Copycat Heavy","Legion Heavy"} do
  local kit,move=string.match(x,"(%a+) (%a+)")
  local on,creeps=lunge(kit,move)
  assert(on>=7,x..": on the floor for "..on.." images")
  assert(creeps<.03,string.format("%s: a held foot creeps %.3f studs in a frame",x,creeps))
 end
end)
test("a strike thrown at a run keeps the stride; a clip change never snaps",function()
 local c,a=H.duel("Lion","Flashstep")
 local root=a.model.root
 root.CFrame=H.C.new(0,3,0)
 local run=body(a,{state="Neutral",velocity=V.new(0,0,-20),speed=20})
 local runWorst=0
 local prev=nil
 for i=1,60 do
  root.CFrame=root.CFrame*H.C.new(0,0,-20/60);frame(a.model,run,{},1/60)
  local now=snapshot(a.model)
  if prev and i>30 then runWorst=math.max(runWorst,maxDelta(prev,now)) end
  prev=now
 end
 local before=snapshot(a.model)
 local worst=0
 local hipMotion=0
 local lastHip=a.model.joints.RightHip.Transform
 for i=1,24 do
  root.CFrame=root.CFrame*H.C.new(0,0,-20/60)
  frame(a.model,body(a,{state="Startup",attackName="Light1",velocity=V.new(0,0,-20),speed=20}),{attackElapsed=i/60},1/60)
  local now=snapshot(a.model)
  worst=math.max(worst,maxDelta(before,now))
  before=now
  local hip=a.model.joints.RightHip.Transform
  hipMotion+=maxDelta({x=lastHip},{x=hip})
  lastHip=hip
 end
 -- The legs keep running under the blow (the thigh keeps swinging) ...
 assert(hipMotion>25,string.format("the legs froze under a running strike (%.1f deg of thigh travel)",hipMotion))
 -- ... and leaving the run for the strike never jumps a joint in one frame.
 assert(worst<runWorst+6,string.format("the strike snapped in out of the run (%.1f deg in a frame, the run itself %.1f)",worst,runWorst))
end)

test("authored strikes carry their contact inside the clip, after a real wind-up",function()
 -- The runtime maps the server's startup/active/recovery onto the clip's
 -- contact and recover markers: a marker at ~0 squeezed the whole wind-up into
 -- a frame and played the blow after the server's contact (markers exported in
 -- frames/60 twice). Every strike's contact sits inside the clip, past 2 frames.
 local A=Motion.Authored
 local checked=0
 for _,F in {"Lion","Flashstep"} do
  for _,move in {"Light1","Light2","Light3","Heavy","Air1","Air2","Launcher"} do
   local name=F.."."..move
   if A.has(name) then
    local c=A.clip(name)
    local contact,recover=c.markers.contact,c.markers.recover
    assert(contact and recover,name.." has no contact/recover markers")
    assert(contact>=2/60 and contact<c.length,string.format("%s contact %.4f outside its wind-up (length %.3f)",name,contact,c.length))
    assert(recover>contact and recover<=c.length+1e-3,string.format("%s recover %.4f before its contact %.4f",name,recover,contact))
    checked+=1
   end
  end
 end
 assert(checked>=10,"fixture: authored strikes missing ("..checked..")")
end)
test("a standing hit keeps a planted foot on the floor while the server slides the body back",function()
 local c,a=H.duel("Lion","Flashstep")
 assert(Motion.Authored.has("Lion.Hit.Head.L"),"fixture: the authored left-side reaction is gone")
 local root=a.model.root
 root.CFrame=H.C.new(0,3,0)
 for _=1,20 do frame(a.model,body(a,{state="Neutral",velocity=V.zero}),{},1/60) end
 local planted,wasHeld={},{}
 local worst,heldFrames=0,0
 for i=1,24 do
  -- HitStun: the server slides the body back ~0.9 stud (decaying).
  root.CFrame=root.CFrame*H.C.new(0,0,.9*(math.exp(-8*(i-1)/60)-math.exp(-8*i/60)))
  frame(a.model,body(a,{state="Neutral",reaction="HitStun",hitAngle=0,hitZone="head",hitStrength=.8,reactionElapsed=i/60}),{},1/60)
  for _,side in {"R","L"} do
   local w=ankleWorld(a.model,side)
   local held=(Motion._feetState(a.model) or {})[side]
   held=held and held.planted
   if planted[side] and held and wasHeld[side] then worst=math.max(worst,(w-planted[side]).Magnitude) end
   planted[side]=w;wasHeld[side]=held
   if held then heldFrames+=1 end
  end
 end
 assert(heldFrames>16,"the reaction never held a foot on the floor ("..heldFrames..")")
 assert(worst<.03,string.format("a planted foot slid %.3f studs in a frame under a hit",worst))
end)

test("the move list's own clips: Kakashi's tanto cuts when drawn, everyone's air heavy, Naruto's head dive, the buffs and Gaara's glide",function()
 local clips=H.load("Client/AuthoredClips")
 -- Blade out: every move his tanto lists plays his own cut (not Sasuke's knife).
 local def=H.fighters.Copycat
 for name in def.Weapon.Moves do
  if name~="AirSwitch" and name~="AirDrive" then
   local got=Motion.kunaiClip({armed=true,fighterId="Copycat"},name)
   assert(got=="Copycat.Blade."..name,"Kakashi's drawn "..name.." plays "..tostring(got))
  end
 end
 assert(Motion.kunaiClip({armed=true,fighterId="Copycat"},"Slam")=="Copycat.Blade.Slam","the plunging cut")
 assert(Motion.kunaiClip({armed=false,fighterId="Copycat"},"Light1")==nil,"sheathed, the fists")
 assert(Motion.kunaiClip({armed=true,fighterId="Lion"},"Light1")=="Kunai.Light1","the shared kunai elsewhere")
 for _,id in {"Lion","Mirage","Flashstep","Legion","Copycat","Sand","Leaf","GentleFist"} do assert(clips[id..".Slam"],id..": no air heavy of his own") end
 for _,name in {"Legion.HeadDive","Sand.SandGlide","Sand.SandArmor.Channel","Sand.SandArmor.Release","Leaf.RemoveWeights.Channel","Leaf.RemoveWeights.Release",
  "GentleFist.ByakuganSight.Channel","GentleFist.ByakuganSight.Release"} do assert(clips[name],name.." is missing") end
end)

test("É7, the player's own body: drawn on the present (not 45 ms behind), a dodge and a jump move it at the press",function()
 local P=H.load("Client/Presentation")
 local p=P.new and setmetatable({smooth={},clocks={},last={}},{__index=P}) or nil
 -- The track: the newest packet, then frames without one. The opponent is
 -- drawn 45 ms behind; the player's own body at (or a little past) the newest.
 local function feed(key,x0,x1)
  p.smooth[key]=nil
  P.smoothRoot(p,key,H.C.new(x0,3,0),1/60,0)
  local t=os.clock();repeat until os.clock()-t>.02
  return P.smoothRoot(p,key,H.C.new(x1,3,0),1/60,0).Position.X
 end
 local mine,theirs=feed("human",0,10),feed("bot",0,10)
 assert(mine>=9.99,string.format("the player's own body is drawn behind its newest position (%.2f)",mine))
 assert(theirs<9.9,"the opponent is no longer interpolated")
 -- A dodge pressed: the body moves on the first frame, along the stick.
 p.smooth={};p.lead=nil;p.inputDir=V.new(1,0,0)
 local data={human={state="Neutral",fighterId="Lion",health=100,warpSerial=0,chakra=100,dodge=0},bot={}}
 P.predictMove(p,"Dodge",data)
 assert(p.movePrediction and p.movePrediction.kind=="Dodge","no dodge guessed at the press")
 local v=P.movement(p,data.human)
 assert(v and v.X>40,"the guessed dodge does not move ("..tostring(v)..")")
 local drawn=H.C.new(0,3,0)
 local out=drawn
 for _=1,4 do out=P.leadLocal(p,data.human,drawn,1/60) end
 assert(out.Position.X>1,string.format("four frames after the press the body has moved %.2f studs",out.Position.X))
 -- Refused by the server (no Dodging within 0.16 s): the guess is dropped.
 p.movePrediction.at-=.2
 assert(P.movement(p,data.human)==nil,"a dodge the server never ran is still guessed")
 -- A pose too: the guessed dodge is drawn as a dodge.
 P.predictMove(p,"Dodge",{human={state="Neutral",fighterId="Lion",health=100,chakra=100}})
 assert(p.movePrediction==nil,"a second dodge inside the cooldown was guessed")
 p.lastDodgeGuess=-10
 P.predictMove(p,"Dodge",data)
 assert(P.applyPrediction(p,data.human,os.clock()).state=="Dodging","the guessed dodge is not drawn as a dodge")
 -- The server would refuse or do something else: no guess.
 p.movePrediction=nil;p.lastDodgeGuess=-10
 P.predictMove(p,"Dodge",{human={state="Neutral",fighterId="Lion",health=100,chakra=4}})
 assert(p.movePrediction==nil,"a dodge without the chakra for it was guessed")
 P.predictMove(p,"Dodge",{human={state="Neutral",fighterId="Lion",health=100,chakra=100,dodge=.3}})
 assert(p.movePrediction==nil,"a dodge on cooldown was guessed")
 P.predictMove(p,"Dodge",{human={state="Neutral",fighterId="Sand",health=100,chakra=100}})
 assert(p.movePrediction==nil,"Gaara's sand flicker was guessed as a dash")
 -- A jump: up at once; not in a chase window (the pad jump is the chase there).
 p.movePrediction=nil
 P.predictMove(p,"Jump",data)
 assert(p.movePrediction and P.movement(p,data.human).Y>30,"the jump does not rise at the press")
 p.movePrediction=nil
 P.predictMove(p,"PadJump",{human={state="Neutral",fighterId="Lion",health=100,pursuit=.4}})
 assert(p.movePrediction==nil,"a pad jump in a chase window was guessed as a jump")
end)

-- (27/12) The server refuses every press until the round has begun, and once it is over
test("a round announced, or over: a press is not guessed; the stick moves nobody before BEGIN; from BEGIN on it does",function()
 local P=H.load("Client/Presentation")
 local p=setmetatable({smooth={human={pos=V.new(0,3,0)},bot={pos=V.new(0,3,-8)}},clocks={},last={}},{__index=P})
 local function press(over,ahead)
  p.movePrediction=nil;p.prediction=nil;p.guessed=nil;p.lastDodgeGuess=-10
  local function data() local d={human={state="Neutral",fighterId="Lion",health=100,warpSerial=0,chakra=100,dodge=0,attackSerial=0},bot={}};for k,v in over do d[k]=v end;return d end
  P.predictStrike(p,"Attack",data(),nil,ahead);local blow=p.prediction~=nil
  p.movePrediction=nil
  P.predictMove(p,"Dodge",data(),ahead);local dash=p.movePrediction~=nil
  p.movePrediction=nil
  P.predictMove(p,"Jump",data(),ahead);local jump=p.movePrediction~=nil
  assert(blow==dash and dash==jump,"one is guessed and not the other")
  return blow
 end
 assert(press({},.05) and press({intro=0},.05),"nothing is guessed in the round")
 assert(not press({intro=1.2},.05) and not press({intro=.3},.05),"guessed while the round is announced")
 assert(press({intro=.04},.05),"a press that gets there once it has begun is not guessed")
 assert(not press({ko=true},.05) and press({ko=false},.05),"guessed after the K.O.")
 -- the stick: he is drawn where the server keeps him, up to BEGIN
 local human={state="Neutral",fighterId="Lion",health=100}
 for _,case in {{true,0},{false,.6}} do
  p.lead=nil;p.movePrediction=nil;p.inputDir=V.new(1,0,0);p.announced=case[1]
  local out
  for _=1,8 do out=P.leadLocal(p,human,H.C.new(0,3,0),1/60) end
  assert(if case[1] then math.abs(out.Position.X)<1e-3 else out.Position.X>case[2],string.format("announced %s: %.2f studs",tostring(case[1]),out.Position.X))
 end
 local begin=H.load("Shared/Config").IntroBegin
 for _,case in {{begin+.3,true},{begin-.05,false},{0,false}} do
  P.smoothStep(p,{phase="Duel",intro=case[1],human={},bot={}},1/60)
  assert(p.announced==case[2],"intro "..case[1]..": "..tostring(p.announced))
 end
end)
test("É7: a light pressed in reach steps the body in at once, never past the strike's reach",function()
 local P=H.load("Client/Presentation")
 local p=setmetatable({smooth={human={pos=V.new(0,3,0)},bot={pos=V.new(0,3,-8)}},clocks={},last={}},{__index=P})
 local data={human={state="Neutral",fighterId="Lion",health=100,attackSerial=0},bot={}}
 P.predictStrike(p,"Attack",data)
 assert(p.prediction and p.prediction.name=="Light1","no light guessed")
 assert(p.movePrediction and p.movePrediction.kind=="Strike","the step-in is not guessed")
 local out
 for _=1,20 do out=P.leadLocal(p,data.human,H.C.new(0,3,0),1/60) end
 local moved=-out.Position.Z
 -- (24/12: THE AVENGER's first blow takes .26 s, not .2: its step-in is as long, a little slower)
 assert(moved>.35,string.format("the body did not step in (%.2f)",moved))
 assert(moved<8-3,"the step-in ran into the opponent")
 -- Up close: nothing to close.
 p.smooth.bot.pos=V.new(0,3,-3.5);p.movePrediction=nil;p.lead=nil
 P.predictStrike(p,"Attack",data)
 assert(p.movePrediction==nil,"a step-in guessed with no room")
end)

test("É7: the blow lands for the player at the drawn contact, only when the opponent is open, and the server's contact does not sound twice",function()
 local P=H.load("Client/Presentation")
 local p=setmetatable({smooth={human={pos=V.new(0,3,0)},bot={pos=V.new(0,3,-4)}},clocks={},last={}},{__index=P})
 local data={human={state="Neutral",fighterId="Lion",health=100,attackSerial=0},bot={id="AIFighter",state="Neutral",health=100}}
 P.predictStrike(p,"Attack",data)
 local g=p.strikeGuess
 assert(g and g.name=="Light1" and g.contact>0,"no strike contact guessed")
 local me,them=V.new(0,3,0),V.new(0,3,-4)
 assert(P.localContact(p,data,me,them,g.at+g.contact*.5)==nil,"the hit played before its contact")
 local hit=P.localContact(p,data,me,them,g.at+g.contact+.01)
 assert(hit and hit.style=="light","no local hit at the contact")
 -- only once
 assert(P.localContact(p,data,me,them,g.at+g.contact+.05)==nil,"the local hit played twice")
 -- closed: guarding, dodging, down, out of reach
 for _,bot in {{id="AIFighter",state="Guarding",health=100},{id="AIFighter",state="Dodging",health=100},{id="AIFighter",state="Neutral",reaction="Knockdown",health=100}} do
  assert(not P.contactOpen(bot,me,them,g.reach),"a closed body ("..tostring(bot.state).."/"..tostring(bot.reaction)..") was hit locally")
 end
 assert(not P.contactOpen(data.bot,me,V.new(0,3,-9),g.reach),"a body out of reach was hit locally")
end)

test("fluidity audit 05/11: a new packet settles in, it never moves the body or turns it in one frame",function()
 local P=H.load("Client/Presentation")
 -- A server body as the AI drives one: a new direction and speed every 0.2 s,
 -- reached at the game's turn acceleration (360 studs/s²), the facing turned
 -- toward the run at 520 deg/s, once written at once (159 deg, a hit
 -- reaction), once teleported. Snapshots every 2 server frames (sometimes 3),
 -- received 24-40 ms after they were taken; the client draws at 60 Hz.
 local seed=12345
 local function roll() seed=(1103515245*seed+12345)%2147483648;return seed/2147483648 end
 local dt=1/60
 local pos,vel,target=V.new(0,3,0),V.zero,V.zero
 local yaw,warp=0,0
 local packets,truth={},{}
 local nextTarget,sinceSent=0,0
 local t=0
 while t<12 do
  t+=dt
  if t>=nextTarget then
   nextTarget=t+.2
   local a=roll()*2*math.pi
   target=V.new(math.cos(a),0,math.sin(a))*(20+roll()*25)
  end
  local d=target-vel
  local step=360*dt
  vel=if d.Magnitude<=step then target else vel+d.Unit*step
  pos+=vel*dt
  local was=yaw
  if math.abs(t-6)<dt/2 then yaw+=math.rad(159)
  elseif vel.Magnitude>1 then
   local want=math.atan2(-vel.X,-vel.Z)
   local diff=(want-yaw+math.pi)%(2*math.pi)-math.pi
   yaw+=math.clamp(diff,-math.rad(520)*dt,math.rad(520)*dt)
  end
  if math.abs(t-9)<dt/2 then pos+=V.new(30,0,0);warp+=1 end
  table.insert(truth,{t=t,p=pos})
  local turn=((yaw-was+math.pi)%(2*math.pi)-math.pi)/dt
  sinceSent+=1
  if sinceSent>=(if roll()<.15 then 3 else 2) then
   sinceSent=0
   table.insert(packets,{at=t+.024+roll()*.016,data={serverNow=t,epoch=1,bot={position=pos,velocity=vel,turn=turn,
    lookVector=V.new(-math.sin(yaw),0,-math.cos(yaw)),warpSerial=warp,airborne=false}}})
  end
 end
 local function truthAt(time)
  local i=math.clamp(math.floor(time/dt+.5),1,#truth)
  return truth[i].p
 end
 -- The client: at each frame, the newest packet received.
 local p=setmetatable({smooth={},clocks={},last={}},{__index=P})
 local function run(settle)
  p.settled=nil
  local index,last,lastV,lastYaw,lastWarp=0,nil,nil,nil,nil
  local jolts,errors,worstTurn={},{},0
  local now=.1
  while now<11.9 do
   now+=dt
   while packets[index+1] and packets[index+1].at<=now do index+=1 end
   local packet=packets[index]
   if packet then
    local data=packet.data
    local cf=P.snapshotRoot(data,data.bot,H.C.new(0,3,0),now)
    local drawn=if settle then P.settleAnchor(p,"bot",data,data.bot,cf,dt,now) else cf
    local warped=lastWarp~=nil and data.bot.warpSerial~=lastWarp
    lastWarp=data.bot.warpSerial
    if warped and settle then assert((drawn.Position-cf.Position).Magnitude<1e-3,"a teleport was eased instead of cut") end
    if math.abs(now-9)>.25 and now>.5 then table.insert(errors,(drawn.Position-truthAt(now)).Magnitude) end
    if last and not warped then
     -- The jolt: how much the drawn velocity changes from one frame to the next.
     local v=(drawn.Position-last)/dt
     if lastV then table.insert(jolts,(v-lastV).Magnitude) end
     lastV=v
     local look=drawn.LookVector
     local y=math.atan2(-look.X,-look.Z)
     if lastYaw then worstTurn=math.max(worstTurn,math.deg(math.abs((y-lastYaw+math.pi)%(2*math.pi)-math.pi))) end
     lastYaw=y
    else lastV=nil;lastYaw=nil end
    last=drawn.Position
   end
  end
  table.sort(errors);table.sort(jolts)
  return {p90=jolts[math.ceil(#jolts*.9)],max=jolts[#jolts],turn=worstTurn,errP95=errors[math.ceil(#errors*.95)],errMax=errors[#errors]}
 end
 local raw,settled=run(false),run(true)
 -- The raw track is the defect the audit measured: the drawn velocity jolts
 -- on most packets, and the facing written at once is drawn at once.
 assert(raw.p90>30 and raw.turn>150,string.format("the scenario does not reproduce the defect (jolt p90 %.1f, turn %.0f deg)",raw.p90,raw.turn))
 -- Measured: raw jolts p90 54 / max 90 studs/s per frame, settled 14 / 46.
 assert(settled.p90<=raw.p90/2.5 and settled.max<=raw.max/1.5,string.format("drawn jolts p90 %.1f max %.1f studs/s per frame (raw %.1f / %.1f)",settled.p90,settled.max,raw.p90,raw.max))
 assert(settled.turn<36,string.format("the body turned %.0f deg in one frame",settled.turn))
 -- Settling never draws the body much farther from where the server really
 -- has it than the raw extrapolation already did (measured: +0.5 p95).
 assert(settled.errP95<=raw.errP95+.6 and settled.errMax<=raw.errMax+.5,string.format("drawn %.2f (p95) / %.2f (max) studs from the server's body, raw %.2f / %.2f",settled.errP95,settled.errMax,raw.errP95,raw.errMax))
end)

test("fluidity audit 05/11: a planted leg is never handed a new pose in one frame (Lee's DashAttack, AI against AI)",function()
 -- Studio: knee 141 deg and hip 170 deg on the first frame of Lee's
 -- DashAttack. Headless, before the fix: 113-116 deg on every DashAttack
 -- start, 101 on the KneeStrike, 81-94 on a Grab, a Knockback, a dodge's end.
 local AI=H.load("Server/AI")
 local savedRandom=H.envBase.Random
 H.envBase.Random={new=function(seed)
  local state=(seed or 1)*2654435761%4294967296
  local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
  return {NextNumber=function(_,a,b) local r=roll();if a and b then return a+(b-a)*r end return r end,
   NextInteger=function(_,a,b) return math.floor(a+(b-a+1)*roll()) end}
 end}
 local ok,err=pcall(function()
  H.clearWalls()
  local c,a,b,match=H.duel("Leaf","Sand")
  c:relocate(a,V.new(0,3,12));c:relocate(b,V.new(0,3,-12))
  local one,two=AI.new(c,a,7),AI.new(c,b,14)
  local clock={attackAt=0,reactionAt=0,attackElapsed=0,reactionElapsed=0}
  local previous,worst,worstAt,starts=nil,0,"",0
  local t=0
  while t<25 do
   if match.phase~="Duel" then match.phase="Duel" end
   for _,f in {a,b} do if f.health<f.def.Health*.3 then f.health=f.def.Health;f.hum.Health=f.health end end
   one:update(c.now);two:update(c.now);H.step(c,1/60);t+=1/60
   if clock.attackName~=a.attackName or clock.serial~=a.attackSerial then
    clock.attackName=a.attackName;clock.serial=a.attackSerial;clock.attackAt=c.now
    if a.attackName=="DashAttack" then starts+=1 end
   end
   clock.attackElapsed=if a.attackName then c.now-clock.attackAt else 0
   if clock.reaction~=a.reaction then clock.reaction=a.reaction;clock.reactionAt=c.now end
   clock.reactionElapsed=if a.reaction then c.now-clock.reactionAt else 0
   local v=a.root.AssemblyLinearVelocity
   frame(a.model,body(a,{velocity=v,speed=Vector3.new(v.X,0,v.Z).Magnitude,attackName=a.attackName,state=a.state,reaction=a.reaction,
    airborne=a.airborne,attackElapsed=clock.attackElapsed,reactionElapsed=clock.reactionElapsed,hitAngle=a.hitAngle or 0,
    hitStrength=a.hitStrength or .5,groundPose=a.groundPose,wall=a.wall~=nil,lookAt=b.root.Position}),clock,1/60)
   local current=snapshot(a.model)
   if previous then
    for key,transform in current do
     if (key:find("Hip") or key:find("Knee") or key:find("Ankle")) and previous[key] then
      local x1,y1=axisAngles(previous[key])
      local x2,y2=axisAngles(transform)
      local d=math.deg(math.max(math.abs(x1-x2),math.abs(y1-y2)))
      if d>worst then worst=d;worstAt=key.." @"..a.state.."/"..tostring(a.attackName).."/"..tostring(a.reaction) end
     end
    end
   end
   previous=current
  end
  assert(starts>0,"Lee never ran a DashAttack in 25 s")
  assert(worst<55,string.format("a planted leg turned %.0f deg in one frame (%s)",worst,worstAt))
 end)
 H.envBase.Random=savedRandom
 if not ok then error(err,0) end
end)

-- (19/12, the ANIMATEUR's Rogue.* and Novice.* wired; François: « le premier
-- bandit n'a pas d'identité propre », « en débutant, à sa façon ») a body whose
-- actor names its family plays the family's stance, blows, hurt and win over
-- its kit's, only while it is posed; the rest stays its kit's
test("the bandit's and the novice's own clips: worn while posed, over the kit's, the rest the kit's",function()
 local Authored=H.load("Client/AuthoredMotion")
 for _,n in {"Rogue.Guard","Rogue.Light1","Rogue.Light2","Rogue.Light3","Rogue.Heavy","Rogue.Hurt","Rogue.Win",
   "Novice.Guard","Novice.Light1","Novice.Light2","Novice.Light3","Novice.Heavy","Novice.Hurt"} do
  assert(Authored.has(n),"the ANIMATEUR's clip "..n.." is missing")
 end
 Authored.wear("Leaf","Rogue")
 assert(Authored.remap("Leaf.Light1")=="Rogue.Light1" and Authored.remap("Leaf.Heavy")=="Rogue.Heavy","his blows")
 assert(Authored.remap("Leaf.Idle")=="Rogue.Guard" and Authored.remap("Leaf.Guard")=="Rogue.Guard","his stance")
 assert(Authored.remap("Leaf.Hit.Body.L")=="Rogue.Hurt" and Authored.remap("Leaf.Win")=="Rogue.Win","his hurt, his win")
 assert(Authored.remap("Leaf.Walk.F")=="Leaf.Walk.F" and Authored.remap("Lion.Light1")=="Lion.Light1","the rest, another kit")
 assert(Authored.length("Leaf.Light1")==Authored.length("Rogue.Light1"),"the clip played")
 Authored.wear("Leaf","Novice")
 assert(Authored.remap("Leaf.Light2")=="Novice.Light2" and Authored.remap("Leaf.Win")=="Leaf.Win","the novice: his blows, no win of his own")
 Authored.wear(nil)
 assert(Authored.remap("Leaf.Light1")=="Leaf.Light1","still worn")
 -- presented: the bandit's blow is not Lee's, and nothing is left worn after
 local c,a=H.duel("Leaf","Lion")
 local function pose(clips)
  local model=a.model
  local actor=body(a,{state="Active",attackName="Light1",clips=clips})
  for _=1,8 do frame(model,actor,{attackElapsed=.12},1/60) end
  return snapshot(model)
 end
 local lee=pose(nil)
 local rogue=pose("Rogue")
 assert(maxDelta(lee,rogue)>.05,"the bandit's blow looks like Lee's")
 assert(Authored.remap("Leaf.Light1")=="Leaf.Light1","the family stayed worn after the body was posed")
 local _=c
end)

print(string.format("NinjaDuel animation presentation: %d PASS",passed))
