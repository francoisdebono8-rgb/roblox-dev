-- (DEV 26/12) ONE JUTSU LEFT (Server/LastJutsu), on the real fight, the real passage from one round to the next and the
-- real computer: when it comes, what stays and what is closed, one technique once, picked while the round is announced,
-- everything given back after it. How it looks and feels is a Studio check, and François's.
local H=require("./Harness")
local V=H.V
local M=H.load("Server/Matches")
local L=H.load("Server/LastJutsu")
local AI=H.load("Server/AI")
local Config=H.load("Shared/Config")
local SkillBuilds=H.load("Server/SkillBuilds")
local passed=0
local function test(name,fn) H.clearWalls();local ok,err=pcall(fn);H.clearWalls();assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local KITS={"Leaf","Lion","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function step(c,t) for _=1,math.ceil(t/.01) do H.step(c,.01) end end
-- the round that begins, at these wins
local function begin(first,second,mine,his,extra)
	local c,a,b,s=H.duel(first,second)
	s.combat=c;s.epoch=1;s.round=1;s.roundsToWin=2;s.origin=V.zero;s.wins={[a.id]=mine,[b.id]=his}
	for k,v in extra or {} do s[k]=v end
	a.playerInput=true
	M.resetRound({},s)
	return c,a,b,s
end
local function ready(c,a,s) step(c,math.max(0,(s.introUntil or 0)-c.now)+.02);a.chakra=999 end
local function techs(a) local n={};for i,t in a.def.Techniques do n[i]=t end;return n end

test("off, a duel's third round is what it always was",function()
	assert(Config.LastJutsu.Enabled==false,"it is on in the game")
	local c,a,_,s=begin("Lion","Leaf",1,1)
	assert(s.lastJutsu==nil and a.last==nil and next(a.cooldowns)==nil and math.abs(s.introUntil-c.now-1.8)<1e-6)
end)
Config.LastJutsu.Enabled=true
test("it comes at one round each, for a real duel only",function()
	for _,w in {{0,0},{1,0},{0,1}} do local _,a,_,s=begin("Lion","Leaf",w[1],w[2]);assert(not s.lastJutsu and a.last==nil,w[1].."-"..w[2]) end
	for what,extra in {training={tutorial={}},["the first fight"]={firstFight=true},["the forest"]={bare=true},["a film"]={scripted=true},["one round"]={roundsToWin=1}} do
		local _,a,_,s=begin("Lion","Leaf",1,1,extra);assert(not s.lastJutsu and a.last==nil,what)
	end
	local c,a,b,s=begin("Lion","Leaf",1,1)
	assert(s.lastJutsu and a.last and b.last and s.introUntil-c.now>3,"it does not come")
end)
test("each keeps the dearest he knows; what he has not learned is not one of them",function()
	for _,k in KITS do
		local _,a=begin(k,"Leaf",1,1)
		local all=techs(a)
		for _,t in all do assert((t.Cost or 0)<=(all[a.last.slot].Cost or 0),k..": "..t.Id.." is dearer") end
	end
	local c,a=H.duel("Lion","Leaf")
	a.def=table.clone(a.def);a.def.Techniques=table.clone(a.def.Techniques)
	local best=L.best(a)
	a.def.Techniques[best]=table.clone(a.def.Techniques[best]);a.def.Techniques[best].Locked=true
	assert(L.best(a)~=best and not table.find(L.slots(a),best))
	for i,t in a.def.Techniques do a.def.Techniques[i]=table.clone(t);a.def.Techniques[i].Locked=true end
	assert(L.best(a)==nil,"he knows none");assert(c)
end)
test("his key picks it while the round is announced, and only then",function()
	local c,a,_,s=begin("Lion","Leaf",1,1)
	local first=a.last.slot
	local other=if first==1 then 2 else 1
	assert(c:request(a,"Technique"..other)==false and a.last.slot==other and a.last.picked,"it is not picked")
	assert(c:request(a,"Technique"..first)==false and a.last.slot==first,"he cannot change his mind")
	assert(c:request(a,"Technique9")==false and c:request(a,"Attack")==false and a.last.slot==first)
	c:request(a,"Technique"..other);ready(c,a,s)
	c:request(a,"Technique"..first);assert(a.last.slot==other,"picked again in the middle of the round")
end)
test("one technique, once: the others, the seals, the ultimate and the awakening are closed, and it is said to him",function()
	local c,a,b,s=begin("Mirage","Leaf",1,1)
	c:request(a,"Technique1");ready(c,a,s)
	a.ultimate=100;a.health=a.def.Health*.1
	c:relocate(a,V.new(0,3,8));c:relocate(b,V.new(0,3,-8));a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
	for _,action in {"Technique2","Technique3","Technique4","Seal1","Seals","Ultimate","Awaken"} do
		a.cue="";local ok,why=c:request(a,action,b.root.Position)
		assert(ok==false and why=="Closed" and a.cue==L.WORDS.Closed,action..": "..tostring(ok).." "..tostring(why).." « "..tostring(a.cue).." »")
	end
	assert(not a.awakened)
	local before=a.chakra
	local ok,why=c:request(a,"Technique1",b.root.Position);assert(ok~=false,"his own is refused: "..tostring(why))
	assert(a.last.used and a.chakra<before)
	step(c,3)
	a.chakra=999;ok,why=c:request(a,"Technique1",b.root.Position)
	assert(ok==false and why=="Spent" and a.cue==L.WORDS.Spent,"twice: "..tostring(ok).." "..tostring(why))
end)
test("what a ninja does with his body stays: blows, guard, dodge, substitution, tool",function()
	local c,a,b,s=begin("Lion","Leaf",1,1);ready(c,a,s)
	for _,action in {"Attack","Guard","GuardOff","Dodge","Tool","Heavy"} do
		c:relocate(a,V.new(0,3,3));c:relocate(b,V.new(0,3,-3));step(c,1.2)
		local ok,why=c:request(a,action,b.root.Position);assert(ok~=false,action..": "..tostring(why))
	end
	step(c,2);local n=a.subCharges
	b.move=V.zero;a.reaction="HitStun";a.reactionStartedAt=c.now;a.state="Stunned";a.untilTime=c.now+.4
	assert(c:request(a,"Substitute")~=false and a.subCharges==n-1,"no substitution")
end)
test("broken off, it is spent all the same",function()
	-- (any technique that takes time to come)
	local kit,slow=nil,nil
	for _,k in KITS do for i,t in H.fighters[k].Techniques do if not slow and (t.Channel or 0)>.25 and not t.Mobile and not t.Requires then kit,slow=k,i end end end
	local c,a,b,s=begin(kit,"Leaf",1,1)
	c:request(a,"Technique"..slow);ready(c,a,s)
	c:relocate(a,V.new(0,3,8));c:relocate(b,V.new(0,3,-8))
	assert(c:request(a,"Technique"..slow,b.root.Position)~=false);step(c,.05)
	a.pending=nil;c:setState(a,"Neutral",0);step(c,.5);a.chakra=999
	local ok,why=c:request(a,"Technique"..slow,b.root.Position);assert(ok==false and why=="Spent",tostring(why))
end)
test("he is told: which he keeps, what is closed, what is spent; nothing of the seals' page",function()
	local c,a,b,s=begin("Mirage","Leaf",1,1)
	local m=setmetatable({},{__index=M})
	local v=m:view(s,s,a,b)
	assert(v.lastJutsu==true and v.human.last.slot==a.last.slot and not v.human.last.used and v.human.sealReady==nil and v.human.awakenReady==false)
	for i,t in v.human.techniques do assert((t.closed==true)==(i~=a.last.slot) and t.remaining==0,i.." says "..tostring(t.closed).." "..t.remaining) end
	ready(c,a,s);c:relocate(a,V.new(0,3,8));c:relocate(b,V.new(0,3,-8));c:request(a,"Technique"..a.last.slot,b.root.Position)
	if a.last.used then v=m:view(s,s,a,b);assert(v.human.last.used and v.human.techniques[a.last.slot].closed and v.human.techniques[a.last.slot].remaining==0) end
end)
test("the computer plays it with every kit: a round that ends, one technique at most",function()
	local most,sum,n=0,0,0
	for i,k in KITS do
		local c,a,b,s=begin(k,KITS[i%#KITS+1],1,1)
		a.playerInput=nil
		local cast={[a]=0,[b]=0}
		local own=c.effect
		local one,two=AI.new(c,a,i*7,"normal"):withStrategy(),AI.new(c,b,i*13,"normal"):withStrategy()
		a.locked=true;b.locked=true
		local was={[a]=a.castStarted,[b]=b.castStarted}
		s.phase="Duel";s.finish=function(w) s.phase="Over";s.won=w end
		local t=0
		while s.phase=="Duel" and t<150 do
			one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02
			for _,x in {a,b} do if x.castStarted~=was[x] then was[x]=x.castStarted;cast[x]+=1 end end
		end
		assert(s.phase~="Duel",k..": it does not end")
		assert(cast[a]<=1 and cast[b]<=1,k..": "..cast[a].." and "..cast[b].." techniques")
		most=math.max(most,t);sum+=t;n+=1;assert(own~=nil)
	end
	print(string.format("     (computer against computer: %.0f s on average, %.0f at most)",sum/n,most))
end)
-- (F6's panel, in the work places: the round itself, without the two before it)
test("the test panel goes straight to it",function()
	local Tools=H.load("Server/DevTools")
	local c,a,b,s=H.duel("Lion","Leaf")
	s.combat=c;s.epoch=1;s.round=1;s.roundsToWin=2;s.origin=V.zero;s.wins={[a.id]=0,[b.id]=0};s.human,s.bot=a,b
	Config.LastJutsu.Enabled=false
	local flags,shown={},0
	H.workspace.SetAttribute=function(_,k,v) flags[k]=v end;H.workspace.GetAttribute=function(_,k) return flags[k] end
	local m={sessions={me=s},snapshot=function() shown+=1 end,nextRound=function(_,_,q) M.resetRound({},q) end}
	local t=Tools.new(m)
	local r=t:run("me","lastjutsu");assert(r.ok and flags.NinjaLastJutsu==true and s.round==3 and shown==1,tostring(r.error))
	-- (in Studio only: elsewhere the attribute turns nothing on)
	assert((s.lastJutsu==true)==L.on())
	s.tutorial={};assert(not t:run("me","lastjutsu").ok)
	Config.LastJutsu.Enabled=true
end)
test("after it, everything is given back",function()
	local c,a,b,s=begin("Lion","Leaf",1,1);ready(c,a,s)
	s.wins={[a.id]=0,[b.id]=0};M.resetRound({},s)
	assert(not s.lastJutsu and a.last==nil and b.last==nil and next(a.cooldowns)==nil and math.abs(s.introUntil-c.now-1.8)<1e-6)
	a.ultimate=100;assert(H.load("Server/Ultimates").ready(a))
end)
Config.LastJutsu.Enabled=false
print("NinjaDuel one jutsu left: "..passed.." PASS")
assert(SkillBuilds)
