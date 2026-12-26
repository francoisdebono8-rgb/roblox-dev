-- A string as the game shows it, frame by frame, without Studio: the server's own duel (tests/Harness), the button hammered,
-- and both bodies drawn by the client's pose engine (Client/VelmoraMotionEngine) with its freeze on each contact.
-- For looking at the blows on a real opponent, before and after a change (tools/blender/p9_film.py draws it).
--   lune run tools/syphodev/fight_rows.luau <kit> <out.json> [foe] [seconds] [blows] [what]        (from games/ninja-duel)
--   (foe: a kit, or "-"; blows: how many before he lets go of the button; what the other one does about it: "guard" he holds his
--   guard, "late" he raises it for the last blow of the string, "miss" he is walking back out of it, "dodge:Light2:L" he dodges that one blow, to his left (R, B back, F ahead);
--   or what the first one presses: "plan:air.spike", drawn_fight.luau PLANS)
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local args=require("@lune/process").args
local H=require("../../tests/Harness")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local run=require("./drawn_fight")(H)
local kit,out=args[1],args[2]
local fight=run(kit,args[3],tonumber(args[4] or "2.4"),tonumber(args[5] or "99"),string.split(args[6] or "",":"))
local function row(cf) local t={cf:GetComponents()};for i,x in t do t[i]=math.round(x*1e4)/1e4 end;return t end
local rows={}
for i,frame in fight.frames do
	rows[i]={}
	for who,x in frame do
		local j={};for key,cf in x.joints do j[key]=row(cf) end
		rows[i][who]={root=row(x.root),joints=j,mode=x.mode,state=x.state,move=x.move,reaction=x.reaction}
	end
end
fs.writeFile(out,serde.encode("json",{kit=kit,foe=fight.foe,fps=60,frames=rows,hits=fight.hits}))
local s=kit..": "
for _,h in fight.hits do s..=string.format("%s at %.2f s (%.3f after it left), %.2f studs apart  ",h.move or "?",h.frame/60,h.after,h.gap) end
print(s)
