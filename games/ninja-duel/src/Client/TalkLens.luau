-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/ECRANS.md « Dialogue ») Who speaks is there, in the street. The lens leaves
-- the walker's back and comes before the speaker's face (620 ms); another one who answers stands at his side, and the lens goes
-- over to him; at the end it is given back beside the walker. The ones who speak are copies of the village's own, seen by him
-- alone: the host of the tournament waits at his stadium, the words are said at the gate.
--   Lens.begin()               false when there is no room for it (or no body, no lens): the words are said over the street
--   Lens.speak(model,moves)    who it looks at now, and how he stands ({{pose, s}…}: Client/PageActor); nil: it stays there
--   Lens.near(model,at)        (27/12, Client/ModelInk) before someone who is really there, a master in his street: no copy of him;
--                              `at`: {x, tall, foot}, where he stands in the picture. Again with another one: it glides over to him
--   Lens.finish()              it goes back
--   Lens.holds()               the lens is its own: the village leaves it alone (Client/HubClient)
-- Presentation only: nothing is sent, the others see him stand.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local K=require(script.Parent.PageKit)
local L={}
L.TIME={come=.62,go=.40,turn=.42}
-- where he stands in the picture, as the mock-ups have the guard: his middle, his height, his feet (parts of the picture).
-- (The drawing is 1.12 high for a head half as wide as a Roblox one: at that height his arms left the picture.)
L.DESK={x=.79,tall=1,foot=1.10}
L.PHONE={x=.755,tall=1,foot=1.10}
L.FAR,L.NEAR=9,5.5   -- from the lens to him (studs)
L.AWAY=7.2           -- from the walker to him
L.BESIDE=5           -- from him to the next one (31/12, seen in Studio: at 3.1 his pointing arm went through the other's sleeve, and he stayed half in the other's picture)
L.SIDE=12            -- how much of his side is seen (degrees)
L.FRESH=.24          -- a copy's clothes take that long to sit on it: it is hidden until then
L.STEP=1.2           -- how much higher or lower than the walker he may stand
L.SOFT=.32           -- how soft the street is behind him
-- before someone who is really there: the lens further away and longer, as the mock-ups have him (his head is not swollen, the
-- street behind him is near); from one to the next; how far aside of his face he is seen, the one liked best first (degrees;
-- below nought he looks towards what is written at his side); how much a side is worth less for another one of them behind
-- what is written
L.REAL={far=15,slide=.48,sides={-10,8,-26,24,-42,40},crowd=.35}
local STEP="NinjaTalkLens"

-- ------------------------------------------------------------------ pure
-- Where the lens stands for someone at the origin, `his` studs high, who looks towards `turn` (degrees): {its place, what it
-- looks at, its angle}. It is level, and put aside so that he stands at `at.x`.
function L.frame(turn:number,far:number,his:number,aspect:number,at:any):(Vector3,Vector3,number)
	local half=his/(at.tall*2)
	local aside=(.5-at.x)*2*half*aspect
	local up=(at.foot-.5)*2*half
	local a=math.rad(turn)
	local dx,dz=math.sin(a),math.cos(a)
	return Vector3.new(dx*far+dz*aside,up,dz*far-dx*aside),Vector3.new(dz*aside,up,-dx*aside),math.deg(2*math.atan(half/far))
end
-- Where he stands: among `sides` {turn (from the walker to him), room, deep}, the ones with room for him; then the deepest
-- street behind him, and the least turn from where the walker's lens looks.
function L.best(sides:{any},from:number):any?
	local best,score=nil,-math.huge
	for _,s in sides do
		if s.room<L.AWAY then continue end
		local v=math.min(s.deep,200)*.35-math.abs((s.turn-from+180)%360-180)*.55
		if v>score then best,score=s,v end
	end
	return best
