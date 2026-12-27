-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/achat*.svg, achat-fait*.svg) What the market asks before
-- it takes his Ryō, and what it gives him: « avant et après, l'un à côté de l'autre. Puis le lin prend l'écran et il essaie ce
-- qu'il a eu. » The poster he looked at comes to the middle, his purse before and after beside it; the server says yes, his Ryō
-- roll down, a width of linen crosses the screen in one stroke and he steps out of the poster in it.
-- Client/MarketWall holds this: the poster and the one who lives on it are that wall's.
--   till:open(item), :go(), :back() -> true when it had something to close, :heard() (the server's view has come), :leave()
--   till.ask, till.done   0..1: the question, the receipt
-- Presentation only: the server sells.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Shop=require(Shared.Shop)
local Stall=require(Shared.Stall)
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Menu=require(script.Parent.PageMenu)
local C=I.C
local T={}
T.__index=T

-- ------------------------------------------------------------------ the mock-ups' places
-- the question: its poster, its brush (parts of the height, from the left), what it is called, two lines, his purse before and
-- after with what goes between them, the red, the other way. The receipt: what is written on the linen (from its own corner,
-- parts of the screen), the red, the way back.
T.WIDE={poster={210,120,470,660,-2.6},brush={.02,-.04,1.1},cap={800,206,62,740},lines={{802,330,24},{802,366,19}},purse={{802,440,19},{802,482,30}},part={1000,472,130,9},after={{1170,440,19},{1170,482,30}},
	go={790,576,420,66,23},key={752,596,28},no={836,706,20},noKey={796,684,28},
	at={.075,.34},yours=80,said={{4,136,27},{4,170,19}},wear={110,674,330,66,23},wearKey={72,694,28},home={500,717,20}}
T.PHONE={poster={64,34,222,318,-2.6},brush={.02,-.04,1.1},cap={372,56,31,440},lines={{374,120,15.5},{374,140,13.5}},purse={{374,176,13.5},{374,202,19}},part={494,195,82,6},after={{598,176,13.5},{598,202,19}},
	go={362,244,236,50,16},no={622,276,15},
	at={.075,.34},yours=40,said={{2,72,16.5},{2,92,13.5}},wear={56,296,204,50,16},home={284,328,15}}
T.BAND={{.22,.08},{.92,.80}} -- the linen: its head and its foot, at the left and at the right (parts of the height)
T.OVER={.50,-.10,1.15}        -- the brush over it
T.HIM={.735,.04,.98}          -- him, out of the poster: his middle (of the width), his head, how tall (of the height)
T.LEAN=-4.5
T.CUT={gap=.58/14,shift=1.6/14}
T.YOURS={gap=.6/14,shift=1.7/14}
T.BRUSH=Color3.fromHex("#4A66B8")
T.PALE=Color3.fromHex("#C9D3F0")
T.TIME={go=.26,done=.34}
T.WAIT=4    -- s the village has to say yes
T.HEARD=.12 -- s under which a view of his profile is not the answer yet
T.WIN={{"Win",.34},{"WinOn",.95},{"PalmOn",1.6}}

-- ------------------------------------------------------------------ pure
-- What is written, for this look: its name, the two lines of the question, the two of the receipt, what the red does then.
local KEEPS={hair="The tailor does your hair whenever you like",hairColor="The tailor has the dye",victory="It is with your gestures",emote="It is with your gestures",aura="It rises when you say so",chakra="Your chakra answers to it",
	kunai="It is in your pouch",shuriken="They are in your pouch",tanto="It is on your back",gourd="It is on your back",frame="It hangs with your portrait"}
function T.words(item,price:number):any
	local name,_=Stall.naming(item.name)
	local colour=if Stall.ABOUT[item.slot] then nil else Stall.colour(item)
	local called=Menu.words(name)
	return {cap=I.spell(name) or string.gsub(name,"[^%w%s]",""),first=if colour then "Yours for good, in "..colour else "Yours for good",second="It is a look: it changes nothing in a duel",
		yes="Buy it for "..require(script.Parent.MarketInk).amount(price).." Ryō",got=if colour then called..", "..colour else called,kept=KEEPS[item.slot] or "The tailor keeps it with your clothes",
		wear=if require(script.Parent.MarketWall).USE[item.slot] then "Use it now" else "Wear it now"}
end

-- ------------------------------------------------------------------ making
function T.new(wall)
	local page=wall.page
	local root=K.make("Frame",wall.root,{Name="Till",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=12})
	local self=setmetatable({wall=wall,page=page,root=root,ask={x=0,v=0},done={x=0,v=0},rolled=1},T)
	local ground=page.ground
	self.brush=I.draw(ground,"sp_duels",T.BRUSH,{Name="AskBrush",ImageTransparency=1,ZIndex=2})
	self.sheets={};for i=1,2 do self.sheets[i]=K.make("Frame",ground,{Name="Linen",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Visible=false,ZIndex=3}) end
	self.over=I.draw(ground,"sp_map",T.BRUSH,{Name="LinenBrush",ImageTransparency=1,ZIndex=4})
	-- the question
	self.cap=require(script.Parent.FightPoster).named(root,3)
	self.lines={F.words(root,24,"half",C.ivory,{Name="First",ZIndex=3}),F.words(root,19,"body",T.PALE,{Name="Second",ZIndex=3})}
	local function purse(name) return {word=F.words(root,19,"body",T.PALE,{Name=name,ZIndex=3}),coin=I.sign(root,"shop",10,C.ivory,{Name=name.."Coin",ZIndex=3}),sum=F.words(root,30,"strong",C.ivory,{Name=name.."Sum",ZIndex=3})} end
	self.before,self.after=purse("Before"),purse("After");self.before.word.Text="In your purse";self.after.word.Text="After"
	self.part=I.shape(root,"ligne",C.ivory,{Name="Part",ZIndex=3})
	local function red(name) return {ink=I.shape(root,"trait",C.red,{Name=name,ZIndex=3}),word=F.words(root,23,"strong",Color3.new(1,1,1),{Name=name.."Word",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=4})} end
	self.yes=red("Yes");self.yesKey=F.key(root,C.ivory,C.ink);self.yesButton=page:press("Yes_",function() self:go() end,root)
	self.no=F.words(root,20,"half",C.ivory,{Name="No",Text="Not now",ZIndex=3});self.noKey=F.key(root,C.ivory,C.ink);self.noButton=page:press("No_",function() page:back() end,root)
	-- the receipt
	self.said=K.make("Frame",root,{Name="Said",BackgroundTransparency=1,Rotation=T.LEAN,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=3})
	self.got={F.words(self.said,27,"strong",C.ink,{Name="Got",ZIndex=3}),F.words(self.said,19,"body",C.soft,{Name="Kept",ZIndex=3})}
	self.wear=red("Wear");self.wearKey=F.key(root,C.ink,C.ivory);self.wearButton=page:press("Wear_",function() self:go() end,root)
	self.home=F.words(root,20,"half",C.ink,{Name="Home",Text="Back to the market",ZIndex=3});self.homeButton=page:press("Home_",function() page:back() end,root)
	return self
end

-- ------------------------------------------------------------------ what happens
function T:scene(name:string)
	self.wall.scene=name
	self.at=os.clock()
	self.page:hush(name~="wall")
	self.page.laid=nil
	-- (a pad stands on the one thing to do)
	if self.page.hand()=="pad" then
		task.defer(function() pcall(function() game:GetService("GuiService").SelectedObject=self.wall:stands() end) end)
	end
end
function T:open(item)
	local _,ryo=self.wall:style()
	self.item,self.price,self.ryo=item,item.ryo or 0,ryo
	self.text=T.words(item,self.price)
	self:scene("ask")
end
function T:go()
	local scene=self.wall.scene
	if scene=="ask" then self:buy()
	elseif scene=="done" then
		K.sound("cloth")
		self.wall:send("EquipItem",self.item)
		self:scene("wall")
	end
end
function T:buy()
	if self.pending then return end
	self.pending=os.clock()
	K.sound("brush")
	self.wall.rest=false
	self.wall:send("BuyItem",self.item)
end
-- The server's view of his profile: it has it, or it said no (its reason is told by the village: Client/Say).
function T:heard()
	if not self.pending then return end
	if self.wall:state(self.item).kind~="ryo" then
		self.pending=nil
		K.sound("tie")
		local b=self.wall.him
		if b then b.body.moves=if b.want.clip then b.body.moves else T.WIN;b.since=os.clock() end
		self:scene("done")
	elseif os.clock()-self.pending>T.HEARD then
		self.pending=nil
		K.sound("wood")
		self:scene("wall")
	end
end
-- Nothing came: nothing was paid.
function T:silent()
	self.pending=nil
	local item=self.item
	local Ask=require(script.Parent.PageAsk)
	local asked=Ask.show({word="NO ANSWER",lines={"The village did not hear you. Nothing was paid","Your Ryō and your clothes are as they were"},yes="Ask again",no="Back to the market",brush="settings",drawing="settings",page=true,
		alive=function() return self.page.open and self.item==item and self.wall.scene=="ask" end},{yes=function() self:buy() end,no=function() self:scene("wall") end})
	if not asked then self:scene("wall") end
end
function T:back():boolean
	local scene=self.wall.scene
	if scene=="wall" then return false end
	-- (asked and not answered yet: it cannot be taken back)
	if self.pending then return true end
	K.sound("paper")
	self:scene("wall")
	return true
end
function T:leave()
	self.pending=nil;self.item=nil
	self.wall.scene="wall"
	self.ask.x,self.ask.v,self.done.x,self.done.v=0,0,0,0
	self.said.Visible=false
	for _,g in self.sheets do g.Visible=false end
	self.brush.ImageTransparency=1;self.over.ImageTransparency=1
end

-- ------------------------------------------------------------------ places
local function places(L) return if L.phone then T.PHONE else T.WIDE end
-- Where its poster goes, in px: {x, y (its middle), w, h, how much it leans}. What nobody wears stays on its poster, on the receipt too.
function T:poster(L):(number,number,number,number,number)
	local b=places(L).poster
	if self.wall.scene=="done" and not self.wall.wants then
		local h=L.view.Y*.80
		return L.view.X*T.HIM[1],L.view.Y*.46,h*b[3]/b[4],h,2.4
	end
	local r=require(script.Parent.MarketWall).hang(table.unpack(b))
	return L.view.X/2+L.px(r[1]-L.M.w/2),L.view.Y/2+L.px(r[2]-L.M.h/2),L.px(r[3]),L.px(r[4]),r[5]
end
-- Where he stands once he is out of it: his middle, his picture's side.
function T:him(L,near:boolean):(number,number,number)
	local h=L.view.Y
	if near then return L.view.X*T.HIM[1],h*.52,h*.96 end
	local Cast=require(script.Parent.PageCast)
	local side=h*T.HIM[3]/require(script.Parent.MarketPoster).WHOLE
	return L.view.X*T.HIM[1],h*(T.HIM[2]+T.HIM[3])-h*.012-(Cast.SOLE-.5)*side,side
end
function T:lay(L)
	local scene=self.wall.scene
	local M=places(L)
	local px,size,put=L.px,L.size,L.put
	local view,glass,off=L.view,L.glass,L.off
	local function across(x) return view.X/2+px(x-L.M.w/2) end
	local function mid(y) return view.Y/2+px(y-L.M.h/2) end
	local hand=L.hand
	local keyed=not L.phone and hand~="touch"
	local function cap(k,on,words,right,y,z) k.cap.Visible=on;if on then k.z=px(z);k.for_=nil;F.write(k,words);k.cap.Position=UDim2.fromOffset(right-k.cap.Size.X.Offset,y) end end
	local function red(q,b,x,y,words)
		local z=size(b[5]);q.word.Text=words;q.word.TextSize=z
		local w,x0,m=require(script.Parent.FightEnd).stroke(q.word.TextBounds.X,{right=0,w=px(b[3]),at=.455})
		q.ink.Position=UDim2.fromOffset(x,y);q.ink.Size=UDim2.fromOffset(w,px(b[4]))
		q.word.Size=UDim2.fromOffset(w,z);q.word.Position=UDim2.fromOffset(x+m-x0,y+px(b[4]*.63)-z*F.BASE/F.EM)
		return w
	end
	local function press(b,on,x,y,w,h) b.Visible=on;local tall,wide=math.max(h,48),math.max(w,48);b.Size=UDim2.fromOffset(wide,tall);b.Position=UDim2.fromOffset(x-(wide-w)/2,y+h/2-tall/2) end
	-- the question
	local text=self.text
	local asks=text~=nil
	self.root.Visible=asks
	if not asks then for _,b in {self.yesButton,self.noButton,self.wearButton,self.homeButton} do b.Visible=false end return end
	local b=M.brush
	self.brush.Size=UDim2.fromOffset(view.Y*b[3],view.Y*b[3]);self.brush.Position=UDim2.fromOffset(off.X+across(L.M.w*b[1]),off.Y+view.Y*b[2])
	local c=M.cap
	self.cap.set(text.cap,px(c[3]),math.max(2,px(5)),C.night,px(c[4]));self.capAt=Vector2.new(across(c[1]),mid(c[2]))
	local again=false
	for i,l in M.lines do
		local t=self.lines[i]
		if K.fit(t,if i==1 then text.first else text.second,size(l[3]),view.X-across(l[1])-px(16)) then again=true end
		put(t,across(l[1]),mid(l[2]),t.TextSize)
	end
	local amount=require(script.Parent.MarketInk).amount
	local function purse(q,P,n)
		put(q.word,across(P[1][1]),mid(P[1][2]),size(P[1][3]))
		local z=P[2][3]
		q.coin.Size=UDim2.fromOffset(px(z*1.22),px(z*1.22));q.coin.Position=UDim2.fromOffset(across(P[2][1]),mid(P[2][2]-z*.98))
		put(q.sum,across(P[2][1]+z*1.5),mid(P[2][2]),size(z),amount(n))
	end
	purse(self.before,M.purse,self.ryo);purse(self.after,M.after,math.max(0,self.ryo-self.price))
	local p=M.part
	-- (a larger sum pushes what is between the two)
	local from=math.max(across(p[1]),self.before.sum.Position.X.Offset+self.before.sum.TextBounds.X+px(16))
	self.part.Position=UDim2.fromOffset(from,mid(p[2])-px(p[4])/2);self.part.Size=UDim2.fromOffset(math.max(px(20),across(p[1]+p[3])-from),px(p[4]))
	local G=M.go
	local w=red(self.yes,G,across(G[1]),mid(G[2]),text.yes)
	press(self.yesButton,scene=="ask",across(G[1]),mid(G[2]),w,px(G[4]))
	cap(self.yesKey,keyed,if hand=="pad" then Controls.face("A") else "Enter",across((M.key or {0})[1]+28),mid((M.key or {0,0})[2]),28)
	local N=M.no
	local x=across(N[1])
	cap(self.noKey,keyed,if hand=="pad" then Controls.face("B") else Controls.cap("B"),across((M.noKey or {0})[1]+28),mid((M.noKey or {0,0})[2]),28)
	if not L.phone and not keyed then x=across(M.noKey[1]) end
	-- (a red that had to grow pushes it)
	if L.phone then x=math.max(x,across(G[1])+w+px(14)) end
	put(self.no,x,mid(N[2]),size(N[3]))
	local left=if keyed then self.noKey.cap.Position.X.Offset else x
	press(self.noButton,scene=="ask",left-px(8),mid(N[2]-N[3]*.36)-px(14),x-left+self.no.TextBounds.X+px(16),px(28))
	-- (in a small window the two are as tall as a thumb: one begins where the other ends)
	if not L.phone then self.noButton.Position=UDim2.fromOffset(self.noButton.Position.X.Offset,math.max(self.noButton.Position.Y.Offset,self.yesButton.Position.Y.Offset+self.yesButton.Size.Y.Offset)) end
	-- the receipt: its linen, a sheet for each of its edges, which do not lean the same
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3
	local deep=view.Y*.46
	self.homes={}
	for i,e in T.BAND do
		local a=math.atan2((e[2]-e[1])*view.Y,view.X);local s=if i==1 then 1 else -1
		self.sheets[i].Size=UDim2.fromOffset(long,deep);self.sheets[i].Rotation=math.deg(a)
		self.homes[i]={a=a,x=off.X+view.X/2-math.sin(a)*s*deep/2,y=off.Y+(e[1]+e[2])/2*view.Y+math.cos(a)*s*deep/2}
	end
	local o=T.OVER
	self.over.Size=UDim2.fromOffset(view.Y*o[3],view.Y*o[3]);self.over.Position=UDim2.fromOffset(off.X+view.X*o[1],off.Y+view.Y*o[2])
	self.said.Position=UDim2.fromOffset(view.X*M.at[1],view.Y*M.at[2])
	local z=px(M.yours)
	if self.wordFor~=z then
		self.wordFor=z
		if self.word then self.word.gui:Destroy() end
		self.word=I.word(self.said,z,C.ink,{Name="Yours",ZIndex=3},T.YOURS);self.word.set("IT IS YOURS",true)
		self.letters={};for _,d in self.word.gui:GetDescendants() do if d:IsA("ImageLabel") then table.insert(self.letters,d) end end
	end
	for i,l in M.said do
		local t=self.got[i]
		if K.fit(t,if i==1 then text.got else text.kept,size(l[3]),view.X*.42) then again=true end
		put(t,px(l[1]),px(l[2]),t.TextSize)
	end
	-- (what is pressed there is held by the foot of the linen: a taller window has room above it)
	local function foot(y) return view.Y*.86-px(L.M.h*.86-y) end
	local B=M.wear
	w=red(self.wear,B,px(B[1]),foot(B[2]),text.wear)
	press(self.wearButton,scene=="done",px(B[1]),foot(B[2]),w,px(B[4]))
	cap(self.wearKey,keyed,if hand=="pad" then Controls.face("A") else "Enter",px((M.wearKey or {0})[1]+28),foot((M.wearKey or {0,0})[2]),28)
	local H=M.home
	local hx=math.max(px(H[1]),px(B[1])+w+px(24))
	put(self.home,hx,foot(H[2]),size(H[3]))
	press(self.homeButton,scene=="done",hx-px(10),foot(H[2]-H[3]*.36)-px(14),self.home.TextBounds.X+px(20),px(28))
	self.again=again
end
function T:seal():string
	if not self.text then return "" end
	return table.concat({math.floor(self.yes.word.TextBounds.X),math.floor(self.no.TextBounds.X),math.floor(self.wear.word.TextBounds.X),math.floor(self.home.TextBounds.X),math.floor(self.before.sum.TextBounds.X),math.floor(self.lines[1].TextBounds.X),
		math.floor(self.got[1].TextBounds.X),math.floor(self.yesKey.text.TextBounds.X),if self.again then "again" else ""},"|")
end

-- ------------------------------------------------------------------ what moves
-- True while something of it moves.
function T:step(now:number,dt:number):boolean
	local wall,page=self.wall,self.page
	if self.pending and now-self.pending>T.WAIT then self:silent() end
	local scene=wall.scene
	local still=page.still
	local a=K.spring(self.ask,if scene=="wall" then 0 else 1,if still then 0 else T.TIME.go,dt)
	local b=K.spring(self.done,if scene=="done" then 1 else 0,if still then 0 else T.TIME.done,dt)
	if not self.text then return false end
	local moving=a or b
	local t=if still then 99 else now-(self.at or 0)
	if not moving and t>1 and self.drawn==scene..tostring(self.pending~=nil) and self.laidFor==page.laid then return false end
	if not moving and t>1 then self.drawn=scene..tostring(self.pending~=nil);self.laidFor=page.laid else self.drawn=nil end
	local ask,done=self.ask.x,self.done.x
	-- (the page's own words, its street: Client/MarketInk)
	page.stay=1-math.clamp(ask*1.6,0,1);page.deep=ask;page.paid=done
	local ease=page.ease
	local s=if scene=="ask" then t elseif scene=="done" then 99 else 0
	local out=if scene=="ask" then 1 else (if scene=="done" then 1-math.clamp(done*2.2,0,1) else math.clamp(ask*1.6-.6,0,1))
	local function see(from,long) return 1-(if scene=="ask" then ease(s,from,long) else 1)*out end
	self.brush.ImageTransparency=1-.55*ask*(1-done)
	self.cap.gui.Visible=1-see(.08,.14)>.5;if self.capAt then self.cap.gui.Position=UDim2.fromOffset(self.capAt.X+(if scene=="ask" then (1-ease(s,.06,.18))*24*wall.L.u else 0),self.capAt.Y) end
	self.lines[1].TextTransparency=see(.10,.16);self.lines[2].TextTransparency=see(.14,.16)
	local g=see(.18,.16)
	self.before.word.TextTransparency=g;self.before.coin.ImageTransparency=g;self.before.sum.TextTransparency=g
	self.part.ImageTransparency=1-.9*(1-see(.24,.14))
	g=see(.28,.16);self.after.word.TextTransparency=g;self.after.coin.ImageTransparency=g;self.after.sum.TextTransparency=g
	-- (asked: the red has gone, it is waited for)
	g=see(.26,.18);self.yes.ink.ImageTransparency=1-(1-g)*(if self.pending then .45 else 1);self.yes.word.TextTransparency=g
	self.no.TextTransparency=1-(1-g)*(if self.pending then .4 else 1)
	for _,k in {self.yesKey,self.noKey} do local v=1-(1-g)*(if self.pending then .4 else 1);k.cap.BackgroundTransparency=v;k.text.TextTransparency=v end
	-- the receipt: the linen from the left, in one stroke; then what is written on it
	local d=if scene=="done" then t else 99
	local fade=if scene=="done" then 1 else math.clamp(done*1.8,0,1)
	local shown=done>.004
	self.said.Visible=shown
	local stroke=if scene=="done" then ease(d,0,.28) else 1
	local far=page.ground.AbsoluteSize.X+200
	for i,q in self.sheets do
		q.Visible=shown
		local h=self.homes and self.homes[i]
		if h then q.Position=UDim2.fromOffset(h.x-(1-stroke)*far*math.cos(h.a),h.y-(1-stroke)*far*math.sin(h.a)) end
		q.BackgroundTransparency=1-fade
	end
	local function put(from,long) return 1-(if scene=="done" then ease(d,from,long) else 1)*fade*(if shown then 1 else 0) end
	self.over.ImageTransparency=1-.95*(1-put(.12,.24))
	g=put(.20,.10);for _,l in self.letters or {} do l.ImageTransparency=g end
	self.got[1].TextTransparency=put(.30,.16);self.got[2].TextTransparency=put(.34,.16)
	g=put(.42,.18);self.wear.ink.ImageTransparency=g;self.wear.word.TextTransparency=g;self.wearKey.cap.BackgroundTransparency=g;self.wearKey.text.TextTransparency=g;self.home.TextTransparency=g
	return true
end
return T
