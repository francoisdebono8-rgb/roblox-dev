-- (DEV 27/12, the DESIGN's V8) A thief bars his way (Client/RacketInk, the strokes of Client/ChoiceInk): made for real on
-- stand-in screen objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: choix and its phone); then
-- its rules: what each of the three says for each purse, its keys in each hand, what is sent and once, the stroke that burns
-- in the server's time, that the village waits behind it and that he can still walk off, how it fits, off: the card as it was.
-- How it looks: tools/ui/dessine.py choix@1600x900 (ND_UI_CAS=pauvre, ND_UI_APRES), and Studio.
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
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local later={}
env.task=setmetatable({defer=function(fn) table.insert(later,fn) end},{__index=env.task or {}})
local frames,beats,keys={},{},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local lighting=Gui.new("Frame")
local last={Name="Keyboard"}
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
local player={DisplayName="ForgeStudio",UserId=1,FindFirstChildOfClass=function() return screens end,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
local function signal(list) return {Connect=function(_,fn) table.insert(list,fn);return {Disconnect=function() end} end} end
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped=signal(frames),Heartbeat=signal(beats)} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan=signal(keys),GetLastInputType=function() return last end} end
	if name=="Lighting" then return lighting end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local P=H.load("Client/RacketInk")
local Choice=H.load("Client/ChoiceInk")
local R=H.load("Client/RacketPanel")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local F=H.load("Client/FightHud")
local Banter=H.load("Shared/Banter")
local Thugs=H.load("Server/Thugs")
local Skin=H.load("Client/InkSkin")
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local C=H.load("Client/Ink").C
local K_RED=C.red
local bodies={}
Body.new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,alive=true,posed=0}
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:gone() self.alive=false end
	table.insert(bodies,b);return b
end
local thief=Gui.new("Model");thief.Name="Rogue_Thug_Avenue"
local finds=P.model
P.model=function(id) return if id=="Avenue" then thief else nil end
local offer={id="Avenue",name="SLY TANUKI",line="YOUR RYŌ OR A FIGHT",ask=80,win=120,lose=60,ryo=1240,seconds=8}
local function with(more) local r=table.clone(offer);for k,v in more or {} do r[k]=v end;return r end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;local now=later;later={};for _,fn in now do fn() end;for _,fn in frames do fn(1/60) end;for _,fn in beats do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function press(code,processed) for _,fn in keys do fn({KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard},processed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function open(w,h,what,r,wait)
	table.clear(frames);table.clear(beats);table.clear(keys);table.clear(bodies);table.clear(sounds);table.clear(later);hand(what or (if h<560 then "touch" else "keys"))
	Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h)
	local sent={}
	local panel=R.new(UI.kit,Gui.new("ScreenGui",screens),function(a,p) table.insert(sent,{a,p}) end)
	panel:show(r or offer);run(wait or 1)
	return panel.leaf,panel,sent
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function near(what,got,want,slack) for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end end
local function text(t) return {x=t.AbsolutePosition.X,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y} end
local function said(p) local out={};for i,row in p.three.rows do out[i]=row.title.Text.."/"..row.sub.Text end;return out end

