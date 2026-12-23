-- What is drawn and nothing stops, out of the lens's way (23/12, DEV, the
-- playtest: leaves, awnings, a roof's edge filling the screen: up to 40 % of
-- a street duel with a fighter hidden). The round village's leaves, awnings,
-- balconies, banners and roof edges (Shared/KonohaKK1) have no collision and
-- no query: the lens's rays (Client/Camera), and Roblox's own follow lens in
-- the streets, never meet them. This keeps every such piece of the village in
-- a grid and, twenty times a second, fades the ones between the lens and
-- whoever it films, or right against the lens; they come back by themselves.
-- For every lens: walking, a duel, an ultimate, the stands, a scene.
-- Presentation only; it reads the lens, never moves it.
local Decor={}
Decor.CELL=32
Decor.EVERY=1/20        -- s between two readings
Decor.ALPHA=.8          -- how clear a piece in the way becomes
Decor.IN=.09            -- s to clear
Decor.OUT=.3            -- s to come back
Decor.SMALL=3           -- a piece smaller than this hides nobody
Decor.NEAR=1.4          -- a piece this near the lens is against it
Decor.REACH=170         -- a subject farther than this is not what is filmed
-- never: grounds, the horizon, a ring's line
Decor.KEEP={Plain=true,Hill=true,Ground=true,Path=true,Line=true,LakeBed=true,Edge=true,HubSpawn=true,["Village ground"]=true,["Floor grain"]=true}

-- ------------------------------------------------------------------ pure
-- "leaf" (a crown: rounder than its box), "frame" (a whole house's beams or
-- its roof: a box mostly empty, only when the lens is in it), "piece".
function Decor.kind(size,material)
	local name=tostring(material and material.Name or material or "")
	if (name=="Grass" or name=="LeafyGrass") and size.Y>3 then return "leaf" end
	if size.Y>18 and math.min(size.X,size.Z)>12 then return "frame" end
	return "piece"
end
function Decor.wanted(name,size,transparency,canQuery)
	if canQuery or (transparency or 0)>=.9 or Decor.KEEP[name] then return false end
	return size.Magnitude>=Decor.SMALL and size.Magnitude<900
end
-- Whether the segment a→b crosses the box `size` at `cf`.
local function crosses(a,b,cf,size)
	local la,lb=cf:PointToObjectSpace(a),cf:PointToObjectSpace(b)
	local d=lb-la
	local t0,t1=0,1
	for _,axis in {"X","Y","Z"} do
		local s,e,h=la[axis],d[axis],size[axis]/2
		if math.abs(e)<1e-6 then
			if s<-h or s>h then return false end
		else
			local u,v=(-h-s)/e,(h-s)/e
			if u>v then u,v=v,u end
			t0=math.max(t0,u);t1=math.min(t1,v)
			if t0>t1 then return false end
		end
	end
	return true
end
Decor.crosses=crosses
local function within(p,cf,size,margin)
	local l=cf:PointToObjectSpace(p)
	return math.abs(l.X)<=size.X/2+margin and math.abs(l.Y)<=size.Y/2+margin and math.abs(l.Z)<=size.Z/2+margin
end
-- Whether a piece stands in the way of a lens at `lens` filming `targets`.
function Decor.inTheWay(kind,cf,size,lens,targets)
	if kind=="frame" then return within(lens,cf,size,-.2) end
	if within(lens,cf,size,Decor.NEAR) then return true end
	local box=if kind=="leaf" then size*.84 else size
	for _,p in targets do if crosses(lens,p,cf,box) then return true end end
	return false
end
-- One step of a piece's clearness toward `want` over `dt`.
function Decor.step(now,want,dt)
	if want>now then return math.min(want,now+Decor.ALPHA*dt/Decor.IN) end
	return math.max(want,now-Decor.ALPHA*dt/Decor.OUT)
end

-- ------------------------------------------------------------------ the grid
Decor.cells={}          -- "x,z" -> {[item]=true}
Decor.items={}          -- part -> {part, kind, keys}
local function key(x,z) return x*8192+z end
function Decor.add(part)
	if Decor.items[part] or not Decor.wanted(part.Name,part.Size,part.Transparency,part.CanQuery) then return nil end
	local item={part=part,kind=Decor.kind(part.Size,part.Material),keys={}}
	local at,size=part.Position,part.Size
	local r=math.sqrt(size.X*size.X+size.Z*size.Z)/2+Decor.NEAR
	local C=Decor.CELL
	for x=math.floor((at.X-r)/C),math.floor((at.X+r)/C) do
		for z=math.floor((at.Z-r)/C),math.floor((at.Z+r)/C) do
			local k=key(x,z)
			local cell=Decor.cells[k]
			if not cell then cell={};Decor.cells[k]=cell end
			cell[item]=true;table.insert(item.keys,k)
		end
	end
	Decor.items[part]=item
	return item
