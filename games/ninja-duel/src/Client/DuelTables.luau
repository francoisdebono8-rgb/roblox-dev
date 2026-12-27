-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/classement*.svg, ECRANS.md « Classements ») Tables, the
-- last word of the duels' page (Client/DuelPage): who is first, by what he looks at. « Trois coups de pinceau de hauteurs
-- différentes font le podium. Sa propre ligne est la seule sur du lin. »
-- The tables are the server's (Server/Leaderboards, read by Client/Leaderboard): the first ten of each. His own line is there
-- even when he is not among them, with what the game knows of him and what he lacks. It sends nothing. Presentation only.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Pan=require(script.Parent.InkPan)
local Board=require(script.Parent.DuelBoard)
local Cast=require(script.Parent.PageCast)
local Boards=require(script.Parent.Leaderboard)
local Solo=require(Shared.Solo)
local C=I.C
local T={}
T.__index=T

-- ------------------------------------------------------------------ the mock-ups' places
-- (the podium from the left and from the foot: {x, how tall} of the second, the first, the third; the list from the right: {x, y,
-- step, how much lower his own line is when it is the last one, when it is the first})
T.WIDE={podium={{92,250},{280,330},{468,200}},base=812,w=168,disc=150,name={62,19},value={94,25},
	words={720,236,21,38,8,9},when={1536,236,20},list={720,270,98,16,0},place={20,54,24},head={98,44,82},who={166,54,23},what={802,54,24},note={680,54,17},linen={-14,-4,832,92}}
T.PHONE={podium={{20,96},{122,132},{224,74}},base=356,w=94,disc=78,name={38,13.5},value={57,15},
	words={344,82,15,24,6,6},when={826,82,14},list={344,96,51,4,4},place={10,28,16},head={54,23,44},who={90,28,15.5},what={478,28,16},note={412,28,13},linen={-14,-4,498,48}}
T.STROKE={.978,1.027,-.028} -- the picture of a stroke in its box: along, across, how far it stands to the left (parts of each)
T.BLUE,T.LINEN,T.PALE,T.DIM,T.SOFT=Color3.fromHex("#2E427E"),Color3.fromHex("#EEE4CE"),Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#3A332D")
T.TONES={Color3.fromHex("#C9D3F0"),Color3.fromHex("#E9B760"),Color3.fromHex("#D08B4E")} -- (second, first, third)
T.ORDER={2,1,3}
T.LINES=5
T.TIME={rise=.28,apart=.06,roll=.4,again=2}
-- What is counted: its table, the one of this week, its word (shorter on a phone), what is said of it while nobody is on it
-- (`none`), what would put him there (`one`; this week: `once`), what follows a number.
T.WORDS={
	{id="Rating",week="WeekRating",name="Rating",none="Win a ranked duel: your name opens the table",one="One ranked duel, and you are on it",once="Fight once this week to be on it"},
	{id="Wins",week="WeekWins",name="Wins",none="Win a ranked duel: your name opens the table",one="One win puts you on it",once="One win puts you on it"},
	{id="Run",week="WeekRun",name="Streak",none="Win, then win again: your name opens the table",one="One win puts you on it",once="One win puts you on it"},
	{id="kit",name="Your kit",phone="Kit",none="Fight with your kit: every duel gives it XP",one="Fight one duel with it",unit=" XP"},
	{id="Rooftops",name="Rooftops",phone="Roofs",none="The race over the roofs starts at the gate",one="The race starts at the gate"},
	{id="Merit",name="Merit",none="Win a duel: it counts here, three times against a player",one="One win puts you on it"},
	{id="Exam",name="Cup",weekly=true,none="Its best are picked from Friday evening to Sunday",one="Play the week's tournament"},
}

-- ------------------------------------------------------------------ pure
function T.comma(n:number):string return require(script.Parent.GainInk).comma(n) end
function T.board(word,week:boolean,kit:string?):string return if word.id=="kit" then "Kit_"..tostring(kit) elseif week and word.week then word.week else word.id end
-- His own number on that table, as his own village knows it; nil: it does not.
function T.known(word,week:boolean,kits):number?
	local k=if type(kits)=="table" then kits else {}
	local r=if type(k.ranked)=="table" then k.ranked else {}
	if word.id=="Rating" then return if (r.games or 0)>0 then r.rating else nil end
	if week and word.week then return nil end
	if word.id=="Wins" then return r.wins elseif word.id=="Run" then return r.best end
	if word.id=="kit" then local kit=Board.kitOf(k);return kit and k.mastery and k.mastery[kit] or nil end
	if word.id=="Merit" then return type(k.merit)=="table" and k.merit.points or nil end
	if word.id=="Exam" then return type(k.exam)=="table" and k.exam.best or nil end
	if word.id=="Rooftops" then return k.race end
	return nil
