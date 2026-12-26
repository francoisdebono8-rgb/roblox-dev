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
		local _,_,body=string.find(src,"\n(function %u%."..n.."%b().-\nend)")
		assert(body or string.find(src,"\n(function %u%."..n.."[^\n]* end)\n"),file.."."..n.." is gone")
		body=body or select(3,string.find(src,"\n(function %u%."..n.."[^\n]* end)\n"))
		-- a one line function: only that line
		local line=string.match(body,"^[^\n]+")
		if string.find(line," end$") then body=line end
		table.insert(out,body)
	end
	local luau=require("@lune/luau")
	local letter=string.match(out[1],"^function (%u)%.")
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
print("NinjaDuel pages after the audit (DESIGN 25/12): "..passed.." PASS (headless; the look is a Studio check)")
