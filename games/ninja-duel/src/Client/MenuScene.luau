-- (DESIGN 26/12, V6: « donner vie au menu ») Behind the menu (Client/PageMenu): the lens goes round
-- him, from his back to his face, and he answers what is under the hand:
--   duels        he takes his guard              techniques   the signs, then his chakra in his hands
--   dressing     he pulls his sleeve straight    map          his hand over his eyes, one side, the other
--   shop         he looks at his coin, tosses it way          he points where to go
--   settings     his hand behind his ear, he listens, nods to it
-- He is a copy of him (Client/PageActor), his own body unseen the while: nothing is sent, the
-- others see him stand. The street, its people and its light stay as they are.
--   Scene.new()   scene:show(on,key)   scene:act(key)   scene.holding: the lens is its own
-- The way in and the way out are one spring: closed half way, it goes back from there.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local K=require(script.Parent.PageKit)
local S={}
S.__index=S
S.TIME={in_=.62,out=.40,turn=.30}
-- where he stands in the picture (fractions of its width and height: his middle, his height)
S.DESK={x=.215,tall=.645,foot=.835}
S.PHONE={x=.215,tall=.66,foot=.815}
S.FAR=15.5 -- from him to the lens when the street leaves it (studs)
S.NEAR=6
-- what he does: how he comes to it, then what he goes on doing; his side to the reader; his face
S.ACTS={
	duels={enter={{"Guard",.20}},loop={{"GuardLow",.75},{"Guard",1.6}},angle=36,mood="focus"},
	techniques={clips={"Emote.HandSeals"},enter={{"Seal",.22}},angle=6,mood="shut",chakra=true},
	dressing={enter={{"Grip",.20},{"Tug",.38}},loop={{"Grip",1.1},{"Tug",1.28},{"B",1.75},{"B",3.4},{"Grip",3.6},{"Tug",3.8}},angle=20,mood="look"},
	map={enter={{"Look",.26}},loop={{"Look",1.3},{"LookBack",1.75},{"LookBack",3.1},{"Look",3.55}},angle=20,mood="look_far"},
	shop={enter={{"Coin",.22}},loop={{"Coin",1.15},{"CoinUp",1.32},{"CoinUp",1.55},{"Coin",1.95}},angle=14,mood="look",coin={1.15,.62}},
	way={enter={{"Point",.22}},angle=14,mood="joy"},
	settings={enter={{"Listen",.24}},loop={{"Listen",1.5},{"ListenOn",1.8},{"ListenOn",3.0},{"Listen",3.35}},angle=16,mood="look"},
}
-- (V8, review of 26/12: « enrichir légèrement leur variété ») Seen again, an entry has a second answer:
-- the same idea said another way, never a third (what is told must stay learnt).
S.AGAIN={
	duels={clips={"Victory.KunaiTwirl"},enter={{"Guard",.22}},loop={{"GuardLow",.75},{"Guard",1.6}},angle=30,mood="smug"},
	techniques={enter={{"Gather",.26},{"Power",.50}},loop={{"PowerOn",1.1},{"Power",2.2}},angle=10,mood="rage",chakra="fists"},
	dressing={enter={{"Down",.24},{"Heel",.60}},loop={{"Heel",.9},{"Down",1.3},{"Fist",1.7},{"FistOn",2.6},{"B",3.0},{"B",4.2},{"Down",4.5},{"Heel",4.9}},angle=22,mood="look"},
	map={enter={{"Point",.26}},loop={{"Point",1.2},{"Look",1.6},{"Look",2.9},{"Point",3.3}},angle=18,mood="joy"},
	shop={enter={{"Coin",.22}},loop={{"Coin",.35},{"CoinUp",.50},{"CoinUp",.70},{"Coin",1.0},{"Coin",2.4}},angle=14,mood="wow",coin={.35,.55}},
	settings={enter={{"Cross",.26}},loop={{"CrossOn",1.4},{"Cross",2.4},{"Cross",3.6}},angle=14,mood="shut"},
}
-- (pure) His answer to an entry the n-th time it is looked at (1, 2, 1, 2…).
function S.answer(key:string,n:number)
	return (n%2==0 and S.AGAIN[key]) or S.ACTS[key] or S.ACTS.settings