end
-- His own line, for when he is not among the first ten: {rank, value, text, note}. `place`: {his place, his number}, which the
-- server says when he is among the first hundred. `note`: what he lacks, or what would put him there.
function T.own(word,week:boolean,kits,rows:{any},place:{number}?):any
	local weekly=week and word.week~=nil
	local value=place and place[2] or T.known(word,week,kits)
	local race=word.id=="Rooftops"
	local out={rank=place and place[1],value=value,note=if weekly then word.once else word.one}
	if (value or 0)==0 then
		-- (everyone starts from a thousand; nothing done is not a number)
		out.value=if word.id=="Rating" then 1000 else nil
		return out
	end
	if race then out.text=Solo.clock(value) end
	if word.id=="Rating" then
		if weekly and not place then return out end
		local to=Board.rank(kits)
		out.note=if to.next then T.comma(to.need).." more to "..F.named(to.next) else "The highest rank there is"
		return out
	end
	local last=rows[Boards.ROWS]
	local gap=if not last then 0 elseif race then value-last.value else last.value-value
	out.note=if gap<=0 then nil elseif race then string.format("%.1f s behind the tenth",math.max(.1,gap/100)) else T.comma(gap+1).." more to the first ten"
	return out
end
-- The first three, and the lines beside them: those who come after, his own always there (in its place, or the last one).
-- A line: {rank, id, name, value, text, you, note}.
function T.split(rows:{any},me:number?,own:any?):({any},{any})
	local three,list={},{}
	local mine=nil
	for i,row in rows do
		local q={rank=row.rank or i,id=row.id,name=row.name,value=row.value,text=row.text,you=me~=nil and row.id==me}
		if q.you then mine=i end
		if i<=3 then three[i]=q else table.insert(list,q) end
	end
	-- (his own keeps what he lacks beside it, wherever it is)
	if mine and own and mine>3 then list[mine-3].note=own.note end
	local last=nil
	if not mine then last=own and {you=true,rank=own.rank,value=own.value,text=own.text,note=own.note,id=me} or nil elseif mine-3>T.LINES then last=list[mine-3] end
	while #list>(if last then T.LINES-1 else T.LINES) do table.remove(list) end
	if last then table.insert(list,last) end
	return three,list
end
-- As it is written: a clock as it is, a number counted up (`k`: 0..1); nothing: he has none yet.
function T.value(q,k:number?,unit:string?):string
	if q.text then return q.text end
	if not q.value then return "" end
	return T.comma(q.value*(k or 1))..(unit or "")
end

