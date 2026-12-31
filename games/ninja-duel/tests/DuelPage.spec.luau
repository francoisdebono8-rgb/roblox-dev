-- (DEV 26/12, the DESIGN's V8) The page of the duels (Client/DuelPage) and its first word, Ranked (Client/DuelWall): made for
-- real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: duels and its
-- phone); then its rules: who hangs there and who he may fight, what is said of each of the thirty-two, what a win really
-- pays, the names that change places when he comes back from a fight, keys, pad and finger, what it sends, how it fits.
-- How it looks: tools/ui/dessine.py duels@1600x900 (ND_UI_CAS=retour, revanche, attente, sans), and Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
local Enum=env.Enum
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
env.CFrame=roblox.CFrame
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys={},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local focus={}
local lighting=Gui.new("Frame")
local bar=0
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local last={Name="Keyboard"}
env.workspace.CurrentCamera=Gui.new("Camera")
local me=Gui.new("Model");Gui.new("Part",me).Name="Head"
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end}} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan={Connect=function(_,fn) table.insert(keys,fn) end},GetLastInputType=function() return last end} end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=setmetatable({},{__index=function(_,k) return if k=="Min" then {X=bar,Y=0} else {X=1600,Y=58} end})},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local D=H.load("Client/DuelPage")
local W=H.load("Client/DuelWall")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local UI=H.load("Client/UI")
local Board=H.load("Client/DuelBoard")
local Ranked=H.load("Shared/Ranked")
local Rivals=H.load("Shared/Rivals")
local Shop=H.load("Shared/Shop")
local Controls=H.load("Shared/Controls")
local sounds={};K.sound=function(what) table.insert(sounds,what) end
-- the live heads and the bodies: what is asked of them (they are filmed in Studio)
local cams,bodies={},{}
H.load("Client/FaceCam").new=function(parent,o)
	local c={view=Gui.new("ViewportFrame",parent),overlay=Gui.new("Frame",parent),o=o,steps=0}
	function c:watch(model) self.model=model end
	function c:express(mood) self.mood=mood end
	function c:step() self.steps+=1 end
	function c:clear() self.model=nil end
	table.insert(cams,c);return c
end
H.load("Client/FightBody").new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,posed=0,alive=true}
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:gone() self.alive=false end
	table.insert(bodies,b);return b
end
local dressed={}
Cast.rival=function(id) if not dressed[id] then local m=Gui.new("Model");m.Name=id;Gui.new("Part",m).Name="Head";dressed[id]=m end;return dressed[id] end
Cast.ready=function() return true end

local function window(w,h) Gui.view={X=w,Y=h};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function kits(points,record,more)
	local r=Ranked.new();r.rating=points;r.peak=points;r.games=40;r.wins=20
	local k={owned={Lion=true},selected="Lion",ranked=Ranked.view(r),ladder=Rivals.view(1,record,r,"ForgeStudio"),story={},ninja={}}
	for a,b in more or {} do k[a]=b end
	return k
end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code]},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function open(w,h,k,what)
	table.clear(frames);table.clear(keys);table.clear(bodies);table.clear(cams);hand(what or (if h<560 then "touch" else "keys"))
	local got={sent={},back=0,before={}}
	local p=D.new(window(w,h),nil,{send=function(s) table.insert(got.sent,s) end,back=function() got.back+=1 end,before=function(tab) table.insert(got.before,tab) end})
	p:show(k or kits(1262),"ladder");run(3)
	return p,p.part,got
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end end
local function hex(c) return "#"..string.upper(c:ToHex()) end
-- (what is written, not its label: in the middle of a wider one)
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function wall(p) local out={};for _,q in p.plates do if q.key and q.box.Visible then table.insert(out,q) end end;table.sort(out,function(a,b) return a.x.x<b.x.x end);return out end
local function names(p) local out={};for i,q in wall(p) do out[i]=q.key end;return table.concat(out," ") end

-- ------------------------------------------------------------------ the mock-ups
-- (the ladder the DESIGN drew: its five names, their points, their places; Sumi looked at)
local function drawn()
	local k=kits(1390)
	local rows={}
	for i,q in {{"riku",1310},{"sumi",1290},{nil,1262},{"jun",1244},{"yuki",1231}} do
		local r=Rivals.of(q[1])
		rows[i]={place=10+i,rating=q[2],id=q[1],me=q[1]==nil or nil,name=if r then r.name else "ForgeStudio",kit=r and r.kit,can=q[1] and true or nil,win=22,loss=-9}
	end
	k.ladder={place=13,of=33,next="sumi",why="climb",rows=rows}
	return k
