-- (22/12, François: « pas de rampe on est des ninjas ») In this village one
-- runs on the water (Server/Village.water: an unseen sheet on it, tagged
-- NinjaWater). What the water answers: at each step a ring opens under the
-- foot that takes it and a few drops fly back; standing, a slow ring now and
-- then; landing on it, a wide one and a splash. Called by Client/HubBody for
-- every body this screen poses. Presentation only.
local TweenService=game:GetService("TweenService")
local Kit=require(script.Parent.VfxKit)

local WaterRunFX={}
WaterRunFX.TAG="NinjaWater"
WaterRunFX.FOAM=Color3.fromRGB(228,245,255)
-- how he moves on it: seconds between two rings, {from, to, seconds} of the ring, drops
WaterRunFX.MOVES={
	run={every=.16,ring={1.1,5.4,.55},drops=4},
	walk={every=.32,ring={.8,3.2,.6},drops=0},
	still={every=1.2,ring={1,4.6,1.4},drops=0},
	land={every=.2,ring={2,12,.85},drops=12},
}
WaterRunFX.RUN=22        -- studs a second: a run
WaterRunFX.AIR=.22       -- off it this long, he lands on it again
WaterRunFX.REACH=5.5     -- how far under the body's centre the water is looked for
WaterRunFX.POOL=20       -- rings at once, on this screen

-- (pure) How he moves on the water, from his speed and how long he was off it.
function WaterRunFX.move(speed,air)
	if (air or 0)>=WaterRunFX.AIR then return "land" end
	return if speed>=WaterRunFX.RUN then "run" elseif speed>2 then "walk" else "still"
end

local pool,used={},0
local function ring()
	used=used%WaterRunFX.POOL+1
	local r=pool[used]
	if r and r.part.Parent then return r end
	local folder=workspace:FindFirstChild("NinjaDuelFX")
	if not folder then folder=Instance.new("Folder");folder.Name="NinjaDuelFX";folder.Parent=workspace end
	local part=Instance.new("Part")
	part.Name="WaterRing";part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false
	part.CastShadow=false;part.Transparency=1;part.Size=Vector3.new(1,.05,1)
	local gui=Instance.new("SurfaceGui")
	gui.Face=Enum.NormalId.Top;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.CanvasSize=Vector2.new(200,200)
	gui.LightInfluence=.4;gui.Parent=part
	local circle=Instance.new("Frame")
	circle.AnchorPoint=Vector2.new(.5,.5);circle.Position=UDim2.fromScale(.5,.5);circle.Size=UDim2.fromScale(.86,.86)
	circle.BackgroundTransparency=1;circle.Parent=gui
	local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(1,0);corner.Parent=circle
	local stroke=Instance.new("UIStroke");stroke.Color=WaterRunFX.FOAM;stroke.Thickness=12;stroke.Parent=circle
	part.Parent=folder
	r={part=part,stroke=stroke};pool[used]=r
	return r
end

-- One ring opening on the water at `at`, `spec` = {from, to, seconds}.
function WaterRunFX.ring(at,spec)
	local r=ring()
	for _,t in r.tweens or {} do t:Cancel() end
	r.part.Size=Vector3.new(spec[1],.05,spec[1]);r.part.CFrame=CFrame.new(at)
	r.stroke.Thickness=14;r.stroke.Transparency=.15
	local info=TweenInfo.new(spec[3],Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
	r.tweens={TweenService:Create(r.part,info,{Size=Vector3.new(spec[2],.05,spec[2])}),
		TweenService:Create(r.stroke,info,{Thickness=2,Transparency=1})}
	for _,t in r.tweens do t:Play() end
	return r
end

local state=setmetatable({},{__mode="k"})
local params
-- Each frame for a body: `f` = {now, grounded, speed}.
function WaterRunFX.step(character,f)
	local st=state[character]
	if not st then st={next=0,foot=0};state[character]=st end
	if not f.grounded then st.airAt=st.airAt or f.now;return end
	local air=if st.airAt then f.now-st.airAt else 0
	if air<WaterRunFX.AIR and f.now<st.next then return end
	st.airAt=nil
	local sheets=game:GetService("CollectionService"):GetTagged(WaterRunFX.TAG)
	local root=character:FindFirstChild("HumanoidRootPart")
	if #sheets==0 or not root then st.next=f.now+1;return end
	if not params then params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include end
	params.FilterDescendantsInstances=sheets
	local hit=workspace:Raycast(root.Position,Vector3.new(0,-WaterRunFX.REACH,0),params)
	-- (off the water: looked for again a little later, not every frame)
	if not hit then st.next=f.now+.12;return end
	local how=WaterRunFX.move(f.speed or 0,air)
	local m=WaterRunFX.MOVES[how]
	st.next=f.now+m.every
	st.foot=1-st.foot
	local foot=if how=="run" or how=="walk" then character:FindFirstChild(if st.foot==1 then "LeftFoot" else "RightFoot") else nil
	local from=if foot then foot.Position else root.Position
	local at=Vector3.new(from.X,hit.Position.Y+.07,from.Z)
	WaterRunFX.ring(at,m.ring)
	if m.drops>0 then
		local v=root.AssemblyLinearVelocity
		local back=Vector3.new(-v.X,0,-v.Z)
		local direction=if how=="run" and back.Magnitude>1 then (back.Unit*.7+Vector3.yAxis).Unit else Vector3.yAxis
		pcall(Kit.burst,workspace:FindFirstChild("NinjaDuelFX"),at+Vector3.new(0,.1,0),"glow",m.drops,{
			Lifetime=NumberRange.new(.3,.55),Speed=if how=="land" then NumberRange.new(12,22) else NumberRange.new(8,14),
			SpreadAngle=if how=="land" then Vector2.new(50,50) else Vector2.new(24,24),
			Color=ColorSequence.new(WaterRunFX.FOAM),LightEmission=.2,
			Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.34),NumberSequenceKeypoint.new(1,.12)}),
			Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,.7)}),
			Acceleration=Vector3.new(0,-70,0),direction=direction})
	end
end

return WaterRunFX
