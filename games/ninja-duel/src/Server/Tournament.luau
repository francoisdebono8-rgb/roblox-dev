-- The Prodigy Tournament against the AI (roadmap 04/11, step 2): the eight
-- prodigies of the beta in a bracket of eight, each once (the Chunin exam
-- finals). The player picks his fighter; the seven others take the seven other
-- places. Quarter-finals, semi-finals, final, each match first to two.
--  * His matches are ordinary local duels (Matches:start), the AI a little
--    stronger each round (Server/BuildPresets tiers, where the fighter has one).
--  * The AI-vs-AI matches are played for real in the arena with an autopilot
--    on the first fighter (as the Studio dev tools do), watched from a
--    spectator lens (snapshot `spectate`); SKIP decides one at once from the
--    matchup's win rate measured on the engine (Server/CupOdds: thousands of
--    headless AI-vs-AI fights), so a skipped match is not a coin toss.
--  * Between matches, the bracket (phase "Bracket"). He loses: the rest of
--    the bracket is decided the same way, to show who won. He wins the final:
--    phase "Champion".
-- Client: Client/CupScreen (bracket, spectator banner, champion card).
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Fighters=require(Shared.Fighters)
local BetaRoster=require(Shared.BetaRoster)
local Exam=require(Shared.Exam)
-- (19/11, vague 2 DEV 5) A tournament started while the week's exam is open
-- is an attempt at it (Server/WeeklyExam): each of his matches adds to its
-- score, the end sends it; the champion card shows it (view `exam`).
local function weekly() return require(script.Parent.WeeklyExam).get() end
local Tournament={};Tournament.__index=Tournament

-- The pairings of the quarter-finals (seats 1-2, 3-4, 5-6, 7-8):
-- Naruto–Neji and Sasuke–Gaara (the exam's finals), Lee–Minato (speed
-- against speed), Itachi–Kakashi (Sharingan against Sharingan).
Tournament.Seats={"Legion","GentleFist","Lion","Sand","Leaf","Flashstep","Mirage","Copycat"}
Tournament.RoundNames={"QUARTER-FINAL","SEMI-FINAL","FINAL"}
-- The AI in the player's matches, by round (a tier the fighter's skill tree
-- offers; none: his base kit).
Tournament.Tiers={"Medium","Hard","Boss"}
-- (23/11, step 4, DEC-048: « le tournoi où l'on s'inscrit avec des points de
-- kit ») He enters with his kit and a build of the cup's budget, the same for
-- everyone (DEC-039): every node of the tree is open to him, his points are
-- the budget, not his mastery. The techniques and the awakening are nodes too
-- (Learn*, gated): what he brings is his choice. Without a choice, his own
-- build if it fits, else the kit's objects and learnings first, then the
-- ranked preset of the bracket, the AI's Boss build and the tree's order, as
-- far as the budget goes.
Tournament.Bracket="Advanced"
local function SkillBuilds() return require(script.Parent.SkillBuilds) end
function Tournament.everything(fighter)
	local set={}
	local tree=SkillBuilds().tree(fighter)
	for _,node in (tree and tree.Nodes) or {} do set[node.Id]=true end
	return set
end
function Tournament.admit(fighter,nodes)
	if type(nodes)~="table" or #nodes>64 then return nil,"Invalid build" end
	for _,id in nodes do if type(id)~="string" then return nil,"Invalid build" end end
	return SkillBuilds().admit(Tournament.Bracket,fighter,nodes,Tournament.everything(fighter),{gated=true,allowClosed=true})
end
function Tournament.defaultBuild(fighter,own)
	-- (27/11, the OUTILLEUR's human robot: « NEW TOURNAMENT a donné YOUR BUILD
	-- 0 / 100 ») his own build when it has nodes; an empty one is no build
	if type(own)=="table" and #own>0 and Tournament.admit(fighter,own) then return table.clone(own) end
	local tree=SkillBuilds().tree(fighter)
	local nodes={}
	local function try(id)
		if table.find(nodes,id) then return end
		table.insert(nodes,id)
		if not Tournament.admit(fighter,nodes) then table.remove(nodes) end
	end
	local Presets=require(script.Parent.BuildPresets)
	for _,node in (tree and tree.Nodes) or {} do if node.Item then try(node.Id) end end
	for _,id in Presets.ranked(fighter,Tournament.Bracket) or {} do try(id) end
	-- (a kit without a ranked preset: the AI's strongest choices, then the tree's order)
	for _,id in Presets.ai(fighter,"Boss") or {} do try(id) end
	for _,node in (tree and tree.Nodes) or {} do try(node.Id) end
	return nodes
