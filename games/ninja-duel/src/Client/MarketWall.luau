-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/marche*.svg) The market's wall, whatever the word
-- (Client/MarketInk): « au marché, on colle des affiches. Celle qu'on regarde se décolle du mur, et il porte la tenue dessus. »
-- One poster before him, the only one where he lives; the others on the wall. The one he presses comes off it and grows as it
-- comes; the one he was looking at takes its place. The question and the receipt are Client/MarketTill's: the same poster, then
-- the same him, go on from here.
--   part:fill(kits), :lay(L), :step(t,dt), :go(), :second(), :move(x,y), :back() -> done?, :leave(), .button, .other
-- Presentation only.
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Stall=require(Shared.Stall)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Cast=require(script.Parent.PageCast)
local Poster=require(script.Parent.MarketPoster)
local C=I.C
local W={}
W.__index=W

-- ------------------------------------------------------------------ the mock-ups' places
--   big    the one before him: x, y, w, h, how much it leans; wall: the first of the others, the steps to the next one and to the
--          next row, w, h, how many in a row at most; tilts: how each leans; fs: a name on them
--   cap    what it is called: x, its last row's top, a capital, between two rows, its dark edge, the room; line: its colour
--   dye    the colours: x, y, step, a disc, what is seen of the cloth in it; price, sub: x, baseline, size; go: x, y, w, h, size
W.WIDE={big={84,206,410,604,-2.2},wall={846,196,236,312,206,286,3},tilts={1.4,-1.8,1.1,-1.2,2,-1.4},fs=18,cap={540,514,60,84,7,284},line={542,632,19},dye={540,650,58,48,30},price={542,752,32},sub={542,782,17.5},go={540,800,270,66,23},key={502,820,28},
	marks={1531,848,24,9}}
