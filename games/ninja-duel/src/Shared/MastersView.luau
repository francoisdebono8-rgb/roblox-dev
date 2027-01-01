-- What the roster and the result screen say and do for a kit on the masters'
-- path (DEC-037; beta loop, user 13/11: « qu'on soit proche de la vraie boucle
-- du jeu »). Pure: the client's UI reads it, the headless suites test it.
-- `kits` is the server's Progression.view (nil when the path is off: every
-- kit is open, as before).
local Masters=require(script.Parent.Masters)
-- (DEC-043, CM) a prodigy is shown by the CM's title (Shared/KitTexts); Fighters[id].Name stays the key
local KitTexts=require(script.Parent.KitTexts)
local Banter=require(script.Parent.Banter)
local V={}

local function name(id)
	return KitTexts.name(id)
end
local function names(list)
	local out={}
	for _,id in list do table.insert(out,name(id)) end
	return table.concat(out," OR ")
end

-- The masters this kit leads to (whose kit its mastery opens).
function V.leadsTo(id)
	local out={}
	for _,master in Masters.Kits do
		local rule=Masters.Map[master]
		if rule and table.find(rule.from,id) then table.insert(out,master) end
	end
	return out
end

function V.on(kits) return kits~=nil end

-- open (no path) · loading · starter / starterLocked (a new player's choice) ·
-- owned · master (his master teaches now) · locked
function V.status(kits,id)
	if not kits then return "open" end
	if kits.state=="loading" or kits.state=="none" then return "loading" end
	if kits.owned and kits.owned[id] then return "owned" end
	if kits.needStarter then return if Masters.isStarter(id) then "starter" else "starterLocked" end
	local m=kits.masters and kits.masters[id]
	if m and m.ready then return "master" end
	return "locked"
end

-- The tablet on the roster: dimmed when locked, a tag, mastery 0..1.
function V.tablet(kits,id)
	local status=V.status(kits,id)
	local mastery=kits and kits.mastery and kits.mastery[id] or 0
	return {
		status=status,
		locked=status=="locked" or status=="starterLocked" or status=="master",
		tag=if status=="master" then "READY" elseif status=="locked" or status=="starterLocked" then "LOCKED"
			elseif status=="starter" then "START" else "",
		progress=if status=="owned" then math.clamp(mastery/Masters.Need,0,1) else nil,
	}
end

-- What pressing the stage button does with this kit picked, its label, and
-- the line under the fighter's name. kind: play (as before) · choose (the
-- first kit) · master (his master's duel, fought with `via`) · try (practice
-- with it) · wait (the profile is loading).
function V.action(kits,id)
	local status=V.status(kits,id)
	local who=name(id)
	if status=="open" then return {kind="play"} end
	if status=="loading" then return {kind="wait",label="LOADING YOUR KITS…",note="Loading…"} end
	if status=="starter" then
		return {kind="choose",label="TAKE THIS KIT",
			note="YOUR FIRST KIT: "..names(Masters.Starters)..". Every other kit is taught by its master."}
	end
	if status=="starterLocked" then
		return {kind="try",label="TRY IN TRAINING",
			note=who.." COMES LATER. FIRST, CHOOSE "..names(Masters.Starters).."."}
	end
	if status=="owned" then
		local mastery=kits.mastery and kits.mastery[id] or 0
		local leads=V.leadsTo(id)
		local note="LEVEL "..Masters.level(mastery)
		if #leads>0 then note..="  •  "..Masters.Need.." OPENS "..names(leads) end
		return {kind="play",note=note}
	end
	local m=kits.masters and kits.masters[id] or {}
	if status=="master" then
		return {kind="master",label="DUEL HIM",via=m.via,
			note=who.." WAITS FOR YOU. BEAT HIM WITH "..name(m.via).." AND HIS KIT IS YOURS."}
	end
	local rule=Masters.Map[id]
	local from=if rule then names(rule.from) else "HIS INSPIRATION"
	return {kind="try",label="TRY IN TRAINING",product=m.product,
		note=string.format("%s OPENS UP TO WHOEVER IS LEVEL %d WITH %s (YOU: LEVEL %d).",who,Masters.levelFor(Masters.Need),from,Masters.level(m.best or 0))}
end

