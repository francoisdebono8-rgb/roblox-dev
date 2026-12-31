-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/boutique*.svg; ECRANS.md « Boutique en Robux ») « Trois
-- bourses de plus en plus lourdes, et à côté ce que jouer rapporte. » The one he looks at is in the light, its sum is cut; the red
-- gets it. The passes hang the same way, with what they bring beside them. A part of Client/ShopInk.
-- A code of ours is typed there too: it takes the place of what stands beside, until it is answered.
--   part:fill(kits), :lay(L), :step(t,dt), :go(), :second(), :move(x,y), :stands(), :back() -> true when it closed something,
--   :answered({text, ok}), :leave(), .button, .other
-- Presentation only: a price is Roblox's (Client/RobuxPrice), the server prompts, Roblox asks.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Ranked=require(Shared.Ranked)
local Config=require(Shared.Config)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Pan=require(script.Parent.InkPan)
local Price=require(script.Parent.RobuxPrice)
local Wall=require(script.Parent.MarketWall)
local C=I.C
local P={}
P.__index=P
-- ------------------------------------------------------------------ the mock-ups' places
--   at     each linen: x, y, w, h, how much it leans; sum: how far from its foot, a capital; price: how far from its foot, size
--   title  x, baseline, size; rows: x, the first one's top, the step, a sign, where the words stand from it (x, y), size, the
--          number's right end, its size; says: x, baseline, size; go: x, y, w, h, size; key: right end, y, side
--   code   the linen he types on: x, y, w, h, size; its line: x, baseline, size; ask: on a phone, « I have a code », after what is said
P.WIDE={Ryo={{96,236,286,420,-1.4},{426,214,286,462,.8},{756,192,286,506,-1}},VIP={{261,214,286,462,-1.2},{591,192,286,506,1}},Mine={{426,214,286,462,-1}},sum={142,38},price={40,21},
	title={1112,262,27},rows={1112,306,62,32,48,24,20,1536,21},says={{436,776,18},{436,804,18}},go={1240,790,318,66,23},key={1230,810,28},code={1112,300,424,66,24,1114,404,19}}
P.PHONE={Ryo={{28,98,166,206,-1.4},{212,88,166,226,.8},{396,78,166,246,-1}},VIP={{96,88,166,226,-1.2},{304,78,166,246,1}},Mine={{212,88,166,226,-1}},sum={72,20},price={20,14.5},
	title={590,108,17},rows={590,124,42,21,30,16,14,828,15},says={{28,350,13.5}},go={634,322,198,50,16},code={590,130,238,46,16,592,200,14},ask={300,350,14.5}}
P.HEAVY={.62,.80,1}      -- how large the coins are on each
P.DARK,P.WASH,P.PALE,P.SHADE=Color3.fromHex("#D9CFBB"),Color3.fromHex("#A9BBE8"),Color3.fromHex("#C9D3F0"),Color3.fromHex("#0B0F1E")
P.TIME={light=.16,turn=.18}
P.REST=1.1

-- ------------------------------------------------------------------ pure
-- What hangs under this word: {id, sum (cut), picture, wash, words (its price), red, act, title, rows={{sign, words, number}}, says}.
local ASKS={"The price is the one of the game's Roblox page","Roblox asks you to confirm. Nothing is paid before that",small="Roblox asks you to confirm"}
local NOT={"Nothing is sold here yet. Win duels: that is how Ryō are made","",small="Win duels to earn Ryō"}
local MINE={"Win duels: that is how Ryō are made. They pay for your looks,","your weapons and your auras at the market",small="Win duels to earn Ryō"}
P.EARN="Playing pays too"
function P.earned(kits):{any}
	local out={{"strike","A duel won",Shop.duelRyo({won=true})},{"here","The first win of the day",Shop.duelRyo({won=true,firstWinToday=true})},{"trophy","The tournament",Shop.Ryo.Champion}}
	local at=1
	local r=kits and kits.ranked and kits.ranked.rank
	for i,q in Ranked.Ranks do if r and (r.id==q.id or r.index==i) then at=i end end
	local next_=Ranked.Ranks[at+1]
	table.insert(out,if next_ then {"way","The next rank",next_.ryo} else {"eye","The Ōtsutsuki, once a week",Shop.Ryo.Host})
	return out