end
-- (pure) The lens on a circle round him: where it is for a turn (degrees), a distance, a height, and
-- how far it is put aside (studs, to its right): {position, what it looks at}, him at the origin.
function S.around(turn:number,far:number,height:number,aside:number,look:number)
	local a=math.rad(turn)
	local dx,dz=math.sin(a),math.cos(a)
	-- its right, looking at him
	local rx,rz=dz,-dx
	return {dx*far+rx*aside,height,dz*far+rz*aside},{rx*aside,look,rz*aside}
end
-- (pure) What the lens needs so that he stands at `fx`, `tall` high, his feet at `foot` (fractions).
function S.frame(far:number,fov:number,aspect:number,fx:number,tall:number,foot:number,his:number):(number,number)
	local t=math.tan(math.rad(fov/2))*far
	return (.5-fx)*2*t*aspect,(foot-.5)*2*t
end
-- (pure) The best way to look at him among `sides` ({turn, front, behind}: the room before the lens and
-- the street behind him, studs): room for the lens first, then the deepest street, then the least turn.
function S.best(sides,from:number)
	local best,score=nil,-math.huge
	for _,s in sides do
		local off=math.abs((s.turn-from+180)%360-180)
		local v=math.min(s.front,S.FAR)*14+math.min(s.behind,260)*.55-off*.12
		if v>score then best,score=s,v end
	end
	return best
end

function S.new() return setmetatable({s={x=0,v=0},on=false,holding=false},S) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
function S:build()
	if self.folder then return end
	-- (the clothes sewn for the pages, Client/Cloth, before he is dressed)
	pcall(function() require(script.Parent.Cloth).wear() end)
	local Actor=require(script.Parent.PageActor)
	pcall(function() Actor.extend(require(script.Parent.MenuPoses)) end)
	self.folder=Instance.new("Folder");self.folder.Name="NinjaDuelMenuScene"
	local a=Actor.new(self.folder,CFrame.identity)
	a.stance=true;a.ground=true;a.breath=true
	self.actor=a
	-- his coin
	local coin=K.make("Part",nil,{Name="Coin",Shape=Enum.PartType.Cylinder,Size=Vector3.new(.08,.44,.44),Color=Color3.fromRGB(240,190,84),Material=Enum.Material.Metal,Reflectance=.12,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false})
	self.coin=coin
	-- his chakra, in his hands
	local glow=K.make("Part",nil,{Name="Chakra",Size=Vector3.one*.2,Transparency=1,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false})
	self.light=K.make("PointLight",glow,{Color=Color3.fromRGB(120,190,255),Range=9,Brightness=0})
	self.sparks=K.make("ParticleEmitter",glow,{Color=ColorSequence.new(Color3.fromRGB(214,238,255),Color3.fromRGB(92,160,255)),LightEmission=.9,LightInfluence=0,Rate=26,Lifetime=NumberRange.new(.35,.8),Speed=NumberRange.new(.6,2.2),SpreadAngle=Vector2.new(180,180),Acceleration=Vector3.new(0,3.4,0),Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.16),NumberSequenceKeypoint.new(1,0)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)}),Enabled=false})
	self.glow=glow
end
-- Where he is, which side the lens takes.
function S:stand()
	local char=Players.LocalPlayer.Character
	local root=char and char:FindFirstChild("HumanoidRootPart")
	local cam=workspace.CurrentCamera
	if not root or not cam then return false end
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=S.crowd({char,self.folder})
	local down=workspace:Raycast(root.Position,Vector3.new(0,-14,0),params)
	local floor=if down then down.Position else root.Position-Vector3.new(0,3,0)
	self.floor=floor
	local chest=floor+Vector3.new(0,3.6,0)
	local out=flat(cam.CFrame.Position-floor)
	local from=math.deg(math.atan2(out.X,out.Z))
	local sides={}
	for i=0,15 do
		local turn=i*22.5
		local d=Vector3.new(math.sin(math.rad(turn)),0,math.cos(math.rad(turn)))
		local front=workspace:Raycast(chest,d*(S.FAR+3),params)
		-- (the lens is put aside: that side must be free too)
		local side=workspace:Raycast(chest+Vector3.new(d.Z,0,-d.X)*5,d*(S.FAR+3),params)
		local behind=workspace:Raycast(chest+Vector3.new(0,1.6,0),d*-260,params)
		table.insert(sides,{turn=turn,front=math.min(if front then front.Distance-1.5 else S.FAR,if side then side.Distance-1.5 else S.FAR),behind=if behind then behind.Distance else 260})
	end
	-- (opened from his back: the lens goes to the other side of him if the street is as good)
	local b=S.best(sides,from+180)
	self.turn1=b.turn;self.far1=math.clamp(b.front,S.NEAR,S.FAR)
	-- where the lens comes from: kept beside him, so that it goes back where it was
	self.from={turn=from,far=out.Magnitude,height=cam.CFrame.Position.Y-floor.Y,fov=cam.FieldOfView}
	self.was=cam.CFrame
	local d=(self.turn1-from+180)%360-180
	self.turn0=self.turn1-d
	self.back=cam.CFrame.Position-floor
	self.backLook=cam.CFrame.LookVector
	self.fov0=cam.FieldOfView
	self.his=self.hisGoal or 5.6
	-- he faces the lens
	local face=Vector3.new(math.sin(math.rad(self.turn1)),0,math.cos(math.rad(self.turn1)))
	self.actor.home=CFrame.lookAt(floor,floor+face)
	local look=flat(root.CFrame.LookVector)
	if look.Magnitude>.1 then
		local l=self.actor.home:VectorToObjectSpace(look.Unit)
		self.actor.angle=math.deg(math.atan2(-l.X,-l.Z))
	end
	return true
