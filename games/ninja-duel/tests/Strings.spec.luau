-- (25/12, François on the new rhythm: « il faut que les animations soient un peu améliorées ou revisitées pour s'adapter
-- vraiment à ce rythme, et que ça se voit, que ce soit vraiment différent [...] sans repartir de zéro »)
-- The eight strings, written again at their real times (tools/blender/p9_strings.py, p9_poses.py): each clip is made to the
-- server's own startup and hold, the drawn blow is there when it lands, no two kits hit alike, and the struck body stays shaken
-- until the next one. A change of rhythm (Fighters.AttackProfile) asks for the clips again:
--   lune run tools/syphodev/blow_times.luau T.json && python3 tools/blender/p9_strings.py OUT T.json --write
local H=require("./Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
local Attacks=H.load("Shared/Attacks")
local Fighters=H.load("Shared/Fighters")
local Presentation=H.load("Client/Presentation")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local KITS={"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function string_(kit) return if (Fighters[kit].StringLength or 4)>=5 then {"Light1","Light2","Light4","Light5","Light3"} else {"Light1","Light2","Light4","Light3"} end
local function times(kit,blow)
	local p=Fighters[kit].AttackProfile[blow] or {}
	return Attacks[blow].startup*(p.startup or 1),Attacks[blow].active*(p.active or 1)
end
local function angle(a,b) local _,d=(a:Inverse()*b):ToAxisAngle();return math.deg(math.abs(d)) end
local JOINTS={"Root","Waist","Neck","Right","Left","RightElbow","LeftElbow","RightHip","LeftHip","RightKnee","LeftKnee"}

test("each blow's clip is made to the server's times: the contact on its startup, the hold after it",function()
	for _,kit in KITS do
		local blows=string_(kit)
		if kit=="GentleFist" then table.insert(blows,"PalmThrust") end
		for _,blow in blows do
			local clip=Authored.clip(kit.."."..blow)
			local startup,active=times(kit,blow)
			assert(clip and clip.markers.wind,kit.."."..blow..": not one of the strings' clips")
			assert(math.abs(clip.markers.contact-startup)<.0125,string.format("%s.%s: contact at %.3f, startup %.3f (p9_strings.py again)",kit,blow,clip.markers.contact,startup))
			assert(math.abs(clip.markers.recover-startup-active)<.02,string.format("%s.%s: recovers at %.3f, not %.3f",kit,blow,clip.markers.recover,startup+active))
			assert(clip.length>clip.markers.recover+.05,kit.."."..blow..": no way back to the guard")
		end
	end
end)

test("a clip made to its startup plays as made; a shorter one winds up longer and strikes at its own speed",function()
	for _,s in {.081,.13,.22,.3} do
		for _,at in {.03,s*.5,s*.8,s} do assert(math.abs(Motion.windUp(at,s,s,s*.4)-at)<1e-6,"a made clip bent at "..at.." of "..s) end
	end
	-- a clip of .1 s to its contact on a startup of .28 (a kunai's string on the new rhythm)
	local before=0
	for i=0,25 do
		local at=.03+i*.01
		local t=Motion.windUp(at,.28,.1,.05)
		assert(t>=before-1e-9 and t<=.1+1e-9,"it goes back, or past its contact")
		if at>.23+1e-6 then assert(math.abs(t-(.1-(.28-at)))<1e-6,"the stroke is slowed down at "..at) end
		before=t
	end
	assert(math.abs(Motion.windUp(.28,.28,.1,.05)-.1)<1e-9,"its contact is not on the end of the startup")
	-- a longer one (the old rule): at most 1.25x, its slow start skipped
	-- and the body as it was is gone before the contact of a clip made to its time, however short
	assert(Motion.linger(.03,true,false)<=.0121 and Motion.linger(.3,true,false)==.09 and Motion.linger(.03,false,false)==.09 and Motion.linger(.3,true,true)==.07,"the guard lingers in the blow")
	assert(Motion.windUp(.03,.1,.2,.1)>.09 and math.abs(Motion.windUp(.1,.1,.2,.1)-.2)<1e-9,"a long clip on a short startup")
end)

-- The string hammered on a body that stands there, as the client draws it (its freeze on each contact, Presentation.STEP_STOP).
local function fight(kit)
	H.clearWalls()
	local c,a,b=H.duel(kit,if kit=="Leaf" then "Lion" else "Leaf")
	c:relocate(a,V.new(0,3,2.3));c:relocate(b,V.new(0,3,-2.3))
	a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
	local clock,freeze,from,at,name,serial,health=0,0,c.now,0,nil,nil,b.health
	local out={}
	local held=nil
	for _=1,150 do
		if clock>.3 then c:request(a,"Attack",a.root.CFrame.LookVector) end
		clock+=1/60
		while c.now-from<clock-.005 do H.step(c,.01) end
		local hit=b.health<health-.01
		if hit then freeze=clock+(Presentation.STEP_STOP[Presentation.stepOf(a.attackName)] or .05);health=b.health end
		if clock<freeze then held=held or clock elseif held then at+=clock-held;held=nil end
		if a.attackName~=name or a.attackSerial~=serial then name,serial=a.attackName,a.attackSerial;at=clock-math.clamp(c.now-(a.attackStarted or c.now),0,.12) end
		local elapsed=if name then math.max(0,(held or clock)-at) else 0
		Motion.tick(1/60)
		Motion.present(a.model,{id=a.id,fighterId=kit,health=a.health,state=a.state,attackName=a.attackName,attackSerial=a.attackSerial,attackVariant=a.attackVariant,
			velocity=a.root.AssemblyLinearVelocity,speed=0,position=a.root.Position,lookAt=b.root.Position,airborne=false},{attackElapsed=elapsed},1/60)
		if name then
			local pose={};for k,m in a.model.joints do pose[k]=m.Transform end
			table.insert(out,{blow=name,elapsed=elapsed,hit=hit,pose=pose,stopped=clock<freeze})
		end
		if hit and name~="Light1" and name~="Light2" and name~="Light4" and name~="Light5" then freeze=clock+.17 end
		if #out>0 and (name=="Light3" or name=="PalmThrust") and clock>freeze and freeze>0 and hit==false and out[#out].elapsed>.45 then break end
	end
	return out
end
local fights={}
test("hammered on somebody, each blow is there when it lands and holds while the screen stops",function()
	for _,kit in KITS do
		fights[kit]=fight(kit)
		local seen={}
		for i,f in fights[kit] do
			if f.hit then
				seen[f.blow]=true
				local clip=kit.."."..f.blow
				local contact=Authored.clip(clip).markers.contact
				local profile=Fighters[kit].AttackProfile[f.blow]
				local joints={"Root","Waist","Right","Left","RightElbow","LeftElbow"}
				if profile.kind=="kick" or profile.kind=="knee" then
					-- (the leg that lands: THE PERFECT BROTHER's was drawn five frames late, Motion.FREE_FOOT)
					for _,k in if profile.side==1 then {"LeftHip","LeftKnee"} else {"RightHip","RightKnee"} do table.insert(joints,k) end
				end
				local function off(pose,from,to)
					local best=math.huge
					for t=from,to,.01 do
						local want,sum=Authored.sample(clip,t),0
						for _,k in joints do
							sum+=angle(pose[k] or pose[if k=="Right" then "RightShoulder" elseif k=="Left" then "LeftShoulder" else k] or H.C.identity,want[k])
						end
						best=math.min(best,sum/#joints)
					end
					return best
				end
				-- on the very frame it lands the blow is there, or a frame from it
				local now=off(f.pose,contact-.035,contact+.06)
				-- (measured: 0 to 4 degrees a joint for the thirty-four blows)
				assert(now<8,string.format("%s lands with the body %.0f degrees a joint from it",clip,now))
				-- and the last frame of the stop: the body as the player sees it for all that time
				-- (the first blow too, thrown from his guard in 80 to 100 ms: Motion.linger)
				local j=i
				while fights[kit][j+1] and fights[kit][j+1].stopped do j+=1 end
				local held=off(fights[kit][j].pose,contact-.02,contact+.06)
				assert(held<8,string.format("%s: the drawn body is %.0f degrees a joint from the blow it lands",clip,held))
			end
		end
		for _,blow in string_(kit) do
			assert(seen[blow] or (kit=="GentleFist" and blow=="Light3" and seen.PalmThrust),kit..": "..blow.." never landed")
		end
	end
end)

test("no two kits hit alike: at the contact their bodies are far apart, blow by blow",function()
	local function gap(a,b)
		local pa,pb=Authored.sample(a,Authored.clip(a).markers.contact+.04),Authored.sample(b,Authored.clip(b).markers.contact+.04)
		local sum=0
		for _,k in JOINTS do sum+=angle(pa[k],pb[k]) end
		return sum/#JOINTS
	end
	local total,n,least,who=0,0,math.huge,""
	for i,x in KITS do for j,y in KITS do
		if j>i then
			local both=0
			for q,blow in {"Light1","Light2","Light4","Light3"} do
				local g=gap(x.."."..blow,y.."."..blow)
				assert(g>18,string.format("%s and %s: the same %s (%.0f degrees a joint apart)",x,y,blow,g))
				both+=g/4
			end
			total+=both;n+=1
			if both<least then least,who=both,x.." and "..y end
		end
	end end
	-- (measured the same way on the strings of before: 46 on average, 27 for the nearest two, and two blows of one
	-- string 1 degree apart; on these: 63, 41 and 31)
	assert(total/n>55 and least>36,string.format("on average %.0f degrees a joint, %.0f for %s",total/n,least,who))
	-- and inside a string, no blow repeats the one before it
	for _,kit in KITS do
		local blows=string_(kit)
		for i=2,#blows do local g=gap(kit.."."..blows[i-1],kit.."."..blows[i]);assert(g>28,string.format("%s: %s is %s again (%.0f)",kit,blows[i],blows[i-1],g)) end
	end
end)

test("the next blow starts from the body the one before left",function()
	for _,kit in KITS do
		local blows=string_(kit)
		for i=2,#blows do
			local from,into=kit.."."..blows[i-1],kit.."."..blows[i]
			local startup,active=times(kit,blows[i-1])
			local stop=Presentation.STEP_STOP[Presentation.stepOf(blows[i-1])]
			local a,b=Authored.sample(from,startup+active-stop),Authored.sample(into,0)
			for _,k in JOINTS do assert(angle(a[k],b[k])<9,string.format("%s to %s: %s jumps %.0f degrees",from,into,k,angle(a[k],b[k]))) end
			assert((a.Root.Position-b.Root.Position).Magnitude<.15,from.." to "..into..": the hips jump")
		end
	end
end)

test("a struck body takes the blow at once, then stays shaken for as long as it is held",function()
	local S=Motion.shaken
	assert(S(.05,.4,.7)==.05,"the blow itself is slowed down")
	assert(S(.2,.4,.3)==.2 and S(.2,.4,nil)==.2,"a short stun is not stretched")
	local last=0
	for i=1,70 do local t=S(i*.01,.4,.7);assert(t>=last and t<=.4+1e-9,"it goes back");last=t end
	assert(math.abs(S(.7,.4,.7)-.4)<1e-6,"his guard is back before, or after, he is free")
	assert(S(.3,.4,.7)<.21,"straight again before the next blow")
	-- on every kit's string, the next blow finds him less than two thirds of the way back
	for _,kit in KITS do
		local blows=string_(kit)
		for i=2,#blows do
			local _,active=times(kit,blows[i-1]);local startup=times(kit,blows[i])
			local stun=Fighters[kit].AttackProfile[blows[i-1]].stun
			local t=S(active+startup,.42,stun)
			assert(t<.42*.72,string.format("%s: he is back at %.0f %% when %s comes",kit,t/.42*100,blows[i]))
		end
	end
end)

test("where a kick lands decides how he takes it: under the chin the head, at the legs the knee, straight in he folds",function()
	local function clipOf(kind,zone,side)
		local _,_,name=Motion._authoredReaction({fighterId="Leaf",reaction="HitStun",reactionElapsed=.1,reactionFor=.6,hitKind=kind,hitZone=zone,hitTwist=side,hitAngle=0,hitStrength=.4})
		return name
	end
	assert(clipOf("kick","chin",-1)=="Hit.Head.L",tostring(clipOf("kick","chin",-1)))
	assert(clipOf("kick","legs",1)=="Hit.Legs" and clipOf("kick","belly",1)=="Hit.Body" and clipOf("kick","body",1)=="Hit.Side" and clipOf("slash","head",-1)=="Hit.Side.L","the others")
	-- and each blow says which side it comes from: his left (1), his right (-1)
	for _,kit in KITS do for _,blow in string_(kit) do local s=Fighters[kit].AttackProfile[blow].side;assert(s==1 or s==-1 or (blow=="Light3" and s==nil),kit.."."..blow..": no side") end end
end)
print(string.format("NinjaDuel the strings at their pace (25/12): %d PASS",passed))
