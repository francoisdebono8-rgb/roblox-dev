-- What is drawn and nothing stops, out of the lens's way (23/12,
-- Client/DecorFade), and an ultimate's lens out of the houses and the bodies
-- (Client/Camera: clearShot, keepOff). Headless: the look is a Studio check.
local H=require("./Harness")
local roblox=require("@lune/roblox")
local Vector3,CFrame=roblox.Vector3,roblox.CFrame
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local Decor=H.load("Client/DecorFade")
local Camera=H.load("Client/Camera")
local function piece(name,at,size,material,extra)
	local p={Name=name,Position=at,CFrame=CFrame.new(at),Size=size,Material={Name=material or "Fabric"},Transparency=0,CanQuery=false,LocalTransparencyModifier=0,Parent=true}
	for k,v in extra or {} do p[k]=v end
	return p
end

test("which pieces: drawn, not queried, big enough; never the ground, the horizon or a ring's line",function()
	assert(Decor.wanted("KTree0__1",Vector3.new(19,13,17),0,false) and Decor.wanted("KH0_5__0",Vector3.new(36,5.5,5),0,false),"a crown, an awning")
	assert(not Decor.wanted("KH0_5__1",Vector3.new(35,55,24),1,true),"a house's own box")
	assert(not Decor.wanted("Hill",Vector3.new(800,800,800),0,false) and not Decor.wanted("Line",Vector3.new(8,.2,.7),0,false) and not Decor.wanted("KLantern__1",Vector3.new(1,2.3,1),0,false),"the horizon, a ring, a lantern's hook")
	assert(Decor.kind(Vector3.new(19,13,17),{Name="Grass"})=="leaf" and Decor.kind(Vector3.new(41,55,29),{Name="Wood"})=="frame" and Decor.kind(Vector3.new(36,5.5,5),{Name="Fabric"})=="piece","the kinds")
end)

test("in the way: between the lens and his body, or against the lens; a whole house's beams only when the lens is in them",function()
	local lens,him=Vector3.new(0,8,20),{Vector3.new(0,5,0),Vector3.new(0,7,0)}
	assert(Decor.inTheWay("piece",CFrame.new(0,6,10),Vector3.new(6,5,.3),lens,him),"an awning across the line")
	assert(not Decor.inTheWay("piece",CFrame.new(9,6,10),Vector3.new(6,5,.3),lens,him),"an awning beside it")
	assert(not Decor.inTheWay("piece",CFrame.new(0,6,-6),Vector3.new(6,5,.3),lens,him),"an awning behind him")
	assert(Decor.inTheWay("piece",CFrame.new(1.8,8,20.5),Vector3.new(2,2,2),lens,him),"a banner against the lens")
	-- a crown is rounder than its box: its corner hides nobody
	assert(Decor.inTheWay("leaf",CFrame.new(0,8,12),Vector3.new(18,14,18),lens,him),"a crown")
	assert(not Decor.inTheWay("leaf",CFrame.new(8.6,8,12),Vector3.new(18,14,10),lens,him),"a crown's corner")
	assert(not Decor.inTheWay("frame",CFrame.new(0,20,10),Vector3.new(41,55,12.5),Vector3.new(0,8,20),him),"a house he stands beside")
	assert(Decor.inTheWay("frame",CFrame.new(0,20,14),Vector3.new(41,55,14),lens,him),"the lens under a house's eaves")
end)