end
-- His copy, dressed as he is now.
function S:dress()
	local char=Players.LocalPlayer.Character
	if not char then return end
	local ids,paint=require(script.Parent.StylePreview).worn(char)
	local key=table.concat(ids or {},",")..tostring(paint)
	if self.model and self.model.Parent and self.key==key and self.char==char then return end
	self.key,self.char=key,char
	self.actor:dress(ids or {},paint,function(copy)
		if not (self.model and self.model.Parent) then self.freshAt=os.clock() end
		self.model=copy
		self:tall(copy)
		pcall(function() self.actor:face(self.actor.mood) end)
	end)
end
-- His height as he stands, hair and all (what the lens frames).
function S:tall(m)
	local low,top=math.huge,-math.huge
	for _,p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency<.9 and p.Name~="HumanoidRootPart" then
			local c=p.CFrame;local h=p.Size/2
			local r=math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z
			top=math.max(top,c.Position.Y+r);low=math.min(low,c.Position.Y-r)
		end
	end
	if top>low then self.hisGoal=math.clamp(top-low,4.6,7.4) end
end
function S:hide(on)
	local char=Players.LocalPlayer.Character
	if not char then return end
	for _,p in char:GetDescendants() do
		if p:IsA("BasePart") then p.LocalTransparencyModifier=if on then 1 else 0
		elseif on and p:IsA("Decal") and p.Transparency<1 then self.decals=self.decals or {};if self.decals[p]==nil then self.decals[p]=p.Transparency end;p.Transparency=1 end
	end
	if not on and self.decals then for d,t in self.decals do if d.Parent then d.Transparency=t end end;self.decals=nil end
