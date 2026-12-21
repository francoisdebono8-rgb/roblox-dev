-- (21/12, François: « la scène d'entrée pas revue ») The arrival in the forest:
-- three shots (where he goes, who he is, his turn), then the walk's camera;
-- any input ends it. Pure; the look is a Studio check.
local H=require("./Harness")
local Shot=H.load("Client/ArrivalShot")
local V3=H.envBase.Vector3 or H.V
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local at,ahead=V3.new(10,3,400),V3.new(0,0,-1)
local function along(p) return (p-at):Dot(ahead) end

test("three shots, under eight seconds, then nothing",function()
	assert(#Shot.CUTS==3 and Shot.length()<8,"its length")
	assert(Shot.part(0)==1 and Shot.part(Shot.CUTS[1])==2 and Shot.part(Shot.CUTS[2])==3,"the cuts")
	assert(Shot.view(Shot.length(),at,ahead)==nil,"it never ends")
end)
test("the first looks to the gate from above, the second at his face from in front, the third stands behind him",function()
	local eye,look=Shot.view(.1,at,ahead)
	assert(along(eye)<0 and eye.Y-at.Y>15 and along(look)>50,"the way ahead is not shown")
	eye,look=Shot.view(Shot.CUTS[1]+.5,at,ahead)
	assert(along(eye)>5 and math.abs(look.Y-at.Y)<3,"his face is not shown")
	eye=Shot.view(Shot.length()-.001,at,ahead)
	assert(math.abs(along(eye)+Shot.WALK.back)<.1 and math.abs(eye.Y-at.Y-Shot.WALK.up)<.1,"it does not hand over at the walk's camera")
end)
test("over the path all along (the trees stand off it), no jump inside a shot",function()
	local lastPart,last=nil,nil
	for t=0,Shot.length()-.01,1/60 do
		local eye=Shot.view(t,at,ahead)
		assert(math.abs(eye.X-at.X)<3,"into the trees at "..t)
		assert(eye.Y>at.Y-1,"under the ground at "..t)
		local part=Shot.part(t)
		if part==lastPart then assert((eye-last).Magnitude<.6,"a jump at "..t) end
		lastPart,last=part,eye
	end
end)
test("any input gives him control at once; a key held from the loading does not",function()
	assert(Shot.skipped(1,true,false) and Shot.skipped(1,false,true),"it holds him")
	assert(not Shot.skipped(1,false,false) and not Shot.skipped(.1,true,true),"cut before it starts")
end)
print(("NinjaDuel arrival shots: %d PASS"):format(passed))
