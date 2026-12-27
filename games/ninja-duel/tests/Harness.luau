-- Shared headless harness for Ninja Duel specs (Lune).
-- Loads the real src/ modules into a stubbed Roblox environment so combat,
-- movement, animations, camera and feedback policy can be replayed deterministically.
-- It proves timing/state, NOT Studio physics, rendering or controller hardware.
local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local V=roblox.Vector3
-- Lune 0.10.5 lookAt reverses facing relative to Roblox; use explicit basis.
local C=setmetatable({}, {__index=roblox.CFrame})
function C.lookAt(from,to)
 local forward=(to-from).Unit;local right=forward:Cross(V.yAxis).Unit;local up=right:Cross(forward)
 return roblox.CFrame.fromMatrix(from,right,up,-forward)
end
local Harness={roblox=roblox,V=V,C=C,effectEmits=0,stepDelta=1/60}
local JOINT_NAMES={"Root","Waist","Neck","LeftShoulder","RightShoulder","LeftElbow","RightElbow","LeftHip","RightHip","LeftKnee","RightKnee","LeftAnkle","RightAnkle"}
Harness.JOINT_NAMES=JOINT_NAMES
-- Which bone owns each Motor6D, so MotionEngine's part->joint lookup resolves.
local JOINT_HOST={Root="HumanoidRootPart",Waist="LowerTorso",Neck="UpperTorso",LeftShoulder="UpperTorso",RightShoulder="UpperTorso",
 LeftElbow="LeftUpperArm",RightElbow="RightUpperArm",LeftHip="LowerTorso",RightHip="LowerTorso",
 LeftKnee="LeftUpperLeg",RightKnee="RightUpperLeg",LeftAnkle="LeftLowerLeg",RightAnkle="RightLowerLeg"}
Harness.JOINT_HOST=JOINT_HOST

local function fakePart(position)
 local p={CFrame=C.new(position or V.zero),AssemblyLinearVelocity=V.zero,Parent=true,CanCollide=true,Transparency=0,
  Size=V.one,Anchored=false,Massless=false,CanQuery=true,CanTouch=true,Name="Part",Shape=roblox.Enum.PartType.Block,
  Material=roblox.Enum.Material.Plastic,Color=roblox.Color3.new(1,1,1),
  -- (BasePart default; client sight effects read and set it on bodies.)
  LocalTransparencyModifier=0}
 p.children={}
 setmetatable(p,{__index=function(t,k) if k=="Position" then return t.CFrame.Position end end})
 function p:Destroy() self.Parent=nil end
 function p:IsA(class) return class=="Part" or class=="BasePart" or class==self.ClassName end
 p.attributes={}
 function p:GetAttribute(key) return self.attributes[key] end
 function p:SetAttribute(key,value) self.attributes[key]=value end
 function p:GetFullName() return self.Name end
 function p:IsDescendantOf(other)
  local cursor=self
  while type(cursor)=="table" do
   if cursor==other then return true end
   cursor=cursor.Parent
  end
  return false
 end
 function p:FindFirstChild() return nil end
 function p:FindFirstChildOfClass() return nil end
 function p:GetChildren() return self.children end
 function p:FindFirstChildOfClass(class)
  for _,child in self.children do if child:IsA(class) then return child end end
  return nil
 end
 return p
end
Harness.fakePart=fakePart

