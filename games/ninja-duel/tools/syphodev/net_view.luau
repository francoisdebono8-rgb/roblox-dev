-- lune run tools/syphodev/net_view.luau KIT PLAN [images a second] [seconds one way] [me|foe] [more]   (without a plan: their list)
--   or: all [kit,kit|-] [before], every blow of every plan
-- A simulated fight, sent as the server sends it, its two bodies placed as the client places them (Presentation.impacts and
-- smoothStep). For each blow: how far the striker is drawn from the struck one on the image it is heard, against how far the
-- server had them, and how long before he is seen there. `me`: the player strikes (his presses not guessed); `foe`: the
-- other one does.
local process=require("@lune/process")
local H=require("../../tests/Harness")
local V=H.V
local Presentation=H.load("Client/Presentation")
local Feedback=H.load("Client/VelmoraHitFeedback")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local run=require("./drawn_fight")(H)
local M={}
function M.server(kit,plan,seconds)
	local log={};local step=H.step;local seen=0
	H.step=function(c,dt)
		step(c,dt)
		local a,b=c.actors.PlayerFighter or c.actors[1],nil
		local list={};for _,x in c.actors do table.insert(list,x) end
		local me,him
		for _,x in c.actors do if x.fighterId==kit and not me then me=x elseif not him then him=x end end
		local function row(x) return {id=x.id,fighterId=x.fighterId,position=x.root.Position,cf=x.root.CFrame,velocity=x.root.AssemblyLinearVelocity,lookVector=x.root.CFrame.LookVector,turn=x.turnRate or 0,airborne=x.airborne,attackName=x.attackName,
			attackSerial=x.attackSerial or 0,move=x.move,sprinting=x.sprinting==true,state=x.state,reaction=x.reaction,warpSerial=x.warpSerial or 0,health=x.health,maxHealth=x.def.Health,groundPose=x.groundPose,wall=nil,speed=V.new(x.root.AssemblyLinearVelocity.X,0,x.root.AssemblyLinearVelocity.Z).Magnitude} end
		local new={}
		for _,i in c.impacts or {} do if i.serial>seen then seen=i.serial;table.insert(new,table.clone(i)) end end
		table.insert(log,{t=c.now,human=row(me),bot=row(him),impacts=new})
	end
	local ok,out=pcall(run,kit,nil,seconds or 3.2,99,if plan=="string" then nil else {"plan",plan})
	H.step=step
	assert(ok,out)
	return log
