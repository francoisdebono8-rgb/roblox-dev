-- (DEV 27/12, the DESIGN's V8) « Players », a word of the duels' page (Client/DuelPeople, in Client/DuelPage): who is online now.
-- Made for real on stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: joueurs and
-- its phone); then its rules: what is said of each, who can be asked, nobody moves under his eyes, six at a time, what it sends
-- and what it answers, keys, pad and finger, how a long name fits; and the lobby behind it (Client/LobbyPanel), for real.
-- How it looks: tools/ui/dessine.py enligne@1600x900 (ND_UI_CAS=attente, vide, onze, longs, occupe, muet, dit), and Studio.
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
local bar=0
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local last={Name="Keyboard"}
env.workspace.CurrentCamera=Gui.new("Camera")
env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(1600,900)
local me=Gui.new("Model");Gui.new("Part",me).Name="Head"
local asked={} -- (the bodies Roblox was asked for)
local refuse=false
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end},GetPlayerByUserId=function() return nil end,
		GetHumanoidDescriptionFromUserId=function(_,id) table.insert(asked,id);if refuse then error("no such user") end;return {id=id} end,
		CreateHumanoidModelFromDescription=function(_,d) local m=Gui.new("Model");m.Name="Guest"..d.id;Gui.new("Part",m).Name="Head";return m end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,KeyboardEnabled=true,InputBegan={Connect=function(_,fn) table.insert(keys,fn) end},GetLastInputType=function() return last end} end
	if name=="Lighting" then return Gui.new("Frame") end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=setmetatable({},{__index=function(_,k) return if k=="Min" then {X=bar,Y=0} else {X=1600,Y=58} end})},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" or name=="StarterGui" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local I=H.load("Client/Ink")
local D=H.load("Client/DuelPage")
local P=H.load("Client/DuelPeople")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Poster=H.load("Client/FightPoster")
local Ranked=H.load("Shared/Ranked")
local C=I.C
Config.UI4=true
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
local here={}
local function body(id) if not here[id] then local m=Gui.new("Model");m.Name="Body"..id;Gui.new("Part",m).Name="Head";here[id]=m end;return here[id] end
local lobby
Cast.player=function(id) for _,e in lobby.players do if e.id==id and e.here then return body(id) end end return nil end
local photos={}
Cast.photo=function(id,done) table.insert(photos,id);done("photo"..id) end

-- the mock-up's own six
local function six()
	return {
		{id=11,name="Mimi_Lune",fighter="GentleFist",state="free",friend=true,here=true,rating=1150,run=7},{id=12,name="xX_Pogo_Xx",fighter="Leaf",state="free",here=true,rating=980,run=1},
		{id=13,name="HanaTheCat",fighter="Mirage",state="free",friend=true,here=false,rating=1320,run=2},{id=14,name="BigGoro77",fighter="Sand",state="duel",here=true,rating=1702,run=0},
		{id=15,name="nao.exe",fighter="Legion",state="free",here=true,rating=1688,run=4},{id=16,name="sleepy_nobu",fighter="Copycat",state="free",dnd=true,here=false,rating=1010,run=0}}
end
local function more(n) local l=six();for i=7,n do l[i]={id=10+i,name="Ninja_"..i,fighter="Lion",state="free",here=i%2==0,rating=1000+i,run=i} end return l end
local function kits(o) local r=Ranked.new();local k={owned={Lion=true},selected="Lion",ranked=Ranked.view(r),story={},ninja={}};for a,b in o or {} do k[a]=b end;return k end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,typed) H.frame();for _,fn in keys do fn({KeyCode=Enum.KeyCode[code]},typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function window(w,h) Gui.view={X=w,Y=h};env.workspace.CurrentCamera.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function open(w,h,list,what,k)
	table.clear(frames);table.clear(keys);table.clear(bodies);table.clear(cams);table.clear(sounds);table.clear(photos);hand(what or (if h<560 then "touch" else "keys"))
	lobby={players=list or six(),dnd=false,blocked={},sent={},ui={player="Lion"},listens=0}
	function lobby:send(q) table.insert(self.sent,q) end
	function lobby:listen(fn) self.fn=fn;self.listens+=1 end
	local got={sent={},back=0,before={},gone=0}
	local p=D.new(window(w,h),nil,{send=function(s) table.insert(got.sent,s) end,back=function() got.back+=1 end,before=function(tab) table.insert(got.before,tab) end,
		lobby=function() return lobby end,gone=function() got.gone+=1 end})
	p:show(k or kits(),"players");lobby.fn("list");run(1.6)
	return p,p.part,got
end
local function news(list) lobby.players=list;lobby.fn("list");run(1/60) end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) assert(math.abs(got-want)<=(slack or 1.5),string.format("%s is %.1f, the mock-up has %.1f",what,got,want)) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function words(root) local out={};for _,o in root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,root) then table.insert(out,o) end end return out end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end

