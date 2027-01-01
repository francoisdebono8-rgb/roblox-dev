-- The rivals (24/12, DEC-070; François: « l'envie de faire plus de matchs, de
-- jouer en ranked », and nobody but him to play it): thirty-two ninja of the
-- village, played by the computer, on the same ladder as the player. Each
-- learned from one of the masters, wears clothes of the wardrobe, has a name,
-- a temper and a rating that tells the truth: how hard he fights follows it
-- (Rivals.strength, measured in simulated duels: tests/RivalLevels.sim.luau).
--  * THE LADDER: the thirty-two and him, the highest rating first. It is his
--    own (another player sees himself on it, among the same thirty-two).
--  * A WEEK: their ratings shift a little each week of the tournament
--    (Shared/Exam), and what he took from one in the week stays taken until
--    the next.
--  * WHO HE MAY FIGHT: the ones around his place, and the one who beat him.
-- A rival is said to be one of the village's, never a player.
-- Pure: the server fights and pays (Server/Rivals, Server/Matches), the page
-- DUELS shows the ladder (Client/DuelBoard). Their words are stand-ins: the
-- CM's replace them (Shared/Banter.Rivals[id]).
local Ranked=require(script.Parent.Ranked)
local R={}

-- The skins a rival is born with (the wardrobe does the rest).
R.SKINS={{250,214,183},{234,184,146},{208,154,114},{168,114,78},{124,80,56}}

local function look(top,bottom,arms,feet,hair,hairColor,headband,more)
	local out={top=top,bottom=bottom,arms=arms,feet=feet,hair=hair,hairColor=hairColor,headband=headband}
	for k,v in more or {} do out[k]=v end
	return out
