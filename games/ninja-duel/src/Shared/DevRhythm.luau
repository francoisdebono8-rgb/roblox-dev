-- (24/12, DEC-070) Studio only (build.py: every Dev* source): THE AVENGER's rhythm as it
-- was before that night, to compare in hand with the new one (Fighters.Lion.AttackProfile).
-- K switches, in the street as in a duel (Server and Client/DevRhythmKey). To delete with
-- them once François has chosen.
local R={}
R.KEY="K"
R.ATTRIBUTE="NinjaDevRhythmBefore"   -- on ReplicatedStorage: true, the old rhythm
R.BEFORE={
	Lion={
		Light1={startup=.9,recovery=.95},Light2={startup=.95,range=6.6,kind="kick"},Light3={startup=1.05,impulseZ=56,range=6.8},
		DashAttack={travel=1.1},Air1={startup=.92},Air2={startup=.92},
	},
}
-- Puts one rhythm or the other in the fighters' own tables (the same tables every reader
-- holds). `kept`: the new ones, remembered at the first call.
local kept={}
function R.set(Fighters,before)
	for id,old in R.BEFORE do
		local t=Fighters[id].AttackProfile
		kept[t]=kept[t] or table.clone(t)
		local from=if before then old else kept[t]
		table.clear(t)
		for k,v in from do t[k]=v end
	end
end
return R