end
local HEARD={light=true,air=true,finisher=true,launcher=true,slam=true,palm=true,block=true,jutsu=true,chidori=true}
function M.client(log,fps,lag,opts)
	opts=opts or {}
	local env=getfenv(Presentation.smoothStep)
	local T=0
	local W=H.workspace
	local old={os=rawget(env,"os"),now=W.GetServerTimeNow,ray=W.Raycast,impact=Feedback.impact}
	env.os=setmetatable({clock=function() return T end},{__index=os})
	W.GetServerTimeNow=function() return T end;W.Raycast=function(_,from,way) return if from.Y>0 and from.Y+way.Y<=0 then {Position=V.new(from.X,0,from.Z)} else nil end      -- (a floor)
	local none=function() end
	local function body()
		local kept={Name="HumanoidRootPart",CFrame=H.C.new(0,3,0)}
		local root=setmetatable({},{__index=function(_,k) return if k=="Position" then kept.CFrame.Position else kept[k] end,__newindex=function(_,k,v) kept[k]=v end})
		return {root=root,FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end,GetPivot=function() return root.CFrame end,PivotTo=function(_,cf) root.CFrame=cf end}
	end
	local me,him=body(),body()
	local folder={FindFirstChild=function(_,n) return if n==(if opts.foe then log[1].human.id else log[1].bot.id) then him else nil end}
	me.Parent=folder
	local was=H.localPlayer.Character;H.localPlayer.Character=me
	local out,events={},{}
	local ok,err=pcall(function()
		local P=Presentation.new()
		P.fx={update=none,impact=none,sync=none,jumpSound=none,getUpSound=none,reset=none};P.bodies={update=none,reset=none};P.inputDir=V.zero
		local now
		Feedback.impact=function(style,pos,impact) if HEARD[style] then table.insert(events,{t=T,style=style,name=impact and impact.name,server=now}) end end
		-- the packets: every SnapshotInterval, and at once for a contact
		local packets,nextAt,lastUrgent,pending={},log[1].t,-1,{}
		for _,r in log do
			for _,i in r.impacts do table.insert(pending,i) end
			if r.t>=nextAt or (#pending>0 and r.t>=lastUrgent+.03) then
				if #pending>0 then lastUrgent=r.t end
				nextAt=r.t+Config.SnapshotInterval
				local serial=0;for _,i in pending do serial=math.max(serial,i.serial) end
				local mine,theirs=table.clone(r.human),table.clone(r.bot)
				if opts.foe then mine,theirs=theirs,mine end
				table.insert(packets,{at=r.t+lag,row=r,data={phase="Duel",epoch=1,serverNow=r.t,human=mine,bot=theirs,impacts=pending,impactSerial=if #pending>0 then serial else (packets[#packets] and packets[#packets].data.impactSerial or 0)}})
				pending={}
			end
		end
		local data,k=nil,1
		local t0,t1=log[1].t+.05,log[#log].t
		me.root.CFrame=if opts.foe then log[1].bot.cf else log[1].human.cf;him.root.CFrame=if opts.foe then log[1].human.cf else log[1].bot.cf
		for f=1,math.floor((t1-t0)*fps) do
			T=t0+f/fps
			while packets[k] and packets[k].at<=T do now=packets[k].row;data=packets[k].data;P:impacts(data,nil);k+=1 end
			if data then
				-- (his stick, as he holds it)
				P.inputDir=data.human.move or V.zero;P.inputSprint=data.human.sprinting
				P:smoothStep(data,1/fps)
				-- (a: who strikes, b: who is struck)
				local x,y=me.root.CFrame.Position,him.root.CFrame.Position
				if opts.foe then x,y=y,x end
				table.insert(out,{t=T,a=x,b=y})
				for _,e in events do if not e.seen then e.seen=out[#out];e.index=#out end end
			end
		end
	end)
	env.os=old.os;W.GetServerTimeNow=old.now;W.Raycast=old.ray;Feedback.impact=old.impact;H.localPlayer.Character=was
	assert(ok,err)
	return out,events
end
local PLANS={"string","heavy","launcher","knee","low","side","dash","run","run.heavy","jump.light","jump.heavy","air.string","air.drive","air.spike","air.switch","air.slam","air.finisher","air.plain"}
local KITS={"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
-- {name, how far the server had them, how far they are drawn, seconds before he is seen there}
function M.blows(log,fps,lag,opts)
	local out,events=M.client(log,fps,lag,opts)
	local list={}
	for _,e in events do
		if not e.seen then continue end
		local s=e.server
		local d0,d1=(s.human.position-s.bot.position).Magnitude,(e.seen.a-e.seen.b).Magnitude
		local after=nil
		for i=e.index,math.min(#out,e.index+15) do if (out[i].a-out[i].b).Magnitude-d0<.6 then after=out[i].t-e.seen.t;break end end
		table.insert(list,{name=e.name or e.style,style=e.style,server=d0,drawn=d1,after=after or .25,index=e.index,t=e.t})
	end
	return list,out
end
M.PLANS,M.KITS,M.Presentation=PLANS,KITS,Presentation
local A=process.args
if A[1]=="all" then
	-- net_view.luau all [kit,kit|-] [before]: every blow of every plan, from both sides, near and far (before: without Presentation:arrive)
	local only=A[2] and A[2]~="-" and string.split(A[2],",") or KITS
	if A[3]=="before" then Presentation.ARRIVE.late=1e9 end
	local by,n,late,sum,worst={},0,0,0,nil
	for _,kit in only do for _,plan in PLANS do
		local log=M.server(kit,plan)
		for _,who in {"me","foe"} do for _,far in {{60,.03},{60,.08},{30,.05}} do
			for _,b in M.blows(log,far[1],far[2],{foe=who=="foe"}) do
				local off=b.drawn-b.server
				n+=1;if off>1.2 then late+=1;sum+=b.after end
				local k=b.name;local e=by[k] or {n=0,late=0,max=-1e9};by[k]=e;e.n+=1;if off>1.2 then e.late+=1 end
				if off>e.max then e.max=off;e.of=string.format("%s %s, %s, %d images, %.0f ms: %.1f and %.1f",kit,plan,who,far[1],far[2]*1000,b.server,b.drawn) end
			end
		end end
	end end
	print(string.format("%d blows, %d heard with him still more than 1.2 studs short of it (%.0f ms before he is there)",n,late,if late>0 then sum/late*1000 else 0))
	local names={};for k in by do table.insert(names,k) end;table.sort(names,function(x,y) return by[x].max>by[y].max end)
	for i=1,math.min(#names,16) do local e=by[names[i]];print(string.format("  %-14s %3d of %3d, at most %.1f  (%s)",names[i],e.late,e.n,e.max,e.of)) end
elseif A[1] and not table.find(PLANS,A[2] or "") then
	print("kits: "..table.concat(KITS," ").."\nplans: "..table.concat(PLANS," "))
elseif A[1] then
	local log=M.server(A[1],A[2] or "string")
	local list,out=M.blows(log,tonumber(A[3] or "60"),tonumber(A[4] or ".05"),{foe=A[5]=="foe"})
	for _,b in list do
		print(string.format("%-10s %-14s t=%.3f  server %.1f  drawn %.1f  there after %.0f ms",b.style,b.name,b.t,b.server,b.drawn,b.after*1000))
		if A[6] then for i=math.max(1,b.index-5),math.min(#out,b.index+8) do local o=out[i];print(string.format("      %.3f a(%.1f %.1f %.1f) b(%.1f %.1f %.1f) d %.1f",o.t,o.a.X,o.a.Y,o.a.Z,o.b.X,o.b.Y,o.b.Z,(o.a-o.b).Magnitude)) end end
	end
end
return M
