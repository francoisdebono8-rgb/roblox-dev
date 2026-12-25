-- (DESIGN 25/12, François: « on a encore les cadres ia ») The panels of the pages with a set are
-- things of the place, never a frame laid over it: an ema board on a red rope, a hanging scroll,
-- a lacquered sign, a wooden shelf, the belt's knot (Client/UiSets, modelled in Blender,
-- tools/design/ui_sets/props.py). One of them:
--   Things.new(set,parent)         its pieces, from where it hangs or stands; nil if not built
--                                  (no set: words alone, on the wood of the place)
--   thing:at(cf,scale)             there, that big
--   thing:face(name,w,h,at)        words written on it: a root of 100 to the stud (its own units),
--                                  `at` from the thing's origin (studs), turned to the reader (-z)
--   thing:swing(deg)               it sways from where it hangs, and comes to rest (discreet)
--   thing:lean(on)                 it comes a hand nearer (and `rise` studs up): looked at
--   thing:step(now)                every frame while the page is open
--   thing:rect(camera)             where it is on the screen (min, max), for the finger
--   thing:gone()
-- Things.put(camera,fx,fy,depth)   the point of the picture at (0..1,0..1), `depth` studs ahead
-- Things.stud(camera,depth)        how many pixels a stud is there
-- Presentation only.
local Players=game:GetService("Players")
local K=require(script.Parent.PageKit)
local Sets=require(script.Parent.UiSets)
local T={}
T.__index=T
T.PX=100
T.NEAR=.55
-- (pure) How far a thing sways `t` seconds after a touch: one swing and a half, dying.
function T.sway(t:number,amount:number):number
	if t<0 or t>.9 then return 0 end
	return amount*math.exp(-t*5)*math.sin(t*13)
end
function T.stud(cam,depth:number):number
	return cam.ViewportSize.Y/(2*depth*math.tan(math.rad(cam.FieldOfView)/2))
end
function T.put(cam,fx:number,fy:number,depth:number):Vector3
	local v=cam.ViewportSize
	local hh=depth*math.tan(math.rad(cam.FieldOfView)/2)
	local hw=hh*v.X/math.max(v.Y,1)
	return (cam.CFrame*CFrame.new((fx*2-1)*hw,(1-fy*2)*hh,-depth)).Position
end
function T.new(set,parent)
	if set and not Sets.built[set] then return nil end
	local self=setmetatable({set=set,pieces={},faces={},home=CFrame.new(),scale=1,near=0,goal=0,touched=-9,amount=0,dead=true},T)
	self.folder=Instance.new("Folder");self.folder.Name=set or "Words"
	if set then self:add(set) end
	self.folder.Parent=parent
	return self
end
-- The pieces of another thing on it, that move with it (a cord round a roll).
function T:add(set)
	for _,e in Sets.built[set] or {} do
		local p=e.part:Clone()
		p.CanQuery=false;p.CanCollide=false;p.CanTouch=false
		p.Size*=self.scale
		p.Parent=self.folder
		table.insert(self.pieces,{part=p,o=e.o,size=e.part.Size})
	end
	self.dirty=true
	return self
end
function T:at(cf,scale)
	self.home=cf;self.scale=scale or self.scale
	for _,p in self.pieces do p.part.Size=p.size*self.scale end
	for _,f in self.faces do f.part.Size=Vector3.new(f.w,f.h,.02)*self.scale end
	self.dirty=true
	return self
end
function T:face(name,w,h,at)
	local part=Instance.new("Part")
	part.Name="Words";part.Transparency=1;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
	part.Size=Vector3.new(w,h,.02)*self.scale;part.Parent=self.folder
	local gui=Instance.new("SurfaceGui")
	gui.Name="NinjaThing_"..name;gui.Face=Enum.NormalId.Front;gui.ResetOnSpawn=false;gui.LightInfluence=0;gui.Adornee=part
	-- drawn at twice its units: sharp on a fine screen
	gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.CanvasSize=Vector2.new(w,h)*T.PX*2
	gui.Parent=Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local root=K.make("Frame",gui,{Name="Root",BackgroundTransparency=1,Size=UDim2.fromOffset(w*T.PX,h*T.PX)})
	K.make("UIScale",root,{Scale=2})
	table.insert(self.faces,{part=part,gui=gui,w=w,h=h,o=at})
	self.dirty=true
	return root
end
function T:swing(deg) if not K.reduced() then self.touched=os.clock();self.amount=deg or 4 end end
function T:lean(on) self.goal=if on then 1 else 0 end
function T:step(now)
	local sway=T.sway(now-self.touched,self.amount)
	if self.near~=self.goal then
		self.near+=(self.goal-self.near)*.28
		if math.abs(self.goal-self.near)<.01 then self.near=self.goal end
		self.dirty=true
	end
	if sway~=self.swayed then self.swayed=sway;self.dirty=true end
	if not self.dirty then return end
	self.dirty=false
	-- the reader's side is the thing's own -z, its back to the wall
	local base=self.home*CFrame.new(0,(self.rise or 0)*self.near,-T.NEAR*self.near)*CFrame.Angles(math.rad(sway),0,math.rad(sway*.35))
	for _,p in self.pieces do p.part.CFrame=base*CFrame.new(p.o*self.scale) end
	for _,f in self.faces do f.part.CFrame=base*CFrame.new(f.o*self.scale) end
end
function T:rect(cam)
	local a,b=Vector2.new(1e6,1e6),Vector2.new(-1e6,-1e6)
	for _,p in self.pieces do
		local s=p.part.Size/2
		for _,c in {Vector3.new(-s.X,-s.Y,0),Vector3.new(s.X,-s.Y,0),Vector3.new(-s.X,s.Y,0),Vector3.new(s.X,s.Y,0)} do
			local v=cam:WorldToViewportPoint(p.part.CFrame*c)
			a=Vector2.new(math.min(a.X,v.X),math.min(a.Y,v.Y));b=Vector2.new(math.max(b.X,v.X),math.max(b.Y,v.Y))
		end
	end
	return a,b
end
function T:gone()
	for _,f in self.faces do f.gui:Destroy() end
	self.folder:Destroy();self.pieces={};self.faces={}
end
return T
