-- (DESIGN 25/12) The pages after the UI audit (Client/PageKit, PageMenu, Dressing, Dojo,
-- PageHud, Things), their rules without a screen: the switch is off, the order of a branch, the
-- one it opens on, what a throw sends, what a shelf shows, a jutsu's refill. The look is a
-- Studio check.
local H=require("./Harness")
local fs=require("@lune/fs")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
-- the pure functions of a client module, read from its source (its services are not here)
local function pure(file,names,env)
	local src=fs.readFile("src/Client/"..file..".luau")
	local out={}
	for _,n in names do
		local _,_,body=string.find(src,"\n(function %u%a*%."..n.."%b().-\nend)")
		assert(body or string.find(src,"\n(function %u%a*%."..n.."[^\n]* end)\n"),file.."."..n.." is gone")
		body=body or select(3,string.find(src,"\n(function %u%a*%."..n.."[^\n]* end)\n"))
		-- a one line function: only that line
		local line=string.match(body,"^[^\n]+")
		if string.find(line," end$") then body=line end
		table.insert(out,body)
	end
	local luau=require("@lune/luau")
	local letter=string.match(out[1],"^function (%u%a*)%.")
	local code="local "..letter.."=...\n"..table.concat(out,"\n").."\nreturn "..letter
	local f=luau.load(code,{debugName=file,environment=setmetatable(env or {},{__index=H.envBase})})
	return f
