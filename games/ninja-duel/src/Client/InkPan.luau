-- (DEV 26/12, the DESIGN's own piece of linen: tools/design/atelier_v6/svg6.py, `pan`) A torn piece of linen of any size, from
-- one picture (Client/InkArt, « linen »): its torn foot keeps its own proportions, only what is plain above it is stretched.
--   P.new(parent,color,z)   not placed yet
--   pan:lay(x,y,w,h)        its edges (px), as the mock-up gives them
--   pan:see(v)              0..1
local I=require(script.Parent.Ink)
local P={}
P.__index=P
-- the picture, and where the linen is in it: its sides, its head, the middle of its torn foot, where that foot begins
P.W,P.H=640,132
P.LEFT,P.RIGHT,P.TOP,P.FOOT,P.CUT=5,634.5,3.7,124.6,104
function P.new(parent,color:Color3,z:number?)
	local self=setmetatable({},P)
	self.body=I.draw(parent,"linen",color,{Name="LinenBody",ZIndex=z or 1})
	self.torn=I.draw(parent,"linen",color,{Name="LinenFoot",ZIndex=z or 1})
	self.body.ImageRectOffset=Vector2.zero;self.body.ImageRectSize=Vector2.new(P.W,P.CUT)
	self.torn.ImageRectOffset=Vector2.new(0,P.CUT);self.torn.ImageRectSize=Vector2.new(P.W,P.H-P.CUT)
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
function P:lay(x:number,y:number,w:number,h:number)
	local a,b=P.parts(x,y,w,h)
	self.body.Position=UDim2.fromOffset(a[1],a[2]);self.body.Size=UDim2.fromOffset(a[3],a[4])
	self.torn.Position=UDim2.fromOffset(b[1],b[2]);self.torn.Size=UDim2.fromOffset(b[3],b[4])
end
function P:see(v:number) self.body.ImageTransparency=1-v;self.torn.ImageTransparency=1-v end
return P
