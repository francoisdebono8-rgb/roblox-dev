-- (DEV 27/12, the DESIGN's run: « bulles des rivaux », a leftover of before) What someone says over his head, in the small of
-- the DESIGN's own dialogue (Client/TalkInk): a piece of torn linen, his name on a stroke of night ink at its corner, the
-- line in ink, one corner of the linen down to him. It takes the place of the comic's paper bubble while his pages are on:
-- before a duel (Client/UI.dare, on the screen) and in the street (Client/SayBubble, in the world).
--   local s=S.new(holder,z)          `holder`: a frame whose own size is S.say's answer
--   w,h=s:say(who,line,scale)        px at scale 1 (`who`: nil or "": no name); `scale`: what the holder is drawn at
--   s:point(x)                       where its corner goes down to him, px from the middle; s:point(nil,side) -1: he is on its
--                                    right, 1: on its left
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local C=I.C
local S={}
S.__index=S
S.LINEN,S.SHADE=Color3.fromHex("#EEE4CE"),Color3.fromHex("#0B0F1E")
S.TEXT,S.WHO=27,18          -- the line, the name (the mock-up's letters)
S.ROOM=460                  -- the longest row
S.SIDE,S.HEAD,S.FOOT=36,20,26
S.LEAST=190
S.TAIL=34
S.LEAN=-1
function S.new(holder,z:number)
	local F=require(script.Parent.FightHud)
	local Pan=require(script.Parent.InkPan)
	local self=setmetatable({F=F},S)
	local page=K.make("Frame",holder,{Name="Spoken",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Rotation=S.LEAN,ZIndex=z})
	self.page=page
	-- (the corner goes down to him from under the linen)
	self.tailShade=K.make("Frame",page,{Name="TailShade",BackgroundColor3=S.SHADE,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(S.TAIL,S.TAIL),Rotation=45,ZIndex=1})
	self.shade=Pan.new(page,S.SHADE,1)
	self.tail=K.make("Frame",page,{Name="Tail",BackgroundColor3=S.LINEN,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(S.TAIL,S.TAIL),Rotation=45,ZIndex=2})
	self.linen=Pan.new(page,S.LINEN,2)
	for _,g in {self.tail,self.tailShade} do g:SetAttribute("OwnColors",true) end
	self.line=F.words(page,S.TEXT*F.EM,"strong",C.ink,{Name="Line",AutomaticSize=Enum.AutomaticSize.None,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,ZIndex=3})
	self.band=K.make("Frame",page,{Name="Who",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Rotation=-2,ZIndex=4})
	self.stroke=I.draw(self.band,"stroke",C.night,{Name="Stroke",ZIndex=1})
	self.who=F.words(self.band,S.WHO*F.EM,"strong",C.ivory,{Name="Name",ZIndex=2})
	return self
end
-- (pure) Its size for a line `wide` px long on one row, rows of `tall` px, and a name `name` px long (0: none).
function S.size(wide:number,tall:number,name:number):(number,number,number)
	local rows=math.max(1,math.ceil(wide/S.ROOM-.02))
	-- (two rows are cut even: neither ends on one word)
	local row=if rows==1 then wide else math.min(S.ROOM,wide/rows*1.14+tall)
	local w=math.max(S.LEAST,row+2*S.SIDE,if name>0 then name+90 else 0)
	return math.ceil(w),math.ceil(S.HEAD+(if name>0 then 8 else 0)+rows*tall+S.FOOT),rows
end
function S:say(who:string?,line:string,scale:number?):(number,number)
	local F=self.F
	self.line.Text=line
	local z=S.TEXT*F.EM
	self.line.TextSize=z
	-- (its length on one row)
	self.line.TextWrapped=false;self.line.Size=UDim2.fromOffset(4000,z)
	local wide=self.line.TextBounds.X
	self.line.TextWrapped=true
	self.who.Text=who or ""
	-- (nothing read is under 13 px on the glass: Client/PageKit.LEAST)
	local n=math.max(S.WHO*F.EM,K.LEAST.read/math.max(scale or 1,.3))
	self.who.TextSize=n
	local name=if (who or "")~="" then self.who.TextBounds.X else 0
	local w,h=S.size(wide,z*1.16,name)
	self.w,self.h=w,h
	self.shade:lay(4,6,w,h);self.linen:lay(0,0,w,h)
	local top=S.HEAD+(if name>0 then 8 else 0)
	self.line.Position=UDim2.fromOffset(S.SIDE-6,top-6);self.line.Size=UDim2.fromOffset(w-2*S.SIDE+12,h-top-S.FOOT+12)
	self.band.Visible=name>0
	if name>0 then
		self.band.Position=UDim2.fromOffset(18,-n*.62)
		self.who.Size=UDim2.fromOffset(0,n);self.who.Position=UDim2.fromOffset(12,n*.10)
		self.stroke.Position=UDim2.fromOffset(-14,-n*.42);self.stroke.Size=UDim2.fromOffset((name+38)/.72,n*2.05)
	end
	self:point(0)
	return w,h
end
function S:point(x:number?,side:number?)
	local w,h=self.w or S.LEAST,self.h or 80
	local at=if side then Vector2.new(if side<0 then w-2 else 2,h*.5) else Vector2.new(math.clamp(w/2+(x or 0),44,w-44),h-9)
	self.tail.Position=UDim2.fromOffset(at.X,at.Y);self.tailShade.Position=UDim2.fromOffset(at.X+4,at.Y+6)
end
return S
