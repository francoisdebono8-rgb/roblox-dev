-- (24/12, François: "de base on en a 20") Where each of the twenty stands, read from the code
-- itself, headless: what the eight of the game have, the twelve others lack.
--   lune run tools/kits/les_vingt.luau
local H=require("../../tests/Harness")
local fs=require("@lune/fs")
local Roster=H.load("Shared/Roster")
local Fighters=H.fighters
local Seal=H.load("Shared/SealJutsu")
local Trees=H.load("Shared/SkillTrees")
local Masters=H.load("Shared/Masters")
local Insp=H.load("Shared/Inspirations")
local Texts=H.load("Shared/KitTexts")
local Catalog=H.load("Shared/Catalog")
local clips,jutsu={},{}
for _,f in fs.readDir("src/Client") do
	local t=if string.match(f,"^AuthoredClips%d+%.luau$") then clips elseif string.match(f,"^AuthoredJutsu%d+%.luau$") then jutsu else nil
	if t then for name in string.gmatch(fs.readFile("src/Client/"..f),'%["([%w%.]+)"%]={') do t[name]=true end end
end
local function count(t,id) local n=0 for name in t do if string.sub(name,1,#id+1)==id.."." then n+=1 end end return n end
local KEY={"Idle","Walk.F","Run","Light1","Light2","Light3","Heavy","Launcher","Air1","Guard","Dodge","Jump","Land"}
local function keyed(id) local n=0 for _,k in KEY do if clips[id.."."..k] or jutsu[id.."."..k] then n+=1 end end return n end
local function len(t) if type(t)~="table" then return 0 end local n=0 for _ in t do n+=1 end return n end
local sets={}
for _,item in (Catalog.Items or Catalog.List or Catalog) do if type(item)=="table" and item.kit and item.slot=="set" then sets[item.kit]=(sets[item.kit] or 0)+1 end end
print(string.format("%-12s %-22s %5s %5s %6s %6s %6s %5s %5s %5s %5s","kit","nom","tech","sceau","clips","jutsu","clefs","arbre","maitr","texte","tenue"))
for _,id in Roster do
	local d=Fighters[id]
	print(string.format("%-12s %-22s %5d %5d %6d %6d %4d/%d %5d %5s %5s %5d",id,tostring(d.Name),#d.Techniques,len(Seal[id]),count(clips,id),count(jutsu,id),keyed(id),#KEY,
		(function() local t=Trees[id] if type(t)~="table" then return 0 end return #(t.nodes or t.Nodes or t) end)(),
		if Masters.Map[id] then "oui" else "-",if (Texts.Kits or Texts)[id] then "oui" else "-",sets[id] or 0))
end
