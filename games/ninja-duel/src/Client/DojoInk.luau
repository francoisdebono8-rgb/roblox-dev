-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/dojo*.svg, ECRANS.md « Techniques, la suite ») THE
-- TECHNIQUES: his fighter's seven scrolls hang side by side, his four techniques, his awakening, his style, his body; beside
-- them a leaf says the one he looks at in full, and what he can add to it. Behind them, his own arts, whatever the fighter:
-- the scrolls roll up, a thread is drawn, five natures land on it and eight slips of linen fall.
--   Client/ScrollInk   a scroll, a line, a nature, a slip      Client/DojoSheet   the leaf
--   Shared/Scrolls     what is on each (the tree, the arts), what the red says
-- Takes the place of Client/Dojo and of the tree's panel while the DESIGN's screens are on; the same calls:
--   d=D.new(gui,send,actions)  d:openAt(kit,kits)  d:refresh(kits)  d:notice(text)  d:shown()  d:close()  d.onShow  d.onHide
-- It asks (LearnNode, SetNode, NinjaLearn, NinjaSet); the game decides: nothing is shown as his before its answer.
-- Left and right: the scroll beside. Up and down: the line. Enter: what the red says. Q: another of his fighters. N: his arts.
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Scrolls=require(Shared.Scrolls)
local KitTexts=require(Shared.KitTexts)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local P=require(script.Parent.ScrollInk)
local Sheet=require(script.Parent.DojoSheet)
local C=I.C
local D={}
D.__index=D
local put,size=P.put,P.size

-- ------------------------------------------------------------------ the mock-ups' places
D.WIDE={w=1600,h=900,title={64,46,54},who={66,140,20},points={1536,70,22,56.7,46,30},ridges={468,432},
	first=54,step=142,tops={232,262},look={-9,-26},room=1064,
	thread={{80,440},{420,420},{760,446},{1040,420}},span={148,878,296,11},
	natures={150,182,300},slips={58,466,232,150},
	ways={{24,838,28,64,858,20},{152.4,838,28,192.4,858,20},{397.4,838,28,437.4,858,20}},apart=57.3}
D.PHONE={w=844,h=390,title={76,30,19},who={76,49,13},points={828,34,15,25.6,18,20},ridges={202.8,187.2},disc={16,8,46},chevron={27,19,24},
	first=20,step=100,tops={92,92},look={-4,-14},alone={18,84,86,230},swipe={{166,366,13},{62,352,13}},
	span={51,422,100,8},natures={52,92,104},slips={18,186,114,96},words={716,34,14,24}}
D.THREAD,D.RIDGES,D.GREY=Color3.fromHex("#42507F"),Color3.fromHex("#5E79C4"),Color3.fromHex("#26315C")
D.LEAN={.7,-1.4}
-- (s) the gesture between the two pages, all told; how long a choice takes; how long the game may take to answer, a word to stay
D.TIME={turn=.52,choose=.18,open=.24,apart=.03,swap=.14,answer=4,said=3.5,fade=.12}
D.REST=1.1
D.KEYS={Left={-1,0},Right={1,0},Up={0,-1},Down={0,1},A={-1,0},D={1,0},W={0,-1},S={0,1},DPadLeft={-1,0},DPadRight={1,0},DPadUp={0,-1},DPadDown={0,1}}
D.DOES={Return="act",KeypadEnter="act",Space="act",ButtonA="act",Q="other",ButtonY="other",N="turn",ButtonX="turn",ButtonL1="turn",ButtonR1="turn",B="close",Backspace="close",ButtonB="close"}

-- ------------------------------------------------------------------ pure
local function clamp(v:number):number return math.clamp(v,0,1) end
local ease=Sheet.ease
function D.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then D.PHONE else D.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- (phone) Which three of the seven are there when the i-th is the one he looks at: how many are before them.
function D.window(i:number):number return math.clamp(i-2,0,4) end
-- The gesture at `s` seconds of it (0: the scrolls hang; D.TIME.turn: the arts are there): how far the i-th scroll is unrolled,
-- how much of its rod is left; the thread; the i-th nature; the slips; which of the two is named, how clearly.
function D.gesture(s:number,i:number):any
	local rolled=ease(s,(i-1)*D.TIME.apart,D.TIME.open)
	return {
		open=1-rolled,rod=1-clamp((s-(i-1)*D.TIME.apart-.20)/.08),thread=ease(s,.22,.14),nature=ease(s,.24+(i-1)*.04,.12),slip=ease(s,.34,.18),
		title=if s<D.TIME.turn/2 then 1-clamp((s-.16)/.10) else clamp((s-.26)/.10),arts=s>=D.TIME.turn/2,
	}
end
-- « Level 9 » on the leaf's foot.
function D.waits(need:string?):string?
	return need and (string.gsub(need,"^Level","Opens at level"))
end
-- From one of the arts to the next: `row` 0 the natures, 1 and 2 the slips.
function D.step_(row:number,i:number,x:number,y:number):(number,number)
	if x~=0 then return row,math.clamp(i+x,1,if row==0 then 5 else 4) end
	local to=math.clamp(row+y,0,2)
	if to==row then return row,i end
	if row==0 then return to,math.floor((i-1)*3/4+.5)+1 elseif to==0 then return to,math.floor((i-1)*4/3+.5)+1 end
	return to,i
