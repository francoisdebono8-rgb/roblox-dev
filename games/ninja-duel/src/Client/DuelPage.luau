-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/duels*.svg, joueurs*, classement*) THE DUELS: one
-- page, a word for each way to fight. The night, the page's name cut in one blow, five words, the way back; what a word shows
-- is its own module:
--   Client/DuelWall     Ranked: his ladder, the names of a dojo hung on its wall
--   Client/DuelPeople   Players: who is online now, a head before a name
--   Client/DuelTables   Tables: who is first, by what is counted
--   Client/DuelEight    The eight: the same wall, where each of them stands (31/12)
--   (Tournament leads to its own page, Client/EntryInk: Client/DuelBoard opens it)
-- Client/DuelBoard holds this one: whoever asks the duels to open, close, refresh or turn speaks to it.
--   page:show(kits,tab), :hide(), :shown(), :refresh(kits), :notice(text), :turnTo(tab), :turn(step)
--   D.NEW                the words this page answers
-- A part: P.new(page) → {name, root, brush}, part:fill(kits), part:lay(L), part:step(t,dt), part:go(), part:second(),
-- part:move(x,y), part:leave(), part.button (what a pad starts on), part.other (what Q says).
-- It sends what that page sent. Presentation only.
-- (27/12) Another page of words is the same one with another `spec` (Client/MarketInk): its names, its title, its words, what
-- each shows; its own places (WIDE, PHONE) and its own ground (D:paper, D:spread, D:dawn).
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local D={}
D.__index=D

-- ------------------------------------------------------------------ the mock-ups' places
D.WIDE={w=1600,h=900,title={64,46,58},tabs={66,150,21,38,8,9},back={24,838,28,64,858,20},other={152.4,838,28,192.4,858,20},ridges={468,432}}
D.PHONE={w=844,h=390,title={76,12,26},tabs={214,32,15,24,6,6},disc={16,8,46},chevron={27,19,24},ridges={202.8,187.2}}
D.CUT={gap=.5/14,shift=1.15/14}
D.TABS={{id="ladder",name="Ranked"},{id="rivals",name="The eight"},{id="players",name="Players"},{id="cup",name="Tournament"},{id="ranks",name="Tables"}}
D.NEW={ladder="DuelWall",rivals="DuelEight",players="DuelPeople",ranks="DuelTables"}
D.SPEC={name="DuelPage",title="DUELS",tabs=D.TABS,new=D.NEW,first="ladder"}
D.RIDGES,D.BRUSH,D.PALE,D.DIM,D.GREY=Color3.fromHex("#5E79C4"),Color3.fromHex("#4A66B8"),Color3.fromHex("#C9D3F0"),Color3.fromHex("#9AA6CF"),Color3.fromHex("#26315C")
D.REST=.8 -- s
D.KEY=18  -- px: the smallest key, its letter is then 13

-- ------------------------------------------------------------------ pure
function D.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then D.PHONE else D.WIDE
	return M,math.min(x/M.w,y/M.h)