-- ------------------------------------------------------------------ the mock-ups
local SAME={["Challenge her"]="Challenge",["First to two rounds, in the street she is in"]="First to two rounds, in the nearest street",["A"]="Enter"}
test("the two mock-ups: each word, each head, the one he looks at, the red, what he says of himself",function()
	for _,phone in {false,true} do
		local p,w=open(if phone then 844 else 1600,if phone then 390 else 900)
		local list=measures[if phone then "joueurs-telephone" else "joueurs"].calques
		local mine=words(p.root)
		local n=0
		for _,l in list do
			if l.genre=="text" then
				local t=SAME[l.mots] or l.mots
				local best,far=nil,math.huge
				for _,o in mine do if o.Text==t then
					local b=text(o)
					local d=math.sqrt(((b.x+(if l.cale=="milieu" then b.w/2 else 0))-(l.x+(if l.cale=="milieu" then l.l/2 else 0)))^2+(b.y+b.h/2-(l.y+l.h/2))^2)
					if d<far then best,far=o,d end
				end end
				assert(best,"it does not say « "..t.." »")
				assert(far<=(if t=="Enter" then 26 else 3),string.format("« %s » is %.1f px away",t,far))
				if t~="Enter" then assert(math.abs(best.TextSize-math.max(l.corps*1.21,13))<=1,t.." is "..best.TextSize) end
				n+=1
			end
		end
		assert(n>=(if phone then 18 else 23),tostring(n))
		-- the heads, one ringed; the brush under his name
		local i=0
		for _,l in list do
			if l.calque=="galet" then
				i+=1
				local d=w.cells[i].head.disc
				near("disc "..i..", across",d.AbsolutePosition.X,l.x);near("disc "..i..", down",d.AbsolutePosition.Y,l.y);near("disc "..i,d.AbsoluteSize.X,l.l)
			elseif l.calque=="anneau" then
				local r=w.cells[1].head.ring;assert(r.Visible);near("the ring",r.AbsoluteSize.X,l.l,1.6);near("its left",r.AbsolutePosition.X,l.x,1.6)
			elseif l.calque=="celui qu'il vise" then
				local b=w.cells[1].wash
				near("the brush, across",b.AbsolutePosition.X,l.x);near("its top",b.AbsolutePosition.Y,l.y);near("its width",b.AbsoluteSize.X,l.l,if phone then 6 else 12);near("its height",b.AbsoluteSize.Y,l.h)
				near("how much of it is seen",1-b.ImageTransparency,.6,.01)
			elseif l.calque=="celle qu'il vise" then
				near("the body, in the middle",w.stage.AbsolutePosition.X+w.stage.AbsoluteSize.X/2,l.x+l.l/2,2);near("its top",w.stage.AbsolutePosition.Y,l.y);near("its height",w.stage.AbsoluteSize.Y,l.h)
			elseif l.calque=="Lame MIMI LUNE" then
				near("the name, across",w.cap.gui.AbsolutePosition.X,l.x,3);near("its width",w.cap.width,l.l,8)
			elseif l.calque=="trait" and l.dans and string.find(l.dans,"Challenge") then
				near("the red's right",w.go_.AbsolutePosition.X+w.go_.AbsoluteSize.X,l.x+l.l,if phone then 7 else 12);near("its middle",w.go_.AbsolutePosition.Y+w.go_.AbsoluteSize.Y/2,l.y+l.h/2,3.5)
				assert("#"..string.upper(w.go_.ImageColor3:ToHex())==string.upper(l.couleur))
			elseif l.calque=="coupe" then near("the switch",w.quiet.disc.AbsolutePosition.X,l.x);near("its top",w.quiet.disc.AbsolutePosition.Y,l.y);near("its side",w.quiet.disc.AbsoluteSize.X,l.l)
			elseif l.calque=="icone players" then assert(w.code.sign.Visible);near("a friend's sign",w.code.sign.AbsolutePosition.X+w.code.sign.AbsoluteSize.X/2,l.x+l.l/2,3) end
		end
		assert(i==6,"heads: "..i)
		for k=1,6 do assert(w.cells[k].box.Visible) end
		assert(w.cells[1].head.ring.Visible and not w.cells[2].head.ring.Visible)
	end
end)

