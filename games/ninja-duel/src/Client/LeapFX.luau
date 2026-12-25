-- The look of the chakra leap (25/12, DEV; François: « ça charge et d'un coup
-- je lâche et je saute très haut façon ninja »; Client/HubLeap, HubMove). What
-- the key does must be seen before it is let go:
--   * the charge: his chakra takes under his soles, two ribbons of it behind
--     them while he runs, a ring on the ground that tightens; full, it snaps
--     bright once (he can let go, or hold it and run on);
--   * the take-off: the ring thrown open on the ground, the dust and a crack
--     when it was full, the ribbons drawn up behind him, the lens widening;
--   * the landing: a ring of dust to the measure of the fall.
-- Presentation only, on each client; the others' the same (Client/HubBody.
-- poseOthers). Nothing here moves a body.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Kit=require(script.Parent.VfxKit)

local FX={}
FX.RIBBON=.26              -- how long a ribbon stays behind a foot (seconds)
FX.RING={7.5,3.4}          -- the ring on the ground: its width as it starts and once full (studs)
FX.LENS={rest=70,gather=66,launch=82,back=.7} -- the lens: gathering, thrown open, back at rest after
FX.SOLE=2.95               -- the ground under the root of a standing body
-- (official libraries only: Pro Sound Effects, and Roblox's own)
FX.SOUND={
	launch={id="rbxassetid://9120711172",volume=.55,speed=.82},
	push={id="rbxassetid://9113524242",volume=.35,speed=.9},
	bound={id="rbxassetid://9126284094",volume=.3,speed=1},
	land={id="rbxasset://sounds/action_jump_land.mp3",volume=.5,speed=.85},
	ready={id="rbxassetid://9126284094",volume=.22,speed=1.7},
}

local function holder()
	local f=workspace:FindFirstChild("NinjaDuelFX")
	if f then return f end
	local mine=workspace:FindFirstChild("NinjaLeapFX")
	if not mine then mine=Instance.new("Folder");mine.Name="NinjaLeapFX";mine.Parent=workspace end
	return mine
end
local function colorOf(character)
	local player=Players:GetPlayerFromCharacter(character)
	if player and player==Players.LocalPlayer then
		local ok,Marks=pcall(function() return require(script.Parent.InkMarks) end)
		if ok and Marks.chakra then
			local okC,c=pcall(Marks.chakra)
			if okC and typeof(c)=="Color3" then return c end
		end
	end
	local ok,Charge=pcall(function() return require(script.Parent.ChargeAuraFX) end)
	return if ok and Charge.colorOf then Charge.colorOf(player) else Color3.fromRGB(110,172,255)
end
function FX.sound(root,name,scale)
	local spec=FX.SOUND[name]
	if not spec or not root then return end
	local s=Instance.new("Sound")
	s.SoundId=spec.id;s.Volume=spec.volume*(scale or 1);s.PlaybackSpeed=spec.speed*(.96+math.random()*.08)
	s.RollOffMinDistance=14;s.RollOffMaxDistance=140;s.Parent=root
	s:Play();Debris:AddItem(s,2.5)
end

-- ------------------------------------------------------------------ the lens
-- One spring on the field of view, mine only; at rest it touches nothing.
local lens={value=nil,want=nil,till=0,conn=nil}
local function lensStep(dt)
	local cam=workspace.CurrentCamera
	if not cam or cam.CameraType~=Enum.CameraType.Custom or not lens.value then
		lens.value=nil
		if lens.conn then lens.conn:Disconnect();lens.conn=nil end
		return
	end
	local want=if os.clock()<lens.till then lens.want else FX.LENS.rest
	lens.value+=(want-lens.value)*(1-math.exp(-dt*(if want>lens.value then 14 else 5)))
	if math.abs(lens.value-FX.LENS.rest)<.05 and os.clock()>=lens.till then
		cam.FieldOfView=FX.LENS.rest;lens.value=nil
		lens.conn:Disconnect();lens.conn=nil
		return
	end
	cam.FieldOfView=lens.value
end
local function look(want,hold)
	local cam=workspace.CurrentCamera
	if not cam or cam.CameraType~=Enum.CameraType.Custom then return end
	lens.value=lens.value or cam.FieldOfView
	lens.want=want;lens.till=os.clock()+hold
	if not lens.conn then lens.conn=RunService.RenderStepped:Connect(lensStep) end
end

-- ------------------------------------------------------------------ the ribbons and the ring
local live=setmetatable({},{__mode="k"}) -- character -> what is on it
local function foot(character,name)
	return character:FindFirstChild(name.."Foot") or character:FindFirstChild(name.." Leg")
end
local function build(character)
	local color=colorOf(character)
	local l={trails={},made={},color=color,level=0,full=false}
	for _,side in {"Left","Right"} do
		local part=foot(character,side)
		if part then
			local a,b=Instance.new("Attachment"),Instance.new("Attachment")
			a.Name="LeapA";b.Name="LeapB"
			a.Position=Vector3.new(0,-part.Size.Y/2,-part.Size.Z*.42);b.Position=Vector3.new(0,-part.Size.Y/2+.1,part.Size.Z*.42)
			a.Parent=part;b.Parent=part
			local t=Instance.new("Trail")
			t.Name="LeapRibbon";t.Attachment0=a;t.Attachment1=b;t.FaceCamera=true;t.LightEmission=1;t.LightInfluence=0
			t.Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.55),color)
			t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.5,.5),NumberSequenceKeypoint.new(1,1)})
			t.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,.15)})
			t.Lifetime=FX.RIBBON;t.MinLength=.05;t.Enabled=false;t.Parent=part
			table.insert(l.trails,t);table.insert(l.made,a);table.insert(l.made,b);table.insert(l.made,t)
		end
	end
	local root=character:FindFirstChild("HumanoidRootPart")
	if root then
		local at=Instance.new("Attachment");at.Name="LeapFeet";at.Position=Vector3.new(0,-FX.SOLE+.15,0);at.Parent=root
		-- wisps licking up from the soles
		local e=Instance.new("ParticleEmitter")
		e.Name="LeapWisps";e.Texture="rbxasset://textures/particles/smoke_main.dds";e.LightEmission=1;e.LightInfluence=0
		e.Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.35),color)
		e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,.05)})
		e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,1)})
		e.Lifetime=NumberRange.new(.18,.34);e.Rate=0;e.Speed=NumberRange.new(5,10);e.SpreadAngle=Vector2.new(24,24)
		e.EmissionDirection=Enum.NormalId.Top;e.Shape=Enum.ParticleEmitterShape.Cylinder;e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface
		e.Parent=at
		local light=Instance.new("PointLight");light.Color=color;light.Brightness=0;light.Range=9;light.Shadows=false;light.Parent=at
		l.wisps,l.light=e,light
		table.insert(l.made,at)
	end
	return l