test("the two mock-ups: the thief, what he says, the three strokes with their signs and words, the stroke that burns",function()
	for _,s in {{"choix",1600,900,"keys"},{"choix-telephone",844,390,"touch"}} do
		local page,phone=s[1],s[4]=="touch"
		local p,panel=open(s[2],s[3],s[4])
		local words,by={},{}
		for _,l in measures[page].calques do
			if l.genre=="text" then words[(l.dans or "").."/"..l.mots]=l else local n=(l.dans or "").."/"..l.calque;by[n]=by[n] or l end
		end
		-- him: as tall as he is drawn, his middle where it is, his feet out of the screen
		local d=by["/le voyou, vu de pres"];local h=p.him
		near("the thief",{x=h.AbsolutePosition.X+h.AbsoluteSize.X/2,y=h.AbsolutePosition.Y+h.AbsoluteSize.Y/2,h=h.AbsoluteSize.Y/1.03},{x=d.x+d.l/2,y=d.y+d.h/2,h=d.h},2)
		assert(#bodies==1 and bodies[1].model==thief and bodies[1].o.moves[1][1]=="Fist" and bodies[1].o.face=="smug" and bodies[1].seen==1)
		local g=by["ses mots/trait d'encre"];near("the stroke he speaks on",Gui.box(p.stroke),{x=g.x,y=g.y,h=g.h});assert(p.stroke.AbsoluteSize.X>=g.l-2 and p.stroke.AbsoluteSize.X<g.l*1.25)
		local signs=0
		local w=words["ses mots/« Toll street. Eighty Ryō, please. »"];near("what he says",text(p.say),{x=w.x},1);assert(math.abs(p.say.AbsolutePosition.Y+p.say.AbsoluteSize.Y/2-(w.y+w.h/2))<3,"his words are "..p.say.AbsolutePosition.Y)
		for i,name in {"Fight him","Pay","Run"} do
			local row=p.three.rows[i];local at="choix "..name
			local a=by[at.."/"..(if i==1 then "trait" else "trait d'encre")] or by[at.."/trait de feu"]
			assert(a,at.." has no stroke in the mock-up")
			near("the stroke of "..name,Gui.box(row.stroke),{y=a.y,x=a.x,h=a.h},if i==1 then 2.5 else 2);assert(row.stroke.AbsoluteSize.X>=a.l-2,name)
			local t=words[at.."/"..name];near(name,text(row.title),{x=t.x,w=t.l},2.5);assert(math.abs(row.title.AbsolutePosition.Y+row.title.AbsoluteSize.Y/2-(t.y+t.h/2))<3)
			for m,l in words do if string.sub(m,1,#at+1)==at.."/" and l.mots~=name and #l.mots>1 then
				near("what "..name.." costs",text(row.sub),{x=l.x},2);assert(math.abs(row.sub.AbsolutePosition.Y+row.sub.AbsoluteSize.Y/2-(l.y+l.h/2))<3,name.." sub")
			end end
			-- (the sign stands in a square a little larger than what is drawn of it)
			for n,l in by do if string.sub(n,1,#at+7)==at.."/icone " then
				signs+=1
				local q=row.sign;local cx,cy=q.AbsolutePosition.X+q.AbsoluteSize.X/2,q.AbsolutePosition.Y+q.AbsoluteSize.Y/2
				assert(math.abs(cx-(l.x+l.l/2))<4 and math.abs(cy-(l.y+l.h/2))<6,name.."'s sign is at "..cx..", "..cy)
			end end
			assert(signs==i and row.sign.ImageColor3==(if i==1 then roblox.Color3.new(1,1,1) else C.ivory) and row.halo.Enabled==false,name..": its sign, or an edge the mock-up has not")
			assert(row.key.cap.Visible==not phone)
			if not phone then local c=row.key.cap;local home=measures[page].calques;for _,l in home do if l.dans==at and l.l==30 and l.h==30 then near("the key of "..name,Gui.box(c),{x=l.x,y=l.y,w=30,h=30}) end end;assert(row.key.text.Text==tostring(i)) end
		end
		local f=words["le temps qui reste/Then he swings first"];near("what comes after",text(p.after),{x=f.x,w=f.l},2)
		local b=by["le temps qui reste/fond"]
		near("the stroke that burns",Gui.box(p.bar.back),{x=b.x,y=b.y,w=b.l,h=b.h},4)
		-- red one is the fight, the others are ink
		assert(p.three.rows[1].stroke.ImageColor3==K_RED and p.three.rows[2].stroke.ImageColor3~=K_RED)
		panel:hide()
	end
end)

-- ------------------------------------------------------------------ the words
test("what each one says, for each purse: what is won and lost, what is asked of what he has; one he cannot pay is seen, not pressed",function()
	local function rows(more) local out={};for i,q in P.rows(with(more)) do out[i]=q.title..": "..q.sub..(if q.shut then " (shut)" else "") end;return out end
	local q=rows()
	assert(q[1]=="Fight him: Win 120 Ryō, or lose 60",q[1]);assert(q[2]=="Pay: 80 of your 1,240 Ryō",q[2]);assert(q[3]=="Run: If you are fast enough",q[3])
	q=rows({ask=200,ryo=1234567});assert(q[2]=="Pay: 200 of your 1,234,567 Ryō",q[2])
	q=rows({ask=80,ryo=80});assert(q[2]=="Pay: 80 of your 80 Ryō",q[2])
	q=rows({ask=30,ryo=12,lose=12});assert(q[2]=="Pay: He wants 30, you have 12 (shut)",q[2])
	q=rows({ask=30,ryo=0,lose=0});assert(q[2]=="Pay: You have no Ryō (shut)" and q[1]=="Fight him: Win 120 Ryō, nothing to lose",q[1].." / "..q[2])
	-- a long one has its own edge past the stroke's full part, on the street behind it
	local p=open(844,390,"touch",with({ask=1200,win=2400,lose=1800,ryo=98765}));assert(p.three.rows[1].halo.Enabled and p.three.rows[2].halo.Enabled and not p.three.rows[3].halo.Enabled,"what is past its stroke cannot be read")
	assert(p.three.rows[1].halo.Color==K_RED and p.three.rows[2].halo.Color==C.night)
	-- what the server really offers has all of it (Server/Thugs)
	for _,purse in {0,12,30,640,1240,99999} do
		local o=Thugs.offer("Avenue",purse,"SLY TANUKI")
		for _,k in {"id","name","ask","win","lose","ryo","seconds"} do assert(o[k]~=nil,k) end
		local pay=P.rows(o)[2];assert((pay.shut==true)==(purse<o.ask),"a purse of "..purse);assert(R.lines(o).pay.ok==not pay.shut,"the card and the page do not agree at "..purse)
		for _,r in P.rows(o) do assert(not string.find(r.sub,"nil") and #r.sub<44,r.sub) end
	end
end)
test("what he says: one of the CM's lines, the same each time he stops someone; not every thief says the same",function()
	local heard={}
	for _,name in Thugs.NAMES do
		local l=P.line(name);assert(l==P.line(name));heard[l]=true
		local bare=string.sub(l,#"“"+1,-#"”"-1);assert(table.find(Banter.Thugs.stop,bare),l)
	end
	local n=0;for _ in heard do n+=1 end;assert(n==#Banter.Thugs.stop,n.." lines heard")
	assert(P.line(nil)~="" and P.line("")~="")
end)

-- ------------------------------------------------------------------ the answer
test("1, 2, 3; the square, the round, the triangle; a finger on the stroke: one answer, sent once, and it goes",function()
	for _,c in {{"keys","One","fight"},{"keys","Two","pay"},{"keys","Three","run"},{"keys","KeypadTwo","pay"},{"pad","ButtonX","fight"},{"pad","ButtonB","pay"},{"pad","ButtonY","run"}} do
		local p,panel,sent=open(1600,900,c[1])
		press(c[2],true);assert(#sent==0,"typed in the chat, and answered")
		press(c[2]);press(c[2]);press("One");press("ButtonB")
		assert(#sent==1 and sent[1][1]=="Racket" and sent[1][2].choice==c[3] and sent[1][2].id=="Avenue",c[2].." sent "..tostring(sent[1] and sent[1][2].choice).." x"..#sent)
		assert(not p:shown() and not panel:shown() and p:holds(),"it does not go");assert(table.find(sounds,"brush"))
		run(P.TIME.go+.05);assert(not p:holds() and not p.gui.Enabled and not bodies[1].alive and not p.blur.Enabled and not p.veil.Visible,"something of it stays")
	end
	for i,choice in P.CHOICES do
		local p,_,sent=open(844,390,"touch");p.three.rows[i].button.Activated:Fire();assert(#sent==1 and sent[1][2].choice==choice,choice)
	end
	-- he cannot pay: the wood answers, nothing is sent, the page stays; why he cannot is read as well as the rest
	local p,poor,sent=open(1600,900,"keys",with({ryo=12,ask=30,lose=12}));table.clear(sounds);press("Two");p.three.rows[2].button.Activated:Fire()
	assert(#sent==0 and p:shown() and #sounds==2 and sounds[1]=="wood" and sounds[2]=="wood",table.concat(sounds,", "))
	local row=p.three.rows[2];assert(row.sub.TextTransparency<.02 and row.halo.Enabled and row.title.TextTransparency>.3 and row.stroke.ImageTransparency>.4 and not row.button.Selectable,"it looks like the others")
	assert(poor:choose("pay")==false and #sent==0,"the panel lets him pay what he has not");press("Three");assert(sent[1][2].choice=="run")
	-- (closed: a finger that comes late does nothing)
	table.clear(sounds);p.three.rows[1].button.Activated:Fire();assert(#sounds==0 and #sent==1)
	-- nothing is answered before there is a thief, nor after
	local q,panel,none=open(1600,900);panel:hide();press("One");run(.5);press("One");assert(#none==0 and not q:holds())
end)
test("what is written on the keys: 1 2 3, the pad's own marks, nothing under a finger; it follows what he picks up",function()
	local p=open(1600,900,"keys");local row=p.three.rows
	assert(row[1].key.text.Text=="1" and row[3].key.text.Text=="3")
	hand("pad");run(.1);assert(row[1].key.text.Text=="□" and row[2].key.text.Text=="○" and row[3].key.text.Text=="△",row[1].key.text.Text)
	hand("touch");run(.1);for i=1,3 do assert(not row[i].key.cap.Visible) end
	hand("keys");run(.1);for i=1,3 do assert(row[i].key.cap.Visible and row[i].key.text.Text==tostring(i)) end
end)
test("the stroke burns in the server's own time; burnt, he swings: said once, the page stays until the fight, then goes",function()
	local p,panel,sent=open(1600,900,"keys",with({seconds=8}),.02)
	run(3.98);assert(math.abs(p.bar.part-.5)<.02,"at half time it is at "..p.bar.part)
	run(2);assert(math.abs(p.bar.part-.25)<.02)
	assert(#sent==0);run(2.05);assert(p.bar.part<.01 and #sent==1 and sent[1][2].choice=="fight","he does not swing")
	run(.5);assert(#sent==1 and p:shown(),"said twice, or gone before the fight")
	run(1.4);assert(#sent==1 and not p:shown(),"it stays there with nothing to say")
	-- answered at the last moment: the stroke stays where it was while it goes
	p,panel,sent=open(1600,900,"keys",with({seconds=4}),2);press("Three");local part=p.bar.part;run(.1);assert(p.bar.part==part and part>.4,"it empties as it goes")
	-- the server closes it (he walked off, the fight begins)
	p,panel,sent=open(1600,900);panel:hide();run(.5);assert(#sent==0 and not p:holds())
	-- another thief at once: his own offer, a whole stroke
	p,panel,sent=open(1600,900,"keys",with({seconds=1}),1.6);assert(#sent==1);panel:show(with({id="Bridge",ask=30,seconds=2}));run(1.5);assert(#sent==1 and p:shown(),"the second one swings with the first");run(.7)
	assert(#sent==2 and sent[2][2].id=="Bridge" and sent[2][2].choice=="fight","the second one never swings");panel:burn();panel:burn();assert(#sent==2,"said twice")
	p,panel,sent=open(1600,900,"keys",with({seconds=8}),5);panel:show(with({id="Bridge",ask=30}));run(.1);assert(p.bar.part>.97 and p:shown() and string.find(p.three.rows[2].sub.Text,"^30 of"),p.three.rows[2].sub.Text)
	press("Two");assert(sent[1][2].id=="Bridge")
end)

-- ------------------------------------------------------------------ how it stands
test("in every window: nothing over something else, all of it in the glass, read and pressed as the rules say",function()
	for _,s in {{1600,900},{1920,1080},{1292,860},{1024,768},{2560,1080},{1280,720},{844,390},{667,375},{932,430},{780,360},{568,320}} do
		local w,h=s[1],s[2];local what=w.." x "..h
		local p=open(w,h,if h<560 then "touch" else "keys",with({ryo=99999,ask=200,win=60,lose=400}))
		local last_=nil
		for i,row in p.three.rows do
			local b=Gui.box(row.button);local t,u=text(row.title),text(row.sub)
			assert(b.h>=43.5,what..": "..b.h.." to press");assert(row.title.TextSize>=13 and row.sub.TextSize>=13,what)
			assert(u.x+u.w<w-4 and t.x+t.w<w-4,what..": "..row.sub.Text.." runs out at "..math.floor(u.x+u.w))
			assert(t.y+t.h<=u.y+u.h and u.y+u.h<=b.y+b.h+2,what)
			if last_ then assert(b.y>=last_-1,what..": one stroke's press over another's") end;last_=b.y+b.h
			-- the words stand on their stroke
			local k=Gui.box(row.stroke);assert(t.x>k.x and t.y>k.y-2 and u.y+u.h<k.y+k.h+4,what)
		end
		local f=Gui.box(p.bar.back);local a=text(p.after)
		assert(f.y>=last_-4 and a.y>f.y+f.h-8 and a.y+a.h<=h,what..": what comes after is at "..math.floor(a.y+a.h).." of "..h)
		local q=text(p.say);assert(q.x+q.w<w-4 and q.y>=0,what..": he speaks out of the screen");local s_=Gui.box(p.stroke);assert(q.x+q.w<s_.x+s_.w*.82,what..": what he says runs past its stroke")
		assert(q.y+q.h<Gui.box(p.three.rows[1].stroke).y+6,what)
		-- him: his feet out of the glass, his head in it, clear of what can be done
		local m=Gui.box(p.him);assert(m.y+m.h>h and m.y>-m.h*.12,what..": he stands at "..m.y);assert(m.x+m.w*.78<p.three.rows[3].key.cap.AbsolutePosition.X+8 or h<560,what..": he is over the strokes")
	end
end)
test("the thief who is seen is the one of this screen, else the one the server set in the street; a page gone at once makes nobody",function()
	local FX=H.load("Client/KonohaRogueFX");local was=FX.live
	local here,gone,hub=Gui.new("Model"),Gui.new("Model"),Gui.new("Folder");here.Parent=hub;hub.Name="NinjaDuelHub";local thugs=Gui.new("Folder",hub);thugs.Name="Thugs";local set=Gui.new("Model",thugs);set.Name="Thug_Bridge"
	FX.live={{key="Avenue",rig=here},{key="Alley",rig=gone}}
	local find=env.workspace.FindFirstChild;env.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then hub else nil end
	assert(finds("Avenue")==here and finds("Bridge")==set and finds("Alley")==nil and finds("Nobody")==nil,"another one is seen")
	env.workspace.FindFirstChild=find;FX.live=was
	table.clear(bodies);local p,panel=open(1600,900,"keys",nil,1);local n=#bodies;panel:hide();run(.5);panel:show(offer);panel:hide();run(.5);assert(#bodies==n,"a body for nobody")
end)
test("quiet for who asked for it: no blur, no slide; it is all there at once, and gone at once",function()
	local was=K.reduced;K.reduced=function() return true end
	local p,panel=open(1600,900,"keys",nil,.02)
	for _,row in p.three.rows do assert(row.title.TextTransparency<.01 and row.stroke.ImageTransparency<.1) end
	assert(p.say.TextTransparency<.01);panel:hide();run(.02);assert(not p:holds())
	K.reduced=was
end)

-- ------------------------------------------------------------------ the village behind
test("the village behind it: its blows wait (1, 2, 3 are the answers), its map and its goal too; he can still walk off",function()
	local source=fs.readFile("src/Client/HubClient.luau")
	assert(string.find(source,"self.move.fightBlocked=function() return self.panelOpen==true or self:barred()",1,true),"1 answers him and strikes")
	local anyPanel=string.match(source,"function Hub:anyPanel%(%)(.-)\nend");assert(anyPanel and not string.find(anyPanel,"racket"),"a page of the village: he cannot walk off")
	assert(string.find(source,"local panel=self.panelOpen or (thief and thief.holds and thief:holds()) or false",1,true),"the map stays over it")
	-- its own colours are its own (Client/InkSkin paints the pages before)
	local p,panel=open(1600,900);assert(Skin.OWN[p.gui.Name] and Skin.OWN[p.veil.Parent.Name],"the page's keys would be painted over: "..p.gui.Name..", "..p.veil.Parent.Name)
	-- while he is there; not before him, nor once he is answered
	local Hub={};for line in string.gmatch(source,"[^\n]+") do if string.find(line,"^function Hub:barred") then Hub.at=true end;if Hub.at then Hub.code=(Hub.code or "")..line.."\n";if line=="end" then break end end end
	local barred=(loadstring_ or function(code) return require("@lune/luau").load("local Hub={};"..code.."return Hub.barred")() end)(Hub.code)
	assert(barred({})==false and barred({racketPanel=panel})==true,"the blows do not wait");press("Three");assert(barred({racketPanel=panel})==false,"the blows still wait")
	for _,key in {"B","N"} do assert(string.find(source,"key==Enum.KeyCode."..key.." and not processed[^\n]-and not self.panelOpen and not self:barred%(%)"),key.." opens a page over him") end
end)
test("off, the card as it was: three buttons, its own fuse; turned on, the page takes the next thief",function()
	Config.UI4=false
	local p,panel,sent=open(1600,900,"keys",with({seconds=8}),.1)
	assert(p==nil and panel.root.Visible and panel:shown() and panel.buttons.pay.Text=="PAY 80")
	press("One");assert(sent[1][2].choice=="pay" and not panel:shown(),"its keys have changed")
	panel:show(with({seconds=2}));run(2.1);assert(#sent==2 and sent[2][2].choice=="fight")
	Config.UI4=true;panel:show(offer);run(.3);assert(panel.leaf and panel.leaf:shown() and not panel.root.Visible)
	press("One");assert(#sent==3 and sent[3][2].choice=="fight","both of them answered: "..#sent)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the thief")