-- ------------------------------------------------------------------ what is said
test("where each of them is, who can be asked, what is said of the one he looks at",function()
	local function s(o) return P.state(o) end
	local t,can=s({state="free",here=true,friend=true});assert(t=="Friend, in your village" and can)
	assert(s({state="free",here=false})=="In another village" and s({state="training",here=true})=="Fighting the computer" and s({state="queue",friend=true})=="Friend, looking for a duel" and s({state="cup"})=="In the tournament")
	for _,o in {{state="training"},{state="queue"},{state="cup"}} do assert(select(2,s(o))==true,"the server takes a challenge to them") end
	t,can=s({state="duel",here=true});assert(t=="In a duel" and not can);t,can=s({state="free",dnd=true,friend=true});assert(t=="Friend, do not disturb" and not can);t,can=s({state="free",gone=true,friend=true});assert(t=="Gone" and not can)
	-- (27/12) someone on his way in: nobody asks him yet (Server/Lobby refuses it too)
	t,can=s({state="arriving",here=true});assert(t=="Just arriving" and not can,t);local new=P.about({id=1,name="A",state="arriving",here=true});assert(not new.can and new.why=="Just arriving" and new.rule=="Ask them once they are in the village")
	local a=P.about({id=1,name="A",fighter="GentleFist",state="free",here=true,rating=1150,run=7})
	assert(a.sub=="Genin, 7 wins in a row" and a.rule=="First to two rounds, in the nearest street" and a.can and not a.why,a.sub)
	assert(P.about({id=1,name="A",fighter="GentleFist",state="free",rating=1150,run=1}).sub=="Genin, fights like the Fated Genius",P.about({id=1,name="A",fighter="GentleFist",state="free",rating=1150,run=1}).sub)
	assert(P.about({id=1,name="A",fighter="GentleFist",state="free"}).sub=="Fights like the Fated Genius" and P.about({id=1,name="A",state="free",rating=1150}).sub=="Genin" and P.about({id=1,name="A",state="free"}).sub=="")
	assert(P.about({id=1,name="A",state="free",here=false}).rule=="First to two rounds, you both travel to it")
	a=P.about({id=1,name="A",state="free",here=true,pending=true});assert(a.pending and not a.can and a.rule=="Waiting for an answer")
	a=P.about({id=1,name="A",state="duel",pending=true});assert(not a.pending and not a.can and a.why=="In a duel for now" and a.rule=="Ask them when it is over")
	assert(P.about({id=1,name="A",state="free",dnd=true}).why=="Not to be disturbed" and P.about({id=1,name="A",state="free",gone=true}).why=="Gone" and P.about(nil)==nil)
	-- each their own face, always the same one; eyes shut for whoever wants peace, set for whoever fights
	assert(P.mood({id=3,dnd=true})=="shut" and P.mood({id=3,state="duel"})=="focus" and P.mood({id=3,state="free"})==P.mood({id=3,state="queue"}) and P.mood({id=3})~=P.mood({id=4}) and P.mood({id=-2}))
	assert(P.first({})==nil and P.first({{id=4,state="duel"},{id=5,state="free"},{id=6,state="free",pending=true}})==6 and P.first({{id=4,state="duel"},{id=5,state="cup"}})==5 and P.first({{id=4,state="duel"},{id=7,state="free",dnd=true}})==4)
end)
test("from one to the next: two a row, three rows, then the next six",function()
	assert(P.step_(1,1,0,6)==2 and P.step_(2,-1,0,6)==1 and P.step_(2,1,0,6)==2 and P.step_(1,-1,0,6)==1 and P.step_(3,-1,0,6)==3)
	assert(P.step_(1,0,1,6)==3 and P.step_(5,0,-1,6)==3 and P.step_(1,0,-1,6)==1 and P.step_(5,0,1,6)==5)
	assert(P.step_(6,0,1,11)==8 and P.step_(10,0,1,11)==11 and P.step_(11,0,1,11)==11 and P.step_(3,1,0,3)==3 and P.step_(2,0,1,3)==3)
	local p,w=open(1600,900,more(11))
	assert(p.otherWord.Visible and p.otherWord.Text=="Six more" and w.from==0 and w.pick==11)
	press("Right");assert(w.pick==12);press("Down");press("Down");assert(w.pick==16 and w.from==0);press("Down");run(1)
	assert(w.pick==18 and w.from==6 and w.cells[2].id==18 and w.cells[2].name.Text=="Ninja_8" and not w.cells[6].box.Visible and w.cells[5].box.Visible,tostring(w.pick))
	press("Up");assert(w.pick==16 and w.from==0);press("Q");assert(w.from==6 and w.pick==17);press("Q");assert(w.from==0 and w.pick==11)
	p,w=open(1600,900);press("Right");press("Q");assert(w.from==0 and w.pick==12 and not p.otherWord.Visible and not w.more.Visible,"six are one page: Q changes whom he looks at")
	p,w=open(844,390);assert(not w.more.Visible and not w.moreButton.Visible,"« Six more » for six")
	for i,q in w.cells do assert(q.head.mood==P.mood(w.list[i]) and q.head.mood,"no face of their own") end
	-- it opens on the first who can be asked, wherever they are
	local busy=more(8);for i=1,7 do busy[i].state="duel" end;p,w=open(1600,900,busy);assert(w.pick==18 and w.from==6 and w.cells[2].id==18,w.pick.." "..w.from)
	-- a finger has a word for it, beside the others
	p,w=open(844,390,more(7));assert(w.more.Visible and w.moreButton.Visible and w.more.Text=="Six more" and not p.otherWord.Visible);w.moreButton.Activated:Fire();run(1);assert(w.from==6 and w.cells[1].id==17 and w.cells[2].id==nil)
end)
test("nobody moves under his eyes: who comes is after them, who leaves is dim until the page is opened again",function()
	local p,w=open(1600,900,{six()[2],six()[5]})
	assert(w.cells[1].id==12 and w.cells[2].id==15 and w.pick==12)
	-- a friend comes, first in the server's list; the one he looked at begins a duel
	local l=six();l[2].state="duel"
	news({l[1],l[5],l[2]});run(1)
	assert(w.cells[1].id==12 and w.cells[2].id==15 and w.cells[3].id==11 and w.pick==12,"they changed places")
	assert(w.cells[1].state.Text=="In a duel" and w.goWord.Text=="In a duel for now" and not w.button.Active and w.go_.ImageTransparency>.4 and not w.goKey.cap.Visible and w.cells[1].head.disc.ImageColor3==Cast.OFF)
	near("someone who cannot be asked is dim",w.cells[1].head.faint,1-P.OUT,.02)
	assert(w.cells[1].name.TextColor3==P.DIM and w.cells[1].state.TextColor3==P.DIM and w.cells[2].name.TextColor3==C.ivory and w.cells[2].state.TextColor3==P.PALE,"his name is as bright as the others")
	-- he leaves the game; the other one asks nothing any more
	news({l[1],l[5]});run(1);assert(w.cells[1].id==12 and w.cells[1].state.Text=="Gone" and w.goWord.Text=="Gone" and w.rule.Text=="They have left the game" and #w.list==3)
	-- and comes back
	l[2].state="free";news({l[2],l[1],l[5]});run(1);assert(w.cells[1].state.Text=="In your village" and w.goWord.Text=="Challenge" and w.button.Active and w.cells[1].name.TextColor3==C.ivory)
	-- opened again: the list as it is
	news({l[1],l[5]});p:hide();assert(lobby.fn==nil,"it still listens");p:show(kits(),"players");lobby.fn("list");run(1);assert(#w.list==2 and w.cells[1].id==11 and w.pick==11 and w.cells[3].id==nil and not w.cells[3].box.Visible)
	-- someone he blocked is not there
	lobby.blocked[15]=true;p:hide();p:show(kits(),"players");lobby.fn("list");run(1);assert(#w.list==1 and w.cells[1].id==11)
end)

-- ------------------------------------------------------------------ what it does
test("Enter asks them for a duel, takes it back while they have not answered; Do not disturb; a friend's code; nothing without a kit",function()
	local p,w,got=open(1600,900)
	assert(lobby.listens==1 and lobby.fn)
	press("Return",true);assert(#lobby.sent==0,"typed in the chat")
	press("Return");assert(#lobby.sent==1 and lobby.sent[1].op=="challenge" and lobby.sent[1].to==11 and lobby.sent[1].fighter=="Lion")
	local l=six();l[1].pending=true;lobby.sentId="c7";news(l);run(1)
	assert(w.ink.Visible and not w.go_.Visible and w.goWord.Text=="Take it back" and w.rule.Text=="Waiting for an answer" and w.goKey.cap.Visible,w.goWord.Text)
	w.button.Activated:Fire();assert(#lobby.sent==2 and lobby.sent[2].op=="cancel" and lobby.sent[2].id=="c7")
	lobby.sentId=nil;press("Return");assert(#lobby.sent==2,"taken back twice")
	-- one that cannot be asked
	lobby.sentId=nil;news(six());w.cells[4].button.Activated:Fire();run(1);press("Return");w.button.Activated:Fire();assert(#lobby.sent==2 and w.pick==14 and sounds[#sounds]=="wood")
	-- what he says of himself: the server's word, not his press
	w.quiet.button.Activated:Fire();assert(lobby.sent[3].op=="dnd" and lobby.sent[3].on==true and w.quiet.on.Text=="off");lobby.dnd=true;lobby.fn("list");run(.1);assert(w.quiet.on.Text=="on" and w.quiet.disc.ImageColor3==C.ivory);w.quiet.button.Activated:Fire();assert(lobby.sent[4].on==false)
	press("Escape");assert(got.back==1)
	-- nobody's kit yet
	p,w,got=open(1600,900,nil,nil,kits({owned={},needStarter=true}));press("Return");assert(#lobby.sent==0 and w.goWord.Text=="Choose your inspiration first" and not w.button.Active)
	-- the duel begins: the page goes
	p,w,got=open(1600,900);lobby.fn("going");assert(got.gone==1)
	-- another word of the page: it listens no more, and again when he comes back
	p:turnTo("ladder");assert(lobby.fn==nil and not w.root.Visible);p:turnTo("players");assert(lobby.fn~=nil and w.root.Visible)
end)
-- (31/12, the DESIGN: « le lin où se tape le code de la boutique, le même »)
test("a friend's code: typed on the shop's linen, in the place of whoever he looks at; joined, or his own asked for; back goes back to them",function()
	for _,q in {{1600,900,"keys"},{1600,900,"pad"},{844,390,"touch"},{667,375,"touch"},{1024,768,"keys"}} do
		local phone=q[2]<560;local what=q[1].."x"..q[2].." "..q[3]
		local p,w,got=open(q[1],q[2],nil,q[3]);local body=bodies[1]
		assert(not w.note.Visible and not w.asks.Visible and not w.typing)
		w.code.button.Activated:Fire();run(1.2)
		assert(w.typing and w.note.Visible and w.asks.Visible and w.asks.Text=="A friend's code?" and w.goWord.Text=="Join him" and w.go_.Visible and not w.ink.Visible,what)
		assert(not w.cap.gui.Visible and not w.sub.Visible and not w.rule.Visible and not w.stage.Visible and body~=nil,what..": who he looked at is still there")
		-- it is where the shop has its own, a finger's height at least, in the glass, clear of the red
		local n=Gui.box(w.note);local v=p.gui.AbsoluteSize;assert(n.h>=44 and n.x+n.w<v.X and n.y>0 and n.y+n.h<Gui.box(w.button).y,what)
		local N=H.load("Client/ShopPurses")[if phone then "PHONE" else "WIDE"];local M=P[if phone then "PHONE" else "WIDE"].friend
		for i=1,5 do assert(M.pad[i]==N.code[i],"not the shop's own linen") end;for i=1,3 do assert(M.title[i]==N.title[i] and M.told[i]==N.code[5+i]) end
		-- nothing typed: nothing asked; then his friend's, spaces out
		press("Return");assert(#got.sent==0 and sounds[#sounds]=="wood",what)
		w.field.Text=" 48 21 ";w.button.Activated:Fire();assert(#got.sent==1 and got.sent[1][1]=="Join" and got.sent[1][2].code=="4821" and got.sent[1][2].player=="Lion",what)
		w.button.Activated:Fire();assert(#got.sent==1,"asked twice in the same breath")
		-- the server's no, under the linen; the page is still there
		p:notice("NO PRIVATE DUEL WITH THIS CODE");run(.2);assert(w.told.Visible and w.told.Text=="No private duel with this code" and w.told.AbsolutePosition.Y>=n.y+n.h-2 and w.told.TextSize>=13,what..": « "..w.told.Text.." »")
		-- those who are online go on coming; the arrows are the field's
		local pick=w.pick;press("Right");lobby.fn("list");run(1.2);assert(w.pick==pick and w.typing and w.note.Visible)
		-- his own code, to send
		assert(w.other=="Get a code for him");if phone then assert(w.more.Visible and w.more.Text=="Get a code" and w.more.AbsolutePosition.X+w.more.TextBounds.X<Gui.box(w.button).x,what..": on the red");w.moreButton.Activated:Fire() else press(if q[3]=="pad" then "ButtonY" else "Q") end
		assert(#got.sent==2 and got.sent[2][1]=="Host" and got.sent[2][2].player=="Lion",what)
		-- back: to them, not out of the page
		p:back();run(1.2);assert(got.back==0 and not w.typing and not w.note.Visible and not w.asks.Visible and not w.told.Visible and w.cap.gui.Visible and w.stage.Visible and w.goWord.Text~="Join him",what);p:back();assert(got.back==1)
		-- one of the six pressed: he looks at that one
		w.code.button.Activated:Fire();run(.3);w.cells[2].button.Activated:Fire();run(.6);assert(not w.typing and w.pick==w.cells[2].id and w.cap.gui.Visible,what)
		-- the page goes with it open: found as it was before
		w.code.button.Activated:Fire();run(.2);p:hide();p:show(kits(),"players");lobby.fn("list");run(1.2);assert(not w.typing and not w.note.Visible and w.cap.gui.Visible,what)
	end
	-- no kit yet: nothing to join with
	local p,w,got=open(1600,900,nil,nil,kits({owned={},needStarter=true}));w.code.button.Activated:Fire();run(.3);w.field.Text="4821";press("Return");assert(#got.sent==0 and w.goWord.Text=="Choose your inspiration first" and w.other==nil);press("Q");assert(#got.sent==0)
end)
test("nobody else: it says so once the lobby has answered, and the red looks for a duel; himself beside it",function()
	local p,w,got=open(1600,900,{})
	assert(w.alone and w.none[1].Visible and w.none[1].Text=="Nobody else right now" and w.goWord.Text=="Look for a duel" and w.button.Active and not w.cap.gui.Visible and not w.sub.Visible)
	assert(#bodies==1 and bodies[1].model==me and bodies[1].seen>.99)
	press("Return");assert(#got.sent==1 and got.sent[1][1]=="Queue" and got.sent[1][2].player=="Lion" and #lobby.sent==0)
	p,w,got=open(1600,900,{},nil,kits({owned={},needStarter=true}));press("Return");w.button.Activated:Fire();assert(#got.sent==0 and w.goWord.Text=="Choose your inspiration first","it looks for a duel with no kit")
	-- (it is said as soon as the lobby has answered)
	p,w,got=open(1600,900,{});p:hide();p:show(kits(),"players");run(.1);assert(not w.alone);lobby.fn("list");run(.1);assert(w.alone and w.none[1].Visible,"it waits although it knows")
	news(six());run(1);assert(not w.none[1].Visible and w.pick==11 and w.goWord.Text=="Challenge" and w.cap.gui.Visible)
	-- before the lobby has said anything, nothing is claimed
	table.clear(frames);p=D.new(window(1600,900),nil,{lobby=function() return lobby end});lobby.players={};p:show(kits(),"players");run(.3);assert(not p.part.none[1].Visible and not p.part.goWord.Visible,"it says nobody before it knows");run(1);assert(p.part.none[1].Visible)
	-- (no lobby at all: Studio alone)
	table.clear(frames);p=D.new(window(1600,900),nil,{});p:show(kits(),"players");run(1.5);assert(p.part.alone);press("Return")
end)
test("what the server answers stands under their name for five seconds, on a phone too",function()
	local p,w=open(1600,900)
	lobby.fn("said","Mimi_Lune said no");run(.5);assert(w.rule.Text=="Mimi_Lune said no",w.rule.Text);run(5);assert(w.rule.Text=="First to two rounds, in the nearest street")
	lobby.fn("said","Mimi_Lune said no");run(.2);press("Right");run(.2);assert(w.rule.Text~="Mimi_Lune said no","it is said of another")
	p,w=open(844,390);lobby.fn("said","Mimi_Lune said no");run(.5);assert(w.sub.Text=="Mimi_Lune said no" and not w.rule.Visible);run(5);assert(w.sub.Text=="Genin, 7 wins in a row")
	local l=six();l[1].pending=true;news(l);run(.3);assert(w.sub.Text=="Waiting for an answer");w.cells[4].button.Activated:Fire();run(.3);assert(w.sub.Text=="In a duel for now")
end)
test("a pad: where it stands is whom he looks at, A asks them; its other keys",function()
	local saved=env.task;env.task=setmetatable({defer=function(fn) fn() end},{__index=saved})
	local p,w=open(1600,900,more(8),"pad");env.task=saved
	assert(focus.SelectedObject==w.button and w.goKey.text.Text~="Enter" and w.goKey.cap.Visible)
	w.cells[3].button.SelectionGained:Fire();run(.5);assert(w.pick==13 and #lobby.sent==0);w.cells[3].button.Activated:Fire();assert(#lobby.sent==1 and lobby.sent[1].to==13)
	w.cells[2].button.Activated:Fire();assert(w.pick==12 and #lobby.sent==1,"the first press only looks at them");press("ButtonY");assert(w.from==6)
	for i=1,6 do assert(w.cells[i].button.Selectable==(i<=2),"it can stand on nobody") end
	-- (a mouse or a finger looks at them, and only the red asks)
	p,w=open(1600,900);w.cells[1].button.Activated:Fire();w.cells[1].button.Activated:Fire();assert(#lobby.sent==0)
	local n=#sounds;w.cells[2].button.Activated:Fire();assert(#sounds==n+1);w.cells[2].button.Activated:Fire();assert(#sounds==n+1,"he is already looking at them: it sounds again")
	-- (the mouse over someone else: a breath of the brush, gone when it leaves; none more under whom he looks at)
	run(1);w.cells[3].button.MouseEnter:Fire();w.cells[2].button.MouseEnter:Fire();run(1);near("the brush under the mouse",1-w.cells[3].wash.ImageTransparency,.21,.01);near("under whom he looks at",1-w.cells[2].wash.ImageTransparency,.6,.01)
	assert(w.cells[3].wash.AbsoluteSize.X<w.cells[2].wash.AbsoluteSize.X*.5);w.cells[3].button.MouseLeave:Fire();run(1);near("the mouse gone",1-w.cells[3].wash.ImageTransparency,0,.01);assert(w.rest)
end)

-- ------------------------------------------------------------------ who is shown
test("one body at a time: the one they walk in here, the one Roblox has of them elsewhere, asked once",function()
	table.clear(asked);Cast.guests={}
	-- (what is asked of Roblox answers at once; nothing else is let to run on its own here)
	local saved,ask=env.task,Cast.guest
	local now=setmetatable({spawn=function(fn,...) fn(...) end},{__index=saved})
	Cast.guest=function(id) env.task=now;local m=ask(id);env.task=saved;return m end
	local p,w=open(1600,900)
	assert(#bodies==1 and bodies[1].model==body(11) and bodies[1].seen>.99 and #asked==0)
	-- he only passes by them
	press("Right");run(.05);press("Down");run(.05);press("Left");run(.05);assert(#bodies==1,"a body for each he passed");press("Up");run(1)
	press("Down");run(1);assert(w.pick==13 and #asked==1 and asked[1]==13 and #bodies==2 and bodies[2].model.Name=="Guest13" and bodies[2].seen>.99)
	local shown=0;for _,q in w.bodies do if q.holder.Visible then shown+=1 end end;assert(shown==1)
	press("Up");run(1);press("Down");run(1);assert(#asked==1 and #bodies==2,"made twice")
	-- heads: those who are here are alive, the others are their picture
	table.sort(photos);assert(table.concat(photos," ")=="13 16",table.concat(photos," "));assert(w.cells[3].head.photo.Visible and w.cells[3].head.photo.Image=="photo13" and not w.cells[1].head.photo.Visible)
	p:hide();assert(not bodies[1].alive and not bodies[2].alive and next(w.bodies)==nil)
	-- Roblox gives none: his name alone, and it is not asked again
	refuse=true;warned={};table.clear(asked);Cast.guests={}
	local g=Cast.guest(77);assert(g==nil and #asked==1 and #warned==1);assert(Cast.guest(77)==nil and #asked==1)
	-- (someone Roblox knows nothing of holds nobody back)
	refuse=false;Cast.guest(78);assert(#asked==2 and Cast.guest(78),"the next one waits for someone who will never come");table.clear(warned)
	-- (one that never comes holds the others back for a while only)
	Cast.guests={};ask(80);assert(Cast.guests[80] and ask(81)==nil and not Cast.guests[81]);clock+=9;ask(81);assert(Cast.guests[81]);Cast.guests={}
	for id=100,112 do Cast.guest(id);clock+=.1 end;local n=0;for _ in Cast.guests do n+=1 end;assert(n<=Cast.GUESTS,"every one of them is kept: "..n);assert(Cast.guest(112) and not Cast.guests[100]);Cast.guest=ask
end)
test("a name in cut letters when each of its letters is drawn, whole in Inter when one is not",function()
	assert(I.spell("Mimi_Lune")=="MIMI LUNE" and I.spell("xX_Pogo_Xx")=="XX POGO XX" and I.spell("nao.exe")=="NAO.EXE" and I.spell("Élodie & Zoë")=="ELODIE ZOE",tostring(I.spell("Élodie & Zoë")))
	assert(I.spell("さくら")==nil and I.spell("Мария")==nil and I.spell("___")==nil and I.spell("\255")==nil and I.spell("Ryō")=="RYO")
	local holder=Gui.new("Frame",screens)
	local q=Poster.named(holder,3)
	q.set("MIMI_LUNE",52,7,C.night,400);assert(not q.gui:FindFirstChild("Plain") and q.width>300 and q.width<=400)
	q.set("さくらの忍者",52,7,C.night,400);local t=q.gui:FindFirstChild("Plain");assert(t and t.Text=="さくらの忍者" and t.TextScaled and t.AbsoluteSize.X<=400 and #q.gui:GetChildren()==1)
	q.set("POGO",52,7,C.night,400);assert(not q.gui:FindFirstChild("Plain"))
end)

-- ------------------------------------------------------------------ its room
test("a word in its room: whole when it can be, smaller, then cut; another word on the same label is measured again; it always ends",function()
	local t=F.words(Gui.new("Frame",screens),23,"strong",C.ivory,{Name="Word"})
	local function fit(said,room) for n=1,60 do if not K.fit(t,said,23,room) then return n end end error("« "..said.." » is measured for ever") end
	fit("Bo",120);assert(t.Text=="Bo" and t.TextSize==23)
	fit("The long long name of someone",120);assert(t.TextBounds.X<=120.5 and t.TextSize>=K.LEAST.read and t.Text~="The long long name of someone" and string.sub(t.Text,-3)=="…",t.Text.." "..t.TextSize)
	fit("A longer name",120);assert(t.Text=="A longer name" and t.TextSize<23 and t.TextBounds.X<=120.5,t.Text.." "..t.TextSize)
	fit("A longer name",400);assert(t.TextSize==23,"it stays small in a wide room")
	fit("Bo",120);assert(t.Text=="Bo" and t.TextSize==23)
	fit("WWWW",4);assert(#t.Text>0)
end)
test("on seven windows, with the longest names: each word has its room and can be read, each thing to press its 44 px",function()
	local l=more(8)
	l[1].name="xX_TheLegendaryNinja_XxX";l[2].name="WWWWWWWWWWWWWWWWWWWWWWWW";l[3].name="Élodie_du_quatre-vingt93";l[1].friend=true;l[3].here=false;l[4].friend=true;l[5].state="queue";l[5].friend=true;l[6].state="cup"
	for _,v in {{1600,900},{2560,1080},{1280,720},{1024,768,"touch"},{1180,820,"touch"},{844,390},{932,430},{667,375}} do for _,at in {11,14,13,16} do for _,b in {0,140} do
		bar=b
		local p,w=open(v[1],v[2],l,v[3]);if at~=11 then w:choose(at);run(1) end
		local where=string.format("%dx%d, %d",v[1],v[2],at)
		local all={}
		for _,o in words(p.root) do
			local t=text(o)
			assert(o.TextSize>=13,where..": « "..o.Text.." » is "..o.TextSize.." px")
			if o.Name~="GoFull" then
				assert(t.x>=-1 and t.x+t.w<=v[1]+1 and t.y>=-1 and t.y+t.h<=v[2]+1,where..": « "..o.Text.." » leaves the screen");table.insert(all,{o,t})
			end
		end
		for i,a in all do for j=i+1,#all do local q=all[j]
			local x=math.min(a[2].x+a[2].w,q[2].x+q[2].w)-math.max(a[2].x,q[2].x);local y=math.min(a[2].y+a[2].h*.8,q[2].y+q[2].h*.8)-math.max(a[2].y+a[2].h*.2,q[2].y+q[2].h*.2)
			assert(x<=1 or y<=1,where..": « "..a[1].Text.." » and « "..q[1].Text.." » touch")
		end end
		-- the names end before the next one's head
		for i,q in w.cells do if q.e then local t=text(q.name);assert(t.x+t.w<=q.box.AbsolutePosition.X+q.box.AbsoluteSize.X+1,where..": "..q.name.Text) end end
		local pressed={}
		for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) and o.Active~=false and o.AbsoluteSize.X>0 then
			assert(o.AbsoluteSize.X>=44 and o.AbsoluteSize.Y>=44,string.format("%s: %s is %dx%d",where,o.Name,o.AbsoluteSize.X,o.AbsoluteSize.Y));table.insert(pressed,o)
		end end
		for i,a in pressed do for j=i+1,#pressed do local q=pressed[j]
			local x=math.min(a.AbsolutePosition.X+a.AbsoluteSize.X,q.AbsolutePosition.X+q.AbsoluteSize.X)-math.max(a.AbsolutePosition.X,q.AbsolutePosition.X)
			local y=math.min(a.AbsolutePosition.Y+a.AbsoluteSize.Y,q.AbsolutePosition.Y+q.AbsoluteSize.Y)-math.max(a.AbsolutePosition.Y,q.AbsolutePosition.Y)
			assert(x<=2 or y<=2,where..": "..a.Name.." and "..q.Name.." are pressed at once")
		end end
	end end end
	bar=0
end)
test("at rest it writes nothing, its heads live on; asked to be calm, all is there at once",function()
	local p,w=open(1600,900);run(1);assert(w.rest)
	w.goWord.TextTransparency=.5;w.cells[1].name.TextTransparency=.5;w.cells[1].wash.ImageTransparency=.2
	local steps=cams[1].steps;local posed=bodies[1].posed;run(1);assert(w.goWord.TextTransparency==.5 and w.cells[1].name.TextTransparency==.5 and w.cells[1].wash.ImageTransparency==.2,"it writes the same thing every frame")
	assert(cams[1].steps>steps+10 and bodies[1].posed>posed+20,"they stand still")
	-- (the same list every second is not news)
	lobby.fn("list");run(.6);assert(w.goWord.TextTransparency<.01)
	local reduced=K.reduced;K.reduced=function() return true end
	table.clear(frames);p=D.new(window(1600,900),nil,{lobby=function() return lobby end});p:show(kits(),"players");lobby.fn("list");run(2/60)
	assert(p.part.cells[6].name.TextTransparency<.25 and p.part.goWord.TextTransparency<.01 and p.part.cells[1].wash.ImageTransparency<.41);K.reduced=reduced
end)

-- ------------------------------------------------------------------ the lobby behind it
test("the real lobby tells the page: the list, a duel asked, an answer, the duel that begins; it asks for the list while the page is there",function()
	local savedTask=env.task
	local loops={}
	env.task={delay=function() end,spawn=function(fn) table.insert(loops,fn) end,defer=function() end,wait=function() error("stop") end}
	local ok,err=pcall(function()
		env.workspace.GetAttribute=function() return nil end
		Gui.view={X=1600,Y=900}
		local UI=H.load("Client/UI")
		local Panel=H.load("Client/LobbyPanel")
		local fired,listener={},nil
		local remote={OnClientEvent={Connect=function(_,fn) listener=fn end},FireServer=function(_,q) table.insert(fired,q) end}
		local ui=UI.new(Gui.new("PlayerGui"),function() end)
		local panel=Panel.new(ui,remote,UI.kit)
		local told={}
		panel:listen(function(kind,text) table.insert(told,kind..(if text then ": "..text else "")) end);assert(fired[#fired].op=="open")
		listener({kind="list",dnd=true,players={{id=7,name="Mimi_Lune",state="free",fighter="Sand"}}});assert(told[1]=="list" and panel.dnd==true)
		listener({kind="sent",id="c1",to="Mimi_Lune",remaining=20});assert(told[2]=="sent" and panel.sentId=="c1")
		listener({kind="status",text="MIMI_LUNE DECLINED",tone="bad"});assert(told[3]=="said: Mimi_Lune said no",tostring(told[3]))
		listener({kind="status",text="MIMI_LUNE ACCEPTED",tone="info"});assert(told[4]=="going",tostring(told[4]))
		listener({kind="dnd",on=false});assert(told[5]=="list")
		listener({kind="closed",id="c1"});assert(told[6]=="closed")
		panel:listen(nil);assert(fired[#fired].op=="close");listener({kind="list",dnd=false,players={}});assert(#told==6)
	end)
	env.task=savedTask;assert(ok,err)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the players online")