end
-- A word before the match (original lines, by fighter, then for the story's
-- own pairs).
Tournament.Lines={
	Legion="I'm not losing to anybody here. Believe it!",
	GentleFist="The outcome was decided before you stepped in.",
	Lion="Get out of my way. I have someone to catch up with.",
	Sand="The sand already knows where you will fall.",
	Leaf="Hard work beats genius. Let me prove it!",
	Flashstep="Blink and it is over. Try not to blink.",
	Mirage="You see the blow. You do not see the one behind it.",
	Copycat="Show me something new. I'll take it with me.",
}
Tournament.Rivals={
	["Legion|GentleFist"]={"Fate? I'll knock that word right out of you!","Then come and fail, like you were always going to."},
	["Lion|Sand"]={"Show me what that sand of yours can really do.","It is already around your feet."},
	["Leaf|Flashstep"]={"My youth is faster than your flash!","Fast is a start. Let's see if it lasts."},
	["Mirage|Copycat"]={"You copy what you see. So see this.","I've seen enough not to blink."},
}

function Tournament.new(matches,odds)
	local self=setmetatable({matches=matches,odds=odds,rng=Random.new()},Tournament)
	if not self.odds then
		local ok,table_=pcall(function() return require(script.Parent.CupOdds) end)
		self.odds=if ok then table_ else {}
	end
	return self
end
-- Match m (1..7): the two seats it opposes (nil while a feeder is undecided).
function Tournament.pair(cup,m)
	if m<=4 then return 2*m-1,2*m end
	if m==5 then return cup.winners[1],cup.winners[2] end
	if m==6 then return cup.winners[3],cup.winners[4] end
	return cup.winners[5],cup.winners[6]
