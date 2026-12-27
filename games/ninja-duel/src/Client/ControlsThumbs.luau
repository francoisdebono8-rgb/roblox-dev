-- (DEV 27/12, the DESIGN's V8: maquettes/a-integrer/commandes-telephone.svg) Under a finger, the controls are his own buttons, where
-- his thumbs find them in a duel (Client/FightTouch gives the places, the sizes, the signs): a thread from what each does to it.
-- The other word, « Strings »: a fighter's, one button after the other as they are pressed. A part of Client/ControlsInk.
-- Not on the drawing, and his: HEAVY and the six small ones have their word on them, and a line for each two; the awakening its
-- thread; what a thumb is on is lit, the rest steps back.
-- Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Fighters=require(Shared.Fighters)
local MoveGraphs=require(Shared.MoveGraphs)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local Sheet=require(script.Parent.ControlsSheet)
local Touch=require(script.Parent.FightTouch)
local RankPath=require(script.Parent.RankPath)
local C=I.C
local T={}
T.__index=T
T.INDIGO=Color3.fromHex("#2E427E")

-- ------------------------------------------------------------------ the mock-up's places
-- From the screen's bottom right corner, at his buttons' own scale (left, up): where the words end and their line, then the thread
-- to the button. The three highest are ours: the drawing has not the awakening, which stands between.
T.SAYS={
	{"Attack","Strike",{284,6},{{278,10},{184,4},{92,24}}},
	{"Jump","Jump",{284,34},{{278,38},{214,34},{168,32}}},
	{"Substitute","Swap out, when hit",{284,62},{{278,65},{254,54},{230,38}}},
	{"Dodge","Dash, dodge",{284,92},{{278,96},{234,86},{180,88}}},
	{"Jutsu","Your four techniques",{284,128},{{278,132},{254,122},{238,108}}},
	{"Awaken","Awaken, when hurt",{284,258},{{278,262},{232,266},{197,268}}},
	{"Ultimate","Your last strength",{284,290},{{278,294},{130,300},{56,246}}},
	{"Guard","Guard, held",{284,322},{{278,326},{36,322},{26,164}}},
}
T.SIZE,T.THREAD=14.5,1.7
-- The six small ones, two by two: what each pair does, in their order.
T.SMALL={"Lock on him. Charge a blow","Draw a kunai. Grab and throw","Throw a tool. Weave hand seals"}
T.STICK={104,84,96,46} -- (from the left, up; the ring, the thumb)
T.LOOK={"Right thumb on the picture: look around","Run at a wall: run up it"}
-- What is said first; his strings: three across; `whose`: their title (x, baseline, size), its line (y, h); a name, its buttons'
-- top, their side, what is between; `other`: where « Another fighter » is said on a phone
T.WIDE={sub={66,142,20},grid={x=64,step=500,y=330,row=168,name=20,top=16,side=64,gap=10},whose={64,268,27},line={280,8}}
T.PHONE={sub={77,54,13},grid={x=24,step=272,y=116,row=86,name=14.5,top=9,side=40,gap=6},whose={24,86,17},line={91,5},other={24,376,15}}
T.ACT={Light="strike",Heavy="heavy",Dodge="dash",Jump="jump",Tool="tool"}
T.SUB={thumbs="Your thumbs, where they already are"}

-- ------------------------------------------------------------------ making
function T.new(page)
	local self=setmetatable({page=page,name="Thumbs",seals={},says={},small={},strings={},press={},s0=-9},T)
	local root=K.make("Frame",page.root,{Name="Thumbs",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=5})
	self.root=root
	self.sub=F.words(root,20,"half",Page.PALE,{Name="Hand",ZIndex=6})
	-- his buttons, and what goes under them: the threads
	local mine=K.make("Frame",root,{Name="Buttons",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2});self.mine=mine
	local function put(name,z,sign,word) local s=Touch.seal(mine,name,z,sign,word);s.box.ZIndex=4;s.word.Visible=word~="";s.z=z;self.seals[name]=s;self:presses(name) return s end
	for name,p in Touch.PLACE do local s=put(name,p[3],p[4],if name=="Heavy" then "Heavy" else "");s.at={p[1],p[2]} end
	for name,p in Touch.EXTRAS do local s=put(name,Touch.EXTRA.z,p[2],p[3]);s.small=p[1] end
	for i=1,4 do local p=Touch.JUTSU[i];local s=put("Jutsu"..i,Touch.JUTSU.z,"fire","");s.at={p[1],p[2]};s.disc.ImageColor3=T.INDIGO end
	local u=put("Ultimate",Touch.ULTIMATE[3],"lightning","");u.at={Touch.ULTIMATE[1],Touch.ULTIMATE[2]};u.disc.ImageColor3=C.ivory;u.sign.ImageColor3=C.ink
	self.ring=I.draw(mine,"disc",Page.GREY,{Name="Stick",AnchorPoint=Vector2.new(.5,.5),ZIndex=3});self.thumb=I.draw(mine,"disc",C.ivory,{Name="Thumb",AnchorPoint=Vector2.new(.5,.5),ZIndex=4})
	self.walk=F.words(mine,13.5,"strong",C.ivory,{Name="Walk",Text="Move. Push far to run",AnchorPoint=Vector2.new(.5,0),ZIndex=5})
	for i,q in T.SAYS do
		local say=F.words(mine,T.SIZE,"strong",C.ivory,{Name="Say_"..q[1],Text=q[2],AnchorPoint=Vector2.new(1,0),ZIndex=5})
		local s={of=q[1],word=say,halo=F.halo(say,2),thread={}}
		for k=1,(#q[4]-1)*RankPath.CUT do s.thread[k]=K.make("Frame",mine,{Name="Thread",BackgroundColor3=C.ivory,BorderSizePixel=0,ZIndex=2}) end
		self.says[i]=s
	end
	for i,t in T.SMALL do local w=F.words(mine,T.SIZE,"half",C.ivory,{Name="Small",Text=t,ZIndex=5});F.halo(w,2);self.small[i]=w end
	self.look={};for i,t in T.LOOK do local w=F.words(mine,T.SIZE,"half",C.ivory,{Name="Look",Text=t,ZIndex=5});F.halo(w,2);self.look[i]=w end
	-- a fighter's strings
	local list=K.make("Frame",root,{Name="Strings",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=2,Visible=false});self.listed=list
	self.whose=F.words(list,27,"strong",C.ivory,{Name="Whose",ZIndex=6});self.under=I.shape(list,"ligne",C.ivory,{Name="Line",ZIndex=6})
	self.another=F.words(list,15,"half",Page.PALE,{Name="Another",Text="Another fighter",ZIndex=6});self.anotherButton=page:press("Another",function() page:second() end,list)
	return self
end
-- A thumb on one of them: it gives, and it alone is lit.
function T:presses(name:string)
	local b=self.page:press("On_"..name,function() end,self.mine)
	self.press[name]=b
	pcall(function()
		b.InputBegan:Connect(function(input)
			local U=Enum.UserInputType
			if input.UserInputType==U.Touch or input.UserInputType==U.MouseButton1 then self.lit=name;self.rest=false;K.sound("wood") end
		end)
		b.InputEnded:Connect(function(input)
			local U=Enum.UserInputType
			if self.lit==name and (input.UserInputType==U.Touch or input.UserInputType==U.MouseButton1) then self.lit=nil;self.rest=false end
		end)
	end)
end

-- ------------------------------------------------------------------ what is shown
function T:fill()
	local page=self.page
	local kit=page.kit
	local thumbs=page.tab~="strings"
	if self.kit~=kit or self.tab~=page.tab then self.s0=os.clock() end
	self.tab=page.tab
	self.mine.Visible=thumbs;self.listed.Visible=not thumbs
	self.other=if thumbs then nil else "Another fighter"
	self.lit=nil;self.rest=false
	self.sub.Text=T.SUB.thumbs;self.sub.Visible=thumbs
	if self.kit==kit then return end
	self.kit=kit
	-- (his techniques have his own signs)
	local def=Fighters[kit]
	for i=1,4 do
		local spec=def and def.Techniques and def.Techniques[i]
		local s=self.seals["Jutsu"..i]
		s.sign:Destroy();s.sign=I.sign(s.box,F.sign(spec and spec.Id),10,C.ivory,{Position=UDim2.fromScale(.24,.23),ZIndex=2});s.sign.Size=UDim2.fromScale(.52,.52)
	end
	self.whose.Text=require(script.Parent.ControlsKeys).title(kit)
	self.list=Sheet.strings(MoveGraphs[kit])
	for i=1,math.max(#self.list,#self.strings) do
		local s,q=self.list[i],self.strings[i]
		if not q then q={name=F.words(self.listed,20,"strong",C.ivory,{Name="String",ZIndex=6}),seals={}};self.strings[i]=q end
		q.on=s~=nil;q.name.Visible=q.on
		for _,d in q.seals do d.box:Destroy() end
		q.seals={}
		if s then
			q.name.Text=s.say
			for j,act in s.acts do local d=Touch.seal(self.listed,act,40,T.ACT[act],"");d.word.Visible=false;d.box.ZIndex=6;d.disc.ImageColor3=T.INDIGO;q.seals[j]=d end
		end
	end
end
function T:leave() self.root.Visible=false;self.lit=nil end
function T:measured():number return math.floor(self.whose.TextBounds.X+self.another.TextBounds.X+self.look[1].TextBounds.X) end

-- ------------------------------------------------------------------ places
function T:lay(L)
	local M=if L.phone then T.PHONE else T.WIDE
	local px,size,put=L.px,L.size,L.put
	local view=L.view
	-- (under the stroke of the word he is at, on a phone smaller than the drawing)
	local W=L.M.tabs
	local sz=size(M.sub[3])
	put(self.sub,px(M.sub[1])+L.push,if L.phone then math.max(px(M.sub[2]),px(W[2]+W[6]+W[5])+sz*.8+2) else px(M.sub[2]),sz)
	if self.page.tab=="strings" then self:laid_(L,M) else
		-- at his buttons' own scale, from the corner they are held by
		local k=Touch.fit(view)
		self.k=k
		local function z(v) return math.max(v*F.EM*k,K.LEAST.read) end
		local from=Touch.under(view)
		for name,s in self.seals do
			local x,y
			if s.small then local a,b=Touch.extraAt(s.small);x,y=from.X+a*k,from.Y+b*k else x,y=view.X-s.at[1]*k,view.Y-s.at[2]*k end
			local side=math.floor(s.z*k+.5)
			s.box.Position=UDim2.fromOffset(x,y);s.box.Size=UDim2.fromOffset(side,side)
			s.word.TextSize=13*math.max(1,k);s.word.Size=UDim2.fromOffset(side*1.6,s.word.TextSize+1)
			local b=self.press[name];local t=math.max(side,K.LEAST.touch);b.Position=UDim2.fromOffset(x-t/2,y-t/2);b.Size=UDim2.fromOffset(t,t)
		end
		for i,s in self.says do
			local q=T.SAYS[i]
			local zz=z(T.SIZE)
			s.word.TextSize=zz;s.word.Size=UDim2.fromOffset(0,zz);s.word.Position=UDim2.fromOffset(view.X-q[3][1]*k,view.Y-q[3][2]*k-zz*F.BASE/F.EM)
			local at={};for j,p in q[4] do at[j]=Vector2.new(view.X-p[1]*k,view.Y-p[2]*k) end
			local curve=RankPath.curve(at)
			local thick=math.max(1,math.floor(T.THREAD*k+.5))
			for j,f in s.thread do
				local mid,long,lean=RankPath.piece(curve[j],curve[j+1])
				local w=math.ceil(long+1)
				f.Size=UDim2.fromOffset(w,thick);f.Position=UDim2.fromOffset(math.floor(mid.X-w/2+.5),math.floor(mid.Y-thick/2+.5));f.Rotation=lean
			end
		end
		-- the six small ones: a line for each two
		local right=from.X+(Touch.EXTRA.from[1]*2+Touch.EXTRA.step)*k+8*k
		for i,w in self.small do local zz=z(T.SIZE);put(w,right,from.Y+(Touch.EXTRA.from[2]+(i-1)*Touch.EXTRA.step)*k+zz*.36,zz) end
		-- the left thumb
		local S=T.STICK
		-- (a tablet's « Back » is under it)
		local lift=if L.phone then 0 else px(64)
		local sx,sy=S[1]*k,view.Y-S[2]*k-lift
		self.ring.Position=UDim2.fromOffset(sx,sy);self.ring.Size=UDim2.fromOffset(S[3]*k,S[3]*k);self.thumb.Position=self.ring.Position;self.thumb.Size=UDim2.fromOffset(S[4]*k,S[4]*k)
		local zz=z(13.5);self.walk.TextSize=zz;self.walk.Size=UDim2.fromOffset(0,zz);self.walk.Position=UDim2.fromOffset(sx,view.Y-14*k-lift-zz*F.BASE/F.EM)
		-- what his thumbs do with no button: beside the left one if it runs into nothing, else under the title (a phone), or in the
		-- empty of a tablet
		zz=z(T.SIZE)
		local one,two=self.look[1],self.look[2]
		one.TextSize=zz;two.TextSize=zz
		local lx,up=sx+(S[3]/2+22)*k,sy+zz*.36-zz*.72
		local function free(x1,x2,base)
			for i,s in self.says do
				local q=T.SAYS[i]
				local y=view.Y-q[3][2]*k
				if math.abs(y-base)<zz*1.15 and x2>view.X-q[3][1]*k-s.word.TextBounds.X-10 and x1<view.X then return false end
			end
			return true
		end
		if free(lx,lx+one.TextBounds.X,up) and free(lx,lx+two.TextBounds.X,up+zz*1.45) then
			put(one,lx,up,zz);put(two,lx,up+zz*1.45,zz)
		elseif L.phone then
			local y=math.max(self.sub.Position.Y.Offset+sz*1.2,58)+zz*.8
			put(one,px(24),y,zz);put(two,px(24),y+zz*1.35,zz)
		else
			local y=from.Y+(Touch.EXTRA.from[2]*2+Touch.EXTRA.step*2)*k+zz*2
			put(one,from.X+6*k,y,zz);put(two,from.X+6*k,y+zz*1.45,zz)
		end
	end
	self.rest=false
end
-- His strings, three across.
function T:laid_(L,M)
	local px,size,put=L.px,L.size,L.put
	local G=M.grid
	local spare=(L.view.Y-L.M.h*L.u)*.4
	put(self.whose,px(M.whose[1]),px(M.whose[2])+spare,size(M.whose[3]))
	self.under.Position=UDim2.fromOffset(px(M.whose[1]-2),px(M.line[1])+spare);self.under.Size=UDim2.fromOffset(self.whose.TextBounds.X*.92,px(M.line[2]))
	for i,q in self.strings do
		if not q.on then continue end
		local x=px(G.x+((i-1)%3)*G.step);local y=px(G.y+math.floor((i-1)/3)*G.row)+spare
		put(q.name,x,y,size(G.name))
		local side=math.floor(px(G.side)+.5)
		for j,d in q.seals do d.x,d.y=x+(j-1)*(side+px(G.gap))+side/2,y+px(G.top)+side/2;d.box.Size=UDim2.fromOffset(side,side);d.box.Position=UDim2.fromOffset(d.x,d.y) end
	end
	local o=M.other
	self.another.Visible=o~=nil;self.anotherButton.Visible=o~=nil
	if o then
		put(self.another,px(o[1]),L.low(o[2]),size(o[3]))
		self.anotherButton.Position=UDim2.fromOffset(px(o[1])-px(8),L.low(o[2])-size(o[3])*.36-22);self.anotherButton.Size=UDim2.fromOffset(self.another.TextBounds.X+px(16),44)
	end
end

-- ------------------------------------------------------------------ what moves
T.LATE=.9
function T:step(t:number,_dt:number)
	if self.rest then return end
	local still=self.page.still
	local s=if still then 99 else math.min(t,os.clock()-self.s0)
	local ease=Page.ease
	self.sub.TextTransparency=1-ease(t,.08,.2)
	if self.tab=="strings" then
		local v=1-ease(s,.02,.18)
		self.whose.TextTransparency=v;self.under.ImageTransparency=v;self.another.TextTransparency=1-ease(t,.2,.2)
		for i,q in self.strings do
			if not q.on then continue end
			q.name.TextTransparency=1-ease(s,.03+i*.02,.16)
			for j,d in q.seals do local g=ease(s,.05+i*.02+j*.05,.14);d.disc.ImageTransparency=1-.93*g;d.sign.ImageTransparency=1-g;d.box.Position=UDim2.fromOffset(d.x,d.y+(1-g)*8) end
		end
	else
		-- (`lit`: what his thumb is on; the others step back)
		local lit=self.lit
		local four=lit~=nil and string.sub(lit,1,5)=="Jutsu"
		local come=ease(t,.04,.2)
		for name,q in self.seals do
			local on=lit==name
			local k=if lit and not on then .38 else 1
			local ivory=on or name=="Ultimate"
			q.disc.ImageColor3=if ivory then C.ivory elseif string.sub(name,1,5)=="Jutsu" then T.INDIGO else C.night;q.sign.ImageColor3=if ivory then C.ink else C.ivory
			q.disc.ImageTransparency=1-(if lit and not on then .55 else .93)*come;q.sign.ImageTransparency=1-k*come;q.word.TextTransparency=1-k*come
			q.scale.Scale=if on then .92 else 1
		end
		for i,q in self.says do
			local on=lit==q.of or (four and q.of=="Jutsu")
			local k=if lit and not on then .3 else 1
			-- the thread runs from the words to the button
			local g=ease(t,.14+(#self.says-i)*.03,.16);q.word.TextTransparency=1-g*k
			local run=ease(t,.22+(#self.says-i)*.03,.26)*#q.thread
			for j,f in q.thread do f.BackgroundTransparency=1-.75*k*math.clamp(run-j+1,0,1) end
		end
		local v=1-ease(t,.2,.2)*(if lit then .38 else 1)
		for _,w in self.small do w.TextTransparency=v end
		for _,w in self.look do w.TextTransparency=v end
		self.walk.TextTransparency=v
		self.ring.ImageTransparency=1-come*(if lit then .5 else 1);self.thumb.ImageTransparency=1-.95*come*(if lit then .5 else 1)
	end
	self.rest=t>T.LATE and s>T.LATE
end
return T
