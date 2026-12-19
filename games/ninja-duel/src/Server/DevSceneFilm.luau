-- (27/11, the CM's series « YOUR AVATAR × NARUTO SCENES », doc projet
-- claude/cm-concept-scenes-naruto-2026-11-27, INBOX-CM-SCENES-20261127)
-- sceneFilm: a WRITTEN scene in a street of Konoha. The avatar (the player's
-- own Roblox body, wearing a prodigy's kit, all its techniques his for the
-- shoot) against the prodigy of the scene; the order of the blows is the
-- script's, but every blow goes through the duel's real code (the same
-- presses as a player's keys), so what comes out of it (the sand that
-- blocks by itself, the weights that crater the floor, the Lotus) is the
-- game's own. Studio only (DevHooks, build.py DEBUG_SOURCES): the CM runs it
-- in the game's one place (DEC-052) through the NDDev attribute.
--
--   sceneFilm {preset?, street?, avatar={kit, nodes?, look?}, foe={kit},
--              beats={{t, who, act, toward?, hold?, chakra?}, ...},
--              gap?, shift?, intro?, koAtEnd?, koAt?, koHold?, flash?, take?,
--              tail?}
--     preset   a scene written here (Scene.PRESETS: LeeWeights, NejiGround,
--              Bells), its fields taken unless the spec gives them
--     street   where (Scene.places: a street's key, HubMap.Streets; Hall,
--              the exam hall's court before the hand-sign statue, the
--              final's place; Training, before the training ground's three
--              posts; HallAlley, the lane behind the exam hall, under its
--              51-stud back wall; Plaza by default)
--     avatar   kit: the prodigy's kit he wears; nodes: tree nodes added to
--              the whole kit (e.g. HeavyDrop, the weights' crater); look:
--              his own avatar (nil), "default" (a new account's avatar) or a
--              userId (that account's), always in his ninja outfit; at: where
--              he starts (below)
--     foe      kit: the prodigy of the scene, his whole kit; his automatic
--              defences (Gaara's sand) stay his; at: where he starts
--     at       (18/12, P5) {x, y, z} studs from the place's centre, the
--              world's axes (y not read: on the floor), the same every take;
--              a place behind a wall, or out of the duel's ring (its radius), is
--              refused. Without it: `gap` apart along the street. They face
--              each other.
--     beats    t: seconds from the scene's start; who: avatar or foe; act:
--              light, heavy, leap, dash, tool, guard, unguard, grab,
--              substitute, ultimate, awaken, a chakra move (chakra=true, or
--              its name: AfterImage, Lotus, Rotation...), a technique by its
--              Id (RemoveWeights, PrimaryLotus...), a seal jutsu by its Id
--              (CloneAmbush...), walk / run (hold s), stop, refill (chakra,
--              cooldowns and sand, not health), say (line: his words in
--              the game's manga bubble over his head, hold s, 2.2 by
--              default); toward: foe (default), away, left, right, none, or a
--              direction in the world's axes ({x, y, z}, NDDev's JSON array,
--              y not read; P5); hold: s the key or the stick stays held. A
--              technique held in the hand (CloneRasengan, the Chidori) is
--              shaped by its beat and released by the next light or heavy
--              (as a player's key; held 3 s at most, then it fades); a
--              released blow that misses runs on into the wall behind and
--              breaks a house's (18/12, P4)
--     gap      studs between them at the start, along the street (8)
--     shift    studs the pair stands off the place's centre, along the
--              street (0): in the hall, 3.5 puts the foe before the statue
--     intro    the duel's VS intro first (false: the scene starts at once)
--     koAtEnd  the foe falls to the last beat's blow (true): until then
--              neither can fall (a body under half its health is made whole
--              again); from the last beat the foe has 1 health, and if he
--              still stands koWithin s later, he is knocked out
--     koAt     when the foe's next blow knocks him out (s), instead of the
--              last beat
--     koHold   seconds the picture holds after the K.O. (3.5, at least 3):
--              no result screen, then he is back in the village
--     flash    the sync flash at t = 0 (true): the screen goes white 0.15 s
--     take     the take's number, for the cameras (NDTake)
--   sceneFilmResult: where it is, when each beat was pressed (and whether
--   the duel took it), each blow that landed and each the sand stopped, and
--   the K.O. Times are the duel's clock (server time) and seconds from t = 0;
--   `stalls`: the server froze then (a capture, a hitch), the scene waited.
--
-- The duel is a real one (Matches:start, one round, the street's ring), but
-- scripted: the client's stick is ignored and the foe's AI is off. It never
-- counts for his profile (Progression.duelEnded: s.scripted). While it plays,
-- nobody else is in the picture (workspace NDSceneClear: Client/SceneClear
-- puts the walkers, the masters, the proctor, the Ōtsutsuki and the ring's
-- line away).
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)
local Fighters=require(Shared.Fighters)
local SealJutsu=require(Shared.SealJutsu)
local ChakraMoves=require(Shared.ChakraMoves)
local BetaRoster=require(Shared.BetaRoster)
local Story=require(Shared.Story)

local Scene={}
Scene.__index=Scene
Scene.DEFAULT={street="Plaza",gap=8,seals=.3,tail=3,koWithin=2.5,lead=.6,koHold=3.5,shift=0}
-- The picture after the K.O., at least (s): the CM's « l'image du jeu doit
-- tenir au moins 3 s » (INBOX-CM-SCENES2).
Scene.MIN_HOLD=3
Scene.MAX_HOLD_KO=10
-- A scene's last beat at most this far in (s).
Scene.MAX_T=60
Scene.WHO={avatar="avatar",foe="foe"}
-- The duel's keys, as a player presses them.
Scene.PLAIN={light="Attack",heavy="Heavy",leap="Jump",jump="Jump",dash="Dodge",tool="Tool",guard="Guard",unguard="GuardOff",
	grab="Grab",substitute="Substitute",ultimate="Ultimate",awaken="Awaken"}
-- The presses the chakra button infuses (Shared/ChakraMoves.Slots).
Scene.SLOT={light="Attack",heavy="Heavy",leap="Jump",dash="Dodge",tool="Tool"}
Scene.MOVES={walk=true,run=true}
-- (19/12, the CM's INBOX-CM-LOOKUP: « walk/run ne déplacent pas l'avatar »,
-- seen in Studio) a walk or run beat whose body has not moved DRIVE_MIN studs
-- DRIVE_AFTER s into it is carried by the motor itself (swept, onto a wall
-- it runs into); every one says on the log how far it went
Scene.DRIVE_AFTER=.2
Scene.DRIVE_MIN=1
-- What the result says of a walk or run (sceneFilmResult's `moved`): how far
-- the body went, whether it had to be carried, whether it got onto a wall,
-- and when it did not, why the wall it ran at refused it (Motor.wallRefusal).
function Scene.walked(d,a,now,el)
	local studs=(a.root.Position-d.from).Magnitude
	local onWall=a.wall~=nil or d.walled==true
	local refused=if onWall then nil else d.refused
	return {beat=d.beat,at=now,since=el,who=d.who,act=d.name,studs=studs,carried=d.carried==true,wall=onWall,refused=refused,
		line=string.format("moved %.1f studs%s%s%s",studs,if d.carried then ", carried by the motor" else "",if onWall then ", on a wall" else "",
			if refused then ", the wall refused him: "..refused else "")}
end
-- (18/12, the CM's pilot « WATCH THE WALL », P3) a line said: its bubble
-- (Client/SayBubble) stays SAY_HOLD s unless the beat's hold says otherwise;
-- a line at most MAX_LINE characters (a phone reads 48 at a glance, Banter).
Scene.SAY_HOLD=2.2
Scene.MAX_LINE=60
Scene.TOWARD={foe=true,away=true,left=true,right=true,none=true}
-- A key or a stick held at most this long (s).
Scene.MAX_HOLD=5
-- (27/11, Studio: a capture froze the server 2 s and three beats went off
-- together) The scene's clock moves at most this much a frame: a stall of the
-- server delays what follows instead of piling it up. Each stall is told in
-- the result (`stalls`): a take with one is to be shot again. (A slow Studio's
-- frames, 0.1 to 0.25 s with four places open, are no stall.)
Scene.MAX_DT=.5

-- The scenes written here (the CM's storyboards, doc projet
-- claude/cm-concept-scenes-naruto-2026-11-27). Episode 1, « Lee's weights »:
-- his blows stopped by the sand, he takes the weights off, they crater the
-- floor, the AfterImage gets round the sand, the Lotus drives Gaara into the
-- floor.
Scene.PRESETS={
	-- (the K.O. armed after the Lotus seizes him, 12.46 s in the harness: its
	-- slam into the floor, 13.2 s, knocks him out)
	-- (27/11, INBOX-CM-SCENES2) in the exam hall, Gaara before the statue
	LeeWeights={street="Hall",shift=3.5,avatar={kit="Leaf",nodes={"Weights","HeavyDrop","LearnPrimaryLotus"}},foe={kit="Sand"},gap=7,koAt=12.8,
		beats={
			-- 0–2 s: in, a blow that the sand stops
			{t=0.2,who="avatar",act="walk",hold=.5},
			{t=0.9,who="avatar",act="light"},
			-- 2–5 s: round him, from every side, the sand blocks everything
			-- (one blow at a time: each costs the sand a charge, none breaks it)
			{t=1.3,who="avatar",act="walk",toward="left",hold=.4},
			{t=1.9,who="avatar",act="light",toward="foe"},
			{t=2.3,who="avatar",act="walk",toward="right",hold=.4},
			{t=2.9,who="avatar",act="light",toward="foe"},
			{t=3.2,who="foe",act="refill"},
			{t=3.4,who="avatar",act="walk",hold=.2},
			{t=3.9,who="avatar",act="light"},
			{t=4.5,who="avatar",act="light"},
			-- 5–8 s: back off, the weights off and down
			{t=5.0,who="avatar",act="dash",toward="away",hold=.3},
			{t=6.0,who="avatar",act="RemoveWeights"},
			{t=7.6,who="foe",act="refill"},
			-- 8–12 s: gone; his speed's string cracks the sand, the blows land
			{t=8.2,who="avatar",act="AfterImage"},
			{t=8.6,who="avatar",act="light"},
			{t=8.9,who="avatar",act="light"},
			{t=9.2,who="avatar",act="light"},
			{t=9.6,who="avatar",act="light"},
			{t=10.3,who="avatar",act="AfterImage",toward="left"},
			{t=10.8,who="avatar",act="heavy"},
			-- 12–16 s: the Lotus
			{t=12.0,who="avatar",act="PrimaryLotus"},
		}},
	-- Episode 2, « Naruto vs Neji, the clone under the ground » (the finals'
	-- stadium is not in the game: the exam hall). Neji's Byakugan; Naruto's
	-- crowd rings him, his Kaiten throws the clones out of the dome (each
	-- flies, then smoke: Bodies.throw); while it turns, a clone bursts out of
	-- the floor under him and kicks him up (CloneAmbush): the kick knocks him
	-- out, he falls where he was kicked (Combat.koUp). In the harness: the
	-- crowd out 1.24–1.48 s, the dome 1.70 s, nine clones gone 2.10–2.48 s,
	-- the kick 3.0 s, his fall 5.4 s (the picture held 4.5 s from the K.O.).
	NejiGround={street="Hall",avatar={kit="Legion"},foe={kit="GentleFist"},gap=10,koAt=2.9,koHold=4.5,
		beats={
			{t=0.2,who="foe",act="ByakuganSight"},
			{t=0.9,who="avatar",act="MassShadowClone"},
			{t=1.66,who="foe",act="Rotation"},
			{t=2.0,who="avatar",act="CloneAmbush"},
		}},
	-- Episode 3, « Kakashi's bell test » (the training ground's three posts).
	-- Sasuke's Great Fireball; the avatar goes under the ground and comes out
	-- behind him (the Headhunter dash) before it leaves; the hand out of the
	-- floor holds his legs (EarthHeadhunter, 1 s; the head out of the ground is
	-- the ANIMATEUR's). No K.O.: he is back in the village 3 s after. In the
	-- harness: the fireball 0.7 s at the empty spot, behind him 0.6 s, held
	-- 1.96–2.9 s.
	Bells={street="Training",avatar={kit="Copycat"},foe={kit="Lion"},gap=9,koAtEnd=false,tail=3,
		beats={
			{t=0.4,who="foe",act="FireBloom"},
			{t=0.6,who="avatar",act="Headhunter"},
			{t=1.1,who="avatar",act="EarthHeadhunter"},
		}},
}

local function list(t)
	local keys={}
	for k in t do table.insert(keys,k) end
	table.sort(keys)
	return table.concat(keys,", ")
end
-- (27/11, the CM's series, INBOX-CM-SCENES2: « la vraie scène Lee vs Gaara
-- se passe dans la salle des préliminaires », « le terrain d'entraînement,
-- les trois poteaux ») Where a scene is shot: {key, name, at, radius, place,
-- axis, start}, `at` from HubMap.Origin. The streets (HubMap.Streets); Hall,
-- the exam hall's court, the hand-sign statue at its back (Server/Hub
-- hallStatue): the final's place, under its key, so the Ōtsutsuki steps out
-- (Server/StoryPlay) and no final is fought there meanwhile; Training, before
-- the training ground's three posts (KonohaLayout's posts at (-150, 16),
-- (-143, 22), (-157, 22)), under the street's key, clear of the target and
-- the logs.
Scene.TRAINING={at=Vector3.new(-150,0,33),radius=11}
-- (19/12, INBOX-CM-MUR, François 23 h 02: « le mur est trop petit ») HallAlley:
-- the lane between the exam hall's back (KonohaLayout's ExamHallBack, its back
-- face at z -100, 26 high: 51 studs at the village's scale) and the Hokage's
-- residence (its front at z -128): the one place a body can run up a wall
-- higher than 30 studs. Its centre half-way across the lane, the wall 13.95
-- (27 studs) north of it: in reach with a street's overflow
-- (Config.World.StreetOverflow, every scene's site is a street's).
Scene.HALL_ALLEY={at=Vector3.new(11.3,0,-114),radius=13.35}
function Scene.places()
	local out={}
	for _,s in HubMap.Streets do out[s.key]={key=s.key,name=s.key,at=s.at,radius=s.radius,place=s.place,axis=s.axis,start=s.start} end
	local d=Story.site(HubMap.Scale)
	out.Hall={key=d.key,name="Hall",at=d.at,radius=d.radius,place=d.place,axis=d.axis,start=d.start}
	local k=HubMap.Scale or 1
	out.Training={key="Training",name="Training",at=Scene.TRAINING.at*k,radius=Scene.TRAINING.radius*k,place="TRAINING GROUND THREE",axis=Vector3.xAxis}
	out.HallAlley={key="HallAlley",name="HallAlley",at=Scene.HALL_ALLEY.at*k,radius=Scene.HALL_ALLEY.radius*k,place="BEHIND THE EXAM HALL",axis=Vector3.xAxis}
	return out
end
local function placeKeys()
	return list(Scene.places())
end
local function isVector(v) return typeof(v)=="Vector3" end
-- (18/12, the CM's pilot « WATCH THE WALL », P5) A vector of the spec: a
-- Vector3, or what NDDev's JSON gives, {x, y, z} or {x=, y=, z=}; nil if not.
function Scene.vector(v)
	if isVector(v) then return v end
	if type(v)~="table" then return nil end
	local x,y,z=v[1] or v.x or v.X,v[2] or v.y or v.Y,v[3] or v.z or v.Z
	if type(x)~="number" or type(y)~="number" or type(z)~="number" then return nil end
	if x~=x or y~=y or z~=z then return nil end
	return Vector3.new(x,y,z)
end

-- What `act` is for a kit: {kind, action, opts, seals, name} or nil and the
-- kit's moves, in words.
function Scene.resolve(kit,act)
	if type(act)~="string" or act=="" then return nil,"an act is a word" end
	local low=string.lower(act)
	if Scene.PLAIN[low] then return {kind="press",action=Scene.PLAIN[low],name=low} end
	if Scene.MOVES[low] then return {kind="move",run=low=="run",name=low} end
	if low=="stop" then return {kind="stop",name=low} end
	if low=="refill" then return {kind="refill",name=low} end
	if low=="say" then return {kind="say",name=low} end
	local slot=string.match(low,"^chakra[:%s]+(%a+)$")
	if slot and Scene.SLOT[slot] then return {kind="press",action=Scene.SLOT[slot],opts={chakra=true},name=low} end
	-- (27/11, Naruto vs Neji: « Rotation » was his chakra dash, which in a
	-- hit is his substitution) a technique first: the whole Kaiten; the
	-- chakra move of the same name is "chakra dash"
	local def=Fighters[kit]
	for i,tech in (def and def.Techniques) or {} do
		if tech.Id and string.lower(tech.Id)==low then return {kind="press",action="Technique"..i,name=tech.Id} end
	end
	for s,sig in ChakraMoves.Signature[kit] or {} do
		if string.lower(sig)==low then return {kind="press",action=Scene.SLOT[s],opts={chakra=true},name=sig} end
	end
	for _,spec in SealJutsu[kit] or {} do
		if type(spec)=="table" and spec.Id and string.lower(spec.Id)==low and spec.Signs then
			return {kind="seals",seals={spec.Signs[1],spec.Signs[2]},name=spec.Id}
		end
	end
	return nil,"act \""..act.."\": not a move of "..tostring(kit).." (its moves: "..Scene.moves(kit)..")"
end
-- A kit's moves, in the words `act` takes.
function Scene.moves(kit)
	local words={}
	for w in Scene.PLAIN do table.insert(words,w) end
	for w in Scene.MOVES do table.insert(words,w) end
	table.insert(words,"stop");table.insert(words,"refill");table.insert(words,"say")
	for _,sig in ChakraMoves.Signature[kit] or {} do table.insert(words,sig) end
	local def=Fighters[kit]
	for _,tech in (def and def.Techniques) or {} do if tech.Id then table.insert(words,tech.Id) end end
	for _,spec in SealJutsu[kit] or {} do if type(spec)=="table" and spec.Id and spec.Signs then table.insert(words,spec.Id) end end
	table.sort(words)
	return table.concat(words,", ")
end

-- A beat given as {t, who, act, toward?} or with its keys.
local function beatOf(b)
	if type(b)~="table" then return nil end
	return {t=b.t or b[1],who=b.who or b[2],act=b.act or b[3],toward=b.toward or b[4],hold=b.hold,chakra=b.chakra,line=b.line}
end

-- The spec checked and the presses it makes, in time order; or nil and what
-- is wrong (in words the CM can act on).
function Scene.plan(spec)
	spec=if type(spec)=="table" then spec else {}
	local D=Scene.DEFAULT
	if spec.preset~=nil then
		local base=Scene.PRESETS[spec.preset]
		if not base then return nil,"preset: one of "..list(Scene.PRESETS) end
		local merged=table.clone(base)
		for k,v in spec do
			-- (27/11) avatar / foe: their fields over the preset's (a look
			-- given for LeeWeights keeps Lee's nodes)
			if (k=="avatar" or k=="foe") and type(v)=="table" and type(merged[k])=="table" then
				local side=table.clone(merged[k])
				for kk,vv in v do side[kk]=vv end
				merged[k]=side
			elseif k~="preset" then merged[k]=v end
		end
		spec=merged
	end
	local key=spec.street or D.street
	local site=if type(key)=="string" then Scene.places()[key] else nil
	if not site then return nil,"street: one of "..placeKeys() end
	local avatar=if type(spec.avatar)=="table" then spec.avatar else {kit=spec.avatar}
	local look=avatar.look
	if look~=nil and look~="default" and not (type(look)=="number" and look>0 and look%1==0) then
		return nil,"avatar.look: \"default\" (a new account's avatar) or a userId (that account's)"
	end
	local foe=if type(spec.foe)=="table" then spec.foe else {kit=spec.foe}
	for _,side in {{"avatar",avatar},{"foe",foe}} do
		local kit=side[2].kit
		if type(kit)~="string" or not table.find(BetaRoster,kit) or not Fighters[kit] then return nil,side[1]..".kit: one of "..table.concat(BetaRoster,", ") end
	end
	-- (P5) where each starts, from the place's centre
	local starts={}
	for _,side in {{"avatar",avatar},{"foe",foe}} do
		local at=side[2].at
		if at~=nil then
			local v=Scene.vector(at)
			local most=math.floor(site.radius)
			if not v then return nil,side[1]..".at: {x, y, z} studs from "..key.."'s centre" end
			v=Vector3.new(v.X,0,v.Z)
			if v.Magnitude>most then return nil,string.format("%s.at: at most %d studs from %s's centre",side[1],most,key) end
			starts[side[1]]=v
		end
	end
	if starts.avatar and starts.foe and (starts.avatar-starts.foe).Magnitude<3 then return nil,"avatar.at and foe.at: at least 3 studs apart" end
	local nodes=avatar.nodes or {}
	if type(nodes)~="table" then return nil,"avatar.nodes: a list of his tree's nodes" end
	for _,n in nodes do if type(n)~="string" then return nil,"avatar.nodes: a list of his tree's nodes" end end
	local gap=spec.gap or D.gap
	if type(gap)~="number" or gap<3 or gap>site.radius*1.6 then return nil,string.format("gap: 3 to %d studs in %s",math.floor(site.radius*1.6),key) end
	local shift=spec.shift or D.shift
	local most=math.floor(site.radius*.6)
	if type(shift)~="number" or math.abs(shift)>most then return nil,string.format("shift: -%d to %d studs in %s",most,most,key) end
	local koHold=spec.koHold or D.koHold
	if type(koHold)~="number" or koHold<Scene.MIN_HOLD or koHold>Scene.MAX_HOLD_KO then return nil,string.format("koHold: %d to %d s",Scene.MIN_HOLD,Scene.MAX_HOLD_KO) end
	if type(spec.beats)~="table" or #spec.beats==0 then return nil,"beats: at least one {t, who, act}" end
	local kits={avatar=avatar.kit,foe=foe.kit}
	local presses,last={},0
	for n,raw in spec.beats do
		local b=beatOf(raw)
		local where="beat "..n
		if not b then return nil,where..": {t, who, act}" end
		if type(b.t)~="number" or b.t<0 or b.t>Scene.MAX_T then return nil,where..": t from 0 to "..Scene.MAX_T.." s" end
		local who=Scene.WHO[b.who or "avatar"]
		if not who then return nil,where..": who is avatar or foe" end
		local r,why=Scene.resolve(kits[who],b.act)
		if not r then return nil,where..": "..why end
		local toward=b.toward
		if type(toward)=="table" then
			-- (P5) a direction from NDDev's JSON
			local v=Scene.vector(toward)
			if not v or Vector3.new(v.X,0,v.Z).Magnitude<.01 then return nil,where..": toward {x, y, z} is a direction along the floor" end
			toward=v
		end
		if toward~=nil and not isVector(toward) and not Scene.TOWARD[toward] then return nil,where..": toward is foe, away, left, right, none or a direction" end
		if b.hold~=nil and (type(b.hold)~="number" or b.hold<0 or b.hold>Scene.MAX_HOLD) then return nil,where..": hold from 0 to "..Scene.MAX_HOLD.." s" end
		local opts=r.opts
		if b.chakra==true then opts={chakra=true} end
		if r.kind=="press" and r.action:match("^Technique") and b.hold then opts=table.clone(opts or {});opts.hold=b.hold end
		local base={beat=n,who=who,name=r.name,toward=toward,hold=b.hold}
		if r.kind=="say" then
			local len=type(b.line)=="string" and utf8.len(b.line) or nil
			if not len or len<1 or len>Scene.MAX_LINE then return nil,where..": say takes a line, 1 to "..Scene.MAX_LINE.." characters" end
			base.line=b.line
		end
		if r.kind=="seals" then
			-- the weave: open, then the two seals (the jutsu goes on the second)
			local g=spec.seals or D.seals
			table.insert(presses,table.clone(base));presses[#presses].t=b.t;presses[#presses].kind="press";presses[#presses].action="Seals"
			for i,sign in r.seals do
				local p=table.clone(base);p.t=b.t+g*i;p.kind="press";p.action="Technique"..sign;p.part=true
				table.insert(presses,p)
			end
		else
			local p=table.clone(base);p.t=b.t;p.kind=r.kind;p.action=r.action;p.opts=opts;p.run=r.run
			table.insert(presses,p)
		end
		last=math.max(last,b.t)
	end
	-- in time order, the script's order kept for the same instant
	for i,p in presses do p.order=i end
	table.sort(presses,function(a,b) if a.t~=b.t then return a.t<b.t end return a.order<b.order end)
	local koAtEnd=spec.koAtEnd~=false
	local koAt=spec.koAt or last
	if type(koAt)~="number" or koAt<0 or koAt>Scene.MAX_T then return nil,"koAt: from 0 to "..Scene.MAX_T.." s" end
	return {site=site,avatar=avatar.kit,foe=foe.kit,nodes=table.clone(nodes),look=look,gap=gap,shift=shift,koHold=koHold,presses=presses,last=last,starts=starts,
		intro=spec.intro==true,koAtEnd=koAtEnd,koAt=koAt,koWithin=spec.koWithin or D.koWithin,flash=spec.flash~=false,
		take=spec.take or 1,tail=spec.tail or D.tail,lead=spec.lead or D.lead,preset=spec.preset}
end

-- deps: matches, press(c, actor, action, aim, opts) (DevHooks.press),
-- avatarState(player) → "ready" when his body is built, flash() → the
-- flash's time (or nil), attribute(name, value) (workspace's, for the
-- cameras), clock() (os.clock: the stick's age, as Matches reads it).
function Scene.new(deps)
	return setmetatable({deps=deps,state="idle",log={},events={}},Scene)
end

-- A flat direction for `toward`, from `a` (the foe: b).
function Scene.direction(a,b,toward)
	local flat=Vector3.new(1,0,1)
	local d=(b.root.Position-a.root.Position)*flat
	local at=if d.Magnitude>.01 then d.Unit else a.root.CFrame.LookVector*flat
	if toward==nil or toward=="foe" then return at end
	if toward=="away" then return -at end
	if toward=="left" then return Vector3.new(0,1,0):Cross(at).Unit end
	if toward=="right" then return at:Cross(Vector3.new(0,1,0)).Unit end
	if toward=="none" then return Vector3.zero end
	local v=toward*flat
	return if v.Magnitude>.01 then v.Unit else Vector3.zero
end

function Scene:start(player,spec,now)
	local m=self.deps.matches
	if not player then return {ok=false,error="no player"} end
	local plan,err=Scene.plan(spec)
	if not plan then return {ok=false,error=err} end
	local s=m:session(player)
	self:stop()
	if not m:siteFree(plan.site.key,s) then return {ok=false,error=plan.site.name.." holds a fight: try another street, or again when it ends"} end
	-- his own body, or the look the scene asks for: built once in the
	-- background (Server/AvatarBody)
	s.avatarBody=true
	local state=self.deps.avatarState and self.deps.avatarState(player,plan.look) or "ready"
	if state~="ready" then return {ok=false,error="the avatar's body is not built yet ("..tostring(state).."): try again in a few seconds"} end
	if self.deps.wear then self.deps.wear(player,plan.look) end
	if s.phase~="Selection" then m:selection(player) end
	s.masterTrial=nil;s.firstStage=nil;s.firstFight=nil;s.coach=nil;s.challenge=nil;s.cup=nil
	local site=plan.site
	s.nextSite={key=site.key,origin=HubMap.Origin+site.at,radius=site.radius,place=site.place,street=true,axis=site.axis,start=site.start}
	-- the prodigy's whole kit his for the shoot (nothing locked), with the
	-- nodes the scene asks for; the foe's whole kit
	local ok,why=m:start(player,plan.avatar,plan.foe,false,{player={nodes=plan.nodes}})
	s.nextSite=nil
	if not ok then return {ok=false,error="the duel did not start: "..tostring(why)} end
	s.roundsToWin=1;s.scripted=true;s.botFrozen=true;s.bot.move=Vector3.zero
	-- the K.O.'s picture held, no result screen (Matches:roundOver)
	s.koHold=plan.koHold
	local c=s.combat
	if not plan.intro then s.introUntil=nil end
	-- face to face along the street, `gap` apart
	local axis=site.axis or Vector3.zAxis
	local up=Vector3.new(0,3,0)
	local centre=s.origin+axis*plan.shift
	-- (P5) or each where the scene says, from the place's centre
	local humanAt=if plan.starts.avatar then s.origin+plan.starts.avatar+up else centre+up+axis*plan.gap/2
	local botAt=if plan.starts.foe then s.origin+plan.starts.foe+up else centre+up-axis*plan.gap/2
	-- a place behind a wall (a house's, the street's edge) is no start: the
	-- scene is refused before it plays
	-- (18/12, Studio: the player's own body standing at the centre was « a
	-- wall », LeftLowerArm) only what a body bumps into counts: a part that
	-- collides, not in a body (a Humanoid's model)
	local function wallBetween(from,to)
		local params=c:rayParams(true)
		pcall(function() params.RespectCanCollide=true end)
		local ignore=table.clone(params.FilterDescendantsInstances or {})
		for _=1,8 do
			local hit=workspace:Raycast(from,to-from,params)
			if not hit then return nil end
			local ok,body=pcall(function()
				local model=hit.Instance:FindFirstAncestorOfClass("Model")
				return model~=nil and model:FindFirstChildOfClass("Humanoid")~=nil and model or nil
			end)
			if not (ok and body) then return hit end
			table.insert(ignore,body);params.FilterDescendantsInstances=ignore
		end
		return nil
	end
	for _,start in {{"avatar",humanAt,plan.starts.avatar},{"foe",botAt,plan.starts.foe}} do
		if start[3] then
			local from=s.origin+up
			local hit=wallBetween(from,start[2])
			if hit then
				m:selection(player)
				return {ok=false,error=string.format("%s.at: behind a wall of %s (%s, %.1f studs from the centre)",start[1],site.name,tostring(hit.Instance and hit.Instance.Name),hit.Distance)}
			end
		end
	end
	c:relocate(s.human,humanAt);c:relocate(s.bot,botAt)
	s.human.root.CFrame=CFrame.lookAt(s.human.root.Position,Vector3.new(s.bot.root.Position.X,s.human.root.Position.Y,s.bot.root.Position.Z))
	s.bot.root.CFrame=CFrame.lookAt(s.bot.root.Position,Vector3.new(s.human.root.Position.X,s.bot.root.Position.Y,s.human.root.Position.Z))
	pcall(m.snapshot,m,player,s)
	-- what happens, as the duel calls it
	c.damageLog={}
	self.events={}
	s.onCombatEvent=function(a,event)
		table.insert(self.events,{at=c.now,who=if a==s.human then "avatar" else "foe",event=event})
	end
	self.plan=plan;self.player=player;self.session=s;self.combat=c
	self.log={};self.next=1;self.stops={};self.drives={};self.moved={};self.ko=nil;self.koArmed=false;self.forcing=nil;self.error=nil;self.endedAt=nil;self.lastDamage=nil
	self.stalls={};self.lastNow=c.now;self.says={}
	self.startedAt=now
	local attribute=self.deps.attribute or function() end
	attribute("NDSceneClear",true)
	attribute("NDTake",plan.take)
	attribute("NDBeat","ready#0")
	-- t = 0: after the intro if it plays, a breath after the flash
	local introLeft=if plan.intro and s.introUntil then math.max(0,s.introUntil-c.now) else 0
	self.t0=c.now+introLeft+plan.lead
	-- the scene's clock: seconds from t = 0, stalls taken out
	self.el=c.now-self.t0
	self.flashAt=nil
	if plan.flash and self.deps.flash then
		local due=introLeft
		self.flashDue=c.now+due
	end
	self.state="playing"
	return {ok=true,street=site.name,place=site.place,avatar=plan.avatar,foe=plan.foe,nodes=plan.nodes,look=plan.look,presses=#plan.presses,
		lastBeat=plan.last,koAtEnd=plan.koAtEnd,startsIn=self.t0-c.now,startedAt=now,preset=plan.preset}
end

-- His stick back to him, the foe's AI back.
function Scene:stop()
	local s=self.session
	-- the walks still running: how far they went
	for _,d in self.drives or {} do
		local a=d.a
		if a and a.root then table.insert(self.moved,Scene.walked(d,a)) end
	end
	self.drives={}
	if s then
		s.scripted=nil;s.botFrozen=nil;s.onCombatEvent=nil;s.koHold=nil
		for _,a in {s.human,s.bot} do if a then a.move=Vector3.zero;a.sprinting=false end end
		self:unsay(true)
		-- his own avatar again, everyone back in the village
		if self.deps.wear and self.player then pcall(self.deps.wear,self.player,nil) end
		pcall(self.deps.attribute or function() end,"NDSceneClear",false)
	end
	self.session=nil;self.combat=nil
end

function Scene:fail(why)
	self.state="failed";self.error=why
	self:stop()
end

-- (P3) His line over his head: the model tagged NinjaSay, the line in its
-- NinjaSay attribute (nil when said), its number in NinjaSayAt; Client/
-- SayBubble draws the game's manga bubble from them. Taken down at `untilEl`
-- (the scene's clock) unless a new line came, and when the scene stops.
function Scene:say(a,line,untilEl)
	local model=a.model
	if not model then return false,"no body to speak" end
	self.saySerial=(self.saySerial or 0)+1
	local serial=self.saySerial
	pcall(function() game:GetService("CollectionService"):AddTag(model,"NinjaSay") end)
	model:SetAttribute("NinjaSay",line)
	model:SetAttribute("NinjaSayAt",serial)
	self.says=self.says or {}
	table.insert(self.says,{at=untilEl,model=model,serial=serial})
	return true
end
function Scene:unsay(all)
	for i=#(self.says or {}),1,-1 do
		local say=self.says[i]
		if all or (self.el or 0)>=say.at then
			table.remove(self.says,i)
			pcall(function()
				if all or say.model:GetAttribute("NinjaSayAt")==say.serial then say.model:SetAttribute("NinjaSay",nil) end
			end)
		end
	end
end

function Scene:press(p,el)
	local s,c=self.session,self.combat
	local a=if p.who=="avatar" then s.human else s.bot
	local b=if p.who=="avatar" then s.bot else s.human
	local clock=self.deps.clock or os.clock
	local res,why=true,nil
	if p.kind=="refill" then
		a.chakra=a.def.Chakra;a.cooldowns={}
		if a.def.SandShield then a.shieldCharges=a.def.SandShield.Charges end
	elseif p.kind=="stop" then
		a.move=Vector3.zero;a.sprinting=false
	elseif p.kind=="say" then
		res,why=self:say(a,p.line,el+(p.hold or Scene.SAY_HOLD))
	elseif p.kind=="move" then
		local hold=p.hold or .3
		a.move=Scene.direction(a,b,p.toward);a.lastMove=clock()+hold;a.sprinting=p.run==true
		-- (19/12, INBOX-CM-LOOKUP3) the avatar's stick is the player's, as his presses
		if p.who=="avatar" then a.playerInput=true end
		table.insert(self.stops,{at=el+hold,a=a})
		table.insert(self.drives,{a=a,from=a.root.Position,at=el,untilEl=el+hold,dir=a.move,run=p.run==true,beat=p.beat,who=p.who,name=p.name})
	else
		-- the stick, for the presses a direction steers (a dash, a turn)
		if p.toward~=nil or p.action=="Dodge" then
			local hold=p.hold or .25
			a.move=Scene.direction(a,b,p.toward);a.lastMove=clock()+hold
			table.insert(self.stops,{at=el+hold,a=a})
		end
		if p.action=="Ultimate" then a.ultimate=100 end
		if p.who=="avatar" then a.playerInput=true end
		local aim=b.root.Position
		if p.toward~=nil and p.toward~="foe" then aim=a.root.Position+Scene.direction(a,b,p.toward)*12 end
		local ok,reason=self.deps.press(c,a,p.action,aim,p.opts)
		res,why=ok,reason
	end
	if not p.part then (self.deps.attribute or function() end)("NDBeat",p.name.."#"..p.beat) end
	table.insert(self.log,{beat=p.beat,t=p.t,at=c.now,since=el,who=p.who,act=p.name,action=p.action,ok=res~=false,why=why})
end

-- Each frame (DevHooks' Heartbeat).
function Scene:step(now)
	if self.state~="playing" then return end
	local s,plan=self.session,self.plan
	if not s or s.combat~=self.combat or s.phase~="Duel" then
		-- the duel is over: the K.O.'s result screen, or he left
		self.state=if self.ko then "done" else "stopped"
		self.endedAt=now
		self:stop()
		return
	end
	local c=s.combat
	if self.flashDue and c.now>=self.flashDue then
		self.flashDue=nil
		self.flashAt=c.now
		pcall(self.deps.flash)
	end
	local raw=math.max(0,c.now-self.lastNow)
	local dt=math.min(raw,Scene.MAX_DT)
	if raw>dt then table.insert(self.stalls,{at=c.now,since=self.el+dt,lost=raw-dt}) end
	self.lastNow=c.now
	self.el+=dt
	local el=self.el
	if el>plan.last+plan.koWithin+plan.tail+10 then self:fail("the scene ran past its end");self.deps.matches:selection(self.player);return end
	-- neither falls before the end: a body under half its health is whole again
	for _,a in {s.human,s.bot} do
		local armed=self.koArmed and a==s.bot
		if not armed and a.health>0 and a.health<a.def.Health*.5 then a.health=a.def.Health;pcall(function() a.hum.Health=a.health end) end
	end
	-- the K.O.: the foe's next blow, then by force
	if plan.koAtEnd and not self.koArmed and el>=plan.koAt then
		self.koArmed=true
		s.bot.health=math.min(s.bot.health,1);pcall(function() s.bot.hum.Health=s.bot.health end)
	end
	if s.finishing and not self.ko then
		self.ko={at=c.now,since=el,by=if s.winner==s.human.id then "avatar" else "foe",forced=self.forcing==true}
	end
	if plan.koAtEnd and self.koArmed and not s.finishing and el>=plan.koAt+plan.koWithin then
		-- he still stands: knocked out (as the `ko` op)
		local v=s.bot
		self.forcing=true
		v.invulnerableUntil=0;v.rotationUntil=0;v.readUntil=0;v.guardHeld=false;v.comboHits=0;v.shieldCharges=0
		v.health=1;pcall(function() v.hum.Health=1 end)
		c:damage(s.human,v,50,false,false)
		if s.finishing and not self.ko then self.ko={at=c.now,since=el,by="avatar",forced=true} end
	end
	if not plan.koAtEnd and el>=plan.last+plan.tail then
		self.state="done";self.endedAt=now
		self:stop()
		self.deps.matches:selection(self.player)
		return
	end
	-- the walks and runs: carried when the body did not move (Scene.DRIVE_AFTER)
	local Motor=require(script.Parent.Motor)
	local Config=require(Shared.Config)
	for i=#(self.drives or {}),1,-1 do
		local d=self.drives[i]
		local a=d.a
		if a.wall then d.walled=true end
		if el>=d.untilEl then
			table.insert(self.moved,Scene.walked(d,a,c.now,el))
			table.remove(self.drives,i)
		elseif a.reaction or a.embedded or a.wall or a.ledge or a.state~="Neutral" then
			-- (19/12, INBOX-CM-LOOKUP3) hit, in a hole, on the wall, in a blow:
			-- nothing to judge and nothing to carry; the count starts again after
			d.checkAt,d.checkPos,d.carriedBy=nil,nil,nil
		else
			-- why a wall he runs at does not take him (Motor.wallRefusal), for the log
			local okWhy,why=pcall(Motor.wallRefusal,a,c,c.now)
			if okWhy and why and why~="no wall within reach" and why~="no stick" then d.refused=why end
			local speed=if d.run then Config.Movement.SprintSpeed else (a.def.Speed or 16)
			-- every DRIVE_AFTER s: has it gone, by itself, a quarter of the way it
			-- should? carried while it has not; let go once it walks again
			d.checkAt=d.checkAt or el;d.checkPos=d.checkPos or a.root.Position
			if el-d.checkAt>=Scene.DRIVE_AFTER then
				local own=(a.root.Position-d.checkPos)*Vector3.new(1,0,1)-(d.carriedBy or Vector3.zero)
				d.driven=own.Magnitude<math.max(Scene.DRIVE_MIN,.25*speed*(el-d.checkAt))
				d.checkAt,d.checkPos,d.carriedBy=el,a.root.Position,Vector3.zero
			end
			if d.driven then
				local before=a.root.Position
				Motor.travel(a,c,d.dir,speed*dt)
				d.carriedBy=(d.carriedBy or Vector3.zero)+(a.root.Position-before)*Vector3.new(1,0,1)
				d.carried=true
				pcall(Motor.tryWall,a,c,c.now)
			end
		end
	end
	-- the sticks let go
	for i=#self.stops,1,-1 do
		local stop=self.stops[i]
		if el>=stop.at then stop.a.move=Vector3.zero;stop.a.sprinting=false;table.remove(self.stops,i) end
	end
	-- the lines said
	self:unsay(false)
	-- the presses due
	while self.next<=#plan.presses and plan.presses[self.next].t<=el do
		local p=plan.presses[self.next]
		self.next+=1
		local ok,e=pcall(self.press,self,p,el)
		if not ok then table.insert(self.log,{beat=p.beat,t=p.t,at=c.now,since=el,who=p.who,act=p.name,action=p.action,ok=false,why=tostring(e)}) end
	end
end

function Scene:result()
	local plan=self.plan
	local hits={}
	local c=self.combat
	local damage=(c and c.damageLog) or self.lastDamage or {}
	if c then self.lastDamage=c.damageLog end
	-- a moment of the duel's clock in the scene's (the stalls before it taken out)
	local t0=self.t0 or 0
	local stalls=self.stalls or {}
	local function since(at)
		local lost=0
		for _,st in stalls do if st.at<=at then lost+=st.lost end end
		return at-t0-lost
	end
	local who=function(by)
		if not plan then return by end
		if plan.avatar==plan.foe then return "either" end
		return if by==plan.avatar then "avatar" elseif by==plan.foe then "foe" else tostring(by)
	end
	for _,d in damage do table.insert(hits,{at=d.t,since=since(d.t),by=who(d.by),amount=d.amount,tag=d.tag,hits=d.hits}) end
	local events={}
	for _,e in self.events do table.insert(events,{at=e.at,since=since(e.at),who=e.who,event=e.event}) end
	return {moved=self.moved,state=self.state,error=self.error,preset=plan and plan.preset,street=plan and plan.site.name,avatar=plan and plan.avatar,foe=plan and plan.foe,look=plan and plan.look,
		take=plan and plan.take,startedAt=self.startedAt,t0=self.t0,flashAt=self.flashAt,endedAt=self.endedAt,
		beats=self.log,hits=hits,events=events,ko=self.ko,stalls=stalls}
end

return Scene
