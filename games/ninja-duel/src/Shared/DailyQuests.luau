-- The day (19/11, vague 2 DEV 5; 24/12, DEC-070). François: « pas d'open world,
-- pas d'histoire, pas de quêtes »: the three quests of the day and the days in a row
-- are gone (Git has them). What brings him back is a fight: his rank
-- (Shared/Ranked, Shared/Rivals) and the week's tournament (Shared/Story,
-- Shared/Exam); what the quests paid is paid there (Shared/Shop.Ryo).
-- Left here: the day number the profile's daily counts use (Shared/Solo, the day's
-- first win), and the shape of the record an older profile still carries (`daily`:
-- read, never written; a broken one is dropped, never the whole profile:
-- Server/ProfileSchema.repair).
-- A day is a UTC day (00:00 UTC, 01:00 in Paris in winter).
local D={}
D.DAY=86400
function D.day(t) return math.floor(t/D.DAY) end
-- Seconds until the next day starts.
function D.resetIn(t) return D.DAY-(t%D.DAY) end
D.MaxStreak=100000
local function whole(n,max) return type(n)=="number" and n==math.floor(n) and n>=0 and n<=(max or 2^31) end
function D.valid(r)
	if type(r)~="table" or type(r.progress)~="table" or type(r.done)~="table" then return false,"daily record" end
	if not whole(r.day) or not whole(r.streakDay) or not whole(r.streak,D.MaxStreak) then return false,"daily days" end
	for id,n in r.progress do if type(id)~="string" or #id>16 or not whole(n,1000) then return false,"daily progress "..tostring(id) end end
	for id,flag in r.done do if flag~=true or type(id)~="string" or #id>16 then return false,"daily done "..tostring(id) end end
	return true
end
return D