end
-- (31/12) The tournament's examiner at the stadium (Server/Hub: placeProctor): a character of our own, with his own name, shape
-- and colours, dressed from the wardrobe as the rivals are: {skin=a number of SKINS, look=look(...)}; his name and his words are
-- HubMap.Proctor's (Shared/RoundVillage). false: the body before him stays.
-- (01/01, DESIGN, from François's own picture, docs/references/personnages/examinateur-20261231.jpg) The Class Rep.
R.PROCTOR={skin=2,face={iris={92,70,58},irisDark={44,34,32},brow={83,59,47},lash={30,22,20},cheeks="line",mood="smug"},
	look=look("TopTunicRep","BottomWrapRep","ArmsNone","FeetSandals","HairSpiky","HairChestnut","HeadbandBlue",{back="BackPouch"})}
-- id, name, kit (the master he learned from), rating, temper, skin, what he
-- wears (ids of the wardrobe), what he says before the fight.
R.LIST={
	-- ACADEMY
	{id="nobu",name="SLEEPY NOBU",kit="Copycat",rating=820,temper="calm",skin=2,dare="Five minutes. Then I nap.",
		look=look("TopTurtleneckTeal","BottomLongShorts","ArmsNone","FeetSandals","HairShort","HairAsh","HeadbandNeck")},
	{id="mimi",name="MIMI NO-MISS",kit="Flashstep",rating=870,temper="joker",skin=1,dare="I never miss. Stand still, please.",
		look=look("TopSashTop","BottomShorts","ArmsFingerless","FeetBlack","HairTwinTails","HairCoral","HeadbandBow",{back="BackPouch"})},
	{id="goro",name="BIG GORO",kit="Sand",rating=915,temper="old",skin=3,dare="I eat first. You next.",
		look=look("TopGiWhite","BottomPantsDark","ArmsWraps","FeetGeta","HairTopknot","HairRaven","HeadbandHachimaki")},
	{id="pogo",name="POGO",kit="Leaf",rating=950,temper="wild",skin=2,dare="Can't hit me! Can't hit me!",
		look=look("TopTrackJacketRed","BottomLongShorts","ArmsElbowPads","FeetBoots","HairBlaze","HairEmber","HeadbandRed")},
	{id="nao",name="LUCKY NAO",kit="Lion",rating=985,temper="joker",skin=1,dare="Heads, I win. Tails, you lose.",
		look=look("TopHaori","BottomHakamaGrey","ArmsNone","FeetGeta","HairCurtain","HairHoney","HeadbandWaist")},
	{id="ken",name="ONIGIRI KEN",kit="Legion",rating=1010,temper="joker",skin=3,dare="Loser buys the rice balls.",
		look=look("TopTunicGreen","BottomPantsSand","ArmsWarmers","FeetSandals","HairBowl","HairChestnut","HeadbandBlue")},
	{id="hana",name="HICCUP HANA",kit="GentleFist",rating=1030,temper="wild",skin=1,dare="Don't... hic... laugh!",
		look=look("TopTurtleneckPlum","BottomWrapSkirt","ArmsWarmers","FeetTabi","HairBob","HairLilac","HeadbandBow")},
	{id="dai",name="DOJO DAI",kit="Leaf",rating=1050,temper="proud",skin=4,dare="My teacher says I'm ready. He's often wrong.",
		look=look("TopGiBlue","BottomPantsDark","ArmsWraps","FeetWrapped","HairShort","HairRaven","HeadbandHachimaki")},
	{id="riku",name="CLUMSY RIKU",kit="Legion",rating=1070,temper="wild",skin=2,dare="Watch out! No, really, watch out!",
		look=look("TopTrackJacketOrange","BottomCargo","ArmsNone","FeetOpenBoots","HairMane","HairSun","HeadbandBandana")},
	{id="wataru",name="WALLFACE WATARU",kit="Lion",rating=1090,temper="proud",skin=3,dare="This time, I see the wall.",
		look=look("TopMeshShirt","BottomPantsDark","ArmsGuards","FeetShinGuards","HairSpiky","HairNight","HeadbandScratched")},
	-- GENIN
	{id="katsu",name="KATSU THE LATE",kit="Copycat",rating=1112,temper="joker",skin=2,dare="Sorry I'm late. Let's go.",
		look=look("TopChuninVest","BottomPantsDark","ArmsLongSleeves","FeetSandals","HairUndercut","HairAsh","HeadbandBlue")},
	{id="sumi",name="SUMI",kit="Mirage",rating=1130,temper="calm",skin=1,dare="I watched you. You drop your guard.",
		look=look("TopHighCollar","BottomWrapPants","ArmsWraps","FeetBlack","HairHime","HairInk","HeadbandBlack")},
	{id="yuki",name="PAPER YUKI",kit="Flashstep",rating=1155,temper="calm",skin=1,dare="One cut. You won't even feel it.",
		look=look("TopGiWhite","BottomHakamaNavy","ArmsNone","FeetTabi","HairPony","HairSnow","HeadbandNone",{cape="ScarfRed"})},
	{id="jun",name="JUN THE ECHO",kit="Copycat",rating=1180,temper="joker",skin=2,dare="Whatever you do, I do it back.",
		look=look("TopTunicBlack","BottomPantsSand","ArmsFingerless","FeetBlack","HairCurtain","HairOcean","HeadbandBlack",{mask="MaskCloth"})},
	{id="rei",name="RED SASH REI",kit="Lion",rating=1200,temper="proud",skin=2,dare="Touch my sash and you're done.",
		look=look("TopSashTop","BottomPantsDark","ArmsWraps","FeetBlack","HairSwept","HairCrimson","HeadbandLongBlack")},
	{id="moss",name="MOSS",kit="Sand",rating=1220,temper="calm",skin=4,dare="I don't talk. I fight.",
		look=look("TopTunicGreen","BottomCargo","ArmsBracers","FeetBoots","HairMane","HairLeaf","HeadbandNone",{cape="CapeTravel"})},
	{id="tetsu",name="COPPER TETSU",kit="Leaf",rating=1238,temper="wild",skin=5,dare="Hit me. Go on. Harder.",
		look=look("TopSleeveless","BottomWrapPants","ArmsGauntlets","FeetLegWeights","HairUndercut","HairEmber","HeadbandBandana")},
	-- CHUNIN
	{id="ito",name="NINE-FINGER ITO",kit="GentleFist",rating=1265,temper="old",skin=3,dare="Nine fingers. Still enough for you.",
		look=look("TopTurtleneckTeal","BottomHakamaGrey","ArmsFingerless","FeetTabi","HairLong","HairChestnut","HeadbandNeck")},
	{id="koi",name="MADAM KOI",kit="Mirage",rating=1300,temper="old",skin=1,dare="Manners first. Then pain.",
		look=look("TopHaori","BottomWrapSkirt","ArmsLongSleeves","FeetGeta","HairBuns","HairRaven","HeadbandNone")},
	{id="ashi",name="ASHI THE HEEL",kit="Leaf",rating=1335,temper="proud",skin=4,dare="You'll remember this heel.",
		look=look("TopTrackJacketRed","BottomLeggings","ArmsNone","FeetWrapped","HairHighTail","HairFlame","HeadbandRed")},
	{id="oto",name="LANTERN OTO",kit="Legion",rating=1370,temper="joker",skin=2,dare="I fight better in the dark.",
		look=look("TopTunicBlack","BottomPantsSand","ArmsElbowPads","FeetShinGuards","HairBlaze","HairMint","HeadbandScratched",{back="BackScroll"})},
	{id="silk",name="SILK",kit="Sand",rating=1405,temper="calm",skin=5,dare="You're already caught.",
		look=look("TopTurtleneckPlum","BottomHakamaNavy","ArmsWarmers","FeetSandals","HairBraid","HairPlatinum","HeadbandNone")},
	{id="kei",name="OLD CROW KEI",kit="Mirage",rating=1438,temper="old",skin=2,dare="I was fighting before you could walk.",
		look=look("TopHighCollar","BottomPantsDark","ArmsGuards","FeetBlack","HairTopknot","HairSnow","HeadbandLongBlack",{back="BackSword"})},
	-- JONIN
	{id="doc",name="DOC NO-PAIN",kit="GentleFist",rating=1470,temper="joker",skin=1,dare="This won't hurt. Me.",
		look=look("TopGiWhite","BottomPantsSand","ArmsLongSleeves","FeetOpenBoots","HairSwept","HairMint","HeadbandNone",{mask="MaskRespirator"})},
	{id="ao",name="TWIN SHADOW AO",kit="Legion",rating=1525,temper="joker",skin=3,dare="Which one of me are you fighting?",
		look=look("TopMeshShirt","BottomLongShorts","ArmsWraps","FeetBlack","HairTwinTails","HairOcean","HeadbandBlack",{cape="ScarfRed"})},
	{id="aya",name="IRON AYA",kit="Sand",rating=1580,temper="proud",skin=4,dare="I don't step back.",
		look=look("TopChuninVest","BottomPantsDark","ArmsGauntlets","FeetShinGuards","HairPony","HairCrimson","HeadbandBlue")},
	{id="shu",name="WINTER SHU",kit="Flashstep",rating=1635,temper="calm",skin=1,dare="Cold, isn't it?",
		look=look("TopHaori","BottomPantsDark","ArmsGuards","FeetTabi","HairLong","HairSnow","HeadbandLongBlack",{cape="CapeLongWhite"})},
	{id="barber",name="THE BARBER",kit="Lion",rating=1688,temper="calm",skin=5,dare="Nice hair. Shame.",
		look=look("TopSashTop","BottomHakamaGrey","ArmsBracers","FeetGeta","HairOwn","HairNatural","HeadbandNone",{back="BackSword"})},
	-- ANBU
	{id="nine",name="NUMBER NINE",kit="Copycat",rating=1760,temper="proud",skin=2,dare="You weren't on my list. You are now.",
		look=look("TopTunicBlack","BottomPantsDark","ArmsGuards","FeetShinGuards","HairSpiky","HairAsh","HeadbandNone",{mask="MaskCat",back="BackSword"})},
	{id="blank",name="BLANK FACE",kit="Mirage",rating=1850,temper="calm",skin=1,dare="No name. No mercy.",
		look=look("TopMeshShirt","BottomHakamaNavy","ArmsGauntlets","FeetBlack","HairLong","HairRaven","HeadbandNone",{mask="MaskFox",cape="CapeTravel"})},
	{id="moth",name="MOTH",kit="Flashstep",rating=1940,temper="calm",skin=3,dare="You came to the light. Bad idea.",
		look=look("TopHaori","BottomHakamaNavy","ArmsLongSleeves","FeetTabi","HairHime","HairLilac","HeadbandNone",{mask="MaskCloth",cape="CloakHooded"})},
	-- KAGE: nobody in the village beats her
	{id="suzu",name="GRANNY SUZU",kit="GentleFist",rating=2080,temper="old",skin=2,dare="Sit up straight, dear. This will be quick.",
		look=look("TopGiBlue","BottomHakamaGrey","ArmsNone","FeetGeta","HairBuns","HairSnow","HeadbandNone",{cape="ScarfRed"})},
}
R.byId={}
for i,r in R.LIST do r.index=i;R.byId[r.id]=r end
function R.of(id) return type(id)=="string" and R.byId[id] or nil end

-- (pure) What he wears, as the shop's stage takes it (Client/StylePreview): the
-- item ids, in the order they go on. The server dresses him from `look` itself.
function R.items(id)
	local r=R.of(id)
	local out={}
	if not r then return out end
	for _,slot in {"top","bottom","arms","feet","mask","cape","back","headband","hair"} do
		local item=r.look[slot]
		if item and not string.match(item,"None$") and item~="HairOwn" then table.insert(out,item) end
	end
	return out
end

-- What he says once it is decided, by his temper: `win` he won, `lose` he lost.
-- (25/12, François: « qu'on puisse déclencher un combat en patatant quelqu'un »)
-- `struck` a blow in the street is his dare; `defend` he comes for a villager
-- somebody is beating up (Server/HubFight.defend).
R.WORDS={
	calm={win={"You rush. Don't.","Breathe. Then try again."},lose={"Well fought.","Good. You watched me this time."},
		struck={"So be it.","You hit first. Remember that."},defend={"Leave them alone.","That's enough."}},
	joker={win={"Again? I've got all day.","You fell really nicely."},lose={"My foot slipped. Both of them.","I let you have that one. Obviously."},
		struck={"Ow! My good side!","So that's how you say hello?"},defend={"Hey! Hit someone who hits back!","He's shy. I'm not."}},
	proud={win={"Know your place on the ladder.","Come back when you're faster."},lose={"Enjoy it. I'm climbing back.","Lucky. Once."},
		struck={"You dare?","Big mistake."},defend={"Pick on someone your size.","Hands off. Face me."}},
	wild={win={"YES! Who's next?","Is that all? Come on!"},lose={"AGAIN! Right now!","Ow. That was great."},
		struck={"FINALLY! A fight!","Do that again. I dare you."},defend={"A FIGHT? ME FIRST!","Oi! Try that on me!"}},
	old={win={"Eat something and come back.","Youth. All noise."},lose={"My back did that, not you.","Hm. You'll go far, kid."},
		struck={"In my day, we bowed first.","Hitting your elders now?"},defend={"No manners. Come here.","Let him go, kid."}},
}
-- (pure) His line: `what` "dare" | "struck" | "defend" | "win" | "lose"; `n` turns the ones he has.
-- `banter` (Shared/Banter): the CM's words, when they are there.
function R.line(id,what,n,banter)
	local r=R.of(id)
	if not r then return nil end
	local mine=banter and type(banter.Rivals)=="table" and banter.Rivals[id]
	local own=type(mine)=="table" and mine[what] or nil
	if type(own)=="table" and #own>0 then return own[(n or 0)%#own+1] end
	if type(own)=="string" then return own end
	if what=="dare" then return r.dare end
	local list=(R.WORDS[r.temper] or R.WORDS.calm)[what]
	return list and list[(n or 0)%#list+1] or nil
end

-- ------------------------------------------------------------------ the week
-- (pure) A rival's own shift in the week `key` (the tournament's: Exam.current),
-- a few points either way: the ladder is never quite last week's.
R.DRIFT=12
function R.drift(id,key)
	local h=5381
	for i=1,#id do h=(h*33+string.byte(id,i))%2147483647 end
	key=tostring(key or "")
	for i=1,#key do h=(h*33+string.byte(key,i))%2147483647 end
	return h%(2*R.DRIFT+1)-R.DRIFT
end
-- The profile's record, `rivals`: {week, d={[id]=points moved this week},
-- won={[id]=n}, lost={[id]=n}, last=id, revenge=id}.
R.MOVED=120   -- the most a rival is moved from his week's rating
function R.new() return {week="",d={},won={},lost={}} end
local function whole(n,a,b) return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
function R.valid(r)
	if type(r)~="table" or type(r.week)~="string" or #r.week>10 then return false,"rivals week" end
	for _,name in {"d","won","lost"} do
		if type(r[name])~="table" then return false,"rivals "..name end
		for id,n in r[name] do
			if type(id)~="string" or #id>12 or not whole(n,if name=="d" then -R.MOVED else 0,if name=="d" then R.MOVED else 1000000) then return false,"rivals "..name end
		end
	end
	for _,name in {"last","revenge"} do
		if r[name]~=nil and (type(r[name])~="string" or #r[name]>12) then return false,"rivals "..name end
	end
	return true
end
-- (pure) His rating in the week `key`, for the player whose record it is.
function R.rating(id,key,record)
	local r=R.of(id)
	if not r then return Ranked.START end
	local moved=if record and record.week==key then record.d[id] or 0 else 0
	return math.max(0,r.rating+R.drift(id,key)+moved)
end

-- ------------------------------------------------------------------ the ladder
-- (pure) The ladder at `mine`, the highest first: {id,name,kit,rating,rank}, his
-- own row {me=true,name,rating,rank}; and his place on it.
function R.ladder(key,record,mine,name)
	local rows={{me=true,name=name or "YOU",rating=mine}}
	for _,r in R.LIST do table.insert(rows,{id=r.id,name=r.name,kit=r.kit,rating=R.rating(r.id,key,record)}) end
	table.sort(rows,function(a,b)
		if a.rating~=b.rating then return a.rating>b.rating end
		if a.me or b.me then return a.me==true and not b.me end
		return R.byId[a.id].index>R.byId[b.id].index
	end)
	local at=1
	for i,row in rows do row.place=i;row.rank=Ranked.rank(row.rating);if row.me then at=i end end
	return rows,at
end
R.UP,R.DOWN=4,3   -- how far up and down the ladder he may call one out
-- (pure) Whether he may fight `id` now.
function R.can(rows,at,id,record)
	if record and record.revenge==id then return R.of(id)~=nil end
	for i,row in rows do if row.id==id then return i>=at-R.UP and i<=at+R.DOWN end end
	return false
end
-- (pure) Who is next for him: the one who beat him last, while he is in reach;
-- else the first one above him; at the top, the one just under. Never twice
-- the same in a row when he has just won (`record.last`).
function R.next(rows,at,record)
	local revenge=record and record.revenge
	if revenge then
		for i,row in rows do if row.id==revenge and i>=at-R.UP-1 then return row,"revenge" end end
	end
	local last=record and record.last
	for i=at-1,math.max(1,at-R.UP),-1 do if rows[i].id~=last then return rows[i],"climb" end end
	for i=at+1,math.min(#rows,at+R.DOWN) do if rows[i].id~=last then return rows[i],"hold" end end
	return rows[at-1] or rows[at+1],"climb"
end
-- (pure) The rows the page shows: `n` around him, his own never at an edge
-- unless the ladder ends there, or who is next for him (`want`, his place) is far.
function R.around(rows,at,n,want)
	n=math.min(n or 6,#rows)
	local first=math.clamp(at-math.ceil((n-1)*.6),1,#rows-n+1)
	if want and want<first and want>=at-n+1 then first=want end
	local out={}
	for i=first,first+n-1 do table.insert(out,rows[i]) end
	return out
end
-- (pure) What the fight moves: his rating after a win, and after a loss.
function R.stakes(mine,theirs,games)
	return Ranked.after(mine,theirs,true,games)-mine,Ranked.after(mine,theirs,false,games)-mine
end
-- (pure) The record after a duel against `id`: `moved`, what the player's
-- rating moved by (the rival's moves the other way). Changes `record`.
function R.record(record,key,id,won,moved)
	if record.week~=key then record.week=key;record.d={} end
	record.d[id]=math.clamp((record.d[id] or 0)-moved,-R.MOVED,R.MOVED)
	local t=if won then record.won else record.lost
	t[id]=math.min(1000000,(t[id] or 0)+1)
	record.last=id
	if won then if record.revenge==id then record.revenge=nil end else record.revenge=id end
	return record
end
-- (pure) The names he went past in a duel, the nearest first: above him on the
-- ladder before it (`was`, his place `from`), under him after it (`now`, `at`).
function R.passed(was,from,now,at)
	local under={}
	for i=at+1,#now do if now[i].id then under[now[i].id]=true end end
	local out={}
	for i=from-1,1,-1 do if under[was[i].id] then table.insert(out,was[i].name) end end
	return out
end

-- ------------------------------------------------------------------ how hard
-- (pure) A rating's strength for the computer (Server/Rivals.tune), 0 to 4: the
-- levels the game already has (0 the first fight's novice, 1 easy, 2 normal, 3
-- hard, 4 the top), between them a little of each: a CHUNIN starts at easy, a JONIN
-- passes normal, an ANBU ends at hard, KAGE is past it. The steps are measured
-- (tests/RivalLevels.sim.luau, Server/AI.LEVELS): the same kit on both sides.
R.STRENGTH={{780,0},{1000,.4},{1100,.65},{1250,1},{1450,1.5},{1700,2.1},{2000,3.1},{2100,4}}
-- What a kit alone is worth in the computer's hands, in points: at the same strength on
-- both sides Legion wins 61 rounds in 100, Flashstep 43 (measured, 26/12, easy and normal,
-- 224 rounds a kit: tests/kit_matrix.py, once every blow of a duel had its new rhythm).
-- Taken off, so that two rivals of one rating are as hard. To be measured again when a
-- kit's blows change.
R.EDGE={Legion=80,Sand=35,Copycat=5,Lion=-15,Leaf=-15,GentleFist=-35,Mirage=-35,Flashstep=-50}
function R.strength(rating,kit)
	rating-=kit and R.EDGE[kit] or 0
	local t=R.STRENGTH
	if rating<=t[1][1] then return t[1][2] end
	for i=2,#t do
		if rating<=t[i][1] then
			local a,b=t[i-1],t[i]
			return a[2]+(b[2]-a[2])*(rating-a[1])/(b[1]-a[1])
		end
	end
	return t[#t][2]
end
-- (pure) The rating that plays at the strength `x`.
function R.ratingAt(x)
	local t=R.STRENGTH
	if x<=t[1][2] then return t[1][1] end
	for i=2,#t do
		if x<=t[i][2] then
			local a,b=t[i-1],t[i]
			return a[1]+(b[1]-a[1])*(x-a[2])/(b[2]-a[2])
		end
	end
	return t[#t][1]
end
-- (pure) The name of the nearest level: what a win pays (Masters.duelGain).
function R.level(rating)
	local x=R.strength(rating)
	return if x<1.4 then "easy" elseif x<2.4 then "normal" else "hard"
end
-- (pure) The points of his tree: he learned some of his master's kit, as the
-- player does, more and more of it up the ladder.
R.POINTS={{780,0},{1000,8},{1250,30},{1500,55},{1750,80},{2000,100}}
function R.points(rating)
	local t=R.POINTS
	if rating<=t[1][1] then return t[1][2] end
	for i=2,#t do
		if rating<=t[i][1] then
			local a,b=t[i-1],t[i]
			return math.floor(a[2]+(b[2]-a[2])*(rating-a[1])/(b[1]-a[1]))
		end
	end
	return t[#t][2]
end

-- ------------------------------------------------------------------ what is shown
-- (pure) The view the client gets with his profile (Server/Progression.view
-- `ladder`): the rows around him, his place, who is next and why, what each
-- fight moves.
function R.view(key,record,ranked,name)
	ranked=ranked or Ranked.new()
	local rows,at=R.ladder(key,record,ranked.rating,name)
	local nextRow,why=R.next(rows,at,record)
	local out={place=at,of=#rows,rows={},next=nextRow and nextRow.id or nil,why=why}
	for _,row in R.around(rows,at,6,nextRow and nextRow.place) do
		local r={place=row.place,name=row.name,rating=row.rating,rank=row.rank.id,me=row.me,id=row.id,kit=row.kit}
		if row.id then
			r.can=R.can(rows,at,row.id,record)
			r.win,r.loss=R.stakes(ranked.rating,row.rating,ranked.games)
			r.won=record and record.won[row.id] or 0
			r.lost=record and record.lost[row.id] or 0
		end
		table.insert(out.rows,r)
	end
	return out
end

return R
