-- (DESIGN 19/12, passe commune 5, DEC-057) The marks the street draws in the
-- world, in the ink identity (version 2): small, sharp, readable while he
-- runs, nothing that looks generated.
--   * The chakra leap's target (Client/HubLeap:showMark): a brush ring that
--     closes in on the spot while the jump is held, cream; ready, it snaps
--     to his chakra with a dot of it in the middle. A fixed size on the
--     screen (54 px), so a roof far away reads as well as a branch near.
--   * The charge (Client/HubFightClient:chargeMark): a ring of his chakra
--     painted on the ground round his feet, turning slowly, breathing.
-- His chakra: the player's NinjaNature (Client/InkLogic). The pure parts
-- are headless: tests/InkMarks.spec.luau.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local okA,UIAssets=pcall(function() return require(Shared.UIAssets) end)
local Logic=require(script.Parent.InkLogic)

local Marks={}
Marks.LEAP_PX=54        -- the target's ring on the screen (px)
Marks.FROM=1.7          -- the ring starts this much wider and closes in
Marks.POP=.12           -- the snap when it is ready (s)
Marks.CHARGE=6.5        -- the charge ring's width (studs)

local function id(name) return okA and UIAssets.id and UIAssets.id(name) or nil end

-- ------------------------------------------------------------------ pure
-- The target's look at `progress` (time held over the hold needed, 0..):
-- {scale, alpha (ring transparency), ready, dot (centre dot transparency)}.
function Marks.leapLook(progress:number,sincePop:number?)
	local p=math.clamp(progress,0,1)
	local ready=progress>=1
	-- ease out: most of the closing in the first half of the hold
	local e=1-(1-p)^2
	local scale=Marks.FROM-(Marks.FROM-1)*e
	if ready and sincePop and sincePop<Marks.POP then
		-- the snap: a touch wider, back to one
		scale=1+.18*(1-sincePop/Marks.POP)
	end
	return {scale=scale,alpha=if ready then .05 else .55-.25*e,ready=ready,dot=if ready then 0 else 1}
end
-- The charge ring's breath at time `t`: {scale, alpha, turn (degrees)}.
function Marks.chargeLook(t:number)
	return {scale=1+.06*math.sin(t*5),alpha=.25+.15*(1+math.sin(t*3))/2,turn=(t*40)%360}
end
function Marks.chakra()
	local me=Players.LocalPlayer
	return Logic.chakraOf(me and me:GetAttribute("NinjaNature"))
end

-- ------------------------------------------------------------------ the leap
local leap=nil
local function buildLeap()
	local anchor=Instance.new("Part")
	anchor.Name="NinjaLeapMark";anchor.Anchored=true;anchor.CanCollide=false;anchor.CanQuery=false;anchor.CanTouch=false
	anchor.CastShadow=false;anchor.Transparency=1;anchor.Size=Vector3.new(.2,.2,.2)
	local bill=Instance.new("BillboardGui")
	bill.Name="Mark";bill.Size=UDim2.fromOffset(Marks.LEAP_PX,Marks.LEAP_PX);bill.AlwaysOnTop=true;bill.LightInfluence=0
	bill.ResetOnSpawn=false;bill.Adornee=anchor;bill.StudsOffset=Vector3.new(0,.4,0);bill.Parent=anchor
	local holder=Instance.new("Frame");holder.BackgroundTransparency=1;holder.AnchorPoint=Vector2.new(.5,.5)
	holder.Position=UDim2.fromScale(.5,.5);holder.Size=UDim2.fromScale(1,1);holder.Parent=bill
	local ringId=id("nd_ink_ring_small")
	local ring
	if ringId then
		ring=Instance.new("ImageLabel");ring.Image=ringId;ring.BackgroundTransparency=1;ring.ScaleType=Enum.ScaleType.Stretch
	else
		ring=Instance.new("Frame");ring.BackgroundTransparency=1
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(.5,0);c.Parent=ring
		local s=Instance.new("UIStroke");s.Thickness=3;s.Name="Line";s.Parent=ring
	end
	ring.Name="Ring";ring.Size=UDim2.fromScale(1,1);ring.Parent=holder
	-- an ink shadow under the ring: it reads on a bright roof as on the sky
	local shade=ring:Clone();shade.Name="Shade";shade.Position=UDim2.fromOffset(1,2);shade.ZIndex=0;shade.Parent=holder
	ring.ZIndex=1
	local dot=Instance.new("Frame");dot.Name="Dot";dot.BorderSizePixel=0;dot.AnchorPoint=Vector2.new(.5,.5)
	dot.Position=UDim2.fromScale(.5,.5);dot.Size=UDim2.fromScale(.2,.2);dot.ZIndex=2;dot.Parent=holder
	local dc=Instance.new("UICorner");dc.CornerRadius=UDim.new(.5,0);dc.Parent=dot
	local ds=Instance.new("UIStroke");ds.Color=Logic.INK;ds.Thickness=1.5;ds.Transparency=.3;ds.Parent=dot
	return {anchor=anchor,bill=bill,holder=holder,ring=ring,shade=shade,dot=dot,wasReady=false,popAt=0}
