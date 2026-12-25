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
test("a shelf: his first, no price over them, nothing that is not on sale",function()
	local D=pure("Dressing",{"group","shelved","place"},{D={COLS=3}})({COLS=3})
	assert(D.group({kind="equipped"})=="yours" and D.group({kind="ryo"})=="get" and D.group({kind="soon"})=="later")
	local list=D.shelved({yours={1,2},get={3},later={4}})
	assert(#list==3 and list[1]==1 and list[3]==3)
	local row,col=D.place(5,3);assert(row==2 and col==2)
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
		for model,_,v,m in string.gmatch(s,'{"(%w+)",{name="(%w+)".-,n=(%d+),m=(%d+)') do
			n+=1;models[model]=true
			assert(tonumber(v)<65535 and tonumber(m)<20000,model)
		end
	end
	for _,k in {"UiCourt","UiShelf","UiSign","UiSalle","UiPost","UiLamp","UiRoll","UiRollShut","UiTie","UiScroll","UiMakimono","UiShuriken","UiKnotTied","UiKnotPoint","UiEma","UiEmaDark"} do assert(models[k],k.." is missing") end
	assert(n>20)
end)
print("NinjaDuel pages after the audit (DESIGN 25/12): "..passed.." PASS (headless; the look is a Studio check)")
