-- The CM's words for playing (step 3, DEC-047, 21/11): the first combat's
-- prompts, the things to do alone in Konoha, the titles a player earns.
-- One table, so a word is changed here once (tests/PlayTexts.spec.luau).
-- The CM owns this file (texts); who reads what:
--   Coach       Server/Coach (the prompt's title, the tick of success) and
--               Shared/FirstMinute.Touch (what a phone player presses).
--               {jutsu} and {tool} are filled by T.coachTitle.
--   FirstWin    the first combat's result (the DESIGN's screen).
--   ChallengeLines / RaceEnds  Shared/Solo and Client/SoloView (the DEV's
--               things to do alone, 21/11).
--   Activities  the things to do alone (DEV task 4, the DESIGN's map and
--               markers): name, a line, the button. {title} is an
--               inspiration's title (Shared/KitTexts).
--   Titles      earned, never sold (« des cosmétiques gagnés par le
--               mérite », 20/11): the title, how it is earned (one line the
--               player reads) and the DEV's `earned` rule (Shared/
--               CatalogStyle). Under the name in Konoha and on the result
--               screen (the DESIGN, task 4).
-- Words from the anime stay out of titles (DEC-043); kit titles come from
-- Shared/KitTexts.
local KitTexts=require(script.Parent.KitTexts)
local T={}

