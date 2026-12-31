-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/duels*.svg, ECRANS.md « Duels classés ») Ranked, the
-- first word of the duels' page (Client/DuelPage). A dojo hangs the names of its people on the wall, by rank: his own and those
-- around it, five of them; the one he looks at comes down from the rail, the rest of the page is about him. To win is to take
-- the place of the one above: back from a fight, the names change places under his eyes.
-- Who is there, who he may fight, what it moves: Shared/Rivals through Client/DuelBoard's own readers. One thing to do:
-- challenge the one he looks at. Presentation only.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Ladder=require(Shared.Rivals)
local Ranked=require(Shared.Ranked)
local Shop=require(Shared.Shop)
local KitTexts=require(Shared.KitTexts)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Board=require(script.Parent.DuelBoard)
local Cast=require(script.Parent.PageCast)
local Plate=require(script.Parent.RankPlate)
local okBanter,Banter=pcall(function() return require(Shared.Banter) end)
local C=I.C
local W={}
W.__index=W

-- ------------------------------------------------------------------ the mock-ups' places
-- (the wall from the left, the one he looks at from the right; the foot from the bottom)
W.WIDE={first=64,step=184,size={156,392},top=238,rail={-20,222,16,12},cord={3,-12,16},shadow={4,7},
	disc={.60,.96},name={20,1.20,26,1.12},rating={24,48},place={16,20},mine={.18,8,.64,9},
	crest={128,752,104},rank={200,744,26},rule={200,776,18},
	bust={1012.6,70,611,600},words={964,132,450,92,1010,184,24,30},cap={1056,628,74,8},sub={1060,742,20},
	stake={{1060,766,30},{1102,790,20},{1250,766,30},{1292,790,20}},go={1240,808,318,66,23},key={1230,828,28}}
W.PHONE={first=24,step=100,size={90,206},top=84,rail={-20,75,6,7},cord={2,-7,10},shadow={4,7},
	disc={.56,.92},name={13.5,1.16,12,1.12},rating={15,27},place={13,10},mine={.18,3,.64,6},
	rank={26,336,15.5},rule={26,356,13},
	bust={577.7,34,257,252},words={526,55,212,46,548,81,13.5,17},cap={546,252,36,4.5},
	stake={nil,{549,308,14}},go={634,328,200,50,16},look={26,378,13}}
W.N=5
W.BIG=1.08          -- the plate he looks at
W.LINEN={160/156,400/392,-2/156,-2/392} -- the picture of the linen round a plate: its sides, its corner (parts of the plate)
W.WOOD,W.CLOTH,W.LIT,W.SHADE=Color3.fromHex("#6E4028"),Color3.fromHex("#CFC6B2"),C.linen or Color3.fromHex("#EEE4CE"),Color3.fromHex("#0B0F1E")
W.SOFT,W.PALE=C.soft or Color3.fromHex("#3A332D"),Color3.fromHex("#C9D3F0")
W.WRAP=9            -- letters on a plate's row
W.SAY=24            -- letters on a row of what they say: past the mock-up's own, guillemets and all, the words run over the face
W.GO=.62            -- the share of the red a name may take: past it the brush runs dry under the last letters
-- (s) a name comes down; two change places; back from a fight, when they do, then when the wall comes back around him
W.TIME={down=.2,swap=.5,change=.55,centre=1.25}

-- ------------------------------------------------------------------ pure
-- (a name in rows: Client/PageKit)
W.wrap=K.wrap
local COUNT={"one","two","three","four","five","six"}
-- Who he may fight, in words, among those who hang there (the ladder lets him go a little further than the wall shows).
function W.rule(rows,phone:boolean?):string
	local at=0
	for i,r in rows do if r.me then at=i end end
	local up,down=0,0
	for i,r in rows do if r.id and r.can~=false then if i<at then up+=1 else down+=1 end end end
	local parts={}
	if up>0 then table.insert(parts,"the "..COUNT[up].." above you") end
	if down>0 then table.insert(parts,"the "..COUNT[down].." below"..(if up>0 then "" else " you")) end
	if #parts==0 then return "" end
	if phone then return "T"..string.sub(table.concat(parts,", "),2) end
	return "You may fight "..table.concat(parts," and ")
