-- The figures of the village's jumps (25/12, François: « que les saltos, ça soit
-- moins répétitif, qu'il y en ait plusieurs, de plusieurs formes, que ça
-- s'adapte un peu au mouvement », « de vrais animes ninja retravaillé dans
-- blender »). Client/HubFlips draws them, Client/HubMove times them,
-- Client/HubBody plays them and their way down, Server/Hub.pose passes them on.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Instance=roblox.Instance
local Vector3=roblox.Vector3
local Flips=H.load("Client/HubFlips")
local Authored=H.load("Client/AuthoredMotion")
local Body=H.load("Client/HubBody")
local Move=H.load("Client/HubMove")
local Hub=H.load("Server/Hub")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local function clip(move) return Authored.clip("Lion."..move) end

test("every figure and every way down is a clip; a figure says where its turn begins and ends",function()
	for name,spec in Flips.LIST do
		local c=clip(spec.clip)
		assert(c,name..": no clip")
		if name~="Wall" then
			local spin,open=c.markers.spin,c.markers.open
			assert(spin and open and 0<spin and spin<open and open<c.length,name..": no turn in it")
			-- (what `time` promises: over it, the turn keeps its pace)
			assert(spec.level or spec.time>=(open-spin)+(c.length-(open-spin))*Flips.LEAST-.021,name.." is rushed at the least time it asks for")
		end
		assert(Flips.landing(spec.clip)==Flips.LANDS[spec.land],name..": no way down")
	end
	for name,move in Flips.LANDS do assert(clip(move),name..": no clip") end
	assert(clip(Flips.ROLL),"no roll")
	assert(Flips.landing("Parkour.Leap")==nil and Flips.landing(nil)==nil,"a way down from no figure")
end)

