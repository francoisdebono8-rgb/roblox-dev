-- (DEV 26/12, the DESIGN's own bar: tools/design/atelier_v6/svg6.py, `bar`) A thin bar in two strokes of one brush: what is
-- full, cut square, over what is left. The purse, the time an announcement has, the level a technique waits for.
--   B.new(parent,color,back,z)   both strokes, not placed yet
--   bar:lay(x,y,w,h)             where (px)
--   bar:set(part)                0..1, how much is full
--   bar:see(v)                   0..1, how much of it is seen
local I=require(script.Parent.Ink)
local B={}
B.__index=B
B.W,B.H=720,60 -- the stroke's picture (Client/InkDuel)
B.BACK=Color3.fromHex("#0B0F1E")
function B.new(parent,color:Color3,back:Color3?,z:number?)
	local self=setmetatable({part=0,seen=1,x=0,y=0,w=10,h=2},B)
	self.back=I.draw(parent,"duel_life",back or B.BACK,{Name="BarBack",ZIndex=z or 1})
	self.fill=I.draw(parent,"duel_life",color,{Name="BarFill",ZIndex=(z or 1)+1})
	self:see(1)
	return self
end
function B:lay(x:number,y:number,w:number,h:number)
	self.x,self.y,self.w,self.h=x,y,w,h
	self.back.Position=UDim2.fromOffset(x,y);self.back.Size=UDim2.fromOffset(w,h)
	self:set(self.part)
end
function B:set(part:number)
	part=math.clamp(part,0,1);self.part=part
	self.fill.Visible=part>.002
	self.fill.Position=UDim2.fromOffset(self.x,self.y);self.fill.Size=UDim2.fromOffset(self.w*part,self.h)
	-- (the stroke is cut, not squeezed)
	self.fill.ImageRectOffset=Vector2.zero;self.fill.ImageRectSize=Vector2.new(B.W*math.max(part,.002),B.H)
end
function B:see(v:number) self.seen=v;self.back.ImageTransparency=1-.82*v;self.fill.ImageTransparency=1-v end
function B:show(on:boolean) self.back.Visible=on;self.fill.Visible=on and self.part>.002 end
return B
