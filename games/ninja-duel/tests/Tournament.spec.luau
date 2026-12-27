-- The Prodigy Tournament against the AI (Server/Tournament, roadmap 04/11
-- step 2): the bracket of the eight, the player's own matches as duels, the
-- AI-vs-AI matches watched with an autopilot (or skipped from the engine's
-- win rates), elimination, the champion. Real Matches/Combat/AI on harness
-- rigs and a scripted clock; the screen is checked in Studio.
local H=require("./Harness")
local clock=2000
H.workspace.GetServerTimeNow=function() return clock end
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class)
	local x=baseNew(class)
	if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end
	return x
end}
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
local Tournament=H.load("Server/Tournament")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local inbox={}
local remote={FireClient=function(_,player,data) inbox[player]=inbox[player] or {};table.insert(inbox[player],data) end}
local function last(player) local l=inbox[player];return l and l[#l] end
local id=0
local function fresh(odds)
	local m=Matches.new(remote)
	if odds then m.tournament.odds=odds end
	m.tournament.rng={NextNumber=function() return .5 end}
	id+=1
	local player={UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players}
	m:selection(player)
	return m,player
end
local function send(m,player,action,extra)
	local s=m.sessions[player]
	s.bucket.tokens=100;s.lastLifecycle=-10
	local payload={action=action,epoch=s.epoch}
	for k,v in extra or {} do payload[k]=v end
	m:request(player,payload)
end
local function step(m,seconds)
	for _=1,math.max(1,math.ceil(seconds/.02)) do clock+=.02;m:update(.02,clock);runTimers() end
end
-- A match of the player's ends: `won` decides who takes both rounds.
local function finish(m,player,won)
	local s=m.sessions[player]
	for _=1,2 do
		step(m,3)
		if s.phase~="Duel" then break end
		if won then s.finish(s.human,s.bot) else s.finish(s.bot,s.human) end
		step(m,3.2)
	end
	assert(s.phase=="Result","the match did not end ("..tostring(s.phase)..")")
	step(m,.1)
end

test("start: the eight in the story's bracket, each once, the player on his fighter's seat",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Lion"})
	local s=m.sessions[player]
	local p=last(player)
	assert(s.phase=="Bracket" and p.phase=="Bracket" and p.cup,"no bracket")
	local seen={}
	for _,f in p.cup.seats do assert(not seen[f],"twice: "..f);seen[f]=true end
	assert(#p.cup.seats==8 and p.cup.seats[p.cup.me]=="Lion","Sasuke is not on his seat")
	assert(p.cup.next.match==1 and not p.cup.next.mine,"the first match is not Naruto–Neji")
	assert(type(p.cup.next.lineA)=="string" and #p.cup.next.lineA>4,"no word before the match")
	-- a fighter outside the beta cannot enter
	local m2,p2=fresh()
	send(m2,p2,"CupStart",{player="Mirror"})
	assert(m2.sessions[p2].phase=="Selection","a cup started with Haku")
end)

-- (23/11, step 4, DEC-048) « le tournoi où l'on s'inscrit avec des points de kit »
test("he enters with his kit and a build of the cup's budget: his choice, or his learnings and the preset; over budget, refused",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Sand"})
	local p=last(player)
	local build=p.cup and p.cup.build
	assert(build and build.budget==100 and build.spent<=100 and build.spent>=60,"the default build: "..tostring(build and build.spent))
	for _,id in {"Gourd","LearnDesertWave","LearnSandCoffin","LearnShukaku"} do assert(table.find(build.nodes,id),"the default build lacks "..id) end
	-- his own duel is fought with it: the techniques he brought, the gourd's shield
	local s=m.sessions[player]
	local me=s.cup.me
	-- the first match of his seat: play the bracket up to it
	local guard=0
	while s.phase=="Bracket" and not (last(player).cup.next and last(player).cup.next.mine) and guard<8 do send(m,player,"CupSkip");step(m,.1);guard+=1 end
	send(m,player,"CupFight");step(m,.2)
	assert(s.phase=="Duel","his match did not start")
	assert(s.human.def.SandShield~=nil,"the gourd he brought is not on")
	for _,spec in s.human.def.Techniques do assert(not spec.Locked,"Gaara entered without "..spec.Id) end
	-- a build of his own choice, inside the budget: only what he brought
	local m2,p2=fresh()
	send(m2,p2,"CupStart",{player="Sand",nodes={"Gourd"}})
	assert(last(p2).cup.build.spent==10 and #last(p2).cup.build.nodes==1,"his own choice")
	-- over the budget, or not a list of nodes: no cup
	local every={}
	for id_ in Tournament.everything("Sand") do table.insert(every,id_) end
	local m3,p3=fresh()
	send(m3,p3,"CupStart",{player="Sand",nodes=every})
	assert(m3.sessions[p3].phase=="Selection","a cup entered over the budget")
	local m4,p4=fresh()
	send(m4,p4,"CupStart",{player="Sand",nodes={1,2}})
	assert(m4.sessions[p4].phase=="Selection","a cup entered with a build that is not one")
	assert(me~=nil)
	-- (27/11, the OUTILLEUR's human robot) a refusal says why; an empty build
	-- (NEW TOURNAMENT, BEST BUILD of an unlearned tree) is the kit's default
	assert(type(last(p3).notice)=="string" and #last(p3).notice>0,"the over-budget refusal says nothing")
	local m5,p5=fresh()
	send(m5,p5,"CupStart",{player="Sand",nodes={}})
	local empty=last(p5).cup and last(p5).cup.build
	assert(empty and #empty.nodes>0 and empty.spent>=60,"an empty build entered at "..tostring(empty and empty.spent).." / 100")
	assert(#Tournament.defaultBuild("Lion",{})>0,"the default build kept an empty list")
	-- a kit he has not learned: refused, and told
	local Progression=H.load("Server/Progression")
	local owns=Progression.owns
	Progression.owns=function(_,kit) return kit~="Leaf" end
	local m6,p6=fresh()
	send(m6,p6,"CupStart",{player="Leaf"})
	local refused=last(p6)
	Progression.owns=owns
	assert(m6.sessions[p6].phase=="Selection" and refused.notice==Tournament.NOT_LEARNED,"a locked kit's refusal: "..tostring(refused.notice))
end)

-- (23/11, step 5, DEC-049) the DESIGN's REPORT A PROBLEM reaches the server's reports
test("a tester's REPORT A PROBLEM is kept by the server, whatever the screen",function()
	local m,player=fresh()
	local Reports=H.load("Server/Reports")
	Reports.store=false
	send(m,player,"Report",{text="Stuck on a roof",where="KONOHA • THE PLAZA"})
	assert(Reports.buckets[player] and Reports.buckets[player].n==1,"the report did not arrive")
	send(m,player,"Report",{text=""})
	assert(Reports.buckets[player].n==1,"an empty report kept")
end)

-- (23/11, step 5) the test place's record of a visit (tools/testread/CONTRAT.md)
test("the test record: screens, funnel, duels won, lost and left, the race",function()
	local TestLog=H.load("Server/TestLog")
	local s={phase="Selection",metrics={joined=100,joinedAt=100,startedAt=141,duelAt=196}}
	TestLog.open(s,5000,100)
	TestLog.tick(s,10)
	assert(TestLog.clientScreen(s,"Shop") and not TestLog.clientScreen(s,"Sh0p!") and not TestLog.clientScreen(s,string.rep("a",20)),"the client's screen")
	TestLog.tick(s,4)
	TestLog.clientScreen(s,"")
	s.phase="Duel";TestLog.tick(s,30)
	TestLog.duel(s,"won");TestLog.duel(s,"lost");TestLog.duel(s,"left",160)
	TestLog.race(s,31.234);TestLog.race(s,29.5);TestLog.race(s,40)
	local player={UserId=7,Name="Tester",GetAttribute=function() return "Sand" end}
	local r=TestLog.record(player,s,6800,{joined=1,started=4,duel=6,won=7},"abc123")
	assert(r.kind=="session" and r.userId==7 and r.name=="Tester" and r.seconds==1800 and r.kit=="Sand" and r.build=="abc123","the record")
	assert(r.screens.Konoha==10 and r.screens.Shop==4 and r.screens.Duel==30,"the screens")
	assert(r.funnel.joined==0 and r.funnel.started==41 and r.funnel.duel==96 and r.funnel.won==nil,"the funnel")
	assert(r.duels.played==2 and r.duels.won==1 and r.duels.lost==1 and r.duels.left==1,"the duels")
	assert(#r.quit==1 and r.quit[1].what=="duel" and r.quit[1].at==60,"what he left")
	assert(r.race.runs==3 and r.race.best==29.5,"the race")
	assert(TestLog.key(player,s)=="s_7_5000","the key")
	-- in the game: a duel left halfway counts as left, the client's screen
	local m,p=fresh()
	send(m,p,"Screen",{name="Tree"})
	assert(m.sessions[p].clientScreen=="Tree","the client's screen, in the game")
	send(m,p,"CupStart",{player="Lion"})
	local guard=0
	while m.sessions[p].phase=="Bracket" and not (last(p).cup.next and last(p).cup.next.mine) and guard<8 do send(m,p,"CupSkip");step(m,.1);guard+=1 end
	send(m,p,"CupFight");step(m,.2)
	assert(m.sessions[p].phase=="Duel","no duel")
	m:selection(p)
	assert(m.sessions[p].log.duels.left==1,"a duel left halfway")
end)

test("an AI-vs-AI match is played for real by an autopilot, the player's inputs drive nothing",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Lion"})
	send(m,player,"CupFight")
	local s=m.sessions[player]
	assert(s.phase=="Duel" and s.spectate and s.autopilot and s.cupPilot,"not watching")
	assert(s.human.fighterId=="Legion" and s.bot.fighterId=="GentleFist","wrong pair")
	step(m,3)
	local p=last(player)
	assert(p.spectate==true and p.cup,"the snapshot does not say spectate")
	-- the player presses: nothing of his reaches the fighters
	local acted=0
	local act=m.act
	m.act=function(...) acted+=1;return act(...) end
	send(m,player,"Attack",{clientTime=clock});send(m,player,"Move",{direction=H.V.new(1,0,0)})
	m.act=act
	assert(acted==0,"input reached a watched fighter")
	-- the autopilot moves its fighter (its stick is not zeroed as stale)
	local from=s.human.root.Position
	step(m,4)
	assert((s.human.root.Position-from).Magnitude>1 or s.human.attackName~=nil or s.human.state~="Neutral","the autopilot never moved")
	-- the match is decided (whoever wins), the bracket records it
	for _=1,2 do if s.phase=="Duel" then s.finish(s.human,s.bot);step(m,3.4) end end
	step(m,.1)
	assert(s.phase=="Result" and s.cup.winners[1]==1,"the watched match's winner was not recorded")
	send(m,player,"Rematch")
	assert(s.phase=="Result","a rematch inside the cup")
	send(m,player,"CupBracket")
	assert(s.phase=="Bracket" and last(player).cup.next.match==2 and last(player).cup.next.mine,"not on to Sasuke–Gaara")
end)

test("skip: an AI match decided from the engine's win rates, never his own",function()
	local m,player=fresh({Legion={GentleFist=.9}})
	send(m,player,"CupStart",{player="Lion"})
	send(m,player,"CupSkip")
	local s=m.sessions[player]
	assert(s.cup.winners[1]==1 and s.cup.skipped[1],"Naruto (90%) did not go through")
	assert(s.phase=="Bracket" and s.cup.match==2,"not on to match 2")
	send(m,player,"CupSkip")
	assert(s.cup.winners[2]==nil,"his own match was skipped")
end)

test("his match: a duel against the next AI; lost, the bracket plays out without him",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Lion"})
	send(m,player,"CupSkip")
	send(m,player,"CupFight")
	local s=m.sessions[player]
	assert(s.phase=="Duel" and not s.spectate and s.human.fighterId=="Lion" and s.bot.fighterId=="Sand","not Sasuke against Gaara")
	finish(m,player,false)
	send(m,player,"CupBracket")
	local cup=last(player).cup
	assert(cup.out and cup.over and cup.eliminatedIn=="QUARTER-FINAL","not eliminated in the quarter-final")
	assert(cup.champion and cup.champion~=cup.me and cup.winners[7],"the bracket did not play out")
	assert(s.phase=="Bracket","no bracket after the elimination")
end)

-- (23/12, the playtest F210)
test("knocked out: TRY AGAIN on that page opens a new bracket with the same ninja and build; never while he is still in",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Leaf"})
	local s=m.sessions[player]
	local first=s.cup
	local nodes=table.concat(first.build.nodes,",")
	while s.phase=="Bracket" do
		local n=last(player).cup.next
		if n.mine then break end
		send(m,player,"CupSkip")
	end
	send(m,player,"CupFight")
	assert(s.phase=="Duel","setup: his match")
	send(m,player,"CupStart",{player="Leaf"})
	assert(s.cup==first and s.phase=="Duel","a new bracket in the middle of his match")
	finish(m,player,false);step(m,1)
	assert(s.phase=="Result" and first.out and not first.over,"setup: knocked out, on the result page")
	send(m,player,"CupStart",{player="Leaf"})
	assert(s.phase=="Bracket" and s.cup~=first and not s.cup.out,"TRY AGAIN did not open a bracket ("..tostring(s.phase)..")")
	assert(first.over and first.champion,"the lost bracket was left open")
	assert(table.concat(s.cup.build.nodes,",")==nodes and s.cup.seats[s.cup.me]=="Leaf","not the ninja and build he entered with")
end)
test("champion: three matches won, the champion's card; leaving ends the cup",function()
	-- (DEC-040) the champion's bonus, once, for his kit, shown on his card
	local Progression=H.load("Server/Progression")
	local paid={}
	local wasCup=Progression.cupEnded
	Progression.cupEnded=function(_,kit,champion) table.insert(paid,{kit=kit,champion=champion}) return {amount=150,ryo=300} end
	local m,player=fresh()
	send(m,player,"CupStart",{player="Leaf"})
	local s=m.sessions[player]
	for _=1,7 do
		if s.cup.over then break end
		local n=last(player).cup.next
		if n.mine then send(m,player,"CupFight");finish(m,player,true);send(m,player,"CupBracket")
		else send(m,player,"CupSkip") end
	end
	assert(s.phase=="Champion" and last(player).phase=="Champion","no champion's card")
	assert(last(player).cup.champion==last(player).cup.me,"the champion is not him")
	Progression.cupEnded=wasCup
	assert(#paid==1 and paid[1].kit=="Leaf" and paid[1].champion==true,"the champion's bonus: "..#paid)
	assert(last(player).cup.reward and last(player).cup.reward.amount==150 and last(player).cup.reward.ryo==300,"the card does not show the bonus")
	-- (Audit 04/11) NEW TOURNAMENT on the champion's card starts a new bracket
	local before=s.cup
	send(m,player,"CupStart",{player="Leaf"})
	assert(s.cup and s.cup~=before and not s.cup.over and s.cup.match==1 and s.phase=="Bracket","NEW TOURNAMENT did nothing")
	send(m,player,"CupLeave")
	assert(s.phase=="Selection" and s.cup==nil,"the cup outlived the roster")
end)

-- (19/11, vague 2 DEV 5) The week's exam: a tournament started while it is
-- open is an attempt (Server/WeeklyExam); his own matches feed it, the end
-- sends it once, the champion's card says it; the cliff is the exam's.
test("the week's exam: the tournament counts, the card says so, the cliff waits for the week",function()
	local W=H.load("Server/WeeklyExam")
	local Cliff=H.load("Server/ChampionCliff")
	local Progression=H.load("Server/Progression")
	local wasCup,wasChampion,wasCurrent=Progression.cupEnded,Cliff.champion,W.current
	Progression.cupEnded=function() return {amount=150,ryo=300} end
	local carved=0
	Cliff.champion=function() carved+=1 end
	local sent={}
	W.current={attempt=function() return {key="2026-11-20",matches=0,lost=0,hp=0,seconds=0,name="THE RANK EXAM"} end,
		submit=function(_,player,a,passed) table.insert(sent,{a=a,passed=passed});return {name=a.name,score=1,best=1,improved=true,passed=passed} end}
	local m,player=fresh()
	send(m,player,"CupStart",{player="Leaf"})
	local s=m.sessions[player]
	assert(last(player).cup.examName=="THE RANK EXAM","the bracket does not say it counts")
	for _=1,7 do
		if s.cup.over then break end
		local n=last(player).cup.next
		if n.mine then send(m,player,"CupFight");finish(m,player,true);send(m,player,"CupBracket")
		else send(m,player,"CupSkip") end
	end
	W.current=wasCurrent;Progression.cupEnded=wasCup;Cliff.champion=wasChampion
	assert(s.phase=="Champion","no champion")
	assert(#sent==1 and sent[1].passed==true and sent[1].a.matches==3,"the attempt: "..#sent.." sent, "..tostring(sent[1] and sent[1].a.matches).." matches")
	assert(last(player).cup.exam and last(player).cup.exam.passed,"the card has no exam")
	assert(carved==0,"carved on the cliff outside the week's close")
	send(m,player,"CupLeave")
end)

-- (B1, 04/11) The AI's level: a duel takes the roster's choice (easy unless
-- said otherwise, kept for the rematch, an unknown word refused); in the cup
-- his matches climb from easy to past normal; a watched match is normal. (24/12,
-- DEC-070) and they rise with his rank (Matches.cupStrength).
test("AI levels: the roster's choice for a duel, climbing in the cup",function()
	local AI=H.load("Server/AI")
	local Config=H.load("Shared/Config")
	local easy=AI.new(nil,{},1,"easy")
	assert(easy.tune.Tick>Config.AI.Tick and easy.tune.Aggression<Config.AI.Aggression and easy.tune.Opening,"easy is not gentler")
	assert(AI.new(nil,{},1,"normal").tune.Aggression==Config.AI.Aggression,"normal is not the tuning")
	assert(AI.new(nil,{},1,"nonsense").tune.Aggression==Config.AI.Aggression,"an unknown level changed the tuning")
	assert(AI.new(nil,{},1,"hard").tune.Reaction<Config.AI.Reaction,"hard is not quicker")
	local m,player=fresh()
	local s=m.sessions[player]
	send(m,player,"Start",{player="Lion",bot="Sand"})
	assert(s.phase=="Duel" and s.ai.tune.Opening and Matches.aiLevel(s)=="easy","the first duel is not easy")
	m:selection(player)
	send(m,player,"Start",{player="Lion",bot="Sand",level="hard"})
	assert(Matches.aiLevel(s)=="hard" and s.ai.tune.Reaction<Config.AI.Reaction,"the roster's HARD was ignored")
	m:selection(player)
	send(m,player,"Start",{player="Lion",bot="Sand",level="god"})
	assert(Matches.aiLevel(s)=="hard","an unknown level replaced the last good one")
	-- the cup: easy in the quarter-final, harder after
	m:selection(player)
	send(m,player,"CupStart",{player="Leaf"})
	local seen,due={},{}
	for _=1,7 do
		if s.cup.over then break end
		local n=last(player).cup.next
		if n.mine then
			send(m,player,"CupFight")
			table.insert(seen,Matches.aiLevel(s).Reaction)
			-- (24/12) what his opponent's kit is worth alone is counted
			table.insert(due,AI.between(Matches.cupStrength(s.cup.match,1000,s.botId)).Reaction)
			finish(m,player,true);send(m,player,"CupBracket")
		else
			send(m,player,"CupFight")
			assert(s.spectate and Matches.aiLevel(s)=="normal","a watched match is not normal")
			send(m,player,"CupSkip")
			if s.phase~="Bracket" then send(m,player,"CupBracket") end
		end
	end
	assert(#seen==3 and table.concat(seen,",")==table.concat(due,","),"the cup's levels: "..table.concat(seen,",").." for "..table.concat(due,","))
	local last=0
	for _,rating in {0,1000,1300,1600,1900,2200} do
		local quarter,semi,final,host=Matches.cupStrength(1,rating),Matches.cupStrength(5,rating),Matches.cupStrength(7,rating),Matches.cupStrength(8,rating)
		assert(quarter>=1 and quarter<=semi and semi<=final and final<=host and host<=#AI.STEPS-1,"the rounds at "..rating)
		assert(final>=last,"easier with a better rank at "..rating);last=final
	end
	local function near(a,b) return math.abs(a-b)<1e-6 end
	assert(near(Matches.cupStrength(1,1000),1) and near(Matches.cupStrength(5,1000),2) and near(Matches.cupStrength(7,1000),2.35),"a newcomer's bracket is harder than it was")
	assert(AI.between(1).Reaction==AI.LEVELS.easy.Reaction and AI.between(2).Reaction==Config.AI.Reaction,"easy, normal")
	local edge=H.load("Shared/Rivals").EDGE
	assert(Matches.cupStrength(5,1000,"Sand")<2 and Matches.cupStrength(5,1000,"GentleFist")>2,"a kit's own weight is not counted")
	local sum,n=0,0
	for _,v in edge do sum+=v;n+=1 end
	assert(n==8 and math.abs(sum/n)<=10,"the eight weights do not balance out: the whole ladder would shift")
	assert(Matches.cupStrength(7,1900)>3,"an ANBU's final is not hard")
end)

-- (27/12, DEV, the DESIGN's page: he fights when he wants to, he watches the one he wants to)
test("he chooses: his own match before the others of his round, any of theirs to watch; the rest is settled when he is through",function()
	local m,player=fresh({Legion={GentleFist=.9}})
	send(m,player,"CupStart",{player="Leaf"}) -- seat 5: the third match
	local s=m.sessions[player]
	local own=last(player).cup.own
	assert(own.match==3 and own.foe==6 and own.line=="Fast is a start. Let's see if it lasts." and not last(player).cup.next.mine,"his own match is not told")
	-- nothing to settle before he has fought; nothing that cannot be played
	send(m,player,"CupOthers");assert(next(s.cup.winners)==nil and s.phase=="Bracket","the others are decided before he has fought")
	for _,bad in {0,5,7,8,-1,2.5,0/0,1/0,"3",true,{}} do send(m,player,"CupFight",{match=bad});assert(s.phase=="Bracket" and s.cup.match==1,"it plays "..tostring(bad)) end
	-- one of theirs, the last of the round, watched; then his own, the first still to be decided not being his
	send(m,player,"CupFight",{match=4});assert(s.phase=="Duel" and s.spectate and s.human.fighterId=="Mirage" and s.bot.fighterId=="Copycat" and s.cupMatch==4,"not the one he asked for")
	finish(m,player,true);send(m,player,"CupBracket");assert(s.phase=="Bracket" and s.cup.winners[4]==7 and s.cup.match==1 and last(player).cup.next.match==1,"the bracket goes on from the wrong match")
	send(m,player,"CupFight",{match=4});assert(s.phase=="Bracket","played twice")
	send(m,player,"CupFight",{match=3});assert(s.phase=="Duel" and not s.spectate and s.human.fighterId=="Leaf" and s.bot.fighterId=="Flashstep","not his own")
	send(m,player,"CupOthers");assert(s.phase=="Duel" and s.cup.winners[1]==nil,"settled in the middle of his duel")
	finish(m,player,true);send(m,player,"CupBracket")
	assert(s.cup.winners[3]==5 and s.cup.winners[1]==nil and s.cup.winners[2]==nil and s.cup.match==1,"what he has not watched is decided by itself")
	own=last(player).cup.own;assert(own.match==6 and own.foe==7,"his semi-final: "..tostring(own.match).." "..tostring(own.foe))
	-- through: the two others of that round, at once, and nothing of the next
	local sent=#inbox[player]
	send(m,player,"CupOthers");assert(s.cup.winners[1]==1 and s.cup.winners[2]~=nil and s.cup.skipped[1] and s.cup.winners[5]==nil and s.cup.winners[6]==nil and s.cup.match==5 and #inbox[player]==sent+1 and last(player).phase=="Bracket","the others are not settled")
	send(m,player,"CupOthers");assert(#inbox[player]==sent+1,"told twice")
	-- his semi-final before theirs, lost: all the rest is decided, the match before his too
	send(m,player,"CupFight",{match=6});assert(s.phase=="Duel" and not s.spectate);finish(m,player,false);send(m,player,"CupBracket")
	local cup=last(player).cup
	assert(cup.out and cup.over and cup.eliminatedIn=="SEMI-FINAL" and cup.winners[5] and cup.winners[6]==7 and cup.winners[7] and cup.champion==cup.winners[7] and cup.own==nil,"the bracket is not played out")
	send(m,player,"CupOthers");assert(last(player).cup==cup,"settled once it is over")
end)
test("a final: nobody is known before the other half is done; won, there is nothing after it",function()
	local m,player=fresh()
	send(m,player,"CupStart",{player="Legion"}) -- seat 1
	local s=m.sessions[player]
	for _,match in {1,5} do
		send(m,player,"CupFight",{match=match});assert(s.phase=="Duel" and not s.spectate,"match "..match);finish(m,player,true);send(m,player,"CupBracket")
		if match==1 then assert(last(player).cup.own.match==5 and last(player).cup.own.foe==nil and last(player).cup.own.line==nil,"his next rival is known too soon") end
		send(m,player,"CupFight",{match=if match==1 then 5 else 7});assert(s.phase=="Bracket","he fights nobody")
		send(m,player,"CupOthers")
	end
	local own=last(player).cup.own;assert(own.match==7 and own.foe==s.cup.winners[6] and type(own.line)=="string")
	send(m,player,"CupFight",{match=7});finish(m,player,true);send(m,player,"CupBracket");assert(s.phase=="Champion" and last(player).cup.own==nil and last(player).cup.champion==1)
end)
-- (Security review 04/11, finding 1) the cup's arena builds share the
-- roster's 0.8 s gap: CupFight right after CupStart is dropped.
test("cup actions are gated like the roster's: no arena rebuilt in a burst",function()
	local m,player=fresh()
	local s=m.sessions[player]
	s.bucket.tokens=100
	m:request(player,{action="CupStart",epoch=s.epoch,player="Lion"})
	assert(s.cup and s.phase=="Bracket","the cup did not start")
	local epoch=s.epoch
	m:request(player,{action="CupFight",epoch=s.epoch})
	assert(s.epoch==epoch and s.phase=="Bracket","CupFight inside the gap built an arena")
	s.lastLifecycle=-10
	m:request(player,{action="CupFight",epoch=s.epoch})
	assert(s.phase=="Duel","CupFight after the gap did nothing")
end)

test("odds: the engine's table covers the 56 ordered pairs and stays between 10 and 90 %",function()
	local odds=H.load("Server/CupOdds")
	local T=Tournament.new(nil,odds)
	local n=0
	for _,x in Tournament.Seats do for _,y in Tournament.Seats do if x~=y then
		local p=T:chance(x,y);n+=1
		assert(p>=.1 and p<=.9,x.." vs "..y.." "..p)
		assert(math.abs(p+T:chance(y,x)-1)<.21,"asymmetric "..x.." "..y)
	end end end
	assert(n==56)
end)

-- (27/11, the OUTILLEUR's human robot) the finalist's prize is shown
test("a lost final says what it gave: RUNNER-UP, its mastery and Ryō",function()
	local Cup=H.load("Client/CupScreen")
	local line=Cup.outLine({out=true,reward={amount=60,ryo=150}})
	assert(string.find(line,"RUNNER-UP",1,true) and string.find(line,"+60 XP",1,true) and string.find(line,"+150 RYŌ",1,true),"the finalist's line: "..line)
	assert(Cup.outLine({out=true})=="Out this time. Come back sharper.","out earlier")
	assert(Cup.outLine({over=true})=="","the champion's bracket")
end)

print(("Tournament: %d passed"):format(passed))