end
function D.ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- A line cut in rows of at most `n` letters, at its sentences first, else at its words.
function D.rows(text:string,n:number):{string}
	if (utf8.len(text) or #text)<=n then return {text} end
	local out={}
	-- (« … » is three bytes: one plain sign while it is cut)
	for part in string.gmatch((string.gsub(text,"…","\1")),"%s*([^%.!%?\1]+[%.!%?\1]*)") do
		local row=""
		for w in string.gmatch(part,"%S+") do
			local both=if row=="" then w else row.." "..w
			if (utf8.len(both) or #both)>n and row~="" then table.insert(out,row);row=w else row=both end
		end
		if row~="" then
			-- (a short sentence joins the one before it when there is room)
			local last=out[#out]
			if last and (utf8.len(last.." "..row) or 99)<=n then out[#out]=last.." "..row else table.insert(out,row) end
		end
	end
	for i,row in out do out[i]=(string.gsub(row,"\1","…")) end
	return out
end

-- Where each word starts: the drawing's own step (its letters', `letter` each, and `gap`), never closer than 8 to the one
-- before; on a small screen the gaps give until the last word ends before `finish`.
-- `least`: what is kept between two of them when there is room for it.
function D.steps(x:number,wide:{number},letter:number,gap:number,finish:number,tabs:any?,least:number?):{number}
	local words=tabs or D.TABS
	return D.stepsOf(x,wide,function(i,w) return math.max(#words[i].name*letter+gap,w+(least or 0)) end,finish)
end
-- (the same for any row of words: `drawn`, the drawing's own step after the i-th)
function D.stepsOf(x:number,wide:{number},drawn:(number,number)->number,finish:number):{number}
	local function lay(step)
		local out,at={},x
		for i,w in wide do out[i]=at;at+=math.max(step(i,w),w+8) end
		return out,out[#wide]+wide[#wide]-finish
	end
	local out,over=lay(drawn)
	if over>0 then
		local whole=0;for _,w in wide do whole+=w end
		local even=math.max(8,(finish-x-whole)/(#wide-1))
		out=lay(function(_,w) return w+even end)
	end
	return out
end

-- What is pressed for each word: {[0]=from, .., [n]=to}, a word between two of them. As far as the middle of what separates two;
-- one too short for a thumb takes more of it, what its neighbour can spare, never its letters.
function D.shares(at:{number},wide:{number},least:number):{[number]:number}
	local n=#wide
	local cut={[0]=at[1]-12,[n]=at[n]+wide[n]+12}
	for i=1,n-1 do cut[i]=(at[i]+wide[i]+at[i+1])/2 end
	-- (nobody stands before the first, nor after the last: they go up to twice as far)
	local function out(i:number,by:number)
		if i==1 then cut[0]-=math.clamp(by,0,cut[0]-at[1]+24) elseif i==n then cut[n]+=math.clamp(by,0,at[n]+wide[n]+24-cut[n]) end
	end
	for _,i in {1,n} do out(i,least-(cut[i]-cut[i-1])) end
	for i=1,n do for _,s in {-1,1} do
		local j=i+s
		if j<1 or j>n then continue end
		local e=if s<0 then i-1 else i
		local room=if s<0 then cut[e]-at[j]-wide[j]-1 else at[j]-1-cut[e]
		local want=math.clamp(least-(cut[i]-cut[i-1]),0,math.max(0,room))
		out(j,least+want-(cut[j]-cut[j-1]))
		cut[e]+=s*math.clamp((cut[j]-cut[j-1])-least,0,want)
	end end
	return cut
end

-- ------------------------------------------------------------------ making
function D.new(gui,glass,actions,spec,class)
	spec=spec or D.SPEC
	local self=setmetatable({gui=gui,actions=actions or {},open=false,parts={},tab=nil,spec=spec,stay=1},class or D)
	local ground=K.make("Frame",glass or gui,{Name=spec.name.."Ground",BackgroundColor3=C.night,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=if glass then 50 else 59})
	self.ground=ground
	self:paper(ground)
	-- (every click stops here: none reaches the village behind)
	local root=K.make("TextButton",gui,{Name=spec.name,Text="",AutoButtonColor=false,Selectable=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,Active=true,ZIndex=60})
	self.root=root
	self.tabWords={}
	for i,q in spec.tabs do
		local w=F.words(root,21,"strong",D.DIM,{Name="Tab_"..q.id,Text=q.name,ZIndex=6})
		local b=self:press("Go_"..q.id,function() self:turnTo(q.id) end)
		self.tabWords[i]={id=q.id,word=w,button=b}
	end
	self.under=I.shape(root,"ligne",C.ivory,{Name="Under",ZIndex=6})
	self.backKey=F.key(root,C.ivory,C.ink);self.backWord=F.words(root,20,"half",C.ivory,{Text="Back",ZIndex=6})
	self.backDisc=I.draw(root,"disc",D.GREY,{Name="BackDisc",ZIndex=5});self.chevron=I.icon(root,"chevron",10,C.ivory,{ZIndex=6})
	self.backButton=self:press("Back",function() self:back() end)
	self.otherKey=F.key(root,C.ivory,C.ink);self.otherWord=F.words(root,20,"half",D.PALE,{Name="Other",Text="",ZIndex=6})
	self.otherButton=self:press("Second",function() self:second() end)
	UIS.InputBegan:Connect(function(input,processed) if self.open and K.free(self) then self:key(input.KeyCode,processed) end end)
	self.conn=RunService.RenderStepped:Connect(function(dt)
		if not self.open then return end
		local ok,err=pcall(self.step,self,math.min(dt,.05))
		if not ok and self.told~=err then self.told=err;warn("["..spec.name.."] "..tostring(err)) end
	end)
	return self
end
-- Its ground: the night, its dots, its ridges, a brush behind whoever is shown.
function D:paper(ground)
	self.dots=I.draw(ground,"band",C.ivory,{ImageTransparency=.92,ZIndex=1})
	self.ridges=I.draw(ground,"ridges",D.RIDGES,{ImageTransparency=.74,ZIndex=2})
	self.brush=I.draw(ground,"sp_duels",D.BRUSH,{ImageTransparency=.1,ZIndex=3})
end
-- Something to press over the page: nothing of it is seen.
function D:press(name:string,act,parent)
	local b=K.make("TextButton",parent or self.root,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=20})
	b.Activated:Connect(act)
	return b
end
function D:key(key,processed:boolean?)
	local part=self.part
	-- (a pad's B is heard by the board that holds this page: Client/DuelBoard)
	if key==Enum.KeyCode.Escape then self:back();return end
	if key==Enum.KeyCode.ButtonY then self:second();return end
	if processed then return end
	if key==Enum.KeyCode.Q then self:second()
	elseif (key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter) and part and part.go then part:go()
	elseif part and part.move then
		local x=if key==Enum.KeyCode.Left then -1 elseif key==Enum.KeyCode.Right then 1 else 0
		local y=if key==Enum.KeyCode.Up then -1 elseif key==Enum.KeyCode.Down then 1 else 0
		if x~=0 or y~=0 then part:move(x,y) end
	end
end
-- (what a part shows over its own page goes first: a friend's code, Client/DuelPeople)
function D:back()
	if self.part and self.part.back and self.part:back() then return end
	if self.actions.back then self.actions.back() end
end
function D:second() if self.part and self.part.other and self.part.second then self.part:second() end end
-- What is in his hand: a finger has no key to be told.
function D.hand():string
	local hand="keys"
	pcall(function() hand=require(script.Parent.Say).hand() end)
	return hand
end

-- ------------------------------------------------------------------ on, off
function D:shown():boolean return self.open end
function D:show(kits,tab:string?)
	self.kits=kits or self.kits
	self.open=true;K.turned(self,true)
	self.t0=os.clock();self.still=K.reduced()
	self.ground.Visible=true;self.root.Visible=true
	self:turnTo(tab or self.tab or self.spec.first,true)
	K.sound("open")
end
function D:hide()
	if not self.open then return end
	self.open=false;K.turned(self,false)
	self.ground.Visible=false;self.root.Visible=false
	if self.part then self.part:leave() end
	pcall(function() local GS=game:GetService("GuiService");if GS.SelectedObject and GS.SelectedObject:IsDescendantOf(self.root) then GS.SelectedObject=nil end end)
end
function D:turnTo(tab:string,fresh:boolean?)
	local name=self.spec.new[tab]
	if not name then if self.actions.before then self.actions.before(tab) end return end
	if self.tab==tab and self.part and not fresh then return end
	-- (several words can be the same part's: it turns to its own page)
	local part=self.parts[name]
	if self.part and self.part~=part then self.part:leave() end
	self.tab=tab
	if not part then part=require((script.Parent::any)[name]).new(self);self.parts[name]=part end
	self.part=part
	part.root.Visible=true
	-- (its own clock: what it shows comes when its word is pressed)
	self.t1=os.clock()
	part:fill(self.kits)
	if self.brush and part.brush then I.show(self.brush,part.brush[1]) end
	self.laid=nil
	if not fresh then K.sound("brush") end
	self:lay()
	self:focus()
end
-- The next word, or the one before (a pad's R1 and L1); one that leads to another page is passed over.
function D:turn(step:number)
	local at,tabs=1,self.spec.tabs
	for i,q in tabs do if q.id==self.tab then at=i end end
	for _=1,#tabs do at=(at-1+step)%#tabs+1;if self.spec.new[tabs[at].id] then break end end
	self:turnTo(tabs[at].id)
end
function D:refresh(kits)
	self.kits=kits or self.kits
	if self.open and self.part then self.part:fill(self.kits);self.laid=nil end
end
function D:notice(text:string) if self.open and self.part and self.part.notice then self.part:notice(text) end end
function D:focus()
	if D.hand()~="pad" then return end
	task.defer(function() pcall(function() if self.open and self.part then game:GetService("GuiService").SelectedObject=self.part.button end end) end)
end

-- ------------------------------------------------------------------ places
function D:seal():string
	local v=self.gui.AbsoluteSize
	return table.concat({math.floor(v.X),math.floor(v.Y),math.floor(self.ground.AbsoluteSize.X),math.floor(K.bar()),D.hand(),tostring(self.tab),math.floor(self.tabWords[1].word.TextBounds.X),math.floor(self.backWord.TextBounds.X),math.floor(self.otherWord.TextBounds.X)},"|")
end
function D:lay()
	local seal=self:seal()
	if self.laid==seal then return end
	local view=self.gui.AbsoluteSize
	local M,u=self.measures(view.X,view.Y)
	local phone=M==self.PHONE
	local hand=D.hand()
	local off=self.gui.AbsolutePosition-self.ground.AbsolutePosition
	local glass=self.ground.AbsoluteSize
	-- what the parts are laid with
	local L={M=M,u=u,phone=phone,view=view,off=off,glass=glass,hand=hand}
	function L.px(v) return v*u end
	function L.right(x) return view.X-(M.w-x)*u end
	function L.low(y) return view.Y-(M.h-y)*u end
	function L.size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	function L.put(t,x,baseline,z,words) if words then t.Text=words end;t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM) end
	self.L=L
	local px,size,put,low=L.px,L.size,L.put,L.low
	self:spread(L)
	-- its name, right of Roblox's own buttons, and its words with it
	local bar=K.bar()
	local push=if bar>0 and phone then math.max(0,bar+12-px(M.disc[1])) elseif bar>0 and px(M.title[2])<58 then math.max(0,bar+14-px(M.title[1])) else 0
	L.push=push
	if self.nameFor~=px(M.title[3]) then
		self.nameFor=px(M.title[3])
		if self.name then self.name.gui:Destroy() end
		self.name=I.word(self.root,self.nameFor,C.ivory,{Name="Title",ZIndex=6},D.CUT);self.name.set(self.spec.title,true)
	end
	self.name.gui.Position=UDim2.fromOffset(px(M.title[1])+push,px(M.title[2]))
	local T=M.tabs
	local ts=size(T[3])
	local wide={};for i,q in self.tabWords do q.word.TextSize=ts;wide[i]=q.word.TextBounds.X end
	local finish=self:finish(L)
	local at=D.steps(px(T[1])+push,wide,px(T[3]*.56),px(T[4]),finish,self.spec.tabs,px(self.spec.least or 0))
	-- (no room left for its name between Roblox's own buttons and what stands at the right: the words take its place)
	self.unnamed=at[#at]+wide[#wide]>finish+1
	if self.unnamed then at=D.steps(px(M.title[1])+push,wide,px(T[3]*.56),px(T[4]),finish,self.spec.tabs,px(self.spec.least or 0)) end
	local cut=D.shares(at,wide,K.LEAST.touch)
	for i,q in self.tabWords do
		local on=q.id==self.tab
		put(q.word,at[i],px(T[2]),ts);q.word.TextColor3=if on then C.ivory else D.DIM
		local tall=math.max(px(44),K.LEAST.touch)
		local from,to=cut[i-1],cut[i]
		q.button.Position=UDim2.fromOffset(from,px(T[2])-ts*.4-tall/2);q.button.Size=UDim2.fromOffset(to-from,tall)
		if on then self.under.Position=UDim2.fromOffset(at[i]-px(3),px(T[2]+T[6]));self.under.Size=UDim2.fromOffset(px((utf8.len(self.spec.tabs[i].name) or 1)*T[3]*.56+8),px(T[5])) end
	end
	-- the ways out: a key and a word; under a finger, a disc
	local finger=hand=="touch"
	self.backDisc.Visible=phone;self.chevron.Visible=phone
	self.backKey.cap.Visible=not phone and not finger;self.backWord.Visible=not phone
	if phone then
		local q,c=M.disc,M.chevron
		self.backDisc.Position=UDim2.fromOffset(px(q[1])+push,px(q[2]));self.backDisc.Size=UDim2.fromOffset(px(q[3]),px(q[3]))
		self.chevron.Position=UDim2.fromOffset(px(c[1])+push,px(c[2]));self.chevron.Size=UDim2.fromOffset(px(c[3]),px(c[3]))
		local k=math.max(px(q[3]),48);self.backButton.Size=UDim2.fromOffset(k,k);self.backButton.Position=UDim2.fromOffset(px(q[1]+q[3]/2)+push-k/2,math.max(0,px(q[2]+q[3]/2)-k/2))
	end
	local function way(k,word,b,B,letter,after)
		local keyed=k.cap.Visible
		local x=math.max(px(B[1]),after or 0)
		-- (never so small that its letter is not read)
		if keyed then k.z=math.max(px(B[3]),D.KEY);k.for_=nil;F.write(k,letter);k.cap.Position=UDim2.fromOffset(x,low(B[2]+B[3]/2)-k.z/2) end
		local tx=if keyed then x+k.cap.Size.X.Offset+px(B[4]-B[1]-B[3]) else x+px(B[4]-B[1])
		put(word,tx,low(B[5]),size(B[6]))
		local tall=math.max(px(48),48)
		b.Size=UDim2.fromOffset(math.max(word.TextBounds.X+tx-x+px(20),48),tall);b.Position=UDim2.fromOffset(x-px(8),low(B[2]+B[3]/2)-tall/2)
		return tx+word.TextBounds.X
	end
	local at=0
	if not phone then at=way(self.backKey,self.backWord,self.backButton,M.back,if hand=="pad" then Controls.face("B") else Controls.cap("B")) end
	local says=self.part.other
	self.otherWord.Text=says or ""
	self.otherWord.Visible=says~=nil and not phone;self.otherButton.Visible=self.otherWord.Visible;self.otherKey.cap.Visible=self.otherWord.Visible and not finger
	if self.otherWord.Visible and not phone then
		-- (after the first, never on it: a small window's words are larger than its drawing's)
		way(self.otherKey,self.otherWord,self.otherButton,M.other,if hand=="pad" then Controls.face("Y") else Controls.cap(self.spec.second or "Q"),if M.other[1]>M.back[1] then at+math.max(px(24),20) else nil)
	end
	self.part:lay(L)
	self.laid=self:seal()
end

-- Its ridges at the foot, its dots at the head, its brush behind whoever is shown.
function D:spread(L)
	local M,px,off=L.M,L.px,L.off
	I.band(self.dots,L.phone,L.u,L.glass.X)
	local g=M.ridges;self.ridges.Size=UDim2.fromOffset(L.glass.X,px(g[2]));self.ridges.Position=UDim2.fromOffset(0,off.Y+L.low(g[1]))
	local b=self.part.brush
	local z=b[4]*M.h
	self.brush.Size=UDim2.fromOffset(px(z),px(z))
	self.brush.Position=UDim2.fromOffset(off.X+(if b[2]>=0 then L.right(b[2]*M.w) else px(b[2]*M.w)),off.Y+px((if L.phone and b[5] then b[5] else b[3])*M.h))
end
-- Where its words must end (px).
function D:finish(L):number return L.view.X-L.px(24) end

-- ------------------------------------------------------------------ what moves
-- Its ground, as the page comes (`t`) and as a word is turned to (`t1`), s.
function D:dawn(t:number,t1:number)
	local ease=D.ease
	self.ground.BackgroundTransparency=1-ease(t,0,.16)
	self.dots.ImageTransparency=1-.08*ease(t,.1,.3);self.ridges.ImageTransparency=1-.26*ease(t,.04,.3)
	self.brush.ImageTransparency=1-.9*ease(t1,.06,.28)
end
function D:step(dt:number)
	self:lay()
	local now=os.clock()
	local t=if self.still then 99 else now-self.t0
	local t1=if self.still then 99 else now-self.t1
	local ease=D.ease
	-- (all of it has come: only what this word shows goes on)
	-- (`stay`: a part can ask the page's own words to go, for something it shows alone)
	local stay=self.stay
	if t>D.REST and t1>D.REST and self.rested==self.laid and self.stood==stay then self.part:step(t1,dt) return end
	if t>D.REST and t1>D.REST then self.rested=self.laid else self.rested=nil end
	self.stood=stay
	self:dawn(t,t1)
	self.name.gui.Visible=t>.08 and stay>.5 and not self.unnamed
	for i,q in self.tabWords do q.word.TextTransparency=1-ease(t,.10+i*.03,.18)*stay end
	self.under.ImageTransparency=1-ease(t1,.10,.18)*stay
	local way=1-ease(t,.2,.2)*stay
	self.backWord.TextTransparency=way;self.otherWord.TextTransparency=way;self.backDisc.ImageTransparency=way;self.chevron.ImageTransparency=way
	for _,k in {self.backKey,self.otherKey} do k.cap.BackgroundTransparency=way;k.text.TextTransparency=way end
	self.part:step(t1,dt)
end
return D
