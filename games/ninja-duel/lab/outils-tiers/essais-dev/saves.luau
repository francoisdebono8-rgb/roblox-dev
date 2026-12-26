-- Our saves and ProfileStore through the same accidents, on the same false store and the same false clock (26/12, DEV)
--   lune run lab/outils-tiers/essais-dev/saves.luau      (from games/ninja-duel)
local H=require("../../../tests/Harness")
local fs=require("@lune/fs");local luau=require("@lune/luau")
local now,queue,order=0,{},0
local function at(t,fn) order+=1;table.insert(queue,{t=t,n=order,fn=fn}) end
local function run(untilT) while true do local b;for i,q in queue do if q.t<=untilT and (not b or q.t<queue[b].t or (q.t==queue[b].t and q.n<queue[b].n)) then b=i end end;if not b then break end;local q=table.remove(queue,b);now=math.max(now,q.t);q.fn() end;now=untilT end
local servers={}
local function taskFor(s)
	local T={}
	local function go(co,...) if s.dead then return end;local r=table.pack(coroutine.resume(co,...));if not r[1] then print("  thread error: "..tostring(r[2])) end end
	function T.spawn(f,...) local co=if type(f)=="thread" then f else coroutine.create(f);go(co,...);return co end
	function T.defer(f,...) local a=table.pack(...);local co=if type(f)=="thread" then f else coroutine.create(f);at(now,function() go(co,table.unpack(a,1,a.n)) end);return co end
	function T.delay(t,f,...) local a=table.pack(...);at(now+t,function() if not s.dead then T.spawn(f,table.unpack(a,1,a.n)) end end) end
	function T.wait(t) local co=coroutine.running();local from=now;at(now+math.max(t or 0,1/60),function() go(co,now-from) end);return coroutine.yield() end
	function T.cancel() end
	return T
end
-- the shared store: what Roblox would keep, with its failures
local Store={data={},calls=0,down=false,ambiguous=0}
local function copy(t) if type(t)~="table" then return t end;local o={};for k,v in t do o[k]=copy(v) end;return o end
local function storeFor(s,T)
	local D={}
	function D:UpdateAsync(key,fn) Store.calls+=1;T.wait(.15);if Store.down then error("503: store down") end;local v=fn(copy(Store.data[key]),nil);if v==nil then return nil end;Store.data[key]=copy(v);if Store.ambiguous>0 then Store.ambiguous-=1;error("504: timeout, written all the same") end;return copy(v),{Version="1",GetUserIds=function() return {} end,GetMetadata=function() return {} end} end
	function D:GetAsync(key) Store.calls+=1;T.wait(.1);if Store.down then error("503: store down") end;return copy(Store.data[key]) end
	return D
end
local topics={}
local Pro=H.load("Server/Progression");local Repo=H.load("Server/ProfileRepository");local Schema=H.load("Server/ProfileSchema")
local src=fs.readFile("lab/outils-tiers/profilestore/ProfileStore.luau")
local nserver=0
local function server(kind)
	nserver+=1
	local s={dead=false,name="S"..nserver};s.task=taskFor(s);local T=s.task;local store=storeFor(s,T)
	if kind=="ours" then
		-- the policy of Server/Progression around the repository, with its own numbers
		s.repo=Repo.new({update=function(_,k,f) return store:UpdateAsync(k,f) end,read=function(_,k) return store:GetAsync(k) end},{owner=s.name,clock=function() return math.floor(1e9+now) end,sleep=T.wait})
		-- (since JOUEUR-004 it asks the one who holds him, and takes him at the last try: Progression.askFor, letGo)
		topics["ours_"..s.name]={{s=s,on=true,fn=function(m) local h=s.repo.handles[m.Data.id];if h and h.since<=m.Data.since then s.repo:close(h) end end}}
		function s.join(id,done)
			local since=math.floor(1e9+now)
			T.spawn(function()
				for _=0,Pro.LoadAgain do
					for a=1,Pro.LoadTries do
						local h,why,holder=s.repo:load(id,{since=since,steal=a==Pro.LoadTries})
						if h then done(h);return end
						if why~="Session locked" or a==Pro.LoadTries then break end
						if a==1 then for _,sub in topics["ours_"..tostring(holder)] or {} do at(now+.6,function() if not sub.s.dead then sub.s.task.spawn(sub.fn,{Data={id=id,since=since}}) end end) end end
						T.wait(Pro.LoadRetry)
					end
					T.wait(Pro.RetryStore)
				end
				done(nil)
			end)
		end
		function s.earn(h,n) s.repo:apply(h,h.data.sequence+1,"grantRyo",{amount=n,receipt="r"..h.data.sequence}) end
		function s.gold(h) return h.data.wallet and h.data.wallet.ryo or h.data.ryo end
		function s.leave(h) T.spawn(function() s.repo:close(h) end) end
		function s.good(h) return s.repo:ready(h) end
		T.spawn(function() while true do T.wait(10);s.repo:pulse() end end)
	else
		local beats={};local env
		local services={RunService={IsStudio=function() return false end,Heartbeat={Connect=function(_,f) table.insert(beats,f) end}},HttpService={GenerateGUID=function() return s.name.."-"..tostring(math.random(1,1e9)) end},
			DataStoreService={GetDataStore=function() return store end},MessagingService={PublishAsync=function(_,topic,data) for _,sub in topics[topic] or {} do at(now+.6,function() if not sub.s.dead and sub.on then sub.s.task.spawn(sub.fn,{Data=data}) end end) end end,SubscribeAsync=function(_,topic,fn) local sub={s=s,fn=fn,on=true};topics[topic]=topics[topic] or {};table.insert(topics[topic],sub);return {Disconnect=function() sub.on=false end} end}}
		env=setmetatable({task=T,os={clock=function() return now end,time=function() return math.floor(1e9+now) end},game={GetService=function(_,n) return services[n] end,PlaceId=1,JobId=s.name,BindToClose=function(_,f) s.closing=f end},script={Name="ProfileStore"},warn=function(m) s.warned=(s.warned or 0)+1;s.last=m end,print=function() end,
			Instance={new=function() return {SetExperimentalFeatures=function() end} end}},{__index=getfenv()})
		s.PS=luau.load(src,{debugName="ProfileStore",environment=env,injectGlobals=false})()
		s.store=s.PS.New("P",{ryo=0})
		local function beat() if s.dead then return end;for _,f in beats do f() end;at(now+.25,beat) end;at(now,beat)
		function s.join(id,done) T.spawn(function() done(s.store:StartSessionAsync(id,{})) end) end
		function s.earn(p,n) p.Data.ryo+=n end
		function s.gold(p) return p.Data.ryo end
		function s.leave(p) p:EndSession() end
		function s.good(p) return p:IsActive() end
	end
	return s
