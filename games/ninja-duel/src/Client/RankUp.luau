-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/passage-de-rang*.svg and INDEX § 4) A new
-- rank, the one screen where everything is loud, behind the fight's switch. After the card of the fight that gave it
-- (Client/FightEnd opens it): the plate he wore splits, the new one is struck, its name is cut, he raises his fist, what it
-- brings falls. 2.4 s, and nothing waits for it: « Carry on » answers from the first frame, a press anywhere else goes to
-- the end. What a rank brings is read from Shared/Ranked. Presentation only.
local RunService=game:GetService("RunService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Ranked=require(Shared.Ranked)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Body=require(script.Parent.FightBody)
local Plate=require(script.Parent.RankPlate)
local C=I.C
local R={}
R.__index=R

-- ------------------------------------------------------------------ the mock-ups' places
-- (from the left and from the middle's height; `him`, `brush` and the way on, from the right)
R.WIDE={w=1600,h=900,top={144,-8.95},foot={774,-7.69},plate={424,360,430,-7},left={168,216,118,-24},right={704,517.5,118,18},
	name={88,571.5,150,-7.4,12},under={6,172.5,23,20},him={1176,18,918},brush={736,-72,1044},
	gains={280,871,20,32,44,54},go={1270,809,292,67,1410,850,22}}
R.PHONE={w=844,h=390,top={62.4,-7.37},foot={335.4,-6.33},plate={223.7,156,189.2,-7},left={88.6,93.6,51.9,-24},right={371.4,224.3,51.9,18},
	name={46.4,247.7,66,-7.4,5.3},under={2.6,76,10.5,8.8},him={620.3,7.8,397.8},brush={388.2,-31.2,452.4},
	gains={160.4,381.4,13,18,24,24},go={644,332.4,179,47,730,361,14.5}}
R.CUT={gap=.044,shift=.129}
R.BRUSH=Color3.fromHex("#4A66B8")
-- when (s): the old plate splits; the new one is struck, and holds; its name is cut; he answers; what it brings falls
R.AT={split=0,strike=.25,hold=.10,name=.36,cut=.45,fist=.75,gains=1.1,each=.12,over=2.4}
R.MOVES={{"Guard",0},{"Guard",.75},{"Win",1.02},{"WinOn",1.34}}

-- ------------------------------------------------------------------ pure
-- (DESIGN 26/12, seen in Studio on a screen of 2.25 for 1: « The silver plate » began in the night) The band's lower edge comes
-- down towards the left, and lower the wider the screen: from where, along it, what stands at `top` is clear of it.
function R.clear(wide:number,edge:number,lean:number,top:number):number
	return wide/2-(top-edge)/math.tan(math.rad(math.abs(lean)))
end
function R.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then R.PHONE else R.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- What a rank brings: {sign, words}. `purse`: his, the first time he reaches it only.
function R.gains(rank,purse:number?):{any}
	local full=Ranked.Ranks[rank and rank.index or 1]
	for _,r in Ranked.Ranks do if rank and r.id==rank.id then full=r end end
	local out={{"trophy",Plate.name(full.emblem)}}
	if (purse or 0)>0 then table.insert(out,{"shop","+"..purse.." Ryō"}) end
	if (full.win or 0)>0 then table.insert(out,{"players",full.win.." Ryō a win"}) end
	return out
end
-- The one he wore: the rank of his points before.
function R.old(ranked):string return Ranked.rank(ranked.before or 0).id end

-- ------------------------------------------------------------------ making
function R.new(ui,again)
	local self=setmetatable({ui=ui,again=again,shown=false},R)
	local ground=K.make("Frame",ui.glass or ui.gui,{Name="RankUpGround",BackgroundColor3=C.ivory,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if ui.glass then 60 else 74})
	self.ground=ground
	-- its dots, large at the four corners (the picture is large at its top right: turned over for the left, upside down below)
	self.dots={}
	for i=1,4 do
		local x,y=(i-1)%2,(i-1)//2
		self.dots[i]=I.draw(ground,"dots",C.night,{ImageTransparency=.84,AnchorPoint=Vector2.new(x,y),Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(.5,.5),Rotation=y*180,ZIndex=1})
	end
	self.night={};for i=1,2 do self.night[i]=K.make("Frame",ground,{Name="Night",BackgroundColor3=C.night,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,if i==1 then 0 else 1),ZIndex=2}) end
	self.brush=I.draw(ground,"sp_duels",R.BRUSH,{ImageTransparency=.05,ZIndex=3})
	self.him=K.make("Frame",ground,{Name="Him",BackgroundTransparency=1,ZIndex=4})
	local root=K.make("Frame",ui.gui,{Name="RankUp",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=75})
	self.root=root
	local function turned(name,z) return K.make("Frame",root,{Name=name,BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z}) end
	self.holds={left=turned("OldLeft",6),right=turned("OldRight",6),plate=turned("New",4),name=turned("Name",5)}
	self.plates={left=Plate.new(self.holds.left,"Academy",10,{part="left",alpha=.9}),right=Plate.new(self.holds.right,"Academy",10,{part="right",alpha=.9}),plate=Plate.new(self.holds.plate,"Genin",10,{})}
	self.under=I.shape(self.holds.name,"ligne",C.red,{ZIndex=2})
	self.items={}
	for i=1,3 do self.items[i]={sign=I.sign(root,"trophy",10,C.night,{ZIndex=6}),word=F.words(root,20,"strong",C.night,{ZIndex=6})} end
	-- a press anywhere: to the end
	self.skip=K.make("TextButton",root,{Name="Skip",Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),AutoButtonColor=false,Selectable=false,ZIndex=1})
	self.skip.Activated:Connect(function() self:finish() end)
	self.go=I.shape(root,"trait",C.red,{ZIndex=7})
	self.goWord=F.words(root,22,"strong",Color3.new(1,1,1),{Text="Carry on",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=8})
	self.button=K.make("TextButton",root,{Name="CarryOn",Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=9})
	self.button.Activated:Connect(function() self:close(true) end)
	self.conn=RunService.RenderStepped:Connect(function() if self.shown then pcall(self.step,self) end end)
	return self
