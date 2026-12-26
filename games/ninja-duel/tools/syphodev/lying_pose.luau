-- How each of the eight kits lies on the floor (the first image of his Down clip), for the ways up of tools/blender/p14_rise.py.
--   lune run tools/syphodev/lying_pose.luau <out.json>        (from games/ninja-duel)
local fs=require("@lune/fs");local serde=require("@lune/serde");local args=require("@lune/process").args
local H=require("../../tests/Harness")
local Authored=H.load("Client/VelmoraMotionEngine").Authored
local out={}
for _,kit in {"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"} do
	out[kit]={}
	for side,pose in {R=Authored.sample(kit..".Down",0),L=Authored.mirror(Authored.sample(kit..".Down",0))} do
		local j={}
		for key,cf in pose do if key~="__feet" then local t={cf:GetComponents()};for i,x in t do t[i]=math.round(x*1e5)/1e5 end;j[key]=t end end
		out[kit][side]=j
	end
end
fs.writeFile(args[1],serde.encode("json",out))
