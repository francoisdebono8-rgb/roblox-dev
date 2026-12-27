-- (DEV 27/12) THE BLADE of the DESIGN's pages: him and the street on one side of it, the night on the other, with its ridges, which
-- stop at the blade, and a brush. Client/CreatorInk (the great gate), Client/SettingsInk.
--   local b=Blade.new(ground,{brush="sp_dressing",ink=.45,dots=true})   nothing is placed yet
--   b:lay(M,view,u,off,glass)   `M`, in the mock-up's points: w, h, blade={where it is at the head and at the foot of the screen
--                               (parts of its width), its own width}, ridges={x, y, w, h (parts of it)}, brush={x from the right
--                               edge, y, side, low: held by the foot}; `off`: from the ground's corner to the page's
--   b.edge(y) -> x              where it is at that height of the page (px)
--   b.hold, b.away              what comes and goes, and how far it must go to have left (px)
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local C=I.C
local B={}
B.__index=B
B.SLICES=14 -- the ridges stop at the blade: cut in as many
B.RIDGES,B.BRUSH=Color3.fromHex("#5E79C4"),Color3.fromHex("#4A66B8")

-- ------------------------------------------------------------------ pure
-- The blade is held by the right edge with what is written there, and goes on at its own slant in a taller window: where it is
-- at a height of the screen (px), and its slant (radians).
function B.at(M,w:number,u:number,y:number):number return w-M.w*u*(1-M.blade[1])-M.w*(M.blade[1]-M.blade[2])*y/M.h end
function B.lean(M):number return math.atan(M.w*(M.blade[1]-M.blade[2])/M.h) end

-- ------------------------------------------------------------------ making
function B.new(ground,o)
	local hold=K.make("Frame",ground,{Name="Hold",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2})
	local self=setmetatable({hold=hold},B)
	self.night=K.make("Frame",hold,{Name="Night",BackgroundColor3=C.night,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=2})
	if o.dots then self.dots=I.draw(hold,"band",C.ivory,{Name="Dots",ImageTransparency=.92,ZIndex=3}) end
	self.ridges={};for i=1,B.SLICES do self.ridges[i]=I.draw(hold,"ridges",B.RIDGES,{ImageTransparency=.74,ZIndex=3}) end
	self.brush=I.draw(hold,o.brush,B.BRUSH,{ImageTransparency=o.ink or .1,ZIndex=4})
	self.blade=K.make("Frame",hold,{Name="Blade",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=5})
	return self
end

-- ------------------------------------------------------------------ places
function B:lay(M,view:Vector2,u:number,off:Vector2,glass:Vector2)
	local W,H=view.X,view.Y
	local function px(v) return v*u end
	local function low(y) return H-(M.h-y)*u end
	-- the blade, the night at its right
	local lean=B.lean(M)
	local nx,ny=math.cos(lean),math.sin(lean)
	local function edge(y) return B.at(M,W,u,y) end
	local thick=math.max(2,px(M.blade[3])*math.cos(lean))
	self.edge=edge
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3
	local at=Vector2.new(edge(H/2),H/2)+off
	local wide=glass.X*1.2
	self.night.Size=UDim2.fromOffset(wide,long);self.night.Rotation=math.deg(lean)
	local c=at+Vector2.new(nx,ny)*(wide/2);self.night.Position=UDim2.fromOffset(c.X,c.Y)
	self.blade.Size=UDim2.fromOffset(thick,long);self.blade.Rotation=math.deg(lean)
	c=at-Vector2.new(nx,ny)*(thick/2);self.blade.Position=UDim2.fromOffset(c.X,c.Y)
	self.away=glass.X-math.min(edge(0),edge(H))-off.X+px(40)
	-- the ridges stop at the blade, which hides their steps
	local g=M.ridges
	local x0,y0,w,h=glass.X-(1-g[1])*M.w*u,off.Y+low(g[2]*M.h),g[3]*M.w*u,g[4]*M.h*u
	-- (they go on as far as the blade's foot on a wide window)
	local reach=glass.X-(off.X+edge(H))
	if reach>(1-g[1])*M.w*u then local k=reach/((1-g[1])*M.w*u);x0=glass.X-reach;w*=k end
	for i,s in self.ridges do
		local a,b=math.floor(h*(i-1)/B.SLICES),math.floor(h*i/B.SLICES)
		local from=math.max(0,off.X+edge(y0-off.Y+(a+b)/2)-thick*.5-x0)
		s.Position=UDim2.fromOffset(x0+from,y0+a);s.Size=UDim2.fromOffset(math.max(0,w-from),b-a)
		s.ImageRectOffset=Vector2.new(800*from/w,320*a/h);s.ImageRectSize=Vector2.new(math.max(1,800*(1-from/w)),320*(b-a)/h)
	end
	if self.dots then I.band(self.dots,view.Y<560,u,glass.X) end
	local b=M.brush
	self.brush.Size=UDim2.fromOffset(px(b[3]),px(b[3]));self.brush.Position=UDim2.fromOffset(off.X+W-(M.w-b[1])*u,off.Y+(if b.low then low(b[2]) else px(b[2])))
end
-- 0..1: it comes from the right with its night.
function B:come(k:number) self.hold.Position=UDim2.fromOffset((1-k)*(self.away or 0),0) end
return B