end
function P.hung(tab:string,kits):{any}
	local amount=require(script.Parent.MarketInk).amount
	local out={}
	local unsold=Config.Shop and Config.Shop.Unsold
	if tab=="Ryo" then
		for i,pack in Config.Shop and Config.Shop.RyoPacks or {} do
			if not Shop.shown(pack.product,false,unsold) then continue end
			local on=(pack.product or 0)>0
			local n=amount(pack.amount)
			out[#out+1]={id="Ryo"..i,sum=n,picture="shop",wash="sp_shop",heavy=P.HEAVY[i] or 1,words=if on then Price.words(pack.product) else "Not on sale yet",red=if on then "Get "..n.." Ryō" else nil,act={"BuyRobux",{product=pack.product}},
				title=P.EARN,rows=P.earned(kits),says=if on then ASKS else NOT}
		end
		-- (31/12: nothing is sold for Robux yet) his own purse, and what fills it
		if #out==0 then out[1]={id="Mine",sum=amount(kits and kits.ryo or 0),picture="shop",wash="sp_shop",heavy=.80,words="In your purse",title=P.EARN,rows=P.earned(kits),says=MINE} end
		return out
	end
	for _,q in {{"MasteryPass","2X XP","techniques","Get twice the XP",kits and kits.boost,{{"way","Levels come twice as fast"},{"talk","The next master too"},{"techniques","Twice the points for your techniques"}},"For good, in every duel"},
		{"VIP","VIP","dressing","Become VIP",kits and kits.vip,{{"trophy","A golden name, here and in duels"},{"dressing","The VIP cape, worn in Konoha"},{"pin","The VIP tag over your head"}},"What it brings you"}} do
		local id=if q[1]=="MasteryPass" then (Config.Progression and Config.Progression.MasteryPass) else (Config.Shop and Config.Shop.Passes or {})[q[1]]
		local on=type(id)=="number" and id>0
		local has=q[5]==true
		if not Shop.shown(id,has,unsold) then continue end
		table.insert(out,{id=q[1],sum=q[2],picture=q[3],wash="sp_"..q[3],heavy=.86,words=if has then "Yours" elseif on then Price.words(id,true) else "Not on sale yet",red=if on and not has then q[4] else nil,act={"BuyPass",{pass=q[1]}},
			title=q[7],rows=q[6],says=if has then {"Yours for good. It never wins a duel for you","",small="Yours for good"} elseif on then ASKS else {"Not sold yet. It will never win a duel for you","",small="Not sold yet"}})
	end
	return out
end

