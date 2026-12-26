-- (26/12, NET-002) What a duel sends its players, only as it changes (Shared/Wire). The client must hold, packet after packet,
-- the very snapshot the server took: whole matches of real duels go through both ends here, the engine's remote in between.
local H=require("./Harness")
local clock=2000
H.workspace.GetServerTimeNow=function() return clock end
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function(fn,...) if type(fn)=="function" then fn(...) end end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class) local x=baseNew(class);if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end;return x end}
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Wire=H.load("Shared/Wire")
local Matches=H.load("Server/Matches")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end

-- What the engine's remote does to a table: only lists without holes and tables of text keys come out whole
local function through(v,path)
	if type(v)~="table" then assert(type(v)~="function",path.." is a function");return v end
	local n,texts,ranks=#v,0,0
	for k in v do if type(k)=="number" then ranks+=1 else assert(type(k)=="string",path..": a key that is a "..type(k));texts+=1 end end
	assert(texts==0 or ranks==0,path..": a list and a table in one");assert(ranks==n,path..": a list with holes")
	local out={};for k,x in v do out[k]=through(x,path.."."..tostring(k)) end;return out
end
local function vlq(n) local k=1;while n>=128 do n=n//128;k+=1 end;return k end
local V3=typeof(H.V.new(0,0,0))
local function weigh(x,key)
	local t=type(x)
	if t=="nil" then return 1 elseif t=="boolean" then return 2 elseif t=="number" then return 9 elseif t=="string" then return (if key then 0 else 1)+vlq(#x)+#x end
	if typeof(x)==V3 and x.X then return 13 end
	if t~="table" then return 13 end
	if x.X and x.Y and x.Z and not x.human then return 13 end
	local n=0;for _ in x do n+=1 end;local z=1+vlq(n)
	if n==#x then for _,v in x do z+=weigh(v) end else for k,v in x do z+=weigh(tostring(k),true)+weigh(v) end end
	return z
end
-- the first place where two snapshots differ
local function differ(a,b,path)
	if type(a)~=type(b) then return path..": "..tostring(a).." / "..tostring(b) end
	if type(a)=="number" then return if a==b or math.abs(a-b)<=Wire.NEAR*2 or a~=a and b~=b then nil else string.format("%s: %.6f / %.6f",path,a,b) end
	if type(a)~="table" or a.X and a.Y then return if a==b then nil else path..": "..tostring(a).." / "..tostring(b) end
	for k,v in a do local d=differ(v,b[k],path.."."..tostring(k));if d then return d end end
	for k in b do if a[k]==nil then return path.."."..tostring(k).." is still there" end end
	return nil
end

test("(pure) a snapshot, then what changes: set, inside, gone, a list, a time that runs",function()
	local s,c=Wire.line(),Wire.line()
	local function go(data) local packet=through(Wire.pack(s,data),"packet");local out,lost=Wire.open(c,packet);assert(not lost);assert(not differ(data,out,"")," lost on the way: "..tostring(differ(data,out,"")));return packet end
	local function snap(t,more) local d={phase="Duel",serverNow=t,human={health=100,name="A",left=math.max(0,3-t),since=t,at=H.V.new(t,0,0),tech={{id="x",left=math.max(0,2-t)},{id="y",left=0}},cue=""},bot={health=90}};for k,v in more or {} do d[k]=v end;return d end
	local first=go(snap(0));assert(first.f and first.n==1,"the first is not whole")
	go(snap(.1));go(snap(.2))
	-- by now the clock is known: nothing but it and what really moves
	local small=go(snap(.3))
	assert(small.d.s.serverNow and small.d.c.human.s.at and small.d.c.human.s.left==nil and small.d.c.human.s.since==nil and small.d.c.human.c==nil and small.d.c.bot==nil,"times that run are said again")
	go(snap(2.5));go(snap(3.4));go(snap(3.5))        -- down to nothing, and no further
	local x=snap(3.6);x.human.cue="GO";x.human.tech[2].left=5;x.bot=nil;x.bot={health=80,reaction="HitStun"};go(x)
	local y=snap(3.7);y.human.tech={{id="x",left=0}};y.human.name=nil;go(y)
	go(snap(3.8,{impacts={{serial=1,style="light"}}}));go(snap(3.9,{impacts={{serial=2,style="heavy",at=H.V.new(1,2,3)}}}));go(snap(4,{impacts={}}))
	-- the same instant twice (the screen stopped)
	local held=go(snap(4,{impacts={}}));assert(held.d==nil,"nothing has changed, and something is said")
	-- what is not a duel goes as it is, and changes nothing to it
	local other=Wire.open(c,through(Wire.pack(s,{phase="Selection",epoch=4}),"r"));assert(other.phase=="Selection")
	go(snap(4.1))
	-- another duel: another clock
	assert(go(snap(.5)).f,"two duels on one clock")
end)

test("(pure) a packet that never came: the whole is asked for, once a second at most, then all is well",function()
	local fired,asked={}, {}
	local listeners={}
	local remote={FireClient=function(_,_,p) table.insert(fired,through(p,"p")) end,FireServer=function(_,p) table.insert(asked,p) end,OnClientEvent={Connect=function(_,fn) table.insert(listeners,fn) end}}
	local wire=Wire.server(remote);local player={}
	local got,also={}, {}
	Wire.on(remote,function(d) table.insert(got,d);d.mine=true end)
	local second=Wire.on(remote,function(d) table.insert(also,d) end)
	assert(#listeners==1,"two lines for one remote")
	local function send(t,health) wire:FireClient(player,{phase="Duel",serverNow=t,human={health=health},bot={health=1}}) end
	local function deliver() local l=fired;fired={};for _,p in l do for _,fn in listeners do fn(p) end end end
	send(0,100);deliver();send(.1,90);deliver()
	assert(#got==2 and got[2].human.health==90 and also[2].mine==nil and also[2].human~=got[2].human,"the listeners share what they are given")
	send(.2,80);table.clear(fired)
	send(.3,70);deliver();send(.4,60);deliver()
	assert(#got==2 and #asked==1 and asked[1].action==Wire.ASK,"not asked for, or asked for at every packet")
	assert(wire:request(player,asked[1],10)==true and wire:request(player,{action="Attack"},10)==false and wire:request(player,"?",10)==false,"whose request")
	send(.5,50);deliver();assert(#got==3 and got[3].human.health==50,"still lost")
	-- asked for again and again: heard once a second
	wire:request(player,asked[1],10.2);send(.6,40);assert(fired[1].d,"the whole at every request")
	second:Disconnect();deliver();assert(#also==3 and #got==4,"still listening")
end)

test("whole matches, through both ends: the client holds what the server took, for a tenth of the weight",function()
	local s,c=Wire.line(),Wire.line()
	local n,before,after,most=0,0,0,0
	local what=nil
	local remote={FireClient=function(_,_,data)
		local packet=through(Wire.pack(s,data),"packet")
		local out,lost=Wire.open(c,packet)
		assert(not lost and out,"a packet is missing")
		local d=differ(through(data,"data"),out,"")
		assert(not d,string.format("snapshot %d of %s: %s",n,tostring(what),tostring(d)))
		if data.phase=="Duel" and data.human and not packet.f then n+=1;local w=weigh(packet);before+=weigh(data);after+=w;most=math.max(most,w) end
	end}
	local m=Matches.new(remote);m.tournament.rng={NextNumber=function() return .5 end}
	local player={UserId=1,Name="P1",DisplayName="P1",Parent=H.Players}
	m:selection(player)
	local se=m.sessions[player]
	local function send(action,extra) se.bucket.tokens=100;se.lastLifecycle=-10;local p={action=action,epoch=se.epoch};for k,v in extra or {} do p[k]=v end;m:request(player,p) end
	local function step(t) for _=1,math.ceil(t*60) do clock+=1/60;m:update(1/60,clock);runTimers() end end
	what="a cup"
	send("CupStart",{player="Leaf"})
	-- every match of the first round: the player's (the computer strikes him), then those he watches, two computers at it
	local bracket=se.cup
	for _=1,7 do
		send("CupFight");step(9)
		if se.spectate or se.autopilot then step(6) end
		if se.finish and se.human then for _=1,2 do se.finish(se.human,se.bot);step(3.4) end end
		send("CupBracket")
		if se.phase~="Bracket" then break end
	end
	assert(bracket and n>600,n.." snapshots only")
	print(string.format("  %d snapshots: %.0f bytes each before, %.0f now (%.0f at most): %.0f KB/s, then %.1f",n,before/n,after/n,most,before/n*30/1024,after/n*30/1024))
	assert(after<before*.12,string.format("%.0f bytes a snapshot against %.0f",after/n,before/n))
end)
print(string.format("NinjaDuel the duel's line (26/12): %d PASS",passed))
