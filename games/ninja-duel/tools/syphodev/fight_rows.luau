-- A string as the game shows it, frame by frame, without Studio: the server's own duel (tests/Harness), the button hammered,
-- and both bodies drawn by the client's pose engine (Client/VelmoraMotionEngine) with its freeze on each contact.
-- For looking at the blows on a real opponent, before and after a change (tools/blender/p9_film.py draws it).
--   lune run tools/syphodev/fight_rows.luau <kit> <out.json> [foe] [seconds] [blows]        (from games/ninja-duel)
--   (foe: a kit, or "-"; blows: how many before he lets go of the button)
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local args=require("@lune/process").args
local H=require("../../tests/Harness")
local V=H.V
local Motion=H.load("Client/VelmoraMotionEngine")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local kit,out,foe,seconds,blows=args[1],args[2],args[3],tonumber(args[4] or "2.4"),tonumber(args[5] or "99")
if not foe or foe=="-" then foe=if kit=="Leaf" then "Lion" else "Leaf" end
local STOP={Light1=.05,Light2=.075,Light4=.1,Light5=.1,Light3=.17,PalmThrust=.17}      -- Presentation.STEP_STOP
H.clearWalls()
local c,a,b=H.duel(kit,foe)
c:relocate(a,V.new(0,3,2.6));c:relocate(b,V.new(0,3,-2.6))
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
	if x.attackName~=k.name or (x.attackSerial or 0)~=k.serial then k.name=x.attackName;k.serial=x.attackSerial or 0;k.at=clock-math.clamp(c.now-(x.attackStarted or c.now),0,.12) end
	if x.reaction~=k.reaction or (x.reaction and (x.impactSerial or 0)~=k.impact) then k.reaction=x.reaction;k.hit=clock end
	k.impact=x.impactSerial or 0
	local v={id=x.id,fighterId=x.fighterId,clips=x.clips,health=x.health,maxHealth=x.def.Health,state=x.state,airborne=x.airborne,reaction=x.reaction,attackName=x.attackName,
		attackSerial=x.attackSerial or 0,attackVariant=x.attackVariant,whiffed=if x.state=="Recovery" and x.attackWhiffed then true else nil,impactSerial=x.impactSerial or 0,
		impactHeavy=x.impactHeavy,impactStyle=x.impactStyle,hitFrom=x.hitFrom,hitAngle=x.hitAngle,hitStrength=x.hitStrength or 0,hitZone=x.hitZone,hitKind=x.hitKind,hitTwist=x.hitTwist,
		groundPose=x.groundPose,groundSide=x.groundSide,velocity=x.root.AssemblyLinearVelocity,speed=V.new(x.root.AssemblyLinearVelocity.X,0,x.root.AssemblyLinearVelocity.Z).Magnitude,
		position=x.root.Position,lookAt=other.root.Position,guardImpact=math.max(0,(x.guardImpact or 0)-c.now),turn=x.turnRate or 0,events={},combo=x.combo}
	v.reactionFor=if x.reaction=="HitStun" then x.reactionUntil-(x.reactionStartedAt or x.reactionUntil) else nil
	v.attackElapsed=if x.attackName then math.max(0,at-(k.at or at)) else 0
	if held and x==struck and x.reaction then k.taken=math.clamp(clock-(k.hit or clock),0,.06) end      -- Presentation.SNAP
	v.reactionElapsed=if not x.reaction then 0 elseif held and x==struck then k.taken else math.max(0,at-(k.hit or at))
	return v
end
local function row(cf) local t={cf:GetComponents()};for i,x in t do t[i]=math.round(x*1e4)/1e4 end;return t end
local rows,hits={},{}
local start=c.now
local press,pressed,health,last=.35,0,b.health,nil
for f=0,math.floor(seconds*60) do
	if clock>=press and pressed<blows then if c:request(a,"Attack",a.root.CFrame.LookVector) then pressed+=1 end;press+=.05 end
	-- (the harness steps the server by hundredths: as many as the frame's time asks for)
	clock+=1/60;local t1=c.now;while c.now-start<clock-.005 do H.step(c,.01);if c.now==t1 then break end;t1=c.now end
	if b.health<health-.01 then
		freeze=clock+(STOP[a.attackName or ""] or .07);table.insert(hits,{frame=f,move=a.attackName,lost=health-b.health,after=c.now-(a.attackStarted or c.now),gap=(a.root.Position-b.root.Position).Magnitude});health=b.health
	end
	local frame={a=nil,b=nil}
	Motion.tick(1/60)
	for name,x in {a=a,b=b} do
		local v=visual(x,if x==a then b else a)
		local mode=Motion.present(x.model,v,{attackElapsed=v.attackElapsed,reactionElapsed=v.reactionElapsed},1/60)
		local j={};for key,m in x.model.joints do j[key]=row(m.Transform) end
		frame[name]={root=row(x.root.CFrame),joints=j,mode=mode,state=x.state,move=x.attackName,reaction=x.reaction}
	end
	table.insert(rows,frame)
end
fs.writeFile(out,serde.encode("json",{kit=kit,foe=foe,fps=60,frames=rows,hits=hits}))
local s=kit..": "
for _,h in hits do s..=string.format("%s at %.2f s (%.3f after it left), %.2f studs apart  ",h.move or "?",h.frame/60,h.after,h.gap) end
print(s)
