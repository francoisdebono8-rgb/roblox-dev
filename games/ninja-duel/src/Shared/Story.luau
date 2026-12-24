-- The Ōtsutsuki's tournament (26/11, passe 3, DEC-055; remade 24/12, DEC-070.
-- François: « se taper dans un petit village. Pas d'open world, pas d'histoire,
-- pas de quêtes. Des tournois toutes les semaines, et c'est ça qui doit faire le
-- buzz »). The five chapters, the eight seals that opened an exam and the exam that
-- opened a final are gone (Git has them). What is left is a fight to take, once a
-- week:
--   THE WEEK     from one Sunday's close to the next (Shared/Exam.current);
--   THE BRACKET  three duels won in a row, any day of it (Server/Tournament);
--   THE HOST     then the Ōtsutsuki himself, two rounds, his blows harder each time
--                he was beaten; beaten, he is back the next week.
-- From Friday evening to Sunday evening the brackets are also ranked: the week's
-- three best go up on the cliff (Shared/Exam, Server/WeeklyExam).
-- One scene: at the gate he tells a newcomer what the village is about (Story.
-- Scenes), once, and he can skip it.
-- Worked out from what the profile already says and from its own record (p.story:
-- the week of the last bracket won, the finals won, the week of the last one, the
-- scenes seen). The words are the CM's (Shared/Banter.Story); the lines here stand
-- in. Pure.
local Story={}