test("the grid: found where they stand, gone when destroyed; they clear fast and come back; another's fade is left alone",function()
	local awning=piece("KH0_5__0",Vector3.new(100,8,-2300),Vector3.new(12,5,5))
	local far=piece("KH0_5__0",Vector3.new(300,8,-2300),Vector3.new(12,5,5))
	assert(Decor.add(awning) and Decor.add(far) and Decor.add(awning)==nil,"added once each")
	local lens,him=Vector3.new(100,9,-2288),{Vector3.new(100,5,-2312)}
	local way=Decor.find(lens,him)
	assert(way[awning] and not way[far],"the one in the way")
	for _=1,8 do Decor.apply(way,1/60) end
	assert(math.abs(awning.LocalTransparencyModifier-Decor.ALPHA)<1e-3 and far.LocalTransparencyModifier==0,"clear within a tenth of a second")
	for _=1,30 do Decor.apply({},1/60) end
	assert(awning.LocalTransparencyModifier==0 and Decor.clear[awning]==nil,"back, and let go")
	-- hidden by someone else (a scene, Client/Camera's own fade)
	awning.LocalTransparencyModifier=1;Decor.apply(way,1/60)
	assert(awning.LocalTransparencyModifier==1 and Decor.clear[awning]==nil,"another's fade was changed")
	awning.LocalTransparencyModifier=0
	Decor.remove(awning);assert(not Decor.find(lens,him)[awning],"a destroyed piece is still there")
	Decor.remove(far)
end)

test("an ultimate's lens: turned about the bodies to a clear side, brought in before a wall, never in a body",function()
	-- a wall on +Z at 6 studs: the shot behind it turns
	local function wall(from,reach)
		local z=from.Z+reach.Z
		return if z>6 then math.clamp((6-from.Z)/reach.Z,0,1) else 1
	end
	local eye,turn=Camera.clearShot(Vector3.new(0,6,14),Vector3.new(0,4,0),wall,nil)
	assert(turn~=0 and eye.Z<=6.01,"the lens stays in the wall: "..tostring(eye))
	assert(math.abs((eye-Vector3.new(0,4,0)).Magnitude-Vector3.new(0,2,14).Magnitude)<.6,"the turn lost the distance")
	local again,same=Camera.clearShot(Vector3.new(0,6,14),Vector3.new(0,4,0),wall,turn)
	assert(same==turn and (again-eye).Magnitude<1e-3,"the shot jumps from one side to the other")
	-- walled in on every side: brought in, off the wall
	local boxed=Camera.clearShot(Vector3.new(0,6,14),Vector3.new(0,4,0),function() return .5 end,nil)
	assert((boxed-Vector3.new(0,4,0)).Magnitude<7,"not brought in")
	local free,none=Camera.clearShot(Vector3.new(0,6,14),Vector3.new(0,4,0),function() return 1 end,nil)
	assert(none==0 and (free-Vector3.new(0,6,14)).Magnitude<1e-3,"an open shot was changed")
	local off=Camera.keepOff(Vector3.new(1,5,0),{Vector3.new(0,5,0),Vector3.new(30,5,0)})
	assert(math.abs((off-Vector3.new(0,5,0)).Magnitude-Camera.KEEP_OFF)<1e-3,"the lens in a body")
	assert(Camera.keepOff(Vector3.new(12,5,0),{Vector3.new(0,5,0)})==Vector3.new(12,5,0),"a lens far off moved")
	-- (23/12, F225, F223) a bigger body keeps the lens further, a taller one is looked at higher
	local far=Camera.keepOff(Vector3.new(1,5,0),{Vector3.new(30,5,0),Vector3.new(0,5,0)},{4.2,6})
	assert(math.abs((far-Vector3.new(0,5,0)).Magnitude-6)<1e-3,"the lens in his hair")
	local least,tall=Camera.sizeOf(4,2.4,2.9)
	assert(least==Camera.KEEP_OFF and tall==0,"a fighter's size")
	least,tall=Camera.sizeOf(8.4,5,4.6)
	assert(math.abs(least-5.6)<1e-6 and math.abs(tall-1.5)<1e-6,"the boss's size: "..least..", "..tall)
	-- (F204) both in the frame of the stands' lens (55 degrees), and large enough
	for _,gap in {3,12,25,44} do
		local dist=Camera.stand(gap)
		local high=2*dist*math.tan(math.rad(27.5))
		assert(high*1.6>=gap+6,"one of them out of the frame at "..gap)
		if gap<=12 then assert(5.6/high>.24,string.format("he is %.0f %% of the frame at %d",560/high,gap)) end
	end
end)
-- (23/12, Shared/Room) the village's wall is one mesh whose box is the whole village
test("is there room: a wide mesh counts by its shape, the rest by their box as before",function()
	local Room=H.load("Shared/Room")
	local function thing(class,size) return {IsA=function(_,c) return c==class or c=="BasePart" end,Size=size} end
	local wall=thing("MeshPart",Vector3.new(1721,46,1649))
	local crate=thing("Part",Vector3.new(4,4,4))
	local house=thing("Part",Vector3.new(44,25,44))
	local lamp=thing("MeshPart",Vector3.new(2,3,2))
	assert(Room.wide(wall) and not Room.wide(crate) and not Room.wide(house) and not Room.wide(lamp),"which are wide")
	local sure,wide=Room.split({wall,crate,house,lamp})
	assert(#sure==3 and #wide==1 and wide[1]==wall,"split")
	-- the world asked: everything whose box is there; then, of the wide ones, who really is
	local world=H.envBase.workspace
	local oldBox,oldIn=world.GetPartBoundsInBox,world.GetPartsInPart
	world.GetPartBoundsInBox=function() return {wall,crate} end
	world.GetPartsInPart=function() return {} end
	local ok,err=pcall(function()
		local found=Room.inBox(CFrame.new(0,3,0),Vector3.new(2.6,4.6,2.6),nil)
		-- (without probes, headless, the boxes answer as before)
		assert(#found==1 or #found==2,"found "..#found)
		assert(table.find(found,crate),"the crate forgotten")
	end)
	world.GetPartBoundsInBox,world.GetPartsInPart=oldBox,oldIn
	assert(ok,err)
end)
print("NinjaDuel decor out of the lens: "..passed.." PASS")
