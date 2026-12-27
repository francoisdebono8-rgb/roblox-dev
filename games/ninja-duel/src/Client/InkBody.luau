-- (DESIGN 26/12, François: « contours maîtrisés, ombres stylisées, éclairage spécifique ») The body of a page
-- (Client/FightBody) as if it had been inked: his own hair, clothes and headband, with a line round him and a light made
-- for a picture. A ViewportFrame draws no Highlight, so the line is made by hand:
--   the outside: the same body, black, a few pixels off on every side, behind him;
--   the inside:  a black copy, a little larger and pushed away from the lens, of what stands out in front of him: his
--                head, his hair, his hands, his forearms, the headband. Never of a part that is under a cloth.
-- He then moves like a drawing, by twelve images a second (IB.STEP): less to draw, and the line never lags behind him.
--   IB.new(f,{px,z,around})   f: MovePreview.shot's; px: the line's width in points; z: his layer; `around`: how many copies make the
--                             line (a small picture that stands still asks for few: Client/MarketPoster)
--   ink:follow()       after each pose; ink:fade(faint); ink:gone()
-- Presentation only.
local IB={}
IB.__index=IB
IB.STEP=1/12
IB.INK=Color3.fromRGB(13,14,18)
-- how many copies make the line round him (a phone's is thinner: fewer do)
IB.AROUND=8
IB.AROUND_SMALL=6
IB.SMALL=420
-- the line inside: how much larger, how far behind (studs). Behind by more than it is larger: it never comes in front.
IB.OVER=.04
IB.BACK=.16
-- the light: from the front, high on his left; a violet shade, a warm light that never burns the skin white
IB.AMBIENT=Color3.fromRGB(160,148,172)
IB.LIGHT=Color3.fromRGB(212,202,180)
IB.FROM=Vector3.new(.62,-.58,-.72)
-- (pure) Where each copy goes, in points.
function IB.ring(n:number,px:number):{Vector2}
	local out={}
	for i=1,n do local a=(i-.5)/n*math.pi*2;out[i]=Vector2.new(math.cos(a)*px,math.sin(a)*px) end
	return out
end
-- (pure) The line's width for a picture that high: about a two hundredth of it, never a hair nor a rope.
function IB.width(high:number):number return math.clamp(high/210,1.5,4) end
-- (pure) Does that part get a line inside? `worn`: it is an accessory's.
function IB.inner(name:string,worn:boolean,skinned:boolean):boolean
	if skinned and name~="Head" then return false end
	return worn or name=="Head" or name:sub(1,5)=="Head_" or name:find("Hand",1,true)~=nil or name:find("LowerArm",1,true)~=nil
end
-- (pure) Is it time for another image?
function IB.due(last:number,now:number):boolean return now-last>=IB.STEP or now<last end
-- (pure) An arm lifted over the head takes its shoulder with it: without this its top comes down through the chest and out
-- of the cloth. `T`: the pose, a joint's name -> its turn. Nothing under a horizontal arm.
IB.SHRUG=Vector3.new(.24,.26,.12)
function IB.shrug(T)
	for name,side in {RightShoulder=1,LeftShoulder=-1} do
		local cf=T[name]
		if cf then
			-- (how high the arm goes: its own way down, once turned)
			local up=math.clamp(-cf.UpVector.Y,0,1)
			if up>0 then T[name]=cf.Rotation+Vector3.new(IB.SHRUG.X*side,IB.SHRUG.Y,IB.SHRUG.Z)*up end
		end
	end
end
local function parts(model)
	local out={}
	for _,p in model:GetDescendants() do if p:IsA("BasePart") then table.insert(out,p) end end
	return out
end
local function skinned(p) return p:IsA("MeshPart") and p.HasSkinnedMesh end
function IB.new(f,o)
	local vp=f.vp
	local high=vp.AbsoluteSize.Y
	local self=setmetatable({f=f,vp=vp,px=o.px,lines={},inside={},parts=parts(f.model)},IB)
	local look=f.cam.CFrame
	vp.Ambient=IB.AMBIENT;vp.LightColor=IB.LIGHT;vp.LightDirection=look:VectorToWorldSpace(IB.FROM)
	-- the outside
	for i=1,o.around or (if high<IB.SMALL then IB.AROUND_SMALL else IB.AROUND) do
		local line=Instance.new("ViewportFrame")
		line.Name="Line";line.BackgroundTransparency=1;line.Size=vp.Size;line.AnchorPoint=vp.AnchorPoint;line.ZIndex=(o.z or vp.ZIndex)-1
		line.ImageColor3=Color3.new();line.ImageTransparency=1;line.CurrentCamera=f.cam
		local twin=f.model:Clone()
		twin.Parent=line
		line.Parent=vp.Parent
		self.lines[i]={vp=line,parts=parts(twin)}
	end
	-- the inside
	for _,p in self.parts do
		if p.Transparency<1 and IB.inner(p.Name,p.Parent:IsA("Accessory"),skinned(p)) then
			local c=p:Clone()
			for _,d in c:GetChildren() do d:Destroy() end
			if c:IsA("MeshPart") then c.TextureID="" end
			c.Name="Ink";c.Color=IB.INK;c.Material=Enum.Material.SmoothPlastic;c.Reflectance=0;c.Anchored=true
			c.Size=p.Size+Vector3.one*IB.OVER*2
			c.Parent=f.model
			table.insert(self.inside,{of=p,ink=c})
		end
	end
	self:follow()
	return self
end
-- (the page can be laid again, on a turned phone: the line keeps its width for the picture's own height)
function IB:place()
	local high=self.vp.AbsoluteSize.Y
	if self.high==high then return end
	self.high=high
	for i,at in IB.ring(#self.lines,self.px or IB.width(high)) do self.lines[i].vp.Position=self.vp.Position+UDim2.fromOffset(at.X,at.Y) end
end
function IB:follow()
	self:place()
	local back=self.f.cam.CFrame.LookVector*IB.BACK
	for _,l in self.inside do l.ink.CFrame=l.of.CFrame+back end
	for _,line in self.lines do
		for i,p in line.parts do local mine=self.parts[i];if mine then p.CFrame=mine.CFrame end end
	end
end
function IB:fade(faint:number)
	for _,line in self.lines do line.vp.ImageTransparency=faint end
end
function IB:gone()
	for _,line in self.lines do line.vp:Destroy() end
	for _,l in self.inside do l.ink:Destroy() end
	table.clear(self.lines);table.clear(self.inside)
end
return IB
