-- (27/12) A duel in the street, seen by somebody who walks by. The server tells him the nearest one (Server/Onlookers), as it is
-- told to the two who fight, and it is drawn by what draws his own duels (Client/Presentation): their blows, their techniques,
-- what they throw, their bodies on the ground. Nothing of it takes his screen, his camera or his keys; his own duel, as soon as
-- it begins, has the drawing back.
local Onlooker={}
Onlooker.__index=Onlooker
Onlooker.STALE=1.5        -- seconds without a word of it: it is over, or the line is cut
-- A device that cannot: under so many images a second for so long, that duel is left to the walkers' own drawing (on their feet,
-- in their guard: Client/HubBody). His walk comes first.
Onlooker.SLOW={images=22,seconds=3}
function Onlooker.new(presentation)
	return setmetatable({presentation=presentation,data=nil,at=0,off=false,hidden={}},Onlooker)
end
-- One error, and it is not tried again: the walk goes on as before there were duels to look at.
function Onlooker:try(fn)
	local ok,why=pcall(fn)
	if ok then return end
	self:close();self.off=true
	warn("[NinjaDuel] a duel in the street is no longer drawn: "..tostring(why))
end
-- The two bodies of that duel, on this screen: the first one's, the other's; nil: not there (yet).
function Onlooker.bodies(data)
	local duels=workspace:FindFirstChild("NinjaDuels")
	local folder=duels and duels:FindFirstChild(tostring(data.duel))
	if not folder or not data.human or not data.bot then return nil,nil end
	return folder:FindFirstChild(tostring(data.human.id)),folder:FindFirstChild(tostring(data.bot.id))
end
-- What the server says: a picture of the duel he looks at, or that there is none. `current`: what his own screen is at.
function Onlooker:hear(data,current)
	if self.off then return end
	if type(data)~="table" or data.duel==nil or current.human~=nil then self.heavy=nil;return self:close() end
	if self.heavy==data.duel then return end
	local first,other=Onlooker.bodies(data)
	if not first or not other then return self:close() end
	data.seenBody=first
	if not self.data or self.data.duel~=data.duel then self.late=0 end
	self.data=data;self.at=os.clock()
	self:try(function()
		require(script.Parent.HubBody).drawn={[first]=true,[other]=true}
		require(script.Parent.Effects).setLooks(data)
		self.presentation:impacts(data,nil)
	end)
end
-- One frame of it. False: there is none, the game draws what it has to.
function Onlooker:step(current,dt)
	if current.human~=nil and self.data==nil then self:beside(current,dt) return false end
	if next(self.hidden) and current.human==nil then self:clear(nil) end
	local data=self.data
	if not data then return false end
	if current.human~=nil or os.clock()-self.at>Onlooker.STALE or data.seenBody.Parent==nil then self:close();return false end
	self.late=math.max(0,(self.late or 0)+(if dt>1/Onlooker.SLOW.images then dt else -2*dt))
	if self.late>Onlooker.SLOW.seconds then self.heavy=data.duel;self:close();return false end
	local p=self.presentation
	p.inputDir=Vector3.zero;p.lead=nil;p.prediction=nil
	self:try(function() p:smoothStep(data,dt);p:update(data,dt) end)
	return self.data~=nil
end
-- He fights in the street himself: the others who do, not far, at least stand and run there as fighters do. A place holds one
-- fight, but the forest: new players who come together meet their bandit at the same clearing, each his own. Whoever fights
-- inside his ring is not shown to him, nor the line of a ring across his (Onlooker:clear).
function Onlooker:beside(current,dt)
	if self.off or not current.site or typeof(current.human.position)~="Vector3" then return end
	local me=game:GetService("Players").LocalPlayer.Character
	self:try(function()
		self.clearAt=(self.clearAt or 0)-dt
		if self.clearAt<=0 then self.clearAt=.2;self:clear(current,me and me.Parent) end
		require(script.Parent.HubBody).poseNear(require(script.Parent.AuthoredMotion),dt,current.human.position,me and me.Parent)
	end)
end
Onlooker.CLEAR=8          -- studs past his ring where the other two are still in his fight
-- `current` nil: his fight is over, all of them are shown again.
function Onlooker:clear(current,mine)
	local want={}
	local at,radius=current and current.origin,current and current.site and current.site.radius
	if typeof(at)=="Vector3" and type(radius)=="number" then
		local function gap(p) return Vector3.new(p.X-at.X,0,p.Z-at.Z).Magnitude end
		for _,model in require(script.Parent.HubBody).fighters() do
			local root=model.Parent~=mine and model:FindFirstChild("HumanoidRootPart")
			if root and gap(root.Position)<radius+Onlooker.CLEAR then want[model]=true end
		end
		local hub=workspace:FindFirstChild("NinjaDuelHub")
		for _,ring in hub and hub:GetChildren() or {} do
			local centre,r=ring:GetAttribute("Centre"),ring:GetAttribute("Radius")
			-- (his own is where he is)
			if typeof(centre)=="Vector3" and type(r)=="number" and gap(centre)>.5 and gap(centre)<radius+r then want[ring]=true end
		end
	end
	for thing in self.hidden do if not want[thing] then self.hidden[thing]=nil;Onlooker.show(thing,true) end end
	-- (said again each time: their clothes come piece by piece)
	for thing in want do self.hidden[thing]=true;Onlooker.show(thing,false) end
end
function Onlooker.show(thing,on)
	for _,p in thing:GetDescendants() do
		if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier=if on then 0 else 1 end
	end
end
function Onlooker:close()
	if not self.data then return end
	self.data=nil
	pcall(function() require(script.Parent.HubBody).drawn={} end)
	-- (what still burned or flew there, and the doubles)
	pcall(function() local p=self.presentation;p.fx.onlooker=nil;p.fx:reset();p.bodies:reset() end)
end
return Onlooker
