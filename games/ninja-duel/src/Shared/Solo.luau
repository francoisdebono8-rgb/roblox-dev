-- The things to do alone in Konoha (21/11, étape 3 DEV 4, DEC-047; François
-- after playing: « il n'y a rien à faire dans le village s'il n'y a personne,
-- à part spammer »).
--   RACE       the rooftop race: from the start post at THE ROOFTOPS, ten
--              rings on the roofs of the market streets, in order, against
--              the clock. The best time goes on the board (Server/Leaderboards
--              "Rooftops", fastest first) and earns ROOFTOP RUNNER.
--   TARGETS    the kunai targets: eight boards down the market lane, every
--              one hit, as fast as possible (a miss costs a second).
--   TRAINING   the dummy of Training Ground Three (Server/Tutorial): each step
--              of his kit done there pays.
--   CHALLENGE  an inspiration who waits in a street of the village: beat him
--              where he stands (Server/SoloPlay).
--   ANYWHERE   a duel asked while walking is fought in the nearest free place
--              of the village (Server/Matches.nearSite), not in the stadium.
-- Everything pays mastery to the kit he has chosen (when he owns it), up to
-- a day's share (DayCap): the profile's record `solo` (Server/ProfileSchema,
-- command soloRecord). Pure: the server's rules, the client's view, the suite.
-- Places are in the plan's base studs (Shared/KonohaLayout, x z and the height
-- y over the ground); Solo.world turns them into the world's.
local HubMap=require(script.Parent.HubMap)
local PlayTexts=require(script.Parent.PlayTexts)

local Solo={}
local S=HubMap.Scale or 1

-- A base position (x, y, z) in the world.
function Solo.world(x,y,z) return HubMap.Origin+Vector3.new(x,y,z)*S end

-- ------------------------------------------------------------------ the race
-- rings: {x, top, z}: the roof (or deck) top each stands on, in order.
Solo.Race={
	start={44,0,122},          -- the start post, at THE ROOFTOPS
	startReach=10,             -- he starts within this of the post
	radius=7,                  -- a ring is passed within (across, base studs)
	above=8,                   -- and up to this over its roof
	countdown=3,               -- 3, 2, 1, GO (s)
	-- (22/11) the medals, from the OUTILLEUR's robot (22.3 and 23.5 s, a run
	-- that knows the route and misses nothing): gold asks for nearly that
	-- (19/12) the village 1.5 times bigger, the runs the root of it faster: the times x the root
	medals={{id="gold",name="GOLD",time=math.floor(27*math.sqrt(HubMap.Grow or 1)+.5)},{id="silver",name="SILVER",time=math.floor(34*math.sqrt(HubMap.Grow or 1)+.5)},
		{id="bronze",name="BRONZE",time=math.floor(45*math.sqrt(HubMap.Grow or 1)+.5)}},
	limit=240,                 -- given up after (s)
	maxAcross=90*math.sqrt(HubMap.Grow or 1), -- world studs a second across, at most (more: a teleport)
	late=.5,                   -- and what he may be late by: this many seconds of it at once (raceStep)
	rings={
		{60,10,104},           -- the rooftops' deck
		{71.6,15,74},          -- the townhouse over the market lane
		{99.5,22,91},          -- the walkway block
		{130.5,15,89},         -- across the north lane
		{160,15,106},          -- the shops in the middle
		{155.9,22,134.5},      -- up the tank house
		{130.5,15,170.4},      -- back west over the cross lane
		{99.5,15,170.5},
		{71.6,15,165.5},
		{36,13,136},           -- home: the rooftops' last deck
	},
}
-- (23/11, tools/village/konoha_village.py) the village is generated for the
-- run over its roofs and draws its own race: a loop from THE ROOFTOPS' decks
-- over the market roofs and back another way, a ring every tenth of it. Its
-- rings and medals replace the hand-placed ones above (kept for a plan that
-- has no race).
do
	local ok,Layout=pcall(require,script.Parent.KonohaLayout)
	local race=ok and type(Layout)=="table" and Layout.Race
	if race and race.rings and #race.rings==10 then
		local rings={}
		for i,r in race.rings do rings[i]={r[1],r[2],r[3]} end
		Solo.Race.rings=rings
		-- (21/12) the plan's village has its own post, throw lane and boards
		local mine=Layout.Solo
		if mine then
			Solo.Race.start=mine.start;Solo.Race.place=mine.racePlace
		end
		if race.medals then
			Solo.Race.medals={
				{id="gold",name="GOLD",time=race.medals.gold},
				{id="silver",name="SILVER",time=race.medals.silver},
				{id="bronze",name="BRONZE",time=race.medals.bronze},
			}
		end
	end
