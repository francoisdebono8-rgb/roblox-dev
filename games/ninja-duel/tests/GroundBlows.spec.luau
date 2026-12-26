-- (26/12, François on the fight in the air: « après, vois les animes en l'air, tout ce qui peut intervenir dans un duel », then,
-- having seen the air: « corrigés ce qui n'est pas cohérent avec le perso et dans l'anim elle même »)
-- Everything a duel is made of that is neither the string nor the air: each kit's heavy, the blow that sends up, the one at the
-- legs, the one from the side, what follows a first blow, the dash, the hold and the throws. Each has its gesture, made on the
-- server's times, how it is taken, and how it is guarded. The blow throws him first, then the floor takes him: he does not stand
-- up in between. Held, he goes where the throw takes him. (Poses: tools/blender/p12_poses.py, p12_takes.py; clips: p12_moves.py;
-- the engine: Motion.answer, thrown, led; the server: Brawler.FLOOR.) After a change of the server's times,
--   lune run tools/syphodev/blow_times.luau T.json && python3 tools/blender/p12_moves.py OUT T.json --write
local H=require("./Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
local Attacks=H.load("Shared/Attacks")
local Fighters=H.load("Shared/Fighters")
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
local MOVES={
	Lion={"Heavy","LionKick","Sweep","VaultKick","KneeStrike","DashAttack","FlyingKick","Grab","Throw","ThrowUp"},
	Leaf={"Heavy","LeafRising","LeafHurricane","LeafWhirlwind","KneeStrike","DashAttack","FlyingKick","Grab","Throw","ThrowUp"},
	Flashstep={"Heavy","Launcher","Sweep","AngleStep","KneeStrike","DashAttack","Grab","Throw","ThrowUp"},
	Mirage={"Heavy","Launcher","Sweep","FeintStep","CounterPalm","DashAttack","Grab","Throw","ThrowUp"},
	GentleFist={"Heavy","Launcher","Sweep","CircleStep","DashAttack","Grab","Throw","ThrowUp"},
	Sand={"SandHand","SandPillar","SandLowWave","SandGlide","SandFist","DashAttack","Grab","Throw","ThrowUp"},
	Copycat={"Heavy","Launcher","Sweep","FeintStep","KneeStrike","DashAttack","Grab","Throw","ThrowUp"},
	Legion={"Heavy","UzumakiKick","Tackle","MirrorClone","Headbutt","DashAttack","HeadDive","Grab","Throw","ThrowUp"},
}
local HELD={Grab=true,Throw=true,ThrowUp=true}
local JOINTS={"Root","Waist","Neck","Right","RightElbow","Left","LeftElbow","RightHip","RightKnee","LeftHip","LeftKnee"}
local IDENTITY=H.C.identity
local function angle(a,b) local _,d=((a or IDENTITY):Inverse()*(b or IDENTITY)):ToAxisAngle();return math.deg(math.abs(d)) end
local function pelvis(o) return o.root*(o.joints.Root or IDENTITY) end
local fights={}
local function fight(kit,plan) local k=kit.." "..plan;fights[k]=fights[k] or run(kit,nil,2.6,99,{"plan",plan});return fights[k] end
local function last(f) return f.hits[#f.hits] end
local function landsAt(kit,name)
	local p=Fighters[kit].AttackProfile
	p=p and (p[name] or p[Attacks[name].clip or ""]) or {}
	return Attacks[name].startup*(p.startup or 1),p.reaction or Attacks[name].reaction
end

test("every one of them is each kit's own, made on the server's times, with how it is taken and how it is guarded",function()
	local own,guards=0,0
	for _,kit in KITS do
		for _,blow in MOVES[kit] do
			local name=kit.."."..blow
			local clip,taken=Authored.clip(name),Authored.clip("Taken."..name)
			assert(clip,kit.." has no "..blow.." of his own")
			local lands=landsAt(kit,blow)
			assert(math.abs(clip.markers.contact-lands)<.012,string.format("%s lands at %.3f, its clip at %.3f (p12_moves.py again)",name,lands,clip.markers.contact))
			assert(taken,name.." is taken like anything")
			if blow=="Grab" then assert(taken.markers.held,name..": he is not held") else assert(math.abs(taken.markers.hit-Presentation.SNAP)<.002,name.." is not answered on time") end
			local kept=Authored.clip("Kept."..name)
			assert((kept~=nil)==not HELD[blow],name..(if kept then " is guarded: nobody guards against a hold" else " is guarded like anything"))
			if kept then guards+=1;assert(Authored.has("Slip."..tostring(kept.meta.way)..".L"),name..": no dodge in its shape") end
			own+=1
		end
	end
	assert(own==74 and guards==50,own.." blows, "..guards.." guards")
end)

test("no two kits do the same thing alike, nor leave the other one alike",function()
	local n,total,least,who=0,0,1e9,nil
	local function apart(a,b,t,u) local s=0;for _,k in JOINTS do s+=angle(Authored.sample(a,t)[k],Authored.sample(b,u)[k]) end;return s/#JOINTS end
	for _,blow in {"Heavy","Launcher","Sweep","DashAttack","Grab","Throw","ThrowUp"} do
		for i,x in KITS do
			for j=i+1,#KITS do
				local a,b=x.."."..blow,KITS[j].."."..blow
				if table.find(MOVES[x],blow) and table.find(MOVES[KITS[j]],blow) then
					local g=apart(a,b,Authored.clip(a).markers.contact,Authored.clip(b).markers.contact)
					n+=1;total+=g
					if g<least then least=g;who=a.." and "..b end
					local after=blow~="Grab" and apart("Taken."..a,"Taken."..b,Presentation.SNAP+.1,Presentation.SNAP+.1)
					assert(not after or after>9,string.format("%s and %s leave him the same (%.0f degrees a joint)",a,b,after or 0))
				end
			end
		end
	end
	assert(total/n>40 and least>15,string.format("%.0f degrees a joint on average, %.0f for %s",total/n,least,tostring(who)))
end)

test("on the frame it lands he is off his feet, before the server says so; and what sends him up stops the screen as what ends a string",function()
	local me,them,look=V.new(0,3,3),V.new(0,3,0),V.new(0,0,1)
	for _,kit in KITS do
		for _,blow in MOVES[kit] do
			if HELD[blow] then continue end
			local _,reaction=landsAt(kit,blow)
			local g=Presentation.struckBy({fighterId=kit},blow,me,them,look,false)
			assert(g and g.reaction==reaction and g.hitMove==kit.."."..blow,kit.."."..blow..": guessed "..tostring(g and g.reaction))
			assert((g.airborne==true)==(reaction=="Launched" or reaction=="Juggled" or reaction=="Knockdown"),kit.."."..blow..": on his feet or off them")
			if reaction=="Launched" or reaction=="Knockdown" or reaction=="Knockback" then assert(Presentation.stepOf(blow)=="last",kit.."."..blow.." lands like a first blow")
			else assert(type(Presentation.stepOf(blow))=="number",kit.."."..blow.." stops what goes on after it") end
		end
	end
end)

test("knocked down where he stood: the blow throws him, the floor takes him, on his back, and he never stands up in between",function()
	local n=0
	for _,kit in KITS do
		for _,plan in {"heavy","low"} do
			local f=fight(kit,plan)
			local hit=last(f)
			local at=hit.frame+1
			if f.frames[at].b.reaction~="Knockdown" then continue end
			n+=1
			local who=kit.." "..hit.move
			local down,flat,best=false,false,1
			for i=at,#f.frames do
				local b=f.frames[i].b
				if b.reaction~="Knockdown" then break end
				local P=pelvis(b)
				local up=P.UpVector.Y
				if up<.55 then down=true end
				assert(not down or up<.8,string.format("%s: he stands up again on his way down (image %d)",who,i-at))
				if P.LookVector.Y>.85 and P.Position.Y<1.6 then flat=true end
				best=math.min(best,up)
			end
			assert(down and flat,string.format("%s: he does not lie on his back",who))
			-- the blow first: he is seen as it left him, whatever the server's fall lasts
			local seen=0
			for i=at,math.min(at+30,#f.frames) do if string.find(tostring(f.frames[i].b.seen.hitMove),kit,1,true) or f.frames[i].b.joints.Root and pelvis(f.frames[i].b).Position.Y>1.6 then seen+=1 end end
			assert(seen>=9,string.format("%s: the floor has him %d images after the blow",who,seen))
		end
	end
	assert(n>=13,n.." knockdowns")
end)

test("held, he goes where the throw takes him: pulled in, swung round, lifted; and he leaves from there",function()
	for _,kit in KITS do
		for _,plan in {"grab","grab.up"} do
			local f=fight(kit,plan)
			local hit=last(f)
			assert(hit and (hit.move=="Throw" or hit.move=="ThrowUp"),kit..": the "..plan.." never landed")
			assert(Authored.has("Taken."..kit.."."..hit.move..".Led"),kit.."."..hit.move..": he stands there and waits")
			local at=hit.frame+1
			-- no jump: not from the hold to the throw, nor as he is let go
			for i=at-24,at+3 do
				if f.frames[i].b.reaction=="Grabbed" and f.frames[i-1].b.reaction=="Grabbed" or i>=at-1 then
					local d=(pelvis(f.frames[i].b).Position-pelvis(f.frames[i-1].b).Position).Magnitude
					assert(d<2.1,string.format("%s %s: he jumps %.1f studs in one image (%d)",kit,hit.move,d,i-at))
				end
			end
		end
	end
	local function through(kit,plan,fn) local f=fight(kit,plan);local at=last(f).frame+1;for i=at-22,at do fn(f.frames[i].a,f.frames[i].b) end end
	-- the hard worker swings him all the way round
	local behind,near=false,1e9
	through("Leaf","grab",function(a,b)
		if b.reaction~="Grabbed" then return end
		local to=(pelvis(b).Position-a.root.Position)*V.new(1,0,1)
		if to:Dot(a.root.CFrame and a.root.CFrame.LookVector or a.root.LookVector)<-1.5 then behind=true end
		near=math.min(near,to.Magnitude)
	end)
	assert(behind,"Leaf turns by himself")
	assert(near>1,"Leaf turns inside him")
	-- the loudmouth has him over his head
	local high=0
	through("Legion","grab",function(a,b) high=math.max(high,pelvis(b).Position.Y-a.root.Position.Y) end)
	assert(high>2.8,string.format("Legion lifts him %.1f studs",high))
	-- the avenger pulls him onto his knee
	local close=1e9
	through("Lion","grab",function(a,b) if b.reaction=="Grabbed" then close=math.min(close,((pelvis(b).Position-a.root.Position)*V.new(1,0,1)).Magnitude) end end)
	assert(close<2.45,string.format("Lion pushes him from %.1f studs",close))
end)

test("the server says who did it first, then the floor; a short fall has one too, and it is not a free get-up",function()
	local function knock(high,velocity)
		local c,a,b=H.duel("Sand","Leaf")
		c:relocate(a,V.new(0,3,6));c:relocate(b,V.new(0,3+(high or 0),-1))
		Brawler.react(c,b,"Knockdown",velocity,.5,a);b.hitMove="Sand.SandHand"
		local t0=c.now
		local said,down
		for _=1,60 do
			H.step(c,.01)
			if not down and not b.airborne then down=c.now end
			if b.hitMove~="Sand.SandHand" then said=c.now;break end
		end
		return c,b,t0,said,down
	end
	-- put down at once
	local c,b,t0,said,down=knock(0,V.new(0,-24,0))
	assert(down and down-t0<.05,"a hand of sand does not put him down")
	assert(said and said-t0>=Brawler.FLOOR.told-.011 and b.hitMove=="Floor.Soft",string.format("the floor after %.2f s: %s",said and said-t0 or -1,tostring(b.hitMove)))
	assert(b.reactionUntil-down>=Brawler.FLOOR.low-.02 and b.invulnerableUntil>=b.reactionUntil,"he gets up as he touches it")
	-- swept: a sixth of a second in the air
	c,b,t0,said,down=knock(0,V.new(0,6,12))
	assert(said and down and said>=down-.001 and said-down<.03,"the floor is felt before he is on it, or long after")
	assert(b.reactionStartedAt==said,"the floor does not start his gesture again")
end)

-- (26/12, found with ShapecastHitbox on the drawn bodies, lab/outils-tiers/essais-dev: seven gestures of the eight kits stopped
-- short of him, a stud for Lion's last kick) What strikes is against him on the image the blow lands. Not asked of Sand (his sand
-- strikes, not his hands), nor of the blows another body gives (Legion's doubles), nor of the throws (he is let go of).
test("what strikes gets there: on the image it lands, a hand, a foot, a knee or a head is on him",function()
	local fs,serde=require("@lune/fs"),require("@lune/serde")
	local RIG=serde.decode("json",fs.readFile("tools/syphodev/rig.json"))
	local order,have,left={},{HumanoidRootPart=true},table.clone(RIG.joints)
	while #left>0 do for i=#left,1,-1 do local j=left[i];if have[j.part0] then have[j.part1]=true;table.insert(order,{key=RIG.clip_keys[j.name],name=j.name,from=j.part0,to=j.part1,c0=H.C.new(V.new(table.unpack(j.c0.pos))),c1=H.C.new(V.new(table.unpack(j.c1.pos))):Inverse()});table.remove(left,i) end end end
	local function body(o) local W={HumanoidRootPart=o.root};for _,j in order do W[j.to]=W[j.from]*j.c0*(o.joints[j.key] or o.joints[j.name] or IDENTITY)*j.c1 end;return W end
	local TIPS={}
	for _,side in {"Right","Left"} do
		local hand,foot,shin,arm=RIG.sizes[side.."Hand"],RIG.sizes[side.."Foot"],RIG.sizes[side.."LowerLeg"],RIG.sizes[side.."LowerArm"]
		TIPS[side.."Hand"]={V.new(0,-hand[2]/2,0),V.new(0,0,0)};TIPS[side.."Foot"]={V.new(0,0,-foot[3]/2),V.new(0,-foot[2]/2,foot[3]*.3)}
		TIPS[side.."LowerLeg"]={V.new(0,shin[2]/2,-shin[3]/2),V.new(0,-shin[2]*.3,-shin[3]/2)};TIPS[side.."LowerArm"]={V.new(0,arm[2]/2,0),V.new(0,-arm[2]*.3,0)}
	end
	TIPS.Head={V.new(0,.1,-RIG.sizes.Head[3]/2)}
	local function gap(a,b)
		local A,B,least=body(a),body(b),1e9
		for part,tips in TIPS do for _,tip in tips do
			local at=(A[part]*H.C.new(tip)).Position
			for name,size in RIG.sizes do
				local p=B[name]:PointToObjectSpace(at)
				least=math.min(least,V.new(math.max(0,math.abs(p.X)-size[1]/2),math.max(0,math.abs(p.Y)-size[2]/2),math.max(0,math.abs(p.Z)-size[3]/2)).Magnitude)
			end
		end end
		return least
	end
	local ANOTHER={UzumakiKick=true,MirrorClone=true,Throw=true,ThrowUp=true}
	local n=0
	for _,kit in KITS do
		if kit=="Sand" then continue end
		fights[kit.." string"]=fights[kit.." string"] or run(kit,nil,2.6,99)
		for _,plan in {"string","heavy","launcher","low","side","dash","air.plain","air.switch"} do
			local f=if string.sub(plan,1,3)=="air" then run(kit,nil,3.4,99,{"plan",plan}) else fight(kit,plan)
			for _,h in f.hits do
				if not h.move or ANOTHER[h.move] then continue end
				local least=1e9
				for i=math.max(1,h.frame-2),math.min(#f.frames,h.frame+3) do least=math.min(least,gap(f.frames[i].a,f.frames[i].b)) end
				n+=1
				assert(least<.35,string.format("%s, %s: %s stops %.2f studs short of him",kit,plan,h.move,least))
			end
		end
	end
	assert(n>150,n.." blows looked at")
end)

-- (26/12, seen in Studio, each blow stood still on its impact: a fist on the face and the spark at the belly, or behind him)
test("the spark is where he is hit: on his skin, at the hand or the foot that struck, at the head for a blow at the head",function()
	local fs,serde=require("@lune/fs"),require("@lune/serde")
	local RIG=serde.decode("json",fs.readFile("tools/syphodev/rig.json"))
	local order,have,left={},{HumanoidRootPart=true},table.clone(RIG.joints)
	while #left>0 do for i=#left,1,-1 do local j=left[i];if have[j.part0] then have[j.part1]=true;table.insert(order,{key=RIG.clip_keys[j.name],name=j.name,from=j.part0,to=j.part1,c0=H.C.new(V.new(table.unpack(j.c0.pos))),c1=H.C.new(V.new(table.unpack(j.c1.pos))):Inverse()});table.remove(left,i) end end end
	local function body(o) local W={HumanoidRootPart=o.root};for _,j in order do W[j.to]=W[j.from]*j.c0*(o.joints[j.key] or o.joints[j.name] or IDENTITY)*j.c1 end;return W end
	local function size(part) return V.new(table.unpack(RIG.sizes[part])) end
	local function tips(o) local W,out=body(o),{};for i,t in Presentation.STRIKES do local s=size(t[1]);out[i]=(W[t[1]]*H.C.new(V.new(s.X*t[2],s.Y*t[3],s.Z*t[4]))).Position end;return out end
	local ANOTHER={UzumakiKick=true,MirrorClone=true,Throw=true,ThrowUp=true,Grab=true}
	local n,middle=0,0
	for _,kit in KITS do
		if kit=="Sand" then continue end
		fights[kit.." string"]=fights[kit.." string"] or run(kit,nil,2.6,99)
		for _,plan in {"string","heavy","launcher","low","side","dash"} do
			local f=fight(kit,plan)
			for _,h in f.hits do
				if not h.move or ANOTHER[h.move] or h.frame<3 then continue end
				local last,now=f.frames[h.frame-1],f.frames[h.frame]
				local a,b=tips(last.a),tips(now.a)
				local pairs,boxes={},{}
				for i,to in b do pairs[i]={a[i],to} end
				local W=body(now.b)
				for _,part in Presentation.STRUCK_ON do table.insert(boxes,{W[part],size(part)}) end
				local at=Presentation.meets(pairs,boxes,now.a.root.Position)
				assert(at,kit..", "..plan..": "..h.move.." lands nowhere on him")
				local hand,skin=1e9,1e9
				for i=math.max(1,h.frame-1),math.min(#f.frames,h.frame+1) do for _,p in tips(f.frames[i].a) do hand=math.min(hand,(p-at).Magnitude) end end
				for _,box in boxes do
					local l,s=box[1]:PointToObjectSpace(at),box[2]*.5
					local out=V.new(math.max(0,math.abs(l.X)-s.X),math.max(0,math.abs(l.Y)-s.Y),math.max(0,math.abs(l.Z)-s.Z)).Magnitude
					local deep=math.min(s.X-math.abs(l.X),s.Y-math.abs(l.Y),s.Z-math.abs(l.Z))
					skin=math.min(skin,if out>0 then out else math.max(0,deep))
				end
				assert(hand<1.3,string.format("%s, %s: the spark of %s %.1f studs from what struck",kit,plan,h.move,hand))
				assert(skin<.05,string.format("%s, %s: the spark of %s %.2f studs off his skin",kit,plan,h.move,skin))
				n+=1;if math.abs(at.Y-now.b.root.Position.Y)<.5 then middle+=1 end
			end
		end
	end
	assert(n>100 and middle<n*.25,string.format("%d blows of %d land at the middle of him",middle,n))
end)

print(string.format("NinjaDuel the rest of a duel (26/12): %d PASS",passed))