end

-- ------------------------------------------------------------------ making
function D.new(gui,send,actions)
	local self=setmetatable({gui=gui,send=send,actions=actions or {},open=false,face="scrolls",at=0,pick=1,line=0,art={0,3},rolls={},natures={},slips={},turnS=0,slide={x=0,v=0},alone={x=0,v=0},leaf={},downs={}},D)
	local glass=K.glassOf(gui)
	local ground=K.make("Frame",glass or gui,{Name="DojoInkGround",BackgroundColor3=C.night,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if glass then 50 else 59})
	self.ground=ground
	self.dots=I.draw(ground,"band",C.ivory,{ImageTransparency=.92,ZIndex=1});self.ridges=I.draw(ground,"ridges",D.RIDGES,{ImageTransparency=.74,ZIndex=2})
	-- (every click stops here: none reaches the village behind)
	local root=K.make("TextButton",gui,{Name="DojoInk",Text="",AutoButtonColor=false,Selectable=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true,ZIndex=60})
	self.root=root
	-- the thread, behind what hangs
	self.threads={};for i=1,3 do self.threads[i]=I.shape(root,"ligne",D.THREAD,{Name="Thread"..i,AnchorPoint=Vector2.new(.5,.5),ZIndex=2}) end
	self.span=I.shape(root,"ligne",D.THREAD,{Name="Span",ZIndex=2})
	for i=1,7 do self.rolls[i]=P.roll(root,3,function() self:tap(function() self:look(i) end) end);local r=self.rolls[i];r.sel={x=0,v=0};r.over={x=0,v=0}
		r.button.MouseEnter:Connect(function() r.hot=true;self.rested=nil end);r.button.MouseLeave:Connect(function() r.hot=nil;self.rested=nil end) end
	for i=1,5 do self.natures[i]=P.nature(root,4,function() self:toArt(0,i) end);self.natures[i].grow={x=0,v=0};self.natures[i].eyed={x=0,v=0} end
	for i=1,8 do self.slips[i]=P.slip(root,4,function() self:toArt((i-1)//4+1,(i-1)%4+1) end) end
	self.sheet=Sheet.new(root,{act=function() self:act() end,line=function(i) self:toLine(i) end,wake=function() self.rested=nil end})
	-- the head
	self.titleWord=F.words(root,19,"strong",C.ivory,{Name="TitleWord",ZIndex=7});self.who=F.words(root,20,"half",P.PALE,{Name="Who",ZIndex=7})
	self.points=F.words(root,22,"strong",C.ivory,{Name="Points",TextXAlignment=Enum.TextXAlignment.Right,AnchorPoint=Vector2.new(1,0),ZIndex=7})
	self.pointsSign=I.sign(root,"techniques",10,C.ivory,{Name="PointsSign",ZIndex=7})
	self.hint=F.words(root,13,"half",P.PALE,{Name="Hint",TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=7})
	-- the ways out: a key and a word; under a finger, a disc, and two words at the head
	self.ways={}
	for i,q in {{"Back",function() self:close() end},{"Other",function() self:other() end},{"Turn",function() self:turn() end}} do
		local w={key=F.key(root,C.ivory,C.ink),word=F.words(root,20,"half",if i==1 then C.ivory else P.PALE,{Name=q[1],ZIndex=7}),line=I.shape(root,"ligne",P.PALE,{Name=q[1].."Line",ZIndex=6})}
		w.button=K.make("TextButton",root,{Name=q[1].."_",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=20});w.button.Activated:Connect(q[2])
		self.ways[i]=w
	end
	self.disc=I.draw(root,"disc",D.GREY,{Name="BackDisc",ZIndex=6});self.chevron=I.icon(root,"chevron",10,C.ivory,{ZIndex=7})
	UIS.InputBegan:Connect(function(input)
		if not self.open then return end
		if input.KeyCode==Enum.KeyCode.Escape and K.free(self) then self:close() end
		if input.UserInputType==Enum.UserInputType.Touch then self:finger(input) end
	end)
	UIS.InputChanged:Connect(function(input) if self.open and self.held and input==self.held.input then self:drag(input.Position.X) end end)
	UIS.InputEnded:Connect(function(input) if self.held and input==self.held.input then self:drop() end end)
	self.conn=RunService.RenderStepped:Connect(function(dt)
		if not self.open and not self.leaving then return end
		local ok,err=pcall(self.step,self,math.min(dt,.05))
		if not ok and self.told~=err then self.told=err;warn("[DojoInk] "..tostring(err)) end
	end)
	return self
end
function D.hand():string
	local hand="keys"
	pcall(function() hand=require(script.Parent.Say).hand() end)
	return hand
end

-- ------------------------------------------------------------------ on, off
function D:shown():boolean return self.open end
function D:openAt(kit:string,kits:any)
	if self.open then return end
	self.kit=kit;self.kits=kits
	self.wall=nil
	self.open=true;K.turned(self,true);self.leaving=nil;self.face="scrolls";self.turnS=0;self.asked=nil;self.said=nil;self.swap=nil
	self.t0=os.clock();self.still=K.reduced()
	self:read()
	self.pick=Scrolls.opens(self.wall);self.line=Scrolls.line(self.wall.rolls[self.pick])
	local row,i=Scrolls.artOpens(self.arts);self.art=if row=="arts" then {(i-1)//4+1,(i-1)%4+1} else {0,i}
	for i,r in self.rolls do r.sel.x=if i==self.pick then 1 else 0;r.sel.v=0 end
	self.slide.x=D.window(self.pick);self.slide.v=0
	self.ground.Visible=true;self.root.Visible=true
	self:tell(true)
	self:bind(true)
	K.sound("open")
	if self.onShow then pcall(self.onShow) end
end
function D:close()
	if not self.open then return end
	self.open=false;self.held=nil;self.asked=nil;K.turned(self,false)
	self:bind(false)
	K.sound("close")
	self.leaving=os.clock()
	if self.still or K.reduced() then self:gone() end
	if self.onHide then pcall(self.onHide) end
end
function D:hide() self:close() end
function D:gone() self.leaving=nil;self.ground.Visible=false;self.root.Visible=false end

-- ------------------------------------------------------------------ what is told
-- What the game says of this fighter and of his arts now.
function D:read()
	local k=self.kits
	-- (the lines under his eyes keep their place, whatever he has just done to one)
	local kept=nil
	local r=self.wall and self.wall.kit==self.kit and self.wall.rolls[self.pick]
	if r then local ids={};for i,l in r.lines do ids[i]=l.id end;kept={[r.key]=ids} end
	self.wall=Scrolls.wall(self.kit,k and k.trees and k.trees[self.kit],kept) or self.wall
	self.arts=Scrolls.arts(k and k.ninja)
	self.nextKit=Scrolls.next(k,self.kit)
	for i,q in self.wall.rolls do self.rolls[i]:fill(q) end
	for i,n in self.natures do if self.arts.natures[i] then n:fill(self.arts.natures[i]) end end
	for i,s in self.slips do if self.arts.arts[i] then s:fill(self.arts.arts[i]) end end
	self.laid=nil;self.rested=nil
end
function D:artNow():any
	local a=self.art
	return if a[1]==0 then self.arts.natures[a[2]] else self.arts.arts[(a[1]-1)*4+a[2]]
end
-- The leaf's words for what he looks at.
function D:words():any
	if self.face=="arts" then
		local q=self:artNow()
		if not q then return nil end
		return {id=q.id,mode="arts",mark=q,name=q.name,what=q.what,foot=if q.nature then "One nature at a time" else "Works with the eight fighters",act=Scrolls.act(q,self.arts.free),wait=D.waits(q.need),status=q.status}
	end
	local r=self.wall.rolls[self.pick]
	if not Scrolls.his(r) then
		local names={};for _,l in r.lines do table.insert(names,l.name) end
		return {id=r.node,mode="new",mark=r,name=r.name,what=r.what,numbers=r.numbers,foot=Sheet.after(names,46),act=Scrolls.act(r,self.wall.free),wait=D.waits(r.need),status=r.status}
	end
	local l=r.lines[self.line]
	return {id=l and l.id,mode=if #r.lines>4 then "style" else "learned",mark=r,name=r.name,what=r.what,numbers=r.numbers,brief=if r.numbers then Scrolls.brief(r.numbers) else r.what,lines=r.lines,pick=self.line,
		note=if l and l.other then "Or "..l.other..", not both" else nil,act=l and Scrolls.act(l,self.wall.free) or nil,wait=if l and (l.status=="tier" or l.status=="locked") then D.waits(l.right) else nil,status=l and l.status}
end
-- `fresh`: something else than before is on the leaf.
function D:tell(fresh:boolean?)
	local q=self:words()
	if not q then return end
	q.said=self.said;q.asked=self.asked~=nil
	self.leafNow=q
	if fresh then self.told_=os.clock() end
	self.sheet:fill(q,fresh)
	self.laid=nil;self.rested=nil
end
-- The game's answer, or anything it tells of his fighters.
function D:refresh(kits:any)
	if kits then self.kits=kits end
	if not self.open then return end
	local was={}
	for _,r in self.wall.rolls do if r.node then was[r.node]=r.status end;for _,l in r.lines do was[l.id]=l.status end end
	for _,list in {self.arts.natures,self.arts.arts} do for _,a in list do was[a.id]=a.status end end
	local mode=self.leafNow and self.leafNow.mode
	self:read()
	local a=self.asked
	local changed=false
	local function see(id,status)
		if was[id]~=status and (status=="active" or status=="off") then self.sheet:pulse(id);if a and a.id==id then changed=true end end
	end
	for _,r in self.wall.rolls do if r.node then see(r.node,r.status) end;for _,l in r.lines do see(l.id,l.status) end end
	for _,list in {self.arts.natures,self.arts.arts} do for _,q in list do see(q.id,q.status) end end
	if changed then
		self.asked=nil;self.said=nil
		K.sound(if a.kind=="learn" then "tie" else "wood")
	end
	-- (a technique that is his now opens on the first line of its list: what he can have comes first)
	local r=self.wall.rolls[self.pick]
	self.line=math.clamp(self.line,if #r.lines>0 then 1 else 0,#r.lines)
	local now=self:words()
	self:tell(now~=nil and now.mode~=mode)
end
-- What the game answers instead.
function D:notice(text:string)
	self.asked=nil
	self.said=F.plain(text)
	local said=self.said
	self:tell()
	task.delay(D.TIME.said,function() if self.said==said then self.said=nil;if self.open then self:tell() end end end)
end

-- ------------------------------------------------------------------ what he does
function D:look(i:number)
	if not self.open or self.face~="scrolls" or self.swap or i==self.pick or not self.wall.rolls[i] then return end
	self.pick=i;self.line=Scrolls.line(self.wall.rolls[i]);self.said=nil
	K.sound("paper")
	self:tell(true)
end
function D:toLine(i:number)
	local r=self.wall.rolls[self.pick]
	if not self.open or self.face~="scrolls" or i==self.line or not r.lines[i] then return end
	self.line=i;self.said=nil
	K.sound("brush")
	self:tell()
end
function D:toArt(row:number,i:number)
	if not self.open or self.face~="arts" or (self.art[1]==row and self.art[2]==i) then return end
	self.art={row,i};self.said=nil
	K.sound("brush")
	self:tell(true)
end
function D:move(x:number,y:number)
	if self.face=="arts" then
		local row,i=D.step_(self.art[1],self.art[2],x,y)
		self:toArt(row,i)
	elseif x~=0 then self:look(self.pick+x) else self:toLine(self.line+y) end
end
-- The other page: under his eyes, and the way back at any moment.
function D:turn()
	if not self.open or self.swap then return end
	self.face=if self.face=="arts" then "scrolls" else "arts"
	self.said=nil
	K.sound("paper")
	self:tell(true)
end
-- Another of his fighters: the seven roll up, his hang in their place.
function D:other()
	if not self.open or self.swap or self.face~="scrolls" or not self.nextKit then return end
	self.swap={at=os.clock(),kit=self.nextKit}
	self.rested=nil
	K.sound("paper")
end
function D:changed(kit:string)
	self.kit=kit;self.asked=nil;self.said=nil
	self:read()
	self.pick=Scrolls.opens(self.wall);self.line=Scrolls.line(self.wall.rolls[self.pick])
	self:tell(true)
end
function D:act()
	local q=self.leafNow
	if not self.open or not q or self.asked or self.swap then return end
	local a=q.act
	if not a or a.kind=="short" or not q.id then K.sound("wood");return end
	if self.face=="arts" then
		if a.kind=="learn" then self.send("NinjaLearn",{node=q.id}) else self.send("NinjaSet",{node=q.id,on=a.kind=="on"}) end
	elseif a.kind=="learn" then self.send("LearnNode",{player=self.kit,node=q.id})
	else self.send("SetNode",{player=self.kit,node=q.id,on=a.kind=="on"}) end
	local asked={id=q.id,kind=a.kind}
	self.asked=asked
	self:tell()
	task.delay(D.TIME.answer,function() if self.asked==asked and self.open then self:notice("Nothing changed: the game did not answer.") end end)
end
-- A press that ends a swipe chooses nothing.
function D:tap(act) if not self.swiped then act() end end

-- ------------------------------------------------------------------ his keys, his finger
function D:bind(on:boolean)
	table.clear(self.downs);self.flick=nil
	pcall(function()
		local CAS=game:GetService("ContextActionService")
		if not on then CAS:UnbindAction("NinjaDojo") return end
		local all={Enum.KeyCode.Thumbstick1}
		for _,t in {D.KEYS,D.DOES} do for name in t do table.insert(all,(Enum.KeyCode::any)[name]) end end
		CAS:BindActionAtPriority("NinjaDojo",function(_,state,input) return if self:key(input,state) then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass end,false,Enum.ContextActionPriority.High.Value+60,table.unpack(all))
	end)
	pcall(function() local GS=game:GetService("GuiService");if on then GS.SelectedObject=nil end end)
end
-- true: it was for the page (all of them are, while it is there: he does not walk behind it).
function D:key(input:any,state:any):boolean
	-- (the controls are over it: the keys are theirs)
	if not self.open or (K.top()~=nil and K.top()~=self) then return false end
	local name=input.KeyCode.Name
	if name=="Thumbstick1" then self:stick(input.Position.X,input.Position.Y) return true end
	if state.Name~="Begin" then self.downs[name]=nil;return true end
	-- (a key he was holding when it opened says nothing)
	if self.downs[name] then return true end
	self.downs[name]=os.clock()
	local step,does=D.KEYS[name],D.DOES[name]
	if step then self:move(step[1],step[2])
	elseif does=="act" then if self.leafNow and self.leafNow.act then self.sheet:press() else self:act() end elseif does then (self::any)[does](self) end
	return true
end
-- The stick: a push is a step; held, it goes on.
function D:stick(x:number,y:number)
	local far=math.sqrt(x*x+y*y)
	if far<.4 then self.flick=nil return end
	if far<.6 then return end
	local dx,dy=0,0
	if math.abs(x)>math.abs(y) then dx=if x>0 then 1 else -1 else dy=if y>0 then -1 else 1 end
	if self.flick and self.flick[1]==dx and self.flick[2]==dy then return end
	self.flick={dx,dy,os.clock()+.38}
	self:move(dx,dy)
end
-- (phone) A finger on the row takes it along; let go, it stops at the scroll beside.
function D:finger(input:any)
	local L=self.L
	if not L or not L.phone or self.face~="scrolls" then return end
	local p=input.Position
	if p.Y<L.px(64) or p.X>self.leafX then return end
	self.held={input=input,x=p.X,moved=0};self.swiped=nil
end
function D:drag(x:number)
	local h=self.held
	h.moved=x-h.x
	if math.abs(h.moved)>14 then self.swiped=true end
	self.rested=nil
end
function D:drop()
	local h=self.held;self.held=nil
	if h and self.swiped then
		local n=math.abs(h.moved)/self.L.px(D.PHONE.step)
		local step=if n>.24 then math.max(1,math.floor(n+.5)) else 0
		if step>0 then self:look(math.clamp(self.pick+(if h.moved<0 then step else -step),1,7)) end
		-- (the press under the finger comes with it: it is not a choice)
		task.delay(.05,function() self.swiped=nil end)
	end
	self.rested=nil
end

-- ------------------------------------------------------------------ places
function D:seal():string
	local v=self.gui.AbsoluteSize
	local t={math.floor(v.X),math.floor(v.Y),math.floor(self.ground.AbsoluteSize.X),math.floor(K.bar()),D.hand(),self.face,self.kit or "",math.floor(self.points.TextBounds.X),math.floor(self.who.TextBounds.X)}
	for _,w in self.ways do table.insert(t,math.floor(w.word.TextBounds.X));table.insert(t,math.floor(w.key.text.TextBounds.X)) end
	return table.concat(t,"|")
end
function D:lay()
	local seal=self:seal()
	if self.laid==seal then return end
	local view=self.gui.AbsoluteSize
	local M,u=D.measures(view.X,view.Y)
	local phone=M==D.PHONE
	local hand=D.hand()
	local off=self.gui.AbsolutePosition-self.ground.AbsolutePosition
	local glass=self.ground.AbsoluteSize
	local L={M=M,u=u,phone=phone,hand=hand,view=view}
	function L.px(v) return v*u end
	function L.right(x) return view.X-(M.w-x)*u end
	function L.low(y) return view.Y-(M.h-y)*u end
	self.L=L
	local px,low,right=L.px,L.low,L.right
	local finger=hand=="touch"
	local arts=self.face=="arts"
	-- what is in the middle stays there on a taller window; on a wider one the scrolls stand further apart, then come to the middle
	self.midY=(view.Y-M.h*u)/2
	local more=view.X-M.w*u
	self.gap=if phone then 0 else math.min(more/7,px(M.step)*.22)
	self.midX=if phone then 0 else (more-self.gap*6)/2
	self.artX=if phone then 0 else more/2
	I.band(self.dots,phone,u,glass.X)
	local g=M.ridges;self.ridges.Size=UDim2.fromOffset(glass.X,px(g[2]));self.ridges.Position=UDim2.fromOffset(0,off.Y+low(g[1]))
	-- its name, and whose it is; right of Roblox's own buttons
	local bar=K.bar()
	local push=if bar>0 and phone then math.max(0,bar+12-px(M.disc[1])) elseif bar>0 and px(M.title[2])<58 then math.max(0,bar+14-px(M.title[1])) else 0
	self.push=push
	self.titleWord.Visible=phone
	if phone then
		if self.titles then for _,w in self.titles do w.gui:Destroy() end;self.titles=nil end
	elseif not self.titles or self.titleFor~=px(M.title[3]) then
		self.titleFor=px(M.title[3])
		for _,w in self.titles or {} do w.gui:Destroy() end
		self.titles={}
		for i,t in {"TECHNIQUES","NINJA ARTS"} do local w=I.word(self.root,self.titleFor,C.ivory,{Name="Title"..i,ZIndex=7},Sheet.CUT);w.set(t);self.titles[i]=w end
	end
	for _,w in self.titles or {} do w.gui.Position=UDim2.fromOffset(px(M.title[1])+push,px(M.title[2])) end
	put(self.who,px(M.who[1])+push,px(M.who[2]),size(M.who[3],u))
	local p=M.points
	put(self.points,right(p[1]),px(p[2]),size(p[3],u))
	self.pointsSign.Size=UDim2.fromOffset(math.max(px(p[6]),K.LEAST.sign),math.max(px(p[6]),K.LEAST.sign))
	-- the ways out
	self.disc.Visible=phone;self.chevron.Visible=phone
	if phone then
		local q,c=M.disc,M.chevron
		self.disc.Position=UDim2.fromOffset(px(q[1])+push,px(q[2]));self.disc.Size=UDim2.fromOffset(px(q[3]),px(q[3]))
		self.chevron.Position=UDim2.fromOffset(px(c[1])+push,px(c[2]));self.chevron.Size=UDim2.fromOffset(px(c[3]),px(c[3]))
		local k=math.max(px(q[3]),48)
		local w=self.ways[1];w.word.Visible=false;w.line.Visible=false;w.key.cap.Visible=false
		w.button.Size=UDim2.fromOffset(k,k);w.button.Position=UDim2.fromOffset(px(q[1]+q[3]/2)+push-k/2,math.max(0,px(q[2]+q[3]/2)-k/2))
		-- (a phone has no key to tell: two words at the head)
		local W=M.words
		local x=right(W[1])-math.max(0,self.points.TextBounds.X-px(58))
		for _,i in {3,2} do
			local w=self.ways[i]
			local on=if i==2 then self.nextKit~=nil and not arts else true
			w.word.Visible=on;w.line.Visible=on;w.button.Visible=on;w.key.cap.Visible=false
			if on then
				put(w.word,0,px(W[2]),size(W[3],u),if i==2 then "Another fighter" elseif arts then "Techniques" else "Ninja arts")
				local long=w.word.TextBounds.X
				x-=long
				w.word.Position=UDim2.fromOffset(x,w.word.Position.Y.Offset)
				w.line.Position=UDim2.fromOffset(x-2,px(W[2]+3));w.line.Size=UDim2.fromOffset(long+4,math.max(3,px(4)))
				w.button.Position=UDim2.fromOffset(x-px(W[4])/2,px(W[2])-size(W[3],u)*.4-24);w.button.Size=UDim2.fromOffset(long+px(W[4]),48)
				x-=px(W[4])
			end
		end
	else
		local x=nil
		local slot=0
		for i,w in self.ways do
			local on=i~=2 or (self.nextKit~=nil and not arts)
			w.word.Visible=on;w.button.Visible=on;w.line.Visible=false;w.key.cap.Visible=on and not finger
			if on then
				slot+=1
				local B=M.ways[slot]
				local kx=if x and slot>2 then math.max(x+px(M.apart),px(B[1])*0) else px(B[1])
				if x and slot==2 then kx=math.max(kx,x+px(40)) end
				if not finger then w.key.z=math.max(px(B[3]),18);w.key.for_=nil;F.write(w.key,if hand=="pad" then Controls.face(({"B","Y","X"})[i]) else Controls.cap(({"B","Q","N"})[i]));w.key.cap.Position=UDim2.fromOffset(kx,low(B[2])) end
				local tx=if finger then kx else kx+w.key.cap.Size.X.Offset+px(B[4]-B[1]-B[3])
				put(w.word,tx,low(B[5]),size(B[6],u),if i==1 then "Back" elseif i==2 then "Another fighter" elseif arts then "Techniques" else "Ninja arts")
				x=tx+w.word.TextBounds.X
				w.button.Position=UDim2.fromOffset(kx-px(8),low(B[2]+B[3]/2)-24);w.button.Size=UDim2.fromOffset(math.max(48,x-kx+px(20)),48)
			end
		end
	end
	-- the thread behind the scrolls, and the one of the natures
	if M.thread then
		for i,t in self.threads do
			local a,b=M.thread[i],M.thread[i+1]
			local ax,bx=px(a[1])+self.midX+self.gap*(i-1)*2,px(b[1])+self.midX+self.gap*i*2
			local ay,by=px(a[2])+self.midY,px(b[2])+self.midY
			t.Position=UDim2.fromOffset((ax+bx)/2,(ay+by)/2);t.Size=UDim2.fromOffset(math.sqrt((bx-ax)^2+(by-ay)^2)+px(6),math.max(3,px(10)));t.Rotation=math.deg(math.atan2(by-ay,bx-ax))
		end
	end
	for _,t in self.threads do t.Visible=M.thread~=nil end
	self:head()
	self.laid=self:seal()
	self.rested=nil
end
-- What the head says of the page he is on.
function D:head()
	local L=self.L
	local arts=self.named
	local w=self.wall
	self.who.Text=if arts then "Yours, with every fighter" else F.named(KitTexts.name(self.kit))..", level "..w.level
	local n=if arts then self.arts.free else w.free
	self.points.Text=if arts then n..(if n==1 then " ninja point" else " ninja points") else Scrolls.points(n)..(if L.phone then "" else " to spend")
	local r=w.rolls[self.pick]
	self.titleWord.Text=if arts then "Ninja arts" elseif self.leafNow and self.leafNow.mode=="style" then r.name else "Techniques"
	if L.phone then put(self.titleWord,L.px(L.M.title[1])+self.push,L.px(L.M.title[2]),size(L.M.title[3],L.u)) end
	local p=L.M.points
	self.pointsSign.Position=UDim2.fromOffset(L.right(p[1])-self.points.TextBounds.X-L.px(p[4]),L.px(p[5]))
	self.pointsSign.Visible=not (arts and L.phone)
end

-- ------------------------------------------------------------------ what moves
local function mix(a,b,k) return a+(b-a)*k end
function D:step(dt:number)
	if self.leaving then
		-- (it goes at once: the village is his again)
		local k=1-clamp((os.clock()-self.leaving)/.16)
		self.v=k
		if k<=0 then self:gone() return end
	else self.v=1 end
	local now=os.clock()
	-- (held, the stick goes on to the next)
	local f=self.flick
	if f and now>f[3] then f[3]=now+.13;self:move(f[1],f[2]) end
	self:lay()
	if self:headSeal()~=self.headed then self.headed=self:headSeal();self:head() end
	local L=self.L
	local t=if self.still then 99 else now-self.t0
	-- how far the gesture between the two pages is
	local to=if self.face=="arts" then D.TIME.turn else 0
	if self.turnS~=to then
		self.rested=nil
		if self.still then self.turnS=to elseif to>0 then self.turnS=math.min(to,self.turnS+dt) else self.turnS=math.max(0,self.turnS-dt) end
	end
	if self.rested and t>D.REST and not self.held and not self.leaving then return end
	local moving=self.turnS~=to or t<D.REST or self.held~=nil or self.leaving~=nil
	-- another fighter: they roll up, his are hung
	local sw=self.swap
	local swung=nil
	if sw then
		moving=true
		swung=now-sw.at
		if not sw.done and (swung>=D.TIME.swap or self.still) then sw.done=true;self:changed(sw.kit);for i,r in self.rolls do r.sel.x=if i==self.pick then 1 else 0;r.sel.v=0 end;self.slide.x=D.window(self.pick);self:lay();L=self.L end
		if swung>D.TIME.swap+D.TIME.open+7*D.TIME.apart or self.still then self.swap=nil;swung=nil end
	end
	local v=self.v
	self.ground.BackgroundTransparency=1-ease(t,0,.16)*v
	self.dots.ImageTransparency=1-.08*ease(t,.1,.3)*v;self.ridges.ImageTransparency=1-.26*ease(t,.04,.3)*v
	local G=D.gesture(self.turnS,1)
	if G.arts~=self.named then self.named=G.arts;self:head() end
	-- the head and the ways out
	local said=ease(t,.08,.16)*v
	for i,w in self.titles or {} do
		local mine=(i==2)==G.arts
		local a=if mine then G.title*said else 0
		w.gui.Visible=a>.004
		if w.a~=a then w.a=a;for _,g in w.gui:GetChildren() do (g::any).ImageTransparency=1-a end end
	end
	local head=said*G.title
	self.titleWord.TextTransparency=1-head;self.who.TextTransparency=1-head;self.points.TextTransparency=1-head;self.pointsSign.ImageTransparency=1-head
	local way=ease(t,.2,.2)*v
	self.disc.ImageTransparency=1-way;self.chevron.ImageTransparency=1-way
	for i,w in self.ways do local a=if i==1 then way else way*G.title;w.word.TextTransparency=1-a;w.line.ImageTransparency=1-.6*a;w.key.cap.BackgroundTransparency=1-a;w.key.text.TextTransparency=1-a end
	-- the scrolls
	if self:hang(t,dt,swung) then moving=true end
	-- his arts
	if self:spread(dt) then moving=true end
	-- the leaf
	local S=if L.phone then Sheet.PHONE else Sheet.WIDE
	local q=self.leafNow
	if q then
		local at=table.clone(S[q.mode].at)
		-- (a long list under a finger: taller, and higher on the screen if it must)
		local more=Sheet.taller(S[q.mode],q.lines and #q.lines or 0,L.u,L.hand=="touch")
		at[4]+=more
		local low=(L.view.Y-self.midY)/L.u-(if L.phone then 10 else 34)
		if more>0 then at[2]=math.max(math.min(at[2],low-at[4]),((if L.phone then L.px(50) else 84)-self.midY)/L.u) end
		local lf=self.leaf
		-- (a phone: it opens wider for a long list, and leaves its place to the arts)
		if not lf.x or lf.phone~=L.phone then lf.x,lf.y,lf.w,lf.h={x=at[1],v=0},{x=at[2],v=0},{x=at[3],v=0},{x=at[4],v=0};lf.phone=L.phone end
		for i,k in {"x","y","w","h"} do if K.spring(lf[k],at[i],if self.still then 0 else .2,dt) then moving=true end end
		local come=ease(t,.10,.22)
		local x=L.right(lf.x.x)+(1-come)*L.px(40)
		self.leafX=x
		self.sheet:lay({u=L.u,phone=L.phone,hand=L.hand,x=x,y=L.px(lf.y.x)+self.midY,w=L.px(lf.w.x),h=L.px(lf.h.x)})
		if self.sheet:step(math.min(now-(self.told_ or 0),if t<.4 then math.max(0,t-.12) else 99),dt,come*v) then moving=true end
	end
	self.rested=not moving
end
function D:headSeal():string return math.floor(self.points.TextBounds.X).."|"..tostring(self.named).."|"..self.pick.."|"..self.wall.free.."|"..self.arts.free.."|"..(self.kit or "").."|"..(self.leafNow and self.leafNow.mode or "") end
-- The seven, from their thread.
function D:hang(t:number,dt:number,swung:number?):boolean
	local L=self.L
	local M,u,px=L.M,L.u,L.px
	local R=if L.phone then P.ROLL.phone else P.ROLL.wide
	local still=self.still
	local moving=false
	local v=self.v
	-- (phone) three at a time; the one with a long list alone, beside it
	local lone=L.phone and self.leafNow~=nil and self.leafNow.mode=="style" and self.face=="scrolls"
	if K.spring(self.alone,if lone then 1 else 0,if still then 0 else .2,dt) then moving=true end
	if L.phone then
		if K.spring(self.slide,D.window(self.pick),if still then 0 else .24,dt) then moving=true end
	end
	local drag=if self.held then self.held.moved/px(M.step) else 0
	if self.held and L.phone then self.dragged=drag elseif self.dragged then self.dragged*=math.exp(-dt*16);if math.abs(self.dragged)<.004 then self.dragged=nil else moving=true end end
	local pull=self.dragged or 0
	local alone=self.alone.x
	for i,r in self.rolls do
		local g=D.gesture(self.turnS,if L.phone then math.clamp(i-math.floor(self.slide.x+.5),1,3) else i)
		local sel=i==self.pick
		if K.spring(r.sel,if sel then 1 else 0,if still then 0 else D.TIME.choose,dt) then moving=true end
		if K.spring(r.over,if r.hot and not sel then 1 else 0,D.TIME.choose,dt) then moving=true end
		local s=r.sel.x
		local open=ease(t,.06+(if L.phone then .04*math.max(0,i-1-self.slide.x) else (i-1)*D.TIME.apart),D.TIME.open)
		local rod=clamp((t-.02-(i-1)*.02)/.10)
		if swung then open=if swung<D.TIME.swap then 1-swung/D.TIME.swap else ease(swung,D.TIME.swap+(i-1)*D.TIME.apart,D.TIME.open) end
		open=math.min(open,g.open)
		local x,y,w,h,a
		if L.phone then
			local p=i-1-self.slide.x+pull
			x=px(M.first+M.step*p+M.look[1]*s);y=px(M.tops[1]+M.look[2]*s)
			w,h=mix(R.w,R.big[1],s),mix(R.h,R.big[2],s)
			a=clamp(1-math.max(-p,p-2)/.6)
			if sel then local q=M.alone;x=mix(x,px(q[1]),alone);y=mix(y,px(q[2]),alone);w=mix(w,q[3],alone);h=mix(h,q[4],alone);a=math.max(a,alone) else a*=1-alone end
		else
			x=px(M.first+M.step*(i-1)+M.look[1]*s)+self.midX+self.gap*(i-1);y=px(M.tops[(i-1)%2+1]+M.look[2]*s-5*r.over.x)+self.midY
			w,h=mix(R.w,R.big[1],s),mix(R.h,R.big[2],s)
			a=1
		end
		r:open(open);r:lay(u,R,w,h);r:at(x,y,mix(D.LEAN[1],D.LEAN[2],s))
		r.box.ZIndex=if sel then 5 else 3
		r:see(a*g.rod*rod*v,s)
		r.button.Visible=a>.5 and self.face=="scrolls"
	end
	-- the thread
	local th=ease(t,.02,.24)*v*(1-ease(self.turnS,.20,.12))
	for _,q in self.threads do q.ImageTransparency=1-th end
	-- (phone) the rest of them is under his finger
	self.hint.Visible=L.phone
	if L.phone then
		local h=M.swipe[if lone then 2 else 1]
		put(self.hint,px(h[1]),px(h[2]),size(h[3],u),if lone then "Swipe" else "Swipe for the four others")
		self.hint.TextTransparency=1-ease(t,.3,.2)*v*(1-clamp(self.turnS/.12))
	end
	return moving
end
-- The natures on their thread, the slips under it.
function D:spread(dt:number):boolean
	local L=self.L
	local M,u,px=L.M,L.u,L.px
	local on=self.turnS>0
	local moving=false
	local g=D.gesture(self.turnS,1)
	local sp=M.span
	self.span.Visible=on
	if on then
		local w=px(sp[2]-sp[1])*(.3+.7*g.thread)
		self.span.Position=UDim2.fromOffset(px((sp[1]+sp[2])/2)-w/2+self.artX,px(sp[3]-sp[4]/2)+self.midY);self.span.Size=UDim2.fromOffset(w,math.max(3,px(sp[4])));self.span.ImageTransparency=1-g.thread*self.v
	end
	local N=if L.phone then P.NATURE.phone else P.NATURE.wide
	for i,n in self.natures do
		local q=self.arts.natures[i]
		local eyed=self.art[1]==0 and self.art[2]==i
		if K.spring(n.grow,if q and q.status=="active" then 1 elseif eyed then .55 else 0,if self.still then 0 else D.TIME.choose,dt) then moving=true end
		if K.spring(n.eyed,if eyed then 1 else 0,if self.still then 0 else D.TIME.choose,dt) then moving=true end
		local k=D.gesture(self.turnS,i).nature
		if on then n:lay(u,N,M.natures[1]+(i-1)*M.natures[2]+self.artX/u,M.natures[3]+self.midY/u-(1-k)*26,n.grow.x+(if q and q.status=="active" then .12*n.eyed.x else 0),n.eyed.x) end
		n:see(if on then k*self.v else 0)
		n.button.Visible=self.face=="arts"
	end
	local Z=if L.phone then P.SLIP.phone else P.SLIP.wide
	for i,s in self.slips do
		local eyed=self.art[1]==(i-1)//4+1 and self.art[2]==(i-1)%4+1
		if on then s:lay(u,Z,M.slips[1]+((i-1)%4)*M.slips[3]+self.artX/u,M.slips[2]+((i-1)//4)*M.slips[4]+self.midY/u-(1-g.slip)*34,P.LEAN[(i-1)%4+1]) end
		s.look=s.look or {x=0,v=0}
		if K.spring(s.look,if eyed then 1 else 0,if self.still then 0 else .24,dt) then moving=true end
		s:mark(s.look.x);s:see(if on then g.slip*self.v else 0)
		s.button.Visible=self.face=="arts"
	end
	return moving
end
return D