-- The Ōtsutsuki: his name on screen, the kit he fights with (a stand-in: his
-- own kit, a blow stolen from each of the eight and Minato's kunai, comes
-- with the ANIMATEUR's model), and where he waits (the exam hall: the
-- tournament is his). How strong he is follows the player (Matches.cupStrength).
Story.BOSS={
	name="THE ŌTSUTSUKI",sub="HOST OF THE TOURNAMENT",kit="Mirage",level="hard",
	-- his place: the exam hall's court (the konoha2 village: its back
	-- building's front at z -88, its wings at x ±37), before the back
	-- building, facing the proctor and the way in (HubMap relative, at the
	-- village's first scale: Story.spot; seen in Studio 26/11)
	at=Vector3.new(0,0,-84),face=Vector3.new(0,0,-40),
	-- the duel's place: the court, across its width (the wings 74 apart),
	-- between the proctor (z -52) and the back building (Story.site)
	duel={key="Final",at=Vector3.new(0,0,-70),radius=18,place="THE EXAM HALL",axis=Vector3.xAxis,start=12,final=true},
	-- « plus fort » each week: his blows hit this much harder per final he
	-- lost, up to MAX
	stronger=.1,max=1.5,
	-- his words until the CM's (Banter.Otsutsuki: before, win, lose)
	before="Two rounds. Try not to bore me.",
	win="As expected. Come back next week.",
	lose="...So that's what the Eight saw in you.",
}

-- The scene and its bubbles {who, line}. Banter.Story[id] replaces the lines.
Story.Scenes={
	invitation={lines={
		{who="ŌTSUTSUKI",line="Another nobody from the woods."},
		{who="ŌTSUTSUKI",line="One tournament a week. Win it, you fight me."},
		{who="THE EIGHT",line="Him? HA!"},
	}},
}
-- (the scenes of the chapters: an older profile says it saw them)
Story.GONE={seals=true,exam=true,finalWon=true,weekly=true}

-- (pure) The record in the profile: a bracket won once (`exam`, from before the
-- weeks counted), the week of the last one won (`cupWeek`, optional), the finals won,
-- the week of the last one, the scenes seen.
function Story.new() return {exam=false,final=0,finalWeek="",seen={},weeklySeen=""} end
local function whole(n) return type(n)=="number" and n==math.floor(n) and n>=0 and n<=1e6 end
local function week(w) return w==nil or (type(w)=="string" and #w<=10) end
function Story.valid(r)
	if type(r)~="table" or type(r.exam)~="boolean" or not whole(r.final) or type(r.finalWeek)~="string" or #r.finalWeek>10 or type(r.seen)~="table"
		or not week(r.weeklySeen) or not week(r.cupWeek) then
		return false,"story record"
	end
	for id,v in r.seen do
		if type(id)~="string" or not (Story.Scenes[id] or Story.GONE[id]) or v~=true then return false,"story scene" end
	end
	return true
end

-- (pure) Where he stands this week, from the facts:
--   intro    he walked out of the forest (the profile's intro done)
--   starter  his first inspiration's kit, or nil
--   record   the record (Story.new's shape), or nil
--   passed   the bracket won in this week's ranked hours (Exam.view's passed)
--   week     this week's key (Exam.current(t).key)
-- Returns {next={kind}, cup, beaten, scene, final}:
--   next.kind  "forest" | "inspiration" | "cup" (this week's bracket to win) |
--              "final" (won: its host waits for him) | "free" (its host beaten)
--   cup        this week's bracket is won; beaten: and its host too
--   final      {open, won, level}: whether the host fights him now, how many times he
--              beat him, how hard he hits the next time
--   scene      the scene he has not seen, or nil
function Story.of(facts)
	facts=facts or {}
	local record=facts.record or Story.new()
	local key=facts.week or ""
	local won=record.final or 0
	local beaten=won>0 and record.finalWeek==key
	-- (a bracket won before the weeks counted, its host never fought: he still waits)
	local owed=record.cupWeek==nil and record.exam==true and won==0
	local cup=record.cupWeek==key or facts.passed==true or owed or beaten
	local kind=if facts.intro~=true then "forest" elseif facts.starter==nil then "inspiration" elseif beaten then "free" elseif cup then "final" else "cup"
	local out={next={kind=kind},cup=cup,beaten=beaten,final={open=kind=="final",won=won,level=Story.strength(won)}}
	if kind=="inspiration" and not (record.seen and record.seen.invitation) then out.scene="invitation" end
	return out
end

-- (pure) Where he waits and where he faces, at the village's scale `scale`
-- (HubMap.Scale; relative to HubMap.Origin).
-- (21/12) In the village of François's plan: the arena (Shared/VillageMap.Final).
local okVillage,Village=pcall(function() return require(script.Parent.VillageMap) end)
local Final=if okVillage and type(Village)=="table" and Village.on then Village.Final else nil
-- (23/12) in the round village: the stadium (Shared/RoundVillage.Final)
if not Final then
	local okR,Round=pcall(function() return require(script.Parent.RoundVillage) end)
	if okR and Round.on then Final=Round.Final end
end
function Story.spot(scale)
	if Final then return Final.at,Final.face end
	local k=scale or 1
	return Story.BOSS.at*k,Story.BOSS.face*k
end
-- (pure) The final's place at the village's scale: {key, at, radius, place,
-- axis, start, final} (relative to HubMap.Origin).
function Story.site(scale)
	if Final then return table.clone(Final.duel) end
	local k=scale or 1
	local d=Story.BOSS.duel
	return {key=d.key,at=d.at*k,radius=d.radius*k,place=d.place,axis=d.axis,start=d.start*k,final=true}
end

-- (pure) How much harder the Ōtsutsuki hits after `won` finals lost to him.
function Story.strength(won)
	return math.min(Story.BOSS.max,1+Story.BOSS.stronger*math.max(0,won or 0))
end

-- (pure) What the attribute NinjaStoryNext says (the test's log, the tools).
function Story.nextString(view) return view and view.next and view.next.kind or "" end

-- (pure) A scene's bubbles: the CM's words (Banter.Story[id], a list of
-- {who, line}) when written, else the stand-ins.
-- `facts` (23/12, the playtest, F23: « He can't even tie his headband! », said to
-- a bare forehead): {bareHead=true}... a line with those words says them instead.
function Story.lines(id,banter,facts)
	local mine=banter and type(banter.Story)=="table" and banter.Story[id]
	local scene=Story.Scenes[id]
	local lines=if type(mine)=="table" and #mine>0 then mine else scene and scene.lines or {}
	if not facts then return lines end
	local out={}
	for _,l in lines do
		local said=l
		for fact,true_ in facts do
			if true_ and type(l[fact])=="string" then said=table.clone(l);said.line=l[fact] end
		end
		table.insert(out,said)
	end
	return out
end

return Story
