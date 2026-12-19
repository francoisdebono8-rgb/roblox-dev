-- (19/12, audit of the code, P0 bis F1-F3; François: « des corps qui se
-- rentrent dedans ») The duel's bodies against the world, headless:
--   * the motor sweeps the body's box, feet to head (Server/Motor.sweep): a
--     roof or a step holds the feet ON it, a corner crossed on a diagonal and
--     a bench lower than the centre stop it, the arena's clamp comes first;
--   * two bodies are kept apart by their real height (Combat:separate): one
--     coming down on the other slides off;
--   * a whole duel fought on a roof 10 studs over the arena's floor: no foot
--     ever under the roof, no body left inside the other.
-- The tests used to pass on the arena's floor, where the floor and the clamp
-- (origin + 3) put back what the motor got wrong; here the roof is a box.
local H=require("./Harness")
local V=H.V
local C=H.C
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if not ok then print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
	passed+=1;print("PASS "..name)
end
local Motor=H.load("Server/Motor")
local Combat=H.load("Server/Combat")
local AI=H.load("Server/AI")
local ROOF=10
local Config=H.load("Shared/Config")

local function feet(a) return a.root.Position.Y-Motor.standHeight(a) end
local function put(c,a,at) c:relocate(a,at);a.root.AssemblyLinearVelocity=V.zero end

test("the body's box: feet to head, its foot raised by the lift",function()
	local centre,size=Motor.box(V.new(4,13,2),3,0)
	assert(math.abs((centre.Y-size.Y/2)-10)<1e-6 and math.abs((centre.Y+size.Y/2)-(13+Motor.HEAD))<1e-6,"feet to head")
	assert(size.X==Motor.BODY_W and size.Z==Motor.BODY_W,"its width")
	centre,size=Motor.box(V.new(0,13,0),3,Motor.STEP)
	assert(math.abs((centre.Y-size.Y/2)-(10+Motor.STEP))<1e-6,"the walk's lifted foot")
end)

test("a roof under a falling body holds its feet on it, a step lifts a walk, a ceiling stops the head",function()
	H.clearWalls();H.clearBoxes()
	local roof=H.addBox(V.new(0,ROOF/2,0),V.new(60,ROOF,60),"Roof")
	local c,a,b=H.duel("Leaf","Lion")
	put(c,a,V.new(0,22,0))
	local stand=Motor.standHeight(a)
	-- a fall of 15 studs in one move: the old ray stopped the centre 1.4 short (feet 1.6 in)
	local hit=Motor.flight(a,c,V.new(0,-15,0))
	assert(hit and hit.Normal.Y>.5 and hit.Instance==roof,"the roof was not met")
	assert(math.abs(feet(a)-ROOF)<.05,"the feet are not on the roof: "..feet(a))
	-- the slam's plunge
	put(c,a,V.new(5,ROOF+stand+1,0));a.root.AssemblyLinearVelocity=V.new(0,-100,0)
	local landed=false
	for _=1,20 do if Motor.descend(a,c,118,1/60) then landed=true;break end end
	assert(landed and math.abs(feet(a)-ROOF)<.05,"the plunge went into the roof: "..feet(a))
	-- a walk onto a kerb (lower than STEP), then back down
	H.clearBoxes();H.addBox(V.new(10,.8/2,0),V.new(6,.8,20),"Kerb")
	put(c,a,V.new(3,stand,0))
	Motor.travel(a,c,V.xAxis,6)
	assert(math.abs(feet(a)-.8)<.05 or a.root.Position.Y>=3,"the walk did not step on the kerb: "..feet(a))
	assert(feet(a)>=.8-.05,"the feet in the kerb: "..feet(a))
	-- a ceiling over a body rising
	H.clearBoxes();H.addBox(V.new(0,14,0),V.new(20,1,20),"Eave")
	put(c,a,V.new(0,6,0))
	Motor.flight(a,c,V.new(0,10,0))
	assert(a.root.Position.Y+Motor.HEAD<=13.5+.01,"the head went through the eave: "..(a.root.Position.Y+Motor.HEAD))
	H.clearBoxes()
	local _=b
end)