end
-- (31/12) François has said yes: on in the release too (his word: docs/active/DECISIONS.md, DEC-073)
test("the pages are behind the switch, and it is on",function()
	local config=fs.readFile("src/Shared/Config.luau")
	assert(string.find(config,"UI4%s*=%s*true"),"the new pages are off in the game")
	for _,file in {"InkHud","HubClient"} do assert(string.find(fs.readFile("src/Client/"..file..".luau"),"PageKit.enabled()",1,true),file.." opens them without the switch") end
	assert(string.find(fs.readFile("src/Client/UI.luau"),"PageKit).enabled()",1,true))
end)
-- (26/12, passe commune 6) on in the place François plays in, off in the release until he says yes
test("the switch: off for the players, on or off in Studio as the place says; the key goes both ways, nothing of it in the release",function()
	local studio,set,config,fight=true,nil,false,nil
	local env={RunService={IsStudio=function() return studio end},workspace={GetAttribute=function(_,k) return if k=="NinjaUI4" then set else nil end},
		game={GetService=function() return {NinjaDuel={Config="config"}} end},require=function() return {UI4=config,UI4Fight=fight} end}
	-- (Roblox makes pictures here; where it refuses, below)
	local asked,refuses,told=0,nil,{}
	env.AssetService={CreateEditableImage=function(_,o)
		asked+=1;assert(o.Size.X<=8,"a large picture only to ask")
		if refuses=="error" then error("the API is not enabled for this experience") elseif refuses=="no room" then return nil end
		return {Size=o.Size,WritePixelsBuffer=function(_,at,size,px) assert(buffer.len(px)==size.X*size.Y*4) end,Destroy=function() end}
	end}
	env.Vector2=setmetatable({new=function(x,y) return {X=x,Y=y} end},{__index=function() return {X=0,Y=0} end});env.warn=function(t) table.insert(told,t) end
	local K=pure("PageKit",{"enabled","draws"},env)({})
	assert(K.enabled()==false and asked==0,"on with nothing said")
	set=true;assert(K.enabled()==true,"the work place does not open on them")
	set=false;config=true;assert(K.enabled()==false,"F3 cannot show those before them once Config.UI4 is on")
	set=nil;assert(K.enabled()==true,"Config.UI4 no longer turns them on")
	-- (26/12) the duel's screen can stay with the one before while the rest goes out
	assert(K.enabled("fight")==true);fight=false
	assert(K.enabled("fight")==false and K.enabled()==true,"the duel's screen cannot be kept back alone");fight=nil
	studio,config,set=false,false,true;assert(K.enabled()==false,"an attribute turns them on for the players")
	config=true;assert(K.enabled()==true,"never on in the game")
	-- (26/12) their titles and their buttons are pictures made in memory: where Roblox refuses one, the screens before, for
	-- the whole session, asked once and said once
	assert(asked==1 and #told==0,"asked "..asked.." times")
	for _,how in {"error","no room"} do
		refuses,asked=how,0;table.clear(told);K=pure("PageKit",{"enabled","draws"},env)({}) -- (another session)
		assert(K.enabled()==false and K.enabled("fight")==false and K.enabled()==false,how..": he would have words on nothing")
		assert(asked==1 and #told==1,how..": asked "..asked..", said "..#told)
		refuses=nil;assert(K.enabled()==false,"the screens change in the middle of a session")
	end
	-- build.py: the debug and the filming places, not the native battery, not the release (tests/test_build_isolation.py reads the places)
	local build=fs.readFile("build.py")
	assert(string.find(build,"else: prefix+='workspace:SetAttribute(\"NinjaUI4\",true)",1,true),"the work places do not open on them")
	-- the key: its module is a debug one, what it calls exists, each way
	local Dev=fs.readFile("src/Client/DevPages.luau")
	assert(string.find(Dev,"IsStudio() then return nil end",1,true) and string.find(Dev,"Enum.KeyCode.F3",1,true) and string.find(Dev,"Enum.KeyCode.U",1,true))
	for file,call in {InkHud="function Ink:swap4(on)",TalkTag="function T.stop()",PageHud="function H.clear(self)",UI="function UI.pageHud(again)",FightHud="function F:turn(on:boolean)"} do
		assert(string.find(fs.readFile("src/Client/"..file..".luau"),call,1,true),file.." no longer has "..call)
	end
	for _,file in {"InkHud","HubClient","UI","PageMenu","VillageHud"} do assert(not string.find(fs.readFile("src/Client/"..file..".luau"),"require(script.Parent.DevPages",1,true),file.." needs a debug module") end
	local W=pure("DevPages",{"words"})({})
	assert(string.find(W.words(true),"U : ",1,true) and string.find(W.words(false),"U : ",1,true) and W.words(true)~=W.words(false))
end)
-- (26/12) the whole of the key's work, each way, on stand-ins: every step runs, in an order that shows what
-- it says (the switch turned before anything is made, the signs gone before they are made again)
test("F3 goes through all its steps both ways, and one that breaks does not stop the others",function()
	local said,done,set={},{},true
	local Tag={start=function() table.insert(done,"tag on") end,stop=function() table.insert(done,"tag off") end}
	local parts={PageKit={enabled=function() return set end},TalkTag=Tag,
		UI={pageHud=function(again) assert(again==true);table.insert(done,"cards") end,fightHud=function(again) assert(again==true) end},
		PageHud={clear=function() table.insert(done,"cards off") end}}
	local env={workspace={SetAttribute=function(_,k,v) assert(k=="NinjaUI4");set=v;table.insert(done,"switch") end},warn=function(t) table.insert(said,t) end,
		script={Parent=setmetatable({},{__index=function(_,k) return k end})},require=function(k) return assert(parts[k],k) end,Enum={KeyCode={F3="F3"}}}
	local src=string.gsub(fs.readFile("src/Client/DevPages.luau"),"\nfunction Pages%.say%b().-\nend\n","\nfunction Pages.say(t) Pages.line=t end\n")
	local Pages=require("@lune/luau").load(src,{debugName="DevPages",environment=setmetatable(env,{__index=H.envBase})})()
	local broken=false
	local function step(name) return function() table.insert(done,name);if broken and name=="layout" then error("no window") end end end
	local hub={markers={Lion={gui={Destroy=step("sign gone")}},Proctor=false},closePanels=step("close"),hideCard=step("card"),toggleMenu=step("menu"),
		layout=step("layout"),refreshMarkers=function(self) assert(next(self.markers)==nil,"the old signs are still there");table.insert(done,"signs");self.markers.Lion={gui={Destroy=step("sign gone")}} end,refreshHud=step("hud"),
		ink={swap4=function(_,on) table.insert(done,"swap "..tostring(on)) end}}
	local ctx={hub=function() return hub end,ui={fightScreen=step("fight"),endScreen=step("end"),openScreen=step("open"),dressing={shown=function() return true end,close=step("dressing")}}}
	assert(Pages.flip(ctx)==false and #said==0,table.concat(said," "))
	assert(table.concat(done,", ")=="dressing, close, card, menu, switch, swap false, tag off, sign gone, cards, cards off, fight, end, open, layout, signs, hud",table.concat(done,", "))
	assert(hub.tag==nil and Pages.line==Pages.words(false))
	table.clear(done)
	assert(Pages.flip(ctx)==true and #said==0,table.concat(said," "))
	assert(table.concat(done,", ")=="dressing, close, card, menu, switch, swap true, tag on, sign gone, cards, fight, end, open, layout, signs, hud",table.concat(done,", "))
	assert(hub.tag==Tag and Pages.line==Pages.words(true))
	broken=true;Pages.flip(ctx)
	assert(#said==1 and string.find(said[1],"DevPages, hub",1,true) and Pages.line==Pages.words(false),"a step that breaks takes the others with it")
	-- in a duel's own place: no Konoha, no hub
	table.clear(said);assert(Pages.flip({ui={fightScreen=step("fight"),endScreen=step("end"),openScreen=step("open")}})==true and #said==0,table.concat(said," "))
end)
test("the menu and the village's words go back and forth on the spot, both kept",function()
	local made,shown=0,{}
	local function hud() return {root={Visible=true},place=function(self,L,t) self.at={L,t} end,fill=function(self,d) self.d=d end} end
	local env={require=function() return {new=function() made+=1;return hud() end} end,script={Parent={VillageHud="v"}},warn=function() end,task={defer=function(fn) fn() end}}
	local src=fs.readFile("src/Client/InkHud.luau")
	local _,_,body=string.find(src,"\n(function Ink:swap4%(on%).-\nend)\n")
	assert(body,"no swap")
	local Ink=require("@lune/luau").load("local Ink=...\n"..body.."\nreturn Ink",{debugName="swap4",environment=setmetatable(env,{__index=H.envBase})})({})
	Ink.__index=Ink
	function Ink:setOpen(on) self.open=on;table.insert(shown,on) end
	function Ink:make4() self.menu4=self.menu4 or {name="menu"} end
	local first=hud()
	local ink=setmetatable({hud4=first,menu4={name="menu"},open=true,lastPlace={"L",true},lastFill={head="go"},title={Visible=true}},Ink)
	local menu=ink.menu4
	ink:swap4(false)
	assert(ink.hud4==nil and ink.menu4==nil and first.root.Visible==false and shown[1]==false,"the new one stays over the old one")
	ink:swap4(false)
	ink:swap4(true)
	assert(ink.hud4==first and ink.menu4==menu and made==0 and first.at[1]=="L" and first.d.head=="go","not the one he had")
	-- a place that opened on the screens before: made at the first press
	ink=setmetatable({lastPlace={"L",false},title={Visible=true}},Ink)
	ink:swap4(true)
	assert(made==1 and ink.hud4 and ink.menu4,"the first press shows nothing")
end)
test("a branch reads in the order it is learned, and opens on what is next",function()
	local D=pure("Dojo",{"way","own","next","first"})({})
	local b={nodes={{id="c",tier=3,status="tier"},{id="a",tier=1,status="active"},{id="b",tier=1,status="learn"},{id="d",tier=2,status="locked"}}}
	local way=D.way(b)
	local ids="";for _,n in way do ids..=n.id end
	assert(ids=="abdc",ids)
	assert(D.next(way)=="b")
	way[2].status="off";assert(D.next(way)=="d","the next one he does not have")
	for _,n in way do n.status="active" end
	assert(D.next(way)=="c","all learned: the last")
	assert(D.first({branches={{nodes={{status="active"}}},{nodes={{status="tier"}}},{nodes={{status="learn"}}}}})==3)
end)
test("a throw's blades are read in its own words",function()
	local D=pure("Dojo",{"blades"},{COUNT={one=1,two=2,three=3,four=4,five=5,six=6}})({})
	local before,after=D.blades("In the air he throws three shuriken in a fan instead of two.")
	assert(before==2 and after==3,tostring(before).." "..tostring(after))
	assert(D.blades("A neutral shuriken pair recovers in 0.65 s instead of 0.75 s.")==nil)
	assert(D.blades("Sharingan parry window 0.27 s")==nil and D.blades(nil)==nil)
end)
test("the tailor's rail: his first, one place a cut, nothing that is not on sale",function()
	local D=pure("Dressing",{"group","shelved","cuts"})({})
	assert(D.group({kind="equipped"})=="yours" and D.group({kind="ryo"})=="get" and D.group({kind="soon"})=="later")
	local list=D.shelved({yours={1,2},get={3},later={4}})
	assert(#list==3 and list[1]==1 and list[3]==3)
	local function e(id) return {item={id=id}} end
	local cut={navy="Tunic",black="Tunic",collar="Collar",green="Tunic"}
	local cuts=D.cuts({e("navy"),e("collar"),e("black"),e("none"),e("green")},function(id) return cut[id] end)
	assert(#cuts==3 and #cuts[1].entries==3 and cuts[1].key=="Tunic" and cuts[2].key=="Collar" and cuts[3].key=="none" and cuts[3].cut==nil)
end)
test("the name: one state, one action, a purchase never dressed as an equipment",function()
	local D=pure("Dressing",{"familyOf","amount","says"},{ShopPanel=nil})({FAMILIES={{id="outfit",slots={"top"}},{id="expression",slots={"emote"}}}})
	local w,a,go=D.says({state={kind="equipped"}},"top",0);assert(w=="Worn" and a==nil and go==nil)
	w,a,go=D.says({state={kind="owned"}},"top",0);assert(a=="Wear it" and go=="wear")
	w,a,go=D.says({state={kind="owned"}},"emote",0);assert(a=="Use it" and go=="wear")
	w,a,go=D.says({state={kind="ryo",price=300}},"top",100);assert(go=="market" and string.find(w,"300",1,true) and string.find(w,"200",1,true))
	w,a,go=D.says({state={kind="ryo",price=300}},"top",900);assert(w=="300 Ryō")
	w,a,go=D.says({state={kind="earn",how="Win 3 duels"}},"top",0);assert(w=="Win 3 duels" and a==nil)
	w,a,go=D.says(nil,"top",0);assert(a==nil)
end)
test("the picture and the room agree: what is written falls on what it speaks of",function()
	local D=pure("Dressing",{"unproj","proj"},{Vector3={new=function(x,y,z) return {X=x,Y=y,Z=z} end}})({})
	for _,look in {{eye={X=0,Y=4.36,Z=-15.6},pitch=-1,fov=27.1},{eye={X=-1.45,Y=5.2,Z=-9.6},pitch=-1.5,fov=27.1}} do
		for _,aspect in {4/3,16/9,19.5/9} do
			for _,q in {{.02,.1,4.4},{.9,.62,3.5},{.24,.9,1.9}} do
				local at=D.unproj(look,aspect,q[1],q[2],q[3])
				local x,y=D.proj(look,aspect,at)
				assert(math.abs(at.Z-q[3])<1e-6 and math.abs(x-q[1])<1e-6 and math.abs(y-q[2])<1e-6,x.." "..y)
			end
		end
	end
end)
test("the rail: the one he looks at is the widest, all of it stays on the rail, the window follows",function()
	local D=pure("Dressing",{"slots","window"})({})
	local at=D.slots(5,3,.52,.99,.245,5)
	assert(#at==5 and math.abs(at[3][2]-.245)<1e-9 and at[2][2]<at[3][2])
	assert(math.abs(at[1][1]-at[1][2]/2-.52)<1e-9 and math.abs(at[5][1]+at[5][2]/2-.99)<1e-9)
	for i=2,5 do assert(at[i][1]>at[i-1][1]) end
	assert(D.window(1,7,10,5)==3 and D.window(3,4,10,5)==3 and D.window(3,1,10,5)==1 and D.window(9,nil,10,5)==6 and D.window(4,nil,2,5)==1)
end)
test("a spring stops where it goes, never past it, whatever takes it over",function()
	local D=pure("Dressing",{"spring"})({})
	local s={x=0,v=0}
	local t=0
	while D.spring(s,1,.17,1/60) do t+=1/60;assert(s.x<=1.0005,"past it");if t>=.17 and t<.17+1/60 then assert(s.x>.93,s.x) end;assert(t<1) end
	assert(s.x==1)
	for _=1,4 do D.spring(s,0,.17,1/60) end
	local mid=s.x;assert(mid<1 and mid>0)
	for _=1,120 do D.spring(s,1,.17,1/30) end
	assert(s.x==1 and s.v==0)
end)
test("what he says: a gesture its own line, a garment one of its kind's in turn, nothing for nothing",function()
	local D=pure("Dressing",{"line"})({LINES={top={"a","b"}},SPOKEN={["Victory.Bow"]="Good fight."}})
	assert(D.line({clip="Victory.Bow"},"victory",3)=="Good fight." and D.line({},"top",1)=="a" and D.line({},"top",4)=="b" and D.line({none=true},"top",1)==nil and D.line({},"frame",1)==nil)
end)
test("Lame: letters in a row, tightened where they lean on each other",function()
	local I=pure("Ink",{"line"},{plain={[0x14D]="A"}})({})
	local at={gA={0,0,1,1,0,0,.8},gT={0,0,1,1,0,0,.8},gV={0,0,1,1,0,0,.8}}
	local l,w=I.line("ta v",at,{TA=-.1})
	assert(#l==3 and l[1][1]=="gT" and math.abs(l[2][2]-.739)<1e-6 and l[3][2]>l[2][2]+1 and w>l[3][2])
	-- (a long vowel is its letter: its table is the module's own)
	local m=I.line("tō v",at,{TA=-.1});assert(m[2][1]=="gA" and math.abs(m[2][2]-.739)<1e-6)
end)
test("an outline: a hand raised aside reads better than a hand before the chest",function()
	local D=pure("Dressing",{"reads"})({})
	local function v(x,y) return {X=x,Y=y} end
	local head,shoulder=v(0,2),v(0,1)
	local rest=D.reads({v(1.1,-1),v(-1.1,-1)},head,shoulder)
	assert(D.reads({v(1.9,2.2),v(-1.1,-1)},head,shoulder)>D.reads({v(.2,.5),v(-1.1,-1)},head,shoulder)+1)
	assert(D.reads({v(1.1,-1),v(-1.1,-1)},v(1.4,.8),shoulder)>rest+1,"a bow is its head")
end)
test("his gesture passes by each pose in turn and ends in his stance",function()
	local A=pure("PageActor",{"between"})({})
	local moves={{"Grip",.17},{"Tug",.30},{"B",.47}}
	local a,b,u=A.between(moves,.0);assert(a==nil and b=="Grip" and u==0)
	a,b,u=A.between(moves,.2);assert(a=="Grip" and b=="Tug" and u>0 and u<1)
	a,b,u=A.between(moves,.9);assert(b=="B" and u==1)
end)
test("a jutsu used: its symbol fills from the foot, the seconds whole above one",function()
	local P=pure("PageHud",{"full","seconds"})({})
	assert(P.full(0,6)==1 and P.full(6,6)==0 and math.abs(P.full(3,6)-.5)<1e-6 and P.full(4,nil)==0)
	assert(P.seconds(0)=="" and P.seconds(3.2)=="4" and P.seconds(.42)=="0.4")
end)
test("a thing touched sways and comes to rest",function()
	local T=pure("Things",{"sway"})({})
	assert(T.sway(-1,5)==0 and T.sway(2,5)==0 and math.abs(T.sway(.1,5))>.5 and math.abs(T.sway(.85,5))<.1)
end)
test("the sets are ours: every piece within the engine's limits, nothing uploaded",function()
	local n,models=0,{}
	for i=1,99 do
		local path="src/Client/UiSetData"..i..".luau"
		if not fs.isFile(path) then break end
		local s=fs.readFile(path)
		assert(#s<200000,path.." is too long for a script")
		assert(not string.find(s,"rbxassetid"),path)
		for model,_,v,m in string.gmatch(s,'{"(%w+)",{name="(%w+)"[^{]-{.-,n=(%d+),m=(%d+)') do
			n+=1;models[model]=true
			assert(tonumber(v)<65535 and tonumber(m)<20000,model)
		end
	end
	for _,k in {"UiTerrasse","UiPortant","UiComptoir","UiParavent","UiParaventTel","UiPatch","UiTete","UiCintre","UiBobine","UiEcheveau","UiEtoffe","UiPatrons","UiSign","UiSalle","UiPost","UiLamp","UiRoll","UiRollShut","UiTie","UiScroll","UiMakimono","UiShuriken","UiKnotTied","UiKnotPoint","UiEma","UiEmaDark"} do assert(models[k],k.." is missing") end
	assert(n>20)
end)
-- (DESIGN 26/12, V6) the menu that parts the picture, his answers, the village's HUD
test("the menu's grid: three and three, the linen on its left, nothing out of reach",function()
	local M=pure("PageMenu",{"move"})({ROWS={{key="duels"},{key="techniques"},{key="dressing"},{key="map"},{key="shop"},{key="settings"}}})
	assert(M.move("duels",1,0)=="techniques" and M.move("dressing",1,0)=="dressing" and M.move("duels",0,1)=="map" and M.move("settings",0,1)=="dressing")
	assert(M.move("map",-1,0)=="way" and M.move("way",1,0)=="map" and M.move("way",0,-1)=="duels")
	local seen={way=true}
	local function walk(k) if seen[k] and k~="way" then return end;seen[k]=true;for _,d in {{1,0},{-1,0},{0,1}} do local n=M.move(k,d[1],d[2]);if not seen[n] then walk(n) end end end
	walk("way");local n=0;for _ in seen do n+=1 end;assert(n==7,n)
end)
test("the blade: it crosses the top and the foot where the mock-up says, and leans as it goes",function()
	local M=pure("PageMenu",{"edge","lean"})({BLADE={.66,.42}})
	assert(math.abs(M.edge(1600,900,0)-1056)<1e-6 and math.abs(M.edge(1600,900,900)-672)<1e-6)
	local a,nx,ny=M.lean(1600,900)
	assert(math.abs(math.tan(a)-384/900)<1e-9 and math.abs(nx*nx+ny*ny-1)<1e-9)
	-- (the unit vector is square to the edge)
	assert(math.abs(nx*-384+ny*900)<1e-6)
end)
test("the lens round him: room for it first, then the deepest street, then the least turn",function()
	local S=pure("MenuScene",{"best","around","frame","beside"})({FAR=15.5})
	-- (who stands between the lens and him, who does not)
	assert(S.beside({5,1},{0,0},{10,0})==1 and S.beside({-3,4},{0,0},{10,0})==5 and S.beside({14,3},{0,0},{10,0})==5)
	assert(S.best({{turn=0,front=6,behind=260},{turn=90,front=15.5,behind=40},{turn=180,front=15.5,behind=200}},0).turn==180)
	assert(S.best({{turn=0,front=15.5,behind=200},{turn=180,front=15.5,behind=200}},170).turn==180)
	local p,l=S.around(0,10,4,3,2)
	assert(math.abs(p[3]-10)<1e-9 and math.abs(p[1]-l[1])<1e-9 and math.abs(math.abs(l[1])-3)<1e-9)
	-- (put aside so that he is at a fifth of the picture: his place read back)
	local aside,drop=S.frame(15,24,16/9,.2,.6,.83,5.5)
	local t=math.tan(math.rad(12))*15
	assert(math.abs(.5-aside/(2*t*16/9)-.2)<1e-9 and drop>0)
end)
test("the goal comes when it is new or when he stands, never for nothing",function()
	local H_=pure("VillageHud",{"wants","cap"})({HOLD=5.2,STILL=7})
	assert(H_.wants({now=10,saidAt=6,head="A"}) and not H_.wants({now=20,saidAt=6,head="A"}) and H_.wants({now=20,stillAt=12,head="A"}) and not H_.wants({now=20,stillAt=14,head="A"}))
	assert(not H_.wants({now=1,saidAt=0,head=""}))
	assert(H_.cap(25,300,400)==25 and math.abs(H_.cap(25,500,400)-20)<1e-9 and H_.cap(25,5000,400)==15)
end)
test("the word over someone: his key, the pad's face, none on a phone",function()
	local T=pure("TalkTag",{"key"})({})
	assert(T.key("Keyboard","E","ButtonX")=="E" and T.key("Gamepad","E","ButtonX")=="X" and T.key("Touch","E","ButtonX")==nil)
end)
test("the drawings of V6 are whole: every piece there, none over the engine's 1024",function()
	local index=fs.readFile("src/Client/InkArt.luau")
	local parts=tonumber(string.match(index,"parts=(%d+)"))
	local all=""
	for i=1,parts do all..=fs.readFile("src/Client/InkArt"..i..".luau") end
	local n=0
	for name,w,h in string.gmatch(index,'\n%s([%w_]+)={"[mp]",(%d+),(%d+)') do
		n+=1;assert(tonumber(w)<=1024 and tonumber(h)<=1024,name.." is too large")
		assert(string.find(all,'{"'..name..'",1,',1,true),name.." has no data")
	end
	assert(n>=28,n)
end)
-- (DESIGN 26/12, V7) nothing over its neighbour on the rail, a word that is true under it, his goal on the map
-- (31/12) Roblox gives pictures a small room, by device, and answers nil when it is spent. The whole of Client/Ink on stand-ins,
-- its threads on a clock of ours.
test("a picture refused for want of room is asked for again, a few at a time; one that cannot be made at all says so at once",function()
	local now,asleep,live,most,free,cannot,said=0,{},0,0,0,false,{}
	local function go(t) local ok,w=coroutine.resume(t);assert(ok,tostring(w));if coroutine.status(t)~="dead" then table.insert(asleep,{t=t,at=now+(w or 0)}) end end
	local function run(seconds) for _=1,seconds*20 do now+=.05;local list=asleep;asleep={};for _,s in list do if s.at<=now then go(s.t) else table.insert(asleep,s) end end end end
	local any;any=setmetatable({},{__index=function() return any end,__call=function() return any end})
	local art=H.load("Client/InkArt")
	local I=require("@lune/luau").load(fs.readFile("src/Client/Ink.luau"),{debugName="Ink",environment=setmetatable({
		script={Parent=setmetatable({},{__index=function(_,k) return k end})},require=function(k) return if k=="InkArt" then art elseif k=="InkData" then {size={64,64},d="",at={},kern={}} else any end,
		Color3={fromHex=function() return any end,new=function() return any end},Font={new=function() return any end},Enum={CreateContentResult={Success=1},CompressionAlgorithm=any,FontWeight=any},
		Vector2={new=function(x,y) return {X=x,Y=y} end,zero={X=0,Y=0}},Content={fromObject=function(o) return {of=o} end},warn=function(...) table.insert(said,table.concat({...}," ")) end,
		task={wait=function(t) coroutine.yield(t or 0) end,spawn=function(f) go(coroutine.create(f)) end},
		game={GetService=function(_,name) return if name=="EncodingService" then {Base64Decode=function(_,b) return b end,DecompressBuffer=function() return buffer.create(1024*1024) end} else {
			CreateEditableImage=function(_,o)
				if cannot then error("EditableImage is not enabled for this experience") end
				if now<free then return nil end
				live+=1;most=math.max(most,live)
				return {Size=o.Size,WritePixelsBuffer=function(_,_,size,px) assert(buffer.len(px)==size.X*size.Y*4) end,Destroy=function() live-=1 end}
			end,
			CreateDataModelContentAsync=function() coroutine.yield(.2);return 1,{kept=true} end} end}},{__index=getfenv()})})()
	local names={}
	for name,q in art.at do if q[1]=="m" then table.insert(names,name) end end
	table.sort(names);assert(#names>=12)
	local got={}
	local function ask(from,to) for i=from,to do go(coroutine.create(function() got[i]=I.art(names[i]) or false end)) end end
	ask(1,8);run(3)
	for i=1,8 do assert(got[i],names[i].." never came") end
	assert(most<=I.SLOTS and live==0,"at the same moment: "..most..", never given back: "..live)
	-- (the village's meshes hold the room for two seconds)
	free=now+2;ask(9,10);run(1);assert(got[9]==nil and got[10]==nil);run(4)
	assert(got[9] and got[10] and I.refused>=2 and #said==0,"given up: "..tostring(got[9])..", said "..#said)
	-- (none for as long as he is there: it is said, nobody waits for ever, and the page's next opening asks again)
	free=now+1e6;ask(11,11);run(8);assert(got[11]==false and #said==1,"still waiting")
	free=0;ask(11,11);run(1);assert(got[11],"never asked for again")
	-- (the setting of the game's page turned off: no use waiting)
	cannot=true;local at=now;ask(12,12);assert(got[12]==false and now==at and #said==2,"it waits for what cannot come")
	assert(live==0)
end)
test("the rail: a cut is turned, then made smaller, and never wider than its place",function()
	local D=pure("Dressing",{"fit","tag"})({amount=function(n) return tostring(n) end})
	local function wide(w,d,a,k) local q=math.rad(a);return k*(w*math.cos(q)+d*math.sin(q)) end
	-- (room enough: nothing moves)
	local a,k=D.fit(2,.5,1,4,20,60);assert(a==20 and k==1)
	-- (a large cut: turned first; a cut too large even so: smaller)
	local b,k2=D.fit(4,.5,1,3,20,60);assert(b>20 and b<=60 and k2>.99 and wide(4,.5,b,k2)<=3+1e-6)
	local c,k3=D.fit(9,2,1,3,20,60);assert(c==60 and k3<1 and math.abs(wide(9,2,c,k3)-3)<1e-6)
	local w,i=D.tag({kind="owned"},true);assert(w=="Worn" and i=="check")
	assert(D.tag({kind="owned"},true,"In use")=="In use" and D.tag({kind="owned"},false)=="Yours")
	local p,q=D.tag({kind="ryo",price=350},false);assert(p=="350" and q=="ryo")
	assert(D.tag({kind="earn"},false)=="To earn")
end)
test("the map: a goal out of it is held on its rim, on the way to it",function()
	local M=pure("MiniMap",{"held"})({})
	local x,y,out=M.held(10,-20,100,14);assert(x==10 and y==-20 and not out)
	x,y,out=M.held(300,400,100,14)
	assert(out and math.abs(math.sqrt(x*x+y*y)-86)<1e-9 and math.abs(y/x-4/3)<1e-9)
end)
test("the brush crosses the whole drawing, from off it to off it",function()
	local M=pure("PageMenu",{"tip"})({})
	assert(M.tip(0)<-.6 and M.tip(1)>.6 and M.tip(.7)>M.tip(.3))
end)
test("a line too long for the linen stops at a whole name",function()
	local M=pure("PageMenu",{"shorter"})({})
	assert(M.shorter("The Loudmouth, the Avenger, the Hard Worker")=="The Loudmouth, the Avenger…" and M.shorter("The Loudmouth, the Avenger…")=="The Loudmouth…" and M.shorter("One word")==nil)
end)
test("the techniques' drawings are whole, in a pack the menu does not open",function()
	local index=fs.readFile("src/Client/InkTech.luau")
	local all="";for i=1,tonumber(string.match(index,"parts=(%d+)")) do all..=fs.readFile("src/Client/InkTech"..i..".luau") end
	local n=0
	for name,w in string.gmatch(index,'\n%s(tech_[%w_]+)={"p",(%d+)') do n+=1;assert(tonumber(w)<=1024 and string.find(all,'{"'..name..'",1,',1,true),name) end
	assert(n==5 and not string.find(fs.readFile("src/Client/InkArt.luau"),"tech_",1,true))
end)
test("an aura of the shop has its drawing, and the one he tries is the game's own",function()
	local src=fs.readFile("src/Shared/CatalogStyle.luau")..fs.readFile("src/Shared/Catalog.luau")
	local drawn=fs.readFile("src/Client/InkAura.luau")
	local n=0
	for id in string.gmatch(src,'{id="(%w+)",slot="aura"') do n+=1;assert(string.find(drawn,"\n\t"..id.."={384,384,",1,true),id.." has no drawing (tools/design/atelier_v6/auras6.py)") end
	assert(n>=10,n)
	local D=pure("Dressing",{"auraOf"})({})
	assert(D.auraOf(nil)==nil and D.auraOf({id="AuraNone",none=true})==nil and D.auraOf({id="AuraEmber",tier=1})=="AuraEmber" and D.auraOf({id="AuraInk",fx="Aura.Ink"})=="AuraInk")
end)
test("behind an aura or a chakra: its drawing on a cloth it is seen on, the street for the rest",function()
	local flare=fs.readFile("src/Client/InkFlare.luau")
	local drawn=fs.readFile("src/Client/InkAura.luau")
	for id in string.gmatch(drawn,"\n\tAura(%w+)={") do assert(id=="None" or string.find(flare,"\n\tFlare"..id.."={288,432,",1,true),id) end
	assert(string.find(flare,"\n\tFlareChakra={288,432,",1,true))
	local C=function(v) return {ToHSV=function() return 0,0,v end} end
	local D=pure("Dressing",{"behind","auraOf"})({SHINES={aura=true,chakra=true},PALEBEHIND={AuraInk=true}})
	assert(D.behind("top",{id="x"})==nil and D.behind("aura",{id="AuraNone",none=true})=="night")
	local a,b=D.behind("aura",{id="AuraStorm",tier=2});assert(a=="night" and b=="FlareStorm")
	a,b=D.behind("aura",{id="AuraInk",fx="x"});assert(a=="linen" and b=="FlareInk")
	a,b=D.behind("chakra",{},C(.9));assert(a=="night" and b=="FlareChakra")
	assert(D.behind("chakra",{},C(.1))=="linen")
	-- (the catalogue's NO AURA is not marked `none`: he stayed in the pose of the last one)
	local N=pure("Dressing",{"nothing","auraOf"})({})
	assert(N.nothing("aura",{id="AuraNone"}) and not N.nothing("aura",{id="AuraInk",fx="x"}) and N.nothing("title",{none=true}) and not N.nothing("frame",{id="FrameWood"}))
end)
test("no kind hangs behind his head when there is room",function()
	local D=pure("Dressing",{"places"})({})
	local t=D.places(4,6,.015,.462,.291);assert(t[1]==1 and t[3]==3 and t[4]==5)
	t=D.places(6,6,.015,.462,.291);assert(t[6]==6 and t[4]==4)
	t=D.places(4,7,.3,1,nil);assert(t[4]==4)
end)
test("what he does in the dressing room goes on, and stops with reduced motion",function()
	local D=pure("Dressing",{"due"})({AGAIN=1})
	assert(D.due(true,true,0,false)==nil and D.due(true,false,.5,false)==nil and D.due(true,false,1.1,false)=="play")
	assert(D.due(false,false,0,false,2,1)==nil and D.due(false,false,0,false,2,2.1)=="keep" and D.due(false,false,0,false,nil,9)==nil)
	assert(D.due(true,false,9,true)==nil and D.due(false,false,0,true,2,9)==nil)
end)
test("an entry of the menu has two answers, in turn, all of known poses",function()
	local S=pure("MenuScene",{"answer"})({ACTS={a={1},settings={9}},AGAIN={a={2}}})
	assert(S.answer("a",1)[1]==1 and S.answer("a",2)[1]==2 and S.answer("a",3)[1]==1 and S.answer("way",2)[1]==9)
	local poses=fs.readFile("src/Client/MenuPoses.luau")..fs.readFile("src/Client/PagePoses.luau")
	for _,file in {"MenuScene","Dressing"} do
		for _,block in {"ACTS","AGAIN","REACT","KEEP"} do
			local _,_,body=string.find(fs.readFile("src/Client/"..file..".luau"),"\n%u%."..block.."=(%b{})")
			for name in string.gmatch(body or "",'{"(%u%w*)",') do assert(string.find(poses,"\n\t"..name.."={",1,true),file.." asks for a pose that is not there: "..name) end
		end
	end
end)
test("nothing read is under 13 px, whatever the screen",function()
	local K=pure("PageKit",{"read"})({LEAST={read=13}})
	assert(K.read(8.2)==13 and K.read(13.4)==13 and K.read(17.6)==18)
	for _,file in {"PageMenu","Dressing"} do local src=fs.readFile("src/Client/"..file..".luau");assert(not string.find(src,"fs%(if phone then 1[012] ") and not string.find(src,"read%(if [%w%.]*phone then 1[012] "),file.." has words too small for a phone") end
end)
print("NinjaDuel pages after the audit (DESIGN 25/12): "..passed.." PASS (headless; the look is a Studio check)")
