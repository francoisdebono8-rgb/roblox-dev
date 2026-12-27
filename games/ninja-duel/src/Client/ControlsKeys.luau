-- (DEV 27/12, the DESIGN's V8: maquettes/a-integrer/commandes.svg) What each key does, on a keyboard or a pad: four verbs, a key to a
-- line; under them a fighter's strings, three at a time, one key after the other as they are pressed. A part of Client/ControlsInk.
-- The words and the keys are Client/ControlsSheet's (Sheet.verbs, Sheet.strings). Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local MoveGraphs=require(Shared.MoveGraphs)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local Sheet=require(script.Parent.ControlsSheet)
local C=I.C
local W={}
W.__index=W

-- ------------------------------------------------------------------ the mock-up's places
--   sub      what he has in hand: x, baseline, size
--   cols     the four verbs: x, the step to the next, the first line's top, the step to the next, a key's height, where its word and
--            what it does stand from there, their size, what is between them; title: baseline, size; line: x, y, w, h
--   strings  three of them: x, the step, the title, its line (y, h), a name, their keys' top, height, word, size, gap
--   lower    how much lower the strings are than drawn: there is a fifth line; marks: how many threes there are (the market's)
W.WIDE={sub={66,142,20},cols={x=64,step=376,y=286,row=66,h=40,say=27,size=19,gap=16,title={234,27},line={-2,246,90,8}},
	strings={x=64,step=500,title={604,27},line={616,8},name={662,20},y=680,h=38,say=26,size=18,gap=14},lower=44,marks={1531,848,24,9}}
W.CORNER=.15 -- of a key's height
W.EACH=3
W.SUB={keys="Keyboard and mouse. Take your pad in hand and this page follows",pad="Your pad. Go back to the keyboard and this page follows"}

-- (pure) A key's width for a word of `n` letters, as it is drawn; never narrower than what is written on it.
function W.cap(h:number,n:number,written:number):number
	return if n<2 then h else math.max(h*(.32*n+.7),written+h*.5)
end
-- (pure) « The Avenger's strings ».
function W.title(kit:string):string
	return require(script.Parent.PageMenu).words(require(Shared.KitTexts).name(kit)).."'s strings"
end

-- ------------------------------------------------------------------ making
function W.new(page)
	local self=setmetatable({page=page,name="Keys",cols={},strings={},marks={},at=1,s0=-9},W)
	local root=K.make("Frame",page.root,{Name="Keys",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=5})
	self.root=root
	self.sub=F.words(root,20,"half",Page.PALE,{Name="Hand",ZIndex=6})
	for i=1,#Sheet.PAGE do self.cols[i]={title=F.words(root,27,"strong",C.ivory,{Name="Verb",ZIndex=6}),line=I.shape(root,"ligne",C.ivory,{Name="Line",ZIndex=6}),rows={}} end
	self.whose=F.words(root,27,"strong",C.ivory,{Name="Whose",ZIndex=6});self.under=I.shape(root,"ligne",C.ivory,{Name="Line",ZIndex=6})
	for i=1,W.EACH do self.strings[i]={name=F.words(root,20,"strong",C.ivory,{Name="String",ZIndex=6}),keys={}} end
	self.button=page:press("Strings",function() self:next(1) end,root)
	return self
end
function W:key()
	local k=F.key(self.root,C.ivory,C.ink);k.text.FontFace=I.FONT.strong
	return k
end

-- ------------------------------------------------------------------ what is shown
function W:fill()
	local kit=self.page.kit
	if self.kit~=kit then self.kit=kit;self.list=Sheet.strings(MoveGraphs[kit]);self.at=1;self.s0=os.clock() end
	self.pages=math.ceil(#self.list/W.EACH) -- (he has five at the least)
	self.other="Another fighter";self.more="More strings"
	self.device=nil
end
function W:next(step:number)
	self.at=(self.at-1+step)%self.pages+1
	self.s0=os.clock();self.device=nil
	self.page.laid=nil
	K.sound("paper")
end
function W:go() self:next(1) end
function W:move(x:number,_y:number) if x~=0 then self:next(x) end end
function W:leave() self.root.Visible=false end
-- The words of this hand, on as many keys as it takes.
function W:write(device:string)
	self.device=device
	self.sub.Text=W.SUB[device]
	for i,g in Sheet.verbs(device) do
		local q=self.cols[i]
		q.title.Text=g.title
		-- (as many lines for one as for the other)
		for j,r in g.rows do
			local s=q.rows[j]
			if not s then s={key=self:key(),say=F.words(self.root,19,"half",C.ivory,{Name="Say",ZIndex=6})};q.rows[j]=s end
			if s.long~=r.say[1] then s.long,s.short,s.at=r.say[1],r.say[2],nil;s.say.Text=s.long end
			s.key.text.Text=r.key
		end
	end
	self.whose.Text=W.title(self.kit)
	for i,q in self.strings do
		local s=self.list[(self.at-1)*W.EACH+i]
		q.on=s~=nil;q.name.Visible=q.on;q.name.Text=if s then s.say else ""
		local acts=if s then s.acts else {}
		for j=1,math.max(#acts,#q.keys) do
			local k=q.keys[j]
			if not k then k=self:key();q.keys[j]=k end
			k.cap.Visible=acts[j]~=nil
			if acts[j] then k.text.Text=Sheet.capOf(acts[j],device) end
		end
	end
end

-- ------------------------------------------------------------------ places
-- (what is written is measured a frame late: the page is laid again when it changes)
function W:measured():number
	local n=self.whose.TextBounds.X
	for _,q in self.cols do for _,s in q.rows do n+=s.key.text.TextBounds.X+s.say.TextBounds.X end end
	for _,q in self.strings do for _,k in q.keys do if k.cap.Visible then n+=k.text.TextBounds.X end end end
	return math.floor(n)
end
function W:lay(L)
	if self.device~=L.hand then self:write(if L.hand=="pad" then "pad" else "keys");self.device=L.hand end
	local M=W.WIDE
	local px,size,put=L.px,L.size,L.put
	-- (a window taller than the drawing: what is left over goes above the verbs, above the strings, above the ways out)
	local spare=L.view.Y-L.M.h*L.u
	put(self.sub,px(M.sub[1])+(L.push or 0),px(M.sub[2]),size(M.sub[3]))
	local function cap(k,x,y,h,z)
		-- (a pad's own sign is smaller than a letter in the same type)
		local one=utf8.len(k.text.Text)==1 and #k.text.Text>1
		k.text.TextSize=if one then z*1.4 else z
		local w=math.floor(W.cap(h,utf8.len(k.text.Text) or 1,k.text.TextBounds.X)+.5)
		k.cap.Position=UDim2.fromOffset(x,y);k.cap.Size=UDim2.fromOffset(w,h);k.corner.CornerRadius=UDim.new(W.CORNER,0)
		return w
	end
	local A=M.cols
	local down=spare*.32
	local h=math.floor(px(A.h)+.5)
	for i,q in self.cols do
		local x=px(A.x+(i-1)*A.step)
		local finish=if i<#self.cols then px(A.x+i*A.step)-math.max(px(24),12) else L.view.X-px(24)
		put(q.title,x,px(A.title[1])+down,size(A.title[2]))
		q.line.Position=UDim2.fromOffset(x+px(A.line[1]),px(A.line[2])+down);q.line.Size=UDim2.fromOffset(px(A.line[3]),px(A.line[4]))
		for j,s in q.rows do
			local y=math.floor(px(A.y+(j-1)*A.row)+down+.5)
			local z=size(A.size)
			local w=cap(s.key,x,y,h,z)
			local from=x+w+px(A.gap)
			-- (its short words where the long ones have no room: they are measured the frame after they are written)
			if s.short then
				if s.at~=z then s.at=z;s.wide=nil;s.say.Text=s.long;self.again=true
				elseif not s.wide then s.wide=s.say.TextBounds.X end
				if s.wide then s.say.Text=if s.wide>finish-from then s.short else s.long end
			end
			put(s.say,from,y+px(A.say),z)
		end
	end
	local B=M.strings
	down=px(M.lower)+spare*.62
	put(self.whose,px(B.x),px(B.title[1])+down,size(B.title[2]))
	self.under.Position=UDim2.fromOffset(px(B.x-2),px(B.line[1])+down);self.under.Size=UDim2.fromOffset(math.max(px(90),self.whose.TextBounds.X*.92),px(B.line[2]))
	h=math.floor(px(B.h)+.5)
	self.places={}
	for i,q in self.strings do
		local x=px(B.x+(i-1)*B.step)
		q.x,q.y=x,px(B.name[1])+down
		put(q.name,x,q.y,size(B.name[2]))
		local kx=x
		for _,k in q.keys do
			if not k.cap.Visible then continue end
			k.x,k.y=kx,math.floor(px(B.y)+down+.5)
			kx+=cap(k,kx,k.y,h,size(B.size))+px(B.gap)
		end
	end
	self.button.Position=UDim2.fromOffset(px(B.x)-px(10),px(B.title[1]-30)+down);self.button.Size=UDim2.fromOffset(L.view.X-px(B.x*2)+px(20),px(B.y+B.h-B.title[1]+44))
	-- how many threes, and which one this is
	local m=M.marks
	for i=1,math.max(self.pages,#self.marks) do
		local d=self.marks[i]
		if not d then d=K.make("Frame",self.root,{Name="Mark",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Rotation=45,ZIndex=6});self.marks[i]=d end
		d.Visible=i<=self.pages
		local z=math.max(5,px(m[4]));d.Size=UDim2.fromOffset(z,z);d.Position=UDim2.fromOffset(L.right(m[1])-(self.pages-i)*px(m[3]),L.low(m[2]))
	end
	self.rest=false
end

-- ------------------------------------------------------------------ what moves
W.LATE=.8 -- s
function W:step(t:number,_dt:number)
	local still=self.page.still
	local s=if still then 99 else os.clock()-self.s0
	if self.again then self.again=nil;self.page.laid=nil end
	if self.rest then return end
	local ease=Page.ease
	self.sub.TextTransparency=1-ease(t,.08,.2)
	for i,q in self.cols do
		local v=1-ease(t,.10+i*.03,.18)
		q.title.TextTransparency=v;q.line.ImageTransparency=v
		for j,r in q.rows do
			local g=1-ease(t,.12+i*.03+j*.025,.16)
			r.key.cap.BackgroundTransparency=g;r.key.text.TextTransparency=g;r.say.TextTransparency=g
		end
	end
	local v=1-ease(t,.26,.18)
	self.whose.TextTransparency=v;self.under.ImageTransparency=v
	for i,d in self.marks do d.BackgroundTransparency=1-(1-v)*(if i==self.at then 1 else .35) end
	-- (they come one key after the other, as they are pressed)
	for i,q in self.strings do
		local n=ease(s,.02+i*.03,.16)*(1-v)
		q.name.TextTransparency=1-n
		for j,k in q.keys do
			if not k.cap.Visible then continue end
			local g=ease(s,.05+i*.03+j*.05,.14)*(1-v)
			k.cap.BackgroundTransparency=1-g;k.text.TextTransparency=1-g
			k.cap.Position=UDim2.fromOffset(k.x,k.y+(1-g)*self.page.L.px(8))
		end
	end
	self.rest=t>W.LATE and s>W.LATE
end
return W
