-- Two bodies fighting as the game draws them, frame by frame, without Studio: the server's own duel (tests/Harness), the button
-- hammered, and both bodies drawn by the client's pose engine (Client/VelmoraMotionEngine) with its freeze on each contact.
-- For looking at the blows (tools/syphodev/fight_rows.luau) and for testing how they are answered (tests/Answers.spec.luau).
--   run(kit,foe,seconds,blows,what) -> {frames: {a,b: {root, joints, mode, state, move, reaction, seen}}, hits}
--   blows: how many before he lets go of the button; what: see fight_rows.luau.
return function(H)
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Presentation=H.load("Client/Presentation")
local Brawler=H.load("Server/Brawler")
local Attacks,Fighters=H.load("Shared/Attacks"),H.load("Shared/Fighters")
return function(kit,foe,seconds,blows,what)
what=what or {}
if not foe or foe=="-" then foe=if kit=="Leaf" then "Lion" else "Leaf" end
H.clearWalls()
local c,a,b=H.duel(kit,foe)
local profile=function(name) local p=Fighters[kit].AttackProfile;return p and (p[name] or p[Attacks[name].clip or ""]) or {} end
local far=2.6
if what[1]=="miss" then local s,p=Attacks.Light1,profile("Light1");far=((p.contact or s.contact or 3.6)+(s.travel or 0)*(p.travel or 1)*.6)/2 end
c:relocate(a,V.new(0,3,far));c:relocate(b,V.new(0,3,-far))
a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position);b.root.CFrame=H.C.lookAt(b.root.Position,a.root.Position)
local clocks,struck={[a]={},[b]={}},b
local freeze=0
local clock=0
local function visual(x,other)
	local k=clocks[x]
	local held=clock<freeze
	if held then k.held=k.held or clock elseif k.held then
		local d=clock-k.held;k.held=nil
		if k.at then k.at+=d end
		if k.hit then k.hit=if k.taken then clock-k.taken else k.hit+d end
		k.taken=nil
	end
	local at=k.held or clock
	if x.attackName~=k.name or (x.attackSerial or 0)~=k.serial then k.name=x.attackName;k.serial=x.attackSerial or 0;k.blow=(k.blow or 0)+1;k.at=clock-math.clamp(c.now-(x.attackStarted or c.now),0,.12) end
	if Presentation.struckAgain(k,x) then k.hit=clock end
	local v={id=x.id,fighterId=x.fighterId,clips=x.clips,health=x.health,maxHealth=x.def.Health,state=x.state,airborne=x.airborne,reaction=x.reaction,attackName=x.attackName,
		attackSerial=x.attackSerial or 0,attackVariant=x.attackVariant,whiffed=if x.state=="Recovery" and x.attackWhiffed then true else nil,impactSerial=x.impactSerial or 0,
		impactHeavy=x.impactHeavy,impactStyle=x.impactStyle,hitFrom=x.hitFrom,hitAngle=x.hitAngle,hitStrength=x.hitStrength or 0,hitZone=x.hitZone,hitKind=x.hitKind,hitTwist=x.hitTwist,hitMove=x.hitMove,
		flung=if x.flung and (x.reaction=="Knockback" or x.reaction=="Knockdown") then true else nil,
		groundPose=x.groundPose,groundSide=x.groundSide,velocity=x.root.AssemblyLinearVelocity,speed=V.new(x.root.AssemblyLinearVelocity.X,0,x.root.AssemblyLinearVelocity.Z).Magnitude,
		position=x.root.Position,lookAt=other.root.Position,guardImpact=math.max(0,(x.guardImpact or 0)-c.now),turn=x.turnRate or 0,events={Parry=x.events and x.events.Parry},combo=x.combo,cue=if (x.cueUntil or 0)>c.now then x.cue else ""}
	v.reactionFor=if x.reaction=="HitStun" then x.reactionUntil-(x.reactionStartedAt or x.reactionUntil) else nil
	if x.state=="Dodging" and x.dodgeDirection then v.velocity=x.dodgeDirection*35 end      -- (Server/Matches)
	-- a jutsu: which one, since when, what is left of its seals, how long it has been held; a thing thrown
	v.castId=x.castId;v.castElapsed=if x.castId then c.now-(x.castStarted or c.now) else nil
	v.channel=if x.state=="TechniqueChannel" then math.max(0,x.untilTime-c.now) else 0
	v.techCharge=if x.state=="TechniqueChannel" then x.techCharge else nil
	v.throwSerial=x.throwSerial or 0;v.throwKind=x.throwKind;v.throwElapsed=c.now-(x.throwStarted or -10);v.throwRelease=x.throwRelease or .1
	v.attackElapsed=if x.attackName then math.max(0,at-(k.at or at)) else 0
	if held and x==struck and x.reaction then k.taken=if k.floor then 0 else math.clamp(clock-(k.hit or clock),0,.06) end      -- Presentation.SNAP
	v.reactionElapsed=if not x.reaction then 0 elseif held and x==struck then k.taken else math.max(0,at-(k.hit or at))
	return v
