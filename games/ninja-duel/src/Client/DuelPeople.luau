-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/joueurs*.svg, ECRANS.md « Joueurs ») Players, a word of
-- the duels' page (Client/DuelPage): who is online now, in this village or in another, six at a time. « On reconnaît une tête
-- avant de lire un nom »: a head, a name, where they are; the one he looks at stands beside them. One thing to do: ask them for
-- a duel, or take it back while they have not answered.
-- Who is online comes from the lobby (Client/LobbyPanel, `actions.lobby`), every second; nobody moves under his eyes: those who
-- are shown keep their place while the page is open, whoever comes is after them, whoever leaves is dim until the page is opened
-- again. It sends what the page before sent. Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Ranked=require(Shared.Ranked)
local KitTexts=require(Shared.KitTexts)
local Text=require(Shared.Text)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Board=require(script.Parent.DuelBoard)
local Cast=require(script.Parent.PageCast)
local C=I.C
local P={}
P.__index=P

-- ------------------------------------------------------------------ the mock-ups' places
-- (the six from the left and from the top; the one he looks at, what he does from the right and from the foot)
P.WIDE={first={64,214},cell={500,168},disc=132,text={24,.48,28},name=23,state=17,wash={-18,8,510,124},
	bust={1014.8,86,606.5,560},cap={1096,598,52,7},sub={1100,690,20},rule={1100,720,18},go={1240,790,318,66,23},key={1230,810,28},
	quiet={sign={64,744,32},word={110,768,20},disc={334,740,40},on={386,768,19}},code={sign={470,744,32},word={516,768,20}},
	friend={title={1112,262,27},pad={1112,300,424,66,24},told={1114,404,19}}} -- (the shop's own linen, Client/ShopPurses)
P.PHONE={first={20,74},cell={268,80},disc=66,text={12,.48,19},name=15.5,state=13,wash={-8,4,273.4,62},
	bust={596.1,44,231.8,214},cap={598,238,28,4},sub={600,290,13.5},go={634,322,200,50,16},
	quiet={word={26,352,14.5}},code={word={330,352,14.5}},more={500,352,14.5},
	friend={title={590,108,17},pad={590,130,238,46,16},told={592,200,14}}}
P.N=6
P.WASH,P.GREY,P.PALE,P.DIM=Color3.fromHex("#4A66B8"),Color3.fromHex("#26315C"),Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF")
P.OUT=.55     -- how much of someone who cannot be asked is seen
P.GO=.62      -- (Client/DuelWall.GO) the share of the red a name may take
P.TIME={look=.2,heard=.8,said=5}

-- ------------------------------------------------------------------ pure
-- Where they are, and whether they can be asked now.
function P.state(e):(string,boolean)
	local free=not e.gone and not e.dnd and e.state~="duel" and e.state~="arriving"
	local where=if e.gone then "gone" elseif e.state=="arriving" then "just arriving" elseif e.dnd then "do not disturb" elseif e.state=="duel" then "in a duel" elseif e.state=="queue" then "looking for a duel"
		elseif e.state=="cup" then "in the tournament" elseif e.state=="training" then "fighting the computer" elseif e.here then "in your village" else "in another village"
	local t=(if e.friend and not e.gone then "friend, " else "")..where
	return Text.upper(string.sub(t,1,1))..string.sub(t,2),free
end
-- What is said of the one he looks at: {name, sub, rule, can, why, pending}
function P.about(e):any?
	if not e then return nil end
	local _,can=P.state(e)
	local style=e.fighter and F.named(KitTexts.name(e.fighter)) or nil
	if style and string.sub(style,1,4)=="The " then style="the "..string.sub(style,5) end
	local rank=e.rating and F.named(Ranked.rank(e.rating).name) or nil
	local sub=if (e.run or 0)>=2 then e.run.." wins in a row" elseif style then "fights like "..style else nil
	sub=if rank and sub then rank..", "..sub elseif rank then rank elseif sub then Text.upper(string.sub(sub,1,1))..string.sub(sub,2) else ""
	local why=if e.gone then "Gone" elseif e.state=="arriving" then "Just arriving" elseif e.dnd then "Not to be disturbed" elseif e.state=="duel" then "In a duel for now" else nil
	return {id=e.id,name=e.name,sub=sub,can=can and not e.pending,why=why,pending=e.pending==true and can,
		rule=if e.gone then "They have left the game" elseif e.state=="arriving" then "Ask them once they are in the village" elseif e.dnd then "They are not taking challenges" elseif e.state=="duel" then "Ask them when it is over" elseif e.pending then "Waiting for an answer"
			elseif e.here then "First to two rounds, in the nearest street" else "First to two rounds, you both travel to it"}
end
-- The face they make: their own, always the same; eyes shut for whoever wants peace, set for whoever fights.
P.MOODS={"joy","look","wink","smug","calm","wow"}
function P.mood(e):string return if e.dnd then "shut" elseif e.state=="duel" then "focus" else P.MOODS[math.abs(e.id)%#P.MOODS+1] end
-- Those who are shown keep their place: `was` (ids, as they stand), `now` (the server's list, friends first). Gives the list to
-- show, and `byId`; whoever is no longer online stays, `gone`.
function P.keep(was:{number}?,seen:{[number]:any},now:{any}):{any}
	local out,here={},{}
	for _,e in now do here[e.id]=e end
	for _,id in was or {} do
		local e=here[id]
		if e then table.insert(out,e);here[id]=nil elseif seen[id] then local g=table.clone(seen[id]);g.gone=true;table.insert(out,g) end
	end
	for _,e in now do if here[e.id] then table.insert(out,e) end end
	return out
end
-- Whom the page opens on: whoever has not answered him yet, else the first who can be asked.
function P.first(list:{any}):number?
	for _,e in list do local _,can=P.state(e);if can and e.pending then return e.id end end
	for _,e in list do local _,can=P.state(e);if can then return e.id end end
	return list[1] and list[1].id or nil
end
-- From one of them to the next: `n` of them, two a row, six at a time.
function P.step_(i:number,x:number,y:number,n:number):number
	local to=i+x+y*2
	if x~=0 and (i-1)//2~=(to-1)//2 then return i end
	if to>n and y>0 and (i-1)//2<(n-1)//2 then return n end
	return if to<1 or to>n then i else to
end

-- ------------------------------------------------------------------ making
function P.new(page)
	local root=K.make("Frame",page.root,{Name="DuelPeople",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Players",brush={"sp_map",.60,-.02,.9},cells={},bodies={},list={},seen={},from=0,pick=nil,other=nil},P)
	for i=1,P.N do
		local box=K.make("Frame",root,{Name="Player"..i,BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=3})
		local q={box=box,look={x=0,v=0},over={x=0,v=0}}
		q.wash=I.draw(box,"stroke",P.WASH,{Name="Wash",ImageTransparency=1,ZIndex=3});q.head=Cast.head(box,4)
		q.name=F.words(box,23,"strong",C.ivory,{Name="Name",ZIndex=8});q.state=F.words(box,17,"body",P.PALE,{Name="State",ZIndex=8})
		q.button=page:press("Player"..i.."_",function()
			if not q.id then return end
			if q.id==self.pick and self.L and self.L.hand=="pad" then self:go() else self:choose(q.id) end
		end,box)
		pcall(function()
			q.button.MouseEnter:Connect(function() q.hot=true;self.rest=false end);q.button.MouseLeave:Connect(function() q.hot=nil;self.rest=false end)
			q.button.SelectionGained:Connect(function() if q.id then self:choose(q.id) end end)
		end)
		self.cells[i]=q
	end
	-- nobody: in two lines, where the first would be
	self.none={F.words(root,23,"strong",C.ivory,{Name="Nobody",Text="Nobody else right now",ZIndex=6}),F.words(root,17,"body",P.PALE,{Name="Nobody_",Text="Look for a duel: the first player who does too is yours, wherever they are",ZIndex=6})}
	-- the one he looks at
	self.stage=K.make("Frame",root,{Name="Stage",BackgroundTransparency=1,ZIndex=3})
	self.cap=require(script.Parent.FightPoster).named(root,7)
	self.sub=F.words(root,20,"half",C.ivory,{Name="Sub",ZIndex=8});self.subHalo=F.halo(self.sub,2,C.night);self.rule=F.words(root,18,"body",P.PALE,{Name="Rule",ZIndex=8})
	self.go_=I.shape(root,"trait",C.red,{Name="Go",ZIndex=9});self.ink=I.draw(root,"stroke",P.GREY,{Name="Ink",ZIndex=9})
	self.goWord=F.words(root,23,"strong",Color3.new(1,1,1),{AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=10})
	self.goFull=F.words(root,23,"strong",C.ivory,{Name="GoFull",TextTransparency=1,ZIndex=1})
	self.goKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Ask",function() self:go() end,root)
	-- what he says of himself, and a friend
	self.quiet={sign=I.sign(root,"lock",10,C.ivory,{ZIndex=6}),word=F.words(root,20,"half",C.ivory,{Name="Quiet",ZIndex=6}),disc=I.draw(root,"disc",P.GREY,{Name="QuietDisc",ZIndex=6}),on=F.words(root,19,"half",P.PALE,{Name="QuietOn",ZIndex=6}),
		button=page:press("Quiet_",function() self:hush() end,root)}
	self.code={sign=I.sign(root,"players",10,C.ivory,{ZIndex=6}),word=F.words(root,20,"half",C.ivory,{Name="Code",ZIndex=6}),button=page:press("Code_",function() K.sound("cloth");self:type_(not self.typing) end,root)}
	-- (31/12, the DESIGN: « le lin où se tape le code de la boutique, le même ») a friend's code, in the place of whoever he looks at
	self.note,self.shade,self.linen,self.field=require(script.Parent.ShopPurses).typed(root,function() if self.typing then self:go() end end)
	self.asks=F.words(root,27,"strong",C.ivory,{Name="Asks",Text="A friend's code?",Visible=false,ZIndex=6});self.told=F.words(root,19,"half",P.PALE,{Name="Told",Visible=false,ZIndex=6})
	self.more=F.words(root,14.5,"half",C.ivory,{Name="More",Text="Six more",ZIndex=6});self.moreLine=I.shape(root,"ligne",P.PALE,{Name="MoreLine",ZIndex=6});self.moreButton=page:press("More_",function() self:second() end,root)
	return self
end
function P:lobby() local get=self.page.actions.lobby;return get and get() or nil end

-- ------------------------------------------------------------------ what is told
function P:fill(kits)
	self.kits=kits
	self.kit=Board.kitOf(kits)
	local lobby=self:lobby()
	-- (opened: whoever left is no longer kept, and the lobby is listened to)
	if not self.open then
		self.open=true;self.order=nil;self.from=0;self.pick=nil;self.said=nil;self.heard=nil;self.openedAt=os.clock()
		table.clear(self.seen)
		if lobby and lobby.listen then lobby:listen(function(kind,text) self:hear(kind,text) end) end
	end
	self:read()
end
-- What the lobby says, as it comes.
function P:hear(kind:string,text:string?)
	if not self.open then return end
	if kind=="going" then if self.page.actions.gone then self.page.actions.gone() end return end
	if kind=="list" then self.heard=true elseif kind=="said" or kind=="closed" then if text and kind=="said" then self:notice(text) end end
	self:read()
end
function P:read()
	local lobby=self:lobby()
	local now={}
	for _,e in lobby and lobby.players or {} do if type(e)=="table" and e.id and not (lobby.blocked and lobby.blocked[e.id]) then table.insert(now,e) end end
	self.list=P.keep(self.order,self.seen,now)
	self.order={};for i,e in self.list do self.order[i]=e.id;self.seen[e.id]=e end
	self.quietOn=lobby~=nil and lobby.dnd==true
	local n=#self.list
	if self.pick==nil or not self:entry(self.pick) then
		self.pick=P.first(self.list);self.since=os.clock()
		local _,i=self:entry(self.pick)
		if i then self.from=(i-1)//P.N*P.N end
	end
	self.other=if self.typing then (if self.kit then "Get a code for him" else nil) elseif n>P.N then "Six more" else nil
	local moved=false
	for i,q in self.cells do
		local e=self.list[self.from+i]
		if q.id~=(e and e.id) then
			q.id=e and e.id or nil;moved=true
			q.head:who(if e then {user=e.id} else nil);q.look.x=if e and e.id==self.pick then 1 else 0;q.look.v=0;q.at=os.clock()
		end
		q.e=e
		q.box.Visible=e~=nil
		if e then
			local where,can=P.state(e)
			q.can=can
			q.head:tint(if can then Cast.DISC else Cast.OFF);q.head.mood=P.mood(e)
			q.name.TextColor3=if can then C.ivory else P.DIM;q.state.TextColor3=if can then P.PALE else P.DIM
			q.said=where
		end
		q.button.Active=e~=nil;q.button.Selectable=e~=nil
	end
	self.about_=P.about((self:entry(self.pick)))
	if self.rest or moved then self.rest=false end
	self.page.laid=nil
end
function P:entry(id:number?):(any?,number?)
	for i,e in self.list do if e.id==id then return e,i end end
	return nil,nil
end
function P:choose(id:number)
	if self.typing and self:entry(id) then self:type_(false) end
	if id==self.pick or not self:entry(id) then return end
	self.pick=id;self.since=os.clock();self.said=nil
	K.sound("wood")
	self:read()
end
function P:move(x:number,y:number)
	if self.typing then return end
	local _,i=self:entry(self.pick)
	if not i then return end
	local to=P.step_(i,x,y,#self.list)
	if to==i then return end
	self.from=(to-1)//P.N*P.N
	self:choose(self.list[to].id)
end
-- A friend's code: the linen comes where the one he looked at stood, and goes. His own code, for him to send, is the other way.
function P:type_(on:boolean)
	if (self.typing==true)==on then return end
	self.typing=on
	self.said=nil
	if on then
		self.field.Text="";self.asked=nil
		if self.page.hand()~="pad" then pcall(function() self.field:CaptureFocus() end) end
	else pcall(function() self.field:ReleaseFocus(false) end) end
	if self.page.open and self.page.hand()=="pad" then pcall(function() game:GetService("GuiService").SelectedObject=if on then self.field else self.button end) end
	self.since=os.clock();self.rest=false
	if self.open then self:read() end
end
function P:back():boolean
	if not self.typing then return false end
	K.sound("paper");self:type_(false)
	return true
end
-- Six more: the next ones, then the first again.
function P:second()
	if self.typing then if self.kit and self.page.actions.send then K.sound("brush");self.page.actions.send({"Host",{player=self.kit}}) end return end
	local n=#self.list
	if n<=P.N then return end
	self.from=if self.from+P.N>=n then 0 else self.from+P.N
	self.pick=self.list[self.from+1].id;self.since=os.clock();self.said=nil
	K.sound("paper")
	self:read()
end
-- The red: asks for a duel; asks for whoever looks for one, when there is nobody; takes back what waits for an answer.
function P:go()
	if self.typing then
		local text=(string.gsub(self.field.Text,"%s+",""))
		if text=="" or not self.kit then K.sound("wood") return end
		if self.asked and os.clock()-self.asked<1 then return end -- (the server hears one a second)
		self.asked=os.clock();self.said=nil
		K.sound("brush")
		if self.page.actions.send then self.page.actions.send({"Join",{player=self.kit,code=text}}) end
		return
	end
	local a,lobby=self.about_,self:lobby()
	if not a then
		if self.alone and self.kit and self.page.actions.send then self.page.actions.send({"Queue",{player=self.kit}}) end
		return
	end
	if not lobby then return end
	if a.pending then if lobby.sentId then lobby:send({op="cancel",id=lobby.sentId}) end return end
	if not a.can or not self.kit then K.sound("wood") return end
	K.sound("brush")
	lobby:send({op="challenge",to=a.id,fighter=lobby.ui and lobby.ui.player or self.kit})
end
function P:hush()
	local lobby=self:lobby()
	if lobby then K.sound("wood");lobby:send({op="dnd",on=not self.quietOn}) end
end
-- What the server answers, under their name, for a while.
function P:notice(text:string)
	self.said=F.plain(text);self.saidAt=os.clock();self.rest=false;self.page.laid=nil
end
function P:leave()
	self.root.Visible=false
	if not self.open then return end
	self.open=false
	self:type_(false)
	local lobby=self:lobby()
	if lobby and lobby.listen then lobby:listen(nil) end
	for _,q in self.cells do q.head:who(nil);q.id=nil end
	for _,q in self.bodies do if q.body then pcall(function() q.body:gone() end) end;q.holder:Destroy() end
	table.clear(self.bodies)
end

-- ------------------------------------------------------------------ places
function P:lay(L)
	local M=if L.phone then P.PHONE else P.WIDE
	local px,size,put,right,low=L.px,L.size,L.put,L.right,L.low
	self.L,self.M=L,M
	-- (a word is written whole first, and fitted on the next frame)
	local function fit(t,said,z,wide) if K.fit(t,said,z,wide) then self.again=true end end
	-- the six: on a wider window the two columns stand further apart, never past whoever he looks at
	local cw,ch=px(M.cell[1]),px(M.cell[2])
	if not L.phone then cw+=math.clamp((right(M.bust[1])-px(M.first[1])-2*cw)/2,0,cw*.22) end
	local q_=px(M.disc)
	local tx=q_+px(M.text[1])
	local room=cw-tx-px(if L.phone then 6 else 20)
	for i,q in self.cells do
		q.box.Position=UDim2.fromOffset(px(M.first[1])+(i-1)%2*cw,px(M.first[2])+(i-1)//2*ch);q.box.Size=UDim2.fromOffset(cw,ch)
		q.head:place(q_/2,q_/2,q_)
		if q.e then
			local base=q_*M.text[2]
			fit(q.name,q.e.name,size(M.name),room);put(q.name,tx,base,q.name.TextSize)
			fit(q.state,q.said,size(M.state),room);put(q.state,tx,base+math.max(px(M.text[3]),size(M.state)*1.02),q.state.TextSize)
		end
		-- (as wide as what separates it from the next: a finger finds it anywhere on the line)
		q.button.Position=UDim2.fromOffset(-px(8),-px(4));q.button.Size=UDim2.fromOffset(cw-px(4),math.max(ch-px(8),q_+px(8)))
	end
	-- nobody
	local a=self.about_
	self.alone=a==nil and (self.heard==true or os.clock()-(self.openedAt or 0)>P.TIME.heard)
	for i,t in self.none do t.Visible=self.alone end
	if self.alone then
		put(self.none[1],px(M.first[1]),px(M.first[2])+q_*M.text[2],size(M.name))
		put(self.none[2],px(M.first[1]),px(M.first[2])+q_*M.text[2]+px(M.text[3]+4),size(M.state),if L.phone then "The first player who looks for a duel too is yours" else "Look for a duel: the first player who does too is yours, wherever they are")
	end
	-- the one he looks at
	local b=M.bust
	local air=b[3]*P.AIR
	self.stageAt=Vector2.new(right(b[1]-air),low(b[2]));self.stage.Position=UDim2.fromOffset(self.stageAt.X,self.stageAt.Y);self.stage.Size=UDim2.fromOffset(px(b[3]+2*air),px(b[4]))
	local typing=self.typing==true
	self.cap.gui.Visible=a~=nil and not typing;self.sub.Visible=a~=nil and not typing;self.rule.Visible=a~=nil and M.rule~=nil and not typing
	self.stage.Visible=not typing
	self.note.Visible=typing;self.asks.Visible=typing;self.told.Visible=typing and self.said~=nil
	if typing then
		local N=M.friend
		local function mid(y) return L.view.Y/2+px(y-L.M.h/2) end
		put(self.asks,right(N.title[1]),mid(N.title[2]),size(N.title[3]))
		local wide,tall=require(script.Parent.ShopPurses).layTyped(self.note,self.shade,self.linen,self.field,L,{right(N.pad[1]),mid(N.pad[2])},N.pad)
		if self.said then fit(self.told,self.said,size(N.told[3]),wide);put(self.told,right(N.told[1]),mid(N.pad[2])+tall+px(N.told[2]-N.pad[2]-N.pad[4]),self.told.TextSize) end
	elseif a then
		local c=M.cap
		self.cap.set(a.name,px(c[3]),px(c[4]),C.night,L.view.X-right(c[1])-px(if L.phone then 12 else 44))
		local got=self.cap.cap or px(c[3])
		self.capAt=Vector2.new(right(c[1]),low(c[2])+(px(c[3])-got));self.cap.gui.Position=UDim2.fromOffset(self.capAt.X,self.capAt.Y)
		-- (what the server answered takes the place of the rule, or on a phone of who they are; so does what they are busy with)
		local wide=L.view.X-right(M.sub[1])-px(20)
		local under=self.said or (if M.rule then nil elseif a.pending then a.rule else nil) or (if M.rule then a.sub else a.why or a.sub)
		if M.rule then
			fit(self.sub,a.sub,size(M.sub[3]),wide);put(self.sub,right(M.sub[1]),low(M.sub[2]),self.sub.TextSize)
			fit(self.rule,self.said or a.rule,size(M.rule[3]),wide);put(self.rule,right(M.rule[1]),low(M.rule[2]),self.rule.TextSize)
		else fit(self.sub,under,size(M.sub[3]),wide);put(self.sub,right(M.sub[1]),low(M.sub[2]),self.sub.TextSize) end
	end
	-- the one thing to do
	local E=require(script.Parent.FightEnd)
	local G=M.go
	local gz=size(G[5])
	local pending=a~=nil and a.pending and not typing
	self.can=self.kit~=nil and (if typing then true elseif a then a.can or pending else self.alone)
	self.goFull.Text=if a then "Challenge "..a.name else "";self.goFull.TextSize=gz
	local named=self.goFull.TextBounds.X<=px(G[3])*P.GO+1
	local shown=typing or a~=nil or self.alone
	self.goWord.Text=if not self.kit then "Choose your inspiration first" elseif typing then "Join him" elseif not a then "Look for a duel" elseif pending then "Take it back" elseif not a.can then a.why or "Not now" elseif named then self.goFull.Text else "Challenge";self.goWord.TextSize=gz
	local w,x,mid=E.stroke(self.goWord.TextBounds.X,{right=right(G[1]+G[3]),w=px(G[3]),at=.455})
	self.go_.Visible=shown and not pending;self.ink.Visible=pending
	self.go_.Position=UDim2.fromOffset(x,low(G[2]));self.go_.Size=UDim2.fromOffset(w,px(G[4]))
	self.ink.Position=UDim2.fromOffset(x-px(8),low(G[2])-px(6));self.ink.Size=UDim2.fromOffset(w*.96+px(10),px(G[4]+10))
	self.goWord.Visible=shown;self.goWord.Size=UDim2.fromOffset(w,gz);self.goWord.Position=UDim2.fromOffset(mid,low(G[2]+G[4]*.63)-gz*F.BASE/F.EM)
	local tall=math.max(px(G[4]),48)
	self.button.Position=UDim2.fromOffset(x,low(G[2]+G[4]/2)-tall/2);self.button.Size=UDim2.fromOffset(w,tall);self.button.Active=self.can
	self.goKey.cap.Visible=M.key~=nil and L.hand~="touch" and self.can and shown
	if self.goKey.cap.Visible then
		self.goKey.z=px(M.key[3]);self.goKey.for_=nil;F.write(self.goKey,if L.hand=="pad" then Controls.padText(Controls.PadLabel.Jump) else "Enter")
		self.goKey.cap.Position=UDim2.fromOffset(x-px(G[1]-M.key[1])-self.goKey.cap.Size.X.Offset,low(M.key[2]))
	end
	-- what he says of himself; a friend's code; on a phone, the next six
	local function line(q,m,words,on:string?)
		q.sign.Visible=m.sign~=nil
		if m.sign then q.sign.Position=UDim2.fromOffset(px(m.sign[1]),low(m.sign[2]));q.sign.Size=UDim2.fromOffset(px(m.sign[3]),px(m.sign[3])) end
		put(q.word,px(m.word[1]),low(m.word[2]),size(m.word[3]),words)
		local from=if m.sign then px(m.sign[1]) else px(m.word[1])
		local to=px(m.word[1])+q.word.TextBounds.X
		if q.disc then
			q.disc.Visible=m.disc~=nil;q.on.Visible=m.disc~=nil
			if m.disc then
				local dx=math.max(px(m.disc[1]),to+px(24))
				q.disc.Position=UDim2.fromOffset(dx,low(m.disc[2]));q.disc.Size=UDim2.fromOffset(px(m.disc[3]),px(m.disc[3]))
				put(q.on,dx+px(m.on[1]-m.disc[1]),low(m.on[2]),size(m.on[3]),on);to=dx+px(m.on[1]-m.disc[1])+q.on.TextBounds.X
			end
		end
		q.button.Position=UDim2.fromOffset(from-px(8),low(m.word[2])-size(m.word[3])*.36-24);q.button.Size=UDim2.fromOffset(to-from+px(16),48)
		return to
	end
	local off=if self.quietOn then "on" else "off"
	line(self.quiet,M.quiet,if M.quiet.disc then "Do not disturb me" else "Do not disturb me, "..off,off)
	self.quiet.disc.ImageColor3=if self.quietOn then C.ivory else P.GREY;self.quiet.on.TextColor3=if self.quietOn then C.ivory else P.PALE
	line(self.code,M.code,if L.phone then "Play with a code" else "Play a friend with a code")
	local more=M.more~=nil and self.other~=nil
	self.more.Visible=more;self.moreLine.Visible=more;self.moreButton.Visible=more
	if more then
		local m=M.more
		put(self.more,px(m[1]),low(m[2]),size(m[3]),if typing then "Get a code" else "Six more")
		self.moreLine.Position=UDim2.fromOffset(px(m[1])-2,low(m[2])+px(3));self.moreLine.Size=UDim2.fromOffset(self.more.TextBounds.X+4,math.max(3,px(4)))
		self.moreButton.Position=UDim2.fromOffset(px(m[1])-px(14),low(m[2])-size(m[3])*.36-24);self.moreButton.Size=UDim2.fromOffset(self.more.TextBounds.X+px(28),48)
	end
	self.told_=self:seal();self.rest=false
end
-- What is written takes its true width a frame late: laid again then.
function P:seal():string
	local t={math.floor(self.goFull.TextBounds.X),math.floor(self.goWord.TextBounds.X),math.floor(self.sub.TextBounds.X),math.floor(self.rule.TextBounds.X),math.floor(self.quiet.word.TextBounds.X),math.floor(self.quiet.on.TextBounds.X),math.floor(self.more.TextBounds.X),tostring(self.alone)}
	for _,q in self.cells do if q.e then table.insert(t,math.floor(q.name.TextBounds.X));table.insert(t,math.floor(q.state.TextBounds.X)) end end
	return table.concat(t,"|")
end

-- ------------------------------------------------------------------ what moves
P.PART,P.AIR,P.FOOT,P.TURN=.72,.18,.86,-13 -- (Client/DuelWall's: his height that is seen, the air beside him, where he goes out, the lens)
P.REST=.9 -- s after which nothing comes any more
function P:step(t:number,dt:number)
	local L,M=self.L,self.M
	if not L then return end
	local now=os.clock()
	if self.said and now-(self.saidAt or 0)>P.TIME.said then self.said=nil;self.page.laid=nil end
	if not self.alone and self.about_==nil and now-(self.openedAt or 0)>P.TIME.heard then self.page.laid=nil end
	if self.again or self:seal()~=self.told_ then self.again=nil;self.page.laid=nil end
	if self.rest then
		for _,q in self.cells do if q.id then q.head:step(now) end end
		self:play(99,now)
		return
	end
	local ease=self.page.ease
	local still=self.page.still
	local moving=false
	local since=if still then 99 else now-(self.since or 0)
	local s=math.min(since,t)
	local u=L.px(1)
	for i,q in self.cells do
		if q.id then
			local on=q.id==self.pick
			if K.spring(q.look,if on then 1 else 0,if still then 0 else P.TIME.look,dt) then moving=true end
			if K.spring(q.over,if q.hot and not on then 1 else 0,if still then 0 else .14,dt) then moving=true end
			local late=if still then 99 else math.min(t,now-(q.at or 0)+.1)
			if late<P.REST then moving=true end
			local come=ease(late,.05+(i-1)*.04,.22)
			local read=ease(late,.12+(i-1)*.04,.2)*(if q.can then 1 else .8)
			q.head:see(come,if q.can then 1 else P.OUT);q.head:ringed(q.look.x*come)
			local w=M.wash
			local k=math.max(q.look.x,.35*q.over.x)
			q.wash.Position=UDim2.fromOffset(w[1]*u,w[2]*u);q.wash.Size=UDim2.fromOffset(math.min(w[3]*u,q.box.Size.X.Offset+20*u)*(.3+.7*q.look.x),w[4]*u);q.wash.ImageTransparency=1-.6*k*come
			q.name.TextTransparency=1-read;q.state.TextTransparency=1-read
			q.head:step(now)
		end
	end
	local come=ease(t,.12,.22)
	for _,w in self.none do w.TextTransparency=1-come end
	local a=if self.typing then nil else self.about_
	if a then
		self.cap.gui.Position=UDim2.fromOffset(self.capAt.X+(1-ease(s,0,.16))*24*u,self.capAt.Y);self.cap.gui.Visible=s>.02
		local late=1-ease(s,.12,.18)
		self.sub.TextTransparency=late;self.subHalo.Transparency=late;self.rule.TextTransparency=late
	end
	self:play(s,now)
	local go=ease(t,.24,.2)
	self.go_.ImageTransparency=1-go*(if self.can then 1 else .5);self.ink.ImageTransparency=1-.97*go;self.goWord.TextTransparency=1-go
	self.goKey.cap.BackgroundTransparency=1-go;self.goKey.text.TextTransparency=1-go
	local foot=ease(t,.28,.2)
	for _,q in {self.quiet,self.code} do q.word.TextTransparency=1-foot;q.sign.ImageTransparency=1-foot end
	self.quiet.disc.ImageTransparency=1-foot;self.quiet.on.TextTransparency=1-foot
	self.more.TextTransparency=1-foot;self.moreLine.ImageTransparency=1-.6*foot
	self.rest=not moving and t>P.REST and s>P.REST and (a~=nil or self.alone or self.typing==true)
end
-- Their body, beside the six: the one they walk in when they are here, the one they have on Roblox when they are not; his own
-- when there is nobody. Made the first time he looks at them, kept while the page is open.
function P:play(s:number,now:number)
	local a=self.about_
	local key=if self.typing then nil elseif a then a.id elseif self.alone then "me" else nil
	for k,q in self.bodies do if k~=key and q.holder.Visible then q.holder.Visible=false end end
	if not key then return end
	local q=self.bodies[key]
	if not q then
		-- (who he only passes by is not made)
		if s<.12 then return end
		local model=if key=="me" then (game:GetService("Players").LocalPlayer or {}).Character else Cast.player(key,self.stage) or (if key>0 then Cast.guest(key) else nil)
		if not model or not model:FindFirstChild("Head") then return end
		q={holder=K.make("Frame",self.stage,{Name="Body_"..tostring(key),BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1}),since=now}
		self.bodies[key]=q
		local ok,body=pcall(function() return require(script.Parent.FightBody).new(q.holder,model,{moves=Cast.moves(nil),face=if key=="me" then "smug" else P.mood(self:entry(key)::any),turn=P.TURN,z=2,bust=P.PART,foot=P.FOOT}) end)
		if not ok then warn("[DuelPeople] "..tostring(body)) end
		q.body=ok and body or false
	end
	if not q.holder.Visible then q.holder.Visible=true;q.since=now;q.seen=nil end
	if q.body then
		local k=self.page.ease(math.min(s,now-q.since),0,.22)
		if q.seen~=k then
			q.seen=k;q.body:show(k)
			self.stage.Position=UDim2.fromOffset(self.stageAt.X+(1-k)*self.L.px(40),self.stageAt.Y)
		end
		q.body:pose(now-q.since)
	end
end
return P
