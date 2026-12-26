-- (18/12, DEC-056, JOUEUR-004) The audit of 17/12 (docs/archive/audits/
-- 2026-12-18-17ccddbe/Ninja_Duel_Audit_2026-12-17.md, its annex): every case it
-- reproduced, now held. A store that does not answer on a live server; a gain
-- during a save in flight; a player who leaves while his profile writes or
-- loads; a ranked result with one side busy; the creation not taken; a rogue's
-- purse shown but not credited; the guard carried into the next round; the
-- week's exam closed before it was written; the roster's kits lost on Ready;
-- the quest of 5 jutsu at 1/5. Simulated stores and players only.
local H=require("./Harness")
local old=H.envBase.game.GetService
H.envBase.game.GetService=function(g,k) if k=="HttpService" then return {GenerateGUID=function() return "srv" end} end return old(g,k) end
local delayed={}
H.envBase.task={delay=function(t,fn,...) table.insert(delayed,{t=t,fn=fn,args=table.pack(...)}) end,spawn=function(fn,...) fn(...) end,defer=function(fn,...) fn(...) end,wait=function() return 0 end}
local fs=require("@lune/fs")
local P=H.load("Server/Progression")
local R=H.load("Server/ProfileRepository")
local C=H.load("Shared/Config")
local M=H.load("Server/Matches")
local F=H.load("Server/Forest")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local now=1000
local function newPlayer(i)
	local p={Name="tester"..i,UserId=i,Parent=H.Players}
	function p:GetAttribute(k) return self[k] end
	function p:SetAttribute(k,v) self[k]=v end
	local h=P.load(p)
	return p,h
end
C.Progression.Enabled=true
local function fresh(owner)
	P.repo=nil;P.offline=nil
	local store=R.memoryStore()
	P.init(store)
	P.repo=R.new(store,{owner=owner or "A",clock=function() return now end,sleep=function() end})
	return store
end

test("a live server whose store does not answer is offline: nothing earned, nothing sold, the player told; Studio keeps memory",function()
	local live,studio=C.Progression.Live,P.isStudio
	C.Progression.Live=true
	P.openStore=function() return nil end
	P.isStudio=function() return false end
	P.repo=nil;P.offline=nil
	assert(P.init()==nil and P.offline==true,"a live server fell back on its memory")
	local p=newPlayer(100)
	assert(not P.ready(p) and p.NinjaProfile=="offline","the player is not told, or his profile is ready")
	assert(P.run(p,"earnRyo",{amount=400})==false,"Ryō earned on an offline server")
	local view=P.view(p)
	assert(view and view.state=="offline" and view.owned.Leaf,"the roster offline: "..tostring(view and view.state))
	local Decision=H.envBase.Enum.ProductPurchaseDecision
	local info={ProductId=-1,PlayerId=100,PurchaseId="x"}
	assert(P.processReceipt(info)==Decision.NotProcessedYet,"a purchase granted offline")
	-- the store answers again: his profile loads, play counts
	local store=R.memoryStore()
	P.openStore=function() return store end
	H.Players.GetPlayers=function() return {p} end
	assert(P.retryStore(),"the store tried again")
	assert(P.ready(p) and p.NinjaProfile==nil,"his profile did not come back")
	-- Studio: memory is fine (the suites, the test places)
	P.isStudio=function() return true end
	P.openStore=function() return nil end
	P.repo=nil;P.offline=nil
	assert(P.init()~=nil and not P.offline,"Studio offline")
	C.Progression.Live=live;P.isStudio=studio
end)

test("a gain while the profile saves is credited once, and saved by the next save",function()
	local store=fresh("A")
	local a,ha=newPlayer(101)
	assert(P.chooseStarter(a,"Leaf"))
	local b,hb=newPlayer(102)
	assert(P.chooseStarter(b,"Leaf"))
	local update=store.update
	store.update=function(self,k,fn) if k=="p_u_101" then coroutine.yield() end return update(self,k,fn) end
	local w=coroutine.create(function() assert(P.repo:save(ha)) end)
	assert(coroutine.resume(w))
	assert(ha.busy,"the save is not in flight")
	local before=ha.data.wallet.ryo
	local gain=P.duelEnded(a,{playerId="Leaf",human={},aiLevel="easy"},true)
	assert(gain and gain.ryo and gain.ryo>0 and ha.data.wallet.ryo>=before+gain.ryo,"the win paid nothing during the save")
	local ranked=P.rankedDuel(a,b)
	assert(ranked[a] and ranked[b] and ranked[a].after>ranked[a].before and ranked[b].after<ranked[b].before,"a ranked result with one side saving")
	assert(coroutine.resume(w))
	store.update=update
	assert(P.repo:save(ha))
	assert(store.data.p_u_101.profile.wallet.ryo==ha.data.wallet.ryo,"the gain was not saved after")
	P.release(a);P.release(b)
end)

