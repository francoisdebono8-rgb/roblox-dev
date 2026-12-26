-- (DEV 26/12) ONE JUTSU LEFT, the round that decides (the CM's INBOX-CM-ANIME-20261225; François, 25/12: « vas-y »). One round
-- each: for the next one each of the two has one technique, once. Blows, guard, dodge, substitution, tools and moves
-- stay; the other techniques, the seals' page, the ultimate and the awakening are closed until it ends. He picks it
-- while the round is announced, with the technique's own key; who picks nothing has the dearest he knows. What is out
-- when he lets go is spent, broken off or not.
-- The rule only: its words are Client/FightHud's and Client/FightPoster's, its light Client/LastLight's.
-- Behind Config.LastJutsu.Enabled; in Studio the workspace attribute NinjaLastJutsu turns it on (F6's panel).
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local L={}
L.FAR=3600  -- s a closed technique waits: longer than any round, a number all the same (clocks are drawn from it)
L.INTRO=3.6 -- s the round is announced: four names to read, one to pick

function L.on():boolean
	local C=Config.LastJutsu
	if C and C.Enabled==true then return true end
	local on=false
	pcall(function() on=game:GetService("RunService"):IsStudio() and workspace:GetAttribute("NinjaLastJutsu")==true end)
	return on
end
-- The techniques he may keep: those he knows.
function L.slots(a):{number}
	local out={}
	for i,spec in a.def.Techniques do if not spec.Locked then table.insert(out,i) end end
	return out
end
-- The dearest he knows (the first of them when two cost the same).
function L.best(a):number?
	local best=nil
	for _,i in L.slots(a) do
		if best==nil or (a.def.Techniques[i].Cost or 0)>(a.def.Techniques[best].Cost or 0) then best=i end
	end
	return best
end
-- Is the round that begins this one? `s`: the duel (Server/Matches, Server/Online). Not for who learns, not for who knows nothing yet.
function L.due(s):boolean
	if not L.on() or s.tutorial or s.firstFight or s.bare or s.forest or s.scripted then return false end
	local need=(s.roundsToWin or 1)-1
	local c=s.combat
	if need<1 or not s.wins or not c or #c.actors~=2 then return false end
	for _,a in c.actors do if (s.wins[a.id] or 0)~=need or L.best(a)==nil then return false end end
	return true
end
-- He keeps `slot`: the rest waits longer than the round. Everything that reads a cooldown (the computer, the strings
-- that end on a technique, the coach) leaves it alone without knowing why.
function L.give(a,slot:number,now:number)
	a.last={slot=slot,used=false}
	for i,spec in a.def.Techniques do a.cooldowns[spec.Id]=if i==slot then nil else now+L.FAR end
	for _,spec in a.def.SealJutsu or {} do a.cooldowns[spec.Id]=now+L.FAR end
end
function L.begin(s)
	s.lastJutsu=true
	for _,a in s.combat.actors do L.give(a,L.best(a) :: number,s.combat.now) end
end
function L.done(s)
	s.lastJutsu=nil
	for _,a in (s.combat and s.combat.actors) or {} do a.last=nil end
end
-- His key while the round is announced.
function L.pick(c,a,action:string):boolean
	local slot=tonumber(string.match(action,"^Technique([1-5])$"))
	if not slot or not a.last or not table.find(L.slots(a),slot) then return false end
	L.give(a,slot,c.now);a.last.picked=true
	return true
end
-- Why a press does nothing in this round: "Closed" (not the one he kept), "Spent" (he has let it go); nil: it may go.
function L.refuses(a,action:string,slot:number?,seal:boolean?):string?
	local last=a.last
	if not last then return nil end
	if seal or action=="Ultimate" or action=="Awaken" or action=="Seals" then return "Closed" end
	if slot==nil then return nil end
	if slot~=last.slot then return "Closed" end
	return if last.used then "Spent" else nil
end
L.WORDS={Closed="ONE JUTSU LEFT",Spent="YOUR JUTSU IS SPENT"}
-- It is out: `spec`, the one cast (another's, copied, in the place of his own).
function L.spend(a,spec,now:number)
	local last=a.last
	if not last or last.used then return end
	last.used=true
	a.cooldowns[spec.Id]=now+L.FAR
	local own=a.def.Techniques[last.slot]
	if own then a.cooldowns[own.Id]=now+L.FAR end
end
return L
