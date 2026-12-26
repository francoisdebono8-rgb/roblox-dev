-- (DEV 26/12, after the DESIGN's V7: docs/design/systeme/maquettes/a-integrer/victoire*.svg, defaite*.svg) The end of a
-- fight in the menu's language, behind the same switch (PageKit.enabled("fight")): one band across the screen, ivory when
-- he wins, night when he loses, the verdict cut by one blow, one sentence, what he gained, and him, his own body, fist up
-- or on one knee, one of our faces on it. Two things to do: again, or back.
-- Client/UI goes on writing the card before it, unseen: its rules stay the rules (what he earned, the ladder, a
-- tournament, a duel watched), this reads what it wrote. Its two buttons are the same ones, laid here: what they send and
-- the pad's cursor have not moved. F3 brings the card back.
-- What the game says and the mock-up has not stands under the gains: two lines at most, the most telling first.
-- Presentation only.
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Text=require(Shared.Text)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local E={}
E.__index=E

-- ------------------------------------------------------------------ the mock-ups' places
-- (x, y: from the top left; a word: its left, its baseline, its size; what is on the right keeps its place from the right)
E.WIDE={w=1600,h=900,tilt=-6.42,band={500,576.4},edge={10,8},won={96,400,150},lost={96,420,128},under={6,172.5,23},
	gains={120,664},lostGains={120,640},say=24,sign={26,34},word={46,52,26},gap=50,more={92,31,20},room=690,name=850,
	brush={760,10,900},him={1210,40,900},lostHim={1210,190,700},go={1240,793,310,70,1386,834,23,23},back={60,850,21},dots={818,88,831,575}}
E.PHONE={w=844,h=390,tilt=-5.4,band={207.5,262},won={64,160,70},lost={64,168,58},under={3,81.5,11.5},
	gains={70,286},lostGains={70,280},say=13.5,sign={12,19},word={25,27,14.5},gap=31,more={47,15.5,12},room=350,name=430,
	brush={410,-10,410},him={650,8,392},lostHim={650,76,310},go={640,332.4,184,49.7,727,361,15,14},back={64,380,13}}
E.NIGHT=Color3.fromHex("#10142A")
E.BRUSH={won={"sp_map",Color3.fromHex("#2E427E")},lost={"sp_dressing",Color3.fromHex("#3A4676")}}
E.CUT={gap=.044,shift=.129} -- the verdict's blow opens it wider than a title's (the mock-up: .62 and 1.8 of 14)
E.BLUR=14
E.CLOSE=.35 -- the other's life under which he was « that close »
E.FACE={won="joy",lost="tired"}
E.POSES={won={{"Win",.30},{"WinOn",.62}},lost={{"Kneel",.34},{"KneelOn",.90}}}
E.LENS={fov=18,turn=14} -- from the front, a little on his side
E.INK={.70,.42} -- the share of the stroke that is thick enough to write on, and its middle: past it the brush runs dry

-- ------------------------------------------------------------------ pure
function E.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then E.PHONE else E.WIDE
	return M,math.min(x/M.w,y/M.h)
end
function E.time(seconds:number?):string?
	if type(seconds)~="number" or seconds<1 then return nil end
	local s=math.floor(seconds+.5)
	return if s<60 then s.." s" else string.format("%d min %02d",s//60,s%60)
end
local COUNT={[0]="none","one","two","three","four","five"}
function E.rounds(mine:number,his:number):string
	local a,b=COUNT[mine] or tostring(mine),COUNT[his] or tostring(his)
	return Text.upper(string.sub(a,1,1))..string.sub(a,2).." round"..(if mine==1 then "" else "s").." to "..b
end
-- The one sentence. `left`: what the other has left of his life (0..1); `who`: his name, when « he » would not do.
function E.sentence(won:boolean,wins,toWin:number?,seconds:number?,left:number?,who:string?,phone:boolean?):string
	if won then
		local t=E.time(seconds)
		local r=if (toWin or 1)>1 and wins then E.rounds(wins.human or 0,wins.bot or 0) else nil
		if r and t then return r..", "..t end
		return r or (if t then "Over in "..t else "Clean")
	end
	local n=math.max(1,math.floor((left or 0)*100+.5))
	if (left or 0)<=0 then return "So close" end
	return (who or "He").." had "..n.."% left."..(if (left or 1)>E.CLOSE then "" elseif phone then " That close." else " You were that close.")
end
-- The old card shouts; what is a name keeps its capitals. (« THE FATED GENIUS », « RYŌ », « FASTER LOTUS »)
local function words(t) return require(script.Parent.PageMenu).words(t) end
local proper
local function names()
	if proper then return proper end
	proper={}
	local function add(name) if type(name)=="string" and #name>2 then local cap=Text.upper(name);if cap~=name then proper[cap]=name end end end
	pcall(function()
		local Kit=require(Shared.KitTexts)
		for _,id in require(Shared.BetaRoster) do add(words(Kit.name(id))) end
	end)
	pcall(function() for _,list in require(Shared.Ranked).Ranks do local n=list.name;proper[n]=string.sub(n,1,1)..string.lower(string.sub(n,2)) end end)
	proper["RYŌ"]="Ryō";proper["KONOHA"]="Konoha"
	return proper
end
local said={}
-- `more`: names this line may hold ({[in capitals]=as written}).
function E.plain(t:string?,more):string
	if type(t)~="string" or t=="" then return "" end
	if said[t] then return said[t] end
	local s=string.gsub(t,"<[^>]+>","")
	local out=F.line(s)
	-- each name back in its own letters (the longest first: « THE » alone is no name)
	local list={}
	for _,from in {names(),more or {}} do for cap,name in from do
		-- (some names are written in capitals everywhere: « PUSH-UPS »)
		if #cap>2 and string.find(s,cap,1,true) then table.insert(list,{cap,if name==cap then words(cap) else name}) end
	end end
	table.sort(list,function(a,b) return #a[1]>#b[1] end)
	for _,p in list do
		local from=1
		while true do
			local a,b=string.find(s,p[1],from,true)
			if not a then break end
			-- (F.line keeps each letter's length: the same place in both)
			out=string.sub(out,1,a-1)..p[2]..string.sub(out,b+1)
			from=b+1
		end
	end
	out=string.gsub(out,"  •  ",", ")
	said[t]=out
	return out
end
-- « +180 RYŌ » → « +180 »; « YOU TOOK HIS PURSE: +60 RYŌ » → « +60 » and what is said of it; « HE TOOK 20 RYŌ OFF YOU »
-- → « -20 ». No figure: nil and the sentence.
function E.purse(t:string?):(string?,string?)
	if type(t)~="string" or t=="" then return nil,nil end
	local n=string.match(t,"%+%d+ RYŌ")
	if n then
		local rest=string.gsub(string.gsub(t,":? ?%+%d+ RYŌ$",""),"^%s+","")
		return string.match(n,"%+%d+"),if rest~="" then rest else nil
	end
	n=string.match(t,"^HE TOOK (%d+) RYŌ")
	return if n then "-"..n else nil,t
end
-- What he gained: three at most, {sign, words}, from what the card before it wrote.
function E.gains(card):{any}
	local out={}
	local ryo=E.purse(card.ryo)
	if ryo then table.insert(out,{"shop",ryo}) end
	if card.delta and card.delta~=0 then table.insert(out,{"trophy",(if card.delta>0 then "+" else "")..card.delta}) end
	if card.level then table.insert(out,{"techniques","Level "..card.level}) elseif card.xp and card.xp>0 then table.insert(out,{"techniques","+"..card.xp.." XP"}) end
	if (card.best or 0)>=3 and #out<3 then table.insert(out,{"strike","Best combo "..card.best}) end
	while #out>3 do table.remove(out) end
	return out
end
-- (pure) What a gain reads while the card's figures roll: the Ryō as they fall, the level he had until the new one comes.
function E.rolled(gain,ryo:string?,kit:string?):string?
	if gain[1]=="shop" then return string.match(ryo or "","^%+%d+ RYŌ$") and string.match(ryo or "","^%+%d+") or nil end
	if gain[1]=="techniques" and string.find(gain[2],"^Level") then
		local n=string.match(kit or "","LEVEL (%d+)")
		return n and "Level "..n or nil
	end
	return nil
end
-- What stands under them, the most telling first (the page keeps the first two that fit).
function E.more(card):{string}
	local out={}
	local function add(t) if type(t)=="string" and t~="" and #out<6 then local s=E.plain(t,card.names);if not table.find(out,s) then table.insert(out,s) end end end
	local _,of=E.purse(card.ryo)
	add(of) -- (« HE GOT AWAY AGAIN, WITH YOUR RYŌ »)
	if card.first then add("First win of the day: Ryō ×"..card.first) end
	for _,l in card.lines or {} do if string.find(l,"EARNED",1,true) or string.find(l,"CHALLENGE WON",1,true) then add(l) end end
	if card.said then add(card.said) end
	if card.rank then add(card.rank) end
	for _,l in card.lines or {} do if string.find(l,"YOU CAN",1,true) then add(l) end end
	for _,l in card.lines or {} do add(l) end
	return out
end
-- The two buttons: what they say of what the old ones said.
local AGAIN={["REMATCH  •  OPPONENT IS READY"]={"Fight again, they're in","Revenge, they're in"},["WAITING FOR OPPONENT…"]="Waiting for them…",["OPPONENT LEFT"]="They left",
	["TRY AGAIN"]="Try again",["CONTINUE  •  THE BRACKET"]="On to the bracket",["REVENGE"]="Take your revenge",["REMATCH"]={"Fight again","Take your revenge"}}
function E.again(old:string?,won:boolean,named):string
	local t=AGAIN[if old==nil or old=="" then "REMATCH" else old]
	if type(t)=="table" then return t[if won then 1 else 2] end
	return t or E.plain(old,named)
end
function E.leave(old:string?):string return if old=="BACK TO KONOHA" or old==nil then "Back to the village" elseif old=="RETURN TO THE ROSTER" then "Back to the fighters" else E.plain(old) end

-- (pure) Where the lens stands so that a body of that size, its middle there, is whole in a square picture.
function E.lens(mid:Vector3,size:Vector3):CFrame
	local tan=math.tan(math.rad(E.LENS.fov)/2)
	local d=math.max(size.X,size.Y)/2/tan+math.max(size.X,size.Z)/2
	local turn=math.rad(E.LENS.turn)
	return CFrame.lookAt(mid+Vector3.new(-math.sin(turn),.03,-math.cos(turn)).Unit*d,mid)
end
-- (pure) The stroke under a word `long`: how wide, its left, the word's middle. `G`: {right, w, at}.
function E.stroke(long:number,G):(number,number,number)
	if long<=G.w*E.INK[1]+1 then return G.w,G.right-G.w,G.right-G.w+G.w*G.at end
	local w=long/E.INK[1]
	return w,G.right-w,G.right-w+w*E.INK[2]
end

-- ------------------------------------------------------------------ making
local function set(g,p,v) if g[p]~=v then g[p]=v end end
local function tilted(parent,name) return K.make("Frame",parent,{Name=name,BackgroundTransparency=1,Size=UDim2.fromOffset(0,0)}) end
function E.new(ui)
	local self=setmetatable({ui=ui,on=false,shownAt=nil,best=0,seen={}},E)
	local root=K.make("Frame",ui.result,{Name="FightEnd",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ClipsDescendants=true,ZIndex=2})
	self.root=root
	local band=K.make("Frame",root,{Name="Band",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=1})
	self.band=band
	self.edges={}
	for i=1,2 do self.edges[i]=K.make("Frame",root,{Name="Edge",BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=2}) end
	self.dots=I.draw(root,"dots",C.night,{ImageTransparency=.88,ZIndex=2,ScaleType=Enum.ScaleType.Stretch})
	self.brush=I.draw(root,"sp_map",E.BRUSH.won[2],{ImageTransparency=.05,ZIndex=3})
	self.him=K.make("Frame",root,{Name="Him",BackgroundTransparency=1,ZIndex=4})
	self.verdict=tilted(root,"Verdict");self.verdict.ZIndex=5
	self.under=I.shape(self.verdict,"ligne",C.red,{ZIndex=5})
	self.earned=tilted(root,"Gains");self.earned.ZIndex=5
	self.say=F.words(self.earned,24,"half",C.night,{Name="Say",AnchorPoint=Vector2.new(0,0),ZIndex=5})
	self.items={}
	for i=1,3 do self.items[i]={sign=I.sign(self.earned,"shop",10,C.night,{ZIndex=5}),word=F.words(self.earned,26,"strong",C.night,{ZIndex=5})} end
	self.extra={};for i=1,2 do self.extra[i]=F.words(self.earned,20,"body",C.night,{ZIndex=5}) end
	-- what he does next: the stroke, and the way back
	self.go=I.shape(root,"trait",C.red,{ZIndex=6})
	self.goWord=F.words(root,23,"strong",Color3.new(1,1,1),{AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=7})
	self.back=F.words(root,21,"half",C.night,{ZIndex=7});self.backHalo=F.halo(self.back,2,C.night);self.backHalo.Enabled=false
	-- the fight behind goes soft, and grey when it is lost
	self.blur=K.make("BlurEffect",Lighting,{Name="NinjaEndBlur",Size=E.BLUR,Enabled=false})
	self.grey=K.make("ColorCorrectionEffect",Lighting,{Name="NinjaEndGrey",Saturation=-1,Enabled=false})
	self.conn=RunService.RenderStepped:Connect(function(dt) if self.on then pcall(self.step,self,math.min(dt,.05)) end end)
	return self
end

-- ------------------------------------------------------------------ on, off
local function put(old,g,k,v) old[g]=old[g] or {};if old[g][k]==nil then old[g][k]=g[k] end;g[k]=v end
function E:turn(on:boolean)
	if on==self.on then return end
	self.on=on
	local ui=self.ui
	self.root.Visible=on
	if on then
		local old={};self.old=old
		put(old,ui.resultBox,"Visible",false)
		put(old,ui.result,"BackgroundTransparency",1)
		for _,b in {ui.rematchButton,ui.rosterButton} do
			put(old,b,"Parent",self.root);put(old,b,"BackgroundTransparency",1);put(old,b,"TextTransparency",1)
			put(old,b,"Position",b.Position);put(old,b,"Size",b.Size);put(old,b,"ZIndex",8)
			for _,c in b:GetChildren() do if c:IsA("UIStroke") then put(old,c,"Enabled",false) elseif c:IsA("GuiObject") then put(old,c,"Visible",false) end end
		end
	else
		for g,kept in self.old or {} do for k,v in kept do if k~="Parent" then g[k]=v end end;if kept.Parent then g.Parent=kept.Parent end end
		self.old=nil
		self.blur.Enabled=false;self.grey.Enabled=false
		self:undress();self.shownAt=nil
	end
	self.placed=nil
end
-- (Client/UI sets its veil again when the window changes)
function E:veil() if self.on then self.ui.result.BackgroundTransparency=1 end end

-- ------------------------------------------------------------------ places
function E:place(view:Vector2,won:boolean)
	local key=table.concat({math.floor(view.X),math.floor(view.Y),tostring(won)}," ")
	if key==self.placed then return end
	self.placed=key
	local M,u=E.measures(view.X,view.Y)
	self.M,self.u=M,u
	local phone=M==E.PHONE
	local midX,midY=view.X/2,view.Y/2
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,if phone then 11 else 14) end
	local function left(x) return px(x) end
	local function right(x) return view.X-px(M.w-x) end
	local function down(y) return midY+px(y-M.h/2) end
	-- the band: across the whole window, however wide
	local long=math.sqrt(view.X^2+view.Y^2)*1.3
	self.band.Size=UDim2.fromOffset(long,px(M.band[2]));self.band.Position=UDim2.fromOffset(midX,down(M.band[1]));self.band.Rotation=M.tilt
	local a=math.rad(M.tilt)
	for i,e in self.edges do
		set(e,"Visible",M.edge~=nil)
		if M.edge then
			-- (straight up from the band's side, along its own up)
			local off=(M.band[2]/2+M.edge[1])*(if i==1 then -1 else 1)
			e.Size=UDim2.fromOffset(long,px(M.edge[2]));e.Rotation=M.tilt
			e.Position=UDim2.fromOffset(midX-math.sin(a)*px(off),down(M.band[1])+math.cos(a)*px(off))
		end
	end
	set(self.dots,"Visible",won and M.dots~=nil)
	if M.dots then self.dots.Size=UDim2.fromOffset(px(M.dots[3]),px(M.dots[4]));self.dots.Position=UDim2.fromOffset(right(M.dots[1]),down(M.dots[2])) end
	self.brush.Size=UDim2.fromOffset(px(M.brush[3]),px(M.brush[3]));self.brush.Position=UDim2.fromOffset(right(M.brush[1]),down(M.brush[2]))
	local h=if won then M.him else M.lostHim
	self.him.Size=UDim2.fromOffset(px(h[3]),px(h[3]));self.himAt=UDim2.fromOffset(right(h[1])-px(h[3]/2),down(h[2]));self.him.Position=self.himAt
	-- the verdict and what he gained turn about their first letter
	local v=if won then M.won else M.lost
	self.verdict.Position=UDim2.fromOffset(left(v[1]),down(v[2]));self.verdict.Rotation=M.tilt
	if self.title then self.title.gui:Destroy() end
	self.title=I.word(self.verdict,px(v[3]),if won then C.night else C.ivory,{ZIndex=6},E.CUT)
	self.titleSaid=nil
	local g=if won then M.gains else M.lostGains
	self.earned.Position=UDim2.fromOffset(left(g[1]),down(g[2]));self.earned.Rotation=M.tilt
	local function at(t,x,baseline,em) local z=size(em);t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(px(x),px(baseline)-z*F.BASE/F.EM) end
	at(self.say,0,0,M.say)
	for i,t in self.extra do at(t,0,M.more[1]+(i-1)*M.more[2],M.more[3]) end
	for _,q in self.items do q.sign.Size=UDim2.fromOffset(px(M.sign[2]),px(M.sign[2]));q.size=size(M.word[3]);q.pop=nil;q.word.TextSize=q.size;q.word.Size=UDim2.fromOffset(0,q.size) end
	local ink=if won then C.night else C.ivory
	for _,t in {self.say,self.extra[1],self.extra[2]} do t.TextColor3=ink end
	self.ink=ink
	for _,q in self.items do q.sign.ImageColor3=ink;q.word.TextColor3=ink end
	self.band.BackgroundColor3=if won then C.ivory else E.NIGHT;self.band.BackgroundTransparency=if won then .03 else .07
	for _,e in self.edges do e.BackgroundColor3=if won then C.night else C.ivory end
	local b=E.BRUSH[if won then "won" else "lost"]
	I.show(self.brush,b[1]);self.brush.ImageColor3=b[2]
	self.under.Visible=won
	-- the two ways out
	local G=M.go
	self.goAt={right=right(G[1]+G[3]),y=down(G[2]),w=px(G[3]),h=px(G[4]),at=(G[5]-G[1])/G[3],base=down(G[6]),size=size(G[7]),less=size(G[8])}
	self.goWord.TextSize=self.goAt.size
	local z=size(M.back[3])
	self.back.TextSize=z;self.back.Size=UDim2.fromOffset(0,z);self.back.Position=UDim2.fromOffset(left(M.back[1]),down(M.back[2])-z*F.BASE/F.EM)
	-- (on a phone it stands under the band, on the street)
	self.back.TextColor3=if phone or not won then C.ivory else C.night;self.backHalo.Enabled=phone;self.backHalo.Thickness=2
	self.layFor=nil
end
-- A gain's word at a size, on its own line.
function E:word(q,size:number)
	q.word.TextSize=size;q.word.Size=UDim2.fromOffset(0,size)
	q.word.Position=UDim2.fromOffset(q.x or 0,self.M.word[2]*self.u-size*F.BASE/F.EM)
end
-- What depends on the words' lengths.
function E:lay()
	local M,u=self.M,self.u
	local function px(v) return v*u end
	local x=0
	for _,q in self.items do
		if q.word.Visible then
			q.sign.Position=UDim2.fromOffset(px(x),px(M.sign[1]))
			q.x=px(x+M.word[1]);self:word(q,q.word.TextSize)
			x+=M.word[1]+(q.wide or 0)/u+M.gap
		end
	end
	if self.title then self.under.Position=UDim2.fromOffset(px(M.under[1]),px(M.under[2]));self.under.Size=UDim2.fromOffset(self.title.width,px(M.under[3])) end
	-- the stroke as long as its words ask: they stay where it is thick, it grows towards the left
	local G=self.goAt
	local t=self.goWord
	t.TextSize=G.size
	local w,x,mid=E.stroke(t.TextBounds.X,G)
	if w>G.w and G.less<G.size then t.TextSize=G.less;w,x,mid=E.stroke(t.TextBounds.X,G) end
	self.go.Size=UDim2.fromOffset(w,G.h);self.go.Position=UDim2.fromOffset(x,G.y)
	t.Size=UDim2.fromOffset(w,t.TextSize);t.Position=UDim2.fromOffset(mid,G.base-t.TextSize*F.BASE/F.EM)
	local a,b=self.ui.rematchButton,self.ui.rosterButton
	-- (never less than a thumb, on the smallest phone)
	local tall=math.max(G.h,48)
	a.Position=UDim2.fromOffset(x,G.y-(tall-G.h)/2);a.Size=UDim2.fromOffset(w,tall)
	local way=self.back
	b.Position=way.Position-UDim2.fromOffset(px(14),math.max(0,44-way.TextSize)/2+2);b.Size=UDim2.fromOffset(way.TextBounds.X+px(28),math.max(48,way.TextSize+4))
end

-- ------------------------------------------------------------------ what is told
-- (each frame of the fight: how long it lasts, his best string, what the other has left)
function E:watch(data,h,b)
	if data.phase~="Duel" then return end
	local now=os.clock()
	if self.seen.epoch~=data.epoch then self.seen={epoch=data.epoch,best=0,seconds=0,at=now} end
	local s=self.seen
	if (data.intro or 0)<=0 and not data.ko then s.seconds+=math.min(now-(s.at or now),.5) end
	s.at=now
	s.best=math.max(s.best,b.comboHits or 0)
	s.left=math.clamp((b.health or 0)/math.max(b.maxHealth or 1,1),0,1)
end
function E:draw(data,h,b)
	if not self.on then return end
	local ui=self.ui
	self:watch(data,h,b)
	local showing=data.phase=="Result"
	if not showing then
		if self.shownAt then self.shownAt=nil;self.blur.Enabled=false;self.grey.Enabled=false;self:undress() end
		return
	end
	-- (a duel he watched: whoever won, it is a victory to tell)
	local mine=data.winner=="PlayerFighter"
	local won=mine or data.spectate==true
	local view=ui.gui.AbsoluteSize
	if view.X<2 or view.Y<2 then view=workspace.CurrentCamera.ViewportSize end
	self:place(view,won)
	local s=self.seen
	local progress=type(data.progress)=="table" and data.progress or {}
	local name=if data.spectate then ui.fullName(if mine then h else b) else nil
	local title=if name then name elseif won then "VICTORY" else "DEFEATED"
	if self.titleSaid~=title then
		self.titleSaid=title
		self.title.set(title,true)
		-- (a name longer than the band: smaller)
		local room=self.M.name*self.u
		if self.title.width>room then
			local v=if won then self.M.won else self.M.lost
			local cap=v[3]*self.u*room/self.title.width
			self.title.gui:Destroy();self.title=I.word(self.verdict,cap,if won then C.night else C.ivory,{ZIndex=6},E.CUT);self.title.set(title,true)
		end
	end
	-- the sentence: what is asked to be known first (a kit won, a forfeit, a tournament), else how it went
	local note=ui.resultNote.Text
	local sentence
	if data.spectate then sentence=E.sentence(true,{human=math.max(data.wins and data.wins.human or 0,data.wins and data.wins.bot or 0),bot=math.min(data.wins and data.wins.human or 0,data.wins and data.wins.bot or 0)},data.roundsToWin,s.seconds)
	elseif data.master or (data.online and data.online.forfeit) or data.cup then sentence=note
	else
		-- (« he »: the eight and the bandit; a rival of the village, another player, by their name)
		local who=if type(progress.rival)=="table" or data.online then words(ui.fullName(b)) else nil
		sentence=E.sentence(won,data.wins,data.roundsToWin,s.seconds,s.left,who,self.M==E.PHONE)
	end
	set(self.say,"Text",sentence)
	-- what he gained, from the card before it
	local earned=ui.resultGains.Visible
	local ranked=type(progress.ranked)=="table" and progress.ranked or nil
	local run=if earned and progress.mastery and (progress.amount or 0)>0 then ui.levelRun(progress.mastery,progress.amount) else nil
	local card={ryo=if not earned then nil elseif (ui.earnedRyo or 0)>0 then string.format("+%d RYŌ",ui.earnedRyo) else ui.resultRyo.Text,delta=ranked and ranked.delta or nil,xp=if earned then progress.amount else nil,
		level=if run and #run>1 then run[#run].level else nil,best=s.best,first=if progress.firstWin then ui.firstWinX or 3 else nil,
		lines=if earned then ui.resultLines else nil,said=ui.lastWord(progress),names=ui.PROPER,rank=if ranked and ui.resultRankRow.Visible then ui.resultRankSub.Text else nil}
	local rival=type(progress.rival)=="table" and progress.rival or nil
	if rival then
		local list={rival.name,rival.next and rival.next.name,rival.say and rival.say.who};for _,n in rival.passed or {} do table.insert(list,n) end
		for _,n in list do if type(n)=="string" then ui.loud(words(n)) end end
	end
	local gains,more=E.gains(card),E.more(card)
	-- (each keeps the place of what it comes to, and reads what the card's own figures read while they roll)
	local rolling=ui.earningUntil~=nil and os.clock()<ui.earningUntil and not K.reduced()
	for i,q in self.items do
		local g=gains[i]
		set(q.sign,"Visible",g~=nil);set(q.word,"Visible",g~=nil)
		if g then
			F.resign(q.sign,g[1])
			local now=if rolling and q.final==g[2] then E.rolled(g,ui.resultRyo.Text,ui.resultKit.Text) or g[2] else g[2]
			-- (the level he has just reached: it jumps, in red, as the card's note rises)
			if q.final==g[2] and q.word.Text~=now and now==g[2] and string.find(now,"^Level") then q.pop=os.clock() end
			q.final=g[2]
			set(q.word,"Text",now)
			if now==g[2] and not q.pop then q.wide=q.word.TextBounds.X end
		end
	end
	-- (a line that would pass under his feet gives its place to the next)
	local i=1
	for _,line in more do
		local t=self.extra[i]
		if not t then break end
		set(t,"Text",line)
		if t.TextBounds.X<=self.M.room*self.u then i+=1 end
	end
	for k=i,#self.extra do set(self.extra[k],"Text","") end
	local go=ui.rematchButton.Visible
	set(self.go,"Visible",go);set(self.goWord,"Visible",go);set(self.back,"Visible",ui.rosterButton.Visible)
	set(self.goWord,"Text",E.again(ui.rematchButton.Text,won,ui.PROPER));set(self.back,"Text",E.leave(ui.rosterButton.Text))
	local key=table.concat({self.placed or "",title,self.goWord.Text,self.back.Text},"|")
	-- (a word's length can be known a frame late)
	for i,q in self.items do key..="|"..(if gains[i] then gains[i][2] else "").." "..math.floor(q.wide or 0) end
	key..="|"..math.floor(self.goWord.TextBounds.X).."|"..math.floor(self.back.TextBounds.X)
	if self.layFor~=key then self.layFor=key;self:lay() end
	if not self.shownAt or self.shownFor~=data.epoch then
		self.shownFor=data.epoch;self.shownAt=os.clock();self.won=won;self.still=K.reduced()
		self.blur.Enabled=true;self.grey.Enabled=not won
		self:undress()
		self:enter(0)
	end
end

-- ------------------------------------------------------------------ him
-- (each frame, Client/Main hands the two bodies: Client/UI.faceCams) His own, or the winner's when he only watched.
function E:bodies(data,mine,theirs)
	if not self.on or not self.shownAt or self.body~=nil then return end
	local model=if data.spectate and data.winner~="PlayerFighter" then theirs else mine
	if not model or not model:FindFirstChild("HumanoidRootPart") then return end
	self.body=false
	local ok,err=pcall(self.dress,self,model)
	if not ok then warn("[FightEnd] "..tostring(err)) end
end
function E:dress(model)
	local Move=require(script.Parent.MovePreview)
	local FaceCam=require(script.Parent.FaceCam)
	local f=Move.shot(self.him,model,true)
	if not f or not f.root then return end
	f.vp.Name="Him";f.vp.Size=UDim2.fromScale(1,1);f.vp.ZIndex=4
	f.home=CFrame.identity
	f.cam.FieldOfView=E.LENS.fov
	self.body=f
	self.Move,self.FaceCam=Move,FaceCam
	-- one of our faces on his head, unless he wears a mask
	local head=f.model:FindFirstChild("Head")
	if head and not FaceCam.masked(f.model) then
		for _,d in head:GetChildren() do if d:IsA("Decal") then d:Destroy() end end
		if f.overlay then f.overlay:Destroy();f.overlay=nil end
		f.plates={}
		local over=K.make("Frame",self.him,{Name="Face",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=5})
		self.face=K.make("ImageLabel",over,{Name="Sketch",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Visible=false,ZIndex=5})
		self.faceOver=over
		local mood="face_"..E.FACE[if self.won then "won" else "lost"]
		local im=self.face
		task.spawn(function() local p=I.picture(mood);if p and im.Parent then im.ImageContent=p end end)
	end
	self.from=nil
	self:pose(99,true) -- (framed as he will end)
end
function E:undress()
	local f=self.body
	if f then pcall(function() f.vp:Destroy();if f.overlay then f.overlay:Destroy() end end) end
	if self.faceOver then self.faceOver:Destroy();self.faceOver=nil;self.face=nil end
	self.body=nil
end
-- His pose `t` seconds after the card; `frame`: the lens set so that all of him is in it.
function E:pose(t:number,frame:boolean?)
	local f=self.body
	if not f then return end
	local Poses=require(script.Parent.MenuPoses)
	local Actor=require(script.Parent.PageActor)
	local moves=E.POSES[if self.won then "won" else "lost"]
	local a,b,u=Actor.between(moves,if self.still then 99 else t)
	local pa,pb=a and Poses[a] or {},Poses[b]
	local T={}
	for name,cf in pb do T[name]=if u<1 then (pa[name] or CFrame.identity):Lerp(cf,u) else cf end
	if not self.still and t>.9 and t<90 then Actor.breathe(T,os.clock()) end
	self.Move.place(f,T)
	if frame then
		local cf,size=f.model:GetBoundingBox()
		f.cam.CFrame=E.lens(cf.Position,size)
	end
	if self.face then
		local view=f.vp.AbsoluteSize
		self.face.Visible=self.FaceCam.lay(self.face,f.model:FindFirstChild("Head"),f.cam.CFrame,E.LENS.fov,view)
	end
end

-- ------------------------------------------------------------------ what moves
local function ease(t,from,long) local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- The card `t` seconds after it came: the band in one stroke, the verdict, him, then each gain as it falls.
-- Nothing waits for it: both buttons answer from the first frame.
function E:enter(t:number)
	if self.still then t=99 end
	local band=ease(t,0,.28)
	self.sweep=self.sweep or K.make("UIGradient",self.band,{})
	-- (it is uncovered from the left, as a brush goes)
	local edge=math.clamp(band,.001,.998)
	self.sweep.Transparency=if band>=1 then NumberSequence.new(0) else NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(edge,0),NumberSequenceKeypoint.new(math.min(1,edge+.001),1),NumberSequenceKeypoint.new(1,1)})
	for _,e in self.edges do e.BackgroundTransparency=if band>=1 then 0 else 1 end
	local word=ease(t,.16,.22)
	self.title.gui.Visible=word>0
	self.title.gui.Position=UDim2.fromOffset((1-word)*-60*self.u,0)
	self.under.Visible=self.won and t>.34
	local him=ease(t,.20,.30)
	self.brush.ImageTransparency=1-.95*ease(t,.14,.26)
	self.him.Position=self.himAt+UDim2.fromOffset(0,(1-him)*70*self.u)
	self.him.Visible=him>0
	local function show(k,from)
		local v=1-ease(t,from,.18)
		return v
	end
	self.say.TextTransparency=show(1,.38)
	for i,q in self.items do local v=show(i,.30+i*.12);q.sign.ImageTransparency=v;q.word.TextTransparency=v end
	for i,m in self.extra do m.TextTransparency=.12+.88*show(i,.80+i*.12) end
end
E.SETTLED=1.6
function E:step(_:number)
	if not self.shownAt or not self.ui.result.Visible then return end
	local t=os.clock()-self.shownAt
	if t<E.SETTLED or not self.settled then self:enter(t);self.settled=t>=E.SETTLED end
	if t<.05 then self.settled=false end
	for _,q in self.items do
		if q.pop then
			local k=1-math.clamp((os.clock()-q.pop)/.5,0,1)
			self:word(q,q.size*(1+.45*k*k*k))
			q.word.TextColor3=self.ink:Lerp(C.red,k)
			if k<=0 then q.pop=nil end
		end
	end
	self:pose(t)
end
return E
