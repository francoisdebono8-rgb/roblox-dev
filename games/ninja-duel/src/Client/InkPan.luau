-- (DEV 26/12, the DESIGN's own piece of linen: tools/design/atelier_v6/svg6.py, `pan`) A torn piece of linen of any size, from
-- one picture (Client/InkArt, « linen »): its torn foot keeps its own proportions, only what is plain above it is stretched.
--   P.new(parent,color,z,long)   not placed yet; `long`: a strip across the screen (P.unrolled); "tall": a scroll, a leaf, much
--                                taller than the picture: its head keeps its own thickness too
--   pan:lay(x,y,w,h,scale)  its edges (px), as the mock-up gives them; `scale`: a long one's own, of its picture
--   pan:see(v)              0..1
--   pan:tint(color)
local I=require(script.Parent.Ink)
local P={}
P.__index=P
-- the picture, and where the linen is in it: its sides, its head, the middle of its torn foot, where that foot begins
P.W,P.H=640,132
P.LEFT,P.RIGHT,P.TOP,P.FOOT,P.CUT=5,634.5,3.7,124.6,104
P.HEAD=8 -- (under this row of the picture, the whole width is linen)
function P.new(parent,color:Color3,z:number?,long:(boolean|string)?)
	local self=setmetatable({},P)
	if long==true then
		self.pieces={}
		for i=1,6 do self.pieces[i]=I.draw(parent,"linen",color,{Name=if i>3 then "LinenFoot" else "LinenBody",ZIndex=z or 1}) end
		return self
	end
	self.body=I.draw(parent,"linen",color,{Name="LinenBody",ZIndex=z or 1})
	self.torn=I.draw(parent,"linen",color,{Name="LinenFoot",ZIndex=z or 1})
	self.body.ImageRectOffset=Vector2.zero;self.body.ImageRectSize=Vector2.new(P.W,P.CUT)
	self.torn.ImageRectOffset=Vector2.new(0,P.CUT);self.torn.ImageRectSize=Vector2.new(P.W,P.H-P.CUT)
	if long=="tall" then
		self.head=I.draw(parent,"linen",color,{Name="LinenHead",ZIndex=z or 1});self.head.ImageRectOffset=Vector2.zero;self.head.ImageRectSize=Vector2.new(P.W,P.HEAD)
		self.body.ImageRectOffset=Vector2.new(0,P.HEAD);self.body.ImageRectSize=Vector2.new(P.W,P.CUT-P.HEAD)
	end
	return self
end
-- (pure) {x, y, w, h} of its two parts.
function P.parts(x:number,y:number,w:number,h:number):({number},{number})
	local k=w/(P.RIGHT-P.LEFT)
	local split=y+h-(P.FOOT-P.CUT)*k
	local up=(split-y)/(P.CUT-P.TOP)
	-- (the foot goes a little under what is above: no thread of light between them)
	return {x-P.LEFT*k,y-P.TOP*up,P.W*k,P.CUT*up+1},{x-P.LEFT*k,split,P.W*k,(P.H-P.CUT)*k}
end
-- (pure) A long strip: its picture is not stretched, its plain middle is unrolled three times, once read backwards, so that
-- its foot stays as finely torn. {scale, {from, to} in the picture for each of the three}.
P.OUT=600
function P.unrolled(w:number,scale:number):(number,{{number}})
	local long=math.clamp(w/scale,700,1740)
	local m=(2*P.OUT-P.LEFT+P.RIGHT-long)/2
	return w/long,{{0,P.OUT},{P.OUT,m},{m,P.W}}
end
function P:unroll(x:number,y:number,w:number,h:number,scale:number)
	local k,three=P.unrolled(w,scale)
	local split=y+h-(P.FOOT-P.CUT)*k
	local up=(split-y)/(P.CUT-P.TOP)
	local at=x-P.LEFT*k
	for i,s in three do
		local wide=math.abs(s[2]-s[1])*k
		-- (whole pixels, each a pixel over the next: no thread of light between them)
		local from,to=math.floor(at+.5),math.floor(at+wide+.5)+(if i<3 then 1 else 0)
		local a,b=self.pieces[i],self.pieces[i+3]
		a.Position=UDim2.fromOffset(from,y-P.TOP*up);a.Size=UDim2.fromOffset(to-from,P.CUT*up+1);a.ImageRectOffset=Vector2.new(s[1],0);a.ImageRectSize=Vector2.new(s[2]-s[1],P.CUT)
		b.Position=UDim2.fromOffset(from,split);b.Size=UDim2.fromOffset(to-from,(P.H-P.CUT)*k);b.ImageRectOffset=Vector2.new(s[1],P.CUT);b.ImageRectSize=Vector2.new(s[2]-s[1],P.H-P.CUT)
		at+=wide
	end
end
function P:lay(x:number,y:number,w:number,h:number,scale:number?)
	if self.pieces then self:unroll(x,y,w,h,scale or 1);return end
	local a,b=P.parts(x,y,w,h)
	if self.head then
		-- (its head and its foot at their own thickness, what is between them stretched)
		local k=w/(P.RIGHT-P.LEFT)
		local top,neck=y-P.TOP*k,y+(P.HEAD-P.TOP)*k
		self.head.Position=UDim2.fromOffset(a[1],top);self.head.Size=UDim2.fromOffset(a[3],P.HEAD*k+1)
		-- (three pixels under the foot: it leans, and the edge of a picture that leans is half seen)
		a={a[1],neck,a[3],math.max(0,b[2]-neck)+3}
	end
	self.body.Position=UDim2.fromOffset(a[1],a[2]);self.body.Size=UDim2.fromOffset(a[3],a[4])
	self.torn.Position=UDim2.fromOffset(b[1],b[2]);self.torn.Size=UDim2.fromOffset(b[3],b[4])
end
function P:see(v:number) for _,g in self.pieces or {self.body,self.torn,self.head} do g.ImageTransparency=1-v end end
function P:tint(color:Color3) for _,g in self.pieces or {self.body,self.torn,self.head} do g.ImageColor3=color end end
return P
