-- (25/12, François on the fight in the air: « après, vois les animes en l'air, tout ce qui peut intervenir dans un duel », then,
-- having seen it: « il y a des enchaînements pas logiques par rapport aux persos, des enchaînements dans les airs pas cohérents
-- non plus (plusieurs plongeons vers le sol) ; pour Lee ça peut être intéressant mais il faut qu'il prenne l'adversaire avec lui
-- et lui fasse cogner »)
-- One kit comes down with the last blow of an air string, and it is with the other one in his arms: the floor is the blow. The
-- seven others send the body down and stay up there. A body thrown down falls on its back, is hit by the floor, and lies there:
-- it does not stand up for an instant on its way in. (Poses: tools/blender/p11_poses.py; clips: p11_air.py; the server's rule:
-- Brawler.falls, takeHold, carried, crash, FLOOR.) The clips are made on the server's times: after a change of them,
--   lune run tools/syphodev/blow_times.luau T.json && python3 tools/blender/p11_air.py OUT T.json --write
local H=require("./Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
local Attacks=H.load("Shared/Attacks")
local Fighters=H.load("Shared/Fighters")
local MoveGraphs=H.load("Shared/MoveGraphs")
local Presentation=H.load("Client/Presentation")
local Brawler=H.load("Server/Brawler")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local run=require("../tools/syphodev/drawn_fight")(H)
local passed=0
local function test(name,fn)
	H.clearWalls()
	local ok,err=pcall(fn)
	H.clearWalls()
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local KITS={"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function ev(a,name) return a.events and a.events[name] or 0 end
local function step(c,t) for _=1,math.floor(t/.01+.5) do H.step(c,.01) end end
local function pelvis(o) return o.root.Rotation*(o.joints.Root or H.C.identity).Rotation end
local function turned(a,b) local _,d=(a:Inverse()*b):ToAxisAngle();return math.deg(math.abs(d)) end
local function slams(f) local out={};for _,h in f.hits do if h.move=="Slam" then table.insert(out,h) end end;return out end
local fights={}
local function fight(kit,plan) local k=kit.." "..plan;fights[k]=fights[k] or run(kit,nil,3.4,99,{"plan",plan});return fights[k] end

test("every blow of the air is each kit's own and has its answer, made on the server's times",function()
	local n=0
	for _,kit in KITS do
		for _,blow in {"Air1","Air2","AirDrive","AirSpike","AirSwitch","Slam","AirFlip"} do
			local clip=Authored.clip(kit.."."..blow)
			if kit=="Sand" and (blow=="AirDrive" or blow=="AirSpike" or blow=="AirSwitch" or blow=="AirFlip") then continue end
			assert(clip,kit.." has no "..blow.." of his own")
			local p=Fighters[kit].AttackProfile[blow] or {}
			local lands=Attacks[blow].startup*(p.startup or 1)
			assert(math.abs(clip.markers.contact-lands)<.012,string.format("%s.%s lands at %.3f, its clip at %.3f (p11_air.py again)",kit,blow,lands,clip.markers.contact))
			n+=1
			if blow~="AirFlip" then
				local taken=Authored.clip("Taken."..kit.."."..blow)
				assert(taken and math.abs(taken.markers.hit-Presentation.SNAP)<.002,kit.."."..blow.." is taken like any other blow")
			end
		end
	end
	assert(n==52,n.." blows")
end)

test("the seven send him down and stay up there: he alone goes to the floor, and lies on his back",function()
	for _,x in {{"Lion","air.slam"},{"Lion","air.plain"},{"Flashstep","air.slam"},{"Mirage","air.slam"},{"GentleFist","air.slam"},{"Sand","air.slam"},{"Copycat","air.slam"},{"Legion","air.slam"}} do
		local kit,plan=x[1],x[2]
		assert(not (MoveGraphs[kit] or {}).airCarry,kit.." takes him down too")
		local f=fight(kit,plan)
		local hits=slams(f)
		assert(#hits>=1,kit..": the air string's end never landed")
		local at=hits[#hits].frame+1
		local up=f.frames[at].a.root.Position.Y
		local touched
		for i=at,math.min(at+60,#f.frames) do if f.frames[i].b.root.Position.Y<3.3 then touched=i;break end end
		assert(touched and touched-at<=30,kit..": the body was not driven to the floor")
		for i=at,touched do assert(up-f.frames[i].a.root.Position.Y<3,kit..": he plunges after the body he has sent away") end
		-- a third of a second later: on the floor, chest up
		local lying=f.frames[touched+20].b
		assert(lying.reaction=="Knockdown" and lying.root.Position.Y<3.3,kit..": he does not stay on the floor")
		assert(pelvis(lying).LookVector.Y>.8,string.format("%s: not on his back (%.2f)",kit,pelvis(lying).LookVector.Y))
		-- and the one who sent him there comes down on his feet
		local landed
		for i=at,#f.frames do if f.frames[i].a.root.Position.Y<3.7 then landed=f.frames[i].a;break end end
		assert(landed and not landed.reaction and pelvis(landed).UpVector.Y>.7,kit..": he does not land on his feet")
	end
end)

test("Leaf takes him down in his arms: held, then the floor, the two of them together all the way, whichever hold it is",function()
	for _,plan in {"air.plain","air.finisher","air.gate"} do
		local f=fight("Leaf",plan)
		local hits=slams(f)
		assert(#hits==2,plan..": "..#hits.." contacts (the hold, then the floor)")
		local hold,floor=hits[1],hits[2]
		assert(hold.lost<(hold.lost+floor.lost)*.4,string.format("%s: the hold does most of it (%.1f, then %.1f)",plan,hold.lost,floor.lost))
		local first,last=f.frames[hold.frame+1],f.frames[floor.frame+1]
		assert(first.b.root.Position.Y-last.b.root.Position.Y>8,plan..": he did not take him to the floor")
		for i=hold.frame+3,floor.frame do
			local a,b=f.frames[i].a,f.frames[i].b
			assert(b.reaction=="Grabbed",plan..": he let go of him on the way ("..tostring(b.reaction)..")")
			local gap=(a.root.Position-b.root.Position).Magnitude
			assert(gap<2.6,string.format("%s: %.1f studs apart on the way down",plan,gap))
		end
		-- under him, on his back, before the floor comes
		assert(pelvis(f.frames[floor.frame-2].b).LookVector.Y>.8,plan..": the floor does not hit him in the back")
		assert(f.frames[floor.frame+3].a.root.Position.Y<3.6,plan..": he is still up there when the other one hits the floor")
	end
	-- three holds, not one: his finishers are not the plain slam
	local names={}
	for plan,name in {["air.plain"]="Slam",["air.finisher"]="SlamOver",["air.gate"]="SlamFist"} do
		local h=slams(fight("Leaf",plan))[1]
		local seen=fight("Leaf",plan).frames[h.frame+4].b.seen.hitMove
		assert(seen=="Leaf."..name,plan.." holds him as "..tostring(seen))
		assert(Authored.has("Leaf."..name) and Authored.has("Taken.Leaf."..name),name.." is not drawn")
		names[name]=true
	end
	-- no strength left for it (LeafHeel): a heel, and he stays up there
	local f=fight("Leaf","air.hurt")
	local hits=slams(f)
	assert(#hits==1 and f.frames[hits[1].frame+4].b.reaction=="Knockdown","hurt, he still takes him down")
	assert(f.frames[hits[1].frame+1].a.root.Position.Y-f.frames[hits[1].frame+16].a.root.Position.Y<3,"the heel is a plunge")
	assert(Motion.holdClip("Leaf","LeafHeel")==nil and Motion.holdClip("Leaf",nil)=="Slam" and Motion.holdClip("Lion",nil)==nil,"who holds, and who strikes")
end)

test("no body turns over in one image: only a blow, or the floor, does that to it",function()
	for _,kit in KITS do
		for _,plan in {"air.slam","air.plain","air.spike","air.string"} do
			if kit=="Sand" and plan=="air.spike" then continue end
			local f=fight(kit,plan)
			local struck={}
			for _,h in f.hits do for i=h.frame-1,h.frame+4 do struck[i]=true end end
			for i=2,#f.frames do
				-- (driven into the floor: it comes back up from it)
				if f.frames[i].b.reaction~=f.frames[i-1].b.reaction then for k=i-1,i+3 do struck[k]=true end end
			end
			for i=2,#f.frames do
				if not struck[i-1] then
					local d=turned(pelvis(f.frames[i-1].b),pelvis(f.frames[i].b))
					assert(d<50,string.format("%s %s: the struck body turns %.0f degrees in one image (%d, %s)",kit,plan,d,i-1,tostring(f.frames[i].b.reaction)))
				end
			end
		end
	end
end)

test("the floor names what it does: hard, soft, a bounce; and leaves alone what never left it",function()
	local function drop(high,speed,kind)
		local c,a,b=H.duel("Lion","Leaf")
		c:relocate(a,V.new(0,3,6));c:relocate(b,V.new(0,3+high,-4));b.airborne=true
		Brawler.react(c,b,kind or "Knockdown",V.new(0,speed,0),.5,a)
		for _=1,200 do H.step(c,.01);if not b.airborne or b.groundBounced then break end end
		return c,b
	end
	local c,b=drop(12,-90)
	assert(b.hitMove=="Floor.Hard" and b.reaction=="Knockdown","driven down, the floor says "..tostring(b.hitMove))
	assert(b.reactionUntil-c.now>=Brawler.FLOOR.least-.02 and b.invulnerableUntil>=b.reactionUntil,"he gets up as he touches it")
	c,b=drop(9,0)
	assert(b.hitMove=="Floor.Soft","dropped, the floor says "..tostring(b.hitMove))
	-- (a fall longer than its own reaction: he still lies there)
	assert(b.reactionUntil-c.now>=Brawler.FLOOR.least-.02,"a long fall, and up at once")
	c,b=drop(12,-90,"Spiked")
	assert(b.hitMove=="Floor.Bounce" and b.reaction=="Juggled","bounced, the floor says "..tostring(b.hitMove))
	c,b=drop(.6,-10)
	assert(not string.find(tostring(b.hitMove),"Floor.",1,true),"swept off his feet, he falls from nowhere")
	for _,name in {"Hard","Soft"} do
		local m=Authored.clip("Taken.Floor."..name).markers
		assert(m.floor and m.next and m.free,"Taken.Floor."..name.." is not a landing")
	end
	assert(Authored.has("Taken.Floor.Bounce") and Authored.has("Fall.Back"),"the bounce or the fall is missing")
end)

test("the hold is let go of cleanly: killed in it, killed by the floor, struck out of it, or replaced by a log",function()
	local function held(health)
		local c,a,b=H.duel("Leaf","Lion")
		c:relocate(a,V.new(0,20,2));c:relocate(b,V.new(0,20.3,-2));a.airborne=true;b.airborne=true
		Brawler.react(c,b,"Juggled",V.new(0,6,0),.8,a);a.airCombo=2;a.airStringAt=c.now;a.airHold=c.now+.3
		if health then b.health=health;b.hum.Health=health end
		assert(c:request(a,"Heavy"),"the air heavy was refused")
		for _=1,60 do H.step(c,.01);if ev(a,"Carry")>0 or b.health<=0 then break end end
		assert(ev(a,"Carry")>0 or b.health<=0,"he never took hold of him")
		return c,a,b
	end
	local function free(a,b) return a.grabVictim==nil and b.grabbedBy==nil and a.carry==nil end
	-- the button hammered on the way does not throw him away
	local c,a,b=held()
	assert(a.grabVictim==b and a.carry,"no hold")
	for _=1,8 do c:request(a,"Attack");c:request(a,"Heavy");H.step(c,.01) end
	assert(a.attackName=="Slam" and a.grabVictim==b,"hammering the button let go of him ("..tostring(a.attackName)..")")
	-- he does not break it as a grab
	local ok=c:request(b,"Grab")
	assert(not ok and ev(b,"ThrowBreak")==0,"he broke the hold")
	step(c,1);assert(free(a,b) and ev(a,"Crash")==1,"the floor did not end it")
	-- killed by the hold itself, then by the floor
	c,a,b=held(.5);step(c,1.2);assert(b.health<=0 and free(a,b),"dead in his arms, still held")
	c,a,b=held();b.health=2;b.hum.Health=2;step(c,1);assert(b.health<=0 and free(a,b),"the floor killed him, still held")
	-- struck out of it: the other one is free, and comes down by himself
	c,a,b=held();Brawler.react(c,a,"HitStun",V.zero,.4,b);H.step(c,.01);H.step(c,.01)
	assert(free(a,b) and b.reaction~="Grabbed",("struck out of it, he still holds him (%s)"):format(tostring(b.reaction)))
	step(c,1.2);assert(b.root.Position.Y<3.6,"let go of, he hangs there")
	-- gone in smoke
	c,a,b=held();b.subCharges=1;b.subCooldown=0;b.chakra=100
	local out,why=c:request(b,"Substitute")
	assert(out,"no way out of it: "..tostring(why))
	step(c,.05);assert(free(a,b),"he holds the log")
	step(c,1.2);assert(not a.airborne,"alone, he never came down")
end)

test("on the screen: thrown down he falls faster and faster, and the floor's gesture starts when he is seen on it",function()
	local last=1.01
	for t=0,.24,.01 do local left=Presentation.dropped(t,13);assert(left<=last and left>=0,"the fall goes back up");last=left end
	assert(Presentation.dropped(0,13)==1 and Presentation.dropped(.2,13)==0 and Presentation.dropped(.06,13)-Presentation.dropped(.07,13)>Presentation.dropped(.01,13)-Presentation.dropped(.02,13),"he slows down before the floor")
	local down={reaction="Knockdown"}
	assert(Presentation.back(down,.05,V.new(0,10,0))==Presentation.dropped(.05,10) and Presentation.back(down,.05,V.new(2,0,0))==Presentation.held(.05),"thrown down, or aside")
	-- the clock of what he takes starts again with the floor
	local clock={}
	assert(Presentation.struckAgain(clock,{reaction="Knockdown",hitMove="Lion.Slam",impactSerial=3}),"a blow")
	assert(not Presentation.struckAgain(clock,{reaction="Knockdown",hitMove="Lion.Slam",impactSerial=3}),"the same blow twice")
	assert(Presentation.struckAgain(clock,{reaction="Knockdown",hitMove="Floor.Hard",impactSerial=3}),"the floor is not felt")
	assert(not Presentation.struckAgain(clock,{reaction="Knockdown",hitMove="Floor.Hard",impactSerial=3}),"the floor felt twice")
	-- he hits it where he is seen: no floor under a body still drawn in the air
	for _,kit in {"Lion","Copycat","Mirage"} do
		local f=fight(kit,"air.slam")
		local at=slams(f)[#slams(f)].frame+1
		for i=at,at+40 do
			local b=f.frames[i].b
			if b.root.Position.Y>5 then assert((b.joints.Root or H.C.identity).Position.Y>-1.6,string.format("%s: laid out %.1f studs above the floor",kit,b.root.Position.Y-3)) end
		end
	end
	-- what the game guesses of the hold is what the server will say
	for variant,name in {[""]="Slam",PrimaryLotus="SlamOver",HiddenLotus="SlamFist"} do
		local h={fighterId="Leaf",attackVariant=if variant=="" then nil else variant}
		local g=Presentation.struckBy(h,"Slam",V.new(0,10,2),V.new(0,10,0),V.new(0,0,1),true)
		assert(g and g.reaction=="Grabbed" and g.hitMove=="Leaf."..name,"guessed "..tostring(g and g.hitMove).." for "..name)
	end
	local g=Presentation.struckBy({fighterId="Leaf",attackVariant="LeafHeel"},"Slam",V.new(0,10,2),V.new(0,10,0),V.new(0,0,1),true)
	assert(g and g.reaction=="Knockdown","the heel is guessed as a hold")
end)

print(string.format("NinjaDuel the blows of the air (25/12): %d PASS",passed))
