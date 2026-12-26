-- (26/12, François: « tout ce qui peut intervenir dans un duel ») What he throws leaves from his hand, and his hand is towards the
-- other one. It was not: most of them turned right round with the arm, and the star left while it pointed behind him. The upper
-- body throws and the legs go on, so the engine turns the waist by what is missing between his hips and the throw (« aimed »,
-- Client/VelmoraMotionEngine). (Clips: tools/blender/p15_throws.py.)
local H=require("./Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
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
local IDENTITY=H.C.identity
local fs,serde=require("@lune/fs"),require("@lune/serde")
local RIG=serde.decode("json",fs.readFile("tools/syphodev/rig.json"))
local order,have,left={},{HumanoidRootPart=true},table.clone(RIG.joints)
while #left>0 do for i=#left,1,-1 do local j=left[i];if have[j.part0] then have[j.part1]=true;table.insert(order,{key=RIG.clip_keys[j.name],name=j.name,from=j.part0,to=j.part1,c0=H.C.new(V.new(table.unpack(j.c0.pos))),c1=H.C.new(V.new(table.unpack(j.c1.pos))):Inverse()});table.remove(left,i) end end end
local function body(o) local W={HumanoidRootPart=o.root};for _,j in order do W[j.to]=W[j.from]*j.c0*(o.joints[j.key] or o.joints[j.name] or IDENTITY)*j.c1 end;return W end
-- how far (degrees, seen from above) his arm points from the other one
local function off(f)
	local W=body(f.a)
	local arm=(W.RightHand.Position-W.RightUpperArm.Position)*V.new(1,0,1)
	local to=(f.b.root.Position-f.a.root.Position)*V.new(1,0,1)
	return math.deg(math.acos(math.clamp(arm.Unit:Dot(to.Unit),-1,1))),arm.Magnitude
end
local THROWS={Lion="Shuriken",Mirage="Shuriken",Flashstep="Kunai",GentleFist="Kunai",Sand="Sand",Copycat="Kunai",Legion="Kunai"}
local function thrown(kit,plan)
	local fight=run(kit,nil,1.6,99,{"plan",plan})
	for i,f in fight.frames do
		local v=f.a.seen
		if v and v.throwKind and (v.throwElapsed or -1)>=(v.throwRelease or .1)+.05 and (v.throwElapsed or 99)<1 then return f,v,fight,i end
	end
	return nil
end

test("each has his own throw, made for the engine to aim it",function()
	local n=0
	for kit,kind in THROWS do
		local clip=Authored.clip(kit..".Throw."..kind)
		assert(clip and clip.markers.aimed and clip.markers.release,kit.." has no throw of his own for "..kind)
		n+=1
	end
	for _,name in {"Flashstep.Throw.MarkedKunai","Flashstep.Throw.WindCut"} do assert(Authored.clip(name).markers.aimed,name) end
	assert(n==7)
end)

test("standing, what he throws leaves from a hand that is towards the other one",function()
	for kit in THROWS do
		local f,v=thrown(kit,"kunai")
		assert(f,kit.." threw nothing")
		local a,reach=off(f)
		-- (Sand opens his forearm to the side, his arms are folded: he does not aim, the sand does)
		assert(a<(if kit=="Sand" then 40 else 28),string.format("%s throws %s %.0f degrees beside him",kit,v.throwKind,a))
		assert(reach>1,string.format("%s keeps his hand against him (%.1f studs)",kit,reach))
	end
end)

test("running too, whatever his hips do",function()
	for kit in THROWS do
		local f,v=thrown(kit,"kunai.run")
		assert(f,kit.." threw nothing while running")
		local a=off(f)
		assert(a<(if kit=="Sand" then 50 else 38),string.format("%s, running, throws %s %.0f degrees beside him",kit,v.throwKind,a))
	end
end)

test("the two he throws as jutsu go the same way",function()
	for _,slot in {1,4} do
		local f,v=thrown("Flashstep","cast."..slot)
		assert(f,"Flashstep's technique "..slot.." threw nothing")
		local a=off(f)
		assert(a<38,string.format("%s leaves %.0f degrees beside him",tostring(v.castId or v.throwKind),a))
	end
end)

print(string.format("NinjaDuel what is thrown: %d PASS",passed))
