-- (DEV 27/12, the DESIGN's V8: maquettes/a-integrer/inscription*.svg) What he takes into the tournament: pieces of linen on a wall.
-- « Ce qu'il emporte pend sur le fil, ce qu'il laisse reste dans le noir. » A part of Client/EntryInk; the rules and the words
-- are Client/CupEntry's.
--   A piece he takes lights up and the bar advances; too dear, it draws back and the line under the wall says why. He takes what
--   it asks for with it, and what cannot do without it stays with it: the line says that too.
--   The trees have up to 24 pieces where the drawing has twelve: one wall after the other, each technique's own columns, as they
--   hang on the techniques' page (Shared/Scrolls).
--   part:fill(), :lay(L), :step(t,dt), :go(), :best(), :empty(), :move(x,y), :turn(step), :take(k), :leave(), .button, .other
-- Presentation only.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Cast=require(script.Parent.PageCast)
local Pan=require(script.Parent.InkPan)
local Bar=require(script.Parent.InkBar)
local Entry=require(script.Parent.CupEntry)
local C=I.C
local Q={}
Q.__index=Q

-- ------------------------------------------------------------------ the mock-ups' places
--   him    his middle, the side of his picture, its top (Client/PageCast, Cast.whole); big, sub, sum, line: x, baseline, size
--   bar    x, y, w, h; wall: the first piece's x and y, the steps to the next column and to the next row, w, h
--   head   a column's name: baseline, size; name: x, baseline, size, a row's height, where a name of two rows starts
--   cost   how far under the name, size, how far under a name of two rows; check: from the piece's lower right corner, its size
--   more   the next wall's word: its right end, baseline, size; marks: the last one, their step, a side
--   go     x, y, w, h, size; key: its right end, y, a side
Q.WIDE={him={334,903,41},big={620,98,27},sub={620,130,18.5},bar={620,156,700,30},sum={1344,180,22},wall={620,270,236,142,214,120},
	head={248,21},name={16,40,19,24,34},cost={28,16.5,28},check={42,28},line={620,732,19},more={1542,732,19},marks={1536,726,24,9},go={1240,790,318,66,23},key={1230,810,28}}
Q.PHONE={him={120,382,22.6},big={300,40,17},sub={300,60,13},bar={300,72,390,18},sum={702,87,14.5},wall={300,126,134,62,124,54},
	head={116,14.5},name={9,22,13,15,17},cost={18,13,15},check={24,18},line={300,332,14},more={826,332,14},marks={823,327.5,13,6},go={640,336,192,50,16}}
Q.ROWS,Q.COLS=3,4
Q.BRUSH={"sp_techniques",0,.02,.94}
Q.LINEN,Q.DARK,Q.SHADE,Q.BACK=Color3.fromHex("#EEE4CE"),Color3.fromHex("#222C55"),Color3.fromHex("#0B0F1E"),Color3.fromHex("#26315C")
Q.NEAR=Color3.fromHex("#33407A") -- one that stays, looked at
Q.SOFT,Q.DIM,Q.PALE=Color3.fromHex("#3A332D"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#C9D3F0")
Q.DROP={3,5}    -- its shadow
Q.LIFT=4        -- how far one he looks at comes up
Q.TIME={on=.18,near=.12,back=.24}
Q.BACKS=9       -- how far one too dear draws back
Q.THUMB=44
Q.PULL,Q.WHEEL=46,.16 -- px of a finger that slides, s between two turns of a wheel: another wall
Q.WIDER=1.04    -- (Studio, tools/ui/README.md: small letters take a little more than their share)
Q.TURN=10
Q.MOVES={{"Power",0},{"PowerOn",.6}} -- (his strength gathers: the DESIGN drew him so)
Q.FACE="focus"
Q.REST=.8       -- s after which nothing comes any more

-- ------------------------------------------------------------------ pure
-- The longest of what can be told that has the room; `wide(text)`: px.
function Q.choose(words:{string},room:number,wide:(string)->number):string
	for i,t in words do if i==#words or wide(t)<=room then return t end end
	return ""
end
-- A name in as few rows as its piece lets it have, three at the most, the longest as short as it can be.
Q.MOST=3
function Q.cut(name:string,room:number,wide:(string)->number):{string}
	local out={name}
	if wide(name)<=room then return out end
	-- (a word too long for it is cut at its dash)
	local long=0;for w in string.gmatch(name,"%S+") do long=math.max(long,wide(w)) end
	if long>room then name=string.gsub(name,"%-","- ") end
	for n=2,Q.MOST do
		local rows,long=K.split(name,n,wide)
		if not rows then break end
		out=rows
		if long<=room then break end
	end
	return out
end
-- The next piece from the k-th with the arrows, on a wall whose columns hold `rows` pieces: k, or 0 (the red), or nil and which
-- wall (-1, 1) he goes to.
function Q.beside(rows:{number},k:number,x:number,y:number):(number?,number?)
	local col,row=(k-1)//Q.ROWS+1,(k-1)%Q.ROWS+1
	if k==0 then
		-- (the red is under the last column)
		if y<0 or x<0 then col=#rows;row=rows[col] else col,row=1,1 end
	elseif x~=0 then
		col+=x
		if col<1 or col>#rows then return nil,x end
		row=math.min(row,rows[col])
	else
		row+=y
		if row<1 then return k end
		if row>rows[col] then return 0 end
	end
	return (col-1)*Q.ROWS+row
end

-- ------------------------------------------------------------------ making
function Q.new(page)
	local root=K.make("Frame",page.root,{Name="EntryPack",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Pack",brush=Q.BRUSH,other="Empty it",pieces={},heads={},marks={},wall=1,at=0,part={x=0,v=0},s0=-9,way=0},Q)
	self.stage=K.make("Frame",root,{Name="Him",BackgroundTransparency=1,ZIndex=2})
	self.big=F.words(root,27,"strong",C.ivory,{Name="Big",ZIndex=6})
	self.sub=F.words(root,18.5,"body",Q.PALE,{Name="Sub",Text="All your techniques are open. Choose what comes with you",ZIndex=6})
	self.bar=Bar.new(root,C.ivory,Q.BACK,5)
	self.sum=F.words(root,22,"strong",C.ivory,{Name="Sum",ZIndex=6})
	for i=1,Q.COLS do self.heads[i]=F.words(root,21,"strong",C.ivory,{Name="Head"..i,ZIndex=6}) end
	for k=1,Q.COLS*Q.ROWS do self.pieces[k]=self:piece(k) end
	self.line=F.words(root,19,"half",Q.PALE,{Name="Line",ZIndex=6})
	self.more=F.words(root,19,"half",C.ivory,{Name="More",ZIndex=6});self.moreKey=F.key(root,C.ivory,C.ink)
	self.moreButton=page:press("More",function() self:turn(1) end,root);self.moreButton.ZIndex=21
	self.red=I.shape(root,"trait",C.red,{Name="Go",ZIndex=5});self.redWord=F.words(root,23,"strong",Color3.new(1,1,1),{Name="GoWord",Text="Enter",ZIndex=6})
	self.cap=F.key(root,C.ivory,C.ink) -- what he presses, where he is
	self.button=page:press("Go",function() self:enter() end,root)
	pcall(function() self.button.SelectionGained:Connect(function() self:stand(0) end) end)
	self:slides(page.root)
	UIS.InputChanged:Connect(function(input) if page.open then self:moved(input) end end)
	UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch then self.held=nil end end)
	return self
end
function Q:piece(k:number)
	local hold=K.make("Frame",self.root,{Name="Piece"..k,BackgroundTransparency=1,ZIndex=4})
	local p={hold=hold,on={x=0,v=0},near={x=0,v=0},seen=0,rows={}}
	p.under=K.make("Frame",hold,{Name="Under",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1})
	p.shade=Pan.new(p.under,Q.SHADE,1);p.dark=Pan.new(hold,Q.DARK,2);p.lit=Pan.new(hold,Q.LINEN,3)
	for i=1,Q.MOST do p.rows[i]=F.words(hold,19,"strong",C.ivory,{Name="Name"..i,ZIndex=4}) end
	p.cost=F.words(hold,16.5,"half",Q.DIM,{Name="Cost",ZIndex=4})
	p.check=I.icon(hold,"check",10,C.ink,{Name="Check",ZIndex=4})
	p.button=self.page:press("Piece"..k.."_",function() if self.slid then self.slid=false else self:take(k) end end,self.root)
	pcall(function()
		p.button.MouseEnter:Connect(function() self.over=k;self:look() end);p.button.MouseLeave:Connect(function() if self.over==k then self.over=nil;self:look() end end)
		p.button.SelectionGained:Connect(function() self:stand(k) end)
	end)
	self:slides(p.button)
	return p
end

-- ------------------------------------------------------------------ what hangs there
function Q:fill()
	local e=self.page.entry
	if self.fighter~=e.fighter then
		self.fighter=e.fighter
		self.walls=Entry.walls(Entry.columns(e.fighter,Q.ROWS),Q.COLS)
	end
	self.part.x,self.part.v=0,0
	self.over,self.held,self.slid,self.no=nil,nil,false,nil
	self:hang(1,0,0)
	-- (what he has nothing of is proposed to him: the best for him, his to change)
	if #e.nodes==0 and e.bestNodes then self:best(true) end
	self:body()
end
-- The wall-th wall; `way`: the side it comes from; `at`: where he stands on it.
function Q:hang(wall:number,way:number,at:number)
	self.wall=wall;self.way=way;self.s0=os.clock()
	local cols=self.walls[wall] or {}
	self.rows={}
	for i=1,Q.COLS do
		local c=cols[i]
		self.rows[i]=c and #c.items or nil
		for r=1,Q.ROWS do
			local p=self.pieces[(i-1)*Q.ROWS+r]
			p.item=c and c.items[r] or nil
			p.near.x,p.near.v=0,0;p.off=nil
			p.hold.Visible=p.item~=nil;p.button.Visible=p.item~=nil
		end
	end
	self.at=at;self.over=nil;self.kept=nil
	self:tell()
	for _,p in self.pieces do p.on.x=if p.taken then 1 else 0;p.on.v=0 end
	self:look()
	self.page.laid=nil
end
-- What is taken, and what that makes of his points.
function Q:tell()
	local e=self.page.entry
	for _,p in self.pieces do p.taken=p.item~=nil and table.find(e.nodes,p.item.id)~=nil end
	self.spent=Entry.spent(e.fighter,e.nodes)
	self.rest=false
end
-- The line under the wall: `words`, the longest first, until he looks at another piece; without them, what the piece he
-- looks at does, else what he has left.
function Q:say(words:{string}?)
	local e=self.page.entry
	self.kept=words~=nil
	if not words then
		local p=self.pieces[self:looks()]
		if p and p.item then
			words={p.item.says}
			local more=Entry.with(e.fighter,e.nodes,p.item.id)
			if more and #more>0 then words={p.item.says..". "..Entry.brings(e.fighter,more),p.item.says} end
		else words=Entry.rest(e.fighter,e.nodes,e.budget) end
	end
	self.words=words
	self:write()
end
function Q:write()
	local L=self.L
	if not L or not self.words then return end
	local z=L.size(self.M.line[3])
	if K.fit(self.line,Q.choose(self.words,self.room,function(t) return I.wide(t,"half")*z*Q.WIDER end),z,self.room) then self.again=true end
end
-- The piece he looks at: under his mouse, else where he stands.
function Q:looks():number return self.over or self.at end
function Q:look()
	-- (his mouse has left the piece: what he was just told stays)
	local p=self.pieces[self:looks()]
	if not self.kept or (p and p.item) then self:say() end
	self.rest=false
end
function Q:stand(k:number)
	if self.at==k then return end
	self.at=k;self.over=nil
	self:look();self.page.laid=nil
end

-- ------------------------------------------------------------------ what he does
function Q:take(k:number)
	local e=self.page.entry
	local p=self.pieces[k]
	if not p or not p.item then return end
	local id=p.item.id
	if p.taken then
		local gone=Entry.leave(e.fighter,e.nodes,id)
		K.sound("paper");self:tell()
		self:say(if #gone>0 then {Entry.stays(e.fighter,gone)} else nil)
	else
		local ok,q=Entry.take(e.fighter,e.nodes,id,e.budget)
		if ok then
			K.sound("paper");self:tell()
			self:say(if #q>0 then {Entry.brings(e.fighter,q)} else nil)
		else
			K.sound("wood")
			p.off=os.clock();self:feel("wow")
			self:say(Entry.refusal(e.fighter,q))
		end
	end
	self.rest=false
end
-- The best for him, the server's own (Progression, `best`): his to change before he enters.
function Q:best(quiet:boolean?)
	local e=self.page.entry
	if not e.bestNodes then return end
	e.nodes=Entry.fromState(e.fighter,{active=e.bestNodes},e.budget)
	self:tell()
	self:say({"The best "..e.budget.." points for you. Change what you like","The best "..e.budget.." points for you"})
	if not quiet then K.sound("paper");self:feel("joy") end
end
function Q:empty()
	local e=self.page.entry
	if #e.nodes==0 then K.sound("wood") return end
	table.clear(e.nodes)
	K.sound("paper")
	self:tell();self:say()
end
function Q:enter()
	local e=self.page.entry
	K.sound("brush")
	e:enter(e.nodes)
end
-- What is pressed acts where he stands.
function Q:go() if self.at>0 then self:take(self.at) else self:enter() end end
function Q:move(x:number,y:number)
	local to,wall=Q.beside(self.rows,self.at,x,y)
	if to then self:stand(to) return end
	if #self.walls<2 then return end
	-- (from the last column to the next wall's first, on the same row)
	local n=(self.wall-1+(wall::number))%#self.walls+1
	local cols=self.walls[n]
	local col=if x>0 then 1 else #cols
	K.sound("paper")
	self:hang(n,wall::number,(col-1)*Q.ROWS+math.min((self.at-1)%Q.ROWS+1,#cols[col].items))
end
-- Another wall.
function Q:turn(step:number)
	if #self.walls<2 then return end
	K.sound("paper")
	self:hang((self.wall-1+step)%#self.walls+1,step,if self.at>0 then 1 else 0)
end
function Q:leave()
	self.root.Visible=false
	if self.him then pcall(function() self.him:gone() end);self.him=nil end
end
-- A finger that slides over the wall, a wheel.
function Q:slides(b)
	pcall(function()
		b.InputBegan:Connect(function(input)
			if input.UserInputType==Enum.UserInputType.Touch and self.root.Visible then self.held=input.Position;self.slid=false end
		end)
	end)
end
function Q:moved(input)
	local T=Enum.UserInputType
	local kind,at=input.UserInputType,input.Position
	if kind==T.MouseWheel then
		local now=os.clock()
		if now-(self.wheeled or 0)>Q.WHEEL then self.wheeled=now;self:turn(if at.Z>0 then -1 else 1) end
	elseif kind==T.Touch and self.held and not self.slid and math.abs(at.X-self.held.X)>Q.PULL then
		self.slid=true;self:turn(if at.X<self.held.X then 1 else -1)
	end
end

-- ------------------------------------------------------------------ him
function Q:body()
	if self.him then pcall(function() self.him:gone() end);self.him=nil end
	self.tried=os.clock()
	local me=Players.LocalPlayer
	local model=me and me.Character
	if not (model and model:FindFirstChild("HumanoidRootPart")) then return end
	local ok,body=pcall(function()
		return require(script.Parent.FightBody).new(self.stage,model,{moves=Q.MOVES,face=Q.FACE,z=3,lens=function(m) local low,top=Cast.stature(m);return Cast.whole(low,top,Q.TURN) end})
	end)
	if not ok or not body then if not ok then warn("[EntryPack] "..tostring(body)) end return end
	self.him=body;self.since=os.clock()
end
function Q:feel(mood:string)
	if self.him then self.him:mood(mood);self.feltTill=os.clock()+1.2 end
end

-- ------------------------------------------------------------------ places
-- Where its words start (px): his page's name ends before.
function Q:starts(L):number return if L.phone then L.right(Q.PHONE.big[1]) else (self.page.shift(L))+L.px(Q.WIDE.big[1]) end
function Q:measured():number return math.floor(self.more.TextBounds.X+self.redWord.TextBounds.X+self.sum.TextBounds.X) end
function Q:lay(L)
	local M=if L.phone then Q.PHONE else Q.WIDE
	self.L,self.M=L,M
	local px,size,put,low=L.px,L.size,L.put,L.low
	local over,down=self.page.shift(L)
	-- (a phone wider than the drawing: he stays at its left, the wall at its right)
	local function X(v:number):number return if L.phone then L.right(v) else over+px(v) end
	-- him
	local h=M.him
	self.stage.Position=UDim2.fromOffset(over+px(h[1]-h[2]/2),if L.phone then low(h[3]) else px(h[3])+down);self.stage.Size=UDim2.fromOffset(px(h[2]),px(h[2]))
	-- what everyone has
	local points=self.page.entry.budget.." points"
	put(self.big,X(M.big[1]),px(M.big[2])+down,size(M.big[3]),if L.phone then points.." for everyone" else "Everyone enters with "..points)
	put(self.sub,X(M.sub[1]),px(M.sub[2])+down,size(M.sub[3]))
	local b=M.bar
	self.bar:lay(X(b[1]),px(b[2])+down,px(b[3]),px(b[4]))
	put(self.sum,X(M.sum[1]),px(M.sum[2])+down,size(M.sum[3]))
	-- the wall: on a tall phone its pieces take what is left
	local W=M.wall
	local step,tall=px(W[4]),px(W[6])
	if L.phone then
		-- (and the last ones leave a thumb's room to the word of the next wall: theirs is a thumb's still)
		local top=px(W[2]-(W[4]-W[6])/2)
		step=math.max(step,math.min((low(W[2]+(Q.ROWS-1)*W[4]+W[6])-px(W[2]+W[6]-W[4]))/Q.ROWS,(low(M.go[2])-2*Q.THUMB-top)/2))
		tall=step-px(W[4]-W[6])
	end
	local w=px(W[5])
	local cols=self.walls[self.wall]
	local N=M.name
	local ns,cs=size(N[3]),size(M.cost[2])
	local function wide(t:string):number return I.wide(t,"strong")*ns end
	self.again=false
	for i,t in self.heads do
		local c=cols[i]
		local on=c~=nil and (c.first or i==1)
		t.Visible=on
		if on then
			-- (over all the columns it has)
			local wide=1
			while cols[i+wide] and not cols[i+wide].first do wide+=1 end
			if K.fit(t,c.name,size(M.head[2]),px(W[3]*wide-10)) then self.again=true end
			put(t,X(W[1]+(i-1)*W[3]),px(M.head[1])+down,t.TextSize)
		end
	end
	for k,p in self.pieces do
		if not p.item then continue end
		local col,row=(k-1)//Q.ROWS,(k-1)%Q.ROWS
		p.x,p.y=X(W[1]+col*W[3]),px(W[2])+down+row*step
		p.hold.Size=UDim2.fromOffset(w,tall)
		p.shade:lay(0,0,w,tall);p.dark:lay(0,0,w,tall);p.lit:lay(0,0,w,tall)
		-- (a target is never less than a thumb: it takes what separates it from the next)
		p.button.Position=UDim2.fromOffset(p.x-px(W[3]-W[5])/2,p.y-(step-tall)/2);p.button.Size=UDim2.fromOffset(px(W[3]),step)
		-- its name, in two rows when it has to
		local rows=Q.cut(p.item.name,w-px(N[1])*2,wide)
		local one=math.max(px(N[4]),ns*.95)
		local under=math.max(px(M.cost[if #rows>1 then 3 else 1]),cs*.95)
		local first=px(if #rows>1 then N[5] else N[2])
		-- (on a phone what is written stands in the middle of its piece)
		if L.phone then first=(tall-px(4)-((#rows-1)*one+under+ns*.6))/2+ns*.6 end
		for j,t in p.rows do
			t.Visible=rows[j]~=nil
			if rows[j] then put(t,px(N[1]),first+(j-1)*one,ns,rows[j]) end
		end
		put(p.cost,px(N[1]),first+(#rows-1)*one+under,cs,p.item.cost..(if p.item.cost==1 then " point" else " points"))
		local q=M.check
		p.check.Size=UDim2.fromOffset(px(q[2]),px(q[2]));p.check.Position=UDim2.fromOffset(w-px(q[1]),tall-px(q[1]))
	end
	-- the next wall: its word, its key, how many there are
	local n=#self.walls
	local says=Entry.after(self.walls,self.wall)
	local more=says~=nil
	local foot=if L.phone then low(M.line[2]) else px(M.line[2])+down
	local finish=X(M.more[1])
	for i=1,math.max(n,#self.marks) do
		local d=self.marks[i]
		if not d then d=K.make("Frame",self.root,{Name="Mark",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=45,ZIndex=6});self.marks[i]=d end
		d.Visible=more and i<=n
		if d.Visible then
			local m=M.marks
			local z=math.max(5,px(m[4]))
			local x=X(m[1])-(n-i)*px(m[3])
			d.Size=UDim2.fromOffset(z,z);d.Position=UDim2.fromOffset(x,foot-px(M.line[2]-m[2]))
			if i==1 then finish=x-px(m[3]) end
		end
	end
	local finger=L.hand=="touch"
	self.more.Visible=more;self.moreButton.Visible=more;self.moreKey.cap.Visible=more and not finger
	if more then
		put(self.more,0,foot,size(M.more[3]),says)
		local x=finish-self.more.TextBounds.X
		put(self.more,x,foot,size(M.more[3]))
		if self.moreKey.cap.Visible then
			self.moreKey.z=math.max(px(28),self.page.KEY);self.moreKey.for_=nil;F.write(self.moreKey,if L.hand=="pad" then Controls.PadLabel.Modifier else Controls.cap("E"))
			self.moreKey.cap.Position=UDim2.fromOffset(x-px(10)-self.moreKey.cap.Size.X.Offset,foot-size(M.more[3])*.36-self.moreKey.z/2)
			x=self.moreKey.cap.Position.X.Offset
		end
		-- (a thumb's room, above the red's)
		self.moreButton.Position=UDim2.fromOffset(x-px(8),math.min(foot-size(M.more[3])*.36-Q.THUMB/2,low(M.go[2])-Q.THUMB));self.moreButton.Size=UDim2.fromOffset(X(M.more[1])+px(8)-x+px(8),Q.THUMB)
		finish=x
	end
	-- what is told: as far as that word
	put(self.line,X(M.line[1]),foot,size(M.line[3]))
	self.room=finish-px(24)-X(M.line[1])
	self:write()
	-- the red
	local G=M.go
	local z=size(G[5])
	self.redWord.TextSize=z
	local ww,x,mid=require(script.Parent.FightEnd).stroke(self.redWord.TextBounds.X,{right=X(G[1]+G[3]),w=px(G[3]),at=.455})
	self.red.Position=UDim2.fromOffset(x,low(G[2]));self.red.Size=UDim2.fromOffset(ww,px(G[4]))
	put(self.redWord,mid-self.redWord.TextBounds.X/2,low(G[2]+G[4]*.63),z)
	local thumb=math.max(px(G[4]),48)
	self.button.Position=UDim2.fromOffset(x,low(G[2]));self.button.Size=UDim2.fromOffset(ww,thumb)
	self.redAt=x
	self:key()
	self.rest=false
end
-- What he presses is shown where he stands: by the red, or on the piece.
function Q:key()
	local L,M=self.L,self.M
	local px=L.px
	local shown=L.hand~="touch"
	local p=self.pieces[self.at]
	self.cap.cap.Visible=shown
	if not shown then return end
	self.cap.z=math.max(px(28),self.page.KEY);self.cap.for_=nil;F.write(self.cap,if L.hand=="pad" then Controls.face("A") else "Space")
	local w=self.cap.cap.Size.X.Offset
	self.cap.cap.ZIndex=if p then 9 else 6
	if p and p.item then self.keyAt=Vector2.new(p.x+px(M.wall[5])-w+px(6),p.y-px(14))
	else self.keyAt=Vector2.new(self.redAt-px(10)-w,L.low((M.key or M.go)[2])) end
end

-- ------------------------------------------------------------------ what moves
function Q:step(t:number,dt:number)
	local page=self.page
	local still=page.still
	local now=os.clock()
	if self.again then self.again=false;page.laid=nil end
	-- him: he goes on
	if not self.him and now-(self.tried or 0)>.5 then self:body() end
	local b=self.him
	if b then
		if self.feltTill and now>self.feltTill then self.feltTill=nil;b:mood(Q.FACE) end
		local seen=page.ease(t,.02,.2)
		if self.seen~=seen or self.shown~=b then self.seen,self.shown=seen,b;b:show(seen) end
		b:pose(if still then 99 else now-self.since)
	end
	if self.rest then return end
	local ease=page.ease
	local s=if still then 99 else now-self.s0
	local moving=t<=Q.REST or s<=Q.REST
	-- his points
	local e=page.entry
	if K.spring(self.part,self.spent/e.budget,if still then 0 else Q.TIME.on,dt) then moving=true end
	self.bar:set(self.part.x)
	self.sum.Text=math.floor(self.part.x*e.budget+.5).." of "..e.budget
	local top=ease(t,.06,.2)
	self.big.TextTransparency=1-top;self.sub.TextTransparency=1-ease(t,.09,.2);self.sum.TextTransparency=1-ease(t,.14,.2);self.bar:see(ease(t,.10,.2))
	-- the wall
	local looks=self:looks()
	local px=self.L.px
	for i,h in self.heads do h.TextTransparency=1-ease(s,.04+i*.03,.18) end
	for k,p in self.pieces do
		if not p.item then continue end
		local col,row=(k-1)//Q.ROWS,(k-1)%Q.ROWS
		if K.spring(p.on,if p.taken then 1 else 0,if still then 0 else Q.TIME.on,dt) then moving=true end
		if K.spring(p.near,if k==looks then 1 else 0,if still then 0 else Q.TIME.near,dt) then moving=true end
		local v=ease(s,.05+col*.03+row*.02,.18)
		local on,near=p.on.x,p.near.x
		-- (too dear: it draws back)
		local back=0
		if p.off then
			local q=(now-p.off)/Q.TIME.back
			if q>=1 or still then p.off=nil else back=math.sin(q*math.pi)*Q.BACKS;moving=true end
		end
		p.hold.Position=UDim2.fromOffset(p.x+(1-v)*px(28)*self.way+px(back),p.y+(if self.way==0 then (1-v)*px(10) else 0)-px(Q.LIFT)*near+px(back)*.5)
		p.hold.ZIndex=if near>.01 then 5 else 4
		local d=(1+.5*near)
		p.shade:see(v*on);p.under.Position=UDim2.fromOffset(px(Q.DROP[1])*d,px(Q.DROP[2])*d)
		p.dark:see(v*(1-math.clamp(on*2-1,0,1)));p.dark:tint(Q.DARK:Lerp(Q.NEAR,near))
		p.lit:see(v*on)
		local ink=on>.5
		for _,r in p.rows do r.TextColor3=if ink then C.ink else C.ivory;r.TextTransparency=1-v*(if ink then 1 else .8+.2*near) end
		p.cost.TextColor3=if ink then Q.SOFT else Q.DIM;p.cost.TextTransparency=1-v
		p.check.ImageTransparency=1-v*math.clamp(on*2-1,0,1)
	end
	-- what is told, the next wall, the red
	local foot=ease(t,.16,.2)
	self.line.TextTransparency=1-foot
	self.more.TextTransparency=1-foot;self.moreKey.cap.BackgroundTransparency=1-foot;self.moreKey.text.TextTransparency=1-foot
	for i,d in self.marks do d.BackgroundTransparency=1-foot*(if i==self.wall then 1 else .35) end
	local go=ease(t,.2,.2)
	self.red.ImageTransparency=1-go;self.redWord.TextTransparency=1-go
	self.cap.cap.BackgroundTransparency=1-go;self.cap.text.TextTransparency=1-go
	if self.keyAt then
		local p=self.pieces[self.at]
		self.cap.cap.Position=UDim2.fromOffset(self.keyAt.X,self.keyAt.Y-(if p then px(Q.LIFT)*p.near.x else 0))
	end
	if not moving then self.rest=true end
end
return Q