end
local function paint(gui,color,alpha)
	if gui:IsA("ImageLabel") then gui.ImageColor3=color;gui.ImageTransparency=alpha
	else local s=gui:FindFirstChild("Line");if s then s.Color=color;s.Transparency=alpha end end
end
-- `target` {at} or nil (hidden); `progress`: time held over the hold.
function Marks.leap(target,progress)
	if not target then
		if leap then leap.anchor.Parent=nil;leap.wasReady=false end
		return
	end
	leap=leap or buildLeap()
	local now=os.clock()
	local look=Marks.leapLook(progress or 0,now-leap.popAt)
	if look.ready and not leap.wasReady then leap.popAt=now;look=Marks.leapLook(progress or 0,0) end
	leap.wasReady=look.ready
	local chakra=Marks.chakra()
	leap.holder.Size=UDim2.fromScale(look.scale,look.scale)
	paint(leap.ring,if look.ready then chakra else Logic.CREAM,look.alpha)
	paint(leap.shade,Logic.INK,math.min(1,look.alpha+.35))
	leap.dot.BackgroundColor3=chakra;leap.dot.BackgroundTransparency=look.dot
	leap.dot:FindFirstChildOfClass("UIStroke").Transparency=if look.ready then .3 else 1
	leap.anchor.CFrame=CFrame.new(target.at)
	leap.anchor.Parent=workspace.CurrentCamera
end

-- ------------------------------------------------------------------ the charge
local charge=nil
local function buildCharge()
	local disc=Instance.new("Part")
	disc.Name="NinjaChargeRing";disc.Anchored=true;disc.CanCollide=false;disc.CanQuery=false;disc.CanTouch=false
	disc.CastShadow=false;disc.Transparency=1;disc.Size=Vector3.new(Marks.CHARGE,.05,Marks.CHARGE)
	local ringId=id("nd_ink_ring")
	local decal=nil
	if ringId then
		decal=Instance.new("Decal");decal.Face=Enum.NormalId.Top;decal.Texture=ringId;decal.Parent=disc
	end
	return {disc=disc,decal=decal}
end
-- `root` the body charging, or nil (taken down).
function Marks.charge(root)
	if not root then
		if charge then charge.disc.Parent=nil end
		return
	end
	charge=charge or buildCharge()
	local look=Marks.chargeLook(os.clock())
	local w=Marks.CHARGE*look.scale
	charge.disc.Size=Vector3.new(w,.05,w)
	if charge.decal then charge.decal.Color3=Marks.chakra();charge.decal.Transparency=look.alpha
	else charge.disc.Transparency=.6;charge.disc.Color=Marks.chakra();charge.disc.Material=Enum.Material.Neon end
	charge.disc.CFrame=CFrame.new(root.Position-Vector3.new(0,2.95,0))*CFrame.Angles(0,math.rad(look.turn),0)
	charge.disc.Parent=workspace.CurrentCamera
end

return Marks