end
local function of(character)
	local l=live[character]
	if l and l.root~=character:FindFirstChild("HumanoidRootPart") then
		for _,d in l.made do pcall(function() d:Destroy() end) end
		l=nil
	end
	if not l then l=build(character);l.root=character:FindFirstChild("HumanoidRootPart");live[character]=l end
	return l
end
-- The ring on the ground under him: thin, flat, it tightens as the charge fills.
local function ring(l,root,level)
	if not l.ring then
		local p=Instance.new("Part")
		p.Name="LeapRing";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1
		p.Size=Vector3.new(1,.05,1)
		local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize=Vector2.new(256,256);gui.LightInfluence=0;gui.Brightness=2;gui.Parent=p
		local f=Instance.new("Frame");f.AnchorPoint=Vector2.new(.5,.5);f.Position=UDim2.fromScale(.5,.5);f.Size=UDim2.fromScale(.94,.94)
		f.BackgroundTransparency=1;f.Parent=gui
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=f
		local s=Instance.new("UIStroke");s.Color=l.color:Lerp(Color3.new(1,1,1),.35);s.Thickness=5;s.Parent=f
		l.ring,l.stroke=p,s
		table.insert(l.made,p)
	end
	local p=l.ring
	local w=FX.RING[1]+(FX.RING[2]-FX.RING[1])*level
	local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={root.Parent,holder()}
	local hit=workspace:Raycast(root.Position,Vector3.new(0,-FX.SOLE-2.5,0),params)
	if not hit then p.Parent=nil;return end
	local n=hit.Normal
	local right=(if math.abs(n.Y)>.9 then Vector3.xAxis else Vector3.yAxis):Cross(n).Unit
	p.Size=Vector3.new(w,.05,w)
	p.CFrame=CFrame.fromMatrix(hit.Position+n*.05,right,n)
	l.stroke.Transparency=.55-.45*level
	p.Parent=holder()
end