-- (31/12, the DESIGN: the page « choix-maitre » for a master at home) What stands between him and this kit, or where he is with it:
-- one sentence, read under what the master says. Names in capitals: the page writes them as names (Client/ModelInk.plain).
function V.asks(kits,id)
	if id=="Proctor" then return "Win it, and the Ōtsutsuki comes down to face you." end
	local status=V.status(kits,id)
	if status=="loading" then return "One moment, your kits are on their way." end
	if status=="starter" then return "Your first kit. The others come from their own masters." end
	if status=="starterLocked" then return "He comes later. First, choose one of the three at the gate." end
	if status=="owned" then
		local level=Masters.level(kits.mastery and kits.mastery[id] or 0)
		local need=Masters.levelFor(Masters.Need)
		local here="You are level "..level.." with his kit."
		local left={}
		for _,other in V.leadsTo(id) do if not kits.owned[other] then table.insert(left,other) end end
		if #left==0 then return here end
		local who=if #left==1 then name(left[1]) else ({"","two","three","four","five","six","seven"})[#left].." more masters"
		return here..(if level<need then " At level "..need..", "..who.." will duel you." else " You can duel "..who.." now.")
	end
	local m=kits and kits.masters and kits.masters[id] or {}
	if status=="master" then return "Beat him with "..name(m.via).." and his kit is yours." end
	if status=="open" then return "" end
	local rule=Masters.Map[id]
	return string.format("First, level %d with %s. You are level %d.",Masters.levelFor(Masters.Need),if rule then string.gsub(names(rule.from)," OR "," or ") else "his inspiration",Masters.level(m.best or 0))
end

-- (31/12, Client/DuelEight) The same in a few words, for a line beside his name: one other name at most.
function V.short(kits,id)
	local status=V.status(kits,id)
	if status=="loading" or status=="open" then return "" end
	if status=="starter" then return "He waits for you at the gate" end
	if status=="starterLocked" then return "First, one of the three at the gate" end
	if status=="owned" then return "His kit is yours, level "..Masters.level(kits.mastery and kits.mastery[id] or 0) end
	local m=kits.masters and kits.masters[id] or {}
	if status=="master" then return "Beat him with "..name(m.via).." for his kit" end
	-- (the one of his kits that is the furthest on the way there, else the first of the rule)
	local best,far=nil,-1
	for _,from in Masters.Map[id] and Masters.Map[id].from or {} do
		local v=kits.owned and kits.owned[from] and (kits.mastery and kits.mastery[from] or 0) or -1
		if best==nil or v>far then best,far=from,v end
	end
	return "Level "..Masters.levelFor(Masters.Need).." with "..(if best then name(best) else "his inspiration").." first"
end