test("none is the same twice: thirteen figures, the last two never drawn again, his way decides",function()
	local n=0;for _ in Flips.LIST do n+=1 end
	assert(n==#Flips.ORDER and n==Hub.FIGURES,"the list, the order and the server do not agree on how many")
	for _,name in Flips.ORDER do assert(Flips.LIST[name],name.." is not a figure") end
	local seed=5
	local function roll() seed=(seed*1103515245+12345)%2147483648;return seed/2147483648 end
	local kinds={{kind="bound",speed=36,forward=1,side=0,time=1},{kind="bound",speed=0,time=.95},{kind="leap",rise=5,drop=0,speed=60,forward=1,side=0,time=.9},{kind="leap",rise=40,drop=0,speed=60,time=1.4},{kind="kick",speed=40,time=1}}
	for i,m in kinds do
		local last,before,seen,count=nil,nil,{},0
		for _=1,300 do
			local name=Flips.pick(m,last,before,roll())
			assert(name~=last and name~=before,"move "..i..": "..name.." again")
			assert(Flips.LIST[name].time<=m.time,"move "..i..": no time for "..name)
			before,last=last,name
			if not seen[name] then seen[name]=true;count+=1 end
		end
		assert(count>=(if i==1 then 7 else 4),"move "..i..": only "..count.." figures")
	end
	-- to his right, to his left; going back; from high
	for _=1,60 do
		local r=roll()
		local name,mirror=Flips.pick({kind="bound",speed=36,forward=.2,side=.9,time=1},nil,nil,r)
		local _,other=Flips.pick({kind="bound",speed=36,forward=.2,side=-.9,time=1},nil,nil,r)
		local way=Flips.LIST[name].way
		if way then assert(mirror==(way<0) and other==(way>0),name.." goes the wrong way") end
		local back=Flips.pick({kind="bound",speed=36,forward=-1,side=0,time=1},nil,nil,r)
		assert(back=="Back" or back=="Flash" or back=="Layout","going back: "..back)
		local far=Flips.pick({kind="bound",speed=36,forward=1,side=0,time=1.5,drop=50},nil,nil,r)
		assert(far=="Dive" or far=="Layout" or far=="Double" or far=="Cork","off a roof: "..far)
	end
	-- no time for anything: still a figure
	assert(Flips.LIST[(Flips.pick({kind="leap",time=.2},"Glide","Front",.5))],"a short hop has none")
end)

test("the turn keeps its pace whatever the flight; it is over when he lands",function()
	for name,spec in Flips.LIST do
		local c=clip(spec.clip)
		if name=="Wall" or spec.level then continue end
		local turn=c.markers.open-c.markers.spin
		for _,time in {spec.time,c.length*.9,c.length,1.5,2.4} do
			local last,began,ended=-1,nil,nil
			for i=0,math.floor(time*240) do
				local el=i/240
				local t=Flips.clock(c,el,time)
				assert(t and t>=last-1e-6 and t<=c.length,name..": the clip goes back")
				if not began and t>=c.markers.spin then began=el end
				if not ended and t>=c.markers.open then ended=el end
				last=t
			end
			assert(Flips.clock(c,time,time)>c.length*.99,name.." is not open when he lands")
			assert(began and ended and math.abs((ended-began)-turn)<.03,string.format("%s in %.2f s: a turn of %.2f s made in %.2f",name,time,turn,ended-began))
		end
		assert(Flips.clock(c,c.length+.1,nil)==nil,name.." never ends")
	end
end)

test("how long the jump lasts: up and down again, from a roof, onto a roof out of reach",function()
	assert(math.abs(Move.airTime(70,0,140)-1)<1e-6,"on the flat")
	assert(Move.airTime(70,40,140)>1.3,"off a roof")
	assert(Move.airTime(70,-10,140)<1 and Move.airTime(70,-40,140)==nil,"onto a roof")
end)

test("the figure and its flight reach the others",function()
	for i,name in Flips.ORDER do
		for _,mirror in {false,true} do
			local fly={code=Flips.code(name,mirror),time=.96}
			for _,pose in {"leap","kick","lunge"} do
				local said,code,time=Hub.readPose(Move.told(pose,fly))
				assert(said==pose and time==.96,pose.." does not pass: "..Move.told(pose,fly))
				local n,m=Flips.read(code)
				assert(n==name and m==mirror,"another figure: "..tostring(n))
			end
		end
	end
	assert(Hub.readPose(Move.told("leap",nil))=="leap" and Hub.readPose(Move.told("leap",{code="3m"}))=="leap","a leap without its flight is refused")
	assert(Hub.readPose("leap/14")==nil and Hub.readPose("leap/3/999")==nil and Hub.readPose("climb/3")==nil and Hub.readPose("leap/3;x")==nil,"what is not one passes")
	local w={}
	local facts=Body.crowdFacts(w,5,1/60,Vector3.new(30,8,0),false,"leap",1,"Leaf",nil,0,nil,nil,false,"4m",.96)
	assert(facts.fly and facts.fly.clip==Flips.LIST.Side.clip and facts.fly.mirror and facts.fly.time==.96 and facts.lungeTime==nil,"the others do not see it")
end)

test("he comes down the way his figure ends, on the same side; running, he rolls and runs on",function()
	local function land(name,mirror,speed)
		local b=Body.new(Authored);b.kit="Leaf"
		local function frame(f) f.dt=1/60;f.kit="Leaf";f.vy=f.vy or 0;return Body.choose(b,f) end
		local fly={clip=Flips.LIST[name].clip,mirror=mirror,at=1,time=1}
		frame({now=.9,speed=speed,grounded=true})
		local mid=frame({now=1.5,speed=speed,vy=-60,grounded=false,fly=fly})
		assert(mid.move==fly.clip and mid.mirror==mirror,"not his figure: "..mid.move)
		frame({now=1.98,speed=speed,vy=-70,grounded=false,fly=fly})
		return frame({now=2,speed=speed,vy=0,grounded=true}),frame({now=2.1,speed=speed,vy=0,grounded=true}),frame({now=2.2,speed=Body.ROLL_MOVING+20,vy=0,grounded=true})
	end
	for name,spec in Flips.LIST do
		for _,mirror in {false,true} do
			local first,_,run=land(name,mirror,0)
			assert(first.move==Flips.LANDS[spec.land] and first.mirror==mirror,name.." comes down in "..first.move)
			assert(run.move~=first.move,name..": he runs and the landing holds him")
		end
	end
	local roll,still,later=land("Back",true,40)
	assert(roll.move==Flips.ROLL and roll.mirror==true and still.move==Flips.ROLL and later.move==Flips.ROLL,"running: "..roll.move)
	-- he strikes, guards or gathers again before the end of it: the landing lets go
	for _,does in {{act="Light1",actAt=2.1},{act="Guard",actAt=2.1},{gather=0}} do
		local b=Body.new(Authored);b.kit="Leaf"
		local function frame(f) f.dt=1/60;f.kit="Leaf";f.speed=0;return Body.choose(b,f) end
		frame({now=1.98,vy=-70,grounded=false,fly={clip=Flips.LIST.Back.clip,at=1,time=1}})
		assert(frame({now=2,vy=0,grounded=true}).move==Flips.LANDS.Three,"no landing")
		does.now,does.vy,does.grounded=2.12,0,true
		assert(frame(does).move~=Flips.LANDS.Three,"the landing holds him: "..tostring(does.act))
	end
	-- a blow made before he landed does not take it from him
	local late=Body.new(Authored);late.kit="Leaf"
	Body.choose(late,{now=1.98,dt=1/60,kit="Leaf",speed=0,vy=-70,grounded=false,fly={clip=Flips.LIST.Back.clip,at=1,time=1}})
	assert(Body.choose(late,{now=2,dt=1/60,kit="Leaf",speed=0,vy=0,grounded=true,act="Light1",actAt=.4}).move==Flips.LANDS.Three,"an old blow takes the landing")
	-- no figure (he only fell): crouched, a hand on the ground from very high
	local b=Body.new(Authored);b.kit="Leaf"
	local function fell(vy,now)
		Body.choose(b,{now=now,dt=1/60,kit="Leaf",speed=0,vy=vy,grounded=false})
		return Body.choose(b,{now=now+.02,dt=1/60,kit="Leaf",speed=0,vy=0,grounded=true}).move
	end
	assert(fell(-80,3)==Flips.LANDS.Squat and fell(-150,6)==Flips.LANDS.Three,"a fall without a figure")
end)
print(string.format("NinjaDuel hub flips: %d PASS",passed))