test("a corner crossed on a diagonal and a bench lower than the centre stop the body",function()
	H.clearWalls();H.clearBoxes()
	local c,a=H.duel("Leaf","Lion")
	local stand=Motor.standHeight(a)
	-- a pillar's corner: the centre's ray passes beside it, the shoulder does not
	H.addBox(V.new(4,10,4),V.new(4,20,4),"Pillar")
	put(c,a,V.new(0,stand+.5,.6))
	Motor.travel(a,c,V.new(1,0,.25),10)
	local p=a.root.Position
	local inside=math.abs(p.X-4)<2+Motor.BODY_W/2-.01 and math.abs(p.Z-4)<2+Motor.BODY_W/2-.01
	assert(not inside,"the body went into the pillar's corner at "..tostring(p))
	assert(p.X<3,"the body did not stop at the corner: "..tostring(p))
	-- a bench: 2 studs over the floor, under the centre
	H.clearBoxes();H.addBox(V.new(8,1,0),V.new(2,2,8),"Bench")
	put(c,a,V.new(2,3,0))
	Motor.travel(a,c,V.xAxis,10)
	assert(a.root.Position.X<=8-1-Motor.BODY_W/2+.01,"the body walked through the bench: "..a.root.Position.X)
	-- the arena's edge first, then the sweep (it never ends in what the clamp moved it to)
	H.clearBoxes()
	local edge=c:reach()
	put(c,a,V.new(edge-2,3,0))
	Motor.travel(a,c,V.xAxis,10)
	assert(V.new(a.root.Position.X,0,a.root.Position.Z).Magnitude<=edge+.01,"out of the arena")
end)

test("two bodies are apart by their real height: one coming down on the other slides off",function()
	H.clearWalls();H.clearBoxes()
	local c,a,b=H.duel("Leaf","Lion")
	assert(Combat.overlapY(3,3,3,3)>4 and Combat.overlapY(3,3,3+4.5,3)>0 and Combat.overlapY(3,3,3+6,3)<=0,"the overlap in height")
	-- b 4.5 studs over a, straight above: the old 4-stud cut left them inside each other
	put(c,a,V.new(0,3,0));put(c,b,V.new(.2,7.5,0))
	b.airborne=true
	for _=1,30 do c:separate() end
	local d=b.root.Position-a.root.Position
	assert(V.new(d.X,0,d.Z).Magnitude>=Config.Bodies.Floor-.05,"the body above stayed in the other: "..V.new(d.X,0,d.Z).Magnitude)
	assert((a.root.Position-V.new(0,3,0)).Magnitude<.01,"the body under was moved, not the one above")
end)

-- A whole duel on the roof: the AI on both sides, their strings, launches,
-- slams, knockdowns and landings; every 10 ms the feet are checked against
-- the roof and the two bodies against each other.
local function roofDuel(first,second,seed)
	H.clearWalls();H.clearBoxes()
	H.addBox(V.new(0,ROOF/2,0),V.new(400,ROOF,400),"Roof")
	local c,a,b,match=H.duel(first,second)
	local stand=Motor.standHeight(a)
	put(c,a,V.new(0,ROOF+stand,8));put(c,b,V.new(0,ROOF+stand,-8))
	a.root.CFrame=C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=C.lookAt(b.root.Position,a.root.Position)
	local one,two=AI.new(c,a,seed*7),AI.new(c,b,seed*13+1)
	local t,lowest,inside,worst=0,math.huge,0,0
	while match.phase=="Duel" and t<60 do
		one:update(c.now);two:update(c.now);H.step(c,.01);t+=.01
		for _,x in {a,b} do lowest=math.min(lowest,feet(x)) end
		local d=b.root.Position-a.root.Position
		local free=not (a.grabVictim or b.grabVictim or a.ultimateRunning or b.ultimateRunning or a.state=="Dodging" or b.state=="Dodging")
		if free and a.health>0 and b.health>0 and V.new(d.X,0,d.Z).Magnitude<1.2
			and Combat.overlapY(a.root.Position.Y,stand,b.root.Position.Y,stand)>1 then
			inside+=.01;worst=math.max(worst,inside)
		else inside=0 end
	end
	H.clearBoxes()
	return {time=t,lowest=lowest,worst=worst,ko=a.health<=0 or b.health<=0}
end

test("a duel on a roof 10 studs up: no foot under the roof, no body left inside the other",function()
	for _,pair in {{"Lion","Sand"},{"Leaf","Flashstep"},{"Legion","GentleFist"}} do
		local r=roofDuel(pair[1],pair[2],1)
		print(string.format("   %s vs %s: %.1f s, lowest foot %.2f, longest inside %.2f s",pair[1],pair[2],r.time,r.lowest,r.worst))
		assert(r.lowest>=ROOF-.15,string.format("%s vs %s: a foot %.2f under the roof",pair[1],pair[2],ROOF-r.lowest))
		assert(r.worst<=.25,string.format("%s vs %s: inside each other for %.2f s",pair[1],pair[2],r.worst))
	end
end)

print(string.format("NinjaDuel bodies against the world (audit F1-F3): %d PASS",passed))
