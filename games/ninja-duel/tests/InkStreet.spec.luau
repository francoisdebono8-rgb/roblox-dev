-- (DESIGN 19/12, passe commune 5) The street's ink: the leap's target that
-- closes in and snaps to the chakra (Client/InkMarks), the charge's ring,
-- the kit's seals (Client/InkStreet: cooling ink, the red tick, when they
-- show), the phone's arc round the jump button, the round map's goal
-- (Client/MiniMap.goalSpot).
local H=require("./Harness")
H.envBase.Font=setmetatable({new=function() return {} end},{})
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local Marks=H.load("Client/InkMarks")
local Street=H.load("Client/InkStreet")
test("the leap's ring closes in while held, snaps once ready",function()
	local a,b,c=Marks.leapLook(0),Marks.leapLook(.5),Marks.leapLook(.99)
	assert(a.scale>b.scale and b.scale>c.scale and not c.ready,"it closes in")
	assert(math.abs(a.scale-Marks.FROM)<1e-6)
	local r=Marks.leapLook(1.2,Marks.POP*2)
	assert(r.ready and r.scale==1 and r.dot==0 and r.alpha<a.alpha,"ready: whole, solid, its dot")
	assert(Marks.leapLook(1,0).scale>1,"the snap")
end)
test("the charge's ring breathes and turns",function()
	local a,b=Marks.chargeLook(0),Marks.chargeLook(.3)
	assert(a.turn~=b.turn and a.scale>.9 and a.scale<1.1)
end)
test("a seal: cooling ink, the seconds, the red tick when not paid",function()
	local cool=Street.seal({left=3,gap=6,paid=true,ready=false})
	assert(math.abs(cool.shade-.5)<1e-6 and cool.seconds=="3" and cool.faded and not cool.tick)
	assert(Street.seal({left=.4,gap=6,paid=true}).seconds=="0.4")
	local broke=Street.seal({left=0,gap=6,paid=false,ready=false})
	assert(broke.tick and broke.faded and broke.shade==0)
	local ready=Street.seal({left=0,gap=6,paid=true,ready=true})
	assert(ready.ready and not ready.faded and ready.seconds=="")
	-- (25/12) not learned yet: a padlock, no seconds, no red tick
	local shut=Street.seal({left=0,paid=true,ready=false,locked=true})
	assert(shut.lock and shut.faded and not shut.ready and not shut.tick and shut.seconds=="" and not ready.lock)
end)
test("the seals come when used, go after, stay while something runs",function()
	assert(not Street.wanted({now=10,techs={}}))
	assert(Street.wanted({now=10,usedAt=8.5,techs={}}))
	assert(not Street.wanted({now=10,usedAt=5,techs={}}))
	assert(Street.wanted({now=10,charging=true}))
	assert(Street.wanted({now=10,chakra=40,max=100,techs={}}))
	assert(Street.wanted({now=10,techs={{left=2}}}))
end)
-- (21/12, François: « on a pas accès à notre kit de mouv et d'attaque en jeu »)
test("his moves are shown one at a time, each gone once done, none once he knows his kit",function()
	local done={}
	local seen={}
	for _=1,#Street.LESSON do
		local step=Street.lesson(done,0)
		assert(step and step.key~="" and step.word~="" and not done[step.id],"a step again, or none")
		table.insert(seen,step.id);done[step.id]=true
	end
	assert(seen[1]=="Light" and table.find(seen,"Flip") and table.find(seen,"Leap") and table.find(seen,"Tech"),"strike first; the flip, the leap and the jutsu too")
	assert(Street.lesson(done,0)==nil,"the lesson never ends")
	assert(Street.lesson({},Street.LESSON_UNTIL)==nil,"taught to one who knows")
	assert(Street.IDLE<.6,"at rest his kit cannot be seen")
end)
test("a phone has its strike, its dash and its guard, clear of the seals and on the screen",function()
	local jump={x=720,y=285,w=70,h=70}
	local arc,moves=Street.arc(jump),Street.moves(jump)
	for _,name in {"Light","Dodge","Guard"} do
		local m=moves[name]
		assert(m.x>0 and m.y-moves.size/2>0,name.." off the screen")
		for i=1,4 do assert(math.sqrt((m.x-arc[i].x)^2+(m.y-arc[i].y)^2)>(moves.size+arc.size)/2,name.." over seal "..i) end
	end
end)
-- (23/12, seen at 844 x 390: the guard under the map, the scroll and the
-- place's name under his jutsu)
test("a phone: his moves, the map, the scroll, RUN and the jump button all apart and on the screen",function()
	local L=H.load("Client/HubLayout")
	for _,size in {{750,390},{844,390},{932,430},{667,375},{800,360},{390,844}} do
		local v={X=size[1],Y=size[2]}
		local where=size[1].."x"..size[2]
		local o=L.compute(v,58,true)
		local jump=L.jump(v)
		local arc,moves=Street.arc(jump),Street.moves(jump)
		local function disc(m,s) return {x=m.x,y=m.y,r=s/2} end
		local list={}
		for i=1,4 do list["seal "..i]=disc(arc[i],arc.size) end
		list.charge=disc(arc.charge,arc.size)
		for name,m in {Guard=moves.Guard,Light=moves.Light,Dodge=moves.Dodge} do list[name]=disc(m,moves.size) end
		for name,r in {map=o.ink.map,jump=o.jump,run=o.run} do list[name]=disc({x=r.x+r.w/2,y=r.y+r.h/2},r.w) end
		for a,p in list do
			assert(p.x-p.r>=0 and p.x+p.r<=v.X+1 and p.y-p.r>=0 and p.y+p.r<=v.Y+1,a.." off a "..where.." screen")
			for b,q in list do
				if a<b then
					local d=math.sqrt((p.x-q.x)^2+(p.y-q.y)^2)
					assert(d>=p.r+q.r-2,string.format("%s over %s at %s (%.0f px apart, %.0f needed)",a,b,where,d,p.r+q.r))
				end
			end
			-- the scroll is a square: its nearest point
			local m=o.ink.menu
			local nx,ny=math.clamp(p.x,m.x,m.x+m.w),math.clamp(p.y,m.y,m.y+m.h)
			assert(math.sqrt((p.x-nx)^2+(p.y-ny)^2)>=p.r-1,a.." over the scroll at "..where)
		end
		assert(o.ink.menu.w>=44,"the scroll is too small for a finger at "..where)
		assert(o.ink.pill.x+o.ink.pill.w<=o.ink.menu.x,"the goal over the scroll at "..where)
	end
end)
test("the phone's arc: above the jump button, clear of RUN on its left",function()
	local jump={x=900,y=300,w=120,h=120}
	local arc=Street.arc(jump)
	local run={x=jump.x-14-jump.w,y=jump.y,w=jump.w,h=jump.h}
	for i=1,4 do
		local p=arc[i]
		assert(p.y<jump.y,"seal "..i.." above the jump")
		local inRun=p.x>run.x-arc.size/2 and p.x<run.x+run.w+arc.size/2 and p.y>run.y-arc.size/2
		assert(not inRun,"seal "..i.." clear of RUN")
		if i>1 then local q=arc[i-1];assert(math.sqrt((p.x-q.x)^2+(p.y-q.y)^2)>=arc.size,"seals "..(i-1).." and "..i.." apart") end
	end
	assert(arc.charge.x+arc.size/2<=jump.x+jump.w*1.5-10,"the charge on screen")
	assert(arc.charge.y+arc.size/2<=jump.y,"the charge above the jump")
	for i=1,4 do local p=arc[i];assert(math.sqrt((p.x-arc.charge.x)^2+(p.y-arc.charge.y)^2)>=arc.size,"the charge clear of seal "..i) end
end)
test("the round map rings the place the goal points at",function()
	local Map=H.load("Client/MiniMap")
	assert(Map.goalSpot(nil)==nil and Map.goalSpot({state="loading"})==nil)
	assert(Map.goalSpot({state="ready",needStarter=true})=="Gate")
	local first=Map.goalSpot({state="ready",starter="Leaf",owned={Leaf=true},mastery={Leaf=0}})
	assert(first=="Training","his first duel: Lee's ground, got "..tostring(first))
	assert(Map.goalSpot({state="ready",starter="Leaf",owned={Leaf=true},mastery={Leaf=5},story={next={kind="exam"}}})=="Hall")
end)
test("Konoha's marks: the shops' blue noren only, the seal on the middle one",function()
	local K=H.load("Client/KonohaInk")
	local roblox=require("@lune/roblox")
	local C=roblox.Color3.fromRGB
	assert(K.isShopNoren(C(74,96,138)),"the shops' blue")
	assert(not K.isShopNoren(C(240,236,226)) and not K.isShopNoren(C(214,64,48)),"Ichiraku's white, a red banner")
	local V=roblox.Vector3.new
	local m=K.middle({{at=V(0,5,-1.2),n=1},{at=V(0,5,0),n=2},{at=V(0,5,1.2),n=3}})
	assert(m.n==2 and K.middle({})==nil)
end)
print(string.format("InkStreet: %d passed",passed))