-- Every frame: `level` 0..1 while he charges, nil when he does not.
function FX.charge(character,level)
	if not character then return end
	if not level and not live[character] then return end
	local root=character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local l=of(character)
	local mine=character==(Players.LocalPlayer and Players.LocalPlayer.Character)
	if not level then
		if l.charging then
			l.charging=false;l.full=false
			if l.wisps then l.wisps.Rate=0 end
			if l.light then l.light.Brightness=0 end
			if l.ring then l.ring.Parent=nil end
			-- (the ribbons stay on for the flight: FX.land takes them off)
			if not l.flying then for _,t in l.trails do t.Enabled=false end end
			if mine and not l.flying then look(FX.LENS.rest,0) end
		end
		return
	end
	l.charging=true
	for _,t in l.trails do t.Enabled=true;t.Lifetime=FX.RIBBON*(.6+.4*level) end
	if l.wisps then l.wisps.Rate=(14+46*level)*(Kit.amount or 1) end
	if l.light then l.light.Brightness=.5+1.4*level+(if level>=1 then .3*math.sin(os.clock()*18) else 0) end
	ring(l,root,level)
	if mine then look(FX.LENS.rest+(FX.LENS.gather-FX.LENS.rest)*level,.1) end
	if level>=1 and not l.full then
		-- full: it snaps, once
		l.full=true
		if l.stroke then
			l.stroke.Thickness=16
			TweenService:Create(l.stroke,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Thickness=6}):Play()
		end
		if mine then FX.sound(root,"ready") end
	elseif level<1 then l.full=false end
end

-- A flat ring thrown open on the ground, its dust.
function FX.burst(at,normal,color,size,dust)
	local parent=holder()
	local p=Instance.new("Part")
	p.Name="LeapBurst";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1
	local right=(if math.abs(normal.Y)>.9 then Vector3.xAxis else Vector3.yAxis):Cross(normal).Unit
	p.Size=Vector3.new(size*.3,.05,size*.3);p.CFrame=CFrame.fromMatrix(at+normal*.06,right,normal);p.Parent=parent
	local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize=Vector2.new(256,256);gui.LightInfluence=0;gui.Brightness=2;gui.Parent=p
	local f=Instance.new("Frame");f.AnchorPoint=Vector2.new(.5,.5);f.Position=UDim2.fromScale(.5,.5);f.Size=UDim2.fromScale(.92,.92);f.BackgroundTransparency=1;f.Parent=gui
	local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=f
	local s=Instance.new("UIStroke");s.Color=color;s.Thickness=14;s.Transparency=.05;s.Parent=f
	local info=TweenInfo.new(.34,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
	TweenService:Create(p,info,{Size=Vector3.new(size,.05,size)}):Play()
	TweenService:Create(s,info,{Thickness=1,Transparency=1}):Play()
	Debris:AddItem(p,.4)
	if dust and dust>0 then pcall(Kit.dust,parent,at+normal*.2,math.ceil(4+7*dust),1.1+1.5*dust,nil,7+9*dust) end
end
local function ground(character,root)
	local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character,holder()}
	return workspace:Raycast(root.Position,Vector3.new(0,-FX.SOLE-4,0),params)
end

-- Let go: `level` how full it was, `velocity` where he goes.
function FX.launch(character,level,velocity)
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local l=of(character)
	level=math.clamp(level or 1,0,1)
	l.flying=true
	for _,t in l.trails do t.Enabled=true;t.Lifetime=FX.RIBBON*(1.1+.5*level) end
	local hit=ground(character,root)
	if hit then
		FX.burst(hit.Position,hit.Normal,l.color:Lerp(Color3.new(1,1,1),.4),6+7*level,.35+.65*level)
		if level>=.95 then pcall(Kit.ground,holder(),hit.Position,hit.Normal,"crack",5.5,1.1,.7) end
	end
	FX.sound(root,"launch",.6+.4*level)
	if level>.4 then FX.sound(root,"push",level) end
	if character==(Players.LocalPlayer and Players.LocalPlayer.Character) then
		look(FX.LENS.rest+(FX.LENS.launch-FX.LENS.rest)*(.35+.65*level),.16)
	end
	-- (a flight that never lands: into the water's edge, a duel)
	task.delay(3,function() if live[character]==l and l.flying then FX.land(character,0) end end)
end
-- The second jump: a soft whoosh, a ring of chakra under the feet, in the air.
function FX.bound(character)
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	FX.burst(root.Position-Vector3.new(0,FX.SOLE-.4,0),Vector3.yAxis,colorOf(character):Lerp(Color3.new(1,1,1),.4),5.5,0)
	FX.sound(root,"bound")
end
-- Down: `strength` 0..1, the measure of the fall.
function FX.land(character,strength)
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local l=live[character]
	if l then
		l.flying=false
		for _,t in l.trails do if not l.charging then t.Enabled=false end end
	end
	if not root or strength<=0 then return end
	local hit=ground(character,root)
	if hit then pcall(Kit.dust,holder(),hit.Position+hit.Normal*.2,math.ceil(3+6*strength),.9+1.3*strength,nil,6+8*strength) end
	FX.sound(root,"land",.45+.55*strength)
end

return FX