end
-- The struck body is held where the blow met it while the screen stops, then let go (Presentation.held).
-- And the one who comes down on him with him (Presentation.rides).
local keep={}
local function drawnRoot(x)
	local cf=x.root.CFrame
	local h=keep[x] or {};keep[x]=h
	if clock<freeze and (h.at or (x==struck and (x.reaction~=nil or h.free~=nil)) or (Presentation.rides and Presentation.rides(x))) then
		h.at=h.at or cf.Position;h.free=nil;h.gap=h.at-cf.Position
		return cf.Rotation+h.at
	end
	if h.at then h.at=nil;h.free=clock end
	if h.free then return cf.Rotation+(cf.Position+h.gap*Presentation.back(x,clock-h.free,h.gap)) end
	return cf
end
-- What he presses, one after the other (what={"plan","air.spike"}): each once the blow before it has landed (or at its time).
-- dir: where the stick is held, seen from him: F to the other one, B away, R, L.
local L1={act="Attack",at=.35}
local L={act="Attack"}
local UP={L1,L,{act="Attack",dir="F"},{act="Pursuit",wait=.12}}                 -- two blows, then the route that sends him up, and up after him
local function then_(first,...) local out=table.clone(first);for _,x in {...} do table.insert(out,x) end;return out end
local PLANS={
	["air.string"]=then_(UP,L,L,L,L),["air.drive"]=then_(UP,L,{act="Attack",dir="F"}),["air.spike"]=then_(UP,L,{act="Attack",dir="B"}),
	["air.switch"]=then_(UP,L,{act="Attack",dir="R"},L),["air.slam"]=then_(UP,L,L,{act="Heavy"}),["air.finisher"]=then_(UP,{act="Heavy"}),["air.gate"]=then_(UP,{act="Heavy"}),["air.plain"]=then_(UP,L,L,{act="Heavy"}),["air.hurt"]=then_(UP,{act="Heavy"}),
	["jump.light"]={{act="Jump",at=.3},{act="Attack",wait=.16}},["jump.heavy"]={{act="Jump",at=.3},{act="Heavy",wait=.2}},
	heavy={{act="Heavy",at=.35}},launcher={L1,L,{act="Heavy"}},knee={L1,{act="Heavy"}},low={L1,L,{act="Attack",dir="B"}},side={L1,L,{act="Attack",dir="R"},L},
	grab={{act="Grab",at=.35},{act="Attack",wait=.3}},["grab.up"]={{act="Grab",at=.35},{act="Heavy",wait=.3}},
	-- his jutsu, one after the other, from where it is meant to be done; and a kunai
	["cast.1"]={{act="Technique1",at=.35}},["cast.2"]={{act="Technique2",at=.35}},["cast.3"]={{act="Technique3",at=.35}},["cast.4"]={{act="Technique4",at=.35}},["cast.5"]={{act="Technique5",at=.35}},
	-- (a hand he has charged, then the blow it goes into; the ball, from where he throws himself with it)
	charged={{act="Technique2",at=.35},{act="Attack",wait=.95}},rasengan={{act="Technique2",at=.35}},
	kunai={{act="Tool",at=.35}},["kunai.run"]={{act="Tool",at=.5,run=true}},
	dash={{act="Attack",at=.35}},run={{act="Attack",at=.4,run=true}},["run.heavy"]={{act="Heavy",at=.4,run=true}},
}
local plan,step,waited=what[1]=="plan" and PLANS[what[2]] or nil,1,nil
if what[1]=="plan" then
	assert(plan,"no plan named "..tostring(what[2]))
	-- (his finisher in the gate, the one he has left when he is hurt; air.plain: too late for a finisher, the kit's own slam)
	if what[2]=="air.gate" then a.awakenUntil=c.now+60 elseif what[2]=="air.hurt" then a.health=22;a.hum.Health=22 end
	-- (a dash is thrown from further, by who has the reach for it further still; a run from across the lane)
	local slot=tonumber(string.match(what[2],"^cast%.(%d)$"))
	local spec=(slot or what[2]=="charged" or what[2]=="rasengan") and Fighters[kit].Techniques[slot or 2]
	if spec then a.chakra=100;a.masteryAll=true end
	local d=if what[2]=="rasengan" then 9 elseif what[2]=="charged" then 7 elseif spec then math.clamp((spec.Range or 14)*.55,4.6,16) elseif what[2]=="kunai" then 14 elseif what[2]=="kunai.run" then 30 elseif what[2]=="dash" then (if kit=="Flashstep" or kit=="Leaf" then 11.5 elseif kit=="Sand" then 8 else 9) elseif string.sub(what[2],1,3)=="run" then 26 else nil
	if d then c:relocate(a,V.new(0,3,d/2));c:relocate(b,V.new(0,3,-d/2)) end
end
local rows,hits={},{}
local WAYS={L=V.new(-1,0,0),R=V.new(1,0,0),B=V.new(0,0,1),F=V.new(0,0,-1)}
local alone=what[1]=="dodge" or what[1]=="miss" or what[1]=="ai"          -- one blow of the string, thrown by itself
local gone,blocked=false,0
local start=c.now
-- (what={"ai",seed}: a real round, the computer on both sides, drawn; it ends with one of them)
local bots
if what[1]=="ai" then
	local AI,seed=H.load("Server/AI"),tonumber(what[2] or "1")
	c:relocate(a,V.new(0,3,20));c:relocate(b,V.new(0,3,-20))
	a.locked=true;b.locked=true      -- (as the game's match starts: Matches)
	bots={AI.new(c,a,seed*7),AI.new(c,b,seed*13+1)}
end
local press,pressed,health,last=.35,0,b.health,nil
for f=0,math.floor(seconds*60) do
	if what[2]=="air.plain" and what[1]=="plan" then a.lionUntil=0 end
	if plan then
		local now=plan[step]
		local away=(b.root.Position-a.root.Position)*V.new(1,0,1)
		local to=if away.Magnitude>.05 then away.Unit else a.root.CFrame.LookVector
		local stick={F=to,B=-to,R=V.new(-to.Z,0,to.X),L=V.new(to.Z,0,-to.X)}
		local run=now and now.run or (plan[step-1] and plan[step-1].run and #hits==0)
		a.sprinting=run==true;a.sprintHeld=run==true
		a.move=if run then to elseif now and now.dir and (step==1 or #hits>=step-1-(plan.free or 0)) then stick[now.dir] else V.zero
		if now then
			-- (what the steps before it had to land: a jump, a chase and a grab land nothing)
			local due=0
			for k=1,step-1 do if plan[k].act=="Attack" or plan[k].act=="Heavy" then due+=1 end end
			local ready=if now.at then clock>=now.at else #hits>=due
			if now.dir and ready then a.move=stick[now.dir] end
			if ready and now.wait then waited=waited or clock;ready=clock-waited>=now.wait end
			if ready then
				local serial=a.attackSerial or 0
				local ok=c:request(a,now.act,to)
				-- (some follow him up by themselves: nothing to press)
				if now.act=="Pursuit" and (a.state=="Pursuit" or a.airborne) then ok=true end
				if ok and (now.act~="Attack" and now.act~="Heavy" or (a.attackSerial or 0)~=serial or a.buffered) then step+=1;waited=nil end
			end
		end
	end
	if what[1]=="miss" and clock>=press-.1 then b.move=b.root.CFrame:VectorToWorldSpace(V.new(0,0,1)) end
	if what[1]=="guard" and f==8 then c:request(b,"Guard",b.root.CFrame.LookVector) end
	-- (his guard for the last blow of a string: as soon as he is let go)
	if what[1]=="late" and #hits>=(Fighters[kit].StringLength or 4)-1 and b.state~="Guarding" then c:request(b,"Guard",b.root.CFrame.LookVector) end
	if bots then
		if a.health<=0 or b.health<=0 then break end
		for _,bot in bots do bot:update(c.now) end
	end
	if alone and not bots and pressed==0 and clock>=press then
		pressed=1;a.combo=({Light1=0,Light2=1,Light4=2,Light5=3,Light3=(Fighters[kit].StringLength or 4)-1})[what[2] or "Light1"] or 0;a.stringUntil=c.now+2
		Brawler.start(c,a,what[2] or "Light1")
	end
	if what[1]=="dodge" and pressed==1 and not gone and a.attackName==what[2] and c.now-(a.attackStarted or c.now)>=Presentation.contactOf(what[2],kit)-.1 then
		gone=true;b.move=b.root.CFrame:VectorToWorldSpace(WAYS[what[3] or "L"]);c:request(b,"Dodge",b.root.CFrame.LookVector)
	end
	if not alone and not plan and clock>=press and pressed<blows then if c:request(a,"Attack",a.root.CFrame.LookVector) then pressed+=1 end;press+=.05 end
	-- (the harness steps the server by hundredths: as many as the frame's time asks for)
	clock+=1/60;local t1=c.now;while c.now-start<clock-.005 do H.step(c,.01);if c.now==t1 then break end;t1=c.now end
	if (b.guardImpact or 0)>blocked then health=b.health end      -- (what a guard lets through)
	if b.health<health-.01 then
		local grip=b.reaction=="Grabbed" and Presentation.STEP_STOP.hold
		freeze=clock+(grip or Presentation.STEP_STOP[Presentation.stepOf(a.attackName)] or .07);table.insert(hits,{frame=f,move=a.attackName,lost=health-b.health,after=c.now-(a.attackStarted or c.now),gap=(a.root.Position-b.root.Position).Magnitude});health=b.health
	end
	if (b.guardImpact or 0)>blocked then
		blocked=b.guardImpact;freeze=math.max(freeze,clock+Presentation.STOP.block);table.insert(hits,{frame=f,move=a.attackName,lost=0,blocked=true,after=c.now-(a.attackStarted or c.now),gap=(a.root.Position-b.root.Position).Magnitude})
	end
	local frame={a=nil,b=nil}
	Motion.tick(1/60)
	local shown={[a]=visual(a,b),[b]=visual(b,a)}
	local gap=(a.root.Position-b.root.Position)*V.new(1,0,1)
	if Presentation.incoming then
		for x,other in {[a]=b,[b]=a} do shown[x].incoming=Presentation.incoming(shown[other],{attackElapsed=shown[other].attackElapsed,blow=clocks[other].blow},gap.Magnitude) end
	end
	for name,x in {a=a,b=b} do
		local v=shown[x]
		local drawn=drawnRoot(x)
		v.late=drawn.Position.Y-x.root.Position.Y
		local mode=Motion.present(x.model,v,{attackElapsed=v.attackElapsed,reactionElapsed=v.reactionElapsed},1/60)
		local j={};for key,m in x.model.joints do j[key]=m.Transform end
		frame[name]={root=drawn,joints=j,mode=mode,state=x.state,move=x.attackName,reaction=x.reaction,seen=v}
	end
	table.insert(rows,frame)
end
return {kit=kit,foe=foe,frames=rows,hits=hits}
end
end