test("a player who leaves while his profile writes or loads: closed after, never left locked",function()
	local store=fresh("A")
	local a,ha=newPlayer(103)
	assert(P.chooseStarter(a,"Leaf"))
	local update=store.update
	store.update=function(self,k,fn) if k=="p_u_103" then coroutine.yield() end return update(self,k,fn) end
	local w=coroutine.create(function() P.repo:save(ha) end)
	assert(coroutine.resume(w))
	P.release(a)
	store.update=update
	assert(coroutine.resume(w))
	assert(P.repo.handles.u_103==nil and store.data.p_u_103.lease==nil,"the lease kept after he left")
	local other=R.new(store,{owner="B",clock=function() return now end,sleep=function() end})
	assert(other:load("u_103"),"another server cannot load him")
	-- leaving while it loads
	local loading=R.memoryStore()
	local loadUpdate=loading.update
	loading.update=function(self,k,fn) coroutine.yield() return loadUpdate(self,k,fn) end
	P.repo=R.new(loading,{owner="C",clock=function() return now end,sleep=function() end})
	local early={Name="tester105",UserId=105,Parent=H.Players}
	function early:SetAttribute() end
	local thread=coroutine.create(function() P.load(early) end)
	assert(coroutine.resume(thread))
	P.release(early);early.Parent=nil
	loading.update=loadUpdate
	assert(coroutine.resume(thread))
	assert(not P.ready(early) and P.repo.handles.u_105==nil and loading.data.p_u_105.lease==nil,"ready after he left, or still locked")
end)

