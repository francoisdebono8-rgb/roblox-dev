-- What really stands in a box or a ball of the world (23/12, DEV, seen in
-- François's village v2). Roblox's own questions (GetPartBoundsInBox,
-- GetPartBoundsInRadius) answer by each part's BOX. A house's box is the
-- house; but the village's wall, an estate's walls, the stadium's or a tower's
-- are each one drawn mesh whose box is the whole village, the whole yard, the
-- whole sand: every "is there room here?" asked inside answered no (a clone,
-- a reappearance, a leap's landing), and the walking lens, always "inside" the
-- wall, kept it half clear. Here a wide mesh counts only when its shape is
-- really there (GetPartsInPart, against a probe); the rest is answered as before.
local Room={}
-- A mesh wider than this is not its box (studs).
Room.WIDE=24

function Room.wide(part)
	local ok,mesh=pcall(function() return part:IsA("MeshPart") end)
	return ok and mesh==true and math.max(part.Size.X,part.Size.Z)>Room.WIDE
end
-- (pure) `parts` cut in two: the ones their box tells, the wide meshes.
function Room.split(parts)
	local sure,wide={},{}
	for _,p in parts do table.insert(if Room.wide(p) then wide else sure,p) end
	return sure,wide
end

local probes={}
local function probe(shape)
	local p=probes[shape]
	if p and p.Parent then return p end
	p=Instance.new("Part")
	p.Name="RoomProbe";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
	p.Transparency=1;p.CastShadow=false;p.Shape=shape
	p.Parent=workspace
	probes[shape]=p
	return p
end
-- The wide ones whose own shape meets the probe.
local function really(shape,cf,size,wide)
	local ok,found=pcall(function()
		local p=probe(shape)
		p.Size=size;p.CFrame=cf
		local params=OverlapParams.new()
		params.FilterType=Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances=wide
		return workspace:GetPartsInPart(p,params)
	end)
	-- (no such question there, the headless suite: their boxes, as before)
	return if ok and type(found)=="table" then found else wide
end
local function settle(shape,cf,size,parts)
	local sure,wide=Room.split(parts)
	if #wide==0 then return parts end
	for _,p in really(shape,cf,size,wide) do table.insert(sure,p) end
	return sure
end
-- As workspace:GetPartBoundsInBox / GetPartBoundsInRadius.
function Room.inBox(cf,size,params)
	return settle(Enum.PartType.Block,cf,size,workspace:GetPartBoundsInBox(cf,size,params))
end
function Room.inBall(at,radius,params)
	return settle(Enum.PartType.Ball,CFrame.new(at),Vector3.new(radius*2,radius*2,radius*2),workspace:GetPartBoundsInRadius(at,radius,params))
end
return Room
