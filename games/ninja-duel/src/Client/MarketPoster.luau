-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/marche*.svg) One of the posters of the market's wall
-- (Client/MarketWall): a piece of linen on two nails, a breath of ink in the colour of what it sells, him with it on, its name,
-- its price. « Les petites affiches sont des images »: he does not move there; the only one who does is on the poster he looks at.
--   P.new(parent)            nothing on it
--   p:show(poster,at,i)      what it sells (Shared/Stall), in which of its colours; `i`: its place in the list (its brush, how
--                            he stands); nil: nothing
--   p:tell(words,coin)       its price, or « Yours »
--   p:fit(base)              what it measures on the wall (px): see P.measure
--   p:put(q)                 where it is: {x, y (its middle), turn, scale, h (its height before `scale`), far (0 on the wall,
--                            1 before him)}
--   p:see(v), p:step(now,closet), p:gone()
--   P.wearing(item)          a key, what he has on with that look, his hair's colour (Client/PageCast, Cast.look)
--   P.flame(item)            what rises behind him: its drawing, its colour, how many times a second it is turned over; and
--                            true when it is shown to him on the night
-- Presentation only.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Stall=require(Shared.Stall)
local UIAssets=require(Shared.UIAssets)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Pan=require(script.Parent.InkPan)
local Menu=require(script.Parent.PageMenu)
local Cast=require(script.Parent.PageCast)
local C=I.C
local P={}
P.__index=P
P.SHADE=Color3.fromHex("#0B0F1E")
P.NIGHT=Color3.fromRGB(34,43,84) -- (the tailor's night cloth, Client/Dressing: what shines is seen on it)
P.PLAIN=Color3.fromHex("#B9C6EC") -- the breath of ink behind what has no colour of its own
P.BRUSHES={"sp_duels","sp_shop","sp_map","sp_techniques","sp_dressing","sp_settings"}
P.WAYS={"CrossOn","Guard","PowerOn","Look","SideA","FistOn","PalmOn"}
P.TURNS={-18,22,-24,16,-14,20,-20}
P.MOODS={"smug","focus","calm","joy","wink","look","joy"}
-- what is looked at from near: {from, to (parts of his height, from his soles), how much of his side and from how high (degrees),
-- under which part of the picture he is whole, over which part}
P.NEAR={bottom={-.07,.66,-18,4,.2},feet={-.10,.36,-32,16,.24},arms={.28,.84,-14,2,.12,.86},headband={.55,1.21,-18,2,nil,.8},mask={.55,1.21,-22,0,nil,.8},hair={.55,1.27,-26,3,nil,.8},hairColor={.55,1.27,22,3,nil,.8},fighter={.40,1.27,-20,3,nil,.84}}
P.HANDS="FistOn"
P.BEHIND={cape=158,back=152} -- what is worn behind is seen from there
P.HEADLESS={bottom=true,feet=true,arms=true} -- his head is not in the picture
P.FLARE={.98,.893} -- a flame behind him: its height, of his picture's; where its own ground is
P.SIT=.2    -- his clothes sit on the copy before it is copied again (Client/CreatorInk)
P.AROUND=4  -- how many copies make his line there
P.WHOLE=.78 -- (Client/PageCast, Cast.whole: how much of its picture he fills, his hair with him)
P.COME=.14
P.ROOM=.7   -- how much of its picture's width he may take: the linen is that wide in it

-- ------------------------------------------------------------------ pure
-- What is shown of a slot: him in it (in its gesture, in its flame), the thing itself, or his face in its frame.
function P.kind(slot:string):string
	if Stall.KEPT[slot] then return "thing" end
	return if slot=="frame" then "face" else "him"
end
-- The breath of ink: the colour of what is sold, as the linen shows it.
function P.pale(c:{number}?):Color3
	if not c then return P.PLAIN end
	local own=Color3.fromRGB(c[1],c[2],c[3])
	local h,s,v=own:ToHSV()
	-- (a white or a grey thing has a breath of blue behind it: it would not be seen)
	if s<.14 or v<.16 then return P.PLAIN end
	return Color3.fromHSV(h,math.min(s,.75)*.42,.80+.12*v)
end
-- What rises behind him for an aura or a chakra: its drawing, its colour, how many times a second it is turned over (nil: nothing);
-- then: is it seen on the night? (what is dark has the plain linen behind it: Client/Dressing, D.behind)
function P.flame(item):(any?,boolean)
	local Dressing=require(script.Parent.Dressing)
	local c=item.colors and item.colors.Chakra
	local cloth,name,colour=Dressing.behind(item.slot,item,c and Color3.fromRGB(c[1],c[2],c[3]) or nil)
	return if name then {name=name,colour=colour or Color3.new(1,1,1),beat=if item.slot=="chakra" then Dressing.FLICKER.chakra else Dressing.FLICKER[item.id]} else nil,cloth=="night"
end
-- Its drawing on a square picture of him, behind him: the parts of that picture it takes.
function P.flare(parent,z:number)
	return K.make("ImageLabel",parent,{Name="Flare",BackgroundTransparency=1,ImageTransparency=1,AnchorPoint=Vector2.new(.5,P.FLARE[2]),Position=UDim2.fromScale(.5,Cast.SOLE),Size=UDim2.fromScale(P.FLARE[1]*288/432,P.FLARE[1]),ZIndex=z})
end
function P.light(g,f)
	g.ImageColor3=f.colour
	task.spawn(function() local p=I.picture(f.name);if p and g.Parent then pcall(function() (g::any).ImageContent=p end) end end)
end
-- Where everything is on a poster `w` by `h`, its words `fs` high (0: none are on it). {b: where the picture's part ends,
-- him: how tall he is, foot: where his soles are}.
function P.measure(w:number,h:number,fs:number):any
	local b=h-fs*3.6
	return {b=b,him=math.min(b*.93,w*1.1),foot=b*.97}
end
-- What he wears with that look on: a gesture, a flame, a frame change nothing of it (Client/StylePreview).
function P.wearing(item):(string,string,any)
	local Preview=require(script.Parent.StylePreview)
	local me=Players.LocalPlayer
	local worn,paint=Preview.worn(me and me.Character)
	local ids,own=Preview.ids(worn,item and item.id)
	if own then paint=own end
	local list=table.concat(ids,",")
	return "market|"..list.."|"..(if typeof(paint)=="Color3" then paint:ToHex() else ""),list,paint
end

-- ------------------------------------------------------------------ making
function P.new(parent,z:number)
	local box=K.make("Frame",parent,{Name="Poster",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(10,10),Visible=false,ZIndex=z})
	local self=setmetatable({box=box,z=z,seen=0},P)
	self.scale=K.make("UIScale",box,{Scale=1})
	self.shade=Pan.new(box,P.SHADE,1,"tall");self.linen=Pan.new(box,C.linen,2,"tall")
	self.wash=I.draw(box,"sp_duels",P.PLAIN,{Name="Wash",ZIndex=3})
	self.hold=K.make("Frame",box,{Name="Picture",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),ZIndex=4})
	self.nails={}
	for i=1,2 do
		self.nails[i]=K.make("Frame",box,{Name="Nail",BackgroundColor3=C.wood,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=5})
		K.corner(self.nails[i],99)
	end
	self.name=F.words(box,18,"strong",C.ink,{Name="Name",ZIndex=5});self.coin=I.sign(box,"shop",10,C.soft,{Name="Coin",Visible=false,ZIndex=5});self.price=F.words(box,17,"strong",C.soft,{Name="Price",ZIndex=5})
	return self
