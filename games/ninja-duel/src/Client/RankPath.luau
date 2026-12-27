-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/progression*.svg and mesures.json) His path
-- from the academy to the top, the page the duels open on when the DESIGN's screens are on (PageKit.enabled). His rank and
-- what is missing to the next one, how many wins that is, what waits for him there; the six plates along the way, the one
-- he wears with his own head over it, La Porte at the end. One thing to do: fight who is next for him on the ladder.
-- « Other duels » opens the page it was before (Client/DuelBoard: the ladder, the eight, the players, the tournament, the
-- tables), which holds this one: whoever asks the duels' page to open, close or refresh speaks to both.
-- It sends what that page sent. Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Ranked=require(Shared.Ranked)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Plate=require(script.Parent.RankPlate)
local C=I.C
local R={}
R.__index=R

-- ------------------------------------------------------------------ the mock-ups' places
-- (what is on the left from the left and the top, the way from the middle, the rest from the right)
R.WIDE={w=1600,h=900,way={{110,742},{330,718},{570,632},{810,624},{1010,528},{1200,462}},thick={7.2,8.8},plate={78,104},under={62,19},
	head={272,237,-14},title={64,54,92},line={62,162,14},need={66,216,30},wins={66,250,19},wait={64,320,19},
	item={64,340,46,32,48,24,20},ridges={-32,324,1680,594},brush={1006.4,-11.2,588},gate={1051.2,11.2,504},
	go={1262,800,300,64,1398,841,22},stake={1398,784,17},back={24,840,28,64,860,20},other={134,840,28,174,860,20},dots={755,604}}
R.PHONE={w=844,h=390,way={{64,322},{196,312},{330,272},{462,262},{576,214},{684,176}},thick={4.3,5.6},plate={46.8,62.4},under={32,13},
	head={134.8,117.5,-9},title={76,18,40},need={78,84,16},wins={78,102,13},
	item={322,24,26,18,28,14,13},ridges={-16.9,140.4,886.2,257.4},brush={579,-5,262.5},gate={599,5,225},
	go={636,326,194,48,724,356,15},stake={818,316,13},chevron={42,26,22},other={34,379,0,34,379,13},dots={398,318}}
R.TODO,R.DONE,R.FAR=Color3.fromHex("#42507F"),C.ivory,Color3.fromHex("#9AA6CF")
R.PALE=Color3.fromHex("#C9D3F0")
R.CUT_OFF=Color3.fromHex("#8C99C8") -- La Porte on a plate he has not
R.RIDGES=Color3.fromHex("#6F8BD2")
R.BRUSH=Color3.fromHex("#4A66B8")

-- ------------------------------------------------------------------ pure
function R.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then R.PHONE else R.WIDE
	return M,math.min(x/M.w,y/M.h)
end
local COUNT={"One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten"}
-- How many wins over someone of his rank the next one asks (none past what is worth counting).
function R.winsTo(rating:number,goal:number,games:number?):number?
	local r,n=rating,0
	while r<goal and n<30 do r=Ranked.after(r,r,true,(games or 0)+n);n+=1 end
	return if n<30 then n else nil
end
-- What the page says: {index, name, need, wins, waits, share}. `v`: Ranked.view.
function R.read(v,phone:boolean?):any
	v=if type(v)=="table" and v.rank then v else Ranked.view(nil)
	local at=v.rank.index
	local here,after=Ranked.Ranks[at],Ranked.Ranks[at+1]
	local out={index=at,name=here.name,rating=v.rating or 0,waits={}}
	if not after then
		out.need="The highest rank there is";out.wins=out.rating.." points";out.share=0
		table.insert(out.waits,{"trophy",Plate.name(here.emblem)});table.insert(out.waits,{"players",here.win.." Ryō a win"})
		return out
	end
	out.next=after.name
	out.need=math.max(1,after.from-out.rating).." more to "..F.named(after.name)
	-- (the first rank is counted from where everybody starts, not from zero)
	local from=if at==1 then Ranked.START else here.from
	out.share=math.clamp((out.rating-from)/(after.from-from),0,1)
	local n=R.winsTo(out.rating,after.from,v.games)
	out.wins=if n then (COUNT[n] or tostring(n))..(if n==1 then " win" else " wins")..", if they are your rank" else ""
	table.insert(out.waits,{"trophy",Plate.name(after.emblem)})
	-- (its purse is paid once: Shared/Ranked.purse)
	if (v.peak or 0)<after.from and after.ryo>0 then table.insert(out.waits,{"shop",after.ryo.." Ryō"}) end
	table.insert(out.waits,{"players",after.win.." Ryō a win"..(if phone then "" else ", not "..here.win)})
	return out
