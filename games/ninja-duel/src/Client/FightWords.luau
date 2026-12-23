-- What a fight says to the player (23/12, DEV, the playtest F50, F69, F74,
-- F171: « des mots trop compliqués, en plein combat personne ne les lit »).
-- The server names every event of the engine in its own terms (RUPTURE • READ,
-- WALL SPLAT • E PURSUE • HEAVY BOUNCE, GENJUTSU • DISPELLED): right for the
-- journal and the tools, unreadable in half a second. Here each one becomes
-- what a player needs: the key to press, or one short thing that happened.
-- What helps nobody says nothing. Client only: the server's words, its tests
-- and its journal are unchanged. The keys stay written as the server writes
-- them (E, Q, 2, HEAVY): Client/UI turns them into the pad's or the
-- keyboard's own afterwards.
local Words={}
-- One whole cue: its plain words, or false (nothing to say).
Words.EXACT={
	-- his key, now
	["KNOCK AWAY • E TO CHASE"]="E TO CHASE",
	["THROWN • E TO CHASE"]="E TO CHASE",
	["GUST • E TO CHASE"]="E TO CHASE",
	["WIND KUNAI • E TO CHASE"]="E TO CHASE",
	["SHADOW CLONE • E TO CHASE"]="E TO CHASE",
	["LAUNCH • E TO PURSUE"]="E TO CHASE",
	["BLADE • E TO PURSUE"]="E TO CHASE",
	["WALL BOUNCE • E TO PURSUE"]="E TO CHASE",
	["WALL SPLAT • E PURSUE • HEAVY BOUNCE"]="E TO CHASE",
	["SUBSTITUTION • E TO TRACK"]="HE GOT AWAY • E TO CHASE",
	["HIT • Q TO ESCAPE"]="Q TO ESCAPE",
	["WIRED • Q TO ESCAPE"]="TIED UP • Q TO ESCAPE",
	["BOUND • Q TO ESCAPE"]="CAUGHT • Q TO ESCAPE",
	["WALL SPLAT • Q ON IMPACT TO TECH"]="Q TO LAND ON YOUR FEET",
	["SEALED • 2 TO FOLLOW UP"]="2 TO FOLLOW",
	["SEAL ON TARGET • 2 TO FOLLOW"]="2 TO FOLLOW",
	["PARRY • SEALED • 2 TO FOLLOW"]="PARRY! • 2 TO FOLLOW",
	["U-ZU-MA-KI • E, THEN HEAVY: NARUTO RENDAN"]="E, THEN HEAVY: NARUTO RENDAN",
	-- (his key is on the line under it as long as the window is open: UI.conversion)
	["SHADOW OF THE DANCING LEAF • HEAVY: LOTUS"]="DANCING LEAF!",
	["CURSED LEAF • HEAVY = LION COMBO"]="DANCING LEAF!",
	["CURSE MARK • IT DOES NOT LET GO"]="IT DOES NOT LET GO!",
	-- hit back now
	["PARRY • PUNISH"]="PARRY! • HIT BACK",
	["SHARINGAN • PARRY • COUNTER"]="PARRY! • HIT BACK",
	["SHARINGAN • PERFECT DODGE • COUNTER"]="PERFECT DODGE! • HIT BACK",
	["PERFECT DODGE • BLOODSTEP"]="PERFECT DODGE!",
	["SHARINGAN FOCUS • READ • COUNTER"]="YOU SAW IT COMING • HIT BACK",
	["READ • SEEN COMING • PUNISH"]="YOU SAW IT COMING • HIT BACK",
	["SHARINGAN • WHIFF READ • PUNISH"]="HE MISSED • HIT BACK",
	["CHIDORI MISSED • PUNISH"]="HE MISSED • HIT BACK",
	["RUPTURE • PUNISH HIS RECOVERY"]="HE MISSED • HIT BACK",
	["ROTATION • REPELLED • COUNTER"]="REPELLED! • HIT BACK",
	["GENJUTSU • CAUGHT • PUNISH"]="HE HIT A FAKE • HIT BACK",
	["RIPOSTE"]="COUNTER HIT!",
	-- what just happened to him
	["PARRIED • EXPOSED"]="PARRIED!",
	["READ • EXPOSED"]="HE SAW IT COMING",
	["RUPTURE"]="THROWN OFF!",
	["RUPTURE • READ"]=false,
	["RUPTURE • THROWN OFF"]="HE THREW YOU OFF",
	["WALL TECH"]="BACK ON YOUR FEET!",
	["WALL TECH • RESET"]="HE LANDED ON HIS FEET",
	["THROW BREAK"]="FREE!",
	["GUARD BREAK"]="GUARD BROKEN!",
	["GUARD BREAK • THE NETWORK IS CLOSED"]="GUARD BROKEN!",
	["CLASH"]="CLASH!",
	["RASENGAN • CHIDORI • CLASH"]="RASENGAN AGAINST CHIDORI!",
	["OPPONENT AWAKENED"]="HE AWAKENS!",
	["CHIDORI • MISSED • OPEN"]="MISSED! • WATCH OUT",
	["SUBSTITUTION • TO THE SEAL"]="ESCAPED!",
	["SUBSTITUTION • OUTSIDE STEP"]="ESCAPED!",
	["SUBSTITUTION • CROW CLONE"]="ESCAPED!",
	["SUBSTITUTION READY"]=false,
	["FLOW"]=false,
	-- the illusions and the chakra points
	["GENJUTSU • TRUST THE BODY"]="WHICH ONE IS REAL?",
	["MIRAGE • TRUST THE BODY"]="WHICH ONE IS REAL?",
	["GENJUTSU • THE IMAGE HOLDS"]="HE SEES A FAKE YOU",
	["GENJUTSU • DISPELLED"]="IT WAS AN ILLUSION",
	["GENJUTSU • SEEN THROUGH"]="HE SAW THROUGH IT",
	["GENJUTSU • EXPOSED"]="IT WAS AN ILLUSION",
	["CROWS • GENJUTSU"]="CROWS!",
	["BYAKUGAN • SEES THROUGH"]="THE BYAKUGAN SEES IT",
	["BYAKUGAN • CHAKRA FLOW CUT"]="HIS JUTSU ARE SEALED",
	["CHAKRA FLOW SEALED • NO JUTSU"]="YOUR JUTSU ARE SEALED",
	["CHAKRA NETWORK SEALED"]="YOUR JUTSU ARE SEALED",
	["JUTSU SEALED"]="YOUR JUTSU ARE SEALED",
	["FLOW • SEALED AGAIN"]="SEALED AGAIN",
	["64 PALMS • CHAKRA POINTS SEALED"]="YOUR JUTSU ARE SEALED",
	-- already said by the line under it (the wall's two keys), or engine talk
	["WALL RUN • SPACE REBOUND / C DETACH"]=false,
	["ON THE WALL • SPACE LEAP / C DROP"]=false,
	["COMBO LIMIT"]=false,
	["READ WINDOW"]=false,
	["WALL READ"]=false,
	["WALL PIN"]="PINNED!",
	["SOAKED • THE LIGHTNING RUNS THROUGH YOU"]="SOAKED!",
	["LIGHTNING • THE WATER CARRIES IT"]="THE WATER CARRIES IT!",
	["CLONE BROKEN • NO RASENGAN"]="YOUR CLONE IS GONE",
	["RASENGAN • THE CLONE WAS BROKEN"]="YOUR CLONE IS GONE",
	["RASENGAN • THE CLONE SHAPES IT"]=false,
	["RASENGAN • A CLONE FOR IT"]=false,
	["STEAM • NO SIGHT"]="STEAM!",
}
-- Then, in order, a shape and what replaces it (or false).
Words.RULES={
	{"^FLOW ×(%d+)$","PERFECT TIMING ×%1"},
	{"^SHADOW OF THE DANCING LEAF • HEAVY = .+$","DANCING LEAF!"},
	{"^MULTI SHADOW CLONE • .+$","CLONES!"},
	{"^FLYING THUNDER GOD • FROM BEHIND$","FROM BEHIND!"},
	{"^FLYING THUNDER GOD • .+$","FLYING THUNDER GOD!"},
	{"^YELLOW FLASH • .+$","FLYING THUNDER GOD!"},
	{"^SHARINGAN • TRACKED$",false},
}
function Words.plain(cue)
	if type(cue)~="string" or cue=="" then return "" end
	local exact=Words.EXACT[cue]
	if exact~=nil then return exact or "" end
	for _,rule in Words.RULES do
		if string.find(cue,rule[1]) then
			if not rule[2] then return "" end
			return (string.gsub(cue,rule[1],rule[2]))
		end
	end
	return cue
end
return Words