-- ------------------------------------------------------------------ making
function P.new(page)
	local root=K.make("Frame",page.root,{Name="ShopPurses",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Purses",hung={},at=2,came=-9,typing=false,open=false,line={x=0,v=0}},P)
	self.title=F.words(root,27,"strong",C.ivory,{Name="Title",ZIndex=6})
	self.rows={}
	for i=1,4 do self.rows[i]={sign=I.sign(root,"strike",10,C.ivory,{ZIndex=6}),word=F.words(root,20,"half",C.ivory,{Name="Row"..i,ZIndex=6}),sum=F.words(root,21,"strong",C.ivory,{Name="Sum"..i,ZIndex=6})} end
	self.says={F.words(root,18,"body",P.PALE,{Name="Says1",ZIndex=6}),F.words(root,18,"body",P.PALE,{Name="Says2",ZIndex=6})}
	self.red=I.shape(root,"trait",C.red,{Name="Go",ZIndex=8});self.redWord=F.words(root,23,"strong",Color3.new(1,1,1),{Name="GoWord",ZIndex=9});self.redKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Go",function() self:go() end,root)
	-- (on a phone the second way is a word at the foot, after what is said)
	self.ask=F.words(root,14.5,"half",P.PALE,{Name="Ask",Text="I have a code",ZIndex=6});self.askButton=page:press("Ask",function() self:second() end,root)
	-- what he types on
	self.note,self.shade,self.linen,self.field=P.typed(root,function() if self.typing then self:go() end end)
	self.told=F.words(root,19,"half",C.ivory,{Name="Told",ZIndex=6})
	return self
end
-- The linen he types on, and its field (a friend's code is typed on the same one: Client/DuelPeople). `enter`: he has pressed it.
function P.typed(root,enter)
	local note=K.make("Frame",root,{Name="Note",BackgroundTransparency=1,Size=UDim2.fromOffset(10,10),Visible=false,ZIndex=6})
	local shade,linen=Pan.new(note,P.SHADE,6),Pan.new(note,C.linen,7)
	local field=K.make("TextBox",note,{Name="Field",BackgroundTransparency=1,Text="",PlaceholderText="Type it here",PlaceholderColor3=C.soft,TextColor3=C.ink,FontFace=I.FONT.strong,TextSize=24,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=9})
	pcall(function() field.FocusLost:Connect(function(entered) if entered then enter() end end) end)
	return note,shade,linen,field
end
-- `at`: {x, y} px; N: {…, w, h, size} (a mock-up's).
function P.layTyped(note,shade,linen,field,L,at:{number},N:any)
	local px=L.px
	local w,h=px(N[3]),math.max(px(N[4]),44)
	note.Position=UDim2.fromOffset(at[1],at[2]);note.Size=UDim2.fromOffset(w,h)
	shade:lay(px(4),px(6),w,h);linen:lay(0,0,w,h)
	field.TextSize=L.size(N[5]);field.Position=UDim2.fromOffset(px(18),0);field.Size=UDim2.fromOffset(w-px(36),h-px(6))
	return w,h
end
function P:linenOf(i:number)
	local q=self.hung[i]
	if q then return q end
	local box=K.make("Frame",self.root,{Name="Purse"..i,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),ZIndex=3})
	q={box=box,lit={x=0,v=0},shade=Pan.new(box,P.SHADE,1,"tall"),linen=Pan.new(box,P.DARK,2,"tall"),wash=I.draw(box,"sp_shop",P.WASH,{Name="Wash",ZIndex=3}),coins=I.draw(box,"shop",nil,{Name="Drawn",ZIndex=4}),price=F.words(box,21,"strong",C.soft,{Name="Price",ZIndex=5})}
	q.button=self.page:press("Purse"..i.."_",function() self:take(i) end,self.root)
	pcall(function() q.button.SelectionGained:Connect(function() self:take(i) end) end)
	self.hung[i]=q
	return q
end

-- ------------------------------------------------------------------ what is told
function P:fill(kits)
	self.kits=kits
	local page=self.page
	local fresh=not self.open or self.word~=page.tab
	if fresh then self.open=true;self.word=page.tab;self.at=2;self.came=os.clock();self:type_(false) end
	self.list=P.hung(page.tab,kits)
	self.at=math.clamp(self.at,1,math.max(1,#self.list))
	for i,item in self.list do
		local q=self:linenOf(i)
		if q.id~=item.id then q.id=item.id;I.show(q.wash,item.wash);I.show(q.coins,item.picture);q.cutFor=nil end
	end
	self:tell()
end
function P:tell()
	self.item=self.list[self.at]
	self.other=if self.page.tab=="Ryo" and not self.typing then "I have a code" else nil
	self.since=os.clock();self.rest=false;self.page.laid=nil
end
function P:take(i:number)
	if self.typing or i==self.at or not self.list[i] then return end
	self.at=i;K.sound("paper");self:tell()
end
function P:move(x:number,_y:number) if x~=0 then self:take(math.clamp(self.at+x,1,#self.list)) end end

-- ------------------------------------------------------------------ what he does
function P:go()
	if self.typing then
		local text=(string.gsub(string.gsub(self.field.Text,"^%s+",""),"%s+$",""))
		if text=="" then K.sound("wood") return end
		if self.sent and os.clock()-self.sent<2.1 then return end -- (the server hears one every 2 s)
		self.sent=os.clock();self.heard=nil
		K.sound("brush")
		self.page.actions.send("RedeemCode",{code=text});self.rest=false;self.page.laid=nil
		return
	end
	local item=self.item
	if not item or not item.red then K.sound("wood") return end
	K.sound("brush")
	self.page.actions.send(item.act[1],item.act[2])
end
-- A code of ours.
function P:second() if not self.typing then K.sound("cloth");self:type_(true) end end
function P:type_(on:boolean)
	if self.typing==on then return end
	self.typing=on
	if on then
		self.field.Text="";self.heard=nil;self.sent=nil
		if self.page.hand()~="pad" then pcall(function() self.field:CaptureFocus() end) end
	else pcall(function() self.field:ReleaseFocus(false) end) end
	if self.page.open and self.page.hand()=="pad" then pcall(function() game:GetService("GuiService").SelectedObject=if on then self.field else self:stands() end) end
	if self.list then self:tell() end
end
-- The server has read it: {text, ok}.
function P:answered(said)
	if not self.typing or not said then return end
	self.heard={ok=said.ok==true,words=require(script.Parent.Say).read(said.text or "").phrase}
	K.sound(if self.heard.ok then "tie" else "wood")
	if self.heard.ok then self.field.Text="" end
	self.rest=false;self.page.laid=nil
end
function P:back():boolean
	if not self.typing then return false end
	K.sound("paper");self:type_(false)
	return true
end
function P:stands() local q=self.hung[self.at];return if self.typing then self.field elseif self.item and self.item.red then self.button else q and q.button or self.button end
function P:leave() self:type_(false);self.root.Visible=false;self.open=false end

-- ------------------------------------------------------------------ places
function P:measured():string
	local t={math.floor(self.redWord.TextBounds.X),math.floor(self.ask.TextBounds.X),math.floor(self.told.TextBounds.X)}
	for i=1,4 do table.insert(t,math.floor(self.rows[i].sum.TextBounds.X)) end
	for _,q in self.hung do table.insert(t,math.floor(q.price.TextBounds.X)) end
	return table.concat(t,"|")
end
function P:lay(L)
	local M=if L.phone then P.PHONE else P.WIDE
	self.L,self.M=L,M
	local px,size,put=L.px,L.size,L.put
	local item,typing=self.item,self.typing
	-- (a wider window: the purses in the middle of what is left to them, what stands beside at the right)
	local spare=math.max(0,L.view.X-px(L.M.w))
	local function mid(y) return L.view.Y/2+px(y-L.M.h/2) end
	local places=if self.list[1] and self.list[1].id=="Mine" then M.Mine else M[self.page.tab] or M.Ryo
	self.homes={}
	for i,q in self.hung do
		local on=self.list[i]~=nil and places[i]~=nil
		q.box.Visible=on;q.button.Visible=on and not typing
		if not on then continue end
		local a,it=places[i],self.list[i]
		local r=Wall.hang(table.unpack(a))
		local w,h=px(a[3]),px(a[4])
		q.box.Size=UDim2.fromOffset(w,h);q.box.Rotation=a[5]
		self.homes[i]={px(r[1])+spare*.4,mid(r[2])}
		q.shade:lay(px(5),px(8),w,h);q.linen:lay(0,0,w,h)
		q.wash.Size=UDim2.fromOffset(w*.92,w*.92);q.wash.Position=UDim2.fromOffset(w*.04,h*.03)
		local k=w*it.heavy*.92;q.coins.Size=UDim2.fromOffset(k,k);q.coins.Position=UDim2.fromOffset(w/2-k/2,w*.5-k/2)
		-- its sum: cut for the one he looks at
		local cap=px(M.sum[2])
		local key=it.sum.."|"..math.floor(cap*10)
		if q.cutFor~=key then
			q.cutFor=key
			if q.sum then q.sum.gui:Destroy() end
			q.sum=I.word(q.box,cap,C.ink,{Name="Sum",ZIndex=5});q.cut=nil
		end
		local cut=i==self.at
		if q.cut~=cut then q.cut=cut;q.sum.set(it.sum,cut) end
		q.sum.gui.Position=UDim2.fromOffset(w/2-q.sum.width/2,h-px(M.sum[1]))
		local z=size(M.price[2]);put(q.price,0,h-px(M.price[1]),z,it.words);q.price.Position=UDim2.fromOffset(w/2-q.price.TextBounds.X/2,q.price.Position.Y.Offset)
		q.button.Size=UDim2.fromOffset(w,h);q.button.Position=UDim2.fromOffset(self.homes[i][1]-w/2,self.homes[i][2]-h/2)
	end
	local right=L.right
	-- what stands beside: a title, a row for each thing; or the linen he types on
	local T,R=M.title,M.rows
	put(self.title,right(T[1]),mid(T[2]),size(T[3]),if typing then "A code of ours?" else item and item.title or "")
	for i,q in self.rows do
		local e=item and not typing and item.rows[i] or nil
		q.sign.Visible=e~=nil;q.word.Visible=e~=nil;q.sum.Visible=e~=nil and e[3]~=nil
		if e then
			local y=mid(R[2]+(i-1)*R[3])
			F.resign(q.sign,e[1]);q.sign.Size=UDim2.fromOffset(px(R[4]),px(R[4]));q.sign.Position=UDim2.fromOffset(right(R[1]),y)
			local room=right(R[8])-right(R[1]+R[5])
			if K.fit(q.word,e[2],size(R[7]),if e[3] then room-px(60) else room) then self.again=true end
			put(q.word,right(R[1]+R[5]),y+px(R[6]),q.word.TextSize)
			if e[3] then put(q.sum,0,y+px(R[6]),size(R[9]),require(script.Parent.MarketInk).amount(e[3]));q.sum.Position=UDim2.fromOffset(right(R[8])-q.sum.TextBounds.X,q.sum.Position.Y.Offset) end
		end
	end
	local N=M.code
	self.note.Visible=typing;self.told.Visible=typing and self.heard~=nil
	if typing then
		local w,h=P.layTyped(self.note,self.shade,self.linen,self.field,L,{right(N[1]),mid(N[2])},N)
		if self.heard then
			if K.fit(self.told,self.heard.words,size(N[8]),w) then self.again=true end
			put(self.told,right(N[6]),mid(N[2])+h+px(N[7]-N[2]-N[4]),self.told.TextSize);self.told.TextColor3=if self.heard.ok then C.ivory else P.PALE
		end
	end
	-- the two lines under them
	local says=item and item.says or {}
	for i,t in self.says do
		local e=M.says[i]
		local words=if typing then "" elseif L.phone then (if i==1 then says.small else nil) else says[i]
		t.Visible=e~=nil and words~=nil and words~=""
		if t.Visible then put(t,px(e[1])+spare*.4,mid(e[2]),size(e[3]),words) end
	end
	-- the red, its key
	local G=M.go
	local red=if typing then "Use it" else item and item.red
	local up=red~=nil and red~=""
	self.red.Visible=up;self.redWord.Visible=up;self.button.Visible=up;self.button.Active=up;self.button.Selectable=up
	local keyed=up and M.key~=nil and L.hand~="touch"
	self.redKey.cap.Visible=keyed
	if up then
		local z=size(G[5]);self.redWord.Text=red;self.redWord.TextSize=z
		local w,x,m=require(script.Parent.FightEnd).stroke(self.redWord.TextBounds.X,{right=right(G[1]+G[3]),w=px(G[3]),at=.455})
		self.red.Position=UDim2.fromOffset(x,mid(G[2]));self.red.Size=UDim2.fromOffset(w,px(G[4]))
		put(self.redWord,m-self.redWord.TextBounds.X/2,mid(G[2]+G[4]*.63),z)
		local tall=math.max(px(G[4]),48);self.button.Position=UDim2.fromOffset(x,mid(G[2]+G[4]/2)-tall/2);self.button.Size=UDim2.fromOffset(w,tall)
		if keyed then
			self.redKey.z=math.max(px(M.key[3]),self.page.KEY);self.redKey.for_=nil;F.write(self.redKey,if L.hand=="pad" then Controls.face("A") else "Enter")
			self.redKey.cap.Position=UDim2.fromOffset(x-px(G[1]-M.key[1])-self.redKey.cap.Size.X.Offset,mid(M.key[2]+M.key[3]/2)-self.redKey.z/2)
		end
	end
	local A=M.ask
	self.ask.Visible=A~=nil and self.other~=nil;self.askButton.Visible=self.ask.Visible
	if self.ask.Visible then
		local x=px(A[1])+spare*.4
		put(self.ask,x,mid(A[2]),size(A[3]))
		-- (it begins where the purses end)
		local top=mid(A[2])-size(A[3])*.36-22
		for i,q in self.hung do if q.box.Visible then top=math.max(top,self.homes[i][2]+q.box.Size.Y.Offset/2) end end
		self.askButton.Position=UDim2.fromOffset(x-10,top);self.askButton.Size=UDim2.fromOffset(self.ask.TextBounds.X+20,44)
	end
	self.told_=self:measured();self.rest=false
end

-- ------------------------------------------------------------------ what moves
function P:step(t:number,dt:number)
	local page=self.page
	if not self.L or not self.open then return end
	if self.again or self:measured()~=self.told_ then self.again=false;page.laid=nil end
	if self.rest then return end
	local still=page.still
	local ease=page.ease
	local now=os.clock()
	local c=if still then 99 else math.min(now-self.came,t)
	local s=if still then 99 else math.min(now-(self.since or 0),t)
	local moving=c<P.REST or s<P.REST
	for i,q in self.hung do
		local home=self.homes[i]
		if not (home and self.list[i]) then continue end
		if K.spring(q.lit,if i==self.at then 1 else 0,if still then 0 else P.TIME.light,dt) then moving=true end
		local k=math.clamp(q.lit.x,0,1)
		local v=ease(c,.04+i*.05,.2)
		q.box.Position=UDim2.fromOffset(home[1],home[2]+(1-v)*self.L.px(16))
		q.linen:tint(P.DARK:Lerp(C.linen,k));q.linen:see(v);q.shade:see(v)
		q.wash.ImageTransparency=1-.7*v;q.coins.ImageTransparency=1-v;q.price.TextTransparency=1-v;q.sum.gui.Visible=v>.5
	end
	local g=1-ease(s,.02,.16)
	self.title.TextTransparency=g
	for i,q in self.rows do local a=1-ease(s,.04+i*.03,.16);q.sign.ImageTransparency=a;q.word.TextTransparency=a;q.sum.TextTransparency=a end
	for i,l in self.says do l.TextTransparency=1-ease(s,.10+i*.03,.16) end
	self.told.TextTransparency=0;self.linen:see(1-g);self.shade:see(1-g);self.field.TextTransparency=g
	local r=1-ease(s,.10,.18)
	-- (asked: it is waited for)
	local held=self.typing and self.sent~=nil and self.heard==nil and now-self.sent<2.1
	if held then moving=true;r=1-(1-r)*.5 end
	self.red.ImageTransparency=r;self.redWord.TextTransparency=r;self.redKey.cap.BackgroundTransparency=r;self.redKey.text.TextTransparency=r;self.ask.TextTransparency=r
	if not moving then self.rest=true end
end
return P