end
-- Who is next for him: {id, name, stake} or nil while the ladder is not there; why him (Shared/Rivals.next), what the fight moves.
R.WHY={revenge="You lost to them last time. ",climb="Just above you. ",hold="Right behind you. "}
function R.next(ladder):any
	if type(ladder)~="table" then return nil end
	for _,r in ladder.rows or {} do
		if r.id and r.id==ladder.next and r.can~=false then
			return {id=r.id,name=F.named(r.name),stake=(R.WHY[ladder.why] or "").."+"..(r.win or 0).." or -"..math.abs(r.loss or 0)}
		end
	end
	return nil
end
-- The way through the plates, as a brush goes: `R.CUT` steps between two of them, on a curve through all.
R.CUT=5
function R.curve(at:{Vector2}):{Vector2}
	local out,n={},#at
	for i=1,n-1 do
		local a,b,c,d=at[i-1] or at[1]*2-at[2],at[i],at[i+1],at[i+2] or at[n]*2-at[n-1]
		for s=0,R.CUT-1 do
			local t=s/R.CUT
			table.insert(out,(b*2+(c-a)*t+(a*2-b*5+c*4-d)*(t*t)+(b*3-a-c*3+d)*(t*t*t))*.5)
		end
	end
	table.insert(out,at[n])
	return out
end
-- A piece of the way, from `a` to `b`: its middle, its length, its lean (degrees).
function R.piece(a:Vector2,b:Vector2):(Vector2,number,number)
	local d=b-a
	return (a+b)/2,d.Magnitude,math.deg(math.atan2(d.Y,d.X))
end

