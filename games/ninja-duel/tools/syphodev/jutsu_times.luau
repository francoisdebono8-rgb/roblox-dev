-- The times of the jutsu of the eight kits, for the gestures of tools/blender/p13_jutsu.py: how long he weaves it, how long it
-- leaves him, how long he takes to be free again, and what he strikes with when it is a blow.
--   lune run tools/syphodev/jutsu_times.luau <out.json>        (from games/ninja-duel)
local fs=require("@lune/fs");local serde=require("@lune/serde");local args=require("@lune/process").args
local H=require("../../tests/Harness")
local Fighters=H.load("Shared/Fighters")
local out={}
for _,kit in {"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"} do
	out[kit]={}
	for slot,t in Fighters[kit].Techniques do
		out[kit][t.Id]={slot=slot,channel=t.Channel or .3,active=t.Active or .1,recovery=t.Recovery or .3,family=t.Family,move=t.Move,range=t.Range,signs=t.Signs and #t.Signs or 0,name=t.Name}
	end
end
fs.writeFile(args[1],serde.encode("json",out))
