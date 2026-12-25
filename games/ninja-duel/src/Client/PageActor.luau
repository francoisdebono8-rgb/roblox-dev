-- (DESIGN 25/12, audit UI: 8B) His own ninja on a page's set (Client/Dressing, Client/Dojo):
-- a copy of his body, dressed as asked, that plays the ANIMATEUR's gestures. Its parts are
-- put by its joints (Client/MovePreview: Motor6D or AnimationConstraint, no physics).
--   Actor.new(parent,home)         `home`: where he stands (a CFrame, his root's floor)
--   actor:dress(ids,paint,done)    a new copy in these clothes; the one shown stays until ready
--   actor:play(clips,again)        the gesture once, then its last pose held; another one takes
--                                  it from the pose he is in (BLEND)
--   actor:still()                  back to rest
--   actor:step()                   every frame while the page is open
--   actor:peak(clip)               the moment of a clip that says it best (the stills)
local Players=game:GetService("Players")
local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)
local Preview=require(script.Parent.StylePreview)
local Move=require(script.Parent.MovePreview)
local Authored=Move.Authored
local A={}
A.__index=A
A.BLEND=.12
A.HEIGHT=3
function A.new(parent,home)
	return setmetatable({parent=parent,home=home,angle=18,serial=0,last={}},A)
end
function A:frameOf(model)
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored=true;d.CanCollide=false;d.CanQuery=false;d.CanTouch=false end
	end
	return {model=model,root=root,home=self:stand(),order=Move.links(model)}
end
function A:stand() return self.home*CFrame.new(0,A.HEIGHT,0)*CFrame.Angles(0,math.rad(self.angle),0) end
function A:dress(ids,paint,done)
	local copy=Preview.copy(Players.LocalPlayer.Character)
	if not copy then return false end
	self.serial+=1
	local mine=self.serial
	pcall(function() copy:PivotTo(self.home*CFrame.new(0,-300,0)) end)
	copy.Name="PageNinja";copy.Parent=self.parent
	local styled=false
	for _,id in ids do local it=Shop.item(id);if it and it.slot=="hair" then styled=true end end
	pcall(Preview.hair,copy,styled,paint)
	local okL,layered=pcall(Preview.layered,copy,ids,Preview.published)
	local finished=false
	local function enter()
		if finished then return end
		finished=true
		if self.serial~=mine or not self.parent.Parent then copy:Destroy();return end
		local f=self:frameOf(copy)
		if not f then copy:Destroy();return end
		local old=self.frame
		self.frame=f;self.model=copy
		self:step()
		if old then old.model:Destroy() end
		if done then done(copy) end
	end
	if #ids==0 then enter();return true end
	local holder=Instance.new("Model")
	holder.Name="NinjaOutfit";holder:SetAttribute("NinjaOutfit",table.concat(ids,","));holder:SetAttribute("NinjaPreview",true)
	if okL and #layered>0 then holder:SetAttribute("NinjaLayered",table.concat(layered,",")) end
	if typeof(paint)=="Color3" then holder:SetAttribute("NinjaHairPaint",paint) end
	holder.Parent=copy
	task.spawn(function()
		pcall(function() require(script.Parent.OutfitDress).wear(holder) end)
		enter()
	end)
	task.delay(Preview.PATIENCE,enter)
	return true
end
-- (pure) Where a list of clips is at `t`: the clip and its time, the last held; and whether it is over.
function A.at(clips,length,t)
	for i,name in clips do
		local l=math.max(length(name) or 0,.05)
		if t<l then return name,t,false end
		if i==#clips then return name,l,true end
		t-=l
	end
	return nil,0,true
end
-- (pure) How far a pose is from standing: the sum of its joints' turns.
function A.reach(pose)
	local n=0
	for name,cf in pose or {} do
		local _,angle=cf:ToAxisAngle()
		n+=math.abs(angle)*(if name=="Waist" or name=="Root" then 2 else 1)
	end
	return n
end
function A.peak(clip)
	if not (Authored and Authored.has(clip)) then return 0 end
	local l=Authored.length(clip)
	local best,at=-1,l*.5
	for i=1,11 do
		local t=l*i/12
		local r=A.reach(Authored.sample(clip,t))
		if r>best+.02 then best,at=r,t end
	end
	return at
end
function A:play(clips)
	local list={}
	for _,c in clips or {} do if Authored and Authored.has(c) then table.insert(list,c) end end
	self.from=self.last;self.at0=os.clock()
	self.clips=if #list>0 then list else nil
	return #list>0
end
function A:still() self.from=self.last;self.at0=os.clock();self.clips=nil end
function A:playing()
	if not self.clips then return false end
	local _,_,over=A.at(self.clips,Authored.length,os.clock()-self.at0)
	return not over
end
function A:step()
	local f=self.frame
	if not f then return end
	-- (turned to the side a gesture is best seen from; a hand on him takes over)
	if self.want then
		local off=(self.want-self.angle+180)%360-180
		self.angle+=off*.18
		if math.abs(off)<.5 then self.want=nil end
	end
	f.home=self:stand()
	local t=os.clock()-(self.at0 or 0)
	local T={}
	if self.clips then
		local clip,ct=A.at(self.clips,Authored.length,t)
		for name,cf in Authored.sample(clip,ct) or {} do
			T[Move.NAME[name] or name]=if name=="Root" then cf.Rotation+Vector3.new(0,math.clamp(cf.Y,-1.6,2.4),0) else cf
		end
	end
	local w=math.clamp(t/A.BLEND,0,1)
	if w<1 and self.from then
		local out={}
		for name,cf in self.from do out[name]=cf:Lerp(T[name] or CFrame.identity,w) end
		for name,cf in T do if not out[name] then out[name]=CFrame.identity:Lerp(cf,w) end end
		T=out
	end
	self.last=T
	Move.place(f,T)
end
function A:gone()
	self.serial+=1
	if self.frame then self.frame.model:Destroy() end
	self.frame=nil;self.model=nil;self.clips=nil;self.last={}
end
return A
