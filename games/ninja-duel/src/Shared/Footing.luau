-- Where a body stands (23/12, DEV, the playtest of the round village: masters,
-- rogues and villagers sunk to the hips, one floating 44 studs up). Every one
-- of them was placed 3 studs over a floor supposed to be at 0; the village's
-- ground is drawn by the terrain now, and it is not flat. The floor is read
-- under each body instead, whatever the map.
local Footing={}
-- The root stands this high over the soles (Server/World.rig, Client/KonohaFolkFX).
Footing.ROOT=3
-- The ray starts this high over the soles (under an awning, not on it) and
-- goes this far down (a body left in the air comes back to the ground).
Footing.UP=5
Footing.DOWN=90
-- A step smaller than this is left alone (.22 between his earth and his paving,
-- Shared/RoundVillage.Floors: the challenger stood in the stones).
Footing.STEP=.12

-- (pure) How far a root at `rootY` must move so its soles are on `floorY`
-- (0: it stands well, or no floor was found).
function Footing.shift(rootY,floorY,lift)
	if type(rootY)~="number" or type(floorY)~="number" then return 0 end
	local d=floorY+(lift or Footing.ROOT)-rootY
	if math.abs(d)<Footing.STEP then return 0 end
	return d
end

-- What a body stands on: the ground, a deck, a roof; never another body, nor
-- something it walks through. nil where there is no world to ask (the
-- headless suite's floor is a duel's flat one, not the village's).
function Footing.params(skip)
	local p=RaycastParams.new()
	if typeof(p)~="RaycastParams" then return nil end
	p.FilterType=Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances=skip or {}
	pcall(function() p.RespectCanCollide=true end)
	-- (23/12) on the water one stands on its unseen floor, not on what the ray calls
	-- its surface (the top of a cell of 4 studs)
	pcall(function() p.IgnoreWater=true end)
	return p
end

-- The players' bodies (one standing where a master appears is no floor).
function Footing.bodies(more)
	local out={}
	pcall(function()
		for _,player in game:GetService("Players"):GetPlayers() do if player.Character then table.insert(out,player.Character) end end
	end)
	for _,x in more or {} do table.insert(out,x) end
	return out
end

-- The floor's height under the soles at `at` (nil: nothing under them).
function Footing.floor(at,params)
	if not params then return nil end
	local ok,hit=pcall(function()
		return workspace:Raycast(at+Vector3.new(0,Footing.UP,0),Vector3.new(0,-Footing.UP-Footing.DOWN,0),params)
	end)
	if ok and hit then return hit.Position.Y end
	return nil
end

-- A standing model (its root anchored) set on the floor under it. Returns how
-- far it moved.
function Footing.settle(model,params)
	local root=model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	if not root then return 0 end
	local soles=root.Position-Vector3.new(0,Footing.ROOT,0)
	local floor=Footing.floor(soles,params)
	-- sunk deeper than the ray's start: look again from higher
	if floor==nil then floor=Footing.floor(soles+Vector3.new(0,20,0),params) end
	local d=Footing.shift(root.Position.Y,floor)
	if d~=0 then model:PivotTo(model:GetPivot()+Vector3.new(0,d,0)) end
	return d
end

return Footing