-- ------------------------------------------------------------------ making
function R.new(gui,glass,actions)
	local self=setmetatable({gui=gui,actions=actions or {},open=false},R)
	local ground=K.make("Frame",glass or gui,{Name="RankPathGround",BackgroundColor3=C.night,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if glass then 50 else 59})
	self.ground=ground
	self.dots=I.draw(ground,"dots",C.ivory,{ImageTransparency=.92,ZIndex=1})
	self.ridges=I.draw(ground,"ridges",R.RIDGES,{ImageTransparency=.6,ZIndex=2})
	self.brush=I.draw(ground,"sp_map",R.BRUSH,{ImageTransparency=.1,ZIndex=3})
	self.gate=I.draw(ground,"map",nil,{ZIndex=4})
	local root=K.make("Frame",gui,{Name="RankPath",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true,ZIndex=60})
	self.root=root
	-- (the way in short pieces, each in one ink or the other; `tip`: the end of what he has made)
	self.way={}
	for i=1,(#Ranked.Ranks-1)*R.CUT do self.way[i]=K.make("Frame",root,{Name="Way",BackgroundColor3=R.TODO,BorderSizePixel=0,ZIndex=1}) end
	self.tip=K.make("Frame",root,{Name="Tip",BackgroundColor3=R.DONE,BorderSizePixel=0,ZIndex=2,Visible=false})
	self.stops={}
	for i,r in Ranked.Ranks do
		self.stops[i]={plate=Plate.new(root,r.id,10,{ZIndex=3}),name=F.words(root,19,"strong",C.ivory,{Text=F.named(r.name),TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=5})}
	end
	self.head=K.make("Frame",root,{Name="Head",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,1),ZIndex=8})
	self.line=I.shape(root,"ligne",C.red,{ZIndex=5})
	self.need=F.words(root,30,"strong",C.ivory,{Name="Need",ZIndex=6});self.wins=F.words(root,19,"body",R.PALE,{Name="Wins",ZIndex=6})
	self.wait=F.words(root,19,"half",R.PALE,{Name="Wait",Text="Waiting for you there",ZIndex=6})
	self.items={};for i=1,3 do self.items[i]={sign=I.sign(root,"trophy",10,C.ivory,{ZIndex=6}),word=F.words(root,20,"half",C.ivory,{ZIndex=6})} end
	local function button(name,act) local b=K.make("TextButton",root,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=12});b.Activated:Connect(act);return b end
	self.go=I.shape(root,"trait",C.red,{ZIndex=9})
	self.goWord=F.words(root,22,"strong",Color3.new(1,1,1),{AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=10})
	self.stake=F.words(root,17,"half",R.PALE,{Name="Stake",ZIndex=6})
	self.button=button("Fight",function() self:challenge() end)
	self.backKey=F.key(root,C.ivory,C.ink);self.backWord=F.words(root,20,"half",C.ivory,{Text="Back",ZIndex=6});self.chevron=I.icon(root,"chevron",10,C.ivory,{ZIndex=6})
	self.backButton=button("Back",function() if self.actions.close then self.actions.close() end end)
	self.otherKey=F.key(root,C.ivory,C.ink);self.otherWord=F.words(root,20,"half",R.PALE,{Text="Other duels",ZIndex=6})
	self.otherButton=button("Other",function() self:others() end)
	UIS.InputBegan:Connect(function(input,processed)
		if not self.open or not K.free(self) then return end
		local key=input.KeyCode
		if key==Enum.KeyCode.ButtonY or (key==Enum.KeyCode.Q and not processed) then self:others()
		elseif key==Enum.KeyCode.Escape and self.actions.close then self.actions.close()
		-- (the DESIGN's rule for every page: Enter does what is on the red)
		elseif (key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter) and not processed then self:challenge() end
	end)
	self.conn=RunService.RenderStepped:Connect(function() if self.open then pcall(self.step,self) end end)
	return self
end
function R:others() if self.actions.others then self.actions.others() end end
function R:challenge() if self.rival and self.actions.fight then self.actions.fight(self.rival.id) end end

-- ------------------------------------------------------------------ on, off
function R:shown():boolean return self.open end
function R:show(kits)
	self.open=true;self.t0=os.clock();self.still=K.reduced();K.turned(self,true)
	self.ground.Visible=true;self.root.Visible=true
	self.said_=nil
	self:refresh(kits)
	self:focus()
	K.sound("open")
end
function R:hide()
	if not self.open then return end
	self.open=false;K.turned(self,false)
	self.ground.Visible=false;self.root.Visible=false
	if self.cam then pcall(function() self.cam:clear() end) end
end
-- What the server answers instead of a fight.
function R:notice(text:string) if self.open then self.said_=F.plain(text);self.stake.Text=self.said_ end end
function R:focus()
	pcall(function()
		if string.sub(UIS:GetLastInputType().Name,1,7)~="Gamepad" then return end
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=self.button end) end)
	end)
end
function R:refresh(kits)
	self.kits=kits
	if not self.open then return end
	self.laid=nil
	self:lay()
end