-- Real BasePart stand-in for the floor so attribute/descendant APIs behave.
local groundPart=fakePart(V.new(0,-1,0))
groundPart.Name="Ground";groundPart.Size=V.new(300,2,300);groundPart.Anchored=true
-- A real ancestor (the parkour walks the ancestry for NoParkour flags: a
-- mantle read off a wall's top that lands on the floor met `Parent=true`).
groundPart.Parent={Name="Arena",GetAttribute=function() return nil end}
-- Packed earth, as the Studio field (the reactive world reads the material).
groundPart.Material=roblox.Enum.Material.Grass
Harness.ground=groundPart
local function newGround() return groundPart end
-- Shared world stub: raycasts return real ground at Y=0 so grounded logic works.
local workspace={Gravity=140}
Harness.workspace=workspace
-- Floor plane at y=0, exactly where the Studio arena floor is (a standing root
-- sits 3 studs above it, measured in Studio). A ray answers only when it really
-- reaches the plane: the old 1.9-stud reach let a short swept ray "land" a low
-- body that in Studio never touched the floor and glided at standing height.
local FLOOR_REACH=0
-- Optional vertical walls for wall-combat specs: planes x = X facing -X.
Harness.walls={}
function Harness.addWall(x)
 local part=fakePart(V.new(x+1,20,0));part.Name="Boundary";part.Size=V.new(2,40,400);part.Anchored=true
 part.attributes.NinjaWall=true
 -- A real parent (the donor parkour walks the ancestry for NoParkour flags).
 part.Parent={Name="Courtyard",GetAttribute=function() return nil end}
 table.insert(Harness.walls,{x=x,part=part})
 return part
end
function Harness.clearWalls() table.clear(Harness.walls) end
-- (19/12, audit F2/F3) Boxes standing in the world (a roof, a crate, a
-- bench): axis-aligned, met by the rays and by the motor's swept body box
-- (workspace:Blockcast, Server/Motor.sweep).
Harness.boxes={}
function Harness.addBox(centre,size,name)
 local part=fakePart(centre);part.Name=name or "Box";part.Size=size;part.Anchored=true
 part.Parent={Name="Roofs",GetAttribute=function() return nil end}
 table.insert(Harness.boxes,part)
 return part
end
function Harness.clearBoxes() table.clear(Harness.boxes) end
-- A ray from `origin` along `delta` (a box of half size `e` swept, as its
-- centre against the box grown by `e`) into an axis-aligned part: the share
-- of `delta` travelled and the face's normal; nil when it misses, or when it
-- starts inside (Roblox's shape casts ignore what they start in).
local AXES={"X","Y","Z"}
local NORMALS={X=V.xAxis,Y=V.yAxis,Z=V.zAxis}
local function slab(origin,delta,part,e)
 local c=part.CFrame.Position
 local h=part.Size/2+e
 local lo,hi=c-h,c+h
 local inside=true
 for _,k in AXES do if not (origin[k]>lo[k]+1e-6 and origin[k]<hi[k]-1e-6) then inside=false end end
 if inside then return nil end
 local tmin,tmax,normal=0,1,nil
 for _,k in AXES do
  local o,d=origin[k],delta[k]
  if math.abs(d)<1e-9 then
   if o<lo[k] or o>hi[k] then return nil end
  else
   local t1,t2=(lo[k]-o)/d,(hi[k]-o)/d
   if t1>t2 then t1,t2=t2,t1 end
   if t1>=tmin then tmin=t1;normal=NORMALS[k]*(if d>0 then -1 else 1) end
   if t2<tmax then tmax=t2 end
   if tmin>tmax then return nil end
  end
 end
 if not normal then return nil end
 return tmin,normal
end
local function boxHit(origin,delta,e,best)
 for _,part in Harness.boxes do
  if part.Parent then
   local t,normal=slab(origin,delta,part,e)
   if t and (not best or delta.Magnitude*t<best.Distance) then
    best={Position=origin+delta*t-normal*V.new(math.abs(normal.X)*e.X,math.abs(normal.Y)*e.Y,math.abs(normal.Z)*e.Z),
     Normal=normal,Distance=delta.Magnitude*t,Instance=part}
   end
  end
 end
 return best
end
-- The motor's swept box: the floor plane, the spec's walls and boxes.
function workspace:Blockcast(cf,size,delta,params)
 local c=cf.Position
 local e=size/2
 local best=nil
 local bottom=c.Y-e.Y
 if delta.Y<0 and bottom>=FLOOR_REACH and bottom+delta.Y<FLOOR_REACH then
  local t=(bottom-FLOOR_REACH)/-delta.Y
  best={Position=V.new(c.X+delta.X*t,FLOOR_REACH,c.Z+delta.Z*t),Normal=V.yAxis,Distance=delta.Magnitude*t,Instance=newGround()}
 end
 for _,w in Harness.walls do
  local face=c.X+e.X
  if delta.X>0 and face<=w.x and face+delta.X>=w.x and w.part.Parent then
   local t=(w.x-face)/delta.X
   local top=w.part.CFrame.Position.Y+w.part.Size.Y/2
   local low=w.part.CFrame.Position.Y-w.part.Size.Y/2
   local y=c.Y+delta.Y*t
   if y-e.Y<=top and y+e.Y>=low and (not best or delta.Magnitude*t<best.Distance) then
    best={Position=V.new(w.x,y,c.Z+delta.Z*t),Normal=-V.xAxis,Distance=delta.Magnitude*t,Instance=w.part}
   end
  end
 end
 return boxHit(c,delta,e,best)
end
local floorRaycast
function workspace:Raycast(origin,delta,params)
 local floor=boxHit(origin,delta,V.zero,floorRaycast(origin,delta,params))
 for _,w in Harness.walls do
  if delta.X>0 and origin.X<=w.x and origin.X+delta.X>=w.x and w.part.Parent then
   local t=(w.x-origin.X)/delta.X
   local hit={Position=origin+delta*t,Normal=-V.xAxis,Distance=(delta*t).Magnitude,Instance=w.part}
   -- Only within the part's height (a broken trunk is a low stump).
   local top=w.part.CFrame.Position.Y+w.part.Size.Y/2
   local bottom=w.part.CFrame.Position.Y-w.part.Size.Y/2
   if hit.Position.Y<=top and hit.Position.Y>=bottom and (not floor or hit.Distance<floor.Distance) then floor=hit end
  end
 end
 return floor
end
function floorRaycast(origin,delta,params)
 if delta.Y<0 and origin.Y+delta.Y<FLOOR_REACH then
  local travel=math.max(0,origin.Y-FLOOR_REACH)
  local t=math.min(1,travel/ -delta.Y)
  return {Position=origin+delta*t,Normal=V.yAxis,Distance=(delta*t).Magnitude,Instance=newGround()}
 end
 if delta.Y<0 and origin.Y<=FLOOR_REACH then
  return {Position=origin,Normal=V.yAxis,Distance=0,Instance=newGround()}
 end
 return nil
end
function workspace:GetPartBoundsInBox(cf,size,params)
 local out={}
 for _,model in params.FilterDescendantsInstances do
  if model.root then
   local p=cf:PointToObjectSpace(model.root.Position)
   if math.abs(p.X)<=size.X/2+1 and math.abs(p.Y)<=size.Y/2+1 and math.abs(p.Z)<=size.Z/2+1 then table.insert(out,model.root) end
  end
 end
 return out
end
function workspace:FindFirstChild() return nil end
-- Parts near a point (the camera keeps clear of walls): the spec's walls.
function workspace:GetPartBoundsInRadius(position,radius,params)
 local out={}
 for _,w in Harness.walls do if math.abs(position.X-w.x)<=radius then table.insert(out,w.part) end end
 return out
end
workspace.CurrentCamera=nil

local function emitter() return {IsA=function(_,class) return class=="ParticleEmitter" end,GetAttribute=function() return 4 end,Emit=function(_,count) Harness.effectEmits+=count end} end
local function attachment() return {Clone=function() return attachment() end,GetChildren=function() return {emitter()} end,Parent=nil} end
local assets={VFX={BasicPunch={Attachment=attachment()},ComboPunch={Attachment=attachment()}}}
-- Source root resolution: Lune runs with the repository as cwd, but the same
-- specs must also work from the game folder.
local SRC
for _,candidate in {"games/ninja-duel/src","src"} do
 if fs.isDir(candidate) then SRC=candidate break end
end
assert(SRC,"Could not locate ninja-duel src; run lune from the repository root or games/ninja-duel")
Harness.srcRoot=SRC
local sharedStub
local names={}
for _,dir in {"Shared","Server","Client"} do
 names[dir]={}
 for _,file in fs.readDir(SRC.."/"..dir) do
  if file:match("%.luau$") then local name=file:gsub("%.luau$","");names[dir][name]=dir.."/"..name end
 end
end
Harness.names=names

-- Sound stub records every played SoundId so feedback wiring is auditable.
local sounds={}
Harness.sounds=sounds
local function soundInstance()
 local s={SoundId="",Volume=0,PlaybackSpeed=1,Name="Sound",Parent=nil,Playing=false}
 function s:Play() self.Playing=true;table.insert(sounds,{id=self.SoundId,volume=self.Volume,speed=self.PlaybackSpeed,parent=self.Parent}) end
 function s:Stop() self.Playing=false end
 function s:IsA(class) return class=="Sound" end
 function s:Destroy() self.Parent=nil end
 return s
end

local function newInstance(class)
 if class=="Sound" then return soundInstance() end
 if class=="Motor6D" then
  local m={ClassName="Motor6D",Name="Motor6D",Transform=C.identity,C0=C.identity,C1=C.identity,Parent=nil,Part0=nil,Part1=nil}
  function m:IsA(query) return query=="Motor6D" end
  function m:Destroy() self.Parent=nil end
  return m
 end
 if class=="Humanoid" then
  local h={ClassName="Humanoid",Health=100,MaxHealth=100,WalkSpeed=16,AutoRotate=true}
  function h:IsA(query) return query=="Humanoid" end
  return h
 end
 if class=="Animation" then
  local a={ClassName="Animation",AnimationId="",Name="Animation",Parent=nil}
  function a:IsA(query) return query=="Animation" end
  function a:Destroy() self.Parent=nil end
  return a
 end
 local obj=fakePart()
 obj.ClassName=class;obj.Name=class;obj.Children=obj.children;obj.attributes={}
 function obj:IsA(query) return query==self.ClassName or (query=="BasePart" and self.ClassName=="Part") end
 obj.children=obj.children or {}
 function obj:Play() end
 function obj:Stop() end
 function obj:AdjustSpeed() end
 function obj:GetPropertyChangedSignal() return {Connect=function() end} end
 function obj:FindFirstChildOfClass() return nil end
 function obj:GetChildren() return self.Children end
 function obj:Clone() return newInstance(class) end
 function obj:ClearAllChildren() table.clear(self.Children) end
 function obj:SetAttribute(k,v) self.attributes[k]=v end
 function obj:GetAttribute(k) return self.attributes[k] end
 return obj
end

local cached={}
local envBase={Vector3=V,Vector2=roblox.Vector2,CFrame=C,Color3=roblox.Color3,Enum=roblox.Enum,workspace=workspace,
 RaycastParams={new=function() return {} end},OverlapParams={new=function() return {} end},Instance={new=newInstance},
 TweenInfo={new=function(...) return {...} end},UDim2={fromScale=function(...) return {...} end,fromOffset=function(...) return {...} end},
 Random={new=function() return {NextNumber=function(_,a,b)
  if a and b then return a+(b-a)*0.5 end
  return 0.5
 end} end}}
Harness.envBase=envBase

local function buildRig(folder,def,cf,name)
 local model=fakePart(cf.Position)
 model.CFrame=cf;model.Parent=folder;model.Name=name;model.ClassName="Model"
 model.attributes={};model.bones={};model.joints={}
 function model:SetAttribute(k,v) self.attributes[k]=v end
 function model:GetAttribute(k) return self.attributes[k] end
 function model:IsA(query) return query=="Model" or query=="Instance" end
 function model:FindFirstChild(key) return self.bones[key] end
 function model:FindFirstChildOfClass() return self.hum end
 function model:GetChildren() return {} end
 function model:PivotTo(target)
  local delta=target.Position-self.root.Position
  for _,part in self.bones do part.CFrame=part.CFrame+delta end
  self.root.CFrame=C.lookAt(self.root.Position,self.root.Position+target.LookVector)
 end
 local rootPart=fakePart(cf.Position)
 rootPart.Name="HumanoidRootPart";rootPart.Parent=model;rootPart.CanCollide=true
 function rootPart:IsDescendantOf(other) return other==model end
 model.root=rootPart;model.bones.HumanoidRootPart=rootPart
 local hum={Health=def.Health,MaxHealth=def.Health,WalkSpeed=def.Speed,Parent=model,RigType=roblox.Enum.HumanoidRigType.R15,
  HipHeight=2,AutoRotate=true,JumpPower=68,UseJumpPower=true,BreakJointsOnDeath=false,FloorMaterial=roblox.Enum.Material.Concrete,
  MoveDirection=V.zero,Died={Connect=function() end}}
 -- Stand in for humanoid locomotion: the harness has no physics solver, so a
 -- Move request advances the root by WalkSpeed. Tests must not teleport around
 -- the systems they are checking.
 -- Over one frame, as the real Humanoid does: movement asks twice a frame
 -- (Place1Movement, then Motor.step's clamp) and the last request wins; a
 -- duel's rigs read its clock (Harness.duel) for the frame length. Before, every
 -- request moved the root by 1/60 s on 0.01 s steps: walking and sprinting ran
 -- 3.3x faster than the dashes, chases and flights around them.
 function hum:Move(direction)
  self.MoveDirection=direction or V.zero
  -- Kinetic motion (Motor.move: chase, dash, slam drift) already moved the root
  -- this frame from the velocity it set, as Studio's solver does; walking it a
  -- second time made Motor.move believe a live solver ran and stop integrating,
  -- which dropped every vertical chase headlessly.
  if model.kineticMoved then model.kineticMoved=nil;return end
  local dt=Harness.stepDelta
  local start=rootPart.Position
  local now=self.clock and self.clock()
  if now then
   if self.frameAt~=now then self.lastFrame=self.frameAt;self.frameAt=now;self.frameStart=start
   elseif self.frameEnd and (start-self.frameEnd).Magnitude<1e-6 then start=self.frameStart end
   -- The length of this frame, not the time since this rig last walked: a
   -- body that did not walk for a while (a plunge, a held air string) moved
   -- 0.1 s worth of walking on its first step back (a 6-stud jump headlessly
   -- that no Humanoid makes in Studio).
   if self.frameDt and self.frameDt() then dt=self.frameDt()
   elseif self.lastFrame then dt=math.clamp(now-self.lastFrame,0,.1) end
  end
  local speed=self.WalkSpeed or 0
  local target=start
  -- (19/12) as the Humanoid's: the walk is flat (a direction with a height
  -- walked the rigs into the floor of a roof, tests/Rooftop.spec)
  local flatMove=V.new(self.MoveDirection.X,0,self.MoveDirection.Z)
  if speed>0 and flatMove.Magnitude>0.01 then target=start+flatMove.Unit*speed*dt end
  rootPart.CFrame=roblox.CFrame.new(target)*rootPart.CFrame.Rotation
  self.frameEnd=target
 end
 function hum:ChangeState(state) self.nativeState=state end
 function hum:GetState() return self.nativeState or roblox.Enum.HumanoidStateType.Running end
 function hum:FindFirstChildOfClass() return nil end
 function hum:FindFirstChild() return nil end
 function hum:IsA() return true end
 model.hum=hum
 for _,part in {"LowerTorso","UpperTorso","Head","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand",
   "LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot","Hair","Sash","Eyes"} do
  local p=fakePart(cf.Position);p.Name=part;p.Parent=model
  model.bones[part]=p
 end
 -- Every joint is owned by a bone, and a bone may host several joints. The
 -- lookup must answer for all of them or the motion engine silently skips joints.
 local hosts={}
 for _,joint in JOINT_NAMES do
  local m={Name=joint,Transform=C.identity,Parent=true,C0=C.identity,C1=C.identity,ClassName="Motor6D"}
  function m:IsA(class) return class=="Motor6D" end
  model.joints[joint]=m
  local hostName=JOINT_HOST[joint]
  if hostName then
   hosts[hostName]=hosts[hostName] or {}
   table.insert(hosts[hostName],m)
  end
 end
 for hostName,list in hosts do
  local host=model.bones[hostName]
  if host then
   host.FindFirstChild=function(_,key)
    for _,joint in list do if joint.Name==key then return joint end end
    return model.bones[key]
   end
  end
 end
 return model,hum,rootPart,model.joints
end
Harness.buildRig=buildRig

-- (27/12) Lune's fs.readFile hands over to Lune's own scheduler: a module asked for the first time inside a stand-in thread
-- came back a minute of play later. Whoever runs threads of its own reads them all first.
local sources={}
function Harness.readAll()
 for dir in names do for _,file in fs.readDir(SRC.."/"..dir) do local name=file:match("^(.*)%.luau$");if name then sources[dir.."/"..name]=sources[dir.."/"..name] or fs.readFile(SRC.."/"..dir.."/"..file) end end end
end
local loadModule
loadModule=function(path)
 if cached[path] then return cached[path] end
 local fn=assert(loadstring(sources[path] or fs.readFile(SRC.."/"..path..".luau"),path))
 local env=setmetatable({require=loadModule,script={Parent=names[path:match("^(%w+)/")] }},{__index=function(_,key) return envBase[key] or getfenv()[key] end})
 setfenv(fn,env);cached[path]=fn();return cached[path]
end
Harness.load=loadModule
-- (03/11) The specs read each move's own weight (a Lion Combo "is not light",
-- a burial "is heavy"): they run at the design scale. The game's global
-- damage scale (Config.DamageScale, longer rounds) is kept here for the
-- specs that measure it (the damage-scale test, the balance sim).
do
 local Config=loadModule("Shared/Config")
 Harness.GameDamageScale=Config.DamageScale or 1
 Config.DamageScale=1
 -- (21/12) The specs of the village before François's plan keep that village
 -- (its places, its layout); the plan's has its own spec, tests/VillagePlan,
 -- which asks for it before anything is loaded: NINJA_VILLAGE=force.
 local okEnv,process=pcall(require,"@lune/process")
 local want=okEnv and process.env.NINJA_VILLAGE
 if Config.Hub then Config.Hub.Village=if want and want~="" then want else "old" end
 -- (23/12) likewise the round village (Shared/RoundVillage): the specs that
 -- measure the village before it keep that one's places; its own spec,
 -- tests/RoundVillage, asks for them: NINJA_ROUND=on.
 if Config.Hub then Config.Hub.Round=okEnv and process.env.NINJA_ROUND=="on" end
end
Harness.cached=cached

local localPlayer={UserId=1,Name="QAPlayer",Character=nil,Parent=true}
function localPlayer:GetMouse() return {Hit=CFrame.new(0,3,0),Target=nil} end
local playerService={LocalPlayer=localPlayer,GetPlayers=function() return {localPlayer} end,PlayerAdded={Connect=function() end},
 PlayerRemoving={Connect=function() end},CharacterAutoLoads=true}
Harness.localPlayer=localPlayer
Harness.Players=playerService

-- (Headless) The task library: deferred work never runs here (a UI that
-- fills its portraits later, a warm-up), but the calls exist as in Roblox.
envBase.task=envBase.task or {spawn=function() end,defer=function() end,delay=function() end,wait=function() return 0 end}
envBase.game={GetService=function(_,name)
 if name=="ReplicatedStorage" then
  sharedStub=sharedStub or setmetatable({BanglaAssets=assets,WaitForChild=function(_,key) return assets end,BuildFingerprint={Value="headless"}},{__index=names.Shared})
  return {NinjaDuel=sharedStub}
 end
 if name=="Players" then return playerService end
 if name=="Debris" then return {AddItem=function() end} end
 if name=="RunService" then return {IsStudio=function() return false end,Heartbeat={Connect=function() end},PreSimulation={Connect=function() end},RenderStepped={Connect=function() end}} end
 if name=="TweenService" then return {Create=function() return {Play=function() end} end} end
 if name=="KeyframeSequenceProvider" then return {GetKeyframeSequenceAsync=function() error("no network") end,RegisterKeyframeSequence=function(_,s) return s end} end
 if name=="ServerStorage" then return {} end
 if name=="SoundService" then return {} end
 if name=="GuiService" then return {AutoSelectGuiEnabled=false,SelectedObject=nil} end
 if name=="StarterGui" then return {SetCoreGuiEnabled=function() end} end
 if name=="UserInputService" then
  local uis={GetFocusedTextBox=function() return nil end,WindowFocusReleased={Connect=function() end},WindowFocused={Connect=function() end},
   TextBoxFocused={Connect=function() end},GamepadDisconnected={Connect=function() end},LastInputTypeChanged={Connect=function() end},
   InputChanged={Connect=function() end},GetLastInputType=function() return roblox.Enum.UserInputType.Keyboard end,
   IsMouseButtonPressed=function() return false end,InputBegan={Connect=function() end},InputEnded={Connect=function() end},
   MouseBehavior=roblox.Enum.MouseBehavior.Default,GetMouseLocation=function() return roblox.Vector2.zero end}
  return uis
 end
 if name=="ProximityPromptService" then return {PromptTriggered={Connect=function() end},PromptShown={Connect=function() end},PromptHidden={Connect=function() end}} end
 if name=="ContextActionService" then return {BindActionAtPriority=function(_,bindName,callback,_,_,...)
  local bindings=Harness.bindings;bindings[bindName]={callback=callback,keys={...}}
 end} end
 error("Unexpected service "..name)
end}
Harness.bindings={}

-- Deterministic duel fixture: real Combat/Brawler/AI against two rigs.
-- Optional kits (SkillBuilds.apply/build results) give a side a skill build:
-- kits.A / kits.B; without them both fighters are the canonical kits.
function Harness.duel(first,second,kits)
 local effects=fakePart();effects.Name="Effects";effects.children={}
 function effects:ClearAllChildren() self.children={} end
 function effects:GetChildren() return self.children end
 function effects:FindFirstChild() return nil end
 local folder=fakePart();folder.Name="Duel_1"
 folder.bones={}
 function folder:FindFirstChild(key) if key=="Effects" then return effects end return nil end
 -- The arena's surfaces as the server perceives them: the spec's walls.
 function folder:GetDescendants() local out={} for _,w in Harness.walls do table.insert(out,w.part) end return out end
 -- The arena floor sits at the origin plane and actors stand 3 studs above it,
  -- exactly like World.arena + World.rig, so grounded and landing logic is real.
  local match={origin=V.zero,phase="Duel",effects=effects,folder=folder,events={},cues={}}
 function match.onCombatEvent(a,event) match.events[event]=(match.events[event] or 0)+1 end
 function match.onCue(a,message) table.insert(match.cues,{actor=a.id,message=message}) end
 local Combat=loadModule("Server/Combat")
 local c=Combat.new(match);c.now=100
 -- The frame length the rigs walk over (hum:Move), as the engine's step.
 local update=c.update
 function c:update(dt,now) self.harnessFrameDt=dt;return update(self,dt,now) end
 local fighters=loadModule("Shared/Fighters")
 local function actor(id,key,z)
  local position=V.new(0,3,z)
  local model,hum,root,joints=buildRig(folder,fighters[key],C.lookAt(position,V.new(0,3,-z)),id)
  hum.clock=function() return c.now end
  hum.frameDt=function() return c.harnessFrameDt end
  return c:add(id,model,hum,root,joints,key,kits and kits[id])
 end
 local a,b=actor("A",first,2.5),actor("B",second,-2.5)
 a.target=b;b.target=a
 -- Face each other explicitly: the fixture must not depend on CFrame quirks.
 a.root.CFrame=C.lookAt(a.root.Position,b.root.Position)
 b.root.CFrame=C.lookAt(b.root.Position,a.root.Position)
 match.finish=function(winner) match.phase="Result";match.winner=winner.id;c:clear() end
 return c,a,b,match
end

-- (Stage 6) the jutsu are ordered by role (R1 + □ △ ○ ×): tests name the
-- technique and get its request, never a hard slot number.
function Harness.slot(a,id)
 for i,spec in a.def.Techniques do if spec.Id==id then return "Technique"..i end end
 error(tostring(a.fighterId)..": no technique "..tostring(id),2)
end

function Harness.step(c,time)
 for _=1,math.max(1,math.ceil(time/.01)) do c:update(.01,c.now+.01) end
end

Harness.fighters=loadModule("Shared/Fighters")
Harness.Attacks=loadModule("Shared/Attacks")
-- Mark the frames in which Motor.move integrated a root (see hum:Move).
do
 local Motor=loadModule("Server/Motor")
 local move=Motor.move
 Motor.move=function(a,c,aim,dt)
  local advanced=move(a,c,aim,dt)
  if a.model and type(a.model)=="table" then a.model.kineticMoved=true end
  return advanced
 end
end
-- A scene of plain instances for client presentation modules (Effects and the
-- per-fighter layers): parenting, children and the calls they make, nothing
-- rendered. Returns the instance constructor and a restore function.
function Harness.stubScene()
 local saved={Instance=envBase.Instance,task=envBase.task,now=workspace.GetServerTimeNow}
 for _,k in {"ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange"} do envBase[k]=roblox[k] end
 local function instance(class)
  local o={ClassName=class,Name=class,children={},props={}}
  -- (BasePart default: client sight effects read it on bodies.)
  -- (13/11 integration: the modelled props, logs and fireball shells of #77
  -- read these, as Roblox gives every part and every instance.)
  if class=="Part" or class=="WedgePart" or class=="MeshPart" then o.props.LocalTransparencyModifier=0;o.props.Transparency=0 end
  local attributes={}
  o.GetAttribute=function(_,k) return attributes[k] end
  o.SetAttribute=function(_,k,v) attributes[k]=v end
  o.GetAttributes=function() return table.clone(attributes) end
  local mt={}
  mt.__index=function(t,k)
   if k=="Parent" then return rawget(t,"_parent") end
   if k=="Position" then local cf=rawget(t,"props").CFrame;return cf and cf.Position or V.zero end
   return rawget(t,"props")[k]
  end
  mt.__newindex=function(t,k,v)
   if k=="Parent" then
    local old=rawget(t,"_parent")
    if old and old.children then local i=table.find(old.children,t);if i then table.remove(old.children,i) end end
    rawset(t,"_parent",v)
    if type(v)=="table" and v.children then table.insert(v.children,t) end
   else rawget(t,"props")[k]=v end
  end
  setmetatable(o,mt)
  o.IsA=function(self,q) return q==self.ClassName or q=="Instance" or (q=="BasePart" and (self.ClassName=="Part" or self.ClassName=="WedgePart")) end
  o.GetChildren=function(self) return table.clone(self.children) end
  o.GetDescendants=function(self)
   local out={}
   local function walk(x) for _,ch in x.children do table.insert(out,ch);walk(ch) end end
   walk(self);return out
  end
  o.FindFirstChild=function(self,name) for _,ch in self.children do if ch.Name==name then return ch end end return nil end
  o.FindFirstChildOfClass=function(self,cl) for _,ch in self.children do if ch.ClassName==cl then return ch end end return nil end
  o.Destroy=function(self) self.Parent=nil end
  o.ClearAllChildren=function(self) table.clear(self.children) end
  o.Emit=function() end;o.Play=function() end;o.Stop=function() end
  o.PivotTo=function(self,cf) if self.PrimaryPart then self.PrimaryPart.CFrame=cf end end
  o.GetPivot=function(self) return if self.PrimaryPart then self.PrimaryPart.CFrame else C.new() end
  return o
 end
 envBase.Instance={new=instance}
 envBase.task={delay=function(_,fn,...) fn(...) end,spawn=function() end,wait=function() end}
 workspace.GetServerTimeNow=function() return 100 end
 return instance,function()
  envBase.Instance=saved.Instance;envBase.task=saved.task;workspace.GetServerTimeNow=saved.now
 end
end
-- (27/12) A key is pressed at the beginning of a frame: a page that came or went in the one before hears it (Client/PageKit).
function Harness.frame() local K=Harness.cached["Client/PageKit"];if type(K)=="table" and K.frame then K.frame+=1 end end
return Harness