end
-- (23/12, DEV, the playtest: the start post stood inside a house, the rings
-- over roofs that are gone) In the round village, its own (Shared/RoundVillage).
local Round
do
	local ok,R=pcall(require,script.Parent.RoundVillage)
	local okV,Village=pcall(require,script.Parent.VillageMap)
	if ok and R.on and not (okV and type(Village)=="table" and Village.on) then Round=R end
end
-- world studs -> this module's base studs
local function base(p)
	local q=(Vector3.new(p[1],p[2],p[3])-HubMap.Origin)/S
	return {q.X,q.Y,q.Z}
end
if Round then
	Solo.Race.start=base(Round.Race.start);Solo.Race.place=Round.Race.place;Solo.Race.side=Round.Race.side
	local rings={}
	for i,r in Round.Race.rings do rings[i]=base(r) end
	Solo.Race.rings=rings
end
-- The world position of ring i (its centre, a little over the roof).
function Solo.ring(i)
	local r=Solo.Race.rings[i]
	return r and Solo.world(r[1],r[2]+3,r[3])
end
function Solo.startPost() local p=Solo.Race.start;return Solo.world(p[1],if Round then p[2] else 0,p[3]) end
-- The route's length across (world studs): the start, ring to ring.
function Solo.raceLength()
	local total,last=0,Solo.startPost()
	for i in Solo.Race.rings do
		local at=Solo.ring(i)
		total+=(Vector3.new(at.X,0,at.Z)-Vector3.new(last.X,0,last.Z)).Magnitude
		last=at
	end
	return total
end
-- The fastest a run can honestly be (s): the route at a speed no walker has.
function Solo.raceFloor() return Solo.raceLength()/(60*math.sqrt(HubMap.Grow or 1)) end
-- The medal of a race time (seconds), or nil: {id, name, time}.
function Solo.medal(seconds)
	for _,m in Solo.Race.medals do if seconds<=m.time then return m end end
	return nil
