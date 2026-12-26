-- (26/12, François: « tout ce qui peut intervenir dans un duel ») Up from the floor. The eight got up alike: flat on the back, and
-- standing four images later. Each has his own way now, in the time the server gives him (Config.Wake), and nothing touches him
-- meanwhile. (Poses: tools/blender/p14_poses.py; clips: p14_rise.py.) After a change of Config.Wake:
--   lune run tools/syphodev/blow_times.luau T.json && lune run tools/syphodev/lying_pose.luau L.json
--   python3 tools/blender/p14_rise.py OUT T.json L.json <Config.Wake> --write
local H=require("./Harness")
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
local KITS={"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local IDENTITY=H.C.identity
local function angle(a,b) local _,d=((a or IDENTITY):Inverse()*(b or IDENTITY)):ToAxisAngle();d=math.abs(d);return math.deg(math.min(d,2*math.pi-d)) end
local function apart(a,b) local far,which=0,"";for j,c in a do if j~="__feet" then local d=angle(c,b[j]);if d>far then far,which=d,j end end end;return far,which end

test("each gets up in the server's time, from how he lies to his own stance",function()
	for _,kit in KITS do
		for _,side in {"",".L"} do
			local name=kit..".Getup"..side
			local clip=Authored.clip(name)
			assert(clip and clip.markers.up,name.." is the old one")
			assert(math.abs(clip.length-Config.Wake)<1/clip.fps,string.format("%s takes %.3f s, the server gives %.3f (p14_rise.py again)",name,clip.length,Config.Wake))
			local down=Authored.sample(kit..".Down",0)
			if side==".L" then down=Authored.mirror(down) end
			local s,j=apart(down,Authored.sample(name,0))
			assert(s<2,string.format("%s starts %.0f degrees from how he lies (%s)",name,s,j))
			-- (his legs are not compared: his stance is drawn with its feet put on the floor by the engine)
			local stance,up=Authored.sample(kit..".Idle",0),Authored.sample(name,clip.length)
			for _,k in {"Root","Waist","Neck","Right","RightElbow","Left","LeftElbow"} do
				local e=angle(stance[k],up[k])
				assert(e<8,string.format("%s ends %.0f degrees from his stance (%s)",name,e,k))
			end
			local before,worst,who=Authored.sample(name,0),0,""
			for f=1,clip.frames-1 do
				local now=Authored.sample(name,f/clip.fps)
				local d,joint=apart(before,now)
				if d>worst then worst,who=d,joint.." at image "..f end
				before=now
			end
			assert(worst<=44,string.format("%s: %.0f degrees in an image (%s)",name,worst,who))
		end
	end
end)

test("no two of them get up the same way",function()
	local close,who=999,""
	for i,a in KITS do
		for k=i+1,#KITS do
			local b=KITS[k]
			-- how far apart they are at their furthest, on the way
			local far=0
			for _,u in {.35,.5,.65} do far=math.max(far,(apart(Authored.sample(a..".Getup",Config.Wake*u),Authored.sample(b..".Getup",Config.Wake*u)))) end
			if far<close then close,who=far,a.." and "..b end
		end
	end
	assert(close>=45,string.format("%s are only %.0f degrees apart on the way up",who,close))
end)

test("in a duel, he is on the floor, then he rises the whole time the server gives him, untouched, and he is in his stance",function()
	for _,kit in {"Lion","Leaf","Flashstep","GentleFist","Legion"} do
		local f=run("Lion",kit,3.2,99,{"plan","heavy"})
		local first,last
		for i,x in f.frames do if x.b.reaction=="Wakeup" then first=first or i;last=i end end
		assert(first,kit.." never got up")
		local took=(last-first+1)/60
		assert(math.abs(took-Config.Wake)<.05,string.format("%s took %.2f s to get up, not %.2f",kit,took,Config.Wake))
		-- on the way, he is where his clip is (the engine turns no joint slower than it asks)
		local at=first+math.floor((last-first)*.6)
		local want=Authored.sample(kit..".Getup",(at-first)/60+1/60)
		local other=Authored.mirror(want)
		local got=f.frames[at].b.joints
		local d=math.min(angle(want.RightHip,got.RightHip),angle(other.RightHip,got.RightHip))
		assert(d<35,string.format("%s is %.0f degrees behind his own way up",kit,d))
	end
end)

print(string.format("NinjaDuel up from the floor: %d PASS",passed))
