-- (DEV 27/12, the DESIGN's V8: maquettes/a-integrer/tournoi*.svg) The tournament: eight set out at the foot of the hill, one goes
-- through the gate. « Chaque match gagné éclaire un bout de chemin. » A part of Client/CupInk.
--   What the server says of it (Server/Tournament, `view`) is read in H.read; the way that has just been won is painted, his first,
--   the others' after it. Two heads that are to meet: a disc between them, pressed to watch them (or to fight, if one is his).
--   part:fill(), :lay(L), :step(t,dt), :go(), :second(), :leave(), .button, .other
-- Presentation only: the server decides.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local KitTexts=require(Shared.KitTexts)
local Shop=require(Shared.Shop)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Cast=require(script.Parent.PageCast)
local C=I.C
local H={}
H.__index=H

-- ------------------------------------------------------------------ the mock-ups' places
--   seats  the first head, the step to the next, their height, a disc; mids: the height of the four in the middle, a disc; tops: of
--          the two under the gate, a disc to play, a head there; peak: where the way ends; door: the head that goes through
--   elbow  how far before its end a way turns: from the foot, from the middle, from the top; thick: a way, one that is won
--   gate   x, y, side; brush: x, y, side, how much of it is seen; name: how far under a head (parts of its disc), size
--   round, week: x, baseline, size (on a phone: where the gate's brush begins, a row's height); gains: x, y, step, a sign, where the word stands from it, size
--   next, foe: right end, baseline, size; line: the same and a row's height, what the other says; go: x, y, w, h, size; key: right end, y, side
H.WIDE={seats={130,191,708,112},mids={540,84},tops={404,56,84},peak=326,door={246,116},elbow={20,18,8,10},thick={9,12},k=1.5,gate={610,-6,380},brush={395,-90,810,.55},name={.80,19},
	round={66,142,20},week={66,186,18},gains={66,226,42,30,44,24,19},next={1536,86,19},foe={1536,122,26},line={1536,244,18,24},go={1240,146,318,66,23},key={1230,166,28}}
H.PHONE={seats={54,105,318,58},mids={232,44},tops={172,32,44},peak=140,door={112,50},elbow={10,8,8,2},thick={5,8},k=3,gate={334,-12,176},brush={246.5,-39,351,.55},name={.82,13.5},
	round={77,58,13,308,16},foe={828,28,14},go={636,40,196,50,16},watch={828,112,14}}
H.MINE=1.12     -- his own head, of the others'
H.WAY,H.WON,H.OFF,H.ON,H.GREY=Color3.fromHex("#42507F"),C.ivory,Color3.fromHex("#3A4676"),Color3.fromHex("#8FA3DA"),Color3.fromHex("#26315C")
H.PALE,H.DIM,H.BRUSH=Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#4A66B8")
H.OUT=.45       -- how much is seen of the face of one who has lost
H.TIME={paint=.5,head=.2,turn=.18}
H.AFTER=.35     -- s between the way he has won and the others'
H.ASKS={.5,3}   -- s after his own is painted, the others' matches are settled; s before it is asked again
H.ROW=1.08      -- a row of a name in two, of its size
H.PACE=.5       -- s between two looks at a head that is not his, nor the next one's
H.SENT=2        -- s a press holds, while the server makes the arena
H.THUMB=46
H.APART=8       -- px between two names
H.FOOT=5        -- px under the last row of names, at least
H.REST=1.1
-- The seats as the server gives them out (Server/Tournament.Seats), before anybody has entered.
H.SEATS={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"}
H.ROUNDS={"Quarter-finals","Semi-finals","The final"}

-- ------------------------------------------------------------------ pure
function H.round(m:number):number return if m<=4 then 1 elseif m<=6 then 2 else 3 end
-- The two seats a match opposes (nil: nobody knows yet).
function H.pair(w:any,m:number):(number?,number?)
	if m<=4 then return 2*m-1,2*m elseif m==5 then return w[1],w[2] elseif m==6 then return w[3],w[4] end
	return w[5],w[6]
end
-- What the hill shows of it: who is out, each stretch of the way that is won, his own match, the first he can watch, whether the
-- others of a round he is through with are still to be settled.
--   ways: {[1..8]: from a seat, [9..12]: from the middle, [13..14]: from under the gate} -> won or not
function H.read(cup:any):any
	local w=cup.winners or {}
	local out={lost={},lostAt={},ways={},won=w,me=cup.me,over=cup.over==true,out=cup.out==true,champion=cup.champion}
	for m=1,7 do
		local a,b=H.pair(w,m)
		if w[m] then for _,s in {a or 0,b or 0} do if s~=0 and s~=w[m] then out.lost[s]=true;out.lostAt[s]=m end end end
	end
	for i=1,8 do out.ways[i]=w[(i+1)//2]==i end
	for m=1,4 do out.ways[8+m]=w[m]~=nil and w[4+(m+1)//2]==w[m] end
	for k=1,2 do out.ways[12+k]=w[4+k]~=nil and w[7]==w[4+k] end
	local own=cup.own
	out.own=own;out.foe=own and own.foe or nil
	out.round=if own then H.round(own.match) elseif cup.next then H.round(cup.next.match) else 3
	local done={}
	for m=1,7 do if w[m]==cup.me then done[H.round(m)]=true end end
	if not out.over and not out.out then
		for m=1,7 do
			local a,b=H.pair(w,m)
			if not w[m] and a and b and a~=cup.me and b~=cup.me then
				out.watch=out.watch or m
				if done[H.round(m)] then out.owed=true end
			end
		end
	end
	return out
end
-- « The Avenger », « the Avenger » in a line, « Avenger » under a head.
function H.name(id:string?,how:string?):string
	local t=require(script.Parent.PageMenu).words(KitTexts.name(id))
	if how=="line" then return (string.gsub(t,"^The ","the ")) elseif how=="short" then return (string.gsub(t,"^The ","")) end
	return t
end
-- (pure) The eight's names, each in one row or, where two would touch, one of them in two; whether any is in two.
--   `wide(t)`: its width (px), `room`: between the middles of two neighbours, less what keeps them apart
function H.rows(seats:{string}?,me:number?,wide:(string)->number,room:number):({{string}},boolean)
	local out,long={},{}
	for i,id in seats or {} do out[i]={if i==me then "You" else H.name(id,"short")};long[i]=wide(out[i][1]) end
	local two=false
	-- (the longer of the two that can be, first)
	local function cut(i:number):boolean
		local a,b=string.match(out[i][1],"^(%S+) (.+)$")
		if not a or out[i][2] then return false end
		out[i]={a,b};long[i]=math.max(wide(a),wide(b));two=true
		return true
	end
	for i=1,#out-1 do
		for _=1,2 do
			if (long[i]+long[i+1])/2<=room then break end
			local first,other=i,i+1;if long[i+1]>long[i] then first,other=i+1,i end
			if not cut(first) then cut(other) end
		end
	end
	return out,two
end
-- « Sunday at 9 pm », by his own clock; `left`: how many seconds from now.
local DAYS={"Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"}
function H.when(now:number,left:number):string
	-- (its clock may be a second early: to the nearest five minutes)
	local d=os.date("*t",(now+left+150)//300*300)
	local h=d.hour%12
	return DAYS[d.wday].." at "..(if h==0 then 12 else h)..(if d.min>0 then string.format(":%02d",d.min) else "")..(if d.hour<12 then " am" else " pm")
end
-- What is told of the week: {alone, behind another word, alone on a phone}, nil when there is nothing to tell.
function H.week(exam:any,now:number):{string}?
	if type(exam)~="table" or exam.enabled==false or type(exam["in"])~="number" then return nil end
	local t=H.when(now,exam["in"])
	if exam.open then return {"It closes on "..t,"closes "..t,"Closes "..t} end
	return {"The week's best are picked from "..t,"ranked from "..t,"Ranked from "..t}
end
-- What it brings, or has brought him: {{sign, words}}.
function H.gains(cup:any):{any}
	local r=cup.reward
	if r and ((r.ryo or 0)>0 or (r.amount or 0)>0) then
		local out={}
		if cup.champion==cup.me then table.insert(out,{"trophy","Champion of the week"}) end
		if (r.ryo or 0)>0 then table.insert(out,{"shop","+"..r.ryo.." Ryō"}) end
		if (r.amount or 0)>0 then table.insert(out,{"techniques","+"..r.amount.." mastery"}) end
		return out
	end
	return {{"trophy","A title for the week"},{"shop",Shop.Ryo.Champion.." Ryō, "..Shop.Ryo.Finalist.." for the finalist"}}
end

-- ------------------------------------------------------------------ the ways
-- (their shapes, once for each of the two drawings: the left one, the right one is its mirror)
local function shaped(name:string,way,thick:number,k:number):{number}
	local q={way=way,thick=thick,a=.8,b=.9,k=k}
	local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
	for _,d in I.along(q,1) do x0,y0,x1,y1=math.min(x0,d[1]-d[3]),math.min(y0,d[2]-d[3]),math.max(x1,d[1]+d[3]),math.max(y1,d[2]+d[3]) end
	x0-=1;y0-=1
	for i,p in way do way[i]=p-Vector2.new(x0,y0) end
	q.w,q.h=x1+1-x0,y1+1-y0
	I.brushed(name,q)
	return {x0,y0,q.w,q.h}
end
function H.ways(M,name:string)
	if M.shapes then return M.shapes end
	local s,e=M.seats,M.elbow
	local x1,xm,xt,mid=s[1],s[1]+s[2]/2,s[1]+s[2]*1.5,s[1]+s[2]*3.5
	local out={mid=mid}
	for i,on in {"","_on"} do
		local T=M.thick[i]
		out["a"..on]=shaped("way_a"..name..on,{Vector2.new(x1,s[3]-s[4]/2),Vector2.new(x1,M.mids[1]+e[1]),Vector2.new(xm,M.mids[1])},T,M.k)
		out["b"..on]=shaped("way_b"..name..on,{Vector2.new(xm,M.mids[1]),Vector2.new(xm,M.tops[1]+e[2]),Vector2.new(xt,M.tops[1])},T,M.k)
		out["c"..on]=shaped("way_c"..name..on,{Vector2.new(xt,M.tops[1]),Vector2.new(xt,M.peak+e[3]),Vector2.new(mid,M.peak-e[4])},T,M.k)
	end
	M.shapes=out
	return out
end
-- (pure) Which shape the i-th way has, where it starts, whether it is the mirror of the drawn one.
function H.wayOf(M,i:number):(string,number,boolean)
	local s=M.seats
	if i<=8 then return "a",s[1]+(i-1)*s[2],i%2==0 elseif i<=12 then return "b",s[1]+s[2]*(.5+(i-9)*2),(i-8)%2==0 end
	return "c",s[1]+s[2]*(1.5+(i-13)*4),i==14
end

-- ------------------------------------------------------------------ making
function H.new(page)
	local root=K.make("Frame",page.root,{Name="CupHill",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Hill",ways={},feet={},mids={},tops={},gains={},known={},s0=-9},H)
	-- (behind everything: the gate at the end of the way, on its brush)
	self.brush_=I.draw(page.ground,"sp_map",H.BRUSH,{Name="GateBrush",ZIndex=3});self.gate=I.draw(page.ground,"map",nil,{Name="Gate",ZIndex=4})
	for i=1,14 do
		local q={}
		for _,n in {"way","won"} do q[n]=I.draw(root,"disc",if n=="won" then H.WON else H.WAY,{Name=n,Visible=false,ZIndex=if n=="won" then 3 else 2}) end
		q.fade=K.make("UIGradient",q.won,{});q.part=0
		self.ways[i]=q
	end
	local function head(z) local h=Cast.head(root,z,{color=H.ON});h.box.Visible=false;return h end
	for i=1,8 do
		local q={head=head(6)}
		for _,n in {"name","under"} do q[n]=F.words(root,19,"strong",C.ivory,{Name=(if n=="name" then "Name" else "Under")..i,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=7}) end
		self.feet[i]=q
	end
	-- a place where two meet: a disc with the duel's sign, then the head of the one who has won
	local function meeting(m) return {match=m,disc=I.draw(root,"disc",H.GREY,{Name="Meeting"..m,ZIndex=4}),sign=I.sign(root,"duels",10,C.ivory,{ZIndex=5}),head=head(6),born={x=0,v=0},
		button=page:press("Meet"..m.."_",function() self:meet(m) end,root)} end
	for m=1,4 do self.mids[m]=meeting(m) end
	for k=1,2 do self.tops[k]=meeting(4+k) end
	self.door={match=7,head=head(8),born={x=0,v=0}}
	self.roundWord=F.words(root,20,"half",H.PALE,{Name="Round",ZIndex=6});self.weekWord=F.words(root,18,"body",H.PALE,{Name="Week",ZIndex=6})
	for i=1,3 do self.gains[i]={sign=I.sign(root,"trophy",10,C.ivory,{ZIndex=6}),word=F.words(root,19,"half",C.ivory,{Name="Gain"..i,ZIndex=6})} end
	self.next=F.words(root,19,"half",H.PALE,{Name="Next",ZIndex=6});self.foe=F.words(root,26,"strong",C.ivory,{Name="Foe",ZIndex=6});self.lines={};for i=1,2 do self.lines[i]=F.words(root,18,"body",H.PALE,{Name="Line"..i,ZIndex=6}) end
	self.red=I.shape(root,"trait",C.red,{Name="Go",ZIndex=8});self.redWord=F.words(root,23,"strong",Color3.new(1,1,1),{Name="GoWord",ZIndex=9});self.redKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Go",function() self:go() end,root)
	self.watch=F.words(root,14,"half",H.PALE,{Name="Watch",ZIndex=6});self.watchButton=page:press("Watch",function() self:second() end,root)
	return self
end

-- ------------------------------------------------------------------ what is told
-- The one who sits there: his master, as he stands in the village; himself, his own body.
function H:who(seat:number?):any?
	local cup=self.cup
	if not seat or not cup then return nil end
	return if seat==cup.me then {me=true} else {master=cup.seats[seat]}
end
function H:fill()
	local page=self.page
	local cup=page.cup
	if not cup then return end
	local now=os.clock()
	local fresh=self.shown~=page.t0
	self.shown,self.cup,self.state=page.t0,cup,H.read(cup)
	local s=self.state
	-- (what he has already seen of it is there at once, his duel in between; what has been won since is painted. Of another
	-- tournament, or of one he comes to on its way, his own only)
	local old=self.known
	if old.of~=cup.seats[cup.me] then old=nil else for m=1,7 do if old[m] and old[m]~=s.won[m] then old=nil;break end end end
	local later=0
	for i,q in self.ways do
		local won=s.ways[i]
		local m=if i<=8 then (i+1)//2 elseif i<=12 then 4+(i-7)//2 else 7
		local seen=old~=nil and old[m]~=nil
		if won and not (q.at and seen) then
			-- (his own first, the others' after it)
			local mine=s.won[m]==cup.me
			q.at=if seen or (fresh and old==nil and not mine) then -9 else now+(if fresh then .25 else 0)+(if mine then 0 else H.AFTER)
			if q.at>0 then later=math.max(later,q.at-now) end
		elseif not won then q.at=nil end
	end
	self.known={of=cup.seats[cup.me]};for m=1,7 do self.known[m]=s.won[m] end
	for i,q in self.feet do q.head:who(self:who(i));q.head.pace=if i==cup.me or i==s.foe then nil else H.PACE end
	for _,list in {self.mids,self.tops,{self.door}} do for _,q in list do
		local seat=s.won[q.match]
		if q.seat~=seat then q.seat=seat;q.head:who(self:who(seat));q.born.x,q.born.v=0,0 end
		q.head.pace=if seat==cup.me then nil else H.PACE
		q.came=seat and self:reached(q.match) or nil
	end end
	-- (the others of a round he is through with are settled once his own way is painted)
	self.settle=if s.owed then now+math.max(later,H.TIME.paint)+H.ASKS[1] else nil
	self:say()
	self.asked=nil
	self.s0=if fresh then page.t1 else now
	self.rest=false;page.laid=nil
end
-- When the way to a meeting is painted: the head of who has won it comes then.
function H:reached(m:number):number
	local at=-9
	for i,q in self.ways do
		local to=if i<=8 then (i+1)//2 elseif i<=12 then 4+(i-7)//2 else 7
		if to==m and q.at then at=math.max(at,q.at+(if q.at>0 then H.TIME.paint else 0)) end
	end
	return at
end
-- The words, for the state it is in.
function H:say()
	local cup,s=self.cup,self.state
	local page=self.page
	local function named(seat,how) return H.name(cup.seats[seat],how) end
	local said={round=H.ROUNDS[s.round]}
	local kits=page.screen and page.screen.ui and page.screen.ui.kits
	local week=H.week(kits and kits.exam,os.time())
	said.week=week
	if s.over and s.champion==cup.me then
		said.round="You went through the gate"
		local waits=page.waits==true
		said.next=if waits then "Its host comes down to face you" else "Champion of the week"
		said.foe=if waits then "The Ōtsutsuki, two rounds" else "All eight, and you are the one"
		said.red=if waits then "Face the Ōtsutsuki" else "Enter again"
		said.back="Back to the village"
	elseif s.over or s.out then
		said.round="Out in "..({"the quarter-finals","the semi-finals","the final"})[H.round(s.lostAt[cup.me] or 1)]
		said.next="Through the gate"
		said.foe=if s.champion then named(s.champion) else ""
		said.red="Try again";said.back="Back to the village"
	else
		said.back="Leave the tournament"
		if s.foe then
			said.next="Next, for you";said.foe=named(s.foe);said.red="Fight "..named(s.foe,"line")
			said.line=s.own.line and "“"..s.own.line.."”" or nil
		end
		if s.watch then
			local a,b=H.pair(s.won,s.watch)
			said.watch="Watch "..named(a,"line").." and "..named(b,"line")
			-- (one other only: « the other one »)
			local n=0;for m=1,7 do local x,y=H.pair(s.won,m);if not s.won[m] and x and y and x~=cup.me and y~=cup.me then n+=1 end end
			said.short=if n==1 then "Watch the other one" else "Watch another one"
		end
	end
	self.said=said
	self.other=said.watch
	page.backWord.Text=said.back
end
-- ------------------------------------------------------------------ what he does
-- (once: until the server has answered, or has not)
function H:ask(sound:string,action:string,q:any)
	local now=os.clock()
	if self.asked and now-self.asked<H.SENT then return end
	self.asked=now;self.rest=false
	K.sound(sound)
	self.page.screen.send(action,q)
end
function H:go()
	local s,cup=self.state,self.cup
	if not s or not self.said.red then K.sound("wood") return end
	if s.over or s.out then
		if self.page.waits==true then self:ask("brush","StoryFinal",{page=true}) else self:ask("brush","CupStart",{player=cup.seats[cup.me]}) end
	else self:ask("brush","CupFight",{match=s.own.match}) end
end
-- Two of the others: watched.
function H:second()
	local s=self.state
	if not s or not s.watch then return end
	self:ask("paper","CupFight",{match=s.watch})
end
-- A place where two are to meet.
function H:meet(m:number)
	local s,cup=self.state,self.cup
	if not s or s.won[m] or s.over or s.out then return end
	local a,b=H.pair(s.won,m)
	if not a or not b then return end
	self:ask(if a==cup.me or b==cup.me then "brush" else "paper","CupFight",{match=m})
end
function H:leave()
	self.root.Visible=false;self.brush_.Visible=false;self.gate.Visible=false
	for _,h in self:heads() do h:who(nil) end
	self.state,self.shown=nil,nil
	for _,q in {self.mids,self.tops,{self.door}} do for _,x in q do x.seat=nil end end
end
function H:heads():{any}
	local out={}
	for _,q in self.feet do table.insert(out,q.head) end
	for _,list in {self.mids,self.tops,{self.door}} do for _,q in list do table.insert(out,q.head) end end
	return out
end

-- ------------------------------------------------------------------ places
function H:measured():number return math.floor(self.redWord.TextBounds.X+self.foe.TextBounds.X+self.next.TextBounds.X+self.lines[1].TextBounds.X+self.lines[2].TextBounds.X+self.watch.TextBounds.X) end
function H:starts(L):number return if L.phone then L.px(H.PHONE.gate[1]) else L.px(H.WIDE.brush[1]) end
function H:lay(L)
	local M=if L.phone then H.PHONE else H.WIDE
	self.L,self.M=L,M
	local px,size,put,right=L.px,L.size,L.put,L.right
	local s,said,cup=self.state,self.said,self.cup
	-- the names first: on a small window one of two words stands in two rows, and the hill leaves them the height it has
	local S,N=M.seats,M.name
	local ns=size(N[2])
	local names,rows=H.rows(cup and cup.seats,cup and cup.me,function(t) return I.wide(t,"strong")*ns*1.02 end,px(S[2])-H.APART)
	local foot=px(L.M.h-S[3]-S[4]*N[1])-(if rows then ns*H.ROW else 0)
	local lift=math.clamp(H.FOOT-foot,0,math.max(0,L.view.Y-px(L.M.h)))
	local function low(v:number):number return L.low(v)-lift end
	-- (the hill stands in the middle of a wide window, on its foot in a tall one)
	local over=(L.view.X-L.M.w*L.u)/2
	local function X(v:number):number return over+px(v) end
	self.brush_.Visible=true;self.gate.Visible=true
	local b,g=M.brush,M.gate
	self.brush_.Position=UDim2.fromOffset(L.off.X+X(b[1]),L.off.Y+low(b[2]));self.brush_.Size=UDim2.fromOffset(px(b[3]),px(b[3]*b[4]))
	local Art=require(script.Parent.InkArt).at.sp_map
	self.brush_.ImageRectOffset=Vector2.zero;self.brush_.ImageRectSize=Vector2.new(Art[2],Art[3]*b[4])
	self.gate.Position=UDim2.fromOffset(L.off.X+X(g[1]),L.off.Y+low(g[2]));self.gate.Size=UDim2.fromOffset(px(g[3]),px(g[3]))
	-- the ways
	local tag=if L.phone then "_s" else ""
	local shapes=H.ways(M,tag)
	for i,q in self.ways do
		local kind,from,mirror=H.wayOf(M,i)
		local start=if kind=="a" then M.seats[1] elseif kind=="b" then M.seats[1]+M.seats[2]/2 else M.seats[1]+M.seats[2]*1.5
		for n,on in {way="",won="_on"} do
			local box,name=shapes[kind..on],"way_"..kind..tag..on
			local label=q[n]
			if q.drawn~=tag then I.show(label,name) end
			local w,h=I.strokeSize(I.STROKES[name])
			label.ImageRectSize=Vector2.new(if mirror then -w else w,h);label.ImageRectOffset=Vector2.new(if mirror then w else 0,0)
			local rx=box[1]-start
			label.Size=UDim2.fromOffset(px(box[3]),px(box[4]));label.Position=UDim2.fromOffset(X(from+(if mirror then -rx-box[3] else rx)),low(box[2]))
		end
		q.drawn=tag
		-- (it is painted from where it starts to where it ends: up, then across)
		local box=shapes[kind.."_on"]
		q.lean=math.deg(math.atan2(-box[4],if mirror then -box[3] else box[3]))
		q.fade.Rotation=q.lean
	end
	-- the eight
	for i,q in self.feet do
		local mine=cup and i==cup.me
		local d=px(S[4]*(if mine then H.MINE else 1))
		q.x,q.y=X(S[1]+(i-1)*S[2]),low(S[3]);q.head:place(q.x,q.y,d)
		q.head:tint(if s and s.lost[i] then H.OFF else H.ON,mine)
		for r,t in {q.name,q.under} do
			t.Text=names[i] and names[i][r] or "";t.Visible=t.Text~=""
			put(t,q.x,low(S[3]+S[4]*N[1])+(r-1)*ns*H.ROW,ns);t.TextColor3=if s and s.lost[i] then H.DIM else C.ivory
		end
	end
	for j,list in {self.mids,self.tops} do
		local G=if j==1 then M.mids else M.tops
		for k,q in list do
			local d=if j==1 then px(G[2]) else px(G[2])
			q.x,q.y=X(S[1]+S[2]*(if j==1 then .5+(k-1)*2 else 1.5+(k-1)*4)),low(G[1])
			-- (a disc to play is smaller than the head that comes there)
			local small=px(M.tops[2])
			q.disc.Size=UDim2.fromOffset(small,small);q.disc.Position=UDim2.fromOffset(q.x-small/2,q.y-small/2)
			local z=math.max(small*.57,K.LEAST.sign*.8);q.sign.Size=UDim2.fromOffset(z,z);q.sign.Position=UDim2.fromOffset(q.x-z/2,q.y-z/2)
			q.big=if j==1 then d else px(G[3])
			q.head:place(q.x,q.y,q.big);q.head:tint(H.ON,cup~=nil and q.seat==cup.me)
			local t=math.max(small,H.THUMB);q.button.Size=UDim2.fromOffset(t,t);q.button.Position=UDim2.fromOffset(q.x-t/2,q.y-t/2)
			local a,c=nil,nil;if s then a,c=H.pair(s.won,q.match) end
			q.can=s~=nil and not s.won[q.match] and a~=nil and c~=nil and not s.over and not s.out
			q.button.Visible=q.can
		end
	end
	local door=self.door
	door.x,door.y=X(L.M.w/2),low(M.door[1]);door.head:place(door.x,door.y,px(M.door[2]));door.head:tint(H.ON,cup~=nil and door.seat==cup.me)
	if not said then return end
	-- the round, the week, what it brings
	local push=L.push or 0
	local R=M.round
	local under=self.page.under_ or 0 -- (his page's name went down under Roblox's own buttons)
	local week=said.week
	self.weekWord.Visible=week~=nil
	if L.phone then
		local x=if under>0 then px(L.M.disc[1]) else px(R[1])+push
		local z=size(R[3])
		local both=if week then said.round..", "..week[2] else said.round
		-- (in one line where the gate's brush leaves it the room, else in two)
		local fits=x+I.wide(both,"half")*z*1.02<=X(R[4])
		put(self.roundWord,x,px(R[2])+under,z,if fits then both else said.round)
		self.weekWord.Visible=week~=nil and not fits
		if self.weekWord.Visible then put(self.weekWord,x,px(R[2])+under+math.max(px(R[5]),z+3),z,week[3]) end
	else
		put(self.roundWord,px(R[1])+(if under>0 then 0 else push),px(R[2])+under,size(R[3]),said.round)
		if week then put(self.weekWord,px(M.week[1])+(if under>0 then 0 else push),px(M.week[2])+under,size(M.week[3]),week[1]) end
	end
	local G=M.gains
	local list=if G then H.gains(cup) else {}
	for i,q in self.gains do
		local e=list[i]
		q.sign.Visible=e~=nil;q.word.Visible=e~=nil
		if e then
			local x,y=px(G[1])+(if under>0 then 0 else push),px(G[2]+(i-1)*G[3])+under
			local at=require(script.Parent.InkArt).signs[e[1]]
			q.sign.ImageRectOffset=Vector2.new(at[1],at[2]);q.sign.Size=UDim2.fromOffset(px(G[4]),px(G[4]));q.sign.Position=UDim2.fromOffset(x,y)
			put(q.word,x+px(G[5]),y+px(G[6]),size(G[7]),e[2])
		end
	end
	-- the next one, for him
	local function ends(t,q,words)
		t.Visible=q~=nil and words~=nil and words~=""
		if t.Visible then put(t,0,px(q[2]),size(q[3]),words);t.Position=UDim2.fromOffset(right(q[1])-t.TextBounds.X,t.Position.Y.Offset) end
	end
	ends(self.next,M.next,said.next)
	ends(self.foe,M.foe,if L.phone and said.next=="Next, for you" then "Next, "..H.name(cup.seats[s.foe],"line") else said.foe)
	-- (what the other says before it: no further left than the gate's brush)
	local rows={}
	if M.line and said.line then
		local z=size(M.line[3])
		local function wide(t:string):number return I.wide(t,"body")*z*1.04 end
		local room=right(M.line[1])-X(M.brush[1]+M.brush[3])-px(16)
		rows=if wide(said.line)<=room then {said.line} else K.split(said.line,2,wide) or {said.line}
	end
	for i,t in self.lines do ends(t,M.line and {M.line[1],M.line[2]+(i-1)*M.line[4],M.line[3]},rows[i]) end
	-- the red, its key
	local B=M.go
	local up=said.red~=nil
	self.red.Visible=up;self.redWord.Visible=up;self.button.Visible=up;self.button.Active=up;self.button.Selectable=up
	local keyed=up and M.key~=nil and L.hand~="touch"
	self.redKey.cap.Visible=keyed
	if up then
		local z=size(B[5])
		self.redWord.Text=said.red;self.redWord.TextSize=z
		local w,x,mid=require(script.Parent.FightEnd).stroke(self.redWord.TextBounds.X,{right=right(B[1]+B[3]),w=px(B[3]),at=.455})
		self.red.Position=UDim2.fromOffset(x,px(B[2]));self.red.Size=UDim2.fromOffset(w,px(B[4]))
		put(self.redWord,mid-self.redWord.TextBounds.X/2,px(B[2]+B[4]*.63),z)
		local tall=math.max(px(B[4]),48);self.button.Position=UDim2.fromOffset(x,px(B[2]+B[4]/2)-tall/2);self.button.Size=UDim2.fromOffset(w,tall)
		if keyed then
			self.redKey.z=math.max(px(M.key[3]),self.page.KEY);self.redKey.for_=nil;F.write(self.redKey,if L.hand=="pad" then Controls.face("A") else "Enter")
			self.redKey.cap.Position=UDim2.fromOffset(x-px(B[1]-M.key[1])-self.redKey.cap.Size.X.Offset,px(M.key[2]+M.key[3]/2)-self.redKey.z/2)
		end
	end
	-- (on a phone: two of the others, in a word under the red)
	local W=M.watch
	self.watch.Visible=W~=nil and said.short~=nil;self.watchButton.Visible=self.watch.Visible
	if self.watch.Visible then
		ends(self.watch,W,said.short)
		local y=px(B[2]+B[4]/2)+math.max(px(B[4]),48)/2
		self.watchButton.Position=UDim2.fromOffset(self.watch.Position.X.Offset-10,y);self.watchButton.Size=UDim2.fromOffset(self.watch.TextBounds.X+20,44)
	end
	self.rest=false
end

-- ------------------------------------------------------------------ what moves
function H:step(t:number,dt:number)
	local page=self.page
	local s=self.state
	if not s then return end
	local still=page.still
	local now=os.clock()
	local ease=page.ease
	-- (the others' matches are settled: asked once his own way is painted, asked again if nothing comes)
	if self.settle and now>=self.settle then self.settle=now+H.ASKS[2];page.screen.send("CupOthers",{}) end
	-- the heads: his own and the next one's live; the others are looked at now and then
	for _,h in self:heads() do if h.of then h:step(now) end end
	if self.rest then return end
	local moving=t<=H.REST or now-self.s0<=H.REST
	local come=ease(t,.02,.24)
	self.brush_.ImageTransparency=1-.9*come;self.gate.ImageTransparency=1-ease(t,.06,.24)
	for i,q in self.ways do
		local v=ease(t,.08+((i-1)%2)*.02,.2)
		q.way.Visible=true;q.way.ImageTransparency=1-v
		local part=if not q.at then 0 elseif still or q.at<0 then 1 else math.clamp((now-q.at)/H.TIME.paint,0,1)
		if q.at and part<1 then moving=true end
		part=1-(1-part)^2
		q.won.Visible=part>0;q.won.ImageTransparency=1-v
		if q.part~=part and part>0 then
			q.part=part
			-- (its edge is a brush's: a little soft)
			q.fade.Transparency=if part>=1 then NumberSequence.new(0) else NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(math.clamp(part*.94,.001,.94),0),NumberSequenceKeypoint.new(math.clamp(part*.94+.05,.06,.995),1),NumberSequenceKeypoint.new(1,1)})
		elseif part==0 then q.part=0 end
	end
	for i,q in self.feet do
		local v=ease(t,.12+i*.02,.2)
		-- (he is dim once the way of the other is painted)
		local out=s.lost[i] and (still or now>=self:reached(s.lostAt[i]))
		q.head.box.Visible=v>.01;q.head:see(v,if out then H.OUT else 1);q.name.TextTransparency=1-v;q.under.TextTransparency=1-v
	end
	for _,list in {self.mids,self.tops} do for _,q in list do
		local v=ease(t,.2,.2)
		local here=q.seat~=nil and (still or now>=(q.came or -9))
		if q.seat and not here then moving=true end
		if K.spring(q.born,if here then 1 else 0,if still or (q.came or 0)<0 then 0 else H.TIME.head,dt) then moving=true end
		local k=q.born.x
		q.disc.Visible=k<.99;q.sign.Visible=k<.99
		q.disc.ImageTransparency=1-v*(1-k)*(if q.can then 1 else .6);q.sign.ImageTransparency=1-v*(1-k)*(if q.can then 1 else .45)
		q.head.box.Visible=k>.01;q.head:place(q.x,q.y,q.big*(.7+.3*k));q.head:see(v*k,if s.lost[q.seat or 0] then H.OUT else 1)
	end end
	local d=self.door
	local here=d.seat~=nil and (still or now>=(d.came or -9))
	if d.seat and not here then moving=true end
	if K.spring(d.born,if here then 1 else 0,if still or (d.came or 0)<0 then 0 else H.TIME.head,dt) then moving=true end
	d.head.box.Visible=d.born.x>.01;d.head:see(d.born.x*ease(t,.2,.2))
	-- the words
	local w=ease(t,.1,.2);local r=ease(now-self.s0,.12,.2)
	if still then w,r=1,1 end
	-- (pressed: it is seen at once, until the arena is there)
	local held=self.asked~=nil and now-self.asked<H.SENT
	if held then moving=true;r*=.5 end
	self.roundWord.TextTransparency=1-w;self.weekWord.TextTransparency=1-w
	for i,q in self.gains do local v=ease(t,.12+i*.03,.2);q.sign.ImageTransparency=1-v;q.word.TextTransparency=1-v end
	self.next.TextTransparency=1-r;self.foe.TextTransparency=1-r;self.watch.TextTransparency=1-r;for _,l in self.lines do l.TextTransparency=1-r end
	self.red.ImageTransparency=1-r;self.redWord.TextTransparency=1-r;self.redKey.cap.BackgroundTransparency=1-r;self.redKey.text.TextTransparency=1-r
	if not moving then self.rest=true end
end
return H