end
-- His copy has just come: his own body is still seen (PageActor, FRESH).
function S:fresh() return self.model==nil or self.model.Parent==nil or os.clock()-(self.freshAt or 0)<=self.actor.FRESH end
function S:act(key)
	self.want=key
	if not (self.actor and self.on) then return end
	-- (while his own body is still there he stands as it does: two poses in one place were two men, on film)
	if self:fresh() then self.owed=true;return end
	self.owed=nil
	if self.doing==key then return end
	self.seen=self.seen or {};self.seen[key]=(self.seen[key] or 0)+1
	local a=S.answer(key,self.seen[key])
	self.acting=a
	self.doing=key;self.since=os.clock();self.looped=nil
	local still=K.reduced()
	self.actor.want=a.angle
	if a.clips and not still and self.actor:play(a.clips) then self.clip=true else self.clip=nil;self.actor:pose(if still then {{a.enter[#a.enter][1],0}} else a.enter) end
	pcall(self.actor.face,self.actor,a.mood)
	self.coin.Parent=if a.coin then self.folder else nil
	self.glow.Parent=if a.chakra then self.folder else nil
	self.sparks.Enabled=false
end
function S:step(dt)
	local cam=workspace.CurrentCamera
	if not cam then return end
	K.still=K.reduced()
	local busy=K.spring(self.s,if self.on then 1 else 0,if self.on then S.TIME.in_ else S.TIME.out,dt)
	K.still=nil
	local u=self.s.x
	local a=self.actor
	-- he goes on with what he does
	local act=self.doing and self.acting or nil
	if act and not K.reduced() then
		if self.clip and not a:playing() then self.clip=nil;a:pose(act.enter) end
		local last=if self.looped then act.loop[#act.loop][2] elseif act.enter then act.enter[#act.enter][2] else 0
		if act.loop and not self.clip and os.clock()-(a.at0 or 0)>last then self.looped=true;a:pose(act.loop) end
	end
	if self.model and self.model.Parent then
		-- (his own body stays until his copy's clothes are cut: PageActor, FRESH)
		if not self:fresh() then self:hide(true);if self.owed and self.on then self:act(self.want) end end
		a:step()
		self:things(act,dt)
	end
	-- the lens
	local view=cam.ViewportSize
	local aspect=view.X/math.max(view.Y,1)
	local F=if K.isPhone(view) then S.PHONE else S.DESK
	local far=self.far1
	-- (known once he is dressed: the frame settles on it)
	self.his+=((self.hisGoal or self.his)-self.his)*math.min(1,dt*10)
	local fov1=math.deg(2*math.atan(self.his/(F.tall*2*far)))
	local aside,drop=S.frame(far,fov1,aspect,F.x,F.tall,F.foot,self.his)
	local fov=self.fov0+(fov1-self.fov0)*u
	local turn=self.turn0+(self.turn1-self.turn0)*u
	local back=self.back
	local far0=flat(back).Magnitude
	local p,l=S.around(turn,far0+(far-far0)*u,back.Y+(drop-back.Y)*u,aside*u,drop)
	local eye=self.floor+Vector3.new(p[1],p[2],p[3])
	-- (its look: from the one it had to the one on him, turned with it)
	local to=CFrame.lookAt(eye,self.floor+Vector3.new(l[1],l[2],l[3]))
	local home=CFrame.lookAt(eye,eye+self.backLook)
	local w=u*u*(3-2*u)
	local aim=if u>.995 then to else home:Lerp(CFrame.lookAt(eye,self.floor+Vector3.new(l[1]*u,3.4+(drop-3.4)*w,l[3]*u)),math.clamp(u*2.2,0,1))
	cam.CameraType=Enum.CameraType.Scriptable
	cam.FieldOfView=fov
	cam.CFrame=CFrame.new(eye)*(aim-aim.Position)
	self:clear(eye,u<.995)
	if not self.on and not busy and u<=0 then self:leave() end
end
-- (31/12, read while several new players came in together: a clip that works brings them all at once) Whoever moves about in
-- the village, the other players too: none of them is a wall for a lens, and whoever stands before it is not drawn.
--   S.crowd(out)   what a lens' rays go through, added to `out`: the village's own by their folders, each other player's body
--   S.people()     the same, one by one
-- (the passers-by, what lives there, the rogues who walk and the ones who wait at a street's place, the masters at home)
function S.folders():{any}
	local out={}
	for _,name in {"KonohaFolk","KonohaLife","KonohaRogues"} do local f=workspace:FindFirstChild(name);if f then table.insert(out,f) end end
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	for _,name in {"Masters","Thugs"} do local f=hub and hub:FindFirstChild(name);if f then table.insert(out,f) end end
	return out
end
function S.crowd(out:{any}?):{any}
	local list=out or {}
	for _,folder in S.folders() do table.insert(list,folder) end
	for _,body in S.players() do table.insert(list,body) end
	return list
end
function S.players():{any}
	local out={}
	pcall(function()
		for _,p in Players:GetPlayers() do if p~=Players.LocalPlayer and p.Character then table.insert(out,p.Character) end end
	end)
	return out
end
function S.people():{any}
	local out=S.players()
	for _,folder in S.folders() do for _,m in folder:GetChildren() do if m:IsA("Model") then table.insert(out,m) end end end
	return out
end
-- (pure) How far a point is from the line between two others, on the ground.
function S.beside(p,a,b):number
	local dx,dz=b[1]-a[1],b[2]-a[2]
	local t=math.clamp(((p[1]-a[1])*dx+(p[2]-a[2])*dz)/math.max(dx*dx+dz*dz,1e-6),0,1)
	return math.sqrt((p[1]-a[1]-dx*t)^2+(p[2]-a[2]-dz*t)^2)
end
-- (seen on film: a passer-by crossed before the lens, the picture was his back) Whoever is between the
-- lens and him, or against the lens, is not drawn; back once he has gone by.
S.ROOM=3.4
S.NEAR=6.5 -- and round the lens itself, which passes close to people on its way (seen on film: a back, full screen)
function S:clear(eye,moving)
	self.gone=self.gone or {}
	if not moving and os.clock()<(self.clearAt or 0) then return end
	self.clearAt=os.clock()+.08
	local a,b=eye and {eye.X,eye.Z},{self.floor.X,self.floor.Z}
	local seen={}
	for _,m in if eye then S.people() else {} do
		local root=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if root and ((root.Position-eye).Magnitude<S.NEAR or S.beside({root.Position.X,root.Position.Z},a,b)<S.ROOM) then seen[m]=true end
	end
	for m in seen do if not self.gone[m] then self.gone[m]=true;S.fade(m,1) end end
	for m in self.gone do if not seen[m] then self.gone[m]=nil;S.fade(m,0) end end
end
function S.fade(m,v) for _,d in m:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=v end end end
-- The coin in his hand, tossed; the chakra in his hands once the signs are done.
function S:things(act,dt)
	local m=self.model
	if not act or not m then return end
	local hand=m:FindFirstChild("RightHand") or m:FindFirstChild("Right Arm")
	if act.coin and hand then
		local t=os.clock()-(self.actor.at0 or 0)
		local at=hand.CFrame*CFrame.new(0,-hand.Size.Y*.5-.12,-.18)
		local up,spin=0,0
		if self.looped and t>act.coin[1] and t<act.coin[1]+act.coin[2] then
			local q=(t-act.coin[1])/act.coin[2]
			up=4*q*(1-q)*1.15;spin=q*math.pi*6
		end
		self.coin.CFrame=CFrame.new(at.Position+Vector3.new(0,up+.16,0))*self.actor.home.Rotation*CFrame.Angles(spin,.5,math.rad(if up>0 then 90 else 78))
	end
	if act.chakra and hand then
		local other=m:FindFirstChild("LeftHand") or hand
		-- (fists at his hips: it burns in the one the lens sees best)
		self.glow.CFrame=CFrame.new(if act.chakra=="fists" then hand.Position else (hand.Position+other.Position)/2)
		local full=not self.clip and os.clock()-(self.actor.at0 or 0)>.1
		self.sparks.Enabled=full
		self.light.Brightness+=((if full then 1.0+.25*math.sin(os.clock()*9) else 0)-self.light.Brightness)*math.min(1,dt*9)
	end
end
function S:show(on,key)
	on=on==true
	if on==self.on then return end
	if on then
		self:build()
		self.folder.Parent=workspace
		if not self.holding then
			if not self:stand() then return end
			self.holding=true;self.s.x=0;self.s.v=0
			if self.model then
				self.model.Parent=self.folder
				for _,d in self.model:GetDescendants() do if d:IsA("BasePart") then d.CanCollide=false end end
			end
			self.freshAt=os.clock()
			self.actor.want=nil;self.actor:pose({{"B",0}});self.doing=nil
			task.spawn(function() pcall(self.dress,self) end)
			pcall(function() RunService:UnbindFromRenderStep("NinjaMenuLens") end)
			RunService:BindToRenderStep("NinjaMenuLens",Enum.RenderPriority.Camera.Value+4,function(dt)
				local ok,err=pcall(self.step,self,math.min(dt,.05))
				if not ok and not self.told then self.told=true;warn("[MenuScene] ",err) end
			end)
		end
		self.on=true;self.doing=nil
		self:act(key or self.want or "duels")
	else
		self.on=false
		self.sparks.Enabled=false;self.light.Brightness=0
		self.coin.Parent=nil
		-- (he turns back to where he was going while the lens leaves)
		self.actor.want=nil
	end
end
-- The lens is given back, his own body seen.
function S:leave()
	if not self.holding then return end
	self.holding=false;self.on=false
	pcall(function() RunService:UnbindFromRenderStep("NinjaMenuLens") end)
	self:hide(false)
	self.clearAt=0;pcall(self.clear,self,nil)
	pcall(self.actor.face,self.actor,nil)
	-- (read in Studio, 26/12: taken out of the world and put back, his copy's Humanoid gave its torso its
	-- collisions again, inside the player, who was thrown two studs aside and climbed it) the copy stays
	-- in the world, far under the street
	self.coin.Parent=nil;self.glow.Parent=nil
	if self.model and self.model.Parent then self.model:PivotTo(CFrame.new(self.floor-Vector3.new(0,300,0))) else self.folder.Parent=nil end
	local cam=workspace.CurrentCamera
	if cam then cam.FieldOfView=self.fov0;cam.CameraType=Enum.CameraType.Custom end
	if self.after then local f=self.after;self.after=nil;pcall(f) end
end
-- At once (another screen takes the picture in this frame).
function S:cut() if self.holding then self.on=false;self.s.x=0;self:leave() end end
return S