-- (14/11, new player's walk) The first kit taken, its first duel not fought
-- yet: that kit's id, else nil. The master's card offers YOUR FIRST DUEL and
-- Konoha's goal and marker point at him until the duel is fought.
function V.firstDuel(kits)
	if not kits or kits.state~="ready" or not kits.starter or not (kits.owned and kits.owned[kits.starter]) then return nil end
	if (kits.mastery and kits.mastery[kits.starter] or 0)~=0 then return nil end
	return kits.starter
end

-- (14/11, new player's walk) Konoha's goal: a short head and the line under
-- it (where to go: `items`, joined in `sub`, or one a line on a narrow
-- screen). Before, one line of a hundred letters ran under the shop
-- and Roblox's buttons; a new player's three masters now sit under the head.
function V.goal(kits)
	local HubMap=require(script.Parent.HubMap)
	local function place(id) local spot=HubMap.Masters[id] return spot and spot.place or "" end
	local function goal(head,items) return {head=head,items=items,sub=table.concat(items,"      ")} end
	local proctor=goal("DUELS AND THE TOURNAMENT",{(HubMap.Proctor.name or "THE PROCTOR").."  •  "..HubMap.Proctor.place})
	local words=type(Banter.Goal)=="table" and Banter.Goal or {}
	-- (pcall: a word of the CM's with one %s too many says the stand-in)
	local function say(text,stand,...)
		local ok,out=pcall(string.format,if type(text)=="string" then text else stand,...)
		return if ok then out else stand
	end
	if not kits then return proctor end
	if kits.state~="ready" then return goal("",{}) end
	if kits.needStarter then
		-- (DEC-041) the three wait together just inside the gate
		local who={}
		for _,id in Masters.Starters do table.insert(who,name(id)) end
		return goal("CHOOSE YOUR INSPIRATION",{table.concat(who,", ").." • RIGHT BY THE GATE"})
	end
	-- (19/12, François: « qu'on aille chercher le bandit qui nous a fait ça »)
	-- the one who robbed him, where he hides (Server/Thieves; Progression.view's `hunt`)
	local hunt=type(kits.hunt)=="table" and kits.hunt or nil
	if hunt and not hunt.fighting then
		-- (23/12, the playtest: the hunt hid what the story asks) then what he was at
		local rest=table.clone(kits);rest.hunt=nil
		local after=V.goal(rest)
		local items={tostring(hunt.name or "THE THIEF").." HIDES  •  "..tostring(hunt.place or "IN KONOHA")}
		if after and after.head~="" then table.insert(items,"THEN  •  "..after.head) end
		return goal(string.format("GET YOUR %d RYŌ BACK",tonumber(hunt.ryo) or 0),items)
	end
	local first=V.firstDuel(kits)
	if first then return goal("YOUR FIRST DUEL",{"TALK TO "..name(first).."  •  "..place(first)}) end
	-- (24/12, DEC-070; François: « des tournois toutes les semaines », « l'envie de
	-- faire plus de matchs, de jouer en ranked ») the week's host who waits; a master
	-- who wants him; the week's tournament, once he has fought a few on the ladder; the
	-- next one on his ladder, always: there is always a fight that brings something
	-- (the words: Banter.Goal, the CM's).
	local kind=V.week(kits)
	if kind=="final" then
		local w=type(words.final)=="table" and words.final or {}
		local where=HubMap.Stadium or "THE EXAM HALL"
		return goal(say(w.head,"FIGHT THE ŌTSUTSUKI"),{say(w.sub,"HE WAITS  •  "..where,where)})
	end
	for _,id in Masters.Kits do
		local m=kits.masters and kits.masters[id]
		if m and m.ready and not (kits.owned and kits.owned[id]) then
			return goal(name(id).." WANTS TO MEET YOU",{place(id)})
		end
	end
	local rival=V.nextRival(kits)
	local games=type(kits.ranked)=="table" and kits.ranked.games or 0
	if kind=="cup" and (rival==nil or games>=V.CUP_AFTER) then
		local w=type(words.cup)=="table" and words.cup or {}
		return goal(say(w.head,"WIN THIS WEEK'S TOURNAMENT"),{say(w.sub,"THREE DUELS, THEN THE ŌTSUTSUKI")})
	end
	if rival then
		local w=type(words.rival)=="table" and words.rival or {}
		local sub=if rival.why=="revenge" then say(w.revenge,"YOU LOST LAST TIME. TAKE IT BACK")
			elseif rival.gap>0 then say(w.above,"RIGHT ABOVE YOU",rival.gap) else say(w.under,"RIGHT BEHIND YOU")
		local out=goal(say(w.head,"BEAT "..rival.name,rival.name),{sub})
		out.rival=rival.id
		return out
	end
	return proctor
end
-- How many ranked duels before the goal speaks of the tournament: he learns his kit
-- against someone of his level first.
V.CUP_AFTER=5
-- (pure) Where he stands in the week's tournament: "cup" (to win), "final" (its host
-- waits), "free" (beaten this week), nil (no profile yet).
function V.week(kits)
	local story=type(kits)=="table" and type(kits.story)=="table" and kits.story or nil
	return story and type(story.next)=="table" and story.next.kind or nil
end
-- (pure) The next one on his ladder: {id, name, rating, gap (points above him), why}.
function V.nextRival(kits)
	local ladder=type(kits)=="table" and type(kits.ladder)=="table" and kits.ladder or nil
	if not ladder or type(ladder.next)~="string" then return nil end
	local mine=type(kits.ranked)=="table" and kits.ranked.rating or nil
	for _,row in ladder.rows or {} do
		if row.id==ladder.next then return {id=row.id,name=row.name,rating=row.rating,gap=if mine then row.rating-mine else 0,why=ladder.why} end
	end
	return nil
end

-- (DEC-038) The master's card in Konoha: what his three buttons do for this
-- player. primary / second / third = {label, send = {action, payload}} or
-- {label, tree = kit} (opens the tree), nil when absent.
function V.card(kits,id)
	local FirstMinute=require(script.Parent.FirstMinute)
	local act=V.action(kits,id)
	local who=name(id)
	local out={note=act.note,kind=act.kind}
	local rival=FirstMinute.rival(id) or "Lion"
	if act.kind=="wait" then out.primary={label="LOADING YOUR KITS…"}
	elseif act.kind=="choose" then out.primary={label="HE'S MY INSPIRATION",send={"ChooseStarter",{player=id}}}
	elseif act.kind=="master" then out.primary={label="DUEL HIM",send={"MasterTrial",{player=act.via,master=id}}}
	elseif act.kind=="try" then out.primary={label="TRY HIS KIT",send={"Tutorial",{player=id,bot=rival}}}
	else
		if V.firstDuel(kits)==id then
			out.primary={label="YOUR FIRST DUEL",send={"First",{player=id}}}
			out.line="Show me on "..name(rival).." first. I'm watching."
		else out.primary={label="SPAR WITH "..who,send={"Start",{player=id,bot=id,level="normal"}}} end
	end
	local extra={}
	local tree=kits and kits.trees and kits.trees[id]
	if tree then table.insert(extra,{label=if (tree.free or 0)>0 then "SKILL TREE • "..tree.free else "SKILL TREE",tree=id}) end
	if act.product then table.insert(extra,{label="BUY HIS KIT",send={"BuyKit",{player=id}}}) end
	if act.kind=="choose" or act.kind=="master" then table.insert(extra,{label="TRY HIS KIT",send={"Tutorial",{player=id,bot=rival}}}) end
	if act.kind=="play" and kits and kits.owned and kits.owned[id] and kits.selected~=id then table.insert(extra,{label="MAKE IT MY KIT",send={"SelectKit",{player=id}}}) end
	out.second=extra[1];out.third=extra[2]
	return out
end

-- (23/12, the playtest F198: he was sent to the proctor, who opened the board of
-- every duel, not a word on the tournament) The proctor's card while this week's is
-- still to win: what it is, what it opens, one button to enter. nil otherwise: his
-- board of duels.
function V.proctor(kits)
	if V.week(kits)~="cup" or not kits.selected then return nil end
	return {
		tag="THE TOURNAMENT",place="EIGHT NINJA  •  THREE DUELS TO WIN",
		line="Win three duels in a row and it's yours. Lose one and you start over. Simple, no?",
		note="WIN IT, AND THE ŌTSUTSUKI COMES DOWN TO FACE YOU",
		primary={label="ENTER THE TOURNAMENT",send={"CupStart",{player=kits.selected}}},
		second={label="OTHER DUELS",board=true},
	}
end

-- (31/12) The tournament's host, the week he has won it: what he says, one thing to do. nil otherwise.
function V.host(kits)
	if V.week(kits)~="final" then return nil end
	return {
		line="You went through all of them. So it is my turn.",note="Two rounds, and he fights as nobody here does.",
		primary={label="FACE THE ŌTSUTSUKI",send={"StoryFinal",{page=true}}},
	}
end

-- The result screen's line: mastery earned, a kit learned, a master waiting.
function V.result(progress,kits)
	if type(progress)~="table" then return nil end
	if progress.learned then
		return name(progress.learned).."'S KIT IS YOURS"..(if (progress.ryo or 0)>0 then string.format("  •  +%d RYŌ",progress.ryo) else "")
	end
	if not progress.gained then return nil end
	local line=string.format("+%d XP  •  %s LEVEL %d",progress.amount or 0,name(progress.fighter),Masters.level(progress.mastery or 0))
	-- (13/11) the Ryō it paid (the day's first win counts double).
	if (progress.ryo or 0)>0 then line..=string.format("  •  +%d RYŌ%s",progress.ryo,if progress.firstWin then " (FIRST WIN ×2)" else "") end
	if (progress.mastery or 0)>=(progress.need or Masters.Need) then
		local leads={}
		for _,master in V.leadsTo(progress.fighter) do
			if not (kits and kits.owned and kits.owned[master]) then table.insert(leads,master) end
		end
		if #leads>0 then line..="  •  "..names(leads).." WANT TO MEET YOU" end
	end
	return line
end

return V
