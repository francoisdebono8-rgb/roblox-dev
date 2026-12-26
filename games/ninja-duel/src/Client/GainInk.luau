-- (DEV 26/12, after the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/nouvelle*.svg, niveau*.svg and mesures.json) What
-- he gains and what it opens, when the DESIGN's screens are on. Client/GainFX still decides what is told, when, and what a
-- press does; this draws it, at three strengths and no more:
--   the purse   a stroke of night ink where the goal is said (under it while it is there): his Ryō roll, his level's line
--               fills; three seconds
--   the news    a strip of linen beside the map: what he can do now, in two lines; a press or its key opens it; six seconds,
--               then it goes into the menu, where it can be found
--   a level     it takes the screen: the night in one stroke, the number cut, his own body with his chakra rising behind
--               him; 2.4 seconds, and he walks on all the while
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local KitTexts=require(Shared.KitTexts)
local Text=require(Shared.Text)
local Gains=require(Shared.Gains)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Bar=require(script.Parent.InkBar)
local Say=require(script.Parent.Say)
local C=I.C
local G={}
G.__index=G

-- ------------------------------------------------------------------ the mock-ups' places
-- (the purse from its own corner; the strip's pieces from its own corner, before it leans; a level's words from the top left
-- of its first letter, before they lean; he, his chakra and the action from the right and the foot of the screen)
G.WIDE={w=1600,h=900,purse={560,116},coin={58,36,44},ryo={118,69,29},plus={21,68,21},level={23.4,68,16},bar={118.4,84.3,198.9,12.2},
	news={542.4,142},picture={9.4,4.7,124},title={147.5,51,23},sub={147.5,82.5,18},under={147.7,98.4,109.1,16},key={489.4,86.8,32},
	word={112,324,136},line={4,158,16},opens={-15,305.9,25},room=770,
	flare={858.9,-166.6,730.3,1101.3},him={1224,481.5,756},go={1240.2,799.2,308,65.6,1385,838,23},goKey={1202,816,28},on={64,858.4,20}}
G.PHONE={w=844,h=390,purse={310,62},coin={28,18,27},ryo={65,37.8,18},plus={10,37.6,14.5},level={12.4,37.6,13},bar={65.2,47.2,111.4,8.2},
	news={317.7,85.1},newsTop=119.6,picture={5.6,4.1,72},title={84.5,31.3,15},sub={84.5,49.9,13.5},under={84.8,58.8,63.5,10},
	word={59.1,140.4,62},line={2,72,8},opens={-5.4,132.7,15.5},room=446,
	flare={487.4,-72.2,316.5,477.3},him={645.6,208.7,327.6},go={640.1,328.4,186,49.7,727.6,357.5,16},on={24,372.2,15}}
G.TILT=-5.2              -- a level's words
G.LEAN=-1.2              -- the strip of linen
G.BAND={top=.30,foot=.79,rise=.13} -- the night: where it starts and ends on the left, how much it climbs to the right
G.FOOT=.956              -- where a chakra touches the ground in its picture
G.HOLD={purse=3,news=6,level=2.4}
G.BLUE=Color3.fromHex("#6FB1F5")
G.SOFT=Color3.fromHex("#C9D3F0")
G.LINEN=Color3.fromHex("#EEE4CE")
G.BROWN=Color3.fromHex("#3A332D")
G.SHADE=Color3.fromHex("#0B0F1E")
G.TRACK=Color3.fromHex("#0C1020")

-- ------------------------------------------------------------------ pure
function G.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then G.PHONE else G.WIDE
	return M,math.min(x/M.w,y/M.h)
end
local COUNT={"one","two","three","four","five","six","seven","eight","nine","ten"}
function G.count(n:number,big:boolean?):string
	local w=COUNT[n] or tostring(n)
	return if big then Text.upper(string.sub(w,1,1))..string.sub(w,2) else w
end
-- 1280: « 1,280 ».
function G.comma(n:number):string
	local s=tostring(math.floor(n+.5))
	while true do
		local t,k=string.gsub(s,"^(%-?%d+)(%d%d%d)","%1,%2")
		s=t
		if k==0 then return s end
	end
