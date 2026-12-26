-- (DESIGN 25/12, audit UI, screen 28) The jutsu's cards in a duel, behind the switch (Client/PageKit).
-- Client/UI draws them as before; this goes over them, last:
--   the price stays where it is, always the price; why it is not ready says so by the symbol
--   used: the symbol fades, then fills again from the foot; full, a notch shows on the card's edge
--   the seconds left are written over the symbol, large, nowhere else
--   not enough chakra: the price itself turns red
-- and the exercise: a tick for each contact the engine has counted (Server/Tutorial's
-- snapshot, `got` of `of`), nothing of it in a free duel. Presentation only.
local TweenService=game:GetService("TweenService")
local K=require(script.Parent.PageKit)
local C=K.C
local H={}
local UIchakra=Color3.fromRGB(16,70,160)
H.EMPTY=.72 -- the symbol's transparency when used
-- (pure) How full a jutsu's symbol is: 1 ready; `whole` is the longest wait seen for it.
function H.full(remaining:number,whole:number?):number
	if remaining<=0 then return 1 end
	return 1-math.clamp(remaining/math.max(whole or remaining,remaining,.1),0,1)
end
-- (pure) The seconds: tenths under one, whole above.
function H.seconds(t:number):string
	return if t<=0 then "" elseif t<1 then string.format("%.1f",t) else tostring(math.ceil(t))
end
local function dress(ui)
	if ui.four then return ui.four end
	local four={}
	local z=(ui.icon.ZIndex or 1)
	-- the same symbol twice: faded under, whole over, cut from the foot
	local clip=K.make("Frame",ui.box,{Name="Refill",BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,AnchorPoint=Vector2.new(0,1),ZIndex=z+1})
	four.clip=clip
	four.over=K.make("ImageLabel",clip,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),ZIndex=z+1})
	four.left=K.make("TextLabel",ui.box,{Name="Seconds",BackgroundTransparency=1,Text="",TextColor3=C.ink,FontFace=K.FONT.title,TextSize=32,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,76),Size=UDim2.fromOffset(64,40),ZIndex=z+3})
	K.make("UIStroke",four.left,{Color=C.rice,Thickness=3})
	-- the notch: a cut of jade on the card's left edge, there when it is ready
	four.notch=K.make("Frame",ui.box,{Name="Ready",BackgroundColor3=C.jade,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(0,2,0,76),Size=UDim2.fromOffset(13,13),Rotation=45,ZIndex=z+2})
	ui.four=four
	return four
end
function H.cards(self,h,otherPage)
	for i,ui in self.techniqueButtons do
		local tech=not otherPage and h.techniques and h.techniques[i]
		local four=dress(ui)
		if not tech then
			four.clip.Visible=false;four.left.Text="";four.notch.Visible=false
			continue
		end
		local shut=tech.locked==true
		local sealed=(h.sealed or 0)>0
		local wait=if sealed then math.max(h.sealed,tech.remaining) else tech.remaining
		if wait<=0 then ui.whole=nil else ui.whole=math.max(ui.whole or 0,wait) end
		local full=H.full(wait,ui.whole)
		local ready=wait<=0 and tech.condition and h.chakra>=tech.cost and not shut
		-- no char, no ember: the symbol tells it
		ui.cool.Size=UDim2.fromScale(1,0);ui.ember.Visible=false
		local at,size=ui.icon.Position,ui.icon.Size
		ui.icon.ImageTransparency=if shut then .78 elseif wait>0 then H.EMPTY elseif ready then 0 else .45
		four.clip.Visible=wait>0 and ui.icon.Visible and not shut
		if four.clip.Visible then
			four.clip.Position=UDim2.new(at.X.Scale,at.X.Offset,0,at.Y.Offset+size.Y.Offset)
			four.clip.Size=UDim2.fromOffset(size.X.Offset,math.floor(size.Y.Offset*full+.5))
			four.over.Size=UDim2.fromOffset(size.X.Offset,size.Y.Offset)
			four.over.Image=ui.icon.Image;four.over.ImageColor3=ui.icon.ImageColor3
		end
		four.left.Text=if shut then "" else H.seconds(wait)
		if ready and four.was==false then
			four.notch.Size=UDim2.fromOffset(4,4)
			pcall(function() TweenService:Create(four.notch,TweenInfo.new(K.T.select,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(13,13)}):Play() end)
		end
		four.was=ready
		four.notch.Visible=ready==true
		if ui.flash then ui.flash.BackgroundTransparency=1 end
		if not shut then
			ui.status.Text=tech.cost.." CHAKRA"
			ui.status.TextColor3=if h.chakra<tech.cost then C.belt else UIchakra
		end
	end
end
-- (26/12, Client/DevPages) What it laid over the cards goes: Client/UI's own are under it.
function H.clear(self)
	for _,ui in self.techniqueButtons or {} do
		local four=ui.four
		if four then four.clip.Visible=false;four.left.Text="";four.notch.Visible=false end
	end
	if self.tickRow4 then self.tickRow4.Visible=false end
end
-- The exercise's ticks, on the coach's own caption.
function H.ticks(self,tut)
	local coach=self.coach
	if not coach then return end
	local n=if tut and coach.Visible then math.min(tonumber(tut.of) or 0,8) else 0
	self.ticks4=self.ticks4 or {}
	if n>0 and not self.tickRow4 then
		self.tickRow4=K.make("Frame",coach,{Name="Ticks",BackgroundTransparency=1,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-14,0,-8),Size=UDim2.fromOffset(10,30),AutomaticSize=Enum.AutomaticSize.X,ZIndex=43})
		K.make("UIListLayout",self.tickRow4,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
	end
	if self.tickRow4 then self.tickRow4.Visible=n>0 end
	for i=1,n do
		local t=self.ticks4[i]
		if not t then
			t={box=K.make("Frame",self.tickRow4,{BackgroundColor3=C.rice,BorderSizePixel=0,Size=UDim2.fromOffset(30,30),LayoutOrder=i,ZIndex=43})}
			K.corner(t.box,3);t.box.Rotation=({-4,3,-2,5})[(i-1)%4+1];K.make("UIStroke",t.box,{Color=C.ink3,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			t.a=K.make("Frame",t.box,{BackgroundColor3=C.rice,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(10,18),Size=UDim2.fromOffset(11,4),Rotation=45,ZIndex=44})
			t.b=K.make("Frame",t.box,{BackgroundColor3=C.rice,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(18,14),Size=UDim2.fromOffset(18,4),Rotation=-50,ZIndex=44})
			self.ticks4[i]=t
		end
		local done=i<=(tonumber(tut.got) or 0)
		t.box.Visible=true;t.a.Visible=done;t.b.Visible=done
		t.box.BackgroundColor3=if done then C.jade else C.rice
		t.box.BackgroundTransparency=if done then 0 else .35
	end
	for i=n+1,#self.ticks4 do self.ticks4[i].box.Visible=false end
end
return H
