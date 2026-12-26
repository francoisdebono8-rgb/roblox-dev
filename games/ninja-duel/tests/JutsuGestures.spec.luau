-- (26/12, François: « après, vois les animes en l'air, tout ce qui peut intervenir dans un duel ») The last thing a duel is made of:
-- the jutsu. Each has a gesture of its own, our own (a stone skimmed, a door pushed, a javelin, a curtain drawn, a lid pressed
-- down, a net cast, a bell rope, a discus): gathered with the whole body while the server weaves it, let go as it leaves, and
-- brought back in the time he is not free. (Poses: tools/blender/p13_poses.py; clips: p13_jutsu.py.) After a change of a time:
--   lune run tools/syphodev/blow_times.luau T.json && lune run tools/syphodev/jutsu_times.luau J.json
--   python3 tools/blender/p13_jutsu.py OUT T.json J.json --write
local H=require("./Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
local Fighters=H.load("Shared/Fighters")
local Attacks=H.load("Shared/Attacks")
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
local GESTURES={
	Lion={"PhoenixFlower","FireBloom","WireTrap","Chidori"},
	Leaf={"RemoveWeights"},
	Mirage={"NeedleFan","FireBloom","MirageCast","Read"},
	GentleFist={"VacuumPalm","SixtyFourPalms","Rotation","ByakuganSight"},
	Sand={"SandShuriken","SandCoffin","DesertWave","SandArmor"},
	Copycat={"WaterDragon","LightningBlade","TrackingFang"},
	Legion={"ShadowClone","MassShadowClone","CloneRasengan"},
}
-- the blows some of them end in
local BLOWS={Lion="ChidoriThrust",Copycat="ChidoriThrust",Leaf="GreatWhirlwind",Legion="Rasengan"}
-- these he may hold, to give more
local HELD={"Lion.FireBloom","Lion.Chidori","Mirage.FireBloom"}
local IDENTITY=H.C.identity
local function angle(a,b) local _,d=((a or IDENTITY):Inverse()*(b or IDENTITY)):ToAxisAngle();d=math.abs(d);return math.deg(math.min(d,2*math.pi-d)) end
local function spec(kit,id) for _,t in Fighters[kit].Techniques do if t.Id==id then return t end end end
local function at(name,t) return Authored.sample(name,t) end
local function apart(a,b) local far,which=0,"";for j,c in a do if j~="__feet" then local d=angle(c,b[j]);if d>far then far,which=d,j end end end;return far,which end
local LIMBS={"Right","RightElbow","Left","LeftElbow","RightHip","RightKnee","LeftHip","LeftKnee","Waist","Neck","Root"}

test("each jutsu is woven, let go and brought back in the server's times, in one piece",function()
	local n=0
	for kit,list in GESTURES do
		for _,id in list do
			local name,t=kit.."."..id,spec(kit,id)
			assert(t,"no technique "..name)
			local weave,go,back=Authored.clip(name..".Channel"),Authored.clip(name..".Release"),Authored.clip(name..".Recover")
			assert(weave and go and back,name..": a part of its gesture is missing")
			assert(weave.markers.joined and go.markers.joined and back.markers.joined,name..": its parts are not said to be one movement (the engine would soften each seam)")
			local channel,active=t.Channel or .3,t.Active or .1
			assert(math.abs(weave.length-channel)<.012,string.format("%s is woven in %.3f s, its gesture in %.3f (p13_jutsu.py again)",name,channel,weave.length))
			if id~="SixtyFourPalms" then assert(math.abs(go.length-active)<.022,string.format("%s leaves in %.3f s, its gesture in %.3f (p13_jutsu.py again)",name,active,go.length)) end
			local s1,j1=apart(at(name..".Channel",weave.length),at(name..".Release",0))
			local s2,j2=apart(at(name..".Release",go.length),at(name..".Recover",0))
			assert(s1<1.5 and s2<1.5,string.format("%s jumps from one part to the next (%.0f degrees at the %s, %.0f at the %s)",name,s1,j1,s2,j2))
			n+=1
		end
	end
	assert(n==23,"gestures: "..n)
end)

test("the whole body is in it: not two hands before a chest",function()
	local least,who=99,""
	for kit,list in GESTURES do
		for _,id in list do
			local name=kit.."."..id
			local start,moved=at(name..".Channel",0),{}
			for _,part in {".Channel",".Release"} do
				local c=Authored.clip(name..part)
				for f=0,24 do
					local p=at(name..part,c.length*f/24)
					for _,j in LIMBS do moved[j]=math.max(moved[j] or 0,angle(start[j],p[j])) end
				end
			end
			local n=0
			for _,j in LIMBS do if moved[j]>=12 then n+=1 end end
			if n<least then least,who=n,name end
			-- (The one of the sand hardly moves: his arms, his back, his head. It is who he is.)
			assert(n>=(if kit=="Sand" or kit=="Mirage" then 4 else 6),string.format("%s only moves %d joints",name,n))
		end
	end
	assert(least>=4,who)
end)

test("no joint goes faster than the engine lets it, so what is drawn is what is seen",function()
	local worst,who=0,""
	local names={}
	for kit,list in GESTURES do for _,id in list do for _,p in {".Channel",".Release",".Recover"} do table.insert(names,kit.."."..id..p) end end end
	for kit,blow in BLOWS do table.insert(names,kit.."."..blow) end
	for _,name in names do
		local c=Authored.clip(name)
		assert(c,name.." is missing")
		local before=at(name,0)
		for f=1,c.frames-1 do
			local now=at(name,f/c.fps)
			local d,j=apart(before,now)
			if d>worst then worst,who=d,string.format("%s, the %s at image %d",name,j,f) end
			before=now
		end
	end
	assert(worst<=44,string.format("%.0f degrees in an image: %s",worst,who))
end)

test("the gesture is there when the jutsu leaves him, in a real duel, and not after it",function()
	-- (Before: a tenth of a second late, for the engine softened every change of clip. The fire was out and his arms were not.)
	for _,row in {{"Lion",4},{"Mirage",2},{"Sand",2},{"Sand",3},{"GentleFist",1},{"Copycat",3},{"Legion",1}} do
		local kit,slot=row[1],row[2]
		local id=Fighters[kit].Techniques[slot].Id
		local name=kit.."."..id
		local fight=run(kit,nil,2.2,99,{"plan","cast."..slot})
		local leaves
		for i,f in fight.frames do if f.a.state=="TechniqueActive" then leaves=i;break end end
		assert(leaves,name.." never left him")
		local go=Authored.clip(name..".Release")
		-- what the clip shows .07 s after it left, and what he shows .07 s after it left (of the arms)
		local f=fight.frames[leaves+math.floor(.09*48+.5)]
		local want=at(name..".Release",math.min(go.length,.07))
		local got=f.a.joints
		assert(got,"no joints drawn")
		local far=math.max(angle(want.Right,got.RightShoulder),angle(want.Left,got.LeftShoulder))
		assert(far<30,string.format("%s: %.0f degrees behind its own gesture",name,far))
	end
end)

test("held, he stays drawn, and it shakes him; let go, it goes from there",function()
	for _,name in HELD do
		local hold,weave=Authored.clip(name..".Hold"),Authored.clip(name..".Channel")
		assert(hold and hold.loop,name..".Hold does not loop")
		local seam=apart(at(name..".Channel",weave.length),at(name..".Hold",0))
		assert(seam<12,string.format("%s jumps %.0f degrees when it is held",name,seam))
		local round=apart(at(name..".Hold",0),at(name..".Hold",hold.length-.001))
		assert(round<4,string.format("%s.Hold does not close on itself (%.0f degrees)",name,round))
		local still=0
		for f=1,hold.frames-1 do still=math.max(still,(apart(at(name..".Hold",0),at(name..".Hold",f/hold.fps)))) end
		assert(still>1 and still<14,string.format("%s.Hold moves %.1f degrees",name,still))
	end
end)

test("the blows a jutsu ends in are seen coming, and land on the server's image",function()
	for kit,blow in BLOWS do
		local name=kit.."."..blow
		local clip=Authored.clip(name)
		assert(clip and clip.markers.contact,name.." has no contact")
		local lands
		if blow=="Rasengan" then lands=.1
		else
			local p=Fighters[kit].AttackProfile and Fighters[kit].AttackProfile[blow]
			lands=Attacks[blow].startup*((p and p.startup) or 1)
			assert(lands>=.115,string.format("%s lands %.2f s after it starts: nobody sees an arm leave",name,lands))
		end
		assert(math.abs(clip.markers.contact-lands)<.012,string.format("%s lands at %.3f, its clip at %.3f (p13_jutsu.py again)",name,lands,clip.markers.contact))
	end
end)

print(string.format("NinjaDuel jutsu gestures: %d PASS",passed))