end
local function points(c:number,big:boolean?) return G.count(c,big)..(if c==1 then " point" else " points") end
-- The drawing of the technique a name speaks of (« Learn the Wire Trap », « Cheaper Chidori »), by the fighters whose
-- techniques are drawn (Client/InkTech): « tech_wire_trap ».
G.DRAWN={Lion=true}
function G.drawn(name:string?,kit:string?):string?
	if not (name and G.DRAWN[kit or ""]) then return nil end
	local said=" "..string.gsub(string.gsub(name,"[A-Z]",function(c) return string.char(string.byte(c)+32) end),"[^a-z]+"," ").." "
	for key in require(script.Parent.InkTech).at do
		if string.find(said," "..string.gsub(string.sub(key,6),"_"," ").." ",1,true) then return key end
	end
	return nil
end
-- What a piece of news says: {title, sub, sign, drawing}. `n`: Shared/Gains'; `now`: his picture (Gains.picture).
function G.news(n,now):any
	-- (written in capitals in the data: a sentence's letters; a node of the tree has its own already)
	local name=Gains.called(n.name)
	if name~="" and Text.upper(name)==name then name=F.named(name) end
	if n.kind=="learn" or n.kind=="ninja" then
		-- (a master's points and the ninja's own are not the same purse: only the first is known here)
		local free=if n.kind=="learn" then now and now.free else nil
		local cost=n.cost or 1
		return {title=(if n.kind=="ninja" then "Your ninja can learn " else "You can learn ")..name,
			sub=points(cost,true)..(if free and free>=cost then ", and you have "..G.count(free) else ""),sign="techniques",
			drawing=if n.kind=="learn" then G.drawn(n.name,now and now.kit) else nil}
	elseif n.kind=="wear" then
		local ryo=now and now.ryo
		return {title="You can buy "..name,sub=G.comma(n.price or 0).." Ryō"..(if ryo and ryo>=(n.price or 0) then ", and you have "..G.comma(ryo) else ""),sign="dressing"}
	elseif n.kind=="near" then return {title="One win from "..name,sub="Beat someone of your rank",sign="trophy"} end
	return nil
end
-- What a great moment says: {word, sub, flare, go}; `own`: the flame is white, his chakra's colour goes on it. A new rank has
-- its own page, at the end of its fight (Client/RankUp).
G.AURAS={"FlareEmber","FlareStorm","FlareLegend"}
function G.moment(g,now):any
	if g.kind=="level" then
		local who=F.named(KitTexts.name(g.kit))
		-- (what he has to spend, not only what this level gave)
		local n=math.max(g.points or 0,if now and now.kit==g.kit then now.free or 0 else 0)
		return {word="LEVEL "..g.level,sub=who..(if n>0 then ", "..points(n).." to spend" elseif g.tier then ", new techniques open" else ", stronger every day"),flare="FlareFlame",own=true,go="See what is new"}
	elseif g.kind=="aura" then
		return {word=Text.upper(g.name or "A NEW AURA"),sub="Earned, never sold. It burns around you now",flare=G.AURAS[now and now.aura and now.aura.tier or 2] or "FlareStorm",go="See it on you"}
	end
	return nil
end
-- Where the two small ones stand (px), from the village's own pieces (Client/HubLayout's `ink`): the purse where the goal is
-- said, its coin on the goal's sign, `under` when the goal is there; the strip under the map, or on a phone left of the map
-- and of his moves. `bottom`, `left`: where his moves begin on a touch screen.
function G.places(at,view:Vector2,bottom:number?,left:number?):any
	local M=if view.Y<560 and view.X>view.Y then G.PHONE else G.WIDE
	local k=at.scale
	local u=if M==G.PHONE then math.min(view.X/M.w,view.Y/M.h) else k
	-- (`n`: the strip's own scale. On a small window the map and the goal keep their size: it would come as far as him)
	local n=if M==G.PHONE then u elseif view.Y>view.X then k else math.min(k,1.12*math.min(view.X/M.w,view.Y/M.h))
	local out={M=M,u=u,n=n}
	local x,y=at.pill.x+68*k-M.ryo[1]*u,at.pill.y+46*k-(M.coin[2]+M.coin[3]/2)*u
	out.purse={x=x,y=y,under=y+100*k}
	n=math.min(n,(view.X-24)/M.news[1]);out.n=n
	local w,h=M.news[1]*n,M.news[2]*n
	local right,top
	if M==G.PHONE then
		right=math.min(at.map.x,left or math.huge)-14*u
		-- (under the menu's mark: Client/VillageHud:place)
		top=math.max(M.newsTop*u,at.map.y+4*k+math.max(48,66*k)+6*u)
	else
		right=at.map.x+at.map.w-28*k
		top=at.map.y+at.map.h+60*k
		if left and bottom and top+h>bottom then right=math.min(right,left-14*k) end
	end
	out.news={x=math.max(12,right-w),y=top,w=w,h=h}
	return out
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end

-- ------------------------------------------------------------------ making
-- `ink`: Client/InkHud's (its root, its village screen); `take(what)`: what a press opens, "news" or "level"; `glass`: a sheet
-- over the whole glass of a phone; `loud(on)`: a level takes the screen, or gives it back.
function G.new(ink,take,glass,loud)
	local self=setmetatable({ink=ink,take=take,glass=glass,loud=loud,drop={x=0,v=0}},G)
	local root=ink.root
	-- the purse
	local p=K.make("Frame",root,{Name="GainPurseInk",BackgroundTransparency=1,Size=UDim2.fromOffset(10,10),Visible=false,ZIndex=26})
	self.purseBox=p
	self.wash=I.draw(p,"stroke",C.night,{Size=UDim2.fromScale(1,1),ImageTransparency=.05,ZIndex=1})
	self.coin=I.sign(p,"shop",10,C.ivory,{ZIndex=2})
	self.ryo=F.words(p,29,"strong",C.ivory,{Name="Ryo",ZIndex=2});self.plus=F.words(p,21,"strong",G.SOFT,{Name="Plus",ZIndex=2});self.levelWord=F.words(p,16,"half",G.SOFT,{Name="Level",ZIndex=2})
	self.bar=Bar.new(p,G.BLUE,G.TRACK,2)
	-- the news
	local n=K.make("TextButton",root,{Name="GainNewsInk",Text="",AutoButtonColor=false,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Rotation=G.LEAN,Selectable=false,Visible=false,ZIndex=30})
	self.strip=n
	self.shade=I.draw(n,"linen",G.SHADE,{Size=UDim2.fromScale(1,1),ImageTransparency=.1,ZIndex=1});self.linen=I.draw(n,"linen",G.LINEN,{Size=UDim2.fromScale(1,1),ZIndex=2})
	self.sign=I.sign(n,"techniques",10,C.ink,{ZIndex=3})
	self.drawing=K.make("ImageLabel",n,{Name="Drawing",BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Visible=false,ZIndex=3})
	self.title=F.words(n,23,"strong",C.ink,{Name="Title",ZIndex=3});self.sub=F.words(n,18,"body",G.BROWN,{Name="Sub",ZIndex=3})
	self.under=I.shape(n,"trait",C.red,{ZIndex=3,Rotation=-1})
	self.key=F.key(n,C.ink,G.LINEN);self.key.cap.ZIndex=3;self.key.text.ZIndex=4
	n.Activated:Connect(function() self:open() end)
	UIS.InputBegan:Connect(function(input,processed)
		if processed or Say.claim or not (self.level or self.strip.Visible) then return end
		-- (the cross answers what is asked first)
		if (input.KeyCode==Enum.KeyCode.DPadRight and not Say.asks()) or (input.KeyCode==Enum.KeyCode.E and self:keyed()) then self:open() end
	end)
	self.conn=RunService.RenderStepped:Connect(function(dt) if self.level or self.strip.Visible or self.purseBox.Visible then
		local ok,err=pcall(self.step,self,math.min(dt or 0,.05));if not ok and not self.told then self.told=true;warn("[GainInk] "..tostring(err)) end
	end end)
	return self
end
-- Whether its key is its own now, and how it is written: nil on a touch screen, while someone can be spoken to (E is
-- theirs), and while an invitation waits for its answer (Client/InviteInk).
function G:keyed():string?
	local hand=Say.hand()
	if hand=="touch" or Say.claim then return nil end
	if hand=="pad" then return "→" end
	return if Say.crowded() then nil else "E"
end
function G:open()
	if self.level then self:leave();self.take("level") elseif self.strip.Visible and not self.going then self.take("news") end
end
local function put(t,x,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM) end
local function size(u,v) return math.max(v*F.EM*u,K.LEAST.read) end
-- Where the village's pieces stand (Client/GainFX:place).
function G:place(at,bottom,left) self.from={at,bottom,left};self.at=G.places(at,self.ink.root.AbsoluteSize,bottom,left) end

-- ------------------------------------------------------------------ the purse
-- `q`: {was, now, a, b, up}: his picture before and after, how much of his level's line, whether a level was gained.
function G:purse(q)
	if not self.at then return end
	local M,u=self.at.M,self.at.u
	local function px(v) return v*u end
	local b=self.purseBox
	b.Size=UDim2.fromOffset(px(M.purse[1]),px(M.purse[2]))
	self.coin.Size=UDim2.fromOffset(px(M.coin[3]),px(M.coin[3]));self.coin.Position=UDim2.fromOffset(px(M.coin[1]),px(M.coin[2]))
	self.bar:lay(px(M.bar[1]),px(M.bar[2]),px(M.bar[3]),px(M.bar[4]))
	self.p={q=q,t0=os.clock(),M=M,u=u}
	self.drop.x=self:row();self.drop.v=0
	b.Visible=true
	self:step(0)
end
-- How far down the purse goes, in lines: under the goal or what he is told; under an invitation's linen first.
function G:row():number
	local P=self.at.purse
	return (if Say.below then math.max(0,Say.below-P.y)/(P.under-P.y) else 0)+(if self:goalThere() then 1 else 0)
end
-- Whether the goal, or what the village tells him (Client/Say), is read there now.
function G:goalThere():boolean
	local hud=self.ink.hud4
	return hud~=nil and hud.goalFrame~=nil and hud.goalFrame.Visible==true or Say.there()
end
function G:drawPurse(t:number)
	local p=self.p
	local M,u,q=p.M,p.u,p.q
	local gained=q.now.ryo-q.was.ryo
	local shown=G.comma(q.was.ryo+gained*ease(t,.35,.6))
	if self.ryo.Text~=shown then self.ryo.Text=shown end
	put(self.ryo,M.ryo[1]*u,M.ryo[2]*u,size(u,M.ryo[3]))
	-- (what follows keeps its distance as the number grows)
	local x=M.ryo[1]*u+self.ryo.TextBounds.X
	self.plus.Text=if gained>0 then "+"..G.comma(gained) else ""
	put(self.plus,x+M.plus[1]*u,M.plus[2]*u,size(u,M.plus[3]))
	if gained>0 then x+=M.plus[1]*u+self.plus.TextBounds.X end
	-- his level's line: to its end when one was gained, then from its start
	local level,part=q.now.level,q.a+(q.b-q.a)*ease(t,.45,.6)
	if q.up then
		if t<.90 then level=q.was.level;part=q.a+(1-q.a)*ease(t,.45,.4) else part=q.b*ease(t,.95,.4) end
	end
	self.levelWord.Text="Level "..level
	put(self.levelWord,x+M.level[1]*u,M.level[2]*u,size(u,M.level[3]))
	self.bar:set(part)
end

-- ------------------------------------------------------------------ the news
-- A phone has room for the goal or for the strip, not for both: the one that is there is read first.
function G:crowded():boolean return self.at~=nil and self.at.M==G.PHONE and self:goalThere() end
function G:tell(n,now):boolean
	local said=G.news(n,now)
	if not said or not self.at then return false end
	local M,u,at=self.at.M,self.at.n,self.at.news
	local function px(v) return v*u end
	self.said=said
	self.strip.Size=UDim2.fromOffset(at.w,at.h)
	self.stripAt=Vector2.new(at.x+at.w/2,at.y+at.h/2)
	self.shade.Position=UDim2.fromOffset(px(5),px(8))
	local P=M.picture
	F.resign(self.sign,said.sign)
	local s=math.max(P[3]*.60*u,K.LEAST.sign)
	self.sign.Size=UDim2.fromOffset(s,s);self.sign.Position=UDim2.fromOffset(px(P[1]+P[3]/2)-s/2,px(P[2]+P[3]/2)-s/2)
	self.drawing.Size=UDim2.fromOffset(px(P[3]),px(P[3]));self.drawing.Position=UDim2.fromOffset(px(P[1]),px(P[2]))
	-- what the technique does, where it is drawn (the sign until it is there)
	self.sign.Visible=true;self.drawing.Visible=false
	self:paint(said)
	self.title.Text=said.title;self.sub.Text=said.sub
	local U=M.under;self.under.Position=UDim2.fromOffset(px(U[1]),px(U[2]));self.under.Size=UDim2.fromOffset(px(U[3]),px(U[4]))
	self.t1=os.clock();self.going=nil;self.fitted=nil
	self.strip.Visible=true
	if M==G.PHONE and self.ink.hud4 then self.ink.hud4:hush("news",true) end
	self:step(0)
	return true
end
-- What a technique does, drawn; nil where it is not (it yields the first time).
local function drawing(name:string?)
	if not name then return nil end
	local ok,art=pcall(I.art,name)
	return if ok then art else nil
end
function G:paint(said)
	task.spawn(function()
		local art=drawing(said.drawing)
		if art and self.said==said then self.drawing.ImageContent=art;self.drawing.Visible=true;self.sign.Visible=false end
	end)
end
-- The pictures of what will be told, made while the purse rolls: none in the frame it comes in.
function G.prepare(q,now)
	task.spawn(function()
		local great=G.moment(q,now)
		if great then pcall(I.picture,great.flare);pcall(I.picture,"face_focus") else local said=G.news(q,now);if said then drawing(said.drawing) end end
	end)
end
-- The two lines and the key at their sizes: a longer name is written smaller, never under what is read.
function G:fit()
	local M,u=self.at.M,self.at.n
	local w=self.at.news.w
	local key=self:keyed()
	self.key.cap.Visible=key~=nil and M.key~=nil
	if self.key.cap.Visible then
		self.key.z=M.key[3]*u;self.key.cap.Position=UDim2.fromOffset(M.key[1]*u,M.key[2]*u);F.write(self.key,key)
	end
	local seen=self.title.Text..self.title.TextBounds.X
	if seen==self.fitted then return end
	for i,t in {self.title,self.sub} do
		local at=if i==1 then M.title else M.sub
		local z=size(u,at[3])
		put(t,at[1]*u,at[2]*u,z)
		local room=w-at[1]*u-14*u-(if i==2 and M.key then 46*u else 0)
		if t.TextBounds.X>room then put(t,at[1]*u,at[2]*u,math.max(K.LEAST.read,math.floor(z*room/t.TextBounds.X))) end
	end
	self.fitted=self.title.Text..self.title.TextBounds.X
end
function G:fold()
	self.strip.Visible=false;self.going=nil;self.said=nil
	if self.ink.hud4 then self.ink.hud4:hush("news",false) end
end
-- It goes into the menu's own mark, where it can be found.
function G:tuck() if self.strip.Visible and not self.going then self.going=os.clock() end end

-- ------------------------------------------------------------------ a level
function G:rise(g,now):boolean
	local said=G.moment(g,now)
	if not said then return false end
	self:leave()
	-- (the purse has said it: it leaves the screen to the level)
	if self.p then self.p.t0=math.min(self.p.t0,os.clock()-G.HOLD.purse) end
	local root=self.ink.root
	local view=root.AbsoluteSize
	local M,u=G.measures(view.X,view.Y)
	local function px(v) return v*u end
	local ground=K.make("Frame",self.glass or root,{Name="GainLevelGround",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=60})
	local glass=ground.AbsoluteSize
	if glass.X<2 then glass=view end
	local off=root.AbsolutePosition-ground.AbsolutePosition
	local calm=false;pcall(function() calm=require(script.Parent.VfxKit).calm==true end)
	local L={g=g,said=said,t0=os.clock(),M=M,u=u,ground=ground,still=K.reduced()}
	L.veil=K.make("Frame",ground,{Name="Veil",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=1})
	-- the night, one stroke across the glass, climbing to the right
	local B=G.BAND
	local lean=-math.atan2(B.rise*glass.Y,glass.X)
	L.long=glass.X/math.cos(lean)+px(120);L.thick=(B.foot-B.top)*glass.Y*math.cos(lean)
	L.nightAt=Vector2.new(glass.X/2,((B.top+B.foot)/2-B.rise/2)*glass.Y)
	L.night=K.make("Frame",ground,{Name="Night",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(L.nightAt.X,L.nightAt.Y),Size=UDim2.fromOffset(L.long,L.thick),Rotation=math.deg(lean),ZIndex=2})
	-- his chakra, then him
	local function right(x) return view.X-px(M.w-x) end
	local function mid(y) return view.Y/2+px(y-M.h/2) end
	local function low(y) return view.Y-px(M.h-y) end
	local R=M.flare
	L.flareAt=off+Vector2.new(right(R[1]+R[3]/2),mid(R[2]+R[4]*G.FOOT))
	L.flare=K.make("ImageLabel",ground,{Name="Chakra",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,G.FOOT),Position=UDim2.fromOffset(L.flareAt.X,L.flareAt.Y),Size=UDim2.fromOffset(px(R[3]),px(R[4])),ImageTransparency=1,ZIndex=3})
	-- (the DESIGN's V9: the storm was violet for everyone) his own nature burns behind him
	if said.own then pcall(function() L.flare.ImageColor3=require(script.Parent.InkLogic).chakraOf(Players.LocalPlayer:GetAttribute("NinjaNature")) end) end
	task.spawn(function() local p=I.picture(said.flare);if p and L.flare.Parent then L.flare.ImageContent=p end end)
	local h=M.him
	L.himAt=off+Vector2.new(right(h[1]),mid(h[2]))
	L.him=K.make("Frame",ground,{Name="Him",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(px(h[3]),px(h[3])),Position=UDim2.fromOffset(L.himAt.X,L.himAt.Y),ZIndex=4})
	-- what is read stays off the notch
	local page=K.make("Frame",root,{Name="GainLevel",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=60});L.page=page
	local D=M.word
	L.wordsAt=Vector2.new(px(D[1]),mid(D[2]))
	L.words=K.make("Frame",page,{Name="Words",BackgroundTransparency=1,Rotation=G.TILT,Size=UDim2.fromOffset(0,0),Position=UDim2.fromOffset(L.wordsAt.X,L.wordsAt.Y),ZIndex=3})
	local cap=px(D[3])
	local function cut() L.word=I.word(L.words,cap,C.ivory,{ZIndex=3},{gap=.044,shift=.121});L.word.set(said.word,true) end
	cut()
	local room=px(M.room)
	if L.word.width>room then cap*=room/L.word.width;L.word.gui:Destroy();cut() end
	L.letters={};for _,d in L.word.gui:GetDescendants() do if d:IsA("ImageLabel") then table.insert(L.letters,d) end end
	local k=cap/px(D[3])
	L.line=I.shape(L.words,"ligne",C.ivory,{ZIndex=3,Position=UDim2.fromOffset(px(M.line[1]),px(M.line[2])*k),Size=UDim2.fromOffset(L.word.width,px(M.line[3]))})
	L.sub=F.words(L.words,25,"strong",C.ivory,{Name="Sub",Text=said.sub,ZIndex=3});put(L.sub,px(M.opens[1]),px(M.opens[2]),size(u,M.opens[3]))
	-- what he can do, and the way on
	local O=M.go
	L.go=I.shape(page,"trait",C.red,{Position=UDim2.fromOffset(right(O[1]),low(O[2])),Size=UDim2.fromOffset(px(O[3]),px(O[4])),ZIndex=5})
	local z=size(u,O[7])
	L.goWord=F.words(page,23,"strong",Color3.new(1,1,1),{Name="Go",Text=said.go,AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),TextSize=z,Size=UDim2.fromOffset(px(O[3]),z),Position=UDim2.fromOffset(right(O[5]),low(O[6])-z*F.BASE/F.EM),ZIndex=6})
	local tall=math.max(px(O[4]),48)
	L.button=K.make("TextButton",page,{Name="Open",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,Position=UDim2.fromOffset(right(O[1]),low(O[2])-(tall-px(O[4]))/2),Size=UDim2.fromOffset(px(O[3]),tall),ZIndex=7})
	L.button.Activated:Connect(function() self:open() end)
	local key=if M.goKey then self:keyed() else nil
	if key then
		L.key=F.key(page,C.ivory,C.ink);L.key.z=px(M.goKey[3]);L.key.cap.Position=UDim2.fromOffset(right(M.goKey[1]),low(M.goKey[2]));F.write(L.key,key)
	end
	L.on=F.words(page,20,"half",C.ivory,{Name="On",Text="Keep walking",ZIndex=6});L.halo=F.halo(L.on,2.5)
	z=size(u,M.on[3]);put(L.on,px(M.on[1]),low(M.on[2]),z)
	L.onButton=K.make("TextButton",page,{Name="KeepWalking",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,Position=UDim2.fromOffset(px(M.on[1])-12,low(M.on[2])-z*.4-24),Size=UDim2.fromOffset(z*8+24,48),ZIndex=7})
	L.onButton.Activated:Connect(function() self:leave() end)
	self.level=L
	if not L.still and not calm then
		pcall(function()
			L.blur=Instance.new("BlurEffect");L.blur.Name="NinjaGainBlur";L.blur.Size=0;L.blur.Parent=game:GetService("Lighting")
		end)
	end
	if self.loud then self.loud(true) end
	-- his own body, a frame later (never in the one the page comes in)
	task.defer(function()
		local model=Players.LocalPlayer and Players.LocalPlayer.Character
		if self.level~=L or not model then return end
		local ok,made=pcall(require(script.Parent.FightBody).new,L.him,model,{moves={{"Power",0},{"PowerOn",.6}},face="focus",turn=10,z=4})
		if not ok then warn("[GainInk] "..tostring(made)) elseif self.level==L then L.body=made elseif made then made:gone() end
	end)
	self:step(0)
	return true
end
function G:leave()
	local L=self.level
	if not L then return end
	self.level=nil
	if L.body then pcall(L.body.gone,L.body) end
	if L.blur then L.blur:Destroy() end
	L.ground:Destroy();L.page:Destroy()
	if self.loud then self.loud(false) end
end
-- A page opens, a duel begins, the screens before come back: nothing of it stays.
function G:hush()
	self:leave();self:fold();self.purseBox.Visible=false;self.p=nil
end

-- ------------------------------------------------------------------ what moves
function G:step(dt:number)
	local now=os.clock()
	local still=K.reduced()
	if self.p then
		local t=now-self.p.t0
		local out=ease(t,G.HOLD.purse,.25)
		if out>=1 then self.purseBox.Visible=false;self.p=nil
		else
			self:drawPurse(if still then 9 else t)
			-- (the goal comes or goes meanwhile: it makes room, or takes its place)
			K.still=still;K.spring(self.drop,self:row(),.3,dt);K.still=nil
			local come=if still then 1 else ease(t,0,.3)
			local P=self.at.purse
			self.purseBox.Position=UDim2.fromOffset(P.x-(1-come+out)*(self.purseBox.Size.X.Offset+P.x),P.y+(P.under-P.y)*self.drop.x)
		end
	end
	if self.strip.Visible then
		-- (a phone has no room for it beside an invitation: it waits in the menu)
		if Say.claim and self.at.M==G.PHONE then self:tuck() end
		self:fit()
		if self.going then
			local k=math.clamp((now-self.going)/.30,0,1)
			local b=self.ink.hud4 and self.ink.hud4.button
			local to=if b then b.AbsolutePosition-self.ink.root.AbsolutePosition+b.AbsoluteSize/2 else self.stripAt
			local at=self.stripAt:Lerp(to,if still then 0 else k*k)
			self.strip.Position=UDim2.fromOffset(at.X,at.Y)
			self:see(1-k*k,9)
			if k>=1 then self:fold() end
		else
			-- the linen first, thrown from the edge, then its words, then the red
			local t=if still then 9 else now-self.t1
			local come=ease(t,0,.26)
			local view=self.ink.root.AbsoluteSize
			self.strip.Position=UDim2.fromOffset(self.stripAt.X+(1-come)*(view.X-self.stripAt.X+self.at.news.w/2+20),self.stripAt.Y)
			self:see(1,t)
		end
	end
	local L=self.level
	if not L then return end
	local gone=ease(now-L.t0,G.HOLD.level,.22)
	if gone>=1 then self:leave() return end
	local t=if L.still then math.max(now-L.t0,9) else now-L.t0
	local v=1-gone
	-- the night in one stroke from the left, the number struck, its line drawn, what it opens; his chakra goes up behind him
	local night=ease(t,0,.2)
	L.night.BackgroundTransparency=1-.97*v
	L.night.Size=UDim2.fromOffset(L.long*night,L.thick)
	L.night.Position=UDim2.fromOffset(L.nightAt.X-L.long*(1-night)/2*math.cos(math.rad(L.night.Rotation)),L.nightAt.Y-L.long*(1-night)/2*math.sin(math.rad(L.night.Rotation)))
	L.veil.BackgroundTransparency=1-.1*night*v
	if L.blur then L.blur.Size=10*night*v end
	local hit=ease(t,.12,.14)
	L.words.Position=UDim2.fromOffset(L.wordsAt.X-(1-hit)*60*L.u,L.wordsAt.Y)
	for _,g in L.letters do g.ImageTransparency=1-hit*v end
	L.line.ImageTransparency=1-ease(t,.26,.16)*v;L.sub.TextTransparency=1-ease(t,.36,.18)*v
	local up=ease(t,.16,.34)
	local breath=if L.still then 0 else .016*math.sin(now*9)
	L.flare.ImageTransparency=1-up*v
	L.flare.Size=UDim2.fromOffset(L.M.flare[3]*L.u*(.72+.28*up)*(1-breath),L.M.flare[4]*L.u*(.45+.55*up)*(1+breath))
	L.him.Position=UDim2.fromOffset(L.himAt.X,L.himAt.Y+(1-ease(t,.10,.28))*46*L.u)
	if L.body then L.body:pose(t);L.body:show(v) end
	local act=ease(t,.46,.2)*v
	L.go.ImageTransparency=1-act;L.goWord.TextTransparency=1-act;L.on.TextTransparency=1-act;L.halo.Transparency=1-act
	if L.key then L.key.cap.BackgroundTransparency=1-act;L.key.text.TextTransparency=1-act end
end
-- How much of the strip is seen, `t` seconds after it came.
function G:see(v:number,t:number)
	self.linen.ImageTransparency=1-v;self.shade.ImageTransparency=1-.9*v
	local w=v*ease(t,.16,.16)
	self.sign.ImageTransparency=1-w;self.drawing.ImageTransparency=1-w;self.title.TextTransparency=1-w;self.sub.TextTransparency=1-v*ease(t,.22,.16)
	local r=1-v*ease(t,.30,.16)
	self.under.ImageTransparency=r;self.key.cap.BackgroundTransparency=r;self.key.text.TextTransparency=r
end
return G