end

-- ------------------------------------------------------------------ on, off
function R:open(ranked)
	self.shown=true;self.t0=os.clock();self.still=K.reduced();self.struck=false;self.laid=nil
	self.title=ranked.rank.name or ""
	self.plates.left.rank(R.old(ranked));self.plates.right.rank(R.old(ranked));self.plates.plate.rank(ranked.rank.id)
	local list=R.gains(ranked.rank,ranked.purse)
	for i,q in self.items do local g=list[i];q.on=g~=nil;q.sign.Visible=false;q.word.Visible=false;if g then F.resign(q.sign,g[1]);q.word.Text=g[2] end end
	self.ground.Visible=true;self.root.Visible=true
	-- (a pad starts on it)
	pcall(function() local G=game:GetService("GuiService");if G.SelectedObject then G.SelectedObject=self.button end end)
	self:step()
end
-- `on`: he pressed it (else the street came back by itself).
function R:close(on:boolean?)
	if not self.shown then return end
	self.shown=false
	self.ground.Visible=false;self.root.Visible=false
	if self.body then self.body:gone() end;self.body=nil
	if on and self.again then self.again() end
end
function R:finish() if self.shown and os.clock()-self.t0<R.AT.over then self.t0=os.clock()-R.AT.over end end
-- A key of his (Client/FightEnd): to the end, then on.
function R:press() if os.clock()-self.t0<R.AT.over then self:finish() else self:close(true) end end
-- His body, made while the card before it is read (it takes a moment to dress).
function R:see(model)
	if self.body==nil and model and model:FindFirstChild("HumanoidRootPart") and model:FindFirstChild("Head") then
		local ok,made=pcall(Body.new,self.him,model,{moves=R.MOVES,face="focus",turn=14,z=2})
		if not ok then warn("[RankUp] "..tostring(made)) end
		self.body=ok and made or false
	end
end