end
-- « Chunin, 60 more to Jonin »
function W.rank(kits):string
	local r=Board.rank(kits)
	return F.named(r.name)..", "..(if r.next then r.need.." more to "..F.named(r.next) else "the highest there is")
end
-- What is said of the one he looks at: {name, sub, words, win (points), ryo, can}. `row`: the ladder's; nil: nobody.
function W.about(ladder,row):any
	if not row then return nil end
	local out={id=row.id,name=F.named(row.name),can=row.can~=false}
	local rank=Ranked.rank(row.rating)
	local style=F.named(KitTexts.name(row.kit))
	-- (« The Perfect Brother » in the middle of a sentence)
	if string.sub(style,1,4)=="The " then style="the "..string.sub(style,5) end
	out.sub=F.named(rank.name)..", fights like "..style
	if ladder.next==row.id and ladder.why=="revenge" then out.why="You lost to them last time" elseif not out.can then out.why="Too far on the ladder for now" end
	out.sub=out.why or out.sub
	out.words=Ladder.line(row.id,"dare",0,okBanter and Banter or nil) or ""
	out.points=string.format("+%d or -%d",row.win or 0,math.abs(row.loss or 0))
	out.ryo=Shop.duelRyo({won=true,ranked=rank.win})
	return out
end
-- Back from a fight: the wall as it hung, the same names in their new order, then the wall around him again. `was`, `now`:
-- {{key, place}, …} from the highest. Gives {[key]={where it was, where it goes, where it ends}} (columns; none: it was not
-- there, it leaves), whether there is something to see, and whether he went up.
function W.plan(was:{{any}}?,now:{{any}}):({[string]:{any}},boolean,boolean)
	local out={}
	if not was or #was==0 then
		for i,q in now do out[q[1]]={i,i,i} end
		return out,false,false
	end
	local place={}
	for _,q in now do place[q[1]]=q[2] end
	local order,before={},{}
	for i,q in was do before[q[1]]=i;order[i]={q[1],place[q[1]] or q[2],i} end
	-- (someone who is no longer near him has the place he had; two on the same one: he goes past, not they)
	table.sort(order,function(a,b)
		if a[2]~=b[2] then return a[2]<b[2] end
		if (a[1]=="me")~=(b[1]=="me") then return a[1]=="me" end
		return a[3]<b[3]
	end)
	for i,q in order do out[q[1]]={before[q[1]],i,nil} end
	local moved=#was~=#now
	for i,q in now do
		local o=out[q[1]]
		if o then o[3]=i else out[q[1]]={nil,nil,i} end
		if not o or o[1]~=i then moved=true end
	end
	local me=out.me
	return out,moved,me~=nil and me[1]~=nil and me[2]<me[1]
end
function W.key(row):string return if row.me then "me" else tostring(row.id) end

