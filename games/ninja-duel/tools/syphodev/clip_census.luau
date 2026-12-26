-- What is on the screen in a duel, clip by clip: rounds of the computer against itself, both bodies drawn by the client's engine,
-- and for each image of each body the clip it was given last. Says what is still worth redrawing, by the time it is seen.
--   lune run tools/syphodev/clip_census.luau <out.json> [seconds] [seed ...]        (from games/ninja-duel)
local fs=require("@lune/fs");local serde=require("@lune/serde");local args=require("@lune/process").args
local H=require("../../tests/Harness")
local Config=H.load("Shared/Config");Config.DamageScale=H.GameDamageScale
local Motion=H.load("Client/VelmoraMotionEngine")
local Authored=Motion.Authored
local run=require("./drawn_fight")(H)
local seen,modes,images={},{},0
local last
local sample=Authored.sample
Authored.sample=function(name,t) last=name;return sample(name,t) end
local present=Motion.present
Motion.present=function(...)
	last=nil
	local mode=present(...)
	images+=1
	local key=last or ("- "..tostring(mode))
	seen[key]=(seen[key] or 0)+1
	modes[tostring(mode)]=(modes[tostring(mode)] or 0)+1
	return mode
end
local PAIRS={{"Lion","Sand"},{"Legion","GentleFist"},{"Leaf","Flashstep"},{"Copycat","Mirage"}}
local seconds=tonumber(args[2] or "25")
local seeds={};for i=3,#args do table.insert(seeds,args[i]) end;if #seeds==0 then seeds={"1"} end
for _,seed in seeds do for _,pair in PAIRS do H.clearWalls();run(pair[1],pair[2],seconds,99,{"ai",seed}) end end
fs.writeFile(args[1],serde.encode("json",{images=images,clips=seen,modes=modes}))
print(images.." images")