W.PHONE={big={40,76,196,276,-2},wall={452,76,188,156,172,146,2},tilts={1.2,-1.4,-1,1.3},fs=13,cap={250,130,27,38,4,192},dye={248,178,44,40,24},price={252,254,20},sub={252,278,13.5},go={244,296,176,50,16},more={252,374,14.5}}
W.PALE,W.DIM,W.GREY=Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#26315C")
W.TIME={fly=.18,hover=.14,dye=.18,live=.12}
W.PAUSE=.14 -- s he looks at one before he is dressed in it
W.SIT=.2    -- his clothes sit on the copy before it is copied again (the two together: his poster has come, no copy is made while it flies)
W.SWAP=.3   -- the new body is drawn that long, unseen, before it takes the other's place
W.PULL=46   -- px of a finger that slides: another wall
W.WHEEL=.16 -- s between two turns of a wheel
W.REST=.9   -- s after which nothing comes any more
W.LIFT={1.035,1.2,-5} -- the mouse over one: how much larger, how much it turns, how far up
W.SEEN=.94  -- (of the page's own side of him: his picture in the poster)
W.BUST={.40,1.24,-18,2} -- what goes on the head is looked at from the waist up
W.ASIDE=.07 -- (of the poster's width) the hand he holds out has its room
W.MIDDLE=.5

-- ------------------------------------------------------------------ pure
-- How many on a page: those of the wall, and the one before him.
function W.count(M):number return #M.tilts+1 end
-- How `n` of them hang: how many on each row. A full wall is the drawing's; fewer are in the middle of it, never a hole at its end.
function W.hung(M,n:number):{number}
	local cols=M.wall[7]
	if n<=cols then return {n} end
	return {math.ceil(n/2),n-math.ceil(n/2)}
end
-- The middle of a sheet drawn at x, y: it leans from its first corner, as the drawing turns it.
function W.hang(x:number,y:number,w:number,h:number,turn:number):{number}
	local a=math.rad(turn)
	return {x+w/2*math.cos(a)-h/2*math.sin(a),y+w/2*math.sin(a)+h/2*math.cos(a),w,h,turn}
end
-- Where the k-th of `n` is: {x, y (its middle, in the drawing's points), w, h, how much it leans}; 0: the one before him.
function W.place(M,k:number,n:number):{number}
	if k==0 then return W.hang(table.unpack(M.big)) end
	local w=M.wall
	local rows=W.hung(M,math.max(n,k))
	local row,col=1,k
	while col>rows[row] do col-=rows[row];row+=1 end
	return W.hang(w[1]+(col-1+(w[7]-rows[row])/2)*w[3],w[2]+(row-1+(2-#rows)/2)*w[4],w[5],w[6],M.tilts[k])
end
-- The next one from there with the arrows; 0: the one before him.
function W.beside(M,at:number,x:number,y:number,n:number):number
	if at==0 then return if x>0 and n>0 then 1 else 0 end
	local rows=W.hung(M,n)
	local row,col=1,at
	while col>rows[row] do col-=rows[row];row+=1 end
	if x~=0 then return if col+x<1 or col+x>rows[row] then at else at+x end
	-- (the nearest one of the other row: it has one more, or one less, and hangs half a step aside)
	local other=rows[row+y]
	if not other then return at end
	return (if y>0 then rows[1] else 0)+math.min(col,other)
end
-- What is said of the one he looks at: its price and what stands under it, what the red does (nil: there is nothing to do).
-- `act`: "buy", "wear", nil when it cannot be pressed.
W.USE={victory=true,emote=true,aura=true,chakra=true,kunai=true,shuriken=true,tanto=true,gourd=true,frame=true,hairColor=true}
function W.says(item,state,ryo:number):any
	local use=W.USE[item.slot]==true
	if state.kind=="equipped" then return {price=if use then "In use" else "On you",sub=if use then "It is yours, and it shows" else "You are wearing it"} end
	if state.kind=="owned" then return {price="Yours",sub=if use then "Yours to use" else "It hangs with your clothes",red=if use then "Use it" else "Wear it",act="wear"} end
	local price=state.price or 0
	if state.afford then return {price=price,sub="Stays yours, a look only",small="Stays yours",red="Buy it",act="buy"} end
	local short=price-ryo
	local wins=Stall.wins(short)
	return {price=price,sub=if wins==1 then "One more win and it is yours" else wins.." more wins and it is yours",small=if wins==1 then "One more win" else wins.." more wins",red=require(script.Parent.MarketInk).amount(short).." Ryō short"}
end
-- What a small poster has under its name.
function W.tag(item,state):(string,boolean)
	if state.kind=="equipped" then return if W.USE[item.slot] then "In use" else "On you",false end
	if state.kind=="owned" then return "Yours",false end
	return require(script.Parent.MarketInk).amount(state.price),true
end

-- What hangs there, and what is said of it: the market's own. (`page.goods`: another counter's, Client/ShopGoods.)
--   word(id), posters(word,style), state(kits,item), says(kits,item,state), tag(item,state), line(poster,colour);
--   act(page,what,item): what the red does, but for buying in Ryō and wearing; places(word): a wall of its own, on a computer
W.GOODS={word=function(id) return Stall.word(id) end,posters=function(word,style) return Stall.posters(word,style) end,
	state=function(kits,item) return Shop.state(kits and kits.style,item,kits and kits.ryo or 0,nil) end,
	says=function(kits,item,state) return W.says(item,state,kits and kits.ryo or 0) end,tag=W.tag,line=Stall.line}

-- ------------------------------------------------------------------ making
function W.new(page)
	local root=K.make("Frame",page.root,{Name="MarketWall",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Market",at={},spots={},dyes={},wall=1,hand=0,scene="wall",live={x=0,v=0},goods=page.goods or W.GOODS},W)
	-- (his clothes sit on a copy of him that is drawn, however small: behind the poster before him)
	self.closet=K.make("Frame",root,{Name="Closet",BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),AnchorPoint=Vector2.new(.5,.5),ZIndex=1})
	self.cap=K.make("Frame",root,{Name="Cap",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=12});self.rows={}
	self.line=F.words(root,19,"half",C.ivory,{Name="Line",ZIndex=12});self.halo=F.halo(self.line,2,C.night)
	self.coin=I.sign(root,"shop",10,C.ivory,{Name="Coin",ZIndex=12});self.price=F.words(root,32,"strong",C.ivory,{Name="Price",ZIndex=12})
	self.sub=F.words(root,17.5,"body",W.PALE,{Name="Sub",ZIndex=12})
	self.red=I.shape(root,"trait",C.red,{Name="Go",ZIndex=12});self.redWord=F.words(root,23,"strong",Color3.new(1,1,1),{Name="GoWord",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=13})
	self.redKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Go",function() self:go() end,root)
	self.more=F.words(root,14.5,"half",C.ivory,{Name="More",ZIndex=12});self.moreLine=I.shape(root,"ligne",W.PALE,{Name="MoreLine",ZIndex=12});self.moreButton=page:press("More",function() self:second() end,root)
	self.marks={}
	-- him, before the poster he looks at
	self.stage=K.make("Frame",root,{Name="Stage",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),ZIndex=9})
	self.flares={}
	for i=1,2 do local g=Poster.flare(self.stage,1);g.Visible=false;g.ImageRectSize=Vector2.new(if i==1 then 288 else -288,432);g.ImageRectOffset=Vector2.new(if i==1 then 0 else 288,0);self.flares[i]=g end
	self.till=require(script.Parent.MarketTill).new(self)
	self:slides(page.root)
	UIS.InputChanged:Connect(function(input) if page.open and self.root.Visible then self:moved(input) end end)
	UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch then self.held=nil end end)
	return self
end
-- A poster of the page's: `k`, its place when it is made.
function W:poster(k:number)
	local p=Poster.new(self.root,3)
	p.q={};for _,n in {"x","y","turn","scale","h","far"} do p.q[n]={x=0,v=0} end
	p.over={x=0,v=0}
	self.at[k]=p
	return p
end
function W:spot(k:number)
	local b=self.page:press("Poster"..k.."_",function() if self.slid then self.slid=false else self:take(k) end end,self.root)
	b.ZIndex=14
	pcall(function()
		b.MouseEnter:Connect(function() self.over=k;self.rest=false end);b.MouseLeave:Connect(function() if self.over==k then self.over=nil;self.rest=false end end)
		b.SelectionGained:Connect(function() self:take(k) end)
	end)
	self:slides(b)
	self.spots[k]=b
	return b
end
function W:dye(i:number)
	local q={ring=I.draw(self.root,"disc",C.night,{Name="Dye",ZIndex=12}),spot=K.make("Frame",self.root,{Name="DyeColour",BorderSizePixel=0,ZIndex=13}),look={x=0,v=0}}
	K.corner(q.spot,99)
	q.button=self.page:press("Dye"..i.."_",function() self:paint(i) end,self.root)
	self.dyes[i]=q
	return q
end

-- ------------------------------------------------------------------ what is told
function W:style() return self.kits and self.kits.style,self.kits and self.kits.ryo or 0 end
function W:state(item) return self.goods.state(self.kits,item) end
function W:tell(p) p:tell(self.goods.tag(p.item,self:state(p.item))) end
function W:fill(kits)
	self.kits=kits
	local page=self.page
	local phone=page.gui.AbsoluteSize.Y<560 and page.gui.AbsoluteSize.X>page.gui.AbsoluteSize.Y
	local M=if phone then W.PHONE else self.goods.places and self.goods.places(page.tab) or W.WIDE
	-- (opened, another word, another window: its walls, from the first; what he buys keeps its place while he is here)
	if not self.open or self.word~=page.tab or self.M~=M then
		self.open=true;self.word=page.tab;self.M=M;self.phone=phone
		self.kinds=self.goods.word(page.tab)
		self.posters=self.goods.posters(self.kinds,(self:style()))
		self.walls=Stall.walls(self.posters,W.count(M))
		local wall,at,colour=Stall.find(self.walls,page.look)
		page.look=nil
		self:turn(wall or 1,at,colour,0)
	else
		for _,p in self.at do if p.poster then self:tell(p) end end
		self:say()
	end
	self.till:heard()
	self.page.laid=nil
end
-- A wall of this word: `first`: the poster he looks at (the first of it), `colour`: in that one; `way`: the side it comes from.
function W:turn(wall:number,first:number?,colour:number?,way:number)
	self.wall=wall
	self:alone()
	local style=self:style()
	local list=table.clone((self.walls[wall] or {posters={}}).posters)
	if first and list[first] then table.insert(list,1,table.remove(list,first)) end
	for k=0,W.count(self.M)-1 do
		local p=self.at[k] or self:poster(k)
		local poster=list[k+1]
		local i=poster and table.find(self.posters,poster) or 1
		local at=if poster then (if k==0 and colour then colour else Stall.opens(poster,style)) else 1
		p:show(poster,at,i);p.colour=at
		if poster then self:tell(p) end
		if k>0 and not self.spots[k] then self:spot(k) end
	end
	-- (a phone has fewer of them than a computer)
	for k,p in self.at do if k>=W.count(self.M) then p:show(nil) end end
	self.n=math.max(0,#list-1)
	self.hand=0;self.way=way;self.came=os.clock();self.placed=nil
	self.other=Stall.after(self.kinds,self.walls,wall)
	self:pick()
end
-- The one before him has changed, or its colour: what is said of it, who wears it.
function W:pick()
	local p=self.at[0]
	self.item=p and p.item or nil
	self:say()
	self.wants=if self.item then self:look(self.item) else nil
	self.since=os.clock();self.rest=false
	self.page.laid=nil
end
function W:say()
	local item=self.item
	if not item then self.said=nil return end
	self.said=self.goods.says(self.kits,item,self:state(item))
	self.rest=false
end
-- Who is shown on it: himself in it, in its gesture, in its flame; nil: the thing itself is enough.
function W:look(item):any?
	local slot=item.slot
	if Stall.KEPT[slot] or slot=="frame" then return nil end
	-- (one of the eight: himself, as he stands in the village, his own face on)
	if item.fighter then return {key="fighter|"..item.fighter,master=item.fighter,moves={{Poster.WAYS[(table.find(self.posters,self.at[0].poster) or 1)%#Poster.WAYS+1],0}},turn=20,aside=W.ASIDE} end
	local ok,out=pcall(function()
		local Dressing=require(script.Parent.Dressing)
		local gesture,shines=Dressing.GESTURE[slot],Dressing.SHINES[slot]
		local key,ids,paint=Poster.wearing(item)
		local q={dressed=key,ids=ids,paint=paint,slot=slot,key=key.."|"..item.id,mood=Dressing.mood(item,slot,1) or "smug"}
		local Creator=require(script.Parent.CreatorInk)
		if gesture then q.clip=item.clip
		elseif shines then
			q.moves=table.clone(Dressing.REACT[slot])
			q.flare=Poster.flame(item)
		else q.moves=Creator.moves(Dressing.REACT[slot] or Creator.DOWN) end
		q.near=if Dressing.NEAR[slot] then W.BUST else nil
		if not gesture and not shines and not q.near then q.aside=if Poster.BEHIND[slot] then -W.ASIDE else W.ASIDE end
		q.turn=q.turn or Poster.BEHIND[slot] or 20
		return q
	end)
	if not ok then warn("[MarketWall] "..tostring(out)) return nil end
	return out
end

-- ------------------------------------------------------------------ what he does
-- The one at that place comes to him; the one he was looking at is pasted where it was.
function W:take(k:number)
	local p,old=self.at[k],self.at[0]
	if self.scene~="wall" or k==0 or not p or not p.poster then return end
	self:alone()
	self.at[0],self.at[k]=p,old
	-- (they go from where they are; the one that comes is over the others)
	for n,q in self.at do q.box.ZIndex=if n==0 then 5 elseif n==k then 4 else 3 end
	self.hand=k;self.over=nil
	self:aim()
	K.sound("paper")
	self:pick()
end
function W:paint(i:number)
	local p=self.at[0]
	if self.scene~="wall" or not p or not p.poster or p.colour==i or not p.poster.items[i] then return end
	p.colour=i;p:show(p.poster,i,table.find(self.posters,p.poster) or 1);self:tell(p)
	K.sound("cloth")
	self:pick()
end
function W:move(x:number,y:number)
	if self.scene~="wall" then return end
	local to=W.beside(self.M,self.hand,x,y,self.n)
	if to~=self.hand then self:take(to) end
end
-- Another wall.
function W:leaf(step:number)
	if self.scene~="wall" or not self.walls or #self.walls<2 then return end
	K.sound("paper")
	self:turn((self.wall-1+step)%#self.walls+1,nil,nil,if step>0 then 1 else -1)
end
function W:second() self:leaf(1) end
function W:go()
	if self.scene~="wall" then self.till:go() return end
	local said=self.said
	if not said or not said.act then K.sound("wood") return end
	if said.act=="buy" then K.sound("brush");self.till:open(self.item)
	elseif said.act=="wear" then K.sound("cloth");self:send("EquipItem",self.item)
	else K.sound("brush");self.goods.act(self.page,said.act,self.item) end
end
function W:send(action:string,item) if self.page.actions.send then self.page.actions.send(action,{item=item.id}) end end
-- What a pad stands on.
function W:stands()
	if self.scene=="ask" then return self.till.yesButton elseif self.scene=="done" then return self.till.wearButton end
	return if self.can then self.button else self.spots[math.max(1,self.hand)] or self.button
end
-- (true: something of its own was closed, the page stays)
function W:back():boolean return self.till:back() end
function W:leave()
	self.root.Visible=false
	self.open=false
	self:alone()
	self.till:leave()
	for _,p in self.at do p:show(nil) end
	Cast.drop()
end

-- A finger that slides over the wall, a wheel, a stick.
function W:slides(b)
	pcall(function()
		b.InputBegan:Connect(function(input)
			if input.UserInputType==Enum.UserInputType.Touch and self.root.Visible then self.held=input.Position;self.slid=false end
		end)
	end)
end
function W:moved(input)
	local T=Enum.UserInputType
	local kind,at=input.UserInputType,input.Position
	if kind==T.MouseWheel then
		local now=os.clock()
		if now-(self.wheeled or 0)>W.WHEEL then self.wheeled=now;self:leaf(if at.Z>0 then -1 else 1) end
	elseif kind==T.Touch and self.held and not self.slid and math.abs(at.X-self.held.X)>W.PULL then
		self.slid=true;self:leaf(if at.X<self.held.X then 1 else -1)
	end
end

-- ------------------------------------------------------------------ places
-- Where each poster goes, in px: the wall's places, or the till's for the one before him. `now`: it is there at once.
function W:aim(now:boolean?)
	local L=self.L
	if not L then return end
	local M,px=self.M,L.px
	local n=self.n or 0
	local first=W.place(M,1,n)
	local w,h=px(first[3]),px(first[4])
	-- (on a wider window the wall stands in the middle of what is left to it)
	local spare=math.max(0,L.view.X-px(L.M.w))
	for k,p in self.at do
		if k>#M.tilts then continue end
		p:fit({w=w,h=h,fs=px(M.fs)})
		local x,y,wide,tall,turn
		if k==0 and self.scene~="wall" then x,y,wide,tall,turn=self.till:poster(L)
		else
			local r=W.place(M,k,n)
			x,y,wide,tall,turn=px(r[1])+(if k>0 then spare*.5 else 0),L.view.Y/2+px(r[2]-L.M.h/2),px(r[3]),px(r[4]),r[5]
		end
		local scale=wide/w
		p.goal={x=x,y=y,turn=turn,scale=scale,h=tall/scale,far=if k==0 then 1 else 0}
		if now then for n,v in p.goal do p.q[n].x=v;p.q[n].v=0 end end
	end
	self.rest=false
end
-- (pure) A name on the wall's left: the rows that let it be written the largest, the fewest of those. {rows}, the capital.
function W.named(name:string,cap:number,room:number,most:number,wide:(string)->number):({string},number)
	local rows,size={name},0
	for n=1,most do
		local out,long=K.split(name,n,wide)
		if out then local z=math.min(cap,room/math.max(long,.01));if z>size*1.04 then rows,size=out,z end end
	end
	return rows,size
end
local function lame(t:string):number
	local Data=require(script.Parent.InkData)
	local _,wide=I.line(t,Data.at,Data.kern)
	return wide
end
function W:lay(L)
	-- (turned on its side, or a window made small: other places, another count of posters)
	if self.phone~=L.phone then self:fill(self.kits) end
	self.L=L
	local M=self.M
	local px,size,put=L.px,L.size,L.put
	local function mid(y) return L.view.Y/2+px(y-L.M.h/2) end
	self:aim(self.placed==nil);self.placed=true
	local p0=self.at[0]
	self.closet.Position=UDim2.fromOffset(p0.goal.x,p0.goal.y)
	local item,said=self.item,self.said
	local up=self.scene=="wall"
	-- its colours: what it is dyed with, the one it is shown in ringed
	local items=if item then p0.poster.items else {}
	local D=M.dye
	local tinted=if item and not p0.poster.plain and Stall.tint(item) then #items else 0
	for i=1,math.max(tinted,#self.dyes) do
		local q=self.dyes[i] or self:dye(i)
		local on=i<=tinted
		q.ring.Visible=on;q.spot.Visible=on;q.button.Visible=on and tinted>1 and up
		if on then
			local c=Stall.tint(items[i])::{number}
			local x,y,z,k=px(D[1]+(i-1)*D[3]),mid(D[2]),px(D[4]),px(D[5])
			q.ring.Position=UDim2.fromOffset(x,y);q.ring.Size=UDim2.fromOffset(z,z)
			q.spot.Size=UDim2.fromOffset(k,k);q.spot.Position=UDim2.fromOffset(x+(z-k)/2,y+(z-k)/2);q.spot.BackgroundColor3=Color3.fromRGB(c[1],c[2],c[3])
			local tall=math.max(px(D[4]),48);q.button.Size=UDim2.fromOffset(px(D[3]),tall);q.button.Position=UDim2.fromOffset(x-px(D[3]-D[4])/2,y+z/2-tall/2)
		end
	end
	-- (nothing to say of its colour: what it is called comes down to its price)
	local down=if tinted==0 then D[3] else 0
	-- what it is called, cut, in the rows that let it be the largest
	local A=M.cap
	local name=if item then I.spell(p0.poster.name) or "" else ""
	local rows,cap=W.named(name,px(A[3]),px(A[6]),if L.phone then 2 else 3,lame)
	local k=cap/px(A[3])
	for i=1,math.max(#rows,#self.rows) do
		local q=self.rows[i]
		if not q then q=require(script.Parent.FightPoster).named(self.cap,12);self.rows[i]=q end
		local on=item~=nil and rows[i]~=nil
		q.on=on;q.gui.Visible=on and q.gui.Visible
		if on then
			q.set(rows[i],cap,math.max(2,px(A[5])*k),C.night,px(A[6])+1)
			q.home=Vector2.new(px(A[1]),mid(A[2]+down+A[3])-cap-(#rows-i)*px(A[4])*k);q.gui.Position=UDim2.fromOffset(q.home.X,q.home.Y)
		end
	end
	self.again=false
	local function fit(t,words,z,wide) if K.fit(t,words,z,wide) then self.again=true end end
	self.line.Visible=item~=nil and M.line~=nil
	if self.line.Visible then fit(self.line,self.goods.line(p0.poster,p0.colour),size(M.line[3]),px(A[6]));put(self.line,px(M.line[1]),mid(M.line[2]+down),self.line.TextSize) end
	-- what it costs, and what that is for him
	local P,S,G=M.price,M.sub,M.go
	self.price.Visible=said~=nil;self.sub.Visible=said~=nil
	local red=said and said.red
	self.red.Visible=red~=nil;self.redWord.Visible=red~=nil
	self.can=said~=nil and said.act~=nil
	if said then
		local costs=type(said.price)=="number"
		self.coin.Visible=costs
		local z=size(P[3])
		put(self.price,px(P[1])+(if costs then px(P[3]*1.5) else 0),mid(P[2]),z,if costs then require(script.Parent.MarketInk).amount(said.price) else said.price)
		self.coin.Size=UDim2.fromOffset(px(P[3]*1.22),px(P[3]*1.22));self.coin.Position=UDim2.fromOffset(px(P[1]),mid(P[2]-P[3]*.98))
		fit(self.sub,if L.phone then said.small or said.sub else said.sub,size(S[3]),px(A[6]));put(self.sub,px(S[1]),mid(S[2]),self.sub.TextSize)
	end
	if red then
		local z=size(G[5]);self.redWord.Text=red;self.redWord.TextSize=z
		local E=require(script.Parent.FightEnd)
		local w,x,m=E.stroke(self.redWord.TextBounds.X,{right=0,w=px(G[3]),at=.455})
		-- (it is held by its left: a long word goes on to the right)
		local at=px(G[1])
		self.red.Position=UDim2.fromOffset(at,mid(G[2]));self.red.Size=UDim2.fromOffset(w,px(G[4]))
		self.redWord.Size=UDim2.fromOffset(w,z);self.redWord.Position=UDim2.fromOffset(at+m-x,mid(G[2]+G[4]*.63)-z*F.BASE/F.EM)
		local tall=math.max(px(G[4]),48)
		self.button.Position=UDim2.fromOffset(at,mid(G[2]+G[4]/2)-tall/2);self.button.Size=UDim2.fromOffset(w,tall)
	end
	self.button.Visible=red~=nil and up;self.button.Active=self.can;self.button.Selectable=self.can
	local keyed=M.key~=nil and L.hand~="touch" and self.can
	self.redKey.cap.Visible=keyed
	if keyed then
		self.redKey.z=px(M.key[3]);self.redKey.for_=nil;F.write(self.redKey,if L.hand=="pad" then Controls.face("A") else "Enter")
		self.redKey.cap.Position=UDim2.fromOffset(px(M.key[1]+M.key[3])-self.redKey.cap.Size.X.Offset,mid(M.key[2]))
	end
	-- the next wall: a phone has a word for it; the others count them at the foot
	local n=if self.walls then #self.walls else 0
	local more=M.more~=nil and self.other~=nil
	self.more.Visible=more;self.moreLine.Visible=more;self.moreButton.Visible=more and up
	if more then
		local m=M.more
		put(self.more,px(m[1]),mid(m[2]),size(m[3]),self.other)
		self.moreLine.Position=UDim2.fromOffset(px(m[1])-2,mid(m[2])+px(3));self.moreLine.Size=UDim2.fromOffset(self.more.TextBounds.X+4,math.max(3,px(4)))
		-- (as tall as a thumb: it begins where the red ends)
		local top=mid(m[2])-size(m[3])*.36-24
		if red then top=math.max(top,self.button.Position.Y.Offset+self.button.Size.Y.Offset) end
		self.moreButton.Position=UDim2.fromOffset(px(m[1])-px(10),top);self.moreButton.Size=UDim2.fromOffset(math.max(self.more.TextBounds.X+px(24),48),math.clamp(L.view.Y-top,44,48))
	end
	local m=M.marks
	for i=1,math.max(if m and n>1 then n else 0,#self.marks) do
		local d=self.marks[i]
		if not d then d=K.make("Frame",self.root,{Name="Mark",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=45,ZIndex=6});self.marks[i]=d end
		d.Visible=m~=nil and n>1 and i<=n
		if d.Visible then d.Size=UDim2.fromOffset(px(m[4]),px(m[4]));d.Position=UDim2.fromOffset(L.right(m[1]-(n-i)*m[3]),L.low(m[2])) end
	end
	-- each of the others is pressed where it hangs
	for i,b in self.spots do
		local p=self.at[i]
		b.Visible=up and p~=nil and p.poster~=nil and i<=#M.tilts
		if b.Visible then local r=W.place(M,i,self.n);b.Size=UDim2.fromOffset(px(r[3]),px(r[4]));b.Position=UDim2.fromOffset(p.goal.x-px(r[3])/2,p.goal.y-px(r[4])/2) end
	end
	self.till:lay(L)
	self.told_=self:seal();self.rest=false
end
-- What is written takes its true width a frame late: laid again then.
function W:seal():string
	local t={math.floor(self.price.TextBounds.X),math.floor(self.redWord.TextBounds.X),math.floor(self.line.TextBounds.X),math.floor(self.sub.TextBounds.X),math.floor(self.more.TextBounds.X),self.till:seal()}
	return table.concat(t,"|")
end

-- ------------------------------------------------------------------ him
-- Nobody lives on it any more: its picture is seen again.
function W:alone()
	for _,q in {self.him,self.next} do pcall(function() q.body:gone() end);q.holder:Destroy() end
	self.him,self.next=nil,nil
	self.live.x,self.live.v=0,0
	self.wanted,self.asked,self.askedAt=nil,nil,nil
	for _,g in self.flares do g.Visible=false end
	self.flare=nil
end
function W:body(model,q,now:number)
	if self.next then pcall(function() self.next.body:gone() end);self.next.holder:Destroy();self.next=nil end
	local holder=K.make("Frame",self.stage,{Name="Him",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=if self.him then 2 else 3})
	local ok,body=pcall(function()
		return require(script.Parent.FightBody).new(holder,model,{moves=q.moves,clip=q.clip,room=if q.clip then Poster.ROOM else nil,face=q.mood,z=3,foot=if q.near then .86 else nil,lens=function(m)
			local low,top=Cast.stature(m)
			return if q.near then Cast.near(q.near,low,top-low) else Cast.whole(low,top,q.clip and Poster.shot(model,q.clip).turn or q.turn)
		end})
	end)
	if not ok or not body then if not ok then warn("[MarketWall] "..tostring(body)) end;holder:Destroy() return end
	self.next={body=body,holder=holder,born=now,want=q}
end
function W:dressed(now:number)
	local q=self.wants
	local key=q and q.key or nil
	if key~=self.wanted then self.wanted,self.wantedAt,self.askedAt=key,now,nil end
	if not q or self.asked==key or now-(self.wantedAt or now)<W.PAUSE then return end
	local model=if q.master then Cast.master(q.master) else Cast.look(q.dressed,q.ids,q.paint,self.closet)
	if not model or not model:FindFirstChild("HumanoidRootPart") then return end
	self.askedAt=self.askedAt or now
	if now-self.askedAt<W.SIT then return end
	self.asked=key
	self:body(model,q,now)
end
-- What rises behind him: its drawing, turned over so many times a second as a drawn film (Client/Dressing, D:burn).
function W:burn(now:number,seen:number)
	local f=self.flare
	if not f then return end
	local turn=if f.beat and not self.page.still then math.floor(now*f.beat)%2 else 0
	for i,g in self.flares do g.ImageTransparency=if (i==1)==(turn==0) then 1-seen else 1 end
end
-- True while he comes, or goes: the picture he takes the place of leaves as he comes.
function W:play(now:number,dt:number):boolean
	self:dressed(now)
	local n=self.next
	if n then
		n.body:show(1);n.body:pose(0)
		if now-n.born>=(if self.him then W.SWAP else require(script.Parent.FightBody).FRESH+.04) then
			if self.him then pcall(function() self.him.body:gone() end);self.him.holder:Destroy() end
			self.him,self.next=n,nil
			n.since=now;n.holder.ZIndex=3;self.rest=false
			local f=n.want.flare
			self.flare=f
			for i,g in self.flares do
				g.Visible=f~=nil;g.ImageTransparency=1
				if f then Poster.light(g,f) end
			end
		end
	end
	local was=self.live.x
	local moving=K.spring(self.live,if self.him then 1 else 0,if self.page.still then 0 else W.TIME.live,dt) or self.live.x~=was
	local b=self.him
	if b then
		b.body:show(self.live.x);b.body:pose(if self.page.still then 99 else now-b.since)
		self:burn(now,self.live.x)
	end
	return moving
end
-- Where he stands: in the poster before him, wherever that is and however it leans; then out of it, on the receipt.
function W:stand()
	local p=self.at[0]
	local L=self.L
	if not p or not p.goal then return end
	local q=p.q
	local near=self.wants and self.wants.near
	local h=q.h.x
	local m=Poster.measure(p.base.w,h,0)
	local side=if near then math.min(m.b*.93,p.base.w*.98) else m.him/Poster.WHOLE
	-- (his face: in the middle of the linen; himself: standing at its foot)
	local y=if near then m.b*W.MIDDLE else m.foot-(Cast.SOLE-.5)*side
	local scale=q.scale.x
	local dy=(y-h/2)*scale
	local dx=(self.wants and self.wants.aside or 0)*p.base.w*scale
	local a=math.rad(q.turn.x)
	local x0,y0,s0,t0=q.x.x+math.cos(a)*dx-math.sin(a)*dy,q.y.x+math.sin(a)*dx+math.cos(a)*dy,side*scale,q.turn.x
	local k=self.till.done.x
	if k>0 then local x1,y1,s1=self.till:him(L,near~=nil);x0+=(x1-x0)*k;y0+=(y1-y0)*k;s0+=(s1-s0)*k;t0*=1-k end
	self.stage.Position=UDim2.fromOffset(x0,y0);self.stage.Size=UDim2.fromOffset(s0,s0);self.stage.Rotation=t0
end

-- ------------------------------------------------------------------ what moves
function W:step(t:number,dt:number)
	local L=self.L
	if not L or not self.open then return end
	local page=self.page
	local now=os.clock()
	local still=page.still
	if self.again or self:seal()~=self.told_ then page.laid=nil end
	if self.till:step(now,dt) then self.rest=false end
	local ask,done=self.till.ask.x,self.till.done.x
	local ease=page.ease
	local c=if still then 99 else math.min(now-self.came,t)
	local s=if still then 99 else math.min(now-(self.since or 0),t)
	local coming=self:play(now,dt)
	-- the posters: each goes to its place, one picture is made in a frame, the one before him first
	local moving,busy=c<W.REST or s<W.REST or coming,false
	local tell=false
	for k=0,#self.M.tilts do
		local p=self.at[k]
		if not (p and p.poster and p.goal) then continue end
		if not self.rest then
			local q=p.q
			local time=if still then 0 elseif k==0 and (self.scene~="wall" or ask>.01) then self.till.TIME.go else W.TIME.fly
			for n,v in p.goal do if K.spring(q[n],v,time,dt) then moving=true end end
			if K.spring(p.over,if self.over==k then 1 else 0,if still then 0 else W.TIME.hover,dt) then moving=true end
			local o=p.over.x
			local come=ease(c,.02+k*.022,.18)
			-- (another wall comes from the side it was called from; the first one is put up from above)
			local side=(self.way or 0)*(1-come)*L.px(30)
			local fall=if self.way==0 then (1-come)*L.px(16) else 0
			p:put({x=q.x.x+side,y=q.y.x-fall+o*L.px(W.LIFT[3]),turn=q.turn.x+o*W.LIFT[2]*(if q.turn.x<0 then -1 else 1),scale=q.scale.x*(1+o*(W.LIFT[1]-1)),h=q.h.x,far=math.clamp(q.far.x,0,1)})
			-- (he goes on without it; a thing that nobody wears stays on it)
			p:see(come*(if k>0 then 1-ask elseif self.wants then 1-done else 1),math.clamp(q.far.x,0,1),if k==0 then 1-self.live.x else 1)
		end
		if p:step(now,self.closet,not busy) then busy=true end
		if p:late() then tell=true end
	end
	if tell then for _,p in self.at do p.laid=nil end;self.rest=false;moving=true end
	if self.rest then return end
	self:stand()
	-- what is said of the one before him
	local stay=1-math.clamp(ask*1.6,0,1)
	local slide=(1-ease(s,0,.16))*24*L.u
	for i,q in self.rows do if q.on then q.gui.Visible=s>.02 and stay>.4;q.gui.Position=UDim2.fromOffset(q.home.X+slide,q.home.Y) end end
	local function see(from,long) return 1-ease(s,from,long)*stay end
	local g=see(.08,.16);self.line.TextTransparency=g;self.halo.Transparency=g
	for i,q in self.dyes do
		if K.spring(q.look,if self.at[0].colour==i then 1 else 0,if still then 0 else W.TIME.dye,dt) then moving=true end
		local v=see(.10+i*.02,.16)
		q.ring.ImageTransparency=v;q.spot.BackgroundTransparency=v;q.ring.ImageColor3=C.night:Lerp(C.ivory,q.look.x)
	end
	g=see(.12,.16);self.price.TextTransparency=g;self.coin.ImageTransparency=g;self.sub.TextTransparency=g
	local go=see(.16,.18)
	self.red.ImageTransparency=1-(1-go)*(if self.can then 1 else .5);self.redWord.TextTransparency=go
	self.redKey.cap.BackgroundTransparency=go;self.redKey.text.TextTransparency=go
	local foot=1-ease(t,.24,.2)*stay
	self.more.TextTransparency=foot;self.moreLine.ImageTransparency=1-.6*(1-foot)
	for i,d in self.marks do d.BackgroundTransparency=1-(1-foot)*(if i==self.wall then 1 else .35) end
	self.rest=not moving and not self.next
end
return W
