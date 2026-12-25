-- (25/12, François on the eight strings: « maintenant […] il faudrait le même système, mais pour la réception des coups, quand
-- on bloque, quand on esquive, quand on se déplace, mais surtout pour la réception […] quand on donne un coup, ben, la réponse
-- est adaptée, parce que là, ça fait un décalage »)
-- The other half of the strings (tools/blender/p10_answers.py, p10_poses.py): each light blow has its own answer, made on the
-- server's clock; the guard is where the blow lands before it does; a dodge has the shape of what it avoids; a body a blow
-- misses minds it; and all of it starts on the frame the blow is drawn, not when the server's word comes.
-- A change of rhythm (Fighters.AttackProfile) asks for the clips again:
--   lune run tools/syphodev/blow_times.luau T.json && python3 tools/blender/p10_answers.py OUT T.json --write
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
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local KITS={"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function string_(kit) return if (Fighters[kit].StringLength or 4)>=5 then {"Light1","Light2","Light4","Light5","Light3"} else {"Light1","Light2","Light4","Light3"} end
local function profile(kit,blow) return Fighters[kit].AttackProfile[blow] or {} end
local function lasts(kit,blow,what) return Attacks[blow][what]*(profile(kit,blow)[what] or 1) end
local function stopOf(blow) return Presentation.STEP_STOP[Presentation.stepOf(blow)] end
local function angle(a,b) local _,d=(a:Inverse()*b):ToAxisAngle();return math.deg(math.abs(d)) end
local JOINTS={"Root","Waist","Neck","Right","Left","RightElbow","LeftElbow"}
local function jointOf(pose,k) return pose[k] or pose[if k=="Right" then "RightShoulder" elseif k=="Left" then "LeftShoulder" else k] or H.C.identity end
-- how far a drawn body is from the clip `name` between two of its moments (degrees a joint)
local function off(joints,name,from,to)
	local best=math.huge
	for t=from,to,.01 do
		local want,sum=Authored.sample(name,math.clamp(t,0,Authored.length(name))),0
		for _,k in JOINTS do sum+=angle(jointOf(joints,k),want[k]) end
		best=math.min(best,sum/#JOINTS)
	end
	return best
end

test("each of the light blows has its answer, on the server's clock: the next blow finds him in it, and it ends when he is free",function()
	local n=0
	for _,kit in KITS do
		local blows=string_(kit)
		for i,blow in blows do
			local clip=Authored.clip("Taken."..kit.."."..blow)
			assert(clip,kit.."."..blow.." is taken like any other blow")
			n+=1
			assert(math.abs(clip.markers.hit-Presentation.SNAP)<.002,blow..": not what the screen stops on")
			local stun=profile(kit,blow).stun or Attacks[blow].stun
			if blows[i+1] then
				local due=Presentation.SNAP+lasts(kit,blow,"active")+lasts(kit,blows[i+1],"startup")-stopOf(blow)
				assert(math.abs(clip.markers.next-due)<.012,string.format("%s.%s: the next blow comes at %.3f, not %.3f (p10_answers.py again)",kit,blow,due,clip.markers.next))
				local free=Presentation.SNAP+stun-stopOf(blow)
				assert(math.abs(clip.markers.free-free)<.012,string.format("%s.%s: free at %.3f, not %.3f",kit,blow,free,clip.markers.free))
			end
		end
	end
	assert(n==34 and Authored.has("Taken.GentleFist.PalmThrust"),n.." answers")
end)

test("no two blows are taken alike: not in a string, not from one kit to the next",function()
	local function hit(name) return Authored.sample(name,Presentation.SNAP+.06) end
	local total,n=0,0
	for _,kit in KITS do
		local blows=string_(kit)
		for i=2,#blows do
			local a,b=hit("Taken."..kit.."."..blows[i-1]),hit("Taken."..kit.."."..blows[i])
			local sum=0
			for _,k in JOINTS do sum+=angle(a[k],b[k]) end
			assert(sum/#JOINTS>14,string.format("%s: %s is taken like %s (%.0f degrees a joint)",kit,blows[i],blows[i-1],sum/#JOINTS))
			total+=sum/#JOINTS;n+=1
		end
	end
	assert(total/n>30,string.format("%.0f degrees a joint on average",total/n))
end)

local fights={}
test("hammered, he is where the blow puts him while the screen is stopped on it, and never half-way back when the next one lands",function()
	for _,kit in KITS do
		local f=run(kit,nil,2.4,99)
		fights[kit]=f
		assert(#f.hits>=#string_(kit)-1,kit..": "..#f.hits.." blows landed")
		for i,h in f.hits do
			local name="Taken."..kit.."."..h.move
			-- the fourth frame after it lands: the stop is on
			local at=f.frames[h.frame+1+4]
			assert(at.b.seen.hitMove==kit.."."..h.move,"the server named "..tostring(at.b.seen.hitMove).." for "..kit.."."..h.move)
			local away=off(at.b.joints,name,Presentation.SNAP-.03,Presentation.SNAP+.02)
			assert(away<9,string.format("%s: %.0f degrees a joint from it with the screen stopped",name,away))
			local after=f.hits[i+1]
			if after then
				-- the last frame before the next one: still in his answer (his guard back would be the shared stance)
				local before=f.frames[after.frame+1-1]
				local gone=off(before.b.joints,name,Authored.clip(name).markers.next-.04,Authored.clip(name).markers.next+.02)
				assert(gone<14,string.format("%s: %.0f degrees a joint from it when %s lands",name,gone,after.move))
			end
		end
	end
end)

test("he is held where the blow met him, then thrown to where the server has carried him, not set there",function()
	for _,kit in {"Lion","Legion"} do
		local f=fights[kit]
		for i=1,#f.hits-1 do
			local h=f.hits[i]
			local stop=stopOf(h.move)
			local p0=f.frames[h.frame+1].b.root.Position
			for k=1,math.floor(stop*60)-1 do assert((f.frames[h.frame+1+k].b.root.Position-p0).Magnitude<.02,kit.."."..h.move..": he slides while the screen is stopped") end
			local worst=0
			for k=h.frame+1,f.hits[i+1].frame do worst=math.max(worst,(f.frames[k+1].b.root.Position-f.frames[k].b.root.Position).Magnitude) end
			assert(worst<.36,string.format("%s.%s: %.2f stud in a frame",kit,h.move,worst))
		end
	end
	assert(Presentation.held(0)==1 and Presentation.held(.05)<.4 and Presentation.held(.31)==0,"let go")
end)

test("the guard is on the blow before it lands, is driven home by it, and comes back to his own",function()
	for _,kit in KITS do
		local f=run(kit,nil,1.2,99,{"guard"})
		assert(#f.hits>=1 and f.hits[1].blocked,kit..": nothing on the guard")
		for _,h in f.hits do
			if h.move~="Light1" then continue end
			local name="Kept."..kit..".Light1"
			local at=f.frames[h.frame+1]
			local away=off(at.b.joints,name,Motion.SEEN-.04,Motion.SEEN+.03)
			assert(away<8,string.format("%s: %.0f degrees a joint from it as the blow lands",name,away))
			assert(at.b.mode=="guard",tostring(at.b.mode))
		end
	end
	-- (pure) not reached: his arms go to it and come back, without being driven
	local own=Authored.sample("Leaf.Guard",0)
	local move="Lion.Light3"
	local cover=Authored.sample("Kept."..move,Motion.SEEN-.035)
	local late=Motion.kept(move,.05,false,own)
	local driven=Motion.kept(move,.1,true,own)
	assert(late and driven,"nothing shown")
	assert(angle(late.Root,driven.Root)+(late.Root.Position-driven.Root.Position).Magnitude*20>6,"a blow that falls short drives him back")
	assert(Motion.kept(move,-Motion.SEEN-.01,false,own)==nil and Motion.kept(move,.2,false,own)==nil and Motion.kept(move,1,true,own)==nil,"it goes on")
	assert(Motion.kept("Lion.DashAttack",0,true,own)==nil,"a blow without a cover")
	-- and the clip is entered from his own guard, whatever it is, without a jump
	local first=Motion.kept(move,-Motion.SEEN+1/60,false,own)
	for _,k in JOINTS do assert(angle(first[k],own[k])<40,k.." jumps into the guard") end
	assert(cover~=nil)
end)

test("a guard keeps count of the blows it is on: one at a time, the one before it as long as it shows",function()
	local memo={}
	local function coming(blow,t,close) return {move="Leaf.Light1",blow=blow,t=t,close=close or -1} end
	assert(Motion.guardReads(memo,coming(1,-.3),0,1/60)==nil,"it sees too far ahead")
	assert(Motion.guardReads(memo,coming(1,-.1,6),0,1/60)==nil,"it minds a blow thrown far from him")
	local k=Motion.guardReads(memo,coming(1,-.1),0,1/60)
	assert(#k==1 and not k[1].landed,"seen")
	k=Motion.guardReads(memo,coming(1,.005),0,1/60)
	assert(k[1].landed,"it was in reach")
	k=Motion.guardReads(memo,nil,0,.05)
	assert(#k==1 and math.abs(k[1].t-.055)<1e-6,"his guard has a clock of its own once the blow is over")
	k=Motion.guardReads(memo,coming(2,-.05,.6),0,1/60)
	assert(#k==2 and k[2].blow==2,"the next one")
	k=Motion.guardReads(memo,coming(2,.02,.6),0,1/60)
	assert(not k[2].landed,"short of him")
	k=Motion.guardReads(memo,coming(2,.03,.6),.17,1/60)
	assert(k[2].landed,"the server says it did land")
	for _=1,60 do Motion.guardReads(memo,nil,0,1/60) end
	assert(memo.kept==nil,"it never forgets")
end)

test("a perfect guard throws the blow back: his arms go out at it, and the one who struck is opened by it",function()
	local memo={parries=0}
	Motion.guardReads(memo,{move="Lion.Light3",blow=3,t=-.03,close=-1},0,1/60,0)
	local k=Motion.guardReads(memo,nil,0,1/60,1)
	assert(k and k[1].parried and k[1].t==0,"the server's word on it")
	k=Motion.guardReads(memo,nil,0,1/60,1)
	assert(k[1].t>0 and not k[1].landed,"on a clock of its own")
	local own=Authored.sample("Leaf.Guard",0)
	local thrown,held=Motion.kept("Lion.Light3",.08,false,own,true),Motion.kept("Lion.Light3",.08,true,own)
	assert(thrown.Root.Position.Z<held.Root.Position.Z-.5,"he is driven back by a blow he throws back")
	assert(Motion.kept("Lion.Light3",.4,false,own,true)==nil,"for ever")
	-- the whole of it: the last blow of a string met by a guard raised as soon as he is let go
	local f=run("Lion",nil,1.75,99,{"late"})
	local at=nil
	for i,x in f.frames do if x.a.state=="Stunned" then at=i;break end end
	assert(at,"it was not a perfect guard")
	local a,b=f.frames[at+9].a,f.frames[at+9].b
	assert(a.mode=="exposed" and b.mode=="guard",tostring(a.mode).." "..tostring(b.mode))
	-- (Z is behind him) his hips go back and his chest opens
	assert(a.joints.Root.Position.Z>.35 and a.joints.Root.LookVector.Y>.15,"he leans on over the one who has thrown him back")
end)

test("a dodge has the shape of what it avoids, and goes where he asks",function()
	local function shape(move,side,ahead,t,close) return (Motion.slipFor({move=move,blow=1,t=t or -.1,close=close or 0},side,ahead)) end
	assert(shape("Leaf.Light1",-1,0)=="Slip.past.L" and shape("Flashstep.Light1",1,0)=="Slip.under.R" and shape("Lion.Light4",0,-1)=="Slip.back.B"
		and shape("Legion.Light2",0,1)=="Slip.out.F" and shape("Copycat.Light2",1,.2)=="Slip.over.R","by the blow")
	assert(shape("Leaf.Light1",1,0,-.6)==nil and shape("Leaf.Light1",1,0,.2)==nil and shape("Leaf.Light1",1,0,-.1,9)==nil and shape("Lion.Heavy",1,0)==nil and Motion.slipFor(nil,1,0)==nil,"nothing is coming")
	for _,kit in KITS do for _,blow in string_(kit) do for _,way in {{-1,0},{1,0},{0,-1},{0,1}} do assert(shape(kit.."."..blow,way[1],way[2]),kit.."."..blow..": no way out") end end end
	-- drawn: out of the way of it by the time it would have landed (contact - .1 s, then four frames)
	local f=run("Leaf","GentleFist",1.2,1,{"dodge","Light1","L"})
	local first=nil
	for i,x in f.frames do if x.b.state=="Dodging" then first=i;break end end
	assert(first and f.frames[first+5].b.mode=="defense","he never dodged")
	assert(off(f.frames[first+5].b.joints,"Slip.past.L",.05,.13)<9,"not in the shape of it")
	assert(#f.hits==0,"struck all the same")
	-- the acrobats keep their own figures for what they are off the line of, or over
	local c,a=H.duel("Leaf","Lion")
	local way=function(move,dir) return Motion.dodgeShape(a.model,{fighterId="Leaf",velocity=a.root.CFrame:VectorToWorldSpace(dir)*35,incoming={move=move,blow=1,t=-.1,close=0}}) end
	assert(way("Lion.Light1",V.new(1,0,0))==nil and way("Flashstep.Light1",V.new(1,0,0))=="Slip.under.R","the cartwheel")
	assert(c)
end)

test("a blow that falls short of him is minded: he leans out of its way, and it passes",function()
	assert(Motion.minds(0,.5)==1 and Motion.minds(0,-.5)<.4 and Motion.minds(0,-.5)>.2 and Motion.minds(0,5)==0,"how much")
	assert(Motion.minds(-.2,.5)==0 and Motion.minds(.4,.5)==0,"when")
	local last=0
	for i=0,60 do local w=Motion.minds(-.2+i*.01,1);assert(math.abs(w-last)<.2,"it jumps");last=w end
	local own=Authored.sample("Leaf.Idle",0)
	local out,w=Motion.sway(own,{move="Lion.Light1",blow=1,t=0,close=.4})
	assert(w==1 and angle(out.Waist,own.Waist)>8 and out.Root.Position.Z>own.Root.Position.Z+.2,"he does not move")
	local same=Motion.sway(own,{move="Lion.Light1",blow=1,t=0,close=9})
	assert(same==own,"he minds what is nowhere near him")
end)

test("what is coming is read on the clock of the one who throws it",function()
	local foe={fighterId="Lion",state="Startup",attackName="Light1"}
	local lands=Presentation.contactOf("Light1","Lion")
	local r=Presentation.incoming(foe,{attackElapsed=lands-.05,blow=7},4.1)
	assert(r.move=="Lion.Light1" and r.blow==7 and math.abs(r.t+.05)<1e-6 and r.close<0,"the blow")
	assert(Presentation.incoming(foe,{attackElapsed=lands,blow=7},9).close>2,"it does not reach him")
	assert(Presentation.incoming({fighterId="Lion",state="Neutral",attackName="Light1"},{attackElapsed=0},4)==nil,"over")
	assert(Presentation.incoming({fighterId="Lion",state="Startup",attackName="Light1",reaction="HitStun"},{attackElapsed=0},4)==nil,"cut short")
	assert(Presentation.incoming({fighterId="Lion",state="Startup",attackName="Light1",armed=true},{attackElapsed=0},4)==nil,"another blow, with a blade")
	-- the client's name for a blow is the server's
	for _,x in {{fighterId="Lion"},{fighterId="Lion",attackVariant="LionKick"},{fighterId="Lion",armed=true},{fighterId="Lion",clips="Rogue"}} do
		assert(Presentation.moveOf(x,"Light1")==Brawler.moveName(x,"Light1"),"two names for one blow")
	end
end)

test("the client knows what the server will say of a blow: he takes it on the frame it touches him, and goes on when the word comes",function()
	for _,kit in KITS do
		for _,h in fights[kit].hits do
			local x=fights[kit].frames[h.frame+1]
			local said=x.b.seen
			local me,them=x.a.root.Position,x.b.root.Position
			local guess=Presentation.struckBy({fighterId=kit},h.move,me,them,x.b.root.LookVector)
			assert(guess,kit.."."..h.move..": not guessed")
			assert(guess.reaction==said.reaction and guess.hitMove==said.hitMove,string.format("%s.%s: %s %s, the server says %s %s",kit,h.move,guess.reaction,guess.hitMove,tostring(said.reaction),tostring(said.hitMove)))
			assert(guess.hitZone==said.hitZone and guess.hitKind==said.hitKind and guess.hitTwist==said.hitTwist,kit.."."..h.move..": where, or how")
			assert(math.abs(guess.hitAngle-said.hitAngle)<12,string.format("%s.%s: from %.0f, the server says %.0f",kit,h.move,guess.hitAngle,said.hitAngle))
			if guess.reaction=="HitStun" then assert(math.abs(guess.reactionFor-said.reactionFor)<.03,string.format("%s.%s: held %.2f, the server says %.2f",kit,h.move,guess.reactionFor,said.reactionFor)) end
		end
	end
	local view={reaction="HitStun",hitMove="Lion.Light1",hitAngle=0,reactionFor=.57}
	local self_=setmetatable({clocks={bot={}},takenGuess={at=10,serial=4,view=view}},{__index=Presentation})
	local bot={state="Neutral",health=90,impactSerial=4,attackName="Light1"}
	local v=self_:applyTaken(bot,10.01)
	assert(v~=bot and v.reaction=="HitStun" and v.hitMove=="Lion.Light1" and v.impactSerial==-5 and v.attackName==nil and bot.reaction==nil,"he waits for the server")
	self_.clocks.bot={reaction="HitStun",impactSerial=-5,reactionAt=10}
	local word={state="Neutral",health=84,impactSerial=5,reaction="HitStun",hitMove="Lion.Light1"}
	assert(self_:applyTaken(word,10.09)==word and self_.takenGuess==nil,"the server's word")
	assert(self_.clocks.bot.impactSerial==5 and self_.clocks.bot.reactionAt==10,"he takes it a second time")
	-- blocked, dodged, or never confirmed: it was not so
	for _,x in {{state="Guarding",health=90,impactSerial=4},{state="Dodging",health=90,impactSerial=4}} do
		self_.takenGuess={at=10,serial=4,view=view}
		assert(self_:applyTaken(x,10.02)==x and self_.takenGuess==nil,x.state)
	end
	self_.takenGuess={at=10,serial=4,view=view}
	assert(self_:applyTaken(bot,10+Presentation.TAKEN_WAIT+.01)==bot,"it goes on without the server")
end)

-- The client's own frame (Presentation:update) on a server `lag` seconds away (there and back), the button hammered: what is
-- sent 30 times a second arrives half of it later, and so does what is pressed.
local function played(kit,foe,lag,seconds,does)
	local Smear,Feedback=H.load("Client/MotionSmear"),H.load("Client/VelmoraHitFeedback")
	local env=getfenv(Presentation.update)
	local T=1000
	local none=function() end
	local kept={os=rawget(env,"os"),step=Smear.step,limbs=Smear.limbs,impact=Feedback.impact,burst=Feedback.burst,character=H.localPlayer.Character}
	env.os=setmetatable({clock=function() return T end},{__index=os});Smear.step=none;Smear.limbs=none;Feedback.impact=none;Feedback.burst=none
	local ok,out=pcall(function()
		H.clearWalls()
		local c,a,b=H.duel(kit,foe)
		c:relocate(a,V.new(0,3,2.4));c:relocate(b,V.new(0,3,-2.4))
		a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
		H.localPlayer.Character=a.model
		a.model.Parent={FindFirstChild=function(_,n) return if n==b.id then b.model else nil end}
		local function sent(x)
			return {id=x.id,fighterId=x.fighterId,clips=x.clips,health=x.health,maxHealth=x.def.Health,chakra=x.chakra,maxChakra=100,stamina=x.stamina or 100,state=x.state,airborne=x.airborne,reaction=x.reaction,
				guess=Brawler.guessView(c,x),counter=math.max(0,(x.counterUntil or 0)-c.now),awaken=0,illusion=0,warpSerial=x.warpSerial or 0,pursuit=0,tenketsu=0,throwElapsed=c.now-(x.throwStarted or -10),throwRelease=.1,
				attackName=x.attackName,attackSerial=x.attackSerial or 0,attackVariant=x.attackVariant,attackElapsed=c.now-(x.attackStarted or 0),armed=x.armed==true,impactSerial=x.impactSerial or 0,impactHeavy=x.impactHeavy,impactStyle=x.impactStyle,
				hitFrom=x.hitFrom,hitAngle=x.hitAngle,hitStrength=x.hitStrength or 0,hitZone=x.hitZone,hitKind=x.hitKind,hitTwist=x.hitTwist,hitMove=x.hitMove,groundPose=x.groundPose,
				reactionElapsed=math.max(0,c.now-(x.reactionStartedAt or c.now)),reactionFor=if x.reaction=="HitStun" then x.reactionUntil-(x.reactionStartedAt or x.reactionUntil) else nil,
				velocity=x.root.AssemblyLinearVelocity,speed=0,position=x.root.Position,lookVector=x.root.CFrame.LookVector,guardImpact=math.max(0,(x.guardImpact or 0)-c.now),events={},combo=x.combo,cue="",dodge=0,read=0,techniques={},turn=0}
		end
		local P=Presentation.new()
		P.fx={update=none,impact=none,sync=none,jumpSound=none,getUpSound=none,reset=none};P.bodies={update=none,reset=none}
		local coming,asked,data,rows={},{},nil,{}
		local press,start=T+.35,c.now
		for f=1,math.floor(seconds*60) do
			T+=1/60
			while asked[1] and asked[1]<=T do table.remove(asked,1);c:request(a,"Attack",a.root.CFrame.LookVector) end
			if does then does(c,b,f) end
			while c.now-start<T-1000-.005 do H.step(c,.01) end
			if f%2==0 then table.insert(coming,{at=T+lag/2,data={phase="Duel",epoch=1,human=sent(a),bot=sent(b),impacts={},impactSerial=0}}) end
			while coming[1] and coming[1].at<=T do data=table.remove(coming,1).data end
			if data then
				if T>=press then
					P.smooth={human={pos=a.root.Position,vel=V.zero},bot={pos=b.root.Position,vel=V.zero}};P.inputDir=V.zero;P.lead={v=V.zero,off=V.zero};P.myLook=a.root.CFrame.LookVector
					P:predictStrike("Attack",data,T,lag);table.insert(asked,T+lag/2);press=T+.05
				end
				local before=P.localHit
				P:update(data,1/60)
				local h,q=P.clocks.human,P.clocks.bot
				local pose={};for k,m in b.model.joints do pose[k]=m.Transform end
				table.insert(rows,{hit=P.localHit~=before and P.localHit.name or nil,serial=data.bot.impactSerial,mode=string.match(P.presented.bot,"^%a+"),reaction=q.reaction,elapsed=q.reactionElapsed,blow=h.attackName,since=h.attackElapsed,pose=pose})
			end
		end
		return rows
	end)
	env.os=kept.os;Smear.step=kept.step;Smear.limbs=kept.limbs;Feedback.impact=kept.impact;Feedback.burst=kept.burst;H.localPlayer.Character=kept.character
	assert(ok,out)
	return out
end
test("in the client's own frames, the server near or far, a blow and its answer are drawn together",function()
	for _,lag in {0,.09,.16} do
		local rows=played("Lion","Leaf",lag,1.9)
		local first=nil
		for i,x in rows do if x.hit then first=i;break end end
		assert(first and rows[first].mode=="defense",string.format("%.2f s away: he does not take it on the frame it touches him",lag))
		-- the server's word: later, and he goes on from where he is
		local word=nil
		for i=first,#rows do if rows[i].serial==1 then word=i;break end end
		assert(word and word-first>=math.floor(lag*60)-1,"the word came with it")
		for i=first+1,math.min(#rows,word+8) do assert(rows[i].elapsed>=rows[i-1].elapsed-1e-6 and rows[i].mode=="defense",string.format("%.2f s away: he takes it a second time when the server's word comes",lag)) end
		-- and each blow after it, guessed or not: its answer leaves within two frames of its contact, as it is drawn
		local n,was=0,nil
		for i=first+1,#rows do
			local x=rows[i]
			if x.reaction and x.elapsed==0 and rows[i-1].elapsed>.05 then
				n+=1
				local late=x.since-Presentation.contactOf(x.blow,"Lion")
				assert(math.abs(late)<.036,string.format("%.2f s away: %s is answered %.0f ms after it lands",lag,tostring(x.blow),late*1000))
			end
			was=x
		end
		assert(n>=2 and was,"only "..n.." more blows")
	end
	-- on a guard as well: his arms are on the blow as this client draws it
	local rows=played("Lion","Leaf",.09,1.2,function(c,b,f) if f==6 then c:request(b,"Guard",b.root.CFrame.LookVector) end end)
	local seen=0
	for i=2,#rows do
		local x,y=rows[i-1],rows[i]
		local lands=Presentation.contactOf("Light1","Lion")
		if y.blow=="Light1" and x.since<lands and y.since>=lands then
			seen+=1
			assert(y.mode=="guard" and off(y.pose,"Kept.Lion.Light1",Motion.SEEN-.04,Motion.SEEN+.05)<9,string.format("%.0f degrees a joint from it",off(y.pose,"Kept.Lion.Light1",Motion.SEEN-.04,Motion.SEEN+.05)))
		end
	end
	assert(seen>=1,"no blow on the guard")
end)

test("an answer from the side turns the body to the blow, from behind it is the shared one",function()
	local function at(deg,t) return Motion.answer({fighterId="Leaf",hitMove="Lion.Light1",hitAngle=deg},t or .06) end
	assert(at(0) and at(45) and not at(100) and not at(180),"from where")
	assert(angle(at(0).Root,at(45).Root)>40,"he is not turned to it")
	assert(Motion.answer({fighterId="Leaf",hitMove=nil,hitAngle=0},.06)==nil and Motion.answer({fighterId="Leaf",hitMove="Lion.Heavy",hitAngle=0},.06)==nil,"a blow without an answer")
	-- let go early (a buff, a counter): his own stance is back when he is
	local own=Authored.sample("Leaf.Idle",0)
	local c=Authored.clip("Taken.Lion.Light1")
	local pose=Motion.answer({fighterId="Leaf",hitMove="Lion.Light1",hitAngle=0,reactionFor=c.markers.free},c.markers.free+.001,own)
	for _,k in JOINTS do assert(angle(pose[k],own[k])<3,k.." is not back") end
end)
print(string.format("NinjaDuel the answers to the blows (25/12): %d PASS",passed))