-- The first combat: a prompt says the situation, then the order. Short: it
-- is read in the middle of a fight. The key comes from Server/Coach.
-- (DEV 26/12, the DESIGN's V8 « premier-combat » : the key, one sentence, why) `say`, `why`: what the key beside them does
-- now, then what it is for; `tap`, `tapWhy`: the same under a finger, the button named. The guard's are the mock-up's own;
-- the six others are written after it, each one true in the fight: the CM's to change.
T.Coach={
	move={title="Go get him",done="NICE",touch="Drag on the left of the screen",
		say="Run at him",why="Your fists don't reach that far",tap="Drag on the left to run at him"},
	strike={title="He's open: hit him",done="NICE COMBO",touch="Tap ATTACK three times",
		say="Hit him three times, he's open",why="Each blow holds him for the next one",tap="Tap Strike three times, he's open"},
	guard={title="He's attacking: guard",done="BLOCKED",touch="Hold GUARD",
		say="Hold it when his arm goes up",why="The guard stops everything but a throw",tap="Hold Guard when his arm goes up",tapWhy="It stops everything but a throw"},
	escape={title="Caught! Dodge out",done="ESCAPED",touch="Tap DODGE as his blow lands",
		say="Press it as his blow lands",why="You slip away before the next one",tap="Tap Dash as his blow lands"},
	grab={title="He's guarding: grab him",done="GOT HIM",touch="Tap GRAB",
		say="Grab him, he's behind his guard",why="A throw goes right through it",tap="Tap Grab, he's behind his guard"},
	tool={title="Too far? Throw your {tool}",done="NICE THROW",touch="Tap TOOL",
		say="Throw your {tool}, he's far",why="It lands where your fists don't",tap="Tap Tool, he's far",tapWhy="Your {tool} lands where your fists don't"},
	signature={title="Chakra ready: {jutsu}!",done="SIGNATURE!",touch="Tap your jutsu button",
		say="Your chakra is ready: {jutsu}",why="The blue bar pays for it, then fills again",tap="Tap {jutsu}, your chakra is ready"},
}
-- The prompt's title, its {jutsu} / {tool} filled.
function T.coachTitle(id,fill)
	local entry=T.Coach[id]
	if not entry then return nil end
	return (string.gsub(entry.title,"{(%w+)}",function(key) return tostring((fill or {})[key] or key) end))
end
-- The tick when a prompt is done ("NICE" when unknown).
function T.coachDone(id)
	local entry=T.Coach[id]
	return entry and entry.done or "NICE"
end

-- The first combat won.
T.FirstWin={head="FIRST WIN!",line="You've got the basics. Konoha is all yours."}

-- The things to do alone. Each pays mastery (DEC-047).
T.Activities={
	Dummies={name="TRAINING DUMMIES",where="Training Ground 3",
		line="Try every move of your kit and your nature. They never get tired.",cta="TRAIN"},
	RoofRace={name="ROOFTOP RACE",where="From the gate to the cliff",
		line="Over the roofs, against the clock. Then against everyone on the board.",cta="RACE"},
	Targets={name="KUNAI TARGETS",where="The training grounds",
		line="Targets pop out of the walls. Hit them before they hide again.",cta="THROW"},
	Challenge={name="{title}'S CHALLENGE",where="In the street",
		line="{title} is waiting for you. Win his challenge to earn his respect.",cta="ACCEPT"},
	Duel={name="DUEL THE AI",where="Anywhere",
		line="A short duel against the AI, right where you stand.",cta="DUEL"},
	StreetDuel={name="STREET DUEL",where="Anywhere",
		line="Challenge the nearest player. Nobody else can join: the street watches.",cta="CHALLENGE"},
}
-- An activity's name and line, {title} filled with an inspiration's title.
function T.activity(id,kitId)
	local a=T.Activities[id]
	if not a then return nil end
	local title=if kitId then KitTexts.name(kitId) else "AN INSPIRATION"
	local function fill(s) return (string.gsub(s,"{title}",title)) end
	return {name=fill(a.name),where=a.where,line=fill(a.line),cta=a.cta}
end
T.MasteryLine="+%d XP"

-- What an inspiration says when he waits in the street with his challenge
-- (Shared/Solo.Challenge, the DEV 21/11): in his own voice, a dare, never a
-- line from the anime.
T.ChallengeLines={
	Legion="Hey! You! Fight me, right here, right now!",
	Lion="You're in my way. Prove you're worth my time.",
	Leaf="I ran five hundred laps for this. Show me your best!",
	GentleFist="Destiny says you lose. Want to argue with it?",
	Sand="Touch me once. Just once. Then we'll talk.",
	Copycat="Show me your best move. I'll do it better.",
	Mirage="One duel. Please don't make it a short one.",
	Flashstep="Quick duel? Blink and you'll miss it.",
}
-- Why a rooftop race or a target run gave no time (Client/SoloView.FAIL).
T.RaceEnds={
	teleport="OFF COURSE: THAT RUN DOESN'T COUNT",
	time="TOO SLOW: TRY AGAIN",
	floor="THAT RUN DIDN'T COUNT",
	left="YOU LEFT THE RACE",
	quit="GAVE UP? THE ROOFS WILL WAIT",
	far="TOO FAR FROM THE MARK",
}

-- The titles to earn, in the order of the list a player browses. Ids and
-- `earned` rules are those of the DEV's Shared/CatalogStyle (slot "title",
-- Style.met) for the ten already there; `new` marks a rule the DEV still has
-- to count (a proposal: he keeps or drops it). The exam's two come from
-- Shared/Exam (Server/WeeklyExam), not from the shop.
T.Titles={
	{id="TitleGraduate",title="ACADEMY GRADUATE",earned="wins1",how="Win your first duel."},
	-- (24/12, DEV, DEC-070: nobody but him in the village; the village's rivals count)
	{id="TitleStreet",title="STREET RIVAL",earned="ranked10",how="Win 10 ranked duels."},
	{id="TitleStreetLegend",title="STREET LEGEND",earned="ranked50",how="Win 50 ranked duels."},
	{id="TitleHundred",title="HUNDRED VICTORIES",earned="wins100",how="Win 100 duels."},
	{id="TitleGenin",title="THE GENIN",earned="rank2",how="Reach GENIN in ranked."},
	{id="TitleChunin",title="THE CHUNIN",earned="rank3",how="Reach CHUNIN in ranked."},
	{id="TitleJonin",title="THE JONIN",earned="rank4",how="Reach JONIN in ranked."},
	{id="TitleAnbu",title="ANBU",earned="rank5",how="Reach ANBU in ranked."},
	{id="TitleKage",title="THE KAGE",earned="rank6",how="Reach KAGE in ranked."},
	{id="TitleUnbeaten",title="UNBEATEN",earned="run10",how="Win 10 ranked duels in a row."},
	{id="TitleGiantSlayer",title="GIANT SLAYER",earned="giant2",new=true,how="Beat a player two ranks above yours."},
	{id="TitleComeback",title="COMEBACK KID",earned="comeback",how="Win a round with less than a tenth of your health."},
	{id="TitleUntouched",title="UNTOUCHED",earned="untouched",how="Win a round without taking a single hit."},
	{id="ExamPassed",title="CHAMPION OF THE WEEK",earned="exam",how="Win the week's tournament. Yours until the next one."},
	{id="ExamTop3",title="TOP 3 OF THE WEEK",earned="exam",how="Finish in the tournament's best three, Friday to Sunday. Yours for a week."},
	-- (the CM's: Shared/Banter.Tournament.winner)
	{id="TitleGodPuncher",title="GOD PUNCHER",earned="host1",how="Win the tournament, then beat the Ōtsutsuki."},
	{id="TitleRooftops",title="ROOFTOP RUNNER",earned="rooftops",how="Finish the rooftop race."},
	{id="TitleFastest",title="FASTEST IN KONOHA",earned="rooftopsTop1",new=true,how="Hold the best rooftop race time of the week."},
	{id="TitleDeadEye",title="DEAD EYE",earned="targetsAll",how="Hit every kunai target in one run."},
	{id="TitleNeverSkips",title="NEVER SKIPS TRAINING",earned="dummies7",how="Train on the dummies 7 days in a row."},
	{id="TitleStudentOfEight",title="STUDENT OF THE EIGHT",earned="challenges8",how="Win the challenge of all eight inspirations."},
	{id="TitleEightWays",title="EIGHT WAYS",earned="kits300",how="Reach level 4 with all eight kits."},
	{id="TitleFireBorn",title="FIRE BORN",earned="natureFire25",nature="Fire",new=true,how="Win 25 duels with Element Mastery and the fire nature."},
	{id="TitleWindRider",title="WIND RIDER",earned="natureWind25",nature="Wind",new=true,how="Win 25 duels with Element Mastery and the wind nature."},
	{id="TitleStormCaller",title="STORM CALLER",earned="natureLightning25",nature="Lightning",new=true,how="Win 25 duels with Element Mastery and the lightning nature."},
	{id="TitleStoneWall",title="STONE WALL",earned="natureEarth25",nature="Earth",new=true,how="Win 25 duels with Element Mastery and the earth nature."},
	{id="TitleTideBreaker",title="TIDE BREAKER",earned="natureWater25",nature="Water",new=true,how="Win 25 duels with Element Mastery and the water nature."},
}
-- One heir title per prodigy: 800 mastery with his kit, the top tier of his tree.
for _,kitId in KitTexts.Order do
	table.insert(T.Titles,{id="TitleHeir"..kitId,title=KitTexts.name(kitId).."'S HEIR",earned="heir"..kitId,kit=kitId,
		how="Reach level 9 with "..KitTexts.name(kitId).."."})
end
T.ById={}
for _,t in T.Titles do T.ById[t.id]=t end

return T
