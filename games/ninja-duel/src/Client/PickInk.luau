-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/combattants*.svg; ECRANS.md « Choix du combattant ») WHO FIGHTS:
-- before a duel between two players, each says with whom. « On choisit quelqu'un, pas une case. Il est grand, il pose, son nom est
-- coupé. » The one he looks at stands in the street at the left of the blade, in the guard he fights in; in the night the eight, his
-- name, what he is about, his first two techniques, what he is made of. François (26/12): nobody touches the masters; they are the
-- village's own, as they stand there, and no technique of theirs is drawn: its sign is.
-- Client/UI holds it, in the place of its roster, while two players choose (phase « Pick », fifteen seconds).
--   page:tell(online,kits), :hide(), :shown()
--   online: {me, them (the two choices), opponent (his name), ready, theirReady, remaining (s)}: what the server says, once a second
--   actions: pick(id), confirm() -> false when it waits, leave()
-- Presentation only: the server takes only a fighter he has.
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Fighters=require(Shared.Fighters)
local KitTexts=require(Shared.KitTexts)
local Masters=require(Shared.Masters)
local MastersView=require(Shared.MastersView)
local Scrolls=require(Shared.Scrolls)
local Banter=require(Shared.Banter)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Pan=require(script.Parent.InkPan)
local Bar=require(script.Parent.InkBar)
local Blade=require(script.Parent.InkBlade)
local Cast=require(script.Parent.PageCast)
local Page=require(script.Parent.DuelPage)
local C=I.C
local P=setmetatable({},{__index=Page})
P.__index=P
-- ------------------------------------------------------------------ the mock-ups' places
-- (the drawing is a band across the middle of a taller window, its blade goes on above and under it; what is in the night is held by
-- the right edge, he stands at the left, his words by his head)
--   wash   the brush behind him: x, y, side; him: his middle, his picture's side, its top
--   says   the stroke under his words: x, y, w, h; the words: x, their middle, size, how far apart two rows are
--   heads  the first one's middle, the step, how many in a row, how much further left and lower the next row; a disc, his; lock: from
--          the middle, its side (a phone has no room for one: he is dim, and the red says it)
--   name   x, y, a capital, the room; line: x, y, w, h; about: x, baseline, size, of the two
--   leaf   the two linens: x, y, the step, the side; leafName: how far under its head, size; sign: its side
--   bars   the first word: x, baseline, the step, size; the bar from there: x, y, w, h
--   go     x, y, w, h, size; key: right end, y, side; count: how long he has (x, baseline, size); other: who he faces: the same, of the two
P.WIDE=table.clone(Page.WIDE)
for k,v in {blade={.602,.424,16},ridges={.45,.62,.55,.38},brush={0,0,1},wash={-32,0,900},him={385,946,2},says={430,72,430,92,470,118,25,30},heads={1016,130,146,4,54,136,108,126},lock={22,20,26},
	name={842,392,58,694},line={838,466,470,13},about={{828,516,22},{816,546,18}},leaf={806,576,214,190},leafName={222,17},sign=104,bars={1250,605,46,17,134,-15,176,18},
	go={1226,806,322,70,24},key={1212,827,28},count={1244,786,17},other={{776,838,20},{768,866,18}}} do P.WIDE[k]=v end
P.PHONE=table.clone(Page.PHONE)
for k,v in {blade={.602,.424,8},ridges={.45,.62,.55,.38},brush={0,0,1},wash={-17,0,390},him={172,410,0},says={190,20,230,48,212,44,13.5,16},heads={514,36,42,8,0,0,38,48},
	name={470,82,32,358},line={468,123,252,7},about={{462,148,13.5},{456,166,13}},leaf={438,184,116,104},leafName={120,13},sign=58,bars={686,200,26,13,50,-10,92,11},
	go={634,322,196,52,15.5},count={672,306,13},other={{400,344,14},{394,364,13}}} do P.PHONE[k]=v end