-- (26/12, JOUEUR-004: lab/outils-tiers/essais-dev, our saves and ProfileStore through the same accidents) after a server fell, a
-- player waited 87 seconds for his profile; and as long when the server he had left still believed he was there
test("a profile another server holds is asked for, let go of, or taken when nobody answers; never by the one who has lost him",function()
	local store=fresh("New")
	local before,messaging=P.now,P.messaging
	P.now=function() return now end
	local topics,heard={}, {}
	P.messaging=function() return {PublishAsync=function(_,topic,data) table.insert(heard,topic);if topics[topic] then topics[topic]({Data=data}) end end,SubscribeAsync=function(_,topic,fn) topics[topic]=fn end} end
	-- the old server: he has gained since its last save
	local old=R.new(store,{owner="Old",clock=function() return now end,sleep=function() end})
	local h=assert(old:load("u_140",{since=now-300}))
	assert(old:apply(h,h.data.sequence+1,"earnRyo",{amount=40}))
	topics.NinjaDuelProfile_Old=function(m) if m.Data.id=="u_140" and m.Data.since>=h.since then old:close(h) end end
	local p,mine=newPlayer(140)
	assert(mine and P.ready(p) and #heard==1 and heard[1]=="NinjaDuelProfile_Old","not asked for once, or not given: "..tostring(P.states[p]))
	assert(mine.data.wallet.ryo==h.data.wallet.ryo and mine.data.wallet.ryo>=40,"what he had gained there is gone")
	-- asked in its turn: not by the server he left before this one; by the one he has gone to since
	P.listen()
	local ask=assert(topics.NinjaDuelProfile_New,"the others cannot reach this server")
	ask({Data={id="u_140",since=now-200}});assert(P.ready(p),"given back to a server he had left")
	ask({Data="?"});ask({Data={id="u_140"}});ask({Data={id="u_999",since=now+9}})
	assert(P.ready(p),"given to nobody")
	ask({Data={id="u_140",since=now+60}})
	assert(not P.ready(p) and store.data.p_u_140.lease==nil,"kept from the server he is on")
	-- a server that has fallen: nobody answers, he is taken from it all the same, once; what it still writes is refused
	topics.NinjaDuelProfile_Old=nil;table.clear(heard)
	local gone=assert(old:load("u_141",{since=now-300}))
	assert(old:apply(gone,gone.data.sequence+1,"earnRyo",{amount=70}) and old:save(gone))
	assert(old:apply(gone,gone.data.sequence+1,"earnRyo",{amount=5}))
	local q,his=newPlayer(141)
	assert(his and P.ready(q) and his.data.wallet.ryo>=70 and #heard==1,"his profile waits for a server that has fallen")
	local kept=store.data.p_u_141.profile.wallet.ryo
	assert(old:save(gone)==false and gone.state=="Lost" and store.data.p_u_141.profile.wallet.ryo==kept,"written by two servers")
	-- and that one cannot take him back: he reached it before
	old.handles.u_141=nil
	local again,why,holder=old:load("u_141",{since=now-300,steal=true})
	assert(not again and why=="Session locked" and holder=="New","taken back from the server he is on")
	P.release(q)
	P.now=before;P.messaging=messaging
end)

-- (19/12, audit du code A1) the server closing while a profile saves: the
-- closing waits for it and releases every profile, all at once
test("the server closing during a save in flight: it waits, then every profile is saved and released",function()
	local store=fresh("A")
	-- the closing's waits hand the hand back (the save in flight goes on)
	P.repo.sleep=function() coroutine.yield() end
	local a,ha=newPlayer(111)
	assert(P.chooseStarter(a,"Leaf"))
	local b=newPlayer(112)
	assert(P.chooseStarter(b,"Leaf"))
	local c=newPlayer(113)
	assert(P.chooseStarter(c,"Leaf"))
	local update=store.update
	store.update=function(self,k,fn) if k=="p_u_111" then coroutine.yield() end return update(self,k,fn) end
	local inFlight=coroutine.create(function() assert(P.repo:save(ha)) end)
	assert(coroutine.resume(inFlight))
	assert(ha.busy,"the save is not in flight")
	-- a gain during it: the closing must carry it
	local gain=P.duelEnded(a,{playerId="Leaf",human={},aiLevel="easy"},true)
	assert(gain and gain.ryo and gain.ryo>0,"no gain")
	local closing=coroutine.create(function() return P.repo:closeAll(25) end)
	local ok,failures=coroutine.resume(closing)
	assert(ok,tostring(failures))
	assert(coroutine.status(closing)=="suspended","the closing gave up before the save in flight ended")
	-- the two others are already closed, released
	assert(P.repo.handles.u_112==nil and P.repo.handles.u_113==nil,"the other profiles waited for the busy one")
	assert(store.data.p_u_112.lease==nil and store.data.p_u_113.lease==nil,"another profile kept its lease")
	-- the save in flight ends: it closes after itself
	store.update=update
	assert(coroutine.resume(inFlight))
	ok,failures=coroutine.resume(closing)
	assert(ok and coroutine.status(closing)=="dead","the closing did not end")
	assert(next(failures)==nil,"profiles not closed")
	assert(P.repo.handles.u_111==nil and store.data.p_u_111.lease==nil,"the busy profile kept its lease")
	assert(store.data.p_u_111.profile.wallet.ryo==ha.data.wallet.ryo,"the gain during the save was lost")
	-- another server takes them at once (no « Session locked »)
	local other=R.new(store,{owner="B",clock=function() return now end,sleep=function() end})
	assert(other:load("u_111") and other:load("u_112"),"locked after the closing")
end)

-- (19/12, audit du code A3, A5, A6) a profile that could not load plays the
-- starters only; the charge's flood is cut; Ready answers twice a second at most
test("a failed profile plays the starters only; the charge cannot flood; Ready is spaced",function()
	fresh("A")
	local Masters=H.load("Shared/Masters")
	local p={Name="tester121",UserId=121,Parent=H.Players}
	function p:GetAttribute(k) return self[k] end
	function p:SetAttribute(k,v) self[k]=v end
	P.states[p]="failed"
	assert(P.owns(p,"Leaf") and P.owns(p,"Lion") and P.owns(p,"Legion"),"a starter refused")
	assert(not P.owns(p,"Flashstep") and not P.owns(p,"GentleFist"),"a paid kit open to a failed profile")
	local view=P.view(p)
	local n=0;for id in view.owned do n+=1;assert(Masters.isStarter(id),"the roster shows "..id) end
	assert(n==#Masters.Starters,"the starters not shown")
	P.states[p]="offline"
	assert(not P.owns(p,"Flashstep"),"a paid kit open offline")
	P.states[p]=nil
	-- the charge: a change only, ten a second at most
	local HubFight=H.load("Server/HubFight")
	local bucket={}
	local taken=0
	for _=1,100 do if HubFight.take(bucket,0,HubFight.CHARGE_RATE,HubFight.CHARGE_BURST) then taken+=1 end end
	assert(taken==HubFight.CHARGE_BURST,"a burst of "..taken.." charges")
	assert(HubFight.take(bucket,.15,HubFight.CHARGE_RATE,HubFight.CHARGE_BURST) and not HubFight.take(bucket,.15,HubFight.CHARGE_RATE,HubFight.CHARGE_BURST),"the bucket does not refill at its rate")
	local server=fs.readFile("src/Server/HubFight.luau")
	assert(string.find(server,"if (pool.charging==true)==(on==true) then return true end",1,true),"the same charge state is written again")
	-- Ready
	local text=fs.readFile("src/Server/Matches.luau")
	local at=string.find(text,'if action=="Ready" then',1,true)
	assert(at and string.find(string.sub(text,at,at+400),"Matches.READY_GAP",1,true),"Ready is not spaced")
	assert(M.READY_GAP>=.25,"Ready's gap")
end)

-- (19/12, audit du code A4) a profile whose lease was lost: he is told, his
-- profile is loaded again
test("a lost profile lease: the player is told and his profile loaded again",function()
	fresh("A")
	local a,ha=newPlayer(131)
	assert(P.chooseStarter(a,"Leaf"))
	assert(P.repo:save(ha))
	ha.state="Lost"
	local told={}
	local set=a.SetAttribute
	function a:SetAttribute(k,v) if k=="NinjaProfile" then table.insert(told,tostring(v)) end set(self,k,v) end
	P.checkLost()
	assert(told[1]=="lost","the player was not told")
	assert(P.states[a]=="ready" and P.handles[a] and P.handles[a]~=ha,"his profile was not loaded again")
	assert(P.handles[a].data.kits.owned.Leaf,"the reloaded profile lost what was saved")
	assert(told[#told]=="nil","the notice stays after the reload")
	P.release(a)
end)

-- (19/12, audit du code P2) the small leaks: a departed player's session,
-- his challenges, old pauses, a client's screen names, old board periods
test("no memory kept for what is gone: a departed player's session, his challenges, old pauses, endless screen names, old boards",function()
	-- a session asked for a player who left is not kept
	local m=M.new({FireClient=function() end})
	local gone=H.roblox.Instance.new("Folder")
	local s=m:session(gone)
	assert(s and m.sessions[gone]==nil,"a session kept for a player who left")
	-- his challenges and the old pauses
	local HubFight=H.load("Server/HubFight")
	HubFight.challenges={[2]={from=1,at=0},[3]={from=4,at=0}}
	HubFight.cooldowns={["1:2"]=0,["3:4"]=500}
	HubFight.forget(1,600)
	assert(HubFight.challenges[2]==nil and HubFight.challenges[3]~=nil,"his challenge kept, or another's taken")
	assert(HubFight.cooldowns["1:2"]==nil and HubFight.cooldowns["3:4"]==500,"an old pause kept, or a recent one taken")
	-- screen names: bounded
	local TestLog=H.load("Server/TestLog")
	local session={log={screens={}},phase="Selection"}
	for i=1,200 do session.clientScreen="Screen"..string.rep("x",i%16);session.clientScreen=string.sub("ABCDEFGHIJKLMNOP",1,1+i%16)..string.char(65+i%26);TestLog.tick(session,.1) end
	local n=0;for _ in session.log.screens do n+=1 end
	assert(n<=TestLog.MAX_SCREENS,"screen names without end: "..n)
	-- the boards of a week gone leave memory
	local L=H.load("Server/Leaderboards")
	local t=1800000000
	local boards=L.new({now=function() return t end})
	local week=L.ById.WeekWins
	local old=L.storeName(week,t-14*86400)
	local current=L.storeName(week,t)
	boards.here[old]={[7]={name="old",value=3}}
	boards.here[current]={[8]={name="now",value=1}}
	boards.names[7]="old";boards.names[8]="now"
	boards:prune()
	assert(boards.here[old]==nil and boards.here[current]~=nil,"an old week kept, or this week's taken")
	assert(boards.names[7]==nil and boards.names[8]=="now","an old name kept, or a current one taken")
end)

test("the creation is kept until the profile takes it; a rogue's purse shown is the purse credited",function()
	fresh("A")
	local c,hc=newPlayer(107)
	F.state[c]={stage="create"}
	hc.closeAfter=true
	assert(F.create(c,{})==false and F.state[c] and F.state[c].stage=="create" and hc.data.intro~=true,"the creation said done, nothing recorded")
	hc.closeAfter=nil
	assert(F.create(c,{})==true and F.state[c]==nil and hc.data.intro==true,"the creation not taken when it can be")
	F.state[c]=nil
	local q,hq=newPlayer(108)
	assert(P.chooseStarter(q,"Leaf"))
	local coins=hq.data.wallet.ryo
	hq.closeAfter=true
	local purse=H.load("Server/Thugs").ended(q,true)
	assert(purse==hq.data.wallet.ryo-coins,"shown "..purse..", credited "..(hq.data.wallet.ryo-coins))
	hq.closeAfter=nil
	purse=H.load("Server/Thugs").ended(q,true)
	assert(purse>0 and purse==hq.data.wallet.ryo-coins,"the purse not credited")
end)

test("the next round starts out of guard; Ready sends the roster's kits; an older profile's quests stay as they were",function()
	fresh("A")
	local m=M.new({FireClient=function() end})
	local combat,x=H.duel("Leaf","Lion")
	local session={round=1,epoch=1,combat=combat,origin=H.V.zero}
	x.guardWanted=true
	m:resetRound(session)
	H.step(combat,.2)
	assert(not x.guardWanted and not x.guardHeld and x.state~="Guarding","guarding with no key held")
	local p,hp=newPlayer(109)
	assert(P.chooseStarter(p,"Leaf"))
	local received
	local server=M.new({FireClient=function(_,_,data) received=data end})
	server:session(p)
	server:request(p,{action="Ready"})
	assert(received and received.phase=="Selection" and received.kits and received.kits.selected=="Leaf","Ready without the kits")
	-- (24/12, DEC-070) an older profile's quests are read, never written; a broken
	-- record of them goes, not the profile
	hp.data.daily={day=20000,progress={Jutsu5=4},done={},streak=3,streakDay=20000}
	assert(H.load("Server/ProfileSchema").validate(hp.data),"an older record refused")
	P.duelEnded(p,{playerId="Leaf",human={usedJutsu={},events={}},aiLevel="easy"},true)
	assert(hp.data.daily.progress.Jutsu5==4 and hp.data.daily.streak==3,"a quest of the day still counts")
end)

test("the week's exam is closed once its result is written; a failed write is tried again",function()
	local W=H.load("Server/WeeklyExam")
	local writes=0
	local svc={ordered=function() return {GetSortedAsync=function() return {GetCurrentPage=function() return {{key="1",value=10}} end} end} end,
		store={GetAsync=function() return nil end,UpdateAsync=function() writes+=1 if writes==1 then error("interruption") end end},
		now=function() return 1797500000 end,name=function() return "test" end,cliff=function() end,players=function() return {} end}
	local exam=W.new(svc)
	exam:close()
	assert(exam.week==nil,"the week marked done after a failed write")
	exam:close()
	assert(writes==2 and exam.week~=nil,"not tried again: "..writes)
end)

test("an inspiration's challenge taken by a player who leaves the game is free at once",function()
	fresh("A")
	local c=newPlayer(110)
	local m=M.new({FireClient=function() end})
	m.solo.challenge={taken=c,takenAt=0}
	H.workspace.GetServerTimeNow=function() return 5 end
	m:remove(c)
	assert(m.solo.challenge==nil,"still held after he left")
	-- leaving the village (his duel starting) keeps it
	m.solo.challenge={taken=c,takenAt=0}
	m.solo:leave(c)
	assert(m.solo.challenge~=nil,"freed when his duel began")
end)

print(string.format("NinjaDuel profile safety (JOUEUR-004): %d PASS",passed))