end
function Decor.remove(part)
	local item=Decor.items[part]
	if not item then return end
	Decor.items[part]=nil
	for _,k in item.keys do if Decor.cells[k] then Decor.cells[k][item]=nil end end
end
-- The pieces in the way of `lens` filming `targets`: part -> true.
function Decor.find(lens,targets)
	local C=Decor.CELL
	local x0,x1,z0,z1=lens.X,lens.X,lens.Z,lens.Z
	for _,p in targets do x0=math.min(x0,p.X);x1=math.max(x1,p.X);z0=math.min(z0,p.Z);z1=math.max(z1,p.Z) end
	local out,seen={},{}
	for x=math.floor(x0/C),math.floor(x1/C) do
		for z=math.floor(z0/C),math.floor(z1/C) do
			for item in Decor.cells[key(x,z)] or {} do
				if not seen[item] then
					seen[item]=true
					local part=item.part
					if part.Parent and Decor.inTheWay(item.kind,part.CFrame,part.Size,lens,targets) then out[part]=true end
				end
			end
		end
	end
	return out
end

-- ------------------------------------------------------------------ the frame
Decor.clear={}          -- part -> how clear this makes it now
-- `way`: the pieces in the way now. A piece someone else hid or faded
-- (LocalTransparencyModifier not ours) is left alone.
function Decor.apply(way,dt)
	for part in way do
		if Decor.clear[part]==nil and part.LocalTransparencyModifier<.01 then Decor.clear[part]=0 end
	end
	for part,now in Decor.clear do
		if not part.Parent then Decor.clear[part]=nil;continue end
		if math.abs(part.LocalTransparencyModifier-now)>.02 then Decor.clear[part]=nil;continue end
		local value=Decor.step(now,if way[part] then Decor.ALPHA else 0,dt)
		if value~=now or value>0 then part.LocalTransparencyModifier=value end
		Decor.clear[part]=if value<=0 and not way[part] then nil else value
	end
end
-- Whom the lens films: his own body (its chest and its head), and in a duel
-- the bodies of the fight near the lens.
function Decor.targets(lens)
	local out={}
	local function body(root)
		if root and root.Position and (root.Position-lens).Magnitude<Decor.REACH then
			table.insert(out,root.Position+Vector3.new(0,.6,0));table.insert(out,root.Position+Vector3.new(0,2.4,0))
		end
	end
	local me=game:GetService("Players").LocalPlayer
	local character=me and me.Character
	body(character and character:FindFirstChild("HumanoidRootPart"))
	local duels=workspace:FindFirstChild("NinjaDuels")
	if duels then
		for _,root in Decor.fighters(duels) do body(root) end
	end
	return out
end
-- The fight's bodies, looked for twice a second.
Decor.roots={}
Decor.rootsAt=-1
function Decor.fighters(duels)
	local now=os.clock()
	if now-Decor.rootsAt>.5 then
		Decor.rootsAt=now;Decor.roots={}
		for _,d in duels:GetChildren() do
			for _,m in d:GetChildren() do
				local root=m:IsA("Model") and m:FindFirstChild("HumanoidRootPart")
				if root and #Decor.roots<6 then table.insert(Decor.roots,root) end
			end
		end
	end
	return Decor.roots
end

function Decor.start()
	if Decor.started then return end
	Decor.started=true
	local RunService=game:GetService("RunService")
	task.spawn(function()
		local hub=workspace:WaitForChild("NinjaDuelHub",120)
		if not hub then return end
		-- (a big village arrives in slices: what is already here, then the rest
		-- as it comes)
		local function take(d) if d:IsA("BasePart") then pcall(Decor.add,d) end end
		hub.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then task.defer(take,d) end end)
		hub.DescendantRemoving:Connect(function(d) if Decor.items[d] then Decor.remove(d) end end)
		for i,d in hub:GetDescendants() do
			take(d)
			if i%1500==0 then task.wait() end
		end
	end)
	local acc,way=1,{}
	RunService:BindToRenderStep("NinjaDecorFade",Enum.RenderPriority.Camera.Value+20,function(dt)
		acc+=dt
		if acc>=Decor.EVERY then
			acc=0
			local camera=workspace.CurrentCamera
			local lens=camera and camera.CFrame.Position
			if lens then
				local ok,found=pcall(function() return Decor.find(lens,Decor.targets(lens)) end)
				way=if ok then found else {}
			end
		end
		if next(way)~=nil or next(Decor.clear)~=nil then pcall(Decor.apply,way,dt) end
	end)
end

return Decor
