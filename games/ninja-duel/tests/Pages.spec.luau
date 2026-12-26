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
test("the pages are behind the switch, and it is off",function()
	local config=fs.readFile("src/Shared/Config.luau")
	assert(string.find(config,"UI4%s*=%s*false"),"the new pages are on in the game")
	for _,file in {"InkHud","HubClient"} do assert(string.find(fs.readFile("src/Client/"..file..".luau"),"PageKit.enabled()",1,true),file.." opens them without the switch") end
	assert(string.find(fs.readFile("src/Client/UI.luau"),"PageKit).enabled()",1,true))
end)
-- (26/12, passe commune 6) on in the place François plays in, off in the release until he says yes
test("the switch: off for the players, on or off in Studio as the place says; the key goes both ways, nothing of it in the release",function()
	local studio,set,config=true,nil,false
	local env={RunService={IsStudio=function() return studio end},workspace={GetAttribute=function(_,k) return if k=="NinjaUI4" then set else nil end},
		game={GetService=function() return {NinjaDuel={Config="config"}} end},require=function() return {UI4=config} end}
	local K=pure("PageKit",{"enabled"},env)({})
	assert(K.enabled()==false,"on with nothing said")
	set=true;assert(K.enabled()==true,"the work place does not open on them")
	set=false;config=true;assert(K.enabled()==false,"F3 cannot show those before them once Config.UI4 is on")
	set=nil;assert(K.enabled()==true,"Config.UI4 no longer turns them on")
	studio,config,set=false,false,true;assert(K.enabled()==false,"an attribute turns them on for the players")
	config=true;assert(K.enabled()==true,"never on in the game")
	-- build.py: the debug and the filming places, not the native battery, not the release (tests/test_build_isolation.py reads the places)
	local build=fs.readFile("build.py")
	assert(string.find(build,"else: prefix+='workspace:SetAttribute(\"NinjaUI4\",true)",1,true),"the work places do not open on them")
	-- the key: its module is a debug one, what it calls exists, each way
	local Dev=fs.readFile("src/Client/DevPages.luau")
	assert(string.find(Dev,"IsStudio() then return nil end",1,true) and string.find(Dev,"Enum.KeyCode.F3",1,true))
	for file,call in {InkHud="function Ink:swap4(on)",TalkTag="function T.stop()",PageHud="function H.clear(self)",UI="function UI.pageHud(again)"} do
		assert(string.find(fs.readFile("src/Client/"..file..".luau"),call,1,true),file.." no longer has "..call)
	end
	for _,file in {"InkHud","HubClient","UI","PageMenu","VillageHud"} do assert(not string.find(fs.readFile("src/Client/"..file..".luau"),"require(script.Parent.DevPages",1,true),file.." needs a debug module") end
	local W=pure("DevPages",{"words"})({})
	assert(string.find(W.words(true),"F3",1,true) and W.words(true)~=W.words(false))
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
	local I=pure("Ink",{"line"})({})
	local at={gA={0,0,1,1,0,0,.8},gT={0,0,1,1,0,0,.8},gV={0,0,1,1,0,0,.8}}
	local l,w=I.line("ta v",at,{TA=-.1})
	assert(#l==3 and l[1][1]=="gT" and math.abs(l[2][2]-.739)<1e-6 and l[3][2]>l[2][2]+1 and w>l[3][2])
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
print("NinjaDuel pages after the audit (DESIGN 25/12): "..passed.." PASS (headless; the look is a Studio check)")