-- ------------------------------------------------------------------ places
function R:lay()
	local ui=self.ui
	local view=ui.gui.AbsoluteSize
	local glass=self.ground.AbsoluteSize
	local off=ui.gui.AbsolutePosition-self.ground.AbsolutePosition
	local key=table.concat({math.floor(view.X),math.floor(view.Y),math.floor(glass.X),math.floor(off.X),self.title},"|")
	-- (a word's length can be known a frame late)
	for _,q in self.items do key..="|"..math.floor(q.word.TextBounds.X) end
	if key==self.laid then return end
	self.laid=key
	local M,u=R.measures(view.X,view.Y)
	self.M,self.u=M,u
	local phone=M==R.PHONE
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,if phone then K.LEAST.read else 14) end
	local function right(x) return view.X-px(M.w-x) end
	local function down(y) return view.Y/2+px(y-M.h/2) end
	-- (each corner shows as much of it as its quarter of the screen holds, round dots)
	local k=math.max(u,glass.X/2/640)
	local rw,rh=math.min(640,glass.X/2/k),math.min(512,glass.Y/2/k)
	for i,g in self.dots do
		local turnedOver=(i==1 or i==4)
		g.ImageRectOffset=Vector2.new(if turnedOver then 640 else 640-rw,0);g.ImageRectSize=Vector2.new(if turnedOver then -rw else rw,rh)
		g.Size=UDim2.fromOffset(math.ceil(glass.X/2),math.min(math.ceil(glass.Y/2),math.floor(512*k)))
	end
	-- the night: two sheets of the same ink, one for each of its edges, which do not lean the same
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3
	local deep=px((M.foot[1]-M.top[1])*.72)
	for i,e in {M.top,M.foot} do
		local n=self.night[i]
		n.Size=UDim2.fromOffset(long,deep);n.Rotation=e[2]
		-- (a Frame turns about its middle: put back so that its edge passes where it must)
		local a=math.rad(e[2]);local s=if i==1 then 1 else -1
		n.AnchorPoint=Vector2.new(.5,.5)
		n.Position=UDim2.fromOffset(off.X+view.X/2-math.sin(a)*s*deep/2,off.Y+down(e[1])+math.cos(a)*s*deep/2)
	end
	self.brush.Size=UDim2.fromOffset(px(M.brush[3]),px(M.brush[3]));self.brush.Position=UDim2.fromOffset(off.X+right(M.brush[1]),off.Y+down(M.brush[2]))
	local h=M.him
	self.him.Size=UDim2.fromOffset(px(h[3]),px(h[3]));self.himAt=UDim2.fromOffset(off.X+right(h[1])-px(h[3]/2),off.Y+down(h[2]))
	self.at={}
	for k,hold in self.holds do
		local m=M[k]
		self.at[k]={Vector2.new(px(m[1]),down(m[2])),if k=="name" then m[4] else m[4]}
		if self.plates[k] then self.plates[k].size(px(m[3])) end
		hold.Position=UDim2.fromOffset(px(m[1]),down(m[2]));hold.Rotation=m[4]
	end
	-- its name: a night line round it, which only shows where it leaves the band
	local N=M.name
	for _,c in self.holds.name:GetChildren() do if c.Name=="Lame" then c:Destroy() end end
	self.edge={}
	local cap=px(N[3])
	self.word=I.word(self.holds.name,cap,C.ivory,{ZIndex=4},R.CUT);self.word.set(self.title,false)
	-- (longer than its own plate and what is left of the other: smaller)
	local room=px(if phone then 330 else 700)
	if self.word.width>room then cap*=room/self.word.width;self.word.gui:Destroy();self.word=I.word(self.holds.name,cap,C.ivory,{ZIndex=4},R.CUT);self.word.set(self.title,false) end
	for k=1,8 do local a=k/8*2*math.pi;local e=I.word(self.holds.name,cap,C.night,{ZIndex=1,Position=UDim2.fromOffset(math.cos(a)*px(N[5]),math.sin(a)*px(N[5]))},R.CUT);e.set(self.title,false);self.edge[k]=e end
	self.wasCut=false
	local U=M.under
	self.under.Position=UDim2.fromOffset(px(U[1]),px(U[2])*cap/px(N[3]));self.under.Size=UDim2.fromOffset(self.word.width+px(U[4]),px(U[3]))
	-- what it brings, on one line under the band
	local G=M.gains
	local z=size(G[3])
	local x=math.max(px(G[1]),R.clear(view.X,down(M.foot[1]),M.foot[2],down(G[2])-z*1.1))
	for _,q in self.items do
		if q.on then
			q.sign.Size=UDim2.fromOffset(px(G[4]),px(G[4]));q.word.TextSize=z;q.word.Size=UDim2.fromOffset(0,z)
			q.y=down(G[2])
			q.x=x
			q.wordX=x+px(G[5])
			-- (the drawing's own step, a letter counted for .55 of its size; never into what comes before)
			x+=math.max(px((utf8.len(q.word.Text) or 0)*G[3]*.55+(if phone then 36 else 72)),px(G[5])+q.word.TextBounds.X+px(if phone then 9 else 18))
		end
	end
	local O=M.go
	self.go.Position=UDim2.fromOffset(right(O[1]),down(O[2]));self.go.Size=UDim2.fromOffset(px(O[3]),px(O[4]))
	local gz=size(O[7])
	self.goWord.TextSize=gz;self.goWord.Size=UDim2.fromOffset(px(O[3]),gz);self.goWord.Position=UDim2.fromOffset(right(O[5]),down(O[6])-gz*F.BASE/F.EM)
	local tall=math.max(px(O[4]),48)
	self.button.Position=UDim2.fromOffset(right(O[1]),down(O[2])-(tall-px(O[4]))/2);self.button.Size=UDim2.fromOffset(px(O[3]),tall)
end

-- ------------------------------------------------------------------ what moves
local function ease(t,from,long) local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
function R:step()
	self:lay()
	local t=if self.still then 99 else os.clock()-self.t0
	local A,M,u=R.AT,self.M,self.u
	-- the old plate: whole, where the new one will be, then its two halves fly to their places
	local fly=ease(t,A.split+.05,.18)
	for _,k in {"left","right"} do
		local at,from=self.at[k],self.at.plate
		local p=from[1]:Lerp(at[1],fly)
		self.holds[k].Position=UDim2.fromOffset(p.X,p.Y)
		self.holds[k].Rotation=from[2]+(at[2]-from[2])*fly
		self.plates[k].size(u*(M.plate[3]+(M[k][3]-M.plate[3])*fly))
	end
	-- the new one, struck: it comes down on it in three images and does not move for a tenth of a second
	local hit=math.clamp((t-A.strike)/.06,0,1)
	self.holds.plate.Visible=t>=A.strike
	self.plates.plate.size(u*M.plate[3]*(1+.55*(1-hit)))
	if t>=A.strike+.06 and not self.struck then
		self.struck=true
		if not self.still then pcall(function() local FX=require(script.Parent.GainFX);FX.play("news",.52);FX.play("rise",1,1.6) end) end
	end
	-- (the page shakes once with it)
	local shake=if t>A.strike+.06 and t<A.strike+.06+.22 and not self.still then (1-(t-A.strike-.06)/.22)*7*u else 0
	self.root.Position=UDim2.fromOffset(math.sin(t*95)*shake,math.cos(t*81)*shake)
	-- its name, whole, then cut
	self.holds.name.Visible=t>=A.name
	if t>=A.cut and not self.wasCut then
		self.wasCut=true
		self.word.set("");self.word.set(self.title,true);for _,e in self.edge do e.set("");e.set(self.title,true) end
	end
	self.under.ImageTransparency=1-ease(t,A.cut,.16)
	-- him
	local him=ease(t,.06,.26)
	self.him.Position=self.himAt+UDim2.fromOffset(0,(1-him)*90*u)
	self.brush.ImageTransparency=1-.95*ease(t,.04,.24)
	if self.body then
		-- (he sees what it is, then he answers)
		self.body:mood(if t>=A.fist+.12 then "joy" else "focus")
		self.body:show(him);self.body:pose(t)
	end
	-- what it brings
	for i,q in self.items do
		local at=A.gains+(i-1)*A.each
		local k=ease(t,at,.18)
		q.sign.Visible=q.on and t>=at;q.word.Visible=q.sign.Visible
		if q.on and q.x then
			local drop=(1-k)*-26*u
			local g=M.gains
			q.sign.Position=UDim2.fromOffset(q.x,q.y-24/32*g[4]*u+drop);q.word.Position=UDim2.fromOffset(q.wordX,q.y-q.word.TextSize*F.BASE/F.EM+drop)
			q.sign.ImageTransparency=1-k;q.word.TextTransparency=1-k
		end
	end
	local way=ease(t,.30,.20)
	self.go.ImageTransparency=1-way;self.goWord.TextTransparency=1-way
end
return R