end
local function fresh() now=0;table.clear(queue);table.clear(topics);Store.data={};Store.calls=0;Store.down=false;Store.ambiguous=0 end
local function join(s,id,box) local t0=now;s.join(id,function(h) box.h=h;box.t=now-t0 end) end
for _,kind in {"ours","ProfileStore"} do
	print("== "..kind)
	-- 1 he changes server, properly
	fresh();local A,B=server(kind),server(kind);local a,b={},{}
	join(A,"u_1",a);run(5);A.earn(a.h,100);run(60);A.leave(a.h);run(61);join(B,"u_1",b);run(400)
	print(string.format("  changes server: back in %.1f s with %s",b.t or -1,b.h and tostring(B.gold(b.h)) or "nothing"))
	-- 2 the server dies under him (ten times, at different moments)
	local worst,sum,lost=0,0,0
	for k=1,10 do
		fresh();A,B=server(kind),server(kind);a,b={},{}
		join(A,"u_1",a);run(5)
		local crash=600+k*29;for t=6,crash do run(t);if A.good(a.h) then A.earn(a.h,1) end end
		local had=A.gold(a.h);A.dead=true
		run(crash+15);join(B,"u_1",b);run(crash+900)
		worst=math.max(worst,b.t or 999);sum+=(b.t or 999);lost+=had-(b.h and B.gold(b.h) or 0)
	end
	print(string.format("  the server dies: his profile is back after %.0f s (%.0f at worst); %.0f s of play lost",sum/10,worst,lost/10))
	-- 3 the old server still thinks he is there (his line dropped)
	fresh();A,B=server(kind),server(kind);a,b={},{}
	join(A,"u_1",a);run(5);A.earn(a.h,100);run(200);A.earn(a.h,7);join(B,"u_1",b);run(260);if A.good(a.h) then A.leave(a.h) end;run(900)
	print(string.format("  his line drops, the old server keeps him 60 s: back in %.1f s with %s of 107",b.t or -1,b.h and tostring(B.gold(b.h)) or "nothing"))
	-- 4 the store is down three minutes while he plays
	fresh();A=server(kind);a={};join(A,"u_1",a);run(5);A.earn(a.h,100);run(100);Store.down=true;run(150);A.earn(a.h,50);run(280);Store.down=false;run(1000);A.leave(a.h);run(1100)
	B=server(kind);b={};join(B,"u_1",b);run(1300);print(string.format("  store down 3 min: %s of 150 kept",b.h and tostring(B.gold(b.h)) or "nothing"))
	-- 5 a write that went through but answered an error
	fresh();A=server(kind);a={};join(A,"u_1",a);run(5);A.earn(a.h,100);Store.ambiguous=1;A.leave(a.h);run(100);B=server(kind);b={};join(B,"u_1",b);run(300)
	print(string.format("  written, answered an error: %s of 100",b.h and tostring(B.gold(b.h)) or "nothing"))
	-- 6 what is already in the store is not in its form
	fresh();A=server(kind)
	if kind=="ours" then Store.data["p_u_1"]={some="thing"} else local o=server("ours");local x={};join(o,"u_1",x);run(5);o.earn(x.h,4321);o.leave(x.h);run(20);Store.data["u_1"]=Store.data["p_u_1"] end
	local before=copy(Store.data);a={};join(A,"u_1",a);run(400)
	if kind=="ours" then print("  a record it does not know: "..(a.h and "loaded" or "refused").."; the record is "..(if Store.data["p_u_1"].some=="thing" then "untouched" else "CHANGED"))
	else print(string.format("  OUR record (4321 Ryo) read by it: %s, holds %s; the stored record is %s",a.h and "loaded" or "refused",a.h and tostring(A.gold(a.h)) or "-",if Store.data["u_1"].profile then "untouched" else "REPLACED by an empty one")) end
	-- 7 the calls of a full server in ten minutes
	fresh();A=server(kind);local all={};for i=1,12 do all[i]={};join(A,"u_"..i,all[i]) end;run(10);local c=Store.calls;run(610);print(string.format("  12 players, ten minutes: %d calls to the store (%.1f a minute)",Store.calls-c,(Store.calls-c)/10))
end