end
-- Whether `pos` (a world position: the body's root) passes ring i; with `from`, where he
-- was seen just before, whether he passed it on the way (at a run a ring is half a second
-- wide: a hiccup of his line jumped over it).
function Solo.inRing(i,pos,from)
	local r=Solo.Race.rings[i]
	if not r then return false end
	local at=Solo.world(r[1],r[2],r[3])
	if from then
		local dx,dz=pos.X-from.X,pos.Z-from.Z
		local long=dx*dx+dz*dz
		if long>1e-4 then pos=from:Lerp(pos,math.clamp(((at.X-from.X)*dx+(at.Z-from.Z)*dz)/long,0,1)) end
	end
	local across=(Vector3.new(pos.X,0,pos.Z)-Vector3.new(at.X,0,at.Z)).Magnitude
	local up=pos.Y-at.Y
	return across<=Solo.Race.radius*S and up>=-1 and up<=Solo.Race.above*S
end
-- A new run, started at `now` (the clock starts after the countdown).
function Solo.newRun(now,pos)
	return {kind="race",at=now+Solo.Race.countdown,next=1,last=pos,lastAt=now,room=Solo.Race.maxAcross*Solo.Race.late}
end
-- One sample of a run: the body at `pos` at `now`. Returns what happened:
-- "ring" (index), "finish" (time, s), "fail" (why), nil.
function Solo.raceStep(run,pos,now)
	if run.done then return nil end
	if now<run.at then
		-- the countdown: he waits at the post
		if (Vector3.new(pos.X,0,pos.Z)-Vector3.new(Solo.startPost().X,0,Solo.startPost().Z)).Magnitude>Solo.Race.startReach*S*1.5 then
			run.at=now+Solo.Race.countdown
		end
		run.last,run.lastAt=pos,now
		return nil
	end
	local dt=now-run.lastAt
	local from=run.last
	if dt>.04 then
		local across=(Vector3.new(pos.X,0,pos.Z)-Vector3.new(run.last.X,0,run.last.Z)).Magnitude
		-- (23/12, seen in Studio on a loaded Mac: an honest run « OFF COURSE » at its fourth ring)
		-- His place reaches the server late when his phone or his line hiccups, then all at
		-- once: 0.3 s was enough to look like a teleport. What he did not use of the last
		-- moments is still his. Over the run he goes no faster than before.
		local most=Solo.Race.maxAcross
		run.room=math.min(run.room or 0,most*Solo.Race.late)+most*dt-across
		if run.room<0 then run.done=true;return "fail","teleport" end
		run.last,run.lastAt=pos,now
	end
	if now-run.at>Solo.Race.limit then run.done=true;return "fail","time" end
	if Solo.inRing(run.next,pos,from) then
		local i=run.next
		run.next+=1
		if run.next>#Solo.Race.rings then
			run.done=true
			local time=now-run.at
			if time<Solo.raceFloor() then return "fail","floor" end
			return "finish",time
		end
		return "ring",i
	end
	return nil
end

-- ------------------------------------------------------------------ the targets
-- boards: {x, y, z}: each board's centre (y over the ground), facing the mark.
Solo.Targets={
	mark={30,0,56},            -- the throw mark, at the market lane's mouth
	reach=36,                  -- he throws from within this of the mark
	-- (19/12) the boards and their distances grew with the village (HubMap.Grow)
	radius=1.6*(HubMap.Grow or 1), -- a board is hit within this of its centre (world)
	range=90*(HubMap.Grow or 1),   -- a kunai flies this far (world)
	gap=.3,                    -- one throw every
	miss=1,                    -- a miss costs (s)
	limit=60,                  -- given up after (s)
	countdown=3,
	boards={
		{46,5,56.5},{52,8,54.5},{58,4,57.5},{64,9,55},
		{70,6,57},{76,3.5,54.5},{82,10,56},{88,6,55.5},
	},
}
-- (21/12) in the village of François's plan: up the quiet lane by the warehouses
do
	local ok,Layout=pcall(require,script.Parent.KonohaLayout)
	local mine=ok and type(Layout)=="table" and Layout.Solo
	if mine then
		Solo.Targets.mark=mine.mark;Solo.Targets.boards=mine.boards;Solo.Targets.place=mine.targetsPlace
	end
end
if Round then
	Solo.Targets.mark=base(Round.Targets.mark);Solo.Targets.place=Round.Targets.place
	local boards={}
	for i,b in Round.Targets.boards do boards[i]=base(b) end
	Solo.Targets.boards=boards
end
function Solo.board(i)
	local b=Solo.Targets.boards[i]
	return b and Solo.world(b[1],b[2],b[3])
end
function Solo.targetsMark() local m=Solo.Targets.mark;return Solo.world(m[1],if Round then m[2] else 0,m[3]) end
function Solo.newTargets(now)
	local up={}
	for i in Solo.Targets.boards do up[i]=true end
	return {kind="targets",at=now+Solo.Targets.countdown,up=up,left=#Solo.Targets.boards,misses=0,lastThrow=-10}
end
-- The board a kunai thrown from `origin` along `direction` (unit) hits first,
-- among those still up: its index, the point, the distance; nil: a miss.
function Solo.hitBoard(round,origin,direction)
	local best,bestT,bestAt=nil,Solo.Targets.range,nil
	local r=Solo.Targets.radius
	for i,on in round.up do
		if on then
			local c=Solo.board(i)
			local m=origin-c
			local b=m:Dot(direction)
			local q=m:Dot(m)-r*r
			local disc=b*b-q
			if disc>=0 then
				local t=-b-math.sqrt(disc)
				if t<0 then t=-b+math.sqrt(disc) end
				if t>=0 and t<bestT then best,bestT,bestAt=i,t,origin+direction*t end
			end
		end
	end
	return best,bestAt,bestT
end
-- A throw at `now`: "hit" (index, point), "done" (time with the misses), "miss", "wait", "fail".
function Solo.throw(round,origin,direction,now)
	if round.done then return nil end
	if now<round.at or now-round.lastThrow<Solo.Targets.gap then return "wait" end
	if now-round.at>Solo.Targets.limit then round.done=true;return "fail","time" end
	round.lastThrow=now
	local i,at=Solo.hitBoard(round,origin,direction)
	if not i then round.misses+=1;return "miss" end
	round.up[i]=false;round.left-=1
	if round.left<=0 then
		round.done=true
		return "done",now-round.at+round.misses*Solo.Targets.miss,i,at
	end
	return "hit",i,at
end
-- Whether he stands where he may throw.
function Solo.atMark(pos)
	local m=Solo.targetsMark()
	return (Vector3.new(pos.X,0,pos.Z)-Vector3.new(m.X,0,m.Z)).Magnitude<=Solo.Targets.reach*S
end

-- ------------------------------------------------------------------ the challenge
-- An inspiration waits in a street of the village (HubMap.Streets) for a while;
-- whoever walks up and accepts fights him there, at Level. Won: Gain.Challenge.
-- His dare is the CM's (Shared/PlayTexts.ChallengeLines, 21/11).
Solo.Challenge={every=70,stay=150,level="normal",lines=PlayTexts.ChallengeLines}

-- ------------------------------------------------------------ the posts
-- (19/12, passe commune 5, DEC-057, HUB-002; François: « rien à faire » in the
-- village, « le kit à tout moment ») By each master's home, his training
-- post: his kit's four techniques landed on it (Server/HubFight: keys 1 to 4
-- in the street), each a first time, within `time` seconds: the drill is
-- done and pays Gain.Drill to his chosen kit (within the day's share).
Solo.Drill={need=4,time=25}
-- (pure) A technique `move` ("Tech1".."Tech4") landed on the post `post` at
-- `now`, the drill so far `d` ({post, at, hits}, or nil): the drill after it
-- and what happened ("start", "hit", "again" the same one, "done"). `need`: how many of
-- his kit's techniques he has learned (25/12; nil: all four).
function Solo.drillHit(d,post,move,now,need)
	if not d or d.post~=post or now-d.at>Solo.Drill.time then d={post=post,at=now,hits={},count=0} end
	if d.hits[move] then return d,"again" end
	d.hits[move]=true;d.count+=1
	if d.count>=math.clamp(need or Solo.Drill.need,1,Solo.Drill.need) then return nil,"done" end
	return d,if d.count==1 then "start" else "hit"
end
-- (pure) How long the drill `d` has left at `now` (s).
function Solo.drillLeft(d,now)
	if not d then return 0 end
	return math.max(0,Solo.Drill.time-(now-d.at))
end

-- ------------------------------------------------------------------ what it pays
-- Mastery to his chosen kit; Ryō for nothing here (the duels pay those).
Solo.Gain={
	RaceFirst=60,      -- the first rooftop race finished
	RaceBest=35,       -- a new best time
	RaceDone=15,       -- another one
	TargetsFirst=40,TargetsBest=25,TargetsDone=10,
	Step=4,            -- a step of his kit done with the dummy
	ChallengeWon=60,ChallengeLost=10,
	Drill=30,          -- (19/12) a master's training post: his four techniques on it
}
Solo.DayCap=300        -- the day's share of mastery from the things done alone
Solo.MAX=100000000

-- The profile's record. Times in hundredths (0: never finished).
function Solo.new() return {day=0,earned=0,rooftops={best=0,runs=0},targets={best=0,runs=0},challenges=0} end
local function whole(n,max) return type(n)=="number" and n==math.floor(n) and n>=0 and n<=(max or Solo.MAX) end
-- (22/11, the CM's titles) and, when there: `beaten` the inspirations whose
-- challenge he won (kit id → true), `dummy` the days in a row he trained on
-- the dummies ({day, streak}), `feats` the rounds of note (comeback,
-- untouched → true).
Solo.FEATS={comeback=true,untouched=true}
function Solo.valid(r)
	if type(r)~="table" or not whole(r.day) or not whole(r.earned,Solo.DayCap) or not whole(r.challenges) then return false,"solo record" end
	for _,key in {"rooftops","targets"} do
		local t=r[key]
		if type(t)~="table" or not whole(t.best) or not whole(t.runs) then return false,"solo "..key end
	end
	if r.beaten~=nil then
		if type(r.beaten)~="table" then return false,"solo beaten" end
		for k,v in r.beaten do if type(k)~="string" or #k>24 or v~=true then return false,"solo beaten" end end
	end
	if r.dummy~=nil and (type(r.dummy)~="table" or not whole(r.dummy.day) or not whole(r.dummy.streak)) then return false,"solo dummy" end
	if r.feats~=nil then
		if type(r.feats)~="table" then return false,"solo feats" end
		for k,v in r.feats do if not Solo.FEATS[k] or v~=true then return false,"solo feats" end end
	end
	return true
end
-- Hundredths of a second, rounded.
function Solo.hundredths(seconds) return math.max(1,math.floor(seconds*100+.5)) end
-- "0:42.31" from hundredths.
function Solo.clock(cs)
	cs=math.max(0,math.floor(cs or 0))
	local minutes=math.floor(cs/6000)
	local rest=cs-minutes*6000
	return string.format("%d:%02d.%02d",minutes,math.floor(rest/100),rest%100)
end
-- Pays `amount` within the day's share (a new day starts it over): what it pays.
function Solo.pay(r,day,amount)
	if r.day~=day then r.day=day;r.earned=0 end
	local paid=math.clamp(math.floor(amount),0,Solo.DayCap-r.earned)
	r.earned+=paid
	return paid
end
-- A thing done: kind "race" or "targets" (time: hundredths), "step",
-- "challenge" (won). Returns {paid, best, improved, first, runs}.
function Solo.record(r,day,kind,args)
	local G=Solo.Gain
	if kind=="race" or kind=="targets" then
		local t=if kind=="race" then r.rooftops else r.targets
		local first=t.best==0
		local improved=first or args.time<t.best
		if improved then t.best=args.time end
		t.runs=math.min(Solo.MAX,t.runs+1)
		local amount=if kind=="race" then (if first then G.RaceFirst elseif improved then G.RaceBest else G.RaceDone)
			else (if first then G.TargetsFirst elseif improved then G.TargetsBest else G.TargetsDone)
		return {paid=Solo.pay(r,day,amount),best=t.best,improved=improved,first=first,runs=t.runs}
	elseif kind=="step" then
		-- the days in a row on the dummies (NEVER SKIPS TRAINING)
		local d=r.dummy or {day=0,streak=0}
		if d.day~=day then d.streak=if d.day==day-1 then d.streak+1 else 1;d.day=day end
		r.dummy=d
		return {paid=Solo.pay(r,day,G.Step),streak=d.streak}
	elseif kind=="challenge" then
		if args.won then
			r.challenges=math.min(Solo.MAX,r.challenges+1)
			if type(args.kit)=="string" then r.beaten=r.beaten or {};r.beaten[args.kit]=true end
		end
		return {paid=Solo.pay(r,day,if args.won then G.ChallengeWon else G.ChallengeLost),challenges=r.challenges}
	elseif kind=="drill" then
		-- (19/12, passe 5) a master's training post: paid within the day's share
		return {paid=Solo.pay(r,day,G.Drill)}
	elseif kind=="feat" then
		-- a round of note: nothing paid, it counts for a title
		if Solo.FEATS[args.feat] then r.feats=r.feats or {};r.feats[args.feat]=true end
		return {paid=0}
	end
	error("Unknown solo kind")
end

return Solo