end
function P:show(poster,at:number?,i:number?)
	local item=poster and poster.items[at or 1]
	local other=self.poster~=poster
	self.poster,self.item,self.rank=poster,item,i or 1
	self.box.Visible=poster~=nil
	if not poster then self:clear() return end
	self.wash.ImageColor3=P.pale(Stall.tint(item))
	I.show(self.wash,P.BRUSHES[((i or 1)-1)%#P.BRUSHES+1])
	self.words=Menu.words(poster.name)
	-- (what shines is shown to him on the night)
	local _,night=P.flame(item);self.night=night
	-- (another colour of the same one: the picture on it stays until the other is there)
	if other then self:clear() end
	self.made=nil;self.askedAt=nil
end
function P:tell(words:string,coin:boolean)
	if self.price.Text==words then return end
	self.price.Text=words;self.coin.Visible=coin;self.laid=nil
end
local function drop(q) if q then if q.body then pcall(function() q.body:gone() end) end;if q.head then pcall(function() q.head:gone() end) end;q.gui:Destroy() end end
function P:clear() drop(self.pic);drop(self.next);self.pic,self.next=nil,nil end
function P:gone() self:clear();self.box:Destroy() end

-- ------------------------------------------------------------------ places
-- `base`: {w, h, fs, big={w,h}} on the wall, in px, and what it measures before him.
function P:fit(base) self.base=base;self.laid=nil end
function P:put(q)
	local b=self.base
	if not b then return end
	self.box.Position=UDim2.fromOffset(q.x,q.y);self.box.Rotation=q.turn;self.scale.Scale=q.scale
	local key=string.format("%.1f|%.3f|%.3f|%d",q.h,q.far,q.scale,b.w)
	if self.laid==key then return end
	self.laid=key
	local w,h,far=b.w,q.h,q.far
	self.box.Size=UDim2.fromOffset(w,h)
	-- (its shadow and its nails stay what they are, however large it comes)
	local down=(if b.fs<b.w*.08 then .7 else 1)*b.w/206/q.scale
	self.shade:lay(5*down,8*down,w,h);self.linen:lay(0,0,w,h)
	-- its picture: the wall's, then the one before him
	local near,big=P.measure(w,h,b.fs),P.measure(w,h,0)
	local function mix(k) return near[k]+(big[k]-near[k])*far end
	local deep,tall,foot=mix("b"),mix("him"),mix("foot")
	self.wash.Position=UDim2.fromOffset(w*.02,deep*.03);self.wash.Size=UDim2.fromOffset(w*.96,deep*.94)
	local kind=self.item and P.kind(self.item.slot)
	local side=if kind=="him" and not P.NEAR[self.item.slot] then tall/P.WHOLE else math.min(deep*.93,w*.96)
	-- (his soles near the foot of it; what is seen from near, a face, a thing: in its middle)
	local y=if kind=="him" and not P.NEAR[self.item.slot] then foot-(Cast.SOLE-.5)*side elseif kind=="him" and not P.NEAR[self.item.slot][6] then foot-side/2 else deep*.5
	self.hold.Size=UDim2.fromOffset(side,side);self.hold.Position=UDim2.fromOffset(w/2,y)
	for i,n in self.nails do local r=10*down;n.Size=UDim2.fromOffset(r,r);n.Position=UDim2.fromOffset(w*(if i==1 then .08 else .92),9*down) end
	-- its two lines, only while it is on the wall
	local z=math.max(b.fs*F.EM,K.LEAST.read)
	local room=w*.95
	-- (it comes larger than the wall's: what its words measure is larger with it)
	local k=q.scale
	self.k=k
	self.again=K.fit(self.name,self.words or "",z,room,k)
	local ns=self.name.TextSize
	self.name.Size=UDim2.fromOffset(0,ns);self.name.Position=UDim2.fromOffset(w/2-self.name.TextBounds.X/k/2,h-b.fs*2-ns*F.BASE/F.EM)
	local pz=math.max(b.fs*.96*F.EM,K.LEAST.read)
	self.price.TextSize=pz;self.price.Size=UDim2.fromOffset(0,pz)
	local coin=if self.coin.Visible then b.fs*.96*1.5 else 0
	local x=w/2-(self.price.TextBounds.X/k+coin)/2
	self.coin.Size=UDim2.fromOffset(b.fs*.96*1.22,b.fs*.96*1.22);self.coin.Position=UDim2.fromOffset(x,h-b.fs*.62-b.fs*.96*.98)
	self.price.Position=UDim2.fromOffset(x+coin,h-b.fs*.62-pz*F.BASE/F.EM)
	self.wide=(self.name.TextBounds.X+self.price.TextBounds.X)/k
	self:fade()
end
-- What a line measures is true a frame after it is written.
function P:late():boolean return self.again==true or (self.wide~=nil and math.abs(self.wide-(self.name.TextBounds.X+self.price.TextBounds.X)/self.k)>.5) end

-- ------------------------------------------------------------------ what is seen
-- 0..1; `him`: how much of its picture (the live one takes its place), `far`: its two lines go as it comes to him.
function P:see(v:number,far:number,him:number)
	if self.seen==v and self.far==far and self.him==him then return end
	self.seen,self.far,self.him=v,far,him
	self:fade()
end
function P:fade()
	local v=self.seen or 0
	local far=self.far or 0
	self.shade:see(v);self.linen:see(v)
	self.linen:tint(if self.night then C.linen:Lerp(P.NIGHT,far) else C.linen)
	self.wash.ImageTransparency=1-.75*v*(if self.night then 1-far*.6 else 1)
	for _,n in self.nails do n.BackgroundTransparency=1-v end
	local said=1-v*math.clamp(1-far*2,0,1)
	self.name.TextTransparency=said;self.price.TextTransparency=said;self.coin.ImageTransparency=said
	for _,q in {self.pic,self.next} do if q then q.see(v*(self.him or 1)*(q.come or 1)) end end
end

-- ------------------------------------------------------------------ its picture
function P:thing(now:number)
	local gui=K.make("ImageLabel",self.hold,{Name="Thing",BackgroundTransparency=1,ImageTransparency=1,Image=UIAssets.item(self.item.id) or "",ScaleType=Enum.ScaleType.Fit,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.9,.9),ZIndex=1})
	return {gui=gui,born=now,see=function(v) gui.ImageTransparency=1-v end}
end
-- His face as the duel frames it, in the frame it sells.
function P:framed(now:number)
	local gui=K.make("Frame",self.hold,{Name="Framed",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1})
	local head=Cast.head(gui,1)
	head:who({me=true})
	local c=self.item.colors.Frame
	head.disc.ImageColor3=C.indigo;head.ring.ImageColor3=Color3.fromRGB(c[1],c[2],c[3]);head.ring.Visible=true
	local side=self.hold.Size.X.Offset
	head:place(side*.5,side*.53,side*.72)
	return {gui=gui,head=head,born=now,see=function(v) head:see(v);head.ring.Visible=v>.02 end}
end
-- Where a gesture is, and from which side, when it says itself best (Client/Dressing, D.best): looked for once, on a copy of him.
P.shots={}
function P.shot(model,clip:string)
	local q=P.shots[clip]
	if not q then
		local copy=model:Clone()
		local ok,best=pcall(require(script.Parent.Dressing).best,copy,clip,true)
		copy:Destroy()
		if not ok then warn("[MarketPoster] "..tostring(best));return {} end
		-- (there he is turned; here the lens goes round him: the other way)
		q={at=best.at,turn=-best.turn};P.shots[clip]=q
	end
	return q
end
function P:worn(now:number,closet)
	local item=self.item
	local slot=item.slot
	local Dressing=require(script.Parent.Dressing)
	local flame=P.flame(item)
	local model
	if item.fighter then
		-- (one of the eight: as he stands in the village, his clothes already sit on him)
		model=Cast.master(item.fighter)
		if not model then return nil end
	else
		local key,ids,paint=P.wearing(item)
		model=Cast.look(key,ids,paint,closet)
		if not model then return nil end
		self.askedAt=self.askedAt or now
		if now-self.askedAt<P.SIT then return nil end
	end
	local gui=K.make("Frame",self.hold,{Name="Him",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1})
	local near,i=P.NEAR[slot],(self.rank-1)%#P.WAYS+1
	local flare=nil
	if flame then flare=P.flare(gui,1);P.light(flare,flame) end
	local shot=if item.clip then P.shot(model,item.clip) else {}
	local ok,body=pcall(function()
		return require(script.Parent.FightBody).new(gui,model,{clip=item.clip,at=shot.at,room=if near then nil else P.ROOM,moves={{if near then (if slot=="arms" then P.HANDS else Cast.pose("tilt")) elseif flame then "PowerOn" else P.WAYS[i],0}},
			face=if P.HEADLESS[slot] then false elseif item.fighter then nil else Dressing.mood(item,slot,i) or P.MOODS[i],z=3,around=P.AROUND,rise=near and near[5],foot=near and near[6],
			lens=function(m)
				local low,top=Cast.stature(m)
				return if near then Cast.near(near,low,top-low) else Cast.whole(low,top,shot.turn or P.BEHIND[slot] or P.TURNS[i])
			end})
	end)
	if not ok or not body then if not ok then warn("[MarketPoster] "..tostring(body)) end;gui:Destroy();self.made=true return nil end
	return {gui=gui,body=body,born=now,see=function(v) body:show(v);if flare then flare.ImageTransparency=1-v end end}
end
-- One picture is made in a frame, whoever asks first (true: it was this one).
function P:step(now:number,closet,mine:boolean):boolean
	local busy=false
	if self.item and not self.made and mine then
		local kind=P.kind(self.item.slot)
		local q=if kind=="thing" then self:thing(now) elseif kind=="face" then self:framed(now) else self:worn(now,closet)
		if q then
			drop(self.next)
			self.next,self.made=q,true;q.come=0;busy=true
			self:fade()
		end
	end
	local q=self.next
	if q then
		-- (his cloth sits while he is drawn, unseen: Client/FightBody)
		local wait=if q.body then require(script.Parent.FightBody).FRESH+.05 else 0
		if q.body then q.body:pose(99) end
		if now-q.born>=wait then
			q.come=math.clamp((now-q.born-wait)/P.COME,0,1)
			self:fade()
			if q.come>=1 then drop(self.pic);self.pic,self.next=q,nil;q.settled=now+.3 end
		end
	end
	-- (then he is a picture: only his face, if it is a live one, goes on)
	local p=self.pic
	if p and p.head and (self.him or 1)>.02 then p.head:step(now) elseif p and p.body and p.settled and now<p.settled then p.body:pose(99) end
	return busy
end
return P