end
-- Whether someone who stands at `o` is in the picture of a lens at `eye` that looks along `way` (on the ground, his arms too:
-- `arm`, how far from him they go).
L.ARM=3.4 -- (the walker's own, held out as he stands about)
function L.sees(eye:Vector3,way:Vector3,fov:number,aspect:number,o:Vector3,arm:number?):boolean
	local w,d=Vector3.new(way.X,0,way.Z).Unit,Vector3.new(o.X-eye.X,0,o.Z-eye.Z)
	local ahead=d:Dot(w)
	if ahead<=0 then return false end
	local aside=math.abs(d.X*w.Z-d.Z*w.X)
	return aside-(arm or 2)<ahead*math.tan(math.rad(fov/2))*aspect
end
-- In a window less wide than 16:9 he comes in as much as his arms ask.
function L.place(at:any,aspect:number):any return if aspect<16/9 then {x=math.max(.5,1-(1-at.x)*16/9/aspect),tall=at.tall,foot=at.foot} else at end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function toward(turn) local a=math.rad(turn);return Vector3.new(math.sin(a),0,math.cos(a)) end

-- ------------------------------------------------------------------ on, off
L.s={x=0,v=0}
L.slide={x=1,v=0}
function L.holds():boolean return L.holding==true end
-- It takes the lens from the walker: what it will give back.
function L.hold(root,char,cam)
	L.root,L.char=root,char
	L.bodies={};L.stood=0;L.at=nil;L.was=nil
	L.offset=cam.CFrame.Position-root.Position;L.home=cam.CFrame.Rotation;L.fov=cam.FieldOfView
	L.s.x,L.s.v=0,0
	L.holding,L.on=true,true
	L.soft=K.make("DepthOfFieldEffect",game:GetService("Lighting"),{Name="NinjaTalkSoft",FarIntensity=0,NearIntensity=0,FocusDistance=L.FAR,InFocusRadius=5})
	pcall(function() RunService:UnbindFromRenderStep(STEP) end)
	RunService:BindToRenderStep(STEP,Enum.RenderPriority.Camera.Value+4,function(dt)
		local ok,err=pcall(L.step,math.min(dt,.05))
		if not ok then if not L.told then L.told=true;warn("[TalkLens] "..tostring(err)) end;L.leave() end
	end)
end
-- Someone who is really there: the lens comes before his face, where the street leaves it the most room.
function L.near(model:any,at:any):boolean
	local him=model and (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart"))
	local char=Players.LocalPlayer and Players.LocalPlayer.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local cam=workspace.CurrentCamera
	if not him or not root or not cam then return false end
	if L.holding and L.folder then L.leave() end -- (someone was speaking there: his copy goes first)
	if not L.holding then L.hold(root,char,cam) end
	L.on=true
	local view=cam.ViewportSize
	local aspect=view.X/math.max(view.Y,1)
	local seal=string.format("%.2f %.2f %.2f",at.x,at.tall,aspect)
	local b=L.bodies[model]
	if not b or b.seal~=seal then
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Exclude
		local hub=workspace:FindFirstChild("NinjaDuelHub")
		local out={char,model}
		for _,folder in {hub and hub:FindFirstChild("Masters") or false,workspace:FindFirstChild("KonohaFolk") or false,workspace:FindFirstChild("KonohaLife") or false} do if folder then table.insert(out,folder) end end
		params.FilterDescendantsInstances=out
		local down=workspace:Raycast(him.Position,Vector3.new(0,-8,0),params)
		local was=b
		local FAR=L.REAL.far
		b={real=model,seal=seal,floor=if down then down.Position else him.Position-Vector3.new(0,3,0),his=L.tall(model),far=FAR}
		local face=flat(him.CFrame.LookVector)
		-- (he is not in the picture's middle: the lens stands as much aside)
		local turn=math.deg(math.atan2(face.X,face.Z))-math.deg(math.atan((.5-at.x)*b.his/at.tall*aspect/FAR))
		local mouth=Vector3.new(0,3.4,0)
		local others={}
		for _,m in if model.Parent then model.Parent:GetChildren() else {} do
			local r=m~=model and m:IsA("Model") and m:FindFirstChild("HumanoidRootPart");if r then table.insert(others,r.Position) end
		end
		local best=-math.huge
		for i,side in L.REAL.sides do
			local p,look,fov=L.frame(turn+side,FAR,b.his,aspect,at)
			local way=p-mouth
			local wall=workspace:Raycast(b.floor+mouth,way*((way.Magnitude+1)/way.Magnitude),params)
			local far=if wall then math.clamp((wall.Distance-1)/way.Magnitude,0,1) else 1
			local v=far-i*.001
			for _,o in others do if L.sees(b.floor+p,look-p,fov,aspect,o) then v-=L.REAL.crowd;break end end
			if v>best then best=v;b.far,b.turn=math.clamp(far*FAR,L.NEAR,FAR),turn+side end
		end
		L.bodies[model]=b
		if was and L.at==was then L.at=b end
	end
	b.place=at
	if L.at~=b then L.was=if L.at then L.now else nil;L.at=b;L.slide.x,L.slide.v=if L.was then 0 else 1,0 end
	return true
end
function L.begin():boolean
	if L.holding and L.at and L.at.real then L.leave() end
	if L.holding then L.on=true;return true end
	local char=Players.LocalPlayer and Players.LocalPlayer.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local cam=workspace.CurrentCamera
	if not root or not cam then return false end
	local folder=Instance.new("Folder");folder.Name="NinjaDuelTalk"
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char,folder}
	local function ray(from,to) return workspace:Raycast(from,to,params) end
	local down=ray(root.Position,Vector3.new(0,-14,0))
	local floor=if down then down.Position else root.Position-Vector3.new(0,3,0)
	local look=flat(cam.CFrame.LookVector)
	local sides={}
	for i=0,15 do
		local turn=i*22.5
		local d=toward(turn)
		local wall=ray(floor+Vector3.new(0,3,0),d*(L.AWAY+2))
		local at=floor+d*L.AWAY
		local ground=ray(at+Vector3.new(0,3.5,0),Vector3.new(0,-7,0))
		local s={turn=turn,room=if wall then wall.Distance-1.6 else L.AWAY+2,deep=200,floor=ground and ground.Position}
		if not ground or math.abs(ground.Position.Y-floor.Y)>L.STEP then s.room=0 end
		if s.room>=L.AWAY then
			local far=ray(at+Vector3.new(0,4.4,0),d*200);if far then s.deep=far.Distance end
		end
		table.insert(sides,s)
	end
	local b=L.best(sides,math.deg(math.atan2(look.X,look.Z)))
	if not b then return false end
	L.folder,L.params,L.ray=folder,params,ray
	folder.Parent=workspace
	L.floor,L.turn=b.floor,(b.turn+180)%360 -- (he looks back at the walker)
	L.hold(root,char,cam)
	return true
end
-- His copy, stood in the street: the first where the lens came for, the next one at the picture's right of the last.
function L.stand(model):any?
	local Actor=require(script.Parent.PageActor)
	pcall(function() Actor.extend(require(script.Parent.MenuPoses)) end)
	local n=L.stood
	local side=toward(L.turn+90) -- (the lens' own right, looking at him)
	local at=L.floor+side*L.BESIDE*n
	if n>0 then
		-- (a wall there: the other side of him)
		if L.ray(L.floor+Vector3.new(0,3,0),side*(L.BESIDE*n+1.4)) then at=L.floor-side*L.BESIDE*n end
		local ground=L.ray(at+Vector3.new(0,3.5,0),Vector3.new(0,-7,0));if ground then at=ground.Position end
	end
	local actor=Actor.new(L.folder,CFrame.lookAt(at,at+toward(L.turn)))
	actor.stance,actor.ground,actor.breath,actor.angle=true,true,true,L.SIDE
	local ok,taken=pcall(actor.take,actor,model)
	if not ok then warn("[TalkLens] "..tostring(taken)) end
	if not ok or not taken then return nil end
	L.stood+=1
	local b={actor=actor,floor=at,born=os.clock(),seen=0,his=L.tall(actor.model)}
	-- how far the lens can be from him
	local d=toward(L.turn)
	local wall=L.ray(at+Vector3.new(0,3.4,0),d*(L.FAR+1))
	b.far=math.clamp(if wall then wall.Distance-1 else L.FAR,L.NEAR,L.FAR)
	L.bodies[model]=b
	return b
end
-- His height as he stands, hair and all.
function L.tall(m):number
	local low,top=math.huge,-math.huge
	for _,p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency<.9 and p.Name~="HumanoidRootPart" then
			local c,h=p.CFrame,p.Size/2
			local r=math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z
			top=math.max(top,c.Position.Y+r);low=math.min(low,c.Position.Y-r)
		end
	end
	return if top>low then math.clamp(top-low,4.6,7.4) else 5.6
end
function L.speak(model:any?,moves:any?)
	if not (L.holding and L.on and L.folder) then return end
	local b=model and (L.bodies[model] or L.stand(model)) or nil
	if not b then return end
	b.actor:pose(moves or {{"Down",.25}})
	if L.at~=b then L.was=if L.at then L.now else nil;L.at=b;L.slide.x,L.slide.v=if L.was then 0 else 1,0 end
end
function L.finish() L.on=false end

-- ------------------------------------------------------------------ what moves
-- The one it looks at, as the lens sees him: {its place, its turn, its angle}.
function L.view(b,view)
	local aspect=view.X/math.max(view.Y,1)
	local p,look,fov=L.frame(b.turn or L.turn,b.far,b.his,aspect,b.place or L.place(if K.isPhone(view) then L.PHONE else L.DESK,aspect))
	return {eye=b.floor+p,rot=CFrame.lookAt(b.floor+p,b.floor+look).Rotation,fov=fov}
end
function L.step(dt:number)
	local cam=workspace.CurrentCamera
	if not cam or not (L.root and L.root.Parent) then L.leave();return end
	K.still=K.reduced()
	local busy=K.spring(L.s,if L.on and L.at then 1 else 0,if L.on then L.TIME.come else L.TIME.go,dt)
	K.spring(L.slide,1,if L.at and L.at.real then L.REAL.slide else L.TIME.turn,dt)
	K.still=nil
	local u=L.s.x
	local eye,rot,fov=L.root.Position+L.offset,L.home,L.fov
	if L.at then
		local to=L.view(L.at,cam.ViewportSize)
		if L.was and L.slide.x<1 then local w=L.slide.x;to={eye=L.was.eye:Lerp(to.eye,w),rot=L.was.rot:Lerp(to.rot,w),fov=L.was.fov+(to.fov-L.was.fov)*w} end
		L.now=to
		eye,rot,fov=eye:Lerp(to.eye,u),rot:Lerp(to.rot,u),fov+(to.fov-fov)*u
	end
	cam.CameraType=Enum.CameraType.Scriptable
	cam.FieldOfView=fov
	cam.CFrame=CFrame.new(eye)*rot
	if L.soft then L.soft.FarIntensity=L.SOFT*math.clamp(u,0,1);L.soft.FocusDistance=if L.at then L.at.far else L.FAR end
	-- those who speak: hidden while their clothes are cut to them, gone with the lens
	local now=os.clock()
	for _,b in L.bodies do
		if b.real then continue end
		b.actor:step()
		local goal=if now-b.born<L.FRESH then .015 else 1
		b.seen=if L.on then math.min(goal,b.seen+dt/.18) else math.min(b.seen,u)
		L.show(b,b.seen)
	end
	-- (the lens goes by him: his own body is not drawn against it; nor whoever stands before it)
	L.clear(eye,u)
	if not L.on and not busy and u<=0 then L.leave() end
end
function L.show(b,v:number)
	if b.drawn==v then return end
	b.drawn=v
	for _,p in b.actor.model:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier=1-v elseif p:IsA("SurfaceGui") then p.Enabled=v>.5 end end
end
L.ROOM=3
function L.clear(eye:Vector3?,u:number?)
	L.gone=L.gone or {}
	local Menu=require(script.Parent.MenuScene)
	local seen={}
	if eye then
		local a,b={eye.X,eye.Z},if L.at then {L.at.floor.X,L.at.floor.Z} else {eye.X,eye.Z}
		local real=L.at and L.at.real or nil
		if (flat(L.root.Position)-flat(eye)).Magnitude<L.ROOM and math.abs(eye.Y-L.root.Position.Y)<4 then seen[L.char]=true end
		-- (he walks about while someone who is really there is looked at: his back is never in that picture)
		-- (31/12, seen in Studio: a patch of skin over the host's legs) nor his elbow, before a copy: he stands just ahead of the lens
		local cam=workspace.CurrentCamera
		if L.at and (u or 0)>.5 and cam then
			local way=cam.CFrame.LookVector
			local ahead=(L.root.Position-eye):Dot(flat(way).Unit)
			if ahead<L.at.far+1.5 and L.sees(eye,way,cam.FieldOfView,cam.ViewportSize.X/math.max(cam.ViewportSize.Y,1),L.root.Position,L.ARM) then seen[L.char]=true end
		end
		local hub=workspace:FindFirstChild("NinjaDuelHub")
		for _,folder in {workspace:FindFirstChild("KonohaFolk") or false,workspace:FindFirstChild("KonohaLife") or false,hub and hub:FindFirstChild("Masters") or false} do
			for _,m in if folder then folder:GetChildren() else {} do
				local root=m:IsA("Model") and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if root and m~=real and ((root.Position-eye).Magnitude<L.ROOM+1.5 or Menu.beside({root.Position.X,root.Position.Z},a,b)<L.ROOM-.6) then seen[m]=true end
			end
		end
	end
	for m in seen do if not L.gone[m] then L.gone[m]=true;Menu.fade(m,1) end end
	for m in L.gone do if not seen[m] then L.gone[m]=nil;if m.Parent then Menu.fade(m,0) end end end
end
-- The lens is given back; nobody of the scene stays.
function L.leave()
	if not L.holding then return end
	L.holding,L.on=false,false
	pcall(function() RunService:UnbindFromRenderStep(STEP) end)
	pcall(L.clear,nil)
	if L.soft then L.soft:Destroy();L.soft=nil end
	if L.folder then L.folder:Destroy();L.folder=nil end
	L.bodies,L.at,L.was,L.now={},nil,nil,nil
	local cam=workspace.CurrentCamera
	if cam then cam.FieldOfView=L.fov or 70;cam.CameraType=Enum.CameraType.Custom end
	if L.after then local f=L.after;L.after=nil;pcall(f) end
end
return L