end
test("the two mock-ups: the page's name and words, the rail, the five names, his rank, the one he looks at, the red",function()
	local said=Rivals.of("sumi").dare;Rivals.of("sumi").dare="You drop your guard."
	for _,s in {{"duels",1600,900,"keys"},{"duels-telephone",844,390,"touch"}} do
		local page,phone=s[1],s[4]=="touch"
		local p,w=open(s[2],s[3],drawn(),s[4])
		local rows=measures[page].calques
		local by,words={},{}
		for _,l in rows do
			if l.genre=="text" then words[(l.dans or "").."/"..l.mots]=l else local n=(l.dans or "").."/"..l.calque;by[n]=by[n] or l end
		end
		local function same(what,t,l,slack)
			assert(l,page..": the mock-up has no « "..what.." »")
			local b=text(t)
			local x,lx=b.x,l.x
			if l.cale=="milieu" then x,lx=b.x+b.w/2,l.x+l.l/2 end
			assert(math.abs(x-lx)<=(slack or 2) and math.abs(b.y+b.h/2-(l.y+l.h/2))<=2,string.format("%s « %s »: %.1f %.1f, the mock-up has %.1f %.1f",page,what,x,b.y+b.h/2,lx,l.y+l.h/2))
			assert(math.abs(t.TextSize-math.max(l.corps*1.21,13))<=1,page.." « "..what.." » is "..t.TextSize..", "..l.corps*1.21)
		end
		-- the page: its night, its name, its words, the way back
		assert(hex(p.ground.BackgroundColor3)==by["/la nuit"].couleur)
		local g=by["/coup de pinceau"];near("the brush",{x=Gui.box(p.brush).x,y=Gui.box(p.brush).y,w=Gui.box(p.brush).w},{x=g.x,y=g.y,w=g.l},2)
		g=by["/les cretes"];near("the ridges",Gui.box(p.ridges),{x=g.x,y=g.y,w=g.l,h=g.h},2)
		local n=by["/Lame DUELS"];local b=Gui.box(p.name.gui);assert(math.abs(b.x-n.x)<=2 and math.abs(p.name.width-n.l)<=n.l*.03,"its name")
		for i,q in p.tabWords do
			local l=words["/"..D.TABS[i].name]
			-- (the drawing's five words fit a phone too: the fifth stands after the four of the mock-up)
			if l then same(D.TABS[i].name,q.word,l,8);assert(hex(q.word.TextColor3)==l.couleur) else assert(phone and i==5) end
		end
		g=by["/trait"];b=Gui.box(p.under);near("under the word",{x=b.x,y=b.y,h=b.h},{x=g.x,y=g.y,h=g.h},2);assert(math.abs(b.w-g.l)<=6)
		if phone then
			g=by["/retour"];near("the way back",Gui.box(p.backDisc),{x=g.x,y=g.y,w=g.l},1.5);assert(not p.backKey.cap.Visible and not p.otherKey.cap.Visible)
		else
			same("Back",p.backWord,words["/Back"]);same("Look for a player instead",p.otherWord,words["/Look for a player instead"])
			local caps={};for _,l in rows do if l.calque=="touche" then table.insert(caps,l) end end
			near("B",Gui.box(p.backKey.cap),{x=caps[2].x,y=caps[2].y,w=28},1.5);near("Q",Gui.box(p.otherKey.cap),{x=caps[3].x,y=caps[3].y,w=28},1.5)
		end
		-- the wall
		g=by["/le rail"];near("the rail",Gui.box(w.rail),{x=g.x,y=g.y,w=g.l,h=g.h},1.5);assert(hex(w.rail.BackgroundColor3)==g.couleur)
		assert(names(w)=="riku sumi me jun yuki",names(w))
		for i,q in wall(w) do
			local who=({"Clumsy Riku","Sumi","You","Jun the Echo","Paper Yuki"})[i]
			local at="plaque de "..who
			-- (the linen's own picture, 160 x 400, has two points of air round it: what is drawn in it is 158 by 397.6)
			local c,l=Gui.box(q.cloth),by[at.."/pan de lin"]
			local kx,ky=c.w/160,c.h/400
			near(who..", the linen",{x=c.x+1.3*kx,y=c.y+1.1*ky,w=158*kx,h=397.6*ky},{x=l.x,y=l.y,w=l.l,h=l.h},if phone then 3.5 else 2)
			assert(hex(q.cloth.ImageColor3)==l.couleur and hex(q.shadow.ImageColor3)==by[at.."/ombre"].couleur,who.." is "..hex(q.cloth.ImageColor3))
			local o=Gui.box(q.shadow);near(who..", its shadow",{x=o.x-c.x,y=o.y-c.y},{x=4,y=7},.6)
			for k,cord in q.cords do local m=nil;local nth=0;for _,r in rows do if r.dans==at and r.calque=="cordon" then nth+=1;if nth==k then m=r end end end;near(who..", a cord",Gui.box(cord),{x=m.x,y=m.y,h=m.h},1.5) end
			g=by[at.."/galet"];near(who..", the disc",Gui.box(q.head.disc),{x=g.x,y=g.y,w=g.l},1.5)
			assert(hex(q.head.disc.ImageColor3)==(if q.me then "#2E427E" else "#8FA3DA"))
			local told=W.wrap(who,W.WRAP)
			for k,t in q.rows do assert(t.Visible==(told[k]~=nil));if told[k] then assert(t.Text==told[k]);same(told[k],t,words[at.."/"..told[k]]) end end
			same(q.rating.Text,q.rating,words[at.."/"..q.rating.Text]);same(q.place.Text,q.place,words[at.."/"..q.place.Text])
			assert(q.mine.Visible==(who=="You"))
			if q.mine.Visible then g=by[at.."/trait"];near("under his own",Gui.box(q.mine),{x=g.x,y=g.y,h=g.h},2) end
			assert(q.head.of and (q.head.of.me==true)==(who=="You"))
		end
		-- his rank
		assert(w.line.Text=="Chunin, 60 more to Jonin");same(w.line.Text,w.line,words["/Chunin, 60 more to Jonin"])
		local rule=if phone then "The two above you, the two below" else "You may fight the two above you and the two below"
		assert(w.under.Text==rule,w.under.Text);same(rule,w.under,words["/"..rule]);assert(hex(w.under.TextColor3)==words["/"..rule].couleur)
		assert(w.crest.gui.Visible==not phone)
		if not phone then g=by["/plaque Chunin"];b=Gui.box(w.crest.layers[1]);near("the plate he wears",{x=b.x+b.w/2,y=b.y+b.h/2},{x=g.x+g.l/2,y=g.y+g.h/2},2) end
		-- the one he looks at
		g=by["/son rival"];b=Gui.box(w.stage);near("the body",{x=b.x+b.w/2,y=b.y,h=b.h},{x=g.x+g.l/2,y=g.y,h=g.h},1.5);assert(b.w>=g.l*1.2,"no air for the arms")
		assert(#bodies==1 and bodies[1].model.Name=="sumi" and bodies[1].o.face=="smug" and bodies[1].seen==1 and bodies[1].o.bust and bodies[1].o.foot,"her body")
		g=by["ses mots/trait d'encre"];b=Gui.box(w.wash);near("the stroke under what she says",b,{x=g.x,y=g.y,h=g.h},1.5);assert(b.w>=g.l-1 and b.w<=g.l+40,b.w)
		local q=words["ses mots/« You drop your guard. »"]
		assert(w.words[1].Text=="“You drop your guard.”" and not w.words[2].Visible,w.words[1].Text);same("what she says",w.words[1],q)
		g=by["/Lame SUMI"];b=Gui.box(w.cap.gui);near("her name",{x=b.x,y=b.y},{x=if phone then 546 else 1056,y=if phone then 252 else 628},1.5);assert(math.abs(w.cap.width-g.l)<=g.l*.05,w.cap.width.." "..g.l)
		assert(w.sub.Visible==not phone)
		if not phone then
			assert(w.sub.Text=="Chunin, fights like the Perfect Brother",w.sub.Text);same("her style",w.sub,words["/Genin, fights like the Perfect Brother"])
			same("+22 or -9",w.stakes[1],words["ce qui se joue/+22 or -9"]);same("the purse",w.stakes[2],words["ce qui se joue/35 Ryō a win"])
			for i,name in {"icone trophy","icone shop"} do g=by["ce qui se joue/"..name];b=Gui.box(w.signs[i]);near(name,{x=b.x+b.w/2,y=b.y+b.h/2},{x=g.x+g.l/2,y=g.y+g.h/2},3) end
		else same("what it moves",w.stakes[1],words["/+22 or -9, 35 Ryō a win"]) end
		assert(w.stakes[1].Text==(if phone then "+22 or -9, 95 Ryō a win" else "+22 or -9"),w.stakes[1].Text)
		-- the red
		g=by["action : Challenge her/trait"];b=Gui.box(w.go_);near("the red",{x=b.x,y=b.y+b.h/2,w=b.w},{x=g.x,y=g.y+g.h/2,w=g.l},if phone then 7 else 12);assert(hex(w.go_.ImageColor3)==g.couleur)
		assert(w.goWord.Text=="Challenge Sumi",w.goWord.Text.." "..w.goFull.TextBounds.X.." "..w.go_.Size.X.Offset.." "..tostring(phone));q=words["action : Challenge her/Challenge her"];b=Gui.box(w.goWord)
		near("the red's word",{x=b.x+b.w/2,y=b.y+b.h/2},{x=q.x+q.l/2,y=q.y+q.h/2},2);assert(math.abs(w.goWord.TextSize-q.corps*1.21)<=1)
		assert(w.goKey.cap.Visible==not phone)
		if not phone then local c;for _,l in rows do if l.calque=="touche" then c=c or l end end;b=Gui.box(w.goKey.cap);assert(w.goKey.text.Text=="Enter" and math.abs(b.x+b.w-(c.x+c.l))<=2 and math.abs(b.y-c.y)<=1.5) end
		p:hide()
	end
	Rivals.of("sumi").dare=said
end)

-- ------------------------------------------------------------------ what it says
test("everything it says is the game's own: the rank, the wall's rule at every place, each of the thirty-two, what a win pays",function()
	for points=700,2400,17 do
		local k=kits(points)
		local rows=Board.ladderRows(k.ladder,W.N)
		local at=0;for i,r in rows do if r.me then at=i end end
		local up,down=0,0;for i,r in rows do if r.id and r.can then if i<at then up+=1 else down+=1 end end end
		assert(at>0 and #rows==W.N and up+down>=3,"at "..points.." he may fight "..up+down)
		local said=W.rule(rows)
		local COUNT={"one","two","three","four"}
		assert(string.find(said,"You may fight the ",1,true)==1 and (up==0 or string.find(said,"the "..COUNT[up].." above you",1,true)) and (down==0 or string.find(said,"the "..COUNT[down].." below",1,true)),points..": "..said)
		assert((up>0)==(string.find(said,"above",1,true)~=nil) and (down>0)==(string.find(said,"below",1,true)~=nil),said)
		if up==0 then assert(string.sub(said,-9)=="below you",said) end
		local short=W.rule(rows,true);assert(string.sub(short,1,4)=="The " and #short<=34,short)
		local r=Ranked.rank(points)
		assert(W.rank(k)==(if r.id=="Kage" then "Kage, the highest there is" else F.named(r.name)..", "..(Ranked.Ranks[r.index+1].from-points).." more to "..F.named(Ranked.Ranks[r.index+1].name)),W.rank(k))
		for _,row in rows do if row.id then
			local a=W.about(k.ladder,row)
			-- what the server pays for that win (Server/Progression.duelEnded), and what the fight moves
			assert(a.ryo==Shop.duelRyo({won=true,ranked=Ranked.rank(row.rating).win}) and a.ryo>=Shop.Ryo.Finished+Shop.Ryo.Won+Ranked.Ranks[1].win,a.name.." "..a.ryo)
			assert(a.points=="+"..row.win.." or -"..-row.loss and a.can==row.can)
		end end
	end
	for _,r in Rivals.LIST do
		local a=W.about({next="nobody",why="climb"},{id=r.id,name=r.name,kit=r.kit,rating=r.rating,can=true,win=10,loss=-10})
		assert(a.words==(Rivals.line(r.id,"dare",0,H.load("Shared/Banter"))) and a.words~="" and string.find(a.sub,", fights like the ",1,true),r.id..": "..a.sub)
		-- (before the face: no row longer than the mock-up's own, two at most)
		local said=K.even(a.words,W.SAY)
		assert(#said<=2,r.id.." says it in "..#said.." rows")
		for _,row in said do assert((utf8.len(row) or 99)<=24,r.id.." goes over the face: "..row) end
		assert(#W.wrap(F.named(r.name),W.WRAP)<=3)
		assert(Cast.FACE_OF[r.id] or table.find(Cast.FACE[r.temper],Cast.face(r.id)),r.id);assert(Cast.WAYS[Cast.stand(r.id)],r.id)
	end
	local a=W.about({next="koi",why="revenge"},{id="koi",name="MADAM KOI",kit="Mirage",rating=1300,can=true,win=1,loss=-1});assert(a.sub=="You lost to them last time" and a.name=="Madam Koi")
	a=W.about({next="nao",why="climb"},{id="koi",name="MADAM KOI",kit="Mirage",rating=1300,can=false,win=1,loss=-1});assert(a.sub=="Too far on the ladder for now" and not a.can)
	-- (it is the next one he lost to, nobody else)
	a=W.about({next="nao",why="revenge"},{id="koi",name="MADAM KOI",kit="Mirage",rating=1300,can=true,win=1,loss=-1});assert(string.find(a.sub,", fights like the ",1,true),a.sub)
	-- a name in rows: the DESIGN's cut, and a long word at its dash
	for t,want in {["Clumsy Riku"]="Clumsy|Riku",["Jun the Echo"]="Jun the|Echo",["Nine-finger Ito"]="Nine-|finger|Ito",["Mimi No-miss"]="Mimi|No-miss",["You"]="You",["Twin Shadow Ao"]="Twin|Shadow|Ao"} do local got=table.concat(W.wrap(t,W.WRAP),"|");assert(got==want or t=="Twin Shadow Ao" and got=="Twin|Shadow Ao",t..": "..got) end
	-- a stand is a pose of the book: his own four, over a body at rest
	for way in Cast.WAYS do local p=Cast.pose(way);for _,j in {"Waist","Neck","RightShoulder","LeftShoulder","RightElbow","LeftElbow"} do assert(p[j],way..": "..j) end end
	assert(math.abs(select(2,Cast.pose("calm").Neck:ToEulerAnglesYXZ())-math.rad(16))<1e-4)
	assert(#Cast.moves("sumi")==2 and Cast.moves("sumi")[2][2]<=.5)
end)

test("the lens: a body is filmed from the top of the head down, a head with its shoulders",function()
	local Body,Face=H.load("Client/FightBody"),H.load("Client/FaceCam")
	local V=roblox.Vector3.new
	for _,part in {.5,W.PART,1} do
		local mid,size=Body.bust(V(1,3,2),V(4.4,5.6,1.8),part)
		assert(math.abs(mid.Y+size.Y/2-(3+5.6/2))<1e-4 and math.abs(size.Y-5.6*part)<1e-4 and mid.X==1 and mid.Z==2 and size.X<=size.Y+1e-4,"the top of the head is lost")
	end
	local head=Gui.new("Part");head.CFrame=roblox.CFrame.new(0,4,0)
	local close,far=Face.lens(head,nil,0).Position,Face.lens(head,nil,0,Cast.FAR).Position
	assert(math.abs(far.Z/close.Z-Cast.FAR)<.02 and math.abs(far.Y-close.Y)<1e-4,"the shoulders are out of the picture")
	-- what fits in the disc: a head of 1.2, a chest of 2
	local across=2*Face.DISTANCE*Cast.FAR*math.tan(math.rad(Face.FOV)/2);assert(across>2.6 and across<3.4,across)
end)

-- ------------------------------------------------------------------ what moves
test("he looks at another: the name comes down, the rest of the page is about them, one body at a time",function()
	local p,w=open(1600,900,kits(1262))
	local first=w.pick;assert(first=="koi" and w.at[2].big.x==1 and w.at[1].big.x==0)
	assert(w.goWord.Text=="Challenge Madam Koi" or w.goWord.Text=="Challenge");local redSize=w.go_.Size
	table.clear(sounds)
	w.at[4].button.Activated:Fire();assert(w.pick=="ito" and #sounds==1 and sounds[1]=="wood");run(.22)
	assert(w.at[4].big.x>.9 and w.at[2].big.x<.1,w.at[4].big.x.." "..w.at[2].big.x);run(.9)
	-- (« Nine-finger Ito » has no room in the red: it is said right above, in large)
	assert(w.goWord.Text=="Challenge" and w.go_.Size==redSize and w.words[1].Text=="“Nine fingers." and w.words[2].Visible and w.words[2].Text=="Still enough for you.”",w.words[1].Text.." "..w.words[2].Text)
	assert(#bodies==2 and bodies[2].model.Name=="ito" and bodies[2].holder.Visible and not bodies[1].holder.Visible and bodies[2].seen==1)
	-- the same again: nothing; himself: nothing
	w.at[4].button.Activated:Fire();w.at[3].button.Activated:Fire();assert(#sounds==1 and w.pick=="ito" and not w.at[3].button.Active and not w.at[3].button.Selectable)
	-- back to the first: her body was kept
	press("Left");assert(w.pick=="koi","his own name is passed over: "..tostring(w.pick));run(1);assert(#bodies==2 and bodies[1].holder.Visible and not bodies[2].holder.Visible)
	press("Left");press("Left");assert(w.pick=="ashi");press("Right");press("Right");press("Right");press("Right");press("Right");assert(w.pick=="tetsu")
	-- closed, the bodies go; opened again, whoever is next for him
	p:hide();for _,b in bodies do assert(not b.alive) end;assert(not p.root.Visible and not p.ground.Visible and not p:shown())
	p:show(kits(1262),"ladder");run(1);assert(w.pick=="koi")
end)
-- (the server's own record after a duel: Shared/Rivals.record)
local function after(points,id,won)
	local record=Rivals.new();local r=Ranked.new();r.rating=points;r.games=40
	local move=nil;for _,row in Rivals.view(1,record,r,"x").rows do if row.id==id then move=if won then row.win else row.loss end end
	Rivals.record(record,1,id,won,move)
	return kits(points+move,record)
end
-- (points from which a win over the one just above him is worth one place, no more; the names are this week's)
local FROM=nil
for points=1100,1400 do
	local was=kits(points).ladder;local foe=nil;for i,r in was.rows do if r.me then foe=was.rows[i-1] end end
	local now=after(points,foe.id,true).ladder;local under=nil;for i,r in now.rows do if r.me then under=now.rows[i+1] end end
	if now.place==was.place-1 and under.id==foe.id then FROM=points;break end
end
assert(FROM,"no such place on the ladder")
test("back from a win he takes the place of whoever he beat, under his eyes; then the wall comes back around him",function()
	for _,s in {{1600,900},{844,390}} do
		local p,w=open(s[1],s[2],kits(FROM))
		-- (who hangs there is this week's: the two above him, him, the two below)
		local a,foe,_,c,d=table.unpack(string.split(names(w)," "))
		assert(names(w)==table.concat({a,foe,"me",c,d}," "),names(w))
		local later=after(FROM,foe,true)
		local ends={};for i,r in Board.ladderRows(later.ladder,W.N) do ends[i]=W.key(r) end;ends=table.concat(ends," ")
		assert(string.find(ends,a.." me "..foe.." "..c,1,true),"before: "..names(w)..", after: "..ends..", from "..FROM)
		p:hide();table.clear(sounds)
		p:show(later,"ladder")
		run(.5);assert(names(w)==table.concat({a,foe,"me",c,d}," ") and w.act==1,"before: "..names(w))
		for _,q in w.plates do assert(q.big.x<.01,"a name comes down before the wall is his again") end
		run(.3);assert(w.act==2 and table.concat(sounds," ")=="open paper",table.concat(sounds," "))
		local mine;for _,q in w.plates do if q.me then mine=q end end
		assert(mine.box.Position.Y.Offset>p.L.px((if s[2]<560 then W.PHONE else W.WIDE).top)+3 and mine.box.ZIndex>3,"he passes behind")
		local now=later.ladder.rows;for _,r in now do if r.me then now=r;break end end
		run(.4);assert(names(w)==table.concat({a,"me",foe,c,d}," ") and mine.rating.Text==tostring(now.rating) and now.rating>FROM and mine.place.Text=="No. "..now.place,names(w).." "..mine.rating.Text)
		run(.2);local n=0;for _,q in w.plates do if q.box.Visible then n+=1 end end;assert(n==6,"one comes, one goes: "..n)
		run(1.2);assert(names(w)==ends and w.act==3 and w.pick==a and #wall(w)==5,names(w).." "..tostring(w.pick))
		assert(#wall(w)==5 and w.at[2].big.x==1)
		-- each hangs where the mock-up hangs it, whatever way it came
		for i,q in wall(w) do assert(math.abs(q.x.x-(w.left+(i-1)*w.step_+p.L.px((if s[2]<560 then W.PHONE else W.WIDE).size[1])/2))<.5) end
		-- opened again: nothing moves any more
		p:hide();p:show(after(FROM,foe,true),"ladder");assert(w.act==3);run(.3);assert(names(w)==ends)
	end
	-- a loss: they stay, or he goes down, and it says so in wood
	local p,w=open(1600,900,kits(FROM));local foe,under=w.at[2].key,w.at[4].key;p:hide();table.clear(sounds)
	local k=after(FROM,under,false);p:show(k,"ladder");run(3)
	assert(w.act==3 and w.pick==under and w.about_.why=="You lost to them last time" and not table.find(sounds,"paper"),w.pick)
	-- the page is open when the news comes
	local later=after(FROM,foe,true);local ends={};for i,r in Board.ladderRows(later.ladder,W.N) do ends[i]=W.key(r) end;ends=table.concat(ends," ")
	p,w=open(1600,900,kits(FROM));p:refresh(later);assert(w.act==0 or w.act==1);run(3);assert(names(w)==ends)
	-- less movement: at once
	K.reduced=function() return true end
	p,w=open(1600,900,kits(FROM));p:hide();p:show(later,"ladder");run(.1);assert(w.act==3 and names(w)==ends,names(w))
	K.reduced=function() return false end
end)
test("the plan of the wall, on two thousand fights: nobody at the same place, nobody lost, he goes up when he wins",function()
	local seed=7
	local function random(n) seed=(seed*1103515245+12345)%2147483648;return seed//65536%n+1 end
	local rose,still=0,0
	for _=1,2000 do
		local points=780+random(1500)
		local record=Rivals.new();local r=Ranked.new();r.rating=points;r.games=40
		local view=Rivals.view(1,record,r,"x")
		local rows=Board.ladderRows(view,W.N)
		local can={};for _,q in rows do if q.id and q.can then table.insert(can,q) end end
		local foe=can[random(#can)];local won=random(2)==1
		Rivals.record(record,1,foe.id,won,if won then foe.win else foe.loss);r.rating+=if won then foe.win else foe.loss
		local later=Board.ladderRows(Rivals.view(1,record,r,"x"),W.N)
		local was,now={},{}
		for i,q in rows do was[i]={W.key(q),q.place} end;for i,q in later do now[i]={W.key(q),q.place} end
		local plan,moved,up=W.plan(was,now)
		for act=1,3 do
			local seen={}
			for key,c in plan do if c[act] then assert(not seen[c[act]],"two at the place "..c[act].." of act "..act);seen[c[act]]=key end end
			for i=1,W.N do assert(seen[i],"nobody at the place "..i.." of act "..act) end
		end
		for i,q in was do assert(plan[q[1]][1]==i) end;for i,q in now do assert(plan[q[1]][3]==i) end
		assert(plan.me[1] and plan.me[2] and plan.me[3])
		if won then assert(plan.me[2]<=plan.me[1],"he won and goes down") else assert(plan.me[2]>=plan.me[1],"he lost and goes up") end
		assert(up==(plan.me[2]<plan.me[1]));if up then rose+=1 end;if not moved then still+=1 end
	end
	assert(rose>300 and still>300,"rose "..rose..", still "..still)
	local plan,moved=W.plan(nil,{{"a",1},{"me",2}});assert(not moved and plan.a[1]==1 and plan.me[3]==2)
	-- (the one he beat is no longer near him, and nothing new is known of them: he stands where they stood, before them)
	plan=W.plan({{"a",3},{"x",5},{"me",6}},{{"a",3},{"me",5},{"b",7}});assert(plan.me[2]==2 and plan.x[2]==3 and plan.a[2]==1,"he stays under the one he beat: "..tostring(plan.me[2]))
end)

-- ------------------------------------------------------------------ what it does
test("what it sends: the one he looks at, or whoever is looking for a duel; nothing without a kit, too far, or while it comes",function()
	local p,w,got=open(1600,900,kits(1262))
	press("Return",true);assert(#got.sent==0,"typed in the chat")
	press("Return");assert(#got.sent==1 and got.sent[1][1]=="Rival" and got.sent[1][2].id=="koi")
	w.at[5].button.Activated:Fire();run(.3);w.button.Activated:Fire();assert(#got.sent==2 and got.sent[2][2].id=="tetsu")
	press("Q");assert(got.sent[3][1]=="Queue" and got.sent[3][2].player=="Lion");p.otherButton.Activated:Fire();assert(#got.sent==4)
	press("Escape");p.backButton.Activated:Fire();assert(got.back==2)
	-- the word that leads elsewhere, « Tournament » (the others are its own: tests/DuelEight, tests/DuelPeople, tests/DuelTables);
	-- (31/12) a pad's shoulders pass over it
	for i,q in p.tabWords do if q.id~="players" and q.id~="ranks" and q.id~="rivals" then q.button.Activated:Fire() end end;assert(table.concat(got.before," ")=="cup" and p.tab=="ladder",table.concat(got.before," "))
	table.clear(got.before);local round={};for _=1,4 do p:turn(1);table.insert(round,p.tab) end;assert(table.concat(round," ")=="rivals players ranks ladder" and #got.before==0,table.concat(round," "));p:turn(-1);assert(p.tab=="ranks" and p.part.name=="Tables");p:turnTo("ladder");run(.1)
	-- too far
	local k=kits(2300);p,w,got=open(1600,900,k);assert(w.rows[5].can==false);w:choose(w.rows[5].id);run(1)
	press("Return");w.button.Activated:Fire();assert(#got.sent==0 and w.goWord.Text=="Climb closer first" and not w.button.Active and w.go_.ImageTransparency>.4 and not w.goKey.cap.Visible)
	assert(w.at[5].rating.TextTransparency>.4 and w.at[4].rating.TextTransparency<.01)
	-- the ladder is not there yet; then it is
	k=kits(1262);local ladder=k.ladder;k.ladder=nil;p,w,got=open(1600,900,k)
	assert(w.line.Text=="The ladder is coming…" and w.under.Text=="" and #wall(w)==0 and not w.cap.gui.Visible and not w.stakes[1].Visible and not w.wash.Visible and not w.button.Active);press("Return");assert(#got.sent==0)
	k=table.clone(k);k.ladder=ladder;p:refresh(k);run(2);assert(#wall(w)==5 and w.cap.gui.Visible and w.button.Active and w.line.Text=="Chunin, 188 more to Jonin")
	-- nobody's kit yet
	k=kits(1000,nil,{owned={},needStarter=true});p,w,got=open(1600,900,k);press("Return");press("Q");w:second();assert(#got.sent==0 and w.goWord.Text=="Choose your inspiration first" and not p.otherWord.Visible and not p.otherButton.Visible)
	p,w,got=open(844,390,k,"touch");assert(not w.look.Visible and not w.lookLine.Visible and not w.lookButton.Visible,"« Look for a player instead » without a kit");w.lookButton.Activated:Fire();assert(#got.sent==0);hand("keys")
	-- what the server answers
	p,w,got=open(1600,900,kits(1262));p:notice("WAIT A MOMENT");run(.1);assert(w.under.Text=="Wait a moment",w.under.Text)
end)
test("keys, a pad, a finger: each its own, and a pad challenges whoever it stands on",function()
	local p,w,got=open(1600,900,kits(1262),"pad")
	assert(p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y") and w.goKey.text.Text==Controls.padText(Controls.PadLabel.Jump) and w.goKey.cap.Visible)
	w.at[4].button.SelectionGained:Fire();assert(w.pick=="ito");w.at[4].button.Activated:Fire();assert(#got.sent==1 and got.sent[1][2].id=="ito")
	w.at[1].button.Activated:Fire();assert(w.pick=="ashi" and #got.sent==1);press("ButtonY");assert(got.sent[2][1]=="Queue")
	hand("keys");run(.1);assert(w.goKey.text.Text=="Enter" and p.backKey.text.Text=="B")
	w.at[1].button.Activated:Fire();assert(#got.sent==2,"a second click on a name starts a duel")
	-- a finger: no key; the other way to a duel is a word under his rank
	p,w,got=open(844,390,kits(1262),"touch");assert(not w.goKey.cap.Visible and not p.backKey.cap.Visible and w.look.Visible and w.look.Text=="Look for a player instead")
	w.lookButton.Activated:Fire();assert(got.sent[1][1]=="Queue");p.backButton.Activated:Fire();assert(got.back==1)
	assert(p.backDisc.Visible and p.chevron.Visible,"a phone has no way out in sight")
	p,w=open(1194,834,kits(1262),"touch");assert(not w.goKey.cap.Visible and not p.backKey.cap.Visible and not p.otherKey.cap.Visible and p.otherWord.Visible and not w.look.Visible,"a tablet")
end)
test("at every window, whoever hangs there: nothing leaves the screen or lies on something else, a thumb finds every button",function()
	local seen={}
	for _,s in {{1600,900,0},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{667,375,104},{568,320,104},{932,430,104}} do
		bar=s[3]
		local p,w=open(s[1],s[2],kits(1262))
		local phone=p.L.phone
		local where=s[1].."x"..s[2]
		-- the page's own: its name, its words, and Roblox's buttons
		local x=math.max(0,bar)
		if s[1]==2560 then assert(w.step_>p.L.px(W.WIDE.step)+8,"a wide window, and the names stay together") elseif s[1]==1600 then assert(math.abs(w.step_-184)<.01) end
		local b=Gui.box(p.name.gui);if b.y<58 then assert(b.x>=x,where..": its name under Roblox's buttons") end
		local before=if phone then b.x+p.name.width else 0
		for i,q in p.tabWords do local t=text(q.word);assert(t.x>=before+4 and t.x+t.w<=s[1]-6,where..": « "..q.word.Text.." »");before=t.x+t.w;assert(q.button.AbsoluteSize.Y>=44 and q.button.AbsolutePosition.X<=t.x and q.button.AbsolutePosition.X+q.button.AbsoluteSize.X>=t.x+t.w) end
		for points=780,2300,55 do
			p:refresh(kits(points));w.planAt=clock-9;run(.4)
			for _,r in w.rows do if r.id and not seen[where..r.id] then
				seen[where..r.id]=true
				w:choose(r.id);w.since=clock-2;run(2/60);w.since=clock-2;p.t1=clock-9;run(8/60)
				for _=1,30 do for _,q in w.plates do K.spring(q.big,if q.id==w.pick then 1 else 0,.1,.1) end end;w.rest=false;run(1/60)
				local at=where.." "..r.id
				-- what is told of them stays right of the wall, on the screen, and clear of the rest
				local left=Gui.box(w.rail);local limit=left.x+left.w
				local name=Gui.box(w.cap.gui);assert(name.x>=limit-2 and name.x+w.cap.width<=s[1]-6,at..": the name ends at "..name.x+w.cap.width)
				local boxes={}
				local function add(what,t) if t.Visible and t.Text~="" then local q=text(t);table.insert(boxes,{what,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
				for i,t in w.words do add("words "..i,t) end
				add("sub",w.sub);add("points",w.stakes[1]);add("ryo",w.stakes[2]);add("the red",w.goWord);add("rank",w.line);add("rule",w.under);add("look",w.look);add("back",p.backWord);add("other",p.otherWord)
				table.insert(boxes,{"name",name.x,name.y+p.L.px(2),name.x+w.cap.width,name.y+w.cap.cap})
				if w.goKey.cap.Visible then local q=Gui.box(w.goKey.cap);table.insert(boxes,{"key",q.x,q.y,q.x+q.w,q.y+q.h}) end
				for i,m in boxes do
					assert(m[2]>=0 and m[4]<=s[1] and m[3]>=0 and m[5]<=s[2],at..": « "..m[1].." » leaves the screen")
					for j=i+1,#boxes do local n=boxes[j];assert(m[4]<=n[2]+.5 or n[4]<=m[2]+.5 or m[5]<=n[3]+.5 or n[5]<=m[3]+.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],n[1],n[2],n[3],n[4],n[5])) end
				end
				local go=Gui.box(w.button);assert(go.h>=48 and go.x>=limit-60 and go.x+go.w<=s[1]+4,at..": the red begins at "..go.x)
				-- on the wall: what is written stays on its linen, in order, readable
				for _,q in wall(w) do
					local c=Gui.box(q.cloth);local y=c.y
					for _,t in {q.rows[1],q.rows[2],q.rows[3],q.rating,q.place} do if t.Visible then
						local m=text(t);assert(m.w<=c.w+(if phone then 2 else 0) and m.y+m.h*.14>=y-.5 and t.TextSize>=13,string.format("%s: « %s » on %s: %.0f wide of %.0f, at %.0f after %.0f",at,t.Text,q.key,m.w,c.w,m.y+m.h*.14,y));y=m.y+m.h*.8
					end end
					assert(y<=c.y+c.h and c.y+c.h<=Gui.box(w.line).y+2 or not phone,at..": his rank under a name")
					assert(q.button.AbsoluteSize.X>=44 and q.button.AbsoluteSize.Y>=44)
				end
			end end
		end
	end
	bar=0
	local n=0;for _ in seen do n+=1 end;assert(n>=11*32,"only "..n.." of them were looked at")
end)
test("what it cannot know at once: a word's true width comes a frame late; a long number, a long name, a narrow window",function()
	local p,w=open(1600,900,kits(1262))
	run(1);assert(w.rest and p.laid)
	w.told_="another width";w:step(5,1/60);assert(p.laid==nil,"it is not laid again");run(.1);assert(p.laid and w.told_==w:seal())
	-- « +22 or -9 » as long as it can be: the purse stands past it
	local where=w.signs[2].Position.X.Offset
	w.about_.points="+1284 or -1284";p.laid=nil;run(2/60)
	assert(w.signs[2].Position.X.Offset>=w.stakes[1].Position.X.Offset+w.stakes[1].TextBounds.X+10 and w.signs[2].Position.X.Offset>where,"the purse lies on the points")
	-- a name wider than its linen is written smaller, never under what can be read
	local q=w.at[2];local z=q.rows[1].TextSize
	q.told.name="WWWWWWWWWWW";q.laid=nil;w:hang(q,1,1)
	assert(q.rows[1].TextSize<z and q.rows[1].TextSize>=K.LEAST.read and q.rows[1].TextBounds.X<=Gui.box(q.cloth).w,"« "..q.rows[1].Text.." » leaves its linen: "..q.rows[1].TextBounds.X)
	-- the five words, where there is no room for the drawing's own steps
	local wide={120,90,100,80,90}
	local free,tight=D.steps(100,wide,11,40,1600),D.steps(100,wide,11,40,640)
	assert(free[5]+wide[5]>640 and tight[5]+wide[5]<=640+.5,"the last word leaves the window: "..tight[5]+wide[5])
	for i=2,5 do assert(tight[i]>=tight[i-1]+wide[i-1]+7.9,"two words on each other") end
end)
test("still, a frame writes nothing but the living; opened again and again it makes nothing more",function()
	local p,w=open(1600,900,kits(1262))
	local function count() local n=0;local function all(o) for _,c in o:GetChildren() do n+=1;all(c) end end;all(p.root);all(p.ground);return n end
	run(1)
	local turns,posed=cams[1].steps,bodies[1].posed
	local place,one=w.at[1].box.Position,roblox.UDim2.fromOffset(1,1)
	w.at[1].box.Position=one;w.goWord.TextTransparency=.5;p.brush.ImageTransparency=.5;p.tabWords[1].word.TextTransparency=.5;w.at[2].cloth.Size=one
	run(1)
	assert(w.at[1].box.Position==one and w.goWord.TextTransparency==.5 and p.brush.ImageTransparency==.5 and p.tabWords[1].word.TextTransparency==.5 and w.at[2].cloth.Size==one,"it writes the same thing again every frame")
	assert(cams[1].steps-turns>=10 and cams[1].steps-turns<=18,"a head is looked at "..cams[1].steps-turns.." times a second");assert(bodies[1].posed-posed>=55)
	p:refresh(kits(1262));run(.1);assert(w.at[1].box.Position==place and w.goWord.TextTransparency<.01 and w.at[2].cloth.Size~=one,"it does not come back right")
	local n=count()
	for _=1,6 do p:hide();p:show(kits(1262),"ladder");run(1.2) end
	assert(count()<=n+4,"it grows: "..n.." then "..count())
	assert(cams[1].o.far==Cast.FAR and cams[1].o.turn==Cast.TURN)
	p:hide();turns=cams[1].steps;run(1);assert(cams[1].steps==turns,"a closed page films heads")
end)

-- ------------------------------------------------------------------ who holds it
test("the board holds it: behind the switch, every word is his, none of the page before; back goes where he came from",function()
	Config.UI4=true
	table.clear(frames);table.clear(keys);hand("keys")
	-- (the pages of the tests before this one are still up, and over it)
	local Kit=H.load("Client/PageKit");while Kit.top() do Kit.top().open=false end
	local sent={}
	local gui=window(1600,900)
	local ui=setmetatable({gui=gui},{__index=UI})
	local b=Board.new(UI.kit,gui,function(a,d) table.insert(sent,{a,d}) end,ui)
	b:show(kits(1262),"ladder");run(1)
	assert(b.leaf and b.leaf:shown() and b:shown() and not b.root.Visible and b.path==nil)
	-- (31/12, François: « je veux pas de mix entre l'ancien style de menu et le nouveau ») no word of it leads to the page before:
	-- the tournament has its own (Client/CupEntry; the village's: tests/DuelEight)
	for _,id in {"rivals","players","ranks","ladder"} do for _,q in b.leaf.tabWords do if q.id==id then q.button.Activated:Fire() end end;run(.2);assert(b.leaf:shown() and b.leaf.tab==id and not b.root.Visible,id) end
	b:turn(1);assert(b.leaf.tab=="rivals" and not b.root.Visible);b:turn(-1);assert(b.leaf.tab=="ladder" and b.leaf:shown() and not b.root.Visible)
	local entered=nil;ui.cupEntry={show=function(_,kit) entered=kit end,shown=function() return false end}
	b:goTo("cup");assert(entered=="Lion" and not b:shown() and not b.root.Visible,"« Tournament » opens the page before");entered=nil;b:show(kits(1262),"cup");assert(entered=="Lion" and not b.root.Visible);b:show(kits(1262),"ladder");run(.3)
	-- a pad's B, once; the village, since he came from there
	press("ButtonB");assert(not b:shown() and not b.leaf:shown() and not b.root.Visible)
	-- from his path: back to it, then to the village
	b:show(kits(1262));assert(b.path and b.path:shown());b.path.otherButton.Activated:Fire();run(.5);assert(b.leaf:shown() and not b.path:shown())
	b.leaf.backButton.Activated:Fire();assert(b.path:shown() and not b.leaf:shown());press("ButtonB");assert(not b:shown())
	-- another word, opened from his path: a pad's B goes back to it too
	b:show(kits(1262));b.path.otherButton.Activated:Fire();run(.3);b.leaf.tabWords[2].button.Activated:Fire();assert(b.leaf.tab=="rivals")
	press("ButtonB");assert(b.path:shown() and not b.leaf:shown() and not b.root.Visible,"B leaves his path behind");press("ButtonB");assert(not b:shown())
	-- his fight goes, the page goes
	b:show(kits(1262),"ladder");run(1);press("Return");assert(#sent==1 and sent[1][1]=="Rival" and not b:shown())
	-- the news and the refusals reach whichever is open
	b:show(kits(1262),"ladder");b:refresh(kits(1390));run(.2);assert(b.leaf.part.line.Text=="Chunin, 60 more to Jonin");b:notice("FINISH YOUR DUEL FIRST");run(.1);assert(b.leaf.part.under.Text=="Finish your duel first",b.leaf.part.under.Text);b:hide()
	-- the first duel, and no kit (31/12: no card of before any more): the eight, where he chooses
	local k=kits(1000,nil,{owned={}});b:show(k);assert(b.leaf:shown() and b.leaf.tab=="rivals" and not b.root.Visible,b.leaf.tab);b:hide()
	Config.UI4=nil
	local old=Board.new(UI.kit,window(1600,900),function() end,ui);old:show(kits(1262),"ladder");assert(old.root.Visible and old.leaf==nil,"behind the switch, and there")
	Config.UI4=true
end)
test("what is pressed for a word: as far as the middle of what separates two, a short one takes what its neighbours can spare",function()
	local D=H.load("Client/DuelPage")
	-- room for everyone: the middles, and twelve at each end
	local c=D.shares({100,200,320},{60,70,50},44);assert(c[0]==88 and c[1]==180 and c[2]==295 and c[3]==382)
	-- a short one in the middle takes of both, never their letters, and leaves them a thumb
	c=D.shares({100,170,200},{60,20,60},44);assert(c[1]>=161 and c[2]<=199 and c[2]-c[1]>=37.9 and c[1]-c[0]>=44 and c[3]-c[2]>=44,c[1].." "..c[2])
	-- the last one, short too, goes up to twice as far outside so that it can give
	c=D.shares({265,324,376,448,481},{45,37,57,19,21},44);for i=1,5 do assert(c[i]-c[i-1]>=43.9,i..": "..c[i]-c[i-1]) end;assert(c[5]<=481+21+24 and c[3]>=434 and c[4]<=480)
	-- the first the same way; one alone
	c=D.shares({100,130,200},{14,60,60},44);assert(c[1]-c[0]>=43.9 and c[0]>=76 and c[1]<=129);c=D.shares({50},{10},44);assert(c[1]-c[0]>=43.9 and c[0]>=26 and c[1]<=84)
	-- nothing to spare: nobody goes under what he had
	c=D.shares({0,30,60},{20,20,20},44);for i=1,3 do assert(c[i]-c[i-1]>=20 and c[i-1]<=(i-1)*30 and c[i]>=(i-1)*30+20) end
end)

print("PASS "..passed.." checks of the duels' page")
