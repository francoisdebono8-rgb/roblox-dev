-- (DEV 27/12, the DESIGN's V8: maquettes dojo, dojo-apprise, dojo-style, dojo-arts) The leaf beside the scrolls (Client/DojoInk):
-- what he looks at, said in full. Four ways to compose it, all on the same linen:
--   "learned"   a technique that is his: its sign, its name, three numbers with his improvements on, up to four lines
--   "new"       one that is not: its sign, large, and what comes after it
--   "style"     up to eleven lines, one height each; the one he looks at opens and says what it does
--   "arts"      one of his own: its sign, large, what it does
-- At its foot, one thing to do: the red does something, the ink puts out, a padlock waits.
--   S.new(parent,ctx)          ctx: {act=function() end, line=function(i) end, wake=function() end: it is about to move}
--   s:fill(q,fresh)            q={mode,mark,name,what,numbers,lines,pick,note,foot,act={kind,words},wait}; `fresh`: another
--                              one than before, what is on it comes again
--   s:lay(L)                   L={u,phone,hand,x,y,w,h}: the scale, the linen's place now (px)
--   s:step(t,dt,v)             `t`: s since what is on it changed; `v`: how much of the leaf is there. True: something moves
--   s:pulse(id)                a line whose state has just changed
-- Presentation only.
local Controls=require(game:GetService("ReplicatedStorage").NinjaDuel.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local P=require(script.Parent.ScrollInk)
local Pan=require(script.Parent.InkPan)
local Data=require(script.Parent.InkData)
local C=I.C
local S={}
S.__index=S
S.RULE,S.BRUSH=Color3.fromHex("#CDBF9F"),Color3.fromHex("#9FB2E4")
S.CUT={gap=.5/14,shift=1.15/14}
-- the mock-ups' places, from the leaf's own corner: x, y and size of a picture; x, baseline and size of words
--   name={x, y, cap, room}   what={x, baseline, size, step, letters}   numbers={x, step, label, size, value, size}
--   act={right, y, w, h, baseline, size}: the red stroke's own box; mid: where its words stand in it, when not S.AT
S.WIDE={
	learned={at={1082,130,470,690},brush={24,10,196},sign={60,46,124},name={210,52,33,240},what={212,122,17.5,23,27},numbers={38,140,226,16,254,25},rule={36,274,398},
		lines={x=38,y=290,w=394,h=66,step=76,most=4},note={38,644,16,21},act={440.9,614.9,244.8,59.6,649.8,20},key={9.1,629,27}},
	new={at={1082,130,470,690},brush={52,14,370},sign={130,90,213},name={36,392,40,394},what={38,468.4,19,25,44},numbers={38,140,512,16,540,25},rule={36,564,398},
		foot={38,594.5,17,46},act={432.7,616.9,226.6,59.6,651.8,20},mid=.467,key={9.1,631,27}},
	style={at={1082,130,470,690},pebble={30,20,84},sign={46,36,52},name={132,30,34,306},what={134,98,17,22,42},
		lines={x=38,y=122,w=394,h=38,open=74,gap=2.5},note={38,650,16,21},act={440.9,620.9,194.6,59.6,655.8,20},key={9.1,635,27}},
	arts={at={1082,130,470,690},brush={70,18,330},sign={140,86,190},name={36,378,40,394},what={38,458,20,27,42},rule={36,528,398},foot={38,562,17,46},
		act={440.9,608.9,244.8,59.6,643.8,20},key={9.1,623,27}},
}
S.PHONE={
	learned={at={334,64,496,314},pebble={14,10,62},sign={24,20,42},name={90,16,21,386},brief={91,62,14},lines={x=20,y=82,w=454,h=44,step=46,most=4},note={20,296,13,17},act={485.2,266.3,207.1,47.7,294.2,15.5}},
	new={at={334,64,496,314},brush={344,4,140},sign={374,34,80},name={20,20,24,318},what={21,74,14.5,19,44},numbers={21,112,132,13,154,17},rule={18,172,454},foot={21,196,13.5,56},act={485.2,252.3,207.1,47.7,280.2,15.5}},
	style={at={126,62,704,320},lines={x=20,y=4,w=316,h=42,step=44,rows=6,across=346},rule={18,270,430},effect={20,290,14},note={20,309,13,17},act={692,270.3,179.9,47.7,298.2,15.5}},
	arts={at={490,64,340,312},pebble={16,14,88},sign={32,30,56},name={120,20,24,204,36},what={20,138,15,20,42},rule={18,178,300},foot={20,204,14,44},act={331.5,250.3,213.4,47.7,278.2,15.5}},
}
S.AT=.435 -- where the red's words stand in its stroke (Client/FightEnd.stroke's `at`)
S.TIME={line=.28,open=.18,come=.18,gap=.02,pulse=.28}

-- ------------------------------------------------------------------ pure
local function long(text:string):number local _,w=I.line(text,Data.at,Data.kern);return w end
-- A name in cut letters: {rows}, their height. On one row at `cap`, or a little smaller; else on two, about as long (`split`: on
-- two as soon as it has two words; `single`: on one, as small as it must be: a phone's leaf has no height for a second).
function S.rows(text:string,cap:number,room:number,split:boolean?,single:boolean?):({string},number)
	local one=long(text)
	if single then return {text},math.min(cap,room/one) end
	local two=string.find(text," ",1,true)~=nil
	if not (split and two) then
		if one*cap<=room then return {text},cap end
		if one*cap*.82<=room or not two then return {text},room/one end
	end
	local best,wide=nil,math.huge
	local at=1
	while true do
		local i=string.find(text," ",at,true)
		if not i then break end
		local a,b=string.sub(text,1,i-1),string.sub(text,i+1)
		local w=math.max(long(a),long(b))
		if w<wide then best,wide={a,b},w end
		at=i+1
	end
	return best::{string},math.min(if split then cap else cap*.92,room/wide)
end
-- « Then: Wire Pin, Wire Cancel », as many as a row of `n` letters holds.
function S.after(names:{string},n:number):string?
	if #names==0 then return nil end
	local out="Then: "..names[1]
	for i=2,#names do
		local rest=#names-i
		local more=if rest>0 then " and "..rest.." more" else ""
		local both=out..", "..names[i]
		if #both+#more>n then return out.." and "..(rest+1).." more" end
		out=both
	end
	return out
end

-- A list under a finger: each line has its 44 px on the smallest screen too, and the leaf is as much taller as that asks, its
-- foot with it ({how much taller, a line's height or its step}, in the mock-up's points).
function S.taller(M:any,lines:number,u:number,finger:boolean):(number,number)
	local R=M.lines
	if not R then return 0,0 end
	local touch=K.LEAST.touch/u
	if R.open then
		if not finger then return 0,R.h end
		-- (one of them is open; the drawing has the room of eleven)
		local h=math.max(R.h,touch-R.gap)
		return math.max(0,(lines-1)*(h-R.h)+math.max(0,h-R.open)-(11-lines)*(R.h+R.gap)),h
	end
	if not finger then return 0,R.step end
	local step=math.max(R.step,touch)
	return math.max(0,(R.rows or lines)*step-(R.rows or R.most)*R.step),step
end

-- ------------------------------------------------------------------ making
function S.new(parent,ctx)
	local box=K.make("Frame",parent,{Name="Leaf",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=6})
	local s=setmetatable({box=box,ctx=ctx,lines={},names={},whats={},labels={},values={},notes={},head=P.many(),low=P.many(),nums=P.many(),opens={},pulses={},pick=0},S)
	s.shade=Pan.new(box,P.SHADE,1,"tall");s.cloth=Pan.new(box,P.LINEN,2,"tall")
	-- (nothing pressed on it reaches what is behind)
	s.stop=K.make("TextButton",box,{Name="Leaf_",Text="",AutoButtonColor=false,Selectable=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2})
	s.brush=I.draw(box,"sp_techniques",S.BRUSH,{Name="Brush",ZIndex=3});s.pebble=I.draw(box,"disc",P.PEBBLE,{Name="Pebble",ZIndex=3})
	s.sign=P.mark(box,4)
	for i=1,3 do s.whats[i]=F.words(box,17,"half",P.SOFT,{Name="What"..i,ZIndex=4});s.head:add(s.whats[i],"TextTransparency") end
	for i=1,3 do
		s.labels[i]=F.words(box,16,"body",P.SOFT,{Name="Label"..i,ZIndex=4});s.values[i]=F.words(box,25,"strong",C.ink,{Name="Value"..i,ZIndex=4})
		s.nums:add(s.labels[i],"TextTransparency");s.nums:add(s.values[i],"TextTransparency")
	end
	s.brief=F.words(box,14,"half",P.SOFT,{Name="Brief",ZIndex=4});s.head:add(s.brief,"TextTransparency")
	s.rule=K.make("Frame",box,{Name="Rule",BackgroundColor3=S.RULE,BorderSizePixel=0,ZIndex=3});s.rule:SetAttribute("OwnColors",true);s.nums:add(s.rule,"BackgroundTransparency")
	for i=1,2 do s.notes[i]=F.words(box,16,"half",P.SOFT,{Name="Note"..i,ZIndex=4});s.low:add(s.notes[i],"TextTransparency") end
	s.foot=F.words(box,17,"half",P.SOFT,{Name="Foot",ZIndex=4});s.nums:add(s.foot,"TextTransparency")
	s.effect=F.words(box,14,"half",C.ink,{Name="Effect",ZIndex=4});s.low:add(s.effect,"TextTransparency")
	s.head:add(s.brush,"ImageTransparency",.8);s.head:add(s.pebble,"ImageTransparency",.8);s.head:add(s.sign,"see")
	-- what is to be done
	s.red=I.shape(box,"trait",C.red,{Name="Red",ZIndex=5});s.ink=I.draw(box,"stroke",C.night,{Name="Ink",ZIndex=5})
	s.word=F.words(box,20,"strong",Color3.new(1,1,1),{Name="Act",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=6})
	s.key=F.key(box,C.ink,P.LINEN)
	s.lock=I.sign(box,"padlock",10,P.SOFT,{ZIndex=5});s.wait=F.words(box,17,"half",P.SOFT,{Name="Wait",TextXAlignment=Enum.TextXAlignment.Right,AnchorPoint=Vector2.new(1,0),ZIndex=5})
	s.button=K.make("TextButton",box,{Name="Do",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=true,ZIndex=9})
	s.button.Activated:Connect(function() s:press() end)
	s.button.MouseEnter:Connect(function() s.hot=true;ctx.wake() end);s.button.MouseLeave:Connect(function() s.hot=nil;ctx.wake() end)
	s.swell={x=0,v=0}
	return s
end
function S:line(i:number)
	local l=self.lines[i]
	if not l then
		l=P.line(self.box,4,function() self.ctx.line(i) end)
		self.lines[i]=l;self.opens[i]={x=0,v=0}
	end
	return l
end
function S:press()
	if not self.q or not self.q.act then return end
	self.pressed=0
	self.ctx.wake()
	self.ctx.act()
end

-- ------------------------------------------------------------------ what it says
function S:fill(q,fresh:boolean?)
	local other=self.q==nil or self.q.mode~=q.mode
	self.q=q
	self.sign.show(q.mark)
	local n=q.lines and #q.lines or 0
	for i=1,n do self:line(i):fill(q.lines[i]) end
	for i,l in self.lines do
		if i>n then l.q=nil;l:see(0);l:mark(0) end
		-- (another leaf: what he looks at on it is open at once)
		if fresh or other then self.opens[i].x=if i==q.pick then 1 else 0;self.opens[i].v=0;l.at=nil end
	end
	if fresh or other or q.pick~=self.pick then self.markAt=os.clock() end
	self.pick=q.pick or 0
	self.laid=nil
end
function S:pulse(id:string) self.pulses[id]=os.clock() end

-- ------------------------------------------------------------------ places
local function placed(g,q,u) g.Position=UDim2.fromOffset(q[1]*u,q[2]*u);g.Size=UDim2.fromOffset(q[3]*u,q[3]*u) end
function S:lay(L)
	local q=self.q
	if not q then return end
	local key=string.format("%.3f|%.2f|%.2f|%.2f|%.2f|%s|%s|%s",L.u,L.x,L.y,L.w,L.h,L.hand,q.mode,self:seal())
	if self.laid==key then return end
	local M=(if L.phone then S.PHONE else S.WIDE)[q.mode]
	local u=L.u
	self.L,self.M=L,M
	local more,high=S.taller(M,q.lines and #q.lines or 0,u,L.hand=="touch")
	self.high=high
	self.box.Position=UDim2.fromOffset(L.x,L.y);self.box.Size=UDim2.fromOffset(L.w,L.h)
	local d=if L.phone then {3,5} else {6,10}
	self.cloth:lay(0,0,L.w,L.h);self.shade:lay(d[1]*u,d[2]*u,L.w,L.h)
	local function show(g,on) g.Visible=on and true or false end
	-- its name, cut; on two rows the sentence goes down with it
	local down,rise=0,1
	if M.name and self.nameFor~=q.name..M.name[3]*u.."|"..q.mode then
		self.nameFor=q.name..M.name[3]*u.."|"..q.mode
		for _,w in self.names do w.gui:Destroy() end
		self.names={}
		local rows,cap=S.rows(require(game:GetService("ReplicatedStorage").NinjaDuel.Text).upper(q.name),M.name[3],M.name[4],M.name[5]~=nil,L.phone and not M.name[5])
		self.cap=cap
		for i,t in rows do local w=I.word(self.box,cap*u,C.ink,{Name="Title"..i,ZIndex=4},S.CUT);w.set(t);self.names[i]=w end
		self.titled=nil
	elseif not M.name then for _,w in self.names do w.gui:Destroy() end;self.names={};self.nameFor=nil end
	local two=#self.names>1
	if M.name then
		local N,cap=M.name,self.cap
		-- (its foot stays on the mock-up's line; two rows: one above it, or both a little lower where the sign is beside them)
		local foot=N[2]+N[3]
		local step=N[5] or cap*1.34
		if N[5] then foot=if two then N[2]+N[3]+N[5] else N[2]+N[3]+N[5]/2 elseif two and M.brush and N[1]>100 then foot+=17;down=17 end
		for i,w in self.names do w.gui.Position=UDim2.fromOffset(N[1]*u,(foot-cap-(#self.names-i)*step)*u) end
		-- (what is above it makes room for the second row: « Element Mastery » was on the brush)
		if two and (q.mode=="new" or q.mode=="arts") and not L.phone then rise=.86 end
	end
	show(self.brush,M.brush~=nil);show(self.pebble,M.pebble~=nil);show(self.sign.g,M.sign~=nil and q.mark.icon==nil);if self.sign.i then show(self.sign.i,M.sign~=nil and q.mark.icon~=nil) end
	if M.brush then local b=M.brush;placed(self.brush,{b[1]+b[3]*(1-rise)/2,b[2],b[3]*rise},u) end
	if M.pebble then placed(self.pebble,M.pebble,u) end
	if M.sign then local b=M.brush or M.sign;local g=M.sign;self.sign.lay((g[1]+g[3]*(1-rise)/2)*u,(b[2]+(g[2]-b[2])*rise)*u,g[3]*rise*u) end
	-- what it is
	local rows=if M.what and q.what then K.even(q.what,M.what[5]) else {}
	local lower=0
	for i,t in self.whats do
		show(t,rows[i]~=nil)
		if rows[i] then P.put(t,M.what[1]*u,(M.what[2]+down+(i-1)*M.what[4])*u,P.size(M.what[3],u),rows[i]) end
	end
	-- (three rows where the drawing has two: what is under it gives them their room)
	if q.mode=="arts" and #rows>2 and L.phone then lower=M.what[4] end
	show(self.brief,M.brief~=nil and q.brief~=nil)
	if M.brief and q.brief then P.put(self.brief,M.brief[1]*u,M.brief[2]*u,P.size(M.brief[3],u),q.brief) end
	-- its three numbers
	for i=1,3 do
		local n=M.numbers and q.numbers and q.numbers[i]
		show(self.labels[i],n);show(self.values[i],n)
		if n then
			local x=(M.numbers[1]+(i-1)*M.numbers[2])*u
			P.put(self.labels[i],x,M.numbers[3]*u,P.size(M.numbers[4],u),n[1]);P.put(self.values[i],x,M.numbers[5]*u,P.size(M.numbers[6],u),n[2])
		end
	end
	local gap=lower+(if q.mode=="style" then more else 0)
	show(self.rule,M.rule~=nil and (q.numbers~=nil or q.mode~="learned"))
	if M.rule then self.rule.Position=UDim2.fromOffset(M.rule[1]*u,(M.rule[2]+gap)*u);self.rule.Size=UDim2.fromOffset(M.rule[3]*u,math.max(1,(if L.phone then 1.5 else 2)*u)) end
	show(self.foot,M.foot~=nil and (q.foot~=nil or q.said~=nil))
	if self.foot.Visible then P.put(self.foot,M.foot[1]*u,(M.foot[2]+gap)*u,P.size(M.foot[3],u),q.said or q.foot) end
	local at=q.lines and q.lines[self.pick]
	show(self.effect,M.effect~=nil and at~=nil)
	if self.effect.Visible then P.put(self.effect,M.effect[1]*u,(M.effect[2]+more)*u,P.size(M.effect[3],u),at.short) end
	-- the one thing to do
	local A,a=M.act,q.act
	local quiet=a~=nil and a.kind=="off"
	show(self.red,a and not quiet);show(self.ink,quiet);show(self.word,a);show(self.button,a);show(self.lock,q.wait~=nil and a==nil);show(self.wait,q.wait~=nil and a==nil)
	local z=P.size(A[6],u)
	local left=A[1]*u
	if a then
		self.word.Text=a.words;self.word.TextSize=z
		local w,x,mid=require(script.Parent.FightEnd).stroke(self.word.TextBounds.X,{right=A[1]*u,w=A[3]*u,at=M.mid or S.AT})
		self.actAt={x,(A[2]+more)*u,w,A[4]*u,mid,(A[5]+more)*u-z*F.BASE/F.EM}
		self.word.Size=UDim2.fromOffset(w,z)
		local tall=math.max(A[4]*u,K.LEAST.touch)
		self.button.Position=UDim2.fromOffset(x-6*u,(A[2]+more)*u+A[4]*u/2-tall/2);self.button.Size=UDim2.fromOffset(w+6*u,tall)
		left=x
	elseif q.wait then
		P.put(self.wait,(A[1]-8)*u,(A[5]+more)*u,P.size(if L.phone then 14 else 17,u),q.wait)
		local s=math.max((if L.phone then 17 else 22)*u,14)
		local x=(A[1]-8)*u-self.wait.TextBounds.X-s-6*u
		self.lock.Size=UDim2.fromOffset(s,s);self.lock.Position=UDim2.fromOffset(x,(A[5]+more)*u-z/F.EM*.36-s/2)
		left=x
	end
	-- (what a press cannot do yet has no key, and reads in ink on a pale stroke)
	local idle=a~=nil and a.kind=="short"
	self.word.TextColor3=if idle then P.SOFT else Color3.new(1,1,1)
	local keyed=a~=nil and not idle and M.key~=nil and L.hand~="touch"
	self.key.cap.Visible=keyed
	if keyed then
		self.key.z=math.max(M.key[3]*u,20);self.key.for_=nil;F.write(self.key,if L.hand=="pad" then Controls.padText(Controls.PadLabel.Jump) else "Enter")
		left=left-M.key[1]*u-self.key.cap.Size.X.Offset
		self.keyAt=Vector2.new(left,M.key[2]*u+M.key[3]*u/2-self.key.z/2)
		self.key.cap.Position=UDim2.fromOffset(self.keyAt.X,self.keyAt.Y)
	end
	-- beside it: the one it cannot be on with, or what the game answered; on two rows when it must, and before the key's name
	local note=if M.note then (q.said or q.note) else nil
	local N=M.note
	for i,t in self.notes do t.Visible=false end
	if note then
		local one,next_=self.notes[1],self.notes[2]
		local z=P.size(N[3],u)
		local function lay(room:number):boolean
			P.put(one,N[1]*u,(N[2]+more)*u,z,note)
			next_.Visible=false
			if one.TextBounds.X<=room then return true end
			local cut=K.even(note,math.max(8,math.floor((utf8.len(note) or #note)*room/one.TextBounds.X)))
			P.put(one,N[1]*u,(N[2]+more-N[4]/2)*u,z,cut[1])
			if cut[2] then P.put(next_,N[1]*u,(N[2]+more+N[4]/2)*u,z,table.concat(cut," ",2));next_.Visible=true end
			return one.TextBounds.X<=room and (not cut[2] or next_.TextBounds.X<=room)
		end
		if not lay(left-N[1]*u-4*u) and keyed then self.key.cap.Visible=false;left=self.actAt[1];lay(left-N[1]*u-4*u) end
		one.Visible=true
	end
	self.lineM=if L.phone then P.LINE.phone else P.LINE.wide
	self:flow()
	self.laid=string.format("%.3f|%.2f|%.2f|%.2f|%.2f|%s|%s|%s",L.u,L.x,L.y,L.w,L.h,L.hand,q.mode,self:seal())
end
-- (what is written takes its true width a frame late: laid again then)
function S:seal():string return math.floor(self.word.TextBounds.X).."|"..math.floor(self.notes[1].TextBounds.X).."|"..math.floor(self.key.text.TextBounds.X).."|"..math.floor(self.wait.TextBounds.X) end
-- Where its lines stand, with the one he looks at open.
function S:flow()
	local q,M,u=self.q,self.M,self.L.u
	local R=M.lines
	if not R or not q.lines then return end
	local y=R.y
	for i=1,#q.lines do
		local l=self.lines[i]
		local x,h,sub=R.x,R.h,1
		local ly
		if R.open then
			local o=self.opens[i].x
			local rest=self.high
			h=rest+math.max(0,R.open-rest)*o;sub=o;ly=y;y+=h+R.gap
		elseif R.rows then
			local c=(i-1)//R.rows
			x+=c*R.across;ly=R.y+((i-1)%R.rows)*self.high;sub=0
		else ly=R.y+(i-1)*self.high end
		-- (pressed as far as the next one, never on it)
		l.reach=if R.open then (h+R.gap)*u else self.high*u
		l:lay(u,self.lineM,x,ly,R.w,h,sub)
	end
end

-- ------------------------------------------------------------------ what moves
local function clamp(v) return math.clamp(v,0,1) end
local function ease(t,from,long_) local k=clamp((t-from)/long_);return 1-(1-k)^3 end
S.ease=ease
function S:step(t:number,dt:number,v:number):boolean
	local q,L=self.q,self.L
	if not q or not L then return false end
	local still=K.reduced()
	if still then t=99 end
	local now=os.clock()
	local moving=t<.7
	self.box.Visible=v>.004
	self.cloth:see(v);self.shade:see(v)
	local come=ease(t,0,S.TIME.come)*v
	self.head:see(come)
	if self.titled~=come then self.titled=come;for _,w in self.names do for _,g in w.gui:GetChildren() do (g::any).ImageTransparency=1-come end end end
	self.nums:see(ease(t,.04,S.TIME.come)*v)
	local late=ease(t,.12,S.TIME.come)*v
	self.low:see(late)
	-- its lines, one after the other; the brush under the one he looks at
	if q.lines then
		local M=self.M
		local flow=false
		for i=1,#q.lines do
			local l=self.lines[i]
			if K.spring(self.opens[i],if i==self.pick then 1 else 0,if still then 0 else S.TIME.open,dt) then moving=true;flow=true end
			l:see(ease(t,.05+(i-1)*S.TIME.gap,S.TIME.come)*v)
			local k=0
			if i==self.pick then
				k=if still then 1 else math.max(.02,ease(now-self.markAt,0,S.TIME.line))
				if k<1 then moving=true end
			end
			-- (its state has just changed: the brush passes again)
			local p=self.pulses[l.q.id]
			if p then
				local a=(now-p)/S.TIME.pulse
				if a>=1 or still then self.pulses[l.q.id]=nil else moving=true;if i==self.pick then k=math.min(k,ease(a,0,1)) end end
				l:pop(if still or a>=1 then 0 else math.sin(math.pi*clamp(a)))
			end
			l:mark(k)
		end
		if flow and M.lines and M.lines.open then self:flow() end
	end
	-- what is to be done
	if self.pressed then self.pressed+=dt;if self.pressed>.2 then self.pressed=nil else moving=true end end
	if K.spring(self.swell,if self.hot and q.act and q.act.kind~="short" then 1 else 0,.16,dt) then moving=true end
	local dip=if self.pressed and not still then 1-math.abs(self.pressed/.09-1) else 0
	dip=math.max(dip,0)
	local a=q.act
	if a and self.actAt then
		local x,y,w,h,mid,wy=table.unpack(self.actAt)
		local grow=1+self.swell.x*.03
		local seen=late*(if a.kind=="short" then .38 elseif q.asked then .55 else 1)
		y+=dip*3*L.u;wy+=dip*3*L.u
		if a.kind=="off" then
			self.ink.Position=UDim2.fromOffset(x-6*L.u,y-7*L.u);self.ink.Size=UDim2.fromOffset((w*.96+10*L.u)*grow,h+8*L.u);self.ink.ImageTransparency=1-.97*seen
		else self.red.Position=UDim2.fromOffset(x-(grow-1)*w,y);self.red.Size=UDim2.fromOffset(w*grow*(.45+.55*ease(t,.12,.2)),h);self.red.ImageTransparency=1-seen end
		self.word.Position=UDim2.fromOffset(mid,wy);self.word.TextTransparency=1-late
		self.key.cap.BackgroundTransparency=1-late;self.key.text.TextTransparency=1-late
	end
	self.lock.ImageTransparency=1-late;self.wait.TextTransparency=1-late
	return moving
end
return S