-- ------------------------------------------------------------------ places
function R:lay()
	local view=self.gui.AbsoluteSize
	local off=self.gui.AbsolutePosition-self.ground.AbsolutePosition
	local glass=self.ground.AbsoluteSize
	local pad=UIS.GamepadEnabled and string.sub(UIS:GetLastInputType().Name,1,7)=="Gamepad"
	local key=table.concat({math.floor(view.X),math.floor(view.Y),math.floor(off.X),math.floor(K.bar()),tostring(pad),math.floor(self.goWord.TextBounds.X),math.floor(self.backWord.TextBounds.X),math.floor(self.otherWord.TextBounds.X)}," ")
	if key==self.laid then return end
	self.laid=key;self.rested=nil
	local M,u=R.measures(view.X,view.Y)
	self.M,self.u=M,u
	local phone=M==R.PHONE
	local said=R.read(self.kits and self.kits.ranked,phone)
	self.said=said
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,if phone then K.LEAST.read else 14) end
	local function top(baseline,z) return baseline-z*F.BASE/F.EM end
	local function right(x) return view.X-px(M.w-x) end
	local function low(y) return view.Y-px(M.h-y) end
	local function put(t,x,y,z,text) if text then t.Text=text end;t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,top(y,z)) end
	-- (on a phone the way back stands beside Roblox's own buttons, and what is written with it)
	local bar=K.bar()
	local push=if bar>0 and phone then math.max(0,bar+12-px(M.chevron[1])) elseif bar>0 and px(M.title[2])<58 then math.max(0,bar+14-px(M.title[1])) else 0
	-- the ground
	-- (La Porte stands at the end of the way: on a tall window it comes down with it)
	local function ground(g,b) g.Size=UDim2.fromOffset(px(b[3]),px(b[3]));g.Position=UDim2.fromOffset(off.X+right(b[1]),off.Y+low(b[2])) end
	local d=M.dots;self.dots.Size=UDim2.fromOffset(px(d[1]),px(d[2]));self.dots.Position=UDim2.fromOffset(glass.X-px(d[1]),0)
	local g=M.ridges;self.ridges.Size=UDim2.fromOffset(glass.X*g[3]/M.w,px(g[4]));self.ridges.Position=UDim2.fromOffset(glass.X*g[1]/M.w,off.Y+low(g[2]))
	ground(self.brush,M.brush);ground(self.gate,M.gate)
	-- the way: it takes the width of the window
	local at={}
	for i,p in M.way do at[i]=Vector2.new(view.X*p[1]/M.w,low(p[2])) end
	self.at,self.line_=at,R.curve(at)
	self.goal=(said.index-1+said.share)*R.CUT
	self.gone=nil
	for i,s in self.stops do
		local has=i<=said.index
		s.z=px(M.plate[if i==said.index then 2 else 1])
		s.plate.size(s.z);s.plate.gui.Position=UDim2.fromOffset(at[i].X,at[i].Y)
		s.plate.rank(if has then Ranked.Ranks[i].id else nil);s.plate.layers[4].ImageColor3=if has then C.night else R.CUT_OFF
		s.name.TextColor3=if has then C.ivory else R.FAR
		put(s.name,at[i].X,at[i].Y+px(M.under[1])+(size(M.under[2])*.8-px(M.under[2])*.8),size(M.under[2]))
	end
	-- (the case is a little larger than the drawing's: the lens leaves room round a head; its chin comes where the
	-- drawing has it. At the first two plates it would touch what waits for him, written over them)
	local big=if not phone and said.index<3 then .84 else 1
	self.head.Size=UDim2.fromOffset(px(M.head[1]*big),px(M.head[2]*big));self.headAt=at[said.index]+Vector2.new(0,px(M.head[3]));self.head.Position=UDim2.fromOffset(self.headAt.X,self.headAt.Y)
	-- his rank
	if self.word then self.word.gui:Destroy() end
	self.word=I.word(self.root,px(M.title[3]),C.ivory,{Position=UDim2.fromOffset(px(M.title[1])+push,px(M.title[2])),ZIndex=6},{gap=.036,shift=.082});self.word.set(said.name,true)
	self.line.Visible=M.line~=nil
	if M.line then self.line.Position=UDim2.fromOffset(px(M.line[1])+push,px(M.line[2]));self.line.Size=UDim2.fromOffset(self.word.width+px(4),px(M.line[3])) end
	put(self.need,px(M.need[1])+push,px(M.need[2]),size(M.need[3]),said.need);put(self.wins,px(M.wins[1])+push,px(M.wins[2]),size(M.wins[3]),said.wins)
	self.wait.Visible=M.wait~=nil;self.wait.Text=if said.next then "Waiting for you there" else "Yours"
	if M.wait then put(self.wait,px(M.wait[1])+push,px(M.wait[2]),size(M.wait[3])) end
	local m=M.item
	-- (on a phone they stand beside his rank: past what is written under it, whatever its length)
	local ix=px(m[1])+push
	if phone then ix=math.max(ix,px(M.title[1])+push+self.word.width+px(16),px(M.need[1])+push+math.max(self.need.TextBounds.X,self.wins.TextBounds.X)+px(24)) end
	for i,q in self.items do
		local w=said.waits[i]
		q.sign.Visible=w~=nil;q.word.Visible=w~=nil
		if w then
			F.resign(q.sign,w[1])
			q.sign.Size=UDim2.fromOffset(px(m[4]),px(m[4]));q.sign.Position=UDim2.fromOffset(ix,px(m[2]+(i-1)*m[3]))
			put(q.word,ix+px(m[5]),px(m[2]+(i-1)*m[3]+m[6]),size(m[7]),w[2])
		end
	end
	-- the fight, and what it moves
	self.rival=R.next(self.kits and self.kits.ladder)
	local G=M.go
	local z=size(G[7])
	self.goWord.Text=if self.rival then "Fight "..self.rival.name else "The ladder is coming…";self.goWord.TextSize=z
	-- (the stroke grows to the left with the name: Client/FightEnd's own rule)
	local E=require(script.Parent.FightEnd)
	local w,x,mid=E.stroke(self.goWord.TextBounds.X,{right=right(G[1]+G[3]),w=px(G[3]),at=(G[5]-G[1])/G[3]})
	self.go.Size=UDim2.fromOffset(w,px(G[4]));self.go.Position=UDim2.fromOffset(x,low(G[2]))
	self.goWord.Size=UDim2.fromOffset(w,z);self.goWord.Position=UDim2.fromOffset(mid,top(low(G[6]),z))
	local tall=math.max(px(G[4]),48)
	self.button.Size=UDim2.fromOffset(w,tall);self.button.Position=UDim2.fromOffset(x,low(G[2])-(tall-px(G[4]))/2);self.button.Active=self.rival~=nil
	local S=M.stake
	self.stake.Text=self.said_ or (if self.rival then self.rival.stake else "")
	self.stake.AnchorPoint=Vector2.new(if phone then 1 else .5,0);self.stake.TextXAlignment=if phone then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
	put(self.stake,if phone then right(S[1]) else mid,low(S[2]),size(S[3]))
	-- the ways out: a key and a word; on a phone the arrow, and a word to press
	local function way(k,word,b,B,letter)
		local keyed=not phone
		k.cap.Visible=keyed
		local tx=px(B[4])
		if keyed then k.z=px(B[3]);k.for_=nil;k.cap.Position=UDim2.fromOffset(px(B[1]),low(B[2]));F.write(k,letter) end
		put(word,tx,low(B[5]),size(B[6]))
		local bw,bh=word.TextBounds.X+(tx-px(B[1]))+px(20),48
		b.Size=UDim2.fromOffset(math.max(bw,48),bh);b.Position=UDim2.fromOffset(px(B[1])-px(8),low(B[5])-px(B[6])*.35-bh/2)
	end
	self.backWord.Visible=not phone;self.chevron.Visible=phone
	if phone then
		local c=M.chevron
		self.chevron.Size=UDim2.fromOffset(px(c[3]),px(c[3]));self.chevron.Position=UDim2.fromOffset(px(c[1])+push,px(c[2]))
		self.backKey.cap.Visible=false
		self.backButton.Size=UDim2.fromOffset(48,48);self.backButton.Position=UDim2.fromOffset(px(c[1])+push+px(c[3]/2)-24,px(c[2]+c[3]/2)-24)
	else way(self.backKey,self.backWord,self.backButton,M.back,if pad then Controls.face("B") else Controls.cap("B")) end
	way(self.otherKey,self.otherWord,self.otherButton,M.other,if pad then Controls.face("Y") else Controls.cap("Q"))
end

-- ------------------------------------------------------------------ what moves
local function ease(t,from,long) local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
R.REST=1.3 -- everything has come
-- What he has made, `gone` pieces of it: drawn from the academy.
function R:walk(gone)
	if self.gone==gone then return end
	self.gone=gone
	local L,M,u=self.line_,self.M,self.u
	local full=math.floor(gone+1e-6)
	local function put(f,a,b,thick)
		local mid,long,lean=R.piece(a,b)
		-- (each a little longer than its piece: no gap on the outside of a bend)
		-- (its corner to the nearest pixel: a frame's place is cut to whole ones)
		local w,h=math.ceil(long+thick*.35),math.max(2,math.floor(thick+.5))
		f.Size=UDim2.fromOffset(w,h);f.Position=UDim2.fromOffset(math.floor(mid.X-w/2+.5),math.floor(mid.Y-h/2+.5));f.Rotation=lean
	end
	for i,f in self.way do
		local has=i<=full
		put(f,L[i],L[i+1],M.thick[if has then 2 else 1]*u);f.BackgroundColor3=if has then R.DONE else R.TODO
	end
	local part=gone-full
	self.tip.Visible=part>.02 and full<#self.way
	if self.tip.Visible then put(self.tip,L[full+1],L[full+1]:Lerp(L[full+2],part),M.thick[2]*u) end
end
function R:step()
	self:lay()
	local t=if self.still then 99 else os.clock()-self.t0
	if t>R.REST and self.rested then self:film() return end
	local u,said=self.u,self.said
	-- the ground, then the way he has made, drawn from the academy to where he stands; each plate as it is reached
	self.ground.BackgroundTransparency=1-ease(t,0,.16)
	self.ridges.ImageTransparency=1-.4*ease(t,.04,.3);self.brush.ImageTransparency=1-.9*ease(t,.10,.28);self.gate.ImageTransparency=1-ease(t,.14,.28);self.dots.ImageTransparency=1-.08*ease(t,.1,.3)
	self:walk(self.goal*ease(t,.18,.62))
	local way=1-ease(t,.08,.25)
	for _,f in self.way do f.BackgroundTransparency=way end
	for i,s in self.stops do
		-- (the ones he has as the way reaches them, the others with the ground)
		local from=if i<=said.index then .16+.62*(if self.goal>0 then 1-(1-math.min(1,(i-1)*R.CUT/self.goal))^(1/3) else 0) else .20+i*.03
		local k=ease(t,from,.2)
		s.plate.see(k);s.plate.size(s.z*(1+.35*(1-k)));s.name.TextTransparency=1-k
	end
	local come=ease(t,.62,.26)
	self.head.Position=UDim2.fromOffset(self.headAt.X,self.headAt.Y-(1-come)*30*u);self.head.Visible=come>.02
	self.word.gui.Visible=t>.10
	for _,q in {{self.need,.16},{self.wins,.20},{self.wait,.26},{self.stake,.40},{self.backWord,.2},{self.otherWord,.2},{self.goWord,.30}} do q[1].TextTransparency=1-ease(t,q[2],.2) end
	for _,k in {self.backKey,self.otherKey} do k.cap.BackgroundTransparency=1-ease(t,.2,.2);k.text.TextTransparency=k.cap.BackgroundTransparency end
	self.chevron.ImageTransparency=1-ease(t,.2,.2)
	self.line.ImageTransparency=1-ease(t,.14,.2);self.go.ImageTransparency=(1-ease(t,.30,.2))+(if self.rival then 0 else .45*ease(t,.30,.2))
	for i,q in self.items do local v=1-ease(t,.28+i*.06,.2);q.sign.ImageTransparency=v;q.word.TextTransparency=v end
	self.rested=t>R.REST
	self:film()
end
-- His own head, live, over the plate he wears (Client/FaceCam: the fight's). His hair stands over its case, up to where
-- the last line of what waits for him is written.
R.OVER=.35
function R:film()
	if self.cam==false then return end
	local model=Players.LocalPlayer and Players.LocalPlayer.Character
	if not model or not model:FindFirstChild("Head") then return end
	if not self.cam then
		local ok,cam=pcall(function() return require(script.Parent.FaceCam).new(self.head,{turn=-24,alone=true,over=R.OVER,sketch=function(mood) return I.picture("face_"..mood) end}) end)
		self.cam=ok and cam or false
		if not self.cam then return end
	end
	local now=os.clock()
	pcall(function() self.cam:watch(model,now);self.cam:express("smug",now);self.cam:step(now) end)
end
return R
