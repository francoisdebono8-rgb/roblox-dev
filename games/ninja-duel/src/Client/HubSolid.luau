-- (25/12, DEV; François: « la fluidité des mouvements », « patater quelqu'un ») The people
-- who stand in the village (the masters, the duelists, a challenger, a rogue) are there: he
-- ran through them as through smoke, and a blow that steps in (Shared/HubFight.step) left him
-- inside the one he struck. On his own screen, where his body is moved: an unseen post stands
-- where each of the nearest ones does, that only his body meets (no ray, no lens, no touch).
--   * Never under his feet: above their heads he falls past them.
--   * Never around him: the post waits until he is beside it.
--   * The villagers who walk are not posts: they step out of his way (Client/KonohaFolkFX).
local Solid={}
Solid.__index=Solid
Solid.RADIUS=1.1
Solid.HIGH=5
Solid.NEAR=30      -- studs: the ones near enough to be met before the next look
Solid.MOST=5
Solid.EVERY=.1
Solid.LIST=.5      -- how often the list of who stands there is read again
Solid.KINDS={"NinjaRival","NinjaMaster","NinjaChallenge","NinjaThug","NinjaBoss","NinjaBoard","NinjaMarket"}
Solid.HOLDERS={"Masters","Thugs"}

-- (pure) Whether the post of somebody whose root is at `who` may stand: he (`at`) is not
-- above his head, nor inside it already (`on`: it stands since before).
function Solid.stands(at,who,on)
	if at.Y>who.Y+3.4 then return false end
	if on then return true end
	local x,z=at.X-who.X,at.Z-who.Z
	return x*x+z*z>(Solid.RADIUS+1.05)^2
end
-- (pure) The nearest of `list` ({position=...}) to `at`: no more than MOST, within NEAR.
function Solid.nearest(list,at)
	local out={}
	for _,e in list do
		local d=(e.position-at).Magnitude
		if d<=Solid.NEAR then table.insert(out,{e=e,d=d}) end
	end
	table.sort(out,function(a,b) return a.d<b.d end)
	while #out>Solid.MOST do table.remove(out) end
	for i,o in out do out[i]=o.e end
	return out
end
function Solid.new() return setmetatable({posts={},people={},nextLook=0,nextList=0},Solid) end

local function person(model)
	for _,name in Solid.KINDS do if model:GetAttribute(name)~=nil then return true end end
	return false
end
-- (Who was read before is the same entry: a post stands for an entry, and one made again
-- each time was a post taken away under his hands twice a second. He walked in then.)
function Solid:read()
	local known={}
	for _,e in self.people do known[e.model]=e end
	table.clear(self.people)
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	for _,name in Solid.HOLDERS do
		local holder=hub and hub:FindFirstChild(name)
		for _,model in (holder and holder:GetChildren()) or {} do
			if model:IsA("Model") and person(model) then
				local root=model:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					local e=known[model] or {model=model}
					e.root=root
					table.insert(self.people,e)
				end
			end
		end
	end
end
function Solid:post(i)
	local p=self.posts[i]
	if p and p.Parent then return p end
	p=Instance.new("Part")
	p.Name="NinjaSolid";p.Shape=Enum.PartType.Cylinder
	p.Size=Vector3.new(Solid.HIGH,Solid.RADIUS*2,Solid.RADIUS*2)
	p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1
	p.CustomPhysicalProperties=PhysicalProperties.new(1,0,0,100,1)   -- (he slides round it)
	p.Parent=workspace
	self.posts[i]=p
	return p
end
-- One frame of his walk; `at`: his root.
function Solid:step(now,at)
	if now>=self.nextList then self.nextList=now+Solid.LIST;self:read() end
	if now>=self.nextLook then
		self.nextLook=now+Solid.EVERY
		local list={}
		for _,e in self.people do
			if e.root.Parent then e.position=e.root.Position;table.insert(list,e) end
		end
		local near=Solid.nearest(list,at)
		-- (who had a post keeps it: it stands for him since before)
		local free,held={},{}
		for i=1,Solid.MOST do
			local p=self.posts[i]
			local who=p and p.Parent and self.held and self.held[i]
			if who and table.find(near,who) then held[i]=who else table.insert(free,i) end
		end
		for _,who in near do
			local has=false
			for _,w in held do if w==who then has=true end end
			if not has then
				local i=table.remove(free,1)
				if i then held[i]=who;self:post(i).CanCollide=false end
			end
		end
		self.held=held
		for _,i in free do local p=self.posts[i];if p then p.CanCollide=false end end
	end
	for i,who in self.held or {} do
		local p=self.posts[i]
		if p and p.Parent and who.root.Parent then
			local on=Solid.stands(at,who.position,p.CanCollide)
			if on then p.CFrame=CFrame.new(who.position.X,who.position.Y-3+Solid.HIGH/2,who.position.Z)*CFrame.Angles(0,0,math.pi/2) end
			if p.CanCollide~=on then p.CanCollide=on end
		end
	end
end
function Solid:rest()
	for _,p in self.posts do p.CanCollide=false end
	self.held=nil;self.nextLook=0
end

return Solid