-- ------------------------------------------------------------------ making
local MID={TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0)}
local END={TextXAlignment=Enum.TextXAlignment.Right,AnchorPoint=Vector2.new(1,0)}
local function held(how,z,name) local o=table.clone(how);o.ZIndex=z;o.Name=name;return o end
function T.new(page)
	local root=K.make("Frame",page.root,{Name="DuelTables",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Tables",brush={"sp_settings",-.10,.30,.74},at=1,week=false,posts={},lines={},words={},other=nil},T)
	for i=1,3 do
		local p={}
		p.stroke=I.shape(root,"trait",T.BLUE,{Name="Stroke"..i,AnchorPoint=Vector2.new(.5,.5),Rotation=90,ZIndex=3})
		p.head=Cast.head(root,4)
		p.name=F.words(root,19,"strong",C.ivory,held(MID,8,"First"..i));p.value=F.words(root,25,"strong",T.TONES[i],held(MID,8,"Has"..i))
		self.posts[i]=p
	end
	for i,q in T.WORDS do
		self.words[i]={word=F.words(root,21,"strong",T.DIM,{Name="Count_"..q.id,ZIndex=6}),button=page:press("Count"..i,function() self:turn(i) end,root)}
		pcall(function() self.words[i].button.SelectionGained:Connect(function() self:turn(i) end) end)
	end
	self.under=I.shape(root,"ligne",C.ivory,{Name="CountUnder",ZIndex=6})
	self.when=F.words(root,20,"half",T.PALE,held(END,6,"When"));self.whenLine=I.shape(root,"ligne",T.PALE,{Name="WhenLine",ZIndex=6});self.whenButton=page:press("When_",function() self:second() end,root)
	self.linen=Pan.new(root,T.LINEN,3)
	for i=1,T.LINES do
		local l={}
		l.place=F.words(root,24,"strong",C.ivory,held(MID,8,"Place"..i));l.head=Cast.head(root,4)
		l.name=F.words(root,23,"strong",C.ivory,{Name="Who"..i,ZIndex=8});l.value=F.words(root,24,"strong",C.ivory,held(END,8,"What"..i));l.note=F.words(root,17,"half",T.SOFT,held(END,8,"Lacks"..i))
		self.lines[i]=l
	end
	self.none={F.words(root,23,"strong",C.ivory,{Name="Nobody",Text="Nobody yet",ZIndex=6}),F.words(root,17,"body",T.PALE,{Name="Nobody_",ZIndex=6})}
	self.button=self.words[1].button
	return self
end

-- ------------------------------------------------------------------ what is told
-- (`sample`: the tour of the screens, where nobody else is there: Client/DevTour)
T.sample=nil
function T.read():{[string]:any} return T.sample or Boards.read() end
-- The table's own writing, to know when it has changed (read from the server's folder every other second, not decoded).
function T.raw(id:string):string?
	local out=nil
	if T.sample then return id end
	pcall(function() out=game:GetService("ReplicatedStorage").NinjaDuelBoards[id].Value end)
	return out
end
function T:fill(kits)
	self.kits=kits
	local word=T.WORDS[self.at]
	local kit=Board.kitOf(kits)
	local id=T.board(word,self.week,kit)
	self.id=id
	self.was=T.raw(id);self.askedAt=os.clock()
	local board=T.read()[id]
	local rows=board and board.rows or {}
	local me=nil
	pcall(function() me=Players.LocalPlayer.UserId end)
	local place=board and type(board.places)=="table" and me and board.places[tostring(me)] or nil
	local three,list=T.split(rows,me,T.own(word,self.week,kits,rows,place))
	self.three,self.list,self.empty,self.unit=three,list,#rows==0,word.unit
	-- (a server is allowed few readings a minute: a table nobody has read yet is not an empty one)
	self.unread=board==nil and (kit~=nil or word.id~="kit")
	if self.unread and list[1] and word.id~="Rating" then list[1].note=nil end
	self.other=if word.week then (if self.week then "All time" else "This week") else nil
	local function head(h,q)
		h:who(if not q then nil elseif q.you then {me=true} elseif q.id then {user=q.id} else nil)
		if q and not q.you and q.id then h.mood=require(script.Parent.DuelPeople).mood({id=q.id}) else h.mood=nil end
		h.box.Visible=q~=nil
	end
	for i,p in self.posts do
		local q=three[T.ORDER[i]]
		p.q=q;head(p.head,q)
		p.name.Visible=q~=nil;p.value.Visible=q~=nil
	end
	for i,l in self.lines do
		local q=list[i]
		l.q=q;head(l.head,q)
		local ink=if q and q.you then C.ink else C.ivory
		for _,g in {l.place,l.name,l.value} do g.TextColor3=ink;g.Visible=q~=nil end
		l.note.Visible=q~=nil and q.note~=nil
	end
	self.page.laid=nil
end
-- Another thing is counted; or another time.
function T:turn(i:number)
	if i==self.at or not T.WORDS[i] then return end
	self.at=i;self.week=false
	self.button=self.words[i].button
	self.since=os.clock()
	K.sound("brush")
	self:fill(self.kits)
end
function T:move(x:number,_y:number) if x~=0 then self:turn(math.clamp(self.at+x,1,#T.WORDS)) end end
function T:second()
	if not T.WORDS[self.at].week then return end
	self.week=not self.week
	self.since=os.clock()
	K.sound("paper")
	self:fill(self.kits)
end
function T:leave()
	self.root.Visible=false
	for _,list in {self.posts,self.lines} do for _,q in list do q.head:who(nil) end end
end

-- ------------------------------------------------------------------ places
function T:lay(L)
	local M=if L.phone then T.PHONE else T.WIDE
	local px,size,put,right,low=L.px,L.size,L.put,L.right,L.low
	self.L,self.M=L,M
	local function fit(t,said,z,wide) if K.fit(t,said,z,wide) then self.again=true end end
	-- the podium: from the left (a little further on a wider window), standing on the foot
	local more=math.max(0,L.view.X-L.M.w*L.u)*.3
	for i,p in self.posts do
		local q=M.podium[i]
		p.x=px(q[1]+M.w/2)+more;p.tall=px(q[2]);p.base=low(M.base)
		if p.q then
			local said=if p.q.you then "You" else p.q.name or "?"
			-- (a phone has room for one word of it)
			if L.phone and not p.q.you then said=string.match(said,"(%S+)$") or said end
			fit(p.name,said,size(M.name[2]),px(M.w-10));p.valueSize=size(M.value[2])
		end
	end
	-- what is counted
	local W=M.words
	local ts=size(W[3])
	local wide={};for i,q in self.words do q.word.Text=if L.phone then T.WORDS[i].phone or T.WORDS[i].name else T.WORDS[i].name;q.word.TextSize=ts;wide[i]=q.word.TextBounds.X end
	local word=T.WORDS[self.at]
	local when=if word.weekly or self.week then "This week" else "All time"
	put(self.when,right(M.when[1]),px(M.when[2]),size(M.when[3]),when)
	local whenFrom=right(M.when[1])-self.when.TextBounds.X
	local at=require(script.Parent.DuelPage).stepsOf(right(W[1]),wide,function(i) return #self.words[i].word.Text*px(W[3]*.56)+px(W[4]) end,whenFrom-px(if L.phone then 10 else 24))
	-- (the page's own words are just above on a small phone: what is pressed here begins where they end)
	local over=self.page.tabWords[1].button
	local ceiling=over.Position.Y.Offset+over.Size.Y.Offset
	-- (each is pressed as far as the middle of what separates it from the next; « Kit » is short: it takes from its neighbours what
	-- a finger needs)
	local cut={[0]=at[1]-12}
	for i=1,#at do local ends=at[i]+wide[i];cut[i]=if at[i+1] then (ends+at[i+1])/2 else ends+math.min(12,(whenFrom-ends)/2) end
	for i=1,#at do local lacks=K.LEAST.touch-(cut[i]-cut[i-1]);if lacks>0 then cut[i-1]-=lacks/2;cut[i]+=lacks/2 end end
	for i,q in self.words do
		local on=i==self.at
		put(q.word,at[i],px(W[2]),ts);q.word.TextColor3=if on then C.ivory else T.DIM
		local tall=math.max(px(44),K.LEAST.touch)
		q.button.Position=UDim2.fromOffset(cut[i-1],math.max(ceiling,px(W[2])-ts*.4-tall/2));q.button.Size=UDim2.fromOffset(cut[i]-cut[i-1],tall)
		if on then self.under.Position=UDim2.fromOffset(at[i]-px(3),px(W[2]+W[6]));self.under.Size=UDim2.fromOffset(math.max(wide[i]+px(8),px(#q.word.Text*W[3]*.56+8)),px(W[5])) end
	end
	-- its time: where there is another one, it can be pressed
	self.whenButton.Visible=self.other~=nil
	-- (Q says it at the foot; a phone has no foot: the word itself shows it can be pressed)
	self.whenLine.Visible=self.other~=nil and L.phone
	self.whenLine.Position=UDim2.fromOffset(whenFrom-2,px(M.when[2]+3));self.whenLine.Size=UDim2.fromOffset(self.when.TextBounds.X+4,math.max(3,px(4)))
	local wf=math.max(whenFrom-12,cut[#at])
	self.whenButton.Position=UDim2.fromOffset(wf,math.max(ceiling,px(M.when[2])-size(M.when[3])*.36-24));self.whenButton.Size=UDim2.fromOffset(math.max(44,right(M.when[1])+12-wf),48)
	-- the lines
	local R=M.list
	local x0=right(R[1])
	local step=px(R[3])
	self.linenOn=false
	for i,l in self.lines do
		local q=l.q
		if q then
			local y=px(R[2])+(i-1)*step+(if not q.you then 0 elseif i==T.LINES then px(R[4]) elseif i==1 then px(R[5]) else 0)
			l.y=y
			put(l.place,x0+px(M.place[1]),y+px(M.place[2]),size(M.place[3]),if q.rank then tostring(q.rank) else "–")
			l.head:place(x0+px(M.head[1]),y+px(M.head[2]),px(M.head[3]))
			l.valueSize=size(M.what[3])
			put(l.value,x0+px(M.what[1]),y+px(M.what[2]),l.valueSize,T.value(q,1,self.unit))
			local ends=x0+px(M.what[1])-(if l.value.Text=="" then 0 else l.value.TextBounds.X+px(12))
			if q.note then
				-- (« 60 more to Jonin »: where it was drawn, nearer the name when the number is long, at the edge when there is none)
				put(l.note,if l.value.Text=="" then ends else math.min(x0+px(M.note[1]),ends),y+px(M.note[2]),size(M.note[3]),q.note)
				ends=l.note.Position.X.Offset-l.note.TextBounds.X-px(12)
			end
			local from=x0+px(M.who[1])
			fit(l.name,if q.you then "You" else q.name or "?",size(M.who[3]),ends-from);put(l.name,from,y+px(M.who[2]),l.name.TextSize)
			if q.you then self.linenOn=true;self.linen:lay(x0+px(M.linen[1]),y+px(M.linen[2]),px(M.linen[3]),px(M.linen[4]));self.linenAt=i end
		end
	end
	for _,t in self.none do t.Visible=self.empty end
	if self.empty then
		put(self.none[1],x0,px(R[2])+px(M.who[2]),size(M.who[3]),if self.unread then "Still being counted" else "Nobody yet")
		put(self.none[2],x0,px(R[2])+px(M.who[2])+math.max(px(if L.phone then 19 else 30),size(M.note[3])*1.1),size(M.note[3]),if self.unread then "It comes within a minute or two" else T.WORDS[self.at].none)
		-- (his own line leaves them their room)
		if self.list[1] then
			local l=self.lines[1];local dy=2*step-(l.y-px(R[2]))
			for _,g in {l.place,l.name,l.value,l.note} do g.Position+=UDim2.fromOffset(0,dy) end
			l.y+=dy;l.head:place(x0+px(M.head[1]),l.y+px(M.head[2]),px(M.head[3]));self.linen:lay(x0+px(M.linen[1]),l.y+px(M.linen[2]),px(M.linen[3]),px(M.linen[4]))
		end
	end
	self.told_=self:seal();self.rest=false
end
function T:seal():string
	local t={math.floor(self.when.TextBounds.X)}
	for _,q in self.words do table.insert(t,math.floor(q.word.TextBounds.X)) end
	for _,l in self.lines do if l.q then table.insert(t,math.floor(l.note.TextBounds.X)) end end
	return table.concat(t,"|")
end

-- ------------------------------------------------------------------ what moves
T.REST=1.1 -- s after which nothing comes any more
function T:step(t:number,dt:number)
	local L,M=self.L,self.M
	if not L then return end
	local now=os.clock()
	-- (the server writes the tables again every minute)
	if now-(self.askedAt or 0)>T.TIME.again then
		self.askedAt=now
		if T.raw(self.id)~=self.was then self:fill(self.kits) return end
	end
	if self.again or self:seal()~=self.told_ then self.again=nil;self.page.laid=nil end
	if self.rest then
		for _,list in {self.posts,self.lines} do for _,q in list do if q.q then q.head:step(now) end end end
		return
	end
	local ease=self.page.ease
	local s=if self.page.still then 99 else math.min(t,now-(self.since or 0))
	-- the strokes rise from their foot, each with its head on it; what is counted is counted up
	for i,p in self.posts do
		local k=ease(s,.04+(i-1)*T.TIME.apart,T.TIME.rise)
		local h=p.tall*(.12+.88*k)
		local w=L.px(M.w)
		p.stroke.Size=UDim2.fromOffset(h*T.STROKE[1],w*T.STROKE[2]);p.stroke.Position=UDim2.fromOffset(p.x+w*T.STROKE[3],p.base-h/2)
		p.stroke.ImageTransparency=1-math.min(1,k*2)*(if p.q then 1 else .4)
		if p.q then
			local top=p.base-h
			p.head:place(p.x,top-L.px(M.disc)*.42,L.px(M.disc));p.head:see(ease(s,.10+(i-1)*T.TIME.apart,.2))
			L.put(p.name,p.x,top+L.px(M.name[1]),p.name.TextSize);L.put(p.value,p.x,top+L.px(M.value[1]),p.valueSize,T.value(p.q,ease(s,.16+(i-1)*T.TIME.apart,T.TIME.roll),self.unit))
			local read=1-ease(s,.16+(i-1)*T.TIME.apart,.2)
			p.name.TextTransparency=read;p.value.TextTransparency=read
			p.head:step(now)
		end
	end
	for i,l in self.lines do if l.q then
		local k=ease(s,.12+(i-1)*.04,.2)
		for _,g in {l.place,l.name,l.value,l.note} do g.TextTransparency=1-k end
		l.value.Text=T.value(l.q,ease(s,.12+(i-1)*.04,T.TIME.roll),self.unit)
		l.head:see(k);l.head:step(now)
		if l.q.you then self.linen:see(k) end
	end end
	if not self.linenOn then self.linen:see(0) end
	local come=ease(t,.12,.2)
	for _,q in self.words do q.word.TextTransparency=1-come end
	self.under.ImageTransparency=1-ease(s,.05,.18)*come;self.when.TextTransparency=1-come;self.whenLine.ImageTransparency=1-.6*come
	for _,q in self.none do q.TextTransparency=1-ease(s,.12,.22) end
	self.rest=t>T.REST and s>T.REST
end
return T