end
function Tournament.roundOf(m) return if m<=4 then 1 elseif m<=6 then 2 else 3 end
-- (27/12, DEV, the DESIGN's page: he fights when he wants to, and watches the ones he wants to)
-- The first match that is still to be decided.
function Tournament.following(cup)
	for m=1,7 do if not cup.winners[m] then return m end end
	return 7
end
-- His own next match, whoever plays before him, and the other's seat (nil: nobody knows yet who it is).
function Tournament.own(cup)
	if cup.out then return nil end
	for m=1,7 do
		if not cup.winners[m] then
			local a,b=Tournament.pair(cup,m)
			if a==cup.me or b==cup.me then return m,(if a==cup.me then b else a) end
		end
	end
	return nil
end
-- Whether he has won his match of that round.
function Tournament.through(cup,round)
	for m=1,7 do if Tournament.roundOf(m)==round and cup.winners[m]==cup.me then return true end end
	return false
end
-- How likely the fighter on seat a beats the one on seat b (the engine's own
-- AI-vs-AI record; even when unknown).
function Tournament:chance(x,y)
	local row=self.odds[x]
	local p=row and row[y]
	if type(p)~="number" then
		local back=self.odds[y] and self.odds[y][x]
		p=if type(back)=="number" then 1-back else .5
	end
	return math.clamp(p,.1,.9)
end
function Tournament:decide(cup,m)
	local a,b=Tournament.pair(cup,m)
	local win=if self.rng:NextNumber()<self:chance(cup.seats[a],cup.seats[b]) then a else b
	cup.winners[m]=win
	cup.skipped[m]=true
	return win
end
function Tournament:line(x,y)
	local pair=Tournament.Rivals[x.."|"..y]
	if pair then return pair[1],pair[2] end
	local back=Tournament.Rivals[y.."|"..x]
	if back then return back[2],back[1] end
	return Tournament.Lines[x],Tournament.Lines[y]
end
-- What the client draws: the seats, the winners so far, the next match.
function Tournament:view(cup)
	local m=cup.match
	local a,b=Tournament.pair(cup,m)
	local next_=nil
	if not cup.over and a and b then
		local la,lb=self:line(cup.seats[a],cup.seats[b])
		next_={match=m,round=Tournament.roundOf(m),roundName=Tournament.RoundNames[Tournament.roundOf(m)],a=a,b=b,
			mine=(a==cup.me or b==cup.me),lineA=la,lineB=lb}
	end
	local mine,foe=Tournament.own(cup)
	return {seats=table.clone(cup.seats),me=cup.me,winners=table.clone(cup.winners),skipped=table.clone(cup.skipped),
		-- (27/12) his own next match: {match, foe (a seat), line (what the other says before it)}
		own=if mine then {match=mine,foe=foe,line=if foe then (select(2,self:line(cup.seats[cup.me],cup.seats[foe]))) else nil} else nil,
		next=next_,over=cup.over==true,champion=cup.champion,out=cup.out,eliminatedIn=cup.eliminatedIn,
		-- (DEC-040) what the cup gave his kit: {amount (mastery), ryo}
		reward=cup.reward and {amount=cup.reward.amount,ryo=cup.reward.ryo} or nil,
		-- (19/11, DEV 5) the week's exam: `examName` while this tournament
		-- counts for it, `exam` its result once over {name,score,best,improved,passed}
		examName=cup.exam and cup.exam.name or nil,exam=cup.examResult,
		-- (24/12, DEC-070) won: whether its host fights him now (Shared/Story)
		host=cup.host,
		-- (23/11, DEC-048) the build he entered with: {nodes, spent, budget}
		build=cup.build and {nodes=table.clone(cup.build.nodes),spent=cup.build.spent,budget=cup.build.budget} or nil}
end
function Tournament:send(player,s,phase)
	s.phase=phase or "Bracket"
	self.matches:send(player,{phase=s.phase,epoch=s.epoch,cup=self:view(s.cup)})
end

-- ------------------------------------------------------------ flow
-- Returns whether it started, or false and why (in the player's words).
Tournament.NOT_LEARNED="KIT NOT LEARNED YET — TRY IT IN PRACTICE"
function Tournament:start(player,fighter,nodes)
	local m=self.matches
	if type(fighter)~="string" or not table.find(BetaRoster,fighter) or not Fighters[fighter] then return false,"CHOOSE A NINJA" end
	-- (DEC-037) the player's fighter in the cup: a learned kit.
	local Progression=require(script.Parent.Progression)
	if not Progression.owns(player,fighter) then return false,Tournament.NOT_LEARNED end
	-- (23/11, DEC-048) his build for the cup, within its budget; (27/11) an
	-- empty build is no build: the kit's default
	local spec=Progression.kitSpec(player,fighter)
	if nodes==nil or (type(nodes)=="table" and #nodes==0) then nodes=Tournament.defaultBuild(fighter,spec and spec.nodes) end
	local kit,why=Tournament.admit(fighter,nodes)
	if not kit then return false,why or "THIS BUILD CANNOT ENTER" end
	local s=m:session(player)
	if s.online then return false end
	m:destroy(s)
	local seats=table.clone(Tournament.Seats)
	local cup={seats=seats,me=table.find(seats,fighter),winners={},skipped={},match=1,over=false,
		build={nodes=table.clone(nodes),spent=kit.spent,budget=kit.budget,bracket=Tournament.Bracket,ninja=spec and spec.ninja}}
	local ok,attempt=pcall(function() return weekly():attempt() end)
	cup.exam=if ok then attempt else nil
	s.cup=cup
	s.epoch+=1
	self:send(player,s)
	-- (27/12) his stadium, while he looks at the table
	m:prepareStage(s)
	return true
end
-- The next match: his own (a duel), or the AI's (watched). `match` (27/12): that one, if it can be played now.
function Tournament:fight(player,match)
	local m=self.matches
	local s=m:session(player)
	local cup=s.cup
	if not cup or cup.over or s.phase~="Bracket" then return end
	if match~=nil then
		if type(match)~="number" or match%1~=0 or match<1 or match>7 or cup.winners[match] then return end
		local one,other=Tournament.pair(cup,match)
		if not one or not other then return end
		cup.match=match
	end
	local a,b=Tournament.pair(cup,cup.match)
	if not a or not b then return end
	local mine=a==cup.me or b==cup.me
	local options=nil
	local first,second
	if mine then
		first=cup.seats[cup.me];second=cup.seats[if a==cup.me then b else a]
		local tier=Tournament.Tiers[Tournament.roundOf(cup.match)]
		options={bracket=cup.build and cup.build.bracket}
		if cup.build then options.player={nodes=table.clone(cup.build.nodes),unlocked=Tournament.everything(first),gated=true,ninja=cup.build.ninja} end
		if tier and require(script.Parent.BuildPresets).ai(second,tier) then options.bot={preset=tier} end
	else
		first=cup.seats[a];second=cup.seats[b]
	end
	-- (DEC-036) Known before the bodies are built: a match he only watches is
	-- two prodigies, his own is fought in his avatar.
	s.spectate=if mine then nil else true
	local ok=m:start(player,first,second,false,options)
	if not ok and options then ok=m:start(player,first,second,false,nil) end
	if not ok then return end
	s.cup=cup;s.cupMatch=cup.match;s.cupResolved=false
	s.cupFoughtAt=if mine then os.clock() else nil
	if not mine then
		-- The first fighter is the autopilot's; the player only watches.
		local AI=require(script.Parent.AI)
		s.autopilot=true;s.spectate=true
		s.cupPilot=AI.new(s.combat,s.human,(player.UserId%100000)+cup.match*7)
	else
		s.autopilot=nil;s.spectate=nil;s.cupPilot=nil
	end
	-- (B1) his own matches get stronger round by round (easy, normal, hard);
	-- a watched match is two bots at the same level.
	if m.aiLevel then s.ai=require(script.Parent.AI).new(s.combat,s.bot,(player.UserId%100000)+s.epoch,m.aiLevel(s)) end
	m:snapshot(player,s)
end
-- SKIP: an AI-vs-AI match decided at once (from the bracket or while watching).
function Tournament:skip(player)
	local m=self.matches
	local s=m:session(player)
	local cup=s.cup
	if not cup or cup.over then return end
	-- (Audit 04/11) the K.O. on screen is the result: no reroll over it.
	if s.finishing or s.phase=="Result" then return end
	local a,b=Tournament.pair(cup,cup.match)
	if not a or not b or a==cup.me or b==cup.me then return end
	if s.phase=="Duel" or s.phase=="Result" then m:destroy(s) end
	self:decide(cup,cup.match)
	self:advance(player,s)
end
-- (27/12, the DESIGN's page: « les autres matchs se règlent dessous ») The others' matches of the rounds he is through with,
-- decided at once: those he wanted to see, he has watched. Nothing of his, nothing of a round he still has to fight in.
function Tournament:others(player)
	local s=self.matches:session(player)
	local cup=s.cup
	if not cup or cup.over or cup.out or s.phase~="Bracket" then return false end
	local did=false
	for m=1,7 do
		local a,b=Tournament.pair(cup,m)
		if not cup.winners[m] and a and b and a~=cup.me and b~=cup.me and Tournament.through(cup,Tournament.roundOf(m)) then self:decide(cup,m);did=true end
	end
	if not did then return false end
	cup.match=Tournament.following(cup)
	self:send(player,s)
	return true
end
-- A match of the cup has its result (Matches:update calls this once).
function Tournament:matchOver(player,s)
	local cup=s.cup
	if not cup or s.cupResolved or s.cupMatch~=cup.match then return end
	s.cupResolved=true
	local a,b=Tournament.pair(cup,cup.match)
	local mine=a==cup.me or b==cup.me
	local winnerSeat
	if mine then
		local other=if a==cup.me then b else a
		winnerSeat=if s.winner=="PlayerFighter" then cup.me else other
	else
		-- PlayerFighter is the first fighter of the pair (seat a).
		winnerSeat=if s.winner=="PlayerFighter" then a else b
	end
	cup.winners[cup.match]=winnerSeat
	-- (19/11, DEV 5) his match, for the week's exam: won, rounds lost, health
	-- kept, time fought
	if mine and cup.exam then
		local human=s.human
		local health=if human and human.def and human.def.Health and human.def.Health>0 then (human.health or 0)/human.def.Health else 0
		local lost=s.wins and s.bot and s.wins[s.bot.id] or 0
		require(script.Parent.WeeklyExam).match(cup.exam,winnerSeat==cup.me,lost,health,if s.cupFoughtAt then os.clock()-s.cupFoughtAt else 0)
	end
	-- (the lens stays the spectator's until the bracket comes back)
	s.cupPilot=nil
	if mine and winnerSeat~=cup.me then
		cup.out=true;cup.eliminatedIn=Tournament.RoundNames[Tournament.roundOf(cup.match)]
		-- (DEC-040) a lost final: the finalist's mastery and Ryō
		if cup.match==7 then cup.reward=require(script.Parent.Progression).cupEnded(player,cup.seats[cup.me],false) end
	end
	s.cupAdvanceReady=true
end
-- The bracket's end: out, its rest is decided (who won); the attempt at the
-- week's exam is sent once (19/11, DEV 5). True when there is a champion.
function Tournament:settle(player,cup)
	if cup.out then
		-- (from the first: he may have fought before the others of his round)
		for m=1,7 do if not cup.winners[m] then cup.match=m;self:decide(cup,m) end end
	end
	if not cup.winners[7] then return false end
	cup.over=true
	cup.champion=cup.winners[7]
	if cup.exam and not cup.examResult then
		local ok,result=pcall(function() return weekly():submit(player,cup.exam,cup.champion==cup.me) end)
		cup.examResult=if ok then result else nil
	end
	return true
end
-- After a result or a skip: the next match, or the end.
function Tournament:advance(player,s)
	local cup=s.cup
	s.cupAdvanceReady=false
	if self:settle(player,cup) then
		if cup.champion==cup.me then
			-- (14/11) his face on Konoha's cliff, on every server (with the
			-- week's exam on, the cliff is the exam's: Server/WeeklyExam)
			if not Exam.config().Enabled then pcall(function() require(script.Parent.ChampionCliff).champion(player) end) end
			-- (DEC-040) the champion's bonus to his kit, and his Ryō
			if not cup.reward then cup.reward=require(script.Parent.Progression).cupEnded(player,cup.seats[cup.me],true) end
			-- (26/11, passe 3; 24/12, DEC-070) this week's bracket won: its host
			-- waits for him (Shared/Story), unless he beat him already this week
			if not cup.story then
				cup.story=true
				pcall(function()
					local P=require(script.Parent.Progression)
					P.storyExam(player)
					local story=P.story(player)
					cup.host=story~=nil and story.final.open==true
				end)
			end
			s.epoch+=1
			s.autopilot=nil;s.spectate=nil;s.cupPilot=nil
			self.matches:destroy(s)
			return self:send(player,s,"Champion")
		end
	else
		cup.match=Tournament.following(cup)
	end
	s.epoch+=1
	s.autopilot=nil;s.spectate=nil;s.cupPilot=nil
	self.matches:destroy(s)
	self:send(player,s,"Bracket")
end
function Tournament:leave(player)
	self.matches:selection(player)
end

-- Requests that belong to the cup; true when handled.
-- (Security review 04/11, finding 1) CupStart, CupFight, CupSkip and
-- CupLeave build or tear down a whole arena: they share the roster's 0.8 s
-- lifecycle gap (one client could otherwise rebuild it ~13 times a second).
local LIFECYCLE={CupStart=true,CupFight=true,CupSkip=true,CupLeave=true}
function Tournament:request(player,s,action,payload)
	if LIFECYCLE[action] then
		local clock=os.clock()
		if clock-(s.lastLifecycle or -10)<0.8 then return true end
		s.lastLifecycle=clock
	end
	if action=="CupStart" then
		-- (Audit 04/11) and NEW TOURNAMENT once one is over (champion or out).
		-- (23/12, the playtest F210: knocked out, he had to leave, walk back and
		-- fill his entry again) TRY AGAIN on that very page: this bracket is
		-- closed (its attempt sent), a new one opens with the build he entered with
		local again=s.cup and s.cup.out and not s.cup.over and s.phase=="Result" and s.cupResolved
		if again then
			self:settle(player,s.cup)
			if payload.nodes==nil and s.cup.build then payload.nodes=table.clone(s.cup.build.nodes) end
		end
		if (s.phase=="Selection" and not s.cup) or (s.cup and s.cup.over) then
			-- (27/11, the OUTILLEUR's human robot: a locked kit, « la page
			-- d'entrée s'est fermée, rien ne se passe ») a refusal says why
			local ok,why=self:start(player,payload.player,payload.nodes)
			if not ok and why then self.matches:selection(player,self.matches.refusal(why)) end
		end
		return true
	end
	if not s.cup then return false end
	if action=="CupFight" then self:fight(player,payload.match);return true end
	if action=="CupOthers" then self:others(player);return true end
	if action=="CupSkip" then self:skip(player);return true end
	if action=="CupBracket" then
		if s.phase=="Result" and s.cupResolved then self:advance(player,s) end
		return true
	end
	if action=="CupLeave" then self:leave(player);return true end
	-- No rematch inside a cup: the result screen continues the bracket.
	if action=="Rematch" then return true end
	-- Watching: the player's own inputs drive nothing.
	if s.spectate and s.phase=="Duel" then return true end
	return false
end
-- Matches:update, every frame: the autopilot of a watched match, the result.
function Tournament:update(player,s,now)
	if not s.cup then return end
	if s.cupPilot and s.phase=="Duel" and not s.finishing and not (s.introUntil and now<s.introUntil) then
		if s.cupPilot.actor~=s.human then s.cupPilot=require(script.Parent.AI).new(s.combat,s.human,player.UserId%100000) end
		s.cupPilot:update(now)
	end
	if s.phase=="Result" and not s.cupResolved then self:matchOver(player,s) end
end
return Tournament