P.SPEC={name="PickPage",title="",first="pick",tabs={{id="pick",name=""}},new={pick="PickInk"}}
P.CUT={gap=.58/14,shift=1.6/14}
P.VEIL,P.BLUR=.50,10
P.GREY,P.PALE,P.BACK,P.SHADE=Color3.fromHex("#26315C"),Color3.fromHex("#C9D3F0"),Color3.fromHex("#2A3560"),Color3.fromHex("#0B0F1E")
P.CELL=420     -- px: that brush's own picture (Client/InkArt)
P.DIM=.42      -- how much is seen of one he does not have
P.TURN=-24     -- degrees: which side of him is seen
P.ROOM=.76     -- how much of his picture's width he may take: his fists stay on his side of the blade
P.TIME={swap=.28,dress=.24} -- s: the brush passes; a new body has its clothes on, the one before leaves
P.PAUSE=.10    -- s he looks at one before that one comes, and before the server hears of it

-- ------------------------------------------------------------------ pure
function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- What a fighter is made of, out of the game's own numbers (Shared/Fighters): {word, 0..1}, of the eight.
P.OF={{"Hands",function(d) return d.CombatDamage or 1 end,.6,1.4},{"Range",function(d) return d.PreferredRange or 6 end,2,11},{"Speed",function(d) return (d.Speed or 18)*(d.SprintScale or 1) end,10,24},{"Chakra",function(d) return d.Chakra or 100 end,60,160}}
function P.made(id:string):{any}
	local out={}
	for i,q in P.OF do out[i]={q[1],math.clamp((q[2](Fighters[id])-q[3])/(q[4]-q[3]),0,1)} end
	return out
end
-- What he is about, what fighting like him is: two short lines out of the CM's own (Shared/KitTexts): the last thing said of him, or
-- what it comes to where it does not stand alone; then that last thing by itself (the smallest screens).
P.BRIEF={Legion="Never gives up.",GentleFist="Sure that you lose."}
function P.about(id:string):(string,string,string)
	local t=KitTexts.of(id) or {}
	local last=""
	for s in string.gmatch(t.line or "","[^%.!%?]+[%.!%?]") do last=string.gsub(s,"^%s+","") end
	last=P.BRIEF[id] or last
	return F.plain(KitTexts.tag(id))..". "..last,t.with or "",last
