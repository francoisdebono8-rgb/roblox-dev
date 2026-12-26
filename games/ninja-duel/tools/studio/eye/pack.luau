-- lune run tools/studio/eye/pack.luau OUT.rbxm : the eye's two halves in a folder NDEye, to import into ReplicatedStorage of a
-- place of one's own (never the common place, never the game).
local fs=require("@lune/fs");local R=require("@lune/roblox");local process=require("@lune/process")
local f=R.Instance.new("Folder");f.Name="NDEye"
for _,n in {"EyeC","EyeS"} do local m=R.Instance.new("ModuleScript");m.Name=n;m.Source=fs.readFile("tools/studio/eye/"..n..".luau");m.Parent=f end
fs.writeFile(process.args[1],R.serializeModel({f},false))
print(process.args[1])
