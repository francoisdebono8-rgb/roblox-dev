-- (19/12, passe commune 5, DEV: « l'aura de charge (attribut NinjaCharging du
-- personnage) ») Charging his chakra in the street (Z held, Server/HubFight):
-- the chakra rises off him in the colour of his kit, from the feet up round the
-- body, and a soft light on him that breathes (the ground ring is DESIGN's ink).
-- Presentation only, on each client, for every player who charges; it goes the
-- moment the attribute does.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Charge={}

-- The kit's chakra colour (the nature its flow is drawn with, Client/ChakraFlowFX)
Charge.COLOR={
	Leaf=Color3.fromRGB(255,196,90),     -- Lee: the gates' strength
	Lion=Color3.fromRGB(255,124,44),     -- Sasuke: fire
	Mirage=Color3.fromRGB(255,90,70),    -- Itachi: fire, darker
	Legion=Color3.fromRGB(176,255,226),  -- Naruto: wind
	Copycat=Color3.fromRGB(150,205,255), -- Kakashi: lightning
	Flashstep=Color3.fromRGB(255,230,120), -- Minato: his yellow flash
	Sand=Color3.fromRGB(218,184,116),    -- Gaara
	GentleFist=Color3.fromRGB(196,216,255), -- Neji
}
Charge.DEFAULT=Color3.fromRGB(110,172,255)
Charge.RISE=NumberRange.new(5,9)       -- studs/s up the body
local live={} -- character -> {holder, conns}

local function seq(points)
	local k={} for _,p in points do table.insert(k,NumberSequenceKeypoint.new(p[1],p[2])) end
	return NumberSequence.new(k)
end

function Charge.colorOf(player)
	local kit=player and player:GetAttribute("NinjaKit")
	return Charge.COLOR[kit or ""] or Charge.DEFAULT
end

local function off(character)
	local l=live[character]
	if not l then return end
	live[character]=nil
	for _,e in l.emitters do e.Enabled=false end
	if l.step then l.step:Disconnect() end
	task.delay(.8,function() if l.holder then l.holder:Destroy() end end)
end

local function on(character,color)
	if live[character] then return end
	local root=character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local holder=Instance.new("Folder");holder.Name="NinjaChargeAura"
	local feet=Instance.new("Attachment");feet.Name="ChargeFeet";feet.Position=Vector3.new(0,-2.6,0);feet.Parent=root
	local body=Instance.new("Attachment");body.Name="ChargeBody";body.Parent=root
	local emitters={}
	-- soft wisps off the feet, up round the body (a column, not a fog, no sparks)
	local up=Instance.new("ParticleEmitter")
	up.Texture="rbxasset://textures/particles/smoke_main.dds";up.LightEmission=1;up.LightInfluence=0
	up.Color=ColorSequence.new(Color3.new(1,1,1):Lerp(color,.4),color)
	up.Size=seq({{0,.7},{.5,.5},{1,.1}});up.Transparency=seq({{0,.45},{.7,.6},{1,1}})
	up.Lifetime=NumberRange.new(.5,.8);up.Rate=36;up.Speed=Charge.RISE;up.SpreadAngle=Vector2.new(12,12)
	up.EmissionDirection=Enum.NormalId.Top;up.Shape=Enum.ParticleEmitterShape.Cylinder
	up.ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward;up.ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface
	up.Parent=feet
	table.insert(emitters,up)
	-- the flame of chakra round the body
	local flame=Instance.new("ParticleEmitter")
	flame.Texture="rbxasset://textures/particles/fire_main.dds";flame.LightEmission=.8;flame.LightInfluence=0
	flame.Color=ColorSequence.new(color);flame.Size=seq({{0,1.6},{1,.4}});flame.Transparency=seq({{0,.75},{.5,.6},{1,1}})
	flame.Lifetime=NumberRange.new(.35,.6);flame.Rate=22;flame.Speed=NumberRange.new(3,5);flame.SpreadAngle=Vector2.new(25,25)
	flame.EmissionDirection=Enum.NormalId.Top;flame.LockedToPart=true
	flame.Parent=body
	table.insert(emitters,flame)
	-- (19/12, DESIGN) the ground ring is DESIGN's ink ring (InkMarks.charge): none here, and no sparks
	local light=Instance.new("PointLight");light.Color=color;light.Range=9;light.Brightness=1.4;light.Parent=root
	holder.Parent=workspace
	local born=os.clock()
	local l={holder=holder,emitters=emitters}
	l.step=RunService.RenderStepped:Connect(function()
		if not root.Parent then off(character) return end
		light.Brightness=1.2+math.sin((os.clock()-born)*5)*.25
	end)
	l.holder=holder
	-- the light and the attachments go with the aura
	holder.Destroying:Connect(function() light:Destroy();feet:Destroy();body:Destroy() end)
	live[character]=l
end

local function watch(player)
	local function bind(character)
		local function refresh()
			if character:GetAttribute("NinjaCharging")==true then on(character,Charge.colorOf(player)) else off(character) end
		end
		character:GetAttributeChangedSignal("NinjaCharging"):Connect(refresh)
		refresh()
	end
	if player.Character then bind(player.Character) end
	player.CharacterAdded:Connect(bind)
	player.CharacterRemoving:Connect(off)
end

function Charge.start()
	for _,p in Players:GetPlayers() do watch(p) end
	Players.PlayerAdded:Connect(watch)
end

return Charge
