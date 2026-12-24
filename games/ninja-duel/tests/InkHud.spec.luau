-- (DESIGN 18/12, version 2 of « Konoha en marche ») The ink HUD's pure parts
-- (Client/InkLogic) and its places at every window size (Client/HubLayout's
-- `ink`): the goal, the round map and the scroll under Roblox's top bar,
-- inside the window and apart; the menu column at most 60 % of the width;
-- the chakra's five natures; the eight's three states; the cut title's
-- geometry (a half turned with its window lands where it must).
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local L=H.load("Client/HubLayout")
local I=H.load("Client/InkLogic")

local SIZES={
	{1920,1080,false},{2560,1440,false},{1600,900,false},{1366,768,false},{1280,720,false},{1024,600,false},
	{1024,768,true},{844,390,true},{932,430,true},{667,375,true},{390,844,true},{360,640,true},
}
local function v(x,y) return {X=x,Y=y} end
local function fmt(r) return string.format("%.0f..%.0f x %.0f..%.0f",r.x,r.x+r.w,r.y,r.y+r.h) end

test("the ink HUD's pieces: under Roblox's bar, inside the window, apart",function()
	for _,size in SIZES do for _,inset in {36,58} do
		local X,Y=size[1],size[2]
		local o=L.compute(v(X,Y),inset,size[3]).ink
		assert(o,"no ink layout")
		for _,k in {"pill","map","menu"} do
			local r=o[k]
			assert(r.y>=inset,string.format("%s under Roblox's bar at %dx%d: %s",k,X,Y,fmt(r)))
			assert(r.x>=0 and r.x+r.w<=X+.5 and r.y+r.h<=Y+.5,string.format("%s off a %dx%d window: %s",k,X,Y,fmt(r)))
		end
		assert(not L.overlap(o.pill,o.map),"goal over the map at "..X.."x"..Y)
		assert(not L.overlap(o.menu,o.map),"scroll over the map at "..X.."x"..Y)
		-- (23/12: on a phone on its side its rows take two columns)
		assert(o.panel.w<=X*(if o.panel.two then .7 else .6)+.5,"the menu too wide at "..X.."x"..Y)
		assert((o.panel.two==true)==(size[3]==true and Y<=L.PHONE and X>Y),"two columns at "..X.."x"..Y)
		assert(o.band.x>=0 and o.band.x+o.band.w<=X+.5,"band off the window at "..X.."x"..Y)
		if size[3] then
			local jump=L.jump(v(X,Y))
			assert(not L.overlap(o.menu,jump),"scroll over the jump button at "..X.."x"..Y)
		end
	end end
end)

test("the goal's stroke is as long as its words, never shorter than its place nor over the map",function()
	assert(I.strokeWidth(100,470,1200)==470,"a short goal: the stroke as it was")
	local w=I.strokeWidth(400,470,1200)
	assert(w>470 and 400/w<=I.STROKE_FULL+1e-6,"a long line on full ink")
	assert(I.strokeWidth(900,470,700)==700,"no further than the map")
	assert(I.strokeWidth(900,470,300)==470 and I.strokeWidth(900,470)==470,"no room: its place")
end)

test("the chakra: five natures, the wind without one",function()
	for _,n in {"Fire","Wind","Lightning","Earth","Water"} do assert(I.CHAKRA[n],n) end
	assert(I.chakraOf(nil)==I.CHAKRA.Wind and I.chakraOf("Nope")==I.CHAKRA.Wind)
	assert(I.chakraOf("Fire")==I.CHAKRA.Fire)
	assert(I.natureLine("Water")=="Chakra · Water" and I.natureLine(nil)=="No nature yet")
end)

test("the eight: the three at the gate first, then the next one, seals on the beaten",function()
	local s=I.eightStates(nil,I.ORDER)
	assert(s.Legion=="target" and s.Lion=="target" and s.Leaf=="target" and s.Sand=="unmet")
	s=I.eightStates({beaten={Lion=true},order=I.ORDER},I.ORDER)
	assert(s.Lion=="beaten" and s.Legion=="target" and s.Leaf=="unmet","after a win: the next unbeaten only")
	local n=0 for _,st in s do if st=="target" then n+=1 end end
	assert(n==1)
	s=I.eightStates({beaten={Legion=true,Lion=true,Leaf=true,GentleFist=true,Sand=true,Copycat=true,Mirage=true,Flashstep=true}},I.ORDER)
	for _,kit in I.ORDER do assert(s[kit]=="beaten") end
	for _,kit in I.ORDER do assert(I.FACES[kit],"a face for "..kit) end
end)

test("a goal that waited behind a page and is done by then is not announced",function()
	-- (24/12, Studio: « YOUR FIRST DUEL », coming back from it)
	assert(I.stale({nil,"YOUR FIRST DUEL","TALK TO THE HARD WORKER",5},"BEAT ONIGIRI KEN"),"an old goal is said")
	assert(not I.stale({nil,"Beat Onigiri Ken","",5},"BEAT ONIGIRI KEN") and not I.stale({nil,"X","",5},"") and not I.stale(nil,"X"),"the goal of now is not")
	assert(not I.stale({"THE HARD WORKER","LEVEL 4","",3,{shine=true}},"BEAT ONIGIRI KEN"),"a level is always said")
end)

test("the cut title: a half turned with its window lands where it must",function()
	local V2=H.envBase.Vector2
	for _,deg in {-4,0,7} do
		local wc,ws,cs=V2.new(300,40),V2.new(780,120),V2.new(600,110)
		local want=V2.new(-3,0)
		local at=I.unturn(want,cs,wc,ws,deg)
		-- the child's centre in the window, turned by the window back into the container
		local c=at+cs/2-ws/2
		local r=math.rad(deg)
		local back=V2.new(c.X*math.cos(r)-c.Y*math.sin(r),c.X*math.sin(r)+c.Y*math.cos(r))+wc
		local expect=want+cs/2
		assert(math.abs(back.X-expect.X)<1e-3 and math.abs(back.Y-expect.Y)<1e-3,string.format("%d°: %.3f,%.3f vs %.3f,%.3f",deg,back.X,back.Y,expect.X,expect.Y))
	end
end)

print(string.format("InkHud: %d passed",passed))