-- ------------------------------------------------------------------ making
-- (`class`: the same wall with other names on it, Client/DuelEight)
function W.new(page,class)
	local root=K.make("Frame",page.root,{Name="DuelWall",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=2})
	local self=setmetatable({page=page,root=root,name="Ranked",brush={"sp_duels",.60,.02,.98,-.06},plates={},bodies={},pick=nil,other=nil},class or W)
	-- (behind what is written, over the page's night: the glass may be larger than the HUD)
	self.rail=K.make("Frame",root,{Name="Rail",BackgroundColor3=W.WOOD,BorderSizePixel=0,ZIndex=2});K.make("UICorner",self.rail,{CornerRadius=UDim.new(.5,0)})
	self.crest=Plate.new(root,"Academy",10,{ZIndex=6})
	self.line=F.words(root,26,"strong",C.ivory,{Name="Rank",ZIndex=6});self.under=F.words(root,18,"body",W.PALE,{Name="Rule",ZIndex=6})
	-- the one he looks at
	self.stage=K.make("Frame",root,{Name="Stage",BackgroundTransparency=1,ZIndex=3})
	self.wash=I.draw(root,"stroke",C.night,{Name="Wash",ZIndex=6})
	self.words={};for i=1,2 do self.words[i]=F.words(root,24,"strong",C.ivory,{Name="Words"..i,ZIndex=7}) end
	self.cap=require(script.Parent.FightPoster).named(root,7)
	self.sub=F.words(root,20,"half",C.ivory,{Name="Sub",ZIndex=8});self.subHalo=F.halo(self.sub,2,C.night)
	self.signs={I.sign(root,"trophy",10,C.ivory,{ZIndex=8}),I.sign(root,"shop",10,C.ivory,{ZIndex=8})}
	self.stakes={F.words(root,20,"strong",C.ivory,{Name="Points",ZIndex=8}),F.words(root,20,"strong",C.ivory,{Name="Ryo",ZIndex=8})}
	self.go_=I.shape(root,"trait",C.red,{Name="Go",ZIndex=9})
	self.goWord=F.words(root,23,"strong",Color3.new(1,1,1),{AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=10})
	-- (never seen: how long the red's words are with the whole name)
	self.goFull=F.words(root,23,"strong",C.ivory,{Name="GoFull",TextTransparency=1,ZIndex=1})
	self.goKey=F.key(root,C.ivory,C.ink)
	self.button=page:press("Fight",function() self:go() end,root)
	-- (a phone has no key to tell: the other way to a duel is a word to press, under his rank)
	self.look=F.words(root,13,"half",C.ivory,{Name="Look",Text="Look for a player instead",ZIndex=6});self.lookLine=I.shape(root,"ligne",W.PALE,{Name="LookLine",ZIndex=6})
	self.lookButton=page:press("Look_",function() self:second() end,root)
	return self
end
function W:plate(i:number)
	local box=K.make("Frame",self.root,{Name="Plate"..i,BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=3})
	local p={box=box,x={x=0,v=0},big={x=0,v=0},rows={}}
	p.cords={};for k=1,2 do p.cords[k]=K.make("Frame",box,{Name="Cord",BackgroundColor3=W.WOOD,BorderSizePixel=0,ZIndex=2}) end
	p.shadow=I.draw(box,"duel_name",W.SHADE,{Name="Shadow",ZIndex=3});p.cloth=I.draw(box,"duel_name",W.CLOTH,{Name="Cloth",ZIndex=4})
	p.head=Cast.head(box,5)
	local mid={TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=10}
	for k=1,3 do p.rows[k]=F.words(box,20,"strong",C.ink,mid) end
	p.rating=F.words(box,24,"strong",C.ink,mid);p.place=F.words(box,16,"half",W.SOFT,mid)
	p.mine=I.shape(box,"ligne",C.ivory,{Name="Mine",Visible=false,ZIndex=5})
	p.button=self.page:press("Name"..i,function()
		if not p.id then return end
		if p.id==self.pick and self.L and self.L.hand=="pad" then self:go() else self:choose(p.id) end
	end,box)
	pcall(function()
		p.button.MouseEnter:Connect(function() p.over=true;self.rest=false end)
		p.button.MouseLeave:Connect(function() p.over=nil;self.rest=false end)
		-- (a pad has no hand to hover with: where it stands is whom he looks at, and its A challenges them)
		p.button.SelectionGained:Connect(function() if p.id then self:choose(p.id) end end)
	end)
	return p
end

-- ------------------------------------------------------------------ what is told
function W:fill(kits)
	self.kits=kits
	local ladder=kits and type(kits.ladder)=="table" and #(kits.ladder.rows or {})>0 and kits.ladder or nil
	self.ladder=ladder
	self.kit=Board.kitOf(kits)
	self.other=if self.kit then "Look for a player instead" else nil
	self.said=nil
	local rows=if ladder then Board.ladderRows(ladder,W.N) else {}
	self.rows=rows
	-- (the wall hangs from the highest: the first is the one above)
	local now={}
	for i,r in rows do now[i]={W.key(r),r.place} end
	local plan,moved,rose=W.plan(self.hung,now)
	-- each name keeps its own piece of linen from one place to the next; who leaves the wall keeps it until then
	local held,free={},{}
	for _,p in self.plates do if p.key and plan[p.key] and (moved or plan[p.key][3]) then held[p.key]=p else table.insert(free,p) end end
	self.at={}
	for i,r in rows do
		local k=now[i][1]
		local p=held[k] or table.remove(free,1)
		if not p then p=self:plate(#self.plates+1);table.insert(self.plates,p) end
		local told={name=if r.me then "You" else F.named(r.name),rating=tostring(r.rating),place="No. "..r.place}
		p.next=told
		if p.key~=k or not moved then p.told=told end
		p.key,p.id,p.me,p.can=k,r.id,r.me==true,r.can~=false
		p.head:who(if r.me then {me=true} else {rival=r.id})
		p.head:tint(if r.me then Cast.MINE else Cast.DISC)
		p.box.Visible=true
		p.button.Active=not r.me;p.button.Selectable=not r.me
		p.cols=plan[k]
		self.at[i]=p
	end
	for k,p in held do if not plan[k][3] then p.cols=plan[k];p.button.Active=false;p.button.Selectable=false end end
	for _,p in free do p.key,p.id,p.cols=nil,nil,nil;p.box.Visible=false;p.head:who(nil) end
	-- (shown for the first time since the fight: the names change places a breath after the page has come)
	if moved then self.planAt,self.rose,self.act=os.clock(),rose,0 else self.act=3 end
	self.hung=now
	local picked=if ladder then Board.pickOf(ladder,self.pick) else nil
	self:look_(picked,true)
end
-- The one he looks at now.
function W:look_(row,quiet:boolean?)
	self.row=row
	self.pick=row and row.id or nil
	self.about_=if self.ladder then W.about(self.ladder,row) else nil
	self.since=os.clock();self.rest=false
	if not quiet then K.sound("wood") end
	self.page.laid=nil
end
function W:choose(id:string)
	if id==self.pick or not self.ladder then return end
	for _,r in self.ladder.rows do if r.id==id then self:look_(r) return end end
end
-- The arrows: the name beside it, his own passed over.
function W:move(x:number,_y:number)
	if x==0 or not self.at or #self.at==0 then return end
	local at=1
	for i,p in self.at do if p.id~=nil and p.id==self.pick then at=i end end
	local i=at+x
	while self.at[i] and self.at[i].me do i+=x end
	if self.at[i] then self:choose(self.at[i].id) end
end
function W:go()
	if self.kit and self.about_ and self.about_.can and self.page.actions.send then self.page.actions.send({"Rival",{id=self.about_.id}}) end
end
function W:second() if self.kit and self.page.actions.send then self.page.actions.send({"Queue",{player=self.kit}}) end end
-- What the server answers instead of a fight.
function W:notice(text:string) self.said=F.plain(text);self.page.laid=nil end

-- ------------------------------------------------------------------ places
function W:measures(L):any return if L.phone then W.PHONE else W.WIDE end
-- The two lines under the wall; what the red says, and whether it does something; what is told beside his signs.
function W:footed(L):(string,string)
	local ladder=self.ladder
	return (if ladder then W.rank(self.kits) else "The ladder is coming…"),self.said or (if ladder then (L.phone and self.about_ and self.about_.why or W.rule(self.rows,L.phone)) else "")
end
function W:reds(a:any?):(string,boolean)
	-- (a name the stroke has no room for is not said twice: it is right above, in large)
	local named=self.goFull.TextBounds.X<=self.L.px(self.M.go[3])*W.GO+1
	return (if not self.kit then "Choose your inspiration first" elseif a then (if not a.can then "Climb closer first" elseif named then self.goFull.Text else "Challenge") else ""),self.kit~=nil and a~=nil and a.can
end
function W:stakes_(a:any,_L):{string} return {a.points,a.ryo.." Ryō a win"} end
function W:lay(L)
	local M=self:measures(L)
	local px,size,put=L.px,L.size,L.put
	self.L,self.M=L,M
	local u=L.u
	local right,low=L.right,L.low
	-- the wall keeps its height; on a wider window the names stand further apart, never past what is told of the one he looks at
	local n=self.N
	local gap=0
	if not L.phone then gap=math.clamp((right(M.words[1])-px(M.words[1]))/n,0,px(M.step)*.22) end
	self.step_=px(M.step)+gap
	self.left=px(M.first)
	local r=M.rail
	self.rail.Position=UDim2.fromOffset(self.left+px(r[1]),px(r[2]));self.rail.Size=UDim2.fromOffset(self.step_*n+px(r[3])-gap,math.max(3,px(r[4])))
	self.railWide=self.rail.Size.X.Offset
	-- his rank, and who he may fight
	if M.crest then self.crest.gui.Position=UDim2.fromOffset(px(M.crest[1]),low(M.crest[2]));self.crest.size(px(M.crest[3])) end
	self.crest.gui.Visible=M.crest and true or false
	if M.crest then self.crest.rank(Board.rank(self.kits).id) end
	local line,under=self:footed(L)
	put(self.line,px(M.rank[1]),low(M.rank[2]),size(M.rank[3]),line)
	put(self.under,px(M.rule[1]),low(M.rule[2]),size(M.rule[3]),under)
	-- the one he looks at: his body, his words, his name, what the fight moves
	-- (on a tall window all of it comes down with the foot: they stand on their name)
	-- (and there is air on both sides of the drawing's: arms held away from the body are not cut)
	local b=M.bust
	local air=b[3]*W.AIR
	self.stageAt=Vector2.new(right(b[1]-air),low(b[2]));self.stage.Position=UDim2.fromOffset(self.stageAt.X,self.stageAt.Y);self.stage.Size=UDim2.fromOffset(px(b[3]+2*air),px(b[4]))
	local a=self.about_
	local shown=a~=nil
	for _,g in {self.stage,self.wash,self.sub,self.signs[1],self.signs[2],self.stakes[1],self.stakes[2]} do g.Visible=shown end
	self.cap.gui.Visible=shown
	if a then
		local w=M.words
		local z=size(w[7])
		local rows=K.even(a.words,W.SAY)
		local wide=0
		local two=#rows>1
		for i,t in self.words do
			t.Visible=rows[i]~=nil
			if rows[i] then
				-- (two sentences, two rows, the stroke around both)
				put(t,right(w[5]),low(w[6])+(if two then (i-1.5)*px(w[8]) else 0),z,(if i==1 then "“" else "")..rows[i]..(if i==#rows or i==2 then "”" else ""))
				wide=math.max(wide,t.TextBounds.X)
			end
		end
		local more=if two then px(w[8])*.8 else 0
		self.wash.Position=UDim2.fromOffset(right(w[1]),low(w[2])-more/2);self.wash.Size=UDim2.fromOffset(math.max(px(w[3]),wide+px(w[5]-w[1])*3),px(w[4])+more)
		-- (his name is cut in one blow; a long one is written smaller: it ends before the window does)
		local c=M.cap
		self.cap.set(a.name and require(Shared.Text).upper(a.name) or "",px(c[3]),px(c[4]),C.night,L.view.X-right(c[1])-px(if L.phone then 16 else 44))
		local got=self.cap.cap or px(c[3])
		self.capAt=Vector2.new(right(c[1]),low(c[2])+(px(c[3])-got))
		self.cap.gui.Position=UDim2.fromOffset(self.capAt.X,self.capAt.Y)
		self.sub.Visible=M.sub~=nil
		if M.sub then put(self.sub,right(M.sub[1]),low(M.sub[2]),size(M.sub[3]),a.sub) end
		local s=M.stake
		local told=self:stakes_(a,L)
		self.signs[1].Visible=s[1]~=nil;self.signs[2].Visible=s[3]~=nil;self.stakes[2].Visible=s[4]~=nil
		if s[1] then
			self.signs[1].Position=UDim2.fromOffset(right(s[1][1]),low(s[1][2]));self.signs[1].Size=UDim2.fromOffset(px(s[1][3]),px(s[1][3]))
			put(self.stakes[1],right(s[2][1]),low(s[2][2]),size(s[2][3]),told[1])
			-- (« +22 or -9 » may be longer than the drawing's: the purse stands past it)
			if s[3] then
				local x=math.max(right(s[3][1]),right(s[2][1])+self.stakes[1].TextBounds.X+px(24))
				self.signs[2].Position=UDim2.fromOffset(x,low(s[3][2]));self.signs[2].Size=UDim2.fromOffset(px(s[3][3]),px(s[3][3]))
				put(self.stakes[2],x+px(s[4][1]-s[3][1]),low(s[4][2]),size(s[4][3]),told[2])
			end
		else
			put(self.stakes[1],right(s[2][1]),low(s[2][2]),size(s[2][3]),table.concat(told,", "))
		end
	end
	-- the one red: what a press does (the stroke grows to the left with the name: Client/FightEnd's own rule)
	local G=M.go
	local gz=size(G[5])
	local E=require(script.Parent.FightEnd)
	self.goFull.Text=if a then "Challenge "..a.name else "";self.goFull.TextSize=gz
	self.goWord.Text,self.can=self:reds(a);self.goWord.TextSize=gz
	local w,x,mid=E.stroke(self.goWord.TextBounds.X,{right=right(G[1]+G[3]),w=px(G[3]),at=.455})
	self.go_.Position=UDim2.fromOffset(x,low(G[2]));self.go_.Size=UDim2.fromOffset(w,px(G[4]))
	self.goWord.Size=UDim2.fromOffset(w,gz);self.goWord.Position=UDim2.fromOffset(mid,low(G[2]+G[4]*.63)-gz*F.BASE/F.EM)
	local tall=math.max(px(G[4]),48)
	self.button.Position=UDim2.fromOffset(x,low(G[2]+G[4]/2)-tall/2);self.button.Size=UDim2.fromOffset(w,tall);self.button.Active=self.can
	self.goKey.cap.Visible=M.key~=nil and L.hand~="touch" and self.can
	if self.goKey.cap.Visible then
		self.goKey.z=px(M.key[3]);self.goKey.for_=nil;F.write(self.goKey,if L.hand=="pad" then Controls.padText(Controls.PadLabel.Jump) else "Enter")
		self.goKey.cap.Position=UDim2.fromOffset(x-px(G[1]-M.key[1])-self.goKey.cap.Size.X.Offset,low(M.key[2]))
	end
	local lk=M.look
	local on=lk~=nil and self.other~=nil
	self.look.Visible=on;self.lookLine.Visible=on;self.lookButton.Visible=on
	if on then
		put(self.look,px(lk[1]),low(lk[2]),size(lk[3]))
		local long=self.look.TextBounds.X
		self.lookLine.Position=UDim2.fromOffset(px(lk[1])-2,low(lk[2])+px(2));self.lookLine.Size=UDim2.fromOffset(long+4,math.max(3,px(4)))
		self.lookButton.Position=UDim2.fromOffset(px(lk[1])-8,L.view.Y-44);self.lookButton.Size=UDim2.fromOffset(long+24,44)
	end
	for _,p in self.plates do p.laid=nil end
	self.told_=self:seal();self.rest=false
end
-- What is written takes its true width a frame late: laid again then.
function W:seal():string
	return table.concat({math.floor(self.goFull.TextBounds.X),math.floor(self.goWord.TextBounds.X),math.floor(self.stakes[1].TextBounds.X),math.floor(self.words[1].TextBounds.X),math.floor(self.words[2].TextBounds.X),math.floor(self.look.TextBounds.X)},"|")
end
-- One name on the wall: `g` its size (1, or W.BIG), `down` how much of it has come (0..1).
function W:hang(p,g:number,down:number)
	local L,M=self.L,self.M
	local key=math.floor(g*400).."|"..math.floor(down*100)
	if p.laid==key then return end
	p.laid=key
	local px,size=L.px,L.size
	local w,h=px(M.size[1])*g,px(M.size[2])*g
	local tall=h*down
	for k,c in p.cords do
		local m=M.cord
		c.Size=UDim2.fromOffset(math.max(1,px(m[1])),px(m[3]));c.Position=UDim2.fromOffset(w*(if k==1 then .30 else .70)-w/2,px(m[2]))
	end
	-- (its middle at the box's place: it grows both ways)
	local n4=W.LINEN
	p.cloth.Size=UDim2.fromOffset(w*n4[1],tall*n4[2]);p.cloth.Position=UDim2.fromOffset(w*n4[3]-w/2,tall*n4[4])
	p.shadow.Size=p.cloth.Size;p.shadow.Position=p.cloth.Position+UDim2.fromOffset(px(M.shadow[1]),px(M.shadow[2]))
	local q=w*.86
	p.head:place(0,q*M.disc[1],q*M.disc[2])
	local n=M.name
	local rows=W.wrap(p.told and p.told.name or "",self.WRAP)
	local z=size(n[1])
	local room=w*.92
	local function line(t,words,baseline,v)
		t.Text=words;t.TextSize=v
		if t.TextBounds.X>room then v=math.max(K.LEAST.read,v*room/t.TextBounds.X);t.TextSize=v end
		t.Size=UDim2.fromOffset(0,v);t.Position=UDim2.fromOffset(0,baseline-v*F.BASE/F.EM)
	end
	for k,t in p.rows do t.Visible=rows[k]~=nil;if rows[k] then line(t,rows[k],q*n[2]+px(n[3])+(k-1)*z/F.EM*n[4],z) end end
	line(p.rating,p.told and p.told.rating or "",h-px(M.rating[2]),size(M.rating[1]));line(p.place,p.told and p.told.place or "",h-px(M.place[2]),size(M.place[1]))
	local m=M.mine
	p.mine.Position=UDim2.fromOffset(w*m[1]-w/2,h+px(m[2]));p.mine.Size=UDim2.fromOffset(w*m[3],math.max(4,px(m[4])))
	p.button.Position=UDim2.fromOffset(-w/2,0);p.button.Size=UDim2.fromOffset(w,h)
end

-- ------------------------------------------------------------------ what moves
function W:step(t:number,dt:number)
	local L,M=self.L,self.M
	if not L then return end
	if self:seal()~=self.told_ then self.page.laid=nil end
	local now=os.clock()
	-- (everything has come: the heads and the body go on, nothing else is written)
	if self.rest then
		for _,p in self.plates do if p.key then p.head:step(now) end end
		if self.about_ then self:play(self.about_.id,99,now) end
		return
	end
	local ease=self.page.ease
	local still=self.page.still
	local moving=false
	local since=if still then 99 else now-(self.since or 0)
	-- (what is asked first comes with the page, the next ones on their own)
	local s=math.min(since,t)
	self.rail.Size=UDim2.fromOffset(self.railWide*ease(t,0,.24),self.rail.Size.Y.Offset)
	-- the names: they unroll from the rail one after the other; back from a fight, he takes the place of whoever he beat,
	-- then the wall comes back around him
	if self.act<3 then
		local q=if still then 99 else math.min(t,now-self.planAt)
		local act=if q<W.TIME.change then 1 elseif q<W.TIME.centre then 2 else 3
		if act~=self.act then
			if act>=2 and self.act<2 then
				for _,p in self.plates do if p.next then p.told=p.next;p.laid=nil end end
				if act==2 then K.sound(if self.rose then "paper" else "wood") end
			end
			self.act=act;self.actAt=now
			if act==3 then
				for _,p in self.plates do if p.cols and not p.cols[3] then p.gone=now end end
			end
		end
	end
	local act=self.act
	for _,p in self.plates do
		if p.gone and (still or now-p.gone>.3) then p.gone,p.key,p.id,p.cols=nil,nil,nil,nil;p.box.Visible=false;p.head:who(nil) end
		if p.key then
			local c=p.cols
			-- (whoever is not on the wall yet waits for it to come back around him; whoever leaves it goes on past its end)
			local here=c[act]
			local col=here or (if act<3 then c[3] else c[2]+(if c[2]>W.N/2 then 1 else -1))
			local x=self.left+(col-1)*self.step_+L.px(M.size[1])/2
			if still or t<=dt*1.5 or p.fresh~=p.key then p.fresh=p.key;p.x.x=x;p.x.v=0 elseif K.spring(p.x,x,W.TIME.swap,dt) then moving=true end
			local on=act==3 and p.id~=nil and p.id==self.pick
			if K.spring(p.big,if on then 1 elseif p.over and act==3 then .35 else 0,W.TIME.down,dt) then moving=true end
			local come=ease(t,.06+col*.045,.26)
			if not here then come=if act<3 then 0 else 1-ease(now-self.actAt,0,.25) elseif act==3 and not c[1] and self.actAt then come=ease(now-self.actAt,.05,.25) end
			p.box.Visible=here~=nil or come>.01
			-- (he goes past in front, off the rail; the one he beat behind him)
			local lift=if p.me and act==2 then math.sin(math.pi*math.clamp((now-self.actAt)/W.TIME.swap,0,1)) else 0
			p.box.Position=UDim2.fromOffset(p.x.x,L.px(M.top)+lift*L.px(18));p.box.ZIndex=if on then 5 elseif p.me then 4 else 3
			self:hang(p,1+(W.BIG-1)*p.big.x,.35+.65*come)
			local lit=if on or p.me then W.LIT else W.CLOTH
			if p.lit~=lit then p.lit=lit;p.cloth.ImageColor3=lit end
			local dim=if p.can or p.me then 1 else .55
			p.cloth.ImageTransparency=1-come;p.shadow.ImageTransparency=1-come
			for _,c in p.cords do c.BackgroundTransparency=1-come end
			local read=math.min(ease(t,.20+col*.045,.2),come)*dim
			for _,w in p.rows do w.TextTransparency=1-read end
			p.rating.TextTransparency=1-read;p.place.TextTransparency=1-read
			p.head:see(math.min(ease(t,.14+col*.045,.2),come),dim)
			p.mine.Visible=p.me;if p.me then p.mine.ImageTransparency=1-ease(t,.40,.2) end
			p.head:step(now)
		end
	end
	-- his rank
	local come=ease(t,.16,.22)
	self.crest.see(come);self.line.TextTransparency=1-come;self.under.TextTransparency=1-ease(t,.22,.22)
	self:tell(t,s,now)
	self.rest=not moving and act==3 and t>W.REST and s>W.REST and not (self.actAt and now-self.actAt<.4)
end
W.REST=.9 -- s after which nothing comes any more
-- What is told of the one he looks at, `s` seconds after he did, and the page's red.
function W:tell(t:number,s:number,now:number)
	local L,M,ease=self.L,self.M,self.page.ease
	-- the one he looks at
	local a=self.about_
	if a then
		local w=ease(s,.05,W.TIME.down)
		self.wash.ImageTransparency=1-.94*w
		for i,q in self.words do q.TextTransparency=1-ease(s,.10+i*.05,.18);q.Position=UDim2.fromOffset(L.right(M.words[5])-(1-w)*L.px(16),q.Position.Y.Offset) end
		self.cap.gui.Position=UDim2.fromOffset(self.capAt.X+(1-ease(s,0,.16))*L.px(24),self.capAt.Y);self.cap.gui.Visible=s>.02
		local late=1-ease(s,.12,.18)
		self.sub.TextTransparency=late;self.subHalo.Transparency=late
		for i=1,2 do self.signs[i].ImageTransparency=late;self.stakes[i].TextTransparency=late end
		self:play(a.id,s,now)
	end
	local go=ease(t,.24,.2)
	self.go_.ImageTransparency=1-go*(if self.can then 1 else .5);self.goWord.TextTransparency=1-go
	self.goKey.cap.BackgroundTransparency=1-go;self.goKey.text.TextTransparency=1-go
	self.look.TextTransparency=1-ease(t,.3,.2);self.lookLine.ImageTransparency=1-.6*ease(t,.3,.2)
end
-- His body, beside the wall: made the first time he looks at them, kept while the page is open.
function W:play(id:string,s:number,now:number)
	for k,q in self.bodies do if k~=id and q.holder.Visible then q.holder.Visible=false end end
	local q=self.bodies[id]
	if not q then
		local model=self:cast(id)
		if not model then return end
		q={holder=K.make("Frame",self.stage,{Name="Rival_"..id,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1}),since=now,dressed=now+(if Cast.ready(id) then .1 else .5)}
		self.bodies[id]=q
	end
	-- (their clothes go on over a few frames: copied once they are all on; whoever already hangs on the wall is dressed)
	if not q.body and now>=q.dressed and q.body~=false then
		local model=self:cast(id)
		local ok,body=pcall(function() return require(script.Parent.FightBody).new(q.holder,model,self:stands(id)) end)
		if not ok then warn("[DuelWall] "..tostring(body)) end
		q.body=ok and body or false;q.since=now
	end
	if not q.holder.Visible then q.holder.Visible=true;q.since=now end
	if q.body then
		local k=self.page.ease(math.min(s,now-q.since),0,.22)
		if q.seen~=k then
			q.seen=k;q.body:show(k)
			self.stage.Position=UDim2.fromOffset(self.stageAt.X+(1-k)*self.L.px(40),self.stageAt.Y)
		end
		q.body:pose(now-q.since)
	end
end
function W:cast(id:string) return Cast.rival(id,self.stage) end
function W:stands(id:string):any return {moves=Cast.moves(id),face=Cast.face(id),turn=W.TURN,z=2,bust=W.PART,foot=W.FOOT} end
W.PART=.72 -- of his height, from the top of his head
W.AIR=.18
W.FOOT=.86 -- they go out at the foot of the picture, behind their name
W.TURN=-13 -- degrees (the mock-up's lens)

-- (opened again, it looks at whoever is next for him)
function W:leave()
	self.root.Visible=false
	self.pick=nil
	for _,q in self.bodies do if q.body then pcall(function() q.body:gone() end) end;q.holder:Destroy() end
	table.clear(self.bodies)
	for _,p in self.plates do p.head:gone() end
end
return W