end
-- That second line where a small screen has no room for all of it: its last things go, one by one (« a, b and c. » : « a and b. »).
function P.short(text:string,fits:(string)->boolean):string
	if fits(text) then return text end
	local all={}
	for q in string.gmatch((string.gsub(string.gsub(text,"[%.!]$","")," and ",", ")),"[^,]+") do table.insert(all,(string.gsub(q,"^%s+",""))) end
	while #all>1 do
		table.remove(all)
		local t=table.concat(all,", ",1,math.max(1,#all-1))..(if #all>1 then " and "..all[#all] else "").."."
		if #all==1 or fits(t) then return t end
	end
	return text
end
-- What he says when he is looked at (Shared/Banter): one row, or two, cut between two sentences when that is even enough.
P.ROW=26 -- letters
function P.words(id:string):{string}
	local own=(Banter.Inspirations::any)[id]
	local t=own and own.greet or ""
	local rows={t}
	if #t>P.ROW then
		local best,far=nil,P.ROW+1
		for at in string.gmatch(t,"[%.!%?]() ") do local n=math.max((at::any)-1,#t-(at::any));if n<far then best,far=at::any,n end end
		rows=if best then {string.sub(t,1,best-1),string.sub(t,best+1)} else P.halves(t)
	end
	rows[1]="“"..rows[1];rows[#rows]..="”"
	return rows
end
-- The first two of his scrolls: {{name, sign}}.
function P.first(id:string):{any}
	local out={}
	local wall=Scrolls.wall(id,nil)
	for _,r in wall and wall.rolls or {} do if #out<2 then table.insert(out,{name=r.name,sign=F.sign(r.tech)}) end end
	return out
end
-- A name in two rows, as even as its words allow.
function P.halves(name:string):{string}
	local best,far=nil,math.huge
	for at in string.gmatch(name,"() ") do
		local d=math.abs((at::any)*2-#name-1)
		if d<far then best,far=at::any,d end
	end
	return if best then {string.sub(name,1,best-1),string.sub(name,best+1)} else {name}
end
-- The next one from there with the arrows, `n` in a row.
function P.beside(at:number,x:number,y:number,n:number):number
	local to=at+x+y*n
	if to<1 or to>#Masters.Kits or (x~=0 and (to-1)//n~=(at-1)//n) then return at end
	return to
end
local function plain(t:string?):string return require(script.Parent.PageMenu).words(t) end
-- Who he faces, in two rows: his name, and with whom he comes.
function P.facing(on:any):(string,string)
	local with=on.them and Fighters[on.them] and "with "..(string.gsub(plain(KitTexts.name(on.them)),"^The ","the ")) or ""
	return "Against "..tostring(on.opponent or "someone"),with..(if on.theirReady then (if with=="" then "ready" else ", ready") else "")
end

-- ------------------------------------------------------------------ making
local Q={};Q.__index=Q
function P.new(gui,glass,actions)
	local self=Page.new(gui,glass,actions,P.SPEC,P)
	-- (one word, never written: the page is the choice itself)
	self.parts[P.SPEC.new.pick]=Q.new(self)
	for _,q in self.tabWords do q.word.Visible=false;q.button.Visible=false;q.button.Selectable=false end
	self.under.Visible=false
	self.backWord.Text="Leave"
	return self
end
function P:paper(ground)
	self.cut=Blade.new(ground,{brush="sp_duels",ink=1,dots=false})
	self.wash=I.draw(ground,"sp_duels",Color3.fromHex("#4A66B8"),{Name="Wash",ImageTransparency=1,ZIndex=3})
end
function Q.new(page)
	local root=K.make("Frame",page.root,{Name="Pick",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Pick",at=nil,heads={},leaves={},bars={},since=-9},Q)
	self.stage=K.make("Frame",root,{Name="Him",BackgroundTransparency=1,ZIndex=2})
	self.stroke=I.shape(root,"trait",C.night,{Name="Stroke",ZIndex=4})
	self.says={};for i=1,2 do self.says[i]=F.words(root,25,"strong",C.ivory,{Name="Says"..i,ZIndex=5}) end
	for i,id in Masters.Kits do
		local q={id=id,x=0,head=Cast.head(root,5,{color=P.GREY}),lock=I.sign(root,"padlock",10,C.ivory,{Name="Lock",AnchorPoint=Vector2.new(.5,.5),ZIndex=9}),foe=I.sign(root,"duels",10,C.ivory,{Name="Foe",Visible=false,AnchorPoint=Vector2.new(.5,.5),ZIndex=9}),
			spot=I.draw(root,"disc",C.night,{Name="FoeSpot",Visible=false,AnchorPoint=Vector2.new(.5,.5),ZIndex=8})}
		-- (with a pad, the stick has shown him already: to press him is to take him)
		q.button=page:press("Fighter"..i.."_",function() if i==self.at and self.L and self.L.hand=="pad" then self:go() else self:look(i) end end,root);q.button.ZIndex=10
		pcall(function() q.button.SelectionGained:Connect(function() self:look(i) end) end)
		self:slides(q.button)
		self.heads[i]=q
	end
	self.line=I.shape(root,"ligne",C.red,{Name="Line",ZIndex=6})
	self.tells={F.words(root,22,"half",C.ivory,{Name="About1",ZIndex=6}),F.words(root,18,"body",P.PALE,{Name="About2",ZIndex=6})}
	for i=1,2 do
		local box=K.make("Frame",root,{Name="Leaf"..i,BackgroundTransparency=1,ZIndex=6})
		self.leaves[i]={box=box,shade=Pan.new(box,P.SHADE,1),linen=Pan.new(box,C.linen,2),sign=I.sign(box,"fire",10,C.ink,{Name="Sign",ZIndex=3}),word=F.words(root,17,"strong",C.ivory,{Name="LeafName"..i,ZIndex=6}),more=F.words(root,17,"strong",C.ivory,{Name="LeafMore"..i,ZIndex=6})}
	end
	for i,q in P.OF do self.bars[i]={word=F.words(root,17,"half",C.ivory,{Name="Bar"..i,Text=q[1],ZIndex=6}),bar=Bar.new(root,C.ivory,P.BACK,6),x={x=0,v=0}} end
	self.count=F.words(root,17,"half",P.PALE,{Name="Count",ZIndex=6})
	self.others={F.words(root,20,"half",C.ivory,{Name="Other1",ZIndex=6}),F.words(root,18,"body",P.PALE,{Name="Other2",ZIndex=6})}
	self.red=I.shape(root,"trait",C.red,{Name="Go",ZIndex=8});self.redWord=F.words(root,24,"strong",Color3.new(1,1,1),{Name="GoWord",ZIndex=9});self.redKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Take",function() self:go() end,root)
	return self
end
-- A finger that slides along the eight looks at the one under it (on the smallest phones they are narrow).
function Q:slides(b)
	pcall(function()
		local T=Enum.UserInputType
		b.InputBegan:Connect(function(input) if input.UserInputType==T.Touch then self.finger=input end end)
		if self.hears then return end
		self.hears=true
		UIS.InputChanged:Connect(function(input) if self.finger==input and self.page.open then self:look(self:under(input.Position.X,input.Position.Y)) end end)
		UIS.InputEnded:Connect(function(input) if self.finger==input then self.finger=nil end end)
	end)
end
-- The one whose middle is the nearest, on the glass itself.
function Q:under(x:number,y:number):number
	local best,far=self.at,math.huge
	for i,q in self.heads do
		local c=q.button.AbsolutePosition+q.button.AbsoluteSize/2
		local d=(c-Vector2.new(x,y)).Magnitude
		if d<far then best,far=i,d end
	end
	return best
end

-- ------------------------------------------------------------------ on, off
-- What the server says of the two.
function P:tell(online,kits)
	self.online,self.heard=online,os.clock()
	if not self.open then
		-- (his own body leaves the street behind the one he chooses, and the street is soft)
		Cast.unseen(true)
		pcall(function()
			if require(script.Parent.VfxKit).calm==true then return end
			self.blur=self.blur or K.make("BlurEffect",game:GetService("Lighting"),{Name="NinjaPickBlur",Size=0,Enabled=false})
			self.blur.Enabled=true
		end)
		self:show(kits)
	else self.kits=kits or self.kits;self.laid=nil end
end
function P:hide()
	if not self.open then return end
	Page.hide(self)
	Cast.unseen(false)
	if self.blur then self.blur.Enabled=false end
end
function P:back() if self.actions.leave then K.sound("close");self.actions.leave() end end
-- (Escape is Roblox's own menu: it must not end a duel two players have agreed on)
function P:key(key,processed:boolean?)
	local E=Enum.KeyCode
	if key==E.Escape then return end
	if key==E.ButtonB or (key==E.B and not processed) then self:back() return end
	Page.key(self,key,processed)
end
function P:seal():string return Page.seal(self)..(if self.part then "|"..self.part:seal() else "") end
function P:spread(L)
	local M=L.M
	local lean=M.blade[1]-M.blade[2]
	local more=lean*(L.view.Y/L.u/M.h-1)/2
	local B=table.clone(M);B.blade={M.blade[1]+more,M.blade[2]+more,M.blade[3]}
	self.cut:lay(B,L.view,L.u,L.off,L.glass)
	-- (a window wider than the drawing: he stays in the middle of what the blade leaves him)
	L.aside=math.max(0,L.view.X-L.px(M.w))/2
	function L.mid(y) return L.view.Y/2+L.px(y-M.h/2) end
	local w=M.wash
	self.washAt={side=L.px(w[3]),x=L.off.X+L.px(w[1])+L.aside,y=L.off.Y+L.mid(w[2])}
end
function P:dawn(t:number,_t1:number)
	local ease=Page.ease
	self.ground.BackgroundTransparency=1-P.VEIL*ease(t,0,.2)
	if self.blur then self.blur.Size=P.BLUR*ease(t,0,.24) end
	self.cut:come(ease(t,.02,.26))
end

-- ------------------------------------------------------------------ what is told
function Q:has(id:string):boolean local k=self.page.kits;return k==nil or k.state~="ready" or not MastersView.tablet(k,id).locked end
function Q:left():number local on=self.page.online;return math.ceil(math.max(0,(on and on.remaining or 0)-(os.clock()-(self.page.heard or 0)))) end
function Q:fill()
	local on=self.page.online
	if not on then return end
	-- (the first time: the one he came with)
	if self.at==nil then
		self.at=table.find(Masters.Kits,on.me or "") or 1;self.since,self.sent=os.clock(),on.me
		for _,q in self.heads do q.head:who({master=q.id}) end
	end
	self.rest=false
end
function Q:look(i:number)
	local on=self.page.online
	if not self.page.open or not on or on.ready or i==self.at or not self.heads[i] then return end
	self.at=i;self.since=os.clock();self.rest=false
	K.sound("brush")
end
function Q:move(x:number,y:number) if self.L and self.at then self:look(P.beside(self.at,x,y,self.L.M.heads[4])) end end
-- The server hears of the one he stays on, when he has him.
function Q:tells_()
	local id=self.heads[self.at].id
	if self.sent~=id and self:has(id) then self.sent=id;self.page.actions.pick(id) end
end
function Q:go()
	local on=self.page.online
	if not on or on.ready or not self.at then return end
	if not self:has(self.heads[self.at].id) then K.sound("wood") return end
	self:tells_()
	if self.page.actions.confirm()~=false then K.sound("cloth") end
end
function Q:leave()
	self.root.Visible=false;self.at=nil;self.finger=nil
	for _,b in {"him","before"} do if self[b] then pcall(function() self[b]:gone() end);self[b]=nil end end
	self.shown=nil
	for _,q in self.heads do q.head:who(nil) end
end

-- ------------------------------------------------------------------ places
-- (what a label measures is true a frame after it is written: everything is laid again then)
function Q:seal():string
	local t={self.at or 0,self:left()}
	for _,w in {self.redWord,self.says[1],self.says[2],self.leaves[1].word,self.leaves[2].word,self.leaves[1].more,self.leaves[2].more,self.redKey.text} do table.insert(t,math.floor(w.TextBounds.X)) end
	return table.concat(t,"|")
end
function Q:lay(L)
	self.L=L
	local M,px,size,put,mid=L.M,L.px,L.size,L.put,L.mid
	local on=self.page.online
	if not on or not self.at then return end
	local id=self.heads[self.at].id
	local has=self:has(id)
	-- (a place of the drawing, in the night)
	local function to(x,y) return L.right(x),mid(y) end
	local function fit(t,said,z,wide,k) if K.fit(t,said,z,wide,k) then self.again=true end end
	-- him, and what he says
	local aside=L.aside
	local h=M.him;self.stage.Size=UDim2.fromOffset(px(h[2]),px(h[2]));self.stageAt=Vector2.new(px(h[1]-h[2]/2)+aside,mid(h[3]))
	local s=M.says
	local rows=P.words(id)
	-- (right of Roblox's own buttons and of the way back, on a phone)
	local from=px(s[1])+aside
	if L.phone then from=math.max(from,px(M.disc[1]+M.disc[3])+L.push+px(8)) end
	local z=size(s[7])*(if #rows>1 then .8 else 1)
	z=math.max(z,K.LEAST.read)
	local widest=0
	for i,t in self.says do
		t.Visible=rows[i]~=nil
		if rows[i] then put(t,from+px(s[5]-s[1]),mid(s[6])+(i-(#rows+1)/2)*math.max(px(s[8]),z*1.12)+z*.36,z,rows[i]);widest=math.max(widest,t.TextBounds.X) end
	end
	-- (it stops at the blade)
	local most=self.page.cut.edge(mid(s[2]+s[4]/2))-from-px(6)
	self.stroke.Position=UDim2.fromOffset(from,mid(s[2]));self.stroke.Size=UDim2.fromOffset(math.min(most,math.max(px(s[3]),(widest+px(s[5]-s[1]))/.86)),px(s[4]))
	-- the eight
	local G=M.heads
	for i,q in self.heads do
		local col,row=(i-1)%G[4],(i-1)//G[4]
		local x,y=to(G[1]+col*G[3]-row*G[5],G[2]+row*G[6])
		local mine=i==self.at
		local side=px(if mine then G[8] else G[7])
		-- (chosen, the first of a phone's row is larger: beside the blade, not on it)
		x=math.max(x,self.page.cut.edge(y)+side/2-1)
		q.x=x
		q.head:place(x,y,side);q.head:tint(if mine then C.ivory else P.GREY)
		local k=M.lock
		q.locked=not self:has(q.id);q.dim=q.locked and not mine;q.lock.ImageColor3=if mine then C.ink else C.ivory
		q.lock.Visible=q.locked and k~=nil
		if k then local l=math.max(px(k[3]),K.LEAST.sign);q.lock.Size=UDim2.fromOffset(l,l);q.lock.Position=UDim2.fromOffset(x+px(k[1]+k[3]/2),y+px(k[2]+k[3]/2)) end
		-- (the one the other takes: the sign of the duels over his head, on a spot of night: it is read on the ivory too)
		q.foe.Visible=on.them==q.id;q.spot.Visible=q.foe.Visible
		local f=math.max(px(G[7]*.30),K.LEAST.sign);q.foe.Size=UDim2.fromOffset(f,f);q.foe.Position=UDim2.fromOffset(x+px(G[7]*.40),y-px(G[7]*.34));q.spot.Size=UDim2.fromOffset(f*1.35,f*1.35);q.spot.Position=q.foe.Position
		q.y,q.row=y,row
	end
	-- (each is pressed as far as halfway to the next)
	local tall,wide=math.max(px(G[8]),48),math.max(px(G[8]),44)
	for i,q in self.heads do
		local a,b=self.heads[i-1],self.heads[i+1]
		local from=if a and a.row==q.row then math.max(q.x-wide/2,(a.x+q.x)/2) else q.x-wide/2
		local to_=if b and b.row==q.row then math.min(q.x+wide/2,(b.x+q.x)/2) else math.min(q.x+wide/2,L.view.X)
		q.button.Size=UDim2.fromOffset(to_-from,tall);q.button.Position=UDim2.fromOffset(from,math.max(0,q.y-tall/2))
	end
	-- his name, cut: as large as it can be
	local N=M.name
	local title=I.spell(KitTexts.name(id)) or ""
	local cap=px(N[3])
	local key=title..math.floor(cap*10)
	if self.titled~=key then
		self.titled=key
		if self.title then self.title.gui:Destroy() end
		local Data=require(script.Parent.InkData)
		local _,wide=I.line(title,Data.at,Data.kern)
		self.title=I.word(self.root,math.min(cap,px(N[4])/math.max(wide,.01)),C.ivory,{Name="Name",ZIndex=6},P.CUT);self.title.set(title,true)
	end
	local nx,ny=to(N[1],N[2]);self.titleAt=Vector2.new(nx,ny+(cap-self.title.cap)/2)
	local l=M.line
	local lx,ly=to(l[1],l[2]);self.line.Position=UDim2.fromOffset(lx,ly);self.line.Size=UDim2.fromOffset(math.min(px(l[3]),self.title.width+px(12)),px(l[4]))
	local one,two,last=P.about(id)
	for i,t in self.tells do
		local a=M.about[i]
		local x,y=to(a[1],a[2])
		local room=L.view.X-x-px(if L.phone then 10 else 24)
		if L.phone then
			local function fits(q) return I.wide(q,if i==1 then "half" else "body")*K.LEAST.read*1.04<room end
			-- (no room for « With him: » under a small screen's name)
			if i==1 then one=if fits(one) then one else last
			else two=P.short((string.gsub(two,"^With him: (%l)",function(c) return string.char(string.byte(c)-32) end)),fits) end
		end
		fit(t,if i==1 then one else two,size(a[3]),room);put(t,x,y,t.TextSize)
	end
	-- his first two scrolls
	local V=M.leaf
	local list=P.first(id)
	for i,q in self.leaves do
		local e=list[i]
		q.box.Visible=e~=nil;q.word.Visible=e~=nil;q.more.Visible=false
		if e then
			local x,y=to(V[1]+(i-1)*V[3],V[2])
			local w=px(V[4])
			q.box.Position=UDim2.fromOffset(x,y);q.box.Size=UDim2.fromOffset(w,w)
			q.shade:lay(px(3),px(6),w,w);q.linen:lay(0,0,w,w)
			F.resign(q.sign,e.sign);local k=px(M.sign);q.sign.Size=UDim2.fromOffset(k,k);q.sign.Position=UDim2.fromOffset(w/2-k/2,w/2-k/2-px(4))
			-- (its name: in two rows where one is wider than its linen)
			local n=size(M.leafName[2])
			local two=if I.wide(e.name,"strong")*n>px(V[3]-6) then P.halves(e.name) else {e.name}
			q.more.Visible=two[2]~=nil
			for k_,t in {q.word,q.more} do if two[k_] then put(t,x+w/2-t.TextBounds.X/2,y+px(M.leafName[1])+(k_-1)*n*1.06-(#two-1)*n*.24,n,two[k_]) end end
		end
	end
	-- what he is made of
	local B=M.bars
	-- (a small screen's words are larger than its drawing's: the bars begin after the longest)
	local long=0;for _,q in P.OF do long=math.max(long,I.wide(q[1],"half")*size(B[4])) end
	local start=math.max(px(B[5]),long+3)
	for i,e in P.made(id) do
		local q=self.bars[i];local x,y=to(B[1],B[2]+(i-1)*B[3])
		put(q.word,x,y,size(B[4]));q.bar:lay(x+start,y+px(B[6]),px(B[5]+B[7])-start,px(B[8]));q.want=e[2]
	end
	-- the red: with him, or why not
	local R=M.go
	local rx,ry=to(R[1],R[2])
	z=size(R[5]);self.redWord.Text=if on.ready then "Ready" elseif has then "Fight like him" else "Not yours yet";self.redWord.TextSize=z
	local w,x,m=require(script.Parent.FightEnd).stroke(self.redWord.TextBounds.X,{right=rx+px(R[3]),w=px(R[3]),at=.46})
	self.red.Position=UDim2.fromOffset(x,ry);self.red.Size=UDim2.fromOffset(w,px(R[4]))
	put(self.redWord,m-self.redWord.TextBounds.X/2,ry+px(R[4])*.5+z*.36,z)
	self.can=has and not on.ready
	self.button.Active=self.can;self.button.Selectable=self.can or L.hand=="pad"
	local tall=math.max(px(R[4]),48);self.button.Position=UDim2.fromOffset(x,ry+px(R[4])/2-tall/2);self.button.Size=UDim2.fromOffset(w,tall)
	local free=x
	local keyed=M.key~=nil and L.hand~="touch" and self.can
	self.redKey.cap.Visible=keyed
	if keyed then
		self.redKey.z=math.max(px(M.key[3]),self.page.KEY);self.redKey.for_=nil;F.write(self.redKey,if L.hand=="pad" then Controls.face("A") else "Enter")
		free=x-px(R[1]-M.key[1])-self.redKey.cap.Size.X.Offset
		self.redKey.cap.Position=UDim2.fromOffset(free,ry+px(R[4])/2-self.redKey.z/2)
	end
	-- how long he has, who he faces
	local n=M.count
	local cx,cy=to(n[1],n[2]);put(self.count,cx,cy,size(n[3]),self:left().." s left")
	local a,b=P.facing(on)
	for i,t in self.others do local q=M.other[i];local ox,oy=to(q[1],q[2]);fit(t,if i==1 then a else b,size(q[3]),free-ox-px(if L.phone then 10 else 24));put(t,ox,oy,t.TextSize) end
	self.rest=false
end

-- ------------------------------------------------------------------ what moves
-- The one he looks at, in the guard he fights in; the one before stays until the new one has his clothes on.
function Q:stands(now:number)
	local id=self.heads[self.at].id
	if now-self.since>=P.PAUSE then
		self:tells_()
		if self.shown~=id then
			local model=Cast.master(id)
			if model and model:FindFirstChild("HumanoidRootPart") then
				self.shown=id
				if self.before then self.before:gone() end
				self.before=self.him;self.him=nil
				local ok,body=pcall(function() return require(script.Parent.FightBody).new(self.stage,model,{clip=id..".Idle",loop=true,moves={{"Guard",0}},at=0,z=3,room=P.ROOM,lens=function(m) local low,top=Cast.stature(m);return Cast.whole(low,top,P.TURN) end}) end)
				if ok and body then self.him,self.born=body,now elseif not ok then warn("[PickInk] "..tostring(body)) end
			end
		end
	end
	local still=self.page.still
	if self.him then self.him:show(if still then 1 else Page.ease(now-self.born,P.TIME.dress-.02,.12));self.him:pose(if still then 99 else now-self.born) end
	if self.before then
		if now-(self.born or 0)>P.TIME.dress+.04 then self.before:gone();self.before=nil else self.before:show(1) end
	end
end
function Q:step(t:number,dt:number)
	local page=self.page
	if not page.online or not self.at or not self.L or not self.title then return end
	-- (a line that did not fit is measured again)
	if self.again then self.again=false;page.laid=nil end
	local now=os.clock()
	local still=page.still
	local ease=Page.ease
	self:stands(now)
	for _,q in self.heads do q.head:step(now) end
	if self.rest then return end
	local s=if still then 99 else now-self.since
	local both=math.min(s,t)
	self.stage.Position=UDim2.fromOffset(self.stageAt.X-(1-ease(t,0,.24))*self.L.px(60),self.stageAt.Y)
	-- the brush passes behind him, from the left
	local w=page.washAt
	if w then
		local k=math.max(ease(both,0,P.TIME.swap),.01)
		page.wash.Position=UDim2.fromOffset(w.x,w.y);page.wash.Size=UDim2.fromOffset(w.side*k,w.side)
		page.wash.ImageRectOffset=Vector2.zero;page.wash.ImageRectSize=Vector2.new(P.CELL*k,P.CELL)
		page.wash.ImageTransparency=.1
	end
	local g=1-ease(both,.10,.16);self.stroke.ImageTransparency=1-.92*(1-g);for _,q in self.says do q.TextTransparency=g end
	for i,q in self.heads do
		local v=ease(t,.10+i*.02,.18)
		q.head:see(v,if q.dim then P.DIM else 1);q.lock.ImageTransparency=1-.9*v;q.foe.ImageTransparency=1-v;q.spot.ImageTransparency=1-v
	end
	self.title.gui.Position=UDim2.fromOffset(self.titleAt.X+(1-ease(both,0,.16))*self.L.px(24),self.titleAt.Y);self.title.gui.Visible=t>.05
	self.line.ImageTransparency=1-ease(both,.06,.14)
	for i,a in self.tells do a.TextTransparency=1-ease(both,.05+i*.03,.16) end
	for i,q in self.leaves do local v=ease(both,.10+i*.04,.16);q.shade:see(v*.9);q.linen:see(v);q.sign.ImageTransparency=1-v;q.word.TextTransparency=1-v;q.more.TextTransparency=1-v end
	local v=ease(t,.2,.2)
	for _,q in self.bars do
		K.spring(q.x,q.want or 0,if still then 0 else .3,dt)
		q.bar:set(math.clamp(q.x.x,0,1));q.bar:see(v);q.word.TextTransparency=1-v
	end
	self.count.TextTransparency=1-v
	for _,o in self.others do o.TextTransparency=1-v end
	self.red.ImageTransparency=1-v*(if self.can then 1 else .45);self.redWord.TextTransparency=1-v
	self.redKey.cap.BackgroundTransparency=1-v;self.redKey.text.TextTransparency=1-v
	-- (all of it has come: it is not written again until something is said)
	self.rest=both>=1.1
end
return P
